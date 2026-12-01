class_name EffectPop
extends Control
## UI-TYPO-003 (PROPOSED, designer request 2026-12-01; specification UI Bible §2b "Effect pops"): one short
## typographic pop ("TRACE +4", "PULP −3"), styled after the designer's event-flyout mockup: heavy,
## forward-leaning condensed type with a glowing halo. It flashes into view (a quick scale-in with a
## white-hot fill), rises slowly from its source, then fades quickly. Values: VasTokens.EFFECT_POP.
##
## Constraints: never takes input; no filled area, outlined type only, and ≤ 0.75 s over anything
## (inside the UI-TYPO-001a flyout exception); reduced motion: no scale, rise or white flash, a plain
## fade in place over the same time; the screen limits white flashes to VasTokens.EFFECT_POP
## flashes_per_second (no hazardous flashing). Presentation only.

var text := ""
var what := ""
var side := "rustler"
var reduced_motion := false
var flash := true          ## false: appears without the white-hot flash (flash rate limit)
var t := 0.0
var home := Vector2.ZERO   ## centre of the pop when it starts, in the parent's coordinates
var _spec: Dictionary = VasTokens.EFFECT_POP

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE

func setup(words: String, effect: String, who: String, reduced: bool, with_flash: bool) -> EffectPop:
	text = words; what = effect; side = who; reduced_motion = reduced; flash = with_flash and not reduced
	if name == "" or name.begins_with("@"): name = "EffectPop_" + effect
	var font: Font = _spec.font
	var px := int(_spec.px)
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var pad := float(_spec.glow) * 0.5
	size = Vector2(w + pad * 2.0 + px * float(_spec.skew), px * 1.3 + pad * 2.0)
	return self

## Centre the pop on a point of the parent (clamped inside `bounds` when it has a size).
func place(at: Vector2, bounds := Rect2()) -> void:
	home = at
	if bounds.size != Vector2.ZERO:
		home.x = clampf(home.x, bounds.position.x + size.x / 2.0, bounds.end.x - size.x / 2.0)
		home.y = clampf(home.y, bounds.position.y + size.y / 2.0 + float(_spec.rise), bounds.end.y - size.y / 2.0)
	_apply()

## The pop's area now (parent coordinates), for keeping pops apart.
func area() -> Rect2:
	return Rect2(position, size).grow(-float(_spec.glow) * 0.35)

func ink() -> Color:
	return Color(_spec.ink.get(what, VasTokens.IVORY))

func halo() -> Color:
	return Color(_spec.side_halo.get(side, VasTokens.IVORY))

func _process(delta: float) -> void:
	advance(delta)

## Deterministic stepping (tests and fixtures use the same clock).
func advance(dt: float) -> void:
	t += dt
	if t >= float(_spec.seconds):
		set_process(false)
		hide()
		queue_free()
		return
	_apply()

## The pop's state at time t: alpha, scale, rise (px up) and white (0..1 white-hot fill).
func level() -> Dictionary:
	var life := float(_spec.seconds)
	var fl := float(_spec.flash)
	var fade := float(_spec.fade)
	var out_a := clampf((life - t) / fade, 0.0, 1.0)
	if reduced_motion:
		return {"alpha": minf(clampf(t / fl, 0.0, 1.0), out_a), "scale": 1.0, "rise": 0.0, "white": 0.0}
	var k := clampf(t / fl, 0.0, 1.0)
	return {"alpha": minf(clampf(t / (fl * 0.4), 0.0, 1.0), out_a),
		"scale": lerpf(float(_spec.scale_from), 1.0, ease(k, 0.4)),
		"rise": float(_spec.rise) * ease(clampf(t / life, 0.0, 1.0), 0.8),
		"white": (1.0 - k) if flash else 0.0}

func _apply() -> void:
	var l := level()
	position = home - size / 2.0 - Vector2(0.0, float(l.rise))
	queue_redraw()

func _draw() -> void:
	var l := level()
	var a := float(l.alpha)
	if a <= 0.0: return
	var font: Font = _spec.font
	var px := int(_spec.px)
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	var c := size / 2.0
	draw_set_transform_matrix(Transform2D(0.0, Vector2(l.scale, l.scale), -float(_spec.skew), c))
	var pos := Vector2(-w / 2.0, px * 0.36)
	var dark: Color = _spec.dark
	draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, int(_spec.glow), Color(halo(), float(_spec.glow_alpha) * a))
	draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, int(_spec.halo), Color(halo(), float(_spec.halo_alpha) * a))
	draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, int(_spec.outline), Color(dark, a))
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(ink().lerp(Color.WHITE, float(l.white)), a))
	draw_set_transform_matrix(Transform2D.IDENTITY)
