import A330432Lean.Permutations

/-!
# The A330432 product theorem
-/

namespace A330432Lean

/-- For every natural number `n`, the number of permutations `sigma` of
`[1, ..., n]` satisfying `n <= k * sigma(k)` at every position `k` is

`prod k in Icc 1 n, (n - k + 2 - ceil(n / k))`.

Each factor counts the available values. The theorem `factor_pos` shows
that each factor is positive. -/
theorem a330432Permutation_card_eq_product (n : ℕ) :
    Fintype.card (A330432Permutation n) = a330432 n := by
  calc
    Fintype.card (A330432Permutation n) =
        Fintype.card (A330432Choice n) :=
      Fintype.card_congr (choiceEquivA330432Permutation n).symm
    _ = a330432 n := card_a330432Choice_eq_product n

/-- The same count with ordinary integer subtraction in every factor. -/
theorem a330432Permutation_card_eq_int_product (n : ℕ) :
    (Fintype.card (A330432Permutation n) : ℤ) =
      ∏ k ∈ Finset.Icc 1 n, ((n : ℤ) - k + 2 - (n ⌈/⌉ k : ℕ)) := by
  rw [a330432Permutation_card_eq_product, a330432]
  refine (map_prod (Nat.castRingHom ℤ) _ _).trans ?_
  apply Finset.prod_congr rfl
  intro k hk
  exact factor_cast_int (Finset.mem_Icc.mp hk).1 (Finset.mem_Icc.mp hk).2

end A330432Lean
