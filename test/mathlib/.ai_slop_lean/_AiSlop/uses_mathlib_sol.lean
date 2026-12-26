import uses_mathlib

theorem cancel_right.slop_21252fae : ∀ {G : Type} [inst : Group G] (a b : G), a * b * b⁻¹ = a :=
  fun a b => mul_inv_cancel_right a b
