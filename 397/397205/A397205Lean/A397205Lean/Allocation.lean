import A397205Lean.Capacity
import A397205Lean.Representatives

/-! At the final level of tail, reserve the first prime on both sides.
Moving the first i remaining primes to the left gives the i-th pair. -/
namespace A397205Lean.Allocation
open Finset
variable {m n p i j : ℕ} {xs : List ℕ}

def left (p : ℕ) (xs : List ℕ) (i : ℕ) := insert p (xs.take i).toFinset
def right (p : ℕ) (xs : List ℕ) (i : ℕ) := insert p (xs.drop i).toFinset

theorem head (e : Masks.scan m = p::xs) (h : Masks.values m = singles n) :
    Large n p ∧ (∀ q ∈ singles n, p ≤ q) ∧ xs.toFinset = (singles n).erase p ∧
    (p::xs).Nodup ∧ (singles n).card = xs.length+1 := by
  have ord := scan_sorted m
  obtain ⟨nd,mem⟩ := Masks.scan_spec m
  have len := scan_length m
  rw [e] at ord nd
  rw [e,h] at mem len
  have lt := (List.pairwise_cons.mp ord).1
  refine ⟨mem_singles.mp ((mem p).mp (by simp)),?_,?_,nd,len.symm⟩
  · intro q hq
    rcases List.mem_cons.mp ((mem q).mpr hq) with rfl|hq
    · exact le_rfl
    · exact (lt q hq).le
  · ext q
    rw [List.mem_toFinset,mem_erase,← mem,List.mem_cons]
    exact ⟨fun f => ⟨(lt q f).ne',Or.inr f⟩,fun f => f.2.resolve_left f.1⟩

theorem cut (nd : (p::xs).Nodup) (hi : i ≤ xs.length) :
    (xs.take i).toFinset ∪ (xs.drop i).toFinset = xs.toFinset ∧
    Disjoint (xs.take i).toFinset (xs.drop i).toFinset ∧
    (left p xs i).card = i+1 ∧ (right p xs i).card = xs.length-i+1 := by
  obtain ⟨np,d⟩ := List.nodup_cons.mp nd
  have cat := List.take_append_drop i xs
  have u : (xs.take i).toFinset ∪ (xs.drop i).toFinset = xs.toFinset := by
    rw [← List.toFinset_append,cat]
  have nn : p ∉ (xs.take i).toFinset ∪ (xs.drop i).toFinset := by
    simpa [u] using np
  have a := List.toFinset_card_of_nodup (show (xs.take i).Nodup from d.take)
  have b := List.toFinset_card_of_nodup (show (xs.drop i).Nodup from d.drop)
  rw [List.length_take,min_eq_left hi] at a
  rw [List.length_drop] at b
  refine ⟨u,?_,?_,?_⟩
  · apply card_union_eq_card_add_card.mp
    rw [u,a,b,List.toFinset_card_of_nodup d]
    omega
  · rw [left,card_insert_of_notMem (fun h => nn (mem_union_left _ h)),a]
  · rw [right,card_insert_of_notMem (fun h => nn (mem_union_right _ h)),b]

/-- The rows ignore the initial prohibition state. The sentinel is -1. -/
def initial (_state len s : ℕ) : ℤ :=
  if 1 ≤ s ∧ s ≤ len then ↑(len+1-s : ℕ) else -1

theorem initial_exact (state : ℕ) (e : Masks.scan m = p::xs)
    (h : Masks.values m = singles n) :
    initial state (Masks.count m) i = (j : ℤ) ↔
      ∃ t ≤ xs.length, (left p xs t).card = i ∧ (right p xs t).card = j := by
  obtain ⟨_,_,_,nd,len⟩ := head e h
  rw [Masks.count_eq,h,len,initial]
  constructor
  · intro f
    split at f
    · obtain ⟨_,_,a,b⟩ := cut nd (i:=i-1) (by omega)
      exact ⟨i-1,by omega,by omega,by omega⟩
    · omega
  · rintro ⟨t,ht,rfl,rfl⟩
    obtain ⟨_,_,a,b⟩ := cut nd ht
    rw [a,b,if_pos (by omega)]
    omega

theorem move_one {y : ℕ} {ys : List ℕ} (h : xs.drop i = y::ys) :
    left p xs (i+1) = insert y (left p xs i) ∧
    right p xs i = insert y (right p xs (i+1)) := by
  have t : xs.take (i+1) = xs.take i ++ [y] := by
    rw [List.take_add,h]
    rfl
  have d : xs.drop (i+1) = ys := by rw [← List.drop_drop,h]; rfl
  simp [left,right,t,d,h,insert_comm]

theorem realize (e : Masks.scan m = p::xs) (h : Masks.values m = singles n)
    (hi : i ≤ xs.length) :
    Normal n p (left p xs i) (right p xs i) := by
  obtain ⟨hp,_,tail,nd,_⟩ := head e h
  obtain ⟨u,d,_,_⟩ := cut nd hi
  have mem : p ∈ box n := mem_box.mpr ⟨hp.prime.pos,hp.le⟩
  have base : Shared n p {p} {p} := by
    refine ⟨⟨singleton_subset_iff.mpr mem,singleton_subset_iff.mpr mem,?_⟩,by simp,by simp⟩
    intro x hx y hy z hz w hw _
    simp only [mem_singleton] at hx hy hz hw
    exact ⟨hx.trans hz.symm,hy.trans hw.symm⟩
  have hd : Disjoint ({p} ∪ ({p} : Side)) ((singles n).erase p) := by simp
  simpa [left,right] using (base.split hd (u.trans tail) d).1

theorem sizes (e : Masks.scan m = p::xs) (h : Masks.values m = singles n) :
    (∃ t ≤ xs.length, (left p xs t).card = i ∧ (right p xs t).card = j) ↔
      1 ≤ i ∧ i ≤ (singles n).card ∧ j = (singles n).card+1-i := by
  rw [← initial_exact 0 e h,Masks.count_eq,h,initial]
  split <;> omega

end A397205Lean.Allocation
