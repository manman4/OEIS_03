import A397205Lean.JoinTest

namespace A397205Lean.Slots
open Finset Masks
variable {n : ℕ} {s t : Side}

theorem internal_base (x y : ℕ) {k : ℕ} (hk : k < 32) (a : Lane) :
    field (forbid x ||| forbid y) k a ↔
      field x k a.blocked ∨ field y k a.blocked := by
  rw [field_or,forbid_spec _ hk,forbid_spec _ hk]
  rfl

/-- Removing 49 gives a feasible prefix. Only the original placement
needs to be restored and it satisfies the corresponding internal test. -/
theorem branches (h : Valid s t) (d : Disjoint s t) :
    let l := s.erase 49
    let r := t.erase 49
    Valid l r ∧ ((s=l ∧ t=r) ∨ (s=insert 49 l ∧ t=r ∧ Valid (insert 49 l) r) ∨
      (s=l ∧ t=insert 49 r ∧ Valid l (insert 49 r))) := by
  dsimp only
  refine ⟨h.restrict (erase_subset ..) (erase_subset ..),?_⟩
  by_cases a : 49 ∈ s
  · have b : 49 ∉ t := disjoint_left.mp d a
    exact .inr (.inl (by simp [insert_erase a,erase_eq_of_notMem b,h]))
  · by_cases b : 49 ∈ t
    · exact .inr (.inr (by simp [insert_erase b,erase_eq_of_notMem a,h]))
    · exact .inl (by simp [erase_eq_of_notMem a,erase_eq_of_notMem b])

theorem outside_example (lo : 77 ≤ n) (hi : n ≤ 97) :
    SevenPart n {7} ∧ 11 ∈ primes n ∧ Outer n 11 ∧ 77 ∈ box n ∧
    Valid {49} {7} ∧ Valid {77} {11,7} ∧ ¬Valid {49,77} {7,11} := by
  have p : 11 ∈ primes n := primes_mem.mpr
    ⟨mem_filter.mpr ⟨mem_box.mpr ⟨by decide,by omega⟩,by decide,
      Or.inl (by omega)⟩,by omega⟩
  refine ⟨?_,p,⟨by decide,Or.inr ⟨by omega,le_rfl⟩⟩,mem_box.mpr ⟨by decide,lo⟩,?_,?_,?_⟩
  · intro x hx
    rw [mem_singleton] at hx
    exact ⟨1,hx,mem_box.mpr ⟨by decide,by omega⟩,by unfold small; decide⟩
  · simp [Valid]
  · intro x hx y _ z hz w _ e
    rw [mem_singleton] at hx hz
    subst x z
    exact ⟨rfl,Nat.eq_of_mul_eq_mul_left (by decide : 0 < 77) e⟩
  · intro h
    exact (by decide : 49 ≠ 77) (h (x:=49) (y:=11) (u:=77) (v:=7)
      (by simp) (by simp) (by simp) (by simp) rfl).1

theorem mixed_example (lo : 91 ≤ n) (hi : n ≤ 97) :
    9 ∈ coreSet n ∧ SevenPart n {63} ∧ 13 ∈ primes n ∧ Outer n 13 ∧
    91 ∈ box n ∧ reduced 63 9 = reduced 91 13 ∧ 7 ∣ 63 ∧ ¬7 ∣ 9 := by
  refine ⟨(core_large (by omega) hi (mem_box.mpr ⟨by decide,by omega⟩)).mpr ?_,
    ?_,primes_mem.mpr ⟨mem_filter.mpr ⟨mem_box.mpr ⟨by decide,by omega⟩,
      by decide,Or.inl (by omega)⟩,by omega⟩,
    ⟨by decide,Or.inr ⟨by omega,by decide⟩⟩,mem_box.mpr ⟨by decide,lo⟩,by decide⟩
  · intro p hp d
    have f : p ∣ 3 := hp.dvd_of_dvd_pow (show p ∣ 3^2 from d)
    exact (Nat.le_of_dvd (by decide) f).trans (by decide)
  · intro x hx
    rw [mem_singleton] at hx
    exact ⟨9,hx,mem_box.mpr ⟨by decide,by omega⟩,by unfold small; decide⟩

end A397205Lean.Slots
