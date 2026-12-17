import LeanExport.Basic
open Lean LeanExport

/-- `slop_exporter <module>`: exports everything defined in that module, but not what it imports.
TODO: take several modules, for when the definitions are split over more than one file. -/
def main (args : List String) : IO Unit := do
  let [module] := args | throw (.userError "usage: slop_exporter <module>")
  let module := module.toName
  -- Look for `.olean` files in LEAN_PATH and Lean's own library. `importModules` fails without this.
  -- TODO: I don't really understand this.
  -- Is the module looked for in the cwd? Are its dependencies looked for in LEAN_PATH?
  -- We run this with LEAN_PATH=. What happens if we don't?
  initSearchPath (← findSysroot)
  -- Loads the module with its dependencies.
  let env ← importModules #[{ module }] {}
  let (data, _) ← readModuleData (← findOLean module)
  M.run env do
    initState env
    -- Pretend that the imports are already exported.
    let all : NameHashSet := env.constants.fold (fun s c _ => s.insert c) {}
    modify fun s => { s with visitedConstants := data.constNames.foldl (·.erase ·) all }
    dumpMetadata
    -- Dump every constant defined in the module.
    for c in data.constNames do
      dumpConstant c
