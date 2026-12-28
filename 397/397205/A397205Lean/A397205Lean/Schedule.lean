import A397205Lean.Combine
import A397205Lean.Options

namespace A397205Lean.Tail
open Finset Masks Slots

def RowFor (n p : ℕ) (g : List Move) :=
  p ∈ primes n ∧ Outer n p ∧ ∀ m ∈ g, Block n m ∧ Tagged p m

inductive Order (n : ℕ) : List ℕ → Groups → Prop
  | empty : Order n [] []
  | next {p ps g gs} (fresh : p ∉ ps) (row : RowFor n p g) (rest : Order n ps gs) :
      Order n (p::ps) (g::gs)

variable {w n p q : ℕ} {ps xs : List ℕ} {g : List Move} {gs : Groups}
  {m : Move} {ms : Path}

theorem no_single (row : RowFor n p g) (hm : m ∈ g) :
    Disjoint (m.s ∪ m.t) (singles n) := by
  obtain ⟨hp,out,h⟩ := row
  apply disjoint_left.mpr
  intro x hx hx'
  have prime := mem_singles.mp hx'
  have eq := (Nat.prime_dvd_prime_iff_eq out.1 prime.prime).mp ((h m hm).2 x hx)
  have := (primes_mem.mp hp).2
  have := prime.half
  omega

theorem between (hi : n ≤ 97) (row : RowFor n p g) (hm : m ∈ g)
    (ord : Order n ps gs) (fresh : p ∉ ps)
    (e : scan w = q::xs) (h : values w = singles n)
    (shape : Shape (endings q xs) gs ms) :
    ∀ u ∈ ms, Test n m u := by
  induction ord generalizing ms with
  | empty =>
    cases shape with
    | stop mem =>
      obtain ⟨i,hi',rfl⟩ := endings_mem.mp mem
      simpa using last_pair e h hi' (row.2.2 m hm).1 (no_single row hm)
  | @next r rs a as' _ b _ ih =>
    cases shape with
    | step mem rest =>
      rw [List.mem_cons,not_or] at fresh
      obtain ⟨ne,fresh⟩ := fresh
      intro u hu
      rcases List.mem_cons.mp hu with rfl|hu
      · refine ordinary_pair hi b.1 b.2.1 (row.2.2 m hm).1 (b.2.2 _ mem).1
          ?_ (b.2.2 _ mem).2
        intro x hx div
        have v := (row.2.2 m hm).1.1
        exact ne (row.2.1.unique b.2.1 hi (union_subset v.left v.right hx)
          ((row.2.2 m hm).2 x hx) div)
      · exact ih fresh rest u hu

theorem ready (hi : n ≤ 97) (ord : Order n ps gs)
    (e : scan w = q::xs) (h : values w = singles n)
    (shape : Shape (endings q xs) gs ms) : Ready n ms := by
  induction ord generalizing ms with
  | empty =>
    cases shape with
    | stop mem =>
      obtain ⟨i,b,rfl⟩ := endings_mem.mp mem
      exact ⟨by simpa [terminal] using (Allocation.realize e h b).1.1,by simp⟩
  | next fresh row ord ih =>
    cases shape with
    | step mem rest =>
      obtain ⟨all,ok⟩ := ih rest
      refine ⟨?_,List.pairwise_cons.mpr ⟨between hi row mem ord fresh e h rest,ok⟩⟩
      intro u hu
      rcases List.mem_cons.mp hu with rfl|hu
      · exact (row.2.2 _ mem).1.1
      · exact all _ hu

end A397205Lean.Tail
