import A397205Lean.BridgeRows

namespace A397205Lean.Crossing
open Masks Slots Finset
variable {n s t u v : ℕ} {a b : Lane} {z : Pair}

def bridgeFlags (n s t u v : ℕ) :=
  fromRows n s u (fun _ _ => .ss) ||| (fromRows n t v (fun _ _ => .tt) |||
  (fromRows n s v st ||| fromRows n t u ts))

theorem bridge_spec (lo : 77 ≤ n) (hi : n ≤ 97) (l : Coeff s) (r : Coeff t)
    (c : values u ⊆ coreSet n) (e : values v ⊆ coreSet n)
    (hz : z ∈ entries n) (vis : Visible n z) :
    field (bridgeFlags n s t u v) (rank n z) a ↔
      Mix (values s) (values t) (values u) (values v) a z := by
  simp only [bridgeFlags,Mix,field_or]
  rw [rows_spec lo hi l c (d:=fun _ _ => .ss) (fun _ _ _ _ => rfl) hz vis,
    rows_spec lo hi r e (d:=fun _ _ => .tt) (fun _ _ _ _ => rfl) hz vis,
    rows_spec lo hi l e st_scale hz vis,rows_spec lo hi r c ts_scale hz vis]

def added (n s t : ℕ) (left : Bool) :=
  if left then within (lookup n) 49 (scan s) ||| cross (lookup n) 49 (scan t) true
  else (within (lookup n) 49 (scan t) <<< 1) ||| cross (lookup n) 49 (scan s) false

def place (left : Bool) : Side := if left then {49} else ∅

theorem same_bits (hz : z ∈ entries n) :
    field (within (lookup n) 49 (scan s) <<< offset b) (rank n z) a ↔
      Across {49} (values s) (fun _ _ => b) a z := by
  rw [within_spec (aligned n)]
  simp only [Across,mem_singleton,exists_eq_left,read_lookup hz,(scan_spec s).2]

theorem opposite_bits (hz : z ∈ entries n) (b : Bool) :
    field (cross (lookup n) 49 (scan s) b) (rank n z) a ↔
      Across {49} (values s) (fun x y => direction x y b) a z := by
  rw [cross_spec (aligned n)]
  simp only [Across,mem_singleton,exists_eq_left,read_lookup hz,(scan_spec s).2]

theorem add_spec (hz : z ∈ entries n) (side : Bool) :
    field (added n s t side) (rank n z) a ↔
      Mix (place side) (place (!side)) (values s) (values t) a z := by
  cases side
  · have q := same_bits (s:=t) (a:=a) (b:=.tt) hz
    rw [show offset .tt = 1 from rfl] at q
    rw [added,if_neg (by decide),field_or,q,opposite_bits hz]
    simp [Mix,place,Across,ts]
  · have q := same_bits (s:=s) (a:=a) (b:=.ss) hz
    simp only [show offset .ss = 0 from rfl,Nat.shiftLeft_zero] at q
    rw [added,if_pos rfl,field_or,q,opposite_bits hz]
    simp [Mix,place,Across,st]

theorem add_denied (hi : n ≤ 97) (hz : z ∈ entries n) (side : Bool) :
    field (forbid (added n s t side)) (rank n z) a ↔
      Mix (place side) (place (!side)) (values s) (values t) a.blocked z := by
  have := (slot_size hi hz).1
  rw [forbid_spec _ (show rank n z < 32 by omega),Lane.forbids,add_spec hz]

end A397205Lean.Crossing
