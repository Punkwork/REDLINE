# PANOPTICON — Card Upgrades Master Specification

**Authority:** UPGRADE-AUTHORITY-001, designer 2026-12-02. Sole working design specification for card-upgrade mechanics, eligibility, upgrade families and future upgrade design. Core Rules §8.3 owns Node services and boundaries; card records and approved card-specific values remain canonical in `godot/data/cards.json`. Master Design retains approval history. No engine or card changes are authorized by this consolidation.

## 1. Existing PATCHWORK design baseline (P5-001/002)

Migrated from REDLINE_UPGRADES_EVENTS_ESCAPE.md §1. These are existing approved historical design values, not proof of implementation. Later amendments and current Core Rules take precedence; NODE-PURPOSE-001 explicitly leaves modification eligibility, repeat limits, recursive fusion, cross-modification, scaling and costs for review. The retained baseline below is the starting point for that review, not a new approval of unsettled details.


### 1.1 Rules
- **One PATCHWORK per card.** A patched card shows its mod name and a marker on the card frame.
- **How you apply it:** choose a card in your deck, then choose **1 of 3 mods** offered for that card. Only mods that make sense for that card are offered.
- **Bloatware can't be patched.**
- A PATCHWORK lasts for the whole run. If the card is removed from your deck, the PATCHWORK goes with it.

### 1.2 Where you get PATCHWORK
| Source | How |
|---|---|
| **Console Lab** | The dedicated source of PATCHWORK; services and removal cost: Core Rules §8.3. |
| **SIGNAL UNCLEAR** | The BLACK CLINIC event (§3; incidental overlap, Core Rules §8.3). |

### 1.2a FUSE (APPROVED 2026-11-12, as part of P5-001)

FUSE is a special PATCHWORK that combines **2 copies of the same SCRIPT** into **1 FUSED card** with about **1.5× the effect** and an **enhanced name**.

- **SCRIPTs only.** FUSE can't be used on PROGRAMs (Icepicks, Extractors, Hardware), PROTOCOLs or Bloatware.
- **Both copies are removed** and replaced by **1 fused card**, so your deck shrinks by one card.
- The fused card **costs the same BW** as one copy.
- **The main number(s) are multiplied by 1.5, rounded up:** SHIELD, STR reduction, CRED, TRACE removal, INFECT, cards drawn. **Costs are not multiplied** (BW, or TRACE the card adds).
- **FUSE uses the card's one PATCHWORK slot:** a fused card can't take another mod. If either copy already had a PATCHWORK, it's lost when fused; the game warns you first.
- **A fused card can't be fused again.**
- **Where:** whenever you apply a PATCHWORK (Console Lab, BLACK CLINIC; Core Rules §8.3) and you own 2 copies of a SCRIPT, **FUSE is always offered as an extra option** alongside the usual 3 mods.
- **Enhanced names:** each SCRIPT gets its own fused name, designed alongside the card. Until one is designed, it shows as **"[NAME] MK II"**.

**Historical fused examples (not current base-card definitions; revalidate against CardDB):**
| Card ×2 | Fused name | Fused effect |
|---|---|---|
| PULP Shield | **PULP BULWARK** | +5 SHIELD |
| PROBE | **NEEDLE PROBE** | Target ICE −3 STR |
| SMOKESCREEN (ECHO) | **BLACK FOG** | +3 SHIELD; the first TRACE in the next Corporation Response is reduced by 3 |
| OVERLOAD (RIOT) | **MELTDOWN** | Target ICE −3 STR, +2 TRACE |
| INJECT (VECTOR) | **MEGADOSE** | INFECT 3 ROT |

### 1.3 The mods (12)

**Any card**
| Mod | Effect |
|---|---|
| **OPTIMIZED** | Costs 1 less BW (minimum 0). *Not offered on 0-BW cards.* |
| **SILENCED** | Adds 2 less TRACE (minimum 0). *Only offered on cards that add TRACE.* |
| **HARDENED** | Also gives +2 SHIELD when played or installed. |
| **LINKED** | Also draws 1 card when played or installed. *Not offered on cards that already draw.* |

**PROGRAMS**
| Mod | Effect |
|---|---|
| **COMPRESSED** | Uses 1 less RAM (minimum 0). |
| **PRELOADED** | At the start of each ICE Node, this Program can be installed for free instead of being shuffled into your deck. *(Stacks with READY RIG: you can preload more than one.)* |

**Icepicks**
| Mod | Effect |
|---|---|
| **TUNED** | +1 base STR. |
| **STREAMLINED** | Each boost gives +1 extra STR. |

**Extractors**
| Mod | Effect |
|---|---|
| **DEEP DIG** | Extracts +2 CRED each time. |

**SCRIPTS**
| Mod | Effect |
|---|---|
| **AMPLIFIED** | The card's main number is increased by half, rounded up: SHIELD, STR reduction, TRACE removal, CRED, or cards drawn. *E.g. PULP Shield +3 → +5; PROBE −2 → −3.* |
| **STICKY** | When drawn, this card is automatically CACHED. |

**VIRUS cards**
| Mod | Effect |
|---|---|
| **VIRULENT** | INFECT 1 more counter of each strain the card places. |


## 2. Adjacent mechanics and ownership

- COMPILE (DSY-004) is experimental/excluded from active play under NODE-PURPOSE-001; see historical Deck Synergy §3. Do not reactivate it automatically.
- REFACTOR is the collective name for Console Lab modification services, not an Uplink service. Core Rules §8.3 governs access and costs.
- Existing Ghostware may alter eligibility; use canonical Ghostware records, not duplicate values here.
- PATCHWORK belongs to the individual card instance (PROG-002/RULE-061). Preserve identity across saves, collection changes and removal. Historical RULE-061–069 cover shared trigger limits and modified/copied abilities; reconcile with the Triggered Abilities specification before implementing. Upgrades do not silently reset activation limits.

## 3. Experimental upgrade design framework

Five internal categories, not new player-facing keywords:

| Category | Design purpose |
|---|---|
| Efficiency | Reduce BW/RAM cost |
| Magnitude | Increase effect output |
| Frequency | Change explicit trigger allowance |
| Eligibility | Broaden valid conditions or targets |
| Secondary effect | Add a synergistic payoff |

Illustrative Protocol: 1 BW; first time each turn an ICE is ZEROED, gain 1 BW. Candidate upgrades: cost 0 BW; gain 2 BW; remove first-per-turn restriction; or gain 1 BW and draw 1. These are alternate experiments, not approved changes to FEEDBACK LOOP or any existing card. Do not bypass ZEROED's own encounter limit.

## 4. Design review and acceptance

Define base card ID, eligible upgrade, exact changed property, resulting text, instance persistence, interaction with frequency and shared limits, costs and stacking. Evaluate meaningful choices, power budget, repeatability, exploit risk, usability and card identity. Test multiple copies of the same card, upgraded and unmodified instances, save/load, removal, FUSE and relevant triggers. Individual upgrade values, number of upgrade paths, eligibility and repeat/recursive rules remain for designer review.

## 5. Reconciliation gate

Claude Code to audit P5-001/002, DSY-004/005, PROG-002, RULE-061–069, NODE-PURPOSE-001 and later decisions; inventory existing owners, references, card data, UI/inspector, engine and tests. Resolve obsolete examples and genuine conflicts before claiming full consolidation. No new schema, card data or implementation changes authorized. Existing approved Ghostware and event rules remain in their own owners.
