import Lean
open Lean Elab Tactic


#check `whatever

/-- Only adds a constant of type `True`, with a fresh name. -/
elab "baby_slop" : tactic => do -- Going to assume that this is how tactics are written
  let name ← mkAuxDeclName `helper
  addDecl <| .thmDecl { -- <| is function call. Like $ in haskell
    name, levelParams := [], type := mkConst ``True, value := mkConst ``True.intro }


theorem foo : True := by
  baby_slop
  trivial

#check foo.helper_1_1

/-- Only adds a constant, whose name doesn't start with the theorem's name. -/
elab "baby_slop_fresh" : tactic => do
  let name := `fresh
  addDecl <| .thmDecl {
    name, levelParams := [], type := mkConst ``True, value := mkConst ``True.intro }

theorem bar : True := by
  -- error: cannot add declaration fresh to environment as it is restricted to the prefix bar
  -- baby_slop_fresh
  trivial
