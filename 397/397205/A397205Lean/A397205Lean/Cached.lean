import A397205Lean.Seen

namespace A397205Lean.Seen
open Tail Masks

def Bound (endings : List Move) (gs : Groups) (d a b best : ℕ) :=
  ∀ p, Legal endings gs d p → (a+left p)*(b+right p) ≤ best

variable {last : List Move} {gs : Groups} {d e a b x y mask old best : ℕ}

theorem replay (live : Live gs mask)
    (hd : d &&& mask < 2^84) (he : e &&& mask < 2^84)
    (ha : a ≤ 97) (hx : x ≤ 97)
    (eq : Keys.state (d &&& mask) a b = Keys.state (e &&& mask) x y)
    (earlier : Bound last gs d a b old) (inc : old ≤ best) :
    Bound last gs e x y best := by
  obtain ⟨k,rfl,rfl⟩ := Keys.state_injective hd ha he hx eq
  unfold Bound at earlier ⊢
  rw [← max_iff,run_eq live k] at earlier
  rw [← max_iff]
  exact fun p m => (earlier p m).trans inc

/-- The proof-only history remembers the parameters and result of each
completed search at this stage. A write at a colliding bucket can only
replace the stored key, never bypass the equality check. -/
theorem cache_hit {past : History} {c : Cache} {j bucket : ℕ}
    (safe : Safe c past j) (live : Live gs mask)
    (he : e &&& mask < 2^84) (hx : x ≤ 97) (hy : y ≤ 97)
    (eq : c j bucket = Keys.state (e &&& mask) x y)
    (history : ∀ k, past j k → ∃ d a b old,
      d &&& mask < 2^84 ∧ a ≤ 97 ∧ k = Keys.state (d &&& mask) a b ∧
        Bound last gs d a b old ∧ old ≤ best) : Bound last gs e x y best := by
  obtain ⟨d,a,b,old,hd,ha,k,done,inc⟩ := history _ (hit safe he hx hy eq)
  exact replay live hd he ha hx k.symm done inc

end A397205Lean.Seen
