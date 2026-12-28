import A397205Lean.MixedUnion
import A397205Lean.Products

namespace A397205Lean.Crossing
open Masks Finset Slots

def inter (s u j : ℕ) := u &&& pack (bridgeRow s j)
def indices (n : ℕ) := ((List.range (n/11+1)).filter fun j => decide (1 ≤ j ∧ j ≠ 7))
def fromRows (n s u : ℕ) (d : Dir) :=
  gather (fun j => if inter s u j = 0 then 0 else lookup n 7 j <<< offset (d 7 j)) (indices n)

variable {n j x s u : ℕ} {a : Lane} {z : Pair} {d : Dir}

theorem index_mem : j ∈ indices n ↔ j ∈ box (n/11) ∧ j ≠ 7 := by
  simp [indices]
  omega

theorem inter_iff (co : Coeff s) (hi : n ≤ 97)
    (sub : values u ⊆ box n) (hj : j ∈ box (n/11)) :
    inter s u j ≠ 0 ↔ ∃ i, 7*i ∈ values s ∧ i*j ∈ values u := by
  obtain ⟨lo,up⟩ := mem_box.mp hj
  constructor
  · intro ne
    obtain ⟨k,h⟩ := Nat.exists_testBit_of_ne_zero ne
    have r : reads (inter s u j) (k+1) := h
    obtain ⟨m,_,i,b,eq⟩ := (row_inter co hi lo up sub (Nat.succ_pos k)).mp r
    exact ⟨i,b,eq ▸ m⟩
  · rintro ⟨i,b,m⟩ eq
    obtain ⟨p,r⟩ := mem_box.mp (sub m)
    have h : reads (inter s u j) (i*j) :=
      (row_inter co hi lo up sub p).mpr ⟨m,r,i,b,rfl⟩
    simp [eq,reads] at h

theorem fromRows_iff (hz : z ∈ entries n) :
    field (fromRows n s u d) (rank n z) a ↔
      ∃ j ∈ indices n, inter s u j ≠ 0 ∧ a=d 7 j ∧ label 7 j = z := by
  rw [fromRows,gathered]
  apply exists_congr
  intro i
  apply and_congr_right
  intro _
  by_cases f : inter s u i = 0
  · simp [f,field]
  · rw [if_neg f,shift_lane (aligned n 7 i),read_lookup hz,and_iff_right f]

def Scale (d : Dir) := ∀ i x y, 0 < i → d (i*x) (i*y) = d x y

theorem st_scale : Scale st := by
  intro i x y h
  simp [st,direction,Nat.mul_lt_mul_left h]

theorem ts_scale : Scale ts := by
  intro i x y h
  simp [ts,direction,Nat.mul_lt_mul_left h]

theorem rows_spec (lo : 77 ≤ n) (hi : n ≤ 97) (co : Coeff s)
    (sub : values u ⊆ coreSet n) (scale : Scale d) (hz : z ∈ entries n)
    (vis : Visible n z) :
    field (fromRows n s u d) (rank n z) a ↔ Across (values s) (values u) d a z := by
  have inc : values u ⊆ box n := fun _ h => (mem_core.mp (sub h)).1
  have ip (i) (h : 7*i ∈ values s) : 0 < i := by
    obtain ⟨k,e,r,_⟩ := co _ h
    omega
  have eq (i j) (p : 0 < i) : label (7*i) (i*j) = label 7 j := by
    rw [label,mul_comm 7 i,reduced_scale p,label]
  rw [fromRows_iff hz]
  constructor
  · rintro ⟨j,m,ne,rfl,v⟩
    have jm := (index_mem.mp m).1
    obtain ⟨i,r,w⟩ := (inter_iff co hi inc jm).mp ne
    exact ⟨_,r,_,w,by rw [mul_comm 7 i,scale _ _ _ (ip i r)],(eq i j (ip i r)).trans v⟩
  · rintro ⟨x,m,y,b,rfl,r⟩
    obtain ⟨i,rfl,pos,_⟩ := co _ m
    have vi : Visible n (reduced (7*i) y) := by
      rw [← r] at vis
      rcases le_total y (7*i) with h|h
      · rwa [high_first h] at vis
      · rw [sym_label,high_first h] at vis
        exact visible_swap vis
    obtain ⟨j,hj,rfl,ne⟩ := (bridge_visible lo hi (mem_box.mp (inc b)).1
      (core_excludes_seven (by omega) hi (sub b)) pos).mp vi
    exact ⟨j,index_mem.mpr ⟨hj,ne⟩,(inter_iff co hi inc hj).mpr ⟨i,m,b⟩,
      by rw [mul_comm 7 i,scale _ _ _ pos],(eq i j pos).symm.trans r⟩

end A397205Lean.Crossing
