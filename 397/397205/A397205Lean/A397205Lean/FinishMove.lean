import A397205Lean.Realize

namespace A397205Lean.Tail
open Finset Allocation
variable {n p w i : ℕ} {xs : List ℕ} {m : Move}

def terminal (p : ℕ) (xs : List ℕ) (i : ℕ) : Move :=
  ⟨Allocation.left p xs i, Allocation.right p xs i, 0⟩

def endings (p : ℕ) (xs : List ℕ) : List Move :=
  (List.range (xs.length+1)).map (terminal p xs)

theorem endings_mem {v : Move} :
    v ∈ endings p xs ↔ ∃ j ≤ xs.length, terminal p xs j = v := by
  simp [endings,Nat.lt_succ_iff]

theorem last_pair (e : Masks.scan w = p::xs) (h : Masks.values w = singles n)
    (hi : i ≤ xs.length) (a : Block n m)
    (away : Disjoint (m.s ∪ m.t) (singles n)) :
    Test n m (terminal p xs i) := by
  obtain ⟨hp,_,tail,nd,_⟩ := head e h
  obtain ⟨un,d,_,_⟩ := cut nd hi
  have sub : (xs.take i).toFinset ∪ (xs.drop i).toFinset ⊆ singles n := by
    rw [un,tail]
    exact erase_subset ..
  constructor
  · intro x hx y hy same
    have hy' : y ∈ singles n := by
      simp only [terminal,Allocation.left,Allocation.right,mem_union,mem_insert] at hy
      rcases hy with (rfl|l)|(rfl|r)
      · exact mem_singles.mpr hp
      · exact sub (mem_union_left _ l)
      · exact mem_singles.mpr hp
      · exact sub (mem_union_right _ r)
    have q := mem_singles.mp hy'
    have big := q.half
    have out : Outer n y := ⟨q.prime,by
      have := big.trans_le (Nat.mul_le_mul_right y q.prime.two_le)
      omega⟩
    have eq := q.only (union_subset a.1.left a.1.right hx) ((same y out).mpr (dvd_refl _))
    exact disjoint_left.mp away hx (eq.symm ▸ hy')
  · refine ⟨fun _ => by simp [Clear,terminal],fun _ => ?_⟩
    have f : Shared n p (insert p m.s) (insert p m.t) :=
      ⟨a.1.share hp a.2.1,by simp,by simp⟩
    have base : Disjoint (insert p m.s ∪ insert p m.t) ((singles n).erase p) := by
      rw [insert_union,union_insert,insert_idem]
      exact disjoint_insert_left.mpr ⟨by simp,away.mono_right (erase_subset ..)⟩
    have v := (f.split base (un.trans tail) d).1.1.1.valid
    simpa only [PairOK,terminal,Allocation.left,Allocation.right,union_insert,insert_union] using v

end A397205Lean.Tail
