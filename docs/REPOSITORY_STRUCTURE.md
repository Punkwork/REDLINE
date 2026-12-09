# PANOPTICON — Repository Structure (CORE-RESET-003)

core-v2 is the canonical branch for all new work. The old Architecture V2 implementation is preserved as historical material and an asset source; it is not the foundation of the new game.

## Authority model
- docs/REDLINE_MASTER_DESIGN.md — designer decisions and design history.
- docs/HANDOFF.md — active work, owners, dependencies and blockers.
- rules/v2/ — executable V2 rules module extracted from the reviewed browser kit; authoritative mechanics specification.
- data/v2/ — canonical stable-ID gameplay registries. Each game element and attribute is defined once.
- assets/asset_manifest.json — sole authoritative asset registry, including provenance, licence, source/canonical paths, hashes, status and consumers.
- schemas/v2/ — schemas for canonical data and asset records.
- docs/rules/RULEBOOK.md — human-readable rulebook generated from or validated against executable rules and canonical data; not a second rules source.
- godot_v2/ — clean Godot implementation; reads canonical data and passes parity tests against rules/v2/.
- tests/v2/ — rules, schema, data-integrity and Godot parity tests.
- tools/v2/ — generators, validators and import/build tools.
- assets/art/, assets/audio/, assets/fonts/ — destination categories for individually approved, legally usable assets.

## Layout
    docs/rules/ (README.md, RULEBOOK.md, SOURCE_OF_TRUTH.md)
    data/v2/ (cards.json, ice.json, subroutines.json, rustlers.json, effects.json,
              attributes.json, resources.json, rewards.json, encounters.json)
    rules/v2/
    schemas/v2/
    assets/ (art/, audio/, fonts/, asset_manifest.json)
    godot_v2/
    tests/v2/
    tools/v2/

## Carryover boundary
Only individually approved legacy graphics/illustrations, UI artwork and visual reference assets, audio/music/sound effects, and fonts with verified redistribution rights may be reused. Legacy source code, scenes, mechanics, rules, gameplay data, attributes, map logic/maps, Node and Uplink systems, dialogue datasets, world/lore documents, tests, schemas and architecture are not carried over. The existing godot/ directory is legacy and must not be treated as the new V2 implementation.

## Data and rule discipline
1. Stable IDs are mandatory for cards, ICE, subroutines, Rustlers, effects, attributes, resources, rewards, encounters and assets.
2. Gameplay values are authored once in canonical registries; rules logic is authored once in the executable rules module.
3. Godot consumes the same canonical data; it must not duplicate or reinterpret rules in GDScript.
4. The rulebook is generated from or checked against those authorities.
5. Schema validation, duplicate-ID checks, reference checks, asset-path/licence checks and deterministic parity tests are required.
6. Empty registries are scaffolding, not evidence that content has been migrated or approved.
7. Do not populate mechanics or content from memory or legacy documents. Review the exact KIT-V2-001 source and run exports first.

## Current source-review blocker
Resolved 2026-12-09 (KIT-SOURCE-001): the exact kit v2 source and 33 run exports are in `docs/playtests/kit-v2/`, reviewed in KIT-V2-REVIEW-001. The text below is kept as the 2026-12-07 record. Before that, the V2 handoff reported KIT-V2-001 as built, but the tracked core-v2 tree contained no browser-kit source or per-run JSON exports. The source artifact must be committed or supplied before the kit can be reviewed and the executable rules module extracted.

## Legacy directories
The existing godot/, docs/REDLINE_CORE_RULES.md, old card/ICE documents, old test suites and docs/architecture-v2/ materials remain preserved history/reference. They are not current V2 rules or implementation sources. Do not delete them as part of this scaffolding change.
