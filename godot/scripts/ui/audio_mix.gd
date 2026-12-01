class_name AudioMix
extends RefCounted
## AUDIO-PLAYTEST-001: the three player-facing audio channels, each its own bus sending to Master, so the settings can
## set them apart: Music (NodeMusic's node loops), SFX (effects, the strike chime and other alarms, reveal cues) and
## Voice (NUL/REM). Buses are created at runtime when missing (no project-settings or bus-layout change). A player whose
## bus doesn't exist yet plays on Master, so standalone screens keep working.

const MUSIC := &"Music"
const SFX := &"SFX"
const VOICE := &"Voice"

static func ensure(bus: StringName) -> int:
	var i := AudioServer.get_bus_index(bus)
	if i < 0:
		AudioServer.add_bus()
		i = AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, bus)
		AudioServer.set_bus_send(i, &"Master")
	return i

static func ensure_all() -> void:
	for b in [MUSIC, SFX, VOICE]: ensure(b)

## Volume 0..1 (linear) and mute for one channel.
static func set_channel(bus: StringName, level: float, muted: bool) -> void:
	var i := ensure(bus)
	var v := clampf(level, 0.0, 1.0)
	AudioServer.set_bus_volume_db(i, linear_to_db(v) if v > 0.0 else -80.0)
	AudioServer.set_bus_mute(i, muted)

static func level(bus: StringName) -> float:
	var i := AudioServer.get_bus_index(bus)
	return db_to_linear(AudioServer.get_bus_volume_db(i)) if i >= 0 else 1.0

static func is_muted(bus: StringName) -> bool:
	var i := AudioServer.get_bus_index(bus)
	return i >= 0 and AudioServer.is_bus_mute(i)
