#!/usr/bin/env python3
"""CSA-07 ICE (read-only, not a CI gate): find ICE table rows in active docs whose STR differs from godot/data/ice.json.

    python3 tools/csa/scan_ice_drift.py                 # summary
    python3 tools/csa/scan_ice_drift.py --json out.json

A row counts when its first cell is an ICE's display name (bold, italics and parentheses ignored). The STR is the
first whole-number cell among the next three. Subroutines are not compared (their wording varies too much to parse);
the generated views planned for CSA-07 remove that gap. History docs are skipped as validate_cards.NOT_CURRENT skips
them, plus Master Design and docs/history/. A row reported here may be deliberate history inside an active doc
(e.g. "original roster"); the designer decides which rows become generated views and which are labelled historical.
"""
import argparse, glob, json, os, re, sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from validate_cards import NOT_CURRENT   # noqa: E402

SKIP = re.compile(NOT_CURRENT.pattern + r"|REDLINE_MASTER_DESIGN\.md$|/history/|/evidence/")


def scan():
    ice = json.load(open(os.path.join(ROOT, "godot", "data", "ice.json"), encoding="utf-8"))["ice"]
    by_name = {r["name"]: (k, r) for k, r in ice.items()}
    rows = []
    for path in sorted(glob.glob(os.path.join(ROOT, "docs", "**", "*.md"), recursive=True)):
        rel = os.path.relpath(path, ROOT)
        if SKIP.search(rel):
            continue
        with open(path, encoding="utf-8") as f:
            for n, line in enumerate(f, 1):
                if not line.startswith("|"):
                    continue
                cells = [c.strip() for c in line.strip().strip("|").split("|")]
                name = re.sub(r"[*_]|\(.*?\)", "", cells[0]).strip()
                if name not in by_name or len(cells) < 3:
                    continue
                iid, rec = by_name[name]
                doc_str = None
                for c in cells[1:4]:
                    m = re.fullmatch(r"\**(\d+)\**(?: .*)?", c)
                    if m:
                        doc_str = int(m.group(1)); break
                rows.append({"doc": rel, "line": n, "ice": iid, "doc_str": doc_str, "record_str": rec["str"],
                             "differs": doc_str is not None and doc_str != rec["str"]})
    return rows


def main(argv):
    ap = argparse.ArgumentParser()
    ap.add_argument("--json")
    args = ap.parse_args(argv[1:])
    rows = scan()
    diff = [r for r in rows if r["differs"]]
    docs = sorted({r["doc"] for r in rows})
    print("%d ICE table rows in %d active docs; %d with a STR that differs from ice.json" % (len(rows), len(docs), len(diff)))
    for r in diff:
        print("  %s:%d  %s  doc STR %d, record %d" % (r["doc"], r["line"], r["ice"], r["doc_str"], r["record_str"]))
    if args.json:
        with open(args.json, "w", encoding="utf-8") as f:
            json.dump({"rows": rows, "summary": {"rows": len(rows), "docs": docs, "str_differs": len(diff)}}, f, indent=1)
            f.write("\n")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
