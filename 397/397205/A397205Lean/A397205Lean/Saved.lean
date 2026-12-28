import A397205Lean.Stages

/-! Snapshot of the table just before each reverse-loop update. We retain
only the initial segment of snapshots needed by the early group search. -/
namespace A397205Lean.Profiles

def build (ban : ℕ → ℕ) (len : ℕ) : List Group → Table × List Table
  | [] => (seed len, [])
  | g::gs =>
    let tail := build ban len gs
    (add ban g tail.1, tail.1 :: tail.2)

variable {ban : ℕ → ℕ} {len j e : ℕ} {gs : List Group}

theorem all_groups (ban : ℕ → ℕ) (len : ℕ) (gs : List Group) :
    (build ban len gs).1 = table ban len gs := by
  induction gs with
  | nil => rfl
  | cons g gs ih =>
    change add ban g (build ban len gs).1 = add ban g (table ban len gs)
    rw [ih]

theorem saved_at (ban : ℕ → ℕ) (len : ℕ) (hj : j < gs.length) :
    (build ban len gs).2[j]? = some (table ban len (gs.drop (j+1))) := by
  induction gs generalizing j with
  | nil => simp at hj
  | cons g gs ih =>
    cases j with
    | zero => simp [build,all_groups]
    | succ j =>
      simp only [build,List.getElem?_cons_succ,List.drop_succ_cons]
      exact ih (by simpa using hj)

theorem early_at (ban : ℕ → ℕ) (len : ℕ) (hj : j < e) (he : e ≤ gs.length) :
    ((build ban len gs).2.take e)[j]? = some (table ban len (gs.drop (j+1))) := by
  rw [List.getElem?_take_of_lt hj]
  exact saved_at ban len (hj.trans_le he)

def finish (ban : ℕ → ℕ) (len : ℕ) (gs : List Group) (seven : Group) :
    Option Table × Table :=
  let prev := (build ban len gs).1
  match seven with
  | [] => (none,prev)
  | x::xs => (some prev,add ban (x::xs) prev)

theorem no_seven (ban : ℕ → ℕ) (len : ℕ) (gs : List Group) :
    finish ban len gs [] = (none,table ban len gs) := by
  simp [finish,all_groups]

theorem with_seven (ban : ℕ → ℕ) (len : ℕ) (gs : List Group) (x : Entry) (xs : Group) :
    finish ban len gs (x::xs) =
      (some (table ban len gs),table ban len ((x::xs)::gs)) := by
  simp [finish,all_groups,table]

theorem empty_option {x : Entry} (h : x.flags = 0) (a : x.left = 0)
    (b : x.right = 0) (z : ban 0 = 0) {g : Group} (mem : x ∈ g)
    {d i j : ℕ} (hr : reachable ban len gs d i j) :
    reachable ban len (g::gs) d i j := by
  change extend ban g (reachable ban len gs) d i j
  exact ⟨x,mem,by simp [h],i,j,by simpa [h,z] using hr,by simp [a],by simp [b]⟩

end A397205Lean.Profiles
