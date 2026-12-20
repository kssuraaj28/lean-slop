#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

# The user's files before the AI has run.
python3 gen.py pre

# slop needs an export to exist. Empty ones, for the 1st run.
rm -rf .ai_slop_export
mkdir .ai_slop_export
touch .ai_slop_export/test_a.export .ai_slop_export/test_b.export .ai_slop_export/test_fake_export.export

# 1st run: builds the tactic too.
lake build test

# The AI's side: compile the solutions and export them.
./.ai_slop_lean/export.sh

# The user's files after the AI has run, and the 2nd run.
python3 gen.py post
lake build test

# Clean up. Only reached if everything passed.
rm -rf .ai_slop_export *.lean
