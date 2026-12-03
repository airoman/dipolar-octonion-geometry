#!/usr/bin/env python3
"""
Generates 2 full-width architectural & pedagogical SVG diagrams in `figures/`
for `README.md` onboarding:
  1. figures/fig1_cayley_dickson_dimensional_tower.svg
  2. figures/fig2_six_applications_architecture.svg
"""
from __future__ import annotations
import os

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FIG_DIR = os.path.join(BASE, "figures")
os.makedirs(FIG_DIR, exist_ok=True)

SVG1 = """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1040 370" width="1040" height="370">
  <defs>
    <linearGradient id="bg1" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#070d1b"/>
      <stop offset="100%" stop-color="#0f172a"/>
    </linearGradient>
  </defs>
  <rect width="1040" height="370" rx="14" fill="url(#bg1)" stroke="#1e293b" stroke-width="2"/>
  <text x="520" y="34" font-family="system-ui, Segoe UI, Arial, sans-serif" font-size="17" font-weight="bold" fill="#38bdf8" text-anchor="middle">
    The Cayley–Dickson Dimensional Tower (1D → 16D), Clifford Hinges &amp; Universal Dipolar Shield
  </text>
  <text x="520" y="55" font-family="system-ui, Segoe UI, Arial, sans-serif" font-size="12" fill="#94a3b8" text-anchor="middle">
    Each doubling trades one classical algebraic axiom to unlock higher-dimensional geometry — culminating at 8D Octonions (Hurwitz's Wall)
  </text>

  <!-- 5 Dimensional Cards -->
  <!-- 1D R -->
  <rect x="24" y="76" width="182" height="205" rx="10" fill="#0b1324" stroke="#334155" stroke-width="1.5"/>
  <text x="115" y="102" font-family="system-ui, sans-serif" font-size="14" font-weight="bold" fill="#cbd5e1" text-anchor="middle">1D Reals ℝ</text>
  <text x="115" y="122" font-family="system-ui, sans-serif" font-size="11" fill="#64748b" text-anchor="middle">Ordered, Commutative,</text>
  <text x="115" y="137" font-family="system-ui, sans-serif" font-size="11" fill="#64748b" text-anchor="middle">Associative Division</text>
  <line x1="40" y1="150" x2="190" y2="150" stroke="#1e293b"/>
  <text x="115" y="172" font-family="system-ui, sans-serif" font-size="11" fill="#e2e8f0" text-anchor="middle">Sphere: S⁰ = {−1, +1}</text>
  <text x="115" y="194" font-family="system-ui, sans-serif" font-size="11" fill="#f87171" text-anchor="middle">Singularity: 1/x at x = 0</text>
  <text x="115" y="218" font-family="system-ui, sans-serif" font-size="11" font-weight="bold" fill="#34d399" text-anchor="middle">Dipolar: x / (x² + ε²)</text>
  <text x="115" y="258" font-family="system-ui, sans-serif" font-size="10.5" fill="#94a3b8" text-anchor="middle">Scalar Magnitude &amp; Time</text>

  <!-- 2D C -->
  <rect x="226" y="76" width="182" height="205" rx="10" fill="#0b1324" stroke="#0284c7" stroke-width="1.5"/>
  <text x="317" y="102" font-family="system-ui, sans-serif" font-size="14" font-weight="bold" fill="#38bdf8" text-anchor="middle">2D Complex ℂ(μ)</text>
  <text x="317" y="122" font-family="system-ui, sans-serif" font-size="11" fill="#fbbf24" text-anchor="middle">Loses: Total Ordering</text>
  <text x="317" y="137" font-family="system-ui, sans-serif" font-size="11" fill="#94a3b8" text-anchor="middle">Commutative + Associative</text>
  <line x1="242" y1="150" x2="392" y2="150" stroke="#1e293b"/>
  <text x="317" y="172" font-family="system-ui, sans-serif" font-size="11" fill="#e2e8f0" text-anchor="middle">Sphere: S¹ (2D Phase)</text>
  <text x="317" y="194" font-family="system-ui, sans-serif" font-size="11" fill="#f87171" text-anchor="middle">Split Null: u² − v² = 0</text>
  <text x="317" y="218" font-family="system-ui, sans-serif" font-size="11" font-weight="bold" fill="#34d399" text-anchor="middle">Hopf: S⁰ ↪ S¹ → S¹</text>
  <text x="317" y="258" font-family="system-ui, sans-serif" font-size="10.5" fill="#94a3b8" text-anchor="middle">Waves, AC Phasors, U(1)</text>

  <!-- 4D H(mu) -->
  <rect x="428" y="76" width="184" height="205" rx="10" fill="#0b1324" stroke="#6366f1" stroke-width="1.5"/>
  <text x="520" y="102" font-family="system-ui, sans-serif" font-size="14" font-weight="bold" fill="#818cf8" text-anchor="middle">4D Quaternions ℍ(μ)</text>
  <text x="520" y="122" font-family="system-ui, sans-serif" font-size="11" fill="#fbbf24" text-anchor="middle">Loses: Commutativity</text>
  <text x="520" y="137" font-family="system-ui, sans-serif" font-size="11" fill="#94a3b8" text-anchor="middle">Still Associative: (pq)r=p(qr)</text>
  <line x1="444" y1="150" x2="596" y2="150" stroke="#1e293b"/>
  <text x="520" y="172" font-family="system-ui, sans-serif" font-size="11" fill="#e2e8f0" text-anchor="middle">Hinge: 𝕋² = S¹×S¹ ⊂ S³</text>
  <text x="520" y="194" font-family="system-ui, sans-serif" font-size="11" fill="#f87171" text-anchor="middle">3D Cone: w²+x² = y²+z²</text>
  <text x="520" y="218" font-family="system-ui, sans-serif" font-size="11" font-weight="bold" fill="#34d399" text-anchor="middle">Hopf: S¹ ↪ S³ → S²</text>
  <text x="520" y="258" font-family="system-ui, sans-serif" font-size="10.5" fill="#94a3b8" text-anchor="middle">3D IK, Skinning, Lorentz</text>

  <!-- 8D O(mu1,mu2) HIGHLIGHTED -->
  <rect x="632" y="70" width="192" height="217" rx="11" fill="#0f1f38" stroke="#22d3ee" stroke-width="2.6"/>
  <text x="728" y="96" font-family="system-ui, sans-serif" font-size="14.5" font-weight="bold" fill="#22d3ee" text-anchor="middle">8D Octonions 𝕆(μ₁,μ₂)</text>
  <text x="728" y="116" font-family="system-ui, sans-serif" font-size="11" fill="#fbbf24" text-anchor="middle">Loses: Associativity</text>
  <text x="728" y="132" font-family="system-ui, sans-serif" font-size="11" font-weight="bold" fill="#34d399" text-anchor="middle">Keeps: Moufang &amp; N(xy)=N(x)N(y)</text>
  <line x1="648" y1="145" x2="808" y2="145" stroke="#334155"/>
  <text x="728" y="166" font-family="system-ui, sans-serif" font-size="11" font-weight="bold" fill="#fbbf24" text-anchor="middle">6D Hinge: S³×S³ ⊂ S⁷</text>
  <text x="728" y="187" font-family="system-ui, sans-serif" font-size="11" fill="#e2e8f0" text-anchor="middle">7D Cross ×₇ (G₂) + E₈ (240)</text>
  <text x="728" y="208" font-family="system-ui, sans-serif" font-size="11" font-weight="bold" fill="#38bdf8" text-anchor="middle">Max Hopf: S³ ↪ S⁷ → S⁴</text>
  <text x="728" y="232" font-family="system-ui, sans-serif" font-size="11" fill="#f472b6" text-anchor="middle">192/240 E₈ on Null Cone!</text>
  <text x="728" y="264" font-family="system-ui, sans-serif" font-size="10.5" font-weight="bold" fill="#22d3ee" text-anchor="middle">THIS REPOSITORY (CORE)</text>

  <!-- 16D S -->
  <rect x="844" y="76" width="172" height="205" rx="10" fill="#171126" stroke="#f472b6" stroke-width="1.6"/>
  <text x="930" y="102" font-family="system-ui, sans-serif" font-size="14" font-weight="bold" fill="#f472b6" text-anchor="middle">16D Sedenions 𝕊</text>
  <text x="930" y="122" font-family="system-ui, sans-serif" font-size="11" fill="#ef4444" text-anchor="middle">Loses: Norm Composition!</text>
  <text x="930" y="137" font-family="system-ui, sans-serif" font-size="11" fill="#f87171" text-anchor="middle">U·V = 0 (‖U‖²=‖V‖²=2)</text>
  <line x1="858" y1="150" x2="1002" y2="150" stroke="#334155"/>
  <text x="930" y="172" font-family="system-ui, sans-serif" font-size="11" fill="#fbbf24" text-anchor="middle">Hurwitz's Wall Reached</text>
  <text x="930" y="194" font-family="system-ui, sans-serif" font-size="11" fill="#e2e8f0" text-anchor="middle">Still Keeps: z·z̄ = N₁₆(z)·1</text>
  <text x="930" y="218" font-family="system-ui, sans-serif" font-size="11" font-weight="bold" fill="#34d399" text-anchor="middle">Dipolar Shield: 0 NaN!</text>
  <text x="930" y="258" font-family="system-ui, sans-serif" font-size="10.5" fill="#94a3b8" text-anchor="middle">Module 14 Boundary Proof</text>

  <!-- Bottom Unifying Banner -->
  <rect x="24" y="302" width="992" height="50" rx="8" fill="#091526" stroke="#0284c7" stroke-width="1.2"/>
  <text x="520" y="324" font-family="system-ui, sans-serif" font-size="12.5" font-weight="bold" fill="#34d399" text-anchor="middle">
    Universal Dipolar Regularizer Across Every Dimension:   inv_ε(x) = [ N(x) / (N(x)² + ε²) ] · x̄     (|scale| ≤ 1/(2ε), 0 NaN)
  </text>
  <text x="520" y="343" font-family="system-ui, sans-serif" font-size="11.5" fill="#cbd5e1" text-anchor="middle">
    Exact Non-Associative Moufang Right Cancellation in 8D:   (x * y) * inv_ε(y) + [ ε² / (N(y)² + ε²) ] · x = x   (Verified in Lean 4, 0 sorry)
  </text>
</svg>
"""

SVG2 = """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1040 390" width="1040" height="390">
  <rect width="1040" height="390" rx="14" fill="#080e1d" stroke="#1e293b" stroke-width="2"/>
  <text x="520" y="34" font-family="system-ui, Segoe UI, Arial, sans-serif" font-size="17" font-weight="bold" fill="#fbbf24" text-anchor="middle">
    Six Practical Applications Unlocked by Parametric 8D Dipolar Octonion Geometry
  </text>
  <text x="520" y="54" font-family="system-ui, Segoe UI, Arial, sans-serif" font-size="12" fill="#94a3b8" text-anchor="middle">
    From LLM weight compression and orbital mechanics to GPU shaders, strategic AI boards, and non-associative cryptography
  </text>

  <!-- Row 1: 3 Cards -->
  <rect x="24" y="72" width="316" height="142" rx="10" fill="#0d172c" stroke="#22d3ee" stroke-width="1.6"/>
  <text x="40" y="96" font-family="system-ui, sans-serif" font-size="13.5" font-weight="bold" fill="#22d3ee">1. AI &amp; LLM Weight Quantization (E₈)</text>
  <text x="40" y="118" font-family="system-ui, sans-serif" font-size="11.5" fill="#cbd5e1">• Densest 8D packing (Viazovska, 240 roots)</text>
  <text x="40" y="138" font-family="system-ui, sans-serif" font-size="11.5" fill="#cbd5e1">• Branchless O(8) Conway–Sloane coset parity</text>
  <text x="40" y="158" font-family="system-ui, sans-serif" font-size="11.5" font-weight="bold" fill="#34d399">• −13.98% lower MSE than scalar ℤ⁸ (INT4)</text>
  <text x="40" y="178" font-family="system-ui, sans-serif" font-size="11.5" font-weight="bold" fill="#fbbf24">• 16.84 Mvec/s (5.24× faster than codebook)</text>
  <text x="40" y="198" font-family="system-ui, sans-serif" font-size="10.5" fill="#94a3b8">Lean Module 11 · Shaders: oct8_e8_quantize</text>

  <rect x="362" y="72" width="316" height="142" rx="10" fill="#0d172c" stroke="#34d399" stroke-width="1.6"/>
  <text x="378" y="96" font-family="system-ui, sans-serif" font-size="13.5" font-weight="bold" fill="#34d399">2. Planetary 6DoF Rigid Simulation</text>
  <text x="378" y="118" font-family="system-ui, sans-serif" font-size="11.5" fill="#cbd5e1">• Dual Quat dual norm: ‖q_d‖² = ¼‖t‖² ~ 2.5×10¹¹</text>
  <text x="378" y="138" font-family="system-ui, sans-serif" font-size="11.5" fill="#cbd5e1">• Compact Bi-Rotor on S³×S³ ⊂ S⁷ (N_{1,1} ≡ 1)</text>
  <text x="378" y="158" font-family="system-ui, sans-serif" font-size="11.5" font-weight="bold" fill="#34d399">• Zero trig, zero sqrt, &lt; 9e-8 FP32 err (‖t‖ ≤ 10L)</text>
  <text x="378" y="178" font-family="system-ui, sans-serif" font-size="11.5" font-weight="bold" fill="#fbbf24">• 201.40 Mpose/s (2.47× faster than Dual Quat)</text>
  <text x="378" y="198" font-family="system-ui, sans-serif" font-size="10.5" fill="#94a3b8">Lean Modules 9, 10, 15 · Shaders: oct8_encode_6dof</text>

  <rect x="700" y="72" width="316" height="142" rx="10" fill="#0d172c" stroke="#f472b6" stroke-width="1.6"/>
  <text x="716" y="96" font-family="system-ui, sans-serif" font-size="13.5" font-weight="bold" fill="#f472b6">3. Zero-NaN Light-Cone GPU Shaders</text>
  <text x="716" y="118" font-family="system-ui, sans-serif" font-size="11.5" fill="#cbd5e1">• Split-octonion O(4,4) has 7D null cone N=0</text>
  <text x="716" y="138" font-family="system-ui, sans-serif" font-size="11.5" fill="#cbd5e1">• 192 of 240 E₈ roots sit directly on N_{1,-1}=0</text>
  <text x="716" y="158" font-family="system-ui, sans-serif" font-size="11.5" font-weight="bold" fill="#34d399">• 0 / 10,000,000 NaN vs 2.5M naive failures</text>
  <text x="716" y="178" font-family="system-ui, sans-serif" font-size="11.5" font-weight="bold" fill="#fbbf24">• 884.64 Minv/s across GLSL/HLSL/WGSL/CUDA</text>
  <text x="716" y="198" font-family="system-ui, sans-serif" font-size="10.5" fill="#94a3b8">Lean Modules 6, 8 · Shaders: dipolar_oct8_inv</text>

  <!-- Row 2: 3 Cards -->
  <rect x="24" y="230" width="316" height="142" rx="10" fill="#0d172c" stroke="#38bdf8" stroke-width="1.6"/>
  <text x="40" y="254" font-family="system-ui, sans-serif" font-size="13.5" font-weight="bold" fill="#38bdf8">4. 7D Cross Product (G₂) &amp; S⁷→S⁴ Hopf</text>
  <text x="40" y="276" font-family="system-ui, sans-serif" font-size="11.5" fill="#cbd5e1">• Cross products exist ONLY in dim 0, 1, 3, 7</text>
  <text x="40" y="296" font-family="system-ui, sans-serif" font-size="11.5" fill="#cbd5e1">• Exact Lagrange law in all signatures (μ₁, μ₂)</text>
  <text x="40" y="316" font-family="system-ui, sans-serif" font-size="11.5" font-weight="bold" fill="#34d399">• Right-S³ Yang–Mills instanton gauge invariance</text>
  <text x="40" y="336" font-family="system-ui, sans-serif" font-size="11.5" font-weight="bold" fill="#fbbf24">• 6th-order Stumpff geodesic norm preservation</text>
  <text x="40" y="356" font-family="system-ui, sans-serif" font-size="10.5" fill="#94a3b8">Lean Modules 5, 7, 15 · Shaders: oct8_cross7</text>

  <rect x="362" y="230" width="316" height="142" rx="10" fill="#0d172c" stroke="#a78bfa" stroke-width="1.6"/>
  <text x="378" y="254" font-family="system-ui, sans-serif" font-size="13.5" font-weight="bold" fill="#a78bfa">5. 64D (8×8) Strategic Game Manifolds</text>
  <text x="378" y="276" font-family="system-ui, sans-serif" font-size="11.5" fill="#cbd5e1">• 8 ranks × 8D octonions = 64D board tensor</text>
  <text x="378" y="296" font-family="system-ui, sans-serif" font-size="11.5" fill="#cbd5e1">• Unit rank plies preserve exact 64D board energy</text>
  <text x="378" y="316" font-family="system-ui, sans-serif" font-size="11.5" font-weight="bold" fill="#34d399">• Associator [A,B,C] measures 3-ply pin/X-ray</text>
  <text x="378" y="336" font-family="system-ui, sans-serif" font-size="11.5" font-weight="bold" fill="#fbbf24">• Exact move-order polarization law certified</text>
  <text x="378" y="356" font-family="system-ui, sans-serif" font-size="10.5" fill="#94a3b8">Lean Modules 4, 12 · Demo Lab 03</text>

  <rect x="700" y="230" width="316" height="142" rx="10" fill="#0d172c" stroke="#fbbf24" stroke-width="1.6"/>
  <text x="716" y="254" font-family="system-ui, sans-serif" font-size="13.5" font-weight="bold" fill="#fbbf24">6. Moufang Cryptography &amp; 16D Shield</text>
  <text x="716" y="276" font-family="system-ui, sans-serif" font-size="11.5" fill="#cbd5e1">• Associative rounds collapse: k₂(k₁m)=(k₂k₁)m</text>
  <text x="716" y="296" font-family="system-ui, sans-serif" font-size="11.5" fill="#cbd5e1">• Octonions block linear multi-round key collapse</text>
  <text x="716" y="316" font-family="system-ui, sans-serif" font-size="11.5" font-weight="bold" fill="#34d399">• Exact bilateral wrap: D_k((k*m)*k) = N(k)² m</text>
  <text x="716" y="336" font-family="system-ui, sans-serif" font-size="11.5" font-weight="bold" fill="#fbbf24">• 16D Sedenion Moreno zero-divisor protection</text>
  <text x="716" y="356" font-family="system-ui, sans-serif" font-size="10.5" fill="#94a3b8">Lean Modules 13, 14 · Shaders: oct8_moufang_enc</text>
</svg>
"""

with open(os.path.join(FIG_DIR, "fig1_cayley_dickson_dimensional_tower.svg"), "w", encoding="utf-8") as f:
    f.write(SVG1)
with open(os.path.join(FIG_DIR, "fig2_six_applications_architecture.svg"), "w", encoding="utf-8") as f:
    f.write(SVG2)
print("Generated fig1_cayley_dickson_dimensional_tower.svg & fig2_six_applications_architecture.svg")
