# AUDIO-PLAYTEST-001 — node music evidence (Claude Code, 2026-12-01)

## Asset locations (found, not regenerated)
- **Runtime OGG (played):** `godot/audio/music/reverend_hammer/PANOPTICON_loop_01.ogg` … `_10.ogg`, imported with `loop=true`.
- **WAV production masters (kept, not exported):** `assets/audio/reverend_hammer/masters/PANOPTICON_loop_01.wav` … `_10.wav`.
- **Manifests:** `assets/audio/reverend_hammer/transfer.csv` (ID, archive member, path, SHA-256) and `loop_manifest.csv` (the source cue sheet).
- **Archives:** `PANOPTICON_OGG_Loops.zip` and `PANOPTICON_WAV_Loops.zip` aren't in the repository or the session workspace. Only their verified members are (ASSET-PIPELINE-001, `c64a7d9`). No substitute audio was made.

## Measurements (`loop_analysis.json`, `tools/analyze_music_loops.py`)
- **Loudness:** −16.2 to −16.9 LUFS integrated, loudness range 0.4–0.8 LU, true peak −5.3 to −6.9 dBFS. `node_music.json` gain brings each to −17 LUFS (cuts of −0.1 to −0.8 dB; no boost, no clipping risk).
- **Loop seam:** the jump between the last and first sample of each runtime OGG is 0.05–0.62× the 99th-percentile sample-to-sample step, so there's no waveform click at the wrap. Whether each loop's phrase wraps musically is for listening.
- **Godot:** each OGG loads as a looping `AudioStreamOggVorbis`. A player sought to 50 ms before the end is still playing 30 frames later (it loops rather than stops).

## Behaviour tested (`godot/tests/test_audio_node_music.gd`, 119/0, in CI)
Registry: ten contexts, ten different loops, masters present, loudness gains. Context from rules state for every phase and Node type, puzzles included. Crossfade 2 s from the data, equal-power curve, never more than two players, one once a fade ends. A fade reversed half-way resumes without a restart. Same track, no restart. Ducking during encounter reveals. Silence on the select screen and when a run ends. A rules-engine run: map, Opening Node across turns, responses, BREACH, PARTING SHOT and reward (one start), back to the map, row 9's two-layer Tier 2 Node across both encounters (one start), SENTRY, CENTRAL INTELLIGENCE, defeat (fades out), a new run (map again), the rooms of map 0 rows 2–8 and the ICE-PUZZLE-001 Nodes. Missing-file fallback (silent, no retry). In the app: one controller; the placeholder stems stay silent; three settings rows (Music, Sound effects, NUL/REM voice) drive their own buses only; all three persist to the next session.

## Not covered by headless tests
Actual audibility, crossfade feel, the loops' musical seams and the track choices need a listening playtest. The headless audio driver mixes nothing audible.
