import A397205Lean.Delta
import A397205Lean.Chunks

namespace A397205Lean.Visit
open Finset Slots Masks
variable {n x f h g : ℕ} {s t : Side} {xs : List Pair}

private theorem merge {a b c : Lane} {p q r : Pair → Prop} {k : ℕ} :
    ((∃ z ∈ entries n, rank n z = k ∧ p z) ∨
     (a=b ∧ ∃ z ∈ entries n, rank n z = k ∧ q z) ∨
     (a=c ∧ ∃ z ∈ entries n, rank n z = k ∧ r z)) ↔
      ∃ z ∈ entries n, rank n z = k ∧ (p z ∨ a=b ∧ q z ∨ a=c ∧ r z) := by
  constructor
  · rintro (⟨z,m,e,v⟩|⟨l,z,m,e,v⟩|⟨l,z,m,e,v⟩)
    · exact ⟨z,m,e,.inl v⟩
    · exact ⟨z,m,e,.inr (.inl ⟨l,v⟩)⟩
    · exact ⟨z,m,e,.inr (.inr ⟨l,v⟩)⟩
  · rintro ⟨z,m,e,v|⟨l,v⟩|⟨l,v⟩⟩
    · exact .inl ⟨z,m,e,v⟩
    · exact .inr (.inl ⟨l,z,m,e,v⟩)
    · exact .inr (.inr ⟨l,z,m,e,v⟩)

theorem update_left (es : Earlier x s) (et : Earlier x t) (old : Main n s t h)
    (l : Links n x s f) (r : Links n x t g) :
    Main n (insert x s) t (h ||| (f ||| (g <<< 2))) := by
  intro k a
  have u := r.shift k a .st
  rw [show offset .st = 2 from rfl] at u
  rw [field_or,field_or,old,l,u]
  simp only [delta_left es et]
  exact merge

theorem update_right (es : Earlier x s) (et : Earlier x t) (old : Main n s t h)
    (l : Links n x s f) (r : Links n x t g) :
    Main n s (insert x t) (h ||| ((g <<< 1) ||| (f <<< 3))) := by
  intro k a
  have u := r.shift k a .tt
  have v := l.shift k a .ts
  rw [show offset .tt = 1 from rfl] at u
  rw [show offset .ts = 3 from rfl] at v
  rw [field_or,field_or,old,u,v]
  simp only [delta_right es et]
  exact merge

theorem update_extra (a : Earlier x s) (old : ExtraWord xs (Old s) f)
    (add : ExtraWord xs (New x s) g) : ExtraWord xs (Old (insert x s)) (f ||| g) := by
  intro i
  rw [Nat.testBit_or,Bool.or_eq_true,old,add]
  simp only [old_insert a]
  constructor
  · rintro (⟨z,m,e,r⟩|⟨z,m,e,r⟩)
    · exact ⟨z,m,e,.inl r⟩
    · exact ⟨z,m,e,.inr r⟩
  · rintro ⟨z,m,e,r|r⟩
    · exact .inl ⟨z,m,e,r⟩
    · exact .inr ⟨z,m,e,r⟩

theorem set_bit (m i : ℕ) : positions (m ||| 2^i) = insert i (positions m) := by
  ext j
  rw [mem_positions,Nat.testBit_or,Bool.or_eq_true,Nat.testBit_two_pow,
    decide_eq_true_eq,mem_insert,mem_positions,or_comm]
  simp only [eq_comm]

theorem value_bit (m : ℕ) (hx : 0 < x) :
    values (m ||| bit x) = insert x (values m) := by
  rw [bit,Nat.shiftLeft_eq,one_mul,values,set_bit,image_insert,Nat.succ_eq_add_one,
    Nat.sub_add_cancel hx]
  rfl

theorem indexed (order : ℕ → ℕ) (m i : ℕ) :
    (positions (m ||| 2^i)).image order = insert (order i) ((positions m).image order) := by
  rw [set_bit,image_insert]

end A397205Lean.Visit
