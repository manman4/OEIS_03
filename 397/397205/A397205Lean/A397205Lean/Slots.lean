import A397205Lean.Partition

/-! The table is ordered by increasing larger term, then smaller term.
A slot stores the reduced pair (larger, smaller). -/
namespace A397205Lean.Slots
open Finset
abbrev Pair := ℕ × ℕ
def primes (n : ℕ) := (primeList n).filter fun p => decide (p ≤ n/2)
def cap (n : ℕ) := match primes n with
  | [] => 0
  | p::_ => n/p

variable {n p q i j x y k : ℕ}

theorem primes_mem : p ∈ primes n ↔ p ∈ selected n ∧ p ≤ n/2 := by
  simp [primes,mem_primeList]

theorem cap_cases (n : ℕ) :
    (primes n = [] ∧ cap n = 0) ∨ (∃ p ∈ primes n, cap n = n/p ∧ ∀ q ∈ primes n, p ≤ q) := by
  have ord : (primes n).Pairwise (· < ·) := (prime_order n).1.filter _
  unfold cap
  cases h : primes n with
  | nil => exact .inl ⟨rfl,rfl⟩
  | cons p ps =>
    rw [h] at ord
    refine .inr ⟨p,List.mem_cons_self,rfl,?_⟩
    intro q hq
    rcases List.mem_cons.mp hq with rfl|e
    · exact le_rfl
    · exact ((List.pairwise_cons.mp ord).1 q e).le

theorem cap_max (h : p ∈ primes n) : n/p ≤ cap n := by
  rcases cap_cases n with ⟨e,_⟩|⟨q,hq,e,m⟩
  · simp [e] at h
  · rw [e]
    exact Nat.div_le_div_left (m _ h) (lt_of_lt_of_le (by decide : 0 < 2)
      (selected_iff.mp (primes_mem.mp hq).1).1)

theorem outer_bound (hp : Outer n p) (hi : n ≤ 97) :
    n/p ≤ 8 ∧ (n ≤ 76 → n/p ≤ 6) := by
  have pos := hp.1.pos
  have a : n/p < p := (Nat.div_lt_iff_lt_mul pos).mpr (hp.square hi)
  rcases hp.2 with h|h
  · by_cases l : p ≤ 7
    · omega
    have b : n/p < 7 := (Nat.div_lt_iff_lt_mul pos).mpr (by omega)
    omega
  · have b : n/p < 9 := (Nat.div_lt_iff_lt_mul pos).mpr (by omega)
    refine ⟨by omega,fun f => ?_⟩
    have c : n/p < 7 := (Nat.div_lt_iff_lt_mul pos).mpr (by omega)
    omega

theorem cap_bound (hi : n ≤ 97) : cap n ≤ 13 ∧ (n < 77 → cap n ≤ 10) := by
  rcases cap_cases n with ⟨_,e⟩|⟨p,hp,e,_⟩
  · omega
  rw [e]
  have sel := (primes_mem.mp hp).1
  by_cases h : n < 49
  · have := outer_bound ((selected_small h).mp sel).2 hi
    omega
  rcases ((selected_large (by omega) hi).mp sel).2 with f|rfl
  · have := outer_bound f hi
    omega
  · omega

def allowed (late : Bool) (y x : ℕ) : Bool :=
  decide (1 ≤ x ∧ Nat.gcd y x = 1 ∧
    (late = false ∨ y ≤ 8 ∨ (x%7 ≠ 0 ∧ x%11 ≠ 0 ∧ x%13 ≠ 0) ∧
      (y%7 ≠ 0 ∧ y%11 ≠ 0 ∧ y%13 ≠ 0)))

def row (late : Bool) (y : ℕ) : List Pair :=
  ((List.range y).filter (allowed late y)).map fun x => (y,x)

def through (late : Bool) : ℕ → List Pair
  | 0 => []
  | k+1 => through late k ++ row late (k+1)

def entries (n : ℕ) := through (decide (77 ≤ n)) (cap n)

variable {late : Bool}

theorem row_mem : (y,x) ∈ row late k ↔
    y=k ∧ x<k ∧ 1 ≤ x ∧ y.Coprime x ∧
    (late=false ∨ y≤8 ∨ small x ∧ small y) := by
  simp only [row,List.mem_map,List.mem_filter,List.mem_range,allowed,decide_eq_true_eq,
    Prod.mk.injEq]
  constructor
  · rintro ⟨z,⟨l,h⟩,rfl,rfl⟩
    exact ⟨rfl,l,h⟩
  · rintro ⟨rfl,l,h⟩
    exact ⟨_,⟨l,h⟩,rfl,rfl⟩

theorem through_mem : (y,x) ∈ through late k ↔
    y ≤ k ∧ x < y ∧ 1 ≤ x ∧ y.Coprime x ∧
    (late=false ∨ y≤8 ∨ small x ∧ small y) := by
  induction k with
  | zero => simp [through]; omega
  | succ k ih =>
    rw [through,List.mem_append,ih,row_mem]
    by_cases e : y=k+1
    · subst y
      simp
    · have h : y ≤ k+1 ↔ y ≤ k := by omega
      simp [e,h]

theorem entries_mem : (y,x) ∈ entries n ↔
    y ≤ cap n ∧ x < y ∧ 1 ≤ x ∧ y.Coprime x ∧
    (n<77 ∨ y≤8 ∨ small x ∧ small y) := by
  simp [entries,through_mem]

theorem unique (late : Bool) (k : ℕ) : (through late k).Nodup := by
  induction k with
  | zero => simp [through]
  | succ k ih =>
    rw [through,List.nodup_append]
    refine ⟨ih,?_,?_⟩
    · exact ((show (List.range (k+1)).Nodup from List.nodup_range).filter (allowed late (k+1))).map (fun _ _ e => (Prod.mk.inj e).2)
    · rintro ⟨a,b⟩ h ⟨c,d⟩ g e
      have := (through_mem.mp h).1
      have := (row_mem.mp g).1
      obtain ⟨rfl,rfl⟩ := Prod.mk.inj e
      omega

theorem prefix_of_le (late : Bool) (h : i ≤ j) : through late i <+: through late j := by
  induction h with
  | refl => exact List.prefix_refl _
  | step _ ih => exact ih.trans (List.prefix_append ..)

end A397205Lean.Slots
