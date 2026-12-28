import A397205Lean.Divide

namespace A397205Lean.Tail
open Finset Masks Slots
variable {s t u z : Side} {n p w : ℕ} {xs : List ℕ}

theorem no_factor (hx : p ∈ singles n) {x} (mem : x ∈ box n) (dv : p ∣ x) :
    x ∈ singles n := by rw [(mem_singles.mp hx).only mem dv]; exact hx

theorem outside {x} (mem : x ∈ box n) (notS : x ∉ singles n) :
    x ∈ coreSet n ∨ ∃ r ∈ primes n, r ∣ x := by
  by_cases c : x ∈ coreSet n
  · exact .inl c
  rw [mem_core,not_and] at c
  by_contra h
  exact c mem fun r hr dv => h (.inr ⟨r,ordinary_list.mpr
    ⟨hr,fun e => notS (no_factor e mem dv)⟩,dv⟩)

theorem piece_union (mem : s ⊆ box n) (base : p ∈ s)
    (parts : pieces s (insert p u) (primes n) z) :
    (s ∩ coreSet n) ∪ z = (s \ (singles n).erase p) ∪ u := by
  have good (x) (r) (hr : r ∈ primes n) (dv : r ∣ x) :
      x ∉ singles n := by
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
    · refine Or.inl ⟨hx,fun a => ?_⟩
      have b := a.2
      rw [singles_eq] at b
      exact (mem_core.mp c).2 _ (mem_filter.mp b).1 (dvd_refl _)
    · exact Or.inl ⟨hx,fun a => good x r hr dv a.2⟩
    · subst x
      exact Or.inl ⟨base,fun a => a.1 rfl⟩
    · exact .inr hu
  · rintro (⟨hx,out⟩|hu)
    · by_cases eq : x = p
      · exact .inr (.inr (.inl eq))
      rcases outside (mem hx) (fun a => out ⟨eq,a⟩) with c|a
      · exact .inl ⟨hx,c⟩
      · exact .inr (.inl ⟨hx,a⟩)
    · exact .inr (.inr (.inr hu))

end A397205Lean.Tail
