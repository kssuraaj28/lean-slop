import slop
import guards

slop_header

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

theorem add_comm' : ∀ m n : Nat, m + n = n + m := by
  slop

#print add_comm'
#print axioms add_comm'

theorem args (n : Nat) (h : n > 0) : n ≠ 0 := by
  slop

theorem implicit.{u} {α : Type u} (l : List α) : l ++ [] = l := by
  slop

theorem after_intro : ∀ p q : Prop, p ∧ q → q ∧ p := by
  intro p q h
  slop

theorem in_induction (n : Nat) : 0 + n = n := by
  induction n with
  | zero => rfl
  | succ k ih => slop

-- Both use the helper `zero_add'`
theorem two_slops (n : Nat) : 0 + n = n ∧ 0 + (0 + n) = n := by
  constructor
  · slop
  · slop

theorem with_let (n : Nat) : 0 < n + 1 := by
  let m := n + 1
  show 0 < m
  slop

-- Solutions that need `def`s
theorem pattern : ∀ p q : Prop, p ∧ q → q ∧ p := by
  slop

theorem cases_on : ∀ p q : Prop, p ∨ q → q ∨ p := by
  slop

theorem own_def : ∀ n : Nat, n + n = 2 * n := by
  slop

-- The solution gets `double` by importing this file
def double (n : Nat) : Nat := n + n

theorem double_succ (n : Nat) : double (n + 1) = double n + 2 := by
  slop

-- Unproved on purpose: not in test_a_sol.lean
/--
warning: slop: no theorem w.slop_da16bff1 in .ai_slop_export/test_a.export
---
warning: declaration uses `sorry`
-/
#guard_msgs in
theorem w : 2 + 2 = 4 := by
  slop

#print axioms w

def sumTo : Nat → Nat
    | 0 => 0
    | n + 1 => (n + 1) + sumTo n

theorem sumTo_formula (n : Nat) : 2 * sumTo n = n * (n + 1) := by
  slop

theorem n_not_succ: ∀ n, ¬ (n = n + 2) := by
  slop

-- An inductive type in this file
inductive Tree where
  | leaf
  | node (l r : Tree)

def Tree.mirror : Tree → Tree
  | leaf => leaf
  | node l r => node r.mirror l.mirror

theorem mirror_mirror (t : Tree) : t.mirror.mirror = t := by
  slop

-- The solution defines its own inductive type
theorem own_inductive (n : Nat) : n + n ≠ 1 := by
  slop

-- The solution defines its own structure
theorem own_structure : 2 + 1 = 3 := by
  slop

-- The solution proves a different statement under the right name
/--
warning: slop: wrong_statement.slop_54cb9ba8 in .ai_slop_export/test_a.export proves
  2 + 2 = 4
---
warning: declaration uses `sorry`
-/
#guard_post in
/--
warning: slop: no theorem wrong_statement.slop_54cb9ba8 in .ai_slop_export/test_a.export
---
warning: declaration uses `sorry`
-/
#guard_pre in
theorem wrong_statement : 1 + 1 = 2 := by
  slop

-- The solution uses an axiom it made up
/--
warning: slop: helper cheat is not a theorem, def or inductive type
---
warning: declaration uses `sorry`
-/
#guard_post in
/--
warning: slop: no theorem uses_axiom.slop_9de61f8 in .ai_slop_export/test_a.export
---
warning: declaration uses `sorry`
-/
#guard_pre in
theorem uses_axiom : 0 = 1 := by
  slop

-- The solution adds a wrong proof without the kernel checking it
/--
warning: slop: the proof of unchecked_proof.slop_9de61f8 is wrong, it proves
  True
---
warning: declaration uses `sorry`
-/
#guard_post in
/--
warning: slop: no theorem unchecked_proof.slop_9de61f8 in .ai_slop_export/test_a.export
---
warning: declaration uses `sorry`
-/
#guard_pre in
theorem unchecked_proof : 0 = 1 := by
  slop
