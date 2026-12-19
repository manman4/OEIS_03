import A330432Lean.Main

/-!
Run `lake build +A330432Lean.AxiomAudit` from the project root to build the
proofs and display the axiom dependencies of the results below.
-/

namespace A330432Lean

#print axioms card_choices_eq_choiceProduct
#print axioms exists_choices_of_isChoiceList
#print axioms le_mul_reverseValue
#print axioms ceilDiv_le_reverseValue
#print axioms Icc_subset_allowedSet
#print axioms factor_pos
#print axioms factor_cast_int
#print axioms reverse_oneTo_valid
#print axioms A330432Permutation.le_mul_getElem
#print axioms A330432Permutation.first_value
#print axioms A330432Permutation.last_value
#print axioms A330432Choice.toList_perm
#print axioms A330432Permutation.exists_choice
#print axioms A330432Choice.toPermutation_injective
#print axioms A330432Choice.toPermutation_surjective
#print axioms choiceEquivA330432Permutation
#print axioms card_a330432Choice_eq_product
#print axioms a330432Permutation_card_eq_product
#print axioms a330432Permutation_card_eq_int_product

end A330432Lean
