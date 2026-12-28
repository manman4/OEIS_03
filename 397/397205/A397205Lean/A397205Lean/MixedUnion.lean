import A397205Lean.Crossing

namespace A397205Lean.Crossing
open Finset Slots Masks
variable {s t u v : Side} {z : Pair} {n x y : ℕ} {a : Lane}

theorem direct_union :
    Direct (s ∪ u) (t ∪ v) z ↔ Direct s t z ∨ Direct u v z ∨ Direct s v z ∨ Direct u t z := by
  constructor
  · rintro ⟨x,hx,y,hy,p⟩
    rcases mem_union.mp hx with l|l <;> rcases mem_union.mp hy with r|r
    · exact .inl ⟨_,l,_,r,p⟩
    · exact .inr (.inr (.inl ⟨_,l,_,r,p⟩))
    · exact .inr (.inr (.inr ⟨_,l,_,r,p⟩))
    · exact .inr (.inl ⟨_,l,_,r,p⟩)
  · rintro (⟨x,l,y,r,p⟩|⟨x,l,y,r,p⟩|⟨x,l,y,r,p⟩|⟨x,l,y,r,p⟩)
    · exact ⟨_,mem_union_left _ l,_,mem_union_left _ r,p⟩
    · exact ⟨_,mem_union_right _ l,_,mem_union_right _ r,p⟩
    · exact ⟨_,mem_union_left _ l,_,mem_union_right _ r,p⟩
    · exact ⟨_,mem_union_right _ l,_,mem_union_left _ r,p⟩

def larger (s t : Side) : Lane → Side
  | .ss | .st => s
  | .tt | .ts => t
def smaller (s t : Side) : Lane → Side
  | .ss | .ts => s
  | .tt | .st => t

theorem direct_has : has s t a z ↔ Direct (larger s t a) (smaller s t a) z := by
  constructor
  · rintro ⟨x,y,l,p,e⟩
    cases a <;> exact ⟨x,p.1,y,p.2,l,e⟩
  · rintro ⟨x,l,y,r,p,e⟩
    cases a <;> exact ⟨x,y,p,⟨l,r⟩,e⟩

theorem union_has (m : z ∈ entries n) :
    has (s ∪ u) (t ∪ v) a z ↔ has s t a z ∨ has u v a z ∨ Mix s t u v a z := by
  rw [mix_cases m]
  cases a <;> simp [direct_has,larger,smaller,direct_union]

theorem read_lookup (m : z ∈ entries n) :
    field (lookup n x y) (rank n z) .ss ↔ label x y = z := by
  rw [first_bit]
  exact ⟨fun e => slot_inj e.1 m e.2,fun e => by rw [e]; exact ⟨m,rfl⟩⟩

theorem swap_mix (m : z ∈ entries n) : Mix s t u v a z ↔ Mix u v s t a z := by
  rw [mix_cases m,mix_cases m]
  cases a <;> simp [or_comm]

end A397205Lean.Crossing
