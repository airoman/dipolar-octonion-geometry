import DipolarOctonionGeometry.HigherCliffordS3xS3HingeOnS7

/-!
# Module 7: Maximal Parametric Octonionic Hopf Fibration `S³ ↪ S⁷ → S⁴` & Split `AdS₇`

Constructs the parametric octonionic Hopf projection `ℋ_{μ₁,μ₂} : 𝕆(μ₁, μ₂) → ℝ × ℍ(μ₁) ≅ ℝ⁵`:
- `hopf0(μ₁, μ₂, x) = N_{μ₁}(a) - μ₂ N_{μ₁}(b) ∈ ℝ`
- `hopfQuat(μ₁, x) = 2 (a ·_{μ₁} b̄) ∈ ℍ(μ₁)`
and proves:
1. **Exact 5-Coordinate Quadratic Hopf Identity:**
   `hopf0(μ₁, μ₂, x)² + μ₂ N_{μ₁}(hopfQuat(μ₁, x)) = N_{μ₁, μ₂}(x)²` for ALL `μ₁, μ₂ ∈ ℝ`!
   - At `(μ₁, μ₂) = (+1, +1)`: projects `S⁷` onto the 4-sphere `S⁴ ⊂ ℝ⁵` with `S³` fibers.
   - At `(μ₁, μ₂) = (+1, -1)`: projects unit split-octonions onto the Lorentzian 4-hyperboloid `h₀² - ‖h‖² = 1`.
2. **Exact Non-Abelian `S³` Fiber Gauge Invariance:** Because `ℍ(μ₁)` IS associative, right-acting
   on `(a, b)` diagonally by any `u ∈ ℍ(μ₁)` with `N_{μ₁}(u) = 1` leaves `(hopf0, hopfQuat)`
   identically invariant!
-/

namespace DipolarOctonionGeometry
open Oct8

def hopf0 (μ₁ μ₂ : ℝ) (x : Oct8) : ℝ :=
  Quat4.normSq μ₁ x.a - μ₂ * Quat4.normSq μ₁ x.b

def hopfQuat (μ₁ : ℝ) (x : Oct8) : Quat4 :=
  Quat4.smul 2 (Quat4.mul μ₁ x.a (Quat4.conj x.b))

/-- Diagonal right `ℍ(μ₁)` fiber action `(a, b) ◁ u = (a ·_{μ₁} u, b ·_{μ₁} u)`. -/
def rightFiberAct (μ₁ : ℝ) (x : Oct8) (u : Quat4) : Oct8 :=
  ⟨Quat4.mul μ₁ x.a u, Quat4.mul μ₁ x.b u⟩

/-- Exact 8D → 5D Parametric Hopf Quadratic Law across all `(μ₁, μ₂) ∈ ℝ²`. -/
theorem octonionic_hopf_quadratic_identity (μ₁ μ₂ : ℝ) (x : Oct8) :
    hopf0 μ₁ μ₂ x ^ 2 + μ₂ * Quat4.normSq μ₁ (hopfQuat μ₁ x) =
    normSq μ₁ μ₂ x ^ 2 := by
  simp [hopf0, hopfQuat, normSq, Quat4.normSq, Quat4.smul, Quat4.mul, Quat4.conj]
  ring

/-- Non-abelian `S³` (or `SL(2,ℝ)` for `μ₁ = -1`) gauge invariance of the Hopf base point! -/
theorem octonionic_hopf_right_S3_gauge_invariance (μ₁ μ₂ : ℝ) (x : Oct8) (u : Quat4)
    (hu : Quat4.normSq μ₁ u = 1) :
    hopf0 μ₁ μ₂ (rightFiberAct μ₁ x u) = hopf0 μ₁ μ₂ x ∧
    hopfQuat μ₁ (rightFiberAct μ₁ x u) = hopfQuat μ₁ x := by
  constructor
  · unfold hopf0 rightFiberAct
    rw [Quat4.normSq_mul, Quat4.normSq_mul, hu]
    ring
  · have hconj_mul : Quat4.conj (Quat4.mul μ₁ x.b u) =
        Quat4.mul μ₁ (Quat4.conj u) (Quat4.conj x.b) := by
      ext <;> dsimp only [Quat4.conj, Quat4.mul] <;> ring
    unfold hopfQuat rightFiberAct
    dsimp only []
    rw [hconj_mul, Quat4.mul_assoc_all, ← Quat4.mul_assoc_all μ₁ u, Quat4.mul_conj_self, hu]
    ext <;> dsimp only [Quat4.smul, Quat4.mul, Quat4.scalar] <;> ring

/-- The 6D Clifford Hinge `S³(1/√2) × S³(1/√2)` maps to the equator `hopf0 = 0` on `S⁴` (`μ₂ = +1`)
    and to the hyperboloid throat `hopf0 = 1` at `μ₂ = -1`. -/
theorem octonionic_hopf_on_balancedS3xS3 (x : Oct8) (hx : OnBalancedS3xS3 x) :
    hopf0 1 1 x = 0 ∧ hopf0 1 (-1) x = 1 := by
  rcases hx with ⟨ha, hb⟩
  unfold hopf0
  rw [ha, hb]
  constructor <;> norm_num

end DipolarOctonionGeometry
