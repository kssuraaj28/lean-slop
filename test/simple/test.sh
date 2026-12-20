#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

# slop needs an export to exist.
mkdir -p .ai_slop_export
touch .ai_slop_export/test_a.export .ai_slop_export/test_b.export .ai_slop_export/test_fake_export.export

# 1st run: builds the tactic too.
lake build test > /dev/null

# The AI's side: compile the solution and export it.
./.ai_slop_lean/export.sh

# 2nd run: `slop` reads the proofs.
# Not `lake build`: it wouldn't notice that the export changed.
lake env lean test_a.lean
lake env lean test_b.lean
lake env lean test_fake_export.lean
