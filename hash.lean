import slop_paths
open Slop.Internal

/-- `hash <file.export>`: prints the hash `slop_header` expects for that export. -/
def main (args : List String) : IO Unit := do
  let [file] := args | throw (.userError "usage: hash <file.export>")
  IO.println (exportHash (← IO.FS.readFile file))
