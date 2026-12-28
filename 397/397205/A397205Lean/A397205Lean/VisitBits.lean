import A397205Lean.NewRatio

namespace A397205Lean.Visit
open Finset Slots Masks

def Main (n : ℕ) (s t : Side) (h : ℕ) :=
  ∀ k a, field h k a ↔ ∃ z ∈ entries n, rank n z = k ∧ has s t a z

def Links (n x : ℕ) (s : Side) (f : ℕ) :=
  ∀ k a, field f k a ↔ a = .ss ∧ ∃ z ∈ entries n, rank n z = k ∧ New x s z

def ExtraWord (xs : List Pair) (p : Pair → Prop) (w : ℕ) :=
  ∀ i, w.testBit i = true ↔ ∃ z ∈ xs, xs.idxOf z = i ∧ p z

variable {n x h f g : ℕ} {s t : Side} {xs : List Pair}

theorem main_profile (n s t : ℕ) :
    Main n (values s) (values t) (profile (lookup n) s t) := by
  intro k a
  constructor
  · intro u
    obtain ⟨i,j,lt,_,hit⟩ := lane_spec.mp u
    obtain ⟨mem,rfl⟩ := first_bit.mp hit
    exact ⟨_,mem,rfl,(slot_spec mem).mp u⟩
  · rintro ⟨z,mem,rfl,r⟩
    exact (slot_spec mem).mpr r

theorem Main.slot (a : Main n s t h) {z} (hz : z ∈ entries n) (b : Lane) :
    field h (rank n z) b ↔ has s t b z := by
  rw [a]
  constructor
  · rintro ⟨u,m,e,r⟩
    rwa [← slot_inj m hz e]
  · exact fun r => ⟨_,hz,rfl,r⟩

theorem word_overlap {p q : Pair → Prop} (a : ExtraWord xs p f) (b : ExtraWord xs q g) :
    f &&& g ≠ 0 ↔ ∃ z ∈ xs, p z ∧ q z := by
  constructor
  · intro ne
    obtain ⟨k,l,u⟩ := nonempty_bit ne
    rw [field,Nat.testBit_and,Bool.and_eq_true,a,b] at u
    obtain ⟨⟨i,mi,ei,hi⟩,⟨j,mj,ej,hj⟩⟩ := u
    have eq : i=j := by
      have e := congrArg (fun v => xs[v]?) (ei.trans ej.symm)
      change xs[List.idxOf i xs]? = xs[List.idxOf j xs]? at e
      rw [List.getElem?_eq_getElem (List.idxOf_lt_length_iff.mpr mi),
        List.getElem?_eq_getElem (List.idxOf_lt_length_iff.mpr mj),
        List.getElem_idxOf,List.getElem_idxOf] at e
      exact Option.some.inj e
    exact ⟨_,mi,hi,eq.symm ▸ hj⟩
  · rintro ⟨z,m,l,r⟩ eq
    have h : (f &&& g).testBit (xs.idxOf z) = true := by
      rw [Nat.testBit_and,Bool.and_eq_true,a,b]
      exact ⟨⟨_,m,rfl,l⟩,⟨_,m,rfl,r⟩⟩
    simp [eq] at h

theorem main_overlap (a : Links n x s f)
    (b : ∀ z ∈ entries n, field g (rank n z) .ss ↔ Old t z) :
    f &&& g ≠ 0 ↔ ∃ z ∈ entries n, New x s z ∧ Old t z := by
  constructor
  · intro ne
    obtain ⟨k,l,u⟩ := nonempty_bit ne
    have split : field f k l ∧ field g k l := by simpa [field] using u
    obtain ⟨rfl,z,m,rfl,nw⟩ := (a k l).mp split.1
    exact ⟨_,m,nw,(b z m).mp split.2⟩
  · rintro ⟨z,m,l,r⟩ eq
    have u : field f (rank n z) .ss := (a _ _).mpr ⟨rfl,_,m,rfl,l⟩
    have v := (b z m).mpr r
    have w : field (f &&& g) (rank n z) .ss := by simpa [field] using And.intro u v
    simp [eq,field] at w

end A397205Lean.Visit
