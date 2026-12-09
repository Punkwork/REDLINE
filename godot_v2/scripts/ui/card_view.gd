class_name CardView
extends ChamferPanel
## One card in the hand: one frame, tinted per family (ART-DECISIONS-001 Q3).
##
## Layout (ART-ASSET-001 §6.2): type icon top left, name, BW cost top right,
## the art window, rules text, and the family glyph bottom left. The frame is
## greyscale-in-spirit: only `edge` and the faint fill take the family tint.
## The cost shown is the cost the card will actually charge now; a ▲ marks a
## cost raised by an effect (PAYWALL's SUBSCRIPTION), a ▼ one that is lowered.

const SIZE_DESIGN := Vector2(195, 215)

var card: Dictionary = {}
var hovered: bool = false
var _rest_y: float = 0.0


func build(c: Dictionary) -> void:
	card = c
	size = Vector2(UI.s(SIZE_DESIGN.x), UI.s(SIZE_DESIGN.y))
	var tint := Palette.family_tint(String(c.get("family", "JUNK")))
	edge = tint
	fill = Color(tint.r * 0.10 + 0.02, tint.g * 0.10 + 0.03, tint.b * 0.10 + 0.04, 0.94)
	glow = 0.5
	cut_br = false
	cut_tl = true
	chamfer = 14.0
	mouse_filter = Control.MOUSE_FILTER_STOP

	var type_glyph := Glyph.new()
	type_glyph.kind = String(c.get("type", "SCRIPT")).to_lower()
	type_glyph.color = Palette.TEXT_MUTED
	type_glyph.position = Vector2(26, 10)
	type_glyph.size = Vector2(18, 18)
	add_child(type_glyph)

	var name_w := size.x - 48 - 62
	var name_sz := UI.fit_size(Fonts.label(), String(c["name"]), name_w, 20, 14)
	UI.label(self, String(c["name"]), Fonts.label(), name_sz, Palette.TEXT, Rect2(48, 6, name_w, 28))

	var base_cost := int(c.get("cost", 0))
	var now_cost := base_cost + int(c.get("cost_mod", 0))
	UI.label(self, str(now_cost), Fonts.number_heavy(), 24, Palette.BW,
		Rect2(size.x - 60, 4, 26, 32), HORIZONTAL_ALIGNMENT_RIGHT)
	if now_cost != base_cost:
		var arrow := Glyph.new()
		arrow.kind = "up" if now_cost > base_cost else "down"
		arrow.color = Palette.WARN if now_cost > base_cost else Palette.GOOD
		arrow.position = Vector2(size.x - 31, 13)
		arrow.size = Vector2(15, 13)
		add_child(arrow)

	var art := ArtSlot.new()
	art.asset_id = "CARD-ART-003 / " + String(c.get("family", "")).to_lower()
	art.file_name = String(c.get("art", ""))
	art.tone = tint.darkened(0.78)
	art.position = Vector2(10, 40)
	art.size = Vector2(size.x - 20, UI.s(84))
	add_child(art)

	UI.label(self, String(c.get("text", "")), Fonts.body(), 16, Palette.TEXT,
		Rect2(12, UI.s(84) + 44, size.x - 24, size.y - UI.s(84) - 44 - 30), HORIZONTAL_ALIGNMENT_CENTER,
		VERTICAL_ALIGNMENT_CENTER, true)

	var fam := Glyph.new()
	fam.kind = "script"
	fam.color = tint
	fam.position = Vector2(12, size.y - 30)
	fam.size = Vector2(20, 20)
	add_child(fam)
	_rest_y = position.y

	mouse_entered.connect(func() -> void: _set_hover(true))
	mouse_exited.connect(func() -> void: _set_hover(false))


func _set_hover(on: bool) -> void:
	hovered = on
	glow = 1.0 if on else 0.5
	position.y = _rest_y - (10.0 if on else 0.0)
	queue_redraw()


func rest_at(y: float) -> void:
	position.y = y
	_rest_y = y
