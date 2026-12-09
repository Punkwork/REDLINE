class_name Palette
## The colour key of the new build (ART-ASSET-001 §1, ART-DECISIONS-001 Q2).
##
## Numbers keep one hue each, everywhere, and always appear with their icon.
## Class lighting (FORTRESS red, TUMBLER cyan, VOID purple) lives on the
## characters only, never on numbers or UI text.
##
## PROVISIONAL: the exact values belong to the palette sheet (ART-ASSET-001
## §2.3), which is not made yet. These are read from the approved mockup
## (MOCKUP-002d) and checked for 4.5:1 text contrast by tests/test_look.gd.

# Scene and panels
const BG := Color("06080c")
const PANEL_FILL := Color(0.030, 0.046, 0.066, 0.88)
const PANEL_FILL_SOLID := Color(0.030, 0.046, 0.066, 1.0)
const EDGE := Color("2aa3b6")          # default thin glass edge
const EDGE_DIM := Color("1f6f7c")
const DIVIDER := Color(0.62, 0.70, 0.78, 0.35)

# Text
const TEXT := Color("e6ecf3")
const TEXT_MUTED := Color("a6b4c2")
const TEXT_DIM := Color("7d8b99")

# Numbers: one hue each
const PULP := Color("ff5a5a")
const TRACE := Color("e266f5")
const VITAE := Color("ffdede")
const COVER := Color("3fe6f6")
const CRED := Color("f6b93b")
const BW := Color("ffffff")

# Signals that are not numbers
const WARN := Color("ff8a3d")          # a cost raised by an effect (the ▲)
const GOOD := Color("7fe3a0")          # a cost lowered (the ▼)

# Class lighting, characters only
const FORTRESS := Color("ff3b30")
const TUMBLER := Color("2ad4ff")
const VOID := Color("a070ff")

# Neutral LOCK fill: not a number hue, not class lighting
const LOCK_FILL := Color("eadccb")

## Card family tints: ONE table, applied in the engine to one greyscale frame
## (ART-DECISIONS-001 Q3). PROVISIONAL starting point; they stay off the number
## hues so a card never reads as PULP, COVER, CRED or TRACE.
const FAMILY_TINT := {
	"CORE": Color("8db4d8"),      # steel blue
	"GEN": Color("d9944c"),       # copper
	"CUT": Color("c9b458"),       # brass
	"LONG": Color("9a86d6"),      # dusk violet
	"GREED": Color("8cc07a"),     # moss
	"RECKLESS": Color("e07a5a"),  # rust
	"RARE": Color("d9e2ea"),      # silver
	"JUNK": Color("7c8590"),      # slate
}


static func family_tint(family: String) -> Color:
	return FAMILY_TINT.get(family, FAMILY_TINT["JUNK"])


## WCAG relative luminance and contrast, for the 4.5:1 readability rule.
static func luminance(c: Color) -> float:
	var lin := func(v: float) -> float:
		return v / 12.92 if v <= 0.03928 else pow((v + 0.055) / 1.055, 2.4)
	return 0.2126 * lin.call(c.r) + 0.7152 * lin.call(c.g) + 0.0722 * lin.call(c.b)


static func contrast(a: Color, b: Color) -> float:
	var la := luminance(a)
	var lb := luminance(b)
	var hi := maxf(la, lb)
	var lo := minf(la, lb)
	return (hi + 0.05) / (lo + 0.05)
