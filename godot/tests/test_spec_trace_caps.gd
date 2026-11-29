extends SceneTree
## TRACE-002 and CAPS-002 spec test (designer 2026-11-29). Expectations are literals from the designer's decisions:
##   TRACE-002: no TRACE strikes. When TRACE reaches 40 during an encounter, a TRACER goes into the draw pile and TRACE is
##   set to 20. TRACER: Bloatware, DEAD CODE (can't be played), PERSISTENT (can't be BURNED; can be discarded). If it's in
##   your hand at the end of your turn: +3 TRACE (each), and Black ICE joins the encounter if there is none; not after a
##   BREACH. On the Corporation turn the Black ICE sets up: it reveals its first subroutine (reveal only, nothing fires),
##   which fires from the next Corporation turn. No LOCKDOWN: leaving a Node early is always allowed.
##   CAPS-002: the seven remaining CAPS (UPL-002): JACK OUT (UPL-003 limits minus LOCKDOWN), REFRESH, MEMORY SPIKE,
##   STABILIZER, ZERO-DAY, SYSTEM RESTORE, NEW IDENTITY (TRACE 0, every TRACER removed). A CAP given as a reward is random,
##   rarity always weighted 60/30/10; a full ICE Node clear gives one (Core Rules §9.3); with the rack full the Rustler
##   picks one to replace or leaves it. The Uplink CAP shelf rolls rarity 60/30/10 too.

var passed := 0
var failed := 0

func check(ok: bool, what: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("FAIL: " + what)

func _initialize() -> void:
	no_strikes()
	overload()
	tracer_card()
	tracer_end_of_turn()
	black_ice_setup()
	no_lockdown()
	caps_data()
	caps_effects()
	jack_out()
	weighted()
	completion_cap()
	full_rack()
	breach_drop()
	print("SPEC TRACE + CAPS: %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))

func fight(seed := 11) -> Game:
	var g := Game.new(seed)
	g.new_run("RIOT")
	g.node = {"id": "T", "kind": "ICE", "name": "TEST", "layers": [{"ice": ["COOKIE_WALL"], "reserve": 15}, {"ice": ["DOORBELL_CAM"], "reserve": 15}], "next": [0]}
	g._start_ice_node()
	g.phase = "PLAYER"; g.pending = {}
	g.vitae = 999; g.max_vitae = 999
	return g

func tracers(g: Game) -> int:
	return (g.hand + g.draw_pile + g.discard).filter(func(c): return c.id == "TRACER").size()

func black(g: Game) -> int:
	return g.enc.ice.filter(func(x): return bool(g.ice_definition(x).get("black", false))).size()

func no_strikes() -> void:
	var g := Game.new(1)
	for prop in ["strikes", "lockdown", "pending_black", "strikes_by_corp"]:
		check(not prop in g, "Game has no '%s' any more" % prop)

func overload() -> void:
	var g := fight()
	g.trace = 38
	g.add_trace(5, false)
	check(g.trace == 20 and tracers(g) == 1, "TRACE reaching 40: a TRACER goes into the draw pile and TRACE is set to 20 (%d, %d)" % [g.trace, tracers(g)])
	check(g.draw_pile.any(func(c): return c.id == "TRACER"), "the TRACER is in the draw pile")
	check(g.events.any(func(e): return e.t == "EV-14"), "the TRACER-added event fires (EV-14)")
	check(black(g) == 0, "an overload alone brings no Black ICE")
	g.trace = 39
	g.add_trace(1, false)
	check(g.trace == 20 and tracers(g) == 2, "every overload adds another TRACER")
	# Outside an encounter TRACE waits at 40 and overloads as the next encounter starts.
	var h := Game.new(2); h.new_run("RIOT")
	h.trace = 39; h.add_trace(4, false)
	check(h.trace == 40 and tracers(h) == 0, "outside an encounter TRACE stops at 40")

func tracer_card() -> void:
	var d := CardDB.def("TRACER")
	check(d.type == "BLOATWARE" and d.get("unplayable", false) and CardDB.persistent("TRACER"), "TRACER: Bloatware, DEAD CODE, PERSISTENT")
	check(String(d.text) == "DEAD CODE. PERSISTENT. If TRACER is in your hand at the end of your turn: +3 TRACE, and Black ICE joins the encounter if there is none.", "TRACER text")
	check(String(CardDB.def("MEMORY").text).begins_with("DEAD CODE."), "MEMORY is DEAD CODE too")
	var g := fight()
	var t: Dictionary = g._new_inst("TRACER"); g.hand.append(t)
	var other: Dictionary = g._new_inst("PULP_SHIELD"); g.hand.append(other)
	check(not g.can_play(t.uid).ok, "TRACER can't be played")
	# GARBAGE COLLECT and UNINSTALLER can't BURN it.
	var gc: Dictionary = g._new_inst("GARBAGE_COLLECT"); g.hand.append(gc); g.bw = 9
	g.play_card(gc.uid)
	check(g.phase == "CHOICE" and not g.pending.options.has(t.uid), "GARBAGE COLLECT can't BURN a TRACER")
	g.pending = {}; g.phase = "PLAYER"
	var un: Dictionary = g._new_inst("UNINSTALLER"); g.hand.append(un); g.bw = 9
	g.play_card(un.uid)
	check(not (g.phase == "CHOICE" and g.pending.get("options", []).has(t.uid)), "UNINSTALLER can't BURN a TRACER")
	g.pending = {}; g.phase = "PLAYER"
	# It can be discarded.
	g.enc.pending_discard = 1
	g.pending = {"kind": "discard", "n": 1}; g.phase = "CHOICE"
	g.choose(t.uid)
	check(g.discard.has(t), "TRACER can be discarded")

func tracer_end_of_turn() -> void:
	var g := fight()
	g.trace = 0
	g.hand.append(g._new_inst("TRACER")); g.hand.append(g._new_inst("TRACER"))
	g._end_turn_effects()
	check(g.trace >= 6, "two TRACERs in hand: +3 TRACE each (TRACE %d; RIOT has no reduction)" % g.trace)
	check(black(g) == 1 and g.enc.ice[0].id == "HOUSE_CALL", "Black ICE joins on the left")
	# Not after a BREACH; never a second Black ICE.
	var h := fight()
	h.enc.breached = true
	h.hand.append(h._new_inst("TRACER"))
	h._end_turn_effects()
	check(black(h) == 0, "after a BREACH no Black ICE joins")
	var k := fight()
	k._add_black_ice()
	k.phase = "PLAYER"
	k.hand.append(k._new_inst("TRACER"))
	k._end_turn_effects()
	check(black(k) == 1, "only one Black ICE")

func black_ice_setup() -> void:
	var g := fight()
	var v0 := g.vitae
	g.hand.append(g._new_inst("TRACER"))
	g.shield = 0
	g._end_turn_effects()   # Black ICE joins, then the Corporation Response runs (headless)
	var b: Dictionary = g.enc.ice[0]
	check(b.id == "HOUSE_CALL" and b.seen[0] and not b.seen[1], "setup turn: Black ICE reveals its first subroutine only")
	check(not b.has("setup") and int(b.responses) == 0, "setup isn't one of its VOID steps")
	check(not g.log.any(func(l): return l.begins_with("HOUSE CALL") and l.contains("PULP")), "nothing of the Black ICE fired on its setup turn")
	check(g.active_subs(0) == [0], "after setup its first subroutine is active")

func no_lockdown() -> void:
	var g := fight()
	g.trace = 39
	for n in 6: g.add_trace(5, false)
	g._do_break(0, 2)   # COOKIE WALL's DEADLOCK
	check(g.enc.breached, "layer 1 BREACHED")
	g.end_turn()
	check(g.phase == "DEEPER", "after many overloads the Rustler can still choose to leave early (no LOCKDOWN)")
	g.leave_node()
	check(g.phase != "DEEPER", "leaving early works")

func caps_data() -> void:
	var want := {"JACK_OUT": ["UNCOMMON", 35], "REFRESH": ["UNCOMMON", 35], "MEMORY_SPIKE": ["UNCOMMON", 35], "STABILIZER": ["UNCOMMON", 35],
		"ZERO_DAY": ["RARE", 55], "SYSTEM_RESTORE": ["RARE", 55], "NEW_IDENTITY": ["RARE", 55]}
	for id in want:
		var c: Dictionary = CardDB.CAPS.get(id, {})
		check(not c.is_empty() and String(c.rarity) == want[id][0] and int(c.price) == want[id][1] and String(c.status.implementation) == "implemented", "%s: %s, %d CRED, implemented" % [id, want[id][0], want[id][1]])
	check(CardDB.CAPS.size() == 12, "twelve CAPS")
	check(String(CardDB.CAPS.NEW_IDENTITY.text) == "Set TRACE to 0 and remove every TRACER from your hand, draw pile and discard pile.", "NEW IDENTITY's new text")
	check(bool(CardDB.CAPS.ZERO_DAY.get("target", false)), "ZERO-DAY is aimed at an ICE")

func cap(g: Game, id: String) -> int:
	var uid := g.next_uid; g.next_uid += 1
	g.caps.append({"uid": uid, "id": id})
	return uid

func caps_effects() -> void:
	var g := fight()
	g.hand.clear()
	for id in ["PULP_SHIELD", "PROBE", "SPAM"]: g.hand.append(g._new_inst(id))
	var before_draw := g.draw_pile.size()
	check(g.use_cap(cap(g, "REFRESH")) and g.hand.size() == 5 and g.draw_pile.size() == before_draw - 5, "REFRESH: discard the hand, draw 5")
	var ram := g.ram_total()
	check(g.use_cap(cap(g, "MEMORY_SPIKE")) and g.ram_total() == ram + 2, "MEMORY SPIKE: +2 RAM")
	var cx := g.cortex
	check(g.use_cap(cap(g, "STABILIZER")), "STABILIZER injects")
	g.add_cortex(2)
	check(g.cortex == cx, "STABILIZER: no CORTEX this encounter")
	g.hand.append(g._new_inst("SPAM")); g.draw_pile.append(g._new_inst("SPAM")); g.discard.append(g._new_inst("TRACER"))
	check(g.use_cap(cap(g, "SYSTEM_RESTORE")), "SYSTEM RESTORE injects")
	check(not (g.hand + g.draw_pile + g.discard).any(func(c): return String(CardDB.def(c.id).type) == "BLOATWARE"), "SYSTEM RESTORE: no Bloatware left in hand, draw or discard")
	g.trace = 33
	g.hand.append(g._new_inst("TRACER")); g.draw_pile.append(g._new_inst("TRACER")); g.discard.append(g._new_inst("TRACER"))
	check(g.use_cap(cap(g, "NEW_IDENTITY")) and g.trace == 0 and tracers(g) == 0, "NEW IDENTITY: TRACE 0, every TRACER removed")
	# ZERO-DAY: COOKIE WALL (FORTRESS, STR 9) with no Icepick installed.
	g.installed.clear()
	var zd := cap(g, "ZERO_DAY")
	check(g.use_cap(zd, 0) and g.phase == "CHOICE" and g.pending.kind == "card_break", "ZERO-DAY: choose a subroutine on that ICE")
	g.choose_sub(0, 2)
	check(g.enc.ice[0].broken[2] and g.enc.breached, "ZERO-DAY breaks it, ignoring type and STR (the DEADLOCK: BREACH)")
	# MEMORY SPIKE ends with the Node.
	g._end_ice_node()
	check(g.ram_total() == ram, "MEMORY SPIKE's RAM ends with the Node")

func jack_out() -> void:
	var g := fight()
	g.trace = 12
	var cred := g.cred
	g.row = 0; g.map_rows = [[g.node], [{"id": "N", "kind": "SAFEHOUSE", "name": "SAFEHOUSE", "next": []}], [{"id": "E", "kind": "ICE", "next": []}]]
	check(g.use_cap(cap(g, "JACK_OUT")), "JACK OUT injects")
	check(g.trace == 7 and g.enc.is_empty() and g.phase == "MAP" and g.reward_options.is_empty() and g.cred >= cred, "JACK OUT: −5 TRACE, left the Node, no card reward, CRED kept (phase %s)" % g.phase)
	var b := fight()
	b._do_break(0, 2)
	check(not b.use_cap(cap(b, "JACK_OUT")), "JACK OUT refused after a BREACH")
	var k := fight()
	k._add_black_ice(); k.phase = "PLAYER"
	check(not k.use_cap(cap(k, "JACK_OUT")), "JACK OUT refused while a Black ICE has an unbroken subroutine")
	var c := fight()
	c.node["central"] = true
	check(not c.use_cap(cap(c, "JACK_OUT")), "JACK OUT refused at the Central Node")

func weighted() -> void:
	var g := Game.new(77); g.new_run("RIOT")
	var n := {"COMMON": 0, "UNCOMMON": 0, "RARE": 0}
	for k in 3000: n[String(CardDB.CAPS[g.random_cap_id()].rarity)] += 1
	check(n.COMMON > 1650 and n.COMMON < 1950 and n.UNCOMMON > 760 and n.UNCOMMON < 1040 and n.RARE > 220 and n.RARE < 380, "CAP rewards roll rarity 60/30/10 (%s)" % [n])
	# The Uplink shelf: three different CAPS, rarity weighted.
	var shelf := {"COMMON": 0, "UNCOMMON": 0, "RARE": 0}
	for k in 400:
		var u := Game.new(1000 + k); u.new_run("RIOT")
		var v := UplinkVisit.open(u)
		var ids: Array = v.caps.map(func(c): return c.id)
		var unique := {}
		for id in ids: unique[id] = true
		if k < 3: check(ids.size() == 3 and unique.size() == 3, "shelf %d: three different CAPS (%s)" % [k, ids])
		for id in ids: shelf[String(CardDB.CAPS[id].rarity)] += 1
	check(shelf.RARE < shelf.UNCOMMON and shelf.UNCOMMON < shelf.COMMON, "the Uplink CAP shelf is rarity weighted (%s)" % [shelf])

func completion_cap() -> void:
	var g := fight()
	g.caps.clear()
	g._do_break(0, 2)
	g.end_turn()
	g.layer = g.node.layers.size() - 1
	g.layers_cleared = g.node.layers.size()
	g._finish_node(true)
	check(g.caps.size() == 1 and g.reward_cap == String(g.caps[0].id), "a full clear gives one random CAP (%s)" % [g.caps])
	check(g.phase == "REWARD", "then the card reward")
	var e := fight()
	e.caps.clear()
	e._finish_node(false)
	check(e.caps.is_empty(), "leaving early gives no CAP")

func full_rack() -> void:
	var g := fight()
	g.caps.clear()
	var keep := [cap(g, "BULWARK"), cap(g, "FLUSH"), cap(g, "BW_SPIKE")]
	var id := g.grant_random_cap()
	check(g.caps.size() == 3 and g.cap_offer == id and id != "", "full rack: the rewarded CAP waits (%s)" % id)
	check(g.take_cap_offer(keep[1]) and g.caps.size() == 3 and g.caps.any(func(c): return c.id == id) and not g.caps.any(func(c): return int(c.uid) == keep[1]) and g.cap_offer == "", "replace one: the new CAP takes its slot")
	var id2 := g.grant_random_cap()
	var before := g.caps.duplicate(true)
	check(g.take_cap_offer(-1) and g.caps == before and g.cap_offer == "", "leave it: the rack is unchanged (%s)" % id2)

## CAPS-003 (designer 2026-11-29: "add the 20% drop, use the CAP RACK FULL window, include HEARTH").
func breach_drop() -> void:
	# The rate: about one BREACH in five gives a CAP.
	var drops := 0
	var trials := 1000
	for k in trials:
		var g := fight(5000 + k)
		g.caps.clear()
		g._do_break(0, 2)   # COOKIE WALL's DEADLOCK: BREACH
		if not g.caps.is_empty(): drops += 1
	check(drops > 160 and drops < 240, "a BREACH drops a CAP about 20%% of the time (%d of %d)" % [drops, trials])
	# A drop with the rack full waits in the window; END TURN leaves it behind.
	var full := -1
	for k in 300:
		var g := fight(7000 + k)
		g.caps.clear()
		for id in ["BULWARK", "FLUSH", "BW_SPIKE"]: cap(g, id)
		g._do_break(0, 2)
		if g.cap_offer == "": continue
		full = k
		check(g.caps.size() == 3 and g.events.any(func(e): return e.t == "CAP_DROP" and e.offer), "full rack: the dropped CAP waits for the CAP RACK FULL window")
		var before := g.caps.duplicate(true)
		g.end_turn()
		check(g.cap_offer == "" and g.caps == before, "END TURN with the offer unresolved leaves it behind")
		break
	check(full >= 0, "a full-rack drop happened in 300 tries")
	# THE HEARTH's BREACH can drop one too; with the rack full its completion CAP waits behind it (one window at a time).
	var seen := false
	for k in 300:
		var h := Game.new(9000 + k); h.new_run("RIOT"); h.use_generated_map(0)
		h.row = 14; h.available = [0]; h.phase = "MAP"; h.enter_node(0)
		h.vitae = 99; h.max_vitae = 99
		for id in ["BULWARK", "FLUSH", "BW_SPIKE"]: cap(h, id)
		h._probe_reveal_all(2)
		h._do_break(1, 1); h._do_break(2, 2); h._do_break(2, 3)
		if h.cap_offer == "": continue
		seen = true
		var first := h.cap_offer
		h.take_cap_offer(int(h.caps[0].uid))
		check(h.caps.any(func(c): return c.id == first) and h.cap_offer == "", "THE HEARTH's BREACH drop: replaced into the rack")
		h.end_turn()
		check(h.phase == "PAYLOAD" and h.cap_offer != "", "then its completion CAP asks again (rack still full)")
		break
	check(seen, "THE HEARTH's BREACH dropped a CAP in 300 tries")
	# Two offers at once: the second waits for the first.
	var q := fight()
	q.caps.clear()
	for id in ["BULWARK", "FLUSH", "BW_SPIKE"]: cap(q, id)
	var a := q.grant_random_cap()
	var b := q.grant_random_cap()
	check(q.cap_offer == a and q.cap_offer_queue == [b], "a second offer waits behind the first")
	q.take_cap_offer(-1)
	check(q.cap_offer == b and q.cap_offer_queue.is_empty(), "then it is offered")

