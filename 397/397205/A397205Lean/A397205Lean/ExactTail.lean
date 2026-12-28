import A397205Lean.Schedule

/-! Exact suffix representatives measured using cardinalities of the
unions. There is no feasibility or optimality hypothesis on the output. -/
namespace A397205Lean.Tail
open Masks

variable {w n d p : ℕ} {ps xs : List ℕ} {gs : Groups} {ms : Path}

def Possible (n d p : ℕ) (xs : List ℕ) (gs : Groups) (ms : Path) :=
  Shape (endings p xs) gs ms ∧ Real n d ms

theorem exact_iff (hi : n ≤ 97) (ord : Order n ps gs)
    (e : scan w = p::xs) (h : values w = singles n) :
    Legal (endings p xs) gs d ms ↔ Possible n d p xs gs ms := by
  have z : ∀ v ∈ endings p xs, v.flags = 0 := by
    intro v hv
    obtain ⟨i,_,rfl⟩ := endings_mem.mp hv
    rfl
  rw [legal_iff z,Possible]
  exact and_congr_right fun shape => (actual hi (ready hi ord e h shape)).symm

theorem returned (hi : n ≤ 97) (ord : Order n ps gs)
    (e : scan w = p::xs) (h : values w = singles n)
    (mem : ms ∈ run (endings p xs) gs d) :
    Possible n d p xs gs ms ∧ (collect Move.s ms).card = left ms ∧
      (collect Move.t ms).card = right ms := by
  have ok := (exact_iff hi ord e h).mp (sound mem)
  exact ⟨ok,totals (ready hi ord e h ok.1)⟩

theorem complete (hi : n ≤ 97) (ord : Order n ps gs)
    (e : scan w = p::xs) (h : values w = singles n)
    (ok : Possible n d p xs gs ms) :
    ∃ qs ∈ run (endings p xs) gs d, Possible n d p xs gs qs ∧
      (collect Move.s ms).card ≤ (collect Move.s qs).card ∧
      (collect Move.t ms).card ≤ (collect Move.t qs).card := by
  obtain ⟨qs,hq,a,b⟩ := covers ((exact_iff hi ord e h).mpr ok)
  obtain ⟨good,i,j⟩ := returned hi ord e h hq
  obtain ⟨u,v⟩ := totals (ready hi ord e h ok.1)
  exact ⟨qs,hq,good,by rwa [u,i],by rwa [v,j]⟩

theorem fixed_prefix (hi : n ≤ 97) (ord : Order n ps gs)
    (e : scan w = p::xs) (h : values w = singles n) (a b best : ℕ) :
    (∀ qs ∈ run (endings p xs) gs d, (a+left qs)*(b+right qs) ≤ best) ↔
    ∀ qs, Possible n d p xs gs qs →
      (a+(collect Move.s qs).card)*(b+(collect Move.t qs).card) ≤ best := by
  rw [max_iff]
  apply forall_congr'
  intro qs
  rw [exact_iff hi ord e h]
  apply forall_congr'
  intro pos
  obtain ⟨i,j⟩ := totals (ready hi ord e h pos.1)
  rw [i,j]

end A397205Lean.Tail
