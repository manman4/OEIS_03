import A397205Lean.Capacity

/-! The bit contribution of one pair, and the two inner scans.
The ratio table is required to use only the first bit of each slot. -/
namespace A397205Lean.Masks
abbrev RatioTable := ℕ → ℕ → ℕ

def Aligned (r : RatioTable) :=
  ∀ x y i, (r x y).testBit i = true → i % 4 = 0

def gather (f : ℕ → ℕ) : List ℕ → ℕ
  | [] => 0
  | x::xs => f x ||| gather f xs

theorem gathered (f : ℕ → ℕ) (xs : List ℕ) (k : ℕ) (a : Lane) :
    field (gather f xs) k a ↔ ∃ x ∈ xs, field (f x) k a := by
  induction xs with
  | nil => simp [gather,field]
  | cons x xs ih =>
    rw [gather]
    unfold field at ih ⊢
    rw [Nat.testBit_or,Bool.or_eq_true,ih]
    simp

theorem shift_lane {w : ℕ} (h : ∀ i, w.testBit i = true → i%4 = 0)
    (k : ℕ) (a b : Lane) :
    field (w <<< offset b) k a ↔ a=b ∧ field w k .ss := by
  have l : offset a ≤ 3 := by cases a <;> decide
  have u : offset b ≤ 3 := by cases b <;> decide
  unfold field
  rw [Nat.testBit_shiftLeft,Bool.and_eq_true,decide_eq_true_eq]
  constructor
  · rintro ⟨ge,e⟩
    have t := h _ e
    have eq : offset a = offset b := by omega
    have same : a=b := by cases a <;> cases b <;> simp_all [offset]
    refine ⟨same,?_⟩
    rw [eq,Nat.add_sub_cancel] at e
    exact e
  · rintro ⟨rfl,hk⟩
    rw [Nat.add_sub_cancel]
    exact ⟨by omega,hk⟩

def direction (x y : ℕ) (inS : Bool) : Lane :=
  if inS = decide (x > y) then .st else .ts

theorem orientation {x y : ℕ} (h : x ≠ y) :
    direction x y true = (if y < x then .st else .ts) ∧
    direction x y false = (if x < y then .st else .ts) := by
  rcases lt_or_gt_of_ne h with e|e <;> simp [direction,e,not_lt.mpr e.le]

def within (r : RatioTable) (x : ℕ) (ys : List ℕ) := gather (r x) ys

def cross (r : RatioTable) (x : ℕ) (ys : List ℕ) (inS : Bool) :=
  gather (fun y => r x y <<< offset (direction x y inS)) ys

variable {r : RatioTable}

theorem within_spec (h : Aligned r) (x : ℕ) (ys : List ℕ) (k : ℕ) (a b : Lane) :
    field (within r x ys <<< offset b) k a ↔
      ∃ y ∈ ys, a=b ∧ field (r x y) k .ss := by
  have ok : ∀ i, (within r x ys).testBit i = true → i%4 = 0 := by
    intro i
    induction ys with
    | nil => simp [within,gather]
    | cons y ys ih =>
      change (r x y ||| within r x ys).testBit i = true → _
      rw [Nat.testBit_or,Bool.or_eq_true]
      exact fun e => e.elim (h x y i) ih
  rw [shift_lane ok,within,gathered]
  constructor
  · rintro ⟨e,y,hy,f⟩
    exact ⟨y,hy,e,f⟩
  · rintro ⟨y,hy,e,f⟩
    exact ⟨e,y,hy,f⟩

theorem cross_spec (h : Aligned r) (x : ℕ) (ys : List ℕ) (s : Bool) (k : ℕ) (a : Lane) :
    field (cross r x ys s) k a ↔
      ∃ y ∈ ys, a=direction x y s ∧ field (r x y) k .ss := by
  simp only [cross,gathered,shift_lane (h x _)]

end A397205Lean.Masks
