extends SceneTree
## ICE-PUZZLE-001 / EXP-X014 spec test (Experimentation Bible EXP-S058–060; Core Rules §5.2 AMPLIFY-001, GUARD-001).
## Expectations are literals from the approved text and the designer's fixture answers (2026-12-01), not read back from
## the engine:
##   01A (EXP-S058): one FORTRESS STR 7 (ICE-PUZZLE-001b, designer 2026-12-01: was 4, "+3 STR"): S1 PULP = current STR · S2 DEADLOCK.
##   01B (EXP-S059): TUMBLER STR 3 (S1 AMPLIFY 2 → the adjacent main FORTRESS · S2 DEADLOCK) + the 01A FORTRESS.
##       Main effective STR 9, 7 once AMPLIFY breaks (ICE-PUZZLE-001b; was 6 and 4).
##   01C (EXP-S060): TUMBLER STR 3 (S1 GUARD 3 → middle ICE's AMPLIFY key · S2 DEADLOCK) + TUMBLER STR 3 (S1 AMPLIFY 2 →
##       main · S2 DEADLOCK) + FORTRESS STR 6 (S1 PULP = current STR · S2 DEADLOCK). Main 8, 6 once AMPLIFY breaks.
##   AMPLIFY: bonus applied once while unbroken, removed at once on break, never accumulates per response, never fires.
##   GUARD: breaking the protected AMPLIFY key while GUARD is live = one immediate PULP 3 (SHIELD first); GUARD broken
##       first = none; never in a response or after the BREACH; a fatal hit ends the run with no completion.
##   DEADLOCK-PAIN-001 (designer 2026-12-02): the PARTING SHOT is retired; after the BREACH, END TURN fires nothing and the
##       encounter ends. The fixtures themselves are unchanged (the designer is redesigning the puzzles).
##   Designer fixture answers: reserve 15; supports show both keys (2 of 2 slots); recharge FORTRESS 3, 01B AMPLIFY 2,
##       01C GUARD 3 / AMPLIFY 2; RECHARGE doesn't suspend AMPLIFY; reduction below 0 while amplified isn't banked;
##       on a generated map, the first three ordinary Tier 1 ICE Nodes entered (rows 2–8) are 01A, 01B, 01C;
##       a cleared puzzle Node gives the normal ICE Node reward (ICE-PUZZLE-001b, designer 2026-12-01; was none).

var passed := 0
var failed := 0

func check(ok: bool, what: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("FAIL: " + what)

func _initialize() -> void:
	data()
	starters_unchanged()
	puzzle_a()
	puzzle_b()
	puzzle_c()
	breach_ends_encounter()
	fatal_outcomes()
	sequential_carryover()
	map_placement()
	visible_model()
	print("SPEC PUZZLE 01: %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))

## One puzzle stage (0 = 01A, 1 = 01B, 2 = 01C) through the controlled-access map, as RIOT (no READY RIG pause).
func fight(stage: int, seed := 11, who := "RIOT") -> Game:
	var g := Game.new(seed)
	g.new_run(who)
	g.use_puzzle_map([stage])
	g.enter_node(0)
	if g.phase == "READY_RIG": g.skip_ready_rig()
	g.vitae = 30; g.max_vitae = 30; g.shield = 0
	return g

func idx(g: Game, id: String) -> int:
	for k in g.enc.ice.size():
		if g.enc.ice[k].id == id: return k
	return -1

func evs(g: Game, t: String) -> Array:
	return g.events.filter(func(e): return String(e.t) == t)

func pulp_of(g: Game, i: int) -> int:
	return int(g.effect_value(g.enc.ice[i], IceDB.def(g.enc.ice[i].id).subs[0][0]).v)

func data() -> void:
	var f := IceDB.def("PZ01_FORTRESS")
	check(f.type == "FORTRESS" and int(f.str) == 7, "01A/01B main: FORTRESS STR 7 (ICE-PUZZLE-001b)")
	check(f.subs == [[{"k": "PULP", "v": 0, "pulp_mode": "STR"}], [{"k": "DEADLOCK"}]], "main: S1 PULP = current STR · S2 DEADLOCK")
	var b := IceDB.def("PZ01B_AMPLIFIER")
	check(b.type == "TUMBLER" and int(b.str) == 3 and int(b.slots) == 2, "01B support: TUMBLER STR 3, 2 of 2 slots")
	check(b.subs == [[{"k": "AMPLIFY", "v": 2, "link": "PZ01_FORTRESS"}], [{"k": "DEADLOCK"}]], "01B support: S1 AMPLIFY 2 → main · S2 DEADLOCK")
	var cg := IceDB.def("PZ01C_GUARD")
	check(cg.type == "TUMBLER" and int(cg.str) == 3 and int(cg.slots) == 2, "01C left: TUMBLER STR 3, 2 of 2 slots")
	check(cg.subs == [[{"k": "GUARD", "v": 3, "link": "PZ01C_AMPLIFIER", "link_sub": 0}], [{"k": "DEADLOCK"}]], "01C left: S1 GUARD 3 → middle S1 (AMPLIFY) · S2 DEADLOCK")
	var ca := IceDB.def("PZ01C_AMPLIFIER")
	check(ca.type == "TUMBLER" and int(ca.str) == 3 and int(ca.slots) == 2 and ca.subs == [[{"k": "AMPLIFY", "v": 2, "link": "PZ01C_FORTRESS"}], [{"k": "DEADLOCK"}]], "01C middle: TUMBLER STR 3, S1 AMPLIFY 2 → main · S2 DEADLOCK")
	var cf := IceDB.def("PZ01C_FORTRESS")
	check(cf.type == "FORTRESS" and int(cf.str) == 6 and cf.subs == f.subs, "01C main: FORTRESS STR 6, same keys")
	check([int(f.recharge), int(b.recharge), int(cg.recharge), int(ca.recharge), int(cf.recharge)] == [3, 2, 3, 2, 3], "recharge: FORTRESS 3, 01B AMPLIFY 2, 01C GUARD 3 / AMPLIFY 2")
	for id in ["PZ01_FORTRESS", "PZ01B_AMPLIFIER", "PZ01C_GUARD", "PZ01C_AMPLIFIER", "PZ01C_FORTRESS"]:
		check(String(IceDB.def(id).get("status", "")) == "experimental", "%s is marked experimental" % id)
		check(not IceDB.TIER1.has(id) and not IceDB.TIER2.has(id), "%s is in no production tier pool" % id)
	var p: Array = IceDB.PUZZLE_01
	check(p.map(func(x): return x.id) == ["EXP-S058", "EXP-S059", "EXP-S060"], "three stages in order easy → intermediate → hard")
	check(p[0].ice == ["PZ01_FORTRESS"] and p[1].ice == ["PZ01B_AMPLIFIER", "PZ01_FORTRESS"] and p[2].ice == ["PZ01C_GUARD", "PZ01C_AMPLIFIER", "PZ01C_FORTRESS"], "formations left to right, main rightmost")
	check(p.all(func(x): return int(x.reserve) == 15), "reserve 15 each")

func starters_unchanged() -> void:
	var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/cards.json"))
	for who in ["GENERALIST", "ECHO", "RIOT", "VECTOR"]:
		var g := Game.new(3)
		g.new_run(who)
		g.use_puzzle_map([0, 1, 2])
		var ids: Array = g.run_deck.map(func(c): return String(c.id))
		var canon: Array = (raw.starters[who] as Array).map(func(x): return String(x))
		ids.sort(); canon.sort()
		check(ids == canon, "%s: the puzzle run deals the canonical starter deck from cards.json" % who)

func puzzle_a() -> void:
	var g := fight(0)
	check(g.phase == "PLAYER" and g.enc.ice.map(func(x): return x.id) == ["PZ01_FORTRESS"], "01A: one FORTRESS")
	check(int(g.enc.reserve) == 15, "01A: reserve 15")
	check(g.ice_str(0) == 7 and pulp_of(g, 0) == 7, "01A: STR 7, PULP forecast 7")
	check(VisibleStateAdapter.incoming_pulp(g) == 7, "01A: incoming PULP readout 7")
	g.reduce_ice_str(0, 2)
	check(g.ice_str(0) == 5 and pulp_of(g, 0) == 5 and VisibleStateAdapter.incoming_pulp(g) == 5, "01A: −2 STR → PULP forecast 5")
	var v: int = g.vitae
	g.end_turn()
	check(v - g.vitae == 5, "01A: the response deals the current STR (5), not the printed 7 (took %d)" % (v - g.vitae))

func puzzle_b() -> void:
	var g := fight(1)
	var a := idx(g, "PZ01B_AMPLIFIER")
	var m := idx(g, "PZ01_FORTRESS")
	check(a == 0 and m == 1, "01B: AMPLIFY support left of the main FORTRESS")
	check(g.active_subs(a) == [0, 1] and g.enc.ice[a].seen == [true, true], "01B: both support keys visible and active")
	check(g.ice_str(a) == 3 and g.ice_str(m) == 9 and pulp_of(g, m) == 9, "01B: main effective STR 9 (7 + AMPLIFY 2), PULP 9")
	check(VisibleStateAdapter.incoming_pulp(g) == 9, "01B: incoming PULP readout 9")
	# Not accumulated, never fired, unaffected by RECHARGE (the support recharges every 2nd response).
	g.vitae = 999; g.max_vitae = 999
	var q := g.response_preview().filter(func(st): return st.ice == a and st.sub == 0)
	check(q.size() == 1 and Game._inert(q[0].effects), "01B: AMPLIFY is inert in the response preview (never queued)")
	for t in 4:
		g.end_turn()
		if g.phase != "PLAYER": break
		check(g.ice_str(m) == 9, "01B: after response %d main STR still 9 (no accumulation, RECHARGE doesn't drop it)" % (t + 1))
	# Break AMPLIFY: −2 at once.
	var h := fight(1)
	h.events.clear()
	h._do_break(a, 0)
	check(h.ice_str(m) == 7 and pulp_of(h, m) == 7 and VisibleStateAdapter.incoming_pulp(h) == 7, "01B: AMPLIFY broken → main STR 7, PULP 7 at once")
	var off := evs(h, "AMPLIFY_OFF")
	check(off.size() == 1 and int(off[0].v) == 2 and String(off[0].target) == "PZ01_FORTRESS" and int(off[0].str) == 7, "01B: one AMPLIFY_OFF event (−2, now 7)")
	check(evs(h, "GUARD_HIT").is_empty(), "01B: no GUARD in this formation")
	# Breaking the support's DEADLOCK leaves AMPLIFY on.
	var d := fight(1)
	d._do_break(a, 1)
	check(d.ice_str(m) == 9, "01B: breaking the support's DEADLOCK keeps AMPLIFY (9)")
	# Reduction while amplified: not banked below 0.
	var z := fight(1)
	z.reduce_ice_str(m, 9)
	check(z.ice_str(m) == 0, "01B: −9 while amplified → 0")
	z._do_break(a, 0)
	check(z.ice_str(m) == 0, "01B: AMPLIFY broken after reaching 0 → stays 0 (no hidden debt)")
	var y := fight(1)
	y.reduce_ice_str(m, 7)
	check(y.ice_str(m) == 2, "01B: −7 while amplified → 2")
	y._do_break(a, 0)
	check(y.ice_str(m) == 0, "01B: then AMPLIFY broken → 0")

func puzzle_c() -> void:
	var g := fight(2)
	var gu := idx(g, "PZ01C_GUARD")
	var a := idx(g, "PZ01C_AMPLIFIER")
	var m := idx(g, "PZ01C_FORTRESS")
	check([gu, a, m] == [0, 1, 2], "01C: GUARD, AMPLIFY, main left to right")
	check(g.ice_str(m) == 8 and pulp_of(g, m) == 8, "01C: main effective STR 8, PULP 8")
	check(g.ice_str(gu) == 3 and g.ice_str(a) == 3, "01C: supports STR 3 (AMPLIFY only boosts the FORTRESS)")
	check(is_same(g.guard_for(g.enc.ice[a], 0).get("ice", {}), g.enc.ice[gu]), "01C: GUARD protects the AMPLIFY key (middle S1)")
	check(g.guard_for(g.enc.ice[a], 1).is_empty(), "01C: the AMPLIFY ICE's DEADLOCK is not GUARDed")
	# Break AMPLIFY through live GUARD: PULP 3, SHIELD first; STR 8 → 6.
	g.shield = 1
	g.events.clear()
	g._do_break(a, 0)
	check(g.shield == 0 and g.vitae == 28 and evs(g, "GUARD_HIT").size() == 1, "01C: AMPLIFY through live GUARD → PULP 3 (1 SHIELD, 2 VITAE)")
	check(g.ice_str(m) == 6 and pulp_of(g, m) == 6, "01C: main STR 6 after AMPLIFY breaks")
	# GUARD broken first: no hit.
	var s := fight(2)
	s._do_break(gu, 0)
	s.events.clear()
	s._do_break(a, 0)
	check(s.vitae == 30 and evs(s, "GUARD_HIT").is_empty() and s.ice_str(m) == 6, "01C: GUARD first, then AMPLIFY: no hit, main 6")
	# GUARD ICE's DEADLOCK broken: GUARD still live.
	var t := fight(2)
	t._do_break(gu, 1)
	t._do_break(a, 0)
	check(t.vitae == 27, "01C: GUARD ICE's DEADLOCK broken doesn't disarm GUARD (PULP 3)")
	# The AMPLIFY ICE's DEADLOCK: no GUARD.
	var u := fight(2)
	u.events.clear()
	u._do_break(a, 1)
	check(evs(u, "GUARD_HIT").is_empty() and u.ice_str(m) == 8, "01C: the AMPLIFY ICE's DEADLOCK isn't protected; main stays 8")
	# A failed break never fires GUARD.
	var w := fight(2)
	w.bw = 0
	w.events.clear()
	check(not w.break_sub(a, 0) and w.vitae == 30 and evs(w, "GUARD_HIT").is_empty(), "01C: a failed AMPLIFY break doesn't fire GUARD")
	# Responses: GUARD and AMPLIFY never fire on their own.
	var r := fight(2)
	r.vitae = 999; r.max_vitae = 999
	for k in 4:
		r.events.clear()
		r.end_turn()
		check(evs(r, "GUARD_HIT").is_empty() and r.ice_str(idx(r, "PZ01C_FORTRESS")) == 8, "01C: response %d: no GUARD, main still 8" % (k + 1))
		if r.phase != "PLAYER": break

func breach_ends_encounter() -> void:
	# 01B: break both DEADLOCKs with AMPLIFY and the main's PULP = STR (9) live, then END TURN: nothing fires.
	var g := fight(1)
	g._do_break(0, 1)
	g._do_break(1, 1)
	check(g.enc.breached, "01B: both DEADLOCKs broken → BREACH")
	g.vitae = 30; g.shield = 0
	g.events.clear()
	g.end_turn()
	check(30 - g.vitae == 0, "01B: nothing fires after the BREACH, not the main's PULP 9 nor AMPLIFY (took %d)" % (30 - g.vitae))
	# ICE-PUZZLE-001b (designer 2026-12-01): a cleared puzzle Node ends like any ICE Node, with the card reward.
	check(evs(g, "PUZZLE_DONE").size() == 1 and g.phase == "REWARD" and g.reward_options.size() == 3, "01B: completion recorded; the card reward screen (3 cards) follows (phase %s)" % g.phase)
	g.choose_reward("")
	check(g.phase == "SLICE_DONE", "01B alone: after the reward, the controlled run ends (phase %s)" % g.phase)
	# 01C: GUARD never fires after the BREACH, and nor does the main's PULP 8.
	var c := fight(2)
	c._do_break(0, 1)
	c._do_break(1, 1)
	c._do_break(2, 1)
	check(c.enc.breached, "01C: three DEADLOCKs broken → BREACH")
	c.vitae = 30; c.shield = 0
	c.events.clear()
	c.end_turn()
	check(evs(c, "GUARD_HIT").is_empty() and 30 - c.vitae == 0, "01C: nothing fires after the BREACH, no GUARD (took %d)" % (30 - c.vitae))

func fatal_outcomes() -> void:
	# Fatal GUARD hit: no completion.
	var g := fight(2)
	g.vitae = 2; g.shield = 0
	g._do_break(1, 0)
	check(g.phase == "DEAD", "01C: a fatal GUARD hit ends the run")
	check(evs(g, "PUZZLE_DONE").is_empty() and not g.enc.get("breached", false), "01C: no completion after a fatal GUARD hit")
	# DEADLOCK-PAIN-001 (was the fatal PARTING SHOT case): 01A's PULP 7 stays unbroken at 3 VITAE; nothing fires after the
	# BREACH, so the Node completes.
	var p := fight(0)
	p._do_break(0, 1)
	p.vitae = 3; p.shield = 0
	p.end_turn()
	check(p.phase == "REWARD" and p.vitae == 3 and evs(p, "PUZZLE_DONE").size() == 1, "01A: nothing fires after the BREACH; the Node completes at 3 VITAE (%s)" % p.phase)

func sequential_carryover() -> void:
	var g := Game.new(21)
	g.new_run("RIOT")
	g.use_puzzle_map([0, 1, 2])
	var deck_before: Array = g.run_deck.map(func(c): return String(c.id))
	var names := []
	for k in 3:
		g.enter_node(0)
		names.append(String(g.node.name))
		g.vitae = maxi(g.vitae, 20)
		for i in g.enc.ice.size():
			g._do_break(i, 1)
		g.shield = 0
		var before := {"vitae": g.vitae, "cred": g.cred, "trace": g.trace}
		g.end_turn()
		# ICE-PUZZLE-001b: each puzzle ends with the normal card reward; skipping it keeps the deck for this check.
		check(g.phase == "REWARD" and g.reward_options.size() == 3, "sequence %d: the card reward screen follows (phase %s)" % [k, g.phase])
		g.choose_reward("")
		check(g.phase in ["MAP", "SLICE_DONE"], "sequence %d: completed (phase %s)" % [k, g.phase])
		check(g.cred >= int(before.cred), "sequence %d: CRED carries (extraction kept)" % k)
		if k < 2: check(g.phase == "MAP" and g.available == [0], "sequence %d: next puzzle available" % k)
	check(names == ["PUZZLE 01A", "PUZZLE 01B", "PUZZLE 01C"], "sequence order 01A → 01B → 01C")
	check(g.phase == "SLICE_DONE", "sequence ends after 01C")
	check(g.run_deck.map(func(c): return String(c.id)) == deck_before, "sequence: rewards skipped, so no card added (deck unchanged)")
	check(g.caps.size() <= 3, "sequence: at most one CAP per cleared puzzle (the 20% chance)")

func map_placement() -> void:
	# The four-row slice map (test default) is untouched.
	var s := Game.new(5)
	s.new_run("RIOT")
	s.enter_node(0)
	check(not s.node.has("puzzle") and s.node.id == "COOKIE_BANNER", "slice map: no puzzle placement")
	var short_routes := 0
	for k in 20:
		var g := Game.new(100 + k)
		g.new_run("RIOT")
		g.use_generated_map(k)
		var untouched_late := true
		for ri in range(8, g.map_rows.size()):
			for n in g.map_rows[ri]:
				if n.has("puzzle"): untouched_late = false
		var seen := []
		var r := -1
		var avail := [0]
		while r + 1 < 8:
			# Greedy route: prefer an ICE Node.
			var row: Array = g.map_rows[r + 1]
			var pick: int = avail[0]
			for j in avail:
				if String(row[j].kind) == "ICE": pick = j; break
			g.row = r; g.available = avail; g.phase = "MAP"
			g.enter_node(pick)
			var n: Dictionary = g.node
			if r + 1 == 0:
				# OPEN-003 (merged 2026-12-01): row 1 offers 2 or 3 starting points (the Rustler's own start, COOKIE BANNER,
				# maybe another Rustler's); whichever is entered, it is a starting point, never a puzzle.
				var starts := ["COOKIE BANNER"] + IceDB.STARTS.values().map(func(x): return String(x.name))
				check(not n.has("puzzle") and starts.has(String(n.name)), "map %d: the row-1 starting point is unchanged (not a puzzle)" % k)
			elif n.has("puzzle"):
				seen.append(String(n.puzzle))
				check(n.layers.size() == 1 and n.layers[0].ice == IceDB.PUZZLE_01[seen.size() - 1].ice and int(n.layers[0].reserve) == 15, "map %d: %s formation and reserve 15" % [k, n.puzzle])
			if g.phase in ["PLAYER", "READY_RIG", "CHOICE"]: g._end_ice_node()
			r += 1
			avail = (n.next as Array).duplicate()
		check(seen == ["EXP-S058", "EXP-S059", "EXP-S060"].slice(0, seen.size()), "map %d: puzzles in order %s" % [k, str(seen)])
		if seen.size() < 3: short_routes += 1
		check(g.puzzle_stage == seen.size(), "map %d: puzzle_stage counts placements" % k)
		# Rows 9+ (Mini-Boss, Tier 2, boss) never become puzzles, even if entered.
		check(untouched_late, "map %d: rows 9–16 unchanged" % k)
		var mb: Array = g.map_rows[8].filter(func(n): return n.get("miniboss", false))
		var boss: Dictionary = g.map_rows[15][0]
		check(boss.layers[0].ice == ["SMART_SPEAKER", "THERMOSTAT", "THE_HEARTH"], "map %d: THE HEARTH unchanged" % k)
		check(mb.all(func(n): return n.layers[0].ice == ["MEMORY_LANE"]), "map %d: MEMORY LANE unchanged" % k)
	print("PUZZLE 01 map placement: %d of 20 greedy routes met fewer than three Tier 1 ICE Nodes" % short_routes)

func visible_model() -> void:
	# The AMPLIFY key and the amplified FORTRESS name each other with the existing link badge; the STR badge shows the +2.
	var g := fight(1)
	var ctrl := EncounterController.new(); ctrl.bind(g)
	var amp := VisibleStateAdapter.key_model(g, ctrl, 0, 0, 0, 0, false)
	check(String(amp.kind) == "AMPLIFY" and String(amp.badge) == "link", "AMPLIFY key: AMPLIFY kind with the link badge")
	check(String(amp.rules[0].text).contains("PUZZLE FORTRESS") and String(amp.rules[0].text).contains("+2"), "AMPLIFY rule names its target and +2")
	var im := VisibleStateAdapter.ice_model(g, ctrl, 1, 0)
	check(int(im.str) == 9 and int(im.str_delta) == 2, "main STR badge: 9, +2 over printed")
	check(String(im.passive).contains("AMPLIFIED") and String(im.passive).contains("PUZZLE AMPLIFIER"), "main's inspector chip names its AMPLIFY source")
	g._do_break(0, 0)
	var im2 := VisibleStateAdapter.ice_model(g, ctrl, 1, 0)
	check(int(im2.str) == 7 and int(im2.str_delta) == 0 and String(im2.passive) == "", "after the break: STR 7, no delta, no AMPLIFIED note")
	var c := fight(2)
	var cc := EncounterController.new(); cc.bind(c)
	var ck := VisibleStateAdapter.key_model(c, cc, 1, 0, 0, 0, false)
	check(ck.rules.any(func(x): return String(x.text).begins_with("GUARDED by PUZZLE GUARD")), "01C AMPLIFY key shows GUARDED by PUZZLE GUARD")
	var gk := VisibleStateAdapter.key_model(c, cc, 0, 0, 0, 0, false)
	check(String(gk.badge) == "link" and String(gk.rules[0].text).contains("PUZZLE AMPLIFIER's key S1"), "01C GUARD key names the AMPLIFY key it protects")
