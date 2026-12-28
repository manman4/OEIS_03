import A397205Lean.Mixed
import A397205Lean.Absent

/-! A separated group contributes exactly one factor p to each element.
Products have p-adic order zero, one or two. -/
namespace A397205Lean.Slots
open Finset Masks
variable {n p : ℕ} {s t u v : Side}

def Free (p : ℕ) (s : Side) := ∀ x ∈ s, ¬p ∣ x
def Once (p : ℕ) (u : Side) := ∀ x ∈ u, ∃ i, x=p*i ∧ ¬p ∣ i

theorem Once.dvd (h : Once p u) {x} (hx : x ∈ u) : p ∣ x :=
  let ⟨i,e,_⟩ := h x hx
  ⟨i,e⟩

def order (p z : ℕ) : ℕ := if p*p ∣ z then 2 else if p ∣ z then 1 else 0

theorem zero_order (hp : Nat.Prime p) {x y} (a : ¬p ∣ x) (b : ¬p ∣ y) :
    order p (x*y) = 0 := by
  have d : ¬p ∣ x*y := fun h => (hp.dvd_mul.mp h).elim a b
  have f : ¬p*p ∣ x*y := fun h => d (dvd_trans (dvd_mul_right ..) h)
  simp [order,d,f]

theorem mixed_order (hp : Nat.Prime p) {x y} (a : ¬p ∣ x)
    (b : ∃ i, y=p*i ∧ ¬p ∣ i) : order p (x*y) = 1 := by
  obtain ⟨i,rfl,e⟩ := b
  rw [mul_left_comm]
  have f : ¬p*p ∣ p*(x*i) := by
    intro h
    exact (hp.dvd_mul.mp (Nat.dvd_of_mul_dvd_mul_left hp.pos h)).elim a e
  simp [order,f]

theorem two_order {x y} (a : p ∣ x) (b : p ∣ y) : order p (x*y) = 2 :=
  if_pos (Nat.mul_dvd_mul a b)

theorem combine (hp : Nat.Prime p) (fs : Free p s) (ft : Free p t)
    (gu : Once p u) (gv : Once p v) (a : Valid s t) (b : Valid u v) :
    Valid (s ∪ u) (t ∪ v) ↔ Safe s t u v := by
  constructor
  · intro h
    refine ⟨h.restrict subset_union_left subset_union_right,
      h.restrict subset_union_right subset_union_left,?_⟩
    intro x hx y hy z hz w hw eq
    have f := (h (mem_union_left _ hx) (mem_union_right _ hy)
      (mem_union_right _ hz) (mem_union_left _ hw) eq).1
    exact fs x hx (f.symm ▸ gu.dvd hz)
  · intro h x hx y hy z hz w hw eq
    have r := congrArg (order p) eq
    have r10 {i j} (l : i ∈ u) (m : j ∈ t) : order p (i*j) = 1 :=
      (congrArg (order p) (mul_comm ..)).trans (mixed_order hp (ft _ m) (gu _ l))
    rcases mem_union.mp hx with hx|hx <;> rcases mem_union.mp hy with hy|hy <;>
      rcases mem_union.mp hz with hz|hz <;> rcases mem_union.mp hw with hw|hw
    · exact a hx hy hz hw eq
    · rw [zero_order hp (fs _ hx) (ft _ hy),mixed_order hp (fs _ hz) (gv _ hw)] at r; contradiction
    · rw [zero_order hp (fs _ hx) (ft _ hy),r10 hz hw] at r; contradiction
    · rw [zero_order hp (fs _ hx) (ft _ hy),two_order (gu.dvd hz) (gv.dvd hw)] at r; contradiction
    · rw [mixed_order hp (fs _ hx) (gv _ hy),zero_order hp (fs _ hz) (ft _ hw)] at r; contradiction
    · exact h.1 hx hy hz hw eq
    · exact (h.2.2 _ hx _ hy _ hz _ hw eq).elim
    · rw [mixed_order hp (fs _ hx) (gv _ hy),two_order (gu.dvd hz) (gv.dvd hw)] at r; contradiction
    · rw [r10 hx hy,zero_order hp (fs _ hz) (ft _ hw)] at r; contradiction
    · exact (h.2.2 _ hz _ hw _ hx _ hy eq.symm).elim
    · exact h.2.1 hx hy hz hw eq
    · rw [r10 hx hy,two_order (gu.dvd hz) (gv.dvd hw)] at r; contradiction
    · rw [two_order (gu.dvd hx) (gv.dvd hy),zero_order hp (fs _ hz) (ft _ hw)] at r; contradiction
    · rw [two_order (gu.dvd hx) (gv.dvd hy),mixed_order hp (fs _ hz) (gv _ hw)] at r; contradiction
    · rw [two_order (gu.dvd hx) (gv.dvd hy),r10 hz hw] at r; contradiction
    · exact b hx hy hz hw eq

end A397205Lean.Slots
