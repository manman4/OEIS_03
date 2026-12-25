import Mathlib.Data.Fintype.Pi
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Fin.Tuple.Basic

/-! Edge-subset definition of Hamiltonian paths on the cylinder.
Columns are numbered from right to left, starting at zero. -/
namespace A390791
abbrev Mask := Bool × Bool × Bool × Bool
def empty : Mask := (false,false,false,false)
def src : Mask := (true,false,false,false)
def dst : Mask := (false,false,true,false)

def meet (a b : Mask) : Mask :=
  (a.1 && b.1, a.2.1 && b.2.1, a.2.2.1 && b.2.2.1, a.2.2.2 && b.2.2.2)

@[simp] theorem meet_empty (x : Mask) : meet x empty = empty := by simp [meet, empty]
@[simp] theorem empty_meet (x : Mask) : meet empty x = empty := by simp [meet, empty]

/-- The first mask selects edges 12,23,34,41. The second selects the
four horizontal links to the right. At index zero that mask is a fixed
boundary tag, so there is exactly one representation per edge set. -/
abbrev Column := Mask × Mask
abbrev Drawing (m : ℕ) := Fin m → Column
abbrev Paint (m : ℕ) := Fin m → Mask
variable {m : ℕ}

def headD {α : Type} (a : α) : {n : ℕ} → (Fin n → α) → α
  | 0, _ => a
  | _+1, f => f 0

def prev {α : Type} (a : α) (f : Fin m → α) (i : Fin m) :=
  if h : i.val+1 < m then f ⟨i.val+1,h⟩ else a

def top (d : Drawing m) : Mask := headD (empty,src) d |>.2
def inside (d : Drawing m) (i : Fin m) : Mask := (prev (empty,empty) d i).2
def right (d : Drawing m) (i : Fin m) : Mask := if i.val = 0 then empty else (d i).2

/-- All four vertex degrees, including exactly the supplied horizontal links. -/
def degrees (l b u : Mask) : ℕ × ℕ × ℕ × ℕ :=
  let (a,c,e,g) := b
  (l.1.toNat + g.toNat + a.toNat + u.1.toNat,
   l.2.1.toNat + a.toNat + c.toNat + u.2.1.toNat,
   l.2.2.1.toNat + c.toNat + e.toNat + u.2.2.1.toNat,
   l.2.2.2.toNat + e.toNat + g.toNat + u.2.2.2.toNat)

/-- Membership is constant along every selected cycle edge. -/
def flat (b z : Mask) : Bool :=
  (!b.1 || z.1 == z.2.1) && (!b.2.1 || z.2.1 == z.2.2.1) &&
  (!b.2.2.1 || z.2.2.1 == z.2.2.2) && (!b.2.2.2 || z.2.2.2 == z.1)

/-- No selected edge crosses this vertex cut, and the start lies outside. -/
def Cut (d : Drawing m) (c : Paint m) : Prop :=
  ∀ i, flat (d i).1 (c i) = true ∧
    meet (c i) (inside d i) = meet (prev empty c i) (inside d i) ∧
    (i.val+1 = m → (c i).1 = false)

/-- Connected spanning edge sets, degree one at the two specified corners
and two elsewhere. A nonempty cut avoiding the start would disconnect it. -/
def Hamiltonian (d : Drawing m) : Prop :=
  top d = dst ∧
  (∀ i, degrees (inside d i) (d i).1 (right d i) =
    (if i.val+1 = m then 1 else 2, 2, if i.val = 0 then 1 else 2, 2)) ∧
  ∀ c, Cut d c → ∀ i, c i = empty

open scoped Classical in
noncomputable def a (n : ℕ) : ℕ :=
  Fintype.card {d : Drawing (2*n+2) // Hamiltonian d}
end A390791
