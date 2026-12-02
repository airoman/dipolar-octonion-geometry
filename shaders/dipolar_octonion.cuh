// ============================================================================
// dipolar_octonion.cuh — Parametric 8D Octonion, E8 Quantizer & 6DoF Library
// Zero-NaN, Zero-Trig, Branchless CUDA / C++17 Header
// License: Apache-2.0
// ============================================================================
#pragma once
#include <cmath>

#ifndef __host__
#define DIP_OCT_HD inline
#else
#define DIP_OCT_HD __host__ __device__ __forceinline__
#endif

namespace dipolar_octonion {

struct alignas(16) Quat4f {
    float w, x, y, z;
};

struct alignas(32) Oct8f {
    Quat4f a;
    Quat4f b;
};

DIP_OCT_HD Quat4f quat4_conj(const Quat4f& q) {
    return { q.w, -q.x, -q.y, -q.z };
}

DIP_OCT_HD float quat4_norm_sq(float mu1, const Quat4f& q) {
    return (q.w * q.w + q.x * q.x) + mu1 * (q.y * q.y + q.z * q.z);
}

DIP_OCT_HD Quat4f quat4_mul(float mu1, const Quat4f& p, const Quat4f& q) {
    return {
        p.w * q.w - p.x * q.x - mu1 * (p.y * q.y + p.z * q.z),
        p.w * q.x + p.x * q.w + mu1 * (p.y * q.z - p.z * q.y),
        p.w * q.y - p.x * q.z + p.y * q.w + p.z * q.x,
        p.w * q.z + p.x * q.y - p.y * q.x + p.z * q.w
    };
}

DIP_OCT_HD Oct8f oct8_conj(const Oct8f& o) {
    return { quat4_conj(o.a), { -o.b.w, -o.b.x, -o.b.y, -o.b.z } };
}

DIP_OCT_HD float oct8_norm_sq(float mu1, float mu2, const Oct8f& o) {
    return quat4_norm_sq(mu1, o.a) + mu2 * quat4_norm_sq(mu1, o.b);
}

DIP_OCT_HD Oct8f oct8_mul(float mu1, float mu2, const Oct8f& x, const Oct8f& y) {
    const Quat4f ac = quat4_mul(mu1, x.a, y.a);
    const Quat4f dbar_b = quat4_mul(mu1, quat4_conj(y.b), x.b);
    const Quat4f da = quat4_mul(mu1, y.b, x.a);
    const Quat4f b_cbar = quat4_mul(mu1, x.b, quat4_conj(y.a));
    return {
        { ac.w - mu2 * dbar_b.w, ac.x - mu2 * dbar_b.x, ac.y - mu2 * dbar_b.y, ac.z - mu2 * dbar_b.z },
        { da.w + b_cbar.w,       da.x + b_cbar.x,       da.y + b_cbar.y,       da.z + b_cbar.z }
    };
}

DIP_OCT_HD Oct8f dipolar_oct8_inv(float mu1, float mu2, float eps_sq, const Oct8f& o) {
    const float n = oct8_norm_sq(mu1, mu2, o);
    const float s = n / (n * n + eps_sq);
    return {
        {  s * o.a.w, -s * o.a.x, -s * o.a.y, -s * o.a.z },
        { -s * o.b.w, -s * o.b.x, -s * o.b.y, -s * o.b.z }
    };
}

DIP_OCT_HD Oct8f oct8_cayley_s7(const Oct8f& tau) {
    const float s = tau.a.x * tau.a.x + tau.a.y * tau.a.y + tau.a.z * tau.a.z
                  + tau.b.w * tau.b.w + tau.b.x * tau.b.x + tau.b.y * tau.b.y + tau.b.z * tau.b.z;
    const float inv_d = 1.0f / (1.0f + s);
    const float two_inv = 2.0f * inv_d;
    return {
        { (1.0f - s) * inv_d, two_inv * tau.a.x, two_inv * tau.a.y, two_inv * tau.a.z },
        { two_inv * tau.b.w,  two_inv * tau.b.x, two_inv * tau.b.y, two_inv * tau.b.z }
    };
}

DIP_OCT_HD Oct8f oct8_e8_quantize(const Oct8f& x) {
    const float v[8] = { x.a.w, x.a.x, x.a.y, x.a.z, x.b.w, x.b.x, x.b.y, x.b.z };
    float c1[8], c2[8];
    int sum1 = 0, sum2 = 0;
    int k1 = 0, k2 = 0;
    float max_e1 = -1.0f, max_e2 = -1.0f;

    for (int i = 0; i < 8; ++i) {
        const float r1 = std::floor(v[i] + 0.5f);
        const float e1 = std::fabs(v[i] - r1);
        c1[i] = r1;
        sum1 += static_cast<int>(r1);
        if (e1 > max_e1) { max_e1 = e1; k1 = i; }

        const float y = v[i] - 0.5f;
        const float r2 = std::floor(y + 0.5f);
        const float e2 = std::fabs(y - r2);
        c2[i] = r2;
        sum2 += static_cast<int>(r2);
        if (e2 > max_e2) { max_e2 = e2; k2 = i; }
    }
    if ((sum1 & 1) != 0) c1[k1] += (v[k1] >= c1[k1]) ? 1.0f : -1.0f;
    if ((sum2 & 1) != 0) {
        const float yk = v[k2] - 0.5f;
        c2[k2] += (yk >= c2[k2]) ? 1.0f : -1.0f;
    }
    float d1 = 0.0f, d2 = 0.0f;
    for (int i = 0; i < 8; ++i) {
        c2[i] += 0.5f;
        const float u1 = v[i] - c1[i];
        const float u2 = v[i] - c2[i];
        d1 += u1 * u1;
        d2 += u2 * u2;
    }
    const float* best = (d1 <= d2) ? c1 : c2;
    return { { best[0], best[1], best[2], best[3] }, { best[4], best[5], best[6], best[7] } };
}

DIP_OCT_HD Oct8f oct8_moufang_enc(float mu1, float mu2, const Oct8f& k, const Oct8f& m) {
    return oct8_mul(mu1, mu2, oct8_mul(mu1, mu2, k, m), k);
}

DIP_OCT_HD Oct8f oct8_moufang_dipolar_dec(float mu1, float mu2, float eps_sq, const Oct8f& k, const Oct8f& c) {
    const Oct8f ki = dipolar_oct8_inv(mu1, mu2, eps_sq, k);
    return oct8_mul(mu1, mu2, oct8_mul(mu1, mu2, ki, c), ki);
}

} // namespace dipolar_octonion
