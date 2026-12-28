import A397205Lean.Groups

/-! Adding 49 inside H. The criterion works for arbitrary sides with no
multiple of 49, without an assumption on the outside prime groups. -/
namespace A397205Lean
open Finset
variable {n x y : ℕ} {s t : Side}

theorem no_multiple_49 (hi : n ≤ 97) (hx : x ∈ box n) (ne : x ≠ 49) : ¬49 ∣ x := by
  obtain ⟨a,b⟩ := mem_box.mp hx
  rintro ⟨k,rfl⟩
  omega

private theorem seven_dvd {z : ℕ} (e : 49*z = x*y) (hy : ¬49 ∣ y) : 7 ∣ x := by
  have pr : Nat.Prime 7 := by decide
  have d : 7 ∣ x*y := ⟨7*z,by rw [← e]; ring⟩
  rcases pr.dvd_mul.mp d with h | ⟨j,rfl⟩
  · exact h
  have f : 7*z = x*j := by
    apply Nat.eq_of_mul_eq_mul_left (by decide : 0 < 7)
    calc
      _ = 49*z := by ring
      _ = _ := e
      _ = _ := by ring
  rcases pr.dvd_mul.mp (show 7 ∣ x*j from ⟨z,f.symm⟩) with h | ⟨k,rfl⟩
  · exact h
  · exact (hy ⟨k,by ring⟩).elim

def Avoid49 (s : Side) : Prop := ∀ x ∈ s, ¬49 ∣ x
def products7 (s t : Side) (z : ℕ) : Prop :=
  ∃ i j, 7*i ∈ s ∧ 7*j ∈ t ∧ z = i*j

theorem collision49 (hs : Avoid49 s) (ht : Avoid49 t) (z : ℕ) :
    (∃ x ∈ s, ∃ y ∈ t, 49*z = x*y) ↔ products7 s t z := by
  constructor
  · rintro ⟨x,a,y,b,e⟩
    obtain ⟨i,rfl⟩ := seven_dvd e (ht y b)
    obtain ⟨j,rfl⟩ := seven_dvd (e.trans (mul_comm _ _)) (hs _ a)
    exact ⟨i,j,a,b,Nat.eq_of_mul_eq_mul_left (by decide : 0 < 49)
      (e.trans (by ring))⟩
  · rintro ⟨i,j,a,b,rfl⟩
    exact ⟨_,a,_,b,by ring⟩

theorem add49_left (h : Valid s t) (hs : Avoid49 s) (ht : Avoid49 t) :
    Valid (insert 49 s) t ↔ ∀ z ∈ t, ¬products7 s t z := by
  constructor
  · intro hv z hz bad
    obtain ⟨x,hx,y,hy,e⟩ := (collision49 hs ht z).mpr bad
    have eq := (hv (mem_insert_self ..) hz (mem_insert_of_mem hx) hy e).1
    exact hs x hx (eq ▸ dvd_refl 49)
  · intro ok x hx y hy u hu v hv e
    rcases mem_insert.mp hx with ex | a
    · subst x
      rcases mem_insert.mp hu with eu | b
      · subst u
        exact ⟨rfl,Nat.eq_of_mul_eq_mul_left (by decide : 0 < 49) e⟩
      · exact (ok y hy ((collision49 hs ht y).mp ⟨u,b,v,hv,e⟩)).elim
    · rcases mem_insert.mp hu with eu | b
      · subst u
        exact (ok v hv ((collision49 hs ht v).mp ⟨x,a,y,hy,e.symm⟩)).elim
      · exact h a hy b hv e

theorem add49_right (h : Valid s t) (hs : Avoid49 s) (ht : Avoid49 t) :
    Valid s (insert 49 t) ↔ ∀ z ∈ s, ¬products7 s t z := by
  have sym (z) : products7 s t z ↔ products7 t s z := by
    constructor <;> rintro ⟨i,j,a,b,rfl⟩ <;> exact ⟨j,i,b,a,mul_comm ..⟩
  simp_rw [sym]
  exact Iff.trans ⟨Valid.swap,Valid.swap⟩ (add49_left h.swap ht hs)

theorem counterexample98 :
    Valid {1} {2,98} ∧ ¬Valid {1,49} {2,98} ∧ ¬products7 {1} {2,98} 2 := by
  refine ⟨?_,?_,?_⟩
  · intro x hx y _ u hu v _ e
    simp only [mem_singleton] at hx hu
    simp_all
  · intro h
    have := (h (x:=49) (by decide) (y:=2) (by decide)
      (u:=1) (by decide) (v:=98) (by decide) rfl).1
    contradiction
  · rintro ⟨i,j,a,_,_⟩
    simp only [mem_singleton] at a
    omega

end A397205Lean

