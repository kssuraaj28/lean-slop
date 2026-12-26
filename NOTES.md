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
- `lean --run` will run lean things with main by interpretation. 
To compile and run, use `lean -c` and `leanc`
- There's also `olean` files, which only exist for importing. It's like a rocq .vo file. The `importModules` library is useful for inspection. (built on readModuleData)
- When compiling a file to an olean, does it 'run'? In C, when I compile something into a .o, it doesn't 'run'. It depends apparently. You can have code that runs during compile time, but not import time, and vice versa. Editors are always compiling
- `--run` is another thing.
- I'm just going to call `lean`ing  your file (instead of compile / run). And I don't care about the c target.
- There's a debug.skipKernelTC thing too which lets you have a proof term of 'false'
- `leanchecker` can run olean files as well as json exports. Also, leanchecker will not run the initialize things like when you import the module
- In `lake`, there are two ways to build dependencies: (1) `import` lines in lean files, and (2) `needs` lines in the lakefile
- TODO learn how `targets` work in `lakefile.lean`
- TODO I really don't know how initSearchPath works
  + Is the module looked for in the cwd? Are its dependencies looked for in LEAN_PATH?
  + We run this with LEAN_PATH=. What happens if we don't?
- Why does the lean version have to be in a separate file?
    + Also, seems like really a promise (version which the authors tested)

# Modules, libraries and packages
- A .lean file is a module
- A collection of modules is a library (lean_lib)
- A package is a collection of libraries and executables (described by one lakefile)

# initialize
- When you have an initialize in a module (a lean file) A, it's never run when leaning A. It's run when another module imports it
    - Can you write arbitrary garbage which will not even be typechecked?
- EnvExtension - What are these? TODO

# Tricks
#eval IO.currentDir
#eval Lean.getMainModule
