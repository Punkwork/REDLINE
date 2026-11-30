

## 2026-11-28 — CARD-REVIEW-001 engine items built (Claude Code)

Designer, 11:48: the card-review items are approved. VOID ICEPICK reveals the next concealed subroutine after each of its breaks (`_reveal_next`). A TASER break sets the ICE's `no_parting_shot` flag for the encounter. STACK SMASH lowers every ICE by its EXPLOIT count (record: no target, `params.str_per`). Records are aligned and the generated doc blocks regenerated; no divergent cards remain. Tests: new `test_spec_card_review` 16/0 (in CI); test_csa_cards 553/0; Python 86; parity 4,017/0; every other suite 0 failed. Ghostware engine effects are held (11:49).

## 2026-11-28 — CSA-06/07: Ghostware single source (Claude Code)

Designer 11:48: "make Ghostware have a single source of truth, just like was done for cards … CSA 06 and CSA 07 … the first two steps"; 11:49: Ghostware effects held.
- **Step 1 (generated tables):** the hand Ghostware tables in Upgrades/Events/Escape §2.2–2.4, Deck Synergy §9.3, ICE Corp 2 §8 and ICE Corp 3 §9, and the four Rustler ORIGIN lines, are now `GENERATED:ghostware` blocks rendered from `cards.json` by `tools/csa/gen_card_docs.py`; `--check` (already in CI) catches drift. Design notes moved into each record's `note` field.
- **Step 2 (ORIGIN text):** the four ORIGIN records carry their text; `CardDB.RUSTLERS[*].origin_text` reads it through `_origin_text()`.
- **Tests:** `test_gen_card_docs.py` gains two tests (each of the 41 records shown in exactly one block; a hand edit or a record change fails `--check` until regenerated); `test_csa_cards.gd` checks each Rustler's ORIGIN text equals its record.
- **Results:** validate_cards VALID (127 cards); gen_card_docs `--check` in step (6 docs); export_maps `--check` in step; `tests/python` 88 OK; test_game 453/0; test_csa_cards 557/0; parity 4,017/0 (3,937 actions); every other suite 0 failed.
