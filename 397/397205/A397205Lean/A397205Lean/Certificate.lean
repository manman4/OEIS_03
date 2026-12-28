import A397205Lean.Connect

/-! A finite evaluation records core traversal, terminal comparisons and
the witness test. None of its fields asserts optimality. -/
namespace A397205Lean.SearchProof
open Finset Masks Slots Tail EarlySearch Profiles Visit

variable {n best : ℕ}

def Traversed (n best : ℕ) (gs : Rows) (hit : State → Prop) :=
  ∃ len order xs, Layout n len order ∧ seen order len = coreSet n ∧
    (∀ z, Extra n z → z ∈ xs) ∧
    Walk n len (singles n).card gs order xs best hit 0 start

def Evaluation (n best : ℕ) :=
  ∃ d : Data n,
    (n < 49 ∧ Traversed n best d.rs (PlainScores d best)) ∨
    (49 ≤ n ∧ ∃ g r, Special n g ∧ (∀ m ∈ options n g, entry m ∈ r) ∧
      r.Pairwise desc ∧ last (singles n).card d.rs ≤ n ∧
      Traversed n best (r::d.rs) (SpecialScores d g best))

theorem upper_of_evaluation (hi : n ≤ 97) (ev : Evaluation n best) : a n ≤ best := by
  obtain ⟨d,h⟩ := ev
  obtain ⟨A,B,norm,ori,eq⟩ := oriented_attained d.big (coreSet n)
  rw [← eq]
  rcases h with ⟨lo,len,order,xs,lay,cov,all,walk⟩ |
      ⟨lo,g,r,sp,mem,sort,room,len,order,xs,lay,cov,all,walk⟩
  · rw [← cov] at ori
    rcases from_root hi lay all d.sorted d.big norm ori
        (small_extension d lo norm cov) walk with h | ⟨z,hit,ok,l,k⟩
    · exact h
    · simp only [part,cov] at l k
      exact small_finish d lo norm ok l k hit
  · rw [← cov] at ori
    have sorted : ∀ t ∈ r::d.rs, t.Pairwise desc := by
      intro t m
      rcases List.mem_cons.mp m with rfl|a
      · exact sort
      · exact d.sorted _ a
    rcases from_root hi lay all sorted d.big norm ori
        (large_extension d lo hi sp norm cov mem) walk with h | ⟨z,hit,ok,l,k⟩
    · exact h
    · simp only [part,cov] at l k
      exact large_finish d lo hi sp room norm ok l k hit

def Checked (n best : ℕ) :=
  (n = 1 ∧ best = 1) ∨
    (2 ≤ n ∧ Evaluation n best ∧ ∃ x y, count x * count y = best ∧
      (x ||| y) >>> n = 0 ∧ check x y)

theorem exact_value (hi : n ≤ 97) (h : Checked n best) : a n = best := by
  rcases h with ⟨rfl,rfl⟩|⟨_,e,x,y,size,boxOk,ok⟩
  · exact a_one
  · exact le_antisymm (upper_of_evaluation hi e) (witness_lower size boxOk ok)

theorem sequence {limit : ℕ} (hi : limit ≤ 97) (result : ℕ → ℕ)
    (checks : ∀ i, 1 ≤ i → i ≤ limit → Checked i (result i)) :
    (List.range limit).map (fun i => result (i+1)) =
      (List.range limit).map (fun i => a (i+1)) := by
  apply List.map_congr_left
  intro i h
  have := List.mem_range.mp h
  exact (exact_value (by omega) (checks (i+1) (by omega) (by omega))).symm

end A397205Lean.SearchProof
