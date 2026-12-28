import A397205Lean.Groups
import A397205Lean.Ratios

/-! An outer label is either the unique separated prime or the residual
group. Equality of products determines the two labels up to order. -/
namespace A397205Lean

def Same (n x y : ℕ) : Prop := ∀ p, Outer n p → (p ∣ x ↔ p ∣ y)

variable {n x y u v p : ℕ}

theorem Same.symm (h : Same n x y) : Same n y x := fun p hp => (h p hp).symm
theorem Same.trans (h : Same n x y) (g : Same n y u) : Same n x u :=
  fun p hp => (h p hp).trans (g p hp)

theorem same_of_prime (hi : n ≤ 97) (hp : Outer n p)
    (hx : x ∈ box n) (hu : u ∈ box n) (a : p ∣ x) (b : p ∣ u) : Same n x u := by
  intro q hq
  constructor
  · intro d
    rw [← hp.unique hq hi hx a d]
    exact b
  · intro d
    rw [← hp.unique hq hi hu b d]
    exact a

private theorem cancel_label (hi : n ≤ 97) (hp : Outer n p)
    (hx : x ∈ box n) (hu : u ∈ box n) (a : p ∣ x) (b : p ∣ u)
    (e : x*y = u*v) : Same n y v := by
  obtain ⟨i,hi',rfl⟩ := hp.coefficients.mp ⟨hx,a⟩
  obtain ⟨j,hj,rfl⟩ := hp.coefficients.mp ⟨hu,b⟩
  rw [mul_assoc,mul_assoc] at e
  have eq := Nat.eq_of_mul_eq_mul_left hp.1.pos e
  intro q hq
  have d : q ∣ i*y ↔ q ∣ j*v := by rw [eq]
  simpa only [hq.1.dvd_mul,hp.coeff_free hq hi hi',hp.coeff_free hq hi hj,
    false_or] using d

private theorem labeled (hi : n ≤ 97) (hx : x ∈ box n) (hu : u ∈ box n)
    (hv : v ∈ box n) (hp : Outer n p) (a : p ∣ x) (e : x*y = u*v) :
    (Same n x u ∧ Same n y v) ∨ (Same n x v ∧ Same n y u) := by
  have b : p ∣ u*v := e ▸ dvd_mul_of_dvd_left a y
  rcases hp.1.dvd_mul.mp b with b | b
  · exact Or.inl ⟨same_of_prime hi hp hx hu a b, cancel_label hi hp hx hu a b e⟩
  · exact Or.inr ⟨same_of_prime hi hp hx hv a b, cancel_label hi hp hx hv a b
      (e.trans (mul_comm u v))⟩

theorem product_groups (hi : n ≤ 97) (hx : x ∈ box n) (hy : y ∈ box n)
    (hu : u ∈ box n) (hv : v ∈ box n) (e : x*y = u*v) :
    (Same n x u ∧ Same n y v) ∨ (Same n x v ∧ Same n y u) := by
  by_cases h : ∃ p, Outer n p ∧ p ∣ x*y
  · obtain ⟨p,hp,h⟩ := h
    rcases hp.1.dvd_mul.mp h with a | b
    · exact labeled hi hx hu hv hp a e
    · have r := labeled hi hy hu hv hp b ((mul_comm y x).trans e)
      exact r.elim (fun z => Or.inr z.symm) (fun z => Or.inl z.symm)
  · have d (p) (hp : Outer n p) : ¬p ∣ x*y := fun a => h ⟨p,hp,a⟩
    have f (p) (hp : Outer n p) : ¬p ∣ u*v := by rw [← e]; exact d p hp
    left
    constructor <;> intro p hp <;> have a := d p hp <;> have b := f p hp <;>
      rw [hp.1.dvd_mul] at a b <;> simp only [not_or] at a b <;>
      simp [a.1,a.2,b.1,b.2]

/-- Tests internal to one group, and the two types of cross-group collisions. -/
structure GroupChecks (n : ℕ) (s t : Side) : Prop where
  internal : ∀ x ∈ s, ∀ y ∈ t, ∀ u ∈ s, ∀ v ∈ t,
    Same n x y → Same n x u → Same n y v → x*y = u*v → x=u ∧ y=v
  parallel : ∀ x ∈ s, ∀ y ∈ t, ∀ u ∈ s, ∀ v ∈ t,
    ¬ Same n x y → Same n x u → Same n y v → x*y = u*v → x=u ∧ y=v
  exchanged : ∀ x ∈ s, ∀ y ∈ t, ∀ u ∈ s, ∀ v ∈ t,
    ¬ Same n x y → Same n x v → Same n y u → x*y ≠ u*v

theorem group_checks_iff (hi : n ≤ 97) {s t : Side} (hs : s ⊆ box n) (ht : t ⊆ box n) :
    GroupChecks n s t ↔ Valid s t := by
  constructor
  · intro h x hx y hy u hu v hv e
    rcases product_groups hi (hs hx) (ht hy) (hs hu) (ht hv) e with ⟨a,b⟩ | ⟨a,b⟩
    · by_cases z : Same n x y
      · exact h.internal _ hx _ hy _ hu _ hv z a b e
      · exact h.parallel _ hx _ hy _ hu _ hv z a b e
    · by_cases z : Same n x y
      · exact h.internal _ hx _ hy _ hu _ hv z (z.trans b) (z.symm.trans a) e
      · exact (h.exchanged _ hx _ hy _ hu _ hv z a b e).elim
  · intro h
    constructor
    · exact fun _ hx _ hy _ hu _ hv _ _ _ => h hx hy hu hv
    · exact fun _ hx _ hy _ hu _ hv _ _ _ => h hx hy hu hv
    · intro x hx y hy u hu v hv d a _ e
      exact d ((h hx hy hu hv e).2.symm ▸ a)

end A397205Lean

