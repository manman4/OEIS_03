import A397205Lean.Bounds
import Mathlib.Data.List.Nodup

/-! All remaining core decisions use a suffix of the order. A skipped
position is outside this suffix and outside the groups used by finish. -/
namespace A397205Lean.Skipped
open Finset

inductive Choice where
  | left | right | skip

def selected : List (ℕ × Choice) → Side
  | [] => ∅
  | (x,.skip)::xs => insert x (selected xs)
  | (_,_)::xs => selected xs

def used : List (ℕ × Choice) → Side
  | [] => ∅
  | (_,.skip)::xs => used xs
  | (x,_)::xs => insert x (used xs)

def count : List (ℕ × Choice) → ℕ
  | [] => 0
  | (_,.skip)::xs => count xs + 1
  | (_,_)::xs => count xs

variable {xs : List (ℕ × Choice)} {n best : ℕ} {s t extra : Side}

theorem partition (xs : List (ℕ × Choice)) :
    selected xs ∪ used xs = (xs.map Prod.fst).toFinset := by
  induction xs with
  | nil => simp [selected,used]
  | cons pair xs ih =>
    rcases pair with ⟨x,c⟩
    cases c <;> simp [selected,used,ih]

theorem prefix_spec (nd : (xs.map Prod.fst).Nodup) :
    Disjoint (selected xs) (used xs) ∧ (selected xs).card = count xs := by
  induction xs with
  | nil => simp [selected,used,count]
  | cons pair xs ih =>
    rcases pair with ⟨x,c⟩
    obtain ⟨hx,d⟩ := List.nodup_cons.mp nd
    obtain ⟨sep,e⟩ := ih d
    have ex : x ∉ selected xs ∪ used xs := by simpa [partition] using hx
    have a : x ∉ selected xs := fun h => ex (mem_union_left _ h)
    have b : x ∉ used xs := fun h => ex (mem_union_right _ h)
    cases c <;> simp [selected,used,count,a,b,sep,e,disjoint_insert_left,
      disjoint_insert_right]

theorem prune {later : List ℕ}
    (nd : (xs.map Prod.fst ++ later).Nodup)
    (sub : (xs.map Prod.fst).toFinset ⊆ box n)
    (outside : Disjoint extra (xs.map Prod.fst).toFinset)
    (parts : s ∪ t ⊆ used xs ∪ later.toFinset ∪ extra)
    (h : Feasible n s t)
    (cut : (n+1-count xs)*(n+1-count xs)/4 ≤ best) : s.card*t.card ≤ best := by
  obtain ⟨d,_,cross⟩ := List.nodup_append.mp nd
  obtain ⟨sep,e⟩ := prefix_spec d
  have hs : selected xs ⊆ (xs.map Prod.fst).toFinset := by
    rw [← partition]
    exact subset_union_left
  have dis : Disjoint (s ∪ t) (selected xs) := by
    refine Disjoint.mono_left parts (disjoint_union_left.mpr
      ⟨disjoint_union_left.mpr ⟨sep.symm,?_⟩,outside.mono_right hs⟩)
    apply disjoint_left.mpr
    intro i hi hi'
    exact cross i (List.mem_toFinset.mp (hs hi')) i (List.mem_toFinset.mp hi) rfl
  have bound := h.skip_bound _ (hs.trans sub) dis
  rw [e] at bound
  exact bound.trans cut

end A397205Lean.Skipped
