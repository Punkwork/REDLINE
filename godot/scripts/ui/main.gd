extends Control
## PANOPTICON vertical slice UI. Everything is built in code from the Game state; refresh() rebuilds the views.
## Visual language: ICE Design doc (icon = type, frame = role, chip colour = effect, response preview).

const BG := Color("#0b0e13")
const PANEL := Color("#141922")
const PANEL_2 := Color("#1b2230")
const TEXT := Color("#e6ebf2")
const DIM := Color("#8b95a5")
const RUSTLER_COL := {"GENERALIST": Color("#e6ebf2"), "ECHO": Color("#7fb6ff"), "RIOT": Color("#ff6a3d"), "VECTOR": Color("#9ad17a")}
const STRAIN_COL := {"ROT": Color("#9ad17a"), "SCRAMBLE": Color("#ff4d5e"), "BLIND": Color("#ffb020"), "LEECH": Color("#ffd34d"), "WORM": Color("#c7b9ff")}
const STRAIN_TIP := {"ROT": "Each ROT: −1 STR.", "SCRAMBLE": "Each SCRAMBLE: this ICE's PULP subroutines deal 1 less.",
	"BLIND": "Each BLIND: this ICE's TRACE subroutines add 1 less.", "LEECH": "Each LEECH: extract 1 CRED at the start of your turn.",
	"WORM": "WORM: on your turn, remove 2 WORM from this ICE to break 1 of its subroutines (your choice)."}
const TYPE_COL := {"PROGRAM": Color("#4fd2ff"), "SCRIPT": Color("#e6ebf2"), "PROTOCOL": Color("#7ee081"), "BLOATWARE": Color("#b08a5a")}
const RARITY_COL := {"COMMON": Color("#c9d3df"), "UNCOMMON": Color("#5aa8ff"), "RARE": Color("#ffb020"), "STARTER": Color("#6c7787"), "BLOAT": Color("#b08a5a")}
const PRIORITY := ["EV-35", "EV-15", "EV-14", "EV-02", "EV-01", "EV-03", "EV-04", "EV-18", "EV-07", "EV-13",
	"EV-08", "EV-27", "EV-28", "EV-11", "EV-12", "EV-09", "EV-10", "EV-17", "EV-05", "EV-21", "EV-26", "EV-06", "EV-37", "EV-39"]
const KONAMI := [KEY_UP, KEY_UP, KEY_DOWN, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_LEFT, KEY_RIGHT, KEY_B, KEY_A]

@export var lethal_pulp_threshold := 5
var friendly: FriendlyEncounter
## ARCH-V2-007d (C05): the Architecture V2 encounter screen is the game's encounter screen. Build 12's
## FriendlyEncounter stays for comparison when the flags file sets "legacy_encounter": true.
var v2: IceEncounterSandbox
## MAP-003f / UPLINK-SPEC-001: the V2 map board and the Black Market Uplink room (built on first use).
var node_map: NodeMapScreen
var uplink_room: UplinkRoom
var node_room: NodeRoomScreen   ## DEAD DROP / Console Lab / SIGNAL: painted room only (designer 2026-11-28)
var use_v2 := true
var _v2_refreshing := false
var legacy_widgets: Array = []
var friendly_skin: CorporationSkin = preload("res://themes/halcyon.tres")
var g: Game
var nr: NulRem
var compile_first := -1
var compile_open := false
var deck_open := false
var targeting := -1
var konami_pos := 0
var idle := 0.0
var note_revision := 0
var newsreel_index := 0
var profile := PlayProfile.new()
var personalized_ads := true
var run_id := ""
var defeat_entry := {}
var carbon_open := false
var punch_open := false
var first_run := true
var last_bloat := ""

var hud: HBoxContainer
var info: HBoxContainer
var rig: VBoxContainer
var ice_row: HBoxContainer
var preview: HBoxContainer
var preview_total: Label
var hand_row: HBoxContainer
var hand_scroll: ScrollContainer
var hand_hint: Label
var hand_revision := 0
var log_label: Label
var end_btn: Button
var piles: Label
var nr_text: Label
var nr_mode: Label
var overlay: Control
var inspect: Control
var card_inspector: KeyInspector   # CARD-TEMPLATE-001: the hover inspector for app-level cards (reward, choices, deck)
var inspected_id := ""
var inspected_uid := -1
var inspection_pinned := false
## VOICE-001: NUL/REM reads every line aloud (pre-recorded, tools/voice_nulrem.py). M toggles the voice.
var voice: AudioStreamPlayer
var voice_on := true
var reduced_motion := false
var music_volume: float = AtomicDecoPunk.settings.music.default_volume
var music_muted := false
var sfx_volume := 1.0   # AUDIO-PLAYTEST-001: Sound effects setting (SFX bus)
var sfx_muted := false
var voice_volume := 1.0   # AUDIO-PLAYTEST-001: NUL/REM voice setting (Voice bus); voice_on is its mute
var node_music: NodeMusic   # AUDIO-PLAYTEST-001: the session's one music controller (node loops, Music bus)
var observed_break_encounter: Dictionary
var observed_broken := 0
var voice_btn: Button
## PLAY-001: the Corporation Response plays one subroutine at a time over at least 5 seconds.
const RESPONSE_MIN_SECONDS := 5.0
var responding := false
## REEL-001: TUMBLER slots are slot-machine reels; they spin when the TUMBLER rotates.
const REEL_H := 33.0
var spin := {}            # ICE index → its slots' subroutines before the rotation
var tumble: Dictionary = {}
var previous_slots: Array = []
var spinning := false
var spin_built := false
var spin_deferred := false
var blocker: Control
var endrun_btn: Button
var confirming_end := false
## CSA-04b (PROBE-004a): {uid, target} while a card with more than one legal mode asks which one.
var mode_prompt: Dictionary = {}
var flash := {}        # {ref, sub} of the subroutine firing now
var fired: Array = []  # [{ref, sub}] already fired this response
var resp_total := 0
var tween: Tween

# =====================================================================
# setup
# =====================================================================

func _ready() -> void:
	theme = _make_theme()
	_load_flags()
	nr = NulRem.new()
	g = Game.new()
	g.animate = true
	_build_layout()
	_install_friendly()
	# AUDIO-PLAYTEST-001: one NodeMusic for the whole session, following the current Game; it steps aside while an
	# encounter reveal plays its own cues and silences (HALCYON-REVEAL-001). The app's placeholder stems stay off.
	AudioMix.ensure_all()
	AudioMix.set_channel(AudioMix.SFX, sfx_volume, sfx_muted)
	AudioMix.set_channel(AudioMix.VOICE, voice_volume, not voice_on)
	node_music = NodeMusic.new(); node_music.name = "NodeMusic"
	add_child(node_music)
	node_music.set_level(music_volume, music_muted)
	node_music.game_source = func(): return g
	node_music.duck_query = func(): return v2 != null and v2.visible and v2.is_revealing()
	friendly.music.stems_enabled = false
	friendly.music.set_active(false)
	_new_run()

func _make_theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 15
	var sb := StyleBoxFlat.new()
	sb.bg_color = PANEL_2
	sb.border_color = Color("#3a4558")
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	var hov := sb.duplicate()
	hov.bg_color = Color("#26314a")
	hov.border_color = Color("#4fd2ff")
	var dis := sb.duplicate()
	dis.bg_color = Color("#151a22")
	dis.border_color = Color("#262d3a")
	t.set_stylebox("normal", "Button", sb)
	t.set_stylebox("hover", "Button", hov)
	t.set_stylebox("pressed", "Button", hov)
	t.set_stylebox("disabled", "Button", dis)
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	t.set_color("font_color", "Button", TEXT)
	t.set_color("font_disabled_color", "Button", Color("#5d6675"))
	t.set_color("font_color", "Label", TEXT)
	return t

func _load_flags() -> void:
	first_run = true
	if FileAccess.file_exists("user://redline_flags.json"):
		var data = JSON.parse_string(FileAccess.get_file_as_string("user://redline_flags.json"))
		if data is Dictionary:
			first_run = not data.get("first_run_done", true)
			personalized_ads = data.get("personalized_ads", true)
			voice_on = data.get("voice_on", true)
			use_v2 = not bool(data.get("legacy_encounter", false))
			reduced_motion = data.get("reduced_motion", false)
			music_volume = clampf(float(data.get("music_volume", music_volume)), 0.0, 1.0)
			music_muted = data.get("music_muted", false)
			sfx_volume = clampf(float(data.get("sfx_volume", sfx_volume)), 0.0, 1.0)
			sfx_muted = data.get("sfx_muted", false)
			voice_volume = clampf(float(data.get("voice_volume", voice_volume)), 0.0, 1.0)

func _save_flags() -> void:
	var f := FileAccess.open("user://redline_flags.json", FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify({"first_run_done": not first_run, "personalized_ads": personalized_ads, "voice_on": voice_on, "reduced_motion": reduced_motion, "music_volume": music_volume, "music_muted": music_muted, "sfx_volume": sfx_volume, "sfx_muted": sfx_muted, "voice_volume": voice_volume, "legacy_encounter": not use_v2}))

func _build_layout() -> void:
	var bg := ColorRect.new()
	bg.color = BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var top := _panel(Vector2(0, 0), Vector2(1600, 60), Color("#10141b"))
	hud = HBoxContainer.new()
	hud.add_theme_constant_override("separation", 26)
	hud.position = Vector2(16, 12)
	top.add_child(hud)

	info = HBoxContainer.new()
	info.position = Vector2(244, 68)
	info.add_theme_constant_override("separation", 22)
	add_child(info)

	var rp := _panel(Vector2(10, 100), Vector2(220, 440), PANEL)
	rig = VBoxContainer.new()
	rig.position = Vector2(10, 8)
	rig.size = Vector2(200, 420)
	rig.add_theme_constant_override("separation", 6)
	rp.add_child(rig)

	ice_row = HBoxContainer.new()
	ice_row.position = Vector2(244, 100)
	ice_row.size = Vector2(1090, 360)
	ice_row.alignment = BoxContainer.ALIGNMENT_CENTER
	ice_row.add_theme_constant_override("separation", 14)
	add_child(ice_row)

	var pp := _panel(Vector2(244, 470), Vector2(1090, 70), PANEL)
	var pv := VBoxContainer.new()
	pv.position = Vector2(10, 4)
	pp.add_child(pv)
	var ph := HBoxContainer.new()
	ph.add_child(_lbl("CORPORATION RESPONSE", 12, DIM))
	preview_total = _lbl("", 13, TEXT)
	ph.add_theme_constant_override("separation", 16)
	ph.add_child(preview_total)
	pv.add_child(ph)
	preview = HBoxContainer.new()
	preview.add_theme_constant_override("separation", 10)
	pv.add_child(preview)

	log_label = _lbl("", 13, DIM)
	log_label.position = Vector2(244, 548)
	log_label.size = Vector2(1090, 40)
	log_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	add_child(log_label)

	# UI-003: preserve readable card sizes; larger hands scroll inside the hand
	# area instead of expanding under the action column and pile counters.
	hand_hint = _lbl("", 12, DIM)
	hand_hint.position = Vector2(244, 578)
	hand_hint.size = Vector2(1090, 20)
	add_child(hand_hint)
	hand_scroll = ScrollContainer.new()
	hand_scroll.position = Vector2(244, 600)
	hand_scroll.size = Vector2(1090, 256)
	hand_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	hand_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	hand_scroll.follow_focus = true
	add_child(hand_scroll)
	hand_row = HBoxContainer.new()
	hand_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hand_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hand_row.alignment = BoxContainer.ALIGNMENT_CENTER
	hand_row.add_theme_constant_override("separation", 8)
	hand_scroll.add_child(hand_row)

	end_btn = Button.new()
	end_btn.text = "END TURN"
	end_btn.position = Vector2(1352, 640)
	end_btn.size = Vector2(236, 76)
	end_btn.add_theme_font_size_override("font_size", 22)
	end_btn.pressed.connect(_on_end_turn)
	add_child(end_btn)
	endrun_btn = Button.new()   # RUN-001
	endrun_btn.text = "END RUN"
	endrun_btn.position = Vector2(1352, 846)
	endrun_btn.size = Vector2(236, 36)
	endrun_btn.add_theme_font_size_override("font_size", 13)
	endrun_btn.add_theme_color_override("font_color", Color("#ff6b78"))
	endrun_btn.pressed.connect(_confirm_end_run)
	add_child(endrun_btn)
	piles = _lbl("", 13, DIM)
	piles.position = Vector2(1352, 724)
	piles.size = Vector2(236, 80)
	add_child(piles)
	var deck_button := Button.new()
	deck_button.text = "DECK / COVERAGE"
	deck_button.position = Vector2(1352, 807)
	deck_button.size = Vector2(236, 32)
	deck_button.pressed.connect(func(): deck_open = true; refresh())
	add_child(deck_button)

	var np := _panel(Vector2(1346, 100), Vector2(244, 520), Color("#07120c"), Color("#2c7a4f"))
	var nv := VBoxContainer.new()
	nv.position = Vector2(12, 10)
	nv.size = Vector2(220, 500)
	nv.add_theme_constant_override("separation", 8)
	np.add_child(nv)
	var nh := HBoxContainer.new()
	nh.add_child(RIcon.make("NULREM", 34))
	var nt := VBoxContainer.new()
	var tr := HBoxContainer.new()
	var tl := _lbl("NUL/REM", 18, RIcon.COL.NULREM)
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tr.add_child(tl)
	voice_btn = Button.new()
	voice_btn.tooltip_text = "NUL/REM's voice (M)"
	voice_btn.add_theme_font_size_override("font_size", 10)
	voice_btn.pressed.connect(_toggle_voice)
	tr.add_child(voice_btn)
	nt.add_child(tr)
	nt.add_child(_lbl("personality ROM · rev 0.08", 11, Color("#3f9a68")))
	nt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nh.add_child(nt)
	nv.add_child(nh)
	voice = VoiceQueue.new()   # Playtest 13: one queued voice channel, shared with the V2 screen
	add_child(voice)
	_update_voice_btn()
	nr_text = _lbl("", 15, RIcon.COL.NULREM)
	nr_text.autowrap_mode = TextServer.AUTOWRAP_WORD
	nr_text.custom_minimum_size = Vector2(220, 0)
	nv.add_child(nr_text)
	nr_mode = _lbl("", 11, Color("#3f9a68"))
	nv.add_child(nr_mode)

	inspect = Control.new()
	inspect.position = Vector2(236, 100)
	inspect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inspect.visible = false
	inspect.z_index = 310   # above the app dialogs (ARCH-V2-008b)
	inspect.gui_input.connect(func(event):
		# PT11-BUG-1: any click on a pinned card closes it (it used to need a right-click or Esc)
		if event is InputEventMouseButton and event.pressed:
			_show_inspect("")
			inspect.accept_event())
	add_child(inspect)
	blocker = Control.new()   # swallows clicks while the reels spin
	blocker.set_anchors_preset(Control.PRESET_FULL_RECT)
	blocker.mouse_filter = Control.MOUSE_FILTER_STOP
	blocker.visible = false
	add_child(blocker)
	overlay = Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.z_index = 300   # ARCH-V2-008b: app dialogs above the V2 screen's raised layers (hand 100, log 150, inspector 200)
	add_child(overlay)
	# CARD-TEMPLATE-001: the shared hover inspector (UI-INSPECTOR-001) for the app's own cards, above its dialogs.
	card_inspector = KeyInspector.new(); card_inspector.name = "CardInspector"
	card_inspector.z_index = 320
	card_inspector.right_click_blocked = func() -> bool: return targeting >= 0   # PT23-FB-002: a right-click cancels targeting first
	add_child(card_inspector)
	_build_tag()

## PT25-FB-001 (1) (designer, Playtest 25: "a build # reference somewhere so i can easily copy and paste it"):
## the build's version and commit on every screen, small, in the bottom-left corner. A click copies the line.
var build_tag: Button

static func build_id() -> String:
	var version := str(ProjectSettings.get_setting("application/config/version", ""))
	var commit := "dev"
	# Written by the release workflow before the export (godot-validation.yml); absent in the editor.
	var info := LocalRecord.read("res://data/build_info.json")
	if String(info.get("commit", "")) != "": commit = String(info.commit)
	return "PANOPTICON %s · %s" % [version, commit]

func _build_tag() -> void:
	build_tag = Button.new(); build_tag.name = "BuildTag"
	build_tag.text = "BUILD " + build_id().trim_prefix("PANOPTICON ")
	build_tag.tooltip_text = ""
	build_tag.focus_mode = Control.FOCUS_NONE
	build_tag.add_theme_font_size_override("font_size", 11)
	# A dark plate, so the line reads (≥ 4.5:1) on any screen, the encounter's cream note included.
	for st in ["normal", "hover", "pressed"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(PANEL, 0.88 if st == "normal" else 0.97)
		sb.set_corner_radius_all(4)
		sb.content_margin_left = 6; sb.content_margin_right = 6; sb.content_margin_top = 1; sb.content_margin_bottom = 1
		build_tag.add_theme_stylebox_override(st, sb)
	build_tag.add_theme_color_override("font_color", DIM)
	build_tag.add_theme_color_override("font_hover_color", TEXT)
	build_tag.add_theme_color_override("font_pressed_color", TEXT)
	build_tag.z_index = 330   # above the dialogs (300) and the inspectors (310, 320)
	build_tag.pressed.connect(_copy_build_id)
	add_child(build_tag)
	build_tag.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 2)

func _copy_build_id() -> void:
	DisplayServer.clipboard_set(build_id())
	build_tag.text = "COPIED: " + build_id()
	get_tree().create_timer(1.6).timeout.connect(func():
		if is_instance_valid(build_tag): build_tag.text = "BUILD " + build_id().trim_prefix("PANOPTICON "))

func _new_run() -> void:
	carbon_open = false
	punch_open = false
	defeat_entry.clear()
	run_id = ""
	_show_inspect("")
	g = Game.new()
	g.animate = true
	g.phase = "SELECT"   # RUSTLER-001: choose a Rustler first
	targeting = -1
	refresh()

func _start_as(who: String) -> void:
	friendly.reset_session()
	defeat_entry.clear()
	carbon_open = false
	punch_open = false
	run_id = Crypto.new().generate_random_bytes(16).hex_encode()
	g.new_run(who)
	if use_v2: g.use_generated_map(g.rng.randi())   # MAP-003f: a validated V5 HALCYON map per run
	profile.reset(g)
	nr.rustler = CardDB.RUSTLERS[who].nulrem
	if first_run:
		g.events.append({"t": "EV-02"})
		g.events = g.events.filter(func(e): return e.t != "EV-01")
	targeting = -1
	refresh()

# =====================================================================
# input
# =====================================================================

func _process(delta: float) -> void:
	if g.phase == "DEAD" or carbon_open: return
	idle += delta
	if idle > 60.0:
		idle = 0.0
		_speak_event({"t": "EV-37"})

var inspect_phase := ""

func _input(event: InputEvent) -> void:
	# PT11-BUG-1: a click outside a pinned card closes it too, so it can never get stuck on screen.
	if inspection_pinned and event is InputEventMouseButton and event.pressed \
			and not Rect2(inspect.global_position, inspect.size).has_point(event.position):
		_show_inspect("")
	if event is InputEventMouseButton or event is InputEventKey:
		idle = 0.0
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KONAMI[konami_pos]:
			konami_pos += 1
			if konami_pos == KONAMI.size():
				konami_pos = 0
				_speak_event({"t": "EV-39"})
		else:
			konami_pos = 1 if event.keycode == KONAMI[0] else 0
		if event.keycode == KEY_M and not (v2 != null and v2.visible):
			_toggle_voice()   # in an encounter the V2 screen's speakers handle M
		if event.keycode == KEY_ESCAPE and inspect.visible:
			_show_inspect("")
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_ESCAPE and targeting >= 0:
			targeting = -1
			refresh()
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT and targeting >= 0:
		targeting = -1
		refresh()

func _on_end_turn() -> void:
	if responding:
		return
	targeting = -1
	_show_inspect("")
	if g.phase == "PLAYER": friendly.music.play_effect("end_turn")
	g.end_turn()
	refresh()
	if g.phase == "RESPONSE":
		_play_response()

func _effect_feedback(effects: Array) -> void:
	## PLAY-002: each subroutine type sounds different, so the Rustler hears what is happening.
	var kinds := effects.map(func(e): return e.k)
	var sfx := ""
	if kinds.has("PULP") or kinds.has("RETALIATE"): sfx = "hit_pulp"
	elif kinds.has("SHIELD_BREAK"): sfx = "hit_shield"
	elif kinds.has("CORTEX"): sfx = "hit_cortex"
	elif kinds.has("TRACE"): sfx = "hit_trace"
	elif kinds.has("HARDEN") or kinds.has("AMEND"): sfx = "hit_harden"
	elif kinds.has("DISCARD") or kinds.has("INSERT") or kinds.has("BW_DRAIN"): sfx = "hit_card"
	if sfx != "": friendly.music.play_effect(sfx)
	if sfx == "hit_pulp" and not reduced_motion:
		var home := friendly.position
		var tw := create_tween()
		for k in 4:
			tw.tween_property(friendly, "position", home + Vector2(randf_range(-6, 6), randf_range(-4, 4)), 0.035)
		tw.tween_property(friendly, "position", home, 0.04)

func _play_response() -> void:
	responding = true
	fired = []
	flash = {}
	resp_total = g.response_queue.size()
	var gap: float = RESPONSE_MIN_SECONDS / float(resp_total + 1)
	refresh()
	await get_tree().create_timer(gap * 0.6).timeout
	while not g.response_queue.is_empty() and g.phase == "RESPONSE":
		var st: Dictionary = g.response_queue[0]
		flash = {"ref": st.ref, "sub": st.sub}
		g.response_step()        # values change only now, as it flashes
		_effect_feedback(st.effects)   # PLAY-002: a sound (and a shake for PULP) per effect type
		refresh()
		while String(g.pending.get("kind", "")).begins_with("response_"):
			await get_tree().process_frame
		while friendly.visible and friendly.strike_overlay.visible:
			await get_tree().process_frame
		await get_tree().create_timer(gap).timeout
		fired.append(flash)
	flash = {}
	await get_tree().create_timer(gap * 0.4).timeout
	var before := {}
	var enc_ref: Dictionary = g.enc
	for i in g.enc.ice.size():
		if IceDB.is_tumbler(g.enc.ice[i].id):
			before[i] = g.active_subs(i)
	g.response_finish()
	responding = false
	fired = []
	spin = {}
	if is_same(g.enc, enc_ref) and g.phase in ["PLAYER", "CHOICE"]:
		for i in before:
			if i < g.enc.ice.size() and g.active_subs(i) != before[i]:
				spin[i] = before[i]
	if spin.is_empty() or reduced_motion:
		spin = {}
		refresh()
		return
	var longest := 0
	for i in spin:
		longest = maxi(longest, spin[i].size())
	spinning = true
	spin_built = false
	blocker.visible = true
	refresh()
	spin_built = true
	await get_tree().create_timer(_reel_time(longest - 1) + 0.35).timeout
	spinning = false
	spin = {}
	blocker.visible = false
	spin_deferred = false
	refresh()

func _is_flash(ice: Dictionary, s: int) -> bool:
	return not flash.is_empty() and is_same(flash.ref, ice) and flash.sub == s

func _was_fired(ice: Dictionary, s: int) -> bool:
	for f in fired:
		if is_same(f.ref, ice) and f.sub == s:
			return true
	return false

func _pulse(c: Control) -> void:
	if reduced_motion: return
	c.modulate = Color(1.8, 1.8, 1.8)
	var tw := c.create_tween().set_loops(3)
	tw.tween_property(c, "modulate", Color(1, 1, 1), 0.14)
	tw.tween_property(c, "modulate", Color(1.8, 1.8, 1.8), 0.14)

func _on_card(uid: int) -> void:
	if g.phase != "PLAYER":
		return
	var c := g.find_card(uid)
	var d := CardDB.def(c.id)
	if d.get("target", false):
		if not g.can_play(uid).ok:
			g.log.append(g.can_play(uid).reason)
			refresh()
			return
		targeting = uid if targeting != uid else -1
		refresh()
		return
	play_seated_card(uid)
	refresh()

func play_seated_card(uid: int, target: int = -1, mode: String = "") -> void:
	if g.play_card(uid, target, mode): friendly.music.play_effect("seat")

func _on_ice_clicked(i: int) -> void:
	if targeting < 0:
		return
	var c := g.find_card(targeting)
	if g.play_modes(String(c.id), i).size() > 1:
		mode_prompt = {"uid": targeting, "target": i}
		targeting = -1
		refresh()
		return
	play_seated_card(targeting, i)
	targeting = -1
	refresh()

func _on_break(i: int, s: int, pick_uid: int = -1) -> void:
	g.break_sub(i, s, pick_uid)
	refresh()

# =====================================================================
# refresh
# =====================================================================

func _end_turn_label() -> void:
	## PT11-UI / DEADLOCK-PAIN-001: after a BREACH, END TURN ends the encounter and nothing fires.
	end_btn.text = "END TURN"
	end_btn.tooltip_text = ""
	if g != null and not g.enc.is_empty() and g.enc.get("breached", false) and g.phase == "PLAYER":
		end_btn.tooltip_text = "BREACHED: your Extractors pay, then the encounter ends. Nothing fires."

## DEADLOCK-PAIN-001 / EXPOSED-001a (from 0d8d78d): the BREACH turn's extraction, stated on the screen the encounter ends
## on (DEEPER, PAYLOAD, REWARD). The CRED pop rises on the encounter screen underneath, so this line is where the payout
## is seen. Presentation only: it reads the payout the rules recorded and changes nothing.
func breach_payout_line() -> String:
	if g == null or g.enc.is_empty() or not g.enc.get("breached", false): return ""
	var paid := int(g.enc.get("turn_payout", 0))
	if paid > 0: return "BREACH turn: your Extractors paid %d CRED." % paid
	var extractors := g.installed.any(func(p): return CardDB.def(String(p.inst.id)).has("extract"))
	if extractors and int(g.enc.get("reserve", 0)) == 0: return "BREACH turn: the reserve is empty, so your Extractors paid nothing."
	return ""

var _last_phase := ""

func refresh() -> void:
	_end_turn_label()
	# PT25-FB-001 (5, 11) (designer, Playtest 25: a reward card's hover stayed over the SAFEHOUSE; "the hover menu
	# still appears on screens it is not supposed to like the rustler selection screen"): a hover panel belongs to
	# the screen it was opened on, so a phase change closes every one of them.
	if g != null and g.phase != _last_phase:
		_last_phase = g.phase
		if is_instance_valid(card_inspector): card_inspector.clear()
		# The encounter's own panel: only when the encounter screen is left (its turns keep their hover).
		if v2 != null and is_instance_valid(v2.inspector) and g.phase not in ["PLAYER", "CHOICE", "RESPONSE"]: v2.inspector.clear()
	# PT11-BUG-1: a pinned card closes when the screen moves on (reward, map, next encounter).
	if inspection_pinned and g != null and g.phase != inspect_phase:
		_show_inspect("")
	if spinning and spin_built:
		spin_deferred = true   # don't rebuild (and restart) the reels mid-spin
		return
	profile.observe(g, personalized_ads)
	if g.phase == "DEAD":
		if defeat_entry.is_empty() or not defeat_entry.get("saved", true):
			(voice as VoiceQueue).clear()
			if run_id.is_empty(): run_id = Crypto.new().generate_random_bytes(16).hex_encode()
			defeat_entry = CarbonRecord.append_defeat(run_id, g)
		_show_inspect("")

	var map_active := use_v2 and g.phase == "MAP" and g.map_seed >= 0
	var uplink_active := g.phase in ["UPLINK", "NODE_ROOM", "EASTER_EGG"]   # EASTER-EGG-001: the room screen
	_show_screens(map_active, uplink_active)
	var friendly_active := not g.enc.is_empty() and g.phase not in ["SELECT", "MAP", "SAFEHOUSE", "DEAD", "SLICE_DONE", "UPLINK", "NODE_ROOM", "EASTER_EGG"]
	var v2_active := friendly_active and v2 != null
	if not v2_active:
		_detect_tumbles()
		_observe_break_audio()
		_handle_events()   # in an encounter the V2 screen reads the events (flyouts, NUL/REM)
	friendly.visible = friendly_active and not v2_active
	if v2: v2.visible = v2_active
	for widget in legacy_widgets: widget.visible = not friendly_active and g.phase != "DEAD" and not map_active and not uplink_active
	if g.phase == "DEAD":
		_build_overlay()
		return
	if map_active or uplink_active:
		_build_overlay()
		return
	if v2_active:
		_v2_refreshing = true
		if v2.game != g: v2.attach(g)
		else: v2.refresh()
		_v2_refreshing = false
		_build_overlay()
		return
	if friendly_active:
		friendly.sync(g)
		_build_overlay()
		return
	_build_hud()
	_build_info()
	_build_rig()
	_build_ice()
	_build_preview()
	_build_hand()
	var in_enc: bool = not g.enc.is_empty() and g.phase in ["PLAYER", "CHOICE", "RESPONSE"]
	end_btn.disabled = g.phase != "PLAYER"
	end_btn.visible = in_enc
	endrun_btn.visible = g.phase not in ["SELECT", "DEAD", "SLICE_DONE"]
	endrun_btn.disabled = responding
	log_label.text = "  ·  ".join(g.log.slice(max(0, g.log.size() - 3)))
	if g.phase == "CHOICE" and g.pending.get("kind", "") == "card_break":
		log_label.text = "%s: choose a subroutine to break (%d left)." % [g.pending.card, g.pending.n]
	if g.phase == "CHOICE" and g.pending.get("kind", "") == "card_suspend":   # SUSPEND-004
		log_label.text = "%s: choose a subroutine to SUSPEND (%d left)." % [g.pending.card, g.pending.n]
	if g.phase == "CHOICE" and g.pending.get("kind", "") == "patient_zero":
		log_label.text = "PATIENT ZERO: choose an ICE to INFECT with 1 ROT."
	if targeting >= 0:
		log_label.text = "Choose an ICE for %s (right-click or Esc to cancel)." % CardDB.def(g.find_card(targeting).id).name
	piles.text = "FOOTPRINT %d / %d · %s\nDECK %d · DISCARD %d · BURNED %d" % [g.footprint(), g.footprint_cap(), g.footprint_band(), g.draw_pile.size(), g.discard.size(), g.burned.size()] + "\nLast played: %s" % "/".join(g.enc.get("last_tags", [])) + "\nREBOOT in ~%d turn(s) · AMP %d" % [int(ceil(float(g.draw_pile.size()) / maxi(1, g.draw_size()))), g.amp]
	piles.autowrap_mode = TextServer.AUTOWRAP_WORD
	piles.add_theme_color_override("font_color", Color("#ff6b78") if g.footprint_band() == "HEAVY" else Color("#9ad17a"))
	_build_overlay()

## MAP-003f / UPLINK-SPEC-001: the V2 map board and Uplink room replace the legacy map overlay.
func _show_screens(map_active: bool, uplink_active: bool) -> void:
	if map_active and node_map == null:
		node_map = NodeMapScreen.new(); node_map.name = "NodeMap"; add_child(node_map); move_child(node_map, overlay.get_index())
		node_map.node_chosen.connect(func(idx): g.enter_node(idx); refresh())
	var room_active := uplink_active and g.phase in ["NODE_ROOM", "EASTER_EGG"]
	uplink_active = uplink_active and g.phase == "UPLINK"
	if room_active and node_room == null:
		node_room = NodeRoomScreen.new(); node_room.name = "NodeRoom"; add_child(node_room); move_child(node_room, overlay.get_index())
		node_room.leave_requested.connect(func():
			if g.phase == "EASTER_EGG": g.claim_easter_egg()   # nothing left to give: CONTINUE
			else: g.leave_room()
			refresh())
		node_room.claim_requested.connect(func(): g.claim_easter_egg(); refresh())
	if node_room:
		node_room.visible = room_active
		if room_active: node_room.attach(g)
	if uplink_active and uplink_room == null:
		uplink_room = UplinkRoom.new(); uplink_room.name = "UplinkRoom"; add_child(uplink_room); move_child(uplink_room, overlay.get_index())
		uplink_room.leave_requested.connect(func(): g.leave_uplink(); refresh())
	if node_map:
		node_map.visible = map_active
		if map_active:
			if node_map.game != g: node_map.attach(g)
			else: node_map.refresh()
	if uplink_room:
		uplink_room.visible = uplink_active
		if uplink_active:
			if uplink_room.game != g or uplink_room.game.uplink == null: uplink_room.attach(g)
			else: uplink_room.refresh()

func _observe_break_audio() -> void:
	var broken := 0
	for ice in g.enc.get("ice", []): broken += ice.broken.count(true)
	if is_same(g.enc, observed_break_encounter) and broken > observed_broken:
		friendly.music.play_effect("break")
	observed_break_encounter = g.enc
	observed_broken = broken

func _handle_events() -> void:
	if g.events.is_empty():
		return
	var best := {}
	var best_rank := 999
	var bloat_inserted := false
	for e in g.events:
		if e.t == "EV-21":
			last_bloat = e.get("card", "")
			bloat_inserted = bloat_inserted or CardDB.def(last_bloat).type == "BLOATWARE"
		if e.t == "EV-14": bloat_inserted = true
		if e.t == "PUNCH_CARD":
			friendly.present_punch_arrival(e.corp)
			best_rank = -1
			best = {"t": "EV-33", "corp": e.corp}
			continue
		if e.t == "SLICE_DONE":
			continue
		var rank := PRIORITY.find(e.t)
		if rank >= 0 and rank < best_rank:
			best_rank = rank
			best = e
	g.events.clear()
	if bloat_inserted: friendly.music.play_effect("bloat")
	if not best.is_empty() and g.phase != "DEAD":
		_speak_event(best)

func _speak_event(e: Dictionary) -> void:
	var ctx := {"punch_cards": g.punch_cards, "corp": e.get("corp", g.corporation), "bloat": e.get("card", last_bloat), "rest": "SAFEHOUSE"}
	if e.t == "EV-35":
		ctx["cause"] = ""   # TRACE-002: no LOCKDOWN any more
	var line := nr.pick(e.t, ctx)
	if line.is_empty():
		return
	if e.t == "EV-02" and first_run:
		first_run = false
		_save_flags()
	note_revision += 1
	nr_text.text = line.text
	nr_mode.text = "%s · %s · %s" % [line.id, e.t, line.mode]
	nr_text.visible_ratio = 0.0
	if tween:
		tween.kill()
	var type_time: float = clamp(line.text.length() / 45.0, 0.6, 3.5)
	var path := "res://audio/nulrem/%s.ogg" % str(line.id).replace(" ", "_")
	if voice_on and ResourceLoader.exists(path):
		var stream: AudioStream = load(path)
		(voice as VoiceQueue).enqueue(stream)   # waits for a clip already playing (Playtest 13)
		type_time = max(0.6, stream.get_length() * 0.92)   # type in step with the voice
	if reduced_motion:
		nr_text.visible_ratio = 1.0
		return
	tween = create_tween()
	tween.tween_property(nr_text, "visible_ratio", 1.0, type_time)

func _toggle_voice() -> void:
	voice_on = not voice_on
	if v2: v2.voice_on = voice_on
	if not voice_on:
		(voice as VoiceQueue).clear()   # mute drops waiting clips too
	AudioMix.set_channel(AudioMix.VOICE, voice_volume, not voice_on)
	_update_voice_btn()
	_save_flags()

func _update_voice_btn() -> void:
	voice_btn.text = "VOICE ON" if voice_on else "MUTED"
	voice_btn.modulate = Color(1, 1, 1) if voice_on else Color(1, 1, 1, 0.5)

func _build_hud() -> void:
	_clear(hud)
	hud.add_child(_stat("VITAE", "%d / %d" % [g.vitae, g.max_vitae]))
	hud.add_child(_stat("SHIELD", str(g.shield)))
	var bwbox := HBoxContainer.new()
	bwbox.add_child(RIcon.make("BW", 22))
	for i in Game.BW_PER_TURN:
		var pip := ColorRect.new()
		pip.custom_minimum_size = Vector2(14, 22)
		pip.color = RIcon.COL.BW if i < g.bw else Color("#26303f")
		bwbox.add_child(pip)
	if g.bw > Game.BW_PER_TURN:
		bwbox.add_child(_lbl("+%d" % (g.bw - Game.BW_PER_TURN), 15, RIcon.COL.BW))
	bwbox.add_child(_lbl(" BW %d" % g.bw, 15, RIcon.COL.BW))
	if not g.enc.is_empty() and g.enc.get("bw_drained", 0) > 0 and g.phase in ["PLAYER", "CHOICE"]:
		bwbox.add_child(_lbl(" −%d DETAINED " % g.enc.bw_drained, 12, Color("#0b0e13"), RIcon.COL.BW))
	hud.add_child(bwbox)
	var tb := HBoxContainer.new()
	tb.add_child(RIcon.make("TRACE", 22))
	var bar := TraceBar.new()
	bar.value = g.trace
	bar.custom_minimum_size = Vector2(240, 22)
	tb.add_child(bar)
	tb.add_child(_lbl(" TRACE %d / 40" % g.trace, 15, RIcon.COL.TRACE))
	hud.add_child(tb)
	hud.add_child(_stat("CRED", str(g.cred)))
	if not g.installed.is_empty():
		hud.add_child(_stat("RAM", "%d / %d" % [g.ram_used(), g.ram_total()]))
	hud.add_child(_stat("DRAW", "%d" % g.draw_size()))
	if g.phase != "SELECT":
		var rc := _lbl("  %s · %s  " % [CardDB.RUSTLERS[g.rustler].name, CardDB.RUSTLERS[g.rustler].origin], 13, Color("#0b0e13"), RUSTLER_COL[g.rustler])
		rc.tooltip_text = CardDB.RUSTLERS[g.rustler].origin_text
		rc.mouse_filter = Control.MOUSE_FILTER_PASS
		hud.add_child(rc)
	var corp := _lbl("  HALCYON  ", 14, Color("#2a1a10"))
	var sb := StyleBoxFlat.new()
	sb.bg_color = RIcon.COL.HALCYON
	sb.set_corner_radius_all(3)
	corp.add_theme_stylebox_override("normal", sb)
	hud.add_child(corp)

func _build_info() -> void:
	_clear(info)
	if g.enc.is_empty() or not (g.phase in ["PLAYER", "CHOICE", "RESPONSE"]):
		return
	info.add_child(_lbl(g.node.name, 18, TEXT))
	info.add_child(_lbl("LAYER %d of %d" % [g.layer + 1, g.node.layers.size()], 14, DIM))
	var dl := g.deadlock_view()
	var dh := HBoxContainer.new()
	dh.add_child(RIcon.make("DEADLOCK", 16))
	var dtxt := " DEADLOCKS %d of %d seen" % [dl.done, dl.seen]
	if dl.unseen > 0:
		dtxt += "  ·  %d subroutine%s unseen" % [dl.unseen, "" if dl.unseen == 1 else "s"]
	dh.add_child(_lbl(dtxt, 14, TEXT))
	info.add_child(dh)
	info.add_child(_lbl("TURN %d" % g.enc.turn, 14, DIM))
	# CRED meter (UI-002): this encounter's reserve, left / total; 0 shows in red.
	var rh := HBoxContainer.new()
	rh.add_theme_constant_override("separation", 6)
	rh.add_child(RIcon.make("CRED", 16))
	var left: int = g.enc.reserve
	var total: int = max(1, g.enc.reserve_start)
	var bar := Control.new()
	bar.custom_minimum_size = Vector2(120, 14)
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var back := ColorRect.new()
	back.color = Color("#26303f")
	back.size = Vector2(120, 14)
	bar.add_child(back)
	var fill := ColorRect.new()
	fill.color = RIcon.COL.CRED
	fill.size = Vector2(120.0 * float(left) / float(total), 14)
	bar.add_child(fill)
	rh.add_child(bar)
	var red := Color("#ff4d5e")
	rh.add_child(_lbl("%d" % left, 15, red if left == 0 else RIcon.COL.CRED))
	rh.add_child(_lbl("/ %d CRED" % g.enc.reserve_start, 13, DIM))
	rh.tooltip_text = "CRED left to extract in this encounter."
	info.add_child(rh)
	if g.enc.breached:
		info.add_child(_lbl("BREACHED", 18, Color("#58f29a")))

func _build_rig() -> void:
	_clear(rig)
	rig.add_child(_lbl("RIG", 13, DIM))
	if g.enc.is_empty():
		return
	for p in g.installed:
		var d := CardDB.def(p.inst.id)
		var row := HBoxContainer.new()
		var k := "RAM"
		if d.has("pick"):
			k = d.pick.itype
		elif d.has("extract"):
			k = "CRED"
		row.add_child(RIcon.make(k, 22))
		var v := VBoxContainer.new()
		v.add_child(_lbl(d.name, 13, TEXT))
		if d.has("pick"):
			var extra := " (+%d)" % p.boost if p.boost > 0 else ""
			var sh := HBoxContainer.new()
			sh.add_child(_lbl("STR %d%s" % [g.pick_str(p), extra], 13, TEXT))
			var bchk := g.can_boost(p.inst.uid)
			var bb := Button.new()
			bb.text = "+%d STR · %s" % [d.pick.boost_amt, "FREE" if bchk.cost == 0 else "%d BW" % bchk.cost]
			bb.tooltip_text = "Boost this Icepick. Boosts last until the encounter ends."
			bb.add_theme_font_size_override("font_size", 11)
			bb.disabled = not bchk.ok or targeting >= 0
			var puid: int = p.inst.uid
			bb.pressed.connect(func(): g.boost_pick(puid); refresh())
			sh.add_child(bb)
			v.add_child(sh)
			if d.pick.get("free_first", false) and not p.free_used:
				v.add_child(_lbl("free break ready", 11, Color("#58f29a")))
		elif d.has("extract"):
			v.add_child(_lbl("+%d CRED end of turn" % d.extract, 12, DIM))
		if d.get("uninstall_cache", false):
			var cache_action := Button.new()
			cache_action.name = "SmashGrabCache"
			cache_action.text = "CACHE · 1 BW"
			var cache_check := g.can_uninstall_cache(p.inst.uid)
			cache_action.tooltip_text = "Uninstall this Program; choose another hand card to CACHE until the end of your next turn." if cache_check.ok else cache_check.reason
			cache_action.add_theme_font_size_override("font_size", 11)
			cache_action.disabled = not cache_check.ok or targeting >= 0
			var cache_uid: int = p.inst.uid
			cache_action.pressed.connect(func(): g.uninstall_cache(cache_uid); refresh())
			v.add_child(cache_action)
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(v)
		var x := Button.new()
		x.text = "×"
		x.tooltip_text = "Unload (0 BW): goes to your discard pile"
		x.disabled = g.phase != "PLAYER"
		x.pressed.connect(func(): g.unload(p.inst.uid); refresh())
		row.add_child(x)
		_make_inspectable(row, p.inst.id)
		rig.add_child(row)
	if not g.rack.is_empty():
		rig.add_child(_lbl("RACK (Protocols)", 13, DIM))
		for c in g.rack:
			var r := HBoxContainer.new()
			var sw := ColorRect.new()
			sw.custom_minimum_size = Vector2(6, 18)
			sw.color = TYPE_COL.PROTOCOL
			r.add_child(sw)
			r.add_child(_lbl(" " + CardDB.def(c.id).name, 13, TEXT))
			_make_inspectable(r, c.id)
			rig.add_child(r)

func _make_inspectable(c: Control, id: String) -> void:
	## FIX-002: hover (or click) an installed card to see the full card beside the rig.
	c.mouse_filter = Control.MOUSE_FILTER_PASS
	c.mouse_entered.connect(func(): hover_program(id))
	c.mouse_exited.connect(leave_program)
	c.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			toggle_card_inspection(id, -1))

func toggle_card_inspection(id: String, uid: int) -> void:
	if inspection_pinned and inspected_id == id and inspected_uid == uid:
		_show_inspect("")
		return
	_show_inspect(id, true, uid)

func hover_program(id: String) -> void:
	if not inspection_pinned:
		_show_inspect(id, false)

func leave_program() -> void:
	if not inspection_pinned:
		_show_inspect("")

func _show_inspect(id: String, pinned: bool = true, uid: int = -1) -> void:
	_clear(inspect)
	if is_instance_valid(card_inspector): card_inspector.clear()
	inspected_id = id
	inspected_uid = uid
	inspection_pinned = pinned and id != ""
	inspect_phase = g.phase if g != null else ""
	inspect.visible = id != ""
	if id == "": return

	# CARD-TEMPLATE-001 (designer 2026-11-30): the encounter's card template (CardView), not the prototype card.
	var zoom := 2.2 if pinned else 1.5
	var paper := _app_card(id, uid, zoom)
	paper.name = "InspectCard"
	inspect.size = paper.custom_minimum_size
	inspect.position = (size - inspect.size) * 0.5 if pinned else Vector2(252, 157)
	inspect.mouse_filter = Control.MOUSE_FILTER_STOP if pinned else Control.MOUSE_FILTER_IGNORE
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inspect.add_child(paper)
	# The card face shows three lines of rules; a pinned card also opens the inspector beside it with the full text.
	if pinned: card_inspector.show_card(paper)

## CARD-TEMPLATE-001 (designer 2026-11-30, "Change all of them to the new card template"): one card face for every
## app-level card (reward, choice windows, deck inspection): the encounter's CardView, built from the same visible
## model (VisibleStateAdapter.card_model), with the shared hover inspector. Presentation only.
func _app_card(id: String, uid: int = -1, k: float = 1.0) -> CardView:
	var cv := CardView.new()
	cv.inspector = card_inspector
	var inst: Dictionary = {"uid": uid, "id": id}
	if g != null and uid >= 0:
		for pile in [g.hand, g.draw_pile, g.discard, g.run_deck]:
			var found: Dictionary = g._find(pile, uid)
			if not found.is_empty(): inst = found; break
	var m: Dictionary = VisibleStateAdapter.card_model(g, inst, "pick")
	m.playable = true
	cv.custom_minimum_size = CardView.BASE * k
	cv.size = cv.custom_minimum_size
	cv.set_model(m)
	cv.draggable = false
	return cv

func _build_ice() -> void:
	_clear(ice_row)
	if g.enc.is_empty() or not (g.phase in ["PLAYER", "CHOICE", "RESPONSE"]):
		return
	var main_i: int = g.enc.ice.size() - 1
	for i in g.enc.ice.size():
		ice_row.add_child(_ice_card(i, i == main_i))

func _ice_card(i: int, is_main: bool) -> Control:
	var ice: Dictionary = g.enc.ice[i]
	var d := g.ice_definition(ice)
	var black: bool = d.get("black", false)
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(320 if is_main else 290, 350)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#0a0a0c") if black else PANEL
	var zeroed_targets := g.hand.filter(func(c): return CardDB.def(c.id).get("zeroed_reduction", 0) > 0 and g.can_play(c.uid).ok and g.would_zero(i, int(CardDB.def(c.id).get("zeroed_reduction", 0))))
	if not zeroed_targets.is_empty():
		sb.set_border_width_all(3)
		pc.tooltip_text = "ZEROED available: " + " / ".join(zeroed_targets.map(func(c): return CardDB.def(c.id).name))
	sb.border_color = Color("#ffb020") if not zeroed_targets.is_empty() else (Color("#ff4d5e") if black else (Color("#e6ebf2") if is_main else Color("#4a5568")))
	sb.set_border_width_all(4 if is_main or black else 1)
	if targeting >= 0:
		sb.border_color = Color("#4fd2ff")
		sb.set_border_width_all(4)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 10
	pc.add_theme_stylebox_override("panel", sb)
	pc.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_on_ice_clicked(i))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	pc.add_child(v)
	# corporation band, tier badge, role tab
	var band := HBoxContainer.new()
	var corp := _lbl(" HALCYON ", 11, Color("#2a1a10"))
	var cs := StyleBoxFlat.new()
	cs.bg_color = RIcon.COL.HALCYON
	corp.add_theme_stylebox_override("normal", cs)
	band.add_child(corp)
	band.add_child(_lbl("  " + str(d.tier), 11, DIM))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	band.add_child(sp)
	band.add_child(_lbl("BLACK ICE · NO DEADLOCK" if black else ("MAIN" if is_main else "SUPPORT"), 11, RIcon.COL.PULP if black else TEXT))
	v.add_child(band)
	# header: icon, NAME — TYPE, STR
	var head := HBoxContainer.new()
	head.add_child(RIcon.make(d.type, 34))
	var nm := VBoxContainer.new()
	nm.add_child(_lbl(d.name, 19, TEXT))
	if d.get("subtype", "") != "":
		var th := HBoxContainer.new()
		th.add_child(_lbl(d.type + " · ", 12, DIM))
		th.add_child(_lbl(" %s " % d.subtype, 11, Color("#0b0e13"), RIcon.COL.BW if d.subtype == "DETAINER" else Color("#c7b9ff")))
		nm.add_child(th)
	else:
		nm.add_child(_lbl(d.type, 12, DIM))
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(nm)
	var cur := g.ice_str(i)
	var sv := VBoxContainer.new()
	sv.add_child(_lbl("STR %d" % cur, 28, TEXT))
	if cur != d.str:
		sv.add_child(_lbl("base %d" % d.str, 11, DIM))
	head.add_child(sv)
	v.add_child(head)
	if ice.get("zeroed", false):
		v.add_child(_lbl("ZEROED", 12, Color("#ffb020")))
	# BOOTING pips
	if d.get("ability", "") == "BOOTING":
		var bh := HBoxContainer.new()
		bh.add_child(_lbl("BOOTING ", 12, RIcon.COL.TRACE))
		for t in 3:
			var on: bool = g.enc.turn >= t + 1
			bh.add_child(_lbl(" T%d " % (t + 1), 12, Color("#0b0e13") if on else DIM, RIcon.COL.TRACE if on else Color("#232a36")))
		v.add_child(bh)
	if g.phase == "CHOICE" and g.pending.get("kind", "") == "patient_zero":
		var pzb := Button.new()
		pzb.text = "PATIENT ZERO · INFECT 1 ROT HERE"
		pzb.add_theme_color_override("font_color", STRAIN_COL.ROT)
		pzb.pressed.connect(func(): g.choose_ice(i); refresh())
		v.add_child(pzb)
	# subroutines (TUMBLERs: only the subroutines in its slots; the rest are face-down)
	var act := g.active_subs(i)
	var tumbler := IceDB.is_tumbler(ice.id)
	for k in (int(d.get("slots", act.size())) if tumbler else act.size()):
		if k >= act.size():
			v.add_child(_tumble_reel(i, k, -1, _lbl("SLOT %d · EMPTY" % (k + 1), 12, DIM)))
			continue
		var s: int = act[k]
		if not ice.seen[s]:
			var fh := HBoxContainer.new()
			fh.add_child(_lbl("[S%d]" % (s + 1), 12, DIM))
			fh.add_child(RIcon.make("HIDDEN", 20, RIcon.COL.VOID))
			fh.add_child(_lbl("  ? fires this turn · revealed when it fires", 12, RIcon.COL.VOID))
			v.add_child(fh)
			continue
		var srow := _sub_row(i, s, d.subs[s], ice.broken[s], ("SLOT %d · S%d" % [k + 1, s + 1]) if tumbler else ("[S%d]" % (s + 1)))
		var content: Control = srow
		if _is_flash(ice, s):
			var fp := PanelContainer.new()
			var fsb := StyleBoxFlat.new()
			fsb.bg_color = Color(1, 0.3, 0.35, 0.22)
			fsb.border_color = Color("#ff4d5e")
			fsb.set_border_width_all(2)
			fsb.set_corner_radius_all(4)
			fp.add_theme_stylebox_override("panel", fsb)
			fp.add_child(srow)
			_pulse(fp)
			content = fp
		elif _was_fired(ice, s):
			srow.modulate = Color(1, 1, 1, 0.55)
		if tumbler:
			var prev_row: Control = null
			if spin.has(i) and k < spin[i].size():
				var ps: int = spin[i][k]
				prev_row = _sub_row(i, ps, d.subs[ps], ice.broken[ps], "SLOT %d · S%d" % [k + 1, ps + 1])
			v.add_child(_tumble_reel(i, k, s, content) if tumble.has(i) else _reel(content, prev_row, k, spin.has(i)))
		else:
			v.add_child(content)
	var hid := g.hidden_count(i)
	if hid > 0:
		var hh := HBoxContainer.new()
		for n in hid:
			hh.add_child(RIcon.make("HIDDEN", 20, DIM))
		hh.add_child(_lbl("  %d hidden · %s" % [hid, "rotates 1 step each turn" if tumbler else "one more fires each turn"], 12, DIM))
		v.add_child(hh)
	if not ice.virus.is_empty():
		var vh := HFlowContainer.new()
		vh.add_theme_constant_override("h_separation", 6)
		for k in Game.STRAINS:
			var n: int = int(ice.virus.get(k, 0))
			if n <= 0:
				continue
			var chip := _lbl(" %s %d " % [k, n], 12, Color("#0b0e13"), STRAIN_COL[k])
			chip.tooltip_text = STRAIN_TIP[k]
			chip.mouse_filter = Control.MOUSE_FILTER_PASS
			vh.add_child(chip)
		var vrow := HBoxContainer.new()
		vrow.add_child(RIcon.make("VIRUS", 18))
		vrow.add_child(vh)
		v.add_child(vrow)
		if int(ice.virus.get("WORM", 0)) >= 2:
			var wb := Button.new()
			wb.text = "WORM · REMOVE 2 TO BREAK A SUBROUTINE"
			wb.add_theme_color_override("font_color", STRAIN_COL.WORM)
			wb.add_theme_font_size_override("font_size", 12)
			wb.disabled = not g.worm_ok(i) or targeting >= 0
			wb.tooltip_text = "Remove 2 WORM from this ICE, then choose one of its subroutines to break."
			wb.pressed.connect(func(): g.use_worm(i); refresh())
			v.add_child(wb)
	if d.has("ability_text"):
		var ah := HBoxContainer.new()
		var pk: String = d.get("passive", d.get("ability", ""))
		var picon := {"CLOAK_TRACE": "CLOAK", "WATCHER": "CLOAK", "BOOTING": "TRACE", "TOLL": "BW", "SEQUENCED": "DEADLOCK",
			"HARDENING": "STR", "TRIPWIRE": "TRACE"}
		ah.add_child(RIcon.make(picon.get(pk, "ICE"), 16))
		var al := _lbl(" " + d.ability_text, 12, Color("#c7b9ff"))
		al.autowrap_mode = TextServer.AUTOWRAP_WORD
		al.custom_minimum_size = Vector2(250, 0)
		ah.add_child(al)
		v.add_child(ah)
	return pc

func _reel_time(k: int) -> float:
	return 0.95 + 0.5 * k   # each later slot spins longer, so the reels stop one after another

func _reel(final_row: Control, prev_row: Control, k: int, spin_now: bool) -> Control:
	## A slot-machine window. The real row sets the window's size; while spinning, a strip of rows
	## rolls downward over it (the previous subroutine, a blur of others, then this turn's) and clunks to a stop.
	var frame := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = FriendlyLook.ENAMEL if is_instance_valid(friendly) and friendly.visible else Color("#0a0e14")
	sb.border_color = Color("#A2B6BA") if is_instance_valid(friendly) and friendly.visible else Color("#3a4658")
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 3
	sb.content_margin_right = 3
	frame.add_theme_stylebox_override("panel", sb)
	var holder := MarginContainer.new()
	holder.custom_minimum_size = Vector2(0, REEL_H)
	holder.clip_contents = true
	frame.add_child(holder)
	final_row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	holder.add_child(final_row)
	if spin_now and not reduced_motion:
		final_row.modulate.a = 0.0
		var win := Control.new()
		win.clip_contents = true
		win.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(win)
		var strip := VBoxContainer.new()
		strip.add_theme_constant_override("separation", 0)
		strip.set_anchors_preset(Control.PRESET_TOP_WIDE)
		strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		win.add_child(strip)
		var landing: Control = final_row.duplicate()
		landing.modulate.a = 1.0
		var rows: Array = [landing]
		for n in 7 + 4 * k:
			rows.append(_reel_blur_row())
		rows.append(prev_row if prev_row != null else _reel_blur_row())
		for r in rows:
			var cell := MarginContainer.new()
			cell.custom_minimum_size = Vector2(0, REEL_H)
			cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
			r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			cell.add_child(r)
			strip.add_child(cell)
		var n_rows: int = rows.size()
		strip.position.y = -(n_rows - 1) * REEL_H
		strip.modulate = Color(1, 1, 1, 0.75)
		var dur := _reel_time(k)
		var tw := strip.create_tween()
		# fast spin that slows down, runs slightly past the stop, then clunks back into place
		tw.tween_property(strip, "position:y", REEL_H * 0.22, dur).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(strip, "modulate", Color(1, 1, 1, 1), dur * 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_property(strip, "position:y", 0.0, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_callback(func():
			final_row.modulate.a = 1.0
			win.queue_free()
			frame.modulate = Color(1.7, 1.7, 1.7)
			var fl := frame.create_tween()
			fl.tween_property(frame, "modulate", Color(1, 1, 1), 0.3))
	if is_instance_valid(friendly) and friendly.visible: return frame
	# glass: darker at the top and bottom edges of the window, like a reel drum curving away
	var glass := Control.new()
	glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(glass)
	for top in [true, false]:
		var shade := TextureRect.new()
		var grad := Gradient.new()
		grad.set_color(0, Color(0, 0, 0, 0.7) if top else Color(0, 0, 0, 0))
		grad.set_color(1, Color(0, 0, 0, 0) if top else Color(0, 0, 0, 0.7))
		var gt := GradientTexture2D.new()
		gt.gradient = grad
		gt.fill_from = Vector2(0, 0)
		gt.fill_to = Vector2(0, 1)
		gt.width = 4
		gt.height = 32
		shade.texture = gt
		shade.stretch_mode = TextureRect.STRETCH_SCALE
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shade.set_anchors_preset(Control.PRESET_TOP_WIDE if top else Control.PRESET_BOTTOM_WIDE)
		if top:
			shade.offset_bottom = 8
		else:
			shade.offset_top = -8
		glass.add_child(shade)
	return frame

func _reel_blur_row() -> Control:
	## A subroutine passing by too fast to read (random icons, so it reveals nothing).
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	h.add_child(_lbl("· · ·", 12, DIM))
	var kinds := ["PULP", "TRACE", "DEADLOCK", "BW", "CARD", "CORTEX"]
	for n in 2 + randi() % 2:
		h.add_child(RIcon.make(kinds[randi() % kinds.size()], 18, Color(0.55, 0.6, 0.7, 0.5)))
	var streak := ColorRect.new()
	streak.color = Color(0.6, 0.66, 0.78, 0.18)
	streak.custom_minimum_size = Vector2(90 + randi() % 120, 3)
	streak.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(streak)
	return h

func _sub_row(i: int, s: int, effects: Array, broken: bool, tag: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.add_child(_lbl(tag, 12, DIM))
	var chips := HFlowContainer.new()
	chips.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for e0 in effects:
		var effect: Dictionary = g.effect_value(g.enc.ice[i], e0) if e0.k in ["PULP", "PULP_CURVE"] else e0
		var ch := _chip(effect)
		if e0.k == "PULP_CURVE":
			var cv: Dictionary = IceDB.CURVES[e0.curve]
			ch.tooltip_text = "%s PULP curve: deals the next value each Corporation Response (%s)." % [cv.name, ", ".join(cv.seq.map(func(x): return str(x))) if e0.curve != "B" else "9 values from 1 to 6, in a random order"]
			ch.mouse_filter = Control.MOUSE_FILTER_PASS
		chips.add_child(ch)
	row.add_child(chips)
	if broken:
		row.modulate = Color(1, 1, 1, 0.4)
		row.add_child(_lbl("BROKEN", 12, DIM))
		return row
	if g.phase == "CHOICE" and g.pending.get("kind", "") == "card_break":
		var cb := Button.new()
		cb.custom_minimum_size = Vector2(92, 30)
		cb.text = "BREAK · %s" % g.pending.card
		cb.disabled = not g.card_break_ok(i, s)
		cb.pressed.connect(func(): g.choose_sub(i, s); refresh())
		row.add_child(cb)
		return row
	if g.phase == "CHOICE" and g.pending.get("kind", "") == "card_suspend":   # SUSPEND-004
		var sb := Button.new()
		sb.custom_minimum_size = Vector2(92, 30)
		sb.text = "SUSPEND · %s" % g.pending.card
		sb.disabled = not g.card_suspend_ok(i, s)
		sb.pressed.connect(func(): g.choose_suspend(i, s); refresh())
		row.add_child(sb)
		return row
	if Game.deadlock_steps(g.ice_definition(g.enc.ice[i]).subs[s]) > 1:
		row.add_child(_lbl("%d/%d" % [g.enc.ice[i].break_progress[s], Game.deadlock_steps(g.ice_definition(g.enc.ice[i]).subs[s])], 12, TEXT))
	var info := g.break_info(i, s)
	var b := Button.new()
	b.custom_minimum_size = Vector2(92, 30)
	if info.ok:
		b.text = ("FREE" if info.cost == 0 else "BREAK %d BW" % info.cost) + " · MARGIN %d" % info.get("margin", 0)
		if info.boosts > 0:
			b.tooltip_text = "Includes %d boost(s)." % info.boosts
	else:
		b.text = info.reason
		b.disabled = true
	b.disabled = b.disabled or g.phase != "PLAYER" or targeting >= 0
	b.pressed.connect(func(): _on_break(i, s))
	row.add_child(b)
	return row

func _chip(e: Dictionary) -> Control:
	var k: String = e.k
	var col := RIcon.COL.SLATE
	var icon := "STR"
	var word := k
	match k:
		"PULP":
			col = RIcon.COL.PULP; icon = "PULP"; word = "PULP %d" % e.v
			if e.has("curve"):
				word = word + " · " + IceDB.CURVES[e.curve].name
		"CORTEX":
			col = RIcon.COL.CORTEX; icon = "CORTEX"; word = "CORTEX %d" % e.v
		"TRACE":
			col = RIcon.COL.TRACE; icon = "TRACE"; word = "TRACE %d" % e.v
			for rider in e.get("then", []):   # RIDER-001
				word += " ▸ " + _effect_word(rider) + " if any TRACE lands"
		"DEADLOCK":
			col = RIcon.COL.DEADLOCK; icon = "DEADLOCK"; word = "DEADLOCK" + (" ×%d" % e.v if e.get("v", 1) > 1 else "")
		"BW_DRAIN":
			col = RIcon.COL.BW; icon = "BW"; word = "−%d BW next turn" % e.v
		"SHIELD_BREAK":
			col = RIcon.COL.PULP; icon = "PULP"; word = "SHIELD BREAK: your SHIELD drops to 0"
		"HARDEN":
			col = RIcon.COL.DEADLOCK; icon = "DEADLOCK"; word = "HARDEN: this ICE +%d STR" % e.v
		"RETALIATE":
			col = RIcon.COL.PULP; icon = "PULP"; word = "RETALIATE %d: PULP %d per broken subroutine" % [e.v, e.v]
		"AMEND":
			col = RIcon.COL.PULP; icon = "PULP"; word = "AMEND +%d: this response, the ICE to its right deals +%d on each PULP" % [e.v, e.v]
		"DISCARD":
			col = RIcon.COL.TEAL; icon = "CARD"; word = "DISCARD %d next turn" % e.v
		"INSERT":
			col = RIcon.COL.TEAL; icon = "CARD"; word = "INSERT %d %s → %s" % [e.v, e.card, "draw pile" if e.to == "draw" else "discard pile"]
	if e.get("escalate", false): word += " ↑"
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(col.r, col.g, col.b, 0.16)
	sb.border_color = col
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 4
	sb.content_margin_right = 6
	pc.add_theme_stylebox_override("panel", sb)
	var h := HBoxContainer.new()
	h.add_child(RIcon.make(icon, 16, col))
	h.add_child(_lbl(" " + word, 12, col))
	pc.add_child(h)
	return pc

func _build_preview() -> void:
	_clear(preview)
	preview_total.text = ""
	if g.enc.is_empty() or not (g.phase in ["PLAYER", "CHOICE", "RESPONSE"]):
		return
	if g.enc.breached:
		preview_total.text = "BREACHED: Corporation Response skipped."
		return
	var n := 1
	var pulp := 0
	var tr := 0
	var ghost: bool = g.enc.ghost
	var proxy := g._rack_count("PROXY_CHAIN")
	var unknown := 0
	for st in g.response_preview():
		var txt := []
		if st.hidden and not st.skipped:
			unknown += 1
			preview.add_child(_lbl("%s %s ? (hidden)" % [_circled(n), st.name], 12, RIcon.COL.VOID))
			n += 1
			continue
		for e0 in st.effects:
			var e: Dictionary = g.effect_value(g.enc.ice[st.ice], e0)
			txt.append(_effect_word(e))
			if not st.skipped:
				if e.k == "PULP":
					pulp += e.v
				elif e.k == "TRACE":
					var t: int = e.v
					if ghost:
						ghost = false
						t = 0
					tr += max(0, t - proxy)
		var sref: Dictionary = g.enc.ice[st.ice]
		var now := _is_flash(sref, st.sub)
		var done := _was_fired(sref, st.sub)
		var l := _lbl("%s%s %s %s" % ["▶ " if now else "", _circled(n), st.name, " + ".join(txt)], 13 if now else 12, Color("#ff4d5e") if now else (DIM if st.skipped or done else TEXT))
		if st.skipped:
			l.text += " (skipped)"
		preview.add_child(l)
		n += 1
	var tracer := 0
	for c in g.hand:
		if c.id == "TRACER":
			tracer += 3
		elif c.id == "TRACER_HALCYON_ACTIVITY_REPORT":   # TRACE-003
			tracer += CardDB.param("TRACER_HALCYON_ACTIVITY_REPORT", "trace")
	var drain := 0
	for st in g.response_preview():
		if not st.skipped and not st.hidden:
			for e in st.effects:
				if e.k == "BW_DRAIN":
					drain += e.v
	var absorbed: int = min(g.shield, pulp)
	var parts := []
	if pulp > 0:
		parts.append("PULP %d → SHIELD absorbs %d, VITAE −%d" % [pulp, absorbed, pulp - absorbed])
	if tr + tracer > 0:
		parts.append("TRACE +%d → %d / 40" % [tr + tracer, min(40, g.trace + tr + tracer)])
	if drain > 0:
		parts.append("BW −%d next turn" % drain)
	if unknown > 0:
		parts.append("+ %d hidden subroutine%s" % [unknown, "" if unknown == 1 else "s"])
	preview_total.text = "If you end turn: " + ("  ·  ".join(parts) if not parts.is_empty() else "no damage, no TRACE")
	if responding:
		preview_total.text = "Resolving %d of %d…" % [fired.size() + (0 if flash.is_empty() else 1), resp_total]
		if g.enc.get("purged_now", false):
			preview_total.text = "HALCYON PURGES every virus counter instead of taking its turn."
			preview_total.add_theme_color_override("font_color", STRAIN_COL.ROT)
		else:
			preview_total.remove_theme_color_override("font_color")

func _effect_word(e: Dictionary) -> String:
	if e.has("trace_mode") or e.has("pulp_mode"): return VisibleStateAdapter.effect_word(e)
	match e.k:
		"INSERT": return "INSERT %s" % e.card
		"DEADLOCK": return "DEADLOCK"
		"BW_DRAIN": return "−%d BW" % e.v
		"SHIELD_BREAK": return "SHIELD BREAK"
		"PURGE_ALL": return "PURGE ALL"
		"AMEND": return "AMEND +%d" % e.v
		"TRACE":
			var w := "TRACE %d" % e.v
			for rider in e.get("then", []): w += " ▸ " + _effect_word(rider)
			return w
		"HARDEN": return "HARDEN +%d STR" % e.v
		"RETALIATE": return "RETALIATE %d · PULP %d" % [e.v, int(e.get("dmg", 0))]
		_: return "%s %d" % [e.k, e.get("v", 0)]

func _circled(n: int) -> String:
	var c := ["①", "②", "③", "④", "⑤", "⑥", "⑦", "⑧", "⑨", "⑩"]
	return c[n - 1] if n <= c.size() else str(n)

func _build_hand() -> void:
	hand_revision += 1
	var scroll_position := hand_scroll.scroll_horizontal
	_clear(hand_row)
	hand_hint.text = ""
	if g.enc.is_empty() or not (g.phase in ["PLAYER", "CHOICE", "RESPONSE"]):
		return
	hand_hint.text = "HAND %d · scroll over the cards or drag the scrollbar to see more" % g.hand.size()
	for c in g.hand:
		var cv := _card_view(c.id, c.uid, targeting == c.uid)
		if c.get("cached", false):
			var cache_label := " CACHED "
			if c.has("cache_turns"):
				cache_label = " CACHE · NEXT TURN " if c.cache_turns > 1 else " CACHE · THIS TURN "
			var cb := _lbl(cache_label, 10, Color("#0b0e13"), RIcon.COL.CLOAK)
			cv.get_child(0).add_child(cb)
		var chk := g.can_play(c.uid)
		if not chk.ok:
			cv.modulate = Color(1, 1, 1, 0.55)
			cv.tooltip_text = chk.reason
		var uid: int = c.uid
		cv.gui_input.connect(func(ev):
			if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
				_on_card(uid))
		hand_row.add_child(cv)
	_restore_hand_scroll(scroll_position, hand_revision)

func _restore_hand_scroll(position_x: int, revision: int) -> void:
	# Card labels update their minimum sizes after the hierarchy is rebuilt.
	# Re-sort the viewport after those updates; otherwise its scrollbar may
	# retain the previous hand's range. Ignore superseded refresh requests.
	await get_tree().process_frame
	if revision != hand_revision:
		return
	hand_scroll.queue_sort()
	await get_tree().process_frame
	if revision == hand_revision:
		hand_scroll.scroll_horizontal = position_x

func _card_view(id: String, uid: int, selected: bool = false) -> PanelContainer:
	var d := CardDB.def(id)
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(150, 214)
	var col: Color = TYPE_COL.get(d.type, TEXT)
	var sb := StyleBoxFlat.new()
	sb.bg_color = PANEL
	sb.border_color = Color("#4fd2ff") if selected else col.darkened(0.35)
	sb.set_border_width_all(3 if selected else 2)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	pc.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	pc.add_child(v)
	var top := HBoxContainer.new()
	var tl := _lbl(" " + d.type + " ", 10, Color("#0b0e13"), col)
	top.add_child(tl)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)
	top.add_child(_lbl(d.rarity, 9, RARITY_COL.get(d.rarity, DIM)))
	v.add_child(top)
	var nl := _lbl(d.name, 14, TEXT)
	nl.autowrap_mode = TextServer.AUTOWRAP_WORD
	v.add_child(nl)
	var cost := HBoxContainer.new()
	cost.add_child(RIcon.make("BW", 16))
	var shown_cost: int = g.card_cost(id) if not g.enc.is_empty() else d.bw
	cost.add_child(_lbl("%d " % shown_cost, 13, RIcon.COL.BW))
	if d.type == "PROGRAM":
		cost.add_child(RIcon.make("RAM", 16))
		cost.add_child(_lbl("%d " % d.get("ram", 0), 13, RIcon.COL.RAM))
	if d.get("trace_cost", 0) > 0:
		cost.add_child(RIcon.make("TRACE", 16))
		cost.add_child(_lbl("+%d" % d.trace_cost, 13, RIcon.COL.TRACE))
	if d.get("cred_cost", 0) > 0:
		cost.add_child(RIcon.make("CRED", 16))
		cost.add_child(_lbl("%d" % d.cred_cost, 13, RIcon.COL.CRED))
	v.add_child(cost)
	var tags := HBoxContainer.new()
	if d.has("pick"):
		tags.add_child(RIcon.make(d.pick.itype, 18))
		tags.add_child(_lbl(" ICEPICK · " + d.pick.itype + " ", 10, DIM))
	for t in d.tags:
		if t == "CLOAK" or t == "EXPLOIT":
			tags.add_child(RIcon.make(t, 16))
			tags.add_child(_lbl(" " + t + " ", 10, RIcon.COL[t]))
		elif t == "EXTRACTOR":
			tags.add_child(RIcon.make("CRED", 14))
			tags.add_child(_lbl(" EXTRACTOR", 10, RIcon.COL.CRED))
		elif t == "VIRUS":
			tags.add_child(RIcon.make("VIRUS", 16))
			tags.add_child(_lbl(" VIRUS ", 10, RIcon.COL.VIRUS))
	v.add_child(tags)
	var tx := _lbl(g.card_text(id), 11, Color("#c4ccd8"))
	tx.autowrap_mode = TextServer.AUTOWRAP_WORD
	tx.custom_minimum_size = Vector2(132, 0)
	v.add_child(tx)
	return pc

# =====================================================================
# overlays for non-encounter phases
# =====================================================================

func _build_overlay() -> void:
	_clear(overlay)
	if carbon_open:
		_overlay_carbon()
		return
	if g.phase == "DEAD":
		_overlay_relocation()
		return
	if punch_open:
		_overlay_punches()
		return
	if not mode_prompt.is_empty():
		var mc := g.find_card(int(mode_prompt.uid))
		if g.phase != "PLAYER" or mc.is_empty():
			mode_prompt = {}
		else:
			var md := CardDB.def(String(mc.id))
			var legal := g.play_modes(String(mc.id), int(mode_prompt.target))
			var mv := _dim_box(String(md.name), "Choose one.", 720)
			var mrow := HBoxContainer.new()
			mrow.add_theme_constant_override("separation", 16)
			for m in md.get("modes", []):
				if not legal.has(String(m.id)): continue
				var mb := Button.new()
				mb.text = String(m.label)
				mb.custom_minimum_size = Vector2(220, 52)
				var mid := String(m.id)
				mb.pressed.connect(func():
					var mp := mode_prompt
					mode_prompt = {}
					play_seated_card(int(mp.uid), int(mp.target), mid)
					refresh())
				mrow.add_child(mb)
			var cancel := Button.new()
			cancel.text = "Cancel"
			cancel.custom_minimum_size = Vector2(160, 52)
			cancel.pressed.connect(func(): mode_prompt = {}; refresh())
			mrow.add_child(cancel)
			mv.add_child(mrow)
			return
	if confirming_end:
		var v := _dim_box("END THIS RUN?", "Your Rustler fails and the run is over.", 620)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		var yes := Button.new()
		yes.text = "YES, END THE RUN"
		yes.custom_minimum_size = Vector2(260, 52)
		yes.add_theme_color_override("font_color", Color("#ff6b78"))
		yes.pressed.connect(_end_run)
		var no := Button.new()
		no.text = "KEEP PLAYING"
		no.custom_minimum_size = Vector2(260, 52)
		no.pressed.connect(func(): confirming_end = false; refresh())
		row.add_child(yes)
		row.add_child(no)
		v.add_child(row)
		return
	if compile_open:
		_overlay_compile()
		return
	if deck_open:
		_overlay_deck(false)
		return
	if v2 != null and v2.visible and g.phase in ["READY_RIG", "CHOICE"]:
		return   # the V2 encounter screen shows its own choices (C15)
	match g.phase:
		"DECOMPILE": _overlay_deck(true)
		"SELECT": _overlay_select()
		"MAP": if node_map == null or not node_map.visible: _overlay_map()
		"READY_RIG": _overlay_options("READY RIG", "Generalist ORIGIN: choose one PROGRAM in your deck. It starts installed for free; your first hand stays full.", g.pending.options, g.draw_pile, func(u): g.choose_ready_rig(u); refresh(), "Skip", func(): g.skip_ready_rig(); refresh())
		"CHOICE":
			match g.pending.kind:
				"response_spoof":
					var panel := _dim_box("SPOOF TRACE", "Cancel the entire TRACE attempt or let its printed effects resolve.")
					for option in [[0, "Pay %d CRED" % int(g.pending.cost)], [-1, "Let it resolve"]]:
						var b := Button.new()
						b.text = option[1]
						var uid := int(option[0])
						b.pressed.connect(func(): g.choose(uid); refresh())
						panel.add_child(b)
				"response_program":
					_overlay_options("PULP OR UNINSTALL", "Choose an installed PROGRAM to uninstall.", g.pending.options, g.installed.map(func(program): return program.inst), func(u): g.choose(u); refresh(), "Take %d PULP" % int(g.pending.effect.v), func(): g.choose(-1); refresh())
				"cull":
					var panel := _dim_box("CULL", "Choose up to %d more counters to remove." % g.pending.n)
					for strain in g.pending.ice_ref.virus:
						if g.pending.ice_ref.virus[strain] > 0:
							var b := Button.new()
							b.text = strain + " (%d)" % g.pending.ice_ref.virus[strain]
							b.pressed.connect(func(): g.cull_strain(strain); refresh())
							panel.add_child(b)
					var done := Button.new()
					done.text = "Finish"
					done.pressed.connect(func(): g.cull_strain(); refresh())
					panel.add_child(done)
				"scan":
					_overlay_options("SCAN 3", "Click cards to bottom them, in selection order; click again to undo. Selected: %s" % " → ".join(g.pending.bottom.map(func(uid): return CardDB.def(g._find(g.pending.cards, uid).id).name)), g.pending.cards.map(func(c): return c.uid), g.pending.cards, func(u): g.choose(u); refresh(), "Finish SCAN, then draw 1", func(): g.finish_scan(); refresh())
				"burn_hand": _overlay_options("GARBAGE COLLECT", "BURN another hand card for this encounter, then draw 1.", g.pending.options, g.hand, func(u): g.choose(u); refresh())
				"retrieve": _overlay_options("TAIL CALL", "Choose a SCRIPT from discard.", g.pending.options, g.discard, func(u): g.choose(u); refresh())
				"discard": _overlay_options("DISCARD %d" % g.pending.n, "CAPTCHA: choose a card in your hand to discard.", g.hand.map(func(c): return c.uid), g.hand, func(u): g.choose(u); refresh())
				"uninstaller": _overlay_options("UNINSTALLER", "Choose a Bloatware in your hand to BURN.", g.pending.options, g.hand, func(u): g.choose(u); refresh())
				"uninstaller_reward":
					var panel := _dim_box("UNINSTALLER", "Choose one.")
					for option in [[0, "DRAW %d" % CardDB.param("UNINSTALLER", "draw")], [1, "GAIN %d VITAE" % CardDB.param("UNINSTALLER", "vitae")]]:
						var b := Button.new()
						b.text = option[1]
						var uid := int(option[0])
						b.pressed.connect(func(): g.choose(uid); refresh())
						panel.add_child(b)
				"field_kit": _overlay_options("FIELD KIT", "Choose a PROGRAM from your draw pile.", g.pending.options, g.draw_pile, func(u): g.choose(u); refresh())
				"cache": _overlay_options(g.pending.get("title", "DEAD AIR"), g.pending.get("description", "Choose a card to CACHE: it stays in your hand at the end of your turn."), g.pending.options, g.hand, func(u): g.choose(u); refresh())
		"DEEPER": _overlay_deeper()
		"PAYLOAD": _overlay_payload()
		"REWARD": _overlay_reward()
		"SAFEHOUSE", "DEAD_DROP": _overlay_safehouse()
		"SLICE_DONE": _overlay_end("SLICE COMPLETE", "You made it through HALCYON's first rows.\nVITAE %d · CRED %d · TRACE %d · deck %d cards" % [g.vitae, g.cred, g.trace, g.run_deck.size()])

func _confirm_end_run() -> void:
	if responding or spinning:
		return
	confirming_end = true
	refresh()

func _end_run() -> void:
	confirming_end = false
	g.abandon()
	refresh()


func _dim_box(title: String, sub: String, w: float = 900, shade := Color(0, 0, 0, 0.72)) -> VBoxContainer:
	var dim := ColorRect.new()
	dim.color = shade
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(dim)
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = PANEL
	sb.border_color = Color("#3a4558")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(22)
	pc.add_theme_stylebox_override("panel", sb)
	pc.custom_minimum_size = Vector2(w, 0)
	pc.position = Vector2((1600 - w) / 2.0, 150)
	overlay.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	pc.add_child(v)
	if title != "":
		v.add_child(_lbl(title, 26, TEXT))
	if sub != "":
		var s := _lbl(sub, 14, DIM)
		s.autowrap_mode = TextServer.AUTOWRAP_WORD
		v.add_child(s)
	return v

func _overlay_map() -> void:
	var v := _dim_box("HALCYON NETWORK", "Choose your next Node. Icons show what probably lies ahead. Row %d of %d." % [g.row + 2, IceDB.MAP.size()], 1200)
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 24)
	v.add_child(cols)
	for r in IceDB.MAP.size():
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 10)
		col.add_child(_lbl("ROW %d" % (r + 1), 12, DIM))
		for idx in IceDB.MAP[r].size():
			var n: Dictionary = IceDB.MAP[r][idx]
			var b := Button.new()
			b.custom_minimum_size = Vector2(250, 64)
			var layers := ""
			if n.kind == "ICE":
				layers = "  ·  %d layer%s" % [n.layers.size(), "" if n.layers.size() == 1 else "s"]
			b.text = "%s%s" % [n.name, layers]
			b.icon = null
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			for st in ["normal", "hover", "pressed", "disabled", "focus"]:
				var sb0: StyleBox = b.get_theme_stylebox(st).duplicate()
				sb0.content_margin_left = 40
				b.add_theme_stylebox_override(st, sb0)
			var ic := RIcon.make("SAFEHOUSE" if n.kind == "SAFEHOUSE" else "ICE", 22, RIcon.COL.SHIELD if n.kind == "SAFEHOUSE" else RIcon.COL.HALCYON)
			ic.position = Vector2(8, 21)
			b.add_child(ic)
			var visited: bool = g.path.has(n.id)
			b.disabled = not (r == g.row + 1 and g.available.has(idx))
			if visited:
				b.text += "  ✓"
			if n.kind == "ICE":
				var names := []
				for L in n.layers:
					names.append(" + ".join(L.ice.map(func(x): return IceDB.def(x).name)))
				b.tooltip_text = "\n".join(names)
			b.pressed.connect(func(): g.enter_node(idx); refresh())
			col.add_child(b)
		cols.add_child(col)

func _overlay_options(title: String, sub: String, uids: Array, source: Array, on_pick: Callable, alt_text: String = "", on_alt: Callable = Callable()) -> void:
	var v := _dim_box(title, sub, 1200)
	var row := HBoxContainer.new()
	row.name = "ChoiceCardRow"
	row.add_theme_constant_override("separation", 10)
	var scroll := ScrollContainer.new()
	scroll.name = "ChoiceCardScroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.custom_minimum_size = Vector2(1100, 300)
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	var padding := MarginContainer.new()
	padding.add_theme_constant_override("margin_top",14)
	padding.add_theme_constant_override("margin_bottom",14)
	padding.add_theme_constant_override("margin_left",12)
	padding.add_theme_constant_override("margin_right",12)
	scroll.add_child(padding)
	padding.add_child(row)
	for u in uids:
		var c := {}
		for x in source:
			if x.uid == u:
				c = x
		if c.is_empty():
			continue
		var cv := _app_card(String(c.id), int(u), 1.2)   # CARD-TEMPLATE-001
		cv.name = "ChoiceCard_%d" % int(u)
		var pick_uid: int = u
		cv.pressed.connect(func(_u): card_inspector.clear(); on_pick.call(pick_uid))
		row.add_child(cv)
	if alt_text != "":
		var b := Button.new()
		b.text = alt_text
		b.pressed.connect(on_alt)
		v.add_child(b)

func _overlay_deeper() -> void:
	var nxt: Dictionary = g.node.layers[g.layer + 1]
	var names: Array = nxt.ice.map(func(x): return IceDB.def(x).name)
	var v := _dim_box("BREACHED · LAYER %d of %d" % [g.layer + 1, g.node.layers.size()],
		("%s\n" % breach_payout_line() if breach_payout_line() != "" else "") + "BREACH the final layer to earn this Node's card reward. Leave now to keep banked CRED, but forfeit the card and completion rewards. Next layer: %s · reserve %d." % [" + ".join(names), nxt.reserve], 900)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	var a := Button.new()
	a.text = "GO DEEPER"
	a.custom_minimum_size = Vector2(240, 56)
	a.pressed.connect(func(): g.go_deeper(); refresh())
	var b := Button.new()
	b.text = "LEAVE · NO CARD REWARD"
	b.name = "LeaveNodeEarly"
	b.custom_minimum_size = Vector2(240, 56)
	b.pressed.connect(func(): g.leave_node(); refresh())
	h.add_child(a)
	h.add_child(b)
	v.add_child(h)
	v.add_child(_lbl("VITAE %d · TRACE %d / 40 · CRED %d" % [g.vitae, g.trace, g.cred], 14, DIM))

## HEARTH-001 (Core Rules §10.2): the Central Node's payload, an encrypted data core: choose 1 of 3 Ghostware, active at once.
func _overlay_payload() -> void:
	var payout := breach_payout_line()
	var v := _dim_box("PAYLOAD · ENCRYPTED DATA CORE", "Choose 1 Ghostware. It is active at once, for the rest of the run.\n" + g.reward_note + ("\n" + payout if payout != "" else ""), 1100)
	var row := HBoxContainer.new(); row.name = "PayloadRow"
	row.add_theme_constant_override("separation", 18)
	v.add_child(row)
	for id in g.payload_options:
		var d: Dictionary = CardDB.GHOSTWARE[id]
		var col := VBoxContainer.new(); col.custom_minimum_size = Vector2(320, 0)
		row.add_child(col)
		var art := "res://assets/concept/ghostware/GW_%s.png" % id
		var t := TextureRect.new(); t.custom_minimum_size = Vector2(120, 120)   # the same box with or without art, so columns align
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if ResourceLoader.exists(art): t.texture = load(art)
		col.add_child(t)
		col.add_child(_lbl(String(d.name), 20, Color("#ffd27a")))
		col.add_child(_lbl(("%s GHOSTWARE" % String(d.get("set", ""))) if String(d.get("set", "")) != "GENERAL" else "GENERAL GHOSTWARE", 12, DIM))
		var txt := _lbl(String(d.get("text", "")), 13, TEXT); txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; txt.custom_minimum_size = Vector2(300, 0)
		col.add_child(txt)
		var b := Button.new(); b.name = "Payload_" + String(id); b.text = "TAKE"; b.custom_minimum_size = Vector2(200, 48)
		var gid: String = id
		b.pressed.connect(func(): g.choose_payload(gid); refresh())
		col.add_child(b)
	v.add_child(_lbl("VITAE %d / %d · TRACE %d · CRED %d" % [g.vitae, g.max_vitae, g.trace, g.cred], 14, DIM))

func _overlay_reward() -> void:
	var odds := g.reward_odds(g.layers_cleared)
	var sub := "Choose 1 card to add to your deck, or skip. Odds after %d layer%s (common / uncommon / rare): %s." % [g.layers_cleared, "" if g.layers_cleared == 1 else "s", "%d / %d / %d" % odds]
	# PT23-FB-001 (designer 2026-12-02): with no cards on offer, say why instead of "Choose 1 card".
	if g.reward_options.is_empty():
		if g.ghostware.has("ONE_TRICK") and g.footprint() >= g.footprint_cap() - 4:
			sub = "No cards offered: ONE-TRICK stops your deck growing past %d cards (it has %d). DECOMPILE a card or skip." % [g.footprint_cap() - 4, g.footprint()]
		else:
			sub = "No cards offered this time. DECOMPILE a card or skip."
	if g.reward_note != "":
		sub += "\n" + g.reward_note
	if breach_payout_line() != "":
		sub += "\n" + breach_payout_line()
	var v := _dim_box("CARD REWARD", sub, 900 if g.reward_options.size() <= 3 else 1200)   # GHOST-BUILD-002: LUCKY STRIKE's 4th card
	if g.reward_cap != "":
		# CAPS-002/CAPS-004: the Node's CAP when one is given (random, rarity weighted): the vial and its effect.
		var cap_row := HBoxContainer.new()
		cap_row.name = "RewardCap"
		cap_row.add_theme_constant_override("separation", 12)
		var vial_path := "res://assets/architecture_v2/caps/%s.png" % g.reward_cap
		if ResourceLoader.exists(vial_path):
			var vial := TextureRect.new()
			vial.texture = load(vial_path)
			vial.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			vial.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			vial.custom_minimum_size = Vector2(30, 90)
			cap_row.add_child(vial)
		var cap_text := VBoxContainer.new()
		cap_text.alignment = BoxContainer.ALIGNMENT_CENTER
		cap_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cap_text.add_child(_lbl(("CAP OFFERED (rack full): " if g.cap_offer != "" else "CAP ADDED: ") + String(CardDB.CAPS[g.reward_cap].name), 18, Color("#ffd27a")))
		# PT17-FB-001 (designer 2026-11-30): a long CAP effect (JACK OUT) wraps inside the dialog instead of widening it
		# past the screen edge.
		var cap_effect := _lbl(String(CardDB.CAPS[g.reward_cap].text) + "  Single use, 0 BW, any time in your turn.", 13, TEXT)
		cap_effect.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cap_effect.custom_minimum_size = Vector2(780, 0)
		cap_text.add_child(cap_effect)
		cap_row.add_child(cap_text)
		v.add_child(cap_row)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	v.add_child(row)
	# CAPS-002: a rewarded CAP with the rack full waits here: the Uplink's CAP RACK FULL window, over the reward.
	if g.cap_offer != "":
		var shade := ColorRect.new(); shade.name = "CapRackShade"; shade.color = Color(0, 0, 0, 0.55)
		shade.set_anchors_preset(Control.PRESET_FULL_RECT); shade.mouse_filter = Control.MOUSE_FILTER_STOP
		overlay.add_child(shade)
		var win := UplinkRoom.cap_rack_full_window(g.cap_offer, g.caps, func(uid: int): g.take_cap_offer(uid); refresh(),
			func(): g.take_cap_offer(-1); refresh(), "LEAVE IT")
		overlay.add_child(win)
		win.reset_size()
		win.position = (overlay.size - win.get_combined_minimum_size()) / 2.0
	for id in g.reward_options:
		var offer := VBoxContainer.new()
		row.add_child(offer)
		offer.add_child(_lbl(" · ".join(CardDB.roles(id)), 12, TEXT))
		offer.add_child(_lbl("Draw this encounter: %.0f%%" % g.draw_chance(id, 1, 1), 11, DIM))
		# CARD-TEMPLATE-001: the encounter's card template; hover opens the shared inspector beside the card.
		# PT14-FB-001 (1): no tooltip; the key-card estimates sit under the card, in the offer column.
		var cv := _app_card(id, -1, 1.3)
		cv.name = "RewardCard_" + String(id)
		var key_note := []
		for key in g.run_deck:
			if CardDB.def(key.id).has("pick"):
				var before := g.draw_chance(key.id)
				var after := g.draw_chance(key.id, 1, 1 if key.id == id else 0)
				if roundi(before) != roundi(after): key_note.append("%s %.0f%% → %.0f%%" % [CardDB.def(key.id).name, before, after])
		var cid: String = id
		cv.pressed.connect(func(_u):
			card_inspector.clear()
			g.choose_reward(cid)
			refresh())
		var carrier := MarginContainer.new(); carrier.add_theme_constant_override("margin_top",14); carrier.add_theme_constant_override("margin_bottom",14); carrier.add_theme_constant_override("margin_left",12); carrier.add_theme_constant_override("margin_right",12); carrier.add_child(cv); offer.add_child(carrier)
		if not key_note.is_empty():
			var kn := _lbl("Key cards: " + "; ".join(key_note), 11, DIM)
			kn.autowrap_mode = TextServer.AUTOWRAP_WORD; kn.custom_minimum_size = Vector2(190, 0)
			offer.add_child(kn)
	var pruning := Button.new()
	pruning.text = "DECOMPILE · remove a deck card instead"
	pruning.pressed.connect(func(): g.begin_decompile(); refresh())
	v.add_child(pruning)
	v.add_child(_lbl(g.coverage_text(), 12, DIM))
	var b := Button.new()
	b.text = "Skip (a thin deck is a happy deck)"
	b.pressed.connect(func(): g.choose_reward(""); refresh())
	v.add_child(b)

func _overlay_safehouse() -> void:
	var v := _dim_box("DEAD DROP" if g.phase == "DEAD_DROP" else "SAFEHOUSE", "Choose one. VITAE %d / %d." % [g.vitae, g.max_vitae], 700)
	var a := Button.new()
	a.text = "Heal %d VITAE" % g.safehouse_heal_amount()
	a.custom_minimum_size = Vector2(0, 52)
	a.pressed.connect(func(): g.safehouse_heal(); refresh())
	v.add_child(a)
	if not Game.CORE_LOOP:   # STRIP-001: no COMPILE in the core-loop build (card removal is DECOMPILE on the reward screen)
		var b := Button.new()
		b.text = "COMPILE two different SCRIPTs sharing a tag (instead of healing)"
		b.pressed.connect(func(): compile_open = true; compile_first = -1; refresh())
		v.add_child(b)
	v.add_child(_carbon_button())

func _overlay_select() -> void:
	# STRIP-001 offered the Generalist only; RIOT-SELECT-001 and ECHO-SELECT-001 (designer 2026-11-29) add RIOT and ECHO.
	var roster: Array = ["GENERALIST", "ECHO", "RIOT"] if Game.CORE_LOOP else ["GENERALIST", "ECHO", "RIOT", "VECTOR"]
	# ECHO-SELECT-001: three or more portraits beside the settings column need a wider dialog and narrower cards.
	var card_w := 320 if roster.size() <= 2 else 280
	var v := _dim_box("CHOOSE YOUR RUSTLER", "Same stats for all: 30 VITAE, 50 CRED, 4 BW, DRAW 6, 4 RAM. They differ by deck and ORIGIN Ghostware.", 1360 if roster.size() <= 2 else 1500)
	v.add_child(_lbl("HALCYON PLAYTEST 25 · CORE LOOP · " + str(ProjectSettings.get_setting("application/config/version", "")), 12, DIM))
	# PT14-FB-001 (2): settings (and the ad that knows you) in a column beside the Rustler portraits, not stacked
	# above and below them: with an ad the stacked screen ran past the bottom of the window.
	var body := HBoxContainer.new(); body.name = "SelectBody"
	body.add_theme_constant_override("separation", 24)
	v.add_child(body)
	var settings := VBoxContainer.new(); settings.name = "Settings"
	settings.add_theme_constant_override("separation", 12)
	settings.custom_minimum_size = Vector2(560, 0)
	body.add_child(settings)
	var option := CheckBox.new()
	option.text = "Optional GHOST first-turn +1 DRAW (DSY-001b)"
	option.button_pressed = g.ghost_draw_enabled
	option.toggled.connect(func(on): g.ghost_draw_enabled = on)
	settings.add_child(option)
	var motion_option := CheckBox.new()
	motion_option.text = "Reduced motion"
	motion_option.button_pressed = reduced_motion
	motion_option.toggled.connect(set_reduced_motion)
	settings.add_child(motion_option)
	var ads := CheckBox.new()
	ads.text = "Ads that know you"
	ads.button_pressed = personalized_ads
	ads.toggled.connect(func(on):
		personalized_ads = on
		profile.reset(g)
		_save_flags())
	settings.add_child(ads)
	var reset_ads := Button.new()
	reset_ads.text = "Clear ad history"
	reset_ads.pressed.connect(func():
		if LocalRecord.erase(PlayProfile.PATH):
			profile.reset(g)
			reset_ads.text = "Ad history cleared")
	var record_options := HBoxContainer.new()
	record_options.add_child(reset_ads)
	record_options.add_child(_carbon_button("DEAD DROP · "))
	var clear_carbon := Button.new()
	clear_carbon.text = "Clear lost Rustler record"
	clear_carbon.pressed.connect(func():
		if LocalRecord.erase(CarbonRecord.PATH):
			clear_carbon.text = "Lost Rustler record cleared")
	record_options.add_child(clear_carbon)
	settings.add_child(record_options)
	# AUDIO-PLAYTEST-001: three separate channels (Music, Sound effects, NUL/REM voice), each a volume and a mute.
	settings.add_child(_audio_row("Music", "Music", music_volume, music_muted, "Mute music", func(v, m): set_music(v, m)))
	settings.add_child(_audio_row("Sound effects", "Sfx", sfx_volume, sfx_muted, "Mute effects", func(v, m): set_sfx(v, m)))
	settings.add_child(_audio_row("NUL/REM voice", "Voice", voice_volume, not voice_on, "Mute voice", func(v, m): set_voice(v, not m)))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	body.add_child(row)
	for who in roster:
		var r: Dictionary = CardDB.RUSTLERS[who]
		var b := Button.new()
		b.custom_minimum_size = Vector2(card_w, 300)
		b.clip_text = false
		var col := VBoxContainer.new()
		col.set_anchors_preset(Control.PRESET_FULL_RECT)
		col.offset_left = 16
		col.offset_right = -16
		col.offset_top = 14
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_theme_constant_override("separation", 8)
		col.add_child(_lbl(r.name, 22, RUSTLER_COL[who]))
		col.add_child(_lbl("★".repeat(r.difficulty) + "☆".repeat(3 - r.difficulty), 14, DIM))
		for txt in ["\"%s\"" % r.quote, r.style]:
			var l := _lbl(txt, 13, TEXT if txt == r.style else DIM)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD
			l.custom_minimum_size = Vector2(card_w - 34, 0)
			col.add_child(l)
		col.add_child(_lbl("ORIGIN · " + r.origin, 13, RIcon.COL.NULREM))
		var ot := _lbl(r.origin_text, 12, Color("#a8d8b9"))
		ot.autowrap_mode = TextServer.AUTOWRAP_WORD
		ot.custom_minimum_size = Vector2(card_w - 34, 0)
		col.add_child(ot)
		for c in col.get_children():
			c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		# RUSTLER-SELECT-001: with the designer's portrait, the card is the picture. The name, stars,
		# quote, style and ORIGIN appear on an opaque panel while the card is hovered or focused.
		var portrait_path := "res://assets/concept/rustlers/RUSTLER_%s.png" % who
		if ResourceLoader.exists(portrait_path):
			b.custom_minimum_size = Vector2(card_w, 400)
			var portrait := TextureRect.new()
			portrait.name = "Portrait"
			portrait.texture = load(portrait_path)
			portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(portrait)
			portrait.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			portrait.offset_left = 8; portrait.offset_top = 8; portrait.offset_right = -8; portrait.offset_bottom = -8
			var info := PanelContainer.new()
			info.name = "RustlerInfo"
			var bg := StyleBoxFlat.new()
			bg.bg_color = Color(0.03, 0.04, 0.06, 1.0)
			bg.set_content_margin_all(0)
			info.add_theme_stylebox_override("panel", bg)
			info.mouse_filter = Control.MOUSE_FILTER_IGNORE
			info.visible = false
			b.add_child(info)
			info.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			col.set_anchors_preset(Control.PRESET_TOP_LEFT)
			var pad := MarginContainer.new()
			pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
			for side in ["left", "right", "top", "bottom"]:
				pad.add_theme_constant_override("margin_" + side, 16)
			pad.add_child(col)
			info.add_child(pad)
			var show_info := func(on: bool) -> void: info.visible = on
			b.mouse_entered.connect(show_info.bind(true))
			b.mouse_exited.connect(func(): info.visible = b.has_focus())
			b.focus_entered.connect(show_info.bind(true))
			b.focus_exited.connect(show_info.bind(false))
		else:
			b.add_child(col)
		var w: String = who
		b.pressed.connect(func(): _show_newsreel(w))
		row.add_child(b)
	_add_profile_ad(settings)

func _carbon_button(prefix: String = "") -> Button:
	var button := Button.new()
	button.text = prefix + ArchCopy.pool("carbon_title", "", true)[0].text
	button.pressed.connect(func():
		carbon_open = true
		refresh())
	return button

func _overlay_relocation() -> void:
	var skin := FriendlyLook.skin(defeat_entry.corp)
	var room := EmptyWorkstation.new()
	room.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(room)
	room.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	room.resized.connect(room.queue_redraw)
	var desk := _dim_box("", "", 810, Color.TRANSPARENT)
	var panel := desk.get_parent() as PanelContainer
	panel.add_theme_stylebox_override("panel", FriendlyLook.style(skin.plaque_ground, skin.plaque_accent, 2, skin.radius))
	var margins := panel.get_theme_stylebox("panel") as StyleBoxFlat
	margins.set_content_margin_all(30)
	var copy := FriendlyLook.label(CarbonRecord.relocation(defeat_entry), 38, skin.plaque_ink, skin.display_font)
	copy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desk.add_child(copy)
	desk.add_child(FriendlyLook.label(defeat_entry.island, 24, skin.plaque_ink, skin.font))
	var programme: String = ArchCopy.pool("programme", defeat_entry.corp)[0].text
	desk.add_child(FriendlyLook.label(programme, 15, skin.plaque_ink, skin.font))
	desk.add_child(_carbon_button())

func _overlay_carbon() -> void:
	var page := _dim_box("", "", 810)
	var holder := page.get_parent() as PanelContainer
	var generation := 2 if g.phase == "DEAD" else 4
	var style := FriendlyLook.style(Color.TRANSPARENT)
	style.content_margin_left = 58
	style.content_margin_right = 48
	style.content_margin_top = 36
	style.content_margin_bottom = 46
	holder.add_theme_stylebox_override("panel", style)
	var sheet := SamizinePaper.new(generation)
	overlay.add_child(sheet)
	overlay.move_child(sheet, holder.get_index())
	sheet.position = holder.position
	holder.resized.connect(func(): sheet.size = holder.size)
	sheet.size = holder.size
	if g.phase != "DEAD":
		page.add_child(FriendlyLook.label("DEAD DROP", 14, SamizinePaper.CARBON))
	page.add_child(SamizinePaper.masthead(ArchCopy.pool("carbon_title", "", true)[0].text))
	var records := [defeat_entry] if g.phase == "DEAD" else CarbonRecord.entries()
	if records.is_empty():
		page.add_child(FriendlyLook.label("No entries.", 20, SamizinePaper.CARBON, SamizinePaper.TYPEWRITER))
	else:
		var scroll := ScrollContainer.new()
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.custom_minimum_size.y = 136 if g.phase == "DEAD" else 390
		page.add_child(scroll)
		var list := VBoxContainer.new()
		list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		list.add_theme_constant_override("separation", 16)
		scroll.add_child(list)
		var correction: String = ArchCopy.pool("carbon_correction")[0].text
		for item in records:
			var header := FriendlyLook.label("ISSUE %03d · %s" % [item.issue, item.rustler], 15, SamizinePaper.DITTO, SamizinePaper.STENCIL)
			list.add_child(header)
			var entry := RichTextLabel.new()
			entry.fit_content = true
			entry.scroll_active = false
			entry.add_theme_font_override("normal_font", SamizinePaper.TYPEWRITER)
			entry.add_theme_font_size_override("normal_font_size", 21)
			entry.add_theme_color_override("default_color", SamizinePaper.CARBON)
			entry.add_text("%s · %s · %s\nTaken to " % [item.date, item.corp, item.node])
			entry.push_strikethrough()
			entry.add_text(item.island)
			entry.pop()
			entry.push_font(SamizinePaper.MARKER_FONT)
			entry.push_color(SamizinePaper.MARKER)
			entry.add_text("  " + correction + ".")
			entry.pop_all()
			list.add_child(entry)
	page.add_child(FriendlyLook.label("COPY %d OF 5 · READ IT, COPY IT, PASS IT ON" % generation, 14, SamizinePaper.DITTO, SamizinePaper.STENCIL))
	if g.phase == "DEAD":
		page.add_child(FriendlyLook.button("NEW RUN", _new_run, FriendlyLook.TONER, FriendlyLook.PAPER))
	else:
		page.add_child(FriendlyLook.button("BACK", func(): carbon_open = false; refresh(), FriendlyLook.TONER, FriendlyLook.PAPER))

func open_punches() -> void:
	punch_open = true
	refresh()

func _overlay_punches() -> void:
	var page := _dim_box("", "", 820)
	page.add_child(FriendlyLook.label("%d/3" % g.punch_cards.size(), 26, TEXT))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	page.add_child(row)
	for corp in SignalCards.ORDER:
		var card := PunchStock.new([corp] if g.punch_cards.has(corp) else [])
		card.custom_minimum_size = Vector2(240, 128)
		row.add_child(card)
	if g.punch_cards.size() > 1:
		var stack := PunchStock.new(g.punch_cards, false)
		stack.custom_minimum_size = Vector2(240, 128)
		stack.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		page.add_child(stack)
	page.add_child(FriendlyLook.button("BACK", func(): punch_open = false; refresh()))

func _show_newsreel(who: String) -> void:
	var reel := AdpCopy.pick("newsreel", friendly_skin.corporation, newsreel_index)
	newsreel_index += 1
	if reel.is_empty():
		_start_as(who)
		return
	_clear(overlay)
	var v := _dim_box("", "", 840)
	var title := FriendlyLook.label(reel.title, 38, TEXT, friendly_skin.display_font)
	v.add_child(title)
	var narration := FriendlyLook.label(reel.text, 21, TEXT, friendly_skin.font)
	narration.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(narration)
	_add_profile_ad(v)
	v.add_child(FriendlyLook.button("CONTINUE", func(): _start_as(who)))

func _add_profile_ad(column: VBoxContainer) -> void:
	var ad := PlayProfile.ad(friendly_skin.corporation, personalized_ads)
	if ad.is_empty(): return
	column.add_child(FriendlyLook.label(ad.title, 28, TEXT, friendly_skin.display_font))
	var text := FriendlyLook.label(ad.text, 17, TEXT, friendly_skin.font)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(text)

func _overlay_end(title: String, sub: String) -> void:
	var v := _dim_box(title, sub, 700)
	_add_profile_ad(v)
	var b := Button.new()
	b.text = "New run"
	b.custom_minimum_size = Vector2(0, 52)
	b.pressed.connect(_new_run)
	v.add_child(b)

# =====================================================================
# small helpers
# =====================================================================

func _panel(pos: Vector2, sz: Vector2, col: Color, border: Color = Color("#232b38")) -> Panel:
	var p := Panel.new()
	p.position = pos
	p.size = sz
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.border_color = border
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	p.add_theme_stylebox_override("panel", sb)
	add_child(p)
	return p

func _lbl(text: String, size_px: int = 15, col: Color = TEXT, bg: Color = Color(0, 0, 0, 0)) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size_px)
	l.add_theme_color_override("font_color", col)
	if bg.a > 0:
		var sb := StyleBoxFlat.new()
		sb.bg_color = bg
		sb.set_corner_radius_all(3)
		l.add_theme_stylebox_override("normal", sb)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _stat(icon: String, text: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_child(RIcon.make(icon, 22))
	h.add_child(_lbl(" " + icon + " " + text, 15, RIcon.COL.get(icon, TEXT)))
	return h

func _clear(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()

class TraceBar extends Control:
	## TRACE meter with the 20 warning mark and the 40 strike mark (Core Rules §7).
	var value := 0
	func _draw() -> void:
		var w := size.x
		var h := size.y
		draw_rect(Rect2(0, 0, w, h), Color("#1d2430"))
		var col := Color("#ffb020") if value < 20 else Color("#ff7a20")
		draw_rect(Rect2(0, 0, w * clamp(value / 40.0, 0.0, 1.0), h), col)
		draw_line(Vector2(w / 2, -2), Vector2(w / 2, h + 2), Color("#e6ebf2"), 2)
		draw_rect(Rect2(0, 0, w, h), Color("#5b4a2a"), false, 1)

func _overlay_deck(removing: bool) -> void:
	var v := _dim_box("DECOMPILE" if removing else "DECK ANALYSIS", "FOOTPRINT %d / %d · %s\n%s\nTag density: %s" % [g.footprint(), g.footprint_cap(), g.footprint_band(), g.coverage_text(), str(g.tag_density())], 1100)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(1000, 400)
	v.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	for card in g.run_deck:
		var b := Button.new()
		b.text = "%s · Draw chance this encounter: %.0f%%" % [CardDB.def(card.id).name, g.draw_chance(card.id)]
		if removing:
			var why := g.can_decompile(card.uid)
			b.disabled = not why.ok
			b.tooltip_text = why.reason
			b.pressed.connect(func(): g.decompile(card.uid); refresh())
		else:
			b.pressed.connect(func(): _show_inspect(card.id, true, card.uid))
		list.add_child(b)
	var close := Button.new()
	close.text = "Back"
	close.pressed.connect(func():
		deck_open = false
		if removing: g.phase = "REWARD"
		refresh())
	v.add_child(close)

func _overlay_compile() -> void:
	var opts: Array = g.run_deck.filter(func(c): return CardDB.def(c.id).type == "SCRIPT" and not CardDB.def(c.id).has("compiled") and (compile_first == -1 or g.can_compile(compile_first, c.uid))).map(func(c): return c.uid)
	_overlay_options("COMPILE", "Choose the first effect." if compile_first == -1 else "Choose the second effect. Order is final; compiled cards cannot be compiled or fused again.", opts, g.run_deck, func(uid):
		if compile_first == -1: compile_first = uid
		else:
			g.compile_cards(compile_first, uid)
			compile_open = false
		refresh(), "Cancel", func(): compile_open = false; refresh())

func _detect_tumbles() -> void:
	tumble.clear()
	var current := []
	for i in g.enc.get("ice", []).size():
		var ice: Dictionary = g.enc.ice[i]
		if g.ice_definition(ice).type != "TUMBLER": continue
		var showing := g.active_subs(i)
		for prior in previous_slots:
			if is_same(prior.ice, ice) and prior.subs != showing and prior.subs.any(func(s): return ice.broken[s]):
				tumble[i] = prior.subs
		current.append({"ice": ice, "subs": showing.duplicate()})
	previous_slots = current

func _tumble_reel(i: int, slot: int, sub: int, final_row: Control) -> Control:
	var frame := _reel(final_row, null, slot, false)
	if not tumble.has(i) or reduced_motion: return frame
	var prior: Array = tumble[i]
	var old_slot: int = prior.find(sub) if sub >= 0 else -1
	if old_slot == slot: return frame
	var holder: Control = frame.get_child(0)
	final_row.modulate.a = 0.0
	var window := Control.new()
	window.name = "TumbleMotion"
	window.mouse_filter = Control.MOUSE_FILTER_IGNORE
	window.clip_contents = true
	holder.add_child(window)
	if slot < prior.size() and g.enc.ice[i].broken[prior[slot]]:
		var removed := _sub_row(i, prior[slot], g.ice_definition(g.enc.ice[i]).subs[prior[slot]], true, "BROKEN")
		removed.mouse_filter = Control.MOUSE_FILTER_IGNORE
		window.add_child(removed)
		var drop := removed.create_tween().set_parallel(true)
		drop.tween_property(removed, "position:y", float(REEL_H), 0.28)
		drop.tween_property(removed, "modulate:a", 0.0, 0.28)
	var arriving: Control = final_row.duplicate()
	arriving.modulate.a = 1.0
	arriving.mouse_filter = Control.MOUSE_FILTER_IGNORE
	window.add_child(arriving)
	arriving.position.y = float(REEL_H * (old_slot - slot)) if old_slot >= 0 else -float(REEL_H)
	var slide := arriving.create_tween()
	slide.tween_property(arriving, "position:y", 0.0, 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	slide.tween_callback(func(): final_row.modulate.a = 1.0; window.queue_free())
	return frame

func _install_friendly() -> void:
	for child in get_children():
		# PT25-FB-001 (5, 11): the hover panel and the BUILD tag are not legacy widgets. The panel used to be in this list,
		# so every refresh off the encounter screen made it visible again with its last card (TASER over SAFEHOUSE, a
		# panel on the Rustler select screen); it shows and hides itself.
		if child is Control and child not in [overlay, inspect, blocker, card_inspector, build_tag]: legacy_widgets.append(child)
	friendly = FriendlyEncounter.new()
	friendly.ui = self
	friendly.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(friendly)
	move_child(friendly, blocker.get_index())
	if use_v2:
		v2 = load("res://scenes/architecture_v2/IceEncounterSandbox.tscn").instantiate()
		v2.embedded = true
		v2.nr_voice = voice   # one voice channel: NUL/REM never talks over itself across screens
		v2.name = "EncounterV2"
		v2.visible = false
		add_child(v2)
		move_child(v2, blocker.get_index())
		v2.app_phase_changed.connect(func(_p): if not _v2_refreshing: refresh())
		v2.voice_toggled.connect(func(on): voice_on = on; AudioMix.set_channel(AudioMix.VOICE, voice_volume, not on); _update_voice_btn())
		v2.end_run_requested.connect(_confirm_end_run)   # ARCH-V2-008b
	move_child(inspect, get_child_count() - 1)

func set_reduced_motion(value: bool) -> void:
	reduced_motion = value
	if v2: v2.reduced_motion = value
	if value and tween:
		tween.kill()
		nr_text.visible_ratio = 1.0
	_save_flags()
	refresh()


func set_music(level: float, muted: bool) -> void:
	music_volume = level
	music_muted = muted
	friendly.music.set_level(level, muted)
	if v2 and v2.music: v2.music.set_level(level, muted)
	if node_music: node_music.set_level(level, muted)
	_save_flags()

## AUDIO-PLAYTEST-001: Sound effects (effects, alarms, reveal cues) volume and mute, saved with the other flags.
func set_sfx(level: float, muted: bool) -> void:
	sfx_volume = clampf(level, 0.0, 1.0)
	sfx_muted = muted
	AudioMix.set_channel(AudioMix.SFX, sfx_volume, sfx_muted)
	_save_flags()

## AUDIO-PLAYTEST-001: NUL/REM voice volume; `on` is the same switch as the VOICE ON / MUTED button.
func set_voice(level: float, on: bool) -> void:
	voice_volume = clampf(level, 0.0, 1.0)
	if on != voice_on: _toggle_voice()
	AudioMix.set_channel(AudioMix.VOICE, voice_volume, not voice_on)
	_save_flags()

## One settings row: label, 0..1 slider and a mute box. `apply` gets (level, muted).
func _audio_row(label: String, id: String, level: float, muted: bool, mute_text: String, apply: Callable) -> HBoxContainer:
	var row := HBoxContainer.new(); row.name = id + "Row"
	var l := _lbl(label, 15, TEXT); l.custom_minimum_size.x = 150
	row.add_child(l)
	var slider := HSlider.new(); slider.name = id + "Volume"
	slider.max_value = 1.0; slider.step = 0.01; slider.value = level
	slider.custom_minimum_size.x = 180
	slider.tooltip_text = label
	row.add_child(slider)
	var box := CheckBox.new(); box.name = "Mute" + id
	box.text = mute_text; box.button_pressed = muted
	row.add_child(box)
	slider.value_changed.connect(func(v): apply.call(v, box.button_pressed))
	box.toggled.connect(func(on): apply.call(slider.value, on))
	return row
