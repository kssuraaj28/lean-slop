#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

# 1st run: builds the tactic too.
lake build test > /dev/null

# The AI's side: compile the solution and export it.
./.ai_slop_lean/export.sh

# 2nd run: `slop` reads the proofs.
lake build test

# Only `w` should be missing.
cat .slop.missing
