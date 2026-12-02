extends SceneTree
## GHOST-BUILD-001 spec test (designer 2026-11-28). Expectations are literals from the approved Ghostware texts in
## cards.json and the designer's rulings, not read back from the engine:
##   EXPANDED MEMORY "+1 RAM." · LONG MEMORY "+2 RAM. Your first card each turn costs 1 more BW." (a 0-BW first card
##   costs 1) · OVERCLOCKED BUS "+1 BW on the first turn of each encounter." (each layer is an encounter) ·
##   BLEEDING EDGE "+1 DRAW every turn. −8 Max VITAE." · NEURAL BUFFER "+6 Max VITAE (and heal 6)." ·
##   COLD STORAGE "CACHED cards cost 1 less BW." (never below 0) · FIRST CONTACT "The first ICE you meet in each
##   Node gets −2 STR." (layer 1's leftmost) · CHAOS ENGINE "Whenever you play your 4th card in a turn, draw 1."
##   (PROGRAM installs count) · BLACK MIRROR "+1 BW every turn. Start each corporation at 10 TRACE." (bought
##   mid-run: waits for the next corporation) · BURNOUT CHIP "Your Icepicks have +2 STR. Whenever you take PULP
##   damage, take 2 more." (+2 per PULP source after every other calculation; SHIELD blocks it; a LETHAL ICE's PULP is
##   as printed, DEADLOCK-PAIN-001). Base values: BW-001 3 BW a turn, DRAW 6, RAM 4, 30 VITAE.

var passed := 0
var failed := 0

const TEN := ["EXPANDED_MEMORY", "OVERCLOCKED_BUS", "BLEEDING_EDGE", "NEURAL_BUFFER", "COLD_STORAGE", "LONG_MEMORY",
	"FIRST_CONTACT", "CHAOS_ENGINE", "BLACK_MIRROR", "BURNOUT_CHIP"]

func check(ok: bool, what: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("FAIL: " + what)

func _initialize() -> void:
	records()
	ram_and_draw()
	bw()
	vitae()
	costs()
	first_contact()
	chaos_engine()
	black_mirror()
	burnout()
	uplink()
	print("SPEC GHOSTWARE: %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))

## A RIOT game in an encounter with these ICE (RIOT has no READY RIG pause), owning these Ghostware first.
func game_with(ids: Array, ghosts: Array = [], layers := 1) -> Game:
	var g := Game.new(3)
	g.new_run("RIOT")
	for id in ghosts: g.ghostware.append(id)
	var ls := []
	for k in layers: ls.append({"ice": ids, "reserve": 15})
	g.node = {"id": "SPEC", "kind": "ICE", "name": "SPEC", "layers": ls, "next": [0]}
	g._start_ice_node()
	g.phase = "PLAYER"; g.pending = {}
	return g

func to_hand(g: Game, id: String) -> Dictionary:
	var c: Dictionary = g._new_inst(id)
	g.hand.append(c)
	return c

func records() -> void:
	for id in TEN:
		var r: Dictionary = CardDB.GHOSTWARE[id]
		check(String(r.status.implementation) == "implemented" and r.decisions.has("GHOST-BUILD-001"), "%s: implemented, GHOST-BUILD-001" % id)
		check(CardDB.ghostware_for_sale().has(id), "%s is for sale" % id)

func ram_and_draw() -> void:
	check(game_with(["CAPTCHA"]).ram_total() == 4, "no Ghostware: RAM 4")
	check(game_with(["CAPTCHA"], ["EXPANDED_MEMORY"]).ram_total() == 5, "EXPANDED MEMORY: RAM 5")
	check(game_with(["CAPTCHA"], ["LONG_MEMORY"]).ram_total() == 6, "LONG MEMORY: RAM 6")
	check(game_with(["CAPTCHA"], ["EXPANDED_MEMORY", "LONG_MEMORY"]).ram_total() == 7, "both: RAM 7")
	var g := game_with(["CAPTCHA"], ["BLEEDING_EDGE"])
	check(g.draw_size() == 7, "BLEEDING EDGE: DRAW 7")
	g.cortex = 2
	check(g.draw_size() == 5, "BLEEDING EDGE with 2 CORTEX: DRAW 5")

func bw() -> void:
	var g := game_with(["CAPTCHA"], ["OVERCLOCKED_BUS"], 2)
	check(g.enc.turn == 1 and g.bw == 4, "OVERCLOCKED BUS: 4 BW on the encounter's first turn (%d)" % g.bw)
	g._start_turn()
	check(g.enc.turn == 2 and g.bw == 3, "OVERCLOCKED BUS: 3 BW on turn 2 (%d)" % g.bw)
	g.layer = 1
	g._start_encounter()
	check(g.enc.turn == 1 and g.bw == 4, "OVERCLOCKED BUS: each layer is an encounter, 4 BW again (%d)" % g.bw)
	var m := game_with(["CAPTCHA"], ["BLACK_MIRROR"])
	check(m.bw == 4, "BLACK MIRROR: 4 BW on turn 1")
	m._start_turn()
	check(m.bw == 4, "BLACK MIRROR: 4 BW every turn")
	var both := game_with(["CAPTCHA"], ["BLACK_MIRROR", "OVERCLOCKED_BUS"])
	check(both.bw == 5, "BLACK MIRROR + OVERCLOCKED BUS: 5 BW on turn 1")
	check(game_with(["CAPTCHA"]).bw == 3, "no Ghostware: 3 BW")

func vitae() -> void:
	var g := game_with(["CAPTCHA"])
	g.vitae = 20
	g.add_ghostware("NEURAL_BUFFER")
	check(g.max_vitae == 36 and g.vitae == 26, "NEURAL BUFFER: Max VITAE 36, heal 6 (20 → 26)")
	var full := game_with(["CAPTCHA"])
	full.add_ghostware("NEURAL_BUFFER")
	check(full.max_vitae == 36 and full.vitae == 36, "NEURAL BUFFER at full VITAE: 36 / 36")
	var b := game_with(["CAPTCHA"])
	b.add_ghostware("BLEEDING_EDGE")
	check(b.max_vitae == 22 and b.vitae == 22, "BLEEDING EDGE: Max VITAE 22, VITAE capped (30 → 22)")
	var low := game_with(["CAPTCHA"])
	low.vitae = 10
	low.add_ghostware("BLEEDING_EDGE")
	check(low.max_vitae == 22 and low.vitae == 10, "BLEEDING EDGE: VITAE under the new max is unchanged")
	low.add_ghostware("BLEEDING_EDGE")
	check(low.max_vitae == 22, "a Ghostware is gained once")

func costs() -> void:
	var g := game_with(["CAPTCHA"], ["COLD_STORAGE"])
	var shield := to_hand(g, "PULP_SHIELD")
	var spike := to_hand(g, "ADRENAL_SPIKE")
	check(g.card_cost("PULP_SHIELD", shield.uid) == 1, "COLD STORAGE: an un-CACHED 1-BW card costs 1")
	shield.cached = true; spike.cached = true
	check(g.card_cost("PULP_SHIELD", shield.uid) == 0, "COLD STORAGE: a CACHED 1-BW card costs 0")
	check(g.card_cost("ADRENAL_SPIKE", spike.uid) == 0, "COLD STORAGE: never below 0 BW")
	var l := game_with(["CAPTCHA"], ["LONG_MEMORY"])
	var s1 := to_hand(l, "PULP_SHIELD")
	var z := to_hand(l, "ADRENAL_SPIKE")
	check(l.card_cost("ADRENAL_SPIKE", z.uid) == 1, "LONG MEMORY: a 0-BW first card costs 1")
	check(l.card_cost("PULP_SHIELD", s1.uid) == 2, "LONG MEMORY: a 1-BW first card costs 2")
	l.bw = 10
	check(l.play_card(s1.uid) and l.bw == 8, "LONG MEMORY: the first play pays 2 BW")
	check(l.card_cost("ADRENAL_SPIKE", z.uid) == 0, "LONG MEMORY: the second card costs its printed BW")
	l._start_turn()
	var s2 := to_hand(l, "PULP_SHIELD")
	check(l.card_cost("PULP_SHIELD", s2.uid) == 2, "LONG MEMORY: the next turn's first card costs 1 more again")
	var both := game_with(["CAPTCHA"], ["COLD_STORAGE", "LONG_MEMORY"])
	var c := to_hand(both, "PULP_SHIELD")
	c.cached = true
	check(both.card_cost("PULP_SHIELD", c.uid) == 1, "COLD STORAGE + LONG MEMORY: a CACHED 1-BW first card costs 1")

func first_contact() -> void:
	var g := game_with(["CAPTCHA", "AUTO_RENEW"], ["FIRST_CONTACT"], 2)
	var cap := int(IceDB.def("CAPTCHA").str)
	var auto := int(IceDB.def("AUTO_RENEW").str)
	check(g.ice_str(0) == cap - 2, "FIRST CONTACT: layer 1's leftmost ICE −2 STR (%d → %d)" % [cap, g.ice_str(0)])
	check(g.ice_str(1) == auto, "FIRST CONTACT: the other ICE unchanged")
	g.layer = 1
	g._start_encounter()
	check(g.ice_str(0) == cap and g.ice_str(1) == auto, "FIRST CONTACT: layer 2 is not the first ICE you meet")
	check(game_with(["CAPTCHA"]).ice_str(0) == cap, "no Ghostware: printed STR")

func chaos_engine() -> void:
	var g := game_with(["CAPTCHA"], ["CHAOS_ENGINE"])
	g.bw = 30
	var drawn := []
	for k in 5:
		var id := "BASIC_EXTRACTOR" if k == 3 else "PULP_SHIELD"   # the 4th play is a PROGRAM install
		var c := to_hand(g, id)
		var before := g.hand.size()
		var draw_before := g.draw_pile.size()
		check(g.play_card(c.uid), "play %d (%s)" % [k + 1, id])
		drawn.append(draw_before - g.draw_pile.size())
		if k == 3: check(g.hand.size() == before, "CHAOS ENGINE: the 4th play (a PROGRAM install) draws 1")
	check(drawn == [0, 0, 0, 1, 0], "CHAOS ENGINE: only the 4th card in the turn draws (%s)" % [drawn])
	var none := game_with(["CAPTCHA"])
	none.bw = 30
	var pile := none.draw_pile.size()
	for k in 4: none.play_card(to_hand(none, "PULP_SHIELD").uid)
	check(none.draw_pile.size() == pile, "no Ghostware: no draw")

func black_mirror() -> void:
	var g := game_with(["CAPTCHA"])
	g.trace = 5
	g.add_ghostware("BLACK_MIRROR")
	check(g.trace == 5, "BLACK MIRROR bought mid-run: TRACE unchanged now")
	g.begin_corporation()
	check(g.trace == 10, "BLACK MIRROR: the next corporation starts at 10 TRACE")
	var h := game_with(["CAPTCHA"])
	h.trace = 15
	h.begin_corporation()
	check(h.trace == 0, "no Ghostware: a corporation starts at 0 TRACE (Core Rules §10.4)")

func burnout() -> void:
	var g := game_with(["CAPTCHA"], ["BURNOUT_CHIP"])
	var pick: Dictionary = g._new_inst("SLEDGE")
	g.installed.append({"inst": pick, "boost": 0, "free_used": false})
	check(g.pick_str(g.installed[0]) == int(CardDB.def("SLEDGE").pick.str) + 2, "BURNOUT CHIP: Icepicks +2 STR")
	g.vitae = 30; g.shield = 0
	g.take_pulp(3)
	check(g.vitae == 25, "BURNOUT CHIP: PULP 3 deals 5")
	g.shield = 5
	g.take_pulp(3)
	check(g.vitae == 25 and g.shield == 0, "BURNOUT CHIP: SHIELD blocks the extra 2")
	g.shield = 0
	g.take_pulp(0)
	check(g.vitae == 25, "BURNOUT CHIP: no PULP, no extra")
	var ice: Dictionary = g.enc.ice[0]
	ice["lethal"] = true
	g.acting_ice = ice
	g._apply_effect(g.effect_value(ice, {"k": "PULP", "v": 4}))
	check(g.vitae == 19, "BURNOUT CHIP: a LETHAL ICE's PULP 4 deals 4 + 2 = 6 (DEADLOCK-PAIN-001: no doubling) (%d)" % (25 - g.vitae))
	var two := game_with(["CAPTCHA"], ["BURNOUT_CHIP"])
	two.vitae = 30; two.shield = 0
	two._apply_effect({"k": "PULP", "v": 1}); two._apply_effect({"k": "PULP", "v": 1})
	check(two.vitae == 24, "BURNOUT CHIP: +2 per PULP source (two PULP 1 → 6)")
	check(game_with(["CAPTCHA"]).pulp_taken(3) == 3, "no Ghostware: PULP unchanged")

func uplink() -> void:
	check(CardDB.ghostware_for_sale().size() == 15, "15 Ghostware for sale (3 + the ten + LUCKY STRIKE and MONEY MULE, GHOST-BUILD-002)")
	var g := Game.new(8)
	g.new_run("GENERALIST")
	g.cred = 2000
	var v := UplinkVisit.open(g)
	check(v.ghostware.size() == 3, "an Uplink shelf still holds 3 Ghostware")
	var found := false
	for k in 30:
		var w := UplinkVisit.open(g)
		for i in w.ghostware.size():
			if String(w.ghostware[i].id) == "NEURAL_BUFFER" and not found:
				found = true
				g.vitae = 20
				check(w.buy_ghostware(i) and g.max_vitae == 36 and g.vitae == 26, "bought at the Uplink: NEURAL BUFFER applies at once")
		if found: break
		g.rng.seed = 100 + k
	check(found, "NEURAL BUFFER turns up on an Uplink shelf")
