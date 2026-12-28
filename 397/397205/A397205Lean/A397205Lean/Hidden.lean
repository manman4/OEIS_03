import A397205Lean.Add49

namespace A397205Lean.Crossing
open Masks Slots Finset
variable {n x y : ℕ} {z : Pair} {a : Lane} {l r s t u v : Side} {d : Dir}

theorem label_vis (vis : Visible n z) (e : label x y = z) : Visible n (reduced x y) := by
  rw [← e] at vis
  rcases le_total y x with b|b
  · rwa [high_first b] at vis
  · rw [sym_label,high_first b] at vis
    exact visible_swap vis

theorem cross49 (lo : 49 ≤ n) (hi : n ≤ 97) (vis : Visible n z)
    (sub : l ⊆ {49}) (c : u ⊆ coreSet n) : ¬ Across l u d a z := by
  rintro ⟨x,m,y,b,_,e⟩
  have eq := mem_singleton.mp (sub m)
  subst x
  exact hidden_49 hi (mem_box.mp (mem_core.mp (c b)).1).1
    (core_excludes_seven lo hi (c b)) (label_vis vis e)

theorem cross7 (lo : 49 ≤ n) (hi : n < 77) (vis : Visible n z)
    (sub : SevenPart n s) (c : u ⊆ coreSet n) : ¬ Across s u d a z := by
  rintro ⟨x,m,y,b,_,e⟩
  obtain ⟨i,rfl,h,_⟩ := sub x m
  have := (mem_box.mp h).1
  exact hidden_before hi (mem_box.mp (mem_core.mp (c b)).1).1
    (core_excludes_seven lo (by omega) (c b)) (by omega) (label_vis vis e)

theorem drop_first (f : ¬Across l u d a z) :
    Across (l ∪ s) u d a z ↔ Across s u d a z := by
  constructor
  · rintro ⟨x,h,p⟩
    rcases mem_union.mp h with h|h
    · exact (f ⟨x,h,p⟩).elim
    · exact ⟨x,h,p⟩
  · rintro ⟨x,h,p⟩
    exact ⟨x,mem_union_right _ h,p⟩

theorem combine49 (lo : 49 ≤ n) (hi : n ≤ 97) (hz : z ∈ entries n)
    (vis : Visible n z) (hl : l ⊆ {49}) (hr : r ⊆ {49})
    (cu : u ⊆ coreSet n) (cv : v ⊆ coreSet n) :
    has ((l ∪ s) ∪ u) ((r ∪ t) ∪ v) a z ↔
      ((has s t a z ∨ Mix l r s t a z) ∨ has u v a z ∨ Mix s t u v a z) := by
  have no : ¬has l r a z := by
    rintro ⟨x,y,lt,p,_⟩
    have sub := union_subset hl hr
    have i := mem_singleton.mp (sub (ends p).1)
    have j := mem_singleton.mp (sub (ends p).2)
    omega
  rw [union_has hz,union_has hz,or_iff_right no]
  simp only [Mix,drop_first (cross49 lo hi vis hl cu),drop_first (cross49 lo hi vis hr cv),
    drop_first (cross49 lo hi vis hl cv),drop_first (cross49 lo hi vis hr cu)]

end A397205Lean.Crossing
