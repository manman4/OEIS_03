import A397205Lean.ExtraBits

namespace A397205Lean.Slots
open Masks
variable {n x y i j p : ℕ}

/-- Which reduced pairs are available to a later group. -/
def Later (n : ℕ) (z : Pair) : Prop :=
  ∃ p i j, p ∈ primes n ∧ 0 < j ∧ j < i ∧ i ≤ n/p ∧
    (Outer n p ∨ (p=7 ∧ 49 ≤ n ∧ small i ∧ small j)) ∧ z = reduced (p*i) (p*j)

theorem recorded {z : Pair} (hi : n ≤ 97) (h : Later n z) :
    z ∈ entries n := by
  obtain ⟨p,i,j,hp,b,l,u,c,rfl⟩ := h
  have pos := (selected_iff.mp (primes_mem.mp hp).1).1
  rw [reduced_scale (by omega : 0 < p)]
  rcases c with e|⟨rfl,lo,a,d⟩
  · exact (ordinary hi hp e b l u).1
  · exact special lo hi b l u d a

theorem extra_irrelevant (hi : n ≤ 97) {z : Pair} (h : Extra n z) : ¬ Later n z := by
  obtain ⟨_,_,_,_,_,_,_,e⟩ := h
  exact fun f => e (recorded hi f)

/-- No orientation of a missing core ratio can be tested by a later
group. A comparison of two internal pairs is a different matter. -/
theorem cross_irrelevant (hi : n ≤ 97)
    (absent : lookup n x y = 0) (h : Later n (label x y)) : False := by
  have e := recorded hi h
  rw [lookup,if_pos e] at absent
  exact (pow_ne_zero _ (by decide : 2 ≠ 0)) absent

end A397205Lean.Slots
