import A397205Lean.Normalize

/-! Once a large prime is fixed, all remaining singleton groups can be
allocated independently. Only the two counts matter. -/
namespace A397205Lean
open Finset
variable {n p : ℕ} {s t u v : Side}

def singles (n : ℕ) : Side := (box n).filter (fun q => q.Prime ∧ n < 2*q)

@[simp] theorem mem_singles : p ∈ singles n ↔ Large n p := by
  simp only [singles,mem_filter,mem_box]
  exact ⟨fun h => ⟨h.2.1,h.1.2,h.2.2⟩,fun h => ⟨⟨h.prime.pos,h.le⟩,h.prime,h.half⟩⟩

theorem Feasible.addSingles (h : Feasible n s t) (hu : u ⊆ singles n)
    (hd : Disjoint u t) : Feasible n (s ∪ u) t := by
  induction u using Finset.induction_on with
  | empty => simpa
  | @insert q u _ ih =>
    rw [insert_subset_iff] at hu
    rw [disjoint_insert_left] at hd
    rw [union_insert]
    exact (ih hu.2 hd.2).addLeft (mem_singles.mp hu.1) (fun e => (hd.1 e).elim)

theorem Feasible.allocate (h : Feasible n s t) (hu : u ⊆ singles n)
    (hv : v ⊆ singles n) (hut : Disjoint u t) (hvs : Disjoint v s)
    (huv : Disjoint u v) : Feasible n (s ∪ u) (t ∪ v) :=
  ((h.addSingles hu hut).swap.addSingles hv
    (disjoint_union_right.mpr ⟨hvs,huv.symm⟩)).swap

def Normal (n p : ℕ) (s t : Side) : Prop :=
  Shared n p s t ∧ singles n ⊆ s ∪ t

theorem Shared.fill (h : Shared n p s t) :
    ∃ u v, Normal n p u v ∧ s.card ≤ u.card ∧ t.card ≤ v.card := by
  let r := singles n \ (s ∪ t)
  have d : Disjoint r t := disjoint_left.mpr fun _ hx ht =>
    (mem_sdiff.mp hx).2 (mem_union_right _ ht)
  have f := h.1.addSingles (u:=r) sdiff_subset d
  refine ⟨_,_,⟨⟨f,mem_union_left _ h.2.1,h.2.2⟩,?_⟩,card_le_card subset_union_left,le_rfl⟩
  intro x hx
  by_cases e : x ∈ s ∪ t
  · exact (union_subset_union subset_union_left (Subset.refl t)) e
  · exact mem_union_left _ (mem_union_right _ (mem_sdiff.mpr ⟨hx,e⟩))

theorem normal_attained (hp : Large n p) :
    ∃ s t, Normal n p s t ∧ s.card * t.card = a n := by
  obtain ⟨s,t,h,e⟩ := attained n
  obtain ⟨u,v,hu,a₁,b₁⟩ := h.normalize hp
  obtain ⟨x,y,hx,a₂,b₂⟩ := hu.fill
  exact ⟨x,y,hx,le_antisymm hx.1.1.le_a
    (e ▸ Nat.mul_le_mul (a₁.trans a₂) (b₁.trans b₂))⟩

theorem Normal.swap (h : Normal n p s t) : Normal n p t s :=
  ⟨⟨h.1.1.swap,h.1.2.2,h.1.2.1⟩,by rw [union_comm]; exact h.2⟩

theorem Normal.common (h : Normal n p s t) : s ∩ t = {p} := by
  have hmem : p ∈ s ∩ t := mem_inter.mpr h.1.2
  exact eq_singleton_iff_unique_mem.mpr
    ⟨hmem,fun _ hx => card_le_one.mp h.1.1.valid.common_le_one _ hx _ hmem⟩

theorem orient (h : Normal n p s t) (x : ℕ) (hx : x ∈ s ∪ t) :
    ∃ u v, Normal n p u v ∧ x ∈ u ∧ u.card * v.card = s.card * t.card ∧
      u ∪ v = s ∪ t := by
  rcases mem_union.mp hx with hs | ht
  · exact ⟨s,t,h,hs,rfl,rfl⟩
  · exact ⟨t,s,h.swap,ht,mul_comm ..,union_comm ..⟩

/-- Allocation sizes and validity for any split of the non-shared primes.
The base pair already includes the shared prime and no other large prime. -/
theorem Shared.split (h : Shared n p s t)
    (base : Disjoint (s ∪ t) ((singles n).erase p))
    (split : u ∪ v = (singles n).erase p) (d : Disjoint u v) :
    Normal n p (s ∪ u) (t ∪ v) ∧
    (s ∪ u).card = s.card + u.card ∧ (t ∪ v).card = t.card + v.card := by
  rw [← split, disjoint_union_left] at base
  obtain ⟨a₁,a₂⟩ := disjoint_union_right.mp base.1
  obtain ⟨b₁,b₂⟩ := disjoint_union_right.mp base.2
  have sub : u ∪ v ⊆ singles n := split ▸ erase_subset _ _
  have f := h.1.allocate (subset_union_left.trans sub) (subset_union_right.trans sub)
    b₁.symm a₂.symm d
  refine ⟨⟨⟨f,mem_union_left _ h.2.1,mem_union_left _ h.2.2⟩,?_⟩,
    card_union_of_disjoint a₁,card_union_of_disjoint b₂⟩
  intro x hx
  by_cases e : x=p
  · subst x
    exact mem_union_left _ (mem_union_left _ h.2.1)
  have hx' : x ∈ u ∪ v := by rw [split]; exact mem_erase.mpr ⟨e,hx⟩
  exact union_subset_union subset_union_right subset_union_right hx'

end A397205Lean

