import A390791Lean.Reduction
/-! Initial conditions and the fourth-order recurrence on the actual path counts. -/
namespace A390791

theorem initial : a 0 = 6 ∧ a 1 = 100 ∧ a 2 = 1940 ∧ a 3 = 38404 := by
  have hv : ∀ k : ℕ, (a k : ℤ) = (dist (k+1)).2.1 := path_count
  have h0 : (a 0 : ℤ) = 6 := (hv 0).trans (by decide +kernel)
  have h1 : (a 1 : ℤ) = 100 := (hv 1).trans (by decide +kernel)
  have h2 : (a 2 : ℤ) = 1940 := (hv 2).trans (by decide +kernel)
  have h3 : (a 3 : ℤ) = 38404 := (hv 3).trans (by decide +kernel)
  omega

theorem recurrence (n : ℕ) :
    (a (n+4) : ℤ) = 21*a (n+3) - 26*a (n+2) + 44*a (n+1) - 8*a n := by
  apply mul_left_cancel₀ (show (2 : ℤ) ≠ 0 by decide)
  rw [split_count, mul_sub, mul_add, mul_sub]
  simp only [mul_left_comm (2 : ℤ) (21 : ℤ), mul_left_comm (2 : ℤ) (26 : ℤ),
    mul_left_comm (2 : ℤ) (44 : ℤ), mul_left_comm (2 : ℤ) (8 : ℤ), split_count]
  rw [S_rec (n+3), D_rec (n+3), S_rec (n+2), D_rec (n+2), S_rec (n+1), D_rec (n+1)]
  ring
end A390791
