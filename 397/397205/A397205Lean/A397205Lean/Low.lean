import A397205Lean.Lookup

/-! Leading slots and projection of forbidden bits. -/
namespace A397205Lean.Slots
open Masks
variable {n x y k : ℕ} {a : Lane}

theorem leading (late : Bool) :
    through late 3 = [(2,1),(3,1),(3,2)] ∧
    through late 4 = [(2,1),(3,1),(3,2),(4,1),(4,3)] ∧
    (through late 5).idxOf (5,1) = 5 := by
  cases late <;> decide

theorem first_three (n : ℕ) :
    entries n <+: [(2,1),(3,1),(3,2)] ∨ [(2,1),(3,1),(3,2)] <+: entries n := by
  let late := decide (77 ≤ n)
  rw [← (leading late).1]
  rcases le_total (cap n) 3 with h|h
  · exact .inl (prefix_of_le late h)
  · exact .inr (prefix_of_le late h)

theorem unused (h : (entries n).length ≤ k) (x y : ℕ) :
    ¬field (lookup n x y) k .ss := by
  rw [first_bit]
  rintro ⟨e,rfl⟩
  exact h.not_gt (List.idxOf_lt_length_iff.mpr e)

theorem unused_profile (h : (entries n).length ≤ k) :
    ¬field (profile (lookup n) x y) k a := by
  rw [profile_spec (aligned n)]
  rintro ((⟨_,_,_,_,_,_,e⟩|⟨_,_,_,_,_,_,e⟩)|⟨_,_,_,_,_,e⟩) <;> exact unused h _ _ e

theorem project_pass {u d : ℕ} (h : u &&& d = 0) :
    u &&& (d &&& 4095) = 0 ∧ (u &&& 4095) &&& (d &&& 4095) = 0 := by
  have e : u &&& (d &&& 4095) = 0 := by rw [← Nat.and_assoc,h]; simp
  rw [Nat.and_comm u 4095,Nat.and_assoc 4095,e]
  simp

theorem in_first_five {z : Pair} (e : z ∈ entries n) (h : z.1 ≤ 4) :
    rank n z < 5 := by
  let late := decide (77 ≤ n)
  have len : (through late 4).length = 5 := by rw [(leading late).2.1]; rfl
  rcases le_total (cap n) 4 with f|f
  · exact (List.idxOf_lt_length_iff.mpr e).trans_le
      ((prefix_of_le late f).length_le.trans len.le)
  have hz : z ∈ through late 4 := through_mem.mpr ⟨h,(through_mem.mp e).2⟩
  obtain ⟨ys,w⟩ := prefix_of_le late f
  change (through late (cap n)).idxOf z < 5
  rw [← w,List.idxOf_append_of_mem hz]
  exact (List.idxOf_lt_length_iff.mpr hz).trans_eq len

theorem five_one (h : 5 ≤ cap n) : rank n (5,1) = 5 := by
  let late := decide (77 ≤ n)
  obtain ⟨ys,w⟩ := prefix_of_le late h
  have e : (5,1) ∈ through late 5 := through_mem.mpr
    ⟨by decide,by decide,by decide,by decide,.inr (.inl (by decide))⟩
  change (through late (cap n)).idxOf (5,1) = 5
  rw [← w,List.idxOf_append_of_mem e,(leading late).2.2]

end A397205Lean.Slots
