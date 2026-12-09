---
name: p-o-image
description: The PANOPTICON encounter-screen image prompt (Mockup A — Row 4, PAYWALL FORTRESS + POP-UP TUMBLER, turn 4, kit v2.1 wording) for ChatGPT, ludo.ai or another image generator. Use when the designer asks for the mockup prompt, an image-generation prompt for the encounter screen or gameplay mockup, or types /p-o-image.
---

# p-o-image — PANOPTICON Mockup A prompt

Saved at the designer's request, 2026-12-09 (MOCKUP-002a). It serves HANDOFF item MOCKUP-002: a corrected gameplay mockup to the brief in `docs/art-production/MOCKUP-ASSETS-001_IMAGE_ASSET_LIST.md` §2a.

Mockup B (a VOID-class ICE, a CONCEALED chip and a CUT choice) is the skill `p-o-image-b`; it follows this one in the same image-generator conversation.

**Revised 2026-12-09 (MOCKUP-002c)** after the first ChatGPT result: the hood is up in both views, card frames are tinted by kit family and never in a number colour, the discard pile is not a trash can, POP-UP's first intent pip is lit, and the LOCK and TRACE tracks are drawn to scale.

## What to do

1. Give the prompt below **verbatim**, in one ```text code block, so it can be copied whole. Do not reword it, shorten it or add terms.
2. Then give the tips at the end, briefly.
3. If the designer asks for a variation (another ICE, another turn, other numbers), keep every word to kit v2.1 (`docs/playtests/kit-v2.1/kit-v2.1-source.html`) and keep the numbers consistent: card costs include PAYWALL's SUBSCRIPTION tax (+1 BW); card frames are tinted by the card's kit family (`fam` in the kit: PROBE and GHOST are CORE; SNIP, DEEP PROBE and QUICK FINGERS are GEN), never red, magenta, cyan or gold; HEAT is +1 per response only from a fight's 4th response; the forecast is the sum of the intents minus COVER; the TRACE meter caps at 30 with marks at 10 and 20; VITAE is out of 40; a run is 8 stops. ICE classes and the ICE-to-class mapping are in `docs/art-production/PANOPTICON_IMAGE_ASSET_BIBLE.md` §3. Never use a word from the EXCLUDE list.
4. If the kit's rules or numbers have changed since kit v2.1, say so and offer to update this skill before handing the prompt out.

## The prompt

```text
Create one in-game screenshot mockup, 16:9, 1920×1080, of the encounter screen of PANOPTICON, a deck-building card game that plays like an animated cyberpunk thriller. Dystopian, futuristic and gothic. Cinematic, painterly-realistic game art, moody light, rain.

SETTING
A gothic megacity plaza at night. Black cathedral spires lit from inside in deep red, stone bridges and high walkways, distant flying craft, heavy rain, wet reflective ground with puddles, low fog. Hologram signs are abstract and unbranded: no logos, no corporate sigil, no readable words anywhere in the background.

CHARACTERS (standing in the scene at full height, never inside boxes or cards)
1. The Rustler (the player): a hooded woman in a long black technical coat with red lining, belts and straps, a red-lit cybernetic forearm, a thin silver circuit trace on her cheek. Grounded, human, determined. Her hood is up in both views. She appears twice and must clearly be the same woman: (a) a portrait in a tall framed panel on the left; (b) in the bottom-left foreground, seen from behind over her shoulder, wearing the same black hood up, coat and red lining as the portrait, no loose hair showing, cut off by the screen edge, her red-lit arm raised toward the machines.
2. PAYWALL, a FORTRESS-class machine: a massive, blocky armoured walker with slab plating, a narrow red visor slit, heavy fists and a lock-plate shield on one arm. Restrained red light. Left of centre, the larger of the two.
3. POP-UP, a TUMBLER-class machine: many legs around a central sphere with one cyan optic, wrapped in two or three gyroscope rings. Cyan light. Right of centre.
The machines' lighting stays on the machines and never colours UI numbers.

UI STYLE
Thin dark-glass panels, near-black, each with one chamfered corner and a thin coloured edge glow. Light grey text with high contrast. Typeface: a squared technical sans-serif like Saira, with semi-condensed bold capitals for labels and names and regular mixed case for rules text. Each number has a fixed colour and an icon: PULP red, TRACE magenta, VITAE pale red/white with a heartbeat icon, COVER cyan, CRED gold, BW as white pips. Card frames are tinted by card family and are never red, magenta, cyan or gold, because those colours belong to the numbers. The discard pile icon is a fanned stack of face-down cards with a curved arrow, never a trash can. Every track and meter is drawn to scale. No rain, glow or effect crosses any text, number or button.

SCREEN CONTENT (all text exactly as written, crisp and correctly spelled)
Top bar: a red-bars mark and the word PANOPTICON; a slim run track of 8 small markers with the 6th lit; "VITAE 27 / 40" with a heartbeat icon; "TRACE 14 / 30" as a magenta meter filled 14/30 of the way, with tick marks labelled 10 and 20 at one third and two thirds of its length; "CRED 9"; "BW" with 3 white pips; a settings gear.
PAYWALL's info panel, beside it with a pointer: name plate "PAYWALL"; "LOCK 14 / 20" as a horizontal track filled 14/20 of the way, with a red notch at its halfway point (10) labelled "MEANER AT 10"; intent badge "5 PULP" with three small step pips, the first lit; one subroutine chip "SUBSCRIPTION · HARD 2 — Every card you play costs 1 more BW."; a "TARGET" reticle on PAYWALL.
POP-UP's info panel: name plate "POP-UP"; "LOCK 9 / 13" track filled 9/13 of the way, with a notch at 6/13 of its length labelled "MEANER AT 6"; intent badge "2 PULP" with three small step pips, the first lit; one subroutine chip shown severed, dimmed and slashed: "CLOSE BUTTON · HARD 1 — CUT".
Left: the Rustler's portrait panel with her name on its own plate below the art, reading "RUSTLER"; under it three small Ghostware slots, one filled with a glowing glyph and two empty.
Above the hand: a cyan "COVER 0" readout; a forecast panel reading "If you end your turn now: 7 PULP and 0 TRACE get through, +1 HEAT · DRIP +3 CRED" with a two-state toggle "PULP | TRACE"; a small Protocol chip "PATIENCE"; draw and discard piles with icons (draw: a stack of face-down cards; discard: a fanned stack of face-down cards with a curved arrow, not a trash can), showing "7" and "3"; an "End turn" button.
Hand, along the bottom: five cards in one shared frame design, tinted by family: PROBE and GHOST share one frame colour; SNIP, DEEP PROBE and QUICK FINGERS share a second, different one; neither frame colour is red, magenta, cyan or gold. Each card has a landscape art window, a small type icon top left, a cost badge top right and a family glyph bottom left:
- PROBE · SCRIPT · cost 2 · "CRACK 3."
- GHOST · SCRIPT · cost 2 · "COVER 4."
- SNIP · SCRIPT · cost 2 · "CUT 2. If there is nothing it can CUT, CRACK 2 instead."
- DEEP PROBE · SCRIPT · cost 3 · "CRACK 7."
- QUICK FINGERS · SCRIPT · cost 1 · "Draw 2 cards."
Each cost badge has a small red up-tick, because SUBSCRIPTION raises every cost by 1.
A small log panel on the right with two lines: "Turn 4: 3 BW, 5 cards in hand" and "PATIENCE: CRACK 1 on PAYWALL, LOCK 14".

EXCLUDE
- These words, anywhere: STR, STRENGTH, ACTIONS, RAM, CORPORATION RESPONSE, DEADLOCK, ICEPICK, BOOST, PARTING SHOT, SUSPEND, NEGATE, AMPLIFY, CORTEX, BREAKER, PROGRAM, CAPS, BYPASS, GUARD, FORTIFY, BACKCHANNEL, GHOST NEEDLE, PULP SHIELD, TRACE SPOOF. No diamond pips under machine names.
- Corporate logos, red corporate sigils on banners or towers, brand names, real products.
- QR codes, watermarks, signatures, any extra words in the scene.
- A second, different Rustler (no short-haired man): both views are the same hooded woman.
- Machines drawn inside boxes, frames or cards.
- 1950s atomic or atompunk styling, retro consoles, CRT bezels, chrome deco, synthwave gradients, anime or cartoon style.
- Effects, graffiti or glow over any text, number, card name, cost or button.
- A trash-can icon anywhere; a Rustler with her hood down or loose hair showing.
```

## Tips to give with it

- **Text:** image models often misspell small text. If the labels come out wrong, ask for the same image "with every UI panel left empty" and lay the text over it, or fix one panel at a time.
- **References:** attach the character sheet (`docs/art-production/reference/`) so the look carries over. If the old gameplay mockup is attached too, add "use only its look; ignore all of its text", or the old terms creep back in.
- **Checking the result:** compare it against the EXCLUDE list and the corrected-mockup brief in `docs/art-production/MOCKUP-ASSETS-001_IMAGE_ASSET_LIST.md` §2a. The first ChatGPT result went wrong in five places; look at these first: the foreground figure's hood, the card frame colours, the discard icon, POP-UP's pips, the tracks' scale. On the first redo (MOCKUP-002d), ChatGPT put the new discard icon over the PATIENCE chip and kept the trash can, so check that the PATIENCE chip is still there.
- **Fix-up prompt:** if a result is right except for those five, send this in the same conversation rather than starting again:

```text
Keep the image exactly as it is, including every word and number. Change only these:
1. The woman in the bottom-left foreground wears her hood UP, the same black hood, coat and red lining as the portrait, so she is clearly the same person seen from behind. No loose hair showing.
2. Card frames: PROBE and GHOST share one frame colour; SNIP, DEEP PROBE and QUICK FINGERS share a second, different one. Neither frame colour is red, magenta, cyan or gold, because those colours belong to the numbers.
3. In the piles panel, the discard pile icon above the "3" is a small fanned stack of face-down cards with a curved arrow, not a trash can. Keep the draw pile icon above the "7" and the "PATIENCE" Protocol chip exactly as they are.
4. On POP-UP's panel, the first of the three small pips next to "2 PULP" is lit.
5. Draw every track to scale: PAYWALL's LOCK bar filled 14/20 of the way with the MEANER notch at its halfway point; POP-UP's LOCK bar filled 9/13 of the way with the MEANER notch at 6/13 of its length; the TRACE meter filled 14/30 of the way, with the 10 and 20 ticks at one third and two thirds of its length.
```
- **Names:** the kit gives the Rustler no name, so the plate reads "RUSTLER". Swap in a name if the designer has one.
