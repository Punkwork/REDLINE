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
##   IDENTITY CHECK lose 10 CRED; HOUSE CALL Black ICE joins if none (not after BREACH); ACTIVITY REPORT gain 3 TRACE;
##   ACCOUNT FREEZE Extractors don't pay this turn; ACCESS DENIED −1 BW next turn; PRIVACY UPDATE discard 2 random cards.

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
	# ACTIVITY REPORT: +3 TRACE, which can reach 40 and add a TRACER.
	g = with_tracer("TRACER_HALCYON_ACTIVITY_REPORT"); g.trace = 10
	g._end_turn_effects()
	check(g.trace >= 13, "ACTIVITY REPORT: gain 3 TRACE (%d)" % g.trace)
	g = with_tracer("TRACER_HALCYON_ACTIVITY_REPORT"); g.trace = 38
	var dp := tracers_in(g.draw_pile)
	g.enc.breached = true   # keep the response out of the count
	g._end_turn_effects()
	check(g.trace == 40 and tracers_in(g.draw_pile) + tracers_in(g.discard) + tracers_in(g.hand) >= dp + 2, "ACTIVITY REPORT can reach 40: another TRACER")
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
