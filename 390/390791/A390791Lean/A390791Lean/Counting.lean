import A390791Lean.Enumeration
import A390791Lean.Transfer
/-! Weighted counting over the actual edge drawings, including rejected drawings. -/
namespace A390791
open State

def total (m : ℕ) (w : Weight) : ℤ :=
  ∑ d : Drawing m, value w (run d)

theorem sum_outgoing (f : Weight) (s : State) (b : Mask) :
    (∑ u : Mask, value f (next s b u)) = value f (step s b) := by
  cases h : step s b with
  | none => simp [next,h,value]
  | some t =>
    simp only [next, h, apply_ite (value f)]
    simp [value]

theorem total_succ (m : ℕ) (w : Weight) : total (m+1) w = total m (advance w) := by
  let e := Fin.consEquiv (n := m) (fun _ => Column)
  unfold total
  rw [← Equiv.sum_comp e]
  rw [Fintype.sum_prod_type, Finset.sum_comm]
  refine Finset.sum_congr rfl fun d _ => ?_
  rw [Fintype.sum_prod_type]
  change (∑ b : Mask, ∑ u : Mask, value w (run (push (b,u) d))) =
    value (advance w) (run d)
  simp only [run_push]
  cases run d with
  | none => simp [value]
  | some s =>
    simp only [Option.bind_some, value, advance]
    exact Finset.sum_congr rfl fun b _ => sum_outgoing w s b

theorem counts (k : ℕ) (v : Vec) : total (2*k) (evenW v) = dot (dist k) v := by
  induction k generalizing v with
  | zero =>
    rw [Nat.mul_zero,total,Fintype.sum_unique]
    simp [run,value,evenW,dist,dot]
  | succ k ih =>
    rw [Nat.mul_succ,total_succ,total_succ,double_step,ih,dual,dist]

theorem indicator {m : ℕ} (d : Drawing m) [Decidable (Hamiltonian d)] :
    value (evenW (0,1,0,0,0)) (run d) = if Hamiltonian d then 1 else 0 := by
  simp only [accepted]
  cases run d with
  | none => rfl
  | some s => cases s <;> rfl

theorem path_count (n : ℕ) : (a n : ℤ) = (dist (n+1)).2.1 := by
  classical
  have ht : total (2*n+2) (evenW (0,1,0,0,0)) = (a n : ℤ) := by
    unfold total a
    rw [Fintype.card_subtype, ← Finset.sum_boole (R := ℤ)]
    exact Finset.sum_congr rfl fun d _ => indicator d
  rw [← ht, ← Nat.mul_succ, counts]
  simp [dot]
end A390791
