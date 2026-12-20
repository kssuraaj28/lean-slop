#!/usr/bin/env bash
set -e
cd "$(dirname "$0")"

# Compile the solution.
lake -d .. env lean -o test_sol.olean test_sol.lean

# Export its proofs: slop_exporter <module>
LEAN_PATH=. lake -d .. exe slop_exporter test_sol > ../test_sol.export
