import A397205Lean.Lookup

/-! Extra same-side labels. The four small finite bounds count a superset
of the labels that can be allocated, independently of the search. -/
namespace A397205Lean.Slots
open Finset
variable {n x y : ℕ}

def bigPrimes : List ℕ := [7,11,13,17,19,23,29,31,37,41,43,47]
def smoothList := (List.range 49).filter fun i =>
  i != 0 && bigPrimes.all (fun p => i%p != 0)
def pool (lo hi : ℕ) := (smoothList ×ˢ smoothList).filter fun z =>
  decide (lo < z.1 ∧ z.1 ≤ hi ∧ z.2 < z.1 ∧ Nat.gcd z.1 z.2 = 1)

set_option maxRecDepth 8192 in
set_option maxHeartbeats 4000000 in
theorem pool_bounds :
    (∀ p ∈ bigPrimes, Nat.Prime p ∧ 5 < p) ∧
    (pool 0 29).length ≤ 60 ∧ (pool 6 39).length ≤ 60 ∧
    (pool 10 47).length ≤ 60 ∧ (pool 12 48).length ≤ 60 := by
  decide +kernel

theorem smooth_mem (h : Smooth 5 x) (hx : 0 < x) (hi : x ≤ 48) : x ∈ smoothList := by
  simp only [smoothList,List.mem_filter,List.mem_range,Bool.and_eq_true,bne_iff_ne,
    List.all_eq_true]
  refine ⟨by omega,by omega,?_⟩
  intro p hp e
  obtain ⟨pr,l⟩ := pool_bounds.1 p hp
  exact l.not_ge (h p pr (Nat.dvd_of_mod_eq_zero e))

theorem core_smooth (hi : n ≤ 97) (hx : x ∈ coreSet n) : Smooth 5 x := by
  have a := mem_core.mp hx
  by_cases h : 49 ≤ n
  · exact (core_large h hi a.1).mp hx
  intro p hp d
  by_contra! gt
  have v : p ≠ 6 := by rintro rfl; exact (by decide : ¬Nat.Prime 6) hp
  have z : 7 ≤ p := by omega
  obtain ⟨l,r⟩ := mem_box.mp a.1
  have u := (Nat.le_of_dvd l d).trans r
  exact a.2 p (mem_filter.mpr ⟨mem_box.mpr ⟨hp.pos,u⟩,hp,
    Or.inl (lt_of_lt_of_le (by omega : n < 7*7) (Nat.mul_le_mul z z))⟩) d

def Extra (n : ℕ) (z : Pair) :=
  ∃ x ∈ coreSet n, ∃ y ∈ coreSet n, y < x ∧ reduced x y = z ∧
    z.1 ≤ n/2 ∧ z ∉ entries n

theorem extra_data {z : Pair} (hi : n ≤ 97) (h : Extra n z) :
    z.1 ∈ smoothList ∧ z.2 ∈ smoothList ∧ z.2 < z.1 ∧ z.1.Coprime z.2 ∧
    z.1 ≤ n/2 ∧ (60 ≤ n → n/7 < z.1) := by
  obtain ⟨x,hx,y,hy,l,rfl,e,miss⟩ := h
  have pos := (mem_box.mp (mem_core.mp hy).1).1
  obtain ⟨_,lt,b,cp⟩ := reduced_bounds pos l
  obtain ⟨sx,sy⟩ := smooth_reduced (core_smooth hi hx) (core_smooth hi hy)
  refine ⟨smooth_mem sx (b.trans lt.le) (e.trans (by omega)),smooth_mem sy b
    (lt.le.trans (e.trans (by omega))),lt,cp,e,?_⟩
  intro lo
  by_contra! low
  have low' : (reduced x y).1 ≤ 13 := low.trans (by omega)
  have hp : 7 ∈ primes n := primes_mem.mpr
    ⟨mem_filter.mpr ⟨mem_box.mpr ⟨by decide,by omega⟩,by decide,Or.inr rfl⟩,by omega⟩
  exact miss (entries_mem.mpr ⟨low.trans (cap_max hp),lt,b,cp,.inr (.inr
    ⟨(small_iff b (lt.le.trans low')).mpr sy,
    (small_iff (b.trans lt.le) low').mpr sx⟩)⟩)

end A397205Lean.Slots
