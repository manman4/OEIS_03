import A397205Lean.VisitTest

namespace A397205Lean.Visit
open Finset Slots Masks
variable {n x f h g : ℕ} {s t : Side} {z : Pair} {xs : List Pair}

theorem Links.aligned (l : Links n x s f) (i : ℕ) (bit : f.testBit i = true) :
    i % 4 = 0 := by
  have r (a : Lane) (e : 4*(i/4)+offset a=i) : a = .ss :=
    ((l (i/4) a).mp (by unfold field; rwa [e])).1
  rcases show i%4=0 ∨ i%4=1 ∨ i%4=2 ∨ i%4=3 by omega with a|a|a|a
  · exact a
  · cases r .tt (by simp only [offset]; omega)
  · cases r .st (by simp only [offset]; omega)
  · cases r .ts (by simp only [offset]; omega)

theorem Links.shift (l : Links n x s f) (k : ℕ) (a b : Lane) :
    field (f <<< offset b) k a ↔
      a=b ∧ ∃ z ∈ entries n, rank n z = k ∧ New x s z := by
  rw [shift_lane l.aligned,l,and_iff_right rfl]

theorem delta_left (es : Earlier x s) (et : Earlier x t) (a : Lane) :
    has (insert x s) t a z ↔ has s t a z ∨
      (a = .ss ∧ New x s z) ∨ (a = .st ∧ New x t z) := by
  constructor
  · rintro ⟨i,j,l,u,e⟩
    have b : j ≠ x := by
      intro eq
      subst j
      have k := (ends u).1
      rw [mem_union,mem_insert] at k
      rcases k with (rfl|m)|m
      · exact lt_irrefl _ l
      · exact l.asymm (es i m)
      · exact l.asymm (et i m)
    by_cases i' : i = x
    · subst i
      cases a <;> simp only [endpoints,mem_insert,b,false_or] at u
      · exact .inr (.inl ⟨rfl,j,u.2,l,e⟩)
      · exact (lt_irrefl x (et _ u.1)).elim
      · exact .inr (.inr ⟨rfl,j,u.2,l,e⟩)
      · exact (lt_irrefl x (et _ u.1)).elim
    · refine .inl ⟨i,j,l,?_,e⟩
      cases a <;> simpa [endpoints,i',b] using u
  · rintro (⟨i,j,l,u,e⟩|⟨rfl,j,m,l,e⟩|⟨rfl,j,m,l,e⟩)
    · refine ⟨i,j,l,?_,e⟩
      cases a <;> simp only [endpoints,mem_insert] at * <;> tauto
    · exact ⟨x,j,l,⟨mem_insert_self ..,mem_insert_of_mem m⟩,e⟩
    · exact ⟨x,j,l,⟨mem_insert_self ..,m⟩,e⟩

def flip : Lane → Lane
  | .ss => .tt
  | .tt => .ss
  | .st => .ts
  | .ts => .st

theorem flip_has (s t : Side) (a : Lane) : has s t a z ↔ has t s (flip a) z := by
  cases a <;> rfl

theorem delta_right (es : Earlier x s) (et : Earlier x t) (a : Lane) :
    has s (insert x t) a z ↔ has s t a z ∨
      (a = .tt ∧ New x t z) ∨ (a = .ts ∧ New x s z) := by
  rw [flip_has,delta_left et es,flip_has s t]
  cases a <;> simp [flip]

end A397205Lean.Visit
