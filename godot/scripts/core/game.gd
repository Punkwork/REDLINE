class_name Game
extends RefCounted
## PANOPTICON rules engine for the vertical slice. No UI code here, so it can be tested headless.
## Rules: REDLINE_CORE_RULES.md v0.2 (§2 resources, §4 turn, §5 ICE, §6 damage, §7 TRACE, §8 Nodes, §9 rewards, §10.1a Opening Node).

const MAX_TRACE := 40
## TRACE-003 (designer 2026-12-02): no reset at 40. Kept for the legacy single TRACER profile only (no corporate pool).
const OVERLOAD_TRACE := 20
## STRIP-001 (2026-11-21): the stripped core-loop test build. When true, the rules below apply:
## BW-001 3 BW, PROBE-001/003, BREACH-001 (parting shot retired by DEADLOCK-PAIN-001), TURN-001 draw before the response, BURST-001,
## CACHE-001 (CACHE ends with the encounter), no bloat tax and no FORTRESS PULP rolls. See docs/REDLINE_CORE_LOOP.md.
const CORE_LOOP := true
const BW_PER_TURN := 3 if CORE_LOOP else 4
const BASE_DRAW := 6   # DRAW-001 (was 5)
const MAX_HAND := 10   # HAND-MAX-001: draws stop at 10; the card stays on the draw pile
const BASE_RAM := 4
const START_VITAE := 30
const START_CRED := 50   # CRED-START-001 (designer 2026-12-01): "Rustler starts the game with 50 CRED"
const SAFEHOUSE_HEAL := 10
const CLEAN_NODE_BONUS := 5

var rng := RandomNumberGenerator.new()

# --- run state ---
var pulp_stats := {"incoming": 0, "absorbed": 0, "hits": 0, "black": 0, "encounters": 0}   # playtest stats
var played := {}            # playtest stats: card id → times played
## STRIP-001 playtest stats for the bot sims (docs/REDLINE_CORE_LOOP.md §5).
var core_stats := {"turns": 0, "unspent_bw": 0, "playable_left": 0, "playable_left_real": 0, "threat_breaks": 0, "breaches": 0, "max_bw": 0}
var resolving_subroutine := false
var acting_ice: Dictionary = {}   # the ICE whose subroutine is resolving (HARDEN)
var purges_run := 0          # PURGE-001: run total, for playtest stats
var rustler := "GENERALIST"   # RUSTLER-001: GENERALIST, ECHO, RIOT or VECTOR
var phase := "MAP"            # MAP, READY_RIG, PLAYER, RESPONSE, CHOICE, DEEPER, REWARD, SAFEHOUSE, SLICE_DONE, DEAD
var vitae := START_VITAE
var max_vitae := START_VITAE
var cred := 0
var trace := 0
var cortex := 0
var run_deck: Array = []      # [{uid, id}]
var next_uid := 1
var row := -1                 # last completed map row (-1 = before the starting point, OPEN-003)
var available: Array = [0]    # node indices selectable in row+1
var path: Array = []          # visited node ids
var revealed: Dictionary = {}  # MAP-003a: Node ids revealed ahead by fully extracting a Node (id → true)
var drained_layers := 0       # MAP-003a: layers of the current Node whose CRED reserve reached 0
var seen_ice := {}            # EV-05: first sight per ICE (per save, here per run)
var entered_corp := false
var corporation := "HALCYON"
var punch_cards: Array[String] = []
var ghost_draw_enabled := false # DSY-001b: optional, OFF by default.
var bloat_tax_paid := 0
var bw_lag := 0   # SUSPEND-003: SYSTEM LAG, BW your next turn starts without (carries to that turn, wherever it is)
var node_tax_pending := false
var compiled_queue: Array = []
var compiled_owner: Dictionary = {}
var compiled_target: Dictionary = {}
var compiled_burn := false
var ghostware: Array[String] = []
var amp := 0
var reboots := 0
var drawing_depth := 0
var pending_reboots := 0
var draining_reboots := false

# --- node / encounter state ---
var node: Dictionary = {}
var layer := 0
var layers_cleared := 0
var enc: Dictionary = {}
var draw_pile: Array = []
var hand: Array = []
var discard: Array = []
var burned: Array = []
var installed: Array = []     # [{inst, boost}]
var rack: Array = []          # protocol insts
const CAP_SLOTS := 3          # UPL-001
var caps: Array = []          # CAPS-TEST-001: [{uid, id}], at most CAP_SLOTS
var uplink: UplinkVisit = null   # UPLINK-SPEC-001: the open Black Market Uplink visit (phase "UPLINK")
var reward_cap := ""          # the CAP added with the last Node reward ("" when none)
var cap_offer := ""           # CAPS-002: a rewarded CAP waiting for a free slot (the rack was full): replace one or decline
var cap_offer_queue: Array = []   # CAPS-003: further CAPS offered while one is already waiting (shown one at a time)
const NODE_CAP_CHANCE := 0.2   # CAPS-004 (designer 2026-11-30): the chance of a random CAP at an ordinary ICE Node's full clear
var ram_bonus_node := 0       # CAPS-002: MEMORY SPIKE's +2 RAM until the end of the Node
## CAPS-002 (designer 2026-11-29): a CAP given as a reward is random, rarity always weighted (the Uplink shelf's 60/30/10).
const CAP_WEIGHTS := {"COMMON": 60, "UNCOMMON": 30, "RARE": 10}
var bw := 0
var shield := 0
var trace_gained_node := 0
var low_vitae_warned := false
var reward_options: Array = []
var reward_note := ""
var reward_ghostware := ""    # MEMORY-LANE-001: the Ghostware a mini-boss gave ("" when none)

# --- choices and the response queue ---
var pending: Dictionary = {}  # {kind, ...}
var response_queue: Array = []
var animate := false          # UI plays the Corporation Response step by step (PLAY-001)

# --- output for UI and NUL/REM ---
var events: Array = []        # [{t: "EV-07", ...}]
var log: Array = []
var log_tags := {}
var lucida_pending: Array[Dictionary] = []
var broken_ice := {}
var tracers_due := 0   # TRACE-003: TRACERs owed by 40-TRACE gains, added once the current subroutine has resolved
var tracers_by_corp := {}   # TRACE-002: TRACERs added by TRACE overload, per corporation (the ad profile reads it)



func _init(seed_value: int = -1) -> void:
	if seed_value >= 0:
		rng.seed = seed_value
	else:
		rng.randomize()

# =====================================================================
# Run setup and map
# =====================================================================

func new_run(who: String = "GENERALIST") -> void:
	_end_ice_node()   # MEMORY-LANE-001: no temporary card (MEMORY, SPAM, TRACER) survives into a fresh run
	amp = 0
	bloat_tax_paid = 0
	ghostware.clear()
	caps.clear()
	reward_cap = ""
	cap_offer = ""   # CAPS-002
	cap_offer_queue.clear()   # CAPS-003
	payload_options = []   # HEARTH-001
	easter_egg_gift = ""   # EASTER-EGG-001
	compiled_queue.clear()
	compiled_owner = {}
	compiled_target = {}
	rustler = who
	puzzle_stage = 0   # ICE-PUZZLE-001
	bw_lag = 0   # SUSPEND-003
	punch_cards.clear()
	run_deck.clear()
	log.clear()
	log_tags.clear()
	lucida_pending.clear()
	played.clear()
	broken_ice.clear()
	tracers_by_corp.clear()
	tracers_due = 0
	for id in CardDB.RUSTLERS[rustler].starter:
		run_deck.append(_new_inst(id))
	vitae = START_VITAE
	max_vitae = START_VITAE
	cred = START_CRED
	trace = 0
	cortex = 0
	row = -1
	available = [0]
	path.clear()
	revealed.clear()
	phase = "MAP"
	bloat_tax_paid = 0
	_event("EV-01")

func _new_inst(id: String) -> Dictionary:
	var inst := {"uid": next_uid, "id": id, "cached": false}
	next_uid += 1
	return inst

func map_row(r: int) -> Array:
	return map_rows[r]

## The run's corporation map. Defaults to the four-row HALCYON slice (IceDB.MAP); the app uses a
## MAP-003f V5 map instead (use_generated_map). Rows of {id, kind, name, layers, next: [indices]}.
var map_rows: Array = IceDB.MAP
var payload_options: Array = []   # HEARTH-001: the Central Node's Ghostware payload offer (1 of 3)
var easter_egg_gift := ""   # EASTER-EGG-001: the Ghostware waiting in the EASTER EGG Node
var map_seed := -1   # which generated map (index into godot/data/maps/map003_v5.json), -1 = slice
## ICE-PUZZLE-001 / EXP-X014 (designer 2026-12-01, "on the generated map"): EXPERIMENTAL. The first three ordinary Tier 1
## ICE Nodes entered on a generated map (rows 2–8, after the Opening Node) play Puzzle 01A, 01B and 01C in that order.
## Assigned on entry, so the order holds on every route; a Node shows its type only until visited (MAP-003a), so the map
## gives nothing away. Off = the map plays exactly as before. puzzle_stage = how many have been placed this run.
const PUZZLES_ON_MAP := true
var puzzle_stage := 0
const MAP_DATA := "res://data/maps/map003_v5.json"

## MAP-003f (validated V5 generator, exported by tools/map/export_maps.py): the 16-row HALCYON map.
## ICE Nodes take the slice's encounters (an interpretation until the HALCYON Node content is placed):
## row 1 is the Opening Node (COOKIE BANNER); later ICE Nodes and the MINIBOSS cycle the four other
## slice encounters by row and position; the BOSS is TERMS & CONDITIONS, the central Node. Uplinks and
## SAFEHOUSEs are playable; DEAD DROP, CONSOLE LAB and SIGNAL Nodes open their painted room with only a
## way out (services not built). Layers (designer 2026-11-28 09:36 / 10:13): the ICE Nodes of row 9,
## which every route crosses, have 2 layers; the BOSS has 3; the rest 1.
func use_generated_map(k: int) -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(MAP_DATA))
	if not data is Dictionary or data.get("maps", []).is_empty():
		push_error("Game: %s is missing" % MAP_DATA)
		return
	var maps: Array = data.maps
	map_seed = posmod(k, maps.size())
	var m: Dictionary = maps[map_seed]
	var later := [IceDB.MAP[1][0], IceDB.MAP[1][1], IceDB.MAP[2][1], IceDB.MAP[3][0]]   # CAPTCHA, CONSENT WALL, DOORBELL, TERMS
	var rows := []
	for ri in m.rows.size():
		var row := []
		var next_ids: Dictionary = {}
		if ri + 1 < m.rows.size():
			for j in m.rows[ri + 1].size(): next_ids[String(m.rows[ri + 1][j].id)] = j
		for i in m.rows[ri].size():
			var q: Dictionary = m.rows[ri][i]
			var t := String(q.type)
			var n := {"id": String(q.id), "kind": t, "name": t, "layers": [],
				"next": (q.next as Array).map(func(x): return int(next_ids[String(x)]))}
			if q.has("col"): n["col"] = int(q.col)   # MAP-004: the Node's grid column, so the map draws as generated
			match t:
				"ICE", "MINIBOSS":
					n.kind = "ICE"
					if t == "MINIBOSS" and IceDB.MINIBOSS.has(corporation):
						# MEMORY-LANE-001: the corporation's mini-boss, one encounter with its one ICE. The map shows only
						# the category until you enter (MINIBOSS-003); the name is the Node's, read once visited.
						var mb: String = IceDB.MINIBOSS[corporation]
						n.name = String(IceDB.def(mb).name)
						n.layers = [{"ice": [mb], "reserve": 0}]
						n["tier"] = "MINI-BOSS"
					elif t == "ICE" and ri > 0 and playtest_ice and not IceDB.PLAYTEST.is_empty():
						# PLAYTEST-ICE-001: every ordinary ICE Node after row 1 deals randomized playtest formations.
						_playtest_node(n, ri, i)
					elif t == "ICE" and ri >= 8:
						# MAP-TIER-001 / 001a: row 9's ordinary ICE Nodes and rows 10–15 draw Tier 2 ICE.
						_tier2_node(n, ri, i)
					elif ri == 0 and m.rows[0].size() > 1:
						# OPEN-003: several starting points; which encounter sits where is dealt below (_deal_starts).
						n["opening"] = true
					else:
						var src: Dictionary = IceDB.MAP[0][0] if ri == 0 else later[(ri + i) % later.size()]
						n.name = String(src.name)
						n.layers = (src.layers as Array).duplicate(true)
						if ri > 0: n["tier"] = "T1"
						if ri == 8:   # row 9 (the Mini-Boss stand-in): 2 layers
							n.layers.append(later[(ri + i + 1) % later.size()].layers[0].duplicate(true))
					if t == "MINIBOSS": n["miniboss"] = true
				"BOSS":   # HEARTH-001: the corporation's Central Node, one layer of three ICE (the stand-in layers are gone)
					n.kind = "ICE"
					var boss: Dictionary = IceDB.BOSS.get(corporation, IceDB.BOSS.HALCYON)
					n.name = String(boss.name)
					n.layers = [{"ice": (boss.ice as Array).duplicate(), "reserve": 0}]   # rolled in _roll_reserves
					n["central"] = true
				"UPLINK": n.name = "BLACK MARKET UPLINK"
				"EASTER EGG": n.name = "EASTER EGG"   # EASTER-EGG-001: one free random Ghostware (Core Rules §8.3)
				"SAFEHOUSE": n.name = "SAFEHOUSE"
				_: n["unbuilt"] = true
			row.append(n)
		rows.append(row)
	map_rows = rows
	_deal_starts()
	if row < 0: available = range(map_rows[0].size())   # OPEN-003: every starting point can be chosen
	revealed.clear()
	_roll_reserves()

## OPEN-003 (designer 2026-12-01): with 2 or 3 starting points on row 1, the Rustler's own start is always one, COOKIE
## BANNER (OPEN-001) another, and a third is another Rustler's start; their places are shuffled. Seeded by the map and
## the Rustler only (MAP-TIER-001: a map's Nodes and ICE come from the map, not the run RNG), so a map always offers a
## Rustler the same starts in the same places. A one-start map keeps COOKIE BANNER.
func _deal_starts() -> void:
	var slots: Array = map_rows[0]
	if slots.size() < 2: return
	var r := RandomNumberGenerator.new()
	r.seed = hash("OPEN-003:%d:%s" % [map_seed, rustler])
	var own: Dictionary = IceDB.STARTS.get(rustler, IceDB.STARTS.GENERALIST)
	var others := IceDB.STARTS.keys().filter(func(k): return not is_same(IceDB.STARTS[k], own) and String(IceDB.STARTS[k].id) != String(own.id))
	var picks: Array = [own, IceDB.MAP[0][0]]
	while picks.size() < slots.size() and not others.is_empty():
		picks.append(IceDB.STARTS[others.pop_at(r.randi_range(0, others.size() - 1))])
	for k in range(picks.size() - 1, 0, -1):   # shuffle their places
		var j := r.randi_range(0, k)
		var t: Variant = picks[k]; picks[k] = picks[j]; picks[j] = t
	for i in slots.size():
		var src: Dictionary = picks[i % picks.size()]
		slots[i].name = String(src.name)
		slots[i].layers = (src.layers as Array).duplicate(true)
		slots[i]["opening"] = true
		slots[i]["start"] = String(src.id)
		if is_same(src, own): slots[i]["own_start"] = true

## CRED-RESERVE-001 (designer 2026-11-28): roll every ICE layer's CRED reserve once, when the map is built. Seeded by
## the run's seed and the map, so a run keeps its numbers (MAP-003a's "every CRED" is a fixed target) while runs differ.
## Doesn't draw from the gameplay RNG.
func _roll_reserves() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = hash("CRED-RESERVE-001:%d:%d" % [rng.seed, map_seed])
	for ri in map_rows.size():
		for n in map_rows[ri]:
			if n.kind != "ICE": continue
			var count: int = n.layers.size()
			for li in count:
				var base: float
				if ri == 0: base = -1.0
				elif n.get("central", false): base = float(IceDB.RESERVE.BOSS) / count
				elif n.get("miniboss", false): base = float(IceDB.RESERVE.MINIBOSS) / count
				else:
					var table: Array = IceDB.RESERVE.T2 if n.get("tier", "T1") == "T2" else IceDB.RESERVE.T1
					base = float(table[mini(li, table.size() - 1)])
				var f := r.randf_range(1.0 - IceDB.RESERVE_SPREAD, 1.0 + IceDB.RESERVE_SPREAD)
				n.layers[li].reserve = IceDB.RESERVE.OPENING if base < 0.0 else maxi(1, roundi(base * f))

## PLAYTEST-ICE-001 (designer 2026-12-03: "Randomized. 1-2 layers per ice node"): rows 2–8 deal Tier 1 formations,
## rows 9–15 Tier 2 (MAP-TIER-001); row 9 keeps 2 layers (MAP-TIER-001a), the rest 1 or 2. Each layer is one random
## formation (1 or 2 ICE, their relationships inside it). Seeded by the run and the map, so a run keeps its Nodes while
## runs differ (interpretation to confirm; MAP-TIER-001 seeded by the map alone). Not drawn from the gameplay RNG.
var playtest_ice := true
func _playtest_node(n: Dictionary, ri: int, i: int) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = hash("PLAYTEST-ICE-001:%d:%d:%d:%d" % [rng.seed, map_seed, ri, i])
	var tier := "T2" if ri >= 8 else "T1"
	var forms: Array = IceDB.PLAYTEST.get(tier, [])
	var count := 2 if ri == 8 else r.randi_range(1, 2)
	n.layers = []
	var last := -1
	for _l in count:
		var k := r.randi_range(0, forms.size() - 1)
		if k == last and forms.size() > 1: k = (k + 1) % forms.size()   # two layers never repeat a formation
		last = k
		n.layers.append({"ice": (forms[k] as Array).duplicate(), "reserve": 0})   # CRED-RESERVE-001: rolled later
	n.name = String(IceDB.def(String(n.layers[0].ice[-1])).name)
	n["tier"] = tier

func _tier2_node(n: Dictionary, ri: int, i: int) -> void:
	## MAP-TIER-001 (designer 2026-11-28): a Tier 2 Node has 1–2 layers (PACE-008; row 9 always 2, MAP-TIER-001a), chosen
	## from the map seed so a map always plays the same. Each layer has one Tier 2 main; layer 2 adds a Tier 1 support on
	## the left (ICE Corp 1 §8.1). Reserves 15 / 20 (§8.2). Not drawn from the gameplay RNG.
	var r := RandomNumberGenerator.new()
	r.seed = hash("MAP-TIER-001:%d:%d:%d" % [map_seed, ri, i])
	var count := 2 if ri == 8 else r.randi_range(1, 2)
	var mains := IceDB.TIER2.duplicate()
	var first: String = mains[r.randi_range(0, mains.size() - 1)]
	mains.erase(first)
	n.layers = [{"ice": [first], "reserve": 0}]   # CRED-RESERVE-001: reserves are rolled in _roll_reserves
	if count == 2:
		var support: String = IceDB.TIER1[r.randi_range(0, IceDB.TIER1.size() - 1)]
		n.layers.append({"ice": [support, mains[r.randi_range(0, mains.size() - 1)]], "reserve": 0})
	n.name = String(IceDB.def(first).name)
	n["tier"] = "T2"

func enter_node(index: int) -> void:
	if phase != "MAP" or not available.has(index):
		return
	var r := row + 1
	node = map_rows[r][index]
	path.append(node.id)
	if not entered_corp:
		entered_corp = true
		_event("EV-03", {"corp": "HALCYON"})
	if node.get("unbuilt", false):
		# DEAD DROP, CONSOLE LAB, SIGNAL (designer 2026-11-28 10:13: "rooms with backgrounds only"): the
		# painted room and a way out; their services (Core Rules §8.3) aren't built yet.
		phase = "NODE_ROOM"
		_say("%s: services not in this build." % node.name)
		return
	if node.kind == "EASTER EGG":
		# EASTER-EGG-001 (Core Rules §8.3): one random Ghostware the Rustler doesn't own, from the general pool the
		# Uplink sells. Claiming it is mandatory (claim_easter_egg); then back to the map.
		phase = "EASTER_EGG"
		var pool: Array = CardDB.ghostware_for_sale().filter(func(id): return not ghostware.has(id))
		pool.sort()
		easter_egg_gift = String(pool[rng.randi_range(0, pool.size() - 1)]) if not pool.is_empty() else ""
		_say("EASTER EGG." if easter_egg_gift != "" else "EASTER EGG: you already carry every Ghostware it could give.")
		return
	if node.kind == "UPLINK":
		# UPLINK-SPEC-001: stock on entry, no combat turn or reshuffle; leave_uplink() goes back to the map.
		phase = "UPLINK"
		uplink = UplinkVisit.open(self)
		_say("BLACK MARKET UPLINK." if uplink.error == "" else uplink.error)
		if uplink.filled_from_shared > 0:   # UPLINK-FILL-001
			_say("Uplink: %d shelf slot%s from the shared pool (%s's own pool is short)." % [uplink.filled_from_shared, "" if uplink.filled_from_shared == 1 else "s", rustler])
		return
	if node.kind == "SAFEHOUSE":
		phase = "SAFEHOUSE"
		_event("EV-28")
		_say("SAFEHOUSE. Choose: heal %d VITAE, or a PATCHWORK upgrade (not in this slice)." % safehouse_heal_amount())
		return
	_puzzle_node(r)
	_start_ice_node()

## ICE-PUZZLE-001: on a generated map, turn this ordinary Tier 1 ICE Node into the next Puzzle 01 stage (see PUZZLES_ON_MAP).
## Row index r is 0-based (row 1 = the Opening Node, untouched); row 9 (index 8) onward, the Mini-Boss and the boss never change.
func _puzzle_node(r: int) -> void:
	if not PUZZLES_ON_MAP or map_seed < 0 or puzzle_stage >= IceDB.PUZZLE_01.size(): return
	if node.kind != "ICE" or r < 1 or r > 7 or node.get("miniboss", false) or node.get("central", false): return
	if node.has("puzzle"): return
	_apply_puzzle(node, puzzle_stage)
	puzzle_stage += 1
	_event("PUZZLE_NODE", {"puzzle": node.puzzle, "stage": puzzle_stage})

static func _apply_puzzle(n: Dictionary, stage: int) -> void:
	var p: Dictionary = IceDB.PUZZLE_01[stage]
	n.name = String(p.name)
	n.layers = [{"ice": (p.ice as Array).duplicate(), "reserve": int(p.reserve)}]
	n["puzzle"] = String(p.id)
	n["experimental"] = true
	n["tier"] = "T1"

## ICE-PUZZLE-001 controlled access (repeatable, for tests and fixtures): a map of just the given Puzzle 01 stages in
## order (0 = 01A, 1 = 01B, 2 = 01C), one Node per row, through the ordinary map and encounter flow. [0, 1, 2] is the
## sequential run (VITAE, SHIELD, TRACE and CRED carry over; each stage ends with the normal reward, ICE-PUZZLE-001b);
## [k] is one stage on its own.
## Clearing the last row ends in SLICE_DONE, as the slice map does.
func use_puzzle_map(stages: Array = [0, 1, 2]) -> void:
	var rows := []
	for k in stages.size():
		var n := {"id": "PZ%d" % k, "kind": "ICE", "name": "", "layers": [], "next": [] if k == stages.size() - 1 else [0]}
		_apply_puzzle(n, int(stages[k]))
		rows.append([n])
	map_rows = rows
	map_seed = -1
	row = -1
	available = [0]
	revealed.clear()

func leave_room() -> void:
	if phase != "NODE_ROOM": return
	_complete_map_step()

## EASTER-EGG-001: take the gift (mandatory: the room's only way out). Adds it to the Rustler's Ghostware.
func claim_easter_egg() -> void:
	if phase != "EASTER_EGG": return
	if easter_egg_gift != "":
		add_ghostware(easter_egg_gift)
		_say("EASTER EGG: %s added to your Ghostware." % CardDB.GHOSTWARE[easter_egg_gift].name)
		_event("EASTER_EGG", {"ghostware": easter_egg_gift})
	easter_egg_gift = ""
	_complete_map_step()

func leave_uplink() -> void:
	if phase != "UPLINK": return
	uplink = null
	_complete_map_step()

## GHOST-BUILD-001: gain a Ghostware (Uplink purchase). One-time effects apply now: NEURAL BUFFER +6 Max VITAE
## and heal 6; BLEEDING EDGE −8 Max VITAE (VITAE capped to the new max, never below 1).
func add_ghostware(id: String) -> void:
	if ghostware.has(id): return
	ghostware.append(id)
	match id:
		"NEURAL_BUFFER":
			max_vitae += 6
			heal(6)
		"BLEEDING_EDGE":
			max_vitae = maxi(1, max_vitae - 8)
			vitae = clampi(vitae, 1, max_vitae)

## Core Rules §10.4: moving to the next corporation. GHOST-BUILD-001: BLACK MIRROR starts it at 10 TRACE, so a copy
## bought mid-run waits for the next corporation. Only HALCYON is playable, so nothing calls this in play yet.
func begin_corporation() -> void:
	trace = 0
	tracers_due = 0
	# TRACE-003: every TRACER-family card leaves the deck at the corporation transition.
	_remove_tracers()
	if ghostware.has("BLACK_MIRROR"):
		trace = 10
		_say("BLACK MIRROR: this corporation starts at 10 TRACE.")
	# GHOST-BUILD-002: STREET CRED, +30 CRED as each corporation starts. Like BLACK MIRROR, a copy gained mid-run waits for
	# the next corporation (a run's first corporation starts in new_run, before any Ghostware is owned).
	if ghostware.has("STREET_CRED"):
		cred += 30
		_say("STREET CRED: +30 CRED.")

## GHOST-BUILD-002: FIELD MEDIC heals 5 extra VITAE at every SAFEHOUSE.
func safehouse_heal_amount() -> int:
	return SAFEHOUSE_HEAL + (5 if ghostware.has("FIELD_MEDIC") else 0)

func safehouse_heal() -> void:
	if phase != "SAFEHOUSE":
		return
	heal(safehouse_heal_amount())
	_complete_map_step()

func _complete_map_step() -> void:
	row += 1
	if row >= map_rows.size() - 1:
		phase = "SLICE_DONE"
		_event("SLICE_DONE")
		return
	available = node.next.duplicate()
	phase = "MAP"

# =====================================================================
# ICE Nodes and encounters (Core Rules §8)
# =====================================================================

func _start_ice_node() -> void:
	node_tax_pending = not CORE_LOOP   # STRIP-001: no bloat tax in the core-loop build
	amp = 1 if ghostware.has("MINIMAL_INSTALL") and footprint_band() == "GHOST" else 0
	reboots = 0
	pending_reboots = 0
	layer = 0
	layers_cleared = 0
	drained_layers = 0
	trace_gained_node = 0
	low_vitae_warned = false
	draw_pile = []
	for c in run_deck:
		var inst := {"uid": c.uid, "id": c.id, "cached": false}
		draw_pile.append(inst)
	_shuffle(draw_pile)
	hand = []
	discard = []
	burned = []
	installed = []
	rack = []
	# READY RIG (Generalist ORIGIN): install one PROGRAM from the deck for free before the first draw.
	if rustler != "GENERALIST":
		_start_encounter()
		return
	var options := []
	for c in draw_pile:
		if CardDB.def(c.id).type == "PROGRAM":
			options.append(c.uid)
	if options.is_empty():
		_start_encounter()
	else:
		pending = {"kind": "ready_rig", "options": options}
		phase = "READY_RIG"

func choose_ready_rig(uid: int) -> void:
	if phase != "READY_RIG":
		return
	var inst := _take_from(draw_pile, uid)
	if not inst.is_empty():
		installed.append({"inst": inst, "boost": 0, "free_used": false})
		_say("READY RIG installs %s for free." % CardDB.def(inst.id).name)
	pending = {}
	_start_encounter()

func skip_ready_rig() -> void:
	if phase != "READY_RIG":
		return
	pending = {}
	_start_encounter()

func _start_encounter() -> void:
	var L: Dictionary = node.layers[layer]
	lucida_pending.clear()
	enc = {"ice": [], "reserve": L.reserve, "reserve_start": L.reserve, "turn": 0, "breached": false,
		"spam_filter_used": false, "cortex_buffer_used": false, "failsafe_used": false,
		"reactive_said": false, "breaks_turn": 0, "ghost": false, "pending_discard": 0, "bw_drain": 0, "bw_drained": 0,
		"trace_gained_enc": 0, "smoke": 0, "vanish": false, "blackout": false, "decoy": false, "cloak_turn": 0,
		"purge_limit": IceDB.CORPS.HALCYON.purge_limit, "purges": 0, "purged_now": false, "skipped": false}
	for id in L.ice:
		enc.ice.append(_new_ice(id))
	# VOID-002 (designer 2026-12-01, Core Rules §5.6): every VOID starts each encounter with its first subroutine revealed
	# (it can be broken before it fires). The rest stay face-down until they fire or are revealed. Black ICE joining later
	# isn't starting an encounter: it keeps its TRACE-002 setup.
	for ice in enc.ice:
		if ice_definition(ice).type == "VOID" and not ice.seen.is_empty():
			ice.seen[0] = true
			ice["reveal"] = maxi(int(ice.get("reveal", 0)), 1)
	_link_guards()
	_link_amplifiers()
	# GHOST-BUILD-001: FIRST CONTACT, the first ICE you meet in each Node (layer 1's leftmost) gets −2 STR.
	if layer == 0 and not enc.ice.is_empty() and ghostware.has("FIRST_CONTACT"):
		enc.ice[0].str_mod -= 2
	# GHOST-BUILD-002: HEARTH KEY, every FORTRESS gets −1 STR at the start of each encounter (each layer). STR floors
	# still hold (_sync_strengths). ICE that joins later (Black ICE) isn't affected.
	if ghostware.has("HEARTH_KEY"):
		for x in enc.ice:
			if String(ice_definition(x).type) == "FORTRESS": x.str_mod -= 1
	# TRACE-003: a TRACER owed by a 40-TRACE gain outside an encounter is added as the encounter starts.
	_flush_tracers()
	for ice in enc.ice:
		if not seen_ice.has(ice.id):
			seen_ice[ice.id] = true
			_event("EV-05", {"ice": ice.id})
	# BOOST-002 (designer 2026-11-29): Icepick boosts last until the program is uninstalled or the Node ends, so a new
	# layer keeps them. Only SHATTER's "SLEDGE at STR 0 for the rest of the encounter" ends with its encounter.
	for p in installed:
		if int(p.boost) < 0: p.boost = 0
	pulp_stats.encounters += 1
	if node_tax_pending:
		node_tax_pending = false
		var tax := maxi(0, footprint() - footprint_cap())
		var before_tax := trace_gained_node
		if tax > 0:
			add_trace(tax, false)
			bloat_tax_paid += trace_gained_node - before_tax
			_say("BLOAT TAX: FOOTPRINT %d / %d; +%d TRACE before Rustler modifiers." % [footprint(), footprint_cap(), tax])
	_start_turn()
	# PATIENT ZERO (VECTOR ORIGIN, VECTOR-001): choose an ICE; it starts with 1 ROT.
	if rustler == "VECTOR" and phase == "PLAYER":
		pending = {"kind": "patient_zero"}
		phase = "CHOICE"
		_say("PATIENT ZERO: choose an ICE to INFECT with 1 ROT.")

## HEARTH-001 / GUARD-001: bind each GUARD key to the ICE instance it protects (by reference, so Black ICE joining on the
## left can't shift it) and that ICE's key by its printed index. ice.guard = {guard key index: protected ICE}.
func _link_guards() -> void:
	for ice in enc.ice:
		var d := ice_definition(ice)
		for gs in d.subs.size():
			for e in d.subs[gs]:
				if e.k != "GUARD": continue
				for target in enc.ice:
					if target.id == String(e.link) and not is_same(target, ice):
						if not ice.has("guard"): ice["guard"] = {}
						ice.guard[gs] = target
						break

## AMPLIFY-001 (designer 2026-12-01; ICE-PUZZLE-001 fixture interpretations confirmed 2026-12-01): bind each AMPLIFY key
## to the FORTRESS it names (by reference, like GUARD). ice.amplify = {AMPLIFY key index: target ICE}. Only an adjacent
## FORTRESS qualifies; one explicit target per key. Several adjacent FORTRESSES, TUMBLER rotation and several sources on
## one ICE remain open AMPLIFY-001 questions: the puzzle fixtures avoid them (2 of 2 slots, one source, one target).
func _link_amplifiers() -> void:
	for k in enc.ice.size():
		var ice: Dictionary = enc.ice[k]
		var d := ice_definition(ice)
		for s in d.subs.size():
			for e in d.subs[s]:
				if e.k != "AMPLIFY": continue
				for j in [k - 1, k + 1]:
					if j < 0 or j >= enc.ice.size(): continue
					var target: Dictionary = enc.ice[j]
					if target.id == String(e.link) and ice_definition(target).type == "FORTRESS":
						if not ice.has("amplify"): ice["amplify"] = {}
						ice.amplify[s] = target
						break
				if not ice.get("amplify", {}).has(s):
					push_warning("AMPLIFY on %s: no adjacent FORTRESS %s" % [ice.id, String(e.link)])

## AMPLIFY-001: the STR `target` gains from unbroken AMPLIFY keys linked to it. Continuous: applied once while the key is
## unbroken (RECHARGE stops firing only), gone the moment the key breaks; never accumulates per response.
func amplify_bonus(target: Dictionary) -> int:
	var total := 0
	if enc.is_empty(): return 0
	for g in enc.ice:
		for s in g.get("amplify", {}):
			if is_same(g.amplify[s], target) and not g.broken[s]:
				for e in ice_definition(g).subs[s]:
					if e.k == "AMPLIFY": total += int(e.v)
	return total

## The AMPLIFY keys boosting `target`, as [{ice, sub, v}] (unbroken only), for the inspector and the forecast.
func amplifiers_of(target: Dictionary) -> Array:
	var out := []
	if enc.is_empty(): return out
	for g in enc.ice:
		for s in g.get("amplify", {}):
			if is_same(g.amplify[s], target) and not g.broken[s]:
				for e in ice_definition(g).subs[s]:
					if e.k == "AMPLIFY": out.append({"ice": g, "sub": int(s), "v": int(e.v)})
	return out

# =====================================================================
# SUSPEND (SUSPEND-001..004; Core Rules §5.3a is the authority, card numbers come from cards.json)
# =====================================================================

## Can key s of ICE i be suspended now? Revealed, active, unbroken, no DEADLOCK in it, not GUARD/AMPLIFY (they never fire),
## not already suspended and not carrying a deferred double resolution.
func suspend_ok(i: int, s: int) -> bool:
	if enc.is_empty() or i < 0 or i >= enc.ice.size(): return false
	var ice: Dictionary = enc.ice[i]
	var d := ice_definition(ice)
	if s < 0 or s >= d.subs.size() or ice.broken[s] or not ice.seen[s] or not is_active(i, s): return false
	if _has_deadlock(d.subs[s]) or _inert(d.subs[s]): return false
	return not ice.get("suspended", {}).has(s) and not ice.get("deferred", {}).has(s)

func is_suspended(i: int, s: int) -> bool:
	return not enc.is_empty() and i >= 0 and i < enc.ice.size() and enc.ice[i].get("suspended", {}).has(s)

## 0 none, 1 deferred (suspended now, resolves twice in the response after next), 2 due (resolves twice next response).
func deferred_stage(i: int, s: int) -> int:
	return int(enc.ice[i].get("deferred", {}).get(s, 0)) if not enc.is_empty() and i >= 0 and i < enc.ice.size() else 0

## Every eligible key, optionally on one ICE only, as Vector2i(ice, key).
func suspend_targets(only_ice: int = -1, filter: Callable = Callable()) -> Array:
	var out := []
	if enc.is_empty(): return out
	for i in enc.ice.size():
		if only_ice >= 0 and i != only_ice: continue
		for s in ice_definition(enc.ice[i]).subs.size():
			if suspend_ok(i, s) and (not filter.is_valid() or filter.call(i, s)): out.append(Vector2i(i, s))
	return out

func _broke_this_turn(ice: Dictionary) -> bool:
	return enc.get("broke_turn", []).any(func(x): return is_same(x, ice))

## The keys a SUSPEND card may choose from right now (for a targeted card, on `target`). Conditions read current STR.
func suspend_options(id: String, target: int = -1) -> Array:
	match id:
		"ZERO_SIGNAL": return suspend_targets(-1, func(i, _s): return ice_str(i) == 0)
		"SILENT_FREQUENCY": return suspend_targets(-1, func(i, s): return ice_definition(enc.ice[i]).subs[s].any(func(e): return e.k == "TRACE"))
		"SIGNAL_LOOP": return suspend_targets(-1, func(i, _s): return _broke_this_turn(enc.ice[i]))
		"CROSS_SIGNAL":
			# Another ICE with strictly lower current STR than an ICE the Rustler broke a subroutine on this turn.
			return suspend_targets(-1, func(i, _s):
				for k in enc.ice.size():
					if k != i and _broke_this_turn(enc.ice[k]) and ice_str(k) > ice_str(i): return true
				return false)
		"DESYNCHRONIZE":
			if target < 0 or target >= enc.ice.size(): return []
			if int(enc.ice[target].get("str_turn_start", ice_str(target))) - ice_str(target) < int(_suspend_params(id).str_lost): return []
			return suspend_targets(target)
		"STASIS", "TOTAL_OUTAGE":
			return suspend_targets(target) if target >= 0 and target < enc.ice.size() else []
		"PROCESS_INTERRUPT", "COLD_START", "DEEP_FREEZE":
			return suspend_targets(target) if target >= 0 and target < enc.ice.size() and ice_str(target) == 0 else []
	return suspend_targets()

## Why this SUSPEND card can't be played now ("" = it can). STR-reducing ones always can (the reduction still helps).
func suspend_play_check(id: String, uid: int) -> String:
	if id in ["PROCESS_INTERRUPT", "COLD_START", "DEEP_FREEZE"]: return ""
	if id == "MEMORY_LEAK" and hand.filter(func(c): return c.uid != uid).is_empty(): return "Need another card in hand to discard"
	if CardDB.def(id).get("target", false):
		for i in enc.ice.size():
			if not suspend_options(id, i).is_empty(): return ""
		return _suspend_reason(id)
	return "" if not suspend_options(id).is_empty() else _suspend_reason(id)

func suspend_target_ok(id: String, target: int) -> bool:
	return id in ["PROCESS_INTERRUPT", "COLD_START", "DEEP_FREEZE"] or not suspend_options(id, target).is_empty()

func suspend_target_reason(id: String, _target: int) -> String:
	return _suspend_reason(id)

func _suspend_reason(id: String) -> String:
	match id:
		"ZERO_SIGNAL": return "No ICE at 0 STR with a subroutine to SUSPEND"
		"SILENT_FREQUENCY": return "No revealed TRACE subroutine to SUSPEND"
		"SIGNAL_LOOP": return "Break a subroutine on an ICE first this turn"
		"CROSS_SIGNAL": return "No ICE with lower STR than one you broke this turn"
		"DESYNCHRONIZE": return "Target ICE must have lost %d STR this turn" % int(_suspend_params(id).str_lost)
	return "No subroutine that can be SUSPENDED"

## Play a SUSPEND card. Returns true (BURNED, SUSPEND-002) unless a choice is left open, in which case the card is already
## in the BURNED pile and the choice resolves the rest (choose_suspend).
func _resolve_suspend(inst: Dictionary, target: int) -> bool:
	var id := String(inst.id)
	var p := _suspend_params(id)
	var then := {}
	if p.has("str_down"):
		reduce_ice_str(target, int(p.str_down))
		if ice_str(target) != 0: return true   # the reduction alone (no SUSPEND)
	for k in ["draw", "trace_gain", "bw_less", "discard"]:
		if p.has(k): then[k] = int(p[k])
	var options := suspend_options(id, target)
	var all: bool = id in ["DEEP_FREEZE", "TOTAL_OUTAGE"]
	var n: int = options.size() if all else int(p.get("count", p.get("suspends", 1)))
	var deferred: int = int(p.get("resolutions", 0))   # DEFERRED EXECUTION: resolutions in the response after next
	if options.size() <= n:
		for o in options: _suspend(o.x, o.y, deferred, String(CardDB.def(id).name))
		_suspend_then(then)
		return true
	pending = {"kind": "card_suspend", "n": n, "options": options, "card_uid": inst.uid, "card": CardDB.def(id).name,
		"deferred": deferred, "same_ice": id == "STASIS", "then": then}
	burned.append(inst)
	phase = "CHOICE"
	return true

## Each SUSPEND card's numbers, read from its cards.json record (CSA-04i: the engine holds no copy of them).
func _suspend_params(id: String) -> Dictionary:
	match id:
		"PROCESS_INTERRUPT": return {"str_down": CardDB.param("PROCESS_INTERRUPT", "str_down"), "suspends": CardDB.param("PROCESS_INTERRUPT", "suspends")}
		"DEFERRED_EXECUTION": return {"suspends": CardDB.param("DEFERRED_EXECUTION", "suspends"), "resolutions": CardDB.param("DEFERRED_EXECUTION", "resolutions")}
		"ZERO_SIGNAL": return {"suspends": CardDB.param("ZERO_SIGNAL", "suspends")}
		"DESYNCHRONIZE": return {"str_lost": CardDB.param("DESYNCHRONIZE", "str_lost"), "suspends": CardDB.param("DESYNCHRONIZE", "suspends")}
		"SILENT_FREQUENCY": return {"suspends": CardDB.param("SILENT_FREQUENCY", "suspends")}
		"STASIS": return {"count": CardDB.param("STASIS", "count")}
		"SIGNAL_LOOP": return {"suspends": CardDB.param("SIGNAL_LOOP", "suspends")}
		"COLD_START": return {"str_down": CardDB.param("COLD_START", "str_down"), "suspends": CardDB.param("COLD_START", "suspends"), "draw": CardDB.param("COLD_START", "draw")}
		"OVERRIDE": return {"suspends": CardDB.param("OVERRIDE", "suspends"), "trace_gain": CardDB.param("OVERRIDE", "trace_gain")}
		"SYSTEM_LAG": return {"suspends": CardDB.param("SYSTEM_LAG", "suspends"), "bw_less": CardDB.param("SYSTEM_LAG", "bw_less")}
		"MEMORY_LEAK": return {"suspends": CardDB.param("MEMORY_LEAK", "suspends"), "discard": CardDB.param("MEMORY_LEAK", "discard")}
		"DEEP_FREEZE": return {"str_down": CardDB.param("DEEP_FREEZE", "str_down")}
		"CROSS_SIGNAL": return {"suspends": CardDB.param("CROSS_SIGNAL", "suspends")}
	return {}

func card_suspend_ok(i: int, s: int) -> bool:
	return phase == "CHOICE" and pending.get("kind", "") == "card_suspend" and pending.options.has(Vector2i(i, s)) and suspend_ok(i, s)

## The Rustler picks a key for an open SUSPEND choice.
func choose_suspend(i: int, s: int) -> void:
	if not card_suspend_ok(i, s): return
	_suspend(i, s, int(pending.deferred), String(pending.card))
	pending.n -= 1
	var left: Array = pending.options.filter(func(o): return o != Vector2i(i, s) and suspend_ok(o.x, o.y) and (not pending.same_ice or o.x == i))
	pending.options = left
	if pending.n > 0 and not left.is_empty(): return
	var then: Dictionary = pending.get("then", {})
	pending = {}
	phase = "PLAYER"
	_suspend_then(then)

func _suspend_then(then: Dictionary) -> void:
	if then.has("draw"): draw_cards(int(then.draw))
	if then.has("trace_gain"): add_trace(int(then.trace_gain), false)
	if then.has("bw_less"): bw_lag += int(then.bw_less)
	if then.has("discard") and not hand.is_empty():
		pending = {"kind": "discard", "n": mini(int(then.discard), hand.size())}
		phase = "CHOICE"
		_say("Discard %d card from your hand." % int(pending.n))

## deferred: 0, or how many times the key resolves in the Corporation Response after the next one (DEFERRED EXECUTION).
func _suspend(i: int, s: int, deferred: int = 0, card: String = "") -> void:
	var ice: Dictionary = enc.ice[i]
	if not ice.has("suspended"): ice["suspended"] = {}
	ice.suspended[s] = true
	if deferred > 0:
		if not ice.has("deferred"): ice["deferred"] = {}
		if not ice.has("deferred_times"): ice["deferred_times"] = {}
		ice.deferred[s] = 1
		ice.deferred_times[s] = deferred
	_say("%s: %s's S%d is SUSPENDED for the next Corporation Response%s." % [card, ice_definition(ice).name, s + 1, ("; in the one after, it resolves %d times" % deferred) if deferred > 0 else ""])
	_event("SUSPENDED", {"ice": ice.id, "sub": s, "deferred": deferred > 0, "card": card})

## End of a Corporation Response: suspensions end; a deferral moves from "suspended" to "due", and a due one
## is spent (it fired twice, or its ICE recharged).
func _expire_suspensions() -> void:
	for ice in enc.get("ice", []):
		for s in ice.get("suspended", {}).keys():
			if not ice.broken[s]: _event("SUSPEND_ENDED", {"ice": ice.id, "sub": s})
		ice.erase("suspended")
		var df: Dictionary = ice.get("deferred", {})
		for s in df.keys():
			if int(df[s]) == 1 and not ice.broken[s]:
				df[s] = 2
				_event("DEFERRED_DUE", {"ice": ice.id, "sub": s})
			else:
				df.erase(s)

## The GUARD key protecting key s of `target`, as {ice, sub, e}, or {} when none.
func guard_for(target: Dictionary, s: int) -> Dictionary:
	if enc.is_empty(): return {}
	for g in enc.ice:
		for gs in g.get("guard", {}):
			if not is_same(g.guard[gs], target): continue
			for e in ice_definition(g).subs[gs]:
				if e.k == "GUARD" and int(e.link_sub) == s:
					return {"ice": g, "sub": int(gs), "e": e}
	return {}

## Is that GUARD live: its key active and unbroken? (GUARD-001: breaking it first disarms it.)
func guard_live(gd: Dictionary) -> bool:
	if gd.is_empty(): return false
	var gi: int = enc.ice.find(gd.ice)
	return gi >= 0 and not gd.ice.broken[gd.sub] and is_active(gi, gd.sub)

## HEARTH-001: a successful break of a GUARDed key while its GUARD is live costs one immediate PULP hit (normal damage:
## SHIELD first), with the ICE's runtime PULP modifiers. Never blocks the break; never fires in a response.
func _guard_check(target: Dictionary, s: int) -> void:
	var gd := guard_for(target, s)
	if not guard_live(gd): return
	var hit: Dictionary = effect_value(gd.ice, {"k": "PULP", "v": int(gd.e.v)})
	var before := vitae
	var shield_before := shield
	_say("GUARD: %s answers the break: PULP %d." % [ice_definition(gd.ice).name, int(hit.v)])
	take_pulp(int(hit.v))
	_event("GUARD_HIT", {"ice": gd.ice.id, "sub": gd.sub, "pulp": int(hit.v), "vitae_lost": before - vitae, "shield_lost": shield_before - shield})

func _new_ice(id: String, definition: Dictionary = {}) -> Dictionary:
	var d := IceDB.def(id) if definition.is_empty() else definition
	var broken := []
	var seen := []
	for s in d.subs:
		broken.append(false)
		seen.append(false)
	return {"id": id, "definition": d, "str_mod": 0, "zeroed": false, "zeroed_blocked": d.str <= 0 or int(d.get("str_floor", 0)) > 0, "last_str": int(d.str), "broken": broken, "seen": seen, "rot": 0, "responses": 0, "rainbow": -1, "virus": {},
		"break_progress": d.subs.map(func(_s): return 0), "escalation": {}, "corp_turns": 0, "curves": _curves_for(d)}

func _curves_for(d: Dictionary) -> Dictionary:
	## PULP-002: each curve this ICE uses, as its own sequence (B shuffled with the run's RNG).
	var out := {}
	for sub in d.subs:
		for e in sub:
			if e.k == "PULP_CURVE" and not out.has(e.curve):
				var seq: Array = IceDB.CURVES[e.curve].seq.duplicate()
				if e.curve == "B":
					for k in range(seq.size() - 1, 0, -1):
						var j := rng.randi_range(0, k)
						var t = seq[k]
						seq[k] = seq[j]
						seq[j] = t
				out[e.curve] = seq
	return out

# =====================================================================
# TUMBLER rotation (ROT-001): a conveyor window of `slots` over the subroutine pool.
# =====================================================================

func active_subs(i: int) -> Array:
	## Pool indices of the subroutines in this ICE's slots, in slot order. Non-TUMBLERs: all of them.
	var ice: Dictionary = enc.ice[i]
	var d := ice_definition(ice)
	var out := []
	if d.type == "VOID":
		# VOID-001: response n fires subs 1..n; each is revealed when it first fires.
		for s in mini(maxi(ice.responses + 1, int(ice.get("reveal", 0))), d.subs.size()):
			out.append(s)
		return out
	if d.type != "TUMBLER":
		for s in d.subs.size():
			out.append(s)
		return out
	for offset in d.subs.size():
		var sub: int = (ice.rot + offset) % d.subs.size()
		if not ice.broken[sub]: out.append(sub)
		if out.size() >= int(d.get("slots", d.subs.size())): break
	return out

func is_active(i: int, s: int) -> bool:
	return active_subs(i).has(s)

func hidden_count(i: int) -> int:
	## Face-down subroutines outside the slots (TUMBLER) or not yet fired (VOID, beyond this response).
	var ice: Dictionary = enc.ice[i]
	if ice_definition(ice).type == "TUMBLER": return ice.broken.count(false) - active_subs(i).size()
	return ice_definition(ice).subs.size() - active_subs(i).size()

func _rotate_tumblers() -> void:
	for i in enc.ice.size():
		var ice: Dictionary = enc.ice[i]
		var d := ice_definition(ice)
		var active := active_subs(i)
		if d.type == "TUMBLER" and ice.broken.count(false) > int(d.get("slots", d.subs.size())):
			for offset in range(1, d.subs.size() + 1):
				var candidate: int = (int(active[0]) + offset) % d.subs.size()
				if not ice.broken[candidate]:
					ice.rot = candidate
					break
	_mark_seen()

func _mark_seen() -> void:
	for i in enc.ice.size():
		# VOID-003 (designer, Playtest 25: "void ice are supposed to show/unhide their subroutines during the rustler's
		# turn so that they can prepare for what is coming"): a VOID's active subroutines, the ones its next response
		# fires, are face up from the start of the Rustler's turn, recharge responses included. A Black ICE still
		# setting up (TRACE-002) stays face down until it sets up.
		if ice_definition(enc.ice[i]).type == "VOID" and enc.ice[i].get("setup", false):
			continue
		for s in active_subs(i):
			enc.ice[i].seen[s] = true

func deadlock_view() -> Dictionary:
	## What the Rustler knows: broken / seen DEADLOCKs, and how many subroutines are still unseen.
	var done := 0
	var seen_total := 0
	var unseen := 0
	for ice in enc.ice:
		var d := ice_definition(ice)
		for s in d.subs.size():
			if not ice.seen[s]:
				unseen += 1
			elif _has_deadlock(d.subs[s]):
				seen_total += deadlock_steps(d.subs[s])
				done += deadlock_steps(d.subs[s]) if ice.broken[s] else int(ice.break_progress[s])
	return {"done": done, "seen": seen_total, "unseen": unseen}

## TRACE-002: is a Black ICE in this encounter?
func _black_ice_present() -> bool:
	return not enc.is_empty() and enc.ice.any(func(x): return bool(ice_definition(x).get("black", false)))

## TRACE-002: Black ICE joins on the left. It sets up on the next Corporation turn (reveals S1, fires nothing).
func _add_black_ice() -> void:
	if _black_ice_present(): return
	var b := _new_ice("HOUSE_CALL")
	b["setup"] = true
	enc.ice.push_front(b)
	_mark_seen()
	_say("Black ICE HOUSE CALL joins on the left. It has no DEADLOCK.")
	_event("EV-15", {"ice": "HOUSE_CALL"})

func is_opening() -> bool:
	return node.get("opening", false)

# =====================================================================
# Turn structure (Core Rules §4)
# =====================================================================

func _roll_fortress_pulp() -> void:
	for ice in enc.ice:
		var definition := ice_definition(ice)
		if definition.type != "FORTRESS":
			continue
		var rolls := []
		for sub_index in definition.subs.size():
			if ice.broken[sub_index]:
				continue
			for effect in definition.subs[sub_index]:
				if effect.k != "PULP" or not effect.has("v"):
					continue
				var big_swing := rng.randf() < 0.30
				var swing := 3 * (1 - 2 * rng.randi_range(0, 1)) if big_swing else rng.randi_range(-2, 2)
				rolls.append({"source": effect, "value": maxi(1, int(effect.v) + swing)})
		ice["pulp_rolls"] = rolls

func _start_turn() -> void:
	enc.turn += 1
	_update_lucida_record()
	enc["last_tags"] = []
	enc["tag_counts"] = {}
	enc["chain_draws"] = {}
	# ROT-001: TUMBLERs rotate one step at the start of each Rustler turn after the first.
	if enc.turn > 1:
		_rotate_tumblers()
	else:
		_mark_seen()
	if not CORE_LOOP:   # STRIP-001: fixed PULP, no FORTRESS rolls
		_roll_fortress_pulp()
	enc["cards_turn"] = 0         # SYNERGY-PLAYTEST-002: card plays this turn
	enc["last_script"] = {}
	enc["overclock_used"] = {}    # OVERCLOCK: once per turn per deployed copy (by uid)
	enc["salvage_used"] = {}      # SALVAGE: first DEADLOCK broken each turn, per deployed copy
	enc["salvage_due"] = 0
	enc["probes"] = []   # PROBE-003/004a: [{ice, n}], PROBEs played on each ICE (by instance, Q6) this turn
	# DET-001: a DETAINER's −1 BW from the last Corporation Response lands on this turn.
	bw = maxi(0, BW_PER_TURN - enc.bw_drain) + (1 if ghostware.has("ONE_TRICK") else 0)
	# GHOST-BUILD-001: BLACK MIRROR +1 BW every turn; OVERCLOCKED BUS +1 BW on each encounter's (layer's) first turn.
	bw += (1 if ghostware.has("BLACK_MIRROR") else 0) + (1 if ghostware.has("OVERCLOCKED_BUS") and enc.turn == 1 else 0)
	if bw_lag > 0:   # SUSPEND-003: SYSTEM LAG
		bw = maxi(0, bw - bw_lag)
		_say("SYSTEM LAG: −%d BW this turn." % bw_lag)
		bw_lag = 0
	enc.bw_drained = enc.bw_drain
	if enc.bw_drain > 0:
		_say("DETAINER: −%d BW this turn." % enc.bw_drain)
	enc.bw_drain = 0
	# REDLINER (RIOT ORIGIN): +1 BW at the start of your turn while TRACE is 20 or more.
	if rustler == "RIOT" and trace >= 20:
		bw += 1
		_say("REDLINER: +1 BW.")
	enc.decoy = false
	enc.cloak_turn = 0
	_virus_turn()
	shield = 0
	if trace >= 20:
		shield += (2 + amp) * _rack_count("PAIN_TOLERANCE")
	enc.breaks_turn = 0
	enc["broke_turn"] = []   # SUSPEND-003: the ICE the Rustler broke a subroutine on this turn (SIGNAL LOOP, CROSS SIGNAL)
	for p in installed:
		p.free_used = false   # BOOST-002: boosts are no longer cleared each turn (BOOST-001 superseded)
	enc["toolbelt_used"] = false
	for ice in enc.ice:
		ice.rainbow = -1
	_sync_strengths()
	if _rack_has("SURGE_PROTECTOR"):
		shield += (CardDB.param("SURGE_PROTECTOR", "shield") + amp) * _rack_count("SURGE_PROTECTOR")
	for k in enc.ice.size(): enc.ice[k]["str_turn_start"] = ice_str(k)   # SUSPEND-003: DESYNCHRONIZE's "lost this turn"
	var n := draw_size()
	if enc.turn == 1 and ghost_draw_enabled and footprint_band() == "GHOST":
		n += 1
	if enc.turn == 1 and ghostware.has("SIXTH_SENSE"):   # GHOST-BUILD-002: +1 card on each encounter's first turn
		n += 1
	if enc.turn == 1 and _rack_has("READY_STANCE"):
		n += _rack_count("READY_STANCE") * CardDB.param("READY_STANCE", "draw")
	# TURN-001: after the first turn, the hand was already drawn before the Corporation Response.
	if enc.turn == 1 or not CORE_LOOP:
		draw_cards(n)
	phase = "PLAYER"
	if is_opening() and enc.turn == 1:
		_event("EV-04", {"corp": "HALCYON"})
	# TRACE-003 PRIVACY UPDATE: random cards from the new hand, before any chosen DISCARD.
	if int(enc.get("random_discard", 0)) > 0:
		for _i in mini(int(enc.random_discard), hand.size()):
			var c: Dictionary = hand[rng.randi_range(0, hand.size() - 1)]
			hand.erase(c)
			discard.append(c)
			_say("PRIVACY UPDATE: %s discarded." % CardDB.def(c.id).name)
		enc.random_discard = 0
	# FIX-001: DISCARD subroutines resolve at the start of the Rustler's turn, after the draw.
	if enc.pending_discard > 0:
		var k: int = mini(enc.pending_discard, hand.size())
		enc.pending_discard = 0
		if k > 0:
			pending = {"kind": "discard", "n": k}
			phase = "CHOICE"
			_say("DISCARD %d: choose from your new hand." % k)

func draw_size() -> int:
	return max(1, BASE_DRAW + (1 if ghostware.has("BLEEDING_EDGE") else 0) - cortex)   # GHOST-BUILD-001: BLEEDING EDGE +1 DRAW

func draw_cards(n: int) -> void:
	drawing_depth += 1
	for i in n:
		# HAND-MAX-001: a full hand stops the draw before any REBOOT.
		if hand.size() >= MAX_HAND: break
		if draw_pile.is_empty():
			if discard.is_empty(): break
			draw_pile.assign(discard)
			discard.clear()
			_shuffle(draw_pile)
			_queue_reboot()
		hand.append(draw_pile.pop_back())
	drawing_depth -= 1
	if drawing_depth == 0: _drain_reboots()

func _queue_reboot() -> void:
	reboots += 1
	pending_reboots += 1
	_say("REBOOT %d." % reboots)

func force_reboot() -> void:
	draw_pile.append_array(discard)
	discard.clear()
	_shuffle(draw_pile)
	_queue_reboot()
	if drawing_depth == 0: _drain_reboots()

func _drain_reboots() -> void:
	if draining_reboots: return
	draining_reboots = true
	var guard := 0
	while pending_reboots > 0 and phase != "DEAD":
		pending_reboots -= 1
		guard += 1
		if guard > 128:
			_say("REBOOT loop safeguard reached; stop resolving the repeating trigger chain.")
			pending_reboots = 0
			break
		if ghostware.has("HEARTBEAT"): trace = maxi(0, trace - 2)
		for ice in enc.ice.duplicate():
			match ice_definition(ice).get("ability", ""):
				"REBOOT_SPAM": _apply_effect({"k": "INSERT", "card": "SPAM", "to": "draw", "v": 1})
				"REBOOT_FORGET": _apply_effect({"k": "FORGET", "v": 1})
		for card in rack.duplicate():
			match card.id:
				"WARM_BOOT": shield += 5 + amp
				"ROLLING_RESTART": amp += 1
				"SHORT_LOOP":
					bw += 1 + amp
					draw_cards(2 + amp)
		_sync_strengths()
	draining_reboots = false

func finish_scan() -> void:
	_finish_scan()
	_resume_compiled()

func _finish_scan() -> void:
	if pending.get("kind", "") != "scan": return
	var top: Array = pending.cards
	var bottom: Array = []
	for uid in pending.bottom:
		bottom.append(_take_from(top, uid))
	bottom.reverse()
	top.reverse()
	draw_pile = bottom + draw_pile + top
	pending = {}
	phase = "PLAYER"
	draw_cards(1)

func ram_total() -> int:
	var t := BASE_RAM + ram_bonus_node + (1 if ghostware.has("EXPANDED_MEMORY") else 0) + (2 if ghostware.has("LONG_MEMORY") else 0)   # GHOST-BUILD-001; CAPS-002 MEMORY SPIKE
	for p in installed:
		t += CardDB.def(p.inst.id).get("ram_bonus", 0)
	return t

func ram_used() -> int:
	var t := 0
	for p in installed:
		t += CardDB.def(p.inst.id).get("ram", 0)
	return t

func can_play(uid: int) -> Dictionary:
	if phase != "PLAYER":
		return {"ok": false, "reason": "Not your turn"}
	var inst := _find(hand, uid)
	if inst.is_empty():
		return {"ok": false, "reason": "Not in hand"}
	var d := CardDB.def(inst.id)
	if (inst.id == "GARBAGE_COLLECT" or d.get("compiled", []).has("GARBAGE_COLLECT")) and hand.filter(func(c): return c.uid != uid and not CardDB.persistent(c.id)).is_empty():
		return {"ok": false, "reason": "Need another hand card to BURN"}   # TRACE-002: PERSISTENT cards can't be BURNED
	if d.get("unplayable", false):
		return {"ok": false, "reason": "Can't be played"}
	if CORE_LOOP and inst.id == "DEFRAG" and hand.size() < 2:
		return {"ok": false, "reason": "Need another hand card to discard"}
	if inst.id == "REPRISE":   # SYNERGY-PLAYTEST-002 (UI-PROTOCOL-001 playtest)
		var again := reprise_source()
		if again == "":
			return {"ok": false, "reason": "No SCRIPT to repeat this turn"}
		if again in ["DEFRAG", "GARBAGE_COLLECT"] and hand.size() < 2:
			return {"ok": false, "reason": "Need another hand card for %s" % CardDB.def(again).name}
	if bw < card_cost(inst.id, uid):
		return {"ok": false, "reason": "Need %d BW" % card_cost(inst.id, uid)}
	if d.get("suspend", false):   # SUSPEND-003: no play without something it could do
		var why := suspend_play_check(inst.id, uid)
		if why != "": return {"ok": false, "reason": why}
	if cred < int(d.get("cred_cost", 0)):
		return {"ok": false, "reason": "Need %d CRED" % d.cred_cost}
	if d.has("target_types") and not enc.ice.any(func(ice): return d.target_types.has(ice_definition(ice).type)):
		return {"ok": false, "reason": "Need a FORTRESS or VOID target"}
	if d.has("breaker") and not d.breaker.get("same_ice", false) and _breaker_targets(d.breaker, -1).is_empty():
		return {"ok": false, "reason": "No subroutine it can break"}
	if d.has("breaker") and d.breaker.get("same_ice", false):
		var any := false
		for i in enc.ice.size():
			if not _breaker_targets(d.breaker, i).is_empty():
				any = true
		if not any:
			return {"ok": false, "reason": "No ICE at STR 0 with a subroutine to break" if d.breaker.has("max_str") else "No ICE with 5+ virus counters"}
	if inst.id == "FLASHPOINT" and _flashpoint_targets().is_empty():
		return {"ok": false, "reason": "No ICE at STR 3 or less"}
	if d.type == "PROGRAM" and ram_used() + d.get("ram", 0) > ram_total():
		return {"ok": false, "reason": "Not enough RAM"}
	return {"ok": true, "reason": ""}

func play_card(uid: int, target: int = -1, mode: String = "") -> bool:
	## mode: for a card with modes (PROBE-004a), one of play_modes(id, target); "" means the card's first mode.
	## UI-PROTOCOL-001 / SYNERGY-PLAYTEST-002: a successful play then fires the active Protocols' card-play
	## triggers (never the copy that was just deployed) and any SALVAGE that a break left waiting.
	var ok := _play_card(uid, target, mode)
	if ok:
		_after_card_played(uid)
		_flush_salvage()
	return ok

func _play_card(uid: int, target: int, mode: String) -> bool:
	var chk := can_play(uid)
	if not chk.ok:
		_say(chk.reason)
		return false
	var inst := _find(hand, uid)
	var d := CardDB.def(inst.id)
	var td := play_def(inst.id)   # targeting: REPRISE takes its SCRIPT's target and mode, chosen fresh
	if td.get("target", false) and (target < 0 or target >= enc.ice.size()):
		_say("Choose an ICE for %s." % d.name)
		return false
	if td.has("target_type") and ice_definition(enc.ice[target]).type != td.target_type:
		_say("%s needs a %s." % [d.name, td.target_type])
		return false
	if td.has("target_types") and not td.target_types.has(ice_definition(enc.ice[target]).type):
		_say("Choose a FORTRESS or VOID for %s." % d.name)
		return false
	if td.has("breaker") and td.breaker.get("same_ice", false) and (target < 0 or _breaker_targets(td.breaker, target).is_empty()):
		_say("Choose an ICE at STR 0." if d.breaker.has("max_str") else "Choose an ICE with 5 or more virus counters.")
		return false
	for part_id in d.get("compiled", []):
		var part := CardDB.def(part_id)
		if part.has("target_types") and not part.target_types.has(ice_definition(enc.ice[target]).type): return false
		if part.has("target_type") and part.target_type != ice_definition(enc.ice[target]).type: return false
	if td.has("modes"):
		if mode == "": mode = String(td.modes[0].id)
		if not play_modes(inst.id, target).has(mode):
			_say("Nothing hidden to reveal." if mode == "reveal" else "%s can't do that here." % d.name)
			return false
	if d.get("suspend", false) and td.get("target", false) and not suspend_target_ok(inst.id, target):
		_say(suspend_target_reason(inst.id, target))   # SUSPEND-003: refused before paying, so nothing is spent
		return false
	var paid := card_cost(inst.id, uid, target)
	if bw < paid:
		_say("Need %d BW" % paid)
		return false
	_take_from(hand, uid)
	if td.has("modes"): inst["mode"] = mode
	inst["previous_tags"] = enc.get("last_tags", []).duplicate()
	inst["chain_active"] = enc.get("last_tags", []).has(d.get("chain", ""))
	enc["last_tags"] = d.tags.duplicate()
	for tag in d.tags:
		enc.tag_counts[tag] = int(enc.tag_counts.get(tag, 0)) + 1
	played[inst.id] = int(played.get(inst.id, 0)) + 1
	if d.type != "BLOATWARE":
		enc["cards_turn"] = int(enc.get("cards_turn", 0)) + 1   # successful card plays this turn (OVERCLOCK, AFTERBURN)
	enc["last_played"] = {"uid": inst.uid, "id": inst.id, "type": String(d.type), "tags": d.tags.duplicate()}
	if d.type == "SCRIPT":   # REPRISE repeats the previous SCRIPT played this turn
		enc["last_script_before"] = enc.get("last_script", {})
		enc["last_script"] = {"id": "" if d.has("compiled") else String(inst.id), "mode": mode, "ice_ref": target_ice_ref(target)}
	bw -= paid
	cred -= int(d.get("cred_cost", 0))
	if d.type == "BLOATWARE":
		# BURNED-001b (designer 2026-11-27): cleared SPAM does not return; it disappears for good.
		_say("SPAM cleared.")
		return true
	var target_ref: Dictionary = enc.ice[target] if target >= 0 and target < enc.ice.size() else {}
	if d.get("trace_cost", 0) > 0:
		add_trace(d.trace_cost, false)
	if not target_ref.is_empty():
		target = enc.ice.find(target_ref)
	match d.type:
		"PROGRAM":
			installed.append({"inst": inst, "boost": 0, "free_used": false})
			_on_program_installed()
			if d.has("extract_on_install"):
				extract(extractor_amount(d.extract_on_install))
			if d.get("ram_bonus", 0) > 0:
				_event("EV-26")
		"PROTOCOL":
			rack.append(inst)
		"SCRIPT":
			if d.has("compiled"):
				compiled_owner = inst
				compiled_target = target_ref
				compiled_queue = d.compiled.duplicate()
				compiled_burn = false
				_resume_compiled()
				return true
			var burn := _resolve_script(inst, target)
			if burn and String(enc.get("last_script", {}).get("id", "")) == String(inst.id):
				enc.last_script["burned"] = true   # REPRISE can't repeat a BURNED SCRIPT (CARD-REVIEW-001)
			if pending.is_empty() or pending.get("card_uid", -1) != uid:
				if burn:
					burned.append(inst)
				else:
					discard.append(inst)
	if inst.get("chain_active", false): _chain_bonus()
	if d.tags.has("CLOAK"):
		enc.cloak_turn += 1
		_reactive_cloak()
	_check_low_vitae()
	return true

func _resolve_script(inst: Dictionary, target: int) -> bool:
	if CardDB.def(inst.id).get("suspend", false):
		return _resolve_suspend(inst, target)
	match inst.id:
		"ZERO_FOOTPRINT":
			trace = maxi(0, trace - mini(10, maxi(0, footprint_cap() - footprint())))
			return true
		"STACK_SMASH":   # CARD-REVIEW-001: every ICE in the encounter, no target
			var n := int(enc.tag_counts.get("EXPLOIT", 0)) * CardDB.param("STACK_SMASH", "str_per")
			for j in enc.ice.size(): reduce_ice_str(j, n)
		"FLATLINE", "KNOCKOUT", "SECOND_WIND":
			if reduce_ice_str(target, int(CardDB.def(inst.id).zeroed_reduction)):
				match inst.id:
					"FLATLINE": trace = maxi(0, trace - 4)
					"SECOND_WIND": bw += 1
					"KNOCKOUT":
						var br := {"same_ice": true}
						if not _breaker_targets(br, target).is_empty():
							pending = {"kind": "card_break", "n": 1, "ice": target, "breaker": br, "card_uid": inst.uid, "card": "KNOCKOUT"}
							discard.append(inst)
							phase = "CHOICE"
		"CULL":
			if virus_total(target) > 0:
				pending = {"kind": "cull", "ice_ref": enc.ice[target], "n": 3, "card_uid": inst.uid}
				discard.append(inst)
				phase = "CHOICE"
		"HARVEST":
			extract(3 * int(enc.ice[target].virus.get("LEECH", 0)))
			enc.ice[target].virus.erase("LEECH")
		"PIVOT":
			# CSA-04d (CHAIN-PARK-001 follow-up) and PIVOT-001 (designer 2026-11-28): −1 STR; then, if the
			# target is at 0 STR (whether this play or an earlier one put it there), break one of its
			# subroutines for free, chosen by the Rustler; no prompt when only one qualifies.
			reduce_ice_str(target, int(CardDB.def(inst.id).zeroed_reduction))
			if ice_str(target) == 0:
				var br := {"same_ice": true}
				var options := _breaker_targets(br, target)
				if options.size() == 1:
					_do_break(options[0].x, options[0].y)
				elif options.size() > 1:
					pending = {"kind": "card_break", "n": 1, "ice": target, "breaker": br, "card_uid": inst.uid, "card": "PIVOT"}
					discard.append(inst)
					phase = "CHOICE"
		"COVER_FIRE": shield += 5 if inst.get("chain_active", false) else 3
		"HANDOFF":
			trace = maxi(0, trace - 2)
			if inst.get("chain_active", false): draw_cards(1)
		"FORCE_REBOOT":
			force_reboot()
			return true
		"PORT_SCAN":
			var cards := []
			for _i in mini(3, draw_pile.size()): cards.append(draw_pile.pop_back())
			pending = {"kind": "scan", "cards": cards, "bottom": [], "card_uid": inst.uid}
			discard.append(inst)
			phase = "CHOICE"
		"GARBAGE_COLLECT":
			# TRACE-002: PERSISTENT cards (TRACER) can't be BURNED.
			pending = {"kind": "burn_hand", "options": hand.filter(func(c): return not CardDB.persistent(c.id)).map(func(c): return c.uid), "card_uid": inst.uid}
			discard.append(inst)
			phase = "CHOICE"
		"TAIL_CALL":
			var opts := discard.filter(func(c): return CardDB.def(c.id).type == "SCRIPT").map(func(c): return c.uid)
			if not opts.is_empty():
				pending = {"kind": "retrieve", "options": opts, "card_uid": inst.uid}
				discard.append(inst)
				phase = "CHOICE"
		"PULP_SHIELD": shield += CardDB.param("PULP_SHIELD", "shield")
		# SYNERGY-PLAYTEST-002 scripts (UI-PROTOCOL-001 playtest)
		"FOLLOW_THROUGH":
			var extra: int = CardDB.param("FOLLOW_THROUGH", "bonus") if inst.get("previous_tags", []).has("EXPLOIT") else 0
			reduce_ice_str(target, CardDB.param("FOLLOW_THROUGH", "str_down") + extra)
		"ESCALATION": reduce_ice_str(target, int(enc.tag_counts.get("EXPLOIT", 0)) * CardDB.param("ESCALATION", "str_per"))
		"AFTERBURN":
			if int(enc.get("cards_turn", 0)) - 1 >= CardDB.param("AFTERBURN", "others"):
				shield += CardDB.param("AFTERBURN", "shield")
		"REPRISE":
			# CARD-REVIEW-001 / EFFECT-REPEAT-001 ECHO, designer ruling 2026-11-28 09:33: repeat the previous
			# SCRIPT's effect (not its play) with a fresh legal target and mode; conditions read now; its
			# penalties (+TRACE) apply again; a repeated PROBE counts as another PROBE on that ICE. No BW
			# charge, no card-play triggers, no tag counters. Interactive effects park their source, as
			# COMPILED parts do.
			var src := String(enc.get("last_script_before", {}).get("id", ""))
			var part := inst.duplicate()
			part.id = src
			part["mode"] = String(inst.get("mode", ""))
			part["reprise"] = true
			var sd := CardDB.def(src)
			_say("REPRISE: %s again." % sd.name)
			if int(sd.get("trace_cost", 0)) > 0: add_trace(int(sd.trace_cost), false)
			_resolve_script(part, target)
			_take_from(discard, inst.uid); _take_from(burned, inst.uid)
			if not pending.is_empty() and pending.get("card_uid", -1) == inst.uid:
				discard.append(inst)   # the choice is open; REPRISE itself is already in the discard pile
		"PROBE":
			# PROBE-004a: choose one. Both modes add to the same per-ICE, per-turn count (PROBE-003, Q6).
			# A REPRISE of PROBE counts as another PROBE on that ICE (designer 2026-11-28 09:33).
			_probe_count_add(target)
			if String(inst.get("mode", "weaken")) == "reveal":
				_probe_reveal_all(target)
			else:
				reduce_ice_str(target, CardDB.param("PROBE", "modes.weaken.amount"))
		# ECHO
		"SMOKESCREEN":
			shield += CardDB.param("SMOKESCREEN", "shield")
			enc.smoke = CardDB.param("SMOKESCREEN", "trace_less")
		"DEAD_AIR":
			var opts := []
			for c in hand:
				if not c.cached:
					opts.append(c.uid)
			if not opts.is_empty():
				pending = {"kind": "cache", "options": opts, "card_uid": inst.uid}
				discard.append(inst)
				phase = "CHOICE"
		"MUFFLE": trace = maxi(0, trace - 2)
		"GHOST_STEP": draw_cards(2)
		"PATIENCE": shield += 5 if enc.trace_gained_enc == 0 else 2   # CARD-REVIEW-002 (designer 2026-12-05): +4 -> +5
		"DECOY_SIGNAL": enc.decoy = true
		"VANISH":
			enc.vanish = true
			return true
		"BLACKOUT":
			enc.blackout = true
			return true
		# RIOT
		"OVERLOAD": reduce_ice_str(target, CardDB.param("OVERLOAD", "str_down"))
		"FEEDBACK": reduce_ice_str(target, trace / CardDB.param("FEEDBACK", "per_trace") * CardDB.param("FEEDBACK", "str_down"))
		"ADRENAL_SPIKE": bw += CardDB.param("ADRENAL_SPIKE", "bw_gain")
		"LAY_LOW": trace = maxi(0, trace - CardDB.param("LAY_LOW", "trace_down"))
		"SMASH": reduce_ice_str(target, 4)
		"ROAR": draw_cards(2)
		"CRASH_CART":
			trace = maxi(0, trace - 3)
			shield += 2
		"FLASHPOINT":
			var refs := []
			for st in _flashpoint_targets():
				refs.append([enc.ice[st.x], st.y])
			for r in refs:
				var idx: int = enc.ice.find(r[0])
				if idx >= 0 and sub_breakable(idx, r[1]):
					_do_break(idx, r[1])
					if phase == "DEAD": return true   # HEARTH-001: a fatal GUARD hit stops the rest
		"NO_WITNESSES":
			if trace >= 30:
				trace = 10
			return true
		# VECTOR
		"INJECT", "SCRAMBLER", "BLINDFOLD", "LEECHWARE", "WORMHOLE", "COCKTAIL":
			var inf: Dictionary = CardDB.def(inst.id).infect
			for k in inf:
				infect(target, k, inf[k])
		"OUTBREAK":
			var vv: Dictionary = enc.ice[target].virus
			for k in vv.keys():
				vv[k] = vv[k] * 2
		"PANDEMIC":
			var src: Dictionary = enc.ice[target].virus.duplicate()
			for j in enc.ice.size():
				if j != target:
					for k in src:
						infect(j, k, src[k])
		"QUARANTINE": shield += mini(6, virus_total(target))
		"SHATTER":
			enc["shatter_ice"] = enc.ice[target]
			_say("SHATTER: SLEDGE can break %s this turn." % ice_definition(enc.ice[target]).name)
		"BORROWED_CREDENTIALS":
			if not enc.has("borrowed_ice"):
				enc.borrowed_ice = []
			if not enc.borrowed_ice.any(func(ice): return is_same(ice, enc.ice[target])):
				enc.borrowed_ice.append(enc.ice[target])
			_say("BORROWED CREDENTIALS: HUSH can break %s this turn." % ice_definition(enc.ice[target]).name)
		"BRUTE_FORCE", "RUNTIME_ERROR", "HOST_TAKEOVER", "NULL_POINTER":
			var br: Dictionary = CardDB.def(inst.id).breaker
			if _breaker_targets(br, target if br.get("same_ice", false) else -1).is_empty(): return false
			pending = {"kind": "card_break", "n": br.n, "ice": target if br.get("same_ice", false) else -1,
				"breaker": br, "card_uid": inst.uid, "card": CardDB.def(inst.id).name}
			if inst.id == "NULL_POINTER": burned.append(inst)
			else: discard.append(inst)
			phase = "CHOICE"
			return inst.id == "NULL_POINTER"
		"GHOST_SIGNAL":
			enc.ghost = true
			return true
		"HARDENED_SHELL": shield += CardDB.param("HARDENED_SHELL", "shield")
		"FLINCH":
			shield += CardDB.param("FLINCH", "shield")
			return true
		"MIRROR":
			shield += CardDB.param("MIRROR", "shield")
			draw_cards(CardDB.param("MIRROR", "draw"))
		"DEEP_PROBE": reduce_ice_str(target, CardDB.param("DEEP_PROBE", "str_down") if CORE_LOOP else 4)   # STR-001: −5 in the core-loop build
		"STRESS_TEST":
			for i in enc.ice.size():
				reduce_ice_str(i, CardDB.param("STRESS_TEST", "str_down"))
		"JAMMER": enc["jammer"] = CardDB.param("JAMMER", "subroutines")   # RIDER-001: the first 2 TRACE subroutines next response add 0
		"DEFRAG":
			if CORE_LOOP:   # DEFRAG-001: discard 1 card, then draw 2
				pending = {"kind": "discard", "n": CardDB.param("DEFRAG", "discard"), "then_draw": CardDB.param("DEFRAG", "draw")}
				phase = "CHOICE"
				_say("DEFRAG: choose a card to discard, then draw %d." % CardDB.param("DEFRAG", "draw"))
			else:
				draw_cards(1)
		"STIM_PATCH": draw_cards(CardDB.param("STIM_PATCH", "draw"))
		"BURST":
			if CORE_LOOP:   # BURST-001: 3 BW, gain 5 BW; this copy costs 1 more each play this encounter; not BURNED
				bw += CardDB.param("BURST", "bw_gain")
				core_stats.max_bw = maxi(int(core_stats.max_bw), bw)
				enc["burst_plays"] = enc.get("burst_plays", {})
				enc.burst_plays[inst.uid] = int(enc.burst_plays.get(inst.uid, 0)) + 1
			else:
				bw += 1
				return true
		"SCRUB": trace = max(0, trace - CardDB.param("SCRUB", "trace_down"))
		"BURN_NOTICE":
			trace = trace / 2
			return true
		"PATCH_KIT":
			heal(CardDB.param("PATCH_KIT", "heal"))
			return true
		"PAYDAY": extract(12)
		"BALANCED_LOAD":
			shield += CardDB.param("BALANCED_LOAD", "shield")
			reduce_ice_str(target, CardDB.param("BALANCED_LOAD", "str_down"))
		"UNINSTALLER":
			var opts := []
			for c in hand:
				if CardDB.def(c.id).type == "BLOATWARE" and not CardDB.persistent(c.id):   # TRACE-002: PERSISTENT can't be BURNED
					opts.append(c.uid)
			# CARD-REVIEW-002 (designer 2026-12-05): after the BURN, the Rustler chooses DRAW or GAIN VITAE (prompt every time).
			pending = {"kind": "uninstaller" if not opts.is_empty() else "uninstaller_reward", "options": opts if not opts.is_empty() else [0, 1], "card_uid": inst.uid}
			discard.append(inst)
			phase = "CHOICE"
		"FIELD_KIT":
			var progs := []
			for c in draw_pile:
				if CardDB.def(c.id).type == "PROGRAM":
					progs.append(c.uid)
			if not progs.is_empty():
				pending = {"kind": "field_kit", "options": progs, "card_uid": inst.uid}
				discard.append(inst)
				phase = "CHOICE"
	return false

func unload(uid: int) -> void:
	## Core Rules §3.1: unload a Program for 0 BW in your turn; it goes to the discard pile.
	if phase != "PLAYER":
		return
	_discard_program(uid)

func _discard_program(uid: int) -> void:
	for i in installed.size():
		if installed[i].inst.uid == uid:
			discard.append(installed[i].inst)
			installed.remove_at(i)
			return

## SKELETON-KEY-001 (designer 2026-11-29): SKELETON KEY, the general Icepick. STR 0 that can't be raised (it has
## no pick profile, so boosts never apply). Its paid action, {skeleton.cost} BW: choose one ICE of any type whose STR is
## {skeleton.max_str}; break up to {skeleton.n} of its visible subroutines (the normal limits: active or revealed, not
## BOOTING-locked, SEQUENCED order); then it uninstalls to the discard pile. Paid and uninstalled at once; the breaks
## are an optional card_break choice the Rustler can finish early.
func can_skeleton(uid: int) -> Dictionary:
	if phase != "PLAYER":
		return {"ok": false, "reason": "Not your turn"}
	var program := _installed_entry(uid)
	if program.is_empty() or not CardDB.def(program.inst.id).has("skeleton"):
		return {"ok": false, "reason": "SKELETON KEY must be installed"}
	var sk: Dictionary = CardDB.def(program.inst.id).skeleton
	if bw < int(sk.cost):
		return {"ok": false, "reason": "Need %d BW" % int(sk.cost)}
	if _breaker_targets(_skeleton_breaker(sk), -1).is_empty():
		return {"ok": false, "reason": "No ICE at STR %d with a visible subroutine to break" % int(sk.max_str)}
	return {"ok": true, "reason": ""}

func _skeleton_breaker(sk: Dictionary) -> Dictionary:
	return {"n": int(sk.n), "same_ice": true, "max_str": int(sk.max_str)}

func use_skeleton(uid: int) -> bool:
	if not can_skeleton(uid).ok:
		return false
	var sk: Dictionary = CardDB.def(_installed_entry(uid).inst.id).skeleton
	bw -= int(sk.cost)
	unload(uid)
	pending = {"kind": "card_break", "n": int(sk.n), "ice": -1, "breaker": _skeleton_breaker(sk),
		"card": "SKELETON KEY", "optional": true}
	phase = "CHOICE"
	_say("SKELETON KEY: break up to %d visible subroutines on one ICE at STR %d, then it's uninstalled." % [int(sk.n), int(sk.max_str)])
	return true

## An optional card_break (SKELETON KEY's "up to") can be finished before every break is used.
func finish_card_break() -> bool:
	if phase != "CHOICE" or pending.get("kind", "") != "card_break" or not pending.get("optional", false):
		return false
	pending = {}
	phase = "PLAYER"
	return true

func can_uninstall_cache(uid: int) -> Dictionary:
	if phase != "PLAYER":
		return {"ok": false, "reason": "Not your turn"}
	var program := _installed_entry(uid)
	if program.is_empty() or not CardDB.def(program.inst.id).get("uninstall_cache", false):
		return {"ok": false, "reason": "SMASH & GRAB must be installed"}
	if bw < 1:
		return {"ok": false, "reason": "Need 1 BW"}
	if hand.filter(func(c): return c.uid != uid).is_empty():
		return {"ok": false, "reason": "Need another card in hand to CACHE"}
	return {"ok": true, "reason": ""}

func uninstall_cache(uid: int) -> bool:
	if not can_uninstall_cache(uid).ok:
		return false
	var options := hand.filter(func(c): return c.uid != uid).map(func(c): return c.uid)
	bw -= 1
	unload(uid)
	# Two end-turn checkpoints: the activation turn, then the next Rustler
	# turn. Count turns, not enc.turn, which restarts at each ICE layer.
	pending = {"kind": "cache", "options": options, "cache_turns": 2,
		"title": "SMASH & GRAB", "description": "Choose another card in your hand. CACHE expires at the end of your next Rustler turn."}
	phase = "CHOICE"
	_say("SMASH & GRAB uninstalled for 1 BW. Choose a hand card to CACHE.")
	return true

func _expire_temporary_cache() -> void:
	for card in hand:
		if not card.has("cache_turns"):
			continue
		card.cache_turns -= 1
		if card.cache_turns <= 0:
			card.cached = false
			card.erase("cache_turns")
			_say("%s: temporary CACHE expires." % CardDB.def(card.id).name)

func end_turn() -> void:
	if phase != "PLAYER": return
	# CAPS-003: a CAP still waiting for a slot when the turn ends is left behind (the screen asks before END TURN).
	while cap_offer != "": take_cap_offer(-1)
	core_stats.turns += 1
	core_stats.unspent_bw += bw
	for c in hand:
		if can_play(c.uid).ok:
			core_stats.playable_left += 1
			if not c.id in ["BASIC_EXTRACTOR", "CORTEX_BUFFER"]:
				core_stats.playable_left_real += 1
	_end_turn_effects()

func _end_turn_effects() -> void:
	# §4.3 end of turn: TRACERs in hand resolve (TRACE-003, before the Extractors so ACCOUNT FREEZE can stop them);
	# Extractors pay out; the legacy TRACER in hand adds TRACE.
	var frozen := _corporate_tracers_end_turn()
	var long_game: int = 2 * _rack_count("LONG_GAME") if trace < 10 else 0
	var cred_before := cred
	var skimmed: Array = []
	for p in installed:
		if frozen: break
		var d := CardDB.def(p.inst.id)
		if d.has("extract"):
			var amt: int = d.extract + amp
			if d.has("extract_quiet") and enc.trace_gained_enc == 0:
				amt = d.extract_quiet + amp
			extract(extractor_amount(amt + long_game))
			if p.inst.id == "SKIMMER": skimmed.append(p.inst.uid)   # CARD-REVIEW-002: pays once, then uninstalls
			if d.get("extract_trace", 0) > 0 and trace < d.get("extract_trace_below", 9999):
				add_trace(d.extract_trace, false)
		elif p.inst.id == "SILENT_PARTNER":
			if enc.cloak_turn > 0:
				extract(extractor_amount(2 * enc.cloak_turn + amp + long_game))
	# DEADLOCK-PAIN-001 / EXPOSED-001a (from 0d8d78d): what the Extractors paid this END TURN, for the log and, on the
	# BREACH turn, for the screen the encounter ends on (presentation only; rules never read it).
	if not enc.is_empty():
		enc["turn_payout"] = cred - cred_before
		if int(enc.turn_payout) > 0:
			_say("Extractors pay %d CRED." % int(enc.turn_payout))
	# CARD-REVIEW-002 (designer 2026-12-05): SKIMMER uninstalls after its end-of-turn extract (to the discard pile, §3.1).
	for u in skimmed:
		_discard_program(u)
		_say("SKIMMER uninstalls.")
	# TRACE-002 (designer 2026-11-29; legacy profile, used only by a corporation without a TRACER pool): each TRACER in hand: +3 TRACE; then Black ICE joins if there is none (not after BREACH).
	var tracers := hand.filter(func(c): return c.id == "TRACER").size()
	for _t in tracers:
		add_trace(3, false)
	if tracers > 0 and not enc.is_empty() and not enc.get("breached", false) and not _black_ice_present():
		_add_black_ice()
	# MEMORY-LANE-001: each MEMORY in hand (CACHED included) removes 2 SHIELD, floored at 0, before cleanup, the next
	# draw and the response. It deals no VITAE damage.
	var lost := memory_shield_loss()
	if memory_in_hand() > 0:
		shield -= lost
		_say("MEMORY: %d in hand, −%d SHIELD." % [memory_in_hand(), lost])
	_expire_temporary_cache()
	enc.erase("borrowed_ice")
	bw = 0
	# SHATTER's price: SLEDGE drops to STR 0 for the rest of the encounter.
	if enc.get("shatter_ice") != null:
		enc.shatter_ice = null
		for p in installed:
			if p.inst.id == "SLEDGE":
				p.boost = -pick_base_str("SLEDGE")
		_say("SHATTER: SLEDGE drops to STR 0.")
	_sync_strengths()
	if enc.turn >= 6 and enc.breaks_turn == 0 and not enc.breached:
		_event("EV-10")
	if enc.breached:
		# DEADLOCK-PAIN-001 (designer 2026-12-02): BREACH ends the encounter at END TURN. End-of-turn effects have
		# resolved (Extractors first); the Corporation Response is skipped and nothing fires. No PARTING SHOT.
		_say("BREACHED: Corporation Response skipped. Nothing fires.")
		_cleanup()
		_after_breach()
		return
	if CORE_LOOP:   # TURN-001: discard and draw the next hand before the Corporation Response
		_cleanup()
		draw_cards(draw_size())
	_begin_response()

## TRACE-003 / PLAYTEST-ICE-001 (designer 2026-12-02: "End of turn in hand"): each HALCYON TRACER in hand at END TURN
## resolves its card, in hand order. Returns true if ACCOUNT FREEZE stops the Extractors this turn.
func _corporate_tracers_end_turn() -> bool:
	var frozen := false
	for c in hand.duplicate():
		var id := String(c.id)
		if id == "TRACER" or not is_tracer(id): continue
		var d := CardDB.def(id)
		match id:
			"TRACER_HALCYON_IDENTITY_CHECK":
				var lost := mini(cred, CardDB.param("TRACER_HALCYON_IDENTITY_CHECK", "cred_loss"))
				cred -= lost
				_say("%s: −%d CRED." % [d.name, lost])
			"TRACER_HALCYON_HOUSE_CALL":
				if not enc.is_empty() and not enc.get("breached", false) and not _black_ice_present():
					_say("%s: Black ICE joins the encounter." % d.name)
					_add_black_ice()
			"TRACER_HALCYON_ACTIVITY_REPORT":
				_say("%s: +%d TRACE." % [d.name, CardDB.param("TRACER_HALCYON_ACTIVITY_REPORT", "trace")])
				add_trace(CardDB.param("TRACER_HALCYON_ACTIVITY_REPORT", "trace"), false, false)   # PLAYTEST-ICE-001a: raises TRACE, never earns a TRACER
			"TRACER_HALCYON_ACCOUNT_FREEZE":
				frozen = true
				_say("%s: Extractors do not pay this turn." % d.name)
			"TRACER_HALCYON_ACCESS_DENIED":
				bw_lag += CardDB.param("TRACER_HALCYON_ACCESS_DENIED", "bw_loss")
				_say("%s: −%d BW next turn." % [d.name, CardDB.param("TRACER_HALCYON_ACCESS_DENIED", "bw_loss")])
			"TRACER_HALCYON_PRIVACY_UPDATE":
				if not enc.is_empty(): enc.random_discard = int(enc.get("random_discard", 0)) + CardDB.param("TRACER_HALCYON_PRIVACY_UPDATE", "discard")
				_say("%s: discard %d random cards from your next hand." % [d.name, CardDB.param("TRACER_HALCYON_PRIVACY_UPDATE", "discard")])
	if not enc.is_empty(): _flush_tracers()
	return frozen

func _probe_extra(target: int) -> int:
	## PROBE-003: +1 BW for each PROBE already played on that ICE this turn. No target: the cheapest ICE.
	if target >= 0 and target < enc.ice.size():
		return _probe_count(enc.ice[target]) * CardDB.param("PROBE", "escalation")
	var best := 999
	for ice in enc.ice:
		best = mini(best, _probe_count(ice))
	return 0 if best == 999 else best * CardDB.param("PROBE", "escalation")

func _probe_count(ice: Dictionary) -> int:
	## Q6 (designer 2026-11-27): the count belongs to the ICE instance, so two copies of one ICE count apart.
	for e in enc.get("probes", []):
		if is_same(e.ice, ice): return int(e.n)
	return 0

func _probe_count_add(i: int) -> void:
	if i < 0 or i >= enc.ice.size(): return
	if not enc.has("probes"): enc["probes"] = []
	for e in enc.probes:
		if is_same(e.ice, enc.ice[i]):
			e.n = int(e.n) + 1
			return
	enc.probes.append({"ice": enc.ice[i], "n": 1})

func hidden_subs(i: int) -> int:
	## Subroutines on ICE i that are face-down and unbroken.
	var n := 0
	for s in enc.ice[i].seen.size():
		if not enc.ice[i].seen[s] and not enc.ice[i].broken[s]: n += 1
	return n

func play_modes(id: String, target: int) -> Array:
	## The modes card `id` may be played in against ICE `target`, in card order; [] for cards without
	## modes. PROBE-004a: "weaken" (−2 STR) on any ICE; "reveal" only on a VOID with hidden subroutines.
	## Labels live in cards.json ("modes"); legality lives here.
	var d := play_def(id)
	if not d.has("modes") or target < 0 or target >= enc.get("ice", []).size():
		return []
	var out := []
	for m in d.modes:
		match String(m.id):
			"weaken": out.append("weaken")
			"reveal":
				if ice_definition(enc.ice[target]).type == "VOID" and hidden_subs(target) > 0: out.append("reveal")
	return out

## VOID ICEPICK (CARD-REVIEW-001): the next concealed subroutine on that ICE, in resolution order (top
## to bottom), is revealed; nothing happens when none remain.
func _reveal_next(ice: Dictionary) -> void:
	var d := ice_definition(ice)
	for s in d.subs.size():
		if not ice.seen[s] and not ice.broken[s]:
			ice.seen[s] = true
			ice["reveal"] = maxi(int(ice.get("reveal", 0)), s + 1)
			_say("VOID Icepick reveals a hidden subroutine on %s." % d.name)
			return

func _probe_reveal_all(i: int) -> void:
	## PROBE-004a: reveal every hidden subroutine of the target VOID; each is then active and breakable.
	var ice: Dictionary = enc.ice[i]
	var d := ice_definition(ice)
	var shown := 0
	for s in d.subs.size():
		if not ice.seen[s] and not ice.broken[s]:
			ice.seen[s] = true
			ice["reveal"] = maxi(int(ice.get("reveal", 0)), s + 1)
			shown += 1
	_say("PROBE reveals %d hidden subroutine%s on %s." % [shown, "" if shown == 1 else "s", d.name])

# =====================================================================
# Corporation Response (Core Rules §4.4)
# =====================================================================

func response_preview() -> Array:
	## Every unbroken subroutine resolves left to right, top to bottom (ICE Design doc: response preview).
	var steps := []
	if enc.is_empty():
		return steps
	for i in enc.ice.size():
		var ice: Dictionary = enc.ice[i]
		var d := ice_definition(ice)
		for s in active_subs(i):
			# SUSPEND-001 (Core Rules §5.3a): a suspended key sits this response out; a deferred one that is
			# due resolves twice, as two separate steps.
			var sus: bool = ice.get("suspended", {}).has(s) and not ice.broken[s]
			var st := {"ice": i, "sub": s, "name": d.name, "effects": d.subs[s], "skipped": ice.broken[s] or sus, "hidden": not ice.seen[s], "suspended": sus}
			steps.append(st)
			if not ice.broken[s] and not sus and int(ice.get("deferred", {}).get(s, 0)) == 2:
				st["deferred"] = true
				for _r in int(ice.get("deferred_times", {}).get(s, 2)) - 1:
					var again := st.duplicate()
					again["repeat"] = true
					steps.append(again)
	return steps

func _begin_response() -> void:
	phase = "RESPONSE"
	response_queue = []
	enc["resp_open"] = true   # MEMORY-LANE-001: this response may count toward FOND MEMORIES, once
	enc["resp_void"] = []
	# PURGE-001: too many virus counters, so the corporation spends its turn purging them.
	var total := 0
	for i in enc.ice.size():
		total += virus_total(i)
	if total > 0 and total >= enc.purge_limit:
		_purge(total)
		if not animate:
			response_finish()
		return
	if enc.blackout:
		enc.blackout = false
		enc.skipped = true
		_say("BLACKOUT: the Corporation Response is skipped.")
		if not animate:
			response_finish()
		return
	# RECHARGE-001 (designer 2026-11-29): an ICE on its recharge response fires none of its subroutines. It is
	# still a Corporation Response for everything else (rotation, VOID steps, curves, HARDENING, FOND MEMORIES).
	for ice in enc.ice:
		var per := int(ice_definition(ice).get("recharge", 0))
		ice["recharging"] = per > 0 and (int(ice.corp_turns) + 1) % per == 0
		if ice.recharging:
			_say("%s recharges: none of its subroutines fire this response." % ice_definition(ice).name)
			_event("ICE_RECHARGE", {"ice": ice.id})
	for st in response_preview():
		var ice: Dictionary = enc.ice[st.ice]
		st["ref"] = ice
		if ice.get("setup", false): continue   # TRACE-002: Black ICE sets up this turn (below); none of its keys fire
		if not st.skipped and not ice.get("recharging", false) and not _inert(st.effects):
			response_queue.append(st)
		if ice_definition(ice).type == "VOID" and not enc.resp_void.has(ice):
			enc.resp_void.append(ice)
	# TRACE-002 (designer 2026-11-29): on its first Corporation turn a Black ICE sets up: it reveals its first subroutine,
	# which activates it (it fires from the next Corporation turn). This turn doesn't count as one of its VOID steps.
	for ice in enc.ice:
		if ice.get("setup", false):
			ice.erase("setup")
			ice.seen[0] = true
			ice["reveal"] = maxi(int(ice.get("reveal", 0)), 1)
			_say("%s sets up: its first subroutine is revealed." % ice_definition(ice).name)
			_event("BLACK_ICE_SETUP", {"ice": ice.id})
	if not animate:
		_continue_response()

func _continue_response() -> void:
	while not response_queue.is_empty():
		response_step()
		if phase == "DEAD":
			return
	response_finish()

func response_step() -> Dictionary:
	## PLAY-001: resolve one subroutine. The UI calls this once per flash so values change only as each fires.
	if response_queue.is_empty():
		return {}
	var st: Dictionary = response_queue.pop_front()
	st.ref.seen[st.sub] = true   # VOID: revealed as it fires
	_resolve_subroutine(st, 0)
	return st

func _resolve_subroutine(st: Dictionary, first: int) -> void:
	acting_ice = st.ref
	resolving_subroutine = true
	for index in range(first, st.effects.size()):
		var e: Dictionary = st.effects[index]
		var value := effect_value(st.ref, e)
		if value.get("trace_mode", "") == "SPOOF":
			var gain := _subroutine_trace_gain(int(value.v))
			var cost := gain * 3
			if animate and cred >= cost:
				pending = {"kind": "response_spoof", "step": st, "next": index + 1,
					"effect": value, "gain": gain, "cost": cost, "options": [-1, 0]}
				phase = "CHOICE"
				return
			_resolve_trace_variant(value, gain)
		elif value.get("pulp_mode", "") == "PROGRAM" and animate and not installed.is_empty():
			var options := installed.map(func(program): return int(program.inst.uid))
			options.append(-1)
			pending = {"kind": "response_program", "step": st, "next": index + 1,
				"effect": value, "options": options}
			phase = "CHOICE"
			return
		else:
			if value.get("pulp_mode", "") == "CHARGE":
				var charges := int(st.ref.get("charge_counters", 0))
				st.ref["charge_counters"] = 1 if charges == 0 else 0
				if charges == 0:
					_say("%s gains a Charge Counter." % ice_definition(st.ref).name)
				else:
					_apply_effect(value)
			else:
				_apply_effect(value)
		var key := escalation_key(st.ref, e)
		if key != "": st.ref.escalation[key] = int(st.ref.escalation.get(key, 0)) + 1
		if phase == "DEAD":
			break
	resolving_subroutine = false
	# TRACE-003: the subroutine has resolved (consequences first); now the TRACERs its TRACE earned.
	if not enc.is_empty(): _flush_tracers()

func _choose_response(uid: int) -> void:
	if not pending.options.has(uid):
		return
	var choice := pending
	pending = {}
	phase = "RESPONSE"
	if choice.kind == "response_spoof":
		if uid == 0:
			cred -= int(choice.cost)
			_say("SPOOF: paid %d CRED to cancel the TRACE attempt." % int(choice.cost))
		else:
			_resolve_trace_variant(choice.effect, int(choice.gain))
	elif uid == -1:
		_apply_effect(choice.effect)
	else:
		_discard_program(uid)
	_resolve_subroutine(choice.step, int(choice.next) if phase != "DEAD" else choice.step.effects.size())

func response_finish() -> void:
	if phase == "DEAD":
		return
	for ice in enc.ice:
		ice.erase("amend")   # AMEND lasts one response
		ice.erase("recharging")   # RECHARGE-001: back online for the next response
	_expire_suspensions()
	enc.erase("jammer")   # JAMMER lasts one response
	for ice in enc.get("resp_void", []):
		ice.responses += 1
	# HARDENING: +1 STR after each Corporation Response, up to +3 (a PURGE or BLACKOUT turn isn't a response).
	if not enc.skipped:
		for ice in enc.ice:
			ice.corp_turns += 1   # PULP-002: curves advance one step per Corporation Response
	for ice in ([] if enc.skipped else enc.ice):
		if ice_definition(ice).get("passive", "") == "HARDENING" and ice.get("harden", 0) < 3:
			ice["harden"] = ice.get("harden", 0) + 1
	_sync_strengths()
	# MEMORY-LANE-001: a completed Corporation Response counts once (a PURGE or BLACKOUT turn isn't one), then FOND
	# MEMORIES may fire, after the response and before the next Rustler turn.
	if enc.get("resp_open", false):
		enc.resp_open = false
		if not enc.skipped:
			enc["responses_done"] = int(enc.get("responses_done", 0)) + 1
			_fond_memories()
	enc.ghost = false
	enc.smoke = 0
	enc.vanish = false
	enc.skipped = false
	enc.purged_now = false
	if not CORE_LOOP:   # TURN-001: the hand was already cleaned up and redrawn before the response
		_cleanup()
	if phase == "DEAD":
		return
	_start_turn()

## FOND MEMORIES (MEMORY LANE's signature attack, MINIBOSS-002 / MEMORY-LANE-001): after every 2nd completed
## Corporation Response (the 2nd, 4th, 6th…), 2 MEMORY cards are shuffled into the draw pile through the ordinary
## INSERT, so insertion modifiers (SPAM FILTER) apply. Not a subroutine: it can't be broken or disabled.
func _fond_memories() -> void:
	if not enc.ice.any(func(x): return String(ice_definition(x).get("signature", "")) == "FOND_MEMORIES"): return
	if int(enc.get("responses_done", 0)) % IceDB.FOND_EVERY != 0: return
	enc["fond_batches"] = int(enc.get("fond_batches", 0)) + 1
	_say("FOND MEMORIES: %d MEMORY cards are shuffled into your draw pile." % IceDB.FOND_CARDS)
	_apply_effect({"k": "INSERT", "card": "MEMORY", "to": "draw", "v": IceDB.FOND_CARDS})
	_event("FOND_MEMORIES", {"n": IceDB.FOND_CARDS})

## FOND MEMORIES' cadence for the screen: completed responses, and how many more until the next batch.
func fond_state() -> Dictionary:
	var done := int(enc.get("responses_done", 0)) if not enc.is_empty() else 0
	var every := IceDB.FOND_EVERY
	return {"done": done, "lit": done % every, "every": every, "until": every - done % every, "batches": int(enc.get("fond_batches", 0)) if not enc.is_empty() else 0}

## MEMORY (MEMORY-LANE-001): copies in hand now, CACHED included, and the SHIELD they will take at END TURN.
func memory_in_hand() -> int:
	return hand.filter(func(c): return String(c.id) == "MEMORY").size()

func memory_shield_loss() -> int:
	return mini(shield, IceDB.MEMORY_SHIELD * memory_in_hand())

func _apply_effect(e: Dictionary) -> void:
	match e.k:
		"PULP": take_pulp(e.v)
		"TRACE":
			if e.has("trace_mode"):
				_resolve_trace_variant(e, _subroutine_trace_gain(int(e.v)))
				return
			# RIDER-001: TRACE X ▸ effect. The rider happens only if some of this TRACE lands.
			if CORE_LOOP and int(enc.get("jammer", 0)) > 0:
				enc.jammer -= 1   # JAMMER: this TRACE subroutine adds 0
				_say("JAMMER: TRACE %d adds nothing." % e.v)
				return
			var before := trace_gained_node
			add_trace(e.v, true)
			if CORE_LOOP and trace_gained_node > before:
				_fire_riders(e, trace_gained_node - before)
		"CORTEX": add_cortex(e.v)
		"CRED_LOSS":   # PLAYTEST-ICE-001: lose CRED (floored at 0); "per": "TRACER" multiplies by the TRACERs in your deck
			var lost := mini(cred, int(e.v))
			cred -= lost
			_say("CRED LOSS: −%d CRED." % lost)
		"UNLOAD":   # PLAYTEST-ICE-001: random installed Programs go to the discard pile
			for _i in int(e.v):
				if installed.is_empty(): break
				var p: Dictionary = installed[rng.randi_range(0, installed.size() - 1)]
				_say("UNLOAD: %s is unloaded." % CardDB.def(p.inst.id).name)
				_discard_program(int(p.inst.uid))
		"DEADLOCK":
			pass   # EXPOSED-001 / DEADLOCK-PAIN-001: calls home is retired; a DEADLOCK's pain is its key's other effects
		"BW_DRAIN": enc.bw_drain += e.v
		"GUARD": pass   # HEARTH-001 / GUARD-001: never fires on its own (only a break of its linked key, _guard_check)
		"AMPLIFY": pass   # AMPLIFY-001: continuous (amplify_bonus); not a Corporation Response effect
		# SUB-001 (core loop): new subroutine effects
		"HARDEN":
			if not acting_ice.is_empty():
				acting_ice.str_mod += int(e.v)
				_sync_strengths()
		"SHIELD_BREAK": shield = 0
		"RETALIATE": take_pulp(int(e.get("dmg", 0)))
		"AMEND":   # AMEND-001: this response, the ICE to its right deals +X on each PULP subroutine
			var k: int = enc.ice.find(acting_ice)
			if k >= 0 and k + 1 < enc.ice.size():
				enc.ice[k + 1]["amend"] = int(enc.ice[k + 1].get("amend", 0)) + int(e.v)
		"PURGE_ALL":   # ICE Corp 1 §3 (FIRMWARE UPDATE): every ICE loses every virus counter; INCUBATOR still re-infects.
			var incub := _rack_count("INCUBATOR")
			var removed := 0
			for i in enc.ice.size():
				var had := virus_total(i)
				removed += had
				enc.ice[i].virus = {}
				if had > 0 and incub > 0:
					infect(i, "ROT", 2 * incub)
			_sync_strengths()
			_say("PURGE ALL: %d virus counters removed." % removed)
		"FORGET":
			for _n in int(e.v):
				var opts := hand.filter(func(c): return not c.cached)
				if opts.is_empty(): break
				var card: Dictionary = opts[rng.randi_range(0, opts.size() - 1)]
				draw_pile.push_front(_take_from(hand, card.uid))
		"DISCARD":
			enc.pending_discard += e.v   # FIX-001: resolves after the next draw
		"INSERT":
			for i in e.v:
				var inst := _new_inst(e.card)
				# GHOST-BUILD-002: AD BLOCKER, Bloatware the corporation INSERTs always goes to the discard pile. Every
				# corporation INSERT comes through here (ICE subroutines, REBOOT SPAM, FOND MEMORIES); TRACE overload's
				# TRACER doesn't (_trace_overload).
				if ghostware.has("AD_BLOCKER") and String(CardDB.def(e.card).type) == "BLOATWARE":
					discard.append(inst)
				elif not enc.spam_filter_used and _rack_has("SPAM_FILTER") and not CardDB.persistent(e.card):
					# CARD-REVIEW-002 (designer 2026-12-05): SPAM FILTER BURNs the first inserted Bloatware instead of
					# discarding it. PERSISTENT cards can't be BURNED (TRACE-002), so they pass the filter untouched.
					enc.spam_filter_used = true
					burned.append(inst)
				elif e.to == "draw":
					draw_pile.insert(rng.randi_range(0, draw_pile.size()), inst)
				else:
					discard.append(inst)
			_event("EV-21", {"card": e.card})

func choose(uid: int) -> void:
	if String(pending.get("kind", "")).begins_with("response_"):
		_choose_response(uid)
		return
	_choose(uid)
	_resume_compiled()
	_flush_salvage()

func _choose(uid: int) -> void:
	## Resolve a pending choice: discard, uninstaller, field_kit.
	if pending.is_empty():
		return
	var kind: String = pending.kind
	if kind == "scan":
		if pending.cards.any(func(c): return c.uid == uid):
			if pending.bottom.has(uid): pending.bottom.erase(uid)
			else: pending.bottom.append(uid)
		return
	if not pending.get("options", [uid]).has(uid) and kind != "discard":
		return
	match kind:
		"burn_hand":
			var card := _take_from(hand, uid)
			if card.is_empty(): return
			burned.append(card)
			draw_cards(1)
		"retrieve":
			# HAND-MAX-001: retrieving into a full hand does nothing; the card stays in the discard pile.
			if hand.size() >= MAX_HAND:
				_say("Hand full (%d): the card stays in your discard pile." % MAX_HAND)
			else:
				var card := _take_from(discard, uid)
				if card.is_empty(): return
				hand.append(card)
		"discard":
			var c := _take_from(hand, uid)
			if c.is_empty():
				return
			discard.append(c)
			pending.n -= 1
			if pending.n > 0 and not hand.is_empty():
				return
			var then_draw := int(pending.get("then_draw", 0))
			pending = {}
			phase = "PLAYER"
			if then_draw > 0:
				draw_cards(then_draw)
			return
		"cache":
			var cc := _find(hand, uid)
			if cc.is_empty():
				return
			if pending.has("cache_turns"):
				# Do not shorten an already indefinite CACHE effect.
				if not cc.cached or cc.has("cache_turns"):
					cc.cache_turns = maxi(int(cc.get("cache_turns", 0)), int(pending.cache_turns))
			else:
				cc.erase("cache_turns")
			cc.cached = true
			_say("%s is CACHED." % CardDB.def(cc.id).name)
		"uninstaller":
			var c := _take_from(hand, uid)
			burned.append(c)
			pending = {"kind": "uninstaller_reward", "options": [0, 1], "card_uid": pending.get("card_uid", -1)}
			return   # CARD-REVIEW-002: the DRAW-or-VITAE choice follows the BURN
		"uninstaller_reward":
			# CARD-REVIEW-002: 0 = DRAW, 1 = GAIN VITAE (never above maximum VITAE; allowed at full VITAE).
			if uid == 1: heal(CardDB.param("UNINSTALLER", "vitae"))
			else: draw_cards(CardDB.param("UNINSTALLER", "draw"))
		"field_kit":
			# HAND-MAX-001: a full hand leaves the card on the draw pile.
			if hand.size() >= MAX_HAND:
				_say("Hand full (%d): the card stays on your draw pile." % MAX_HAND)
			else:
				var c := _take_from(draw_pile, uid)
				hand.append(c)
	pending = {}
	phase = "PLAYER"

func _cleanup() -> void:
	## §4.5: discard every card in hand that isn't CACHED.
	var keep := []
	for c in hand:
		if c.cached:
			keep.append(c)
		else:
			discard.append(c)
	hand = keep

# =====================================================================
# Breaking ICE (Core Rules §5.3)
# =====================================================================

func _strength_floor(ice: Dictionary) -> int:
	return maxi(0, int(ice.get("str_floor", ice_definition(ice).get("str_floor", 0))))

func _raw_strength(i: int) -> int:
	var ice: Dictionary = enc.ice[i]
	var value: int = ice_definition(ice).str + ice.str_mod + ice.get("harden", 0) + amplify_bonus(ice)   # AMPLIFY-001
	return value

func ice_str(i: int) -> int:
	var ice: Dictionary = enc.ice[i]
	var floor_value := _strength_floor(ice)
	var rot: int = int(ice.virus.get("ROT", 0))
	return maxi(floor_value, _raw_strength(i) - rot - (amp if rot > 0 else 0))

func _sync_strengths() -> void:
	# Ordinary reductions cannot leave hidden debt. ROT counters are retained separately.
	for i in enc.ice.size():
		var ice: Dictionary = enc.ice[i]
		var floor_value := _strength_floor(ice)
		if _raw_strength(i) < floor_value:
			ice.str_mod += floor_value - _raw_strength(i)
		var current := ice_str(i)
		if int(ice.get("last_str", current)) > 0 and current == 0 and not ice.get("zeroed_blocked", false) and floor_value == 0:
			if not ice.zeroed and _rack_has("FEEDBACK_LOOP"):   # SYNERGY-PLAYTEST-002: whenever you ZERO an ICE
				bw += _rack_count("FEEDBACK_LOOP") * CardDB.param("FEEDBACK_LOOP", "bw_gain")
			ice.zeroed = true
		ice.last_str = current
		if CORE_LOOP:
			_update_form(i)

func would_zero(i: int, reduction: int) -> bool:
	var ice: Dictionary = enc.ice[i]
	return not ice.get("zeroed", false) and not ice.get("zeroed_blocked", false) and _strength_floor(ice) == 0 and ice_str(i) > 0 and reduction >= ice_str(i)

func reduce_ice_str(i: int, amount: int) -> bool:
	_sync_strengths()
	var triggers := would_zero(i, amount)
	enc.ice[i].str_mod -= mini(maxi(0, amount), maxi(0, ice_str(i) - _strength_floor(enc.ice[i])))
	_sync_strengths()
	return triggers

func passive(i: int) -> String:
	return ice_definition(enc.ice[i]).get("passive", "")

func pick_str(p: Dictionary) -> int:
	return pick_base_str(String(p.inst.id)) + p.boost

## An Icepick's STR before boosts: printed STR, +2 with BURNOUT CHIP (GHOST-BUILD-001).
func pick_base_str(id: String) -> int:
	return int(CardDB.def(id).pick.str) + (2 if ghostware.has("BURNOUT_CHIP") else 0)

func break_info(i: int, s: int, pick_uid: int = -1) -> Dictionary:
	## Cheapest way to break subroutine s on ICE i from the current state, boosts included (screen rule §5.3).
	var ice: Dictionary = enc.ice[i]
	var d := ice_definition(ice)
	if ice.broken[s]:
		return {"ok": false, "reason": "BROKEN"}
	if not is_active(i, s) or not ice.seen[s]:
		return {"ok": false, "reason": "HIDDEN"}
	if d.get("ability", "") == "BOOTING" and _has_deadlock(d.subs[s]) and enc.turn < 3:
		return {"ok": false, "reason": "LOCKED until turn 3"}
	# SEQUENCED: subroutines are broken left to right.
	if d.get("passive", "") == "SEQUENCED":
		for k in s:
			if not ice.broken[k]:
				return {"ok": false, "reason": "BREAK S%d FIRST" % (k + 1)}
	var toll: int = 1 if d.get("passive", "") == "TOLL" and not _has_deadlock(d.subs[s]) else 0
	var adapter := _installed_has("ADAPTER")
	var best := {}
	for p in installed:
		if pick_uid >= 0 and p.inst.uid != pick_uid: continue
		var cd := CardDB.def(p.inst.id)
		if not cd.has("pick"):
			continue
		var pk: Dictionary = cd.pick
		var extra := 0
		# SHATTER: SLEDGE breaks the chosen ICE whatever its type, this turn only.
		var shattered: bool = p.inst.id == "SLEDGE" and enc.get("shatter_ice") != null and is_same(enc.get("shatter_ice"), ice)
		var borrowed: bool = p.inst.id == "HUSH" and enc.get("borrowed_ice", []).any(func(target): return is_same(target, ice))
		if pk.itype != "ANY" and pk.itype != d.type and not shattered and not borrowed:
			if not adapter:
				continue
			extra = CardDB.param("ADAPTER", "break_extra")
		var need: int = max(0, ice_str(i) - pick_str(p))
		var boosts := int(ceil(float(need) / float(pk.boost_amt)))
		var boost_bw: int = boosts * pk.boost_cost
		if boosts > 0 and _rack_has("TOOLBELT") and not enc.toolbelt_used:
			boost_bw -= pk.boost_cost
		var margin: int = pick_str(p) + boosts * pk.boost_amt - ice_str(i)
		var brk: int = 0 if pk.has("overkill") and margin >= pk.overkill else pk.break_cost
		var free := false
		if pk.get("free_first", false) and not p.free_used:
			brk = 0
			free = true
		elif pk.get("double", false) and ice.rainbow == p.inst.uid:
			brk = 0
		var cost: int = boost_bw + brk + extra + toll
		if _rack_has("MINIMALIST") and footprint_band() == "GHOST" and enc.breaks_turn == 0: cost = 0
		var better: bool = best.is_empty() or cost < best.cost or (cost == best.cost and pk.get("double", false))
		if better:
			best = {"ok": true, "cost": cost, "uid": p.inst.uid, "boosts": boosts, "free": free, "reason": "", "margin": margin}
	if best.is_empty():
		return {"ok": false, "reason": "NO %s ICEPICK" % d.type}
	if best.cost > bw:
		best.ok = false
		best.reason = "%d BW" % best.cost
		best["short"] = true
	return best

func can_boost(uid: int) -> Dictionary:
	## Boost an installed Icepick by hand. BOOST-002: the boost lasts until it is uninstalled or the Node ends.
	var p := _installed_entry(uid)
	if p.is_empty() or not CardDB.def(p.inst.id).has("pick"):
		return {"ok": false, "cost": 0, "amt": 0}
	var pk: Dictionary = CardDB.def(p.inst.id).pick
	var cost: int = pk.boost_cost
	if _rack_has("TOOLBELT") and not enc.get("toolbelt_used", true):
		cost = 0
	return {"ok": phase == "PLAYER" and bw >= cost, "cost": cost, "amt": pk.boost_amt}

func boost_pick(uid: int) -> bool:
	var chk := can_boost(uid)
	if not chk.ok:
		return false
	var p := _installed_entry(uid)
	bw -= chk.cost
	p.boost += chk.amt
	if _rack_has("TOOLBELT"):
		enc.toolbelt_used = true
	return true

func break_sub(i: int, s: int, pick_uid: int = -1) -> bool:
	if phase != "PLAYER":
		return false
	var info := break_info(i, s, pick_uid)
	if not info.ok:
		return false
	var p := _installed_entry(info.uid)
	var pk: Dictionary = CardDB.def(p.inst.id).pick
	var ice: Dictionary = enc.ice[i]
	bw -= info.cost
	if info.boosts > 0:
		p.boost += info.boosts * pk.boost_amt
		if _rack_has("TOOLBELT"):
			enc.toolbelt_used = true
	if info.free:
		p.free_used = true
	if pk.get("double", false):
		ice.rainbow = -1 if ice.rainbow == p.inst.uid else p.inst.uid
	if pk.get("shield_per_break", 0) > 0:
		shield += pk.shield_per_break
	# Mark the break first (riders and TRACE from the break follow it).
	_do_break(i, s)
	if phase == "DEAD": return true   # HEARTH-001: a fatal GUARD hit ends the run here
	# CARD-REVIEW-001 (designer 2026-11-28): card-specific break riders.
	match String(p.inst.id):
		"VOID_ICEPICK": _reveal_next(ice)          # reveal the next concealed subroutine on that ICE
		"TASER": ice["no_parting_shot"] = true     # inert since DEADLOCK-PAIN-001 (no PARTING SHOT); designer 2026-12-03: leave TASER as is
	if pk.get("rot_per_break", 0) > 0:
		var v: Dictionary = ice.virus
		infect(enc.ice.find(ice), "ROT", pk.rot_per_break)
	if pk.get("trace_per_break", 0) > 0:
		add_trace(pk.trace_per_break, false)
	_flush_salvage()
	return true

func _do_break(i: int, s: int) -> bool:
	## What happens whenever a subroutine breaks, by Icepick or by card.
	var ice: Dictionary = enc.ice[i]
	ice.break_progress[s] += 1
	ice.broken[s] = ice.break_progress[s] >= deadlock_steps(ice_definition(ice).subs[s])
	if ice.broken[s]:
		broken_ice[ice.id] = int(broken_ice.get(ice.id, 0)) + 1
		# SUSPEND-001 (Core Rules §5.3a): breaking ends a suspension and cancels a deferred double resolution.
		ice.get("suspended", {}).erase(s)
		ice.get("deferred", {}).erase(s)
		if not enc.has("broke_turn"): enc["broke_turn"] = []
		if not enc.broke_turn.any(func(x): return is_same(x, ice)): enc.broke_turn.append(ice)
		if corporation == "LUCIDA": _say_flavour("break_notice")
	if ice.broken[s] and ice_definition(ice).type == "TUMBLER":
		var showing := active_subs(i)
		if not showing.is_empty(): ice.rot = showing[0]
		_mark_seen() # Tumbled-in subs are active and face up before any next choice/preview.
	_sync_strengths()
	enc.breaks_turn += 1
	var d := ice_definition(ice)
	# AMPLIFY-001: breaking AMPLIFY removes its bonus at once (amplify_bonus reads the broken flag); report the drop.
	if ice.broken[s] and ice.get("amplify", {}).has(s):
		var amp_target: Dictionary = ice.amplify[s]
		var amp_v := 0
		for e in d.subs[s]:
			if e.k == "AMPLIFY": amp_v += int(e.v)
		_say("AMPLIFY broken: %s loses %d STR." % [ice_definition(amp_target).name, amp_v])
		_event("AMPLIFY_OFF", {"ice": ice.id, "sub": s, "target": amp_target.id, "v": amp_v, "str": ice_str(enc.ice.find(amp_target))})
	if _has_deadlock(d.subs[s]) and ice.broken[s]:
		if not enc.has("salvage_used"): enc["salvage_used"] = {}
		for card in rack:
			if card.id == "SALVAGE" and not enc.salvage_used.has(card.uid):
				enc.salvage_used[card.uid] = true
				enc.salvage_due = int(enc.get("salvage_due", 0)) + 1
	if _has_deadlock(d.subs[s]):
		_event("EV-06")
	elif not enc.breached:
		core_stats.threat_breaks += 1
	if enc.breaks_turn == 3:
		_event("EV-12")
	# HEARTH-001: GUARD resolves when the protected key's break resolves, before any BREACH. A fatal hit ends the run.
	if ice.broken[s]:
		_guard_check(ice, s)
		if phase == "DEAD":
			return true
	if not enc.breached and _all_deadlocks_broken():
		enc.breached = true
		for x in enc.ice: x.erase("deferred")   # SUSPEND-001 §5.3a 9: a BREACH cancels deferred double resolutions
		core_stats.breaches += 1
		_event("EV-07")
		# HEARTH-001: the Central Node's Signal barcode is granted on a survived completion (_finish_node), not here.
		# HEARTH-001: surviving THE HEARTH's BREACH sets VITAE to the current maximum, once. SHIELD and TRACE stay.
		if enc.ice.any(func(x): return bool(ice_definition(x).get("breach_heal", false))) and not enc.get("breach_healed", false):
			enc["breach_healed"] = true
			var healed := max_vitae - vitae
			vitae = max_vitae
			_say("THE HEARTH falls silent: VITAE restored to %d." % max_vitae)
			_event("BREACH_HEAL", {"amount": healed, "vitae": vitae})
		if ghostware.has("DASHCAM_FEED"):   # GHOST-BUILD-002: heal 3 VITAE whenever you BREACH a layer
			heal(3)
			_say("DASHCAM FEED: +3 VITAE.")
		# CAPS-004 (designer 2026-11-30): no CAP roll at BREACH any more; the 20% chance is once per ICE Node (_finish_node).
		_say("BREACH. Press END TURN: your Extractors pay, then the encounter ends. Nothing fires.")   # DEADLOCK-PAIN-001
	if d.get("passive", "") == "TRIPWIRE":
		add_trace(1, false)
	return true

func _award_punch_card() -> void:
	if not SignalCards.DATA.has(corporation) or punch_cards.has(corporation): return
	punch_cards.append(corporation)
	_event("PUNCH_CARD", {"corp": corporation})

# Presentation fields for a resumed run; the slice currently has no resume screen.
func save_presentation() -> Dictionary:
	var grafts := {}
	for card in run_deck:
		if card.has("graft"): grafts[str(card.uid)] = card.graft
	return {"punch_cards": punch_cards.duplicate(), "grafts": grafts}

func restore_presentation(data: Dictionary) -> void:
	punch_cards = SignalCards.restore(data.get("punch_cards", []))
	var grafts: Dictionary = data.get("grafts", {})
	for card in run_deck:
		var graft: String = grafts.get(str(card.uid), "")
		card.erase("graft")
		if graft in GRAFT_PARTS: card.graft = graft

func _all_deadlocks_broken() -> bool:
	for ice in enc.ice:
		var d := ice_definition(ice)
		for s in d.subs.size():
			if _has_deadlock(d.subs[s]) and not ice.broken[s]:
				return false
	return true

func deadlock_count() -> Vector2i:
	var total := 0
	var done := 0
	for ice in enc.ice:
		var d := ice_definition(ice)
		for s in d.subs.size():
			if _has_deadlock(d.subs[s]):
				total += deadlock_steps(d.subs[s])
				done += deadlock_steps(d.subs[s]) if ice.broken[s] else int(ice.break_progress[s])
	return Vector2i(done, total)

## HEARTH-001: a key that never fires on its own (GUARD; AMPLIFY-001: AMPLIFY is continuous): left out of responses.
static func _inert(effects: Array) -> bool:
	return not effects.is_empty() and effects.all(func(e): return e.k in ["GUARD", "AMPLIFY"])

static func _has_deadlock(effects: Array) -> bool:
	for e in effects:
		if e.k == "DEADLOCK":
			return true
	return false

# =====================================================================
# BREACH, going deeper, leaving, rewards (Core Rules §8.2, §9)
# =====================================================================

func _after_breach() -> void:
	# PROTOCOL-DURATION-001/a/b, UI-PROTOCOL-001 (Core Rules §3.1): BREACH and END TURN (DEADLOCK-PAIN-001: nothing fires) have
	# resolved and the Rustler survived. Deployed Protocols expire to the discard pile exactly once, before
	# progression (go deeper, forced LOCKDOWN, leave early) or completion rewards.
	_expire_protocols()
	layers_cleared = layer + 1
	if layer + 1 < node.layers.size():
		phase = "DEEPER"
		_event("EV-08")
	else:
		_finish_node(true)

func go_deeper() -> void:
	if phase != "DEEPER":
		return
	layer += 1
	# Between layers: Programs stay (RAM too); Protocols have already expired (_after_breach); everything
	# else in hand is discarded.
	if CORE_LOOP:   # CACHE-001: ∞ CACHE lasts the encounter, so CACHED cards go too
		for c in hand:
			c.cached = false
			c.erase("cache_turns")
	_cleanup()
	# BURNED-002 (designer 2026-12-01, supersedes BURNED-001/001a): BURNED cards stay out for the rest of the Node, so a
	# new layer doesn't bring them back; the Node's end returns everything to the deck (_end_ice_node, Core Rules §3.2).
	_start_encounter()

func leave_node() -> void:
	if phase != "DEEPER":
		return
	_finish_node(false)

func _finish_node(full: bool) -> void:
	if node.get("central", false) and node.get("rewarded", false): return   # HEARTH-001: completion runs once
	if trace_gained_node == 0:
		cred += CLEAN_NODE_BONUS
		_say("Clean Node: +%d CRED." % CLEAN_NODE_BONUS)
	# CORE-011: leaving before the final layer forfeits the card reward.
	# Do not roll offers, emit the reward event, or stop at a reward screen.
	reward_options = []
	reward_note = ""
	if not full:
		_say("Left the Node early: no card reward.")
		_end_ice_node()
		_complete_map_step()
		return
	reward_note = ""
	reward_cap = ""
	reward_ghostware = ""
	if node.has("puzzle"):
		# ICE-PUZZLE-001b (designer 2026-12-01, supersedes ICE-PUZZLE-001a's "no card or CAP reward"): a cleared
		# puzzle Node ends like any ICE Node (card reward, the 20% CAP chance), so the Node visibly ends. PUZZLE_DONE
		# still records the completion.
		_event("PUZZLE_DONE", {"puzzle": node.puzzle, "vitae": vitae, "shield": shield, "trace": trace, "cred": cred})
	if node.get("miniboss", false):
		_miniboss_rewards()   # MEMORY-LANE-001: the mini-boss package (its CAP is this Node's completion CAP)
	else:
		reward_options = [] if ghostware.has("ONE_TRICK") and footprint() >= footprint_cap() - 4 else _roll_rewards(layers_cleared)
		# CAPS-004 (Core Rules §9.3; designer 2026-11-30, amends CAPS-002/003): an ordinary ICE Node's full clear has a 20%
		# chance of a random CAP (rarity weighted); THE HEARTH's full clear still always gives one. PATCHWORK waits.
		if node.get("central", false) or rng.randf() < NODE_CAP_CHANCE:
			grant_random_cap()
	if node.get("central", false):
		_central_rewards()   # HEARTH-001: victory CRED, Signal barcode, payload; then the card reward
		return
	phase = "REWARD"
	_event("EV-27")

## MEMORY-LANE-001 / MINIBOSS-001: a surviving full clear of a mini-boss gives choose 1 of 3 RARE cards, plus 1 Ghostware,
## 1 CAP and CRED, once. The Ghostware is a random one for sale that you don't own (P5-008 pool); the CAP a random
## common CAP (the only CAPS built), skipped if the rack is full (CAPS-TEST-001a). MINIBOSS_CRED: no amount is
## defined in the design yet (reported gap), so it is 0 until the designer sets it.
const MINIBOSS_CRED := 0

func _miniboss_rewards() -> void:
	if node.get("rewarded", false): return
	node["rewarded"] = true
	reward_options = [] if ghostware.has("ONE_TRICK") and footprint() >= footprint_cap() - 4 else _roll_rewards(layers_cleared, "RARE")
	var got := []
	var gw: Array = CardDB.ghostware_for_sale().filter(func(id): return not ghostware.has(id))
	if not gw.is_empty():
		var g: String = gw[rng.randi_range(0, gw.size() - 1)]
		add_ghostware(g)
		reward_ghostware = g
		got.append("Ghostware %s" % CardDB.GHOSTWARE[g].name)
	var cap := grant_random_cap()   # CAPS-002: random, rarity weighted
	got.append("CAP %s" % CardDB.CAPS[cap].name if cap != "" else "no CAP")
	if MINIBOSS_CRED > 0:
		cred += MINIBOSS_CRED
		got.append("%d CRED" % MINIBOSS_CRED)
	reward_note = "SENTRY: choose a rare card. Also: %s." % ", ".join(got)   # MAP-UI-002: the player reads SENTRY

## HEARTH-001 (Core Rules §10.2): a survived Central Node clear (BREACH, then END TURN; DEADLOCK-PAIN-001) gives, once: the victory
## CRED (IceDB.BOSS_VICTORY_CRED, on top of everything extracted), the corporation's Signal barcode, and the payload,
## choose 1 of 3 Ghostware (one of the corporation's own, two general; active at once). The card reward follows.
## A fatal GUARD hit never reaches here (phase DEAD).
func _central_rewards() -> void:
	if node.get("rewarded", false): return
	node["rewarded"] = true
	var bonus := int(IceDB.BOSS_VICTORY_CRED.get(corporation, 0))
	if bonus > 0:
		cred += bonus
		_say("CENTRAL INTELLIGENCE down: +%d CRED." % bonus)
		_event("VICTORY_CRED", {"cred": bonus})
	_award_punch_card()
	payload_options = _payload_offer()
	reward_note = "Victory: +%d CRED and the %s Signal barcode." % [bonus, corporation]
	if payload_options.is_empty():
		phase = "REWARD"
		_event("EV-27")
		return
	phase = "PAYLOAD"
	_event("PAYLOAD")

## The payload offer: one of the corporation's own Ghostware and two general ones, none already owned. General ones come
## from the Uplink's pool (approved and built). The corporation's own aren't built yet (HANDOFF: integration gap), so
## that slot offers its record; with none left it takes a third general one.
func _payload_offer() -> Array:
	var own: Array = CardDB.GHOSTWARE.keys().filter(func(id): return String(CardDB.GHOSTWARE[id].get("set", "")) == corporation and not ghostware.has(id))
	var general: Array = CardDB.ghostware_for_sale().filter(func(id): return not ghostware.has(id))
	own.sort(); general.sort()
	var out := []
	if not own.is_empty(): out.append(own[rng.randi_range(0, own.size() - 1)])
	while out.size() < 3 and not general.is_empty():
		out.append(general.pop_at(rng.randi_range(0, general.size() - 1)))
	return out

## HEARTH-001: take one payload Ghostware (active immediately), then the card reward.
func choose_payload(id: String) -> void:
	if phase != "PAYLOAD" or not payload_options.has(id): return
	add_ghostware(id)
	reward_ghostware = id
	_say("Payload decrypted: %s." % CardDB.GHOSTWARE[id].name)
	payload_options = []
	phase = "REWARD"
	_event("EV-27")

func _roll_rewards(cleared: int, force_rarity := "") -> Array:
	## 2 shared + 1 Rustler-specific (RUSTLER-007); each slot rolls rarity by depth (Core Rules §9.1), or takes force_rarity.
	var odds := {1: [60, 30, 10], 2: [45, 40, 15], 3: [30, 45, 25]}
	var o: Array = reward_odds(cleared)
	var out := []
	# GHOST-BUILD-002: LUCKY STRIKE, card rewards offer 4 cards; the extra one is from the SHARED pool.
	var pools: Array = ["SHARED", "SHARED", rustler] + (["SHARED"] if ghostware.has("LUCKY_STRIKE") else [])
	for pool in pools:
		var roll := rng.randi_range(1, 100)
		var rar := "COMMON"
		if force_rarity != "":
			rar = force_rarity
		elif roll > o[0] + o[1]:
			rar = "RARE"
		elif roll > o[0]:
			rar = "UNCOMMON"
		var cands := CardDB.reward_pool(pool, rar)
		for picked in out:
			cands.erase(picked)
		if cands.is_empty():
			cands = CardDB.reward_pool(pool, "COMMON")
			for picked in out:
				cands.erase(picked)
		# CORE-LOOP-REWARD-GAP (designer 2026-11-26 22:12: "Rewards bug, yes"): a Rustler pool with no
		# cards in this build (CORE_LOOP) falls back to the SHARED pool, same rarity, then COMMON.
		if cands.is_empty() and pool != "SHARED":
			for r in [rar, "COMMON"]:
				cands = CardDB.reward_pool("SHARED", r)
				for picked in out:
					cands.erase(picked)
				if not cands.is_empty(): break
		if cands.is_empty():
			continue
		out.append(cands[rng.randi_range(0, cands.size() - 1)])
	return out

func choose_reward(id: String) -> void:
	if phase != "REWARD":
		return
	if id != "" and reward_options.has(id) and not (ghostware.has("ONE_TRICK") and footprint() >= footprint_cap() - 4):
		run_deck.append(_new_inst(id))
		_say("%s added to your deck." % CardDB.def(id).name)
	reward_options = []
	_end_ice_node()
	_complete_map_step()

func _end_ice_node() -> void:
	amp = 0
	compiled_queue.clear()
	compiled_owner = {}
	## Node end: everything returns to the deck; Bloatware is removed (Core Rules §3.1).
	hand = []
	draw_pile = []
	discard = []
	burned = []
	installed = []
	rack = []
	enc = {}
	ram_bonus_node = 0   # CAPS-002: MEMORY SPIKE lasts the Node

# =====================================================================
# Damage, healing, TRACE (Core Rules §6, §7)
# =====================================================================

func worm_ok(i: int) -> bool:
	## VIRUS-001: on your turn, spend 2 WORM on an ICE to break one of its subroutines.
	if phase != "PLAYER" or i < 0 or i >= enc.ice.size():
		return false
	if int(enc.ice[i].virus.get("WORM", 0)) < 2:
		return false
	for s in ice_definition(enc.ice[i]).subs.size():
		if sub_breakable(i, s):
			return true
	return false

func use_worm(i: int) -> bool:
	if not worm_ok(i):
		return false
	enc.ice[i].virus.WORM = int(enc.ice[i].virus.WORM) - 2
	if enc.ice[i].virus.WORM <= 0:
		enc.ice[i].virus.erase("WORM")
	pending = {"kind": "card_break", "n": 1, "ice": i, "breaker": {"n": 1, "same_ice": true}, "card": "WORM"}
	phase = "CHOICE"
	_say("WORM: choose a subroutine on %s to break." % ice_definition(enc.ice[i]).name)
	return true

func choose_ice(i: int) -> void:
	## PATIENT ZERO's choice.
	if phase != "CHOICE" or pending.get("kind", "") != "patient_zero" or i < 0 or i >= enc.ice.size():
		return
	infect(i, "ROT", 1)
	pending = {}
	phase = "PLAYER"

func abandon() -> void:
	## RUN-001: the player ends the run; the Rustler fails.
	phase = "DEAD"
	pending = {}
	response_queue = []
	_say("Run ended. The Rustler failed.")
	_event("EV-35")

## GHOST-BUILD-001: BURNOUT CHIP adds 2 to each PULP source after every other calculation (LETHAL, AMEND,
## RETALIATE included, and not doubled); SHIELD can block it.
func pulp_taken(n: int) -> int:
	return n + 2 if n > 0 and ghostware.has("BURNOUT_CHIP") else n

func take_pulp(n: int) -> void:
	n = pulp_taken(n)
	var absorbed: int = min(shield, n)
	pulp_stats.incoming += n
	pulp_stats.absorbed += absorbed
	pulp_stats.hits += 1
	if not enc.is_empty() and enc.ice.any(func(x): return x.id == "HOUSE_CALL"):
		pulp_stats.black += n
	shield -= absorbed
	vitae -= n - absorbed
	if vitae <= 0:
		vitae = 0
		phase = "DEAD"
		pending = {}
		_event("EV-35")
		return
	_check_low_vitae()

## CORTEX-001 (designer 2026-11-28; Core Rules §6): each unprevented point of CORTEX discards one random
## card from the hand at once (the hand drawn before the Corporation Response, TURN-001) and adds one
## CORTEX counter (−1 DRAW each, minimum DRAW 1). A prevented point does neither. An empty hand only
## stops the discards: no overflow damage. CACHED cards are in the hand, so they can be discarded.
func add_cortex(n: int) -> void:
	if n <= 0: return
	if not enc.is_empty() and enc.get("stabilized", false):   # CAPS-002: STABILIZER prevents all CORTEX this encounter
		_say("STABILIZER: CORTEX %d prevented." % n)
		return
	if not enc.is_empty():
		if _rack_has("FAILSAFE") and not enc.failsafe_used:
			enc.failsafe_used = true
			_say("FAILSAFE: CORTEX %d prevented." % n)
			return
		if _installed_has("CORTEX_BUFFER") and not enc.cortex_buffer_used:
			enc.cortex_buffer_used = true
			var stop := mini(n, CardDB.param("CORTEX_BUFFER", "prevent"))
			n -= stop
			_say("CORTEX BUFFER: %d CORTEX prevented." % stop)
	if n <= 0: return
	var lost := []
	for _k in n:
		if not hand.is_empty():
			var card: Dictionary = hand[rng.randi_range(0, hand.size() - 1)]
			_take_from(hand, card.uid)
			card.cached = false
			card.erase("cache_turns")
			discard.append(card)
			lost.append(String(CardDB.def(card.id).name))
		cortex += 1
	_say("CORTEX %d: %s" % [n, ("discarded at random: " + ", ".join(lost)) if not lost.is_empty() else "no cards in hand to discard"])
	_event("EV-17", {"cortex": n, "discarded": lost.size()})

## CAPS-TEST-001: CAPS (UPL-001). Returns the CAP id added, or "" when the slots are full.
## CAPS-002: a random CAP id, rarity weighted (CAP_WEIGHTS) over the rarities that have CAPS; "" if there are none.
## `exclude` keeps ids out (the Uplink shelf doesn't stock the same CAP twice). `r` is the RNG to roll with.
func random_cap_id(exclude: Array = [], r: RandomNumberGenerator = null) -> String:
	var roll := r if r != null else rng
	var pools := {}
	var total := 0
	for rar in CAP_WEIGHTS:
		var p: Array = CardDB.caps_of(rar).filter(func(id): return not exclude.has(id))
		if p.is_empty(): continue
		pools[rar] = p
		total += int(CAP_WEIGHTS[rar])
	if total == 0: return ""
	var x := roll.randi_range(1, total)
	for rar in pools:
		x -= int(CAP_WEIGHTS[rar])
		if x <= 0:
			var p: Array = pools[rar]
			return String(p[roll.randi_range(0, p.size() - 1)])
	return ""

## CAPS-002: give a random CAP (rarity weighted). With the rack full (UPL-001) it waits as cap_offer: the Rustler picks a CAP
## to replace, or declines (take_cap_offer). Returns the CAP id ("" when none exist).
func grant_random_cap() -> String:
	var id := random_cap_id()
	if id == "": return ""
	reward_cap = id
	if caps.size() >= CAP_SLOTS:
		if cap_offer != "":
			cap_offer_queue.append(id)   # CAPS-003: one window at a time
		else:
			cap_offer = id
		_say("CAP rack full: choose a CAP to replace with %s, or leave it." % CardDB.CAPS[id].name)
		return id
	caps.append({"uid": next_uid, "id": id})
	next_uid += 1
	_say("CAP added: %s." % CardDB.CAPS[id].name)
	return id

## CAPS-002: resolve a waiting CAP offer: replace the CAP with uid `replace_uid` (it is lost), or -1 to decline.
func take_cap_offer(replace_uid: int) -> bool:
	if cap_offer == "": return false
	if replace_uid >= 0:
		var k := -1
		for j in caps.size():
			if int(caps[j].uid) == replace_uid: k = j
		if k < 0: return false
		var old: String = caps[k].id
		caps[k] = {"uid": next_uid, "id": cap_offer}
		next_uid += 1
		_say("%s replaces %s." % [CardDB.CAPS[cap_offer].name, CardDB.CAPS[old].name])
	else:
		_say("%s left behind: your CAP rack is unchanged." % CardDB.CAPS[cap_offer].name)
		reward_cap = ""
	cap_offer = ""
	if not cap_offer_queue.is_empty():   # CAPS-003: the next waiting offer
		var nxt: String = cap_offer_queue.pop_front()
		if caps.size() < CAP_SLOTS:
			caps.append({"uid": next_uid, "id": nxt}); next_uid += 1
			_say("CAP added: %s." % CardDB.CAPS[nxt].name)
		else:
			cap_offer = nxt
	return true

func cap_needs_target(uid: int) -> bool:
	for c in caps:
		if int(c.uid) == uid: return bool(CardDB.CAPS[c.id].get("target", false))
	return false

## Flip. Inject. Discard. 0 BW, any time in the Rustler's turn, never in the Corporation Response.
func use_cap(uid: int, target: int = -1) -> bool:
	if phase != "PLAYER" or enc.is_empty(): return false
	var idx := -1
	for k in caps.size():
		if int(caps[k].uid) == uid: idx = k
	if idx < 0: return false
	var id: String = caps[idx].id
	var d: Dictionary = CardDB.CAPS[id]
	if d.get("target", false) and (target < 0 or target >= enc.ice.size()):
		_say("Choose an ICE for %s." % d.name)
		return false
	var why := cap_blocked(id)
	if why != "":
		_say("%s: %s" % [d.name, why])
		return false
	if id == "ZERO_DAY" and _breaker_targets({"same_ice": true}, target).is_empty():
		_say("ZERO-DAY: that ICE has no subroutine you can break.")
		return false
	caps.remove_at(idx)
	_say("CAP %s injected: %s" % [d.name, d.text])
	match id:
		"BW_SPIKE": bw += 2
		"BULWARK": shield += 8
		"FLUSH": trace = maxi(0, trace - 8)
		"NANOSUTURE": heal(8)
		"CRACKER": reduce_ice_str(target, 4)
		# CAPS-002 (UPL-002 values; designer 2026-11-29)
		"REFRESH":
			for c in hand.duplicate(): discard.append(_take_from(hand, c.uid))
			draw_cards(5)
		"MEMORY_SPIKE": ram_bonus_node += 2
		"STABILIZER": enc["stabilized"] = true
		"ZERO_DAY":
			# Break 1 subroutine on that ICE, ignoring type and STR: the Rustler picks the key (one-key choice skipped).
			var options := _breaker_targets({"same_ice": true}, target)
			if options.size() == 1: _do_break(options[0].x, options[0].y)
			else:
				pending = {"kind": "card_break", "n": 1, "ice": target, "breaker": {"same_ice": true}, "card": "ZERO-DAY"}
				phase = "CHOICE"
		"SYSTEM_RESTORE":
			for pile in [hand, draw_pile, discard]:
				for c in pile.filter(func(x): return String(CardDB.def(x.id).type) == "BLOATWARE"): pile.erase(c)
		"NEW_IDENTITY":
			trace = 0
			tracers_due = 0
			_remove_tracers()   # TRACE-003: NEW IDENTITY removes every TRACER-family card, from the run deck too
		"JACK_OUT":
			# UPL-003 / TRACE-002: leave now, move forward; banked CRED kept; no card or completion reward; −5 TRACE.
			trace = maxi(0, trace - 5)
			_expire_protocols()
			_cleanup()
			_finish_node(false)
	return true

## CAPS-002: why a CAP can't be used right now ("" when it can). JACK OUT (UPL-003, as amended by TRACE-002 and
## JACKOUT-LAST-001): not at the Central Node, not on a Node's last layer, not after a BREACH, not while a Black ICE
## has an unbroken subroutine.
func cap_blocked(id: String) -> String:
	if id != "JACK_OUT": return ""
	if node.get("central", false): return "there's no leaving the Central Node."
	# JACKOUT-LAST-001 (designer, Playtest 25: "I was able to jackout on the last layer of an encounter... that is not
	# supposed to be allowed"); like BYPASS-001, a Node's last layer (a one-layer Node's only one) can't be skipped.
	if not node.is_empty() and layer >= node.get("layers", []).size() - 1: return "not on a Node's last layer."
	if enc.get("breached", false): return "you've BREACHED: leave normally."
	for ice in enc.ice:
		if bool(ice_definition(ice).get("black", false)) and ice.broken.has(false): return "a Black ICE still holds you."
	return ""

func heal(n: int) -> void:
	vitae = min(max_vitae, vitae + n)

func _check_low_vitae() -> void:
	if vitae > 0 and vitae <= max_vitae / 4 and not low_vitae_warned:
		low_vitae_warned = true
		_event("EV-18")

func _subroutine_trace_gain(n: int) -> int:
	if CORE_LOOP and int(enc.get("jammer", 0)) > 0:
		enc.jammer -= 1
		_say("JAMMER: TRACE %d adds nothing." % n)
		return 0
	return _reduce_trace(n, true)

func _resolve_trace_variant(e: Dictionary, gain: int) -> void:
	_gain_trace(gain)
	# TRACE-TERM-001a: zero penetration means no TRACE-dependent consequence; THRESHOLD also needs the meter above 20;
	# MAX (PLAYTEST-ICE-001) needs the meter at 40 after the gain.
	if gain <= 0 or (e.trace_mode == "THRESHOLD" and trace <= 20) or (e.trace_mode == "MAX" and trace < MAX_TRACE):
		return
	_fire_riders(e, gain)

## RIDER-001 / TRACE-TERM-001a: a TRACE's riders, given its penetration. PLAYTEST-ICE-001: a rider with "per_penetration"
## k is worth k × penetration (proportional consequence, uncapped).
func _fire_riders(e: Dictionary, penetration: int) -> void:
	for rider in e.get("then", []):
		var r: Dictionary = effect_value(acting_ice, rider)
		if rider.has("per_penetration"):
			r = r.duplicate()
			r.v = int(rider.per_penetration) * penetration
		_apply_effect(r)
		if phase == "DEAD":
			break

## earns_tracer false (PLAYTEST-ICE-001a, ACTIVITY REPORT): the TRACE counts and can reach 40, but earns no TRACER.
func add_trace(n: int, during_response: bool, earns_tracer: bool = true) -> void:
	_gain_trace(_reduce_trace(n, during_response), earns_tracer)

func _reduce_trace(n: int, during_response: bool) -> int:
	if during_response and enc.get("vanish", false):
		_say("VANISH: TRACE %d adds nothing." % n)
		return 0
	# LOW PROFILE (ECHO ORIGIN): every TRACE gain is 1 less.
	if rustler == "ECHO" and n > 0:
		n -= 1
	if during_response and enc.get("smoke", 0) > 0 and n > 0:
		var cut: int = mini(n, enc.smoke)
		enc.smoke = 0
		n -= cut
		_say("SMOKESCREEN: TRACE reduced by %d." % cut)
	if during_response and n > 0:
		if enc.get("ghost", false):
			enc.ghost = false
			_say("GHOST SIGNAL: TRACE %d reduced to 0." % n)
			return 0
		if _rack_has("PROXY_CHAIN"):
			n = max(0, n - _rack_count("PROXY_CHAIN") * CardDB.param("PROXY_CHAIN", "trace_less"))
	return n

func _gain_trace(n: int, earns_tracer: bool = true) -> void:
	if n <= 0:
		return
	var before := trace
	trace = mini(trace + n, MAX_TRACE)
	trace_gained_node += n
	if not enc.is_empty():
		enc.trace_gained_enc += n
	if before < 20 and trace >= 20 and trace < MAX_TRACE:
		_event("EV-13")
	# TRACE-003 (designer 2026-12-02): persistent exposure. Every gain with positive penetration that reaches 40 (or
	# lands while already at 40) earns one random TRACER; the meter stays at 40. During a subroutine it waits until the
	# subroutine has resolved. Outside an encounter at most one waits for the next encounter (interpretation to confirm).
	if before + n >= MAX_TRACE and earns_tracer:
		if enc.is_empty(): tracers_due = maxi(tracers_due, 1)
		else: tracers_due += 1
		if not resolving_subroutine and not enc.is_empty():
			_flush_tracers()

func _flush_tracers() -> void:
	while tracers_due > 0:
		tracers_due -= 1
		_trace_overload()

## TRACE-003: the current corporation's TRACER pool (implemented records only; the six HALCYON TRACERs).
func tracer_pool() -> Array:
	var out := []
	for id in CardDB.DEFS:
		if String(CardDB.DEFS[id].get("corp", "")) == corporation and (CardDB.DEFS[id].get("tags", []) as Array).has("TRACER"):
			out.append(id)
	return out

## PLAYTEST-ICE-001: the TRACERs in your deck right now (hand, draw pile, discard pile).
func tracer_count() -> int:
	return (hand + draw_pile + discard).filter(func(c): return is_tracer(String(c.id))).size()

static func is_tracer(id: String) -> bool:
	return id == "TRACER" or (CardDB.DEFS.has(id) and (CardDB.def(id).get("tags", []) as Array).has("TRACER"))

## TRACE-003 (replaces TRACE-002's reset): one random TRACER from the corporation's pool joins the deck for the rest of the
## corporation (run deck) and is shuffled into the draw pile (TRACE-002a); hand and discard are untouched. TRACE stays.
## A corporation with no TRACER pool falls back to the legacy single TRACER and the TRACE-002 reset to 20.
func _trace_overload() -> void:
	var pool := tracer_pool()
	var id := "TRACER" if pool.is_empty() else String(pool[rng.randi_range(0, pool.size() - 1)])
	var inst := _new_inst(id)
	if pool.is_empty():
		trace = OVERLOAD_TRACE
		draw_pile.insert(rng.randi_range(0, draw_pile.size()), inst)
	else:
		run_deck.append({"uid": inst.uid, "id": id, "cached": false})
		draw_pile.append(inst)
		_shuffle(draw_pile)
	tracers_by_corp[corporation] = int(tracers_by_corp.get(corporation, 0)) + 1
	_say("TRACE at %d: %s is shuffled into your draw pile." % [MAX_TRACE, CardDB.def(id).name])
	_event("EV-14", {"card": id})

func _remove_tracers() -> void:
	for pile in [hand, draw_pile, discard, run_deck]:
		for c in pile.filter(func(x): return is_tracer(String(x.id))): pile.erase(c)

func _reactive_cloak() -> void:
	if enc.decoy:
		return
	for ice in enc.ice:
		if ice_definition(ice).get("ability", "") == "CLOAK_TRACE":
			add_trace(1, false)
			if not enc.reactive_said:
				enc.reactive_said = true
				_event("EV-11")

# =====================================================================
# Extraction (Core Rules §9.2)
# =====================================================================

## GHOST-BUILD-002: MONEY MULE, an Extractor's payout is 25% more, rounded up (still only what the reserve holds).
func extractor_amount(n: int) -> int:
	return ceili(n * 1.25) if ghostware.has("MONEY_MULE") and n > 0 else n

func extract(n: int) -> void:
	if enc.is_empty():
		return
	var amt: int = min(n, enc.reserve)
	enc.reserve -= amt
	cred += amt
	# CORE-012: extraction only transfers the remaining reserve; no bonus.
	# Keep the full-extraction notification on the actual depletion event.
	if amt > 0 and enc.reserve == 0:
		_say("Reserve fully extracted.")
		_event("EV-09")
		drained_layers += 1
		if drained_layers == node.get("layers", []).size():
			_reveal_ahead()

## MAP-003a (Core Rules §10.1): the map always shows the next row's icons; extracting every CRED from a Node
## (every layer's reserve) reveals the route up to 3 Nodes ahead of it: every Node reachable within 3 steps.
const REVEAL_AHEAD := 3

func _reveal_ahead() -> void:
	var r := row + 1
	var at := -1
	if r < map_rows.size():
		for i in map_rows[r].size():
			if String(map_rows[r][i].id) == String(node.get("id", "")): at = i
	if at < 0: return
	var front := [at]
	for step in REVEAL_AHEAD:
		if r + step + 1 >= map_rows.size(): break
		var nxt := []
		for i in front:
			for j in map_rows[r + step][i].next:
				if not nxt.has(j): nxt.append(j)
				revealed[String(map_rows[r + step + 1][j].id)] = true
		front = nxt
	_say("Every CRED extracted: the route is revealed %d Nodes ahead." % REVEAL_AHEAD)

## MAP-003a: whether the map shows Node i of row r. Rows up to the next one are always shown; later Nodes only
## once revealed. MAP-UI-004 (designer 2026-11-30): only the BOSS is always shown; the Mini-Boss (SENTRY) and the
## EASTER EGG appear like any other Node, when the next row or a reveal reaches them (was: always shown).
func map_visible(r: int, i: int) -> bool:
	if r <= row + 1: return true
	var n: Dictionary = map_rows[r][i]
	return revealed.has(String(n.id)) or n.get("central", false)

# =====================================================================
# helpers
# =====================================================================

func _event(t: String, data: Dictionary = {}) -> void:
	var e := data.duplicate()
	e["t"] = t
	events.append(e)

const LUCIDA_RECORD := {
	"break_notice": ["You disturbed the quiet.", "You rested here."]
}

func _say(s: String) -> void:
	log_tags[log.size()] = "rules"
	log.append(s)

func _say_flavour(key: String) -> void:
	if not LUCIDA_RECORD.has(key): return
	var index := log.size()
	log_tags[index] = "flavour"
	log.append(LUCIDA_RECORD[key][0])
	lucida_pending.append({"index": index, "turn": enc.turn + 1 + index % 2, "key": key})

func _update_lucida_record() -> void:
	if corporation != "LUCIDA": return
	for item in lucida_pending.duplicate():
		if item.turn > enc.turn: continue
		rewrite_flavour(item.index, LUCIDA_RECORD[item.key][1])
		lucida_pending.erase(item)

func rewrite_flavour(index: int, replacement: String) -> bool:
	if log_tags.get(index) != "flavour" or index >= log.size(): return false
	log[index] = "✎ " + replacement
	return true

const GRAFT_PARTS := ["CAPTCHA", "DOORBELL_CAM", "AUTO_RENEW"]

# Called by PATCHWORK after the upgrade is applied to this physical cartridge.
func attach_patchwork_graft(uid: int) -> String:
	var instance := _find(run_deck, uid)
	if instance.is_empty() or CardDB.def(instance.id).type == "BLOATWARE": return ""
	if instance.has("graft"): return instance.graft
	for part in GRAFT_PARTS:
		if broken_ice.has(part):
			instance.graft = part
			return part
	return ""


func _shuffle(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = a[i]
		a[i] = a[j]
		a[j] = tmp

func _find(a: Array, uid: int) -> Dictionary:
	for c in a:
		if c.uid == uid:
			return c
	return {}

func _take_from(a: Array, uid: int) -> Dictionary:
	for i in a.size():
		if a[i].uid == uid:
			var c: Dictionary = a[i]
			a.remove_at(i)
			if is_same(a, hand):
				# CACHE-002 (Core Rules §3: a CACHED card "stays until played"): CACHE, ∞ or timed, lasts only while
				# the card stays in this hand, never into later redraws of the same card after play or discard.
				c.cached = false
				c.erase("cache_turns")
			return c
	return {}

func _installed_entry(uid: int) -> Dictionary:
	for p in installed:
		if p.inst.uid == uid:
			return p
	return {}

func _installed_has(id: String) -> bool:
	for p in installed:
		if p.inst.id == id:
			return true
	return false

## UI-PROTOCOL-001 / PROTOCOL-DURATION-001a: every deployed Protocol goes to the discard pile, once.
func _expire_protocols() -> void:
	for c in rack:
		discard.append(c)
	if not rack.is_empty():
		_say("Protocols expire: %d to your discard pile." % rack.size())
	rack = []

## The ICE a play aims at, held by reference (an index can shift when Black ICE arrives).
func target_ice_ref(target: int) -> Variant:
	return enc.ice[target] if target >= 0 and target < enc.ice.size() else null

## REPRISE: the SCRIPT it would repeat now, or "" when the previous SCRIPT this turn is missing, a
## COMPILED card, another REPRISE or BURNED (CARD-REVIEW-001: never skip back to an earlier SCRIPT).
func reprise_source() -> String:
	if enc.is_empty(): return ""
	var last: Dictionary = enc.get("last_script", {})
	var id := String(last.get("id", ""))
	return "" if id == "REPRISE" or last.get("burned", false) else id

## The definition that decides a card's targeting and modes: REPRISE takes its SCRIPT's (CARD-REVIEW-001).
func play_def(id: String) -> Dictionary:
	var d := CardDB.def(id)
	if id != "REPRISE": return d
	var src := reprise_source()
	if src == "": return d
	var out := d.duplicate()
	var sd := CardDB.def(src)
	for k in ["target", "target_type", "target_types", "breaker", "modes"]:
		if sd.has(k): out[k] = sd[k]
	out["reprise_of"] = src
	return out

## SYNERGY-PLAYTEST-002 card-play triggers of the active Protocols. Each deployed copy fires on its own;
## a Protocol never fires for its own deployment (it joins the RACK during the play, so it is skipped).
func _after_card_played(uid: int) -> void:
	if enc.is_empty() or phase == "DEAD": return
	# GHOST-BUILD-001: CHAOS ENGINE, draw 1 when you play your 4th card in a turn (PROGRAM installs count).
	if ghostware.has("CHAOS_ENGINE") and int(enc.get("cards_turn", 0)) == 4:
		draw_cards(1)
	var lp: Dictionary = enc.get("last_played", {})
	if String(lp.get("type", "")) == "BLOATWARE": return   # clearing SPAM pays BW but isn't a card play here
	if not enc.has("overclock_used"): enc["overclock_used"] = {}
	for card in rack.duplicate():
		if card.uid == uid: continue
		match card.id:
			"REACTIVE_ARMOUR": shield += CardDB.param("REACTIVE_ARMOUR", "shield")
			"COUNTERINTELLIGENCE":
				if lp.get("tags", []).has("CLOAK"): trace = maxi(0, trace - CardDB.param("COUNTERINTELLIGENCE", "trace_down"))
			"OVERCLOCK":
				if int(enc.get("cards_turn", 0)) == CardDB.param("OVERCLOCK", "nth") and not enc.overclock_used.has(card.uid):
					enc.overclock_used[card.uid] = true
					bw += CardDB.param("OVERCLOCK", "bw_gain")
					draw_cards(CardDB.param("OVERCLOCK", "draw"))

func _on_program_installed() -> void:
	if not enc.is_empty():
		shield += _rack_count("ADAPTIVE_DEFENCE") * CardDB.param("ADAPTIVE_DEFENCE", "shield")

## SALVAGE: a waiting return opens as a choice once nothing else is pending (a DEADLOCK can break inside
## another card's choice). With nothing in the discard pile it does nothing.
func _flush_salvage() -> void:
	if enc.is_empty() or phase != "PLAYER" or not pending.is_empty(): return
	while int(enc.get("salvage_due", 0)) > 0:
		enc.salvage_due -= 1
		if discard.is_empty(): continue
		pending = {"kind": "retrieve", "options": discard.map(func(c): return c.uid), "card_uid": -1,
			"title": "SALVAGE", "text": "Choose a card in your discard pile to return to your hand."}
		phase = "CHOICE"
		return

func _rack_has(id: String) -> bool:
	return _rack_count(id) > 0

func _rack_count(id: String) -> int:
	var n := 0
	for c in rack:
		if c.id == id:
			n += 1
	return n

func find_card(uid: int) -> Dictionary:
	for a in [hand, draw_pile, discard, burned, rack]:
		var c := _find(a, uid)
		if not c.is_empty():
			return c
	var p := _installed_entry(uid)
	return p.get("inst", {})


# =====================================================================
# Rustler cards: costs, card-based breaks, viruses (RUSTLER-001..008)
# =====================================================================

func card_cost(id: String, uid: int = -1, target: int = -1) -> int:
	var d := CardDB.def(id)
	var c: int = maxi(0, d.bw - (_rack_count("CLEAN_BUILD") if d.has("compiled") else 0))
	if CORE_LOOP and not enc.is_empty():
		if id == "BURST" and uid >= 0:
			c += int(enc.get("burst_plays", {}).get(uid, 0)) * CardDB.param("BURST", "cost_step")   # BURST-001
		elif id == "PROBE":
			c += _probe_extra(target)   # PROBE-003
	# BERSERK: EXPLOIT SCRIPTS cost 1 less BW while TRACE is 20 or more.
	if d.type == "SCRIPT" and d.tags.has("EXPLOIT") and trace >= 20 and _rack_has("BERSERK"):
		c = maxi(0, c - 1)
	# GHOST-BUILD-001: COLD STORAGE, a CACHED card costs 1 less BW (never below 0); LONG MEMORY, the first card
	# each turn costs 1 more BW (a 0-BW card included). Clearing Bloatware isn't a card play.
	if ghostware.has("COLD_STORAGE") and uid >= 0 and bool(_find(hand, uid).get("cached", false)):
		c = maxi(0, c - 1)
	if ghostware.has("LONG_MEMORY") and not enc.is_empty() and d.type != "BLOATWARE" and int(enc.get("cards_turn", 0)) == 0:
		c += 1
	return c

func sub_breakable(i: int, s: int) -> bool:
	## Shared limits for any break: in a slot, seen, unbroken, not BOOTING-locked, SEQUENCED order.
	var ice: Dictionary = enc.ice[i]
	var d := ice_definition(ice)
	if ice.broken[s] or not is_active(i, s) or not ice.seen[s]:
		return false
	if d.get("ability", "") == "BOOTING" and _has_deadlock(d.subs[s]) and enc.turn < 3:
		return false
	if d.get("passive", "") == "SEQUENCED":
		for k in s:
			if not ice.broken[k]:
				return false
	return true

func _breaker_ok_ice(br: Dictionary, i: int) -> bool:
	if br.has("max_str") and ice_str(i) > br.max_str:
		return false
	if br.has("min_virus") and virus_total(i) < br.min_virus:
		return false
	return true

func _breaker_targets(br: Dictionary, only_ice: int) -> Array:
	var out := []
	for i in enc.ice.size():
		if only_ice >= 0 and i != only_ice:
			continue
		if not _breaker_ok_ice(br, i):
			continue
		for s in ice_definition(enc.ice[i]).subs.size():
			if sub_breakable(i, s):
				out.append(Vector2i(i, s))
	return out

func card_break_ok(i: int, s: int) -> bool:
	if phase != "CHOICE" or pending.get("kind", "") != "card_break":
		return false
	return _breaker_targets(pending.breaker, pending.ice).has(Vector2i(i, s))

func choose_sub(i: int, s: int) -> void:
	_choose_sub(i, s)
	_resume_compiled()

func _choose_sub(i: int, s: int) -> void:
	if not card_break_ok(i, s):
		return
	var target_ref: Dictionary = enc.ice[i]
	_do_break(i, s)
	if phase == "DEAD":   # HEARTH-001: a fatal GUARD hit ends the run
		pending = {}
		return
	pending.n -= 1
	if pending.breaker.get("same_ice", false):
		pending.ice = enc.ice.find(target_ref)
	if pending.n <= 0 or _breaker_targets(pending.breaker, pending.ice).is_empty():
		pending = {}
		phase = "PLAYER"

func _best_sub(i: int) -> int:
	## Auto-pick for FLASHPOINT: a DEADLOCK first, then the biggest PULP, then the first breakable.
	var d := ice_definition(enc.ice[i])
	var best := -1
	var score := -1
	for s in d.subs.size():
		if not sub_breakable(i, s):
			continue
		var sc := 1
		for e in d.subs[s]:
			if e.k == "DEADLOCK":
				sc = 100
			elif e.k == "PULP":
				sc = maxi(sc, 10 + e.v)
		if sc > score:
			score = sc
			best = s
	return best

func _flashpoint_targets() -> Array:
	var out := []
	for i in enc.ice.size():
		if ice_str(i) <= 3:
			var s := _best_sub(i)
			if s >= 0:
				out.append(Vector2i(i, s))
	return out

const STRAINS := ["ROT", "SCRAMBLE", "BLIND", "LEECH", "WORM"]

func infect(i: int, strain: String, n: int) -> void:
	if i < 0 or i >= enc.ice.size() or n <= 0:
		return
	var v: Dictionary = enc.ice[i].virus
	_sync_strengths()
	v[strain] = int(v.get(strain, 0)) + n
	_sync_strengths()

func virus_total(i: int) -> int:
	var t := 0
	for k in enc.ice[i].virus:
		t += int(enc.ice[i].virus[k])
	return t

const PULP_STR_MIN := 2   # PULP-STR-002: PULP equal to STR (or half STR) is never below 2

func effect_value(ice: Dictionary, e: Dictionary) -> Dictionary:
	## AMEND and RETALIATE adjust the printed value. (FORM-001's LETHAL doubling is retired: DEADLOCK-PAIN-001.)
	var out := _effect_value_base(ice, e)
	if out.k == "PULP" and int(ice.get("amend", 0)) > 0:
		out = out.duplicate()
		out.v = int(out.v) + int(ice.amend)
	if out.k == "RETALIATE":   # SUB-001: PULP X for each subroutine already broken on this ICE
		out = out.duplicate()
		out["dmg"] = int(out.v) * int(ice.get("broken", []).count(true))
	# DEADLOCK-PAIN-001 (designer 2026-12-02): LETHAL no longer doubles anything; it is a look only (_update_form).
	return out

func ice_form(i: int) -> String:
	## FORM-001: CHEERY, WARY (STR below half its printed STR) or LETHAL (below half STR and at least
	## half its subroutines broken, rounded up; lasts the encounter). DEADLOCK-PAIN-001: the forms are presentation only (avatar, mood, lens); no form changes any value.
	var ice: Dictionary = enc.ice[i]
	if ice.get("lethal", false) or ice.get("lethal_form", false):
		return "LETHAL"
	return "WARY" if ice_str(i) * 2 < int(ice_definition(ice).str) else "CHEERY"

func _update_form(i: int) -> void:
	var ice: Dictionary = enc.ice[i]
	var d := ice_definition(ice)
	if ice.get("lethal", false) or ice.get("lethal_form", false):
		return
	var need := int(ceil(d.subs.size() / 2.0))
	if ice_str(i) * 2 < int(d.str) and ice.broken.count(true) >= need:
		if d.get("black", false):
			ice["lethal_form"] = true   # the form only: Black ICE show no LETHAL lens
			return
		ice["lethal"] = true   # DEADLOCK-PAIN-001: presentation only (avatar mood); no value changes
		# PT25-FB-001 (3): no "turns LETHAL" text on screen (log line, lens); the event stays for the avatar.
		_event("ICE_LETHAL", {"ice": ice.id})

func _effect_value_base(ice: Dictionary, e: Dictionary) -> Dictionary:
	var key := escalation_key(ice, e)
	if e.k == "PULP":
		for roll in ice.get("pulp_rolls", []):
			if is_same(roll.source, e):
				e = e.duplicate()
				e.v = roll.value
				break
	if key != "":
		e = e.duplicate()
		e.v += int(ice.escalation.get(key, 0))
	## SCRAMBLE and BLIND act when this ICE acts: each counter lowers PULP / TRACE by 1.
	var v: Dictionary = ice.get("virus", {})
	if e.k == "PULP_CURVE":
		var seq: Array = ice.curves[e.curve]
		e = {"k": "PULP", "v": int(seq[int(ice.corp_turns) % seq.size()]), "curve": e.curve}
	if e.k == "PULP" and e.has("pulp_mode"):
		e = e.duplicate()
		match String(e.pulp_mode):
			"STR":
				var index: int = enc.get("ice", []).find(ice)
				e.v = ice_str(index) if index >= 0 else int(ice_definition(ice).str)
				if e.get("half_str", false):
					e.v = ceili(int(e.v) / 2.0)
				# PULP-STR-002 (designer 2026-12-05: "an ice at 0 strength would still do 2 pulp"): a floor of 2, so a
				# beaten-down ICE still hurts; at 2 STR and above it deals its STR as before.
				e.v = maxi(int(e.v), PULP_STR_MIN)
			"CHARGE":
				e["charges"] = int(ice.get("charge_counters", 0))
				e.v = int(e.v) * int(e.charges)
			"TRACER":   # PLAYTEST-ICE-001: PULP "per" for each TRACER in your deck
				e.v = int(e.get("per", 1)) * tracer_count()
			"EXPOSURE":   # PLAYTEST-ICE-001: PULP = TRACE / "per", rounded down
				e.v = int(trace / maxi(1, int(e.get("per", 5))))
			"DEADLOCK":
				var subs: Array = ice_definition(ice).subs
				var broken: Array = ice.get("broken", [])
				for index in broken.size():
					if not broken[index] and _has_deadlock(subs[index]):
						e.v += 2
						break
	if e.k == "CRED_LOSS" and String(e.get("per", "")) == "TRACER":
		e = e.duplicate()
		e["tracers"] = tracer_count()
		e.v = int(e.v) * int(e.tracers)
	if e.k == "PULP" and v.get("SCRAMBLE", 0) > 0:
		var out := e.duplicate()
		out.v = maxi(0, e.v - int(v.SCRAMBLE) - amp)
		return out
	if e.k == "TRACE" and v.get("BLIND", 0) > 0:
		var out := e.duplicate()
		out.v = maxi(0, e.v - int(v.BLIND) - amp)
		return out
	return e

func _virus_turn() -> void:
	## "Your turn" strains and REPLICATOR, at the start of the Rustler's turn.
	if enc.turn > 1:
		for r in _installed_count("REPLICATOR"):
			for i in enc.ice.size():
				for k in enc.ice[i].virus.keys():
					if enc.ice[i].virus[k] > 0:
						infect(i, k, CardDB.param("REPLICATOR", "counters"))
	for i in enc.ice.size():
		var l: int = int(enc.ice[i].virus.get("LEECH", 0))
		if l > 0:
			extract(l + amp)

func _installed_count(id: String) -> int:
	var n := 0
	for p in installed:
		if p.inst.id == id:
			n += 1
	return n

func _purge(total: int) -> void:
	## Remove every virus counter; INCUBATOR re-infects 2 ROT on each ICE that was purged.
	var incub := _rack_count("INCUBATOR")
	for i in enc.ice.size():
		var had := virus_total(i) > 0
		enc.ice[i].virus = {}
		if had and incub > 0:
			infect(i, "ROT", 2 * incub)
	_sync_strengths()
	enc.purges += 1
	purges_run += 1
	enc.purge_limit += IceDB.CORPS.HALCYON.purge_step
	enc.purged_now = true
	enc.skipped = true
	_say("HALCYON PURGES %d virus counters instead of taking its turn." % total)

# DSY-001/002/003/006: permanent deck analysis and pruning.
func footprint(deck: Array = []) -> int:
	if deck.is_empty(): deck = run_deck
	var count := 0
	for card in deck:
		if CardDB.def(card.id).type != "BLOATWARE": count += 1
	return count

func footprint_cap() -> int:
	return int({"HALCYON": 22, "IRONWATCH": 29, "LUCIDA": 35}.get(corporation, 22))

func footprint_band() -> String:
	if footprint() <= footprint_cap() - 6: return "GHOST"
	return "LEAN" if footprint() <= footprint_cap() else "HEAVY"

func coverage(deck: Array = []) -> Dictionary:
	if deck.is_empty(): deck = run_deck
	var result := {"FORTRESS": false, "TUMBLER": false, "VOID": false}
	var ids := deck.map(func(c): return c.id)
	var capabilities := []
	for card in deck:
		capabilities.append(card.id)
		capabilities.append_array(CardDB.def(card.id).get("compiled", []))
	for id in capabilities:
		var d := CardDB.def(id)
		if d.has("pick"):
			for kind in result:
				if d.pick.itype in [kind, "ANY"]: result[kind] = true
		if d.has("breaker") or id == "FLASHPOINT" or id == "NULL_POINTER":
			for kind in result: result[kind] = true
		if id == "BORROWED_CREDENTIALS" and ids.has("HUSH"):
			result.FORTRESS = true; result.VOID = true
		if id == "SHATTER" and ids.has("SLEDGE"):
			for kind in result: result[kind] = true
	return result

func tag_density() -> Dictionary:
	var result := {}
	for card in run_deck:
		for tag in CardDB.def(card.id).tags:
			result[tag] = int(result.get(tag, 0)) + 1
	return result

func draw_chance(id: String, extra_cards: int = 0, extra_copies: int = 0) -> float:
	# Nominal stage length 5/6/7 turns, no replacement within the estimate.
	var size := footprint() + extra_cards
	if size <= 0: return 0.0
	var copies := run_deck.filter(func(c): return c.id == id).size() + extra_copies
	var turns := int({"HALCYON": 5, "IRONWATCH": 6, "LUCIDA": 7}.get(corporation, 5))
	var draws := mini(size, draw_size() * turns)
	var miss := 1.0
	for k in draws:
		miss *= maxf(0.0, float(size - copies - k) / float(size - k))
	return 100.0 * (1.0 - miss)

func coverage_text(deck: Array = []) -> String:
	var c := coverage(deck)
	return "COVERAGE: FORTRESS %s · TUMBLER %s · VOID %s" % ["✓" if c.FORTRESS else "✗", "✓" if c.TUMBLER else "✗", "✓" if c.VOID else "✗"]

func can_decompile(uid: int) -> Dictionary:
	if footprint() <= 10: return {"ok": false, "reason": "10-card floor"}
	var card := _find(run_deck, uid)
	if card.is_empty() or CardDB.def(card.id).type == "BLOATWARE": return {"ok": false, "reason": "Not a permanent deck card"}
	var after := run_deck.filter(func(c): return c.uid != uid)
	for kind in coverage(after):
		if not coverage(after)[kind]: return {"ok": false, "reason": "Would lose " + kind + " COVERAGE"}
	return {"ok": true, "reason": ""}

func begin_decompile() -> void:
	if phase == "REWARD": phase = "DECOMPILE"

func decompile(uid: int) -> bool:
	if phase != "DECOMPILE" or not can_decompile(uid).ok: return false
	var card := _take_from(run_deck, uid)
	_say("DECOMPILE: removed " + CardDB.def(card.id).name)
	reward_options.clear()
	_end_ice_node()
	_complete_map_step()
	return true

func _chain_bonus() -> void:
	for ice in enc.ice.duplicate():
		if ice_definition(ice).get("ability", "") == "CHAIN_PULP": take_pulp(1)
	_say("CHAIN bonus.")
	for card in rack.duplicate():
		if card.id == "KILL_CHAIN" and int(enc.chain_draws.get(card.uid, 0)) < 2:
			enc.chain_draws[card.uid] = int(enc.chain_draws.get(card.uid, 0)) + 1
			draw_cards(1)

func cull_strain(strain: String = "") -> void:
	_cull_strain(strain)
	_resume_compiled()

func _cull_strain(strain: String = "") -> void:
	if phase != "CHOICE" or pending.get("kind") != "cull": return
	var v: Dictionary = pending.ice_ref.virus
	if strain != "":
		if int(v.get(strain, 0)) <= 0: return
		v[strain] -= 1
		_sync_strengths()
		shield += 2
		pending.n -= 1
	if strain == "" or pending.n == 0 or v.values().all(func(n): return n == 0):
		pending = {}
		phase = "PLAYER"

func can_compile(a_uid: int, b_uid: int) -> bool:
	var a := _find(run_deck, a_uid); var b := _find(run_deck, b_uid)
	if a.is_empty() or b.is_empty() or a.id == b.id: return false
	var da := CardDB.def(a.id); var db := CardDB.def(b.id)
	return da.type == "SCRIPT" and db.type == "SCRIPT" and not da.has("compiled") and not db.has("compiled") and da.tags.any(func(t): return db.tags.has(t))

func compile_cards(a_uid: int, b_uid: int) -> bool:
	if phase != "SAFEHOUSE" or not can_compile(a_uid, b_uid): return false
	var a := _take_from(run_deck, a_uid); var b := _take_from(run_deck, b_uid)
	run_deck.append(_new_inst("COMPILED::" + a.id + "::" + b.id))
	_complete_map_step()
	return true

func _resume_compiled() -> void:
	if compiled_owner.is_empty() or phase != "PLAYER": return
	while not compiled_queue.is_empty() and phase == "PLAYER":
		var id: String = compiled_queue.pop_front()
		var part := compiled_owner.duplicate()
		part.id = id
		var d := CardDB.def(id)
		part.chain_active = compiled_owner.get("previous_tags", []).has(d.get("chain", ""))
		compiled_burn = _resolve_script(part, enc.ice.find(compiled_target)) or compiled_burn
		# Interactive scripts temporarily park their source; keep only the combined physical card.
		_take_from(discard, part.uid); _take_from(burned, part.uid)
		if part.chain_active: _chain_bonus()
	if compiled_queue.is_empty() and phase == "PLAYER":
		if CardDB.def(compiled_owner.id).tags.has("CLOAK"):
			enc.cloak_turn += 1
			_reactive_cloak()
		if compiled_burn: burned.append(compiled_owner)
		else: discard.append(compiled_owner)
		compiled_owner = {}

static func deadlock_steps(effects: Array) -> int:
	for e in effects:
		if e.k == "DEADLOCK": return maxi(1, int(e.get("v", 1)))
	return 1

func escalation_key(ice: Dictionary, e: Dictionary) -> String:
	if not e.get("escalate", false) or not e.k in ["TRACE", "DISCARD", "FORGET"]: return ""
	var subs: Array = ice_definition(ice).subs
	for si in subs.size():
		for ei in subs[si].size():
			if is_same(subs[si][ei], e): return "%d:%d" % [si, ei]
	return ""

func reward_odds(cleared: int) -> Array:
	var depth := clampi(cleared, 1, 3)
	if node.get("tier", "T1") == "T2": depth = mini(3, cleared + 1)
	return {1: [60, 30, 10], 2: [45, 40, 15], 3: [30, 45, 25]}[depth]

func ice_definition(ice: Dictionary) -> Dictionary:
	return ice.definition if ice.has("definition") else IceDB.def(ice.id)

func card_text(id: String) -> String:
	var d := CardDB.def(id)
	if amp == 0: return d.text
	if d.has("extract"):
		return d.text + " Current payout: %d CRED (+%d AMP)." % [int(d.extract) + amp, amp]
	match id:
		"WARM_BOOT": return "Whenever you REBOOT: +%d SHIELD (AMP included)." % (5 + amp)
		"SHORT_LOOP": return "Whenever you REBOOT: +%d BW, draw %d (AMP included)." % [1 + amp, 2 + amp]
		"SURGE_PROTECTOR": return d.text + " Current SHIELD: %d (AMP included)." % (CardDB.param("SURGE_PROTECTOR", "shield") + amp)
		"PAIN_TOLERANCE": return d.text + " Current SHIELD: %d (AMP included)." % (2 + amp)
		"SILENT_PARTNER": return d.text + " +%d AMP per payout." % amp
	return d.text
