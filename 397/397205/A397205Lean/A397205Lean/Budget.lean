import A397205Lean.Saved

/-! Convert group capacities into bounds on all table indices. -/
namespace A397205Lean.Profiles
open Finset

def combined : List Side → Side
  | [] => ∅
  | g::gs => g ∪ combined gs

theorem member {x : ℕ} {gs : List Side} :
    x ∈ combined gs ↔ ∃ g ∈ gs, x ∈ g := by
  induction gs with
  | nil => simp [combined]
  | cons g gs ih => simp [combined,ih]

theorem capacity_sum {gs : List Side} (h : gs.Pairwise Disjoint) :
    (gs.map Finset.card).sum = (combined gs).card := by
  induction gs with
  | nil => simp [combined]
  | cons g gs ih =>
    obtain ⟨d,tail⟩ := List.pairwise_cons.mp h
    have sep : Disjoint g (combined gs) := by
      apply disjoint_left.mpr
      intro x hx hy
      obtain ⟨u,hu,hxu⟩ := member.mp hy
      exact disjoint_left.mp (d u hu) hx hxu
    rw [List.map_cons,List.sum_cons,ih tail,combined,card_union_of_disjoint sep]

theorem last_bound {n : ℕ} {gs : List Side} {options : Side → Group}
    (sep : (singles n :: gs).Pairwise Disjoint)
    (sub : ∀ g ∈ gs, g ⊆ box n)
    (opts : ∀ g ∈ gs, ∀ x ∈ options g, ∃ l r : Side,
      l ∪ r ⊆ g ∧ Disjoint l r ∧ l.card = x.left ∧ r.card = x.right) :
    last (singles n).card (gs.map options) ≤ n := by
  apply total_width gs options Finset.card
  · intro g hg x hx
    obtain ⟨l,r,h,d,e,f⟩ := opts g hg x hx
    rw [← e,← f,← card_union_of_disjoint d]
    exact card_le_card h
  · have h : combined (singles n :: gs) ⊆ box n := by
      intro y hy
      obtain ⟨g,hg,hyg⟩ := member.mp hy
      rcases List.mem_cons.mp hg with rfl|hg
      · exact (mem_filter.mp hyg).1
      · exact sub g hg hyg
    have k := card_le_card h
    rw [← capacity_sum sep,card_box,List.map_cons,List.sum_cons] at k
    exact k

end A397205Lean.Profiles
