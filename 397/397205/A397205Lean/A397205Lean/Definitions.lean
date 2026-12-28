import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Prod
import Mathlib.Data.Finset.Max
import Mathlib.Order.Interval.Finset.Nat

/-! The extremum for A397205. Ordered pairs are distinguished even when
the two sets intersect. Allowing empty sides also defines the value at 0. -/
namespace A397205Lean
open Finset

abbrev Side := Finset ℕ
def box (n : ℕ) : Side := Icc 1 n

@[simp] theorem mem_box {n x : ℕ} : x ∈ box n ↔ 1 ≤ x ∧ x ≤ n := mem_Icc
@[simp] theorem card_box (n : ℕ) : (box n).card = n := by
  simp [box, Nat.card_Icc]

def Valid (s t : Side) : Prop :=
  ∀ ⦃x⦄, x ∈ s → ∀ ⦃y⦄, y ∈ t → ∀ ⦃u⦄, u ∈ s → ∀ ⦃v⦄, v ∈ t →
    x * y = u * v → x = u ∧ y = v

theorem valid_iff_injOn (s t : Side) :
    Valid s t ↔ Set.InjOn (fun p : ℕ × ℕ => p.1 * p.2) ↑(s ×ˢ t) := by
  constructor
  · rintro h ⟨x,y⟩ hp ⟨u,v⟩ hq e
    obtain ⟨hx,hy⟩ := mem_product.mp hp
    obtain ⟨hu,hv⟩ := mem_product.mp hq
    exact Prod.ext (h hx hy hu hv e).1 (h hx hy hu hv e).2
  · intro h x hx y hy u hu v hv e
    have r : (x,y) = (u,v) :=
      h (mem_product.mpr ⟨hx,hy⟩) (mem_product.mpr ⟨hu,hv⟩) e
    exact Prod.mk.inj r

variable {n m : ℕ} {s t u v : Side}

theorem Valid.restrict (h : Valid s t) (hs : u ⊆ s) (ht : v ⊆ t) : Valid u v :=
  fun _ hx _ hy _ ha _ hb => h (hs hx) (ht hy) (hs ha) (ht hb)

theorem Valid.swap (h : Valid s t) : Valid t s := by
  intro x hx y hy a ha b hb e
  exact (h hy hx hb ha (by simpa only [mul_comm y x, mul_comm b a] using e)).symm

structure Feasible (n : ℕ) (s t : Side) : Prop where
  left : s ⊆ box n
  right : t ⊆ box n
  valid : Valid s t

theorem Feasible.swap (h : Feasible n s t) : Feasible n t s :=
  ⟨h.right, h.left, h.valid.swap⟩

theorem Feasible.enlarge (h : Feasible n s t) (e : n ≤ m) : Feasible m s t := by
  have sub : box n ⊆ box m := fun _ hx =>
    mem_box.mpr ⟨(mem_box.mp hx).1, (mem_box.mp hx).2.trans e⟩
  exact ⟨h.left.trans sub, h.right.trans sub, h.valid⟩

private theorem extremum (n : ℕ) :
    ∃ s t, Feasible n s t ∧ ∀ u v, Feasible n u v → u.card * v.card ≤ s.card * t.card := by
  classical
  let pairs := ((box n).powerset ×ˢ (box n).powerset).filter
    (fun p => Valid p.1 p.2)
  have mem (p : Side × Side) : p ∈ pairs ↔ Feasible n p.1 p.2 := by
    simp only [pairs, mem_filter, mem_product, mem_powerset]
    exact ⟨fun h => ⟨h.1.1,h.1.2,h.2⟩, fun h => ⟨⟨h.left,h.right⟩,h.valid⟩⟩
  have ne : pairs.Nonempty := by
    refine ⟨(∅,∅), (mem _).mpr ⟨empty_subset _,empty_subset _,?_⟩⟩
    simp [Valid]
  obtain ⟨p,hp,h⟩ := pairs.exists_max_image (fun p => p.1.card * p.2.card) ne
  exact ⟨p.1,p.2,(mem p).mp hp,fun u v huv => h (u,v) ((mem _).mpr huv)⟩

noncomputable def a (n : ℕ) : ℕ :=
  (extremum n).choose.card * (extremum n).choose_spec.choose.card

theorem attained (n : ℕ) : ∃ s t, Feasible n s t ∧ s.card * t.card = a n :=
  ⟨_,_,(extremum n).choose_spec.choose_spec.1,rfl⟩

theorem Feasible.le_a (h : Feasible n s t) : s.card * t.card ≤ a n :=
  (extremum n).choose_spec.choose_spec.2 s t h

theorem monotone_a (e : n ≤ m) : a n ≤ a m := by
  obtain ⟨s,t,h,rfl'⟩ := attained n
  exact rfl' ▸ (h.enlarge e).le_a

end A397205Lean

