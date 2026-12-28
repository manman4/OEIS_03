import A397205Lean.TailPass
import A397205Lean.JoinTest
import A397205Lean.Allocation

namespace A397205Lean.Tail
open Masks Finset Slots

def Block (n : ℕ) (m : Move) :=
  Feasible n m.s m.t ∧ Disjoint m.s m.t ∧
    ∃ s t, values s = m.s ∧ values t = m.t ∧ profile (lookup n) s t = m.flags

def Tagged (p : ℕ) (u : Move) :=
  ∀ x ∈ u.s ∪ u.t, p ∣ x

def Test (n : ℕ) (m u : Move) := Apart n m u ∧ (PairOK m u ↔ Clear m u)

variable {n p : ℕ} {m u : Move}

theorem ordinary_pair (hi : n ≤ 97) (hp : p ∈ primes n) (out : Outer n p)
    (a : Block n m) (b : Block n u)
    (free : Free p (m.s ∪ m.t)) (tag : Tagged p u) : Test n m u := by
  refine ⟨fun x hx y hy eq => free x hx ((eq p out).mpr (tag y hy)),?_⟩
  obtain ⟨hm,_,s,t,es,et,ef⟩ := a
  obtain ⟨hu,du,v,w,ev,ew,eg⟩ := b
  have co (x) (hx : x ∈ u.s ∪ u.t) :=
    out.coefficients.mp ⟨union_subset hu.left hu.right hx,tag x hx⟩
  have once : Once p (u.s ∪ u.t) := by
    intro x hx
    obtain ⟨i,mem,eq⟩ := co x hx
    exact ⟨i,eq,out.coeff_free out hi mem⟩
  have cov := ordinary_covered hi hp out (l:=u.s) (r:=u.t) co
  unfold PairOK Clear
  rw [← ef,← eg]
  rw [← es,← et] at free hm ⊢
  rw [← ev,← ew] at hu du once cov ⊢
  exact join_test hi out.1 hm hu (fun _ x => free _ (mem_union_left _ x))
    (fun _ x => free _ (mem_union_right _ x))
    (fun _ x => once _ (mem_union_left _ x)) (fun _ x => once _ (mem_union_right _ x)) du cov

end A397205Lean.Tail
