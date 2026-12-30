import Slop.Paths
open Lean System Slop.Internal

/-- `slop_export_path <file.lean>`, from the project root: prints where that file's export goes. -/
def main (args : List String) : IO Unit := do
  let [file] := args | throw (.userError "usage: slop_export_path <file.lean>")
  let some stem := file.dropSuffix? ".lean" | throw (.userError s!"{file}: not a .lean file")
  let module := (FilePath.mk stem.toString).components.foldl Name.str .anonymous
  IO.println (exportPath module)
