class_name IceDB
extends RefCounted
## ICE definitions (CSA-07, CONSISTENCY-001a). The ICE records, each corporation's roster (Tier 1, Tier 2, Mini-Boss,
## Central Node), the fixed encounters (slice map, Rustler starts, puzzle formations), CRED reserves and PULP curves
## live in res://data/ice.json, the single authoritative source, checked by tools/csa/validate_ice.py. This class
## loads it and keeps the API every caller uses: DEFS, MAP, STARTS, PUZZLE_01, MINIBOSS, BOSS, BOSS_VICTORY_CRED,
## FOND_*, TIER1, TIER2, RESERVE, RESERVE_SPREAD, CURVES, CORPS, def(), is_tumbler(), slots().
## Edit ICE in the JSON, not here. The comments that sat on the old constants are in git history (before CSA-07 ICE);
## their decision IDs are in each record's "decisions" and their notes in "note".
##
## Record fields the engine reads: name, type (FORTRESS / TUMBLER / VOID), str, tier, recharge (RECHARGE-001: every
## Nth Corporation Response this ICE recharges and none of its subroutines fire), slots (TUMBLER: active window of the
## rotating pool "subs"; each Rustler turn after the first the window moves one step), subs (one list of effects per
## printed key, S1 first), and the optional ability, ability_text, str_floor, signature, signature_params,
## breach_heal, black, puzzle.
const DATA_PATH := "res://data/ice.json"
const SCHEMA := "panopticon.ice/1"
static var DATA: Dictionary = _load_data()
## Every ICE record, including experimental fixtures (status.design "experimental"), in file order.
static var DEFS: Dictionary = DATA.get("ice", {})
## The slice's HALCYON route (4 rows; the test default). Each node: kind, layers (ICE ids left to right + reserve).
static var MAP: Array = DATA.get("encounters", {}).get("slice_map", [])
## OPEN-003: each Rustler's own row-1 starting encounter.
static var STARTS: Dictionary = DATA.get("encounters", {}).get("starts", {})
## ICE-PUZZLE-001 / EXP-X014: the three Puzzle 01 test formations (experimental; Game._puzzle_node).
static var PUZZLE_01: Array = DATA.get("encounters", {}).get("puzzle_01", [])
static var _CORPS: Dictionary = DATA.get("corporations", {})
## MEMORY-LANE-001: each corporation's row-9 Mini-Boss. HEARTH-001: each corporation's Central Node (row 16).
static var MINIBOSS: Dictionary = _per_corp("miniboss")
static var BOSS: Dictionary = _per_corp("boss")
static var BOSS_VICTORY_CRED: Dictionary = _per_corp("boss_victory_cred")
## PURGE-001: the corporation PURGE limit and its rise per purge. Deliberately not shown to the Rustler.
static var CORPS: Dictionary = _corp_purge()
## FOND MEMORIES (MINIBOSS-002 working values), from MEMORY LANE's record: every FOND_EVERY-th completed Corporation
## Response, FOND_CARDS MEMORY cards go into the draw pile; MEMORY in hand at the end of your turn: -MEMORY_SHIELD SHIELD.
static var FOND_EVERY: int = int(DEFS.get("MEMORY_LANE", {}).get("signature_params", {}).get("every", 0))
static var FOND_CARDS: int = int(DEFS.get("MEMORY_LANE", {}).get("signature_params", {}).get("cards", 0))
static var MEMORY_SHIELD: int = int(DEFS.get("MEMORY_LANE", {}).get("signature_params", {}).get("memory_shield", 0))
## MAP-TIER-001: the ICE each tier draws from on the generated map (HALCYON; the only corporation built).
static var TIER1: Array = _CORPS.get("HALCYON", {}).get("tier1", [])
static var TIER2: Array = _CORPS.get("HALCYON", {}).get("tier2", [])
## PLAYTEST-ICE-001: the playtest formations by tier ({"T1": [[ICE, ...], ...], "T2": ...}); a formation is one layer.
static var PLAYTEST: Dictionary = _CORPS.get("HALCYON", {}).get("playtest", {})
## CRED-RESERVE-001: the generated map's CRED reserve bases and the per-run roll spread.
static var RESERVE: Dictionary = DATA.get("reserve", {})
static var RESERVE_SPREAD: float = float(DATA.get("reserve_spread", 0.0))
## PULP-002: PULP curves (a curve subroutine deals the next value of its sequence each Corporation Response).
static var CURVES: Dictionary = DATA.get("pulp_curves", {})

static func _load_data() -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
	if not parsed is Dictionary or String(parsed.get("schema", "")) != SCHEMA:
		push_error("IceDB: %s is missing or is not %s" % [DATA_PATH, SCHEMA])
		return {}
	var data: Dictionary = CardDB._whole_numbers(parsed)
	CardDB._freeze(data)
	return data

static func _per_corp(field: String) -> Dictionary:
	var out := {}
	for c in _CORPS:
		if _CORPS[c].has(field): out[c] = _CORPS[c][field]
	out.make_read_only()
	return out

static func _corp_purge() -> Dictionary:
	var out := {}
	for c in _CORPS:
		out[c] = {"purge_limit": int(_CORPS[c].purge_limit), "purge_step": int(_CORPS[c].purge_step)}
		out[c].make_read_only()
	out.make_read_only()
	return out

static func def(id: String) -> Dictionary:
	return DEFS[id]

static func design_status(id: String) -> String:
	## "approved", "playtest", "experimental" or "historical" (CSA-07; validated by tools/csa/validate_ice.py).
	return String(DEFS.get(id, {}).get("status", {}).get("design", ""))

static func is_detainer(id: String) -> bool:
	return DEFS[id].get("subtype", "") == "DETAINER"

static func detainers_in(ids: Array) -> int:
	var n := 0
	for id in ids:
		if is_detainer(id):
			n += 1
	return n

static func is_tumbler(id: String) -> bool:
	return DEFS[id].type == "TUMBLER"

static func slots(id: String) -> int:
	var d: Dictionary = DEFS[id]
	return mini(int(d.get("slots", d.subs.size())), d.subs.size())
