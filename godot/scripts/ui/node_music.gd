class_name NodeMusic
extends Node
## AUDIO-PLAYTEST-001: node music. One persistent controller owned by the app shell (Main), alive for the whole session,
## so screens can come and go without touching playback (the project has no autoloads by rule, CLAUDE.md §4).
##
## Reads `res://data/node_music.json` (the registry: tracks, per-track loudness gain, context → track, crossfade time).
## AUDIO-PLAYTEST-002: a context may name a **pool** (a list of tracks) instead of one track. Each Node then picks one
## from its pool when entered (never the track the previous Node of that context picked, when the pool has more than
## one) and keeps it for the whole Node. The pick is presentation only, from this node's own RNG, never the Game's.
## Each frame it asks the app for the Game (`game_source`) and works out the music context from rules state only
## (`context_for`). A new context crossfades to its track; the same track never restarts. That covers a Node's layers,
## turns, responses, BREACH, rewards and choices. Two players at most, on their own "Music" bus (created at runtime,
## sending to Master), so SFX, alarms and voice keep their own paths. A missing or unloadable track is silence.
## Presentation only: rules code never reads this.

const REGISTRY := "res://data/node_music.json"

var registry: Dictionary = {}
var crossfade := 2.0
var duck_time := 0.4
var bus_name := StringName("Music")
var game_source: Callable   ## () -> Game, set by the app
var duck_query: Callable    ## () -> bool: true while the music should step aside (an encounter reveal's own cues)
var players: Array[AudioStreamPlayer] = []
var tracks := ["", ""]      ## track id per player
var levels := [0.0, 0.0]    ## fade progress per player, 0..1 (equal-power curve applied in _apply)
var active := 0             ## index of the player that is (or is becoming) audible
var context := ""           ## the last context resolved ("" = silence)
var duck := 1.0             ## 1 = full, 0 = ducked
var volume := 1.0
var muted := false
var failed := {}            ## track id → true: failed to load, stays silent (warned once)
var _streams := {}          ## track id → AudioStream (cache)
var starts := 0             ## how many times a track has been started from the top (tests: no restarts within a Node)
var _picks := {}            ## AUDIO-PLAYTEST-002: Node key → the track its pool picked (kept for the whole Node)
var _last_pick := {}        ## context → the last pool pick, so the next Node of that context gets a different loop
var _rng := RandomNumberGenerator.new()   ## presentation-only randomness (never the Game's RNG)

func _init() -> void:
	_rng.randomize()
	registry = load_registry()
	crossfade = maxf(0.0, float(registry.get("crossfade_seconds", 2.0)))
	duck_time = maxf(0.0, float(registry.get("duck_seconds", 0.4)))
	bus_name = StringName(String(registry.get("bus", "Music")))

func _ready() -> void:
	ensure_bus()
	for k in 2:
		var p := AudioStreamPlayer.new()
		p.name = "MusicPlayer%d" % k
		p.bus = bus_name
		p.volume_db = -80.0
		add_child(p)
		players.append(p)
	apply_level()

func _exit_tree() -> void:
	for p in players: p.stop()

static func load_registry() -> Dictionary:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(REGISTRY)) if FileAccess.file_exists(REGISTRY) else null
	if not data is Dictionary:
		push_warning("NodeMusic: %s missing or unreadable; music is silent" % REGISTRY)
		return {}
	return data

## The music bus, created once if the project's layout doesn't have it. Sends to Master.
func ensure_bus() -> int:
	return AudioMix.ensure(bus_name)

## The music context for this game state. Rules state only; "" = no music (title, Rustler select, run over).
## Inside a Node (any layer, turn, response, BREACH, reward, payload, choice) the context is the Node's.
static func context_for(g: Game) -> String:
	if g == null: return ""
	match g.phase:
		"SELECT", "DEAD", "SLICE_DONE", "": return ""
		"MAP": return "MAP"
	var n: Dictionary = g.node
	if n.is_empty(): return "MAP"
	if n.get("central", false): return "BOSS"
	if n.get("miniboss", false): return "MINIBOSS"
	match String(n.get("kind", "")):
		"ICE": return "ICE_ADVANCED" if String(n.get("tier", "")) == "T2" else "ICE_STANDARD"
		"UPLINK": return "UPLINK"
		"SAFEHOUSE": return "SAFEHOUSE"
		"DEAD DROP": return "DEAD_DROP"
		"CONSOLE LAB": return "CONSOLE_LAB"
		"SIGNAL": return "SIGNAL_UNCLEAR"
		"EASTER EGG": return "EASTER_EGG"
	return "MAP"

## The registry's tracks for a context (aliases followed once): one track, or a pool (AUDIO-PLAYTEST-002). [] = silence.
func pool_for(ctx: String) -> Array:
	if ctx == "": return []
	var contexts: Dictionary = registry.get("contexts", {})
	var aliases: Dictionary = registry.get("aliases", {})
	var key := ctx
	if not contexts.has(key) and aliases.has(key): key = String(aliases[key])
	var v: Variant = contexts.get(key, "")
	if v is Array: return (v as Array).map(func(x): return String(x)).filter(func(x): return x != "")
	return [] if String(v) == "" else [String(v)]

## The track for a context, or "" for silence. With a pool and a Node key, the Node's own pick: made once on entry
## (not the previous Node's pick, nor a track that failed to load) and kept for the whole Node. Without a key, the
## pool's first track.
func track_for(ctx: String, node_key := "") -> String:
	var pool := pool_for(ctx)
	if pool.is_empty(): return ""
	if pool.size() == 1 or node_key == "": return String(pool[0])
	if _picks.has(node_key): return String(_picks[node_key])
	var last := String(_last_pick.get(ctx, ""))
	var choices := pool.filter(func(x): return x != last and not failed.has(x))
	if choices.is_empty(): choices = pool
	var pick := String(choices[_rng.randi_range(0, choices.size() - 1)])
	_picks[node_key] = pick
	_last_pick[ctx] = pick
	return pick

## AUDIO-PLAYTEST-002: which Node the game is in, for its pool pick ("" outside a Node). Rules state only.
static func node_key(g: Game) -> String:
	if g == null or g.node.is_empty() or g.phase in ["SELECT", "MAP", "DEAD", "SLICE_DONE", ""]: return ""
	return "%d:%d:%s" % [g.get_instance_id(), g.row, String(g.node.get("id", g.node.get("name", "")))]

func _process(delta: float) -> void:
	if game_source.is_valid():
		follow(game_source.call())
	advance(delta)

## Follow the game: crossfade if its context maps to a different track.
func follow(g: Game) -> void:
	context = context_for(g)
	request(track_for(context, node_key(g)))

## Make `id` the audible track. Same track: nothing (never restarts). The other player already holding it (a fade
## reversed mid-way): it fades back in from where it is. Otherwise the other player takes the new track from the start.
func request(id: String) -> void:
	if id != "" and failed.has(id): id = ""
	if players.is_empty(): return
	if id == tracks[active] and (id == "" or players[active].playing): return
	var other := 1 - active
	if id != "" and tracks[other] == id and players[other].playing:
		active = other
		return
	if id == "":
		active = other
		players[other].stop()
		tracks[other] = ""
		levels[other] = 0.0
		return
	var stream := _stream(id)
	if stream == null:
		failed[id] = true
		request("")
		return
	players[other].stop()
	players[other].stream = stream
	tracks[other] = id
	levels[other] = 0.0 if crossfade > 0.0 else 1.0
	players[other].play()
	starts += 1
	active = other
	_apply()

func _stream(id: String) -> AudioStream:
	if _streams.has(id): return _streams[id]
	var t: Dictionary = registry.get("tracks", {}).get(id, {})
	var path := String(t.get("path", ""))
	var s: AudioStream = null
	if path != "" and ResourceLoader.exists(path):
		s = load(path) as AudioStream
	if s == null:
		push_warning("NodeMusic: track %s (%s) could not be loaded; playing silence" % [id, path])
		return null
	if s is AudioStreamOggVorbis: (s as AudioStreamOggVorbis).loop = true
	elif s is AudioStreamWAV:
		s = s.duplicate()
		(s as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
	_streams[id] = s
	return s

## Move the fades on by `delta` seconds (called every frame; tests call it directly).
func advance(delta: float) -> void:
	if players.is_empty(): return
	var step := 1.0 if crossfade <= 0.0 else delta / crossfade
	for k in 2:
		if k == active and tracks[k] != "": levels[k] = minf(1.0, levels[k] + step)
		else: levels[k] = maxf(0.0, levels[k] - step)
		if levels[k] <= 0.0 and k != active and players[k].playing:
			players[k].stop()   # a finished fade-out stops: never two tracks left running
			tracks[k] = ""
	var want := 0.0 if (duck_query.is_valid() and bool(duck_query.call())) else 1.0
	if duck_time <= 0.0: duck = want
	else: duck = move_toward(duck, want, delta / duck_time)
	_apply()

func _apply() -> void:
	for k in 2:
		var t: Dictionary = registry.get("tracks", {}).get(tracks[k], {})
		var gain := db_to_linear(float(t.get("gain_db", 0.0)))
		var a := sin(clampf(levels[k], 0.0, 1.0) * PI / 2.0) * gain * duck   # equal-power crossfade
		players[k].volume_db = linear_to_db(a) if a > 0.00001 else -80.0

## Music volume (0..1) and mute, on the Music bus (the player's saved preference).
func set_level(level: float, is_muted: bool) -> void:
	volume = clampf(level, 0.0, 1.0)
	muted = is_muted
	apply_level()

func apply_level() -> void:
	AudioMix.set_channel(bus_name, volume, muted)

## What's playing now, for tests and the log: [{track, level, playing}] per player, and the audible track.
func audible() -> String:
	return tracks[active] if not players.is_empty() and players[active].playing else ""

func playing_count() -> int:
	return players.filter(func(p): return p.playing).size()
