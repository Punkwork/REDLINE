# Architecture V2 painted asset manifest (VAS-ASSET-001)

Parts for the VAS-001 encounter screen, per [`docs/architecture-v2/VAS-001_ASSET_SPEC.md`](../../../docs/architecture-v2/VAS-001_ASSET_SPEC.md). Generated images are not editable sources. Nine-slice margins are in this file's pixels (L/T/R/B). Approval: only the designer approves the final look (ARCH-V2-003); "accepted" in chat (2026-11-26) means the part passed the spec checks and is in use, not that the look is final.

| File | Size | Nine-slice | Source / provenance | SHA-256 (12) | State |
|---|---|---|---|---|---|
| `chassis/V2_AD_PLATE_HALCYON.png` | 2148 × 659 | 140/80/760/80 | ChatGPT (§6c-7), trimmed; blank left side stretches | 668161af6359 | PROPOSED |
| `chassis/V2_ENCLOSURE_BACK.png` | 1254 × 1254 | tile | ChatGPT (§6b-2) | 455ebf0538eb | PROPOSED |
| `chassis/V2_ENCLOSURE_FRAME.png` | 1971 × 798 | 120/120/120/120 | ChatGPT (designer prompt, VAS-ASSET-001 §6b-1) | 674802666177 | PROPOSED |
| `chassis/V2_HEADER_BAR.png` | 1553 × 95 | 80/20/80/20 | ChatGPT (§6c-1), trimmed; half 2× size, uneven middle (mostly covered by plaques) — engine fills middle from cleanest stretch | 6a5b449c4b5e | PROPOSED |
| `chassis/V2_LOGO_PLATE.png` | 2140 × 634 | 560/80/260/80 | ChatGPT (§6c-2), trimmed; taller than spec (middle stretches) | c374ded6de08 | PROPOSED |
| `ice/V2_ICE_WINDOW.png` | 1619 × 971 | 96/96/96/96 | ChatGPT (§6b-3) | 0ed97934af15 | PROPOSED |
| `ice/V2_KEY_BED.png` | 2138 × 506 | 60/60/60/60 | ChatGPT (§6b-12), trimmed; wider than spec (stretches); inset shadow added in engine | 4d33816e13f3 | PROPOSED |
| `ice/V2_MEDALLION_FORTRESS.png` | 1212 × 1214 | — | ChatGPT (§6b-8), trimmed | afb8f586fd48 | PROPOSED |
| `ice/V2_MEDALLION_STR.png` | 1212 × 1214 | — | Claude Code: FORTRESS rim + dark enamel face (ChatGPT STR rim did not match) | 2cf9cf5f7b4d | PROPOSED |
| `ice/V2_MEDALLION_TUMBLER.png` | 1212 × 1214 | — | Claude Code: FORTRESS rim + teal face + drawn combination-dial icon (designer chose dial 2026-11-26) | 15ae92ac4f15 | PROPOSED |
| `ice/V2_MEDALLION_VOID.png` | 1212 × 1214 | — | Claude Code: FORTRESS rim + violet face + drawn surveillance-lens icon (designer 2026-11-26) | 329b7afc8874 | PROPOSED |
| `ice/V2_NAMEPLATE.png` | 2125 × 418 | 200/80/200/80 | ChatGPT (§6b-6), transparent padding trimmed | 17359fe5f8b1 | PROPOSED |
| `ice/V2_PORTRAIT_FRAME.png` | 1254 × 1254 | 80/80/80/80 | ChatGPT (§6b-5) | d5ec93a15771 | PROPOSED |
| `ice/V2_STATUS_STRIP.png` | 1603 × 90 | 90/20/50/20 | ChatGPT (§6b-11), trimmed | b5531f17f49f | PROPOSED |
| `controls/V2_ALARM_HOUSING.png` | 2081 × 733 | 130/80/130/80 | ChatGPT (§6c-6), trimmed | f6b0fa6062d8 | PROPOSED |
| `controls/V2_FLIP_COUNTER.png` | 1512 × 934 | — | ChatGPT (§6c-3), trimmed | 05ccfa69184f | PROPOSED |
| `controls/V2_GAUGE_HOUSING.png` | 2157 × 695 | 130/80/130/80 | ChatGPT (§6c-5), trimmed | 508503d43498 | PROPOSED |
| `controls/V2_GLASS_PLAQUE.png` | 2152 × 536 | 140/60/140/60 | ChatGPT (§6c-4), trimmed | 9d424822e51e | PROPOSED |
| `controls/V2_RAIL_ARROW.png` | 813 × 1078 | — | ChatGPT (§6b-16), trimmed | 1ee9bcdfeaa4 | PROPOSED |
| `controls/V2_RAIL_CAPSULE.png` | 2150 × 332 | 170/40/170/40 | ChatGPT (§6b-14), trimmed; longer than spec (round ends stretch) | 70e72938e39b | PROPOSED |
| `controls/V2_RAIL_HOUSING.png` | 1545 × 85 | 260/20/260/20 | ChatGPT (§6b-13), trimmed; below 2× size (sharp at 1600×1000, soft at 4K) — upscale/regenerate later | 45ea00a91fe4 | PROPOSED |
| `crt/V2_CRT_GLASS.png` | 1448 × 1086 | — | ChatGPT (§6c-10); centre fully transparent overlay | ed89e5dd21e9 | PROPOSED |
| `crt/V2_CRT_LARGE.png` | 1415 × 1112 | — | ChatGPT (§6c-9); screen transparent | f9a3c33bf1a8 | PROPOSED |
| `crt/V2_CRT_SMALL.png` | 1535 × 990 | — | ChatGPT (§6c-8), trimmed; screen transparent, dark inner shadow | 735d83e5d0d7 | PROPOSED |
| `controls/V2_METER_RACK.png` | 1334 × 1161 | — | ChatGPT (§6c-11), trimmed | e2825186225b | PROPOSED |
| `controls/V2_METER_ROW.png` | 2145 × 367 | 100/30/330/30 | ChatGPT (§6c-12, icon-first prompt), trimmed; baked 11-segment dividers removed by Claude Code so the engine draws per-meter segment counts | 322da8ebf468 | PROPOSED |
| `controls/V2_NOTE_CARD.png` | 1823 × 799 | — | ChatGPT (§6c-13), trimmed; blank paper for stamped effect icons | 3d9e45d9ed17 | PROPOSED |
| `controls/V2_TRAY.png` | 2159 × 617 | 140/120/140/150 | ChatGPT (§6d-1), trimmed; plain felt bed, brass lip and end caps | eccb431519ae | PROPOSED |
| `controls/V2_COUNTER_STACK.png` | 1036 × 1303 | — | ChatGPT (§6d-2, icon-first prompt), trimmed; three rows of icon socket + number window | 78be5faea35b | PROPOSED |
| `icons/V2_ICON_DECK_LIGHT.png` | 128 × 128 | — | Claude Code: flat ivory stack of three cards with HuCard contact ticks; designer approved 2026-11-26 | 89e2537895f5 | APPROVED (icon design) |
| `icons/V2_ICON_DISCARD_LIGHT.png` | 128 × 128 | — | Claude Code: flat ivory card dropping into a tray; designer approved 2026-11-26 | b18e60fdec0a | APPROVED (icon design) |
| `icons/V2_ICON_BURNED_LIGHT.png` | 128 × 128 | — | Claude Code: flat ivory card with top-right corner burned away and flames along the edge; designer approved 2026-11-26 | 033fe1d51341 | APPROVED (icon design) |
| `chassis/V2_CHASSIS_TILE.png` | 1254 × 1254 | tile | ChatGPT (§6d-6); seamless (seams checked) | d2637555254d | PROPOSED |
| `controls/V2_PIPE_V.png` | 112 × 664 | tile (vertical) | ChatGPT (§6d-7); trimmed, re-cut to a repeating section and cross-faded by Claude Code (original top/bottom did not match) | 2d49842742af | PROPOSED |
| `controls/V2_PIPE_JOINT.png` | 704 × 702 | — | ChatGPT (§6d-8), trimmed | a3f528595924 | PROPOSED |

| `controls/V2_GLASS_PLAQUE_HALF.png` | 1724 × 576 | 230/120/230/120 | ChatGPT (§6e-1), trimmed; 3:1 (asked 2:1), drawn as a nine-slice at 126 × 63 | f290bf2b7f5a | PROPOSED |
| `controls/V2_GAUGE_HOUSING_HALF.png` | 1515 × 944 | — | ChatGPT (§6e-2), trimmed; ten empty cells baked into the trough (the game lights them, 2 TRACE each) | c2331a365544 | PROPOSED |
| `controls/V2_SLOT_RACK.png` | 2186 × 410 | 440/80/150/80 | ChatGPT (§6e-3), trimmed; 5.3:1 (asked 3:1), nine-sliced at 219 × 68 so the icon socket keeps its shape; sockets end up about 37 × 41 px | b2c7c613ec96 | PROPOSED |
| `controls/V2_CAP_SOCKET.png` | 1089 × 1226 | — | ChatGPT (§6e-4), trimmed | b59b44bb9a87 | PROPOSED |
| `controls/V2_PROTOCOL_SOCKET.png` | 1154 × 1266 | — | ChatGPT (§6e-5), trimmed | 39da937ab3bc | PROPOSED |
| `icons/V2_ICON_CAPS_LIGHT.png` | 256 × 256 | — | ChatGPT (§6e-6), trimmed, squared and downscaled | af418f9191ce | PROPOSED |
| `icons/V2_ICON_PROTOCOL_LIGHT.png` | 256 × 256 | — | ChatGPT (§6e-7), trimmed, squared and downscaled | 29551c4ab274 | PROPOSED |
| `chassis/V2_EYE.png` | 1200 × 1202 | — | ChatGPT (§6f-1), trimmed; white iris tinted green → red by the game; red pupil dot drawn by the game, pulsing (designer 2026-11-26 21:17) | eed34985167a | PROPOSED |
| `controls/V2_GHOST_REEL.png` | 1394 × 1032 | — | ChatGPT (§6f-2), trimmed; window x 20–62% y 20–79%, arrow buttons x 70–88% | 2a05616c9963 | PROPOSED |
| `controls/V2_SPEAKER_GRILLE.png` | 1736 × 840 | — | ChatGPT (§6f-3), trimmed; used twice | cf390da64e0d | PROPOSED |
Conversation 1 (§6b) complete. Conversation 2 (§6c) complete (13 parts). Conversation 3 (§6d) complete. All three conversations done; conversation 4 (§6e, header slots; §6f, eye, reel, grille) delivered 2026-11-26; parts dropped in favour of engine states or icon-first design are noted in the spec.

## Revised ICE avatars (ARCH-V2-003p, 2026-11-26)

`avatars/<ICE_ID>_<cheery|wary|lethal>.png`: the designer's revised ChatGPT avatars (source folder on the designer's PC, `PANOPTICON art`), downscaled to 576 px with Lanczos, transparent backgrounds. The 11 HALCYON ICE in `ice.gd`; 30 files (TERMS_OF_SERVICE wary and HOUSE_CALL cheery/wary missing in the source; added by HALCYON-AVATAR-001, below). Older `assets/concept/mascots/` art is the fallback.

`ice/V2_SPEECH_BUBBLE.png`: the source's "Blank cream comic speech bubble" (tail lower left), trimmed and downscaled to 640 px.

## LOYALTY PROGRAM avatars (LOYALTY-AVATAR-001, designer 2026-11-29)

The designer's three mood avatars for LOYALTY PROGRAM (HALCYON Tier 2 TUMBLER): "add loyalty program ICE images to the build". Three transparent WebP attachments (1254 × 1254, 1024 × 1024), already square, downscaled to 576 px with Lanczos. Mood assignment by expression (interpretation to confirm). Found by ICE id; no rules change.

| File | Size | ICE | Source | SHA-256 (12) | Status |
|---|---|---|---|---|---|
| `avatars/LOYALTY_PROGRAM_cheery.png` | 576 × 576 | LOYALTY PROGRAM | designer art, chat attachment (grinning, holding a star coin), source SHA-256 c146e412985b, square, Lanczos | 122ee928bca6 | PROVIDED BY THE DESIGNER |
| `avatars/LOYALTY_PROGRAM_wary.png` | 576 × 576 | LOYALTY PROGRAM | designer art, chat attachment (frowning, pointing, a tear), source SHA-256 ce936ab8723c, square, Lanczos | ed03621dc25e | PROVIDED BY THE DESIGNER |
| `avatars/LOYALTY_PROGRAM_lethal.png` | 576 × 576 | LOYALTY PROGRAM | designer art, chat attachment (red-screen TV head, holding the coin out), source SHA-256 1f0c9b975136, square, Lanczos | faeeef5103d4 | PROVIDED BY THE DESIGNER |

## Boss avatars (BOSS-AVATAR-001, designer 2026-11-29)

The designer's avatars for HALCYON's mini-boss and Central Node ICE, replacing the placeholders. "As these are bosses, they are all in LETHAL mode", so `cheery`, `wary` and `lethal` are the same image (byte-identical copies). Sources: four transparent WebP attachments in the Claude Code session of 2026-11-29 (1312 × 1199, THE HEARTH 1254 × 1254), padded to a square at the bottom-left like the other avatars and downscaled to 576 px with Lanczos. SMART SPEAKER, THERMOSTAT and THE HEARTH (ICE Corp 1 §7) are not in the engine yet; their avatars are found by ICE id once they are.

| File | Size | ICE | Source | SHA-256 (12) | Status |
|---|---|---|---|---|---|
| `avatars/THERMOSTAT_{cheery,wary,lethal}.png` | 576 × 576 | THERMOSTAT | designer art, chat attachment 1, source SHA-256 396ad7ea09d0, padded bottom-left to square, Lanczos | 73ce6f5bc0c9 | PROVIDED BY THE DESIGNER |
| `avatars/MEMORY_LANE_{cheery,wary,lethal}.png` | 576 × 576 | MEMORY LANE | designer art, chat attachment 2, source SHA-256 0a5273a194af, padded bottom-left to square, Lanczos | b7a30692f571 | PROVIDED BY THE DESIGNER |
| `avatars/SMART_SPEAKER_{cheery,wary,lethal}.png` | 576 × 576 | SMART SPEAKER | designer art, chat attachment 3, source SHA-256 0568ddc15768, padded bottom-left to square, Lanczos | b3cb17cc82e6 | PROVIDED BY THE DESIGNER |
| `avatars/THE_HEARTH_{cheery,wary,lethal}.png` | 576 × 576 | THE HEARTH | designer art, chat attachment 4, source SHA-256 317bc7993433, padded bottom-left to square, Lanczos | ccedec2832f8 | PROVIDED BY THE DESIGNER |

## HALCYON ICE avatars, remaining set (HALCYON-AVATAR-001, designer 2026-12-01)

The designer's mood avatars for the HALCYON ICE that had none, plus TERMS OF SERVICE `wary` and the new HOUSE CALL set, staged from the designer's folder `C:\DocYou\vc\PanOpticon\PANOPTICON art\Halcyon Ice` (1254 × 1254, transparent). Downscaled to 576 px with Lanczos; imported lossy (ART-COMPRESS-001). Every HALCYON ICE now has all three moods (`test_art_compress.gd`).

| File | Size | ICE | Source and processing | SHA-256 (12) | Status |
|---|---|---|---|---|---|
| `avatars/ALARM_PANEL_cheery.png` | 576 × 576 | ALARM PANEL | designer art, `PANOPTICON art\Halcyon Ice\ALARM_PANEL_cheery.png`, source SHA-256 eff226999812, square, Lanczos | 27f8feff2405 | PROVIDED BY THE DESIGNER |
| `avatars/ALARM_PANEL_wary.png` | 576 × 576 | ALARM PANEL | designer art, `PANOPTICON art\Halcyon Ice\ALARM_PANEL_wary.png`, source SHA-256 6f0dfffdb3b4, square, Lanczos | 90f662f773d1 | PROVIDED BY THE DESIGNER |
| `avatars/ALARM_PANEL_lethal.png` | 576 × 576 | ALARM PANEL | designer art, `PANOPTICON art\Halcyon Ice\ALARM_PANEL_lethal.png`, source SHA-256 bdfa1e54e4fc, square, Lanczos | 0a545aca01b1 | PROVIDED BY THE DESIGNER |
| `avatars/DEADBOLT_cheery.png` | 576 × 576 | DEADBOLT | designer art, `PANOPTICON art\Halcyon Ice\DEADBOLT_cheery.png`, source SHA-256 9351b6242b5a, square, Lanczos | a65aaec4bae4 | PROVIDED BY THE DESIGNER |
| `avatars/DEADBOLT_wary.png` | 576 × 576 | DEADBOLT | designer art, `PANOPTICON art\Halcyon Ice\DEADBOLT_wary.png`, source SHA-256 6559b5f285a2, square, Lanczos | 02ecd47a50c8 | PROVIDED BY THE DESIGNER |
| `avatars/DEADBOLT_lethal.png` | 576 × 576 | DEADBOLT | designer art, `PANOPTICON art\Halcyon Ice\DEADBOLT_lethal.png`, source SHA-256 2efa237fbbbc, square, Lanczos | 206ad2362d3a | PROVIDED BY THE DESIGNER |
| `avatars/FIRMWARE_UPDATE_cheery.png` | 576 × 576 | FIRMWARE UPDATE | designer art, `PANOPTICON art\Halcyon Ice\FIRMWARE_UPDATE_cheery.png`, source SHA-256 86afb1351172, square, Lanczos | 0dc4536b2649 | PROVIDED BY THE DESIGNER |
| `avatars/FIRMWARE_UPDATE_wary.png` | 576 × 576 | FIRMWARE UPDATE | designer art, `PANOPTICON art\Halcyon Ice\FIRMWARE_UPDATE_wary.png`, source SHA-256 8169427ff5dd, square, Lanczos | ec35dd5df25b | PROVIDED BY THE DESIGNER |
| `avatars/FIRMWARE_UPDATE_lethal.png` | 576 × 576 | FIRMWARE UPDATE | designer art, `PANOPTICON art\Halcyon Ice\FIRMWARE_UPDATE_lethal.png`, source SHA-256 1d106416834e, square, Lanczos | d475c6870c59 | PROVIDED BY THE DESIGNER |
| `avatars/HOME_ASSISTANT_cheery.png` | 576 × 576 | HOME ASSISTANT | designer art, `PANOPTICON art\Halcyon Ice\HOME_ASSISTANT_cheery.png`, source SHA-256 d8dd6db3e69e, square, Lanczos | f3da309452b8 | PROVIDED BY THE DESIGNER |
| `avatars/HOME_ASSISTANT_wary.png` | 576 × 576 | HOME ASSISTANT | designer art, `PANOPTICON art\Halcyon Ice\HOME_ASSISTANT_wary.png`, source SHA-256 e51f01aeea6d, square, Lanczos | 2c96eadee493 | PROVIDED BY THE DESIGNER |
| `avatars/HOME_ASSISTANT_lethal.png` | 576 × 576 | HOME ASSISTANT | designer art, `PANOPTICON art\Halcyon Ice\HOME_ASSISTANT_lethal.png`, source SHA-256 d6ec9ea65bae, square, Lanczos | 24857288c44c | PROVIDED BY THE DESIGNER |
| `avatars/HOUSE_CALL_cheery.png` | 576 × 576 | HOUSE CALL | designer art, `PANOPTICON art\Halcyon Ice\HOUSE_CALL_cheery.png`, source SHA-256 134fa33c3b10, square, Lanczos | f62de82309de | PROVIDED BY THE DESIGNER |
| `avatars/HOUSE_CALL_wary.png` | 576 × 576 | HOUSE CALL | designer art, `PANOPTICON art\Halcyon Ice\HOUSE_CALL_wary.png`, source SHA-256 3fba2e92481f, square, Lanczos | bab9cf8a99ab | PROVIDED BY THE DESIGNER |
| `avatars/HOUSE_CALL_lethal.png` | 576 × 576 | HOUSE CALL | designer art, `PANOPTICON art\Halcyon Ice\HOUSE_CALL_lethal.png`, source SHA-256 1a60336ccbb4, square, Lanczos; replaces the earlier lethal (designer: "use the new one") | e4c058c4d5c4 | PROVIDED BY THE DESIGNER |
| `avatars/MOTION_SENSOR_cheery.png` | 576 × 576 | MOTION SENSOR | designer art, `PANOPTICON art\Halcyon Ice\MOTION_SENSOR_cheery.png`, source SHA-256 c5190da9393e, square, Lanczos | 99d94010407c | PROVIDED BY THE DESIGNER |
| `avatars/MOTION_SENSOR_wary.png` | 576 × 576 | MOTION SENSOR | designer art, `PANOPTICON art\Halcyon Ice\MOTION_SENSOR_wary.png`, source SHA-256 824755a9b1da, square, Lanczos | 96535d9fdcb4 | PROVIDED BY THE DESIGNER |
| `avatars/MOTION_SENSOR_lethal.png` | 576 × 576 | MOTION SENSOR | designer art, `PANOPTICON art\Halcyon Ice\MOTION_SENSOR_lethal.png`, source SHA-256 0e5c7d7e5c6c, square, Lanczos | c6761f6c2315 | PROVIDED BY THE DESIGNER |
| `avatars/NANNY_CAM_cheery.png` | 576 × 576 | NANNY CAM | designer art, `PANOPTICON art\Halcyon Ice\NANNY_CAM_cheery.png`, source SHA-256 27f7cdffcd05, square, Lanczos | 5388250370ca | PROVIDED BY THE DESIGNER |
| `avatars/NANNY_CAM_wary.png` | 576 × 576 | NANNY CAM | designer art, `PANOPTICON art\Halcyon Ice\NANNY_CAM_wary.png`, source SHA-256 f4682db5f0d4, square, Lanczos | 55afa6496621 | PROVIDED BY THE DESIGNER |
| `avatars/NANNY_CAM_lethal.png` | 576 × 576 | NANNY CAM | designer art, `PANOPTICON art\Halcyon Ice\NANNY_CAM_lethal.png`, source SHA-256 ceefe2ffca1e, square, Lanczos | bf2a46232f43 | PROVIDED BY THE DESIGNER |
| `avatars/PANIC_BUTTON_cheery.png` | 576 × 576 | PANIC BUTTON | designer art, `PANOPTICON art\Halcyon Ice\PANIC_BUTTON_cheery.png`, source SHA-256 8821f1b088cf, square, Lanczos | dd349c1c43e9 | PROVIDED BY THE DESIGNER |
| `avatars/PANIC_BUTTON_wary.png` | 576 × 576 | PANIC BUTTON | designer art, `PANOPTICON art\Halcyon Ice\PANIC_BUTTON_wary.png`, source SHA-256 c391d5638eb6, square; faint white haze in the cut-out background cleared (alpha below 70 → 0, rest rescaled), Lanczos | 38011da8276f | PROVIDED BY THE DESIGNER |
| `avatars/PANIC_BUTTON_lethal.png` | 576 × 576 | PANIC BUTTON | designer art, `PANOPTICON art\Halcyon Ice\PANIC_BUTTON_lethal.png`, source SHA-256 1d2bbbefbeba, square, Lanczos | 907e579cd879 | PROVIDED BY THE DESIGNER |
| `avatars/PANIC_ROOM_cheery.png` | 576 × 576 | PANIC ROOM | designer art, `PANOPTICON art\Halcyon Ice\PANIC_ROOM_cheery.png`, source SHA-256 e04852a2b666, square, Lanczos | 9dc1bef215b5 | PROVIDED BY THE DESIGNER |
| `avatars/PANIC_ROOM_wary.png` | 576 × 576 | PANIC ROOM | designer art, `PANOPTICON art\Halcyon Ice\PANIC_ROOM_wary.png`, source SHA-256 ab7be27ff3b7, square, Lanczos | 5764e72d274d | PROVIDED BY THE DESIGNER |
| `avatars/PANIC_ROOM_lethal.png` | 576 × 576 | PANIC ROOM | designer art, `PANOPTICON art\Halcyon Ice\PANIC_ROOM_lethal.png`, source SHA-256 b48fca5a44ce, square, Lanczos | 01476e1aa11f | PROVIDED BY THE DESIGNER |
| `avatars/REPO_DRONE_cheery.png` | 576 × 576 | REPO DRONE | designer art, `PANOPTICON art\Halcyon Ice\REPO_DRONE_cheery.png`, source SHA-256 8d2741076d0c, square, Lanczos | 583b00aa47a4 | PROVIDED BY THE DESIGNER |
| `avatars/REPO_DRONE_wary.png` | 576 × 576 | REPO DRONE | designer art, `PANOPTICON art\Halcyon Ice\REPO_DRONE_wary.png`, source SHA-256 3b2162a4daa8, square, Lanczos | 085af36c896a | PROVIDED BY THE DESIGNER |
| `avatars/REPO_DRONE_lethal.png` | 576 × 576 | REPO DRONE | designer art, `PANOPTICON art\Halcyon Ice\REPO_DRONE_lethal.png`, source SHA-256 a3eb173c72ea, square, Lanczos | efcee64ecf97 | PROVIDED BY THE DESIGNER |
| `avatars/SMART_LOCK_cheery.png` | 576 × 576 | SMART LOCK | designer art, `PANOPTICON art\Halcyon Ice\SMART_LOCK_cheery.png`, source SHA-256 830c95124f58, square, Lanczos | 92346031747c | PROVIDED BY THE DESIGNER |
| `avatars/SMART_LOCK_wary.png` | 576 × 576 | SMART LOCK | designer art, `PANOPTICON art\Halcyon Ice\SMART_LOCK_wary.png`, source SHA-256 f63a5fdf548d, square, Lanczos | 2838840794a6 | PROVIDED BY THE DESIGNER |
| `avatars/SMART_LOCK_lethal.png` | 576 × 576 | SMART LOCK | designer art, `PANOPTICON art\Halcyon Ice\SMART_LOCK_lethal.png`, source SHA-256 997c2a680e7f, square, Lanczos | 7c9214e97041 | PROVIDED BY THE DESIGNER |
| `avatars/RECURRING_DREAM_cheery.png` | 576 × 576 | RECURRING DREAM | designer art, `PANOPTICON art\Halcyon Ice\RECURRING_DREAM_cheery.png`, source SHA-256 4645cb048278, square, Lanczos; the underscore-named set (the space-named set in the folder is the earlier version) | cb50483d8fcc | PROVIDED BY THE DESIGNER |
| `avatars/RECURRING_DREAM_wary.png` | 576 × 576 | RECURRING DREAM | designer art, `PANOPTICON art\Halcyon Ice\RECURRING_DREAM_wary.png`, source SHA-256 74b4ba880d76, square, Lanczos; the underscore-named set (the space-named set in the folder is the earlier version) | 5191848bdf40 | PROVIDED BY THE DESIGNER |
| `avatars/RECURRING_DREAM_lethal.png` | 576 × 576 | RECURRING DREAM | designer art, `PANOPTICON art\Halcyon Ice\RECURRING_DREAM_lethal.png`, source SHA-256 355be80ee984, square, Lanczos; the underscore-named set (the space-named set in the folder is the earlier version) | 793420910da2 | PROVIDED BY THE DESIGNER |
| `avatars/TERMS_OF_SERVICE_wary.png` | 576 × 576 | TERMS OF SERVICE | designer art, `PANOPTICON art\Halcyon Ice\TERMS_OF_SERVICE_wary.png`, source SHA-256 c61bf40f4655, square, Lanczos | 80ef4bf1ecc0 | PROVIDED BY THE DESIGNER |

## Rustler start avatars (OPEN-003 / HALCYON-AVATAR-001, designer 2026-12-02)

The designer's mood avatars for the three Rustler starting points: WELCOME MAT (Generalist), PORCH LIGHT (ECHO) and GARDEN GATE (RIOT). Staged from the same folder (1254 × 1254, transparent, clean cut-outs), downscaled to 576 px with Lanczos, imported lossy (ART-COMPRESS-001).

| File | Size | ICE | Source and processing | SHA-256 (12) | Status |
|---|---|---|---|---|---|
| `avatars/WELCOME_MAT_cheery.png` | 576 × 576 | WELCOME MAT | designer art, `PANOPTICON art\Halcyon Ice\WELCOME_MAT_cheery.png`, source SHA-256 df756ca014b2, square, Lanczos | 6926cc51df6e | PROVIDED BY THE DESIGNER |
| `avatars/WELCOME_MAT_wary.png` | 576 × 576 | WELCOME MAT | designer art, `PANOPTICON art\Halcyon Ice\WELCOME_MAT_wary.png`, source SHA-256 4f3cb5328c03, square, Lanczos | f1ac2ee7046b | PROVIDED BY THE DESIGNER |
| `avatars/WELCOME_MAT_lethal.png` | 576 × 576 | WELCOME MAT | designer art, `PANOPTICON art\Halcyon Ice\WELCOME_MAT_lethal.png`, source SHA-256 d50bd81db9a7, square, Lanczos | 0b8be92cf851 | PROVIDED BY THE DESIGNER |
| `avatars/PORCH_LIGHT_cheery.png` | 576 × 576 | PORCH LIGHT | designer art, `PANOPTICON art\Halcyon Ice\PORCH_LIGHT_cheery.png`, source SHA-256 6fe5c08dc35d, square, Lanczos | 71084364fffd | PROVIDED BY THE DESIGNER |
| `avatars/PORCH_LIGHT_wary.png` | 576 × 576 | PORCH LIGHT | designer art, `PANOPTICON art\Halcyon Ice\PORCH_LIGHT_wary.png`, source SHA-256 5314894159a5, square, Lanczos | 91d6ff0f136f | PROVIDED BY THE DESIGNER |
| `avatars/PORCH_LIGHT_lethal.png` | 576 × 576 | PORCH LIGHT | designer art, `PANOPTICON art\Halcyon Ice\PORCH_LIGHT_lethal.png`, source SHA-256 c5ffaabba633, square, Lanczos | c8c1285499a7 | PROVIDED BY THE DESIGNER |
| `avatars/GARDEN_GATE_cheery.png` | 576 × 576 | GARDEN GATE | designer art, `PANOPTICON art\Halcyon Ice\GARDEN_GATE_cheery.png`, source SHA-256 ce2c15395663, square, Lanczos | a4b8d15e608d | PROVIDED BY THE DESIGNER |
| `avatars/GARDEN_GATE_wary.png` | 576 × 576 | GARDEN GATE | designer art, `PANOPTICON art\Halcyon Ice\GARDEN_GATE_wary.png`, source SHA-256 5ccf617df78e, square, Lanczos | b44c2201093a | PROVIDED BY THE DESIGNER |
| `avatars/GARDEN_GATE_lethal.png` | 576 × 576 | GARDEN GATE | designer art, `PANOPTICON art\Halcyon Ice\GARDEN_GATE_lethal.png`, source SHA-256 ec50504b15b6, square, Lanczos | 6fd2b43d6ade | PROVIDED BY THE DESIGNER |
