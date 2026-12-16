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
- is an option apparently. IO monad cannot access it

# initialize  vs addImportedFn
- A way to have singletons in modules
- You can have flags, etc.
- You could also have seveal init statements per module

# Other
- Lean is multithreaded wow. We use locks to write to requirements file
- If there's an error in a file, lean changes it to sorry and continues
- lean has a global list of names. import a import b where a and b both define the same 
name fails. and apparently this is impossible to fix.
- When you do open, you have an alias, and clashing is milder for these short names. Use `` to get the real name

# Tricks
#eval IO.currentDir
