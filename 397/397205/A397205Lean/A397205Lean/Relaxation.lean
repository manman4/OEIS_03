import A397205Lean.Index
import A397205Lean.Candidates
import Mathlib.Data.Finset.Lattice.Fold

/-! Bounds after the reachable rows have been constructed. A row contains
the attainable size pairs retained by the relaxation. Missing entries
(the negative sentinel in C++) are omitted. -/
namespace A397205Lean.Relaxation
open Finset
abbrev Row := Finset (ℕ × ℕ)

def score (n x y : ℕ) := x*y + if 49 ≤ n then max x y else 0

def terminal (n : ℕ) (row : Row) (a b : ℕ) :=
  row.sup fun ij => score n (a+ij.1) (b+ij.2)

def fill (n : ℕ) (row : Row) : ℕ → ℕ → ℕ → ℕ
  | 0, a,b => terminal n row a b
  | r+1, a,b => max (fill n row r (a+1) b) (fill n row r a (b+1))

variable {n a b x y i j k r : ℕ} {row : Row}

theorem score_mono (n : ℕ) (hx : x ≤ a) (hy : y ≤ b) :
    score n x y ≤ score n a b := by
  apply Nat.add_le_add (Nat.mul_le_mul hx hy)
  split
  · exact max_le_max hx hy
  · exact le_rfl

theorem score_covers {v : ℕ}
    (h : v=x*y ∨ (49 ≤ n ∧ (v=(x+1)*y ∨ v=x*(y+1)))) :
    v ≤ score n x y := by
  unfold score
  rcases h with rfl | ⟨e,rfl|rfl⟩
  · omega
  · rw [if_pos e,add_mul,one_mul]; omega
  · rw [if_pos e,mul_add,mul_one]; omega

theorem terminal_covers {v : ℕ} (p : (i,j) ∈ row) (hx : x ≤ a+i) (hy : y ≤ b+j)
    (h : v=x*y ∨ (49 ≤ n ∧ (v=(x+1)*y ∨ v=x*(y+1)))) :
    v ≤ terminal n row a b :=
  Finset.le_sup_of_le (f:=fun ij : ℕ × ℕ => score n (a+ij.1) (b+ij.2)) p
    ((score_covers h).trans (score_mono n hx hy))

theorem filled_covers (n : ℕ) (row : Row) {u v : ℕ} (e : u+v ≤ r) :
    terminal n row (a+u) (b+v) ≤ fill n row r a b := by
  induction r generalizing a b u v with
  | zero =>
    simp [show u=0 by omega,show v=0 by omega,fill]
  | succ r ih =>
    rw [fill]
    cases u with
    | succ u =>
      apply le_trans _ (le_max_left ..)
      rw [show a+u.succ = a+1+u by omega]
      exact ih (by omega)
    | zero =>
      cases v with
      | succ v =>
        apply le_trans _ (le_max_right ..)
        rw [show b+v.succ = b+1+v by omega]
        exact ih (by omega)
      | zero =>
        apply le_trans _ (le_max_left ..)
        refine le_trans ?_ (ih (u:=0) (v:=0) (by omega))
        apply Finset.sup_le_iff.mpr
        intro z hz
        exact Finset.le_sup_of_le hz (score_mono n (by omega) (by omega))

theorem fill_realized (n : ℕ) (row : Row) (r a b : ℕ) :
    ∃ u v, u+v=r ∧ fill n row r a b = terminal n row (a+u) (b+v) := by
  induction r generalizing a b with
  | zero => exact ⟨0,0,rfl,rfl⟩
  | succ r ih =>
    rw [fill]
    rcases le_total (fill n row r (a+1) b) (fill n row r a (b+1)) with h|h
    · obtain ⟨u,v,e,k⟩ := ih a (b+1)
      exact ⟨u,v+1,by omega,by rw [max_eq_right h,k,show b+1+v=b+(v+1) by omega]⟩
    · obtain ⟨u,v,e,k⟩ := ih (a+1) b
      exact ⟨u+1,v,by omega,by rw [max_eq_left h,k,show a+1+u=a+(u+1) by omega]⟩

theorem table_order (h : a+b < k) :
    (a+1)+b ≤ k ∧ a+(b+1) ≤ k ∧ k-(a+b) = (k-((a+1)+b))+1 ∧
    k-(a+b) = (k-(a+(b+1)))+1 ∧ a < a+1 ∧ b < b+1 := by omega

theorem visit_bound {core skipped u v value : ℕ}
    (slots : a+b+u+v+skipped ≤ core) (p : (i,j) ∈ row)
    (hx : x ≤ a+u+i) (hy : y ≤ b+v+j)
    (h : value=x*y ∨ (49 ≤ n ∧ (value=(x+1)*y ∨ value=x*(y+1)))) :
    value ≤ fill n row (core-skipped-(a+b)) a b :=
  (terminal_covers p hx hy h).trans (filled_covers n row (by omega))

def bestLeft (row : Row) (a b : ℕ) :=
  row.sup fun ij => (a+ij.1+1)*(b+ij.2)
def bestRight (row : Row) (a b : ℕ) :=
  row.sup fun ij => (a+ij.1)*(b+ij.2+1)
def bestOmit (row : Row) (a b : ℕ) :=
  row.sup fun ij => (a+ij.1)*(b+ij.2)

theorem placement_bounds (p : (i,j) ∈ row) (hx : x ≤ a+i) (hy : y ≤ b+j) :
    (x+1)*y ≤ bestLeft row a b ∧ x*(y+1) ≤ bestRight row a b ∧
    x*y ≤ bestOmit row a b := by
  unfold bestLeft bestRight bestOmit
  exact ⟨Finset.le_sup_of_le p (Nat.mul_le_mul (Nat.succ_le_succ hx) hy),
    Finset.le_sup_of_le p (Nat.mul_le_mul hx (Nat.succ_le_succ hy)),
    Finset.le_sup_of_le p (Nat.mul_le_mul hx hy)⟩

theorem top_covers_omit (row : Row) (a b : ℕ) :
    bestOmit row a b ≤ max (bestLeft row a b) (bestRight row a b) := by
  apply Finset.sup_le_iff.mpr
  rintro ⟨i,j⟩ h
  have e := placement_bounds (a:=a) (b:=b) h le_rfl le_rfl
  exact omit_le_top e.1 e.2.1

end A397205Lean.Relaxation

