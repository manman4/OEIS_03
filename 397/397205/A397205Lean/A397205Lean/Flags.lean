import A397205Lean.Collisions
import A397205Lean.Reduced

/-! The four ratio directions. Comparisons use the larger endpoint first.
In the exchange case the roles of the two groups in a product are reversed. -/
namespace A397205Lean
open Finset
variable {s t : Side} {x y u v : ℕ}

def Hit (x y u v : ℕ) : Prop :=
  (u < x ∧ v < y ∧ reduced x u = reduced y v) ∨
  (x < u ∧ y < v ∧ reduced u x = reduced v y)

theorem hit_iff (hx : 0 < x) (hy : 0 < y) (hu : 0 < u) (hv : 0 < v) :
    Hit x y u v ↔ x*v = y*u ∧ x ≠ u := by
  unfold Hit
  rw [reduced_iff hx hu hy hv,reduced_iff hu hx hv hy]
  constructor
  · rintro (⟨a,_,e⟩ | ⟨a,_,e⟩)
    · exact ⟨e,a.ne'⟩
    · exact ⟨(mul_comm ..).trans (e.symm.trans (mul_comm ..)),a.ne⟩
  · rintro ⟨e,d⟩
    rcases lt_or_gt_of_ne d with l | l
    · right
      have f : u*y = v*x := (mul_comm ..).trans (e.symm.trans (mul_comm ..))
      refine ⟨l,?_,f⟩
      by_contra! k
      exact (Nat.mul_lt_mul_of_pos_right l hy).not_ge
        (f.trans_le ((Nat.mul_le_mul_right x k).trans_eq (mul_comm ..)))
    · left
      refine ⟨l,?_,e⟩
      by_contra! k
      exact (Nat.mul_lt_mul_of_pos_right l hv).not_ge
        (e.trans_le ((Nat.mul_le_mul_right u k).trans_eq (mul_comm ..)))

/-- The first group supplies x,u on the left and the second supplies y,v
on the right. Equal endpoints would repeat the identical ordered pair. -/
theorem parallel_iff (hx : 0 < x) (hy : 0 < y) (hu : 0 < u) (hv : 0 < v) :
    (x*y = u*v ∧ (x,y) ≠ (u,v)) ↔ Hit x v u y := by
  rw [hit_iff hx hv hu hy,mul_comm v u]
  constructor
  · rintro ⟨e,d⟩
    refine ⟨e,?_⟩
    rintro rfl
    exact d (Prod.ext rfl (Nat.eq_of_mul_eq_mul_left hx e))
  · exact fun h => ⟨h.1,fun e => h.2 (Prod.mk.inj e).1⟩

theorem ratio_one_absent (hc : (s ∩ t).card ≤ 1)
    (xs : x ∈ s) (xt : x ∈ t) (ys : y ∈ s) (yt : y ∈ t) : x=y :=
  card_le_one.mp hc _ (mem_inter.mpr ⟨xs,xt⟩) _ (mem_inter.mpr ⟨ys,yt⟩)

/-- Group one supplies x on the left and v on the right. Both groups
must therefore realize the same directed cross ratio. -/
theorem exchanged_iff {n : ℕ} (hx : x ∈ s) (hy : y ∈ t) (hu : u ∈ s) (hv : v ∈ t)
    (hs : s ⊆ box n) (ht : t ⊆ box n) (hc : (s ∩ t).card ≤ 1)
    (different : ¬ Same n x y) :
    x*y = u*v ↔ Hit x u v y := by
  have px := (mem_box.mp (hs hx)).1
  have py := (mem_box.mp (ht hy)).1
  have pu := (mem_box.mp (hs hu)).1
  have pv := (mem_box.mp (ht hv)).1
  rw [hit_iff px pu pv py]
  refine ⟨fun e => ⟨e,?_⟩,And.left⟩
  rintro rfl
  have ey : y = u := Nat.eq_of_mul_eq_mul_left px (e.trans (mul_comm ..))
  subst u
  have eq := ratio_one_absent hc hx hv hu hy
  subst y
  exact different (fun _ _ => Iff.rfl)

inductive Lane where
  | ss | tt | st | ts
  deriving DecidableEq

namespace Lane
def blocked : Lane → Lane
  | ss => tt
  | tt => ss
  | st => st
  | ts => ts

def conflicts : Lane → Lane → Prop
  | ss,tt | tt,ss | st,st | ts,ts => True
  | _,_ => False

theorem blocked_iff (a b : Lane) : a.blocked = b ↔ conflicts a b := by
  cases a <;> cases b <;> simp [blocked,conflicts]

theorem twice (a : Lane) : a.blocked.blocked = a := by cases a <;> rfl

def forbids (f : ℕ → Lane → Prop) (k : ℕ) (a : Lane) := f k a.blocked

theorem overlap (f g : ℕ → Lane → Prop) :
    (∃ k a, forbids f k a ∧ g k a) ↔ ∃ k a b, f k a ∧ g k b ∧ conflicts a b := by
  constructor
  · rintro ⟨k,a,h,e⟩
    exact ⟨k,a.blocked,a,h,e,(blocked_iff ..).mp (twice a)⟩
  · rintro ⟨k,a,b,h,e,c⟩
    have z := (blocked_iff a b).mpr c
    subst b
    exact ⟨k,a.blocked,by simp [forbids,twice,h],e⟩

theorem union (f g : ℕ → Lane → Prop) (k : ℕ) (a : Lane) :
    forbids (fun i b => f i b ∨ g i b) k a ↔ forbids f k a ∨ forbids g k a := Iff.rfl

theorem project (f : ℕ → Lane → Prop) (m k : ℕ) (a : Lane) :
    forbids (fun i b => i < m ∧ f i b) k a ↔ k < m ∧ forbids f k a := Iff.rfl
end Lane
end A397205Lean

