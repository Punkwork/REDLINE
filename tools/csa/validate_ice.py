#!/usr/bin/env python3
"""CSA-07 ICE (CONSISTENCY-001a): validate godot/data/ice.json, the single ICE source.

    python3 tools/csa/validate_ice.py              # exit 0 when valid
    python3 tools/csa/validate_ice.py path.json    # validate another file (tests use this)

Checks: schema name; one record per ID, no duplicate keys anywhere in the file; required fields and their types;
known ICE types, tiers, effects, modes and abilities; each effect carries exactly the parameters its handler reads
(no unknown keys, so a typo fails instead of being ignored); every number whole (the Godot loader turns JSON numbers
back into int; the one fractional value is the reserve spread); TUMBLER slots within the pool; links (GUARD's
protected ICE and printed key, AMPLIFY's FORTRESS) resolve; INSERT names a card in cards.json; PULP curves exist;
status and decision IDs (each must be recorded in Master Design or an active rules doc, as for cards); rosters,
the slice map, Rustler starts and puzzle formations name existing ICE of the right tier, and no experimental ICE
sits on a live roster; the copy guards (ARCH-SLANG-001) on every name and text.
"""
import functools, json, os, re, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from validate_cards import (BANNED, DECISION_ID, DESIGN, IMPLEMENTATION, DuplicateKey,   # noqa: E402
                            decision_texts, load_canonical)

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DEFAULT = os.path.join(ROOT, "godot", "data", "ice.json")
CARDS = os.path.join(ROOT, "godot", "data", "cards.json")
SCHEMA = "panopticon.ice/1"
TYPES = {"FORTRESS", "TUMBLER", "VOID"}
TIERS = {"OPENING", "T1", "T2", "MINIBOSS", "BOSS", "BLACK"}
REQUIRED = {"name": str, "type": str, "str": int, "tier": str, "recharge": int, "subs": list,
            "status": dict, "decisions": list}
OPTIONAL = {"slots": int, "ability": str, "ability_text": str, "str_floor": int, "signature": str,
            "signature_params": dict, "breach_heal": bool, "black": bool, "puzzle": str, "note": str}
# Inherent abilities the engine implements (Game): REBOOT-SPAM-002 and REBOOT-FORGET-001 history in Master Design.
ABILITIES = {"REBOOT_SPAM", "CHAIN_PULP", "REBOOT_FORGET"}
SIGNATURES = {"FOND_MEMORIES": {"every", "cards", "memory_shield"}}
PULP_MODES = {"STR", "CHARGE", "PROGRAM", "DEADLOCK", "TRACER", "EXPOSURE"}   # TRACER, EXPOSURE: PLAYTEST-ICE-001
TRACE_MODES = {"STANDARD", "SPOOF", "THRESHOLD", "MAX"}   # MAX: PLAYTEST-ICE-001 (rider only at 40 TRACE)
INSERT_TO = {"draw", "discard", "hand"}
# Each effect: (required parameters, optional parameters). The keys are what Game reads for that effect.
EFFECTS = {
    "PULP": ({"v"}, {"pulp_mode", "half_str", "per", "per_penetration"}),
    "PULP_CURVE": ({"curve"}, set()),
    "TRACE": ({"v"}, {"trace_mode", "then", "escalate"}),
    "CORTEX": ({"v"}, set()),
    "DEADLOCK": (set(), {"v", "calls"}),
    "BW_DRAIN": ({"v"}, set()),
    "DISCARD": ({"v"}, {"escalate"}),
    "FORGET": ({"v"}, {"escalate"}),
    "INSERT": ({"v", "card", "to"}, set()),
    "GUARD": ({"v", "link", "link_sub"}, set()),
    "AMPLIFY": ({"v", "link"}, set()),
    "HARDEN": ({"v"}, set()),
    "SHIELD_BREAK": (set(), set()),
    "RETALIATE": ({"v"}, set()),
    "AMEND": ({"v"}, set()),
    "PURGE_ALL": (set(), set()),
    "CRED_LOSS": ({"v"}, {"per"}),   # PLAYTEST-ICE-001
    "UNLOAD": ({"v"}, set()),        # PLAYTEST-ICE-001
}
# PLAYTEST-ICE-001 (designer 2026-12-03): the STR range of each ICE type for the playtest roster (Tier 1 and 2), and the effects that
# count as a DEADLOCK key's threat (DEADLOCK-PAIN-001: the DEADLOCK shares its key with a threat).
PLAYTEST_STR = {"FORTRESS": (5, 12), "TUMBLER": (3, 9), "VOID": (2, 8)}
THREATS = {"PULP", "PULP_CURVE", "TRACE", "CORTEX", "BW_DRAIN", "DISCARD", "FORGET", "INSERT", "HARDEN", "SHIELD_BREAK",
           "RETALIATE", "CRED_LOSS", "UNLOAD"}
FRACTIONAL = {"reserve_spread"}


@functools.lru_cache(maxsize=1)
def _decisions():
    """Every decision-ID-shaped token in Master Design and the active rules docs (read once)."""
    master, rest = decision_texts()
    return frozenset(re.findall(r"(?<![A-Za-z0-9-])[A-Z][A-Z0-9]*(?:-[A-Z0-9]+)*-\d{3}[a-z]?(?![A-Za-z0-9-])", master + "\n" + rest))


def validate(path=DEFAULT, cards_path=CARDS):
    """Return a list of error strings; empty means valid."""
    errors = []
    try:
        data = load_canonical(path)
    except DuplicateKey as e:
        return ["%s (each ID may have one record only)" % e]
    except (OSError, ValueError) as e:
        return ["cannot read %s: %s" % (path, e)]
    if data.get("schema") != SCHEMA:
        errors.append("schema must be %r, got %r" % (SCHEMA, data.get("schema")))
    ice = data.get("ice")
    if not isinstance(ice, dict) or not ice:
        return errors + ["'ice' must be a non-empty object"]
    try:
        cards = load_canonical(cards_path).get("cards", {})
    except (OSError, ValueError) as e:
        errors.append("cannot read %s: %s" % (cards_path, e)); cards = {}
    curves = data.get("pulp_curves", {})
    recorded = _decisions()

    def whole(v, where, key=""):
        if isinstance(v, float) and key not in FRACTIONAL:
            errors.append("%s: %r is not a whole number" % (where, v))
        elif isinstance(v, dict):
            for k, x in v.items():
                whole(x, where + "." + k, k)
        elif isinstance(v, list):
            for i, x in enumerate(v):
                whole(x, "%s[%d]" % (where, i))
    whole(data, "ice.json")

    def guard(text, where):
        low = text.lower()
        for w in BANNED:
            if w in low:
                errors.append("%s: copy guard: %r may not appear (ARCH-SLANG-001)" % (where, w))

    def effect(e, where, iid, top=True):
        if not isinstance(e, dict) or not isinstance(e.get("k"), str):
            errors.append("%s: an effect must be an object with a 'k'" % where); return
        k = e["k"]
        if k not in EFFECTS:
            errors.append("%s: unknown effect %r" % (where, k)); return
        need, may = EFFECTS[k]
        have = set(e) - {"k"}
        for p in sorted(need - have):
            errors.append("%s: %s needs %r" % (where, k, p))
        for p in sorted(have - need - may):
            errors.append("%s: %s has unknown parameter %r" % (where, k, p))
        for p in ("v", "link_sub", "calls"):
            if p in e and (not isinstance(e[p], int) or isinstance(e[p], bool) or e[p] < 0):
                errors.append("%s: %s.%s must be a whole number >= 0" % (where, k, p))
        if k == "PULP" and "pulp_mode" in e and e["pulp_mode"] not in PULP_MODES:
            errors.append("%s: unknown pulp_mode %r" % (where, e["pulp_mode"]))
        if k == "PULP" and "per" in e and e.get("pulp_mode") not in ("TRACER", "EXPOSURE"):
            errors.append("%s: PULP 'per' needs pulp_mode TRACER or EXPOSURE" % where)
        if k == "PULP" and e.get("pulp_mode") in ("TRACER", "EXPOSURE") and not (isinstance(e.get("per"), int) and e["per"] > 0):
            errors.append("%s: pulp_mode %s needs a whole 'per' > 0" % (where, e["pulp_mode"]))
        if "per_penetration" in e and (top or not isinstance(e["per_penetration"], int) or e["per_penetration"] <= 0):
            errors.append("%s: per_penetration is a whole number > 0 on a TRACE rider only" % where)
        if k == "CRED_LOSS" and "per" in e and e["per"] != "TRACER":
            errors.append("%s: CRED_LOSS per must be 'TRACER'" % where)
        if k == "TRACE" and "trace_mode" in e and e["trace_mode"] not in TRACE_MODES:
            errors.append("%s: unknown trace_mode %r" % (where, e["trace_mode"]))
        if k == "PULP_CURVE" and e.get("curve") not in curves:
            errors.append("%s: unknown PULP curve %r" % (where, e.get("curve")))
        if k == "INSERT":
            if e.get("card") not in cards:
                errors.append("%s: INSERT names unknown card %r" % (where, e.get("card")))
            if e.get("to") not in INSERT_TO:
                errors.append("%s: INSERT to %r (must be one of %s)" % (where, e.get("to"), sorted(INSERT_TO)))
        if k == "GUARD":
            target = ice.get(e.get("link"))
            if target is None:
                errors.append("%s: GUARD links unknown ICE %r" % (where, e.get("link")))
            elif e.get("link") == iid:
                errors.append("%s: GUARD may not protect its own ICE" % where)
            elif isinstance(e.get("link_sub"), int) and not 0 <= e["link_sub"] < len(target.get("subs", [])):
                errors.append("%s: GUARD link_sub %r is not a printed key of %s" % (where, e["link_sub"], e["link"]))
        if k == "AMPLIFY":
            target = ice.get(e.get("link"))
            if target is None:
                errors.append("%s: AMPLIFY links unknown ICE %r" % (where, e.get("link")))
            elif target.get("type") != "FORTRESS":
                errors.append("%s: AMPLIFY must boost a FORTRESS, %s is %s" % (where, e["link"], target.get("type")))
        if "then" in e:
            if not top:
                errors.append("%s: a rider may not have its own rider" % where)
            if not isinstance(e["then"], list) or not e["then"]:
                errors.append("%s: 'then' must be a non-empty list of effects" % where)
            else:
                for j, r in enumerate(e["then"]):
                    effect(r, "%s.then[%d]" % (where, j), iid, top=False)

    for iid, rec in ice.items():
        where = "ICE " + iid
        if not iid or iid != iid.upper() or " " in iid:
            errors.append("%s: ID must be UPPER_SNAKE_CASE" % where)
        if not isinstance(rec, dict):
            errors.append("%s: record must be an object" % where); continue
        for field, typ in REQUIRED.items():
            if field not in rec:
                errors.append("%s: missing %r" % (where, field))
            elif not isinstance(rec[field], typ) or (typ is int and isinstance(rec[field], bool)):
                errors.append("%s: %r must be %s" % (where, field, typ.__name__))
        for field in sorted(set(rec) - set(REQUIRED) - set(OPTIONAL)):
            errors.append("%s: unknown field %r" % (where, field))
        for field, typ in OPTIONAL.items():
            if field in rec and (not isinstance(rec[field], typ) or (typ is int and isinstance(rec[field], bool))):
                errors.append("%s: %r must be %s" % (where, field, typ.__name__))
        if rec.get("type") not in TYPES:
            errors.append("%s: unknown type %r" % (where, rec.get("type")))
        if rec.get("tier") not in TIERS:
            errors.append("%s: unknown tier %r" % (where, rec.get("tier")))
        if isinstance(rec.get("str"), int) and rec["str"] < 0:
            errors.append("%s: STR below 0" % where)
        if isinstance(rec.get("recharge"), int) and rec["recharge"] < 2:
            errors.append("%s: recharge %d (RECHARGE-001: every Nth response, N >= 2)" % (where, rec["recharge"]))
        subs = rec.get("subs") if isinstance(rec.get("subs"), list) else []
        if not subs:
            errors.append("%s: needs at least one subroutine" % where)
        for s, sub in enumerate(subs):
            if not isinstance(sub, list) or not sub:
                errors.append("%s S%d: a subroutine is a non-empty list of effects" % (where, s + 1)); continue
            for j, e in enumerate(sub):
                effect(e, "%s S%d[%d]" % (where, s + 1, j), iid)
        if "slots" in rec:
            if rec.get("type") != "TUMBLER":
                errors.append("%s: only a TUMBLER has slots" % where)
            elif isinstance(rec["slots"], int) and not 1 <= rec["slots"] <= len(subs):
                errors.append("%s: slots %d outside 1..%d (its pool)" % (where, rec["slots"], len(subs)))
        if "ability" in rec and rec["ability"] not in ABILITIES:
            errors.append("%s: unknown ability %r" % (where, rec["ability"]))
        if "signature" in rec:
            want = SIGNATURES.get(rec["signature"])
            if want is None:
                errors.append("%s: unknown signature %r" % (where, rec["signature"]))
            elif set(rec.get("signature_params", {})) != want:
                errors.append("%s: %s needs signature_params %s" % (where, rec["signature"], sorted(want)))
        elif "signature_params" in rec:
            errors.append("%s: signature_params without a signature" % where)
        if "str_floor" in rec and isinstance(rec.get("str"), int) and not 0 < rec["str_floor"] <= rec["str"]:
            errors.append("%s: str_floor must be between 1 and its STR" % where)
        if rec.get("black") and rec.get("tier") != "BLACK":
            errors.append("%s: Black ICE must have tier BLACK" % where)
        if rec.get("tier") == "BLACK" and not rec.get("black"):
            errors.append("%s: tier BLACK needs black: true" % where)
        if "PLAYTEST-ICE-001" in (rec.get("decisions") or []):
            lo, hi = PLAYTEST_STR.get(rec.get("type"), (0, 99))
            if rec.get("tier") in ("T1", "T2") and isinstance(rec.get("str"), int) and not lo <= rec["str"] <= hi:
                errors.append("%s: STR %d outside the playtest range %d-%d for a %s (PLAYTEST-ICE-001)" % (where, rec["str"], lo, hi, rec.get("type")))
            for s, sub in enumerate(subs):
                ks = [e.get("k") for e in sub if isinstance(e, dict)]
                if "DEADLOCK" in ks and not THREATS & set(ks):
                    errors.append("%s S%d: a DEADLOCK must share its key with a threat (DEADLOCK-PAIN-001)" % (where, s + 1))
        guard(str(rec.get("name", "")), where)
        guard(str(rec.get("ability_text", "")), where)
        guard(str(rec.get("note", "")), where)
        status = rec.get("status") if isinstance(rec.get("status"), dict) else {}
        if status.get("design") not in DESIGN:
            errors.append("%s: status.design must be one of %s" % (where, sorted(DESIGN)))
        if status.get("implementation") not in IMPLEMENTATION:
            errors.append("%s: status.implementation must be one of %s" % (where, sorted(IMPLEMENTATION)))
        if "puzzle" in rec and status.get("design") != "experimental":
            errors.append("%s: puzzle fixtures are experimental" % where)
        decisions = rec.get("decisions") if isinstance(rec.get("decisions"), list) else []
        if not decisions:
            errors.append("%s: cites no decision" % where)
        for d in decisions:
            if not isinstance(d, str) or not DECISION_ID.match(d):
                errors.append("%s: %r is not a decision ID" % (where, d))
            elif d not in recorded:
                errors.append("%s: decision %s is not recorded in Master Design or an active rules doc" % (where, d))

    def live(iid, where, tiers):
        rec = ice.get(iid)
        if rec is None:
            errors.append("%s names unknown ICE %r" % (where, iid)); return
        if rec.get("status", {}).get("design") in ("experimental", "historical"):
            errors.append("%s: %s is %s and may not be on a live roster" % (where, iid, rec["status"]["design"]))
        if tiers and rec.get("tier") not in tiers:
            errors.append("%s: %s is tier %s, expected %s" % (where, iid, rec.get("tier"), "/".join(tiers)))

    for corp, c in data.get("corporations", {}).items():
        where = "corporation " + corp
        for field in ("tier1", "tier2", "miniboss", "boss", "boss_victory_cred", "purge_limit", "purge_step"):
            if field not in c:
                errors.append("%s: missing %r" % (where, field))
        for field, tier in (("tier1", "T1"), ("tier2", "T2")):
            ids = c.get(field, [])
            if len(set(ids)) != len(ids):
                errors.append("%s %s lists an ICE twice" % (where, field))
            for iid in ids:
                live(iid, "%s %s" % (where, field), [tier])
        if "miniboss" in c:
            live(c["miniboss"], where + " miniboss", ["MINIBOSS"])
        # PLAYTEST-ICE-001: the playtest formations, by tier. A formation is one layer: 1 or 2 ICE whose relationships
        # (GUARD, AMPLIFY, AMEND) resolve inside it.
        for tier, forms in c.get("playtest", {}).items():
            fw = "%s playtest %s" % (where, tier)
            if tier not in ("T1", "T2") or not isinstance(forms, list) or not forms:
                errors.append("%s: tiers are T1 and T2, each a non-empty list of formations" % fw); continue
            for f, form in enumerate(forms):
                at = "%s formation %d" % (fw, f + 1)
                if not isinstance(form, list) or not 1 <= len(form) <= 2:
                    errors.append("%s: a formation is 1 or 2 ICE" % at); continue
                for iid in form:
                    live(iid, at, [tier])
                for k, iid in enumerate(form):
                    for sub in ice.get(iid, {}).get("subs", []):
                        for e in sub:
                            if e.get("k") in ("GUARD", "AMPLIFY") and e.get("link") not in form:
                                errors.append("%s: %s's %s links %s, not in the formation" % (at, iid, e["k"], e.get("link")))
                            if e.get("k") == "AMEND" and k == len(form) - 1:
                                errors.append("%s: %s's AMEND needs an ICE on its right" % (at, iid))
        for iid in c.get("boss", {}).get("ice", []):
            live(iid, where + " boss", ["BOSS"])
        guard(str(c.get("boss", {}).get("name", "")), where + " boss")

    enc = data.get("encounters", {})
    rows = enc.get("slice_map", [])
    for r, row in enumerate(rows):
        for n, node in enumerate(row):
            where = "slice_map row %d node %s" % (r + 1, node.get("id"))
            for layer in node.get("layers", []):
                for iid in layer.get("ice", []):
                    live(iid, where, ["OPENING"] if r == 0 else ["T1"])
            for nxt in node.get("next", []):
                if r + 1 >= len(rows) or not 0 <= nxt < len(rows[r + 1]):
                    errors.append("%s: next %r is not a node on the following row" % (where, nxt))
            guard(str(node.get("name", "")), where)
    for rustler, node in enc.get("starts", {}).items():
        for layer in node.get("layers", []):
            for iid in layer.get("ice", []):
                live(iid, "starts " + rustler, ["OPENING"])
    for p in enc.get("puzzle_01", []):
        for iid in p.get("ice", []):
            rec = ice.get(iid)
            if rec is None:
                errors.append("puzzle %s names unknown ICE %r" % (p.get("id"), iid))
            elif "puzzle" not in rec:
                errors.append("puzzle %s: %s is not a puzzle fixture" % (p.get("id"), iid))
    for name, c in curves.items():
        if not isinstance(c.get("seq"), list) or not c["seq"]:
            errors.append("PULP curve %s: needs a non-empty seq" % name)
    return errors


def main(argv):
    path = argv[1] if len(argv) > 1 else DEFAULT
    errors = validate(path)
    for e in errors:
        print("ERROR:", e)
    if errors:
        print("%d error(s) in %s" % (len(errors), os.path.relpath(path, ROOT)))
        return 1
    data = load_canonical(path)
    print("ice.json valid: %d ICE, %d corporation roster(s)" % (len(data["ice"]), len(data.get("corporations", {}))))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
