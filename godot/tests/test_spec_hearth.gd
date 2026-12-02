extends SceneTree
## HEARTH-001 spec test (designer brief 2026-11-29; ICE-007 identity, GUARD-001). Expectations are literals from the brief:
##   Row 16 on every generated HALCYON map: one layer, left to right SMART SPEAKER (TUMBLER, 2 slots, STR 3: S1 INSERT 1 SPAM
##   → draw · S2 TRACE 2), THERMOSTAT (TUMBLER, 2 slots, STR 3: S1 PULP 2 · S2 GUARD 3 → THE HEARTH S4), THE HEARTH (VOID,
##   STR 6: S1 TRACE 3 ▸ DISCARD 1 · S2 PULP 3 · S3 DEADLOCK · S4 DEADLOCK). Supports start with both keys visible; THE
##   HEARTH starts concealed. Reserve baseline 80, rolled ×0.8–1.2 (64–96).
##   GUARD: a successful break of S4 while THERMOSTAT S2 is active and unbroken = one immediate PULP 3 (SHIELD first);
##   breaking S2 first avoids it, S1 doesn't; never on reveal, S3, a failed break, a response or after the BREACH; follows
##   S4 after Black ICE joins. Final DEADLOCK: GUARD first; survive → BREACHED and VITAE = max (raised max included), once.
##   Victory: +100 CRED once when the encounter ends after the BREACH, on top of extraction (25 extracted → 125), barcode
##   at completion, payload 1 of 3 Ghostware (1 HALCYON, 2 general), active at once. Fatal GUARD: no rewards.
##   DEADLOCK-PAIN-001 (designer 2026-12-02): the PARTING SHOT is retired; after the BREACH, END TURN fires nothing.

var passed := 0
var failed := 0

func check(ok: bool, what: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("FAIL: " + what)

func _initialize() -> void:
	data()
	map_and_entry()
	guard_basics()
	guard_never_independent()
	guard_black_ice()
	trace_rider()
	heal()
	fatal_guard()
	breach_fires_nothing()
	victory_and_rewards()
	print("SPEC HEARTH: %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))

## A RIOT fight (no READY RIG pause) on the real row-16 Node of map 0.
func fight(seed := 5) -> Game:
	var g := Game.new(seed)
	g.new_run("RIOT")
	g.use_generated_map(0)
	g.row = 14; g.available = [0]; g.phase = "MAP"
	g.enter_node(0)
	g.vitae = 60; g.max_vitae = 60; g.shield = 0
	return g

func idx(g: Game, id: String) -> int:
	for k in g.enc.ice.size():
		if g.enc.ice[k].id == id: return k
	return -1

func hits(g: Game) -> Array:
	return g.events.filter(func(e): return String(e.t) == "GUARD_HIT")

func data() -> void:
	var sp := IceDB.def("SMART_SPEAKER")
	check(sp.type == "TUMBLER" and int(sp.slots) == 2 and int(sp.str) == 3, "SMART SPEAKER: TUMBLER, 2 slots, STR 3")
	check(sp.subs == [[{"k": "INSERT", "card": "SPAM", "to": "draw", "v": 1}], [{"k": "TRACE", "v": 2}]], "SMART SPEAKER keys: INSERT 1 SPAM → draw · TRACE 2 (separate)")
	var th := IceDB.def("THERMOSTAT")
	check(th.type == "TUMBLER" and int(th.slots) == 2 and int(th.str) == 3, "THERMOSTAT: TUMBLER, 2 slots, STR 3")
	check(th.subs[0] == [{"k": "PULP", "v": 2}], "THERMOSTAT S1 PULP 2")
	check(th.subs[1].size() == 1 and th.subs[1][0].k == "GUARD" and int(th.subs[1][0].v) == 3 and th.subs[1][0].link == "THE_HEARTH" and int(th.subs[1][0].link_sub) == 3, "THERMOSTAT S2 GUARD 3 → THE HEARTH S4")
	var h := IceDB.def("THE_HEARTH")
	check(h.type == "VOID" and int(h.str) == 6 and h.subs.size() == 4, "THE HEARTH: VOID, STR 6, four keys")
	check(h.subs[0] == [{"k": "TRACE", "v": 3, "then": [{"k": "DISCARD", "v": 1}]}], "S1 TRACE 3 ▸ DISCARD 1")
	check(h.subs[1] == [{"k": "PULP", "v": 3}] and h.subs[2] == [{"k": "DEADLOCK"}] and h.subs[3] == [{"k": "DEADLOCK"}], "S2 PULP 3 · S3 DEADLOCK · S4 DEADLOCK (one break each)")
	check(not h.has("passive") and not h.has("ability") and not th.has("ability"), "no automatic STR growth or THERMOSTAT boost")
	check(not sp.subs.any(func(x): return Game._has_deadlock(x)) and not th.subs.any(func(x): return Game._has_deadlock(x)), "neither support has a DEADLOCK")

func map_and_entry() -> void:
	for k in 20:
		var g := Game.new(7)
		g.new_run()
		g.use_generated_map(k)
		var n: Dictionary = g.map_rows[15][0]
		check(g.map_rows[15].size() == 1 and n.get("central", false) and n.kind == "ICE", "map %d: row 16 is the one Central Node" % k)
		check(n.layers.size() == 1 and n.layers[0].ice == ["SMART_SPEAKER", "THERMOSTAT", "THE_HEARTH"], "map %d: one layer, SMART SPEAKER, THERMOSTAT, THE HEARTH" % k)
		var r := int(n.layers[0].reserve)
		check(r >= 64 and r <= 96, "map %d: reserve %d within 64–96" % [k, r])
	var g := fight()
	check(g.phase == "PLAYER" and g.enc.ice.map(func(x): return x.id) == ["SMART_SPEAKER", "THERMOSTAT", "THE_HEARTH"], "entering row 16 starts the three-ICE fight")
	check([g.ice_str(0), g.ice_str(1), g.ice_str(2)] == [3, 3, 6], "printed STR 3 / 3 / 6, no tier increase")
	check(g.active_subs(0) == [0, 1] and g.active_subs(1) == [0, 1] and g.enc.ice[0].seen == [true, true] and g.enc.ice[1].seen == [true, true], "both supports start with both keys visible and active")
	# VOID-002 (designer 2026-12-01): a VOID starts each encounter with S1 revealed; THE HEARTH's other three stay concealed.
	check(g.enc.ice[2].seen == [true, false, false, false], "THE HEARTH starts with S1 revealed, the other three keys concealed")
	check(String(g.node.name) == "THE HEARTH" and g.node.layers.size() == 1, "the Node is THE HEARTH, one layer")

func guard_basics() -> void:
	# Live GUARD: breaking S4 costs PULP 3, SHIELD first.
	var g := fight()
	g._probe_reveal_all(2)
	g.shield = 1
	g.events.clear()
	g._do_break(2, 3)
	check(g.vitae == 58 and g.shield == 0 and hits(g).size() == 1, "S4 with GUARD live: PULP 3, 1 to SHIELD, 2 to VITAE")
	check(not g.enc.breached, "S4 alone doesn't BREACH")
	# S4 before S3 fires; S3 never does.
	g.events.clear()
	g._do_break(2, 2)
	check(hits(g).is_empty() and g.enc.breached, "breaking S3 never fires GUARD; both locks broken → BREACH")
	# GUARD disarmed first.
	var a := fight()
	a._probe_reveal_all(2)
	a._do_break(1, 1)
	a.events.clear()
	a._do_break(2, 3)
	check(a.vitae == 60 and hits(a).is_empty(), "THERMOSTAT S2 broken first: no GUARD hit")
	# THERMOSTAT S1 broken: GUARD still live.
	var b := fight()
	b._probe_reveal_all(2)
	b._do_break(1, 0)
	b._do_break(2, 3)
	check(b.vitae == 57, "THERMOSTAT S1 broken: GUARD stays active (PULP 3)")
	# A failed break doesn't fire it, nor does a reveal.
	var c := fight()
	c.events.clear()
	c._probe_reveal_all(2)
	check(hits(c).is_empty(), "revealing S4 doesn't fire GUARD")
	c.bw = 0
	check(not c.break_sub(2, 3) and c.vitae == 60 and hits(c).is_empty(), "a failed break of S4 doesn't fire GUARD")

func guard_never_independent() -> void:
	# Responses with S4 unbroken and GUARD live: GUARD never fires; THERMOSTAT S2 never queues.
	var g := fight()
	g.vitae = 999; g.max_vitae = 999
	for t in 4:
		g.events.clear()
		g.end_turn()
		check(hits(g).is_empty(), "response %d: GUARD doesn't fire on its own" % (t + 1))
		if g.phase != "PLAYER": break
	var q := g.response_preview().filter(func(st): return st.ice == 1 and st.sub == 1)
	check(q.size() == 1 and Game._inert(q[0].effects), "THERMOSTAT S2 is in the preview but inert (never queued)")
	# BREACH with S4 first under live GUARD (one hit), then END TURN: no second hit, and nothing else fires.
	var p := fight()
	p._probe_reveal_all(2)
	p._do_break(2, 3)
	p._do_break(2, 2)
	check(p.enc.breached and hits(p).size() == 1, "one GUARD hit on the way to BREACH")
	p.events.clear()
	var v: int = p.vitae
	p.end_turn()
	check(hits(p).is_empty(), "END TURN after the BREACH never fires GUARD")
	check(p.response_queue.is_empty() and p.phase != "RESPONSE", "no response after the BREACH")
	check(p.vitae == v, "DEADLOCK-PAIN-001: nothing fires after the BREACH (VITAE %d → %d)" % [v, p.vitae])

func guard_black_ice() -> void:
	var g := fight()
	g._probe_reveal_all(2)
	var hearth: Dictionary = g.enc.ice[2]
	g._add_black_ice()
	var h := idx(g, "THE_HEARTH")
	check(h == 3 and is_same(g.enc.ice[h], hearth), "Black ICE joins on the left; THE HEARTH moves to 4")
	check(is_same(g.guard_for(hearth, 3).get("ice", {}), g.enc.ice[idx(g, "THERMOSTAT")]), "GUARD still targets THE HEARTH's S4 by instance")
	g._do_break(h, 3)
	check(g.vitae == 57, "GUARD fires on S4 after Black ICE insertion")

func trace_rider() -> void:
	var g := fight()
	var hearth: Dictionary = g.enc.ice[2]
	var s1: Dictionary = IceDB.def("THE_HEARTH").subs[0][0]
	# SMART SPEAKER's TRACE lands; THE HEARTH S1's TRACE is stopped: no DISCARD.
	g.acting_ice = g.enc.ice[0]
	g._apply_effect(g.effect_value(g.enc.ice[0], {"k": "TRACE", "v": 2}))
	g.enc["jammer"] = 1
	g.acting_ice = hearth
	var d0: int = int(g.enc.pending_discard)
	g._apply_effect(g.effect_value(hearth, s1))
	check(int(g.enc.pending_discard) == d0, "S1 with zero TRACE landing: no DISCARD, even after SMART SPEAKER's TRACE landed")
	g._apply_effect(g.effect_value(hearth, s1))
	check(int(g.enc.pending_discard) == d0 + 1, "S1 with TRACE landing: DISCARD 1 queued")

func heal() -> void:
	var g := fight()
	g.add_ghostware("NEURAL_BUFFER")   # +6 max VITAE
	check(g.max_vitae == 66, "max VITAE raised to 66")
	g.vitae = 20; g.shield = 4; g.trace = 17
	g._probe_reveal_all(2)
	g._do_break(1, 1)   # disarm GUARD
	g._do_break(2, 2)
	g.events.clear()
	g._do_break(2, 3)
	check(g.enc.breached and g.vitae == 66, "BREACH heal: VITAE to the raised maximum (66)")
	check(g.shield == 4 and g.trace == 17, "SHIELD and TRACE preserved by the heal")
	check(g.events.filter(func(e): return e.t == "BREACH_HEAL").size() == 1 and int(g.events.filter(func(e): return e.t == "BREACH_HEAL")[0].amount) == 46, "one BREACH_HEAL event, +46")
	# Breaking more keys after BREACH never heals again.
	g.vitae = 30
	g._do_break(0, 0)
	check(g.vitae == 30, "no second heal")

func fatal_guard() -> void:
	var g := fight()
	g._probe_reveal_all(2)
	g._do_break(2, 2)
	g.vitae = 3; g.shield = 0
	g.events.clear()
	g._do_break(2, 3)
	check(g.phase == "DEAD" and g.vitae == 0, "a fatal GUARD hit on the final lock ends the run")
	check(not g.enc.breached and g.events.filter(func(e): return e.t == "BREACH_HEAL").is_empty(), "no BREACH, no heal after a fatal GUARD hit")
	check(g.punch_cards.is_empty() and g.payload_options.is_empty(), "no rewards after a fatal GUARD hit")

## DEADLOCK-PAIN-001 (was the fatal PARTING SHOT case): at 1 VITAE with THERMOSTAT S1 PULP 2 and THE HEARTH S2 PULP 3 live,
## END TURN after the BREACH fires nothing, so the Rustler survives and the victory follows.
func breach_fires_nothing() -> void:
	var g := fight()
	g._probe_reveal_all(2)
	g._do_break(1, 1); g._do_break(2, 2); g._do_break(2, 3)
	g.trace_gained_node = 1   # not a clean Node (keeps the +5 clean bonus out of the sum)
	var cred0: int = g.cred
	var t0: int = g.trace
	g.vitae = 1; g.shield = 0   # after the heal: THERMOSTAT S1 PULP 2 and THE HEARTH S2 PULP 3 are live
	g.end_turn()
	check(g.phase == "PAYLOAD" and g.vitae == 1 and g.trace == t0, "nothing fires after the BREACH: the Rustler survives at 1 VITAE (%s, VITAE %d)" % [g.phase, g.vitae])
	check(g.cred - cred0 == 100 and g.punch_cards == ["HALCYON"] and g.payload_options.size() == 3, "the victory CRED, barcode and payload follow")

func clear(g: Game) -> void:
	g._probe_reveal_all(2)
	g._do_break(1, 1); g._do_break(1, 0)
	g._do_break(0, 0); g._do_break(0, 1)
	g._do_break(2, 0); g._do_break(2, 1); g._do_break(2, 2); g._do_break(2, 3)

func victory_and_rewards() -> void:
	for extracted in [0, 25]:
		var g := fight()
		g.trace_gained_node = 1   # not a clean Node (keeps the +5 clean bonus out of the sum)
		if extracted > 0: g.extract(extracted)
		var cred0: int = g.cred - extracted
		clear(g)
		check(g.enc.breached and g.punch_cards.is_empty(), "%d extracted: BREACH grants no barcode yet" % extracted)
		g.end_turn()
		check(g.phase == "PAYLOAD", "%d extracted: the encounter ends after the BREACH and opens the payload" % extracted)
		check(g.cred - cred0 == extracted + 100, "%d extracted: %d CRED from extraction and the victory bonus" % [extracted, extracted + 100])
		check(g.punch_cards == ["HALCYON"], "%d extracted: the HALCYON Signal barcode at completion" % extracted)
		var po: Array = g.payload_options
		check(po.size() == 3 and po.filter(func(id): return String(CardDB.GHOSTWARE[id].set) == "HALCYON").size() == 1 and po.filter(func(id): return String(CardDB.GHOSTWARE[id].set) == "GENERAL").size() == 2, "payload: 1 HALCYON + 2 general Ghostware (%s)" % [po])
		var cards := g.reward_options.duplicate()
		check(cards.size() == 3, "the card reward is rolled too (%s)" % [cards])
		# Repeated completion callbacks change nothing.
		var c1: int = g.cred
		g._central_rewards()
		g._finish_node(true)
		check(g.cred == c1 and g.punch_cards.size() == 1, "repeated completion callbacks don't duplicate CRED or the barcode")
		var pick: String = po.filter(func(id): return id != "ONE_TRICK")[0]   # ONE TRICK can refuse the card reward by design
		g.choose_payload(pick)
		check(g.ghostware.has(pick) and g.phase == "REWARD", "the chosen Ghostware is active at once; the card reward follows")
		var other: String = po.filter(func(id): return id != pick)[0]
		g.choose_payload(other)
		check(not g.ghostware.has(other), "a second payload pick is refused")
		var deck: int = g.run_deck.size()
		g.choose_reward(String(cards[0]))
		check(g.run_deck.size() == deck + 1 and g.phase == "SLICE_DONE", "card added; the run moves on (no escape) (deck %d → %d, phase %s)" % [deck, g.run_deck.size(), g.phase])
		check(g.cred == c1, "no extra CRED after the reward")
