extends SceneTree
## GHOST-BUILD-002 spec test (designer 2026-12-01, "implement the easiest ghostware"). Expectations are literals from the
## approved texts in cards.json and the recorded implementation choices (Master Design GHOST-BUILD-002):
##   HEARTH KEY "At the start of each encounter, every FORTRESS gets −1 STR." · AD BLOCKER "Bloatware the corporation
##   INSERTs always goes to your discard pile, never your hand or draw pile." · DASHCAM FEED "Whenever you BREACH a layer,
##   heal 3 VITAE." · LUCKY STRIKE "Card rewards offer 4 cards instead of 3." · MONEY MULE "Your Extractors extract 25%
##   more CRED (rounded up)." · FIELD MEDIC "At every SAFEHOUSE, heal 5 extra VITAE." · SIXTH SENSE "Draw 1 extra card on
##   the first turn of each encounter." · STREET CRED "Start each corporation with 30 CRED."
## Base values: DRAW 6, SAFEHOUSE heal 10, BASIC EXTRACTOR 3 CRED, 30 VITAE.

var passed := 0
var failed := 0
const EIGHT := ["HEARTH_KEY", "AD_BLOCKER", "DASHCAM_FEED", "LUCKY_STRIKE", "MONEY_MULE", "FIELD_MEDIC", "SIXTH_SENSE", "STREET_CRED"]

func check(ok: bool, what: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("FAIL: " + what)

func _initialize() -> void:
	records()
	hearth_key()
	ad_blocker()
	dashcam()
	lucky_strike()
	money_mule()
	field_medic()
	sixth_sense()
	street_cred()
	pools()
	print("SPEC GHOSTWARE 002: %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))

func game_with(ids: Array, ghosts: Array = [], layers := 1, reserve := 15) -> Game:
	var g := Game.new(3)
	g.new_run("RIOT")
	for id in ghosts: g.ghostware.append(id)
	var ls := []
	for k in layers: ls.append({"ice": ids, "reserve": reserve})
	g.node = {"id": "SPEC", "kind": "ICE", "name": "SPEC", "layers": ls, "next": [0]}
	g._start_ice_node()
	g.phase = "PLAYER"; g.pending = {}
	return g

func records() -> void:
	for id in EIGHT:
		var r: Dictionary = CardDB.GHOSTWARE[id]
		check(String(r.status.implementation) == "implemented" and (r.decisions as Array).has("GHOST-BUILD-002"), "%s: implemented under GHOST-BUILD-002" % id)

func hearth_key() -> void:
	var a := game_with(["CAPTCHA", "COOKIE_WALL"])
	var b := game_with(["CAPTCHA", "COOKIE_WALL"], ["HEARTH_KEY"])
	check(b.ice_str(1) == a.ice_str(1) - 1 and a.ice_str(1) == 9, "FORTRESS COOKIE WALL: 9 → 8")
	check(b.ice_str(0) == a.ice_str(0), "TUMBLER CAPTCHA unchanged")
	var f := game_with(["DEADBOLT"], ["HEARTH_KEY"])
	check(f.ice_str(0) == 11, "DEADBOLT 12 → 11")
	f.reduce_ice_str(0, 20)
	check(f.ice_str(0) == 3, "DEADBOLT's STR floor (3) still holds")
	# Each layer is an encounter: layer 2 gets it too.
	var two := game_with(["COOKIE_WALL"], ["HEARTH_KEY"], 2)
	check(two.ice_str(0) == 8, "layer 1: 8")
	two.layer = 1; two._start_encounter()
	check(two.ice_str(0) == 8, "layer 2: −1 again (a new encounter), 8")
	# AMPLIFY on top: the 01B FORTRESS is 7 + 2 − 1 = 8 (ICE-PUZZLE-001b: base 7, was 4).
	var pz := game_with(["PZ01B_AMPLIFIER", "PZ01_FORTRESS"], ["HEARTH_KEY"])
	check(pz.ice_str(1) == 8, "with AMPLIFY: 7 + 2 − 1 = 8")
	# Black ICE joining later isn't affected (it's a VOID anyway; checked via its printed STR).
	var bl := game_with(["COOKIE_WALL"], ["HEARTH_KEY"])
	bl._add_black_ice()
	check(bl.ice_str(0) == int(IceDB.def(bl.enc.ice[0].id).str), "Black ICE joining later: printed STR")

func ad_blocker() -> void:
	for spec in [["draw", "SPAM"], ["discard", "SPAM"], ["draw", "MEMORY"]]:
		var g := game_with(["COOKIE_WALL"], ["AD_BLOCKER"])
		var d0 := g.draw_pile.size(); var x0 := g.discard.size()
		g._apply_effect({"k": "INSERT", "card": spec[1], "to": spec[0], "v": 2})
		check(g.draw_pile.size() == d0 and g.discard.size() == x0 + 2, "INSERT 2 %s → %s: both to the discard pile" % [spec[1], spec[0]])
	var n := game_with(["COOKIE_WALL"])
	var d1 := n.draw_pile.size()
	n._apply_effect({"k": "INSERT", "card": "SPAM", "to": "draw", "v": 1})
	check(n.draw_pile.size() == d1 + 1, "without it: SPAM goes into the draw pile")
	# SPAM FILTER isn't spent while AD BLOCKER handles it.
	var sf := game_with(["COOKIE_WALL"], ["AD_BLOCKER"])
	sf.rack.append(sf._new_inst("SPAM_FILTER"))
	sf._apply_effect({"k": "INSERT", "card": "SPAM", "to": "draw", "v": 1})
	check(not sf.enc.spam_filter_used, "SPAM FILTER isn't spent")
	# TRACE overload's TRACER still goes into the draw pile.
	var t := game_with(["COOKIE_WALL"], ["AD_BLOCKER"])
	var td := t.draw_pile.filter(func(c): return Game.is_tracer(String(c.id))).size()
	t.trace = 39
	t.add_trace(5, false)
	check(t.draw_pile.filter(func(c): return Game.is_tracer(String(c.id))).size() == td + 1, "TRACE-003: the TRACER at 40 still goes into the draw pile")

func dashcam() -> void:
	var g := game_with(["COOKIE_WALL"], ["DASHCAM_FEED"])
	g.vitae = 20
	g._do_break(0, 2)
	check(g.enc.breached and g.vitae == 23, "BREACH: +3 VITAE (20 → 23)")
	g._do_break(0, 1)
	check(g.vitae == 23, "breaking more after BREACH: no second heal")
	var c := game_with(["COOKIE_WALL"], ["DASHCAM_FEED"])
	c.vitae = 29
	c._do_break(0, 2)
	check(c.vitae == 30, "capped at max VITAE")

func lucky_strike() -> void:
	var a := game_with(["COOKIE_WALL"])
	var b := game_with(["COOKIE_WALL"], ["LUCKY_STRIKE"])
	var ra := a._roll_rewards(1)
	var rb := b._roll_rewards(1)
	check(ra.size() == 3 and rb.size() == 4, "card rewards: 3 → 4")
	var uniq := {}
	for id in rb: uniq[id] = true
	check(uniq.size() == 4, "four different cards")
	check(b._roll_rewards(1, "RARE").size() == 4, "the SENTRY's rare choice: 4 too")

func money_mule() -> void:
	var a := game_with(["COOKIE_WALL"])
	var b := game_with(["COOKIE_WALL"], ["MONEY_MULE"])
	var a0 := a.cred; var b0 := b.cred   # CRED-START-001: a run starts with 50 CRED; these checks count what was gained
	for g in [a, b]:
		g.installed.append({"inst": g._new_inst("BASIC_EXTRACTOR"), "boost": 0, "free_used": false})
		g._end_turn_effects()
	check(a.cred - a0 == 3 and b.cred - b0 == 4, "BASIC EXTRACTOR 3 → 4 (3 × 1.25 = 3.75, rounded up)")
	var c := game_with(["COOKIE_WALL"], ["MONEY_MULE"], 1, 2)
	var c0 := c.cred
	c.installed.append({"inst": c._new_inst("BASIC_EXTRACTOR"), "boost": 0, "free_used": false})
	c._end_turn_effects()
	check(c.cred - c0 == 2 and c.enc.reserve == 0, "still limited by the reserve (2 left → 2)")
	check(b.extractor_amount(6) == 8 and b.extractor_amount(4) == 5 and b.extractor_amount(0) == 0, "6 → 8, 4 → 5, 0 → 0")
	var p := game_with(["COOKIE_WALL"], ["MONEY_MULE"])
	var p0 := p.cred
	p.extract(12)
	check(p.cred - p0 == 12, "a direct extract (PAYDAY-style, not an Extractor) isn't increased")

func field_medic() -> void:
	for pair in [[[], 10], [["FIELD_MEDIC"], 15]]:
		var g := Game.new(2)
		g.new_run("RIOT")
		for x in pair[0]: g.ghostware.append(x)
		g.vitae = 5
		g.phase = "SAFEHOUSE"
		g.node = {"id": "S", "kind": "SAFEHOUSE", "name": "SAFEHOUSE", "next": []}
		g.map_rows = [[g.node], [g.node]]
		g.row = 0
		g.safehouse_heal()
		check(g.vitae == 5 + int(pair[1]), "SAFEHOUSE heal %d with %s" % [pair[1], str(pair[0])])

func sixth_sense() -> void:
	var a := game_with(["COOKIE_WALL"])
	var b := game_with(["COOKIE_WALL"], ["SIXTH_SENSE"])
	check(a.hand.size() == 6 and b.hand.size() == 7, "first turn: 6 → 7 cards")
	b.vitae = 999; b.max_vitae = 999
	b.end_turn()
	check(b.hand.size() == 6, "later turns: 6")
	var two := game_with(["COOKIE_WALL"], ["SIXTH_SENSE"], 2)
	two.layer = 1; two.hand.clear(); two._start_encounter()
	check(two.hand.size() == 7, "a new encounter (layer 2): 7 again")

func street_cred() -> void:
	var g := Game.new(1)
	g.new_run("RIOT")
	check(g.cred == 50, "a run starts at 50 CRED (CRED-START-001)")
	g.ghostware.append("STREET_CRED")
	g.cred = 5
	g.begin_corporation()
	check(g.cred == 35, "next corporation: +30 CRED")

func pools() -> void:
	var sale := CardDB.ghostware_for_sale()
	check(sale.has("LUCKY_STRIKE") and sale.has("MONEY_MULE"), "GENERAL: LUCKY STRIKE and MONEY MULE now for sale")
	for id in ["FIELD_MEDIC", "SIXTH_SENSE", "STREET_CRED", "HEARTH_KEY", "AD_BLOCKER", "DASHCAM_FEED"]:
		check(not sale.has(id), "%s isn't for sale (not GENERAL)" % id)
