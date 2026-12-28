import A397205Lean.Early

/-! Directed witnesses for each of the four lanes. The larger
endpoint comes first, even when it is on the right. -/
namespace A397205Lean.Slots
open Masks Finset
variable {n s t x y k : ℕ} {a : Lane}

def endpoints (s t : Side) (x y : ℕ) : Lane → Prop
  | .ss => x ∈ s ∧ y ∈ s
  | .tt => x ∈ t ∧ y ∈ t
  | .st => x ∈ s ∧ y ∈ t
  | .ts => x ∈ t ∧ y ∈ s

theorem lane_spec :
    field (profile (lookup n) s t) k a ↔
      ∃ x y, y < x ∧ endpoints (values s) (values t) x y a ∧
        field (lookup n x y) k .ss := by
  rw [profile_spec (aligned n)]
  constructor
  · rintro ((⟨rfl,x,hx,y,hy,l,f⟩|⟨rfl,x,hx,y,hy,l,f⟩)|⟨x,hx,y,hy,rfl,f⟩)
    · exact ⟨y,x,l,⟨hy,hx⟩,by rwa [symmetric]⟩
    · exact ⟨y,x,l,⟨hy,hx⟩,by rwa [symmetric]⟩
    · rcases lt_trichotomy x y with l|l|l
      · rw [show direction x y true = .ts by simp [direction,not_lt.mpr l.le]]
        exact ⟨y,x,l,⟨hy,hx⟩,by rwa [symmetric]⟩
      · subst y
        simp [diagonal,field] at f
      · rw [show direction x y true = .st by simp [direction,l]]
        exact ⟨x,y,l,⟨hx,hy⟩,f⟩
  · rintro ⟨x,y,l,h,f⟩
    have rev : field (lookup n y x) k .ss := by rwa [symmetric]
    cases a with
    | ss => exact .inl (.inl ⟨rfl,y,h.2,x,h.1,l,rev⟩)
    | tt => exact .inl (.inr ⟨rfl,y,h.2,x,h.1,l,rev⟩)
    | st => exact .inr ⟨x,h.1,y,h.2,by simp [direction,l],f⟩
    | ts => exact .inr ⟨y,h.2,x,h.1,by simp [direction,not_lt.mpr l.le],rev⟩

def has (s t : Side) (a : Lane) (z : Pair) :=
  ∃ x y, y < x ∧ endpoints s t x y a ∧ reduced x y = z

theorem slot_spec {z : Pair} (hz : z ∈ entries n) :
    field (profile (lookup n) s t) (rank n z) a ↔ has (values s) (values t) a z := by
  rw [lane_spec]
  constructor
  · rintro ⟨x,y,l,h,f⟩
    rw [first_bit,high_first l.le] at f
    exact ⟨x,y,l,h,slot_inj f.1 hz f.2⟩
  · rintro ⟨x,y,l,h,e⟩
    exact ⟨x,y,l,h,by rw [first_bit,high_first l.le,e]; exact ⟨hz,rfl⟩⟩

theorem nonempty_bit {w : ℕ} (ne : w ≠ 0) : ∃ k a, field w k a := by
  obtain ⟨i,hi⟩ := Nat.exists_testBit_of_ne_zero ne
  have b : ∀ a, (4*(i/4)+offset a=i) → field w (i/4) a :=
    fun a h => by unfold field; rwa [h]
  refine ⟨i/4,?_⟩
  rcases show i%4=0 ∨ i%4=1 ∨ i%4=2 ∨ i%4=3 by omega with h|h|h|h
  · exact ⟨.ss,b .ss (by simp only [offset]; omega)⟩
  · exact ⟨.tt,b .tt (by simp only [offset]; omega)⟩
  · exact ⟨.st,b .st (by simp only [offset]; omega)⟩
  · exact ⟨.ts,b .ts (by simp only [offset]; omega)⟩

theorem conflict_bits (hi : n ≤ 97) (s t u v : ℕ) :
    profile (lookup n) u v &&& forbid (profile (lookup n) s t) ≠ 0 ↔
    ∃ z ∈ entries n, ∃ a : Lane, has (values s) (values t) a.blocked z ∧
      has (values u) (values v) a z := by
  constructor
  · intro ne
    obtain ⟨k,a,h⟩ := nonempty_bit ne
    rw [field,Nat.testBit_and,Bool.and_eq_true] at h
    have p : field (profile (lookup n) u v) k a := h.1
    obtain ⟨x,y,_,_,e⟩ := lane_spec.mp p
    obtain ⟨mem,rfl⟩ := first_bit.mp e
    have lim := (slot_size hi mem).1
    have f := (forbid_spec (profile (lookup n) s t) (show rank n (label x y) < 32 by omega) a).mp h.2
    exact ⟨_,mem,a,(slot_spec mem).mp f,(slot_spec mem).mp p⟩
  · rintro ⟨z,mem,a,g,h⟩ eq
    have lim := (slot_size hi mem).1
    have f := (forbid_spec (profile (lookup n) s t) (show rank n z < 32 by omega) a).mpr
      ((slot_spec mem).mpr g)
    have b : field (profile (lookup n) u v &&& forbid (profile (lookup n) s t)) (rank n z) a := by
      rw [field,Nat.testBit_and,Bool.and_eq_true]
      exact ⟨(slot_spec mem).mpr h,f⟩
    rw [eq] at b
    simp [field] at b

end A397205Lean.Slots
