extends SceneTree
## SUSPEND-001..005 / ECHO-007 spec test (designer brief 2026-12-01). Expectations come from the brief and Core Rules
## §5.3a, not from the engine. Card numbers are the brief's (they're also the records' params): PROCESS INTERRUPT −1 STR,
## COLD START −2 STR + draw 1, DEEP FREEZE −1 STR, DESYNCHRONIZE "lost at least 2 STR this turn", OVERRIDE +3 TRACE,
## SYSTEM LAG −1 BW next turn, MEMORY LEAK discard 1, STASIS two keys on one ICE, DEFERRED EXECUTION resolves twice.
## Base values: 3 BW a turn, DRAW 6. ICE used (printed): AUTO-RENEW FORTRESS STR 9 [HARDEN 1 · PULP 2 + −1 BW · DEADLOCK ×2]
## recharge 3; COOKIE WALL FORTRESS 9 [TRACE 2 ▸ PULP 2 · PULP 3 · DEADLOCK]; CAPTCHA TUMBLER 6 (2 slots);
## DOORBELL CAM VOID 5 [PULP 4 · TRACE 2 ▸ CORTEX 1 · TRACE 3 ▸ PULP 2 · DEADLOCK].

var passed := 0
var failed := 0
const FOURTEEN := ["PROCESS_INTERRUPT", "DEFERRED_EXECUTION", "ZERO_SIGNAL", "DESYNCHRONIZE", "SILENT_FREQUENCY", "STASIS",
	"SIGNAL_LOOP", "COLD_START", "OVERRIDE", "SYSTEM_LAG", "MEMORY_LEAK", "DEEP_FREEZE", "TOTAL_OUTAGE", "CROSS_SIGNAL"]
const BRIEF := {"PROCESS_INTERRUPT": [0, "COMMON"], "DEFERRED_EXECUTION": [0, "COMMON"], "ZERO_SIGNAL": [0, "COMMON"],
	"DESYNCHRONIZE": [1, "COMMON"], "SILENT_FREQUENCY": [1, "COMMON"], "STASIS": [1, "UNCOMMON"], "SIGNAL_LOOP": [0, "COMMON"],
	"COLD_START": [1, "UNCOMMON"], "OVERRIDE": [0, "COMMON"], "SYSTEM_LAG": [0, "COMMON"], "MEMORY_LEAK": [0, "COMMON"],
	"DEEP_FREEZE": [1, "UNCOMMON"], "TOTAL_OUTAGE": [0, "RARE"], "CROSS_SIGNAL": [0, "COMMON"]}

func check(ok: bool, what: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("FAIL: " + what)

func _initialize() -> void:
	records()
	core()
	families_and_scope()
	burned()
	deferred()
	process_interrupt()
	cross_signal()
	remaining()
	echo()
	print("SPEC SUSPEND: %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))

## A RIOT encounter with these ICE (no READY RIG pause), plenty of VITAE.
func game_with(ids: Array, layers := 1, who := "RIOT") -> Game:
	var g := Game.new(3)
	g.new_run(who)
	var ls := []
	for k in layers: ls.append({"ice": ids, "reserve": 15})
	g.node = {"id": "SPEC", "kind": "ICE", "name": "SPEC", "layers": ls, "next": [0]}
	g._start_ice_node()
	if g.phase == "READY_RIG": g.skip_ready_rig()
	g.phase = "PLAYER"; g.pending = {}
	g.vitae = 99; g.max_vitae = 99; g.shield = 0
	return g

func give(g: Game, id: String) -> int:
	var c := g._new_inst(id)
	g.hand.append(c)
	return int(c.uid)

## Play a card; if it leaves a SUSPEND choice, pick `pick` (Vector2i) or the first option.
func play(g: Game, id: String, target := -1, pick := Vector2i(-1, -1)) -> bool:
	var uid := give(g, id)
	var ok := g.play_card(uid, target)
	if ok and g.phase == "CHOICE" and String(g.pending.get("kind", "")) == "card_suspend":
		var p: Vector2i = pick if pick.x >= 0 else g.pending.options[0]
		g.choose_suspend(p.x, p.y)
	return ok

## Run the next Corporation Response, returning the response steps that actually fired.
func respond(g: Game) -> Array:
	g.animate = true
	g.end_turn()
	var fired := []
	while not g.response_queue.is_empty() and g.phase == "RESPONSE":
		var st: Dictionary = g.response_step()
		fired.append(Vector2i(g.enc.ice.find(st.ref), int(st.sub)))
	if g.phase == "RESPONSE": g.response_finish()
	g.animate = false
	return fired

func count(a: Array, v) -> int:
	return a.filter(func(x): return x == v).size()

func records() -> void:
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/cards.json"))
	check(raw.cards.size() == 142, "card database: 128 → 142 records")
	var dist := {0: 0, 1: 0}
	for id in FOURTEEN:
		var r: Dictionary = raw.cards[id]
		check(String(r.type) == "SCRIPT" and int(r.bw) == int(BRIEF[id][0]) and String(r.rarity) == String(BRIEF[id][1]), "%s: SCRIPT, %d BW, %s" % [id, BRIEF[id][0], BRIEF[id][1]])
		check(String(r.text).ends_with("BURNED.") and bool(r.get("suspend", false)), "%s: ends with BURNED" % id)
		check(String(r.status.design) == "playtest" and String(r.status.implementation) == "implemented", "%s: playtest / implemented" % id)
		check(not CardDB.CORE_POOL.has(id) and bool(r.get("slice_excluded", false)), "%s: in no reward pool" % id)
		for rar in ["COMMON", "UNCOMMON", "RARE"]:
			for pool in ["SHARED", "ECHO", "RIOT", "GENERALIST", "VECTOR"]:
				if CardDB.reward_pool(pool, rar).has(id): check(false, "%s offered in %s %s rewards/Uplink" % [id, pool, rar])
		dist[int(r.bw)] += 1
	check(dist[0] == 9 and dist[1] == 5, "nine 0-BW and five 1-BW cards")

func core() -> void:
	# Suspended key skips the next response, then fires again.
	var g := game_with(["AUTO_RENEW"])
	check(play(g, "OVERRIDE", -1, Vector2i(0, 1)), "OVERRIDE plays")
	check(g.is_suspended(0, 1) and not g.enc.ice[0].broken[1], "S2 suspended, not broken")
	check(not g.enc.breached and not g._all_deadlocks_broken(), "suspension doesn't count toward BREACH")
	var f1 := respond(g)
	check(count(f1, Vector2i(0, 1)) == 0 and count(f1, Vector2i(0, 0)) == 1, "response 1: S2 doesn't resolve, S1 does")
	check(not g.is_suspended(0, 1), "suspension ends with that response")
	var f2 := respond(g)
	check(count(f2, Vector2i(0, 1)) == 1, "response 2: S2 resolves again")
	# Eligibility.
	var v := game_with(["DOORBELL_CAM"])
	check(not v.suspend_ok(0, 1), "a hidden (unrevealed VOID) key can't be suspended")
	v._probe_reveal_all(0)
	check(v.suspend_ok(0, 1) and not v.suspend_ok(0, 3), "revealed VOID key can; its DEADLOCK can't")
	v._do_break(0, 0)
	check(not v.suspend_ok(0, 0), "a broken key can't be suspended")
	check(not g.suspend_ok(0, 2), "a DEADLOCK key can't be suspended")
	# Already suspended: not again.
	var a := game_with(["COOKIE_WALL"])
	play(a, "OVERRIDE", -1, Vector2i(0, 1))
	check(not a.suspend_ok(0, 1) and not a.suspend_options("OVERRIDE").has(Vector2i(0, 1)), "an already suspended key can't be suspended again")
	# Multiple suspensions on different keys.
	play(a, "SYSTEM_LAG", -1, Vector2i(0, 0))
	check(a.is_suspended(0, 0) and a.is_suspended(0, 1), "two keys suspended at once")
	var fa := respond(a)
	check(count(fa, Vector2i(0, 0)) == 0 and count(fa, Vector2i(0, 1)) == 0, "neither fires: S1 and S2 skipped")
	# No break-related effects.
	var b := game_with(["THERMOSTAT", "THE_HEARTH"])
	b._probe_reveal_all(1)
	var before := {"breaks": int(b.enc.breaks_turn), "broke": b.enc.get("broke_turn", []).size(), "count": int(b.broken_ice.get("THE_HEARTH", 0)), "v": b.vitae}
	b.events.clear()
	play(b, "OVERRIDE", -1, Vector2i(1, 1))
	check(int(b.enc.breaks_turn) == before.breaks and b.enc.get("broke_turn", []).size() == before.broke and int(b.broken_ice.get("THE_HEARTH", 0)) == before.count, "no break counted")
	check(b.events.filter(func(e): return e.t == "GUARD_HIT").is_empty() and b.vitae == before.v, "GUARD etc. untouched by a suspension")
	check(not b.suspend_ok(0, 1), "GUARD itself can't be suspended (it never fires)")
	# Breaking a suspended key: broken, suspension gone.
	var k := game_with(["COOKIE_WALL"])
	play(k, "OVERRIDE", -1, Vector2i(0, 1))
	k._do_break(0, 1)
	check(k.enc.ice[0].broken[1] and not k.is_suspended(0, 1), "breaking a suspended key ends the suspension")
	# No leak into the next encounter.
	var l := game_with(["COOKIE_WALL"], 2)
	play(l, "OVERRIDE", -1, Vector2i(0, 1))
	l._do_break(0, 2)
	l.end_turn()
	if l.phase == "DEEPER": l.go_deeper()
	check(l.layer == 1 and not l.is_suspended(0, 1) and l.enc.ice[0].get("suspended", {}).is_empty(), "next layer starts with nothing suspended")
	# §5.3a 2 (DEADLOCK-PAIN-001): a BREACH before that response ends the encounter, and the suspension with it; nothing fires.
	var p := game_with(["COOKIE_WALL"])
	play(p, "OVERRIDE", -1, Vector2i(0, 1))
	p._do_break(0, 2)
	var pv := p.vitae
	p.shield = 0
	p.animate = true
	p.end_turn()
	check(p.phase != "RESPONSE" and p.response_queue.is_empty() and p.vitae == pv, "BREACH: the encounter ends with nothing firing, suspended or not (phase %s)" % p.phase)

func families_and_scope() -> void:
	var t := game_with(["CAPTCHA"])
	var act: Array = t.active_subs(0).filter(func(s): return t.suspend_ok(0, s))
	check(not act.is_empty(), "TUMBLER: an active key can be suspended")
	var inactive := -1
	for s in IceDB.def("CAPTCHA").subs.size():
		if not t.active_subs(0).has(s): inactive = s; break
	check(inactive < 0 or not t.suspend_ok(0, inactive), "TUMBLER: a key outside the slots can't")
	play(t, "OVERRIDE", -1, Vector2i(0, act[0]))
	check(t.is_suspended(0, act[0]), "TUMBLER key suspended")
	var v := game_with(["DOORBELL_CAM"])
	v._probe_reveal_all(0)
	play(v, "OVERRIDE", -1, Vector2i(0, 0))
	check(v.is_suspended(0, 0), "VOID key suspended")
	# Final encounter / boss / mini-boss, through the real map Nodes.
	var g := Game.new(5)
	g.new_run("RIOT"); g.use_generated_map(0)
	g.row = 14; g.available = [0]; g.phase = "MAP"
	g.enter_node(0)
	g.vitae = 99; g.max_vitae = 99
	check(g.node.get("central", false), "THE HEARTH (final, boss)")
	check(play(g, "OVERRIDE", -1, Vector2i(0, 1)) and g.is_suspended(0, 1), "boss: SMART SPEAKER's TRACE suspended")
	var m := Game.new(5)
	m.new_run("RIOT"); m.use_generated_map(0)
	var mb := -1
	for k in m.map_rows[8].size():
		if m.map_rows[8][k].get("miniboss", false): mb = k
	m.row = 7; m.available = [mb]; m.phase = "MAP"
	m.enter_node(mb)
	m.vitae = 99; m.max_vitae = 99
	check(play(m, "OVERRIDE", -1, Vector2i(0, 0)) and m.is_suspended(0, 0), "mini-boss MEMORY LANE: S1 suspended")

func burned() -> void:
	for id in FOURTEEN:
		var g := game_with(["COOKIE_WALL", "CAPTCHA"])
		g.enc.ice[0].str_mod -= 9   # COOKIE WALL at 0 STR
		if id in ["SIGNAL_LOOP", "CROSS_SIGNAL"]: g._do_break(1, g.active_subs(1)[0])
		g.enc.ice[1]["str_turn_start"] = g.ice_str(1) + 2   # DESYNCHRONIZE: CAPTCHA "lost" 2 this turn
		give(g, "PROBE")   # a spare card for MEMORY LEAK
		var target := -1
		if CardDB.def(id).get("target", false): target = 1 if id == "DESYNCHRONIZE" else 0
		var bw0: int = g.bw
		var uid := give(g, id)
		var ok := g.play_card(uid, target)
		if g.phase == "CHOICE" and String(g.pending.get("kind", "")) == "card_suspend":
			var o: Vector2i = g.pending.options[0]
			g.choose_suspend(o.x, o.y)
		if g.phase == "CHOICE" and String(g.pending.get("kind", "")) == "discard": g.choose(g.hand[0].uid)
		check(ok, "%s plays" % id)
		check(g.burned.any(func(c): return int(c.uid) == uid) and not g.discard.any(func(c): return int(c.uid) == uid), "%s: BURNED, not discarded" % id)
		check(bw0 - g.bw == int(BRIEF[id][0]), "%s: costs %d BW" % [id, BRIEF[id][0]])
		# Not recycled in the Node: empty the draw pile and reshuffle.
		g.draw_pile.clear()
		g.draw_cards(3)
		check(not g.hand.any(func(c): return int(c.uid) == uid) and not g.draw_pile.any(func(c): return int(c.uid) == uid), "%s: not drawn back" % id)
	# BURNED-002 (designer 2026-12-01): out for the rest of the Node, layer 2 included; back when the Node ends.
	var r := game_with(["COOKIE_WALL"], 2)
	var real := r._new_inst("OVERRIDE")
	r.run_deck.append(real); r.hand.append(real)
	var uid2 := int(real.uid)
	r.play_card(uid2)
	if r.phase == "CHOICE": r.choose_suspend(r.pending.options[0].x, r.pending.options[0].y)
	r._do_break(0, 2); r.end_turn()
	if r.phase == "DEEPER": r.go_deeper()
	check(r.layer == 1 and r.burned.any(func(c): return int(c.uid) == uid2), "next layer of the same Node: still BURNED (BURNED-002)")
	r._end_ice_node()
	check(r.run_deck.any(func(c): return int(c.uid) == uid2) and r.burned.is_empty(), "Node end: back in the deck (BURNED-002)")
	# Cancelled targeting / invalid target: nothing spent.
	var c := game_with(["COOKIE_WALL", "CAPTCHA"])
	var bw1: int = c.bw
	var u := give(c, "DESYNCHRONIZE")
	check(not c.play_card(u, -1) and c.hand.any(func(x): return int(x.uid) == u) and c.bw == bw1, "no target chosen: still in hand, no BW")
	check(not c.play_card(u, 1) and c.hand.any(func(x): return int(x.uid) == u) and c.bw == bw1, "invalid target (no STR lost): refused, nothing spent")
	# Conditional effect + BURNED: PROCESS INTERRUPT that doesn't reach 0 is still BURNED.
	var p := game_with(["COOKIE_WALL"])
	var pu := give(p, "PROCESS_INTERRUPT")
	p.play_card(pu, 0)
	check(p.burned.any(func(x): return int(x.uid) == pu) and p.suspend_targets(0).all(func(o): return not p.is_suspended(o.x, o.y)), "PROCESS INTERRUPT above 0 STR: STR only, still BURNED")

func deferred() -> void:
	var g := game_with(["AUTO_RENEW"])
	play(g, "DEFERRED_EXECUTION", -1, Vector2i(0, 1))
	check(g.is_suspended(0, 1) and g.deferred_stage(0, 1) == 1, "DEFERRED: suspended, deferral armed")
	var f1 := respond(g)
	check(count(f1, Vector2i(0, 1)) == 0, "response 1: skipped")
	check(g.deferred_stage(0, 1) == 2 and not g.suspend_ok(0, 1), "now due; another SUSPEND can't postpone it")
	var hits0: int = g.pulp_stats.hits
	var bw_drain0: int = g.enc.bw_drain
	g.shield = 3
	var v0: int = g.vitae
	var f2 := respond(g)
	check(count(f2, Vector2i(0, 1)) == 2, "response 2: resolves exactly twice")
	check(int(g.pulp_stats.hits) - hits0 == 2, "two separate PULP 2 instances (two hits), not one PULP 4")
	check(g.vitae == v0 - 1, "SHIELD 3 absorbs the first 2 and 1 of the second: VITAE −1")
	check(g.deferred_stage(0, 1) == 0, "spent after that response")
	# Due on a recharging ICE (COOKIE WALL recharges every 2nd response): nothing fires, the deferral is spent.
	var t := game_with(["COOKIE_WALL"])
	play(t, "DEFERRED_EXECUTION", -1, Vector2i(0, 0))
	respond(t)
	var ft := respond(t)
	check(count(ft, Vector2i(0, 0)) == 0 and t.deferred_stage(0, 0) == 0, "deferral due on a recharging ICE: no fire, spent")
	# TRACE twice: DOORBELL CAM (recharge 3) S2 TRACE 2 ▸ CORTEX 1, deferred. Response 2 fires S1 PULP 4, S2 twice, S3 TRACE 3
	# ▸ PULP 2 and the DEADLOCK (no TRACE: calls home retired, EXPOSED-001 / DEADLOCK-PAIN-001): TRACE +2 +2 +3 = 7.
	var dc := game_with(["DOORBELL_CAM"])
	dc._probe_reveal_all(0)
	play(dc, "DEFERRED_EXECUTION", -1, Vector2i(0, 1))
	respond(dc)
	var tr1: int = dc.trace
	var fc := respond(dc)
	check(count(fc, Vector2i(0, 1)) == 2 and dc.trace - tr1 == 7, "TRACE twice: two separate TRACE 2 gains (+7 this response, got %d)" % (dc.trace - tr1))
	# Breaking cancels; BREACH cancels; encounter end clears; no stacking.
	var b := game_with(["AUTO_RENEW"])
	play(b, "DEFERRED_EXECUTION", -1, Vector2i(0, 1))
	respond(b)
	b._do_break(0, 1)
	check(b.deferred_stage(0, 1) == 0, "breaking the key cancels the deferral")
	var br := game_with(["COOKIE_WALL"])
	play(br, "DEFERRED_EXECUTION", -1, Vector2i(0, 1))
	br._do_break(0, 2)
	check(br.enc.breached and br.deferred_stage(0, 1) == 0, "BREACH cancels the deferral")
	var e := game_with(["COOKIE_WALL"], 2)
	play(e, "DEFERRED_EXECUTION", -1, Vector2i(0, 1))
	e._do_break(0, 2); e.end_turn()
	if e.phase == "DEEPER": e.go_deeper()
	check(e.enc.ice[0].get("deferred", {}).is_empty(), "encounter end clears it")
	var n := game_with(["AUTO_RENEW"])
	play(n, "DEFERRED_EXECUTION", -1, Vector2i(0, 1))
	check(not n.suspend_options("DEFERRED_EXECUTION").has(Vector2i(0, 1)), "no second deferral on the same key (no stacking)")

func process_interrupt() -> void:
	var g := game_with(["CAPTCHA"])   # STR 6
	play(g, "PROCESS_INTERRUPT", 0)
	check(g.ice_str(0) == 5 and g.suspend_targets(0).all(func(o): return not g.is_suspended(o.x, o.y)), "−1 STR (6 → 5), no SUSPEND above 0")
	g.enc.ice[0].str_mod -= 4   # 1
	play(g, "PROCESS_INTERRUPT", 0)
	check(g.ice_str(0) == 0 and g.active_subs(0).any(func(s): return g.is_suspended(0, s)), "reaching 0: one key suspended")
	var z := game_with(["CAPTCHA"])
	z.enc.ice[0].str_mod -= 6
	play(z, "PROCESS_INTERRUPT", 0)
	check(z.ice_str(0) == 0 and z.active_subs(0).any(func(s): return z.is_suspended(0, s)), "already at 0: still qualifies, STR stays 0")
	var p := game_with(["CAPTCHA"])
	p.enc.ice[0].str_mod -= 3   # 3
	play(p, "PROBE", 0)   # −2 → 1
	play(p, "PROCESS_INTERRUPT", 0)
	check(p.ice_str(0) == 0 and p.active_subs(0).any(func(s): return p.is_suspended(0, s)), "PROBE then PROCESS INTERRUPT: 3 → 1 → 0, SUSPEND")
	# Only eligible keys: COOKIE WALL with S1 and S2 broken leaves the DEADLOCK only.
	var d := game_with(["COOKIE_WALL"])
	d._do_break(0, 0); d._do_break(0, 1); d.enc.ice[0].str_mod -= 9
	play(d, "PROCESS_INTERRUPT", 0)
	check(d.phase == "PLAYER" and not d.is_suspended(0, 2), "only a DEADLOCK left: nothing suspended, no stuck choice")

func cross_signal() -> void:
	# ICE 0 STR 5 (broken this turn), ICE 1 STR 3.
	var g := game_with(["CAPTCHA", "COOKIE_WALL"])
	g.enc.ice[0].str_mod = 5 - 6; g.enc.ice[1].str_mod = 3 - 9
	check(g.suspend_options("CROSS_SIGNAL").is_empty(), "no break this turn: nothing")
	var u := give(g, "CROSS_SIGNAL")
	check(not g.can_play(u).ok, "and it can't be played")
	g._do_break(0, g.active_subs(0)[0])
	var opts := g.suspend_options("CROSS_SIGNAL")
	check(not opts.is_empty() and opts.all(func(o): return o.x == 1), "STR 5 broken → STR 3 target only (never the source)")
	g.play_card(u)
	if g.phase == "CHOICE": g.choose_suspend(g.pending.options[0].x, g.pending.options[0].y)
	var sus := 0
	for i in 2:
		for s in g.enc.ice[i].broken.size(): sus += int(g.is_suspended(i, s))
	check(sus == 1, "one play suspends exactly one key")
	var eq := game_with(["CAPTCHA", "COOKIE_WALL"])
	eq.enc.ice[0].str_mod = 4 - 6; eq.enc.ice[1].str_mod = 4 - 9
	eq._do_break(0, eq.active_subs(0)[0])
	check(eq.suspend_options("CROSS_SIGNAL").is_empty(), "equal STR: invalid")
	var hi := game_with(["CAPTCHA", "COOKIE_WALL"])
	hi.enc.ice[0].str_mod = 3 - 6; hi.enc.ice[1].str_mod = 5 - 9
	hi._do_break(0, hi.active_subs(0)[0])
	check(hi.suspend_options("CROSS_SIGNAL").is_empty(), "higher STR target: invalid")
	# STR changes affect eligibility (PROBE on the target makes it lower).
	var pr := game_with(["CAPTCHA", "COOKIE_WALL"])
	pr.enc.ice[0].str_mod = 4 - 6; pr.enc.ice[1].str_mod = 5 - 9
	pr._do_break(0, pr.active_subs(0)[0])
	check(pr.suspend_options("CROSS_SIGNAL").is_empty(), "before PROBE: 5 vs 4, invalid")
	play(pr, "PROBE", 1)
	check(not pr.suspend_options("CROSS_SIGNAL").is_empty(), "after PROBE −2 on the target: 3 < 4, valid")
	# Previous turn's break doesn't count.
	var old := game_with(["CAPTCHA", "COOKIE_WALL"])
	old.enc.ice[0].str_mod = 5 - 6; old.enc.ice[1].str_mod = 3 - 9
	old._do_break(0, old.active_subs(0)[0])
	respond(old)
	check(old.suspend_options("CROSS_SIGNAL").is_empty(), "a break last turn doesn't qualify")
	# Multiple sources; a suspension isn't a break.
	var ms := game_with(["CAPTCHA", "AUTO_RENEW", "COOKIE_WALL"])
	ms.enc.ice[0].str_mod = 6 - 6; ms.enc.ice[1].str_mod = 2 - 9; ms.enc.ice[2].str_mod = 4 - 9
	play(ms, "OVERRIDE", -1, Vector2i(0, ms.active_subs(0)[0]))
	check(ms.suspend_options("CROSS_SIGNAL").is_empty(), "a suspension doesn't count as a break")
	ms._do_break(2, 0)   # COOKIE WALL (4) broken
	ms._do_break(0, ms.active_subs(0).filter(func(s): return not ms.is_suspended(0, s))[0])   # CAPTCHA (6) broken
	var ok_targets := {}
	for o in ms.suspend_options("CROSS_SIGNAL"): ok_targets[o.x] = true
	check(ok_targets.has(1) and ok_targets.has(2), "two sources: AUTO-RENEW (2) and COOKIE WALL (4, below CAPTCHA 6) both valid")
	var one := game_with(["COOKIE_WALL"])
	one._do_break(0, 0)
	check(one.suspend_options("CROSS_SIGNAL").is_empty(), "single-ICE encounter: no target")

func remaining() -> void:
	# ZERO SIGNAL
	var z := game_with(["COOKIE_WALL", "CAPTCHA"])
	var zu := give(z, "ZERO_SIGNAL")
	check(not z.can_play(zu).ok, "ZERO SIGNAL: no ICE at 0 → can't play")
	z.enc.ice[1].str_mod -= 6
	check(z.suspend_options("ZERO_SIGNAL").all(func(o): return o.x == 1) and not z.suspend_options("ZERO_SIGNAL").is_empty(), "only keys on the 0-STR ICE")
	# DESYNCHRONIZE
	var d := game_with(["CAPTCHA"])
	var du := give(d, "DESYNCHRONIZE")
	play(d, "PROBE", 0)   # −2 this turn
	check(d.play_card(du, 0), "lost 2 this turn (PROBE): plays")
	if d.phase == "CHOICE": d.choose_suspend(d.pending.options[0].x, d.pending.options[0].y)
	check(d.active_subs(0).any(func(s): return d.is_suspended(0, s)), "and suspends")
	var d1 := game_with(["CAPTCHA"])
	play(d1, "PROCESS_INTERRUPT", 0)   # −1 only
	check(not d1.play_card(give(d1, "DESYNCHRONIZE"), 0), "lost 1: refused")
	var d2 := game_with(["CAPTCHA"])
	play(d2, "PROBE", 0); respond(d2)
	check(not d2.play_card(give(d2, "DESYNCHRONIZE"), 0), "lost 2 last turn: refused")
	# SILENT FREQUENCY: TRACE keys only.
	var s := game_with(["COOKIE_WALL"])
	check(s.suspend_options("SILENT_FREQUENCY") == [Vector2i(0, 0)], "COOKIE WALL: only S1 (TRACE 2 ▸ PULP 2)")
	var s2 := game_with(["AUTO_RENEW"])
	check(not s2.can_play(give(s2, "SILENT_FREQUENCY")).ok, "no TRACE key: can't play")
	# STASIS: two on the same ICE.
	var st := game_with(["COOKIE_WALL", "CAPTCHA"])
	play(st, "STASIS", 0)
	check(st.is_suspended(0, 0) and st.is_suspended(0, 1), "COOKIE WALL: S1 and S2 (its two eligible keys)")
	var st1 := game_with(["COOKIE_WALL"])
	st1._do_break(0, 0)
	play(st1, "STASIS", 0)
	check(st1.is_suspended(0, 1) and st1.phase == "PLAYER", "only one eligible: suspends that one")
	var st3 := game_with(["DOORBELL_CAM"])
	st3._probe_reveal_all(0)
	var u3 := give(st3, "STASIS")
	st3.play_card(u3, 0)
	check(st3.phase == "CHOICE" and st3.pending.n == 2 and st3.pending.options.size() == 3, "three eligible: choose two")
	st3.choose_suspend(0, 0)
	check(st3.phase == "CHOICE" and st3.pending.options.all(func(o): return o.x == 0), "second pick on the same ICE")
	st3.choose_suspend(0, 2)
	check(st3.phase == "PLAYER" and st3.is_suspended(0, 0) and st3.is_suspended(0, 2) and not st3.is_suspended(0, 1), "exactly two")
	# SIGNAL LOOP
	var sl := game_with(["COOKIE_WALL", "CAPTCHA"])
	check(not sl.can_play(give(sl, "SIGNAL_LOOP")).ok, "SIGNAL LOOP: no break this turn → can't play")
	sl._do_break(0, 0)
	check(sl.suspend_options("SIGNAL_LOOP") == [Vector2i(0, 1)], "after breaking COOKIE WALL S1: another key on it (S2)")
	# COLD START
	var cs := game_with(["CAPTCHA"])
	cs.enc.ice[0].str_mod -= 4   # 2
	var h0 := cs.hand.size()
	play(cs, "COLD_START", 0)
	check(cs.ice_str(0) == 0 and cs.active_subs(0).any(func(x): return cs.is_suspended(0, x)) and cs.hand.size() == h0 + 1, "COLD START: −2 → 0, SUSPEND, draw 1 (the card left, one drawn)")
	var cs2 := game_with(["CAPTCHA"])
	var h2 := cs2.hand.size()
	play(cs2, "COLD_START", 0)
	check(cs2.ice_str(0) == 4 and cs2.hand.size() == h2, "above 0: −2 only, no draw")
	# OVERRIDE
	var o := game_with(["COOKIE_WALL"])
	var t0: int = o.trace
	play(o, "OVERRIDE", -1, Vector2i(0, 1))
	check(o.trace == t0 + 3, "OVERRIDE: +3 TRACE")
	# SYSTEM LAG
	var sy := game_with(["AUTO_RENEW"])
	play(sy, "SYSTEM_LAG", -1, Vector2i(0, 1))   # suspend AUTO-RENEW's own −1 BW key, so only the lag counts
	respond(sy)
	check(sy.bw == Game.BW_PER_TURN - 1, "SYSTEM LAG: next turn starts with 1 less BW (%d)" % sy.bw)
	respond(sy)
	check(sy.bw >= Game.BW_PER_TURN - 1 and sy.bw_lag == 0, "only that turn")
	# MEMORY LEAK
	var ml := game_with(["COOKIE_WALL"])
	ml.hand.clear()
	var mu := give(ml, "MEMORY_LEAK")
	check(not ml.can_play(mu).ok, "MEMORY LEAK alone in hand: can't play")
	var other := give(ml, "PROBE")
	ml.play_card(mu)
	if ml.phase == "CHOICE" and ml.pending.kind == "card_suspend": ml.choose_suspend(0, 1)
	check(ml.phase == "CHOICE" and String(ml.pending.kind) == "discard", "then a discard choice")
	ml.choose(other)
	check(ml.discard.any(func(c): return int(c.uid) == other) and ml.phase == "PLAYER", "the other card is discarded")
	# DEEP FREEZE / TOTAL OUTAGE: all eligible.
	var df := game_with(["DOORBELL_CAM"])
	df._probe_reveal_all(0)
	df.enc.ice[0].str_mod -= 4   # 1
	play(df, "DEEP_FREEZE", 0)
	check(df.is_suspended(0, 0) and df.is_suspended(0, 1) and df.is_suspended(0, 2) and not df.is_suspended(0, 3), "DEEP FREEZE at 0: all three eligible keys, not the DEADLOCK")
	var df2 := game_with(["COOKIE_WALL"])
	play(df2, "DEEP_FREEZE", 0)
	check(df2.ice_str(0) == 8 and not df2.is_suspended(0, 0), "DEEP FREEZE above 0: −1 only")
	var to := game_with(["COOKIE_WALL"])
	play(to, "TOTAL_OUTAGE", 0)
	check(to.is_suspended(0, 0) and to.is_suspended(0, 1) and not to.is_suspended(0, 2), "TOTAL OUTAGE: every eligible key")
	var to2 := game_with(["COOKIE_WALL", "CAPTCHA"])
	to2._do_break(0, 0); to2._do_break(0, 1)
	var tu := give(to2, "TOTAL_OUTAGE")
	check(not to2.play_card(tu, 0) and to2.hand.any(func(c): return int(c.uid) == tu), "TOTAL OUTAGE on an ICE with nothing eligible: refused, kept")

func echo() -> void:
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/cards.json"))
	var deck: Array = raw.starters.ECHO
	check(deck.size() == 15, "ECHO starter: 15 cards")
	var original := ["HUSH", "BORROWED_CREDENTIALS", "BASIC_EXTRACTOR", "PROBE", "PROBE", "PROBE", "PULP_SHIELD", "PULP_SHIELD", "PULP_SHIELD", "SMOKESCREEN", "DEAD_AIR", "GHOST_SIGNAL"]
	var rest := deck.duplicate()
	for id in original:
		check(rest.has(id), "ECHO keeps %s" % id)
		rest.erase(id)
	rest.sort()
	check(rest == ["CROSS_SIGNAL", "DEFERRED_EXECUTION", "PROCESS_INTERRUPT"], "plus one each of PROCESS INTERRUPT, DEFERRED EXECUTION, CROSS SIGNAL")
	check(deck.filter(func(id): return CardDB.def(id).has("pick")) == ["HUSH"], "HUSH is ECHO's only Icepick")
	var g := Game.new(9)
	g.new_run("ECHO")
	check(g.run_deck.size() == 15 and g.draw_size() == 6, "ECHO run: 15 cards, DRAW 6")
	check(String(CardDB.RUSTLERS.ECHO.origin).to_upper().contains("LOW PROFILE"), "ORIGIN LOW PROFILE unchanged")
	check(raw.starters.GENERALIST == ["FORTRESS_ICEPICK", "TUMBLER_ICEPICK", "VOID_ICEPICK", "BASIC_EXTRACTOR", "CORTEX_BUFFER", "PULP_SHIELD", "PULP_SHIELD", "PULP_SHIELD", "PROBE", "PROBE", "PROBE", "GHOST_SIGNAL", "SKELETON_KEY"], "GENERALIST unchanged")
	check(raw.starters.RIOT == ["SLEDGE", "SKELETON_KEY", "BRUTE_FORCE", "SHATTER", "OVERLOAD", "PROBE", "PROBE", "PROBE", "PROBE", "FEEDBACK", "ADRENAL_SPIKE", "PULP_SHIELD", "PULP_SHIELD", "PULP_SHIELD", "LAY_LOW", "BASIC_EXTRACTOR"], "RIOT unchanged")
	check(raw.starters.VECTOR == ["STINGER", "RUNTIME_ERROR", "INJECT", "INJECT", "INJECT", "REPLICATOR", "OUTBREAK", "PROBE", "PULP_SHIELD", "PULP_SHIELD", "BASIC_EXTRACTOR", "GHOST_SIGNAL"], "VECTOR unchanged")
	var e := Game.new(9)
	e.new_run("ECHO")
	e.use_generated_map(0)
	e.enter_node(0)
	if e.phase == "READY_RIG": e.skip_ready_rig()
	check(e.hand.size() == 6, "ECHO's first hand: 6 cards")
