import A397205Lean.TailKey

/-! The cache is indexed by stage and bucket. A key is published on
entry. While its computation is active only deeper stages are accessed.
The set of returned entries is proof data, never part of the cache. -/
namespace A397205Lean.Seen
open Tail

abbrev Cache := ℕ → ℕ → ℕ
abbrev History := ℕ → ℕ → Prop
def empty : Cache := fun _ _ => 2^128-1
def put (c : Cache) (j b key : ℕ) : Cache :=
  fun i k => if i=j ∧ k=b then key else c i k

def Safe (c : Cache) (past : History) (level : ℕ) :=
  ∀ i ≥ level, ∀ b, c i b ≠ 2^128-1 → past i (c i b)

def Locals (c c' : Cache) (level : ℕ) :=
  ∀ i < level, ∀ b, c' i b = c i b

variable {c c' : Cache} {past later : History} {j b key : ℕ}

theorem initial (past : History) : Safe empty past 0 := by simp [Safe,empty]

theorem descend (safe : Safe c past j) :
    Safe (put c j b key) past (j+1) ∧ Locals c (put c j b key) j := by
  constructor
  · intro i ge k
    rw [put,if_neg (by omega)]
    exact safe _ (by omega) k
  · intro i lt k
    rw [put,if_neg (by omega)]

theorem returned (safe : Safe c past j)
    (locality : Locals (put c j b key) c' (j+1))
    (deep : Safe c' later (j+1)) (inc : ∀ i x, past i x → later i x)
    (finished : later j key) : Safe c' later j := by
  intro i le k
  rcases le.eq_or_lt with rfl|lt
  · rw [locality _ (by omega),put]
    split
    · exact fun _ => finished
    · exact fun ne => inc _ _ (safe _ le _ ne)
  · exact deep i lt k

theorem hit {a t d : ℕ} (safe : Safe c past j) (hd : d < 2^84)
    (ha : a ≤ 97) (ht : t ≤ 97) (eq : c j b = Keys.state d a t) :
    past j (Keys.state d a t) := by
  rw [← eq]
  exact safe j le_rfl b (eq ▸ (Keys.state_sentinel hd ha ht).2)

end A397205Lean.Seen
