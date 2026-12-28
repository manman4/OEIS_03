import A397205Lean.Prefix

namespace A397205Lean.Tail
open Finset Masks Slots

noncomputable def groups (n : ℕ) (mask : ℕ → ℕ) (ps : List ℕ) :=
  ps.map fun r => options n (mask r)

variable {w n p i : ℕ} {s t : Side} {ps xs : List ℕ} {mask : ℕ → ℕ}

def Labels (n : ℕ) (mask : ℕ → ℕ) (ps : List ℕ) :=
  ∀ r ∈ ps, r ∈ primes n ∧ Outer n r ∧ Ordinary n r (mask r)

theorem ordered (labs : Labels n mask ps) (nd : ps.Nodup) :
    Order n ps (groups n mask ps) := by
  induction ps with
  | nil => exact .empty
  | cons r rs ih =>
    obtain ⟨a,b,c⟩ := labs r List.mem_cons_self
    obtain ⟨fresh,rest⟩ := List.nodup_cons.mp nd
    exact .next fresh (options_row a b c)
      (ih (fun _ hu => labs _ (List.mem_cons_of_mem _ hu)) rest)

def pieces (s u : Side) (ps : List ℕ) (z : Side) :=
  ∀ x, x ∈ z ↔ (x ∈ s ∧ ∃ r ∈ ps, r ∣ x) ∨ x ∈ u

theorem pieces_step {u a b : Side} {r : ℕ} (tail : pieces s u ps b)
    (inc : s ⊆ box n) (out : Outer n r) (ord : Ordinary n r w) (eq : a = s ∩ values w) :
    pieces s u (r::ps) (a ∪ b) := by
  intro x
  have head : x ∈ a ↔ x ∈ s ∧ r ∣ x := by
    rw [eq,mem_inter,ord x,← out.coefficients]
    exact ⟨fun h => ⟨h.1,h.2.2⟩,fun h => ⟨h.1,inc h.1,h.2⟩⟩
  have ex : (∃ q ∈ r::ps, q ∣ x) ↔ r ∣ x ∨ ∃ q ∈ ps, q ∣ x := by
    constructor
    · rintro ⟨q,h,b⟩
      rcases List.mem_cons.mp h with rfl|e
      · exact Or.inl b
      · exact Or.inr ⟨_,e,b⟩
    · rintro (a|⟨q,h,b⟩)
      · exact ⟨_,List.mem_cons_self,a⟩
      · exact ⟨q,List.mem_cons_of_mem _ h,b⟩
  rw [mem_union,head,tail x,ex]
  constructor
  · rintro (⟨a,b⟩|⟨a,b⟩|c)
    · exact Or.inl ⟨a,Or.inl b⟩
    · exact Or.inl ⟨a,Or.inr b⟩
    · exact Or.inr c
  · rintro (⟨a,b|b⟩|c)
    · exact Or.inl ⟨a,b⟩
    · exact Or.inr (Or.inl ⟨a,b⟩)
    · exact Or.inr (Or.inr c)

theorem decompose (labs : Labels n mask ps) (normal : Normal n p s t)
    (large : Large n p) (hi : i ≤ xs.length) :
    ∃ ms, Shape (endings p xs) (groups n mask ps) ms ∧
      pieces s (Allocation.left p xs i) ps (collect Move.s ms) ∧
      pieces t (Allocation.right p xs i) ps (collect Move.t ms) := by
  induction ps with
  | nil =>
    refine ⟨[terminal p xs i],.stop (endings_mem.mpr ⟨i,hi,rfl⟩),?_,?_⟩ <;>
      simp [pieces,collect,terminal]
  | cons r rs ih =>
    obtain ⟨hp,out,ord⟩ := labs _ List.mem_cons_self
    obtain ⟨ms,shape,l,b⟩ := ih (fun _ hu => labs _ (List.mem_cons_of_mem _ hu))
    have f := normal.1.1
    have d : Disjoint (s ∩ values (mask r)) (t ∩ values (mask r)) := by
      apply disjoint_left.mpr
      intro x hx hy
      have eq := mem_inter.mpr ⟨(mem_inter.mp hx).1,(mem_inter.mp hy).1⟩
      rw [normal.common,mem_singleton] at eq
      subst x
      have dv := (out.coefficients.mpr ((ord p).mp (mem_inter.mp hx).2)).2
      have same := (Nat.prime_dvd_prime_iff_eq out.1 large.prime).mp dv
      have := large.half
      have := (primes_mem.mp hp).2
      omega
    obtain ⟨v,hv,a,c⟩ := options_cover inter_subset_right inter_subset_right d
      (f.valid.restrict inter_subset_left inter_subset_left) n
    exact ⟨v::ms,.step hv shape,pieces_step l f.left out ord a,pieces_step b f.right out ord c⟩

end A397205Lean.Tail
