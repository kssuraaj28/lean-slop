#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

# Compile the solution, then export its proofs.
lean -o test_sol.olean test_sol.lean
# leanexport only looks at  LEAN_PATH
# initSearchPath behavior
# When you do lake + env, you don't need to pass in this option
LEAN_PATH=. elan run stable leanexport test_sol -- x y z "add_comm'" > test_sol.export # modules -- constants

# Compile the tactic, so that test.lean can import it.
lean -o slop.olean slop.lean

# Check the user's file, where `slop` reads the exported proof.
LEAN_PATH=. lean test.lean
