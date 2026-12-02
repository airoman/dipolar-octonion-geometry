import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Tactic

/-!
# Module 1: Parametric 8D Cayley–Dickson Octonion Algebra `𝕆(μ₁, μ₂)`

Constructs the two-parameter family of 8-dimensional real composition algebras `𝕆(μ₁, μ₂)`
obtained by Cayley–Dickson doubling of the 4D phase-modulated quaternion algebra `ℍ(μ₁)`
with secondary phase modulus `μ₂ ∈ ℝ`:
- `(μ₁, μ₂) = (+1, +1)`: Division Octonions `𝕆` (Euclidean signature `(8,0)`, unit sphere `S⁷`).
- `(μ₁, μ₂) = (+1,  0)` or `(0, 0)`: Degenerate Galilean / Dual Semi-Octonions `𝕆₀`.
- `(μ₁, μ₂) = (+1, -1)` or `(-1, ±1)`: Zorn Split-Octonions `𝕆̃` (neutral signature `(4,4)`).

Proves exact conjugation involutivity, anti-homomorphism `conj(x * y) = conj(y) * conj(x)`,
norm identity `x * conj(x) = conj(x) * x = normSq(x) • 1`, and universal **Degen–Zorn 8-Square
Norm Multiplicativity** `normSq μ₁ μ₂ (x * y) = normSq μ₁ μ₂ x * normSq μ₁ μ₂ y` for all `μ₁, μ₂ ∈ ℝ`.
-/

namespace DipolarOctonionGeometry

/-- 4-dimensional phase-modulated quaternion `q = (w, x, y, z) ∈ ℍ(μ₁)`. -/
@[ext]
structure Quat4 where
  w : ℝ
  x : ℝ
  y : ℝ
  z : ℝ

namespace Quat4

def zero : Quat4 := ⟨0, 0, 0, 0⟩
def one : Quat4 := ⟨1, 0, 0, 0⟩
def scalar (s : ℝ) : Quat4 := ⟨s, 0, 0, 0⟩
def neg (q : Quat4) : Quat4 := ⟨-q.w, -q.x, -q.y, -q.z⟩
def add (p q : Quat4) : Quat4 := ⟨p.w + q.w, p.x + q.x, p.y + q.y, p.z + q.z⟩
def sub (p q : Quat4) : Quat4 := ⟨p.w - q.w, p.x - q.x, p.y - q.y, p.z - q.z⟩
def smul (c : ℝ) (q : Quat4) : Quat4 := ⟨c * q.w, c * q.x, c * q.y, c * q.z⟩
def conj (q : Quat4) : Quat4 := ⟨q.w, -q.x, -q.y, -q.z⟩

def mul (μ₁ : ℝ) (p q : Quat4) : Quat4 :=
  ⟨ p.w * q.w - p.x * q.x - μ₁ * (p.y * q.y + p.z * q.z),
    p.w * q.x + p.x * q.w + μ₁ * (p.y * q.z - p.z * q.y),
    p.w * q.y - p.x * q.z + p.y * q.w + p.z * q.x,
    p.w * q.z + p.x * q.y - p.y * q.x + p.z * q.w ⟩

def normSq (μ₁ : ℝ) (q : Quat4) : ℝ :=
  (q.w ^ 2 + q.x ^ 2) + μ₁ * (q.y ^ 2 + q.z ^ 2)

theorem mul_assoc_all (μ₁ : ℝ) (p q r : Quat4) :
    mul μ₁ (mul μ₁ p q) r = mul μ₁ p (mul μ₁ q r) := by
  ext <;> simp [mul] <;> ring

theorem normSq_mul (μ₁ : ℝ) (p q : Quat4) :
    normSq μ₁ (mul μ₁ p q) = normSq μ₁ p * normSq μ₁ q := by
  simp [normSq, mul]
  ring

theorem mul_conj_self (μ₁ : ℝ) (q : Quat4) :
    mul μ₁ q (conj q) = scalar (normSq μ₁ q) := by
  ext <;> simp [mul, conj, scalar, normSq] <;> ring

theorem conj_mul_self (μ₁ : ℝ) (q : Quat4) :
    mul μ₁ (conj q) q = scalar (normSq μ₁ q) := by
  ext <;> simp [mul, conj, scalar, normSq] <;> ring

end Quat4

/-- 8-dimensional phase-modulated octonion `x = (a, b) = a + b ℓ ∈ 𝕆(μ₁, μ₂)`. -/
@[ext]
structure Oct8 where
  a : Quat4
  b : Quat4

namespace Oct8

def zero : Oct8 := ⟨Quat4.zero, Quat4.zero⟩
def one : Oct8 := ⟨Quat4.one, Quat4.zero⟩
def scalar (s : ℝ) : Oct8 := ⟨Quat4.scalar s, Quat4.zero⟩
def neg (x : Oct8) : Oct8 := ⟨Quat4.neg x.a, Quat4.neg x.b⟩
def add (x y : Oct8) : Oct8 := ⟨Quat4.add x.a y.a, Quat4.add x.b y.b⟩
def sub (x y : Oct8) : Oct8 := ⟨Quat4.sub x.a y.a, Quat4.sub x.b y.b⟩
def smul (c : ℝ) (x : Oct8) : Oct8 := ⟨Quat4.smul c x.a, Quat4.smul c x.b⟩
def conj (x : Oct8) : Oct8 := ⟨Quat4.conj x.a, Quat4.neg x.b⟩

/-- Parametric Cayley–Dickson product `(a, b) * (c, d) = (ac - μ₂ d̄ b, da + b c̄)`. -/
def mul (μ₁ μ₂ : ℝ) (x y : Oct8) : Oct8 :=
  ⟨ Quat4.sub (Quat4.mul μ₁ x.a y.a)
              (Quat4.smul μ₂ (Quat4.mul μ₁ (Quat4.conj y.b) x.b)),
    Quat4.add (Quat4.mul μ₁ y.b x.a)
              (Quat4.mul μ₁ x.b (Quat4.conj y.a)) ⟩

/-- 8D quadratic norm `N_{μ₁,μ₂}(a, b) = N_{μ₁}(a) + μ₂ N_{μ₁}(b)`. -/
def normSq (μ₁ μ₂ : ℝ) (x : Oct8) : ℝ :=
  Quat4.normSq μ₁ x.a + μ₂ * Quat4.normSq μ₁ x.b

/-- Symmetric bilinear polarization `⟨x, y⟩_{μ₁,μ₂}`. -/
def innerProd (μ₁ μ₂ : ℝ) (x y : Oct8) : ℝ :=
  (x.a.w * y.a.w + x.a.x * y.a.x) + μ₁ * (x.a.y * y.a.y + x.a.z * y.a.z) +
  μ₂ * ((x.b.w * y.b.w + x.b.x * y.b.x) + μ₁ * (x.b.y * y.b.y + x.b.z * y.b.z))

theorem mul_one (μ₁ μ₂ : ℝ) (x : Oct8) : mul μ₁ μ₂ x one = x := by
  ext <;> simp [mul, one, Quat4.one, Quat4.zero, Quat4.sub, Quat4.add,
    Quat4.smul, Quat4.mul, Quat4.conj]

theorem one_mul (μ₁ μ₂ : ℝ) (x : Oct8) : mul μ₁ μ₂ one x = x := by
  ext <;> simp [mul, one, Quat4.one, Quat4.zero, Quat4.sub, Quat4.add,
    Quat4.smul, Quat4.mul, Quat4.conj]

theorem conj_conj (x : Oct8) : conj (conj x) = x := by
  ext <;> simp [conj, Quat4.conj, Quat4.neg]

theorem conj_mul (μ₁ μ₂ : ℝ) (x y : Oct8) :
    conj (mul μ₁ μ₂ x y) = mul μ₁ μ₂ (conj y) (conj x) := by
  ext <;> simp [conj, mul, Quat4.conj, Quat4.neg, Quat4.sub, Quat4.add,
    Quat4.smul, Quat4.mul] <;> ring

theorem mul_conj_self (μ₁ μ₂ : ℝ) (x : Oct8) :
    mul μ₁ μ₂ x (conj x) = scalar (normSq μ₁ μ₂ x) := by
  ext <;> simp [mul, conj, scalar, normSq, Quat4.sub, Quat4.add, Quat4.smul,
    Quat4.mul, Quat4.conj, Quat4.neg, Quat4.normSq, Quat4.scalar, Quat4.zero] <;> ring

theorem conj_mul_self (μ₁ μ₂ : ℝ) (x : Oct8) :
    mul μ₁ μ₂ (conj x) x = scalar (normSq μ₁ μ₂ x) := by
  ext <;> simp [mul, conj, scalar, normSq, Quat4.sub, Quat4.add, Quat4.smul,
    Quat4.mul, Quat4.conj, Quat4.neg, Quat4.normSq, Quat4.scalar, Quat4.zero] <;> ring

/-- Universal 8-Square Degen–Zorn Norm Multiplicativity for all `μ₁, μ₂ ∈ ℝ`. -/
theorem normSq_mul (μ₁ μ₂ : ℝ) (x y : Oct8) :
    normSq μ₁ μ₂ (mul μ₁ μ₂ x y) = normSq μ₁ μ₂ x * normSq μ₁ μ₂ y := by
  simp [normSq, mul, Quat4.normSq, Quat4.sub, Quat4.add, Quat4.smul, Quat4.mul, Quat4.conj]
  ring

theorem innerProd_self_eq_normSq (μ₁ μ₂ : ℝ) (x : Oct8) :
    innerProd μ₁ μ₂ x x = normSq μ₁ μ₂ x := by
  simp [innerProd, normSq, Quat4.normSq]
  ring

end Oct8
end DipolarOctonionGeometry
