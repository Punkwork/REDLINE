extends SceneTree
## UPLINK-SPEC-001 and MAP-003f: the Black Market Uplink visit and the generated HALCYON map in the
## engine. Expectations are literals from the approved texts:
##   UPLINK-SPEC-001: stock on entry, seeded, no refresh; 8 unique non-basic cards, exactly 5 COMMON /
##     2 UNCOMMON / 1 RARE, 6 shared / 2 from the Rustler's pool; one uniformly random card at half
##     price; 3 unique CAPS; sold slots stay visible and unavailable; atomic transactions (not enough CRED
##     changes nothing); a card goes to the compiled deck, a CAP to the rack, a full rack needs a
##     confirmed replacement and cancelling changes nothing; no combat turn on entry or exit; exit to map.
##   UPL-008: cards 40 / 60 / 90 CRED. CAPS-TEST-001: common CAPS 20 CRED.
##   Core Rules §8.3 / CLINIC-001: the Clinic removes CORTEX only, 30 CRED per counter, 25% off for 2+,
##     rounded up. No WIPE, no VITAE, no card removal.
##   MAP-003f V5: 16 rows; row 1 ICE; row 16 the BOSS; every route ends at the BOSS.

var passed := 0
var failed := 0

func check(ok: bool, what: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("FAIL: " + what)

func _initialize() -> void:
	stock_rules()
	purchases()
	caps_and_replacement()
	ghostware_purchase()
	clinic()
	entry_and_exit()
	generated_map()
	visibility()
	print("UPLINK + MAP: %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))

func visit(seed := 3, who := "GENERALIST") -> UplinkVisit:
	var g := Game.new(seed)
	g.new_run(who)
	g.cred = 1000
	return UplinkVisit.open(g)

func stock_rules() -> void:
	var prices := {"COMMON": 40, "UNCOMMON": 60, "RARE": 90}
	for sd in 25:
		var v := visit(sd)
		var g := v.game
		check(v.error == "", "seed %d: the shelf stocks (%s)" % [sd, v.error])
		var ids := v.cards.map(func(c): return c.id)
		var uniq := {}
		for id in ids: uniq[id] = true
		var count := {"COMMON": 0, "UNCOMMON": 0, "RARE": 0}
		var own := 0
		var sales := 0
		var price_ok := true
		for c in v.cards:
			var r := String(CardDB.def(c.id).rarity)
			count[r] = int(count.get(r, 0)) + 1
			if CardDB.reward_pool(g.rustler, r).has(c.id) and not CardDB.reward_pool("SHARED", r).has(c.id): own += 1
			if c.sale:
				sales += 1
				if int(c.price) != int(round(prices[r] / 2.0)): price_ok = false
			elif int(c.price) != prices[r]: price_ok = false
		check(ids.size() == 8 and uniq.size() == 8, "seed %d: 8 unique cards" % sd)
		check(count == {"COMMON": 5, "UNCOMMON": 2, "RARE": 1}, "seed %d: exactly 5 / 2 / 1 (%s)" % [sd, count])
		check(own == 2, "seed %d: 2 from the Rustler's pool, 6 shared (%d)" % [sd, own])
		check(sales == 1 and price_ok, "seed %d: one card at half price, the rest at 40 / 60 / 90" % sd)
		check(ids.all(func(id): return not CardDB.def(id).rarity == "STARTER" and CardDB.design_status(id) in ["approved", "playtest"]), "seed %d: no starter, basic, pending or experimental card" % sd)
		check(v.caps.size() == 3 and v.caps.map(func(c): return c.id).filter(func(x): return true).size() == 3, "seed %d: 3 CAPS" % sd)
		var cu := {}
		for c in v.caps: cu[c.id] = true
		# CAPS-002: the shelf rolls rarity 60/30/10; prices by rarity (UPL-002: 20 / 35 / 55).
		check(cu.size() == 3 and v.caps.all(func(c): return int(c.price) == {"COMMON": 20, "UNCOMMON": 35, "RARE": 55}[String(CardDB.CAPS[c.id].rarity)]), "seed %d: 3 unique CAPS at their rarity's price" % sd)
		var gw := v.ghostware.map(func(x): return String(x.id))
		check(gw.size() == mini(3, CardDB.ghostware_for_sale().size()) and gw.all(func(id): return CardDB.ghostware_for_sale().has(id)), "seed %d: up to 3 Ghostware for sale (CSA-07, P5-008)" % sd)
		check(v.ghostware.all(func(x): return int(x.price) == (75 if CardDB.GHOSTWARE[x.id].has("drawback") else 100)), "seed %d: Ghostware 100 CRED, 75 with a drawback (P5-008)" % sd)
	# Seeded: the same run seed, the same stock.
	check(visit(7).cards == visit(7).cards, "the same seed stocks the same shelf")
	check(visit(7).cards != visit(8).cards, "a different seed stocks a different shelf")
	# Developer-only override.
	UplinkVisit.override = ["REPRISE", "SALVAGE"]
	var o := visit(1)
	check(o.cards.map(func(c): return c.id) == ["REPRISE", "SALVAGE"], "the developer override stocks exactly the listed cards")
	UplinkVisit.override = []

func purchases() -> void:
	var v := visit(4)
	var g := v.game
	var deck := g.run_deck.size()
	var i := 0
	g.cred = int(v.cards[i].price) - 1
	check(not v.buy_card(i) and g.cred == int(v.cards[i].price) - 1 and g.run_deck.size() == deck and not v.cards[i].sold, "not enough CRED: nothing changes")
	g.cred = 500
	check(v.buy_card(i), "a card can be bought")
	check(g.cred == 500 - int(v.cards[i].price), "CRED goes down by the price")
	check(g.run_deck.size() == deck + 1 and String(g.run_deck[-1].id) == String(v.cards[i].id), "the card joins the compiled deck")
	check(v.cards.size() == 8 and v.cards[i].sold, "the sold slot stays on the shelf, marked sold")
	check(not v.buy_card(i), "a sold slot can't be bought again")

func caps_and_replacement() -> void:
	var v := visit(5)
	var g := v.game
	g.cred = 500
	for k in 3:
		g.caps.append({"uid": g.next_uid, "id": "BULWARK"})
		g.next_uid += 1
	var before := g.caps.duplicate(true)
	check(v.cap_needs_replacement() and not v.buy_cap(0), "full CAP rack: no purchase without choosing a CAP to replace")
	check(g.caps == before and g.cred == 500 and not v.caps[0].sold, "cancelling the replacement changes nothing")
	var old := int(g.caps[1].uid)
	check(v.buy_cap(0, old), "buy with a replacement")
	check(g.caps.size() == 3 and not g.caps.any(func(c): return int(c.uid) == old) and String(g.caps[-1].id) == String(v.caps[0].id), "the chosen CAP is replaced by the new one")
	check(g.cred == 500 - int(v.caps[0].price) and v.caps[0].sold, "the CAP's price paid (%d); the CAP slot is sold" % int(v.caps[0].price))   # CAPS-002: price by rarity
	var w := visit(6)
	w.game.cred = 100
	check(w.buy_cap(1) and w.game.caps.size() == 1, "with a free slot the CAP goes straight to the rack")

func ghostware_purchase() -> void:
	var v := visit(11)
	var g := v.game
	check(not v.ghostware.is_empty(), "Ghostware on the shelf")
	var id := String(v.ghostware[0].id)
	g.cred = int(v.ghostware[0].price) - 1
	check(not v.buy_ghostware(0) and not g.ghostware.has(id), "not enough CRED: nothing changes")
	g.cred = 300
	var price := int(v.ghostware[0].price)
	check(v.buy_ghostware(0) and g.ghostware.has(id) and g.cred == 300 - price and v.ghostware[0].sold, "bought: permanent for the run, CRED paid, slot sold")
	var w := UplinkVisit.open(g)
	check(not w.ghostware.any(func(x): return String(x.id) == id), "an owned Ghostware isn't offered again")
	check(not CardDB.ghostware_for_sale().any(func(x): return String(CardDB.GHOSTWARE[x].set) in ["ORIGIN", "HALCYON", "IRONWATCH", "LUCIDA"]), "ORIGINs and corporation sets are never sold")
	check(CardDB.GHOSTWARE.size() == 41, "41 Ghostware records (20 general incl. DEAD MAN'S POCKET, 4 reserve, 4 synergy, 3 + 3 + 3 corporation, 4 ORIGIN)")

func clinic() -> void:
	var v := visit(2)
	var g := v.game
	check(v.clinic_price(1) == 30 and v.clinic_price(2) == 45 and v.clinic_price(3) == 68, "Clinic: 30 per counter; 2+ counters 25% off, rounded up (30, 45, 68)")
	g.cortex = 3
	g.cred = 44
	check(not v.clinic(2) and g.cortex == 3 and g.cred == 44, "not enough CRED: nothing changes")
	g.cred = 100
	check(v.clinic(2) and g.cortex == 1 and g.cred == 55, "remove 2 CORTEX for 45 CRED")
	check(not v.clinic(2), "can't remove more CORTEX than you have")
	check(UplinkContract.offers("CLINIC") and not UplinkContract.offers("WIPE") and not UplinkContract.offers("VITAE"), "Core Rules §8.3: Clinic yes; no WIPE, no VITAE")

func entry_and_exit() -> void:
	var g := Game.new(9)
	g.new_run("GENERALIST")
	g.use_generated_map(0)
	var r := -1
	var col := -1
	for ri in g.map_rows.size():
		for i in g.map_rows[ri].size():
			if r < 0 and g.map_rows[ri][i].kind == "UPLINK":
				r = ri; col = i
	check(r > 0, "the generated map has an Uplink")
	g.row = r - 1
	g.available = [col]
	g.phase = "MAP"
	var deck := g.run_deck.size()
	g.enter_node(col)
	check(g.phase == "UPLINK" and g.uplink != null and g.enc.is_empty(), "entering an Uplink opens the visit; no combat turn")
	check(g.run_deck.size() == deck and g.hand.is_empty() and g.draw_pile.is_empty(), "no draw or reshuffle on entry")
	g.cred = 200
	g.uplink.buy_card(0)
	var bought := String(g.run_deck[-1].id)
	g.leave_uplink()
	check(g.phase == "MAP" and g.row == r and g.uplink == null, "leaving goes back to the map, one row on")
	check(g.run_deck.any(func(c): return String(c.id) == bought), "the bought card stays in the deck after leaving")

func generated_map() -> void:
	var g := Game.new(1)
	g.new_run("GENERALIST")
	g.use_generated_map(3)
	check(g.map_rows.size() == 16, "16 rows (MAP-003f)")
	# OPEN-003 (designer 2026-12-01): row 1 has 2 or 3 starting points: the Rustler's own start, COOKIE BANNER and, with
	# three, another Rustler's start. All are open at the start of a run.
	var names: Array = g.map_rows[0].map(func(n): return String(n.name))
	check(g.map_rows[0].size() in [2, 3] and g.map_rows[0].all(func(n): return n.kind == "ICE" and n.get("opening", false)), "row 1: 2 or 3 starting points (%s)" % [names])
	check(names.has("WELCOME MAT") and names.has("COOKIE BANNER"), "row 1 offers the Generalist's own start and COOKIE BANNER (%s)" % [names])
	check(g.available == range(g.map_rows[0].size()), "every starting point can be chosen")
	for who in [["GENERALIST", "WELCOME MAT"], ["ECHO", "PORCH LIGHT"], ["RIOT", "GARDEN GATE"]]:
		var mine := 0
		var thirds_ok := true
		var same := true
		for k in 20:
			var s := Game.new(5 + k); s.new_run(who[0]); s.use_generated_map(k)
			var ns: Array = s.map_rows[0].map(func(n): return String(n.name))
			if ns.has(who[1]) and ns.has("COOKIE BANNER"): mine += 1
			if ns.size() == 3 and not ns.any(func(x): return x != who[1] and x != "COOKIE BANNER" and x in ["WELCOME MAT", "PORCH LIGHT", "GARDEN GATE"]): thirds_ok = false
			var s2 := Game.new(99 + k); s2.new_run(who[0]); s2.use_generated_map(k)
			if s2.map_rows[0].map(func(n): return String(n.name)) != ns: same = false
		check(mine == 20, "%s: its own start and COOKIE BANNER on every map (%d / 20)" % [who[0], mine])
		check(thirds_ok, "%s: a third start is another Rustler's" % who[0])
		check(same, "%s: a map offers the same starts in the same places on every run" % who[0])
	check(g.map_rows[15].size() == 1 and g.map_rows[15][0].get("central", false), "row 16: the BOSS, the central Node")
	var bad := []
	for ri in 15:
		for n in g.map_rows[ri]:
			for j in n.next:
				if j < 0 or j >= g.map_rows[ri + 1].size(): bad.append(n.id)
			if n.next.is_empty(): bad.append(n.id + " (dead end)")
	check(bad.is_empty(), "every Node links forward (%s)" % [bad])
	check(g.map_rows.all(func(row): return row.all(func(n): return n.kind != "ICE" or not n.layers.is_empty())), "every ICE Node has an encounter")
	# Layers (designer 2026-11-28): row 9's ICE Nodes have 2 layers (none since MAP-005: row 9 is the Sentry alone), the BOSS 1 (HEARTH-001), rows 1–8 one;
	# rows 10–15 are Tier 2 Nodes with 1–2 layers (PACE-008, MAP-TIER-001).
	var two := 0
	var wrong := []
	for ri in g.map_rows.size():
		for n in g.map_rows[ri]:
			if n.kind != "ICE": continue
			var want := 1 if n.get("central", false) else (1 if n.get("miniboss", false) else (2 if ri == 8 else 1))   # MEMORY-LANE-001: the Mini-Boss is one encounter
			if ri >= 9 and ri <= 14: want = clampi(n.layers.size(), 1, 2)
			# PLAYTEST-ICE-001: rows 2–8 ordinary ICE Nodes deal 1 or 2 layers too.
			if ri >= 1 and ri <= 7 and not n.get("miniboss", false) and g.playtest_ice: want = clampi(n.layers.size(), 1, 2)
			if n.layers.size() != want: wrong.append(n.id)
			if n.layers.size() == 2: two += 1
	check(wrong.is_empty() and two >= 1 and g.map_rows[15][0].layers.size() == 1, "at least one 2-layer Node and the one-layer BOSS, THE HEARTH (HEARTH-001) (%s)" % [wrong])
	# DEAD DROP, CONSOLE LAB, SIGNAL: their room, then back to the map.
	var room_at := []
	for ri in g.map_rows.size():
		for i in g.map_rows[ri].size():
			if room_at.is_empty() and g.map_rows[ri][i].get("unbuilt", false): room_at = [ri, i]
	g.row = room_at[0] - 1; g.available = [room_at[1]]; g.phase = "MAP"
	g.enter_node(room_at[1])
	check(g.phase == "NODE_ROOM", "an unbuilt Node opens its room")
	g.leave_room()
	check(g.phase == "MAP" and g.row == room_at[0], "leaving the room goes back to the map")
	# Walk a route: unbuilt Nodes pass through, Uplinks open and close, ICE Nodes start encounters.
	g.row = -1
	g.available = [0]
	g.phase = "MAP"
	var kinds := {}
	var guard := 0
	while g.phase == "MAP" and guard < 40:
		guard += 1
		var idx: int = g.available[0]
		var n: Dictionary = g.map_rows[g.row + 1][idx]
		kinds[n.kind] = true
		g.enter_node(idx)
		match g.phase:
			"UPLINK": g.leave_uplink()
			"SAFEHOUSE": g.safehouse_heal()
			"NODE_ROOM": g.leave_room()
			"MAP": pass
			_:
				# An ICE encounter: finish it as a clear (the encounter itself is covered elsewhere).
				if g.phase == "READY_RIG": g.skip_ready_rig()
				g._end_ice_node()
				g._complete_map_step()
	check(g.phase == "SLICE_DONE", "a full route reaches the end of the map (%s)" % g.phase)
	check(kinds.has("ICE"), "the route met ICE Nodes")

## MAP-003a (Core Rules §10.1): "the map always shows the next row's icons. Extracting every CRED from a Node
## reveals fuller paths 3 Nodes ahead." Expectations are computed here from the map's links.
func ahead(g: Game, r: int, i: int, steps: int) -> Dictionary:
	var out := {}
	var front := [i]
	for s in steps:
		if r + s + 1 >= g.map_rows.size(): break
		var nxt := []
		for k in front:
			for j in g.map_rows[r + s][k].next:
				if not nxt.has(j): nxt.append(j)
				out[String(g.map_rows[r + s + 1][j].id)] = true
		front = nxt
	return out

func shown(g: Game) -> Dictionary:
	var out := {}
	for r in g.map_rows.size():
		for i in g.map_rows[r].size():
			if g.map_visible(r, i): out[String(g.map_rows[r][i].id)] = true
	return out

func visibility() -> void:
	var g := Game.new(4)
	g.new_run("ECHO")
	g.use_generated_map(6)
	var start := shown(g)
	var always := {String(g.map_rows[15][0].id): true}
	for n in g.map_rows[0]: always[String(n.id)] = true   # OPEN-003: every starting point on row 1
	check(start == always, "a new run shows row 1 and the BOSS only (MAP-UI-004, designer 2026-11-30)")
	var mb := Game.new(4)
	mb.new_run("ECHO")
	for k in 20:
		mb.use_generated_map(k)
		for i in mb.map_rows[8].size():
			if mb.map_rows[8][i].get("miniboss", false): check(not mb.map_visible(8, i), "map %d: the Mini-Boss is hidden until revealed (MAP-UI-004)" % k)
		check(not mb.map_visible(9, 0), "map %d: the EASTER EGG is hidden until revealed (MAP-UI-004)" % k)
		check(mb.map_visible(15, 0), "map %d: the BOSS is always shown" % k)
	# Enter the Opening Node and leave its reserve: nothing ahead is revealed.
	g.enter_node(0)
	check(not g.enc.is_empty() and int(g.enc.reserve) > 1, "the Opening Node's encounter has a reserve")
	g.extract(1)
	check(g.revealed.is_empty(), "part of the reserve reveals nothing")
	g.extract(999)
	var want := ahead(g, 0, 0, 3)
	check(g.revealed == want and not want.is_empty(), "every CRED extracted: every Node within 3 steps is revealed (%d)" % want.size())
	var far := false
	for r in range(4, 15):
		for n in g.map_rows[r]: far = far or g.revealed.has(String(n.id))
	check(not far, "nothing more than 3 Nodes ahead is revealed")
	# A 2-layer Node: draining one layer is not every CRED. MAP-005: row 9 is the Sentry alone, so the 2-layer Node is
	# a Tier 2 Node in rows 11–15 (was row 9's ordinary ICE Nodes).
	var h := Game.new(4)
	h.new_run("ECHO")
	var at := -1
	var at_row := -1
	for k in 20:
		if at >= 0: break
		h.use_generated_map(k)
		for ri in range(10, 15):
			for i in h.map_rows[ri].size():
				if at < 0 and h.map_rows[ri][i].kind == "ICE" and h.map_rows[ri][i].layers.size() == 2: at = i; at_row = ri
	if at >= 0:
		h.row = at_row - 1; h.available = [at]; h.enter_node(at)
		check(not h.enc.is_empty(), "in the 2-layer encounter (row %d)" % (at_row + 1))
		h.extract(999)
		check(h.revealed.is_empty(), "a 2-layer Node: one drained layer reveals nothing")
		h.enc.reserve = 20; h.extract(999)
		check(h.revealed == ahead(h, at_row, at, 3), "both layers drained: the route is revealed 3 Nodes ahead")
	else:
		check(false, "a generated map has a 2-layer ICE Node in rows 11–15")
	# Revealed Nodes stay revealed on the map; a new run clears them.
	check(want.keys().all(func(id): return shown(g).has(id)), "revealed Nodes are shown on the map")
	g.new_run("ECHO")
	check(g.revealed.is_empty(), "a new run clears revealed Nodes")

