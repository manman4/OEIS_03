import A397205Lean.FullPath
import A397205Lean.Relaxation

namespace A397205Lean.Profiles
open Masks Relaxation Finset

def rows (n : ℕ) (t : Table) (d : ℕ) : Row :=
  ((box n).filter fun i => 0 ≤ t d i).image fun i => (i,(t d i).toNat)

variable {len n i j d e f extra a b : ℕ} {gs : List Group}

theorem row_mem {t : Table} (h : i ∈ box n) (v : t d i = ↑j) :
    (i,j) ∈ rows n t d := by
  apply mem_image.mpr
  exact ⟨i,mem_filter.mpr ⟨h,by omega⟩,by simp [v]⟩

theorem path_row (ord : ∀ g ∈ gs, g.Pairwise desc)
    (path : Full len gs e i j) (sub : Sub d e) :
    ∃ t ≥ j, (i,t) ∈ rows (last len gs) (table forbid len gs) (low d) := by
  obtain ⟨l,u,t,v,g,_⟩ := table_dominates ord path sub
  exact ⟨t,g,row_mem (mem_box.mpr ⟨l,u⟩) v⟩

theorem option_bounds (ord : ∀ g ∈ gs, g.Pairwise desc)
    (room : last len gs ≤ n) (pass : f &&& e = 0)
    (path : Full len gs ((e ||| forbid f) ||| extra) i j)
    (sub : Sub d e) (a b : ℕ) :
    let r := rows n (table forbid len gs) (low d ||| low (forbid f))
    f &&& low d = 0 ∧ (a+i+1)*(b+j) ≤ bestLeft r a b ∧
      (a+i)*(b+j+1) ≤ bestRight r a b ∧ (a+i)*(b+j) ≤ bestOmit r a b := by
  obtain ⟨h,l,u,t,v,g,_⟩ := fixed_candidate ord pass path sub
  have r := row_mem (mem_box.mpr ⟨l,u.trans room⟩) v
  exact ⟨h,placement_bounds r le_rfl (Nat.add_le_add_left g b)⟩

theorem early_top (ord : ∀ g ∈ gs, g.Pairwise desc)
    (room : last len gs ≤ n) (pass : f &&& e = 0)
    (path : Full len gs (e ||| forbid f) i j) (a b : ℕ) :
    f &&& low e = 0 ∧ (a+i)*(b+j) ≤
      bestOmit (rows n (table forbid len gs) (low e ||| low (forbid f))) a b := by
  have h := option_bounds (i:=i) (j:=j) ord room pass (extra:=0) (by simpa using path) (sub_self e) a b
  exact ⟨h.1,h.2.2.2⟩

theorem core_cut {x y u v core skipped value best : ℕ}
    (ord : ∀ g ∈ gs, g.Pairwise desc) (path : Full len gs e i j) (sub : Sub d e)
    (slots : a+b+u+v+skipped ≤ core) (hx : x ≤ a+u+i) (hy : y ≤ b+v+j)
    (score : value=x*y ∨ (49 ≤ n ∧ (value=(x+1)*y ∨ value=x*(y+1))))
    (cut : fill n (rows (last len gs) (table forbid len gs) (low d))
      (core-skipped-(a+b)) a b ≤ best) : value ≤ best := by
  obtain ⟨t,g,mem⟩ := path_row ord path sub
  exact (visit_bound slots mem hx (hy.trans (Nat.add_le_add_left g _)) score).trans cut

end A397205Lean.Profiles
