# Running leanexport
- `elan which leanexport`
- `elan run stable leanexport`, or any other toolchain
# LEAN_PATH
- For multiple files, export LEAN_PATH='.' is a good place to start
# Lake, lean
- lean x.lean only typechecks
- lean x.lean -o ... is what compiles
- lake env <cmd exec> is like env <cmd exec>. It sets the lakefile appropriately
