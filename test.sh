#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

# Compile test.lean, then print the export of `foo`.
lean -o yaaaa.olean test.lean
# leanexport only looks at  LEAN_PATH
# initSearchPath behavior
# When you do lake + env, you don't need to pass in this option
LEAN_PATH=. elan run stable leanexport yaaaa -- foo # modules -- constants
