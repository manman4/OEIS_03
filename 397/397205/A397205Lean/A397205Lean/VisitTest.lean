import A397205Lean.VisitBits

namespace A397205Lean.Visit
open Finset Slots Masks

variable {n x h f g es et : ℕ} {s t : Side} {xs : List Pair}

theorem test (v : Feasible n s t) (early : Earlier x s) (c : insert x s ⊆ coreSet n)
    (d : Disjoint (insert x s) t) (all : ∀ z, Extra n z → z ∈ xs)
    (extra : ExtraWord xs (New x s) es) (old : ExtraWord xs (Old t) et)
    (links : Links n x s f) (read : ∀ z ∈ entries n, field g (rank n z) .ss ↔ Old t z) :
    es &&& et = 0 ∧ f &&& g = 0 ↔ Valid (insert x s) t := by
  rw [insertion v (mem_core.mp (c (mem_insert_self ..))).1 early]
  constructor
  · rintro ⟨a,b⟩ ⟨z,l,r⟩
    rcases stored c v.right d l r with m|m
    · exact (main_overlap links read).mpr ⟨z,m,l,r⟩ b
    · exact (word_overlap extra old).mpr ⟨z,all _ m,l,r⟩ a
  · intro no
    constructor
    · by_contra ne
      obtain ⟨z,_,u⟩ := (word_overlap extra old).mp ne
      exact no ⟨_,u⟩
    · by_contra ne
      obtain ⟨z,_,u⟩ := (main_overlap links read).mp ne
      exact no ⟨_,u⟩

theorem test_left (hi : n ≤ 97) (v : Feasible n s t) (early : Earlier x s)
    (c : insert x s ⊆ coreSet n) (d : Disjoint (insert x s) t)
    (all : ∀ z, Extra n z → z ∈ xs) (extra : ExtraWord xs (New x s) es)
    (old : ExtraWord xs (Old t) et) (links : Links n x s f) (main : Main n s t h) :
    es &&& et = 0 ∧ f &&& forbid h = 0 ↔ Valid (insert x s) t := by
  apply test v early c d all extra old links
  intro z m
  have lim := (slot_size hi m).1
  rw [forbid_spec _ (show rank n z < 32 by omega),Lane.forbids,main.slot m]
  simp only [has,Old,Lane.blocked,endpoints]
  constructor
  · rintro ⟨a,b,l,⟨u,w⟩,e⟩
    exact ⟨a,u,b,w,l,e⟩
  · rintro ⟨a,u,b,w,l,e⟩
    exact ⟨a,b,l,⟨u,w⟩,e⟩

theorem test_right (v : Feasible n s t) (early : Earlier x t)
    (c : insert x t ⊆ coreSet n) (d : Disjoint s (insert x t))
    (all : ∀ z, Extra n z → z ∈ xs) (extra : ExtraWord xs (New x t) et)
    (old : ExtraWord xs (Old s) es) (links : Links n x t f) (main : Main n s t h) :
    et &&& es = 0 ∧ f &&& h = 0 ↔ Valid s (insert x t) := by
  have flip : Valid s (insert x t) ↔ Valid (insert x t) s := ⟨Valid.swap,Valid.swap⟩
  rw [flip]
  apply test v.swap early c d.symm all extra old links
  intro z m
  rw [main.slot m]
  simp only [has,Old,endpoints]
  constructor
  · rintro ⟨a,b,l,⟨u,w⟩,e⟩
    exact ⟨a,u,b,w,l,e⟩
  · rintro ⟨a,u,b,w,l,e⟩
    exact ⟨a,b,l,⟨u,w⟩,e⟩

end A397205Lean.Visit
