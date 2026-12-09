# MOCKUP-ASSETS-001 — Image assets for the new build, from the designer's mockups

**Status:** analysis (Claude Code, 2026-12-09): the mockup against the game, the brief for the corrected mockup, the six art decisions and the typeface. The asset list itself is now ART-ASSET-001. The visual direction is the designer's (VISUAL-TARGET-001). The six decisions in §3 were **approved by the designer on 2026-12-09** (ART-DECISIONS-001), and so was the animation approach (now ART-ASSET-001 §2.2). The old core's terms are not used at all (VISUAL-TARGET-001a, §2a). The typeface (§4.7) was chosen at the designer's direction (FONT-RESET-001).
**Inputs:**
- `reference/2026-12-09_character_sheet.webp` (1536 × 1024): four 768 × 512 panels — the Rustler; FORTRESS, TUMBLER and VOID ICE.
- `reference/2026-12-09_gameplay_mockup.webp` (1672 × 941): the target encounter screen.
- Result: `reference/2026-12-09_encounter_mockup_redo_fixed.webp` (1672 × 941), the corrected mockup to the §2a brief with the MOCKUP-002c corrections in, **approved by the designer on 2026-12-09** (MOCKUP-002d). The first approved version, `reference/2026-12-09_encounter_mockup_approved.webp`, is kept as history.
- The kit v2 content list (`docs/playtests/kit-v2/KIT-V2-REVIEW-001.md` §5) — what the game actually has to show.
- ART-ASSET-001 (`PANOPTICON_IMAGE_ASSET_BIBLE.md`) — the production spec. This list keeps its ID families and naming, and supplies the counts it leaves to the design data (its §17.2). It does not change ART-ASSET-001.
- ASSET-RESET-001: no images are reused from earlier builds; for now the audio is kept, and the old fonts don't fit this direction (ASSET-RESET-001a, §4.7).

Sizes "at 1080p" are measured on the mockup and scaled by 1920 / 1672 = 1.15.

---

## 1. What the mockups set

**Direction (designer, 2026-12-09):** "Dystopian, futuristic and gothic … this is the desired direction and end result. A game that looks like this and plays like an animated cyberpunk thriller."

- **World:** a gothic megacity at night: black cathedral spires lit from inside in red, a red corporate sigil on banners and towers, bridges and walkways, flying craft, rain, wet reflective ground, fog.
- **Rustler:** hooded woman in a long black technical coat with red lining, red-lit cybernetic forearm, belts and straps, a silver circuit trace on the cheek. Grounded and human.
- **FORTRESS:** a massive, blocky, armoured walker; slab plating; a red visor slit; heavy fists.
- **TUMBLER:** a many-legged machine around a sphere with one cyan optic, wrapped in two or three gyroscope rings.
- **VOID:** a slender pale synthetic human, coming apart into pixel fragments, purple energy veins, a broken halo of circuitry behind it.
- **Screen composition:** the ICE stand in the scene at full height, not in boxes; the UI is thin dark glass panels with chamfered corners and a coloured edge glow; the hand is a row of framed cards across the bottom; the Rustler is a framed portrait on the left with an over-the-shoulder figure in the foreground.
- **UI language:** condensed technical capitals, light grey text on near-black, cyan and red edge lighting, chamfered corners (one cut corner per panel), a thin ornamental divider.

**The mockups are direction, not production art.** The character panels are 768 × 512 with backgrounds baked in; the gameplay screen composites everything into one image. Every asset below has to be made fresh, at master resolution, isolated on transparency, and consistent across poses (ART-ASSET-001 §2.3).

## 2. The mockup against the game it has to show

**Designer, 2026-12-09:** "the terms come from the old game, and are not to be used at all … the mockups should show LOCK, MEANER, ICE intents, SUB chips, COVER, choices" (VISUAL-TARGET-001a). The mockup's labels and card text come from the **old core**: STR and diamond pips, ACTIONS, RAM, "Suspend a subroutine", "Reveal 1 subroutine", "−2 STR", "Negate 1 hit". BACKCHANNEL, GHOST NEEDLE, PULP SHIELD and TRACE SPOOF are not kit v2 cards, and kit v2's PROBE is "CRACK 3". The look stays; the content is replaced by kit v2's.

| Mockup element | Kit v2 needs instead | Asset consequence |
|---|---|---|
| ICE plate "STR 4 ♦♦♦♦" | LOCK of 13–40 with a MEANER line; pips can't count that high | LOCK track: frame, fill, MEANER notch, crack overlay |
| (nothing) | Each ICE's intent this turn (PULP / TRACE numbers), its step track or roll table, MEANER on/off | Intent badge; step pips; MEANER state treatment |
| (nothing) | 1–3 subroutines per ICE, each with HARD n, states live / CUT / CONCEALED / choosable | Subroutine chip, 4 states |
| (nothing) | TARGET marker when two ICE stand; BREACHED state | Target reticle; breach stamp frame |
| Top bar TRACE, VITAE, BW, RAM | VITAE, TRACE (cap 30, TRACER marks at 10 and 20), CRED, BW; no RAM | Resource chips and icons; a TRACE meter with marks |
| ACTIONS 1 ▸ | COVER (the number that decides the response), its cap when POP-UP stands | COVER readout panel (the ACTIONS slot fits it) |
| CORPORATION RESPONSE panel | The forecast: "X PULP and Y TRACE get through, +1 HEAT, DRIP +n", and the COVER-blocks-first toggle | Forecast panel; two-state toggle |
| (nothing) | Draw and discard counts, deck view, Protocols in play, the CUT / CASH OUT choice bar, the log, the run track | Pile icons, protocol chips, choice bar, log panel, run-track nodes |
| Rustler pips ●●○ | Nothing in kit v2 uses three charges | Three Ghostware slots (§3, Q5, approved) |

**Readability (AGENTS.md §4: contrast 4.5:1, nothing over rule text, numbers, names, costs or buttons):** the card and panel text in the mockup passes. Two things don't carry over: the Rustler's name plate is drawn over the portrait art (and is garbled), and the art bleeds into the plate. Name plates sit on their own panel.

**Two inconsistencies in the mockup:**
- The over-the-shoulder figure is a short-haired man without a hood; the portrait is the hooded woman. They have to be the same Rustler: the designer keeps the figure, as the hooded woman from behind (§3, Q4).
- **Colour meaning.** The mockup makes TRACE red and VITAE cyan; kit v2 makes PULP red, TRACE magenta, COVER teal, CRED gold. The ICE classes are also lit red, cyan and purple — the same hues. If class lighting and damage numbers share colours, a red FORTRESS and red PULP numbers blur together. Proposal in §3.

## 2a. Brief for the corrected mockup (VISUAL-TARGET-001a)

Same look and composition as the mockup; kit v2's content and words. Labels below are kit v2's own, as it prints them (`docs/playtests/kit-v2/kit-v2-source.html`). Values are examples from kit v2 and may move with v2.1; the art carries no numbers anyway (ART-ASSET-001 §2).

| Where | Show |
|---|---|
| Top bar | **VITAE** 34 / 40 (heartbeat icon) · **TRACE** 12 / 30 with marks at 10 and 20 · **CRED** 14 · **BW** 3 (three pips: 3 BW a turn) |
| The ICE (one, or a pair as in Row 4) | Each stands in the scene at full height with a name plate, e.g. PAYWALL (FORTRESS) and POP-UP (TUMBLER). Under or beside each: **LOCK** as a track (PAYWALL 20, POP-UP 13) with the **MEANER** line marked on it (PAYWALL 10, POP-UP 6); this turn's **intent** as a badge ("6 PULP", "2 PULP", "4 TRACE"); its **SUB chips**, each with its name and **HARD n** (SUBSCRIPTION · HARD 2; CLOSE BUTTON · HARD 1). A **TARGET** marker on the targeted ICE |
| SUB chip states | Somewhere on the screen, all four: live; **CUT** (severed); **CONCEALED** (scrambled, no name — from Row 3, e.g. PRIVACY POLICY's hidden subroutine); choosable (lit, during a CUT choice) |
| Bottom left | The hooded Rustler **from behind** (the same woman as the portrait); the portrait panel with her name on its own plate and **three Ghostware slots** (one filled) |
| Where ACTIONS was | **COVER** n |
| Where CORPORATION RESPONSE was | The forecast, as the kit words it: "**4 PULP** and **2 TRACE** get through, +1 HEAT", with the **PULP / TRACE** toggle for which COVER absorbs first |
| The hand | Five kit v2 cards, e.g. **PROBE** (SCRIPT · 1 BW · CRACK 3), **GHOST** (SCRIPT · 1 BW · COVER 4), **SNIP** (SCRIPT · 1 BW · CUT 2), **DEEP PROBE** (SCRIPT · 2 BW · CRACK 7), **QUICK FINGERS** (SCRIPT · 0 BW · Draw 2 cards). One frame, tinted by family, with the family glyph bottom left (§3, Q3) |
| Also on screen | Draw and discard piles with counts; Protocols in play as small chips; **End turn**; a short log; and the **choice bar** for a choice in progress — CUT a subroutine (with **Don't cut**), or CASH OUT (**Spend** / **Skip**) |

**Not kit v2 vocabulary — do not use anywhere** (mockups, prompts, art, UI): STR, strength as a stat, ACTIONS, RAM, CORPORATION RESPONSE, DEADLOCK, Icepick, BOOST, PARTING SHOT, Suspend, Negate, AMPLIFY, Cortex, Breaker, Program, CAPS, Bypass, Guard, Fortify; old card names (BACKCHANNEL, GHOST NEEDLE, PULP SHIELD, TRACE SPOOF). When unsure, the word has to appear in kit v2.

**Ready-made prompt (MOCKUP-002a):** the project skill `p-o-image` (`.claude/skills/p-o-image/SKILL.md`) holds a full image-generator prompt for this brief — Row 4, PAYWALL and POP-UP on turn 4, with kit v2.1's words and numbers. In Claude Code, `/p-o-image` prints it. **Mockup B (MOCKUP-002b):** the skill `p-o-image-b` (`/p-o-image-b`) covers what Row 4 can't show: PRIVACY POLICY (VOID) on turn 1, a CONCEALED chip, and OPT-OUT lit as choosable during a PRY BAR CUT choice.

## 3. Decisions (designer, 2026-12-09: ART-DECISIONS-001)

**Q1 — ICE classes.** Kit v2's 15 ICE have no classes; the art has three. Proposed: class is **visual only** (rules never read it), chosen so the silhouette hints at the kind of trouble:

| Class | Reads as | Proposed kit v2 ICE |
|---|---|---|
| FORTRESS | walls, tolls and armour: high LOCK, regrowth, taxes | CAPTCHA, CONSENT WALL, TERMS & CONDITIONS, PAYWALL; elite HOUSE CALL |
| TUMBLER | watchers that move and change: rolls, sensors, escalating steps | POP-UP, DOORBELL CAM, SMART HUB, FREE TRIAL |
| VOID | harvesters that hide: CONCEALED subroutines, TRACE | COOKIE BANNER, LOYALTY CARD, PRIVACY POLICY; elite THE AUDITOR |
| Unique | bosses | THE CONCIERGE, THE CURATOR |

**Designer: "100% agreed, only in visual state."** Approved, with the mapping above. The current mapping lives in ART-ASSET-001 §3.1; this table is the record of what was approved.

Each standard ICE is a **variant** of its class master (head, optic, plating pattern, emblem, prop — DOORBELL CAM's lens eye, PAYWALL's lock-plate shield), not a new design. Elites are bigger, unique builds on their class. Bosses are unique.

**Q2 — Colour key.** Proposed: numbers keep one hue each everywhere — PULP red, TRACE magenta, VITAE pale red/white with a heartbeat icon, COVER cyan, CRED gold, BW white — and **always with their icon**. Class lighting stays red / cyan / purple but lives on the characters, never on numbers or UI text. (The alternative is to follow the mockup's TRACE-red; then PULP needs another colour.) **Designer: "agreed."**

**Q3 — Card frames.** The mockup shows two frame colours (cyan, red); kit v2 has 7 families plus JUNK and 3 types. Proposed: **one frame design**, tinted per family in the engine (8 tints, one table), with the family glyph in the small bottom-left slot the mockup already has, the type icon (SCRIPT / PROTOCOL / JUNK) top-left and the BW cost top-right. One painted frame instead of eight, and it survives family changes. **Designer: "absolutely."**

**Q4 — The foreground figure.** Keep it as the same hooded Rustler seen from behind (one extra render, and room for "hit" and "breach" reactions), or drop it and give the bottom-left to COVER and the piles. **Designer: "I like the rustler seen from behind, it gives more personality."** Kept: RUS-CHR-003.

**Q5 — The Rustler's three pips.** Use them for something (Ghostware slots?) or drop them. **Designer: "I like ghostware slots, that is a good purpose."** The pips become three Ghostware slots, empty or filled. In kit v2 a run meets one elite, so it holds at most one Ghostware (the 33 runs ended with 0 or 1); three slots is room on screen, not a rule. A cap, if one is ever needed, is a rules decision.

**Q6 — Corporations.** The red sigil is a corporate mark. Kit v2 has no corporations; how many marks are needed (one for now?) is a designer call. **Designer: "we only need 1, though not necessary for now (at all)."** No corporate mark in any wave; plates and signs use unbranded shapes until one is asked for.

## 4. The asset list — moved to ART-ASSET-001

On 2026-12-09 the designer had Claude Code bring ART-ASSET-001 up to date (ART-ASSET-001a). The list that stood here — characters, plates, cards and Ghostware, encounter UI, icons and effect textures, with sizes, counts and waves — is now part of `PANOPTICON_IMAGE_ASSET_BIBLE.md`, which is the one production list. It is not repeated here; this file's history keeps the first version.

### 4.7 Typeface (not an image; FONT-RESET-001)

**Designer, 2026-12-09:** the old fonts "do not work with this new artistic direction"; then: "choose a font which looks good in this setting and also legible at small font sizes."

**Chosen: Saira**, one variable font (SIL OFL 1.1), for labels, rules text and numbers. The roles, sizes and Godot settings are in `assets/fonts/README.md`; the manifest entry is `FONT-001`. The gothic title face proposed here earlier is dropped: the PANOPTICON wordmark is art (ART-ASSET-001 UI-002), so one font covers all text.

How it was chosen: eight open-licence candidates (Chakra Petch, Saira, Saira semi-condensed, Exo 2, Oxanium, Tomorrow, Rajdhani, IBM Plex Sans Condensed) rendered at game sizes on the mockup's dark panels (`docs/art-production/typeface/FONT-RESET-001_candidates.png`), and the 12–14 px lines enlarged pixel for pixel (`…_small_sizes.png`). Saira keeps I, l, 1 and O, 0 apart at 12 px, has tabular figures and a width axis, and covers the characters the game prints. Chakra Petch has more character but draws O and 0 alike at small sizes; Rajdhani thins out; Exo 2 lacks →; IBM Plex reads corporate rather than of this world. Specimen: `…_saira_specimen.png`.

## 5–6. Animation requirements and production waves — moved to ART-ASSET-001

Now ART-ASSET-001 §2.2–§2.3 (layers, emissive layers, the beats, consistency sheets) and §15 (waves). The designer approved the approach on 2026-12-09 (ART-DECISIONS-001).

## 7. ART-ASSET-001 — brought up to date (2026-12-09)

The differences this section listed were settled when the designer assigned the update of ART-ASSET-001 to Claude Code (ART-ASSET-001a): landscape card art, a taller Rustler portrait and the Rustler from behind, layers and shaders in place of ICE frame sequences, one tintable card frame, kit v2.1's counts, no corporate art for now, and the old-core items removed (its §19 lists every retired ID). Its map markers were retired too, but for a different reason: Node types belong to Core Rules §8.3 (NODE-AUTHORITY-001), so map art is specified when the map is ported.
