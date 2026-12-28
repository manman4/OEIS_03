import A397205Lean.Slots

namespace A397205Lean.Slots
open Finset
variable {n p x y : ℕ}

set_option maxRecDepth 4096 in
set_option maxHeartbeats 2000000 in
theorem table :
    (through false 10).length = 31 ∧ (through true 13).length = 31 ∧
    (through true 8).length = 21 ∧ (through false 8).length = 21 := by
  decide +kernel

theorem capacity (h : n ≤ 97) : (entries n).length ≤ 31 := by
  obtain ⟨a,b⟩ := cap_bound h
  by_cases l : 77 ≤ n
  · rw [entries,decide_eq_true l]
    exact (prefix_of_le true a).length_le.trans table.2.1.le
  · rw [entries,decide_eq_false l]
    exact (prefix_of_le false (b (by omega))).length_le.trans table.1.le

theorem reduced_bounds (hx : 0 < x) (lt : x < y) :
    (reduced y x).1 ≤ y ∧ (reduced y x).2 < (reduced y x).1 ∧
    1 ≤ (reduced y x).2 ∧ (reduced y x).1.Coprime (reduced y x).2 := by
  obtain ⟨_,v,c,a,b⟩ := reduced_exact (hx.trans lt) hx
  refine ⟨Nat.div_le_self ..,?_,v,c⟩
  exact Nat.lt_of_mul_lt_mul_left (b.symm.trans_lt (lt.trans_eq a))

theorem ordinary (hi : n ≤ 97) (hp : p ∈ primes n) (outer : Outer n p)
    (hx : 0 < x) (lt : x < y) (hy : y ≤ n/p) :
    reduced y x ∈ entries n ∧ (reduced y x).1 ≤ 8 := by
  obtain ⟨b,l,v,c⟩ := reduced_bounds hx lt
  have e := (b.trans hy).trans (outer_bound outer hi).1
  exact ⟨entries_mem.mpr ⟨b.trans (hy.trans (cap_max hp)),l,v,c,.inr (.inl e)⟩,e⟩

theorem special (lo : 49 ≤ n) (hi : n ≤ 97)
    (hx : 0 < x) (lt : x < y) (hy : y ≤ n/7)
    (sx : small x) (sy : small y) : reduced y x ∈ entries n := by
  have hp : 7 ∈ primes n := primes_mem.mpr
    ⟨mem_filter.mpr ⟨mem_box.mpr ⟨by decide,by omega⟩,by decide,Or.inr rfl⟩,by omega⟩
  obtain ⟨b,l,v,c⟩ := reduced_bounds hx lt
  have u : y ≤ 13 := by omega
  obtain ⟨a,d⟩ := smooth_reduced ((small_iff (hx.trans lt) u).mp sy)
    ((small_iff hx (lt.le.trans u)).mp sx)
  exact entries_mem.mpr ⟨b.trans (hy.trans (cap_max hp)),l,v,c,
    .inr (.inr ⟨(small_iff v (by omega)).mpr d,(small_iff (v.trans l.le) (b.trans u)).mpr a⟩)⟩

theorem low_rank {z : Pair} (h : z ∈ entries n) (h8 : z.1 ≤ 8) :
    (entries n).idxOf z < 21 := by
  let late := decide (77 ≤ n)
  have hlen : (through late 8).length = 21 := by
    cases late
    · exact table.2.2.2
    · exact table.2.2.1
  rcases le_total (cap n) 8 with e|e
  · exact (List.idxOf_lt_length_iff.mpr h).trans_le
      ((prefix_of_le late e).length_le.trans hlen.le)
  have p : z ∈ through late 8 := through_mem.mpr ⟨h8,(through_mem.mp h).2⟩
  obtain ⟨ys,hy⟩ := prefix_of_le late e
  change (through late (cap n)).idxOf z < 21
  rw [← hy,List.idxOf_append_of_mem p]
  exact (List.idxOf_lt_length_iff.mpr p).trans_eq hlen

end A397205Lean.Slots
