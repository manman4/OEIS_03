import A397205Lean.VisitBits
import A397205Lean.Inside49

/-! Contributions to a directional profile from pairs with endpoints
in different blocks. The block listed first need not be the larger one. -/
namespace A397205Lean.Crossing
open Finset Slots Masks

abbrev Dir := ℕ → ℕ → Lane
def st : Dir := fun x y => direction x y true
def ts : Dir := fun x y => direction x y false
def Across (s u : Side) (dir : Dir) (a : Lane) (z : Pair) :=
  ∃ x ∈ s, ∃ y ∈ u, a = dir x y ∧ label x y = z
def Mix (s t u v : Side) (a : Lane) (z : Pair) :=
  Across s u (fun _ _ => .ss) a z ∨ Across t v (fun _ _ => .tt) a z ∨
  Across s v st a z ∨ Across t u ts a z
def Direct (s u : Side) (z : Pair) :=
  ∃ x ∈ s, ∃ y ∈ u, y < x ∧ reduced x y = z

variable {s t u v : Side} {z : Pair} {n x y : ℕ} {a : Lane}

theorem unequal (m : z ∈ entries n) (eq : label x y = z) : x ≠ y := by
  intro e
  subst y
  have f : field (lookup n x x) (rank n z) .ss := first_bit.mpr ⟨eq.symm ▸ m,by rw [eq]⟩
  simp [diagonal,field] at f

theorem across_iff {d : Dir} {l r : Lane} (m : z ∈ entries n)
    (up : ∀ x y, y < x → d x y = l) (down : ∀ x y, x < y → d x y = r) :
    Across s u d a z ↔ (a=l ∧ Direct s u z) ∨ (a=r ∧ Direct u s z) := by
  constructor
  · rintro ⟨x,hx,y,hy,rfl,eq⟩
    rcases lt_or_gt_of_ne (unequal m eq) with h|h
    · rw [sym_label,high_first h.le] at eq
      exact .inr ⟨down _ _ h,y,hy,x,hx,h,eq⟩
    · rw [high_first h.le] at eq
      exact .inl ⟨up _ _ h,x,hx,y,hy,h,eq⟩
  · rintro (⟨rfl,x,hx,y,hy,lt,eq⟩|⟨rfl,y,hy,x,hx,lt,eq⟩)
    · exact ⟨x,hx,y,hy,(up _ _ lt).symm,(high_first lt.le).trans eq⟩
    · exact ⟨x,hx,y,hy,(down _ _ lt).symm,by rw [sym_label,high_first lt.le,eq]⟩

theorem mix_cases (m : z ∈ entries n) :
    Mix s t u v a z ↔
      (a=.ss ∧ (Direct s u z ∨ Direct u s z)) ∨
      (a=.tt ∧ (Direct t v z ∨ Direct v t z)) ∨
      (a=.st ∧ (Direct s v z ∨ Direct u t z)) ∨
      (a=.ts ∧ (Direct t u z ∨ Direct v s z)) := by
  rw [Mix,across_iff (l:=.ss) (r:=.ss) m (fun _ _ _ => rfl) (fun _ _ _ => rfl),
    across_iff (l:=.tt) (r:=.tt) m (fun _ _ _ => rfl) (fun _ _ _ => rfl),
    across_iff (d:=st) (l:=.st) (r:=.ts) m (fun _ _ h => by simp [st,direction,h])
      (fun _ _ h => by simp [st,direction,not_lt.mpr h.le]),
    across_iff (d:=ts) (l:=.ts) (r:=.st) m (fun _ _ h => by simp [ts,direction,h])
      (fun _ _ h => by simp [ts,direction,not_lt.mpr h.le])]
  cases a <;> simp [or_comm]

end A397205Lean.Crossing
