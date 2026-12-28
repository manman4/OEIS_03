import A397205Lean.Complete

namespace A397205Lean.EarlySearch
open Finset Tail Masks

theorem bit_union (x y : ℕ) : values (x ||| y) = values x ∪ values y := by
  ext i
  cases i with
  | zero => simp [values]
  | succ j => simp

theorem add_mask {x y : ℕ} (d : Disjoint (values x) (values y)) :
    count (x ||| y) = count x + count y := by
  rw [count_eq,count_eq,count_eq,bit_union,card_union_of_disjoint d]

theorem update_pass {mask d : ℕ} {m : Move}
    (p : Path)
    (sub : ∀ v ∈ p, v.flags &&& mask = v.flags) :
    Pass ((d &&& mask) ||| forbid m.flags) p ↔ Pass (d ||| forbid m.flags) p := by
  unfold Pass
  apply forall_congr'
  intro v
  apply forall_congr'
  intro mem
  rw [Nat.and_or_distrib_left,Nat.and_or_distrib_left,(mask_filter (sub _ mem) d).1]

theorem union_covered {w n p d best : ℕ} {xs : List ℕ} {gs : Groups}
    {rs : Rows} {ps : List ℕ} {ms : Path} {s t : Side}
    (hi : n ≤ 97) (ord : Order n ps gs) (e : scan w = p::xs)
    (h : values w = singles n) (ev : Eval n p xs gs rs d s.card t.card best)
    (ok : Possible n d p xs gs ms) :
    (s ∪ collect Move.s ms).card * (t ∪ collect Move.t ms).card ≤ best := by
  have bound := ev.bound e h ms ((exact_iff hi ord e h).mpr ok)
  obtain ⟨l,r⟩ := totals (ready hi ord e h ok.1)
  rw [← l,← r] at bound
  exact le_trans (Nat.mul_le_mul (card_union_le ..) (card_union_le ..)) bound

end A397205Lean.EarlySearch
