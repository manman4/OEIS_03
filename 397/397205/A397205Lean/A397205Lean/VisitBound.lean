import A397205Lean.VisitState
import A397205Lean.StageBounds
import A397205Lean.Levels

namespace A397205Lean.Visit
open Slots Masks Finset Profiles Relaxation
variable {n len i skip h k : ℕ} {order : ℕ → ℕ} {xs : List Pair} {s t : Reg}

theorem main_sub {a b u v : Side} (old : Main n a b h) (new : Main n u v k)
    (l : a ⊆ u) (r : b ⊆ v) : h &&& k = h := by
  apply fields_subset
  intro j lane m
  obtain ⟨z,mem,e,x,y,lt,p,eq⟩ := (old j lane).mp m
  refine (new j lane).mpr ⟨z,mem,e,x,y,lt,?_,eq⟩
  cases lane with
  | ss => exact ⟨l p.1,l p.2⟩
  | tt => exact ⟨r p.1,r p.2⟩
  | st => exact ⟨l p.1,r p.2⟩
  | ts => exact ⟨r p.1,l p.2⟩

theorem forbid_sub (eq : h &&& k = h) : Sub (forbid h) (forbid k) := by
  have sub (j : ℕ) (b : h.testBit j = true) : k.testBit j = true := by
    have e := congrArg (fun m : ℕ => m.testBit j) eq
    simpa [b] using e
  intro j b
  simp only [forbid,Nat.testBit_or,Nat.testBit_shiftLeft,Nat.testBit_shiftRight,
    Nat.testBit_and,Bool.or_eq_true,Bool.and_eq_true] at b ⊢
  rcases b with ((⟨a,b,c⟩|⟨b,c⟩)|⟨b,c⟩)
  · exact .inl (.inl ⟨a,sub _ b,c⟩)
  · exact .inl (.inr ⟨sub _ b,c⟩)
  · exact .inr ⟨sub _ b,c⟩

/-- The third coordinate of the fill table is the number still
available after subtracting both populations from core minus skipped. -/
theorem Inv.cut (inv : Inv n order xs i skip s t h) (lay : Layout n len order)
    (le : i ≤ len) {a b : Side} (final : Main n a b k) (l : s.set ⊆ a) (r : t.set ⊆ b)
    (room : (a \ s.set).card + (b \ t.set).card ≤ len-i)
    {lastLen x y value best u v : ℕ} {gs : List Group}
    (ord : ∀ g ∈ gs, g.Pairwise desc)
    (path : Full lastLen gs (forbid k) u v)
    (hx : x ≤ a.card+u) (hy : y ≤ b.card+v)
    (score : value=x*y ∨ (49 ≤ n ∧ (value=(x+1)*y ∨ value=x*(y+1))))
    (cut : fill n (rows (last lastLen gs) (table forbid lastLen gs) (Profiles.low (forbid h)))
      (len-skip-((positions s.idx).card+(positions t.idx).card))
      (positions s.idx).card (positions t.idx).card ≤ best) : value ≤ best := by
  rw [← inv.l.number lay le,← inv.r.number lay le] at cut
  have sz := inv.size
  have ls := card_le_card l
  have rt := card_le_card r
  rw [card_sdiff_of_subset l,card_sdiff_of_subset r] at room
  exact core_cut (u:=a.card-s.set.card) (v:=b.card-t.set.card) ord path
    (forbid_sub (main_sub inv.ratios final l r)) (by omega) (by omega) (by omega) score cut

end A397205Lean.Visit
