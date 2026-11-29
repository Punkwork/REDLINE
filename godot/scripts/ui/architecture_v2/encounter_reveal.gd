class_name EncounterReveal
extends Control
## HALCYON-REVEAL-001 (UI Bible §2c): the one reusable full-screen encounter reveal. It plays a
## configuration from VasTokens.ENCOUNTER_REVEAL (MEMORY LANE's HALCYON_SENTINEL, THE HEARTH's
## HALCYON_CORE) over a prepared encounter, then hands the identity to the encounter header.
##
## The three text stages are separate, consecutive screens. Only the current stage's text group is
## ever drawn; every text envelope reaches exactly 0 before its stage ends, and the stages between
## them (separation_1, separation_2) draw nothing but opaque #000000. Background geometry is abstract
## (bands, trails, frames, the sunrise fan) and never repeats a word.
##
## Presentation only. It never reads or changes rules state: the host passes what it needs as
## callables (ICE rectangles in encounter order, the header rectangle, sound cues). While it plays it
## takes every pointer event (MOUSE_FILTER_STOP); the host also refuses keyboard input and holds the
## event flyout queue. finish() and cancel() always remove it and give input back.

## One stage started (blackout, warning, separation_1, activation, separation_2, identity, handoff/formation).
signal stage_changed(stage: String)
## The identity has reached the header (the host shows its header plate) and the overlay is gone.
signal finished(reveal_id: String)
## Stopped early (scene closed, run ended, another encounter); the overlay is gone, input restored.
signal cancelled(reveal_id: String)

const RED := VasTokens.REVEAL_RED
## The HALCYON identity colours (CHROME-001's pearl enamel, slate and service teal; FriendlyLook).
const PEARL := FriendlyLook.ENAMEL
const SLATE := FriendlyLook.SLATE
const TEAL := FriendlyLook.SERVICE_TEAL

var reduced_motion := false
var reveal_id := ""
var config: Dictionary = {}
var t := 0.0
var playing := false
## Host callables (all optional): formation() -> Array of {id, rect} in encounter order, in this
## control's coordinates; header() -> Rect2 the identity lands in; cue(id) and cue_stop().
var formation: Callable
var header: Callable
var cue: Callable
var cue_stop: Callable

var _phases: Array = []        # [[stage, start, length]]
var _stage := ""
var _formation: Array = []     # snapshot taken when the formation stage begins
var _cued := {}

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	process_mode = Node.PROCESS_MODE_ALWAYS   # a paused tree can never strand the overlay
	set_process(false)
	hide()

## The reveal for this Game's current encounter, chosen by stable Node metadata: its corporation and
## the Node flag the map builder sets (miniboss, central). Only the first layer of a Node, on entry.
static func reveal_for(game: Game) -> String:
	if game == null or game.enc.is_empty() or game.layer != 0: return ""
	for id in VasTokens.ENCOUNTER_REVEAL:
		var c: Dictionary = VasTokens.ENCOUNTER_REVEAL[id]
		if String(game.corporation) == String(c.corporation) and bool(game.node.get(String(c.node_flag), false)):
			return id
	return ""

## The identity a Node shows in the header (the same metadata rule, any layer).
static func identity_for(game: Game) -> String:
	if game == null or game.enc.is_empty(): return ""
	for id in VasTokens.ENCOUNTER_REVEAL:
		var c: Dictionary = VasTokens.ENCOUNTER_REVEAL[id]
		if String(game.corporation) == String(c.corporation) and bool(game.node.get(String(c.node_flag), false)):
			return String(c.identity_text)
	return ""

static func phases_of(id: String, reduced: bool) -> Array:
	var c: Dictionary = VasTokens.ENCOUNTER_REVEAL[id]
	return c.reduced_phases if reduced else c.phases

static func total_of(id: String, reduced: bool) -> float:
	var s := 0.0
	for p in phases_of(id, reduced): s += float(p[1])
	return s

func begin(id: String) -> bool:
	if not VasTokens.ENCOUNTER_REVEAL.has(id): return false
	if playing and id == reveal_id: return false   # repeated callbacks never restart a reveal
	reveal_id = id
	config = VasTokens.ENCOUNTER_REVEAL[id]
	_phases.clear()
	var at := 0.0
	for p in phases_of(id, reduced_motion):
		_phases.append([String(p[0]), at, float(p[1])])
		at += float(p[1])
	t = 0.0
	_stage = ""
	_formation = []
	_cued.clear()
	playing = true
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	show()
	grab_focus()
	set_process(true)
	_update_stage()
	queue_redraw()
	return true

func total() -> float:
	return 0.0 if _phases.is_empty() else float(_phases.back()[1]) + float(_phases.back()[2])

func stage() -> String:
	return _stage if playing else ""

## 0..1 progress through the current stage.
func stage_progress() -> float:
	var p := _phase_at(t)
	return 0.0 if p.is_empty() else clampf((t - float(p[1])) / maxf(0.0001, float(p[2])), 0.0, 1.0)

## Fixtures and design review: freeze at time `at` seconds into the reveal.
func hold_at(at: float) -> void:
	set_process(false)
	t = clampf(at, 0.0, total())
	_update_stage()
	queue_redraw()

## The middle of a stage (fixtures).
func stage_mid(name: String) -> float:
	for p in _phases:
		if String(p[0]) == name: return float(p[1]) + float(p[2]) * 0.5
	return -1.0

func stage_span(name: String) -> Vector2:
	for p in _phases:
		if String(p[0]) == name: return Vector2(float(p[1]), float(p[1]) + float(p[2]))
	return Vector2(-1, -1)

func advance(dt: float) -> void:
	if not playing: return
	t += dt
	if t >= total():
		finish()
		return
	_update_stage()
	queue_redraw()

func _process(delta: float) -> void:
	advance(delta)

## Complete now: the identity is in the header, the overlay is gone, input is back.
func finish() -> void:
	if not playing: return
	_end()
	finished.emit(reveal_id)

## Stop early and clean up (never leaves the screen black or input locked).
func cancel() -> void:
	if not playing: return
	_end()
	cancelled.emit(reveal_id)

func _end() -> void:
	playing = false
	set_process(false)
	if cue_stop.is_valid(): cue_stop.call()
	_stage = ""
	_formation = []
	release_focus()
	hide()
	queue_redraw()

func _phase_at(at: float) -> Array:
	for p in _phases:
		if at < float(p[1]) + float(p[2]): return p
	return [] if _phases.is_empty() else _phases.back()

func _update_stage() -> void:
	var p := _phase_at(t)
	if p.is_empty(): return
	var s := String(p[0])
	if s != _stage:
		_stage = s
		# THE HEARTH: the prepared ICE stay behind closed apertures from the identity on, then open.
		if s in ["identity", "handoff", "formation"] and _forms() and _formation.is_empty() and formation.is_valid():
			_formation = formation.call()
		if s.begins_with("separation_") and cue_stop.is_valid(): cue_stop.call()   # alarm cut-off
		stage_changed.emit(s)
	_fire_cues()

func _fire_cues() -> void:
	var cues: Dictionary = config.get("cues", {})
	var want := {}
	match _stage:
		"blackout": want["blackout"] = true
		"warning": want["warning"] = true
		"activation":
			if _activated_level() > 0.0: want["activated"] = true
		"identity": want["identity"] = true
	for k in want:
		if cues.has(k) and not _cued.has(k):
			_cued[k] = true
			if cue.is_valid(): cue.call(String(cues[k]))

# ----- what is visible (tests and the draw routine share these)

## The text groups that can be seen at time `at` (at most one: the stages are mutually exclusive).
func text_groups_at(at: float) -> Array:
	var keep := [t, _stage]
	_at(at)
	var out := []
	var g := _group()
	if g != "" and _text_alpha() > 0.0: out.append(g)
	t = keep[0]; _stage = keep[1]
	return out

func text_alpha_at(at: float) -> float:
	var keep := [t, _stage]
	_at(at)
	var a := _text_alpha() if _group() != "" else 0.0
	t = keep[0]; _stage = keep[1]
	return a

func _at(at: float) -> void:
	t = at
	var p := _phase_at(at)
	_stage = String(p[0]) if not p.is_empty() else ""

## The current stage's words, exactly as shown ("" for blackout and the separations).
func shown_text() -> String:
	if not playing: return ""
	var g := _group()
	return _words(g) if g != "" and _text_alpha() > 0.0 else ""

## True when only opaque #000000 is drawn (blackout and both separations).
func is_black_only() -> bool:
	return playing and _stage in ["blackout", "separation_1", "separation_2"]

## How far the HALCYON colours are back (0 during WARNING and ACTIVATED; rises with the identity).
func halcyon_level() -> float:
	if not playing: return 1.0
	match _stage:
		"identity": return _settle()
		"handoff", "formation": return 1.0
	return 0.0

## Opacity of the overlay's field over the prepared encounter.
func cover_alpha() -> float:
	if not playing: return 0.0
	match _stage:
		"identity": return lerpf(1.0, 0.55, _settle())
		"handoff", "formation": return 0.55 * (1.0 - _ease(stage_progress(), 1.4))
	return 1.0

## Formation: how far ICE window i (encounter order) is open, 0..1.
func opening(i: int) -> float:
	if not playing or _stage != "formation": return 0.0 if playing else 1.0
	var u := stage_progress()
	var start := 0.10 + 0.18 * float(i)
	return clampf((u - start) / 0.32, 0.0, 1.0)

func formation_ids() -> Array:
	return _formation.map(func(f): return String(f.id))

func _forms() -> bool:
	return String(config.get("identity_reveal_style", "")) == "settle_formation"

func _group() -> String:
	match _stage:
		"warning": return "warning"
		"activation": return "activation"
		"identity", "handoff", "formation": return "identity"
	return ""

func _words(g: String) -> String:
	match g:
		"warning": return String(config.warning_text)
		"activation": return String(config.activation_text)
		"identity": return String(config.identity_text)
	return ""

func _ease(x: float, c: float) -> float:
	return ease(clampf(x, 0.0, 1.0), c)

## Text envelope of the current stage: rapid in, readable hold, out to exactly 0 at the stage end.
func _text_alpha() -> float:
	var u := stage_progress()
	match _stage:
		"warning":
			if reduced_motion: return _trapezoid(u, 0.28, 0.72)
			return _trapezoid(u, 0.10, 0.80)
		"activation":
			if reduced_motion: return _trapezoid(u, 0.24, 0.76)
			return _trapezoid(u, 0.04, 0.84)
		"identity":
			return clampf(u / (0.30 if reduced_motion else 0.06), 0.0, 1.0)
		"handoff", "formation":
			return 1.0
	return 0.0

func _trapezoid(u: float, a: float, b: float) -> float:
	if u <= 0.0 or u >= 1.0: return 0.0
	if u < a: return u / a
	if u > b: return (1.0 - u) / (1.0 - b)
	return 1.0

## WARNING's one controlled flash: peak red on arrival, settling to the required red.
func _warning_ink() -> Color:
	var u := stage_progress()
	return RED.peak.lerp(RED.text, _ease(u / 0.35, 1.0))

## ACTIVATED strikes in (0 before its strike point; 1 once it lands).
func _activated_level() -> float:
	if _stage != "activation": return 0.0
	if reduced_motion: return 1.0
	var strike := 0.46 if String(config.get("activation_style", "")) == "extreme_travel" else 0.38
	return clampf((stage_progress() - strike) / 0.05, 0.0, 1.0)

## The identity settling from peak red into pearl and teal.
func _settle() -> float:
	if _stage != "identity": return 1.0 if _stage in ["handoff", "formation"] else 0.0
	var u := stage_progress()
	var hold := 0.35 if reduced_motion else 0.25
	return _ease((u - hold) / (0.90 - hold), 1.0)

# ----- layout

## Settled pixel size of a line: the token at 1080 px tall, shrunk to fit REVEAL_PX.fit of the width.
func fit_px(text: String, key: String) -> int:
	var want := float(VasTokens.REVEAL_PX[key]) * size.y / 1080.0
	var w := VasTokens.REVEAL_FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, int(want)).x
	var limit := size.x * float(VasTokens.REVEAL_PX.fit)
	if w > limit: want *= limit / w
	return maxi(10, int(want))

## Settled rectangles of the current text lines (tests check they fit the screen).
func settled_lines() -> Array:
	var out := []
	var g := _group()
	if g == "": return out
	var lines := _words(g).split("\n")
	var keys := ["warning"] if g == "warning" else (["activation", "activated"] if g == "activation" else ["identity"])
	var pxs := []
	var h := 0.0
	for i in lines.size():
		var px := fit_px(lines[i], keys[mini(i, keys.size() - 1)])
		pxs.append(px)
		h += px * 1.08
	var y := size.y * 0.5 - h / 2.0
	for i in lines.size():
		var px: int = pxs[i]
		var w := VasTokens.REVEAL_FONT.get_string_size(lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		out.append({"text": lines[i], "px": px, "rect": Rect2(size.x / 2.0 - w / 2.0, y, w, px * 1.08)})
		y += px * 1.08
	return out

# ----- draw

func _draw() -> void:
	if not playing: return
	var full := Rect2(Vector2.ZERO, size)
	match _stage:
		"blackout", "separation_1", "separation_2":
			draw_rect(full, RED.field)
		"warning":
			draw_rect(full, RED.field)
			_draw_atmosphere(0.45)
			_draw_red_lines(_text_alpha(), _warning_ink())
		"activation":
			draw_rect(full, RED.field)
			_draw_atmosphere(1.0)
			_draw_activation()
		"identity", "handoff", "formation":
			_draw_identity_field()
			if _forms(): _draw_formation()
			_draw_identity()

## Abstract surveillance geometry: dark-red scan bands, trails, closing frames and (THE HEARTH) the
## sunrise fan. No words. Static under reduced motion.
func _draw_atmosphere(level: float) -> void:
	var w := size.x
	var h := size.y
	var u := 0.5 if reduced_motion else t
	draw_rect(Rect2(0, h * 0.18, w, h * 0.64), Color(RED.field_2, 1.0))
	if bool(config.get("fan", false)) and _stage == "activation":
		var c := Vector2(w * 0.5, h * 1.02)
		var rays := 18
		var turn := 0.0 if reduced_motion else 0.10 * stage_progress()
		for i in rays:
			if i % 2 == 1: continue
			var a0 := PI + PI * float(i) / rays + turn
			var a1 := PI + PI * float(i + 1) / rays + turn
			var r := h * 1.25
			draw_colored_polygon(PackedVector2Array([c, c + Vector2(cos(a0), sin(a0)) * r, c + Vector2(cos(a1), sin(a1)) * r]),
				Color(RED.oxblood, 0.85 * level))
	for i in 5:
		var bh := h * (0.05 + 0.02 * (i % 3))
		var y := fposmod(h * (0.12 + 0.21 * i) + (0.0 if reduced_motion else u * h * 0.22 * (1 + i % 2)), h + bh) - bh
		draw_rect(Rect2(0, y, w, bh), Color(RED.band, 0.55 * level))
	if not reduced_motion:
		for i in 7:
			var y := h * (0.08 + 0.13 * i)
			var x := fposmod(u * w * (1.3 + 0.2 * i) + i * 211.0, w * 1.6) - w * 0.3
			draw_line(Vector2(x - w * 0.25, y), Vector2(x, y), Color(RED.trail, 0.8 * level), 2.0)
	var frames := 3
	for i in frames:
		var k: float = 0.92 - 0.08 * i - (0.0 if reduced_motion else 0.04 * sin(u * 3.0 + i))
		var r := Rect2(w * (1.0 - k) / 2.0, h * (1.0 - k) / 2.0, w * k, h * k)
		draw_rect(r, Color(RED.band, 0.7 * level), false, 2.0)

## A black legibility strip behind settled red type (so the required red always reads 4.97:1).
func _black_strip(lines: Array, a: float) -> void:
	if lines.is_empty() or a <= 0.0: return
	var top: Rect2 = lines[0].rect
	var bottom: Rect2 = lines.back().rect
	draw_rect(Rect2(0, top.position.y - top.size.y * 0.12, size.x, bottom.end.y - top.position.y + top.size.y * 0.24), Color(RED.field, 1.0))

func _line(text: String, px: int, centre: Vector2, k: float, ink: Color, a: float, keyline: Color) -> void:
	if a <= 0.0: return
	var font := VasTokens.REVEAL_FONT
	var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
	draw_set_transform_matrix(Transform2D(0.0, Vector2(k, k), 0.0, centre))
	var pos := Vector2(-w / 2.0, px * 0.36)
	draw_string_outline(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, maxi(4, int(px * 0.07)), Color(keyline, a))
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(ink, a))
	draw_set_transform_matrix(Transform2D.IDENTITY)

func _draw_red_lines(a: float, ink: Color) -> void:
	var lines := settled_lines()
	_black_strip(lines, a)
	for l in lines:
		var r: Rect2 = l.rect
		_line(String(l.text), int(l.px), r.get_center(), 1.0, ink, a, RED.field)

func _draw_activation() -> void:
	var a := _text_alpha()
	if a <= 0.0: return
	var lines := settled_lines()
	if lines.size() < 2: return
	var u := stage_progress()
	var extreme := String(config.get("activation_style", "")) == "extreme_travel"
	# Line 1: oversized SHMUP entry (Sentinel) or an extreme-scale crossing (Core); its moving part may
	# leave the viewport, the settled line fits.
	var l1: Dictionary = lines[0]
	var c1: Vector2 = (l1.rect as Rect2).get_center()
	var k1 := 1.0
	if not reduced_motion:
		var arrive := 0.42 if extreme else 0.34
		var q := _ease(u / arrive, 0.28)
		k1 = lerpf(4.2 if extreme else 3.0, 1.0, q)
		c1.x += lerpf(size.x * (1.15 if extreme else 0.55), 0.0, q)
	_black_strip(lines, a)
	_line(String(l1.text), int(l1.px), c1, k1, RED.text, a, RED.field)
	# ACTIVATED: a relay-like strike into place beneath it.
	var lv := _activated_level()
	if lv <= 0.0: return
	var l2: Dictionary = lines[1]
	var c2: Vector2 = (l2.rect as Rect2).get_center()
	var k2 := 1.0
	var ink: Color = RED.text
	if not reduced_motion:
		k2 = lerpf(1.45, 1.0, _ease(lv, 0.5))
		c2.y -= 18.0 * (1.0 - lv)
		ink = RED.peak.lerp(RED.text, clampf((stage_progress() - 0.5) / 0.2, 0.0, 1.0))
	_line(String(l2.text), int(l2.px), c2, k2, ink, a * lv, RED.field)

## The field behind the identity: black at first, then a slate wash that lets the prepared HALCYON
## room and interface show through as the name settles.
func _draw_identity_field() -> void:
	var s := halcyon_level()
	var col: Color = RED.field.lerp(SLATE, s)
	draw_rect(Rect2(Vector2.ZERO, size), Color(col, cover_alpha()))

## Where the identity is right now: centred, then travelling into the header.
func identity_rect() -> Rect2:
	var lines := settled_lines()
	if lines.is_empty(): return Rect2()
	var home: Rect2 = lines[0].rect
	var to: Rect2 = header.call() if header.is_valid() else Rect2()
	var q := 0.0
	if _stage == "handoff": q = _ease(stage_progress() / 0.85, 1.6)
	elif _stage == "formation": q = _ease((stage_progress() - 0.55) / 0.40, 1.6)
	if to == Rect2() or q <= 0.0: return home
	var k := to.size.y / home.size.y
	var dest := Rect2(to.get_center() - home.size * k / 2.0, home.size * k)
	return Rect2(home.position.lerp(dest.position, q), home.size.lerp(dest.size, q))

func _draw_identity() -> void:
	var a := _text_alpha()
	if a <= 0.0: return
	var lines := settled_lines()
	if lines.is_empty(): return
	var l: Dictionary = lines[0]
	var home: Rect2 = l.rect
	var r := identity_rect()
	var k := r.size.y / home.size.y
	if reduced_motion and _stage in ["handoff", "formation"]:
		# No travel: the name fades where it is while the header plate takes over.
		k = 1.0; r = home
		var q := clampf((stage_progress() - 0.5) / 0.5, 0.0, 1.0)
		a *= 1.0 - q
	var s := _settle()
	var ink: Color = RED.peak.lerp(PEARL, s)
	var keyline: Color = RED.field.lerp(SLATE, s)
	if s > 0.0:
		# Slate plate with a teal rule behind the settled name (pearl reads 11:1 on slate).
		var pad := Vector2(home.size.y * 0.5, home.size.y * 0.10) * k
		var plate := Rect2(r.position - pad, r.size + pad * 2.0)
		draw_rect(plate, Color(SLATE, 0.92 * s * a))
		draw_rect(plate, Color(TEAL, s * a), false, maxf(2.0, 4.0 * k))
	_line(String(l.text), int(l.px), r.get_center(), k, ink, a, keyline)

## THE HEARTH: the actual prepared ICE windows open left to right (encounter order). Each is a black
## aperture that parts from its centre; under reduced motion it fades instead (no moving aperture).
func _draw_formation() -> void:
	for i in _formation.size():
		var f: Dictionary = _formation[i]
		var r: Rect2 = f.rect
		var o := opening(i)
		if o >= 1.0: continue
		if reduced_motion:
			draw_rect(r, Color(RED.field, 1.0 - o))
		else:
			var half := r.size.y * 0.5 * (1.0 - _ease(o, 0.6))
			draw_rect(Rect2(r.position, Vector2(r.size.x, half)), RED.field)
			draw_rect(Rect2(Vector2(r.position.x, r.end.y - half), Vector2(r.size.x, half)), RED.field)
			if half > 1.0:
				draw_line(Vector2(r.position.x, r.position.y + half), Vector2(r.end.x, r.position.y + half), Color(TEAL, 0.9), 2.0)
				draw_line(Vector2(r.position.x, r.end.y - half), Vector2(r.end.x, r.end.y - half), Color(TEAL, 0.9), 2.0)
