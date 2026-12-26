import LeanExport.Basic
open Lean LeanExport

/-- `slop_exporter <module>`, from a project's folder: exports everything defined in that module
and in the project's other modules it imports, but nothing from other projects.
I don't know how this works: it was written by AI. -/
def main (args : List String) : IO Unit := do
  let [module] := args | throw (.userError "usage: slop_exporter <module>")
  let module := module.toName
  -- Look for the module and its imports in LEAN_PATH, which `lake exe` sets, and Lean's own library.
  initSearchPath (← findSysroot)
  -- Loads the module with its dependencies.
  let env ← importModules #[{ module }] {}
  -- This project's own modules: their `.olean` files are in its build folder.
  let build := ((← IO.currentDir) / ".lake" / "build" / "lib" / "lean").toString ++ "/"
  unless (← findOLean module).toString.startsWith build do
    throw (.userError s!"{module} is not built in {build}, only modules of this project can be exported")
  let mut own : Array Name := #[]
  for (m, data) in env.header.moduleNames.zip env.header.moduleData do
    if (← findOLean m).toString.startsWith build then own := own ++ data.constNames
  M.run env do
    initState env
    -- Pretend that everything else is already exported.
    let all : NameHashSet := env.constants.fold (fun s c _ => s.insert c) {}
    modify fun s => { s with visitedConstants := own.foldl (·.erase ·) all }
    dumpMetadata
    -- Dump every constant defined in this project's modules.
    for c in own do
      dumpConstant c
