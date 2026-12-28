import A397205Lean.Relaxation

/-! Numerical bounds for the compressed tables. The common singleton
contributes once on each side. Capacity is therefore imposed separately
on each side, never on their sum. -/
namespace A397205Lean.Relaxation
open Finset
variable {n k a b r x y : ℕ} {row : Row}

def extra (n : ℕ) : ℕ := if 49 ≤ n then 1 else 0

theorem score_limit (hx : x + extra n ≤ n) (hy : y + extra n ≤ n) :
    score n x y ≤ n*n := by
  unfold score
  by_cases e : 49 ≤ n
  · simp only [extra,if_pos e] at hx hy ⊢
    rcases le_total x y with h|h
    · rw [max_eq_right h,show x*y+y=(x+1)*y by rw [add_mul,one_mul]]
      exact Nat.mul_le_mul hx (by omega)
    · rw [max_eq_left h,show x*y+x=x*(y+1) by rw [mul_add,mul_one]]
      exact Nat.mul_le_mul (by omega) hy
  · simp only [extra,if_neg e,add_zero] at hx hy ⊢
    exact Nat.mul_le_mul hx hy

theorem fill_limit (slots : a+b+r ≤ k)
    (room : ∀ z ∈ row, k + max z.1 z.2 + extra n ≤ n) :
    fill n row r a b ≤ n*n := by
  obtain ⟨u,v,e,h⟩ := fill_realized n row r a b
  rw [h]
  apply Finset.sup_le_iff.mpr
  intro z hz
  have := room z hz
  exact score_limit (by omega) (by omega)

theorem short_exact (hn : n ≤ 97) (hv : x ≤ n*n) :
    x ≤ 9409 ∧ (UInt16.ofNat x).toNat = x := by
  have ok : x ≤ 9409 := hv.trans (Nat.mul_le_mul hn hn)
  refine ⟨ok,?_⟩
  change x % 65536 = x
  exact Nat.mod_eq_of_lt (by omega)

theorem fill_short (hn : n ≤ 97) (slots : a+b+r ≤ k)
    (room : ∀ z ∈ row, k + max z.1 z.2 + extra n ≤ n) :
    (UInt16.ofNat (fill n row r a b)).toNat = fill n row r a b :=
  (short_exact hn (fill_limit slots room)).2

theorem candidates_fit (room : ∀ z ∈ row, max a b + max z.1 z.2 + 1 ≤ n) :
    max (bestLeft row a b) (bestRight row a b) ≤ n*n ∧ bestOmit row a b ≤ n*n := by
  have cap : max (bestLeft row a b) (bestRight row a b) ≤ n*n := by
    apply max_le
    · apply Finset.sup_le_iff.mpr
      intro z hz
      have := room z hz
      exact Nat.mul_le_mul (by omega) (by omega)
    · apply Finset.sup_le_iff.mpr
      intro z hz
      have := room z hz
      exact Nat.mul_le_mul (by omega) (by omega)
  exact ⟨cap,(top_covers_omit row a b).trans cap⟩

end A397205Lean.Relaxation
