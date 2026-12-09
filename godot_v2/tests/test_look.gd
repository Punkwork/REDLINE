extends SceneTree
## Headless checks for the look layer (GODOT-LOOK-001). No rules are tested
## here: the encounter core is gated on the freeze (FREEZE-001, GODOT-D2-001).
##
##   godot --headless --path godot_v2 --editor --import --quit   (first time)
##   godot --headless --path godot_v2 --script res://tests/test_look.gd

var passed := 0
var failed := 0

# Words of the old core. Not kit v2 vocabulary: they must not appear anywhere
# in active UI code or fixtures (VISUAL-TARGET-001a;
# docs/art-production/MOCKUP-ASSETS-001_IMAGE_ASSET_LIST.md §2a).
const BANNED := ["STR", "ACTIONS", "RAM", "DEADLOCK", "Icepick", "BOOST", "PARTING SHOT", "Suspend",
	"Negate", "AMPLIFY", "Cortex", "CORTEX", "Breaker", "Program", "CAPS", "Bypass", "Guard", "Fortify",
	"CORPORATION RESPONSE", "BACKCHANNEL", "GHOST NEEDLE", "PULP SHIELD", "TRACE SPOOF"]


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		print("FAIL: ", what)


func _initialize() -> void:
	_fonts()
	_contrast()
	_colour_key()
	_vocabulary()
	await process_frame
	_screen()
	await process_frame
	_chips()
	print("test_look: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func _fonts() -> void:
	var n := Fonts.number()
	check(n.base_font != null, "Saira loads")
	check(n.variation_opentype.size() == 2, "numbers set wght and wdth (the default instance is Thin)")
	check(n.opentype_features.size() == 1, "numbers use tabular figures")
	check(Fonts.body() != Fonts.label(), "body and label are different instances")
	check(Fonts.MIN_BODY_SIZE >= 13, "body text is never below 13 px")


func _contrast() -> void:
	# Text on the panel, the panel over the darkest and the lightest likely backdrop.
	var panel_on_dark := Palette.PANEL_FILL_SOLID
	var texts := {
		"TEXT": Palette.TEXT, "TEXT_MUTED": Palette.TEXT_MUTED, "PULP": Palette.PULP, "TRACE": Palette.TRACE,
		"VITAE": Palette.VITAE, "COVER": Palette.COVER, "CRED": Palette.CRED, "BW": Palette.BW,
	}
	for k in texts:
		var c := Palette.contrast(texts[k], panel_on_dark)
		check(c >= 4.5, "%s on the panel is %.1f:1 (needs 4.5:1)" % [k, c])
	# Class lighting is never used for text, so it is not held to this; the key is that it is not a number hue.


func _colour_key() -> void:
	var numbers := [Palette.PULP, Palette.TRACE, Palette.COVER, Palette.CRED, Palette.VITAE]
	for fam in Palette.FAMILY_TINT:
		var t: Color = Palette.FAMILY_TINT[fam]
		for n in numbers:
			var d := Vector3(t.r - n.r, t.g - n.g, t.b - n.b).length()
			check(d > 0.15, "family tint %s stays off a number hue (distance %.2f)" % [fam, d])


func _walk(path: String, out: Array) -> void:
	var d := DirAccess.open(path)
	if d == null:
		return
	for f in d.get_files():
		if f.ends_with(".gd") or f.ends_with(".json") or f.ends_with(".tscn"):
			out.append(path.path_join(f))
	for sub in d.get_directories():
		_walk(path.path_join(sub), out)


func _vocabulary() -> void:
	var files: Array = []
	_walk("res://scripts", files)
	_walk("res://fixtures", files)
	_walk("res://scenes", files)
	check(files.size() >= 10, "scanned %d files" % files.size())
	for p in files:
		var text := FileAccess.get_file_as_string(p)
		for w in BANNED:
			var re := RegEx.new()
			re.compile("\\b" + String(w) + "\\b")
			if re.search(text) != null:
				check(false, "%s contains the old-core word %s" % [p, w])
	check(true, "vocabulary scan done")


func _screen() -> void:
	var snap := EncounterScreen.load_snapshot(EncounterScreen.FIXTURE)
	check(not snap.is_empty(), "fixture loads")
	for key in ["run", "resources", "rustler", "ice", "cover", "forecast", "protocols", "piles", "log", "hand"]:
		check(snap.has(key), "fixture has " + key)

	var screen := EncounterScreen.new()
	screen.snapshot = snap
	root.add_child(screen)

	var plates := 0
	var cards := 0
	var tracks := 0
	var chips := 0
	var stack: Array = [screen]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is IcePlate:
			plates += 1
		elif n is CardView:
			cards += 1
		elif n is LockTrack:
			tracks += 1
		elif n is SubChip:
			chips += 1
		for c in n.get_children():
			stack.append(c)
	check(plates == 2, "two ICE plates (got %d)" % plates)
	check(cards == 5, "five cards in the hand (got %d)" % cards)
	check(tracks == 2, "a LOCK track per ICE (got %d)" % tracks)
	check(chips == 2, "a subroutine row per subroutine (got %d)" % chips)

	# The screen shows what it is given: the effective cost is base + modifier.
	var card: Dictionary = snap["hand"][4]
	check(int(card["cost"]) + int(card["cost_mod"]) == 1, "QUICK FINGERS costs 0 + 1 under SUBSCRIPTION")

	# Missing art is a labelled placeholder, never silently blank.
	var slot := ArtSlot.new()
	slot.asset_id = "TEST-000"
	slot.file_name = "does_not_exist.png"
	root.add_child(slot)
	check(not slot.has_art(), "an absent asset stays a placeholder")


func _chips() -> void:
	for st in [SubChip.LIVE, SubChip.CUT, SubChip.CONCEALED, SubChip.CHOOSABLE]:
		var chip := SubChip.new()
		chip.state = st
		chip.sub_name = "TEST"
		chip.text = "x"
		chip.size = Vector2(300, 60)
		root.add_child(chip)
		check(chip.get_child_count() >= 1, "SubChip state %s builds" % st)
