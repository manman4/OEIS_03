import A390791Lean.Hamiltonian
/-! Adding a column on the right and restricting a cut to the boundary links. -/
namespace A390791
variable {m : ℕ} {α : Type}
def push (x : α) (d : Fin m → α) : Fin (m+1) → α :=
  Fin.cons (α := fun _ => α) x d
@[simp] theorem push_zero (x : α) (d : Fin m → α) : push x d 0 = x :=
  Fin.cons_zero _ _
@[simp] theorem push_succ (x : α) (d : Fin m → α) (i : Fin m) :
    push x d i.succ = d i := Fin.cons_succ _ _ _
@[simp] theorem prev_push (a x : α) (d : Fin m → α) (i : Fin m) :
    prev a (push x d) i.succ = prev a d i := by
  unfold prev
  by_cases h : i.val+1 < m
  · rw [dif_pos h, dif_pos (show i.succ.val+1 < m+1 by simpa using h)]
    exact push_succ x d ⟨_,h⟩
  · rw [dif_neg h, dif_neg (show ¬ i.succ.val+1 < m+1 by simpa using h)]
@[simp] theorem prev_zero (a x : α) (d : Fin m → α) :
    prev a (push x d) 0 = headD a d := by
  cases m with
  | zero => simp [prev,headD]
  | succ n =>
    rw [prev, dif_pos (by simp)]
    exact push_succ x d 0

def boundary (d : Drawing m) (c : Paint m) := meet (headD empty c) (top d)
def Mark (d : Drawing m) (p : Mask) : Prop :=
  ∃ c, Closed d c ∧ NonemptyPaint c ∧ boundary d c = p

@[simp] theorem top_push (d : Drawing m) (b u : Mask) : top (push (b,u) d) = u := by
  simp [top, headD]
@[simp] theorem boundary_push (d : Drawing m) (c : Paint m) (b u z : Mask) :
    boundary (push (b,u) d) (push z c) = meet z u := by
  simp [boundary, headD]

theorem valid_push (d : Drawing m) (b u : Mask) :
    Valid (push (b,u) d) ↔ Valid d ∧ degrees (top d) b u = (2,2,2,2) := by
  simp only [Valid, Fin.forall_fin_succ, incoming, prev_zero, push_zero, push_succ, prev_push, top]
  exact and_comm

theorem closed_push (d : Drawing m) (c : Paint m) (b u z : Mask) :
    Closed (push (b,u) d) (push z c) ↔
      Closed d c ∧ flat b z = true ∧ meet z (top d) = boundary d c := by
  simp only [Closed, Fin.forall_fin_succ, incoming, prev_zero, push_zero, push_succ,
    prev_push, boundary, top]
  exact and_comm

theorem paint_push (c : Paint m) (z : Mask) :
    NonemptyPaint (push z c) ↔ z ≠ empty ∨ NonemptyPaint c := by
  simp [NonemptyPaint,Fin.exists_fin_succ]

def blank (m : ℕ) : Paint m := fun _ => empty
@[simp] theorem closed_blank (d : Drawing m) : Closed d (blank m) := by
  intro i
  have h : prev empty (blank m) i = empty := by simp [prev,blank]
  rw [h]
  simp [flat,blank,empty,meet]
@[simp] theorem boundary_blank (d : Drawing m) : boundary d (blank m) = empty := by
  have h : headD empty (blank m) = empty := by cases m <;> rfl
  rw [boundary, h, empty_meet]
end A390791
