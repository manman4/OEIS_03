import A390791Lean.GeneratingFunction
import A390791Lean.Recurrence

/-! The OEIS generating function, with its coefficients defined by graph edge sets. -/
namespace A390791
open PowerSeries

/-- The final tag adds no multiplicity. The free data are exactly the m+1
cycle masks and the m horizontal masks between consecutive columns. -/
def edgeEncoding (m : ℕ) :
    ((Fin (m+1) → Mask) × (Fin m → Mask)) ≃
    {d : Drawing (m+1) // top d = dst} where
  toFun p := ⟨fun i => (p.1 i, push dst p.2 i), by simp [top,headD]⟩
  invFun d := (fun i => (d.val i).1, fun i => (d.val i.succ).2)
  left_inv p := by
    apply Prod.ext
    · rfl
    · funext i
      exact push_succ dst p.2 i
  right_inv d := by
    apply Subtype.ext
    funext i
    apply Prod.ext
    · rfl
    · change push dst (fun j => (d.val j.succ).2) i = (d.val i).2
      cases i using Fin.cases with
      | zero => rw [push_zero]; exact d.property.symm
      | succ j => rw [push_succ]

theorem outgoing_unique (l b u v : Mask) (hu : degrees l b u = (2,2,2,2))
    (hv : degrees l b v = (2,2,2,2)) : u = v := by
  have aux (x y : Bool) (h : x.toNat = y.toNat) : x = y := by
    cases x <;> cases y <;> simp_all
  have h := hu.trans hv.symm
  simp only [degrees,Prod.mk.injEq,Nat.add_left_cancel_iff] at h
  exact Prod.ext (aux _ _ h.1) (Prod.ext (aux _ _ h.2.1)
    (Prod.ext (aux _ _ h.2.2.1) (aux _ _ h.2.2.2)))

def width (p : Mask) : ℕ :=
  p.1.toNat + p.2.1.toNat + p.2.2.1.toNat + p.2.2.2.toNat

theorem live_width {m : ℕ} {d : Drawing m} {s : State} (h : Live d s) :
    width (top d) = 1 ∨ width (top d) = 3 := by
  rw [h.2.1]
  cases s <;> decide

/-- Unconditional identity in Q[[X]], including n = 0. -/
theorem generating_function :
    (PowerSeries.mk (fun n => (a n : ℚ))) =
      2*(3 - 13*X - 2*X^2) * (1 - 21*X + 26*X^2 - 44*X^3 + 8*X^4)⁻¹ :=
  gf_fraction
end A390791
