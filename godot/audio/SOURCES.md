# Audio provenance

## ADP-001 Phase 1 placeholder audio

Original synthesis using the Python standard library in `tools/synthesize_adp_audio.py`. No external audio, samples, or generated voice were used for these files.

| Source file | Synthesis |
|---|---|
| `music/corporate.wav` | Sustained sine organ harmony and exponentially decaying service-bell harmonics |
| `music/rustler.wav` | Saturated low oscillator plus relay-like pulses |
| `music/drone.wav` | Low sustained oscillator pair with slow amplitude movement |
| `music/strike-chime.wav` | Three staggered, fading oscillator notes derived from the corporate melody |

The three music files are 8.0-second, 22,050 Hz mono PCM loops with the same bar grid.

| Sound effect | Synthesis |
|---|---|
| `sfx/seat.wav` | Damped low ring and secondary contact click |
| `sfx/pick-drag.wav` | Two overlapping filtered noise scrapes |
| `sfx/break.wav` | Low relay clunk and bright contact rebound |
| `sfx/end-turn.wav` | Short two-stage toggle click |
| `sfx/bloat.wav` | Two filtered noise bursts resembling a tape tear |

Mechanical sound effects use seeded filtered noise and short damped resonances. The same generator produces every WAV.

The review MP3 in `docs/visual/fixtures/adp-001/` is an in-engine recording of these sources made by `godot/tests/shot_adp.gd` and encoded with FFmpeg/libmp3lame. The capture moves through Friendly, two Cracking levels, Strike 1, and Mask Off.

## Reverend Hammer · Experimental Loop Pack V1

**AUDIO-PLAYTEST-001** covers RH-001 through RH-010, in loop-number order. The source recording is *Datapop 2012 – TouchBoy – Reverend Hammer*. Rights designation is designer-owned music. The ten excerpts are atmospheric soundtrack candidates for listening tests. Each runtime OGG imports with full-stream repeat enabled. Scene selection and soundtrack placement await listening review.

The [transfer manifest](../../assets/audio/reverend_hammer/transfer.csv) pairs each ID with the original filename, runtime or master path, and SHA-256. The [source cue sheet](../../assets/audio/reverend_hammer/loop_manifest.csv) preserves start, end, duration in seconds and the supplied spectral similarity score. Both archives contained the same cue sheet.

| Original archive | SHA-256 |
|---|---|
| PANOPTICON_OGG_Loops.zip | `e6eee1e64e7cc2934a89a85760d36ff9f13715ffb61459167461595a097e0f7f` |
| PANOPTICON_WAV_Loops.zip | `c1869880c532da112e9dba416b5885879c3db27bccb62b822e73f8b4ba927543` |
