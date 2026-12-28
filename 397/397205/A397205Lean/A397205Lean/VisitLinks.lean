import A397205Lean.Update

/-! Relate the two independent chunk lookups to ratios of actual values.
The numbering of the additional ratios follows the order of first use. -/
namespace A397205Lean.Visit
open Finset Masks Slots Chunks
variable {n x pos m : ℕ} {s : Side} {xs : List Pair}
  {order : ℕ → ℕ} {tables : ℕ → ℕ → ℕ}

def Tables (t : ℕ → ℕ → ℕ) (item : ℕ → ℕ) (pos : ℕ) :=
  ∀ b ∈ ({0,8,16,24} : Side), Built (t b) (fun i => item (b+i)) (min 8 (pos-b))

theorem by_value {f : ℕ → ℕ}
    (b : Tables tables (fun i => f (order i)) pos)
    (h : m < 2^pos) (hp : pos ≤ 32) (idx : (positions m).image order = s) (i : ℕ) :
    (collect tables pos m).testBit i = true ↔ ∃ y ∈ s, (f y).testBit i = true := by
  rw [collect_spec (tables:=tables) (item:=fun i => f (order i)) (pos:=pos) b h hp,← idx]
  constructor
  · rintro ⟨j,mj,e⟩
    exact ⟨_,mem_image_of_mem _ mj,e⟩
  · rintro ⟨y,hy,e⟩
    obtain ⟨j,mj,rfl⟩ := mem_image.mp hy
    exact ⟨_,mj,e⟩

theorem features (b : Tables tables (fun i => lookup n x (order i)) pos)
    (h : m < 2^pos) (hp : pos ≤ 32) (idx : (positions m).image order = s)
    (early : Earlier x s) : Links n x s (collect tables pos m) := by
  intro k a
  rw [field,by_value (f:=lookup n x) b h hp idx]
  constructor
  · rintro ⟨y,hy,u⟩
    have o := aligned n x y _ u
    have e : a = .ss := by cases a <;> simp [offset] at o ⊢
    subst a
    obtain ⟨mem,eq⟩ := first_bit.mp u
    exact ⟨rfl,_,mem,eq,y,hy,early y hy,(high_first (early y hy).le).symm⟩
  · rintro ⟨rfl,z,mem,eq,y,hy,l,rfl⟩
    exact ⟨_,hy,first_bit.mpr (by rw [high_first l.le]; exact ⟨mem,eq⟩)⟩

def extraItem (xs : List Pair) (x y : ℕ) :=
  if reduced x y ∈ xs then extraBit xs (reduced x y) else 0

theorem extras (b : Tables tables (fun i => extraItem xs x (order i)) pos)
    (h : m < 2^pos) (hp : pos ≤ 32) (idx : (positions m).image order = s)
    (early : Earlier x s) : ExtraWord xs (New x s) (collect tables pos m) := by
  intro i
  rw [by_value (f:=extraItem xs x) b h hp idx]
  constructor
  · rintro ⟨y,hy,u⟩
    by_cases mem : reduced x y ∈ xs
    · simp only [extraItem,if_pos mem,extraBit,Nat.testBit_two_pow,decide_eq_true_eq] at u
      exact ⟨_,mem,by simpa only [eq_comm] using u,y,hy,early y hy,rfl⟩
    · simp [extraItem,mem] at u
  · rintro ⟨z,mem,rfl,y,hy,l,rfl⟩
    exact ⟨y,hy,by simp [extraItem,mem,extraBit]⟩

end A397205Lean.Visit
