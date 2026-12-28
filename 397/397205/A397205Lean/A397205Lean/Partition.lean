import A397205Lean.Seven
import A397205Lean.Reduced

/-! The group constructor, including trial division and the special
coefficients excluded from the 7-group. -/
namespace A397205Lean
open Finset
variable {n x p i : ℕ}

def primeList (n : ℕ) : List ℕ :=
  (List.range (n+1)).filter fun p => decide (p ∈ selected n)

theorem mem_primeList : p ∈ primeList n ↔ p ∈ selected n := by
  simp only [primeList,List.mem_filter,List.mem_range,decide_eq_true_eq]
  exact ⟨And.right,fun e => ⟨Nat.lt_succ_of_le (selected_iff.mp e).2.1,e⟩⟩

theorem prime_order (n : ℕ) :
    (primeList n).Pairwise (· < ·) ∧ (primeList n).Nodup := by
  have h : (primeList n).Pairwise (· < ·) := List.pairwise_lt_range.filter _
  exact ⟨h,h.imp Nat.ne_of_lt⟩

theorem trial_iff : p ∈ primeList n ↔
    2 ≤ p ∧ p ≤ n ∧ (n < p*p ∨ p=7) ∧ ∀ j, 2 ≤ j → j*j ≤ p → ¬ j ∣ p :=
  mem_primeList.trans selected_iff

def removeMultiples (s : Side) (ps : List ℕ) : Side :=
  ps.foldl (fun r p => r.filter (fun x => ¬p ∣ x)) s

theorem remove_spec (s : Side) (ps : List ℕ) :
    x ∈ removeMultiples s ps ↔ x ∈ s ∧ ∀ p ∈ ps, ¬p ∣ x := by
  induction ps generalizing s with
  | nil => simp [removeMultiples]
  | cons p ps ih =>
    change x ∈ removeMultiples (s.filter (fun a => ¬p ∣ a)) ps ↔ _
    rw [ih,mem_filter]
    simp [and_assoc]

def coreSet (n : ℕ) : Side := removeMultiples (box n) (primeList n)

theorem mem_core : x ∈ coreSet n ↔ x ∈ box n ∧ ∀ p ∈ selected n, ¬ p ∣ x := by
  simp only [coreSet,remove_spec,mem_primeList]

theorem ordinary_list : p ∈ ((primeList n).filter fun q => decide (q ≤ n/2)) ↔
    p ∈ selected n ∧ p ∉ singles n := by
  simp only [List.mem_filter,mem_primeList,decide_eq_true_eq,singles_eq,mem_filter]
  by_cases h : p ∈ selected n <;> simp [h]

theorem core_small (lo : n < 49) (hx : x ∈ box n) :
    x ∈ coreSet n ↔ ∀ p, Outer n p → ¬p ∣ x := by
  rw [mem_core, and_iff_right hx]
  constructor
  · exact fun h p hp d => h p ((selected_small lo).mpr
      ⟨(Nat.le_of_dvd (mem_box.mp hx).1 d).trans (mem_box.mp hx).2,hp⟩) d
  · exact fun h p hp => h p ((selected_small lo).mp hp).2

theorem core_large (lo : 49 ≤ n) (hi : n ≤ 97) (hx : x ∈ box n) :
    x ∈ coreSet n ↔ Smooth 5 x := by
  rw [mem_core,and_iff_right hx,core_iff lo hi hx]

theorem outside_unique (hi : n ≤ 97) (hx : x ∈ box n) :
    (∀ p, Outer n p → ¬p ∣ x) ∨
      ∃! p, Outer n p ∧ p ∣ x ∧ p ∈ selected n := by
  by_cases e : ∃ p, Outer n p ∧ p ∣ x
  · obtain ⟨p,hp,d⟩ := e
    have b := (Nat.le_of_dvd (mem_box.mp hx).1 d).trans (mem_box.mp hx).2
    have a : p ∈ selected n := by
      rw [selected,mem_filter]
      exact ⟨mem_box.mpr ⟨hp.1.pos,b⟩,hp.1,Or.inl (hp.square hi)⟩
    exact Or.inr ⟨p,⟨hp,d,a⟩,fun _ h => h.1.unique hp hi hx h.2.1 d⟩
  · exact Or.inl fun p hp d => e ⟨p,hp,d⟩

def small (i : ℕ) : Prop := i%7 ≠ 0 ∧ i%11 ≠ 0 ∧ i%13 ≠ 0

theorem small_iff (lo : 1 ≤ i) (hi : i ≤ 13) : small i ↔ Smooth 5 i := by
  simp only [small,Ne,← Nat.dvd_iff_mod_eq_zero]
  constructor
  · rintro ⟨a,b,c⟩ p hp d
    have l := (Nat.le_of_dvd lo d).trans hi
    by_contra! e
    have : p=6 ∨ p=7 ∨ p=8 ∨ p=9 ∨ p=10 ∨ p=11 ∨ p=12 ∨ p=13 := by omega
    rcases this with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · exact (by decide : ¬Nat.Prime 6) hp
    · exact a d
    · exact (by decide : ¬Nat.Prime 8) hp
    · exact (by decide : ¬Nat.Prime 9) hp
    · exact (by decide : ¬Nat.Prime 10) hp
    · exact b d
    · exact (by decide : ¬Nat.Prime 12) hp
    · exact c d
  · intro h
    exact ⟨h.not_seven,fun d => (by decide : ¬11 ≤ 5) (h 11 (by decide) d),
      fun d => (by decide : ¬13 ≤ 5) (h 13 (by decide) d)⟩

theorem rejected_seven (hi : n ≤ 97) (hx : 7*i ∈ box n) :
    ¬small i ↔ 7*i=49 ∨ 7*i=77 ∨ 7*i=91 := by
  obtain ⟨a,b⟩ := mem_box.mp hx
  unfold small
  omega

theorem exceptional_groups (lo : 49 ≤ n) (hi : n ≤ 97) (hx : 7*i ∈ box n)
    (e : ¬small i) (ne : 7*i ≠ 49) :
    (7*i = 77 ∧ Outer n 11 ∧ 11 ∣ 7*i ∧ 11 ≤ n/2) ∨
    (7*i = 91 ∧ Outer n 13 ∧ 13 ∣ 7*i ∧ 13 ≤ n/2) := by
  rcases ((rejected_seven hi hx).mp e).resolve_left ne with a | a
  · rw [a]
    exact Or.inl ⟨rfl,⟨by decide,Or.inr ⟨lo,by decide⟩⟩,by decide,by omega⟩
  · rw [a]
    exact Or.inr ⟨rfl,⟨by decide,Or.inr ⟨lo,by decide⟩⟩,by decide,by omega⟩

theorem seven_outside (hi : n ≤ 97) (hx : 7*i ∈ box n) :
    ¬Smooth 7 (7*i) ↔ 7*i=77 ∨ 7*i=91 := by
  obtain ⟨a,b⟩ := mem_box.mp hx
  constructor
  · intro h
    have e : ¬small i := by
      intro g
      apply h
      intro p hp d
      rcases hp.dvd_mul.mp d with d | d
      · exact Nat.le_of_dvd (by decide) d
      · exact ((small_iff (by omega : 1 ≤ i) (by omega)).mp g p hp d).trans (by decide)
    rcases (rejected_seven hi hx).mp e with z | z
    · rw [z] at h
      exfalso
      apply h
      intro p hp d
      have f : p ∣ 7 := hp.dvd_of_dvd_pow (show p ∣ 7^2 from d)
      exact Nat.le_of_dvd (by decide) f
    · exact z
  · rintro (e|e) h
    · rw [e] at h
      exact (by decide : ¬11 ≤ 7) (h 11 (by decide) (by decide))
    · rw [e] at h
      exact (by decide : ¬13 ≤ 7) (h 13 (by decide) (by decide))

theorem smooth_reduced {j : ℕ} (a : Smooth 5 i) (b : Smooth 5 j) :
    Smooth 5 (reduced i j).1 ∧ Smooth 5 (reduced i j).2 :=
  ⟨a.dvd (Nat.div_dvd_of_dvd (Nat.gcd_dvd_left i j)),
    b.dvd (Nat.div_dvd_of_dvd (Nat.gcd_dvd_right i j))⟩

theorem seven_group_iff (hi : n ≤ 97) (hx : 7*i ∈ box n) :
    small i ↔ Smooth 7 (7*i) ∧ 7*i ≠ 49 := by
  have z := seven_outside hi hx
  have d := rejected_seven hi hx
  obtain ⟨a,b⟩ := mem_box.mp hx
  by_cases h : small i
  · have r : ¬(7*i=49 ∨ 7*i=77 ∨ 7*i=91) := fun e => d.mpr e h
    exact iff_of_true h ⟨by by_contra e; exact r (Or.inr (z.mp e)),fun e => r (Or.inl e)⟩
  · exact iff_of_false h (fun f => ((d.mp h).elim f.2 (fun e => z.mpr e f.1)))

theorem partition_H (lo : 49 ≤ n) (hi : n ≤ 97) (hx : x ∈ box n) :
    Smooth 7 x ↔ x ∈ coreSet n ∨ (∃ i, x=7*i ∧ small i) ∨ x=49 := by
  rw [core_large lo hi hx]
  constructor
  · intro h
    by_cases e : x=49
    · exact Or.inr (Or.inr e)
    rcases seven_partition hi hx h e with k | ⟨i,_,rfl⟩
    · exact Or.inl k
    · exact Or.inr (Or.inl ⟨i,rfl,(seven_group_iff hi hx).mpr ⟨h,e⟩⟩)
  · rintro (h | ⟨i,rfl,h⟩ | rfl)
    · exact fun p hp d => (h p hp d).trans (by decide)
    · exact ((seven_group_iff hi hx).mp h).1
    · intro p hp d
      exact Nat.le_of_dvd (by decide) (hp.dvd_of_dvd_pow (show p ∣ 7^2 from d))

theorem core_excludes_seven (lo : 49 ≤ n) (hi : n ≤ 97)
    (h : x ∈ coreSet n) : ¬7 ∣ x :=
  ((core_large lo hi (mem_core.mp h).1).mp h).not_seven

theorem scaled_valid {s t : Side} (hp : 0 < p) :
    Valid (s.image (fun a => p*a)) (t.image (fun a => p*a)) ↔ Valid s t := by
  constructor
  · intro h a ha b hb c hc d hd e
    have r := h (mem_image_of_mem _ ha) (mem_image_of_mem _ hb)
      (mem_image_of_mem _ hc) (mem_image_of_mem _ hd) ((scale_products hp).mpr e)
    exact ⟨Nat.eq_of_mul_eq_mul_left hp r.1,Nat.eq_of_mul_eq_mul_left hp r.2⟩
  · intro h x hx y hy z hz w hw e
    obtain ⟨a,ha,rfl⟩ := mem_image.mp hx
    obtain ⟨b,hb,rfl⟩ := mem_image.mp hy
    obtain ⟨c,hc,rfl⟩ := mem_image.mp hz
    obtain ⟨d,hd,rfl⟩ := mem_image.mp hw
    have r := h ha hb hc hd ((scale_products hp).mp e)
    exact ⟨congrArg (p*·) r.1,congrArg (p*·) r.2⟩

theorem small_coefficient (hi : n ≤ 97) (hx : 7*i ∈ box n) (h : small i) :
    i ∈ box 13 ∧ Smooth 5 i := by
  obtain ⟨a,b⟩ := mem_box.mp hx
  exact ⟨mem_box.mpr ⟨by omega,by omega⟩,(small_iff (by omega) (by omega)).mp h⟩

end A397205Lean

