import A397205Lean.LinkPath

/-! An evaluation records terminal frontier scores, full-key hits on a
completed earlier evaluation, and the recursive calls required by each
shortlist. Bounds at omitted calls use the final incumbent. -/
namespace A397205Lean.EarlySearch
open Masks Tail Profiles Relaxation

def top (n : ℕ) (rs : Rows) (d a b : ℕ) (m : Move) :=
  bestOmit (rows n (table forbid (singles n).card rs)
    (Profiles.low d ||| Profiles.low (forbid m.flags))) (a+m.s.card) (b+m.t.card)

inductive Eval (n p : ℕ) (xs : List ℕ) :
    Groups → Rows → ℕ → ℕ → ℕ → ℕ → Prop
  | terminal {gs rs d a b best}
      (scores : ∀ q ∈ run (endings p xs) gs d, (a+left q)*(b+right q) ≤ best) :
      Eval n p xs gs rs d a b best
  | cached {gs rs d a b e x y mask old best}
      (live : Live gs mask)
      (hd : d &&& mask < 2^84) (he : e &&& mask < 2^84)
      (ha : a ≤ 97) (hx : x ≤ 97)
      (eq : Keys.state (d &&& mask) a b = Keys.state (e &&& mask) x y)
      (earlier : Eval n p xs gs rs d a b old) (inc : old ≤ best) :
      Eval n p xs gs rs e x y best
  | step {g gs r rs d a b best mask}
      (live : Live (g::gs) mask) (aligned : MatchRows gs rs)
      (ord : ∀ z ∈ rs, z.Pairwise desc) (room : last (singles n).card rs ≤ n)
      (next : ∀ m ∈ g, m.flags &&& Profiles.low d = 0 → best < top n rs d a b m →
        m.flags &&& (d &&& mask) = 0 →
        Eval n p xs gs rs ((d &&& mask) ||| forbid m.flags) (a+m.s.card) (b+m.t.card) best) :
      Eval n p xs (g::gs) (r::rs) d a b best

theorem Eval.bound {w n p d a b best : ℕ} {xs : List ℕ} {gs : Groups} {rs : Rows}
    (e : scan w = p::xs) (h : values w = singles n)
    (ev : Eval n p xs gs rs d a b best) :
    Seen.Bound (endings p xs) gs d a b best := by
  induction ev with
  | terminal scores => exact (max_iff ..).mp scores
  | cached live hd he ha hx eq _ inc ih => exact Seen.replay live hd he ha hx eq ih inc
  | @step g gs r rs d a b best mask live aligned ord room _ ih =>
    intro q legal
    cases legal with
    | @step _ _ _ m ms mem pass rest =>
      have bound := early_top ord room pass (path e h aligned rest) (a+m.s.card) (b+m.t.card)
      have pr := legal_project live (Legal.step mem pass rest)
      have goal : (a+m.s.card+left ms)*(b+m.t.card+right ms) ≤ best := by
        by_cases cut : top n rs d a b m ≤ best
        · exact bound.2.trans cut
        · cases pr with
          | step _ ok more => exact ih m mem bound.1 (lt_of_not_ge cut) ok ms more
      simpa only [left,right,List.map_cons,List.sum_cons,Nat.add_assoc] using goal

end A397205Lean.EarlySearch
