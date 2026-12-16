#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

# Where things are found:
#   slop.olean                    `lake env`, which sets LEAN_PATH to what Lake built
#   test.olean, test_sol.olean    LEAN_PATH=., since Lake doesn't build these
# `-d ..`: the lakefile is one folder up.

# Build the tactic.
lake -d .. build slop

# 1st run: `slop` writes .slop.all_names, and we save test.olean for the solution to import.
lake -d .. env lean -o test.olean test.lean > /dev/null

# Compile the solution.
LEAN_PATH=. lake -d .. env lean -o test_sol.olean test_sol.lean

# Export its proofs: leanexport <modules> -- <constants>
# --ignore-missing: some names may not have a proof yet. TODO: is this what we want?
LEAN_PATH=. lake -d .. env elan run stable leanexport --ignore-missing test_sol -- $(cat .slop.all_names) > test_sol.export

# 2nd run: `slop` reads the proofs.
# Not `lake build`: it wouldn't notice that the export changed.
lake -d .. env lean test.lean

# Only `w` should be missing.
cat .slop.missing
