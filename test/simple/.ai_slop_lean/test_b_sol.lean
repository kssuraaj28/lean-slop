import test_b

theorem mul_example.slop_1d71e7e0 : 2 * 3 = 6 := by
  decide

theorem append_nil_length.slop_7db431b : ∀ (l : List Nat), (l ++ []).length = l.length := by
  intro l
  simp

theorem zero_add_b (m : Nat) : 0 + m = m := by
  induction m with
  | zero => rfl
  | succ m ih => rw [← Nat.add_assoc, ih]

theorem mul_zero_add.slop_a8eed393 : ∀ (n m : Nat), n * 0 + m = m := by
  intro n m
  rw [Nat.mul_zero]
  exact zero_add_b m
