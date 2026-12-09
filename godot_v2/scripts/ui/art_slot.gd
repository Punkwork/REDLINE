class_name ArtSlot
extends Control
## A place an image asset goes, found by asset ID.
##
## If `res://assets/art/<file>` exists it is shown (cover-fit, no stretching);
## otherwise a plainly labelled placeholder is drawn, so nothing missing is
## ever mistaken for finished art. The placeholder carries the asset ID, which
## is how the production list (ART-ASSET-001) and the screen stay in step.

const ART_DIR := "res://assets/art/"

var asset_id: String = ""
var file_name: String = ""       # e.g. "rus_chr_002_portrait.png"; empty = placeholder only
var tone: Color = Color(0.10, 0.12, 0.16)
var show_tag: bool = true
var _tex: TextureRect = null


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true


func _ready() -> void:
	if file_name != "" and ResourceLoader.exists(ART_DIR + file_name):
		_tex = TextureRect.new()
		_tex.texture = load(ART_DIR + file_name)
		_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
		_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_tex)


func has_art() -> bool:
	return _tex != null


func _draw() -> void:
	if _tex != null:
		return
	draw_rect(Rect2(Vector2.ZERO, size), tone)
	var step := 14.0
	var x := -size.y
	while x < size.x:
		draw_line(Vector2(x, size.y), Vector2(x + size.y, 0), Color(1, 1, 1, 0.035), 1.0)
		x += step
	if show_tag and size.x > 90.0 and size.y > 30.0:
		draw_string(Fonts.body(), Vector2(8, size.y - 8), "PLACEHOLDER  " + asset_id,
			HORIZONTAL_ALIGNMENT_LEFT, size.x - 12.0, Fonts.MIN_BODY_SIZE, Palette.TEXT_DIM)
