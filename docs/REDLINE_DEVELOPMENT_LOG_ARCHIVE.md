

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

## 2026-11-29 — RAM-UI-001: PROGRAM RAM on the card and in the inspector (Claude Code)

Designer (Playtest 15): "The ram should be visible on both the card and the hover menu." Confirmed: the V2 card face (`card_view.gd`) drew only BW and CRED, and the inspector (`key_inspector.gd`) cost line only BW, CRED and TRACE; the Inspector contract (`CardDB.inspector_model`) didn't carry RAM. Built: `costs.ram` in the contract, `ram` in the V2 card model, a teal RAM chip on the card face and "· N RAM" in the inspector. `test_csa04_consumers` gains checks that every PROGRAM's record RAM reaches the card model, that the inspector names FORTRESS ICEPICK's 1 RAM and that a SCRIPT's names none. All 30 headless test scripts in the CI list pass (0 failed, no script errors; e.g. `test_game` 449/0, parity 4531/0); Python checks pass. Visually checked with a local render (FORTRESS ICEPICK, BASIC EXTRACTOR, RAM UPGRADE, PROBE and the inspector). Also confirmed for the designer, no change: the opening COOKIE BANNER has one DEADLOCK (REJECT ALL's; ACCEPT ALL has none, REJECT-001), and BREACH needs it broken. Interpretations to confirm: HANDOFF.

## 2026-11-29 — UPLINK-UI-001, MAP-004, MAP-UI-002, EASTER-EGG-001 coded, untested (Claude Code)

Designer's 11 Playtest 15 requests for the Uplink and the map (quoted in Master Design). Per the designer, no tests were run and nothing is committed until the go-ahead. Coded: `uplink_room.gd` (DECK key and deck viewer via `ChoiceOverlay`, `StatChip`, `CortexPips` and the Clinic result panel), `visible_state_adapter.gd` (`pile_models(…, "run")`, SENTRY / CENTRAL INTELLIGENCE in the place line), `choice_overlay.gd` (up to 10 cards a row for a whole deck), `map003_generator.py` (`gen6`, `v6_check`, `v6_json`), `export_maps.py` (exports V6), `game.gd` (Node grid column, EASTER EGG Node and `claim_easter_egg`, EASTER EGG always visible, SENTRY reward note), `node_map_screen.gd` (grid-column layout, wording, EASTER EGG pin), `node_room_screen.gd` and `main.gd` (EASTER EGG room), `encounter.gd` (legacy tier line). Core Rules §8.3 and §10.1, UI Bible, HANDOFF updated. The map file is not regenerated yet (that runs the generator). Interpretations to confirm: Master Design.

## 2026-11-29 — HEARTH-001 built; Playtest 15 Uplink and map work tested (Claude Code)

Designer brief: THE HEARTH replaces the row-16 stand-in (Master Design HEARTH-001). Built: `ice.gd` (SMART SPEAKER, THERMOSTAT, THE HEARTH; `IceDB.BOSS`, `BOSS_VICTORY_CRED`; boss reserve 80), `game.gd` (one-layer boss Node; GUARD: `_link_guards`, `guard_for`, `guard_live`, `_guard_check`, `_inert`; every break path stops on a fatal GUARD hit; BREACH heal; `_central_rewards`, `_payload_offer`, `choose_payload`, PAYLOAD phase; barcode moved from BREACH to survived completion; completion runs once), presentation (`visible_state_adapter.gd` GUARD rules and link badges, `ice_key.gd` shield glyph and link badge, `ice_encounter_sandbox.gd` GUARD hit / heal rising feedback, `main.gd` payload screen). Found and fixed while testing: a repeated completion call re-rolled the card reward and could pay the clean-Node bonus twice.

The designer's brief asked for the required checks, so the UPLINK-UI-001 / MAP-004 / MAP-UI-002 / EASTER-EGG-001 work (coded untested earlier today) was tested with it: maps regenerated with `gen6` (50 of 50 generated maps pass `v6_check`; 20 exported). Tests updated for the new boss and map: `test_map_tier`, `test_uplink_map`, `test_map_uplink_ui` (EASTER EGG visible from the start), `memory_lane_fixture.gd` (map 0's Sentry is now r9n3), `test_arch_v2_ice` (copy guard exempts the MAP-UI-002 "SENTRY" label only; conflict with NAME-001 flagged in Master Design).

Results: all 31 headless test scripts in the CI list pass with no script errors (e.g. `test_game` 449/0, parity 4531/0, `test_spec_hearth` 125/0, `test_spec_memory_lane` 247/0, `test_map_tier` 247/0, `test_uplink_map` 341/0); Python: card validation, generated docs, map export check, 88 unit tests OK; `shot_hearth` 4 written, 0 failures. Playtest (`playtest_hearth.gd`, fixture `hearth_fixture.gd`, seeds 9201–9206): RUSH clears in 4 turns taking one GUARD hit (−3 VITAE); SAFE in 5–6 with none; TRACE in 6–8, lowest VITAE before the heal (8–14); all 18 runs clear, +100 victory CRED each. Gaps and interpretations: HANDOFF (HEARTH-001).

## 2026-11-29 — HEARTH-001 committed; RIOT-SELECT-001 (Claude Code)

HEARTH-001 with the Playtest 15 Uplink and map work: `74f9add` (on the session branch `claude/dazzling-einstein-yrlx6h`). Screenshot fixtures in CI's list, run as CI runs them: all pass (`shot_hearth` 4 written, 0 failures; `shot_node_map` 6; `shot_uplink_room` 4; `shot_memory_lane` 4; `shot_halcyon_reveal` 33; `shot_arch_v2_ice` 42; UI-TYPO-002 fixture PASS). The legacy Build 12 fixtures are skipped by CI in the core-loop build (STRIP-001); run anyway, they fail the same way on the previous commit.

RIOT-SELECT-001: designer: "i want to include riot in this next build. This is Riot's select image." RIOT is offered beside the Generalist (`main.gd`); portrait imported as `RUSTLER_RIOT.png` (561 × 701). Every RIOT starter card has art. Open: RIOT's reward cards aren't in `core_pool` (Master Design).

## 2026-11-29 — Designer confirmations: RIOT rewards, SENTRY label, interpretations (Claude Code)

Designer: (1) RIOT's own reward cards stay out of the core-loop reward list "not yet"; (2) "SENTRY" on screen only as the Node's label (copy guard as narrowed); (3) the UPLINK-UI-001 / MAP-004 / MAP-UI-002 / EASTER-EGG-001 and HEARTH-001 interpretations are correct. Recorded in Master Design and HANDOFF. No code change.

## 2026-11-29 — ECHO-SELECT-001 coded, untested (Claude Code)

Designer: "Add ECHO deck as well to the Roster of selectable Rustlers. Origin Ghostware is Low Profile." `main.gd` select roster Generalist, ECHO, RIOT (dialog 1500 wide, cards 280 with three); portrait `RUSTLER_ECHO.png` (561 × 701); `test_arch_v2_app` expects three portraits and checks ECHO's and RIOT's hover text. LOW PROFILE was already built (`Game.add_trace`). Per the designer, no tests run and nothing committed yet.

## 2026-11-29 — ECHO-SELECT-001 tested and committed (Claude Code)

Designer: "Go ahead with ECHO-SELECT-001 testing and commit." Import clean; all 31 headless scripts in the CI list pass with no script errors (`test_arch_v2_app` 35/0); `SIM=1` 449/0 and `SIM=1 SIM_ONLY=ECHO` 449/0; Python checks (card validation, generated docs, map export check, Node-authority scan, 88 unit tests) pass; V2 screenshot fixtures in the CI list pass. Select screen captured with three portraits, with ECHO hovered and with the ad: the dialog spans 50–1550 px in a 1600 px window, each card 280 × 400, and every hover text ends inside its card.

## 2026-11-29 — TRACE-002 and CAPS-002 built (Claude Code)

Designer: retire TRACE strikes ("the mechanics are already in the tracer card and trace mechanic"), DEAD CODE and PERSISTENT approved, LOCKDOWN deprecated; build the remaining CAPS; reward CAPS random and rarity weighted; a full rack uses the Uplink's window (quotes in Master Design). Engine: `Game._trace_overload` (TRACE 40 in an encounter → TRACER into the draw pile, TRACE 20), TRACER end of turn (+3 TRACE each, Black ICE joins if none, not after BREACH), Black ICE setup on its first Corporation turn (reveals S1, fires from the next), `strikes` / `lockdown` / `pending_black` / `strikes_by_corp` removed (`tracers_by_corp` added), PERSISTENT blocks GARBAGE COLLECT and UNINSTALLER; seven CAP effects and `cap_blocked` (JACK OUT limits), `random_cap_id` (60/30/10), `grant_random_cap` (completion CAP on every full clear; full rack → `cap_offer` / `take_cap_offer`), Uplink shelf weighted. Data: TRACER (DEAD CODE, PERSISTENT, new text), MEMORY (DEAD CODE), seven CAP records. Presentation: TRACER INSERTED flyout and the card flying to DECK; strike lamps, MASK OFF / LOCKDOWN triggers and the strike pixel step removed; NUL/REM NR-206 / NR-208 retired; CAP RACK FULL window shared by the Uplink and the reward screen. Rules owners and references reconciled (HANDOFF lists them). Tests: new `test_spec_trace_caps` 64/0 (in CI); updated `test_game`, `test_csa_cards`, `test_uplink_map`, `test_arch_v2_batch3`/`batch4`, `test_arch_v2_parity`, `test_halcyon_reveal`, `test_spec_ghostware`, `test_spec_rules_20261129`, `test_ui_protocol_001`, `test_ui_typo_002`, `synergy_cases`, `tests/python/test_csa_cards.py`. All 32 headless scripts in the CI list pass with no script errors; `SIM=1` and `SIM=1 SIM_ONLY=RIOT` pass; Python checks (card validation, generated docs, map export, Node scan, 88 unit tests) pass. LOYALTY PROGRAM avatars (designer, same session): the images didn't reach the container; waiting for them.

## 2026-11-29 — LOYALTY-AVATAR-001 (Claude Code)

Designer: "add loyalty program ICE images to the build". Three WebP attachments (1254 / 1024 px, square) downscaled to 576 px (Lanczos) as `avatars/LOYALTY_PROGRAM_{cheery,wary,lethal}.png`; manifest rows with source and output hashes. A LOYALTY PROGRAM encounter shows the matching file at CHEERY, WARY and LETHAL. The headless suite and the V2 fixtures that show ICE avatars were run before the commit.

## 2026-11-29 — CAPS-003: the 20% CAP drop after BREACH (Claude Code)

Designer: "add the 20% drop, use the CAP RACK FULL window, include HEARTH." `Game` rolls `BREACH_CAP_DROP` (0.2) at every BREACH and gives a random weighted CAP (`grant_random_cap`); a full rack makes it an offer, and further offers queue (`cap_offer_queue`); END TURN leaves an unresolved offer behind. The V2 encounter shows the Uplink's CAP RACK FULL window when an offer is waiting, and a gold "CAP: name" notice at the rack (`CAP_DROP` event). Spec: `test_spec_trace_caps` 73/0 (rate about 20% over 1000 BREACHes, full-rack offer, THE HEARTH's drop then its completion CAP, the queue). Docs: Core Rules §9.3, Uplink and CAPS §1, Master Design, HANDOFF.

## 2026-11-29 — RELEASE-002: HALCYON PLAYTEST 16 prepared (Claude Code)

Designer: "loyalty moods are correct, prepare the next build". Step 1 of RELEASE-002: `config/version` 0.16.0-playtest.16; the selection screen reads HALCYON PLAYTEST 16; the bundled guide gains a Playtest 16 section (Rustlers ECHO and RIOT, TRACE-002, the twelve CAPS and CAP rewards and drops, THE HEARTH, the V6 map and EASTER EGG, the Uplink, RAM on cards, LOYALTY PROGRAM avatars) and its older strike / LOCKDOWN / stand-in lines are marked as changed; the core-loop checklist gains a Playtest 16 section; the full playtest checklist's strike rows read TRACERs. LOYALTY-AVATAR-001 moods confirmed by the designer. Checks: `test_arch_v2_app` 35/0, `test_pt14_feedback` 47/0, `test_game` 409/0, `test_halcyon_reveal` 419/0; card data VALID, generated docs in step, Node scan 0 findings. The full suite passed on the previous commit (`c88e3d1`). The prep commit is on the session branch `claude/dazzling-einstein-yrlx6h` (PR Punkwork/REDLINE#29); the cut follows once it is merged into `architecture-v2` and CI passes there.

## 2026-11-29 — RELEASE-002: HALCYON PLAYTEST 16 cut (Claude Code)

Designer: "Merge pull request #29 into architecture-v2", then "Cut the build". PR Punkwork/REDLINE#29 merged as `283ac8b`; CI passed there ([run 788](https://github.com/Punkwork/REDLINE/actions/runs/46289879357)); `release` fast-forwarded 76bc545 → 283ac8b; the release run passed ([run 789](https://github.com/Punkwork/REDLINE/actions/runs/46290854418)) and uploaded `PANOPTICON-HALCYON-PLAYTEST-16-0.16.0-playtest.16-Windows-x86_64` ([artifact](https://github.com/Punkwork/REDLINE/actions/runs/46290854418/artifacts/15322212510), 255 MB, expires 2026-12-13) with the guide, both checklists, BUILD_COMMIT.txt and SHA256SUMS.txt written by the workflow. Tag `playtest-16` is the designer's (optional). Route replay in THE HEARTH stays a to-do (issue Punkwork/REDLINE#30).

## 2026-11-30 — PT16 ECHO crash investigation; MAP-UI-003; CACHE-002 (Claude Code)

Designer, playtesting HALCYON PLAYTEST 16 with ECHO: the game freezes and then closes when, after an earlier DEAD AIR, a second or third DEAD AIR (dragged up out of the hand) has its card picked in the CACHE window; on the Opening Node. **Not reproduced:** scripted runs through the real app in the Linux editor with rendering (Xvfb), mouse drag of DEAD AIR, hover over the CACHE window's cards and a click with a small move, picking the first, last and middle options (another DEAD AIR included), a CACHE held over a turn, and playing a CACHED DEAD AIR all passed, with no frame slower than about 65 ms. Open in HANDOFF; the designer's Windows `godot.log` from a crashed run is needed. **CACHE-002** (found on the way): a played ∞-CACHED card kept its CACHED flag and came back CACHED when redrawn; now any card leaving the hand loses its CACHE (Core Rules §3, "stays until played"). **MAP-UI-003** (designer): the unvisited Opening Node's map hover shows its type only (ICE Node), not COOKIE BANNER or its ICE. Checks: see the commit message.

## 2026-11-30 — MAP-UI-004: SENTRY and EASTER EGG hidden until revealed; ECHO crash log (Claude Code)

Designer: the SENTRY and the EASTER EGG were visible on the first map screen; chose "Hide both until revealed". `Game.map_visible` now always shows only the boss (the SENTRY had been always shown under MAP-003a; the EASTER EGG by an unrecorded EASTER-EGG-001 build choice). Core Rules §10.1 and its amendments table, ARCHITECTURE, Master Design, HANDOFF. The ECHO crash's `godot.log` (Windows, Intel Iris Xe, OpenGL 3.3) holds no script error, only "Target object freed before starting, aborting Tweener" warnings, so the cause is below GDScript (driver, engine, or a hang); natural ECHO runs with the one DEAD AIR on three shuffles did not reproduce it. Asked the designer to try `--rendering-driver opengl3_angle` and `--verbose`. Checks: see the commit message.

## 2026-11-30 — HAND-TWEEN-001: the repeated Tweener warning (Claude Code)

Designer: CMD keeps showing "Target object freed before starting, aborting Tweener". Cause: rebuilding the hand removes the hovered card, whose exit signal starts a lift tween on a card about to be freed. `HandFan.clear()` now kills the fan's tweens and disconnects the card's hover/focus signals first. A hover-and-rebuild check went from 5 warnings to 0. Harmless before; not the ECHO crash. Checks: see the commit message.

## 2026-11-30 — ECHO-006: BORROWED CREDENTIALS costs 1 BW + 3 TRACE (Claude Code)

Designer: with no CRED (every run starts at 0), BORROWED CREDENTIALS can't be played, so ECHO's HUSH can't break FORTRESS or VOID subroutines. Offered four costs; the designer approved **Option A, 1 BW + 3 TRACE** (LOW PROFILE makes it +2), with **no simulation** (tested by hand in the next build). `cards.json`: `cred_cost` 8 removed, `trace_cost` 3, text ends "(+3 TRACE)", decision ECHO-006; generated ECHO table regenerated. Core Rules amendment row and ECHO-005 note; Rustlers, Card Pools, Deck Synergy and Pacing references; the CRED-COST-001 fixture now draws the chip on a sample model (no card has a CRED cost). Tests: new core-loop `test_borrowed_credentials_trace`, the legacy ECHO-005 checks rewritten for TRACE, `test_csa_cards.gd` lists the approved value, field and wording changes. The bundled playtest guide's "1 BW + 8 CRED" line changes at the next build's prep. Checks: see the commit message.

## 2026-11-30 — CARD-TITLE-001: long card names; card art status (Claude Code)

Designer: COUNTERINTELLIGENCE broke mid-word on the reward card. `FriendlyCard` now shrinks the title until its longest word fits on one line as well as the band's height (both title layouts). New check in `test_pt14_feedback.gd` (fails without the fix). Asked for the cards without art: 30 of 123 records, 12 of them reachable in this build (list in Master Design, CARD-TITLE-001). Checks: see the commit message.

## 2026-11-30 — CARD-TEMPLATE-001: one card template everywhere (Claude Code)

Designer: "Change all of them to the new card template." `main.gd` gains `_app_card` (a CardView from `VisibleStateAdapter.card_model`) and an app-level `KeyInspector`; the reward screen, `_overlay_options` and `_show_inspect` use them, so `main.gd` no longer builds a FriendlyCard. A pinned card opens the inspector beside it with the full text. The shared inspector's T1 title now shrinks so its longest word fits on one line (COUNTERINTELLIGENCE wrapped mid-word there too). `test_pt14_feedback.gd` rewritten for the CardView reward (CardView cards, inspector above the dialog and beside the card, the long title on one line, clicking a card takes it). Captures in `docs/visual/fixtures/card-template-001/`. Checks: see the commit message.

## 2026-11-30 — TRACE-CHIP-001: TRACE chip on the card face (Claude Code)

Designer approved a TRACE chip with the value in red. `CardView` draws a cream chip with the card's `trace` in #B3121B (6.4:1) and the HUD's TRACE icon tinted red, after BW and any CRED / RAM chip; the rules text is unchanged. Capture `docs/visual/fixtures/trace-chip-001/trace_chip_cards.png` (BORROWED CREDENTIALS 3, STIM PATCH 2, FLASHPOINT 5, HUSH with RAM only). Checks: see the commit message.

## 2026-11-30 — CARD-ART-002: starter card art to JPEG (Claude Code)

Designer approved converting the card-art PNGs. The ten starter images were re-encoded at the folder's standard (600×520, JPEG q92, 4:4:4; 6.0 → 1.9 MB); their PNG and `.png.import` files removed and Godot's `.jpg.import` files generated (same import settings as the other JPEGs). The four `CARD_FRAME_*` PNGs stay: they have transparency and the legacy card uses them. Tests: `test_csa04_consumers.gd` (93 JPEGs; PROBE's art is JPEG; the PNG fallback checked on a card without art), PROBE paths in `test_arch_v2_batch3.gd` and `test_ui_inspector_001.gd`, the CANONICAL_SOURCE_ARCHITECTURE example, the art README. Checks: see the commit message.

## 2026-11-30 — CARD-FRAME-001: card border by type (Claude Code)

Designer chose the cheapest option shown in the mock. `CardView.TYPE_BORDER` (PROGRAM #2E8C8A, SCRIPT #C2604E, PROTOCOL #B8921E, BLOATWARE #5C564C) colours the card face's border, 5 px at base size; untyped models keep the thin cream edge. Test: four distinct border colours (`test_csa04_consumers.gd`). Capture `docs/visual/fixtures/card-frame-001/card_frames_by_type.png`. Checks: see the commit message.

## 2026-11-30 — CARD-ART-002: first five new card images (Claude Code)

The designer pasted five images (file names don't survive pasting) and named them; matched by picture: CULL (shears), ADAPTIVE DEFENCE (armoured sphere), HANDOFF (chained terminals), SHORT LOOP (chip in an open ring), PORT SCAN (light on ports). Each centre-cropped from 1354×1161 to the 600:520 aspect, Lanczos to 600×520, JPEG q92 4:4:4 (153–240 KB). Checked on their cards (`docs/visual/fixtures/card-template-001/art_batch1.png`). `test_csa04_consumers.gd` now expects 98 JPEGs. 25 cards still have no art (HANDOFF lists them).

## 2026-11-30 — CARD-ART-002: seven more card images (Claude Code)

Designer's zip (named PNGs, 1354×1161): AFTERBURN, CLEAN BUILD, COUNTERINTELLIGENCE, FOLLOW THROUGH, GARBAGE COLLECT, PIVOT, TAIL CALL; converted the same way (220–285 KB) and checked on their cards (`docs/visual/fixtures/card-template-001/art_batch2.png`). `test_csa04_consumers.gd` expects 105 JPEGs. 18 cards still without art (HANDOFF).

## 2026-11-30 — CARD-ART-002: batch 3 (Claude Code)

Designer's zip: FORCE REBOOT, HARVEST, JAMMER, MINIMALIST, OVERCLOCK, REACTIVE ARMOUR, STACK SMASH; converted the same way (126–298 KB), checked on their cards (`art_batch3.png`). 112 JPEGs; 11 cards still without art (HANDOFF).

## 2026-11-30 — CARD-ART-002: batch 4 (Claude Code)

Designer's zip: COVER FIRE, ESCALATION, KILL CHAIN, REPRISE, ROLLING RESTART, SALVAGE, SCALPEL; converted the same way (217–276 KB), checked on their cards (`art_batch4.png`). 119 JPEGs; 4 cards still without art: WARM BOOT, ZERO FOOTPRINT, FEEDBACK LOOP, MEMORY.

## 2026-11-30 — CARD-ART-002 complete: every card has art (Claude Code)

Designer's last zip: FEEDBACK LOOP, MEMORY, WARM BOOT, ZERO FOOTPRINT (180–260 KB), checked on their cards (`art_batch5.png`). 123 of 123 cards have art. `test_csa04_consumers.gd` now expects 123 JPEGs and requires art for every card (it used to check only that coverage didn't shrink). Checks: see the commit message.

## 2026-11-30 — RELEASE-002: HALCYON PLAYTEST 17 prepared (Claude Code)

Designer: "prepare the next build". Step 1 of RELEASE-002: `config/version` 0.17.0-playtest.17; the selection screen reads HALCYON PLAYTEST 17; the bundled guide gains a Playtest 17 section (card art complete, one card template, type borders, TRACE chip, long names, BORROWED CREDENTIALS 1 BW + 3 TRACE, the map's hidden SENTRY and EASTER EGG and type-only hover, the CACHE and Tweener fixes, a note on the unreproduced ECHO freeze) and its stale BORROWED CREDENTIALS and Mini-Boss lines are marked as changed; the core-loop checklist gains a Playtest 17 section. The cut follows once the pull request is merged into `architecture-v2` and CI passes there. Checks: see the commit message.

## 2026-11-30 — CARD-TEMPLATE-001 fix: CI regression in shot_hearth (Claude Code)

CI on PR Punkwork/REDLINE#31 failed: after `shot_hearth.gd` (4 shots, 0 failures) two script errors, `response_preview` on a null game in `FriendlyEncounter.incoming`, called from `main.gd` `_end_turn_label` after a BREACH. CARD-TEMPLATE-001 had removed the FriendlyCard builders that also set `friendly.game = g`; `_end_turn_label` now sets it itself. Reproduced locally and confirmed absent at `283ac8b`; after the fix every CI screenshot fixture passes locally with CI's expected counts (arch_v2_ice 42, cred_cost 4/0, ui_protocol_001 6, uplink_room 4, node_map 6, signal_barcodes 4, memory_lane 4, halcyon_reveal 33, hearth 4, UI-TYPO-002 32 PASS). I hadn't run the CI screenshot fixtures before opening the PR; they're now part of the pre-PR check.

## 2026-11-30 — ICE-SUB-EXP-001 (Codex)

Recorded the designer’s three TRACE forms and three PULP playtest candidates, with boundary examples and the open TRACE reset interaction. See [TRACE and PULP subroutine variants](PANOPTICON_DESIGN_EXPERIMENTATION_BIBLE.md#ice-sub-exp-001--trace-and-pulp-subroutine-variants).

## 2026-11-30 — ICE-SUB-EXP-001a (Codex)

Recorded the designer’s subroutine timing clarification in Core Rules §7, updated the 37 + 4 example in the Design Experimentation Bible and closed the timing question in HANDOFF.

## 2026-11-30 — ICE-SUB-EXP-001b (Codex)

Implemented four Tier 2 PULP variants and three TRACE modes, including all-or-nothing spoof payment and post-subroutine TRACE rollover. Added headless coverage for the rules and encounter prompts for the two response choices.

Godot 4.3 headless checks: test_game 437/0, test_adp 17/0 and test_signal_carbon 698/0.

## 2026-11-30 — ICE-SUB-EXP-001c (Codex)

Recorded the pricing revision and deferred escalating PULP. Added tests for free spoofing, charge persistence across recharge, and full versus rounded-up half STR with SCRAMBLE and SHIELD.
Godot 4.3 gameplay suite: 445 passed, 0 failed.
The first architecture-v2 CI run (46554782432) found stale flat-value expectations in the Tier 2 roster spec test. Updated the fixture to assert the approved subroutine modes, values and riders. Local map-tier test: 195 passed, 0 failed.

HALCYON Playtest 18 was packaged from 775b30d. Architecture-v2 CI passed in run 46555402921. Release CI passed in [run 46556314609](https://github.com/Punkwork/REDLINE/actions/runs/46556314609), and the [Windows ZIP](https://github.com/Punkwork/REDLINE/actions/runs/46556314609/artifacts/15443772614) was verified against the archive checksum, build commit and executable checksum. Guide and both checklists are present. Designer launch and tag are pending.

## 2026-11-30 — CAPS-004: a CAP from 20% of ICE Nodes (Claude Code)

Designer: "the caps seems to be rewarded after every ice encounter, it is supposed to be a random cap rewarded 20% of the encounters"; then chose one 20% roll per ICE Node, the SENTRY and THE HEARTH keeping a guaranteed CAP. `Game._finish_node` now rolls `NODE_CAP_CHANCE` (0.2) at an ordinary ICE Node's full clear; the BREACH roll (CAPS-003) and the sandbox's "CAP: name" notice are removed. Core Rules §9.3 (and its amendments table), Uplink and CAPS §1, checklist G4 and the encounter coverage note updated; Master Design records CAPS-004. Tests rewritten for the rate and for THE HEARTH. Checks: see the commit message.

## 2026-11-30 — AVATAR-FOOT-001: three-ICE avatars on the strip (Claude Code)

Designer's Playtest 17 screenshot: with HOUSE CALL joined (three ICE) each avatar's painted counter floated above the status strip. Compact avatar 392 → 448 px (top unchanged at y 76, bottom 524 inside the strip, as with two ICE). Captures `docs/visual/fixtures/avatar-foot-001/`. The same report's HOUSE CALL point was reproduced headlessly: it sets up, the player BREACHes, and its revealed S1 (PULP 5) fires in the PARTING SHOT; the designer confirmed it fired, so no rules change. Checks: see the commit message.

## 2026-12-01 — RELEASE-002: HALCYON PLAYTEST 19 prepared (Claude Code)

Designer: merge PR Punkwork/REDLINE#32 and prepare the next Windows playtest build. PR #32 (CAPS-004, AVATAR-FOOT-001, the LOG-001 archive repair) merged into `architecture-v2` as `bdff442` after both CI runs passed on its head `065ed94`. Step 1 of RELEASE-002: `config/version` 0.19.0-playtest.19; the selection screen reads HALCYON PLAYTEST 19; the bundled guide's CAPS-004 and avatar lines move from "New in 18" to "New in 19" (Playtest 18, cut from `775b30d`, did not have them) and it gains the known issue; the core-loop checklist gains a Playtest 19 section. Known issue, not fixed: the Playtest 18 freeze in a Tier 2 encounter on the ICE pair beside MOTION SENSOR (designer report; no fix in this build). No other changes.

## 2026-12-01 — RELEASE-002: HALCYON PLAYTEST 19 cut and verified (Claude Code)

Build commit `54b40be` (0.19.0-playtest.19). `architecture-v2` CI passed ([run 46575397129](https://github.com/Punkwork/REDLINE/actions/runs/46575397129)). `release` fast-forwarded from `775b30d` to `54b40be`; release CI passed with the Windows export ([run 46576331851](https://github.com/Punkwork/REDLINE/actions/runs/46576331851)). Artifact `PANOPTICON-HALCYON-PLAYTEST-19-0.19.0-playtest.19-Windows-x86_64` ([15453291516](https://github.com/Punkwork/REDLINE/actions/runs/46576331851/artifacts/15453291516); zip SHA-256 `2b000a90…36e4c3`, matching the upload log) downloaded and checked: `BUILD_COMMIT.txt` = `54b40be11dd561d99807530103a51f5527d53ad5`; `SHA256SUMS.txt` (`1985bc3f…5f045b`) matches `PANOPTICON_HALCYON_slice.exe` (`sha256sum -c` OK); `README.md`, `REDLINE_CORE_LOOP_CHECKLIST.md` and `REDLINE_PLAYTEST_CHECKLIST.md` are byte-identical to the guide and checklists at `54b40be`; the `.exe` carries `0.19.0-playtest.19`. Downloading needed the artifact storage host `productionresultssa0.blob.core.windows.net`, added to this session's environment with the designer's approval. Not tagged: the designer tags `playtest-19`. An export is not a playtest; the designer's first launch is the hands-on check. Known issue carried into 19, not fixed: the Playtest 18 freeze on the Tier 2 ICE pair beside MOTION SENSOR.

## 2026-12-01 — RELEASE-002: playtest-19 tag verified (Claude Code)

The designer created the tag `playtest-19` with the GitHub pre-release [HALCYON PLAYTEST 19](https://github.com/Punkwork/REDLINE/releases/tag/playtest-19) (agent sessions can't create tags: the API refused it and the tag push was cut off). Verified: `playtest-19` → `54b40be11dd561d99807530103a51f5527d53ad5`, equal to `release` and the build commit; pre-release, not draft.

## 2026-12-01 — HOVER-STUCK-001: the hover closes when its card's screen goes away (Claude Code)

Designer, Playtest 19: a card hover (TUMBLER ICEPICK) stayed over the Rustler select screen after quitting a game. Reproduced headlessly: once open, `KeyInspector` stopped processing and closed only on `mouse_exited`, which a freed or hidden screen never sends. It now watches its source while open (`_subject_in_tree`, checked in `_tick`). `test_ui_inspector_001.gd` 67/0 (new: four source-gone cases, 4 failures without the fix). Full CI list on the fix: all 32 test scripts exit 0 with no errors (`test_game` 1527/0, also `SIM=1`); Python checks pass; all 9 CI screenshot fixtures pass with their expected counts. On `claude/kind-albattani-hpbosl`; not merged or built.

## 2026-12-01 — UI-TYPO-003 (PROPOSED): effect pops (Claude Code)

Designer request with the *Event flyout titles* mockup: quick 0.5–0.75 s typographic animations for TRACE, PULP, CORTEX, ICE and icebreaker STR, SHIELD and similar, with rules for Corporation- and Rustler-generated effects; flash in, rise slowly from the source, fade quickly. Built for review: `EffectPopRules` (what changed, wording, who caused it, from before/after snapshots of what the screen shows), `EffectPop` (0.65 s: 0.08 s flash-in, 38 px rise, 0.18 s fade; halo by side, fill by effect), `VasTokens.EFFECT_POP`, and `EncounterController.last_intent` (the request behind each change). The GUARD hit, BREACH heal and break-cost labels now use the same pop. Pops step up when they would overlap. `test_ui_typo_003.gd` 54/0 (6 failures when the side rule is broken on purpose); `shot_ui_typo_003.gd` 4 captures in `docs/visual/fixtures/ui-typo-003/`; both added to CI. PROPOSED: UI Bible §2b, Master Design UI-TYPO-003, HANDOFF. Not merged or built.

## 2026-12-01 — VOID-002: a VOID starts each encounter with S1 revealed (Claude Code)

Designer: "core rules change: void ice start each encounter with their first subroutine revealed." `Game._start_encounter` marks each VOID's first subroutine seen (and revealed, so it is breakable before it fires); Black ICE joining later keeps its TRACE-002 setup. Core Rules §5.6/§5.1 and the amendments table updated; ICE Rules Bible, ICE Corp 1, ICE Effects, Core Loop and Mini-Bosses reconciled; Master Design VOID-002. Superseded test expectations rewritten (`test_core_loop.gd` "VOID starts face-down", `test_spec_hearth.gd` THE HEARTH concealed); new VOID-002 group (preview, breakable S1, MOTION SENSOR, next layer, Black ICE, PROBE modes): 7 failures without the rule. Noted for the designer: MOTION SENSOR can now be BREACHED on turn 1. Checks: see the commit message.

## 2026-12-01 — CRED-START-001 and RECHARGE-002 (Claude Code)

Designer: "Rustler starts the game with 50 CRED", and RECHARGING should show on the Rustler's turn just before the recharge so the turn can be planned; build both, don't test ("I will playtest in next build"). `Game.START_CRED` 50 in `new_run`; selection screen stats line. `VisibleStateAdapter.recharges_next` (the rules' own schedule) drives the RECHARGING plate a turn ahead and leaves that ICE's keys out of the incoming forecast and the rail. Core Rules, Rustlers, UI Bible, Master Design, HANDOFF updated. Only the Godot import (load check) was run; no tests, at the designer's direction. VOID-002 (built earlier today) goes into the same next build.

## 2026-12-01 — MAP-005: every route passes through the SENTRY (Claude Code)

Designer asked whether the SENTRY is on every path (it was on 1,958 of 6,064 routes, 32%; none of the 20 maps) and whether it grants a Ghostware (yes: the mini-boss package, `Game._miniboss_rewards`). Then: "ensure that all paths route through the sentry". Generator gen7 (V7): row 9 is the Sentry alone; rows 2–8 converge on it; otherwise MAP-004. `v6_check(sentry_all=True)` adds "row 9 is the Sentry alone" and "a route misses the Sentry". Maps regenerated: 4,381 of 4,381 routes through the SENTRY. Tests that encoded row-9 ICE Nodes updated. Docs: Core Rules §10.1, Mini-Bosses, ICE Corp 1, ARCHITECTURE, Master Design MAP-005, HANDOFF. Checks: see the commit message.

## 2026-12-01 — OPEN-003: two or three starting points, one per Rustler (Claude Code)

Designer: several starting points; each Rustler's own is the easiest encounter of the game, a basic FORTRESS, all different; choose from 2 or 3. Answers: own start always offered plus others, COOKIE BANNER one of the options, 2 or 3 random, Claude Code proposes the ICE. Built: generator gen8 (V8: row 1 has 2 or 3 starts, the walks grow from them; otherwise V7) and `v6_check(starts=True)`; maps regenerated (3969 routes, all 3969 through the SENTRY; 9 maps with 2 starts, 11 with 3); `Game._deal_starts` deals own start + COOKIE BANNER + another Rustler's start (seeded, shuffled) and opens every start; proposed ICE WELCOME MAT, PORCH LIGHT, GARDEN GATE (`IceDB.STARTS`). OPEN-002 was already taken (ICE Corp 1, 2026-11-13), hence OPEN-003. Docs and records updated. Checks: see the commit message.

## 2026-12-01 — AMPLIFY-001: continuous ICE relationship subroutine (ChatGPT)

Designer approved AMPLIFY for playtesting and requested a Core Rules entry. Added the definition in §5.2 and recorded the decision and handoff. No card data, engine code, or releases changed. Interpretation questions are explicitly deferred in §5.2. Documentation only; gameplay tests not run.

## 2026-12-01 — CSA-ENFORCE-001: game authority and enforcement specification (ChatGPT)

Designer suspended ICE Puzzle Matrix development and requested explicit authority and enforcement for each game element. Created the linked architecture specification, recorded the approved hold and handoff, and established proposed domain review and positive/negative acceptance requirements. Repository structure, canonical starter data, runtime loading and CI workflow inspected; no full checkout audit or automated tests run. No gameplay, card, CI or repository settings changed. Proposed owner migrations and settings require review; enforcement remains unverified.

## 2026-12-01 — CSA-ENFORCE-001a: remove duplicate starter deck table (ChatGPT)

Designer explicitly approved replacing the independent Core Rules starter table with canonical source references. Removed §13's manual table and §12's blanket deck-size claim, retained the former section anchor and historical decision references. No card data, generated blocks, engine, workflows or release changed. Verified targeted text replacement and preserved generated blocks; full-checkout dependency scan and automated tests not run. A02 enforcement remains unverified.

## 2026-12-01 — CSA-ENFORCE-001b: reconcile Rustlers starter prose (ChatGPT)

Designer requested correction of Rustlers documentation against canonical records. Removed hand-maintained deck sizes, stale active ECHO costs and extractor quantity, and directly observed related strategy duplicates; linked source owners and explicitly scoped historical records. Verified generated blocks unchanged and targeted stale patterns absent before commit. No data, gameplay or CI changes. Full-checkout tests and automated enforcement not run; A02 remains open.

## 2026-12-01 — CSA-ENFORCE-001c: remove identified active starter duplicates (ChatGPT)

Designer directed link-only starter authority. Inspected targeted Markdown design/guide files; removed Card Pools independent starter audit table with immutable historical reference, replaced obsolete starter size/membership declarations with canonical links in Deck Synergy, Core Rules, Rustlers and guide. Preserved generated blocks byte-for-byte and approval history. Full repository scan attempted but tool call budget prevented exhaustive coverage; targeted scan and source read-back only. No card data, engine or CI changes. A02 enforcement remains unverified.

## 2026-12-01 — ICE-PUZZLE-001: record experimental progression (ChatGPT)

Designer endorsed three-stage Strength as a weapon and requested next HALCYON build inclusion. Added experimental scenarios EXP-S058–060 and EXP-X014 to Experimentation Bible; linked decision and Claude Code handoff, preserving CSA hold and normal release gates. Flagged unresolved AMPLIFY and fixture configuration. No game, card, ICE or build changes; tests not run.

## 2026-12-01 — ASSET-PIPELINE-001 / AUDIO-PLAYTEST-001 (Codex)

Installed the ten Reverend Hammer OGG/WAV pairs and their original cue sheet. SHA-256 receipts came from the uncompressed archive members. Each file decoded with FFmpeg, paired stream durations matched exactly, and Godot 4.3 loaded all ten OGGs with full-stream repeat. Headless results were 1,527/0 game, 17/0 ADP and 698/0 Signal/Carbon. A clean Git test installed 21 files, a repeat installed zero, and standalone artwork and SFX passed the same transfer and commit readback. Deliberate source and committed-byte corruption both failed verification. See the [procedure](operations/ASSET-PIPELINE-001.md) and [session report](operations/reports/2026-12-01-Codex.md). Listening review is pending.

**Remote receipt:** Verified [`c64a7d9f`](https://github.com/Punkwork/REDLINE/commit/c64a7d9f84cd6aca87044db5a57c9d0c0cec303b) in an independent fetch. The 20 audio files and cue sheet matched the original archive members byte for byte. Validation details are in the session report.

## 2026-12-01 — ICE-PUZZLE-001a / AMPLIFY-001: Puzzle 01 built for the next HALCYON build (Claude Code)

The designer confirmed in session that the CSA gate is cleared and the ICE puzzle suspension is lifted, and answered the fixture questions (Master Design ICE-PUZZLE-001a): placement on the generated map, state carried with no rewards, reserve 15, 2 of 2 slots, the recharge periods, and the AMPLIFY answers for these fixtures only. Built: AMPLIFY-001 in the engine (`_link_amplifiers`, `amplify_bonus` in `_raw_strength`, inert like GUARD, an `AMPLIFY_OFF` event); the five experimental `PZ01*` ICE and `IceDB.PUZZLE_01` (EXP-S058–060 as written); `_puzzle_node`, which turns the first three Tier 1 ICE Nodes entered on a generated map into 01A/01B/01C; `use_puzzle_map` for controlled access; and no card or CAP reward on puzzle Nodes. Presentation: AMPLIFY inspector text and link badge, an AMPLIFIED note on the passive chip, and a "STR −X" rise. Starter decks and every non-puzzle Node are unchanged.

Validation (headless Godot 4.3, the same as CI): import clean; all 32 CI rules suites pass, 0 failed, including test_game 1542/0 (1527 before; the extra checks are its all-ICE loops over the new fixtures), ADP 17/0, Signal/Carbon 703/0 (698), rules 2026-11-29 68/0 (63), parity 4535/0, and the new `test_spec_puzzle_01` 271/0 (mutation-checked). Screenshot fixtures: `shot_puzzle_01` 7 written / 0 failures (new, in CI); arch_v2_ice 42, cred_cost 4/0, ui_protocol_001 6, uplink_room 4, node_map 6, signal_barcodes 4, memory_lane 4/0, halcyon_reveal 33/0, hearth 4/0. CSA: validate_cards VALID, gen_card_docs and export_maps in step, Python 88 OK. Automated playtest: `tests/playtest_puzzle_01.gd`, 1,000 runs ([evidence](architecture-v2/evidence/ice-puzzle-001/README.md)). Finding: hitting the main FORTRESS's PULP key directly beats AMPLIFY-first and GUARD-first in 01B and 01C, and 01A is very light. VECTOR is weakest. Raised for the designer; no values changed. Human playtest and designer acceptance pending; no build cut. Interpretations: HANDOFF ICE-PUZZLE-001.

## 2026-12-01 — AUDIO-PLAYTEST-001a: node music and three audio channels (Claude Code)

The ten Reverend Hammer loops now play as node music (Master Design AUDIO-PLAYTEST-001a). Assets were found, not regenerated: runtime OGGs in `godot/audio/music/reverend_hammer/`, WAV masters in `assets/audio/reverend_hammer/masters/`. The two source archives aren't in the repository or the workspace. Built: the `godot/data/node_music.json` registry (ten contexts to ten loops, a 2 s crossfade, loudness gains to −17 LUFS from ebur128 measurements, `tools/analyze_music_loops.py`); `NodeMusic` (one per app session, rules-state contexts, no restart within a Node, equal-power crossfade, at most two players, ducks during encounter reveals, silent fallback); and `AudioMix` (Music, SFX and Voice buses). The designer added mid-task that music, sound effects and NUL/REM need their own settings. The select screen now has three rows (volume plus mute), saved in `user://redline_flags.json`. Effects and the strike chime use SFX, and NUL/REM uses Voice. The app's placeholder stems are off.

Validation: `test_audio_node_music` 119/0 (new, in CI; mutation-checked: removing the same-track guard fails 7). All other CI rules suites pass (34 suites, 0 failed: test_game 1542/0, ADP 17/0, Signal/Carbon 703/0, puzzle 271/0, the rest unchanged). CI screenshot fixtures: arch_v2_ice 42, cred_cost 4/0, ui_protocol_001 6, uplink_room 4, node_map 6, signal_barcodes 4, memory_lane 4/0, halcyon_reveal 33/0, hearth 4/0, puzzle_01 7/0. Track choices are from measurement only and need listening. Evidence: `docs/architecture-v2/evidence/audio-playtest-001/`. Interpretations: HANDOFF AUDIO-PLAYTEST-001a.

## 2026-12-01 — GHOST-BUILD-002: eight more Ghostware (Claude Code)

The designer asked for the easiest of the 24 unbuilt Ghostware. Built: HEARTH KEY (FORTRESS −1 STR each encounter), AD BLOCKER (corporation Bloatware INSERTs to the discard pile), DASHCAM FEED (+3 VITAE on BREACH), LUCKY STRIKE (4 reward cards, the extra one SHARED), MONEY MULE (Extractor payouts +25%, rounded up, within the reserve), FIELD MEDIC (+5 SAFEHOUSE heal), SIXTH SENSE (+1 card on each encounter's first turn) and STREET CRED (+30 CRED when a corporation starts). `cards.json` marks them implemented under GHOST-BUILD-002; the canonical checks pass (validate_cards VALID, gen_card_docs and export_maps in step, Python OK). The four-card reward box is 1200 px wide. Tests: the new `test_spec_ghostware_002` 46/0 (mutation-checked: disabling HEARTH KEY and MONEY MULE fails 7); `test_spec_ghostware` now expects 15 Ghostware for sale (LUCKY STRIKE and MONEY MULE are GENERAL); all other CI rules suites pass, 0 failed. Only those two can be obtained in this build (decision open in HANDOFF).

## 2026-12-01 — SUSPEND-001 to SUSPEND-005, ECHO-007: SUSPEND and ECHO's 15-card starter (Claude Code)

The designer brief authorized SUSPEND for playtesting. All six IDs were free. Core Rules §5.3a is the single definition; Master Design holds the register, the UI Bible SUSPEND-004 the visuals, and the Experimentation Bible SUSPEND-005 the objectives. `cards.json` has 14 new SCRIPT cards (128 → 142; nine at 0 BW, five at 1; all BURNED; design `playtest`, implemented; out of the reward and Uplink pools), with their numbers in `params` read through `CardDB.param`. ECHO's starter is now 15 cards (+ PROCESS INTERRUPT, DEFERRED EXECUTION, CROSS SIGNAL). Engine: per-key suspension and deferral state, skipped in the next Corporation Response or PARTING SHOT, cleared by a break; a due deferral resolves as separate response steps; a BREACH cancels deferrals; nothing carries across encounters. Each card's conditions are checked before payment. UI: suspended and deferred key states, choosing on the keys, inspector text and rises, and the rail. Card art isn't drawn yet.

Validation (Godot 4.3 headless, as CI): import clean; all 34 CI rules suites pass, 0 failed, including the new `test_spec_suspend` 222/0 (mutation-checked: no skip fails 5, no double fails 4), test_game 1542/0, ADP 17/0, Signal/Carbon 717/0 (703 before: its all-card loops include the new cards), CSA CARDS 806/0 and CSA-04 CONSUMERS 52/0 (updated for the authorized additions). CSA: validate_cards VALID (142 cards), gen_card_docs regenerated the ECHO table and is in step, export_maps in step, Python 88 OK (card count test updated). Screenshot fixtures: all CI fixtures pass, including the new `shot_suspend` 5/0. ECHO simulation: the core-loop `SIM=1` runs only the Generalist (1542/0, unchanged). A separate run of the same bot for ECHO (seeds 100–129, slice map, SUSPEND cards played naively): 15-card deck 23/30 cleared, survivors 19.7 VITAE, 7.51 turns per encounter; old 12-card deck 22/30, 19.3 VITAE, 7.16 turns. Not a balance verdict. Human playtest pending; no build cut. Interpretations: HANDOFF SUSPEND-001.

## 2026-12-01 — BURNED-002 and SUSPEND-001a: BURNED lasts the Node; SUSPEND interpretations confirmed (Claude Code)

Designer: "For burned, i would keep it for the node. We should place that rule in core rules as well." Core Rules §3.2 now says BURNED lasts the rest of the Node (BURNED-002, superseding BURNED-001 / 001a; BURNED-001b's Bloatware rule unchanged), and §5.3a 7 refers to it. Engine: `go_deeper` no longer returns BURNED cards (`_return_burned` removed); the Node's end returns the deck as before. The BURNED pile's hover text now says "Burned for the rest of this Node (BURNED-002)". `cards.json`: BURNED-002 added to the 26 BURNED card records' decisions. Tests: `test_spec_burned` rewritten from the decision (28/0), and `test_spec_memory_lane` and `test_spec_suspend` (223/0) updated. The designer confirmed all 16 SUSPEND interpretations and the name "Corporation Response" (SUSPEND-001a; Core Rules §5.3a markers updated). Card art: the designer will supply it.

## 2026-12-01 — CARD-ART-003 and CARD-ART-003b: card art compressed for the build (Claude Code)

Designer: "compress them as much as possible for the build", then "yes please do that for the other 123 card images." Batch 1 of the SUSPEND art (MEMORY LEAK, OVERRIDE, COLD START, CROSS SIGNAL, DEEP FREEZE, DEFERRED EXECUTION, DESYNCHRONIZE) was cropped to 600×520 and saved at JPEG quality 40 with lossy import (commit `784c327`). The other 123 card images now use the same standard: repo 25.4 MB → 5.4 MB, build textures about 63 MB → about 7 MB (the folder's default lossless import had been storing about 470 KB per card). Reward-screen check: no visible loss at card size. `test_csa04_consumers.gd` checks every card JPEG is under 90 KB and imported lossy. Seven SUSPEND images still to come.

## 2026-12-01 — CARD-ART-003: second batch of SUSPEND art (Claude Code)

The designer sent the last seven SUSPEND images: PROCESS INTERRUPT, ZERO SIGNAL, SILENT FREQUENCY, STASIS, SIGNAL LOOP, SYSTEM LAG and TOTAL OUTAGE. They were centre-cropped from 1354×1161 to 600×520 and saved at JPEG quality 40 (48–65 KB) with lossy import. All 142 cards now have art. `test_csa04_consumers.gd` expects 137 JPEGs and no longer has an art-pending exception. SUSPEND captures were refreshed. The 123-image recompression is `f2080d3`.

## 2026-12-01 — ART-COMPRESS-001: illustrations compressed for the build (Claude Code)

Designer: "yes lets compress the illustrations in the game. leave the small icons alone." Eleven art folders (181 PNGs) now import lossy at 0.5, the CARD-ART-003 standard. The source PNGs are unchanged; small icons, plates and CAP art stay lossless. Imported game files: about 194 MB → about 63 MB (the largest folders were backgrounds 46 → 3 MB, V2 controls 28 → about 3 MB, chrome 19 → 2 MB, avatars 15 → 2 MB, mascots 11 → 1 MB). Check: all 11 CI screenshot fixtures were captured before and after (122 images). The median difference is about 38 dB PSNR. The one outlier, `suspend_05_due`, is a different card draw, not compression. 1:1 crops of avatars, map paper, the header, the rail and the meter rack show no visible change; the map paper loses a little fine grain. New `test_art_compress.gd` (36 checks, mutation-checked) added to CI.

## 2026-12-01 — HALCYON-AVATAR-001: the remaining ICE avatars (Claude Code)

The designer connected the folder `PANOPTICON art\Halcyon Ice` on their PC, and I pulled the images through the desktop app. 37 avatars installed, downscaled from 1254 px to 576 px with Lanczos and imported lossy: three moods for 11 ICE that had none, HOUSE CALL (cheery, wary and the new lethal) and TERMS OF SERVICE wary. All 24 HALCYON ICE now have all three moods. A contact sheet confirmed the moods read correctly. PANIC BUTTON wary had a semi-opaque white haze in its background; it was cleared, with a before/after check. `test_art_compress.gd` now also checks every HALCYON ICE avatar (present, 576 px, transparent); a mutation check (one avatar's import moved aside) fails it. The folder's `DUPES` subfolder and the older space-named RECURRING DREAM set were not used.

## 2026-12-01 — RELEASE-002: HALCYON PLAYTEST 20 prepared (Claude Code)

Designer: "Ok build this version for playtesting." Step 1 of RELEASE-002: `config/version` 0.20.0-playtest.20; the selection screen reads HALCYON PLAYTEST 20. The bundled guide gains "New in 20": ICE PUZZLE 01, SUSPEND and ECHO's 15-card starter, BURNED lasting the Node, node music and the audio settings, LUCKY STRIKE / MONEY MULE / HEARTH KEY / AD BLOCKER, complete card art and ICE avatars, smaller download. The build-19 block moves under "Playtest 19 notes", and the old BURNED line is updated (BURNED-002). The core-loop checklist gains a Playtest 20 section, and its ICE PUZZLE 01 section is marked new in 20. Known issue, still not fixed: the Playtest 18 freeze beside MOTION SENSOR. Contents since playtest-19 (`54b40be`): 19 commits, `31eece6`..`07c0180`.

## 2026-12-01 — RELEASE-002: HALCYON PLAYTEST 20 cut (Claude Code)

Build commit `66c3e6e` (0.20.0-playtest.20). `architecture-v2` CI passed ([run 46793097193](https://github.com/Punkwork/REDLINE/actions/runs/46793097193)). The local clone was shallow, so the ancestry check first failed; after unshallowing, `54b40be` was confirmed an ancestor of `66c3e6e` and `release` was fast-forwarded `54b40be` → `66c3e6e` (`main` still `21922ad`). Release CI passed with the Windows export ([run 46794051019](https://github.com/Punkwork/REDLINE/actions/runs/46794051019)). Artifact `PANOPTICON-HALCYON-PLAYTEST-20-0.20.0-playtest.20-Windows-x86_64` ([15563501390](https://github.com/Punkwork/REDLINE/actions/runs/46794051019/artifacts/15563501390)) is 92,945,718 bytes, zip SHA-256 `b02593a9…a3bf17b` per the upload log. Playtest 19's was 273,794,630 bytes; the drop comes from CARD-ART-003 and ART-COMPRESS-001. **Download not verified:** Actions served it from `productionresultssa15.blob.core.windows.net`, which the session network refuses (403, policy; not retried). From the job log: checkout at `66c3e6e`; the export step (bash `-e -o pipefail`) wrote `BUILD_COMMIT.txt` from `git rev-parse HEAD`, copied the guide as `README.md` and both checklists from that checkout, and wrote `SHA256SUMS.txt` for the `.exe`; 6 files uploaded. The byte comparison and `sha256sum -c` wait until the host is allowed. The designer's first launch remains the hands-on check.

## 2026-12-01 — BRANCH-MERGE-001 and RELEASE-002: HALCYON PLAYTEST 21 prepared (Claude Code)

The designer reported that the morning's effect pops were missing from Playtest 20. The 2026-12-01 morning session (HOVER-STUCK-001, UI-TYPO-003, VOID-002, CRED-START-001, RECHARGE-002, MAP-005, OPEN-003) had stayed on `claude/kind-albattani-hpbosl` and was never merged, so `66c3e6e` didn't have it. Also unmerged: three commits on `claude/dazzling-einstein-yrlx6h` from 2026-11-30. Of those, only PT17-FB-001 was still needed: its PT17-FB-002 is covered by HOVER-STUCK-001, and its first RECHARGE-002 by the morning's.

Merged as `074e301`. Conflicts: `main.gd`, `visible_state_adapter.gd`, the CI list and six docs. Both sides were kept; the log and archive were checked for no lost or duplicated entries. PT17-FB-001 was cherry-picked as `d7ac733`.

The merged tree then had a parse error: tonight's AMPLIFY and SUSPEND code called `_rise()`, which UI-TYPO-003 had replaced. Four suites failed where the two sessions' rules met. Reconciled in `91e6c37` (Master Design BRANCH-MERGE-001), including a real display bug: the CRED ledger animated the 50 starting CRED as an extraction. All 38 CI rules suites and 12 screenshot fixtures pass, as do the data, map and python checks.

Prep: `config/version` 0.21.0-playtest.21, label, guide and checklist. Playtest 20 is superseded and not to be tagged.

## 2026-12-01 — RELEASE-002: HALCYON PLAYTEST 21 cut (Claude Code)

Build commit `7a1970d` (0.21.0-playtest.21). `architecture-v2` CI passed ([run 46802814151](https://github.com/Punkwork/REDLINE/actions/runs/46802814151)). `release` fast-forwarded `66c3e6e` → `7a1970d` (`main` still `21922ad`). Release CI passed with the Windows export ([run 46803908641](https://github.com/Punkwork/REDLINE/actions/runs/46803908641)). Artifact `PANOPTICON-HALCYON-PLAYTEST-21-0.21.0-playtest.21-Windows-x86_64` is 92,958,833 bytes, zip SHA-256 `d8168fdb…a0a9e13` per the upload log. The download host is blocked for this session (one attempt, policy 403), so it was checked from the job log: checkout at `7a1970d`, 6 files. Playtest 20 is superseded; the designer tags `playtest-21`.

## 2026-12-01 — ICE-PUZZLE-001b; RELEASE-002: HALCYON PLAYTEST 22 prepared (Claude Code)

Designer after Playtest 21: AMPLIFY's pop should read "STR −2" (`d306682`). Puzzle 3 "did not end with rewards". BREACH worked as in every Node (the last DEADLOCK breaches, END TURN fires the PARTING SHOT), but ICE-PUZZLE-001a's "no reward" sent the game straight to the map. The designer chose normal rewards, and asked for +3 STR on the 01A/01B main FORTRESS. Built as ICE-PUZZLE-001b (commit in HANDOFF): `PZ01_FORTRESS` STR 7, normal card reward and 20% CAP chance; spec in the Experimentation Bible; tests updated (`test_spec_puzzle_01` 277/0, `test_spec_ghostware_002` 46/0); captures refreshed. All 38 CI rules suites and 12 screenshot fixtures pass, as do the data, map and python checks.

Prep: `config/version` 0.22.0-playtest.22, label, guide ("Changed in 22"; 21's notes kept), checklist Playtest 22 section. The designer will send the three start avatars (WELCOME MAT, PORCH LIGHT, GARDEN GATE; three moods each).

Cut: `release` fast-forwarded `7a1970d` → `4df35c4`; release CI passed with the Windows export ([run 46807630090](https://github.com/Punkwork/REDLINE/actions/runs/46807630090)); artifact `PANOPTICON-HALCYON-PLAYTEST-22-0.22.0-playtest.22-Windows-x86_64`, 92,959,167 bytes, 6 files per the job log (download host blocked for this session). The designer tags `playtest-22`.

## 2026-12-01 — AUDIO-PLAYTEST-002: loop pools; Alpha 60 for Tier 2 and THE HEARTH (Claude Code)

The designer sent 12 OGG loops and their cue sheet for Tier 2 and THE HEARTH, wanting different loops per Node. I checked all 12 against `LOOP_MANIFEST.csv`: sample counts are exact and the seams are clean (the wrap step is under each file's 99.9th-percentile sample step). Integrated loudness runs from −25.1 to −16.6 LUFS; `gain_db` sets each placed loop to −17.

`NodeMusic` now accepts a pool per context (`pool_for`, `track_for(ctx, node_key)`, `node_key`). Each Node picks on entry and never repeats the previous Node's pick; the randomness is presentation-only. Tier 2 gets the five combat loops and THE HEARTH gets ALPHA 60. The six quiet loops are not placed.

Tests: `test_audio_node_music` 175/0, with new pool checks (stable within a Node, no back-to-back repeats over 40 Nodes, all five used, failed loops skipped, through `follow`) and the cue-sheet length check. A mutation that allows repeats fails it. No build cut.

AUDIO-PLAYTEST-002 continued: the designer's Natty Adams pack (12 OGG loops, cue sheet in the zip) for Tier 1 and the SENTRY. All 12 have sample-exact counts against the cue sheet and clean seams, with loudness from −20.1 to −16.2 LUFS. The Tier 1 pool is 03, 04, 06, 07, 09; the SENTRY gets 11. `test_audio_node_music` 206/0: both cue sheets are checked, and the loop-length floor is now 10 s (the 8-bar Natty loops are 14.8 s; exact lengths are checked against the cue sheets).

## 2026-12-02 — UI-TYPO-003 app check; RELEASE-002: HALCYON PLAYTEST 23 prepared (Claude Code)

Designer: build Playtest 23 with the new music, but first "ensure that the str changes, pulp, etc. have visual notifiers". The new `test_effect_pops_app.gd` (10/0, added to CI) runs the real app. All actions go through the screen's controller, as clicks do, and the Corporation Response is stepped key by key.

The pops seen: ICE STR −2, SHIELD +3, TRACE +2, ICEPICK STR +1 and +3 CRED as the Rustler's; SHIELD −3, PULP −2, PULP −3, PULP −4 and TRACE +2 as the Corporation's. A first draft called the game directly and so showed STIM PATCH's TRACE as the Corporation's. That was the test's fault, not the game's: the screen credits the Rustler from the controller's last action.

Prep: version 0.23.0-playtest.23, label, guide (New in 23: the music pools; the pop check), checklist Playtest 23 section. All 39 CI rules suites, 12 screenshot fixtures, and the data, map and python checks pass.

Cut: `release` fast-forwarded `4df35c4` → `f9701d8`; release CI passed with the Windows export ([run 46816667929](https://github.com/Punkwork/REDLINE/actions/runs/46816667929)); artifact `PANOPTICON-HALCYON-PLAYTEST-23-0.23.0-playtest.23-Windows-x86_64`, 98,364,348 bytes (+5.4 MB of loops), 6 files per the job log. The designer tags `playtest-23`.

## 2026-12-02 — HALCYON-AVATAR-001: Rustler start avatars (Claude Code)

The designer added WELCOME MAT, PORCH LIGHT and GARDEN GATE (three moods each) to the connected `Halcyon Ice` folder. I staged them through the desktop app and resized them from 1254 to 576 px with Lanczos; the cut-outs are clean and there was no haze. They are imported lossy. A contact sheet confirmed the moods, and an app capture shows PORCH LIGHT on ECHO's start. `test_art_compress.gd` now requires all 27 HALCYON ICE, starts included (64/0). Not in a build yet (Playtest 23 shows the drawn fallback for the starts).

## 2026-12-02 — PT23-FB-001..003: Playtest 23 feedback (Claude)

Designer, playing Playtest 23: no card reward after PANIC ROOM or the next encounter; the card panel turning up where it shouldn't (Tumbler in the SAFEHOUSE, VOID ICEPICK over SLICE COMPLETE); asked for right-click instead of hover, and a CORTEX subroutine on MOTION SENSOR.

Rewards: every reward pool has cards in the core-loop build (SHARED 16/15/3), so `_roll_rewards` can't come back empty; the only empty path is ONE-TRICK's approved drawback, and the designer confirmed having ONE-TRICK (deck 19, HALCYON cap 18). The screen now explains it. Panel: `CardView` and `Explained` sources keep the inspector open while focused, and a left-click focuses an installed program, so leaving it never closed the panel and the encounter screen stayed visible under the next overlay (HOVER-STUCK-001 only catches a hidden or freed source). The inspector now opens on a right-click, and a pointer-opened panel closes once the pointer is off the source and panel by Godot's hovered control. MOTION SENSOR has S2 CORTEX 1.

Tests: all 40 `test_*.gd` suites match the pre-change run (the only non-zero exit, `test_core_loop.gd`, is a module run by `test_game.gd`, not a script); new `test_pt23_feedback.gd` 15/0 with real pointer events, in CI. Data checks: cards valid, card blocks and maps in step, python unittests OK. Master Design PT23-FB-001..003.

## 2026-12-02 — EXPOSED-001: EXPOSED replaces DEADLOCK calls home (Claude)

Designer session on the stall problem: with only DEADLOCKs unbroken, "the player doesn't have anything to fear." We weighed calls home on a 1, 2, 3… ladder against a damaging effect on every DEADLOCK (stall cost over five responses for every HALCYON ICE; flat PULP is shielded almost every turn), then traced the cause to the design: extraction rewards staying while breaks only lower the threat. Designer's rule, named EXPOSED: while the only revealed, unbroken subroutines are DEADLOCKs, each CRED extracted also adds 1 TRACE. Calls home is retired. Recorded in Master Design, Core Rules (§5.1, §5.2, §7, §9.2, amendments), UI Design Bible and ICE Corp 1; build items and interpretations in HANDOFF. EXPOSED-001a (same session): EXPOSED is checked at the end of the turn, right after Extractors pay; Extractors pay on the BREACH turn too, then the encounter ends. The playtest report of no extraction on a BREACH turn is handed to Claude Code to reproduce (the engine already pays before the BREACH branch).

## 2026-12-02 — DEADLOCK-PAIN-001: the DEADLOCK is the pain (Claude)

Same session as EXPOSED-001. The designer judged EXPOSED, the PARTING SHOT and LETHAL to be three patches on one design gap (the lock and the danger on different keys) and chose one structural change instead: every DEADLOCK shares its key with its ICE's main threat, and BREACH ends the encounter at END TURN with nothing firing. PARTING SHOT (BREACH-001), LETHAL's doubling (FORM-001) and EXPOSED (EXPOSED-001, never built) are retired; EXPOSED-001a's end-of-turn order stays. Recorded in Master Design, Core Rules, ICE Rules Bible, UI Design Bible and ICE Corp 1. The designer redesigns the HALCYON ICE and puzzles; engine, UI and test work and the TASER question are in HANDOFF.

## 2026-12-02 — TRACE-TERM-001: TRACE terminology (ChatGPT)

Designer approved four TRACE terms; added the canonical definitions in Core Rules §7, approval record in Master Design and pending implementation/clarifications in HANDOFF. No engine or card changes; runtime not tested.

## 2026-12-02 — TRACE-TERM-001a: uncapped penetration (ChatGPT)

Designer approved the clarification: penetration is independent of meter capacity, zero penetration prevents TRACE-dependent consequences, and consequences precede the existing TRACER/reset passive effect. Reconciled Core Rules §7, Master Design decision record and HANDOFF implementation assignment. Documentation only; no card or engine changes, runtime validation pending.

## 2026-12-02 — TRACE-002a: TRACER draw-pile shuffle (ChatGPT)

Designer approved shuffling the threshold-generated TRACER into the existing draw pile rather than guaranteed top placement. Recorded in Core Rules §7, Master Design and HANDOFF. Documentation only; no engine/card changes or runtime tests.

## 2026-12-02 — TRACE-003: persistent exposure and corporate TRACER pools (ChatGPT)

Designer approved no automatic reset at 40, random corporate TRACERs on threshold and further penetrating attempts at maximum, corporation-long persistence and corporate identities. Updated Core Rules §7, Master Design (18 experimental concepts) and HANDOFF. Card data and runtime unchanged; implementation, dependency reconciliation and tests pending.

## 2026-12-02 — DESIGN-PHILOSOPHY-001: deep game, simple foundations (ChatGPT)

Designer approved the permanent guiding principle and supporting mechanical design guidelines. Recorded in Master Design §1 and linked from HANDOFF. Documentation only; no gameplay or card changes.

## 2026-12-02 — TRIGGER-AUTHORITY-001 / UPGRADE-AUTHORITY-001 (ChatGPT)

Designer requested distinct canonical master specifications. Created both, migrated PATCHWORK §1, summarized existing trigger foundations, linked owners and recorded experimental design frameworks. Full dependency reconciliation and runtime validation pending; no gameplay/card changes.

## 2026-12-02 — TRACE-003: 18 corporate TRACER card records (Claude Code)

Designer assignment (TRACE-003, database only). The 18 corporation-specific TRACERs are records in `godot/data/cards.json`, six per corporation, with the assigned IDs, names and experimental effects. They are design `experimental`, implementation `pending`, so `CardDB` keeps them out of `DEFS` and nothing deals, plays, rewards or sells them. Schema mapping: tag `TRACER`, a new `corp` field, `unplayable` and `persistent` with the keywords at the start of the text, BLOATWARE of rarity BLOAT, numbers in `params`, and open points in `unresolved` (`timing` on all 18, so no timing is assumed). The legacy `TRACER` record is unchanged; the build still runs TRACE-002 (TRACE 40 adds the legacy TRACER and sets TRACE to 20), and PANIC BUTTON still inserts it. Validator changes: experimental designs may be `pending`; TRACER family rules; a record with unresolved points can't be `implemented`. Generator: `tracers corp=…` blocks build each pool from the records, shown in Card Pools §7A. Core Rules §7 now points to the records and the view. Master Design (implementation record under TRACE-003) and HANDOFF hold the open decisions, the migration order and the interpretations to confirm.

Audit: the legacy TRACER is read by `game.gd` (overload, end of turn, BURN guards, NEW IDENTITY, SYSTEM RESTORE, Node-end clear), `ice.gd` (PANIC BUTTON), the Friendly Lie and V2 encounter screens and `main.gd`'s response preview, plus the tests and fixtures listed in HANDOFF. No run saves exist. Name collisions besides HOUSE CALL: MEMORY LEAK (a SUSPEND card; the read-only `scan_card_drift.py` keys by name and now counts 159 names for 160 records), SLEEP PARALYSIS (LUCIDA ICE) and INTRUSIVE THOUGHT (LUCIDA Bloatware). TRACE-002 and TRACE-003 each name two decisions in Master Design.

Checks: `validate_cards.py` VALID (160 cards); `gen_card_docs.py --check` in step; `export_maps.py --check` in step; Python unittests 106 OK (88 before); Godot import exit 0; all 40 CI rules suites pass with the same results as the base commit `d0ec2f2`, except `test_csa_cards` 806 → 951 (new TRACER checks); `test_spec_suspend`'s pinned total moved from 142 to 160. The 13 CI screenshot fixtures pass under Xvfb with CI's expected counts. A mutation (one TRACER marked implemented) fails both the validator and the Godot test. Comparing against `d0ec2f2`, `cards.json` gained only the 18 records; no other record or section changed. Commit `07b52f1`.

## 2026-12-03 — CSA-07 ICE C1: canonical ICE records (Claude Code)

Designer 2026-12-02: "yes please start on CSA-07 first" (ICE). Moved every ICE table out of `ice.gd` into `godot/data/ice.json` (`panopticon.ice/1`): 35 ICE records with `status`, `decisions` and `note` (the old comments), HALCYON's roster (Tier 1, Tier 2, Mini-Boss, Central Node, victory CRED, PURGE), the slice map, the OPEN-003 starts, the Puzzle 01 formations, CRED reserves and PULP curves. FOND MEMORIES' numbers are now MEMORY LANE's `signature_params`. `IceDB` loads the file read-only with its API unchanged and gains `design_status()`. No ICE value, roster or rule changed.

Checks added: `test_csa_ice.gd` (parity with `tests/csa_icedb_snapshot.txt`, written from the old constants before the move; 195 checks), `tools/csa/validate_ice.py` (schema, effects and their parameters, links, rosters, decisions, copy guards; CI) with 21 tests in `tests/python/test_validate_ice.py`. A mutation (CAPTCHA STR 6 → 7, a start reserve 23 → 24) fails the parity test; each validator rule has a negative test. Two consumers of the old shape updated: `test_spec_puzzle_01.gd` (read the experimental mark as a string; it hit a SCRIPT ERROR that still exited 0) and `test_csa_cards.py` (looked for HOUSE CALL in `ice.gd`). Read-only drift scan `tools/csa/scan_ice_drift.py`: 89 ICE table rows in 10 active docs, 26 with a STR that differs from the build (Core Loop, ICE Corp 1, Upgrades/Events/Escape); evidence `docs/architecture-v2/evidence/csa-07/ice_drift.json`. Retiring or generating those tables waits for the designer (HANDOFF, CSA-07).

Results (base = `dc3af09`, run from a clean worktree): import exit 0; all 40 CI rules suites give the same pass counts as the base (e.g. `test_game` 1560/0, `test_arch_v2_parity` 3933/0, `test_spec_puzzle_01` 277/0, `test_map_tier` 195/0, `test_spec_memory_lane` 139/0, `test_spec_hearth` 125/0), plus the new `test_csa_ice` 195/0; `SIM=1 test_game` 1560/0; no SCRIPT ERROR, Parse Error or Assertion failed. Python: `validate_cards.py` VALID, `validate_ice.py` valid, `gen_card_docs.py --check` and `export_maps.py --check` in step, `unittest discover` 127 OK. Screenshot fixtures (Xvfb, the 12 script fixtures in CI's list): all exit 0, no errors, with CI's expected counts (ARCH-V2 ICE 42, CRED COST 4/0, UI-PROTOCOL-001 6, UPLINK ROOM 4, NODE MAP 6, SIGNAL BARCODES 4, MEMORY LANE 4, HALCYON REVEAL 33, HEARTH 4, PUZZLE 01 7, SUSPEND 5, UI-TYPO-003 4); the UI-TYPO-002 scene fixture was not run. LOG-001: four 2026-12-01 entries archived (note above). Commit `bc8e040`.

## 2026-12-03 — PLAYTEST-ICE-001, DEADLOCK-PAIN-001, TRACE-003: playtest ICE and the new rules built for review (Claude Code)

Designer brief PLAYTEST-ICE-001 ("Claude Code, here"; TRACERs at END TURN in hand; ACTIVITY REPORT's TRACE like any TRACE; keep HOUSE CALL). Commits on `claude/wonderful-hypatia-fb7e7g`:
- `1b40955`: DEADLOCK-PAIN-001 in the engine (BREACH ends the encounter at END TURN, nothing fires; PARTING SHOT, LETHAL doubling and calls home removed; UI text updated) and TRACE-003 / TRACE-002a / TRACE-TERM-001a (no reset at 40; a random HALCYON TRACER per positively penetrating TRACE at 40, shuffled into the draw pile after the subroutine, kept in the run deck; NEW IDENTITY and `begin_corporation` remove them; THRESHOLD riders need penetration). HALCYON's six TRACERs built (`cards.json` timing `END_TURN_IN_HAND`). About 20 test files moved from PARTING SHOT / LETHAL / calls home to the new rules.
- `0f88593`: 24 playtest ICE and 21 formations in `godot/data/ice.json`; randomized 1–2-layer Nodes (`Game._playtest_node`); new effects (pulp_mode TRACER and EXPOSURE, per_penetration riders, trace_mode MAX, CRED_LOSS, UNLOAD); a threat on the bare DEADLOCKs of the opening ICE, MEMORY LANE and THE HEARTH; validator and Python tests; `test_spec_playtest_rules.gd`; `sim_playtest_ice.gd`.

Results (Godot 4.3 headless): all 42 CI suites pass, among them `test_game` 1614/0, `test_csa_cards` 1041/0, `test_csa_ice` 202/0, `test_spec_playtest_rules` 1620/0, `test_map_tier` 195/0, `test_uplink_map` 372/0, `test_spec_trace_caps`, `test_spec_hearth` 125/0, `test_spec_memory_lane` 139/0; no SCRIPT ERROR, Parse Error or Assertion failed. Python: `validate_cards.py`, `validate_ice.py`, `gen_card_docs.py --check`, `export_maps.py --check` pass; `unittest discover` OK. Screenshot fixtures: the 12 in the CI list write their expected counts (ARCH-V2 ICE 42, CRED COST 4/0, UI-PROTOCOL 6, UPLINK 4, NODE MAP 6, SIGNAL 4, MEMORY LANE 4, HALCYON REVEAL 33, HEARTH 4, PUZZLE 7, SUSPEND 5, UI-TYPO-003 4). Bot sims (30 runs per Rustler, generated map): average row reached is comparable to the pre-change build; the bot clears no whole map in any configuration; an ACTIVITY REPORT feedback loop appeared with the old roster (details and interpretations in Master Design PLAYTEST-ICE-001). Nothing approved: the roster awaits the designer.

## 2026-12-03 — PLAYTEST-ICE-001: designer decisions recorded (Claude Code)

`architecture-v2` fast-forwarded `218c39a` → `bf3a42f` (designer: "Yes ff architecture v2"). Designer: playtest roster and the six changed ICE records approved; interpretations confirmed; SUSPEND cards for ECHO only in this playtest. TASER: Claude Code's question asked to approve a "new effect" that does not exist; the designer then said "leave taser as is" (card unchanged). The ACTIVITY REPORT feedback loop stays open. Recorded in Master Design PLAYTEST-ICE-001 and HANDOFF. Docs only; no code or data changed.

## 2026-12-03 — PLAYTEST-ICE-001a: ACTIVITY REPORT earns no TRACER; TASER left as is (Claude Code)

Designer: "leave taser as is" (TASER unchanged) and, for the ACTIVITY REPORT loop, "go with option 2": its TRACE still counts and can reach 40 but never adds a TRACER. Built: `Game.add_trace(n, during_response, earns_tracer = true)`; ACTIVITY REPORT passes false. Card text and decision in `cards.json`, generated Card Pools §7A block, Python TRACE-003 expectation, Core Rules §7 TRACER line, Master Design PLAYTEST-ICE-001a, HANDOFF. Checks: `validate_cards.py` VALID, `gen_card_docs.py --check` and `export_maps.py --check` in step, `validate_ice.py` valid, Python unittest OK; Godot import 0; all 42 CI suites pass with 0 failed (`test_spec_playtest_rules` 1620 → 1622: no TRACER from ACTIVITY REPORT at 38 or at 40, other TRACE at 40 still adds one). Sim RIOT 30 runs: old roster 164 → 43.7 TRACERs a run, playtest roster 2.2.

## 2026-12-03 — RELEASE-002: prepare HALCYON PLAYTEST 24 (Claude Code)

Designer: "cut a playtest build". Prep commit on `architecture-v2`: `config/version` 0.24.0-playtest.24, selection-screen label, bundled guide (New in 24: DEADLOCK-PAIN-001, BREACH ends the encounter, TRACE-003 TRACERs listed, the PLAYTEST-ICE-001 roster and relationships, ECHO's SUSPEND cards; known issue carried), core-loop checklist Playtest 24 section, HANDOFF row. Checks on the prep tree: Godot import 0; all 42 CI rules suites 0 failed; the 12 CI screenshot fixtures and the UI-TYPO-002 event fixture write their expected counts; card, ICE, generated-doc and map checks pass; Python unittest OK. The cut (release fast-forward, CI runs, artifact check) follows in the next entry.

## 2026-12-03 — RELEASE-002: HALCYON PLAYTEST 24 cut (Claude Code)

Prep `3759cbd` (replayed on top of two ChatGPT OPS-001 commits that landed on `architecture-v2` during the prep; content unchanged from `7cc18d7`). `architecture-v2` CI passed ([run 47031313464](https://github.com/Punkwork/REDLINE/actions/runs/47031313464)). `release` fast-forwarded `f9701d8` → `3759cbd`; release CI passed with the Windows export ([run 47032322076](https://github.com/Punkwork/REDLINE/actions/runs/47032322076)). Artifact `PANOPTICON-HALCYON-PLAYTEST-24-0.24.0-playtest.24-Windows-x86_64` ([15683809367](https://github.com/Punkwork/REDLINE/actions/runs/47032322076/artifacts/15683809367)), 98,994,544 bytes, zip SHA-256 `587b8229…6688c3a`. The download host `productionresultssa31.blob.core.windows.net` is blocked by the session network, so it was checked from the job log only: the job checked out `3759cbd`; the export step wrote BUILD_COMMIT.txt and SHA256SUMS.txt and copied the guide and both checklists; 6 files uploaded; no SCRIPT ERROR or Parse Error. Not verified hands-on; the designer's first launch is the check. Next: the designer tags `playtest-24`.

## 2026-12-05 — RELEASE-002: `playtest-24` tag verified (Claude Code)

The designer created tag `playtest-24` with the GitHub pre-release [HALCYON PLAYTEST 24](https://github.com/Punkwork/REDLINE/releases/tag/playtest-24). Verified: the tag points at `3759cbd` (the `release` head and the Playtest 24 prep commit), pre-release, not a draft. Noted for the designer: `playtest-22` (`4df35c4`) and `playtest-23` (`f9701d8`) were cut but never tagged.

## 2026-12-05 — BRANCH-MERGE-002: the 2026-12-02 DEADLOCK-PAIN-001 build brought in (Claude Code)

Designer: Playtest 24 lacked the 2026-12-02 DEADLOCK-PAIN-001 build (`0d8d78d`, `170ab17` on `claude/deadlock-pain-001-engine-8l2auh`, never pushed to `architecture-v2`); "YES. do that now." Full-history branch audit (every remote branch, patch-equivalence against `release`): this was the only game work missing; `claude/dazzling-einstein-yrlx6h` was settled by BRANCH-MERGE-001, `claude/hearth-central-node-boss-equfkp`'s `b34e15f` was rebuilt as `74f9add`, `codex/card-review-tool` is an unmerged standalone HTML tool, `review/cards-002` is archived. `0d8d78d` applied on top of `architecture-v2`; 17 conflicted files resolved by keeping the current code and porting what it lacked (BREACH-turn payout log and screen line, PARTING SHOT flyout wiring, `breached` forecast key, zero PULP forecast after BREACH, END TURN hover, calls-home count removed, comments); its clean changes kept as they were (flyout and token retirement, `test_spec_deadlock_pain.gd`, CI, fixture 28, docs). `test_arch_v2_batch3.gd`'s END TURN hover check follows the merged wording. HANDOFF's DEADLOCK-PAIN-001 and EXPOSED-001 build rows, never updated, now BUILT / FIXED / NOT BUILT. Checks: Godot import 0; all 43 CI suites 0 failed (`test_spec_deadlock_pain` 149/0, `test_game` 1614/0, `test_spec_playtest_rules` 1622/0); 12 CI screenshot fixtures at their counts; UI-TYPO-002 event fixture 28 · PASS. Master Design BRANCH-MERGE-002.
