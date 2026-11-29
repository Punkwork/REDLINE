extends SceneTree
## ARCH-V2-007d (C05): the V2 encounter inside the real app (Main.tscn / main.gd). A run goes from
## Rustler select through the map into an ICE Node on the V2 screen, plays turns there, breaches,
## takes the reward and returns to the map; Build 12's encounter stays hidden. No rules change.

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
	var app = load("res://scenes/Main.tscn").instantiate()
	root.add_child(app)
	await frames(4)
	check(app.v2 != null and app.use_v2, "the app uses the V2 encounter screen")
	check(not app.v2.visible, "not shown before a run starts")
	# RUSTLER-SELECT-001: the Generalist's portrait is the select button; its text shows on hover or focus.
	var portraits: Array = app.overlay.find_children("Portrait", "TextureRect", true, false)
	# RIOT-SELECT-001 / ECHO-SELECT-001 (designer 2026-11-29): Generalist, ECHO and RIOT portraits, in that order.
	check(portraits.size() == 3 and portraits.all(func(p): return (p as TextureRect).texture != null), "Generalist, ECHO and RIOT portraits on the select screen")
	if portraits.size() == 3:
		for want in [[1, "RUSTLER_ECHO.png", "ECHO", "LOW PROFILE"], [2, "RUSTLER_RIOT.png", "RIOT", "REDLINER"]]:
			var p: TextureRect = portraits[want[0]]
			var rtexts: Array = p.get_parent().get_node("RustlerInfo").find_children("*", "Label", true, false).map(func(l): return String(l.text))
			check(String(p.texture.resource_path).ends_with(want[1]) and rtexts.any(func(t): return t.contains(want[2])) and rtexts.any(func(t): return t.contains(want[3])), "%s's portrait; its hover text names %s and %s" % [want[2], want[2], want[3]])
	if portraits.size() >= 1:
		var pb = portraits[0].get_parent()
		var info: Control = pb.get_node("RustlerInfo")
		check(pb is Button and portraits[0].mouse_filter == Control.MOUSE_FILTER_IGNORE, "the portrait is the Rustler button")
		check(not info.visible, "name, quote and ORIGIN hidden until hover")
		pb.mouse_entered.emit()
		check(info.visible, "hover shows the Rustler's text")
		var texts: Array = info.find_children("*", "Label", true, false).map(func(l): return String(l.text))
		check("THE GENERALIST" in texts or texts.any(func(t): return t.contains("GENERALIST")), "hover text names the Rustler")
		check(texts.any(func(t): return t.contains("READY RIG")), "hover text shows the ORIGIN")
		pb.mouse_exited.emit()
		check(not info.visible, "text hides when the pointer leaves")
		pb.grab_focus()
		check(info.visible, "keyboard focus shows the text too")
		pb.release_focus()
	app._start_as("GENERALIST")
	await frames()
	var g: Game = app.g
	check(g.phase == "MAP" or g.phase == "SELECT" or not g.enc.is_empty(), "run started (%s)" % g.phase)
	if g.enc.is_empty():
		g.enter_node(g.available[0]); app.refresh(); await frames()
	if g.phase == "READY_RIG" and g.enc.is_empty():
		# READY RIG comes before the encounter exists: the app's overlay asks it (as Build 12).
		check(app.overlay.get_child_count() > 0, "READY RIG asked by the app before the encounter")
		g.skip_ready_rig(); app.refresh(); await frames()
	check(app.v2.visible and not app.friendly.visible, "ICE Node opens on the V2 screen, Build 12's hidden")
	check(app.v2.game == g, "the V2 screen shows the app's Game")
	app.v2.instant = true
	if g.phase == "READY_RIG":
		check(app.v2.choice.visible and app.overlay.get_child_count() == 0, "READY RIG on the V2 screen's choice, not the app overlay")
		app.v2.ctrl.request_skip_ready_rig(); await frames()
	check(g.phase == "PLAYER", "Rustler's turn on the V2 screen")
	# Play a few turns through the V2 screen (responses resolve instantly here).
	for t in 3:
		if g.phase != "PLAYER": break
		await app.v2.end_turn()
		await frames()
		while g.phase == "CHOICE":
			var spec: Dictionary = app.v2._choice_spec()
			if spec.has("cards") and not spec.cards.is_empty(): app.v2.ctrl.request_choice(int(spec.cards[0].uid))
			elif g.pending.get("kind", "") == "scan": app.v2.ctrl.request_finish_scan()
			else: break
			await frames()
	check(g.phase in ["PLAYER", "CHOICE", "DEAD"], "turns played through the V2 screen (%s)" % g.phase)
	# BREACH through the rules: break every DEADLOCK, end the turn: the app takes over (reward/deeper).
	if g.phase == "PLAYER":
		for i in g.enc.ice.size():
			var d := g.ice_definition(g.enc.ice[i])
			for s in d.subs.size():
				if g._has_deadlock(d.subs[s]): g.enc.ice[i].broken[s] = true
		g.enc.breached = true
		app.v2.refresh()
		await app.v2.end_turn()
		await frames(4)
		check(g.phase in ["REWARD", "DEEPER"], "after the BREACH the run moves on (%s)" % g.phase)
		check(app.overlay.get_child_count() > 0, "the app shows its %s overlay" % g.phase)
		if g.phase == "DEEPER": g.leave_node(); app.refresh(); await frames()
		if g.phase == "REWARD":
			g.choose_reward(""); app.refresh(); await frames()
		check(not app.v2.visible and g.phase in ["MAP", "SAFEHOUSE", "SLICE_DONE"], "back on the map: V2 screen hidden (%s)" % g.phase)
		# The next ICE Node opens on the V2 screen again, on the new encounter.
		if g.phase == "MAP":
			var nxt := -1
			for idx in g.available:
				if String(g.map_rows[g.row + 1][idx].get("kind", "")) == "ICE": nxt = idx; break
			if nxt >= 0:
				g.enter_node(nxt); app.refresh(); await frames()
				if not g.enc.is_empty():
					check(app.v2.visible and app.v2.ctrl.is_current(), "next ICE Node on the V2 screen, bound to the new encounter")
	# Leaving the run: the app's relocation overlay, V2 hidden.
	g.abandon(); app.refresh(); await frames()
	check(not app.v2.visible and app.overlay.get_child_count() > 0, "run over: the app's overlay, V2 screen hidden")
	# Settings flow both ways.
	app.set_reduced_motion(true)
	check(app.v2.reduced_motion, "reduced motion reaches the V2 screen")
	app.set_reduced_motion(false)
	await test_end_run()
	await test_build12_probe_modes()
	print("ARCH-V2 APP: %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))


## ARCH-V2-008b: END RUN under END TURN on the V2 screen; the app confirms before the run ends.
func test_end_run() -> void:
	var app = load("res://scenes/Main.tscn").instantiate()
	root.add_child(app)
	await frames(4)
	app._start_as("GENERALIST")
	await frames()
	var g: Game = app.g
	if g.enc.is_empty():
		g.enter_node(g.available[0]); app.refresh(); await frames()
	if g.phase == "READY_RIG" and g.enc.is_empty():
		g.skip_ready_rig(); app.refresh(); await frames()
	if g.phase == "READY_RIG":
		app.v2.ctrl.request_skip_ready_rig(); await frames()
	var key: Control = app.v2.end_run_key
	check(key != null and key.visible and key.is_visible_in_tree(), "END RUN key on the V2 screen")
	check(key.position.y > app.v2.end_key.position.y + app.v2.end_key.size.y and absf(key.position.x + key.size.x / 2.0 - (app.v2.end_key.position.x + app.v2.end_key.size.x / 2.0)) < 2.0, "END RUN sits centred below END TURN")
	check(key.enabled, "END RUN available on the Rustler's turn")
	key.pressed.emit(); await frames()
	check(app.confirming_end and g.phase == "PLAYER", "END RUN asks first; the run goes on meanwhile")
	var buttons: Array = app.overlay.find_children("*", "Button", true, false)
	var keep = buttons.filter(func(b): return b.text == "KEEP PLAYING")
	check(keep.size() == 1, "confirmation offers KEEP PLAYING")
	if keep.size() == 1:
		keep[0].pressed.emit(); await frames()
	check(not app.confirming_end and g.phase == "PLAYER", "KEEP PLAYING returns to the encounter")
	key.pressed.emit(); await frames()
	var yes = app.overlay.find_children("*", "Button", true, false).filter(func(b): return b.text == "YES, END THE RUN")
	check(yes.size() == 1, "confirmation offers YES, END THE RUN")
	if yes.size() == 1:
		yes[0].pressed.emit(); await frames()
	check(g.phase == "DEAD", "the run ends (RUN-001)")
	app.queue_free(); await frames()

func _overlay_button(app, text: String) -> Button:
	for b in app.overlay.find_children("", "Button", true, false):
		if (b as Button).text == text: return b
	return null

func test_build12_probe_modes() -> void:
	## CSA-04b (PROBE-004a) on Build 12's encounter (main.gd, legacy_encounter): select PROBE, click a
	## VOID with hidden subroutines, and the app asks which mode; Cancel changes nothing.
	var app = load("res://scenes/Main.tscn").instantiate()
	root.add_child(app)
	await frames(4)
	app.use_v2 = false
	app._start_as("GENERALIST")
	await frames()
	var g: Game = app.g
	g.new_run(); g.enter_node(0)
	if g.phase == "READY_RIG": g.choose_ready_rig(g.draw_pile.filter(func(c): return c.id == "TUMBLER_ICEPICK")[0].uid)
	g.new_run(); g.row = 1; g.available = [1]; g.enter_node(1)   # DOORBELL CAM, a VOID, face-down
	if g.phase == "READY_RIG": g.choose_ready_rig(g.draw_pile.filter(func(c): return c.id == "VOID_ICEPICK")[0].uid)
	var c: Dictionary = g._new_inst("PROBE"); g.hand.append(c)
	app.refresh(); await frames()
	var hidden0 := g.hidden_subs(0)
	var labels: Array = CardDB.def("PROBE").modes.map(func(m): return String(m.label))
	app._on_card(int(c.uid)); app._on_ice_clicked(0); await frames()
	check(not app.mode_prompt.is_empty() and g.hand.has(c), "Build 12: PROBE on a hidden VOID asks which mode before playing")
	check(_overlay_button(app, labels[0]) != null and _overlay_button(app, labels[1]) != null and _overlay_button(app, "Cancel") != null,
		"Build 12: the prompt offers both modes (labels from cards.json) and Cancel")
	var cancel := _overlay_button(app, "Cancel")
	if cancel: cancel.pressed.emit()
	await frames()
	check(app.mode_prompt.is_empty() and g.hand.has(c) and g.hidden_subs(0) == hidden0, "Build 12: Cancel changes nothing")
	app._on_card(int(c.uid)); app._on_ice_clicked(0); await frames()
	var reveal := _overlay_button(app, labels[1])
	if reveal: reveal.pressed.emit()
	await frames()
	check(not g.hand.has(c) and g.hidden_subs(0) == 0, "Build 12: the reveal button reveals every hidden subroutine")
	app.queue_free(); await frames()
