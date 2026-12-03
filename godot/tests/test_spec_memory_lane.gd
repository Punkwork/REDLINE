extends SceneTree
## MEMORY-LANE-001 spec test (designer brief 2026-11-28; MINIBOSS-002). Expectations are literals from the brief:
##   MEMORY LANE: FORTRESS, printed STR 8; S1 PULP 3 · S2 TRACE 2 + INSERT 1 SPAM → draw (one key; SPAM whether or not
##   the TRACE lands) · S3 HARDEN 1 · S4 PULP 4 · S5 DEADLOCK ×2 (PULP 2 added on that key: DEADLOCK-PAIN-001, PLAYTEST-ICE-001). HALCYON's row-9 mini-boss: one layer, sole ICE,
##   mini-boss reserve base 53 (±20%). FOND MEMORIES: after the 2nd, 4th, 6th… completed Corporation Response, 2 MEMORY
##   into the draw pile (batches 0, 2, 0, 2, 0, 2); PURGE, BLACKOUT and the PARTING SHOT don't count; once per response,
##   animated or headless. MEMORY: unplayable Bloatware; each in hand at END TURN (CACHED too) removes 2 SHIELD, floored
##   at 0, no VITAE damage, before incoming damage. DEFRAG discards it (can return); UNINSTALLER burns it for good; Node
##   exit purges it. Rewards: choose 1 of 3 rare cards + 1 Ghostware + 1 CAP, once; none after a fatal PARTING SHOT.

var passed := 0
var failed := 0

func check(ok: bool, what: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("FAIL: " + what)

func _initialize() -> void:
	data()
	map()
	cadence()
	skipped_and_duplicates()
	animated()
	compound_and_deadlock()
	shield()
	removal()
	breach_and_rewards()
	cleanup()
	print("SPEC MEMORY LANE: %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))

## A RIOT fight with MEMORY LANE (no READY RIG pause), as the row-9 mini-boss Node.
func fight(seed := 3) -> Game:
	var g := Game.new(seed)
	g.new_run("RIOT")
	g.node = {"id": "MB", "kind": "ICE", "name": "MEMORY LANE", "miniboss": true, "tier": "MINI-BOSS",
		"layers": [{"ice": ["MEMORY_LANE"], "reserve": 53}], "next": [0]}
	g._start_ice_node()
	g.phase = "PLAYER"; g.pending = {}
	g.vitae = 999; g.max_vitae = 999
	return g

func memories(g: Game) -> int:
	var n := 0
	for pile in [g.hand, g.draw_pile, g.discard, g.burned]:
		n += pile.filter(func(c): return String(c.id) == "MEMORY").size()
	return n

func in_hand(g: Game, id: String) -> Dictionary:
	var c: Dictionary = g._new_inst(id)
	g.hand.append(c)
	return c

## Break every non-DEADLOCK key so a response deals nothing (DEADLOCK fires nothing).
func quiet(g: Game) -> void:
	for s in 4: if not g.enc.ice[0].broken[s]: g._do_break(0, s)

func data() -> void:
	var d := IceDB.def("MEMORY_LANE")
	check(d.type == "FORTRESS" and int(d.str) == 8 and d.subs.size() == 5, "MEMORY LANE: FORTRESS, STR 8, five keys")
	check(d.subs[0] == [{"k": "PULP", "v": 3}], "S1 PULP 3")
	check(d.subs[1].size() == 2 and d.subs[1][0].k == "TRACE" and int(d.subs[1][0].v) == 2 and not d.subs[1][0].has("then") and d.subs[1][1].k == "INSERT" and d.subs[1][1].card == "SPAM" and d.subs[1][1].to == "draw" and int(d.subs[1][1].v) == 1, "S2 TRACE 2 + INSERT 1 SPAM → draw, one key, SPAM not a rider")
	check(d.subs[2] == [{"k": "HARDEN", "v": 1}], "S3 HARDEN 1")
	check(d.subs[3] == [{"k": "PULP", "v": 4}], "S4 PULP 4")
	# DEADLOCK-PAIN-001 / PLAYTEST-ICE-001 (proposed): the DEADLOCK shares its key with a mild threat, PULP 2.
	check(d.subs[4] == [{"k": "PULP", "v": 2}, {"k": "DEADLOCK", "v": 2}], "S5 PULP 2 + DEADLOCK ×2")
	check(String(d.get("signature", "")) == "FOND_MEMORIES" and not d.has("passive") and not d.has("ability"), "FOND MEMORIES is a signature attack, not a subroutine or passive")
	var m := CardDB.def("MEMORY")
	check(m.type == "BLOATWARE" and m.get("unplayable", false), "MEMORY: unplayable Bloatware")
	var g := fight()
	var c := in_hand(g, "MEMORY")
	g.bw = 10
	check(not g.can_play(c.uid).ok and not g.play_card(c.uid) and g.bw == 10, "MEMORY can't be played or cleared for BW")

func map() -> void:
	var data_v: Variant = JSON.parse_string(FileAccess.get_file_as_string(Game.MAP_DATA))
	var seen := 0
	for k in 20:
		var g := Game.new(7)
		g.new_run()
		g.use_generated_map(k)
		var raw: Dictionary = data_v.maps[k]
		for i in g.map_rows[8].size():
			var n: Dictionary = g.map_rows[8][i]
			var want_next: Array = (raw.rows[8][i].next as Array)
			check(n.next.size() == want_next.size(), "map %d row 9 Node %d keeps its onward links" % [k, i])
			if not n.get("miniboss", false):
				check(n.get("tier", "") == "T2" and n.layers.size() == 2, "map %d: the other row-9 Nodes stay Tier 2 ICE" % k)
				continue
			seen += 1
			check(n.kind == "ICE" and n.name == "MEMORY LANE" and n.layers.size() == 1 and n.layers[0].ice == ["MEMORY_LANE"], "map %d: the Mini-Boss is MEMORY LANE, one encounter, sole ICE" % k)
			var r := int(n.layers[0].reserve)
			check(r >= 42 and r <= 64, "map %d: reserve %d within 53 ± 20%%" % [k, r])
			check(not g.map_visible(8, i), "map %d: the Mini-Boss is hidden at the start of a run (MAP-UI-004)" % k)
	# MAP-005 (designer 2026-12-01): row 9 is the Mini-Boss alone on every map, so every route meets MEMORY LANE.
	check(seen == 20, "MAP-005: MEMORY LANE is row 9 on all 20 maps (%d)" % seen)
	# Entering: name and ICE revealed, the fight starts at once (mandatory), one layer.
	var e := Game.new(7)
	e.new_run("RIOT")
	e.use_generated_map(0)
	var at := -1
	for k in 20:
		e.use_generated_map(k)
		for i in e.map_rows[8].size():
			if e.map_rows[8][i].get("miniboss", false): at = i
		if at >= 0: break
	e.row = 7; e.available = [at]
	e.enter_node(at)
	check(e.phase == "PLAYER" and e.enc.ice.size() == 1 and e.enc.ice[0].id == "MEMORY_LANE" and e.node.layers.size() == 1, "entering the Mini-Boss starts MEMORY LANE at once")
	e.leave_node()
	check(e.phase == "PLAYER" and not e.enc.is_empty(), "no way out before the fight ends (mandatory)")

func cadence() -> void:
	var g := fight()
	quiet(g)
	var added := []
	for r in 6:
		var before := memories(g)
		g.end_turn()
		check(g.phase == "PLAYER", "response %d completed" % (r + 1))
		added.append(memories(g) - before)
	check(added == [0, 2, 0, 2, 0, 2], "batches over responses 1–6: 0, 2, 0, 2, 0, 2 (%s)" % [added])
	check(int(g.enc.responses_done) == 6 and int(g.enc.fond_batches) == 3, "6 responses counted, 3 batches")
	# The already-drawn hand: the batch goes into the draw pile, not the hand drawn before the response.
	var h := fight(11)
	quiet(h)
	h.end_turn()
	var hand_mem := h.hand.filter(func(c): return c.id == "MEMORY").size()
	var draw_mem := h.draw_pile.filter(func(c): return c.id == "MEMORY").size()
	h.end_turn()
	check(h.hand.filter(func(c): return c.id == "MEMORY").size() == hand_mem and h.draw_pile.filter(func(c): return c.id == "MEMORY").size() == draw_mem + 2, "the batch goes into the draw pile; the hand drawn before the response is unchanged")
	# A response whose threat keys are all broken still counts.
	check(int(h.enc.responses_done) == 2, "a response with every threat key broken still counts")
	# SPAM FILTER (an insertion modifier) applies: the encounter's first Bloatware goes to the discard pile.
	var f := fight(12)
	quiet(f)
	f.rack.append(f._new_inst("SPAM_FILTER"))
	f.end_turn(); f.end_turn()
	check(f.discard.filter(func(c): return c.id == "MEMORY").size() >= 1, "SPAM FILTER sends the first MEMORY to the discard pile")

func skipped_and_duplicates() -> void:
	var g := fight()
	quiet(g)
	g.enc.blackout = true
	g.end_turn()
	check(int(g.enc.get("responses_done", 0)) == 0, "a BLACKOUT turn doesn't count")
	g.end_turn()
	check(int(g.enc.responses_done) == 1 and memories(g) == 0, "the next real response is the 1st")
	g.infect(0, "ROT", int(g.enc.purge_limit))
	g.end_turn()
	check(int(g.enc.responses_done) == 1, "a PURGE turn doesn't count")
	g.end_turn()
	check(int(g.enc.responses_done) == 2 and memories(g) == 2, "the 2nd real response fires the batch")
	var batches := int(g.enc.fond_batches)
	g.response_finish()   # a duplicate finish callback
	check(int(g.enc.fond_batches) == batches and memories(g) == 2, "a duplicate finish callback doesn't fire again")

func animated() -> void:
	var g := fight()
	quiet(g)
	g.animate = true
	var added := []
	for r in 4:
		var before := memories(g)
		g.end_turn()
		while not g.response_queue.is_empty(): g.response_step()
		g.response_finish()
		g.response_finish()   # the screen may call it again; FOND MEMORIES still fires once
		added.append(memories(g) - before)
	check(added == [0, 2, 0, 2], "animated path: 0, 2, 0, 2 (%s)" % [added])

func compound_and_deadlock() -> void:
	var g := fight()
	for s in [0, 2, 3]: g._do_break(0, s)
	var spam := g.draw_pile.filter(func(c): return c.id == "SPAM").size()
	var tr := g.trace
	g.enc.jammer = 1   # JAMMER stops the TRACE; the SPAM still goes in
	g.end_turn()
	check(g.trace == tr and (g.draw_pile + g.hand + g.discard).filter(func(c): return c.id == "SPAM").size() == spam + 1, "S2: TRACE stopped, SPAM still inserted")
	var b := fight()
	for s in [0, 2, 3]: b._do_break(0, s)
	b._do_break(0, 1)
	var tr2 := b.trace
	var spam2 := (b.draw_pile + b.hand + b.discard).filter(func(c): return c.id == "SPAM").size()
	b.end_turn()
	check(b.trace == tr2 and (b.draw_pile + b.hand + b.discard).filter(func(c): return c.id == "SPAM").size() == spam2, "S2 broken: neither TRACE nor SPAM")
	var d := fight()
	d._do_break(0, 4)
	check(not d.enc.ice[0].broken[4] and int(d.enc.ice[0].break_progress[4]) == 1, "S5: the first break leaves one lock")
	d._do_break(0, 4)
	check(d.enc.ice[0].broken[4], "S5: the second break opens it")

## Run END TURN on the animated path and stop before the next Rustler turn (SHIELD expires when it starts).
## Returns [SHIELD after END TURN's effects, SHIELD and VITAE after the response].
func end_turn_watch(g: Game) -> Array:
	g.animate = true
	g.end_turn()
	var after_memory := g.shield
	while not g.response_queue.is_empty(): g.response_step()
	return [after_memory, g.shield, g.vitae]

func shield() -> void:
	for case in [[6, 1, 4], [6, 2, 2], [1, 2, 0]]:
		var g := fight()
		quiet(g)
		for n in case[1]: in_hand(g, "MEMORY")
		g.shield = case[0]
		var v := g.vitae
		check(g.memory_shield_loss() == mini(case[0], 2 * case[1]), "forecast with %d SHIELD and %d MEMORY" % [case[0], case[1]])
		var w := end_turn_watch(g)
		# The live S5 key's PULP 2 (DEADLOCK-PAIN-001) then hits what SHIELD is left.
		check(w[0] == case[2] and w[1] == maxi(0, case[2] - 2) and w[2] == v - maxi(0, 2 - case[2]), "%d SHIELD, %d MEMORY: %d SHIELD left before S5's PULP 2 %s" % [case[0], case[1], case[2], w])
	var c := fight()
	quiet(c)
	var m := in_hand(c, "MEMORY")
	m.cached = true
	c.shield = 6
	check(end_turn_watch(c)[0] == 4, "a CACHED MEMORY still costs 2 SHIELD")
	var o := fight()
	quiet(o)
	o.draw_pile.append(o._new_inst("MEMORY")); o.discard.append(o._new_inst("MEMORY"))
	o.shield = 6
	check(o.memory_in_hand() == 0 and end_turn_watch(o)[0] == 6, "MEMORY outside the hand costs nothing")
	# Before incoming damage: 6 SHIELD, one MEMORY → 4 SHIELD, then S1 PULP 3 → 1, then S5 PULP 2 → 0 SHIELD and VITAE −1.
	var p := fight()
	for s in [1, 2, 3]: p._do_break(0, s)
	in_hand(p, "MEMORY")
	p.shield = 6
	var pv := p.vitae
	var pw := end_turn_watch(p)
	check(pw[0] == 4 and pw[1] == 0 and pw[2] == pv - 1, "MEMORY's loss comes before the response's PULP (6 → 4 → 1 → 0, VITAE −1) %s" % [pw])

func removal() -> void:
	var g := fight()
	quiet(g)
	var m := in_hand(g, "MEMORY")
	var df := in_hand(g, "DEFRAG")
	in_hand(g, "PULP_SHIELD")
	g.bw = 5
	check(g.play_card(df.uid) and g.phase == "CHOICE", "DEFRAG asks for a discard")
	g.choose(m.uid)
	check(g.discard.any(func(c): return c.uid == m.uid) and g.memory_in_hand() == 0, "DEFRAG discards the MEMORY (it can be drawn again)")
	var u := fight()
	quiet(u)
	var m2 := in_hand(u, "MEMORY")
	var un := in_hand(u, "UNINSTALLER")
	u.bw = 5
	u.play_card(un.uid)
	if u.phase == "CHOICE": u.choose(m2.uid)
	check(u.burned.any(func(c): return c.uid == m2.uid), "UNINSTALLER burns the MEMORY")
	u._end_ice_node()   # BURNED-002: BURNED lasts the Node; at its end only the run deck comes back
	check(not (u.discard + u.draw_pile + u.hand).any(func(c): return c.uid == m2.uid) and not u.run_deck.any(func(c): return c.uid == m2.uid), "a burned MEMORY stays out of circulation")

func breach_and_rewards() -> void:
	# Surviving full clear: the mini-boss package, once.
	var g := fight()
	in_hand(g, "MEMORY")
	g.shield = 6
	var gw := g.ghostware.size()
	var caps := g.caps.size()
	for s in 5: g._do_break(0, s)
	g._do_break(0, 4)
	check(g.enc.breached and g.phase == "PLAYER", "after the final DEADLOCK break: BREACHED, and you can still act")
	g.animate = true
	g.end_turn()
	check(g.shield == 4, "at END TURN MEMORY's loss resolves as the encounter ends")
	check(g.phase == "REWARD" and g.reward_options.size() == 3, "BREACH ends the encounter (DEADLOCK-PAIN-001): a choice of 3 cards (%s)" % [g.reward_options])
	check(g.reward_options.all(func(id): return String(CardDB.def(id).rarity) == "RARE"), "all 3 are rare (%s)" % [g.reward_options])
	check(g.ghostware.size() == gw + 1 and g.reward_ghostware != "", "plus 1 Ghostware (%s)" % g.reward_ghostware)
	check(g.caps.size() == caps + 1, "plus 1 CAP")
	g._miniboss_rewards()
	check(g.ghostware.size() == gw + 1 and g.caps.size() == caps + 1, "the package is given once")
	# DEADLOCK-PAIN-001: no PARTING SHOT, so live S1 and S4 can't kill after BREACH.
	var f := fight()
	f._do_break(0, 1); f._do_break(0, 2); f._do_break(0, 4); f._do_break(0, 4)
	check(f.enc.breached, "both locks broken: BREACHED with S1 and S4 still live")
	f.vitae = 3; f.shield = 0
	var fgw := f.ghostware.size()
	f.end_turn()
	check(f.phase == "REWARD" and f.vitae == 3 and f.ghostware.size() == fgw + 1, "no PARTING SHOT: BREACH at VITAE 3 survives and pays the package")

func cleanup() -> void:
	var g := fight()
	quiet(g)
	for r in 4: g.end_turn()
	check(memories(g) == 4, "4 MEMORY in the fight after 4 responses")
	g._end_ice_node()
	check(memories(g) == 0 and not g.run_deck.any(func(c): return c.id == "MEMORY"), "Node exit purges every MEMORY; none in the permanent deck")
	g.node = {"id": "N", "kind": "ICE", "name": "N", "layers": [{"ice": ["CAPTCHA"], "reserve": 15}], "next": [0]}
	g._start_ice_node()
	check(memories(g) == 0, "the next encounter starts without MEMORY")
	var r := fight()
	quiet(r)
	for k in 2: r.end_turn()
	r.new_run("RIOT")
	check(memories(r) == 0, "a fresh run has no MEMORY")
