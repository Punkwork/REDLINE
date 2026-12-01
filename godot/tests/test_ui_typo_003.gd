extends SceneTree
## UI-TYPO-003 (PROPOSED, designer request 2026-12-01): effect pops. Expected values come from the
## designer's request, not from the implementation: "quick .5 to .75 second animations for effects like
## Trace, pulp, cortex, ice strength change, icebreaker change, shield bonuses"; "The text should flash
## into view, rise slowly from the source and quickly fade after that"; "rules around corp and rustler
## generated effect". Plus the standing rules: contrast ≥ 4.5:1, no input taken, reduced motion
## (no travel or scale), no hazardous flashing (≤ 3 a second), presentation never changes Game.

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
	test_rules()
	test_timeline()
	test_contrast()
	await test_screen()
	print("UI-TYPO-003: %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))

func snap(enc: Dictionary, v: Dictionary) -> Dictionary:
	var s := {"enc": enc, "trace": 0, "vitae": 30, "shield": 0, "cortex": 0, "cred": 0, "ice": [], "picks": {}}
	for k in v: s[k] = v[k]
	return s

func test_rules() -> void:
	var enc := {"ice": []}
	var ice_a := {"id": "A"}
	var before := snap(enc, {"ice": [[ice_a, 6]], "picks": {7: 2}})
	var after := snap(enc, {"trace": 4, "vitae": 27, "shield": 2, "cortex": 1, "cred": 5, "ice": [[ice_a, 4]], "picks": {7: 3, 9: 1}})
	var ch := EffectPopRules.changes(before, after)
	var words := ch.map(func(c): return EffectPopRules.words(c))
	for w in ["TRACE +4", "PULP −3", "SHIELD +2", "CORTEX +1", "+5 CRED", "ICE STR −2", "ICEPICK STR +1"]:
		check(words.has(w), "pop wording: %s (%s)" % [w, words])
	check(words.size() == 7, "one pop per change; a newly installed program doesn't pop (%s)" % [words])
	check(EffectPopRules.changes(before, before).is_empty(), "no change, no pop")
	check(EffectPopRules.changes(before, snap({"ice": []}, {"trace": 9})).is_empty(), "a new encounter is a new baseline")
	check(EffectPopRules.words({"what": "VITAE", "delta": 5}) == "VITAE +5", "healing reads VITAE +N")
	# Who caused it.
	var trace4 := {"what": "TRACE", "delta": 4}
	var firing := {"ref": ice_a, "sub": 0}
	check(EffectPopRules.side(trace4, "step_response", firing) == "corp", "a subroutine's TRACE is the Corporation's")
	check(EffectPopRules.side(trace4, "request_play", {}) == "rustler", "TRACE from a card the Rustler plays is the Rustler's")
	check(EffectPopRules.side({"what": "CRED", "delta": -9}, "request_choice", firing) == "rustler", "CRED paid to SPOOF is the Rustler's")
	check(EffectPopRules.side(trace4, "request_choice", firing) == "corp", "TRACE that lands after a SPOOF choice is the Corporation's")
	check(EffectPopRules.side(trace4, "end_turn", {}) == "corp", "END TURN TRACE gain (TRACER) is the Corporation's")
	check(EffectPopRules.side({"what": "CRED", "delta": 3}, "end_turn", {}) == "rustler", "END TURN extraction is the Rustler's")
	check(EffectPopRules.side({"what": "ICE_STR", "delta": -2}, "request_play", {}) == "rustler", "PROBE's −STR is the Rustler's")
	check(EffectPopRules.side({"what": "ICE_STR", "delta": 1}, "finish_response", {}) == "corp", "an ICE gaining STR at the response's end is the Corporation's")

func test_timeline() -> void:
	var cfg: Dictionary = VasTokens.EFFECT_POP
	var life := float(cfg.seconds)
	check(life >= 0.5 and life <= 0.75, "a pop lasts 0.5 to 0.75 s (%.2f)" % life)
	var p := EffectPop.new().setup("TRACE +4", "TRACE", "corp", false, true)
	root.add_child(p); p.set_process(false)
	p.place(Vector2(400, 400))
	check(p.mouse_filter == Control.MOUSE_FILTER_IGNORE, "a pop never takes input")
	var l0 := p.level()
	check(float(l0.scale) > 1.15 and float(l0.white) > 0.9, "it flashes into view: oversized and white-hot at first")
	p.advance(float(cfg.flash))
	var l1 := p.level()
	check(absf(float(l1.scale) - 1.0) < 0.01 and float(l1.white) < 0.01 and float(l1.alpha) > 0.99, "the flash settles within %.2f s" % float(cfg.flash))
	var r1 := float(l1.rise)
	p.advance(0.2)
	var l2 := p.level()
	check(float(l2.rise) > r1 and float(l2.alpha) > 0.99, "then it rises, fully visible")
	check(float(cfg.rise) <= 60.0, "the rise is slow: %d px over its life" % int(cfg.rise))
	var fade := float(cfg.fade)
	check(fade <= life * 0.35, "it fades quickly at the end (%.2f of %.2f s)" % [fade, life])
	p.advance(life - p.t - fade * 0.5)
	check(float(p.level().alpha) < 0.6 and float(p.level().alpha) > 0.0, "fading near the end")
	p.advance(fade)
	check(not p.visible and p.is_queued_for_deletion(), "gone after %.2f s" % life)
	# Reduced motion: no scale, rise or flash; a plain fade in place over the same time.
	var q := EffectPop.new().setup("PULP −3", "PULP", "corp", true, true)
	root.add_child(q); q.set_process(false)
	var still := true
	for k in 12:
		var l := q.level()
		if absf(float(l.scale) - 1.0) > 0.001 or float(l.rise) != 0.0 or float(l.white) != 0.0: still = false
		q.advance(life / 12.0)
	check(still, "reduced motion: no scale, travel or white flash")
	check(q.is_queued_for_deletion(), "reduced motion: same duration")
	# Halo by side, fill by effect.
	var c := EffectPop.new().setup("TRACE +4", "TRACE", "corp", false, true)
	var r := EffectPop.new().setup("TRACE +2", "TRACE", "rustler", false, true)
	check(c.halo() != r.halo() and c.ink() == r.ink(), "the halo tells Corporation from Rustler; the fill tells what changed")
	c.free(); r.free()

func _lum(c: Color) -> float:
	var f := func(x: float) -> float: return x / 12.92 if x <= 0.04045 else pow((x + 0.055) / 1.055, 2.4)
	return 0.2126 * f.call(c.r) + 0.7152 * f.call(c.g) + 0.0722 * f.call(c.b)

func test_contrast() -> void:
	var dark: Color = VasTokens.EFFECT_POP.dark
	for k in VasTokens.EFFECT_POP.ink:
		var ink: Color = VasTokens.EFFECT_POP.ink[k]
		var ratio := (_lum(ink) + 0.05) / (_lum(dark) + 0.05)
		check(ratio >= 4.5, "%s fill on its outline: %.1f:1 (≥ 4.5)" % [k, ratio])

func test_screen() -> void:
	var sb: IceEncounterSandbox = load("res://scenes/architecture_v2/IceEncounterSandbox.tscn").instantiate()
	sb.instant = true
	sb.flags_path = "user://test_ui_typo_003_flags.json"
	root.add_child(sb)
	await frames()
	var g := sb.game
	if g.phase == "READY_RIG": sb.ctrl.request_skip_ready_rig()
	sb.flyout.advance(10.0)
	var seen: Array = []   # [text, side, global centre, firing key centre or null]
	sb.pop_layer.child_entered_tree.connect(func(n: Node):
		if n is EffectPop:
			var p := n as EffectPop
			var key_at: Variant = null
			if not sb.ctrl.firing.is_empty():
				var key := sb._key_node(sb.ctrl.firing.ref, int(sb.ctrl.firing.sub))
				if key: key_at = key.get_global_rect().get_center()
			seen.append([p.text, p.side, p, key_at]))
	sb.refresh()
	check(seen.is_empty(), "no pops for a refresh with no change")
	# Rustler: PULP SHIELD (SHIELD bonus) and STIM PATCH (its TRACE).
	g.bw = 3
	var shield := g._new_inst("PULP_SHIELD"); g.hand.append(shield)
	var stim := g._new_inst("STIM_PATCH"); g.hand.append(stim)
	sb.refresh()
	var sh0 := g.shield
	check(sb.ctrl.request_play(int(shield.uid)), "PULP SHIELD plays")
	await frames(1)
	var sh_pop := seen.filter(func(x): return String(x[0]) == "SHIELD +%d" % (g.shield - sh0))
	check(sh_pop.size() == 1 and String(sh_pop[0][1]) == "rustler", "PULP SHIELD pops SHIELD +%d, Rustler's (%s)" % [g.shield - sh0, seen.map(func(x): return x[0])])
	if sh_pop.size() == 1:
		var at: Vector2 = (sb.meters.SHIELD as Control).get_global_rect().get_center()
		var centre: Vector2 = (sh_pop[0][2] as EffectPop).get_global_rect().get_center()
		check(centre.distance_to(at) < 60.0, "it rises from the SHIELD meter (%.0f px away)" % centre.distance_to(at))
	var tr0 := g.trace
	seen.clear()
	var played := sb.ctrl.request_play(int(stim.uid))
	await frames(1)
	check(played and g.trace > tr0, "STIM PATCH plays and adds TRACE (phase %s, TRACE %d → %d)" % [g.phase, tr0, g.trace])
	var tp := seen.filter(func(x): return String(x[0]) == "TRACE +%d" % (g.trace - tr0))
	check(tp.size() == 1 and String(tp[0][1]) == "rustler", "STIM PATCH's TRACE pops as the Rustler's (%s)" % [seen.map(func(x): return [x[0], x[1]])])
	if tp.size() == 1:
		var at: Vector2 = sb.trace_gauge.get_global_rect().get_center()
		var centre: Vector2 = (tp[0][2] as EffectPop).get_global_rect().get_center()
		check(centre.distance_to(at) < 60.0, "it rises from the TRACE gauge (%.0f px away)" % centre.distance_to(at))
	# Corporation: end the turn and step the response one subroutine at a time.
	g.shield = 0
	sb.refresh()   # the test changed SHIELD by hand: a new baseline, so that isn't counted
	seen.clear()
	sb.ctrl.end_turn()
	var steps := 0
	while sb.ctrl.response_pending() and steps < 20:
		sb.ctrl.step_response(); steps += 1
	var corp := seen.filter(func(x): return String(x[1]) == "corp" and x[3] != null)
	check(not corp.is_empty(), "the response's changes pop as the Corporation's, at a firing key (%s)" % [seen.map(func(x): return [x[0], x[1], x[3] != null])])
	check(seen.all(func(x): return String(x[1]) == "corp" or String(x[0]).ends_with("CRED")), "nothing in the response pops as the Rustler's except CRED (%s)" % [seen.map(func(x): return [x[0], x[1]])])
	for x in corp:
		var centre: Vector2 = (x[2] as EffectPop).home
		var key_local: Vector2 = sb.pop_layer.get_global_transform().affine_inverse() * (x[3] as Vector2)
		check(absf(centre.x - key_local.x) < 80.0 and centre.y <= key_local.y + 10.0 and centre.y > key_local.y - 160.0,
			"%s rises from the key that fired (pop %s, key %s)" % [x[0], centre.round(), key_local.round()])
	# Presentation only: refreshing (and popping) leaves Game exactly as it was.
	var state := [g.trace, g.vitae, g.shield, g.cortex, g.cred, g.phase, g.hand.size(), g.enc.turn]
	for k in 3: sb.refresh()
	check([g.trace, g.vitae, g.shield, g.cortex, g.cred, g.phase, g.hand.size(), g.enc.turn] == state, "pops never change Game")
	# No more than max_live pops at once.
	for k in 12: sb._pop("TRACE +1", "TRACE", "corp", Vector2(500, 300))
	check(sb.pop_layer.get_children().filter(func(n): return not n.is_queued_for_deletion()).size() <= int(VasTokens.EFFECT_POP.max_live), "at most %d pops at once" % int(VasTokens.EFFECT_POP.max_live))
	var flashed := sb.pop_layer.get_children().filter(func(n): return n is EffectPop and (n as EffectPop).flash).size()
	check(flashed <= int(VasTokens.EFFECT_POP.flashes_per_second), "no hazardous flashing: %d white flashes in a burst" % flashed)
	sb.queue_free()
	await frames()
