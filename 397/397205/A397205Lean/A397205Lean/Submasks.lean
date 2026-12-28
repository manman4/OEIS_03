import A397205Lean.Pop

/-! Enumeration of submasks in strictly decreasing order. -/
namespace A397205Lean.Masks
open Finset
variable {x y m : ℕ}

theorem and_subset (x m : ℕ) : positions (x &&& m) ⊆ positions m := by
  intro i hi
  simp only [mem_positions,Nat.testBit_and,Bool.and_eq_true] at hi
  exact mem_positions.mpr hi.2

theorem and_fixed (h : positions x ⊆ positions m) : x &&& m = x := by
  apply Nat.eq_of_testBit_eq
  intro i
  rw [Nat.testBit_and]
  by_cases e : x.testBit i = true
  · simp [e,mem_positions.mp (h (mem_positions.mpr e))]
  · simp [e]

theorem mask_le (h : positions x ⊆ positions m) : x ≤ m := by
  calc
    _ = x &&& m := (and_fixed h).symm
    _ ≤ m := Nat.and_le_right

theorem half_sub (h : positions x ⊆ positions m) :
    positions (x/2) ⊆ positions (m/2) := by
  intro i hi
  rw [mem_positions,← Nat.testBit_succ] at hi ⊢
  exact mem_positions.mp (h (mem_positions.mpr hi))

theorem units_le (h : positions x ⊆ positions m) : x%2 ≤ m%2 := by
  have u : x.testBit 0 = true → m.testBit 0 = true :=
    fun e => mem_positions.mp (h (mem_positions.mpr e))
  simp only [Nat.testBit_zero,decide_eq_true_eq] at u
  omega

theorem half_and (x m : ℕ) : (x &&& m)/2 = x/2 &&& m/2 := by
  apply Nat.eq_of_testBit_eq
  intro i
  rw [← Nat.testBit_succ,Nat.testBit_and,Nat.testBit_succ,Nat.testBit_succ,Nat.testBit_and]

theorem units_and (x m : ℕ) :
    (x &&& m)%2 = 1 ↔ x%2 = 1 ∧ m%2 = 1 := by
  have e : (x &&& m).testBit 0 = true ↔ x.testBit 0 = true ∧ m.testBit 0 = true := by
    rw [Nat.testBit_and,Bool.and_eq_true]
  simpa only [Nat.testBit_zero,decide_eq_true_eq] using e

theorem preceding (hx : positions x ⊆ positions m) (hy : positions y ⊆ positions m)
    (lt : y < x) : y ≤ (x-1) &&& m := by
  induction x using Nat.strong_induction_on generalizing y m with
  | h x ih =>
    have u := units_and (x-1) m
    have f := half_and (x-1) m
    by_cases e : x%2=1
    · rw [show (x-1)/2=x/2 by omega,and_fixed (half_sub hx)] at f
      omega
    · have k := ih (x/2) (by omega) (half_sub hx) (half_sub hy) (by omega)
      rw [show (x-1)/2=x/2-1 by omega] at f
      have := units_le hy
      omega

theorem descent (m : ℕ) (ne : x ≠ 0) : (x-1) &&& m < x :=
  lt_of_le_of_lt Nat.and_le_left (by omega)

def down (m x : ℕ) : List ℕ :=
  if h : x = 0 then [0] else x :: down m ((x-1) &&& m)
termination_by x
decreasing_by exact descent m h

theorem down_spec (hx : positions x ⊆ positions m) :
    (down m x).Nodup ∧ ∀ y, y ∈ down m x ↔ positions y ⊆ positions m ∧ y ≤ x := by
  induction x using Nat.strong_induction_on with
  | h x ih =>
    rw [down]
    split
    · subst x
      simp
      exact hx
    · next ne =>
      have l := descent m ne
      obtain ⟨nd,mem⟩ := ih _ l (and_subset ..)
      rw [List.nodup_cons,mem]
      refine ⟨⟨fun h => (not_le.mpr l) h.2,nd⟩,?_⟩
      intro y
      rw [List.mem_cons,mem]
      constructor
      · rintro (rfl|⟨h,e⟩)
        · exact ⟨hx,le_rfl⟩
        · exact ⟨h,e.trans l.le⟩
      · rintro ⟨h,e⟩
        rcases e.eq_or_lt with rfl|f
        · exact Or.inl rfl
        · exact Or.inr ⟨h,preceding hx h f⟩

def subsets (m : ℕ) := down m m

theorem subsets_spec (m : ℕ) :
    (subsets m).Nodup ∧ ∀ x, x ∈ subsets m ↔ positions x ⊆ positions m := by
  obtain ⟨nd,mem⟩ := down_spec (x:=m) (m:=m) (Subset.refl _)
  refine ⟨nd,fun x => (mem x).trans ?_⟩
  exact ⟨And.left,fun h => ⟨h,mask_le h⟩⟩

theorem rest (hx : positions x ⊆ positions m) :
    positions (m ^^^ x) = positions m \ positions x := by
  ext i
  rw [mem_sdiff,mem_positions,mem_positions,mem_positions,Nat.testBit_xor]
  have h : x.testBit i = true → m.testBit i = true :=
    fun e => mem_positions.mp (hx (mem_positions.mpr e))
  cases a : m.testBit i <;> cases b : x.testBit i <;> simp_all

def choices (m : ℕ) := (subsets m).flatMap fun x =>
  (subsets (m ^^^ x)).map fun y => (x,y)

theorem choices_mem : (x,y) ∈ choices m ↔ positions x ⊆ positions m ∧
    positions y ⊆ positions m ∧ Disjoint (positions x) (positions y) := by
  simp only [choices,List.mem_flatMap,List.mem_map,Prod.mk.injEq,(subsets_spec _).2]
  constructor
  · rintro ⟨_,hx,_,hy,rfl,rfl⟩
    rw [rest hx] at hy
    exact ⟨hx,hy.trans sdiff_subset,disjoint_left.mpr
      (fun _ h k => (mem_sdiff.mp (hy k)).2 h)⟩
  · rintro ⟨hx,hy,d⟩
    refine ⟨x,hx,y,?_,rfl,rfl⟩
    rw [rest hx]
    exact fun i hi => mem_sdiff.mpr ⟨hy hi,fun h => disjoint_left.mp d h hi⟩

theorem choices_once (m : ℕ) : (choices m).Nodup := by
  unfold choices
  rw [List.nodup_flatMap]
  constructor
  · exact fun x _ => (subsets_spec _).1.map (fun _ _ h => (Prod.mk.inj h).2)
  · apply List.Pairwise.imp _ (subsets_spec m).1
    intro x y ne p hp hq
    obtain ⟨_,_,rfl⟩ := List.mem_map.mp hp
    obtain ⟨_,_,e⟩ := List.mem_map.mp hq
    exact ne (Prod.mk.inj e).1.symm

end A397205Lean.Masks
