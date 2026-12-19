# A330432Lean

This Lean 4 project proves a product formula for
[OEIS A330432](https://oeis.org/A330432). See the [proof in Japanese](../330432_product_formula_proof.md).

For each $`n\geq0`$, A330432 counts the permutations $`\sigma`$ of
$`\{1,\ldots,n\}`$ satisfying

```math
k\sigma(k)\geq n\qquad(1\leq k\leq n).
```

The product formula is

```math
a(n)=\prod_{k=1}^{n}\bigl(n-k+2-\lceil n/k\rceil\bigr).
```

The empty product gives $`a(0)=1`$.

## Formal results

`A330432Permutation n` is the finite type of permutations in the statement,
represented without duplication by indices into the list of all permutations
of `[1, ..., n]`.  `SatisfiesA330432` expresses the positionwise inequalities
directly with `List.Forall₂`.  The counting theorem is

```lean
theorem a330432Permutation_card_eq_product (n : Nat) :
    Fintype.card (A330432Permutation n) = a330432 n
```

where

```lean
def a330432 (n : Nat) : Nat :=
  ∏ k ∈ Finset.Icc 1 n, (n - k + 2 - (n ⌈/⌉ k))
```

The theorem `a330432Permutation_card_eq_int_product` proves the same formula
with both subtractions performed in `ℤ`. The ceiling quotient is still
computed in `ℕ`.

## Proof outline

1. At position $`k`$, the allowed values are the integers from
   $`\lceil n/k\rceil`$ through $`n`$.
2. These allowed sets are nested as $`k`$ increases.
3. All $`k-1`$ previously used values therefore lie in the current allowed
   set, leaving $`n-k+2-\lceil n/k\rceil`$ choices.
4. A general theorem counts injective choices from nested finite sets as the
   product of these remaining-choice counts.
5. The proof constructs a bijection between these choices and the
   permutations satisfying all the inequalities.

## Positive factors and endpoint values

For $`1\leq k\leq n`$, the inequality $`k(n-k+1)\geq n`$ has two consequences.

- The $`k`$ largest values are allowed at position $`k`$
  (`Icc_subset_allowedSet`). At least one choice remains after the first
  $`k-1`$ positions. Thus every factor is positive (`factor_pos`), and
  casting it to an integer preserves the subtraction (`factor_cast_int`).
- Choosing $`n-k+1`$ at each position gives the reverse permutation
  (`reverse_oneTo_valid`). The empty permutation is also valid.

For $`n\geq1`$, the first position requires a value at least $`n`$, and
the value $`1`$ can occur only in the last position. Consequently
$`\sigma(1)=n`$ and $`\sigma(n)=1`$ (`A330432Permutation.first_value`
and `A330432Permutation.last_value`).

## Reproducible build

The project pins Lean and Mathlib to `v4.27.0`. From the directory containing
`lakefile.toml`, fetch the required Mathlib cache entries and build the proofs
with the axiom audit.

```sh
lake exe cache get \
  Mathlib.Algebra.Order.Floor.Div \
  Mathlib.Data.Fintype.BigOperators \
  Mathlib.Data.List.Permutation \
  Mathlib.Order.Interval.Finset.Nat &&
lake build +A330432Lean.AxiomAudit
```

For subsequent checks with unchanged dependencies, run only
`lake build +A330432Lean.AxiomAudit`.

The audit lists the axioms used by the counting theorems and supporting
results. Only `propext`, `Classical.choice` and `Quot.sound` should appear.
The proofs use no `sorry` or project-specific axioms.

All Lean imports are relative to the project or its dependencies. The
directory containing `lakefile.toml` can be moved and built as a unit.
