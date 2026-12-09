class_name EncounterScreen
extends Control
## The encounter screen in the approved look (MOCKUP-002d).
##
## A presentation layer only. It is handed a snapshot dictionary (today a
## fixture; later the rules module's state) and draws it. It never decides a
## rule, never computes a forecast, and never reads or writes game data: the
## numbers it shows are the numbers it is given. That is what keeps the look
## cheap to build before the rules freeze (AGENTS.md §1a, condition 1).

const FIXTURE := "res://fixtures/encounter_row4_turn4.json"

var snapshot: Dictionary = {}
var _toggle_pulp: UIButton
var _toggle_trace: UIButton
var _hand: Array[CardView] = []


static func load_snapshot(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	return parsed if parsed is Dictionary else {}


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	if snapshot.is_empty():
		snapshot = load_snapshot(FIXTURE)
	if snapshot.is_empty():
		push_error("EncounterScreen: no snapshot")
		return
	_build()


func _build() -> void:
	var stage := Stage.new()
	stage.size = Vector2(1920, 1080)
	add_child(stage)

	_top_bar()
	_rustler_panel()
	for ice in snapshot["ice"]:
		_ice(ice)
	_bottom_row()
	_hand_row()
	_log_panel()


# --- top bar -----------------------------------------------------------------

func _top_bar() -> void:
	var res: Dictionary = snapshot["resources"]
	var bar := ChamferPanel.new()
	bar.cut_br = false
	bar.glow = 0.0
	bar.fill = Color(0.02, 0.03, 0.045, 0.94)
	bar.edge = Palette.EDGE_DIM
	bar.position = Vector2.ZERO
	bar.size = Vector2(1920, UI.s(54))
	add_child(bar)

	var mark := Glyph.new()
	mark.kind = "mark"
	mark.color = Palette.PULP
	mark.position = UI.v(22, 11)
	mark.size = Vector2(UI.s(38), UI.s(34))
	add_child(mark)
	# The wordmark is art (UI-002); this is its placeholder.
	UI.label(self, "PANOPTICON", Fonts.label(), 26, Palette.TEXT, UI.rect(88, 12, 190, 30))

	# The run: eight stops, the current one lit
	var run: Dictionary = snapshot["run"]
	for i in int(run["stops"]):
		var d := Glyph.new()
		d.kind = "diamond"
		d.line = 2.0
		var now := i + 1 == int(run["current"])
		var done := i + 1 < int(run["current"])
		d.color = Palette.PULP if now else (Palette.TEXT_MUTED if done else Palette.TEXT_DIM)
		d.filled = now or done
		d.position = UI.v(262 + 44 * i, 13)
		d.size = Vector2(UI.s(26), UI.s(28))
		add_child(d)

	_resource(652, "vitae", Palette.VITAE, "VITAE", "%d / %d" % [int(res["vitae"]), int(res["vitae_max"])])

	# TRACE: icon, word, value, and the meter with its marks
	var ti := Glyph.new()
	ti.kind = "trace"
	ti.color = Palette.TRACE
	ti.position = UI.v(897, 9)
	ti.size = Vector2(UI.s(22), UI.s(22))
	add_child(ti)
	UI.label(self, "TRACE", Fonts.label(), 20, Palette.TEXT, UI.rect(926, 6, 70, 26))
	UI.label(self, "%d / %d" % [int(res["trace"]), int(res["trace_max"])], Fonts.number(), 21,
		Palette.TRACE, UI.rect(992, 6, 100, 26))
	var meter := TraceMeter.new()
	meter.value = float(res["trace"])
	meter.cap = float(res["trace_max"])
	meter.marks = res["trace_marks"]
	meter.position = UI.v(897, 36)
	meter.size = Vector2(UI.s(293), UI.s(20))
	add_child(meter)

	_resource(1284, "cred", Palette.CRED, "CRED", str(int(res["cred"])))

	# BW: pips, one per BW this turn
	UI.label(self, "BW", Fonts.label(), 22, Palette.TEXT, UI.rect(1435, 12, 40, 30))
	for i in int(res["bw_max"]):
		var p := Glyph.new()
		p.kind = "bw"
		p.color = Palette.BW if i < int(res["bw"]) else Color(1, 1, 1, 0.22)
		p.position = UI.v(1480 + 30 * i, 15)
		p.size = Vector2(UI.s(24), UI.s(24))
		add_child(p)

	var cog := Glyph.new()
	cog.kind = "settings"
	cog.color = Palette.TEXT_MUTED
	cog.position = UI.v(1616, 10)
	cog.size = Vector2(UI.s(34), UI.s(34))
	add_child(cog)


func _resource(x: float, kind: String, hue: Color, word: String, value: String) -> void:
	var g := Glyph.new()
	g.kind = kind
	g.color = hue
	g.position = UI.v(x, 13)
	g.size = Vector2(UI.s(30), UI.s(28))
	add_child(g)
	var wpx := Fonts.label().get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
	UI.label(self, word, Fonts.label(), 22, Palette.TEXT, UI.rect(x + 36, 11, 90, 30))
	UI.label(self, value, Fonts.number(), 24, hue, Rect2(UI.s(x + 36) + wpx + 10.0, UI.s(11), UI.s(130), UI.s(30)))


# --- the Rustler -------------------------------------------------------------

func _rustler_panel() -> void:
	var frame := ChamferPanel.new()
	frame.position = UI.v(20, 66)
	frame.size = Vector2(UI.s(218), UI.s(442))
	frame.fill = Color(0.02, 0.03, 0.045, 0.78)
	add_child(frame)

	var portrait := ArtSlot.new()
	portrait.asset_id = "RUS-CHR-002"
	portrait.file_name = "rus_chr_002_portrait.png"
	portrait.tone = Color(0.12, 0.07, 0.09)
	portrait.position = UI.v(24, 70)
	portrait.size = Vector2(UI.s(210), UI.s(326))
	add_child(portrait)

	# The name sits on its own plate, never on the art (UI-007)
	var plate := ChamferPanel.new()
	plate.position = UI.v(20, 400)
	plate.size = Vector2(UI.s(218), UI.s(32))
	plate.cut_br = false
	plate.glow = 0.2
	add_child(plate)
	UI.label(plate, String(snapshot["rustler"]["name"]), Fonts.label(), 22, Palette.TEXT,
		Rect2(Vector2.ZERO, plate.size), HORIZONTAL_ALIGNMENT_CENTER)

	# Three Ghostware slots, empty or filled
	var slots: Array = snapshot["rustler"]["ghostware"]
	for i in slots.size():
		var hexg := Glyph.new()
		hexg.kind = "hex"
		hexg.color = Palette.EDGE_DIM
		hexg.line = 2.0
		hexg.position = UI.v(32 + 68 * i, 440)
		hexg.size = Vector2(UI.s(52), UI.s(56))
		add_child(hexg)
		if slots[i] != null:
			hexg.color = Palette.COVER
			var gw := Glyph.new()
			gw.kind = "ghost"
			gw.color = Palette.COVER
			gw.position = UI.v(32 + 68 * i + 8, 450)
			gw.size = Vector2(UI.s(36), UI.s(36))
			add_child(gw)


# --- the ICE -----------------------------------------------------------------

func _ice(d: Dictionary) -> void:
	var plate := IcePlate.new()
	plate.build(d, float(d["w"]))
	plate.position = UI.v(float(d["x"]), float(d["y"]))
	add_child(plate)
	if d.get("targeted", false):
		var r := Glyph.new()
		r.kind = "reticle"
		r.color = Palette.TEXT
		r.line = 1.5
		r.position = UI.v(655, 326)
		r.size = Vector2(UI.s(64), UI.s(64))
		add_child(r)


# --- the row above the hand --------------------------------------------------

func _bottom_row() -> void:
	# COVER readout (the old core's action counter is gone)
	var cover := ChamferPanel.new()
	cover.position = UI.v(540, 614)
	cover.size = Vector2(UI.s(145), UI.s(70))
	cover.edge = Palette.COVER.darkened(0.25)
	add_child(cover)
	var ci := Glyph.new()
	ci.kind = "cover"
	ci.color = Palette.COVER
	ci.position = Vector2(14, UI.s(22))
	ci.size = Vector2(UI.s(24), UI.s(26))
	cover.add_child(ci)
	UI.label(cover, "COVER", Fonts.label(), 24, Palette.COVER, Rect2(46, 0, 100, cover.size.y))
	UI.label(cover, str(int(snapshot["cover"])), Fonts.number_heavy(), 38, Palette.COVER,
		Rect2(cover.size.x - 52, 0, 42, cover.size.y), HORIZONTAL_ALIGNMENT_RIGHT)

	# The forecast, and which number COVER absorbs first
	var fc: Dictionary = snapshot["forecast"]
	var fcp := ChamferPanel.new()
	fcp.position = UI.v(698, 614)
	fcp.size = Vector2(UI.s(435), UI.s(70))
	add_child(fcp)
	var text := "If you end your turn now:\n[b][color=%s]%d PULP[/color][/b] and [b][color=%s]%d TRACE[/color][/b] get through,\n+%d HEAT · DRIP +%d CRED" % [
		UI.hex(Palette.PULP), int(fc["pulp"]), UI.hex(Palette.TRACE), int(fc["trace"]), int(fc["heat"]), int(fc["drip"])]
	var rt := UI.rich(fcp, text, 16, Rect2(14, 3, UI.s(290), UI.s(66)))
	rt.add_theme_constant_override("line_separation", -3)
	_toggle_pulp = _toggle(fcp, "PULP", Palette.PULP, UI.s(301), String(fc["cover_first"]) == "PULP")
	_toggle_trace = _toggle(fcp, "TRACE", Palette.TRACE, UI.s(301) + UI.s(66), String(fc["cover_first"]) == "TRACE")
	_toggle_pulp.pressed.connect(func() -> void: _pick("PULP"))
	_toggle_trace.pressed.connect(func() -> void: _pick("TRACE"))

	# Protocols in play
	var pr := ChamferPanel.new()
	pr.position = UI.v(1147, 614)
	pr.size = Vector2(UI.s(148), UI.s(70))
	add_child(pr)
	var p0: Dictionary = snapshot["protocols"][0]
	var pg := Glyph.new()
	pg.kind = "home"
	pg.color = Palette.TEXT_MUTED
	pg.position = Vector2(14, UI.s(24))
	pg.size = Vector2(UI.s(26), UI.s(24))
	pr.add_child(pg)
	UI.label(pr, String(p0["name"]), Fonts.label(), 19, Palette.TEXT, Rect2(50, 0, pr.size.x - 54, pr.size.y))

	# Piles: draw and discard
	var piles := ChamferPanel.new()
	piles.position = UI.v(1307, 614)
	piles.size = Vector2(UI.s(160), UI.s(70))
	add_child(piles)
	_pile(piles, "draw", int(snapshot["piles"]["draw"]), 0.0)
	_pile(piles, "discard", int(snapshot["piles"]["discard"]), piles.size.x * 0.5)
	var dv := Control.new()
	dv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	piles.add_child(dv)
	dv.draw.connect(func() -> void:
		dv.draw_line(Vector2(piles.size.x * 0.5, 10), Vector2(piles.size.x * 0.5, piles.size.y - 12), Palette.DIVIDER, 1.0))

	# End turn
	var end := UIButton.new()
	end.caption = "End turn"
	end.caption_size = 30
	end.position = UI.v(1482, 614)
	end.size = Vector2(UI.s(165), UI.s(70))
	end.edge = Palette.EDGE
	add_child(end)


func _toggle(parent: Control, word: String, hue: Color, x: float, on: bool) -> UIButton:
	var b := UIButton.new()
	b.caption = word
	b.caption_size = 17
	b.cut_br = false
	b.chamfer = 6.0
	b.edge = hue
	b.position = Vector2(x, UI.s(20))
	b.size = Vector2(UI.s(64), UI.s(30))
	parent.add_child(b)
	b.selected = on
	return b


func _pick(which: String) -> void:
	_toggle_pulp.set_selected(which == "PULP")
	_toggle_trace.set_selected(which == "TRACE")


func _pile(parent: Control, kind: String, n: int, x: float) -> void:
	var g := Glyph.new()
	g.kind = kind
	g.color = Palette.TEXT
	g.position = Vector2(x + 14, UI.s(10))
	g.size = Vector2(UI.s(40), UI.s(36))
	parent.add_child(g)
	UI.label(parent, str(n), Fonts.number(), 21, Palette.TEXT, Rect2(x, UI.s(44), parent.size.x * 0.5, UI.s(24)),
		HORIZONTAL_ALIGNMENT_CENTER)


# --- the hand ----------------------------------------------------------------

func _hand_row() -> void:
	var xs := [295, 502, 708, 914, 1121]
	var cards: Array = snapshot["hand"]
	for i in cards.size():
		var cv := CardView.new()
		cv.build(cards[i])
		cv.position = UI.v(float(xs[i]), 703)
		cv.rest_at(cv.position.y)
		add_child(cv)
		_hand.append(cv)


func _log_panel() -> void:
	var lp := ChamferPanel.new()
	lp.position = UI.v(1362, 703)
	lp.size = Vector2(UI.s(298), UI.s(155))
	lp.cut_br = true
	add_child(lp)
	var lines: Array = snapshot["log"]
	UI.label(lp, "\n\n".join(PackedStringArray(lines)), Fonts.body(), 16, Palette.TEXT,
		Rect2(16, 12, lp.size.x - 32, lp.size.y - 24), HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP, true)
