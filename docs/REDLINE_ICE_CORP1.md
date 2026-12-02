# PANOPTICON — ICE: FIRST CORPORATION
**Version:** 0.1.2 (Phase 3A of the simplified redesign)
**Date:** 2026-11-12
**Status:** **APPROVED 2026-11-12.** All eight Phase 3A decisions (ICE-001 to ICE-008) were approved by the designer (§10). Builds on `REDLINE_CORE_RULES.md` v0.2 and `REDLINE_RUSTLERS.md` v0.1. **v0.1.1:** tier rows and escape encounters updated to match the approved map structure (UPL-007).

**Goal of this phase:** a complete set of ICE for the first corporation, with clear rules for designing ICE in later corporations.

> All numbers are **working values** for playtesting. The Training Node ICE (WHITE PICKET FENCE, TOLLBOOTH, MEATGRINDER, OVERCLOCK, HOTWIRE, WATCHDOG) are unchanged and remain the tutorial's own set.

---

## 1. The first corporation: HALCYON (working name)

**Who they are:** a consumer smart-home company. Doorbells, thermostats, speakers, baby monitors: friendly devices in every home, all quietly recording. HALCYON doesn't need guards with guns; it already knows everything about you.

**Why it fits PANOPTICON:** the first corporation shows the most ordinary form of surveillance, the kind people invite into their homes. Its ICE are named after everyday devices and agreements.

**How it plays:**
- **Lots of TRACE and Bloatware**, light PULP. It teaches the TRACE meter and TRACERs before damage becomes deadly.
- **SPAM** is HALCYON's signature Bloatware: junk that clogs your hand until you pay to clear it.
- **First CORTEX appears late** (HOME ASSISTANT), as a warning of what's to come.

### The three-corporation arc
| Corporation | Theme | Main threat | Difficulty |
|---|---|---|---|
| **1. HALCYON** | Consumer surveillance | TRACE, Bloatware | Introductory |
| **2. IRONWATCH** | Private security and enforcement | PULP, aggressive VOID ICE | Mid |
| **3. LUCIDA** | Neural interfaces | CORTEX, FORGET (ICE that rewire your deck) | Hard |

IRONWATCH and LUCIDA are designed in `REDLINE_ICE_CORP2.md` and `REDLINE_ICE_CORP3.md` (approved 2026-11-13).

Each corporation teaches and then tests one main threat, ending with CORTEX, the game's most frightening damage.

---

## 2. ICE design rules (all corporations)

### 2.1 Threat budget
To keep ICE comparable, each effect has a **threat value**. The total threat of an ICE's subroutines is what it costs you if you break nothing.

| Effect | Threat |
|---|---|
| PULP 1 | 1 |
| TRACE 1 | 1 |
| DISCARD 1 | 2 |
| INSERT 1 Bloatware | 2 (3 if into draw pile) |
| CORTEX 1 | 4 |
| DEADLOCK | 0 (it blocks BREACH but does nothing on its own) |

### 2.2 Tiers
| Tier | Where | STR | Threat per Corporation Response | Reactive abilities |
|---|---|---|---|---|
| **Tier 1** | Rows 2–8, before the Mini-Boss (MAP-TIER-001, Core Rules §10.1) | 2–5 | 2–5 | At most 1, mild |
| **Tier 2** | Rows 10–15 (MAP-TIER-001, Core Rules §10.1; row 9's ordinary ICE Nodes until MAP-005 made row 9 the Mini-Boss alone) | 3–6 | 4–8 | At most 1 |
| **Boss** | Central Node | 6+ | 10–15 (whole encounter) | Yes |

### 2.3 Type identities
- **FORTRESS:** high STR, 1–2 subroutines. Hard to get into, not very dangerous once you're there.
- **TUMBLER:** lower STR; a pool of subroutines that rotate through a few slots (ROT-001). Easy to reach, more to break, and you only see this turn's slots. *(Replaced SIGYL.)*
- **VOID:** medium STR, the most dangerous effects and reactive abilities. The main source of CORTEX damage, though any ICE can deal it (NAME-001).

### 2.4 Other rules
- Every ICE that can be the **main ICE** has at least one DEADLOCK. **Support ICE** may have none.
- **One reactive ability per ICE at most**, written in one sentence and shown on the ICE.
- Each ICE should **test something specific** (a Rustler, a card type or a habit), noted in the roster.

---

## 3. New ICE effects

| Effect | What happens |
|---|---|
| **INSERT X [card]** | Put X copies of that Bloatware into the stated place: your **draw pile** (shuffled in), **discard pile**, or **hand**. |
| **PURGE** | Remove all virus counters of every strain from this ICE (approved in RUSTLER-002). |
| **PURGE ALL** | Remove all virus counters from **every** ICE in the encounter. Tier 2 or boss only. |
| **+X STR** | This ICE gains X STR for the rest of the encounter. |

---

## 4. Bloatware

| Card | Type | Effect | Source |
|---|---|---|---|
| **SPAM** | BLOATWARE | Can't be played normally. **Pay 1 BW to clear it:** it's BURNED for the rest of the Node. | HALCYON ICE |
| **TRACER** | BLOATWARE | **DEAD CODE. PERSISTENT.** If TRACER is in your hand at the end of your turn: **+3 TRACE, and Black ICE joins the encounter if there is none.** | TRACE reaching 40 (Core Rules §7, TRACE-002) |

**Why SPAM works:** clearing it costs BW, and ignoring it shrinks your effective hand. It's a small, constant tax that grows if you let it pile up, like junk mail.

**Why TRACER works:** it can't be played or BURNED, only discarded, so you have to play around it: hold it at the end of your turn and the corporation sends its Black ICE (TRACE-002).

Both are removed at the end of the Node, as with all Bloatware.

---

## 5. HALCYON ICE roster

### 5.0 Current playtest values (Godot slice, 2026-11-14)

These supersede the Tier 1 table below and the Opening Node ICE (§8.4) **for the playtest slice**. Changes since the original roster: SIGYL → TUMBLER with rotating slots (ROT-001), DETAINER (DET-001), STR +1/+2 and PULP ×4/3 (TUNE-001), FORTRESSES carry the PULP (PULP-001), PULP curves (PULP-002), subtypes and passives (PASSIVE-001). AUTO-RENEW is new.

| ICE | Type · subtype | STR | Subroutines | Passive / ability |
|---|---|---|---|---|
| **ACCEPT ALL** *(Opening, support)* | TUMBLER · DETAINER | 4 | 1 slot of 3: −1 BW next turn · INSERT 1 SPAM → draw pile · PULP 3 | — |
| **REJECT ALL** *(Opening, main)* | TUMBLER | 4 | 2 slots of 3: DEADLOCK · TRACE 3 · PULP 3 *(ICE-AUDIT-001: was PULP 4)* *(REJECT-001: one DEADLOCK; was 2 slots of 4 with a second DEADLOCK)* | BOOTING |
| **COOKIE WALL** | FORTRESS · TOLLHOUSE | 5 | [S1] PULP 2 · [S2] TRACE 2 · [S3] PULP curve B (random) · [S4] DEADLOCK | TOLL |
| **TERMS OF SERVICE** | FORTRESS · VAULT | 7 | [S1] PULP 5 · [S2] INSERT 1 SPAM → discard pile · [S3] PULP curve C (hammer) · [S4] DEADLOCK | SEQUENCED |
| **AUTO-RENEW** *(new)* | FORTRESS · RATCHET | 5 *(ICE-AUDIT-001: was 4)* | [S1] PULP 1 · [S2] PULP 2 · [S3] PULP 3 · [S4] DEADLOCK | HARDENING |
| **CONSENT FORM** | TUMBLER · SWITCHBOARD | 4 | 2 slots of 4: TRACE 2 · DEADLOCK · PULP 3 · DEADLOCK *(ICE-AUDIT-001: was PULP 4)* | ~~RELAY~~ none (DEPRECATE-001) |
| **CAPTCHA** | TUMBLER · SNARE | 4 *(ICE-AUDIT-001: was 5)* | 2 slots of 5: DISCARD 1 (next turn) · DEADLOCK · TRACE 2 · DEADLOCK · TRACE 3 *(ICE-AUDIT-001: was PULP 6)* | TRIPWIRE |
| **DOORBELL CAM** | VOID · WATCHER | 3 *(ICE-AUDIT-001: was 4)* | [S1] PULP 4 · [S2] CORTEX 1 · [S3] DEADLOCK (S1 revealed at the start, VOID-002; the rest face-down until each fires) *(ICE-AUDIT-001: was [S1] TRACE 3 + DEADLOCK)* | WATCHER (CLOAK card → TRACE 1) |
| **HOUSE CALL** *(Black ICE)* | VOID | 7 | [S1] PULP 6 · [S2] PULP 6 (revealed as they fire) | — |

**Slice route:** COOKIE BANNER (ACCEPT ALL + REJECT ALL) → CAPTCHA (AUTO-RENEW + CAPTCHA) or CONSENT WALL (COOKIE WALL, then CONSENT FORM) → SAFEHOUSE or DOORBELL (DOORBELL CAM, then CONSENT FORM + TERMS OF SERVICE) → TERMS & CONDITIONS (TERMS OF SERVICE, then CAPTCHA + DOORBELL CAM). The ICE Rules Bible audit (DOORBELL CAM not deadly, CAPTCHA's VOID-sized PULP 6, AUTO-RENEW's low STR) was applied on 2026-11-17 (ICE-AUDIT-001); the rows above show the new values.

### Tier 1 (before the Mini-Boss, Core Rules §10.1) — original roster

| ICE | Type | STR | Subroutines | Reactive ability | Threat | Tests |
|---|---|---|---|---|---|---|
| **COOKIE WALL** | FORTRESS | 3 | [S1] TRACE 2 · [S2] DEADLOCK | — | 2 | Basic FORTRESS breaking |
| **TERMS OF SERVICE** | FORTRESS | 5 | [S1] INSERT 1 SPAM into your discard pile · [S2] DEADLOCK | — | 2 | PROBE and boosting against high STR |
| **CONSENT FORM** | TUMBLER | 2 | [S1] TRACE 1 · [S2] TRACE 1 · [S3] DEADLOCK | — | 2 | Many small breaks; rewards ECHO's LOW PROFILE |
| **CAPTCHA** | TUMBLER | 3 | [S1] DISCARD 1 · [S2] PULP 2 · [S3] DEADLOCK | — | 4 | Choosing which subroutine to break |
| **DOORBELL CAM** | VOID | 2 | [S1] TRACE 3 + DEADLOCK | Whenever you play a CLOAK card: TRACE 1. | 3 | Over-hiding (ECHO) |

### Tier 2 (after the Mini-Boss, Core Rules §10.1)

ICE-SUB-EXP-001b sets the playtest attack mix. Standard, Threshold and Spoofable TRACE follow Core Rules §7. STR PULP uses current STR at firing. The roster uses full STR. Rounded-up half STR is a supported balance option. Each ICE keeps its own Charge Counters. Each actual firing adds one counter if empty, or removes all counters and deals 3 PULP per counter. Recharge and other skipped firings leave the counters alone. Escalating PULP is deferred. DEADLOCK PULP deals 2 plus 2 if at least one DEADLOCK on that ICE is unbroken. Program-choice PULP deals 4 unless the Rustler uninstalls an installed PROGRAM to the discard pile.

| ICE | Type | STR | Subroutines |
|---|---|---:|---|
| SMART LOCK | FORTRESS | 12 | STR PULP · DEADLOCK |
| PANIC ROOM | FORTRESS | 11 | Charge PULP · DEADLOCK · DEADLOCK |
| LOYALTY PROGRAM | TUMBLER | 5 | INSERT 1 SPAM into draw · SPOOF TRACE 3 with CORTEX 1 + DEADLOCK |
| FIRMWARE UPDATE | TUMBLER | 6 | PURGE ALL · Program-choice PULP · DEADLOCK |
| NANNY CAM | VOID | 5 | STR PULP · THRESHOLD TRACE 4 with PULP 3 + DEADLOCK |
| HOME ASSISTANT | VOID | 6 | CORTEX 1 · DEADLOCK PULP + DEADLOCK |
| REPO DRONE | VOID | 5 | Program-choice PULP · DEADLOCK PULP + DEADLOCK |
| FREE TRIAL | TUMBLER | 4 | TRACE 2 · DEADLOCK · Charge PULP · DEADLOCK |
| ALARM PANEL | TUMBLER | 5 | THRESHOLD TRACE 4 with PULP 3 · DEADLOCK |
| MOTION SENSOR | VOID | 5 | Program-choice PULP + DEADLOCK · CORTEX 1 *(PT23-FB-003)* |
| DEADBOLT | FORTRESS | 12 | DEADLOCK PULP · DEADLOCK. STR floor 3. |
| PANIC BUTTON | TUMBLER | 4 | INSERT 1 TRACER into draw · DEADLOCK |

---

## 6. Black ICE: HOUSE CALL

Joins on the left when a TRACER is in your hand at the end of your turn and there's no Black ICE yet (not after BREACH); on the next Corporation turn it sets up, revealing its first subroutine (Core Rules §7, TRACE-002).

| ICE | Type | STR | Subroutines | Threat |
|---|---|---|---|---|
| **HOUSE CALL** | VOID | 5 | [S1] PULP 4 · [S2] PULP 4 | 8 |

- **No DEADLOCK:** it doesn't block BREACH. You can race to BREACH (skipping the final Corporation Response) instead of fighting it.
- It stays for the rest of the encounter. Broken subroutines stay broken, so breaking both makes it harmless.
- HOUSE CALL is HALCYON's Black ICE. Each corporation will have its own.

---

## 7. Central Node: THE HEARTH

HALCYON's home-assistant AI, the voice in every house. A three-ICE boss encounter, left to right:

| Position | ICE | Type | STR | Subroutines | Reactive ability |
|---|---|---|---|---|---|
| Left (support) | **SMART SPEAKER** | TUMBLER, 2 slots | 3 | [S1] INSERT 1 SPAM into your draw pile · [S2] TRACE 2 | — |
| Middle (support) | **THERMOSTAT** | TUMBLER, 2 slots | 3 | [S1] PULP 2 · [S2] **GUARD 3**, linked to THE HEARTH [S4] (Core Rules §5.2) | — |
| Right (main) | **THE HEARTH** | VOID | 6 | [S1] TRACE 3 ▸ DISCARD 1 · [S2] PULP 3 · [S3] DEADLOCK · [S4] DEADLOCK | Surviving its BREACH sets VITAE to max, once (Core Rules §10.2). |

*HEARTH-001 (designer 2026-11-29): the table above is the first-playtest profile, printed values with no tier-wide increase. It replaces ICE-007's THERMOSTAT "THE HEARTH +1 STR" and THE HEARTH's automatic growth. Both supports start with both keys visible; THE HEARTH starts concealed (VOID reveal). S3 and S4 need one break each, in either order. Recharge periods (RECHARGE-001, an interpretation): SMART SPEAKER 4, THERMOSTAT 5, THE HEARTH 4. ICE-007's original table: git history.*

- **Threat per Corporation Response:** at most PULP 5, TRACE 5 and 1 SPAM once THE HEARTH's first two keys are revealed (DEADLOCKs call home on top, DEADLOCK-CALLS-HOME-001).
- **The fight's question:** rush THE HEARTH's DEADLOCKs through THERMOSTAT's GUARD (PULP 3), or break GUARD first; and how much TRACE to let SMART SPEAKER and THE HEARTH's S1 through.
- **CRED reserve:** baseline 80, rolled 64–96 *(HEARTH-001; was 35)*.
- **Reward:** +100 CRED after the PARTING SHOT, the Signal barcode, choose 1 of 3 Ghostware (one HALCYON, two general) and the card reward (Core Rules §10.2).

---

## 8. Building encounters

### 8.1 Composition by Node
| Node | Layers | ICE per layer |
|---|---|---|
| Tier 1 (before the Mini-Boss, Core Rules §10.1) | 1–2 | 1 main; sometimes 1 support in layer 2 |
| Tier 2 (after the Mini-Boss, Core Rules §10.1) | 2–3 | 1–2; layer 3 can have 2 supports + main |
| Central | 1 | THE HEARTH encounter |

Support ICE are drawn from the same roster (a Tier 1 ICE can support a Tier 2 main). ICE always work exactly as printed: a support ICE's DEADLOCKs must also be broken to BREACH. Multi-ICE layers therefore take longer, which is why they have bigger CRED reserves.

### 8.2 CRED reserves (working values) [CHANGED by UPL-008]
| | Layer 1 | Layer 2 | Layer 3 |
|---|---|---|---|
| Tier 1 Node | 10 | 15 | — |
| Tier 2 Node | 15 | 20 | 30 |
| Central Node | 35 | — | — |
| Escape encounter | 10 | — | — |

Lowered about 20% from the ICE-008 values (Tier 1: 15/20, Tier 2: 20/25/35, Central 40) so a corporation's CRED buys about 2–3 cards at the raised prices (UPL-008). The Training Node uses its own 10/15/25 (Master Design, Training Node CRED schedule).

| Opening Node (row 1) | 15 | — | — |

### 8.2a Escape encounters (map structure from UPL-007)

> **ESCAPE-ICE-001 (designer, 2026-11-28):** with the escape retired (MAP-003), HALCYON's escape ICE (`REDLINE_UPGRADES_EVENTS_ESCAPE.md` §4) are now **regular Tier 2 ICE** for this corporation, used after the Mini-Boss (MAP-TIER-001, Core Rules §10.1). The escape layout, the doubled-TRACE notes and the 10-CRED escape reserves no longer apply; Tier 2 layers and reserves do. HOUSE CALL stays Black ICE.
The escape (Core Rules §10.3) has **3 single-layer encounters** built from the corporation's **countermeasure ICE**, with TRACE gains doubled. For HALCYON, the escape uses its dedicated **security response** ICE (ALARM PANEL, MOTION SENSOR, DEADBOLT, PANIC BUTTON) with **HOUSE CALL** in the final encounter: see `REDLINE_UPGRADES_EVENTS_ESCAPE.md` §4 (approved P5-007).

### 8.3 Example encounters
- **Node 2, layer 1:** CAPTCHA alone. Reserve 10.
- **Node 5, layer 2:** CONSENT FORM (support) + NANNY CAM (main). Reserve 20.
- **Node 6, layer 3:** COOKIE WALL (support) + LOYALTY PROGRAM (support) + HOME ASSISTANT (main). Reserve 30.

---

### 8.4 Opening Node: COOKIE BANNER (row 1, OPEN-001)

HALCYON's consent banner: two buttons that look the same. Every route starts here (Core Rules §10.1a).

| Position | ICE | Type | STR | Subroutines | Ability |
|---|---|---|---|---|---|
| Left (support) | **ACCEPT ALL** | TUMBLER | 3 | [S1] INSERT 1 SPAM into your draw pile · [S2] TRACE 1 | — |
| Right (main) | **REJECT ALL** | TUMBLER | 3 | [S1] TRACE 2 · [S2] DEADLOCK | **BOOTING:** its DEADLOCK can't be broken before your 3rd turn of the encounter. |

**BOOTING** (Opening Node main ICE only, OPEN-001): *its DEADLOCK can't be broken before your 3rd turn of the encounter.* This is the main ICE's one ability. Support ICE in an Opening Node have no DEADLOCK.

- **The lesson:** the twins are almost identical. The one difference is that **only REJECT ALL has a DEADLOCK**: accepting is easy, rejecting is what gets you through. Only DEADLOCKs block BREACH, so read every ICE.
- **The decisions (turns 1–2):** break ACCEPT ALL's SPAM before it clogs your deck, or spend the BW on an Extractor (reserve 15), PULP Shields or GHOST SIGNAL? Turn 3: break REJECT ALL's DEADLOCK, or stay to extract the rest?
- **CRED reserve:** 15. Rewards as a normal 1-layer Node.
- **Measured** (starter decks, rushing test bot): Generalist and ECHO 3 turns; RIOT about 4; VECTOR about 6.5 (no TUMBLER Icepick; RUNTIME ERROR needs INJECT first). Average about 4.

### 8.4a The Rustlers' own starts (row 1, OPEN-003; PROPOSED)

Designer (2026-12-01): each Rustler's own starting encounter is "the easiest encounter they'll ever face": a very straightforward FORTRESS at its most basic, different for each Rustler. Offered on row 1 beside COOKIE BANNER (Core Rules §10.1a). **ICE PROPOSED by Claude Code (working values, built for playtest; avatars not painted yet).** STR 2 so every starter deck can break it (FORTRESS ICEPICK, SLEDGE, or PROBE then HUSH with BORROWED CREDENTIALS; SKELETON KEY after PROBE). No BOOTING, no passive; recharge every 3rd response; one layer, the Opening reserve (23). Turn-1 clears are intended, and every corporation uses these same three starts (designer 2026-12-01).

| Rustler | Start | ICE | Type | STR | Subroutines | Why |
|---|---|---|---|---|---|---|
| Generalist | **WELCOME MAT** | WELCOME MAT | FORTRESS | 2 | [S1] PULP 1 · [S2] DEADLOCK | The plainest lesson: break the DEADLOCK to BREACH. |
| ECHO | **PORCH LIGHT** | PORCH LIGHT | FORTRESS | 2 | [S1] TRACE 1 · [S2] DEADLOCK | LOW PROFILE turns its TRACE 1 into 0. |
| RIOT | **GARDEN GATE** | GARDEN GATE | FORTRESS | 2 | [S1] TRACE 2 · [S2] DEADLOCK | A little TRACE, which REDLINER likes. |

## 9. Every Rustler has a way through

| Rustler | Easy against | Hard against | Their answer |
|---|---|---|---|
| **Generalist** | Everything Tier 1 | NANNY CAM (punishes installing many Programs) | READY RIG installs one Program before the encounter starts |
| **ECHO** | CONSENT FORM, DOORBELL CAM (LOW PROFILE cancels TRACE 1) | FORTRESSES, SMART LOCK, REPO DRONE | PROBE + BACKDOOR; SLOW DRIP rewards quiet layers |
| **RIOT** | FORTRESSES (SLEDGE), SMART LOCK (fast breaks) | REPO DRONE at high TRACE, TUMBLERS | LAY LOW to drop under 20 TRACE; BRUTE FORCE |
| **VECTOR** | Multi-ICE layers, THE HEARTH's supports | FIRMWARE UPDATE (PURGE ALL) | Break FIRMWARE UPDATE's [S1] first with RUNTIME ERROR |

---

## 10. Phase 3A decision record (all APPROVED, 2026-11-12)

1. **HALCYON** as the first corporation (consumer smart-home surveillance), and the three-corporation arc: TRACE → PULP → CORTEX (§1). — **APPROVED 2026-11-12 (ICE-001)**
2. **ICE design rules:** threat budget, tiers, type identities, one reactive ability maximum (§2). — **APPROVED 2026-11-12 (ICE-002)**
3. **New effects:** INSERT, PURGE ALL, +X STR (§3). — **APPROVED 2026-11-12 (ICE-003)**
4. **Bloatware:** SPAM (pay 1 BW to clear) and TRACER (+3 TRACE if held at end of turn) (§4). — **APPROVED 2026-11-12 (ICE-004)**
5. **The 12-ICE HALCYON roster** (§5). — **APPROVED 2026-11-12 (ICE-005)**
6. **Black ICE: HOUSE CALL** (no DEADLOCK) (§6). — **APPROVED 2026-11-12 (ICE-006)**
7. **Central Node: THE HEARTH** with SMART SPEAKER and THERMOSTAT (§7). — **APPROVED 2026-11-12 (ICE-007)**
8. **Encounter composition and CRED reserves** (working values) (§8). — **APPROVED 2026-11-12 (ICE-008)**; reserves **lowered by UPL-008**
9. **Opening Node: COOKIE BANNER** (ACCEPT ALL + REJECT ALL, BOOTING) (§8.4). — **APPROVED 2026-11-13 (OPEN-002)**
10. **REJECT ALL has one DEADLOCK** (§5.0): its pool is DEADLOCK · TRACE 3 · PULP 4 in 2 slots (the second DEADLOCK is removed). Reason: in playtest, the second DEADLOCK rotating into view looked like the first coming back unbroken (REEL-001). The DEADLOCK is in a slot on turns 1 and 3, so with BOOTING the earliest BREACH stays turn 3. Matches Core Rules §10.1a ("a main ICE that holds the only DEADLOCK"). — **APPROVED 2026-11-15 (REJECT-001)**. *Build: not yet applied; `godot/scripts/core/ice.gd` REJECT_ALL needs the third pool entry removed.*

**Next:** Phase 3B — card pools: shared reward cards and Rustler-specific cards, including cards for the virus strains SCRAMBLE, BLIND, LEECH and WORM.

### Later amendments (deck synergy and pacing, APPROVED 2026-11-15)

The designer approved `REDLINE_DECK_SYNERGY.md` (DSY-001 to DSY-014) and `REDLINE_PACING.md` (PACE-001 to PACE-010) as written, for the next build. **Where these amendments conflict with the text above, the amendments win;** the full rules are in those two docs.

| ID | Change to this document |
|---|---|
| PACE-002 | Pacing levers in order: reveal timing (TUMBLER rotation, VOID reveal), then more DEADLOCKs on more ICE (2 ICE / 2 DEADLOCKs early); support ICE may carry a DEADLOCK from Tier 2 on (§2.4, §8.1). — **APPROVED 2026-11-15** |
| PACE-005 | Threat budget (§2.1): PULP curves and ESCALATE count at their average over the stage's target turns. — **APPROVED 2026-11-15** |
| PACE-008 | Layers (§8.1): Tier 1 Nodes 1 layer; Tier 2 Nodes 1–2. CRED reserves per layer +50% (§8.2). — **APPROVED 2026-11-15** |
| PACE-010 | Every ICE layer gets a BREACH WORK score and REVEAL FLOOR; score the HALCYON slice first, from playtest 2. — **APPROVED 2026-11-15** |
| DSY-013 | New Tier 2 ICE **FREE TRIAL** (TUMBLER 4; whenever you REBOOT: INSERT 1 SPAM into your draw pile) (`REDLINE_DECK_SYNERGY.md` §8). — **APPROVED 2026-11-15** |
| ROT-001 sync | Remaining SIGYL ICE relabelled **TUMBLER**. Their subroutines are listed as before; **slot counts and pool order are not yet designed** for TUMBLERS outside the playtest slice. Until then, read each listed set as the pool. — designer instruction 2026-11-16 |
| TUMBLE-001 | **TUMBLE** (Core Rules §5.4): on every TUMBLER, a broken subroutine drops out and the unbroken ones slide into its place, the next one tumbling into the last slot. Applies to the slice TUMBLERS (ACCEPT ALL, REJECT ALL, CONSENT FORM, CAPTCHA) and FREE TRIAL. REJECT ALL keeps BOOTING; its slot reveal now speeds up with each break. — **APPROVED 2026-11-16** |
| MAP-TIER-001b | **Tier 2 build values** (designer 2026-11-28): the §5 Tier 2 table plus STR-001 (+2 STR) and FORM-002 (TRACE +2, PULP +1); reactive abilities held except DEADBOLT's STR floor; Tier 2 Nodes 1–2 layers, layer 2 = Tier 1 support + Tier 2 main (reserves: CRED-RESERVE-001). Built values: `godot/scripts/core/ice.gd`; record: Master Design MAP-TIER-001b. |
| CRED-RESERVE-001 | **Reserves rolled per run** (designer 2026-11-28): each layer round(base × 0.8–1.2); bases from §8.2 with PACE-008's +50% (Opening 23 fixed; Tier 1 15 / 23; Tier 2 23 / 30; Mini-Boss and boss stand-ins 53). Built: `IceDB.RESERVE`; record: Master Design CRED-RESERVE-001. |
| ICE-TYPE-002 | **FORTRESS revision** (designer 2026-11-29: high STR, 2–3 subroutines, DEADLOCK counts; Core Rules §5.1). Built playtest values: COOKIE WALL STR 9 · TRACE 2 ▸ PULP 2 · PULP 3 · DEADLOCK; AUTO-RENEW STR 9 · HARDEN 1 · PULP 2 + −1 BW · DEADLOCK ×2; TERMS OF SERVICE STR 11 · INSERT SPAM + PULP 2 · RETALIATE 2 · DEADLOCK ×2; SMART LOCK STR 12 · PULP 4 · DEADLOCK (split from one compound subroutine); PANIC ROOM STR 11 (subroutines unchanged); DEADBOLT STR 12 (floor 3, unchanged). MEMORY LANE left as briefed. Every ICE also has a RECHARGE period (RECHARGE-001). Built values: `godot/scripts/core/ice.gd`. |
