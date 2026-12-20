import Lake
open Lake DSL System

package «lean-slop»

lean_lib slop -- slop.lean

/-- The root project's export. Created empty if missing.
TODO: the name test_sol.export is hardcoded. -/
target slopExport : FilePath := do
  let file := (← getRootPackage).dir / "test_sol.export"
  unless ← file.pathExists do
    IO.FS.writeFile file ""
  -- Hashes the file: whatever needs this target is rebuilt when the contents change.
  -- No `return`: this is an action, and the last line of a `do` block runs it and returns its result.
  -- `return ← inputTextFile file` would do the same.
  inputTextFile file

-- No need to exclude test/: Lake only builds what is declared here.

lean_exe slop_exporter where
  srcDir := "ai_tools"
