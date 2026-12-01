# ASSET-PIPELINE-001 · Binary asset transfers

Use this procedure to move original artwork, music or sound effects into an existing project folder. The first transfer was the [Reverend Hammer experimental loop pack](../../godot/audio/SOURCES.md#reverend-hammer--experimental-loop-pack-v1).

## Prepare the source and destination

1. Pull `architecture-v2` and check `main` against `prototype-baseline` as directed in [AGENTS.md](../../AGENTS.md).
2. Retrieve the original files or ZIPs in an external staging directory. For ChatGPT files, resolve each exact filename in Library and download the binary. Record the source designation, rights, status and intended use. For a ZIP, inspect its member list and test its CRCs.
3. Use the designated runtime and master folders. Record one row per delivered file in a transfer CSV with the columns below. Compute SHA-256 from the original file or the uncompressed ZIP member before copying. Keep acquisition links and credentials out of Git.

| Column | Value |
|---|---|
| `asset_id` | Project identifier. Runtime and master versions can share an ID. |
| `source` | Original filename relative to the external staging directory. |
| `member` | Exact ZIP member name, or an empty field for a standalone file. |
| `path` | Destination file relative to the repository root. |
| `sha256` | Lowercase SHA-256 of the bytes that the repository should contain. |

For a standalone file use `sha256sum ORIGINAL`. For a ZIP member, hash the bytes returned by Python's `ZipFile.read(member)`. The [working CSV](../../assets/audio/reverend_hammer/transfer.csv) lists all mappings for AUDIO-PLAYTEST-001.

## Install and check

From the repository root, with both archives in the source directory:

```sh
manifest=assets/audio/reverend_hammer/transfer.csv
python3 tools/asset_transfer.py "$manifest" --install-from /path/to/originals
```

The helper checks every source and existing destination before installing missing files. Rerun the same command after an interruption. Identical copies are reused. A mismatch identifies the path to investigate. For an intentional revision, review the old and new source hashes and replace the affected file as part of that revision.

Open or decode the assets in their native format. For Godot runtime files, use the pinned editor, review its import settings, and run the checks in AGENTS.md. Stage only the designated files, required import sidecars, manifest and decision records. Review the staged paths and sizes.

## Publish and verify

With an authenticated checkout, commit the staged changes with the decision ID and push to `architecture-v2` using a normal fast-forward push.

With a connected GitHub app, the same staged files can be published through the Git Data operations:

1. Read the current branch head and its tree. For each staged file, submit its complete bytes to **Create blob**, using base64 encoding. Compare the returned blob SHA with `git hash-object --no-filters -- "$path"`. Base64 is the transport encoding only.
   In a cloud session, keep the encoded data inside the tool call. Read the file in fixed byte ranges that are multiples of three (this transfer used 786,432 bytes), base64-encode each range, then concatenate in file order. Check that each encoded range has exactly four characters per three bytes, rounding the number of three-byte groups up for the final range. Send the entire concatenated payload in one blob request per file. Only the returned SHA belongs in the transcript.
2. Use **Create tree** with the existing tree as the base. Include each path, Git mode, object type and verified blob SHA. Compare the result with `git write-tree` from the reviewed index.
3. Use **Create commit** with the branch head as parent and the new tree. Advance `architecture-v2` with **Update ref**, the expected old head and force disabled. If the head moved, fetch it and reconcile the change before publishing.

Fetch the remote branch into a separate checkout or object store. Confirm that the reported commit is reachable from the branch, then verify the committed blobs against the source-derived manifest:

```sh
git fetch origin architecture-v2
git merge-base --is-ancestor "$commit" FETCH_HEAD
python3 tools/asset_transfer.py "$manifest" --verify-commit "$commit"
```

Report the commit, counts, verification result and any remaining artistic acceptance. A later run with the same source and an already matching branch needs no new asset commit.
