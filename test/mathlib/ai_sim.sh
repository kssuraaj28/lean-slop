#!/usr/bin/env bash
# Runs the tests by simulating an AI that drives the whole slop flow, with Mathlib.
set -e
cd "$(dirname "$0")"

# Test setup: the 1st run's guards.
../meta.py pre
rm -rf .ai_slop_export

# What follows simulates the AI.

# 1. Build the user's project. Every `slop` warns with the theorem it needs.
lake build test

# 2. Write the proofs in .ai_slop_lean (here: already written), and build them.
(cd .ai_slop_lean && lake build solutions)

# 3. Export the proofs: `.ai_slop_export/Foo.export` for the user's `Foo.lean`.
mkdir -p .ai_slop_export
(cd .ai_slop_lean && lake exe slop_exporter _AiSlop.uses_mathlib_sol) > .ai_slop_export/uses_mathlib.export
(cd .ai_slop_lean && lake exe slop_exporter _AiSlop.no_mathlib_sol) > .ai_slop_export/no_mathlib.export

# 4. Put the exports' hashes in the user's headers.
# Test only: switches guard files.
../meta.py clean
../meta.py post
for file in uses_mathlib.lean no_mathlib.lean; do
  hash=$(lake exe hash "$(lake exe slop_export_path $file)")
  perl -pi -e "s/^slop_header none\$/slop_header \"$hash\"/" $file
done

# 5. Build again: slop checks every proof.
lake build test

# Clean up. Only reached if everything passed.
../meta.py clean
rm -rf .ai_slop_export
