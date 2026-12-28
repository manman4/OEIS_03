import A397205Lean.Flags

/-! Bit semantics on the low 128 positions. Complements use XOR with
the all-ones word so that no unbounded complement is needed. -/
namespace A397205Lean
namespace Masks

def bit (v : ℕ) : ℕ := 1 <<< (v-1)
def full : ℕ := 2^128-1
def reads (m v : ℕ) : Prop := m.testBit (v-1) = true

theorem bit_spec {v w : ℕ} (hv : 0 < v) (hw : 0 < w) :
    reads (bit v) w ↔ v = w := by
  unfold reads bit
  rw [Nat.shiftLeft_eq,one_mul,Nat.testBit_two_pow,decide_eq_true_eq]
  omega

theorem bit_injective {v w : ℕ} (hv : 0 < v) (hw : 0 < w) (h : bit v = bit w) : v=w := by
  apply (bit_spec hv hw).mp
  rw [h]
  exact (bit_spec hw hw).mpr rfl

theorem box_mask {n v : ℕ} (hv : 0 < v) :
    reads (2^n - 1) v ↔ v ∈ box n := by
  simp only [reads,Nat.testBit_two_pow_sub_one,decide_eq_true_eq,mem_box]
  omega

theorem reads_union (x y v : ℕ) : reads (x ||| y) v ↔ reads x v ∨ reads y v := by
  simp [reads]

theorem reads_inter (x y v : ℕ) : reads (x &&& y) v ↔ reads x v ∧ reads y v := by
  simp [reads]

theorem reads_diff (x y : ℕ) {v : ℕ} (hv : v ≤ 128) :
    reads (x &&& (full ^^^ y)) v ↔ reads x v ∧ ¬reads y v := by
  rw [reads_inter]
  have e : v-1 < 128 := by omega
  have f : full.testBit (v-1) = true := (Nat.testBit_two_pow_sub_one 128 (v-1)).trans (decide_eq_true e)
  simp [reads,f]

theorem reads_other {x y : ℕ} (sub : ∀ v, reads y v → reads x v) (v : ℕ) :
    reads (x ^^^ y) v ↔ reads x v ∧ ¬reads y v := by
  specialize sub v
  unfold reads at *
  rw [Nat.testBit_xor]
  cases h : x.testBit (v-1) <;> cases k : y.testBit (v-1) <;> simp_all

def ss : ℕ := full / 15
def tt : ℕ := ss <<< 1
def sameSide : ℕ := ss ||| tt
def forbid (h : ℕ) : ℕ :=
  ((h &&& ss) <<< 1) ||| ((h &&& tt) >>> 1) ||| (h &&& (full ^^^ sameSide))

set_option maxRecDepth 4096 in
set_option maxHeartbeats 800000 in
private theorem lanes : ∀ i : Fin 128,
    ss.testBit i.val = decide (i.val%4=0) ∧
    tt.testBit i.val = decide (i.val%4=1) ∧
    (full ^^^ sameSide).testBit i.val = decide (2 ≤ i.val%4) := by
  decide

theorem ss_bit {i : ℕ} (e : i < 128) :
    ss.testBit i = decide (i%4=0) := (lanes ⟨i,e⟩).1

theorem tt_bit {i : ℕ} (e : i < 128) :
    tt.testBit i = decide (i%4=1) := (lanes ⟨i,e⟩).2.1

theorem cross_bit {i : ℕ} (e : i < 128) :
    (full ^^^ sameSide).testBit i = decide (2 ≤ i%4) := (lanes ⟨i,e⟩).2.2

def offset : Lane → ℕ
  | .ss => 0
  | .tt => 1
  | .st => 2
  | .ts => 3

def field (h k : ℕ) (a : Lane) : Prop := h.testBit (4*k + offset a) = true

private theorem tt_top : tt.testBit 128 = false := by decide

theorem forbid_bit (h : ℕ) {i : ℕ} (u : i < 128) :
    (forbid h).testBit i =
      if i%4=0 then h.testBit (i+1) else
      if i%4=1 then h.testBit (i-1) else h.testBit i := by
  have next : tt.testBit (1+i) = decide ((1+i)%4=1) := by
    by_cases a : 1+i < 128
    · exact tt_bit a
    · rw [show 1+i=128 by omega,tt_top]; decide
  simp only [forbid,Nat.testBit_or,Nat.testBit_shiftLeft,Nat.testBit_shiftRight,
    Nat.testBit_and,ss_bit (show i-1 < 128 by omega),next,cross_bit u]
  simp only [Nat.add_comm 1 i]
  by_cases a : i%4=0
  · have f : ¬(1 ≤ i ∧ (i-1)%4=0) := by omega
    by_cases z : 1 ≤ i
    · have w : (i-1)%4 ≠ 0 := fun t => f ⟨z,t⟩
      simp [a,z,w,show (i+1)%4=1 by omega]
    · simp [a,z,show (i+1)%4=1 by omega]
  by_cases b : i%4=1
  · simp [b,show 1 ≤ i by omega,show (i-1)%4=0 by omega,show (i+1)%4≠1 by omega]
  · simp [a,b,show 2 ≤ i%4 by omega,show (i-1)%4≠0 by omega,show (i+1)%4≠1 by omega]

theorem forbid_spec (h : ℕ) {k : ℕ} (hk : k < 32) (a : Lane) :
    field (forbid h) k a ↔ Lane.forbids (field h) k a := by
  unfold Lane.forbids field
  rw [forbid_bit h (show 4*k+offset a < 128 by cases a <;> simp [offset] <;> omega)]
  cases a <;> simp [offset,Lane.blocked,Nat.add_mod]

theorem forbid_or (h g : ℕ) {k : ℕ} (hk : k < 32) (a : Lane) :
    field (forbid (h ||| g)) k a ↔ field (forbid h ||| forbid g) k a := by
  have e (x y : ℕ) (b : Lane) : field (x ||| y) k b ↔ field x k b ∨ field y k b := by
    simp [field]
  rw [e (forbid h) (forbid g),forbid_spec _ hk,forbid_spec _ hk,forbid_spec _ hk]
  exact e _ _ _

theorem forbid_project (h m : ℕ) {k : ℕ} (hk : k < 32) (a : Lane) :
    field (forbid (h % 2^(4*m))) k a ↔ k < m ∧ field (forbid h) k a := by
  rw [forbid_spec _ hk,forbid_spec _ hk]
  unfold Lane.forbids field
  have z : offset a.blocked < 4 := by cases a <;> decide
  have eq : 4*k + offset a.blocked < 4*m ↔ k < m := by omega
  simp [Nat.testBit_mod_two_pow,eq]

end Masks
end A397205Lean

