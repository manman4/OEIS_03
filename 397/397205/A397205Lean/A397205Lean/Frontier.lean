import A397205Lean.Candidates

/-! The frontier stores actual witnesses. Domination compares their two
sizes, without imposing inclusion of the underlying sets. -/
namespace A397205Lean.Frontier

variable {α : Type} (left right : α → ℕ)

def Dominates (u v : α) := left v ≤ left u ∧ right v ≤ right u

theorem score {u v : α} (h : Dominates left right u v) (a b : ℕ) :
    (a + left v)*(b + right v) ≤ (a + left u)*(b + right u) :=
  Nat.mul_le_mul (Nat.add_le_add_left h.1 _) (Nat.add_le_add_left h.2 _)

theorem delayed {u v : α} (h : Dominates left right u v) (a b : ℕ)
    (l r : Prop) [Decidable l] [Decidable r] :
    placed l r (a + left v) (b + right v) ≤ placed l r (a + left u) (b + right u) :=
  placed_mono l r (Nat.add_le_add_left h.1 _) (Nat.add_le_add_left h.2 _)

/-- A missing row corresponds to the negative sentinel. -/
def update (x : α) : Option α → Option α
  | none => some x
  | some y => if right y < right x then some x else some y

def row : List α → Option α
  | [] => none
  | x::xs => update right x (row xs)

theorem row_mem {xs : List α} {v : α} (h : row right xs = some v) : v ∈ xs := by
  induction xs with
  | nil => simp [row] at h
  | cons x xs ih =>
    rw [row] at h
    cases e : row right xs with
    | none => simp [e,update] at h; exact List.mem_cons.mpr (.inl h.symm)
    | some y =>
      rw [e,update] at h
      split at h
      · exact List.mem_cons.mpr (.inl (Option.some.inj h).symm)
      · exact List.mem_cons.mpr (.inr (ih (e.trans h)))

theorem row_best {xs : List α} {x : α} (h : x ∈ xs) :
    ∃ v, row right xs = some v ∧ right x ≤ right v := by
  induction xs with
  | nil => simp at h
  | cons y ys ih =>
    rw [row]
    rcases List.mem_cons.mp h with rfl | hx
    · cases e : row right ys with
      | none => exact ⟨x,rfl,le_rfl⟩
      | some v =>
        simp only [update]
        split
        · exact ⟨x,rfl,le_rfl⟩
        · exact ⟨v,rfl,by omega⟩
    · obtain ⟨v,e,k⟩ := ih hx
      rw [e,update]
      split
      · exact ⟨y,rfl,by omega⟩
      · exact ⟨v,rfl,k⟩

theorem by_size {xs : List α} {x : α} (h : x ∈ xs) :
    ∃ v, row right (xs.filter (fun y => left y == left x)) = some v ∧
      v ∈ xs ∧ Dominates left right v x := by
  have hx' : x ∈ xs.filter (fun y => left y == left x) :=
    List.mem_filter.mpr ⟨h,by simp⟩
  obtain ⟨v,e,k⟩ := row_best right hx'
  obtain ⟨hv,hx⟩ := List.mem_filter.mp (row_mem right e)
  exact ⟨v,e,hv,(eq_of_beq hx).ge,k⟩

/-- Scan rows from largest left size downwards. The threshold is the
previous highest right size plus one, initially zero. -/
def scan : ℕ → List α → List α
  | _, [] => []
  | cut, x::xs =>
    if cut ≤ right x then x :: scan (right x + 1) xs else scan cut xs

theorem scan_mem {xs : List α} {x : α} {cut : ℕ} (h : x ∈ scan right cut xs) :
    x ∈ xs := by
  induction xs generalizing cut with
  | nil => simp [scan] at h
  | cons y ys ih =>
    rw [scan] at h
    split at h
    · exact List.mem_cons.mpr ((List.mem_cons.mp h).imp_right ih)
    · exact List.mem_cons_of_mem _ (ih h)

theorem scan_covers {xs : List α} {x : α} {cut : ℕ}
    (ord : xs.Pairwise (fun u v => left v ≤ left u)) (h : x ∈ xs) (k : cut ≤ right x) :
    ∃ v ∈ scan right cut xs, Dominates left right v x := by
  induction xs generalizing cut with
  | nil => simp at h
  | cons y ys ih =>
    obtain ⟨head,tail⟩ := List.pairwise_cons.mp ord
    rw [scan]
    split
    · by_cases e : right x ≤ right y
      · exact ⟨y,List.mem_cons_self, (List.mem_cons.mp h).elim
          (fun a => a ▸ le_rfl) (head x),e⟩
      · have hx := (List.mem_cons.mp h).resolve_left (by intro a; subst x; exact e le_rfl)
        obtain ⟨v,hv,d⟩ := ih tail hx (show right y + 1 ≤ right x by omega)
        exact ⟨v,List.mem_cons_of_mem _ hv,d⟩
    · exact ih tail ((List.mem_cons.mp h).resolve_left (by intro a; subst x; omega)) k

end A397205Lean.Frontier

