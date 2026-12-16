# Running leanexport
- `elan which leanexport`
- `elan run stable leanexport`, or any other toolchain
# LEAN_PATH
- For multiple files, export LEAN_PATH='.' is a good place to start
# Lake, lean
- lean x.lean only typechecks
- lean x.lean -o ... is what compiles
- lake env <cmd exec> is like env <cmd exec>. It sets the lakefile appropriately
- lakefile is like the pyproject.toml file. manifest is like the lockfile. Except for some edge case about python version
- Apparently, you cannot support a range of lean versions

# Elab.inserver
- Are you running in language server or in compiler TODO
- Also, the re-run behavior in editor TODO

# Tricks
#eval IO.currentDir
