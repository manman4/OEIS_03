# Verification map for A390791

[Proof](390791_method.md) · [Build and audit](A390791Lean/README.md) · [日本語](390791_verification_ja.md)

## Graph and counting convention

The Lean definition uses the edge-set characterization of a Hamiltonian path. A spanning edge set must be connected, with degree one at the two designated vertices and degree two elsewhere. A connected finite graph with those degrees is a single path, with its direction fixed by the specified start. Connectivity means that the empty set is the only vertex subset excluding the start that no selected edge crosses.

Columns are indexed from the right, starting at zero. Adding a column on the right increases every old index by one. Each column stores four cycle bits and four rightward bits. The rightmost column carries a fixed tag in row 3. For $`m`$ columns, `edgeEncoding` leaves exactly $`m`$ freely chosen cycle masks and $`m-1`$ masks between columns. `padding` expresses the degree and cut conditions with the two prescribed endpoint links.

## Why the finite table suffices

For a nonempty vertex subset that excludes the source and respects all selected edges, record the rows of the outgoing links incident to that subset. `Mark` asserts the existence of such a subset for a given mask.

- In $`A_i`$ there is no mark.
- In $`B_{ij}`$ the only mark consists of the two ends paired away from the root.
- An empty mark witnesses a nonempty component already separated from every future column. Extending the subset by no new vertices preserves this obstruction.

`mark_push` proves both directions of the local gluing rule for these subsets. `exhaustive` checks the proposed transition table by kernel reduction for all $`16`$ states, $`16`$ cycle masks and $`16`$ outgoing masks. In each of the 4096 cases the contract either rejects a degree mismatch, exhibits a closed component, or proves an exact output profile. Induction over columns and the final single-link test then give `accepted`.

## Proof dependencies

| Claim | Module | Key declarations |
|---|---|---|
| Edge choices, degrees, cuts and count | [Definitions](A390791Lean/A390791Lean/Definitions.lean) | `Drawing`, `degrees`, `Cut`, `Hamiltonian`, `a` |
| Endpoint padding | [Hamiltonian](A390791Lean/A390791Lean/Hamiltonian.lean) | `degree_iff`, `cut_iff`, `padding` |
| Adding one column | [Frontier](A390791Lean/A390791Lean/Frontier.lean) | `valid_push`, `closed_push`, `boundary_push` |
| Separation and connectivity | [Connectivity](A390791Lean/A390791Lean/Connectivity.lean) | `mark_push`, `dead_push`, `path_iff` |
| Local contract and extension | [Transitions](A390791Lean/A390791Lean/Transitions.lean) | `Live`, `Contract`, `extend` |
| Exhaustion and induction | [Enumeration](A390791Lean/A390791Lean/Enumeration.lean) | `exhaustive`, `invariant`, `accepted` |
| Reflection classes and parity | [Symmetry](A390791Lean/A390791Lean/Symmetry.lean) | `advance_odd`, `advance_even` |
| Two-column action | [Transfer](A390791Lean/A390791Lean/Transfer.lean) | `product_PQ`, `double_step`, `dual`, `dist` |
| Graph count to transfer entry | [Counting](A390791Lean/A390791Lean/Counting.lean) | `sum_outgoing`, `total_succ`, `counts`, `path_count` |
| Symmetric and antisymmetric coordinates | [Reduction](A390791Lean/A390791Lean/Reduction.lean) | `symmetric`, `antisymmetric`, `S_rec`, `D_rec`, `split_count` |
| Formal power series | [GeneratingFunction](A390791Lean/A390791Lean/GeneratingFunction.lean) | `series_S`, `series_D`, `shifted`, `rational_identity`, `gf_fraction` |
| Initial values and recurrence | [Recurrence](A390791Lean/A390791Lean/Recurrence.lean) | `initial`, `recurrence` |
| Main result and supplementary checks | [Main](A390791Lean/A390791Lean/Main.lean) | `generating_function`, `edgeEncoding`, `outgoing_unique`, `live_width` |
| Axiom audit | [AxiomAudit](A390791Lean/A390791Lean/AxiomAudit.lean) | `#print axioms` |

## Matrices and indexing

The matrices act on tuples of five integers. `advance` pulls back an arbitrary terminal weight by one column. Evaluating this sum in every state proves the class identities for $`P,Q`$, preserving the multiplicity of choices with a common destination. The first row of $`T^k`$ is `dist k`. Its second entry for $`k=n+1`$ counts the paths through $`2n+2`$ columns.

`shifted` proves $`2X A(X)=S(X)-D(X)`$ coefficient by coefficient. Multiplication by $`X`$ is injective, and the denominator is invertible because its constant term is one.

## Computation boundary

The [independent Python check](390791_proof.py) reconstructs the transitions by merging components and checks [201 stored coefficients](b390791.txt). The Lean theorem for all $`n\ge 0`$ has no external test hypotheses. It does not certify the implementations of Python, Graphillion or PARI/GP.
