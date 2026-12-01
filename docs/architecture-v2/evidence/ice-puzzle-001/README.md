# ICE-PUZZLE-001 — automated playtest evidence (Claude Code, 2026-12-01)

**What this is:** scripted bot runs of every Rustler's unmodified canonical starter deck (`godot/data/cards.json`) against Puzzle 01A/01B/01C (Experimentation Bible EXP-S058–060), through `godot/tests/playtest_puzzle_01.gd`. It shows mechanical correctness and that a route exists. **It is not a human playtest**, and it says nothing about whether the lesson is recognisable or fun. Human playtesting and designer acceptance are still **pending**.

**Build:** `architecture-v2` at `161d40a` plus the ICE-PUZZLE-001a working tree (the commit that adds this file). Seeds 7100–7109. Each seed runs twice: a normal opening, and an unfavourable one with no PROGRAM in the first hand (Icepicks and extractors moved to the bottom of the draw pile, READY RIG skipped). Each single run starts fresh: 30 VITAE, 0 SHIELD, 0 TRACE, 0 CRED. The sequential run carries state from 01A to 01C with no rewards.

**Command:** `PUZZLE_SEEDS=10 PUZZLE_CSV=<path> Godot --headless --path godot --script res://tests/playtest_puzzle_01.gd`

**Files:**
- `automated_playtest.txt` has a summary per stage × Rustler × strategy.
- `automated_playtest.csv` has one row per run (1,000 rows). Columns: mode, stage, Rustler, strategy, draw, seed, starting state, result, BREACH turn, turns, VITAE lost, SHIELD consumed, incoming PULP, GUARD hits, CORTEX, TRACE gained, CRED extracted, BW spent, first ICE broken, break order and wall time.

**Strategies:** key priorities, defined in the script header. DIRECT attacks the main FORTRESS's PULP key first. SUPPORT and GUARD_FIRST take the formation apart in its intended order. RISK breaks AMPLIFY through a live GUARD. WEAKEN lowers STR before breaking. BREACH breaks only DEADLOCKs and takes the PARTING SHOT.

## Findings (bot, 20 runs per cell)

| Stage | Clear rate | Lowest VITAE loss | Intended route | Notes |
|---|---|---|---|---|
| 01A | 240/240 | DIRECT (0–0.2) | weaken or break PULP | Trivial for every Rustler: BREACH in 1.3–3.8 turns, under 1 VITAE lost on average. |
| 01B | 314/320 | DIRECT (0.1–1.1; VECTOR 4.8) | SUPPORT (AMPLIFY first): 4.9–7.2 | Breaking the main FORTRESS's PULP key beats breaking AMPLIFY first for every Rustler. VECTOR DIRECT and WEAKEN: 17/20. |
| 01C | 304/320 | DIRECT (2.0–4.0; VECTOR 8.4) | GUARD_FIRST: 14.5–24.8 · RISK: 13.6–19.6 | Same pattern, stronger. VECTOR: GUARD_FIRST 12/20, RISK 17/20, DIRECT 15/20, BREACH 20/20. RIOT gains 10–20 TRACE (SLEDGE). |
| Sequence | GENERALIST 10/10 · ECHO 10/10 · RIOT 7/10 · VECTOR 3/10 | | 01A DIRECT → 01B SUPPORT → 01C GUARD_FIRST | VITAE loss across the three stages adds up; VECTOR usually falls in 01C. |

**For designer review (no values changed):**
1. In 01B and 01C the bots' cheapest plan is to break the main FORTRESS's strength-dependent PULP key directly. The intended lesson is that the most dangerous ICE isn't always the best first target, and these runs don't support it yet. Removing AMPLIFY's +2 is worth less than removing the whole hit. The Bible asks for designer review if a single path dominates.
2. 01A carries almost no pressure: one PULP key at STR 4 against starter decks.
3. VECTOR is the weakest against these all-FORTRESS/TUMBLER formations: its starter Icepick (STINGER) breaks VOID only.
4. GUARD_FIRST and RISK cost about the same. The GUARD hit (3) roughly equals the extra damage of the turn GUARD_FIRST spends, so the "calculated risk" decision is close, which looks healthy.
5. VECTOR is engine-supported but not selectable in the app's core-loop build (roster: Generalist, ECHO, RIOT).

**Limits:** the bots follow fixed priorities, install only the Icepicks the formation needs, and play shields with leftover BW. A human will find other lines, including mixed ones. CORTEX stayed 0 because these formations have no CORTEX sources.
