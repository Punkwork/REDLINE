"""BRANCH-CHECK-001: tools/ops/branch_audit.py finds stranded work, on throwaway git repositories."""
import os
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "tools" / "ops"))
import branch_audit  # noqa: E402

ENV = dict(os.environ, GIT_AUTHOR_NAME="t", GIT_AUTHOR_EMAIL="t@example.invalid", GIT_COMMITTER_NAME="t",
           GIT_COMMITTER_EMAIL="t@example.invalid", GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_NOSYSTEM="1")


def run(cwd, *args):
    return subprocess.run(["git", *args], cwd=cwd, check=True, capture_output=True, text=True, env=ENV).stdout.strip()


def commit(cwd, name, text):
    (Path(cwd) / name).write_text(text)
    run(cwd, "add", name)
    run(cwd, "commit", "-q", "-m", f"change {name}")
    return run(cwd, "rev-parse", "HEAD")


class BranchAudit(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        t = Path(self.tmp.name)
        self.origin, self.work = t / "origin.git", t / "work"
        run(t, "init", "-q", "--bare", "-b", "architecture-v2", str(self.origin))
        run(t, "clone", "-q", str(self.origin), str(self.work))
        w = self.work
        run(w, "checkout", "-q", "-b", "architecture-v2")
        commit(w, "base.txt", "base")
        run(w, "push", "-q", "origin", "architecture-v2")
        # merged: fast-forwarded into the target
        run(w, "checkout", "-q", "-b", "merged"); commit(w, "m.txt", "m")
        run(w, "push", "-q", "origin", "merged")
        run(w, "checkout", "-q", "architecture-v2"); run(w, "merge", "-q", "--ff-only", "merged")
        # copied: the same patch reaches the target under another hash (cherry-pick)
        run(w, "checkout", "-q", "-b", "copied"); c = commit(w, "c.txt", "c")
        run(w, "push", "-q", "origin", "copied")
        run(w, "checkout", "-q", "architecture-v2"); commit(w, "other.txt", "other")   # so the copy gets a new hash
        run(w, "cherry-pick", c)
        run(w, "push", "-q", "origin", "architecture-v2")
        # stranded: work that never reached the target (the 0d8d78d case)
        run(w, "checkout", "-q", "-b", "stranded"); self.stranded = commit(w, "s.txt", "stranded work")
        run(w, "push", "-q", "origin", "stranded")
        # archived: not in the target, but recorded in the register at its tip
        run(w, "checkout", "-q", "architecture-v2"); run(w, "checkout", "-q", "-b", "archived")
        self.archived = commit(w, "a.txt", "a")
        run(w, "push", "-q", "origin", "archived")
        run(w, "fetch", "-q", "origin")
        self.register = Path(self.tmp.name) / "BRANCHES.md"
        self.register.write_text("| Branch | Tip | Disposition | Record |\n|---|---|---|---|\n"
                                 f"| `archived` | `{self.archived[:7]}` | archived | test |\n"
                                 f"| `gone` | `abcdef1` | archived | test |\n")

    def tearDown(self):
        self.tmp.cleanup()

    def audit(self, **kw):
        # the fixture's own trunk, named explicitly so these tests don't move when the
        # production default does (CORE-RESET-002 retargeted it to origin/core-v2)
        kw.setdefault("target", "origin/architecture-v2")
        return branch_audit.audit(cwd=self.work, register=self.register, **kw)

    def test_merged_and_copied_branches_are_settled(self):
        self.assertNotEqual(run(self.work, "rev-parse", "origin/copied"), run(self.work, "rev-parse", "origin/architecture-v2~0"))
        r = self.audit()
        self.assertIn("merged", r["settled"])
        self.assertIn("copied", r["settled"], "a cherry-picked patch counts as in the target")

    def test_stranded_work_is_unsettled(self):
        r = self.audit()
        unsettled = {name: missing for name, _sha, missing, _why in r["unsettled"]}
        self.assertEqual(list(unsettled), ["stranded"])
        self.assertEqual([c for c, _ in unsettled["stranded"]], [self.stranded])

    def test_registered_branch_is_quiet_until_it_moves(self):
        self.assertEqual([x[0] for x in self.audit()["registered"]], ["archived"])
        run(self.work, "checkout", "-q", "archived"); commit(self.work, "a2.txt", "more")
        run(self.work, "push", "-q", "origin", "archived"); run(self.work, "fetch", "-q", "origin")
        r = self.audit()
        self.assertIn("archived", [x[0] for x in r["unsettled"]], "new commits after the recorded tip resurface")

    def test_register_rows_for_deleted_branches_are_reported(self):
        self.assertEqual(self.audit()["stale_register"], ["gone"])

    def test_exclude_and_target(self):
        r = self.audit(target="origin/stranded", exclude=("archived",))
        names = [x[0] for x in r["unsettled"]] + r["settled"] + [x[0] for x in r["registered"]]
        self.assertNotIn("archived", names)
        self.assertNotIn("stranded", names, "the target branch itself is skipped")

    def test_check_exit_code(self):
        old_root, old_reg = branch_audit.ROOT, branch_audit.REGISTER
        branch_audit.ROOT, branch_audit.REGISTER = self.work, self.register
        try:
            import contextlib, io
            with contextlib.redirect_stdout(io.StringIO()):
                tgt = ["--target", "origin/architecture-v2"]
                self.assertEqual(branch_audit.main(["--check", *tgt]), 1)
                self.assertEqual(branch_audit.main(tgt), 0, "without --check it only reports")
                self.assertEqual(branch_audit.main(["--check", "--exclude", "stranded", *tgt]), 0)
        finally:
            branch_audit.ROOT, branch_audit.REGISTER = old_root, old_reg

    def test_shallow_clone_refuses(self):
        shallow = Path(self.tmp.name) / "shallow"
        run(Path(self.tmp.name), "clone", "-q", "--depth", "1", "--no-single-branch", "file://" + str(self.origin), str(shallow))
        with self.assertRaises(SystemExit):
            branch_audit.audit(cwd=shallow, register=self.register)

    def test_default_target_is_the_canonical_branch(self):
        """CORE-RESET-002: the audit's default target must be the branch AGENTS.md calls canonical."""
        import argparse, re
        canon = re.search(r"\*\*Branches \([A-Z0-9-]+, designer [^)]+\):\*\*.*?`([a-z0-9./-]+)`",
                          (branch_audit.ROOT / "AGENTS.md").read_text(encoding="utf-8"), re.S).group(1)
        ap = argparse.ArgumentParser()
        ap.add_argument("--target", default="origin/core-v2")
        self.assertEqual(branch_audit.audit.__defaults__[0], "origin/" + canon,
                         "branch_audit's default target and AGENTS.md's canonical branch disagree")

    def test_live_register_parses(self):
        rows = branch_audit.read_register(branch_audit.REGISTER)
        self.assertTrue(rows, "docs/operations/BRANCHES.md has rows")
        for name, (tip, disposition, record) in rows.items():
            self.assertRegex(tip, r"^[0-9a-f]{7,40}$", name)
            self.assertTrue(disposition and record, f"{name}: a register row needs a disposition and a record")


if __name__ == "__main__":
    unittest.main()
