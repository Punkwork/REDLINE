class_name UI
## Layout and label helpers shared by the encounter components.
##
## Positions in the encounter screen are written in the coordinates of the
## approved mockup (1672 x 941, MOCKUP-002d) and scaled once, here, to the
## 1920 x 1080 the game lays out at (ART-ASSET-001 §2). Font sizes are NOT
## scaled: they are given in final 1080p pixels.

const K := 1920.0 / 1672.0


static func s(v: float) -> float:
	return v * K


static func v(x: float, y: float) -> Vector2:
	return Vector2(x * K, y * K)


static func rect(x: float, y: float, w: float, h: float) -> Rect2:
	return Rect2(x * K, y * K, w * K, h * K)


## A live-text label (names, numbers and rules text are never images).
static func label(parent: Node, text: String, font: Font, size: int, color: Color,
		r: Rect2, h_align: int = HORIZONTAL_ALIGNMENT_LEFT,
		v_align: int = VERTICAL_ALIGNMENT_CENTER, wrap: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = h_align as HorizontalAlignment
	l.vertical_alignment = v_align as VerticalAlignment
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.position = r.position
	l.size = r.size
	l.custom_minimum_size = r.size
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


## A rich label for lines that mix number hues with text.
static func rich(parent: Node, bbcode: String, size: int, r: Rect2) -> RichTextLabel:
	var t := RichTextLabel.new()
	t.bbcode_enabled = true
	t.fit_content = false
	t.scroll_active = false
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.add_theme_font_override("normal_font", Fonts.body())
	t.add_theme_font_override("bold_font", Fonts.number())
	t.add_theme_font_size_override("normal_font_size", size)
	t.add_theme_font_size_override("bold_font_size", size)
	t.add_theme_color_override("default_color", Palette.TEXT)
	t.text = bbcode
	t.position = r.position
	t.size = r.size
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(t)
	return t


## The largest size, down to `min_size`, at which `text` fits `max_w` px.
static func fit_size(font: Font, text: String, max_w: float, start: int, min_size: int = 13) -> int:
	var sz := start
	while sz > min_size and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > max_w:
		sz -= 1
	return sz


static func hex(c: Color) -> String:
	return "#" + c.to_html(false)
