# MOCKUP-ASSETS-001 — Image assets for the new build, from the designer's mockups

**Status:** analysis and asset list (Claude Code, 2026-12-09). The visual direction is the designer's (VISUAL-TARGET-001). The six decisions in §3 were **approved by the designer on 2026-12-09** (ART-DECISIONS-001), and so was the animation approach in §5. The old core's terms are not used at all (VISUAL-TARGET-001a, §2a). The typefaces in §4.7 are **PROPOSED** (FONT-RESET-001).
**Inputs:**
- `reference/2026-12-09_character_sheet.webp` (1536 × 1024): four 768 × 512 panels — the Rustler; FORTRESS, TUMBLER and VOID ICE.
- `reference/2026-12-09_gameplay_mockup.webp` (1672 × 941): the target encounter screen.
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

**The mockups are direction, not production art.** The character panels are 768 × 512 with backgrounds baked in; the gameplay screen composites everything into one image. Every asset below has to be made fresh, at master resolution, isolated on transparency, and consistent across poses (§5).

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

Same look and composition as the mockup; kit v2's content and words. Labels below are kit v2's own, as it prints them (`docs/playtests/kit-v2/kit-v2-source.html`). Values are examples from kit v2 and may move with v2.1; the art carries no numbers anyway (§5).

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

## 3. Decisions (designer, 2026-12-09: ART-DECISIONS-001)

**Q1 — ICE classes.** Kit v2's 15 ICE have no classes; the art has three. Proposed: class is **visual only** (rules never read it), chosen so the silhouette hints at the kind of trouble:

| Class | Reads as | Proposed kit v2 ICE |
|---|---|---|
| FORTRESS | walls, tolls and armour: high LOCK, regrowth, taxes | CAPTCHA, CONSENT WALL, TERMS & CONDITIONS, PAYWALL; elite HOUSE CALL |
| TUMBLER | watchers that move and change: rolls, sensors, escalating steps | POP-UP, DOORBELL CAM, SMART HUB, FREE TRIAL |
| VOID | harvesters that hide: CONCEALED subroutines, TRACE | COOKIE BANNER, LOYALTY CARD, PRIVACY POLICY; elite THE AUDITOR |
| Unique | bosses | THE CONCIERGE, THE CURATOR |

**Designer: "100% agreed, only in visual state."** Approved, with the mapping above.

Each standard ICE is a **variant** of its class master (head, optic, plating pattern, emblem, prop — DOORBELL CAM's lens eye, PAYWALL's lock-plate shield), not a new design. Elites are bigger, unique builds on their class. Bosses are unique.

**Q2 — Colour key.** Proposed: numbers keep one hue each everywhere — PULP red, TRACE magenta, VITAE pale red/white with a heartbeat icon, COVER cyan, CRED gold, BW white — and **always with their icon**. Class lighting stays red / cyan / purple but lives on the characters, never on numbers or UI text. (The alternative is to follow the mockup's TRACE-red; then PULP needs another colour.) **Designer: "agreed."**

**Q3 — Card frames.** The mockup shows two frame colours (cyan, red); kit v2 has 7 families plus JUNK and 3 types. Proposed: **one frame design**, tinted per family in the engine (8 tints, one table), with the family glyph in the small bottom-left slot the mockup already has, the type icon (SCRIPT / PROTOCOL / JUNK) top-left and the BW cost top-right. One painted frame instead of eight, and it survives family changes. **Designer: "absolutely."**

**Q4 — The foreground figure.** Keep it as the same hooded Rustler seen from behind (one extra render, and room for "hit" and "breach" reactions), or drop it and give the bottom-left to COVER and the piles. **Designer: "I like the rustler seen from behind, it gives more personality."** Kept: RUS-CHR-003.

**Q5 — The Rustler's three pips.** Use them for something (Ghostware slots?) or drop them. **Designer: "I like ghostware slots, that is a good purpose."** The pips become three Ghostware slots, empty or filled. In kit v2 a run meets one elite, so it holds at most one Ghostware (the 33 runs ended with 0 or 1); three slots is room on screen, not a rule. A cap, if one is ever needed, is a rules decision.

**Q6 — Corporations.** The red sigil is a corporate mark. Kit v2 has no corporations; how many marks are needed (one for now?) is a designer call. **Designer: "we only need 1, though not necessary for now (at all)."** No corporate mark in any wave; plates and signs use unbranded shapes until one is asked for.

## 4. The asset list

Columns: **ID** (ART-ASSET-001 family) · **What** · **Seen** (in the mockup, or needed by kit v2 only) · **On screen at 1080p** · **Master → runtime** · **Format** · **Count** · **Wave** (§6).

### 4.1 Characters

| ID | What | Seen | On screen | Master → runtime | Format | Count | Wave |
|---|---|---|---|---|---|---|---|
| RUS-CHR-001 | Rustler full body, neutral | sheet | – (menus, run over) | 2048² → 1536² | PNG, layered | 1 | 1 |
| RUS-CHR-002 | Rustler portrait for the left panel (taller than square: the frame is about 250 × 410) | game | ~230 × 320 | 1536 × 2048 → 768 × 1024 | PNG | 1 | 1 |
| RUS-CHR-003 | Rustler over the shoulder, from behind — the same hooded woman (Q4), layered so hit and breach reactions are layer moves | game | ~380 × 650, cut by the screen edge | 2048² → 1536² | PNG, layered | 1 | 1 |
| RUS-EXP | Portrait expressions: hurt, low VITAE, triumphant | – | as RUS-CHR-002 | as RUS-CHR-002 | PNG | 3 | 3 |
| ICE-CHR-001…003 | FORTRESS, TUMBLER, VOID class masters, full body, **cut into animation layers** (§5) with an emissive layer | sheet, game | ~500 × 600 standing | 2048² → 1536² | PNG layers | 3 | 1 |
| ICE-CHR-007 | Standard ICE variants of the masters (Q1) | – | ~500 × 600 | 2048² → 1536² | PNG layers | 11 | 2 |
| ICE-CHR-008 | Elites: HOUSE CALL, THE AUDITOR | – | ~600 × 700 | 2048² → 1536² | PNG layers | 2 | 2 |
| ICE-CHR-009 | Bosses: THE CONCIERGE, THE CURATOR | – | ~700 × 850 | 3072² → 2048² | PNG layers | 2 | 3 |
| ICE-EXP-006 | Boss key poses: reveal, attack, defeated | – | as above | as above | PNG | 2 × 3 | 3 |
| ICE-CUT | Close-up cut-ins for big beats (MEANER, BREACH): one per class, one per boss | – | ~800 × 450 band | 2048 × 1152 → 1280 × 720 | PNG | 3 + 2 | 3 |

No per-frame animation is commissioned (ART-ASSET-001 ICE-ANIM families): the layers, emissive masks and shaders in §5 do that work.

### 4.2 Environments

| ID | What | Seen | Master → runtime | Format | Count | Wave |
|---|---|---|---|---|---|---|
| ENV-001 | Encounter plate, the gothic plaza: **separate layers** — sky, far spires, mid city with the spire tower (unbranded, Q6), bridges, ground plane with puddles, foreground silhouettes — plus an emissive layer for neon | game | 3840 × 2160 → 1920 × 1080 per layer (foreground at 2×) | WebP / PNG layers | 1 set | 1 |
| ENV-002…007 | Further encounter plates, e.g. street level for Rows 1–2, elevated for Rows 3–4, the elite arena, the boss tower | sheet backgrounds | as ENV-001 | as ENV-001 | 3–4 sets | 3 |
| ENV-009 | Run track background (8 stops) | – | 3840 × 2160 → 1920 × 1080 | WebP | 1 | 2 |
| ENV-UPL | Uplink (black-market terminal) background | – | as above | WebP | 1 | 2 |
| ENV-SAFE | SAFEHOUSE background | – | as above | WebP | 1 | 2 |
| ENV-010 | Title / main menu key art | – | as above | WebP layers | 1 | 3 |
| ENV-OVR | Flying craft (2–3 silhouettes), hologram signs without a corporate mark (2) | sheet | 1024 × 512 each | PNG | 4–5 | 2 |

Rain, fog drift, neon flicker and reflections are shaders and particles, not images (§5).

### 4.3 Cards and Ghostware

| ID | What | Seen | On screen | Master → runtime | Format | Count | Wave |
|---|---|---|---|---|---|---|---|
| CARD-FRM-001 | Card frame, **greyscale and tintable**, built as a 9-slice (chamfers in the corners) with a separate edge-glow layer | game | ~215 × 295 | 2× source, 9-slice | PNG | 1 + glow | 1 |
| CARD-FRM | Art-window mask, text panel, cost badge, hover glow, disabled overlay, selected border, card back | game (most) | – | 9-slice / 2× | PNG | 7 | 1 |
| ICON-TYPE | Type icons: SCRIPT, PROTOCOL, JUNK | game (slot) | ~18 px | 128² | PNG | 3 | 1 |
| ICON-FAM | Family glyphs: CORE, GEN, CUT, LONG, GREED, RECKLESS, RARE, JUNK | game (slot) | ~16 px | 128² | PNG | 8 | 1 |
| CARD-ART-001 | Card illustrations. **Landscape** — the mockup's art window is about 207 × 147 at 1080p (≈ 7:5), not the portrait 3:4 ART-ASSET-001 lists | game | ~207 × 147 | 2100 × 1500 → 700 × 500 | WebP / PNG | 45 (7 starter, 36 reward, 2 junk) | 2: 9 (starters, SPAM, TRACER); 3: the rest |
| CARD-ART-003 | Family fallback art, used until a card has its own | – | as above | as above | WebP | 7 | 1 |
| GW-ICON | Ghostware: 7 icons for the rig and their reward cards | – | ~48 px icon; reward card ~230 wide | 512² → 256² | PNG | 7 | 2 |

### 4.4 Encounter UI (all 9-slice panels in one chamfer style, made at 2× the 1080p size)

| ID | What | Seen | Count | Wave |
|---|---|---|---|---|
| UI-BAR | Top bar panel; resource chip panel | game | 2 | 1 |
| UI-LOGO | PANOPTICON mark (the red bars) and wordmark | game | 2 | 1 |
| UI-RUS | Rustler panel frame with a separate name plate; Ghostware slot, empty and filled (Q5) | game | 4 | 1 |
| UI-ICE | ICE name plate (two rows, pointer to the character) | game | 1 | 1 |
| UI-LOCK | LOCK track: frame, fill, MEANER notch, crack overlay | – | 4 | 1 |
| UI-INTENT | Intent badge; step pips (current / other); roll-table strip | – | 3 | 1 |
| UI-SUB | Subroutine chip: live, CUT (severed), CONCEALED (scrambled), choosable (highlight) | – | 4 | 1 |
| UI-TGT | Target reticle; BREACHED stamp frame | – | 2 | 1 |
| UI-BTN | Button: normal, hover, pressed, disabled (END TURN and the rest, tinted) | game | 4 | 1 |
| UI-FCST | Forecast / response panel with its divider ornament; two-state toggle | game | 3 | 1 |
| UI-COVER | COVER readout panel (the ACTIONS slot) | game (slot) | 1 | 1 |
| UI-MISC | Choice bar, tooltip, log panel, deck-view panel, protocol chip, modal panel | – | 6 | 1 |
| UI-RUN | Run-track stops: encounter, fork, elite, Uplink, SAFEHOUSE, boss (each: done, current, ahead) and the path line | – | 6 + 1 | 2 |
| UI-SCREENS | Panels for card reward, elite reward, Fork choice (2 choice cards with thumbnail art), Uplink shop rows, run won / run over | – | ~6 + 2 thumbnails | 2 |

### 4.5 Icons (one line style, 128² source, readable at 16–24 px, never colour alone)

VITAE, TRACE, CRED, BW, COVER, LOCK, PULP, HEAT, DRIP, MEANER, HARD, CRACK, CUT, CONCEALED, BURN, RETAIN, TARGET, draw pile, discard pile, deck, log, settings, Ghostware: **23 icons, wave 1.** Mockup shows four of them (TRACE, VITAE, BW, settings); RAM is dropped.

### 4.6 Effect textures (for shaders and particles)

Spark, armour shard, slash arc (CUT), hex shield lattice (COVER, tileable), shockwave ring (FORTRESS slam), glitch blocks (VOID), rain streak, smoke puff, data glyph strip (CONCEALED reveal): **9 textures at 256–512², wave 1.** Noise is generated in Godot (`NoiseTexture2D`), so no noise images.

### 4.7 Typefaces (not images; FONT-RESET-001, PROPOSED)

**Designer, 2026-12-09:** the fonts of the earlier builds (`godot/assets/fonts/`) "do not work with this new artistic direction." New ones are needed; ASSET-RESET-001 otherwise covers images only, and the audio stays for now.

What the mockup's type does: condensed technical capitals for labels and names, light grey on near-black, numbers that must read at a glance, and a gothic note in the title only. Proposed: three roles, open licences (SIL OFL, so they can ship in the export), chosen together with wave 1:

| Role | Needs | Candidates to try |
|---|---|---|
| Labels, names, buttons | Condensed caps, technical, sharp at 14–18 px | Rajdhani, Chakra Petch, Oxanium, Saira Condensed |
| Rules text and the log | Plain and readable in mixed case at 13–15 px, 4.5:1 contrast (AGENTS.md §4) | IBM Plex Sans Condensed, Inter |
| Numbers (LOCK, intents, COVER, resources) | Tabular figures, so numbers don't jump as they change | JetBrains Mono, IBM Plex Mono, Share Tech Mono |
| Title and big beats only | The gothic note; never rule text | UnifrakturMaguntia, Pirata One, Grenze Gotisch |

Licences are checked at download and recorded in the manifest. Fonts are applied when the UI gets its look, after the rules freeze (CORE-RESET-002); until then the greybox uses Godot's default font.

## 5. "Plays like an animated cyberpunk thriller": what the art must allow

The animation is built in Godot from layered stills, shaders and particles. That puts requirements on the art, not a frame budget:

1. **Characters come in layers.** Each ICE and the Rustler is delivered as separate PNG layers on one canvas, aligned: e.g. FORTRESS torso, head, each arm, each leg; TUMBLER body sphere, each ring, each leg; VOID body, halo, loose fragments. Godot moves them (cutout animation: breathing idle, FORTRESS slam, TUMBLER rings spinning and legs stepping, VOID drifting apart). Layers overlap enough at joints that rotation shows no gaps.
2. **Every character has an emissive layer** — only the lit parts (red visor, cyan optic, purple veins, the Rustler's red arm) on transparency. Godot adds it on top with additive blending to make glow, pulse it, and push it brighter when the ICE turns MEANER or dims it at BREACH. This avoids depending on post-process glow in the GL Compatibility renderer.
3. **Beats the engine animates, with the asset each needs:** card play → spark / slash / hex shield; CRACK → crack overlay on the LOCK track and sparks on the armour; CUT → slash across the subroutine chip and shards; the response → class attack (slam ring, ring spin, glitch burst) and a short camera push; MEANER → emissive surge and a red alarm sweep; CONCEALED reveal → glyph scramble on the chip; BREACH → emissive off and a dissolve; TRACE marks at 10 and 20 → screen-edge sweep. Damage numbers are live text, never art.
4. **Panels are 9-slice.** One chamfer size everywhere (e.g. 16 px at 1080p, 32 px in the 2× source), corners kept in the slice, so a panel can grow with its text.
5. **Text is never in an image** (ART-ASSET-001 §11): names, numbers, rules text and labels are live Godot text.
6. **Runtime sizes.** The game lays out at 1920 × 1080 and scales; runtime images are about 2× their 1080p size so 4K stays sharp; nothing runtime is over 4096 px a side. Masters (PSD / Krita and the 3072–3840 px files) stay in the source-art library, not in `godot_v2/`, so the project and the export stay small. Import: UI, cards and characters lossless; full-screen plates VRAM-compressed. Particles use CPUParticles2D unless GPU particles are confirmed in GL Compatibility on 4.3.

**Making the set consistent:** the mockups look generated, and generated images drift between poses (the mockup's two Rustlers are different people). Before any variants: a model sheet per class and for the Rustler (front, three-quarter, back, and the layer cut), a palette sheet, and a UI style sheet. Every asset's tool, author and licence terms go into `assets/asset_manifest.json`, which requires provenance and licence for each entry.

## 6. Production waves, tied to how settled the rules are

AGENTS.md §1a: no high-fidelity UI in Godot before the rules freeze. Art has a long lead time, so it can start now — in an order that won't be redone when the rules move.

| Wave | When | What | Approx. files |
|---|---|---|---|
| **1 — the look and the kit** | Now: none of it depends on rule numbers | Style, palette and model sheets; Rustler (3); the three class masters with layers and emissive; one layered encounter plate; card frame set, type and family glyphs, family fallback art; all encounter UI panels; 23 icons; 9 effect textures | about 105 (plate layers counted one by one) |
| **2 — kit v2's roster** | After the designer picks the v2.1 changes (content may move a little) | 11 standard ICE variants, 2 elites; 9 card illustrations (starters, SPAM, TRACER); 7 Ghostware; run track, Uplink, SAFEHOUSE, Fork and reward screens; flying craft and signs | about 50 |
| **3 — after the freeze** | Card list and bosses settled | 36 reward illustrations (fewer if cards are cut); 2 bosses with key poses; 3–4 more plates; title art; cut-ins; Rustler expressions | about 60, plus the extra plates' layers |

Until each wave lands, Godot shows generated placeholders keyed by the same asset IDs (HANDOFF GODOT-D1-001), so art replaces placeholders without code changes.

## 7. Notes against ART-ASSET-001

ART-ASSET-001 is ChatGPT's document, and its §18 keeps ChatGPT's and Claude's files apart, so it is not edited here. Where it differs from this list, the designer's decisions of 2026-12-09 win (Master Design VISUAL-TARGET-001a, ART-DECISIONS-001). Out of date in it:
- **Old-core and non-kit terms** (VISUAL-TARGET-001a): ICON-RES-002 RAM; ICON-MECH-004 Cortex damage, -006 Strength, -007 Bypass, -008 Guard, -009 Fortify, -010 Amplify; ICON-MECH-002 VOID as a mechanic (VOID is now an ICE class, visual only); ENC-006 ICE strength emblem; CARD-FRM-003 Breaker, -005 Program and -007 CAPS frames; REW-004 Program and REW-006 CAPS emblems; MAP-008 Training and MAP-010 Bypass nodes; UI-010 Corporation response panel. Kit v2's icons are §4.5.
- **Corporations** (Q6): CORP-001…004 per corporation — none needed for now.
- **Card illustration shape:** the mockup's art window is landscape (≈ 7:5); ART-ASSET-001 lists portrait 1536 × 2048.
- **Rustler portrait:** the mockup's panel is taller than square; ART-ASSET-001 lists a square crop.
- **ICE animation frames** (ICE-ANIM families): replaced here by layered characters and shaders (§5), which keeps poses consistent and costs far fewer images.
- **Card frames:** one tintable frame instead of a frame per family (Q3).
