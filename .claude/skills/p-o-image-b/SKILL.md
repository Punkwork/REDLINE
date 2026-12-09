---
name: p-o-image-b
description: The PANOPTICON second mockup prompt (Mockup B — Row 3, PRIVACY POLICY VOID, turn 1, a CONCEALED subroutine and a PRY BAR CUT choice, kit v2.1 wording) for ChatGPT, ludo.ai or another image generator. Use when the designer asks for Mockup B, the VOID-class mockup, a mockup showing CONCEALED or a CUT choice, or types /p-o-image-b.
---

# p-o-image-b — PANOPTICON Mockup B prompt

Saved at the designer's request, 2026-12-09 (MOCKUP-002b). It shows what Mockup A (the skill `p-o-image`) can't: a VOID-class ICE, a CONCEALED subroutine chip, and a choosable chip during a CUT choice. Brief: `docs/art-production/MOCKUP-ASSETS-001_IMAGE_ASSET_LIST.md` §2a.

## What to do

1. Mockup B builds on Mockup A: it says "same … as before". Ask whether Mockup A was already given in the same image-generator conversation.
   - **If it was:** give the prompt below **verbatim**, in one ```text code block.
   - **If not, or if the designer wants it to stand alone:** give one ```text block made of Mockup A's opening paragraph, its SETTING section, the Rustler (character 1) and its UI STYLE section, all from `.claude/skills/p-o-image/SKILL.md`, then the prompt below from "PRIVACY POLICY, a VOID-class machine" onward, then Mockup A's EXCLUDE section. Copy each part word for word.
2. Do not reword, shorten or add terms. Then give the tips at the end, briefly.
3. If the designer asks for a variation, keep every word to kit v2.1 (`docs/playtests/kit-v2.1/kit-v2.1-source.html`) and keep the numbers consistent. Here PRY BAR (cost 2) was just played from 3 BW, leaving 1. That is why DEEP PROBE (cost 2) is dimmed. There's no HEAT on turn 1, because HEAT starts at a fight's 4th response. PRIVACY POLICY's DRIP is 2. ICE classes are in `docs/art-production/PANOPTICON_IMAGE_ASSET_BIBLE.md` §3. Never use a word from Mockup A's EXCLUDE list.
4. If the kit's rules or numbers have changed since kit v2.1, say so and offer to update this skill before handing the prompt out.

## The prompt

```text
Same game, same setting, same Rustler (portrait on the left and from behind in the foreground), same UI style, colour key and exclusions as before. One machine this time:

PRIVACY POLICY, a VOID-class machine: a slender, pale synthetic human coming apart into pixel fragments, purple energy veins, a broken halo of circuitry behind its head. Purple light on the machine only. Centre-right, full height, standing in the plaza.

SCREEN CONTENT (text exactly as written)
Top bar: "VITAE 25 / 40", "TRACE 8 / 30" (meter with marks at 10 and 20), "CRED 11", "BW" with 1 of 3 pips lit; run track with the 4th of 8 markers lit.
Machine panel: name plate "PRIVACY POLICY"; "LOCK 24 / 24" track with a notch labelled "MEANER AT 12"; intent badge "3 PULP" with three step pips, the first lit.
Two subroutine chips:
- A CONCEALED chip: scrambled glyphs in violet, reading "CONCEALED · HARD ? — You find out what this does when it answers you."
- "OPT-OUT · HARD 3 — At the start of each of your turns, discard 1 card at random.", lit and highlighted as the one you can choose.
A choice bar across the middle of the screen: "PRY BAR: choose a subroutine with HARD 3 or less to CUT (highlighted on the ICE)" with a button "Don't cut".
Above the hand: "COVER 0"; forecast "If you end your turn now: 3 PULP and 0 TRACE get through, no HEAT yet (it starts at response 4) · DRIP +2 CRED"; draw and discard piles; an "End turn" button, dimmed while the choice is open.
Hand of three cards:
- PROBE · SCRIPT · cost 1 · "CRACK 3."
- DEEP PROBE · SCRIPT · cost 2 · "CRACK 7.", dimmed because it's unaffordable.
- SCALPEL · SCRIPT · cost 0 · "CUT 1. Draw 1 card."
Log lines: "Turn 1: 3 BW, 4 cards in hand", "OPT-OUT: discarded GHOST at random", "Play PRY BAR".
```

## Tips to give with it

- **Order:** run Mockup A first in the same conversation, so the look, the Rustler and the UI style carry over. Then send this one.
- **Text:** image models often misspell small text. If the labels come out wrong, ask for the same image "with every UI panel left empty" and lay the text over it, or fix one panel at a time.
- **References:** attach the character sheet (`docs/art-production/reference/`). If the old gameplay mockup is attached too, add "use only its look; ignore all of its text".
- **Checking the result:** the CONCEALED chip must show no subroutine name, and only OPT-OUT may be lit as choosable. As with Mockup A (MOCKUP-002c), check that the Rustler's hood is up in both views, that no card frame is red, magenta, cyan or gold (PROBE, DEEP PROBE and SCALPEL are three different kit families, so three frame colours), and that the discard pile is not a trash can. Compare the rest against Mockup A's EXCLUDE list and MOCKUP-ASSETS-001 §2a.
