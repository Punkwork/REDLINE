

## 2026-11-28 — UI-PROTOCOL-001 answers (Claude Code)

Designer, 09:36: SALVAGE triggers per copy and its pick is mandatory (as built); add at least one 2-layer and one 3-layer ICE Node to the HALCYON map (to build); on a fatal parting shot the Protocols stay and the run ends (as built).

## 2026-11-28 — UI-PROTOCOL-001 answers complete (Claude Code)

Designer, 09:39: SPAM clearing is not a card play; ROT reaching 0 STR counts for FEEDBACK LOOP; the paperclip note choices are confirmed. The REPRISE change and the 2- and 3-layer HALCYON Nodes are queued for the next build (not started); the Node map and Uplink room come first.

## 2026-11-28 — UPLINK-SPEC-001 visual recovery (ChatGPT)

Designer reconfirmed the three upright CAP vials side by side in a wall-mounted fuse-bank and authorized repository handoff. Recovered visual placement summary recorded in UI Design Bible; Master Design records provenance; HANDOFF directs Claude Code to existing map and Uplink contracts. Original chat URL, annotated mockup, exact coordinates and asset path remain unverified; no invented pixel coordinates. Existing V5 validation reused. Documentation only; no engine/assets changed, no gameplay tests run, no release.

## 2026-11-28 — UPLINK-SPEC-001 / MAP-003f: map board and Black Market Uplink (Claude Code)

Brief from the designer (09:51); handoff in `67099c1`.
- **Map.** `tools/map/export_maps.py` runs the validated V5 generator unchanged (no re-investigation) and writes 20 maps to `godot/data/maps/map003_v5.json`; CI checks the file for drift. `Game.use_generated_map` builds `map_rows` from it, and the slice `IceDB.MAP` stays the default for tests. New runs in the app use a generated map. `NodeMapScreen` draws it on BG_MAP_HALCYON: one column per row, inked links, open Nodes glowing, the inspector on hover/focus, and `enter_node` on click.
- **Uplink.** `UplinkVisit` builds a seeded shelf on entry (8 unique cards, 5/2/1, 6 shared + 2 Rustler, one at half price) and 3 CAPS. Purchases are atomic: cards go to the compiled deck and CAPS to the rack, with replacement when the rack is full. The Clinic removes CORTEX only. A developer override exists for playtest stock. `UplinkRoom` places these on BG_NODE_UPLINK_UNDERWORLD (4×2 cards, three-vial fuse bank, three Ghostware medallions, the register, the Clinic grille); `main.gd` shows the map and the room in place of the legacy map overlay.
- **Tests:** new `test_uplink_map` 257/0, `test_map_uplink_ui` 17/0 and Python `test_map_export` (86 passed in all). Unchanged: test_game 453/0, app 33/0, parity 3,997/0, csa_cards 548/0, coverage 511/0, CSA-04 47/0, and every other suite 0 failed. Fixtures: `shot_uplink_room` 3, `shot_node_map` 2, `shot_arch_v2_ice` 42, `shot_ui_protocol_001` 6. `shot_arch_v2_app` (not in CI) now pins the slice route.
- **Blocker:** Ghostware has no canonical records (CSA-07), so it isn't stocked. Interpretations are listed in HANDOFF. The queued REPRISE change and multi-layer Nodes are untouched. No release.

## 2026-11-28 — CARD-REVIEW-001 Generalist starter review (ChatGPT)

Eight unique starter cards approved; canonical flavor/strategy recorded, GHOST SIGNAL 1 BW, VOID ICEPICK approved reveal recorded as divergent. Core Rules cost reconciled. HANDOFF queues engine reconciliation and existing acceptance checks. No runtime tests run by ChatGPT; no release.

## 2026-11-28 — REPRISE, multi-layer Nodes, Ghostware records, Node rooms (Claude Code)

Designer, 10:13: REPRISE change approved, 2- and 3-layer Nodes approved as is, a canonical database for Ghostware, and DEAD DROP / Console Lab / SIGNAL as rooms with backgrounds only. The backgrounds were already in the repo.
- **REPRISE.** `Game.play_def` gives REPRISE its previous SCRIPT's targeting and modes, chosen fresh. A BURNED previous SCRIPT blocks it (`last_script.burned`). The SCRIPT's +TRACE applies again, and a repeated PROBE adds to the PROBE count. The V2 card model and the mode keys read `play_def`. REPRISE's `cards.json` record is aligned (text "ECHO the previous SCRIPT played this turn.", implemented).
- **Ghostware.** `cards.json` `ghostware` has 41 records (general 24 incl. the four Deck Synergy ones, reserve 4, HALCYON / IRONWATCH / LUCIDA 3 each, 4 ORIGINs) with set, effect, drawback, price (P5-008) and status/decisions. `validate_cards.py` checks them. `CardDB.GHOSTWARE` and `ghostware_for_sale()` read them, and `UplinkVisit` stocks and sells them. Only HEARTBEAT, MINIMAL INSTALL, ONE-TRICK and the ORIGINs have engine effects, so only those three are for sale.
- **Map.** Row 9's ICE Nodes have 2 layers and the BOSS 3. Unbuilt Nodes enter `NODE_ROOM` (`NodeRoomScreen`: painted room, name, LEAVE).
- **Tests:** test_uplink_map 291/0 (layers, rooms, Ghostware stock and purchase), test_ui_protocol_001 135/0 (REPRISE: fresh target, penalties, BURNED source, PROBE modes and count, conservation), test_map_uplink_ui 17/0, Python 86. Unchanged: test_game 453/0, app 33/0, parity 3,997/0, csa_cards 548/0, CORTEX 26/0, every other suite 0 failed. Fixtures: shot_node_map 5 (3 rooms added), shot_uplink_room 3, shot_arch_v2_ice 42, shot_ui_protocol_001 6.
- **Missing art:** HEARTBEAT, MINIMAL INSTALL, ONE-TRICK have no GW_ icons (initials shown). No release.
