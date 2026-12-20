#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

# 1st run: builds the tactic too.
lake build test > /dev/null

# Compile the solution.
lake env lean -o test_sol.olean test_sol.lean

# Export its proofs: slop_exporter <module>
# LEAN_PATH=.: to find test_sol.olean.
LEAN_PATH=. lake exe slop_exporter test_sol > test_sol.export

# 2nd run: `slop` reads the proofs.
# Not `lake build`: it wouldn't notice that the export changed.
lake env lean test.lean

# Only `w` should be missing.
cat .slop.missing
