

## 2026-11-28 — MAP-TIER-001b follow-up answers recorded (Claude Code)

Designer: Mini-Boss and boss stats "will be developed shortly. Use stand in encounters for now"; Tier 2 Node names after the layer-1 ICE, yes; 1 or 2 layers fixed per map, "sounds good". Recorded in Master Design (MAP-TIER-001b) and HANDOFF. Documentation only; no code change.

## 2026-11-28 — MAP-003a map visibility built (Claude Code)

Designer reminder: "the player can only see what the next layer of nodes looks like unless they extract every CRED from a node" (Core Rules §10.1, MAP-003a). The map board had drawn every Node and named its ICE on hover. Now `Game.map_visible` shows rows up to the next one, plus the BOSS; draining every layer's reserve in a Node reveals every Node within 3 steps of it (`revealed`, cleared on a new run or map). `NodeMapScreen` draws only visible Nodes and the links between them, and an unvisited Node's hover gives its type only (the Opening Node is named). Interpretations in HANDOFF. Tests: test_uplink_map 301/0 (new visibility checks: start, partial reserve, full reserve, 3-step limit, 2-layer Node, new run), test_map_uplink_ui 21/0 (hidden pins and links, type-only hover); every other suite unchanged and 0 failed (test_game 453/0, also SIM=1). Fixture shot_node_map now 6 (new `map_03_revealed`; CI count updated); shot_uplink_room 3, shot_signal_barcodes 4, shot_arch_v2_ice 42. `tests/python` OK; export_maps `--check` in step. No release.

## 2026-11-28 — MAP-003a answers: BOSS and Mini-Boss always shown (Claude Code)

Designer: "Boss and mini boss always shown"; full-drain on every layer and reveal timing confirmed. `Game.map_visible` now also always shows the Mini-Boss (category only). Recorded in Master Design and HANDOFF. Tests: test_uplink_map 341/0 (BOSS and Mini-Boss shown on all 20 maps), test_map_uplink_ui 21/0, test_map_tier 242/0, test_game 453/0, app 33/0; shot_node_map 6.
