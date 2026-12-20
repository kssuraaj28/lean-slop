#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

# Compile the solutions.
lake build solutions

# Export their proofs: slop_exporter <module>
mkdir -p ../.ai_slop_export
lake exe slop_exporter test_a_sol > ../.ai_slop_export/test_a.export
lake exe slop_exporter test_b_sol > ../.ai_slop_export/test_b.export

# Written by hand, not by an AI.
cp test_fake_export.json ../.ai_slop_export/test_fake_export.export
cp test_fake_export.json ../.ai_slop_export/test_header_none.export
cp test_fake_export.json ../.ai_slop_export/test_header_hash.export
