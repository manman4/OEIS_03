import A397205Lean.Masks

/-! Two different keys are used for an early group. A hit in the exact
cache compares every live bit. The smaller key only indexes a bound. -/
namespace A397205Lean.Keys

def state (d a b : ℕ) : ℕ := d ||| (a <<< 84) ||| (b <<< 91)
def key (d a b : ℕ) : ℕ := (d * 98 + a) * 98 + b

variable {d a b e x y : ℕ}

theorem state_eq (hd : d < 2^84) (ha : a ≤ 97) :
    state d a b = d + a * 2^84 + b * 2^91 := by
  have l : d ||| (a <<< 84) = a <<< 84 + d := by
    rw [Nat.or_comm, Nat.shiftLeft_add_eq_or_of_lt hd]
  have t : d ||| (a <<< 84) < 2^91 := by
    rw [l,Nat.shiftLeft_eq]
    omega
  rw [state,Nat.or_comm _ (b <<< 91),← Nat.shiftLeft_add_eq_or_of_lt t,
    l,Nat.shiftLeft_eq,Nat.shiftLeft_eq]
  omega

theorem state_injective (hd : d < 2^84) (ha : a ≤ 97) (he : e < 2^84)
    (hx : x ≤ 97) (eq : state d a b = state e x y) :
    d=e ∧ a=x ∧ b=y := by
  rw [state_eq hd ha,state_eq he hx] at eq
  have hb : b=y := by
    rcases lt_trichotomy b y with h | h | h
    · exfalso; omega
    · exact h
    · exfalso; omega
  subst y
  have z : d + a * 2^84 = e + x * 2^84 := Nat.add_right_cancel eq
  have : a=x := by omega
  omega

theorem state_sentinel (hd : d < 2^84) (ha : a ≤ 97) (hb : b ≤ 97) :
    state d a b < 2^98 ∧ state d a b ≠ 2^128 - 1 := by
  rw [state_eq hd ha]
  omega

theorem key_injective (ha : a ≤ 97) (hb : b ≤ 97) (hx : x ≤ 97) (hy : y ≤ 97)
    (h : key d a b = key e x y) : d=e ∧ a=x ∧ b=y := by
  unfold key at h
  have : d*98+a=e*98+x := by omega
  omega

/-- A future option whose bits all occur in the level mask sees no
difference if the mask is applied before the 12-bit projection. -/
theorem filter_commutes (denied mask option : ℕ)
    (sub : option &&& mask = option) :
    option &&& ((denied &&& mask) &&& 4095) = option &&& (denied &&& 4095) := by
  calc
    _ = (option &&& mask) &&& (denied &&& 4095) := by
      rw [Nat.and_comm denied mask,Nat.and_assoc mask, Nat.and_assoc option]
    _ = _ := by rw [sub]

end A397205Lean.Keys

