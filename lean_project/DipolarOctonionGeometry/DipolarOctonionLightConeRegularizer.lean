import DipolarOctonionGeometry.MoufangIdentitiesAndAlternativity

/-!
# Module 8: 8D Dipolar Light-Cone Regularizer & Non-Associative Moufang Cancellation

Lifts octonionic division across the 7-dimensional split-octonionic null cone `N_{μ₁,μ₂}(x) = 0`
via the branchless Tikhonov–Dipolar inverse:
`dipolarOctInv μ₁ μ₂ ε x = (N(x) / (N(x)² + ε²)) • conj(x)`.

Proves:
1. **Strict Global Bound (`0 NaN`):** `|dipolarOctScale μ₁ μ₂ ε x| ≤ 1 / (2 ε)` for all `x ∈ ℝ⁸` and `ε > 0`.
2. **Exact 8D Tikhonov Partition of Unity:** `x * dipolarOctInv(x) + (ε² / (N² + ε²)) • 1 = 1`.
3. **Exact Non-Associative Moufang Dipolar Cancellation:** Despite `𝕆(μ₁, μ₂)` being non-associative,
   `(x * y) * dipolarOctInv(y) + (ε² / (N(y)² + ε²)) • x = x` holds **identically** for all `x, y`!
-/

namespace DipolarOctonionGeometry
open Oct8

noncomputable def dipolarOctScale (μ₁ μ₂ ε : ℝ) (x : Oct8) : ℝ :=
  normSq μ₁ μ₂ x / (normSq μ₁ μ₂ x ^ 2 + ε ^ 2)

noncomputable def dipolarOctResidual (μ₁ μ₂ ε : ℝ) (x : Oct8) : ℝ :=
  ε ^ 2 / (normSq μ₁ μ₂ x ^ 2 + ε ^ 2)

noncomputable def dipolarOctInv (μ₁ μ₂ ε : ℝ) (x : Oct8) : Oct8 :=
  smul (dipolarOctScale μ₁ μ₂ ε x) (conj x)

theorem dipolarOctScale_zero_on_nullCone (μ₁ μ₂ ε : ℝ) (x : Oct8)
    (hnull : normSq μ₁ μ₂ x = 0) :
    dipolarOctScale μ₁ μ₂ ε x = 0 ∧ dipolarOctInv μ₁ μ₂ ε x = zero := by
  have hs : dipolarOctScale μ₁ μ₂ ε x = 0 := by
    unfold dipolarOctScale
    rw [hnull]
    simp
  refine ⟨hs, ?_⟩
  unfold dipolarOctInv
  rw [hs]
  ext <;> simp [smul, zero, Quat4.smul, Quat4.zero]

theorem dipolarOctScale_abs_le (μ₁ μ₂ ε : ℝ) (hε : ε > 0) (x : Oct8) :
    |dipolarOctScale μ₁ μ₂ ε x| ≤ 1 / (2 * ε) := by
  unfold dipolarOctScale
  have hden : normSq μ₁ μ₂ x ^ 2 + ε ^ 2 > 0 := by positivity
  rw [abs_div, abs_of_pos hden]
  rw [div_le_div_iff₀ hden (by positivity)]
  have hsq : (|normSq μ₁ μ₂ x| - ε) ^ 2 ≥ 0 := sq_nonneg _
  have habs2 : |normSq μ₁ μ₂ x| ^ 2 = normSq μ₁ μ₂ x ^ 2 := sq_abs _
  nlinarith

theorem dipolarOctInv_tikhonov_conservation (μ₁ μ₂ ε : ℝ) (hε : ε > 0) (x : Oct8) :
    add (mul μ₁ μ₂ x (dipolarOctInv μ₁ μ₂ ε x))
        (scalar (dipolarOctResidual μ₁ μ₂ ε x)) = one := by
  have hden : normSq μ₁ μ₂ x ^ 2 + ε ^ 2 ≠ 0 := by positivity
  ext <;> simp [dipolarOctInv, dipolarOctScale, dipolarOctResidual, add, mul, smul, conj,
    scalar, one, normSq, Quat4.add, Quat4.sub, Quat4.smul, Quat4.mul, Quat4.conj,
    Quat4.neg, Quat4.scalar, Quat4.one, Quat4.zero, Quat4.normSq]
  · field_simp [hden]; ring
  all_goals (field_simp [hden]; ring)

/-- Exact non-associative right division conservation via Alternativity:
    `(x * y) * dipolarOctInv(y) + residual(y) • x = x` for ALL `x, y ∈ 𝕆(μ₁, μ₂)`! -/
theorem dipolarOct_moufang_right_cancellation (μ₁ μ₂ ε : ℝ) (hε : ε > 0) (x y : Oct8) :
    add (mul μ₁ μ₂ (mul μ₁ μ₂ x y) (dipolarOctInv μ₁ μ₂ ε y))
        (smul (dipolarOctResidual μ₁ μ₂ ε y) x) = x := by
  have hlin : mul μ₁ μ₂ (mul μ₁ μ₂ x y) (dipolarOctInv μ₁ μ₂ ε y) =
      smul (dipolarOctScale μ₁ μ₂ ε y) (mul μ₁ μ₂ (mul μ₁ μ₂ x y) (conj y)) := by
    ext <;> simp [dipolarOctInv, mul, smul, conj, Quat4.sub, Quat4.add,
      Quat4.smul, Quat4.mul, Quat4.conj, Quat4.neg] <;> ring
  rw [hlin, mul_conj_cancel_right]
  have hden : normSq μ₁ μ₂ y ^ 2 + ε ^ 2 ≠ 0 := by positivity
  ext <;> simp [dipolarOctScale, dipolarOctResidual, add, smul, Quat4.add, Quat4.smul] <;>
  field_simp [hden]

end DipolarOctonionGeometry
