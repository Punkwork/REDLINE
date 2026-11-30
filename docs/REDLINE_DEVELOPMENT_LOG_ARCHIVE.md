

## 2026-11-28 — GHOST-SCRAMBLED-001: SCRAMBLED ID text (Claude Code)

Designer 12:04–12:06, text only. The `SCRAMBLED_ID` record in `cards.json` now reads "Ignore the first TRACE in each turn. You cannot reduce your TRACE."; price 100 CRED unchanged; decision added. The Upgrades/Events/Escape §2.2 table was regenerated. The effect isn't built (Ghostware effects held). Checks: validate_cards VALID; gen_card_docs `--check` and export_maps `--check` in step; `tests/python` OK; test_csa_cards 557/0, test_uplink_map 291/0, test_map_uplink_ui 17/0, test_game 453/0.

## 2026-11-28 — CONSISTENCY-001 / MAP-003f: map docs reconciled with the 16-row map (Claude)

Designer, 15:07–15:10: the docs still described the four-row slice and the escape, and the Claude Project copies were older still; "fix those to match map 003F and today's build. Then refresh the project copies." Documentation only; no rule decided, no code or data changed.
- **Core Rules §10** rewritten from the approved MAP-003 / 003a / 003b / 003c / 003e / 003f records: 16 rows, 15 Nodes and the boss on every route, row 9 Mini-Boss, 8 encounters + 7 other Nodes (2–3 Uplinks, 1+ each of the rest), no escape (§10.3 retired), visibility rule. §1 and one §9.1 sentence no longer mention the escape. Closes D2 in `prototypes/map/MAP003F_V5_REPORT.md` §9.
- **AGENTS.md / CLAUDE.md** (identical), **ARCHITECTURE.md** (Slice boundaries: Map and Central Node rows; `ice.gd` line) and **REDLINE_CURRENT_STATUS.md** (pointer: the page describes `main`) now say what `architecture-v2` plays.
- **REDLINE_UPGRADES_EVENTS_ESCAPE.md** §2.5 and §4 marked amended / superseded by MAP-003.
- **Claude Project copies** refreshed from this commit.
- **Not changed:** `HALCYON_PLAYTEST_GUIDE.md` still matches the released Playtest 13 build (four rows); it updates with the next build (RELEASE-002 step 1).
- **Checks:** `tests/python` and `tools/csa/scan_node_authority.py` (results below in HANDOFF).

*Interpretations to confirm:* MAP-003's "barcode for the signal" read as the payload's First Signal fragment, revealed on leaving after the boss (Core Rules §10.2).
