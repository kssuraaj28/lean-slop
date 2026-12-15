theorem x : True := by
  trivial

theorem y : 1 + 1 = 2 := by
  rfl

theorem z : ∀ n : Nat, 0 + n = n := by
  intro n
  induction n with
  | zero => rfl
  | succ n ih => rw [← Nat.add_assoc, ih]
