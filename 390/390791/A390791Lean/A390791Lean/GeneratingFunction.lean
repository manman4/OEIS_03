import A390791Lean.Reduction
import Mathlib.RingTheory.PowerSeries.Inverse
import Mathlib.Tactic.NormNum

/-! Formal power series over the rationals. All cancellations are algebraic. -/
namespace A390791
open PowerSeries
noncomputable section
def series (f : ℕ → ℤ) : PowerSeries ℚ := PowerSeries.mk fun i => (f i : ℚ)
def gf : PowerSeries ℚ := PowerSeries.mk fun i => (a i : ℚ)

private theorem quadratic (f : ℕ → ℤ) (r s t : ℤ)
    (h0 : f 0 = 1) (h1 : f 1 = r - t)
    (h : ∀ k, f (k+2) = r * f (k+1) - s * f k) :
    series f - C (r : ℚ) * series f * X + C (s : ℚ) * series f * X * X =
    1 - C (t : ℚ) * X := by
  apply PowerSeries.ext
  intro n
  cases n with
  | zero => simp [series,h0]
  | succ n =>
    simp only [map_add,map_sub,coeff_succ_mul_X,coeff_C_mul,coeff_one,coeff_C,
      Nat.succ_ne_zero, if_false, series, coeff_mk]
    cases n with
    | zero =>
      rw [coeff_zero_mul_X,h1,h0]
      push_cast
      simp
    | succ k =>
      rw [coeff_succ_mul_X,coeff_C_mul,coeff_mk,h k]
      push_cast
      simp

private theorem c_nat (n : ℕ) : (C (n : ℚ) : PowerSeries ℚ) = n :=
  map_natCast _ _

theorem series_S : series S * (1 - 20*X + 4*X^2) = 1 - 10*X := by
  have h := quadratic S 20 4 10 (by decide) (by decide) S_rec
  have c20 := c_nat 20
  have c4 := c_nat 4
  have c10 := c_nat 10
  norm_num at c20 c4 c10
  norm_num [c20,c4,c10] at h
  rw [← h]
  ring

theorem series_D : series D * (1 - X + 2*X^2) = 1 - 3*X := by
  have h := quadratic D 1 2 3 (by decide) (by decide) (fun k => by simpa using D_rec k)
  have c3 := c_nat 3
  have c2 := c_nat 2
  norm_num at c3 c2
  norm_num [c3,c2] at h
  rw [← h]
  ring

theorem shifted : 2 * gf * X = series S - series D := by
  have c2 := c_nat 2
  norm_num at c2
  rw [← c2]
  apply PowerSeries.ext
  intro n
  cases n with
  | zero => simp [series,show S 0 = 1 by decide,show D 0 = 1 by decide]
  | succ k =>
    rw [coeff_succ_mul_X,coeff_C_mul,map_sub,gf,series,series,coeff_mk,coeff_mk,coeff_mk]
    exact_mod_cast split_count k

def denominator : PowerSeries ℚ := 1 - 21*X + 26*X^2 - 44*X^3 + 8*X^4
def numerator : PowerSeries ℚ := 2*(3 - 13*X - 2*X^2)

theorem rational_identity : gf * denominator = numerator := by
  have hn : (2 : PowerSeries ℚ) ≠ 0 := by
    intro h
    rw [← one_add_one_eq_two] at h
    have eq := congrArg (constantCoeff (R := ℚ)) h
    rw [map_add,map_one,map_zero] at eq
    norm_num at eq
  apply mul_left_cancel₀ hn
  apply PowerSeries.mul_X_injective
  change 2 * (gf * denominator) * X = 2 * numerator * X
  let u : PowerSeries ℚ := 1 - 20*X + 4*X^2
  let v : PowerSeries ℚ := 1 - X + 2*X^2
  have fac : denominator = u*v := by unfold denominator u v; ring
  calc
    _ = (2 * gf * X) * (u*v) := by rw [fac]; ring
    _ = (series S * u)*v - (series D * v)*u := by rw [shifted]; ring
    _ = _ := by unfold u v; rw [series_S,series_D]; unfold numerator; ring

theorem gf_fraction : gf = numerator * denominator⁻¹ := by
  have h : constantCoeff denominator ≠ 0 := by simp [denominator]
  rw [← rational_identity, mul_assoc, PowerSeries.mul_inv_cancel denominator h, mul_one]
end
end A390791
