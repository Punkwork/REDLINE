extends SceneTree
## HEARTH-001 first-playtest scenarios, scripted with the real engine and the fixture's row-16 Generalist deck
## (tests/hearth_fixture.gd). A report, not a balance verdict: simple policies, several seeds.
##   1 RUSH   PROBE-reveal THE HEARTH and break both DEADLOCKs as soon as they can be, straight through live GUARD.
##   2 SAFE   break THERMOSTAT's GUARD (S2) first, then reveal and break the DEADLOCKs.
##   3 TRACE  JAMMER and break the TRACE keys first (SMART SPEAKER S2, THE HEARTH S1 once seen), then GUARD, then the locks.
## Each run records BW spent, VITAE before / after the BREACH heal and when the encounter ends (DEADLOCK-PAIN-001: nothing
## fires after the BREACH), TRACE, extracted CRED and
## the victory payout. Run: Godot --headless --path godot --script res://tests/playtest_hearth.gd

const Fixture := preload("res://tests/hearth_fixture.gd")
const SEEDS := [9201, 9202, 9203, 9204, 9205, 9206]

func _initialize() -> void:
	print("ENTRY: " + Fixture.describe(Fixture.before_entry()))
	for policy in ["RUSH", "SAFE", "TRACE"]:
		var rows := []
		for seed in SEEDS: rows.append(play(seed, policy))
		report(policy, rows)
	quit()

func ix(g: Game, id: String) -> int:
	for k in g.enc.ice.size():
		if g.enc.ice[k].id == id: return k
	return -1

func play_id(g: Game, id: String, target := -1, mode := "") -> bool:
	for c in g.hand.duplicate():
		if String(c.id) == id and g.can_play(c.uid).ok:
			if g.play_card(c.uid, target, mode):
				_resolve_choice(g)
				return true
	return false

func _resolve_choice(g: Game) -> void:
	var guard := 0
	while g.phase == "CHOICE" and guard < 6:
		guard += 1
		if g.pending.get("kind", "") == "discard":
			g.choose(g.hand[0].uid)
		elif g.pending.has("options") and not g.pending.options.is_empty():
			g.choose(g.pending.options[0])
		else:
			g.pending = {}; g.phase = "PLAYER"

func try_break(g: Game, id: String, s: int) -> bool:
	var i := ix(g, id)
	if g.phase != "PLAYER" or i < 0 or g.enc.ice[i].broken[s]: return false
	var info := g.break_info(i, s)
	if not info.get("ok", false) or int(info.get("cost", 99)) > g.bw: return false
	return g.break_sub(i, s)

## Boost `pick` toward `target`'s STR, keeping `keep` BW back for a break.
func build(g: Game, pick: String, target: String, keep: int) -> void:
	var p: Array = g.installed.filter(func(x): return x.inst.id == pick)
	var t := ix(g, target)
	if p.is_empty() or t < 0 or g.phase != "PLAYER": return
	while g.pick_str(p[0]) < g.ice_str(t) and g.bw > keep and g.can_boost(p[0].inst.uid).ok:
		g.boost_pick(p[0].inst.uid)

func install(g: Game) -> void:
	for id in ["VOID_ICEPICK", "TUMBLER_ICEPICK", "RAINBOW_TABLE", "BATTERING_RAM", "BASIC_EXTRACTOR"]:
		if not g.installed.any(func(p): return p.inst.id == id): play_id(g, id)

func play(seed: int, policy: String) -> Dictionary:
	var g := Fixture.before_entry(seed)
	var start := {"vitae": g.vitae, "trace": g.trace, "cred": g.cred}
	Fixture.enter(g)
	var out := {"seed": seed, "turns": 0, "bw": 0, "guard_hits": 0, "guard_vitae": 0, "vitae_pre_heal": -1, "vitae_post_heal": -1,
		"vitae_at_end": -1, "trace_at_breach": -1, "extracted": 0, "victory": 0, "result": "", "reserve": int(g.enc.reserve)}
	var guard := 0
	while guard < 30 and g.phase == "PLAYER":
		guard += 1
		out.turns = int(g.enc.turn)
		var bw0: int = g.bw
		install(g)
		var h: int = ix(g, "THE_HEARTH")
		if policy == "TRACE":
			play_id(g, "JAMMER")
			try_break(g, "SMART_SPEAKER", 1)
			if g.enc.ice[h].seen[0]: try_break(g, "THE_HEARTH", 0)
			try_break(g, "THERMOSTAT", 1)
		if policy == "SAFE":
			try_break(g, "THERMOSTAT", 1)
		var go: bool = policy == "RUSH" or g.enc.ice[ix(g, "THERMOSTAT")].broken[1]
		if go:
			if g.enc.ice[h].seen.count(false) > 0: play_id(g, "PROBE", h, "reveal")
			for s in [3, 2]:
				if not g.enc.breached and g.enc.ice[h].seen[s]:
					var n0: int = g.events.filter(func(e): return e.t == "GUARD_HIT").size()
					if try_break(g, "THE_HEARTH", s):
						var gh: Array = g.events.filter(func(e): return e.t == "GUARD_HIT")
						if gh.size() > n0:
							out.guard_hits += 1; out.guard_vitae += int(gh[-1].vitae_lost)
						if g.enc.breached and out.vitae_post_heal < 0:
							var heal: Array = g.events.filter(func(e): return e.t == "BREACH_HEAL")
							out.vitae_pre_heal = g.vitae - (int(heal[0].amount) if not heal.is_empty() else 0)
							out.vitae_post_heal = g.vitae
							out.trace_at_breach = g.trace
				if g.phase == "DEAD": break
		if g.phase == "DEAD": break
		# Spare BW builds Icepick STR (BOOST-002: boosts last the Node): the TUMBLER pick toward the supports' STR 3 while a
		# support key this policy wants is up, otherwise the VOID pick toward THE HEARTH's STR.
		var need_tumbler: bool = policy != "RUSH" and not g.enc.ice[ix(g, "THERMOSTAT")].broken[1]
		build(g, "TUMBLER_ICEPICK" if need_tumbler else "VOID_ICEPICK", "THERMOSTAT" if need_tumbler else "THE_HEARTH", 1 if not g.enc.breached else 99)
		# Defend with what's left; extract.
		while play_id(g, "PULP_SHIELD") or play_id(g, "HARDENED_SHELL"): pass
		play_id(g, "STIM_PATCH")
		out.bw += bw0 - g.bw
		if g.phase == "PLAYER": g.end_turn()
		if g.phase == "CHOICE": _resolve_choice(g)
		if g.phase in ["PAYLOAD", "REWARD", "SLICE_DONE"]:
			out.vitae_at_end = g.vitae
	out.result = g.phase
	out.extracted = int(out.reserve) - int(g.enc.get("reserve", out.reserve)) if not g.enc.is_empty() else -1
	var victory := g.events.filter(func(e): return e.t == "VICTORY_CRED")
	out.victory = int(victory[0].cred) if not victory.is_empty() else 0
	out["cred"] = g.cred - int(start.cred)
	out["trace"] = g.trace - int(start.trace)
	out["payload"] = g.payload_options
	return out

func report(policy: String, rows: Array) -> void:
	print("\n%s (%d seeds)" % [policy, rows.size()])
	var won := 0
	for r in rows:
		if r.result in ["PAYLOAD", "REWARD", "SLICE_DONE"]: won += 1
		print("  seed %d: %s in %d turns; BW %d; GUARD hits %d (VITAE −%d); VITAE before heal %d → after heal %d → at the end %d; TRACE at BREACH %d (run +%d); extracted %d of %d; victory +%d; CRED +%d; payload %s" %
			[r.seed, r.result, r.turns, r.bw, r.guard_hits, r.guard_vitae, r.vitae_pre_heal, r.vitae_post_heal, r.vitae_at_end, r.trace_at_breach, r.trace, r.extracted, r.reserve, r.victory, r.cred, r.payload])
	print("  %s: %d / %d cleared" % [policy, won, rows.size()])
