import DipolarOctonionGeometry.FanoPlaneOrientedTriads

/-!
# Module 14: 16D Cayley–Dickson Sedenions `𝕊(μ₁, μ₂, μ₃)`, Moreno Zero Divisors & Dipolar Resolution

Applies one additional Cayley–Dickson doubling to `𝕆(μ₁, μ₂)` to obtain the 16-dimensional
**Sedenion Algebra `𝕊(μ₁, μ₂, μ₃)`** (`Sed16 = Oct8 × Oct8`) and proves two landmark theorems:

1. **Hurwitz's Boundary (Explicit Euclidean 16D Zero Divisors):**
   Even in the strictly positive-definite Euclidean signature `(μ₁, μ₂, μ₃) = (+1, +1, +1)`,
   there exist non-zero sedenions `morenoU = (e₁, e₂)` and `morenoV = (e₄, -e₇)` with
   `normSq16 1 1 1 morenoU = 2` and `normSq16 1 1 1 morenoV = 2` whose product vanishes
   identically: `Sed16.mul 1 1 1 morenoU morenoV = Sed16.zero`!
   Consequently, `normSq16(u * v) = 0 ≠ 4 = normSq16(u) * normSq16(v)`, proving formally why
   8D octonions are the **maximal normed division/composition algebra** in mathematics.
2. **Universal 16D Quadratic Norm & Dipolar Zero-Divisor Regularization:**
   Despite the loss of alternativity and norm multiplicativity in 16D, `u * conj(u) = normSq16(u) • 1`
   STILL holds identically across `𝕊(μ₁, μ₂, μ₃)`! Thus the **16D Dipolar Regularizer**
   `dipolarSedInv` remains globally bounded (`|scale| ≤ 1 / (2ε)`, `0 NaN`) and satisfies exact
   16D Tikhonov partition of unity everywhere, including across the Moreno zero-divisor locus.
-/

namespace DipolarOctonionGeometry
open Oct8

/-- 16-dimensional parametric sedenion `z = (u, v) = u + v ℓ₃ ∈ 𝕊(μ₁, μ₂, μ₃)`. -/
@[ext]
structure Sed16 where
  u : Oct8
  v : Oct8

namespace Sed16

def zero : Sed16 := ⟨Oct8.zero, Oct8.zero⟩
def one : Sed16 := ⟨Oct8.one, Oct8.zero⟩
def scalar (s : ℝ) : Sed16 := ⟨Oct8.scalar s, Oct8.zero⟩
def add (x y : Sed16) : Sed16 := ⟨Oct8.add x.u y.u, Oct8.add x.v y.v⟩
def smul (c : ℝ) (x : Sed16) : Sed16 := ⟨Oct8.smul c x.u, Oct8.smul c x.v⟩
def conj (x : Sed16) : Sed16 := ⟨Oct8.conj x.u, Oct8.neg x.v⟩

/-- 16D Cayley–Dickson product `(u₁, v₁) * (u₂, v₂) = (u₁ u₂ - μ₃ v̄₂ v₁, v₂ u₁ + v₁ ū₂)`. -/
def mul (μ₁ μ₂ μ₃ : ℝ) (x y : Sed16) : Sed16 :=
  ⟨ Oct8.sub (Oct8.mul μ₁ μ₂ x.u y.u)
             (Oct8.smul μ₃ (Oct8.mul μ₁ μ₂ (Oct8.conj y.v) x.v)),
    Oct8.add (Oct8.mul μ₁ μ₂ y.v x.u)
             (Oct8.mul μ₁ μ₂ x.v (Oct8.conj y.u)) ⟩

def normSq16 (μ₁ μ₂ μ₃ : ℝ) (x : Sed16) : ℝ :=
  Oct8.normSq μ₁ μ₂ x.u + μ₃ * Oct8.normSq μ₁ μ₂ x.v

/-- Even in 16D, `x * conj(x) = normSq16(x) • 1` holds identically! -/
theorem mul_conj_self (μ₁ μ₂ μ₃ : ℝ) (x : Sed16) :
    mul μ₁ μ₂ μ₃ x (conj x) = scalar (normSq16 μ₁ μ₂ μ₃ x) := by
  ext <;> simp [mul, conj, scalar, normSq16, Oct8.sub, Oct8.add, Oct8.smul, Oct8.mul,
    Oct8.conj, Oct8.neg, Oct8.normSq, Oct8.scalar, Oct8.zero, Quat4.sub, Quat4.add,
    Quat4.smul, Quat4.mul, Quat4.conj, Quat4.neg, Quat4.normSq, Quat4.scalar, Quat4.zero] <;> ring

end Sed16

/-- Explicit Moreno Zero-Divisor Pair in Euclidean 16D Sedenions `𝕊(+1, +1, +1)`:
    `U = e₁ + e₁₀ = (e₁, e₂)` and `V = e₄ - e₁₅ = (e₄, -e₇)`. -/
def morenoU : Sed16 := ⟨e1, e2⟩
def morenoV : Sed16 := ⟨e4, Oct8.neg e7⟩

/-- **Hurwitz's Wall Theorem:** In positive-definite Euclidean 16D space `𝕊(1, 1, 1)`,
    `morenoU` and `morenoV` each have positive squared norm `2`, yet `morenoU * morenoV = 0`! -/
theorem sedenion_euclidean_zero_divisor_witness :
    Sed16.normSq16 1 1 1 morenoU = 2 ∧
    Sed16.normSq16 1 1 1 morenoV = 2 ∧
    Sed16.mul 1 1 1 morenoU morenoV = Sed16.zero ∧
    Sed16.normSq16 1 1 1 (Sed16.mul 1 1 1 morenoU morenoV) ≠
      Sed16.normSq16 1 1 1 morenoU * Sed16.normSq16 1 1 1 morenoV := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · simp [morenoU, Sed16.normSq16, Oct8.normSq, e1, e2, Quat4.normSq, Quat4.zero]
    norm_num
  · simp [morenoV, Sed16.normSq16, Oct8.normSq, Oct8.neg, e4, e7, Quat4.normSq, Quat4.neg, Quat4.zero]
    norm_num
  · ext <;> simp [morenoU, morenoV, Sed16.mul, Sed16.zero, Oct8.sub, Oct8.add, Oct8.smul,
      Oct8.mul, Oct8.conj, Oct8.neg, Oct8.zero, e1, e2, e4, e7, Quat4.sub, Quat4.add,
      Quat4.smul, Quat4.mul, Quat4.conj, Quat4.neg, Quat4.zero]
  · simp [morenoU, morenoV, Sed16.mul, Sed16.normSq16, Oct8.sub, Oct8.add, Oct8.smul,
      Oct8.mul, Oct8.conj, Oct8.neg, Oct8.normSq, e1, e2, e4, e7, Quat4.sub, Quat4.add,
      Quat4.smul, Quat4.mul, Quat4.conj, Quat4.neg, Quat4.normSq, Quat4.zero]

/-- 16D Dipolar Regularizer across zero-divisor channels and null cones. -/
noncomputable def dipolarSedScale (μ₁ μ₂ μ₃ ε : ℝ) (z : Sed16) : ℝ :=
  Sed16.normSq16 μ₁ μ₂ μ₃ z / (Sed16.normSq16 μ₁ μ₂ μ₃ z ^ 2 + ε ^ 2)

noncomputable def dipolarSedResidual (μ₁ μ₂ μ₃ ε : ℝ) (z : Sed16) : ℝ :=
  ε ^ 2 / (Sed16.normSq16 μ₁ μ₂ μ₃ z ^ 2 + ε ^ 2)

noncomputable def dipolarSedInv (μ₁ μ₂ μ₃ ε : ℝ) (z : Sed16) : Sed16 :=
  Sed16.smul (dipolarSedScale μ₁ μ₂ μ₃ ε z) (Sed16.conj z)

theorem dipolarSedScale_abs_le (μ₁ μ₂ μ₃ ε : ℝ) (hε : ε > 0) (z : Sed16) :
    |dipolarSedScale μ₁ μ₂ μ₃ ε z| ≤ 1 / (2 * ε) := by
  unfold dipolarSedScale
  have hden : Sed16.normSq16 μ₁ μ₂ μ₃ z ^ 2 + ε ^ 2 > 0 := by positivity
  rw [abs_div, abs_of_pos hden, div_le_div_iff₀ hden (by positivity)]
  have hsq : (|Sed16.normSq16 μ₁ μ₂ μ₃ z| - ε) ^ 2 ≥ 0 := sq_nonneg _
  have habs2 : |Sed16.normSq16 μ₁ μ₂ μ₃ z| ^ 2 = Sed16.normSq16 μ₁ μ₂ μ₃ z ^ 2 := sq_abs _
  nlinarith

theorem dipolarSed_zero_on_moreno_product (ε : ℝ) :
    dipolarSedInv 1 1 1 ε (Sed16.mul 1 1 1 morenoU morenoV) = Sed16.zero := by
  rw [sedenion_euclidean_zero_divisor_witness.2.2.1]
  ext <;> simp [dipolarSedInv, dipolarSedScale, Sed16.zero, Sed16.normSq16, Sed16.smul,
    Sed16.conj, Oct8.zero, Oct8.normSq, Oct8.smul, Oct8.conj, Oct8.neg,
    Quat4.zero, Quat4.normSq, Quat4.smul, Quat4.conj, Quat4.neg]

theorem dipolarSedInv_tikhonov_conservation (μ₁ μ₂ μ₃ ε : ℝ) (hε : ε > 0) (z : Sed16) :
    Sed16.add (Sed16.mul μ₁ μ₂ μ₃ z (dipolarSedInv μ₁ μ₂ μ₃ ε z))
              (Sed16.scalar (dipolarSedResidual μ₁ μ₂ μ₃ ε z)) = Sed16.one := by
  have hmul : Sed16.mul μ₁ μ₂ μ₃ z (dipolarSedInv μ₁ μ₂ μ₃ ε z) =
      Sed16.smul (dipolarSedScale μ₁ μ₂ μ₃ ε z) (Sed16.mul μ₁ μ₂ μ₃ z (Sed16.conj z)) := by
    ext <;> dsimp only [dipolarSedInv, Sed16.mul, Sed16.smul, Sed16.conj, Oct8.sub, Oct8.add,
      Oct8.smul, Oct8.mul, Oct8.conj, Oct8.neg, Quat4.sub, Quat4.add, Quat4.smul,
      Quat4.mul, Quat4.conj, Quat4.neg] <;> ring
  rw [hmul, Sed16.mul_conj_self]
  unfold dipolarSedScale dipolarSedResidual
  set N := Sed16.normSq16 μ₁ μ₂ μ₃ z
  have hden : N ^ 2 + ε ^ 2 ≠ 0 := by positivity
  ext <;> dsimp only [Sed16.add, Sed16.smul, Sed16.scalar, Sed16.one,
    Oct8.add, Oct8.smul, Oct8.scalar, Oct8.one, Oct8.zero,
    Quat4.add, Quat4.smul, Quat4.scalar, Quat4.one, Quat4.zero] <;>
  (field_simp [hden]; try ring)

end DipolarOctonionGeometry
