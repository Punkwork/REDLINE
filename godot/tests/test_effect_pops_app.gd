extends SceneTree
## UI-TYPO-003 in the real app (designer 2026-12-02, before Playtest 23: "ensure that the str changes, pulp, etc. have
## visual notifiers"). Drives the app (Main.tscn) through real card plays and a real Corporation Response on the V2
## encounter screen and records every effect pop the screen creates. Expectations come from the designer's list
## (UI-TYPO-003: TRACE, PULP, VITAE, SHIELD, CORTEX, CRED, ICE STR, ICEPICK STR) and the card and ICE texts, not from the
## pop code: PROBE −2 STR → "ICE STR −2"; PULP SHIELD → "SHIELD +3"; STIM PATCH (+2 TRACE) → "TRACE +2"; a SLEDGE boost
## → "ICEPICK STR +1"; COOKIE WALL's PULP in the response → "PULP −N"; BASIC EXTRACTOR → CRED; DOORBELL CAM's CORTEX.

var passed := 0
var failed := 0
var seen: Array = []   # [text, who] of every pop added to the screen

func check(ok: bool, what: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("FAIL: " + what)

func _initialize() -> void:
	call_deferred("run")

func frames(n := 3) -> void:
	for i in n: await process_frame

func texts() -> Array:
	return seen.map(func(x): return String(x[0]))

func has_pop(prefix: String) -> bool:
	return texts().any(func(t): return t.begins_with(prefix))

func run() -> void:
	var path := "user://redline_flags.json"
	var saved := FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""
	root.size = Vector2i(1600, 1000)
	var app = load("res://scenes/Main.tscn").instantiate()
	root.add_child(app)
	await frames(4)
	app._start_as("GENERALIST")
	await frames()
	var g: Game = app.g
	g.map_rows = [[{"id": "POPS", "kind": "ICE", "name": "POPS TEST", "tier": "T1", "layers": [{"ice": ["COOKIE_WALL", "DOORBELL_CAM"], "reserve": 15}], "next": []}]]
	g.map_seed = -1; g.row = -1; g.available = [0]; g.phase = "MAP"
	app.refresh(); await frames()
	g.enter_node(0)
	if g.phase == "READY_RIG": g.skip_ready_rig()
	app.refresh(); await frames()
	check(app.v2 != null and app.v2.visible and app.v2.pop_layer != null, "the app shows the V2 encounter screen with its pop layer")
	app.v2.pop_layer.child_entered_tree.connect(func(n): if n is EffectPop: seen.append([n.text, n.side]))
	g.bw = 20; g.vitae = 30; g.shield = 0
	g.hand.clear()
	for id in ["PROBE", "PULP_SHIELD", "STIM_PATCH", "SLEDGE", "BASIC_EXTRACTOR"]: g.hand.append(g._new_inst(id))
	app.refresh(); await frames()
	app.v2.flyout.advance(10.0)
	var ctrl = app.v2.ctrl
	var cw: Dictionary = g.enc.ice[0]
	# Every action goes through the screen's controller, as a click does (it records who acted).
	# PROBE (mode "weaken"): −2 STR on COOKIE WALL.
	check(ctrl.request_play(g.hand[0].uid, cw, "weaken"), "PROBE played on COOKIE WALL (weaken)")
	app.refresh(); await frames()
	check(seen.any(func(x): return String(x[0]) == "ICE STR −2" and String(x[1]) == "rustler"), "PROBE −2 STR: an \"ICE STR −2\" pop, the Rustler's (seen %s)" % str(seen))
	# PULP SHIELD: +3 SHIELD.
	ctrl.request_play(g.hand.filter(func(c): return c.id == "PULP_SHIELD")[0].uid)
	app.refresh(); await frames()
	check(seen.any(func(x): return String(x[0]) == "SHIELD +3" and String(x[1]) == "rustler"), "PULP SHIELD: a \"SHIELD +3\" pop, the Rustler's (seen %s)" % str(seen))
	# STIM PATCH: +2 TRACE, which the Rustler's own card causes.
	ctrl.request_play(g.hand.filter(func(c): return c.id == "STIM_PATCH")[0].uid)
	app.refresh(); await frames()
	check(seen.any(func(x): return String(x[0]) == "TRACE +2" and String(x[1]) == "rustler"), "STIM PATCH: a \"TRACE +2\" pop, the Rustler's (seen %s)" % str(seen))
	# SLEDGE: install, then boost (+1 STR).
	ctrl.request_play(g.hand.filter(func(c): return c.id == "SLEDGE")[0].uid)
	app.refresh(); await frames()
	var sl: Array = g.installed.filter(func(p): return p.inst.id == "SLEDGE")
	check(not sl.is_empty() and ctrl.request_boost(int(sl[0].inst.uid)), "SLEDGE installed and boosted")
	app.refresh(); await frames()
	check(seen.any(func(x): return String(x[0]) == "ICEPICK STR +1" and String(x[1]) == "rustler"), "SLEDGE boost: an \"ICEPICK STR +1\" pop (seen %s)" % str(seen))
	# BASIC EXTRACTOR, then END TURN and the Corporation Response, key by key as the screen runs it.
	ctrl.request_play(g.hand.filter(func(c): return c.id == "BASIC_EXTRACTOR")[0].uid)
	app.refresh(); await frames()
	g.shield = 0
	var v0 := g.vitae
	var before := seen.size()
	ctrl.end_turn()
	app.refresh(); await frames()
	var guard := 0
	while g.phase == "RESPONSE" and guard < 40:
		guard += 1
		if ctrl.response_pending():
			ctrl.peek_response(); app.refresh(); await frames(1)
			ctrl.step_response(); app.refresh(); await frames(1)
		else:
			ctrl.finish_response(); app.refresh(); await frames(1)
		while g.phase == "CHOICE":
			var opts: Array = g.pending.get("options", [])
			ctrl.request_choice(opts[0] if not opts.is_empty() else g.hand[0].uid); app.refresh(); await frames(1)
	var after: Array = seen.slice(before)
	check(after.any(func(x): return String(x[0]).contains("CRED") and String(x[1]) == "rustler"), "BASIC EXTRACTOR: a CRED pop at the end of the turn (seen %s)" % str(after))
	check(g.vitae < v0 and after.any(func(x): return String(x[0]).begins_with("PULP −") and String(x[1]) == "corp"), "the response's PULP: a \"PULP −\" pop, the Corporation's (VITAE %d → %d; seen %s)" % [v0, g.vitae, str(after)])
	if g.cortex > 0: check(after.any(func(x): return String(x[0]).begins_with("CORTEX +")), "DOORBELL CAM's CORTEX: a \"CORTEX +\" pop (seen %s)" % str(after))
	check(seen.all(func(x): return String(x[1]) in ["rustler", "corp"]), "every pop names who caused it")
	print("pops seen: %s" % str(seen))
	app.queue_free()
	await frames()
	if saved != "":
		var f := FileAccess.open(path, FileAccess.WRITE); f.store_string(saved)
	print("EFFECT POPS APP: %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))
