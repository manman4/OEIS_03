import A397205Lean.VisitBound
import A397205Lean.Representatives

namespace A397205Lean.Visit
open Slots Masks Finset

def seen (order : ℕ → ℕ) (i : ℕ) := (range i).image order

structure Target (n len : ℕ) (order : ℕ → ℕ) (a b : Side) : Prop where
  cover : a ∪ b ⊆ seen order len
  dis : Disjoint a b
  valid : Valid a b
  orient : Oriented (seen order len) a b

def Tracks (order : ℕ → ℕ) (i : ℕ) (s t : Reg) (a b : Side) :=
  s.set = a ∩ seen order i ∧ t.set = b ∩ seen order i

variable {n len i skip h : ℕ} {order : ℕ → ℕ} {xs : List Pair}
  {s t : Reg} {a b : Side}

theorem Tracks.sub (atI : Tracks order i s t a b) : s.set ⊆ a ∧ t.set ⊆ b := by
  rw [atI.1,atI.2]
  exact ⟨inter_subset_left,inter_subset_left⟩

theorem Tracks.room (atI : Tracks order i s t a b) (goal : Target n len order a b) :
    (a \ s.set).card + (b \ t.set).card ≤ len-i := by
  have part (w) (hw : w ⊆ seen order len) :
      w \ (w ∩ seen order i) ⊆ (Ico i len).image order := by
    intro x hx
    obtain ⟨m,out⟩ := mem_sdiff.mp hx
    obtain ⟨j,mem,rfl⟩ := mem_image.mp (hw m)
    have lower : i ≤ j := le_of_not_gt fun lt =>
      out (mem_inter.mpr ⟨m,mem_image_of_mem _ (mem_range.mpr lt)⟩)
    exact mem_image_of_mem _ (mem_Ico.mpr ⟨lower,mem_range.mp mem⟩)
  have d : Disjoint (a \ s.set) (b \ t.set) := goal.dis.mono sdiff_subset sdiff_subset
  rw [← card_union_of_disjoint d,atI.1,atI.2]
  have sub := union_subset (part a (subset_union_left.trans goal.cover))
    (part b (subset_union_right.trans goal.cover))
  exact (card_le_card sub).trans (card_image_le.trans (by simp))

theorem right_allowed (atI : Tracks order i s t a b) (goal : Target n len order a b)
    (lay : Layout n len order) (m : order i ∈ b)
    (inv : Inv n order xs i skip s t h) : s.idx ≠ 0 := by
  let c := seen order len ∩ (a ∪ b)
  have mem : order i ∈ c :=
    mem_inter.mpr ⟨goal.cover (mem_union_right _ m),mem_union_right _ m⟩
  have ne : c.Nonempty := ⟨_,mem⟩
  have first := min'_mem c ne
  have left := goal.orient _ first (fun y hy => min'_le c y hy)
  have below : c.min' ne < order i :=
    lt_of_le_of_ne (min'_le c _ mem) (fun e => disjoint_left.mp goal.dis (e ▸ left) m)
  obtain ⟨j,mj,eq⟩ := mem_image.mp (mem_inter.mp first).1
  have lt' : j < i := by
    rcases lt_trichotomy j i with a|a|a
    · exact a
    · exact (below.ne (eq.symm.trans (congrArg order a))).elim
    · exact (below.not_ge ((lay.inc _ _ a (mem_range.mp mj)).le.trans_eq eq)).elim
  have hit : c.min' ne ∈ s.set := by
    rw [atI.1]
    exact mem_inter.mpr ⟨left,mem_image.mpr ⟨_,mem_range.mpr lt',eq⟩⟩
  rw [← inv.l.agree] at hit
  intro z
  simp [z,positions] at hit

theorem next_seen (order : ℕ → ℕ) (i : ℕ) :
    seen order (i+1) = insert (order i) (seen order i) := by
  rw [seen,range_add_one,image_insert,seen]

theorem selected (eq : s.set = a ∩ seen order i) (m : order i ∈ a)
    (pos : 0 < order i) (e : ℕ) :
    (s.put i (order i) e).set = a ∩ seen order (i+1) := by
  rw [Reg.put_set _ _ _ pos,eq,next_seen]
  ext x
  by_cases h : x = order i
  · simp [h,m]
  · simp [h]

theorem unchanged (eq : s.set = a ∩ seen order i) (m : order i ∉ a) :
    s.set = a ∩ seen order (i+1) := by
  rw [eq,next_seen]
  ext x
  by_cases h : x = order i
  · simp [h,m]
  · simp [h]

end A397205Lean.Visit
