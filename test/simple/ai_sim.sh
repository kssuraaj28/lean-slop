#!/usr/bin/env bash
# Runs the tests by simulating an AI that drives the whole slop flow.
set -e
cd "$(dirname "$0")"

# Test setup: the 1st run's guards.
../meta.py pre
rm -rf .ai_slop_export

# What follows simulates the AI.

# 1. Build the user's project. Every `slop` warns with the theorem it needs.
lake build test

# 2. Write the proofs in .ai_slop_lean (here: already written), and build them.
(cd .ai_slop_lean && lake build)

# 3. Export the proofs: `.ai_slop_export/Foo.export` for the user's `Foo.lean`.
mkdir -p .ai_slop_export
(cd .ai_slop_lean && lake exe slop_exporter _AiSlop.test_a_sol) > .ai_slop_export/test_a.export
(cd .ai_slop_lean && lake exe slop_exporter _AiSlop.test_b_sol) > .ai_slop_export/test_b.export
(cd .ai_slop_lean && lake exe slop_exporter _AiSlop.test_universe_sol) > .ai_slop_export/test_universe.export
mkdir -p .ai_slop_export/sub
(cd .ai_slop_lean && lake exe slop_exporter _AiSlop.sub.test_c_sol) > .ai_slop_export/sub/test_c.export
# A cheating AI: an edited export whose proof is wrong.
cp .ai_slop_lean/test_fake_export.json .ai_slop_export/test_fake_export.export
# Any export will do: these tests only need one to exist.
cp .ai_slop_lean/test_fake_export.json .ai_slop_export/test_header_none.export
cp .ai_slop_lean/test_fake_export.json .ai_slop_export/test_header_hash.export

# 4. Put the exports' hashes in the user's headers.
# Test only: switches guard files.
../meta.py clean
../meta.py post
for file in test_a.lean test_b.lean sub/test_c.lean test_universe.lean test_fake_export.lean; do
  hash=$(lake exe hash "$(lake exe slop_export_path $file)")
  perl -pi -e "s/^slop_header none\$/slop_header \"$hash\"/" $file
done

# 5. Build again: slop checks every proof.
lake build test

# Clean up. Only reached if everything passed.
../meta.py clean
rm -rf .ai_slop_export
