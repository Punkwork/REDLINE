class_name UIButton
extends ChamferPanel
## A button in the one panel style (UI-011: normal, hover, pressed, disabled,
## all one frame with state treatments). Emits `pressed`; has no game logic.

signal pressed

var caption: String = ""
var caption_size: int = 28
var selected: bool = false
var disabled: bool = false
var base_edge: Color = Palette.EDGE
var _label: Label
var _hover: bool = false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	mouse_entered.connect(func() -> void: _hover = true; _refresh())
	mouse_exited.connect(func() -> void: _hover = false; _refresh())


func _ready() -> void:
	base_edge = edge
	_label = UI.label(self, caption, Fonts.label(), caption_size, Palette.TEXT,
		Rect2(Vector2.ZERO, size), HORIZONTAL_ALIGNMENT_CENTER)
	resized.connect(func() -> void: _label.size = size)
	_refresh()


func _refresh() -> void:
	var c := base_edge
	if disabled:
		c = Palette.EDGE_DIM
	elif _hover or selected:
		c = base_edge.lightened(0.35)
	edge = c
	glow = 0.9 if (_hover or selected) and not disabled else 0.45
	fill = Color(base_edge.r * 0.18, base_edge.g * 0.18, base_edge.b * 0.18, 0.92) if selected else Palette.PANEL_FILL
	if _label != null:
		_label.add_theme_color_override("font_color", Palette.TEXT_DIM if disabled else Palette.TEXT)
	queue_redraw()


func set_selected(v: bool) -> void:
	selected = v
	_refresh()


func _gui_input(event: InputEvent) -> void:
	if disabled:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		pressed.emit()
