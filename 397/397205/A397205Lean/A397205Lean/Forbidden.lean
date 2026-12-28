import A397205Lean.Hidden

namespace A397205Lean.Crossing
open Finset Masks Slots
variable {n s t u v h : ℕ} {z : Pair} {a : Lane}

def use49 : Option Bool → Side
  | none => ∅
  | some b => place b

def other49 (side : Option Bool) := use49 (side.map (!·))

def extra49 (n s t : ℕ) : Option Bool → ℕ
  | none => 0
  | some b => forbid (added n s t b)

def base (h n s t : ℕ) := forbid h ||| forbid (profile (lookup n) s t)
def late (h n s t u v : ℕ) (side : Option Bool) :=
  (base h n s t ||| forbid (bridgeFlags n s t u v)) ||| extra49 n s t side

def Denies (n : ℕ) (l r : Side) (w : ℕ) :=
  ∀ z ∈ entries n, Visible n z → ∀ a : Lane, field w (rank n z) a ↔ has l r a.blocked z

theorem singleton49 (side : Option Bool) : use49 side ⊆ {49} := by
  cases side with
  | none => simp [use49]
  | some b => cases b <;> simp [use49,place]

theorem extra_spec (hi : n ≤ 97) (hz : z ∈ entries n) (side : Option Bool) :
    field (extra49 n s t side) (rank n z) a ↔
      Mix (use49 side) (other49 side) (values s) (values t) a.blocked z := by
  cases side with
  | none => simp [extra49,field,Mix,Across,use49,other49]
  | some b => exact add_denied hi hz b

theorem late_spec (lo : 77 ≤ n) (hi : n ≤ 97)
    (c : values u ⊆ coreSet n) (e : values v ⊆ coreSet n)
    (main : Visit.Main n (values u) (values v) h)
    (l : SevenPart n (values s)) (r : SevenPart n (values t)) (side : Option Bool) :
    Denies n ((use49 side ∪ values s) ∪ values u) ((other49 side ∪ values t) ∪ values v)
      (late h n s t u v side) := by
  intro z hz vis a
  have := (slot_size hi hz).1
  have lim : rank n z < 32 := by omega
  have other : other49 side ⊆ {49} := singleton49 _
  rw [combine49 (by omega) hi hz vis (singleton49 side) other c e,
    late,field_or,field_or,base,internal_base _ _ lim,main.slot hz,slot_spec hz,
    extra_spec hi hz,forbid_spec _ lim,Lane.forbids,
    bridge_spec lo hi (coeff_of_special hi l) (coeff_of_special hi r) c e hz vis]
  simp only [or_assoc,or_comm,or_left_comm]

theorem early_spec (lo : 49 ≤ n) (hi : n < 77)
    (c : values u ⊆ coreSet n) (e : values v ⊆ coreSet n)
    (main : Visit.Main n (values u) (values v) h)
    (l : SevenPart n (values s)) (r : SevenPart n (values t)) :
    Denies n (values s ∪ values u) (values t ∪ values v) (base h n s t) := by
  intro z hz vis a
  have := (slot_size (by omega : n ≤ 97) hz).1
  have no : ¬Mix (values s) (values t) (values u) (values v) a.blocked z :=
    fun k => k.elim (cross7 lo hi vis l c) (fun b =>
      b.elim (cross7 lo hi vis r e) (fun j => j.elim
        (cross7 lo hi vis l e) (cross7 lo hi vis r c)))
  rw [union_has hz,or_iff_left no,base,internal_base _ _ (show rank n z < 32 by omega),
    main.slot hz,slot_spec hz,or_comm]

end A397205Lean.Crossing
