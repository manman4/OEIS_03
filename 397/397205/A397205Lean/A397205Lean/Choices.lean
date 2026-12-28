import A397205Lean.Track

/-! The three choices made at a core position. The right branch
requires a previous left selection, but skipping needs no such test. -/
namespace A397205Lean.Visit
open Slots Masks Finset

structure State where
  s : Reg
  t : Reg
  h : ℕ
  skip : ℕ

def State.OK (n : ℕ) (order : ℕ → ℕ) (xs : List Pair) (i : ℕ) (q : State) :=
  Inv n order xs i q.skip q.s q.t q.h

def State.Follows (order : ℕ → ℕ) (i : ℕ) (q : State) (a b : Side) :=
  Tracks order i q.s q.t a b

def start : State := ⟨⟨0,0,0⟩,⟨0,0,0⟩,0,0⟩

inductive Child (i x f u g v : ℕ) (q : State) : State → Prop
  | left (ok : u &&& q.t.extra = 0 ∧ f &&& forbid q.h = 0) :
    Child i x f u g v q ⟨q.s.put i x u,q.t,q.h ||| (f ||| g <<< 2),q.skip⟩
  | right (prev : q.s.idx ≠ 0) (ok : v &&& q.s.extra = 0 ∧ g &&& q.h = 0) :
    Child i x f u g v q ⟨q.s,q.t.put i x v,q.h ||| (g <<< 1 ||| f <<< 3),q.skip⟩
  | skip : Child i x f u g v q ⟨q.s,q.t,q.h,q.skip+1⟩

variable {n len i f u g v : ℕ} {order : ℕ → ℕ} {xs : List Pair}
  {q z : State} {a b : Side}

theorem Child.preserves (hi : n ≤ 97) (lay : Layout n len order)
    (lt : i < len) (all : ∀ z, Extra n z → z ∈ xs)
    (inv : q.OK n order xs i) (l : Row n (order i) xs q.s f u)
    (r : Row n (order i) xs q.t g v) (step : Child i (order i) f u g v q z) :
    z.OK n order xs (i+1) := by
  unfold State.OK at inv
  cases step with
  | left ok => exact inv.leftStep hi lay lt all l r ok
  | right _ ok => exact inv.rightStep lay lt all l r ok
  | skip => exact inv.skipStep

theorem choose (hi : n ≤ 97) (lay : Layout n len order) (lt : i < len)
    (all : ∀ z, Extra n z → z ∈ xs) (inv : q.OK n order xs i)
    (l : Row n (order i) xs q.s f u) (r : Row n (order i) xs q.t g v)
    (goal : Target n len order a b) (atI : q.Follows order i a b) :
    ∃ z, Child i (order i) f u g v q z ∧ z.Follows order (i+1) a b := by
  unfold State.OK at inv
  unfold State.Follows at atI
  have x := lay.mem i lt
  have pos := (mem_box.mp (mem_core.mp x).1).1
  obtain ⟨sa,tb⟩ := atI.sub
  by_cases m : order i ∈ a
  · have sub := insert_subset m sa
    have d := goal.dis.mono sub tb
    have ok := (test_left hi inv.good (inv.l.prior lay lt)
      (insert_subset x (inv.l.subset lay lt.le)) d all l.more inv.r.more
      l.short inv.ratios).mpr (goal.valid.restrict sub tb)
    exact ⟨_,.left ok,selected atI.1 m pos u,unchanged atI.2 (disjoint_left.mp goal.dis m)⟩
  by_cases k : order i ∈ b
  · have sub := insert_subset k tb
    have d := goal.dis.mono sa sub
    have ok := (test_right inv.good (inv.r.prior lay lt)
      (insert_subset x (inv.r.subset lay lt.le)) d all r.more inv.l.more
      r.short inv.ratios).mpr (goal.valid.restrict sa sub)
    exact ⟨_,.right (right_allowed atI goal lay k inv) ok,unchanged atI.1 m,
      selected atI.2 k pos v⟩
  exact ⟨_,.skip,unchanged atI.1 m,unchanged atI.2 k⟩

end A397205Lean.Visit
