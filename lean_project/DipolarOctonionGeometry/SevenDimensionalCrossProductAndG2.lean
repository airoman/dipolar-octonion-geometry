import DipolarOctonionGeometry.ParametricOctonionAlgebra

/-!
# Module 5: Canonical 7D Vector Cross Product & Parametric Lagrange Norm Law

By Hurwitz's composition theorem, non-trivial bilinear vector cross products satisfying
orthogonality and the Lagrange norm identity exist ONLY in dimensions `0, 1, 3, 7`.
Here we construct the parametric **7-dimensional cross product** `cross7 μ₁ μ₂ u v` on
`Im 𝕆(μ₁, μ₂) ≅ ℝ⁷` (`u.a.w = v.a.w = 0`) and prove:
1. Pure-imaginary closure `(cross7 μ₁ μ₂ u v).a.w = 0` and skew-symmetry `cross7 u v = -cross7 v u`.
2. **Exact 7D Orthogonality:** `⟨u ×₇ v, u⟩_{μ₁,μ₂} = 0` and `⟨u ×₇ v, v⟩_{μ₁,μ₂} = 0`.
3. **Exact 7D Parametric Lagrange Identity:**
   `N_{μ₁,μ₂}(u ×₇ v) + ⟨u, v⟩_{μ₁,μ₂}² = N_{μ₁,μ₂}(u) · N_{μ₁,μ₂}(v)` for all pure `u, v ∈ Im 𝕆(μ₁, μ₂)`.
-/

namespace DipolarOctonionGeometry
open Oct8

def IsPure7 (u : Oct8) : Prop := u.a.w = 0

/-- Canonical 7D commutator cross product `u ×₇ v = ½(u * v - v * u)` on `Im 𝕆(μ₁, μ₂)`. -/
noncomputable def cross7 (μ₁ μ₂ : ℝ) (u v : Oct8) : Oct8 :=
  smul (1 / 2) (sub (mul μ₁ μ₂ u v) (mul μ₁ μ₂ v u))

theorem cross7_isPure7 (μ₁ μ₂ : ℝ) (u v : Oct8) :
    IsPure7 (cross7 μ₁ μ₂ u v) := by
  unfold IsPure7 cross7
  simp [smul, sub, mul, Quat4.smul, Quat4.sub, Quat4.mul, Quat4.conj]
  ring

theorem cross7_anticomm (μ₁ μ₂ : ℝ) (u v : Oct8) :
    cross7 μ₁ μ₂ v u = neg (cross7 μ₁ μ₂ u v) := by
  ext <;> simp [cross7, neg, Quat4.neg, smul, sub, mul,
    Quat4.smul, Quat4.sub, Quat4.add, Quat4.mul, Quat4.conj] <;> ring

theorem cross7_self (μ₁ μ₂ : ℝ) (u : Oct8) :
    cross7 μ₁ μ₂ u u = zero := by
  ext <;> simp [cross7, zero, Quat4.zero, smul, sub, mul,
    Quat4.smul, Quat4.sub, Quat4.add, Quat4.mul, Quat4.conj] <;> ring

/-- Exact 7D metric orthogonality `⟨u ×₇ v, u⟩_{μ₁,μ₂} = 0` and `⟨u ×₇ v, v⟩_{μ₁,μ₂} = 0`
    for all pure imaginary octonions `u, v ∈ ℝ⁷`. -/
theorem cross7_orthogonal_both (μ₁ μ₂ : ℝ) (u v : Oct8)
    (hu : IsPure7 u) (hv : IsPure7 v) :
    innerProd μ₁ μ₂ (cross7 μ₁ μ₂ u v) u = 0 ∧
    innerProd μ₁ μ₂ (cross7 μ₁ μ₂ u v) v = 0 := by
  unfold IsPure7 at hu hv
  constructor <;>
  (simp [innerProd, cross7, smul, sub, mul, Quat4.smul, Quat4.sub, Quat4.add,
    Quat4.mul, Quat4.conj, hu, hv]; ring)

/-- Exact 7D Parametric Lagrange Identity across Euclidean, Galilean, and Split `(3,4)` signatures! -/
theorem cross7_lagrange_identity (μ₁ μ₂ : ℝ) (u v : Oct8)
    (hu : IsPure7 u) (hv : IsPure7 v) :
    normSq μ₁ μ₂ (cross7 μ₁ μ₂ u v) + (innerProd μ₁ μ₂ u v) ^ 2 =
    normSq μ₁ μ₂ u * normSq μ₁ μ₂ v := by
  unfold IsPure7 at hu hv
  simp [normSq, innerProd, cross7, smul, sub, mul, Quat4.normSq, Quat4.smul,
    Quat4.sub, Quat4.add, Quat4.mul, Quat4.conj, hu, hv]
  ring

end DipolarOctonionGeometry
