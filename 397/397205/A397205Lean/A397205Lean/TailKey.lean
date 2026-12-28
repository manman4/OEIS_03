import A397205Lean.Tail
import A397205Lean.Levels

/-! Exact equality of returned lists for a fixed order of groups and
options. Evicting a cached list and rebuilding it gives the same result. -/
namespace A397205Lean.Tail
open Masks

private theorem flat {g : List Move} {f k : Move → List Path}
    (h : ∀ m ∈ g, f m = k m) : g.flatMap f = g.flatMap k := by
  induction g with
  | nil => rfl
  | cons m ms ih =>
    rw [List.flatMap_cons,List.flatMap_cons,h m List.mem_cons_self,
      ih (fun x hx => h x (List.mem_cons_of_mem _ hx))]

def Live (gs : Groups) (mask : ℕ) :=
  ∀ g ∈ gs, ∀ m ∈ g, m.flags &&& mask = m.flags

variable {singles : List Move} {gs : Groups} {mask d e : ℕ}

theorem run_eq (live : Live gs mask) (key : d &&& mask = e &&& mask) :
    run singles gs d = run singles gs e := by
  induction gs generalizing d e with
  | nil => rfl
  | cons g gs ih =>
    have next : Live gs mask := fun h hh => live h (List.mem_cons_of_mem _ hh)
    rw [run,run]
    have j : join g d (run singles gs) = join g e (run singles gs) := by
      unfold join
      apply flat
      intro m hm
      have sub := live g List.mem_cons_self m hm
      have f : m.flags &&& d = m.flags &&& e := by
        rw [← (mask_filter sub d).1,key,(mask_filter sub e).1]
      have k : (d ||| forbid m.flags) &&& mask = (e ||| forbid m.flags) &&& mask := by
        rw [Nat.and_or_distrib_right,Nat.and_or_distrib_right,key]
      rw [f,ih next k]
    rw [j]

theorem projected (live : Live gs mask) (d : ℕ) :
    run singles gs (d &&& mask) = run singles gs d :=
  run_eq live (by rw [Nat.and_assoc,Nat.and_self])

theorem reuse (live : Live gs mask) (key : d &&& mask = e &&& mask)
    {saved : List Path} (entry : saved = run singles gs d) :
    (∀ p ∈ saved, Legal singles gs e p) ∧
    ∀ p, Legal singles gs e p → ∃ q ∈ saved, Frontier.Dominates left right q p := by
  rw [entry,run_eq live key]
  exact ⟨fun _ h => sound h,fun _ h => covers h⟩

theorem max_iff (singles : List Move) (gs : Groups) (d a b best : ℕ) :
    (∀ p ∈ run singles gs d, (a+left p)*(b+right p) ≤ best) ↔
      ∀ p, Legal singles gs d p → (a+left p)*(b+right p) ≤ best := by
  constructor
  · intro upper p hp
    obtain ⟨q,hq,_,bound⟩ := at_end hp a b
    exact bound.trans (upper q hq)
  · exact fun upper p hp => upper p (sound hp)

end A397205Lean.Tail
