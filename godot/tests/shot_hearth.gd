extends SceneTree
## HEARTH-001: THE HEARTH (HALCYON's Central Node) inside the real app, from the generated map's row 16. Writes PNGs to
## $SHOT_DIR (default user://shots) and checks what each shows from Game state. Needs a display (xvfb-run).
##   hearth_01_opening        the opening board: three ICE in one room, THE HEARTH's four keys concealed
##   hearth_02_guard_hidden   the GUARD key's inspector while THE HEARTH S4 is concealed ("a concealed key")
##   hearth_03_guard_linked   after a PROBE reveal: the GUARD inspector names THE HEARTH S4; S4 carries the guard badge
##   hearth_04_guarded_key    THE HEARTH S4's inspector: GUARDED by THERMOSTAT S2
##   hearth_05_breach_heal    BREACHED after the GUARD hit: VITAE back to max on the meter
##   hearth_06_payload        after the PARTING SHOT: +100 CRED, the barcode and the payload choice
var out := ""
var n := 0
var passed := 0
var failed := 0

func check(ok: bool, what: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("FAIL: " + what)

func _initialize() -> void:
	call_deferred("run")

func shot(name: String) -> void:
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out.path_join(name + ".png")); n += 1
	print("shot ", name)

func hover(sb, key: Control) -> void:
	key.mouse_entered.emit()
	sb.inspector.advance(0.5)

func unhover(sb, key: Control) -> void:
	key.mouse_exited.emit()
	sb.inspector.advance(1.0)

func run() -> void:
	out = OS.get_environment("SHOT_DIR")
	if out == "": out = ProjectSettings.globalize_path("user://shots")
	DirAccess.make_dir_recursive_absolute(out)
	root.size = Vector2i(1600, 1000)
	var app = load("res://scenes/Main.tscn").instantiate()
	root.add_child(app)
	await process_frame
	app.voice_on = false
	app._start_as("GENERALIST")
	var g: Game = app.g
	check(g.map_seed >= 0, "the app plays a generated map")
	g.row = 14; g.available = [0]
	g.enter_node(0); app.refresh()
	if g.phase == "READY_RIG":
		var opts: Array = g.draw_pile.filter(func(c): return c.id == "VOID_ICEPICK")
		if not opts.is_empty(): g.choose_ready_rig(opts[0].uid)
		else: g.skip_ready_rig()
		app.refresh()
	for i in 4: await process_frame
	var sb = app.v2
	sb.reduced_motion = true
	sb.flyout.advance(10.0); app.refresh()
	check(g.node.get("central", false) and g.enc.ice.map(func(x): return x.id) == ["SMART_SPEAKER", "THERMOSTAT", "THE_HEARTH"], "row 16: SMART SPEAKER, THERMOSTAT, THE HEARTH")
	check(sb.visible and sb.lane.panels().size() == 3, "the V2 encounter shows three ICE windows")
	await shot("hearth_01_opening")

	var th: Dictionary = g.enc.ice[1]
	var he: Dictionary = g.enc.ice[2]
	var guard_key: Control = sb.lane.panel_for(th).key(1)
	check(guard_key != null and String(guard_key.model.kind) == "GUARD" and String(guard_key.model.value) == "3", "THERMOSTAT S2 shows GUARD 3")
	hover(sb, guard_key)
	check(sb.inspector.state == "open", "the GUARD inspector is open")
	check(JSON.stringify(guard_key.model.rules).contains("a concealed key"), "GUARD names no key while S4 is concealed")
	await shot("hearth_02_guard_hidden")
	unhover(sb, guard_key)

	g._probe_reveal_all(2); app.refresh()
	guard_key = sb.lane.panel_for(th).key(1)
	var s4: Control = sb.lane.panel_for(he).key(3)
	check(JSON.stringify(guard_key.model.rules).contains("THE HEARTH S4"), "after the reveal, GUARD names THE HEARTH S4")
	check(s4 != null and String(s4.model.badge) == "guard", "THE HEARTH S4 shows the guard badge")
	hover(sb, guard_key)
	await shot("hearth_03_guard_linked")
	unhover(sb, guard_key)
	hover(sb, s4)
	check(JSON.stringify(s4.model.rules).contains("GUARDED by THERMOSTAT S2"), "S4's inspector shows the link back")
	await shot("hearth_04_guarded_key")
	unhover(sb, s4)

	# Rush through live GUARD: S3, then S4 (GUARD hit), BREACH and the heal.
	g.installed.append({"inst": g._new_inst("VOID_ICEPICK"), "boost": 0, "free_used": false})
	g.bw = 40
	g.vitae = 12; g.shield = 0
	g.break_sub(2, 2)
	g.break_sub(2, 3)
	check(g.enc.breached and g.vitae == g.max_vitae, "GUARD hit (12 → 9), then BREACH heals to %d (VITAE %d)" % [g.max_vitae, g.vitae])
	check(g.events.any(func(e): return e.t == "GUARD_HIT") and g.events.any(func(e): return e.t == "BREACH_HEAL"), "GUARD_HIT then BREACH_HEAL")
	app.refresh()
	sb.flyout.advance(10.0)
	check(int(sb.meters.VITAE.value) == g.max_vitae, "the VITAE meter shows the heal")
	await shot("hearth_05_breach_heal")

	var cred0 := g.cred
	sb.instant = true
	await sb.end_turn()
	sb.flyout.advance(10.0); app.refresh()
	check(g.phase == "PAYLOAD", "after the PARTING SHOT: the payload (%s)" % g.phase)
	check(g.cred >= cred0 + 100 and g.punch_cards == ["HALCYON"], "+100 CRED victory payout and the HALCYON barcode")
	check(app.overlay.find_child("PayloadOptions", true, false) != null, "the payload overlay offers its options")
	sb.ledger.finish()
	await shot("hearth_06_payload")
	var b: Button = app.overlay.find_child("Payload_" + String(g.payload_options[0]), true, false)
	check(b != null, "a payload option is a button")
	if b: b.pressed.emit()
	check(g.phase == "REWARD" and g.ghostware.size() == 1, "taking it leads to the card reward with the Ghostware active")
	print("HEARTH screenshots: %d written to %s · %d passed, %d failed" % [n, out, passed, failed])
	quit(int(failed > 0))
