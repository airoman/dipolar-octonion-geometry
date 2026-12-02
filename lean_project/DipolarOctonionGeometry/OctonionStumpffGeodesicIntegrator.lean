import DipolarOctonionGeometry.CayleyMapS7AndNewtonPolish8D

/-!
# Module 15: Branchless 8D Dipolar–Stumpff & Cayley Geodesic Integrators on `S⁷` and `𝕆(μ₁, μ₂)`

Constructs two zero-trig time-stepping integrators for 8D octonionic flows driven by a
7-dimensional pure-imaginary angular/phase generator `ω ∈ Im 𝕆(μ₁, μ₂)`:
1. **Exact `S⁷` Cayley Geodesic Step `cayleyStepS7 dt ω x`:**
   `x(t + dt) = cayleyS7((dt / 2) • ω) * x(t)` preserves `OnUnitS7` to exact algebraic identity
   for ALL `dt ∈ ℝ` and ALL `ω`, with zero `sin`, `cos`, `acos`, or `sqrt` evaluations, and
   reduces to `x` at `dt = 0`.
2. **Branchless Parametric Stumpff Propagator `stumpffOctRotor μ₁ μ₂ dt ω`:**
   `R(dt) = c₀(κ dt²) • 1 + (dt · c₁(κ dt²)) • pure7(ω)` where `κ = N_{μ₁,μ₂}(pure7 ω)`
   seamlessly spans elliptic (`κ > 0`), parabolic/Galilean (`κ = 0 ⟹ c₀ = c₁ = 1`), and
   hyperbolic split-octonionic (`κ < 0`) regimes via universal even polynomials.
-/

namespace DipolarOctonionGeometry
open Oct8

/-- Zero-trig, unconditionally norm-preserving `S⁷` geodesic time step. -/
noncomputable def cayleyStepS7 (dt : ℝ) (ω x : Oct8) : Oct8 :=
  mul 1 1 (cayleyS7 (smul (dt / 2) ω)) x

/-- Exact `S⁷` norm conservation for arbitrarily large steps `dt` and velocities `ω`! -/
theorem cayleyStepS7_preserves_unitS7 (dt : ℝ) (ω x : Oct8) (hx : OnUnitS7 x) :
    OnUnitS7 (cayleyStepS7 dt ω x) := by
  unfold cayleyStepS7 OnUnitS7 at *
  rw [normSq_mul]
  have hc : normSq 1 1 (cayleyS7 (smul (dt / 2) ω)) = 1 := cayleyS7_on_unitS7 _
  rw [hc, hx]
  norm_num

theorem cayleyStepS7_zero_dt (ω x : Oct8) :
    cayleyStepS7 0 ω x = x := by
  unfold cayleyStepS7 cayleyS7 pure7
  dsimp only []
  have h0 : smul (0 / 2 : ℝ) ω = zero := by
    ext <;> simp [smul, zero, Quat4.smul, Quat4.zero]
  rw [h0]
  have h1 : add (scalar ((1 - normSq 1 1 ⟨⟨0, zero.a.x, zero.a.y, zero.a.z⟩, zero.b⟩) *
      (1 / (1 + normSq 1 1 ⟨⟨0, zero.a.x, zero.a.y, zero.a.z⟩, zero.b⟩))))
      (smul (2 * (1 / (1 + normSq 1 1 ⟨⟨0, zero.a.x, zero.a.y, zero.a.z⟩, zero.b⟩)))
      ⟨⟨0, zero.a.x, zero.a.y, zero.a.z⟩, zero.b⟩) = one := by
    ext <;> simp [zero, normSq, add, scalar, smul, one, Quat4.zero, Quat4.normSq,
      Quat4.add, Quat4.scalar, Quat4.smul, Quat4.one]
  rw [h1]
  exact Oct8.one_mul 1 1 x

/-- 4th-order universal Stumpff kernels `c₀(z) = 1 - z/2 + z²/24` and `c₁(z) = 1 - z/6 + z²/120`. -/
noncomputable def stumpffC0 (z : ℝ) : ℝ := 1 - z / 2 + z ^ 2 / 24
noncomputable def stumpffC1 (z : ℝ) : ℝ := 1 - z / 6 + z ^ 2 / 120

/-- Branchless parametric 8D Stumpff octonion propagator across all `(μ₁, μ₂)` signatures. -/
noncomputable def stumpffOctRotor (μ₁ μ₂ dt : ℝ) (ω : Oct8) : Oct8 :=
  let p := pure7 ω
  let z := normSq μ₁ μ₂ p * dt ^ 2
  add (scalar (stumpffC0 z)) (smul (dt * stumpffC1 z) p)

/-- On the split-octonionic null cone `N_{μ₁,μ₂}(pure7 ω) = 0`, the Stumpff propagator reduces
    WITHOUT branching to exact Galilean linear transport `1 + dt • pure7(ω)` with unit norm `1`! -/
theorem stumpffOctRotor_parabolic_nullCone_unit (μ₁ μ₂ dt : ℝ) (ω : Oct8)
    (hnull : normSq μ₁ μ₂ (pure7 ω) = 0) :
    stumpffOctRotor μ₁ μ₂ dt ω = add one (smul dt (pure7 ω)) ∧
    normSq μ₁ μ₂ (stumpffOctRotor μ₁ μ₂ dt ω) = 1 := by
  constructor
  · unfold stumpffOctRotor stumpffC0 stumpffC1
    dsimp only []
    rw [hnull]
    ext <;> simp [pure7, add, scalar, one, smul, Quat4.add, Quat4.scalar,
      Quat4.one, Quat4.zero, Quat4.smul]
  · unfold stumpffOctRotor stumpffC0 stumpffC1
    dsimp only []
    rw [hnull]
    have hp : normSq μ₁ μ₂ (pure7 ω) = 0 := hnull
    unfold pure7 normSq Quat4.normSq at hp ⊢
    simp [add, scalar, smul, Quat4.add, Quat4.scalar, Quat4.zero, Quat4.smul]
    linear_combination dt ^ 2 * hp

/-- 6th-order symplectic norm accuracy of `stumpffOctRotor`: `N(R(dt)) = 1 + O(dt⁶)`!
    Specifically, `N_{μ₁,μ₂}(stumpffOctRotor) - 1 = (1/360) z³ - (1/960) z⁴ + (1/14400) z⁵`
    (`z = κ dt²`), meaning both `dt²` AND `dt⁴` norm drift terms cancel IDENTICALLY! -/
theorem stumpffOctRotor_sixth_order_norm_conservation (μ₁ μ₂ dt : ℝ) (ω : Oct8) :
    let z := normSq μ₁ μ₂ (pure7 ω) * dt ^ 2
    normSq μ₁ μ₂ (stumpffOctRotor μ₁ μ₂ dt ω) - 1 =
      (1 / 360) * z ^ 3 - (1 / 960) * z ^ 4 + (1 / 14400) * z ^ 5 := by
  intro z
  unfold stumpffOctRotor stumpffC0 stumpffC1
  dsimp only []
  set p := pure7 ω
  have hnorm_smul : ∀ c : ℝ, normSq μ₁ μ₂ (add (scalar (1 - z / 2 + z ^ 2 / 24)) (smul c p)) =
      (1 - z / 2 + z ^ 2 / 24) ^ 2 + c ^ 2 * normSq μ₁ μ₂ p := by
    intro c
    unfold p pure7 normSq Quat4.normSq add scalar smul Quat4.add Quat4.scalar Quat4.zero Quat4.smul
    ring
  rw [hnorm_smul]
  have hz : dt ^ 2 * normSq μ₁ μ₂ p = z := by unfold z p; ring
  calc
    (1 - z / 2 + z ^ 2 / 24) ^ 2 + (dt * (1 - z / 6 + z ^ 2 / 120)) ^ 2 * normSq μ₁ μ₂ p - 1
        = (1 - z / 2 + z ^ 2 / 24) ^ 2 + (1 - z / 6 + z ^ 2 / 120) ^ 2 * (dt ^ 2 * normSq μ₁ μ₂ p) - 1 := by ring
    _ = (1 - z / 2 + z ^ 2 / 24) ^ 2 + (1 - z / 6 + z ^ 2 / 120) ^ 2 * z - 1 := by rw [hz]
    _ = (1 / 360) * z ^ 3 - (1 / 960) * z ^ 4 + (1 / 14400) * z ^ 5 := by ring

end DipolarOctonionGeometry
