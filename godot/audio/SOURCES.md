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

### AUDIO-PLAYTEST-001 · Node music assignments (experimental, 2026-12-01)

The registry [`godot/data/node_music.json`](../data/node_music.json) holds these assignments and is their only home: change a context's track there, with no code change. The picks come from measurements, not a listening session: brightness (spectral centroid and high share), density (onsets per second) and low end ([analysis](../../docs/architecture-v2/evidence/audio-playtest-001/loop_analysis.json), `tools/analyze_music_loops.py`). They need the designer's listening review.

| Context | Loop | Why (measured) |
|---|---|---|
| Network map | RH-004 | The longest loop (36.6 s), so it repeats least on the screen heard most; bright, medium density |
| Standard ICE Node (Opening, Tier 1, ICE-PUZZLE-001) | ~~RH-001~~ the Natty Adams pool (AUDIO-PLAYTEST-002, below) | Brightest, medium density |
| Advanced ICE Node (Tier 2) | ~~RH-006~~ the Alpha 60 pool (AUDIO-PLAYTEST-002, below) | Bright, busier (5.4 onsets/s), long (34 s) |
| Mini-boss (SENTRY) | ~~RH-009~~ NA-11 (AUDIO-PLAYTEST-002, below) | Heaviest low end, dark |
| Corporation boss (CENTRAL INTELLIGENCE) | ~~RH-010~~ A60-11 (AUDIO-PLAYTEST-002, below) | Dark, the densest and most dynamic |
| BLACK MARKET UPLINK | RH-005 | Darkest, dense, few highs: murky |
| CONSOLE LAB | RH-002 | Bright, fast pulse |
| SAFEHOUSE | RH-007 | The sparsest (3.0 onsets/s): calmest |
| DEAD DROP | RH-008 | Dark and quiet (lowest peak) |
| SIGNAL UNCLEAR | RH-003 | Mid-bright, slow pulse |

The EASTER EGG isn't in the brief and uses the map loop (registry alias; confirmed by the designer 2026-12-01). Loudness: all ten measure −16.2 to −16.9 LUFS integrated, and each entry's `gain_db` brings it to −17 LUFS. The archives themselves (`PANOPTICON_OGG_Loops.zip`, `PANOPTICON_WAV_Loops.zip`) aren't in the repository or this workspace. Their extracted members are, verified by the SHA-256 values above.

## PANOPTICON · Alpha 60 loop pack (AUDIO-PLAYTEST-002)

Twelve OGG Vorbis loops (44.1 kHz stereo) supplied by the designer on 2026-12-01 as `PANOPTICON_ALPHA60_OGG_LOOPS.zip` (SHA-256 `03434575fd2143c2a95a81a347335f7b82f66dd8e4ac04a67e736b3d7d83c416`), "for Tier 2 encounters and the HEARTH", with a cue sheet (`LOOP_MANIFEST.csv`, kept unchanged at [`assets/audio/alpha60/loop_manifest.csv`](../../assets/audio/alpha60/loop_manifest.csv)). No WAV masters came with the pack, so the registry's `master` is empty for these tracks. The delivery doesn't name the source recording.

Checks (2026-12-01): every file's sample count equals the cue sheet's `sample_frames` (672,000 / 1,008,000 / 1,344,000); each loops over the whole file (loop start 0); the wrap from the last sample to the first is smaller than the file's 99.9th-percentile sample step (no click). Integrated loudness (ffmpeg ebur128) sets each `gain_db` to the −17 LUFS target.

The six loops placed are in `godot/audio/music/alpha60/`. The other six are kept out of the build until the designer places them; their cue-sheet labels suggest the map, Dead Drop, Signal Unclear, Safehouse and reward slots.

| File | Track | SHA-256 (12) |
|---|---|---|
| `01_BOOT_SEQUENCE.ogg` | — (not placed yet) | `8199764f98bc` |
| `02_CORPORATE_UPLINK.ogg` | — (not placed yet) | `1bf04ddd409a` |
| `03_ICE_CONTACT.ogg` | A60-03 | `f82e3b152797` |
| `04_COUNTERMEASURE.ogg` | A60-04 | `94268d7f5f9f` |
| `05_DEAD_DROP.ogg` | — (not placed yet) | `09a06a0574f5` |
| `06_REACTIVATION.ogg` | A60-06 | `c4fa05de9478` |
| `07_LOCKDOWN.ogg` | A60-07 | `a181014c11b7` |
| `08_SIGNAL_UNCLEAR.ogg` | — (not placed yet) | `2acb382fcd1b` |
| `09_BREACH_PROTOCOL.ogg` | A60-09 | `086c0aed7c8f` |
| `10_SAFEHOUSE.ogg` | — (not placed yet) | `b87576f02401` |
| `11_ALPHA_60.ogg` | A60-11 | `73cb436aa3a2` |
| `12_AFTERIMAGE.ogg` | — (not placed yet) | `8c4d8e24b48d` |

| Context | Loops | Why |
|---|---|---|
| Advanced ICE Node (Tier 2) | pool A60-03, A60-04, A60-06, A60-07, A60-09 | The five combat loops (cue sheet: Standard ICE, Escalating ICE, Encounter buildup, High pressure combat, Combat / breach). Each Tier 2 Node picks one on entry, never the previous Tier 2 Node's |
| Corporation boss (THE HEARTH) | A60-11 | Cue sheet: "Boss / climax" |

## PANOPTICON · Natty Adams loop pack (AUDIO-PLAYTEST-002)

Twelve OGG Vorbis loops (44.1 kHz stereo) supplied by the designer on 2026-12-01 as `PANOPTICON_NATTY_ADAMS_OGG_LOOPS.zip` (SHA-256 `b624dd65ea781c5fbda92776f6b8b8b7442c5cf0b1a0b6fc68f8f93012566620`), "for the tier 1 encounters and the sentry", with the cue sheet inside the zip (kept unchanged at [`assets/audio/natty_adams/loop_manifest.csv`](../../assets/audio/natty_adams/loop_manifest.csv)). OGG only, so `master` is empty. Same checks as the Alpha 60 pack: sample counts equal the cue sheet (651,078 / 1,302,156), whole-file loops, clean seams. Loudness ranges from −20.1 to −16.2 LUFS, and `gain_db` brings each placed loop to −17. The six placed loops are in `godot/audio/music/natty_adams/`.

| File | Track | SHA-256 (12) |
|---|---|---|
| `01_NATTY_BOOT_SEQUENCE.ogg` | — (not placed yet) | `280131b02cb5` |
| `02_NATTY_CORPORATE_UPLINK.ogg` | — (not placed yet) | `f846c1319d43` |
| `03_NATTY_ICE_CONTACT.ogg` | NA-03 | `de928c0a756d` |
| `04_NATTY_COUNTERMEASURE.ogg` | NA-04 | `41420011566b` |
| `05_NATTY_DEAD_DROP.ogg` | — (not placed yet) | `ac4fe833a1e5` |
| `06_NATTY_REACTIVATION.ogg` | NA-06 | `69b156d4ab16` |
| `07_NATTY_LOCKDOWN.ogg` | NA-07 | `d4739a8a1773` |
| `08_NATTY_SIGNAL_UNCLEAR.ogg` | — (not placed yet) | `b22d506e62a7` |
| `09_NATTY_BREACH_PROTOCOL.ogg` | NA-09 | `b0435767bef2` |
| `10_NATTY_SAFEHOUSE.ogg` | — (not placed yet) | `5016fd34fdb8` |
| `11_NATTY_ADAMS.ogg` | NA-11 | `b2994a5aca74` |
| `12_NATTY_AFTERIMAGE.ogg` | — (not placed yet) | `acbbc8baa880` |

| Context | Loops | Why |
|---|---|---|
| Standard ICE Node (Opening, Rustler starts, Tier 1, ICE-PUZZLE-001) | pool NA-03, NA-04, NA-06, NA-07, NA-09 | The five combat loops, mirroring the Tier 2 pool |
| Mini-boss (SENTRY) | NA-11 | Cue sheet: "Boss / climax" |

