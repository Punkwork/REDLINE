extends RefCounted
## MEMORY-LANE-001: the reproducible first-playtest entry point for MEMORY LANE (HALCYON's row-9 mini-boss).
## Map 0 of godot/data/maps/map003_v5.json (row 9: the Mini-Boss alone, Node r9n0), run seed SEED. The Rustler has just
## left row 8's Node r8n2, which (like every row-8 Node since MAP-005) leads only to the Mini-Boss.
## MAP-005 (2026-12-01) regenerated the maps: was r9n3 / r8n2 on the MAP-004 map 0 (r9n0 / r8n1 on V5).
##
## Fixture controls (a plausible row-9 Generalist; nothing else changed):
##   deck   the Generalist starter (FORTRESS / TUMBLER / VOID ICEPICK, BASIC EXTRACTOR, CORTEX BUFFER, PULP SHIELD ×3,
##          PROBE ×3, GHOST SIGNAL) + six rewards from the core pool: BATTERING RAM, DEFRAG, HARDENED SHELL,
##          UNINSTALLER, JAMMER, STIM PATCH; SKELETON KEY joined the starter 2026-11-29 (SKELETON-KEY-001): 19 cards
##   entry  VITAE 24 / 30, TRACE 12, CRED 60, no Ghostware, no CAPS, no strikes
##   rules  3 BW a turn (BW-001), Icepick boosts last the turn (BOOST-001), everything else as built.
## READY RIG (the Generalist ORIGIN) installs FORTRESS ICEPICK on entry unless the caller chooses otherwise.

const SEED := 9101
const MAP := 0
const MINIBOSS_INDEX := 0      ## r9n0: row 9 is the Mini-Boss alone (MAP-005 maps)
const FROM_ROW8 := 2           ## r8n2, just left
const EXTRA := ["BATTERING_RAM", "DEFRAG", "HARDENED_SHELL", "UNINSTALLER", "JAMMER", "STIM_PATCH"]

## The run, standing on the map before row 9 (the Mini-Boss shows as its category only).
static func before_entry(seed := SEED) -> Game:
	var g := Game.new(seed)
	g.new_run("GENERALIST")
	g.use_generated_map(MAP)
	for id in EXTRA: g.run_deck.append(g._new_inst(id))
	g.vitae = 24; g.max_vitae = 30; g.trace = 12; g.cred = 60
	g.row = 7
	var from: Dictionary = g.map_rows[7][FROM_ROW8]
	g.path = []
	for r in 7: g.path.append(String(g.map_rows[r][0].id))
	g.path.append(String(from.id))
	g.available = from.next.duplicate()
	g.phase = "MAP"
	return g

## Enter MEMORY LANE; READY RIG installs the FORTRESS ICEPICK (pass "" to skip READY RIG).
static func enter(g: Game, rig := "FORTRESS_ICEPICK") -> void:
	g.enter_node(MINIBOSS_INDEX)
	if g.phase == "READY_RIG":
		var pick := -1
		for u in g.pending.get("options", []):
			if String(g._find(g.draw_pile, u).id) == rig: pick = u
		if pick >= 0: g.choose_ready_rig(pick)
		else: g.skip_ready_rig()

static func describe(g: Game) -> String:
	var ids := g.run_deck.map(func(c): return String(c.id))
	ids.sort()
	return "seed %d, map %d, deck %d cards (%s), VITAE %d / %d, TRACE %d, CRED %d" % [SEED, MAP, ids.size(), ", ".join(ids), g.vitae, g.max_vitae, g.trace, g.cred]
