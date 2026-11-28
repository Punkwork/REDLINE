class_name IceDB
extends RefCounted
## HALCYON ICE used by the slice. Source: REDLINE_ICE_CORP1.md §5, §6, §8.4 (working values).
## TUMBLER (replaces SIGYL, ROT-001): "subs" is the rotating pool and "slots" is how many are active at once.
## TUNE-001: STR +1 (OPENING) / +2 (T1, BLACK); PULP ×4/3 rounded up.
## Each Rustler turn after the first, the window moves one step (conveyor). TUMBLER pools are placeholders for playtest.

const DEFS := {
	# STRIP-001 (2026-11-21): core-loop values (docs/REDLINE_CORE_LOOP.md §3). STR +2 (STR-001), no passives,
	# fixed PULP (no curves or rolls), about a third less threat, no CORTEX, no BOOTING. COOKIE BANNER is about PULP.
	# Earlier values are in git history before this change.
	# FORM-002 (designer, 2026-11-21, after Playtest 8): every TRACE subroutine +2, every PULP subroutine +1.
	# SUB-001 (designer, 2026-11-21, after Playtest 9): 1–2 more subroutines per ICE, one with two effects,
	# new effects HARDEN, SHIELD_BREAK, RETALIATE, CORTEX back on VOIDs, DEADLOCK ×2 on two FORTRESSES.
	"ACCEPT_ALL": {"name": "ACCEPT ALL", "type": "TUMBLER", "str": 6, "tier": "OPENING", "slots": 1,
		"subs": [[{"k": "PULP", "v": 3}], [{"k": "PULP", "v": 2}, {"k": "INSERT", "card": "SPAM", "to": "draw", "v": 1}], [{"k": "PULP", "v": 3}]]},
	"REJECT_ALL": {"name": "REJECT ALL", "type": "TUMBLER", "str": 6, "tier": "OPENING", "slots": 1,
		"subs": [[{"k": "PULP", "v": 2}, {"k": "TRACE", "v": 2, "then": [{"k": "DISCARD", "v": 1}]}], [{"k": "DEADLOCK"}], [{"k": "HARDEN", "v": 1}], [{"k": "PULP", "v": 3}]]},
	"COOKIE_WALL": {"name": "COOKIE WALL", "type": "FORTRESS", "str": 7, "tier": "T1",
		"subs": [[{"k": "PULP", "v": 2}], [{"k": "TRACE", "v": 2, "then": [{"k": "PULP", "v": 2}]}], [{"k": "SHIELD_BREAK"}], [{"k": "PULP", "v": 3}], [{"k": "DEADLOCK"}]]},
	"TERMS_OF_SERVICE": {"name": "TERMS OF SERVICE", "type": "FORTRESS", "str": 9, "tier": "T1",
		"subs": [[{"k": "PULP", "v": 3}], [{"k": "INSERT", "card": "SPAM", "to": "discard", "v": 1}, {"k": "PULP", "v": 2}], [{"k": "RETALIATE", "v": 2}], [{"k": "PULP", "v": 3}], [{"k": "DEADLOCK", "v": 2}]]},
	"AUTO_RENEW": {"name": "AUTO-RENEW", "type": "FORTRESS", "str": 7, "tier": "T1",
		"subs": [[{"k": "PULP", "v": 2}], [{"k": "HARDEN", "v": 1}], [{"k": "PULP", "v": 2}, {"k": "BW_DRAIN", "v": 1}], [{"k": "PULP", "v": 3}], [{"k": "DEADLOCK", "v": 2}]]},
	# TUNE-002 (Playtest 11): AMEND 2 → 1 and TERMS OF SERVICE PULP 4 → 3.
	# AMEND-001: CONSENT FORM supports TERMS OF SERVICE; its AMEND boosts the ICE to its right for that response.
	"CONSENT_FORM": {"name": "CONSENT FORM", "type": "TUMBLER", "str": 6, "tier": "T1", "slots": 2,
		"subs": [[{"k": "TRACE", "v": 3, "then": [{"k": "DISCARD", "v": 1}]}], [{"k": "DEADLOCK"}], [{"k": "AMEND", "v": 1}], [{"k": "HARDEN", "v": 1}], [{"k": "DEADLOCK"}]]},
	"CAPTCHA": {"name": "CAPTCHA", "type": "TUMBLER", "str": 6, "tier": "T1", "slots": 2,
		"subs": [[{"k": "DISCARD", "v": 1}], [{"k": "DEADLOCK"}], [{"k": "TRACE", "v": 3, "then": [{"k": "DISCARD", "v": 1}]}], [{"k": "BW_DRAIN", "v": 1}], [{"k": "DEADLOCK"}], [{"k": "TRACE", "v": 4, "then": [{"k": "HARDEN", "v": 1}]}]]},
	"DOORBELL_CAM": {"name": "DOORBELL CAM", "type": "VOID", "str": 5, "tier": "T1",
		"subs": [[{"k": "PULP", "v": 4}], [{"k": "TRACE", "v": 2, "then": [{"k": "CORTEX", "v": 1}]}], [{"k": "TRACE", "v": 3, "then": [{"k": "PULP", "v": 2}]}], [{"k": "DEADLOCK"}]]},
	"HOUSE_CALL": {"name": "HOUSE CALL", "type": "VOID", "str": 9, "tier": "BLACK", "black": true,
		"subs": [[{"k": "PULP", "v": 5}], [{"k": "PULP", "v": 5}]]},
	"FREE_TRIAL": {"name": "FREE TRIAL", "type": "TUMBLER", "str": 4, "tier": "T2", "slots": 2, "ability": "REBOOT_SPAM", "ability_text": "Whenever you REBOOT: INSERT 1 SPAM into draw.", "subs": [[{"k": "TRACE", "v": 2}], [{"k": "DEADLOCK"}], [{"k": "PULP", "v": 3}], [{"k": "DEADLOCK"}]]},
	# MAP-TIER-001 / MAP-TIER-001a / ESCAPE-ICE-001 (designer 2026-11-28): HALCYON's Tier 2 roster, placed on row 9's
	# ordinary ICE Nodes and rows 10–15 of the generated map. Sources: REDLINE_ICE_CORP1.md §5 Tier 2 table and the former
	# escape ICE (REDLINE_UPGRADES_EVENTS_ESCAPE.md §4). Working values, designer's "quickest method" (2026-11-28): the doc
	# values plus STR-001 (+2 STR) and FORM-002 (TRACE +2, PULP +1); no SUB-001 subroutines invented. Reactive abilities
	# held (designer 2026-11-28) except DEADBOLT's STR floor; SMART LOCK's +1 STR is ENTRENCH, reserved for THE GRID.
	# PANIC BUTTON's TRACER goes into the draw pile (designer 2026-11-28; the doc said hand). FREE TRIAL is unchanged.
	"SMART_LOCK": {"name": "SMART LOCK", "type": "FORTRESS", "str": 8, "tier": "T2",
		"subs": [[{"k": "PULP", "v": 4}, {"k": "DEADLOCK"}]]},
	"PANIC_ROOM": {"name": "PANIC ROOM", "type": "FORTRESS", "str": 6, "tier": "T2",
		"subs": [[{"k": "PULP", "v": 5}], [{"k": "DEADLOCK"}], [{"k": "DEADLOCK"}]]},
	"LOYALTY_PROGRAM": {"name": "LOYALTY PROGRAM", "type": "TUMBLER", "str": 5, "tier": "T2",
		"subs": [[{"k": "INSERT", "card": "SPAM", "to": "draw", "v": 1}], [{"k": "TRACE", "v": 4}, {"k": "DEADLOCK"}]]},
	"FIRMWARE_UPDATE": {"name": "FIRMWARE UPDATE", "type": "TUMBLER", "str": 6, "tier": "T2",
		"subs": [[{"k": "PURGE_ALL"}], [{"k": "PULP", "v": 4}], [{"k": "DEADLOCK"}]]},
	"NANNY_CAM": {"name": "NANNY CAM", "type": "VOID", "str": 5, "tier": "T2",
		"subs": [[{"k": "PULP", "v": 4}], [{"k": "TRACE", "v": 4}, {"k": "DEADLOCK"}]]},
	"HOME_ASSISTANT": {"name": "HOME ASSISTANT", "type": "VOID", "str": 6, "tier": "T2",
		"subs": [[{"k": "CORTEX", "v": 1}], [{"k": "PULP", "v": 3}, {"k": "DEADLOCK"}]]},
	"REPO_DRONE": {"name": "REPO DRONE", "type": "VOID", "str": 5, "tier": "T2",
		"subs": [[{"k": "PULP", "v": 5}], [{"k": "PULP", "v": 5}, {"k": "DEADLOCK"}]]},
	"ALARM_PANEL": {"name": "ALARM PANEL", "type": "TUMBLER", "str": 5, "tier": "T2",
		"subs": [[{"k": "TRACE", "v": 5}], [{"k": "DEADLOCK"}]]},
	"MOTION_SENSOR": {"name": "MOTION SENSOR", "type": "VOID", "str": 5, "tier": "T2",
		"subs": [[{"k": "PULP", "v": 4}, {"k": "DEADLOCK"}]]},
	"DEADBOLT": {"name": "DEADBOLT", "type": "FORTRESS", "str": 8, "tier": "T2", "str_floor": 3,
		"ability_text": "Its STR can't be reduced below 3.",
		"subs": [[{"k": "PULP", "v": 5}], [{"k": "DEADLOCK"}]]},
	"PANIC_BUTTON": {"name": "PANIC BUTTON", "type": "TUMBLER", "str": 4, "tier": "T2",
		"subs": [[{"k": "INSERT", "card": "TRACER", "to": "draw", "v": 1}], [{"k": "DEADLOCK"}]]},
	# HEARTH-001 (designer brief 2026-11-28; ICE-007 identity, GUARD-001 protection): THE HEARTH, HALCYON's Central Node,
	# one layer of three ICE. First-playtest profile, printed values used as given (no tier-wide STR/FORM increase on top;
	# runtime modifiers still apply). Replaces ICE Corp 1 §7's THERMOSTAT +1 STR and THE HEARTH's +1 STR per response.
	# GUARD: no effect of its own in any response or PARTING SHOT; a successful break of the linked key ("link": the
	# encounter's first ICE with that id, key by printed index) while this key is active and unbroken deals PULP v at once.
	# "breach_heal": on this ICE's encounter BREACH (if the Rustler survives), VITAE is set to max once.
	"SMART_SPEAKER": {"name": "SMART SPEAKER", "type": "TUMBLER", "str": 3, "tier": "BOSS", "slots": 2,
		"subs": [[{"k": "INSERT", "card": "SPAM", "to": "draw", "v": 1}], [{"k": "TRACE", "v": 2}]]},
	"THERMOSTAT": {"name": "THERMOSTAT", "type": "TUMBLER", "str": 3, "tier": "BOSS", "slots": 2,
		"subs": [[{"k": "PULP", "v": 2}], [{"k": "GUARD", "v": 3, "link": {"ice": "THE_HEARTH", "sub": 3}}]]},
	"THE_HEARTH": {"name": "THE HEARTH", "type": "VOID", "str": 6, "tier": "BOSS", "breach_heal": true,
		"subs": [[{"k": "TRACE", "v": 3, "then": [{"k": "DISCARD", "v": 1}]}], [{"k": "PULP", "v": 3}], [{"k": "DEADLOCK"}], [{"k": "DEADLOCK"}]]},
	# CONSISTENCY-001a (designer 2026-11-27): experimental. CHAIN_PULP fires off the Rustler's CHAIN bonus, and CHAIN is parked
	# (CHAIN-PARK-001); not on any map until redesigned. ICE data moves to a canonical record in CSA-07.
	"PATTERN_ANALYSIS": {"name": "PATTERN ANALYSIS", "status": "experimental", "type": "VOID", "str": 4, "tier": "T2", "ability": "CHAIN_PULP", "subs": [[{"k": "PULP", "v": 3}], [{"k": "DEADLOCK"}]]},
	"RECURRING_DREAM": {"name": "RECURRING DREAM", "type": "TUMBLER", "str": 4, "tier": "T2", "slots": 2, "ability": "REBOOT_FORGET", "subs": [[{"k": "FORGET", "v": 1}], [{"k": "TRACE", "v": 2}], [{"k": "DEADLOCK"}]]},
}

## The slice's HALCYON route: 4 rows. Each node: kind, layers (each layer = list of ICE ids left→right + reserve).
const MAP := [
	[{"id": "COOKIE_BANNER", "kind": "ICE", "name": "COOKIE BANNER", "opening": true,
		"layers": [{"ice": ["ACCEPT_ALL", "REJECT_ALL"], "reserve": 23}], "next": [0, 1]}],
	[{"id": "N2A", "kind": "ICE", "name": "CAPTCHA", "layers": [{"ice": ["AUTO_RENEW", "CAPTCHA"], "reserve": 15}], "next": [0, 1]},
	 {"id": "N2B", "kind": "ICE", "name": "CONSENT WALL",
		"layers": [{"ice": ["COOKIE_WALL"], "reserve": 15}], "next": [0, 1]}],
	[{"id": "N3A", "kind": "SAFEHOUSE", "name": "SAFEHOUSE", "next": [0]},
	 {"id": "N3B", "kind": "ICE", "name": "DOORBELL",
		"layers": [{"ice": ["DOORBELL_CAM"], "reserve": 15}], "next": [0]}],
	[{"id": "N4", "kind": "ICE", "name": "TERMS & CONDITIONS",
		"layers": [{"ice": ["CONSENT_FORM", "TERMS_OF_SERVICE"], "reserve": 15}], "next": []}],
]

## MAP-TIER-001: the ICE each tier draws from on the generated map (Core Rules §10.1). Tier 1 Nodes reuse the slice
## encounters (`IceDB.MAP` rows 2–4); Tier 2 Nodes are built from TIER2 mains, with a TIER1 support beside the main in layer 2.
const TIER1 := ["COOKIE_WALL", "TERMS_OF_SERVICE", "AUTO_RENEW", "CONSENT_FORM", "CAPTCHA", "DOORBELL_CAM"]
const TIER2 := ["SMART_LOCK", "PANIC_ROOM", "LOYALTY_PROGRAM", "FIRMWARE_UPDATE", "NANNY_CAM", "HOME_ASSISTANT",
	"REPO_DRONE", "FREE_TRIAL", "ALARM_PANEL", "MOTION_SENSOR", "DEADBOLT", "PANIC_BUTTON"]
## CRED-RESERVE-001 (designer 2026-11-28): the generated map's CRED reserves. Bases are ICE Corp 1 §8.2 (UPL-008)
## with PACE-008's +50% per layer; each layer's reserve is round(base × a factor between 1 − SPREAD and 1 + SPREAD),
## rolled once per run when the map is built. The Opening Node is fixed. A stand-in Mini-Boss or boss shares its
## base across its layers. The four-row slice map (IceDB.MAP, the test default) keeps its fixed reserves.
## HEARTH-001: the boss is one layer (THE HEARTH) with an 80 CRED base, so its reserve rolls 64–96.
const RESERVE := {"OPENING": 23, "T1": [15, 23], "T2": [23, 30], "MINIBOSS": 53, "BOSS": 80}
## HEARTH-001: each corporation's Central Node layer (ICE left → right) and its victory payout, paid once after the
## Rustler survives the PARTING SHOT, on top of extracted CRED and the normal Central Node rewards.
const CENTRAL := {"HALCYON": {"name": "THE HEARTH", "ice": ["SMART_SPEAKER", "THERMOSTAT", "THE_HEARTH"], "victory_cred": 100}}
const RESERVE_SPREAD := 0.2

## PULP-002: PULP curves, on the harder FORTRESSES (COOKIE WALL: B; TERMS OF SERVICE: C). A is defined for later ICE.
## A curve subroutine deals the next value of its sequence each Corporation Response
## (looping after 9). A and C run in order; B's 9 values are shuffled for each ICE, so the order is random.
const CURVES := {
	"A": {"name": "SEQUENTIAL", "seq": [2, 3, 4, 2, 3, 4, 2, 3, 4]},   # 27 over 9 turns
	"B": {"name": "RANDOM", "seq": [5, 3, 2, 6, 2, 3, 6, 2, 1]},       # 30 over 9 turns, shuffled per ICE
	"C": {"name": "HAMMER", "seq": [4, 3, 4, 9, 3, 4, 3, 8, 2]},       # 40 over 9 turns
}

## PURGE-001: at the start of its turn, a corporation that counts this many virus counters across the
## encounter's ICE PURGES them all instead of taking its turn. The limit rises after each purge (per encounter).
## Deliberately not shown to the Rustler.
const CORPS := {"HALCYON": {"purge_limit": 10, "purge_step": 5}}

static func def(id: String) -> Dictionary:
	return DEFS[id]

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
