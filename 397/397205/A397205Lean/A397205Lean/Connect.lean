import A397205Lean.Finish

namespace A397205Lean.SearchProof
open Finset Masks Slots Tail EarlySearch Profiles Visit

variable {n len best g u v : ℕ} {A B : Side} {order : ℕ → ℕ} {xs : List Pair}
  {z : State} (D : Data n)

theorem mask_unique {x y : ℕ} (h : values x = values y) : x = y := by
  apply Nat.eq_of_testBit_eq
  intro i
  exact Bool.eq_iff_iff.mpr (by rw [← succ_mem_values,← succ_mem_values,h])

theorem match_core (ok : z.OK n order xs len)
    (l : z.s.set = values u) (r : z.t.set = values v) :
    z.s.bits = u ∧ z.t.bits = v ∧ z.h = profile (lookup n) u v := by
  have a := ok.ratios
  rw [l,r] at a
  have b := main_profile n u v
  have x := main_sub a b Subset.rfl Subset.rfl
  have y := main_sub b a Subset.rfl Subset.rfl
  exact ⟨mask_unique l,mask_unique r,x.symm.trans ((Nat.and_comm ..).trans y)⟩

def PlainScores (best : ℕ) (z : State) :=
  ∀ qs ∈ run (endings D.p D.xs) D.gs (forbid z.h),
    (z.s.set.card+left qs)*(z.t.set.card+right qs) ≤ best

def SpecialScores (g best : ℕ) (z : State) := Finish D g z.s.bits z.t.bits z.h best

theorem small_finish (lo : n < 49) (norm : Normal n D.p A B)
    (ok : z.OK n order xs len)
    (l : z.s.set = A ∩ coreSet n) (r : z.t.set = B ∩ coreSet n)
    (hit : PlainScores D best z) : A.card*B.card ≤ best := by
  obtain ⟨u,v,qs,a,b,legal,_,x,y⟩ := plain D lo norm
  rw [← a] at l
  rw [← b] at r
  rw [← (match_core ok l r).2.2] at legal
  obtain ⟨m,mem,i,j⟩ := covers legal
  have h := hit m mem
  rw [l,r] at h
  exact (Nat.mul_le_mul (x.trans (Nat.add_le_add_left i _))
    (y.trans (Nat.add_le_add_left j _))).trans h

theorem large_finish (lo : 49 ≤ n) (hi : n ≤ 97) (sp : Special n g)
    (room : last (singles n).card D.rs ≤ n) (norm : Normal n D.p A B)
    (ok : z.OK n order xs len)
    (l : z.s.set = A ∩ coreSet n) (r : z.t.set = B ∩ coreSet n)
    (hit : SpecialScores D g best z) : A.card*B.card ≤ best := by
  obtain ⟨u,v,s,t,o,qs,q,info⟩ := special D lo hi sp norm
  obtain ⟨a,b,c⟩ := match_core ok (l.trans q.coreL.symm) (r.trans q.coreR.symm)
  unfold SpecialScores at hit
  rw [a,b,c] at hit
  exact finish_bound D lo hi norm room q info hit

end A397205Lean.SearchProof
