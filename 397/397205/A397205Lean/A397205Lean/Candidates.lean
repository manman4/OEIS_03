import A397205Lean.Bounds

/-! Exact score after a permitted placement of 49, and pruning of cached
upper bounds. The Boolean permissions must be independent of the tail when
using the delayed placement rule. -/
namespace A397205Lean

def placed (l r : Prop) [Decidable l] [Decidable r] (x y : ℕ) : ℕ :=
  if l ∧ (¬r ∨ x ≤ y) then (x+1)*y else if r then x*(y+1) else x*y

variable {l r : Prop} [Decidable l] [Decidable r] {x y a b : ℕ}

theorem placed_eq (l r : Prop) [Decidable l] [Decidable r] (x y : ℕ) :
    placed l r x y = x*y + max (if l then y else 0) (if r then x else 0) := by
  by_cases hl : l <;> by_cases hr : r <;>
    simp [placed,hl,hr,Nat.add_mul,Nat.mul_add] <;> split <;> omega

theorem placed_attained (l r : Prop) [Decidable l] [Decidable r] (x y : ℕ) :
    (l ∧ placed l r x y = (x+1)*y) ∨ (r ∧ placed l r x y = x*(y+1)) ∨
      placed l r x y = x*y := by
  unfold placed
  split
  · next h => exact Or.inl ⟨h.1,rfl⟩
  · split
    · next h => exact Or.inr (Or.inl ⟨h,rfl⟩)
    · exact Or.inr (Or.inr rfl)

theorem placed_optimal {v : ℕ} (h : (l ∧ v=(x+1)*y) ∨ (r ∧ v=x*(y+1)) ∨ v=x*y) :
    v ≤ placed l r x y := by
  rw [placed_eq]
  rcases h with ⟨h,rfl⟩ | ⟨h,rfl⟩ | rfl
  · rw [if_pos h,Nat.add_mul,one_mul]
    omega
  · rw [if_pos h,Nat.mul_add,mul_one]
    omega
  · omega

theorem placed_mono (l r : Prop) [Decidable l] [Decidable r] (h : x ≤ a) (k : y ≤ b) :
    placed l r x y ≤ placed l r a b := by
  rw [placed_eq,placed_eq]
  apply Nat.add_le_add (Nat.mul_le_mul h k)
  exact max_le_max (by split <;> simp_all) (by split <;> simp_all)

theorem placed_bound (l r : Prop) [Decidable l] [Decidable r] (x y : ℕ) :
    placed l r x y ≤ x*y + max x y := by
  rw [placed_eq]
  split <;> split <;> omega

theorem omit_le_top {left right : ℕ} (hl : (x+1)*y ≤ left) (hr : x*(y+1) ≤ right) :
    x*y ≤ max left right := by
  rw [Nat.add_mul,one_mul] at hl
  rw [Nat.mul_add,mul_one] at hr
  omega

theorem cache_prune {score top old best : ℕ} (upper : score ≤ top)
    (dropped : top ≤ old) (increases : old ≤ best) : score ≤ best :=
  upper.trans (dropped.trans increases)

theorem sorted_break {α : Type} {xs : List α} {c : α} {score : α → ℕ} {best : ℕ}
    (ordered : (c::xs).Pairwise (fun x y => score y ≤ score x))
    (stop : score c ≤ best) : ∀ x ∈ c::xs, score x ≤ best := by
  intro x hx
  rcases List.mem_cons.mp hx with rfl | hx
  · exact stop
  · exact ((List.pairwise_cons.mp ordered).1 x hx).trans stop

end A397205Lean

