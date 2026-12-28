import A397205Lean.Compress
import A397205Lean.FullPath

/-! Exact suffixes. Each move retains the two actual selected sets.
The last move represents a distribution of singleton primes. -/
namespace A397205Lean.Tail
open Masks Frontier
structure Move where
  s : Side
  t : Side
  flags : ℕ

abbrev Path := List Move
abbrev Groups := List (List Move)

def left (p : Path) := (p.map fun x => x.s.card).sum
def right (p : Path) := (p.map fun x => x.t.card).sum

def lastRow (ps : List Path) := (ps.map left).foldr max 0

theorem last_covers {ps : List Path} {p : Path} (m : p ∈ ps) : left p ≤ lastRow ps := by
  induction ps with
  | nil => simp at m
  | cons q qs ih =>
    change left p ≤ max (left q) (lastRow qs)
    rcases List.mem_cons.mp m with rfl|h
    · exact le_max_left ..
    · exact (ih h).trans (le_max_right ..)

def join (g : List Move) (d : ℕ) (more : ℕ → List Path) :=
  g.flatMap fun m => if m.flags &&& d = 0 then
    (more (d ||| forbid m.flags)).map (m :: ·) else []

theorem join_mem {g : List Move} {d : ℕ} {more : ℕ → List Path} {p : Path} :
    p ∈ join g d more ↔ ∃ m ∈ g, m.flags &&& d = 0 ∧
      ∃ q ∈ more (d ||| forbid m.flags), m::q=p := by
  rw [join,List.mem_flatMap]
  apply exists_congr
  intro x
  by_cases h : x.flags &&& d = 0 <;> simp [h]

def run (singles : List Move) : Groups → ℕ → List Path
  | [], _ => singles.map fun m => [m]
  | g::gs, d =>
    let ps := join g d (run singles gs)
    compress left right ps (lastRow ps)

inductive Legal (singles : List Move) : Groups → ℕ → Path → Prop
  | stop {m d} (mem : m ∈ singles) : Legal singles [] d [m]
  | step {g gs d m p} (mem : m ∈ g) (ok : m.flags &&& d = 0)
      (rest : Legal singles gs (d ||| forbid m.flags) p) :
      Legal singles (g::gs) d (m::p)

variable {singles : List Move} {gs : Groups} {d : ℕ} {p : Path}

theorem sound (h : p ∈ run singles gs d) : Legal singles gs d p := by
  induction gs generalizing p d with
  | nil =>
    obtain ⟨m,mem,rfl⟩ := List.mem_map.mp h
    exact .stop mem
  | cons g gs ih =>
    rw [run] at h
    obtain ⟨m,mem,ok,q,hq,rfl⟩ := join_mem.mp (compress_mem left right h)
    exact .step mem ok (ih hq)

theorem covers (h : Legal singles gs d p) :
    ∃ q ∈ run singles gs d, Dominates left right q p := by
  induction h with
  | @stop m d hm =>
    exact ⟨[m],List.mem_map.mpr ⟨m,hm,rfl⟩,le_rfl,le_rfl⟩
  | @step g gs d m p mem ok rest ih =>
    obtain ⟨q,mq,a,b⟩ := ih
    have hit : m::q ∈ join g d (run singles gs) :=
      join_mem.mpr ⟨m,mem,ok,q,mq,rfl⟩
    obtain ⟨r,mr,c,e⟩ := compress_covers left right hit (last_covers hit)
    rw [run]
    refine ⟨r,mr,le_trans ?_ c,le_trans ?_ e⟩
    · exact Nat.add_le_add_left a _
    · exact Nat.add_le_add_left b _

theorem at_end (h : Legal singles gs d p) (a b : ℕ) :
    ∃ q ∈ run singles gs d, Legal singles gs d q ∧
      (a+left p)*(b+right p) ≤ (a+left q)*(b+right q) := by
  obtain ⟨q,mq,dom⟩ := covers h
  exact ⟨q,mq,sound mq,Frontier.score left right dom a b⟩

end A397205Lean.Tail
