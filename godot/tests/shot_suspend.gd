extends SceneTree
## SUSPEND-004 screenshot fixture (through the app's V2 encounter screen, ECHO, CAPTCHA + COOKIE WALL), to SHOT_DIR:
##   suspend_01_hand        ECHO's hand with SUSPEND cards (OVERRIDE hovered: its rule text)
##   suspend_02_choose      OVERRIDE played: the plaque asks for a subroutine; eligible keys show PAUSE, DEADLOCKs "—"
##   suspend_03_suspended   COOKIE WALL S2 suspended: steel-blue key with a pause sign, intact glyph; inspector hovered
##   suspend_04_deferred    DEFERRED EXECUTION on COOKIE WALL S1: ×2 badge and its inspector text
##   suspend_05_due         after one response: S1 due (×2), the response rail shows it twice; S2 active again
## Checks: states, badges, inspector wording, the rail, and that a suspended key isn't drawn broken.

var out := ""
var shots := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, what: String) -> void:
	if not ok:
		failures += 1
		push_error("FAIL: " + what)

func frames(n := 6) -> void:
	for i in n: await process_frame
	await RenderingServer.frame_post_draw

func shot(name: String) -> void:
	await frames()
	if out != "": root.get_texture().get_image().save_png(out.path_join(name + ".png"))
	shots += 1
	print("shot ", name)

func labels(n: Node) -> String:
	return " | ".join(n.find_children("*", "Label", true, false).map(func(l): return String(l.text)))

func key(app, g: Game, i: int, s: int) -> Control:
	return app.v2.lane.panel_for(g.enc.ice[i]).find_child("Key_S%d" % (s + 1), true, false)

func hover(app, c: Control) -> String:
	if c == null: return ""
	c.release_focus(); c.grab_focus()
	app.v2.inspector.advance(0.5)
	await frames()
	return labels(app.v2.inspector)

func unhover(app, c: Control) -> void:
	if c: c.release_focus()
	app.v2.inspector.clear()

func run() -> void:
	out = OS.get_environment("SHOT_DIR")
	root.size = Vector2i(1600, 1000)
	var app = load("res://scenes/Main.tscn").instantiate()
	root.add_child(app)
	await frames(4)
	app._start_as("ECHO")
	await frames()
	var g: Game = app.g
	g.map_rows = [[{"id": "SUSPEND", "kind": "ICE", "name": "SUSPEND TEST", "layers": [{"ice": ["CAPTCHA", "COOKIE_WALL"], "reserve": 15}], "next": []}]]
	g.map_seed = -1; g.row = -1; g.available = [0]; g.phase = "MAP"
	app.refresh()
	await frames()
	g.enter_node(0)
	# RECHARGE-002 (merged 2026-12-01): COOKIE WALL recharges every 2nd response, which is the one where the deferral
	# falls due, and a deferral due on a recharge doesn't fire (SUSPEND-001a (12)). Step its recharge clock one on, so
	# the 1st response is its recharge and the due response (the 2nd) fires S1 twice, as this fixture shows.
	var cw: Dictionary = g.enc.ice[1]
	cw.corp_turns = int(cw.corp_turns) + 1
	cw["_shift"] = int(cw.get("_shift", 0)) + 1
	g.vitae = 99; g.max_vitae = 99
	g.hand.clear()
	for id in ["OVERRIDE", "DEFERRED_EXECUTION", "PROCESS_INTERRUPT", "CROSS_SIGNAL", "PROBE"]: g.hand.append(g._new_inst(id))
	app.refresh()
	app.v2.flyout.advance(10.0)
	await frames()
	check(g.enc.ice.map(func(x): return x.id) == ["CAPTCHA", "COOKIE_WALL"], "the encounter is CAPTCHA + COOKIE WALL")
	await shot("suspend_01_hand")
	# Play OVERRIDE: the choice is made on the keys.
	g.play_card(g.hand[0].uid)
	app.refresh()
	await frames()
	check(g.phase == "CHOICE" and String(g.pending.kind) == "card_suspend", "OVERRIDE opens a SUSPEND choice")
	check(app.v2._target_plaque.visible and labels(app.v2._target_plaque).contains("TO SUSPEND"), "the plaque asks for a subroutine")
	var k2 := key(app, g, 1, 1)
	var k3 := key(app, g, 1, 2)
	check(k2 != null and String(k2.model.cost_text) == "PAUSE" and k3 != null and String(k3.model.cost_text) == "—", "eligible key shows PAUSE; the DEADLOCK doesn't")
	await shot("suspend_02_choose")
	app.v2.ctrl.request_break(g.enc.ice[1], 1)
	app.refresh()
	await frames(2)
	check(g.is_suspended(1, 1) and g.phase == "PLAYER", "clicking the key suspends it")
	check(app.v2.find_child("SuspendFeedback", true, false) != null, "the PAUSED rise shows")
	k2 = key(app, g, 1, 1)
	check(String(k2.model.state) == "suspended" and String(k2.model.badge) == "pause", "suspended state and pause badge (not broken)")
	var w: String = await hover(app, k2)
	check(w.contains("SUSPENDED") and w.contains("active again"), "inspector explains the pause (%s)" % w)
	await shot("suspend_03_suspended")
	unhover(app, k2)
	# DEFERRED EXECUTION on COOKIE WALL S1.
	var du: int = g.hand.filter(func(c): return c.id == "DEFERRED_EXECUTION")[0].uid
	g.play_card(du)
	if g.phase == "CHOICE": g.choose_suspend(1, 0)
	app.refresh()
	await frames()
	var k1 := key(app, g, 1, 0)
	check(String(k1.model.badge) == "x2" and String(k1.model.state) == "suspended", "deferred key: ×2 badge, suspended")
	w = await hover(app, k1)
	check(w.contains("DEFERRED") and w.contains("2 times"), "inspector explains the deferral (%s)" % w)
	await shot("suspend_04_deferred")
	unhover(app, k1)
	# One response (headless), then the due state and the rail.
	g.animate = false
	g.end_turn()
	if g.phase == "CHOICE" and String(g.pending.get("kind", "")) == "discard": g.choose(g.hand[0].uid)   # CAPTCHA's DISCARD
	g.animate = true
	app.refresh()
	await frames()
	k1 = key(app, g, 1, 0); k2 = key(app, g, 1, 1)
	check(g.phase == "PLAYER" and g.deferred_stage(1, 0) == 2 and String(k1.model.badge) == "x2" and String(k1.model.state) != "suspended", "after the response: S1 due (×2), no longer paused")
	check(String(k2.model.state) != "suspended", "S2 active again")
	var rail := VisibleStateAdapter.response_model(g, app.v2.ctrl)
	check(rail.filter(func(st): return is_same(st.ref, g.enc.ice[1]) and int(st.sub) == 0).size() == 2, "the response rail shows S1 twice")
	await shot("suspend_05_due")
	print("SUSPEND screenshots: %d written, %d failures" % [shots, failures])
	quit(int(failures > 0))
