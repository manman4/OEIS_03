import A397205Lean.ExactTail

/-! Only membership matters for the returned size bounds. The lists can
be sorted differently without changing which assignments are represented. -/
namespace A397205Lean.Tail
open Masks Slots Finset

def makeMove (n s t : ℕ) : Move :=
  ⟨values s, values t, profile (lookup n) s t⟩

noncomputable def options (n w : ℕ) : List Move := by
  classical
  exact ((choices w).filter fun pair => decide (check pair.1 pair.2)).map
    (fun pair => makeMove n pair.1 pair.2)

variable {n p w : ℕ} {m : Move}

theorem generated :
    m ∈ options n w ↔ ∃ s t, accepted w s t ∧ makeMove n s t = m := by
  classical
  rw [options,List.mem_map]
  constructor
  · rintro ⟨⟨s,t⟩,hit,eq⟩
    obtain ⟨a,b⟩ := List.mem_filter.mp hit
    exact ⟨s,t,⟨a,of_decide_eq_true b⟩,eq⟩
  · rintro ⟨s,t,⟨a,b⟩,eq⟩
    exact ⟨(s,t),List.mem_filter.mpr ⟨a,decide_eq_true b⟩,eq⟩

theorem options_row (hp : p ∈ primes n) (out : Outer n p) (ord : Ordinary n p w) :
    RowFor n p (options n w) := by
  refine ⟨hp,out,?_⟩
  intro v hv
  obtain ⟨s,t,h,rfl⟩ := generated.mp hv
  obtain ⟨l,r,d,valid⟩ := accepted_iff.mp h
  have fact (x) (hx : x ∈ values w) := out.coefficients.mpr ((ord x).mp hx)
  have sub : values w ⊆ box n := fun _ hx => (fact _ hx).1
  exact ⟨⟨⟨l.trans sub,r.trans sub,valid⟩,d,s,t,rfl,rfl,rfl⟩,
    fun _ hx => (fact _ (union_subset l r hx)).2⟩

theorem options_cover {s t : Side} (l : s ⊆ values w) (r : t ⊆ values w)
    (d : Disjoint s t) (v : Valid s t) (n : ℕ) :
    ∃ m ∈ options n w, m.s = s ∧ m.t = t := by
  obtain ⟨x,y,acc,a,b⟩ := accepts_all l r d v
  exact ⟨_,generated.mpr ⟨x,y,acc,rfl⟩,a,b⟩

theorem empty_move (n w : ℕ) : makeMove n 0 0 ∈ options n w :=
  generated.mpr ⟨0,0,empty_accepted w,rfl⟩

end A397205Lean.Tail
