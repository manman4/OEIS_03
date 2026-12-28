import A397205Lean.Visible

namespace A397205Lean.Slots
open Finset
variable {s t u v : Side} {z : Pair} {a : Lane} {n : ℕ}

theorem has_mono (hs : s ⊆ u) (ht : t ⊆ v) (h : has s t a z) : has u v a z := by
  obtain ⟨x,y,l,e,rfl⟩ := h
  refine ⟨x,y,l,?_,rfl⟩
  cases a with
  | ss => exact ⟨hs e.1,hs e.2⟩
  | tt => exact ⟨ht e.1,ht e.2⟩
  | st => exact ⟨hs e.1,ht e.2⟩
  | ts => exact ⟨ht e.1,hs e.2⟩

theorem same_visible (hi : n < 77) (hs : Inside n s) (ht : Inside n t)
    (ls : s ⊆ u) (lt : t ⊆ v) (us : u ⊆ insert 49 s) (vt : v ⊆ insert 49 t)
    (vis : Visible n z) : has u v a z ↔ has s t a z := by
  refine ⟨?_,has_mono ls lt⟩
  rintro ⟨x,y,l,e,rfl⟩
  have sub : u ∪ v ⊆ insert 49 (s ∪ t) := by
    intro w hw
    rcases mem_union.mp hw with h|h
    · exact insert_subset_insert 49 subset_union_left (us h)
    · exact insert_subset_insert 49 subset_union_right (vt h)
  have ins : Inside n (s ∪ t) := fun w hw => (mem_union.mp hw).elim (hs w) (ht w)
  have xne : x ≠ 49 := by
    intro eq
    subst x
    have m := (mem_insert.mp (sub (ends e).2)).resolve_left l.ne
    exact hidden_inside hi ins m vis
  have yne : y ≠ 49 := by
    intro eq
    subst y
    have m := (mem_insert.mp (sub (ends e).1)).resolve_left l.ne'
    exact hidden_inside hi ins m (visible_swap vis)
  have left {i} (f : i ≠ 49) (h : i ∈ u) : i ∈ s := (mem_insert.mp (us h)).resolve_left f
  have right {i} (f : i ≠ 49) (h : i ∈ v) : i ∈ t := (mem_insert.mp (vt h)).resolve_left f
  refine ⟨x,y,l,?_,rfl⟩
  cases a with
  | ss => exact ⟨left xne e.1,left yne e.2⟩
  | tt => exact ⟨right xne e.1,right yne e.2⟩
  | st => exact ⟨left xne e.1,right yne e.2⟩
  | ts => exact ⟨right xne e.1,left yne e.2⟩

theorem early_conflict {l r : Side} {p : ℕ}
    (lo : 49 ≤ n) (hi : n < 77) (hs : Inside n s) (ht : Inside n t)
    (ls : s ⊆ u) (lt : t ⊆ v) (us : u ⊆ insert 49 s) (vt : v ⊆ insert 49 t)
    (out : Outer n p) (sub : ∀ x ∈ l ∪ r, ∃ i ∈ box (n/p), x=p*i) :
    conflict u v l r ↔ conflict s t l r := by
  have step : ∀ a z, has l r a z → (has u v a.blocked z ↔ has s t a.blocked z) := by
    rintro a _ ⟨x,y,_,e,rfl⟩
    obtain ⟨i,b,rfl⟩ := sub x (ends e).1
    obtain ⟨j,c,rfl⟩ := sub y (ends e).2
    exact same_visible hi hs ht ls lt us vt (visible_ordinary lo out b c)
  constructor
  · rintro ⟨z,a,h,g⟩
    exact ⟨z,a,(step a z g).mp h,g⟩
  · rintro ⟨z,a,h,g⟩
    exact ⟨z,a,(step a z g).mpr h,g⟩

end A397205Lean.Slots
