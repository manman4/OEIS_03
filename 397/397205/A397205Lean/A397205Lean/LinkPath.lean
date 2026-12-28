import A397205Lean.Cached
import A397205Lean.ExactTail
import A397205Lean.StageBounds

namespace A397205Lean.EarlySearch
open Masks Tail Profiles
abbrev Rows := List Group

def entry (m : Move) : Entry := ⟨Profiles.low m.flags,m.s.card,m.t.card⟩

/-- Projecting may reorder the options. The full projected list is
taken before the row construction discards dominated entries. -/
inductive MatchRows : Groups → Rows → Prop
  | nil : MatchRows [] []
  | cons {g gs r rs} (mem : ∀ m ∈ g, entry m ∈ r)
      (rest : MatchRows gs rs) : MatchRows (g::gs) (r::rs)

variable {gs : Groups} {rs : Rows} {p d w n : ℕ} {xs : List ℕ} {ms : Path}

theorem path (e : scan w = p::xs) (h : values w = singles n)
    (matchRows : MatchRows gs rs) (ok : Legal (endings p xs) gs d ms) :
    Full (singles n).card rs d (left ms) (right ms) := by
  induction ok generalizing rs with
  | stop mem =>
    cases matchRows
    obtain ⟨i,hi,rfl⟩ := endings_mem.mp mem
    apply Full.single
    have a := (Allocation.sizes e h).mp
      ⟨i,hi,rfl,rfl⟩
    simpa [base,left,right,Tail.terminal] using a
  | @step g gs d m ms mem pass _ ih =>
    cases matchRows with
    | @cons _ _ r rs sub rest =>
      have more := ih rest
      have b := Full.step (g:=r) (gs:=rs) (f:=m.flags) (d:=d) (extra:=0)
        (i:=left ms) (j:=right ms) (x:=m.s.card) (y:=m.t.card) (sub m mem)
        pass (by simpa using more)
      simpa only [left,right,List.map_cons,List.sum_cons,Nat.add_comm] using b

theorem legal_project {last : List Move} {mask : ℕ} (live : Live gs mask)
    (ok : Legal last gs d ms) : Legal last gs (d &&& mask) ms := by
  suffices ∀ e, d &&& mask = e &&& mask → Legal last gs e ms by
    exact this _ (by rw [Nat.and_assoc,Nat.and_self])
  induction ok with
  | stop mem => exact fun _ _ => .stop mem
  | @step g gs d m ms mem pass _ ih =>
    intro e eq
    have sub := live g List.mem_cons_self m mem
    have a : m.flags &&& e = m.flags &&& d := by
      rw [← (mask_filter sub e).1,← eq,(mask_filter sub d).1]
    refine .step mem (a.trans pass) (ih (fun _ u => live _ (List.mem_cons_of_mem _ u)) _ ?_)
    rw [Nat.and_or_distrib_right,Nat.and_or_distrib_right,eq]

end A397205Lean.EarlySearch
