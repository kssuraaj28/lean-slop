#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

# Compile the tactic, so that test.lean can import it.
# `-d ..` tells Lake that the project (the lakefile) is one folder up. We stay in test/.
lake -d .. build slop

# 1st run: `slop` writes the names it needs to .slop.all_names.
# The solution imports test.olean.
lake -d .. env lean -o test.olean test.lean > /dev/null

# Compile the solution, then export its proofs.
LEAN_PATH=. lake -d .. env lean -o test_sol.olean test_sol.lean
# leanexport only looks at  LEAN_PATH
# initSearchPath behavior
# When you do lake + env, you don't need to pass in this option
# --ignore-missing: some names may not have a proof yet
# TODO: is this what we want?
LEAN_PATH=. lake -d .. env elan run stable leanexport --ignore-missing test_sol -- $(cat .slop.all_names) > test_sol.export # modules -- constants

# 2nd run: `slop` reads the exported proofs.
# Not `lake build test`: Lake would skip it if only the export changed.
lake -d .. env lean test.lean

# Only `w` should be missing.
cat .slop.missing
