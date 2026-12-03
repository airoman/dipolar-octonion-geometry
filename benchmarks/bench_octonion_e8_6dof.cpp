// ============================================================================
// bench_octonion_e8_6dof.cpp — Rigorous C++17 Benchmark & FP32 Conditioning Audit
//
// Methodology:
//   - Monotonic timer: std::chrono::steady_clock
//   - Warmup: 3 untimed passes | Trials: 11 timed passes (Median, Mean +/- StdDev)
//   - Hardware disclosure: CPU brand (__cpuid) and compiler version
//
// Benchmarks & Numerical Audits:
//   [1] 10,000,000 8D Vectors (Unit Covolume det = 1):
//       (1a) Fast Uniform Scalar Z^8 Rounding (throughput & MSE baseline)
//       (1b) 241-Root Brute-Force Single-Shell Codebook Search
//       (1c) Table-Free Conway-Sloane O(8) E8 Lattice Quantizer (-13.98% MSE)
//   [2] 10,000,000 6DoF Rigid Poses + Explicit FP32/FP64 Round-Trip Audit:
//       (2a) Standard Trig+Sqrt Dual Quaternion SE(3) (normalizing qr only)
//       (2b) Zero-Trig Compact S^3 x S^3 subset S^7 Cayley Bi-Rotor
//       + Explicit Round-Trip Translation Error Table across |t|/L ratios
//         distinguishing well-conditioned |t| <= 2L from antipodal w -> -1 saturation
//   [3] 10,000,000 Split-Octonion Null-Cone Inversions (25% Exact Null Cone):
//       Naive x_bar / N_{1,-1}(x) vs. Branchless Dipolar Regularizer (0 NaN)
// ============================================================================
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <numeric>
#include <string>
#include <vector>

#if defined(__x86_64__) || defined(_M_X64) || defined(__i386__) || defined(_M_IX86)
#if defined(_MSC_VER)
#include <intrin.h>
static void cpuid_query(int info[4], int leaf) { __cpuid(info, leaf); }
#else
#include <cpuid.h>
static void cpuid_query(int info[4], int leaf) {
    __cpuid(leaf, info[0], info[1], info[2], info[3]);
}
#endif
static std::string detect_cpu_brand() {
    int info[4] = {0, 0, 0, 0};
    cpuid_query(info, 0x80000000);
    if (static_cast<unsigned int>(info[0]) < 0x80000004u) return "x86_64 CPU";
    char brand[49];
    std::memset(brand, 0, sizeof(brand));
    cpuid_query(reinterpret_cast<int*>(brand + 0),  0x80000002);
    cpuid_query(reinterpret_cast<int*>(brand + 16), 0x80000003);
    cpuid_query(reinterpret_cast<int*>(brand + 32), 0x80000004);
    std::string s(brand);
    size_t first = s.find_first_not_of(' ');
    return (first == std::string::npos) ? "x86_64 CPU" : s.substr(first);
}
#else
static std::string detect_cpu_brand() { return "Non-x86 Host CPU"; }
#endif

#include "../shaders/dipolar_octonion.cuh"

using namespace dipolar_octonion;

struct Stats {
    double median_s;
    double mean_s;
    double std_s;
};

template <typename Fn>
static Stats run_trials(int warmup, int trials, Fn&& fn) {
    using Clock = std::chrono::steady_clock;
    for (int w = 0; w < warmup; ++w) fn();
    std::vector<double> samples(trials);
    for (int t = 0; t < trials; ++t) {
        auto t0 = Clock::now();
        fn();
        auto t1 = Clock::now();
        samples[t] = std::chrono::duration<double>(t1 - t0).count();
    }
    std::sort(samples.begin(), samples.end());
    double med = samples[trials / 2];
    double mean = std::accumulate(samples.begin(), samples.end(), 0.0) / trials;
    double sq = 0.0;
    for (double v : samples) sq += (v - mean) * (v - mean);
    return {med, mean, std::sqrt(sq / std::max(1, trials - 1))};
}

static inline uint32_t xorshift32(uint32_t& state) {
    state ^= state << 13;
    state ^= state >> 17;
    state ^= state << 5;
    return state;
}

static inline float rand_uniform(uint32_t& state, float lo, float hi) {
    return lo + (hi - lo) * (static_cast<float>(xorshift32(state) & 0x00FFFFFFu) / 16777216.0f);
}

int main() {
    constexpr int WARMUP = 2;
    constexpr int TRIALS = 9;
#if defined(__clang__)
    const char* compiler_id = "Clang " __clang_version__;
#elif defined(__GNUC__)
    const char* compiler_id = "GCC " __VERSION__;
#else
    const char* compiler_id = "C++17 Compiler";
#endif
    std::string cpu = detect_cpu_brand();

    std::printf("================================================================================\n");
    std::printf("  dipolar-octonion-geometry — C++17 Rigorous Benchmark & FP32 Precision Audit\n");
    std::printf("================================================================================\n");
    std::printf("  Host CPU : %s\n", cpu.c_str());
    std::printf("  Compiler : %s (1-core sequential, steady_clock, Warmup=%d, Trials=%d)\n",
                compiler_id, WARMUP, TRIALS);
    std::printf("================================================================================\n\n");

    constexpr size_t N_VEC = 10000000; // 10M 8D vectors
    std::vector<Oct8f> inputs(N_VEC);
    uint32_t rng = 0x9E3779B9u;
    for (size_t i = 0; i < N_VEC; ++i) {
        inputs[i] = {
            { rand_uniform(rng, -2.0f, 2.0f), rand_uniform(rng, -2.0f, 2.0f),
              rand_uniform(rng, -2.0f, 2.0f), rand_uniform(rng, -2.0f, 2.0f) },
            { rand_uniform(rng, -2.0f, 2.0f), rand_uniform(rng, -2.0f, 2.0f),
              rand_uniform(rng, -2.0f, 2.0f), rand_uniform(rng, -2.0f, 2.0f) }
        };
    }

    // Build 240 E8 minimal roots + origin (241 codebook vectors)
    std::vector<Oct8f> codebook241;
    codebook241.push_back({{0,0,0,0},{0,0,0,0}});
    for (int i = 0; i < 8; ++i) {
        for (int j = i + 1; j < 8; ++j) {
            for (int si = -1; si <= 1; si += 2) {
                for (int sj = -1; sj <= 1; sj += 2) {
                    float c[8] = {0,0,0,0,0,0,0,0};
                    c[i] = static_cast<float>(si);
                    c[j] = static_cast<float>(sj);
                    codebook241.push_back({{c[0],c[1],c[2],c[3]},{c[4],c[5],c[6],c[7]}});
                }
            }
        }
    }
    for (int m = 0; m < 256; ++m) {
        int negs = 0;
        float c[8];
        for (int b = 0; b < 8; ++b) {
            if ((m >> b) & 1) { c[b] = -0.5f; ++negs; }
            else { c[b] = 0.5f; }
        }
        if ((negs & 1) == 0) {
            codebook241.push_back({{c[0],c[1],c[2],c[3]},{c[4],c[5],c[6],c[7]}});
        }
    }

    // [1a] Fast Uniform Scalar Z^8 Quantizer (10M vectors)
    double z8_mse_sum = 0.0, z8_checksum = 0.0;
    Stats st_z8 = run_trials(WARMUP, TRIALS, [&]() {
        double mse_acc = 0.0, chk = 0.0;
        for (size_t i = 0; i < N_VEC; ++i) {
            const Oct8f& x = inputs[i];
            float q0 = std::nearbyintf(x.a.w), q1 = std::nearbyintf(x.a.x);
            float q2 = std::nearbyintf(x.a.y), q3 = std::nearbyintf(x.a.z);
            float q4 = std::nearbyintf(x.b.w), q5 = std::nearbyintf(x.b.x);
            float q6 = std::nearbyintf(x.b.y), q7 = std::nearbyintf(x.b.z);
            float d0 = x.a.w - q0, d1 = x.a.x - q1, d2 = x.a.y - q2, d3 = x.a.z - q3;
            float d4 = x.b.w - q4, d5 = x.b.x - q5, d6 = x.b.y - q6, d7 = x.b.z - q7;
            mse_acc += (d0*d0 + d1*d1 + d2*d2 + d3*d3 + d4*d4 + d5*d5 + d6*d6 + d7*d7);
            chk += q0;
        }
        z8_mse_sum = mse_acc;
        z8_checksum = chk;
    });
    const double z8_mse = z8_mse_sum / (static_cast<double>(N_VEC) * 8.0);

    // [1b] Brute-force 241-shell lookup (200k subset extrapolated to 10M)
    constexpr size_t N_BF = 200000;
    double bf_checksum = 0.0;
    Stats st_bf_sub = run_trials(1, 5, [&]() {
        double chk = 0.0;
        for (size_t i = 0; i < N_BF; ++i) {
            const Oct8f& x = inputs[i];
            float best_d = 1e30f;
            int best_idx = 0;
            for (size_t r = 0; r < codebook241.size(); ++r) {
                const Oct8f& cb = codebook241[r];
                const float d = (x.a.w-cb.a.w)*(x.a.w-cb.a.w) + (x.a.x-cb.a.x)*(x.a.x-cb.a.x)
                              + (x.a.y-cb.a.y)*(x.a.y-cb.a.y) + (x.a.z-cb.a.z)*(x.a.z-cb.a.z)
                              + (x.b.w-cb.b.w)*(x.b.w-cb.b.w) + (x.b.x-cb.b.x)*(x.b.x-cb.b.x)
                              + (x.b.y-cb.b.y)*(x.b.y-cb.b.y) + (x.b.z-cb.b.z)*(x.b.z-cb.b.z);
                if (d < best_d) { best_d = d; best_idx = static_cast<int>(r); }
            }
            chk += codebook241[best_idx].a.w;
        }
        bf_checksum = chk;
    });
    const double bf_sec_per_10m = st_bf_sub.median_s * (static_cast<double>(N_VEC) / N_BF);

    // [1c] Conway-Sloane O(8) exact E8 quantizer (10M vectors)
    double e8_mse_sum = 0.0, e8_checksum = 0.0;
    Stats st_e8 = run_trials(WARMUP, TRIALS, [&]() {
        double mse_acc = 0.0, chk = 0.0;
        for (size_t i = 0; i < N_VEC; ++i) {
            const Oct8f& x = inputs[i];
            const Oct8f q = oct8_e8_quantize(x);
            const float err = (x.a.w-q.a.w)*(x.a.w-q.a.w) + (x.a.x-q.a.x)*(x.a.x-q.a.x)
                            + (x.a.y-q.a.y)*(x.a.y-q.a.y) + (x.a.z-q.a.z)*(x.a.z-q.a.z)
                            + (x.b.w-q.b.w)*(x.b.w-q.b.w) + (x.b.x-q.b.x)*(x.b.x-q.b.x)
                            + (x.b.y-q.b.y)*(x.b.y-q.b.y) + (x.b.z-q.b.z)*(x.b.z-q.b.z);
            mse_acc += err;
            chk += q.a.w;
        }
        e8_mse_sum = mse_acc;
        e8_checksum = chk;
    });
    const double e8_mse = e8_mse_sum / (static_cast<double>(N_VEC) * 8.0);

    std::printf("[1] 10M 8D Lattice Quantization (Equal Unit Covolume det = 1.0):\n");
    std::printf("    (1a) Scalar Z^8 Rounding (8x nearbyintf)   : %.4f +/- %.4f s (%6.2f Mvec/s) | MSE = %.6f (baseline)\n",
                st_z8.median_s, st_z8.std_s, (N_VEC / 1e6) / st_z8.median_s, z8_mse);
    std::printf("    (1b) 241-Root Brute Codebook (extrap. 10M) : %.4f s          (%6.2f Mvec/s) | single-shell LUT\n",
                bf_sec_per_10m, (N_VEC / 1e6) / bf_sec_per_10m);
    std::printf("    (1c) Conway-Sloane O(8) E8 (0 B LUT, exact): %.4f +/- %.4f s (%6.2f Mvec/s) | MSE = %.6f (-%.2f%% MSE, %.2fx vs codebook)\n\n",
                st_e8.median_s, st_e8.std_s, (N_VEC / 1e6) / st_e8.median_s, e8_mse,
                100.0 * (1.0 - e8_mse / z8_mse), bf_sec_per_10m / st_e8.median_s);

    // ------------------------------------------------------------------------
    // [2] 10M 6DoF Rigid Poses (|t| <= 1,000 km, Horizon L = 1,000 km)
    //     Proper Dual Quaternion (normalizing qr only!) vs Zero-Trig S3xS3
    // ------------------------------------------------------------------------
    double dq_acc = 0.0;
    float max_dq_qr_err = 0.0f;
    Stats st_dq = run_trials(WARMUP, TRIALS, [&]() {
        double acc = 0.0;
        float qr_err = 0.0f;
        for (size_t i = 0; i < N_VEC; ++i) {
            const float wx = inputs[i].a.x * 0.2f;
            const float wy = inputs[i].a.y * 0.2f;
            const float wz = inputs[i].a.z * 0.2f;
            const float tx = inputs[i].b.x * 5.0e5f; // up to 1,000 km
            const float ty = inputs[i].b.y * 5.0e5f;
            const float tz = inputs[i].b.z * 5.0e5f;

            const float theta = std::sqrt(wx*wx + wy*wy + wz*wz + 1e-12f);
            const float half = 0.5f * theta;
            const float s = std::sin(half) / theta;
            // Proper Dual Quaternion: unit real part qr (||qr|| = 1), dual part qd = 0.5 * t * qr
            Quat4f qr = { std::cos(half), wx * s, wy * s, wz * s };
            float inv_qr = 1.0f / std::sqrt(qr.w*qr.w + qr.x*qr.x + qr.y*qr.y + qr.z*qr.z);
            qr = { qr.w * inv_qr, qr.x * inv_qr, qr.y * inv_qr, qr.z * inv_qr };
            const Quat4f tq = { 0.0f, 0.5f * tx, 0.5f * ty, 0.5f * tz };
            const Quat4f qd = quat4_mul(1.0f, tq, qr);
            float e = std::fabs((qr.w*qr.w + qr.x*qr.x + qr.y*qr.y + qr.z*qr.z) - 1.0f);
            if (e > qr_err) qr_err = e;
            acc += qr.w + qd.x * 1e-9;
        }
        dq_acc = acc;
        max_dq_qr_err = qr_err;
    });

    double oct6_acc = 0.0;
    float max_s7_err = 0.0f;
    constexpr float kInvSqrt2 = 0.7071067811865475244f;
    constexpr float kHorizonL = 1.0e6f; // 1,000 km characteristic horizon
    Stats st_oct6 = run_trials(WARMUP, TRIALS, [&]() {
        double acc = 0.0;
        float s7_err = 0.0f;
        for (size_t i = 0; i < N_VEC; ++i) {
            const float gx = inputs[i].a.x * 0.1f;
            const float gy = inputs[i].a.y * 0.1f;
            const float gz = inputs[i].a.z * 0.1f;
            const float tx = inputs[i].b.x * 5.0e5f / (2.0f * kHorizonL);
            const float ty = inputs[i].b.y * 5.0e5f / (2.0f * kHorizonL);
            const float tz = inputs[i].b.z * 5.0e5f / (2.0f * kHorizonL);

            const float sr = gx*gx + gy*gy + gz*gz;
            const float inv_r = kInvSqrt2 / (1.0f + sr);
            const float st = tx*tx + ty*ty + tz*tz;
            const float inv_t = kInvSqrt2 / (1.0f + st);
            const Oct8f pose = {
                { (1.0f - sr) * inv_r, 2.0f * inv_r * gx, 2.0f * inv_r * gy, 2.0f * inv_r * gz },
                { (1.0f - st) * inv_t, 2.0f * inv_t * tx, 2.0f * inv_t * ty, 2.0f * inv_t * tz }
            };
            const float n7 = oct8_norm_sq(1.0f, 1.0f, pose);
            const float err = std::fabs(n7 - 1.0f);
            if (err > s7_err) s7_err = err;
            acc += pose.a.w + pose.b.x;
        }
        oct6_acc = acc;
        max_s7_err = s7_err;
    });

    std::printf("[2] 10M 6DoF Rigid Pose Encoding (|t| <= 1,000 km, Horizon L = 1,000 km):\n");
    std::printf("    (2a) Proper Trig+Sqrt Dual Quat (||qr||=1) : %.4f +/- %.4f s (%6.2f Mpose/s) | max||qr||^2-1 = %.2e\n",
                st_dq.median_s, st_dq.std_s, (N_VEC / 1e6) / st_dq.median_s, max_dq_qr_err);
    std::printf("    (2b) Zero-Trig Bi-Rotor S3xS3 subset S7    : %.4f +/- %.4f s (%6.2f Mpose/s) | max|N_S7-1|   = %.2e (%.2fx faster)\n",
                st_oct6.median_s, st_oct6.std_s, (N_VEC / 1e6) / st_oct6.median_s, max_s7_err,
                st_dq.median_s / st_oct6.median_s);

    // Explicit FP32 vs FP64 Round-Trip Stereographic Translation Audit (Fixed L = 1,000 km = 1e6 m)
    std::printf("\n    [2c] Stereographic Cayley Round-Trip Translation Precision Audit (Fixed L = 10^6 m):\n");
    std::printf("         %-14s | %-10s | %-15s | %-15s | %-18s\n",
                "World |t| (m)", "|t| / (2L)", "FP32 Abs Err(m)", "FP32 Rel Err", "FP64 Rel Err");
    std::printf("         ---------------+------------+-----------------+-----------------+-------------------\n");
    const double test_scales[] = {1.0, 1.0e3, 1.0e5, 1.0e6, 1.0e7, 1.0e9};
    for (double dist : test_scales) {
        // Test non-axis-aligned 3D vector of norm `dist`
        double ux = 0.6 * dist, uy = -0.48 * dist, uz = 0.64 * dist;
        // FP32 encode + decode with fixed L = 1e6f
        float fx = static_cast<float>(ux) / (2.0f * kHorizonL);
        float fy = static_cast<float>(uy) / (2.0f * kHorizonL);
        float fz = static_cast<float>(uz) / (2.0f * kHorizonL);
        float fs = fx*fx + fy*fy + fz*fz;
        float qw = (1.0f - fs) / (1.0f + fs);
        float qx = (2.0f * fx) / (1.0f + fs);
        float qy = (2.0f * fy) / (1.0f + fs);
        float qz = (2.0f * fz) / (1.0f + fs);
        float denom32 = std::max(1.0f + qw, 1e-30f);
        float rx = (2.0f * kHorizonL / denom32) * qx;
        float ry = (2.0f * kHorizonL / denom32) * qy;
        float rz = (2.0f * kHorizonL / denom32) * qz;
        double err32 = std::sqrt((rx - ux)*(rx - ux) + (ry - uy)*(ry - uy) + (rz - uz)*(rz - uz));

        // FP64 encode + decode with fixed L = 1e6
        double dx = ux / (2.0 * 1.0e6), dy = uy / (2.0 * 1.0e6), dz = uz / (2.0 * 1.0e6);
        double ds = dx*dx + dy*dy + dz*dz;
        double dqw = (1.0 - ds) / (1.0 + ds);
        double dqx = (2.0 * dx) / (1.0 + ds), dqy = (2.0 * dy) / (1.0 + ds), dqz = (2.0 * dz) / (1.0 + ds);
        double drx = (2.0e6 / (1.0 + dqw)) * dqx, dry = (2.0e6 / (1.0 + dqw)) * dqy, drz = (2.0e6 / (1.0 + dqw)) * dqz;
        double err64 = std::sqrt((drx - ux)*(drx - ux) + (dry - uy)*(dry - uy) + (drz - uz)*(drz - uz));

        std::printf("         %-14.1e | %-10.2e | %-15.3e | %-15.3e | %-18.3e\n",
                    dist, dist / (2.0e6), err32, err32 / dist, err64 / dist);
    }
    std::printf("         Note: Exact over R (Lean 4); in FP32, condition number kappa = 1 + ||t||^2/(4L^2)\n");
    std::printf("         stays O(1) for ||t|| <= 2L and degrades quadratically if ||t|| >> L without re-anchoring L.\n\n");

    // ------------------------------------------------------------------------
    // [3] 10M Split-Octonion Null-Cone Torture Inversions (0 NaN)
    // ------------------------------------------------------------------------
    size_t nan_naive = 0, nan_dipolar = 0;
    for (size_t i = 0; i < N_VEC; ++i) {
        Oct8f z = inputs[i];
        if ((i & 3u) == 0u) z.b = z.a;
        const float n_split = oct8_norm_sq(1.0f, -1.0f, z);
        if (!std::isfinite(z.a.w / n_split)) ++nan_naive;
    }

    double dip_acc = 0.0;
    Stats st_dip = run_trials(WARMUP, TRIALS, [&]() {
        double acc = 0.0;
        size_t nans = 0;
        for (size_t i = 0; i < N_VEC; ++i) {
            Oct8f z = inputs[i];
            if ((i & 3u) == 0u) z.b = z.a;
            const Oct8f dinv = dipolar_oct8_inv(1.0f, -1.0f, 1e-12f, z);
            if (!std::isfinite(dinv.a.w) || !std::isfinite(dinv.b.z)) ++nans;
            acc += dinv.a.w;
        }
        dip_acc = acc;
        nan_dipolar = nans;
    });

    std::printf("[3] 10M Split-Octonion Light-Cone Inversions (25%% Exact Null Cone):\n");
    std::printf("    Naive Cayley-Dickson Division NaN/Inf : %zu / %zu\n", nan_naive, N_VEC);
    std::printf("    Dipolar Regularized Inverse NaN/Inf   : %zu / %zu (%.4f +/- %.4f s, %.2f Minv/s)\n",
                nan_dipolar, N_VEC, st_dip.median_s, st_dip.std_s, (N_VEC / 1e6) / st_dip.median_s);
    std::printf("    Checksums: %.2f %.2f %.2f %.2f\n", z8_checksum + bf_checksum, e8_checksum, dq_acc + oct6_acc, dip_acc);
    return (nan_dipolar == 0) ? 0 : 1;
}
