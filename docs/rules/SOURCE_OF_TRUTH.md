# V2 Canonical Source of Truth

## Purpose
Prevent rule, content, attribute and asset drift between the browser test kit, bot, rulebook and Godot game. Every authoritative fact has one canonical home and a stable ID.

## Authority map
| Domain | Sole authority | Consumers |
|---|---|---|
| Mechanics and timing | rules/v2/ executable rules module | Browser kit, bot, tests, Godot parity harness |
| Cards | data/v2/cards.json | Rules module, browser kit, bot, Godot, rulebook |
| ICE | data/v2/ice.json | Rules module, browser kit, bot, Godot, rulebook |
| Subroutines | data/v2/subroutines.json | Rules module, browser kit, bot, Godot, rulebook |
| Rustlers | data/v2/rustlers.json | Rules module, bot, Godot, rulebook |
| Effects | data/v2/effects.json | Rules module, bot, Godot, rulebook |
| Attributes | data/v2/attributes.json | All data validators and runtime consumers |
| Resources | data/v2/resources.json | Rules module, bot, Godot, rulebook |
| Rewards | data/v2/rewards.json | Rules module, bot, Godot, rulebook |
| Encounters | data/v2/encounters.json | Rules module, bot, Godot, rulebook |
| Assets | assets/asset_manifest.json | Art/audio importers, Godot, asset validation |

The browser kit is the evidence source for extraction, not a second long-term authority once RULES-MODULE-001 is complete. Its test interface should call the extracted module and load the same registries.

## Non-duplication rules
1. Every entity has one stable, immutable ID. Display names may change; IDs do not.
2. A card's cost, tags, effect references and other gameplay values live only in its card record. Do not restate them in Godot scripts, UI config or prose tables.
3. ICE records reference subroutine IDs; subroutine behaviour is defined once in the canonical effect/rules model.
4. Attribute names, types, units, legal ranges, defaults and semantics are defined once in attributes.json. Entity records store values, not duplicate definitions.
5. Rules code owns sequencing, legality, timing, state transitions and calculations. Data records own content and tunable values.
6. The asset manifest owns stable asset ID, source path, canonical path, media type, provenance, licence, content hash, approval status and consumer references. No asset is imported into the new project without an approved manifest entry.
7. The rulebook is generated from or mechanically checked against these sources. It is not independently authoritative.
8. Godot consumes the same data records. GDScript must not reimplement rules from prose or memory.

## Required validation
- JSON/schema validation for every registry.
- Unique-ID validation across and within registries.
- Referential integrity for cards, ICE, subroutines, effects, attributes, rewards and assets.
- Valid units and numeric ranges for every attribute.
- Asset existence, hash, licence/provenance and approval checks.
- Deterministic test vectors and parity comparisons between the executable module and Godot.
- Rulebook generation/check mode in CI.

## Change workflow
1. Identify the canonical record(s) and decision/test IDs affected.
2. Change the canonical rule module or registry once.
3. Update focused tests and fixtures in the same decision-grouped commit.
4. Regenerate/check the rulebook and derived views.
5. Run schema, ID, reference, asset and parity checks.
6. Record unresolved interpretations; never silently decide them.
7. Only the designer approves design/rule changes and the rules freeze.

## Initial state
All data/v2/*.json registries are intentionally empty scaffolds; the asset manifest holds its first record (FONT-001, 2026-12-09). The browser kit source and run exports were not present in the tracked core-v2 tree as of 2026-12-07; since 2026-12-09 they are in `docs/playtests/kit-v2/` (KIT-SOURCE-001), and the current kit v2.1 is in `docs/playtests/kit-v2.1/` (KIT-V21-001…006), as review evidence, not as a second rules authority. No legacy game data or mechanics have been copied into the new registries.
