import A390791Lean.Frontier
/-! A cut avoiding the origin is remembered by the outgoing rows it marks.
A nonempty cut invisible on the boundary can never be repaired. -/
namespace A390791
variable {m : ℕ}

def Dead (d : Drawing m) := ¬ Valid d ∨ Mark d empty

theorem dead_push {d : Drawing m} (h : Dead d) (b u : Mask) :
    Dead (push (b,u) d) := by
  rcases h with bad | ⟨c, hc, hn, he⟩
  · exact Or.inl fun h' => bad ((valid_push ..).mp h').1
  right
  refine ⟨push empty c, (closed_push ..).mpr ⟨hc, ?_, ?_⟩,
    (paint_push ..).mpr (Or.inr hn), ?_⟩
  · simp [flat,empty]
  · simp [he]
  · simp

/-- With a viable frontier, a new nonempty cut must colour some new vertex. -/
theorem mark_push {d : Drawing m} (ok : ¬ Mark d empty) (b u p : Mask) :
    Mark (push (b,u) d) p ↔ ∃ z, z ≠ empty ∧ flat b z = true ∧
      (meet z (top d) = empty ∨ Mark d (meet z (top d))) ∧ meet z u = p := by
  constructor
  · rintro ⟨c,hc,hn,hp⟩
    obtain ⟨z,c,rfl⟩ : ∃ z c', c = push z c' :=
      ⟨c 0, fun i => c i.succ, (Fin.cons_self_tail c).symm⟩
    obtain ⟨h,f,e⟩ := (closed_push ..).mp hc
    rw [boundary_push] at hp
    rw [paint_push] at hn
    refine ⟨z,?_,f,?_,hp⟩
    · intro eq
      subst z
      exact ok ⟨c,h,hn.resolve_left (by simp),e.symm.trans (empty_meet _)⟩
    · rw [e]
      by_cases ne : NonemptyPaint c
      · exact Or.inr ⟨c,h,ne,rfl⟩
      have he : c = blank m := by
        funext i
        by_contra h'
        exact ne ⟨i,h'⟩
      exact Or.inl (he ▸ boundary_blank d : boundary d c = empty)
  · rintro ⟨z,hz,hf,h,hp⟩
    have ex : ∃ c, Closed d c ∧ meet z (top d) = boundary d c := by
      rcases h with e | ⟨c,hc,_,he⟩
      · exact ⟨blank m,closed_blank d,e.trans (boundary_blank d).symm⟩
      · exact ⟨c,hc,he.symm⟩
    obtain ⟨c,hc,he⟩ := ex
    exact ⟨push z c,(closed_push ..).mpr ⟨hc,hf,he⟩,
      (paint_push ..).mpr (Or.inl hz),(boundary_push ..).trans hp⟩

theorem path_iff (d : Drawing m) :
    Hamiltonian d ↔ top d = dst ∧ Valid d ∧ ∀ p, ¬ Mark d p := by
  rw [padding]
  refine and_congr_right fun _ => and_congr_right fun _ => ?_
  constructor
  · rintro h p ⟨c,hc,hn,_⟩
    exact h ⟨c,hc,hn⟩
  · rintro h ⟨c,hc,hn⟩
    exact h _ ⟨c,hc,hn,rfl⟩
end A390791
