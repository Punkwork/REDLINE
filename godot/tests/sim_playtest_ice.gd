extends SceneTree
## PLAYTEST-ICE-001 bot simulation (not a pass/fail gate): each Rustler plays whole runs of the generated HALCYON map with
## the playtest ICE formations, using test_game.gd's bot. Reports clears, deaths by Node, TRACE and TRACER exposure, and
## which playtest ICE were met. Run:
##   "$GODOT" --headless --path godot --script res://tests/sim_playtest_ice.gd      (RUNS=n, SIM_ONLY=RUSTLER optional)
## Loading test_game.gd runs its suite once (its _init); the bot functions are then reused.

var bot: Object

func _initialize() -> void:
	bot = load("res://tests/test_game.gd").new()
	var runs := int(OS.get_environment("RUNS")) if OS.get_environment("RUNS") != "" else 40
	for who in ["GENERALIST", "ECHO", "RIOT", "VECTOR"]:
		if OS.get_environment("SIM_ONLY") == "" or OS.get_environment("SIM_ONLY") == who:
			sim(who, runs)
	quit(0)

func sim(who: String, runs: int) -> void:
	var cleared := 0
	var deaths := {}
	var death_rows := {}
	var stalled := 0
	var met := {}
	var tracers := 0
	var max_trace_runs := 0
	var end_vitae := []
	var rows_reached := 0
	var puzzles := 0
	var log_hits := {"UNLOAD:": 0, "CRED LOSS:": 0, "GUARD:": 0, "IDENTITY CHECK:": 0, "ACCOUNT FREEZE:": 0, "PRIVACY UPDATE:": 0, "ACCESS DENIED:": 0, "ACTIVITY REPORT:": 0, "HOUSE CALL:": 0}
	for k in runs:
		var g := Game.new(1000 + k)
		g.new_run(who)
		if OS.get_environment("PLAYTEST") == "0" and "playtest_ice" in g: g.set("playtest_ice", false)   # compare with MAP-TIER-001's roster
		g.use_generated_map(k)
		var steps := 0
		var hit40 := false
		while not g.phase in ["SLICE_DONE", "DEAD"] and steps < 6000:
			steps += 1
			if g.trace >= Game.MAX_TRACE: hit40 = true
			if not g.enc.is_empty():
				for ice in g.enc.ice: met[String(ice.id)] = int(met.get(String(ice.id), 0)) + 0
			match g.phase:
				"MAP":
					var pick: int = g.available[g.rng.randi_range(0, g.available.size() - 1)]
					g.enter_node(pick)
					for L in g.node.get("layers", []):
						for id in L.ice: met[String(id)] = int(met.get(String(id), 0)) + 1
				"READY_RIG": g.choose_ready_rig(bot.bot_rig(g))
				"SAFEHOUSE": g.safehouse_heal()
				"DEEPER": g.go_deeper()
				"REWARD": g.choose_reward(g.reward_options[0] if not g.reward_options.is_empty() else "")
				"CHOICE": bot.bot_choice(g)
				"PLAYER":
					if g.node.has("puzzle") and int(g.enc.get("turn", 0)) >= 3:
						# The bot can't solve ICE-PUZZLE-001 (EXP-X014) Nodes; it breaks everything after 3 turns so the
						# run reaches the playtest ICE. Counted as auto-solved, not as play.
						if not g.node.has("_auto"): puzzles += 1
						g.node["_auto"] = true
						for i in g.enc.ice.size():
							for s in g.enc.ice[i].broken.size():
								if g.phase == "PLAYER" and not g.enc.ice[i].broken[s]: g._do_break(i, s)
						if g.phase == "PLAYER": g.end_turn()
					else:
						bot.bot_turn(g)
				"UPLINK": g.leave_uplink()
				"NODE_ROOM": g.leave_room()
				"EASTER_EGG": g.claim_easter_egg()
				"PAYLOAD": g.choose_payload(String(g.payload_options[0]))
				"RESPONSE":
					while not g.response_queue.is_empty(): g.response_step()
					g.response_finish()
				_:
					break
		for l in g.log:
			for key in log_hits:
				if String(l).begins_with(key): log_hits[key] += 1
		tracers += int(g.tracers_by_corp.get(g.corporation, 0))
		if hit40: max_trace_runs += 1
		rows_reached += maxi(0, g.row)
		if g.phase == "SLICE_DONE":
			cleared += 1
			end_vitae.append(g.vitae)
		elif g.phase == "DEAD":
			var name := String(g.node.get("name", "?"))
			deaths[name] = int(deaths.get(name, 0)) + 1
			death_rows[g.row + 1] = int(death_rows.get(g.row + 1, 0)) + 1
		else:
			stalled += 1
	var avg := 0.0
	for v in end_vitae: avg += v
	print("sim %s: %d/%d cleared, %d stalled; avg row reached %.1f; survivors' avg VITAE %.1f" % [who, cleared, runs, stalled, float(rows_reached) / runs, avg / maxi(1, end_vitae.size())])
	print("  deaths by Node %s; puzzle Nodes auto-solved %d" % [deaths, puzzles])
	print("  deaths by row %s" % [death_rows])
	print("  TRACERs per run %.2f; runs reaching 40 TRACE %d" % [float(tracers) / runs, max_trace_runs])
	print("  effects seen %s" % [log_hits])
	var playtest := met.keys().filter(func(id): return (IceDB.def(id).get("decisions", []) as Array).has("PLAYTEST-ICE-001"))
	playtest.sort()
	print("  ICE met (layers entered) %s" % [playtest.map(func(id): return "%s %d" % [id, met[id]])])
