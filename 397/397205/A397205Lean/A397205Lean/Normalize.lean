import A397205Lean.Bounds
import Mathlib.Data.Nat.Prime.Basic

/-! Fixing a shared prime and allocating the remaining singleton groups. -/
namespace A397205Lean
open Finset
variable {n p : ℕ} {s t : Side}

structure Large (n p : ℕ) : Prop where
  prime : p.Prime
  le : p ≤ n
  half : n < 2*p

theorem Large.mem (hp : Large n p) : p ∈ box n := mem_box.mpr ⟨hp.prime.pos,hp.le⟩

theorem large_exists (lo : 2 ≤ n) (hi : n ≤ 97) :
    ∃ p ∈ ({2,3,5,7,13,23,43,61} : Side), Large n p := by
  by_cases h2 : n < 4
  · exact ⟨2,by decide,by constructor <;> first | decide | omega⟩
  by_cases h3 : n < 6
  · exact ⟨3,by decide,by constructor <;> first | decide | omega⟩
  by_cases h5 : n < 10
  · exact ⟨5,by decide,by constructor <;> first | decide | omega⟩
  by_cases h7 : n < 14
  · exact ⟨7,by decide,by constructor <;> first | decide | omega⟩
  by_cases h13 : n < 26
  · exact ⟨13,by decide,by constructor <;> first | decide | omega⟩
  by_cases h23 : n < 46
  · exact ⟨23,by decide,by constructor <;> first | decide | omega⟩
  by_cases h43 : n < 86
  · exact ⟨43,by decide,by constructor <;> first | decide | omega⟩
  exact ⟨61,by decide,by constructor <;> first | decide | omega⟩

theorem Large.only {x : ℕ} (hp : Large n p) (hx : x ∈ box n) (hd : p ∣ x) :
    x = p := by
  obtain ⟨a,b⟩ := mem_box.mp hx
  obtain ⟨k,rfl⟩ := hd
  have hh := hp.half
  have hk : k < 2 := by
    by_contra! h
    have := Nat.mul_le_mul_left p h
    omega
  have hn : k ≠ 0 := by intro e; simp [e] at a
  rw [show k = 1 by omega,mul_one]

theorem Large.product {x y : ℕ} (hp : Large n p)
    (hx : x ∈ box n) (hy : y ∈ box n) : p ∣ x*y ↔ x=p ∨ y=p := by
  rw [hp.prime.dvd_mul]
  exact or_congr ⟨hp.only hx, fun h => h.symm ▸ dvd_refl p⟩
    ⟨hp.only hy, fun h => h.symm ▸ dvd_refl p⟩

private theorem no_cross (hp : Large n p) (h : Feasible n s t) (hs : p ∉ s)
    (hd : p ∈ t → Disjoint s t) {y u v : ℕ} (hy : y ∈ t) (hu : u ∈ s) (hv : v ∈ t)
    (e : p*y = u*v) : False := by
  have d : p ∣ u*v := ⟨y,e.symm⟩
  rcases (hp.product (h.left hu) (h.right hv)).mp d with rfl | rfl
  · exact hs hu
  · have eq := Nat.eq_of_mul_eq_mul_left hp.prime.pos (e.trans (mul_comm _ _))
    exact disjoint_left.mp (hd hv) hu (eq ▸ hy)

theorem Feasible.addLeft (h : Feasible n s t) (hp : Large n p)
    (hd : p ∈ t → Disjoint s t) : Feasible n (insert p s) t := by
  by_cases hs : p ∈ s
  · rwa [insert_eq_of_mem hs]
  refine ⟨insert_subset hp.mem h.left,h.right,?_⟩
  intro x hx y hy u hu v hv e
  rcases mem_insert.mp hx with ex | xs
  · subst x
    rcases mem_insert.mp hu with eu | us
    · subst u
      exact ⟨rfl,Nat.eq_of_mul_eq_mul_left hp.prime.pos e⟩
    · exact (no_cross hp h hs hd hy us hv e).elim
  · rcases mem_insert.mp hu with eu | us
    · subst u
      exact (no_cross hp h hs hd hv xs hy e.symm).elim
    · exact h.valid xs hy us hv e

theorem Feasible.addRight (h : Feasible n s t) (hp : Large n p)
    (hd : p ∈ s → Disjoint s t) : Feasible n s (insert p t) :=
  (h.swap.addLeft hp (fun h' => (hd h').symm)).swap

theorem Feasible.share (h : Feasible n s t) (hp : Large n p) (hd : Disjoint s t) :
    Feasible n (insert p s) (insert p t) := by
  by_cases ht : p ∈ t
  · rw [insert_eq_of_mem ht]
    exact h.addLeft hp (fun _ => hd)
  exact (h.addLeft hp (fun _ => hd)).addRight hp
    (fun _ => disjoint_insert_left.mpr ⟨ht,hd⟩)

def Shared (n p : ℕ) (s t : Side) : Prop :=
  Feasible n s t ∧ p ∈ s ∧ p ∈ t

private theorem replaceLeft (h : Feasible n s t) (hp : Large n p) (hs : p ∉ s) :
    ∃ u v, Shared n p u v ∧ s.card ≤ u.card ∧ t.card ≤ v.card := by
  have sub : s \ t ⊆ s := sdiff_subset
  have f : Feasible n (s \ t) t :=
    ⟨sub.trans h.left,h.right,h.valid.restrict sub Subset.rfl⟩
  refine ⟨_,_,⟨f.share hp sdiff_disjoint,mem_insert_self ..,mem_insert_self ..⟩,?_,
    card_le_card (subset_insert _ _)⟩
  rw [card_insert_of_notMem (fun e => hs (sub e))]
  have := h.valid.common_le_one
  have := card_sdiff_add_card_inter s t
  omega

theorem Feasible.normalize (h : Feasible n s t) (hp : Large n p) :
    ∃ u v, Shared n p u v ∧ s.card ≤ u.card ∧ t.card ≤ v.card := by
  by_cases hs : p ∈ s
  · by_cases ht : p ∈ t
    · exact ⟨s,t,⟨h,hs,ht⟩,le_rfl,le_rfl⟩
    obtain ⟨v,u,⟨f,hv,hu⟩,a,b⟩ := replaceLeft h.swap hp ht
    exact ⟨u,v,⟨f.swap,hu,hv⟩,b,a⟩
  exact replaceLeft h hp hs

end A397205Lean

