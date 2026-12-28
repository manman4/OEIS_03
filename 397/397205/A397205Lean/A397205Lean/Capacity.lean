import A397205Lean.Partition
import A397205Lean.Core
import A397205Lean.Pop

/-! A uniform bound on the number of core positions and on ternary
search visits. The finite arithmetic below is checked by the kernel. -/
namespace A397205Lean
open Finset

private def primesAboveFive : List ℕ :=
  [7,11,13,17,19,23,29,31,37,41,43,47,53,59,61,67,71,73,79,83,89,97]

private def ceilingList : List ℕ :=
  (List.range 98).filter fun x => x != 0 && primesAboveFive.all (fun p => x%p != 0)

set_option maxRecDepth 4096 in
set_option maxHeartbeats 2000000 in
private theorem table :
    (∀ p ∈ primesAboveFive, Nat.Prime p ∧ 7 ≤ p) ∧ ceilingList.length = 33 := by
  decide +kernel

theorem core_capacity {n : ℕ} (hi : n ≤ 97) : (coreSet n).card ≤ 33 := by
  have sub : coreSet n ⊆ ceilingList.toFinset := by
    intro x hx
    have a := mem_core.mp hx
    obtain ⟨l,r⟩ := mem_box.mp a.1
    have smooth : Smooth 5 x := by
      by_cases h : n < 49
      · intro p hp d
        by_contra! large
        have hp' : 7 ≤ p := by
          by_contra! z
          have : p=6 := by omega
          subst p
          exact (by decide : ¬Nat.Prime 6) hp
        have b := (Nat.le_of_dvd l d).trans r
        have k : n < p*p := h.trans_le (Nat.mul_le_mul hp' hp')
        exact a.2 p ((selected_small h).mpr ⟨b,hp,Or.inl ⟨h,k⟩⟩) d
      · exact (core_large (by omega) hi a.1).mp hx
    simp only [List.mem_toFinset,ceilingList,List.mem_filter,List.mem_range,
      Bool.and_eq_true,bne_iff_ne,List.all_eq_true]
    refine ⟨by omega,by omega,?_⟩
    intro p hp d
    obtain ⟨pr,b⟩ := table.1 p hp
    have := smooth p pr (Nat.dvd_of_mod_eq_zero d)
    omega
  exact (card_le_card sub).trans (le_trans (List.toFinset_card_le ceilingList) table.2.le)

theorem scan_sorted (m : ℕ) : (Masks.scan m).Pairwise (· < ·) := by
  induction m using Nat.strong_induction_on with
  | h m ih =>
    rw [Masks.scan]
    split
    · exact .nil
    · next e =>
      refine List.pairwise_cons.mpr ⟨?_,ih _ (Masks.clear_lt e)⟩
      intro x hx
      have hx' := (Masks.scan_spec _).2 x |>.mp hx
      rw [Masks.values,Masks.clear_eq e] at hx'
      obtain ⟨j,hj,rfl⟩ := mem_image.mp hx'
      obtain ⟨ne,hj⟩ := mem_erase.mp hj
      exact Nat.succ_lt_succ (lt_of_le_of_ne (Masks.first_le e hj) ne.symm)

theorem selected_positions {m : ℕ} {p : Finset (Fin (Masks.scan m).length)} :
    (p.image (Masks.scan m).get).card = p.card ∧
    p.image (Masks.scan m).get ⊆ Masks.values m := by
  refine ⟨card_image_of_injective _ (List.nodup_iff_injective_get.mp
    (Masks.scan_spec m).1),?_⟩
  intro x hx
  obtain ⟨i,_,rfl⟩ := mem_image.mp hx
  exact ((Masks.scan_spec m).2 _).mp (List.get_mem ..)

theorem scan_length (m : ℕ) : (Masks.scan m).length = (Masks.values m).card := by
  have e : (Masks.scan m).toFinset = Masks.values m := by
    ext i
    rw [List.mem_toFinset,(Masks.scan_spec m).2]
  rw [← e,List.toFinset_card_of_nodup (Masks.scan_spec m).1]

/-- A missing call contributes zero. A terminal call contributes one.
A branching call consumes one position on all three possible paths. -/
inductive Visits : ℕ → ℕ → Prop
  | absent (k) : Visits k 0
  | stop (k) : Visits k 1
  | branch {k l r s} : Visits k l → Visits k r → Visits k s →
      Visits (k+1) (1+l+r+s)

theorem Visits.bound {k v : ℕ} (h : Visits k v) : 2*v+1 ≤ 3^(k+1) := by
  induction h with
  | absent k => exact Nat.one_le_pow _ _ (by decide)
  | stop k => exact Nat.pow_le_pow_right (by decide : 0 < 3) (show 1 ≤ k+1 by omega)
  | branch _ _ _ a b c =>
    rw [pow_succ]
    omega

theorem visit_counter {n v : ℕ} (hi : n ≤ 97) (h : Visits (coreSet n).card v) :
    v ≤ 8338590849833284 ∧ v < 2^53 := by
  have e := h.bound.trans (Nat.pow_le_pow_right (by decide : 0 < 3)
    (show (coreSet n).card + 1 ≤ 34 from Nat.succ_le_succ (core_capacity hi)))
  apply tree_size
  omega

end A397205Lean

