import A397205Lean.Extend

namespace A397205Lean.SearchProof
open Finset Slots Masks Tail Crossing
variable {n s t u v w g p : ℕ} {A B : Side} {o : Option Bool}

def canAdd (n s t w : ℕ) := pack (prodList n s t) &&& w = 0

theorem canAdd_iff (hi : n ≤ 97) (l : SevenPart n (values s)) (r : SevenPart n (values t))
    (c : values w ⊆ coreSet n) :
    canAdd n s t w ↔ ∀ z ∈ values w, ¬ products7 (values s) (values t) z := by
  have bit {z} (m : z ∈ values w) :=
    prod_mask (coeff_of_special hi l) (coeff_of_special hi r) (mem_core.mp (c m)).1
  unfold canAdd
  constructor
  · intro clear z m bad
    have read : reads w z := by
      have pos := (mem_box.mp (mem_core.mp (c m)).1).1
      cases z with
      | zero => omega
      | succ i => exact succ_mem_values.mp m
    have h := (reads_inter ..).mpr ⟨(bit m).mpr bad,read⟩
    simp [clear,reads] at h
  · intro h
    by_contra ne
    obtain ⟨i,e⟩ := Nat.exists_testBit_of_ne_zero ne
    obtain ⟨a,b⟩ := (reads_inter (pack (prodList n s t)) w (i+1)).mp e
    have m := succ_mem_values.mpr (show w.testBit i = true from b)
    exact h _ m ((bit m).mp a)

def permitted (n u v s t : ℕ) : Option Bool → Prop
  | none => True
  | some true => canAdd n s t v
  | some false => canAdd n s t u

theorem guard (lo : 49 ≤ n) (hi : n ≤ 97) (norm : Normal n p A B)
    (q : Split n g A B u v s t o) : permitted n u v s t o := by
  have inside (X : Side) : Inside n ((X ∩ residual n).erase 49) := by
    intro z hz
    obtain ⟨ne,m⟩ := mem_erase.mp hz
    obtain ⟨b,h⟩ := (residual_large lo hi).mp (mem_inter.mp m).2
    exact ⟨b,h,ne⟩
  have hs : Inside n (zone u s) := q.el.symm ▸ inside A
  have ht : Inside n (zone v t) := q.er.symm ▸ inside B
  have f : Valid (A ∩ residual n) (B ∩ residual n) :=
    norm.1.1.valid.restrict inter_subset_left inter_subset_left
  have pair : Valid (zone u s) (zone v t) := by
    rw [q.el,q.er]
    exact f.restrict (erase_subset ..) (erase_subset ..)
  have inc {z} (h : products7 (values s) (values t) z) :
      products7 (zone u s) (zone v t) z := by
    obtain ⟨i,j,a,b,e⟩ := h
    exact ⟨i,j,mem_union_left _ a,mem_union_left _ b,e⟩
  rw [q.left,q.right] at f
  cases o with
  | none => trivial
  | some d =>
    cases d <;> simp [use49,other49,place] at f
    · apply (canAdd_iff hi q.sl q.sr (show values u ⊆ coreSet n by
        rw [q.coreL]; exact inter_subset_right)).mpr
      exact fun z m h => (add49_right pair (hs.avoid hi) (ht.avoid hi)).mp f z
        (mem_union_right _ m) (inc h)
    · apply (canAdd_iff hi q.sl q.sr (show values v ⊆ coreSet n by
        rw [q.coreR]; exact inter_subset_right)).mpr
      exact fun z m h => (add49_left pair (hs.avoid hi) (ht.avoid hi)).mp f z
        (mem_union_right _ m) (inc h)

end A397205Lean.SearchProof
