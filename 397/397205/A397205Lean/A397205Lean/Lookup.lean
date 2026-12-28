import A397205Lean.Sizes
import A397205Lean.Levels

/-! Meaning of each slot and every multiple written to the ratio table. -/
namespace A397205Lean.Slots
open Masks
variable {n x y i j k : ℕ} {u v : Pair}

def ordered (z : Pair) := (max z.1 z.2, min z.1 z.2)
def label (x y : ℕ) := ordered (reduced x y)
def rank (n : ℕ) (z : Pair) := (entries n).idxOf z
def lookup (n x y : ℕ) : ℕ :=
  if label x y ∈ entries n then 2^(4*rank n (label x y)) else 0

theorem sym_label (x y : ℕ) : label x y = label y x := by
  simp only [label,ordered,reduced,Nat.gcd_comm y x,max_comm,min_comm]

theorem high_first (h : y ≤ x) : label x y = reduced x y := by
  have e : y / x.gcd y ≤ x / x.gcd y := Nat.div_le_div_right h
  unfold label ordered reduced
  simp only [max_eq_left e,min_eq_right e]

theorem by_ratio (n : ℕ) : ByRatio (lookup n) := by
  intro a b c d _ _ _ _ eq
  simp only [lookup,label,eq]

theorem symmetric (n x y : ℕ) : lookup n x y = lookup n y x := by
  unfold lookup
  rw [sym_label x y]

theorem diagonal (n x : ℕ) : lookup n x x = 0 := by
  have ne : label x x ∉ entries n := by
    rw [high_first le_rfl]
    intro h
    have e := (entries_mem.mp h).2.1
    exact (Nat.lt_irrefl _ e)
  exact if_neg ne

theorem aligned (n : ℕ) : Aligned (lookup n) := by
  intro x y i e
  unfold lookup at e
  split at e
  · rw [Nat.testBit_two_pow,decide_eq_true_eq] at e
    omega
  · simp at e

theorem slot_inj (hu : u ∈ entries n) (hv : v ∈ entries n) (e : rank n u = rank n v) :
    u=v := by
  unfold rank at e
  have a := List.getElem_idxOf (List.idxOf_lt_length_iff.mpr hu)
  have b := List.getElem_idxOf (List.idxOf_lt_length_iff.mpr hv)
  have eq := congrArg (fun i => (entries n)[i]?) e
  change (entries n)[List.idxOf u (entries n)]? = (entries n)[List.idxOf v (entries n)]? at eq
  rw [List.getElem?_eq_getElem (List.idxOf_lt_length_iff.mpr hu),
    List.getElem?_eq_getElem (List.idxOf_lt_length_iff.mpr hv),a,b] at eq
  exact Option.some.inj eq

theorem slot_size (hn : n ≤ 97) (hu : u ∈ entries n) :
    rank n u < 31 ∧ 4*rank n u + 3 < 128 ∧
    (u.1 ≤ 8 → 4*rank n u + 3 < 84) := by
  have h : rank n u < 31 := (List.idxOf_lt_length_iff.mpr hu).trans_le (capacity hn)
  refine ⟨h,by omega,fun e => ?_⟩
  have t : rank n u < 21 := low_rank hu e
  omega

theorem first_bit : field (lookup n x y) k .ss ↔
    label x y ∈ entries n ∧ rank n (label x y) = k := by
  unfold field lookup
  split
  · next h =>
    rw [Nat.testBit_two_pow,decide_eq_true_eq,offset]
    exact ⟨fun e => ⟨h,by omega⟩,fun e => by omega⟩
  · next h => simp [h]

theorem written (hu : u ∈ entries n) (hj : 0 < j) :
    label (j*u.1) (j*u.2) = u ∧
    lookup n (j*u.1) (j*u.2) = 2^(4*rank n u) ∧
    lookup n (j*u.2) (j*u.1) = 2^(4*rank n u) := by
  obtain ⟨_,l,_,cp,_⟩ := entries_mem.mp hu
  have e : label (j*u.1) (j*u.2) = u := by
    rw [high_first (Nat.mul_le_mul_left j l.le),reduced_scale hj]
    simp [reduced,cp.gcd_eq_one]
  rw [symmetric n (j*u.2),lookup,e,if_pos hu]
  exact ⟨rfl,rfl,rfl⟩

theorem written_iff (hu : u ∈ entries n) (hy : 0 < y) (l : y ≤ x) (hi : x ≤ n) :
    field (lookup n x y) (rank n u) .ss ↔
    ∃ j, 1 ≤ j ∧ j*u.1 ≤ n ∧ x=j*u.1 ∧ y=j*u.2 := by
  rw [first_bit]
  constructor
  · rintro ⟨a,b⟩
    have e := slot_inj a hu b
    rw [high_first l] at e
    obtain ⟨_,_,_,f,g⟩ := reduced_exact (hy.trans_le l) hy
    rw [e] at f g
    exact ⟨_,Nat.gcd_pos_of_pos_right _ hy,f.symm.trans_le hi,f,g⟩
  · rintro ⟨j,h,_,rfl,rfl⟩
    rw [(written hu h).1]
    exact ⟨hu,rfl⟩

end A397205Lean.Slots
