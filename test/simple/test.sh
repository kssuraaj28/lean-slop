#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

# The user's files before the AI has run.
./gen.py pre

# No exports in the 1st run.
rm -rf .ai_slop_export

# 1st run: builds the tactic too.
lake build test

# The AI's side: compile the solutions and export them.
./.ai_slop_lean/export.sh

# The user's files after the AI has run, with the exports' hashes in their headers. Then the 2nd run.
./gen.py post
lake exe slop_stamp test_a.lean test_b.lean test_fake_export.lean
lake build test

# Clean up. Only reached if everything passed.
rm -rf .ai_slop_export *.lean
