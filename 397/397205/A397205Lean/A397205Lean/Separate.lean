import A397205Lean.RealPath
import A397205Lean.Walk

namespace A397205Lean.Tail
open Finset Slots Masks Crossing
variable {n p g : ℕ} {A B : Side}

def Special (n g : ℕ) :=
  ∀ x, x ∈ values g ↔ x ∈ box n ∧ ∃ i, x=7*i ∧ small i

theorem separated (big : Large n p) (norm : Normal n p A B) :
    Disjoint (A ∩ residual n) (B ∩ residual n) := by
  apply disjoint_left.mpr
  intro x hx hy
  have e := mem_inter.mpr ⟨(mem_inter.mp hx).1,(mem_inter.mp hy).1⟩
  rw [norm.common,mem_singleton] at e
  subst x
  exact (residual_mem.mp (mem_inter.mp hx).2).2 (mem_singles.mpr big)

theorem split_H (lo : 49 ≤ n) (hi : n ≤ 97) (sp : Special n g) (A : Side) :
    (A ∩ residual n).erase 49 = (A ∩ values g) ∪ (A ∩ coreSet n) := by
  ext x
  rw [mem_erase,mem_inter,residual_large lo hi,mem_union,mem_inter,mem_inter,sp]
  constructor
  · rintro ⟨ne,m,b,h⟩
    rcases (partition_H lo hi b).mp h with c|e|e
    · exact .inr ⟨m,c⟩
    · exact .inl ⟨m,b,e⟩
    · exact (ne e).elim
  · rintro (⟨m,b,i,rfl,s⟩|⟨m,c⟩)
    · have j := (seven_group_iff hi b).mp s
      exact ⟨j.2,m,b,j.1⟩
    · have b := (mem_core.mp c).1
      refine ⟨?_,m,b,(partition_H lo hi b).mpr (.inl c)⟩
      intro eq
      subst x
      exact core_excludes_seven lo hi c (by decide)

theorem special_move (lo : 49 ≤ n) (hi : n ≤ 97) (sp : Special n g)
    (big : Large n p) (norm : Normal n p A B) :
    ∃ s t, makeMove n s t ∈ options n g ∧ values s = A ∩ values g ∧
      values t = B ∩ values g := by
  have sub (X : Side) : X ∩ values g ⊆ X ∩ residual n :=
    by
      apply Subset.trans _ (erase_subset 49 _)
      rw [split_H lo hi sp X]
      exact subset_union_left
  obtain ⟨m,h,l,r⟩ := options_cover inter_subset_right inter_subset_right
    ((separated big norm).mono (sub A) (sub B))
    (norm.1.1.valid.restrict inter_subset_left inter_subset_left) n
  obtain ⟨s,t,_,rfl⟩ := generated.mp h
  exact ⟨s,t,h,l,r⟩

theorem split_choice (big : Large n p) (norm : Normal n p A B) :
    ∃ side, A ∩ residual n = use49 side ∪ (A ∩ residual n).erase 49 ∧
      B ∩ residual n = other49 side ∪ (B ∩ residual n).erase 49 := by
  have h := branches (norm.1.1.valid.restrict inter_subset_left inter_subset_left)
    (separated big norm)
  rcases h.2 with ⟨l,r⟩|⟨l,r,_⟩|⟨l,r,_⟩
  · exact ⟨none,by simpa [use49] using l,by simpa [other49,use49] using r⟩
  · exact ⟨some true,by simpa [use49,place] using l,
      by simpa [other49,use49,place] using r⟩
  · exact ⟨some false,by simpa [use49,place] using l,
      by simpa [other49,use49,place] using r⟩

end A397205Lean.Tail
