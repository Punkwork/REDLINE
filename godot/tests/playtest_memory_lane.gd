extends SceneTree
## MEMORY-LANE-001 first-playtest scenarios, scripted with the real engine and the fixture's Generalist deck
## (tests/memory_lane_fixture.gd). A report, not a balance verdict: simple policies, several seeds.
##   1 RUSH     install the FORTRESS Icepicks, PROBE MEMORY LANE, break S5 twice as soon as possible, defend with the rest.
##   2 STAY     install BASIC EXTRACTOR first, break the threat keys (S1, S4, S2), hold S5 until the reserve is empty.
##   3 COMPARE  one fixed turn: 6 SHIELD, the same incoming PULP; hold one MEMORY, or DEFRAG it away first.
## Run: Godot --headless --path godot --script res://tests/playtest_memory_lane.gd

const Fixture := preload("res://tests/memory_lane_fixture.gd")
const SEEDS := [9101, 9102, 9103, 9104, 9105, 9106, 9107, 9108]

func _initialize() -> void:
	var g := Fixture.before_entry()
	print("ENTRY: " + Fixture.describe(g))
	for policy in ["RUSH", "STAY"]:
		var rows := []
		for seed in SEEDS: rows.append(play(seed, policy))
		report(policy, rows)
	compare()
	quit()

func memories(g: Game) -> int:
	var n := 0
	for pile in [g.hand, g.draw_pile, g.discard]:
		n += pile.filter(func(c): return String(c.id) == "MEMORY").size()
	return n

func play_id(g: Game, id: String, target := -1) -> bool:
	for c in g.hand.duplicate():
		if String(c.id) == id and g.can_play(c.uid).ok:
			if g.play_card(c.uid, target):
				_resolve_choice(g)
				return true
	return false

func _resolve_choice(g: Game) -> void:
	var guard := 0
	while g.phase == "CHOICE" and guard < 6:
		guard += 1
		var k := String(g.pending.get("kind", ""))
		if k in ["discard", "uninstaller"]:
			var mem: Array = g.hand.filter(func(c): return String(c.id) == "MEMORY")
			var pick: Dictionary = mem[0] if not mem.is_empty() else g.hand[0]
			if k == "uninstaller" and mem.is_empty():
				var bl: Array = g.hand.filter(func(c): return CardDB.def(c.id).type == "BLOATWARE")
				if not bl.is_empty(): pick = bl[0]
			g.choose(pick.uid)
		elif g.pending.has("options") and not g.pending.options.is_empty():
			g.choose(g.pending.options[0])
		else:
			g.pending = {}; g.phase = "PLAYER"

func try_break(g: Game, s: int) -> bool:
	if g.phase != "PLAYER" or g.enc.ice.is_empty(): return false
	var i := 0
	for k in g.enc.ice.size():
		if g.enc.ice[k].id == "MEMORY_LANE": i = k
	if g.enc.ice[i].broken[s]: return false
	var info := g.break_info(i, s)
	if not info.get("ok", false) or int(info.get("cost", 99)) > g.bw: return false
	return g.break_sub(i, s)

func ml(g: Game) -> int:
	for k in g.enc.ice.size():
		if g.enc.ice[k].id == "MEMORY_LANE": return k
	return 0

func play(seed: int, policy: String) -> Dictionary:
	var g := Fixture.before_entry(seed)
	var start := {"vitae": g.vitae, "trace": g.trace, "cred": g.cred}
	Fixture.enter(g)
	var reserve0 := int(g.enc.reserve)
	var out := {"seed": seed, "turns": 0, "bw": 0, "pulp_to_vitae": 0, "shield_lost_memory": 0, "batches": 0, "spam": 0,
		"memory_turns": 0, "decision": "", "rewards": [], "result": ""}
	var guard := 0
	while guard < 40 and g.phase == "PLAYER":
		guard += 1
		out.turns = int(g.enc.turn)
		var bw0 := g.bw
		# Install the Icepicks (and in STAY the Extractor first).
		if policy == "STAY": play_id(g, "BASIC_EXTRACTOR")
		for id in ["BATTERING_RAM", "FORTRESS_ICEPICK"]:
			if not g.installed.any(func(p): return p.inst.id == id): play_id(g, id)
		var drained := int(g.enc.reserve) == 0
		var go_for_lock := policy == "RUSH" or drained
		if go_for_lock:
			while play_id(g, "PROBE", ml(g)): pass
		# MEMORY in hand: clear it when it costs SHIELD we hold or are about to hold (record the first such turn).
		if g.memory_in_hand() > 0:
			out.memory_turns += 1
			if out.decision == "":
				out.decision = "turn %d: %d MEMORY in hand, SHIELD %d, BW %d; S5 %s; choices: break a key, PULP SHIELD, DEFRAG/UNINSTALLER the MEMORY, or BREACH to leave" % [g.enc.turn, g.memory_in_hand(), g.shield, g.bw, "open" if g.enc.ice[ml(g)].broken[4] else "locked"]
			if not play_id(g, "DEFRAG"): play_id(g, "UNINSTALLER")
		# Breaks.
		var order := [4, 4, 0, 3, 1] if go_for_lock else [0, 3, 1]
		for s in order:
			while try_break(g, s): pass
		# Defend with what's left.
		while play_id(g, "PULP_SHIELD") or play_id(g, "HARDENED_SHELL"): pass
		play_id(g, "STIM_PATCH")
		out.bw += bw0 - g.bw
		var v0 := g.vitae
		var sh := g.shield
		var mem_loss := g.memory_shield_loss()
		var batches := int(g.enc.get("fond_batches", 0))
		var spam_before := (g.draw_pile + g.hand + g.discard).filter(func(c): return c.id == "SPAM").size()
		if g.phase == "PLAYER": g.end_turn()
		out.shield_lost_memory += mem_loss
		out.pulp_to_vitae += maxi(0, v0 - g.vitae)
		if g.phase == "PLAYER" or g.phase == "CHOICE":
			out.batches += int(g.enc.get("fond_batches", 0)) - batches
			out.spam += maxi(0, (g.draw_pile + g.hand + g.discard).filter(func(c): return c.id == "SPAM").size() - spam_before)
		if g.phase == "CHOICE": _resolve_choice(g)
	out.result = g.phase
	out.rewards = g.reward_options
	out["ghostware"] = g.reward_ghostware
	out["cap"] = g.reward_cap
	out["vitae_lost"] = int(start.vitae) - g.vitae
	out["trace_taken"] = g.trace - int(start.trace)
	out["cred"] = g.cred - int(start.cred)
	out["reserve"] = reserve0
	return out

func report(policy: String, rows: Array) -> void:
	print("\n%s (%d seeds)" % [policy, rows.size()])
	var before_batch := 0
	for r in rows:
		if int(r.batches) == 0 and r.result != "DEAD": before_batch += 1
		print("  seed %d: %s in %d turns; BW %d; VITAE −%d; TRACE +%d; CRED +%d of %d reserve; MEMORY batches %d (SHIELD lost to MEMORY %d, %d turns holding one); SPAM +%d; rewards %s + %s + %s" %
			[r.seed, r.result, r.turns, r.bw, r.vitae_lost, r.trace_taken, r.cred, r.reserve, r.batches, r.shield_lost_memory, r.memory_turns, r.spam, r.rewards, r.ghostware, r.cap])
		if r.decision != "": print("    MEMORY decision: " + r.decision)
	print("  %s: %d / %d seeds finished before the first MEMORY batch" % [policy, before_batch, rows.size()])

func compare() -> void:
	print("\nCOMPARE (the same turn twice: 6 SHIELD, S1 PULP 3 live, S4 PULP 4 broken)")
	for hold in [true, false]:
		var g := Fixture.before_entry()
		Fixture.enter(g)
		var i := ml(g)
		for s in [1, 2, 3]: g._do_break(i, s)
		g.hand.append(g._new_inst("MEMORY"))
		g.hand.append(g._new_inst("DEFRAG"))
		g.shield = 6
		if not hold: play_id(g, "DEFRAG")
		g.shield = 6
		var forecast := g.memory_shield_loss()
		var v0 := g.vitae
		g.animate = true
		g.end_turn()
		var after_memory := g.shield
		while not g.response_queue.is_empty(): g.response_step()
		print("  %s: forecast −%d SHIELD; after END TURN SHIELD %d (actual −%d); after S1 PULP 3: SHIELD %d, VITAE %d → %d" %
			["hold MEMORY" if hold else "DEFRAG it away", forecast, after_memory, 6 - after_memory, g.shield, v0, g.vitae])
		g.response_finish()
