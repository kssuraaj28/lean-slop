import slop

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
#check add_comm'._slop.zero_add'
#check add_comm'._slop.succ_add'
#print axioms add_comm'

-- Not in test_sol.lean
theorem w : 2 + 2 = 4 := by
  slop

#print axioms w
