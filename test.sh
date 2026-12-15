#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

# Compile the solution, then export its proof of `x`.
lean -o test_sol.olean test_sol.lean
# leanexport only looks at  LEAN_PATH
# initSearchPath behavior
# When you do lake + env, you don't need to pass in this option
LEAN_PATH=. elan run stable leanexport test_sol -- x > test_sol.export # modules -- constants

# Check the user's file, where `slop` reads the exported proof.
lean test.lean
