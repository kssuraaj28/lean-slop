import test_b
import _AiSlop.lemmas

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

theorem both_sides.slop_ddbe3ef6 : ∀ (n : Nat), n + 0 = n := by
  intro n
  rfl

theorem both_sides.slop_f06e359 : ∀ (n : Nat), 0 + n = n := by
  intro n
  exact Nat.zero_add n

theorem uses_shared_lemma.slop_9120b048 : ∀ (n : Nat), n + n = 2 * n :=
  add_self_eq_two_mul
