import A397205Lean.FortyNine

/-! Mixed ratios in H that an ordinary group can see. The numerator
and denominator below are coefficients after removing the outer prime. -/
namespace A397205Lean

variable {n i x a b : ℕ}

theorem ordinary_size (hn : n ≤ 97) {p : ℕ} (hp : 11 ≤ p) :
    n/p ≤ n/11 ∧ n/11 ≤ 8 ∧ (n < 77 → n/11 ≤ 6) := by
  exact ⟨Nat.div_le_div_left hp (by decide),by omega,by omega⟩

theorem bridge_iff (hx : ¬7 ∣ x) (ha : 1 ≤ a) (ua : a ≤ 8) :
    7*i*b = x*a ↔ a=7 ∧ x=i*b ∧ b≠7 := by
  constructor
  · intro e
    have pr : Nat.Prime 7 := by decide
    have d : 7 ∣ x*a := ⟨i*b,e.symm.trans (mul_assoc ..)⟩
    obtain ⟨k,hk⟩ := (pr.dvd_mul.mp d).resolve_left hx
    have z : a=7 := by omega
    have t : x=i*b := by
      rw [z, mul_comm x, mul_assoc] at e
      exact (Nat.eq_of_mul_eq_mul_left (by decide : 0 < 7) e).symm
    refine ⟨z,t,?_⟩
    intro hb
    exact hx ⟨i,by rw [t,hb,mul_comm]⟩
  · rintro ⟨rfl,rfl,_⟩
    ring

theorem core_seven_before (hx : ¬7 ∣ x) (ha : 1 ≤ a) (ua : a ≤ 6) :
    7*i*b ≠ x*a := by
  intro e
  have := ((bridge_iff hx ha (by omega : a ≤ 8)).mp e).1
  omega

theorem core_fortynine_ne (hx : ¬7 ∣ x) (ha : 1 ≤ a) (ua : a ≤ 8) :
    49*b ≠ x*a := by
  intro e
  have e' : 7*7*b = x*a := e
  obtain ⟨_,t,_⟩ := (bridge_iff hx ha ua).mp e'
  exact hx ⟨b,t⟩

theorem seven_fortynine_before (hi : ¬7 ∣ i) (ha : 1 ≤ a) (ua : a ≤ 6) :
    49*b ≠ 7*i*a := by
  intro e
  apply core_seven_before (i:=1) (b:=b) hi ha ua
  apply Nat.eq_of_mul_eq_mul_left (by decide : 0 < 7)
  calc
    _ = 49*b := by ring
    _ = _ := e
    _ = _ := mul_assoc ..

theorem bridge_index (hi : 1 ≤ i) (hi' : i ≤ 13) (small : i%13 ≠ 0)
    (hb : 1 ≤ b) (hb' : b ≤ 8) : 1 ≤ i*b ∧ i*b ≤ 96 := by
  have u : i ≤ 12 := by omega
  exact ⟨Nat.mul_pos hi hb,Nat.mul_le_mul u hb'⟩

theorem bridge_examples :
    63*13 = 91*9 ∧ 49*11 = 77*7 ∧ 7*1*8 = 8*7 := by decide

end A397205Lean

