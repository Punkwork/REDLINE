#!/usr/bin/env python3
"""Install selected binary assets from originals, or verify them at a Git commit."""
import argparse
import csv
import hashlib
import os
import re
import subprocess
import sys
import tempfile
import zipfile
from pathlib import Path, PurePosixPath


def relative_path(value):
    path = PurePosixPath(value)
    if not value or path.is_absolute() or path.as_posix() != value or any(
        part == ".." or part.casefold() == ".git" for part in path.parts
    ) or "\\" in value or path == PurePosixPath("."):
        raise ValueError(f"Expected a relative file path: {value!r}")
    return path


def under(root, value):
    path = root / relative_path(value)
    if path.resolve() != path:
        raise ValueError(f"Symlink in file path: {value!r}")
    return path


def read_manifest(path):
    with path.open(encoding="utf-8", newline="") as source:
        rows = list(csv.DictReader(source))
    destinations = set()
    for row in rows:
        target = relative_path(row["path"]).as_posix()
        if target in destinations or not re.fullmatch(r"[0-9a-f]{64}", row["sha256"]):
            raise ValueError(f"Duplicate destination or invalid SHA-256 for {target}")
        destinations.add(target)
    if not rows:
        raise ValueError("Empty asset manifest")
    return rows


def check(data, row):
    if hashlib.sha256(data).hexdigest() != row["sha256"]:
        raise ValueError(f"SHA-256 mismatch: {row['path']}")


def source_bytes(directory, row):
    source = under(directory, row["source"])
    if not row["member"]:
        return source.read_bytes()
    with zipfile.ZipFile(source) as archive:
        member = row["member"]
        if archive.namelist().count(member) != 1:
            raise ValueError(f"Expected exactly one {member!r} in {source.name}")
        return archive.read(member)


def install(root, rows, sources):
    # Validate the whole batch before placing any files. A retry reuses exact matches.
    with tempfile.TemporaryDirectory(dir=root) as temporary:
        pending = []
        for i, row in enumerate(rows):
            data = source_bytes(sources, row)
            check(data, row)
            target = under(root, row["path"])
            if target.exists():
                check(target.read_bytes(), row)
                continue
            staged = Path(temporary) / str(i)
            staged.write_bytes(data)
            pending.append((staged, target, row))
        for staged, target, row in pending:
            target.parent.mkdir(parents=True, exist_ok=True)
            try:
                os.link(staged, target)
            except FileExistsError:
                check(target.read_bytes(), row)
    print(f"{len(rows)} source files verified, {len(pending)} new destinations")


def verify(root, rows, revision):
    commit = subprocess.check_output(
        ["git", "rev-parse", "--verify", "--end-of-options", revision + "^{commit}"],
        cwd=root, text=True,
    ).strip()
    for row in rows:
        data = subprocess.check_output(
            ["git", "cat-file", "blob", f"{commit}:{row['path']}"], cwd=root
        )
        check(data, row)
    print(f"{len(rows)} file hashes verified at {commit}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("manifest", type=Path)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--install-from", type=Path, metavar="SOURCE_DIRECTORY")
    mode.add_argument("--verify-commit", metavar="REF")
    args = parser.parse_args()
    root = Path(subprocess.check_output(
        ["git", "rev-parse", "--show-toplevel"], text=True
    ).strip()).resolve()
    rows = read_manifest(args.manifest)
    if args.install_from:
        install(root, rows, args.install_from.resolve())
    else:
        verify(root, rows, args.verify_commit)


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, KeyError, zipfile.BadZipFile, subprocess.CalledProcessError) as error:
        sys.exit(str(error))
