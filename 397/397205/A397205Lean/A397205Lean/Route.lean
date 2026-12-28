import A397205Lean.Permission
import A397205Lean.CombineEarly

namespace A397205Lean.SearchProof
open Finset Slots Masks Profiles EarlySearch Tail Crossing

structure Data (n : ℕ) where
  mask : ℕ → ℕ
  w : ℕ
  p : ℕ
  xs : List ℕ
  rs : Rows
  std : ∀ r ∈ outerList n, Ordinary n r (mask r)
  single : values w = singles n
  scanEq : scan w = p::xs
  matchRows : MatchRows (groups n mask (outerList n)) rs
  sorted : ∀ r ∈ rs, r.Pairwise desc

variable {n : ℕ} {A B : Side} {g u v s t : ℕ} {o : Option Bool}
variable (D : Data n)

noncomputable def Data.gs := groups n D.mask (outerList n)

theorem Data.big : Large n D.p := (Allocation.head D.scanEq D.single).1

def PathInfo (d : ℕ) (l r : Side) (qs : Path) :=
  Legal (endings D.p D.xs) D.gs d qs ∧
  Full (singles n).card D.rs d (left qs) (right qs) ∧
  A.card ≤ l.card + left qs ∧ B.card ≤ r.card + right qs

theorem plain (lo : n < 49) (norm : Normal n D.p A B) :
    ∃ u v qs, values u = A ∩ coreSet n ∧ values v = B ∩ coreSet n ∧
      PathInfo (A:=A) (B:=B) D (forbid (profile (lookup n) u v)) (values u) (values v) qs := by
  have f := norm.1.1
  obtain ⟨u,a⟩ := encode (s:=A ∩ coreSet n) (inter_subset_left.trans f.left)
  obtain ⟨v,b⟩ := encode (s:=B ∩ coreSet n) (inter_subset_left.trans f.right)
  obtain ⟨qs,h,x,y⟩ := restore (by omega) D.std D.scanEq D.single norm
    (by rw [residual_small lo]; exact a) (by rw [residual_small lo]; exact b)
    (core_allowed lo D.big norm a b)
  exact ⟨u,v,qs,a,b,h,EarlySearch.path D.scanEq D.single D.matchRows h,x,y⟩

theorem special (lo : 49 ≤ n) (hi : n ≤ 97) (sp : Special n g)
    (norm : Normal n D.p A B) :
    ∃ u v s t o qs, Split n g A B u v s t o ∧
      PathInfo (A:=A) (B:=B) D (word n u v s t o) (A ∩ residual n) (B ∩ residual n) qs := by
  obtain ⟨u,v,s,t,o,q⟩ := split_exists lo hi sp D.big norm
  obtain ⟨qs,h,x,y⟩ := restore hi D.std D.scanEq D.single norm rfl rfl
    (q.allowed lo hi D.big norm)
  exact ⟨u,v,s,t,o,qs,q,h,EarlySearch.path D.scanEq D.single D.matchRows h,x,y⟩

theorem word_extra (n u v s t : ℕ) (o : Option Bool) :
    ∃ extra, word n u v s t o = (forbid (profile (lookup n) u v) |||
      forbid (profile (lookup n) s t)) ||| extra := by
  unfold word
  split
  · exact ⟨0,by simp [Crossing.base]⟩
  · exact ⟨forbid (bridgeFlags n s t u v) ||| extra49 n s t o,by
      simp only [late,Crossing.base,Nat.or_assoc]⟩

end A397205Lean.SearchProof
