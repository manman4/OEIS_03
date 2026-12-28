import A397205Lean.Route

namespace A397205Lean.SearchProof
open Finset Slots Masks Profiles EarlySearch Tail Crossing Visit

variable {n len g : ℕ} {A B : Side} {order : ℕ → ℕ} (D : Data n)

theorem small_extension (lo : n < 49) (norm : Normal n D.p A B)
    (cov : seen order len = coreSet n) :
    Extension n len (singles n).card D.rs order A B := by
  obtain ⟨u,v,qs,l,r,_,path,x,y⟩ := plain D lo norm
  simp only [Extension,part,cov,← l,← r]
  exact ⟨_,_,_,_,_,main_profile n u v,path,x,y,.inl rfl⟩

theorem budget {a b x y : ℕ} {o : Option Bool}
    (pos : 0 < a) (pos' : 0 < b)
    (l : a ≤ (use49 o).card + x) (r : b ≤ (other49 o).card + y) :
    ∃ i j, i ≤ x ∧ j ≤ y ∧ (a*b = i*j ∨ a*b = (i+1)*j ∨ a*b = i*(j+1)) := by
  cases o with
  | none =>
    simp [use49,other49] at l r
    exact ⟨a,b,l,r,.inl rfl⟩
  | some c =>
    cases c <;> simp [use49,other49,place] at l r
    · exact ⟨a,b-1,l,by omega,.inr (.inr (by rw [Nat.sub_add_cancel pos']))⟩
    · exact ⟨a-1,b,by omega,r,.inr (.inl (by rw [Nat.sub_add_cancel pos]))⟩

theorem large_extension (lo : 49 ≤ n) (hi : n ≤ 97) (sp : Special n g)
    (norm : Normal n D.p A B) (cov : seen order len = coreSet n)
    {r : Group} (mem : ∀ m ∈ options n g, entry m ∈ r) :
    Extension n len (singles n).card (r::D.rs) order A B := by
  obtain ⟨u,v,s,t,o,qs,q,_,path,x,y⟩ := special D lo hi sp norm
  obtain ⟨extra,eq⟩ := word_extra n u v s t o
  rw [eq] at path
  have full := Full.step (f:=profile (lookup n) s t) (x:=(values s).card)
    (y:=(values t).card) (g:=r) (mem _ q.move) q.clear path
  rw [q.left] at x
  rw [q.right] at y
  unfold zone at x y
  have l := card_union_le (use49 o) (values s ∪ values u)
  have a := card_union_le (values s) (values u)
  have k := card_union_le (other49 o) (values t ∪ values v)
  have b := card_union_le (values t) (values v)
  obtain ⟨i,j,h,e,z⟩ := budget (o:=o)
    (x:=(values u).card + (left qs + (values s).card))
    (y:=(values v).card + (right qs + (values t).card))
    (card_pos.mpr ⟨D.p,norm.1.2.1⟩ : 0 < A.card)
    (card_pos.mpr ⟨D.p,norm.1.2.2⟩ : 0 < B.card) (by omega) (by omega)
  simp only [Extension,part,cov,← q.coreL,← q.coreR]
  exact ⟨_,_,_,i,j,main_profile n u v,full,h,e,z.imp_right (fun w => ⟨lo,w⟩)⟩

end A397205Lean.SearchProof
