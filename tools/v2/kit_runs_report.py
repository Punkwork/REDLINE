#!/usr/bin/env python3
"""Summarise browser-kit run exports (KIT-V2-REVIEW-001).

Reads the JSON the kit's "Download all saved runs" button writes (a list of
run records with a text log) and prints Markdown tables: outcomes, where runs
die, each stage and ICE, the fork, TRACE sources, cards and the in-fight
damage curve. Standard library only; it never changes the input.

    python3 tools/v2/kit_runs_report.py docs/playtests/kit-v2/runs-33.json

The kit logs plain sentences, so this parser follows the kit v2 wording
(docs/playtests/kit-v2/kit-v2-source.html); kit v2.1 keeps it
(docs/playtests/kit-v2.1/). A later kit that changes those sentences needs
this parser updated in the same commit.
"""
import collections
import json
import re
import statistics
import sys

STAGES = ["Row 1", "Row 2", "Fork", "Row 3", "Row 4", "Boss"]
THROUGH = re.compile(r"^(.+?): (?:PULP (\d+))?(?: \+ )?(?:TRACE (\d+))?(?:nothing)?; through: PULP (\d+), TRACE (\d+)$")
TRACE_DELTA = re.compile(r"^(.+?): ([+-]?\d+) TRACE \((\d+)\)")


def mean(xs):
    xs = list(xs)
    return f"{statistics.mean(xs):.1f}" if xs else "–"


def parse(run):
    """Return per-run counters and one record per encounter, from the log."""
    c = collections.Counter()
    encs, enc = [], None
    for line in run["log"]:
        if line.startswith("— "):
            label = line[2:].split(" ·")[0]
            enc = {"label": label, "ice": line.split(": ", 1)[1], "turns": 0,
                   "pulp_in": 0, "trace_in": 0, "pulp_thru": 0, "trace_thru": 0,
                   "heat": 0, "dead_cut": 0, "raw": []}
            encs.append(enc)
            continue
        m = re.match(r"^Turn (\d+): (\d+) BW, (\d+) cards in hand", line)
        if m:
            enc["turns"] = int(m.group(1))
            c["turns"] += 1
            continue
        m = THROUGH.match(line)
        if m and enc:
            p, t = int(m.group(2) or 0), int(m.group(3) or 0)
            pt, tt = int(m.group(4)), int(m.group(5))
            enc["pulp_in"] += p; enc["trace_in"] += t
            enc["pulp_thru"] += pt; enc["trace_thru"] += tt
            enc["raw"].append(p + t)
            c["pulp_in"] += p; c["trace_in"] += t; c["pulp_thru"] += pt; c["trace_thru"] += tt
            continue
        if line.startswith("HEAT: +"):
            n = int(re.match(r"HEAT: \+(\d+)", line).group(1))
            c["heat"] += n
            if enc:
                enc["heat"] += n
            continue
        m = TRACE_DELTA.match(line)
        if m:
            src, n = re.sub(r"^.* PAPER TRAIL$", "PAPER TRAIL", m.group(1)), int(m.group(2))
            c[("trace_plus " if n > 0 else "trace_minus ") + src] += abs(n)
            continue
        if line.startswith("SAFEHOUSE: TRACE"):
            c["safehouse_trace"] += 1
        if line.startswith("SAFEHOUSE: VITAE"):
            c["safehouse_vitae"] += 1
        m = re.match(r"^(.+?): COVER (\d+)", line)
        if m:
            c["cover"] += int(m.group(2))
        if "nothing visible with HARD" in line:
            c["dead_cut " + line.split(":")[0]] += 1
            if enc:
                enc["dead_cut"] += 1
        m = re.match(r"^Removed (.+)$", line)
        if m:
            c["removed " + m.group(1)] += 1
        if line.startswith("Skipped the card reward"):
            c["skipped"] += 1
    return c, encs


def table(head, rows):
    out = ["| " + " | ".join(head) + " |", "|" + "---|" * len(head)]
    out += ["| " + " | ".join(str(x) for x in r) + " |" for r in rows]
    return "\n".join(out)


def main(path):
    runs = json.load(open(path, encoding="utf-8"))
    parsed = [parse(r) for r in runs]
    n = len(runs)
    wins = sum(r["won"] for r in runs)
    edited = sum(r["numbers"] == "edited" for r in runs)
    print(f"# Kit run report — {n} runs, {wins} won ({100 * wins / n:.0f}%); runs on edited numbers: {edited}\n")

    # Where runs end
    ends = collections.Counter()
    for r, (c, encs) in zip(runs, parsed):
        cause = "won" if r["won"] else ("VITAE" if "VITAE" in r["result"] else "TRACE")
        ends[(encs[-1]["label"], cause)] += 1
    print("## Where runs end\n")
    print(table(["Stage", "Won", "Out of VITAE", "Caught at TRACE"],
                [[s, ends[(s, "won")], ends[(s, "VITAE")], ends[(s, "TRACE")]] for s in STAGES]))

    # Stages and ICE
    by = collections.defaultdict(list)
    for r, (c, encs) in zip(runs, parsed):
        for k, e in enumerate(encs):
            e["died"] = k == len(encs) - 1 and not r["won"]
            by[(e["label"], e["ice"])].append(e)
    rows = []
    for key in sorted(by, key=lambda k: (STAGES.index(k[0]), k[1])):
        L = by[key]
        rows.append([key[0], key[1], len(L), sum(e["died"] for e in L), mean(e["turns"] for e in L),
                     mean(e["pulp_thru"] for e in L), mean(e["trace_thru"] for e in L), mean(e["heat"] for e in L),
                     mean(e["dead_cut"] for e in L)])
    print("\n## Encounters (means per fight)\n")
    print(table(["Stage", "ICE", "Fights", "Deaths", "Turns", "PULP through", "TRACE through", "HEAT", "Dead CUTs"], rows))

    # Fork
    print("\n## Fork\n")
    fork = collections.Counter()
    for r, (c, encs) in zip(runs, parsed):
        el = [e["ice"] for e in encs if e["label"] == "Fork"]
        choice = el[0] if el else "Rested (SAFEHOUSE)"
        stages = [e["label"] for e in encs]
        fork[(choice, "runs")] += 1
        fork[(choice, "won")] += r["won"]
        fork[(choice, "boss")] += "Boss" in stages
        fork[(choice, "died_here")] += (not r["won"]) and stages[-1] == "Fork"
    print(table(["Choice", "Runs", "Died in the fight", "Reached the boss", "Won"],
                [[ch, fork[(ch, "runs")], fork[(ch, "died_here")], fork[(ch, "boss")], fork[(ch, "won")]]
                 for ch in sorted({k[0] for k in fork})]))

    # TRACE
    tot = collections.Counter()
    for c, _ in parsed:
        tot.update(c)
    self_trace = sum(v for k, v in tot.items() if k.startswith("trace_plus "))
    gained = tot["heat"] + tot["trace_thru"] + self_trace
    print("\n## TRACE\n")
    print(f"- Gained: HEAT {tot['heat']} ({100 * tot['heat'] / gained:.0f}%), ICE TRACE through COVER {tot['trace_thru']} "
          f"({100 * tot['trace_thru'] / gained:.0f}%), from cards and subroutines {self_trace}.")
    print("- Removed: " + ", ".join(f"{k[12:]} {v}" for k, v in tot.items() if k.startswith("trace_minus ")) +
          f"; SAFEHOUSE TRACE chosen {tot['safehouse_trace']} times (VITAE {tot['safehouse_vitae']}).")
    turns_won = [sum(s["turns"] for s in r["stops"]) for r in runs if r["won"]]
    if turns_won:
        print(f"- Turns in a winning run: {', '.join(map(str, turns_won))} (HEAT is +1 TRACE per response).")
    have = [r for r in runs if "LAUNDER" in r["deck"]]
    print(f"- Runs holding LAUNDER: {len(have)}, won {sum(r['won'] for r in have)}; without: {n - len(have)}, "
          f"won {sum(r['won'] for r in runs if 'LAUNDER' not in r['deck'])}.")

    # Cards
    taken = collections.Counter()
    for r in runs:
        for a in r["acquired"]:
            if a["how"] != "elite ghostware":
                taken[a["what"]] += 1
    plays = collections.Counter()
    for r in runs:
        plays.update(r["plays"])
    print("\n## Cards\n")
    print("- Taken (reward or Uplink): " + ", ".join(f"{k} {v}" for k, v in taken.most_common()))
    print(f"- Card rewards skipped: {tot['skipped']}")
    print("- Most played: " + ", ".join(f"{k} {v}" for k, v in plays.most_common(10)))
    print("- CUTs that found nothing to cut: " + ", ".join(f"{k[9:]} {v}" for k, v in tot.most_common() if k.startswith("dead_cut ")))
    print("- Uplink removals: " + ", ".join(f"{k[8:]} {v}" for k, v in tot.most_common() if k.startswith("removed ")))
    gw = collections.Counter(g for r in runs for g in r["ghostware"])
    print("- Ghostware installed: " + ", ".join(f"{k} {v}" for k, v in gw.most_common()))

    # Curve
    raw = [e["raw"] for _, encs in parsed for e in encs if " + " not in e["ice"] and len(e["raw"]) >= 2]
    thirds = collections.defaultdict(list)
    for R in raw:
        for i, x in enumerate(R):
            thirds[min(2, 3 * i // len(R))].append(x)
    peak = sum(R[-1] >= max(R) for R in raw)
    print("\n## In-fight damage curve (single-ICE fights, PULP + TRACE before COVER)\n")
    print(f"- {len(raw)} fights; first third {mean(thirds[0])}, middle {mean(thirds[1])}, last {mean(thirds[2])}; "
          f"the last response is the biggest in {peak} ({100 * peak / len(raw):.0f}%).")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("usage: kit_runs_report.py RUNS.json")
    main(sys.argv[1])
