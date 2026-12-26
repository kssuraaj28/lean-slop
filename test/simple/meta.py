#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.10"
# dependencies = []
# ///
"""meta.py pre|post: writes `x.lean` from every `x.lean.meta` in this folder and its subfolders, for that run.
Fails if an `x.lean` already exists.
meta.py clean: deletes every `x.lean` that has an `x.lean.meta`.

Lines between `--#pre-start` and `--#pre-end` only go into the pre run's files,
lines between `--#post-start` and `--#post-end` only into the post run's.

TODO: port to Lean, so the tests need nothing but elan?
"""
import sys
from pathlib import Path

def filter_meta(text: str, run: str, name: str) -> str:
    out, mode = [], None
    for number, line in enumerate(text.splitlines(keepends=True), 1):
        marker = line.strip()
        if marker in ("--#pre-start", "--#post-start"):
            if mode: raise SystemExit(f"{name}:{number}: {marker} inside --#{mode}-start")
            mode = marker[3:-6]
        elif marker in ("--#pre-end", "--#post-end"):
            if marker[3:-4] != mode: raise SystemExit(f"{name}:{number}: {marker} without --#{marker[3:-4]}-start")
            mode = None
        elif mode in (None, run):
            out.append(line)
    if mode: raise SystemExit(f"{name}: --#{mode}-start without --#{mode}-end")
    # Makes every file differ between the runs, so Lake rebuilds all of them.
    out.append(f"-- Generated from {name} for the {run} run.\n")
    return "".join(out)

[_, run] = sys.argv
if run not in ("pre", "post", "clean"): raise SystemExit("usage: meta.py pre|post|clean")
here = Path(__file__).parent
# Skips hidden folders, like .lake.
metas = [m for m in here.rglob("*.lean.meta") if not any(p.startswith(".") for p in m.relative_to(here).parts)]
if run == "clean":
    for meta in metas:
        meta.with_suffix("").unlink(missing_ok=True)
    sys.exit()
for meta in metas:
    if meta.with_suffix("").exists(): raise SystemExit(f"{meta.with_suffix('').relative_to(here)} exists, run meta.py clean")
for meta in metas:
    meta.with_suffix("").write_text(filter_meta(meta.read_text(), run, str(meta.relative_to(here))))
