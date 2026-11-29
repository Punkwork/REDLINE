extends RefCounted
## HALCYON-REVEAL-001: reproducible entry points for the two HALCYON encounter reveals (tests and fixtures).
##   sentinel()  MEMORY LANE: tests/memory_lane_fixture.gd's row-9 entry (map 0, seed 9101), entered.
##   core()      THE HEARTH: the same run standing on row 15, entering the Central Node (map 0, row 16).
##   core3()     core() with the Central Node's first layer given three Tier 1 ICE before entry, to check the
##               formation follows the encounter's own left-to-right order with three windows. TEST DATA ONLY:
##               SMART SPEAKER, THERMOSTAT and THE HEARTH (ICE Corp 1 §7) are not in the engine yet.
## READY RIG installs FORTRESS ICEPICK on entry (as memory_lane_fixture.gd does).

const ML := preload("res://tests/memory_lane_fixture.gd")
const CORE3 := ["CAPTCHA", "CONSENT_FORM", "TERMS_OF_SERVICE"]

static func sentinel() -> Game:
	var g := ML.before_entry()
	ML.enter(g)
	return g

static func before_core() -> Game:
	var g := ML.before_entry()
	g.row = 14
	g.path = []
	for r in 15: g.path.append(String(g.map_rows[r][0].id))
	g.available = [0]
	g.phase = "MAP"
	return g

static func enter_core(g: Game) -> void:
	g.enter_node(0)
	if g.phase == "READY_RIG":
		var pick := -1
		for u in g.pending.get("options", []):
			if String(g._find(g.draw_pile, u).id) == "FORTRESS_ICEPICK": pick = u
		if pick >= 0: g.choose_ready_rig(pick)
		else: g.skip_ready_rig()

static func core() -> Game:
	var g := before_core()
	enter_core(g)
	return g

static func core3() -> Game:
	var g := before_core()
	g.map_rows[15][0].layers[0].ice = CORE3.duplicate()
	enter_core(g)
	return g
