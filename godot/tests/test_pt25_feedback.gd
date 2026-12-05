extends SceneTree
## PT25-FB-001 (designer, Playtest 25 notes, 2026-12-05): the build tag, menus above the hand, no LETHAL text,
## PULP = STR with a floor of 2 (PULP-STR-002), VOID subroutines face up on the Rustler's turn, recharge included (VOID-003),
## JACK OUT not on a Node's last layer (JACKOUT-LAST-001), a full Uplink shelf for every Rustler
## (UPLINK-FILL-001), and hover panels closed when the screen changes.

var passed := 0
var failed := 0

func check(ok: bool, what: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("FAIL: " + what)

func _initialize() -> void:
	call_deferred("run")

func frames(n := 3) -> void:
	for i in n: await process_frame

func fight(ids: Array, layers := 1, who := "RIOT") -> Game:
	var g := Game.new(7)
	g.new_run(who)
	var ls := []
	for k in layers: ls.append({"ice": ids, "reserve": 20})
	g.node = {"id": "SPEC", "kind": "ICE", "name": "SPEC", "layers": ls, "next": [0]}
	g._start_ice_node()
	g.bw = 30; g.vitae = 30; g.max_vitae = 30; g.shield = 0; g.phase = "PLAYER"; g.pending = {}
	return g

func run() -> void:
	# (1) Build tag: version and commit, copyable.
	var id := preload("res://scripts/ui/main.gd").build_id()
	check(id.begins_with("PANOPTICON ") and id.contains(str(ProjectSettings.get_setting("application/config/version"))) and id.contains(" · "), "(1) build id names the version and commit (%s)" % id)

	# (4) PULP-STR-002 (designer: "an ice at 0 strength would still do 2 pulp"): PULP = STR, never below 2.
	var p := fight(["PZ01_FORTRESS"])
	var pulp := func(g: Game) -> int: return int(g.effect_value(g.enc.ice[0], IceDB.def("PZ01_FORTRESS").subs[0][0]).v)
	check(pulp.call(p) == p.ice_str(0), "(4) PULP = STR above the floor (%d at STR %d)" % [pulp.call(p), p.ice_str(0)])
	p.reduce_ice_str(0, p.ice_str(0) - 1)
	check(p.ice_str(0) == 1 and pulp.call(p) == 2, "(4) at 1 STR it deals 2 (%d)" % pulp.call(p))
	p.reduce_ice_str(0, 50)
	check(p.ice_str(0) == 0 and pulp.call(p) == 2, "(4) at 0 STR it still deals 2 (%d)" % pulp.call(p))
	check(VisibleStateAdapter.effect_rule({"k": "PULP", "v": 2, "pulp_mode": "STR"}).contains("minimum 2"), "(4) the key's rule says minimum 2")

	# (6, 7, 9) VOID-003: what a VOID fires next is face up on the Rustler's turn, through a recharge too.
	var v := fight(["BABY_MONITOR"])   # VOID, 3 subroutines, recharges every 2nd response
	var ice: Dictionary = v.enc.ice[0]
	check(ice.seen == [true, false, false], "(9) turn 1: only the first subroutine is up (VOID-002)")
	v._do_break(0, 0)
	v.end_turn()
	check(v.phase == "PLAYER" and v.enc.turn == 2, "(6) the response ran; Rustler turn 2")
	check(bool(ice.seen[1]) and not bool(ice.seen[2]), "(9) turn 2: the subroutine the next response fires is face up before it fires")
	check(v.hidden_count(0) == 1 and v.response_preview().all(func(st): return not st.hidden), "(9) the response preview shows no hidden firing")
	v._do_break(0, 1)
	check(bool(ice.broken[1]), "(6) the newly revealed subroutine can be broken on that turn")
	v.end_turn()   # BABY MONITOR's 2nd response is a recharge
	check(v.phase == "PLAYER" and bool(ice.seen[2]), "(6) after a recharge response the next subroutine is face up too")
	check(not v.log.any(func(l): return String(l).contains("turns LETHAL")), "(3) no LETHAL line in the log")

	# A Black ICE that has just joined keeps its TRACE-002 setup: face down until it sets up.
	var b := fight(["BABY_MONITOR"])
	b._add_black_ice()
	b._mark_seen()
	check(not bool(b.enc.ice[0].seen[0]), "(9) Black ICE joining stays face down until it sets up (TRACE-002)")

	# (8) JACKOUT-LAST-001: not on a Node's last layer; allowed on an earlier one.
	var j := fight(["BABY_MONITOR"], 1)
	check(j.cap_blocked("JACK_OUT") == "not on a Node's last layer.", "(8) one-layer Node: JACK OUT blocked")
	var j2 := fight(["BABY_MONITOR"], 2)
	check(j2.cap_blocked("JACK_OUT") == "", "(8) layer 1 of 2: JACK OUT allowed")
	j2.layer = 1
	check(j2.cap_blocked("JACK_OUT") != "", "(8) layer 2 of 2: JACK OUT blocked")
	check(String(CardDB.CAPS.JACK_OUT.text).contains("last layer"), "(8) the CAP's text says so")

	# (10) UPLINK-FILL-001: every Rustler gets a full 8-card shelf.
	for who in ["GENERALIST", "ECHO", "RIOT"]:
		for sd in [1, 2, 3, 4, 5]:
			var g := Game.new(sd); g.new_run(who)
			var up := UplinkVisit.open(g)
			var rar := {}
			for c in up.cards:
				# A Rustler's pool_extra card (ECHO's SLOW DRIP) is stocked at its pool rarity.
				var r := String(CardDB.POOL_EXTRA.get(who, {}).get(c.id, CardDB.def(c.id).rarity))
				rar[r] = int(rar.get(r, 0)) + 1
			var unique := {}
			for c in up.cards: unique[c.id] = true
			check(up.error == "" and up.cards.size() == 8 and unique.size() == 8 and rar.get("COMMON", 0) == 5 and rar.get("UNCOMMON", 0) == 2 and rar.get("RARE", 0) == 1,
				"(10) %s seed %d: 8 unique cards, 5/2/1 (%s)" % [who, sd, rar])
		var g2 := Game.new(9); g2.new_run(who)
		var short := not UplinkContract.stock_shortfalls(who).is_empty()
		check((UplinkVisit.open(g2).filled_from_shared > 0) == short, "(10) %s: shared fill only when its own pool is short" % who)

	# (2) and (3) on the encounter screen; (5, 11) hover panels close with their screen.
	root.size = Vector2i(1920, 1080)
	var app: Control = preload("res://scripts/ui/main.gd").new()
	app.size = Vector2(1600, 900)
	root.add_child(app); await frames()
	check(app.build_tag != null and app.build_tag.visible and app.build_tag.text.begins_with("BUILD "), "(1) the BUILD tag is on screen")
	app._start_as("GENERALIST"); await frames()
	app.card_inspector.show_info("", "TASER", ["STR 2."], Rect2(100, 100, 50, 50))
	app.card_inspector.advance(1.0)
	check(app.card_inspector.visible, "(5) a hover panel is open")
	var to: String = "SAFEHOUSE" if app.g.phase != "SAFEHOUSE" else "MAP"
	app.g.phase = to; app.refresh(); await frames()
	check(not app.legacy_widgets.has(app.card_inspector) and not app.legacy_widgets.has(app.build_tag), "(5, 11) the hover panel and BUILD tag aren't legacy widgets")
	app.refresh(); await frames()
	check(not app.card_inspector.visible, "(5, 11) a later refresh doesn't show the closed panel again")
	app.g.phase = "PLAYER" if not app.g.enc.is_empty() else "MAP"; app.refresh(); await frames()
	check(app.build_tag.visible, "(1) the BUILD tag stays on every screen")
	check(not app.card_inspector.visible, "(5, 11) a phase change closes it (%s)" % to)
	app.queue_free(); await frames()

	var sb := IceEncounterSandbox.new()
	root.add_child(sb); await frames()
	sb.start(5); await frames()
	var hand_max := 0
	for c in sb.find_children("*", "CardView", true, false): hand_max = maxi(hand_max, (c as CanvasItem).z_index)
	check(sb.pile_view.z_index > 100 and sb.choice.z_index > 100, "(2) the pile viewer (%d) and choice menu (%d) draw above a raised hand card (100)" % [sb.pile_view.z_index, sb.choice.z_index])
	check(sb.pile_view.z_index < sb.inspector.z_index and sb.choice.z_index < sb.inspector.z_index, "(2) both stay under the hover inspector")
	var lethal_ice: Dictionary = sb.game.enc.ice[0]
	lethal_ice["lethal"] = true; sb.refresh(); await frames()
	check(sb.lane.find_children("LethalLens", "LethalLens", true, false).all(func(l): return not (l as LethalLens).active and not (l as CanvasItem).visible), "(3) no LETHAL lens or text on a LETHAL ICE")
	sb.queue_free(); await frames()

	print("PT25 FEEDBACK: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
