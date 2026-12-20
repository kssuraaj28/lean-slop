#!/usr/bin/env -S uv run --script
# /// script
# requires-python = ">=3.10"
# dependencies = []
# ///
"""gen.py pre|post: writes `x.lean` from every `x.lean.meta` in this folder, for that run.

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
if run not in ("pre", "post"): raise SystemExit("usage: gen.py pre|post")
for meta in Path(__file__).parent.glob("*.lean.meta"):
    meta.with_suffix("").write_text(filter_meta(meta.read_text(), run, meta.name))
