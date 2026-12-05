extends SceneTree
## DEADLOCK-PAIN-001 spec test (designer 2026-12-02; Master Design DEADLOCK-PAIN-001 and EXPOSED-001a; Core Rules §4 BREACH,
## §4.3, §5.2). Expected values are literals from the approved text and the card texts, never read back from the engine:
##   §4 BREACH: "When you press END TURN, end-of-turn effects resolve (your Extractors pay out, 4.3), the Corporation
##     Response is skipped and nothing fires: the encounter ends." (Replaces BREACH-001's PARTING SHOT.)
##   §4.3 (EXPOSED-001a): end of turn runs "Extractors pay out … on every turn, the BREACH turn included", then "the other
##     end-of-turn effects (for example TRACERs in hand)".
##   §5.2: "The DEADLOCK is the pain: every DEADLOCK shares its key with its ICE's main threat … so it hurts every
##     Corporation Response until it is broken, and breaking the key stops both." Calls home is retired: a DEADLOCK does
##     nothing when it fires. LETHAL's doubling is retired; the forms (WARY, LETHAL) stay as presentation.
##   Card texts: BASIC EXTRACTOR "End of your turn: extract 3 CRED." · DATA SIPHON 6 · SKIMMER 4 at end of turn ·
##     SLOW DRIP 3, or 6 with no TRACE gained this encounter · SMASH & GRAB 3, +1 TRACE if below 20 · TRACER in hand at end
##     of turn: +3 TRACE, and Black ICE joins if there is none (not after BREACH, TRACE-002).
## The playtest report (EXPOSED-001a: "when they breach, they do not get to extract that turn") was reproduced on
## 2026-12-02: the engine paid, but the payout was hidden by the screen the encounter ends on. The app check below
## covers the fix (the DEEPER / PAYLOAD / REWARD screen states the BREACH turn's payout).

var passed := 0
var failed := 0

func check(ok: bool, what: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("FAIL: " + what)

func _initialize() -> void:
	call_deferred("run")

func frames(n := 3) -> void:
	for i in n: await process_frame

func run() -> void:
	root.size = Vector2i(1600, 1000)
	print("- the BREACH turn extracts (every end-of-turn Extractor, layers, animation, small and empty reserves)")
	breach_turn_extracts()
	print("- END TURN after a BREACH: Extractors first, then the other end-of-turn effects; nothing fires; the encounter ends")
	breach_fires_nothing()
	print("- a key holding DEADLOCK plus a threat fires that threat each response until it is broken")
	deadlock_carries_the_threat()
	print("- calls home and LETHAL's doubling are gone; the forms stay as presentation")
	retired_rules()
	print("- the app: the BREACH turn's payout is on the screen the encounter ends on")
	await app_payout()
	print("SPEC DEADLOCK PAIN: %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))

# --- fixtures ---------------------------------------------------------------------------------

## A FORTRESS with no RECHARGE, so every response fires: S1 PULP 2 · S2 TRACE 2 · S3 CORTEX 1 · S4 DEADLOCK.
const OPEN_WALL := {"name": "SPEC WALL", "type": "FORTRESS", "str": 9, "tier": "T1",
	"subs": [[{"k": "PULP", "v": 2}], [{"k": "TRACE", "v": 2}], [{"k": "CORTEX", "v": 1}], [{"k": "DEADLOCK"}]]}

func game_with(def: Dictionary, layers := 1, reserve := 30, seed := 7) -> Game:
	var g := Game.new(seed)
	g.new_run("RIOT")   # no READY RIG prompt
	var ls := []
	for k in layers: ls.append({"ice": ["COOKIE_WALL"], "reserve": reserve})
	g.node = {"id": "SPEC", "kind": "ICE", "name": "SPEC", "layers": ls, "next": [0]}
	g._start_ice_node()
	var ice: Dictionary = g._new_ice("COOKIE_WALL", def.duplicate(true))
	for s in ice.seen.size(): ice.seen[s] = true
	g.enc.ice = [ice]
	g.vitae = 30; g.max_vitae = 30; g.shield = 0
	g.phase = "PLAYER"; g.pending = {}
	return g

func install(g: Game, id: String) -> void:
	g.installed.append({"inst": g._new_inst(id), "boost": 0, "free_used": false})

## Break every DEADLOCK key (and only those): BREACH.
func breach(g: Game) -> void:
	for i in g.enc.ice.size():
		var subs: Array = g.ice_definition(g.enc.ice[i]).subs
		for s in subs.size():
			if Game._has_deadlock(subs[s]):
				while not g.enc.ice[i].broken[s]: g._do_break(i, s)

## END TURN, then any response the screen would step through; returns the phases seen in between.
func end_turn_watch(g: Game) -> Array:
	var seen := []
	g.end_turn()
	seen.append(g.phase)
	var guard := 0
	while g.phase == "RESPONSE" and guard < 50:
		guard += 1
		if g.response_queue.is_empty(): g.response_finish()
		else: g.response_step()
		seen.append(g.phase)
	return seen

## One Corporation Response from the Rustler's turn (nothing played); returns [VITAE lost, TRACE gained].
func respond(g: Game) -> Array:
	var v := g.vitae
	var t := g.trace
	g.shield = 0
	g.bw = 0
	g.end_turn()
	if g.phase == "CHOICE": g.choose(g.pending.get("options", [g.hand[0].uid if not g.hand.is_empty() else -1])[0])
	return [v - g.vitae, g.trace - t]

# --- spec -------------------------------------------------------------------------------------

func breach_turn_extracts() -> void:
	# Each end-of-turn Extractor pays its printed amount on the BREACH turn (no TRACE gained this encounter, so SLOW DRIP
	# pays its quiet 6). One and two layers; headless and animated (the app's path).
	var printed := {"BASIC_EXTRACTOR": 3, "DATA_SIPHON": 6, "SKIMMER": 4, "SLOW_DRIP": 6, "SMASH_AND_GRAB": 3}
	for id in printed:
		for layers in [1, 2]:
			for anim in [false, true]:
				var g := game_with(OPEN_WALL, layers)
				install(g, id)
				breach(g)
				check(g.enc.breached and g.phase == "PLAYER", "%s: BREACHED, and the Rustler can still act" % id)
				g.trace_gained_node = 1   # keep the clean Node bonus (+5 CRED) out of the sum
				var c0 := g.cred
				var r0 := int(g.enc.reserve)
				g.animate = anim
				var phases := end_turn_watch(g)
				var want: int = printed[id]
				var tag := "%s, %d layer%s, %s" % [id, layers, "" if layers == 1 else "s", "animated" if anim else "headless"]
				check(g.cred - c0 == want, "%s: the BREACH turn extracts %d CRED (got %d)" % [tag, want, g.cred - c0])
				check(not phases.has("RESPONSE"), "%s: no response follows (%s)" % [tag, phases])
				check(g.phase == ("REWARD" if layers == 1 else "DEEPER"), "%s: the encounter ends (%s)" % [tag, g.phase])
				if layers == 2:
					check(int(g.enc.reserve) == r0 - want, "%s: the reserve pays it (%d → %d)" % [tag, r0, int(g.enc.reserve)])
				check(g.log.has("Extractors pay %d CRED." % want), "%s: the encounter log records the payout" % tag)
	# Two Extractors pay together.
	var two := game_with(OPEN_WALL, 2)
	install(two, "BASIC_EXTRACTOR"); install(two, "DATA_SIPHON")
	breach(two)
	var c2 := two.cred
	two.end_turn()
	check(two.cred - c2 == 9 and int(two.enc.get("turn_payout", 0)) == 9, "BASIC EXTRACTOR + DATA SIPHON: 3 + 6 = 9 CRED on the BREACH turn (got %d)" % (two.cred - c2))
	# A reserve smaller than the payout gives what it holds; an empty reserve gives nothing, and the encounter still ends.
	var small := game_with(OPEN_WALL, 2, 2)
	install(small, "DATA_SIPHON")
	breach(small)
	var c3 := small.cred
	small.end_turn()
	check(small.cred - c3 == 2 and int(small.enc.reserve) == 0 and small.phase == "DEEPER", "reserve 2: DATA SIPHON takes the 2 left (got %d)" % (small.cred - c3))
	var empty := game_with(OPEN_WALL, 2, 0)
	install(empty, "BASIC_EXTRACTOR")
	breach(empty)
	var c4 := empty.cred
	empty.end_turn()
	check(empty.cred == c4 and empty.phase == "DEEPER", "an empty reserve pays nothing; the encounter still ends")

func breach_fires_nothing() -> void:
	# S1 PULP 2, S2 TRACE 2 and S3 CORTEX 1 are revealed and unbroken; only the DEADLOCK is broken.
	var g := game_with(OPEN_WALL, 2)
	breach(g)
	var v := g.vitae
	var t := g.trace
	var cx := g.cortex
	g.events.clear()
	g.animate = true
	var phases := end_turn_watch(g)
	check(not phases.has("RESPONSE") and g.response_queue.is_empty(), "nothing is queued to fire after the BREACH (%s)" % [phases])
	check(g.vitae == v and g.trace == t and g.cortex == cx, "no PULP, TRACE or CORTEX lands (VITAE %d → %d, TRACE %d → %d, CORTEX %d → %d)" % [v, g.vitae, t, g.trace, cx, g.cortex])
	check(not g.events.any(func(e): return String(e.get("t", "")) == "PARTING_SHOT"), "no PARTING SHOT event")
	check(g.phase == "DEEPER", "the encounter ends: go deeper or leave (%s)" % g.phase)
	# Order: Extractors pay first, then the other end-of-turn effects. SMASH & GRAB adds 1 TRACE only below 20; a TRACER in
	# hand adds 3. From TRACE 17: Extractors first → 17 + 1 = 18, then + 3 = 21 (TRACER first would give 20, then no +1).
	var o := game_with(OPEN_WALL, 2)
	install(o, "SMASH_AND_GRAB")
	breach(o)
	o.trace = 17
	o.hand.append(o._new_inst("TRACER"))
	var c0 := o.cred
	o.end_turn()
	check(o.cred - c0 == 3 and o.trace == 21, "EXPOSED-001a order: Extractors (3 CRED, +1 TRACE below 20) before the TRACER's +3 (TRACE 17 → %d, want 21)" % o.trace)
	check(not o._black_ice_present() and o.phase == "DEEPER", "a TRACER on the BREACH turn adds its TRACE but no Black ICE joins (TRACE-002)")
	# The forecast agrees: after the BREACH nothing is incoming and the rail is empty.
	var f := game_with(OPEN_WALL)
	var before := VisibleStateAdapter.incoming(f)
	check(int(before.pulp) == 2 and int(before.trace) == 2 and int(before.cortex) == 1, "before the BREACH: PULP 2, TRACE 2, CORTEX 1 incoming (%s)" % [before])
	breach(f)
	var after := VisibleStateAdapter.incoming(f)
	var ctrl := EncounterController.new(); ctrl.bind(f)
	check(int(after.pulp) == 0 and int(after.trace) == 0 and int(after.cortex) == 0 and bool(after.breached), "after the BREACH: nothing incoming (%s)" % [after])
	check(VisibleStateAdapter.response_model(f, ctrl).is_empty() and VisibleStateAdapter.incoming_pulp(f) == 0, "after the BREACH: the NEXT RESPONSE rail is empty")

func deadlock_carries_the_threat() -> void:
	# A FORTRESS (no RECHARGE): S1 PULP 2 (a side threat) · S2 DEADLOCK + PULP 3 (the main threat on the lock).
	var pain := {"name": "PAIN WALL", "type": "FORTRESS", "str": 9, "tier": "T1",
		"subs": [[{"k": "PULP", "v": 2}], [{"k": "DEADLOCK"}, {"k": "PULP", "v": 3}]]}
	var g := game_with(pain)
	g.vitae = 99; g.max_vitae = 99
	g._do_break(0, 0)   # the side threat is broken; only the DEADLOCK key is left
	var hits := []
	for r in 4: hits.append(respond(g))
	check(hits == [[3, 0], [3, 0], [3, 0], [3, 0]], "DEADLOCK + PULP 3: PULP 3 every response, no TRACE (%s)" % [hits])
	# The key shows its threat like any other key, with the lock badge; the forecast counts it.
	var ctrl := EncounterController.new(); ctrl.bind(g)
	var key: Dictionary = VisibleStateAdapter.ice_models(g, ctrl)[0].keys[1]
	check(String(key.kind) == "PULP" and String(key.value) == "3" and String(key.badge) == "lock", "the key shows PULP 3 with the lock badge (%s %s %s)" % [key.kind, key.value, key.badge])
	var rules := " ".join(key.rules.map(func(r): return String(r.text)))
	check(rules.contains("Blocks BREACH") and rules.contains("Lose 3 VITAE"), "the inspector names both: the lock and the threat (%s)" % rules)
	check(not rules.to_lower().contains("calls home"), "no calls-home text")
	check(VisibleStateAdapter.incoming_pulp(g) == 3, "the PULP forecast counts the DEADLOCK key's PULP 3")
	# Breaking the key stops both: BREACH, and nothing fires.
	g._do_break(0, 1)
	check(g.enc.breached, "breaking the DEADLOCK key: BREACH")
	var v := g.vitae
	g.end_turn()
	check(g.vitae == v and g.phase == "REWARD", "breaking the key stops the threat too; the encounter ends (VITAE %d → %d)" % [v, g.vitae])
	# DEADLOCK + TRACE 2: TRACE 2 each response, flat (no calls-home escalation).
	var tr := {"name": "PAIN WALL", "type": "FORTRESS", "str": 9, "tier": "T1", "subs": [[{"k": "DEADLOCK"}, {"k": "TRACE", "v": 2}]]}
	var h := game_with(tr)
	var traces := []
	for r in 4: traces.append(respond(h)[1])
	check(traces == [2, 2, 2, 2], "DEADLOCK + TRACE 2: TRACE 2 every response, flat (%s)" % [traces])
	# A bare DEADLOCK fires and does nothing (the stall the ICE redesign removes; the build keeps it until then).
	var bare := game_with({"name": "BARE WALL", "type": "FORTRESS", "str": 9, "tier": "T1", "subs": [[{"k": "PULP", "v": 2}], [{"k": "DEADLOCK"}]]})
	bare._do_break(0, 0)
	var none := []
	for r in 4: none.append(respond(bare))
	check(none == [[0, 0], [0, 0], [0, 0], [0, 0]], "a bare DEADLOCK does nothing when it fires (%s)" % [none])

func retired_rules() -> void:
	var g := game_with(OPEN_WALL)
	check(not g.has_method("deadlock_key"), "calls home's per-DEADLOCK count is gone")
	var dl: Dictionary = OPEN_WALL.subs[3][0]
	check(not g.effect_value(g.enc.ice[0], dl).has("calls"), "a DEADLOCK's preview carries no call count")
	# LETHAL by FORM-001's test (below half STR, at least half the subroutines broken): presentation only.
	var ice: Dictionary = g.enc.ice[0]
	g.events.clear()
	ice.str_mod = -6
	g._do_break(0, 1); g._do_break(0, 2)   # 2 of 4 broken; S1 PULP 2 and the DEADLOCK stay
	g._sync_strengths()
	check(g.ice_form(0) == "LETHAL" and bool(ice.get("lethal", false)), "FORM-001: the ICE turns LETHAL (form and lens flag)")
	check(VisibleStateAdapter.mood(g, 0) == "lethal", "its avatar mood is lethal")
	check(g.events.any(func(e): return String(e.get("t", "")) == "ICE_LETHAL"), "ICE_LETHAL is still an event (the avatar mood)")
	check(not g.log.any(func(l): return String(l).contains("LETHAL") or String(l).contains("double")), "PT25-FB-001 (3): no LETHAL line in the log, and no \"double\"")
	check(int(g.effect_value(ice, {"k": "PULP", "v": 2}).v) == 2 and int(g.effect_value(ice, {"k": "TRACE", "v": 2}).v) == 2, "LETHAL changes no value: PULP 2 and TRACE 2 as printed")
	check(respond(g) == [2, 0], "the LETHAL ICE's response deals its printed PULP 2")

func app_payout() -> void:
	var path := "user://redline_flags.json"
	var saved := FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""
	for layers in [1, 2]:
		var app = load("res://scenes/Main.tscn").instantiate()
		root.add_child(app)
		await frames(4)
		app._start_as("GENERALIST")
		await frames()
		var g: Game = app.g
		var ls := []
		for k in layers: ls.append({"ice": ["COOKIE_WALL"], "reserve": 15})
		g.map_rows = [[{"id": "BR", "kind": "ICE", "name": "BREACH TEST", "tier": "T1", "layers": ls, "next": []}]]
		g.map_seed = -1; g.row = -1; g.available = [0]; g.phase = "MAP"
		app.refresh(); await frames()
		g.enter_node(0)
		if g.phase == "READY_RIG": g.skip_ready_rig()
		app.refresh(); await frames()
		app.v2.flyout.advance(10.0)
		var phases := []
		app.v2.ctrl.phase_changed.connect(func(_o, n): phases.append(String(n)))
		install(g, "BASIC_EXTRACTOR")
		breach(g)
		app.refresh(); await frames()
		app.v2.flyout.advance(10.0)
		check(g.enc.breached and g.phase == "PLAYER", "app (%d layer%s): BREACHED, still the Rustler's turn" % [layers, "" if layers == 1 else "s"])
		check(String(app.v2.end_key.lines[0]).contains("Extractors pay"), "app: END TURN's hover says the Extractors pay, then the encounter ends")
		var c0 := g.cred
		app.v2.end_turn()   # the screen's own END TURN, as a click
		await frames(6)
		check(not phases.has("RESPONSE"), "app: no Corporation Response after the BREACH (%s)" % [phases])
		check(g.phase == ("REWARD" if layers == 1 else "DEEPER") and g.cred - c0 >= 3, "app: the encounter ends with the payout banked (%s, +%d CRED)" % [g.phase, g.cred - c0])
		var text := " | ".join(app.overlay.find_children("*", "Label", true, false).map(func(l): return String(l.text)))
		check(text.contains("BREACH turn: your Extractors paid 3 CRED."), "app: the %s screen states the BREACH turn's payout (%s)" % [g.phase, text.substr(0, 240)])
		app.queue_free()
		await frames()
	if saved != "":
		var f := FileAccess.open(path, FileAccess.WRITE); f.store_string(saved)
