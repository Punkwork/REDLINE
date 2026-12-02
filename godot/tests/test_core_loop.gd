extends RefCounted
## STRIP-001 core-loop rules checks (docs/REDLINE_CORE_LOOP.md). Called from test_game.gd when Game.CORE_LOOP is true.

var t   # the test_game.gd runner (check, uid_of, put_in_hand)

func run(runner) -> void:
	t = runner
	test_turn_and_costs()
	test_breach_turn()
	test_turn_001_draw()
	test_void_probe_reveal()
	test_void_first_revealed()
	test_pool_and_data()
	test_forms()
	test_sub_001()
	test_defrag_amend()
	test_riders()

func opening(seed_value: int) -> Game:
	var g := Game.new(seed_value)
	g.new_run()
	g.enter_node(0)
	g.choose_ready_rig(t.uid_of(g, g.draw_pile, "TUMBLER_ICEPICK"))
	return g

func test_turn_and_costs() -> void:
	var g := opening(1)
	t.check(g.bw == 3, "BW-001: 3 BW per turn (got %d)" % g.bw)
	t.check(g.hand.size() == Game.BASE_DRAW, "turn 1 draws 6")
	var pick: Dictionary = g.installed[0]
	t.check(g.pick_str(pick) == 2, "STR-001: starter Icepick STR 2")
	t.check(IceDB.def("REJECT_ALL").str == 6 and not IceDB.def("REJECT_ALL").has("ability"), "STR-001: REJECT ALL STR 6, no BOOTING")
	# PROBE-001 / PROBE-003
	var p1: int = t.put_in_hand(g, "PROBE")
	t.check(g.card_cost("PROBE", p1, 1) == 0, "PROBE-001: first PROBE on an ICE costs 0")
	t.check(g.play_card(p1, 1) and g.bw == 3, "first PROBE played for 0 BW")
	var p2: int = t.put_in_hand(g, "PROBE")
	t.check(g.card_cost("PROBE", p2, 1) == 1, "PROBE-003: second PROBE on the same ICE costs 1")
	t.check(g.card_cost("PROBE", p2, 0) == 0, "PROBE-003: a PROBE on another ICE still costs 0")
	t.check(g.play_card(p2, 1) and g.bw == 2, "second PROBE on the same ICE paid 1 BW")
	t.check(g.ice_str(1) == 2, "two PROBEs: STR 6 → 2")
	# BURST-001
	g.bw = 3
	var b: int = t.put_in_hand(g, "BURST")
	t.check(g.card_cost("BURST", b) == 3, "BURST-001: costs 3")
	t.check(g.play_card(b) and g.bw == 5, "BURST-001: 3 BW → 5 BW")
	t.check(g.discard.any(func(c): return c.uid == b), "BURST is not BURNED")
	t.check(g.card_cost("BURST", b) == 4, "BURST-001: the same copy now costs 4")
	var b2 := g._new_inst("BURST")
	t.check(g.card_cost("BURST", b2.uid) == 3, "BURST-001: another copy keeps its own count")
	# PROBE count resets next turn
	g.end_turn()
	if g.phase == "CHOICE":
		g.choose(g.hand[0].uid)
	var p3: int = t.put_in_hand(g, "PROBE")
	t.check(g.card_cost("PROBE", p3, 1) == 0, "PROBE-003: the count resets each turn")

func test_breach_turn() -> void:
	## DEADLOCK-PAIN-001 (designer 2026-12-02; Core Rules §4 BREACH, replaces BREACH-001's PARTING SHOT): after a BREACH,
	## END TURN resolves the end-of-turn effects and the encounter ends; nothing fires, even unbroken PULP that is showing.
	var g := opening(2)
	# REJECT ALL: 1 slot; its first PULP 2 guards the DEADLOCK. Break the guard, then the DEADLOCK.
	g.bw = 20
	t.check(g.break_sub(1, 0), "break REJECT ALL's guard (PULP 2)")
	t.check(g.active_subs(1) == [1], "TUMBLE-001: the DEADLOCK tumbles into the slot at once")
	t.check(g.break_sub(1, 1) and g.enc.breached, "break the DEADLOCK: BREACH")
	var v := g.vitae
	var tr := g.trace
	g.shield = 0
	var showing := 0
	for st in g.response_preview():
		if not st.skipped and not st.hidden:
			for e in st.effects:
				if e.k == "PULP": showing += int(e.v)
	g.end_turn()
	t.check(showing > 0 and g.vitae == v and g.trace == tr, "DEADLOCK-PAIN-001: showing PULP %d, but nothing fires at END TURN (VITAE %d → %d, TRACE %d → %d)" % [showing, v, g.vitae, tr, g.trace])
	t.check(g.phase in ["REWARD", "DEEPER", "MAP"], "the encounter ends at END TURN (%s)" % g.phase)

func test_turn_001_draw() -> void:
	var g := opening(3)
	g.enc["jammer"] = 9   # keep TRACE riders (DISCARD) out of this count
	var drawn_before := g.draw_pile.size() + g.discard.size() + g.hand.size()
	g.end_turn()
	if g.phase == "CHOICE":
		g.choose(g.hand[0].uid)
	t.check(g.enc.turn == 2 and g.phase == "PLAYER", "turn 2 starts")
	t.check(g.hand.size() == Game.BASE_DRAW, "TURN-001: one 6-card hand, drawn before the response (got %d)" % g.hand.size())
	t.check(g.draw_pile.size() + g.discard.size() + g.hand.size() == drawn_before, "no extra draw at turn start")

func test_void_probe_reveal() -> void:
	var g := Game.new(4)
	g.new_run()
	g.row = 1
	g.available = [1]
	g.enter_node(1)   # DOORBELL
	if g.phase == "READY_RIG":
		g.choose_ready_rig(t.uid_of(g, g.draw_pile, "VOID_ICEPICK"))
	t.check(g.enc.ice[0].id == "DOORBELL_CAM", "DOORBELL CAM encounter")
	# VOID-002 (designer 2026-12-01) supersedes "VOID starts face-down": the first subroutine starts revealed.
	t.check(g.enc.ice[0].seen[0] and not g.enc.ice[0].seen[1], "VOID-002: a VOID starts with S1 revealed, S2 face-down")
	# PROBE-004a (CSA-04b) supersedes STRIP-001's "a PROBE on a VOID reveals its top face-down sub":
	# PROBE is choose-one, and its reveal mode reveals every hidden subroutine. Full spec: test_spec_probe.gd.
	var p: int = t.put_in_hand(g, "PROBE")
	g.play_card(p, 0)
	t.check(not g.enc.ice[0].seen[1], "PROBE-004a: PROBE's −2 STR mode reveals nothing")
	var p2: int = t.put_in_hand(g, "PROBE")
	g.play_card(p2, 0, "reveal")
	t.check(g.enc.ice[0].seen[0] and g.enc.ice[0].seen[1] and g.sub_breakable(0, 0) and g.sub_breakable(0, 1),
		"PROBE-004a: the reveal mode reveals every hidden subroutine; they are breakable")

## VOID-002 (designer 2026-12-01: "void ice start each encounter with their first subroutine revealed"; Core Rules §5.6).
func encounter(ids: Array, layers := 1) -> Game:
	var g := Game.new(21)
	g.new_run()
	var ls := []
	for k in layers: ls.append({"ice": ids, "reserve": 15})
	g.node = {"id": "T", "kind": "ICE", "name": "TEST", "layers": ls, "next": [0]}
	g._start_ice_node()
	if g.phase == "READY_RIG": g.skip_ready_rig()
	return g

func test_void_first_revealed() -> void:
	var g := encounter(["HOME_ASSISTANT", "AUTO_RENEW", "CAPTCHA"])
	var v: Dictionary = g.enc.ice[0]
	t.check(v.seen[0] and not v.seen[1], "VOID-002: HOME ASSISTANT starts with S1 revealed, S2 face-down")
	t.check(g.sub_breakable(0, 0) and not g.sub_breakable(0, 1), "VOID-002: S1 can be broken before it fires; S2 can't")
	var pv := g.response_preview().filter(func(st): return int(st.ice) == 0)
	t.check(not pv.is_empty() and not bool(pv[0].hidden), "VOID-002: the response preview shows S1, not '? (hidden)'")
	t.check(g.play_modes("PROBE", 0).has("reveal"), "PROBE can still reveal a VOID's other hidden subroutines")
	# PT23-FB-003: MOTION SENSOR has two keys now (S2 CORTEX 1), so it starts like any VOID; with nothing
	# hidden left, PROBE offers no reveal.
	var m := encounter(["MOTION_SENSOR"])
	t.check(m.enc.ice[0].seen == [true, false], "VOID-002: MOTION SENSOR starts with S1 revealed, its CORTEX key face-down")
	m._probe_reveal_all(0)
	t.check(not m.play_modes("PROBE", 0).has("reveal"), "PROBE offers no reveal on a VOID with nothing hidden")
	# FORTRESS and TUMBLER are unchanged; THE HEARTH (VOID) starts with S1 only.
	t.check(g.enc.ice[1].seen.all(func(x): return x), "a FORTRESS still shows every key")
	# Each encounter (each layer) starts this way.
	var d := encounter(["DOORBELL_CAM"], 2)
	d._probe_reveal_all(0)
	for s in d.enc.ice[0].broken.size(): d.enc.ice[0].broken[s] = true
	d.layer = 1
	d._start_encounter()
	t.check(d.enc.ice[0].seen[0] and not d.enc.ice[0].seen[1], "VOID-002: the next layer's VOID starts with S1 revealed again")
	# Black ICE joining mid-encounter isn't starting an encounter: TRACE-002's setup is unchanged.
	var b := encounter(["AUTO_RENEW"])
	b._add_black_ice()
	t.check(b.enc.ice[0].id == "HOUSE_CALL" and not b.enc.ice[0].seen[0], "Black ICE joins with S1 face-down; it reveals it when it sets up (TRACE-002)")

func test_pool_and_data() -> void:
	for id in CardDB.CORE_POOL:
		t.check(CardDB.DEFS.has(id), "CORE_POOL card exists: " + id)
	for rar in ["COMMON", "UNCOMMON", "RARE"]:
		for pool in ["SHARED", "GENERALIST"]:
			for id in CardDB.reward_pool(pool, rar):
				t.check(CardDB.CORE_POOL.has(id), "reward pool only offers core cards (%s)" % id)
	t.check(not CardDB.reward_pool("SHARED", "COMMON").is_empty() and not CardDB.reward_pool("GENERALIST", "COMMON").is_empty(), "core reward pools are not empty")
	for id in IceDB.DEFS:
		var d: Dictionary = IceDB.DEFS[id]
		if d.tier in ["OPENING", "T1", "BLACK"]:
			t.check(not d.has("passive") and not d.has("ability"), "STRIP-001: %s has no passive" % id)
			for sub in d.subs:
				for e in sub:
					t.check(e.k != "PULP_CURVE", "STRIP-001: %s has fixed PULP" % id)

func test_forms() -> void:
	## FORM-001: WARY below half STR; LETHAL below half STR with half the subroutines broken (rounded up).
	## DEADLOCK-PAIN-001 (designer 2026-12-02): the forms stay as presentation; LETHAL no longer doubles anything.
	var g := opening(5)
	g.bw = 20
	t.check(g.ice_form(1) == "CHEERY", "FORM-001: REJECT ALL starts CHEERY")
	g.play_card(t.put_in_hand(g, "PROBE"), 1)
	g.play_card(t.put_in_hand(g, "PROBE"), 1)
	t.check(g.ice_str(1) == 2 and g.ice_form(1) == "WARY", "FORM-001: STR 2 of 6 is WARY")
	t.check(g.break_sub(1, 0), "break REJECT ALL's guard")
	t.check(g.ice_form(1) == "WARY", "one of three broken: still WARY")
	# Break ACCEPT ALL to 2 of 3 without reducing its STR: it stays WARY-free (STR is full)
	t.check(g.break_sub(1, 1) and g.ice_form(1) == "LETHAL", "FORM-001: two of three broken below half STR: LETHAL")
	t.check(g.enc.ice[1].get("lethal", false), "FORM-001: a LETHAL ICE carries the lens flag (presentation)")
	var e: Dictionary = g.effect_value(g.enc.ice[1], {"k": "PULP", "v": 3})
	t.check(e.v == 3, "DEADLOCK-PAIN-001: LETHAL doesn't double PULP (3 → %d)" % e.v)
	var tr: Dictionary = g.effect_value(g.enc.ice[1], {"k": "TRACE", "v": 3})
	t.check(tr.v == 3, "DEADLOCK-PAIN-001: LETHAL doesn't double TRACE (3 → %d)" % tr.v)
	t.check(not g.log.any(func(l): return String(l).contains("double")), "DEADLOCK-PAIN-001: the log never says LETHAL deals double")
	g.enc.ice.push_front(g._new_ice("HOUSE_CALL"))
	g.enc.ice[0].str_mod = -9
	g.enc.ice[0].broken[0] = true
	g._sync_strengths()
	t.check(g.ice_form(0) == "LETHAL" and not g.enc.ice[0].get("lethal", false), "Black ICE show the LETHAL form")
	t.check(g.effect_value(g.enc.ice[0], {"k": "PULP", "v": 5}).v == 5, "Black ICE in the LETHAL form deal PULP as printed")
	

func test_sub_001() -> void:
	var g := opening(6)
	g.bw = 20
	# BOOST-002 (designer 2026-11-29): a boost lasts until the Icepick is uninstalled or the Node ends.
	var pick: Dictionary = g.installed[0]
	g.boost_pick(pick.inst.uid)
	t.check(g.pick_str(pick) == 3, "boost +1")
	g.end_turn()
	if g.phase == "CHOICE": g.choose(g.hand[0].uid)
	t.check(g.pick_str(g.installed[0]) == 3, "BOOST-002: the boost is still there next turn")
	var pid: int = int(g.installed[0].inst.uid)
	g.unload(pid)
	t.check(g._installed_entry(pid).is_empty(), "BOOST-002: uninstalled")
	var again: Dictionary = g._find(g.discard, pid)
	if not again.is_empty():
		g.discard.erase(again); g.hand.append(again); g.bw = 20; g.play_card(pid)
		t.check(g.pick_str(g._installed_entry(pid)) == 2, "BOOST-002: reinstalled, the boost is gone")
	# HARDEN, SHIELD_BREAK, RETALIATE
	var ice: Dictionary = g.enc.ice[1]
	var before := g.ice_str(1)
	g.acting_ice = ice
	g._apply_effect({"k": "HARDEN", "v": 1})
	t.check(g.ice_str(1) == before + 1, "SUB-001: HARDEN +1 STR")
	g.shield = 5
	g._apply_effect({"k": "SHIELD_BREAK"})
	t.check(g.shield == 0, "SUB-001: SHIELD BREAK")
	ice.broken[0] = true
	var r: Dictionary = g.effect_value(ice, {"k": "RETALIATE", "v": 2})
	t.check(r.dmg == 2, "SUB-001: RETALIATE 2 with one broken = PULP 2")
	ice["lethal"] = true
	t.check(g.effect_value(ice, {"k": "RETALIATE", "v": 2}).dmg == 2, "DEADLOCK-PAIN-001: LETHAL doesn't double RETALIATE")
	var v := g.vitae
	g.shield = 0
	g._apply_effect(g.effect_value(ice, {"k": "RETALIATE", "v": 2}))
	t.check(v - g.vitae == 2, "RETALIATE deals its PULP (2, not doubled)")

func test_defrag_amend() -> void:
	var g := opening(8)
	g.bw = 5
	var d: int = t.put_in_hand(g, "DEFRAG")
	var n := g.hand.size()
	t.check(g.play_card(d) and g.phase == "CHOICE" and g.pending.kind == "discard", "DEFRAG-001: asks for a discard")
	g.choose(g.hand[0].uid)
	t.check(g.phase == "PLAYER" and g.hand.size() == n - 2 + 2, "DEFRAG-001: discard 1, then draw 2 (hand %d)" % g.hand.size())
	# AMEND-001 on the final Node
	var h := Game.new(9)
	h.new_run()
	h.row = 2
	h.available = [0]
	h.enter_node(0)
	if h.phase == "READY_RIG":
		h.choose_ready_rig(t.uid_of(h, h.draw_pile, "FORTRESS_ICEPICK"))
	t.check(h.enc.ice.map(func(i): return i.id) == ["CONSENT_FORM", "TERMS_OF_SERVICE"], "AMEND-001: CONSENT FORM supports TERMS OF SERVICE")
	h.acting_ice = h.enc.ice[0]
	h._apply_effect({"k": "AMEND", "v": 2})
	t.check(h.effect_value(h.enc.ice[1], {"k": "PULP", "v": 4}).v == 6, "AMEND +2 on the ICE to its right")
	h.response_finish()
	t.check(h.effect_value(h.enc.ice[1], {"k": "PULP", "v": 4}).v == 4, "AMEND lasts one response")

func test_riders() -> void:
	var g := opening(10)
	g.acting_ice = g.enc.ice[1]
	var n := g.hand.size()
	var rider := {"k": "TRACE", "v": 2, "then": [{"k": "DISCARD", "v": 1}]}
	g._apply_effect(rider)
	t.check(g.enc.pending_discard == 1, "RIDER-001: TRACE lands, so its DISCARD rider happens")
	g.enc.pending_discard = 0
	g.enc["jammer"] = 2
	var tr := g.trace
	g._apply_effect(rider)
	t.check(g.trace == tr and g.enc.pending_discard == 0, "JAMMER: TRACE adds 0 and the rider doesn't happen")
	t.check(CardDB.CORE_POOL.has("JAMMER"), "JAMMER is a core reward")
