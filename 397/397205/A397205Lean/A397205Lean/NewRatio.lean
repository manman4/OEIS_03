import A397205Lean.Core
import A397205Lean.JoinTest
import A397205Lean.ExtraBits

/-! Adding the next (larger) core element changes precisely the ratios
in which it is the numerator. The other endpoint lies on the same side. -/
namespace A397205Lean.Visit
open Finset Slots Masks

def Old (s : Side) (z : Pair) := ∃ x ∈ s, ∃ y ∈ s, y < x ∧ reduced x y = z
def New (x : ℕ) (s : Side) (z : Pair) := ∃ y ∈ s, y < x ∧ reduced x y = z
def Earlier (x : ℕ) (s : Side) := ∀ y ∈ s, y < x

variable {n x : ℕ} {s t : Side} {z : Pair}

theorem old_insert (e : Earlier x s) :
    Old (insert x s) z ↔ Old s z ∨ New x s z := by
  constructor
  · rintro ⟨a,ha,b,hb,lt,r⟩
    have h : b ∈ s := by
      rcases mem_insert.mp hb with rfl|h
      · rcases mem_insert.mp ha with rfl|h
        · exact (lt_irrefl _ lt).elim
        · exact (lt.asymm (e _ h)).elim
      · exact h
    rcases mem_insert.mp ha with rfl|m
    · exact .inr ⟨_,h,lt,r⟩
    · exact .inl ⟨_,m,_,h,lt,r⟩
  · rintro (⟨a,ha,b,hb,l,r⟩|⟨b,hb,l,r⟩)
    · exact ⟨_,mem_insert_of_mem ha,_,mem_insert_of_mem hb,l,r⟩
    · exact ⟨_,mem_insert_self ..,_,mem_insert_of_mem hb,l,r⟩

theorem common (a : s ⊆ box n) (b : t ⊆ box n) :
    RepeatRatio s t ↔ ∃ z, Old s z ∧ Old t z := by
  have l (i) (h : i ∈ s) := (mem_box.mp (a h)).1
  have r (i) (h : i ∈ t) := (mem_box.mp (b h)).1
  constructor
  · rintro ⟨x,hx,u,hu,v,hv,y,hy,lt,lt',eq⟩
    exact ⟨_,⟨x,hx,u,hu,lt,rfl⟩,v,hv,y,hy,lt',
      ((reduced_iff (l x hx) (l u hu) (r v hv) (r y hy)).mpr
        (eq.trans (mul_comm ..))).symm⟩
  · rintro ⟨_,⟨x,hx,u,hu,lt,rfl⟩,v,hv,y,hy,lt',eq⟩
    exact ⟨x,hx,u,hu,v,hv,y,hy,lt,lt',
      ((reduced_iff (l x hx) (l u hu) (r v hv) (r y hy)).mp eq.symm).trans (mul_comm ..)⟩

theorem insertion (f : Feasible n s t) (hx : x ∈ box n) (e : Earlier x s) :
    Valid (insert x s) t ↔ ¬∃ z, New x s z ∧ Old t z := by
  have a := insert_subset hx f.left
  have no := (valid_iff_no_ratio f.left f.right).mp f.valid
  rw [common f.left f.right] at no
  rw [valid_iff_no_ratio a f.right,common a f.right]
  constructor
  · rintro h ⟨z,l,r⟩
    exact h ⟨z,(old_insert e).mpr (.inr l),r⟩
  · rintro h ⟨z,l,r⟩
    exact ((old_insert e).mp l).elim (fun g => no ⟨z,g,r⟩) (fun g => h ⟨z,g,r⟩)

theorem stored (a : insert x s ⊆ coreSet n) (b : t ⊆ box n)
    (d : Disjoint (insert x s) t) (l : New x s z) (r : Old t z) :
    z ∈ entries n ∨ Extra n z := by
  obtain ⟨y,hy,lt,rfl⟩ := l
  obtain ⟨v,hv,w,hw,_,eq⟩ := r
  have sub : insert x s ⊆ box n := fun _ h => (mem_core.mp (a h)).1
  have mx : x ∈ insert x s := mem_insert_self ..
  have my : y ∈ insert x s := mem_insert_of_mem hy
  have cross (i j : ℕ) (hi : i ∈ box n) (hj : j ∈ box n) :
      i*(reduced i j).2 = (reduced i j).1*j := by
    obtain ⟨_,_,_,u,v'⟩ := reduced_exact (mem_box.mp hi).1 (mem_box.mp hj).1
    exact (congrArg (· * (reduced i j).2) u).trans (by
      rw [mul_assoc,mul_left_comm (i.gcd j),← v'])
  by_cases h : reduced x y ∈ entries n
  · exact .inl h
  refine .inr ⟨x,a mx,y,a my,lt,rfl,?_,h⟩
  by_contra! high
  obtain ⟨_,pos,cop,_⟩ := reduced_exact (mem_box.mp (sub mx)).1 (mem_box.mp (sub my)).1
  exact cannot_repeat sub b d mx my hv hw pos cop high (cross x y (sub mx) (sub my))
    (by rw [← eq]; exact cross v w (b hv) (b hw))

end A397205Lean.Visit
