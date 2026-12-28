import A397205Lean.Register

namespace A397205Lean.Visit
open Finset Slots Masks

structure Inv (n : ℕ) (order : ℕ → ℕ) (xs : List Pair)
    (i skip : ℕ) (s t : Reg) (h : ℕ) : Prop where
  l : s.OK order xs i
  r : t.OK order xs i
  sep : Disjoint s.set t.set
  good : Feasible n s.set t.set
  ratios : Main n s.set t.set h
  size : i = s.set.card + t.set.card + skip

structure Row (n x : ℕ) (xs : List Pair) (s : Reg) (f e : ℕ) : Prop where
  short : Links n x s.set f
  more : ExtraWord xs (New x s.set) e

variable {n len i skip f g h u v : ℕ} {order : ℕ → ℕ} {xs : List Pair} {s t : Reg}

theorem root (n : ℕ) (order : ℕ → ℕ) (xs : List Pair) :
    Inv n order xs 0 0 ⟨0,0,0⟩ ⟨0,0,0⟩ 0 := by
  refine ⟨Reg.empty ..,Reg.empty ..,?_,⟨?_,?_,?_⟩,?_,?_⟩
  · simp [Reg.set,values_zero]
  · simp [Reg.set,values_zero]
  · simp [Reg.set,values_zero]
  · simp [Reg.set,values_zero,Valid]
  · intro k a
    cases a <;> simp [field,has,endpoints,Reg.set,values_zero]
  · simp [Reg.set,values_zero]

theorem Inv.skipStep (a : Inv n order xs i skip s t h) :
    Inv n order xs (i+1) (skip+1) s t h :=
  ⟨a.l.later,a.r.later,a.sep,a.good,a.ratios,by rw [← add_assoc,a.size]⟩

theorem Inv.leftStep (a : Inv n order xs i skip s t h) (lim : n ≤ 97)
    (layout : Layout n len order) (lt : i < len) (all : ∀ z, Extra n z → z ∈ xs)
    (l : Row n (order i) xs s f u) (r : Row n (order i) xs t g v)
    (ok : u &&& t.extra = 0 ∧ f &&& forbid h = 0) :
    Inv n order xs (i+1) skip (s.put i (order i) u) t (h ||| (f ||| g <<< 2)) := by
  have ls := a.l.prior layout lt
  have rt := a.r.prior layout lt
  have x := layout.mem _ lt
  have hx := (mem_box.mp (mem_core.mp x).1).1
  have d := disjoint_insert_left.mpr
    ⟨show order i ∉ t.set from fun m => lt_irrefl _ (rt _ m),a.sep⟩
  have c := insert_subset x (a.l.subset layout lt.le)
  have good := (test_left lim a.good ls c d all l.more a.r.more l.short a.ratios).mp ok
  refine ⟨a.l.add layout lt l.more,a.r.later,?_,?_,?_,?_⟩ <;> rw [Reg.put_set _ _ _ hx]
  · exact d
  · exact ⟨insert_subset (mem_core.mp x).1 a.good.left,a.good.right,good⟩
  · exact update_left ls rt a.ratios l.short r.short
  · rw [card_insert_of_notMem (fun m => lt_irrefl _ (ls _ m))]
    have := a.size
    omega

theorem Inv.rightStep (a : Inv n order xs i skip s t h)
    (layout : Layout n len order) (lt : i < len) (all : ∀ z, Extra n z → z ∈ xs)
    (l : Row n (order i) xs s f u) (r : Row n (order i) xs t g v)
    (ok : v &&& s.extra = 0 ∧ g &&& h = 0) :
    Inv n order xs (i+1) skip s (t.put i (order i) v) (h ||| (g <<< 1 ||| f <<< 3)) := by
  have ls := a.l.prior layout lt
  have rt := a.r.prior layout lt
  have x := layout.mem _ lt
  have hx := (mem_box.mp (mem_core.mp x).1).1
  have d := disjoint_insert_right.mpr
    ⟨show order i ∉ s.set from fun m => lt_irrefl _ (ls _ m),a.sep⟩
  have c := insert_subset x (a.r.subset layout lt.le)
  have good := (test_right a.good rt c d all r.more a.l.more r.short a.ratios).mp ok
  refine ⟨a.l.later,a.r.add layout lt r.more,?_,?_,?_,?_⟩ <;> rw [Reg.put_set _ _ _ hx]
  · exact d
  · exact ⟨a.good.left,insert_subset (mem_core.mp x).1 a.good.right,good⟩
  · exact update_right ls rt a.ratios l.short r.short
  · rw [card_insert_of_notMem (fun m => lt_irrefl _ (rt _ m))]
    have := a.size
    omega

end A397205Lean.Visit
