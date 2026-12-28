import A397205Lean.FinishMove

namespace A397205Lean.Tail
open Finset Masks

def Ready (n : ℕ) (ms : Path) :=
  (∀ v ∈ ms, Feasible n v.s v.t) ∧ ms.Pairwise (Test n)

def Real (n d : ℕ) (ms : Path) :=
  Feasible n (collect Move.s ms) (collect Move.t ms) ∧ Pass d ms

variable {n d p w : ℕ} {xs : List ℕ} {ms : Path} {gs : Groups} {m : Move}

private theorem map_pairs {P Q R : Move → Move → Prop} (a : ms.Pairwise P)
    (b : ms.Pairwise Q) (imp : ∀ x y, P x y → Q x y → R x y) : ms.Pairwise R := by
  induction ms with
  | nil => exact .nil
  | cons m ms ih =>
    obtain ⟨l,s⟩ := List.pairwise_cons.mp a
    obtain ⟨r,t⟩ := List.pairwise_cons.mp b
    exact .cons (fun u hu => imp _ _ (l u hu) (r u hu)) (ih s t)

theorem actual (hi : n ≤ 97) (a : Ready n ms) :
    Real n d ms ↔ Pass d ms ∧ ms.Pairwise Clear := by
  have sep : ms.Pairwise (Apart n) := map_pairs a.2 a.2 fun _ _ t _ => t.1
  have eq : ms.Pairwise PairOK ↔ ms.Pairwise Clear := by
    constructor
    · intro ok
      exact map_pairs a.2 ok fun _ _ t => t.2.mp
    · intro ok
      exact map_pairs a.2 ok fun _ _ t => t.2.mpr
  rw [← eq,← collect_valid hi a.1 sep]
  constructor
  · exact fun h => ⟨h.2,h.1.valid⟩
  · rintro ⟨pass,valid⟩
    refine ⟨⟨?_,?_,valid⟩,pass⟩
    · intro x hx
      obtain ⟨v,hv,mem⟩ := collect_mem.mp hx
      exact (a.1 v hv).left mem
    · intro x hx
      obtain ⟨v,hv,mem⟩ := collect_mem.mp hx
      exact (a.1 v hv).right mem

theorem step_iff (hi : n ≤ 97) (a : Ready n (m::ms)) :
    Real n d (m::ms) ↔ m.flags &&& d = 0 ∧ Real n (d ||| forbid m.flags) ms := by
  have b : Ready n ms := ⟨fun _ h => a.1 _ (List.mem_cons_of_mem _ h),
    (List.pairwise_cons.mp a.2).2⟩
  rw [actual hi a,actual hi b,pass_step]

theorem totals (a : Ready n ms) :
    (collect Move.s ms).card = left ms ∧ (collect Move.t ms).card = right ms := by
  have sep : ms.Pairwise (Apart n) := map_pairs a.2 a.2 fun _ _ t _ => t.1
  exact ⟨collect_card sep (fun _ => subset_union_left),
    collect_card sep (fun _ => subset_union_right)⟩

end A397205Lean.Tail
