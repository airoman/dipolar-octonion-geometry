import DipolarOctonionGeometry.FanoPlaneOrientedTriads
import DipolarOctonionGeometry.MoufangIdentitiesAndAlternativity

/-!
# Module 4: The Octonionic Associator `[x, y, z]` — Trilinear Alternation & Tactical Torsion

Defines the associator `[x, y, z] = (x * y) * z - x * (y * z)` in `𝕆(μ₁, μ₂)` and proves:
1. **Pure-Imaginary Trace Vanishing:** `[x, y, z].a.w = 0` identically (`Re([x,y,z]) = 0` for all `x, y, z`).
2. **Complete Skew-Symmetric Alternation:** `[x, y, z]` changes sign under every transposition
   `x ↔ y`, `y ↔ z`, `x ↔ z`, and vanishes whenever any two arguments coincide.
3. **Non-Collinear Fano Torsion Witness:** `[e₁, e₂, e₄] = (0, (0,0,0,-2)) = -2 e₇ ≠ 0`, measuring
   exact 3-body non-associative order sensitivity.
-/

namespace DipolarOctonionGeometry
open Oct8

/-- Parametric octonionic associator `[x, y, z]_{μ₁,μ₂} = (xy)z - x(yz)`. -/
def associator (μ₁ μ₂ : ℝ) (x y z : Oct8) : Oct8 :=
  sub (mul μ₁ μ₂ (mul μ₁ μ₂ x y) z) (mul μ₁ μ₂ x (mul μ₁ μ₂ y z))

/-- The scalar (real) part of the associator vanishes identically: `Re((xy)z) = Re(x(yz))`! -/
theorem associator_real_part_zero (μ₁ μ₂ : ℝ) (x y z : Oct8) :
    (associator μ₁ μ₂ x y z).a.w = 0 := by
  simp [associator, sub, mul, Quat4.sub, Quat4.add, Quat4.smul, Quat4.mul, Quat4.conj]
  ring

theorem associator_self_left (μ₁ μ₂ : ℝ) (x y : Oct8) :
    associator μ₁ μ₂ x x y = zero := by
  ext <;> simp [associator, zero, Quat4.zero, sub, mul,
    Quat4.sub, Quat4.add, Quat4.smul, Quat4.mul, Quat4.conj] <;> ring

theorem associator_self_mid (μ₁ μ₂ : ℝ) (x y : Oct8) :
    associator μ₁ μ₂ x y x = zero := by
  ext <;> simp [associator, zero, Quat4.zero, sub, mul,
    Quat4.sub, Quat4.add, Quat4.smul, Quat4.mul, Quat4.conj] <;> ring

theorem associator_self_right (μ₁ μ₂ : ℝ) (x y : Oct8) :
    associator μ₁ μ₂ x y y = zero := by
  ext <;> simp [associator, zero, Quat4.zero, sub, mul,
    Quat4.sub, Quat4.add, Quat4.smul, Quat4.mul, Quat4.conj] <;> ring

/-- Complete trilinear skew-symmetry under transpositions `(1 2)` and `(2 3)`. -/
theorem associator_skew_swap12 (μ₁ μ₂ : ℝ) (x y z : Oct8) :
    associator μ₁ μ₂ y x z = neg (associator μ₁ μ₂ x y z) := by
  ext <;> simp [associator, neg, Quat4.neg, sub, mul,
    Quat4.sub, Quat4.add, Quat4.smul, Quat4.mul, Quat4.conj] <;> ring

theorem associator_skew_swap23 (μ₁ μ₂ : ℝ) (x y z : Oct8) :
    associator μ₁ μ₂ x z y = neg (associator μ₁ μ₂ x y z) := by
  ext <;> simp [associator, neg, Quat4.neg, sub, mul,
    Quat4.sub, Quat4.add, Quat4.smul, Quat4.mul, Quat4.conj] <;> ring

theorem associator_cyclic_invariant (μ₁ μ₂ : ℝ) (x y z : Oct8) :
    associator μ₁ μ₂ y z x = associator μ₁ μ₂ x y z := by
  ext <;> simp [associator, sub, mul,
    Quat4.sub, Quat4.add, Quat4.smul, Quat4.mul, Quat4.conj] <;> ring

/-- Non-vanishing tactical torsion on off-line Fano triple `(e₁, e₂, e₄)`:
    `(e₁ e₂) e₄ - e₁ (e₂ e₄) = 2 e₇ ≠ 0` for all `μ₁, μ₂ ∈ ℝ`! -/
theorem associator_e1_e2_e4_eq_two_e7 (μ₁ μ₂ : ℝ) :
    associator μ₁ μ₂ e1 e2 e4 = smul 2 e7 ∧
    associator μ₁ μ₂ e1 e2 e4 ≠ zero := by
  constructor
  · ext <;> dsimp only [associator, smul, sub, mul, e1, e2, e4, e7, Quat4.zero,
      Quat4.sub, Quat4.add, Quat4.smul, Quat4.mul, Quat4.conj] <;> ring
  · intro h
    have hbz : (associator μ₁ μ₂ e1 e2 e4).b.z = zero.b.z := by rw [h]
    simp [associator, zero, Quat4.zero, sub, mul, e1, e2, e4,
      Quat4.sub, Quat4.add, Quat4.smul, Quat4.mul, Quat4.conj] at hbz

end DipolarOctonionGeometry
