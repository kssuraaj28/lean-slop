import Lake
open Lake DSL

package «lean-slop»

lean_lib slop -- slop.lean

-- No need to exclude test/: Lake only builds what is declared here.

lean_exe slop_exporter where
  srcDir := "ai_tools"
