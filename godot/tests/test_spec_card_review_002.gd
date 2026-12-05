extends SceneTree
## CARD-REVIEW-002 (designer card review, 2026-12-05): the Modify decisions applied from the review manifest.
## Expectations are written from the review manifest, not read from cards.json or the engine:
##   GHOST SIGNAL text · HARDENED SHELL +9 SHIELD · STRESS TEST −2 STR each ICE · CO-PROCESSOR 1 BW · RAM UPGRADE +2 RAM ·
##   PAYDAY +4 TRACE · PATIENCE +5 SHIELD (clean) · SPAM FILTER BURNs · SKIMMER uninstalls after its end-of-turn extract ·
##   TRACER text prefix. Designer answers (2026-12-05): PAYDAY keeps the "(+N TRACE)" brackets; UNINSTALLER asks DRAW 1
##   or GAIN 1 VITAE after the BURN, every time (never above maximum, allowed at full VITAE); SHATTER keeps "for the rest
##   of the encounter"; the 11 Rejects never appear as rewards; 12 Approves on experimental/playtest cards are approved.

var passed := 0
var failed := 0

func check(ok: bool, what: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("FAIL: " + what)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	print("- texts render as the review manifest wrote them")
	texts()
	print("- values")
	values()
	print("- PATIENCE, HARDENED SHELL, PAYDAY in play")
	plays()
	print("- SPAM FILTER BURNs the first inserted Bloatware; PERSISTENT passes")
	spam_filter()
	print("- SKIMMER pays at end of turn, then uninstalls")
	skimmer()
	print("- UNINSTALLER: BURN, then DRAW or GAIN VITAE")
	uninstaller()
	print("- Rejects are never rewards; Approves are approved")
	rejects_and_approves()
	print("SPEC CARD REVIEW 002: %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))

const WANT_TEXT := {
	"GHOST_SIGNAL": "The first TRACE in the next Corporation Response becomes 0. BURNED.",
	"HARDENED_SHELL": "+9 SHIELD.",
	"STRESS_TEST": "−2 STR each ICE this encounter.",
	"PAYDAY": "Extract 12 CRED. (+4 TRACE)",
	"UNINSTALLER": "Choose a Bloatware in your hand: it's BURNED. DRAW 1 or GAIN 1 VITAE.",
	"SHATTER": "This turn, SLEDGE can break subroutines on target ICE of any type. At the end of your turn, SLEDGE STR = 0 for the rest of the encounter. (+3 TRACE)",
	"PATIENCE": "+5 SHIELD if you've gained no TRACE this encounter; otherwise +2 SHIELD.",
	"SPAM_FILTER": "The first Bloatware the corporation would INSERT each encounter is BURNED.",
	"SKIMMER": "When installed: extract 4 CRED. End of your turn: extract 4 CRED then uninstall this.",
	"RAM_UPGRADE": "+2 RAM.",
	"TRACER": "BLOATWARE · DEAD CODE · PERSISTENT. If TRACER is in your hand at the end of your turn: +3 TRACE, and Black ICE joins the encounter if there is none.",
}

func texts() -> void:
	for id in WANT_TEXT:
		check(CardDB.def(id).text == WANT_TEXT[id], "%s text: %s" % [id, CardDB.def(id).text])

func values() -> void:
	check(int(CardDB.def("CO_PROCESSOR").bw) == 1, "CO-PROCESSOR costs 1 BW")
	check(int(CardDB.def("RAM_UPGRADE").ram_bonus) == 2, "RAM UPGRADE gives +2 RAM")
	check(int(CardDB.def("PAYDAY").trace_cost) == 4, "PAYDAY costs +4 TRACE")
	var g := game()
	var r0 := g.ram_total()
	g.installed.append({"inst": g._new_inst("RAM_UPGRADE"), "boost": 0, "free_used": false})
	check(g.ram_total() - r0 == 2, "installed RAM UPGRADE: +2 RAM (got %d)" % (g.ram_total() - r0))

func game() -> Game:
	var g := Game.new(7)
	g.new_run("RIOT")
	g.node = {"id": "SPEC", "kind": "ICE", "name": "SPEC", "layers": [{"ice": ["COOKIE_WALL"], "reserve": 30}], "next": [0]}
	g._start_ice_node()
	g.vitae = 30; g.max_vitae = 30; g.shield = 0
	g.phase = "PLAYER"; g.pending = {}
	g.hand.clear()
	return g

func play(g: Game, id: String) -> bool:
	var inst := g._new_inst(id)
	g.hand.append(inst)
	g.bw = 10
	return g.play_card(inst.uid)

func plays() -> void:
	var g := game()
	check(play(g, "PATIENCE") and g.shield == 5, "PATIENCE with no TRACE this encounter: +5 SHIELD (got %d)" % g.shield)
	g = game()
	g.enc.trace_gained_enc = 1
	check(play(g, "PATIENCE") and g.shield == 2, "PATIENCE after TRACE: +2 SHIELD (got %d)" % g.shield)
	g = game()
	check(play(g, "HARDENED_SHELL") and g.shield == 9, "HARDENED SHELL: +9 SHIELD (got %d)" % g.shield)
	g = game()
	var t0 := g.trace
	var c0 := g.cred
	check(play(g, "PAYDAY"), "PAYDAY plays")
	check(g.trace - t0 == 4, "PAYDAY: +4 TRACE (got %d)" % (g.trace - t0))
	check(g.cred - c0 == 12, "PAYDAY: extract 12 CRED (got %d)" % (g.cred - c0))

func spam_filter() -> void:
	var g := game()
	g.rack.append(g._new_inst("SPAM_FILTER"))
	g._apply_effect({"k": "INSERT", "v": 1, "card": "SPAM", "to": "draw"})
	check(g.enc.spam_filter_used, "the first insert uses the filter")
	check(g.burned.any(func(c): return c.id == "SPAM"), "the SPAM is BURNED")
	check(not g.discard.any(func(c): return c.id == "SPAM") and not g.draw_pile.any(func(c): return c.id == "SPAM"), "the SPAM is not in the discard or draw pile")
	g._apply_effect({"k": "INSERT", "v": 1, "card": "SPAM", "to": "discard"})
	check(g.discard.any(func(c): return c.id == "SPAM"), "the second insert this encounter is not filtered")
	var h := game()
	h.rack.append(h._new_inst("SPAM_FILTER"))
	h._apply_effect({"k": "INSERT", "v": 1, "card": "TRACER", "to": "discard"})
	check(not h.burned.any(func(c): return c.id == "TRACER"), "a PERSISTENT TRACER is never BURNED (TRACE-002)")
	check(not h.enc.spam_filter_used, "the PERSISTENT TRACER doesn't use up the filter")

func skimmer() -> void:
	var g := game()
	var inst := g._new_inst("SKIMMER")
	g.installed.append({"inst": inst, "boost": 0, "free_used": false})
	g.trace_gained_node = 1   # keep the clean Node bonus out
	var c0 := g.cred
	g.bw = 0
	g.end_turn()
	check(g.cred - c0 == 4, "SKIMMER extracts 4 CRED at end of turn (got %d)" % (g.cred - c0))
	check(not g.installed.any(func(p): return p.inst.uid == inst.uid), "SKIMMER is uninstalled")
	check(g.discard.any(func(c): return c.uid == inst.uid), "SKIMMER goes to the discard pile")

func uninstaller() -> void:
	for pick in [0, 1]:
		for full in [false, true]:
			var g := game()
			g.vitae = 30 if full else 20
			var spam := g._new_inst("SPAM"); g.hand.append(spam)
			for k in 3: g.draw_pile.append(g._new_inst("PROBE"))
			var tag := "%s, %s VITAE" % ["DRAW" if pick == 0 else "VITAE", "full" if full else "20/30"]
			check(play(g, "UNINSTALLER") and g.phase == "CHOICE" and g.pending.kind == "uninstaller", "%s: choose a Bloatware first" % tag)
			g.choose(spam.uid)
			check(g.burned.any(func(c): return c.uid == spam.uid), "%s: the Bloatware is BURNED" % tag)
			check(g.phase == "CHOICE" and g.pending.kind == "uninstaller_reward", "%s: then DRAW or GAIN VITAE is asked" % tag)
			var h0 := g.hand.size()
			g.choose(pick)
			check(g.phase == "PLAYER", "%s: the choice closes" % tag)
			if pick == 0: check(g.hand.size() - h0 == 1 and g.vitae == (30 if full else 20), "%s: draws 1, VITAE unchanged" % tag)
			else: check(g.hand.size() == h0 and g.vitae == (30 if full else 21), "%s: +1 VITAE, never above maximum (got %d)" % [tag, g.vitae])
	var n := game()
	n.draw_pile.append(n._new_inst("PROBE"))
	check(play(n, "UNINSTALLER") and n.phase == "CHOICE" and n.pending.kind == "uninstaller_reward", "no Bloatware in hand: the DRAW-or-VITAE choice is still asked")

const REJECTED := ["BATTERING_RAM", "GHOST_STEP", "DECOY_SIGNAL", "VANISH", "SIDE_CHANNEL", "ROLLING_RESTART", "COVER_FIRE", "KILL_CHAIN", "HANDOFF", "SCALPEL", "MINIMALIST"]
const APPROVED := ["SMASH_AND_GRAB", "ZERO_FOOTPRINT", "REACTIVE_ARMOUR", "COUNTERINTELLIGENCE", "OVERCLOCK", "FEEDBACK_LOOP", "SALVAGE", "ADAPTIVE_DEFENCE", "FOLLOW_THROUGH", "ESCALATION", "AFTERBURN", "REPRISE"]

func rejects_and_approves() -> void:
	var offered := {}
	for pool in ["SHARED", "GENERALIST", "ECHO", "RIOT", "VECTOR"]:
		for rar in ["COMMON", "UNCOMMON", "RARE"]:
			for id in CardDB.reward_pool(pool, rar): offered[id] = true
	for id in REJECTED:
		check(not offered.has(id), "%s is never a reward" % id)
		check(not CardDB.CORE_POOL.has(id), "%s is not in the core pool" % id)
	for id in APPROVED:
		check(String(CardDB.def(id).status.design) == "approved", "%s is approved" % id)
