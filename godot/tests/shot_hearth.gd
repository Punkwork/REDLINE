extends SceneTree
## HEARTH-001 screenshot fixture (tests/hearth_fixture.gd entry point, through the app), to SHOT_DIR:
##   hearth_01_opening       THE HEARTH after its reveal: SMART SPEAKER and THERMOSTAT keys up, THE HEARTH concealed;
##                           THERMOSTAT's GUARD key hovered (it protects a concealed key, unnamed)
##   hearth_02_guard_link    THE HEARTH revealed (PROBE): GUARD hovered, naming THE HEARTH's S4; link badges on both keys
##   hearth_03_breach_heal   S3 then S4 broken through live GUARD: the GUARD hit and the BREACH heal rising
##   hearth_04_payout        after END TURN (nothing fires after the BREACH, DEADLOCK-PAIN-001): the payload (1 of 3
##                           Ghostware) with the victory CRED
## Checks: GUARD's inspector wording before and after the reveal; the hit and heal feedback exist; the payout state.

const Fixture := preload("res://tests/hearth_fixture.gd")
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

func key(app, g: Game, id: String, s: int) -> Control:
	for x in g.enc.ice:
		if x.id == id: return app.v2.lane.panel_for(x).find_child("Key_S%d" % (s + 1), true, false)
	return null

func run() -> void:
	out = OS.get_environment("SHOT_DIR")
	root.size = Vector2i(1600, 1000)
	var app = load("res://scenes/Main.tscn").instantiate()
	root.add_child(app)
	await frames(4)
	app._start_as("GENERALIST")
	await frames()
	var g := Fixture.before_entry()
	app.g = g
	app.refresh()
	await frames()
	app.node_map.node_chosen.emit(0)
	await frames()
	if g.phase == "READY_RIG":
		var pick := -1
		for u in g.pending.get("options", []):
			if String(g._find(g.draw_pile, u).id) == "VOID_ICEPICK": pick = u
		g.choose_ready_rig(pick)
		app.refresh()
		await frames()
	check(g.enc.ice.map(func(x): return x.id) == ["SMART_SPEAKER", "THERMOSTAT", "THE_HEARTH"], "the app enters THE HEARTH")
	if app.v2.is_revealing():
		app.v2.reveal.set_process(false)
		while app.v2.reveal.playing: app.v2.reveal.advance(1.0 / 60.0)
	app.v2.flyout.advance(10.0)
	await frames()
	var gk: Control = key(app, g, "THERMOSTAT", 1)
	check(gk != null, "THERMOSTAT's GUARD key is drawn")
	if gk:
		gk.grab_focus()
		app.v2.inspector.advance(0.5)
		await frames()
		var w := labels(app.v2.inspector)
		check(w.contains("protects a concealed key on THE HEARTH") and not w.contains("S4"), "before the reveal GUARD doesn't name the key (%s)" % w)
	await shot("hearth_01_opening")
	# Reveal THE HEARTH (PROBE's reveal-all) and hover GUARD again.
	g._probe_reveal_all(2)
	app.refresh()
	await frames()
	gk = key(app, g, "THERMOSTAT", 1)
	if gk:
		gk.release_focus(); gk.grab_focus()
		app.v2.inspector.advance(0.5)
		await frames()
		var w2 := labels(app.v2.inspector)
		check(w2.contains("protects THE HEARTH's key S4"), "after the reveal GUARD names THE HEARTH's S4 (%s)" % w2)
		check(String(gk.model.get("badge", "")) == "link" and String(key(app, g, "THE_HEARTH", 3).model.get("badge", "")) == "link", "link badges on GUARD and S4")
	await shot("hearth_02_guard_link")
	if gk: gk.release_focus()
	app.v2.inspector.clear()
	# Rush: S3, then S4 through live GUARD; the hit and the BREACH heal rise.
	var v0 := g.vitae
	g._do_break(2, 2)
	g._do_break(2, 3)
	app.refresh()
	await frames(2)
	check(g.enc.breached and g.vitae == g.max_vitae, "BREACHED and healed to max (%d → %d)" % [v0, g.vitae])
	check(app.v2.find_child("GuardFeedback", true, false) != null, "the GUARD hit feedback shows")
	check(app.v2.find_child("HealFeedback", true, false) != null, "the BREACH heal feedback shows")
	await shot("hearth_03_breach_heal")
	# END TURN: nothing fires after the BREACH (DEADLOCK-PAIN-001); the encounter ends and the payout follows.
	var cred0 := g.cred
	g.animate = false
	g.end_turn()
	app.refresh()
	await frames()
	check(g.phase == "PAYLOAD" and g.cred - cred0 >= 100, "after END TURN: payload, +%d CRED" % (g.cred - cred0))
	check(labels(app).contains("PAYLOAD"), "the payload screen shows")
	await shot("hearth_04_payout")
	print("HEARTH screenshots: %d written, %d failures" % [shots, failures])
	quit(int(failures > 0))
