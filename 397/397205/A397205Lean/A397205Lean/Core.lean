import A397205Lean.Masks
namespace A397205Lean
open Finset

/-- An omitted ratio with a large numerator cannot be realized on both
sides of the disjoint core. -/
theorem cannot_repeat {n a b x y u v : ℕ} {s t : Side}
    (hs : s ⊆ box n) (ht : t ⊆ box n) (d : Disjoint s t)
    (hx : x ∈ s) (hy : y ∈ s) (hu : u ∈ t) (hv : v ∈ t)
    (hb : 0 < b) (cop : Nat.Coprime a b) (big : n/2 < a)
    (e : x*b = a*y) (f : u*b = a*v) : False := by
  have size : n < 2*a := by omega
  have r := large_ratio_unique hb (mem_box.mp (hs hx)).2 (mem_box.mp (hs hy)).1 cop size e
  have z := large_ratio_unique hb (mem_box.mp (ht hu)).2 (mem_box.mp (ht hv)).1 cop size f
  exact disjoint_left.mp d hx ((z.1.trans r.1.symm) ▸ hu)

theorem tree_size {nodes : ℕ} (h : nodes ≤ (3^34-1)/2) :
    nodes ≤ 8338590849833284 ∧ nodes < 2^53 :=
  ⟨h.trans (by decide),lt_of_le_of_lt h (by decide)⟩

end A397205Lean

