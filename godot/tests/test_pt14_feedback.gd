extends SceneTree
## PT14-FB-001 (designer, Playtest 14 feedback, 2026-11-29): headless checks for the three interface fixes.
##   (1) the card-reward hover view draws above the reward dialog, and no tooltip opens over it;
##   (2) the Rustler select screen fits the window, also with the ad that knows you;
##   (3) the LETHAL lens sits on the right side of the ICE window, just below the name frame, clear of the
##       face side of the portrait, the plates and every key.

const Fx := preload("res://tests/halcyon_reveal_fixture.gd")
var passed := 0
var failed := 0

func check(ok: bool, what: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("FAIL: " + what)

func _initialize() -> void:
	call_deferred("run")

func frames(n := 4) -> void:
	for i in n: await process_frame

func run() -> void:
	root.size = Vector2i(1600, 1000)
	print("- (2) Rustler select fits, with and without the ad")
	await test_select()
	print("- (1) card reward hover above the dialog")
	await test_reward()
	print("- (3) LETHAL lens placement")
	await test_lens()
	print("PT14 FEEDBACK: %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))

func _dialog_rect(app) -> Rect2:
	var r := Rect2()
	for c in app.overlay.get_children():
		if c is PanelContainer: r = (c as Control).get_global_rect()
	return r

func test_select() -> void:
	for with_ad in [false, true]:
		if with_ad:
			LocalRecord.write(PlayProfile.PATH, {"plays": {"PROBE": 9, "BATTERING_RAM": 4}, "runs": 3, "breaks": {"CAPTCHA": 5}, "strikes": {"TRACE": 2}, "hover": 6})
		else:
			LocalRecord.erase(PlayProfile.PATH)
		var app = load("res://scenes/Main.tscn").instantiate()
		root.add_child(app)
		await frames(6)
		var tag := " (with ad)" if with_ad else ""
		var r := _dialog_rect(app)
		check(r.size.y > 0 and r.end.y <= 1000.0, "select dialog inside the window%s: %s" % [tag, r])
		var info: Control = app.overlay.find_child("RustlerInfo", true, false)
		check(info != null, "Rustler info panel present" + tag)
		if info:
			info.visible = true
			await frames(2)
			var ir := info.get_global_rect()
			check(ir.end.y <= 1000.0, "Rustler hover text inside the window%s: %s" % [tag, ir])
			var col: Control = info.get_child(0).get_child(0)
			check(col.get_global_rect().end.y <= ir.end.y + 0.5, "Rustler text fits its panel" + tag)
		var words := " ".join(app.overlay.find_children("*", "Label", true, false).map(func(l): return String(l.text)))
		if with_ad: check(words.contains("We noticed you favour"), "the ad shows when there is play history")
		app.queue_free()
		await frames(2)
	LocalRecord.erase(PlayProfile.PATH)

func test_reward() -> void:
	var app = load("res://scenes/Main.tscn").instantiate()
	root.add_child(app)
	await frames(4)
	app._start_as("GENERALIST")
	await frames()
	var g: Game = app.g
	g.reward_options = ["BATTERING_RAM", "DEFRAG", "HARDENED_SHELL"]
	g.phase = "REWARD"
	app.refresh()
	await frames(4)
	# CARD-TEMPLATE-001 (designer 2026-11-30): reward cards use the encounter's CardView; hover opens the shared
	# inspector (it replaced PT14-FB-001's own hover view), above the dialog and beside the card, never over it.
	var cards: Array = app.overlay.find_children("RewardCard_*", "CardView", true, false)
	check(cards.size() == 3, "three reward cards, all CardView (%d)" % cards.size())
	check(app.overlay.find_children("*", "FriendlyCard", true, false).is_empty(), "no prototype card on the reward screen")
	for c in cards:
		check(String((c as Control).tooltip_text) == "", "no tooltip over a reward card")
	if cards.size() > 1:
		var c: CardView = cards[1]
		c.grab_focus()   # focus opens the inspector at once (UI-INSPECTOR-001)
		app.card_inspector.advance(0.5)
		await frames(3)
		var hover: Control = app.card_inspector
		check(hover.visible, "the hover inspector opens")
		check(hover.z_index > app.overlay.z_index, "the inspector draws above the app dialogs (z %d > %d)" % [hover.z_index, app.overlay.z_index])
		var hr := hover.get_global_rect()
		check(hr.position.x >= 0 and hr.position.y >= 0 and hr.end.x <= 1600 and hr.end.y <= 1000, "the inspector is fully on screen: %s" % hr)
		check(not hr.intersects(c.get_global_rect()), "the inspector doesn't cover the hovered card")
		var words := hover.find_children("*", "Label", true, false).map(func(l): return String(l.text))
		check(words.has(String(c.model.name)), "the inspector names the card (%s)" % String(c.model.name))
		c.release_focus()
		app.card_inspector.clear()
	# PT17-FB-001 (designer 2026-11-30): with the longest CAP text (JACK OUT) the reward dialog stays inside the window.
	g.reward_cap = "JACK_OUT"
	app.refresh()
	await frames(4)
	var box: Control = null
	for ch in app.overlay.get_children():
		if ch is PanelContainer: box = ch
	var br: Rect2 = box.get_global_rect() if box else Rect2()
	check(box != null and br.position.x >= 0 and br.end.x <= 1600, "the reward dialog with JACK OUT stays on screen: %s" % br)
	g.reward_cap = ""
	# CARD-TITLE-001: in the shared inspector, a long one-word title (COUNTERINTELLIGENCE) stays on one line.
	g.reward_options = ["COUNTERINTELLIGENCE", "DEFRAG", "HARDENED_SHELL"]
	app.refresh()
	await frames(4)
	var long_card: CardView = app.overlay.find_child("RewardCard_COUNTERINTELLIGENCE", true, false)
	if long_card:
		long_card.grab_focus(); app.card_inspector.advance(0.5)
		await frames(3)
		var title: Label = null
		for l in app.card_inspector.find_children("*", "Label", true, false):
			if String(l.text).to_upper() == "COUNTERINTELLIGENCE": title = l
		check(title != null and title.get_line_count() == 1, "the inspector shows COUNTERINTELLIGENCE on one line (%d lines)" % (title.get_line_count() if title else -1))
		long_card.release_focus(); app.card_inspector.clear()
	g.reward_options = ["BATTERING_RAM", "DEFRAG", "HARDENED_SHELL"]
	app.refresh()
	await frames(4)
	cards = app.overlay.find_children("RewardCard_*", "CardView", true, false)
	# PT17-FB-002 (designer 2026-11-30): a fully open inspector closes when its card leaves the screen, even when
	# nothing calls clear() (the reward screen moving on); it used to stay over the next screen.
	var held: CardView = app.overlay.find_children("RewardCard_*", "CardView", true, false)[0]
	app.card_inspector.show_card(held); app.card_inspector.advance(1.0); app.card_inspector.advance(1.0)   # as a mouse hover does
	await frames(3)   # fully open: the inspector stops processing
	check(app.card_inspector.visible and app.card_inspector.state == "open", "the inspector is fully open on a reward card")
	held.get_parent().remove_child(held); held.queue_free()
	await frames(2)
	check(not app.card_inspector.visible, "it closes when the card leaves the screen")
	app.refresh()
	await frames(4)
	cards = app.overlay.find_children("RewardCard_*", "CardView", true, false)
	# Choosing works through the CardView's press: DEFRAG joins the run deck. (The staged reward needs a Node behind it.)
	g.node = g.map_rows[0][0]; g.row = 0
	var deck0 := g.run_deck.size()
	(cards[1] as CardView).pressed.emit(-1)
	await frames(2)
	check(g.run_deck.size() == deck0 + 1 and String(g.run_deck[-1].id) == "DEFRAG" and g.phase != "REWARD", "clicking a reward card takes it")
	app.queue_free()
	await frames(2)

func test_lens() -> void:
	var cases := {"MEMORY LANE (one ICE)": Fx.sentinel(), "N2A (two ICE)": _n2a(), "three ICE": Fx.core3()}
	for name in cases:
		var g: Game = cases[name]
		var sb: IceEncounterSandbox = load("res://scenes/architecture_v2/IceEncounterSandbox.tscn").instantiate()
		sb.instant = true; sb.embedded = true; sb.flags_path = "user://test_pt14_flags.json"
		root.add_child(sb); await frames(2); sb.attach(g); sb.finish_reveal(); sb.refresh()
		for p in sb.lane.panels(): p.lethal_lens.reduced_motion = true; p.lethal_lens.set_active(true)
		await frames(6)
		for p in sb.lane.panels():
			var panel: IcePanel = p
			var L := panel.layout
			var lens := Rect2(panel.lethal_lens.position, panel.lethal_lens.size)
			var np := L.nameplate_rect(panel.compact)
			var pr := L.portrait_rect(panel.compact)
			var id := String(panel.ice_ref.id)
			check(lens.position.y >= np.end.y, "%s %s: just below the name frame (%.0f ≥ %.0f)" % [name, id, lens.position.y, np.end.y])
			check(lens.position.y - np.end.y <= 12.0, "%s %s: directly under it, not lower down" % [name, id])
			check(lens.get_center().x > pr.get_center().x, "%s %s: on the right side of the image, off the face side" % [name, id])
			check(lens.end.x <= L.size_of(panel.compact).x - L.window_rim, "%s %s: inside the window" % [name, id])
			var clear := true
			for k in panel.key_rects():
				if lens.intersects(k): clear = false
			check(clear, "%s %s: crosses no key (ADP-R1)" % [name, id])
		sb.queue_free(); await frames(2)

func _n2a() -> Game:
	var g := Game.new(711); g.new_run("GENERALIST"); g.row = 0; g.available = [0]; g.enter_node(0)
	if g.phase == "READY_RIG": g.skip_ready_rig()
	return g
