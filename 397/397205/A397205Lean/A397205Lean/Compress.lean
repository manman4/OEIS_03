import A397205Lean.Frontier

/-! The two reductions applied to a list of feasible suffixes. Missing
rows are skipped, as their sentinel never exceeds the running maximum. -/
namespace A397205Lean.Frontier
variable {α : Type} (l r : α → ℕ)

def atSize (xs : List α) (i : ℕ) := row r (xs.filter fun x => l x == i)

def descending (xs : List α) (n : ℕ) :=
  (List.range (n+1)).reverse.filterMap (atSize l r xs)

def compress (xs : List α) (n : ℕ) := scan r 0 (descending l r xs n)

variable {xs : List α} {x : α} {n i : ℕ}

theorem at_size (h : atSize l r xs i = some x) : x ∈ xs ∧ l x = i := by
  obtain ⟨m,e⟩ := List.mem_filter.mp (row_mem r h)
  exact ⟨m,eq_of_beq e⟩

theorem descending_order (xs : List α) (n : ℕ) :
    (descending l r xs n).Pairwise (fun a b => l b ≤ l a) := by
  have ord : (List.range (n+1)).reverse.Pairwise (fun a b => b < a) := by
    rw [List.pairwise_reverse]
    exact List.pairwise_lt_range
  unfold descending
  generalize (List.range (n+1)).reverse = ids at *
  induction ids with
  | nil => simp
  | cons i ids ih =>
    obtain ⟨head,tail⟩ := List.pairwise_cons.mp ord
    cases e : atSize l r xs i with
    | none => simpa [e] using ih tail
    | some y =>
      simp only [List.filterMap_cons,e,List.pairwise_cons]
      refine ⟨?_,ih tail⟩
      intro z hz
      obtain ⟨j,hj,h⟩ := List.mem_filterMap.mp hz
      rw [(at_size l r e).2,(at_size l r h).2]
      exact (head _ hj).le

theorem compress_mem (h : x ∈ compress l r xs n) : x ∈ xs := by
  obtain ⟨_,_,e⟩ := List.mem_filterMap.mp (scan_mem r h)
  exact (at_size l r e).1

theorem compress_covers (h : x ∈ xs) (bound : l x ≤ n) :
    ∃ y ∈ compress l r xs n, Dominates l r y x := by
  obtain ⟨z,e,_,a,b⟩ := by_size l r h
  have mem : z ∈ descending l r xs n := List.mem_filterMap.mpr
    ⟨l x,List.mem_reverse.mpr (List.mem_range.mpr (by omega)),e⟩
  obtain ⟨y,m,c,d⟩ := scan_covers l r (descending_order l r xs n) mem (Nat.zero_le _)
  exact ⟨y,m,a.trans c,b.trans d⟩

end A397205Lean.Frontier
