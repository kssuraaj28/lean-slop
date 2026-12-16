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
