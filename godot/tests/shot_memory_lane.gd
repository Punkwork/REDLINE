extends SceneTree
## MEMORY-LANE-001 screenshot fixture (tests/memory_lane_fixture.gd entry point), to SHOT_DIR:
##   ml_01_map_before_entry   the map before row 9: the Mini-Boss shows its category only (hovered)
##   ml_02_encounter          MEMORY LANE revealed after entry, one response done: an album lamp lit, FOND MEMORIES due
##   ml_03_fond_memories      the FOND MEMORIES inspector entry (the album lamps hovered)
##   ml_04_memory_forecast    two MEMORY in hand with 5 SHIELD: the pending −4 SHIELD beside incoming PULP (hovered)
## Checks: no name before entry; the lamps follow the response count; the forecast matches Game.memory_shield_loss().

const Fixture := preload("res://tests/memory_lane_fixture.gd")
var out := ""
var shots := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, what: String) -> void:
	if not ok:
		failures += 1
		push_error("FAIL: " + what)

func frames(n := 6) -> void:
	for i in n: await process_frame
	await RenderingServer.frame_post_draw

func shot(name: String) -> void:
	await frames()
	if out != "": root.get_texture().get_image().save_png(out.path_join(name + ".png"))
	shots += 1
	print("shot ", name)

func labels(n: Node) -> String:
	return " | ".join(n.find_children("*", "Label", true, false).map(func(l): return String(l.text)))

func run() -> void:
	out = OS.get_environment("SHOT_DIR")
	root.size = Vector2i(1600, 1000)
	var g := Fixture.before_entry()
	var m := NodeMapScreen.new()
	root.add_child(m)
	await frames()
	m.attach(g)
	var pin: Control = m.pins[8][Fixture.MINIBOSS_INDEX]
	check(pin.visible and pin.open, "the Mini-Boss is on the map and open")
	pin.grab_focus()
	m.inspector.advance(0.5)
	await frames()
	var words := labels(m.inspector)
	check(words.contains("MINI-BOSS") and not words.contains("MEMORY LANE") and not words.contains("FOND"), "before entry: the category only (%s)" % words)
	await shot("ml_01_map_before_entry")
	m.queue_free()
	Fixture.enter(g)
	check(g.enc.ice.size() == 1 and g.enc.ice[0].id == "MEMORY_LANE", "entered MEMORY LANE")
	var sb: IceEncounterSandbox = load("res://scenes/architecture_v2/IceEncounterSandbox.tscn").instantiate()
	sb.instant = true
	sb.embedded = true
	root.add_child(sb)
	await frames()
	sb.attach(g)
	sb.finish_reveal()   # HALCYON-REVEAL-001: this fixture documents the encounter after its reveal
	# One completed response: one lamp lit, FOND MEMORIES due as the next one completes.
	for c in g.hand.duplicate():
		if c.id == "PULP_SHIELD" and g.can_play(c.uid).ok: g.play_card(c.uid)
	g.end_turn()
	sb.refresh(); sb.flyout.advance(10.0); sb.inspector.close()
	check(g.fond_state().lit == 1 and g.fond_state().until == 1, "after 1 response: 1 lamp lit, due next")
	await shot("ml_02_encounter")
	var panel: Node = sb.lane.panel_for(g.enc.ice[0])
	var lamps: Control = panel.find_child("Signature", true, false)
	check(lamps != null and lamps.visible, "the album lamps are on MEMORY LANE's status strip")
	if lamps:
		lamps.grab_focus()
		sb.inspector.advance(0.5)
		await frames()
		check(labels(sb.inspector).contains("FOND MEMORIES"), "the FOND MEMORIES inspector entry")
		await shot("ml_03_fond_memories")
		lamps.release_focus(); sb.inspector.close()
	# Two MEMORY in hand, 5 SHIELD: −4 SHIELD pending.
	g.hand.append(g._new_inst("MEMORY")); g.hand.append(g._new_inst("MEMORY"))
	g.shield = 5
	sb.refresh()
	var fc: Control = sb.memory_forecast
	check(fc.visible and int(fc.loss) == 4 and g.memory_shield_loss() == 4, "forecast −4 SHIELD with 2 MEMORY and 5 SHIELD")
	fc.grab_focus()
	sb.inspector.advance(0.5)
	await shot("ml_04_memory_forecast")
	# The forecast follows the hand: burn one MEMORY away and it drops to −2.
	g.hand.erase(g.hand.filter(func(c): return c.id == "MEMORY")[0])
	sb.refresh()
	check(int(fc.loss) == 2, "the forecast updates when a MEMORY leaves the hand")
	print("MEMORY LANE screenshots: %d written, %d failures" % [shots, failures])
	quit(int(failures > 0))
