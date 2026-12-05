extends SceneTree
## ICE-PUZZLE-001 screenshot fixture (controlled access: Game.use_puzzle_map, through the app's V2 screen), to SHOT_DIR:
##   puzzle_01a_str_pulp       01A: one FORTRESS STR 7 (ICE-PUZZLE-001b); its PULP key hovered (PULP = current STR + 2, now 9; PULP-STR-002)
##   puzzle_01a_weakened       01A after −2 STR: STR badge 5, PULP key and incoming readout 7
##   puzzle_01b_amplify        01B: AMPLIFY key hovered (names PUZZLE FORTRESS, +2); FORTRESS STR badge 6 (+2), link badges
##   puzzle_01b_amplified_chip 01B: the FORTRESS's passive chip hovered: AMPLIFIED +2 STR by PUZZLE AMPLIFIER (S1)
##   puzzle_01b_broken         01B: AMPLIFY broken: the "STR −2" pop, FORTRESS STR 7, PULP 9
##   puzzle_01c_guard          01C: GUARD key hovered, naming PUZZLE AMPLIFIER's key S1; main STR 8
##   puzzle_01c_guard_hit      01C: AMPLIFY broken through live GUARD: the GUARD hit and STR −2 rising; main STR 6
## Checks: the inspector wording, badges, STR and forecast after each change, and the feedback nodes.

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

## UI-TYPO-003 (merged 2026-12-01): stop the effect pops at 0.2 s into their life for the capture.
func freeze_pops(app) -> void:
	for p in app.v2.find_children("*", "EffectPop", true, false):
		(p as EffectPop).set_process(false)
		(p as EffectPop).t = 0.0
		(p as EffectPop).advance(0.2)

## The frozen pops would otherwise stay on screen into the next stage.
func clear_pops(app) -> void:
	for p in app.v2.find_children("*", "EffectPop", true, false): p.queue_free()
	await frames(1)

func shot(name: String) -> void:
	await frames()
	if out != "": root.get_texture().get_image().save_png(out.path_join(name + ".png"))
	shots += 1
	print("shot ", name)

func labels(n: Node) -> String:
	return " | ".join(n.find_children("*", "Label", true, false).map(func(l): return String(l.text)))

func key(app, g: Game, id: String, s: int) -> Control:
	for x in g.enc.ice:
		if x.id == id: return app.v2.lane.panel_for(x).find_child("Key_S%d" % (s + 1), true, false)
	return null

func hover(app, c: Control) -> String:
	if c == null: return ""
	c.release_focus(); c.grab_focus()
	app.v2.inspector.advance(0.5)
	await frames()
	return labels(app.v2.inspector)

func unhover(app, c: Control) -> void:
	if c: c.release_focus()
	app.v2.inspector.clear()

func enter(app, stage: int) -> Game:
	var g := Game.new(41 + stage)
	g.new_run("RIOT")
	g.use_puzzle_map([stage])
	app.g = g
	app.refresh()
	await frames()
	app.node_map.node_chosen.emit(0)
	await frames()
	if app.v2.is_revealing():
		app.v2.reveal.set_process(false)
		while app.v2.reveal.playing: app.v2.reveal.advance(1.0 / 60.0)
	app.v2.flyout.advance(10.0)
	g.vitae = 30; g.shield = 0
	app.refresh()
	await frames()
	return g

func run() -> void:
	out = OS.get_environment("SHOT_DIR")
	root.size = Vector2i(1600, 1000)
	var app = load("res://scenes/Main.tscn").instantiate()
	root.add_child(app)
	await frames(4)
	app._start_as("RIOT")
	await frames()
	# 01A
	var g: Game = await enter(app, 0)
	check(g.enc.ice.map(func(x): return x.id) == ["PZ01_FORTRESS"], "the app enters 01A")
	var pk := key(app, g, "PZ01_FORTRESS", 0)
	var w: String = await hover(app, pk)
	check(w.contains("current STR + 2 (currently 9"), "01A PULP key: current STR + 2, 9 (PULP-STR-002) (%s)" % w)
	await shot("puzzle_01a_str_pulp")
	unhover(app, pk)
	g.reduce_ice_str(0, 2)
	app.refresh()
	await frames()
	check(VisibleStateAdapter.incoming_pulp(g) == 7 and int(app.v2.lane.panel_for(g.enc.ice[0]).model.str) == 5, "01A after −2: STR badge 5, forecast 7")
	w = await hover(app, key(app, g, "PZ01_FORTRESS", 0))
	check(w.contains("currently 7"), "01A PULP key now 7 (%s)" % w)
	await shot("puzzle_01a_weakened")
	unhover(app, key(app, g, "PZ01_FORTRESS", 0))
	# 01B
	g = await enter(app, 1)
	var ak := key(app, g, "PZ01B_AMPLIFIER", 0)
	w = await hover(app, ak)
	check(w.contains("AMPLIFY +2") and w.contains("PUZZLE FORTRESS has +2 STR"), "01B AMPLIFY key names its target (%s)" % w)
	check(ak != null and String(ak.model.get("badge", "")) == "link", "01B AMPLIFY key shows the link badge")
	var mp = app.v2.lane.panel_for(g.enc.ice[1])
	check(int(mp.model.str) == 9 and int(mp.model.str_delta) == 2, "01B FORTRESS STR badge 9 (+2)")
	await shot("puzzle_01b_amplify")
	unhover(app, ak)
	check(mp.passive_chip.visible, "01B FORTRESS shows its passive chip")
	var cw: String = await hover(app, mp.passive_chip)
	check(cw.contains("AMPLIFIED +2 STR by PUZZLE AMPLIFIER (S1)"), "01B FORTRESS chip names the AMPLIFY source (%s)" % cw)
	await shot("puzzle_01b_amplified_chip")
	unhover(app, mp.passive_chip)
	g._do_break(0, 0)
	app.refresh()
	await frames(2)
	var af = app.v2.find_child("AmplifyFeedback", true, false)
	check(af != null and String(af.text) == "STR −2", "01B: the AMPLIFY feedback reads STR −2 (designer 2026-12-01)")
	check(int(app.v2.lane.panel_for(g.enc.ice[1]).model.str) == 7 and VisibleStateAdapter.incoming_pulp(g) == 9, "01B after the break: STR 7, forecast 9")
	freeze_pops(app)   # UI-TYPO-003 pops last 0.65 s; hold them at 0.2 s so the capture shows them (as shot_ui_typo_003 does)
	await shot("puzzle_01b_broken")
	await clear_pops(app)
	# 01C
	g = await enter(app, 2)
	var gk := key(app, g, "PZ01C_GUARD", 0)
	w = await hover(app, gk)
	check(w.contains("protects PUZZLE AMPLIFIER's key S1"), "01C GUARD names the AMPLIFY key (%s)" % w)
	check(int(app.v2.lane.panel_for(g.enc.ice[2]).model.str) == 8, "01C main STR 8")
	await shot("puzzle_01c_guard")
	unhover(app, gk)
	g._do_break(1, 0)
	app.refresh()
	await frames(2)
	check(app.v2.find_child("GuardFeedback", true, false) != null and app.v2.find_child("AmplifyFeedback", true, false) != null, "01C: GUARD hit and STR −2 both show")
	check(g.vitae == 27 and int(app.v2.lane.panel_for(g.enc.ice[2]).model.str) == 6, "01C: PULP 3 taken, main STR 6")
	freeze_pops(app)   # UI-TYPO-003 pops last 0.65 s; hold them at 0.2 s so the capture shows them (as shot_ui_typo_003 does)
	await shot("puzzle_01c_guard_hit")
	await clear_pops(app)
	print("PUZZLE 01 screenshots: %d written, %d failures" % [shots, failures])
	quit(int(failures > 0))
