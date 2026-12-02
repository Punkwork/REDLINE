# PANOPTICON — Triggered Abilities Master Specification

**Authority:** TRIGGER-AUTHORITY-001, designer 2026-12-02. Sole working design specification for general triggered-ability semantics and future trigger design. Core Rules owns turn phases, resources and domain events; individual card definitions remain in `godot/data/cards.json`. Master Design retains approval history. No new runtime behaviour is authorized merely by this consolidation.

## 1. Design intent and vocabulary

Follow DESIGN-PHILOSOPHY-001: a deep game with simple foundations. Reward meaningful gameplay events, enabling deck engines and combinations rather than introducing additional global exceptions.

A triggered ability automatically responds to a qualifying gameplay event when its source is eligible. Distinguish it from a continuous modifier, an activated action, a conditional instruction in the resolving effect, and an automatic game-rule consequence. Internal design template: **event → eligibility/condition → frequency → effect**. This template is a design aid, not new player-facing keywords.

## 2. Existing approved foundations

The following is the working synthesis of RULE-010–033 and subsequent trigger decisions in Master Design (2026-11-10), subject to later Core Rules amendments. Historical examples and baseline values are not current balance.

- Resolve instructions in printed order; pay required costs first (RULE-010).
- Simultaneous triggers controlled by one side are ordered by that side; when both sides trigger simultaneously, the active side's group comes first (RULE-011–013).
- Finish the current effect before resolving newly generated triggers. Establish simultaneous enqueue order using the preceding rules; then resolve pending effects FIFO. New triggers go to the back, not ahead of waiting effects (RULE-014/015).
- Detect and terminate nonterminating cycles deterministically; preserve resolved effects, continue unrelated queued effects and notify the player. Do not arbitrarily cap legitimate finite synergies. Exact cycle detection algorithm remains open (RULE-016–019).
- Explicit frequency limits apply to the stated ability, normally per card instance. Explicit shared outcome limits override independent stacking (RULE-020/021). Distinct abilities and explicitly shared/global limits, installation and temporary return/copy interactions: historical RULE-055–069 require reconciliation with current card types before implementation.
- Replay is not ECHO: historical RULE-022–026 describes actual replay, BW paid once, non-BW costs paid per resolution, uninterrupted replay sequence and no reset of frequency allowances. Current ECHO effect repetition is defined in Core Rules EFFECT-REPEAT-001 and does not emit a card-play event; legitimate downstream events still occur.
- Per-turn limits historically refresh at the start of each side's turn; narrower wording follows its specified window (RULE-027/028). Expire applicable temporary effects and refresh BW before Rustler start-turn triggers (RULE-029/030), subject to current Core Rules §4. The older normal-start-turn draw sequence (RULE-031) is superseded by TURN-001 except where current rules explicitly provide a first-turn draw. Multi-card draw batching and queued draw triggers were approved in RULE-032/033; audit against current draw/reboot rules before runtime claims.
- Core Rules owns ZEROED (once per ICE per encounter), BREACH, SUSPEND, TRACE penetration and consequence-before-passive-game-effect timing. Do not reinterpret their event definitions here. Protocol lifetime and end-turn ordering follow Core Rules; no PARTING SHOT or LETHAL rules-state effects.

## 3. Candidate trigger design library (experimental, not card data)

| Event | Illustrative reward |
|---|---|
| First ZEROED each turn | Gain 1 BW |
| DEADLOCK fully broken | Extract 3 CRED |
| Positive incoming TRACE fully prevented | Draw 1 |
| PULP fully absorbed by SHIELD | Reduce TRACE by 2 |
| SUSPEND | Gain 3 SHIELD |
| Install a Program | Reduce target ICE STR by 1 |
| Unload a Program | Gain 1 BW |
| REBOOT | Draw 2 |
| Discard Bloatware | Gain 3 CRED |
| INFECT | Gain 1 SHIELD |
| BYPASS | Reduce TRACE by 3 |
| BREACH | Restore 2 VITAE |

Examples are design seeds, not revisions to existing cards or approvals of event timing. A ZEROED payoff must not redefine the once-per-ICE encounter event. Specify whether a trigger means each event or first event, and whether the limit is per Rustler turn, any turn, encounter, Node or run.

## 4. Design and validation checklist

For each candidate specify source lifetime, controller, exact event, target, frequency scope and reset, eligibility, costs, effect, simultaneous ordering, and behaviour when source leaves play or encounter ends. Test independent copies, shared limits, queued nesting, finite chains, infinite loops, ECHO vs card play, zero/partial outcomes, BREACH timing and deterministic reproducibility. Card upgrades refer to the Card Upgrades specification rather than redefining trigger semantics.

## 5. Reconciliation gate

Authority designation is approved; repository-wide migration is not yet verified. Claude Code must inventory historical RULE-010–069 and later trigger-related approvals, current Core Rules and specialist specifications, card data, engine/UI and tests. Resolve genuine conflicts with the designer; preserve unique decisions and historical evidence. In particular audit frequency bookkeeping, source removal/copy, draw/REBOOT, replay, simultaneous choices, and trigger ordering relative to automatic game consequences. No full engine refactor or card changes authorized. Do not claim the trigger engine is implemented or all historical rules reconciled until evidence exists.
