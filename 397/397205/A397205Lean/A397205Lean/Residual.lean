import A397205Lean.NoSeven
import A397205Lean.Observable

namespace A397205Lean.Tail
open Finset Slots Masks
variable {n x p : ℕ} {ps : List ℕ} {s t u z : Side} {mask : ℕ → ℕ}

def outerList (n : ℕ) := (primes n).filter fun r => decide (n < 49 ∨ r ≠ 7)
def residual (n : ℕ) := removeMultiples (box n) (outerList n) \ singles n

theorem outer_mem (hi : n ≤ 97) :
    p ∈ outerList n ↔ p ∈ primes n ∧ Outer n p := by
  simp only [outerList,List.mem_filter,decide_eq_true_eq]
  by_cases lo : n < 49
  · exact ⟨fun h => ⟨h.1,((selected_small lo).mp (primes_mem.mp h.1).1).2⟩,
      fun h => ⟨h.1,.inl lo⟩⟩
  · constructor
    · rintro ⟨hp,e⟩
      exact ⟨hp,(((selected_large (by omega) hi).mp
        (primes_mem.mp hp).1).2).resolve_right (e.resolve_left lo)⟩
    · rintro ⟨hp,out⟩
      have := (out.2.resolve_left (by omega)).2
      exact ⟨hp,.inr (by omega)⟩

theorem outer_order (hi : n ≤ 97) (all : ∀ r ∈ outerList n, Ordinary n r (mask r)) :
    Labels n mask (outerList n) := by
  intro r hr
  obtain ⟨a,b⟩ := (outer_mem hi).mp hr
  exact ⟨a,b,all r hr⟩

theorem outer_nd (n : ℕ) : (outerList n).Nodup :=
  ((prime_order n).2.filter _).filter _

theorem residual_mem : x ∈ residual n ↔
    (x ∈ box n ∧ ∀ r ∈ outerList n, ¬r ∣ x) ∧ x ∉ singles n := by
  rw [residual,mem_sdiff,remove_spec]

theorem residual_small (lo : n < 49) : residual n = coreSet n := by
  ext x
  rw [residual_mem,mem_core]
  constructor
  · rintro ⟨⟨m,f⟩,a⟩
    refine ⟨m,fun r b d => ?_⟩
    by_cases h : r ∈ singles n
    · exact a (no_factor h m d)
    · exact f r (List.mem_filter.mpr ⟨ordinary_list.mpr ⟨b,h⟩,decide_eq_true (.inl lo)⟩) d
  · rintro ⟨m,f⟩
    refine ⟨⟨m,fun r b => f _ (primes_mem.mp (List.mem_filter.mp b).1).1⟩,?_⟩
    rw [singles_eq]
    exact fun e => f _ (mem_filter.mp e).1 (dvd_refl _)

theorem residual_large (lo : 49 ≤ n) (hi : n ≤ 97) :
    x ∈ residual n ↔ x ∈ box n ∧ Smooth 7 x := by
  rw [residual_mem,← residual_iff lo]
  constructor
  · rintro ⟨⟨m,f⟩,a⟩
    refine ⟨m,fun r b d => ?_⟩
    by_cases h : r ∈ singles n
    · exact a (no_factor h m d)
    have le := (Nat.le_of_dvd (mem_box.mp m).1 d).trans (mem_box.mp m).2
    exact f _ ((outer_mem hi).mpr ⟨ordinary_list.mpr
      ⟨(selected_large lo hi).mpr ⟨le,.inl b⟩,h⟩,b⟩) d
  · rintro ⟨m,f⟩
    refine ⟨⟨m,fun r b => f _ ((outer_mem hi).mp b).2⟩,?_⟩
    intro e
    have h := mem_singles.mp e
    have := h.half
    exact f _ ⟨h.prime,.inr ⟨lo,by omega⟩⟩ (dvd_refl _)

theorem residual_union (mem : s ⊆ box n) (base : p ∈ s)
    (parts : pieces s (insert p u) (outerList n) z) :
    (s ∩ residual n) ∪ z = (s \ (singles n).erase p) ∪ u := by
  have good (x) (r) (hr : r ∈ outerList n) (dv : r ∣ x) :
      x ∉ singles n := by
    have hr := (List.mem_filter.mp hr).1
    intro hs
    have large := mem_singles.mp hs
    have prime := (mem_filter.mp (primes_mem.mp hr).1).2.1
    have := (Nat.prime_dvd_prime_iff_eq prime large.prime).mp dv
    have := (primes_mem.mp hr).2
    have := large.half
    omega
  ext x
  rw [mem_union,mem_inter,parts,mem_insert,mem_union,mem_sdiff,mem_erase]
  constructor
  · rintro (⟨hx,c⟩|⟨hx,r,hr,dv⟩|eq|hu)
    · exact Or.inl ⟨hx,fun a => (residual_mem.mp c).2 a.2⟩
    · exact Or.inl ⟨hx,fun a => good x r hr dv a.2⟩
    · subst x
      exact Or.inl ⟨base,fun a => a.1 rfl⟩
    · exact .inr hu
  · rintro (⟨hx,out⟩|hu)
    · by_cases eq : x = p
      · exact .inr (.inr (.inl eq))
      by_cases c : ∃ r ∈ outerList n, r ∣ x
      · exact .inr (.inl ⟨hx,c⟩)
      · exact .inl ⟨hx,residual_mem.mpr ⟨⟨mem hx,fun r m d => c ⟨r,m,d⟩⟩,
          fun a => out ⟨eq,a⟩⟩⟩
    · exact .inr (.inr (.inr hu))

end A397205Lean.Tail
