class_name NodeRoomScreen
extends Control
## DEAD DROP, Console Lab and SIGNAL Nodes (designer 2026-11-28: "rooms with backgrounds only"): the
## Node's painted room, its name and a LEAVE key. Their services (Core Rules §8.3) are not built yet.
## EASTER-EGG-001 (designer 2026-11-29): the EASTER EGG Node in the corporation's friendly room (HALCYON:
## BG_HALCYON_CENTRAL.png) with one random Ghostware on a medallion. Taking it is mandatory: there is no LEAVE;
## clicking the medallion adds it to the Rustler's Ghostware and returns to the map (Game.claim_easter_egg).

signal leave_requested
signal claim_requested

const REF := Vector2(1600, 1000)
const BGS := {"DEAD DROP": "res://assets/concept/backgrounds/BG_NODE_DEAD_DROP.png",
	"CONSOLE LAB": "res://assets/concept/backgrounds/BG_NODE_CONSOLE_LAB.png",
	"SIGNAL": "res://assets/concept/backgrounds/BG_NODE_SIGNAL_UNCLEAR.png"}
const NAMES := {"DEAD DROP": "DEAD DROP", "CONSOLE LAB": "CONSOLE LAB", "SIGNAL": "SIGNAL UNCLEAR", "EASTER EGG": "EASTER EGG"}
## EASTER-EGG-001: the corporation's friendly background (HALCYON is the only corporation in play).
const EASTER_EGG_BG := {"HALCYON": "res://assets/concept/backgrounds/BG_HALCYON_CENTRAL.png",
	"IRONWATCH": "res://assets/concept/backgrounds/BG_IRONWATCH_CENTRAL.png", "LUCIDA": "res://assets/concept/backgrounds/BG_LUCIDA_CENTRAL.png"}
const GIFT := Rect2(680, 380, 240, 260)

var game: Game
var stage: Control
var bg: TextureRect
var plate: Label
var kind := ""
var leave: Button
var gift: UplinkRoom.GhostSlot
var gift_note: Label
var inspector: KeyInspector

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var back := ColorRect.new(); back.color = Color.BLACK; back.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(back)
	stage = Control.new(); stage.name = "Stage"; stage.size = REF; stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage)
	bg = TextureRect.new(); bg.name = "Room"; bg.size = REF
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(bg)
	plate = Label.new(); plate.name = "Plate"; plate.position = Vector2(560, 36); plate.size = Vector2(480, 64)
	plate.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; plate.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	plate.add_theme_font_override("font", VasTokens.FONT_PLAQUE); plate.add_theme_font_size_override("font_size", 36)
	plate.add_theme_color_override("font_color", VasTokens.AMBER)
	var sb := StyleBoxFlat.new(); sb.bg_color = Color("#14100C", 0.88); sb.border_color = UplinkRoom.BRASS; sb.set_border_width_all(2); sb.set_corner_radius_all(6)
	plate.add_theme_stylebox_override("normal", sb)
	stage.add_child(plate)
	leave = UplinkRoom._styled(Button.new(), 26); leave.name = "Leave"; leave.text = "LEAVE"
	leave.position = Vector2(1352, 920); leave.size = Vector2(200, 56)
	leave.pressed.connect(func(): leave_requested.emit())
	stage.add_child(leave)
	# EASTER-EGG-001: the gift medallion and its note.
	gift = UplinkRoom.GhostSlot.new(); gift.name = "Gift"; gift.position = GIFT.position; gift.size = GIFT.size
	gift.tag_text = "TAKE"
	gift.pressed.connect(func(): claim_requested.emit())
	stage.add_child(gift)
	gift_note = Label.new(); gift_note.name = "GiftNote"; gift_note.position = Vector2(440, 660); gift_note.size = Vector2(720, 90)
	gift_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; gift_note.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	gift_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gift_note.add_theme_font_override("font", VasTokens.FONT_PLAQUE); gift_note.add_theme_font_size_override("font_size", 24)
	gift_note.add_theme_color_override("font_color", VasTokens.IVORY)
	var nb := StyleBoxFlat.new(); nb.bg_color = Color("#14100C", 0.88); nb.border_color = UplinkRoom.BRASS; nb.set_border_width_all(2); nb.set_corner_radius_all(6)
	nb.content_margin_left = 16; nb.content_margin_right = 16
	gift_note.add_theme_stylebox_override("normal", nb)
	stage.add_child(gift_note)
	inspector = KeyInspector.new(); inspector.name = "Inspector"; add_child(inspector)
	gift.inspector = inspector
	get_viewport().size_changed.connect(_fit)
	_fit()

func _fit() -> void:
	var vp := get_viewport_rect().size
	var k := minf(vp.x / REF.x, vp.y / REF.y)
	stage.scale = Vector2(k, k)
	stage.position = (vp - REF * k) / 2.0

func attach(g: Game) -> void:
	game = g
	kind = String(g.node.get("kind", ""))
	var egg := g.phase == "EASTER_EGG"
	bg.texture = load(EASTER_EGG_BG.get(g.corporation, EASTER_EGG_BG.HALCYON)) if egg else load(BGS.get(kind, BGS["SIGNAL"]))
	plate.text = String(NAMES.get(kind, kind))
	# EASTER-EGG-001: the gift is the only way out; with nothing left to give, a plain TAKE-less exit (CONTINUE).
	gift.visible = egg and g.easter_egg_gift != ""
	gift_note.visible = egg
	leave.visible = not egg or g.easter_egg_gift == ""
	leave.text = "CONTINUE" if egg else "LEAVE"
	if egg:
		if g.easter_egg_gift != "":
			gift.set_offer({"id": g.easter_egg_gift, "price": 0, "sold": false}, 1)
			gift.lines = [String(CardDB.GHOSTWARE[g.easter_egg_gift].get("text", "")), "Free. Click to take it; it joins your Ghostware for the run."]
			gift_note.text = "A gift: %s. Take it to continue." % String(CardDB.GHOSTWARE[g.easter_egg_gift].name)
		else:
			gift_note.text = "Nothing here you don't already carry."
