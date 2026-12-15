import Lean
open Lean Elab Tactic


#check `whatever

open Nat in 
#check ``succ -- Sugar for existing constant names. Can be implemented in userspace

open Nat in 
#check `succ

/-- Only adds a constant of type `True`, with a fresh name. -/
elab "baby_slop" : tactic => do -- Going to assume that this is how tactics are written
  let name ← mkAuxDeclName `helper
  addDecl <| .thmDecl { -- <| is function call. Like $ in haskell
    name, levelParams := [], type := mkConst ``True, value := mkConst ``True.intro }


theorem foo : True := by
  baby_slop
  trivial

#check foo.helper_1_1
