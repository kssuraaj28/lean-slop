theorem x : True := by
  trivial

theorem y : 1 + 1 = 2 := by
  rfl

theorem z : ∀ n : Nat, 0 + n = n := by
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

theorem add_comm' : ∀ m n : Nat, m + n = n + m := by
  intro m n
  induction m with
  | zero => exact zero_add' n
  | succ m ih => exact (succ_add' m n).trans (congrArg Nat.succ ih)
