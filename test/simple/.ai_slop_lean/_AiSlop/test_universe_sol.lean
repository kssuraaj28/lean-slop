import test_universe

theorem _example.slop_5c58c115.{u_1} : ∀ {A : Sort u_1} (T : Prop) (a b : A), (∀ (x : A), x = b → T) → a = b → T :=
  fun _ a _ h₁ h₂ => h₁ a h₂
