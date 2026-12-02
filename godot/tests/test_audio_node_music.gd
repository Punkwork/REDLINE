extends SceneTree
## AUDIO-PLAYTEST-001 node music. Expectations come from the brief (2026-12-01), not from the controller:
##   ten contexts, each a different Reverend Hammer loop; OGG at runtime (looping), WAV masters kept; loudness matched;
##   music starts on entering a Node and never restarts inside it (layers, turns, responses, BREACH, rewards);
##   crossfades between Nodes over 2 s (from the data); never more than two players, one once a fade ends; its own bus;
##   volume and mute persist; silent fallback; mini-boss, boss, puzzles, rooms, back to the map, restart and end of run.

var passed := 0
var failed := 0
const BRIEF_CONTEXTS := ["MAP", "ICE_STANDARD", "ICE_ADVANCED", "MINIBOSS", "BOSS", "UPLINK", "CONSOLE_LAB", "SAFEHOUSE", "DEAD_DROP", "SIGNAL_UNCLEAR"]

func check(ok: bool, what: String) -> void:
	if ok: passed += 1
	else:
		failed += 1
		push_error("FAIL: " + what)

func _initialize() -> void:
	call_deferred("run")

func frames(n := 3) -> void:
	for i in n: await process_frame

func run() -> void:
	registry()
	contexts()
	await controller()
	await run_walk()
	await fallback()
	await pools()
	await app()
	print("AUDIO NODE MUSIC: %d passed, %d failed" % [passed, failed])
	quit(int(failed > 0))

func registry() -> void:
	var r := NodeMusic.load_registry()
	check(not r.is_empty(), "registry loads from res://data/node_music.json")
	check(float(r.crossfade_seconds) == 2.0, "crossfade 2 s, from the data")
	var ctx: Dictionary = r.contexts
	check(BRIEF_CONTEXTS.all(func(c): return ctx.has(c)) and ctx.size() == 10, "the ten contexts of the brief")
	# AUDIO-PLAYTEST-002 (designer 2026-12-01): a context names one loop or a pool; no loop is shared between contexts.
	var used := {}
	var shared := []
	for c in ctx:
		for id in (ctx[c] if ctx[c] is Array else [ctx[c]]):
			if used.has(String(id)): shared.append(id)
			used[String(id)] = c
	check(shared.is_empty(), "no loop is shared between contexts (%s)" % str(shared))
	check(ctx.ICE_ADVANCED is Array and ctx.ICE_ADVANCED == ["A60-03", "A60-04", "A60-06", "A60-07", "A60-09"], "Tier 2 ICE: a pool of the five Alpha 60 combat loops (03, 04, 06, 07, 09)")
	check(String(ctx.BOSS) == "A60-11", "THE HEARTH: Alpha 60 loop 11 (ALPHA 60)")
	check(ctx.ICE_STANDARD is Array and ctx.ICE_STANDARD == ["NA-03", "NA-04", "NA-06", "NA-07", "NA-09"], "Tier 1 ICE: a pool of the five Natty Adams combat loops (03, 04, 06, 07, 09)")
	check(String(ctx.MINIBOSS) == "NA-11", "SENTRY: Natty Adams loop 11 (NATTY ADAMS)")
	for c in ctx:
		for id in (ctx[c] if ctx[c] is Array else [ctx[c]]):
			check(r.tracks.has(String(id)), "%s: track %s is in the registry" % [c, id])
	# The Alpha 60 pack's cue sheet (the designer's LOOP_MANIFEST.csv): each runtime loop's length matches it.
	var cue := FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../assets/audio/alpha60/loop_manifest.csv"))
	check(cue.contains("11_ALPHA_60") and cue.contains("09_BREACH_PROTOCOL"), "Alpha 60 cue sheet kept at assets/audio/alpha60/loop_manifest.csv")
	var cue_na := FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../assets/audio/natty_adams/loop_manifest.csv"))
	check(cue_na.contains("11_NATTY_ADAMS") and cue_na.contains("09_NATTY_BREACH_PROTOCOL"), "Natty Adams cue sheet kept at assets/audio/natty_adams/loop_manifest.csv")
	var cue_len := {}
	for line in (cue + "\n" + cue_na).split("\n"):
		var f := line.split(",")
		if f.size() > 6 and f[0] != "filename": cue_len[f[0]] = float(f[6])
	var target := float(r.target_lufs)
	var root := ProjectSettings.globalize_path("res://").path_join("..")
	for id in r.tracks:
		var t: Dictionary = r.tracks[id]
		check(String(t.path).ends_with(".ogg") and ResourceLoader.exists(t.path), "%s: runtime OGG exists (%s)" % [id, t.path])
		var s := load(t.path) as AudioStreamOggVorbis
		check(s != null and s.loop and s.get_length() > 10.0, "%s: loads as a looping OGG stream (%.1f s; the packs' loops are 8 bars or more)" % [id, s.get_length() if s else 0.0])
		if String(t.master) != "":
			check(FileAccess.file_exists(root.path_join(String(t.master))), "%s: WAV master kept at %s" % [id, t.master])
		else:   # AUDIO-PLAYTEST-002: the Alpha 60 pack came as OGG only; its length is checked against its cue sheet
			var stem := String(t.path).get_file().get_basename()
			check(cue_len.has(stem) and s != null and absf(s.get_length() - float(cue_len[stem])) < 0.01, "%s: length matches the cue sheet (%s)" % [id, stem])
		check(absf(float(t.lufs) + float(t.gain_db) - target) <= 0.05, "%s: gain brings %.1f LUFS to %.1f" % [id, float(t.lufs), target])

## AUDIO-PLAYTEST-002 (designer 2026-12-01): "different loops for every node encounter": a pool per context; each Node
## picks one on entry, never the previous Node's pick, and keeps it for the whole Node (layers, turns, reward).
func pools() -> void:
	var m := NodeMusic.new()
	root.add_child(m)
	await frames()
	var pool := m.pool_for("ICE_ADVANCED")
	check(pool.size() == 5, "Tier 2 pool: 5 loops")
	check(m.track_for("ICE_ADVANCED") == "A60-03", "no Node key: the pool's first loop")
	var picks := []
	for k in 40:
		var key := "run:%d:N" % k
		var a := m.track_for("ICE_ADVANCED", key)
		if k < 3: check(pool.has(a) and m.track_for("ICE_ADVANCED", key) == a, "Node %d: a pool loop, kept on every ask" % k)
		if not pool.has(a) or m.track_for("ICE_ADVANCED", key) != a: picks.append("BAD")
		picks.append(a)
	check(not picks.has("BAD"), "40 Nodes: every pick from the pool and stable within its Node")
	var repeats := 0
	for k in range(1, picks.size()): if picks[k] == picks[k - 1]: repeats += 1
	check(repeats == 0, "consecutive Tier 2 Nodes never get the same loop (%d repeats)" % repeats)
	var distinct := {}
	for x in picks: distinct[x] = true
	check(distinct.size() == 5, "over 40 Nodes every Tier 2 loop is used (%d)" % distinct.size())
	m.failed["A60-07"] = true
	var ok := true
	for k in 20: if m.track_for("ICE_ADVANCED", "fail:%d" % k) == "A60-07": ok = false
	check(ok, "a loop that failed to load isn't picked")
	check(m.pool_for("BOSS") == ["A60-11"] and m.track_for("BOSS", "x") == "A60-11", "a one-loop context always plays its loop")
	# Through the game: the same Node keeps its pick across follows; a new Node of the same kind gets a different one.
	var g := Game.new(5)
	g.new_run("RIOT")
	g.node = {"id": "T2A", "kind": "ICE", "tier": "T2"}; g.row = 10; g.phase = "PLAYER"
	var first := m.track_for(NodeMusic.context_for(g), NodeMusic.node_key(g))
	for k in 5: m.follow(g)
	check(m.track_for(NodeMusic.context_for(g), NodeMusic.node_key(g)) == first and m.tracks[m.active] == first, "the Node keeps its loop across follows (%s)" % first)
	g.phase = "REWARD"; m.follow(g)
	check(m.tracks[m.active] == first, "its reward screen keeps the loop")
	g.node = {"id": "T2B", "kind": "ICE", "tier": "T2"}; g.row = 11; g.phase = "PLAYER"; m.follow(g)
	check(m.tracks[m.active] != first and pool.has(m.tracks[m.active]), "the next Tier 2 Node plays a different pool loop (%s)" % m.tracks[m.active])
	check(NodeMusic.node_key(g) != "" and (func(): g.phase = "MAP"; return NodeMusic.node_key(g)).call() == "", "Node key only inside a Node")
	m.queue_free()
	await frames()

func node_game(kind: String, extra := {}) -> Game:
	var g := Game.new(3)
	g.new_run("RIOT")
	g.node = {"kind": kind}
	g.node.merge(extra)
	g.phase = "PLAYER"
	return g

func contexts() -> void:
	var g := Game.new(1)
	g.phase = "SELECT"
	check(NodeMusic.context_for(g) == "", "Rustler select: silence")
	g.new_run("RIOT")
	check(NodeMusic.context_for(g) == "MAP", "new run on the map: MAP")
	check(NodeMusic.context_for(node_game("ICE", {"tier": "T1"})) == "ICE_STANDARD", "Tier 1 ICE Node: standard")
	check(NodeMusic.context_for(node_game("ICE", {"opening": true})) == "ICE_STANDARD", "Opening Node: standard")
	check(NodeMusic.context_for(node_game("ICE", {"tier": "T1", "puzzle": "EXP-S060"})) == "ICE_STANDARD", "ICE-PUZZLE-001 Node: standard")
	check(NodeMusic.context_for(node_game("ICE", {"tier": "T2"})) == "ICE_ADVANCED", "Tier 2 ICE Node: advanced")
	check(NodeMusic.context_for(node_game("ICE", {"miniboss": true, "tier": "MINI-BOSS"})) == "MINIBOSS", "SENTRY: mini-boss")
	check(NodeMusic.context_for(node_game("ICE", {"central": true})) == "BOSS", "CENTRAL INTELLIGENCE: boss")
	for pair in [["UPLINK", "UPLINK"], ["SAFEHOUSE", "SAFEHOUSE"], ["DEAD DROP", "DEAD_DROP"], ["CONSOLE LAB", "CONSOLE_LAB"], ["SIGNAL", "SIGNAL_UNCLEAR"]]:
		check(NodeMusic.context_for(node_game(pair[0])) == pair[1], "%s Node: %s" % pair)
	for ph in ["READY_RIG", "PLAYER", "RESPONSE", "CHOICE", "REWARD", "PAYLOAD"]:
		var x := node_game("ICE", {"tier": "T1"})
		x.phase = ph
		check(NodeMusic.context_for(x) == "ICE_STANDARD", "%s inside a Node keeps the Node's music" % ph)
	for ph in ["DEAD", "SLICE_DONE"]:
		var y := node_game("ICE", {"tier": "T1"})
		y.phase = ph
		check(NodeMusic.context_for(y) == "", "%s: music fades out" % ph)
	var m := NodeMusic.new()
	check(m.track_for("EASTER_EGG") == m.track_for("MAP") and m.track_for("MAP") != "", "EASTER EGG (not in the brief) uses the map loop")
	m.free()

func controller() -> void:
	var m := NodeMusic.new()
	root.add_child(m)
	await frames()
	check(AudioServer.get_bus_index(&"Music") >= 0, "a Music bus exists")
	check(m.players.all(func(p): return p.bus == &"Music"), "both music players are on the Music bus")
	check(AudioServer.get_bus_send(AudioServer.get_bus_index(&"Music")) == &"Master", "the Music bus sends to Master (SFX stay on their own path)")
	m.request(m.track_for("MAP"))
	check(m.audible() == "RH-004" and m.playing_count() == 1 and m.starts == 1, "map loop starts")
	m.advance(1.0)
	var mid: float = m.levels[m.active]
	m.request(m.track_for("MAP"))
	check(m.starts == 1 and m.levels[m.active] == mid, "the same track again: no restart")
	m.advance(1.0)
	m.request(m.track_for("ICE_STANDARD"))
	check(m.playing_count() == 2 and m.audible() == "NA-03" and m.starts == 2, "entering a Node: crossfade starts (two players)")
	m.advance(1.0)
	check(m.playing_count() == 2 and m.levels[m.active] > 0.45 and m.levels[m.active] < 0.55, "half way through a 2 s fade")
	m.advance(1.01)
	check(m.playing_count() == 1 and m.audible() == "NA-03", "after 2 s only the new loop plays")
	# Reversal mid-fade reuses the fading player (no restart).
	m.request(m.track_for("MAP"))
	m.advance(0.5)
	m.request(m.track_for("ICE_STANDARD"))
	check(m.starts == 3 and m.audible() == "NA-03" and m.playing_count() == 2, "back before the fade ends: the old loop fades back in, not restarted")
	m.advance(3.0)
	check(m.playing_count() == 1, "never more than one loop once fades settle")
	# Duck: the loop keeps playing, silently, then comes back without a restart.
	var ducking := [true]   # a lambda captures locals by value: share an array
	m.duck_query = func(): return ducking[0]
	m.advance(0.5)
	check(m.players[m.active].playing and m.players[m.active].volume_db <= -79.0, "duck: still playing, silent")
	ducking[0] = false
	m.advance(0.5)
	check(m.players[m.active].volume_db > -3.0 and m.starts == 3, "unduck: back at level, same loop")
	m.duck_query = Callable()
	# Volume and mute go to the bus only.
	m.set_level(0.25, false)
	var bi := AudioServer.get_bus_index(&"Music")
	check(absf(db_to_linear(AudioServer.get_bus_volume_db(bi)) - 0.25) < 0.01 and not AudioServer.is_bus_mute(bi), "volume sets the Music bus")
	m.set_level(0.25, true)
	check(AudioServer.is_bus_mute(bi) and not AudioServer.is_bus_mute(0), "mute mutes the Music bus, not Master")
	m.set_level(1.0, false)
	# Silence.
	m.request("")
	m.advance(2.1)
	check(m.playing_count() == 0 and m.audible() == "", "silence: everything fades and stops")
	# Seamless loop: the stream loops in place (position wraps; never stops at the end).
	m.request("RH-002")
	m.advance(3.0)
	var p: AudioStreamPlayer = m.players[m.active]
	p.seek(p.stream.get_length() - 0.05)
	await frames(30)
	check(p.playing, "at the end of the loop the stream keeps playing (loops, no stop)")
	m.queue_free()
	await frames()

## A whole run through the rules engine, with the controller following the Game every frame.
func run_walk() -> void:
	var m := NodeMusic.new()
	root.add_child(m)
	var g := Game.new(17)
	g.phase = "SELECT"
	m.game_source = func(): return g
	await frames()
	check(m.audible() == "" and m.playing_count() == 0, "select screen: no music")
	g.new_run("RIOT")
	g.use_generated_map(0)
	m.advance(0.0); m.follow(g)
	check(m.audible() == "RH-004", "run start: map loop")
	# Row 1 → the Opening Node (standard ICE).
	g.enter_node(0)
	m.follow(g)
	var t1 := m.audible()
	check(m.pool_for("ICE_STANDARD").has(t1) and m.starts == 2, "entering the Opening Node: a loop from the Tier 1 pool (%s)" % t1)
	var s0: int = m.starts
	# Several turns, responses, BREACH, the PARTING SHOT and the reward: no restart.
	var guard := 0
	while g.phase in ["PLAYER", "RESPONSE", "CHOICE"] and guard < 30:
		guard += 1
		if guard > 2:   # a few plain turns first, then break everything (BREACH, PARTING SHOT, reward)
			for i in g.enc.ice.size():
				for s in g.enc.ice[i].broken.size():
					if g.phase == "PLAYER" and not g.enc.ice[i].broken[s]: g._do_break(i, s)
		g.vitae = maxi(g.vitae, 20)
		if g.phase == "CHOICE":
			var opts: Array = g.pending.get("options", [])
			if not opts.is_empty(): g.choose(opts[0])
			elif not g.hand.is_empty(): g.choose(g.hand[0].uid)
		if g.phase == "PLAYER": g.end_turn()
		m.follow(g); m.advance(0.3)
	check(g.phase in ["REWARD", "MAP"], "Opening Node cleared (%s)" % g.phase)
	check(m.starts == s0 and m.audible() == t1, "turns, responses, BREACH and the reward: one continuous loop (starts %d)" % m.starts)
	if g.phase == "REWARD": g.choose_reward(g.reward_options[0])
	m.follow(g)
	check(g.phase == "MAP" and m.audible() == "RH-004", "back on the map: map loop (crossfade)")
	# A two-layer Node (an ordinary Tier 2 ICE Node): layer 1 to layer 2 without restart. MAP-005 (merged 2026-12-01)
	# made row 9 the SENTRY alone, so the two-layer Nodes are found in rows 10–15 now.
	var r9 := -1
	var rr := -1
	for r in range(9, g.map_rows.size() - 1):
		for k in g.map_rows[r].size():
			var nd: Dictionary = g.map_rows[r][k]
			if r9 < 0 and nd.kind == "ICE" and not nd.get("miniboss", false) and not nd.get("central", false) and nd.get("layers", []).size() == 2: r9 = k; rr = r
	check(r9 >= 0, "the map has an ordinary two-layer ICE Node (rows 10–15)")
	if r9 >= 0:
		g.row = rr - 1; g.available = [r9]; g.phase = "MAP"
		g.enter_node(r9)
		if g.phase == "READY_RIG": g.skip_ready_rig()
		m.follow(g)
		var t2 := m.audible()
		check(m.pool_for("ICE_ADVANCED").has(t2), "two-layer Tier 2 ICE Node: a loop from the Tier 2 pool (%s)" % t2)
		var s1: int = m.starts
		check(g.node.layers.size() == 2, "the Node has two layers")
		for i in g.enc.ice.size():
			for s in g.enc.ice[i].broken.size():
				if g.phase == "PLAYER" and not g.enc.ice[i].broken[s]: g._do_break(i, s)
		g.vitae = 60; g.max_vitae = 60
		g.end_turn()
		m.follow(g)
		if g.phase == "DEEPER": g.go_deeper(); m.follow(g)
		check(g.layer == 1 and not g.enc.is_empty() and g.phase in ["PLAYER", "READY_RIG", "CHOICE"], "moved to the second encounter (layer %d, %s)" % [g.layer, g.phase])
		check(m.starts == s1 and m.audible() == t2, "second encounter in the same Node: the same loop, no restart")
	# Mini-boss and boss.
	var mb := -1
	for k in g.map_rows[8].size():
		if g.map_rows[8][k].get("miniboss", false): mb = k
	g._end_ice_node()
	if mb >= 0:
		g.row = 7; g.available = [mb]; g.phase = "MAP"
		g.enter_node(mb)
		m.follow(g)
		check(m.audible() == "NA-11", "SENTRY (MEMORY LANE): the NATTY ADAMS loop")
		g._end_ice_node()
	g.row = 14; g.available = [0]; g.phase = "MAP"
	g.enter_node(0)
	m.follow(g)
	check(m.audible() == "A60-11", "CENTRAL INTELLIGENCE (THE HEARTH): the ALPHA 60 loop")
	# End of run: defeat fades out.
	g.take_pulp(999)
	m.follow(g); m.advance(2.1)
	check(g.phase == "DEAD" and m.playing_count() == 0, "run over: music fades out and stops")
	# Restart.
	g.new_run("ECHO"); g.use_generated_map(1)
	m.follow(g)
	check(m.audible() == "RH-004", "new run: map loop again")
	# Rooms and puzzles on a generated map.
	var g2 := Game.new(23)
	g2.new_run("RIOT"); g2.use_generated_map(0)
	m.game_source = func(): return g2
	var seen := {}
	var puzzle_music := []
	for ri in range(1, 8):
		for k in g2.map_rows[ri].size():
			var n: Dictionary = g2.map_rows[ri][k]
			g2.row = ri - 1; g2.available = [k]; g2.phase = "MAP"
			g2.enter_node(k)
			if g2.phase == "READY_RIG": g2.skip_ready_rig()
			m.follow(g2)
			seen[NodeMusic.context_for(g2)] = m.audible()
			if g2.node.has("puzzle"): puzzle_music.append(m.audible())
			g2._end_ice_node()
	check(puzzle_music.size() >= 1 and puzzle_music.all(func(x): return m.pool_for("ICE_STANDARD").has(x)), "ICE-PUZZLE-001 Nodes play Tier 1 pool loops (%s)" % str(puzzle_music))
	for c in ["SAFEHOUSE", "DEAD_DROP", "CONSOLE_LAB", "SIGNAL_UNCLEAR", "UPLINK"]:
		if seen.has(c): check(seen[c] == m.track_for(c), "%s room plays %s" % [c, m.track_for(c)])
	print("rooms met on map 0 rows 2–8: %s" % str(seen.keys()))
	m.queue_free()
	await frames()

func fallback() -> void:
	var m := NodeMusic.new()
	m.registry = {"tracks": {"BAD": {"path": "res://audio/music/nope.ogg", "gain_db": 0}}, "contexts": {"MAP": "BAD"}}
	root.add_child(m)
	await frames()
	m.request(m.track_for("MAP"))
	check(m.playing_count() == 0 and m.failed.has("BAD"), "missing track: silent, no crash")
	m.request(m.track_for("MAP"))
	check(m.playing_count() == 0, "and stays silent without retrying")
	m.queue_free()
	await frames()

func app() -> void:
	var path := "user://redline_flags.json"
	var saved := FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""
	root.size = Vector2i(1600, 1000)
	var a = load("res://scenes/Main.tscn").instantiate()
	root.add_child(a)
	await frames(4)
	var nm: NodeMusic = a.node_music
	check(nm != null and a.find_children("*", "NodeMusic", true, false).size() == 1, "the app owns exactly one NodeMusic")
	check(nm.playing_count() == 0, "select screen: silent")
	a._start_as("RIOT")
	await frames(3)
	check(nm.audible() == "RH-004", "app run start: map loop")
	a.g.enter_node(a.g.available[0]); a.refresh()
	await frames(3)
	check(nm.pool_for("ICE_STANDARD").has(nm.audible()), "app: entering the Opening Node plays a Tier 1 pool loop (%s)" % nm.audible())
	check(a.v2 == null or not a.v2.music.stems.playing, "the V2 screen's placeholder stems stay silent in the app")
	check(not a.friendly.music.stems.playing, "the legacy screen's stems stay silent")
	var total := 0
	for p in nm.players: total += int(p.playing)
	for p in a.find_children("*", "AudioStreamPlayer", true, false):
		if p.playing and p.bus == &"Music": total -= 1
	check(total == 0, "only NodeMusic plays on the Music bus")
	# Settings (added 2026-12-01 by the designer): Music, Sound effects and NUL/REM voice, each a volume and a mute.
	a.g.phase = "SELECT"; a.refresh()
	await frames(2)
	for id in ["Music", "Sfx", "Voice"]:
		check(a.overlay.find_child(id + "Volume", true, false) is HSlider and a.overlay.find_child("Mute" + id, true, false) is CheckBox, "settings: %s slider and mute" % id)
	var sfx_slider: HSlider = a.overlay.find_child("SfxVolume", true, false)
	if sfx_slider: sfx_slider.value = 0.4
	check(absf(AudioMix.level(AudioMix.SFX) - 0.4) < 0.01 and absf(AudioMix.level(AudioMix.MUSIC) - a.music_volume) < 0.01, "the effects slider moves the SFX bus only")
	var vm: CheckBox = a.overlay.find_child("MuteVoice", true, false)
	if vm: vm.button_pressed = true
	check(not a.voice_on and AudioMix.is_muted(AudioMix.VOICE) and not AudioMix.is_muted(AudioMix.SFX), "muting the voice mutes NUL/REM only")
	check(a.voice.bus == AudioMix.VOICE and a.friendly.music.effect_players.values().all(func(p): return p.bus == AudioMix.SFX) and a.friendly.music.chime.bus == AudioMix.SFX, "voice on the Voice bus; effects and the strike chime on SFX")
	a.set_music(0.3, true)
	a.set_sfx(0.6, true)
	a.set_voice(0.5, true)
	var b = load("res://scenes/Main.tscn").instantiate()
	root.add_child(b)
	await frames(3)
	check(is_equal_approx(b.music_volume, 0.3) and b.music_muted and AudioServer.is_bus_mute(AudioServer.get_bus_index(&"Music")), "music volume and mute persist to the next session")
	check(is_equal_approx(b.sfx_volume, 0.6) and b.sfx_muted and AudioMix.is_muted(AudioMix.SFX), "effects volume and mute persist")
	check(is_equal_approx(b.voice_volume, 0.5) and b.voice_on and not AudioMix.is_muted(AudioMix.VOICE), "voice volume and switch persist")
	b.queue_free(); a.queue_free()
	await frames()
	if saved != "":
		var f := FileAccess.open(path, FileAccess.WRITE); f.store_string(saved); f.close()
	elif FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
