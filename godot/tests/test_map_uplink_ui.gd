extends SceneTree
## MAP-003f / UPLINK-SPEC-001 screens: the V2 map board and the Uplink room draw the Game's state and
## act through one Game call each. Expectations from UPLINK-SPEC-001 (sold slots visible and
## unavailable; full CAP rack asks for a replacement; cancel changes nothing; exit to map) and the map
## (only the Nodes you can enter now are open).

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
	await map_board()
	await uplink_room()
	print("MAP + UPLINK UI: %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))

func map_board() -> void:
	var g := Game.new(5)
	g.new_run("GENERALIST")
	g.use_generated_map(2)
	var m := NodeMapScreen.new()
	root.add_child(m)
	await frames()
	m.attach(g)
	check(m.pins.size() == 16, "one column of pins per map row (16)")
	var total := 0
	for r in m.pins.size(): total += m.pins[r].size()
	var nodes := 0
	for row in g.map_rows: nodes += row.size()
	check(total == nodes, "one pin per Node (%d)" % nodes)
	var open := []
	for r in m.pins.size():
		for p in m.pins[r]:
			if p.open: open.append([r, p.index])
	# OPEN-003: every starting point on row 1 is open, nothing else.
	check(open == range(g.map_rows[0].size()).map(func(i): return [0, i]), "a new run: only the starting points are open (%s)" % [open])
	var chosen := []
	m.node_chosen.connect(func(i): chosen.append(i))
	var ev := InputEventMouseButton.new(); ev.button_index = MOUSE_BUTTON_LEFT; ev.pressed = true
	m.pins[1][0]._gui_input(ev)
	check(chosen.is_empty(), "a locked Node can't be chosen")
	m.pins[0][0]._gui_input(ev)
	check(chosen == [0], "an open Node is chosen by click")
	m.pins[0][0].grab_focus()
	m.inspector.advance(0.5)
	await frames()
	var words := m.inspector.find_children("*", "Label", true, false).map(func(l): return String(l.text))
	# MAP-UI-003: before it is visited the Opening Node shows its type only, not its name or ICE.
	check(words.has("ICE") and not words.any(func(w): return w in ["COOKIE BANNER", "WELCOME MAT", "PORCH LIGHT", "GARDEN GATE"]) and not words.any(func(w): return w.begins_with("ICE: ")), "hover/focus shows a starting point as an ICE Node only (%s)" % [words])
	# MAP-UI-004: a new run shows row 1 and the BOSS only; the SENTRY and the EASTER EGG wait for a reveal.
	var shown := []
	for r in m.pins.size():
		for p in m.pins[r]:
			if p.visible: shown.append(r)
	var want: Array = []
	for i in g.map_rows[0].size(): want.append(0)   # OPEN-003: all of row 1's starting points
	want.append(15)
	check(shown == want, "a new run draws row 1 and the BOSS only (%s)" % [shown])
	check(m.board.links.size() == 0, "no links to hidden Nodes (%d)" % m.board.links.size())
	# After the Opening Node: row 2 is drawn; its hover gives the type, not the Node's name or ICE.
	g.row = 0; g.available = g.map_rows[0][0].next.duplicate(); m.refresh()
	check(m.pins[1].all(func(p): return p.visible) and m.pins[2].all(func(p): return not p.visible), "the next row is drawn, the one after is not")
	var hidden_ice := false
	for p in m.pins[1]:
		var n: Dictionary = p.node
		if n.kind == "ICE":
			hidden_ice = hidden_ice or p.title == "ICE" and not " ".join(p.lines).contains("ICE: ")
	check(hidden_ice, "an unvisited ICE Node shows its type, not its name or ICE")
	m.queue_free()

func uplink_room() -> void:
	var g := Game.new(21)
	g.new_run("GENERALIST")
	g.use_generated_map(0)
	for ri in g.map_rows.size():
		for i in g.map_rows[ri].size():
			if g.phase == "MAP" and g.map_rows[ri][i].kind == "UPLINK":
				g.row = ri - 1; g.available = [i]; g.enter_node(i)
	check(g.phase == "UPLINK", "in the Uplink")
	g.cred = 200
	var room := UplinkRoom.new()
	root.add_child(room)
	await frames()
	room.attach(g)
	check(room.card_views.filter(func(c): return c.visible).size() == 8, "8 cards on the wall")
	check(room.cap_slots.size() == 3 and room.ghost_slots.size() == 3, "3 CAP sockets and 3 Ghostware medallions")
	var price := int(g.uplink.cards[0].price)
	room._buy_card(0)
	check(g.cred == 200 - price and g.uplink.cards[0].sold, "a click on a card buys it (one Game call)")
	check(room.card_tags[0].text == "SOLD" and room.card_views[0].visible, "the sold card stays on the wall, marked SOLD")
	check(room.cred_label.text == "CRED %d" % g.cred, "the ledger shows the new CRED")
	var before := g.cred
	room._buy_card(0)
	check(g.cred == before, "a sold card can't be bought again")
	# Full CAP rack: the replacement dialog; cancel changes nothing.
	for k in 3:
		g.caps.append({"uid": g.next_uid, "id": "FLUSH"}); g.next_uid += 1
	var caps_before := g.caps.duplicate(true)
	room._buy_cap(0)
	await frames()
	check(room.dialog != null and is_instance_valid(room.dialog), "a full CAP rack opens the replacement dialog")
	room._close_dialog()
	check(g.caps == caps_before and g.cred == before and not g.uplink.caps[0].sold, "cancel changes nothing")
	# Clinic.
	g.cortex = 2
	room._open_clinic()
	await frames()
	check(room.dialog != null, "the Clinic opens from the grille")
	room._close_dialog()
	var left := []
	room.leave_requested.connect(func(): left.append(true))
	room.find_child("Leave", true, false).pressed.emit()
	check(left == [true], "LEAVE asks to go back to the map")
	room.queue_free()
