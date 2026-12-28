import A397205Lean.Prices

/-! These predicates record the finite comparisons made at a fixed core.
All thresholds use the final best, so improvements found earlier need
not be replayed in the same order. -/
namespace A397205Lean.SearchProof
open Finset Slots Masks Profiles EarlySearch Tail Crossing

variable {n g u v s t best : ℕ} {A B : Side} {o : Option Bool} (D : Data n)

noncomputable def delayedScore (n u v s t x y : ℕ) : ℕ := by
  classical
  exact placed (canAdd n s t v) (canAdd n s t u) x y

theorem allowed_score {x y : ℕ} (m : permitted n u v s t o) :
    adjust x y o ≤ delayedScore n u v s t x y := by
  classical
  unfold delayedScore
  apply placed_optimal
  cases o with
  | none => exact .inr (.inr (by simp [adjust,use49,other49]))
  | some c =>
    cases c
    · exact .inr (.inl ⟨m,by simp [adjust,use49,other49,place,add_comm 1]⟩)
    · exact .inl ⟨m,by simp [adjust,use49,other49,place,add_comm 1]⟩

def Delay (u v h s t best : ℕ) :=
  ∀ qs ∈ run (endings D.p D.xs) D.gs (Crossing.base h n s t),
    delayedScore n u v s t (size u s+left qs) (size v t+right qs) ≤ best

def Calls (u v h s t best : ℕ) :=
  ∀ o, permitted n u v s t o →
    best < branchCost (costs D h (profile (lookup n) s t)) (size u s) (size v t) o →
    Eval n D.p D.xs D.gs D.rs (late h n s t u v o)
      ((use49 o).card+size u s) ((other49 o).card+size v t) best

def Finish (g u v h best : ℕ) :=
  ∀ s t, makeMove n s t ∈ options n g →
    let f := profile (lookup n) s t
    f &&& Profiles.low (forbid h) = 0 →
    best < peak (costs D h f) (size u s) (size v t) →
    f &&& forbid h = 0 →
    (n < 77 → Delay D u v h s t best) ∧
    (77 ≤ n → Calls D u v h s t best)

theorem delayed_bound {qs : Path} (lt : n < 77)
    (perm : permitted n u v s t o)
    (d : Delay D u v (profile (lookup n) u v) s t best)
    (legal : Legal (endings D.p D.xs) D.gs (word n u v s t o) qs) :
    adjust (size u s+left qs) (size v t+right qs) o ≤ best := by
  classical
  simp only [word,if_pos lt] at legal
  obtain ⟨z,hz,dom⟩ := covers legal
  exact (allowed_score perm).trans
    ((Frontier.delayed left right dom (size u s) (size v t)
      (canAdd n s t v) (canAdd n s t u)).trans (d z hz))

theorem called_bound {qs : Path} (ge : 77 ≤ n)
    (perm : permitted n u v s t o)
    (c : Calls D u v (profile (lookup n) u v) s t best)
    (high : best < branchCost (costs D (profile (lookup n) u v)
      (profile (lookup n) s t)) (size u s) (size v t) o)
    (legal : Legal (endings D.p D.xs) D.gs (word n u v s t o) qs) :
    adjust (size u s+left qs) (size v t+right qs) o ≤ best := by
  simp only [word,if_neg (Nat.not_lt.mpr ge)] at legal
  have h := Eval.bound D.scanEq D.single (c o perm high) qs legal
  simpa only [adjust,Nat.add_assoc] using h

theorem finish_bound (lo : 49 ≤ n) (hi : n ≤ 97) (norm : Normal n D.p A B)
    (room : last (singles n).card D.rs ≤ n)
    {qs : Path} (q : Split n g A B u v s t o)
    (info : PathInfo (A:=A) (B:=B) D (word n u v s t o) (A ∩ residual n) (B ∩ residual n) qs)
    (finish : Finish D g u v (profile (lookup n) u v) best) :
    A.card*B.card ≤ best := by
  obtain ⟨lowOk,bound,upper⟩ := price D room q info
  by_contra! high
  have branch := lt_of_lt_of_le high (bound.trans upper)
  have top := lt_of_lt_of_le branch (branchCost_le ..)
  obtain ⟨d,c⟩ := finish s t q.move lowOk top q.clear
  have perm := guard lo hi norm q
  apply (not_le.mpr high)
  apply bound.trans
  by_cases lt : n < 77
  · exact delayed_bound D lt perm (d lt) info.1
  · exact called_bound D (by omega) perm (c (by omega)) branch info.1

end A397205Lean.SearchProof
