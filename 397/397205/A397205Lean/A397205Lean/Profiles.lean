import A397205Lean.Relaxation

/-! Deduplication in reverse lexicographic order. A missing previous
key represents the two negative initial indices. -/
namespace A397205Lean.Profiles

structure Entry where
  flags : ℕ
  left : ℕ
  right : ℕ

def key (x : Entry) := (x.flags, x.left)

def desc (x y : Entry) :=
  x.flags > y.flags ∨ (x.flags = y.flags ∧
    (x.left > y.left ∨ (x.left = y.left ∧ x.right ≥ y.right)))

def keep : Option (ℕ × ℕ) → List Entry → List Entry
  | _, [] => []
  | prev, x::xs =>
    if prev = some (key x) then keep prev xs else x :: keep (some (key x)) xs

variable {prev : Option (ℕ × ℕ)} {x : Entry} {xs : List Entry}

theorem keep_mem (h : x ∈ keep prev xs) : x ∈ xs := by
  induction xs generalizing prev with
  | nil => simp [keep] at h
  | cons y ys ih =>
    rw [keep] at h
    split at h
    · exact List.mem_cons_of_mem _ (ih h)
    · exact List.mem_cons.mpr ((List.mem_cons.mp h).imp_right ih)

theorem keep_best (ord : xs.Pairwise desc) (h : x ∈ xs)
    (fresh : prev ≠ some (key x)) :
    ∃ y ∈ keep prev xs, key y = key x ∧ x.right ≤ y.right := by
  induction xs generalizing prev with
  | nil => simp at h
  | cons y ys ih =>
    obtain ⟨head,tail⟩ := List.pairwise_cons.mp ord
    by_cases same : key y = key x
    · have ne : prev ≠ some (key y) := same.symm ▸ fresh
      rw [keep,if_neg ne]
      refine ⟨y,List.mem_cons_self,same,?_⟩
      rcases List.mem_cons.mp h with rfl|h
      · exact le_rfl
      · have k := head x h
        simp only [key,Prod.mk.injEq] at same
        unfold desc at k
        omega
    · have mem := (List.mem_cons.mp h).resolve_left (fun e => same (congrArg key e.symm))
      rw [keep]
      split
      · exact ih tail mem fresh
      · obtain ⟨z,hz,e⟩ := ih tail mem (fun h => same (Option.some.inj h))
        exact ⟨z,List.mem_cons_of_mem _ hz,e⟩

end A397205Lean.Profiles
