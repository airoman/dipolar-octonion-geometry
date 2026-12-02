import DipolarOctonionGeometry.HigherCliffordS3xS3HingeOnS7

/-!
# Module 9: Zero-Trig Rational Cayley Map onto `S⁷` & Division-Free 8D Newton Polish

Constructs branchless, `sqrt`-free, `sin/cos`-free rational charts onto the 7-sphere `S⁷ ⊂ 𝕆`:
1. **7D Pure-Imaginary Projection `pure7`:** Extracts `Im 𝕆 ≅ ℝ⁷`.
2. **Exact Rational Cayley Map `cayleyS7 : Oct8 → Oct8`:**
   Maps any `τ ∈ ℝ⁷` (via `p = pure7 τ`) to `((1 - ‖p‖²) / (1 + ‖p‖²), 2p / (1 + ‖p‖²)) ∈ S⁷`
   using only rational arithmetic — proving `OnUnitS7 (cayleyS7 τ)` unconditionally.
3. **Parametric Cayley Rotor `cayleyOct μ₁ μ₂`:** Preserves `normSq μ₁ μ₂ = 1` across all signatures
   outside the non-singular denominator locus `1 + N_{μ₁,μ₂}(p) ≠ 0`.
4. **Division-Free 8D Newton–Schulz Polish `newtonPolishS7`:**
   `P₈(x) = ((3 - N_{1,1}(x)) / 2) • x` achieves exact quadratic convergence
   `1 - N(P₈(x)) = ¼ (1 - N(x))² (4 - N(x))` onto `S⁷`.
-/

namespace DipolarOctonionGeometry
open Oct8

/-- Projection onto the 7-dimensional pure-imaginary subspace `Im 𝕆 ≅ ℝ⁷`. -/
def pure7 (τ : Oct8) : Oct8 :=
  ⟨⟨0, τ.a.x, τ.a.y, τ.a.z⟩, τ.b⟩

theorem pure7_a_w_zero (τ : Oct8) : (pure7 τ).a.w = 0 := rfl

theorem normSq11_pure7_nonneg (τ : Oct8) : 0 ≤ normSq 1 1 (pure7 τ) := by
  unfold pure7 normSq Quat4.normSq
  positivity

/-- Zero-trig, `sqrt`-free rational Cayley map from `Im 𝕆 ≅ ℝ⁷` onto the 7-sphere `S⁷`. -/
noncomputable def cayleyS7 (τ : Oct8) : Oct8 :=
  let p := pure7 τ
  let s := normSq 1 1 p
  let invDen := 1 / (1 + s)
  add (scalar ((1 - s) * invDen)) (smul (2 * invDen) p)

/-- Unconditional exactness on `S⁷`: `cayleyS7 τ` has unit Euclidean 8-norm for ALL `τ`. -/
theorem cayleyS7_on_unitS7 (τ : Oct8) : OnUnitS7 (cayleyS7 τ) := by
  unfold OnUnitS7 cayleyS7
  set p := pure7 τ
  have hs_nonneg : 0 ≤ normSq 1 1 p := normSq11_pure7_nonneg τ
  have hden : 1 + normSq 1 1 p ≠ 0 := by linarith
  have hp0 : p.a.w = 0 := rfl
  simp only [normSq, add, scalar, smul, Quat4.add, Quat4.scalar, Quat4.smul,
    Quat4.zero, Quat4.normSq, hp0]
  field_simp [hden]
  unfold p pure7
  simp only [Quat4.normSq]
  ring

/-- Parametric Cayley map onto the unit quadric `N_{μ₁,μ₂}(x) = 1`. -/
noncomputable def cayleyOct (μ₁ μ₂ : ℝ) (τ : Oct8) : Oct8 :=
  let p := pure7 τ
  let s := normSq μ₁ μ₂ p
  let invDen := 1 / (1 + s)
  add (scalar ((1 - s) * invDen)) (smul (2 * invDen) p)

theorem cayleyOct_unit_normSq (μ₁ μ₂ : ℝ) (τ : Oct8)
    (hden : 1 + normSq μ₁ μ₂ (pure7 τ) ≠ 0) :
    normSq μ₁ μ₂ (cayleyOct μ₁ μ₂ τ) = 1 := by
  unfold cayleyOct
  dsimp only []
  set p := pure7 τ
  set s := normSq μ₁ μ₂ p
  have hsq : normSq μ₁ μ₂ (add (scalar ((1 - s) * (1 / (1 + s)))) (smul (2 * (1 / (1 + s))) p)) =
      ((1 - s) * (1 / (1 + s))) ^ 2 + (2 * (1 / (1 + s))) ^ 2 * s := by
    unfold s p pure7 normSq Quat4.normSq add scalar smul Quat4.add Quat4.scalar Quat4.smul Quat4.zero
    ring
  rw [hsq]
  have hs_den : 1 + s ≠ 0 := hden
  field_simp [hs_den]
  ring

/-- Division-free 8D Newton–Schulz projection onto `S⁷`: `P₈(x) = ½(3 - N_{1,1}(x)) x`. -/
noncomputable def newtonPolishS7 (x : Oct8) : Oct8 :=
  smul ((3 - normSq 1 1 x) / 2) x

theorem newtonPolishS7_fixed_on_S7 (x : Oct8) (hx : OnUnitS7 x) :
    newtonPolishS7 x = x := by
  unfold newtonPolishS7 OnUnitS7 at *
  rw [hx]
  ext <;> simp [smul, Quat4.smul] <;> ring

/-- Exact quadratic residual contraction law for `newtonPolishS7`. -/
theorem newtonPolishS7_quadratic_convergence (x : Oct8) :
    1 - normSq 1 1 (newtonPolishS7 x) =
      (1 / 4) * (1 - normSq 1 1 x) ^ 2 * (4 - normSq 1 1 x) := by
  unfold newtonPolishS7 normSq Quat4.normSq smul Quat4.smul
  ring

end DipolarOctonionGeometry
