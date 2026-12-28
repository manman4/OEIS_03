import A397205Lean.TailKey
import A397205Lean.Collisions

/-! A product equality can use elements of at most two blocks. Blocks
may be empty. A block can also gather several labels, as long as no
label occurs in two different blocks. -/
namespace A397205Lean.Tail
open Finset

def collect (f : Move → Side) : Path → Side
  | [] => ∅
  | m::ms => f m ∪ collect f ms

def Apart (n : ℕ) (m u : Move) :=
  ∀ x ∈ m.s ∪ m.t, ∀ y ∈ u.s ∪ u.t, ¬Same n x y

def PairOK (m u : Move) := Valid (m.s ∪ u.s) (m.t ∪ u.t)

variable {ms : Path} {m u : Move} {n x y : ℕ} {f : Move → Side}

theorem collect_mem : x ∈ collect f ms ↔ ∃ m ∈ ms, x ∈ f m := by
  induction ms with
  | nil => simp [collect]
  | cons m ms ih => simp [collect,ih]

theorem one_block (hm : m ∈ ms) (hu : u ∈ ms)
    (sep : ms.Pairwise (Apart n)) (a : x ∈ m.s ∪ m.t)
    (b : y ∈ u.s ∪ u.t) (h : Same n x y) : m = u := by
  induction ms with
  | nil => simp at hm
  | cons v vs ih =>
    obtain ⟨all,rest⟩ := List.pairwise_cons.mp sep
    rcases List.mem_cons.mp hm with rfl|hm' <;> rcases List.mem_cons.mp hu with rfl|hu'
    · rfl
    · exact (all _ hu' _ a _ b h).elim
    · exact (all _ hm' _ b _ a h.symm).elim
    · exact ih hm' hu' rest

theorem collect_card (sep : ms.Pairwise (Apart n))
    (sub : ∀ v, f v ⊆ v.s ∪ v.t) :
    (collect f ms).card = (ms.map fun v => (f v).card).sum := by
  induction ms with
  | nil => simp [collect]
  | cons m ms ih =>
    obtain ⟨all,rest⟩ := List.pairwise_cons.mp sep
    have d : Disjoint (f m) (collect f ms) := by
      apply disjoint_left.mpr
      intro x a b
      obtain ⟨u,hu,hx⟩ := collect_mem.mp b
      exact all _ hu _ (sub m a) _ (sub u hx) (fun _ _ => Iff.rfl)
    rw [collect,card_union_of_disjoint d,ih rest]
    rfl

theorem pair_all (good : ∀ v ∈ ms, Feasible n v.s v.t)
    (ok : ms.Pairwise PairOK) (hm : m ∈ ms) (hu : u ∈ ms) : PairOK m u := by
  induction ms with
  | nil => simp at hm
  | cons v vs ih =>
    obtain ⟨all,rest⟩ := List.pairwise_cons.mp ok
    rcases List.mem_cons.mp hm with rfl|hm' <;> rcases List.mem_cons.mp hu with rfl|hu'
    · simpa [PairOK] using (good _ List.mem_cons_self).valid
    · exact all _ hu'
    · simpa only [PairOK,union_comm] using all _ hm'
    · exact ih (fun w hw => good w (List.mem_cons_of_mem _ hw)) rest hm' hu'

private theorem all_pairs (h : ∀ a ∈ ms, ∀ b ∈ ms, PairOK a b) : ms.Pairwise PairOK := by
  induction ms with
  | nil => exact .nil
  | cons m ms ih =>
    exact .cons (fun _ b => h _ List.mem_cons_self _ (List.mem_cons_of_mem _ b))
      (ih fun _ a _ b => h _ (List.mem_cons_of_mem _ a) _ (List.mem_cons_of_mem _ b))

theorem collect_valid (hi : n ≤ 97) (good : ∀ v ∈ ms, Feasible n v.s v.t)
    (sep : ms.Pairwise (Apart n)) :
    Valid (collect Move.s ms) (collect Move.t ms) ↔ ms.Pairwise PairOK := by
  constructor
  · intro valid
    have l (v) (hv : v ∈ ms) (f : Move → Side) : f v ⊆ collect f ms :=
      fun _ h => collect_mem.mpr ⟨_,hv,h⟩
    exact all_pairs fun a ha b hb =>
      valid.restrict (union_subset (l a ha _) (l b hb _))
        (union_subset (l a ha _) (l b hb _))
  · intro ok x hx y hy z hz w hw eq
    obtain ⟨a,ha,hx⟩ := collect_mem.mp hx
    obtain ⟨b,hb,hy⟩ := collect_mem.mp hy
    obtain ⟨c,hc,hz⟩ := collect_mem.mp hz
    obtain ⟨d,hd,hw⟩ := collect_mem.mp hw
    have pair := pair_all good ok ha hb
    rcases product_groups hi ((good a ha).left hx) ((good b hb).right hy)
      ((good c hc).left hz) ((good d hd).right hw) eq with ⟨i,j⟩|⟨i,j⟩
    · have := one_block ha hc sep (mem_union_left _ hx) (mem_union_left _ hz) i
      have := one_block hb hd sep (mem_union_right _ hy) (mem_union_right _ hw) j
      subst c d
      exact pair (mem_union_left _ hx) (mem_union_right _ hy)
        (mem_union_left _ hz) (mem_union_right _ hw) eq
    · have := one_block ha hd sep (mem_union_left _ hx) (mem_union_right _ hw) i
      have := one_block hb hc sep (mem_union_right _ hy) (mem_union_left _ hz) j
      subst c d
      exact pair (mem_union_left _ hx) (mem_union_right _ hy)
        (mem_union_right _ hz) (mem_union_left _ hw) eq

end A397205Lean.Tail
