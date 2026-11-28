extends SceneTree
## HEARTH-001 spec test: THE HEARTH, HALCYON's Central Node (designer brief 2026-11-28; ICE-007 identity, GUARD-001
## protection). Every expectation below is a literal from the brief (layout table, GUARD, BREACH heal, CRED and
## rewards), never read back from IceDB or the engine under test.
##
## Section P plays three scripted strategies on one seed with a plausible row-16 deck (rush through live GUARD,
## disable GUARD first, TRACE control) and prints a per-turn table: BW, VITAE, SHIELD, TRACE, CRED and the
## GUARD hit / BREACH heal / PARTING SHOT. Reproduce with:
##   godot --headless --path godot --script res://tests/test_hearth.gd

var passed := 0
var failed := 0

func check(ok: bool, what: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("FAIL: " + what)

## The brief's layout table, literally.
const LAYOUT := [
	{"id": "SMART_SPEAKER", "name": "SMART SPEAKER", "type": "TUMBLER", "slots": 2, "str": 3,
		"keys": [[{"k": "INSERT", "card": "SPAM", "to": "draw", "v": 1}], [{"k": "TRACE", "v": 2}]]},
	{"id": "THERMOSTAT", "name": "THERMOSTAT", "type": "TUMBLER", "slots": 2, "str": 3,
		"keys": [[{"k": "PULP", "v": 2}], [{"k": "GUARD", "v": 3}]]},
	{"id": "THE_HEARTH", "name": "THE HEARTH", "type": "VOID", "slots": 4, "str": 6,
		"keys": [[{"k": "TRACE", "v": 3, "then": [{"k": "DISCARD", "v": 1}]}], [{"k": "PULP", "v": 3}], [{"k": "DEADLOCK"}], [{"k": "DEADLOCK"}]]},
]
const VICTORY := 100
const CLEAN := 5   # Game.CLEAN_NODE_BONUS, a normal Node reward that also applies here

func _initialize() -> void:
	a1_route_and_layout()
	a2_reserve_range()
	b1_guard_hit_and_shield()
	b2_guard_avoided()
	b3_guard_follows_s4_after_black_ice()
	b4_guard_s4_before_s3_and_never_in_responses()
	b5_guard_non_triggers()
	b6_guard_card_break_and_fatal()
	c1_trace_rider()
	d1_heal_at_raised_max()
	d2_fatal_guard_no_heal_no_rewards()
	d3_fatal_parting_shot_no_rewards()
	e1_clear_zero_extraction()
	e2_clear_partial_extraction_and_no_duplicates()
	f1_presentation_models()
	p_playtests()
	print("HEARTH: %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))

# --- fixtures ---------------------------------------------------------------------------------

## A run on generated map `k`, entering the row-16 boss from row 15 (the route is not walked; the deck is the
## Generalist starter plus `extra`). The READY RIG (Generalist) installs `rig` when given, else is skipped.
func boss(seed_value: int = 7, k: int = 0, extra: Array = [], rig: String = "") -> Game:
	var g := Game.new(seed_value)
	g.new_run("GENERALIST")
	g.use_generated_map(k)
	for id in extra: g.run_deck.append(g._new_inst(id))
	g.row = 14
	g.available = [0]
	g.enter_node(0)
	if g.phase == "READY_RIG":
		var opts: Array = g.draw_pile.filter(func(c): return c.id == rig)
		if rig != "" and not opts.is_empty(): g.choose_ready_rig(opts[0].uid)
		else: g.skip_ready_rig()
	return g

## Install an Icepick straight into the rig (scripted cases), and give BW to spend.
func rig(g: Game, ids: Array, bw: int = 40) -> void:
	for id in ids: g.installed.append({"inst": g._new_inst(id), "boost": 0, "free_used": false})
	g.bw = bw

func idx(g: Game, id: String) -> int:
	for i in g.enc.ice.size():
		if g.enc.ice[i].id == id: return i
	return -1

func hearth(g: Game) -> int: return idx(g, "THE_HEARTH")
func thermo(g: Game) -> int: return idx(g, "THERMOSTAT")

func reveal_hearth(g: Game) -> void:
	g._probe_reveal_all(hearth(g))

func brk(g: Game, id: String, s: int) -> bool:
	return g.break_sub(idx(g, id), s)

## Resolve END TURN (and any DISCARD choice) until the encounter is over or the Rustler's next turn starts.
func end_turn(g: Game) -> void:
	g.end_turn()
	while g.phase == "CHOICE" and g.pending.get("kind", "") == "discard":
		g.choose(g.hand[0].uid)

# --- A: route, layout, reserve -------------------------------------------------------------------

func a1_route_and_layout() -> void:
	var wrong := []
	for k in 20:
		var g := Game.new(3)
		g.new_run()
		g.use_generated_map(k)
		var n: Dictionary = g.map_rows[15][0]
		if not n.get("central", false) or n.layers.size() != 1 or n.layers[0].ice != ["SMART_SPEAKER", "THERMOSTAT", "THE_HEARTH"]:
			wrong.append(k)
	check(wrong.is_empty(), "A1 every generated map's row 16 is one layer: SMART SPEAKER, THERMOSTAT, THE HEARTH (%s)" % [wrong])
	var g := boss()
	check(g.phase == "PLAYER" and g.node.get("central", false) and g.node.name == "THE HEARTH", "A1 the row-16 route enters THE HEARTH (%s)" % g.phase)
	check(g.enc.ice.size() == 3, "A1 one encounter with three ICE")
	for i in LAYOUT.size():
		var want: Dictionary = LAYOUT[i]
		var ice: Dictionary = g.enc.ice[i]
		var d := g.ice_definition(ice)
		check(ice.id == want.id and d.name == want.name and d.type == want.type, "A1 position %d is %s (%s)" % [i + 1, want.name, d.type])
		check(int(d.str) == want.str and g.ice_str(i) == want.str, "A1 %s printed STR %d, no tier increase (now %d)" % [want.name, want.str, g.ice_str(i)])
		check(d.subs.size() == want.keys.size(), "A1 %s has %d keys" % [want.name, want.keys.size()])
		for s in want.keys.size():
			var got := []
			for e in d.subs[s]:
				var c: Dictionary = e.duplicate(true)
				c.erase("link")
				got.append(c)
			check(JSON.stringify(got) == JSON.stringify(want.keys[s]), "A1 %s S%d = %s (got %s)" % [want.name, s + 1, JSON.stringify(want.keys[s]), JSON.stringify(got)])
		if want.type == "TUMBLER":
			check(int(d.slots) == 2 and g.active_subs(i) == [0, 1] and ice.seen == [true, true], "A1 %s starts with both keys visible and active" % want.name)
			check(not d.subs.any(func(sub): return Game._has_deadlock(sub)), "A1 %s has no DEADLOCK" % want.name)
		else:
			check(ice.seen == [false, false, false, false], "A1 THE HEARTH starts with all four keys concealed")
			check(not d.has("ability") and not d.has("passive"), "A1 THE HEARTH has no automatic STR growth")
	var link: Array = g.guard_target(g.enc.ice[1], 1)
	check(not link.is_empty() and is_same(link[0], g.enc.ice[2]) and int(link[1]) == 3, "A1 THERMOSTAT S2 GUARD links THE HEARTH S4")
	check(g.deadlock_count() == Vector2i(0, 2), "A1 two DEADLOCKs, one break each, both required")

func a2_reserve_range() -> void:
	var seen := {}
	var bad := []
	for sd in 40:
		for k in [0, 7, 19]:
			var g := Game.new(sd)
			g.new_run()
			g.use_generated_map(k)
			var r := int(g.map_rows[15][0].layers[0].reserve)
			seen[r] = true
			if r < 64 or r > 96: bad.append(r)
			# Rolled once at map build: entering keeps it; a rebuild with the same seed repeats it.
			var g2 := Game.new(sd)
			g2.new_run()
			g2.use_generated_map(k)
			if int(g2.map_rows[15][0].layers[0].reserve) != r: bad.append("repeat %d" % r)
	check(bad.is_empty(), "A2 THE HEARTH reserve is round(80 × 0.8–1.2): 64–96, fixed per seed (%s)" % [bad])
	check(seen.size() > 5, "A2 the reserve varies between runs (%d values)" % seen.size())
	var g := boss()
	check(int(g.enc.reserve) == int(g.node.layers[0].reserve), "A2 the encounter starts with the rolled reserve")

# --- B: GUARD ------------------------------------------------------------------------------------

func b1_guard_hit_and_shield() -> void:
	var g := boss()
	rig(g, ["VOID_ICEPICK"])
	reveal_hearth(g)
	g.vitae = 20; g.shield = 0
	check(brk(g, "THE_HEARTH", 2), "B1 break THE HEARTH S3 (no GUARD)")
	check(g.vitae == 20, "B1 breaking S3 doesn't trigger GUARD")
	check(brk(g, "THE_HEARTH", 3), "B1 GUARD never blocks the S4 break")
	check(g.events.any(func(e): return e.t == "GUARD_HIT" and int(e.pulp) == 3), "B1 GUARD_HIT event with PULP 3")
	check(g.enc.breached and g.vitae == g.max_vitae, "B1 survived: BREACHED and the heal follows the GUARD hit")
	var h := boss()
	rig(h, ["VOID_ICEPICK"])
	reveal_hearth(h)
	h.vitae = 20; h.shield = 2
	brk(h, "THE_HEARTH", 3)
	check(h.vitae == 19 and h.shield == 0, "B1 SHIELD absorbs the GUARD PULP before VITAE (20 → %d, SHIELD %d)" % [h.vitae, h.shield])

func b2_guard_avoided() -> void:
	var g := boss()
	rig(g, ["VOID_ICEPICK", "TUMBLER_ICEPICK"])
	reveal_hearth(g)
	g.vitae = 20; g.shield = 0
	check(brk(g, "THERMOSTAT", 1), "B2 break THERMOSTAT S2 (GUARD) first")
	brk(g, "THE_HEARTH", 3)
	check(not g.events.any(func(e): return e.t == "GUARD_HIT") and g.vitae == 20, "B2 S4 then breaks with no GUARD hit")
	var h := boss()
	rig(h, ["VOID_ICEPICK", "TUMBLER_ICEPICK"])
	reveal_hearth(h)
	h.vitae = 20; h.shield = 0
	brk(h, "THERMOSTAT", 0)
	check(h.active_subs(thermo(h)).has(1) and not h.enc.ice[thermo(h)].broken[1], "B2 breaking THERMOSTAT S1 leaves GUARD active")
	brk(h, "THE_HEARTH", 3)
	check(h.vitae == 17, "B2 with S1 broken, GUARD still hits (20 → %d)" % h.vitae)

func b3_guard_follows_s4_after_black_ice() -> void:
	var g := boss()
	rig(g, ["VOID_ICEPICK"])
	var target: Dictionary = g.enc.ice[hearth(g)]
	g._add_black_ice()
	check(g.enc.ice[0].id == "HOUSE_CALL" and hearth(g) == 3, "B3 Black ICE joins on the left; THE HEARTH moves to position 4")
	var link: Array = g.guard_target(g.enc.ice[thermo(g)], 1)
	check(is_same(link[0], target) and int(link[1]) == 3, "B3 the GUARD still targets the same THE HEARTH instance, key S4")
	reveal_hearth(g)
	g.vitae = 20; g.shield = 0
	brk(g, "THE_HEARTH", 3)
	check(g.vitae == 17, "B3 breaking S4 after the shift still triggers GUARD (20 → %d)" % g.vitae)
	# Black ICE already pending when an encounter starts (as after a strike in an earlier layer): linked at start.
	var p := boss()
	p.pending_black = true
	p._start_encounter()
	var pl: Array = p.guard_target(p.enc.ice[thermo(p)], 1)
	check(p.enc.ice[0].id == "HOUSE_CALL" and is_same(pl[0], p.enc.ice[hearth(p)]) and int(pl[1]) == 3, "B3 pending Black ICE at start: link still on THE HEARTH S4")

func b4_guard_s4_before_s3_and_never_in_responses() -> void:
	var g := boss()
	rig(g, ["VOID_ICEPICK"])
	reveal_hearth(g)
	g.vitae = 25; g.shield = 0
	brk(g, "THE_HEARTH", 3)
	check(g.vitae == 22 and not g.enc.breached, "B4 a revealed S4 broken before S3 triggers GUARD; no BREACH yet (25 → %d)" % g.vitae)
	g.events.clear()
	# Corporation Response: GUARD is never a response step and never deals damage on its own.
	var steps: Array = g.response_preview().filter(func(st): return not st.skipped)
	check(steps.any(func(st): return st.ice == thermo(g) and st.sub == 1), "B4 (setup) the GUARD key is in the preview list")
	g.animate = true
	g.end_turn()
	check(not g.response_queue.any(func(st): return st.ice == thermo(g) and st.sub == 1), "B4 GUARD is not queued in the Corporation Response")
	var before := g.vitae
	var pulp_seen := 0
	while not g.response_queue.is_empty() and g.phase != "DEAD":
		var st := g.response_step()
		for e in st.effects:
			if e.k == "PULP": pulp_seen += g.pulp_taken(int(g.effect_value(st.ref, e).v))
	g.response_finish()
	check(before - g.vitae == pulp_seen and not g.events.any(func(e): return e.t == "GUARD_HIT"), "B4 the response deals only its PULP keys (%d), no GUARD" % pulp_seen)
	while g.phase == "CHOICE": g.choose(g.hand[0].uid)
	g.bw = 40
	g.shield = 0
	brk(g, "THE_HEARTH", 2)
	check(g.enc.breached and not g.events.any(func(e): return e.t == "GUARD_HIT"), "B4 breaking S3 last: BREACH, no second GUARD hit")
	g.events.clear()
	g.end_turn()
	check(not g.response_queue.any(func(st): return st.ice == thermo(g) and st.sub == 1), "B4 GUARD is not in the PARTING SHOT")
	g.animate = false
	g._continue_response()
	check(not g.events.any(func(e): return e.t == "GUARD_HIT" or e.t == "BREACH_HEAL"), "B4 the PARTING SHOT fires no GUARD and no second heal")
	check(g.phase == "PAYLOAD", "B4 survived the PARTING SHOT: the payload opens (%s)" % g.phase)

func b5_guard_non_triggers() -> void:
	var g := boss()
	rig(g, ["VOID_ICEPICK"], 0)
	g.vitae = 20; g.shield = 0
	reveal_hearth(g)
	check(g.vitae == 20 and not g.events.any(func(e): return e.t == "GUARD_HIT"), "B5 revealing S4 doesn't trigger GUARD")
	check(not brk(g, "THE_HEARTH", 3) and g.vitae == 20 and not g.enc.ice[hearth(g)].broken[3], "B5 a failed break (no BW) doesn't trigger GUARD")
	g.bw = 40
	check(not g.break_sub(hearth(g), 3, 999999) and g.vitae == 20, "B5 a break with no such Icepick (cancelled) doesn't trigger GUARD")
	var h := boss()
	rig(h, ["VOID_ICEPICK"])
	h.vitae = 20
	check(not h.break_sub(hearth(h), 3) and h.vitae == 20, "B5 S4 still concealed: no break, no GUARD")

func b6_guard_card_break_and_fatal() -> void:
	# A card-driven break (WORM: choose the key) triggers GUARD the same way, and a fatal hit ends the run cleanly.
	var g := boss()
	reveal_hearth(g)
	g.enc.ice[hearth(g)].virus["WORM"] = 2
	g.vitae = 2; g.shield = 0
	check(g.use_worm(hearth(g)), "B6 WORM opens a card break on THE HEARTH")
	g.choose_sub(hearth(g), 3)
	check(g.phase == "DEAD" and g.vitae == 0, "B6 a fatal GUARD hit from a card break ends the run (%s)" % g.phase)
	check(g.enc.ice[hearth(g)].broken[3] and not g.enc.breached, "B6 the key broke; no BREACH after the fatal hit")
	var h := boss()
	reveal_hearth(h)
	h.enc.ice[hearth(h)].virus["WORM"] = 2
	h.vitae = 20; h.shield = 0
	h.use_worm(hearth(h))
	h.choose_sub(hearth(h), 3)
	check(h.vitae == 17 and h.phase == "PLAYER", "B6 a card break of S4 takes the GUARD hit (20 → %d)" % h.vitae)

# --- C: TRACE rider ----------------------------------------------------------------------------------

func c1_trace_rider() -> void:
	# First response: THE HEARTH fires S1 (VOID order). With its TRACE landing, the next turn opens DISCARD 1.
	var g := boss()
	var t0 := g.trace
	end_turn_no_choice(g)
	check(g.trace - t0 == 5, "C1 response 1: SMART SPEAKER TRACE 2 + THE HEARTH TRACE 3 land (+%d)" % (g.trace - t0))
	check(g.phase == "CHOICE" and g.pending.get("kind", "") == "discard" and int(g.pending.n) == 1, "C1 THE HEARTH S1's TRACE landed: DISCARD 1 queued")
	# Zero TRACE from THE HEARTH S1 (BLIND 3 on THE HEARTH); SMART SPEAKER's TRACE 2 still lands and can't satisfy it.
	var h := boss()
	h.enc.ice[hearth(h)].virus["BLIND"] = 3
	var u0 := h.trace
	end_turn_no_choice(h)
	check(h.trace - u0 == 2, "C1 with BLIND 3, only SMART SPEAKER's TRACE 2 lands (+%d)" % (h.trace - u0))
	check(h.phase == "PLAYER" and h.pending.get("kind", "") != "discard", "C1 zero TRACE from THE HEARTH S1: no DISCARD (SMART SPEAKER's TRACE doesn't count)")

func end_turn_no_choice(g: Game) -> void:
	g.end_turn()

# --- D: BREACH heal and fatal outcomes -----------------------------------------------------------------

func d1_heal_at_raised_max() -> void:
	var g := boss()
	g.add_ghostware("NEURAL_BUFFER")   # +6 Max VITAE
	rig(g, ["VOID_ICEPICK", "TUMBLER_ICEPICK"])
	brk(g, "THERMOSTAT", 1)   # no GUARD
	reveal_hearth(g)
	g.vitae = 9; g.shield = 4; g.trace = 17
	g.events.clear()
	brk(g, "THE_HEARTH", 2)
	check(g.vitae == 9, "D1 S3 alone: no heal")
	brk(g, "THE_HEARTH", 3)
	check(g.max_vitae == 36 and g.vitae == 36, "D1 BREACH sets VITAE to the raised max (36), got %d / %d" % [g.vitae, g.max_vitae])
	check(g.shield == 4 and g.trace == 17, "D1 SHIELD and TRACE are preserved (%d, %d)" % [g.shield, g.trace])
	var heals: Array = g.events.filter(func(e): return e.t == "BREACH_HEAL")
	check(heals.size() == 1 and int(heals[0].from) == 9 and int(heals[0].to) == 36, "D1 one BREACH_HEAL event, 9 → 36")
	g._breach_heal()
	check(g.events.filter(func(e): return e.t == "BREACH_HEAL").size() == 1, "D1 the heal happens once")
	check(g.phase == "PLAYER", "D1 remaining Rustler actions are allowed after the BREACH")
	# Not for other ICE: an ordinary BREACH (COOKIE BANNER) never heals.
	var o := Game.new(7)
	o.new_run("GENERALIST")
	o.enter_node(0)
	if o.phase == "READY_RIG": o.skip_ready_rig()
	o.installed.append({"inst": o._new_inst("TUMBLER_ICEPICK"), "boost": 0, "free_used": false})
	o.bw = 40; o.vitae = 9
	for s in o.ice_definition(o.enc.ice[1]).subs.size():
		if Game._has_deadlock(o.ice_definition(o.enc.ice[1]).subs[s]):
			o.enc.ice[1].seen[s] = true
			o.enc.ice[1].rot = s
			o.break_sub(1, s)
	check(o.enc.breached and o.vitae == 9, "D1 an ordinary Node's BREACH does not heal (%s, VITAE %d)" % [o.enc.breached, o.vitae])

func d2_fatal_guard_no_heal_no_rewards() -> void:
	var g := boss()
	rig(g, ["VOID_ICEPICK"])
	reveal_hearth(g)
	brk(g, "THE_HEARTH", 2)
	g.vitae = 3; g.shield = 0
	var c0 := g.cred
	brk(g, "THE_HEARTH", 3)
	check(g.phase == "DEAD" and g.vitae == 0, "D2 a fatal GUARD hit on the final lock ends the run")
	check(not g.enc.breached and not g.events.any(func(e): return e.t == "BREACH_HEAL"), "D2 no BREACH and no heal after a fatal GUARD hit")
	check(g.cred == c0 and g.punch_cards.is_empty() and g.payload_options.is_empty() and g.reward_options.is_empty(), "D2 no victory CRED, barcode or rewards")
	g._after_breach()
	check(g.phase == "DEAD" and g.cred == c0, "D2 a stray completion call after death changes nothing")

func d3_fatal_parting_shot_no_rewards() -> void:
	var g := boss()
	rig(g, ["VOID_ICEPICK", "TUMBLER_ICEPICK"])
	brk(g, "THERMOSTAT", 1)
	reveal_hearth(g)
	g.max_vitae = 4
	brk(g, "THE_HEARTH", 2)
	brk(g, "THE_HEARTH", 3)
	check(g.enc.breached and g.vitae == 4, "D3 BREACH heals to the (lowered) max 4")
	var c0 := g.cred
	g.shield = 0
	g.end_turn()   # PARTING SHOT: THERMOSTAT PULP 2 + THE HEARTH PULP 3 (revealed) = 5 ≥ 4
	check(g.phase == "DEAD", "D3 a fatal PARTING SHOT ends the run (%s)" % g.phase)
	check(g.cred == c0 and g.punch_cards.is_empty() and g.payload_options.is_empty() and g.reward_options.is_empty(), "D3 no victory CRED, barcode, payload or card reward")

# --- E: CRED and completion ----------------------------------------------------------------------------

func clear(g: Game) -> void:
	rig(g, ["VOID_ICEPICK", "TUMBLER_ICEPICK"])
	brk(g, "THERMOSTAT", 1)
	brk(g, "SMART_SPEAKER", 0); brk(g, "SMART_SPEAKER", 1); brk(g, "THERMOSTAT", 0)
	reveal_hearth(g)
	brk(g, "THE_HEARTH", 0); brk(g, "THE_HEARTH", 1)
	brk(g, "THE_HEARTH", 2); brk(g, "THE_HEARTH", 3)

func e1_clear_zero_extraction() -> void:
	var g := boss()
	var c0 := g.cred
	clear(g)
	check(g.enc.breached and g.cred == c0, "E1 BREACH alone pays nothing")
	check(g.punch_cards.is_empty(), "E1 the Signal barcode is not granted at BREACH")
	g.end_turn()
	var clean := CLEAN if g.trace_gained_node == 0 else 0
	check(g.phase == "PAYLOAD", "E1 survived the PARTING SHOT: payload choice (%s)" % g.phase)
	check(g.cred == c0 + VICTORY + clean, "E1 zero extraction: +100 victory CRED (+%d clean Node) = %d, got %d" % [clean, c0 + VICTORY + clean, g.cred])
	check(g.punch_cards == ["HALCYON"], "E1 HALCYON's Signal barcode on completion")
	check(g.events.any(func(e): return e.t == "VICTORY_CRED" and int(e.cred) == VICTORY) and g.events.any(func(e): return e.t == "PUNCH_CARD"), "E1 VICTORY_CRED and PUNCH_CARD events")
	check(g.payload_options.size() == 3, "E1 the payload offers 3 Ghostware")
	var sets: Array = g.payload_options.map(func(id): return String(CardDB.GHOSTWARE[id].set))
	check(sets.count("HALCYON") == 1 and sets.count("GENERAL") == 2, "E1 1 HALCYON + 2 general (%s)" % [sets])
	check(not g.payload_options.any(func(id): return String(CardDB.GHOSTWARE[id].set) == "ORIGIN" or g.ghostware.has(id)), "E1 no ORIGIN or owned Ghostware offered")
	var pick: String = g.payload_options[1]
	var other: String = g.payload_options[2]
	var mv := g.max_vitae
	g.choose_payload(pick)
	check(g.ghostware.has(pick) and not g.ghostware.has(other) and g.phase == "REWARD", "E1 the chosen Ghostware is active at once; card reward next")
	if pick == "NEURAL_BUFFER": check(g.max_vitae == mv + 6, "E1 NEURAL BUFFER's one-time effect applied")
	check(g.reward_options.size() == 3, "E1 the normal card reward (1 of 3) is offered")
	g.choose_payload(other)
	check(not g.ghostware.has(other), "E1 a second payload pick does nothing")
	g.choose_reward(g.reward_options[0])
	check(g.phase == "SLICE_DONE", "E1 normal post-boss progression, no escape (%s)" % g.phase)

func e2_clear_partial_extraction_and_no_duplicates() -> void:
	var g := boss()
	var c0 := g.cred
	var r0 := int(g.enc.reserve)
	g.extract(25)
	check(g.cred == c0 + 25 and int(g.enc.reserve) == r0 - 25, "E2 extract 25 of the %d reserve" % r0)
	clear(g)
	g.end_turn()
	var clean := CLEAN if g.trace_gained_node == 0 else 0
	check(g.cred == c0 + 125 + clean, "E2 25 extracted + 100 victory = 125 (+%d clean), got %d" % [clean, g.cred - c0])
	var after := g.cred
	var ghosts := g.ghostware.size()
	# Repeated completion callbacks.
	g._after_breach(); g._finish_node(true); g._central_victory(); g.response_finish()
	check(g.cred == after and g.punch_cards.count("HALCYON") == 1, "E2 repeated completion pays no more CRED and no second barcode")
	check(g.phase == "PAYLOAD" and g.payload_options.size() == 3, "E2 ...and doesn't change the open payload choice (%s)" % g.phase)
	g.choose_payload(g.payload_options[0])
	g._central_victory()
	check(g.ghostware.size() == ghosts + 1 and g.cred == after and g.phase == "REWARD", "E2 one payload Ghostware, no second victory")
	var rewards := g.reward_options.duplicate()
	g.choose_reward(rewards[0])
	var deck := g.run_deck.size()
	g.choose_reward(rewards[1])
	check(g.run_deck.size() == deck, "E2 a second card reward pick does nothing")

# --- F: presentation models (read-only) ------------------------------------------------------------------

func f1_presentation_models() -> void:
	var g := boss()
	var ctrl := EncounterController.new()
	ctrl.bind(g)
	var models := VisibleStateAdapter.ice_models(g, ctrl)
	var guard_key: Dictionary = models[thermo(g)].keys[1]
	check(guard_key.kind == "GUARD" and guard_key.value == "3", "F1 THERMOSTAT shows GUARD and its value 3")
	var txt := JSON.stringify(guard_key.rules)
	check(txt.contains("a concealed key") and not txt.contains("S4") and not txt.contains("DEADLOCK"), "F1 while S4 is concealed the GUARD says only 'a concealed key' (%s)" % txt)
	var hk: Array = models[hearth(g)].keys
	check(hk.all(func(k): return k.kind == "HIDDEN" and k.badge == ""), "F1 THE HEARTH's concealed keys disclose nothing")
	var rail := VisibleStateAdapter.response_model(g, ctrl)
	check(not rail.any(func(st): return st.kind == "GUARD"), "F1 the NEXT RESPONSE rail has no GUARD step")
	check(VisibleStateAdapter.live_guards(g).size() == 1 and VisibleStateAdapter.live_guards(g)[0].target == "a concealed key", "F1 the PULP forecast's GUARD note keeps S4 anonymous")
	reveal_hearth(g)
	models = VisibleStateAdapter.ice_models(g, ctrl)
	txt = JSON.stringify(models[thermo(g)].keys[1].rules)
	check(txt.contains("THE HEARTH S4"), "F1 once S4 is revealed the GUARD names THE HEARTH S4 (%s)" % txt)
	var s4: Dictionary = models[hearth(g)].keys[3]
	check(s4.kind == "DEADLOCK" and s4.badge == "guard" and JSON.stringify(s4.rules).contains("GUARDED by THERMOSTAT S2"), "F1 THE HEARTH S4 shows the link back (badge, rule)")
	var s3: Dictionary = models[hearth(g)].keys[2]
	check(s3.badge != "guard", "F1 S3 is not guarded")
	var inc := VisibleStateAdapter.incoming(g)
	check(inc.pulp == 2 + 3, "F1 incoming PULP forecast counts PULP keys only, not GUARD (%d)" % inc.pulp)
	rig(g, ["TUMBLER_ICEPICK"])
	g.break_sub(thermo(g), 1)
	check(VisibleStateAdapter.live_guards(g).is_empty(), "F1 a broken GUARD leaves the forecast note")
	models = VisibleStateAdapter.ice_models(g, ctrl)
	check(models[hearth(g)].keys[3].badge != "guard", "F1 S4 loses the guard badge once GUARD is broken")

# --- P: scripted playtests ----------------------------------------------------------------------------------

## A plausible row-16 Generalist deck: the starter plus about ten rewards and Uplink buys over 15 rows.
const ROW16 := ["TASER", "PASSKEY", "STRESS_TEST", "DEEP_PROBE", "TOOLBELT", "BURST", "HARDENED_SHELL", "SCRUB", "JAMMER", "BALANCED_LOAD"]
const SEED := 4242

func p_playtests() -> void:
	var out := {}
	for plan in ["RUSH", "SAFE", "TRACE"]:
		out[plan] = play(plan)
	check(int(out.RUSH.guard_hits) == 1, "P RUSH takes the live GUARD hit once (%d)" % int(out.RUSH.guard_hits))
	check(int(out.SAFE.guard_hits) == 0, "P SAFE disables GUARD first: no GUARD hit")
	for plan in out:
		check(out[plan].result in ["PAYLOAD", "REWARD", "DEAD"], "P %s ends (%s)" % [plan, out[plan].result])
		if out[plan].result != "DEAD":
			check(int(out[plan].heal_to) == int(out[plan].max_vitae), "P %s: BREACH heal to max VITAE" % plan)
			check(int(out[plan].cred_end) - int(out[plan].cred_start) == int(out[plan].extracted) + VICTORY + int(out[plan].clean), "P %s: CRED = extracted + 100 (+ clean bonus)" % plan)

func play(plan: String) -> Dictionary:
	var g := boss(SEED, 3, ROW16, "VOID_ICEPICK")
	g.vitae = 22   # arrives hurt from row 15
	g.trace = 12
	var rec := {"plan": plan, "guard_hits": 0, "heal_from": -1, "heal_to": -1, "parting": 0, "turns": [], "max_vitae": g.max_vitae,
		"cred_start": g.cred, "reserve": int(g.enc.reserve), "extracted": 0, "clean": 0, "result": ""}
	var guard := 0
	while g.phase in ["PLAYER", "CHOICE"] and g.enc.turn <= 14:
		var row := {"turn": int(g.enc.turn), "bw": g.bw, "vitae": g.vitae, "trace": g.trace, "cred": g.cred, "acts": []}
		act(g, plan, row)
		for e in g.events:
			if e.t == "GUARD_HIT": rec.guard_hits += 1; row.acts.append("GUARD HIT −%d VITAE" % int(e.vitae_lost))
			if e.t == "BREACH_HEAL": rec.heal_from = int(e.from); rec.heal_to = int(e.to); row.acts.append("BREACH heal %d→%d" % [int(e.from), int(e.to)])
		g.events.clear()
		if g.phase == "DEAD": rec.turns.append(row); break
		row["vitae_end_turn"] = g.vitae
		row["shield"] = g.shield
		var breached: bool = g.enc.breached
		var before := g.vitae
		var reserve_before := int(g.enc.reserve)
		end_turn(g)
		row["response"] = before - g.vitae
		if breached:
			rec.parting = before - g.vitae
			row.acts.append("PARTING SHOT −%d VITAE" % rec.parting)
		row["after"] = g.vitae
		row["trace_after"] = g.trace
		rec.turns.append(row)
	rec.result = g.phase
	rec.cred_end = g.cred
	rec.extracted = rec.reserve - int(g.enc.get("reserve", rec.reserve)) if not g.enc.is_empty() else 0
	rec.clean = CLEAN if g.trace_gained_node == 0 and g.phase != "DEAD" else 0
	rec.max_vitae = g.max_vitae
	print_record(rec, g)
	return rec

## One Rustler turn: install, weaken THE HEARTH, shield up, then break by the plan's priorities while BW lasts.
func act(g: Game, plan: String, row: Dictionary) -> void:
	var guard_live := func() -> bool: return not g.enc.ice[thermo(g)].broken[1]
	for _pass in 30:
		if g.phase == "CHOICE":
			if g.pending.get("kind", "") == "discard": g.choose(worst(g)); continue
			break
		if g.phase != "PLAYER": return
		var did := false
		# Programs first (RAM permitting).
		for c in g.hand.duplicate():
			var d := CardDB.def(c.id)
			if d.type == "PROGRAM" and g.can_play(c.uid).ok and g.play_card(c.uid):
				row.acts.append("install " + String(d.name)); did = true; break
		if did: continue
		var h := hearth(g)
		var hidden := g.hidden_subs(h)
		for c in g.hand.duplicate():
			var id := String(c.id)
			var ok: bool = g.can_play(c.uid).ok
			if not ok: continue
			match id:
				"PROBE":
					if hidden > 0 and (plan == "RUSH" or not guard_live.call()):
						did = g.play_card(c.uid, h, "reveal")
					elif g.ice_str(h) > 2:
						did = g.play_card(c.uid, h, "weaken")
				"STRESS_TEST", "DEEP_PROBE", "BALANCED_LOAD":
					if g.ice_str(h) > 2 or id == "STRESS_TEST": did = g.play_card(c.uid, h)
				"BURST": did = g.bw >= g.card_cost(id, c.uid) and g.play_card(c.uid)
				"TOOLBELT": did = g.play_card(c.uid)
				"SCRUB": did = plan == "TRACE" and g.trace >= 8 and g.play_card(c.uid)
				"JAMMER": did = plan == "TRACE" and g.play_card(c.uid)
			if did: row.acts.append(id.to_lower()); break
		if did: continue
		# TRACE control keeps a SHIELD up against the forecast before spending on breaks.
		if plan == "TRACE" and g.shield < VisibleStateAdapter.incoming(g).pulp:
			for c in g.hand.duplicate():
				if c.id in ["PULP_SHIELD", "HARDENED_SHELL"] and g.can_play(c.uid).ok and g.play_card(c.uid):
					row.acts.append(String(c.id).to_lower()); did = true; break
		if did: continue
		# Breaks by plan.
		var order: Array = []
		match plan:
			"RUSH": order = [["THE_HEARTH", 3], ["THE_HEARTH", 2], ["THERMOSTAT", 1]]
			"SAFE": order = [["THERMOSTAT", 1], ["THE_HEARTH", 3], ["THE_HEARTH", 2]]
			"TRACE": order = [["SMART_SPEAKER", 1], ["THERMOSTAT", 1], ["THE_HEARTH", 3], ["THE_HEARTH", 2], ["THE_HEARTH", 0]]
		for o in order:
			var i := idx(g, o[0])
			if g.enc.ice[i].broken[o[1]]: continue
			var info := g.break_info(i, o[1])
			if info.ok and g.break_sub(i, o[1]):
				row.acts.append("break %s S%d (%d BW)" % [String(o[0]).replace("_", " "), int(o[1]) + 1, int(info.cost)]); did = true; break
		if did: continue
		# Spare BW: PULP SHIELD against the forecast, then extract.
		for c in g.hand.duplicate():
			if c.id == "PULP_SHIELD" and g.can_play(c.uid).ok and g.play_card(c.uid):
				row.acts.append("pulp_shield"); did = true; break
		if not did: return

func worst(g: Game) -> int:
	for c in g.hand:
		if c.id in ["SPAM", "TRACER", "CORTEX_BUFFER", "SCRUB"]: return c.uid
	return g.hand[0].uid

func print_record(rec: Dictionary, g: Game) -> void:
	print("--- HEARTH playtest %s (seed %d, map 3, Generalist, deck %d cards, VITAE 22/%d, TRACE 12, reserve %d) ---" % [rec.plan, SEED, g.run_deck.size(), int(rec.max_vitae), int(rec.reserve)])
	for t in rec.turns:
		print("  T%d  BW %d  VITAE %d→%d  SHIELD %d  TRACE %d→%d  CRED %d  | %s%s" % [int(t.turn), int(t.bw), int(t.vitae), int(t.get("after", g.vitae)),
			int(t.get("shield", 0)), int(t.trace), int(t.get("trace_after", g.trace)), int(t.cred), ", ".join(t.acts),
			"  · response −%d" % int(t.response) if t.has("response") and int(t.response) > 0 and not String(", ".join(t.acts)).contains("PARTING") else ""])
	print("  result %s · GUARD hits %d · heal %d→%d · PARTING SHOT −%d · extracted %d · CRED %d→%d (victory %d, clean %d)" % [rec.result, int(rec.guard_hits),
		int(rec.heal_from), int(rec.heal_to), int(rec.parting), int(rec.extracted), int(rec.cred_start), int(rec.cred_end), VICTORY if rec.result != "DEAD" else 0, int(rec.clean)])
