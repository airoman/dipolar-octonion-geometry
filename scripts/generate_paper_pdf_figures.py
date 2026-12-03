#!/usr/bin/env python3
"""
Zero-Dependency Pure-Python Vector PDF 1.4 + SVG Figure Generator for Paper 09.
Generates 3 crisp vector PDFs (with Base-14 Helvetica/Helvetica-Bold fonts for
100% TeXLive pdflatex \\includegraphics compatibility) plus matching SVGs:
  - papers/figures/fig1_fano_plane_and_6d_clifford_hinge.{pdf,svg}
  - papers/figures/fig2_e8_240_roots_and_quantization.{pdf,svg}
  - papers/figures/fig3_6dof_birotor_and_64d_moufang_benchmarks.{pdf,svg}
"""
from __future__ import annotations
import math
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = os.path.join(ROOT, "papers", "figures")
os.makedirs(OUT_DIR, exist_ok=True)


def hex_rgb(h: str):
    h = h.lstrip("#")
    return int(h[0:2], 16) / 255.0, int(h[2:4], 16) / 255.0, int(h[4:6], 16) / 255.0


def pdf_escape(s: str) -> str:
    return s.replace("\\", "\\\\").replace("(", "\\(").replace(")", "\\)")


class VectorCanvas:
    def __init__(self, width: float, height: float):
        self.w = float(width)
        self.h = float(height)
        self.pdf_ops = []
        self.svg_ops = [
            f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {self.w:.0f} {self.h:.0f}" width="{self.w:.0f}" height="{self.h:.0f}">',
            '<rect width="100%" height="100%" fill="#ffffff"/>',
        ]
        self.rect(0, 0, self.w, self.h, fill="#ffffff", stroke=None)

    def _py(self, y: float) -> float:
        return self.h - y

    def rect(self, x, y, w, h, fill=None, stroke=None, lw=1.0):
        self.pdf_ops.append("q")
        if fill:
            r, g, b = hex_rgb(fill)
            self.pdf_ops.append(f"{r:.3f} {g:.3f} {b:.3f} rg")
        if stroke:
            r, g, b = hex_rgb(stroke)
            self.pdf_ops.append(f"{r:.3f} {g:.3f} {b:.3f} RG {lw:.2f} w")
        py = self._py(y + h)
        op = "B" if (fill and stroke) else ("f" if fill else "S")
        self.pdf_ops.append(f"{x:.2f} {py:.2f} {w:.2f} {h:.2f} re {op}")
        self.pdf_ops.append("Q")
        f_attr = f'fill="{fill}"' if fill else 'fill="none"'
        s_attr = f'stroke="{stroke}" stroke-width="{lw:.2f}"' if stroke else ""
        self.svg_ops.append(f'<rect x="{x:.2f}" y="{y:.2f}" width="{w:.2f}" height="{h:.2f}" {f_attr} {s_attr}/>')

    def line(self, x1, y1, x2, y2, stroke="#000000", lw=1.0, dash=None):
        r, g, b = hex_rgb(stroke)
        self.pdf_ops.append("q")
        self.pdf_ops.append(f"{r:.3f} {g:.3f} {b:.3f} RG {lw:.2f} w")
        if dash:
            d_str = " ".join(f"{v:.1f}" for v in dash)
            self.pdf_ops.append(f"[{d_str}] 0 d")
        self.pdf_ops.append(f"{x1:.2f} {self._py(y1):.2f} m {x2:.2f} {self._py(y2):.2f} l S")
        self.pdf_ops.append("Q")
        d_svg = f' stroke-dasharray="{",".join(str(v) for v in dash)}"' if dash else ""
        self.svg_ops.append(
            f'<line x1="{x1:.2f}" y1="{y1:.2f}" x2="{x2:.2f}" y2="{y2:.2f}" stroke="{stroke}" stroke-width="{lw:.2f}"{d_svg}/>'
        )

    def polyline(self, pts, stroke="#000000", lw=1.5, dash=None):
        if len(pts) < 2:
            return
        r, g, b = hex_rgb(stroke)
        self.pdf_ops.append("q")
        self.pdf_ops.append(f"{r:.3f} {g:.3f} {b:.3f} RG {lw:.2f} w 1 J 1 j")
        if dash:
            d_str = " ".join(f"{v:.1f}" for v in dash)
            self.pdf_ops.append(f"[{d_str}] 0 d")
        x0, y0 = pts[0]
        segs = [f"{x0:.2f} {self._py(y0):.2f} m"]
        for x, y in pts[1:]:
            segs.append(f"{x:.2f} {self._py(y):.2f} l")
        segs.append("S")
        self.pdf_ops.append(" ".join(segs))
        self.pdf_ops.append("Q")
        d_svg = f' stroke-dasharray="{",".join(str(v) for v in dash)}"' if dash else ""
        p_str = " ".join(f"{x:.2f},{y:.2f}" for x, y in pts)
        self.svg_ops.append(
            f'<polyline points="{p_str}" fill="none" stroke="{stroke}" stroke-width="{lw:.2f}" stroke-linecap="round" stroke-linejoin="round"{d_svg}/>'
        )

    def circle(self, cx, cy, rad, fill="#000000", stroke=None, lw=1.0):
        k = 0.55228475 * rad
        py = self._py(cy)
        self.pdf_ops.append("q")
        if fill:
            r, g, b = hex_rgb(fill)
            self.pdf_ops.append(f"{r:.3f} {g:.3f} {b:.3f} rg")
        if stroke:
            r, g, b = hex_rgb(stroke)
            self.pdf_ops.append(f"{r:.3f} {g:.3f} {b:.3f} RG {lw:.2f} w")
        op = "B" if (fill and stroke) else ("f" if fill else "S")
        self.pdf_ops.append(
            f"{cx + rad:.2f} {py:.2f} m "
            f"{cx + rad:.2f} {py + k:.2f} {cx + k:.2f} {py + rad:.2f} {cx:.2f} {py + rad:.2f} c "
            f"{cx - k:.2f} {py + rad:.2f} {cx - rad:.2f} {py + k:.2f} {cx - rad:.2f} {py:.2f} c "
            f"{cx - rad:.2f} {py - k:.2f} {cx - k:.2f} {py - rad:.2f} {cx:.2f} {py - rad:.2f} c "
            f"{cx + k:.2f} {py - rad:.2f} {cx + rad:.2f} {py - k:.2f} {cx + rad:.2f} {py:.2f} c {op}"
        )
        self.pdf_ops.append("Q")
        f_attr = f'fill="{fill}"' if fill else 'fill="none"'
        s_attr = f'stroke="{stroke}" stroke-width="{lw:.2f}"' if stroke else ""
        self.svg_ops.append(f'<circle cx="{cx:.2f}" cy="{cy:.2f}" r="{rad:.2f}" {f_attr} {s_attr}/>')

    def text(self, x, y, s, size=9.0, color="#0f172a", bold=False, align="left"):
        r, g, b = hex_rgb(color)
        font = "/F2" if bold else "/F1"
        est_w = len(s) * size * (0.53 if bold else 0.49)
        tx = x - (est_w * 0.5 if align == "center" else (est_w if align == "right" else 0.0))
        self.pdf_ops.append("q")
        self.pdf_ops.append(f"BT {font} {size:.1f} Tf {r:.3f} {g:.3f} {b:.3f} rg {tx:.2f} {self._py(y):.2f} Td ({pdf_escape(s)}) Tj ET")
        self.pdf_ops.append("Q")
        anchor = {"left": "start", "center": "middle", "right": "end"}[align]
        fw = "bold" if bold else "normal"
        s_esc = s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
        self.svg_ops.append(
            f'<text x="{x:.2f}" y="{y:.2f}" font-family="Helvetica, Arial, sans-serif" font-size="{size:.1f}" '
            f'font-weight="{fw}" fill="{color}" text-anchor="{anchor}">{s_esc}</text>'
        )

    def save(self, base_path_no_ext: str):
        with open(base_path_no_ext + ".svg", "w", encoding="utf-8") as f:
            f.write("\n".join(self.svg_ops + ["</svg>\n"]))
        stream_bytes = ("\n".join(self.pdf_ops) + "\n").encode("latin-1", errors="replace")
        objs = [
            b"1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n",
            b"2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n",
            f"3 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 {self.w:.2f} {self.h:.2f}] "
            f"/Resources << /Font << /F1 4 0 R /F2 5 0 R >> >> /Contents 6 0 R >>\nendobj\n".encode("ascii"),
            b"4 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>\nendobj\n",
            b"5 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold /Encoding /WinAnsiEncoding >>\nendobj\n",
            f"6 0 obj\n<< /Length {len(stream_bytes)} >>\nstream\n".encode("ascii") + stream_bytes + b"endstream\nendobj\n",
        ]
        out = bytearray(b"%PDF-1.4\n%\xe2\xe3\xcf\xd3\n")
        offsets = [0]
        for o in objs:
            offsets.append(len(out))
            out.extend(o)
        xref_pos = len(out)
        out.extend(f"xref\n0 {len(offsets)}\n0000000000 65535 f \n".encode("ascii"))
        for off in offsets[1:]:
            out.extend(f"{off:010d} 00000 n \n".encode("ascii"))
        out.extend(f"trailer\n<< /Size {len(offsets)} /Root 1 0 R >>\nstartxref\n{xref_pos}\n%%EOF\n".encode("ascii"))
        with open(base_path_no_ext + ".pdf", "wb") as f:
            f.write(out)


def build_fig1():
    c = VectorCanvas(680, 275)
    # Panel A: Oriented Fano Plane PG(2,2)
    c.rect(14, 14, 315, 247, fill="#f8fafc", stroke="#cbd5e1", lw=1.0)
    c.text(171, 32, "(a) Oriented Fano Plane PG(2,2) in O(mu1, mu2)", size=9.5, bold=True, align="center")

    cx, cy, R = 171, 152, 88
    nodes = {
        1: (cx, cy - R),
        2: (cx - R * math.cos(math.pi / 6), cy + R * math.sin(math.pi / 6)),
        4: (cx + R * math.cos(math.pi / 6), cy + R * math.sin(math.pi / 6)),
        3: (cx - 0.5 * R * math.cos(math.pi / 6), cy - 0.5 * R * math.sin(math.pi / 6)),
        6: (cx, cy + R * math.sin(math.pi / 6)),
        5: (cx + 0.5 * R * math.cos(math.pi / 6), cy - 0.5 * R * math.sin(math.pi / 6)),
        7: (cx, cy),
    }
    c.circle(cx, cy, R * math.sin(math.pi / 6), fill=None, stroke="#d97706", lw=1.7)
    for a, b in [(1, 2), (2, 4), (4, 1), (1, 6), (2, 5), (4, 3)]:
        c.line(nodes[a][0], nodes[a][1], nodes[b][0], nodes[b][1], stroke="#2563eb", lw=1.6)

    for k, (nx, ny) in nodes.items():
        highlight = k in (1, 2, 4, 7)
        c.circle(nx, ny, 13.5, fill="#1d4ed8" if not highlight else "#be185d", stroke="#ffffff", lw=1.4)
        c.text(nx, ny + 3.5, f"e{k}", size=8.5, color="#ffffff", bold=True, align="center")

    c.text(171, 224, "Collinear (e1,e2,e3): [e1, e2, e3] = 0 (Associative)", size=7.8, color="#1e40af", align="center")
    c.text(171, 239, "Non-collinear (e1,e2,e4): [e1, e2, e4] = +2 e7 != 0", size=7.8, color="#9d174d", bold=True, align="center")
    c.text(171, 253, "Squares: e1^2=-1, e2^2=-mu1, e4^2=-mu2, e6^2=-mu1*mu2", size=7.3, color="#475569", align="center")

    # Panel B: 6D Clifford Hinge & Dipolar Light-Cone Regularizer
    c.rect(345, 14, 321, 247, fill="#f8fafc", stroke="#cbd5e1", lw=1.0)
    c.text(505, 32, "(b) 6D Clifford Hinge S3xS3 & Dipolar Null Shield", size=9.5, bold=True, align="center")

    gx, gy, gw, gh = 382, 54, 260, 162
    c.rect(gx, gy, gw, gh, fill="#ffffff", stroke="#94a3b8", lw=0.9)
    mid_y = gy + gh * 0.5
    mid_x = gx + gw * 0.5
    c.line(gx, mid_y, gx + gw, mid_y, stroke="#cbd5e1", lw=0.8)
    c.line(mid_x, gy, mid_x, gy + gh, stroke="#cbd5e1", lw=0.8)

    # Naive 1/N vs Dipolar N/(N^2 + eps^2)
    eps = 0.22
    pts_dip = []
    pts_naive_l, pts_naive_r = [], []
    for s in range(161):
        u = -1.2 + 2.4 * (s / 160.0)
        px = gx + (s / 160.0) * gw
        dip = u / (u * u + eps * eps)
        py_d = mid_y - (dip / 2.6) * (gh * 0.44)
        pts_dip.append((px, py_d))
        if abs(u) > 0.39:
            nv = max(-2.5, min(2.5, 1.0 / u))
            py_n = mid_y - (nv / 2.6) * (gh * 0.44)
            if u < 0:
                pts_naive_l.append((px, py_n))
            else:
                pts_naive_r.append((px, py_n))

    c.polyline(pts_naive_l, stroke="#ef4444", lw=1.3, dash=[4, 3])
    c.polyline(pts_naive_r, stroke="#ef4444", lw=1.3, dash=[4, 3])
    c.polyline(pts_dip, stroke="#0284c7", lw=2.2)
    c.circle(mid_x, mid_y, 4.2, fill="#059669", stroke="#ffffff", lw=1.0)

    c.text(392, 70, "Naive 1 / N_{1,-1}(x) (Blow-up at Null Cone)", size=7.6, color="#dc2626")
    c.text(392, 83, "Dipolar N / (N^2 + eps^2), |s| <= 1/(2*eps)", size=7.6, color="#0369a1", bold=True)
    c.text(mid_x + 8, mid_y + 13, "6D Hinge N_{1,-1}=0", size=7.4, color="#047857", bold=True)
    c.text(512, 232, "Split-Octonion Norm N_{1,-1}(x) = N1(a) - N1(b)", size=8.0, color="#334155", align="center")
    c.text(512, 248, "Exact Moufang Cancel: (x*y)*inv_eps(y) + r_eps(y)*x = x", size=7.5, color="#0f172a", bold=True, align="center")

    c.save(os.path.join(OUT_DIR, "fig1_fano_plane_and_6d_clifford_hinge"))


def build_fig2():
    c = VectorCanvas(680, 275)
    # Panel A: 240 E8 Minimal Roots in Coxeter Plane
    c.rect(14, 14, 318, 247, fill="#f8fafc", stroke="#cbd5e1", lw=1.0)
    c.text(173, 32, "(a) 240-Root E8 Petrie Projection & Light-Cone Shells", size=9.3, bold=True, align="center")

    roots = []
    for i in range(8):
        for j in range(i + 1, 8):
            for si in (-1.0, 1.0):
                for sj in (-1.0, 1.0):
                    r = [0.0] * 8
                    r[i], r[j] = si, sj
                    roots.append(r)
    for m in range(256):
        r = [-0.5 if (m >> b) & 1 else 0.5 for b in range(8)]
        if sum(1 for x in r if x < 0) % 2 == 0:
            roots.append(r)

    u_raw = [0.5137, 0.4508, 0.3526, 0.2279, 0.0868, -0.0594, -0.2005, -0.5567]
    v_raw = [0.0991, 0.3121, 0.4789, 0.5698, 0.5653, 0.4648, 0.2784, -0.0082]
    nu = math.sqrt(sum(x * x for x in u_raw))
    u_hat = [x / nu for x in u_raw]
    dot_uv = sum(v_raw[i] * u_hat[i] for i in range(8))
    v_ort = [v_raw[i] - dot_uv * u_hat[i] for i in range(8)]
    nv = math.sqrt(sum(x * x for x in v_ort))
    v_hat = [x / nv for x in v_ort]

    cx, cy, S = 173, 138, 66
    c.circle(cx, cy, 88, fill="#ffffff", stroke="#e2e8f0", lw=0.9)
    proj = []
    for r in roots:
        ns = sum(r[k] ** 2 for k in range(4)) - sum(r[k] ** 2 for k in range(4, 8))
        px = cx + sum(r[k] * u_hat[k] for k in range(8)) * S
        py = cy + sum(r[k] * v_hat[k] for k in range(8)) * S
        proj.append((px, py, ns))

    for idx in range(0, len(proj), 4):
        x1, y1, _ = proj[idx]
        x2, y2, _ = proj[(idx + 17) % len(proj)]
        c.line(x1, y1, x2, y2, stroke="#e2e8f0", lw=0.45)

    for px, py, ns in proj:
        col = "#0284c7" if abs(ns) < 0.1 else ("#d97706" if ns > 0 else "#db2777")
        rad = 2.2 if abs(ns) < 0.1 else 3.1
        c.circle(px, py, rad, fill=col, stroke=None)

    c.text(173, 236, "Blue: 192 Null-Cone Roots N_{1,-1}=0 (80% of E8!)", size=7.7, color="#0369a1", bold=True, align="center")
    c.text(173, 250, "Amber/Magenta: 24 + 24 Dual D4 24-Cell Shells (N_{1,-1}=+-2)", size=7.5, color="#92400e", align="center")

    # Panel B: 10M Vector Quantization MSE & Throughput
    c.rect(346, 14, 320, 247, fill="#f8fafc", stroke="#cbd5e1", lw=1.0)
    c.text(506, 32, "(b) 10M 8D Vector Quantization: MSE & Speedup", size=9.3, bold=True, align="center")

    # Top sub-box: Per-coord MSE at unit covolume
    c.rect(366, 48, 280, 88, fill="#ffffff", stroke="#cbd5e1", lw=0.8)
    c.text(376, 63, "Unit-Covolume Distortion (Lower is Better):", size=8.0, bold=True)
    c.rect(455, 72, 165, 18, fill="#94a3b8")
    c.text(376, 84, "Scalar Z^8:", size=7.8)
    c.text(624, 84, "0.08332", size=7.6, bold=True)

    c.rect(455, 98, 142, 18, fill="#0284c7")
    c.text(376, 110, "Optimal E8:", size=7.8, color="#0369a1", bold=True)
    c.text(602, 110, "0.07167 (-13.98%!)", size=7.6, color="#0369a1", bold=True)
    c.text(506, 129, "Matches Conway-Sloane G(E8) = 929/12960 = 0.07168", size=7.2, color="#475569", align="center")

    # Bottom sub-box: Throughput Mvec/s
    c.rect(366, 148, 280, 98, fill="#ffffff", stroke="#cbd5e1", lw=0.8)
    c.text(376, 164, "10M-Vector Quantizer Throughput (Higher is Better):", size=8.0, bold=True)
    c.rect(468, 174, 34, 18, fill="#f59e0b")
    c.text(376, 186, "241-Codebook:", size=7.7)
    c.text(508, 186, "3.21 Mvec/s", size=7.6)

    c.rect(468, 200, 142, 18, fill="#059669")
    c.text(376, 212, "Conway-Sloane:", size=7.7, color="#047857", bold=True)
    c.text(614, 212, "16.84 Mvec/s (5.24x)", size=7.5, color="#047857", bold=True, align="right")
    c.text(506, 236, "Exact O(8) D8 U (D8 + 1/2) Coset Parity Projection", size=7.4, color="#334155", align="center")

    c.save(os.path.join(OUT_DIR, "fig2_e8_240_roots_and_quantization"))


def build_fig3():
    c = VectorCanvas(680, 275)
    # Panel A: Planetary 6DoF Pose Dynamic Range (Dual Quat vs S3xS3 subset S7)
    c.rect(14, 14, 318, 247, fill="#f8fafc", stroke="#cbd5e1", lw=1.0)
    c.text(173, 32, "(a) Planetary 6DoF Drift: Dual Quat vs S3xS3 in S7", size=9.3, bold=True, align="center")

    gx, gy, gw, gh = 54, 52, 254, 160
    c.rect(gx, gy, gw, gh, fill="#ffffff", stroke="#94a3b8", lw=0.9)
    # Axes: x = log10(|t|) in [0, 8], y = log10(state norm^2) in [-1, 16]
    pts_dq = []
    pts_s7 = []
    for k in range(81):
        lt = 8.0 * (k / 80.0)
        px = gx + (k / 80.0) * gw
        ly_dq = math.log10(1.0 + 0.25 * (10.0 ** (2.0 * lt)))
        py_dq = gy + gh - (ly_dq / 16.5) * (gh - 18) - 8
        py_s7 = gy + gh - (0.0 / 16.5) * (gh - 18) - 18
        pts_dq.append((px, py_dq))
        pts_s7.append((px, py_s7))

    c.polyline(pts_dq, stroke="#dc2626", lw=2.1, dash=[5, 3])
    c.polyline(pts_s7, stroke="#059669", lw=2.4)
    c.text(64, 74, "Dual Quat ||q_d||^2 = ||t||^2 / 4 -> 2.5e11 at 1000 km", size=7.5, color="#dc2626", bold=True)
    c.text(64, 186, "Compact Bi-Rotor S3xS3 in S7: N_{1,1} = 1.000000", size=7.5, color="#047857", bold=True)
    c.text(181, 228, "World Translation Horizon log10(|t| / 1 m) [0 -> 10^8 m]", size=7.7, color="#334155", align="center")
    c.text(181, 246, "201.40 Mpose/s (Zero-Trig, 2.47x faster than Dual Quat)", size=7.6, color="#0f172a", bold=True, align="center")

    # Panel B: 64D Strategic Associator & 16D Sedenion Moreno Shield
    c.rect(346, 14, 320, 247, fill="#f8fafc", stroke="#cbd5e1", lw=1.0)
    c.text(506, 32, "(b) 64D Strategic Associator & 16D Zero-Divisor Shield", size=9.2, bold=True, align="center")

    # Mini 8x8 heatmap representing 64D Board64 state
    bx, by, cell = 366, 52, 16
    for r in range(8):
        for f in range(8):
            val = math.sin(0.7 * r + 0.5 * f) * math.cos(0.4 * r - 0.6 * f)
            col = "#38bdf8" if val > 0.25 else ("#a78bfa" if val < -0.25 else "#e0f2fe")
            c.rect(bx + f * cell, by + r * cell, cell - 1.5, cell - 1.5, fill=col, stroke=None)
    c.text(430, 194, "8x8 = 64D Tensor Board", size=7.6, bold=True, align="center")
    c.text(430, 206, "Sum N(U_r * B_r) = Sum N(B_r)", size=7.1, color="#475569", align="center")

    # Right summary card inside Panel B
    c.rect(504, 52, 148, 156, fill="#ffffff", stroke="#cbd5e1", lw=0.9)
    c.text(578, 69, "Non-Associative Laws", size=8.0, bold=True, align="center")
    c.text(512, 87, "1. 3-Ply Pin Torsion:", size=7.3, bold=True, color="#6d28d9")
    c.text(512, 99, "N([A,B,C]) = 2N(A)N(B)N(C)", size=6.9, color="#334155")
    c.text(512, 110, "  - 2<(AB)C, A(BC)>", size=6.9, color="#334155")
    c.text(512, 128, "2. Moufang Cipher:", size=7.3, bold=True, color="#0369a1")
    c.text(512, 140, "D_k((k*m)*k) = N(k)^2 m", size=6.9, color="#334155")
    c.text(512, 158, "3. 16D Moreno Wall:", size=7.3, bold=True, color="#be185d")
    c.text(512, 170, "(e1+e10)*(e4-e15) = 0", size=6.9, color="#334155")
    c.text(512, 182, "Dipolar NaN: 0 / 10,000,000", size=6.9, bold=True, color="#047857")
    c.text(512, 196, "(813.3 Minv/s branchless)", size=6.8, color="#475569")

    c.text(506, 232, "16 Lean 4 Modules (0 sorry) + GLSL/HLSL/WGSL/CUDA", size=7.8, bold=True, color="#0f172a", align="center")
    c.text(506, 247, "Exact Non-Associative Bridge from 4D H(mu) to 8D O & 16D S", size=7.4, color="#475569", align="center")

    c.save(os.path.join(OUT_DIR, "fig3_6dof_birotor_and_64d_moufang_benchmarks"))


if __name__ == "__main__":
    build_fig1()
    build_fig2()
    build_fig3()
    print(f"Generated 3 vector PDF + SVG figures in {OUT_DIR}")
