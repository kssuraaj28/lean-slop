import LeanExport.Basic
open Lean LeanExport

/-- `slop_exporter <module> <file>`: like `leanexport --ignore-missing <module> -- <constants>`, with
one constant per line in `file`. -/
def main (args : List String) : IO Unit := do
  let [module, file] := args | throw (.userError "usage: slop_exporter <module> <file>")
  let constants := (← IO.FS.lines file).toList
  initSearchPath (← findSysroot)
  let env ← importModules #[{ module := module.toName }] {}
  -- TODO: is --ignore-missing what we want?
  dumpEnv env (constants.map (·.toName)) ["--ignore-missing"]
