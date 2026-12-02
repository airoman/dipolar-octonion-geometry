// ============================================================================
// dipolar_octonion.hlsl — Parametric 8D Octonion, E8 Quantizer & 6DoF Library
// Zero-NaN, Zero-Trig, Branchless GPU Primitives (DirectX 12 / Shader Model 6.x)
// License: Apache-2.0
// ============================================================================
#ifndef DIPOLAR_OCTONION_HLSL
#define DIPOLAR_OCTONION_HLSL

struct Oct8 {
    float4 a;
    float4 b;
};

float4 quat4_conj(float4 q) {
    return float4(q.x, -q.yzw);
}

float quat4_norm_sq(float mu1, float4 q) {
    return (q.x * q.x + q.y * q.y) + mu1 * (q.z * q.z + q.w * q.w);
}

float4 quat4_mul(float mu1, float4 p, float4 q) {
    return float4(
        p.x * q.x - p.y * q.y - mu1 * (p.z * q.z + p.w * q.w),
        p.x * q.y + p.y * q.x + mu1 * (p.z * q.w - p.w * q.z),
        p.x * q.z - p.y * q.w + p.z * q.x + p.w * q.y,
        p.x * q.w + p.y * q.z - p.z * q.y + p.w * q.x
    );
}

Oct8 oct8_conj(Oct8 x) {
    Oct8 r;
    r.a = quat4_conj(x.a);
    r.b = -x.b;
    return r;
}

float oct8_norm_sq(float mu1, float mu2, Oct8 x) {
    return quat4_norm_sq(mu1, x.a) + mu2 * quat4_norm_sq(mu1, x.b);
}

Oct8 oct8_mul(float mu1, float mu2, Oct8 x, Oct8 y) {
    Oct8 r;
    r.a = quat4_mul(mu1, x.a, y.a) - mu2 * quat4_mul(mu1, quat4_conj(y.b), x.b);
    r.b = quat4_mul(mu1, y.b, x.a) + quat4_mul(mu1, x.b, quat4_conj(y.a));
    return r;
}

Oct8 oct8_associator(float mu1, float mu2, Oct8 x, Oct8 y, Oct8 z) {
    Oct8 lhs = oct8_mul(mu1, mu2, oct8_mul(mu1, mu2, x, y), z);
    Oct8 rhs = oct8_mul(mu1, mu2, x, oct8_mul(mu1, mu2, y, z));
    Oct8 r;
    r.a = lhs.a - rhs.a;
    r.b = lhs.b - rhs.b;
    return r;
}

Oct8 oct8_cross7(float mu1, float mu2, Oct8 u, Oct8 v) {
    Oct8 uv = oct8_mul(mu1, mu2, u, v);
    Oct8 vu = oct8_mul(mu1, mu2, v, u);
    Oct8 r;
    r.a = float4(0.0f, 0.5f * (uv.a.yzw - vu.a.yzw));
    r.b = 0.5f * (uv.b - vu.b);
    return r;
}

Oct8 dipolar_oct8_inv(float mu1, float mu2, float eps_sq, Oct8 x) {
    float n = oct8_norm_sq(mu1, mu2, x);
    float scale = n / (n * n + eps_sq);
    Oct8 c = oct8_conj(x);
    c.a *= scale;
    c.b *= scale;
    return c;
}

Oct8 oct8_cayley_s7(Oct8 tau) {
    float4 pa = float4(0.0f, tau.a.yzw);
    float4 pb = tau.b;
    float s = dot(pa, pa) + dot(pb, pb);
    float inv_d = 1.0f / (1.0f + s);
    Oct8 r;
    r.a = float4((1.0f - s) * inv_d, 2.0f * inv_d * pa.yzw);
    r.b = (2.0f * inv_d) * pb;
    return r;
}

Oct8 oct8_newton_polish_s7(Oct8 x) {
    float n = dot(x.a, x.a) + dot(x.b, x.b);
    float s = 0.5f * (3.0f - n);
    Oct8 r;
    r.a = s * x.a;
    r.b = s * x.b;
    return r;
}

float4 oct8_hopf_s7_to_s4(float mu1, float mu2, Oct8 x, out float out_h0) {
    out_h0 = quat4_norm_sq(mu1, x.a) - mu2 * quat4_norm_sq(mu1, x.b);
    return 2.0f * quat4_mul(mu1, x.a, quat4_conj(x.b));
}

Oct8 oct8_encode_6dof(float3 gibbs_rot, float3 trans, float horizon_L) {
    const float kInvSqrt2 = 0.7071067811865475244f;
    float sr = dot(gibbs_rot, gibbs_rot);
    float inv_r = kInvSqrt2 / (1.0f + sr);
    float3 gt = trans / (2.0f * max(horizon_L, 1e-6f));
    float st = dot(gt, gt);
    float inv_t = kInvSqrt2 / (1.0f + st);
    Oct8 pose;
    pose.a = float4((1.0f - sr) * inv_r, 2.0f * inv_r * gibbs_rot);
    pose.b = float4((1.0f - st) * inv_t, 2.0f * inv_t * gt);
    return pose;
}

Oct8 oct8_e8_quantize(Oct8 x) {
    float v[8] = { x.a.x, x.a.y, x.a.z, x.a.w, x.b.x, x.b.y, x.b.z, x.b.w };
    float c1[8];
    float c2[8];
    int sum1 = 0, sum2 = 0;
    int best_k1 = 0, best_k2 = 0;
    float max_err1 = -1.0f, max_err2 = -1.0f;

    [unroll]
    for (int i = 0; i < 8; ++i) {
        float r1 = floor(v[i] + 0.5f);
        float e1 = abs(v[i] - r1);
        c1[i] = r1;
        sum1 += (int)r1;
        if (e1 > max_err1) { max_err1 = e1; best_k1 = i; }

        float y = v[i] - 0.5f;
        float r2 = floor(y + 0.5f);
        float e2 = abs(y - r2);
        c2[i] = r2;
        sum2 += (int)r2;
        if (e2 > max_err2) { max_err2 = e2; best_k2 = i; }
    }
    if ((sum1 & 1) != 0) {
        c1[best_k1] += (v[best_k1] >= c1[best_k1]) ? 1.0f : -1.0f;
    }
    if ((sum2 & 1) != 0) {
        float yk = v[best_k2] - 0.5f;
        c2[best_k2] += (yk >= c2[best_k2]) ? 1.0f : -1.0f;
    }
    float dist1 = 0.0f, dist2 = 0.0f;
    [unroll]
    for (int i = 0; i < 8; ++i) {
        c2[i] += 0.5f;
        float d1 = v[i] - c1[i];
        float d2 = v[i] - c2[i];
        dist1 += d1 * d1;
        dist2 += d2 * d2;
    }
    Oct8 out_q;
    if (dist1 <= dist2) {
        out_q.a = float4(c1[0], c1[1], c1[2], c1[3]);
        out_q.b = float4(c1[4], c1[5], c1[6], c1[7]);
    } else {
        out_q.a = float4(c2[0], c2[1], c2[2], c2[3]);
        out_q.b = float4(c2[4], c2[5], c2[6], c2[7]);
    }
    return out_q;
}

Oct8 oct8_moufang_enc(float mu1, float mu2, Oct8 k, Oct8 m) {
    return oct8_mul(mu1, mu2, oct8_mul(mu1, mu2, k, m), k);
}

Oct8 oct8_moufang_dipolar_dec(float mu1, float mu2, float eps_sq, Oct8 k, Oct8 c) {
    Oct8 ki = dipolar_oct8_inv(mu1, mu2, eps_sq, k);
    return oct8_mul(mu1, mu2, oct8_mul(mu1, mu2, ki, c), ki);
}

#endif // DIPOLAR_OCTONION_HLSL
