import A397205Lean.Forbidden
import A397205Lean.Schedule

namespace A397205Lean.Crossing
open Slots Finset Masks Tail

variable {n p d e : ℕ} {s t : Side} {m : Move} {g : List Move}

theorem ordinary_observes (lo : 49 ≤ n) (row : RowFor n p g) (mem : m ∈ g)
    {k : ℕ} {a : Lane} (hit : field m.flags k a) :
    ∃ z ∈ entries n, Visible n z ∧ rank n z = k := by
  obtain ⟨⟨fit,_,x,y,l,r,h⟩,tag⟩ := row.2.2 m mem
  rw [← h] at hit
  have main := Visit.main_profile n x y
  rw [l,r] at main
  obtain ⟨_,hz,k',i,j,_,u,rfl⟩ := (main k a).mp hit
  have co (v) (hv : v ∈ m.s ∪ m.t) :=
    row.2.1.coefficients.mp ⟨union_subset fit.left fit.right hv,tag v hv⟩
  obtain ⟨a,ha,rfl⟩ := co i (ends u).1
  obtain ⟨b,hb,rfl⟩ := co j (ends u).2
  exact ⟨_,hz,visible_ordinary lo row.2.1 ha hb,k'⟩

theorem exact_pass (lo : 49 ≤ n) (row : RowFor n p g) (mem : m ∈ g)
    (a : Denies n s t d) (b : Denies n s t e) :
    m.flags &&& d = 0 ↔ m.flags &&& e = 0 := by
  have imp {i j} (u : Denies n s t i) (v : Denies n s t j) (eq : m.flags &&& i = 0) :
      m.flags &&& j = 0 := by
    by_contra ne
    obtain ⟨k,l,hit⟩ := nonempty_bit ne
    have pair : field m.flags k l ∧ field j k l := by simpa [field] using hit
    obtain ⟨z,hz,vis,rfl⟩ := ordinary_observes lo row mem pair.1
    have atI := (u z hz vis l).mpr ((v z hz vis l).mp pair.2)
    have bad : field (m.flags &&& i) (rank n z) l := by
      simpa [field] using And.intro pair.1 atI
    simp [eq,field] at bad
  exact ⟨imp a b,imp b a⟩

theorem ordinary_denies (hi : n ≤ 97) (b : Block n m) :
    Denies n m.s m.t (forbid m.flags) := by
  obtain ⟨_,_,x,y,l,r,h⟩ := b
  intro z hz _ a
  have := (slot_size hi hz).1
  rw [← l,← r,← h,forbid_spec _ (show rank n z < 32 by omega),Lane.forbids,slot_spec hz]

end A397205Lean.Crossing
