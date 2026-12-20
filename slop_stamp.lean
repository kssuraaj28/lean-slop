import slop_paths
open Lean System Slop.Internal

/-- `slop_stamp <file.lean>...`, from the project root: sets each file's `slop_header` line
to the hash of its export, or to `none` if it has none.
A hack to ensure file modification: a new export changes the file, so Lake rebuilds it. -/
def main (args : List String) : IO Unit := do
  if args.isEmpty then throw (.userError "usage: slop_stamp <file.lean>...")
  for file in args do
    let some stem := file.dropSuffix? ".lean" | throw (.userError s!"{file}: not a .lean file")
    let module := (FilePath.mk stem.toString).components.foldl Name.str .anonymous
    let path := exportPath module
    let value ← if ← path.pathExists then pure s!"\"{exportHash (← IO.FS.readFile path)}\"" else pure "none"
    let lines := (← IO.FS.readFile file).splitOn "\n"
    let isHeader (line : String) := line == "slop_header" || line.startsWith "slop_header "
    let count := (lines.filter isHeader).length
    unless count == 1 do throw (.userError s!"{file}: {count} slop_header lines, expected 1")
    let lines := lines.map fun line => if isHeader line then s!"slop_header {value}" else line
    IO.FS.writeFile file ("\n".intercalate lines)
