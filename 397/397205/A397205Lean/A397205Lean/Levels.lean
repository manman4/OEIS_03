import A397205Lean.Profile
import A397205Lean.Keys

/-! Ordinary levels consist of the full multiples of a prime. For an
increasing list of primes, a ratio at a later level can be transported
to the earlier level by keeping its two coefficients. -/
namespace A397205Lean.Masks
variable {n p q s t m : ℕ} {r : RatioTable}

def Ordinary (n p m : ℕ) :=
  ∀ x, x ∈ values m ↔ ∃ i ∈ box (n/p), x=p*i

def ByRatio (r : RatioTable) :=
  ∀ a b c d, 0 < a → 0 < b → 0 < c → 0 < d →
    reduced a b = reduced c d → r a b = r c d

theorem coefficients (hp : 0 < p) (le : p ≤ q) :
    box (n/q) ⊆ box (n/p) := by
  intro i hi
  obtain ⟨l,u⟩ := mem_box.mp hi
  exact mem_box.mpr ⟨l,u.trans (Nat.div_le_div_left le hp)⟩

theorem transport (ratio : ByRatio r) (ord : Ordinary n p m)
    (hp : 0 < p) (le : p ≤ q) {x y k : ℕ}
    (hx : ∃ i ∈ box (n/q), x=q*i) (hy : ∃ j ∈ box (n/q), y=q*j)
    (lt : x < y) (f : field (r x y) k .ss) : occurs r k m := by
  obtain ⟨i,hi,rfl⟩ := hx
  obtain ⟨j,hj,rfl⟩ := hy
  have hq := hp.trans_le le
  have a := (mem_box.mp hi).1
  have b := (mem_box.mp hj).1
  refine ⟨p*i,(ord _).mpr ⟨i,coefficients hp le hi,rfl⟩,
    p*j,(ord _).mpr ⟨j,coefficients hp le hj,rfl⟩,
    Nat.mul_lt_mul_of_pos_left (Nat.lt_of_mul_lt_mul_left lt) hp,?_⟩
  have e := ratio (p*i) (p*j) (q*i) (q*j) (Nat.mul_pos hp a) (Nat.mul_pos hp b)
    (Nat.mul_pos hq a) (Nat.mul_pos hq b) (by rw [reduced_scale hp,reduced_scale hq])
  rw [e]
  exact f

theorem profile_sub (align : Aligned r) (sym : ∀ x y, r x y = r y x)
    (diag : ∀ x, r x x = 0) (ratio : ByRatio r) (ord : Ordinary n p m)
    (hp : 0 < p) (le : p ≤ q)
    (sub : ∀ x ∈ values s ∪ values t, ∃ i ∈ box (n/q), x=q*i)
    {a : Lane} {k : ℕ} (hit : field (profile r s t) k a) :
    field (profile r m m) k a := by
  apply (full_group align sym diag).mpr
  have h := fun {x y} => transport (x:=x) (y:=y) (k:=k) ratio ord hp le
  rcases (profile_spec align).mp hit with
    ((⟨_,x,hx,y,hy,l,f⟩|⟨_,x,hx,y,hy,l,f⟩)|⟨x,hx,y,hy,_,f⟩)
  · exact h (sub _ (Finset.mem_union_left _ hx)) (sub _ (Finset.mem_union_left _ hy)) l f
  · exact h (sub _ (Finset.mem_union_right _ hx)) (sub _ (Finset.mem_union_right _ hy)) l f
  · have u := sub _ (Finset.mem_union_left _ hx)
    have v := sub _ (Finset.mem_union_right _ hy)
    rcases lt_trichotomy x y with l|l|l
    · exact h u v l f
    · subst y
      simp [field,diag] at f
    · exact h v u l (by rwa [sym y x])

theorem fields_subset {x y : ℕ} (h : ∀ k a, field x k a → field y k a) :
    x &&& y = x := by
  apply Nat.eq_of_testBit_eq
  intro i
  rw [Nat.testBit_and]
  by_cases e : x.testBit i = true
  · have step : ∀ a, i = 4*(i/4)+offset a → y.testBit i = true := by
      intro a f
      have hit : field x (i/4) a := by unfold field; rwa [← f]
      have f' := h _ _ hit
      unfold field at f'
      rwa [← f] at f'
    have b : y.testBit i = true := by
      rcases show i%4=0 ∨ i%4=1 ∨ i%4=2 ∨ i%4=3 by omega with t|t|t|t
      · exact step .ss (by simp only [offset]; omega)
      · exact step .tt (by simp only [offset]; omega)
      · exact step .st (by simp only [offset]; omega)
      · exact step .ts (by simp only [offset]; omega)
    simp [b]
  · simp [e]

theorem level_mask (align : Aligned r) (sym : ∀ x y, r x y = r y x)
    (diag : ∀ x, r x x = 0) (ratio : ByRatio r) (ord : Ordinary n p m)
    (hp : 0 < p) (le : p ≤ q)
    (sub : ∀ x ∈ values s ∪ values t, ∃ i ∈ box (n/q), x=q*i) :
    profile r s t &&& profile r m m = profile r s t :=
  fields_subset fun _ _ => profile_sub align sym diag ratio ord hp le sub

theorem mask_filter {x mask : ℕ} (sub : x &&& mask = x) (d : ℕ) :
    x &&& (d &&& mask) = x &&& d ∧
    x &&& ((d &&& mask) &&& 4095) = x &&& (d &&& 4095) := by
  refine ⟨?_,Keys.filter_commutes d mask x sub⟩
  rw [Nat.and_comm d mask,← Nat.and_assoc,sub]

/-- The preceding forbidden flags may be extended by an arbitrary word
at each step. The same projection is valid for a whole future path. -/
def passes : ℕ → List (ℕ × ℕ) → Prop
  | _, [] => True
  | d, (f,g)::xs => f &&& d = 0 ∧ passes (d ||| g) xs

theorem future (mask : ℕ) {xs : List (ℕ × ℕ)}
    (sub : ∀ p ∈ xs, p.1 &&& mask = p.1) (d extra : ℕ) :
    passes ((d &&& mask) ||| extra) xs ↔ passes (d ||| extra) xs := by
  induction xs generalizing extra with
  | nil => simp [passes]
  | cons p xs ih =>
    rcases p with ⟨f,g⟩
    have e : f &&& mask = f := sub _ List.mem_cons_self
    have eq : f &&& ((d &&& mask) ||| extra) = f &&& (d ||| extra) := by
      rw [Nat.and_or_distrib_left,Nat.and_or_distrib_left,(mask_filter e d).1]
    rw [passes,passes,eq,Nat.or_assoc,Nat.or_assoc,
      ih (fun u hu => sub u (List.mem_cons_of_mem _ hu))]

theorem terminal (d : ℕ) : d &&& 0 = 0 ∧ passes d [] := by simp [passes]

end A397205Lean.Masks
