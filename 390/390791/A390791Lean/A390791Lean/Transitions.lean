import A390791Lean.Connectivity
/-! Sixteen exact boundary signatures and the local correctness contract. -/
namespace A390791
inductive State where
  | A1 | B12 | B13 | B14 | A2 | B21 | B23 | B24 | A3 | B31 | B32 | B34 | A4 | B41 | B42 | B43
  deriving DecidableEq, Repr
open State

/-- A_i has one link at i. B_ij has all links except j, with i rooted. -/
def links : State → Mask
  | A1 => (true,false,false,false)
  | B12 => (true,false,true,true)
  | B13 => (true,true,false,true)
  | B14 => (true,true,true,false)
  | A2 => (false,true,false,false)
  | B21 => (false,true,true,true)
  | B23 => (true,true,false,true)
  | B24 => (true,true,true,false)
  | A3 => (false,false,true,false)
  | B31 => (false,true,true,true)
  | B32 => (true,false,true,true)
  | B34 => (true,true,true,false)
  | A4 => (false,false,false,true)
  | B41 => (false,true,true,true)
  | B42 => (true,false,true,true)
  | B43 => (true,true,false,true)


/-- The possible nonempty cut is the component not attached to the start. -/
def pair : State → Mask
  | A1 => empty
  | B12 => (false,false,true,true)
  | B13 => (false,true,false,true)
  | B14 => (false,true,true,false)
  | A2 => empty
  | B21 => (false,false,true,true)
  | B23 => (true,false,false,true)
  | B24 => (true,false,true,false)
  | A3 => empty
  | B31 => (false,true,false,true)
  | B32 => (true,false,false,true)
  | B34 => (true,true,false,false)
  | A4 => empty
  | B41 => (false,true,true,false)
  | B42 => (true,false,true,false)
  | B43 => (true,true,false,false)

/-- Candidate table. All entries, including failures, are proved in Enumeration. -/
def step : State → Mask → Option State
  | A1, (false,true,false,true) => some B41
  | A1, (false,true,true,false) => some B13
  | A1, (false,true,true,true) => some A2
  | A1, (true,false,true,false) => some B21
  | A1, (true,true,true,false) => some A4
  | B12, (false,true,false,false) => some B13
  | B12, (false,true,false,true) => some A2
  | B12, (true,false,false,false) => some B21
  | B12, (true,true,false,false) => some A4
  | B13, (false,false,true,false) => some B14
  | B13, (false,true,false,false) => some B12
  | B13, (false,true,false,true) => some A3
  | B13, (true,false,true,false) => some A3
  | B14, (false,false,false,true) => some B41
  | B14, (false,false,true,false) => some B13
  | B14, (false,false,true,true) => some A2
  | B14, (true,false,true,false) => some A4
  | A2, (false,false,true,true) => some B24
  | A2, (false,true,false,true) => some B32
  | A2, (false,true,true,true) => some A1
  | A2, (true,false,true,false) => some B12
  | A2, (true,false,true,true) => some A3
  | B21, (false,false,false,true) => some B24
  | B21, (false,true,false,true) => some A1
  | B21, (true,false,false,false) => some B12
  | B21, (true,false,false,true) => some A3
  | B23, (false,false,true,false) => some B24
  | B23, (false,true,false,false) => some B32
  | B23, (false,true,true,false) => some A1
  | B23, (true,false,true,false) => some A3
  | B24, (false,false,false,true) => some B21
  | B24, (false,false,true,false) => some B23
  | B24, (false,true,false,true) => some A4
  | B24, (true,false,true,false) => some A4
  | A3, (false,true,false,true) => some B23
  | A3, (true,false,false,true) => some B31
  | A3, (true,false,true,false) => some B43
  | A3, (true,false,true,true) => some A2
  | A3, (true,true,false,true) => some A4
  | B31, (false,false,false,true) => some B34
  | B31, (false,true,false,true) => some A1
  | B31, (true,false,false,false) => some B32
  | B31, (true,false,true,false) => some A1
  | B32, (false,true,false,false) => some B23
  | B32, (true,false,false,false) => some B31
  | B32, (true,false,true,false) => some A2
  | B32, (true,true,false,false) => some A4
  | B34, (false,false,false,true) => some B31
  | B34, (false,false,true,false) => some B43
  | B34, (false,false,true,true) => some A2
  | B34, (false,true,false,true) => some A4
  | A4, (false,true,false,true) => some B14
  | A4, (true,false,true,false) => some B34
  | A4, (true,true,false,false) => some B42
  | A4, (true,true,false,true) => some A3
  | A4, (true,true,true,false) => some A1
  | B41, (false,false,false,true) => some B14
  | B41, (true,false,false,false) => some B42
  | B41, (true,false,false,true) => some A3
  | B41, (true,false,true,false) => some A1
  | B42, (false,true,false,false) => some B43
  | B42, (false,true,false,true) => some A2
  | B42, (true,false,false,false) => some B41
  | B42, (true,false,true,false) => some A2
  | B43, (false,false,true,false) => some B34
  | B43, (false,true,false,false) => some B42
  | B43, (false,true,false,true) => some A3
  | B43, (false,true,true,false) => some A1
  | _, _ => none

def Profile (s : State) (p : Mask) : Prop := pair s ≠ empty ∧ p = pair s

def Live {m : ℕ} (d : Drawing m) (s : State) : Prop :=
  Valid d ∧ top d = links s ∧ ∀ p, Mark d p ↔ Profile s p

def Allowed (s : State) (b z : Mask) : Prop :=
  z ≠ empty ∧ flat b z = true ∧
    (meet z (links s) = empty ∨ Profile s (meet z (links s)))

/-- Given a new vertex cut z, all nonempty markings must give exactly
the advertised component, and this component must be attainable. -/
def Cert (s : State) (b u : Mask) : Option State → Prop
  | none => ∃ z, Allowed s b z ∧ meet z u = empty
  | some t => u = links t ∧
      (∀ z, Allowed s b z → Profile t (meet z u)) ∧
      (pair t ≠ empty → ∃ z, Allowed s b z)

def next (s : State) (b u : Mask) : Option State :=
  match step s b with
  | none => none
  | some t => if u = links t then some t else none

def Contract (s : State) (b u : Mask) : Prop :=
  if degrees (links s) b u = (2,2,2,2) then Cert s b u (step s b)
  else next s b u = none

theorem extend {m : ℕ} {d : Drawing m} {s : State} (h : Live d s)
    (b u : Mask) (cert : Contract s b u) :
    match next s b u with
    | none => Dead (push (b,u) d)
    | some t => Live (push (b,u) d) t := by
  obtain ⟨hv,ht,hp⟩ := h
  have ok : ¬ Mark d empty := fun hm => by
    obtain ⟨ne,e⟩ := (hp _).mp hm
    exact ne e.symm
  have newmark (p) : Mark (push (b,u) d) p ↔
      ∃ z, Allowed s b z ∧ meet z u = p := by
    rw [mark_push ok]
    simp only [ht,hp,Allowed,and_assoc]
  unfold Contract at cert
  split at cert
  next hd =>
    cases hs : step s b with
    | none =>
      rw [hs, Cert] at cert
      simp only [next, hs]
      exact Or.inr ((newmark empty).mpr cert)
    | some t =>
      rw [hs, Cert] at cert
      obtain ⟨he,hall,hex⟩ := cert
      simp only [next, hs, if_pos he]
      refine ⟨(valid_push ..).mpr ⟨hv,by rw [ht]; exact hd⟩,
        (top_push ..).trans he, fun p => ?_⟩
      rw [newmark]
      constructor
      · rintro ⟨z,hz,rfl⟩
        exact hall z hz
      · rintro ⟨ne,rfl⟩
        obtain ⟨z,hz⟩ := hex ne
        exact ⟨z,hz,(hall z hz).2⟩
  next hd =>
    rw [cert]
    exact Or.inl fun v => hd (ht ▸ ((valid_push ..).mp v).2)

end A390791
