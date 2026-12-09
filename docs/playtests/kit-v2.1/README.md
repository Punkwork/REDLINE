# Kit v2.1 (KIT-V21-001…006, KIT-EXPORT-002)

`kit-v2.1-source.html` is the exact page published to the designer's kit artifact on 2026-12-09 (artifact version `1796782980-088d`, sha256 `aca4672c5b8e9370392c69651ec15374ecf7b41467c64f1c6fc1191e6dad9de3`). It is kit v2 (`../kit-v2/kit-v2-source.html`) with the changes the designer approved from KIT-V2-REVIEW-001 §3.7 ("all of your proposed changes are approved for kit v2.1"):

| ID | Change in v2.1 |
|---|---|
| KIT-V21-001 | HEAT (+1 TRACE per response) starts at a fight's 4th response (`rules.heatFrom: 4`). **The rule change:** the freeze count starts again at v2.1 |
| KIT-V21-002 | THE AUDITOR: FOOTNOTE +2 → +1 TRACE, TRACE intent 6 → 4, PAPER TRAIL +3 → +2 TRACE per CUT |
| KIT-V21-003 | PAYWALL's PULP intents 6 / 6 → 5 / 5 (the first of the two options; POP-UP's cap stays 3, "one, not both") |
| KIT-V21-004 | Boss held, as proposed, until v2.1 is measured |
| KIT-V21-005 | SNIP: "CUT 2. If there is nothing it can CUT, CRACK 2 instead." SNIP now counts as a CRACK card for PUZZLE, like SURGICAL STRIKE already did |
| KIT-V21-006 | Uplink: scrub 5 TRACE for 6 CRED, once (the Uplink option of the two) |
| KIT-EXPORT-002 | One seeded generator (mulberry32) for every random draw; each run exports its seed, every action (`actions`), every offer (`offers`) and VITAE / TRACE / CRED on arrival at each stop (`path`). A seed plus the actions replays the run exactly |

Also: runs and edited numbers are saved under new browser keys (`pano-kit-runs-v21`, `pano-kit-cfg-v21`), so v2 and v2.1 runs never mix and a v2 numbers edit can't override v2.1. Kit v2 runs still saved in the browser stay downloadable from the run-over screen.

**Checked before publishing** (headless Chromium, a simple bot, not BOT-001): 300 runs with no page errors; HEAT never before a fight's 4th response; the SNIP fallback and the scrub both fire; 40 of 40 runs replayed from seed and actions match their original export exactly. `tools/v2/kit_runs_report.py` reads v2.1 exports.
