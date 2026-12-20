#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

# slop needs an export to exist.
touch test_sol.export

# 1st run: builds the tactic too.
lake build test > /dev/null

# The AI's side: compile the solution and export it.
./.ai_slop_lean/export.sh

# 2nd run: `slop` reads the proofs.
# Not `lake build`: it wouldn't notice that the export changed.
lake env lean test.lean

# Only `w` should be missing.
cat .slop.missing
