import DipolarOctonionGeometry.FanoPlaneOrientedTriads
import DipolarOctonionGeometry.DipolarOctonionLightConeRegularizer

/-!
# Module 13: Non-Associative Moufang Loop Symmetric Cipher & Multi-Round Ratchet

In any associative algebra (matrices `GL(8, ℝ)`, quaternions `ℍ`), sequential key actions collapse
into a single linear operator: `k₂ * (k₁ * m) = (k₂ * k₁) * m`, allowing known-plaintext linear
algebraic key recovery across rounds.

In `𝕆(μ₁, μ₂)`, this module proves:
1. **Multi-Round Non-Associative Non-Collapsibility (`multi_round_key_non_collapsible`):**
   Sequential octonionic rounds `e₄ * (e₂ * e₁) ≠ (e₄ * e₂) * e₁` in `𝕆(1, 1)`, preventing
   multi-round key composition from collapsing into a single octonion multiplier.
2. **Exact Bilateral Moufang Cipher (`moufangEnc` / `moufangDec`):**
   Despite non-associativity, the symmetric Moufang wrap `E_k(m) = (k * m) * k` satisfies the
   exact quadratic scaling law `D_k(E_k(m)) = (k̄ * E_k(m)) * k̄ = N_{μ₁,μ₂}(k)² • m` for ALL `k, m`,
   yielding a lossless norm-preserving bijection whenever `N_{μ₁,μ₂}(k) = ±1`.
3. **Dipolar Light-Cone Safe Unmasking (`moufangDipolarDec`):**
   Replacing `k̄` with `dipolarOctInv μ₁ μ₂ ε k` guarantees bounded, `0 NaN` unmasking even when a
   ratchet key approaches the 7D split-octonionic null cone `N_{1,-1}(k) = 0`.
-/

namespace DipolarOctonionGeometry
open Oct8

/-- Bilateral symmetric Moufang encryption round `E_k(m) = (k * m) * k = k * (m * k)`. -/
def moufangEnc (μ₁ μ₂ : ℝ) (k m : Oct8) : Oct8 :=
  mul μ₁ μ₂ (mul μ₁ μ₂ k m) k

/-- Bilateral conjugate Moufang decryption round `D_k(c) = (k̄ * c) * k̄`. -/
def moufangDec (μ₁ μ₂ : ℝ) (k c : Oct8) : Oct8 :=
  mul μ₁ μ₂ (mul μ₁ μ₂ (conj k) c) (conj k)

/-- Explicit witness that two sequential octonion key rounds do NOT collapse to `(k₂ * k₁) * m`. -/
theorem multi_round_key_non_collapsible :
    mul 1 1 e4 (mul 1 1 e2 e1) ≠ mul 1 1 (mul 1 1 e4 e2) e1 := by
  intro h
  have h7 := congrArg (fun x : Oct8 => x.b.z) h
  simp [mul, e1, e2, e4, Quat4.zero, Quat4.sub, Quat4.add, Quat4.smul,
    Quat4.mul, Quat4.conj] at h7
  norm_num at h7

theorem mul_smul_right (μ₁ μ₂ s : ℝ) (x y : Oct8) :
    mul μ₁ μ₂ x (smul s y) = smul s (mul μ₁ μ₂ x y) := by
  ext <;> simp [mul, smul, Quat4.sub, Quat4.add, Quat4.smul, Quat4.mul, Quat4.conj] <;> ring

theorem smul_mul_left (μ₁ μ₂ s : ℝ) (x y : Oct8) :
    mul μ₁ μ₂ (smul s x) y = smul s (mul μ₁ μ₂ x y) := by
  ext <;> simp [mul, smul, Quat4.sub, Quat4.add, Quat4.smul, Quat4.mul, Quat4.conj] <;> ring

/-- Universal Moufang Scaling Law: `D_k(E_k(m)) = N_{μ₁,μ₂}(k)² • m` for ALL `k, m ∈ 𝕆(μ₁, μ₂)`. -/
theorem moufangDec_moufangEnc_scaling (μ₁ μ₂ : ℝ) (k m : Oct8) :
    moufangDec μ₁ μ₂ k (moufangEnc μ₁ μ₂ k m) = smul (normSq μ₁ μ₂ k ^ 2) m := by
  unfold moufangDec moufangEnc
  rw [flexible_identity μ₁ μ₂ (conj k)]
  rw [mul_conj_cancel_right μ₁ μ₂ (mul μ₁ μ₂ k m) k]
  rw [mul_smul_right, conj_mul_cancel_left]
  ext <;> simp [smul, Quat4.smul] <;> ring

/-- Exact Bijective Roundtrip for unit/para-unit keys `N_{μ₁,μ₂}(k) = ±1`. -/
theorem moufang_symmetric_cipher_bijective (μ₁ μ₂ : ℝ) (k m : Oct8)
    (hk : normSq μ₁ μ₂ k ^ 2 = 1) :
    moufangDec μ₁ μ₂ k (moufangEnc μ₁ μ₂ k m) = m ∧
    normSq μ₁ μ₂ (moufangEnc μ₁ μ₂ k m) = normSq μ₁ μ₂ m := by
  constructor
  · rw [moufangDec_moufangEnc_scaling, hk]
    ext <;> simp [smul, Quat4.smul]
  · unfold moufangEnc
    rw [normSq_mul, normSq_mul]
    linear_combination normSq μ₁ μ₂ m * hk

/-- Dipolar-regularized bilateral Moufang unmasking (`0 NaN` across the split light-cone). -/
noncomputable def moufangDipolarDec (μ₁ μ₂ ε : ℝ) (k c : Oct8) : Oct8 :=
  let kInv := dipolarOctInv μ₁ μ₂ ε k
  mul μ₁ μ₂ (mul μ₁ μ₂ kInv c) kInv

theorem moufangDipolarDec_exact_attenuation (μ₁ μ₂ ε : ℝ) (k m : Oct8) :
    moufangDipolarDec μ₁ μ₂ ε k (moufangEnc μ₁ μ₂ k m) =
      smul ((dipolarOctScale μ₁ μ₂ ε k * normSq μ₁ μ₂ k) ^ 2) m := by
  unfold moufangDipolarDec dipolarOctInv
  dsimp only []
  rw [smul_mul_left, smul_mul_left, mul_smul_right]
  have hdec : mul μ₁ μ₂ (mul μ₁ μ₂ (conj k) (moufangEnc μ₁ μ₂ k m)) (conj k) =
      moufangDec μ₁ μ₂ k (moufangEnc μ₁ μ₂ k m) := rfl
  rw [hdec, moufangDec_moufangEnc_scaling]
  ext <;> dsimp only [smul, Quat4.smul] <;> ring

end DipolarOctonionGeometry
