# PANOPTICON — HANDOFF (`core-v2`)

> **Moved (REPO-NEW-001):** active work is now in `Punkwork/PANOPTICON`. This list is frozen here.
**Branch started:** 2026-12-05 · **Owner of decisions:** the designer (John Stevers) · **Record:** CORE-RESET-002

The live to-do list for the new core. One list, thin on purpose while the rules are still moving (`AGENTS.md` §1a).

**The pre-reset HANDOFF** — hundreds of decisions from the old core, most of them paused — is `docs/HANDOFF.md` on `architecture-v2`, and in this branch's history. Nothing is lost; do not copy it back here. Items from it that are **not** about the encounter rules (art, the map, Node rooms, the Uplink, dialogue, the world) are still live and are pulled into the table below as they come up.

**Statuses:** **TO DO** (decided, not started) · **IN PROGRESS** (name who) · **BUILT** (needs a playtest or check) · **DONE** · **WAITING** (needs a designer decision).

---

## Where the work is

| ID | What | Owner | Status |
|---|---|---|---|
| AGENT-OWN-001 | Write boundaries: ChatGPT adds new files only (reports, art reference) and, with Claude, edits the CORE-RESET-003 structure files; Claude Code/Claude own the rest. Agent files §2a. **Open:** the same limit in ChatGPT's own project instructions | Designer (ChatGPT side), Claude Code | DONE in repo; ChatGPT-side instructions TO DO |
| CORE-RESET-002 | Cut `core-v2`; amend `AGENTS.md` = `CLAUDE.md`; retarget the branch audit; this HANDOFF | Claude | **DONE** (this commit; signpost on `architecture-v2` is `ec4bc43`) |
| KIT-V2-001 | Browser kit v2: 6 new ICE, 16 new cards incl. the RECKLESS family, 7 Ghostware rewards, CONCEALED subroutines, playtest-2 rulings, PRY BAR, effect logging and per-run JSON export | Claude | **BUILT**; the exact source the designer played is `docs/playtests/kit-v2/kit-v2-source.html` (artifact version `1796529846-9ca8`, KIT-SOURCE-001) |
| KIT-V2-002 | Playtest kit v2, 6–8 runs, download the runs | Designer | **DONE**: 33 runs, 3 won, no numbers edited (`docs/playtests/kit-v2/runs-33.json`) |
| KIT-V2-REVIEW-001 | Review of the 33 runs: what works, what kills runs, kit v2.1 proposals, development next steps, the content list for the art plan | Claude Code | **DONE** (this commit): `docs/playtests/kit-v2/KIT-V2-REVIEW-001.md` |
| KIT-V21-001…006 | Kit v2.1: HEAT from a fight's 4th response (the one rule change), THE AUDITOR's TRACE, PAYWALL 5 / 5, boss held, the SNIP fallback, the Uplink scrub. Review §3.7; options taken in Master Design | Claude Code | **BUILT** (approved 2026-12-09): `docs/playtests/kit-v2.1/`, published to the kit artifact (version `1796782980-088d`) |
| KIT-EXPORT-002 | The kit exports seed, every player action, every offer, and VITAE/TRACE per stop, with a seeded PRNG, so each designer run can be replayed (bot calibration, Godot parity) | Claude Code | **BUILT** in kit v2.1: 40 of 40 bot runs replay exactly from seed and actions |
| KIT-V21-PT | Playtest kit v2.1, about eight runs, download the runs (the freeze candidate: KIT-V21-001 restarted the count). **Designer, 2026-12-09:** v2.1 feels "a little too easy"; at least 15 runs, to demonstrate it (DIFFICULTY-001) | Designer | IN PROGRESS (designer) |
| DIFFICULTY-001 | Difficulty target: kit v2's, "difficult but not impossible". v2.1 is too easy, "perhaps ok for the first 8 levels, but it should be harder". Measure the designer's v2.1 runs against the 33 v2 runs: win rate, VITAE and TRACE per stop, HEAT taken, scrub and SNIP-fallback use. Then propose a fix; a numbers-only fix keeps the freeze count, a rule change restarts it | Claude Code (analysis), designer (decision) | WAITING on KIT-V21-PT runs |
| RULES-MODULE-001 | After kit review, extract its rules into one executable module used by the kit and bot; Godot later proves parity against it | Claude | TO DO; source in the repo, extraction plan in the review §4 step 2 |
| BOT-001 | Bot over ~10k runs on the rules module: win rates, must-pick cards (BRIBE is the suspect), never-played cards, encounter length, the HEAT curve | Claude | TO DO; calibrate against the 33 kit v2 runs, then measure kit v2.1 (built 2026-12-09) — its exports replay exactly, so designer runs become calibration cases |
| RUSTLER-002 | A second Rustler, to test the shared-6 + identity-6 starter split. **WAITING:** which one returns first — ECHO, RIOT or VECTOR? | Claude | WAITING on the designer |
| ASSET-INV-001 | Inventory only individually approved legacy graphics/illustrations, UI artwork/reference assets, audio, sound effects, music and redistributable fonts. Record source/canonical path, stable ID, provenance/licence, hash and status. No code, scenes, mechanics, maps, dialogue or game data carry over | Claude Code | **SUPERSEDED** by ASSET-RESET-001 (designer 2026-12-09: no previous assets this iteration) |
| GODOT-LOOK-001 | Look layer for the approved screen look (MOCKUP-002d) in godot_v2/: palette, Saira fonts, chamfered panels, ICE plates, cards, forecast, hand, placeholder stage; presentation only, fed by a labelled fixture (`fixtures/encounter_row4_turn4.json`), no rules. `tests/test_look.gd` 76 passed / 0 failed. Compare with `tools/v2/compare_look.py` | Claude Code | BUILT; PROPOSED, awaiting designer review |
| GODOT-D1-001 | Create a clean Godot project under godot_v2/; establish CI. No legacy scripts, scenes, gameplay data or assets (ASSET-RESET-001). Proposed scope, none of it needing the freeze: data loader and validation, shared seeded PRNG, parity-harness scaffold, greybox app flow with placeholder art keyed by asset ID, asset pipeline (review §4 steps 5–10) | Claude Code | TO DO; scope PROPOSED |
| MOCKUP-ASSETS-001 | Analyse the designer's new mockup play screens and derive the image-asset list for the new build (ASSET-RESET-001), against the kit v2 content list (review §5) and ART-ASSET-001 | Claude Code | **DONE** (this commit): `docs/art-production/MOCKUP-ASSETS-001_IMAGE_ASSET_LIST.md`; references in `docs/art-production/reference/` (VISUAL-TARGET-001) |
| ART-DECISIONS-001 | Designer answers MOCKUP-ASSETS-001 §3: Q1 ICE classes (visual only) and the 15-ICE mapping, Q2 colour key, Q3 one tintable card frame, Q4 foreground figure, Q5 Rustler pips, Q6 corporate marks | Designer | **DONE**: all six approved 2026-12-09, and the §5 animation approach (Master Design ART-DECISIONS-001) |
| MOCKUP-002 | A corrected gameplay mockup to the brief in MOCKUP-ASSETS-001 §2a: kit v2's words only — LOCK, MEANER, intents, SUB chips, COVER, the forecast, choices; the Rustler from behind; Ghostware slots (VISUAL-TARGET-001a) | Designer / art | **DONE**: the screen reference is `docs/art-production/reference/2026-12-09_encounter_mockup_redo_fixed.webp` (MOCKUP-002d, approved 2026-12-09) |
| MOCKUP-002d | The approved mockup redone with the five MOCKUP-002c corrections applied (hood up, frame tints by family, no trash-can discard, POP-UP's pip lit, tracks to scale), using the fix-up prompt in `p-o-image`. Claude Code reviews the result; once the designer accepts it, it replaces the current file as the screen reference | Designer (ChatGPT), then Claude Code | **DONE**: approved 2026-12-09; `docs/art-production/reference/2026-12-09_encounter_mockup_redo_fixed.webp` (the ChatGPT redo with three parts redrawn by Claude Code) is the screen reference |
| MOCKUP-002a | Save the Mockup A prompt (Row 4, PAYWALL + POP-UP, kit v2.1 wording) as the project skill `p-o-image` | Claude Code (designer, 2026-12-09) | **DONE**: `.claude/skills/p-o-image/SKILL.md`; update it if kit wording or numbers change |
| MOCKUP-002b | Save the Mockup B prompt (Row 3, PRIVACY POLICY VOID, CONCEALED chip, PRY BAR CUT choice) as the project skill `p-o-image-b` | Claude Code (designer, 2026-12-09) | **DONE**: `.claude/skills/p-o-image-b/SKILL.md`; update it if kit wording or numbers change |
| MOCKUP-002c | Correct the mockup prompts after the first results: hood up in both views, card frames by kit family and never in a number colour, no trash-can discard, POP-UP's pip, tracks to scale; a fix-up prompt | Claude Code (designer, 2026-12-09) | **DONE**: both skills updated |
| ART-ASSET-001-UPD | Bring ART-ASSET-001 in line with VISUAL-TARGET-001a and ART-DECISIONS-001 | Claude Code (designer, 2026-12-09) | **DONE** (ART-ASSET-001a): the bible is the one production list; MOCKUP-ASSETS-001 keeps the analysis |
| FONT-RESET-001 | Choose the new build's typeface | Claude Code (designer, 2026-12-09) | **DONE**: Saira (`assets/fonts/`, manifest FONT-001); specimen in `docs/art-production/typeface/` |
| ART-PROMPTS-001 | Wave 1 prompt pack for ChatGPT / Nano Banana (Ludo not used): `docs/art-production/WAVE1_PROMPT_PACK.md`. Order: style sheets, characters, ENV-001, fallback art, icons, effects | Claude Code | BUILT; PROPOSED, awaiting designer review |
| ART-WAVE-1 | Produce wave 1 (ART-ASSET-001 §15): model, palette and UI style sheets; Rustler; three layered class masters with emissive layers; ENV-001; card frame set, type icons, family glyphs and fallback art; Ghostware slots; encounter panels; interface frames; 23 icons; 9 effect textures. Each asset gets a manifest entry with provenance and licence | Designer / art | TO DO; unblocked: MOCKUP-002 approved 2026-12-09 (the screen to draw for: `reference/2026-12-09_encounter_mockup_redo_fixed.webp`, MOCKUP-002d) |
| ART-WAVE-2 | Produce wave 2 (ART-ASSET-001 §15): kit v2.1's ICE variants and elites, starter / junk card art, Ghostware icons, run track and between-fight screens | Designer / art | TO DO; unblocked (kit v2.1 changed numbers only) |
| FREEZE-001 | Freeze gate: one kit version survives ~8 designer runs and a bot pass with no rule change. Deliverable: a short core rules doc replacing the patched one. **Candidate: kit v2.1** (2026-12-09) | Designer approves | WAITING on KIT-V21-PT and BOT-001 |
| GODOT-D2-001 | The encounter core in Godot, built to the frozen rules doc, with a parity test against the rules module | Claude Code | BLOCKED by FREEZE-001 |
| GODOT-D3-001 | Port the map (MAP-003f V5 generator and its 20 maps), the Uplink room, the three Node rooms and the reward screen | Claude Code | TO DO, after GODOT-D2-001 |
| OLD-CORE-DELETE-001 | Delete the paused encounter engine and its retired-rule tests from this branch, as one reviewable commit with the file list named in advance. Git history and `architecture-v2` keep them | Claude Code | **WAITING** on the designer |

## CORE-RESET-003 — clean rebuild boundary (designer-directed 2026-12-07)

The old architecture is a source of approved binary/visual/audio assets only. All game systems, mechanics, data, attributes, world/lore, map logic, tests and Godot implementation are new. See docs/rules/SOURCE_OF_TRUTH.md. The existing godot/ project is legacy reference, not the new V2 implementation.

**ASSET-RESET-001 (designer, 2026-12-09):** "i have decided not to use previous assets or builds for this iteration." The asset carryover above no longer applies to this iteration; new art comes from the designer's new mockups (MOCKUP-ASSETS-001) and ART-ASSET-001. **ASSET-RESET-001a (designer, 2026-12-09):** "for now only images. However, the fonts do not work with this new artistic direction." The audio stays usable; new typefaces are FONT-RESET-001.

| ID | What | Owner | Status |
|---|---|---|---|
| CORE-RESET-003 | Establish asset-only legacy carryover and clean V2 rebuild boundary; create canonical rule/data/asset authority structure | ChatGPT (structure), designer (decisions) | RECORDED |
| KIT-SOURCE-001 | Locate and place the exact Claude V2 browser-kit source (HTML/JS/module) and representative run JSON exports in the repository or provide them for review | Claude Code | **DONE** (this commit): `docs/playtests/kit-v2/` holds the source (sha256 matches the artifact) and the 33 runs |
| RULEBOOK-001 | Review KIT-V2-001 and playtest-2 rulings; populate the new rulebook from verified kit behaviour, marking unresolved rulings | Claude + designer | TO DO; after FREEZE-001 for the rules text |
| CANONICAL-DATA-001 | Finalize schemas and populate stable-ID registries from reviewed kit source; no speculative values | Claude (rules/content), Claude Code (validation) | TO DO with RULES-MODULE-001 (the kit's `DEF` object is the source) |
| GODOT-REBUILD-001 | Build new Godot implementation against canonical registries and executable rules module | Claude Code | WAITING on rules freeze and GODOT-D1-001 |

## Open questions for the designer

| # | Question | Raised |
|---|---|---|
| 1 | Which Rustler returns first: ECHO, RIOT or VECTOR? (RUSTLER-002) | 2026-12-05 |
| 2 | Go ahead with OLD-CORE-DELETE-001, and should the file list come for review first? | 2026-12-05 |
| 5 | Should `architecture-v2` stop being the repository default branch, and `core-v2` take its place? Left alone for now | 2026-12-05 |

## Paused with the old core

The encounter engine (`game.gd`, `cards.gd`, `ice.gd`), the mechanical half of the 127 card records, the spec tests for retired rules, and every open item that depends on them: TENSION-001, DEADLOCK-PAIN-001, PULP-STR-002, the CSA sequence, PROBE/CORTEX/CHAIN reconciliation, MAP-TIER-001 and ESCAPE-ICE-001's ICE rosters, SIGNAL-002's build. Paused, not cancelled; they live on `architecture-v2`. Several will come back in a different shape once the new core freezes — the map, Nodes, Signal barcodes and the world are unaffected by the reset.
