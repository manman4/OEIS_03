import A397205Lean.Extra

namespace A397205Lean.Slots
open Finset
variable {n : ℕ}

theorem extra_limit {xs : List Pair} (hi : n ≤ 97) (nd : xs.Nodup)
    (all : ∀ z ∈ xs, Extra n z) : xs.length ≤ 60 := by
  have bound (a b : ℕ) (h : ∀ z ∈ xs, a < z.1 ∧ z.1 ≤ b)
      (e : (pool a b).length ≤ 60) : xs.length ≤ 60 := by
    have sub : xs.toFinset ⊆ (pool a b).toFinset := by
      simp only [Finset.subset_iff,List.mem_toFinset]
      intro z hz
      obtain ⟨u,v,l,c,_⟩ := extra_data hi (all z hz)
      obtain ⟨f,g⟩ := h z hz
      exact List.mem_filter.mpr ⟨List.mem_product.mpr ⟨u,v⟩,
        decide_eq_true ⟨f,g,l,c⟩⟩
    rw [← List.toFinset_card_of_nodup nd]
    exact (card_le_card sub).trans ((List.toFinset_card_le _).trans e)
  obtain ⟨_,a,b,c,d⟩ := pool_bounds
  by_cases l : n < 60
  · apply bound _ _ _ a
    intro z hz
    obtain ⟨_,_,f,_,g,_⟩ := extra_data hi (all z hz)
    omega
  have lo : ∀ z ∈ xs, n/7 < z.1 ∧ z.1 ≤ n/2 := by
    intro z hz
    obtain ⟨_,_,_,_,g,k⟩ := extra_data hi (all z hz)
    exact ⟨k (by omega),g⟩
  by_cases u : n < 80
  · exact bound _ _ (fun z hz => by have := lo z hz; omega) b
  by_cases v : n < 96
  · exact bound _ _ (fun z hz => by have := lo z hz; omega) c
  exact bound _ _ (fun z hz => by have := lo z hz; omega) d

/-- The order is the order of first encounters. Repeated encounters do
not consume a bit. -/
def extraBit (xs : List Pair) (z : Pair) : ℕ := 2^(xs.idxOf z)

theorem extra_bits {xs : List Pair} (hi : n ≤ 97) (nd : xs.Nodup)
    (all : ∀ z ∈ xs, Extra n z) {u v : Pair} (hu : u ∈ xs) (hv : v ∈ xs) :
    xs.idxOf u < 60 ∧ extraBit xs u < 2^64 ∧
      (extraBit xs u = extraBit xs v ↔ u = v) := by
  have l := (List.idxOf_lt_length_iff.mpr hu).trans_le (extra_limit hi nd all)
  refine ⟨l,Nat.pow_lt_pow_right (by decide) (by omega),?_⟩
  constructor
  · intro eq
    have e : xs.idxOf u = xs.idxOf v := Nat.pow_right_injective (by decide : 1 < 2) eq
    have w := congrArg (fun i => xs[i]?) e
    change xs[List.idxOf u xs]? = xs[List.idxOf v xs]? at w
    rw [List.getElem?_eq_getElem (List.idxOf_lt_length_iff.mpr hu),
      List.getElem?_eq_getElem (List.idxOf_lt_length_iff.mpr hv),
      List.getElem_idxOf,List.getElem_idxOf] at w
    exact Option.some.inj w
  · exact fun e => congrArg _ e

end A397205Lean.Slots
