import A397205Lean.Ratios
/-! The reduced ratio is a canonical key for positive ordered pairs. -/
namespace A397205Lean
def reduced (x y : ℕ) := (x / x.gcd y, y / x.gcd y)

theorem reduced_scale {k : ℕ} (hk : 0 < k) (x y : ℕ) :
    reduced (k*x) (k*y) = reduced x y := by
  unfold reduced
  rw [Nat.gcd_mul_left, Nat.mul_div_mul_left _ _ hk, Nat.mul_div_mul_left _ _ hk]

theorem reduced_exact {x y : ℕ} (hx : 0 < x) (hy : 0 < y) :
    let r := reduced x y
    0 < r.1 ∧ 0 < r.2 ∧ Nat.Coprime r.1 r.2 ∧
      x = x.gcd y * r.1 ∧ y = x.gcd y * r.2 := by
  have h := Nat.gcd_pos_of_pos_left y hx
  exact ⟨Nat.div_pos (Nat.gcd_le_left y hx) h, Nat.div_pos (Nat.gcd_le_right x hy) h,
    Nat.coprime_div_gcd_div_gcd h, (Nat.mul_div_cancel' (Nat.gcd_dvd_left x y)).symm,
    (Nat.mul_div_cancel' (Nat.gcd_dvd_right x y)).symm⟩

theorem reduced_iff {x y u v : ℕ} (hx : 0 < x) (hy : 0 < y)
    (hu : 0 < u) (hv : 0 < v) :
    reduced x y = reduced u v ↔ x*v = u*y := by
  constructor
  · intro e
    obtain ⟨_,_,_,a,b⟩ := reduced_exact hx hy
    obtain ⟨_,_,_,c,d⟩ := reduced_exact hu hv
    rw [e] at a b
    exact (congrArg₂ (· * ·) a d).trans ((by
      rw [mul_mul_mul_comm, mul_comm (x.gcd y), ← mul_mul_mul_comm] :
      (x.gcd y * (reduced u v).1) * (u.gcd v * (reduced u v).2) =
      (u.gcd v * (reduced u v).1) * (x.gcd y * (reduced u v).2)).trans
      (congrArg₂ (· * ·) c b).symm)
  · intro e
    have t : v*x = y*u := (mul_comm _ _).trans (e.trans (mul_comm _ _))
    exact (reduced_scale hv x y).symm.trans
      ((congrArg₂ reduced t (mul_comm v y)).trans (reduced_scale hy u v))

end A397205Lean

