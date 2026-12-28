import A397205Lean.Bridge

/-! Arithmetic of the two parts of H other than 49. -/
namespace A397205Lean
open Finset
variable {n x : ℕ} {s t : Side}

def Smooth (b x : ℕ) : Prop := ∀ p : ℕ, p.Prime → p ∣ x → p ≤ b

theorem Smooth.dvd {b y : ℕ} (h : Smooth b x) (d : y ∣ x) : Smooth b y :=
  fun p hp e => h p hp (e.trans d)

theorem Smooth.mul {b y : ℕ} (h : Smooth b x) (k : Smooth b y) : Smooth b (x*y) := by
  intro p hp d
  exact (hp.dvd_mul.mp d).elim (h p hp) (k p hp)

theorem Smooth.not_seven (h : Smooth 5 x) : ¬7 ∣ x :=
  fun e => (by decide : ¬7 ≤ 5) (h 7 (by decide) e)

private theorem small_prime {p : ℕ} (h : p.Prime) (a : p ≤ 10) :
    p ≤ 5 ∨ p = 7 := by
  by_contra! b
  have : p=6 ∨ p=8 ∨ p=9 ∨ p=10 := by omega
  rcases this with rfl | rfl | rfl | rfl <;> revert h <;> decide

theorem residual_iff (lo : 49 ≤ n) :
    (∀ p, Outer n p → ¬p ∣ x) ↔ Smooth 7 x := by
  constructor
  · intro h p hp d
    have e : p ≤ 10 := by
      by_contra! e
      exact h p ⟨hp,Or.inr ⟨lo,e⟩⟩ d
    have := small_prime hp e
    omega
  · rintro h p ⟨hp,z|z⟩ d
    · omega
    · have := h p hp d
      omega

theorem smooth_five (h : Smooth 7 x) : Smooth 5 x ↔ ¬7 ∣ x := by
  refine ⟨Smooth.not_seven,?_⟩
  intro e p hp d
  have u := h p hp d
  rcases small_prime hp (by omega) with a | rfl
  · exact a
  · exact (e d).elim

theorem core_iff (lo : 49 ≤ n) (hi : n ≤ 97) (hx : x ∈ box n) :
    (∀ p ∈ selected n, ¬p ∣ x) ↔ Smooth 5 x := by
  constructor
  · intro h
    have a : Smooth 7 x := (residual_iff lo).mp fun p hp d => h p
      ((selected_large lo hi).mpr ⟨(Nat.le_of_dvd (mem_box.mp hx).1 d).trans
        (mem_box.mp hx).2,Or.inl hp⟩) d
    exact (smooth_five a).mpr (h 7 ((selected_large lo hi).mpr ⟨by omega,Or.inr rfl⟩))
  · intro h p hp d
    rcases ((selected_large lo hi).mp hp).2 with a | rfl
    · have z := h p a.1 d
      rcases a.2 with e | e <;> omega
    · exact h.not_seven d

theorem seven_partition (hi : n ≤ 97) (hx : x ∈ box n) (h : Smooth 7 x) (e : x ≠ 49) :
    Smooth 5 x ∨ ∃ i, Smooth 5 i ∧ x=7*i := by
  by_cases d : 7 ∣ x
  · obtain ⟨i,rfl⟩ := d
    refine Or.inr ⟨i,(smooth_five (h.dvd (dvd_mul_left i 7))).mpr ?_,rfl⟩
    rintro ⟨k,rfl⟩
    exact no_multiple_49 hi hx e ⟨k,by ring⟩
  · exact Or.inl ((smooth_five h).mpr d)

def Inside (n : ℕ) (s : Side) : Prop :=
  ∀ x ∈ s, x ∈ box n ∧ Smooth 7 x ∧ x ≠ 49

theorem Inside.avoid (h : Inside n s) (hi : n ≤ 97) : Avoid49 s :=
  fun _ hx => no_multiple_49 hi (h _ hx).1 (h _ hx).2.2

theorem Inside.coeff (h : Inside n s) (hi : n ≤ 97) {i : ℕ} (a : 7*i ∈ s) :
    Smooth 5 i := by
  obtain ⟨b,c,d⟩ := h _ a
  rcases seven_partition hi b c d with z | ⟨j,hj,eq⟩
  · exact (z.not_seven (dvd_mul_right ..)).elim
  · exact (Nat.eq_of_mul_eq_mul_left (by decide : 0 < 7) eq).symm ▸ hj

theorem products_core (hs : Inside n s) (ht : Inside n t) (hi : n ≤ 97)
    (h : products7 s t x) : Smooth 5 x := by
  obtain ⟨i,j,a,b,rfl⟩ := h
  exact (hs.coeff hi a).mul (ht.coeff hi b)

/-- The test need only inspect the opposite core, even if both sides
contain elements of the 7-group. -/
theorem placement_tests (hs : Inside n s) (ht : Inside n t) (hi : n ≤ 97)
    (h : Valid s t) :
    (Valid (insert 49 s) t ↔ ∀ z ∈ t, Smooth 5 z → ¬ products7 s t z) ∧
    (Valid s (insert 49 t) ↔ ∀ z ∈ s, Smooth 5 z → ¬ products7 s t z) := by
  rw [add49_left h (hs.avoid hi) (ht.avoid hi),add49_right h (hs.avoid hi) (ht.avoid hi)]
  exact ⟨⟨fun f z hz _ => f z hz,fun f z hz d => f z hz (products_core hs ht hi d) d⟩,
    ⟨fun f z hz _ => f z hz,fun f z hz d => f z hz (products_core hs ht hi d) d⟩⟩

end A397205Lean

