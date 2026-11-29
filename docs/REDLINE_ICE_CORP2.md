# PANOPTICON — ICE: SECOND CORPORATION (IRONWATCH)
**Version:** 0.1
**Date:** 2026-11-13
**Status:** **APPROVED 2026-11-13** (pre-approved by the designer; decision record in §10). Follows the ICE design rules in `REDLINE_ICE_CORP1.md` §2 (ICE-002) and the encounter structure in §8 of that document, with the CRED reserves from UPL-008.

**Goal:** the mid-run corporation. Its job is to teach and then test **PULP**, the damage that ends runs, using **aggressive VOID ICE** and a Bloatware that hurts while you hold it.

> All numbers are **working values** for playtesting. Game data: `godot/data/ice.json` (corporation `ironwatch`), `cards.json` (CITATION), `ghostware.json` (IRONWATCH set).

---

## 1. IRONWATCH

**Who they are:** a private security contractor. Checkpoints, patrol drones, body cameras and armed response, sold to cities, malls and gated estates. HALCYON watches you at home; IRONWATCH watches the street, and it's allowed to act on what it sees.

**Why it fits PANOPTICON:** the second step of surveillance is enforcement. The friendly devices of HALCYON become the evidence IRONWATCH uses to stop you, search you and hurt you. Its ICE are named after policing hardware and procedures.

**Look (APPROVED 2026-11-17, FACADE-001):** a Raygun Gothic civic security concourse in navy enamel and brass that sells safety and status; each ICE is a security appliance. See `REDLINE_CORPORATE_FACADES.md` §3.

**How it plays:**
- **Lots of PULP.** SHIELD matters more than anywhere else. Unbroken subroutines hit hard, and its Black ICE is the most dangerous in the game.
- **Aggressive VOID ICE** react to what you do: installing (PATROL DRONE), hiding (K9 UNIT), attacking (ROADBLOCK).
- **CITATION** is its signature Bloatware: junk that deals PULP if you leave it in your hand.
- **Little TRACE and only one CORTEX source** (INTERROGATION, SPIKE STRIP), so the threat is clear: survive the damage.

### The three-corporation arc

| Corporation | Theme | Main threat | Difficulty |
|---|---|---|---|
| **1. HALCYON** | Consumer surveillance | TRACE, Bloatware | Introductory |
| **2. IRONWATCH** | Private security and enforcement | PULP, aggressive VOID ICE | Mid |
| **3. LUCIDA** | Neural interfaces | CORTEX, FORGET (ICE that rewire your deck) | Hard |

---

## 2. Design rules used

IRONWATCH follows the approved ICE design rules (`REDLINE_ICE_CORP1.md` §2): the threat budget, the Tier 1 and Tier 2 STR and threat ranges, the type identities, at most one reactive ability per ICE, and a DEADLOCK on every ICE that can be the main ICE. Difficulty rises over HALCYON through **what** the threat is (PULP ends runs, TRACE doesn't), and IRONWATCH ICE sit at the **upper end** of each tier's ranges.

**One new ICE effect target:** `EVERY OTHER ICE +X STR` (ARMORY). Uses the existing +X STR effect (ICE-003).

---

## 3. Bloatware: CITATION

| Card | Type | Effect | Source |
|---|---|---|---|
| **CITATION** | BLOATWARE | **Pay 1 BW to clear it:** it's BURNED for the rest of the Node. **If CITATION is in your hand at the end of your turn: PULP 2.** | IRONWATCH ICE |

**Why it works:** SPAM taxes your BW; CITATION taxes your BW *or* your VITAE. Ignoring it is a real choice, and it's worse when your SHIELD is already spent. Removed at Node end, like all Bloatware.

---

## 4. IRONWATCH ICE roster

### Tier 1 (before the Mini-Boss, Core Rules §10.1)

| ICE | Type | STR | Subroutines | Reactive ability | Threat | Tests |
|---|---|---|---|---|---|---|
| **CHECKPOINT** | FORTRESS | 4 | [S1] PULP 3 · [S2] DEADLOCK | — | 3 | Basic FORTRESS breaking under PULP pressure |
| **BODY CAM** | VOID | 2 | [S1] TRACE 2 · [S2] PULP 2 + DEADLOCK | — | 4 | Choosing between TRACE and PULP |
| **PATROL DRONE** | VOID | 3 | [S1] PULP 3 + DEADLOCK | Whenever you install a PROGRAM: PULP 1. | 3+ | Setting up a big rig (Generalist) |
| **KEYCARD READER** | TUMBLER | 3 | [S1] DISCARD 1 · [S2] TRACE 1 · [S3] DEADLOCK | — | 3 | Many small breaks; rewards TUMBLER Icepicks |
| **BARRICADE** | FORTRESS | 5 | [S1] INSERT 1 CITATION into your discard pile · [S2] DEADLOCK | — | 2 | PROBE and boosting against high STR; the CITATION tax |

### Tier 2 (after the Mini-Boss, Core Rules §10.1)

| ICE | Type | STR | Subroutines | Reactive ability | Threat | Tests |
|---|---|---|---|---|---|---|
| **BLAST DOOR** | FORTRESS | 6 | [S1] PULP 4 · [S2] DEADLOCK · [S3] DEADLOCK | — | 4 | Two DEADLOCKs behind high STR |
| **STUN TURRET** | VOID | 4 | [S1] PULP 3 · [S2] PULP 3 + DEADLOCK | — | 6 | Stacking SHIELD against double PULP |
| **K9 UNIT** | VOID | 3 | [S1] PULP 2 · [S2] PULP 2 · [S3] TRACE 2 + DEADLOCK | Whenever you play a CLOAK card: +1 STR (this encounter; stacks). | 6 | Over-hiding (ECHO) |
| **CROWD CONTROL** | TUMBLER | 4 | [S1] DISCARD 2 · [S2] PULP 2 + DEADLOCK | — | 6 | Hand disruption; CACHE |
| **ARMORY** | FORTRESS | 5 | [S1] EVERY OTHER ICE +1 STR · [S2] PULP 3 + DEADLOCK | — | 3 + support | A support that arms the others: break it first or race |
| **INTERROGATION** | TUMBLER | 3 | [S1] INSERT 1 CITATION into your hand · [S2] CORTEX 1 · [S3] DEADLOCK | — | 6 | Bloatware in hand plus CORTEX; CORTEX BUFFER |
| **SNIPER NEST** | VOID | 5 | [S1] PULP 6 + DEADLOCK | While your TRACE is 20 or more, its PULP subroutines deal +2. | 6 (8) | High TRACE (RIOT) |

---

## 5. Black ICE: LETHAL FORCE

Joins on the left when a TRACER is in your hand at the end of your turn and there's no Black ICE yet (Core Rules §7, TRACE-002).

| ICE | Type | STR | Subroutines | Threat |
|---|---|---|---|---|
| **LETHAL FORCE** | VOID | 6 | [S1] PULP 5 · [S2] PULP 5 | 10 |

- **No DEADLOCK**, like every Black ICE: you can race to BREACH instead of fighting it.
- It's the most dangerous Black ICE yet. In IRONWATCH, a TRACER held at the end of a turn is a VITAE emergency, not just a nuisance.

---

## 6. Central Node: OVERWATCH

IRONWATCH's command AI: every camera, drone and officer, coordinated. A three-ICE boss encounter, left to right:

| Position | ICE | Type | STR | Subroutines | Reactive ability |
|---|---|---|---|---|---|
| Left (support) | **DISPATCH** | TUMBLER | 3 | [S1] TRACE 2 · [S2] OVERWATCH +1 STR | — |
| Middle (support) | **SHOCK TROOPER** | VOID | 4 | [S1] PULP 3 · [S2] DISCARD 1 | — |
| Right (main) | **OVERWATCH** | VOID | 7 | [S1] PULP 4 · [S2] TRACE 2 · [S3] DEADLOCK · [S4] DEADLOCK | At the end of each Corporation Response: PULP 2. |

- **Threat per Corporation Response:** about 15 if nothing is broken (2 + 1 STR, 3 + 2, 4 + 2, plus 2 from OVERWATCH's ability).
- **The fight's question:** OVERWATCH's ability can't be broken. Every Corporation Response costs at least 2 VITAE, so the fight is a race. Break DISPATCH to stop OVERWATCH growing, or go straight for the two DEADLOCKs?
- **CRED reserve:** 35 (UPL-008).
- **Reward:** choose 1 of 3 Ghostware (1 from the IRONWATCH set + 2 general), active immediately (P5-009).

---

## 6a. Opening Node: FRONT DESK (row 1, OPEN-001)

The lobby of an IRONWATCH site. Every route starts here (Core Rules §10.1a).

| Position | ICE | Type | STR | Subroutines | Ability |
|---|---|---|---|---|---|
| Left (support) | **TURNSTILE** | FORTRESS | 3 | [S1] PULP 2 · [S2] PULP 2 | — |
| Right (main) | **SECURITY GUARD** | VOID | 3 | [S1] PULP 2 · [S2] DEADLOCK | **BOOTING:** its DEADLOCK can't be broken before your 3rd turn of the encounter. |

- **The lesson:** IRONWATCH is about PULP. **SHIELD blocks PULP point for point and expires at the start of your turn**, so you either block every turn or break the damage for good.
- **The decisions (turns 1–2):** 6 PULP a turn if nothing is broken. Break TURNSTILE's two PULP subroutines (2 breaks, done for the encounter), or SHIELD each turn and spend the rest on an Extractor? Turn 3: break SECURITY GUARD's DEADLOCK, or stay to extract?
- **CRED reserve:** 15. Rewards as a normal 1-layer Node.
- **Measured** (starter decks, rushing test bot): Generalist and VECTOR 3 turns; RIOT about 4; ECHO about 5 (no FORTRESS or VOID Icepick). Average about 3.7. About 3–7 VITAE lost.

## 7. Escape ICE: the manhunt

> **ESCAPE-ICE-001 (designer, 2026-11-28):** with the escape retired (MAP-003), these ICE are now **regular Tier 2 ICE** for this corporation, used after the Mini-Boss (MAP-TIER-001, Core Rules §10.1). The escape layout, the doubled-TRACE notes and the 10-CRED escape reserves no longer apply; Tier 2 layers and reserves do. LETHAL FORCE stays Black ICE.

When you take OVERWATCH's data core, IRONWATCH closes the district.

| ICE | Type | STR | Subroutines | Ability | Threat* |
|---|---|---|---|---|---|
| **ROADBLOCK** | FORTRESS | 5 | [S1] PULP 3 · [S2] DEADLOCK | Whenever you play an EXPLOIT card: PULP 1. | 3+ |
| **SPIKE STRIP** | TUMBLER | 3 | [S1] CORTEX 1 · [S2] DEADLOCK | — | 4 |
| **SEARCHLIGHT** | VOID | 3 | [S1] TRACE 3 · [S2] PULP 2 + DEADLOCK | — | 5 (8 while escaping) |
| **PURSUIT DRONE** | VOID | 4 | [S1] PULP 4 + DEADLOCK | At the end of each Corporation Response: +1 STR. | 4, rising |
| **LETHAL FORCE** *(Black ICE)* | VOID | 6 | [S1] PULP 5 · [S2] PULP 5 | — | 10 |

\*TRACE gains are **doubled** during the escape (UPL-007).

**Escape layout:** as HALCYON's (P5-007): encounter 1 has 1 random escape ICE, encounter 2 has 2, and encounter 3 has 1 random escape ICE + **LETHAL FORCE** (support, left). Each reserve is 10 CRED. There's 1 SAFEHOUSE, after encounter 1 or 2.

**Why these:** ROADBLOCK punishes weakening ICE in a hurry; SPIKE STRIP adds CORTEX that lasts the rest of the corporation; SEARCHLIGHT hits TRACE while it's doubled; PURSUIT DRONE punishes slow escapes.

---

## 8. IRONWATCH Ghostware set (3): confiscated gear

<!-- GENERATED:ghostware ids=KEVLAR_WEAVE,BADGE_CLONE,DASHCAM_FEED -->
*Generated from `godot/data/cards.json` (`ghostware`) by `tools/csa/gen_card_docs.py`. Edit the Ghostware records, not this table.*

| Ghostware | Effect | Price |
|---|---|---|
| **KEVLAR WEAVE** | PULP from ICE subroutines deals 1 less to you (minimum 0). | payload only |
| **BADGE CLONE** | At the start of each encounter, every VOID gets −1 STR. *(An officer's ID, cloned.)* | payload only |
| **DASHCAM FEED** | Whenever you BREACH a layer, heal 3 VITAE. | payload only |
<!-- /GENERATED -->

One of these is always among the 3 payload choices at OVERWATCH (P5-003).

---

## 9. Every Rustler has a way through

| Rustler | Easy against | Hard against | Their answer |
|---|---|---|---|
| **Generalist** | CHECKPOINT, KEYCARD READER | PATROL DRONE (PULP per install), STUN TURRET | READY RIG installs one Program before the encounter starts, without triggering PATROL DRONE |
| **ECHO** | KEYCARD READER, CROWD CONTROL (HUSH) | K9 UNIT (CLOAK), SNIPER NEST, the FORTRESSES | PROBE + BACKDOOR; PULP Shield over SMOKESCREEN against K9 UNIT |
| **RIOT** | CHECKPOINT, BARRICADE, BLAST DOOR (SLEDGE) | SNIPER NEST at high TRACE, ROADBLOCK (EXPLOIT) | LAY LOW under 20 TRACE before Tier 2; save OVERLOAD for non-ROADBLOCK encounters |
| **VECTOR** | VOID-heavy layers (STINGER), ARMORY multi-ICE layers | BLAST DOOR, BARRICADE (high-STR FORTRESSES) | INJECT ROT, then RUNTIME ERROR; WORM spreads from a support to the main ICE |

---

## 10. Decision record (APPROVED 2026-11-13, pre-approved by the designer)

1. **IRONWATCH** as the second corporation: private security and enforcement; PULP and aggressive VOID ICE (§1). — **ICE2-001**
2. **CITATION** Bloatware: pay 1 BW to clear; PULP 2 if held at end of turn (§3). — **ICE2-002**
3. **The 12-ICE IRONWATCH roster**, including the ARMORY effect `EVERY OTHER ICE +X STR` (§2, §4). — **ICE2-003**
4. **Black ICE: LETHAL FORCE** (§5). — **ICE2-004**
5. **Central Node: OVERWATCH** with DISPATCH and SHOCK TROOPER (§6). — **ICE2-005**
6. **Escape ICE:** ROADBLOCK, SPIKE STRIP, SEARCHLIGHT, PURSUIT DRONE, with LETHAL FORCE in encounter 3 (§7). — **ICE2-006**
7. **IRONWATCH Ghostware set:** KEVLAR WEAVE, BADGE CLONE, DASHCAM FEED (§8). — **ICE2-007**
8. **Opening Node: FRONT DESK** (TURNSTILE + SECURITY GUARD, BOOTING) (§6a). — **ICE2-008** (APPROVED 2026-11-13)

### Later amendments (deck synergy and pacing, APPROVED 2026-11-15)

The designer approved `REDLINE_DECK_SYNERGY.md` (DSY-001 to DSY-014) and `REDLINE_PACING.md` (PACE-001 to PACE-010) as written, for the next build. **Where these amendments conflict with the text above, the amendments win;** the full rules are in those two docs.

| ID | Change to this document |
|---|---|
| DSY-013 | New Tier 2 ICE **PATTERN ANALYSIS** (VOID 4; whenever you get a CHAIN bonus: PULP 1). — **APPROVED 2026-11-15** |
| PACE-008 | Layers and reserves as in `REDLINE_ICE_CORP1.md` amendments. — **APPROVED 2026-11-15** |
| ROT-001 sync | Remaining SIGYL ICE relabelled **TUMBLER**. Their subroutines are listed as before; **slot counts and pool order are not yet designed** for TUMBLERS outside the playtest slice. Until then, read each listed set as the pool. — designer instruction 2026-11-16 |
