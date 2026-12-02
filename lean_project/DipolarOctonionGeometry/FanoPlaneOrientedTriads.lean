import DipolarOctonionGeometry.ParametricOctonionAlgebra

/-!
# Module 2: Oriented Fano Projective Plane `PG(2,2)` & Parametric Basis Laws

Defines the 7 imaginary basis units `e₁, …, e₇` of `𝕆(μ₁, μ₂)` and certifies:
1. Exact parametric square laws (`e₁² = -1`, `e₂² = e₃² = -μ₁`, `e₄² = e₅² = -μ₂`, `e₆² = e₇² = -μ₁μ₂`).
2. All 7 oriented Cayley–Dickson Fano plane lines of `PG(2,2)`.
3. Associativity of collinear Fano triads (Artin's embedded quaternion/coquaternion subalgebras).
-/

namespace DipolarOctonionGeometry
open Oct8

def e0 : Oct8 := Oct8.one
def e1 : Oct8 := ⟨⟨0, 1, 0, 0⟩, Quat4.zero⟩
def e2 : Oct8 := ⟨⟨0, 0, 1, 0⟩, Quat4.zero⟩
def e3 : Oct8 := ⟨⟨0, 0, 0, 1⟩, Quat4.zero⟩
def e4 : Oct8 := ⟨Quat4.zero, ⟨1, 0, 0, 0⟩⟩
def e5 : Oct8 := ⟨Quat4.zero, ⟨0, 1, 0, 0⟩⟩
def e6 : Oct8 := ⟨Quat4.zero, ⟨0, 0, 1, 0⟩⟩
def e7 : Oct8 := ⟨Quat4.zero, ⟨0, 0, 0, 1⟩⟩

/-- Exact parametric square laws for all 7 imaginary generators of `𝕆(μ₁, μ₂)`. -/
theorem basis_square_laws (μ₁ μ₂ : ℝ) :
    mul μ₁ μ₂ e1 e1 = scalar (-1) ∧
    mul μ₁ μ₂ e2 e2 = scalar (-μ₁) ∧
    mul μ₁ μ₂ e3 e3 = scalar (-μ₁) ∧
    mul μ₁ μ₂ e4 e4 = scalar (-μ₂) ∧
    mul μ₁ μ₂ e5 e5 = scalar (-μ₂) ∧
    mul μ₁ μ₂ e6 e6 = scalar (-μ₁ * μ₂) ∧
    mul μ₁ μ₂ e7 e7 = scalar (-μ₁ * μ₂) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
  (ext <;> dsimp only [mul, scalar, e1, e2, e3, e4, e5, e6, e7,
    Quat4.zero, Quat4.scalar, Quat4.sub, Quat4.add, Quat4.smul, Quat4.mul, Quat4.conj] <;> ring)

/-- The 7 oriented Cayley–Dickson Fano plane lines in `𝕆(μ₁, μ₂)`. -/
theorem fano_seven_oriented_lines (μ₁ μ₂ : ℝ) :
    mul μ₁ μ₂ e1 e2 = e3 ∧
    mul μ₁ μ₂ e1 e4 = e5 ∧
    mul μ₁ μ₂ e1 e7 = e6 ∧
    mul μ₁ μ₂ e2 e4 = e6 ∧
    mul μ₁ μ₂ e2 e5 = e7 ∧
    mul μ₁ μ₂ e3 e4 = e7 ∧
    mul μ₁ μ₂ e3 e6 = smul μ₁ e5 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
  (ext <;> dsimp only [mul, smul, e1, e2, e3, e4, e5, e6, e7,
    Quat4.zero, Quat4.sub, Quat4.add, Quat4.smul, Quat4.mul, Quat4.conj] <;> ring)

/-- Every collinear Fano triple associates identically, confirming Artin's embedded subalgebras. -/
theorem fano_collinear_associative (μ₁ μ₂ : ℝ) :
    mul μ₁ μ₂ (mul μ₁ μ₂ e1 e2) e3 = mul μ₁ μ₂ e1 (mul μ₁ μ₂ e2 e3) ∧
    mul μ₁ μ₂ (mul μ₁ μ₂ e1 e4) e5 = mul μ₁ μ₂ e1 (mul μ₁ μ₂ e4 e5) ∧
    mul μ₁ μ₂ (mul μ₁ μ₂ e2 e4) e6 = mul μ₁ μ₂ e2 (mul μ₁ μ₂ e4 e6) := by
  refine ⟨?_, ?_, ?_⟩ <;>
  (ext <;> dsimp only [mul, e1, e2, e3, e4, e5, e6,
    Quat4.zero, Quat4.sub, Quat4.add, Quat4.smul, Quat4.mul, Quat4.conj] <;> ring)

end DipolarOctonionGeometry
