extends SceneTree
## PT23-FB-002 (designer 2026-12-02): the shared inspector opens on a right-click, not on hover, and a panel
## opened by the pointer never outlives the pointer leaving its source (the Playtest 23 stuck panel: an
## installed program clicked, so focused, kept its panel open onto SAFEHOUSE / SLICE COMPLETE).
## Real pointer input through the viewport, so the hovered control is the one Godot reports.

var passed := 0
var failed := 0

func check(ok: bool, what: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("FAIL: " + what)

func _initialize() -> void:
	call_deferred("run")

func frames(n := 2) -> void:
	for i in n: await process_frame

## A source wired like the game's (Explained / CardView): hover or focus asks, leaving closes unless focused.
func source(k: KeyInspector, pos: Vector2, title: String) -> Button:
	var c := Button.new(); c.position = pos; c.size = Vector2(80, 80); c.focus_mode = Control.FOCUS_ALL
	var ask := func(): k.show_object(c, null, title, "PROGRAM · ICEPICK", "1 BW", ["STR 2."])
	c.mouse_entered.connect(ask)
	c.focus_entered.connect(ask)
	c.mouse_exited.connect(func(): if not c.has_focus(): k.close(c))
	c.focus_exited.connect(func(): k.close(c))
	root.add_child(c)
	return c

func move_to(p: Vector2) -> void:
	var m := InputEventMouseMotion.new(); m.position = p; m.global_position = p
	root.push_input(m, true)
	await frames()

func click(p: Vector2, button: MouseButton) -> void:
	for down in [true, false]:
		var b := InputEventMouseButton.new(); b.position = p; b.global_position = p
		b.button_index = button; b.pressed = down
		b.button_mask = (MOUSE_BUTTON_MASK_LEFT if button == MOUSE_BUTTON_LEFT else MOUSE_BUTTON_MASK_RIGHT) if down else 0
		root.push_input(b, true)
		await frames(1)
	await frames()

func settle(k: KeyInspector) -> void:
	for i in 10: k.advance(0.05)

func run() -> void:
	root.size = Vector2i(1920, 1080)
	await frames()
	var k := KeyInspector.new(); root.add_child(k)
	k.reduced_motion = true
	var a := source(k, Vector2(400, 600), "VOID ICEPICK")
	var b := source(k, Vector2(1200, 600), "TUMBLER ICEPICK")
	var away := Vector2(1700, 150)

	# Hover alone opens nothing.
	await move_to(a.get_global_rect().get_center())
	settle(k)
	check(not k.visible, "hovering a card does not open the panel")

	# Right-click opens it; a second right-click closes it.
	await click(a.get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	check(k.visible and is_same(k.subject, a), "right-click opens the panel for the hovered card")
	await click(a.get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	check(not k.visible, "a second right-click closes it")

	# Leaving the card closes it.
	await click(a.get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	await move_to(away)
	settle(k)
	check(not k.visible, "moving off the card closes the panel")

	# The Playtest 23 case: left-click the program (it takes focus), right-click, then leave. Still closes.
	await move_to(a.get_global_rect().get_center())
	await click(a.get_global_rect().get_center(), MOUSE_BUTTON_LEFT)
	check(a.has_focus(), "the left-click focused the program (setup)")
	settle(k)
	check(not k.visible, "a left-click's focus does not open the panel")
	await click(a.get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	check(k.visible, "right-click opens it on the focused program")
	await move_to(away)
	settle(k)
	check(a.has_focus() and not k.visible, "leaving a focused program closes its panel (no stuck panel)")

	# A screen opened on top (no mouse_exited arrives) closes it too.
	await move_to(b.get_global_rect().get_center())
	await click(b.get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	check(k.visible and is_same(k.subject, b), "right-click opens the second card")
	var cover := ColorRect.new(); cover.size = Vector2(1920, 1080); cover.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(cover)
	await move_to(b.get_global_rect().get_center() + Vector2(1, 1))
	settle(k)
	check(not k.visible, "a screen opened over the card closes its panel")
	cover.queue_free()
	await frames()

	# Right-click on empty space opens nothing.
	await move_to(away)
	await click(away, MOUSE_BUTTON_RIGHT)
	check(not k.visible, "right-click away from any card opens nothing")

	# A blocked right-click (cancelling an aim) leaves the panel alone.
	k.right_click_blocked = func() -> bool: return true
	await move_to(a.get_global_rect().get_center())
	await click(a.get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	check(not k.visible, "a right-click that cancels an aim does not open the panel")
	k.right_click_blocked = Callable()

	# Left-click elsewhere closes it.
	await click(a.get_global_rect().get_center(), MOUSE_BUTTON_RIGHT)
	check(k.visible, "right-click opens it again")
	k._pointer_inside = false
	var lc := InputEventMouseButton.new(); lc.button_index = MOUSE_BUTTON_LEFT; lc.pressed = true
	lc.position = away; lc.global_position = away
	root.push_input(lc, true)
	await frames()
	check(not k.visible, "a left-click elsewhere closes it")

	# Keyboard focus still opens it at once.
	a.release_focus()
	await frames()
	var key := InputEventKey.new(); key.keycode = KEY_TAB; key.pressed = true
	root.push_input(key, true)
	await move_to(away)
	b.grab_focus()
	await frames()
	check(k.visible and is_same(k.subject, b), "keyboard focus still opens the panel")

	print("PT23 FEEDBACK: %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))
