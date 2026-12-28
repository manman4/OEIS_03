import A397205Lean.Collect

namespace A397205Lean.Tail
open Masks Finset

def Pass (d : ℕ) (ms : Path) := ∀ m ∈ ms, m.flags &&& d = 0

def Clear (m u : Move) := u.flags &&& forbid m.flags = 0

variable {ms : Path} {n d : ℕ} {m : Move}

theorem pass_step :
    Pass d (m::ms) ∧ (m::ms).Pairwise Clear ↔
      m.flags &&& d = 0 ∧ Pass (d ||| forbid m.flags) ms ∧ ms.Pairwise Clear := by
  rw [List.pairwise_cons]
  constructor
  · rintro ⟨h,all,t⟩
    refine ⟨h _ List.mem_cons_self,?_,t⟩
    intro u hu
    rw [Nat.and_or_distrib_left,h _ (List.mem_cons_of_mem _ hu),
      show u.flags &&& forbid m.flags = 0 from all _ hu,Nat.zero_or]
  · rintro ⟨ok,h,t⟩
    have both (u) (hu : u ∈ ms) : u.flags &&& d = 0 ∧ Clear m u := by
      have q := h _ hu
      rw [Nat.and_or_distrib_left] at q
      have zero {x y : ℕ} (eq : x ||| y = 0) : x = 0 ∧ y = 0 := by
        have b (i : ℕ) := congrArg (fun k : ℕ => k.testBit i) eq
        simp at b
        exact ⟨Nat.eq_of_testBit_eq fun i => by simpa using (b i).1,
          Nat.eq_of_testBit_eq fun i => by simpa using (b i).2⟩
      exact zero q
    refine ⟨?_,fun u hu => (both u hu).2,t⟩
    intro u hu
    rcases List.mem_cons.mp hu with rfl|e
    · exact ok
    · exact (both _ e).1

inductive Shape (last : List Move) : Groups → Path → Prop
  | stop {v} (mem : v ∈ last) : Shape last [] [v]
  | step {g gs v vs} (mem : v ∈ g) (rest : Shape last gs vs) :
      Shape last (g::gs) (v::vs)

variable {last : List Move} {gs : Groups}

theorem legal_iff (z : ∀ v ∈ last, v.flags = 0) :
    Legal last gs d ms ↔ Shape last gs ms ∧ Pass d ms ∧ ms.Pairwise Clear := by
  constructor
  · intro h
    induction h with
    | stop mem => exact ⟨.stop mem,by simp [Pass,z _ mem]⟩
    | step mem ok _ ih => exact ⟨.step mem ih.1,pass_step.mpr ⟨ok,ih.2⟩⟩
  · rintro ⟨shape,h⟩
    induction shape generalizing d with
    | stop mem => exact .stop mem
    | step mem _ ih =>
      obtain ⟨ok,rest⟩ := pass_step.mp h
      exact .step mem ok (ih rest)

end A397205Lean.Tail
