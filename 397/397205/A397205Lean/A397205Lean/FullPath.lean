import A397205Lean.Projection

/-! A path retains the exact flags, with any additional restrictions
imposed by the mixed ratios and the placement of 49. The projected rows
use only the entry's low flags and omit those extra restrictions. -/
namespace A397205Lean.Profiles
open Masks

def Sub (d e : ℕ) := ∀ i, d.testBit i = true → e.testBit i = true

theorem sub_self (d : ℕ) : Sub d d := fun _ h => h

theorem sub_union (d e : ℕ) : Sub d (d ||| e) := by
  intro i hi
  rw [Nat.testBit_or,Bool.or_eq_true]
  exact .inl hi

theorem sub_next {d e : ℕ} (h : Sub d e) (f extra : ℕ) :
    Sub (d ||| f) ((e ||| f) ||| extra) := by
  intro i hi
  simp only [Nat.testBit_or,Bool.or_eq_true] at hi ⊢
  exact .inl (hi.imp_left (h i))

theorem sub_pass {d e f : ℕ} (sub : Sub d e) (pass : f &&& e = 0) : f &&& d = 0 := by
  apply Nat.eq_of_testBit_eq
  intro i
  have g := congrArg (fun x : ℕ => x.testBit i) pass
  change (f &&& e).testBit i = (0 : ℕ).testBit i at g
  rw [Nat.testBit_and,Nat.zero_testBit] at g ⊢
  by_cases b : d.testBit i = true
  · rw [sub i b,Bool.and_true] at g
    simp [g]
  · simp [b]

inductive Full (len : ℕ) : List Group → ℕ → ℕ → ℕ → Prop
  | single {d i j} (h : base len d i j) : Full len [] d i j
  | step {g gs d f x y i j extra}
      (mem : (⟨low f,x,y⟩ : Entry) ∈ g)
      (pass : f &&& d = 0)
      (tail : Full len gs ((d ||| forbid f) ||| extra) i j) :
      Full len (g::gs) d (i+x) (j+y)

variable {len i j d e f extra : ℕ} {gs : List Group}

theorem project_path (path : Full len gs e i j) (sub : Sub d e) :
    reachable forbid len gs (low d) i j := by
  induction path generalizing d with
  | single h => exact h
  | @step g gs w f x y i j extra mem pass tail ih =>
    change extend forbid g (reachable forbid len gs) (low d) (i+x) (j+y)
    refine ⟨_,mem,?_,i,j,?_,rfl,rfl⟩
    · exact (Nat.and_comm ..).trans (Slots.project_pass (sub_pass sub pass)).2
    · change reachable forbid len gs (low d ||| forbid (low f)) i j
      rw [low_forbid,← low_or]
      exact ih (sub_next sub _ extra)

theorem table_dominates (ord : ∀ g ∈ gs, g.Pairwise desc)
    (path : Full len gs e i j) (sub : Sub d e) :
    1 ≤ i ∧ i ≤ last len gs ∧
    ∃ t : ℕ, table forbid len gs (low d) i = ↑t ∧ j ≤ t ∧ t ≤ last len gs := by
  have reach := project_path path sub
  have range := in_range reach
  obtain ⟨_,real,best⟩ := table_exact forbid len ord (low d) i
  have lower := best _ reach
  let t := (table forbid len gs (low d) i).toNat
  have te : table forbid len gs (low d) i = ↑t := by unfold t; omega
  exact ⟨range.1,range.2.1,t,te,by omega,(in_range (real t te)).2.2.2⟩

theorem fixed_candidate (ord : ∀ g ∈ gs, g.Pairwise desc)
    (pass : f &&& e = 0) (path : Full len gs ((e ||| forbid f) ||| extra) i j)
    (sub : Sub d e) :
    f &&& low d = 0 ∧ 1 ≤ i ∧ i ≤ last len gs ∧
    ∃ t : ℕ, table forbid len gs (low d ||| low (forbid f)) i = ↑t ∧
      j ≤ t ∧ t ≤ last len gs := by
  rw [← low_or]
  exact ⟨(Slots.project_pass (sub_pass sub pass)).1,
    table_dominates ord path (sub_next sub _ extra)⟩

end A397205Lean.Profiles
