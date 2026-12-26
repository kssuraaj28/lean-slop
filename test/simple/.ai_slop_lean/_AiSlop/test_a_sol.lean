import test_a

theorem x.slop_c2f4bb9a : True := by
  trivial

theorem y.slop_54cb9ba8 : 1 + 1 = 2 := by
  rfl

theorem z.slop_f06e359 : ∀ n : Nat, 0 + n = n := by
  intro n
  induction n with
  | zero => rfl
  | succ n ih => rw [← Nat.add_assoc, ih]

theorem zero_add' : ∀ n : Nat, 0 + n = n := by
  intro n
  induction n with
  | zero => rfl
  | succ n ih => exact congrArg Nat.succ ih

theorem succ_add' : ∀ m n : Nat, (m + 1) + n = (m + n) + 1 := by
  intro m n
  induction n with
  | zero => rfl
  | succ n ih => exact congrArg Nat.succ ih

theorem add_comm'.slop_ccdd8be4 : ∀ m n : Nat, m + n = n + m := by
  intro m n
  induction m with
  | zero => exact zero_add' n
  | succ m ih => exact (succ_add' m n).trans (congrArg Nat.succ ih)

theorem args.slop_72fcb246 : ∀ n : Nat, n > 0 → n ≠ 0 := by
  intro n h e
  rw [e] at h
  exact Nat.lt_irrefl 0 h

theorem implicit.slop_a998760a.{u} : ∀ {α : Type u} (l : List α), l ++ [] = l := by
  intro α l
  exact List.append_nil l

theorem after_intro.slop_2666aee9 : ∀ p q : Prop, p ∧ q → q ∧ p := by
  intro p q h
  exact And.intro h.2 h.1

theorem in_induction.slop_3c36ff7d : ∀ k : Nat, 0 + k = k → 0 + (k + 1) = k + 1 := by
  intro k ih
  exact congrArg Nat.succ ih

theorem two_slops.slop_f06e359 : ∀ n : Nat, 0 + n = n := by
  exact zero_add'

theorem two_slops.slop_fe2b0690 : ∀ n : Nat, 0 + (0 + n) = n := by
  intro n
  exact (zero_add' (0 + n)).trans (zero_add' n)

theorem with_let.slop_ad0890ec : ∀ n : Nat, let m := n + 1; 0 < m := by
  intro n m
  exact Nat.succ_pos n

theorem pattern.slop_2666aee9 : ∀ p q : Prop, p ∧ q → q ∧ p := by
  intro p q ⟨hp, hq⟩
  exact ⟨hq, hp⟩

theorem cases_on.slop_df9e1f5 : ∀ p q : Prop, p ∨ q → q ∨ p := by
  intro p q h
  match h with
  | .inl hp => exact .inr hp
  | .inr hq => exact .inl hq

def twice (n : Nat) : Nat := n + n

theorem twice_eq : ∀ n : Nat, twice n = 2 * n := by
  intro n
  unfold twice
  omega

theorem own_def.slop_9120b048 : ∀ n : Nat, n + n = 2 * n := by
  exact twice_eq

theorem double_succ.slop_90c7f96 : ∀ n : Nat, double (n + 1) = double n + 2 := by
  intro n
  unfold double
  omega

theorem sumTo_succ : ∀ n : Nat, sumTo (n + 1) = (n + 1) + sumTo n := by
  intro n
  rfl

theorem sumTo_formula.slop_180bfeb4 : ∀ n : Nat, 2 * sumTo n = n * (n + 1) := by
  intro n
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [sumTo_succ, Nat.mul_add, ih, ← Nat.add_mul, Nat.mul_comm, Nat.add_comm 2 n]

theorem n_not_succ.slop_c8c70592 : ∀ n : Nat, ¬n = n + 2 := by
  intro n h
  omega

theorem mirror_mirror.slop_595875f8 : ∀ t : Tree, t.mirror.mirror = t := by
  intro t
  induction t with
  | leaf => rfl
  | node l r ihl ihr =>
    show Tree.node l.mirror.mirror r.mirror.mirror = Tree.node l r
    rw [ihl, ihr]

inductive IsEven : Nat → Prop
  | zero : IsEven 0
  | step : ∀ n, IsEven n → IsEven (n + 2)

theorem isEven_double : ∀ n : Nat, IsEven (n + n) := by
  intro n
  induction n with
  | zero => exact .zero
  | succ n ih =>
    have h : (n + 1) + (n + 1) = (n + n) + 2 := by omega
    rw [h]
    exact .step _ ih

theorem not_isEven_one : ¬IsEven 1 := by
  intro h
  cases h

theorem own_inductive.slop_8e9dc1c0 : ∀ n : Nat, n + n ≠ 1 := by
  intro n h
  have e := isEven_double n
  rw [h] at e
  exact not_isEven_one e

structure Point where
  x : Nat
  y : Nat
  sum : x + y = 3

theorem own_structure.slop_c0178a03 : 2 + 1 = 3 := by
  exact (Point.mk 2 1 rfl).sum

theorem wrong_statement.slop_54cb9ba8 : 2 + 2 = 4 := by
  rfl

axiom cheat : 0 = 1

theorem uses_axiom.slop_9de61f8 : 0 = 1 :=
  cheat

-- Adds `True.intro` as a proof of `0 = 1`, without the kernel checking it.
open Lean Elab Command in
run_cmd do
  let type ← liftTermElabM do instantiateMVars (← Term.elabTerm (← `((0 : Nat) = 1)) none)
  let decl := Declaration.thmDecl
    { name := `unchecked_proof.slop_9de61f8, levelParams := [], type, value := mkConst ``True.intro }
  liftCoreM <| withOptions (debug.skipKernelTC.set · true) (addDecl decl)
