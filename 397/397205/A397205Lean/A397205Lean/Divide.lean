import A397205Lean.Decompose

namespace A397205Lean.Tail
open Finset Masks Slots
variable {s t : Side} {n p w : ℕ} {xs : List ℕ}

theorem repartition (e : scan w = p::xs) (h : values w = singles n)
    (normal : Normal n p s t) :
    let r := (singles n).erase p
    ∃ i ≤ xs.length, Normal n p ((s \ r) ∪ (xs.take i).toFinset)
        ((t \ r) ∪ (xs.drop i).toFinset) ∧
      ((s \ r) ∪ (xs.take i).toFinset).card = s.card ∧
      ((t \ r) ∪ (xs.drop i).toFinset).card = t.card := by
  obtain ⟨_,_,tail,nd,_⟩ := Allocation.head e h
  let r := (singles n).erase p
  have len : r.card = xs.length := by
    rw [show r = xs.toFinset from tail.symm,List.toFinset_card_of_nodup
      (List.nodup_cons.mp nd).2]
  have d : Disjoint (s ∩ r) (t ∩ r) := by
    apply disjoint_left.mpr
    intro x hx hy
    obtain ⟨l,b⟩ := mem_inter.mp hx
    have a := mem_inter.mpr ⟨l,(mem_inter.mp hy).1⟩
    rw [normal.common,mem_singleton] at a
    exact (mem_erase.mp b).1 a
  have u : (s ∩ r) ∪ (t ∩ r) = r := by
    rw [← union_inter_distrib_right,inter_eq_right.mpr ((erase_subset _ _).trans normal.2)]
  have sum := card_union_of_disjoint d
  rw [u,len] at sum
  let i := (s ∩ r).card
  have hi : i ≤ xs.length := by unfold i; omega
  obtain ⟨split,dis,_,_⟩ := Allocation.cut nd hi
  have nx := (List.nodup_cons.mp nd).2
  refine ⟨i,hi,normal.redistribute (split.trans tail) dis ?_ ?_⟩
  · rw [List.toFinset_card_of_nodup (show (xs.take i).Nodup from nx.take),List.length_take,min_eq_left hi]
  · rw [List.toFinset_card_of_nodup (show (xs.drop i).Nodup from nx.drop),List.length_drop]
    change xs.length - i = (t ∩ r).card
    unfold i
    omega

end A397205Lean.Tail
