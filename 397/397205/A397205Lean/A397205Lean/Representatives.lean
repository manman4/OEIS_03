import A397205Lean.Singles

/-! Replacing a partition of singleton primes by any other of the same
sizes, and choosing an orientation for the first selected core element. -/
namespace A397205Lean
open Finset
variable {n p : ℕ} {s t u v : Side}

theorem Normal.redistribute (h : Normal n p s t)
    (split : u ∪ v = (singles n).erase p) (d : Disjoint u v)
    (a : u.card = (s ∩ (singles n).erase p).card)
    (b : v.card = (t ∩ (singles n).erase p).card) :
    let r := (singles n).erase p
    Normal n p ((s \ r) ∪ u) ((t \ r) ∪ v) ∧
    ((s \ r) ∪ u).card = s.card ∧ ((t \ r) ∪ v).card = t.card := by
  let r := (singles n).erase p
  have hs : s \ r ⊆ s := sdiff_subset
  have ht : t \ r ⊆ t := sdiff_subset
  have f := h.1.1
  have e : p ∉ r := notMem_erase _ _
  have z : Shared n p (s \ r) (t \ r) :=
    ⟨⟨hs.trans f.left,ht.trans f.right,f.valid.restrict hs ht⟩,
      mem_sdiff.mpr ⟨h.1.2.1,e⟩,mem_sdiff.mpr ⟨h.1.2.2,e⟩⟩
  obtain ⟨hn,aa,bb⟩ := z.split (disjoint_union_left.mpr
    ⟨sdiff_disjoint,sdiff_disjoint⟩) split d
  exact ⟨hn,aa.trans (by rw [a]; exact card_sdiff_add_card_inter s r),
    bb.trans (by rw [b]; exact card_sdiff_add_card_inter t r)⟩

def Oriented (core s t : Side) : Prop :=
  ∀ x ∈ core ∩ (s ∪ t), (∀ y ∈ core ∩ (s ∪ t), x ≤ y) → x ∈ s

theorem oriented_attained (hp : Large n p) (core : Side) :
    ∃ s t, Normal n p s t ∧ Oriented core s t ∧ s.card * t.card = a n := by
  obtain ⟨s,t,h,e⟩ := normal_attained hp
  by_cases ne : (core ∩ (s ∪ t)).Nonempty
  · obtain ⟨u,v,f,hx,r,w⟩ := orient h _ (mem_inter.mp (min'_mem _ ne)).2
    refine ⟨u,v,f,?_,r.trans e⟩
    unfold Oriented
    rw [w]
    intro x hm hmin
    have eq := le_antisymm (hmin _ (min'_mem _ ne)) (min'_le _ _ hm)
    exact eq.symm ▸ hx
  · exact ⟨s,t,h,fun x hx _ => (ne ⟨x,hx⟩).elim,e⟩

end A397205Lean

