import A397205Lean.Generate

namespace A397205Lean.Tail
open Finset Masks Slots

variable {n p w : ℕ} {xs ps : List ℕ} {gs : Groups} {m : Move} {ms : Path}

/-- The core contains no selected prime as a divisor. -/
theorem before (hi : n ≤ 97) (ord : Order n ps gs)
    (e : scan w = p::xs) (h : values w = singles n)
    (a : Block n m) (c : m.s ∪ m.t ⊆ coreSet n)
    (shape : Shape (endings p xs) gs ms) : ∀ v ∈ ms, Test n m v := by
  induction ord generalizing ms with
  | empty =>
    cases shape with
    | stop mem =>
      obtain ⟨i,t,rfl⟩ := endings_mem.mp mem
      have d : Disjoint (m.s ∪ m.t) (singles n) := by
        rw [singles_eq]
        exact disjoint_left.mpr fun x hx hx' =>
          (mem_core.mp (c hx)).2 x (mem_filter.mp hx').1 (dvd_refl _)
      simpa using last_pair e h t a d
  | next _ row _ ih =>
    cases shape with
    | step mem rest =>
      intro v hv
      rcases List.mem_cons.mp hv with rfl|hv
      · exact ordinary_pair hi row.1 row.2.1 a (row.2.2 _ mem).1
          (fun _ hx => (mem_core.mp (c hx)).2 _ (primes_mem.mp row.1).1)
          (row.2.2 _ mem).2
      · exact ih rest v hv

theorem core_ready (hi : n ≤ 97) (ord : Order n ps gs)
    (e : scan w = p::xs) (h : values w = singles n)
    (a : Block n m) (c : m.s ∪ m.t ⊆ coreSet n)
    (shape : Shape (endings p xs) gs ms) : Ready n (m::ms) := by
  obtain ⟨all,t⟩ := ready hi ord e h shape
  refine ⟨?_, List.pairwise_cons.mpr ⟨before hi ord e h a c shape,t⟩⟩
  intro v hv
  rcases List.mem_cons.mp hv with rfl|hv
  · exact a.1
  · exact all v hv

theorem core_iff (hi : n ≤ 97) (ord : Order n ps gs)
    (e : scan w = p::xs) (h : values w = singles n)
    (a : Block n m) (c : m.s ∪ m.t ⊆ coreSet n)
    (shape : Shape (endings p xs) gs ms) :
    Feasible n (collect Move.s (m::ms)) (collect Move.t (m::ms)) ↔
      Possible n (forbid m.flags) p xs gs ms := by
  have eq := step_iff (d:=0) hi (core_ready hi ord e h a c shape)
  have pass : Pass 0 (m::ms) := by simp [Pass]
  rw [Possible,and_iff_right shape]
  simpa only [show Real n 0 (m::ms) ↔ _ from and_iff_left pass,
    Nat.and_zero,Nat.zero_or,true_and] using eq

end A397205Lean.Tail
