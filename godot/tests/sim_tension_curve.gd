extends SceneTree
## TENSION-001 bot simulation (not a pass/fail gate; nothing in the rules changes). Designer 2026-12-05: "when ice got
## nastier is what was more exciting for me, as i got closer to breaching the ice got meaner and did more damage, this
## is almost the opposite". Compares the damage curve of an encounter under the current rules (BASE) and three ways of
## making the DEADLOCK key bite harder as the Rustler closes in. The variants live only in this script's Game subclass:
##   BASE      current rules
##   BREAKS    the DEADLOCK key also deals PULP 2 for each other subroutine already broken on its ICE
##   DEFICIT   the DEADLOCK key also deals PULP equal to how far the ICE's STR is below its printed STR
##   CLIMB     the DEADLOCK key also deals PULP 1 for each response that ICE has already made this encounter
##   BREAKS3   as BREAKS, PULP 3 per broken subroutine
##   DEFICIT_HALF  as DEFICIT, half the STR deficit (rounded up)
##   STING     no change to the response; each break deals PULP to the Rustler at once, 1 for each subroutine now broken
##             on that ICE (1, 2, 3…), so the last break, the DEADLOCK, stings hardest. Counted on the turn it happens.
##   GATHER    each broken subroutine's printed PULP, +1, moves onto the DEADLOCK key ("what you break gathers in the lock")
## VARIANTS=BASE,DEFICIT,... picks which to run (default: all six).
## Run: "$GODOT" --headless --path godot --script res://tests/sim_tension_curve.gd   (RUNS=n, SIM_ONLY=RUSTLER)

class TGame extends Game:
	var variant := "BASE"
	func _init(s: int, v: String) -> void:
		super(s)
		variant = v
	func effect_value(ice: Dictionary, e: Dictionary) -> Dictionary:
		var out := super(ice, e)
		if e.k != "DEADLOCK" or variant == "BASE": return out
		var bite := 0
		match variant:
			"BREAKS": bite = 2 * int(ice.get("broken", []).count(true))
			"DEFICIT":
				var i: int = enc.get("ice", []).find(ice)
				if i >= 0: bite = maxi(0, int(ice_definition(ice).str) - ice_str(i))
			"CLIMB": bite = int(ice.get("corp_turns", 0))
			"BREAKS3": bite = 3 * int(ice.get("broken", []).count(true))
			"GATHER":
				# What you break gathers in the lock: each broken subroutine's printed PULP (and 1 more) joins the DEADLOCK key.
				var subs: Array = ice_definition(ice).subs
				var br: Array = ice.get("broken", [])
				for si in mini(subs.size(), br.size()):
					if br[si] and not Game._has_deadlock(subs[si]):
						bite += 1
						for x in subs[si]:
							if String(x.k) == "PULP": bite += int(x.get("v", 0))
			"DEFICIT_HALF":
				var j: int = enc.get("ice", []).find(ice)
				if j >= 0: bite = ceili(maxi(0, int(ice_definition(ice).str) - ice_str(j)) / 2.0)
		return {"k": "PULP", "v": bite} if bite > 0 else out
	var incoming := 0   # PULP from subroutines (before SHIELD), counted as it is applied
	var sting := 0      # STING: PULP taken on the Rustler's own turn, when breaking
	func _do_break(i: int, s: int) -> bool:
		var was: bool = not enc.is_empty() and i < enc.ice.size() and bool(enc.ice[i].broken[s])
		var ok := super(i, s)
		if variant == "STING" and ok and not was and not enc.is_empty() and i < enc.ice.size() and bool(enc.ice[i].broken[s]) and phase != "DEAD":
			var n: int = int(enc.ice[i].broken.count(true))
			sting += n
			_apply_effect({"k": "PULP", "v": n})
		return ok
	func _apply_effect(e: Dictionary) -> void:
		if resolving_subroutine and e.k == "PULP": incoming += int(e.get("v", 0))
		if resolving_subroutine and e.k == "RETALIATE": incoming += int(e.get("dmg", 0))
		super(e)

var bot: Object

func _initialize() -> void:
	bot = load("res://tests/test_game.gd").new()
	var runs := int(OS.get_environment("RUNS")) if OS.get_environment("RUNS") != "" else 40
	for who in ["GENERALIST", "ECHO", "RIOT"]:
		if OS.get_environment("SIM_ONLY") == "" or OS.get_environment("SIM_ONLY") == who:
			var vs := OS.get_environment("VARIANTS").split(",", false) if OS.get_environment("VARIANTS") != "" else PackedStringArray(["BASE", "BREAKS", "BREAKS3", "DEFICIT", "DEFICIT_HALF", "CLIMB", "GATHER", "STING"])
			for v in vs:
				sim(who, v, runs)
	quit(0)

func sim(who: String, variant: String, runs: int) -> void:
	var cleared := 0
	var died := 0
	var rows := 0
	var encounters := 0
	var turns_total := 0
	var first_hit := 0.0
	var last_hit := 0.0
	var peak_last := 0      # encounters (≥ 2 responses) whose biggest hit is the last one before the BREACH
	var multi := 0
	var by_pos := {}        # responses counted back from the BREACH: 1 = the last one, 2 = the one before…
	var dl_first := 0       # encounters where the first break was a DEADLOCK key
	var dl_known := 0
	for k in runs:
		var g := TGame.new(1000 + k, variant)
		g.new_run(who)
		g.use_generated_map(k)
		var steps := 0
		var hits: Array = []
		var cur: Variant = null
		var first_break_seen := false
		while not g.phase in ["SLICE_DONE", "DEAD"] and steps < 6000:
			steps += 1
			if not g.enc.is_empty() and not is_same(g.enc, cur):
				if cur != null: _close(hits, by_pos)
				if hits.size() >= 2:
					multi += 1
					first_hit += hits[0]; last_hit += hits[-1]
					if hits.max() == hits[-1] and hits[-1] > 0: peak_last += 1
				if cur != null: encounters += 1; turns_total += hits.size()
				cur = g.enc; hits = []; first_break_seen = false
			match g.phase:
				"MAP": g.enter_node(g.available[g.rng.randi_range(0, g.available.size() - 1)])
				"READY_RIG": g.choose_ready_rig(bot.bot_rig(g))
				"SAFEHOUSE": g.safehouse_heal()
				"DEEPER": g.go_deeper()
				"REWARD": g.choose_reward(g.reward_options[0] if not g.reward_options.is_empty() else "")
				"CHOICE":
					# test_game.gd's bot predates SUSPEND-004 (options are Vector2i keys): suspend the first offered key.
					if String(g.pending.get("kind", "")) == "card_suspend" and not (g.pending.get("options", []) as Array).is_empty():
						var o: Vector2i = g.pending.options[0]
						g.choose_suspend(o.x, o.y)
					else: bot.bot_choice(g)
				"PLAYER":
					var before: Array = []
					for ice in g.enc.ice: before.append(ice.broken.duplicate())
					g.incoming = 0
					g.sting = 0
					if g.node.has("puzzle") and int(g.enc.get("turn", 0)) >= 3:
						for i in g.enc.ice.size():
							for s in g.enc.ice[i].broken.size():
								if g.phase == "PLAYER" and not g.enc.ice[i].broken[s]: g._do_break(i, s)
						if g.phase == "PLAYER": g.end_turn()
					else:
						bot.bot_turn(g)
					if not first_break_seen and is_same(g.enc, cur):
						for i in mini(before.size(), g.enc.ice.size()):
							for s in g.enc.ice[i].broken.size():
								if s < before[i].size() and not before[i][s] and g.enc.ice[i].broken[s] and not first_break_seen:
									first_break_seen = true; dl_known += 1
									if Game._has_deadlock(g.ice_definition(g.enc.ice[i]).subs[s]): dl_first += 1
					if is_same(g.enc, cur) and not g.enc.get("breached", false) or g.phase == "DEAD":
						hits.append(g.incoming + g.sting)
					elif g.sting > 0:
						hits.append(g.sting)   # the BREACH turn: nothing fires, but the breaks stung
				"UPLINK": g.leave_uplink()
				"NODE_ROOM": g.leave_room()
				"EASTER_EGG": g.claim_easter_egg()
				"PAYLOAD": g.choose_payload(String(g.payload_options[0]))
				"RESPONSE":
					while not g.response_queue.is_empty(): g.response_step()
					g.response_finish()
				_: break
		rows += maxi(0, g.row)
		if g.phase == "SLICE_DONE": cleared += 1
		elif g.phase == "DEAD": died += 1
	var curve := []
	for pos in [4, 3, 2, 1]:
		var a: Array = by_pos.get(pos, [])
		var s := 0.0
		for x in a: s += x
		curve.append("T-%d %.1f" % [pos, s / maxi(1, a.size())])
	print("%-10s %-8s cleared %2d/%d died %2d avg row %4.1f | encounters %d, avg responses %.1f | hit first %.1f → last %.1f, last is biggest %d%% | curve %s | DEADLOCK broken first %d%%" % [
		who, variant, cleared, runs, died, float(rows) / runs, encounters, float(turns_total) / maxi(1, encounters),
		first_hit / maxi(1, multi), last_hit / maxi(1, multi), roundi(100.0 * peak_last / maxi(1, multi)), " · ".join(curve),
		roundi(100.0 * dl_first / maxi(1, dl_known))])

## Damage per response, indexed back from the end of the encounter.
func _close(hits: Array, by_pos: Dictionary) -> void:
	for j in hits.size():
		var pos: int = hits.size() - j
		if pos > 4: continue
		if not by_pos.has(pos): by_pos[pos] = []
		by_pos[pos].append(hits[j])
