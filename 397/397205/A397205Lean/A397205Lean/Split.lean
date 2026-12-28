import A397205Lean.Separate

namespace A397205Lean.Tail
open Finset Slots Masks Crossing
variable {n g p u v s t : ℕ} {A B : Side} {o : Option Bool}

def zone (u s : ℕ) := values s ∪ values u

structure Split (n g : ℕ) (A B : Side) (u v s t : ℕ) (o : Option Bool) : Prop where
  coreL : values u = A ∩ coreSet n
  coreR : values v = B ∩ coreSet n
  move : makeMove n s t ∈ options n g
  sl : SevenPart n (values s)
  sr : SevenPart n (values t)
  clear : profile (lookup n) s t &&& forbid (profile (lookup n) u v) = 0
  el : zone u s = (A ∩ residual n).erase 49
  er : zone v t = (B ∩ residual n).erase 49
  left : A ∩ residual n = use49 o ∪ zone u s
  right : B ∩ residual n = other49 o ∪ zone v t

theorem split_exists (lo : 49 ≤ n) (hi : n ≤ 97) (sp : Special n g)
    (big : Large n p) (norm : Normal n p A B) : ∃ u v s t o, Split n g A B u v s t o := by
  have f := norm.1.1
  obtain ⟨u,a⟩ := encode (s:=A ∩ coreSet n) (inter_subset_left.trans f.left)
  obtain ⟨v,b⟩ := encode (s:=B ∩ coreSet n) (inter_subset_left.trans f.right)
  obtain ⟨s,t,m,l,r⟩ := special_move lo hi sp big norm
  obtain ⟨o,x,y⟩ := split_choice big norm
  have L : zone u s = (A ∩ residual n).erase 49 := by rw [zone,l,a,split_H lo hi sp]
  have R : zone v t = (B ∩ residual n).erase 49 := by rw [zone,r,b,split_H lo hi sp]
  have part {w : Side} (h : w ⊆ values g) : SevenPart n w := by
    intro z hz
    obtain ⟨j,i,rfl,c⟩ := (sp z).mp (h hz)
    exact ⟨i,rfl,j,c⟩
  have sl := part (show values s ⊆ values g by rw [l]; exact inter_subset_right)
  have sr := part (show values t ⊆ values g by rw [r]; exact inter_subset_right)
  refine ⟨u,v,s,t,o,a,b,m,sl,sr,?_,L,R,L.symm ▸ x,R.symm ▸ y⟩
  have good {i j : Side} (e : i ⊆ A) (k : j ⊆ B) : Feasible n i j :=
    ⟨e.trans f.left,k.trans f.right,f.valid.restrict e k⟩
  have sep : Disjoint (zone u s) (zone v t) := by
    rw [L,R]
    exact (separated big norm).mono (erase_subset ..) (erase_subset ..)
  apply (seven_test lo hi (good (by rw [a]; exact inter_subset_left)
    (by rw [b]; exact inter_subset_left)) (good (by rw [l]; exact inter_subset_left)
    (by rw [r]; exact inter_subset_left)) (by rw [a]; exact inter_subset_right)
    (by rw [b]; exact inter_subset_right) sl sr
    (sep.mono subset_union_left subset_union_left)).mp
  rw [a,b,l,r]
  exact f.valid.restrict (union_subset inter_subset_left inter_subset_left)
    (union_subset inter_subset_left inter_subset_left)

end A397205Lean.Tail
