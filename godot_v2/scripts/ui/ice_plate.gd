class_name IcePlate
extends ChamferPanel
## An ICE's plate: name, LOCK track, MEANER line, this turn's intent, step
## pips, and its subroutine chips (UI-008, ENC-017/018/019, ENC-003...).
##
## Built from a plain dictionary (see fixtures/encounter_row4_turn4.json). It
## shows what it is given and never works out a rule: the numbers come from
## the rules module, through whatever feeds this screen.

var data: Dictionary = {}


func build(d: Dictionary, plate_w: float) -> void:
	data = d
	var subs: Array = d.get("subs", [])
	var h := 138.0
	for sub in subs:
		h += SubChip.height_for(String(sub.get("state", "live"))) / UI.K + 3.0
	h += 8.0
	size = Vector2(UI.s(plate_w), UI.s(h))
	edge = Palette.EDGE
	cut_br = true

	var w := plate_w
	UI.label(self, String(d["name"]), Fonts.label(), 26, Palette.TEXT, UI.rect(14, 6, w - 28, 30))

	# LOCK n / max, then the track
	UI.label(self, "LOCK", Fonts.label(), 17, Palette.TEXT_MUTED, UI.rect(14, 38, 46, 26))
	UI.label(self, "%d / %d" % [int(d["lock"]), int(d["lock_max"])], Fonts.number(), 19,
		Palette.TEXT, UI.rect(58, 38, 84, 26))
	var track := LockTrack.new()
	track.value = float(d["lock"])
	track.max_value = float(d["lock_max"])
	track.meaner_at = float(d.get("meaner_at", -1))
	track.position = UI.v(140, 48)
	track.size = Vector2(UI.s(w - 154), UI.s(8))
	add_child(track)

	# MEANER line
	if d.has("meaner_at"):
		UI.label(self, "MEANER AT %d" % int(d["meaner_at"]), Fonts.label(), 17, Palette.PULP,
			UI.rect(14, 62, w - 28, 24), HORIZONTAL_ALIGNMENT_CENTER)

	# Intent badge: this turn's PULP / TRACE, with its icon (never colour alone)
	var intent: Dictionary = d.get("intent", {})
	var badge := ChamferPanel.new()
	badge.fill = Color(0.28, 0.04, 0.05, 0.9)
	badge.edge = Palette.PULP
	badge.glow = 0.2
	badge.chamfer = 6.0
	badge.cut_br = false
	badge.cut_tl = true
	badge.position = UI.v(12, 92)
	badge.size = Vector2(UI.s(72), UI.s(26))
	add_child(badge)
	var kind := "PULP"
	var amount := int(intent.get("pulp", 0))
	var hue := Palette.PULP
	if int(intent.get("trace", 0)) > 0 and amount == 0:
		kind = "TRACE"
		amount = int(intent["trace"])
		hue = Palette.TRACE
		badge.edge = hue
	UI.label(badge, "%d %s" % [amount, kind], Fonts.number(), 18, hue, Rect2(0, 0, badge.size.x, badge.size.y),
		HORIZONTAL_ALIGNMENT_CENTER)

	# Step pips (ENC-019)
	var steps: Dictionary = d.get("steps", {})
	for i in int(steps.get("count", 0)):
		var pos := UI.v(96 + 17 * i, 97)
		var pip_size := Vector2(UI.s(15), UI.s(15))
		if i < int(steps.get("lit", 0)):
			var pip := Glyph.new()
			pip.kind = "bw"
			pip.color = Palette.PULP
			pip.position = pos
			pip.size = pip_size
			add_child(pip)
		else:
			var hollow := _Ring.new()
			hollow.position = pos
			hollow.size = pip_size
			add_child(hollow)

	# Divider and subroutines
	var div := _Divider.new()
	div.position = UI.v(12, 128)
	div.size = Vector2(UI.s(w - 24), 2)
	add_child(div)
	var y := 134.0
	for sub in subs:
		var chip := SubChip.new()
		chip.state = String(sub.get("state", "live"))
		chip.sub_name = String(sub.get("name", ""))
		chip.hard = int(sub.get("hard", 1))
		chip.text = String(sub.get("text", ""))
		chip.position = UI.v(14, y)
		chip.size = Vector2(UI.s(w - 28), SubChip.height_for(chip.state))
		add_child(chip)
		y += SubChip.height_for(chip.state) / UI.K + 3.0


class _Ring extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		draw_arc(size * 0.5, minf(size.x, size.y) * 0.4, 0, TAU, 20, Color(Palette.PULP, 0.6), 1.5, true)


class _Divider extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		draw_line(Vector2.ZERO, Vector2(size.x, 0), Palette.DIVIDER, 1.0)
