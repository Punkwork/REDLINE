#!/usr/bin/env python3
"""CSA-04f: generated card views in the owner docs (CSA-02 element 5, Q2).

The canonical card records live in godot/data/cards.json. Card Pools (pool cards) and Rustlers (starter
decks) show them in marked blocks that this tool writes; nobody edits inside a block by hand.

  <!-- GENERATED:cards ids=BATTERING_RAM,JACKHAMMER -->   one row per listed card, in that order
  <!-- GENERATED:starter rustler=GENERALIST -->           the Rustler's starter deck, with quantities
  <!-- GENERATED:ghostware ids=HEARTBEAT,ONE_TRICK -->    one row per listed Ghostware (CSA-07), in that order
  <!-- GENERATED:tracers corp=HALCYON -->                 the corporation's TRACER pool (TRACE-003), in record order
  ... generated table ...
  <!-- /GENERATED -->

The doc keeps its own headings, grouping and prose; the marker names which cards a block shows, and
every value in the block comes from cards.json. A tracers block lists no IDs: its membership is every record
tagged TRACER with that "corp", so a TRACER can't be added, moved or dropped without the view following.

Usage:
  python3 tools/csa/gen_card_docs.py          rewrite every block in the owner docs
  python3 tools/csa/gen_card_docs.py --check  exit 1 if any block differs from what cards.json gives
Options --cards PATH and --docs PATH... (tests run them on copies; the live files are the defaults).
"""
import argparse
import json
import re
import sys
from pathlib import Path
import os as _os, sys as _sys
_sys.path.insert(0, _os.path.dirname(_os.path.abspath(__file__)))
from card_text import rules_text  # noqa: E402  CSA-04j: render the template
from validate_cards import CORPORATIONS, tracer_pool  # noqa: E402  TRACE-003: pools derived from the records

ROOT = Path(__file__).resolve().parents[2]
CARDS = ROOT / "godot" / "data" / "cards.json"
DOCS = [ROOT / "docs" / n for n in ("REDLINE_CARD_POOLS.md", "REDLINE_RUSTLERS.md", "REDLINE_UPGRADES_EVENTS_ESCAPE.md",
                                    "REDLINE_DECK_SYNERGY.md", "REDLINE_ICE_CORP2.md", "REDLINE_ICE_CORP3.md")]

BLOCK = re.compile(r"(<!-- GENERATED:(cards|starter|ghostware|tracers) ([^>]*?) -->\n)(.*?)(<!-- /GENERATED -->)", re.S)
BANNER = "*Generated from `godot/data/cards.json` by `tools/csa/gen_card_docs.py`. Edit the card records, not this table.*\n\n"


class GenError(Exception):
    pass


def cell(text: str) -> str:
    return str(text).replace("|", "\\|").replace("\n", " ")


def type_line(c: dict) -> str:
    tags = list(c.get("tags", []))
    line = c.get("type", "")
    if tags:
        line += " — " + ", ".join(tags)
    pick = c.get("pick", {})
    if pick.get("itype"):
        line += " (%s)" % ("any type" if pick["itype"] == "ANY" else pick["itype"])
    return line


def cost(c: dict) -> str:
    parts = ["%d BW" % int(c.get("bw", 0))]
    if int(c.get("ram", 0)) > 0:
        parts.append("%d RAM" % int(c["ram"]))
    if int(c.get("trace_cost", 0)) > 0:
        parts.append("+%d TRACE" % int(c["trace_cost"]))
    if int(c.get("cred_cost", 0)) > 0:
        parts.append("%d CRED" % int(c["cred_cost"]))
    return ", ".join(parts)


def name(c: dict) -> str:
    n = "**%s**" % c["name"]
    if c.get("status", {}).get("implementation") == "pending":
        n += " *(not built yet)*"
    return n


def args_of(raw: str) -> dict:
    return dict(kv.split("=", 1) for kv in raw.split())


def cards_block(data: dict, raw: str) -> str:
    ids = [i for i in args_of(raw).get("ids", "").split(",") if i]
    if not ids:
        raise GenError("a cards block lists no ids")
    rows = ["| Card | Rarity | Type / tags | Cost | Effect |", "|---|---|---|---|---|"]
    for i in ids:
        c = data["cards"].get(i)
        if c is None:
            raise GenError("unknown card id %r" % i)
        rows.append("| %s | %s | %s | %s | %s |" % (name(c), c.get("rarity", "").title(), cell(type_line(c)), cost(c), cell(rules_text(c))))
    return BANNER + "\n".join(rows) + "\n"


def starter_block(data: dict, raw: str) -> str:
    r = args_of(raw).get("rustler", "")
    deck = data.get("starters", {}).get(r)
    if deck is None:
        raise GenError("unknown rustler %r" % r)
    counts = {}
    for i in deck:
        if i not in data["cards"]:
            raise GenError("unknown card id %r in %s's starter deck" % (i, r))
        counts[i] = counts.get(i, 0) + 1
    rows = ["| Qty | Card | Type / tags | Cost | Effect |", "|---:|---|---|---|---|"]
    for i, n in counts.items():
        c = data["cards"][i]
        rows.append("| %d | %s | %s | %s | %s |" % (n, name(c), cell(type_line(c)), cost(c), cell(rules_text(c))))
    return BANNER + "\n".join(rows) + "\n"


GHOST_BANNER = "*Generated from `godot/data/cards.json` (`ghostware`) by `tools/csa/gen_card_docs.py`. Edit the Ghostware records, not this table.*\n\n"


def ghost_price(g: dict) -> str:
    if "price" in g:
        return "%d CRED" % g["price"]
    return "never sold" if g.get("set") == "ORIGIN" else "payload only"


def ghostware_block(data: dict, raw: str) -> str:
    """CSA-07: Ghostware rows from the canonical records; the drawback after ⚠, provenance in italics."""
    ids = [i for i in args_of(raw).get("ids", "").split(",") if i]
    if not ids:
        raise GenError("a ghostware block lists no ids")
    rows = ["| Ghostware | Effect | Price |", "|---|---|---|"]
    for i in ids:
        g = data.get("ghostware", {}).get(i)
        if g is None:
            raise GenError("unknown Ghostware id %r" % i)
        label = "**%s**" % g["name"] + (" *(drawback)*" if g.get("drawback") else "")
        effect = g.get("text", "")
        if g.get("drawback"):
            effect = "**%s** ⚠ **%s**" % (effect, g["drawback"])
        if g.get("note"):
            effect += " *(%s)*" % g["note"]
        rows.append("| %s | %s | %s |" % (label, cell(effect), ghost_price(g)))
    return GHOST_BANNER + "\n".join(rows) + "\n"


TRACER_BANNER = ("*Generated from `godot/data/cards.json` (records tagged TRACER, by `corp`) by `tools/csa/gen_card_docs.py`. "
                 "Edit the card records, not this table.*\n\n")


def tracers_block(data: dict, raw: str) -> str:
    """TRACE-003: one corporation's TRACER pool; "Open" lists the record's unresolved points."""
    corp = args_of(raw).get("corp", "")
    if corp not in CORPORATIONS:
        raise GenError("unknown corporation %r" % corp)
    ids = tracer_pool(data["cards"], corp)
    if not ids:
        raise GenError("no TRACER records for %s" % corp)
    rows = ["| TRACER | ID | Effect | Open | Status |", "|---|---|---|---|---|"]
    for i in ids:
        c = data["cards"][i]
        st = c.get("status", {})
        rows.append("| %s | `%s` | %s | %s | %s / %s |" % (name(c), i, cell(rules_text(c)), cell(", ".join(c.get("unresolved", [])) or "—"),
                                                          st.get("design", ""), st.get("implementation", "")))
    return TRACER_BANNER + "\n".join(rows) + "\n"


BLOCKS = {"cards": cards_block, "starter": starter_block, "ghostware": ghostware_block, "tracers": tracers_block}


def render(text: str, data: dict) -> str:
    def sub(m):
        return m.group(1) + BLOCKS[m.group(2)](data, m.group(3)) + m.group(5)
    return BLOCK.sub(sub, text)


def main(argv=None) -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--cards", default=str(CARDS))
    ap.add_argument("--docs", nargs="*", default=[str(p) for p in DOCS])
    a = ap.parse_args(argv)
    data = json.loads(Path(a.cards).read_text(encoding="utf-8"))
    stale = []
    for doc in a.docs:
        p = Path(doc)
        text = p.read_text(encoding="utf-8")
        try:
            out = render(text, data)
        except GenError as e:
            print("ERROR: %s: %s" % (p.name, e))
            return 1
        if out != text:
            if a.check:
                stale.append(p.name)
            else:
                p.write_text(out, encoding="utf-8")
                print("updated %s" % p.name)
    if stale:
        print("ERROR: generated card blocks differ from cards.json in: %s (run tools/csa/gen_card_docs.py)" % ", ".join(stale))
        return 1
    if a.check:
        print("generated card blocks: in step with cards.json (%d docs)" % len(a.docs))
    return 0


if __name__ == "__main__":
    sys.exit(main())
