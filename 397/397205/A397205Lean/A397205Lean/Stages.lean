import A397205Lean.Rows

/-! The right fold implements the reverse group loop. A table is exact
for the projected problem, which forgets some conflicts. -/
namespace A397205Lean.Profiles
abbrev Group := List Entry

def base (len : ℕ) : Reach :=
  fun _ i j => 1 ≤ i ∧ i ≤ len ∧ j = len+1-i

def seed (len : ℕ) : Table := fun d i => Allocation.initial d len i

theorem seed_exact (len : ℕ) : Exact (seed len) (base len) := by
  intro d i
  unfold seed base Allocation.initial
  split
  · refine ⟨by omega,fun j h => ?_,?_⟩
    · exact ⟨by omega,by omega,by omega⟩
    · rintro j ⟨_,_,e⟩
      omega
  · refine ⟨le_rfl,fun j h => by omega,?_⟩
    rintro j ⟨_,_,_⟩
    omega

def table (ban : ℕ → ℕ) (len : ℕ) (gs : List Group) : Table :=
  gs.foldr (add ban) (seed len)

def reachable (ban : ℕ → ℕ) (len : ℕ) (gs : List Group) : Reach :=
  gs.foldr (extend ban) (base len)

variable {gs : List Group} {d i j len n : ℕ} {ban : ℕ → ℕ}

theorem table_exact (ban : ℕ → ℕ) (len : ℕ)
    (ordered : ∀ g ∈ gs, g.Pairwise desc) :
    Exact (table ban len gs) (reachable ban len gs) := by
  induction gs with
  | nil => exact seed_exact len
  | cons g gs ih =>
    exact add_exact ban (ordered g (by simp)) (ih (fun u hu => ordered u (by simp [hu])))

def width : Group → ℕ
  | [] => 0
  | x::xs => max (x.left+x.right) (width xs)

theorem width_bound {x : Entry} {g : Group} (h : x ∈ g) :
    x.left + x.right ≤ width g := by
  induction g with
  | nil => simp at h
  | cons y ys ih =>
    rcases List.mem_cons.mp h with rfl|h
    · exact le_max_left ..
    · exact (ih h).trans (le_max_right ..)

def last (len : ℕ) (gs : List Group) := gs.foldr (fun g e => e + width g) len

theorem in_range (h : reachable ban len gs d i j) :
    1 ≤ i ∧ i ≤ last len gs ∧ 1 ≤ j ∧ j ≤ last len gs := by
  induction gs generalizing d i j with
  | nil =>
    change 1 ≤ i ∧ i ≤ len ∧ j=len+1-i at h
    simp only [last,List.foldr_nil]
    omega
  | cons g gs ih =>
    change extend ban g (reachable ban len gs) d i j at h
    obtain ⟨x,hx,_,u,v,h,rfl,rfl⟩ := h
    have := width_bound hx
    have e := ih h
    change 1 ≤ _ ∧ _ ≤ last len gs + width g ∧ 1 ≤ _ ∧ _ ≤ last len gs + width g
    omega

theorem range_or_sentinel (ord : ∀ g ∈ gs, g.Pairwise desc)
    (h : i = 0 ∨ last len gs < i) : table ban len gs d i = -1 := by
  obtain ⟨low,mem,_⟩ := table_exact ban len ord d i
  by_contra ne
  obtain ⟨a,b,_⟩ := in_range (mem (table ban len gs d i).toNat (by omega))
  omega

/-- Each group consumes at most the number of distinct elements in it.
The singleton offset is charged once in each dimension. -/
theorem total_width {α : Type} (groups : List α) (options : α → Group)
    (capacity : α → ℕ) (fits : ∀ g ∈ groups, ∀ x ∈ options g, x.left+x.right ≤ capacity g)
    (room : len + (groups.map capacity).sum ≤ n) :
    last len (groups.map options) ≤ n := by
  suffices last len (groups.map options) ≤ len + (groups.map capacity).sum from
    this.trans room
  clear room
  induction groups with
  | nil => exact le_rfl
  | cons g gs ih =>
    have w : width (options g) ≤ capacity g := by
      have f := fits g (by simp)
      generalize options g = ys at f ⊢
      induction ys with
      | nil => exact Nat.zero_le _
      | cons x xs k => exact max_le (f _ (by simp)) (k (fun y hy => f y (by simp [hy])))
    have rest := ih (fun u hu => fits u (by simp [hu]))
    rw [List.map_cons,List.map_cons,List.sum_cons]
    change last len (gs.map options) + width (options g) ≤ _
    omega

end A397205Lean.Profiles
