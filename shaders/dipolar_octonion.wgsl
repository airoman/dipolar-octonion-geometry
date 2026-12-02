// ============================================================================
// dipolar_octonion.wgsl — Parametric 8D Octonion, E8 Quantizer & 6DoF Library
// Zero-NaN, Zero-Trig, Branchless GPU Primitives (WebGPU / Dawn / wgpu)
// License: Apache-2.0
// ============================================================================

struct Oct8 {
    a: vec4<f32>,
    b: vec4<f32>,
};

fn quat4_conj(q: vec4<f32>) -> vec4<f32> {
    return vec4<f32>(q.x, -q.y, -q.z, -q.w);
}

fn quat4_norm_sq(mu1: f32, q: vec4<f32>) -> f32 {
    return (q.x * q.x + q.y * q.y) + mu1 * (q.z * q.z + q.w * q.w);
}

fn quat4_mul(mu1: f32, p: vec4<f32>, q: vec4<f32>) -> vec4<f32> {
    return vec4<f32>(
        p.x * q.x - p.y * q.y - mu1 * (p.z * q.z + p.w * q.w),
        p.x * q.y + p.y * q.x + mu1 * (p.z * q.w - p.w * q.z),
        p.x * q.z - p.y * q.w + p.z * q.x + p.w * q.y,
        p.x * q.w + p.y * q.z - p.z * q.y + p.w * q.x
    );
}

fn oct8_conj(x: Oct8) -> Oct8 {
    return Oct8(quat4_conj(x.a), -x.b);
}

fn oct8_norm_sq(mu1: f32, mu2: f32, x: Oct8) -> f32 {
    return quat4_norm_sq(mu1, x.a) + mu2 * quat4_norm_sq(mu1, x.b);
}

fn oct8_mul(mu1: f32, mu2: f32, x: Oct8, y: Oct8) -> Oct8 {
    let ra = quat4_mul(mu1, x.a, y.a) - mu2 * quat4_mul(mu1, quat4_conj(y.b), x.b);
    let rb = quat4_mul(mu1, y.b, x.a) + quat4_mul(mu1, x.b, quat4_conj(y.a));
    return Oct8(ra, rb);
}

fn oct8_associator(mu1: f32, mu2: f32, x: Oct8, y: Oct8, z: Oct8) -> Oct8 {
    let lhs = oct8_mul(mu1, mu2, oct8_mul(mu1, mu2, x, y), z);
    let rhs = oct8_mul(mu1, mu2, x, oct8_mul(mu1, mu2, y, z));
    return Oct8(lhs.a - rhs.a, lhs.b - rhs.b);
}

fn oct8_cross7(mu1: f32, mu2: f32, u: Oct8, v: Oct8) -> Oct8 {
    let uv = oct8_mul(mu1, mu2, u, v);
    let vu = oct8_mul(mu1, mu2, v, u);
    let d_a = 0.5 * (uv.a - vu.a);
    return Oct8(vec4<f32>(0.0, d_a.y, d_a.z, d_a.w), 0.5 * (uv.b - vu.b));
}

fn dipolar_oct8_inv(mu1: f32, mu2: f32, eps_sq: f32, x: Oct8) -> Oct8 {
    let n = oct8_norm_sq(mu1, mu2, x);
    let s = n / (n * n + eps_sq);
    let c = oct8_conj(x);
    return Oct8(s * c.a, s * c.b);
}

fn oct8_cayley_s7(tau: Oct8) -> Oct8 {
    let pa = vec4<f32>(0.0, tau.a.y, tau.a.z, tau.a.w);
    let pb = tau.b;
    let s = dot(pa, pa) + dot(pb, pb);
    let inv_d = 1.0 / (1.0 + s);
    return Oct8(
        vec4<f32>((1.0 - s) * inv_d, 2.0 * inv_d * pa.y, 2.0 * inv_d * pa.z, 2.0 * inv_d * pa.w),
        (2.0 * inv_d) * pb
    );
}

fn oct8_newton_polish_s7(x: Oct8) -> Oct8 {
    let n = dot(x.a, x.a) + dot(x.b, x.b);
    let s = 0.5 * (3.0 - n);
    return Oct8(s * x.a, s * x.b);
}

fn oct8_e8_quantize(x: Oct8) -> Oct8 {
    var v = array<f32, 8>(x.a.x, x.a.y, x.a.z, x.a.w, x.b.x, x.b.y, x.b.z, x.b.w);
    var c1: array<f32, 8>;
    var c2: array<f32, 8>;
    var sum1: i32 = 0;
    var sum2: i32 = 0;
    var best_k1: u32 = 0u;
    var best_k2: u32 = 0u;
    var max_err1: f32 = -1.0;
    var max_err2: f32 = -1.0;

    for (var i: u32 = 0u; i < 8u; i = i + 1u) {
        let r1 = floor(v[i] + 0.5);
        let e1 = abs(v[i] - r1);
        c1[i] = r1;
        sum1 = sum1 + i32(r1);
        if (e1 > max_err1) { max_err1 = e1; best_k1 = i; }

        let y = v[i] - 0.5;
        let r2 = floor(y + 0.5);
        let e2 = abs(y - r2);
        c2[i] = r2;
        sum2 = sum2 + i32(r2);
        if (e2 > max_err2) { max_err2 = e2; best_k2 = i; }
    }
    if ((sum1 & 1) != 0) {
        c1[best_k1] = c1[best_k1] + select(-1.0, 1.0, v[best_k1] >= c1[best_k1]);
    }
    if ((sum2 & 1) != 0) {
        let yk = v[best_k2] - 0.5;
        c2[best_k2] = c2[best_k2] + select(-1.0, 1.0, yk >= c2[best_k2]);
    }
    var dist1: f32 = 0.0;
    var dist2: f32 = 0.0;
    for (var i: u32 = 0u; i < 8u; i = i + 1u) {
        c2[i] = c2[i] + 0.5;
        let d1 = v[i] - c1[i];
        let d2 = v[i] - c2[i];
        dist1 = dist1 + d1 * d1;
        dist2 = dist2 + d2 * d2;
    }
    if (dist1 <= dist2) {
        return Oct8(vec4<f32>(c1[0], c1[1], c1[2], c1[3]), vec4<f32>(c1[4], c1[5], c1[6], c1[7]));
    }
    return Oct8(vec4<f32>(c2[0], c2[1], c2[2], c2[3]), vec4<f32>(c2[4], c2[5], c2[6], c2[7]));
}

fn oct8_moufang_enc(mu1: f32, mu2: f32, k: Oct8, m: Oct8) -> Oct8 {
    return oct8_mul(mu1, mu2, oct8_mul(mu1, mu2, k, m), k);
}

fn oct8_moufang_dipolar_dec(mu1: f32, mu2: f32, eps_sq: f32, k: Oct8, c: Oct8) -> Oct8 {
    let ki = dipolar_oct8_inv(mu1, mu2, eps_sq, k);
    return oct8_mul(mu1, mu2, oct8_mul(mu1, mu2, ki, c), ki);
}
