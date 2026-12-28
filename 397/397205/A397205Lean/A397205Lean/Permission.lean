import A397205Lean.Split

namespace A397205Lean.Tail
open Finset Slots Masks Crossing
variable {n g p u v s t : ℕ} {A B : Side} {o : Option Bool}

def word (n u v s t : ℕ) (o : Option Bool) :=
  let h := profile (lookup n) u v
  if n < 77 then Crossing.base h n s t else late h n s t u v o

theorem Split.permitted (lo : 49 ≤ n) (hi : n ≤ 97)
    (q : Split n g A B u v s t o) :
    Denies n (A ∩ residual n) (B ∩ residual n) (word n u v s t o) := by
  have l : values u ⊆ coreSet n := by rw [q.coreL]; exact inter_subset_right
  have r : values v ⊆ coreSet n := by rw [q.coreR]; exact inter_subset_right
  unfold word
  split
  next lt =>
    have h := early_spec lo lt l r (Visit.main_profile n u v) q.sl q.sr
    change Denies n (zone u s) (zone v t) _ at h
    rw [q.el,q.er] at h
    have ins (X : Side) : Inside n ((X ∩ residual n).erase 49) := by
      intro x hx
      obtain ⟨ne,m⟩ := mem_erase.mp hx
      obtain ⟨b,smooth⟩ := (residual_large lo hi).mp (mem_inter.mp m).2
      exact ⟨b,smooth,ne⟩
    have sub (X : Side) : X ⊆ insert 49 (X.erase 49) := by
      intro x hx
      by_cases eq : x = 49 <;> simp [eq,hx]
    intro z hz vis a
    rw [h z hz vis a]
    exact (same_visible lt (ins A) (ins B) (erase_subset ..) (erase_subset ..)
      (sub _) (sub _) vis).symm
  next ge =>
    rw [q.left,q.right,zone,zone,← union_assoc,← union_assoc]
    exact late_spec (by omega) hi l r (Visit.main_profile n u v) q.sl q.sr o

theorem Split.allowed (lo : 49 ≤ n) (hi : n ≤ 97)
    (big : Large n p) (norm : Normal n p A B) (q : Split n g A B u v s t o) :
    Allows n (A ∩ residual n) (B ∩ residual n) (word n u v s t o) :=
  residual_allows lo hi (union_subset inter_subset_right inter_subset_right)
    (separated big norm) (q.permitted lo hi)

theorem core_allowed (lo : n < 49) (big : Large n p) (norm : Normal n p A B)
    (l : values u = A ∩ coreSet n) (r : values v = B ∩ coreSet n) :
    Allows n (values u) (values v) (forbid (profile (lookup n) u v)) := by
  have dis := separated big norm
  rw [residual_small lo,← l,← r] at dis
  have inc : values u ∪ values v ⊆ residual n := by
    rw [residual_small lo,l,r]
    exact union_subset inter_subset_right inter_subset_right
  have f := norm.1.1
  have bl : Block n (makeMove n u v) := by
    refine ⟨?_,dis,u,v,rfl,rfl,rfl⟩
    change Feasible n (values u) (values v)
    rw [l,r]
    exact ⟨inter_subset_left.trans f.left,inter_subset_left.trans f.right,
      f.valid.restrict inter_subset_left inter_subset_left⟩
  intro j g m row mem good
  have free : Free j (values u ∪ values v) := fun _ hx =>
    (residual_mem.mp (inc hx)).1.2 j ((outer_mem (by omega)).mpr ⟨row.1,row.2.1⟩)
  exact (ordinary_pair (by omega) row.1 row.2.1 bl (row.2.2 m mem).1 free
    (row.2.2 m mem).2).2.mp good

end A397205Lean.Tail
