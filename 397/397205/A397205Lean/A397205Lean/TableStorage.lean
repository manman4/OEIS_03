import A397205Lean.Storage
import A397205Lean.Budget
import A397205Lean.Prices

/-! Size bounds for the tables constructed from group options. The rows may
be reordered or trimmed: no entry may exceed its source group's capacity.
Singletons can contribute on both sides, so we bound each side separately. -/
namespace A397205Lean.SearchProof
open Finset Slots Masks Profiles EarlySearch Tail Relaxation Crossing
variable {n g a b k d : ℕ} {gs : List Group} {r : Group}

def FromOptions (n w : ℕ) (r : Group) : Prop :=
  ∀ x ∈ r, ∃ m ∈ options n w, entry m = x

theorem from_sorted_options (p : r.Perm ((options n g).map entry)) :
    FromOptions n g r :=
  fun _ hx => List.mem_map.mp (p.mem_iff.mp hx)

theorem option_width (h : FromOptions n g r) : width r ≤ (values g).card := by
  induction r with
  | nil => simp [width]
  | cons x xs ih =>
    rw [width]
    refine max_le ?_ (ih fun y hy => h y (List.mem_cons_of_mem _ hy))
    obtain ⟨m,hm,rfl⟩ := h x (by simp)
    obtain ⟨s,t,c,rfl⟩ := generated.mp hm
    obtain ⟨l,u,e,_⟩ := accepted_iff.mp c
    change (values s).card + (values t).card ≤ _
    rw [← card_union_of_disjoint e]
    exact card_le_card (union_subset l u)

theorem ordinary_room (hi : n ≤ 97) (mask : ℕ → ℕ) (make : ℕ → Group)
    (std : ∀ p ∈ outerList n, Ordinary n p (mask p))
    (built : ∀ p ∈ outerList n, FromOptions n (mask p) (make p)) :
    (residual n).card + last (singles n).card ((outerList n).map make) ≤ n := by
  let part := fun p => values (mask p)
  have loc {p x} (hp : p ∈ outerList n) (hx : x ∈ part p) : x ∈ box n ∧ p ∣ x :=
    ((outer_mem hi).mp hp).2.coefficients.mpr ((std p hp x).mp hx)
  have sep : (residual n :: singles n :: (outerList n).map part).Pairwise Disjoint := by
    refine List.pairwise_cons.mpr ⟨?_,List.pairwise_cons.mpr ⟨?_,?_⟩⟩
    · intro z hz
      apply disjoint_left.mpr
      intro x hx h
      obtain ⟨⟨_,avoid⟩,miss⟩ := residual_mem.mp hx
      rcases List.mem_cons.mp hz with rfl|hz
      · exact miss h
      obtain ⟨p,hp,rfl⟩ := List.mem_map.mp hz
      exact avoid p hp (loc hp h).2
    · intro z hz
      obtain ⟨p,hp,rfl⟩ := List.mem_map.mp hz
      apply disjoint_left.mpr
      intro x hx hm
      obtain ⟨pr,op⟩ := (outer_mem hi).mp hp
      have big := mem_singles.mp hx
      have := (Nat.prime_dvd_prime_iff_eq op.1 big.prime).mp (loc hp hm).2
      have := (primes_mem.mp pr).2
      have := big.half
      omega
    · apply List.pairwise_map.mpr
      apply List.Pairwise.imp_of_mem _ (outer_nd n)
      intro p q hp hq ne
      apply disjoint_left.mpr
      intro x hx hy
      obtain ⟨bx,dp⟩ := loc hp hx
      exact ne (((outer_mem hi).mp hp).2.unique ((outer_mem hi).mp hq).2 hi bx dp (loc hq hy).2)
  have sub : combined (residual n :: singles n :: (outerList n).map part) ⊆ box n := by
    intro x hx
    obtain ⟨z,hz,m⟩ := member.mp hx
    rcases List.mem_cons.mp hz with rfl|hz
    · exact (residual_mem.mp m).1.1
    rcases List.mem_cons.mp hz with rfl|hz
    · exact (mem_filter.mp m).1
    obtain ⟨p,hp,rfl⟩ := List.mem_map.mp hz
    exact (loc hp m).1
  have size := card_le_card sub
  rw [card_box, ← capacity_sum sep,List.map_cons,List.map_cons,List.sum_cons,List.sum_cons,
    List.map_map] at size
  have w := total_width (len:=(singles n).card) (groups:=outerList n)
    (options:=make) (capacity:=Finset.card ∘ part)
    (fun p hp _ hx => (width_bound hx).trans (option_width (built p hp))) le_rfl
  omega

theorem seven_room (lo : 49 ≤ n) (hi : n ≤ 97) (sp : Special n g) :
    (coreSet n).card + (values g).card + 1 ≤ (residual n).card := by
  have sep : Disjoint (coreSet n) (values g) := by
    apply disjoint_left.mpr
    intro x hx hy
    obtain ⟨_,i,rfl,_⟩ := (sp x).mp hy
    exact core_excludes_seven lo hi hx (dvd_mul_right ..)
  have fresh : 49 ∉ coreSet n ∪ values g := by
    intro h
    rcases mem_union.mp h with h|h
    · exact core_excludes_seven lo hi h (by decide)
    obtain ⟨b,i,e,s⟩ := (sp 49).mp h
    exact ((seven_group_iff hi (e ▸ b : 7*i ∈ box n)).mp s).2 e.symm
  rw [← card_union_of_disjoint sep, ← card_insert_of_notMem fresh]
  apply card_le_card
  intro x hx
  rw [residual_large lo hi]
  rcases mem_insert.mp hx with rfl|hx
  · have b : 49 ∈ box n := mem_box.mpr ⟨by decide,lo⟩
    exact ⟨b,(partition_H lo hi b).mpr (.inr (.inr rfl))⟩
  rcases mem_union.mp hx with hx|hx
  · have b := (mem_core.mp hx).1
    exact ⟨b,(partition_H lo hi b).mpr (.inl hx)⟩
  obtain ⟨b,h⟩ := (sp x).mp hx
  exact ⟨b,(partition_H lo hi b).mpr (.inr (.inl h))⟩

def TableRoom (n : ℕ) (gs : List Group) :=
  (residual n).card + last (singles n).card gs ≤ n

def cells (n : ℕ) (gs : List Group) (d : ℕ) :=
  Profiles.rows n (table Masks.forbid (singles n).card gs) d

theorem cells_room (ord : ∀ r ∈ gs, r.Pairwise desc)
    (cap : k + last (singles n).card gs ≤ n) :
    ∀ z ∈ cells n gs d, k + max z.1 z.2 ≤ n := by
  intro z hz
  obtain ⟨i,m,rfl⟩ := mem_image.mp hz
  have nonneg := (mem_filter.mp m).2
  have eq := (table_exact Masks.forbid (singles n).card ord d i).2.1 _
    (Int.toNat_of_nonneg nonneg).symm
  have b := in_range eq
  dsimp
  omega

/-- The bound table uses the ordinary rows alone below 49, and includes
the special row above that threshold, reserving one more slot for 49. -/
theorem bound_short {rs : List Group} {free : ℕ} (hi : n ≤ 97)
    (base : TableRoom n gs)
    (layout : (n < 49 ∧ rs = gs) ∨
      (49 ≤ n ∧ ∃ w row, Special n w ∧ FromOptions n w row ∧ rs = row :: gs))
    (ord : ∀ row ∈ rs, row.Pairwise desc)
    (slots : a+b+free ≤ (coreSet n).card) :
    (UInt16.ofNat (fill n (cells n rs d) free a b)).toNat = fill n (cells n rs d) free a b := by
  have cap : (coreSet n).card + extra n + last (singles n).card rs ≤ n := by
    unfold TableRoom at base
    rcases layout with ⟨lo,rfl⟩|⟨lo,w,row,sp,src,rfl⟩
    · rw [residual_small lo] at base
      simpa [extra, Nat.not_le.mpr lo] using base
    · have h := seven_room lo hi sp
      have w := option_width src
      simp only [extra,if_pos lo,last,List.foldr_cons]
      unfold last at base
      omega
  apply fill_short hi slots
  intro z hz
  have := cells_room ord cap z (show z ∈ cells n rs d from hz)
  omega

/-- The shortlist is evaluated before 49 is assigned. The extra unit
in this bound is also available for the initial call to complete. -/
theorem shortlist_room {m : Move} (lo : 49 ≤ n) (hi : n ≤ 97) (sp : Special n g)
    (base : TableRoom n gs) (l : a ≤ (coreSet n).card) (u : b ≤ (coreSet n).card)
    (opt : m ∈ options n g) :
    max (a+m.s.card) (b+m.t.card) + 1 + last (singles n).card gs ≤ n := by
  have h := seven_room lo hi sp
  unfold TableRoom at base
  obtain ⟨s,t,c,rfl⟩ := generated.mp opt
  obtain ⟨p,q,_⟩ := accepted_iff.mp c
  have := card_le_card p
  have := card_le_card q
  simp only [makeMove]
  omega

theorem shortlist_short {m : Move} (lo : 49 ≤ n) (hi : n ≤ 97) (sp : Special n g)
    (base : TableRoom n gs) (ord : ∀ row ∈ gs, row.Pairwise desc)
    (l : a ≤ (coreSet n).card) (u : b ≤ (coreSet n).card) (opt : m ∈ options n g) :
    let row := cells n gs d
    let x := a+m.s.card
    let y := b+m.t.card
    (UInt16.ofNat (peak row x y)).toNat = peak row x y ∧
    ∀ o, (UInt16.ofNat (branchCost row x y o)).toNat = branchCost row x y o := by
  intro row x y
  have fit : ∀ z ∈ row, max x y + max z.1 z.2 + 1 ≤ n := by
    intro z hz
    have h := cells_room (d:=d) ord (shortlist_room lo hi sp base l u opt) z hz
    dsimp [x,y]
    omega
  have limit : peak row x y ≤ n*n := (candidates_fit fit).1
  exact ⟨(short_exact hi limit).2, fun o =>
    (short_exact hi ((branchCost_le row x y o).trans limit)).2⟩

theorem early_initial_room {m : Move} {l u : Side} (o : Option Bool)
    (lo : 49 ≤ n) (hi : n ≤ 97) (sp : Special n g) (base : TableRoom n gs)
    (hl : l ⊆ coreSet n) (hu : u ⊆ coreSet n) (opt : m ∈ options n g) :
    max (l ∪ m.s ∪ use49 o).card (u ∪ m.t ∪ other49 o).card +
      last (singles n).card gs ≤ n := by
  have cap := shortlist_room lo hi sp base (card_le_card hl) (card_le_card hu) opt
  have each (i : Option Bool) : (use49 i).card ≤ 1 := by
    cases i with
    | none => simp [use49]
    | some b => cases b <;> simp [use49, place]
  have l49 := each o
  have r49 : (other49 o).card ≤ 1 := each _
  have := card_union_le l m.s
  have := card_union_le u m.t
  have := card_union_le (l ∪ m.s) (use49 o)
  have := card_union_le (u ∪ m.t) (other49 o)
  omega

/-- After the decision on 49, each step consumes only the current row's
width. No further unit for 49 is added to the stored product. -/
theorem early_step_room {x : Entry}
    (cap : max a b + last (singles n).card (r::gs) ≤ n) (hx : x ∈ r) :
    max (a+x.left) (b+x.right) + last (singles n).card gs ≤ n := by
  have := width_bound hx
  simp only [last,List.foldr_cons] at cap ⊢
  omega

theorem early_union_room {m : Move} {l u : Side}
    (cap : max l.card u.card + last (singles n).card (r::gs) ≤ n) (hx : entry m ∈ r) :
    max (l ∪ m.s).card (u ∪ m.t).card + last (singles n).card gs ≤ n := by
  have h := early_step_room cap hx
  simp only [entry] at h
  have := card_union_le l m.s
  have := card_union_le u m.t
  omega

theorem early_short {x : Entry} (hi : n ≤ 97)
    (cap : max a b + last (singles n).card (r::gs) ≤ n) (hx : x ∈ r)
    (ord : ∀ row ∈ gs, row.Pairwise desc) :
    let top := bestOmit (cells n gs d) (a+x.left) (b+x.right)
    (UInt16.ofNat top).toNat = top := by
  apply (short_exact hi _).2
  apply Finset.sup_le_iff.mpr
  intro z hz
  have := cells_room (d:=d) ord (early_step_room cap hx) z hz
  exact Nat.mul_le_mul (by omega) (by omega)

end A397205Lean.SearchProof
