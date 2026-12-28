import A397205Lean.Reassemble

namespace A397205Lean.Tail
open Finset Masks Slots
variable {n p w : ℕ} {xs : List ℕ} {mask : ℕ → ℕ} {s t : Side} {m : Move}

/-- When seven has no options, every nonsingleton label is ordinary.
The core remains unchanged even when the singleton primes are redistributed. -/
theorem no_seven (lo : n < 49) (all : ∀ r ∈ primes n, Ordinary n r (mask r))
    (e : scan w = p::xs) (h : values w = singles n) (normal : Normal n p s t)
    (a : Block n m) (l : m.s = s ∩ coreSet n) (r : m.t = t ∩ coreSet n) :
    ∃ qs ∈ run (endings p xs) (groups n mask (primes n)) (forbid m.flags),
      Feasible n (collect Move.s (m::qs)) (collect Move.t (m::qs)) ∧
      s.card ≤ (collect Move.s (m::qs)).card ∧
      t.card ≤ (collect Move.t (m::qs)).card := by
  have hi : n ≤ 97 := by omega
  have c : m.s ∪ m.t ⊆ coreSet n := by
    rw [l,r]
    exact union_subset inter_subset_right inter_subset_right
  have labs : Labels n mask (primes n) := fun j hj =>
    ⟨hj,((selected_small lo).mp (primes_mem.mp hj).1).2,all j hj⟩
  have nd : (primes n).Nodup := (prime_order n).2.filter _
  have ord := ordered labs nd
  obtain ⟨i,hi',newS,sz,tz⟩ := repartition e h normal
  have large := (Allocation.head e h).1
  obtain ⟨ms,shape,x,y⟩ := decompose labs normal large hi'
  have f := normal.1.1
  have L := piece_union f.left normal.1.2.1 (u:=(xs.take i).toFinset) x
  have R := piece_union f.right normal.1.2.2 (u:=(xs.drop i).toFinset) y
  have fit : Feasible n (collect Move.s (m::ms)) (collect Move.t (m::ms)) := by
    rw [collect,collect,l,r,L,R]
    exact newS.1.1
  have ok := (core_iff hi ord e h a c shape).mp fit
  obtain ⟨qs,mem,good,b₁,b₂⟩ := complete hi ord e h ok
  refine ⟨qs,mem,(core_iff hi ord e h a c good.1).mpr good,?_⟩
  have old := totals (core_ready hi ord e h a c shape)
  have result := totals (core_ready hi ord e h a c good.1)
  rw [collect,collect,l,r,L,R,sz,tz] at old
  obtain ⟨lx,rx⟩ := totals (ready hi ord e h shape)
  obtain ⟨ly,ry⟩ := totals (ready hi ord e h good.1)
  rw [lx,ly] at b₁
  rw [rx,ry] at b₂
  rw [result.1,result.2,old.1,old.2]
  exact ⟨Nat.add_le_add_left b₁ m.s.card,Nat.add_le_add_left b₂ m.t.card⟩

end A397205Lean.Tail
