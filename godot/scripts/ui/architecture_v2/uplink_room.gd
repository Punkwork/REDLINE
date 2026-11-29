class_name UplinkRoom
extends Control
## UPLINK-SPEC-001: the Black Market Uplink room (visual placement: UI Design Bible, "UPLINK-SPEC-001 —
## Visual placement recovery", designer reconfirmed 2026-11-28). The painted room is
## BG_NODE_UPLINK_UNDERWORLD.png, unchanged (UI-IDENTITY-001); the inventory sits in it:
##   * eight cards, four columns by two rows, on the recessed back wall;
##   * three CAPS in the three painted vials on the left-hand shelf (UPLINK-CAPS-001, designer 2026-11-28; PROPOSED
##     art, replaces the drawn capacitor/fuse bank): each vial's liquid takes the CAP's colour and symbol, its price
##     tag hangs from the shelf lip, and a sold CAP leaves its vial drained;
##   * three Ghostware medallions (aged green housing, brass rims) lower right under the CAPS, with the
##     stocked Ghostware's icon and price (CSA-07 records);
##   * the cash register is where a purchase is confirmed (it lights and rings up the price);
##   * the security grille on the right, marked with a medical cross, is the CORTEX-only Clinic;
##   * the upper-left CRT (formerly WIPE) does nothing: WIPE is not an Uplink service (Core Rules §8.3).
## Presentation only: every rule, price and transaction is UplinkVisit / UplinkContract on the Game.
## Positions are fitted to the artwork for designer review, not locked coordinates.

signal leave_requested

const REF := Vector2(1600, 1000)                     ## the background's own size
const BG := "res://assets/concept/backgrounds/BG_NODE_UPLINK_UNDERWORLD.png"
const CARD_SCALE := 0.94
const CARD_ORIGIN := Vector2(452, 92)                ## top-left card, back wall
const CARD_GAP := Vector2(14, 44)                    ## room for the price tag under each row
## UPLINK-CAPS-001: the three painted vials on the left shelf (whole vial, for hover and click), the liquid inside
## each (recoloured for the CAP on offer), and the price tags on the shelf lip below. Measured on the artwork.
const VIALS := [Rect2(110, 298, 40, 112), Rect2(150, 303, 34, 108), Rect2(184, 309, 31, 104)]
const LIQUID := [Rect2(115, 334, 32, 59), Rect2(153, 339, 29, 58), Rect2(187, 343, 23, 57)]
const VIAL_TAGS := [Rect2(99, 414, 42, 34), Rect2(144, 414, 42, 34), Rect2(189, 414, 42, 34)]
## Where each CAP's symbol sits on its 240 × 720 art, and where its liquid colour is sampled.
const CAP_ICON := Rect2(92, 306, 56, 60)
const CAP_TINT_AT := [Vector2(100, 310), Vector2(140, 310)]
const GHOST_ROW := Rect2(792, 818, 252, 92)          ## lower right, under the CAPS
const REGISTER := Rect2(1092, 440, 222, 176)         ## the painted cash register
const CLINIC := Rect2(1336, 60, 250, 530)            ## the painted security grille
const LEDGER := Rect2(452, 920, 880, 56)             ## CRED, deck and the Rustler's stats, on the floor edge (UPLINK-UI-001)
const LEAVE := Rect2(1352, 920, 200, 56)

const ENAMEL := Color("#3E5A46")
const ENAMEL_DARK := Color("#26382C")
const TARNISH := Color("#8C8A70")
const BRASS := Color("#B08A4A")
const TAG := Color("#E9DDB8")
const INK := Color("#2A1D0E")

var game: Game
var stage: Control
var inspector: KeyInspector
var card_views: Array = []      # CardView, shelf order
var card_tags: Array = []       # Label
var cap_slots: Array = []       # CapSlot
var cap_tags: Array = []        # Label: price tags on the shelf lip (UPLINK-CAPS-001)
var ghost_slots: Array = []     # GhostSlot
var register: RegisterSpot
var cred_label: Label
var deck_label: Label
var deck_button: Button         # UPLINK-UI-001 (1): opens the whole deck, card by card
var stats: Array = []           # UPLINK-UI-001 (2): StatChip, VITAE · TRACE · CORTEX
var deck_view: ChoiceOverlay
var dialog: PanelContainer
var flash_t := 0.0

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var back := ColorRect.new(); back.color = Color.BLACK; back.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(back)
	stage = Control.new(); stage.name = "Stage"; stage.size = REF; stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage)
	var bg := TextureRect.new(); bg.name = "Room"; bg.texture = load(BG); bg.size = REF
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(bg)
	_build_cards()
	_build_fuse_bank()
	_build_ghostware()
	register = RegisterSpot.new(); register.name = "Register"; register.position = REGISTER.position; register.size = REGISTER.size
	stage.add_child(register)
	var clinic := ClinicSpot.new(); clinic.name = "Clinic"; clinic.position = CLINIC.position; clinic.size = CLINIC.size
	clinic.pressed.connect(_open_clinic)
	stage.add_child(clinic)
	_build_ledger()
	inspector = KeyInspector.new(); inspector.name = "Inspector"; add_child(inspector)
	for cv in card_views: cv.inspector = inspector
	for s in cap_slots + ghost_slots + stats: s.inspector = inspector
	# UPLINK-UI-001 (1): the deck viewer (the encounter's pile viewer, view only); hover a card for the full card.
	deck_view = ChoiceOverlay.new(); deck_view.name = "DeckView"; deck_view.size = REF; deck_view.inspector = inspector
	deck_view.secondary.connect(func(_i): deck_view.open({}))
	stage.add_child(deck_view)
	clinic.inspector = inspector
	get_viewport().size_changed.connect(_fit)
	_fit()

func _fit() -> void:
	var vp := get_viewport_rect().size
	var k := minf(vp.x / REF.x, vp.y / REF.y)
	stage.scale = Vector2(k, k)
	stage.position = (vp - REF * k) / 2.0

func attach(g: Game) -> void:
	game = g
	refresh()

func _build_cards() -> void:
	var sz := CardView.BASE * CARD_SCALE
	for k in 8:
		var cv := CardView.new(); cv.name = "Offer%d" % k
		cv.draggable = false
		cv.size = sz; cv.custom_minimum_size = sz
		cv.position = CARD_ORIGIN + Vector2((k % 4) * (sz.x + CARD_GAP.x), (k / 4) * (sz.y + CARD_GAP.y))
		var idx := k
		cv.pressed.connect(func(_u): _buy_card(idx))
		stage.add_child(cv)
		card_views.append(cv)
		var tag := _tag(Rect2(cv.position + Vector2(sz.x * 0.18, sz.y + 6), Vector2(sz.x * 0.64, 26)))
		tag.name = "Price%d" % k
		card_tags.append(tag)

func _tag(r: Rect2) -> Label:
	var l := Label.new()
	l.position = r.position; l.size = r.size
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", VasTokens.FONT_PLAQUE); l.add_theme_font_size_override("font_size", 18)
	l.add_theme_color_override("font_color", INK)
	var sb := StyleBoxFlat.new(); sb.bg_color = TAG; sb.set_corner_radius_all(3); sb.border_color = Color("#7A6A48"); sb.set_border_width_all(1)
	sb.shadow_color = Color(0, 0, 0, 0.45); sb.shadow_size = 3; sb.shadow_offset = Vector2(1, 2)
	l.add_theme_stylebox_override("normal", sb)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(l)
	return l

func _build_fuse_bank() -> void:
	## UPLINK-CAPS-001: the CAPS live in the painted vials on the left shelf.
	for k in 3:
		var s := CapSlot.new(); s.name = "CapOffer%d" % k
		var v: Rect2 = VIALS[k]
		s.position = v.position; s.size = v.size
		s.liquid = Rect2(LIQUID[k].position - v.position, LIQUID[k].size)
		var idx := k
		s.pressed.connect(func(): _buy_cap(idx))
		stage.add_child(s)
		cap_slots.append(s)
		var tag := Label.new(); tag.name = "CapPrice%d" % k
		var r: Rect2 = VIAL_TAGS[k]
		tag.position = r.position; tag.size = r.size
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; tag.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tag.add_theme_font_override("font", VasTokens.FONT_PLAQUE); tag.add_theme_font_size_override("font_size", 13)
		tag.add_theme_constant_override("line_spacing", -4)
		tag.add_theme_color_override("font_color", INK)
		var sb := StyleBoxFlat.new(); sb.bg_color = TAG; sb.set_corner_radius_all(2); sb.border_color = Color("#7A6A48"); sb.set_border_width_all(1)
		sb.shadow_color = Color(0, 0, 0, 0.45); sb.shadow_size = 2; sb.shadow_offset = Vector2(1, 2)
		tag.add_theme_stylebox_override("normal", sb)
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		stage.add_child(tag)
		cap_tags.append(tag)

func _build_ghostware() -> void:
	var w := GHOST_ROW.size.x / 3.0
	for k in 3:
		var s := GhostSlot.new(); s.name = "GhostOffer%d" % k
		s.position = GHOST_ROW.position + Vector2(k * w, 0)
		s.size = Vector2(w, GHOST_ROW.size.y)
		var idx := k
		s.pressed.connect(func(): _buy_ghostware(idx))
		stage.add_child(s)
		ghost_slots.append(s)

func _build_ledger() -> void:
	var box := PanelContainer.new(); box.name = "Ledger"; box.position = LEDGER.position; box.size = LEDGER.size
	var sb := StyleBoxFlat.new(); sb.bg_color = Color("#14100C", 0.88); sb.border_color = BRASS; sb.set_border_width_all(2); sb.set_corner_radius_all(6)
	sb.content_margin_left = 14; sb.content_margin_right = 14
	box.add_theme_stylebox_override("panel", sb)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 22); box.add_child(row)
	cred_label = _readout(VasTokens.AMBER); row.add_child(cred_label)
	# UPLINK-UI-001 (1): DECK is a button: it opens every card in the deck. deck_label keeps the count.
	deck_button = _styled(Button.new(), 20); deck_button.name = "Deck"; deck_button.flat = false
	deck_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	deck_button.tooltip_text = ""
	deck_button.pressed.connect(open_deck)
	row.add_child(deck_button)
	deck_label = _readout(VasTokens.IVORY); deck_label.visible = false; row.add_child(deck_label)
	# UPLINK-UI-001 (2): the Rustler's stats, icon and number; hover explains.
	for spec in [["VITAE", "ICON_VITAE", Color("#FF6B6B")], ["TRACE", "ICON_TRACE_LIGHT", VasTokens.AMBER], ["CORTEX", "ICON_CORTEX_LIGHT", Color("#B98CFF")]]:
		var chip := StatChip.new(); chip.name = "Stat" + String(spec[0]); chip.kind = spec[0]; chip.icon = IceKey.art(spec[1]); chip.tint = spec[2]
		chip.custom_minimum_size = Vector2(150 if spec[0] == "VITAE" else 118, 40); chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(chip); stats.append(chip)
	stage.add_child(box)
	var leave := _styled(Button.new(), 26); leave.name = "Leave"; leave.text = "LEAVE"; leave.position = LEAVE.position; leave.size = LEAVE.size
	leave.pressed.connect(func(): leave_requested.emit())
	stage.add_child(leave)

## Brass-rimmed key, matching the ledger plate.
static func _styled(b: Button, px := 22) -> Button:
	b.add_theme_font_override("font", VasTokens.FONT_PLAQUE); b.add_theme_font_size_override("font_size", px)
	for st in ["normal", "hover", "pressed", "disabled", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = {"normal": Color("#2A2018"), "hover": Color("#3A2C1E"), "pressed": Color("#1A130D"), "disabled": Color("#1E1914"), "focus": Color("#2A2018")}[st]
		sb.border_color = VasTokens.FOCUS if st == "focus" else (Color("#6A5A3A") if st == "disabled" else BRASS)
		sb.set_border_width_all(2); sb.set_corner_radius_all(6)
		sb.content_margin_left = 14; sb.content_margin_right = 14; sb.content_margin_top = 6; sb.content_margin_bottom = 6
		b.add_theme_stylebox_override(st, sb)
	b.add_theme_color_override("font_color", VasTokens.IVORY)
	b.add_theme_color_override("font_hover_color", VasTokens.AMBER)
	b.add_theme_color_override("font_disabled_color", Color("#7A6E5A"))
	return b

func _readout(col: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", VasTokens.FONT_READOUT); l.add_theme_font_size_override("font_size", 22)
	l.add_theme_color_override("font_color", col)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return l

# ----- state → view

func refresh() -> void:
	if game == null or game.uplink == null: return
	var v := game.uplink
	for k in card_views.size():
		var cv: CardView = card_views[k]
		if k >= v.cards.size():
			cv.visible = false; card_tags[k].visible = false; continue
		var c: Dictionary = v.cards[k]
		var m := VisibleStateAdapter.card_model(game, {"uid": -100 - k, "id": c.id}, "shop")
		m.playable = not c.sold and game.cred >= int(c.price)
		m.reason = "Sold." if c.sold else ("Not enough CRED (%d)." % int(c.price) if game.cred < int(c.price) else "")
		cv.set_model(m)
		cv.modulate = Color(1, 1, 1, 0.42) if c.sold else Color.WHITE
		cv.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if m.playable else Control.CURSOR_ARROW
		var tag: Label = card_tags[k]
		tag.text = "SOLD" if c.sold else ("SALE  %d CRED" % int(c.price) if c.sale else "%d CRED" % int(c.price))
		tag.add_theme_color_override("font_color", Color("#8A1F12") if c.sale and not c.sold else INK)
	for k in cap_slots.size():
		var o: Dictionary = v.caps[k] if k < v.caps.size() else {}
		cap_slots[k].set_offer(o, game.cred)
		cap_tags[k].visible = not o.is_empty()
		cap_tags[k].text = "SOLD" if o.get("sold", false) else "%d\nCRED" % int(o.get("price", 0))
	for k in ghost_slots.size():
		ghost_slots[k].set_offer(v.ghostware[k] if k < v.ghostware.size() else {}, game.cred)
	cred_label.text = "CRED %d" % game.cred
	deck_label.text = "DECK %d" % game.run_deck.size()
	deck_button.text = "DECK %d" % game.run_deck.size()
	for chip in stats: chip.set_game(game)

## UPLINK-UI-001 (1): every card in the run deck, sorted by name; hover or focus a card to read it in full.
func open_deck() -> void:
	if game == null: return
	var models := VisibleStateAdapter.pile_models(game, "run")
	inspector.close()
	deck_view.open({"kind": "view_run_deck", "view": true, "title": "DECK · %d" % models.size(),
		"text": "Every card in your deck, sorted by name. Hover a card to read it." if not models.is_empty() else "Empty.",
		"cards": models, "secondary": {"label": "Close", "intent": "close"}})

func _process(delta: float) -> void:
	if flash_t > 0.0:
		flash_t = maxf(0.0, flash_t - delta)
		register.glow = flash_t / 0.9
		register.queue_redraw()

# ----- transactions (one Game call each)

func _rung(price: int) -> void:
	flash_t = 0.9
	register.last = "−%d CRED" % price
	register.queue_redraw()
	refresh()

func _buy_card(k: int) -> void:
	if game == null or game.uplink == null: return
	var price := int(game.uplink.cards[k].price)
	if game.uplink.buy_card(k): _rung(price)

func _buy_ghostware(k: int) -> void:
	if game == null or game.uplink == null or k >= game.uplink.ghostware.size(): return
	var price := int(game.uplink.ghostware[k].price)
	if game.uplink.buy_ghostware(k): _rung(price)

func _buy_cap(k: int) -> void:
	var v := game.uplink
	if v == null or not v.can_buy_cap(k): return
	if v.cap_needs_replacement():
		_open_replace(k)
		return
	var price := int(v.caps[k].price)
	if v.buy_cap(k): _rung(price)

var _shade: ColorRect

func _close_dialog() -> void:
	if is_instance_valid(dialog): dialog.queue_free()
	if is_instance_valid(_shade): _shade.queue_free()
	dialog = null

## A modal dialog over the room (the shade swallows clicks on the shelf behind it).

func _dialog(title: String) -> VBoxContainer:
	_close_dialog()
	_shade = ColorRect.new(); _shade.name = "Shade"; _shade.color = Color(0, 0, 0, 0.45); _shade.size = REF
	_shade.mouse_filter = Control.MOUSE_FILTER_STOP
	_shade.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: _close_dialog())
	stage.add_child(_shade)
	dialog = PanelContainer.new(); dialog.name = "UplinkDialog"
	var sb := StyleBoxFlat.new(); sb.bg_color = Color("#1B140E", 0.96); sb.border_color = BRASS; sb.set_border_width_all(2); sb.set_corner_radius_all(8)
	sb.content_margin_left = 22; sb.content_margin_right = 22; sb.content_margin_top = 16; sb.content_margin_bottom = 16
	dialog.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); dialog.add_child(v)
	var t := Label.new(); t.text = title; t.add_theme_font_override("font", VasTokens.FONT_PLAQUE); t.add_theme_font_size_override("font_size", 28)
	t.add_theme_color_override("font_color", VasTokens.AMBER); v.add_child(t)
	stage.add_child(dialog)
	dialog.position = Vector2(520, 340)
	return v

func _button(parent: Control, text: String, cb: Callable, enabled := true) -> Button:
	var b := _styled(Button.new()); b.text = text; b.disabled = not enabled
	b.pressed.connect(cb)
	parent.add_child(b)
	return b

## UPLINK-SPEC-001: a full CAP rack offers a confirmed replacement; cancelling changes nothing.
func _open_replace(k: int) -> void:
	_close_dialog()
	_shade = ColorRect.new(); _shade.name = "Shade"; _shade.color = Color(0, 0, 0, 0.45); _shade.size = REF
	_shade.mouse_filter = Control.MOUSE_FILTER_STOP
	_shade.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: _close_dialog())
	stage.add_child(_shade)
	var price := int(game.uplink.caps[k].price)
	dialog = cap_rack_full_window(String(game.uplink.caps[k].id), game.caps,
		func(uid: int):
			if game.uplink.buy_cap(k, uid): _rung(price)
			_close_dialog(),
		_close_dialog)
	stage.add_child(dialog)
	dialog.position = Vector2(520, 340)

## UPLINK-SPEC-001 / CAPS-002: the CAP RACK FULL window, shared by the Uplink and the reward screen (designer 2026-11-29:
## "Use the same window/prompt as in the black market uplink"). One button per CAP in the rack replaces it with `new_id`
## (the replaced CAP is lost); the last button leaves the rack as it is.
static func cap_rack_full_window(new_id: String, rack: Array, on_replace: Callable, on_cancel: Callable, cancel_text := "CANCEL") -> PanelContainer:
	var panel := PanelContainer.new(); panel.name = "UplinkDialog"
	var sb := StyleBoxFlat.new(); sb.bg_color = Color("#1B140E", 0.96); sb.border_color = BRASS; sb.set_border_width_all(2); sb.set_corner_radius_all(8)
	sb.content_margin_left = 22; sb.content_margin_right = 22; sb.content_margin_top = 16; sb.content_margin_bottom = 16
	panel.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); panel.add_child(v)
	var t := Label.new(); t.text = "CAP RACK FULL"; t.add_theme_font_override("font", VasTokens.FONT_PLAQUE); t.add_theme_font_size_override("font_size", 28)
	t.add_theme_color_override("font_color", VasTokens.AMBER); v.add_child(t)
	var d: Dictionary = CardDB.CAPS[new_id]
	var info := Label.new(); info.text = "Replace which CAP with %s (%s)? The replaced CAP is lost." % [d.name, d.text]
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; info.custom_minimum_size = Vector2(520, 0)
	info.add_theme_color_override("font_color", VasTokens.IVORY); v.add_child(info)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 10); v.add_child(row)
	for c in rack:
		var uid := int(c.uid)
		var b := _styled(Button.new()); b.name = "Replace_%s" % String(c.id); b.text = String(CardDB.CAPS[c.id].name)
		b.pressed.connect(func(): on_replace.call(uid))
		row.add_child(b)
	var cancel := _styled(Button.new()); cancel.name = "CapRackCancel"; cancel.text = cancel_text
	cancel.pressed.connect(on_cancel)
	v.add_child(cancel)
	return panel

## The Clinic (Core Rules §8.3): CORTEX only, quantity chosen, price shown, confirmed.
## UPLINK-UI-001 (3): CORTEX shows as icons: before, the counters you have with the ones you're about to remove marked;
## after, the removed ones stay visible, struck out, beside the ones you still carry.
func _open_clinic() -> void:
	if game == null or game.uplink == null: return
	var v := _dialog("CLINIC")
	var pips := CortexPips.new(); pips.name = "CortexPips"; pips.custom_minimum_size = Vector2(520, 64); v.add_child(pips)
	var info := Label.new(); info.add_theme_color_override("font_color", VasTokens.IVORY); v.add_child(info)
	var n := [mini(1, game.cortex)]
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 10); v.add_child(row)
	var confirm: Button
	var redraw := func():
		pips.set_state(game.cortex, n[0], false)
		info.text = "You have %d CORTEX.  Remove %d for %d CRED: you'll have %d." % [game.cortex, n[0], game.uplink.clinic_price(n[0]), game.cortex - n[0]] if game.cortex > 0 else "You have no CORTEX to remove."
		if confirm: confirm.disabled = not game.uplink.can_clinic(n[0])
	_button(row, "−", func(): n[0] = maxi(1, n[0] - 1); redraw.call())
	_button(row, "+", func(): n[0] = mini(game.cortex, n[0] + 1); redraw.call())
	confirm = _button(row, "REMOVE", func():
		var before: int = game.cortex
		var p: int = game.uplink.clinic_price(n[0])
		if not game.uplink.clinic(n[0]): return
		_rung(p)
		_clinic_done(before, before - game.cortex))
	_button(row, "CANCEL", _close_dialog)
	redraw.call()

## UPLINK-UI-001 (3): the result: the removed counters shown struck out next to what's left.
func _clinic_done(before: int, removed: int) -> void:
	var v := _dialog("CLINIC")
	var pips := CortexPips.new(); pips.name = "CortexPips"; pips.custom_minimum_size = Vector2(520, 64); v.add_child(pips)
	pips.set_state(before, removed, true)
	var info := Label.new(); info.add_theme_color_override("font_color", VasTokens.IVORY); v.add_child(info)
	info.text = "Removed %d CORTEX.  You had %d; you now have %d." % [removed, before, before - removed]
	_button(v, "DONE", _close_dialog)

# ----- room parts

## One CAP offer (UPLINK-CAPS-001): a painted vial on the left shelf. The liquid takes the CAP's colour (sampled
## from its art) with the CAP's symbol on the glass; a sold CAP leaves the vial drained; no stock leaves the
## painting as it is. Hover/focus explains it; click buys it.
class CapSlot extends HudWidgets.Explained:
	signal pressed
	var offer: Dictionary = {}
	var affordable := false
	var tex: Texture2D
	var icon: Texture2D
	var tint := Color.WHITE
	var liquid := Rect2()
	static var icons := {}   # CAP id → its symbol cut out of the art (cream pixels only)
	## The CAP's symbol without the tube behind it: keep the pale, unsaturated (cream) pixels of CAP_ICON.
	static func symbol(id: String, t: Texture2D) -> Texture2D:
		if icons.has(id): return icons[id]
		var img := t.get_image().get_region(Rect2i(UplinkRoom.CAP_ICON))
		img.convert(Image.FORMAT_RGBA8)
		for y in img.get_height():
			for x in img.get_width():
				var c := img.get_pixel(x, y)
				var keep := clampf((c.v - 0.62) / 0.18, 0.0, 1.0) * clampf((0.42 - c.s) / 0.15, 0.0, 1.0)
				img.set_pixel(x, y, Color(c.r, c.g, c.b, c.a * keep))
		icons[id] = ImageTexture.create_from_image(img)
		return icons[id]
	func set_offer(o: Dictionary, cred: int) -> void:
		offer = o
		affordable = not o.is_empty() and not o.sold and cred >= int(o.price)
		var id := String(o.get("id", ""))
		var path := "res://assets/architecture_v2/caps/%s.png" % id
		tex = load(path) if id != "" and ResourceLoader.exists(path) else null
		if tex:
			var img := tex.get_image()
			var c := Color(0, 0, 0, 0)
			for at in UplinkRoom.CAP_TINT_AT: c += img.get_pixelv(at)
			tint = c / float(UplinkRoom.CAP_TINT_AT.size())
			tint.a = 1.0
			icon = symbol(id, tex)
		if o.is_empty():
			title = ""
		else:
			var d: Dictionary = CardDB.CAPS.get(id, {})
			title = String(d.get("name", id))
			lines = [String(d.get("text", "")), "SOLD." if o.sold else "%d CRED. Single use, 0 BW, any time in your turn." % int(o.price)]
			if not o.sold and not affordable: lines.append("Not enough CRED.")
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if affordable else Control.CURSOR_HELP
		queue_redraw()
	func _gui_input(e: InputEvent) -> void:
		if not affordable: return
		if (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed) or e.is_action_pressed("ui_accept"):
			accept_event(); pressed.emit()
	func _draw() -> void:
		if offer.is_empty(): return
		if offer.get("sold", false):
			draw_rect(liquid, Color(0.04, 0.06, 0.05, 0.88))                       # drained
		else:
			draw_rect(liquid, Color(tint, 0.86))
			draw_rect(Rect2(liquid.position, Vector2(liquid.size.x, 2)), tint.lightened(0.55))   # the meniscus
			draw_rect(Rect2(liquid.position + Vector2(3, 3), Vector2(3, liquid.size.y - 6)), Color(1, 1, 1, 0.16))   # glass glint
			if icon:
				var side := minf(liquid.size.x - 4.0, 26.0)
				draw_texture_rect(icon, Rect2(liquid.get_center() - Vector2(side, side) / 2.0, Vector2(side, side)), false)
		focus_ring()

## One Ghostware offer: a recessed circular medallion (aged green housing, brass rim) holding the
## Ghostware's icon, with its price on the rim; sold offers stay, faded. Empty when there's no stock.
class GhostSlot extends HudWidgets.Explained:
	signal pressed
	var offer: Dictionary = {}
	var affordable := false
	var tex: Texture2D
	var tag_text := ""   # EASTER-EGG-001: the gift's tag ("TAKE") instead of a price
	func set_offer(o: Dictionary, cred: int = 0) -> void:
		offer = o
		affordable = not o.is_empty() and not o.sold and cred >= int(o.price)
		var id := String(o.get("id", ""))
		var path := "res://assets/concept/ghostware/GW_%s.png" % id
		tex = load(path) if id != "" and ResourceLoader.exists(path) else null
		if o.is_empty():
			title = "GHOSTWARE"
			lines = ["Nothing on this shelf."]
		else:
			var d: Dictionary = CardDB.GHOSTWARE.get(id, {})
			title = String(d.get("name", id))
			heading = "GHOSTWARE"
			lines = [String(d.get("text", ""))]
			if d.has("drawback"): lines.append("Drawback: " + String(d.drawback))
			lines.append("SOLD." if o.sold else "%d CRED. Permanent for the run." % int(o.price))
			if not o.sold and not affordable: lines.append("Not enough CRED.")
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if affordable else Control.CURSOR_HELP
		queue_redraw()
	func _gui_input(e: InputEvent) -> void:
		if not affordable: return
		if (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed) or e.is_action_pressed("ui_accept"):
			accept_event(); pressed.emit()
	func _draw() -> void:
		var c := Vector2(size.x / 2.0, size.y * 0.42)
		var r := minf(size.x, size.y) * 0.38
		draw_circle(c + Vector2(2, 3), r + 4, Color(0, 0, 0, 0.5))
		draw_circle(c, r + 4, UplinkRoom.BRASS)
		draw_circle(c, r, UplinkRoom.ENAMEL)
		var inner := r * 0.8
		draw_circle(c, inner, UplinkRoom.ENAMEL_DARK)
		if tex:
			var mod := Color(1, 1, 1, 0.35) if offer.get("sold", false) else Color.WHITE
			draw_texture_rect(tex, Rect2(c - Vector2(inner, inner) * 0.92, Vector2(inner, inner) * 1.84), false, mod)
		elif not offer.is_empty():   # no icon painted yet: the name's initials, as the Ghostware reel does
			var words := String(CardDB.GHOSTWARE.get(String(offer.id), {}).get("name", "?")).replace("-", " ").split(" ", false)
			var ini := ""
			for w in words.slice(0, 2): ini += w.substr(0, 1)
			var f := VasTokens.FONT_PLAQUE
			var px := int(inner * 0.9)
			var tw := f.get_string_size(ini, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
			draw_string(f, c + Vector2(-tw / 2.0, px * 0.36), ini, HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(VasTokens.IVORY, 0.4 if offer.get("sold", false) else 0.95))
		draw_arc(c, inner, 0, TAU, 48, Color(UplinkRoom.TARNISH, 0.8), 2.0, true)
		if not offer.is_empty():
			var t := tag_text if tag_text != "" else ("SOLD" if offer.sold else "%d CRED" % int(offer.price))
			var f := VasTokens.FONT_PLAQUE
			var tw := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
			var tag := Rect2(Vector2((size.x - tw) / 2.0 - 6, size.y - 22), Vector2(tw + 12, 20))
			draw_rect(tag, UplinkRoom.TAG)
			draw_rect(tag, Color("#7A6A48"), false, 1.0)
			draw_string(f, tag.position + Vector2(6, 15), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, UplinkRoom.INK)
		focus_ring()

## The painted cash register: lights up and rings up the price after a purchase.
class RegisterSpot extends Control:
	var glow := 0.0
	var last := ""
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		if glow <= 0.0: return
		var c := Color(VasTokens.AMBER, 0.35 * glow)
		draw_rect(Rect2(Vector2.ZERO, size).grow(4), c, false, 4.0)
		var f := VasTokens.FONT_READOUT
		var tw := f.get_string_size(last, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		draw_string(f, Vector2((size.x - tw) / 2.0, -12), last, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(VasTokens.AMBER, glow))

## The Clinic: the painted security grille, marked with an enamel medical cross. Opens the Clinic.
class ClinicSpot extends HudWidgets.Explained:
	signal pressed
	func _init() -> void:
		super._init()
		title = "CLINIC"
		lines = ["Removes CORTEX counters for CRED (Core Rules §8.3). 30 CRED each; 25% off for 2 or more."]
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	func _gui_input(e: InputEvent) -> void:
		if (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed) or e.is_action_pressed("ui_accept"):
			accept_event(); pressed.emit()
	func _draw() -> void:
		# The cross plaque, on the grille's lower rail.
		var p := Rect2(size.x * 0.36, size.y * 0.80, size.x * 0.28, size.x * 0.28)
		draw_rect(p.grow(3), UplinkRoom.TARNISH)
		draw_rect(p, Color("#E9DDB8"))
		var arm := p.size.x * 0.22
		var col := Color("#B3261E")
		draw_rect(Rect2(p.position + Vector2((p.size.x - arm) / 2.0, p.size.y * 0.16), Vector2(arm, p.size.y * 0.68)), col)
		draw_rect(Rect2(p.position + Vector2(p.size.x * 0.16, (p.size.y - arm) / 2.0), Vector2(p.size.x * 0.68, arm)), col)
		focus_ring()

## UPLINK-UI-001 (2): one of the Rustler's stats in the ledger: icon and number; hover/focus explains it.
class StatChip extends HudWidgets.Explained:
	var kind := ""
	var icon: Texture2D
	var tint := Color.WHITE
	var text := ""
	func set_game(g: Game) -> void:
		match kind:
			"VITAE":
				text = "%d/%d" % [g.vitae, g.max_vitae]
				title = "VITAE %d of %d" % [g.vitae, g.max_vitae]; lines = ["Your health. At 0 the run ends. The SAFEHOUSE restores it (Core Rules §8.3)."]
			"TRACE":
				text = str(g.trace)
				title = "TRACE %d" % g.trace; lines = ["How closely the corporation is watching you. The DEAD DROP lowers it (Core Rules §8.3)."]
			"CORTEX":
				text = str(g.cortex)
				title = "CORTEX %d" % g.cortex; lines = ["Each CORTEX counter draws you one card fewer. The Clinic here removes it."]
		queue_redraw()
	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		draw_rect(r, Color("#14100C"))
		draw_rect(r, Color(tint, 0.7), false, 2.0)
		var g := size.y * 0.7
		if icon: draw_texture_rect(icon, Rect2(Vector2(6, (size.y - g) / 2.0), Vector2(g, g)), false, tint)
		var f := VasTokens.FONT_READOUT
		var px := int(size.y * 0.55)
		draw_string(f, Vector2(g + 12, size.y / 2.0 + px * 0.36), text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, VasTokens.IVORY)
		focus_ring()

## UPLINK-UI-001 (3): CORTEX counters as icons. `marked` of them (the last ones) are the ones being removed: before
## the purchase they're outlined in red; after it (done) they stay in place, faded and struck out.
class CortexPips extends Control:
	var total := 0
	var marked := 0
	var done := false
	func set_state(t: int, m: int, d: bool) -> void:
		total = t; marked = m; done = d
		queue_redraw()
	func _draw() -> void:
		var ico: Texture2D = IceKey.art("ICON_CORTEX_LIGHT")
		var violet := Color("#B98CFF")
		var s := minf(size.y - 8.0, 52.0)
		if total > 8: s = minf(s, (size.x - 8.0) / total - 6.0)
		for k in total:
			var r := Rect2(Vector2(4 + k * (s + 6), (size.y - s) / 2.0), Vector2(s, s))
			var gone := k >= total - marked
			if gone and done:
				if ico: draw_texture_rect(ico, r, false, Color(violet, 0.25))
				draw_line(r.position, r.end, Color("#FF5A4A"), 3.0)
				draw_line(Vector2(r.end.x, r.position.y), Vector2(r.position.x, r.end.y), Color("#FF5A4A"), 3.0)
			else:
				if ico: draw_texture_rect(ico, r, false, violet)
				if gone: draw_rect(r.grow(2), Color("#FF5A4A"), false, 2.0)

