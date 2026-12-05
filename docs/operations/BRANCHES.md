# Branch register (BRANCH-CHECK-001)

Branches whose work is **deliberately not** on `architecture-v2`, with the reason. `tools/ops/branch_audit.py` reads this table: a branch whose changes are all on `architecture-v2` needs no row; any other branch must have a row here, at its current tip, or it is **UNSETTLED** (stranded work). The release CI fails while a branch is unsettled.

Add a row only for a recorded decision (Master Design, HANDOFF or the log), never to silence the check. If a registered branch gets new commits, its row no longer matches and the branch is unsettled again. Remove a row when its branch is deleted.

| Branch | Tip | Disposition | Record |
|---|---|---|---|
| `claude/dazzling-einstein-yrlx6h` | `1f5dd96` | superseded | BRANCH-MERGE-001 (Master Design PT17-FB-001): PT17-FB-001 brought over as `d7ac733`; PT17-FB-002 covered by HOVER-STUCK-001; its RECHARGE-002 replaced by the later one (`940dcae`); its Playtest 17 record is history |
| `claude/hearth-central-node-boss-equfkp` | `1fddf84` | superseded | BRANCH-CHECK-001 audit 2026-12-05: an early build of THE HEARTH (`b34e15f`), rebuilt as `74f9add` (HEARTH-001, in every build since Playtest 16) |
| `codex/card-review-tool` | `980a7dc` | tool, not merged | BRANCH-CHECK-001 audit 2026-12-05: Codex's standalone HTML card review page (`tools/PANOPTICON_card_review.html`), not game code. Designer 2026-12-05: "i would leave it as a separate branch" |
| `review/cards-002` | `070dae6` | archived | CARDS-002 review branch, kept as history; approved and built as CARDS-003 (`9354e2f`) |
