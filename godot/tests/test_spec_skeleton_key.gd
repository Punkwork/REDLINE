extends SceneTree
## SKELETON-KEY-001 (designer 2026-11-29): SKELETON KEY, the general Icepick. Expected values are the designer's
## words, not the implementation: 1 BW to install, 2 RAM; STR 0 that can't be raised; [2 BW] on one ICE of any type
## whose STR is 0, break up to 3 of its visible subroutines, then it uninstalls; in the Generalist starter instead of
## GHOST SIGNAL and in RIOT's instead of one PROBE (ECHO and VECTOR unchanged until decided); it replaces the CARD-003
## rare SKELETON KEY. Rules state is driven through Game (and the V2 screen for the CRT key and DONE).

var passed := 0
var failed := 0

func check(ok: bool, what: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("FAIL: " + what)

func _initialize() -> void:
	call_deferred("run")

func frames(n := 3) -> void:
	for i in n: await process_frame

func run() -> void:
	root.size = Vector2i(1600, 1000)
	print("- the card, its wording and where it is")
	test_card()
	print("- the rules: STR 0 only, any type, visible only, up to 3, uninstalls")
	test_rules()
	print("- the V2 screen: CRT key and DONE")
	await test_screen()
	print("SPEC SKELETON KEY: %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))

func test_card() -> void:
	var d := CardDB.def("SKELETON_KEY")
	check(String(d.name) == "SKELETON KEY" and String(d.type) == "PROGRAM" and (d.tags as Array).has("ICEPICK"), "SKELETON KEY is a PROGRAM — ICEPICK")
	check(int(d.bw) == 1, "1 BW to install")
	check(int(d.ram) == 2, "2 RAM")
	check(not d.has("pick"), "no Icepick STR profile: its STR 0 can't be boosted")
	check(int(d.skeleton.str) == 0 and int(d.skeleton.cost) == 2 and int(d.skeleton.n) == 3 and int(d.skeleton.max_str) == 0, "STR 0; 2 BW; up to 3; ICE at STR 0")
	var t := String(d.text)
	print("  text: ", t)
	for phrase in ["STR 0", "can't be raised", "2 BW", "any type", "whose STR is 0", "up to 3", "visible subroutines", "uninstall"]:
		check(t.contains(phrase), "the card says \"%s\"" % phrase)
	check(not d.has("boost_cost") and String(d.rarity) == "STARTER", "a starter card (replaces the CARD-003 rare)")
	var gen: Array = CardDB.STARTER_GENERALIST
	check(gen.has("SKELETON_KEY") and not gen.has("GHOST_SIGNAL") and gen.size() == 12, "Generalist: SKELETON KEY instead of GHOST SIGNAL (12 cards)")
	var riot: Array = CardDB.STARTER_RIOT
	check(riot.has("SKELETON_KEY") and riot.count("PROBE") == 3 and riot.size() == 15, "RIOT: SKELETON KEY instead of one PROBE (15 cards)")
	check(not CardDB.STARTER_ECHO.has("SKELETON_KEY") and not CardDB.STARTER_VECTOR.has("SKELETON_KEY"), "ECHO and VECTOR unchanged until the designer decides")
	for pool in ["SHARED", "GENERALIST", "ECHO", "RIOT", "VECTOR"]:
		for rar in ["COMMON", "UNCOMMON", "RARE"]:
			check(not CardDB.reward_pool(pool, rar).has("SKELETON_KEY"), "not a reward (%s %s)" % [pool, rar])
	check(not CardDB.CORE_POOL.has("SKELETON_KEY"), "not in the core-loop reward pool")

## The N2A encounter (AUTO-RENEW FORTRESS + CAPTCHA TUMBLER) with SKELETON KEY installed and 3 BW.
func setup() -> Game:
	var g := Game.new(711)
	g.new_run("GENERALIST")
	g.row = 0; g.available = [0]; g.enter_node(0)
	if g.phase == "READY_RIG": g.skip_ready_rig()
	var inst: Dictionary = g._new_inst("SKELETON_KEY")
	g.hand.append(inst)
	g.bw = 3
	check(g.play_card(int(inst.uid)), "SKELETON KEY installs")
	check(g.bw == 2 and not g._installed_entry(int(inst.uid)).is_empty(), "installing it costs 1 BW")
	g.set_meta("sk", int(inst.uid))
	return g

func zero(g: Game, i: int) -> void:
	g.enc.ice[i].str_mod -= g.ice_str(i)

func breakable(g: Game, i: int) -> Array:
	var out := []
	for s in g.ice_definition(g.enc.ice[i]).subs.size():
		if g.sub_breakable(i, s): out.append(s)
	return out

func test_rules() -> void:
	var g := setup()
	var uid: int = g.get_meta("sk")
	g.bw = 3
	check(g.ice_str(0) > 0 and g.ice_str(1) > 0, "both ICE above STR 0 to begin with")
	var c := g.can_skeleton(uid)
	check(not c.ok and String(c.reason).contains("STR 0"), "no ICE at STR 0: it can't break (%s)" % c.reason)
	check(not g.can_boost(uid).get("ok", false), "its STR can't be raised (no boost)")
	# TUMBLER (CAPTCHA) at 0: type is ignored.
	zero(g, 1)
	g.bw = 1
	check(not g.can_skeleton(uid).ok, "needs 2 BW")
	g.bw = 3
	check(g.can_skeleton(uid).ok, "an ICE at STR 0 of another type: allowed")
	var before_discard := g.discard.size()
	check(g.use_skeleton(uid), "SKELETON KEY breaks")
	check(g.bw == 1, "the break costs 2 BW")
	check(g._installed_entry(uid).is_empty() and g.discard.size() == before_discard + 1 and int(g.discard.back().uid) == uid, "it uninstalls to the discard pile")
	check(g.phase == "CHOICE" and String(g.pending.kind) == "card_break" and int(g.pending.n) == 3 and bool(g.pending.optional), "an optional choice of up to 3 breaks")
	# Only the ICE at STR 0, and only visible subroutines.
	var fortress: int = g.ice_definition(g.enc.ice[0]).subs.size()
	var refused := true
	for s in fortress:
		if g.card_break_ok(0, s): refused = false
	check(refused, "the ICE above STR 0 can't be chosen")
	var vis := breakable(g, 1)
	var hidden := []
	for s in g.ice_definition(g.enc.ice[1]).subs.size():
		if not vis.has(s): hidden.append(s)
	check(not hidden.is_empty(), "CAPTCHA has subroutines out of its slots (not visible)")
	check(hidden.all(func(s): return not g.card_break_ok(1, s)), "subroutines that aren't visible can't be broken")
	check(not vis.is_empty() and vis.all(func(s): return g.card_break_ok(1, s)), "visible subroutines can")
	var first: int = vis[0]
	g.choose_sub(1, first)
	check(bool(g.enc.ice[1].broken[first]), "the chosen subroutine is broken")
	check(g.phase == "CHOICE" and int(g.pending.n) == 2, "two more breaks may follow")
	check(g.finish_card_break() and g.phase == "PLAYER" and g.pending.is_empty(), "DONE finishes early")
	check(not g.finish_card_break(), "DONE only applies to an optional break")
	# FORTRESS at 0: three breaks, then the choice closes by itself.
	var h := setup()
	var u2: int = h.get_meta("sk")
	zero(h, 0)
	h.bw = 3
	check(h.use_skeleton(u2), "works on a FORTRESS at STR 0 too")
	var done := 0
	for n in 3:
		var v := []
		for s in h.ice_definition(h.enc.ice[0]).subs.size():
			if h.card_break_ok(0, s): v.append(s)
		if v.is_empty(): break
		h.choose_sub(0, v[0]); done += 1
	check(done == 3 and h.phase != "CHOICE", "three breaks, then the choice ends (%d)" % done)
	check(h.ice_definition(h.enc.ice[0]).subs.size() - h.enc.ice[0].broken.count(false) >= 3, "three subroutines broken")
	# 2 RAM: it doesn't fit with 3 of 4 RAM used.
	var r := Game.new(711); r.new_run("GENERALIST"); r.row = 0; r.available = [0]; r.enter_node(0)
	if r.phase == "READY_RIG": r.skip_ready_rig()
	for id in ["FORTRESS_ICEPICK", "TUMBLER_ICEPICK", "VOID_ICEPICK"]:
		var p: Dictionary = r._new_inst(id); r.hand.append(p); r.bw = 3; r.play_card(int(p.uid))
	var sk: Dictionary = r._new_inst("SKELETON_KEY"); r.hand.append(sk); r.bw = 3
	check(r.ram_used() == 3, "3 RAM in use")
	var why := r.can_play(int(sk.uid))
	check(not why.ok and String(why.reason).contains("RAM"), "SKELETON KEY needs 2 RAM (%s)" % why.reason)

func test_screen() -> void:
	var g := setup()
	var uid: int = g.get_meta("sk")
	var sb: IceEncounterSandbox = load("res://scenes/architecture_v2/IceEncounterSandbox.tscn").instantiate()
	sb.instant = true; sb.embedded = true; sb.flags_path = "user://test_skeleton_flags.json"
	root.add_child(sb); await frames(); sb.attach(g); sb.finish_reveal()
	zero(g, 1); g.bw = 3
	sb.ctrl.active_program = uid
	sb.refresh(); await frames()
	var keys: Array = sb.rig_bay.screen.actions().filter(func(a): return a.kind == "skeleton")
	check(keys.size() == 1 and keys[0].enabled and int(keys[0].n) == 2, "the CRT shows SKELETON KEY's 2 BW break key")
	if keys.size() == 1:
		keys[0].pressed.emit()
		await frames()
		check(g.phase == "CHOICE" and bool(g.pending.get("optional", false)), "the CRT key starts the break")
		var plaque: Control = sb._target_plaque
		var label := (plaque.get_child(0).get_child(0) as Label).text
		var btn := plaque.get_child(0).get_child(1) as Button
		check(plaque.visible and label.contains("UP TO 3") and btn.text == "DONE", "the plaque says up to 3 and offers DONE (%s)" % label)
		btn.pressed.emit()
		await frames()
		check(g.phase == "PLAYER" and not plaque.visible, "DONE ends the breaks")
	sb.queue_free(); await frames()
