# PANOPTICON Image Asset Bible — ART-ASSET-001

**Status:** Production specification / proposed asset plan  
**Scope:** Image assets only for the new Godot build. Excludes fonts, audio, music, shaders, code, animation logic, and other non-image deliverables.  
**Target repository branch:** `core-v2`  
**Document ownership:** This is a new, isolated ChatGPT-authored production document. Existing Claude/Claude Code files are not modified.

## 1. Visual authority

The three user-supplied reference composites in the December 8, 2026 conversation establish the visual direction for this new build:

1. **Branding and card presentation:** PANOPTICON identity, dark futuristic megacity, cinematic rain and reflective surfaces, red/cyan/purple card-family treatments.
2. **Character reference sheet:** Rustler plus three approved ICE class archetypes:
   - **FORTRESS:** massive, heavily armoured, humanoid/mechanical silhouette; dark industrial plating; restrained red optics and threat lighting.
   - **TUMBLER:** agile, articulated, multi-limbed mechanical silhouette; dark metal; cyan optical core and technical lighting.
   - **VOID:** slender, human-like synthetic/holographic silhouette; fragmented/glitching edges; pale metallic body and purple energy.
3. **Gameplay composition:** dark cinematic city environment; Rustler identity panel; large independently presented ICE opponents; compact resource/status bar; hand of framed cards; clear action controls.

These three ICE archetypes are the approved visual reference templates. New ICE should look as though they belong to the same world. Distinguish classes by silhouette, materials, anatomy, lighting and visual behaviour—not colour alone.

**Do not substitute** the earlier 1950s atomic-deco / atompunk console direction. The current approved direction is cinematic, dark, futuristic cyberpunk / corporate dystopia.

The supplied images are composite reference sheets, not production-ready isolated assets. They must not be sliced and treated as final transparent character renders without inspection and approval. The original uploaded reference images have not yet been committed as binary files; this document records their approved visual direction.

## 2. Global technical standards

All dimensions below are **proposed export dimensions**, not Godot engine requirements. Confirm actual on-screen sizes against the new build's layout before final export.

| Standard | Recommendation |
|---|---|
| Target presentation | 1920 × 1080, 16:9 |
| UI scaling | Design for 1080p; validate 1440p and 4K scaling |
| Character / UI cutouts | PNG with alpha |
| Large photographic / painted backgrounds | WebP for runtime; retain lossless master |
| Icons and small transparent elements | PNG; SVG may be considered only where Godot import/render pipeline is explicitly validated |
| Source masters | Layered PSD/Krita/other editable master as agreed with artist; lossless export |
| Colour | Consistent sRGB workflow |
| Naming | lowercase snake_case, stable IDs, no spaces |
| Resolution | Preserve a larger source master; do not upscale a small export and call it a master |
| Safe area | Keep important focal content away from screen edges and UI occlusion zones |
| Variants | Separate files only when the visual difference is meaningful; use Godot tint/shader/state treatment where suitable |

### 2.1 Naming convention

Use `<category>_<subject>_<variant>_<sequence>.<ext>`.

Examples:
- `ice_fortress_idle_master.png`
- `ice_tumbler_portrait.png`
- `ice_void_attack_01.png`
- `bg_city_network_01.webp`
- `icon_resource_bw.png`
- `card_frame_script_common.png`

Every production asset receives a stable ID in the asset register. Filenames must not encode balance values, rules text, or other values likely to change.

## 3. Character artwork — ICE

### 3.1 Approved class archetypes

| Asset ID | Asset | Master canvas | Runtime export | Format / alpha | Initial quantity |
|---|---|---:|---:|---|---:|
| ICE-CHR-001 | Fortress full-body hero render | 2048 × 2048 | 1536 × 1536 | PNG / transparent | 1 |
| ICE-CHR-002 | Tumbler full-body hero render | 2048 × 2048 | 1536 × 1536 | PNG / transparent | 1 |
| ICE-CHR-003 | VOID full-body hero render | 2048 × 2048 | 1536 × 1536 | PNG / transparent | 1 |
| ICE-CHR-004 | Fortress portrait crop | 1536 × 1536 | 1024 × 1024 | PNG / transparent | 1 |
| ICE-CHR-005 | Tumbler portrait crop | 1536 × 1536 | 1024 × 1024 | PNG / transparent | 1 |
| ICE-CHR-006 | VOID portrait crop | 1536 × 1536 | 1024 × 1024 | PNG / transparent | 1 |
| ICE-CHR-007 | Additional standard ICE designs | 2048 × 2048 | 1536 × 1536 | PNG / transparent | Per approved ICE roster |
| ICE-CHR-008 | Elite / variant ICE designs | 2048 × 2048 | 1536 × 1536 | PNG / transparent | As required |
| ICE-CHR-009 | Boss ICE hero render | 3072 × 3072 | 2048 × 2048 | PNG / transparent | Per boss |
| ICE-CHR-010 | Boss / elite portrait | 2048 × 2048 | 1024–1536 square | PNG / transparent | Per boss / elite |

**Composition rules:** Full-body character should be isolated, recognisable at reduced scale, and framed consistently. Leave breathing room around appendages, weapons, cables, energy effects and silhouettes. Do not bake a city background into the isolated character master. Deliver a separate portrait crop where the UI needs a close-up.

### 3.2 ICE expression / state variants

| Asset ID family | State | Suggested canvas | Format | Quantity |
|---|---|---:|---|---:|
| ICE-EXP-001 | Idle / neutral | 1536 × 1536 | PNG / alpha | Per featured ICE |
| ICE-EXP-002 | Alert / targeting | 1536 × 1536 | PNG / alpha | Select ICE |
| ICE-EXP-003 | Attack wind-up / attack | 1536 × 1536 | PNG / alpha | Select ICE |
| ICE-EXP-004 | Damage reaction | 1536 × 1536 | PNG / alpha | Select ICE |
| ICE-EXP-005 | Defeat / shutdown | 1536 × 1536 | PNG / alpha | Select ICE |
| ICE-EXP-006 | Special activation / boss reveal | 1536–2048 square | PNG / alpha | Bosses and special ICE |

These are separate illustration states only when required. Do not automatically commission five full paintings for every ICE. For many characters, a single approved portrait plus procedural screen effects and a small number of key poses will be sufficient.

### 3.3 ICE animation frame artwork

| Asset ID family | Animation | Frame canvas | Frames (initial target) | Format |
|---|---|---:|---:|---|
| ICE-ANIM-001 | Idle loop | 768 × 768 | 4–8 | PNG sequence |
| ICE-ANIM-002 | Activation | 768 × 768 | 6–12 | PNG sequence |
| ICE-ANIM-003 | Attack | 768 × 768 | 6–12 | PNG sequence |
| ICE-ANIM-004 | Damage | 768 × 768 | 4–8 | PNG sequence |
| ICE-ANIM-005 | Defeat | 768 × 768 | 8–12 | PNG sequence |
| ICE-ANIM-006 | Glitch / phase shift | 768 × 768 | 6–12 | PNG sequence |

Frame counts are planning estimates. Keep each frame's canvas and character registration consistent. Prefer separate frames during production; sprite sheets can be assembled after frame dimensions and playback order are approved. Do not bake timing or gameplay state into artwork.

## 4. Rustler character artwork

| Asset ID | Asset | Master canvas | Runtime export | Format |
|---|---|---:|---:|---|
| RUS-CHR-001 | Primary Rustler full-body render | 2048 × 2048 | 1536 × 1536 | PNG / alpha |
| RUS-CHR-002 | Rustler portrait | 1536 × 1536 | 1024 × 1024 | PNG / alpha |
| RUS-CHR-003 | Rustler gameplay side / over-shoulder pose | 2048 × 2048 | 1536 × 1536 | PNG / alpha |
| RUS-CHR-004 | Alternate Rustler appearance(s) | 2048 × 2048 | 1536 × 1536 | PNG / alpha |
| RUS-CHR-005 | Rustler profile / menu portrait | 1536 × 1536 | 768 × 768 | PNG / alpha |

The supplied hooded Rustler is the initial visual reference: practical dark technical clothing, red rim lighting, grounded human proportions, and a readable face. Additional Rustler designs must remain consistent with the same setting.

## 5. Environments and backgrounds

Use separate environment plates and foreground layers so the Godot scene can compose the view and place characters independently.

| Asset ID | Asset | Dimensions | Format | Initial quantity |
|---|---|---:|---|---:|
| ENV-001 | Primary corporate megacity gameplay plate | 3840 × 2160 master; 1920 × 1080 export | WebP | 1 |
| ENV-002 | Alternate city district gameplay plates | 3840 × 2160 master | WebP | 2–4 |
| ENV-003 | Rooftop / elevated city environment | 3840 × 2160 | WebP | 1–2 |
| ENV-004 | Street-level city environment | 3840 × 2160 | WebP | 1–2 |
| ENV-005 | Interior corporate office | 3840 × 2160 | WebP | 1–2 |
| ENV-006 | Server room / data centre | 3840 × 2160 | WebP | 1–2 |
| ENV-007 | Industrial / infrastructure interior | 3840 × 2160 | WebP | 1–2 |
| ENV-008 | Network / cyberspace environment | 3840 × 2160 | WebP | 1 |
| ENV-009 | Map / network overview background | 3840 × 2160 | WebP | 1 |
| ENV-010 | Main menu cinematic background | 3840 × 2160 | WebP | 1 |
| ENV-011 | Loading screen backgrounds | 3840 × 2160 | WebP | 3–5 |
| ENV-012 | Credits background | 3840 × 2160 | WebP | 1 |

### 5.1 Independent environment overlays

| Asset ID family | Asset | Dimensions | Format |
|---|---|---:|---|
| ENV-OVR-001 | Foreground building silhouettes | 1920 × 1080 | PNG / alpha |
| ENV-OVR-002 | Distant atmospheric haze | 1920 × 1080 | PNG / alpha |
| ENV-OVR-003 | Rain / weather overlay plate | 1920 × 1080 | PNG / alpha or tiled texture |
| ENV-OVR-004 | Distant aircraft / traffic silhouettes | 1024 × 512 per element | PNG / alpha |
| ENV-OVR-005 | Corporate hologram / signage | 1024 × 1024 per element | PNG / alpha |
| ENV-OVR-006 | Windows / building light accents | 1024 × 1024 per tile | PNG / alpha |
| ENV-OVR-007 | Ground reflection / puddle detail | 1920 × 512 | PNG / alpha |
| ENV-OVR-008 | Atmospheric smoke / steam elements | 512 × 512 | PNG / alpha |

These overlays are optional image assets. Rain, haze, scanlines, flicker, parallax and reflections may be better handled by Godot shaders or particles; do not commission static images for effects that should move.

## 6. Card artwork and card presentation

### 6.1 Card illustration

| Asset ID | Asset | Master canvas | Runtime crop | Format |
|---|---|---:|---:|---|
| CARD-ART-001 | Individual card illustration | 1536 × 2048 | 768 × 1024 | WebP or PNG |
| CARD-ART-002 | Featured / special card illustration | 2048 × 2732 | 768 × 1024 | PNG / WebP |
| CARD-ART-003 | Card category illustration / fallback | 1024 × 1024 | 512 × 512 | PNG / WebP |

Quantity: one illustration per card that requires unique art; the exact total is determined by the approved card database. Do not infer or invent card mechanics from artwork. Card text, costs, rarity labels and rules remain live text/data, not baked into the illustration.

### 6.2 Reusable card frames and UI layers

| Asset ID | Asset | Dimensions | Format | Quantity |
|---|---|---:|---|---:|
| CARD-FRM-001 | Standard card frame | 768 × 1024 | PNG / alpha | 1 |
| CARD-FRM-002 | Script frame | 768 × 1024 | PNG / alpha | 1 |
| CARD-FRM-003 | Breaker frame | 768 × 1024 | PNG / alpha | 1 |
| CARD-FRM-004 | Protocol frame | 768 × 1024 | PNG / alpha | 1 |
| CARD-FRM-005 | Program frame | 768 × 1024 | PNG / alpha | 1 |
| CARD-FRM-006 | Ghostware frame | 768 × 1024 | PNG / alpha | 1 |
| CARD-FRM-007 | CAPS frame | 768 × 1024 | PNG / alpha | 1 |
| CARD-FRM-008 | Card back | 768 × 1024 | PNG | 1–2 |
| CARD-FRM-009 | Cost / category / rarity ornaments | 256 × 256 each | PNG / alpha | As needed |
| CARD-FRM-010 | Card hover / selected border | 768 × 1024 | PNG / alpha | 1–2 |
| CARD-FRM-011 | Card disabled / unavailable overlay | 768 × 1024 | PNG / alpha | 1 |
| CARD-FRM-012 | Card reward reveal ornament | 768 × 1024 | PNG / alpha | 1 |

The supplied examples establish strong, angular, luminous frames with dark central art windows and distinct red, cyan and purple family treatments. The exact mapping of each card family to a colour must follow the approved card taxonomy; do not infer a new mechanical taxonomy from the composite alone.

## 7. Resource, mechanic and status icons

All icons should share one coherent icon family: high-contrast, simple silhouette, metallic / luminous treatment, legible at small sizes. Provide a 512 × 512 master and a 128 × 128 runtime export unless otherwise noted.

| Asset ID | Icon |
|---|---|
| ICON-RES-001 | BW |
| ICON-RES-002 | RAM |
| ICON-RES-003 | CRED |
| ICON-RES-004 | VITAE |
| ICON-MECH-001 | PULP |
| ICON-MECH-002 | VOID |
| ICON-MECH-003 | TRACE |
| ICON-MECH-004 | Cortex damage |
| ICON-MECH-005 | Shield / protection |
| ICON-MECH-006 | Strength |
| ICON-MECH-007 | Bypass |
| ICON-MECH-008 | Guard |
| ICON-MECH-009 | Fortify |
| ICON-MECH-010 | Amplify |
| ICON-MECH-011 | Uplink |
| ICON-UI-001 | Warning |
| ICON-UI-002 | Success |
| ICON-UI-003 | Failure |
| ICON-UI-004 | Lock |
| ICON-UI-005 | Unlock |
| ICON-UI-006 | Settings |
| ICON-UI-007 | Information |
| ICON-UI-008 | Back |
| ICON-UI-009 | Close |
| ICON-UI-010 | Confirm |
| ICON-UI-011 | Next / continue |
| ICON-UI-012 | Pause |

For key stateful icons, supply normal and active/illuminated versions only where a shader or tint is insufficient. Disabled states should generally be shader/tint treatments, not duplicate art.

## 8. Encounter and ICE mechanical visuals

| Asset ID | Asset | Dimensions | Format |
|---|---|---:|---|
| ENC-001 | ICE node / encounter container frame | 1024 × 1024 | PNG / alpha |
| ENC-002 | ICE target / selection reticle | 512 × 512 | PNG / alpha |
| ENC-003 | Subroutine icon master | 512 × 512 | PNG / alpha |
| ENC-004 | Subroutine active indicator | 256 × 256 | PNG / alpha |
| ENC-005 | Subroutine disabled / cut indicator | 256 × 256 | PNG / alpha |
| ENC-006 | ICE strength emblem | 256 × 256 | PNG / alpha |
| ENC-007 | Shield / protection emblem | 256 × 256 | PNG / alpha |
| ENC-008 | Damage indicator | 256 × 256 | PNG / alpha |
| ENC-009 | Breach / lock-break emblem | 512 × 512 | PNG / alpha |
| ENC-010 | Encounter completion emblem | 512 × 512 | PNG / alpha |
| ENC-011 | Encounter failure emblem | 512 × 512 | PNG / alpha |
| ENC-012 | TRACE meter frame | 2048 × 512 | PNG / alpha |
| ENC-013 | TRACE meter fill / segment | 2048 × 512 | PNG / alpha |
| ENC-014 | TRACE warning / threshold accent | 2048 × 512 | PNG / alpha |

Subroutine icons are per distinct subroutine type in the approved data. The table does not define the mechanics or number of subroutines. Keep numeric strength, trace values, names and rules text as Godot-rendered text/data.

## 9. Map, network and progression

| Asset ID | Asset | Dimensions | Format |
|---|---|---:|---|
| MAP-001 | Map / network background | 3840 × 2160 master | WebP |
| MAP-002 | Standard node | 512 × 512 | PNG / alpha |
| MAP-003 | Active node | 512 × 512 | PNG / alpha |
| MAP-004 | Completed node | 512 × 512 | PNG / alpha |
| MAP-005 | Locked node | 512 × 512 | PNG / alpha |
| MAP-006 | Elite encounter node | 512 × 512 | PNG / alpha |
| MAP-007 | Boss node | 768 × 768 | PNG / alpha |
| MAP-008 | Training node | 512 × 512 | PNG / alpha |
| MAP-009 | Uplink node | 512 × 512 | PNG / alpha |
| MAP-010 | Bypass node | 512 × 512 | PNG / alpha |
| MAP-011 | Route connector | 1024 × 256 | PNG / alpha |
| MAP-012 | Active route glow | 1024 × 256 | PNG / alpha |
| MAP-013 | Destination / node-type emblem | 512 × 512 | PNG / alpha |

Node states should remain visually legible without relying solely on colour. Connections, labels, and map topology should be composed by Godot rather than baked into the background.

## 10. Uplink, rewards and acquisition screens

| Asset ID | Asset | Dimensions | Format |
|---|---|---:|---|
| UPL-001 | Uplink environment background | 3840 × 2160 master | WebP |
| UPL-002 | Uplink terminal / focal artwork | 1536 × 1536 | PNG / alpha |
| UPL-003 | Purchase confirmation emblem | 512 × 512 | PNG / alpha |
| UPL-004 | Currency / transaction accent | 256 × 256 | PNG / alpha |
| REW-001 | Reward screen background | 3840 × 2160 master | WebP |
| REW-002 | Script reward emblem | 512 × 512 | PNG / alpha |
| REW-003 | Protocol reward emblem | 512 × 512 | PNG / alpha |
| REW-004 | Program reward emblem | 512 × 512 | PNG / alpha |
| REW-005 | Ghostware reward emblem | 512 × 512 | PNG / alpha |
| REW-006 | CAPS reward emblem | 512 × 512 | PNG / alpha |
| REW-007 | Reward selection highlight | 768 × 1024 | PNG / alpha |
| REW-008 | Reward completion emblem | 512 × 512 | PNG / alpha |

## 11. Menus, navigation and interface artwork

| Asset ID | Asset | Dimensions | Format |
|---|---|---:|---|
| UI-001 | Main menu background | 3840 × 2160 master | WebP |
| UI-002 | PANOPTICON logo master | 2048 × 1024 | PNG / alpha |
| UI-003 | Logo compact / header lockup | 1024 × 512 | PNG / alpha |
| UI-004 | Brand mark / emblem | 1024 × 1024 | PNG / alpha |
| UI-005 | Gameplay header treatment | 1920 × 256 | PNG / alpha |
| UI-006 | Resource bar frame | 1920 × 256 | PNG / alpha |
| UI-007 | Player profile panel | 1024 × 1536 | PNG / alpha |
| UI-008 | ICE name / status panel | 1024 × 512 | PNG / alpha |
| UI-009 | Card hand backing / tray | 1920 × 512 | PNG / alpha |
| UI-010 | Corporation response panel | 1024 × 768 | PNG / alpha |
| UI-011 | Action button frame | 768 × 192 | PNG / alpha |
| UI-012 | Secondary button frame | 768 × 192 | PNG / alpha |
| UI-013 | Tooltip panel | 1024 × 512 | PNG / alpha |
| UI-014 | Notification panel | 1536 × 384 | PNG / alpha |
| UI-015 | Confirmation panel | 1536 × 1024 | PNG / alpha |
| UI-016 | Pause / settings panel | 1536 × 1024 | PNG / alpha |
| UI-017 | Tab / category treatment | 768 × 192 | PNG / alpha |
| UI-018 | Cursor / pointer artwork | 128 × 128 | PNG / alpha |

Keep all labels, button text, numbers, card names and rules text as live Godot text. These are artwork frames and treatments only. Do not bake text into reusable UI components.

## 12. Corporate identity and boss-specific image sets

| Asset ID family | Asset | Dimensions | Format | Quantity |
|---|---|---:|---|---:|
| CORP-001 | Corporate logo / emblem | 1024 × 1024 | PNG / alpha | Per corporation |
| CORP-002 | Corporate wordmark | 2048 × 1024 | PNG / alpha | Per corporation |
| CORP-003 | Corporate signage / hologram | 1024 × 1024 | PNG / alpha | Per corporation |
| CORP-004 | Corporate promotional artwork | 2048 × 2048 | WebP / PNG | Per corporation |
| BOSS-001 | Boss portrait | 2048 × 2048 | PNG / alpha | Per boss |
| BOSS-002 | Boss full-body render | 3072 × 3072 | PNG / alpha | Per boss |
| BOSS-003 | Boss reveal / activation artwork | 1920 × 1080 | PNG / WebP | Per boss |
| BOSS-004 | Boss defeat / resolution artwork | 1920 × 1080 | PNG / WebP | Per boss |
| BOSS-005 | Boss-specific attack / environmental effect | 1024 × 1024 | PNG / alpha | As required |

## 13. Visual effects and overlay textures

Some visual effects should be implemented with shaders, particles or animation logic. The following are image inputs only where custom artwork is justified.

| Asset ID | Asset | Dimensions | Format |
|---|---|---:|---|
| VFX-001 | CRT scanline tile | 512 × 512 | PNG |
| VFX-002 | Film grain tile | 512 × 512 | PNG |
| VFX-003 | Static / interference tile | 512 × 512 | PNG |
| VFX-004 | Digital noise tile | 512 × 512 | PNG |
| VFX-005 | Glitch fragments | 512 × 512 | PNG / alpha |
| VFX-006 | Electrical discharge sequence | 512 × 512 per frame | PNG sequence |
| VFX-007 | Holographic ring / reticle | 1024 × 1024 | PNG / alpha |
| VFX-008 | Energy shield impact | 1024 × 1024 per frame | PNG sequence |
| VFX-009 | Card play / activation burst | 1024 × 1024 per frame | PNG sequence |
| VFX-010 | Breach / lock-break burst | 1920 × 1080 per frame | PNG sequence |
| VFX-011 | Warning / screen flash plate | 1920 × 1080 | PNG / alpha |
| VFX-012 | Digital distortion transition | 1920 × 1080 per frame | PNG sequence |
| VFX-013 | Smoke / steam element | 512 × 512 per frame | PNG sequence |
| VFX-014 | Rain / droplet texture | 512 × 512 | PNG |

## 14. Loading, tutorial and miscellaneous images

| Asset ID | Asset | Dimensions | Format | Quantity |
|---|---|---:|---|---:|
| MISC-001 | Loading screen illustration | 3840 × 2160 master | WebP | 3–5 |
| MISC-002 | Tutorial illustration | 2048 × 2048 | PNG / WebP | As needed |
| MISC-003 | Run completion illustration | 1920 × 1080 | WebP | 1 |
| MISC-004 | Run failure illustration | 1920 × 1080 | WebP | 1 |
| MISC-005 | Achievement emblem | 512 × 512 | PNG / alpha | Per achievement |
| MISC-006 | Credits illustration / background | 3840 × 2160 master | WebP | 1 |

## 15. Production priorities

Priorities indicate sequencing, not permission to bypass review.

| Priority | Deliverables |
|---|---|
| P0 — Visual foundation | Confirm visual reference sheet; approve one isolated Fortress, Tumbler and VOID master; approve one Rustler master; approve one gameplay background; approve one card frame family sample |
| P1 — Functional gameplay kit | Three ICE class exports; Rustler portrait; gameplay background; resource/mechanic icons; card frame components; encounter status and subroutine icons; basic map node set |
| P2 — Screen coverage | Menu, map, Uplink, reward, corporate and loading backgrounds; remaining UI frames; additional ICE roster |
| P3 — Motion and polish | ICE state illustrations and frame sequences; VFX sequences; alternate environments; additional boss and corporation artwork |

## 16. Asset register and completion states

Every production image must have a register entry with these fields:

| Field | Meaning |
|---|---|
| Asset ID | Stable unique identifier |
| Filename | Exact repository filename |
| Category | ICE, Rustler, environment, card, icon, UI, map, VFX, corporate, boss, miscellaneous |
| Description | What the image depicts and where it appears |
| Master dimensions | Editable/source canvas dimensions |
| Export dimensions | Intended runtime dimensions |
| Aspect ratio | Width:height |
| Format | PNG, WebP, or approved alternative |
| Alpha | Required / not required |
| Quantity | Count or per-roster dependency |
| Variants / frames | State and sequence requirements |
| Priority | P0–P3 |
| Status | Not started / in production / review / approved / integrated |
| Source / owner | Artist or generation source and ownership |
| Notes | Crop, safe area, composition, license, technical constraints |

No asset is considered integrated merely because an image has been generated. It must be reviewed, named, exported at the agreed dimensions, checked for alpha/crop, and referenced by the new Godot build.

## 17. Scope boundaries and open production checks

1. The 1920 × 1080 composition is a planning baseline. The new build's actual viewport and UI layout must determine final display dimensions.
2. The exact ICE roster, card-art count, subroutine icon count, corporation count, boss count and achievement count must come from their authoritative design/data sources. This document does not invent those totals.
3. The reference composites supplied in the December 8, 2026 conversation are approved visual references, but have not yet been added as binary files to the repository. Preserve them in the user's source-art library and add approved reference files in a separately authorized asset-only commit when available.
4. Do not copy, modify, rename or replace existing Claude / Claude Code assets or implementation. New art must be created in a clearly designated new-build asset location after ownership and destination are confirmed.
5. This document is an image-production specification. It does not authorize changes to game rules, card data, ICE data, Godot scenes, scripts, project settings, existing UI implementation or any Claude-owned design/handoff/log document.

## 18. Ownership protection — mandatory

**Cardinal rule from the designer:** Do not touch anything Claude or Claude Code has made.

For this document and all subsequent PANOPTICON work:
- Never edit, overwrite, delete, rename, move, reformat or refactor Claude / Claude Code files or assets.
- Do not alter Claude-authored implementation or design decisions.
- Work only in newly created, explicitly ChatGPT-owned files or in areas the designer explicitly assigns to ChatGPT.
- If ownership is unclear, stop and ask the designer.
- A request to contribute to the repository is not blanket permission to edit existing files.
- This restriction takes precedence over convenience and over any workflow that would require silently changing Claude-owned files.

**End of ART-ASSET-001.**
