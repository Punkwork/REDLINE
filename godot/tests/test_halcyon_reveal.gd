extends SceneTree
## HALCYON-REVEAL-001: headless checks for the two HALCYON encounter reveals (MEMORY LANE's HALCYON SENTINEL,
## THE HEARTH's HALCYON CORE INTELLIGENCE). Expected values come from the designer's brief (2026-11-29), not
## from the implementation: the exact words, their strict order, the target durations, the red-only palette
## before the identity, and the runtime rules (input lock, no rules change, queue resumption, cleanup).
## Drives the production EncounterReveal and IceEncounterSandbox with the real Game.

const Fx := preload("res://tests/halcyon_reveal_fixture.gd")

var passed := 0
var failed := 0

## The brief's exact player-facing words, in order, and its timing targets (seconds).
const BRIEF := {
	"HALCYON_SENTINEL": {"words": ["WARNING", "HALCYON SENTINEL\nACTIVATED", "MEMORY LANE"],
		"duration": 2.8, "reduced_max": 1.8, "flag": "miniboss",
		"phases": [["blackout", 0.20], ["warning", 0.40], ["separation_1", 0.10], ["activation", 1.15],
			["separation_2", 0.15], ["identity", 0.55], ["handoff", 0.25]]},
	"HALCYON_CORE": {"words": ["WARNING", "HALCYON CORE INTELLIGENCE\nACTIVATED", "THE HEARTH"],
		"duration": 3.7, "reduced_max": 2.2, "flag": "central",
		"phases": [["blackout", 0.35], ["warning", 0.40], ["separation_1", 0.10], ["activation", 1.40],
			["separation_2", 0.15], ["identity", 0.65], ["formation", 0.65]]},
}
const STAGE_GROUP := {"warning": 0, "activation": 1, "identity": 2, "handoff": 2, "formation": 2}
const BANNED := ["MINI-BOSS", "MINI BOSS", "MINIBOSS", "BOSS"]
const RED_HEX := {"field": "000000", "field_2": "050000", "oxblood": "240003", "band": "420006",
	"trail": "70000a", "text": "e53935", "peak": "ff3038"}

func check(ok: bool, what: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("FAIL: " + what)

func _initialize() -> void:
	call_deferred("run")

func frames(n := 3) -> void:
	for i in n: await process_frame

func sandbox(g: Game, reduced := false) -> IceEncounterSandbox:
	var sb: IceEncounterSandbox = load("res://scenes/architecture_v2/IceEncounterSandbox.tscn").instantiate()
	sb.instant = true
	sb.embedded = true
	sb.reduced_motion = reduced
	sb.flags_path = "user://test_halcyon_reveal_flags.json"
	root.add_child(sb)
	await frames()
	sb.attach(g)
	return sb

func reveal_alone(id: String, reduced: bool, sz := Vector2(1600, 1000)) -> EncounterReveal:
	var r := EncounterReveal.new()
	root.add_child(r)
	r.reduced_motion = reduced
	r.begin(id)
	r.set_process(false)
	r.set_anchors_preset(Control.PRESET_TOP_LEFT)
	r.size = sz
	return r

func snapshot(g: Game) -> Dictionary:
	return {"rng": g.rng.state, "hand": g.hand.map(func(c): return int(c.uid)), "draw": g.draw_pile.map(func(c): return int(c.uid)),
		"discard": g.discard.size(), "vitae": g.vitae, "max": g.max_vitae, "trace": g.trace, "shield": g.shield, "bw": g.bw,
		"cred": g.cred, "turn": int(g.enc.get("turn", -1)), "phase": g.phase, "reserve": int(g.enc.get("reserve", -1)),
		"ice": g.enc.ice.map(func(i): return [String(i.id), int(i.get("str_mod", 0))]), "tracers": g.tracers_by_corp.duplicate(), "log": g.log.size(),
		"rewards": str(g.get("reward_cards") if "reward_cards" in g else "")}

func run() -> void:
	root.size = Vector2i(1600, 1000)
	print("- configuration: exact words, stage order, durations, palette")
	test_config()
	print("- strict sequencing: one text group at a time, black-only separations (both modes)")
	test_sequencing()
	print("- required text fits at every supported resolution")
	test_fit()
	print("- triggers from Node metadata; no MEMORY LANE before commitment")
	await test_triggers()
	print("- input lock, duplicate triggers, queue resumption, no rules change")
	await test_runtime()
	print("- THE HEARTH formation follows the prepared encounter")
	await test_formation()
	print("- cancellation and cleanup")
	await test_cancel()
	print("- in the app: map commitment, then the reveal on the V2 screen")
	await test_app()
	print("- BOSS-AVATAR-001: the designer's boss avatars")
	await test_avatars()
	print("HALCYON REVEAL: %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))

func test_config() -> void:
	check(VasTokens.ENCOUNTER_REVEAL.size() == 2, "two configured reveals")
	for id in BRIEF:
		var b: Dictionary = BRIEF[id]
		check(VasTokens.ENCOUNTER_REVEAL.has(id), "%s configured" % id)
		var c: Dictionary = VasTokens.ENCOUNTER_REVEAL[id]
		for k in ["reveal_id", "corporation", "activation_text", "identity_text", "duration", "reduced_motion_duration", "identity_reveal_style"]:
			check(c.has(k), "%s has %s" % [id, k])
		check(String(c.reveal_id) == id and String(c.corporation) == "HALCYON", "%s id and corporation" % id)
		check(String(c.warning_text) == b.words[0], "%s WARNING wording" % id)
		check(String(c.activation_text) == b.words[1], "%s activation wording (%s)" % [id, c.activation_text])
		check(String(c.identity_text) == b.words[2], "%s identity wording" % id)
		check(String(c.node_flag) == String(b.flag), "%s is triggered by the %s Node flag" % [id, b.flag])
		var ph: Array = c.phases
		check(ph.size() == b.phases.size(), "%s has seven stages" % id)
		for i in mini(ph.size(), b.phases.size()):
			check(String(ph[i][0]) == String(b.phases[i][0]) and absf(float(ph[i][1]) - float(b.phases[i][1])) < 0.001,
				"%s stage %d is %s %.2f s" % [id, i, b.phases[i][0], b.phases[i][1]])
		check(absf(EncounterReveal.total_of(id, false) - float(b.duration)) < 0.001, "%s lasts %.1f s" % [id, b.duration])
		check(absf(float(c.duration) - EncounterReveal.total_of(id, false)) < 0.001, "%s duration token matches its stages" % id)
		var rm := EncounterReveal.total_of(id, true)
		check(rm <= float(b.reduced_max) + 0.0001, "%s reduced motion %.2f s ≤ %.1f s" % [id, rm, b.reduced_max])
		check(absf(float(c.reduced_motion_duration) - rm) < 0.001, "%s reduced duration token matches its stages" % id)
		var order: Array = (c.reduced_phases as Array).map(func(p): return String(p[0]))
		check(order == (c.phases as Array).map(func(p): return String(p[0])), "%s reduced motion keeps the same stage order" % id)
		for w in [String(c.warning_text), String(c.activation_text), String(c.identity_text)]:
			for bad in BANNED: check(not w.to_upper().contains(bad), "%s never says %s" % [id, bad])
	for k in RED_HEX:
		check((VasTokens.REVEAL_RED[k] as Color).to_html(false) == RED_HEX[k], "red palette %s is #%s" % [k, RED_HEX[k]])
	check(VasTokens.contrast(VasTokens.REVEAL_RED.text, VasTokens.REVEAL_RED.field) >= 4.5, "required red on black ≥ 4.5:1")
	check(VasTokens.contrast(VasTokens.REVEAL_RED.peak, VasTokens.REVEAL_RED.field) >= 4.5, "peak red on black ≥ 4.5:1")
	check(VasTokens.contrast(EncounterReveal.PEARL, EncounterReveal.SLATE) >= 4.5, "pearl on slate ≥ 4.5:1")
	check(EncounterReveal.PEARL.to_html(false) == "edf4f0" and EncounterReveal.SLATE.to_html(false) == "20343b" and EncounterReveal.TEAL.to_html(false) == "165b55",
		"HALCYON identity colours come from the canonical CHROME-001 look (pearl, slate, teal)")

func test_sequencing() -> void:
	for id in BRIEF:
		for reduced in [false, true]:
			var tag := "%s%s" % [id, " (reduced)" if reduced else ""]
			var r := reveal_alone(id, reduced)
			var seen := []
			var overlap := false
			var sep_text := false
			var boss := false
			var red_only := true
			var dt := 0.002
			var at := 0.0
			var prev_stage := ""
			var last_alpha := 0.0
			var boundary_ok := true
			while at < r.total() - 0.0005:
				r.hold_at(at)
				var groups := r.text_groups_at(at)
				if groups.size() > 1: overlap = true
				var st := r.stage()
				if st != prev_stage:
					# Leaving a text stage: its last sampled opacity is (near) zero, and the next stage is black-only or later.
					if prev_stage in ["warning", "activation"] and last_alpha > 0.03: boundary_ok = false
					prev_stage = st
				last_alpha = r.text_alpha_at(at)
				if st.begins_with("separation") or st == "blackout":
					if not groups.is_empty() or r.shown_text() != "" or not r.is_black_only(): sep_text = true
				if not groups.is_empty():
					var g: String = groups[0]
					if seen.is_empty() or seen.back() != g: seen.append(g)
				var shown := r.shown_text().to_upper()
				for bad in BANNED: if shown.contains(bad): boss = true
				if st in ["blackout", "warning", "separation_1", "activation", "separation_2"] and r.halcyon_level() > 0.0: red_only = false
				at += dt
			check(not overlap, "%s: never more than one text group" % tag)
			check(seen == ["warning", "activation", "identity"], "%s: WARNING, then activation, then identity, each once (%s)" % [tag, seen])
			check(not sep_text, "%s: blackout and separations are black only" % tag)
			check(boundary_ok, "%s: each text stage fades to zero before it ends" % tag)
			check(not boss, "%s: never shows a boss word" % tag)
			check(red_only, "%s: no HALCYON colour before the identity" % tag)
			for s in ["separation_1", "separation_2"]:
				var span := r.stage_span(s)
				check(span.y - span.x >= 0.099, "%s: %s is a perceptible black interval (%.2f s)" % [tag, s, span.y - span.x])
				var zero := true
				var q := span.x + 0.00001
				while q < span.y - 0.00001:
					if r.text_alpha_at(q) != 0.0 or not r.text_groups_at(q).is_empty(): zero = false
					q += 0.001
				check(zero, "%s: zero text opacity throughout %s" % [tag, s])
			# Each text stage starts from zero and ends at zero (removed before the separation).
			for s in ["warning", "activation"]:
				var span := r.stage_span(s)
				check(r.text_alpha_at(span.x + 0.00001) < 0.001, "%s: %s starts at zero opacity" % [tag, s])
				check(r.text_alpha_at(span.y - 0.00001) < 0.001, "%s: %s reaches zero opacity at its end" % [tag, s])
				check(r.text_alpha_at(span.y + 0.00001) == 0.0 and r.text_groups_at(span.y + 0.00001).is_empty(), "%s: %s is removed when it ends" % [tag, s])
			# Exact words per stage.
			var words: Array = BRIEF[id].words
			var stages := ["warning", "activation", "identity"]
			for i in 3:
				r.hold_at(r.stage_mid(stages[i]))
				check(r.shown_text() == words[i], "%s: %s shows exactly %s" % [tag, stages[i], String(words[i]).replace("\n", " / ")])
			r.hold_at(r.stage_span("identity").x + 0.001)
			check(r.halcyon_level() == 0.0, "%s: the identity appears first in peak red" % tag)
			r.hold_at(r.stage_span("identity").y - 0.001)
			check(r.halcyon_level() > 0.9, "%s: the identity settles into HALCYON colours" % tag)
			r.queue_free()

func test_fit() -> void:
	for sz in [Vector2(1024, 768), Vector2(1280, 720), Vector2(1600, 1000), Vector2(1920, 1080), Vector2(2560, 1080), Vector2(3840, 2160)]:
		for id in BRIEF:
			var r := reveal_alone(id, false, sz)
			for s in ["warning", "activation", "identity"]:
				r.hold_at(r.stage_mid(s))
				for l in r.settled_lines():
					var rect: Rect2 = l.rect
					check(rect.position.x >= 0.0 and rect.end.x <= sz.x and rect.position.y >= 0.0 and rect.end.y <= sz.y,
						"%s %s fits %dx%d (%s)" % [id, l.text, sz.x, sz.y, rect])
					check(int(l.px) * 1.0 >= 0.03 * sz.y, "%s %s stays large at %dx%d" % [id, l.text, sz.x, sz.y])
			r.queue_free()

func test_triggers() -> void:
	# Before commitment: nothing names MEMORY LANE.
	var before := Fx.ML.before_entry()
	check(EncounterReveal.reveal_for(before) == "" and EncounterReveal.identity_for(before) == "", "no reveal or identity on the map")
	var m := NodeMapScreen.new(); root.add_child(m); await frames(); m.attach(before)
	var pin: Control = m.pins[8][Fx.ML.MINIBOSS_INDEX]
	pin.grab_focus(); m.inspector.advance(0.5); await frames()
	var words := " | ".join(m.inspector.find_children("*", "Label", true, false).map(func(l): return String(l.text)))
	check(not words.contains("MEMORY LANE") and not words.contains("FOND") and not words.contains("SENTINEL"), "map hover before entry hides MEMORY LANE (%s)" % words)
	m.queue_free()
	# MEMORY LANE.
	var g := Fx.sentinel()
	check(EncounterReveal.reveal_for(g) == "HALCYON_SENTINEL", "the Mini-Boss Node picks HALCYON_SENTINEL")
	var sb := await sandbox(g)
	check(sb.is_revealing() and sb.reveal.reveal_id == "HALCYON_SENTINEL", "entering MEMORY LANE plays HALCYON_SENTINEL")
	sb.queue_free(); await frames()
	# THE HEARTH.
	var c := Fx.core()
	check(EncounterReveal.reveal_for(c) == "HALCYON_CORE", "the Central Node picks HALCYON_CORE")
	sb = await sandbox(c)
	check(sb.is_revealing() and sb.reveal.reveal_id == "HALCYON_CORE", "entering the Central Node plays HALCYON_CORE")
	sb.queue_free(); await frames()
	# Metadata, not names: a renamed Mini-Boss still reveals; an ordinary Node called MEMORY LANE does not.
	var renamed := Fx.sentinel(); renamed.node.name = "SOMETHING ELSE"
	check(EncounterReveal.reveal_for(renamed) == "HALCYON_SENTINEL", "the trigger ignores the Node's name")
	var plain := Game.new(5); plain.new_run("GENERALIST"); plain.row = 0; plain.available = [0]; plain.enter_node(0)
	if plain.phase == "READY_RIG": plain.skip_ready_rig()
	plain.node = plain.node.duplicate(true); plain.node.name = "MEMORY LANE"
	check(EncounterReveal.reveal_for(plain) == "", "an ordinary Node named MEMORY LANE has no reveal")
	sb = await sandbox(plain)
	check(not sb.is_revealing() and not sb.identity_plate.visible, "an ordinary Node plays no reveal and shows no identity plate")
	sb.queue_free(); await frames()
	# Later layers of the Central Node do not reveal again.
	var later := Fx.core(); later.layer = 1
	check(EncounterReveal.reveal_for(later) == "" and EncounterReveal.identity_for(later) == "THE HEARTH", "only the first layer reveals; the identity stays")

func test_runtime() -> void:
	for reduced in [false, true]:
		var tag := " (reduced)" if reduced else ""
		var g := Fx.sentinel()
		var before := snapshot(g)
		var sb := await sandbox(g, reduced)
		check(sb.is_revealing(), "reveal playing" + tag)
		check(sb.reveal.mouse_filter == Control.MOUSE_FILTER_STOP and sb.reveal.visible, "the overlay takes the pointer" + tag)
		var r := sb.reveal.get_global_rect()
		check(r.position == Vector2.ZERO and r.size == Vector2(root.size), "the overlay covers the whole window" + tag)
		# Input locked: END TURN (call, click, keys) does nothing.
		sb.end_turn()
		var key: Control = sb.end_key
		var click := InputEventMouseButton.new(); click.button_index = MOUSE_BUTTON_LEFT; click.pressed = true
		click.position = key.get_global_rect().get_center(); click.global_position = click.position
		root.push_input(click)
		var up := click.duplicate(); up.pressed = false; root.push_input(up)
		var voice := sb.voice_on
		var m := InputEventKey.new(); m.keycode = KEY_M; m.pressed = true; root.push_input(m)
		await frames(2)
		check(int(g.enc.turn) == before.turn and g.phase == before.phase, "END TURN is locked during the reveal" + tag)
		check(sb.voice_on == voice, "keys are locked during the reveal" + tag)
		check(not sb.end_key.enabled, "END TURN shows disabled during the reveal" + tag)
		# Flyouts wait: nothing shows above or under the reveal; RUSTLER TURN is queued.
		check(not sb.flyout.playing and sb.flyout.held and sb.flyout.queued().has("rustler_turn"), "RUSTLER TURN waits in the flyout queue" + tag)
		sb.flyout.announce("lockdown")
		check(not sb.flyout.playing, "no flyout starts during the reveal" + tag)
		# Duplicate triggers: repeated refreshes never restart it.
		sb.reveal.set_process(false)
		sb.reveal.advance(0.5)
		var t0 := sb.reveal.t
		for i in 5: sb.refresh()
		sb.attach(g)
		check(sb.reveal.playing and absf(sb.reveal.t - t0) < 0.0001, "repeated refresh and attach don't restart it" + tag)
		check(not sb.reveal.begin("HALCYON_SENTINEL"), "a second begin of the playing reveal is refused" + tag)
		check(not sb.identity_plate.visible, "no header identity while the reveal plays" + tag)
		# Run it out in small steps (as frames would).
		var stages := []
		sb.reveal.stage_changed.connect(func(s): stages.append(s))
		while sb.reveal.playing: sb.reveal.advance(1.0 / 60.0)
		await frames()
		var full := ["blackout", "warning", "separation_1", "activation", "separation_2", "identity", "handoff"]
		check(stages.size() >= 3 and full.slice(full.size() - stages.size()) == stages, "stages in order%s (%s)" % [tag, stages])
		check(not sb.reveal.visible and not sb.is_revealing(), "the overlay is removed" + tag)
		check(sb.end_key.enabled and g.phase == "PLAYER", "input restored: END TURN enabled" + tag)
		check(sb.identity_plate.visible and (sb.identity_plate.get_child(0) as Label).text == "MEMORY LANE", "MEMORY LANE lands in the header" + tag)
		check(not sb.flyout.held and sb.flyout.playing and sb.flyout.kind == "rustler_turn", "the event queue resumes with RUSTLER TURN" + tag)
		check(sb.flyout.queued().has("lockdown"), "the held LOCKDOWN still follows in the queue" + tag)
		var after := snapshot(g)
		for k in before: check(str(before[k]) == str(after[k]), "the reveal changes no rules state: %s%s" % [k, tag])
		# After the reveal the encounter plays normally and the reveal doesn't come back.
		sb.flyout.advance(10.0)
		sb.end_turn()
		check(int(g.enc.turn) == before.turn + 1 or g.phase != "PLAYER", "END TURN works after the reveal" + tag)
		check(not sb.is_revealing(), "no second reveal in the same entry" + tag)
		sb.queue_free(); await frames()
	# Handoff lands on the header plate.
	var h := Fx.sentinel()
	var sb2 := await sandbox(h)
	var span := sb2.reveal.stage_span("handoff")
	sb2.reveal.hold_at(span.y - 0.0005)
	var dest: Rect2 = sb2.reveal.header.call()
	var at := sb2.reveal.identity_rect()
	check(at.get_center().distance_to(dest.get_center()) < 4.0, "the identity travels into the header plate (%s → %s)" % [at, dest])
	sb2.queue_free(); await frames()

func test_formation() -> void:
	for maker in ["core", "core3"]:
		var g: Game = Fx.core() if maker == "core" else Fx.core3()
		var ids: Array = g.enc.ice.map(func(i): return String(i.id))
		var sb := await sandbox(g)
		sb.reveal.set_process(false)
		sb.reveal.hold_at(sb.reveal.stage_span("identity").x + 0.01)
		check(sb.reveal.formation_ids() == ids, "%s: the formation is the prepared encounter's ICE, left to right (%s)" % [maker, ids])
		var lane_ids: Array = sb.lane.panels().map(func(p): return String(p.ice_ref.id))
		check(lane_ids == ids, "%s: read from the live ICE lane" % maker)
		check(range(ids.size()).all(func(i): return sb.reveal.opening(i) == 0.0), "%s: windows closed during the identity" % maker)
		var span := sb.reveal.stage_span("formation")
		var ordered := true
		var at := span.x
		while at < span.y:
			sb.reveal.hold_at(at)
			for i in ids.size() - 1:
				if sb.reveal.opening(i) < sb.reveal.opening(i + 1): ordered = false
			at += 0.01
		check(ordered, "%s: windows open left to right" % maker)
		sb.reveal.hold_at(span.y - 0.001)
		check(range(ids.size()).all(func(i): return sb.reveal.opening(i) >= 1.0), "%s: every window open by the end" % maker)
		sb.reveal.finish()
		check((sb.identity_plate.get_child(0) as Label).text == "THE HEARTH" and sb.identity_plate.visible, "%s: THE HEARTH lands in the header" % maker)
		sb.queue_free(); await frames()
	var g3 := Fx.core3()
	check(g3.enc.ice.size() == 3, "the three-window check really has three ICE")
	# Reading the state: swap the encounter's order and the formation follows.
	var gs := Fx.core3()
	gs.enc.ice.reverse()
	var sbs := await sandbox(gs)
	sbs.reveal.hold_at(sbs.reveal.stage_span("identity").x + 0.01)
	check(sbs.reveal.formation_ids() == ["TERMS_OF_SERVICE", "CONSENT_FORM", "CAPTCHA"], "the formation follows the encounter's own order (no fixed roster)")
	sbs.queue_free(); await frames()

func test_cancel() -> void:
	# Hidden (scene change, run end): cancelled and clean.
	var g := Fx.sentinel()
	var sb := await sandbox(g)
	var cancelled := []
	sb.reveal.cancelled.connect(func(id): cancelled.append(id))
	sb.hide()
	await frames()
	check(cancelled == ["HALCYON_SENTINEL"] and not sb.is_revealing() and not sb.reveal.visible, "hiding the screen cancels the reveal")
	check(not sb.flyout.held, "the flyout queue is released on cancel")
	sb.show(); sb.refresh(); await frames()
	check(not sb.is_revealing(), "a cancelled entry doesn't replay when shown again")
	check(sb.end_key.enabled, "input is restored after cancel")
	sb.queue_free(); await frames()
	# A new run attached mid-reveal: the old reveal stops; the new Node decides for itself.
	var g1 := Fx.core()
	sb = await sandbox(g1)
	check(sb.is_revealing(), "core reveal playing")
	var g2 := Game.new(5); g2.new_run("GENERALIST"); g2.row = 0; g2.available = [0]; g2.enter_node(0)
	if g2.phase == "READY_RIG": g2.skip_ready_rig()
	sb.attach(g2)
	check(not sb.is_revealing() and not sb.reveal.visible and not sb.flyout.held, "attaching another run cancels it cleanly")
	sb.queue_free(); await frames()
	# Freed mid-reveal: no errors, nothing left behind.
	var g3 := Fx.sentinel()
	sb = await sandbox(g3)
	sb.queue_free()
	await frames()
	check(root.find_children("EncounterReveal", "", true, false).is_empty(), "no orphaned overlay after the screen closes")
	# The run ends during the reveal (DEAD): the app hides the screen, which cancels it (covered above);
	# finish() and cancel() on a stopped reveal are harmless.
	var r := EncounterReveal.new(); root.add_child(r)
	r.finish(); r.cancel()
	check(not r.playing and not r.visible, "finish/cancel on an idle reveal are no-ops")
	r.queue_free()

func test_app() -> void:
	var app = load("res://scenes/Main.tscn").instantiate()
	root.add_child(app)
	await frames(4)
	app._start_as("GENERALIST")
	await frames()
	# Stand the app's run on the map before row 9 (the MEMORY LANE fixture's run).
	var g := Fx.ML.before_entry()
	app.g = g
	app.refresh()
	await frames()
	check(app.node_map != null and app.node_map.visible, "the map is showing")
	check(not app.v2.visible and not app.v2.is_revealing(), "no reveal before commitment")
	# Commit through the map's own signal (a click on the Mini-Boss pin).
	app.node_map.node_chosen.emit(Fx.ML.MINIBOSS_INDEX)
	await frames()
	if g.phase == "READY_RIG":
		var pick := -1
		for u in g.pending.get("options", []):
			if String(g._find(g.draw_pile, u).id) == "FORTRESS_ICEPICK": pick = u
		g.choose_ready_rig(pick)
		app.refresh()
		await frames()
	check(app.v2.visible and app.v2.is_revealing() and app.v2.reveal.reveal_id == "HALCYON_SENTINEL", "entering from the map plays HALCYON_SENTINEL in the app")
	check(not app.node_map.visible, "the map is gone behind the reveal")
	for i in 3: app.refresh()
	check(app.v2.is_revealing(), "app refreshes don't restart or stop it")
	app.v2.reveal.set_process(false)
	while app.v2.reveal.playing: app.v2.reveal.advance(1.0 / 60.0)
	await frames()
	check(not app.v2.is_revealing() and app.v2.end_key.enabled, "the encounter is interactive after the reveal")
	app.queue_free()
	await frames()

## BOSS-AVATAR-001 (designer 2026-11-29): MEMORY LANE, THE HEARTH, SMART SPEAKER and THERMOSTAT have their own art.
func test_avatars() -> void:
	for id in ["MEMORY_LANE", "THE_HEARTH", "SMART_SPEAKER", "THERMOSTAT"]:
		# Bosses are always LETHAL (designer 2026-11-29): one image for cheery, wary and lethal.
		var lethal := FileAccess.get_file_as_bytes("res://assets/architecture_v2/avatars/%s_lethal.png" % id)
		for mood in ["cheery", "wary", "lethal"]:
			var path := "res://assets/architecture_v2/avatars/%s_%s.png" % [id, mood]
			check(ResourceLoader.exists(path), "%s %s avatar installed" % [id, mood])
			var tex: Texture2D = load(path) if ResourceLoader.exists(path) else null
			check(tex != null and tex.get_width() == 576 and tex.get_height() == 576, "%s %s avatar is 576 px square like the others" % [id, mood])
			check(not lethal.is_empty() and FileAccess.get_file_as_bytes(path) == lethal, "%s %s is the same image as LETHAL" % [id, mood])
	check(not IceDB.def("MEMORY_LANE").has("art"), "MEMORY LANE no longer borrows DOORBELL CAM's avatar")
	var g := Fx.sentinel()
	var sb := await sandbox(g)
	sb.finish_reveal()
	var panel: IcePanel = sb.lane.panels()[0]
	for mood in ["cheery", "wary", "lethal"]:
		panel._set_portrait("MEMORY_LANE", mood)
		check(String(panel._art_key).ends_with("avatars/MEMORY_LANE_%s.png" % mood) and panel.portrait.texture != null,
			"MEMORY LANE shows its own avatar when %s (%s)" % [mood, panel._art_key])
	sb.queue_free(); await frames()
