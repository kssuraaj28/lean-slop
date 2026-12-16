#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

# Compile the solution, then export its proofs.
lean -o test_sol.olean test_sol.lean
# leanexport only looks at  LEAN_PATH
# initSearchPath behavior
# When you do lake + env, you don't need to pass in this option
LEAN_PATH=. elan run stable leanexport test_sol -- x.slop_c2f4bb9a y.slop_54cb9ba8 z.slop_f06e359 "add_comm'.slop_ccdd8be4" > test_sol.export # modules -- constants

# Compile the tactic, so that test.lean can import it.
# `-d ..` tells Lake that the project (the lakefile) is one folder up. We stay in test/.
lake -d .. build slop

# Check the user's file, where `slop` reads the exported proof.
# Not `lake build test`: Lake would skip it if only the export changed.
lake -d .. env lean test.lean

# Only `w` should be missing.
cat .slop.missing
