# PANOPTICON — CORE RULES
**Version:** 0.2 (Phase 1 of the simplified redesign)
**Date:** 2026-11-12
**Status:** **APPROVED 2026-11-12.** All nine Phase 1 decisions were approved by the designer (see §16). This document is now the **rules authority**, replacing the scattered rule entries in `REDLINE_MASTER_DESIGN.md` (see §15).

**Design goals for this version:** a player should be able to learn the rules in one Training Node; every number that matters should be visible on screen; runs should be short enough for "one more run."

**Already approved for this redesign (2026-11-12):** damage is **PULP + CORTEX only** (SyN removed); one clean Core Rules document becomes the authority; design is approved **per phase**.

> **Reading this draft:** Rules marked **[CHANGED]** differ from the current locked rules. Rules marked **[NEW]** fill something that was OPEN. Everything unmarked carries over from the existing locked design unchanged.

---

**Specialist design authorities (2026-12-02):** [Triggered Abilities](PANOPTICON_TRIGGERED_ABILITIES.md) (TRIGGER-AUTHORITY-001) and [Card Upgrades](PANOPTICON_CARD_UPGRADES.md) (UPGRADE-AUTHORITY-001). Core Rules retains domain mechanics and Node services; these specifications own general trigger and upgrade design.

## 1. The game in one paragraph

You are a **Rustler**, a hacker for hire, with your AI companion **NUL/REM**. A run takes you through the networks of **three corporations**. Each network is a map of **Nodes**. Most Nodes are guarded by **ICE**, defensive programs you get past by playing cards from your deck and using **Icepicks** to break their **subroutines**. Each corporation is a heist: infiltrate to its **Central Node**, a boss encounter, beat it and take the payload (there is no escape, MAP-003). Beat all three corporations to win the run. Reach 0 **VITAE** and the run is over.

---

## 2. Resources

| Resource | What it is | Start value | Resets |
|---|---|---|---|
| **BW** (bandwidth) | Spent to play cards and use Icepicks | 4 per turn | Refills each of your turns; unused BW is lost |
| **DRAW** | Cards drawn each turn | **6** *(DRAW-001: was 5)* | — reduced by CORTEX (§6) |
| **RAM** | Space for installed Programs | 4 | — Hardware can raise it |
| **VITAE** | Your health. 0 = run over | 30 | **[CHANGED]** Max VITAE starts at 30. Healing can't exceed Max VITAE. Cards and Ghostware can raise Max VITAE; raising it also adds the same amount to current VITAE (as in Slay the Spire) |
| **SHIELD** | Blocks incoming PULP | 0 | **[CHANGED]** One pool. Expires at the start of your next turn |
| **TRACE** | How close the corporation is to finding you | 0 of 40 | Resets when you enter a new corporation |
| **CRED** | Money, spent at the Black Market Uplink | **50** *(CRED-START-001, designer 2026-12-01; was 0)* | Kept all run |

**Screen rule [NEW]:** BW, VITAE, SHIELD, TRACE and CRED are always visible. RAM appears when you install something. DRAW shows as "Next draw: X" beside the deck.

---

## 3. Cards

### 3.1 Card types [CHANGED — one type per card on screen]

Every card shows **one type** on its frame:

| Type | How it works | Leaves play |
|---|---|---|
| **PROGRAM** | Install it: pay its BW and its **RAM** cost. It stays in play for the rest of the Node. Icepicks and Extractors are Programs. | Returns to your deck at Node end. You can **unload** it for 0 BW at any time in your turn; it goes to your discard pile. **[CHANGED]** This now applies to Hardware too (previously 1 BW to uninstall). |
| **SCRIPT** | Play it for its BW cost; it resolves once. | Goes to your discard pile. |
| **PROTOCOL** | Deploy it to your active **RACK** for its BW cost. Uses no RAM; no maximum simultaneous active Protocols. Active cards are outside hand, draw and discard piles and cannot be retrieved by recursion. | Expires to discard exactly once at encounter completion, per §3.1 lifecycle clarification below. |
| **BLOATWARE** | Junk cards the corporation puts into your deck. Each card says what it does. | Removed at Node end. |

Each card can also carry **tags**, shown under the type:
- **EXPLOIT** — attacks or weakens corporate systems.
- **CLOAK** — protects you or hides you.
- **ICEPICK (FORTRESS / TUMBLER / VOID)**, **EXTRACTOR**, **VIRUS** — what the card does. *(TUMBLER replaced SIGYL, ROT-001.)*
- **HARDWARE / SOFTWARE** — **[CHANGED]** now a flavour tag only. It has no rules effect unless a card specifically mentions it.

> Mapping from the old classifications: Executable → PROGRAM; Packet → SCRIPT; Protocol → PROTOCOL; Bloatware → BLOATWARE.

### 3.1a Starter cards are the weakest cards [NEW, BASIC-001 — structural rule]
- **Every card in a starter deck is the weakest version of its role** (the shared basics PROBE, PULP Shield, GHOST SIGNAL and Basic Extractor, and each Rustler's own starter cards). Every card a Rustler can earn or buy is slightly or much better.
- **Rustlers are trying to stop drawing their starter cards.** By the end of a good run, the deck should rarely draw an original card: rewards, purchases, Console Lab removal, DECOMPILE and FUSE all serve that goal.
- **Basic and starter cards are never offered** as rewards, at the Black Market Uplink, or by events. Only the reward pools are.
- **Design check:** every starter card must have at least one reward card that's a clear upgrade for the Rustler who starts with it. When one doesn't, weaken the starter card first (or make the ICE stronger), rather than raising rewards. The current audit is in `REDLINE_CARD_POOLS.md` §2.1.

### 3.2 Card states

- **CACHE:** a CACHED card stays in your hand at end of turn instead of being discarded. It stays until played or until the Node ends, **unless its card effect specifies an earlier expiry**. CACHED cards are extra; they don't reduce your DRAW. SMASH & GRAB's paid uninstall (RIOT-005) CACHES another hand card until the end of the Rustler's next turn; see `REDLINE_RUSTLERS.md` for the full approved effect.
- **DEAD CODE** *(TRACE-002)*: the card can't be played (TRACER, MEMORY).
- **PERSISTENT** *(TRACE-002)*: the card can't be BURNED (GARBAGE COLLECT, UNINSTALLER and the like can't choose it). It can still be discarded. TRACER is PERSISTENT.
- **BURNED:** the card is removed from play for the rest of the **Node**, across all its encounters (layers). When the Node ends it returns to your deck with everything else. *(BURNED-002, designer 2026-12-01; supersedes BURNED-001 / 001a of 2026-11-27, which made it the rest of the encounter.)* **Bloatware** never comes back: cleared SPAM disappears for good (BURNED-001b), and Bloatware BURNED any other way is removed too (interpretation to confirm).

---

## 4. Turn structure

*Reconciled 2026-11-28 with the build. Confirmed by the designer as the current rules: TURN-001 (the next hand is drawn at the **end** of your turn, before the Corporation Response), BW-001 (3 BW), BOOST-001 (boosts last the turn) and BREACH-001 (parting shot; the PARTING SHOT was retired by DEADLOCK-PAIN-001, 2026-12-02).*

**4.1 Start of your turn**
1. **TUMBLERS rotate** one step (not on your first turn of an encounter; §5.4).
2. Refill BW to **3** *(BW-001; was 4)*, minus any BW a DETAINER drained in the last Corporation Response (§5.5).
3. Resolve "start of turn" effects (including virus strains, §5.7).
4. Your SHIELD from last turn expires; "start of turn" SHIELD effects then apply.
5. **First turn of each encounter only:** draw cards equal to your DRAW (6, reduced by CORTEX, §6). On every later turn your hand was already drawn at the end of your previous turn (4.3).
6. **Resolve any DISCARD** that ICE dealt in the last Corporation Response: choose the cards from your hand. *(FIX-001.)*

**4.2 Your turn:** play cards, install Programs, deploy Protocols, use Icepicks, in any order. You can **boost an installed Icepick** at any time on your turn by paying its boost cost; a boost lasts **until that Icepick is uninstalled or the Node ends**, so it carries across turns and into deeper layers *(BOOST-002, designer 2026-11-29; supersedes BOOST-001's end-of-turn boosts)*. End when you choose by pressing **END TURN**.

**4.3 End of your turn** *(TURN-001)*
1. Resolve "end of turn" effects, in this order *(EXPOSED-001a, designer 2026-12-02; its EXPOSED check was retired by DEADLOCK-PAIN-001)*:
   1. **Extractors pay out** (§9.2). This happens on every turn, **the BREACH turn included**: a BREACH is rewarded with that turn's extraction.
   2. The other end-of-turn effects (for example TRACERs in hand); temporary CACHE durations count down.
2. Unused BW is lost.
3. If the encounter is BREACHED, go to **BREACH** below instead.
4. **Cleanup:** discard every non-CACHED card in your hand. There is no free HOLD choice (HAND-CLEANUP-001).
5. **Draw your next hand:** cards equal to your DRAW, added to any CACHED cards.
6. The **Corporation Response** follows (4.4). CORTEX it deals hits the hand you have just drawn (§6); DISCARD it deals waits for the start of your next turn (4.1.6).

**4.4 Corporation Response:**
1. **PURGE check** *(PURGE-001)*: if the virus counters on the encounter's ICE add up to the corporation's PURGE limit or more, it removes them all **instead of taking its turn**, and your turn begins (§5.7).
2. Otherwise each ICE acts in turn, **left to right**. Each unbroken subroutine **that is active** resolves **top to bottom**: on a TUMBLER only the subroutines in its slots (§5.4); on a VOID, subroutines 1 to N on its Nth response, face-down ones included (§5.6). Broken subroutines do nothing.
3. Your next turn begins (4.1), without a draw.

*Presentation (PLAY-001): the response takes at least 5 seconds; each subroutine flashes in turn, and its effects apply only as it flashes.*

**4.5 Cleanup timing [CHANGED by TURN-001]:** HAND-CLEANUP-001 put the cleanup after the Corporation Response and the draw at the start of the next turn. TURN-001 moves both before the response (4.3). HAND-CLEANUP-001's other rules stand: no free HOLD, base DRAW, card-granted CACHE.

**BREACH:** the moment every **DEADLOCK** subroutine in the encounter is broken, the encounter is **BREACHED**. This includes DEADLOCKs you haven't seen yet: a TUMBLER's hidden DEADLOCKs must each be broken as they rotate into a slot, and a VOID's once they have fired *(ROT-001, VOID-001)*. You can keep playing. When you press END TURN, end-of-turn effects resolve (your Extractors pay out, 4.3), the Corporation Response is skipped and **nothing fires: the encounter ends** *(DEADLOCK-PAIN-001, designer 2026-12-02; replaces BREACH-001's PARTING SHOT)*. Unbroken subroutines you skipped have already cost you every turn you stayed. Deployed Protocols expire (§3.1), your hand is discarded, and if more layers remain you choose to go deeper or leave (§8.2); otherwise the Node ends and you get its rewards (§9.1) **[CHANGED by CORE-010]**. Each new layer starts with a fresh draw (4.1.5).

**Defeat:** if VITAE reaches 0 at any moment, the run ends immediately.

> **Engine note:** The detailed timing rules for triggers, queues and snapshots (RULE-001 to RULE-143) remain the engine's specification wherever they don't conflict with this document. Players never need to read them. See §15.

---

## 5. ICE

### 5.1 Reading ICE

ICE is displayed as **NAME — TYPE — STR**, with numbered subroutines:

```
WHITE PICKET FENCE — FORTRESS — STR 3
[S1] PULP 5
[S2] DEADLOCK
```

- **Types** *(ICEBIBLE-001; see the ICE Rules Bible)*:
  - **FORTRESS** — **high STR and 2–3 subroutines, a DEADLOCK counting as one** *(ICE-TYPE-002, designer 2026-11-29; the HALCYON FORTRESSES were revised to match: `REDLINE_ICE_CORP1.md` Later amendments)*. Almost all PULP (the odd other effect; TRACE rare). Everything is visible and fires every response.
  - **TUMBLER** — where the quirks and puzzles happen. Its subroutines rotate through a few slots (§5.4), which is what lets a TUMBLER carry **more than two subroutines**. *(Replaced SIGYL, ROT-001.)*
  - **VOID** — where the deadly happens: **more deadly, generally more than two subroutines, but lower STR than a FORTRESS** *(ICE-TYPE-002)*. Its first subroutine starts revealed and the rest face-down (§5.6, VOID-002). VOID ICE are the main source of CORTEX damage, but any ICE can deal it.
  - *(WALL, CODE GATE and SENTRY were renamed by NAME-001.)*
- **STR** is the ICE's strength. Your Icepick needs equal or higher strength to break it.
- **RECHARGE** *(RECHARGE-001, designer 2026-11-29; a general ICE attribute)*: every ICE recharges on its own fixed schedule, **once every N Corporation Responses** (its Nth, 2Nth, 3Nth… response). On that response **none of its subroutines fire**, giving the Rustler a chance to reset. Weak ICE (Opening and Tier 1) recharge every **2 or 3** responses; Tier 2 ICE (and Black ICE and the Mini-Boss) every **4 or 5**. N is fixed for each ICE, the same every run, so it looks random at first but a player who meets an ICE often can learn it. It is still a Corporation Response for everything else: TUMBLERs rotate, VOIDs advance, PULP curves and HARDENING step, FOND MEMORIES counts; a PURGE or BLACKOUT turn isn't a response and doesn't count. There is no countdown, but **[CHANGED by RECHARGE-002, designer 2026-12-01]** on the Rustler's turn just before an ICE's recharge response, the ICE already shows **RECHARGING** (and its subroutines aren't counted as incoming), so the Rustler can plan the turn; it keeps showing it through that response. *(Was: shown only while it happened.)* Current values: the `recharge` field of each ICE in `godot/scripts/core/ice.gd`.
- The **main ICE** is always the right-most; support ICE sit to its left.
- Every encounter has at least one **DEADLOCK** somewhere.

### 5.2 Subroutine effects

| Effect | What happens |
|---|---|
| **PULP X** | Take X damage (SHIELD first, then VITAE). *(PULP-001, 2026-11-17: on a FORTRESS, X is rolled each time it fires: printed −2..+2, about 30% of rolls ±3 instead, never below 1. The roll is made ahead of time and shown, so the Rustler always knows the exact value before it fires.)* |
| **PULP (curve)** | *(PULP-002)* Take the next value of the subroutine's PULP curve (SHIELD first, then VITAE). The curve moves one step each Corporation Response the ICE goes through (a PURGE or BLACKOUT turn doesn't count) and loops after 9. **A · SEQUENTIAL:** 2, 3, 4, 2, 3, 4, 2, 3, 4 (27). **B · RANDOM:** 5, 3, 2, 6, 2, 3, 6, 2, 1 in a random order for each ICE (30); the ICE card shows its next value *(PULP-001, 2026-11-17: was "PULP ?"; curves do not roll)*. **C · HAMMER:** 4, 3, 4, 9, 3, 4, 3, 8, 2 (40). SCRAMBLE lowers it like any PULP. |
| **CORTEX X** | CORTEX damage X (§6): a random discard and a CORTEX counter per point. |
| **−X BW** | You have X less BW on your next turn. The DETAINER's signature (§5.5). |
| **DISCARD X** | Discard X cards of your choice **at the start of your next turn, after you draw** (FIX-001). |
| **TRACE X** | Add X to your TRACE meter (§7). |
| **DEADLOCK** | Blocks BREACH while unbroken. **The DEADLOCK is the pain** *(DEADLOCK-PAIN-001, designer 2026-12-02)*: every DEADLOCK shares its key with its ICE's **main threat** (e.g. `DEADLOCK + PULP = STR`), so it hurts every Corporation Response until it is broken, and breaking the key stops both. Any other keys are side threats or support. A key with DEADLOCK and another effect is a DEADLOCK subroutine. How the threat is chosen for each ICE: ICE Rules Bible. *(Retired: calls home, DEADLOCK-CALLS-HOME-001; EXPOSED, EXPOSED-001.)* |
| **GUARD X** *(GUARD-001, HEARTH-001, designer 2026-11-29)* | Protects one key on another ICE of the same encounter (linked to that ICE and its printed key, so it holds if Black ICE joins). A **successful break of the protected key while the GUARD key is active and unbroken** costs **one immediate PULP X** (normal damage: SHIELD first; the GUARD ICE's PULP modifiers apply). Breaking the GUARD first disarms it; breaking the GUARD ICE's other keys doesn't. GUARD never blocks a break and **never fires on its own**: not in a Corporation Response, not on a reveal, a failed or cancelled break, or a break of any other key. Where an action breaks several keys, GUARD is checked as the protected key's break resolves, in the existing order. On the final DEADLOCK it resolves **before** BREACH: a fatal hit ends the run with no BREACH. |
| **FORGET X** | X random non-CACHED cards in your hand go to the **bottom of your draw pile**. *(LUCIDA; added by ICE3-002, changed by ICE3-002a.)* |
| **AMPLIFY X** *(AMPLIFY-001, designer 2026-12-01; approved for playtesting; built for the ICE-PUZZLE-001 fixtures only, ICE-PUZZLE-001a)* | Continuous, breakable subroutine: while this subroutine is unbroken, the specified adjacent FORTRESS ICE gains +X STR. Breaking AMPLIFY immediately removes that bonus. It is not a recurring Corporation Response effect and does not accumulate STR each Response. | 
| **Exposure effects** *(PLAYTEST-ICE-001, Claude Code design 2026-12-03 from the designer's 2026-12-02 session record; experimental, built for the playtest roster, awaiting approval)* | **PULP X per TRACER**: X for each TRACER in your deck (hand, draw and discard piles). **PULP = TRACE ÷ X**: your current TRACE divided by X, rounded down. **Penetration rider**: a TRACE follow-up worth X per point of TRACE that got through (TRACE-TERM-001a), so prevention also reduces it. **TRACE X · at 40**: its follow-up happens only if your TRACE is at 40 after it. **Lose X CRED** (floored at 0; optionally X per TRACER). **UNLOAD X**: X random installed Programs go to your discard pile. Values are on the ICE records in `godot/data/ice.json`. |
| Others | Printed on the ICE: strengthen other ICE, insert Bloatware, and so on. |

One subroutine can have more than one effect (e.g. `[S1] PULP 4 + DEADLOCK`). Breaking it stops all of them.

**AMPLIFY-001 example (playtest, not a card assignment):** `AMPLIFY 2 — While this subroutine is unbroken, adjacent FORTRESS ICE has +2 STR.` The purpose is to let the Rustler attack a weaker support to reduce the strength of a tougher ICE. Target selection where several adjacent FORTRESSES qualify, interaction with TUMBLER rotation and RECHARGE, and multiple simultaneous AMPLIFY sources remain interpretations to confirm before implementation. No other subroutine timing rules change. *(ICE-PUZZLE-001a, designer 2026-12-01: for the Puzzle 01 fixtures only, the target is the explicitly linked adjacent FORTRESS; the bonus holds through the AMPLIFY ICE's RECHARGE; STR reduced below 0 while amplified isn't banked; WARY/LETHAL compare with printed STR. The fixtures show both keys at once, so rotation and multiple sources don't arise. These answers aren't general rules.)*

### 5.3 Breaking subroutines

1. Install an **Icepick** matching the ICE's type.
2. Its **STR must be at least the ICE's current STR.** Boost it if needed: each Icepick lists its boost cost. Boosts last until the encounter ends.
3. Pay the Icepick's **break cost** to break one subroutine.
4. **You can only break what you can see:** a TUMBLER subroutine must be in a slot, and a VOID subroutine must have been revealed. Cards that break subroutines (BRUTE FORCE, RUNTIME ERROR…) follow the same limits.

You can also **lower ICE STR** with cards like PROBE (−2 STR for the rest of the encounter).

**STR floor [ZEROED-001]:** ICE STR **can't go below 0**. A reduction that would take it lower takes it to 0 and the rest is lost, so the STR shown is the real STR. If the ICE gains STR later, it rises from 0. (ROT is the exception: spare ROT counters stay on the ICE and keep holding it at 0, §5.7.)

**ZEROED [ZEROED-001]:** a card that says **ZEROED: [bonus]** gives that bonus if it takes target ICE from above 0 STR to 0. **Each ICE can be ZEROED only once per encounter:** the first time its STR drops to 0, from any cause, uses up its ZEROED, and the bonus happens only if the card that did it prints ZEROED. An ICE that starts at 0, or that can't be reduced below a floor above 0, can't be ZEROED. A ZEROED ICE shows a marker for the rest of the encounter.

**Screen rule [NEW]:** when you drag an Icepick onto an ICE, the game shows the **total BW needed** to break each subroutine from the current state, including boosts and STR reductions. Players should never have to do this sum themselves.

### 5.3a SUSPEND [NEW, SUSPEND-001; designer-authorized for playtesting 2026-12-01]

**This section is the single authoritative definition of SUSPEND.** Individual cards' costs, conditions and extra consequences live in `godot/data/cards.json`; presentation lives in the UI Design Bible; playtest objectives live in the Experimentation Bible. Other documents refer here instead of restating it. SUSPEND is independent of BYPASS (SUSPEND-005).

SUSPEND temporarily disables one ICE subroutine **without breaking it**.
1. **Duration.** A suspended subroutine does not resolve during the **next Corporation Response** (the game's only name for that phase; designer 2026-12-01). The suspension ends at the end of that Corporation Response, and the subroutine is active again. A Corporation Response skipped by BLACKOUT or replaced by a PURGE still counts as that response, and the suspension still ends. On an ICE that is recharging (RECHARGE-001) nothing fires anyway, and the suspension still ends with that response.
2. **BREACH.** If the Rustler BREACHes before that response, the encounter ends and the suspension with it. *(SUSPEND-001a's PARTING SHOT case was retired with the PARTING SHOT, DEADLOCK-PAIN-001.)*
3. **Eligibility.** Only a **revealed, active, unbroken** subroutine may be suspended: a TUMBLER key in a slot, any FORTRESS key, a VOID key that has been revealed. The same visibility limits as breaking apply (§5.3). A key with **DEADLOCK** in it can't be suspended. Keys that never fire on their own (GUARD, AMPLIFY) can't be suspended either, because suspending them would do nothing *(confirmed by the designer 2026-12-01, SUSPEND-001a)*. A subroutine that is already suspended, or one carrying a deferred double resolution, can't be suspended again.
4. **Not a break.** SUSPEND doesn't count as breaking: it triggers nothing that a break triggers (GUARD, SALVAGE, the VOID ICEPICK reveal, TUMBLE, break counts or "if you broke" conditions). It doesn't satisfy DEADLOCK and doesn't count toward BREACH.
5. **Breaking a suspended subroutine** works normally and ends the suspension; a broken subroutine stays broken.
6. **Scope.** SUSPEND is allowed in every encounter, including final layers, the Mini-Boss and the Central Node. Suspension lasts at most to the end of its encounter: a new encounter (the next layer, or the next Node) starts with nothing suspended.
7. **BURNED (SUSPEND-002).** Every Rustler card that directly applies SUSPEND carries **BURNED** at the end of its text and follows the BURNED lifecycle in §3.2 (BURNED-002: out for the rest of the Node). There's no separate exhaust rule.
8. **STR.** Conditions that compare STR use the ICE's **current** STR (every modifier included). STR never goes below 0 (§5.3, ZEROED-001).
9. **Deferred double resolution.** A card may defer a suspended subroutine's resolution (DEFERRED EXECUTION). It skips the next Corporation Response as above. In the Corporation Response after that, if it is still unbroken and active, it resolves **twice**, as two separate resolutions (each one meets SHIELD, TRACE reductions and passive effects as normal), not one doubled value. Breaking the subroutine, a BREACH, or the end of the encounter cancels the deferred resolution. A deferred subroutine can't be suspended again, and deferrals don't stack. If its ICE is recharging in that response, it doesn't fire and the deferral ends.

### 5.4 TUMBLER rotation [NEW, ROT-001]

- A TUMBLER has a **pool** of 1–8 subroutines and fewer **slots**. Only the subroutines in its slots are active; the rest are **face-down** (the card shows how many).
- **Conveyor:** at the start of each of your turns after the first, the window moves one step: slots showing S1-S2-S3 then show S2-S3-S4, then S3-S4-S5, wrapping round. The newly revealed set is what fires when you end that turn, so you only learn the response at the start of your turn.
- **TUMBLE [TUMBLE-001]:** a broken subroutine **drops out of the pool** for the rest of the encounter. When you break a subroutine that's in a slot, the unbroken subroutines in the slots after it **slide back one slot** to close the gap, and the **next unbroken subroutine in pool order tumbles into the last slot**, face up (wrapping round the pool, skipping broken ones). A subroutine that tumbles in is **active at once**: you can break it this turn if you can pay, and if you don't, it fires in this turn's Corporation Response. Each turn's conveyor step then moves through the **unbroken subroutines only**.
- **Running out:** once a TUMBLER has no more unbroken subroutines than slots, they all show, rotation stops, and any spare slots stay empty.
- **Edge cases:** card breaks (BRUTE FORCE, RUNTIME ERROR, NULL POINTER…) and WORM breaks tumble the same way. A DEADLOCK ×N only drops out when its last break lands. BOOTING still applies to a DEADLOCK that tumbles in early. A TUMBLER with nothing left to tumble in just shows fewer subroutines.
- *Example:* CAPTCHA (2 slots of 5: DISCARD 1 · DEADLOCK · PULP 6 · DEADLOCK · TRACE 3) shows DISCARD 1 · DEADLOCK on turn 1. Break the DEADLOCK and PULP 6 tumbles into slot 2: break it too, and the second DEADLOCK tumbles in. Every break shows you something new, and sometimes pulls a worse subroutine into this turn's response.
- TUMBLERS carry **several DEADLOCKs**, which must each be broken while in a slot (§4 BREACH).
- *Presentation (REEL-001):* each slot is a slot-machine reel that spins on rotation; slots are labelled with the subroutine they hold ("SLOT 2 · S1").

### 5.5 Subtypes and passive abilities [NEW, DET-001 and PASSIVE-001]

- **Subtypes** give ICE a personality and a home for **passive abilities**: rules that apply all encounter without a subroutine firing. The full list, power ranking and guardrails are in the **Ice Passive Abilities** doc; the personalities are in the **ICE Rules Bible**.
- **DETAINER** (TUMBLER subtype, LOCKED): about 1 TUMBLER in 5. Its **S1 is always −1 BW** (you have 1 less BW next turn). **At most 1 DETAINER per encounter.**
- **Passives in the playtest slice:** TOLL (breaks cost +1 BW, except the DEADLOCK), SEQUENCED (break left to right), HARDENING (+1 STR after each response, max +3), ~~RELAY~~ (deprecated 2026-11-17, DEPRECATE-001), TRIPWIRE (each break +1 TRACE), WATCHER (each CLOAK card +1 TRACE), BOOTING (DEADLOCKs unbreakable before your 3rd turn).
- **Guardrails:** at most one passive per ICE, at most two passive ICE per Tier 1 encounter; Black ICE have none.

### 5.6 VOID reveal [NEW, VOID-001]

- **[CHANGED by VOID-002, designer 2026-12-01]** A VOID starts **each encounter** with its **first subroutine revealed**, so it can be broken before it fires; its other subroutines start **face-down**. Its 1st Corporation Response fires subroutine 1; the 2nd fires subroutines 1 and 2 (subroutine 2 revealed as it fires); and so on until all fire every response. *(Was: every subroutine started face-down, subroutine 1 revealed as it first fired, VOID-001.)*
- **[CHANGED by VOID-003, designer 2026-12-05, Playtest 25]** What a VOID's next response will fire is **face up on the Rustler's turn**: at the start of each Rustler turn, every subroutine the VOID's next response fires is revealed, so it can be broken or prepared for before it fires. A recharge response still counts as one of the VOID's responses, so after a recharge the next subroutine is revealed too. (Was: revealed only as it fired, so a VOID that recharged could reveal several at once and hit with all of them.) A PURGE or BLACKOUT turn still reveals nothing new.
- A revealed subroutine stays revealed for the encounter; face-down ones can't be broken.
- The response preview shows a face-down firing as "? (hidden)". Black ICE HOUSE CALL is a VOID and follows the same rule from the moment it joins, except that joining isn't the start of an encounter: it joins with every subroutine face-down and reveals its first when it sets up (§7, TRACE-002).

### 5.7 Virus counters and the corporation PURGE [NEW, RUSTLER-002 and PURGE-001]

- **Strains** (placed by INFECT): **ROT** −1 STR each (minimum 0; spare ROT keeps the ICE at 0 if it gains STR, §5.3); **SCRAMBLE** this ICE's PULP −1 each when it acts; **BLIND** this ICE's TRACE −1 each when it acts; **LEECH** extract 1 CRED each at the start of your turn; **WORM** on your turn, at any time, remove 2 WORM counters from an ICE to break 1 subroutine on that ICE of your choice (normal break rules apply: it must be active or revealed, not locked by BOOTING, and SEQUENCED order is respected; it needs no Icepick, ignores the ICE's STR, costs no BW (TOLL doesn't apply) and can only be used on your turn) *(VIRUS-001)*.
- **PURGE:** at the start of its turn the corporation counts every virus counter on the encounter's ICE. At or above its **PURGE limit** it removes them all instead of taking its turn. **HALCYON: limit 10, +5 after each purge** (10 → 15 → 20), reset each encounter. The limit is **never shown** to the Rustler.
- A PURGE or BLACKOUT turn isn't a Corporation Response: TUMBLERS still rotate (your turn starts), but VOIDS reveal nothing new, HARDENING doesn't grow and PULP curves don't advance.

---

## 6. Damage [CHANGED — two types]

| Damage | Effect | Blocked by |
|---|---|---|
| **PULP X** | Lose X VITAE. | SHIELD, point for point. |
| **CORTEX X** | For **each point**: discard **one random card** from your hand at once, and gain **one CORTEX counter**. Each counter is −1 DRAW for every later draw (DRAW can't go below 1). *(CORTEX-001.)* | Only cards that specifically say they prevent CORTEX. A prevented point does neither. SHIELD doesn't block it. |

**Removing CORTEX:** all CORTEX counters are removed when you move to the next corporation. The Uplink Clinic (§8.3) removes them earlier, for CRED; nothing else restores CORTEX at a Node. Ordinary cards cannot remove CORTEX; it should stay frightening.

**CORTEX-001 [CHANGED 2026-11-28]:** CORTEX hurts twice: the hand you hold now (a random discard per point) and every hand after (the counters). The discard is immediate; it can take any card in your hand, CACHED cards included (designer-confirmed 2026-11-28). With too few cards in hand, discard only what is there: **no overflow damage**, and the counters are still added. Because you draw before the Corporation Response (§4.3), CORTEX from a response hits the hand you have just drawn. *(History: the 2026-11-12 redesign made CORTEX counters only, with no discard; CORTEX-001 brings back a discard, random and one per point, still without overflow. SyN damage stays removed; effects that make you choose discards say so directly, like "DISCARD 2.")*

**If one effect deals both:** apply CORTEX first, then PULP.

**[NAME-001]** CORTEX is the damage formerly named VOID: the same counters and rules, renamed. It is **not** the removed SyN, and the SyN overflow rules (RULE-126 to RULE-128) stay void.

---

## 7. TRACE [NEW at 100%]

**TRACE terminology (TRACE-TERM-001, designer 2026-12-02).**
- **Incoming TRACE:** the original amount attempted by a TRACE effect, before prevention.
- **TRACE prevention:** the amount of incoming TRACE neutralized by applicable reductions or prevention.
- **TRACE penetration:** the amount of incoming TRACE that successfully gets through the Rustler's defences after prevention.
- **TRACE consequence:** an effect triggered by successful TRACE penetration. A printed consequence may use a fixed value, a value proportional to penetration, or a condition on the resulting TRACE meter.

**TRACE-TERM-001a (approved by the designer, 2026-12-02):** TRACE penetration is independent of the current TRACE meter and is never limited by the meter's remaining capacity. All penetrating TRACE counts toward proportional TRACE consequences. Zero penetration means no TRACE-dependent consequence. Determine incoming TRACE, apply prevention (including any successful spoof), determine penetration, increase the meter (maximum 40), resolve TRACE-dependent consequences using penetration and any printed meter condition, then resolve passive game effects. At 40 TRACE, apply persistent exposure (TRACE-003) as specified below; no automatic reset. Higher accumulated TRACE must not itself reduce penetration or its consequences.

**Tier 2 TRACE subroutines (ICE-SUB-EXP-001b/c, amended by TRACE-TERM-001a).** Standard TRACE adds penetrating TRACE to the meter, then resolves its printed TRACE-dependent consequence if penetration is positive. Threshold TRACE does the same, but its rider also requires the resulting meter to be above 20. Spoofable TRACE gives the Rustler a choice to cancel the whole TRACE attempt and its TRACE-dependent consequence for 3 CRED per point remaining after reductions, independently of meter capacity. Payment prevents the full remaining amount; declining resolves the gain and any eligible consequence. When the amount remaining is zero, no TRACE-dependent consequence occurs regardless of payment. Independent effects on the same key resolve separately. A printed consequence may scale with penetration (e.g. TRACE 5, PULP equal to penetration).


- TRACE is a meter from **0 to 40**. ICE, Bloatware and some of your own cards add TRACE.
- **50% (20 TRACE):** a warning mark. Nothing happens automatically, but some cards check "while TRACE is 20 or more."
- **100% (40 TRACE): persistent exposure (TRACE-003, designer 2026-12-02).** Reaching 40 during an encounter generates one random TRACER from the current corporation's TRACER pool. Each subsequent TRACE attempt with positive penetration while already at 40 generates one additional random TRACER. The meter remains at 40; only an actual TRACE reduction or corporation transition reduces it. A fully prevented attempt generates none. Resolve printed subroutine consequences first, then add the selected TRACER to the existing draw pile and shuffle that pile (TRACE-002a); hand and discard are untouched. No strikes or LOCKDOWN. The existing deferred threshold at encounter start remains; handling repeated outside-encounter attempts at 40 requires confirmation (built for the playtest: at most one TRACER waits, an interpretation to confirm, PLAYTEST-ICE-001).
- **Subroutine timing (ICE-SUB-EXP-001a).** Finish resolving the current subroutine, including its printed conditions and consequences, before applying any passive game effect it triggered. For TRACE, determine penetration independently of the meter, update the meter (maximum 40), and resolve any TRACE-dependent consequence only if penetration is positive, using full penetration for proportional effects and the updated meter for printed threshold conditions (TRACE-TERM-001a). Then apply the 40-TRACE consequence above, before resolving the next subroutine. “Passive game effect” is the working term for an automatic consequence of the game rules. Passive effects on cards follow their own timing.
- **TRACER family (TRACE-003):** corporation-specific Bloatware with DEAD CODE and PERSISTENT. TRACERs remain in the deck across Nodes within the current corporation, may be discarded, cannot be played or BURNED, and are removed at corporation transition or by an explicitly eligible removal effect such as NEW IDENTITY. Each card specifies its own activation timing and consequence. The previous single TRACER profile is superseded as the universal rule. The 18 TRACER card records are in `godot/data/cards.json` (tag `TRACER`, pool by `corp`; experimental). HALCYON's six are built for the playtest and act **at END TURN while in hand** (PLAYTEST-ICE-001, designer 2026-12-03, for this playtest only; ACTIVITY REPORT's TRACE can reach 40 like any TRACE but never adds a TRACER, PLAYTEST-ICE-001a); IRONWATCH's and LUCIDA's twelve are not built, shown in [Card Pools §7A](REDLINE_CARD_POOLS.md#7a-corporate-tracer-pools-trace-003--never-rewards); Master Design TRACE-003 records the approval. Black ICE deployment retains its existing setup and no-deployment-after-BREACH restrictions.
- **Black ICE** has no DEADLOCK (`REDLINE_ICE_CORP1.md` §6). **On the Corporation turn after it joins, it sets up:** it reveals its first subroutine, which activates it. Nothing of it fires that turn; it fires from the next Corporation turn.
- TRACE stays with you through the whole corporation and resets when you enter the next one.
- **DEAD DROP's WIPE TRAIL** (−20 TRACE) and cards like GHOST SIGNAL help you stay below 40.

> Historical single TRACER profile and HOUSE CALL: `REDLINE_ICE_CORP1.md` §4 and §6. TRACE-003 governs the new TRACER family.

---

## 8. Nodes and encounters

### 8.1 ICE Nodes

- An ICE Node has **1 to 3 encounters** ("layers"), each with its own ICE.
- **At the start of the Node:** shuffle your whole deck and draw.
- **Between layers:** Programs and CACHED cards stay; Protocols expire to discard per §3.1 lifecycle clarification; everything else in hand is discarded; draw a fresh hand.
- **At the end of the Node:** everything returns to your deck.

### 8.2 Leaving early [NEW]

After you BREACH a layer that isn't the last, choose:
- **Go deeper:** take on the next layer and its CRED reserve. You must BREACH the final layer to earn the Node's card reward (§9.1; CORE-011).
- **Leave the Node:** keep banked CRED, but receive **no card reward** and no Node completion reward. Perform normal Node cleanup and move forward to choose your next Node. **CORE-011 supersedes the former early-exit card reward.**

*(TRACE-002: there is no LOCKDOWN any more, so leaving early is always allowed.)*

**JACK OUT CAP [CHANGED]:** use it **during** an encounter to escape immediately, as if you'd left after BREACH. You **move forward**, not back. This keeps the run strictly forward-only and fixes the old conflict with JACK OUT retreating. JACK OUT gives −5 TRACE and has timing limits (not during the Corporation Response, while a Black ICE has an unbroken subroutine, at the Central Node, **on a Node's last layer** (JACKOUT-LAST-001), or after BREACH; the LOCKDOWN limit went with TRACE-002): see `REDLINE_UPLINK_AND_CAPS.md` §2.1 (UPL-003).

### 8.3 Other Nodes: the Node authority (NODE-AUTHORITY-001)

<a id="node-authority"></a>**This section is the single current definition** of Node categories and identities, primary Node purposes, functional boundaries, permitted and prohibited Node services, which services belong to which Node, the exceptions to Node specialization and how Node functions relate (NODE-AUTHORITY-001, designer 2026-11-27; AGENTS.md / CLAUDE.md §7). Other docs refer here; they don't restate it. Change Node purposes here and nowhere else, and record the decision in Master Design. Where the map puts each Node is §10 (MAP-003e, MAP-003f), not this section.

**Functional sovereignty.** Each Node has one distinct primary function and strategic identity. A service belongs to a Node by its **mechanical purpose**, not by how it is paid for, how it looks or how the story justifies it. No Node may offer predictable access to a function that belongs exclusively to another Node without explicit designer approval.

<a id="node-table"></a>
| Node | Exclusive primary function | Services (current) | Never offers |
|---|---|---|---|
| <a id="node-uplink"></a>**Black Market Uplink** | **Commerce** | Buy cards, CAPS and Ghostware with CRED (stock, prices and transactions: `REDLINE_UPLINK_AND_CAPS.md`, UPLINK-SPEC-001). Every Uplink has a **Clinic** counter: specialized neurological repair that removes **CORTEX only**, 30 CRED per counter, 25% off the total when removing 2 or more in one visit, rounded up (2 = 45, 3 = 68, 4 = 90; CLINIC-001). The Uplink pricing layers (market variability, TRACE premium, Identity Verification; ECON-TRACE-001, ECON-MARKET-001, UPL-IDENTITY-001) apply to Uplink transactions only. | VITAE restoration (the Clinic never restores VITAE); standalone card removal (no WIPE); REFACTOR, PATCHWORK, FUSE or any other deck engineering; dedicated TRACE reduction |
| <a id="node-console-lab"></a>**Console Lab** | **Deck engineering** | Choose one per visit: **a PATCHWORK upgrade** (free; FUSE offered where eligible: `REDLINE_UPGRADES_EVENTS_ESCAPE.md` §1), or **permanently remove 1 card** from your deck: 50 CRED the first time in a run, +25 each further use that run (50, 75, 100…), once per visit. **HARDWIRED** cards can't be removed. The Uplink pricing layers don't apply to Console Lab services. REFACTOR is the collective name for the Lab's modification services. Modification eligibility, repeat limits, recursive fusion, cross-modification, scaling and costs await their own review (NODE-PURPOSE-001). | Card purchases; VITAE or CORTEX recovery; TRACE reduction |
| <a id="node-safehouse"></a>**SAFEHOUSE** | **Physical recovery** | Choose one free service per visit: **PATCH UP** restores 30% of maximum VITAE, capped at maximum; **FORTIFY** raises maximum VITAE by 6% and current VITAE by the same amount, cumulative for the run, no further cap. Both round to the nearest whole number. The FIELD MEDIC Ghostware adds its healing here. | Card upgrades or other deck engineering; TRACE reduction |
| <a id="node-dead-drop"></a>**DEAD DROP** | **Surveillance evasion** | Choose one free service per visit: **WIPE TRAIL** lowers current TRACE by 20 (not below 0); **GHOST TRAIL** halves incoming TRACE throughout the next ICE Node, all its encounters included; it persists through non-combat Nodes in between and ends when you leave that ICE Node. Fractional TRACE rounding, stacking and edge cases are still open. | VITAE recovery or other physical healing; card services |
| <a id="node-signal-unclear"></a>**SIGNAL UNCLEAR** | **Discovery** | An unknown event: uncertainty, unexpected opportunities, decisions and risks (catalogue: `REDLINE_UPGRADES_EVENTS_ESCAPE.md` §3). Events may overlap other Nodes' functions **incidentally**, e.g. DATA PURGE (remove 1 card for +7 TRACE or −5 VITAE; UPL-006a) or BLACK CLINIC. Event balance is reviewed separately. | Predictable substitutes for another Node's dedicated service |
| <a id="node-easter-egg"></a>**EASTER EGG** *(EASTER-EGG-001)* | **A gift** | The Rustler receives **1 random Ghostware** they don't already own (from the general Ghostware pool the Uplink sells). Taking it is **mandatory**: the Rustler clicks it to receive it, it joins their Ghostware, and they return to the map. Shown in the corporation's **friendly** room (HALCYON: `BG_HALCYON_CENTRAL.png`). At most **twice** on a corporation's map; on the **HALCYON** map it is mandatory at **row 10**, just after the Sentry (§10.1). | Purchases; card services; VITAE, CORTEX or TRACE services |
| **Central Node** | Boss encounter (the **CENTRAL INTELLIGENCE** to the player, MAP-UI-002) | The corporation's boss encounter (§10). | — |

<a id="node-boundaries"></a>**Boundaries and exceptions**
- **Specialization governs dedicated Node services, not every source of an effect.** The Console Lab is the only non-combat Node with dedicated, predictable standalone card removal. That doesn't remove DECOMPILE (DSY-003, on the card reward; its mechanics, eligibility and timing are unchanged), incidental removal in approved SIGNAL UNCLEAR events, or removal inherent in approved modification mechanics such as FUSE. Card and Ghostware effects are not Node services.
- **CORTEX repair and VITAE recovery are different functions:** CORTEX belongs to the Uplink Clinic (§6), VITAE recovery to the SAFEHOUSE.
- **Rewards for clearing ICE Nodes** offer no deck-engineering service (§9.3).
- **Environmental features** carry no service unless approved. The Uplink's CRT terminal artwork is decoration; its future interactive purpose hasn't been approved.
- **Structured Node records** (a data file for Nodes) are not part of this decision; they're a candidate for review after CSA-07.

Non-ICE Nodes don't shuffle or reset your deck.

---

## 9. Rewards and economy

### 9.1 Card reward at the end of each ICE Node [CHANGED by CORE-010]
1. CRED your Extractors earned is banked the moment it's paid, layer by layer.
2. **Once per fully cleared ICE Node**, after you **BREACH the final ICE layer** and complete the encounter: **choose 1 of 3 cards** to add to your deck, or skip. **Leaving early gives no card reward**, even if earlier layers were breached (CORE-011). There is **no** card reward after individual layers.
3. **Deeper is better.** For a fully cleared Node, the rarity odds of each choice depend on its total number of cleared layers. These odds do not grant rewards for partial clears:

| Layers cleared | Common | Uncommon | Rare |
|---|---|---|---|
| 1 | 60% | 30% | 10% |
| 2 | 45% | 40% | 15% |
| 3 | 30% | 45% | 25% |

4. **JACK OUT** forfeits the Node's card reward (UPL-003 is unchanged).

**Why [CORE-010]:** the target is **about 30 cards added in a winning run, in total**, of which **2–3 per corporation are bought** at Uplinks (UPL-008). A card after every BREACH gave about 45 card rewards per run. One per ICE Node on the way in gives 6–7 + the Central Node = **7–8 per corporation, about 22 per run** (MAP-002); with 6–9 cards bought, that's **28–31 cards**. Fewer, better choices keep decks lean and make each pick matter. The odds table keeps going deeper worth the risk now that the extra reward per layer is gone.

**Recount for the 16-row map (estimate, Claude 2026-11-28; not a rule change):** every route has 8 ICE Nodes before the boss (MAP-003b), so a corporation offers up to **9 card rewards** (8 ICE Nodes, including the Mini-Boss's rare choice, + the boss), **about 27 per run**, plus 2–3 bought per corporation (UPL-008): about **33–36 cards offered**. That is above both CORE-010's "about 30 added" and DSY-006's end-of-corporation deck targets (see [Deck Synergy §3.4](REDLINE_DECK_SYNERGY.md); derive starting sizes from [cards.json](../godot/data/cards.json)). Skipping rewards and DECOMPILE absorb some of it; whether the targets, the rewards or nothing should change is a designer decision (HANDOFF).

### 9.2 Extraction (CORE-012: reserve-only payouts)
- Each encounter has a **CRED reserve**, larger in deeper layers.
- **Extractors** (Programs) pay CRED from that reserve at the end of your turn.
- Extraction transfers only CRED actually remaining in the reserve. **There is no full-extraction bonus.** A 15-CRED reserve pays at most **15 CRED through extraction**, not 17; once empty, further extraction pays 0 (CORE-012).
- Staying in an encounter longer to extract more is a risk you choose.
- *(EXPOSED, EXPOSED-001, was retired by DEADLOCK-PAIN-001 on 2026-12-02 before it was built: a DEADLOCK that carries its ICE's main threat makes stalling cost damage, so no extra rule is needed.)*

### 9.3 Node completion [NEW]
Clearing **every** layer of an ICE Node has a **20% chance** of one extra reward: a CAP. **[CHANGED by CAPS-004, designer 2026-11-30]** One roll per ICE Node, at its full clear; leaving early gives none. The **SENTRY** (Mini-Boss) package and **THE HEARTH**'s full clear still always give one. *(Was one on every full clear, CAPS-002.)* **[CAPS-002, designer 2026-11-29]** A CAP given as a reward is **random**, with no choice, from all rarities, **rarity weighted** (common 60%, uncommon 30%, rare 10%); every CAP given as a reward works this way. With all 3 CAP slots full, you choose a CAP to replace with it (the same window as at the Uplink) or leave it. PATCHWORK comes in a later build. *(CAPS-003's 20% chance after each BREACH is superseded by CAPS-004: there is no CAP roll at BREACH.)* **[CHANGED by NODE-AUTHORITY-001]** The free PATCHWORK option is removed: deck engineering belongs to the Console Lab (§8.3). **[CHANGED by CORE-010]** The rare card option is removed; a full clear already gets the best card odds (§9.1), and this keeps card rewards at about 30 per run.

### 9.4 Clean Node bonus [NEW]
Complete a Node without gaining any TRACE during it: **+5 CRED** (working value).

---

## 10. Corporations and the run

### 10.1 A corporation's network
- A layered map of Nodes. You always move forward, and every route has the same number of Nodes.
- Node icons on the map show **what probably lies ahead**: ICE, Uplink, DEAD DROP, Console Lab, SAFEHOUSE, or **SIGNAL UNCLEAR** (unknown). **[CHANGED]** Previously Nodes were fully hidden. Showing likely contents fits the surveillance theme (you're watching the corporation too) and makes route choice a real decision.
- **Map visibility [MAP-003a, MAP-UI-004]:** the map always shows the next row's icons, and the **boss** from the start. Extracting every CRED from a Node reveals fuller paths **3 Nodes ahead**. The Mini-Boss (SENTRY) and the EASTER EGG appear only when the next row or a reveal reaches them, like any other Node *(MAP-UI-004, designer 2026-11-30; they were always shown before)*. The Mini-Boss shows as its own category icon only; its identity and ability stay hidden until you enter, and the fight is mandatory once you do (MINIBOSS-003 / MAP-003f).
- **Structure [CHANGED by MAP-003, MAP-003b, MAP-003c]:** every corporation is a **16-row** map, and every route has **16 Nodes: 15 Nodes, then the boss**. **There is no escape:** once you beat the boss, you leave with your rewards and the corporation's Signal barcode (MAP-003). This replaces UPL-007's 10 infiltration rows → Central Node → 4-Node escape, and MAP-002's row table.

| Row | Nodes | ICE tier [MAP-TIER-001] |
|---|---|---|
| 1 | **2 or 3 starting points** (§10.1a, OPEN-003): the Rustler's own start, the **Opening Node** (COOKIE BANNER) and, on a three-start map, another Rustler's start. The Rustler chooses one; it is the first of the route's ICE Nodes. *(Was: the Opening Node only.)* | Opening |
| 2–8 | 3–4 Nodes per row: ICE, or one of the five other Node types (§8.3) | **Tier 1** |
| 9 | The **Mini-Boss** Node **alone**, so **every route passes through it** (the **SENTRY** to the player, MAP-UI-002; MINIBOSS-001, `REDLINE_MINIBOSSES.md`) **[CHANGED by MAP-005, designer 2026-12-01; was: not on every route, beside ordinary Tier 2 ICE Nodes]** | Mini-Boss |
| 10 | **[MAP-004, HALCYON]** The **EASTER EGG** only (§8.3), which every route passes through | — |
| 11–15 | 3–4 Nodes per row: ICE, or one of the five other Node types (§8.3) | **Tier 2** |
| 16 | The corporation's **boss** (the Central Node, §10.2) | Boss |

**ICE tiers by row [MAP-TIER-001, MAP-TIER-001a, designer 2026-11-28]:** before the Mini-Boss (rows 2–8), ICE Nodes draw Tier 1 ICE; from the Mini-Boss row on (rows 10–15; row 9 is the Mini-Boss alone since MAP-005), Tier 2. The rule is by row, so it holds whatever the generated map puts in each row. What each tier means (STR, threat, layers, rosters): `REDLINE_ICE_CORP1.md`–`3.md` §2 and `REDLINE_PACING.md`.

**Every route [MAP-003b, MAP-003c, MAP-003f; CHANGED by MAP-004, designer 2026-11-29]:**
- **8 encounters before the boss:** a starting point (row 1, OPEN-003), 6 more ICE Nodes, and row 9, the Mini-Boss (on every route since MAP-005; it was the Mini-Boss or an ICE Node).
- **7 other Nodes:** the **EASTER EGG** (row 10) and 6 more: **1–2 Uplinks** and **at least 1 each** of SAFEHOUSE, DEAD DROP, Console Lab and SIGNAL UNCLEAR. The valid mixes of those 6 (Uplink, SAFEHOUSE, DEAD DROP, Console Lab, SIGNAL UNCLEAR) are (2,1,1,1,1), (1,2,1,1,1), (1,1,2,1,1), (1,1,1,2,1) and (1,1,1,1,2). Every Uplink has a Clinic (§8.3, MAP-003e). *(MAP-003f's 2–3 Uplinks per route is superseded.)*
- **Uplinks map-wide [MAP-004]:** at most **2 Uplinks** on the whole map in rows 2–8 (before the Sentry), at most 5 in all.
- **No repeats [MAP-004]:** a Node never leads straight to another Node of the same type, except ICE → ICE. (What a SIGNAL UNCLEAR event turns out to be doesn't count.)
- **Paths [MAP-004]:** built like Slay the Spire's map: on a 7-column grid, each path steps to the column left, straight ahead or right, and **paths never cross**, so choosing a path limits your later options. The only Nodes every route must reach are the Opening Node, the EASTER EGG and the boss.
- **Spacing (working value, MAP-003c):** at most 4 ICE or 4 non-ICE Nodes in a row (the EASTER EGG counts as non-ICE).
- Generator: `prototypes/map/map003_generator.py --v6` (`gen6`, every rule checked by `v6_check`); MAP-003f's V5 generator and `prototypes/map/MAP003F_V5_REPORT.md` are history. The build reads its exported maps from `godot/data/maps/map003_v5.json` (file name kept; content V6).

MAP-002's rows 2–5 / 6–9 tier split and the `map.node_odds` ICE odds in `rules.json` belong to the retired 10-row map; MAP-TIER-001 replaces the split.

### 10.1a Starting points and the Opening Node [NEW, OPEN-001; CHANGED by OPEN-003]
**Starting points [OPEN-003, designer 2026-12-01]:** row 1 offers **2 or 3 starting points** (random per map) and the Rustler chooses one. The Rustler's **own start** is always offered, the corporation's **Opening Node** (below) is another, and a three-start map adds **another Rustler's start**; their places are shuffled. A Rustler's own start is the easiest encounter of the game: **one very basic FORTRESS** (STR 2, one small threat and one DEADLOCK, no BOOTING), on the Opening reserve. Each Rustler's start is different: Generalist **WELCOME MAT**, ECHO **PORCH LIGHT**, RIOT **GARDEN GATE** (values: `REDLINE_ICE_CORP1.md` §8.4a; *ICE PROPOSED, working values*). The BOOTING and 3-turn minimum below apply to the Opening Node, not to the basic starts. On the map the starting points show their type only, like every unvisited ICE Node (MAP-UI-003; designer 2026-12-01), so the choice is made blind. Every corporation uses the same Rustler starts (designer 2026-12-01); the Opening-Node option is that corporation's own (table below).

Every corporation starts with the same designed encounter, so every run gets **one guaranteed card reward per corporation** and every corporation teaches its main lesson before the random rows begin.
- **One layer, two ICE:** a **support** ICE with no DEADLOCK that supplies the pressure, and a **main** ICE that holds the only DEADLOCK.
- **BOOTING:** the main ICE's DEADLOCK **can't be broken before your 3rd turn** of the encounter. Every Rustler needs **at least 3 turns**; turns 1–2 are for decisions: set up, extract (reserve **15 CRED**), defend, or break the support's subroutines.
- **Low STR (3)** on both ICE, so every Rustler's fallback card can reach the DEADLOCK. Measured with the starter decks: **3 turns minimum, about 4 on average** across the four Rustlers.
- Normal rewards: the Node's card reward (1-layer odds) and, as a full clear, the completion reward.

| Corporation | Opening Node | Lesson |
|---|---|---|
| HALCYON | **COOKIE BANNER** (ACCEPT ALL + REJECT ALL) | Only DEADLOCKs block BREACH: read every ICE. |
| IRONWATCH | **FRONT DESK** (TURNSTILE + SECURITY GUARD) | SHIELD blocks PULP and expires every turn: block it or break it. |
| LUCIDA | **INTAKE** (BASELINE SCAN + ONBOARDING) | FORGET takes random cards, and CACHED cards are safe. |

Details: `REDLINE_ICE_CORP1.md` §8.4, `REDLINE_ICE_CORP2.md` §6a, `REDLINE_ICE_CORP3.md` §7a.
- Every route passes **1–2 Uplinks** (MAP-004; was 2–3 under MAP-003f). Every Uplink has a Clinic (§8.3).

### 10.2 The boss (Central Node) and the payload [CHANGED by MAP-003]
The row-16 boss is a boss-style ICE encounter. **[HEARTH-001, designer 2026-11-29]** HALCYON's is **THE HEARTH**: **one layer, three ICE** (SMART SPEAKER, THERMOSTAT, THE HEARTH; values in `REDLINE_ICE_CORP1.md` §7), CRED reserve baseline **80** (rolled 64–96, CRED-RESERVE-001). Its BREACH sets VITAE to the current maximum, once (SHIELD and TRACE unchanged). **Victory:** when the encounter ends after the BREACH, **+100 CRED** once, on top of everything extracted and the normal rewards below. A fatal GUARD hit gives nothing. The rewards are granted when the encounter ends, not at BREACH. *(The PARTING SHOT was retired by DEADLOCK-PAIN-001.)* Defeating it gives you the corporation's **payload**, an **encrypted data core**: choose **1 of 3 Ghostware**, **active immediately** (P5-009) *(HEARTH-001: one of the corporation's own Ghostware and two general ones)*, then the Node's card reward (§9.1). Beating the boss also gives you the corporation's **Signal barcode**, an extra item (MAP-003, SIGNAL-001, SIGNAL-002): one fixed barcode per corporation, kept in the three-slot holder. The three barcodes, overlaid, form the First Signal; the full run's final act reads them (the M0'B\*L∞P and SCRAMBLE SYNC; end sequence still to be designed). With no escape, you leave with the payload and the barcode as soon as the boss falls. See `REDLINE_UPGRADES_EVENTS_ESCAPE.md` §2.5.

### 10.3 Escape [RETIRED by MAP-003, 2026-11-21]
There is no escape. UPL-007's 4-Node escape (countermeasure ICE, doubled TRACE, one SAFEHOUSE) is history; see the Later amendments table and Master Design MAP-003. Each corporation's former escape ICE are now regular Tier 2 ICE (ESCAPE-ICE-001).

### 10.4 Moving to the next corporation
Keep your deck, PATCHWORK and Ghostware (including the payload). Remove all TRACER-family cards (TRACE-003). Restore VITAE to max. Remove all CORTEX counters. Reset TRACE to 0; there are no strikes to reset.

### 10.5 Run length target [CHANGED by UPL-007]
**75–100 minutes** for a full run (previously 45–75). **Breakdown for the 16-row map (estimate, Claude 2026-11-28):** measured over every route of the 20 generated maps, an average route has the Opening Node (1 encounter), about 3.2 Tier 1 ICE Nodes (1 layer each), row 9 (an ordinary Tier 2 ICE Node with 2 layers on about 71% of routes, the Mini-Boss on 29%), about 2.8 Tier 2 ICE Nodes after it (1–2 layers each, PACE-008) and the 3-layer boss: **about 13 encounters per corporation, about 39 per run** (the old 10-row estimate was 16 and 48, including 3 escape encounters). At the PACE-001 turn targets that is broadly inside the target; the Training Node playtest should measure real minutes per encounter before these numbers are fixed. *Assumed:* the Mini-Boss is one encounter; Tier 2 Nodes average 1.5 layers.

---

## 11. Permanent upgrades

- **Ghostware:** permanent upgrades that are not cards, shown on the Ghostware rack. Each Rustler has one signature Ghostware marked **ORIGIN**. Some Ghostware has a drawback alongside its benefit.
- **PATCHWORK:** a permanent upgrade to one specific copy of a card.
- **CAPS:** single-use items outside your deck. Flip. Inject. Discard. They cost no BW.

---

## 12. Rustlers [NEW structure]

- Each Rustler has a starter deck, a signature Ghostware, and a playstyle. For current starter deck contents and quantities, see the canonical source reference in §13.
- **The Generalist** keeps one Icepick of each type. It covers everything, but specializes in nothing.
- **Other Rustlers** start with **one strong signature Icepick** plus a **fallback card** that can break any ICE type at a high cost. Their weak ICE types are covered by cards found during the run.
- Rustlers are designed in Phase 2.

---

<a id="13-the-generalist-starter-deck-current-adjusted"></a>
## 13. Starter decks — canonical source reference

**CSA-ENFORCE-001a (designer, 2026-12-01):** the sole authority for starter deck membership, quantities and derived deck sizes is the `starters` object in [godot/data/cards.json](../godot/data/cards.json). The same file's `cards` records own individual card definitions and parameters. The [Rustlers document](REDLINE_RUSTLERS.md) contains automatically generated starter deck tables for human-readable inspection; it is a consumer, not a competing authority.

Core Rules must link to these sources, not independently maintain a starter deck list, count, card cost, STR or card effect table. Historical decision references to this section are retained as provenance, not current definitions. Update the canonical owner and regenerate its dependent views when an approved change is made.

---

## 14. Training Node — required adjustments

The Training Node values were frozen for playtesting (TRAINING-NODE-PLAYTEST-LOCK-001). Removing SyN requires one change:

- **WATCHDOG `[S2] SyN 1`** → **`[S2] DISCARD 1`** (approved): the Rustler discards 1 card of their choice from hand. If the hand is empty, nothing happens.

Everything else in the Training Node stays exactly as locked.

---

## 15. What this replaces

When approved, this document **supersedes** the following. They stay in the Master Design as history.

| Old rule | Replaced by |
|---|---|
| RULE-126, RULE-127, RULE-128 (SyN and overflow) | §6 — SyN removed |
| RULE-129 + amendment (CORTEX → SyN → PULP order) | §6 — CORTEX then PULP |
| CORTEX damage enhancement (discard + 5 PULP overflow) | §6 — CORTEX is counters only *(since CORTEX-001, 2026-11-28: plus one random discard per point, no overflow)* |
| DMG-001, DMG-002 (three damage types, three pools) | §6 — two types, one SHIELD pool |
| SOFT-014, SOFT-015 (PULP prevention pools) | §2, §6 — SHIELD |
| VITAE-CAPACITY-001 (no defined maximum) | §2 — Max VITAE 30, can be raised |
| TRACE-004 (100% TBD) | §7 — strike ladder |
| JACK OUT retreat (Bible canon) and its RUN-003 conflict | §8.2 — JACK OUT moves forward |
| RUN-005 (Node contents fully hidden) | §10.1 — likely contents shown |
| SYN BUFFER (GENERALIST-STARTER-LOCK-001) | §13 — CORTEX BUFFER |
| TAX-004 / TAX-017 Hardware uninstall cost (1 BW) | §3.1 — all Programs unload for 0 BW |
| Executable / Packet card-frame naming (§41) | §3.1 — PROGRAM / SCRIPT on the card |

**Still in force as engine specification:** RULE-001 to RULE-124 and RULE-130 to RULE-143, except where they refer to SyN, separate prevention pools, or the old damage order. Those parts are void. Implementers use them for exact timing; players never see them.

**Unchanged and still authoritative:** Icepick profiles, CRED reserves and extraction, BREACH, left-to-right Corporation Response, CACHE, BURNED, RACK, Bloatware, DEAD DROP, three-corporation structure, forward-only map, NUL/REM and all World Bible canon.

---

## 16. Phase 1 decision record (all APPROVED, 2026-11-12)

| ID | Decision | Result |
|---|---|---|
| CORE-001 | **CORTEX BUFFER** replaces SYN BUFFER in the Generalist deck (§13). | Approved |
| CORE-002 | **WATCHDOG `[S2]`** becomes DISCARD 1 (§14). | Approved |
| CORE-003 | **Max VITAE 30** at start; healing capped at Max VITAE; raising Max VITAE also raises current VITAE by the same amount (§2). Supersedes VITAE-CAPACITY-001. | Approved |
| CORE-004 | **TRACE strike ladder** as written (§7). Fills TRACE-004. | Approved; **superseded by TRACE-002 (2026-11-29)** |
| CORE-005 | **Leaving a Node early** between layers, and **JACK OUT moving forward** (§8.2). | Approved |
| CORE-006 | **Card reward (1 of 3, or skip) after every BREACH** (§9.1). | Approved; **superseded by CORE-010** |
| CORE-007 | **Map shows likely Node contents**, with some SIGNAL UNCLEAR (§10.1). Supersedes RUN-005 hidden contents. | Approved |
| CORE-008 | **Card frame shows one type** (PROGRAM / SCRIPT / PROTOCOL / BLOATWARE) with HARDWARE/SOFTWARE as tags; all Programs unload for 0 BW (§3.1). | Approved |
| CORE-009 | **Working values:** Clean Node bonus +5 CRED; 6 Nodes per corporation route. Retune after playtesting. | Approved (working values); Node count **superseded by UPL-007** |

Earlier decisions for this redesign (also 2026-11-12): damage is PULP + CORTEX only; this document is the single rules authority; design is approved per phase.

**Next phase:** Phase 2 — Rustlers: 3–4 playable Rustlers with starter decks, signature Icepicks, fallback cards and ORIGIN Ghostware.

### Later amendments (Phase 4, `REDLINE_UPLINK_AND_CAPS.md`)

| ID | Change to this document |
|---|---|
| UPL-003 | JACK OUT gives −5 TRACE and has timing limits (§8.2). |
| UPL-006 | Uplink services (Wipe, Clinic) and the SIGNAL UNCLEAR data purge (§8.3). *Historical: Node services are now defined only in §8.3 (NODE-AUTHORITY-001); Wipe moved to the Console Lab.* |
| UPL-006a | Data purge's TRACE cost raised from +5 to **+7**; the −5 VITAE option is unchanged (designer, 2026-11-18). |
| UPL-007 | Heist structure: 9 infiltration rows → Central Node → 4-Node escape; SAFEHOUSE Nodes; payload kept only on escape (*later changed by P5-009: the payload Ghostware is active immediately*); run length target 75–100 minutes (§1, §8.3, §10). Supersedes CORE-009's 6 Nodes per route. |
| P5-009 | The payload is an encrypted data core: its Ghostware is active immediately; the core is decrypted into a First Signal fragment after the escape (§10.2, §10.3). |

### Later amendments (Training Node playtest, 2026-11-12)

| ID | Change to this document |
|---|---|
| CORE-010 | Card reward **once per ICE Node** at the end of the Node, not after every BREACH, and none in the escape; about 21 card rewards per winning run, about 30 cards added with Uplink purchases (UPL-008). Rarity odds improve with layers cleared (60/30/10, 45/40/15, 30/45/25). Early-exit reward provision superseded by **CORE-011**: neither leaving early nor JACK OUT grants a card reward. Node completion reward is now a CAP or a PATCHWORK upgrade (no rare card) (§4, §8.2, §9.1, §9.3). Supersedes CORE-006. |

### Later amendments (corporations 2 and 3, 2026-11-13)

| ID | Change to this document |
|---|---|
| ICE3-002 | New subroutine effect **FORGET X** (§5.2), introduced by LUCIDA (`REDLINE_ICE_CORP3.md` §3). |
| ICE3-002a | FORGET sends cards to the **bottom of your draw pile** instead of BURNING them: BURNING could remove a Rustler's only fallback breaker and leave an encounter impossible to BREACH (found in simulation). |
| BASIC-001 | **Structural rule: starter cards are the weakest cards** (§3.1a). Basic cards are no longer sold at the Uplink (amends UPL-005). Starter changes: HUSH STR 3 and boost 2 BW; STINGER STR 0; ADRENAL SPIKE gain 1 BW; LAY LOW −3 TRACE. BATTERING RAM gains a free first break each turn. |
| MAP-002 | **10 infiltration rows** (was 9): row 1 Opening Node, rows 2–5 Tier 1 (Uplink in row 4), rows 6–9 Tier 2 (Uplink in row 7), row 10 Uplink or DEAD DROP. ICE odds 80% (Tier 1 rows) and 70% (Tier 2 rows), for about 6–7 ICE Nodes per route (§10.1, §10.5). Amends UPL-007. |
| OPEN-001 | **Row 1 is the corporation's Opening Node** (§10.1, §10.1a): a fixed one-layer encounter with a BOOTING main ICE (DEADLOCK unbreakable before your 3rd turn). Guarantees 1 card reward per corporation. |

### Later amendments (naming, 2026-11-13)

| ID | Change to this document |
|---|---|
| NAME-001 | **ICE types and a damage type renamed, no rules changed.** ICE types: WALL → **FORTRESS**, CODE GATE → **SIGYL**, SENTRY → **VOID**. Damage: VOID → **CORTEX** (same counters: −1 DRAW each). VOID ICE are the main source of CORTEX damage, but any ICE can deal it. Card and tag names follow (e.g. VOID BUFFER → CORTEX BUFFER; ICEPICK (WALL) → ICEPICK (FORTRESS)); ICE names such as COOKIE WALL are unchanged. Applied across all PANOPTICON docs; earlier decision records that say WALL, CODE GATE, SENTRY or VOID now read with the new names. Moves away from Netrunner's ICE vocabulary. — **APPROVED 2026-11-13** |

### Later amendments (JACK OUT, 2026-11-13)

| ID | Change to this document |
|---|---|
| UPL-009 | **JACK OUT works during the escape** (§8.2, §10.3). The "not during an escape" limit added by UPL-007 is removed as unnecessary. Its other limits still apply, so it can't be used in escape encounter 3 while the Black ICE (HOUSE CALL, LETHAL FORCE, EGO DEATH) has an unbroken subroutine. — **APPROVED 2026-11-13** |

### Later amendments (2026-11-14)

| ID | Change to this document |
|---|---|
| DRAW-001 | **DRAW is 6** (was 5), still reduced by CORTEX (§2). With 4 BW, choosing what *not* to play becomes a decision every turn. — **APPROVED 2026-11-14** |
| PULP-002 | **PULP curves** (§5.2): a subroutine can deal a sequence of PULP values instead of a fixed number (A sequential, B random, C hammer). — **APPROVED 2026-11-14** |
| RUN-001 | **END RUN:** the player may end the run at any time outside the Corporation Response (with a confirmation). The Rustler fails and the game returns to the start menu. — **APPROVED 2026-11-14** |

| ROT-001 | **TUMBLER replaces SIGYL**; subroutines rotate through slots on a conveyor; only slotted subroutines can be broken; broken stays broken; BREACH needs every DEADLOCK (§4, §5.4). — **APPROVED 2026-11-13** |
| FIX-001 | **DISCARD** from a subroutine resolves at the start of your next turn, after the draw (§4.1, §5.2). — **APPROVED 2026-11-13** |
| FIX-002 | **Boost installed Icepicks** at any time on your turn; boosts last the encounter (§4.2). — **APPROVED 2026-11-13** |
| TUNE-001 | ICE **STR +1** (Opening) / **+2** (Tier 1, Black ICE) and **PULP ×4/3** rounded up (values in `REDLINE_ICE_CORP1.md` §5.0). — **APPROVED 2026-11-13** |
| DET-001 | **DETAINER** TUMBLER subtype: S1 −1 BW next turn; ~20% of TUMBLERS; max 1 per encounter (§5.5). — **APPROVED 2026-11-13** |
| VOID-001 | **VOID reveal**: face-down subroutines fire progressively and are revealed as they fire (§5.6). — **APPROVED 2026-11-13** *(start state changed by VOID-002: the first subroutine starts revealed)* |
| PLAY-001 | The Corporation Response **plays out over at least 5 seconds**, one subroutine at a time (§4.4). — **APPROVED 2026-11-13** |
| ICEBIBLE-001 | **Type identities**: FORTRESS hits hard (highest STR, mostly PULP), TUMBLER is the puzzle, VOID is deadly (§5.1). — **APPROVED 2026-11-13** |
| PASSIVE-001 | **Subtypes and passive abilities** on the slice ICE (§5.5). — **BUILT for playtest 2026-11-13** |
| PURGE-001 | **Corporation PURGE** at a hidden, rising virus-counter limit (§4.4, §5.7). — **APPROVED 2026-11-14** |
| VIRUS-001 | **WORM** (was: copy counters to the ICE on the right at turn start): on your turn, at any time, remove 2 WORM counters from an ICE to break 1 subroutine on that ICE of your choice (normal break rules apply: it must be active or revealed, not locked by BOOTING, and SEQUENCED order is respected; it needs no Icepick, ignores the ICE's STR, costs no BW (TOLL doesn't apply) and can only be used on your turn). — **APPROVED 2026-11-14** |
| VECTOR-001 | **PATIENT ZERO** (VECTOR's ORIGIN): at the start of each encounter, **choose an ICE** and INFECT 1 ROT on it (was every ICE). — **APPROVED 2026-11-14** |
| REEL-001 | TUMBLER slots shown as **slot-machine reels**, labelled with their subroutine (§5.4). — **APPROVED 2026-11-14** |


## CORE-011 — Card reward requires final-layer BREACH (APPROVED, 2026-11-14)

The designer explicitly revises early-exit rewards: **if the Rustler leaves a Node before breaching its final ICE layer, no end-of-Node card reward is awarded**. Breaching one or more earlier layers is insufficient. Leaving early bypasses the card-reward screen and reward generation, performs normal Node-end cleanup, and moves forward to the next map choice (or slice completion when appropriate). Banked CRED, existing extraction/clean-node CRED rules, LOCKDOWN exit restrictions, and normal route progression are unchanged. A full clear still offers its usual three-card choice, of which the Rustler may take one or skip. No new per-layer card reward is introduced.

This supersedes CORE-010 **only where it granted a card reward for leaving early**, including its earlier §8.2/§9.1 wording and examples in supporting documents. Final-layer breach and the established voluntary END TURN/completion sequence remain required. Escape encounters still grant no card rewards. Card-count/economy projections from the earlier early-reward model are historical targets to re-evaluate in playtesting, not a reason to restore the removed reward.


## CORE-012 — Remove the full-extraction CRED bonus (APPROVED, 2026-11-14)

The designer explicitly removes the **10% rounded-up full-extraction bonus** from both the game and its rules. Extraction pays only what is actually transferred from the remaining finite reserve: `payout = min(extraction amount, remaining reserve)`. Depleting a reserve does not create or refill CRED and does not award any additional CRED. Empty reserves pay 0 on subsequent attempts. Example: COOKIE BANNER's **15-CRED** reserve contributes exactly **15 CRED** when fully extracted, not 17.

This **removes/supersedes NODE-EXTRACTION-001 and NODE-EXTRACTION-002** and all historical training/economy examples that added the bonus. Reserve sizes, printed extraction amounts, banked CRED, full-extraction notifications, and unrelated explicitly defined rewards are unchanged. In particular, the separate §9.4 Clean Node rule is not a full-extraction bonus and is unchanged by this instruction. The earlier full-extraction bonus is not an alternative active rule.


## EXTRACT-002 — Basic Extractor pays 3 CRED per turn (APPROVED, 2026-11-14)

The designer reduces **Basic Extractor** from 5 to **3 CRED at the end of each eligible Rustler turn**. This is the shared Basic Extractor card in all four starter decks. Installation remains **1 BW / 1 RAM**, and normal eligible end-turn timing, including the final BREACHED turn, is unchanged. Payout remains capped by the current encounter's remaining reserve, banked immediately, and grants **no full-extraction bonus** (CORE-012). A reserve of 15 takes five unmodified 3-CRED payouts to empty; if only 1 CRED remains, the final payout is 1.

This supersedes the **5-CRED amount only** in EXTRACT-001 and older starter tables/examples. It does not change other named Extractors' printed rates or SMASH & GRAB's separate paid uninstall/CACHE ability.


## ECHO-005 — BORROWED CREDENTIALS targeted dual-cost SCRIPT (APPROVED, 2026-11-14)

ECHO's BACKDOOR is replaced by **BORROWED CREDENTIALS**: **1 BW + 8 CRED** *(cost superseded by ECHO-006, 2026-11-30: 1 BW + 3 TRACE)*, SCRIPT — EXPLOIT. Select a FORTRESS or VOID when playing it; HUSH may break that selected ICE for this Rustler turn using normal Strength, boosts and break costs. The SCRIPT does not break anything by itself. Validate the target and availability of both resources before payment; a rejected play spends neither and leaves the card in hand. On success discard the SCRIPT normally. The target-specific compatibility expires at Rustler turn end. See `REDLINE_RUSTLERS.md` ECHO-005 for the complete card revision. This supersedes BACKDOOR's earlier direct-break profile only; other Icepicks and costs are unchanged.

### Later amendments (deck synergy and pacing, APPROVED 2026-11-15)

The designer approved `REDLINE_DECK_SYNERGY.md` (DSY-001 to DSY-014) and `REDLINE_PACING.md` (PACE-001 to PACE-010) as written, for the next build. **Where these amendments conflict with the text above, the amendments win;** the full rules are in those two docs.

| ID | Change to this document |
|---|---|
| DSY-001 | **FOOTPRINT** (cards in your deck, Bloatware not counted) shown at all times with a **cap per corporation**: HALCYON 22, IRONWATCH 29, LUCIDA 35 (§2 screen rule, §10.1). **Bloat tax:** at the start of each ICE Node, gain TRACE equal to FOOTPRINT − the cap (§8.1). GHOST band (6+ below the cap): +1 DRAW on the first turn of each encounter is optional (DSY-001b). — **APPROVED 2026-11-15** |
| DSY-002 | Screen rules: FOOTPRINT / cap, draw chance per card this encounter, COVERAGE panel (a breaker for each ICE type), tag density (§2). — **APPROVED 2026-11-15** |
| DSY-003 | **DECOMPILE:** the full-clear card reward (§9.1) also offers removing 1 card from your deck. Floor 10 cards; can't leave an ICE type with no breaker. — **APPROVED 2026-11-15** |
| DSY-006 | Deck-size targets **18–22 / 24–29 / 30–35** at the end of HALCYON / IRONWATCH / LUCIDA replace §9.1's "about 30 cards added". — **APPROVED 2026-11-15** |
| DSY-007 | **REBOOT** (§3.2, §4.1): when you need to draw and your draw pile is empty, shuffle your discard pile into it, then keep drawing. "Whenever you REBOOT" effects are ENGINE effects. — **APPROVED 2026-11-15** |
| DSY-009 | **MARGIN** (Icepick STR − ICE STR) shown in the break preview; **OVERKILL X** keyword. *(Its UNDERFLOW part, STR below 0 and ROT's minimum removed, is withdrawn by ZEROED-001.)* — **APPROVED 2026-11-15; amended 2026-11-16** |
| DSY-011 | **CHAIN [TAG]** keyword: a bonus if the last card you played this turn had that tag. HUD shows "Last played". — **APPROVED 2026-11-15** |
| DSY-012 | **HOLD 1** was approved 2026-11-15 and superseded by **HAND-CLEANUP-001**. |
| HAND-CLEANUP-001 | No free HOLD between turns. Discard remaining non-CACHED cards in cleanup and draw 6 at base DRAW on the next Rustler turn. — **APPROVED 2026-11-17** *(Timing superseded by TURN-001: cleanup and draw happen before the Corporation Response, §4.3.)* |
| PACE-001 | Encounter length targets **4–5 turns early, 5–8 mid–late**, boss 7–8, escape 4–5, replace §10.5's 3–4 turns. — **APPROVED 2026-11-15** |
| PACE-003 | **DEADLOCK ×N** subroutines need N breaks (§5.2). BOOTING moves to the 4th turn **only if** playtest 2 shows the Opening Node breached before turn 4 (would amend §10.1a). — **APPROVED 2026-11-15** |
| PACE-005 | **ESCALATE ↑:** a TRACE, DISCARD or FORGET subroutine that grows by 1 each time it resolves (§5.2). — **APPROVED 2026-11-15** |
| PACE-008 | **Fewer layers:** Tier 1 Nodes 1 layer, Tier 2 Nodes 1–2 (§8.1). Card reward odds re-based (§9.1): Tier 1 1-layer = 60/30/10; Tier 2 1-layer = 45/40/15; Tier 2 2-layer = 30/45/25. Run length assumes 10–11 encounters per corporation (§10.5). — **APPROVED 2026-11-15** |
| ZEROED-001 | **ICE STR can't go below 0**; reductions past 0 are lost; ROT keeps its minimum 0 (§5.3, §5.7). **ZEROED** keyword, **once per ICE per encounter** (§5.3). Replaces DSY-009's UNDERFLOW: too much confusion and counting for the player. — **APPROVED 2026-11-16** (designer) |
| TUMBLE-001 | **TUMBLE:** a broken TUMBLER subroutine drops out of the pool; the unbroken ones slide into its place and the next unbroken one tumbles into the last slot, active at once; the conveyor skips broken subroutines; rotation stops when every unbroken subroutine is showing (§5.4). Replaces "broken stays broken… rotates out and back in". — **APPROVED 2026-11-16** (designer) |

### Later amendments (hand size, 2026-11-19)

| ID | Change to this document |
|---|---|
| HAND-MAX-001 | **Maximum hand size 10.** Every card in hand counts, CACHED cards and Bloatware included. A draw that would take the hand past 10 stops, and the card stays on the draw pile (§4, draw step). *Interpretation to confirm:* any other effect that would move a card into a full hand does nothing. — **APPROVED 2026-11-19** |

### Later amendment — BYPASS-001 (2026-11-24)

Designer rule: BYPASS is permitted only in non-final encounters (ICE layers) of a Node, which has up to three encounters. It is prohibited in the final encounter, including a single-encounter Node. Eligibility is not automatic success; specific BYPASS effects and resolution remain open. See Master Design BYPASS-001.

### Later amendment — TURN-001 (confirmed 2026-11-28)

| ID | Rule |
|---|---|
| TURN-001 | At the end of your turn: end-of-turn effects, discard non-CACHED cards, **draw your next hand**, then the Corporation Response; your next turn starts without a draw (the first turn of each encounter draws). Approved 2026-11-21 for the core-loop build (STRIP-001); **confirmed by the designer on 2026-11-28 as the current rule** and written into §4. |
| BW-001, BOOST-001, BREACH-001 | **3 BW** per turn; Icepick boosts last **until the end of your turn**; at END TURN after BREACH, unbroken active or revealed subroutines fire once as a **PARTING SHOT** *(retired by DEADLOCK-PAIN-001, 2026-12-02)*. Approved 2026-11-21 for the core-loop build; **confirmed by the designer on 2026-11-28 to replace the full-design rules** (4 BW, FIX-002 encounter-long boosts, skipped response). |

### Later amendment — CORTEX-001 (approved 2026-11-28)

| ID | Rule |
|---|---|
| CORTEX-001 | **Each unprevented point of CORTEX** discards one random card from your hand at once and adds one CORTEX counter (−1 DRAW each, minimum 1). Prevention stops both for each point it prevents. Too few cards: discard what's there; no overflow damage. Recovery (§6) and SHIELD rules unchanged; VOID stays an ICE type and CORTEX a damage type (NAME-001). Supersedes "CORTEX is counters only" (2026-11-12). |

## TRACE-DEF-001 — TRACE definition (designer approved 2026-11-27)
TRACE represents the extent of a corporation's actionable knowledge of the Rustler's whereabouts and activities. As TRACE increases, the corporation becomes increasingly capable of locating the Rustler and determining and deploying effective countermeasures. TRACE is not merely an alarm meter. Existing numerical thresholds, strikes, reset and countermeasure rules remain unchanged. Commercial identity disclosure and NUL/REM behavioural intelligence are distinct; no automatic TRACE linkage is authorized.


## NODE-PURPOSE-001 — Non-combat Node service redesign (APPROVED 2026-11-27)

*Reference only (NODE-AUTHORITY-001): current Node purposes and services are defined in Core Rules §8.3 ([Node authority](REDLINE_CORE_RULES.md#node-authority)); the decision and its history are in Master Design. The copy that stood here was retired (git history keeps it).*

## MAP-003f / MINIBOSS-003 — Approved 2026-11-27
Every complete route must contain 2–3 Uplinks, at least one each SAFEHOUSE, DEAD DROP, Console Lab, SIGNAL UNCLEAR, exactly seven noncombat Nodes. All other MAP-003e constraints remain. Valid distributions in that order: (3,1,1,1,1), (2,2,1,1,1), (2,1,2,1,1), (2,1,1,2,1), (2,1,1,1,2). Distinct Mini-Boss icon identifies category only; identity and unique ability concealed until entry; fight mandatory on entry. Supersedes pre-entry ability disclosure. Claude Code assignment: audit Python prototypes/map/map003_generator.py V4, implement V5 retaining V4 comparison, deterministic seeds, bounded attempts, validate every route of at least 200 accepted maps, no unreachable nodes/dead ends, report acceptance rate, performance, route counts, distribution frequencies, miniboss accessibility/bypass and reproducibility. GDScript port and UI integration subsequent tasks; no engine changes in this assignment. Representative ICE Encounter remains priority 1.


## UPLINK-SPEC-001 — Approved functional development specification (2026-11-27)

*Reference only: the Uplink functional specification (UPLINK-SPEC-001) is kept in `REDLINE_UPLINK_AND_CAPS.md`, with Node services in Core Rules §8.3 (NODE-AUTHORITY-001). The copy that stood here was retired (git history keeps it).*

## PROBE-004a — Canonical PROBE wording and scope (APPROVED, 2026-11-27)
Confirms PROBE-004 and extends its authoritative wording across Architecture V2, not only the Core Loop build. PROBE is a STARTER SCRIPT — EXPLOIT, base cost 0 BW. Printed rules: **Choose one: Target ICE: −2 STR this encounter. OR Target VOID: Reveal all hidden subroutines. Costs 1 additional BW for each PROBE already played on the target ICE this turn.** Both modes share the same per-target, per-turn count across copies (0, 1, 2… BW); reset each turn. Reveal is available only on VOID with hidden subroutines; STR reduction does not reveal anything. Flavour: “The deeper you probe, the costlier it gets.” Supersedes conflicting older PROBE costs, automatic/top-only reveal and effect descriptions. Historical decisions remain historical. Claude Code follow-up: audit existing mode selection, engine, CardDB text, both UI paths and tests; reconcile discrepancies, verify both modes, shared cost, reset, invalid targets, cancellation and insufficient BW; run required Godot validation before committing code. Until validated, the existing CardDB description is known stale; no claim of runtime correction. Use approved wording in UI mockups.

## Protocol lifecycle clarification (§3.1; UI-PROTOCOL-001, approved 2026-11-28)
The active RACK has no capacity limit and consumes no RAM. Deployed Protocols remain outside card circulation until expiry; each copy retains its independent effect. Per PROTOCOL-DURATION-001/a/b, effects remain active through final DEADLOCK, BREACH, permitted remaining Runner actions and END TURN. After resolution, expire to discard exactly once before encounter progression or completion rewards. *(PARTING SHOT steps removed by DEADLOCK-PAIN-001.)* Apply cleanup on normal progression, forced LOCKDOWN and early exit. Programs and RAM persist within the node; next node draws from compiled deck. Presentation authority: UI Design Bible, UI-PROTOCOL-001.


## EFFECT-REPEAT-001 — ECHO (APPROVED, 2026-11-28)

An **ECHO** repeats a previously played card's mechanical effect without playing that card again. This is a universal effect-repetition rule, distinct from the Rustler named ECHO.

- The card initiating the ECHO is one normal card play; the repeated effect emits no additional card-play event, inherits no original mechanical tags, and increments no original card-play or tag-specific counters.
- Protocols and other effects responding to card plays or played-card tags do not trigger from the ECHO itself.
- Do not charge the original card's BW cost again. Retain associated penalties and consequences; reevaluate conditional effects and targeting requirements.
- Legitimate downstream gameplay events still occur: for example, a first ZEROED event can trigger FEEDBACK LOOP, and the first DEADLOCK fully broken that turn can trigger SALVAGE. These are event triggers, not card-play triggers.
- Recovering a card and subsequently playing it is a separate operation and generates a normal card-play event.

REPRISE is the first approved application; its card-specific eligibility and targeting restrictions are separate from this universal rule.

### Later amendment — MAP-003 to MAP-003f reconciled into §10 (CONSISTENCY-001, 2026-11-28)
§1, §9.1 and §10 rewritten to match the approved MAP-003, MAP-003a, MAP-003b, MAP-003c, MAP-003e and MAP-003f decisions (Master Design): 16 rows, 15 Nodes and the boss on every route, 2–3 Uplinks per route, no escape. This closes discrepancy D2 in `prototypes/map/MAP003F_V5_REPORT.md` §9. The UPL-007 and MAP-002 rows above are history. No new rule was decided by this edit; open points are marked in §10.

### Later amendment — MAP-TIER-001 (designer, 2026-11-28)

| ID | Rule |
|---|---|
| MAP-TIER-001 | **ICE tier by row:** Tier 1 ICE before the Mini-Boss (rows 2–8), Tier 2 after it (rows 10–15) (§10.1). Replaces MAP-002's rows 2–5 / 6–9 split. **MAP-TIER-001a:** row 9's ordinary ICE Nodes (2 layers) are Tier 2. |
| ESCAPE-ICE-001 | Each corporation's former escape ICE are regular **Tier 2** ICE (§10.3); the Black ICE that joined escape encounter 3 stay Black ICE. |
| SIGNAL-002 | The First Signal item is a **Signal barcode** (was a punch card, SIGNAL-001): an extra item from each boss; the three barcodes overlaid form the Signal (§10.2). |

### Later amendments (2026-11-29, designer; decision records in Master Design)

| ID | Change |
|---|---|
| BOOST-002 | An Icepick boost lasts until that Icepick is uninstalled or the Node ends (§4.2). Supersedes BOOST-001 (end of turn) and FIX-002 (encounter). |
| DEADLOCK-CALLS-HOME-001 | An unbroken DEADLOCK adds escalating TRACE each time it fires in a Corporation Response: none, then 1, 2, 3… per DEADLOCK per encounter (§5.2). Closes the "break all but the DEADLOCKs, then drain the reserve" stall. **Retired by EXPOSED-001 (2026-12-02).** |
| RECHARGE-001 | Every ICE recharges every N Corporation Responses (Tier 1: 2–3; Tier 2: 4–5); on that response none of its subroutines fire (§5.1). |
| ICE-TYPE-002 | Type profiles: FORTRESS high STR and 2–3 subroutines (DEADLOCK counts); TUMBLER can carry more than two because they rotate; VOID more deadly, generally more than two, lower STR than a FORTRESS (§5.1). HALCYON's FORTRESSES revised to match (MEMORY LANE excepted for now). |
| SKELETON-KEY-001 | SKELETON KEY, the general Icepick, added to the Generalist (13 cards, §13) and RIOT (16) starters and kept as a shared RARE reward. |

### Later amendments (2026-11-29, designer, Playtest 15; decision records in Master Design)

| ID | Change |
|---|---|
| MAP-004 | Map paths built Slay the Spire style on a 7-column grid, never crossing; no Node leads to another of the same type except ICE → ICE; 1–2 Uplinks per route (was 2–3), at most 2 on the map before the Sentry and 5 in all (§10.1). |
| EASTER-EGG-001 | New Node: **EASTER EGG**, one free random Ghostware, mandatory to take; at most twice per corporation map; mandatory at row 10 on HALCYON (§8.3, §10.1). |
| ECHO-006 | BORROWED CREDENTIALS costs **1 BW + 3 TRACE** (was 1 BW + 8 CRED, ECHO-005 above); LOW PROFILE makes it +2. Current definition: `cards.json`. |
| MAP-UI-004 | Map visibility: only the boss is shown from the start; the Mini-Boss (SENTRY) and the EASTER EGG wait for the next row or a reveal (§10.1). Replaces "boss and mini boss always shown" (MAP-003a, 2026-11-28). |
| MAP-UI-002 | Player-facing names: the Mini-Boss is a **SENTRY**, the boss the **CENTRAL INTELLIGENCE**; the rules keep their terms (§8.3, §10.1). |
| HEARTH-001 | THE HEARTH, HALCYON's Central Node: one layer of three ICE, reserve 80, BREACH heal, +100 CRED victory, rewards at survived completion (§10.2); **GUARD X** subroutine effect (§5.2). Replaces the 3-layer stand-in and ICE-007's THERMOSTAT boost and automatic HEARTH growth. |
| TRACE-002 (historical threshold and single-card profile superseded by TRACE-003) | **No TRACE strikes.** TRACE reaching 40 in an encounter puts a TRACER in the draw pile and sets TRACE to 20. TRACER (DEAD CODE, PERSISTENT) in hand at end of turn: +3 TRACE each, and Black ICE joins if there is none (not after BREACH); Black ICE sets up on its first Corporation turn (reveals its first subroutine, fires from the next). No LOCKDOWN. New keywords DEAD CODE and PERSISTENT (§3). Supersedes CORE-004's strike ladder (§7). Mentions of strikes or LOCKDOWN in the earlier records in this document (CORE-011, UI-PROTOCOL-001, TRACE-DEF-001) are history. |
| CAPS-002 | The remaining UPL-002 CAPS built; NEW IDENTITY now reads "Set TRACE to 0 and remove every TRACER from your hand, draw pile and discard pile." Reward CAPS are random, rarity weighted 60/30/10; a full ICE Node clear gives one; a full rack asks which to replace (§9.3). JACK OUT loses its LOCKDOWN limit (§8.2). |
| CAPS-003 | The 20% CAP drop after each BREACH is built (UPL-001), THE HEARTH's BREACH included; with a full rack it uses the CAP RACK FULL window instead of being skipped (§9.3). **Superseded by CAPS-004.** |
| CAPS-004 | **20% of ICE Nodes give a CAP:** one 20% roll at an ICE Node's full clear replaces both the guaranteed completion CAP (CAPS-002) and the per-BREACH drop (CAPS-003). The SENTRY package and THE HEARTH's full clear still always give one. Random, rarity weighted 60/30/10; a full rack uses the CAP RACK FULL window (§9.3). |
| VOID-002 | **A VOID starts each encounter with its first subroutine revealed** (and breakable before it fires); the rest start face-down and reveal as they fire, or by PROBE or VOID ICEPICK. Black ICE joining mid-encounter keeps its TRACE-002 setup (§5.6, §7). *(designer 2026-12-01)* |
| CRED-START-001 | **The Rustler starts the game with 50 CRED** (was 0). Shared starting stats: `REDLINE_RUSTLERS.md`. *(designer 2026-12-01)* |
| RECHARGE-002 | **RECHARGING is shown one turn ahead:** on the Rustler's turn before an ICE's recharge response, the ICE already shows RECHARGING and its subroutines are left out of the incoming forecast (§5.1). Not after a BREACH, and not with BLACKOUT played; a PURGE can still delay it (the PURGE limit stays hidden). *(designer 2026-12-01)* |
| MAP-005 | **Every route passes through the Mini-Boss (SENTRY):** row 9 is the Mini-Boss alone, like row 10's EASTER EGG; rows 2–8 all lead to it. Row 9 has no ordinary Tier 2 ICE Node any more. Every route keeps 8 encounters and the same 7 other Nodes (§10.1). Maps: V7, `tools/map/export_maps.py`. *(designer 2026-12-01)* |
| OPEN-003 | **2 or 3 starting points on row 1:** the Rustler's own start (one very basic FORTRESS, different for each Rustler), the Opening Node and, on three-start maps, another Rustler's start; the Rustler chooses (§10.1, §10.1a). Maps: V8. Start ICE PROPOSED (working values). *(designer 2026-12-01)* |

### Later amendment (2026-12-02, designer; decision record in Master Design)

| ID | Change |
|---|---|
| EXPOSED-001 | **EXPOSED:** while the only revealed, unbroken subroutines in the encounter are DEADLOCKs, each CRED you extract also adds 1 TRACE (§9.2); an EXPOSED flyout marks it. **EXPOSED-001a:** EXPOSED is checked at the end of the turn, right after Extractors pay; Extractors pay on the BREACH turn too (§4.3). **DEADLOCK-CALLS-HOME-001 is retired:** DEADLOCKs no longer add TRACE when they fire (§5.1, §5.2, §7). **Retired by DEADLOCK-PAIN-001 (2026-12-02) before it was built; EXPOSED-001a's end-of-turn order (Extractors pay first, on the BREACH turn too) stays.** |
| DEADLOCK-PAIN-001 | **The DEADLOCK is the pain:** every DEADLOCK shares its key with its ICE's main threat (§5.2). **BREACH ends the encounter at END TURN**, after end-of-turn effects, with nothing firing (§4). **Retired:** the PARTING SHOT (BREACH-001), LETHAL's doubling (FORM-001; Master Design) and EXPOSED (EXPOSED-001). |

| TRACE-003 | **APPROVED 2026-12-02:** persistent exposure and corporation-specific random TRACER pools; current rules in §7, replacing TRACE-002's automatic reset and single-card profile. TRACE-TERM-001/a and TRACE-002a shuffle remain in force except the superseded reset. |

### Later amendments (2026-12-05, designer, Playtest 25; decision records in Master Design PT25-FB-001)

| ID | Change |
|---|---|
| VOID-003 | **A VOID's next firing is face up on the Rustler's turn:** at the start of each Rustler turn, the subroutines its next response fires are revealed (recharge responses included), so they can be broken before they fire (§5.6). Black ICE setting up (TRACE-002) is unchanged. |
| PULP-STR-002 | **PULP = STR is never below 2:** a subroutine whose PULP equals its ICE's current STR (or half of it, rounded up) deals that value, **minimum 2**, so an ICE at 0 STR still deals 2. The key's rule says "minimum 2". *(Designer 2026-12-05: "an ice at 0 strength would still do 2 pulp"; a floor, not +2.)* |
| JACKOUT-LAST-001 | **No JACK OUT on a Node's last layer** (a one-layer Node's only layer included), like BYPASS-001 (§8.2; `REDLINE_UPLINK_AND_CAPS.md` §2.1). |
