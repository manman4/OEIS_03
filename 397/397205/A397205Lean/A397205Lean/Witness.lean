import A397205Lean.Pop
/-! The witness check supplies the lower bound. It makes no assertion about
the exhaustiveness of the optimization that produced the witness. -/
namespace A397205Lean.Masks
open Finset

def uniqueScan : List ℕ → Side → Prop
  | [], _ => True
  | x::xs, seen => x ∉ seen ∧ uniqueScan xs (insert x seen)

theorem uniqueScan_iff (l : List ℕ) (seen : Side) :
    uniqueScan l seen ↔ l.Nodup ∧ ∀ x ∈ l, x ∉ seen := by
  induction l generalizing seen with
  | nil => simp [uniqueScan]
  | cons x xs ih =>
    rw [uniqueScan,ih,List.nodup_cons]
    constructor
    · rintro ⟨h,d,f⟩
      refine ⟨⟨fun a => f x a (mem_insert_self ..),d⟩,?_⟩
      intro y hy
      rcases List.mem_cons.mp hy with rfl | h'
      · exact h
      · exact fun a => f y h' (mem_insert_of_mem a)
    · rintro ⟨⟨h,d⟩,f⟩
      refine ⟨f x List.mem_cons_self,d,?_⟩
      intro y hy e
      rcases mem_insert.mp e with rfl | e
      · exact h hy
      · exact f y (List.mem_cons_of_mem _ hy) e

def pairs (s t : ℕ) := (scan s) ×ˢ (scan t)
def check (s t : ℕ) := uniqueScan ((pairs s t).map (fun p => p.1*p.2)) ∅

theorem pairs_once (s t : ℕ) : (pairs s t).Nodup :=
  (scan_spec s).1.product (scan_spec t).1

theorem pair_mem {s t : ℕ} {p : ℕ × ℕ} :
    p ∈ pairs s t ↔ p ∈ values s ×ˢ values t := by
  rcases p with ⟨x,y⟩
  simp only [pairs,List.mem_product,Finset.mem_product,(scan_spec s).2,(scan_spec t).2]

theorem product_range {n s t : ℕ} (hn : n ≤ 97) (h : (s ||| t) >>> n = 0)
    {p : ℕ × ℕ} (hp : p ∈ pairs s t) : 1 ≤ p.1*p.2 ∧ p.1*p.2 ≤ 97*97 := by
  obtain ⟨a,b⟩ := (range_check ..).mp h
  obtain ⟨x,y⟩ := mem_product.mp (pair_mem.mp hp)
  have l := mem_box.mp (a x)
  have r := mem_box.mp (b y)
  exact ⟨Nat.mul_pos l.1 r.1,Nat.mul_le_mul (l.2.trans hn) (r.2.trans hn)⟩

theorem check_iff (s t : ℕ) : check s t ↔ Valid (values s) (values t) := by
  rw [check,uniqueScan_iff,List.nodup_map_iff_inj_on (pairs_once s t), valid_iff_injOn]
  simp only [pair_mem,notMem_empty,not_false_eq_true,implies_true,and_true]
  constructor
  · exact fun h _ hx _ hy e => h _ hx _ hy e
  · exact fun h _ hx _ hy e => h hx hy e

theorem witness_lower {n s t best : ℕ} (he : count s * count t = best)
    (hr : (s ||| t) >>> n = 0) (hc : check s t) : best ≤ a n := by
  obtain ⟨l,r⟩ := (range_check ..).mp hr
  have h : Feasible n (values s) (values t) := ⟨l,r,(check_iff ..).mp hc⟩
  rw [← he,pair_value]
  exact h.le_a

end A397205Lean.Masks

