class_name Fonts
## Saira, the one typeface of the new build (FONT-RESET-001, manifest FONT-001).
##
## The variable file's default instance is Thin, so every use goes through a
## FontVariation with wght and wdth set. Roles and sizes follow
## assets/fonts/README.md: labels (87.5 wide, 600, capitals), body (100, 400,
## never below 13 px), numbers (100, 600, tabular figures).

const SAIRA_PATH := "res://assets/fonts/Saira-Variable.ttf"
const MIN_BODY_SIZE := 13

static var _base: FontFile = null
static var _cache: Dictionary = {}


static func _tag(s: String) -> int:
	var b := s.to_ascii_buffer()
	return (b[0] << 24) | (b[1] << 16) | (b[2] << 8) | b[3]


static func _make(key: String, wght: float, wdth: float, tnum: bool, tracking: int) -> FontVariation:
	if _cache.has(key):
		return _cache[key]
	if _base == null:
		_base = load(SAIRA_PATH) as FontFile
	var fv := FontVariation.new()
	fv.base_font = _base
	fv.variation_opentype = {_tag("wght"): wght, _tag("wdth"): wdth}
	if tnum:
		fv.opentype_features = {_tag("tnum"): 1}
	fv.spacing_glyph = tracking
	_cache[key] = fv
	return fv


## Names, buttons, card names, plates. Use with capitals.
static func label() -> FontVariation:
	return _make("label", 600.0, 87.5, false, 1)


## Rules text, subroutine text, the log. Mixed case.
static func body() -> FontVariation:
	return _make("body", 400.0, 100.0, false, 0)


## LOCK, intents, VITAE, TRACE, COVER, CRED, BW. Tabular figures.
static func number() -> FontVariation:
	return _make("number", 600.0, 100.0, true, 0)


## Heavier numbers for the big readouts (COVER).
static func number_heavy() -> FontVariation:
	return _make("number_heavy", 700.0, 100.0, true, 0)
