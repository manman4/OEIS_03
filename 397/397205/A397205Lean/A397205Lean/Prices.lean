import A397205Lean.Guard

namespace A397205Lean.SearchProof
open Finset Slots Masks Profiles EarlySearch Tail Crossing Relaxation

variable {n g u v s t best : ℕ} {A B : Side} {o : Option Bool} (D : Data n)

def adjust (x y : ℕ) (o : Option Bool) :=
  ((use49 o).card+x)*((other49 o).card+y)

def size (u s : ℕ) := (values u).card + (values s).card

noncomputable def costs (h f : ℕ) :=
  rows n (table forbid (singles n).card D.rs)
    (Profiles.low (forbid h) ||| Profiles.low (forbid f))

def branchCost (r : Row) (a b : ℕ) : Option Bool → ℕ
  | none => bestOmit r a b
  | some true => bestLeft r a b
  | some false => bestRight r a b

def peak (r : Row) (a b : ℕ) := max (bestLeft r a b) (bestRight r a b)

theorem branchCost_le (r : Row) (a b : ℕ) (o : Option Bool) : branchCost r a b o ≤ peak r a b := by
  cases o with
  | none => exact top_covers_omit r a b
  | some c => cases c <;> simp [branchCost,peak]

theorem price {qs : Path}
    (room : last (singles n).card D.rs ≤ n)
    (q : Split n g A B u v s t o)
    (info : PathInfo (A:=A) (B:=B) D (word n u v s t o) (A ∩ residual n) (B ∩ residual n) qs) :
    let h := profile (lookup n) u v
    let f := profile (lookup n) s t
    let a := size u s
    let b := size v t
    f &&& Profiles.low (forbid h) = 0 ∧
    A.card*B.card ≤ adjust (a+left qs) (b+right qs) o ∧
    adjust (a+left qs) (b+right qs) o ≤ branchCost (costs D h f) a b o := by
  obtain ⟨extra,eq⟩ := word_extra n u v s t o
  obtain ⟨_,path,x,y⟩ := info
  rw [eq] at path
  obtain ⟨filter,l,r,k⟩ := option_bounds D.sorted room q.clear path
    (sub_self _) (size u s) (size v t)
  refine ⟨filter,?_,?_⟩
  · rw [q.left] at x
    rw [q.right] at y
    have := card_union_le (use49 o) (zone u s)
    have := card_union_le (other49 o) (zone v t)
    have a : (zone u s).card ≤ (values s).card + (values u).card := card_union_le ..
    have b : (zone v t).card ≤ (values t).card + (values v).card := card_union_le ..
    unfold adjust size
    exact Nat.mul_le_mul (by omega) (by omega)
  · cases o with
    | none => simpa [adjust,use49,other49,branchCost,costs] using k
    | some c =>
      cases c
      · simpa [adjust,use49,other49,place,branchCost,costs,add_comm 1] using r
      · simpa [adjust,use49,other49,place,branchCost,costs,add_comm 1] using l

end A397205Lean.SearchProof
