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

theorem zone_inside (lo : 49 ≤ n) (hi : n ≤ 97)
    (c : values u ⊆ coreSet n) (l : SevenPart n (values s)) :
    Inside n (zone u s) := by
  intro x m
  rcases mem_union.mp m with e|e
  · obtain ⟨i,rfl,b,sm⟩ := l _ e
    exact ⟨b,(seven_group_iff hi b).mp sm⟩
  · have b := (mem_core.mp (c e)).1
    refine ⟨b,(partition_H lo hi b).mpr (.inl (c e)),?_⟩
    intro eq
    subst x
    exact core_excludes_seven lo hi (c e) (by decide)

/-- For a valid core and 7-group union, the coefficient-product mask
tests exactly when 49 may be inserted on either side inside H. -/
theorem placement_iff (lo : 49 ≤ n) (hi : n ≤ 97)
    (l : SevenPart n (values s)) (r : SevenPart n (values t))
    (a : values u ⊆ coreSet n) (b : values v ⊆ coreSet n)
    (h : Valid (zone u s) (zone v t)) :
    (canAdd n s t v ↔ Valid (insert 49 (zone u s)) (zone v t)) ∧
    (canAdd n s t u ↔ Valid (zone u s) (insert 49 (zone v t))) := by
  have il := zone_inside lo hi a l
  have ir := zone_inside lo hi b r
  have back {k i j} (sub : values k ⊆ coreSet n) (e : 7*i ∈ zone k j) : 7*i ∈ values j := by
    rcases mem_union.mp e with m|m
    · exact m
    · exact (core_excludes_seven lo hi (sub m) (dvd_mul_right ..)).elim
  have fromCore {k i z} (g : SevenPart n (values i)) (m : z ∈ zone k i)
      (small : Smooth 5 z) : z ∈ values k := by
    rcases mem_union.mp m with m|m
    · obtain ⟨j,rfl,_⟩ := g _ m
      exact (small.not_seven (dvd_mul_right ..)).elim
    · exact m
  have prod {z} (m : products7 (zone u s) (zone v t) z) : products7 (values s) (values t) z := by
    obtain ⟨i,j,x,y,e⟩ := m
    exact ⟨i,j,back a x,back b y,e⟩
  have inc {z} (h : products7 (values s) (values t) z) :
      products7 (zone u s) (zone v t) z := by
    obtain ⟨i,j,a,b,e⟩ := h
    exact ⟨i,j,mem_union_left _ a,mem_union_left _ b,e⟩
  obtain ⟨x,y⟩ := placement_tests il ir hi h
  rw [canAdd_iff hi l r b,canAdd_iff hi l r a]
  exact ⟨⟨fun w => x.mpr fun z m sm q => w z (fromCore r m sm) (prod q),
      fun f z m q => (add49_left h (il.avoid hi) (ir.avoid hi)).mp f z
        (mem_union_right _ m) (inc q)⟩,
    ⟨fun w => y.mpr fun z m sm q => w z (fromCore l m sm) (prod q),
      fun f z m q => (add49_right h (il.avoid hi) (ir.avoid hi)).mp f z
        (mem_union_right _ m) (inc q)⟩⟩

theorem guard (lo : 49 ≤ n) (hi : n ≤ 97) (norm : Normal n p A B)
    (q : Split n g A B u v s t o) : permitted n u v s t o := by
  have f : Valid (A ∩ residual n) (B ∩ residual n) :=
    norm.1.1.valid.restrict inter_subset_left inter_subset_left
  have pair : Valid (zone u s) (zone v t) := by
    rw [q.el,q.er]
    exact f.restrict (erase_subset ..) (erase_subset ..)
  obtain ⟨l,r⟩ := placement_iff lo hi q.sl q.sr
    (by rw [q.coreL]; exact inter_subset_right)
    (by rw [q.coreR]; exact inter_subset_right) pair
  rw [q.left,q.right] at f
  cases o with
  | none => trivial
  | some d =>
    cases d <;> simp [use49,other49,place] at f
    · exact r.mpr f
    · exact l.mpr f

end A397205Lean.SearchProof
