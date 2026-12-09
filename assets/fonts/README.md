# Fonts for the new build (FONT-RESET-001)

**Saira** (`Saira-Variable.ttf`, SIL Open Font License 1.1, licence in `Saira-OFL.txt`; manifest `FONT-001`). One variable font for all in-game text. Chosen on 2026-12-09 at the designer's direction ("choose a font which looks good in this setting and also legible at small font sizes"); specimen and comparison in `docs/art-production/typeface/`.

The fonts of the earlier builds (`godot/assets/fonts/`) are not used: they don't fit the new direction (ASSET-RESET-001a).

| Role | Width (`wdth`) | Weight (`wght`) | Size at 1080p | Other |
|---|---|---|---|---|
| Labels, names, buttons, card names | 87.5 (semi-condensed) | 600 | 13–22 px | Capitals, tracking +4% |
| Rules text, subroutine text, the log | 100 | 400 | 13–15 px, never below 13 | Mixed case |
| Numbers (LOCK, intents, VITAE, TRACE, COVER, CRED, BW) | 100 | 600 | 16–40 px | Tabular figures (`tnum`) |

**In Godot 4.3:** the file's default instance is Thin (weight 100), so every use goes through a `FontVariation` with `variation_opentype` set (`wght`, `wdth`), and numbers also set `opentype_features` `tnum`. Text contrast stays at 4.5:1 or better (AGENTS.md §4). The PANOPTICON wordmark is art (ART-ASSET-001 UI-002), not type.

Why Saira: among eight open-licence candidates rendered at game sizes on the mockup's dark panels, it keeps I, l, 1 and O, 0 apart down to 12 px, has tabular figures and a width axis (condensed capitals and readable rules text from one file), and covers the characters the game prints (− · × … ’ — →). Chakra Petch, the kit's heading face, has more character but draws O and 0 alike at small sizes.
