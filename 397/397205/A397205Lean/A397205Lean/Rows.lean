import A397205Lean.Profiles
import A397205Lean.Allocation

/-! One relaxed transition. Rows are indexed by the prohibited profile and
the desired total on the left. A negative entry is never extended. -/
namespace A397205Lean.Profiles
abbrev Table := ℕ → ℕ → ℤ
abbrev Reach := ℕ → ℕ → ℕ → Prop

def Exact (t : Table) (r : Reach) :=
  ∀ d i, (-1 ≤ t d i) ∧ (∀ j : ℕ, t d i = ↑j → r d i j) ∧
    ∀ j, r d i j → (j : ℤ) ≤ t d i

def extend (ban : ℕ → ℕ) (xs : List Entry) (r : Reach) : Reach :=
  fun d i j => ∃ x ∈ xs, d &&& x.flags = 0 ∧
    ∃ u v, r (d ||| ban x.flags) u v ∧ i=u+x.left ∧ j=v+x.right

def gain (ban : ℕ → ℕ) (t : Table) (d i : ℕ) (x : Entry) :=
  let v := t (d ||| ban x.flags) (i-x.left)
  if d &&& x.flags = 0 ∧ x.left ≤ i ∧ 0 ≤ v then v + ↑x.right else -1

def peak (f : Entry → ℤ) : List Entry → ℤ
  | [] => -1
  | x::xs => max (f x) (peak f xs)

variable {xs : List Entry} {x : Entry} {f : Entry → ℤ}
  {t : Table} {r : Reach}

theorem peak_lower (f : Entry → ℤ) (xs : List Entry) : -1 ≤ peak f xs := by
  induction xs with
  | nil => exact le_rfl
  | cons x xs ih => exact ih.trans (le_max_right ..)

theorem peak_le (h : x ∈ xs) : f x ≤ peak f xs := by
  induction xs with
  | nil => simp at h
  | cons y ys ih =>
    rcases List.mem_cons.mp h with rfl|h
    · exact le_max_left ..
    · exact (ih h).trans (le_max_right ..)

theorem peak_source (h : 0 ≤ peak f xs) : ∃ x ∈ xs, f x = peak f xs := by
  induction xs with
  | nil => simp [peak] at h
  | cons y ys ih =>
    rw [peak] at h ⊢
    rcases le_total (peak f ys) (f y) with e|e
    · exact ⟨y,List.mem_cons_self,(max_eq_left e).symm⟩
    · rw [max_eq_right e] at h ⊢
      obtain ⟨x,hx,q⟩ := ih h
      exact ⟨x,List.mem_cons_of_mem _ hx,q⟩

def add (ban : ℕ → ℕ) (xs : List Entry) (t : Table) : Table :=
  fun d i => peak (gain ban t d i) (keep none xs)

theorem add_exact (ban : ℕ → ℕ) (ord : xs.Pairwise desc) (ht : Exact t r) :
    Exact (add ban xs t) (extend ban xs r) := by
  intro d i
  refine ⟨peak_lower ..,?_,?_⟩
  · intro j h
    unfold add at h
    obtain ⟨x,mem,e⟩ := peak_source (f:=gain ban t d i) (xs:=keep none xs) (by omega)
    rw [h] at e
    simp only [gain] at e
    split at e
    · next ok =>
      let v := t (d ||| ban x.flags) (i-x.left)
      refine ⟨x,keep_mem mem,ok.1,i-x.left,v.toNat,
        (ht _ _).2.1 _ ?_,by omega,?_⟩ <;> unfold v <;> omega
    · omega
  · rintro j ⟨x,hx,ok,u,v,hv,rfl,rfl⟩
    obtain ⟨y,hy,eq,le⟩ := keep_best ord hx (prev:=none) (by simp)
    simp only [key,Prod.mk.injEq] at eq
    refine le_trans ?_ (peak_le (f:=gain ban t d (u+x.left)) hy)
    have k := (ht _ _).2.2 v hv
    simp only [gain,eq.1,eq.2,Nat.add_sub_cancel]
    rw [if_pos ⟨ok,by omega,by omega⟩]
    omega

end A397205Lean.Profiles
