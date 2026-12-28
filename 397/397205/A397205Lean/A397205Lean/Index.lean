import A397205Lean.Bounds
import Mathlib.Tactic.Ring

/-! Dense indexing for the upper-bound table. Each level k contains
one triangle of pairs with a+b ≤ k. -/
namespace A397205Lean.Index
def tri (n : ℕ) := n*(n+1)/2
def block (n : ℕ) := n*(n+1)*(n+2)/6
def offset (k a b : ℕ) := block k + (tri (a+b) + a)
def index (c d k a b : ℕ) := d * block (c+1) + offset k a b

theorem tri_step (n : ℕ) : tri (n+1) = tri n + (n+1) := by
  unfold tri
  rw [show (n+1)*(n+1+1) = n*(n+1)+2*(n+1) by ring]
  omega

theorem twice (n : ℕ) : 2 * tri n = n*(n+1) := by
  induction n with
  | zero => rfl
  | succ n ih => rw [tri_step,mul_add,ih]; ring

theorem block_step (n : ℕ) : block (n+1) = block n + tri (n+1) := by
  have e : (n+1)*(n+1+1)*(n+1+2) =
      n*(n+1)*(n+2) + 3*((n+1)*(n+1+1)) := by ring
  unfold block
  rw [e,← twice (n+1)]
  omega

theorem tri_mono : Monotone tri := monotone_nat_of_le_succ fun n => by rw [tri_step]; omega
theorem block_mono : Monotone block := monotone_nat_of_le_succ fun n => by rw [block_step]; omega

variable {a b k c x y z d e : ℕ}

theorem offset_range (h : a+b ≤ k) :
    block k ≤ offset k a b ∧ offset k a b < block (k+1) := by
  have t : tri (a+b+1) ≤ tri (k+1) := tri_mono (Nat.succ_le_succ h)
  rw [tri_step (a+b)] at t
  rw [offset,block_step]
  omega

theorem offset_inj (h : a+b ≤ k) (g : x+y ≤ z) (eq : offset k a b = offset z x y) :
    k=z ∧ a=x ∧ b=y := by
  obtain ⟨l,r⟩ := offset_range h
  obtain ⟨u,v⟩ := offset_range g
  have ek : k=z := by
    rcases lt_trichotomy k z with lt | t | gt
    · have : block (k+1) ≤ block z := block_mono lt; omega
    · exact t
    · have : block (z+1) ≤ block k := block_mono gt; omega
  subst z
  unfold offset at eq
  have et : a+b=x+y := by
    rcases lt_trichotomy (a+b) (x+y) with lt | t | gt
    · have le := tri_mono (Nat.succ_le_of_lt lt)
      rw [tri_step] at le
      omega
    · exact t
    · have le := tri_mono (Nat.succ_le_of_lt gt)
      rw [tri_step] at le
      omega
  rw [et] at eq
  omega

theorem tri_dense (k : ℕ) (i : ℕ) (h : i < tri (k+1)) :
    ∃ a b, a+b ≤ k ∧ tri (a+b) + a = i := by
  by_cases e : i < tri k
  · cases k with
    | zero => simp [tri] at e
    | succ k =>
      obtain ⟨a,b,r,t⟩ := tri_dense k i e
      exact ⟨a,b,by omega,t⟩
  · rw [tri_step] at h
    exact ⟨i-tri k,k-(i-tri k),by omega,by rw [show i-tri k+(k-(i-tri k))=k by omega]; omega⟩
termination_by k

theorem block_dense (c i : ℕ) (h : i < block (c+1)) :
    ∃ k a b, a+b ≤ k ∧ k ≤ c ∧ offset k a b = i := by
  by_cases e : i < block c
  · cases c with
    | zero => simp [block] at e
    | succ c =>
      obtain ⟨k,a,b,r,t,w⟩ := block_dense c i e
      exact ⟨k,a,b,r,by omega,w⟩
  · rw [block_step] at h
    obtain ⟨a,b,r,t⟩ := tri_dense c (i-block c) (by omega)
    exact ⟨c,a,b,r,le_rfl,by rw [offset,t]; omega⟩
termination_by c

theorem index_range (h : a+b ≤ k) (g : k ≤ c) :
    d*block (c+1) ≤ index c d k a b ∧ index c d k a b < (d+1)*block (c+1) := by
  have : offset k a b < block (c+1) := (offset_range h).2.trans_le (block_mono (Nat.succ_le_succ g))
  rw [index,add_mul,one_mul]
  omega

theorem index_inj (h : a+b ≤ k) (g : k ≤ c) (h' : x+y ≤ z) (g' : z ≤ c)
    (eq : index c d k a b = index c e z x y) :
    d=e ∧ k=z ∧ a=x ∧ b=y := by
  have l := index_range (d:=d) h g
  have r := index_range (d:=e) h' g'
  have ed : d=e := by
    rcases lt_trichotomy d e with lt | t | gt
    · have : (d+1)*block (c+1) ≤ e*block (c+1) := Nat.mul_le_mul_right _ lt; omega
    · exact t
    · have : (e+1)*block (c+1) ≤ d*block (c+1) := Nat.mul_le_mul_right _ gt; omega
  subst e
  exact ⟨rfl,offset_inj h h' (Nat.add_left_cancel eq)⟩

theorem size (c : ℕ) : index c 4096 0 0 0 = 4096 * block (c+1) := by
  simp [index,offset,block,tri]

theorem dense {i : ℕ} (h : i < index c 4096 0 0 0) :
    ∃ d k a b, d < 4096 ∧ a+b ≤ k ∧ k ≤ c ∧ index c d k a b = i := by
  rw [size] at h
  have pos : 0 < block (c+1) := by
    have := block_mono (show 1 ≤ c+1 by omega)
    exact lt_of_lt_of_le (by decide : 0 < block 1) this
  obtain ⟨k,a,b,l,r,w⟩ := block_dense c _ (Nat.mod_lt i pos)
  refine ⟨_,k,a,b,(Nat.div_lt_iff_lt_mul pos).mpr h,l,r,?_⟩
  rw [index,w,mul_comm]
  exact Nat.div_add_mod _ _

theorem capacity (hc : c ≤ 33) : index c 4096 0 0 0 ≤ 29245440 := by
  rw [size]
  exact Nat.mul_le_mul_left 4096 (block_mono (show c+1 ≤ 34 by omega))

theorem arithmetic (hc : c ≤ 33) (hd : d < 4096) (h : a+b ≤ k) (g : k ≤ c) :
    (c+1)*(c+2)*(c+3) < 2^31 ∧ k*(k+1)*(k+2) < 2^31 ∧
    (a+b)*(a+b+1) < 2^31 ∧ index c d k a b < 2^31 := by
  have bound (x : ℕ) (hx : x ≤ 34) : x*(x+1)*(x+2) < 2^31 :=
    lt_of_le_of_lt (Nat.mul_le_mul (Nat.mul_le_mul hx (show x+1 ≤ 35 by omega))
      (show x+2 ≤ 36 by omega)) (by decide)
  have l := (index_range (d:=d) h g).2.trans_le
    (Nat.mul_le_mul_right _ (show d+1 ≤ 4096 by omega))
  have t := capacity hc
  rw [size] at t
  exact ⟨bound _ (by omega),bound _ (by omega),
    lt_of_le_of_lt (Nat.mul_le_mul (show a+b ≤ 33 by omega)
      (show a+b+1 ≤ 34 by omega)) (by decide),by omega⟩

end A397205Lean.Index

