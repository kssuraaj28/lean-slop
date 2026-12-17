import LeanExport.Basic
open Lean LeanExport

/-- TODO: inductive types. -/
def toDeclaration? : ConstantInfo → Option Declaration
  | .thmInfo v => some (.thmDecl v)
  | .defnInfo v => some (.defnDecl v)
  | _ => none

/-- `slop_exporter <olean> <names>`: exports the constants listed in `<names>`, one per line. Only
reads that one `.olean`, so anything it imports is left out of the export. -/
def main (args : List String) : IO Unit := do
  let [olean, names] := args | throw (.userError "usage: slop_exporter <olean> <names>")
  let (data, _) ← readModuleData olean
  let mut env := (← mkEmptyEnvironment).toKernelEnv
  for c in data.constants do
    let some decl := toDeclaration? c | continue
    -- No checking: the imports aren't there, and `slop` checks everything anyway.
    let .ok env' := env.addDeclWithoutChecking decl
      | throw (.userError s!"could not add {c.name}")
    env := env'
  -- --ignore-missing: skip what isn't in this `.olean`. That's names with no proof yet, and things
  -- the proofs use but the user already has, like `Nat.add_assoc`.
  dumpEnv (.ofKernelEnv env) ((← IO.FS.lines names).toList.map (·.toName)) ["--ignore-missing"]
