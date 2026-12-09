# Wave 1 prompt pack — ART-PROMPTS-001 (PROPOSED)

Ready-to-paste prompts for ART-WAVE-1 (ART-ASSET-001 §15), for ChatGPT image generation or Nano Banana. Ludo is not used. Nothing here is approved until the designer approves it.

**Screen reference to attach to every prompt:** `reference/2026-12-09_encounter_mockup_redo_fixed.webp` (MOCKUP-002d). The character sheet in `reference/` is the second reference for anything with a character in it.

## 0. How to work

1. **Order matters.** Do 1 (style sheets) first and approve them. Every later prompt attaches the approved sheets as well as the mockup, which is the only way to stop the Rustler and the ICE drifting between images.
2. **One subject per image.** Never ask for a whole screen. Characters on a flat neutral background, backdrops with no characters, icons and effects as grids.
3. **No text in any image.** No names, numbers, rules text, logos or readable signs. Godot draws all text live.
4. **Keep the old core's words out of prompts** (list in `MOCKUP-ASSETS-001_IMAGE_ASSET_LIST.md` §2a). Use kit v2.1 words only: LOCK, MEANER, PULP, TRACE, VITAE, COVER, CRED, BW, CRACK, CUT, CONCEALED, HARD.
5. **Layers are not something the generators produce.** They return flat images. For the layered assets (ICE-CHR-001 to 003, RUS-CHR-001/003, ENV-001), generate the full figure first, approve it, then either (a) ask for a "parts sheet" (the same figure exploded into separate parts on a flat background; prompt 2c) and cut it in Krita, or (b) cut the approved figure into parts with a segmentation tool. This is hand work for the designer or an artist; Claude Code cannot do it from a flat image reliably. Flag any asset you want to ship flat first (it still animates as one piece).
6. **Name files by the asset ID** (`ice_fortress_master_full.png`, ...) and put masters outside `godot_v2/` (ART-ASSET-001 §2). Runtime copies go to `godot_v2/assets/art/` and the screen picks them up by ID; tell Claude Code which files landed and it re-renders and compares.
7. **Record each file** in `assets/asset_manifest.json`: tool, date, prompt used, reference images, licence. Claude Code fills this in from your message.

**Common preamble.** Paste this at the top of every prompt:

> Style: dystopian, futuristic, gothic cyberpunk megacity at night; black cathedral spires lit from within in red; wet reflective ground, rain, fog. Grounded, painterly-realistic game art, high detail, hard rim lighting, restrained palette of near-black, steel blue, deep red and small cyan, magenta and purple accents. No text, no letters, no numbers, no logos, no watermark, no signature, no corporate branding. Match the attached reference images exactly for design language and finish.

## 1. Style sheets (do these first)

### 1a. Rustler model sheet (RUS-CHR-001/002/003 source)

> [preamble] Character model sheet of one woman, the Rustler, on a flat mid-grey background. Hooded, long black technical coat with red lining, belts and straps, a red-lit cybernetic forearm, a thin silver circuit trace on her cheek. Grounded and human, not a superhero. Four views in one image, same person in every view, evenly lit: full body front, full body three-quarter, full body from behind with the hood up, and a head-and-shoulders portrait, taller than square. Hands visible, neutral relaxed stance. Match the attached character sheet.

### 1b. ICE class model sheets (one image per class)

**FORTRESS:**

> [preamble] Model sheet of one enemy machine, FORTRESS, on a flat mid-grey background. A massive blocky armoured walker, slab plating, a single red visor slit, heavy fists, restrained red threat lighting. Three views, same machine: front, three-quarter, side. Show the head, torso, both arms and both legs clearly separated by panel lines so they can be cut apart later. Match the attached character sheet.

**TUMBLER:**

> [preamble] Model sheet of one enemy machine, TUMBLER, on a flat mid-grey background. A many-legged machine around a central sphere with one cyan optic, wrapped in two or three gyroscope rings, cyan accent lighting. Three views, same machine: front, three-quarter, side. Rings, sphere and legs clearly separate so they can be cut apart later. Match the attached character sheet.

**VOID:**

> [preamble] Model sheet of one enemy, VOID, on a flat mid-grey background. A slender pale synthetic human coming apart into pixel fragments, purple energy veins, a broken halo of circuitry behind it, purple accent lighting. Three views, same figure: front, three-quarter, side. Body, halo and loose fragments clearly separate. Match the attached character sheet.

### 1c. Palette sheet

> A flat design reference image, no scene. Left: six large swatches in a column, each with a small simple symbol beside it and nothing else: PULP red, TRACE magenta, VITAE pale red-white, COVER cyan, CRED gold, BW white. Right: eight swatches in a grid for card-family tints: steel blue, copper, brass, dusk violet, moss green, rust, silver, slate. Every family tint must be clearly different in hue from the six number colours (no red-tinted family that reads as PULP). Dark near-black background, no text.

Tints are then set in the engine by Claude Code from the approved sheet, with contrast checked.

### 1d. UI style sheet

> A flat design reference image, no scene. Dark thin glass panels with exactly one chamfered corner, a thin coloured edge glow, a divider with a small ornament, a hex-shaped slot, a row of step pips, a tracked meter frame with two tick marks. Cyan and steel edge glow on near-black translucent fill. Clean vector-like, crisp edges, no text, no icons, no characters. Match the panels in the attached mockup.

## 2. Characters (wave 1)

### 2a. Rustler, final art

RUS-CHR-001 (full body), RUS-CHR-002 (portrait), RUS-CHR-003 (from behind, over the shoulder). Attach 1a plus the mockup.

> [preamble] Same woman as the attached model sheet, exact same face, coat, red-lit arm and circuit trace. **RUS-CHR-002:** head-and-shoulders portrait, taller than square (3:4), hood up, calm focused expression, flat dark background, rim light from the right. **RUS-CHR-001:** full body, neutral stance, flat mid-grey background. **RUS-CHR-003:** seen from behind, hood up, over-the-shoulder, three-quarter body cut off at the thighs, looking toward the distance, flat mid-grey background, large in frame.

### 2b. ICE class masters (ICE-CHR-001 to 003)

One image per class. Attach the class sheet from 1b plus the mockup.

> [preamble] Same machine as the attached model sheet, full body, standing, three-quarter view facing slightly left, centred, flat mid-grey background, full height in frame with space around it. Match the model sheet exactly. Lighting from the front-left with a hard coloured rim: red for FORTRESS, cyan for TUMBLER, purple for VOID.

### 2c. Emissive and parts sheets

For each approved master:

> Take the attached image exactly and output the same figure with **only the lit parts** (red visor / cyan optic / purple veins / the red-lit arm) glowing, everything else pure black, on a transparent or black background. Same size and position.

> Take the attached image exactly and output a parts sheet: the same figure disassembled into separate parts (head, torso, each arm, each leg, or for TUMBLER the sphere, each ring and each leg; for VOID the body, halo and loose fragments), laid out on a flat mid-grey background with a little overlap at each joint and nothing touching.

Check the emissive image against the master by laying one on the other; if it has drifted, redo it.

## 3. Environment (ENV-001)

No characters. Attach the mockup.

> [preamble] The gothic plaza of the attached mockup with the characters, interface and signs removed: black cathedral spires lit from inside in red, bridges and walkways, flying craft in the far sky, rain, wet reflective plaza ground with puddles, fog. 16:9, low camera, the centre of the frame clear and open. No people, no machines, no text, no signs with writing.

Then, separately, for the layered set (sky, far spires, mid city with the spire tower, bridges, ground with puddles, foreground silhouettes, emissive layer): ask for each as its own image, **sky**, **far spires on a transparent/black background**, and so on, then composite and check they line up. If the generator won't hold alignment, cut the approved plate into layers by hand.

## 4. Card family fallback art (CARD-ART-003)

Seven images, one per family but JUNK. Landscape 7:5, no text.

> [preamble] Abstract, atmospheric landscape illustration for a card family, 7:5, no characters, no text. CORE: a lone terminal glow in rain. GEN: stacked steel crates and a conveyor. CUT: a blade of light slicing through a wall. LONG: a long empty corridor receding into fog. GREED: a hand of coins and cables. RECKLESS: sparks and a cracked wall. RARE: a single bright artefact on a plinth. Palette: near-black with the family's tint as the accent (from the palette sheet).

## 5. Icons (23 encounter icons, ART-ASSET-001 §7)

Generate in four grids of six, 128-pixel cells, one line style, white on black, readable at 16 px. Ask for the grid, then cut it into files.

> A 3 × 2 grid of icons, white line-art on a pure black background, same stroke weight and corner style, centred in equal cells with generous margins, no text. Row 1: a heartbeat line (VITAE), a magenta-style eye-in-a-scope (TRACE), a coin stack (CRED). Row 2: a battery cell (BW), a shard of red energy (PULP), a hex shield (COVER). Simple, geometric, no fine detail.

Remaining grids, same wording: LOCK, HEAT, DRIP, MEANER, HARD, CRACK; CUT, CONCEALED, BURN, RETAIN, TARGET, Ghostware; draw pile, discard pile (not a trash can), deck, log, settings. Colour is applied in Godot from the colour key, so the generator gives white.

## 6. Effect textures (9, ART-ASSET-001 §13)

White on black, tileable where noted, no text.

> A 3 × 3 grid of effect textures on pure black: a bright spark burst; an angular armour shard; a curved slash arc; a tileable hex lattice; a thin shockwave ring; rectangular glitch blocks; a thin rain streak; a soft smoke puff; a strip of abstract data glyphs with no readable words. Clean, high contrast, white only.

Cut into nine files; the hex lattice must tile (check by repeating it).

## 7. Interface frames, card frame, type and family glyphs

**Recommendation (not a decision):** the encounter panels, chips, tracks, buttons and card frame are already drawn exactly in code in `godot_v2/` (chamfer, edge glow, sizes and contrast checked). Image generators cannot hold exact chamfers, 9-slice borders or 2× alignment. I'd keep these in code and use generated art only for the detail inside them: the card frame's ornament, the three type icons and eight family glyphs (grid prompt, as §5, one for each of the eleven), the wordmark and mark. If you want fully painted frames anyway, use the UI style sheet (1d) and ask for each part flat on a plain background, then check 9-slice alignment before accepting.

## 8. Acceptance for each asset

- It matches the mockup's look and the approved sheet when laid next to it.
- No text, logo, watermark or old-core word anywhere in it.
- Right shape and size (portrait taller than square; card art 7:5; icons square) and a clean background.
- The same person or machine as the model sheet.
- Provenance recorded in the manifest.
- Claude Code has re-rendered the encounter screen with it and compared against the mockup.

## 9. Interpretations to confirm

- Parts and emissive sheets by prompt are a best effort; layers may need manual cutting (§0.5).
- The recommendation in §7 to keep interface frames in code departs from ART-ASSET-001 §8 and §11, which list them as image assets.
- Icon prompts name concepts, not final glyph designs; expect two or three rounds per grid.
