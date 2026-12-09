class_name Glyph
extends Control
## Placeholder line icons, drawn in code, one line style (ART-ASSET-001 §7).
##
## Each kind stands in for an icon asset until the painted set arrives
## (ICON-RES-*, ICON-MECH-*, ICON-UI-*, ICON-TYPE, ICON-FAM; wave 1). The
## game never needs to change when they do: a Glyph is looked up by `kind`,
## the way the painted icons will be looked up by asset ID. Icons are always
## shown with the number they belong to (colour is never the only cue).

var kind: String = "hex"
var color: Color = Palette.TEXT
var filled: bool = false
var line: float = 2.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _p(x: float, y: float) -> Vector2:
	return Vector2(x * size.x, y * size.y)


func _poly(pts: Array, closed: bool = true) -> void:
	var a := PackedVector2Array()
	for q in pts:
		a.append(_p(q[0], q[1]))
	if closed:
		a.append(a[0])
	draw_polyline(a, color, line, true)


func _fill(pts: Array, c: Color) -> void:
	var a := PackedVector2Array()
	for q in pts:
		a.append(_p(q[0], q[1]))
	draw_colored_polygon(a, c)


func _draw() -> void:
	var m := minf(size.x, size.y)
	var c := size * 0.5
	match kind:
		"vitae":      # heartbeat
			_poly([[0.0, 0.55], [0.24, 0.55], [0.38, 0.18], [0.55, 0.92], [0.68, 0.42], [0.78, 0.55], [1.0, 0.55]], false)
		"trace":      # three rising bars
			for i in 3:
				var h := 0.34 + 0.24 * float(i)
				draw_rect(Rect2(_p(0.08 + 0.32 * float(i), 0.92 - h), Vector2(size.x * 0.22, size.y * h)), color)
		"cred":       # coin
			draw_arc(c, m * 0.42, 0, TAU, 28, color, line, true)
			draw_line(_p(0.34, 0.5), _p(0.66, 0.5), color, line)
			draw_line(_p(0.5, 0.3), _p(0.5, 0.7), color, line)
		"bw":         # pip
			draw_circle(c, m * 0.34, color)
		"pulp":       # a drop of damage
			_poly([[0.5, 0.04], [0.86, 0.58], [0.5, 0.96], [0.14, 0.58]])
			if filled:
				_fill([[0.5, 0.04], [0.86, 0.58], [0.5, 0.96], [0.14, 0.58]], color)
		"cover":      # shield
			_poly([[0.1, 0.1], [0.9, 0.1], [0.9, 0.5], [0.5, 0.96], [0.1, 0.5]])
		"lock":       # padlock
			draw_rect(Rect2(_p(0.2, 0.45), Vector2(size.x * 0.6, size.y * 0.48)), color, false, line)
			draw_arc(_p(0.5, 0.45), m * 0.22, PI, TAU, 14, color, line, true)
		"draw":       # draw pile: a stack
			for i in 3:
				draw_rect(Rect2(_p(0.14 + 0.07 * float(i), 0.34 - 0.08 * float(i)), Vector2(size.x * 0.5, size.y * 0.58)), color, false, line)
		"discard":    # discard pile: fanned cards
			draw_set_transform(c, -0.28, Vector2.ONE)
			draw_rect(Rect2(Vector2(-m * 0.28, -m * 0.34), Vector2(m * 0.5, m * 0.68)), color, false, line)
			draw_set_transform(c, 0.28, Vector2.ONE)
			draw_rect(Rect2(Vector2(-m * 0.22, -m * 0.34), Vector2(m * 0.5, m * 0.68)), color, false, line)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"settings":   # cog
			draw_arc(c, m * 0.24, 0, TAU, 20, color, line, true)
			for i in 8:
				var a := TAU * float(i) / 8.0
				draw_line(c + Vector2(cos(a), sin(a)) * m * 0.32, c + Vector2(cos(a), sin(a)) * m * 0.46, color, line * 1.6)
			draw_arc(c, m * 0.36, 0, TAU, 24, color, line, true)
		"script":      # a document
			_poly([[0.2, 0.06], [0.64, 0.06], [0.82, 0.26], [0.82, 0.94], [0.2, 0.94]])
			draw_line(_p(0.32, 0.5), _p(0.7, 0.5), color, line * 0.8)
			draw_line(_p(0.32, 0.68), _p(0.7, 0.68), color, line * 0.8)
		"protocol":    # a chip
			draw_rect(Rect2(_p(0.2, 0.2), Vector2(size.x * 0.6, size.y * 0.6)), color, false, line)
			for i in 3:
				draw_line(_p(0.32 + 0.18 * float(i), 0.2), _p(0.32 + 0.18 * float(i), 0.06), color, line)
				draw_line(_p(0.32 + 0.18 * float(i), 0.8), _p(0.32 + 0.18 * float(i), 0.94), color, line)
		"junk":        # a crossed box
			draw_rect(Rect2(_p(0.16, 0.16), Vector2(size.x * 0.68, size.y * 0.68)), color, false, line)
			draw_line(_p(0.16, 0.16), _p(0.84, 0.84), color, line)
			draw_line(_p(0.84, 0.16), _p(0.16, 0.84), color, line)
		"home":        # PATIENCE's mark in the mockup
			_poly([[0.5, 0.08], [0.94, 0.5], [0.8, 0.5], [0.8, 0.92], [0.2, 0.92], [0.2, 0.5], [0.06, 0.5]])
		"ghost":       # Ghostware: a spiral
			var prev := c
			for i in 40:
				var t := float(i) / 39.0
				var q := c + Vector2(cos(t * TAU * 2.4), sin(t * TAU * 2.4)) * (m * 0.44 * t)
				if i > 0:
					draw_line(prev, q, color, line * 1.3, true)
				prev = q
		"hex":         # an empty slot
			var pts := PackedVector2Array()
			for i in 7:
				var a := TAU * float(i) / 6.0 + PI / 6.0
				pts.append(c + Vector2(cos(a), sin(a)) * m * 0.46)
			draw_polyline(pts, color, line, true)
		"diamond":     # run track stop
			_poly([[0.5, 0.04], [0.96, 0.5], [0.5, 0.96], [0.04, 0.5]])
			if filled:
				_fill([[0.5, 0.04], [0.96, 0.5], [0.5, 0.96], [0.04, 0.5]], color)
		"up":          # cost raised
			_fill([[0.5, 0.08], [0.94, 0.9], [0.06, 0.9]], color)
		"down":        # cost lowered
			_fill([[0.06, 0.1], [0.94, 0.1], [0.5, 0.92]], color)
		"reticle":     # TARGET (ENC-002)
			draw_arc(c, m * 0.3, 0, TAU, 28, color, line, true)
			draw_line(_p(0.5, 0.0), _p(0.5, 0.28), color, line)
			draw_line(_p(0.5, 0.72), _p(0.5, 1.0), color, line)
			draw_line(_p(0.0, 0.5), _p(0.28, 0.5), color, line)
			draw_line(_p(0.72, 0.5), _p(1.0, 0.5), color, line)
			draw_circle(c, line * 0.9, color)
		"mark":        # the PANOPTICON mark: three bars (UI-004)
			for i in 3:
				draw_rect(Rect2(_p(0.1 + 0.3 * float(i), 0.1), Vector2(size.x * 0.2, size.y * 0.8)), color)
		_:
			draw_rect(Rect2(Vector2.ZERO, size), color, false, line)
