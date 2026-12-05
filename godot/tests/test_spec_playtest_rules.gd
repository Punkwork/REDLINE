extends SceneTree
## PLAYTEST-ICE-001 rules spec test (designer 2026-12-02). Expectations are literals from the designer's decisions, not
## read back from the engine:
##   DEADLOCK-PAIN-001: a DEADLOCK shares its key with the main threat; BREACH ends the encounter at END TURN (Extractors
##   pay, the Corporation Response is skipped, nothing fires: no PARTING SHOT); LETHAL is presentation only (no doubling);
##   calls home is retired (an unbroken DEADLOCK adds no TRACE of its own).
##   TRACE-003 / TRACE-002a / TRACE-TERM-001a: no reset at 40. Every TRACE gain with positive penetration that reaches 40
##   (or lands while at 40) adds one random TRACER from the current corporation's pool to the draw pile, shuffled; hand and
##   discard untouched. TRACERs persist across Nodes within the corporation; NEW IDENTITY and the corporation transition
##   remove them. Zero penetration: no TRACE-dependent consequence and no TRACER. Consequences resolve before the TRACER.
##   HALCYON TRACERs (designer 2026-12-02: "End of turn in hand"; ACTIVITY REPORT "Yes, like any TRACE"; keep HOUSE CALL):
##   IDENTITY CHECK lose 10 CRED; HOUSE CALL Black ICE joins if none (not after BREACH); ACTIVITY REPORT gain 3 TRACE (never adds a TRACER, PLAYTEST-ICE-001a);
##   ACCOUNT FREEZE Extractors don't pay this turn; ACCESS DENIED −1 BW next turn; PRIVACY UPDATE discard 2 random cards.
##   PLAYTEST-ICE-001 brief: ICE Nodes randomized, 1–2 layers, ICE order doesn't matter; STR FORTRESS 5–12, TUMBLER 3–9,
##   VOID 2–8; every DEADLOCK carries some threat; test AMPLIFY, GUARD and AMEND relationships. The session record's
##   experimental subroutines: PULP 2 per TRACER; TRACE 4, above 20 PULP = penetration × 2; DEADLOCK + PULP = TRACE / 5
##   rounded down; TRACE 5, at 40 unload a Program; DEADLOCK + lose 5 CRED per TRACER.

var passed := 0
var failed := 0

const HALCYON := ["TRACER_HALCYON_IDENTITY_CHECK", "TRACER_HALCYON_HOUSE_CALL", "TRACER_HALCYON_ACTIVITY_REPORT",
	"TRACER_HALCYON_ACCOUNT_FREEZE", "TRACER_HALCYON_ACCESS_DENIED", "TRACER_HALCYON_PRIVACY_UPDATE"]

func check(ok: bool, what: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("FAIL: " + what)

func _initialize() -> void:
	breach_ends_encounter()
	no_lethal_doubling()
	no_calls_home()
	trace_at_forty()
	zero_penetration()
	consequence_before_tracer()
	persistence_and_removal()
	halcyon_tracers()
	roster()
	new_effects()
	relationships()
	generation()
	print("SPEC PLAYTEST RULES: %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))

func fight(ids: Array, seed := 5, layers := 1) -> Game:
	var g := Game.new(seed)
	g.new_run("RIOT")
	var ls := []
	for k in layers: ls.append({"ice": ids, "reserve": 20})
	g.node = {"id": "SPEC", "kind": "ICE", "name": "SPEC", "layers": ls, "next": [0]}
	g._start_ice_node()
	for c in g.hand.duplicate(): g.discard.append(g._take_from(g.hand, c.uid))
	g.bw = 30; g.vitae = 30; g.max_vitae = 30; g.shield = 0; g.phase = "PLAYER"; g.pending = {}
	return g

func tracers_in(pile: Array) -> int:
	return pile.filter(func(c): return Game.is_tracer(String(c.id))).size()

func all_tracers(g: Game) -> int:
	return tracers_in(g.hand) + tracers_in(g.draw_pile) + tracers_in(g.discard)

func extractor(g: Game) -> void:
	var c: Dictionary = g._new_inst("BASIC_EXTRACTOR")
	g.installed.append({"inst": c, "boost": 0, "free_used": false})

func breach(g: Game) -> void:
	for i in g.enc.ice.size():
		var d := g.ice_definition(g.enc.ice[i])
		for s in d.subs.size():
			if Game._has_deadlock(d.subs[s]):
				while not g.enc.ice[i].broken[s]: g._do_break(i, s)

func breach_ends_encounter() -> void:
	var g := fight(["COOKIE_WALL"], 5, 2)
	extractor(g)
	var cred0 := g.cred
	breach(g)
	check(g.enc.breached, "BREACH once every DEADLOCK is broken")
	var v := g.vitae
	g.animate = true
	g.end_turn()
	check(g.cred > cred0, "Extractors pay at the BREACH END TURN (+%d CRED)" % (g.cred - cred0))
	check(g.response_queue.is_empty() and g.vitae == v, "nothing fires: no Corporation Response, no PARTING SHOT")
	check(g.phase == "DEEPER", "the encounter ends at that END TURN (phase %s)" % g.phase)

func no_lethal_doubling() -> void:
	var g := fight(["COOKIE_WALL"])
	var ice: Dictionary = g.enc.ice[0]
	ice["lethal"] = true
	check(int(g.effect_value(ice, {"k": "PULP", "v": 5}).v) == 5, "LETHAL: PULP 5 stays 5")
	check(int(g.effect_value(ice, {"k": "TRACE", "v": 4}).v) == 4, "LETHAL: TRACE 4 stays 4")

func no_calls_home() -> void:
	var g := fight(["COOKIE_WALL"])
	var d := g.ice_definition(g.enc.ice[0])
	for s in d.subs.size():
		if not Game._has_deadlock(d.subs[s]): g.enc.ice[0].broken[s] = true
	for r in 4:
		g.enc.ice[0].responses = r + 3   # well past any "first time"
		var e := g.effect_value(g.enc.ice[0], {"k": "DEADLOCK"})
		check(int(e.get("calls", 0)) == 0, "a bare DEADLOCK adds no TRACE (response %d)" % (r + 4))

func trace_at_forty() -> void:
	var g := fight(["COOKIE_WALL"])
	var hand0 := tracers_in(g.hand); var disc0 := tracers_in(g.discard)
	var deck0 := g.run_deck.size()
	g.trace = 37
	g.add_trace(3, false)
	check(g.trace == 40 and tracers_in(g.draw_pile) == 1, "reaching exactly 40: one TRACER in the draw pile, TRACE stays 40")
	check(tracers_in(g.hand) == hand0 and tracers_in(g.discard) == disc0, "hand and discard untouched")
	check(String(g.draw_pile.filter(func(c): return Game.is_tracer(String(c.id)))[0].id) in HALCYON, "it is one of HALCYON's six")
	check(g.run_deck.size() == deck0 + 1, "it joins the run deck (persists across Nodes)")
	g.add_trace(1, false)
	check(g.trace == 40 and tracers_in(g.draw_pile) == 2, "a further TRACE with penetration at 40: another TRACER")
	g.add_trace(25, false)
	check(tracers_in(g.draw_pile) == 3, "one TRACER per attempt, however large (uncapped penetration)")
	# Randomness: over many draws every HALCYON TRACER turns up.
	var seen := {}
	var r := fight(["COOKIE_WALL"], 9)
	r.trace = 40
	for k in 60: r.add_trace(1, false)
	for c in r.draw_pile:
		if Game.is_tracer(String(c.id)): seen[String(c.id)] = true
	check(seen.size() == 6, "60 TRACERs cover all six HALCYON TRACERs (%d)" % seen.size())
	# Outside an encounter: it waits for the next encounter (one, interpretation to confirm).
	var h := Game.new(2); h.new_run("RIOT")
	h.trace = 39; h.add_trace(4, false); h.add_trace(2, false)
	check(h.trace == 40 and h.tracers_due == 1, "outside an encounter: one TRACER waits (%d)" % h.tracers_due)

func zero_penetration() -> void:
	var g := fight(["COOKIE_WALL"])
	g.trace = 40
	var n0 := tracers_in(g.draw_pile)
	g.add_trace(0, false)
	check(tracers_in(g.draw_pile) == n0, "zero penetration at 40: no TRACER")
	# A TRACE subroutine fully prevented (JAMMER) resolves no rider.
	g.trace = 10
	g.enc["jammer"] = 1
	g.acting_ice = g.enc.ice[0]
	var v := g.vitae
	g.resolving_subroutine = true
	g._apply_effect({"k": "TRACE", "v": 3, "then": [{"k": "PULP", "v": 4}]})
	g.resolving_subroutine = false
	check(g.trace == 10 and g.vitae == v, "fully prevented TRACE: no gain and no rider (TRACE-TERM-001a)")

func consequence_before_tracer() -> void:
	# A full subroutine: ALARM PANEL S1 (threshold TRACE ▸ PULP) from 37: the PULP lands and a TRACER follows.
	var g := fight(["ALARM_PANEL"])
	g.trace = 37
	g.phase = "RESPONSE"
	g.response_queue = [{"ref": g.enc.ice[0], "sub": 0, "effects": IceDB.def("ALARM_PANEL").subs[0]}]
	var v := g.vitae
	g.response_step()
	check(g.vitae < v and tracers_in(g.draw_pile) == 1 and g.trace == 40, "the threshold rider's PULP lands and a TRACER follows")
	# Order: while a subroutine resolves, the TRACER waits; it is added only once the subroutine has finished.
	var h := fight(["COOKIE_WALL"])
	h.trace = 38
	h.resolving_subroutine = true
	h.add_trace(3, true)
	check(h.tracers_due == 1 and tracers_in(h.draw_pile) == 0, "during the subroutine: the TRACER is owed, not yet added")
	h._apply_effect({"k": "PULP", "v": 2})
	check(tracers_in(h.draw_pile) == 0, "the subroutine's own consequence resolves first")
	h.resolving_subroutine = false
	h._flush_tracers()
	check(h.tracers_due == 0 and tracers_in(h.draw_pile) == 1, "then the TRACER is shuffled in")

func persistence_and_removal() -> void:
	var g := fight(["COOKIE_WALL"])
	g.trace = 40
	g.add_trace(1, false)
	var id := String(g.draw_pile.filter(func(c): return Game.is_tracer(String(c.id)))[0].id)
	g._end_ice_node()
	g.node = {"id": "N2", "kind": "ICE", "name": "N2", "layers": [{"ice": ["CAPTCHA"], "reserve": 10}], "next": [0]}
	g._start_ice_node()
	check(all_tracers(g) == 1 and (g.hand + g.draw_pile).any(func(c): return String(c.id) == id), "the TRACER comes back in the next Node")
	# NEW IDENTITY removes every TRACER, run deck included.
	g.phase = "PLAYER"; g.pending = {}
	g.caps.append({"uid": 99001, "id": "NEW_IDENTITY"})
	g.use_cap(99001)
	check(all_tracers(g) == 0 and not g.run_deck.any(func(c): return Game.is_tracer(String(c.id))) and g.trace == 0, "NEW IDENTITY removes every TRACER and resets TRACE")
	# Corporation transition removes them too.
	g.trace = 40; g.add_trace(1, false)
	g.begin_corporation()
	check(all_tracers(g) == 0 and not g.run_deck.any(func(c): return Game.is_tracer(String(c.id))), "the corporation transition removes every TRACER")

func with_tracer(id: String, ids := ["COOKIE_WALL"]) -> Game:
	var g := fight(ids)
	g.hand.append(g._new_inst(id))
	return g

func halcyon_tracers() -> void:
	for id in HALCYON:
		var d := CardDB.def(id)
		check(not d.is_empty() and CardDB.persistent(id) and d.get("unplayable", false), "%s: built, DEAD CODE, PERSISTENT" % id)
		var g := with_tracer(id)
		var c: Dictionary = g.hand[-1]
		check(not g.can_play(c.uid).ok, "%s can't be played" % id)
	# IDENTITY CHECK: −10 CRED, floored at 0.
	var g := with_tracer("TRACER_HALCYON_IDENTITY_CHECK"); g.cred = 25
	g._end_turn_effects()
	check(g.cred == 15, "IDENTITY CHECK: lose 10 CRED (%d)" % g.cred)
	g = with_tracer("TRACER_HALCYON_IDENTITY_CHECK"); g.cred = 4
	g._end_turn_effects()
	check(g.cred == 0, "IDENTITY CHECK: CRED floors at 0")
	# HOUSE CALL: Black ICE joins if none; not after BREACH.
	g = with_tracer("TRACER_HALCYON_HOUSE_CALL")
	g._end_turn_effects()
	check(g.enc.ice.any(func(x): return bool(g.ice_definition(x).get("black", false))), "HOUSE CALL: Black ICE joins")
	g = with_tracer("TRACER_HALCYON_HOUSE_CALL"); g.enc.breached = true
	g._end_turn_effects()
	check(not g.enc.ice.any(func(x): return bool(g.ice_definition(x).get("black", false))), "HOUSE CALL: not after BREACH")
	# ACTIVITY REPORT: +3 TRACE, which can reach 40 but never adds a TRACER (PLAYTEST-ICE-001a, designer 2026-12-03).
	g = with_tracer("TRACER_HALCYON_ACTIVITY_REPORT"); g.trace = 10
	g._end_turn_effects()
	check(g.trace >= 13, "ACTIVITY REPORT: gain 3 TRACE (%d)" % g.trace)
	g = with_tracer("TRACER_HALCYON_ACTIVITY_REPORT"); g.trace = 38
	var dp := tracers_in(g.draw_pile)
	g.enc.breached = true   # keep the response out of the count
	g._end_turn_effects()
	check(g.trace == 40 and tracers_in(g.draw_pile) + tracers_in(g.discard) + tracers_in(g.hand) == dp + 1, "ACTIVITY REPORT can reach 40 but adds no TRACER")
	g = with_tracer("TRACER_HALCYON_ACTIVITY_REPORT"); g.trace = 40
	dp = tracers_in(g.draw_pile) + tracers_in(g.discard) + tracers_in(g.hand)
	g.enc.breached = true
	g._end_turn_effects()
	check(g.trace == 40 and tracers_in(g.draw_pile) + tracers_in(g.discard) + tracers_in(g.hand) == dp, "ACTIVITY REPORT at 40: no TRACER (no loop)")
	g = with_tracer("TRACER_HALCYON_ACTIVITY_REPORT"); g.trace = 40
	dp = tracers_in(g.draw_pile) + tracers_in(g.discard) + tracers_in(g.hand)
	g.add_trace(2, false)
	g._flush_tracers()
	check(tracers_in(g.draw_pile) + tracers_in(g.discard) + tracers_in(g.hand) == dp + 1, "other TRACE at 40 still adds a TRACER")
	# ACCOUNT FREEZE: Extractors don't pay this turn.
	g = with_tracer("TRACER_HALCYON_ACCOUNT_FREEZE"); extractor(g)
	g.vitae = 999; g.max_vitae = 999
	var cred0 := g.cred
	g._end_turn_effects()
	check(g.cred == cred0, "ACCOUNT FREEZE: the Extractor pays nothing (+%d)" % (g.cred - cred0))
	# ACCESS DENIED: −1 BW next turn.
	g = with_tracer("TRACER_HALCYON_ACCESS_DENIED")
	g.vitae = 999; g.max_vitae = 999
	g._end_turn_effects()
	while g.phase == "RESPONSE" and not g.response_queue.is_empty(): g.response_step()
	if g.phase == "RESPONSE": g.response_finish()
	if g.phase == "CHOICE": g.choose(g.hand[0].uid)
	check(g.bw == Game.BW_PER_TURN - 1, "ACCESS DENIED: next turn starts with 1 BW less (%d)" % g.bw)
	# PRIVACY UPDATE: two random cards from the next hand.
	g = with_tracer("TRACER_HALCYON_PRIVACY_UPDATE")
	g.vitae = 999; g.max_vitae = 999
	g.enc["jammer"] = 99
	g._end_turn_effects()
	while g.phase == "RESPONSE" and not g.response_queue.is_empty(): g.response_step()
	if g.phase == "RESPONSE": g.response_finish()
	check(g.log.any(func(l): return String(l).begins_with("PRIVACY UPDATE:") and String(l).contains("discarded")), "PRIVACY UPDATE: cards discarded from the next hand")
	check(g.hand.size() <= g.draw_size() - 2, "PRIVACY UPDATE: the new hand is 2 smaller (%d of %d)" % [g.hand.size(), g.draw_size()])

const RANGE := {"FORTRESS": [5, 12], "TUMBLER": [3, 9], "VOID": [2, 8]}
const THREATS := ["PULP", "PULP_CURVE", "TRACE", "CORTEX", "BW_DRAIN", "DISCARD", "FORGET", "INSERT", "HARDEN", "SHIELD_BREAK", "RETALIATE", "CRED_LOSS", "UNLOAD"]

func formation_ids() -> Array:
	var out := []
	for tier in IceDB.PLAYTEST:
		for f in IceDB.PLAYTEST[tier]:
			for id in f:
				if not out.has(id): out.append(id)
	return out

func roster() -> void:
	check(IceDB.PLAYTEST.has("T1") and IceDB.PLAYTEST.has("T2"), "Tier 1 and Tier 2 playtest formations")
	var ids := formation_ids()
	check(ids.size() >= 20, "a roster of playtest ICE (%d)" % ids.size())
	var types := {}
	for id in ids:
		var d := IceDB.def(id)
		types[String(d.type)] = true
		var r: Array = RANGE[String(d.type)]
		check(int(d.str) >= r[0] and int(d.str) <= r[1], "%s: STR %d within %s %d–%d" % [id, int(d.str), d.type, r[0], r[1]])
		check(IceDB.design_status(id) == "playtest", "%s: playtest design" % id)
	check(types.size() == 3, "all three ICE types appear")
	# Every DEADLOCK that can be met on the playtest map shares its key with a threat.
	var live := ids.duplicate()
	for id in ["WELCOME_MAT", "PORCH_LIGHT", "GARDEN_GATE", "ACCEPT_ALL", "REJECT_ALL", "MEMORY_LANE", "SMART_SPEAKER", "THERMOSTAT", "THE_HEARTH"]: live.append(id)
	for id in live:
		var subs: Array = IceDB.def(id).subs
		for k in subs.size():
			var ks: Array = (subs[k] as Array).map(func(e): return String(e.k))
			if ks.has("DEADLOCK"):
				check(ks.any(func(x): return THREATS.has(x)), "%s S%d: the DEADLOCK shares its key with a threat" % [id, k + 1])
	# Coverage: every new primitive and every relationship is on the roster.
	var seen := {}
	for id in ids:
		for sub in IceDB.def(id).subs:
			for e in sub:
				seen[String(e.k)] = true
				if e.has("pulp_mode"): seen["PULP:" + String(e.pulp_mode)] = true
				if e.has("trace_mode"): seen["TRACE:" + String(e.trace_mode)] = true
				for rider in e.get("then", []):
					seen[String(rider.k)] = true
					if rider.has("per_penetration"): seen["per_penetration"] = true
	for want in ["GUARD", "AMPLIFY", "AMEND", "CRED_LOSS", "UNLOAD", "PULP:TRACER", "PULP:EXPOSURE", "TRACE:THRESHOLD", "TRACE:SPOOF", "TRACE:MAX", "per_penetration", "SHIELD_BREAK", "BW_DRAIN", "CORTEX", "DISCARD"]:
		check(seen.has(want), "the roster uses %s" % want)

func new_effects() -> void:
	# PULP 2 per TRACER (WATCHLIST S1).
	var g := fight(["WATCHLIST"])
	var e: Dictionary = IceDB.def("WATCHLIST").subs[0][0]
	check(int(g.effect_value(g.enc.ice[0], e).v) == 0, "PULP per TRACER: no TRACERs, no PULP")
	for k in 3: g.draw_pile.append(g._new_inst("TRACER_HALCYON_HOUSE_CALL"))
	check(int(g.effect_value(g.enc.ice[0], e).v) == 6, "PULP 2 per TRACER: 3 TRACERs, PULP 6")
	# DEADLOCK + PULP = TRACE / 5, rounded down (WATCHLIST S3).
	var x: Dictionary = IceDB.def("WATCHLIST").subs[2][0]
	g.trace = 24
	check(int(g.effect_value(g.enc.ice[0], x).v) == 4, "PULP = TRACE / 5: 24 → 4")
	g.trace = 40
	check(int(g.effect_value(g.enc.ice[0], x).v) == 8, "PULP = TRACE / 5: 40 → 8")
	# FACE MATCH: TRACE 4, above 20 PULP = penetration × 2.
	var f := fight(["FACE_MATCH"])
	f.acting_ice = f.enc.ice[0]
	var fm: Dictionary = IceDB.def("FACE_MATCH").subs[0][0]
	f.trace = 10; var v := f.vitae
	f._apply_effect(f.effect_value(f.enc.ice[0], fm))
	check(f.trace == 14 and f.vitae == v, "FACE MATCH at 14 TRACE: not above 20, no PULP")
	f.trace = 20; v = f.vitae
	f._apply_effect(f.effect_value(f.enc.ice[0], fm))
	check(f.trace == 24 and v - f.vitae == 8, "FACE MATCH above 20: PULP = 4 × 2 = 8 (%d)" % (v - f.vitae))
	f.trace = 38; v = f.vitae
	f._apply_effect(f.effect_value(f.enc.ice[0], fm))
	check(v - f.vitae == 8, "penetration is uncapped by the meter: 4 still lands at 38 → PULP 8 (%d)" % (v - f.vitae))
	f.rustler = "ECHO"   # LOW PROFILE: −1 TRACE
	f.trace = 30; v = f.vitae
	f._apply_effect(f.effect_value(f.enc.ice[0], fm))
	check(v - f.vitae == 6, "prevention reduces the consequence: penetration 3 → PULP 6 (%d)" % (v - f.vitae))
	# REMOTE WIPE: TRACE 5; at 40, unload a Program.
	var w := fight(["REMOTE_WIPE"])
	w.acting_ice = w.enc.ice[0]
	extractor(w)
	var rw: Dictionary = IceDB.def("REMOTE_WIPE").subs[0][0]
	w.trace = 20
	w._apply_effect(w.effect_value(w.enc.ice[0], rw))
	check(w.installed.size() == 1, "REMOTE WIPE below 40: nothing unloaded")
	w.trace = 36
	w._apply_effect(w.effect_value(w.enc.ice[0], rw))
	check(w.trace == 40 and w.installed.is_empty() and w.discard.any(func(c): return c.id == "BASIC_EXTRACTOR"), "REMOTE WIPE reaching 40: a Program is unloaded to the discard pile")
	# DATA BROKER: DEADLOCK + lose 5 CRED per TRACER.
	var b := fight(["DATA_BROKER"])
	b.acting_ice = b.enc.ice[0]
	b.cred = 30
	var db: Dictionary = IceDB.def("DATA_BROKER").subs[0][0]
	b._apply_effect(b.effect_value(b.enc.ice[0], db))
	check(b.cred == 30, "no TRACERs: no CRED lost")
	b.draw_pile.append(b._new_inst("TRACER_HALCYON_IDENTITY_CHECK")); b.discard.append(b._new_inst("TRACER_HALCYON_ACCESS_DENIED"))
	b._apply_effect(b.effect_value(b.enc.ice[0], db))
	check(b.cred == 20, "2 TRACERs: −10 CRED (%d)" % b.cred)
	b.cred = 3
	b._apply_effect(b.effect_value(b.enc.ice[0], db))
	check(b.cred == 0, "CRED floors at 0")
	# The words on screen name the new effects.
	check(VisibleStateAdapter.effect_word(e) == "PULP 2 PER TRACER", "word: PULP 2 PER TRACER")
	check(VisibleStateAdapter.effect_word(fm).contains("PULP 2 × PENETRATION"), "word: the penetration rider (%s)" % VisibleStateAdapter.effect_word(fm))
	check(VisibleStateAdapter.effect_rule(g.effect_value(g.enc.ice[0], x)).contains("divided by 5"), "rule text: TRACE divided by 5")

func relationships() -> void:
	# GUARD: SIREN guards SECURITY PANEL's DEADLOCK key.
	var g := fight(["SIREN", "SECURITY_PANEL"])
	var v := g.vitae
	g._do_break(1, 1)
	check(v - g.vitae == 3 and g.events.any(func(e): return e.t == "GUARD_HIT"), "GUARD: breaking SECURITY PANEL's DEADLOCK under live SIREN costs PULP 3 (%d)" % (v - g.vitae))
	var h := fight(["SIREN", "SECURITY_PANEL"])
	h._do_break(0, 0)
	v = h.vitae
	h._do_break(1, 1)
	check(h.vitae == v, "GUARD broken first: no hit")
	# AMPLIFY: RANGE EXTENDER +2 STR on SMART HUB; SMART HUB's PULP is half its STR.
	var a := fight(["RANGE_EXTENDER", "SMART_HUB"])
	check(a.ice_str(1) == 8, "AMPLIFY: SMART HUB 6 + 2 = 8 (%d)" % a.ice_str(1))
	check(int(a.effect_value(a.enc.ice[1], IceDB.def("SMART_HUB").subs[0][0]).v) == 6, "SMART HUB PULP = half of 8, +2 (PULP-STR-002) = 6")
	a._do_break(0, 0)
	a._sync_strengths()
	check(a.ice_str(1) == 6, "AMPLIFY broken: back to 6")
	# AMEND: TERMS UPDATE amends COMPLIANCE BOT's PULP.
	var m := fight(["TERMS_UPDATE", "COMPLIANCE_BOT"])
	m.acting_ice = m.enc.ice[0]
	m._apply_effect({"k": "AMEND", "v": 1})
	check(int(m.enc.ice[1].get("amend", 0)) == 1, "AMEND: the ICE on its right gets +1 on its PULP this response")

func generation() -> void:
	var tiers := {"T1": {}, "T2": {}}
	var layouts := {}
	for k in 20:
		var g := Game.new(500 + k); g.new_run("GENERALIST"); g.use_generated_map(k)
		for ri in range(1, g.map_rows.size() - 1):
			for n in g.map_rows[ri]:
				if n.kind != "ICE" or n.get("miniboss", false) or n.get("central", false): continue
				var tier := "T2" if ri >= 8 else "T1"
				check(String(n.get("tier", "")) == tier, "map %d %s: tier %s by row" % [k, n.id, tier])
				check(n.layers.size() >= 1 and n.layers.size() <= 2 and (ri != 8 or n.layers.size() == 2), "map %d %s: 1–2 layers (row 9: 2)" % [k, n.id])
				layouts[n.layers.size()] = true
				for L in n.layers:
					check((IceDB.PLAYTEST[tier] as Array).any(func(f): return f == L.ice), "map %d %s: a %s formation %s" % [k, n.id, tier, L.ice])
					tiers[tier][str(L.ice)] = true
	check(layouts.has(1) and layouts.has(2), "both 1- and 2-layer Nodes occur")
	check(tiers.T1.size() == IceDB.PLAYTEST.T1.size() and tiers.T2.size() == IceDB.PLAYTEST.T2.size(), "every formation is dealt somewhere in 20 maps (T1 %d/%d, T2 %d/%d)" % [tiers.T1.size(), IceDB.PLAYTEST.T1.size(), tiers.T2.size(), IceDB.PLAYTEST.T2.size()])
	# Randomized per run, fixed within a run.
	var a := Game.new(77); a.new_run("RIOT"); a.use_generated_map(3)
	var a2 := Game.new(77); a2.new_run("RIOT"); a2.use_generated_map(3)
	var b := Game.new(78); b.new_run("RIOT"); b.use_generated_map(3)
	var la := str(a.map_rows.map(func(r): return r.map(func(n): return n.layers)))
	check(la == str(a2.map_rows.map(func(r): return r.map(func(n): return n.layers))), "the same run and map deal the same Nodes")
	check(la != str(b.map_rows.map(func(r): return r.map(func(n): return n.layers))), "another run on the same map deals different Nodes")
