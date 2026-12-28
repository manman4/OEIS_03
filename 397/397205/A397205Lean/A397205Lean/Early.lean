import A397205Lean.Low

namespace A397205Lean.Slots
open Masks
variable {n p q m : ℕ}

theorem high_lane {w : ℕ} (e : w >>> 20 ≠ 0) :
    ∃ k ≥ 5, ∃ a, field w k a := by
  obtain ⟨i,hi⟩ := Nat.exists_testBit_of_ne_zero e
  rw [Nat.testBit_shiftRight] at hi
  refine ⟨(20+i)/4,by omega,?_⟩
  have b : ∀ a, (4*((20+i)/4)+offset a=20+i) → field w ((20+i)/4) a :=
    fun a h => by unfold field; rwa [h]
  rcases show i%4=0 ∨ i%4=1 ∨ i%4=2 ∨ i%4=3 by omega with u|u|u|u
  · exact ⟨.ss,b .ss (by simp only [offset]; omega)⟩
  · exact ⟨.tt,b .tt (by simp only [offset]; omega)⟩
  · exact ⟨.st,b .st (by simp only [offset]; omega)⟩
  · exact ⟨.ts,b .ts (by simp only [offset]; omega)⟩

theorem early_iff (hp : p ∈ primes n) (ord : Ordinary n p m) :
    profile (lookup n) m m >>> 20 ≠ 0 ↔ 5 ≤ n/p := by
  have pos : 0 < p := lt_of_lt_of_le (by decide : 0 < 2) (selected_iff.mp (primes_mem.mp hp).1).1
  constructor
  · intro e
    obtain ⟨k,l,a,f⟩ := high_lane e
    obtain ⟨x,hx,y,hy,lt,w⟩ := (full_group (aligned n) (symmetric n) (diagonal n)).mp f
    obtain ⟨i,hi,rfl⟩ := (ord x).mp hx
    obtain ⟨j,hj,rfl⟩ := (ord y).mp hy
    obtain ⟨u,v⟩ := first_bit.mp w
    rw [sym_label,high_first lt.le,reduced_scale pos] at u v
    by_contra! g
    have z : (reduced j i).1 ≤ 4 :=
      (Nat.div_le_self ..).trans ((mem_box.mp hj).2.trans (by omega))
    exact (in_first_five u z).not_ge (v.symm ▸ l)
  · intro size
    have cap5 := size.trans (cap_max hp)
    have u : (5,1) ∈ entries n :=
      entries_mem.mpr ⟨cap5,by decide,by decide,by decide,.inr (.inl (by decide))⟩
    have t : field (lookup n (p*1) (p*5)) 5 .ss := by
      rw [first_bit,sym_label,high_first (Nat.mul_le_mul_left p (by decide : 1 ≤ 5)),
        reduced_scale pos,show reduced 5 1 = (5,1) by decide]
      exact ⟨u,five_one cap5⟩
    have hit : field (profile (lookup n) m m) 5 .ss :=
      (full_group (aligned n) (symmetric n) (diagonal n)).mpr
        ⟨p*1,(ord _).mpr ⟨1,mem_box.mpr ⟨le_rfl,by omega⟩,rfl⟩,
         p*5,(ord _).mpr ⟨5,mem_box.mpr ⟨by decide,size⟩,rfl⟩,by omega,t⟩
    intro r
    have bit := congrArg (fun v : ℕ => v.testBit 0) r
    simp only [Nat.testBit_shiftRight,Nat.add_zero,Nat.zero_testBit] at bit
    exact Bool.false_ne_true (bit.symm.trans hit)

theorem early_prefix (hp : 0 < p) (l : p ≤ q) (hq : 5 ≤ n/q) :
    5 ≤ n/p := hq.trans (Nat.div_le_div_left l hp)

theorem no_sentinel : (0 : ℕ) >>> 20 = 0 := by decide

end A397205Lean.Slots
