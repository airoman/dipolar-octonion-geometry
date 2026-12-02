// ============================================================================
// dipolar_octonion.glsl — Parametric 8D Octonion, E8 Quantizer & 6DoF Library
// Zero-NaN, Zero-Trig, Branchless GPU Primitives (GLSL 450 / Vulkan / OpenGL)
// License: Apache-2.0
// ============================================================================
#ifndef DIPOLAR_OCTONION_GLSL
#define DIPOLAR_OCTONION_GLSL

struct Oct8 {
    vec4 a; // (w, x, y, z) in H(mu1)
    vec4 b; // (e4, e5, e6, e7) = b * l in H(mu1) * l
};

vec4 quat4_conj(vec4 q) {
    return vec4(q.x, -q.yzw);
}

float quat4_norm_sq(float mu1, vec4 q) {
    return (q.x * q.x + q.y * q.y) + mu1 * (q.z * q.z + q.w * q.w);
}

vec4 quat4_mul(float mu1, vec4 p, vec4 q) {
    return vec4(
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

// Parametric Cayley-Dickson product in O(mu1, mu2): (ac - mu2 * conj(d)*b, da + b*conj(c))
Oct8 oct8_mul(float mu1, float mu2, Oct8 x, Oct8 y) {
    Oct8 r;
    r.a = quat4_mul(mu1, x.a, y.a) - mu2 * quat4_mul(mu1, quat4_conj(y.b), x.b);
    r.b = quat4_mul(mu1, y.b, x.a) + quat4_mul(mu1, x.b, quat4_conj(y.a));
    return r;
}

// Non-associative torsion [x, y, z] = (x * y) * z - x * (y * z)
Oct8 oct8_associator(float mu1, float mu2, Oct8 x, Oct8 y, Oct8 z) {
    Oct8 lhs = oct8_mul(mu1, mu2, oct8_mul(mu1, mu2, x, y), z);
    Oct8 rhs = oct8_mul(mu1, mu2, x, oct8_mul(mu1, mu2, y, z));
    Oct8 r;
    r.a = lhs.a - rhs.a;
    r.b = lhs.b - rhs.b;
    return r;
}

// Canonical 7D cross product u x_7 v = 0.5 * (u*v - v*u) on Im O(mu1, mu2)
Oct8 oct8_cross7(float mu1, float mu2, Oct8 u, Oct8 v) {
    Oct8 uv = oct8_mul(mu1, mu2, u, v);
    Oct8 vu = oct8_mul(mu1, mu2, v, u);
    Oct8 r;
    r.a = vec4(0.0, 0.5 * (uv.a.yzw - vu.a.yzw));
    r.b = 0.5 * (uv.b - vu.b);
    return r;
}

// Branchless Dipolar Regularized Inverse across the 7D split null cone (0 NaN)
Oct8 dipolar_oct8_inv(float mu1, float mu2, float eps_sq, Oct8 x) {
    float n = oct8_norm_sq(mu1, mu2, x);
    float scale = n / (n * n + eps_sq);
    Oct8 c = oct8_conj(x);
    c.a *= scale;
    c.b *= scale;
    return c;
}

// Zero-trig rational Cayley map Im O -> S^7
Oct8 oct8_cayley_s7(Oct8 tau) {
    vec4 pa = vec4(0.0, tau.a.yzw);
    vec4 pb = tau.b;
    float s = dot(pa, pa) + dot(pb, pb);
    float inv_d = 1.0 / (1.0 + s);
    Oct8 r;
    r.a = vec4((1.0 - s) * inv_d, 2.0 * inv_d * pa.yzw);
    r.b = (2.0 * inv_d) * pb;
    return r;
}

// Division-free 8D Newton-Schulz S^7 polish
Oct8 oct8_newton_polish_s7(Oct8 x) {
    float n = dot(x.a, x.a) + dot(x.b, x.b);
    float s = 0.5 * (3.0 - n);
    Oct8 r;
    r.a = s * x.a;
    r.b = s * x.b;
    return r;
}

// Parametric Hopf Fibration S^7 -> S^4 (returns h0 in out_h0 and (h1,h2,h3,h4) as vec4)
vec4 oct8_hopf_s7_to_s4(float mu1, float mu2, Oct8 x, out float out_h0) {
    out_h0 = quat4_norm_sq(mu1, x.a) - mu2 * quat4_norm_sq(mu1, x.b);
    return 2.0 * quat4_mul(mu1, x.a, quat4_conj(x.b));
}

// Compact 6DoF Bi-Rotor on S^3(1/sqrt(2)) x S^3(1/sqrt(2)) subset S^7
Oct8 oct8_encode_6dof(vec3 gibbs_rot, vec3 trans, float horizon_L) {
    const float kInvSqrt2 = 0.7071067811865475244;
    float sr = dot(gibbs_rot, gibbs_rot);
    float inv_r = kInvSqrt2 / (1.0 + sr);
    vec3 gt = trans / (2.0 * max(horizon_L, 1e-6));
    float st = dot(gt, gt);
    float inv_t = kInvSqrt2 / (1.0 + st);
    Oct8 pose;
    pose.a = vec4((1.0 - sr) * inv_r, 2.0 * inv_r * gibbs_rot);
    pose.b = vec4((1.0 - st) * inv_t, 2.0 * inv_t * gt);
    return pose;
}

vec3 oct8_transform_point_6dof(Oct8 pose, float horizon_L, vec3 p, float eps_sq) {
    const float kSqrt2 = 1.4142135623730950488;
    vec4 r = kSqrt2 * pose.a;
    vec4 qt = kSqrt2 * pose.b;
    vec3 uv = cross(r.yzw, p);
    vec3 uuv = cross(r.yzw, uv);
    vec3 p_rot = p + 2.0 * (r.x * uv + uuv);
    float d = 1.0 + qt.x;
    float inv_d = d / (d * d + eps_sq);
    vec3 t = (2.0 * horizon_L * inv_d) * qt.yzw;
    return p_rot + t;
}

// Conway-Sloane Exact O(8) Nearest-Point Quantizer onto the E8 Lattice
Oct8 oct8_e8_quantize(Oct8 x) {
    float v[8] = float[8](x.a.x, x.a.y, x.a.z, x.a.w, x.b.x, x.b.y, x.b.z, x.b.w);
    float c1[8];
    float c2[8];
    int sum1 = 0, sum2 = 0;
    int best_k1 = 0, best_k2 = 0;
    float max_err1 = -1.0, max_err2 = -1.0;

    for (int i = 0; i < 8; ++i) {
        float r1 = floor(v[i] + 0.5);
        float e1 = abs(v[i] - r1);
        c1[i] = r1;
        sum1 += int(r1);
        if (e1 > max_err1) { max_err1 = e1; best_k1 = i; }

        float y = v[i] - 0.5;
        float r2 = floor(y + 0.5);
        float e2 = abs(y - r2);
        c2[i] = r2;
        sum2 += int(r2);
        if (e2 > max_err2) { max_err2 = e2; best_k2 = i; }
    }
    if ((sum1 & 1) != 0) {
        c1[best_k1] += (v[best_k1] >= c1[best_k1]) ? 1.0 : -1.0;
    }
    if ((sum2 & 1) != 0) {
        float yk = v[best_k2] - 0.5;
        c2[best_k2] += (yk >= c2[best_k2]) ? 1.0 : -1.0;
    }
    float dist1 = 0.0, dist2 = 0.0;
    for (int i = 0; i < 8; ++i) {
        c2[i] += 0.5;
        float d1 = v[i] - c1[i];
        float d2 = v[i] - c2[i];
        dist1 += d1 * d1;
        dist2 += d2 * d2;
    }
    Oct8 out_q;
    if (dist1 <= dist2) {
        out_q.a = vec4(c1[0], c1[1], c1[2], c1[3]);
        out_q.b = vec4(c1[4], c1[5], c1[6], c1[7]);
    } else {
        out_q.a = vec4(c2[0], c2[1], c2[2], c2[3]);
        out_q.b = vec4(c2[4], c2[5], c2[6], c2[7]);
    }
    return out_q;
}

// Bilateral Non-Associative Moufang Cipher Round: E_k(m) = (k * m) * k
Oct8 oct8_moufang_enc(float mu1, float mu2, Oct8 k, Oct8 m) {
    return oct8_mul(mu1, mu2, oct8_mul(mu1, mu2, k, m), k);
}

Oct8 oct8_moufang_dipolar_dec(float mu1, float mu2, float eps_sq, Oct8 k, Oct8 c) {
    Oct8 ki = dipolar_oct8_inv(mu1, mu2, eps_sq, k);
    return oct8_mul(mu1, mu2, oct8_mul(mu1, mu2, ki, c), ki);
}

#endif // DIPOLAR_OCTONION_GLSL
