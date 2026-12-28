import A397205Lean.Prune

/-! A traversal records which finish calls are reached. Each pruning
comparison may use the final best as an upper bound on its incumbent. -/
namespace A397205Lean.Visit
open Finset Masks Slots Profiles

inductive Walk (n len lastLen : ℕ) (gs : List Group) (order : ℕ → ℕ)
    (xs : List Pair) (best : ℕ) (done : State → Prop) : ℕ → State → Prop
  | sum {i q} (cut : quarter n q ≤ best) : Walk n len lastLen gs order xs best done i q
  | tableCut {i q} (cut : limit n len lastLen gs q ≤ best) :
      Walk n len lastLen gs order xs best done i q
  | finish {q} (hit : done q) : Walk n len lastLen gs order xs best done len q
  | branch {i} {q : State} {f u g v} (lt : i < len)
      (l : Row n (order i) xs q.s f u) (r : Row n (order i) xs q.t g v)
      (next : ∀ z, Child i (order i) f u g v q z →
        Walk n len lastLen gs order xs best done (i+1) z) :
      Walk n len lastLen gs order xs best done i q

variable {n len lastLen best i p : ℕ} {order : ℕ → ℕ} {xs : List Pair}
  {q : State} {A B : Side} {gs : List Group} {done : State → Prop}

theorem Walk.track (hi : n ≤ 97) (lay : Layout n len order)
    (all : ∀ z, Extra n z → z ∈ xs) (ord : ∀ g ∈ gs, g.Pairwise desc)
    (v : Feasible n A B) (goal : Target n len order (part order len A) (part order len B))
    (ext : Extension n len lastLen gs order A B)
    (walk : Walk n len lastLen gs order xs best done i q)
    (le : i ≤ len) (inv : q.OK n order xs i)
    (hit : q.Follows order i (part order len A) (part order len B)) :
    A.card * B.card ≤ best ∨
      ∃ z, done z ∧ z.OK n order xs len ∧ z.s.set = part order len A ∧
        z.t.set = part order len B := by
  induction walk with
  | sum cut => exact .inl ((skipped_bound lay le inv hit v).trans cut)
  | tableCut cut => exact .inl (table_bound lay le inv hit goal ord ext cut)
  | finish d =>
    unfold State.Follows Tracks part at hit
    simp only [inter_assoc,inter_self] at hit
    exact .inr ⟨_,d,inv,hit⟩
  | branch lt l r _ ih =>
    obtain ⟨z,step,hit'⟩ := choose hi lay lt all inv l r goal hit
    exact ih z step lt (step.preserves hi lay lt all inv l r) hit'

theorem normal_target (lay : Layout n len order) (big : Large n p)
    (normal : Normal n p A B) (ori : Oriented (seen order len) A B) :
    Target n len order (part order len A) (part order len B) := by
  have eq : part order len A ∪ part order len B = (A ∪ B) ∩ seen order len :=
    by rw [part,part,union_inter_distrib_right]
  refine ⟨union_subset inter_subset_right inter_subset_right,?_,
    normal.1.1.valid.restrict inter_subset_left inter_subset_left,?_⟩
  · apply disjoint_left.mpr
    intro x hx hy
    have e := mem_inter.mpr ⟨(mem_inter.mp hx).1,(mem_inter.mp hy).1⟩
    rw [normal.common,mem_singleton] at e
    subst x
    obtain ⟨j,m,rfl⟩ := mem_image.mp (mem_inter.mp hx).2
    have inc := mem_singles.mpr big
    rw [singles_eq] at inc
    exact (mem_core.mp (lay.mem _ (mem_range.mp m))).2 _ (mem_filter.mp inc).1 (dvd_refl _)
  · intro x hx mn
    rw [eq] at hx mn
    obtain ⟨seenX,u⟩ := mem_inter.mp hx
    refine mem_inter.mpr ⟨ori _ (mem_inter.mpr ⟨seenX,(mem_inter.mp u).1⟩) ?_,seenX⟩
    intro y hy
    obtain ⟨m,ab⟩ := mem_inter.mp hy
    exact mn y (mem_inter.mpr ⟨m,mem_inter.mpr ⟨ab,m⟩⟩)

theorem from_root (hi : n ≤ 97) (lay : Layout n len order)
    (all : ∀ z, Extra n z → z ∈ xs) (ord : ∀ g ∈ gs, g.Pairwise desc)
    (big : Large n p) (normal : Normal n p A B) (ori : Oriented (seen order len) A B)
    (ext : Extension n len lastLen gs order A B)
    (walk : Walk n len lastLen gs order xs best done 0 start) :
    A.card * B.card ≤ best ∨
      ∃ z, done z ∧ z.OK n order xs len ∧ z.s.set = part order len A ∧
        z.t.set = part order len B := by
  apply walk.track hi lay all ord normal.1.1 (normal_target lay big normal ori)
    ext (Nat.zero_le _) (root ..)
  simp [State.Follows,Tracks,start,Reg.set,values_zero,seen]

end A397205Lean.Visit
