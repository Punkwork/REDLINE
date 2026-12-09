class_name SubChip
extends Control
## One subroutine row on an ICE plate, in its four states (ENC-003, -005,
## -015, -004).
##
##   live        name, HARD n, and what it does (live text)
##   cut         severed: struck through, the rule text gone
##   concealed   scrambled, no name (Row 3 and later)
##   choosable   lit, during a CUT choice
##
## There are no per-subroutine icons (ART-ASSET-001 §8): a chip is text.

const LIVE := "live"
const CUT := "cut"
const CONCEALED := "concealed"
const CHOOSABLE := "choosable"

var state: String = LIVE
var sub_name: String = ""
var hard: int = 1
var text: String = ""

var _title: Label
var _body: Label


## Height in 1080p px a chip needs in a given state.
static func height_for(st: String) -> float:
	return 26.0 if st == CUT or st == CONCEALED else 54.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	var title := ""
	var colour := Palette.TEXT
	match state:
		LIVE:
			title = "%s · HARD %d —" % [sub_name, hard]
		CUT:
			title = "%s · HARD %d — CUT" % [sub_name, hard]
			colour = Palette.TEXT_DIM
		CONCEALED:
			title = "#@%&*?  ·  HARD ?"
			colour = Palette.TEXT_MUTED
		CHOOSABLE:
			title = "%s · HARD %d — CHOOSE" % [sub_name, hard]
			colour = Palette.COVER
	_title = UI.label(self, title, Fonts.label(), 17, colour, Rect2(0, 0, size.x, 24))
	if state == LIVE or state == CHOOSABLE:
		_body = UI.label(self, text, Fonts.body(), 16, Palette.TEXT, Rect2(0, 24, size.x, 30),
			HORIZONTAL_ALIGNMENT_LEFT, VERTICAL_ALIGNMENT_TOP, true)


func _draw() -> void:
	if state == CUT:
		draw_line(Vector2(0, 12), Vector2(size.x, 12), Palette.PULP, 2.0)
	elif state == CHOOSABLE:
		draw_rect(Rect2(Vector2(-6, -2), Vector2(size.x + 12, size.y + 2)), Color(Palette.COVER, 0.10))
		draw_rect(Rect2(Vector2(-6, -2), Vector2(size.x + 12, size.y + 2)), Palette.COVER, false, 1.5)
