extends SceneTree
## Designer rules batch, 2026-11-29 (Master Design; Core Rules §4.2, §5.1, §5.2). Expected values are the designer's
## words: DEADLOCK-CALLS-HOME-001 (retired by EXPOSED-001 / DEADLOCK-PAIN-001: a DEADLOCK adds no TRACE), RECHARGE-001 (every Nth
## response an ICE fires nothing; Tier 1 N = 2–3, Tier 2 N = 4–5; still a response for everything else), BOOST-002
## (a boost lasts until uninstalled or the Node ends), ICEPICK-TYPE-001 (Icepicks name the ICE type they break),
## CORTEX-UI-001 (CORTEX readout and incoming forecast). Driven through Game and the V2 screen.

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
	print("- DEADLOCK: no calls home (retired)")
	test_deadlock()
	print("- RECHARGE")
	test_recharge()
	print("- BOOST-002 across layers")
	test_boost_layers()
	print("- Icepick type on the card")
	test_icepick_type()
	print("- CORTEX readout and forecast")
	await test_cortex()
	print("RULES 2026-11-29: %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))

## One encounter with the given ICE on a custom Node (two layers); huge VITAE so nobody dies. Tests that aren't about
## recharge step around it with respond_no_recharge().
func fight(ice: Array, _recharge := false, seed := 3) -> Game:
	var g := Game.new(seed)
	g.new_run("GENERALIST")
	g.node = {"id": "T", "kind": "ICE", "name": "TEST", "layers": [{"ice": ice, "reserve": 30}, {"ice": ice, "reserve": 30}], "next": [0]}
	g._start_ice_node()
	if g.phase == "READY_RIG": g.skip_ready_rig()
	g.phase = "PLAYER"; g.pending = {}
	g.vitae = 999; g.max_vitae = 999
	return g

## Run one Corporation Response; returns the TRACE it added (an overload's drop to 20 counted back in, TRACE-002).
func respond(g: Game) -> int:
	var t0 := g.trace
	var k0: int = int(g.tracers_by_corp.get(g.corporation, 0))
	g.bw = 0
	g.end_turn()
	if g.phase == "CHOICE": g.choose(g.pending.get("options", [g.hand[0].uid if not g.hand.is_empty() else -1])[0])
	return g.trace - t0 + (Game.MAX_TRACE - Game.OVERLOAD_TRACE) * (int(g.tracers_by_corp.get(g.corporation, 0)) - k0)

## Break every subroutine except the DEADLOCKs on every ICE (the stall).
func stall(g: Game) -> void:
	for i in g.enc.ice.size():
		var d := g.ice_definition(g.enc.ice[i])
		for s in d.subs.size():
			if not Game._has_deadlock(d.subs[s]): g.enc.ice[i].broken[s] = true

func test_deadlock() -> void:
	## DEADLOCK-CALLS-HOME-001 was retired by EXPOSED-001 and DEADLOCK-PAIN-001 (designer 2026-12-02; Core Rules §5.2):
	## a DEADLOCK does nothing when it fires. Expected values from that text: a bare DEADLOCK left unbroken adds no TRACE,
	## however many responses it fires in; the forecast and the key text say nothing about calling home.
	# COOKIE WALL: one DEADLOCK (S3), everything else broken; recharge stepped around.
	var g := fight(["COOKIE_WALL"])
	stall(g)
	var ice: Dictionary = g.enc.ice[0]
	var seen := []
	for r in 5:
		seen.append(respond_no_recharge(g))
	check(seen == [0, 0, 0, 0, 0], "a bare DEADLOCK adds no TRACE (%s)" % [seen])
	# Two DEADLOCKs: still nothing (PANIC ROOM, S2 and S3).
	var h := fight(["PANIC_ROOM"])
	stall(h)
	var two := []
	for r in 4: two.append(respond_no_recharge(h))
	check(two == [0, 0, 0, 0], "two bare DEADLOCKs add no TRACE (%s)" % [two])
	# A LETHAL ICE's DEADLOCK: nothing either (LETHAL's doubling is retired too).
	var l := fight(["COOKIE_WALL"])
	stall(l)
	l.enc.ice[0]["lethal"] = true
	check(respond_no_recharge(l) == 0 and respond_no_recharge(l) == 0, "a LETHAL ICE's DEADLOCK adds no TRACE")
	# The forecast shows no TRACE from it, and the effect preview carries no call count.
	if VisibleStateAdapter.recharges_next(g, 0):
		ice.corp_turns = int(ice.corp_turns) + 1
		ice["_shift"] = int(ice.get("_shift", 0)) + 1
	check(int(VisibleStateAdapter.incoming(g).trace) == 0, "incoming TRACE: nothing from the DEADLOCK (got %d)" % int(VisibleStateAdapter.incoming(g).trace))
	var d := g.ice_definition(ice)
	var dl_effect: Dictionary = {}
	for s in d.subs.size():
		for e in d.subs[s]:
			if e.k == "DEADLOCK": dl_effect = e
	check(not g.effect_value(ice, dl_effect).has("calls"), "the DEADLOCK's preview carries no call count")
	check(not g.log.any(func(x): return String(x).contains("calls home")), "the log never says a DEADLOCK calls home")
	# The key's rule line no longer mentions calling home.
	var ctrl := EncounterController.new(); ctrl.bind(g)
	var words := []
	for m in VisibleStateAdapter.ice_models(g, ctrl):
		for k in m.keys:
			for r in k.rules: words.append(String(r.text))
	check(not " ".join(words).to_lower().contains("calls home"), "the DEADLOCK key doesn't mention calling home")
	check(" ".join(words).contains("Blocks BREACH until broken"), "the DEADLOCK key still says it blocks BREACH")

## A response with recharge kept out of the way: the ICE's corp_turns is moved off its recharge multiple.
func respond_no_recharge(g: Game) -> int:
	for x in g.enc.ice:
		var per := int(g.ice_definition(x).get("recharge", 0))
		if per > 0 and (int(x.corp_turns) + 1) % per == 0:
			x.corp_turns = int(x.corp_turns) + 1
			x["_shift"] = int(x.get("_shift", 0)) + 1
	return respond(g)

func test_recharge() -> void:
	# Every ICE has a period in the designer's range.
	for id in IceDB.DEFS:
		var d: Dictionary = IceDB.def(id)
		var per := int(d.get("recharge", 0))
		var t := String(d.get("tier", ""))
		if t in ["OPENING", "T1"]: check(per in [2, 3], "%s (%s) recharges every 2 or 3 (%d)" % [id, t, per])
		else: check(per in [4, 5], "%s (%s) recharges every 4 or 5 (%d)" % [id, t, per])
	# COOKIE WALL (period 2), nothing broken: responses 2, 4 deal nothing; 1, 3 deal PULP.
	var g := fight(["COOKIE_WALL"], true)
	var per2 := int(g.ice_definition(g.enc.ice[0]).recharge)
	check(per2 == 2, "COOKIE WALL recharges every 2")
	var hits := []
	for r in 4:
		var v0 := g.vitae
		var sh0 := g.shield
		g.shield = 0
		respond(g)
		hits.append(v0 - g.vitae)
	check(hits[0] > 0 and hits[1] == 0 and hits[2] > 0 and hits[3] == 0, "fires on 1 and 3, recharges on 2 and 4 (VITAE lost %s)" % [hits])
	check(g.log.any(func(l): return String(l).contains("recharges")), "the log says it recharges")
	# Still a response: corp_turns advanced 4 times, FOND/curves rely on it.
	check(int(g.enc.ice[0].corp_turns) == 4, "a recharge response still counts (corp_turns 4)")
	# A stalled COOKIE WALL (only its bare DEADLOCK left) adds no TRACE, recharging or not (calls home retired).
	var h := fight(["COOKIE_WALL"], true)
	stall(h)
	var calls := []
	for r in 4: calls.append(respond(h))
	check(calls == [0, 0, 0, 0], "a bare DEADLOCK adds no TRACE through recharges either (got %s)" % [calls])
	# The screen model flags it only while it happens.
	var m := fight(["COOKIE_WALL"], true)
	respond(m)
	m.bw = 0
	m.end_turn()   # response 2: recharging, then finished
	check(not m.enc.ice[0].get("recharging", false), "the flag clears after the response")

func test_boost_layers() -> void:
	var g := fight(["COOKIE_WALL"])
	var inst: Dictionary = g._new_inst("FORTRESS_ICEPICK")
	g.hand.append(inst); g.bw = 10
	g.play_card(int(inst.uid))
	var p := g._installed_entry(int(inst.uid))
	var base := g.pick_str(p)
	g.boost_pick(int(inst.uid)); g.boost_pick(int(inst.uid))
	check(g.pick_str(p) == base + 2, "boosted +2")
	respond_no_recharge(g)
	check(g.pick_str(g._installed_entry(int(inst.uid))) == base + 2, "BOOST-002: still +2 next turn")
	g.layer = 1
	g._start_encounter()
	check(g.pick_str(g._installed_entry(int(inst.uid))) == base + 2, "BOOST-002: still +2 in the next layer")

func test_icepick_type() -> void:
	var cases := {"RAINBOW_TABLE": "TUMBLER", "PASSKEY": "TUMBLER", "BATTERING_RAM": "FORTRESS", "TASER": "VOID",
		"MULTITOOL": "ANY", "SKELETON_KEY": "ANY", "FORTRESS_ICEPICK": "FORTRESS"}
	for id in cases:
		var im := CardDB.inspector_model(id)
		check(String(im.classification).contains("ICEPICK (%s)" % cases[id]), "%s says ICEPICK (%s): %s" % [id, cases[id], im.classification])
		var cv := CardView.new()
		cv.model = {"type": "PROGRAM", "tags": im.tags, "itype": im.itype}
		check(cv.type_line().contains("ICEPICK (%s)" % cases[id]), "%s card face line: %s" % [id, cv.type_line()])
		cv.free()
	check(not String(CardDB.inspector_model("PROBE").classification).contains("("), "non-Icepicks unchanged")

func test_cortex() -> void:
	var g := Game.new(711); g.new_run("GENERALIST"); g.row = 0; g.available = [0]; g.enter_node(0)
	if g.phase == "READY_RIG": g.skip_ready_rig()
	g.enc.ice.append(g._new_ice("DOORBELL_CAM"))
	for s in g.ice_definition(g.enc.ice[2]).subs.size(): g.enc.ice[2].seen[s] = true
	g.enc.ice[2].responses = 9   # a VOID fires subroutines 1..N on its Nth response: make them all live
	g.cortex = 2
	var sb: IceEncounterSandbox = load("res://scenes/architecture_v2/IceEncounterSandbox.tscn").instantiate()
	sb.instant = true; sb.embedded = true; sb.flags_path = "user://rules_flags.json"
	root.add_child(sb); await frames(); sb.attach(g); sb.refresh(); await frames()
	var now: Control = sb.cortex_now
	check(now.visible and int(now.n) == 2 and String(now.title) == "CORTEX 2", "CORTEX readout shows 2")
	check(" ".join(now.lines).contains("−2 DRAW"), "it explains −2 DRAW")
	var inc := VisibleStateAdapter.incoming(g)
	check(int(inc.cortex) > 0, "DOORBELL CAM's CORTEX is forecast (%d)" % int(inc.cortex))
	check(sb.cortex_incoming.visible and int(sb.cortex_incoming.n) == int(inc.cortex), "incoming CORTEX shown beside incoming PULP")
	g.cortex = 0; sb.refresh()
	check(now.visible and int(now.n) == 0, "the readout stays visible at 0")
	sb.queue_free(); await frames()
