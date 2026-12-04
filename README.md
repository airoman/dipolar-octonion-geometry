# Dipolar Octonion Geometry (`dipolar-octonion-geometry`)

[![Lean 4 CI](https://github.com/airoman/dipolar-octonion-geometry/actions/workflows/lean_ci.yml/badge.svg)](.github/workflows/lean_ci.yml)
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24741412.svg)](https://doi.org/10.5281/zenodo.24741412)
[![License: Apache-2.0](https://img.shields.io/badge/License-Apache_2.0-blue.svg)](LICENSE)
[![Lean 4](https://img.shields.io/badge/Lean_4-v4.36.0_Mathlib4_(16_Modules,_0_sorry)-success)](#5-formal-verification-in-lean-4-all-16-modules-0-sorry)
[![Shaders](https://img.shields.io/badge/GPU_Shaders-GLSL_%7C_HLSL_%7C_WGSL_%7C_CUDA-00b4d8)](#4-production-gpu-shaders--interactive-browser-labs)
[![Series](https://img.shields.io/badge/Series-Dipolar_Geometry-blueviolet)](#6-dipolar-geometry-series)

### *Parametric 8D Octonionic Phase Algebras $`\mathbb{O}(\mu_1, \mu_2)`$, $`O(8)`$ $`E_8`$ Neural Quantization, Zero-Trig Compact 6DoF Bi-Rotors on $`S^3 \times S^3 \subset S^7`$, Zero-`NaN` 7D Light-Cone Shaders, 64D Tensor-Grid Associator Demos, Moufang Non-Associative Ratchets, and 16D Sedenion Dipolar Shields — Machine-Verified in Lean 4*

**Formal Verification:** Lean 4 v4.36.0 + Mathlib4 (`16` modules, `6,404` Lake jobs, `0 sorry`, strictly `[propext, Classical.choice, Quot.sound]`)  
**Papers:** [English Markdown](papers/OCTONIONIC_PHASE_GEOMETRY.md) · [English PDF](papers/OCTONIONIC_PHASE_GEOMETRY.pdf) · [LaTeX (.tex)](papers/OCTONIONIC_PHASE_GEOMETRY.tex) · [TeXLive Source Bundle (.tar.gz)](papers/octonionic_phase_geometry_source.tar.gz) · [Español Markdown](papers/GEOMETRIA_OCTONIONICA_DIPOLAR_ES.md) · [PDF Español](papers/GEOMETRIA_OCTONIONICA_DIPOLAR_ES.pdf) · [Applications & Industry Baseline Comparison](docs/APPLICATIONS_AND_INDUSTRY_COMPARISON.md)  
**Interactive Browser Labs:** [0. Interactive 1D→16D Onboarding Tour](demo/00_dimensional_ladder_1d_to_16d_onboarding.html) · [1. Oriented Fano Plane & $`S^7 \to S^4`$ Hopf Explorer](demo/01_fano_plane_and_s7_hopf_explorer.html) · [2. 240-Root $`E_8`$ Quantizer & Planetary 6DoF Studio](demo/02_e8_lattice_quantizer_and_6dof_studio.html) · [3. 64D Strategic Associator Board & Moufang Cipher](demo/03_64d_tactical_associator_and_moufang_ratchet.html)

---

## 1. Abstract & overview: 8D octonions in practice

### 1.1 Stepping Up the Dimensional Ladder (1D → 2D → 4D → 8D → 16D)

Every time science and engineering double the dimension of a number system via the **Cayley–Dickson construction**, one familiar algebraic rule is traded away in order to unlock a dramatically richer spatial geometry:

1. **1D Real Numbers $`\mathbb{R}`$:** Give us signed magnitudes on a line, but division $`1/x`$ explodes at $`x = 0`$.
2. **2D Complex Numbers $`\mathbb{C}`$:** Trade away `<` / `>` ordering ($`i^2 = -1`$) to unlock **2D waves, AC phasors, and planar rotations** on the unit circle $`S^1`$.
3. **4D Quaternions & Coquaternions $`\mathbb{H}(\mu)`$:** Trade away commutativity ($`ij = -ji`$) to unlock **gimbal-lock-free 3D rotations, skeletal animation, and relativistic boosts** around the 2D Clifford Torus hinge $`\mathbb{T}^2 \subset S^3`$ (developed in the companion repository [`dipolar-coquaternion-geometry`](https://github.com/airoman/dipolar-coquaternion-geometry)).
4. **8D Octonions $`\mathbb{O}(\mu_1, \mu_2)`$ *(The Core of This Repository)*:** Trade away full associativity—meaning $`(x \cdot y) \cdot z \neq x \cdot (y \cdot z)`$ in general—while **miraculously preserving exact norm multiplicativity** $`N(x \cdot y) = N(x)N(y)`$ and the three **Moufang loop identities**. By Hurwitz's theorem (1898), **8D is the absolute summit of normed division algebras**:
   - It hosts the **only** non-trivial vector cross product beyond 3D (the **7D Cross Product** $`\times_7`$, governed by the exceptional Lie group $`G_2`$).
   - It generates the maximal sphere bundle in topology: the **Octonionic Hopf Fibration** $`S^3 \hookrightarrow S^7 \to S^4`$.
   - Its integer lattice forms the **240-root $`E_8`$ sphere packing** (Viazovska, 2017 Fields Medal)—the densest way to pack information in 8 dimensions.
5. **16D Sedenions $`\mathbb{S}`$ *(Hurwitz's Wall)*:** Doubling one step further to 16D breaks norm multiplicativity itself: non-zero Euclidean vectors multiply to zero (**Moreno zero divisors**, $`U \cdot V = 0`$ with $`\|U\|^2 = \|V\|^2 = 2`$).

<p align="center">
  <img src="figures/fig1_cayley_dickson_dimensional_tower.svg" width="100%" alt="The Cayley-Dickson Dimensional Tower from 1D to 16D and Universal Dipolar Shield"/>
</p>

### 1.2 Why Go Beyond `Vector3`, Euler Angles & Quaternions—and Why Were Octonions Feared Until Now?

In videogames, physics simulation, robotics, and almost all 2D/3D computer graphics, **`Vector3` (`x, y, z`) and 4D Quaternions (`w, x, y, z`) are the universal standard** for spatial representation and rotation—and for very good reasons:
- **3D Euler Angles (`pitch, yaw, roll` over $`360^\circ`$)** are immediately intuitive for human designers and artists, even though they suffer from $`\pm 90^\circ`$ gimbal lock and $`\pm 180^\circ`$ `atan2` wrap snaps.
- **4D Quaternions $`\mathbb{H}`$** eliminate gimbal lock cleanly in just 4 floats (`16 bytes`, fitting in a single SIMD register) with associative composition and smooth interpolation—already feeling abstract enough to many developers compared to intuitive $`360^\circ`$ Euler angles!

Because 3-element vectors and 4-element quaternions handle ordinary 3D rotations so well, **jumping to an 8-element non-associative algebra like Octonions naturally sounds intimidating—and at first glance, not even optimal**: *why pay for 8 floats and lose associativity $`(xy)z \neq x(yz)`$ for problems we already understand with 3 or 4 components?*

The answer is that **8D Octonions are NOT meant to replace `Vector3` or `Quaternion` for simple local 3D rotations**—instead, they unlock **coupled multi-space, quantized, and tactical problems where 3D/4D representations hit hard mathematical or floating-point walls**, while historically three practical roadblocks kept engineers away from 8D:
- **Why 8D Beats 4D on Coupled & High-Dimensional Workloads:** (1) Packing **rotation + planetary-scale translation** together (`6DoF`) in 8 floats on the bounded unit sphere $`S^3 \times S^3 \subset S^7`$ instead of Dual Quaternions whose dual norm explodes quadratically ($`\|q_d\|^2 = \frac{1}{4}\|t\|^2 \approx 2.5\times 10^{15}`$ at `100,000 km`, starving `FP32` mantissa bits); (2) quantizing **8-weight neural/LLM blocks** simultaneously on the optimal **$`E_8`$ lattice** (`-13.98%` lower MSE than scalar rounding at `0 B` lookup table); and (3) capturing **3-ply tactical move-order interference** on `8×8 = 64D` strategic grids (**Manifold Chess**), where associative `3×3` or `4×4` matrices collapse $`(AB)C = A(BC)`$ and erase pins/X-rays, whereas the octonionic **Associator $`[A,B,C]`$** measures move-order torsion directly!
- **The Three Historical Roadblocks Solved Here:** (1) **7D Light-Cone `NaN` Crashes** in split-octonions $`\mathbb{O}(1,-1)`$ where $`N_{1,-1}(a,b) = N_1(a) - N_1(b) = 0`$; (2) **Non-Associative Parenthesization Traps** where $`(xy)y^{-1} \neq x`$ if grouped carelessly; and (3) **Trigonometric & `sqrt` GPU Stalls**.

**The Proposed Unifying Solution:** By combining the two-parameter composition family $`\mathbb{O}(\mu_1, \mu_2)`$ with the branchless **Dipolar Regularizer** $`\mathrm{inv}_\varepsilon(x) = \frac{N(x)}{N(x)^2 + \varepsilon^2}\bar{x}`$, **Moufang loop cancellation**, and rational **Cayley maps** (`0 sin`, `0 cos`, `0 sqrt`), every 8D/16D division and 6DoF update becomes **100% branchless, globally bounded ($`\le \frac{1}{2\varepsilon}`$), and `0 NaN`**—turning a once-"scary" 8D algebra into drop-in SIMD/GPU arithmetic!

### 1.3 Roadmap of the Six Applications Covered in This Repository

To make these mathematical results immediately actionable, we organize the repository around **six concrete engineering and scientific applications**, moving from AI compression and aerospace kinematics to GPU shaders, strategic game manifolds, and cryptography:

<p align="center">
  <img src="figures/fig2_six_applications_architecture.svg" width="100%" alt="Six Practical Applications Unlocked by Parametric 8D Dipolar Octonion Geometry"/>
</p>

| # | Application Area | Classical Bottleneck / Failure Mode | What `dipolar-octonion-geometry` Delivers |
| :-: | :--- | :--- | :--- |
| **1** | **AI & LLM Weight / KV-Cache Quantization ($`E_8`$)** | Scalar `INT4`/`INT8` ($`\mathbb{Z}^8`$, `803 Mvec/s`) is fast in raw ALU but incurs `0.083320` MSE; codebook VQ (`241` to `65,536` entries) requires LUT memory. | **ALU-only `O(8)` Conway–Sloane $`E_8`$ Quantizer** (`oct8_e8_quantize`): **`-13.98%` lower MSE** (`0.071668`) than $`\mathbb{Z}^8`$ at **`16.84 Mvec/s`** (**`5.24×` faster** than 241-codebook search, `0 B` LUT), plus proof that **80% (`192/240`) of $`E_8`$ roots** lie on the split null cone (**Module 11**). |
| **2** | **Compact 6DoF Rigid Pose Encoding** | Standard Dual Quaternions $`q_r + \varepsilon q_d`$ (`||q_r|| = 1`) require `sin`/`cos`/`sqrt` and carry an unbounded dual component $`\Vert q_d\Vert ^2 = \frac{1}{4}\Vert t\Vert ^2`$ preventing uniform $`S^7`$ sphere embedding. | **Compact Zero-Trig Bi-Rotor & Exact $`\mathrm{SE}(3)`$ Group Homomorphism on $`S^3 \times S^3 \subset S^7`$** (`oct8_encode_6dof`, `composeCompact6DoF`): packs & composes poses with exact unit norm $`N_{1,1} \equiv 1`$ at **`201.40 Mpose/s`** (**`2.47×` faster** than trig+`sqrt` Dual Quaternions; `< 9e-8` `FP32` round-trip rel. error for $`\|t\| \le 10L`$, **Modules 9, 10, 15**). |
| **3** | **Zero-`NaN` GPU Shaders & Relativistic Optics** | Naïve split-octonion inversion $`\bar{x}/N_{1,-1}(x)`$ produces `2.5M / 10M` `NaN`/`Inf` pixel fireflies along the 7D null cone $`N_1(a)=N_1(b)`$. | **Branchless Dipolar Inverse** (`dipolar_oct8_inv` in GLSL/HLSL/WGSL/CUDA): **`0 / 10,000,000` `NaN`** at **`884.64 Minv/s`**, with exact non-associative Moufang right cancellation $`(xy)\mathrm{inv}_\varepsilon(y) + r_\varepsilon(y)x = x`$ (**Modules 6, 8**). |
| **4** | **7D Cross Product ($`G_2`$) & $`S^7 \to S^4`$ Gauge Physics** | Separate codepaths for Euclidean $`S^7`$ instanton bundles, Galilean contractions, and ultrahyperbolic $`\mathrm{O}(4,4)`$ twistor geometry. | **Parametric 7D Cross Product & $`S^7 \to S^4`$ Hopf Map** obeying universal Lagrange identity, right-$`S^3`$ non-abelian gauge invariance, and 6th-order Stumpff geodesic conservation (**Modules 5, 7, 15**). |
| **5** | **64D (`8×8`) Tensor-Grid Associator Demo (`Board64`)** | Associative linear operators satisfy $`(AB)C = A(BC)`$, collapsing 3-step parenthesization order on $`8\times 8`$ state grids. | **Illustrative 64D Octonionic State Grid (`Board64 := Fin 8 → Oct8`)**: unit rank operators preserve 64D norm sum $`\sum N(B_r)`$, while the **Associator $`[A,B,C]`$** measures 3-step parenthesization torsion (**Modules 4, 12**; algebraic state demo, not game-theoretic search). |
| **6** | **Illustrative Moufang State Ratchet & 16D Sedenion Shield** | Associative multi-step multipliers collapse ($`K_2(K_1 m) = (K_2 K_1)m`$); 16D sedenions hit Euclidean zero divisors. | **Algebraic Bilateral Moufang Ratchet Demo** $`E_k(m) = (km)k`$ demonstrates non-associative round non-collapse ($`e_4(e_2 e_1) \neq (e_4 e_2)e_1`$) with exact algebraic inverse $`D_k(c) = (\bar{k}c)\bar{k} = N(k)^2 m`$ (no IND-CPA cryptographic claim), plus **16D Sedenion Dipolar Shield** across Moreno zero divisors (**Modules 13, 14**). |

> [!NOTE]
> **Classical Foundations vs. Novel Contributions Certified Here:**
> - **Classical Foundations:** Builds upon Hurwitz's composition theorem (1898), Zorn's split-octonions (1931), Moufang's loop identities (1935), Hopf's $`S^7 \to S^4`$ fibration (1935), Coxeter's integral octavians (1946), Moreno's 16D zero divisors (1998), Conway & Sloane's $`E_8`$ coset decoding (1999), and Viazovska's 8D sphere-packing theorem (2017).
> - **Novel Contributions Certified Here:** (1) Machine-checked unification of the two-parameter composition family $`\mathbb{O}(\mu_1, \mu_2)`$ with the **6D Clifford Hinge theorem** $`S^3(1/\sqrt{2})\times S^3(1/\sqrt{2}) = S^7 \cap \{N_{1,-1}=0\}`$; (2) discovery and exhaustive Lean 4 proof of the **`24 + 192 + 24 = 240` $`E_8`$ Split Light-Cone Stratification** (showing 80% of $`E_8`$ minimal roots inhabit the split null cone); (3) **non-associative Dipolar Moufang right cancellation** and **16D sedenion dipolar regularization**; (4) **compact zero-trig planetary 6DoF bi-rotors**, **64D strategic associator polarization**, and **bilateral Moufang loop ciphers**; and (5) a 16-module Lean 4 (`0 sorry`) proof archive paired with GLSL/HLSL/WGSL/CUDA headers and 10M-element C++17 benchmarks.

---

## 2. Full-Width Annotated HD Visual Walkthrough (100% Reproducible via Python + FFmpeg)

Each widescreen animation (`960×440`) below is rendered directly from the verified mathematical equations via [`scripts/generate_animations.py`](scripts/generate_animations.py) so you can inspect every phenomenon in detail across the full width of the screen.

### 2.1 Oriented Fano Plane $`\mathrm{PG}(2,2)`$, Non-Associative Torsion & The $`S^7 \to S^4`$ Clifford Hinge
* **Left Panel (Oriented Fano Plane):** Cycles between **collinear triads** such as $`(e_1, e_2, e_3)`$ lying on one of the 7 associative Fano lines—where $`(e_1 e_2)e_3 = e_1(e_2 e_3) = -1`$ and the associator vanishes ($`[e_1,e_2,e_3] = 0`$, emerald)—and **off-line triads** such as $`(e_1, e_2, e_4)`$, where changing parentheses flips sign and generates pure-imaginary **Associator Torsion** $`[e_1, e_2, e_4] = +2e_7 \neq 0`$ (magenta/gold, certified in **Module 4**).
* **Right Panel (Parametric $`S^3 \hookrightarrow S^7 \to S^4`$ Hopf Bundle):** Sweeps the secondary phase angle $`\vartheta: 0^\circ \to 90^\circ \to 180^\circ`$ ($`\mu_2 = \cos\vartheta \in [+1, -1]`$). As the ambient geometry deforms continuously from Euclidean $`S^7`$ (cyan) through Galilean semi-octonions (violet) to Split-Octonions $`\mathrm{O}(4,4)`$ (coral), the bright gold **6D Clifford Hinge $`S^3(1/\sqrt{2}) \times S^3(1/\sqrt{2})`$** remains the invariant backbone obeying $`N_{1,\cos\vartheta}(x) = \cos^2(\vartheta/2)`$ (**Modules 6 & 7**).

<p align="center">
  <img src="figures/animations/01_fano_plane_and_s7_hopf_hinge.gif" width="100%" alt="Oriented Fano Plane PG(2,2) and Parametric S7 to S4 Hopf Hinge Full-Width Animation"/>
</p>

---

### 2.2 The 240-Root $`E_8`$ Lattice: 80% Split Light-Cone Stratification & `O(8)` AI Vector Quantizer
* **Left Panel (Differential $`O(4)_+ \times O(4)_-`$ Split-Isometry Flow of All 240 $`E_8`$ Roots):** Displays all 240 minimal roots of $`\Lambda_{E_8} = D_8 \cup (D_8 + \frac{1}{2}\mathbf{1}_8)`$ under a genuine 8D $`\mathrm{SO}(4)_+ \times \mathrm{SO}(4)_-`$ split-isometry preserving $`N_{1,-1}(a,b) = N_1(a) - N_1(b)`$ identically: the **24 gold roots ($`N_{1,-1}=+2`$)** rotate counter-clockwise, the **24 pink roots ($`N_{1,-1}=-2`$)** counter-rotate clockwise, and the **192 cyan light-cone roots (`80%`, $`N_{1,-1}=0`$)** weave between both dual 24-cell shells in differential shear (certified by kernel `decide` in **Module 11**).
* **Right Panel (LLM / Neural Weight Quantization — Scalar $`\mathbb{Z}^8`$ vs. Optimal $`E_8`$):** Streams 8-weight neural blocks (cyan) quantized simultaneously by independent scalar rounding $`\mathbb{Z}^8`$ (red, `803.26 Mvec/s`) vs. our **table-free `O(8)` Conway–Sloane $`E_8`$ Quantizer** (emerald). At equal unit covolume ($`\det = 1`$), $`E_8`$ achieves **`-13.98%` lower quantization MSE** (`0.07167` vs. `0.08332`) at **`16.84 Mvec/s`** (**`5.24×` faster** than 241-codebook search).

<p align="center">
  <img src="figures/animations/02_e8_240_lightcone_and_ai_quantizer.gif" width="100%" alt="240-Root E8 Coxeter Plane Light-Cone Shells and Conway-Sloane O(8) AI Vector Quantizer"/>
</p>

---

### 2.3 Planetary & Aerospace 6DoF Kinematics: Eliminating Dual-Quaternion Norm Explosion
* **Left Panel (Slow-Paced Orbital Rigid Pose from `1 m` to `100,000 km`):** Sweeps gradually from local scales (`< 4 km`, where both methods are stable) up to planetary orbit (`100,000 km`, with persistent trajectory trails and a final hold). Once $`\|q_d\|^2 = \frac{1}{4}\|t\|^2`$ grows unboundedly while $`\|q_r\|^2 = 1`$, standard Dual Quaternions require trigonometric/square-root updates, whereas our **Compact Octonion Bi-Rotor** $`\Psi = \frac{1}{\sqrt{2}}(\mathcal{C}_3(g), \mathcal{C}_3(t/2L)) \in S^3 \times S^3 \subset S^7`$ stays locked on a smooth unit-sphere orbit with **zero `sin`/`cos`/`sqrt` calls** and `< 9e-8` `FP32` round-trip error throughout $`\|t\| \le 10L`$ (emerald trail, **Module 10**).
* **Right Panel (Live State Norm $`\log_{10}(\|\text{pose}\|^2)`$ Oscilloscope):** Shows the Dual-Quaternion dual norm growing quadratically past $`10^{11}`$ (red curve) while the compact $`S^3 \times S^3 \subset S^7`$ bi-rotor remains ruler-flat at $`N_{1,1}(\Psi) = 1.000000`$ (`N_{1,-1} = 0`) at **`201.40 Mpose/s`** (**`2.47×` faster** than proper unit-$`q_r`$ trigonometric Dual Quaternions).

<p align="center">
  <img src="figures/animations/03_planetary_6dof_birotor_vs_dual_quat.gif" width="100%" alt="Planetary 6DoF Rigid Pose Kinematics Dual Quaternion Blow-Up vs Compact Octonion Bi-Rotor"/>
</p>

---

### 2.4 GPU Shader Stress Test: Crossing the 7D Split-Octonion Light-Cone with `0 NaN`
* **Left Panel (Naïve Cayley–Dickson Division $`\bar{x}/N_{1,-1}(x)`$):** Sweeps a 2D slice across the split-octonion field where $`N_1(a) = N_1(b)`$ along the diagonal light-cone cross. Classical division erupts into flashing magenta/white **`NaN`/`Inf` pixel fireflies** (`2,500,000 / 10,000,000` failures in the C++17 stress benchmark), corrupting downstream GPU warps and buffers.
* **Right Panel (Branchless Dipolar Regularizer $`\mathrm{inv}_\varepsilon(x) = \frac{N(x)}{N(x)^2+\varepsilon^2}\bar{x}`$):** Renders the exact same slice smoothly with **zero `if` branches** and **`0 / 10,000,000` `NaN`s** at **`884.64 Minv/s`**, strictly bounded by $`|\text{scale}| \le \frac{1}{2\varepsilon}`$ and obeying exact non-associative Moufang right cancellation $`(xy)\mathrm{inv}_\varepsilon(y) + r_\varepsilon(y)x = x`$ (**Module 8**).

<p align="center">
  <img src="figures/animations/04_split_octonion_lightcone_zero_nan_shader.gif" width="100%" alt="GPU Shader Stress Test on 7D Split-Octonion Light-Cone Naive Fireflies vs Zero-NaN Dipolar Inverse"/>
</p>

---

### 2.5 64D (`8×8`) Strategic Tensor Manifolds, 3-Ply Pin Torsion & Non-Associative Moufang Cipher
* **Left Panel (`8×8 = 64D` Strategic Tensor Board):** Models an 8-rank × 8D octonionic strategic manifold (`Board64 := Fin 8 → Oct8`). Applying unit octonionic rank operators preserves total 64D board energy $`\sum_{r=0}^7 N(B_r) = 8.000000`$ identically, while 3-ply tactical alignments (pins, X-rays, and discovered attacks, overlaid in gold/pink) generate measurable non-associative **Associator Torsion** $`\|[A,B,C]\|^2 = 2N(A)N(B)N(C) - 2\langle (AB)C, A(BC)\rangle`$ (**Module 12**).
* **Right Panel (Bilateral Moufang Loop Cipher & 16D Sedenion Shield):** Demonstrates 2-round symmetric encryption $`c = (k \cdot m) \cdot k`$ (blue plaintext → pink ciphertext → emerald exact decrypted plaintext, `err = 0.00e+00`). Because $`e_4(e_2 e_1) \neq (e_4 e_2)e_1`$, multi-round keys **cannot collapse into a single octonion multiplier** (**Module 13**), and at the bottom, explicit 16D Euclidean **Moreno Zero Divisors** $`(e_1+e_{10})(e_4-e_{15}) = 0`$ are safely absorbed with `0 NaN` by our 16D Dipolar Regularizer (**Module 14**).

<p align="center">
  <img src="figures/animations/05_64d_strategic_board_and_moufang_cipher.gif" width="100%" alt="64D Strategic Tensor Board Pin Torsion, Bilateral Moufang Cipher, and 16D Sedenion Dipolar Shield"/>
</p>

---

## 3. Core Mathematical Unification & 10M-Element C++17 Benchmarks

Over the 4D phase-modulated quaternion algebra $`\mathbb{H}(\mu_1)`$, Cayley–Dickson doubling with secondary phase modulus $`\mu_2 \in \mathbb{R}`$ defines $`x = (a, b) \in \mathbb{O}(\mu_1, \mu_2)`$:

$$(a, b) *_{\mu_1,\mu_2} (c, d) = \bigl(a \cdot_{\mu_1} c - \mu_2 (\bar{d} \cdot_{\mu_1} b),\;\; d \cdot_{\mu_1} a + b \cdot_{\mu_1} \bar{c}\bigr), \qquad N_{\mu_1,\mu_2}(a, b) = N_{\mu_1}(a) + \mu_2 N_{\mu_1}(b).$$

| Workload ($`N = 10,000,000`$, Ryzen 7 7700X 1-Core, GCC 15.2 `-O3 -march=native`, 9-Trial Median) | Method | Time (s) | Throughput | Key Quality / Safety Metric |
| :--- | :--- | ---: | ---: | :--- |
| **8D Lattice Quantization** | Fast Scalar $`\mathbb{Z}^8`$ (`nearbyintf`, $`\det = 1`$) | `0.0124` | `803.26 Mvec/s` | MSE = `0.083320` (Fastest raw ALU, baseline $`1/12`$) |
| **8D Lattice Quantization** | 241-Root Brute Codebook | `3.1127` | `3.21 Mvec/s` | Single shell LUT |
| **8D Lattice Quantization** | **Conway–Sloane `O(8)` $`E_8`$** | **`0.5939`** | **`16.84 Mvec/s`** | **MSE = `0.071668` (`-13.98%` vs. $`\mathbb{Z}^8`$, `5.24×` vs. LUT)** |
| **6DoF Pose (`|t| <= 1,000 km`, `L = 1,000 km`)** | Proper Trig+Sqrt Dual Quat (`||qr||=1`) | `0.1227` | `81.51 Mpose/s` | $`\max\vert\Vert q_r\Vert^2-1\vert = 3.58\times 10^{-7}`$ (unbounded $`q_d`$) |
| **6DoF Pose (`|t| <= 1,000 km`, `L = 1,000 km`)** | **Zero-Trig $`S^3\times S^3 \subset S^7`$** | **`0.0497`** | **`201.40 Mpose/s`** | **$`\max\vert N_{S^7}-1\vert = 3.58\times 10^{-7}`$ (`2.47×` faster; `< 9e-8` FP32 rel. err for $`\|t\|\le 2L`$)** |
| **Split Null-Cone Inversion** | Naïve $`\bar{x} / N_{1,-1}(x)`$ | — | — | `2,500,000 / 10,000,000` `NaN`/`Inf` |
| **Split Null-Cone Inversion (CPU 1T)** | **Dipolar $`\mathrm{inv}_\varepsilon(x)`$** | **`0.0113`** | **`884.64 Minv/s`** | **`0 / 10,000,000` `NaN`/`Inf` (Bounded)** |
| **GPU Vulkan (`RTX` dGPU `1.074G` / `Radeon` iGPU `67.1M`*): Light-Cone Inv** | **Dipolar $`\mathrm{inv}_\varepsilon(x)`$** | **`0.001617`** | **`664 Ginv/s`** (dGPU) | **SIMT parity (`1.00×–1.13×` dGPU / `0.96×` iGPU) vs. simple `CSEL` `if` ($`C^\infty`$ smooth) · `3.04×–3.23×` dGPU / `2.24×–2.59×` iGPU vs. SFU guard (`0.87×` `0%` iGPU)** |
| **GPU Vulkan (`RTX` `16.78M` / `Radeon` `1.05M`* vecs): `E₈` Quant.** | **Conway–Sloane `O(8)` $`E_8`$** | **`0.001348`** | **`12.45 Gvec/s`** (dGPU) | **`11.95×` (`RTX` dGPU, `[11.83–12.04×]`, `Min 11.71×`) & `21.30×` (`Radeon` iGPU, `1.31 Gvec/s`*) vs. 240-Root Shell (`0 NaN`)** |
| **GPU Vulkan (`RTX` dGPU `1.074G` / `Radeon` iGPU `67.1M`*): 6DoF** | **Zero-Trig $`S^3\times S^3 \subset S^7`$** | **`0.003620`** | **`296.63 Gpose/s`** (dGPU) | **`1.45×` (`RTX` dGPU, `[1.39–1.57×]`) & `1.41×` (`Radeon` iGPU, `7.26 Gpose/s`*) vs. Trig+`sqrt` Dual Quat** |

*\*Per-device GPU scale: discrete `RTX 5060 Ti` dGPU runs `16.78M×64` (`16.78M` `E8` vecs); integrated `AMD Radeon` RDNA2 iGPU runs `4.19M×16` (`1.05M` `E8` vecs) to avoid WDDM 2s TDR. Speedup ratios are exact within-device A/B comparisons; raw `Gvec/s` and `Gpose/s` are not comparable across dGPU vs. iGPU.*

> **Finite-Precision Stereographic Conditioning Note (`FP32` vs. Exact $`\mathbb{R}`$):** Over exact $`\mathbb{R}`$ (Lean 4 Module 10), Cayley stereographic recovery $`\hat{t} = \frac{2L}{1+q_{t,w}}\mathbf{q}_{t,xyz}`$ is exact at all scales. In IEEE-754 `FP32`, the condition number $`\kappa = 1 + \frac{\|t\|^2}{4L^2}`$ keeps round-trip relative error `< 9e-8` (`6.25 cm` at `1,000 km` for $`L = 1,000\text{ km}`$) across the well-conditioned regime $`\|t\| \le 10 L`$, whereas pushing $`\|t\| \gg L`$ without re-anchoring $`L`$ (e.g., $`10^9\text{ m}`$ with fixed $`L = 10^6\text{ m}`$) drives $`q_{t,w} \to -1`$ (`1.62e-3` `FP32` rel. error vs. `4.10e-12` in `FP64`; full audit table printed by `bench_octonion_e8_6dof.cpp`).

---

## 4. Production GPU Shaders & Interactive Browser Labs

| Asset | Backend / Stack | Ready-to-Use Capabilities |
| :--- | :--- | :--- |
| [`dipolar_octonion.glsl`](shaders/dipolar_octonion.glsl) | **GLSL 450** (Vulkan / OpenGL / Godot) | `oct8_mul`, `oct8_cross7`, `dipolar_oct8_inv`, `oct8_e8_quantize`, `oct8_encode_6dof`, `oct8_moufang_enc` |
| [`dipolar_octonion.hlsl`](shaders/dipolar_octonion.hlsl) | **HLSL SM 6.x** (DirectX 12 / Unreal 5 / Unity) | Drop-in `Oct8` algebra, `O(8)` $`E_8`$ quantizer, planetary 6DoF bi-rotor & Moufang cipher |
| [`dipolar_octonion.wgsl`](shaders/dipolar_octonion.wgsl) | **WGSL** (WebGPU / Dawn / wgpu) | Compute & vertex kernels for zero-`NaN` octonion flows and $`E_8`$ buffer compression |
| [`dipolar_octonion.cuh`](shaders/dipolar_octonion.cuh) | **CUDA / C++17** | Header-only `__host__ __device__` `Oct8f` SIMD-aligned (`alignas(32)`) library |
| [`00_dimensional_ladder_1d_to_16d_onboarding.html`](demo/00_dimensional_ladder_1d_to_16d_onboarding.html) | **HTML5 Onboarding Tour** (0 deps) | Step-by-step interactive visual guide across `1D → 2D → 4D → 8D → 16D` |
| [`01_fano_plane_and_s7_hopf_explorer.html`](demo/01_fano_plane_and_s7_hopf_explorer.html) | **HTML5 Interactive Lab** (0 deps) | Clickable $`\mathrm{PG}(2,2)`$ Fano triads + live $`(\mu_1,\mu_2)`$ $`S^7 \to S^4`$ Hopf bundle |
| [`02_e8_lattice_quantizer_and_6dof_studio.html`](demo/02_e8_lattice_quantizer_and_6dof_studio.html) | **HTML5 Interactive Lab** (0 deps) | 240-root $`E_8`$ shell filter + live 5,000-vector $`E_8`$ vs $`\mathbb{Z}^8`$ trial + planetary 6DoF |
| [`03_64d_tactical_associator_and_moufang_ratchet.html`](demo/03_64d_tactical_associator_and_moufang_ratchet.html) | **HTML5 Interactive Lab** (0 deps) | Live `8×8 = 64D` strategic board pin injection + multi-round Moufang cipher stress test |
| [`bench_octonion_e8_6dof.cpp`](benchmarks/bench_octonion_e8_6dof.cpp) | **C++17 Benchmark Suite** | 10M-element empirical validation of $`E_8`$ MSE/speedup, 6DoF drift & null-cone safety |

---

## 5. Formal Verification in Lean 4 (All 16 Modules, `0 sorry`)

| # | Module (`lean_project/DipolarOctonionGeometry/`) | Core Machine-Verified Theorems |
| :-: | :--- | :--- |
| **1** | `ParametricOctonionAlgebra.lean` | Universal Degen–Zorn 8-square norm law `normSq_mul` across $`\mathbb{O}(\mu_1,\mu_2)`$ |
| **2** | `FanoPlaneOrientedTriads.lean` | Parametric basis squares & all 7 oriented associative lines of $`\mathrm{PG}(2,2)`$ |
| **3** | `MoufangIdentitiesAndAlternativity.lean` | Left/right alternativity, flexibility, all 3 Moufang laws & conjugate cancellation |
| **4** | `AssociatorTorsionAndTacticalCurvature.lean` | $`\mathrm{Re}([x,y,z])=0`$, complete skew-symmetry & torsion witness $`[e_1,e_2,e_4]=+2e_7`$ |
| **5** | `SevenDimensionalCrossProductAndG2.lean` | 7D pure-imaginary closure, orthogonality & parametric Lagrange norm identity |
| **6** | `HigherCliffordS3xS3HingeOnS7.lean` | Half-angle 6D Clifford Hinge $`S^3\times S^3 \subset S^7`$ & $`S^3`$-steered split idempotents |
| **7** | `OctonionicHopfFibrationS7ToS4.lean` | $`S^7 \to S^4`$ 5-coordinate quadratic Hopf law & non-abelian right-$`S^3`$ gauge invariance |
| **8** | `DipolarOctonionLightConeRegularizer.lean` | Global bound $`\le 1/(2\varepsilon)`$, Tikhonov unity & non-associative Moufang right cancellation |
| **9** | `CayleyMapS7AndNewtonPolish8D.lean` | Unconditional rational zero-trig $`\mathcal{C}_7 : \mathbb{R}^7 \to S^7`$ & quadratic $`S^7`$ Newton polish |
| **10** | `Coupled6DoFRotorKinematicsS3xS3.lean` | Planetary zero-drift 6DoF bi-rotor on $`S^3\times S^3 \subset S^7`$, exact stereographic decode & **exact `SE(3)` semidirect group homomorphism** |
| **11** | `E8CayleyIntegerLattice240Roots.lean` | Exhaustive 240 $`E_8`$ roots (`Nodup`) & **`24 + 192 + 24` split light-cone stratification** |
| **12** | `SixtyFourDimTensorBoardAndStrategicAssociator.lean` | 64D rank-operator energy isometry & 3-ply tactical associator polarization law |
| **13** | `NonAssociativeMoufangLoopCryptoRatchet.lean` | Multi-round non-collapse witness & bilateral Moufang cipher bijection / dipolar ratchet |
| **14** | `Sedenion16DZeroDivisorsAndDipolarResolution.lean` | Explicit Euclidean 16D Moreno zero divisors $`U\cdot V = 0`$ & bounded 16D dipolar shield |
| **15** | `OctonionStumpffGeodesicIntegrator.lean` | Exact Cayley $`S^7`$ geodesic step & 6th-order Stumpff norm conservation across $`(\mu_1,\mu_2)`$ |
| **16** | `OctonionGeometrySynthesis.lean` | Master 10-pillar unification theorem & `#print axioms` verification (`0 sorry`) |

```bash
# 1. Verify all 16 Lean 4 modules (6,404 Lake jobs, 0 sorry)
cd lean_project && lake build && cd ..

# 2. Run zero-dependency Python verifier, regenerate SVGs, figures & 5 full-width HD animations
python scripts/verify_dipolar_octonion_geometry.py
python scripts/generate_octonion_visuals.py
python scripts/generate_paper_pdf_figures.py
python scripts/generate_animations.py

# 3. Compile & run 10M-element C++17 benchmark + audit preprint tarball
g++ -O3 -march=native -std=c++17 benchmarks/bench_octonion_e8_6dof.cpp -o bench_octonion && ./bench_octonion
python scripts/package_and_verify_preprint.py
```

---

## 6. Core Geometric, Kinematic & GPU Series (`0 sorry` in Lean 4)

- **[`dipolar-geometry`](https://github.com/airoman/dipolar-geometry)** *(Umbrella Monograph, Focused 3D/6DoF Kinematics Paper & Kernels)* — Inductive $`2^k`$-D Cayley–Dickson tower, variational uniqueness & $`k=2\to 3\to 4`$ phase-transition classification, universal $`2^{k+1}`$-D Clifford Hinges, IEEE-754 precision rules, and CPU/Vulkan GPU benchmarks (**10 Lean 4 modules**; hardware benchmark protocol in [`BENCHMARK_PROTOCOL.md`](https://github.com/airoman/dipolar-geometry/blob/main/docs/BENCHMARK_PROTOCOL.md) and focused kinematics paper [`ZERO_TRIG_3D_6DOF_DIPOLAR_KINEMATICS.pdf`](https://github.com/airoman/dipolar-geometry/blob/main/papers/ZERO_TRIG_3D_6DOF_DIPOLAR_KINEMATICS.pdf)).
- **[`dipolar-coquaternion-geometry`](https://github.com/airoman/dipolar-coquaternion-geometry)** — 4D Phase-Modulated Coquaternions $`\mathbb{H}(\mu)`$, Zero-Trig 3D IK (`1.31×` CPU) & Skeletal Skinning (`1.33×` CPU; `1.82×` `RTX` at `305.7 Gblend/s` / `1.98×` `Radeon` Vulkan GPU, `16` Lean 4 modules).
- **[`dipolar-gpu-shaders`](https://github.com/airoman/dipolar-gpu-shaders)** — Branchless GLSL / HLSL / WGSL / CUDA / Unity Compute primitives, WebGL2 playground, and cross-vendor `RTX 5060 Ti` + `AMD Radeon` Vulkan `1.4` compute benchmark ([raw 25-trial CSV](https://github.com/airoman/dipolar-gpu-shaders/blob/main/benchmarks/results/vulkan_25trials_multi_gpu.csv)).
- **[`dipolar-singularity-resolution`](https://github.com/airoman/dipolar-singularity-resolution)** (DOI [`10.5281/zenodo.24639842`](https://doi.org/10.5281/zenodo.24639842)) — Classical Algebraic & Analytic Indeterminacies (`16` Lean 4 modules).

<details>
<summary><b>Standalone Pure-Mathematics Formalization Appendices in Lean 4</b></summary>

- [`dipolar-past-future-algebra`](https://github.com/airoman/dipolar-past-future-algebra) (DOI [`10.5281/zenodo.24639811`](https://doi.org/10.5281/zenodo.24639811), `11` modules) · [`riemann-dipolar-geometry`](https://github.com/airoman/riemann-dipolar-geometry) (DOI [`10.5281/zenodo.24556170`](https://doi.org/10.5281/zenodo.24556170), `42` modules) · [`double-slit-phase-geometry`](https://github.com/airoman/double-slit-phase-geometry) (DOI [`10.5281/zenodo.24639898`](https://doi.org/10.5281/zenodo.24639898), `9` Hilbert/phase modules).
</details>
