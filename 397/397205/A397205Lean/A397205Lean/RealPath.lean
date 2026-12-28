import A397205Lean.Residual
import A397205Lean.LinkPath

namespace A397205Lean.Tail
open Finset Slots Masks Crossing
variable {n p d w : ℕ} {s t a b : Side} {mask : ℕ → ℕ}
  {xs ps : List ℕ} {gs : Groups} {ms : Path}

def Allows (n : ℕ) (a b : Side) (d : ℕ) :=
  ∀ r g m, RowFor n r g → m ∈ g →
    Valid (a ∪ m.s) (b ∪ m.t) → m.flags &&& d = 0

theorem Allows.pass (ok : Allows n a b d) (ord : Order n ps gs)
    (shape : Shape (endings p xs) gs ms)
    (v : Valid (a ∪ collect Move.s ms) (b ∪ collect Move.t ms)) : Pass d ms := by
  induction ord generalizing ms with
  | empty =>
    cases shape with
    | stop mem =>
      obtain ⟨i,t,rfl⟩ := endings_mem.mp mem
      simp [Pass,Tail.terminal]
  | next _ row _ ih =>
    cases shape with
    | step mem rest =>
      rw [collect,collect] at v
      intro m hm
      rcases List.mem_cons.mp hm with rfl|hm
      · exact ok _ _ _ row mem (v.restrict
          (union_subset_union (Subset.refl _) subset_union_left)
          (union_subset_union (Subset.refl _) subset_union_left))
      · exact ih rest (v.restrict (union_subset_union (Subset.refl _) subset_union_right)
          (union_subset_union (Subset.refl _) subset_union_right)) m hm

theorem encode (sub : s ⊆ box n) : ∃ x, values x = s := by
  apply encode_subset (m:=2^n-1)
  intro x hx
  obtain ⟨lo,hi⟩ := mem_box.mp (sub hx)
  cases x with
  | zero => omega
  | succ i => rw [succ_mem_values,Nat.testBit_two_pow_sub_one,decide_eq_true_eq]; omega

theorem residual_allows (lo : 49 ≤ n) (hi : n ≤ 97)
    (inc : a ∪ b ⊆ residual n) (dis : Disjoint a b)
    (den : Denies n a b d) : Allows n a b d := by
  intro r g m row mem good
  have sub : a ∪ b ⊆ box n := fun _ hx => (residual_mem.mp (inc hx)).1.1
  obtain ⟨u,l⟩ := encode (subset_union_left.trans sub)
  obtain ⟨v,k⟩ := encode (subset_union_right.trans sub)
  let z : Move := ⟨a,b,profile (lookup n) u v⟩
  have block : Block n z := ⟨⟨subset_union_left.trans sub,subset_union_right.trans sub,
    good.restrict subset_union_left subset_union_left⟩,dis,u,v,l,k,rfl⟩
  have free : Free r (a ∪ b) := fun _ hx =>
    (residual_mem.mp (inc hx)).1.2 r ((outer_mem hi).mpr ⟨row.1,row.2.1⟩)
  exact (exact_pass lo row mem (ordinary_denies hi block) den).mp
    ((ordinary_pair hi row.1 row.2.1 block (row.2.2 m mem).1 free (row.2.2 m mem).2).2.mp good)

theorem restore (hi : n ≤ 97) (all : ∀ r ∈ outerList n, Ordinary n r (mask r))
    (e : scan w = p::xs) (h : values w = singles n) (normal : Normal n p s t)
    (l : a = s ∩ residual n) (r : b = t ∩ residual n) (ok : Allows n a b d) :
    ∃ qs, Legal (endings p xs) (groups n mask (outerList n)) d qs ∧
      s.card ≤ a.card+left qs ∧ t.card ≤ b.card+right qs := by
  have labs := outer_order hi all
  have ord := ordered labs (outer_nd n)
  obtain ⟨i,hi',norm,sz,tz⟩ := repartition e h normal
  obtain ⟨qs,shape,x,y⟩ := decompose labs normal (Allocation.head e h).1 hi'
  have f := normal.1.1
  have L := residual_union f.left normal.1.2.1 (u:=(xs.take i).toFinset) x
  have R := residual_union f.right normal.1.2.2 (u:=(xs.drop i).toFinset) y
  rw [← l] at L
  rw [← r] at R
  have valid : Valid (a ∪ collect Move.s qs) (b ∪ collect Move.t qs) := by
    rw [L,R]
    exact norm.1.1.valid
  have real : Real n d qs := ⟨⟨(subset_union_right.trans (L.symm ▸ norm.1.1.left)),
    (subset_union_right.trans (R.symm ▸ norm.1.1.right)),
    valid.restrict subset_union_right subset_union_right⟩,ok.pass ord shape valid⟩
  have t' := totals (ready hi ord e h shape)
  refine ⟨qs,(exact_iff hi ord e h).mpr ⟨shape,real⟩,?_,?_⟩
  · rw [← t'.1,← sz,← L]
    exact card_union_le ..
  · rw [← t'.2,← tz,← R]
    exact card_union_le ..

end A397205Lean.Tail
