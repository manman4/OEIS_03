import A397205Lean.Low
import A397205Lean.Saved

namespace A397205Lean.Profiles
open Masks

def low (w : ℕ) := w &&& 4095

theorem low_bit (w i : ℕ) : (low w).testBit i = true ↔ i < 12 ∧ w.testBit i = true := by
  rw [low,show 4095=2^12-1 by decide,Nat.testBit_and,Bool.and_eq_true,
    Nat.testBit_two_pow_sub_one,decide_eq_true_eq,and_comm]

theorem low_mod (w : ℕ) : low w = w % 2^12 := by
  apply Nat.eq_of_testBit_eq
  intro i
  apply Bool.eq_iff_iff.mpr
  rw [low_bit,Nat.testBit_mod_two_pow,Bool.and_eq_true,decide_eq_true_eq]

theorem low_or (x y : ℕ) : low (x ||| y) = low x ||| low y := by
  rw [low,low,low,Nat.and_comm,Nat.and_or_distrib_left,Nat.and_comm 4095 x,Nat.and_comm 4095 y]

theorem low_forbid (w : ℕ) : forbid (low w) = low (forbid w) := by
  have lane : ∀ k a, field (forbid (low w)) k a ↔ field (low (forbid w)) k a := by
    intro k a
    have bound : offset a < 4 := by cases a <;> decide
    by_cases h : k < 32
    · rw [low_mod,show 12=4*3 by decide,forbid_project _ 3 h]
      unfold field
      rw [low_bit,show 4*k+offset a < 12 ↔ k < 3 by omega]
    · have u : 128 ≤ 4*k+offset a := by omega
      have off (i : ℕ) (hi : 12 ≤ i) : (low w).testBit i = false := by
        exact Bool.eq_false_iff.mpr (fun e => hi.not_gt ((low_bit w i).mp e).1)
      unfold field
      rw [low_bit]
      simp only [forbid,Nat.testBit_or,Nat.testBit_shiftLeft,Nat.testBit_shiftRight,Nat.testBit_and,
        off (4*k+offset a) (by omega),off (4*k+offset a-1) (by omega),
        off (1+(4*k+offset a)) (by omega)]
      simp [show ¬4*k+offset a < 12 by omega]
  have ab := fields_subset (fun k a => (lane k a).mp)
  have ba := fields_subset (fun k a => (lane k a).mpr)
  exact ab.symm.trans ((Nat.and_comm ..).trans ba)

end A397205Lean.Profiles
