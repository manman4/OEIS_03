import A390791Lean.Symmetry
import Mathlib.Tactic.Ring

/-! Two-column transfer, as both a column action and its dual row action. -/
namespace A390791
def T (v : Vec) : Vec :=
  let (a,b,c,d,e) := v
  (4*a+6*b+6*c+2*d+4*e,6*a+4*b+2*c+6*d+4*e,3*a+5*b+5*c+2*d+3*e,
   5*a+3*b+2*c+5*d+3*e,4*a+4*b+3*c+3*d+4*e)

def rowT (v : Vec) : Vec :=
  let (a,b,c,d,e) := v
  (4*a+6*b+3*c+5*d+4*e,6*a+4*b+5*c+3*d+4*e,6*a+2*b+5*c+2*d+3*e,
   2*a+6*b+2*c+5*d+3*e,4*a+4*b+3*c+3*d+4*e)

def dot (v w : Vec) : ℤ :=
  v.1*w.1 + v.2.1*w.2.1 + v.2.2.1*w.2.2.1 + v.2.2.2.1*w.2.2.2.1 + v.2.2.2.2*w.2.2.2.2

theorem product_PQ (v : Vec) : P (Q v) = T v := by
  obtain ⟨a,b,c,d,e⟩ := v
  simp [P,Q,T]; omega

theorem dual (v w : Vec) : dot v (T w) = dot (rowT v) w := by
  simp only [dot,T,rowT]
  ring

theorem double_step (v : Vec) :
    advance (advance (evenW v)) = evenW (T v) := by
  rw [advance_even, advance_odd, product_PQ]

/-- The first row of the k-th power of the two-column transfer. -/
def dist : ℕ → Vec
  | 0 => (1,0,0,0,0)
  | k+1 => rowT (dist k)
end A390791
