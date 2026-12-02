import DipolarOctonionGeometry.ParametricOctonionAlgebra

/-!
# Module 3: Exact Alternativity, Flexibility & All Three Moufang Loop Identities

Although `𝕆(μ₁, μ₂)` is non-associative, it forms a **Moufang composition algebra**
across ALL `μ₁, μ₂ ∈ ℝ`. This module proves unconditionally:
1. **Left Alternativity:** `x * (x * y) = (x * x) * y`
2. **Right Alternativity:** `(y * x) * x = y * (x * x)`
3. **Flexible Identity:** `(x * y) * x = x * (y * x)`
4. **Left Moufang Identity:** `x * (y * (x * z)) = ((x * y) * x) * z`
5. **Right Moufang Identity:** `((z * x) * y) * x = z * (x * (y * x))`
6. **Middle Moufang Identity:** `(x * y) * (z * x) = x * ((y * z) * x)`
-/

namespace DipolarOctonionGeometry
open Oct8

set_option maxHeartbeats 600000

theorem left_alternative (μ₁ μ₂ : ℝ) (x y : Oct8) :
    mul μ₁ μ₂ x (mul μ₁ μ₂ x y) = mul μ₁ μ₂ (mul μ₁ μ₂ x x) y := by
  ext <;> dsimp only [mul, Quat4.sub, Quat4.add, Quat4.smul, Quat4.mul, Quat4.conj] <;> ring

theorem right_alternative (μ₁ μ₂ : ℝ) (x y : Oct8) :
    mul μ₁ μ₂ (mul μ₁ μ₂ y x) x = mul μ₁ μ₂ y (mul μ₁ μ₂ x x) := by
  ext <;> dsimp only [mul, Quat4.sub, Quat4.add, Quat4.smul, Quat4.mul, Quat4.conj] <;> ring

theorem flexible_identity (μ₁ μ₂ : ℝ) (x y : Oct8) :
    mul μ₁ μ₂ (mul μ₁ μ₂ x y) x = mul μ₁ μ₂ x (mul μ₁ μ₂ y x) := by
  ext <;> dsimp only [mul, Quat4.sub, Quat4.add, Quat4.smul, Quat4.mul, Quat4.conj] <;> ring

theorem left_moufang (μ₁ μ₂ : ℝ) (x y z : Oct8) :
    mul μ₁ μ₂ x (mul μ₁ μ₂ y (mul μ₁ μ₂ x z)) =
    mul μ₁ μ₂ (mul μ₁ μ₂ (mul μ₁ μ₂ x y) x) z := by
  ext <;> dsimp only [mul, Quat4.sub, Quat4.add, Quat4.smul, Quat4.mul, Quat4.conj] <;> ring

theorem right_moufang (μ₁ μ₂ : ℝ) (x y z : Oct8) :
    mul μ₁ μ₂ (mul μ₁ μ₂ (mul μ₁ μ₂ z x) y) x =
    mul μ₁ μ₂ z (mul μ₁ μ₂ x (mul μ₁ μ₂ y x)) := by
  ext <;> dsimp only [mul, Quat4.sub, Quat4.add, Quat4.smul, Quat4.mul, Quat4.conj] <;> ring

theorem middle_moufang (μ₁ μ₂ : ℝ) (x y z : Oct8) :
    mul μ₁ μ₂ (mul μ₁ μ₂ x y) (mul μ₁ μ₂ z x) =
    mul μ₁ μ₂ x (mul μ₁ μ₂ (mul μ₁ μ₂ y z) x) := by
  ext <;> dsimp only [mul, Quat4.sub, Quat4.add, Quat4.smul, Quat4.mul, Quat4.conj] <;> ring

/-- Exact conjugate cancellation `(x * y) * conj(y) = normSq(y) • x` without associativity! -/
theorem mul_conj_cancel_right (μ₁ μ₂ : ℝ) (x y : Oct8) :
    mul μ₁ μ₂ (mul μ₁ μ₂ x y) (conj y) = smul (normSq μ₁ μ₂ y) x := by
  ext <;> dsimp only [mul, conj, smul, normSq, Quat4.sub, Quat4.add, Quat4.smul,
    Quat4.mul, Quat4.conj, Quat4.neg, Quat4.normSq] <;> ring

/-- Exact left conjugate cancellation `conj(x) * (x * y) = normSq(x) • y`. -/
theorem conj_mul_cancel_left (μ₁ μ₂ : ℝ) (x y : Oct8) :
    mul μ₁ μ₂ (conj x) (mul μ₁ μ₂ x y) = smul (normSq μ₁ μ₂ x) y := by
  ext <;> dsimp only [mul, conj, smul, normSq, Quat4.sub, Quat4.add, Quat4.smul,
    Quat4.mul, Quat4.conj, Quat4.neg, Quat4.normSq] <;> ring

end DipolarOctonionGeometry
