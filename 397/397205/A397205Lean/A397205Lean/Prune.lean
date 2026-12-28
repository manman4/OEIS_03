import A397205Lean.Choices

namespace A397205Lean.Visit
open Finset Masks Slots Profiles Relaxation
variable {n len i lastLen best : ℕ} {order : ℕ → ℕ} {xs : List Pair}
  {q : State} {A B : Side} {gs : List Group}

def part (order : ℕ → ℕ) (len : ℕ) (s : Side) := s ∩ seen order len

def quarter (n : ℕ) (q : State) := (n+1-q.skip)*(n+1-q.skip)/4

def limit (n len lastLen : ℕ) (gs : List Group) (q : State) :=
  let a := (positions q.s.idx).card
  let b := (positions q.t.idx).card
  fill n (rows (last lastLen gs) (table forbid lastLen gs)
    (Profiles.low (forbid q.h))) (len-q.skip-(a+b)) a b

theorem seen_card (lay : Layout n len order) (le : i ≤ len) :
    (seen order i).card = i := by
  rw [seen,card_image_of_injOn,card_range]
  intro x hx y hy eq
  have u := lt_of_lt_of_le (mem_range.mp hx) le
  have v := lt_of_lt_of_le (mem_range.mp hy) le
  rcases lt_trichotomy x y with lt|e|lt
  · exact ((lay.inc _ _ lt v).ne eq).elim
  · exact e
  · exact ((lay.inc _ _ lt u).ne eq.symm).elim

theorem skipped_bound (lay : Layout n len order) (le : i ≤ len)
    (inv : q.OK n order xs i) (hit : q.Follows order i (part order len A) (part order len B))
    (v : Feasible n A B) : A.card*B.card ≤ quarter n q := by
  unfold State.OK at inv
  unfold State.Follows at hit
  have sub : seen order i ⊆ seen order len := image_mono order (range_mono le)
  have used : q.s.set ∪ q.t.set = (A ∪ B) ∩ seen order i := by
    rw [hit.1,hit.2,part,part,inter_assoc,inter_assoc B,inter_eq_right.mpr sub,
      union_inter_distrib_right]
  have inc : seen order i ⊆ box n := by
    intro x hx
    obtain ⟨j,m,rfl⟩ := mem_image.mp (sub hx)
    exact (mem_core.mp (lay.mem _ (mem_range.mp m))).1
  have cut := v.skip_bound (seen order i \ (A ∪ B)) (sdiff_subset.trans inc) disjoint_sdiff
  have size := card_sdiff_add_card_inter (seen order i) (A ∪ B)
  rw [inter_comm,← used,card_union_of_disjoint inv.sep,seen_card lay le] at size
  have := inv.size
  rw [show (seen order i \ (A ∪ B)).card = q.skip by omega] at cut
  exact cut

/-- A completion supplies a concrete sequence of group choices, with
the contribution of 49 kept out of those groups. -/
def Extension (n len lastLen : ℕ) (gs : List Group) (order : ℕ → ℕ) (A B : Side) :=
  let a := part order len A
  let b := part order len B
  ∃ k u v x y, Main n a b k ∧ Full lastLen gs (forbid k) u v ∧
    x ≤ a.card + u ∧ y ≤ b.card + v ∧
    (A.card*B.card = x*y ∨ (49 ≤ n ∧
      (A.card*B.card = (x+1)*y ∨ A.card*B.card = x*(y+1))))

theorem table_bound (lay : Layout n len order) (le : i ≤ len)
    (inv : q.OK n order xs i) (hit : q.Follows order i (part order len A) (part order len B))
    (goal : Target n len order (part order len A) (part order len B))
    (ord : ∀ g ∈ gs, g.Pairwise desc) (ext : Extension n len lastLen gs order A B)
    (cut : limit n len lastLen gs q ≤ best) : A.card * B.card ≤ best := by
  unfold State.OK at inv
  unfold State.Follows at hit
  obtain ⟨k,u,v,x,y,final,path,hx,hy,sc⟩ := ext
  exact inv.cut lay le final hit.sub.1 hit.sub.2 (hit.room goal) ord path hx hy sc cut

end A397205Lean.Visit
