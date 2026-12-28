import A397205Lean.Definitions
import Mathlib.Tactic.Linarith

/-! Bounds used at the root and after skipping elements of the core. -/
namespace A397205Lean
open Finset
variable {n : ℕ} {s t : Side}

theorem Valid.common_le_one (h : Valid s t) : (s ∩ t).card ≤ 1 := by
  refine card_le_one.mpr ?_
  intro x hx y hy
  obtain ⟨xs,xt⟩ := mem_inter.mp hx
  obtain ⟨ys,yt⟩ := mem_inter.mp hy
  exact (h xs yt ys xt (mul_comm x y)).1

theorem Feasible.sum_bound (h : Feasible n s t) (skip : Side)
    (hs : skip ⊆ box n) (hd : Disjoint (s ∪ t) skip) :
    s.card + t.card ≤ n + 1 - skip.card := by
  have hu := card_le_card (union_subset (union_subset h.left h.right) hs)
  rw [card_union_of_disjoint hd, card_box] at hu
  have := h.valid.common_le_one
  have := card_union_add_card_inter s t
  omega

theorem quarter_bound {x y m : ℕ} (h : x + y ≤ m) : x*y ≤ m*m/4 := by
  apply (Nat.le_div_iff_mul_le (by decide : 0 < 4)).mpr
  have hm := Nat.mul_le_mul h h
  suffices x*y*4 ≤ (x+y)*(x+y) from this.trans hm
  rcases le_total x y with e | e
  · obtain ⟨d,rfl⟩ := Nat.exists_eq_add_of_le e
    nlinarith [Nat.zero_le (d*d)]
  · obtain ⟨d,rfl⟩ := Nat.exists_eq_add_of_le e
    nlinarith [Nat.zero_le (d*d)]

theorem Feasible.skip_bound (h : Feasible n s t) (skip : Side)
    (hs : skip ⊆ box n) (hd : Disjoint (s ∪ t) skip) :
    s.card * t.card ≤ (n+1-skip.card)*(n+1-skip.card)/4 :=
  quarter_bound (h.sum_bound skip hs hd)

theorem upper (n : ℕ) : a n ≤ (n+1)*(n+1)/4 := by
  obtain ⟨s,t,h,e⟩ := attained n
  simpa [e] using h.skip_bound ∅ (empty_subset _) (by simp)

theorem lower (hn : 1 ≤ n) : n ≤ a n := by
  have h : Feasible n {1} (box n) := by
    refine ⟨by simp [hn], Subset.rfl, ?_⟩
    intro x hx y _ u hu v _ e
    simp only [mem_singleton] at hx hu
    simp_all
  simpa using h.le_a

@[simp] theorem a_zero : a 0 = 0 := Nat.eq_zero_of_le_zero (upper 0)
@[simp] theorem a_one : a 1 = 1 := le_antisymm (upper 1) (lower le_rfl)

end A397205Lean

