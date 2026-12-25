import A390791Lean.Transitions
/-! Exhaustive checks of all finite choices, by reduction in the kernel. -/
namespace A390791
open State
private instance decProfile (s : State) (p : Mask) : Decidable (Profile s p) := by
  unfold Profile; infer_instance
private instance decAllowed (s : State) (b z : Mask) : Decidable (Allowed s b z) := by
  unfold Allowed; infer_instance

private instance allMask (p : Mask → Prop) [DecidablePred p] : Decidable (∀ x, p x) :=
  decidable_of_iff (∀ a b c d : Bool, p (a,b,c,d)) (by simp only [Prod.forall])

private instance exMask (p : Mask → Prop) [DecidablePred p] : Decidable (∃ x, p x) :=
  decidable_of_iff (∃ a b c d : Bool, p (a,b,c,d)) (by simp only [Prod.exists])

private instance decCert (s : State) (b u : Mask) (o : Option State) :
    Decidable (Cert s b u o) := by
  cases o <;> unfold Cert <;> infer_instance

private instance decContract (s : State) (b u : Mask) : Decidable (Contract s b u) :=
  decidable_of_iff
    ((degrees (links s) b u = (2,2,2,2) → Cert s b u (step s b)) ∧
     (degrees (links s) b u ≠ (2,2,2,2) → next s b u = none))
    (by unfold Contract; split <;> simp_all)

set_option maxHeartbeats 8000000 in
theorem exhaustive (s : State) : ∀ b u, Contract s b u := by
  simp only [Prod.forall]
  cases s <;> decide +kernel

def run : {m : ℕ} → Drawing m → Option State
  | 0, _ => some A1
  | _+1, d => (run (fun i => d i.succ)).bind fun s => next s (d 0).1 (d 0).2

@[simp] theorem run_push {m : ℕ} (d : Drawing m) (b u : Mask) :
    run (push (b,u) d) = (run d).bind fun s => next s b u := by
  rw [run]
  simp only [push_succ,push_zero]

theorem invariant {m : ℕ} (d : Drawing m) :
    match run d with
    | none => Dead d
    | some s => Live d s := by
  induction m with
  | zero =>
    simp only [run]
    refine ⟨fun i => Fin.elim0 i, rfl, fun p => ?_⟩
    constructor
    · rintro ⟨c,_,⟨i,_⟩,_⟩
      exact Fin.elim0 i
    · exact fun h => (h.1 rfl).elim
  | succ m ih =>
    obtain ⟨⟨b,u⟩,d,rfl⟩ : ∃ a d', d = push a d' :=
      ⟨d 0, fun i => d i.succ, (Fin.cons_self_tail d).symm⟩
    have h := ih d
    rw [run_push]
    cases e : run d with
    | none =>
      rw [e] at h
      exact dead_push h b u
    | some s =>
      rw [e] at h
      exact extend h b u (exhaustive s b u)

theorem accepted {m : ℕ} (d : Drawing m) :
    Hamiltonian d ↔ run d = some A3 := by
  have h := invariant d
  rw [path_iff]
  cases e : run d with
  | none =>
    rw [e] at h
    constructor
    · rintro ⟨_,v,n⟩
      exact (h.elim (fun hv => hv v) (n empty)).elim
    · simp
  | some s =>
    rw [e] at h
    have hl : Live d s := h
    have crit : links s = dst ↔ s = A3 := by cases s <;> decide
    rw [hl.2.1,crit]
    constructor
    · exact fun hh => congrArg some hh.1
    · intro eq
      have es := Option.some.inj eq
      subst s
      exact ⟨rfl,hl.1,fun p hp => ((hl.2.2 p).mp hp).1 rfl⟩
end A390791
