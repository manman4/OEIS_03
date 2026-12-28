import A397205Lean.VisitLinks
import A397205Lean.Options

/-! Each side is stored both by index in the increasing core and by
integer value. A register also stores its extra same-side ratios. -/
namespace A397205Lean.Visit
open Masks Slots Finset

structure Reg where
  idx : ℕ
  bits : ℕ
  extra : ℕ

def Reg.set (r : Reg) := values r.bits

structure Reg.OK (order : ℕ → ℕ) (xs : List Pair) (i : ℕ) (r : Reg) : Prop where
  size : r.idx < 2^i
  agree : (positions r.idx).image order = r.set
  more : ExtraWord xs (Old r.set) r.extra

def Reg.put (r : Reg) (i x e : ℕ) : Reg :=
  ⟨r.idx ||| 2^i, r.bits ||| bit x, r.extra ||| e⟩

structure Layout (n len : ℕ) (order : ℕ → ℕ) : Prop where
  inc : ∀ i j, i < j → j < len → order i < order j
  mem : ∀ i, i < len → order i ∈ coreSet n

variable {n len i e x : ℕ} {order : ℕ → ℕ} {xs : List Pair} {r : Reg}

theorem Reg.empty (order : ℕ → ℕ) (xs : List Pair) : OK order xs 0 ⟨0,0,0⟩ := by
  constructor
  · decide
  · simp [set,positions,values]
  · simp [ExtraWord,Old,set,values_zero]

theorem Reg.OK.later (h : OK order xs i r) : OK order xs (i+1) r :=
  ⟨by rw [pow_succ]; have := h.size; omega,h.agree,h.more⟩

theorem Reg.OK.prior (h : OK order xs i r) (l : Layout n len order)
    (lt : i < len) : Earlier (order i) r.set := by
  intro y hy
  rw [← h.agree] at hy
  obtain ⟨j,hj,rfl⟩ := mem_image.mp hy
  exact l.inc _ _ (positions_bound h.size hj) lt

theorem Reg.OK.subset (h : OK order xs i r) (l : Layout n len order)
    (le : i ≤ len) : r.set ⊆ coreSet n := by
  rw [← h.agree]
  intro _ hy
  obtain ⟨j,hj,rfl⟩ := mem_image.mp hy
  exact l.mem _ (lt_of_lt_of_le (positions_bound h.size hj) le)

theorem Reg.OK.number (h : OK order xs i r) (l : Layout n len order)
    (le : i ≤ len) : r.set.card = (positions r.idx).card := by
  rw [← h.agree]
  apply card_image_of_injOn
  intro a ha b hb eq
  have a' := lt_of_lt_of_le (positions_bound h.size ha) le
  have b' := lt_of_lt_of_le (positions_bound h.size hb) le
  rcases lt_trichotomy a b with lt|same|lt
  · exact ((l.inc a b lt b').ne eq).elim
  · exact same
  · exact ((l.inc b a lt a').ne eq.symm).elim

theorem Reg.put_set (r : Reg) (i e : ℕ) (hx : 0 < x) :
    (r.put i x e).set = insert x r.set := value_bit _ hx

theorem Reg.OK.add (h : OK order xs i r) (l : Layout n len order)
    (lt : i < len) (add : ExtraWord xs (New (order i) r.set) e) :
    OK order xs (i+1) (r.put i (order i) e) := by
  have hx := (mem_box.mp (mem_core.mp (l.mem i lt)).1).1
  constructor
  · have eq : 2^i + r.idx = (2^i ||| r.idx) := by
      simpa only [Nat.shiftLeft_eq,one_mul] using (Nat.shiftLeft_add_eq_or_of_lt h.size (a:=1))
    change r.idx ||| 2^i < _
    rw [Nat.or_comm,← eq,pow_succ]
    have := h.size
    omega
  · rw [put_set _ _ _ hx]
    exact (indexed order r.idx i).trans (congrArg (insert (order i)) h.agree)
  · rw [put_set _ _ _ hx]
    exact update_extra (h.prior l lt) h.more add

end A397205Lean.Visit
