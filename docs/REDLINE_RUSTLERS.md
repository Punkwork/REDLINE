# PANOPTICON — RUSTLERS
**Version:** 0.1 (Phase 2 of the simplified redesign)
**Date:** 2026-11-12
**Status:** **APPROVED 2026-11-12.** All eight Phase 2 decisions (RUSTLER-001 to RUSTLER-008) were approved by the designer (§9). Builds on `REDLINE_CORE_RULES.md` v0.2 (approved).

**Current authority (CSA-ENFORCE-001b, designer 2026-12-01):** [cards.json](../godot/data/cards.json) owns starter membership, quantities, individual card rules, card parameters and Ghostware records. The generated tables below are read-only views. Strategy prose explains playstyle without independently defining mutable parameters or deck counts. [Core Rules](REDLINE_CORE_RULES.md) owns shared gameplay rules; historical decisions at the end of this document are provenance, not current specifications. Approved design and implemented behavior are distinct; consult canonical record status and the selected build for runtime claims.

**Goal of this phase:** four Rustlers who feel different from their first hand, each with a clear way to win and a clear weakness.

---

## 1. The four Rustlers at a glance

| Rustler | Playstyle | Signature Icepick | Weak against | ORIGIN Ghostware | Difficulty |
|---|---|---|---|---|---|
| **THE GENERALIST** | Balanced; an answer for everything | One of each type | Nothing in particular; nothing outstanding | **READY RIG** | ★☆☆ |
| **ECHO** | Quiet. Low TRACE, long encounters, more CRED | **HUSH** (TUMBLER) | FORTRESS, VOID | **LOW PROFILE** | ★★☆ |
| **RIOT** | Loud. Gets stronger at high TRACE, flirts with TRACERs | **SLEDGE** (FORTRESS) | TUMBLER, VOID | **REDLINER** | ★★★ |
| **VECTOR** | Viruses. Weakens every ICE over time | **STINGER** (VOID) | FORTRESS, TUMBLER (until infected) | **PATIENT ZERO** | ★★☆ |

**Shared starting stats:** see [Core Rules — Resources and turn lifecycle](REDLINE_CORE_RULES.md#2-resources) and its approved turn rules. Rustlers differ through their decks and ORIGIN Ghostware rather than separate base-stat definitions. Resource authority reconciliation remains part of CSA A13. **Own starting point (OPEN-003, designer 2026-12-01; ICE PROPOSED):** each Rustler has its own easiest first encounter, always offered on row 1: Generalist WELCOME MAT, ECHO PORCH LIGHT, RIOT GARDEN GATE (`REDLINE_ICE_CORP1.md` §8.4a; Core Rules §10.1a).

**Fallback design:** each specialized Rustler has a way to address off-type ICE. Consult the generated starter tables for the specific cards, costs, compatibility and restrictions; see [Core Rules §12](REDLINE_CORE_RULES.md#12-rustlers-new-structure) for the general design.

---

## 2. Virus strains (APPROVED 2026-11-12, RUSTLER-002)

Viruses were an OPEN subtype (TAX-001). This general rule lets different viruses have different effects without special cases.

1. **Every virus has a named strain.** Cards say which strain they place: **INFECT X [STRAIN]** puts X counters of that strain on target ICE. Each strain defines what its counters do.
2. **All strains count as virus counters.** An ICE with 2 ROT and 1 LEECH has 3 virus counters. Cards that refer to "virus counters" count every strain together; cards can also name a specific strain.
3. **Each strain works at one of three fixed timings:**

| Timing | When it applies |
|---|---|
| **Constant** | Always, while the counters are on the ICE |
| **Your turn** | At the start of your turn |
| **When this ICE acts** | During this ICE's part of the Corporation Response |

4. **Effects scale with the number of counters** of that strain on that ICE.
5. **Shared rules:** counters last until the encounter ends. **PURGE** (an ICE subroutine effect, reserved in MECH-004) removes all virus counters of every strain from that ICE. Targeted versions such as **PURGE ROT** may exist on stronger ICE.
6. **On screen:** each strain has its own icon and count on the ICE; tapping it shows the strain's effect.

### Starting strains

| Strain | Timing | Effect per counter |
|---|---|---|
| **ROT** | Constant | −1 STR (minimum 0) |
| **SCRAMBLE** | When this ICE acts | This ICE's PULP subroutines deal 1 less |
| **BLIND** | When this ICE acts | This ICE's TRACE subroutines add 1 less |
| **LEECH** | Your turn | Extract 1 CRED |
| **WORM** | Your turn (any time) | Remove 2 WORM from this ICE: break 1 of its subroutines, your choice (VIRUS-001) |

VECTOR's available starter and reward cards are defined in [cards.json](../godot/data/cards.json). The strain design supports defence, CRED generation and alternative breaks; availability must be checked against current card records.

> For PROBE's current effect and costs, consult its canonical card record and generated starter tables; the virus rules govern ROT.

---

## 3. THE GENERALIST

> *"A bit of everything. Enough of nothing."*

**Playstyle:** the tutorial Rustler. Has an Icepick for every ICE type, so no encounter is a dead end, but each Icepick needs boosting to handle stronger ICE. Good at learning the game; outgrown once you know it.

### Starter deck

<!-- GENERATED:starter rustler=GENERALIST -->
*Generated from `godot/data/cards.json` by `tools/csa/gen_card_docs.py`. Edit the card records, not this table.*

| Qty | Card | Type / tags | Cost | Effect |
|---:|---|---|---|---|
| 1 | **FORTRESS Icepick** | PROGRAM — ICEPICK (FORTRESS) | 1 BW, 1 RAM | STR 2. Boost: 1 BW → +1 STR. First break each turn free; then 1 BW per break. |
| 1 | **TUMBLER Icepick** | PROGRAM — ICEPICK (TUMBLER) | 1 BW, 1 RAM | STR 2. Boost: 1 BW → +1 STR. Break: 1 BW. |
| 1 | **VOID Icepick** | PROGRAM — ICEPICK (VOID) | 1 BW, 1 RAM | STR 2. Boost: 1 BW → +1 STR. Break: 1 BW. Whenever you break a subroutine, reveal one remaining concealed subroutine on that ICE. |
| 1 | **Basic Extractor** | PROGRAM — EXTRACTOR | 1 BW, 1 RAM | End of your turn: extract 3 CRED. |
| 1 | **CORTEX BUFFER** | PROGRAM | 1 BW, 1 RAM | Once per encounter, prevent 1 CORTEX. |
| 3 | **PULP Shield** | SCRIPT — CLOAK | 1 BW | +3 SHIELD. |
| 3 | **PROBE** | SCRIPT — EXPLOIT | 0 BW | Choose one: Target ICE: −2 STR this encounter. OR Target VOID: Reveal all hidden subroutines. Costs 1 additional BW for each PROBE already played on the target ICE this turn. |
| 1 | **GHOST SIGNAL** | SCRIPT — CLOAK | 1 BW | The first TRACE added in the next Corporation Response becomes 0. BURNED. |
| 1 | **SKELETON KEY** | PROGRAM — ICEPICK | 1 BW, 2 RAM | STR 0; its STR can't be raised. 2 BW: choose one ICE of any type whose STR is 0. Break up to 3 of its visible subroutines, then uninstall this. |
<!-- /GENERATED -->

### ORIGIN Ghostware — READY RIG
<!-- GENERATED:ghostware ids=READY_RIG -->
*Generated from `godot/data/cards.json` (`ghostware`) by `tools/csa/gen_card_docs.py`. Edit the Ghostware records, not this table.*

| Ghostware | Effect | Price |
|---|---|---|
| **READY RIG** | At the start of each ICE Node, choose one PROGRAM in your deck and install it for free. | never sold |
<!-- /GENERATED -->

It doesn't come from your hand, so your first hand stays full.

**Why:** the Generalist's weakness is setup time; installing Programs competes for RAM and BW. READY RIG is designed to make the initial setup smoother. See its generated ORIGIN record and the Core Rules for exact conditions and resources.

---

## 4. ECHO

> *"If they never notice you, you were never there."*

**Playstyle:** quiet. Avoids TRACE, which lets ECHO stay in encounters longer and extract more CRED than anyone else. Strong against TUMBLERS; has to pay heavily in BW to get past other ICE.

**Built-in tension:** most of ECHO's protection is CLOAK cards, and some VOID ICE (like WATCHDOG) get stronger every time a CLOAK card is played. Choosing when *not* to hide is ECHO's skill test.

### Starter deck

<!-- GENERATED:starter rustler=ECHO -->
*Generated from `godot/data/cards.json` by `tools/csa/gen_card_docs.py`. Edit the card records, not this table.*

| Qty | Card | Type / tags | Cost | Effect |
|---:|---|---|---|---|
| 1 | **HUSH** | PROGRAM — ICEPICK (TUMBLER) | 1 BW, 1 RAM | STR 0. Boost: 2 BW → +1 STR. Break: 1 BW. |
| 1 | **BORROWED CREDENTIALS** | SCRIPT — EXPLOIT | 1 BW, +3 TRACE | Choose a FORTRESS or VOID. This turn, HUSH can break its subroutines using normal Strength requirements, boosts and break costs. (+3 TRACE) |
| 1 | **Basic Extractor** | PROGRAM — EXTRACTOR | 1 BW, 1 RAM | End of your turn: extract 3 CRED. |
| 3 | **PROBE** | SCRIPT — EXPLOIT | 0 BW | Choose one: Target ICE: −2 STR this encounter. OR Target VOID: Reveal all hidden subroutines. Costs 1 additional BW for each PROBE already played on the target ICE this turn. |
| 3 | **PULP Shield** | SCRIPT — CLOAK | 1 BW | +3 SHIELD. |
| 1 | **SMOKESCREEN** | SCRIPT — CLOAK | 1 BW | +2 SHIELD. The first TRACE you gain during the next Corporation Response is reduced by 2. |
| 1 | **DEAD AIR** | SCRIPT — CLOAK | 0 BW | CACHE 1 card in your hand. |
| 1 | **GHOST SIGNAL** | SCRIPT — CLOAK | 1 BW | The first TRACE added in the next Corporation Response becomes 0. BURNED. |
| 1 | **PROCESS INTERRUPT** | SCRIPT — EXPLOIT | 0 BW | Target ICE: −1 STR this encounter. If its STR is 0, SUSPEND one of its subroutines. BURNED. |
| 1 | **DEFERRED EXECUTION** | SCRIPT — CLOAK | 0 BW | SUSPEND one subroutine. During the Corporation Response after the one in which it was suspended, that subroutine resolves twice if it remains unbroken. BURNED. |
| 1 | **CROSS SIGNAL** | SCRIPT — CLOAK | 0 BW | If you broke a subroutine on an ICE this turn, SUSPEND one subroutine on another ICE with lower STR. BURNED. |
<!-- /GENERATED -->

**Signature:** HUSH. **Fallback:** BORROWED CREDENTIALS (replaces BACKDOOR, ECHO-005).

*History (decision records in Master Design):* HUSH: BASIC-001 was STR 4 with a 1 BW boost; ECHO-002 STR 3 → 1; ECHO-004 → 0; ROT-001 SIGYL → TUMBLER. ECHO-001: PROBE and PULP Shield were 2 copies each. ECHO-003: SMOKESCREEN was 2 copies.

> **Historical decision record — ECHO-001 / ECHO-003 (2026-11-14):** SLOW DRIP left the starter deck for ECHO's reward pool (Common), making room for a 3rd PROBE and a 3rd PULP Shield. GHOST SIGNAL stays in the starter deck because it's a shared basic (BASIC-001); one SMOKESCREEN was removed instead.

### ORIGIN Ghostware — LOW PROFILE
<!-- GENERATED:ghostware ids=LOW_PROFILE -->
*Generated from `godot/data/cards.json` (`ghostware`) by `tools/csa/gen_card_docs.py`. Edit the Ghostware records, not this table.*

| Ghostware | Effect | Price |
|---|---|---|
| **LOW PROFILE** | Whenever you would gain TRACE, gain 1 less (minimum 0). | never sold |
<!-- /GENERATED -->


**Why:** LOW PROFILE supports a quieter approach, giving ECHO more opportunity to extract CRED. Larger TRACE threats can still matter; consult the generated ORIGIN record for the exact effect.

**How ECHO wins an encounter:** prioritize HUSH and Basic Extractor when useful, use PULP Shield and SMOKESCREEN to manage incoming threats, and weigh extraction against a timely BREACH. Against FORTRESS or VOID, plan PROBE, HUSH boosts and BORROWED CREDENTIALS together; DEAD AIR can help prepare the required hand. Use the generated starter table for exact quantities, costs and card effects, and [Core Rules](REDLINE_CORE_RULES.md) for extraction and encounter timing. ECHO-006 supersedes the historical BORROWED CREDENTIALS cost.

---

## 5. RIOT

> *"Subtle is for people with time."*

**Playstyle:** loud. RIOT trades surveillance risk for tempo. REDLINER rewards operating at elevated TRACE; the challenge is balancing that advantage against surveillance consequences. Fast encounters, low CRED, high risk. See the generated ORIGIN and Core Rules §7 for exact thresholds and effects.

### Starter deck

<!-- GENERATED:starter rustler=RIOT -->
*Generated from `godot/data/cards.json` by `tools/csa/gen_card_docs.py`. Edit the card records, not this table.*

| Qty | Card | Type / tags | Cost | Effect |
|---:|---|---|---|---|
| 1 | **SLEDGE** | PROGRAM — ICEPICK (FORTRESS) | 1 BW, 1 RAM | STR 2. Boost: 1 BW → +1 STR. First break each turn free; then 1 BW per break. Each break: +1 TRACE. |
| 1 | **SKELETON KEY** | PROGRAM — ICEPICK | 1 BW, 2 RAM | STR 0; its STR can't be raised. 2 BW: choose one ICE of any type whose STR is 0. Break up to 3 of its visible subroutines, then uninstall this. |
| 1 | **BRUTE FORCE** | SCRIPT — EXPLOIT | 1 BW, +4 TRACE | Break 1 subroutine on any ICE with STR 4 or less. (+4 TRACE) |
| 1 | **SHATTER** | SCRIPT — EXPLOIT | 1 BW, +3 TRACE | This turn, SLEDGE can break subroutines on target ICE of any type. At the end of your turn, SLEDGE drops to STR 0 for the rest of the encounter. (+3 TRACE) |
| 1 | **OVERLOAD** | SCRIPT — EXPLOIT | 0 BW, +2 TRACE | Target ICE: −2 STR this encounter. (+2 TRACE) |
| 4 | **PROBE** | SCRIPT — EXPLOIT | 0 BW | Choose one: Target ICE: −2 STR this encounter. OR Target VOID: Reveal all hidden subroutines. Costs 1 additional BW for each PROBE already played on the target ICE this turn. |
| 1 | **FEEDBACK** | SCRIPT — EXPLOIT | 2 BW | Target ICE: −1 STR this encounter for every 10 TRACE you have. |
| 1 | **ADRENAL SPIKE** | SCRIPT | 0 BW, +2 TRACE | Gain 1 BW. (+2 TRACE) |
| 3 | **PULP Shield** | SCRIPT — CLOAK | 1 BW | +3 SHIELD. |
| 1 | **LAY LOW** | SCRIPT — CLOAK | 1 BW | −3 TRACE. |
| 1 | **Basic Extractor** | PROGRAM — EXTRACTOR | 1 BW, 1 RAM | End of your turn: extract 3 CRED. |
<!-- /GENERATED -->

**Signature:** SLEDGE. **Fallback:** BRUTE FORCE.

*History (decision records in Master Design):* SHATTER: new in RIOT-002, redesigned in RIOT-003, kept at +3 TRACE by RIOT-004; readings confirmed 2026-11-17 (any one ICE of any type; STR 0 until the encounter ends). RIOT-002: OVERLOAD was 2 copies, PROBE 1, PULP Shield 2. BASIC-001: ADRENAL SPIKE was 2 BW; LAY LOW was −5. SMASH & GRAB (RIOT-005) left the deck under RIOT-006. SKELETON-KEY-001 (designer 2026-11-29): SKELETON KEY added (16 cards).

### ORIGIN Ghostware — REDLINER
<!-- GENERATED:ghostware ids=REDLINER -->
*Generated from `godot/data/cards.json` (`ghostware`) by `tools/csa/gen_card_docs.py`. Edit the Ghostware records, not this table.*

| Ghostware | Effect | Price |
|---|---|---|
| **REDLINER** | At the start of your turn, if your TRACE is 20 or more, gain 1 BW. | never sold |
<!-- /GENERATED -->


**Why:** REDLINER rewards managing elevated TRACE without triggering surveillance consequences. Every decision becomes "how much louder can I afford to be?" Consult the generated ORIGIN and [Core Rules §7](REDLINE_CORE_RULES.md#7-trace-new-at-100) rather than a separate BW or TRACE calculation.

**Balance watch (hypothesis):** measure RIOT's TRACE accumulation, TRACER frequency and encounter length with the actual starter deck. Compare the value of TRACE management through cards and DEAD DROP visits; do not assume a fixed pace.

---

## 6. VECTOR

> *"I don't break in. I wait for it to rot."*

**Playstyle:** infects ICE with viruses that lower STR over time, so off-type ICE eventually becomes weak enough to beat. Slow start, strong finish. Long encounters suit VECTOR, but PURGE ICE are its natural enemy.

### Starter deck

<!-- GENERATED:starter rustler=VECTOR -->
*Generated from `godot/data/cards.json` by `tools/csa/gen_card_docs.py`. Edit the card records, not this table.*

| Qty | Card | Type / tags | Cost | Effect |
|---:|---|---|---|---|
| 1 | **STINGER** | PROGRAM — ICEPICK (VOID) | 1 BW, 1 RAM | STR 0. Boost: 1 BW → +1 STR. Break: 1 BW. Each break also INFECTs 1 ROT on that ICE. |
| 1 | **RUNTIME ERROR** | SCRIPT — EXPLOIT, VIRUS | 2 BW, +1 TRACE | Break 1 subroutine on any ICE with 2 or more virus counters. (+1 TRACE) |
| 3 | **INJECT** | SCRIPT — EXPLOIT, VIRUS | 1 BW | INFECT 2 ROT. (Each ROT: −1 STR.) |
| 1 | **REPLICATOR** | PROGRAM — VIRUS | 1 BW, 1 RAM | Start of your turn: on every ICE with virus counters, add 1 counter of each strain already on it. |
| 1 | **OUTBREAK** | SCRIPT — VIRUS | 2 BW | Double the counters of every strain on target ICE. |
| 1 | **PROBE** | SCRIPT — EXPLOIT | 0 BW | Choose one: Target ICE: −2 STR this encounter. OR Target VOID: Reveal all hidden subroutines. Costs 1 additional BW for each PROBE already played on the target ICE this turn. |
| 2 | **PULP Shield** | SCRIPT — CLOAK | 1 BW | +3 SHIELD. |
| 1 | **Basic Extractor** | PROGRAM — EXTRACTOR | 1 BW, 1 RAM | End of your turn: extract 3 CRED. |
| 1 | **GHOST SIGNAL** | SCRIPT — CLOAK | 1 BW | The first TRACE added in the next Corporation Response becomes 0. BURNED. |
<!-- /GENERATED -->

**Signature:** STINGER. **Fallback:** RUNTIME ERROR.

*History (decision records in Master Design):* STINGER: BASIC-001 was 2.

### ORIGIN Ghostware — PATIENT ZERO
<!-- GENERATED:ghostware ids=PATIENT_ZERO -->
*Generated from `godot/data/cards.json` (`ghostware`) by `tools/csa/gen_card_docs.py`. Edit the Ghostware records, not this table.*

| Ghostware | Effect | Price |
|---|---|---|
| **PATIENT ZERO** | At the start of each encounter, choose an ICE: INFECT 1 ROT on it. *(VECTOR-001, 2026-11-14: was "on every ICE".)* | never sold |
<!-- /GENERATED -->


**Why:** PATIENT ZERO provides a targeted early infection, not a blanket infection of every ICE. VECTOR can build on that setup using its virus tools. See the generated ORIGIN for the precise effect.

**Design intent (VECTOR-001):** choosing the initial infection creates a tactical decision about which ICE to weaken first. The generated ORIGIN record owns the current behavior.

**How VECTOR wins an encounter:** establish infection with INJECT and REPLICATOR when available, choose where to use RUNTIME ERROR, and exploit weakened ICE with STINGER. OUTBREAK can accelerate the infection plan. Consult the generated starter table for exact costs, counter requirements and effects; the Core Rules govern virus and break legality.

---

## 7. Starter cards and the card pool

- **Starter membership and availability:** consult [cards.json](../godot/data/cards.json) for Rustler-specific and shared cards, starter membership and reward eligibility. The generated tables above are the readable starter views. General eligibility policy is in [Core Rules §3.1a](REDLINE_CORE_RULES.md).
- **Starter cards are the weakest cards** (Core Rules §3.1a, BASIC-001): every starter card has a clear upgrade in the reward pools, and Rustlers aim to stop drawing their original cards by the end of a run.
- **Card rewards (1 of 3; once per ICE Node since CORE-010):** proposed mix of **2 cards from the shared pool + 1 from the Rustler's own pool**, so every Rustler can branch out while staying recognizable. The pools themselves are Phase 3.

---

## 8. Unlocks and the Training Node

- **The Generalist is available from the start.** The Training Node is a Generalist-only tutorial, and its locked values were designed and frozen around the Generalist's deck.
- **Proposed unlock order:** ECHO after completing the Training Node; VECTOR after defeating the first corporation's Central Node; RIOT after defeating the second (RIOT is the hardest).
- Other Rustlers start runs at the first corporation, not the Training Node.

---

## 9. Historical Phase 2 decision record (approved 2026-11-12)

**Historical only:** the following original decisions and subsequent records preserve approval provenance. Their old values, deck sizes, timing and costs are not current definitions. Refer to the canonical sources at the top of this document for current data.

1. **The four Rustlers** and their identities: Generalist (balanced), ECHO (quiet), RIOT (loud), VECTOR (viruses) (§1). — **APPROVED 2026-11-12 (RUSTLER-001)**
2. **Virus rules:** named strains (ROT, SCRAMBLE, BLIND, LEECH, WORM), three timings, all strains count as virus counters, PURGE removes them (§2). — **APPROVED 2026-11-12 (RUSTLER-002)**
3. **Generalist ORIGIN — READY RIG:** start each ICE Node with one Program of your choice installed for free (§3). — **APPROVED 2026-11-12 (RUSTLER-003)**
4. **ECHO's deck and LOW PROFILE** (gain 1 less TRACE each time) (§4). — **APPROVED 2026-11-12 (RUSTLER-004)**
5. **RIOT's deck and REDLINER** (+1 BW per turn while TRACE is 20 or more) (§5). — **APPROVED 2026-11-12 (RUSTLER-005)**
6. **VECTOR's deck and PATIENT ZERO** (INFECT 1 ROT on every ICE at the start of each encounter) (§6). — **APPROVED 2026-11-12 (RUSTLER-006)**
7. **Rustler-specific starter cards**, and card rewards drawn **2 shared + 1 Rustler-specific** (§7). — **APPROVED 2026-11-12 (RUSTLER-007)**
8. **Training Node is Generalist-only**; unlock order ECHO → VECTOR → RIOT (§8). — **APPROVED 2026-11-12 (RUSTLER-008)**

**Next phase:** Phase 3 — Cards and ICE: the shared and Rustler card pools, the ICE roster for the first corporation (including PURGE ICE, Black ICE and the Tracer Bloatware), and the first Central Node.


## RIOT-005 — SMASH & GRAB extraction and paid uninstall/CACHE (historical approval, 2026-11-14)

**Historical only:** consult the canonical card record and current Core Rules for current card availability, parameters and timing.

Designer instruction: installation stays **1 BW / 1 RAM**. At each eligible Rustler end turn, extract **3 CRED**, subject to the existing reserve rules, and add **1 TRACE if current TRACE is below 20**. This replaces the former 8-CRED extraction.

During the Rustler turn, pay **1 BW** and uninstall SMASH & GRAB to the discard pile, immediately freeing its RAM. Choose **another card currently in the Rustler's hand**, not SMASH & GRAB, and CACHE it until **the end of the Rustler's next turn**. It survives current-turn cleanup and remains available on the next turn; CACHE expires after that turn's end-turn effects, before its Corporation Response. It then follows normal cleanup unless another retention effect applies. A layer transition does not consume or restart the duration. Node end still clears Node-specific CACHE under the normal rules. Playing or otherwise moving the temporarily CACHED card out of hand ends this temporary retention; future redraws do not inherit it.

The activated ability needs an installed source, 1 BW, and a hand target. If these are unavailable it does not spend BW or uninstall. The standard **0-BW unload without CACHE** remains available; it is distinct from this paid ability. An already indefinite CACHE effect is not shortened by the temporary effect. Other cards' existing CACHE behavior is unchanged.


## ECHO-005 — BACKDOOR replaced by BORROWED CREDENTIALS (historical approval, 2026-11-14)

**Historical only:** ECHO-006 supersedes the original payment and TRACE instructions below. Do not use the old payment, resource-availability or no-TRACE clauses as active rules. Current card text and parameters are in [cards.json](../godot/data/cards.json); current generated view is in §4.

Designer selected the BORROWED CREDENTIALS proposal and explicitly confirmed **1 BW + 8 CRED** (the 8 is CRED, not TRACE). *(Cost superseded by ECHO-006, designer 2026-11-30: **1 BW + 3 TRACE**, so ECHO can play it with no CRED; current cost in the generated ECHO table above.)* It is a **SCRIPT — EXPLOIT**, replacing ECHO's single BACKDOOR starter copy; the deck stays at 12 cards. It requires selecting a **FORTRESS or VOID ICE** when played. For the current Rustler turn only, **HUSH can break subroutines on that chosen ICE** using its ordinary Strength checks, boost costs and break costs. No subroutine is broken merely by playing the SCRIPT; hidden-subroutine, BOOTING, TOLL and other normal restrictions remain in force. HUSH retains its normal TUMBLER compatibility.

Both resources must be available, and target validation occurs before paying them or removing the card from hand. Missing/invalid targets or insufficient BW/CRED leave costs and the card untouched. A valid play pays **exactly 1 BW and 8 CRED**, puts the SCRIPT in discard, and does not add TRACE. The grant expires at this Rustler turn's end and does not persist between layers. It refers to the selected ICE object, so index changes do not redirect it. Separate successful copies can cover separate targets during that same turn. It can be played before installing HUSH, but the Rustler still needs HUSH installed and sufficient Strength/BW to actually break.

This replaces BACKDOOR's former 3-BW direct subroutine break on STR ≤3 ICE; that older effect is no longer in the starter card. Shared/reward-pool cards and other Rustlers' starters are unchanged.

### Later amendments (deck synergy and pacing, APPROVED 2026-11-15)

The designer approved `REDLINE_DECK_SYNERGY.md` (DSY-001 to DSY-014) and `REDLINE_PACING.md` (PACE-001 to PACE-010) as written, for the next build. **Where these amendments conflict with the text above, the amendments win;** the full rules are in those two docs.

| ID | Change to this document |
|---|---|
| DSY-009 | ~~ROT: "minimum 0" removed (§2); ICE STR can go below 0 (UNDERFLOW).~~ Withdrawn by ZEROED-001: ROT keeps "minimum 0" as printed in §2. — **APPROVED 2026-11-15; reversed 2026-11-16** |
| PACE-009 | Rustler watch list for longer encounters, especially RIOT's TRACE (`REDLINE_PACING.md` §8). — **APPROVED 2026-11-15** |
| ROT-001 sync | Remaining SIGYL labels changed to **TUMBLER** (ICE types, Icepicks, card text). No numbers changed. — designer instruction 2026-11-16 |
| ZEROED-001 | ICE STR can't go below 0; **ZEROED** keyword (once per ICE per encounter) joins RIOT's Phase 7 pool (`REDLINE_DECK_SYNERGY.md` §5.3a). — **APPROVED 2026-11-16** |


## PROBE-004a — Historical approval and implementation handoff (2026-11-27)

**Historical only:** the following is the approval-era record, including the then-pending reconciliation status. Current card data is in [cards.json](../godot/data/cards.json); consult current CSA evidence and HANDOFF for implementation status.
Confirms PROBE-004 and extends its authoritative wording across Architecture V2, not only the Core Loop build. PROBE is a STARTER SCRIPT — EXPLOIT, base cost 0 BW. Printed rules: **Choose one: Target ICE: −2 STR this encounter. OR Target VOID: Reveal all hidden subroutines. Costs 1 additional BW for each PROBE already played on the target ICE this turn.** Both modes share the same per-target, per-turn count across copies (0, 1, 2… BW); reset each turn. Reveal is available only on VOID with hidden subroutines; STR reduction does not reveal anything. Flavour: “The deeper you probe, the costlier it gets.” Supersedes conflicting older PROBE costs, automatic/top-only reveal and effect descriptions. Historical decisions remain historical. Claude Code follow-up: audit existing mode selection, engine, CardDB text, both UI paths and tests; reconcile discrepancies, verify both modes, shared cost, reset, invalid targets, cancellation and insufficient BW; run required Godot validation before committing code. Until validated, the existing CardDB description is known stale; no claim of runtime correction. Use approved wording in UI mockups.
