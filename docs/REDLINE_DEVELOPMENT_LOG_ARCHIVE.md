

## 2026-11-28 — MAP-TIER-001b follow-up answers recorded (Claude Code)

Designer: Mini-Boss and boss stats "will be developed shortly. Use stand in encounters for now"; Tier 2 Node names after the layer-1 ICE, yes; 1 or 2 layers fixed per map, "sounds good". Recorded in Master Design (MAP-TIER-001b) and HANDOFF. Documentation only; no code change.

## 2026-11-28 — MAP-003a map visibility built (Claude Code)

Designer reminder: "the player can only see what the next layer of nodes looks like unless they extract every CRED from a node" (Core Rules §10.1, MAP-003a). The map board had drawn every Node and named its ICE on hover. Now `Game.map_visible` shows rows up to the next one, plus the BOSS; draining every layer's reserve in a Node reveals every Node within 3 steps of it (`revealed`, cleared on a new run or map). `NodeMapScreen` draws only visible Nodes and the links between them, and an unvisited Node's hover gives its type only (the Opening Node is named). Interpretations in HANDOFF. Tests: test_uplink_map 301/0 (new visibility checks: start, partial reserve, full reserve, 3-step limit, 2-layer Node, new run), test_map_uplink_ui 21/0 (hidden pins and links, type-only hover); every other suite unchanged and 0 failed (test_game 453/0, also SIM=1). Fixture shot_node_map now 6 (new `map_03_revealed`; CI count updated); shot_uplink_room 3, shot_signal_barcodes 4, shot_arch_v2_ice 42. `tests/python` OK; export_maps `--check` in step. No release.

## 2026-11-28 — MAP-003a answers: BOSS and Mini-Boss always shown (Claude Code)

Designer: "Boss and mini boss always shown"; full-drain on every layer and reveal timing confirmed. `Game.map_visible` now also always shows the Mini-Boss (category only). Recorded in Master Design and HANDOFF. Tests: test_uplink_map 341/0 (BOSS and Mini-Boss shown on all 20 maps), test_map_uplink_ui 21/0, test_map_tier 242/0, test_game 453/0, app 33/0; shot_node_map 6.

## 2026-11-28 — SIGNAL-002a recorded: the Signal plays Colonel Bogey (Claude Code)

Designer answered #27 question 1: the overlaid Signal is a hidden 1950s program that prints a song's notes; Colonel Bogey March; medium puzzle; each barcode alone decodes to one title word. Recorded in Master Design (SIGNAL-002a) and HANDOFF. Not built: reading the melody from a public-domain score was blocked in this session (a personal REDLINE environment allowing en.wikipedia.org, abcnotation.com and www.mutopiaproject.org was created and approved, but the fetch itself was denied by the session's permission check). The melody will not be transcribed from memory. Documentation only.

## 2026-11-28 — #27 questions 2–4 answered (Claude Code)

Designer accepted the recommendations: overlaid hint strip in the eye hover, full Signal on a holder page, small views texture only, the encoded string printed under the overlaid Signal (single barcodes keep their mark). Recorded in Master Design (SIGNAL-002a) and HANDOFF; built with the SIGNAL-002a encoding. Documentation only.

## 2026-11-28 — MAP-003a answers; HALCYON playtest guide updated (Claude Code)

Designer confirmed the reveal reaches every Node within 3 steps and the type-only hover (Master Design, HANDOFF). Designer asked for the guide update ahead of the build: `HALCYON_PLAYTEST_GUIDE.md` now opens with a Playtest 14 section (16-row map, MAP-003a visibility, Node types and rooms, Black Market Uplink and Clinic, CAPS, Tier 2 rows and working values, stand-in Mini-Boss and boss, Signal barcodes, CORTEX-001 and card changes since PT13); the Playtest 13 notes that this build makes wrong (eye hover wording, empty CAPS, old map, download name, slice Tier 1 route, FREE TRIAL placement) are corrected or marked. No build is cut: `config/version` stays `0.13.0-playtest.13` and the selection screen still says PLAYTEST 13 until RELEASE-002 step 1. Documentation only.

## 2026-11-28 — MAP-003a fully confirmed; SIGNAL-002a on hold (Claude Code)

Designer confirmed that past rows stay drawn, so no MAP-003a interpretation remains open. SIGNAL-002a (Colonel Bogey Signal) is on hold until the notes are received. Recorded in Master Design and HANDOFF. Documentation only.

## 2026-11-28 — CARD-COUNT-001: card count accepted (Claude Code)

Designer: 33–36 cards offered per run "works"; no change to deck targets, rewards or prices. Recorded in Master Design and HANDOFF. Documentation only.

## 2026-11-28 — GHOST-BUILD-001: ten Ghostware effects built (Claude Code)

Designer lifted the Ghostware hold and answered the edge cases (Master Design GHOST-BUILD-001). Built in `game.gd`: EXPANDED MEMORY and LONG MEMORY (`ram_total`), OVERCLOCKED BUS and BLACK MIRROR (turn BW; each layer is an encounter), BLEEDING EDGE (`draw_size`; −8 Max VITAE on purchase), NEURAL BUFFER (+6 Max VITAE, heal 6 on purchase; new `add_ghostware`, used by the Uplink), COLD STORAGE and LONG MEMORY's cost (`card_cost`), FIRST CONTACT (layer 1's leftmost ICE −2 STR), CHAOS ENGINE (`_after_card_played`, 4th play draws 1, PROGRAM installs included), BURNOUT CHIP (`pick_base_str` +2; `pulp_taken` +2 per PULP source after LETHAL, SHIELD blocks it; the V2 incoming-PULP number includes it; SHATTER still drops SLEDGE to 0). BLACK MIRROR's 10 TRACE is in a new `begin_corporation` (Core Rules §10.4), which nothing calls until a second corporation is playable. `cards.json`: the ten records `implemented` with GHOST-BUILD-001; the Uplink now sells 13. Playtest guide updated.

Tests: new `test_spec_ghostware` 73/0 (in CI; literal expectations from the approved texts and rulings; a mutation of OVERCLOCKED BUS and of CHAOS ENGINE each failed). Unchanged and 0 failed: test_game 453 (also SIM=1), adp 17, signal_carbon 693, arch_v2_ice 210, coverage 511, batch3 125, batch4 77, app 33, parity 4,017, csa_cards 557, CSA-04 47, spec PROBE 32, BURNED 29, PIVOT 54, CORTEX 26, card review 16, UI-TYPO-002 172, inspector 59, UI-PROTOCOL-001 135, note 56, PT13 10, uplink_map 341, map_uplink_ui 21, map_tier 242. Canonical checks: validate_cards VALID, gen_card_docs `--check` in step (no block changed), export_maps `--check` in step, `tests/python` 88 OK. Fixtures: uplink_room 3, node_map 6, arch_v2_ice 42, signal_barcodes 4, ui_protocol_001 6, cred_cost 4/0. No release.

## 2026-11-28 — GHOST-BUILD-001 interpretations confirmed; icon status corrected (Claude Code)

Designer confirmed the three GHOST-BUILD-001 interpretations (Master Design). Correction: the earlier note that all 13 Ghostware for sale show initials was wrong. The designer's 30 icons were imported on 2026-11-27 (`15b281b`, `godot/assets/concept/ghostware/`), and all ten new Ghostware have one; an Uplink capture shows BURNOUT CHIP and LONG MEMORY painted. Only HEARTBEAT, MINIMAL INSTALL and ONE-TRICK lack an icon among those for sale (also missing: DEDUPLICATOR, AD BLOCKER and the IRONWATCH and LUCIDA sets). HANDOFF and the playtest guide corrected. Documentation only.


## 2026-11-28 — BLACK MIRROR stays for sale (Claude Code)

Designer: sell BLACK MIRROR in Playtest 14 even though its TRACE drawback can't trigger with one corporation. Recorded in Master Design and HANDOFF; no code change.


## 2026-11-28 — CRED-RESERVE-001: reserves rolled per run (Claude Code)

Designer approved a reserve formula: round(base × 0.8–1.2) per layer, rolled once per run when the map is built (`IceDB.RESERVE`, `Game._roll_reserves`, seeded by the run seed and map, not the gameplay RNG). Bases from ICE Corp 1 §8.2 with PACE-008: Opening 23 fixed, Tier 1 15 / 23, Tier 2 23 / 30 (corrects the 15 / 20 built earlier today, which missed PACE-008's +50%), Mini-Boss and boss stand-ins 53 shared across their layers. Measured over all routes of the 20 maps (10 seeds each): average route reserves about 285 CRED per corporation (249–342), up from about 220. Tests: test_map_tier 266/0 (reserves in range on every layer of all 20 maps; same seed same reserves; different seeds differ; slice map fixed; a ±50% mutation failed 21 checks). Docs: Master Design, ICE Corp 1 amendment row, ARCHITECTURE, HANDOFF, playtest guide.


## 2026-11-28 — UPLINK-CAPS-001: CAPS in the painted vials (Claude Code)

Designer direction: put the three CAPS over the Uplink's three painted vials. `UplinkRoom` (`uplink_room.gd`): the drawn fuse bank is removed; each CAP offer is a hotspot over a painted vial whose liquid is recoloured from the CAP art (colour sampled from the art, its cream symbol cut out of it), with a two-line price tag on the shelf lip; sold CAPS drain their vial and the tag reads SOLD; purchase, replacement dialog and hover are unchanged. Fixture `shot_uplink_room` gains `uplink_04_cap_vials` (bought and hovered; CI count 3 → 4). Captures for review in `docs/visual/fixtures/uplink-caps-001/`. Master Design, UI Bible note and HANDOFF record the change as PROPOSED pending the designer's review. Tests: test_map_uplink_ui 21/0; every suite 0 failed; shot_node_map 6, shot_arch_v2_ice 42.


## 2026-11-28 — MEMORY-LANE-001: MEMORY LANE built for the first mini-boss playtest (Claude Code)

Designer brief: HALCYON's row-9 Mini-Boss stand-in becomes MEMORY LANE (MINIBOSS-002). Engine (`ice.gd`, `game.gd`): `MEMORY_LANE` (FORTRESS 8; S2 compound TRACE 2 + SPAM; S5 DEADLOCK ×2; signature FOND MEMORIES), `IceDB.MINIBOSS`, the map's Mini-Boss Node as one encounter; FOND MEMORIES counted once per completed response in `response_finish` (`resp_open` guard; skipped turns and the PARTING SHOT excluded), inserting 2 MEMORY through the ordinary INSERT; MEMORY's −2 SHIELD per copy in hand in `_end_turn_effects`; `_miniboss_rewards` (3 rare cards, Ghostware, CAP; CRED amount undefined, 0); `new_run` clears temporary zones. Data: `MEMORY` Bloatware record (unplayable, MINIBOSS-002 / MEMORY-LANE-001). V2 screen: album lamps on the ICE panel's status strip, a MEMORY SHIELD forecast beside the SHIELD meter, borrowed DOORBELL CAM avatar; `VisibleStateAdapter.incoming` now adds BURNOUT CHIP's +2 (missed in GHOST-BUILD-001). Records: Master Design, MINIBOSSES build note, ARCHITECTURE, HANDOFF (results, gap, interpretations), playtest guide.

Tests: new `test_spec_memory_lane` 245/0 (in CI; mutations of the cadence and the SHIELD floor failed 9 and 2 checks); new `shot_memory_lane` 4 shots, 0 failures (in CI); `test_csa_cards` 577/0 and Python 88 OK (MEMORY added to the snapshot exceptions and the record count); `test_uplink_map` 341/0 (the Mini-Boss is one layer). Unchanged and 0 failed: test_game 453 (also SIM=1), adp 17, signal_carbon 695, arch_v2_ice 210, coverage 511, batch3 125, batch4 77, app 33, parity 4,017, CSA-04 47, PROBE 32, BURNED 29, PIVOT 54, CORTEX 26, card review 16, UI-TYPO-002 172, inspector 59, UI-PROTOCOL-001 135, note 56, PT13 10, map_uplink_ui 21, map_tier 266, ghostware 73. Canonical checks VALID / in step. Fixtures: node_map 6, uplink_room 4, arch_v2_ice 42, signal_barcodes 4, ui_protocol_001 6, cred_cost 4/0. Scripted playtest (`playtest_memory_lane.gd`): rush 7/8 cleared, stay 0/8 survived; details in HANDOFF. No release.


## 2026-11-28 — UPLINK-CAPS-001 approved (Claude Code)

Designer: "Vials look great." Recorded in Master Design, the UI Bible note and HANDOFF; issue #28 updated. Documentation only.

## 2026-11-29 — HALCYON-REVEAL-001: MEMORY LANE and THE HEARTH encounter reveals (Claude Code)

Designer brief: two full-screen SHMUP-style motion-typography reveals, one reusable component. New `EncounterReveal` (`encounter_reveal.gd`) plays configurations from `VasTokens.ENCOUNTER_REVEAL` (`REVEAL_RED`, `REVEAL_PX`): HALCYON_SENTINEL (WARNING · HALCYON SENTINEL / ACTIVATED · MEMORY LANE; 2.80 s, reduced 1.75 s) and HALCYON_CORE (WARNING · HALCYON CORE INTELLIGENCE / ACTIVATED · THE HEARTH and the ICE formation; 3.70 s, reduced 2.10 s). Seven stages with black-only separations; each text envelope reaches zero before its stage ends and only the current stage's group is drawn; red and black only until the identity, which arrives in peak red and settles into CHROME-001's pearl / slate / teal. Reused: the V2 encounter screen's overlay layer and stage transform, the EventFlyout queue (new `hold()` / `release()`), Jost (UI-TYPO-001), `VasTokens.contrast`, FriendlyMusic effect routing, the live IceLane for the formation order, the screen's reduced-motion setting. `IceEncounterSandbox`: trigger from Node metadata once per entry (`_check_reveal`), input lock (`_input`, `_unhandled_input`, END TURN / END RUN / aim / CAPS / drop guards), music paused for the cues, cancel on hide / new run / free, `finish_reveal()` for fixtures, and an identity plate in the header. `shot_memory_lane` now skips to the end of the reveal before its encounter frames. No rules, data or map change.

Tests: new `test_halcyon_reveal` 379/0 (in CI: wording, stage order and durations, palette, contrast, 2 ms sampling of both timelines in both modes for one group at a time and black-only separations, fit at six resolutions, metadata triggers, no disclosure before entry, input lock with pushed clicks and keys, duplicate triggers, flyout queue resumption, unchanged rules state and RNG, formation order from the live lane, cancellation, the app's map → encounter path). New `shot_halcyon_reveal` 33 frames, 0 failures (in CI; pixel checks). Unchanged and 0 failed: test_game 453, adp 17, signal_carbon 695, arch_v2_ice 211, coverage 511, batch3 125, batch4 77, app 33, parity 4,017, CSA cards 577, CSA-04 47, PROBE 32, BURNED 29, PIVOT 54, CORTEX 26, card review 16, UI-TYPO-002 172, inspector 59, UI-PROTOCOL-001 135, note 56, PT13 10, uplink_map 341, map_uplink_ui 21, map_tier 266, ghostware 73, memory_lane 245. Fixtures: arch_v2_ice 42, cred_cost 4/0, ui_protocol_001 6, uplink_room 4, node_map 6, signal_barcodes 4, memory_lane 4/0, UI-TYPO-002 event fixture 32 PASS. Records: UI Bible §2c, Master Design, ARCHITECTURE, HANDOFF (interpretations, THE HEARTH's real ICE still WAITING). No release.

## 2026-11-29 — BOSS-AVATAR-001: boss avatars installed (Claude Code)

Designer: replace the placeholder boss avatars before a build; bosses are always LETHAL, so one image serves cheery, wary and lethal. Four designer images, padded bottom-left to square and downscaled to 576 px (Lanczos), installed as `avatars/<ID>_{cheery,wary,lethal}.png` for MEMORY_LANE, THE_HEARTH, SMART_SPEAKER and THERMOSTAT (manifest with source and output hashes). `ice.gd`: MEMORY LANE's presentation-only `art` override (DOORBELL CAM) removed, so its panel finds its own avatar by id; no rules change. The three Central Node ICE aren't in the engine yet, so only MEMORY LANE changes in play. Tests: `test_halcyon_reveal` 419/0 (12 avatar files present, 576 px, moods identical; MEMORY LANE's panel shows its own file in every mood); every other CI suite unchanged and 0 failed (test_game 453, adp 17, signal_carbon 695, arch_v2_ice 211, memory_lane 245, UI-TYPO-002 172, …); fixtures shot_memory_lane 4/0, shot_halcyon_reveal 33/0, shot_arch_v2_ice 42; canonical checks VALID, Python OK. Captures in `memory-lane-001` and `halcyon-reveal-001` refreshed. No release.

## 2026-11-29 — RELEASE-002: HALCYON PLAYTEST 14 prepared (Claude Code)

Designer: "cut a build". Step 1: `config/version` 0.14.0-playtest.14; the selection screen line reads HALCYON PLAYTEST 14; `HALCYON_PLAYTEST_GUIDE.md` marked as the Playtest 14 build, with the encounter reveals and MEMORY LANE's avatar added; `REDLINE_CORE_LOOP_CHECKLIST.md` gains a Playtest 14 section (map, Uplink, Tier 2, MEMORY LANE, both reveals). The cut, CI run and artifact are recorded after CI passes.

## 2026-11-29 — RELEASE-002: HALCYON PLAYTEST 14 cut (Claude Code)

CI passed on the prep commit `18692e2` ([run 748](https://github.com/Punkwork/REDLINE/actions/runs/46208483651)); `release` fast-forwarded a6f4476 → 18692e2; the release run passed ([run 749](https://github.com/Punkwork/REDLINE/actions/runs/46209349548)) and uploaded `PANOPTICON-HALCYON-PLAYTEST-14-0.14.0-playtest.14-Windows-x86_64` (6 files; [artifact](https://github.com/Punkwork/REDLINE/actions/runs/46209349548/artifacts/15289365994), expires 2026-12-13). Tag `playtest-14` created by the designer as a GitHub release; verified on `18692e2` (= `release`).

## 2026-11-29 — PT14-FB-001: Playtest 14 interface fixes (Claude Code)

Designer feedback on Playtest 14. (1) `card.gd`: the HOVER-001 view uses an absolute z (350) so it draws above the app's dialogs (overlay 300, pinned inspector 310); the reward cards drop their tooltip and show changed key-card estimates under the card (`main.gd`). (2) `main.gd` `_overlay_select`: settings and the ad in a 560 px column beside the Rustler portraits. (3) `ice_panel.gd`: the LETHAL lens starts right-aligned under the name plate and, once the key rows settle, slides left of any key or reel it would cross (`key_rects`, `_place_lens`). New `test_pt14_feedback` (in CI). CORTEX display (4) and the stall fix (6) recorded as proposals for the designer; SKELETON KEY (5) follows as SKELETON-KEY-001. No rules change.

## 2026-11-29 — SKELETON-KEY-001: SKELETON KEY built (Claude Code)

Designer decision: a general Icepick, SKELETON KEY, replacing the CARD-003 rare of the same name; in the Generalist starter instead of GHOST SIGNAL and RIOT's instead of one PROBE (ECHO and VECTOR to be decided). `cards.json`: new record (1 BW, 2 RAM, STARTER, `skeleton` {str 0, cost 2, n 3, max_str 0}; wording says ICE of any type whose STR is 0, visible subroutines, STR can't be raised), starters, out of the core pool. `game.gd`: `can_skeleton`, `use_skeleton` (pay, uninstall, optional card_break on one ICE at STR 0) and `finish_card_break`. V2: CRT key (`rig_bay.gd`), `EncounterController.request_skeleton` / `request_finish_break`, the plaque's DONE. Tests: new `test_spec_skeleton_key` 65/0 (in CI); `test_csa_cards` records the replacement and the two starter changes; Python register RIOT PROBE 3; `test_spec_burned` adds its own GHOST SIGNAL; `test_spec_memory_lane` checks the Generalist's 3 rares and RIOT's 2 shared rares. Docs: generated card blocks, Core Rules §13, Rustlers and Card Pools history, Master Design, HANDOFF.

## 2026-11-29 — Rules batch: DEADLOCK calls home, CORTEX readout, BOOST-002, RECHARGE-001, ICE types, Icepick type line; SKELETON KEY revised (Claude Code)

Designer decisions (Master Design). Engine (`game.gd`): DEADLOCK-CALLS-HOME-001 (`deadlock_key`; a DEADLOCK's `calls` in `_effect_value_base`, counted in `response_step`, added as TRACE in `_apply_effect`, doubled on a LETHAL ICE); BOOST-002 (boosts no longer reset each turn or layer; SHATTER's penalty still ends with its encounter); RECHARGE-001 (`recharge` on every HALCYON ICE in `ice.gd`; a recharging ICE queues no subroutines in `_begin_response`; cleared in `response_finish`). Cards: SKELETON KEY back to RARE and the core pool; GHOST SIGNAL restored; SKELETON KEY added (Generalist 13, RIOT 16). UI: `CardDB.icepick_type` and ICEPICK (TYPE) on the V2 card face, inspector and reward card; CORTEX readout and incoming CORTEX (`CortexReadout`); RECHARGING plate (`IcePanel.recharge_plate`); DEADLOCK rule text and forecast. Docs: Core Rules §4.2, §5.1, §5.2, §13 and a 2026-11-29 Later amendments table; UI Bible note; HANDOFF (recharge periods, the FORTRESS revision proposal, interpretations). Tests run after the build (designer: changes first, then build, then test); results in the next entry.

## 2026-11-29 — Rules batch tested (Claude Code)

New `test_spec_rules_20261129` 60/0 (in CI): DEADLOCK calls 0,1,2,3,4 (one DEADLOCK) and 0,2,4,6 (two); a broken one stops; LETHAL doubles; the count restarts each layer; the forecast and key text show it; every ICE's recharge period is in its tier's range; COOKIE WALL fires on responses 1 and 3 and recharges on 2 and 4, still counting as responses; a recharging DEADLOCK neither calls nor counts; boosts survive the next turn and the next layer; Icepicks name their ICE type on the inspector and the card face; CORTEX readout and incoming CORTEX. Updated for the new rules or deck: `test_core_loop` (BOOST-002), `test_arch_v2_ice` and `shot_arch_v2_ice` (fetch the TUMBLER Icepick from the 13-card deck), `test_csa04_consumers` (SKELETON KEY may be sold), `test_csa_cards` and the Python register (13/16-card starters, SKELETON KEY a shared RARE). All CI suites 0 failed (test_game 455, also SIM=1; the Generalist bot now clears 5/30 slice runs, was 0/30); fixtures arch_v2_ice 42, memory_lane 4/0, halcyon_reveal 33/0, node_map 6, uplink_room 4, signal_barcodes 4, ui_protocol_001 6, cred_cost 4/0, UI-TYPO-002 32 PASS; canonical checks VALID, Python OK. No release.

## 2026-11-29 — ICE-TYPE-002: FORTRESS revision built (Claude Code)

Designer: "2-3 subroutines, deadlock counts, leave memory lane for now." `ice.gd`: COOKIE WALL STR 9 (TRACE 2 ▸ PULP 2 · PULP 3 · DEADLOCK); AUTO-RENEW STR 9 (HARDEN 1 · PULP 2 + −1 BW · DEADLOCK ×2); TERMS OF SERVICE STR 11 (INSERT SPAM + PULP 2 · RETALIATE 2 · DEADLOCK ×2); SMART LOCK STR 12 (PULP 4 · DEADLOCK, split from one compound subroutine: interpretation); PANIC ROOM STR 11; DEADBOLT STR 12; MEMORY LANE unchanged. Docs: Core Rules §5.1 and the 2026-11-29 table, ICE Corp 1 Later amendments, Master Design, HANDOFF. Tests updated for the new subroutine indices (test_arch_v2_ice, test_ui_protocol_001, test_spec_pivot uses MEMORY LANE as its five-subroutine FORTRESS, test_spec_skeleton_key) and the Tier 2 FORTRESS values (test_map_tier). All CI suites 0 failed; SIM=1 449/0 (fewer per-subroutine checks); the Generalist bot now clears 18/30 slice runs (5/30 before this revision, 0/30 before today's rules): a balance signal for the designer. Fixtures all pass; canonical checks VALID. No release.

## 2026-11-29 — RELEASE-002: HALCYON PLAYTEST 15 prepared (Claude Code)

Designer: "cut a build". Step 1: `config/version` 0.15.0-playtest.15; the selection screen reads HALCYON PLAYTEST 15; the guide gains a Playtest 15 section (boosts, recharge, DEADLOCK calls home, FORTRESS revision, SKELETON KEY, CORTEX readout, Icepick type, PT14 fixes); the core-loop checklist gains a Playtest 15 section. The cut follows once CI passes.

## 2026-11-29 — RELEASE-002: HALCYON PLAYTEST 15 cut (Claude Code)

CI passed on the prep commit `76bc545` ([run 766](https://github.com/Punkwork/REDLINE/actions/runs/46227710705)); `release` fast-forwarded 18692e2 → 76bc545; the release run passed ([run 767](https://github.com/Punkwork/REDLINE/actions/runs/46228564316)) and uploaded `PANOPTICON-HALCYON-PLAYTEST-15-0.15.0-playtest.15-Windows-x86_64` ([artifact](https://github.com/Punkwork/REDLINE/actions/runs/46228564316/artifacts/15297167848), expires 2026-12-13). Tag `playtest-15` is the designer's (optional).
