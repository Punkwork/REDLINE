class_name LockTrack
extends Control
## The LOCK track (ENC-017): frame, fill, MEANER notch.
##
## LOCK counts down as the ICE is cracked; the notch marks the value at which
## MEANER switches on. The fill is a neutral colour on purpose: class lighting
## stays on the characters and the number hues stay on the numbers.

var value: float = 1.0
var max_value: float = 1.0
var meaner_at: float = -1.0       # < 0 = no MEANER line


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	draw_rect(r, Color(0.02, 0.03, 0.04, 0.95))
	var f := clampf(value / maxf(max_value, 1.0), 0.0, 1.0)
	draw_rect(Rect2(Vector2(1, 1), Vector2((size.x - 2.0) * f, size.y - 2.0)), Palette.LOCK_FILL)
	draw_rect(r, Palette.TEXT_MUTED, false, 1.0)
	if meaner_at >= 0.0:
		var x := size.x * clampf(meaner_at / maxf(max_value, 1.0), 0.0, 1.0)
		draw_line(Vector2(x, -3), Vector2(x, size.y + 3), Palette.PULP, 2.0)
