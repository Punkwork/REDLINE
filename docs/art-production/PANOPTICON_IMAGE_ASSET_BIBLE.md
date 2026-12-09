# PANOPTICON Image Asset Bible — ART-ASSET-001

**Status:** production specification for the new build's images. Brought up to date on 2026-12-09 by Claude Code at the designer's direction (ART-ASSET-001a) to the decisions of that day: VISUAL-TARGET-001 and -001a, ART-DECISIONS-001, ASSET-RESET-001a and kit v2.1 (KIT-V21-001…006).
**Scope:** image assets for the new Godot build. Fonts, audio, music, shaders and code are out of scope (fonts: FONT-RESET-001, `assets/fonts/`).
**Target repository branch:** `core-v2`.
**Ownership:** written by ChatGPT (2026-12-08); the 2026-12-09 update was assigned to Claude Code by the designer. Later edits go to whichever agent the designer assigns. §18 stands for every other file.
**What this document owns:** what images to make, their sizes, formats, layers, counts and production order. **What it does not own:** game rules and content (the kit, `docs/playtests/kit-v2.1/kit-v2.1-source.html`, until RULES-MODULE-001), Node types (Core Rules §8.3, NODE-AUTHORITY-001), and what exists (`assets/asset_manifest.json`). Where a count below depends on content, the content source wins and this document is corrected.

**Changed on 2026-12-09:** old-core items removed (RAM, Strength, Cortex damage, Bypass, Guard, Fortify, Amplify, the Breaker / Program / CAPS frames and rewards, the Corporation response panel); ICE classes are visual only; ICE animation comes from layers and shaders, not frame sequences; one tintable card frame; landscape card art; a taller Rustler portrait and the Rustler from behind; Ghostware slots; no corporate art for now; kit v2.1's counts filled in; production waves replace P0–P3. Retired IDs are listed in §19 so old references can be traced.

## 1. Visual authority

**Direction (designer, 2026-12-09, VISUAL-TARGET-001):** "Dystopian, futuristic and gothic … this is the desired direction and end result. A game that looks like this and plays like an animated cyberpunk thriller."

**References** (`docs/art-production/reference/`, received 2026-12-09): the character sheet (the Rustler; FORTRESS, TUMBLER and VOID) and the gameplay mockup. **The screen reference is now the approved encounter mockup** (`2026-12-09_encounter_mockup_redo_fixed.webp`, MOCKUP-002 / -002d, approved by the designer 2026-12-09): kit v2.1's words, PAYWALL and POP-UP in the plaza, the panels, forecast, hand and Ghostware slots as the game will show them, with the MOCKUP-002c corrections in (the foreground Rustler's hood up, card-frame tints by family and off the number hues of §1 and §6.2, a discard icon that is not a trash can, intent pips, tracks to scale). Its frame colours are placeholders until the palette sheet sets the family tints (§6.2). A third composite from 2026-12-08 (branding and card presentation) is not in the repository; the designer adds it if it should stay a reference. The references set the look. They are composites, not production art: nothing is sliced out of them.

**The look:**
- **World:** a gothic megacity at night: black cathedral spires lit from inside in red, bridges and walkways, flying craft, rain, wet reflective ground, fog. Signs and banners carry no corporate mark for now (ART-DECISIONS-001 Q6).
- **Rustler:** hooded woman in a long black technical coat with red lining, red-lit cybernetic forearm, belts and straps, a silver circuit trace on the cheek. Grounded and human.
- **FORTRESS:** a massive, blocky, armoured walker; slab plating; a red visor slit; heavy fists. Restrained red threat lighting.
- **TUMBLER:** a many-legged machine around a sphere with one cyan optic, wrapped in two or three gyroscope rings.
- **VOID:** a slender pale synthetic human coming apart into pixel fragments, purple energy veins, a broken halo of circuitry behind it.
- **Screen:** the ICE stand in the scene at full height, not in boxes; the UI is thin dark glass panels with one chamfered corner and a coloured edge glow; the hand is a row of framed cards; the Rustler is a framed portrait on the left, with the same Rustler seen from behind in the foreground.

Classes are told apart by silhouette, material, anatomy and motion, not colour alone. **Do not substitute** the earlier 1950s atomic-deco / atompunk console direction.

**Words (VISUAL-TARGET-001a):** the old core's terms are not used at all — not in prompts, art, mockups or UI. The do-not-use list and a brief for the corrected mockup in kit v2's own words are in `MOCKUP-ASSETS-001_IMAGE_ASSET_LIST.md` §2a. When unsure, the word has to appear in the kit.

**Colour key (ART-DECISIONS-001 Q2).** Numbers keep one hue each, everywhere, and always appear with their icon. Class lighting stays on the characters, never on numbers or UI text.

| Number | Hue | Icon |
|---|---|---|
| PULP | red | yes |
| TRACE | magenta | yes |
| VITAE | pale red / white | heartbeat |
| COVER | cyan | yes |
| CRED | gold | yes |
| BW | white | pips |

| Class | Lighting (characters only) |
|---|---|
| FORTRESS | red |
| TUMBLER | cyan |
| VOID | purple |

The exact values are set in the palette sheet (§2.3), checked for 4.5:1 text contrast (AGENTS.md §4).

## 2. Global technical standards

| Standard | Rule |
|---|---|
| Layout | The game lays out at 1920 × 1080 (16:9) and scales; check 1440p and 4K |
| Runtime size | About 2× the on-screen size at 1080p, so 4K stays sharp; nothing runtime over 4096 px a side |
| Masters | Layered PSD / Krita (and 3072–3840 px files) kept in the source-art library, **not** in `godot_v2/`, so the project and the export stay small |
| Cutouts, UI, cards, icons | PNG with alpha, imported lossless |
| Full-screen plates | WebP (lossless master kept), imported VRAM-compressed |
| Colour | sRGB throughout |
| Panels | 9-slice; one chamfer size everywhere (16 px at 1080p, 32 px in the 2× source), corners kept in the slice |
| Text | Never in an image: names, numbers, rules text and labels are live Godot text |
| Variants | A separate file only when the difference is meaningful; tint, shader or state treatment otherwise (disabled states are shader treatments) |
| Upscaling | Never upscale a small export and call it a master |
| Safe area | Keep focal content off the screen edges and out of UI zones |

### 2.1 Naming

`<category>_<subject>_<variant>_<part>.<ext>`, lowercase snake_case, stable IDs, no spaces. Examples: `ice_fortress_master_torso.png`, `ice_fortress_master_emissive.png`, `rus_back_cloak.png`, `env_plaza_far_spires.webp`, `card_frame_base.png`, `icon_trace.png`. Filenames never carry balance values, rules text or anything likely to change.

### 2.2 Layers and emissive layers (what "an animated thriller" needs from the art)

The animation is built in Godot from layered stills, shaders and particles, not frame sequences (ART-DECISIONS-001, the approach the designer approved).

1. **Characters come in layers.** Each ICE and the Rustler is delivered as separate PNG layers on one canvas, aligned: e.g. FORTRESS torso, head, each arm, each leg; TUMBLER sphere, each ring, each leg; VOID body, halo, loose fragments. Godot moves them (breathing idle, FORTRESS slam, TUMBLER rings spinning and legs stepping, VOID drifting apart). Layers overlap at joints so rotation shows no gaps.
2. **Every character has an emissive layer** — only the lit parts (red visor, cyan optic, purple veins, the Rustler's red arm) on transparency. Godot adds it with additive blending to glow, pulses it, pushes it brighter at MEANER and turns it off at BREACHED. This avoids depending on post-process glow in the GL Compatibility renderer.
3. **Beats the engine animates, and the image each needs:** card play → spark / slash / hex lattice; CRACK → crack overlay on the LOCK track and sparks on the armour; CUT → slash across the SUB chip and shards; the response → class attack (slam ring, ring spin, glitch burst) and a short camera push; MEANER → emissive surge and an alarm sweep; CONCEALED reveal → glyph scramble on the chip; BREACHED → emissive off and a dissolve; TRACE marks at 10 and 20 → screen-edge sweep. Damage numbers are live text.
4. Particles use CPUParticles2D unless GPU particles are confirmed in GL Compatibility on Godot 4.3.

### 2.3 Consistency before quantity

Generated images drift between poses (the mockup's two Rustlers are different people). Before any variant: a **model sheet** per class and for the Rustler (front, three-quarter, back, and the layer cut), a **palette sheet** (the colour key in §1 and the card-family tints in §6.2), and a **UI style sheet** (panel, chamfer, edge glow, divider).

## 3. ICE

### 3.1 Classes and which ICE is which (ART-DECISIONS-001 Q1: visual only; rules never read the class)

| Class | Reads as | Kit v2.1 ICE |
|---|---|---|
| FORTRESS | walls, tolls and armour | CAPTCHA, CONSENT WALL, TERMS & CONDITIONS, PAYWALL; elite HOUSE CALL |
| TUMBLER | watchers that move and change | POP-UP, DOORBELL CAM, SMART HUB, FREE TRIAL |
| VOID | harvesters that hide | COOKIE BANNER, LOYALTY CARD, PRIVACY POLICY; elite THE AUDITOR |
| Unique | bosses | THE CONCIERGE, THE CURATOR |

Each standard ICE is a **variant** of its class master (head, optic, plating pattern, emblem, prop — DOORBELL CAM's lens eye, PAYWALL's lock-plate shield), not a new design. Elites are bigger, unique builds on their class. Bosses are unique.

### 3.2 ICE images

On screen at 1080p: a standing ICE is about 500 × 600, an elite about 600 × 700, a boss about 700 × 850.

| Asset ID | Asset | Master → runtime | Format | Count | Wave |
|---|---|---:|---|---:|---|
| ICE-CHR-001 | FORTRESS class master, full body, in layers (§2.2) with an emissive layer | 2048² → 1536² | PNG layers | 1 | 1 |
| ICE-CHR-002 | TUMBLER class master, as above | 2048² → 1536² | PNG layers | 1 | 1 |
| ICE-CHR-003 | VOID class master, as above | 2048² → 1536² | PNG layers | 1 | 1 |
| ICE-CHR-007 | Standard ICE variants (§3.1) | 2048² → 1536² | PNG layers | 11 | 2 |
| ICE-CHR-008 | Elites: HOUSE CALL, THE AUDITOR | 2048² → 1536² | PNG layers | 2 | 2 |
| ICE-CHR-009 | Bosses: THE CONCIERGE, THE CURATOR | 3072² → 2048² | PNG layers | 2 | 3 |
| ICE-EXP-006 | Boss key poses: reveal, attack, defeated | as ICE-CHR-009 | PNG | 2 × 3 | 3 |
| ICE-CUT | Close-up cut-ins for big beats (MEANER, BREACHED): one per class, one per boss | 2048 × 1152 → 1280 × 720 | PNG | 3 + 2 | 3 |

No portrait crops and no per-state paintings: a crop, if a screen needs one, is made in Godot from the master; states are layer moves and emissive changes.

## 4. Rustler

| Asset ID | Asset | On screen (1080p) | Master → runtime | Format | Count | Wave |
|---|---|---|---:|---|---:|---|
| RUS-CHR-001 | Full body, neutral (menus, run over) | – | 2048² → 1536² | PNG layers | 1 | 1 |
| RUS-CHR-002 | Portrait for the left panel, **taller than square** (the frame is about 250 × 410) | ~230 × 320 | 1536 × 2048 → 768 × 1024 | PNG | 1 | 1 |
| RUS-CHR-003 | From behind, over the shoulder, in the foreground — the same hooded woman (ART-DECISIONS-001 Q4), layered so hit and breach reactions are layer moves | ~380 × 650, cut by the screen edge | 2048² → 1536² | PNG layers | 1 | 1 |
| RUS-EXP | Portrait expressions: hurt, low VITAE, triumphant | as RUS-CHR-002 | as RUS-CHR-002 | PNG | 3 | 3 |
| RUS-CHR-004 | Further Rustlers (each: full body, portrait, back), when the designer adds them (RUSTLER-002) | as above | as above | PNG layers | 3 per Rustler | later |

## 5. Environments

| Asset ID | Asset | Master → runtime | Format | Count | Wave |
|---|---|---:|---|---:|---|
| ENV-001 | Encounter plate, the gothic plaza, in **separate layers**: sky, far spires, mid city with the spire tower (unbranded), bridges, ground plane with puddles, foreground silhouettes, plus an emissive layer for neon | 3840 × 2160 → 1920 × 1080 per layer (foreground at 2×) | WebP / PNG layers | 1 set | 1 |
| ENV-002 | Street-level plate (Rows 1–2), layered as ENV-001 | as ENV-001 | as ENV-001 | 1 set | 3 |
| ENV-003 | Elevated plate (Rows 3–4), layered | as ENV-001 | as ENV-001 | 1 set | 3 |
| ENV-004 | Elite arena, layered | as ENV-001 | as ENV-001 | 1 set | 3 |
| ENV-005 | Boss tower, layered | as ENV-001 | as ENV-001 | 1 set | 3 |
| ENV-009 | Run track background | 3840 × 2160 → 1920 × 1080 | WebP | 1 | 2 |
| ENV-UPL | Uplink (black-market terminal) background | as above | WebP | 1 | 2 |
| ENV-SAFE | SAFEHOUSE background | as above | WebP | 1 | 2 |
| ENV-010 | Title / main menu key art, layered | as above | WebP layers | 1 | 3 |
| ENV-011 | Loading backgrounds | as above | WebP | 3 | 3 |
| ENV-OVR-004 | Flying craft silhouettes | 1024 × 512 | PNG | 2–3 | 2 |
| ENV-OVR-005 | Hologram signs, no corporate mark | 1024 × 1024 | PNG | 2 | 2 |

Rain, fog drift, haze, neon flicker, scanlines and reflections are shaders and particles, fed by the textures in §13; they are not painted overlays.

## 6. Cards and Ghostware

### 6.1 Card illustrations

| Asset ID | Asset | On screen (1080p) | Master → runtime | Format | Count | Wave |
|---|---|---|---:|---|---:|---|
| CARD-ART-001 | Card illustration, **landscape** (the mockup's art window is ≈ 7:5) | ~207 × 147 | 2100 × 1500 → 700 × 500 | WebP / PNG | 45: 7 starter, 36 reward, 2 junk (kit v2.1) | 2: the 7 starters, SPAM and TRACER; 3: the 36 rewards |
| CARD-ART-003 | Family fallback art, shown until a card has its own | as above | as above | WebP | 7 (one per family but JUNK) | 1 |

The card list is the kit's (`docs/playtests/kit-v2.1/kit-v2.1-source.html`, `DEF.cards`, `starter` and `rewards`). Art never shows card text, costs or numbers, and never implies a mechanic the card doesn't have.

### 6.2 The card frame (ART-DECISIONS-001 Q3: one frame, tinted per family)

| Asset ID | Asset | Format | Count | Wave |
|---|---|---|---:|---|
| CARD-FRM-001 | Card frame, **greyscale and tintable**, 9-slice with chamfers in the corners (~215 × 295 on screen), with a separate edge-glow layer | PNG, 2× source | 1 + glow | 1 |
| CARD-FRM-013 | Art-window mask | PNG | 1 | 1 |
| CARD-FRM-014 | Text panel | PNG, 9-slice | 1 | 1 |
| CARD-FRM-015 | Cost badge (BW) | PNG | 1 | 1 |
| CARD-FRM-010 | Hover glow; selected border | PNG | 2 | 1 |
| CARD-FRM-011 | Unplayable overlay | PNG | 1 | 1 |
| CARD-FRM-008 | Card back | PNG | 1 | 1 |
| CARD-FRM-012 | Reward reveal ornament | PNG | 1 | 2 |
| ICON-TYPE | Type icons: SCRIPT, PROTOCOL, JUNK (top left, ~18 px) | PNG, 128² | 3 | 1 |
| ICON-FAM | Family glyphs: CORE, GEN, CUT, LONG, GREED, RECKLESS, RARE, JUNK (bottom left, ~16 px) | PNG, 128² | 8 | 1 |

The eight family tints are one table, set in the palette sheet (§2.3) and applied in the engine. They stay off the number hues of §1, so a red-tinted card never reads as PULP. The kit's current family colours are the starting point, not the answer.

### 6.3 Ghostware

| Asset ID | Asset | On screen | Master → runtime | Format | Count | Wave |
|---|---|---|---:|---|---:|---|
| GW-ICON | Ghostware icons: HEARTBEAT, SCRAMBLED ID, PROXY CHAIN, MINIMAL INSTALL, GARBAGE COLLECT, DEAD RECKONING, INSIDE LINE (in the Rustler's slots and on their reward cards) | ~48 px; reward card ~230 wide | 512² → 256² | PNG | 7 | 2 |
| UI-GWSLOT | Ghostware slot on the Rustler panel, empty and filled (ART-DECISIONS-001 Q5: the three slots) | ~28 px | 2× source | PNG | 2 | 1 |

Three slots are room on screen, not a rule: in kit v2.1 a run holds at most one Ghostware.

## 7. Icons

One line style, a 128² source, readable at 16–24 px, never colour alone.

| Asset ID | Icon | Wave |
|---|---|---|
| ICON-RES-004 | VITAE (heartbeat) | 1 |
| ICON-MECH-003 | TRACE | 1 |
| ICON-RES-003 | CRED | 1 |
| ICON-RES-001 | BW | 1 |
| ICON-MECH-001 | PULP | 1 |
| ICON-MECH-012 | COVER | 1 |
| ICON-MECH-013 | LOCK | 1 |
| ICON-MECH-014 | HEAT | 1 |
| ICON-MECH-015 | DRIP | 1 |
| ICON-MECH-016 | MEANER | 1 |
| ICON-MECH-017 | HARD | 1 |
| ICON-MECH-018 | CRACK | 1 |
| ICON-MECH-019 | CUT | 1 |
| ICON-MECH-020 | CONCEALED | 1 |
| ICON-MECH-021 | BURN | 1 |
| ICON-MECH-022 | RETAIN | 1 |
| ICON-MECH-023 | TARGET | 1 |
| ICON-MECH-024 | Ghostware | 1 |
| ICON-UI-013 | Draw pile | 1 |
| ICON-UI-014 | Discard pile | 1 |
| ICON-UI-015 | Deck | 1 |
| ICON-UI-016 | Log | 1 |
| ICON-UI-006 | Settings | 1 |
| ICON-UI-001 … 003 | Warning, success, failure | 2 |
| ICON-UI-007 … 012 | Information, back, close, confirm, next, pause | 2 |

That is the 23 encounter icons of wave 1, plus nine interface icons in wave 2.

## 8. Encounter screen

All panels are 9-slice in the one chamfer style, made at 2× the 1080p size.

| Asset ID | Asset | Count | Wave |
|---|---|---:|---|
| ENC-017 | LOCK track: frame, fill, MEANER notch, crack overlay | 4 | 1 |
| ENC-018 | Intent badge (this turn's PULP / TRACE) | 1 | 1 |
| ENC-019 | Step pips: current, other | 2 | 1 |
| ENC-020 | Roll-table strip (for an ICE that rolls its intent) | 1 | 1 |
| ENC-003 | SUB chip, live | 1 | 1 |
| ENC-005 | SUB chip, CUT (severed) | 1 | 1 |
| ENC-015 | SUB chip, CONCEALED (scrambled, no name) | 1 | 1 |
| ENC-004 | SUB chip, choosable (lit, during a CUT choice) | 1 | 1 |
| ENC-002 | TARGET reticle | 1 | 1 |
| ENC-009 | BREACHED stamp frame | 1 | 1 |
| ENC-012 | TRACE meter frame, with marks at 10 and 20 | 1 | 1 |
| ENC-013 | TRACE meter fill | 1 | 1 |
| ENC-014 | TRACE mark accent (TRACER at 10 and 20) | 1 | 1 |
| ENC-016 | COVER readout panel | 1 | 1 |
| ENC-021 | Forecast panel with its divider ornament; PULP / TRACE toggle (two states) | 3 | 1 |
| ENC-022 | Choice bar (CUT choice, CASH OUT) | 1 | 1 |

There are no per-subroutine icons: a chip carries its name, HARD n and its text as live text.

## 9. Run track and map

**Now (kit v2.1):** a run is eight stops (`DEF.run`). Assets: the background ENV-009, one stop marker per stop kind the kit has (encounter, Fork, elite, Uplink, SAFEHOUSE, boss), each shown done, current or ahead by tint (6 markers), and the path line (1). Wave 2.

**Later (GODOT-D3-001, the ported map):** one marker per Node type, in the same three states. The Node types are the ones in Core Rules §8.3 (NODE-AUTHORITY-001); this document does not list them, and their art is specified when the map is ported.

## 10. Uplink, rewards and other screens

| Asset ID | Asset | Count | Wave |
|---|---|---:|---|
| UPL-002 | Uplink terminal focal art | 1 | 2 |
| UPL-003 | Purchase confirmation emblem | 1 | 2 |
| REW-002 | SCRIPT reward emblem | 1 | 2 |
| REW-003 | PROTOCOL reward emblem | 1 | 2 |
| REW-005 | Ghostware reward emblem | 1 | 2 |
| REW-007 | Reward selection highlight | 1 | 2 |
| UI-SCREENS | Panels for the card reward, the elite reward, the Fork choice (two choice cards with thumbnail art), Uplink shop rows, run won / run over | ~6 + 2 thumbnails | 2 |

## 11. Menus and interface frames

Labels, button text, numbers, card names and rules text are live Godot text. These are frames only.

| Asset ID | Asset | Count | Wave |
|---|---|---:|---|
| UI-002 | PANOPTICON wordmark | 1 | 1 |
| UI-004 | PANOPTICON mark (the red bars) | 1 | 1 |
| UI-006 | Top bar and resource chip panels | 2 | 1 |
| UI-007 | Rustler panel frame, with a separate name plate (the name never sits on the art) and the Ghostware slots | 2 | 1 |
| UI-008 | ICE name plate (two rows, pointer to the character) | 1 | 1 |
| UI-011 | Button: normal, hover, pressed, disabled (End turn and the rest, tinted) | 4 | 1 |
| UI-013 | Tooltip panel | 1 | 1 |
| UI-MISC | Log panel, deck-view panel, Protocol chip, modal panel | 4 | 1 |
| UI-001 | Main menu background (= ENV-010) | – | 3 |
| UI-016 | Pause / settings panel | 1 | 2 |
| UI-018 | Pointer | 1 | 2 |

## 12. Bosses and corporations

Boss art is ICE-CHR-009, ICE-EXP-006 and ICE-CUT (§3.2). **No corporate art for now** (ART-DECISIONS-001 Q6, designer: "we only need 1, though not necessary for now (at all)"): when the designer asks for it, one mark (CORP-001), and plates and signs gain it then.

## 13. Effect textures (for shaders and particles)

| Asset ID | Texture | Size | Wave |
|---|---|---:|---|
| VFX-015 | Spark | 256² | 1 |
| VFX-016 | Armour shard | 256² | 1 |
| VFX-017 | Slash arc (CUT) | 512² | 1 |
| VFX-018 | Hex lattice (COVER), tileable | 512² | 1 |
| VFX-019 | Shockwave ring (FORTRESS slam) | 512² | 1 |
| VFX-005 | Glitch blocks (VOID) | 512² | 1 |
| VFX-014 | Rain streak | 256² | 1 |
| VFX-013 | Smoke puff | 256² | 1 |
| VFX-020 | Data glyph strip (CONCEALED reveal), no readable words | 512 × 128 | 1 |

Noise, grain, scanlines and static are generated in Godot (`NoiseTexture2D` and shaders), so they need no images.

## 14. Loading and other images

| Asset ID | Asset | Count | Wave |
|---|---|---:|---|
| MISC-003 | Run won illustration | 1 | 3 |
| MISC-004 | Run over illustration | 1 | 3 |
| MISC-002 | Tutorial illustrations | as the tutorial needs | later |

## 15. Production waves

AGENTS.md §1a: no high-fidelity UI in Godot before the rules freeze. Art has a long lead time, so it starts now, in an order that won't be redone when the rules move.

| Wave | When | What | About |
|---|---|---|---:|
| **1 — the look and the kit** | Now: none of it depends on rule numbers | Model, palette and UI style sheets (§2.3); Rustler (RUS-CHR-001…003); the three class masters with layers and emissive; ENV-001; the card frame set, type icons, family glyphs and fallback art; Ghostware slots; encounter panels (§8); interface frames (§11); the 23 icons (§7); the 9 effect textures (§13) | about 120 files (plate layers counted one by one) |
| **2 — kit v2.1's roster** | Now: kit v2.1 (2026-12-09) changed numbers only, not the ICE or the card list | 11 ICE variants, 2 elites; 9 card illustrations (starters, SPAM, TRACER); 7 Ghostware icons; the run track; Uplink, SAFEHOUSE, Fork and reward screens; craft and signs; 9 interface icons | about 70 |
| **3 — after the freeze** | Card list and bosses settled (FREEZE-001) | 36 reward illustrations (fewer if cards are cut); 2 bosses with key poses; ENV-002…005; title and loading art; cut-ins; Rustler expressions | about 60, plus the extra plates' layers |

The corrected gameplay mockup is approved (MOCKUP-002d, 2026-12-09; `reference/2026-12-09_encounter_mockup_redo_fixed.webp`), so wave 1 can be drawn for that screen. Until each wave lands, Godot shows generated placeholders keyed by the same asset IDs (GODOT-D1-001), so art replaces them without code changes.

## 16. Asset register and completion states

What exists is recorded in `assets/asset_manifest.json` (docs/rules/SOURCE_OF_TRUTH.md, rule 6); no image enters the new project without an entry. Each entry carries:

| Field | Meaning |
|---|---|
| Asset ID | Stable ID from this document |
| Filename / canonical path | Exact repository path |
| Source path | Where the master lives (outside `godot_v2/`) |
| Description | What it depicts and where it appears |
| Master and export dimensions | Source canvas; runtime size |
| Format and alpha | PNG / WebP; alpha required or not |
| Layers | Layer names, including the emissive layer |
| Wave | 1, 2 or 3 |
| Status | not started / in production / review / approved / integrated |
| Provenance | Tool, author, prompt or source, date |
| Licence | Terms under which it can ship |
| Hash | sha256 of the committed file |

An image is not integrated because it was generated. It is reviewed, named, exported at the agreed size, checked for alpha, crop and layer alignment, entered in the manifest, and used by the build.

## 17. Scope boundaries

1. 1920 × 1080 is the layout baseline; the new build's real layout confirms final sizes.
2. Counts come from the kit (until RULES-MODULE-001, then `data/v2/`): 15 ICE, 45 cards, 7 Ghostware, 8 families, 3 types. When the content changes, this document is corrected in the same change.
3. Map art waits for the ported map and takes its Node types from Core Rules §8.3.
4. This document authorizes no change to rules, card or ICE data, Godot scenes, scripts or project settings.

## 18. Ownership protection — mandatory

**Cardinal rule from the designer:** Do not touch anything Claude or Claude Code has made.

For this document and all subsequent PANOPTICON work:
- Never edit, overwrite, delete, rename, move, reformat or refactor Claude / Claude Code files or assets.
- Do not alter Claude-authored implementation or design decisions.
- Work only in newly created, explicitly ChatGPT-owned files or in areas the designer explicitly assigns to ChatGPT.
- If ownership is unclear, stop and ask the designer.
- A request to contribute to the repository is not blanket permission to edit existing files.
- This restriction takes precedence over convenience and over any workflow that would require silently changing Claude-owned files.

*(2026-12-09: the designer assigned this document's update to Claude Code; the rule above is unchanged for every other file.)*

## 19. Retired IDs (2026-12-09)

Kept so earlier references can be traced. Do not reuse these IDs.

| IDs | Was | Why retired |
|---|---|---|
| ICON-RES-002; ICON-MECH-002, -004 … -010; ENC-006, ENC-007; CARD-FRM-003, -005, -007; REW-004, REW-006; UI-010 | RAM; VOID as a mechanic; Cortex damage, Shield, Strength, Bypass, Guard, Fortify, Amplify; ICE strength and shield emblems; Breaker, Program and CAPS frames; Program and CAPS reward emblems; Corporation response panel | Not kit vocabulary (VISUAL-TARGET-001a). VOID is now an ICE class only |
| CARD-FRM-002, -004, -006, -009 | Script, Protocol, Ghostware frames; cost / category / rarity ornaments | One tintable frame (ART-DECISIONS-001 Q3); type icons and family glyphs replace the ornaments |
| CARD-ART-002 | Featured card illustration | One illustration shape for every card |
| ICE-CHR-004 … -006, -010; ICE-EXP-001 … -005; ICE-ANIM-001 … -006 | ICE portrait crops; state paintings; frame sequences | Layers, emissive layers and shaders (§2.2) |
| RUS-CHR-005 | Menu portrait | RUS-CHR-002 serves |
| ENV-006 … -008, ENV-012; ENV-OVR-001 … -003, -006 … -008 | Server room, industrial, cyberspace, credits; painted building, haze, rain, window, puddle and smoke overlays | Plates per §5; weather and light are shaders (§13) |
| ENC-001, ENC-008, ENC-010, ENC-011 | ICE container frame; damage indicator; encounter won / failed emblems | The ICE stand in the scene; damage is live text; BREACHED stamp and run screens serve |
| MAP-002 … -013 | Node-state and Node-type markers, including Training and Bypass | Node types belong to Core Rules §8.3; markers are specified with the ported map (§9) |
| UPL-001, UPL-004, REW-001, REW-008 | Uplink and reward backgrounds; currency accent; completion emblem | ENV-UPL and the reward panels serve; CRED has its icon |
| UI-003, UI-005, UI-009, UI-012, UI-014, UI-015, UI-017; ICON-UI-004, -005 | Compact lockup, header, hand tray, secondary button, notification, confirmation, tab; lock / unlock | Covered by the frames in §11 (buttons are one tinted set); LOCK is a game word with its own icon |
| CORP-001 … -004; BOSS-001 … -005 | Corporate marks and sets; boss sets | No corporate art for now; boss art is in §3.2 |
| VFX-001 … -004, -006 … -012 | Scanline, grain, static, noise tiles; frame sequences | Generated in Godot; effects come from §13 textures |
| MISC-001, -005, -006 | Loading illustrations, achievements, credits | ENV-011 for loading; no achievements in the kit; credits later |

**End of ART-ASSET-001.**
