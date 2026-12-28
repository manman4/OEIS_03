import A397205Lean.Lanes

/-! The four possible conflicts for a pair of distinct groups. -/
namespace A397205Lean.Slots
open Finset
variable {s t u v : Side} {n : ℕ}

def conflict (s t u v : Side) : Prop :=
  ∃ z, ∃ a : Lane, has s t a.blocked z ∧ has u v a z

def Safe (s t u v : Side) :=
  Valid s v ∧ Valid u t ∧
    ∀ x ∈ s, ∀ y ∈ v, ∀ a ∈ u, ∀ b ∈ t, x*y ≠ a*b

theorem safe_no_conflict (hs : s ⊆ box n) (ht : t ⊆ box n)
    (hu : u ⊆ box n) (hv : v ⊆ box n) (safe : Safe s t u v) : ¬ conflict s t u v := by
  rintro ⟨_,a,⟨x,y,l,h,rfl⟩,w,z,k,g,e⟩
  have pos {r : Side} (sub : r ⊆ box n) {i} (m : i ∈ r) : 0 < i := (mem_box.mp (sub m)).1
  cases a with
  | ss =>
    have f := (reduced_iff (pos hu g.1) (pos hu g.2) (pos ht h.1) (pos ht h.2)).mp e
    rw [mul_comm x z] at f
    exact k.ne' (safe.2.1 g.1 h.2 g.2 h.1 f).1
  | tt =>
    have f := (reduced_iff (pos hv g.1) (pos hv g.2) (pos hs h.1) (pos hs h.2)).mp e
    rw [mul_comm w y] at f
    exact l.ne (safe.1 h.2 g.1 h.1 g.2 f).1
  | st =>
    have f := (reduced_iff (pos hu g.1) (pos hv g.2) (pos hs h.1) (pos ht h.2)).mp e
    exact safe.2.2 x h.1 z g.2 w g.1 y h.2 f.symm
  | ts =>
    have f := (reduced_iff (pos hv g.1) (pos hu g.2) (pos ht h.1) (pos hs h.2)).mp e
    rw [mul_comm w y,mul_comm x z] at f
    exact safe.2.2 y h.2 w g.1 z g.2 x h.1 f

theorem no_conflict_safe (hs : s ⊆ box n) (ht : t ⊆ box n)
    (hu : u ⊆ box n) (hv : v ⊆ box n) (d : Disjoint u v)
    (h : ¬ conflict s t u v) : Safe s t u v := by
  have pos {r : Side} (sub : r ⊆ box n) {i} (m : i ∈ r) : 0 < i := (mem_box.mp (sub m)).1
  refine ⟨(valid_iff_no_ratio hs hv).mpr ?_,(valid_iff_no_ratio hu ht).mpr ?_,?_⟩
  · rintro ⟨x,hx,y,hy,w,hw,z,hz,l,k,f⟩
    rw [mul_comm y w] at f
    have e := (reduced_iff (pos hs hx) (pos hs hy) (pos hv hw) (pos hv hz)).mpr f
    exact h ⟨_,.tt,⟨x,y,l,⟨hx,hy⟩,e⟩,w,z,k,⟨hw,hz⟩,rfl⟩
  · rintro ⟨x,hx,y,hy,w,hw,z,hz,l,k,f⟩
    rw [mul_comm y w] at f
    have e := (reduced_iff (pos hu hx) (pos hu hy) (pos ht hw) (pos ht hz)).mpr f
    exact h ⟨_,.ss,⟨w,z,k,⟨hw,hz⟩,rfl⟩,x,y,l,⟨hx,hy⟩,e⟩
  · intro x hx y hy w hw z hz f
    have ne : x ≠ z := by
      rintro rfl
      rw [mul_comm w x] at f
      exact disjoint_left.mp d hw (Nat.eq_of_mul_eq_mul_left (pos hs hx) f ▸ hy)
    rcases (hit_iff (pos hs hx) (pos hu hw) (pos ht hz) (pos hv hy)).mpr ⟨f,ne⟩ with
      ⟨l,k,e⟩|⟨l,k,e⟩
    · exact h ⟨_,.st,⟨x,z,l,⟨hx,hz⟩,e⟩,w,y,k,⟨hw,hy⟩,rfl⟩
    · exact h ⟨_,.ts,⟨z,x,l,⟨hz,hx⟩,e⟩,y,w,k,⟨hy,hw⟩,rfl⟩

end A397205Lean.Slots
