extends SceneTree
## ICE-PUZZLE-001 / EXP-X014 automated playtest report (not a balance verdict, not a human playtest). Every Rustler's
## unmodified canonical starter deck (cards.json) against each Puzzle 01 stage, through the controlled-access map
## (Game.use_puzzle_map), with simple scripted strategies, fixed seeds and an unfavourable opening (no PROGRAM in the first
## hand: Icepicks and Extractors moved to the bottom of the draw pile, READY RIG skipped). Each encounter starts fresh
## (30 VITAE, 0 SHIELD/TRACE/CRED); a separate sequential run (01A → 01B → 01C) carries the state through.
##
## Strategies are key priorities: the bot breaks only the listed keys, in order, as soon as it can (Icepick or card), and
## plays STR reduction on the main FORTRESS first in WEAKEN. Labels: M = main FORTRESS, A = AMPLIFY ICE, G = GUARD ICE;
## S1/S2 printed keys (S1 = PULP / AMPLIFY / GUARD, S2 = DEADLOCK).
##   01A  DIRECT  M S1, M S2           BREACH  M S2 (take the PARTING SHOT)      WEAKEN  STR first, then M S2
##   01B  DIRECT  M S1, M S2, A S2     SUPPORT A S1, A S2, M S2                  WEAKEN  STR on M first, A S2, M S2
##        BREACH  A S2, M S2
##   01C  GUARD_FIRST G S1, A S1, G S2, A S2, M S2     RISK A S1 (through live GUARD), G S2, A S2, M S2
##        DIRECT M S1, M S2, G S2, A S2                BREACH G S2, A S2, M S2
## Run: Godot --headless --path godot --script res://tests/playtest_puzzle_01.gd   (PUZZLE_SEEDS=n to change the count)

const RUSTLERS := ["GENERALIST", "ECHO", "RIOT", "VECTOR"]
const STRATS := {
	0: {"DIRECT": [["M", 0], ["M", 1]], "BREACH": [["M", 1]], "WEAKEN": [["M", 1]]},
	1: {"DIRECT": [["M", 0], ["M", 1], ["A", 1]], "SUPPORT": [["A", 0], ["A", 1], ["M", 1]], "WEAKEN": [["A", 1], ["M", 1]], "BREACH": [["A", 1], ["M", 1]]},
	2: {"GUARD_FIRST": [["G", 0], ["A", 0], ["G", 1], ["A", 1], ["M", 1]], "RISK": [["A", 0], ["G", 1], ["A", 1], ["M", 1]],
		"DIRECT": [["M", 0], ["M", 1], ["G", 1], ["A", 1]], "BREACH": [["G", 1], ["A", 1], ["M", 1]]},
}
const BEST := {0: "DIRECT", 1: "SUPPORT", 2: "GUARD_FIRST"}
const NAMES := ["01A", "01B", "01C"]
var seeds := []
var csv := []

func _initialize() -> void:
	var n := int(OS.get_environment("PUZZLE_SEEDS")) if OS.get_environment("PUZZLE_SEEDS") != "" else 8
	for k in n: seeds.append(7100 + k)
	csv.append("mode,stage,rustler,strategy,draw,seed,start_vitae,start_shield,start_trace,start_cred,result,turns_to_breach,turns,vitae_lost,shield_consumed,pulp_incoming,guard_hits,cortex,trace_gained,cred_extracted,bw_spent,first_target,break_order,ms")
	print("PUZZLE 01 automated playtest · %d seeds · build %s" % [seeds.size(), OS.get_environment("BUILD_COMMIT")])
	for stage in 3:
		for who in RUSTLERS:
			for strat in STRATS[stage]:
				var rows := []
				for draw in ["normal", "unfavourable"]:
					for s in seeds: rows.append(play_single(stage, who, strat, s, draw))
				summary(stage, who, strat, rows)
	print("\nSEQUENTIAL (01A DIRECT → 01B SUPPORT → 01C GUARD_FIRST, state carried, no rewards)")
	for who in RUSTLERS:
		var ok := 0
		var lines := []
		for s in seeds:
			var r := play_sequence(who, s)
			if r.result == "SLICE_DONE": ok += 1
			lines.append(r.line)
		print("  %s: %d / %d sequences survived · %s" % [who, ok, seeds.size(), "; ".join(lines.slice(0, 3))])
	var out := OS.get_environment("PUZZLE_CSV")
	if out != "":
		var f := FileAccess.open(out, FileAccess.WRITE)
		f.store_string("\n".join(csv) + "\n")
		f.close()
		print("CSV: %s (%d rows)" % [out, csv.size() - 1])
	quit()

# ----- one encounter

func setup(stage_list: Array, who: String, seed: int) -> Game:
	var g := Game.new(seed)
	g.new_run(who)
	g.use_puzzle_map(stage_list)
	return g

func enter(g: Game, draw: String) -> void:
	g.enter_node(g.available[0])
	if g.phase == "READY_RIG":
		if draw == "unfavourable": g.skip_ready_rig()
		else: g.choose_ready_rig(bot_rig(g))
	if draw == "unfavourable" and g.phase in ["PLAYER", "CHOICE"]:
		# Swap every PROGRAM in the opening hand with the bottom non-PROGRAM cards of the draw pile.
		for c in g.hand.duplicate():
			if CardDB.def(c.id).type != "PROGRAM": continue
			for j in g.draw_pile.size():
				var other: Dictionary = g.draw_pile[j]
				if CardDB.def(other.id).type != "PROGRAM":
					g.draw_pile.remove_at(j)
					g.hand[g.hand.find(c)] = other
					g.draw_pile.append(c)   # the bottom of the draw pile is the end drawn last
					break
	_settle(g)

func label(g: Game, i: int) -> String:
	return String(g.enc.ice[i].id).replace("PZ01C_", "").replace("PZ01B_", "").replace("PZ01_", "")

func key_index(g: Game, role: String) -> int:
	for i in g.enc.ice.size():
		var id := String(g.enc.ice[i].id)
		if role == "M" and id.ends_with("FORTRESS"): return i
		if role == "A" and id.ends_with("AMPLIFIER"): return i
		if role == "G" and id.ends_with("GUARD"): return i
	return -1

func play_single(stage: int, who: String, strat: String, seed: int, draw: String) -> Dictionary:
	var g := setup([stage], who, seed)
	var t0 := Time.get_ticks_msec()
	var start := {"vitae": g.vitae, "shield": g.shield, "trace": g.trace, "cred": g.cred}
	enter(g, draw)
	var r := fight(g, STRATS[stage][strat], strat == "WEAKEN")
	r.merge({"mode": "single", "stage": NAMES[stage], "rustler": who, "strategy": strat, "draw": draw, "seed": seed, "start": start, "ms": Time.get_ticks_msec() - t0})
	record(r)
	return r

func fight(g: Game, prio: Array, weaken_first: bool) -> Dictionary:
	var r := {"order": [], "first": "", "bw": 0, "breach_turn": -1, "guard_hits": 0}
	var ps0: Dictionary = g.pulp_stats.duplicate()
	var v0: int = g.vitae
	var c0: int = g.cortex
	var reserve0 := int(g.enc.get("reserve", 0))
	var tr0: int = g.trace
	var cred0: int = g.cred
	var guard := 0
	var enc_ref: Dictionary = g.enc
	var turns := 0
	while guard < 40 and g.phase in ["PLAYER", "CHOICE"]:
		guard += 1
		if g.phase == "CHOICE": bot_choice(g, prio)
		if g.phase != "PLAYER": break
		turns = int(g.enc.turn)
		var bw0: int = g.bw
		var snap := broken_snapshot(g)
		bot_turn(g, prio, weaken_first, r, snap)
		r.bw += maxi(0, bw0 - g.bw)
		if g.enc.get("breached", false) and r.breach_turn < 0: r.breach_turn = int(g.enc.turn)
		if g.phase == "PLAYER": g.end_turn()
		_settle(g)
	r["result"] = "COMPLETE" if g.phase in ["SLICE_DONE", "MAP"] else ("DEFEAT" if g.phase == "DEAD" else "STALLED:" + g.phase)
	r["turns"] = turns
	r["vitae_lost"] = v0 - g.vitae
	r["shield_consumed"] = int(g.pulp_stats.absorbed) - int(ps0.absorbed)
	r["pulp_incoming"] = int(g.pulp_stats.incoming) - int(ps0.incoming)
	r["cortex"] = g.cortex - c0
	r["trace_gained"] = g.trace - tr0
	r["cred_extracted"] = reserve0 - int(enc_ref.get("reserve", reserve0))
	r["cred_gain"] = g.cred - cred0
	r["guard_hits"] = g.events.filter(func(e): return String(e.get("t", "")) == "GUARD_HIT").size()
	return r

func _settle(g: Game) -> void:
	var n := 0
	while g.phase == "RESPONSE" and n < 50:
		n += 1
		g.end_turn()

func broken_snapshot(g: Game) -> Array:
	return g.enc.ice.map(func(x): return (x.broken as Array).duplicate())

func note_breaks(g: Game, r: Dictionary, snap: Array) -> Array:
	if g.enc.is_empty(): return snap
	for i in g.enc.ice.size():
		for s in g.enc.ice[i].broken.size():
			if g.enc.ice[i].broken[s] and not snap[i][s]:
				var tag := "%s S%d" % [label(g, i), s + 1]
				r.order.append(tag)
				if r.first == "": r.first = label(g, i)
	return broken_snapshot(g)

func target_list(g: Game, prio: Array) -> Array:
	var out := []
	for p in prio:
		var i := key_index(g, String(p[0]))
		if i >= 0 and not g.enc.ice[i].broken[int(p[1])]: out.append(Vector2i(i, int(p[1])))
	return out

func bot_rig(g: Game) -> int:
	for u in g.pending.options:
		var d := CardDB.def(g._find(g.draw_pile, u).id)
		if d.has("pick") and (d.pick.itype in ["TUMBLER", "FORTRESS", "ANY"]): return u
	return g.pending.options[0]

func bot_choice(g: Game, prio: Array) -> void:
	match g.pending.get("kind", ""):
		"card_break": choose_sub(g, prio)
		"patient_zero": g.choose_ice(key_index(g, "M"))
		"scan": g.finish_scan()
		"cull": g.cull_strain()
		_:
			var opts: Array = g.pending.get("options", [])
			if not opts.is_empty(): g.choose(opts[0])
			elif not g.hand.is_empty(): g.choose(g.hand[0].uid)
			else: g.pending = {}; g.phase = "PLAYER"

func choose_sub(g: Game, prio: Array) -> void:
	var targets: Array = g._breaker_targets(g.pending.breaker, g.pending.ice)
	var wanted := target_list(g, prio).filter(func(w): return targets.has(w))
	if wanted.is_empty() and g.pending.get("optional", false):
		g.finish_card_break()   # SKELETON KEY: stop rather than break a key the strategy doesn't want
		return
	var pick: Vector2i = wanted[0] if not wanted.is_empty() else targets[0]
	g.choose_sub(pick.x, pick.y)

func bot_turn(g: Game, prio: Array, weaken_first: bool, r: Dictionary, snap: Array) -> void:
	# Install the Icepicks this formation needs (matching type, ANY, SKELETON KEY) and other non-pick programs
	# (REPLICATOR, BASIC EXTRACTOR last). Icepicks for absent ICE types (e.g. a VOID pick here) stay in hand.
	var types: Array = g.enc.ice.map(func(x): return String(g.ice_definition(x).type))
	var progs: Array = g.hand.filter(func(c): return CardDB.def(c.id).type == "PROGRAM")
	progs.sort_custom(func(a, b): return int(CardDB.def(a.id).has("pick") or CardDB.def(a.id).has("skeleton")) > int(CardDB.def(b.id).has("pick") or CardDB.def(b.id).has("skeleton")))
	for c in progs:
		if g.phase != "PLAYER": return
		var d := CardDB.def(c.id)
		# HUSH (ECHO) also reaches FORTRESS and VOID through BORROWED CREDENTIALS, so it always goes in.
		if d.has("pick") and not (String(d.pick.itype) in types or String(d.pick.itype) == "ANY" or c.id == "HUSH"): continue
		if g.can_play(c.uid).ok: g.play_card(c.uid)
	var m := key_index(g, "M")
	if weaken_first: weaken(g, m)
	var progress := true
	var n := 0
	while progress and n < 40 and g.phase == "PLAYER" and not g.enc.breached:
		n += 1
		progress = false
		var want := target_list(g, prio)
		if want.is_empty(): break
		# Icepick breaks in priority order.
		for t in want:
			if g.break_info(t.x, t.y).get("ok", false) and int(g.break_info(t.x, t.y).get("cost", 99)) <= g.bw:
				if g.break_sub(t.x, t.y): progress = true
				break
		snap = note_breaks(g, r, snap)
		if progress or g.phase != "PLAYER": continue
		# Card breaks that can reach a wanted key.
		for c in g.hand.duplicate():
			var d := CardDB.def(c.id)
			if not d.has("breaker") or not g.can_play(c.uid).ok: continue
			var tgt := -1
			for t in want:
				if g._breaker_targets(d.breaker, t.x).has(t): tgt = t.x; break
			if tgt >= 0 and g.play_card(c.uid, tgt):
				while g.phase == "CHOICE" and g.pending.get("kind", "") == "card_break": choose_sub(g, prio)
				progress = true
				break
		snap = note_breaks(g, r, snap)
		if progress or g.phase != "PLAYER": continue
		# VECTOR: WORM on a wanted ICE.
		for t in want:
			if g.worm_ok(t.x) and g.use_worm(t.x):
				if g.phase == "CHOICE": choose_sub(g, prio)
				progress = true
				break
		snap = note_breaks(g, r, snap)
		if progress or g.phase != "PLAYER": continue
		# SKELETON KEY on a wanted ICE at STR 0.
		for p in g.installed.duplicate():
			if CardDB.def(p.inst.id).has("skeleton") and g.can_skeleton(p.inst.uid).ok and want.any(func(t): return g.ice_str(t.x) == 0):
				if g.use_skeleton(p.inst.uid):
					while g.phase == "CHOICE" and g.pending.get("kind", "") == "card_break": choose_sub(g, prio)
					progress = true
				break
		snap = note_breaks(g, r, snap)
		if progress or g.phase != "PLAYER": continue
		# ECHO: BORROWED CREDENTIALS lets HUSH break the main FORTRESS this turn.
		if want[0].x == m and g.installed.any(func(p): return p.inst.id == "HUSH") and not g.enc.get("borrowed_ice", []).any(func(x): return is_same(x, g.enc.ice[m])):
			for c in g.hand.duplicate():
				if c.id == "BORROWED_CREDENTIALS" and g.can_play(c.uid).ok and g.play_card(c.uid, m): progress = true; break
		if progress: continue
		# RIOT: SHATTER a wanted non-FORTRESS so SLEDGE can break it.
		if g.enc.get("shatter_ice") == null and g.installed.any(func(p): return p.inst.id == "SLEDGE") and String(g.ice_definition(g.enc.ice[want[0].x]).type) != "FORTRESS":
			for c in g.hand.duplicate():
				if c.id == "SHATTER" and g.can_play(c.uid).ok and g.play_card(c.uid, want[0].x): progress = true; break
		if progress: continue
		# Weaken the ICE of the next wanted key so an Icepick (or SKELETON KEY at 0) can reach it.
		if weaken(g, want[0].x): progress = true
	snap = note_breaks(g, r, snap)
	if g.phase != "PLAYER": return
	# Defence and other untargeted scripts.
	for c in g.hand.duplicate():
		var d := CardDB.def(c.id)
		if g.phase != "PLAYER" or d.type != "SCRIPT" or d.get("target", false) or d.has("breaker"): continue
		if g.can_play(c.uid).ok and g.trace + int(d.get("trace_cost", 0)) < 38:
			g.play_card(c.uid, m)
			if g.phase == "CHOICE": bot_choice(g, prio)
	# Bank BW into boosts.
	for p in g.installed:
		if g.phase != "PLAYER": break
		if CardDB.def(p.inst.id).has("pick"):
			while g.bw > 0 and g.can_boost(p.inst.uid).ok and int(g.can_boost(p.inst.uid).cost) > 0: g.boost_pick(p.inst.uid)
	note_breaks(g, r, snap)

## One targeted STR-reducing SCRIPT on ICE i (PROBE's weaken mode, OVERLOAD, FEEDBACK, INJECT's ROT…; no breaker).
## True if it lowered the ICE's STR.
func weaken(g: Game, i: int) -> bool:
	if i < 0 or g.phase != "PLAYER" or g.ice_str(i) <= 0: return false
	for c in g.hand.duplicate():
		var d := CardDB.def(c.id)
		if d.type != "SCRIPT" or not d.get("target", false) or d.has("breaker") or c.id in ["QUARANTINE", "SHATTER", "BORROWED_CREDENTIALS", "PANDEMIC", "OUTBREAK", "NULL_POINTER"]: continue
		if d.has("target_type") and String(g.ice_definition(g.enc.ice[i]).type) != String(d.target_type): continue
		if not g.can_play(c.uid).ok or g.trace + int(d.get("trace_cost", 0)) >= 38: continue
		var before := g.ice_str(i)
		if g.play_card(c.uid, i, "weaken" if c.id in ["PROBE", "DEEP_PROBE"] else ""):
			if g.phase == "CHOICE": bot_choice(g, [])
			if g.ice_str(i) < before: return true
	return false

# ----- sequence

func play_sequence(who: String, seed: int) -> Dictionary:
	var g := setup([0, 1, 2], who, seed)
	var parts := []
	for stage in 3:
		if g.phase != "MAP": break
		var st := "V%d S%d T%d C%d" % [g.vitae, g.shield, g.trace, g.cred]
		var t0 := Time.get_ticks_msec()
		enter(g, "normal")
		var r := fight(g, STRATS[stage][BEST[stage]], false)
		r.merge({"mode": "sequence", "stage": NAMES[stage], "rustler": who, "strategy": BEST[stage], "draw": "normal", "seed": seed,
			"start": {"vitae": int(st.split(" ")[0].substr(1)), "shield": int(st.split(" ")[1].substr(1)), "trace": int(st.split(" ")[2].substr(1)), "cred": int(st.split(" ")[3].substr(1))},
			"ms": Time.get_ticks_msec() - t0})
		record(r)
		parts.append("%s[%s→%s %s]" % [NAMES[stage], st, r.result, "T%d" % r.turns])
	return {"result": g.phase, "line": "seed %d %s" % [seed, " ".join(parts)]}

# ----- output

func record(r: Dictionary) -> void:
	csv.append(",".join([r.mode, r.stage, r.rustler, r.strategy, r.draw, r.seed, r.start.vitae, r.start.shield, r.start.trace, r.start.cred,
		r.result, r.breach_turn, r.turns, r.vitae_lost, r.shield_consumed, r.pulp_incoming, r.guard_hits, r.cortex, r.trace_gained,
		r.cred_extracted, r.bw, r.first, " > ".join(r.order), r.ms].map(func(x): return str(x))))

func summary(stage: int, who: String, strat: String, rows: Array) -> void:
	var won := rows.filter(func(x): return x.result == "COMPLETE")
	var dead := rows.filter(func(x): return x.result == "DEFEAT").size()
	var stalled := rows.size() - won.size() - dead
	var avg := func(key: String, src: Array) -> float:
		if src.is_empty(): return 0.0
		var t := 0.0
		for x in src: t += float(x[key])
		return t / src.size()
	var unfav := rows.filter(func(x): return x.draw == "unfavourable" and x.result == "COMPLETE").size()
	var orders := {}
	for x in won: orders[" > ".join(x.order)] = int(orders.get(" > ".join(x.order), 0)) + 1
	var top := ""
	var best := 0
	for o in orders:
		if orders[o] > best: best = orders[o]; top = o
	print("%s %-10s %-11s cleared %2d/%d (unfav %d/%d, dead %d, stalled %d) · BREACH T%.1f · turns %.1f · VITAE −%.1f · SHIELD %.1f · PULP in %.1f · GUARD %.1f · TRACE +%.1f · CORTEX %.1f · CRED %.1f · BW %.1f · order %s" %
		[NAMES[stage], who, strat, won.size(), rows.size(), unfav, rows.size() / 2, dead, stalled, avg.call("breach_turn", won), avg.call("turns", won),
		avg.call("vitae_lost", rows), avg.call("shield_consumed", rows), avg.call("pulp_incoming", rows), avg.call("guard_hits", rows),
		avg.call("trace_gained", rows), avg.call("cortex", rows), avg.call("cred_extracted", won), avg.call("bw", rows), top])
