import A397205Lean.Words

/-! The same argument applies independently to the feature and extra
words. The contents attached to a position are arbitrary. -/
namespace A397205Lean.Chunks
open Masks

variable {m k pos : ℕ}

theorem high_positions (h : m < 2^k) :
    positions (2^k + m) = insert k (positions m) := by
  have e : 2^k + m = (2^k ||| m) := by
    simpa only [Nat.shiftLeft_eq,one_mul] using
      (Nat.shiftLeft_add_eq_or_of_lt h (a:=1))
  ext i
  rw [e]
  rw [mem_positions,Nat.testBit_or,Bool.or_eq_true,Nat.testBit_two_pow,
    decide_eq_true_eq,Finset.mem_insert,mem_positions]
  simp only [eq_comm]

/-- Only rows below 2^width are filled when the block is partial. -/
def Built (table item : ℕ → ℕ) (width : ℕ) :=
  table 0 = 0 ∧ ∀ k < width, ∀ m < 2^k,
    table (2^k+m) = table m ||| item k

theorem block_spec {table item : ℕ → ℕ} {width : ℕ}
    (good : Built table item width) (lim : m < 2^width) (bit : ℕ) :
    (table m).testBit bit = true ↔
      ∃ i ∈ positions m, (item i).testBit bit = true := by
  induction width generalizing m with
  | zero =>
    have e : m = 0 := by simp at lim; exact lim
    simp [e,good.1]
  | succ w ih =>
    have lower : Built table item w :=
      ⟨good.1,fun j h => good.2 j (by omega)⟩
    by_cases h : m < 2^w
    · exact ih lower h
    · rw [pow_succ] at lim
      have e : m - 2^w < 2^w := by omega
      have u := good.2 w (by omega) (m-2^w) e
      have v := high_positions e
      rw [show 2^w+(m-2^w)=m by omega] at u v
      rw [u,v,Nat.testBit_or,Bool.or_eq_true,ih lower e]
      simp [or_comm]

def byte (m start : ℕ) := (m >>> start) &&& 255

theorem byte_mem {i start : ℕ} :
    i ∈ positions (byte m start) ↔ i < 8 ∧ start+i ∈ positions m := by
  unfold byte
  rw [show 255 = 2^8-1 by decide]
  rw [mem_positions,Nat.testBit_and,Bool.and_eq_true,Nat.testBit_two_pow_sub_one,
    decide_eq_true_eq,mem_positions,Nat.testBit_shiftRight,and_comm]

theorem byte_range (h : m < 2^pos) (start : ℕ) :
    byte m start < 2^(min 8 (pos-start)) := by
  have small : ∀ i ∈ positions (byte m start), i < min 8 (pos-start) := by
    intro i hi
    obtain ⟨a,b⟩ := byte_mem.mp hi
    have := positions_bound h b
    omega
  have eq : byte m start % 2^(min 8 (pos-start)) = byte m start := by
    apply Nat.eq_of_testBit_eq
    intro i
    rw [Nat.testBit_mod_two_pow]
    by_cases e : (byte m start).testBit i = true
    · simp [small i (mem_positions.mpr e),e]
    · simp [e]
  exact eq ▸ Nat.mod_lt _ (by positivity)

def collect (tables : ℕ → ℕ → ℕ) (pos m : ℕ) :=
  tables 0 (byte m 0) |||
  (if 8 < pos then tables 8 (byte m 8) else 0) |||
  (if 16 < pos then tables 16 (byte m 16) else 0) |||
  (if 24 < pos then tables 24 (byte m 24) else 0)

def hit (m : ℕ) (p : ℕ → Prop) (start : ℕ) :=
  ∃ i ∈ positions m, start ≤ i ∧ i < start+8 ∧ p i

theorem cover {p : ℕ → Prop} (h : m < 2^pos) (hp : pos ≤ 32) :
    (((hit m p 0 ∨ 8 < pos ∧ hit m p 8) ∨ 16 < pos ∧ hit m p 16) ∨
      24 < pos ∧ hit m p 24) ↔ ∃ i ∈ positions m, p i := by
  constructor
  · have w : ∀ s, hit m p s → ∃ i ∈ positions m, p i := by
      rintro s ⟨i,hi,_,_,e⟩
      exact ⟨i,hi,e⟩
    rintro (((a|⟨_,b⟩)|⟨_,c⟩)|⟨_,d⟩)
    · exact w _ a
    · exact w _ b
    · exact w _ c
    · exact w _ d
  · rintro ⟨i,hi,e⟩
    have := positions_bound h hi
    by_cases a : i < 8
    · exact .inl (.inl (.inl ⟨i,hi,by omega,a,e⟩))
    by_cases b : i < 16
    · exact .inl (.inl (.inr ⟨by omega,i,hi,by omega,b,e⟩))
    by_cases c : i < 24
    · exact .inl (.inr ⟨by omega,i,hi,by omega,c,e⟩)
    exact .inr ⟨by omega,i,hi,by omega,by omega,e⟩

theorem collect_spec {tables : ℕ → ℕ → ℕ} {item : ℕ → ℕ}
    (built : ∀ s ∈ ({0,8,16,24} : Side),
      Built (tables s) (fun i => item (s+i)) (min 8 (pos-s)))
    (h : m < 2^pos) (hp : pos ≤ 32) (b : ℕ) :
    (collect tables pos m).testBit b = true ↔
      ∃ i ∈ positions m, (item i).testBit b = true := by
  let p := fun i => (item i).testBit b = true
  have w : ∀ s ∈ ({0,8,16,24} : Side),
      (tables s (byte m s)).testBit b = true ↔ hit m p s := by
    intro s hs
    rw [block_spec (built s hs) (byte_range h s)]
    constructor
    · rintro ⟨i,hi,e⟩
      obtain ⟨a,c⟩ := byte_mem.mp hi
      exact ⟨s+i,c,by omega,by omega,e⟩
    · rintro ⟨i,hi,l,u,e⟩
      have q : s+(i-s)=i := by omega
      refine ⟨i-s,byte_mem.mpr ⟨by omega,by rwa [q]⟩,?_⟩
      rw [q]
      exact e
  have opt : ∀ s ∈ ({0,8,16,24} : Side),
      (if s < pos then tables s (byte m s) else 0).testBit b = true ↔
      s < pos ∧ hit m p s := by
    intro s hs
    split
    · next e => simp [e,w s hs]
    · next e => simp [e]
  rw [collect,← cover (p:=p) h hp]
  simp only [Nat.testBit_or,Bool.or_eq_true,w 0 (by simp),
    opt 8 (by simp),opt 16 (by simp),opt 24 (by simp)]

end A397205Lean.Chunks
