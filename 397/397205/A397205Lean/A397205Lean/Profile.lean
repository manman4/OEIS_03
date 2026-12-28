import A397205Lean.Features

/-! Split the profile into two same-side unions and one directed
cross union. Interleaving the OR operations gives the same bits. -/
namespace A397205Lean.Masks
variable {r : RatioTable} {a b : Lane} {k s t : ℕ}

def internal (r : RatioTable) (b : Lane) : List ℕ → ℕ
  | [] => 0
  | x::xs => (within r x xs <<< offset b) ||| internal r b xs

def occurs (r : RatioTable) (k : ℕ) (s : ℕ) :=
  ∃ x ∈ values s, ∃ y ∈ values s, x < y ∧ field (r x y) k .ss

theorem internal_spec (h : Aligned r) {xs : List ℕ} (ord : xs.Pairwise (· < ·)) :
    field (internal r b xs) k a ↔
      ∃ x ∈ xs, ∃ y ∈ xs, x < y ∧ a=b ∧ field (r x y) k .ss := by
  induction xs with
  | nil => simp [field,internal]
  | cons z zs ih =>
    obtain ⟨first,rest⟩ := List.pairwise_cons.mp ord
    rw [internal]
    change (within r z zs <<< offset b ||| internal r b zs).testBit (4*k+offset a) = true ↔ _
    rw [Nat.testBit_or,Bool.or_eq_true]
    change field (within r z zs <<< offset b) k a ∨ field (internal r b zs) k a ↔ _
    rw [within_spec h,ih rest]
    constructor
    · rintro (⟨y,hy,e⟩|⟨x,hx,y,hy,e⟩)
      · exact ⟨z,by simp,y,by simp [hy],first _ hy,e⟩
      · exact ⟨x,by simp [hx],y,by simp [hy],e⟩
    · rintro ⟨x,hx,y,hy,lt,e⟩
      have yz : y ≠ z := by
        intro eq
        rcases List.mem_cons.mp hx with rfl|m
        · omega
        · have := first x m
          omega
      have mem := (List.mem_cons.mp hy).resolve_left yz
      rcases List.mem_cons.mp hx with rfl|m
      · exact .inl ⟨y,mem,e⟩
      · exact .inr ⟨x,m,y,mem,lt,e⟩

def profile (r : RatioTable) (s t : ℕ) :=
  internal r .ss (scan s) ||| internal r .tt (scan t) |||
    gather (fun x => cross r x (scan t) true) (scan s)

theorem internal_scan (h : Aligned r) :
    field (internal r b (scan s)) k a ↔ a=b ∧ occurs r k s := by
  rw [internal_spec h (scan_sorted s)]
  simp only [(scan_spec s).2]
  constructor
  · rintro ⟨x,hx,y,hy,lt,e,f⟩
    exact ⟨e,x,hx,y,hy,lt,f⟩
  · rintro ⟨e,x,hx,y,hy,lt,f⟩
    exact ⟨x,hx,y,hy,lt,e,f⟩

theorem field_or (x y : ℕ) : field (x ||| y) k a ↔ field x k a ∨ field y k a := by
  simp [field]

theorem profile_spec (h : Aligned r) :
    field (profile r s t) k a ↔
    ((a=.ss ∧ occurs r k s) ∨ (a=.tt ∧ occurs r k t)) ∨
      ∃ x ∈ values s, ∃ y ∈ values t, a=direction x y true ∧ field (r x y) k .ss := by
  simp only [profile,field_or,internal_scan h,gathered,cross_spec h,
    (scan_spec s).2,(scan_spec t).2]

theorem full_group (h : Aligned r) (sym : ∀ x y, r x y = r y x)
    (diag : ∀ x, r x x = 0) :
    field (profile r s s) k a ↔ occurs r k s := by
  rw [profile_spec h]
  constructor
  · rintro ((⟨_,e⟩|⟨_,e⟩)|⟨x,hx,y,hy,_,f⟩)
    · exact e
    · exact e
    · rcases lt_trichotomy x y with l|l|l
      · exact ⟨x,hx,y,hy,l,f⟩
      · subst y
        simp [diag,field] at f
      · exact ⟨y,hy,x,hx,l,by rwa [sym y x]⟩
  · intro e
    obtain ⟨x,hx,y,hy,l,f⟩ := e
    cases a with
    | ss => exact .inl (.inl ⟨rfl,x,hx,y,hy,l,f⟩)
    | tt => exact .inl (.inr ⟨rfl,x,hx,y,hy,l,f⟩)
    | st => exact .inr ⟨y,hy,x,hx,by simp [direction,l],by rwa [sym y x]⟩
    | ts => exact .inr ⟨x,hx,y,hy,by simp [direction,not_lt.mpr l.le],f⟩

end A397205Lean.Masks
