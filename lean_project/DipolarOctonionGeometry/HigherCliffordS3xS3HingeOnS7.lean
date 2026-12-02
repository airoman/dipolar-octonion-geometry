import DipolarOctonionGeometry.ParametricOctonionAlgebra
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic

/-!
# Module 6: Higher 6D Clifford Hinge `S³(1/√2) × S³(1/√2) ⊂ S⁷` & Split Idempotents

Generalizes the 2D Clifford Torus hinge `𝕋² ⊂ S³` of `ℍ(μ)` to 8 dimensions:
1. On the 7-sphere `S⁷ = {N_{1,1}(x) = 1}`, setting `μ₂ = cos ϑ` proves that for all `ϑ` with
   `sin(ϑ/2) ≠ 0`, `N_{1, cos ϑ}(x) = cos²(ϑ/2)` holds **if and only if** `x` lies on the
   balanced 6-dimensional Clifford product `S³(1/√2) × S³(1/√2) = {N₁(a) = ½ ∧ N₁(b) = ½}`.
2. At `ϑ = π` (`μ₂ = -1`), this 6D manifold coincides identically with the unit Split-Octonion
   Light-Cone `S⁷ ∩ {N_{1,-1}(x) = 0}`.
3. Constructs a continuous `S³`-parameterized family of orthogonal idempotents in `𝕆̃ = 𝕆(1,-1)`.
-/

namespace DipolarOctonionGeometry
open Oct8

def OnUnitS7 (x : Oct8) : Prop := normSq 1 1 x = 1

def OnBalancedS3xS3 (x : Oct8) : Prop :=
  Quat4.normSq 1 x.a = 1 / 2 ∧ Quat4.normSq 1 x.b = 1 / 2

theorem unitS7_normSq_eq_halfAngleCosSq_iff_balancedS3xS3 (x : Oct8) (ϑ : ℝ)
    (hx : OnUnitS7 x) (hsin : Real.sin (ϑ / 2) ≠ 0) :
    normSq 1 (Real.cos ϑ) x = Real.cos (ϑ / 2) ^ 2 ↔ OnBalancedS3xS3 x := by
  unfold OnUnitS7 normSq at hx
  unfold OnBalancedS3xS3 normSq
  have hcos : Real.cos ϑ = 1 - 2 * Real.sin (ϑ / 2) ^ 2 := by
    calc
      Real.cos ϑ = Real.cos (2 * (ϑ / 2)) := by ring_nf
      _ = 2 * Real.cos (ϑ / 2) ^ 2 - 1 := Real.cos_two_mul (ϑ / 2)
      _ = 1 - 2 * Real.sin (ϑ / 2) ^ 2 := by linarith [Real.sin_sq_add_cos_sq (ϑ / 2)]
  have hsc2 := Real.sin_sq_add_cos_sq (ϑ / 2)
  have hsin_pos : Real.sin (ϑ / 2) ^ 2 > 0 := sq_pos_of_ne_zero hsin
  constructor
  · intro h
    rw [hcos] at h
    have hdiff : Real.sin (ϑ / 2) ^ 2 * (1 - 2 * Quat4.normSq 1 x.b) = 0 := by linarith
    rcases mul_eq_zero.mp hdiff with hs0 | hb0
    · linarith
    · constructor <;> linarith
  · rintro ⟨ha, hb⟩
    rw [hcos, ha, hb]
    linarith

theorem balancedS3xS3_iff_unitS7_and_splitLightCone (x : Oct8) :
    OnBalancedS3xS3 x ↔ (OnUnitS7 x ∧ normSq 1 (-1) x = 0) := by
  unfold OnBalancedS3xS3 OnUnitS7 normSq
  constructor
  · rintro ⟨ha, hb⟩
    constructor <;> linarith
  · rintro ⟨hs7, hnull⟩
    constructor <;> linarith

/-- Steered `S³`-family of split-octonionic idempotents `e_±(u) = (½ · 1, ±½ · u)` for unit `u ∈ S³`. -/
noncomputable def splitOctIdempPos (u : Quat4) : Oct8 := ⟨Quat4.scalar (1 / 2), Quat4.smul (1 / 2) u⟩
noncomputable def splitOctIdempNeg (u : Quat4) : Oct8 := ⟨Quat4.scalar (1 / 2), Quat4.smul (-1 / 2) u⟩

theorem splitOct_idempotent_family (u : Quat4) (hu : Quat4.normSq 1 u = 1) :
    mul 1 (-1) (splitOctIdempPos u) (splitOctIdempPos u) = splitOctIdempPos u ∧
    mul 1 (-1) (splitOctIdempNeg u) (splitOctIdempNeg u) = splitOctIdempNeg u ∧
    add (splitOctIdempPos u) (splitOctIdempNeg u) = one ∧
    mul 1 (-1) (splitOctIdempPos u) (splitOctIdempNeg u) = zero ∧
    normSq 1 (-1) (splitOctIdempPos u) = 0 ∧
    normSq 1 1 (splitOctIdempPos u) = 1 / 2 := by
  unfold Quat4.normSq at hu
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext <;> dsimp only [splitOctIdempPos, mul, Quat4.scalar, Quat4.smul, Quat4.sub,
      Quat4.add, Quat4.mul, Quat4.conj]
    · linear_combination (1 / 4 : ℝ) * hu
    all_goals ring
  · ext <;> dsimp only [splitOctIdempNeg, mul, Quat4.scalar, Quat4.smul, Quat4.sub,
      Quat4.add, Quat4.mul, Quat4.conj]
    · linear_combination (1 / 4 : ℝ) * hu
    all_goals ring
  · ext <;> dsimp only [splitOctIdempPos, splitOctIdempNeg, add, one, Quat4.add,
      Quat4.scalar, Quat4.smul, Quat4.one, Quat4.zero] <;> ring
  · ext <;> dsimp only [splitOctIdempPos, splitOctIdempNeg, mul, zero, Quat4.scalar,
      Quat4.smul, Quat4.sub, Quat4.add, Quat4.mul, Quat4.conj, Quat4.zero]
    · linear_combination -(1 / 4 : ℝ) * hu
    all_goals ring
  · unfold normSq Quat4.normSq splitOctIdempPos Quat4.scalar Quat4.smul
    linear_combination -(1 / 4 : ℝ) * hu
  · unfold normSq Quat4.normSq splitOctIdempPos Quat4.scalar Quat4.smul
    linear_combination (1 / 4 : ℝ) * hu

end DipolarOctonionGeometry
