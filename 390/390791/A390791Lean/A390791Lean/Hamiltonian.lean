import A390791Lean.Definitions
/-! Padding the two endpoints by one mandatory link each. -/
namespace A390791
variable {m : ℕ}
def incoming (d : Drawing m) (i : Fin m) := (prev (empty,src) d i).2

def Valid (d : Drawing m) : Prop :=
  ∀ i, degrees (incoming d i) (d i).1 (d i).2 = (2,2,2,2)

def Closed (d : Drawing m) (c : Paint m) : Prop :=
  ∀ i, flat (d i).1 (c i) = true ∧
    meet (c i) (incoming d i) = meet (prev empty c i) (incoming d i)

def NonemptyPaint (c : Paint m) : Prop := ∃ i, c i ≠ empty

theorem cut_iff (d : Drawing m) (c : Paint m) : Cut d c ↔ Closed d c := by
  unfold Cut Closed
  apply forall_congr'
  intro i
  by_cases h : i.val+1 < m
  · have ne : i.val+1 ≠ m := by omega
    simp [inside, incoming, prev, h, ne]
  · have he : i.val+1 = m := by omega
    simp [inside, incoming, prev, he, meet, src, empty]

theorem degree_iff (d : Drawing m) (ht : top d = dst) (i : Fin m) :
    degrees (inside d i) (d i).1 (right d i) =
      (if i.val+1 = m then 1 else 2, 2, if i.val = 0 then 1 else 2, 2) ↔
    degrees (incoming d i) (d i).1 (d i).2 = (2,2,2,2) := by
  have endpt : i.val = 0 → (d i).2 = dst := by
    intro h
    cases m with
    | zero => exact Fin.elim0 i
    | succ m =>
      have hi : i = 0 := Fin.ext h
      rw [hi]
      exact ht
  by_cases h : i.val+1 < m
  · have ne : i.val+1 ≠ m := by omega
    by_cases k : i.val = 0
    · simp only [inside, right, incoming, prev, dif_pos h, if_neg ne, if_pos k, endpt k]
      simp [degrees, dst, empty]
    · simp [inside, right, incoming, prev, h, ne, k]
  · have he : i.val+1 = m := by omega
    by_cases k : i.val = 0
    · simp only [inside, right, incoming, prev, dif_neg h, if_pos he, if_pos k, endpt k]
      simp [degrees, src, dst, empty]; omega
    · simp only [inside, right, incoming, prev, dif_neg h, if_pos he, if_neg k]
      simp [degrees, src, empty]; omega

theorem padding (d : Drawing m) : Hamiltonian d ↔
    top d = dst ∧ Valid d ∧ ¬ ∃ c, Closed d c ∧ NonemptyPaint c := by
  unfold Hamiltonian Valid NonemptyPaint
  apply and_congr_right
  intro ht
  simp only [degree_iff d ht, cut_iff, not_exists, not_and, not_not]
end A390791
