class_name TraceMeter
extends Control
## The TRACE meter (ENC-012/013/014): a track out of the cap, with marks at
## the TRACER thresholds. Drawn to scale: the fill is value / cap and each mark
## sits at mark / cap (the first mockup got this wrong; MOCKUP-002c point 5).

var value: float = 0.0
var cap: float = 30.0
var marks: Array = [10, 20]


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var bar := Rect2(Vector2(0, 0), Vector2(size.x, UI.s(9)))
	draw_rect(bar, Color(0.03, 0.02, 0.05, 0.95))
	var f := clampf(value / cap, 0.0, 1.0)
	draw_rect(Rect2(bar.position + Vector2(1, 1), Vector2((bar.size.x - 2.0) * f, bar.size.y - 2.0)), Palette.TRACE)
	draw_rect(bar, Palette.TEXT_MUTED, false, 1.0)
	for m in marks:
		var x := size.x * float(m) / cap
		var lit := value >= float(m)
		draw_line(Vector2(x, -3), Vector2(x, bar.size.y + 5), Palette.TRACE if lit else Palette.TEXT_MUTED, 2.0)
		draw_string(Fonts.number(), Vector2(x - 12.0, bar.size.y + 22.0), str(int(m)),
			HORIZONTAL_ALIGNMENT_CENTER, 24.0, Fonts.MIN_BODY_SIZE, Palette.TEXT_MUTED)
