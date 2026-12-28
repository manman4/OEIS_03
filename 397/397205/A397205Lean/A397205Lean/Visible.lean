import A397205Lean.Branch49

/-! Which ratios can be compared with those of an ordinary group. -/
namespace A397205Lean.Slots
open Finset
variable {n x y i j a b : ℕ}

def Visible (n : ℕ) (z : Pair) :=
  ∃ a ∈ box (n/11), ∃ b ∈ box (n/11), z = reduced a b

theorem visible_swap (h : Visible n (reduced x y)) : Visible n (reduced y x) := by
  obtain ⟨a,ha,b,hb,e⟩ := h
  refine ⟨b,hb,a,ha,?_⟩
  have swap (c d : ℕ) : reduced d c = Prod.swap (reduced c d) := by
    simp only [reduced,Nat.gcd_comm c d,Prod.swap_prod_mk]
  exact (swap x y).trans ((congrArg Prod.swap e).trans (swap a b).symm)

theorem visible_ordinary {p : ℕ} (lo : 49 ≤ n) (hp : Outer n p)
    (ha : a ∈ box (n/p)) (hb : b ∈ box (n/p)) :
    Visible n (reduced (p*a) (p*b)) := by
  have k : 11 ≤ p := (hp.2.resolve_left (by omega)).2
  exact ⟨a,Masks.coefficients (by decide) k ha,b,Masks.coefficients (by decide) k hb,
    reduced_scale hp.1.pos a b⟩

theorem bridge_visible (lo : 77 ≤ n) (hi : n ≤ 97) (hx : 0 < x) (hx7 : ¬7 ∣ x)
    (pos : 0 < i) :
    Visible n (reduced (7*i) x) ↔ ∃ j ∈ box (n/11), x=i*j ∧ j ≠ 7 := by
  constructor
  · rintro ⟨a,ha,b,hb,e⟩
    obtain ⟨pa,ua⟩ := mem_box.mp ha
    have pb := (mem_box.mp hb).1
    have f := (reduced_iff (Nat.mul_pos (by decide : 0 < 7) pos) hx pa pb).mp e
    rw [mul_comm a x] at f
    exact ⟨b,hb,((bridge_iff hx7 pa (by omega)).mp f).2⟩
  · rintro ⟨j,hj,rfl,_⟩
    have f : 7 ≤ n/11 := by omega
    exact ⟨7,mem_box.mpr ⟨by decide,f⟩,j,hj,by rw [mul_comm 7 i,reduced_scale pos]⟩

theorem hidden_49 (hi : n ≤ 97) (hx : 0 < x) (hx7 : ¬7 ∣ x) :
    ¬ Visible n (reduced 49 x) := by
  rintro ⟨a,ha,b,hb,e⟩
  obtain ⟨pa,ua⟩ := mem_box.mp ha
  have f := (reduced_iff (by decide : 0 < 49) hx pa (mem_box.mp hb).1).mp e
  exact core_fortynine_ne hx7 pa (by omega) (f.trans (mul_comm ..))

theorem hidden_before (hi : n < 77) (hx : 0 < x) (hx7 : ¬7 ∣ x)
    (pos : 0 < i) : ¬ Visible n (reduced (7*i) x) := by
  rintro ⟨a,ha,b,hb,e⟩
  obtain ⟨pa,ua⟩ := mem_box.mp ha
  have f := (reduced_iff (Nat.mul_pos (by decide : 0 < 7) pos) hx pa (mem_box.mp hb).1).mp e
  exact core_seven_before hx7 pa (by omega) (f.trans (mul_comm ..))

theorem hidden_seven (hi : n < 77) (pos : 0 < i) (e : ¬7 ∣ i) :
    ¬ Visible n (reduced 49 (7*i)) := by
  rintro ⟨a,ha,b,hb,f⟩
  obtain ⟨pa,ua⟩ := mem_box.mp ha
  have g := (reduced_iff (by decide : 0 < 49) (Nat.mul_pos (by decide : 0 < 7) pos)
    pa (mem_box.mp hb).1).mp f
  exact seven_fortynine_before e pa (by omega) (g.trans (mul_comm ..))

theorem hidden_inside {s : Side} (hi : n < 77) (hs : Inside n s) (hx : x ∈ s) :
    ¬ Visible n (reduced 49 x) := by
  obtain ⟨b,c,d⟩ := hs _ hx
  have pos := (mem_box.mp b).1
  rcases seven_partition (by omega) b c d with h|⟨i,f,rfl⟩
  · exact hidden_49 (by omega) pos h.not_seven
  · exact hidden_seven hi (by omega) f.not_seven

end A397205Lean.Slots
