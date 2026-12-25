import A390791Lean.Transitions
/-! Class weights pulled back to individual states. Reflection exchanges rows 2 and 4.
The zero weights on the other parity are part of the transfer identities. -/
namespace A390791
open State
abbrev Vec := ℤ × ℤ × ℤ × ℤ × ℤ
abbrev Weight := State → ℤ

def evenW (v : Vec) : Weight
  | A1 => v.1
  | A3 => v.2.1
  | B12 | B14 => v.2.2.1
  | B32 | B34 => v.2.2.2.1
  | B24 | B42 => v.2.2.2.2
  | _ => 0

def oddW (v : Vec) : Weight
  | A2 | A4 => v.1
  | B13 => v.2.1
  | B31 => v.2.2.1
  | B21 | B41 => v.2.2.2.1
  | B23 | B43 => v.2.2.2.2
  | _ => 0

def value (f : Weight) : Option State → ℤ
  | none => 0
  | some s => f s

def advance (f : Weight) (s : State) : ℤ :=
  ∑ b : Mask, value f (step s b)

/-- Matrices acting on columns of terminal weights. -/
def P (v : Vec) : Vec :=
  let (a,b,c,d,e) := v
  (2*a+b+2*d,2*a+c+2*e,2*a+b+d,2*a+c+e,2*a+d+e)

def Q (v : Vec) : Vec :=
  let (a,b,c,d,e) := v
  (a+b+c+d+e,2*b+2*c,2*a+2*d,a+b+c+e,a+b+d+e)

/-- Evaluate the mask sum before simplifying the linear forms. -/
private def expanded (f : Weight) : Weight
  | A1 => ((((0 + f A4) + (0 + 0)) + ((0 + f B21) + (0 + 0))) + (((f A2 + f B13) + (f B41 + 0)) + ((0 + 0) + (0 + 0))))
  | B12 => ((((0 + 0) + (0 + f A4)) + ((0 + 0) + (0 + f B21))) + (((0 + 0) + (f A2 + f B13)) + ((0 + 0) + (0 + 0))))
  | B13 => ((((0 + 0) + (0 + 0)) + ((0 + f A3) + (0 + 0))) + (((0 + 0) + (f A3 + f B12)) + ((0 + f B14) + (0 + 0))))
  | B14 => ((((0 + 0) + (0 + 0)) + ((0 + f A4) + (0 + 0))) + (((0 + 0) + (0 + 0)) + ((f A2 + f B13) + (f B41 + 0))))
  | A2 => ((((0 + 0) + (0 + 0)) + ((f A3 + f B12) + (0 + 0))) + (((f A1 + 0) + (f B32 + 0)) + ((f B24 + 0) + (0 + 0))))
  | B21 => ((((0 + 0) + (0 + 0)) + ((0 + 0) + (f A3 + f B12))) + (((0 + 0) + (f A1 + 0)) + ((0 + 0) + (f B24 + 0))))
  | B23 => ((((0 + 0) + (0 + 0)) + ((0 + f A3) + (0 + 0))) + (((0 + f A1) + (0 + f B32)) + ((0 + f B24) + (0 + 0))))
  | B24 => ((((0 + 0) + (0 + 0)) + ((0 + f A4) + (0 + 0))) + (((0 + 0) + (f A4 + 0)) + ((0 + f B23) + (f B21 + 0))))
  | A3 => ((((0 + 0) + (f A4 + 0)) + ((f A2 + f B43) + (f B31 + 0))) + (((0 + 0) + (f B23 + 0)) + ((0 + 0) + (0 + 0))))
  | B31 => ((((0 + 0) + (0 + 0)) + ((0 + f A1) + (0 + f B32))) + (((0 + 0) + (f A1 + 0)) + ((0 + 0) + (f B34 + 0))))
  | B32 => ((((0 + 0) + (0 + f A4)) + ((0 + f A2) + (0 + f B31))) + (((0 + 0) + (0 + f B23)) + ((0 + 0) + (0 + 0))))
  | B34 => ((((0 + 0) + (0 + 0)) + ((0 + 0) + (0 + 0))) + (((0 + 0) + (f A4 + 0)) + ((f A2 + f B43) + (f B31 + 0))))
  | A4 => ((((0 + f A1) + (f A3 + f B42)) + ((0 + f B34) + (0 + 0))) + (((0 + 0) + (f B14 + 0)) + ((0 + 0) + (0 + 0))))
  | B41 => ((((0 + 0) + (0 + 0)) + ((0 + f A1) + (f A3 + f B42))) + (((0 + 0) + (0 + 0)) + ((0 + 0) + (f B14 + 0))))
  | B42 => ((((0 + 0) + (0 + 0)) + ((0 + f A2) + (0 + f B41))) + (((0 + 0) + (f A2 + f B43)) + ((0 + 0) + (0 + 0))))
  | B43 => ((((0 + 0) + (0 + 0)) + ((0 + 0) + (0 + 0))) + (((0 + f A1) + (f A3 + f B42)) + ((0 + f B34) + (0 + 0))))

private theorem expand (f : Weight) (s : State) : advance f s = expanded f s := by
  simp only [advance, Mask, Fintype.sum_prod_type, Fintype.sum_bool]
  cases s <;> rfl

theorem advance_odd (v : Vec) : advance (oddW v) = evenW (P v) := by
  obtain ⟨a,b,c,d,e⟩ := v
  funext s
  rw [expand]
  cases s <;> simp [expanded,evenW,oddW,P] <;> omega

theorem advance_even (v : Vec) : advance (evenW v) = oddW (Q v) := by
  obtain ⟨a,b,c,d,e⟩ := v
  funext s
  rw [expand]
  cases s <;> simp [expanded,evenW,oddW,Q] <;> omega
end A390791
