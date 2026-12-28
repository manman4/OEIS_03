import A397205Lean.Witness
import A397205Lean.FortyNine
import A397205Lean.Bridge
import A397205Lean.Partition

/-! Product masks for the special group. Repeated products are harmless
because later checks only test membership. -/
namespace A397205Lean.Masks
open Finset
def pack : List ℕ → ℕ
  | [] => 0
  | x::xs => bit x ||| pack xs

theorem pack_spec {xs : List ℕ} (h : ∀ x ∈ xs, 0 < x) {z : ℕ} (hz : 0 < z) :
    reads (pack xs) z ↔ z ∈ xs := by
  induction xs with
  | nil => simp [pack,reads]
  | cons x xs ih =>
    rw [pack,reads_union,bit_spec (h x List.mem_cons_self) hz,
      ih (fun y hy => h y (List.mem_cons_of_mem _ hy)),List.mem_cons,eq_comm (a:=x)]

def Coeff (m : ℕ) := ∀ x ∈ values m, ∃ i, x = 7*i ∧ 1 ≤ i ∧ i ≤ 12
def prodList (n s t : ℕ) :=
  ((pairs s t).map fun u => (u.1/7)*(u.2/7)).filter (· ≤ n)

variable {n s t z j : ℕ}

theorem prodList_spec (hs : Coeff s) (ht : Coeff t) :
    z ∈ prodList n s t ↔ products7 (values s) (values t) z ∧ z ≤ n := by
  rw [prodList,List.mem_filter,List.mem_map,decide_eq_true_eq]
  apply and_congr_left'
  constructor
  · rintro ⟨⟨x,y⟩,h,rfl⟩
    obtain ⟨hx,hy⟩ := mem_product.mp (pair_mem.mp h)
    change x ∈ values s at hx
    change y ∈ values t at hy
    obtain ⟨i,rfl,_⟩ := hs x hx
    obtain ⟨j,rfl,_⟩ := ht y hy
    exact ⟨i,j,hx,hy,by simp⟩
  · rintro ⟨i,j,hx,hy,rfl⟩
    exact ⟨(7*i,7*j),pair_mem.mpr (mem_product.mpr ⟨hx,hy⟩),by simp⟩

theorem prod_mask (hs : Coeff s) (ht : Coeff t) (hz : z ∈ box n) :
    reads (pack (prodList n s t)) z ↔ products7 (values s) (values t) z := by
  have pos : ∀ x ∈ prodList n s t, 0 < x := by
    intro x hx
    obtain ⟨⟨i,j,a,b,rfl⟩,_⟩ := (prodList_spec hs ht).mp hx
    obtain ⟨_,e,u,_⟩ := hs _ a
    obtain ⟨_,f,v,_⟩ := ht _ b
    exact Nat.mul_pos (by omega) (by omega)
  rw [pack_spec pos (mem_box.mp hz).1,prodList_spec hs ht,and_iff_left (mem_box.mp hz).2]

def bridgeRow (s j : ℕ) := (scan s).map fun x => x/7*j

theorem row_range (hs : Coeff s) (hj : 1 ≤ j) (u : j ≤ 8)
    (h : z ∈ bridgeRow s j) : 1 ≤ z ∧ z ≤ 96 := by
  obtain ⟨x,hx,rfl⟩ := List.mem_map.mp h
  obtain ⟨i,rfl,lo,hi⟩ := hs x (((scan_spec s).2 _).mp hx)
  simp only [Nat.mul_div_cancel_left i (by decide : 0 < 7)]
  exact ⟨Nat.mul_pos lo hj,Nat.mul_le_mul hi u⟩

theorem row_spec (hs : Coeff s) (hj : 1 ≤ j) (u : j ≤ 8) (hz : 0 < z) :
    reads (pack (bridgeRow s j)) z ↔ ∃ i, 7*i ∈ values s ∧ z = i*j := by
  rw [pack_spec (fun _ h => (row_range hs hj u h).1) hz,bridgeRow,List.mem_map]
  constructor
  · rintro ⟨x,hx,rfl⟩
    have mem := ((scan_spec s).2 x).mp hx
    obtain ⟨i,rfl,_⟩ := hs x mem
    exact ⟨i,mem,by simp⟩
  · rintro ⟨i,mem,rfl⟩
    exact ⟨7*i,((scan_spec s).2 _).mpr mem,by simp⟩

theorem coeff_of_special (hi : n ≤ 97)
    (sub : ∀ x ∈ values s, ∃ i, x = 7*i ∧ 7*i ∈ box n ∧ small i) : Coeff s := by
  intro x hx
  obtain ⟨i,rfl,h,e⟩ := sub x hx
  obtain ⟨lo,u⟩ := mem_box.mp (small_coefficient hi h e).1
  exact ⟨i,rfl,lo,by have := e.2.2; omega⟩

theorem loop_index (hi : n ≤ 97) : n/11 ≤ 8 ∧ (8 ≤ n/11 ↔ 88 ≤ n) := by omega

def rows (p : ℕ × ℕ) (j : ℕ) :=
  (pack (bridgeRow p.1 j),pack (bridgeRow p.2 j))

theorem row_order (ps : List (ℕ × ℕ)) (k : ℕ) :
    (ps.map rows)[k]? = ps[k]?.map rows := by simp

theorem row_inter (hs : Coeff s) (hi : n ≤ 97) (hj : 1 ≤ j) (u : j ≤ n/11)
    {core : ℕ} (sub : values core ⊆ box n) (hz : 0 < z) :
    reads (core &&& pack (bridgeRow s j)) z ↔
      z ∈ values core ∧ z ≤ n ∧ ∃ i, 7*i ∈ values s ∧ z=i*j := by
  have r : reads core z ↔ z ∈ values core := by
    cases z with
    | zero => omega
    | succ z => exact succ_mem_values.symm
  rw [reads_inter,r,row_spec hs hj (u.trans (loop_index hi).1) hz]
  exact ⟨fun h => ⟨h.1,(mem_box.mp (sub h.1)).2,h.2⟩,fun h => ⟨h.1,h.2.2⟩⟩

end A397205Lean.Masks
