#!/usr/bin/env python3
"""BRANCH-CHECK-001: find work stranded on other branches.

Lists every remote branch whose changes are not in the target (default: origin/architecture-v2). A change counts as in
the target when the same patch is there, even under another commit hash (git cherry). A branch is settled when all of
its changes are in the target, or when docs/operations/BRANCHES.md records it with its current tip and a disposition
(superseded, archived, tool, ...). A registered branch that has moved past its recorded tip is unsettled again.

  python3 tools/ops/branch_audit.py                 # report, exit 0
  python3 tools/ops/branch_audit.py --check         # exit 1 if any branch is unsettled (release gate)
  python3 tools/ops/branch_audit.py --target HEAD --exclude architecture-v2 --check   # CI on release

Needs the full history of every branch (git fetch --unshallow, or checkout with fetch-depth: 0); a shallow clone
gives wrong answers, so it stops with exit 2.
"""
import argparse
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
REGISTER = ROOT / "docs" / "operations" / "BRANCHES.md"
ROW = re.compile(r"^\|\s*`([^`]+)`\s*\|\s*`([0-9a-f]{7,40})`\s*\|\s*([^|]+?)\s*\|\s*(.*?)\s*\|\s*$")


def git(*args: str, cwd: Path = ROOT) -> str:
    return subprocess.run(["git", *args], cwd=cwd, check=True, capture_output=True, text=True).stdout


def read_register(path: Path) -> dict:
    """Branch name -> (recorded tip prefix, disposition, record) from the register's table rows."""
    out = {}
    if not path.exists():
        return out
    for line in path.read_text(encoding="utf-8").splitlines():
        m = ROW.match(line)
        if m:
            out[m.group(1)] = (m.group(2), m.group(3).strip(), m.group(4).strip())
    return out


def remote_branches(cwd: Path, remote: str) -> dict:
    """Branch name -> tip sha for refs/remotes/<remote>/* (HEAD alias left out)."""
    out = {}
    for line in git("for-each-ref", "--format=%(refname) %(objectname)", f"refs/remotes/{remote}/", cwd=cwd).splitlines():
        ref, sha = line.split()
        name = ref[len(f"refs/remotes/{remote}/"):]
        if name != "HEAD":
            out[name] = sha
    return out


def missing_commits(target: str, branch_ref: str, cwd: Path) -> list:
    """(sha, subject) of the branch's commits whose patch is not in target. Merge commits carry no patch of their own."""
    out = []
    for line in git("cherry", "-v", target, branch_ref, cwd=cwd).splitlines():
        if line.startswith("+ "):
            sha, _, subject = line[2:].partition(" ")
            out.append((sha, subject))
    return out


def audit(target: str = "origin/architecture-v2", remote: str = "origin", exclude=(), register: Path = None,
          cwd: Path = None) -> dict:
    register = REGISTER if register is None else register
    cwd = ROOT if cwd is None else cwd
    if git("rev-parse", "--is-shallow-repository", cwd=cwd).strip() == "true":
        raise SystemExit("branch_audit: this clone is shallow; run `git fetch --unshallow origin` first (exit 2)") from None
    target_sha = git("rev-parse", "--verify", target + "^{commit}", cwd=cwd).strip()
    reg = read_register(register)
    result = {"settled": [], "registered": [], "unsettled": [], "stale_register": []}
    branches = remote_branches(cwd, remote)
    target_name = target[len(remote) + 1:] if target.startswith(remote + "/") else None
    for name, sha in sorted(branches.items()):
        if name in exclude or name == target_name:
            continue
        missing = missing_commits(target_sha, sha, cwd)
        if not missing:
            result["settled"].append(name)
            continue
        if name in reg:
            tip, disposition, record = reg[name]
            if sha.startswith(tip):
                result["registered"].append((name, sha, disposition, record))
                continue
            result["unsettled"].append((name, sha, missing, f"moved since registered at {tip} ({disposition})"))
            continue
        result["unsettled"].append((name, sha, missing, "not in the target and not in the register"))
    result["stale_register"] = sorted(n for n in reg if n not in branches)
    return result


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--target", default="origin/architecture-v2")
    ap.add_argument("--remote", default="origin")
    ap.add_argument("--exclude", action="append", default=[], help="branch name to skip (repeatable)")
    ap.add_argument("--check", action="store_true", help="exit 1 if any branch is unsettled")
    args = ap.parse_args(argv)
    try:
        r = audit(args.target, args.remote, tuple(args.exclude))
    except SystemExit as e:
        print(e, file=sys.stderr)
        return 2
    print(f"branch_audit against {args.target}: {len(r['settled'])} branch(es) fully in it, "
          f"{len(r['registered'])} registered, {len(r['unsettled'])} UNSETTLED")
    for name, sha, disposition, record in r["registered"]:
        print(f"  registered  {name} @ {sha[:7]}: {disposition}" + (f" ({record})" if record else ""))
    for name, sha, missing, why in r["unsettled"]:
        print(f"  UNSETTLED   {name} @ {sha[:7]}: {len(missing)} commit(s) {why}")
        for c, subject in missing[:8]:
            print(f"      {c[:7]} {subject}")
        if len(missing) > 8:
            print(f"      ... and {len(missing) - 8} more")
    for name in r["stale_register"]:
        print(f"  note: {name} is in docs/operations/BRANCHES.md but no longer exists (row can go)")
    if r["unsettled"]:
        print("Bring the work in (designer-approved) or record the branch in docs/operations/BRANCHES.md (BRANCH-CHECK-001).")
    return 1 if args.check and r["unsettled"] else 0


if __name__ == "__main__":
    sys.exit(main())
