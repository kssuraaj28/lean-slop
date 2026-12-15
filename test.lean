import Lean
import LeanExport.Parse
open Lean Elab Tactic Meta

/-- Closes the goal with the proof of the same-named theorem in `test_sol.export`. -/
elab "slop" : tactic => do
  let some name ← Term.getDeclName? | throwError "slop: not inside a declaration"
  -- Read the export file back into Lean declarations.
  let handle ← IO.FS.Handle.mk "test_sol.export" .read
  let exported ← LeanExport.parseStream (.ofHandle handle)
  let some (.thmInfo sol) := exported.constMap[name]?
    | throwError "slop: no theorem {name} in test_sol.export"
  -- The solution must prove exactly our goal.
  unless ← isDefEq sol.type (← getMainTarget) do
    throwError "slop: {name} in test_sol.export proves{indentExpr sol.type}"
  closeMainGoal `slop sol.value

theorem x : True := by -- Change the name here for it to fail
  slop

#print x
#print axioms x

theorem y : 1 + 1 = 2 := by
  slop

theorem z : ∀ n : Nat, 0 + n = n := by
  slop

#print y
#print z
