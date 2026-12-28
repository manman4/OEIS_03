import A397205Lean.Submasks
import A397205Lean.Witness
import A397205Lean.Partition

/-! Group option generation. The profile field is a function of the
same two masks as the size fields. Its bit semantics are separate. -/
namespace A397205Lean.Masks
open Finset
variable {x y m n : ℕ} {s t : Side}

theorem values_zero : values 0 = ∅ := by simp [values,positions]

theorem values_sub : values x ⊆ values m ↔ positions x ⊆ positions m := by
  constructor
  · intro h i hi
    exact mem_positions.mpr (succ_mem_values.mp (h (succ_mem_values.mpr (mem_positions.mp hi))))
  · intro h
    exact image_subset_image h

theorem values_disjoint :
    Disjoint (values x) (values y) ↔ Disjoint (positions x) (positions y) := by
  simp only [values,disjoint_left,mem_image]
  constructor
  · intro h i hx hy
    exact h ⟨i,hx,rfl⟩ ⟨i,hy,rfl⟩
  · rintro h _ ⟨i,hx,rfl⟩ ⟨j,hy,e⟩
    exact h hx (Nat.succ.inj e ▸ hy)

theorem encode_subset (h : s ⊆ values m) : ∃ a, values a = s := by
  induction s using Finset.induction_on with
  | empty => exact ⟨0,values_zero⟩
  | @insert v s _ ih =>
    obtain ⟨hv,hs⟩ := insert_subset_iff.mp h
    obtain ⟨a,rfl⟩ := ih hs
    obtain ⟨i,_,rfl⟩ := mem_image.mp hv
    refine ⟨2^i ||| a,?_⟩
    have e : positions (2^i ||| a) = insert i (positions a) := by
      ext j
      rw [mem_positions,Nat.testBit_or,Bool.or_eq_true,Nat.testBit_two_pow,
        decide_eq_true_eq,mem_insert,mem_positions]
      simp only [eq_comm]
    rw [values,e,image_insert]
    rfl

def accepted (m x y : ℕ) := (x,y) ∈ choices m ∧ check x y

theorem accepted_iff : accepted m x y ↔ values x ⊆ values m ∧ values y ⊆ values m ∧
    Disjoint (values x) (values y) ∧ Valid (values x) (values y) := by
  rw [accepted,choices_mem,check_iff,values_sub,values_sub,values_disjoint]
  simp only [and_assoc]

theorem accepts_all (hs : s ⊆ values m) (ht : t ⊆ values m) (d : Disjoint s t)
    (h : Valid s t) : ∃ x y, accepted m x y ∧ values x = s ∧ values y = t := by
  obtain ⟨x,rfl⟩ := encode_subset hs
  obtain ⟨y,rfl⟩ := encode_subset ht
  exact ⟨x,y,accepted_iff.mpr ⟨hs,ht,d,h⟩,rfl,rfl⟩

theorem empty_accepted (m : ℕ) : accepted m 0 0 := by
  simp [accepted_iff,values_zero,Valid]

def fields (profile : ℕ → ℕ → ℕ) (x y : ℕ) :=
  (profile x y,(x,y),count x,count y)

theorem fields_spec (profile : ℕ → ℕ → ℕ) (x y : ℕ) :
    fields profile x y = (profile x y,(x,y),(values x).card,(values y).card) := by
  rw [fields,count_eq,count_eq]

def hasSeven (n m : ℕ) :=
  7 ∈ ((primeList n).filter fun q => decide (q ≤ n/2)) ∧ 49 ≤ n ∧ ∃ x y, accepted m x y

theorem hasSeven_iff (n m : ℕ) : hasSeven n m ↔ 49 ≤ n := by
  refine ⟨fun h => h.2.1,fun h => ⟨?_,h,0,0,empty_accepted m⟩⟩
  rw [List.mem_filter,mem_primeList,decide_eq_true_eq]
  exact ⟨mem_filter.mpr ⟨mem_box.mpr ⟨by decide,by omega⟩,by decide,Or.inr rfl⟩,by omega⟩

end A397205Lean.Masks
