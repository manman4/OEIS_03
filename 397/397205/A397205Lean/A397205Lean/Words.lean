import A397205Lean.Masks

/-! The two 64-bit words of a set. Positions are zero-based, whereas
values returned by pop are one-based. -/
namespace A397205Lean.Masks
open Finset

def positions (m : ℕ) : Side := (range m).filter fun i => m.testBit i
def values (m : ℕ) : Side := (positions m).image Nat.succ
def lo (m : ℕ) := m % 2^64
def hi (m : ℕ) := m >>> 64
def count (m : ℕ) := (positions (lo m)).card + (positions (hi m)).card

variable {m i j : ℕ}

@[simp] theorem mem_positions : i ∈ positions m ↔ m.testBit i = true := by
  simp only [positions,mem_filter,mem_range]
  refine and_iff_right_of_imp ?_
  intro e
  by_contra! h
  exact Bool.false_ne_true ((Nat.testBit_lt_two_pow (h.trans_lt (Nat.lt_two_pow_self))).symm.trans e)

@[simp] theorem succ_mem_values : i+1 ∈ values m ↔ m.testBit i = true := by
  simp [values]

theorem positions_nonempty : (positions m).Nonempty ↔ m ≠ 0 := by
  simp only [Finset.Nonempty,mem_positions]
  exact ⟨by rintro ⟨i,hi⟩ rfl; simp at hi, Nat.exists_testBit_of_ne_zero⟩

theorem positions_bound {w : ℕ} (h : m < 2^w) (e : i ∈ positions m) : i < w := by
  by_contra! hw
  have l := h.trans_le (Nat.pow_le_pow_right (by decide : 0 < 2) hw)
  exact Bool.false_ne_true ((Nat.testBit_lt_two_pow l).symm.trans (mem_positions.mp e))

theorem low : i ∈ positions (lo m) ↔ i < 64 ∧ i ∈ positions m := by
  simp only [lo,mem_positions,Nat.testBit_mod_two_pow,Bool.and_eq_true,decide_eq_true_eq]

theorem high : i ∈ positions (hi m) ↔ 64+i ∈ positions m := by
  simp [hi]

theorem split_words (m : ℕ) :
    positions m = positions (lo m) ∪ (positions (hi m)).image (64+·) := by
  ext i
  rw [mem_union,low,mem_image]
  constructor
  · intro h
    by_cases u : i < 64
    · exact .inl ⟨u,h⟩
    · have e : 64+(i-64) = i := by omega
      exact .inr ⟨i-64,high.mpr (by rw [e]; exact h),e⟩
  · rintro (⟨_,h⟩ | ⟨j,h,rfl⟩)
    · exact h
    · exact high.mp h

theorem count_eq (m : ℕ) : count m = (values m).card := by
  have d : Disjoint (positions (lo m)) ((positions (hi m)).image (64+·)) := by
    refine disjoint_left.mpr ?_
    intro i e f
    obtain ⟨j,_,rfl⟩ := mem_image.mp f
    have := (low.mp e).1
    omega
  rw [values,card_image_of_injective _ Nat.succ_injective,split_words,
    card_union_of_disjoint d,card_image_of_injective _ (by intro a b e; dsimp at e; omega)]
  rfl

theorem pair_value (s t : ℕ) :
    count s * count t = (values s).card * (values t).card := by rw [count_eq,count_eq]

theorem shift_zero {n : ℕ} : m >>> n = 0 ↔ values m ⊆ box n := by
  constructor
  · intro e x hx
    obtain ⟨i,h,rfl⟩ := mem_image.mp hx
    refine mem_box.mpr ⟨by omega,?_⟩
    by_contra! b
    have z := congrArg (fun a : ℕ => a.testBit (i-n)) e
    simp only [Nat.testBit_shiftRight,show n+(i-n)=i by omega,mem_positions.mp h] at z
    simp at z
  · intro h
    apply Nat.eq_of_testBit_eq
    intro i
    rw [Nat.testBit_shiftRight]
    have e : m.testBit (n+i) ≠ true := by
      intro k
      have := (mem_box.mp (h (succ_mem_values.mpr k))).2
      omega
    simp [e]

theorem range_check (s t n : ℕ) : (s ||| t) >>> n = 0 ↔
    values s ⊆ box n ∧ values t ⊆ box n := by
  rw [Nat.shiftRight_or_distrib,← shift_zero,← shift_zero]
  constructor
  · intro e
    exact ⟨Nat.eq_zero_of_le_zero (Nat.left_le_or.trans_eq e),
      Nat.eq_zero_of_le_zero (Nat.right_le_or.trans_eq e)⟩
  · rintro ⟨a,b⟩
    rw [a,b]; rfl

end A397205Lean.Masks

