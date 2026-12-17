import LeanExport.Basic
open Lean LeanExport

/-- TODO: inductive types. -/
def toDeclaration? : ConstantInfo → Option Declaration
  | .thmInfo v => some (.thmDecl v)
  | .defnInfo v => some (.defnDecl v)
  | _ => none

/-- `slop_exporter <olean>`: exports everything defined in that `.olean`, but not what it imports. -/
def main (args : List String) : IO Unit := do
  let [olean] := args | throw (.userError "usage: slop_exporter <olean>")
  let (data, _) ← readModuleData olean
  let mut env := (← mkEmptyEnvironment).toKernelEnv
  for c in data.constants do
    let some decl := toDeclaration? c | continue
    -- No checking: the imports aren't there, and `slop` checks everything anyway.
    let .ok env' := env.addDeclWithoutChecking decl
      | throw (.userError s!"could not add {c.name}")
    env := env'
  -- --ignore-missing: the proofs use things from imports, which aren't here.
  dumpEnv (.ofKernelEnv env) none ["--ignore-missing"]
