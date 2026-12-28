import A397205Lean.Collisions
import A397205Lean.Representatives

/-! A first reduction of the extremum, prior to mask compression,
candidate generation, and pruning. -/
namespace A397205Lean
open Finset

structure Candidate (n p : ℕ) (core s t : Side) : Prop where
  left : s ⊆ box n
  right : t ⊆ box n
  overlap : s ∩ t = {p}
  covered : singles n ⊆ s ∪ t
  first : Oriented core s t
  groups : GroupChecks n s t

variable {n p : ℕ} {core s t : Side}

theorem candidate_iff (hi : n ≤ 97) :
    Candidate n p core s t ↔ Normal n p s t ∧ Oriented core s t := by
  constructor
  · intro h
    have hp : p ∈ s ∩ t := by rw [h.overlap]; simp
    have valid := (group_checks_iff hi h.left h.right).mp h.groups
    exact ⟨⟨⟨⟨h.left,h.right,valid⟩,mem_inter.mp hp⟩,h.covered⟩,h.first⟩
  · rintro ⟨h,o⟩
    have f := h.1.1
    exact ⟨f.left,f.right,h.common,h.2,o,(group_checks_iff hi f.left f.right).mpr f.valid⟩

theorem single_nonempty (lo : 2 ≤ n) (hi : n ≤ 97) : (singles n).Nonempty := by
  obtain ⟨q,_,h⟩ := large_exists lo hi
  exact ⟨q,mem_singles.mpr h⟩

/-- The common element can be chosen as the first singleton prime.
The test for the first core element also permits an empty core selection. -/
theorem reduced_maximum (lo : 2 ≤ n) (hi : n ≤ 97) (core : Side) :
    let p := (singles n).min' (single_nonempty lo hi)
    (∃ s t, Candidate n p core s t ∧ s.card*t.card = a n) ∧
    ∀ s t, Candidate n p core s t → s.card*t.card ≤ a n := by
  have hp := mem_singles.mp (min'_mem _ (single_nonempty lo hi))
  obtain ⟨s,t,h,o,e⟩ := oriented_attained hp core
  exact ⟨⟨s,t,(candidate_iff hi).mpr ⟨h,o⟩,e⟩,
    fun _ _ f => ((candidate_iff hi).mp f).1.1.1.le_a⟩

end A397205Lean

