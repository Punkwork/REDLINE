# PANOPTICON — HALCYON PLAYTEST 25

**Build:** HALCYON PLAYTEST 25, `0.25.1-playtest.25` (re-cut 2026-12-05 with the card review; the earlier untagged `0.25.0-playtest.25` is replaced), cut from `architecture-v2` (RELEASE-002; the source revision is in `BUILD_COMMIT.txt`). The selection screen shows **HALCYON PLAYTEST 25 · CORE LOOP · 0.25.1-playtest.25**.

Playtest 25 is **Playtest 24 plus the DEADLOCK-PAIN-001 work from 2 December that 24 missed, plus your card review (CARD-REVIEW-002)**. The ICE rules are the same as 24; some cards changed (below). Fill in `REDLINE_CORE_LOOP_CHECKLIST.md`: the Playtest 25 and 24 questions first. Where older notes mention the PARTING SHOT, LETHAL doubling or TRACE resetting to 20, they are out of date.

**New in 25: you can see what your Extractors paid on the BREACH turn.** The log says "Extractors pay N CRED." every time they pay. After the BREACH turn, the screen you land on (go deeper, the payload or the card reward) says "BREACH turn: your Extractors paid N CRED.", or that the reserve was empty.

**New in 25:** after a BREACH, END TURN's hover reads "BREACHED: your Extractors pay, then the encounter ends. Nothing fires.", and nothing is forecast as incoming. The last of the PARTING SHOT banner is gone.

**New in 25: your card review (CARD-REVIEW-002).**
- HARDENED SHELL is +9 SHIELD.
- STRESS TEST is −2 STR each ICE.
- CO-PROCESSOR costs 1 BW.
- RAM UPGRADE is +2 RAM.
- PAYDAY is +4 TRACE.
- PATIENCE is +5 SHIELD.
- SPAM FILTER BURNs the first Bloatware inserted each encounter; a PERSISTENT TRACER passes it.
- SKIMMER uninstalls after its end-of-turn extract.
- UNINSTALLER asks DRAW 1 or GAIN 1 VITAE after the BURN.
- GHOST SIGNAL, SHATTER and TRACER have new wording.
- The eleven rejected cards are never offered as rewards: BATTERING RAM, GHOST STEP, DECOY SIGNAL, VANISH, SIDE CHANNEL, ROLLING RESTART, COVER FIRE, KILL CHAIN, HANDOFF, SCALPEL and MINIMALIST.

Please note: after a BREACH, did you see what your Extractors paid?

---

# Playtest 24 notes (still apply)

**Build 24:** `0.24.0-playtest.24`; its notes follow.

**New in 24: the DEADLOCK is the pain (DEADLOCK-PAIN-001).** Every DEADLOCK now shares its key with a threat, so an unbroken DEADLOCK hurts you every Corporation Response; breaking it stops both. The Opening starts, REJECT ALL, MEMORY LANE and THE HEARTH got a threat on their DEADLOCK too (small on the starts, deadly on THE HEARTH).

**New in 24: BREACH ends the encounter.** When the last DEADLOCK breaks the encounter is BREACHED. Press END TURN: your Extractors pay, the Corporation skips its turn and **nothing fires**. There is **no PARTING SHOT**, no LETHAL doubling (a LETHAL ICE still looks LETHAL, but deals normal damage) and no calls home.

**New in 24: TRACE stays at 40 and HALCYON sends TRACERs (TRACE-003).** TRACE no longer resets to 20. Every time you gain TRACE at 40, one random HALCYON TRACER is shuffled into your draw pile and stays in your deck until you leave HALCYON (or play NEW IDENTITY). You can't play them; each acts **at the end of your turn if it is in your hand**:
- **IDENTITY CHECK:** lose 10 CRED.
- **HOUSE CALL:** Black ICE joins the encounter if none is there (not after BREACH).
- **ACTIVITY REPORT:** gain 3 TRACE. This TRACE never adds a TRACER.
- **ACCOUNT FREEZE:** your Extractors don't pay this turn.
- **ACCESS DENIED:** lose 1 BW next turn.
- **PRIVACY UPDATE:** 2 random cards are discarded from your next hand.

**New in 24: new ICE, different every run (PLAYTEST-ICE-001).** Ordinary ICE Nodes from row 2 deal 1 or 2 random layers from 24 new ICE (Tier 1 before row 9, Tier 2 after). The Opening Node, the puzzles, the SENTRY and THE HEARTH are unchanged. Look for ICE working together: **GUARD** (breaking the key it protects on another ICE costs you PULP, unless you break the GUARD first), **AMPLIFY** (while unbroken, the FORTRESS beside it has more STR) and **AMEND** (in that response, the ICE to its right hits harder with PULP). New threats include PULP that grows with your TRACE or your TRACERs, CRED loss and UNLOAD (an installed Program goes to your discard pile). **ECHO** starts with SUSPEND cards: try them on the side threats.

**Known issue (still not fixed):** Playtest 18 froze in a Tier 2 encounter on the ICE pair beside **MOTION SENSOR**. MOTION SENSOR is rarer now. If any freeze happens, note the Node's ICE (left to right), the turn and what you had just done, and copy `%APPDATA%\Godot\app_userdata\PANOPTICON\logs\godot.log` before you start the game again.

Please note: did any ICE feel unfair, pointless or confusing? Did you ever sit at 40 TRACE on purpose, and how many TRACERs did you end up with?

---

# Playtest 23 notes (still apply)

**New in 23: new music, a different loop per Node (AUDIO-PLAYTEST-002).** **Tier 1 ICE Nodes** (also the Opening Node, the starting points and the puzzles) play one of five **Natty Adams** loops, and **Tier 2 ICE Nodes** one of five **Alpha 60** loops. Each Node picks its loop when you enter it and keeps it through its layers and the reward screen; the next Node of the same tier never repeats it. **The SENTRY** plays NATTY ADAMS, and **THE HEARTH** plays ALPHA 60. The map, the Uplink and the rooms keep their earlier loops.

**Checked for 23: the effect pops.** Changes to STR, PULP, SHIELD, TRACE, CRED and an Icepick's STR each pop on screen (vermilion halo when the Corporation caused it, cyan when you did). A new test now checks this through real card plays and a real Corporation Response in the app.

**Known issue in 23 (still not fixed in 24):** Playtest 18 froze in a Tier 2 encounter on the ICE pair beside **MOTION SENSOR**. If it freezes, note the Node's ICE (left to right), the turn and what you had just done, and copy `%APPDATA%\Godot\app_userdata\PANOPTICON\logs\godot.log` before you start the game again.

Please note: does each tier's music suit it? Did any loop feel wrong for its Node, or too loud?

---

# Playtest 22 notes (still apply)

**Changed in 22: ICE PUZZLE 01 (ICE-PUZZLE-001b).** Puzzles 01A and 01B are harder: their main FORTRESS is **STR 7** (was 4), so 01A hits for 7 and 01B starts at 9 with AMPLIFY (7 once AMPLIFY breaks). 01C is unchanged. Every puzzle Node now **ends like any ICE Node**: after the PARTING SHOT you get the card reward screen (and the usual 20% CAP chance), then the map. As in every Node, the encounter is BREACHED when the last DEADLOCK breaks; press END TURN to fire the PARTING SHOT and finish.

**Changed in 22:** breaking AMPLIFY pops **"STR −2"** (it read "ICE STR −2" in 21).

**Known issue in 22 (still not fixed in 23):** Playtest 18 froze in a Tier 2 encounter on the ICE pair beside **MOTION SENSOR**. If it freezes, note the Node's ICE (left to right), the turn and what you had just done, and copy `%APPDATA%\Godot\app_userdata\PANOPTICON\logs\godot.log` before you start the game again.

Please note: are 01A and 01B still too easy at STR 7? Does 01B (9) feel harder than 01C now?

---

# Playtest 21 notes (still apply, except where 22 changed them)

**New in 21: starting points (OPEN-003).** Row 1 now offers **2 or 3 starting points** and you choose one: your Rustler's **own start**, the easiest encounter of the game (the Generalist's WELCOME MAT, ECHO's PORCH LIGHT, RIOT's GARDEN GATE: a STR 2 FORTRESS with a small threat and a DEADLOCK), **COOKIE BANNER**, and on some maps **another Rustler's start**. They aren't named on the map. The three starts have no avatar art yet.

**New in 21: you start with 50 CRED** (CRED-START-001; it was 0).

**New in 21: the SENTRY is on every route** (MAP-005). Row 9 is always the Mini-Boss now; the two-layer Tier 2 ICE Nodes are in rows 10–15.

**New in 21: every VOID starts with its first subroutine revealed** (VOID-002): you can break it before it fires; the rest stay face-down. That includes THE HEARTH.

**New in 21: RECHARGING warns a turn ahead** (RECHARGE-002): on your turn before the response in which an ICE recharges, it already shows RECHARGING, and its keys are left out of the incoming forecast and the rail.

**New in 21: effect pops** (UI-TYPO-003, proposed, for your review). When TRACE, PULP, VITAE, SHIELD, CORTEX, CRED, an ICE's STR or an Icepick's STR changes, a short word pops ("TRACE +4", "PULP −3", "ICE STR −2"). The fill colour says what changed. The halo says who caused it: vermilion for the Corporation, cyan for you. A Corporation pop rises from the key that fired; the others rise from the readout. Breaking AMPLIFY in the puzzles pops "ICE STR −2" *(changed in 22: "STR −2")*. SUSPEND's "PAUSED" / "ACTIVE AGAIN" / "×2 NEXT" stay as they were.

**Fixes in 21:** a card hover no longer stays on screen after you quit to the Rustler select screen; the card reward window no longer runs off the right edge when the CAP is JACK OUT.

**Known issue in 21 (still not fixed in 22):** Playtest 18 froze in a Tier 2 encounter on the ICE pair beside **MOTION SENSOR**. If it freezes, note the Node's ICE (left to right), the turn and what you had just done, and copy `%APPDATA%\Godot\app_userdata\PANOPTICON\logs\godot.log` before you start the game again.

Please note: did choosing your own start make the opening better? Did 50 CRED change your first Uplink? Were the effect pops readable and not too busy?

---

# Playtest 20 notes (in 21 too; Playtest 20 itself was replaced)

**New in 20: ICE PUZZLE 01, "Strength as a weapon" (ICE-PUZZLE-001, experimental).** The first three ordinary Tier 1 ICE Nodes you enter become **PUZZLE 01A, 01B and 01C**, in that order. They end with the normal card reward *(changed in 22; they gave none in 20 and 21)*.
- **01A:** one FORTRESS whose PULP equals its current STR, so weakening it lowers the hit.
- **01B:** adds an **AMPLIFIER**, whose AMPLIFY key gives the FORTRESS +2 STR (a link badge, the +2 on the STR medallion, and an AMPLIFIED note on the FORTRESS's chip). Breaking AMPLIFY shows "STR −2".
- **01C:** adds a **GUARD**.

The names are placeholders and there's no portrait art: the panel shows the ICE's id. Some routes meet only two Tier 1 ICE Nodes, so you may not see 01C.

**New in 20: SUSPEND (ECHO).** ECHO now starts with **15 cards**: the old 12 plus **PROCESS INTERRUPT**, **DEFERRED EXECUTION** and **CROSS SIGNAL**. SUSPEND pauses one revealed subroutine **without breaking it**: it doesn't fire in the next Corporation Response, then it's active again. It doesn't count as a break (no GUARD hit, no BREACH progress), and DEADLOCK, GUARD and AMPLIFY keys can't be suspended. DEFERRED EXECUTION's subroutine skips the next response and then fires **twice** in the one after, unless you break it first. All three SUSPEND cards are BURNED. A paused key shows steel-blue pause bars ("PAUSED", then "ACTIVE AGAIN"); a deferred one shows a coral ×2. The other eleven SUSPEND cards aren't in rewards or the Uplink yet.

**Changed in 20: BURNED lasts the Node.** A BURNED card is out until you leave the Node, no longer just the encounter: it doesn't come back for the next layer.

**New in 20: music.** Each kind of Node has its own Reverend Hammer loop: the map, ICE, Tier 2 ICE, the SENTRY, THE HEARTH, the Uplink and the other rooms. The EASTER EGG plays the map loop. The loop carries on through a Node's layers and rewards, and crossfades when you move to another Node. The Rustler select screen has **Music**, **Sound effects** and **NUL/REM voice** settings; they're remembered.

**New in 20: Ghostware.** **LUCKY STRIKE** (card rewards offer 4 cards) and **MONEY MULE** (Extractors take 25% more CRED) now work and are for sale in the Uplink. HALCYON's **HEARTH KEY** and **AD BLOCKER** now work too, but only come in THE HEARTH's payload at the end of the run.

**New in 20: art.** All 142 cards have art, the SUSPEND cards included. Every HALCYON ICE now has its own cheery, wary and lethal avatar: SMART LOCK, PANIC ROOM, FIRMWARE UPDATE, NANNY CAM, HOME ASSISTANT, DEADBOLT, ALARM PANEL, MOTION SENSOR, PANIC BUTTON, REPO DRONE, RECURRING DREAM and all three of HOUSE CALL's. The art is compressed, so the download is much smaller; tell us if any picture looks blotchy.

**Known issue in 20 (still not fixed in 21):** Playtest 18 froze in a Tier 2 encounter on the ICE pair beside **MOTION SENSOR**. If it freezes, note the Node's ICE (left to right), the turn and what you had just done, and copy `%APPDATA%\Godot\app_userdata\PANOPTICON\logs\godot.log` before you start the game again.

Please note: did SUSPEND feel different from breaking, and worth a card? Did any Node's music feel wrong for it, or too loud against the sound effects? Did BURNED lasting the whole Node feel too harsh?

---

# Playtest 19 notes (still apply, except where 20 changed them)

**New in 19: fewer CAPS (CAPS-004).** An ICE Node's full clear now gives a random CAP only **1 time in 5** (it was every clear), and there is **no CAP after a BREACH** any more. The SENTRY's package and THE HEARTH still always give one. *(This replaces the Playtest 16 CAPS line below.)*

**Fix in 19:** with three ICE on screen (for example after HOUSE CALL joins), each avatar now stands on the status strip instead of floating above it (AVATAR-FOOT-001).

**Known issue in 19 (not fixed):** Playtest 18 froze in a Tier 2 encounter on the ICE pair beside **MOTION SENSOR**. This build does not fix it. If it freezes, note the Node's ICE (left to right), the turn and what you had just done, and copy `%APPDATA%\Godot\app_userdata\PANOPTICON\logs\godot.log` before you start the game again.

Please note: did CAPS at 1 in 5 full clears feel too rare, about right, or still too common?

---

# Playtest 18 and 17 notes (still apply, except where 19 changed them)

**Playtest 18** tested the new Tier 2 attacks (ICE-SUB-EXP-001b: STR, charge, DEADLOCK and program-choice PULP; Threshold and Spoofable TRACE); the Tier 2 attack checks are at the end of `REDLINE_CORE_LOOP_CHECKLIST.md`.

**New in 17: the cards.**
- **Every card has art** (all 123), and the starter art is lighter (JPEG).
- **One card look everywhere:** the card reward, choice windows and a pinned card now use the same card as your hand. Hover any of them for the full text; a pinned card shows it beside the card.
- **A border colour per card type:** PROGRAM teal, SCRIPT terracotta, PROTOCOL gold, BLOATWARE grey-brown.
- **A red TRACE chip** on cards that add TRACE when played (e.g. 3 on BORROWED CREDENTIALS, 2 on STIM PATCH), next to the BW cost.
- Long names (COUNTERINTELLIGENCE) fit on one line, on the card and in the hover.

**New in 17: ECHO's BORROWED CREDENTIALS costs 1 BW + 3 TRACE** (was 1 BW + 8 CRED), so you can play it with no CRED, even on the Opening Node. LOW PROFILE makes it +2 TRACE.

**New in 17: the map.** At the start of a run you see the Opening Node's row and the **CENTRAL INTELLIGENCE** only. The **SENTRY** and the **EASTER EGG** appear like any other Node, when they're in the next row or a full extraction reveals them. Hovering an unvisited Node, the Opening Node included, shows only its type ("ICE Node"), not its name or ICE.

**Fixes in 17:** a CACHED card you play no longer comes back CACHED when you draw it again; the "Target object freed before starting, aborting Tweener" console warning is gone.

**If the game freezes and closes** (seen once with ECHO, when picking a card to CACHE): it didn't happen again with the `--rendering-driver opengl3_angle` launch option, which points at the Intel graphics driver. If it happens, note the card you picked and copy `%APPDATA%\Godot\app_userdata\PANOPTICON\logs\godot.log` before you start the game again.

Please note: does BORROWED CREDENTIALS at +3 TRACE feel fair for ECHO? Can you tell the card types apart at a glance by their border? Did hiding the SENTRY change how you planned your route?

---

# Playtest 16 notes (still apply, except where 17 changed them)

Notes written for Playtest 16. Changed in 17: BORROWED CREDENTIALS's cost, and the SENTRY and EASTER EGG are no longer shown from the start.

**New in 16: Rustlers.** Choose **the Generalist, ECHO or RIOT** (each with its portrait; hover for its deck style and ORIGIN). ECHO: quiet, low TRACE (**LOW PROFILE**: every TRACE gain is 1 less). RIOT: loud, strong above 20 TRACE (**REDLINER**: +1 BW a turn while TRACE is 20 or more). Their own reward cards aren't in this build yet, so their Rustler reward slot offers a shared card.

**New in 16: TRACE (TRACE-002). There are no strikes and no LOCKDOWN.**
- When TRACE reaches **40**, a **TRACER** goes into your draw pile (the **TRACER INSERTED** banner, and the card flies into your DECK) and TRACE drops to **20**. Every time.
- **TRACER** is **DEAD CODE** (can't be played) and **PERSISTENT** (can't be BURNED; you can discard it). If it's in your hand at the end of your turn: **+3 TRACE**, and **Black ICE joins** the encounter if there isn't one (never after a BREACH). On the next Corporation turn the Black ICE **sets up**: it shows its first subroutine and fires nothing; it fires from the turn after.
- You can always leave a Node early now.

**New in 16: CAPS (CAPS-002, CAPS-003).** All **twelve** CAPS are in: JACK OUT, REFRESH, MEMORY SPIKE, STABILIZER, ZERO-DAY, SYSTEM RESTORE and NEW IDENTITY (TRACE to 0 and every TRACER removed) join the five commons. You now get CAPS: **a random CAP for every full Node clear**, and a **20% chance after every BREACH**; random, 60% common / 30% uncommon / 10% rare (the Uplink shelf too). With your 3 slots full, the **CAP RACK FULL** window asks which to replace, or LEAVE IT.

**New in 16: THE HEARTH (the boss, row 16).** One encounter, three ICE: **SMART SPEAKER** (SPAM, TRACE 2), **THERMOSTAT** (PULP 2 and **GUARD 3**), **THE HEARTH** (concealed: TRACE 3 ▸ DISCARD, PULP 3, two DEADLOCKs; *changed in 21, VOID-002: its first subroutine starts revealed*). **GUARD**: breaking THE HEARTH's 4th key while THERMOSTAT's GUARD is still up costs **PULP 3 at once**; break the GUARD first to avoid it. Breaching it **restores your VITAE to full**; survive the parting shot and you get **+100 CRED**, HALCYON's Signal barcode, a **payload** (choose 1 of 3 Ghostware: one HALCYON, two general; HALCYON's three don't do anything yet), a CAP and the card reward.

**New in 16: the map.** Paths no longer cross: each path runs left, straight or right, so your route choice locks you in (like Slay the Spire). Only ICE can follow its own type. At most 2 Uplinks before the **SENTRY** (the Mini-Boss, MEMORY LANE). Row 10 is an **EASTER EGG**: a free random Ghostware you must take (in HALCYON's friendly room). The boss is the **CENTRAL INTELLIGENCE**. No row counter; one Uplink name, BLACK MARKET UPLINK.

**New in 16: the Uplink.** Click **DECK** to see every card in your deck; VITAE, TRACE and CORTEX show in the bottom bar; the Clinic shows your CORTEX as icons before and after you remove some.

**Also:** PROGRAM cards show their **RAM** (a teal chip) and the hover says "1 BW · 1 RAM"; LOYALTY PROGRAM has its own avatars.

Please note: did losing strikes make TRACE feel clearer or too soft? Did the TRACER in hand make you discard it or race to BREACH? Was the GUARD choice at THE HEARTH interesting (rush or disarm)? How often did CAPS turn up, and did you use them? Did the non-crossing map make route choice matter? ECHO vs RIOT vs Generalist: which felt best?

---

# Playtest 15 notes (still apply, except where 16 changed them)


**Build:** HALCYON PLAYTEST 15, `0.15.0-playtest.15`, cut from `architecture-v2` (RELEASE-002; the source revision is in `BUILD_COMMIT.txt`). The selection screen shows **HALCYON PLAYTEST 15 · CORE LOOP · 0.15.0-playtest.15**.

Still the **core-loop test** (the Generalist only) on the 16-row HALCYON map from Playtest 14 (its notes follow and still apply). Fill in `REDLINE_CORE_LOOP_CHECKLIST.md`, including its new *Playtest 15* section.

**New in 15: rules (Core Rules, 2026-11-29).**
- **Boosts last:** an Icepick boost now lasts until that Icepick is uninstalled or the Node ends (across turns and into deeper layers), not just the turn.
- **ICE recharge:** every ICE recharges on its own fixed schedule (Tier 1 every 2 or 3 Corporation Responses; Tier 2, the Black ICE and MEMORY LANE every 4 or 5). On that response none of its subroutines fire and it shows **RECHARGING**. There's no countdown: the same ICE always keeps the same rhythm, so you can learn it.
- **DEADLOCKs call home:** an unbroken DEADLOCK adds TRACE each response it fires in: nothing the first time, then 1, 2, 3… Leaving only the DEADLOCKs to drain the reserve now costs TRACE. The incoming TRACE forecast includes it.
- **FORTRESSES revised:** high STR, 2–3 subroutines each (DEADLOCK counts). COOKIE WALL STR 9 · AUTO-RENEW 9 · TERMS OF SERVICE 11 (three subroutines each); SMART LOCK 12 · PANIC ROOM 11 · DEADBOLT 12. MEMORY LANE is unchanged.
- **SKELETON KEY** was introduced in Playtest 15. For current starter membership and card rules, consult the canonical [card database](../godot/data/cards.json) and generated [Rustler decks](REDLINE_RUSTLERS.md). Historical Playtest 15 details remain available in [the tagged guide](https://github.com/Punkwork/REDLINE/blob/playtest-15/docs/HALCYON_PLAYTEST_GUIDE.md). Test its usefulness after weakening ICE.

**New in 15: screen.**
- **CORTEX** shows beside VITAE (counters and the −DRAW they cause); incoming CORTEX shows beside incoming PULP.
- **Icepick cards say what they break:** "ICEPICK (TUMBLER)", "(ANY)"…
- **Fixes from Playtest 14:** the card-reward hover now shows above the reward panel; the Rustler select screen fits the window; the LETHAL lens sits under the ICE's name, off its face.

Please note: how often did recharge give you a breather, and did you start to learn an ICE's rhythm? Did DEADLOCKs calling home change when you breached? Did SKELETON KEY earn its 2 RAM? Did the FORTRESSES feel too easy or too hard?

---

# Playtest 14 notes (still apply, except where 15 changed them)

**Build:** HALCYON PLAYTEST 14, `0.14.0-playtest.14`, cut from `architecture-v2` (RELEASE-002; the source revision is in `BUILD_COMMIT.txt`). The selection screen shows **HALCYON PLAYTEST 14 · CORE LOOP · 0.14.0-playtest.14**.

This build is still the **core-loop test** (STRIP-001: the Generalist only; break, defend, build) on the Playtest 13 encounter screen, now with **a full 16-row HALCYON map**. Fill in `REDLINE_CORE_LOOP_CHECKLIST.md` (one row per encounter) and note anything about the map, the Uplink and Tier 2 ICE.

**New in 14: the HALCYON map (MAP-003f).**
- **16 rows on every route:** the Opening Node (COOKIE BANNER) *(changed in 21, OPEN-003: row 1 offers 2 or 3 starting points)*, 14 more Nodes, then the boss. Each run uses one of 20 pre-generated maps. There is no escape: beating the boss ends the run.
- **What you can see (MAP-003a):** the map shows only the **next row's** Node icons, plus the **boss**, which is always shown. *(Changed in 17, MAP-UI-004: the Mini-Boss is no longer shown from the start; it appears when the next row or a reveal reaches it.)* **Extract every CRED from an ICE Node** (every layer's reserve) and the map reveals every Node up to **3 Nodes ahead** of it, for the rest of the corporation. Leaving a Node early reveals nothing. Hover a Node for its type; a Node you haven't entered doesn't show its ICE.
- **Node types:** ICE, **Black Market Uplink**, SAFEHOUSE (heal 10 VITAE), DEAD DROP, Console Lab and SIGNAL UNCLEAR. Every route has 2–3 Uplinks and at least one of each of the others. DEAD DROP, Console Lab and SIGNAL UNCLEAR open their painted room with a LEAVE button only; their services aren't built yet.
- **Black Market Uplink (UPLINK-SPEC-001):** 8 cards (5 common, 2 uncommon, 1 rare; one at half price), 3 CAPS and up to 3 Ghostware from the 13 now for sale (HEARTBEAT, MINIMAL INSTALL, ONE-TRICK, and new in 14: EXPANDED MEMORY, OVERCLOCKED BUS, BLEEDING EDGE, NEURAL BUFFER, COLD STORAGE, LONG MEMORY, FIRST CONTACT, CHAOS ENGINE, BLACK MIRROR, BURNOUT CHIP; 100 CRED, or 75 for those with a drawback). Hover a medallion for its effect. HEARTBEAT, MINIMAL INSTALL and ONE-TRICK show initials (no icon yet); the rest show their painted icons. Ghostware lasts the run and works at once. BLACK MIRROR's 10-TRACE drawback waits for the next corporation, which this build doesn't reach. Click an offer you can afford to buy it; cards join your deck. The **Clinic** removes CORTEX (30 CRED per counter, 25% off for 2 or more). Stock is set when you arrive and doesn't refresh.
- **CAPS are in:** buy them at the Uplink (and CAPTCHA's bonus CAP). They sit in the CAPS slots at the top of the encounter screen: click to inject (0 BW, your turn); CRACKER is aimed like PROBE. Buying a CAP with a full rack asks which one to replace (CAPTCHA's bonus gives none when the rack is full).

**New in 14: ICE tiers by row (MAP-TIER-001).**
- **Rows 2–8: Tier 1**, the familiar HALCYON encounters (CAPTCHA, CONSENT WALL, DOORBELL, TERMS & CONDITIONS), one layer each.
- **Row 9:** the **Mini-Boss** *(changed in 21, MAP-005: always the Mini-Boss; the 2-layer Tier 2 ICE Nodes are in rows 10–15)*, or an ordinary **Tier 2** ICE Node with **2 layers**. The Mini-Boss shows only as its category on the map; enter it and you must fight.
- **New in 14: MEMORY LANE**, HALCYON's Mini-Boss, the family photo album in the cloud. One FORTRESS, STR 8: PULP 3 · TRACE 2 + SPAM (one key) · HARDEN 1 · PULP 4 · DEADLOCK ×2 (break it twice). Its signature attack **FOND MEMORIES** can't be broken: after every 2nd Corporation Response, 2 **MEMORY** cards are shuffled into your draw pile. MEMORY can't be played; each one in your hand at END TURN removes 2 SHIELD (the dashed blue −N beside your SHIELD meter shows what's coming). DEFRAG discards one; UNINSTALLER burns one. The two album lamps on its panel count the responses: when one is lit, the next response brings memories. Beat it for a choice of 3 rare cards plus a Ghostware and a CAP. Please note: did you rush the DEADLOCKs or stay to extract, and did MEMORY change a decision?
- **Rows 10–15: Tier 2**, with 1 or 2 layers. Tier 2 ICE: SMART LOCK, PANIC ROOM, LOYALTY PROGRAM, FIRMWARE UPDATE, NANNY CAM, HOME ASSISTANT, REPO DRONE, FREE TRIAL, ALARM PANEL, MOTION SENSOR, DEADBOLT, PANIC BUTTON. In a 2-layer Node, layer 2 adds a Tier 1 ICE beside the Tier 2 one. Card rewards use the Tier 2 odds (better rares). New effects: **PURGE ALL** (FIRMWARE UPDATE removes every virus counter) and DEADBOLT's "STR can't be reduced below 3". The plate reads TIER 1 / TIER 2.
- **Tier 2 values are working values** (the designer's quickest method: the design table plus the core-loop +2 STR and FORM-002). They have fewer subroutines than today's Tier 1, so **Tier 2 may feel easier than Tier 1**: please note how it compares.
- **CRED reserves vary (CRED-RESERVE-001):** every run rolls each layer's reserve within ±20% of its base: Tier 1 about 12–18, Tier 2 about 18–28 (layer 1) and 24–36 (layer 2); COOKIE BANNER is always 23. Note what you extract per corporation.
- **The boss (row 16)** was a 3-layer stand-in. *(Playtest 16: it is THE HEARTH; see above.)*

**New in 14: encounter reveals (HALCYON-REVEAL-001) and boss avatars (BOSS-AVATAR-001).**
- **Entering MEMORY LANE** plays a full-screen reveal (about 3 s): **WARNING**, then black, then **HALCYON SENTINEL ACTIVATED**, then black, then **MEMORY LANE**, which settles into the encounter's header plate. **Entering the boss** plays the longer one (about 4 s): **WARNING**, **HALCYON CORE INTELLIGENCE ACTIVATED**, then **THE HEARTH**, and the ICE windows open left to right. Input waits until the reveal ends; with Reduced motion on, both are shorter plain fades.
- *(Playtest 16: THE HEARTH is built; its reveal now opens SMART SPEAKER, THERMOSTAT and THE HEARTH.)* Before 16, the boss was the stand-in above, so THE HEARTH's reveal opened the stand-in's ICE (COOKIE WALL first), not SMART SPEAKER, THERMOSTAT and THE HEARTH, which aren't built yet. The sounds are placeholders.
- **MEMORY LANE has its own avatar** (the photo-album lady), always in its LETHAL look.
- Please note: was each word readable, did the order (one screen at a time, black between) feel right, and did it feel too long on a second visit?

**Other changes since Playtest 13**
- **Signal barcodes (SIGNAL-002):** the First Signal punch cards are now barcodes. Beating the boss gives HALCYON's barcode; hover the eye for "Signal barcodes n / 3". The barcode art is a proposal under designer review.
- **CORTEX (CORTEX-001):** each CORTEX point now also discards a random card from your hand at once (CACHED cards included), as well as −1 DRAW.
- **Cards:** PROBE is choose-one (−2 STR, or reveal every hidden subroutine on a VOID), each extra PROBE on the same ICE in a turn costing 1 BW more. BURNED cards are out for the rest of the Node, then return to your discard pile *(changed in 20, BURNED-002; it was the rest of the encounter)*. PIVOT breaks a subroutine whenever its target is at 0 STR. NULL POINTER and GHOST SIGNAL cost 1 BW. VOID ICEPICK reveals the next hidden subroutine after each break; TASER's breaks switch off that ICE's PARTING SHOT for the encounter; STACK SMASH hits every ICE; REPRISE repeats your previous SCRIPT with a fresh target. Ten new playtest cards are in the reward pool, and PROTOCOLS now last the encounter, then go to your discard pile.
- **Screen:** the shared hover inspector, new event banners and typography, CRED-cost chips on cards that cost CRED, 83 new card illustrations, and the Playtest 13 feedback fixes (ledger box, voice lines no longer overlap, undimmed card art in the inspector).

---

# Playtest 13 notes (still apply)

Playtest 13 was the **core-loop test** (STRIP-001) with the **new encounter screen** (Architecture V2, ARCH-V2-003 to 007). The rules are the same as Playtest 12 (the rules engine is unchanged; one fix: every Rustler now gets a card reward at a full clear). The selection screen shows **HALCYON PLAYTEST 13 · CORE LOOP · 0.13.0-playtest.13**. Fill in `REDLINE_CORE_LOOP_CHECKLIST.md`, including its new *Playtest 13* section.

**New in 13: the encounter screen.**
- **Top bar:** the all-seeing eye (top left) is the hostile-reveal lamp (green to red, red pupil pulsing) with three strike lamps under it *(gone in 16: no strikes)*; hover it for the Node, layer, strikes, Signal barcodes and the KEY LEGEND. Turn counter, whose turn, TRACE, the Ghostware reel (up/down arrows), CAPS slots (Playtest 14: CAPS are in; see above). Active PROTOCOLS are on the paperclipped note under the program CRT: one icon each, any number, scrolling when they fill it; hover or Tab to an icon for its card (UI-PROTOCOL-001). They last the encounter, then go to your discard pile.
- **ICE windows:** the corporation's room behind the avatars (the hostile room shows through as TRACE rises; the picture drops toward 16-bit), lit subroutine keys (hover for the full rule), virus counters, momentary speech bubbles.
- **Rail:** NEXT RESPONSE in firing order; at its left end the layer marks, your CRED and the layer's CRED (red ants run left when you extract). Hover or click the rail for the log.
- **Cards:** click a card to play it, or drag it above the tray. Targeted cards (PROBE): press and hold, drag the arrow onto an ICE, let go. PROGRAMs: drag onto the CRT (it glows) or click. Cards you can't play now are dimmed (hover says why). CACHED cards show ∞ or turns left. Every choice has SHOW BOARD.
- **Bottom right:** VITAE, BW, RAM, SHIELD, incoming PULP (PARTING SHOT after a BREACH), then deck / discard / burned (click to view; NEXT DRAW on the deck's hover) and the round END TURN button.
- **NUL/REM:** speaks; hover a speaker grille (either end of the rail) for the words; click it or press M to mute.
- **Banners:** RUSTLER TURN, CORP COUNTERMEASURE, MASK OFF, LOCKDOWN *(16: MASK OFF and LOCKDOWN are gone; TRACER INSERTED is new)*, DEADLOCK BREACHED, LETHAL, PARTING SHOT, RESERVE EXTRACTED.
- **The old screen**, for comparison: quit the game, open `%APPDATA%\Godot\app_userdata\PANOPTICON\redline_flags.json`, set `"legacy_encounter": true`, start again (set it back to `false` for the new screen).

In Playtest 13 the map, rewards, SAFEHOUSE and menus kept their Playtest 12 look. Playtest 14 rebuilds the map and adds the Uplink and Node rooms; rewards, SAFEHOUSE and menus still have the old look.

---

# Playtest 12 notes (still apply)

This Windows build is the **core-loop test** (STRIP-001): the Generalist only, HALCYON's first four map rows, and only break, defend and build. The selection screen shows **HALCYON PLAYTEST 12 · CORE LOOP · 0.12.0-playtest.12**. New in 12: fixes from Playtest 11 (a pinned card can no longer get stuck on screen; the per-type sounds now play), the parting shot total shows after a BREACH, untargeted cards can be dropped anywhere above the hand, key tips explain every effect, unplayable cards dim, and TERMS & CONDITIONS is eased (AMEND +1, TERMS OF SERVICE PULP 3). From 11: TRACE riders (TRACE X ▸ effect: the effect happens only if some of that TRACE lands) and the JAMMER card; CONSENT FORM joins TERMS & CONDITIONS and its AMEND makes TERMS OF SERVICE hit harder; DEFRAG discards 1 then draws 2; the parting shot plays on screen with a sound for each subroutine type. From 10: Icepick boosts last only until the end of your turn (PROBE still lasts the encounter); every ICE has 1–2 more subroutines, one with two effects; new effects HARDEN (ICE +STR), SHIELD BREAK and RETALIATE (PULP per broken subroutine); DOORBELL CAM deals CORTEX. From 9: ICE turn WARY below half STR, and LETHAL (PULP and TRACE double, Black ICE excepted) once they are also half broken; TRACE subroutines +2, PULP +1. Core-loop rules: 3 BW a turn; PROBE costs 0 BW, +1 BW for each extra PROBE on the same ICE that turn, and reveals a VOID's face-down subroutine; BURST costs 3 and gives 5 BW, costing 1 more each time that copy is played; when you BREACH, every unbroken showing subroutine fires once as a parting shot; your next hand is drawn before the corporation acts; ICE are +2 STR, with no passives. Fill in `REDLINE_CORE_LOOP_CHECKLIST.md` (one row per encounter).

The rest of this guide describes the full slice.

Playtest 7 rebuilds the encounter screen in the painted concept interface (ENC-CONCEPT-001): ICE cabinets with the new AUTO-RENEW and CAPTCHA characters, icon keys with rules on hover, white card faces in a copper hand tray, the mushroom END TURN button and a KEY LEGEND card. ICE and cards without painted art yet use the older drawings. Playtest 6 added corporate newsreels and hesitation lines, local personalized ads, and a relocation notice followed by THE CARBON. Open the ledger from DEAD DROP in the run menu. The nine island names are working copy. See the repository fixtures for Central Node punch-card arrival, LUCIDA record edits and PATCHWORK grafts.

## Get the Windows build

Open the latest build on `release` (Actions run and artifact links are in `docs/HANDOFF.md`). Download the `PANOPTICON-HALCYON-PLAYTEST-…-Windows-x86_64` artifact named for this build's version, extract it, and run `PANOPTICON_HALCYON_slice.exe`. The executable is unsigned and runs without installing Godot.

Include the source revision from `BUILD_COMMIT.txt` in reports. `SHA256SUMS.txt` contains the executable's SHA-256. Use the bundled **Playtest QA Checklist v0.5** (`REDLINE_PLAYTEST_CHECKLIST.md`). Mark checks for unavailable routes, features, or later mechanics **N/A**.

## Changes since Playtest 4

- **Atomic Deco Punk Phase 1.** TRACE and strikes gradually reveal HALCYON's surveillance backdrop. The Rustler HUD has toner wear and code strips, and the corporation uses Poiret One for display headlines. The prototype music mix follows the encounter state. Card actions have mechanical sound cues. Music volume, mute and reduced motion are available.
- **Turn cleanup.** END TURN has no free HOLD prompt. Remaining non-CACHED cards go to discard after the response. The next Rustler turn draws six at base DRAW. Card-granted CACHE still applies.
- **Encounter controls.** Drag a PROGRAM into the gold connector in the left PROGRAM BAY. Hover or click an installed PROGRAM to inspect it. Icepicks can still be dragged to subroutines.
- **SCRIPTs and inspection.** Drag targeted SCRIPTs onto eligible ICE and untargeted SCRIPTs onto the upper half of the encounter. Enter plays the selected card or starts target selection when browsing by keyboard. Right-click a hand card for a centered 150% preview. Right-click the preview or the same card again, or press Escape, to close it.
- **Display.** The backdrop fills the fullscreen window. ICE avatars and faces are 25% larger.
- **Scope.** HALCYON's four-row route is playable. The IRONWATCH and LUCIDA facades are present in the project and their routes remain outside this build.

## What to try

| Mechanic | Rule and where to see it |
|---|---|
| REJECT ALL | One DEADLOCK, two slots in a three-entry pool. BOOTING still locks it until turn 3. Enter COOKIE BANNER and watch the reel. |
| FOOTPRINT | Permanent cards excluding Bloatware. Bottom-right HUD shows count / corporation cap and band. HALCYON cap 22; GHOST ≤16, LEAN 17–22, HEAVY >22. Later caps are 29 / 35. |
| Bloat tax | At entry to each ICE Node, gain 1 TRACE per card above cap. The log reports it; TRACE-reduction abilities apply normally. The short starter decks may never reach the cap in this slice. |
| Optional GHOST draw | Selection-screen option, OFF by default. When enabled, GHOST decks draw one extra card on each encounter's first turn. |
| Deck analysis | Click **DECK / COVERAGE**. See duplicate-aware key-card draw estimates, tag density, and FORTRESS / TUMBLER / VOID coverage. Estimates use nominal encounter length, not a promise about the next shuffle. |
| Rewards and DECOMPILE | A full-clear reward offers three cards, DECOMPILE, or skip. DECOMPILE removes a permanent card instead; disabled choices explain the 10-card floor or loss of the last type answer. Reward tooltips show projected draw estimates. |
| REBOOT | Drawing from empty draw with nonempty discard reshuffles it. The current draw finishes before triggers resolve. HUD estimates turns until REBOOT and shows AMP. FORCE REBOOT explicitly shuffles discard into draw and burns. |
| AMP | Lasts for this Node. Adds to per-turn output and strain effects: ROT / SCRAMBLE / BLIND / LEECH gain AMP once per active strain, not per counter. Also increases WARM BOOT and SHORT LOOP outputs. ROLLING RESTART adds one AMP per REBOOT. |
| SCAN | Play PORT SCAN. Its choice shows up to three top cards. Click cards to send to the bottom in click order; click again to undo. Finish SCAN, then draw one. Unselected cards retain order. |
| BURN | GARBAGE COLLECT chooses another hand card to burn, then draws one. Burned cards return next Node; the permanent deck is not pruned. TAIL CALL retrieves a chosen SCRIPT from discard. |
| CHAIN | HUD shows last card's tags. PIVOT follows CLOAK for −3 rather than −2 STR; COVER FIRE follows EXPLOIT for 5 rather than 3 SHIELD. HANDOFF follows CLOAK to draw one. KILL CHAIN draws once per bonus, at most twice per turn per copy. Playing Programs / Protocols changes the last card; Icepick actions do not. Resets each turn. |
| Hand cleanup | END TURN has no free HOLD prompt. Discard remaining non-CACHED cards after the response, then draw 6 at base DRAW on the next Rustler turn. Card-granted CACHE persists. |
| TUMBLER TUMBLE | Breaking a slotted subroutine removes it for this encounter. Later slots slide back and the next unbroken pool entry wraps into the last slot, active immediately. It is breakable now and fires this turn if left unbroken. Rotation skips removed entries and stops when all survivors fit; spare slots show EMPTY. Partial DEADLOCK ×N breaks stay put until the last step. BOOTING and TRIPWIRE remain. Try CAPTCHA: break DISCARD or its first DEADLOCK and watch the incoming TRACE 2. Icepick, card and WORM breaks all tumble. |
| STR floor / ZEROED | ICE STR bottoms at 0. Excess ordinary reduction is lost; later gains rise from 0. Spare ROT counters remain and keep holding STR at 0. The first drop from positive STR to 0, by any source, consumes that ICE’s one ZEROED for the encounter and shows a ZEROED marker. ICE starting at 0 or protected by a positive STR floor cannot be ZEROED. Only a card printing ZEROED receives a bonus. |
| MARGIN / OVERKILL | Break buttons show effective Icepick STR minus ICE STR after required boosts. SCALPEL's OVERKILL 2 makes its break component free. TOLL and boosts remain additional costs. STACK SMASH counts EXPLOIT plays including itself. Normal reveal, BOOTING and SEQUENCED restrictions remain. |
| RIOT ZEROED cards | FLATLINE: 0 BW, +2 TRACE, −2 target STR; ZEROED −4 TRACE. KNOCKOUT: 1 BW, −3 STR; ZEROED break one visible/active subroutine. SECOND WIND: 0 BW, −1 STR; ZEROED +1 BW. Orange ICE borders identify targets a playable ZEROED card in hand would finish. Rewards label these cards DRILL. Bonuses occur only on the first positive-to-zero transition. |
| NULL POINTER | Replaces INTEGER UNDERFLOW. 1 BW (NULL-POINTER-001), target ICE at 0 STR, break two subroutines including DEADLOCKs, BURNED. Normal reveal, BOOTING, SEQUENCED and DEADLOCK ×N step limits apply. Invalid positive-STR targets spend nothing. |
| Virus cash-outs | CULL lets you select up to three individual counters, with 2 SHIELD each; Finish stops early. HARVEST removes all target LEECH for 3 CRED each, capped by reserve. WORM continues spending two counters for one break step. |
| COMPILE | At SAFEHOUSE choose COMPILE instead of healing. Select two **different SCRIPT IDs sharing a tag**, first effect then second. They become one permanent card with union tags and both effects; summed BW cost capped at four, plus summed TRACE / CRED costs. Choices resolve in order; targeted halves use the selected ICE. Either half burning burns the combined card. Cannot compile the result again. CLEAN BUILD reduces its BW cost. |
| Lean-deck cards | MINIMALIST gives the first break action each turn free while GHOST. ZERO FOOTPRINT burns for TRACE relief equal to cards below cap, maximum ten. Find these and the other new cards in reward pools; offers are random. |
| Reward needs | Labels above relevant cards show **↯ DRILL**, **▣ HULL**, **◇ COVERAGE** (multiple allowed). One-shot defence alone is not a HULL engine; cards outside those roles have no label. |
| Route and reserves | *(Playtest 14: superseded by the 16-row map and Tier 2 rows above.)* All current non-opening slice Nodes are Tier 1: one layer each. Their first layer is retained. COOKIE BANNER reserve is 23 (15 ×1.5 rounded up); other retained layers have 15. Extraction pays only actual reserve, without a full-extraction bonus. |

New shared cards: WARM BOOT, ROLLING RESTART, FORCE REBOOT, SHORT LOOP,
PORT SCAN, GARBAGE COLLECT, TAIL CALL, PIVOT, COVER FIRE, KILL CHAIN,
SCALPEL, MINIMALIST, ZERO FOOTPRINT. Rustler additions: HANDOFF (ECHO),
STACK SMASH / NULL POINTER / FLATLINE / KNOCKOUT / SECOND WIND (RIOT), CULL / HARVEST (VECTOR), CLEAN BUILD
(GENERALIST).

## Implemented hooks, outside the natural route

These are verified in rules tests and controlled UI fixtures, with no invented
acquisition flow or changed ICE numbers:

- **DEADLOCK ×N:** one break removes one step; partial progress appears as `1/2`.
  Card breaks and WORM follow the same rule. No existing roster entry was assigned
  an unspecified multiplier.
- **ESCALATE ↑:** TRACE, DISCARD and FORGET increase by one after each actual
  resolution; the chip shows its next value. Broken/skipped effects do not grow.
  No existing ICE was assigned an unspecified ESCALATE effect.
- **Tier 2 odds:** one layer 45/40/15; two layers 30/45/25. Tier 1 uses 60/30/10.
  *(Playtest 14: Tier 2 Nodes are on rows 9–15 of the map.)*
- **FREE TRIAL:** HALCYON Tier 2 data and REBOOT → INSERT SPAM trigger; placed
  with the other Tier 2 ICE in Playtest 14. PATTERN ANALYSIS (IRONWATCH CHAIN → PULP 1)
  and RECURRING DREAM (LUCIDA REBOOT → FORGET 1) likewise await their routes.
- **Ghostware effect hooks:** HEARTBEAT (REBOOT −2 TRACE), MINIMAL INSTALL
  (GHOST Node starts with +1 AMP), ONE-TRICK (+1 BW/turn, no reward growth at
  cap−4), DEAD MAN'S POCKET (deferred). Acquisition is deferred. DEDUPLICATOR
  awaits FUSE.

For a developer screen check, run `godot --path godot --script
res://tests/shot_playtest3.gd` with an existing `SHOT_DIR` directory and display.
It renders deck analysis, hand cleanup, SCAN, CULL/STR floor, reward roles, DECOMPILE,
COMPILE, ZEROED target highlighting/markers, TUMBLE motion and settled slots,
and an explicitly controlled DEADLOCK ×2 / ESCALATE fixture.

## Existing mechanics and scope

BASIC EXTRACTOR remains 3 CRED/turn. BORROWED CREDENTIALS costs 1 BW + 3 TRACE (ECHO-006, Playtest 17; it was 1 BW + 8 CRED),
selecting a FORTRESS or VOID for HUSH this turn. SMASH & GRAB's paid uninstall
still CACHES another hand card until the end of the next Rustler turn; ordinary
free unload does not. Early exits in any future multilayer Node give no card or
DECOMPILE reward. The separate Clean Node CRED reward remains.

Choose VECTOR's PATIENT ZERO target before playing cards. Scroll large hands;
all cards and the END TURN button should remain accessible. Try all four Rustlers
and record unclear choices, incorrect costs, crashes, turns per encounter and
VITAE loss before proposing balance changes.

Uplink/REFACTOR (50 CRED once per visit), PATCHWORK/FUSE, CAPS, other corporation
routes, Central Nodes, escape, Ghostware acquisition and the Phase 7 pool redesign
remain outside this slice. Conditional turn-4 BOOTING and PACE-006 safety valves
were not implemented. Mark applicable full-game checklist items **N/A — outside
this slice**. Bot results measure this simple policy, including reported stalls;
they do not establish human balance or full-run deck-size targets.

## VIS-001 — The Friendly Lie encounter candidate

The Friendly Lie encounter is included in Playtest 7. The repository stores its PNG fixtures in `docs/visual/fixtures/vis-001/`.

- Corporate app background and mascot objects sit above the Rustler's paper/toner interface. The black scan tag under each mascot is the rules authority: STR, passive text, subroutine effects, DEADLOCK progress, hidden entries, broken history, viruses and ZEROED. Scroll the encounter area when there are extra rule rows. The white NEXT RESPONSE strip follows the actual upcoming response and scrolls horizontally if needed.
- Cheery faces become wary when something on that ICE is broken or TRACE reaches 20. A shown next-response PULP hit of 5+ or positive CORTEX makes that ICE lethal; the working threshold is tunable in the main scene inspector. Biggest visible PULP and newly tumbled entries receive red chips. Hidden effects remain `? HIDDEN` until the existing reveal rule permits disclosure. BREACH knocks the mascots out while keeping the scans readable.
- At TRACE 20 the background flickers, panels split at the edges, and a one-time corporate toast appears. Strike 1 shows “We see you.” and the TRACER that Game actually inserted; click to dismiss or wait 2.5 seconds. TRACE in the HUD is the real post-strike value. Strike 2 keeps the hostile background and brings in HOUSE CALL; all corporate mascots become lethal. Rustler controls and rule text keep their style.
- Six full-size paper cards fit the hand; seven or more overlap in a fan. Hover a card to raise it, or use the mouse wheel / left and right arrow keys while browsing the hand. Right-click to inspect. No maximum hand size was added. Corporate TRACER/SPAM look deliberately different from Rustler cards.
- Installed Programs and Protocols appear in the taped RIG/RACK strip above the hand. Drag an installed Icepick onto a visible subroutine to use that particular pick. Hover shows legality/cost; illegal drops spend nothing. Click its name for inspection, use `+STR` for manual boosts, and use its existing unload/CACHE actions as appropriate. Normal click-to-break still selects the cheapest legal Icepick.
- Drag a playable hand card onto the encounter/ICE to play it; targeted cards require a compatible ICE. DOORBELL CAM follows the hovered/dragged card with its pupil. Dragging a CLOAK card shows the current WATCHER TRACE consequence. DOORBELL CAM is STR 3. Its PULP 4, CORTEX 1 and DEADLOCK reveal in order as each first fires. BW slits fill from the left as BW is spent; numeric BW remains authoritative for bonuses.
- Toggle REDUCED MOTION on selection or in the encounter. It persists across launches and removes ambient bob/blink, shake, flicker, reels and typing. State changes remain readable, and the Corporation Response still takes at least five seconds. VOICE / M and END RUN keep their existing functions.

Fixed-value FORTRESS PULP rolls at the start of the Rustler turn. The printed value swings by −2 through +2, or by ±3 on 30% of rolls, with a minimum rolled value of 1. The same next-response number appears on the ICE and in the response strip and is applied after SCRAMBLE reductions. PULP-002 curves keep their designed patterns. Curve B now shows the next number from its shuffled bag.

The turn-3 fixture advances two real Corporation Responses and resolves CAPTCHA's discard choice. Actual TUMBLER rotation means TRACE 2 occupies slot 1 and TRACE 3 tumbles into slot 2 after the second DEADLOCK is broken. CAPTCHA is wary after the break. VIS-001 turn 3 shows both mascots wary. In CHROME-001 02b, AUTO-RENEW turns lethal from its rolled PULP 6. The CHROME-001 04 Cracking sequence starts from turn 1 and shows both wary until Mask Off, when all mascots turn lethal. Preparation cards/budgets and the eight-card hand are deterministic test fixtures, not claims about starting decks or balance.


## CHROME-001 — playable Chrome Deco encounter refinement

The ten PNGs in `docs/visual/fixtures/chrome-001/` show the live Godot encounter included in Playtest 7.

The CAPTCHA fixture uses actual AUTO-RENEW/CAPTCHA stats and Generalist cards. AUTO-RENEW starts at STR 5 and CAPTCHA at STR 4. CONSENT FORM and REJECT ALL now show PULP 3, and CONSENT FORM has no passive. The atrium and pearl/chrome mascot shells are illustration assets; every face, rule, cost and control remains live. ICE rules now sit on pearl-enamel service plaques with slate lettering, silver edges and restrained teal accents. Hidden and broken chips use pale dashed/struck-through states; rules retain a solid backing against the architecture. Card art is a six-motif prototype atlas, reused by role while preserving authored card text. It does not introduce new cards or effects.

At TRACE 20 the same atrium reveals a partial surveillance view. First strike shows hostile lighting and the existing “We see you.” modal; second strike reveals the cameras, processing rails and restraint stations while the paper interface remains unchanged. All thresholds and TRACER/Black ICE effects still come from Game.

For the interaction sample, drag the installed FORTRESS Icepick onto AUTO-RENEW S1. Legal rows have dashed dark-teal outlines; the hovered target has a solid outline and the separate top-center feedback box shows the exact BW cost and MARGIN. In this fixture the initial break costs 4 BW including boosts. Release to break: the rule is struck through, the feedback confirms the cost, and AUTO-RENEW’s remaining rolls determine whether its mood is wary or lethal. Dragging that FORTRESS pick onto CAPTCHA instead shows a red outline and “NO TUMBLER ICEPICK”; releasing spends nothing. The small drag cursor avoids putting a duplicate card-length label or native tooltip over rules. Card hover/keyboard browsing raises the card with a warm instrument-amber edge. Existing reduced-motion and five-second-response behaviour remain.


## CARDS-001 — vintage slot cartridges

Rustler card types now have distinct physical constructions: SCRIPT instructions in stamped steel/Bakelite with fuse/resistor hardware; PROGRAM devices in cast aluminum with vacuum tubes and metal-can transistors; PROTOCOL relay carriers in celadon enamel with terminal blocks/wiring. Contacts and insertion rails make them read as heavy plug-in cartridges. Live rules print directly on the board faces alongside photocopied collage illustrations.

BW is printed on a raised rating tab at the upper-right chassis edge, largely outside the white label. Common cards have a plain single-notch finish; uncommon cards add two indexing notches and a small brass fitting; rares use three notches and fine double-metal detail. Full rarity labels remain visible, so color alone is not required. STARTER stays STARTER; rarity/reward odds and costs are unchanged. The new frames are used in the hand, READY RIG choices, reward offers and inspection. Protruding parts are included in hit-testing and choice-scroll padding. The shallower hand fan makes room for the hardware without a hand-size cap.

Card titles now print directly on each light face instead of a black strip: ivory instruction stock (SCRIPT), cool pearl instrument plate (PROGRAM), pale celadon enamel (PROTOCOL). The frames, external BW tabs and rarity details are unchanged.

The selected board palette supersedes the pale label studies: SCRIPT uses A-family tobacco/khaki brown, PROGRAM C-family earthy olive, PROTOCOL D-family muted blue-green. BLOATWARE now uses the Whirlwind reference's handle/paired tubes/cage/plug-in board construction, with a distinct oxide-red phenolic face selected by the designer (“Perfect”). All text prints directly on board material; no card has a white text panel. Bloatware's authored type, unplayability and clear/TRACE rules are unchanged.

## Tier 2 PULP and TRACE playtest

Compare STR PULP before and after lowering STR, follow a charge key through two resolutions, break a DEADLOCK before its linked PULP fires, and try both choices when offered a program uninstall. Test Threshold TRACE landing at 20, above 20 and at the 40 cap. Check that Spoofable TRACE prices the whole reduced amount and cancels the printed rider when paid.
