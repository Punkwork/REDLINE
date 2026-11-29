# PANOPTICON Card Review Tool

Open `tools/PANOPTICON_card_review.html` in a browser. It is a self-contained review tool with the current `godot/data/cards.json` data embedded at build time.

## Workflow

1. Search or filter the card list.
2. Review one card at a time.
3. Edit common attributes directly.
4. For ICEPICK programs, edit the program class, ICE specialization, base STR, boost, and break fields explicitly.
5. Edit strategy roles using the strategy grid.
6. Choose **Approve**, **Modify**, **Reject**, or leave the card **Pending**.
7. Export `PANOPTICON_card_review_manifest.json`.
8. Give the manifest to Claude Code. The tool does not modify `cards.json`.

The manifest includes the source commit SHA, decision, changed attributes, reviewer note, and timestamp. Claude Code must validate and apply it against the canonical database without changing pending cards or inventing unresolved decisions.

The tool is intentionally on the `codex/card-review-tool` branch. It does not change the game database.
