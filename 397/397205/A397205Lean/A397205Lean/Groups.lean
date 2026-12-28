import A397205Lean.Singles
import Mathlib.Tactic.Ring

/-! Selection of the separated primes. For n ≥ 49 the prime 7 is
processed inside the residual group and is not an outer label. -/
namespace A397205Lean
open Finset
variable {n x p q : ℕ}

def selected (n : ℕ) : Side :=
  (box n).filter fun p => p.Prime ∧ (n < p*p ∨ p=7)

theorem selected_iff : p ∈ selected n ↔
    2 ≤ p ∧ p ≤ n ∧ (n < p*p ∨ p=7) ∧ ∀ j, 2 ≤ j → j*j ≤ p → ¬ j ∣ p := by
  simp only [selected,mem_filter,mem_box,Nat.prime_def_le_sqrt,Nat.le_sqrt]
  constructor
  · exact fun ⟨⟨_,b⟩,⟨c,d⟩,e⟩ => ⟨c,b,e,d⟩
  · exact fun ⟨a,b,c,d⟩ => ⟨⟨by omega,b⟩,⟨a,d⟩,c⟩

theorem singles_eq (n : ℕ) :
    singles n = (selected n).filter (fun p => n/2 < p) := by
  ext p
  simp only [mem_singles,mem_filter,selected,mem_box]
  constructor
  · intro h
    have e := h.half
    exact ⟨⟨⟨h.prime.pos,h.le⟩,h.prime,Or.inl (e.trans_le
      (Nat.mul_le_mul_right p h.prime.two_le))⟩,by omega⟩
  · exact fun ⟨⟨⟨_,b⟩,c,_⟩,d⟩ => ⟨c,b,by omega⟩

def Outer (n p : ℕ) : Prop := p.Prime ∧
  ((n < 49 ∧ n < p*p) ∨ (49 ≤ n ∧ 11 ≤ p))

theorem Outer.square (h : Outer n p) (hi : n ≤ 97) : n < p*p := by
  rcases h.2 with h | h
  · exact h.2
  · exact lt_of_lt_of_le (show n < 11*11 by omega) (Nat.mul_le_mul h.2 h.2)

theorem selected_small (hn : n < 49) :
    p ∈ selected n ↔ p ≤ n ∧ Outer n p := by
  simp only [selected,mem_filter,mem_box,Outer]
  constructor
  · rintro ⟨⟨_,b⟩,c,d⟩
    exact ⟨b,c,Or.inl ⟨hn,d.elim id (by intro e; subst p; exact hn)⟩⟩
  · rintro ⟨b,c,d⟩
    exact ⟨⟨c.pos,b⟩,c,Or.inl (d.resolve_right (by omega)).2⟩

private theorem prime_gap (hp : p.Prime) (h : 7 < p) : 11 ≤ p := by
  by_contra! h'
  have : p = 8 ∨ p = 9 ∨ p = 10 := by omega
  rcases this with rfl | rfl | rfl <;> revert hp <;> decide

theorem selected_large (lo : 49 ≤ n) (hi : n ≤ 97) :
    p ∈ selected n ↔ p ≤ n ∧ (Outer n p ∨ p=7) := by
  simp only [selected,mem_filter,mem_box]
  constructor
  · rintro ⟨⟨_,b⟩,c,h|h⟩
    · have a : 7 < p := by
        by_contra! e
        exact h.not_ge ((Nat.mul_le_mul e e).trans lo)
      exact ⟨b,Or.inl ⟨c,Or.inr ⟨lo,prime_gap c a⟩⟩⟩
    · exact ⟨b,Or.inr h⟩
  · rintro ⟨b,h|rfl⟩
    · exact ⟨⟨h.1.pos,b⟩,h.1,Or.inl (h.square hi)⟩
    · exact ⟨⟨by decide,b⟩,by decide,Or.inr rfl⟩

theorem Outer.separate (hp : Outer n p) (hq : Outer n q) (hi : n ≤ 97) :
    n < p*q := by
  rcases le_total p q with h | h
  · exact (hp.square hi).trans_le (Nat.mul_le_mul_left p h)
  · exact (hq.square hi).trans_le (Nat.mul_le_mul_right q h)

theorem Outer.no_second (hp : Outer n p) (hq : Outer n q) (hi : n ≤ 97)
    (hx : x ∈ box n) : ¬ p*q ∣ x := by
  intro hd
  have e := mem_box.mp hx
  exact (hp.separate hq hi).not_ge ((Nat.le_of_dvd e.1 hd).trans e.2)

theorem Outer.unique (hp : Outer n p) (hq : Outer n q) (hi : n ≤ 97)
    (hx : x ∈ box n) (a : p ∣ x) (b : q ∣ x) : p=q := by
  obtain ⟨k,rfl⟩ := a
  rcases hq.1.dvd_mul.mp b with d | d
  · exact ((Nat.prime_dvd_prime_iff_eq hq.1 hp.1).mp d).symm
  · exact (hp.no_second hq hi hx (Nat.mul_dvd_mul_left _ d)).elim

theorem Outer.coefficients (hp : Outer n p) :
    (x ∈ box n ∧ p ∣ x) ↔ ∃ i ∈ box (n/p), x = p*i := by
  constructor
  · rintro ⟨hx,k,rfl⟩
    have e := mem_box.mp hx
    refine ⟨k,mem_box.mpr ⟨?_,(Nat.le_div_iff_mul_le hp.1.pos).mpr
      ((mul_comm k p).trans_le e.2)⟩,rfl⟩
    exact Nat.pos_of_ne_zero fun h => by simp [h] at e
  · rintro ⟨i,hi,rfl⟩
    obtain ⟨a,b⟩ := mem_box.mp hi
    exact ⟨mem_box.mpr ⟨Nat.mul_pos hp.1.pos a,
      (mul_comm p i).trans_le ((Nat.le_div_iff_mul_le hp.1.pos).mp b)⟩,dvd_mul_right ..⟩

theorem Outer.coeff_free (hp : Outer n p) (hq : Outer n q) (hi : n ≤ 97)
    (hx : x ∈ box (n/p)) : ¬ q ∣ x := by
  intro e
  exact hp.no_second hq hi (hp.coefficients.mpr ⟨x,hx,rfl⟩).1 (Nat.mul_dvd_mul_left _ e)

theorem scale_products {a b c d : ℕ} (hp : 0 < p) :
    p*a*(p*b) = p*c*(p*d) ↔ a*b = c*d := by
  rw [mul_mul_mul_comm p a p b, mul_mul_mul_comm p c p d]
  exact Nat.mul_right_inj (Nat.mul_pos hp hp).ne'

end A397205Lean

