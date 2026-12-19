import A330432Lean.Definitions

/-!
# The A330432 product formula
-/

namespace A330432Lean

open Finset

theorem allowedSet_mono {n k l : ℕ} (hkl : k ≤ l) :
    allowedSet n k ⊆ allowedSet n l := by
  intro x hx
  rcases Finset.mem_filter.mp hx with ⟨hrange, hineq⟩
  apply Finset.mem_filter.mpr
  exact ⟨hrange, hineq.trans (Nat.mul_le_mul_right x hkl)⟩

theorem allowedSets_pairwise (n : ℕ) :
    (allowedSets n).Pairwise (· ⊆ ·) := by
  rw [allowedSets, List.pairwise_map]
  exact (List.pairwise_lt_range' (s := 1) (n := n)).imp fun h =>
    allowedSet_mono (Nat.le_of_lt h)

theorem allowedSet_eq_Icc {n k : ℕ} (hk : 0 < k) :
    allowedSet n k = Finset.Icc (n ⌈/⌉ k) n := by
  ext x
  simp [allowedSet, Nat.lt_succ_iff, ceilDiv_le_iff_le_mul hk, and_comm]

theorem allowedSet_card {n k : ℕ} (hk : 0 < k) :
    (allowedSet n k).card = n + 1 - (n ⌈/⌉ k) := by
  rw [allowedSet_eq_Icc hk]
  exact Nat.card_Icc _ _

/-- The value at position k in the reverse permutation satisfies the inequality. -/
theorem le_mul_reverseValue {n k : ℕ} (hk : 1 ≤ k) (hkn : k ≤ n) :
    n ≤ k * (n - k + 1) := by
  have h := Nat.mul_le_mul_right (n - k) hk
  rw [Nat.one_mul] at h
  rw [Nat.mul_add, Nat.mul_one]
  omega

theorem ceilDiv_le_reverseValue {n k : ℕ} (hk : 1 ≤ k) (hkn : k ≤ n) :
    n ⌈/⌉ k ≤ n - k + 1 :=
  (ceilDiv_le_iff_le_mul hk).2 (le_mul_reverseValue hk hkn)

/-- The k largest values are all allowed at position k. -/
theorem Icc_subset_allowedSet {n k : ℕ} (hk : 1 ≤ k) (hkn : k ≤ n) :
    Icc (n - k + 1) n ⊆ allowedSet n k := by
  rw [allowedSet_eq_Icc hk]
  exact Icc_subset_Icc (ceilDiv_le_reverseValue hk hkn) le_rfl

/-- Each factor is positive, even after excluding the k − 1 previous values. -/
theorem factor_pos {n k : ℕ} (hk : 1 ≤ k) (hkn : k ≤ n) :
    0 < n - k + 2 - (n ⌈/⌉ k) := by
  have := ceilDiv_le_reverseValue hk hkn
  omega

/-- Neither subtraction in a factor truncates its value. -/
theorem factor_cast_int {n k : ℕ} (hk : 1 ≤ k) (hkn : k ≤ n) :
    ((n - k + 2 - (n ⌈/⌉ k) : ℕ) : ℤ) = (n : ℤ) - k + 2 - (n ⌈/⌉ k : ℕ) := by
  have := factor_pos hk hkn
  omega

theorem allowedSet_card_sub {n k : ℕ} (hk : 0 < k) (hkn : k ≤ n) :
    (allowedSet n k).card - (k - 1) =
      n - k + 2 - (n ⌈/⌉ k) := by
  rw [allowedSet_card hk]
  have := ceilDiv_le_reverseValue hk hkn
  omega

theorem choiceProduct_allowed_range (n start len used : ℕ)
    (hstart : start = used + 1) :
    choiceProduct used
        ((List.range' start len).map (allowedSet n)) =
      ((List.range' start len).map fun k =>
        (allowedSet n k).card - (k - 1)).prod := by
  induction len generalizing start used with
  | zero =>
      simp [choiceProduct]
  | succ len ih =>
      rw [List.range'_succ]
      simp only [List.map_cons, choiceProduct, List.prod_cons]
      have hnext : start + 1 = (used + 1) + 1 := by omega
      rw [ih (start + 1) (used + 1) hnext]
      congr 1
      omega

theorem card_a330432Choice_eq_product (n : ℕ) :
    Fintype.card (A330432Choice n) = a330432 n := by
  rw [show Fintype.card (A330432Choice n) =
      choiceProduct 0 (allowedSets n) by
    exact card_choices_eq_choiceProduct ∅ (allowedSets n)
      (allowedSets_pairwise n) (by simp)]
  rw [allowedSets, oneTo,
    choiceProduct_allowed_range n 1 n 0 (by omega)]
  have hmap :
      (List.range' 1 n).map
          (fun k => (allowedSet n k).card - (k - 1)) =
        (List.range' 1 n).map
          (fun k => n - k + 2 - (n ⌈/⌉ k)) := by
    apply List.map_congr_left
    intro k hk
    have hbounds : 1 ≤ k ∧ k ≤ n := by
      rw [List.mem_range'_1] at hk
      omega
    exact allowedSet_card_sub hbounds.1 hbounds.2
  rw [hmap]
  have hfinset :
      (List.range' 1 n).toFinset = Finset.Icc 1 n := by
    ext k
    simp only [List.mem_toFinset, List.mem_range'_1, Finset.mem_Icc]
    omega
  rw [← List.prod_toFinset
    (fun k => n - k + 2 - (n ⌈/⌉ k)) List.nodup_range']
  rw [hfinset]
  rfl

end A330432Lean
