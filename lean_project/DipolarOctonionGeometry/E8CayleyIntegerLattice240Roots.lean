import DipolarOctonionGeometry.HigherCliffordS3xS3HingeOnS7

/-!
# Module 11: The 240-Root `E₈` Cayley–Coxeter Lattice & Split-Octonion Light-Cone Stratification

Viazovska (2017, Fields Medal) proved that the `E₈` lattice achieves the uniquely densest sphere
packing in 8 dimensions, with kissing number **240**. In octonionic coordinates (scaled by 2 so
minimal roots lie in `ℤ⁸` with squared norm `8`, corresponding to `N_{1,1}(r / 2) = 2` in `𝕆`):
- **112 Type-I (`D₈`) Integer Roots:** `(±2, ±2, 0, 0, 0, 0, 0, 0)` across all `C(8,2) = 28` pairs.
- **128 Type-II Half-Integer Spinor Roots:** `(±1, ±1, ±1, ±1, ±1, ±1, ±1, ±1)` with even minus count.

This module exhaustively constructs all **240 distinct `E₈` minimal roots** in Lean 4 and proves:
1. Exact cardinality `112 + 128 = 240` with zero duplicates (`Nodup`).
2. Every root embeds into `𝕆(1,1)` with exact minimal Euclidean norm `N_{1,1}(toOct8 r) = 2`.
3. **The `E₈` Split-Octonion Light-Cone Stratification (`24 + 192 + 24 = 240`):**
   - **192 of the 240 `E₈` roots (exactly 80%!)** satisfy `N_{1,-1}(r) = 0`, lying identically on
     the **6D Clifford Hinge / Split-Octonion Null Cone**!
   - **48 roots** split into two dual 24-cell `D₄` shells: **24** at `+2` and **24** at `-2`.
-/

namespace DipolarOctonionGeometry
open Oct8

set_option maxRecDepth 300000
set_option maxHeartbeats 1200000

/-- Twice-scaled integer octonion vector `v ∈ ℤ⁸`, representing `r = ½ v ∈ ½ℤ⁸ ⊂ 𝕆`. -/
structure E8Root2 where
  c0 : Int
  c1 : Int
  c2 : Int
  c3 : Int
  c4 : Int
  c5 : Int
  c6 : Int
  c7 : Int
deriving DecidableEq, Repr

namespace E8Root2

def normSqPlus2 (v : E8Root2) : Int :=
  (v.c0 * v.c0 + v.c1 * v.c1 + v.c2 * v.c2 + v.c3 * v.c3) +
  (v.c4 * v.c4 + v.c5 * v.c5 + v.c6 * v.c6 + v.c7 * v.c7)

def normSqSplit2 (v : E8Root2) : Int :=
  (v.c0 * v.c0 + v.c1 * v.c1 + v.c2 * v.c2 + v.c3 * v.c3) -
  (v.c4 * v.c4 + v.c5 * v.c5 + v.c6 * v.c6 + v.c7 * v.c7)

def ofPair (i j : Nat) (si sj : Int) : E8Root2 :=
  ⟨ if 0 == i then si else if 0 == j then sj else 0,
    if 1 == i then si else if 1 == j then sj else 0,
    if 2 == i then si else if 2 == j then sj else 0,
    if 3 == i then si else if 3 == j then sj else 0,
    if 4 == i then si else if 4 == j then sj else 0,
    if 5 == i then si else if 5 == j then sj else 0,
    if 6 == i then si else if 6 == j then sj else 0,
    if 7 == i then si else if 7 == j then sj else 0 ⟩

/-- Embeds `v ∈ ℤ⁸` as `r = ½ v ∈ 𝕆`. -/
noncomputable def toOct8 (v : E8Root2) : Oct8 :=
  ⟨ ⟨(v.c0 : ℝ) / 2, (v.c1 : ℝ) / 2, (v.c2 : ℝ) / 2, (v.c3 : ℝ) / 2⟩,
    ⟨(v.c4 : ℝ) / 2, (v.c5 : ℝ) / 2, (v.c6 : ℝ) / 2, (v.c7 : ℝ) / 2⟩ ⟩

theorem toOct8_normSq_plus (v : E8Root2) :
    normSq 1 1 (toOct8 v) = (normSqPlus2 v : ℝ) / 4 := by
  unfold toOct8 normSq Quat4.normSq normSqPlus2
  push_cast
  ring

theorem toOct8_normSq_split (v : E8Root2) :
    normSq 1 (-1) (toOct8 v) = (normSqSplit2 v : ℝ) / 4 := by
  unfold toOct8 normSq Quat4.normSq normSqSplit2
  push_cast
  ring

end E8Root2

/-- Generates all `C(8,2) × 4 = 112` Type-I (`D₈`) roots `(±2 e_i ± 2 e_j)`. -/
def e8TypeIRoots : List E8Root2 :=
  (List.range 8).flatMap fun i =>
    (List.range 8).flatMap fun j =>
      if i < j then
        [E8Root2.ofPair i j (-2) (-2), E8Root2.ofPair i j (-2) 2,
         E8Root2.ofPair i j 2 (-2),    E8Root2.ofPair i j 2 2]
      else []

/-- Generates all `2⁷ = 128` Type-II Spinor roots `(±1)⁸` with even minus count. -/
def e8SpinorFromMask (m : Nat) : E8Root2 :=
  let b0 : Int := if (m / 1) % 2 == 1 then -1 else 1
  let b1 : Int := if (m / 2) % 2 == 1 then -1 else 1
  let b2 : Int := if (m / 4) % 2 == 1 then -1 else 1
  let b3 : Int := if (m / 8) % 2 == 1 then -1 else 1
  let b4 : Int := if (m / 16) % 2 == 1 then -1 else 1
  let b5 : Int := if (m / 32) % 2 == 1 then -1 else 1
  let b6 : Int := if (m / 64) % 2 == 1 then -1 else 1
  let b7 : Int := b0 * b1 * b2 * b3 * b4 * b5 * b6
  ⟨b0, b1, b2, b3, b4, b5, b6, b7⟩

def e8TypeIIRoots : List E8Root2 :=
  (List.range 128).map e8SpinorFromMask

/-- Complete list of all 240 minimal roots of the `E₈` lattice. -/
def e8All240Roots : List E8Root2 := e8TypeIRoots ++ e8TypeIIRoots

theorem e8_typeI_and_typeII_counts :
    e8TypeIRoots.length = 112 ∧
    e8TypeIIRoots.length = 128 ∧
    e8All240Roots.length = 240 := by
  refine ⟨by decide, by decide, by decide⟩

theorem e8_typeI_nodup : e8TypeIRoots.Nodup := by decide
theorem e8_typeII_nodup : e8TypeIIRoots.Nodup := by decide

theorem e8_typeI_c0_even : ∀ u ∈ e8TypeIRoots, u.c0 % 2 = 0 := by decide
theorem e8_typeII_c0_odd : ∀ v ∈ e8TypeIIRoots, v.c0 % 2 ≠ 0 := by decide

theorem e8_all240_nodup : e8All240Roots.Nodup := by
  unfold e8All240Roots
  refine List.nodup_append.mpr ⟨e8_typeI_nodup, e8_typeII_nodup, ?_⟩
  intro u hu v hv huv
  have heven := e8_typeI_c0_even u hu
  have hodd := e8_typeII_c0_odd v hv
  rw [huv] at heven
  exact hodd heven

theorem e8_all240_normSqPlus2_eq_8 :
    ∀ v ∈ e8All240Roots, E8Root2.normSqPlus2 v = 8 := by
  decide

/-- Every `E₈` minimal root has exact Euclidean octonion norm `N_{1,1}(r) = 2`. -/
theorem e8_all240_octonion_norm_eq_two (v : E8Root2) (hv : v ∈ e8All240Roots) :
    normSq 1 1 (E8Root2.toOct8 v) = 2 := by
  rw [E8Root2.toOct8_normSq_plus]
  have h8 : E8Root2.normSqPlus2 v = 8 := e8_all240_normSqPlus2_eq_8 v hv
  rw [h8]
  norm_num

/-- **The `E₈` Split-Octonion Light-Cone Stratification Theorem (`24 + 192 + 24 = 240`):**
    192 of the 240 `E₈` minimal roots lie identically on the 6D Clifford Hinge / Split Null Cone
    `N_{1,-1}(r) = 0`, flanked by two dual 24-cell shells (`24` at `+2` and `24` at `-2`). -/
theorem e8_split_lightcone_stratification :
    (e8All240Roots.filter fun v => E8Root2.normSqSplit2 v == 8).length = 24 ∧
    (e8All240Roots.filter fun v => E8Root2.normSqSplit2 v == 0).length = 192 ∧
    (e8All240Roots.filter fun v => E8Root2.normSqSplit2 v == -8).length = 24 := by
  refine ⟨by decide, by decide, by decide⟩

/-- Every single one of the 128 spinor roots of `E₈` lies on the Split-Octonion Light-Cone `N_{1,-1} = 0`! -/
theorem e8_spinor128_on_split_lightcone (v : E8Root2) (hv : v ∈ e8TypeIIRoots) :
    normSq 1 (-1) (E8Root2.toOct8 v) = 0 := by
  have h0 : ∀ w ∈ e8TypeIIRoots, E8Root2.normSqSplit2 w = 0 := by decide
  rw [E8Root2.toOct8_normSq_split, h0 v hv]
  norm_num

end DipolarOctonionGeometry
