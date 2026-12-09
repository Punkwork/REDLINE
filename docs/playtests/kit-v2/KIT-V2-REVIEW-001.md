# KIT-V2-REVIEW-001 — Kit v2: 33 designer runs reviewed

**Status:** analysis (Claude Code, 2026-12-09). Every change below is **PROPOSED**; only the designer approves.
**Inputs, in this folder:**
- `kit-v2-source.html` — the kit the runs were played on: the designer's artifact "Panopticon Paper Kit", version `1796529846-9ca8`, copied byte for byte (sha256 `0a280a76…2a0d`). All 33 runs report `numbers: "kit v2"` (no pen edits), and every card and ICE name in them exists in this source.
- `runs-33.json` — the kit's "download all saved runs" export: 33 runs, 2026-12-06 04:04 UTC to 2026-12-08 02:46 UTC, 7.1 hours of play (12.9 minutes a run).
- The numbers below come from `python3 tools/v2/kit_runs_report.py docs/playtests/kit-v2/runs-33.json` (output in the appendix) plus a few one-off counts named where they are used.

---

## 1. Headline

**3 wins in 33 (9%).** 18 runs were caught at TRACE 30, 12 ran out of VITAE. Nobody died in Row 1 or Row 2 (66 fights).

**The three verbs are working.** The problem the old core had — damage falling as you close in (TENSION-001: last response the biggest in 11–26% of fights) — is gone. In single-ICE fights the ICE's intent before COVER climbs from 5.7 in the first third of the fight to 8.3 in the last third, and the last response is the biggest in **69%** of fights. Fights last 5.5 turns on average (the old core managed about two responses), so there is room for an arc. MEANER is doing its job.

**What kills runs is numbers and content, not the verbs:** a TRACE clock that a full run cannot outlast, one elite that ends runs, one Row 4 pair that is a wall, and a boss nobody arrives healthy enough for. All of it can be tuned without touching CRACK, COVER or CUT.

## 2. Where runs end

| Stage | Won | Out of VITAE | Caught at TRACE |
|---|---|---|---|
| Fork (elite) | – | 0 | 5 |
| Row 3 | – | 2 | 5 |
| Row 4 | – | 3 | 5 |
| Boss | 3 | 7 | 3 |

TRACE kills early and in the middle; VITAE kills at the boss.

## 3. Findings

### 3.1 TRACE is a turn clock, and a full run is longer than the clock

- **59% of all TRACE came from HEAT** (+1 every response): 741 of 1,254. ICE TRACE that got past COVER was 39%; cards and subroutines 2%.
- **The three winning runs took 37, 41 and 43 turns.** HEAT alone is 37–43 TRACE against a cap of 30. Every win had to scrub TRACE: the winners removed about 33 TRACE each with LAUNDER.
- **LAUNDER decides runs.** Runs holding it: 16, won 3. Runs without it: 17, won 0. It is the only card that removes TRACE, so a single card is mandatory — the opposite of a build choice.
- **It shuts whole families out.** Cards that add TRACE or need you to carry it were never taken: SKIM, MARKUP, JACK IN, HOT HANDS (0 each); NO TURNING BACK 1. The RECKLESS and GREED families only get picked for their safe members (PANIC, BLOOD PRICE, BRIBE, CASH OUT, LAUNDER). Also never taken: TROPHY, ADRENALINE, SCORCH, COLD BOOT — 8 of the 36 reward cards in all. (The kit doesn't log offers, so "never taken" can't be told apart from "rarely offered"; with ~500 offers over 36 cards each was offered about a dozen times on average.)
- **It works against COVER.** GHOST is the most played card (624 plays; COVER made 3,937 vs CRACK 3,845). Covering well makes fights longer, and longer fights feed HEAT. The game asks you to survive the response and then taxes you for having done it.
- The one Uplink removal went to a TRACER 17 times out of 20: TRACE's junk is eating the deck-thinning budget too.

### 3.2 THE AUDITOR ends runs

| Fork choice | Runs | Died in the fight | Reached the boss | Won |
|---|---|---|---|---|
| HOUSE CALL | 15 | 1 | 7 | 3 |
| THE AUDITOR | 14 | 4 | 2 | **0** |
| Rested (SAFEHOUSE) | 4 | 0 | 4 | 0 |

The Auditor pushes 15.2 TRACE past COVER per fight (HOUSE CALL: 1.6), plus 6.2 HEAT. Ten of the 18 TRACE deaths had fought it: four in the fight, six more within the next two stops. The sources: FOOTNOTE (CONCEALED, +2 TRACE on every intent), the TRACE 6 intent, MEANER +4 TRACE, and PAPER TRAIL's +3 TRACE for each CUT — which punishes the very verb you need to strip FOOTNOTE.

**Open question 4 (HANDOFF) answered:** yes, Ghostware pulls you past the SAFEHOUSE — 29 of 33 runs took the elite. But the outcome depends on which elite the d6 shows: the elite choice is currently a coin flip between a fair fight and a run-ender.

### 3.3 Row 4: PAYWALL + POP-UP is a wall

PAYWALL + POP-UP killed 6 of 13 runs that drew it (46%), with 17.5 PULP through per fight; FREE TRIAL + CAPTCHA killed 2 of 8 (25%) with 11.8. The bot's estimate was 11% harsher; the designer's runs say about twice as deadly. POP-UP's CLOSE BUTTON caps COVER at 3 while PAYWALL hits for 6 (and 10 at MEANER), so each PAYWALL hit leaks at least 3 while POP-UP stands, and PANIC's COVER 6 counts for 3 at most. **Open question 3 (HANDOFF) answered: a wall.**

### 3.4 The boss is a VITAE wall

10 of 13 runs that reached the boss died there (THE CONCIERGE 8 of 9, THE CURATOR 2 of 4). Runs arrive with 21.7 VITAE of 40 on average and the boss pushes 17.5 PULP through in about 7 turns. Seven of the ten boss deaths were VITAE. VITAE recovery between stops is small (SAFEHOUSE 10 or Uplink 5, once each).

### 3.5 CUT runs out of things to cut

118 CUT plays found nothing to cut: SCALPEL 62 (fine — it still draws), **SNIP 37** and SURGICAL STRIKE 14 (a BW for nothing). Once an ICE's subroutines are gone, a starter SNIP is a dead card for the rest of the fight. The Godot build should show "no legal CUT target" on the card either way; whether CUT gets a fallback is a design call (3.7, KIT-V21-005).

### 3.6 Smaller things

- **Rows 1–2 are warm-ups:** 0 deaths in 66 fights, at most 3.1 PULP through per fight on average. Fine for onboarding; the designer may want Row 2 to bite.
- **No card reward was ever skipped** (0 of 124). Deck size grows to 16–21 with no reason to stay lean.
- **Ghostware installed:** PROXY CHAIN 7, SCRAMBLED ID 5, MINIMAL INSTALL 5, HEARTBEAT 4, GARBAGE COLLECT 2, DEAD RECKONING 1, INSIDE LINE 0. Two of three wins had PROXY CHAIN. Too few runs to rank them.
- **Player learning:** wins came at runs 12, 13 and 33; the 4–6 minute runs (4, 15, 18, 20, 23, 28–31) mostly ended early at the Fork or Row 3.
- **Kit behaviour spot-checked against its rules text:** HOUSE RULES zeroing PATIENCE, the COVER cap trimming GHOST and PANIC, BACK DOOR dropping THE CONCIERGE to its MEANER line, and CONCEALED reveals after the first response all behave as the kit's "Rules in short" says. No kit bug found in the logs.

### 3.7 Proposals for kit v2.1 (PROPOSED)

| ID | Change | Why | Rule or content |
|---|---|---|---|
| KIT-V21-001 | **HEAT becomes an anti-stall clock, not a run clock.** Recommended: HEAT +1 per response **from the 4th response of a fight**. Alternatives: from the 3rd; +2 per fight; +1 every second response. | 3.1. First-order, on these runs, HEAT for a run that reaches the boss would fall from 29.6 (max 46) to 13.3 (max 29) under the recommendation; 18.2 from the 3rd response; 11.4 at +2 per fight; 13.4 every second response. Players would play differently, so the bot (BOT-001) should confirm before a designer run. | **Rule** (resets the freeze count) |
| KIT-V21-002 | THE AUDITOR's TRACE toward HOUSE CALL's level: e.g. FOOTNOTE +2 → +1, TRACE 6 intent → 4, PAPER TRAIL 3 → 2. Target about 10 TRACE per fight including HEAT. | 3.2 | Content |
| KIT-V21-003 | PAYWALL + POP-UP: PAYWALL intents PULP 6/6 → 5/5, or POP-UP's cap 3 → 4. One, not both, then re-measure. | 3.3 | Content |
| KIT-V21-004 | Boss: hold until KIT-V21-001 is measured (more TRACE room changes how much VITAE you spend covering). If still a wall: VALET +2 → +1 PULP, or a SAFEHOUSE heal of 15. | 3.4 | Content |
| KIT-V21-005 | A CUT with nothing visible to cut does something small, e.g. SNIP "If there is nothing to CUT, CRACK 2." | 3.5 | Content (card text) |
| KIT-V21-006 | A second way to shed TRACE that isn't LAUNDER (e.g. a COVER card that can absorb TRACE you already have, or an Uplink "scrub 5 TRACE for 6 CRED" service). | 3.1 | Content |
| KIT-EXPORT-002 | The kit records, per run: the **RNG seed and every player action** (cards played, targets, CUT choices, CASH OUT amounts, COVER priority, rewards and Uplink choices), every **offer** shown, and VITAE/TRACE at each stop. Use a seeded PRNG in place of `Math.random`. | Pick rates can't be computed today, and the runs can't be replayed. With seed + actions, every designer run becomes a parity test case for Godot (§4). | Tooling, no rule change |

The **freeze gate** (AGENTS.md §1a) wants one kit version to survive about eight designer runs and a bot pass with no rule change. Kit v2 has had 33 runs with no change at all, so the run half is met — but the data says the HEAT rule should change. KIT-V21-001 is the only proposed rule change; the rest is content, which the gate allows. Recommended: make v2.1 the freeze candidate, bot-test it, then about eight designer runs.

---

## 4. Next steps for development

The rules-side work and the Godot-side work can run in parallel. Nothing in the Godot list below needs the freeze, and none of it puts a rule into GDScript.

### Rules side (blocks the Godot encounter core)

1. **Designer: pick the v2.1 changes** from 3.7 (or reject them).
2. **RULES-MODULE-001 — extract the rules module** from `kit-v2-source.html` into `rules/v2/`: the engine functions (`newRun` … `endTurn`, `crack`, `cover`, `cutChoice`, `resolve`, `intent`) with no DOM, a seeded RNG passed in, and player choices (CUT target, CASH OUT amount, COVER priority) passed in as callbacks so a bot and a replayer can drive it. The kit's `DEF` object becomes the `data/v2/*.json` registries with stable IDs. The card behaviours that are bespoke code today (SURGICAL STRIKE, DISSECT, BIDE, GRIND, CASH OUT, PANIC, COLD BOOT, BACK DOOR, …) become named effects; the subroutine `kind`s already are. The kit then becomes a page over the module.
3. **BOT-001** on the module: first calibrate it against these 33 runs (it should die in roughly the same places, by roughly the same cause), then test the v2.1 proposals before the designer plays them.
4. **Kit v2.1 playtest → FREEZE-001 → a short rules document** generated from or checked against the module (RULEBOOK-001).

### Godot side (can start now)

5. **GODOT-D1-001 — a clean `godot_v2/` project**: Godot 4.3, GL Compatibility, typed GDScript, no legacy scripts, scenes, data or assets (ASSET-RESET-001). CI: headless import, a test runner, and the data checks below.
6. **Data loader + validation**: read the `data/v2` registries into typed objects; schemas in `schemas/v2/`; ID, reference and range checks in CI (Python, like the existing tooling). Godot never holds a copy of a number.
7. **Shared deterministic RNG**: one small integer PRNG (e.g. mulberry32 or xorshift32) and one Fisher–Yates shuffle, specified once and implemented in JS and GDScript, each tested against the same fixed vectors. This is what makes parity possible.
8. **Parity harness scaffold**: replay a run's seed + action list through the Godot rules and compare a state snapshot after every action (VITAE, TRACE, CRED, BW, COVER, each ICE's LOCK, step, cuts and tokens, pile order). The 33 runs here can't be replayed (no seed); v2.1 runs exported per KIT-EXPORT-002 can, and each designer run then becomes a regression test for free.
9. **Greybox app flow**, driven by the run definition in data: run track → encounter shell → card reward → Fork / elite / Ghostware reward → Uplink → SAFEHOUSE → run over. Placeholder art only, resolved through one asset registry keyed by stable asset ID, so the art from the mockup review drops in without code changes. No encounter rules until the freeze (GODOT-D2-001 stays blocked).
10. **Asset pipeline** (ASSET-RESET-001): the `assets/asset_manifest.json` schema, naming per ART-ASSET-001 §2.1, Godot import presets (UI textures uncompressed, no mipmaps; large backgrounds VRAM-compressed), and a placeholder generator. The asset list itself comes from the mockup review.

### Why the rules stay in JS and get ported, not embedded

Godot 4.3 has no JavaScript runtime; embedding one means a GDExtension (e.g. QuickJS) and a native library in every export. The working agreement's model is the better one: the JS module is the executable spec the kit and bot use; after the freeze the GDScript encounter core is written against it and has to pass the replay parity test on every commit. Data is shared, never copied.

### On expansion

Hold new content (more ICE, cards, Rustlers, corporations) until v2.1 has been bot-tested. Eight of 36 reward cards were never taken, and the cause is the TRACE economy, not the cards; adding content now multiplies what has to be re-tuned. Because the Godot build reads data, expansion later costs data entries, not Godot work.

---

## 5. What the Godot build and the art have to cover (kit v2 content)

For the mockup review that comes next; counts are from `kit-v2-source.html`.

- **ICE: 15.** Row 1: COOKIE BANNER, CAPTCHA, POP-UP. Row 2: CONSENT WALL, DOORBELL CAM, LOYALTY CARD. Row 3: TERMS & CONDITIONS, SMART HUB, PRIVACY POLICY. Row 4: FREE TRIAL, PAYWALL. Elites: HOUSE CALL, THE AUDITOR. Bosses: THE CONCIERGE, THE CURATOR. Fights can show 1 or 2 ICE at once. **Note for the art plan:** ART-ASSET-001 builds ICE art on FORTRESS / TUMBLER / VOID classes, which come from the old core; kit v2's ICE have no classes. How the 15 map onto character art is a designer decision for the mockup review.
- **Subroutines: 29** across the 15 ICE, each with a HARD value; 3 are CONCEALED and need a hidden state until revealed.
- **Cards: 45** — 7 starter (PROBE, GHOST, SNIP, DEEP PROBE, QUICK FINGERS, STEADY HAND, PATIENCE), 36 reward, 2 junk (SPAM, TRACER). 7 families plus JUNK (CORE, GEN, CUT, LONG, GREED, RECKLESS, RARE); types SCRIPT, PROTOCOL, JUNK.
- **Ghostware: 7.**
- **Terms that need an icon or a consistent look:** VITAE, TRACE, CRED, BW, COVER, LOCK, PULP, HEAT, DRIP, MEANER, HARD, CONCEALED, BURN, RETAIN, CUT, CRACK.
- **Screens:** run track, encounter, card reward, elite reward (Ghostware + 5 cards), Fork, Uplink, SAFEHOUSE, run won / run over.
- **Encounter elements the kit shows are needed:** per ICE — LOCK number and track with the MEANER line, this turn's intent and the step track (or a roll table for SMART HUB), MEANER state, subroutines with HARD and their CUT / CONCEALED states, DRIP, a TARGET marker, BREACHED state; for the Rustler — BW pips, COVER (with its cap when one applies), draw and discard counts, the COVER-blocks-first toggle, the end-of-turn forecast ("X PULP and Y TRACE get through, +1 HEAT, DRIP +n"), Protocols in play, a choice bar (CUT target, CASH OUT amount), the hand, the log, End turn.

---

## Appendix — report tool output

Generated by `python3 tools/v2/kit_runs_report.py docs/playtests/kit-v2/runs-33.json`. Re-run it rather than edit these tables.

### Kit run report — 33 runs, 3 won (9%); runs on edited numbers: 0

#### Where runs end

| Stage | Won | Out of VITAE | Caught at TRACE |
|---|---|---|---|
| Row 1 | 0 | 0 | 0 |
| Row 2 | 0 | 0 | 0 |
| Fork | 0 | 0 | 5 |
| Row 3 | 0 | 2 | 5 |
| Row 4 | 0 | 3 | 5 |
| Boss | 3 | 7 | 3 |

#### Encounters (means per fight)

| Stage | ICE | Fights | Deaths | Turns | PULP through | TRACE through | HEAT | Dead CUTs |
|---|---|---|---|---|---|---|---|---|
| Row 1 | CAPTCHA | 10 | 0 | 3.4 | 0.9 | 0.1 | 2.4 | 0.0 |
| Row 1 | COOKIE BANNER | 11 | 0 | 3.3 | 0.4 | 0.2 | 2.3 | 0.1 |
| Row 1 | POP-UP | 12 | 0 | 3.2 | 0.5 | 0.0 | 2.2 | 0.0 |
| Row 2 | CONSENT WALL | 12 | 0 | 5.3 | 3.1 | 0.8 | 4.4 | 0.9 |
| Row 2 | DOORBELL CAM | 9 | 0 | 4.2 | 1.4 | 2.0 | 3.2 | 0.0 |
| Row 2 | LOYALTY CARD | 12 | 0 | 4.0 | 0.3 | 1.0 | 3.0 | 0.0 |
| Fork | HOUSE CALL | 15 | 1 | 9.2 | 10.3 | 1.6 | 8.2 | 0.9 |
| Fork | THE AUDITOR | 14 | 4 | 6.9 | 15.6 | 15.2 | 6.2 | 0.2 |
| Row 3 | PRIVACY POLICY | 6 | 1 | 6.0 | 2.2 | 1.0 | 5.2 | 1.5 |
| Row 3 | SMART HUB + COOKIE BANNER | 16 | 4 | 5.8 | 9.5 | 4.1 | 5.1 | 0.9 |
| Row 3 | TERMS & CONDITIONS | 6 | 2 | 4.3 | 4.2 | 0.2 | 3.7 | 0.8 |
| Row 4 | FREE TRIAL + CAPTCHA | 8 | 2 | 5.2 | 11.8 | 1.4 | 4.5 | 1.8 |
| Row 4 | PAYWALL + POP-UP | 13 | 6 | 6.2 | 17.5 | 4.9 | 5.7 | 1.1 |
| Boss | THE CONCIERGE | 9 | 8 | 7.3 | 16.8 | 4.0 | 7.2 | 2.4 |
| Boss | THE CURATOR | 4 | 2 | 7.5 | 19.2 | 5.2 | 7.0 | 2.5 |

#### Fork

| Choice | Runs | Died in the fight | Reached the boss | Won |
|---|---|---|---|---|
| HOUSE CALL | 15 | 1 | 7 | 3 |
| Rested (SAFEHOUSE) | 4 | 0 | 4 | 0 |
| THE AUDITOR | 14 | 4 | 2 | 0 |

#### TRACE

- Gained: HEAT 741 (59%), ICE TRACE through COVER 484 (39%), from cards and subroutines 29.
- Removed: LAUNDER 296; SAFEHOUSE TRACE chosen 7 times (VITAE 10).
- Turns in a winning run: 41, 37, 43 (HEAT is +1 TRACE per response).
- Runs holding LAUNDER: 16, won 3; without: 17, won 0.

#### Cards

- Taken (reward or Uplink): PRY BAR 17, LAUNDER 16, SCALPEL 12, DROP BOX 10, BIDE 9, PANIC 8, DISSECT 8, LONG GAME 8, BRIBE 8, CASH OUT 7, OVERCLOCK 7, DEEP COVER 6, BLOOD PRICE 6, SIEGE ENGINE 5, SALVAGE ROUTINE 5, SURGICAL STRIKE 5, GRIND 4, TOURNIQUET 3, OPEN WOUND 2, BACK DOOR 2, INSIDE JOB 2, PRESSURE 2, FENCE 1, LAST STAND 1, ZERO DAY 1, NO TURNING BACK 1, SLOW BURN 1, EXPOSED NERVE 1
- Card rewards skipped: 0
- Most played: ghost 624, probe 481, quick 301, steady 283, snip 249, deep 140, patience 135, scalpel 75, launder 70, dropbox 40
- CUTs that found nothing to cut: SCALPEL 62, SNIP 37, SURGICAL STRIKE 14, BRIBE 3, PRY BAR 1, DISSECT 1
- Uplink removals: TRACER 17, SNIP 3
- Ghostware installed: PROXY CHAIN 7, SCRAMBLED ID 5, MINIMAL INSTALL 5, HEARTBEAT 4, GARBAGE COLLECT 2, DEAD RECKONING 1

#### In-fight damage curve (single-ICE fights, PULP + TRACE before COVER)

- 118 fights; first third 5.7, middle 5.8, last 8.3; the last response is the biggest in 82 (69%).
