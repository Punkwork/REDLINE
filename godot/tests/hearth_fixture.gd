extends RefCounted
## HEARTH-001: the reproducible first-playtest entry point for THE HEARTH (HALCYON's row-16 Central Node).
## Map 0 of godot/data/maps/map003_v5.json, run seed SEED. The Rustler stands on row 15 (every row-15 Node leads to the
## one row-16 Node). Nothing else is changed.
##
## Fixture controls (a plausible row-16 Generalist):
##   deck   the Generalist starter (FORTRESS / TUMBLER / VOID ICEPICK, BASIC EXTRACTOR, CORTEX BUFFER, PULP SHIELD ×3,
##          PROBE ×3, GHOST SIGNAL, SKELETON KEY) + nine rewards from the core pool: BATTERING RAM, RAINBOW TABLE, DEFRAG,
##          HARDENED SHELL, UNINSTALLER, JAMMER, STIM PATCH, CRASH CART, PROXY CHAIN: 22 cards
##   entry  VITAE 26 / 36 (NEURAL BUFFER bought on the way: +6 max), TRACE 14, CRED 120, no CAPS, no strikes
## READY RIG (the Generalist ORIGIN) installs the rig given to enter() (VOID ICEPICK by default).

const SEED := 9201
const MAP := 0
const EXTRA := ["BATTERING_RAM", "RAINBOW_TABLE", "DEFRAG", "HARDENED_SHELL", "UNINSTALLER", "JAMMER", "STIM_PATCH", "CRASH_CART", "PROXY_CHAIN"]

## The run, standing on row 15 of the map, before the Central Node.
static func before_entry(seed := SEED) -> Game:
	var g := Game.new(seed)
	g.new_run("GENERALIST")
	g.use_generated_map(MAP)
	for id in EXTRA: g.run_deck.append(g._new_inst(id))
	g.add_ghostware("NEURAL_BUFFER")
	g.vitae = 26; g.max_vitae = 36; g.trace = 14; g.cred = 120
	g.row = 14
	g.path = []
	for r in 15: g.path.append(String(g.map_rows[r][0].id))
	g.available = [0]
	g.phase = "MAP"
	return g

## Enter THE HEARTH; READY RIG installs `rig` (pass "" to skip READY RIG).
static func enter(g: Game, rig := "VOID_ICEPICK") -> void:
	g.enter_node(0)
	if g.phase == "READY_RIG":
		var pick := -1
		for u in g.pending.get("options", []):
			if String(g._find(g.draw_pile, u).id) == rig: pick = u
		if pick >= 0: g.choose_ready_rig(pick)
		else: g.skip_ready_rig()

static func describe(g: Game) -> String:
	var ids := g.run_deck.map(func(c): return String(c.id))
	ids.sort()
	return "seed %d, map %d, deck %d cards (%s), VITAE %d / %d, TRACE %d, CRED %d, Ghostware %s" % [SEED, MAP, ids.size(), ", ".join(ids), g.vitae, g.max_vitae, g.trace, g.cred, g.ghostware]
