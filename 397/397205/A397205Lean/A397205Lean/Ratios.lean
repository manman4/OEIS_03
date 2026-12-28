import A397205Lean.Definitions
import Mathlib.Data.Nat.GCD.Basic

/-! Ratios are compared by cross multiplication, with the direction retained
for pairs lying on different sides. -/
namespace A397205Lean
open Finset
variable {n : ℕ} {s t : Side}

def RepeatRatio (s t : Side) : Prop :=
  ∃ x ∈ s, ∃ u ∈ s, ∃ v ∈ t, ∃ y ∈ t, u < x ∧ y < v ∧ x*y = u*v

private theorem flip_lt {u x y v : ℕ} (h : u < x) (hy : 0 < y)
    (e : x*y = u*v) : y < v := by
  by_contra! h'
  exact (Nat.mul_lt_mul_of_pos_right h hy).not_ge
    (e.trans_le (Nat.mul_le_mul_left u h'))

theorem valid_iff_no_ratio (hs : s ⊆ box n) (ht : t ⊆ box n) :
    Valid s t ↔ ¬ RepeatRatio s t := by
  constructor
  · rintro h ⟨x,hx,u,hu,v,hv,y,hy,e,_,he⟩
    exact e.ne (h hu hv hx hy he.symm).1
  · intro h x hx y hy u hu v hv e
    rcases lt_trichotomy x u with l | rfl | l
    · exact (h ⟨u,hu,x,hx,y,hy,v,hv,l,flip_lt l (mem_box.mp (ht hv)).1 e.symm,e.symm⟩).elim
    · exact ⟨rfl,Nat.eq_of_mul_eq_mul_left (mem_box.mp (hs hx)).1 e⟩
    · exact (h ⟨x,hx,u,hu,v,hv,y,hy,l,flip_lt l (mem_box.mp (ht hy)).1 e,e⟩).elim

/-- A collision with swapped groups compares x/y in one group
and u/v in the other. The direction of the ratio must also match. -/
theorem directed_ratio {x y u v : ℕ} (hy : 0 < y) (hv : 0 < v) :
    x*v = u*y ↔
      (x > y ∧ u > v ∧ x*v = u*y) ∨
      (x < y ∧ u < v ∧ y*u = v*x) ∨ (x = y ∧ u = v) := by
  constructor
  · intro h
    rcases lt_trichotomy x y with l | rfl | l
    · refine Or.inr (Or.inl ⟨l,?_,by rw [mul_comm y, mul_comm v,h]⟩)
      by_contra! e
      have := (Nat.mul_lt_mul_of_pos_right l hv).trans_le
        ((mul_comm y v).trans_le (Nat.mul_le_mul_right y e))
      exact this.ne h
    · exact Or.inr (Or.inr ⟨rfl,Nat.eq_of_mul_eq_mul_right hy
        (h.symm.trans (mul_comm _ _))⟩)
    · refine Or.inl ⟨l,?_,h⟩
      by_contra! e
      have := (Nat.mul_lt_mul_of_pos_right l hv).trans_le h.le
      exact this.not_ge ((Nat.mul_le_mul_right y e).trans_eq (mul_comm _ _))
  · rintro (⟨_,_,h⟩ | ⟨_,_,h⟩ | ⟨rfl,rfl⟩)
    · exact h
    · exact (mul_comm _ _).trans (h.symm.trans (mul_comm _ _))
    · exact mul_comm _ _

theorem ratio_multiple {a b x y : ℕ} (hb : 0 < b) (hy : 0 < y)
    (cop : Nat.Coprime a b) :
    x*b = a*y ↔ ∃ k : ℕ, 0 < k ∧ x = k*a ∧ y = k*b := by
  constructor
  · intro e
    have h : b ∣ a*y := ⟨x,e.symm.trans (mul_comm _ _)⟩
    obtain ⟨k,hk⟩ := cop.symm.dvd_of_dvd_mul_left h
    rw [mul_comm] at hk
    refine ⟨k,?_,Nat.eq_of_mul_eq_mul_right hb ?_,hk⟩
    · by_contra! h0
      simp [Nat.eq_zero_of_le_zero h0] at hk
      omega
    · rw [e,hk,mul_left_comm a, mul_assoc]
  · rintro ⟨k,_,rfl,rfl⟩
    rw [mul_assoc,mul_left_comm a]

theorem large_ratio_unique {a b x y : ℕ} (hb : 0 < b)
    (hx : x ≤ n) (hy : 0 < y) (cop : Nat.Coprime a b)
    (big : n < 2*a) (e : x*b = a*y) : x = a ∧ y = b := by
  obtain ⟨k,hk,rfl,rfl⟩ := (ratio_multiple hb hy cop).mp e
  have l : k < 2 := by
    by_contra! l
    exact big.not_ge ((Nat.mul_le_mul_right a l).trans hx)
  simp [show k = 1 by omega]

end A397205Lean

