import A390791Lean.Counting
/-! Reduction of the two-column transfer to the symmetric and antisymmetric coordinates. -/
namespace A390791
def S (k : ℕ) := (dist k).1 + (dist k).2.1
def R (k : ℕ) := (dist k).2.2.1 + (dist k).2.2.2.1 + (dist k).2.2.2.2
def D (k : ℕ) := (dist k).1 - (dist k).2.1
def H (k : ℕ) := (dist k).2.2.1 - (dist k).2.2.2.1

theorem symmetric (k : ℕ) :
    S (k+1) = 10*S k + 8*R k ∧ R (k+1) = 12*S k + 10*R k := by
  simp only [S,R,dist,rowT]
  constructor <;> ring

theorem antisymmetric (k : ℕ) :
    D (k+1) = -2*D k - 2*H k ∧ H (k+1) = 4*D k + 3*H k := by
  simp only [D,H,dist,rowT]
  constructor <;> ring

theorem S_rec (k : ℕ) : S (k+2) = 20*S (k+1) - 4*S k := by
  rw [(symmetric (k+1)).1,(symmetric k).1,(symmetric k).2]
  ring

theorem D_rec (k : ℕ) : D (k+2) = D (k+1) - 2*D k := by
  rw [(antisymmetric (k+1)).1,(antisymmetric k).1,(antisymmetric k).2]
  ring

theorem split_count (n : ℕ) : 2*(a n : ℤ) = S (n+1) - D (n+1) := by
  rw [path_count,S,D]
  ring
end A390791
