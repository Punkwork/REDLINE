class_name ChamferPanel
extends Control
## A thin dark glass panel with chamfered corners and a coloured edge glow.
##
## The new build's one panel style (ART-ASSET-001 §2: one chamfer size
## everywhere, 16 px at 1080p; panels carry one cut corner). Drawn in code so
## every panel is crisp at any size until the painted 9-slice panels (UI-006,
## UI-007, UI-MISC, wave 1) arrive; the painted version replaces _draw only.

const CHAMFER := 16.0

var fill: Color = Palette.PANEL_FILL
var edge: Color = Palette.EDGE
var glow: float = 0.35          # 0 = no glow
var chamfer: float = CHAMFER
var edge_width: float = 1.25
var cut_tl: bool = false
var cut_tr: bool = false
var cut_br: bool = true
var cut_bl: bool = false


func _init() -> void:
	resized.connect(queue_redraw)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func points() -> PackedVector2Array:
	var w := size.x
	var h := size.y
	var c := minf(chamfer, minf(w, h) * 0.5)
	var p := PackedVector2Array()
	if cut_tl:
		p.append(Vector2(0, c)); p.append(Vector2(c, 0))
	else:
		p.append(Vector2(0, 0))
	if cut_tr:
		p.append(Vector2(w - c, 0)); p.append(Vector2(w, c))
	else:
		p.append(Vector2(w, 0))
	if cut_br:
		p.append(Vector2(w, h - c)); p.append(Vector2(w - c, h))
	else:
		p.append(Vector2(w, h))
	if cut_bl:
		p.append(Vector2(c, h)); p.append(Vector2(0, h - c))
	else:
		p.append(Vector2(0, h))
	return p


func _draw() -> void:
	var p := points()
	if p.size() < 3:
		return
	draw_colored_polygon(p, fill)
	var closed := p.duplicate()
	closed.append(p[0])
	if glow > 0.0:
		for i in 4:
			var a := glow * 0.16 * float(4 - i) / 4.0
			draw_polyline(closed, Color(edge.r, edge.g, edge.b, a), edge_width + 2.0 + float(i) * 3.0, true)
	draw_polyline(closed, edge, edge_width, true)
