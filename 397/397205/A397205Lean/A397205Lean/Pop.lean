import A397205Lean.Words
import Mathlib.Data.List.Nodup

/-! Correctness of extracting the lowest occupied position from two words.
The trailing-zero count of a nonzero word is its first occupied position. -/
namespace A397205Lean.Masks
open Finset
variable {m i : ℕ}

theorem pred_at_set (e : m.testBit i = true) :
    (m-1).testBit i = true ↔ ∃ j < i, m.testBit j = true := by
  induction i generalizing m with
  | zero =>
    rw [Nat.testBit_zero] at e ⊢
    simp only [decide_eq_true_eq] at e ⊢
    simp
    omega
  | succ i ih =>
    rw [Nat.testBit_succ] at e ⊢
    by_cases odd : m%2=1
    · rw [show (m-1)/2=m/2 by omega,e]
      exact iff_of_true rfl ⟨0,Nat.succ_pos _,Nat.mod_two_eq_one_iff_testBit_zero.mp odd⟩
    rw [show (m-1)/2=m/2-1 by omega,ih e]
    constructor
    · rintro ⟨j,hj,h⟩
      exact ⟨j+1,by omega,by rw [Nat.testBit_succ]; exact h⟩
    · rintro ⟨_ | j,hj,h⟩
      · exact (odd (Nat.mod_two_eq_one_iff_testBit_zero.mpr h)).elim
      · exact ⟨j,by omega,by rw [Nat.testBit_succ] at h; exact h⟩

def first (m : ℕ) (h : m ≠ 0) := (positions m).min' (positions_nonempty.mpr h)
def clear (m : ℕ) := m &&& (m-1)

theorem first_mem (e : m ≠ 0) : first m e ∈ positions m := min'_mem ..

theorem first_le (e : m ≠ 0) (h : i ∈ positions m) : first m e ≤ i := min'_le _ _ h

theorem clear_eq (e : m ≠ 0) :
    positions (clear m) = (positions m).erase (first m e) := by
  ext i
  rw [mem_erase,mem_positions,mem_positions,clear,Nat.testBit_and,Bool.and_eq_true]
  constructor
  · rintro ⟨h,k⟩
    obtain ⟨j,hj,b⟩ := (pred_at_set h).mp k
    exact ⟨(lt_of_le_of_lt (first_le e (mem_positions.mpr b)) hj).ne',h⟩
  · rintro ⟨ne,h⟩
    exact ⟨h,(pred_at_set h).mpr ⟨_,lt_of_le_of_ne (first_le e (mem_positions.mpr h))
      ne.symm,mem_positions.mp (first_mem e)⟩⟩

theorem clear_lt (e : m ≠ 0) : clear m < m :=
  lt_of_le_of_lt Nat.and_le_right (by omega)

theorem first_low (e : m ≠ 0) (l : lo m ≠ 0) : first m e = first (lo m) l := by
  have b := low.mp (first_mem l)
  have d := first_le e b.2
  exact le_antisymm d (first_le l (low.mpr ⟨d.trans_lt b.1,first_mem e⟩))

theorem first_high (e : m ≠ 0) (l : lo m = 0) :
    ∃ h : hi m ≠ 0, first m e = 64+first (hi m) h := by
  have a : 64 ≤ first m e := by
    by_contra! k
    exact (positions_nonempty.mp ⟨_,low.mpr ⟨k, first_mem e⟩⟩) l
  have b : first m e - 64 ∈ positions (hi m) :=
    high.mpr (by rw [Nat.add_sub_of_le a]; exact first_mem e)
  have h := positions_nonempty.mp (show (positions (hi m)).Nonempty from ⟨_,b⟩)
  refine ⟨h,le_antisymm (first_le e (high.mp (first_mem h))) ?_⟩
  have := first_le h b
  omega

def scan (m : ℕ) : List ℕ :=
  if e : m = 0 then [] else (first m e + 1) :: scan (clear m)
termination_by m
decreasing_by exact clear_lt e

theorem scan_spec (m : ℕ) : (scan m).Nodup ∧ ∀ x, x ∈ scan m ↔ x ∈ values m := by
  induction m using Nat.strong_induction_on with
  | h m ih =>
    rw [scan]
    split
    · next e => subst m; simp [values,positions]
    · next e =>
      obtain ⟨nd,mem⟩ := ih _ (clear_lt e)
      constructor
      · rw [List.nodup_cons,mem]
        exact ⟨by simp only [values,clear_eq e,mem_image]; simp,nd⟩
      · intro x
        rw [List.mem_cons,mem,values,clear_eq e,values]
        conv => rhs; rw [← insert_erase (first_mem e),image_insert]
        exact mem_insert.symm

end A397205Lean.Masks

