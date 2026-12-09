class_name Stage
extends Control
## The encounter backdrop and the three figures, as PLACEHOLDERS.
##
## Everything here is a stand-in for painted, layered art (ART-ASSET-001 §2.2):
## ENV-001 (plaza), ICE-CHR-001/002/003 (class masters), RUS-CHR-003 (the
## Rustler from behind). It exists so the layout, the lighting colours and the
## readability of the UI over a busy scene can be judged now. Each figure
## carries a PLACEHOLDER tag with its asset ID; when the layered art lands the
## figures are replaced node for node and this file shrinks to the plate loader.
##
## Coordinates are the approved mockup's (1672 x 941), scaled by UI.K.

var show_tags: bool = true


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _r(x: float, y: float, w: float, h: float) -> Rect2:
	return UI.rect(x, y, w, h)


func _poly(pts: Array, col: Color) -> void:
	var a := PackedVector2Array()
	for q in pts:
		a.append(UI.v(q[0], q[1]))
	draw_colored_polygon(a, col)


func _draw() -> void:
	var W := size.x
	var H := size.y
	# Sky and ground
	var sky_top := Color(0.035, 0.04, 0.07)
	var sky_low := Color(0.13, 0.07, 0.10)
	draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(W, 0), Vector2(W, UI.s(600)), Vector2(0, UI.s(600))]),
		PackedColorArray([sky_top, sky_top, sky_low, sky_low]))
	var gr_top := Color(0.09, 0.05, 0.07)
	var gr_low := Color(0.02, 0.03, 0.05)
	draw_polygon(PackedVector2Array([Vector2(0, UI.s(600)), Vector2(W, UI.s(600)), Vector2(W, H), Vector2(0, H)]),
		PackedColorArray([gr_top, gr_top, gr_low, gr_low]))

	var rng := RandomNumberGenerator.new()
	rng.seed = 20261209

	# Far spires, then the tall tower with red-lit windows
	for i in 16:
		var cx := rng.randf_range(0, 1672)
		var w := rng.randf_range(50, 120)
		var h := rng.randf_range(160, 380)
		_poly([[cx - w * 0.5, 600], [cx - w * 0.5, 600 - h * 0.8], [cx, 600 - h], [cx + w * 0.5, 600 - h * 0.8], [cx + w * 0.5, 600]],
			Color(0.05, 0.05, 0.08))
		for k in 3:
			draw_rect(_r(cx - 3 + float(k - 1) * 12.0, 600 - h * 0.6, 5, rng.randf_range(24, 70)), Color(0.8, 0.12, 0.12, 0.55))
	_poly([[860, 600], [860, 250], [930, 110], [1000, 40], [1070, 110], [1140, 250], [1140, 600]], Color(0.04, 0.04, 0.07))
	for k in 5:
		draw_rect(_r(902 + k * 46, 300 + (k % 2) * 40, 8, 90), Color(0.95, 0.15, 0.15, 0.32))
	# A bridge
	draw_rect(_r(0, 392, 520, 10), Color(0.03, 0.03, 0.05))
	draw_rect(_r(1280, 372, 392, 10), Color(0.03, 0.03, 0.05))

	# Fog at the horizon and wet-ground reflections
	draw_polygon(PackedVector2Array([Vector2(0, UI.s(500)), Vector2(W, UI.s(500)), Vector2(W, UI.s(640)), Vector2(0, UI.s(640))]),
		PackedColorArray([Color(0.5, 0.2, 0.25, 0.0), Color(0.5, 0.2, 0.25, 0.0), Color(0.5, 0.25, 0.3, 0.16), Color(0.5, 0.25, 0.3, 0.16)]))
	for i in 28:
		var rx := rng.randf_range(0, 1672)
		draw_rect(_r(rx, 610, 3, rng.randf_range(40, 150)), Color(0.9, 0.15, 0.15, 0.10))

	# Rain
	for i in 380:
		var x := rng.randf_range(0, W)
		var y := rng.randf_range(0, H)
		draw_line(Vector2(x, y), Vector2(x - 6, y + 22), Color(0.7, 0.8, 0.95, 0.07), 1.0)

	_figure_fortress()
	_figure_tumbler()
	_figure_rustler_back()

	# Vignette
	var dark := Color(0, 0, 0, 0.55)
	var clear := Color(0, 0, 0, 0.0)
	draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(UI.s(260), 0), Vector2(UI.s(260), H), Vector2(0, H)]),
		PackedColorArray([dark, clear, clear, dark]))
	draw_polygon(PackedVector2Array([Vector2(W - UI.s(260), 0), Vector2(W, 0), Vector2(W, H), Vector2(W - UI.s(260), H)]),
		PackedColorArray([clear, dark, dark, clear]))


func _tag(text: String, x: float, y: float) -> void:
	if show_tags:
		draw_string(Fonts.body(), UI.v(x, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, Fonts.MIN_BODY_SIZE, Palette.TEXT_DIM)


func _figure_fortress() -> void:
	var body := Color(0.075, 0.08, 0.10)
	var rim := Color(0.45, 0.10, 0.10, 0.6)
	_poly([[632, 290], [800, 290], [812, 470], [622, 470]], body)                # torso
	_poly([[668, 262], [764, 262], [772, 300], [660, 300]], body)                # head
	_poly([[580, 292], [640, 292], [632, 400], [572, 400]], body)                # left shoulder and arm
	_poly([[560, 400], [640, 400], [650, 480], [548, 480]], body)                # left fist
	_poly([[800, 310], [930, 330], [925, 560], [810, 520]], Color(0.10, 0.10, 0.12))   # shield slab
	_poly([[638, 468], [716, 468], [708, 600], [630, 600]], body)                # legs
	_poly([[726, 468], [806, 468], [812, 600], [734, 600]], body)
	draw_polyline(PackedVector2Array([UI.v(632, 290), UI.v(800, 290), UI.v(812, 470)]), rim, 2.0, true)
	draw_rect(_r(672, 280, 90, 7), Color(Palette.FORTRESS, 0.95))               # visor slit
	draw_rect(_r(664, 272, 106, 22), Color(Palette.FORTRESS, 0.18))
	_tag("PLACEHOLDER  ICE-CHR-001 (FORTRESS)", 560, 604)


func _figure_tumbler() -> void:
	var c := UI.v(1240, 392)
	var body := Color(0.07, 0.09, 0.12)
	for i in 4:                                                                  # legs
		var side := -1.0 if i < 2 else 1.0
		var reach := 90.0 + 36.0 * float(i % 2)
		var knee := c + UI.v(side * reach, -40.0)
		var foot := UI.v(1240 + side * (reach + 70.0), 596.0 + float(i % 2) * 6.0)
		draw_polyline(PackedVector2Array([c, knee, foot]), body.lightened(0.10), UI.s(9), true)
	draw_circle(c, UI.s(72), body)
	draw_arc(c, UI.s(72), 0, TAU, 40, Color(Palette.TUMBLER, 0.25), 2.0, true)
	draw_set_transform(c, -0.18, Vector2(1.0, 0.42))                             # gyroscope rings
	draw_arc(Vector2.ZERO, UI.s(130), 0, TAU, 56, Color(0.35, 0.40, 0.46), UI.s(8), true)
	draw_arc(Vector2.ZERO, UI.s(104), 0, TAU, 56, Color(0.22, 0.26, 0.32), UI.s(6), true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_circle(c, UI.s(22), Color(Palette.TUMBLER, 0.22))
	draw_circle(c, UI.s(14), Color(0.55, 0.95, 1.0))                             # the one optic
	_tag("PLACEHOLDER  ICE-CHR-002 (TUMBLER)", 1110, 604)


func _figure_rustler_back() -> void:
	var cloak := Color(0.035, 0.03, 0.04)
	_poly([[0, 941], [0, 560], [40, 470], [150, 410], [260, 420], [340, 520], [420, 700], [470, 941]], cloak)
	_poly([[270, 640], [330, 520], [420, 570], [470, 800], [400, 941], [300, 941]], Color(0.28, 0.04, 0.05))
	draw_circle(UI.v(330, 430), UI.s(78), cloak)                                  # the hood, up
	draw_arc(UI.v(330, 430), UI.s(78), PI * 1.1, PI * 1.9, 24, Color(0.6, 0.1, 0.1, 0.5), 2.0, true)
	draw_circle(UI.v(520, 612), UI.s(8), Color(1.0, 0.25, 0.2, 0.9))             # the lit forearm
	_tag("PLACEHOLDER  RUS-CHR-003", 30, 600)
