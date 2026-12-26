/-- How an AI should supply `slop` proofs, in markdown. -/
def instructions : String := r#"# Supplying `slop` proofs

The user writes `by slop` where they want you to supply a proof.
`slop` never runs an AI: it reads your proofs from an export file and the kernel checks them.
Run every command below from the root of the user's project.

## 1. Find what is needed

Run `lake build`. Every `slop` without a proof warns, for example:

```
warning: slop: no export, see slop_header
needed: theorem w.slop_da16bff1 : 2 + 2 = 4
```

The `needed:` line is your task: a theorem with exactly that name and statement.
The first line says why the current proof, if any, was rejected.

## 2. Write the proofs

Your proofs go in `.ai_slop_lean/`, a Lake project of its own that requires the user's project.
Create it if it doesn't exist, with a copy of the user's `lean-toolchain` and this lakefile:

```toml
# .ai_slop_lean/lakefile.toml
name = "ai"
# Use the user's packages, so Mathlib isn't downloaded again.
packagesDir = "../.lake/packages"
# So that `lake build` builds the solutions.
defaultTargets = ["solutions"]

[[require]]
name = "<the name in the user's lakefile>"
path = ".."

[[lean_lib]]
name = "solutions"
# One entry per file.
roots = ["_AiSlop.Foo_sol", "_AiSlop.Foo.Bar_sol"]
```

Write one solution file per user file, for example `.ai_slop_lean/_AiSlop/Foo_sol.lean` for `Foo.lean`,
and `.ai_slop_lean/_AiSlop/Foo/Bar_sol.lean` for `Foo/Bar.lean`.
A file's module name is its path in `.ai_slop_lean`, with dots: `_AiSlop.Foo.Bar_sol`.
It imports the user's file and proves the needed theorems:

```lean
import Foo

theorem w.slop_da16bff1 : 2 + 2 = 4 := by
  decide
```

Then build: `(cd .ai_slop_lean && lake build)`.

Rules:
- Use the name and the statement from the `needed:` line exactly, including universe
  parameters after the name, like `foo.slop_8302d130.{u}`.
- Your own definitions and lemmas are fine, in the solution file or in other files
  of `.ai_slop_lean`. Add those files to `roots`.
- Put all your files under `.ai_slop_lean/_AiSlop/`. A folder name that the user's
  project also has at its top level makes modules impossible to find.
- From other projects, only use what the user's file already imports.
  Adding an import the user's file lacks will not work.
- No `sorry` and no axioms.
- Never edit the user's files, except their `slop_header` line (step 4).

## 3. Export the proofs

Do steps 3 and 4 for every user file that has a solution. For `Foo.lean`:

```bash
file=$(lake exe slop_export_path Foo.lean)
mkdir -p "$(dirname "$file")"
(cd .ai_slop_lean && lake exe slop_exporter _AiSlop.Foo_sol) > "$file"
```

`slop_exporter` exports the solution module and every file of `.ai_slop_lean` it imports.
`slop_export_path` takes the user's file as seen from the project root. For `Foo/Bar.lean`,
use `lake exe slop_export_path Foo/Bar.lean` and `lake exe slop_exporter _AiSlop.Foo.Bar_sol`.

## 4. Set the header

Each user file has a `slop_header` line near the top. Print the export's hash:

```bash
lake exe hash "$(lake exe slop_export_path Foo.lean)"
```

and set the line to `slop_header "<hash>"`, replacing `none` or an old hash.
Do this again after every new export: a wrong hash is an error.

## 5. Check

Run `lake build` again. `slop` checks every proof with the kernel.
Any `slop` warning left says what was wrong and what is still needed: go back to step 2.

## Git

If the user's project uses git, these belong in it: `.ai_slop_export/`, and in `.ai_slop_lean/`
the lakefile, `lean-toolchain`, `lake-manifest.json` and `_AiSlop/`.
`.ai_slop_lean/.lake` is build output: make sure git ignores it.
"#

/-- `print_ai_instructions`: prints how an AI should supply `slop` proofs. -/
def main : IO Unit := IO.print instructions
