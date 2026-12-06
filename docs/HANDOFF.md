# PANOPTICON — HANDOFF (`core-v2`)
**Branch started:** 2026-12-05 · **Owner of decisions:** the designer (John Stevers) · **Record:** CORE-RESET-002

The live to-do list for the new core. One list, thin on purpose while the rules are still moving (`AGENTS.md` §1a).

**The pre-reset HANDOFF** — hundreds of decisions from the old core, most of them paused — is `docs/HANDOFF.md` on `architecture-v2`, and in this branch's history. Nothing is lost; do not copy it back here. Items from it that are **not** about the encounter rules (art, the map, Node rooms, the Uplink, dialogue, the world) are still live and are pulled into the table below as they come up.

**Statuses:** **TO DO** (decided, not started) · **IN PROGRESS** (name who) · **BUILT** (needs a playtest or check) · **DONE** · **WAITING** (needs a designer decision).

---

## Where the work is

| ID | What | Owner | Status |
|---|---|---|---|
| CORE-RESET-002 | Cut `core-v2`; amend `AGENTS.md` = `CLAUDE.md`; retarget the branch audit; this HANDOFF | Claude | **DONE** (this commit; signpost on `architecture-v2` is `ec4bc43`) |
| KIT-V2-001 | Browser kit v2: 6 new ICE (POP-UP, LOYALTY CARD, PRIVACY POLICY, PAYWALL, THE AUDITOR, THE CURATOR), 16 new cards incl. the RECKLESS family, GHOSTWARE as the elite's reward (7 pieces), CONCEALED subroutines, the playtest-2 rulings, PRY BAR as a second HARD 3 answer and an Uplink staple, full effect logging and per-run JSON export | Claude | **BUILT**, with the designer. Machine-tested: 60 random runs, 25 forced runs covering every card, ICE, Ghostware, elite and boss, 300 greedy-bot runs; no console or page errors |
| KIT-V2-002 | Playtest kit v2, 6–8 runs, download the runs | Designer | **IN PROGRESS**, to 2026-12-08 evening |
| RULES-MODULE-001 | Pull the kit's rules out of the page into one module the kit and the bot both run on. **This is the executable spec** the Godot core is later validated against (`AGENTS.md` §1a condition 1) | Claude | TO DO, 2026-12-08 |
| BOT-001 | Bot over ~10k runs on the rules module: win rates, must-pick cards (BRIBE is the suspect), never-played cards, encounter length, the HEAT curve | Claude | TO DO, after KIT-V2-002 |
| RUSTLER-002 | A second Rustler, to test the shared-6 + identity-6 starter split. **WAITING:** which one returns first — ECHO, RIOT or VECTOR? | Claude | WAITING on the designer |
| ASSET-INV-001 | Asset inventory on this branch: which art maps to something kit v2 still has, which is orphaned, what is missing. The designer notes most card art can be re-pointed by filename, so the deliverable is a **rename manifest**, not a gap list. No rules dependency — can run now | Claude Code | TO DO |
| GODOT-D1-001 | Godot skeleton on this branch: project, asset import, CI. No rules dependency — can run now | Claude Code | TO DO |
| FREEZE-001 | Freeze gate: one kit version survives ~8 designer runs and a bot pass with no rule change. Deliverable: a short core rules doc replacing the patched one | Designer approves | WAITING |
| GODOT-D2-001 | The encounter core in Godot, built to the frozen rules doc, with a parity test against the rules module | Claude Code | BLOCKED by FREEZE-001 |
| GODOT-D3-001 | Port the map (MAP-003f V5 generator and its 20 maps), the Uplink room, the three Node rooms and the reward screen | Claude Code | TO DO, after GODOT-D2-001 |
| OLD-CORE-DELETE-001 | Delete the paused encounter engine and its retired-rule tests from this branch, as one reviewable commit with the file list named in advance. Git history and `architecture-v2` keep them | Claude Code | **WAITING** on the designer |

## Open questions for the designer

| # | Question | Raised |
|---|---|---|
| 1 | Which Rustler returns first: ECHO, RIOT or VECTOR? (RUSTLER-002) | 2026-12-05 |
| 2 | Go ahead with OLD-CORE-DELETE-001, and should the file list come for review first? | 2026-12-05 |
| 3 | Row 4 in kit v2 is where runs die (211 of 300 bot deaths). PAYWALL + POP-UP is ~11% harsher than FREE TRIAL + CAPTCHA. Good puzzle or wall? | 2026-12-05 |
| 4 | Is the Ghostware prize enough to pull you past the SAFEHOUSE at the fork? If not, HOUSE CALL's difficulty gets revisited (the designer held it at kit v1 numbers: "it's worth the reward") | 2026-12-05 |
| 5 | Should `architecture-v2` stop being the repository default branch, and `core-v2` take its place? Left alone for now | 2026-12-05 |

## Paused with the old core

The encounter engine (`game.gd`, `cards.gd`, `ice.gd`), the mechanical half of the 127 card records, the spec tests for retired rules, and every open item that depends on them: TENSION-001, DEADLOCK-PAIN-001, PULP-STR-002, the CSA sequence, PROBE/CORTEX/CHAIN reconciliation, MAP-TIER-001 and ESCAPE-ICE-001's ICE rosters, SIGNAL-002's build. Paused, not cancelled; they live on `architecture-v2`. Several will come back in a different shape once the new core freezes — the map, Nodes, Signal barcodes and the world are unaffected by the reset.
