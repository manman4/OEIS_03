import A397205Lean.Levels
import A397205Lean.Incumbent

/-! Cache keys at the entry to complete. The stage is fixed. Each
suffix carries its entire list of tests and the two size increments.
Only full keys are used for the exact score comparison. -/
namespace A397205Lean.Keys
open Masks
structure Suffix where
  tests : List (ℕ × ℕ)
  left : ℕ
  right : ℕ

def attainable (available : Suffix → Prop) (d a b x y : ℕ) :=
  ∃ z, available z ∧ passes d z.tests ∧ x=a+z.left ∧ y=b+z.right

variable {mask d e a b c f i j u v : ℕ} {available : Suffix → Prop}

theorem same_path {xs : List (ℕ × ℕ)} (sub : ∀ p ∈ xs, p.1 &&& mask = p.1)
    (eq : d &&& mask = e &&& mask) : passes d xs ↔ passes e xs := by
  have l := future mask sub d 0
  have r := future mask sub e 0
  rw [eq] at l
  simpa using l.symm.trans r

theorem same_sizes (live : ∀ z, available z → ∀ p ∈ z.tests, p.1 &&& mask = p.1)
    (eq : d &&& mask = e &&& mask) (ha : a=c) (hb : b=f) :
    attainable available d a b i j ↔ attainable available e c f i j := by
  subst c f
  unfold attainable
  apply exists_congr
  intro z
  apply and_congr_right
  intro hz
  rw [same_path (live z hz) eq]

theorem same_scores (live : ∀ z, available z → ∀ p ∈ z.tests, p.1 &&& mask = p.1)
    (eq : d &&& mask = e &&& mask) (ha : a=c) (hb : b=f) :
    (∃ i j, attainable available d a b i j ∧ i*j=v) ↔
    ∃ i j, attainable available e c f i j ∧ i*j=v := by
  apply exists_congr
  intro x
  apply exists_congr
  intro y
  exact and_congr (same_sizes live eq ha hb) Iff.rfl

/-- A dropped score uses just the projected key. -/
theorem drop_list (score : ℕ → ℕ → ℕ → ℕ) (ha : a ≤ 97) (hb : b ≤ 97)
    (hc : c ≤ 97) (hf : f ≤ 97) (k : key d a b = key e c f)
    (cut : score d a b ≤ i) (inc : i ≤ j) (bound : v ≤ score e c f) :
    v ≤ j := by
  obtain ⟨rfl,rfl,rfl⟩ := key_injective ha hb hc hf k
  exact cache_prune bound cut inc

/-- An improving continuation passes the fresh projected test as well
as the exact test performed each time a stored candidate is used. -/
theorem reuse_list (sub : u &&& mask = u) (compatible : u &&& d = 0)
    (bound : v ≤ i) (inc : a ≤ b) (improves : b < v) :
    u &&& (d &&& 4095) = 0 ∧ a < i ∧ b < i ∧ u &&& (d &&& mask) = 0 := by
  rw [← Nat.and_assoc,compatible,(mask_filter sub d).1,compatible]
  exact ⟨by simp,by omega,by omega,rfl⟩

end A397205Lean.Keys
