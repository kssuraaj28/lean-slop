import Lean
import LeanExport.Parse
open Lean Elab Tactic Meta

/-- Names of the helper theorems that `e` needs, directly or indirectly, but we don't have yet. -/
partial def findHelpers (exported : LeanExport.ExportedEnv) (e : Expr) (found : NameSet := {}) :
    TacticM NameSet := do
  let mut found := found
  for c in e.getUsedConstants do
    if (← getEnv).contains c || found.contains c then continue
    let some (.thmInfo helper) := exported.constMap[c]?
      | throwError "slop: helper {c} is not a theorem"
    found ← findHelpers exported helper.type (found.insert c)
    found ← findHelpers exported helper.value found
  return found

/-- Closes the goal with its proof from `test_sol.export`. In a theorem `x`, the proof is the theorem
named `x.slop_<hash of the goal>`. -/
elab "slop" : tactic => do
  let some name ← Term.getDeclName? | throwError "slop: not inside a declaration"
  let goal ← getMainTarget
  let hash := String.ofList (Nat.toDigits 16 goal.hash.toNat)
  let solName := name.str s!"slop_{hash}"
  -- Read the export file back into Lean declarations.
  -- Look next to the file that uses `slop`, wherever Lean is run from.
  let folder := (System.FilePath.mk (← getFileName)).parent.getD "."
  let handle ← IO.FS.Handle.mk (folder / "test_sol.export") .read
  let exported ← LeanExport.parseStream (.ofHandle handle)
  let some (.thmInfo sol) := exported.constMap[solName]?
    | throwError "slop: no theorem {solName} in test_sol.export"
  -- The solution must prove exactly our goal.
  unless ← isDefEq sol.type goal do
    throwError "slop: {solName} in test_sol.export proves{indentExpr sol.type}"
  let helpers ← findHelpers exported sol.value
  -- `helper` becomes `x._slop.helper`: we may only add names that start with `x`, and the
  -- underscore makes Lean treat the name as internal.
  let newName (c : Name) : Name := name ++ `_slop ++ c
  let rename (e : Expr) : Expr := e.replace fun
    | .const c us => if helpers.contains c then some (.const (newName c) us) else none
    | _ => none
  -- The export lists dependencies first, so we add the helpers in that order.
  -- NOTE: additions are not cleaned up on failure. If the kernel rejects a helper, `slop` fails,
  -- but that helper (and any added before it) stays visible in the rest of the file.
  for c in exported.constOrder do
    if helpers.contains c then
      let some (.thmInfo h) := exported.constMap[c]? | unreachable!
      -- With async off, `addDecl` waits for the kernel and fails here if it rejects the helper.
      withOptions (Elab.async.set · false) do
        addDecl <| .thmDecl {
          name := newName c, levelParams := h.levelParams
          type := rename h.type, value := rename h.value }
  closeMainGoal `slop (rename sol.value)
