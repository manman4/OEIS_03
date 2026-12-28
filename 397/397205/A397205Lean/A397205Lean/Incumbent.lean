import A397205Lean.Relaxation

/-! The current witness and the two kinds of early exits from a candidate list. -/
namespace A397205Lean.Incumbent
abbrev Pair := Side × Side

def value (p : Pair) := p.1.card * p.2.card

structure State where
  best : ℕ
  witness : Pair

def Good (n : ℕ) (s : State) :=
  s.best = 0 ∨ (value s.witness = s.best ∧ Feasible n s.witness.1 s.witness.2)

def start : State := ⟨0,(∅,∅)⟩

def update (s : State) (p : Pair) : State :=
  if s.best < value p then ⟨value p,p⟩ else s

variable {n : ℕ} {s : State} {p : Pair}

theorem start_good (n : ℕ) : Good n start := Or.inl rfl

theorem update_good (h : Good n s) (hp : Feasible n p.1 p.2) :
    Good n (update s p) := by
  unfold update
  split
  · exact Or.inr ⟨rfl,hp⟩
  · exact h

theorem update_score (s : State) (p : Pair) :
    (update s p).best = max s.best (value p) := by
  unfold update
  split
  · next h => exact (max_eq_right h.le).symm
  · next h => exact (max_eq_left (le_of_not_gt h)).symm

theorem run (h : Good n s) (xs : List Pair)
    (valid : ∀ q ∈ xs, Feasible n q.1 q.2) :
    Good n (xs.foldl update s) ∧ s.best ≤ (xs.foldl update s).best ∧
    ∀ q ∈ xs, value q ≤ (xs.foldl update s).best := by
  induction xs generalizing s with
  | nil => simp [h]
  | cons q qs ih =>
    obtain ⟨ok,le,hx⟩ := ih (update_good h (valid q (by simp)))
      (fun u hu => valid u (List.mem_cons_of_mem _ hu))
    rw [List.foldl_cons]
    rw [update_score] at le
    refine ⟨ok,(le_max_left ..).trans le,?_⟩
    intro u hu
    rcases List.mem_cons.mp hu with rfl|hm
    · exact (le_max_right ..).trans le
    · exact hx _ hm

theorem positive (h : Good n s) (pos : 0 < s.best) :
    value s.witness = s.best ∧ Feasible n s.witness.1 s.witness.2 :=
  h.resolve_left (Nat.ne_of_gt pos)

theorem stop {α : Type} {score : α → ℕ} {c u : α} {xs : List α}
    (ordered : (c::xs).Pairwise (fun x y => score y ≤ score x))
    (cut : score c ≤ s.best) (mem : u ∈ c::xs)
    (upper : value p ≤ score u) {later : State} (inc : s.best ≤ later.best) :
    value p ≤ later.best :=
  cache_prune upper (sorted_break ordered cut u mem) inc

/-- Only the relaxation depends on this key. The bound may be applied
to different actual prefixes, each with its own feasibility tests. -/
theorem shortlist_cut {d e a b x y k : ℕ} (bound : ℕ → ℕ → ℕ → ℕ)
    (h : a+b ≤ k) (h' : x+y ≤ k)
    (key : Index.index k d k a b = Index.index k e k x y)
    (drop : bound d a b ≤ s.best) {later : State} (inc : s.best ≤ later.best)
    (upper : value p ≤ bound e x y) : value p ≤ later.best := by
  obtain ⟨rfl,_,rfl,rfl⟩ := Index.index_inj h le_rfl h' le_rfl key
  exact cache_prune upper drop inc

end A397205Lean.Incumbent
