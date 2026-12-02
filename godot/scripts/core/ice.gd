class_name IceDB
extends RefCounted
## HALCYON ICE used by the slice. Source: REDLINE_ICE_CORP1.md §5, §6, §8.4 (working values).
## TUMBLER (replaces SIGYL, ROT-001): "subs" is the rotating pool and "slots" is how many are active at once.
## TUNE-001: STR +1 (OPENING) / +2 (T1, BLACK); PULP ×4/3 rounded up.
## Each Rustler turn after the first, the window moves one step (conveyor). TUMBLER pools are placeholders for playtest.

## RECHARGE-001 (designer 2026-11-29): "recharge": N. Every Nth Corporation Response this ICE goes through (the Nth,
## 2Nth…), it recharges and none of its subroutines fire. Fixed per ICE so players can learn it: Opening and Tier 1 ICE
## every 2 or 3 responses, Tier 2, Black ICE and the Mini-Boss every 4 or 5. Neighbours get different periods.
const DEFS := {
	# STRIP-001 (2026-11-21): core-loop values (docs/REDLINE_CORE_LOOP.md §3). STR +2 (STR-001), no passives,
	# fixed PULP (no curves or rolls), about a third less threat, no CORTEX, no BOOTING. COOKIE BANNER is about PULP.
	# Earlier values are in git history before this change.
	# FORM-002 (designer, 2026-11-21, after Playtest 8): every TRACE subroutine +2, every PULP subroutine +1.
	# SUB-001 (designer, 2026-11-21, after Playtest 9): 1–2 more subroutines per ICE, one with two effects,
	# new effects HARDEN, SHIELD_BREAK, RETALIATE, CORTEX back on VOIDs, DEADLOCK ×2 on two FORTRESSES.
	"ACCEPT_ALL": {"name": "ACCEPT ALL", "type": "TUMBLER", "str": 6, "tier": "OPENING", "recharge": 3, "slots": 1,
		"subs": [[{"k": "PULP", "v": 3}], [{"k": "PULP", "v": 2}, {"k": "INSERT", "card": "SPAM", "to": "draw", "v": 1}], [{"k": "PULP", "v": 3}]]},
	# OPEN-003 (designer 2026-12-01; ICE PROPOSED by Claude Code, working values): each Rustler's own starting encounter,
	# "the easiest encounter they'll ever face": one very basic FORTRESS, STR 2 (every starter deck can break it), one
	# small threat and one DEADLOCK, no BOOTING, no passive. Recharge 3 (weak ICE, RECHARGE-001).
	"WELCOME_MAT": {"name": "WELCOME MAT", "type": "FORTRESS", "str": 2, "tier": "OPENING", "recharge": 3,
		"subs": [[{"k": "PULP", "v": 1}], [{"k": "DEADLOCK"}]]},
	"PORCH_LIGHT": {"name": "PORCH LIGHT", "type": "FORTRESS", "str": 2, "tier": "OPENING", "recharge": 3,
		"subs": [[{"k": "TRACE", "v": 1}], [{"k": "DEADLOCK"}]]},
	"GARDEN_GATE": {"name": "GARDEN GATE", "type": "FORTRESS", "str": 2, "tier": "OPENING", "recharge": 3,
		"subs": [[{"k": "TRACE", "v": 2}], [{"k": "DEADLOCK"}]]},
	"REJECT_ALL": {"name": "REJECT ALL", "type": "TUMBLER", "str": 6, "tier": "OPENING", "recharge": 2, "slots": 1,
		"subs": [[{"k": "PULP", "v": 2}, {"k": "TRACE", "v": 2, "then": [{"k": "DISCARD", "v": 1}]}], [{"k": "DEADLOCK"}], [{"k": "HARDEN", "v": 1}], [{"k": "PULP", "v": 3}]]},
	# ICE-TYPE-002 (designer 2026-11-29): FORTRESSES have high STR and 2-3 subroutines, DEADLOCK included. Tier 1 ones
	# kept 3 subroutines and gained 2 STR; Tier 2 ones moved above Tier 1 (SMART LOCK's PULP 4 + DEADLOCK split in two).
	# Playtest values. MEMORY LANE is left as briefed (MEMORY-LANE-001).
	"COOKIE_WALL": {"name": "COOKIE WALL", "type": "FORTRESS", "str": 9, "tier": "T1", "recharge": 2,
		"subs": [[{"k": "TRACE", "v": 2, "then": [{"k": "PULP", "v": 2}]}], [{"k": "PULP", "v": 3}], [{"k": "DEADLOCK"}]]},
	"TERMS_OF_SERVICE": {"name": "TERMS OF SERVICE", "type": "FORTRESS", "str": 11, "tier": "T1", "recharge": 3,
		"subs": [[{"k": "INSERT", "card": "SPAM", "to": "discard", "v": 1}, {"k": "PULP", "v": 2}], [{"k": "RETALIATE", "v": 2}], [{"k": "DEADLOCK", "v": 2}]]},
	"AUTO_RENEW": {"name": "AUTO-RENEW", "type": "FORTRESS", "str": 9, "tier": "T1", "recharge": 3,
		"subs": [[{"k": "HARDEN", "v": 1}], [{"k": "PULP", "v": 2}, {"k": "BW_DRAIN", "v": 1}], [{"k": "DEADLOCK", "v": 2}]]},
	# TUNE-002 (Playtest 11): AMEND 2 → 1 and TERMS OF SERVICE PULP 4 → 3.
	# AMEND-001: CONSENT FORM supports TERMS OF SERVICE; its AMEND boosts the ICE to its right for that response.
	"CONSENT_FORM": {"name": "CONSENT FORM", "type": "TUMBLER", "str": 6, "tier": "T1", "recharge": 2, "slots": 2,
		"subs": [[{"k": "TRACE", "v": 3, "then": [{"k": "DISCARD", "v": 1}]}], [{"k": "DEADLOCK"}], [{"k": "AMEND", "v": 1}], [{"k": "HARDEN", "v": 1}], [{"k": "DEADLOCK"}]]},
	"CAPTCHA": {"name": "CAPTCHA", "type": "TUMBLER", "str": 6, "tier": "T1", "recharge": 2, "slots": 2,
		"subs": [[{"k": "DISCARD", "v": 1}], [{"k": "DEADLOCK"}], [{"k": "TRACE", "v": 3, "then": [{"k": "DISCARD", "v": 1}]}], [{"k": "BW_DRAIN", "v": 1}], [{"k": "DEADLOCK"}], [{"k": "TRACE", "v": 4, "then": [{"k": "HARDEN", "v": 1}]}]]},
	"DOORBELL_CAM": {"name": "DOORBELL CAM", "type": "VOID", "str": 5, "tier": "T1", "recharge": 3,
		"subs": [[{"k": "PULP", "v": 4}], [{"k": "TRACE", "v": 2, "then": [{"k": "CORTEX", "v": 1}]}], [{"k": "TRACE", "v": 3, "then": [{"k": "PULP", "v": 2}]}], [{"k": "DEADLOCK"}]]},
	"HOUSE_CALL": {"name": "HOUSE CALL", "type": "VOID", "str": 9, "tier": "BLACK", "recharge": 5, "black": true,
		"subs": [[{"k": "PULP", "v": 5}], [{"k": "PULP", "v": 5}]]},
	"FREE_TRIAL": {"name": "FREE TRIAL", "type": "TUMBLER", "str": 4, "tier": "T2", "recharge": 4, "slots": 2, "ability": "REBOOT_SPAM", "ability_text": "Whenever you REBOOT: INSERT 1 SPAM into draw.", "subs": [[{"k": "TRACE", "v": 2, "trace_mode": "STANDARD"}], [{"k": "DEADLOCK"}], [{"k": "PULP", "v": 3, "pulp_mode": "CHARGE"}], [{"k": "DEADLOCK"}]]},
	# MAP-TIER-001 / MAP-TIER-001a / ESCAPE-ICE-001 (designer 2026-11-28): HALCYON's Tier 2 roster, placed on row 9's
	# ordinary ICE Nodes and rows 10–15 of the generated map. Sources: REDLINE_ICE_CORP1.md §5 Tier 2 table and the former
	# escape ICE (REDLINE_UPGRADES_EVENTS_ESCAPE.md §4). Working values, designer's "quickest method" (2026-11-28): the doc
	# values plus STR-001 (+2 STR) and FORM-002 (TRACE +2, PULP +1); no SUB-001 subroutines invented. Reactive abilities
	# held (designer 2026-11-28) except DEADBOLT's STR floor; SMART LOCK's +1 STR is ENTRENCH, reserved for THE GRID.
	# PANIC BUTTON's TRACER goes into the draw pile (designer 2026-11-28; the doc said hand). Tier 2 attack variants: ICE-SUB-EXP-001b.
	"SMART_LOCK": {"name": "SMART LOCK", "type": "FORTRESS", "str": 12, "tier": "T2", "recharge": 5,
		"subs": [[{"k": "PULP", "v": 0, "pulp_mode": "STR"}], [{"k": "DEADLOCK"}]]},
	"PANIC_ROOM": {"name": "PANIC ROOM", "type": "FORTRESS", "str": 11, "tier": "T2", "recharge": 4,
		"subs": [[{"k": "PULP", "v": 3, "pulp_mode": "CHARGE"}], [{"k": "DEADLOCK"}], [{"k": "DEADLOCK"}]]},
	"LOYALTY_PROGRAM": {"name": "LOYALTY PROGRAM", "type": "TUMBLER", "str": 5, "tier": "T2", "recharge": 5,
		"subs": [[{"k": "INSERT", "card": "SPAM", "to": "draw", "v": 1}], [{"k": "TRACE", "v": 3, "trace_mode": "SPOOF", "then": [{"k": "CORTEX", "v": 1}]}, {"k": "DEADLOCK"}]]},
	"FIRMWARE_UPDATE": {"name": "FIRMWARE UPDATE", "type": "TUMBLER", "str": 6, "tier": "T2", "recharge": 4,
		"subs": [[{"k": "PURGE_ALL"}], [{"k": "PULP", "v": 4, "pulp_mode": "PROGRAM"}], [{"k": "DEADLOCK"}]]},
	"NANNY_CAM": {"name": "NANNY CAM", "type": "VOID", "str": 5, "tier": "T2", "recharge": 5,
		"subs": [[{"k": "PULP", "v": 0, "pulp_mode": "STR"}], [{"k": "TRACE", "v": 4, "trace_mode": "THRESHOLD", "then": [{"k": "PULP", "v": 3}]}, {"k": "DEADLOCK"}]]},
	"HOME_ASSISTANT": {"name": "HOME ASSISTANT", "type": "VOID", "str": 6, "tier": "T2", "recharge": 4,
		"subs": [[{"k": "CORTEX", "v": 1}], [{"k": "PULP", "v": 2, "pulp_mode": "DEADLOCK"}, {"k": "DEADLOCK"}]]},
	"REPO_DRONE": {"name": "REPO DRONE", "type": "VOID", "str": 5, "tier": "T2", "recharge": 5,
		"subs": [[{"k": "PULP", "v": 4, "pulp_mode": "PROGRAM"}], [{"k": "PULP", "v": 2, "pulp_mode": "DEADLOCK"}, {"k": "DEADLOCK"}]]},
	"ALARM_PANEL": {"name": "ALARM PANEL", "type": "TUMBLER", "str": 5, "tier": "T2", "recharge": 4,
		"subs": [[{"k": "TRACE", "v": 4, "trace_mode": "THRESHOLD", "then": [{"k": "PULP", "v": 3}]}], [{"k": "DEADLOCK"}]]},
	"MOTION_SENSOR": {"name": "MOTION SENSOR", "type": "VOID", "str": 5, "tier": "T2", "recharge": 5,
		# PT23-FB-003 (designer 2026-12-02: "motion sensor should have a cortex subroutine added to it"): S2 CORTEX 1.
		"subs": [[{"k": "PULP", "v": 4, "pulp_mode": "PROGRAM"}, {"k": "DEADLOCK"}], [{"k": "CORTEX", "v": 1}]]},
	"DEADBOLT": {"name": "DEADBOLT", "type": "FORTRESS", "str": 12, "tier": "T2", "recharge": 4, "str_floor": 3,
		"ability_text": "Its STR can't be reduced below 3.",
		"subs": [[{"k": "PULP", "v": 2, "pulp_mode": "DEADLOCK"}], [{"k": "DEADLOCK"}]]},
	"PANIC_BUTTON": {"name": "PANIC BUTTON", "type": "TUMBLER", "str": 4, "tier": "T2", "recharge": 5,
		"subs": [[{"k": "INSERT", "card": "TRACER", "to": "draw", "v": 1}], [{"k": "DEADLOCK"}]]},
	# MEMORY-LANE-001 (designer brief 2026-11-28; MINIBOSS-002): HALCYON's row-9 mini-boss, one FORTRESS, printed values as
	# approved (no tier-wide increase). S2 is one compound key: its SPAM goes in whether or not the TRACE lands. S5 needs
	# two breaks. FOND MEMORIES is its signature attack (Game._fond_memories): not a subroutine, can't be broken or
	# disabled. Avatar: its own designer art (avatars/MEMORY_LANE_lethal.png, BOSS-AVATAR-001), found by its id.
	"MEMORY_LANE": {"name": "MEMORY LANE", "type": "FORTRESS", "str": 8, "tier": "MINIBOSS", "recharge": 5,
		"signature": "FOND_MEMORIES",
		"subs": [[{"k": "PULP", "v": 3}], [{"k": "TRACE", "v": 2}, {"k": "INSERT", "card": "SPAM", "to": "draw", "v": 1}],
			[{"k": "HARDEN", "v": 1}], [{"k": "PULP", "v": 4}], [{"k": "DEADLOCK", "v": 2}]]},
	# HEARTH-001 (designer brief 2026-11-29; ICE-007 identity, GUARD-001): HALCYON's Central Node, one layer, three ICE left
	# to right. First-playtest printed values, no tier-wide increase. SMART SPEAKER's SPAM and TRACE are separate keys.
	# THERMOSTAT S2 is GUARD 3, linked to THE HEARTH's 4th key (pool index 3): breaking that key while GUARD is active and
	# unbroken costs one immediate PULP 3 (Game._guard_check); GUARD never fires on its own. THE HEARTH: standard VOID
	# reveal; S1's DISCARD needs some of S1's own TRACE to land (RIDER-001); S3 and S4 are separate one-break DEADLOCKs.
	# "breach_heal": surviving the BREACH sets VITAE to max once. Recharge periods are an interpretation (RECHARGE-001's
	# 4–5 for the hardest ICE, neighbours different); ICE-007's THERMOSTAT boost and HEARTH growth are replaced.
	"SMART_SPEAKER": {"name": "SMART SPEAKER", "type": "TUMBLER", "str": 3, "tier": "BOSS", "recharge": 4, "slots": 2,
		"subs": [[{"k": "INSERT", "card": "SPAM", "to": "draw", "v": 1}], [{"k": "TRACE", "v": 2}]]},
	"THERMOSTAT": {"name": "THERMOSTAT", "type": "TUMBLER", "str": 3, "tier": "BOSS", "recharge": 5, "slots": 2,
		"subs": [[{"k": "PULP", "v": 2}], [{"k": "GUARD", "v": 3, "link": "THE_HEARTH", "link_sub": 3}]]},
	"THE_HEARTH": {"name": "THE HEARTH", "type": "VOID", "str": 6, "tier": "BOSS", "recharge": 4, "breach_heal": true,
		"subs": [[{"k": "TRACE", "v": 3, "then": [{"k": "DISCARD", "v": 1}]}], [{"k": "PULP", "v": 3}], [{"k": "DEADLOCK"}], [{"k": "DEADLOCK"}]]},
	# CONSISTENCY-001a (designer 2026-11-27): experimental. CHAIN_PULP fires off the Rustler's CHAIN bonus, and CHAIN is parked
	# (CHAIN-PARK-001); not on any map until redesigned. ICE data moves to a canonical record in CSA-07.
	"PATTERN_ANALYSIS": {"name": "PATTERN ANALYSIS", "status": "experimental", "type": "VOID", "str": 4, "tier": "T2", "recharge": 5, "ability": "CHAIN_PULP", "subs": [[{"k": "PULP", "v": 3}], [{"k": "DEADLOCK"}]]},
	"RECURRING_DREAM": {"name": "RECURRING DREAM", "type": "TUMBLER", "str": 4, "tier": "T2", "recharge": 4, "slots": 2, "ability": "REBOOT_FORGET", "subs": [[{"k": "FORGET", "v": 1}], [{"k": "TRACE", "v": 2}], [{"k": "DEADLOCK"}]]},
	# ICE-PUZZLE-001 / EXP-X014 (designer 2026-12-01): EXPERIMENTAL test-formation fixtures, not live ICE definitions. The
	# formations (STR, subroutine order, links) are the Experimentation Bible's EXP-S058–060; do not tune here without
	# designer review. Fixture values confirmed by the designer 2026-12-01: TUMBLER supports show both keys (2 of 2 slots),
	# recharge FORTRESS 3, 01B AMPLIFY support 2, 01C GUARD support 3 / AMPLIFY support 2. Names are placeholders.
	# AMPLIFY "link" names the FORTRESS it boosts; GUARD "link"/"link_sub" the ICE and printed key it protects (S1 = 0).
	"PZ01_FORTRESS": {"name": "PUZZLE FORTRESS", "status": "experimental", "puzzle": "ICE-PUZZLE-001", "type": "FORTRESS", "str": 7, "tier": "T1", "recharge": 3,
		"subs": [[{"k": "PULP", "v": 0, "pulp_mode": "STR"}], [{"k": "DEADLOCK"}]]},
	"PZ01B_AMPLIFIER": {"name": "PUZZLE AMPLIFIER", "status": "experimental", "puzzle": "ICE-PUZZLE-001", "type": "TUMBLER", "str": 3, "tier": "T1", "recharge": 2, "slots": 2,
		"subs": [[{"k": "AMPLIFY", "v": 2, "link": "PZ01_FORTRESS"}], [{"k": "DEADLOCK"}]]},
	"PZ01C_GUARD": {"name": "PUZZLE GUARD", "status": "experimental", "puzzle": "ICE-PUZZLE-001", "type": "TUMBLER", "str": 3, "tier": "T1", "recharge": 3, "slots": 2,
		"subs": [[{"k": "GUARD", "v": 3, "link": "PZ01C_AMPLIFIER", "link_sub": 0}], [{"k": "DEADLOCK"}]]},
	"PZ01C_AMPLIFIER": {"name": "PUZZLE AMPLIFIER", "status": "experimental", "puzzle": "ICE-PUZZLE-001", "type": "TUMBLER", "str": 3, "tier": "T1", "recharge": 2, "slots": 2,
		"subs": [[{"k": "AMPLIFY", "v": 2, "link": "PZ01C_FORTRESS"}], [{"k": "DEADLOCK"}]]},
	"PZ01C_FORTRESS": {"name": "PUZZLE FORTRESS", "status": "experimental", "puzzle": "ICE-PUZZLE-001", "type": "FORTRESS", "str": 6, "tier": "T1", "recharge": 3,
		"subs": [[{"k": "PULP", "v": 0, "pulp_mode": "STR"}], [{"k": "DEADLOCK"}]]},
}

## ICE-PUZZLE-001 / EXP-X014: the three Puzzle 01 test formations, easy → intermediate → hard (left to right, main rightmost).
## Fixed CRED reserve 15 each (designer 2026-12-01; not rolled). EXPERIMENTAL: a cleared puzzle Node gives no card or CAP
## reward, so a sequential run carries only VITAE, SHIELD, TRACE and CRED. Placement: Game._puzzle_node.
const PUZZLE_01 := [
	{"id": "EXP-S058", "name": "PUZZLE 01A", "ice": ["PZ01_FORTRESS"], "reserve": 15},
	{"id": "EXP-S059", "name": "PUZZLE 01B", "ice": ["PZ01B_AMPLIFIER", "PZ01_FORTRESS"], "reserve": 15},
	{"id": "EXP-S060", "name": "PUZZLE 01C", "ice": ["PZ01C_GUARD", "PZ01C_AMPLIFIER", "PZ01C_FORTRESS"], "reserve": 15},
]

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

## OPEN-003 (designer 2026-12-01): each Rustler's own starting point on row 1, always offered to that Rustler beside
## COOKIE BANNER and, on a three-start map, another Rustler's start. One layer, one basic FORTRESS, the Opening reserve.
## Generalist WELCOME MAT (PULP 1), ECHO PORCH LIGHT (TRACE 1: LOW PROFILE makes it 0), RIOT GARDEN GATE (TRACE 2, which
## REDLINER likes). VECTOR isn't playable in this build; it would use WELCOME MAT.
const STARTS := {
	"GENERALIST": {"id": "WELCOME_MAT", "kind": "ICE", "name": "WELCOME MAT", "opening": true,
		"layers": [{"ice": ["WELCOME_MAT"], "reserve": 23}]},
	"ECHO": {"id": "PORCH_LIGHT", "kind": "ICE", "name": "PORCH LIGHT", "opening": true,
		"layers": [{"ice": ["PORCH_LIGHT"], "reserve": 23}]},
	"RIOT": {"id": "GARDEN_GATE", "kind": "ICE", "name": "GARDEN GATE", "opening": true,
		"layers": [{"ice": ["GARDEN_GATE"], "reserve": 23}]},
}

## MEMORY-LANE-001: each corporation's row-9 mini-boss (one layer, its one ICE). Only HALCYON's is built.
const MINIBOSS := {"HALCYON": "MEMORY_LANE"}
## HEARTH-001: each corporation's Central Node (row 16): one layer, its ICE left to right. Only HALCYON's is built.
const BOSS := {"HALCYON": {"name": "THE HEARTH", "ice": ["SMART_SPEAKER", "THERMOSTAT", "THE_HEARTH"]}}
## HEARTH-001: CRED for beating the boss (the encounter ends after its BREACH; DEADLOCK-PAIN-001), once, on top of
## extraction and the normal rewards.
const BOSS_VICTORY_CRED := {"HALCYON": 100}
## FOND MEMORIES (MINIBOSS-002 working values): every FOND_EVERY-th completed Corporation Response, FOND_CARDS
## MEMORY cards go into the draw pile. MEMORY in hand at the end of your turn: −MEMORY_SHIELD SHIELD each.
const FOND_EVERY := 2
const FOND_CARDS := 2
const MEMORY_SHIELD := 2

## MAP-TIER-001: the ICE each tier draws from on the generated map (Core Rules §10.1). Tier 1 Nodes reuse the slice
## encounters (`IceDB.MAP` rows 2–4); Tier 2 Nodes are built from TIER2 mains, with a TIER1 support beside the main in layer 2.
const TIER1 := ["COOKIE_WALL", "TERMS_OF_SERVICE", "AUTO_RENEW", "CONSENT_FORM", "CAPTCHA", "DOORBELL_CAM"]
const TIER2 := ["SMART_LOCK", "PANIC_ROOM", "LOYALTY_PROGRAM", "FIRMWARE_UPDATE", "NANNY_CAM", "HOME_ASSISTANT",
	"REPO_DRONE", "FREE_TRIAL", "ALARM_PANEL", "MOTION_SENSOR", "DEADBOLT", "PANIC_BUTTON"]
## CRED-RESERVE-001 (designer 2026-11-28): the generated map's CRED reserves. Bases are ICE Corp 1 §8.2 (UPL-008)
## with PACE-008's +50% per layer; each layer's reserve is round(base × a factor between 1 − SPREAD and 1 + SPREAD),
## rolled once per run when the map is built. The Opening Node is fixed. A stand-in Mini-Boss or boss shares its
## base across its layers. The four-row slice map (IceDB.MAP, the test default) keeps its fixed reserves.
## HEARTH-001: THE HEARTH's single-layer baseline is 80 (64–96 after the roll).
const RESERVE := {"OPENING": 23, "T1": [15, 23], "T2": [23, 30], "MINIBOSS": 53, "BOSS": 80}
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
