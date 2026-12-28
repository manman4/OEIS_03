import A397205Lean.Joining

namespace A397205Lean.Slots
open Masks Finset
variable {n p s t u v : ℕ}

theorem ends {a : Lane} {l r : Side} {x y : ℕ} (h : endpoints l r x y a) :
    x ∈ l ∪ r ∧ y ∈ l ∪ r := by
  cases a <;> simp only [endpoints,mem_union] at * <;> tauto

def Covered (n : ℕ) (u v : Side) :=
  ∀ a z, has u v a z → z ∈ entries n

theorem join_test (hi : n ≤ 97) (hp : Nat.Prime p)
    (hs : Feasible n (values s) (values t)) (hu : Feasible n (values u) (values v))
    (fs : Free p (values s)) (ft : Free p (values t))
    (gu : Once p (values u)) (gv : Once p (values v))
    (d : Disjoint (values u) (values v)) (cov : Covered n (values u) (values v)) :
    Valid (values s ∪ values u) (values t ∪ values v) ↔
      profile (lookup n) u v &&& forbid (profile (lookup n) s t) = 0 := by
  rw [combine hp fs ft gu gv hs.valid hu.valid]
  constructor
  · intro safe
    by_contra ne
    obtain ⟨z,_,a,h,g⟩ := (conflict_bits hi s t u v).mp ne
    exact safe_no_conflict hs.left hs.right hu.left hu.right safe ⟨z,a,h,g⟩
  · intro e
    apply no_conflict_safe hs.left hs.right hu.left hu.right d
    rintro ⟨z,a,h,g⟩
    exact (conflict_bits hi s t u v).mpr ⟨z,cov a z g,a,h,g⟩ e

def SevenPart (n : ℕ) (u : Side) :=
  ∀ x ∈ u, ∃ i, x = 7*i ∧ 7*i ∈ box n ∧ small i

theorem seven_once {w : Side} (h : SevenPart n w) : Once 7 w := by
  intro x hx
  obtain ⟨i,rfl,_,k⟩ := h x hx
  exact ⟨i,rfl,fun e => k.1 (Nat.mod_eq_zero_of_dvd e)⟩

theorem seven_covered {l r : Side} (lo : 49 ≤ n) (hi : n ≤ 97)
    (hl : SevenPart n l) (hr : SevenPart n r) : Covered n l r := by
  have h : SevenPart n (l ∪ r) := fun x hx => (mem_union.mp hx).elim (hl x) (hr x)
  rintro a _ ⟨x,y,lt,e,rfl⟩
  obtain ⟨i,rfl,b,si⟩ := h x (ends e).1
  obtain ⟨j,rfl,c,sj⟩ := h y (ends e).2
  have := (mem_box.mp b).2
  have := (mem_box.mp c).1
  rw [reduced_scale (by decide : 0 < 7)]
  exact special lo hi (by omega) (by omega) (by omega) sj si

theorem seven_test (lo : 49 ≤ n) (hi : n ≤ 97)
    (hs : Feasible n (values s) (values t)) (hu : Feasible n (values u) (values v))
    (cs : values s ⊆ coreSet n) (ct : values t ⊆ coreSet n)
    (gu : SevenPart n (values u)) (gv : SevenPart n (values v))
    (d : Disjoint (values u) (values v)) :
    Valid (values s ∪ values u) (values t ∪ values v) ↔
      profile (lookup n) u v &&& forbid (profile (lookup n) s t) = 0 :=
  join_test hi (by decide : Nat.Prime 7) hs hu
    (fun _ h => core_excludes_seven lo hi (cs h))
    (fun _ h => core_excludes_seven lo hi (ct h))
    (seven_once gu) (seven_once gv) d (seven_covered lo hi gu gv)

theorem ordinary_covered {l r : Side} (hi : n ≤ 97)
    (hp : p ∈ primes n) (out : Outer n p)
    (h : ∀ x ∈ l ∪ r, ∃ i ∈ box (n/p), x=p*i) : Covered n l r := by
  rintro a _ ⟨x,y,lt,e,rfl⟩
  obtain ⟨i,b,rfl⟩ := h x (ends e).1
  obtain ⟨j,c,rfl⟩ := h y (ends e).2
  rw [reduced_scale out.1.pos]
  exact (ordinary hi hp out (mem_box.mp c).1 (Nat.lt_of_mul_lt_mul_left lt) (mem_box.mp b).2).1

end A397205Lean.Slots
