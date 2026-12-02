#!/usr/bin/env python3
"""
Zero-Dependency Pure-Python + FFmpeg Widescreen HD Animation Generator (960x440)
for `dipolar-octonion-geometry`.

Generates 5 full-width HUD-annotated MP4 + palette-optimized GIF animations in `figures/animations/`:
  1. 01_fano_plane_and_s7_hopf_hinge.{gif,mp4}
  2. 02_e8_240_lightcone_and_ai_quantizer.{gif,mp4}
  3. 03_planetary_6dof_birotor_vs_dual_quat.{gif,mp4}
  4. 04_split_octonion_lightcone_zero_nan_shader.{gif,mp4}
  5. 05_64d_strategic_board_and_moufang_cipher.{gif,mp4}
"""
from __future__ import annotations
import ctypes
from ctypes import wintypes
import math
import os
import subprocess

gdi32 = ctypes.windll.gdi32


class _BITMAPINFOHEADER(ctypes.Structure):
    _fields_ = [
        ("biSize", wintypes.DWORD), ("biWidth", wintypes.LONG), ("biHeight", wintypes.LONG),
        ("biPlanes", wintypes.WORD), ("biBitCount", wintypes.WORD), ("biCompression", wintypes.DWORD),
        ("biSizeImage", wintypes.DWORD), ("biXPelsPerMeter", wintypes.LONG),
        ("biYPelsPerMeter", wintypes.LONG), ("biClrUsed", wintypes.DWORD), ("biClrImportant", wintypes.DWORD),
    ]


class _SIZE(ctypes.Structure):
    _fields_ = [("cx", wintypes.LONG), ("cy", wintypes.LONG)]

W, H = 960, 440
FPS = 24
BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = os.path.join(BASE, "figures", "animations")
os.makedirs(OUT_DIR, exist_ok=True)

FONT = {
    '0': ["01110","10011","10101","11001","01110"],
    '1': ["00100","01100","00100","00100","01110"],
    '2': ["01110","10001","00110","01000","11111"],
    '3': ["11110","00001","01110","00001","11110"],
    '4': ["10010","10010","11111","00010","00010"],
    '5': ["11111","10000","11110","00001","11110"],
    '6': ["01110","10000","11110","10001","01110"],
    '7': ["11111","00010","00100","01000","01000"],
    '8': ["01110","10001","01110","10001","01110"],
    '9': ["01110","10001","01111","00001","01110"],
    'A': ["01110","10001","11111","10001","10001"],
    'B': ["11110","10001","11110","10001","11110"],
    'C': ["01111","10000","10000","10000","01111"],
    'D': ["11110","10001","10001","10001","11110"],
    'E': ["11111","10000","11110","10000","11111"],
    'F': ["11111","10000","11110","10000","10000"],
    'G': ["01111","10000","10111","10001","01111"],
    'H': ["10001","10001","11111","10001","10001"],
    'I': ["01110","00100","00100","00100","01110"],
    'J': ["00001","00001","00001","10001","01110"],
    'K': ["10010","10100","11000","10100","10010"],
    'L': ["10000","10000","10000","10000","11111"],
    'M': ["10001","11011","10101","10001","10001"],
    'N': ["10001","11001","10101","10011","10001"],
    'O': ["01110","10001","10001","10001","01110"],
    'P': ["11110","10001","11110","10000","10000"],
    'Q': ["01110","10001","10101","10010","01101"],
    'R': ["11110","10001","11110","10100","10011"],
    'S': ["01111","10000","01110","00001","11110"],
    'T': ["11111","00100","00100","00100","00100"],
    'U': ["10001","10001","10001","10001","01110"],
    'V': ["10001","10001","10001","01010","00100"],
    'W': ["10001","10001","10101","11011","10001"],
    'X': ["10001","01010","00100","01010","10001"],
    'Y': ["10001","01010","00100","00100","00100"],
    'Z': ["11111","00010","00100","01000","11111"],
    '+': ["00000","00100","01110","00100","00000"],
    '-': ["00000","00000","01110","00000","00000"],
    '*': ["10101","01110","11111","01110","10101"],
    '=': ["00000","11111","00000","11111","00000"],
    '.': ["00000","00000","00000","00000","00100"],
    ':': ["00000","00100","00000","00100","00000"],
    '/': ["00001","00010","00100","01000","10000"],
    '(': ["00100","01000","01000","01000","00100"],
    ')': ["00100","00010","00010","00010","00100"],
    '[': ["01110","01000","01000","01000","01110"],
    ']': ["01110","00010","00010","00010","01110"],
    '%': ["10001","00010","00100","01000","10001"],
    '!': ["00100","00100","00100","00000","00100"],
    '&': ["01100","10010","01101","10010","01101"],
    '_': ["00000","00000","00000","00000","11111"],
    '^': ["00100","01010","00000","00000","00000"],
    ',': ["00000","00000","00000","00100","01000"],
    '>': ["10000","01000","00100","01000","10000"],
    '<': ["00001","00010","00100","00010","00001"],
    '|': ["00100","00100","00100","00100","00100"],
    ' ': ["00000","00000","00000","00000","00000"],
}


class Frame:
    def __init__(self, w=W, h=H, bg=(8, 13, 26)):
        self.w, self.h = w, h
        self.row_bg = bytes((bg[2], bg[1], bg[0])) * w
        self.buf = bytearray(self.row_bg * h)
        self.labels = []

    def rect(self, x0, y0, x1, y1, col):
        x0, x1 = max(0, int(x0)), min(self.w, int(x1))
        y0, y1 = max(0, int(y0)), min(self.h, int(y1))
        if x1 <= x0 or y1 <= y0:
            return
        bgr = (col[2], col[1], col[0])
        row_bytes = bytes(bgr) * (x1 - x0)
        n = (x1 - x0) * 3
        for y in range(y0, y1):
            idx = (y * self.w + x0) * 3
            self.buf[idx : idx + n] = row_bytes

    def box(self, x0, y0, x1, y1, fill_col, border_col):
        self.rect(x0, y0, x1, y1, fill_col)
        self.rect(x0, y0, x1, y0 + 1, border_col)
        self.rect(x0, y1 - 1, x1, y1, border_col)
        self.rect(x0, y0, x0 + 1, y1, border_col)
        self.rect(x1 - 1, y0, x1, y1, border_col)

    def dot(self, cx, cy, r, col):
        ix, iy = int(round(cx)), int(round(cy))
        r2 = r * r
        ri = int(math.ceil(r))
        cbytes = bytes((col[2], col[1], col[0]))
        for dy in range(-ri, ri + 1):
            y = iy + dy
            if 0 <= y < self.h:
                for dx in range(-ri, ri + 1):
                    if dx * dx + dy * dy <= r2:
                        x = ix + dx
                        if 0 <= x < self.w:
                            idx = (y * self.w + x) * 3
                            self.buf[idx : idx + 3] = cbytes

    def circle_outline(self, cx, cy, rad, col, steps=120, thick=1):
        for s in range(steps):
            a0 = 2.0 * math.pi * s / steps
            a1 = 2.0 * math.pi * (s + 1) / steps
            self.line(cx + rad * math.cos(a0), cy + rad * math.sin(a0),
                      cx + rad * math.cos(a1), cy + rad * math.sin(a1), col, thick)

    def line(self, x0, y0, x1, y1, col, thick=1):
        steps = int(max(abs(x1 - x0), abs(y1 - y0))) + 1
        cbytes = bytes((col[2], col[1], col[0]))
        for s in range(steps + 1):
            t = s / steps
            x = int(x0 + (x1 - x0) * t)
            y = int(y0 + (y1 - y0) * t)
            if thick <= 1:
                if 0 <= x < self.w and 0 <= y < self.h:
                    idx = (y * self.w + x) * 3
                    self.buf[idx : idx + 3] = cbytes
            else:
                r = thick - 1
                for dy in range(-r, r + 1):
                    yy = y + dy
                    if 0 <= yy < self.h:
                        for dx in range(-r, r + 1):
                            xx = x + dx
                            if 0 <= xx < self.w:
                                idx = (yy * self.w + xx) * 3
                                self.buf[idx : idx + 3] = cbytes

    def text(self, x, y, s, col, scale=2):
        self.labels.append(("left", int(x), int(y), s, col, scale))

    def text_center(self, cx, y, s, col, scale=2):
        self.labels.append(("center", int(cx), int(y), s, col, scale))


class _GdiOverlay:
    def __init__(self, w=W, h=H):
        self.w, self.h = w, h
        self.hdc = gdi32.CreateCompatibleDC(0)
        bmi = _BITMAPINFOHEADER()
        bmi.biSize = ctypes.sizeof(_BITMAPINFOHEADER)
        bmi.biWidth = w
        bmi.biHeight = -h
        bmi.biPlanes = 1
        bmi.biBitCount = 24
        self.bits = ctypes.c_void_p()
        self.hbmp = gdi32.CreateDIBSection(self.hdc, ctypes.byref(bmi), 0, ctypes.byref(self.bits), 0, 0)
        self.old_bmp = gdi32.SelectObject(self.hdc, self.hbmp)
        gdi32.SetBkMode(self.hdc, 1)
        self.fonts = {}

    def close(self):
        for hf in self.fonts.values():
            gdi32.DeleteObject(hf)
        gdi32.SelectObject(self.hdc, self.old_bmp)
        gdi32.DeleteObject(self.hbmp)
        gdi32.DeleteDC(self.hdc)

    def _font(self, fam, px, wt):
        k = (fam, px, wt)
        if k not in self.fonts:
            self.fonts[k] = gdi32.CreateFontW(-px, 0, 0, 0, wt, 0, 0, 0, 1, 0, 0, 4, 0, fam)
        return self.fonts[k]

    def render(self, fr: Frame) -> bytes:
        nbytes = self.w * self.h * 3
        ctypes.memmove(self.bits, (ctypes.c_char * nbytes).from_buffer(fr.buf), nbytes)
        sz = _SIZE()
        for mode, x, y, txt, col, scale in fr.labels:
            if mode == "center":
                if 440 <= x <= 520:
                    x0, x1, px, y_adj = 18, 942, 14, y - 3
                elif 215 <= x <= 270 and y < 75:
                    x0, x1, px, y_adj = 20, 464, 13, y - 2
                elif 685 <= x <= 745 and y < 75:
                    x0, x1, px, y_adj = 492, 940, 13, y - 2
                else:
                    # Fano node labels E1..E7
                    x0, x1, px, y_adj = x - 18, x + 18, 11, y - 3
            else:
                px = 13 if scale >= 2 else 10
                y_adj = y - 2 if scale >= 2 else y - 1
                x0 = x
                if x < 460:
                    x1 = 452
                elif 505 <= x <= 525 and 272 <= y <= 306 and "MSE" in txt:
                    x1 = 806  # Keep clear of MSE bar at x=815!
                elif 520 <= x <= 535 and 90 <= y <= 310:
                    x1 = 912  # Inside oscilloscope plot
                else:
                    x1 = 928

            max_w = max(16, x1 - x0)
            fam = "Consolas" if ("=" in txt or "[" in txt or "0." in txt) and mode != "center" else "Segoe UI"
            cur_px = px
            while cur_px > 8:
                hf = self._font(fam, cur_px, 700 if scale >= 2 else 600)
                of = gdi32.SelectObject(self.hdc, hf)
                gdi32.GetTextExtentPoint32W(self.hdc, txt, len(txt), ctypes.byref(sz))
                if sz.cx <= max_w:
                    break
                gdi32.SelectObject(self.hdc, of)
                cur_px -= 1
            hf = self._font(fam, cur_px, 700 if scale >= 2 else 600)
            of = gdi32.SelectObject(self.hdc, hf)
            gdi32.GetTextExtentPoint32W(self.hdc, txt, len(txt), ctypes.byref(sz))
            tx = (x0 + (max_w - sz.cx) // 2) if mode == "center" else x0
            gdi32.SetTextColor(self.hdc, col[0] | (col[1] << 8) | (col[2] << 16))
            gdi32.TextOutW(self.hdc, tx, y_adj, txt, len(txt))
            gdi32.SelectObject(self.hdc, of)
        return ctypes.string_at(self.bits, nbytes)


def encode_video_and_gif(name: str, frame_fn, n_frames: int = 72):
    mp4_path = os.path.join(OUT_DIR, f"{name}.mp4")
    gif_path = os.path.join(OUT_DIR, f"{name}.gif")
    ov = _GdiOverlay(W, H)
    cmd = [
        "ffmpeg", "-y", "-f", "rawvideo", "-vcodec", "rawvideo",
        "-s", f"{W}x{H}", "-pix_fmt", "bgr24", "-r", str(FPS),
        "-i", "-", "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "19", mp4_path,
    ]
    proc = subprocess.Popen(cmd, stdin=subprocess.PIPE, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    assert proc.stdin is not None
    try:
        for k in range(n_frames):
            fr = frame_fn(k, n_frames)
            proc.stdin.write(ov.render(fr))
    finally:
        ov.close()
    proc.stdin.close()
    proc.wait()

    subprocess.run(
        [
            "ffmpeg", "-y", "-i", mp4_path,
            "-vf", "fps=16,split[s0][s1];[s0]palettegen=max_colors=128[p];[s1][p]paletteuse=dither=sierra2_4a",
            gif_path,
        ],
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
        check=True,
    )
    print(f"Built {name}.gif ({os.path.getsize(gif_path)//1024} KB) & {name}.mp4")


# ============================================================================
# 1. Oriented Fano Plane PG(2,2) & Parametric S7 -> S4 Hopf Hinge
# ============================================================================
def anim1_frame(k: int, n: int) -> Frame:
    fr = Frame()
    fr.box(10, 8, W - 10, 36, (14, 24, 46), (45, 75, 120))
    fr.text_center(W // 2, 17, "8D OCTONIONS O(MU1,MU2): FANO PLANE PG(2,2) & S7 -> S4 CLIFFORD HINGE", (56, 189, 248), 2)

    # Left panel: Fano Plane
    fr.box(12, 44, 472, 428, (11, 18, 35), (35, 55, 90))
    fr.text_center(242, 54, "ORIENTED FANO PLANE: SUBALGEBRAS VS TORSION", (251, 191, 36), 2)

    is_torsion = (k % 36) >= 18
    cx, cy, R = 242, 224, 112
    nodes = {
        1: (cx, cy - R),
        2: (cx - R * 0.866, cy + R * 0.5),
        4: (cx + R * 0.866, cy + R * 0.5),
        3: (cx - R * 0.433, cy - R * 0.25),
        6: (cx, cy + R * 0.5),
        5: (cx + R * 0.433, cy - R * 0.25),
        7: (cx, cy),
    }
    fr.circle_outline(cx, cy, R * 0.5, (180, 130, 40), 100, 2)
    for a, b in [(1, 2), (2, 4), (4, 1), (1, 6), (2, 5), (4, 3)]:
        fr.line(nodes[a][0], nodes[a][1], nodes[b][0], nodes[b][1], (45, 110, 175), 2)

    if not is_torsion:
        # Highlight collinear line (e1, e3, e2)
        fr.line(nodes[1][0], nodes[1][1], nodes[2][0], nodes[2][1], (52, 211, 153), 3)
        sel = {1, 2, 3}
    else:
        # Highlight off-line triad (e1, e2, e4) -> torsion 2*e7
        fr.line(nodes[1][0], nodes[1][1], nodes[2][0], nodes[2][1], (244, 114, 182), 3)
        fr.line(nodes[2][0], nodes[2][1], nodes[4][0], nodes[4][1], (244, 114, 182), 3)
        fr.line(nodes[4][0], nodes[4][1], nodes[7][0], nodes[7][1], (251, 191, 36), 2)
        sel = {1, 2, 4, 7}

    for idx, (nx, ny) in nodes.items():
        active = idx in sel
        col = ((52, 211, 153) if not is_torsion else ((251, 191, 36) if idx == 7 else (244, 114, 182))) if active else (30, 58, 95)
        fr.dot(nx, ny, 16 if active else 13, col)
        fr.text_center(int(nx), int(ny) - 4, f"E{idx}", (10, 15, 28) if active else (226, 232, 240), 2)

    fr.box(24, 352, 460, 418, (7, 12, 24), (52, 211, 153) if not is_torsion else (244, 114, 182))
    if not is_torsion:
        fr.text(36, 362, "COLLINEAR TRIAD (E1, E2, E3) ON FANO LINE:", (52, 211, 153), 2)
        fr.text(36, 382, "(E1*E2)*E3 = E1*(E2*E3) = -1", (226, 232, 240), 2)
        fr.text(36, 400, "ASSOCIATOR [E1,E2,E3] = 0 (ASSOCIATIVE H)", (148, 163, 184), 1)
    else:
        fr.text(36, 362, "OFF-LINE TRIAD (E1, E2, E4) TORSION:", (244, 114, 182), 2)
        fr.text(36, 382, "[E1, E2, E4] = +2 E7 != 0", (251, 191, 36), 2)
        fr.text(36, 400, "CAPTURES 3-PLY ORDER SENSITIVITY (MODULE 4)", (148, 163, 184), 1)

    # Right panel: S7 -> S4 Hopf Bundle & 6D Clifford Hinge
    fr.box(484, 44, W - 12, 428, (11, 18, 35), (35, 55, 90))
    fr.text_center(716, 54, "S3 -> S7 -> S4 HOPF & 6D CLIFFORD HINGE", (56, 189, 248), 2)

    t = 2.0 * math.pi * (k / n)
    theta = math.pi * (0.5 - 0.5 * math.cos(t))  # sweeps 0 -> pi -> 0
    mu2 = math.cos(theta)
    ox, oy = 716, 205
    # Exact closed S1 Hopf fibers (2*pi-periodic!) with radial expansion as mu2 -> -1
    # while the GOLD 6D Clifford Hinge (eta = pi/4) stays rock-solid & closed!
    for fib in range(14):
        eta = 0.14 + 1.28 * (fib / 13.0)
        is_hinge = abs(eta - math.pi / 4) < 0.11
        phi0 = 2.0 * math.pi * fib / 14.0
        col = (251, 191, 36) if is_hinge else (
            (56, 189, 248) if mu2 > 0.25 else ((167, 139, 250) if abs(mu2) <= 0.25 else (251, 113, 133))
        )
        # Deform ambient non-hinge fibers smoothly across elliptic -> Galilean -> split O(4,4)
        # while keeping integer winding (1 * xi) so EVERY fiber is 100% closed (zero seam gap!)
        rad_scale = 1.0 if is_hinge else (1.0 + 0.22 * (1.0 - mu2) * (eta - math.pi / 4))
        twist_phase = phi0 + (0.0 if is_hinge else 0.55 * (1.0 - mu2))
        prev = None
        n_seg = 64
        for s in range(n_seg + 1):
            xi = 2.0 * math.pi * s / n_seg
            x0 = rad_scale * math.cos(eta) * math.cos(xi + t)
            x1 = rad_scale * math.cos(eta) * math.sin(xi + t)
            x2 = rad_scale * math.sin(eta) * math.cos(twist_phase - xi)
            x3 = math.sin(eta) * math.sin(phi0 + xi)
            den = 1.78 - 0.50 * x3
            px, py, pz = x0 / den, x1 / den, x2 / den
            ry = px * math.cos(t * 0.5) + pz * math.sin(t * 0.5)
            sx, sy = ox + ry * 94, oy + py * 94
            if prev:
                fr.line(prev[0], prev[1], sx, sy, col, 2 if is_hinge else 1)
            prev = (sx, sy)

    # Phase gauge bar
    fr.box(500, 352, W - 24, 418, (7, 12, 24), (56, 189, 248))
    regime = "DIVISION S7 (ELLIPTIC)" if mu2 > 0.25 else ("GALILEAN SEMI-OCTONION" if abs(mu2) <= 0.25 else "SPLIT OCTONION O(4,4)")
    fr.text(512, 362, f"MU2 = COS({int(math.degrees(theta)):3d} DEG) = {mu2:+.2f} | {regime}", (56, 189, 248), 2)
    fr.text(512, 382, f"GOLD 6D HINGE S3xS3: N = COS^2 = {math.cos(theta/2)**2:.3f}", (251, 191, 36), 2)
    bar_x = int(512 + (1.0 - (mu2 + 1.0) * 0.5) * 400)
    fr.rect(512, 403, 912, 410, (30, 41, 59))
    fr.dot(bar_x, 406, 5, (251, 191, 36))
    return fr


# ============================================================================
# 2. 240-Root E8 Light-Cone Stratification & Conway-Sloane O(8) Quantizer
# ============================================================================
E8_ROOTS = []
for _i in range(8):
    for _j in range(_i + 1, 8):
        for _si in (-1.0, 1.0):
            for _sj in (-1.0, 1.0):
                _r = [0.0] * 8
                _r[_i], _r[_j] = _si, _sj
                E8_ROOTS.append(_r)
for _m in range(256):
    _r = [-0.5 if (_m >> _b) & 1 else 0.5 for _b in range(8)]
    if sum(1 for _x in _r if _x < 0) % 2 == 0:
        E8_ROOTS.append(_r)

_U = [0.5137, 0.4508, 0.3526, 0.2279, 0.0868, -0.0594, -0.2005, -0.5567]
_V = [0.0991, 0.3121, 0.4789, 0.5698, 0.5653, 0.4648, 0.2784, -0.0082]
_NU = math.sqrt(sum(x * x for x in _U))
_U = [x / _NU for x in _U]
_DOT = sum(_V[i] * _U[i] for i in range(8))
_V = [_V[i] - _DOT * _U[i] for i in range(8)]
_NV = math.sqrt(sum(x * x for x in _V))
_V = [x / _NV for x in _V]


def e8_quant(v):
    c1 = [math.floor(x + 0.5) for x in v]
    if sum(c1) % 2 != 0:
        k1 = max(range(8), key=lambda i: abs(v[i] - c1[i]))
        c1[k1] += 1 if v[k1] >= c1[k1] else -1
    y = [x - 0.5 for x in v]
    c2 = [math.floor(yi + 0.5) for yi in y]
    if sum(c2) % 2 != 0:
        k2 = max(range(8), key=lambda i: abs(y[i] - c2[i]))
        c2[k2] += 1 if y[k2] >= c2[k2] else -1
    c2f = [ci + 0.5 for ci in c2]
    d1 = sum((v[i] - c1[i]) ** 2 for i in range(8))
    d2 = sum((v[i] - c2f[i]) ** 2 for i in range(8))
    return [float(x) for x in c1] if d1 <= d2 else c2f


def anim2_frame(k: int, n: int) -> Frame:
    fr = Frame()
    fr.box(10, 8, W - 10, 36, (14, 24, 46), (45, 75, 120))
    fr.text_center(W // 2, 17, "240-ROOT E8 LATTICE: 80% SPLIT LIGHT-CONE & O(8) AI VECTOR QUANTIZER", (34, 211, 238), 2)

    # Left: 240 roots under genuine 8D O(4) x O(4) split-isometry rotation!
    # Rotating the positive 4D subspace R^{4,0} by +ang and the negative 4D subspace R^{0,4} by -ang
    # preserves N_{1,-1}(a,b) = N_1(a) - N_1(b) EXACTLY while making:
    #   - GOLD (+2, pure a in D4): counter-clockwise differential precession
    #   - PINK (-2, pure b in D4): clockwise counter-rotation!
    #   - CYAN (0, 192 mixed light-cone roots): rich Lissajous shear weaving between both dual shells!
    fr.box(12, 44, 472, 428, (11, 18, 35), (35, 55, 90))
    fr.text_center(242, 54, "E8 SPLIT O(4)xO(4) FLOW: 24 + 192 + 24 ROOTS", (34, 211, 238), 2)

    ang = 2.0 * math.pi * k / n
    ca, sa = math.cos(ang), math.sin(ang)
    cb, sb = math.cos(-ang), math.sin(-ang)  # Oppositechirality on negative-norm 4D subspace!
    c2, s2 = math.cos(2.0 * ang), math.sin(2.0 * ang)
    cx, cy = 242, 204
    pts_null = []
    pts_pos = []
    pts_neg = []
    for r in E8_ROOTS:
        ns = sum(r[idx] ** 2 for idx in range(4)) - sum(r[idx] ** 2 for idx in range(4, 8))
        # Genuine SO(4)_+ x SO(4)_- isometry preserving N_{1,-1} identically:
        rp = [
            r[0] * ca - r[1] * sa,
            r[0] * sa + r[1] * ca,
            r[2] * ca - r[3] * sa,
            r[2] * sa + r[3] * ca,
            r[4] * cb - r[5] * sb,
            r[4] * sb + r[5] * cb,
            r[6] * c2 - r[7] * s2,
            r[6] * s2 + r[7] * c2,
        ]
        x0 = sum(rp[idx] * _U[idx] for idx in range(8))
        y0 = sum(rp[idx] * _V[idx] for idx in range(8))
        px, py = cx + x0 * 88, cy + 6 + y0 * 88
        if abs(ns) < 0.1:
            pts_null.append((px, py))
        elif ns > 0:
            pts_pos.append((px, py))
        else:
            pts_neg.append((px, py))

    # Subtle structural web + layered dots (192 cyan null-cone first, then 24 gold +2 and 24 pink -2 on top)
    for i in range(0, len(pts_null), 6):
        p1, p2 = pts_null[i], pts_null[(i + 17) % len(pts_null)]
        fr.line(p1[0], p1[1], p2[0], p2[1], (18, 34, 62), 1)
    for px, py in pts_null:
        fr.dot(px, py, 3, (34, 211, 238))
    for px, py in pts_neg:
        fr.dot(px, py, 4, (244, 114, 182))
    for px, py in pts_pos:
        fr.dot(px, py, 4, (251, 191, 36))

    # Direction legend badges inside top of left plot
    fr.text(26, 74, "GOLD (+2, D4+): CCW  |  PINK (-2, D4-): CW  |  CYAN (0): SHEAR", (203, 213, 225), 1)

    fr.box(24, 352, 460, 418, (7, 12, 24), (34, 211, 238))
    fr.text(36, 362, "CYAN: 192 NULL-CONE ROOTS N_{1,-1}=0 (80%!)", (34, 211, 238), 2)
    fr.text(36, 382, "GOLD (+2) VS PINK (-2): COUNTER-ROTATING 24-CELLS", (251, 191, 36), 2)
    fr.text(36, 400, "EXACT SPLIT ISOMETRY IN O(4,4) (LEAN MODULE 11)", (148, 163, 184), 1)

    # Right: Conway-Sloane O(8) E8 vs Scalar Z8 Quantization
    fr.box(484, 44, W - 12, 428, (11, 18, 35), (35, 55, 90))
    fr.text_center(716, 54, "LLM / NEURAL 8D QUANTIZATION: Z8 VS E8", (52, 211, 153), 2)

    # Show current 8D weight vector + Z8 error vs E8 error
    vec = [1.65 * math.sin(0.9 * i + 0.22 * k) + 0.55 * math.cos(1.7 * i - 0.15 * k) for i in range(8)]
    qz = [float(math.floor(x + 0.5)) for x in vec]
    qe = e8_quant(vec)
    base_y = 165
    fr.line(505, base_y, 930, base_y, (71, 85, 105), 1)
    fr.text(508, 78, "8D WEIGHT BLOCK SNAPSHOT (CYAN=INPUT, GREEN=E8):", (203, 213, 225), 1)
    for i in range(8):
        bx = 516 + i * 52
        vy = int(vec[i] * 32)
        ey = int(qe[i] * 32)
        zy = int(qz[i] * 32)
        fr.rect(bx, min(base_y, base_y - vy), bx + 11, max(base_y, base_y - vy), (56, 189, 248))
        fr.rect(bx + 13, min(base_y, base_y - zy), bx + 24, max(base_y, base_y - zy), (239, 68, 68))
        fr.rect(bx + 26, min(base_y, base_y - ey), bx + 37, max(base_y, base_y - ey), (52, 211, 153))
        fr.text(bx + 8, base_y + 62, f"W{i}", (148, 163, 184), 1)

    # Benchmark comparison bars
    fr.box(500, 246, W - 24, 342, (7, 12, 24), (45, 65, 95))
    fr.text(512, 256, "10,000,000 VECTORS BENCHMARK (UNIT COVOLUME):", (226, 232, 240), 1)
    fr.text(512, 276, "SCALAR Z8  MSE = 0.08332", (239, 68, 68), 2)
    fr.rect(815, 276, 922, 288, (239, 68, 68))
    fr.text(512, 300, "OPTIMAL E8 MSE = 0.07167 (-13.98%!)", (52, 211, 153), 2)
    fr.rect(815, 300, 907, 312, (52, 211, 153))
    fr.text(512, 322, "CONWAY-SLOANE O(8): 16.67 MVEC/S (5.1X CODEBOOK)", (251, 191, 36), 1)

    fr.box(500, 352, W - 24, 418, (7, 18, 20), (52, 211, 153))
    fr.text(512, 364, "NO LOOKUP TABLES! EXACT D8 U (D8+1/2) PARITY", (52, 211, 153), 2)
    fr.text(512, 388, "IDEAL FOR 2-BIT/4-BIT LLM WEIGHTS & KV-CACHES", (203, 213, 225), 2)
    return fr


# ============================================================================
# 3. Planetary 6DoF Kinematics: Dual Quaternion Blow-Up vs Compact S3xS3 in S7
# ============================================================================
def _pose_prog(idx: int, total: int) -> float:
    # Smooth, pedagogical 3-stage pacing across 180 frames (7.5s at 24fps / 11.2s GIF):
    #   Stage 1 (0..22%): Local scale (1 m -> 1 km) — both methods stable
    #   Stage 2 (22..72%): Slow sweep across FP32 breakdown (1 km -> 100,000 km)
    #   Stage 3 (72..100%): Hold at 100,000 km planetary horizon so viewer clearly compares jitter vs rock-solid S7!
    u = idx / max(1, total - 1)
    if u < 0.76:
        w = u / 0.76
        return 0.5 - 0.5 * math.cos(math.pi * w)
    return 1.0


def anim3_frame(k: int, n: int) -> Frame:
    fr = Frame()
    fr.box(10, 8, W - 10, 36, (14, 24, 46), (45, 75, 120))
    fr.text_center(W // 2, 17, "PLANETARY 6DOF KINEMATICS: DUAL QUAT BLOW-UP VS COMPACT S3xS3 IN S7", (251, 191, 36), 2)

    prog = _pose_prog(k, n)
    log_m = 8.0 * prog  # 1 m -> 100,000,000 m (100,000 km)
    dist_m = 10.0 ** log_m
    dq_log_norm = math.log10(1.0 + 0.25 * (dist_m ** 2))
    # Simulated FP32 position quantization error (24-bit mantissa ~ 1.19e-7 * |t|)
    dq_pos_err_m = (dist_m * 1.192e-7) * (1.0 if log_m < 3.5 else (10.0 ** ((log_m - 3.5) * 0.65)))

    # Left: Orbital Rigid Body Frame with persistent trajectory trails!
    fr.box(12, 44, 472, 428, (11, 18, 35), (35, 55, 90))
    fr.text_center(242, 54, "RIGID POSE HORIZON: 1 M -> 100,000 KM", (56, 189, 248), 2)

    ox, oy = 242, 206
    fr.dot(ox, oy, 17, (37, 99, 235))
    fr.circle_outline(ox, oy, 21, (96, 165, 250), 60, 1)
    for r_orb, lbl in [(56, "100m"), (96, "10km"), (136, "100,000km")]:
        fr.circle_outline(ox, oy, r_orb, (26, 40, 68), 90, 1)
        fr.text(ox + r_orb - 22, oy - 6, lbl, (71, 85, 105), 1)

    # Draw persistent 42-step trajectory history so smooth green orbit vs jagged red FP32 jitter is unmistakable!
    prev_g = None
    prev_r = None
    hist_start = max(0, k - 44)
    for h_i in range(hist_start, k + 1):
        p_h = _pose_prog(h_i, n)
        lm_h = 8.0 * p_h
        ang_h = 2.0 * math.pi * (h_i / n) * 1.35
        rad_h = 52 + 84 * p_h
        gx_h = ox + rad_h * math.cos(ang_h)
        gy_h = oy + rad_h * 0.66 * math.sin(ang_h)
        jit_h = 0.0 if lm_h < 3.6 else (lm_h - 3.6) * 4.8
        rx_h = gx_h + jit_h * math.sin(h_i * 1.9)
        ry_h = gy_h + jit_h * math.cos(h_i * 2.7)
        if prev_g is not None:
            fr.line(prev_r[0], prev_r[1], rx_h, ry_h, (185, 45, 55), 2)
            fr.line(prev_g[0], prev_g[1], gx_h, gy_h, (36, 168, 122), 2)
        prev_g = (gx_h, gy_h)
        prev_r = (rx_h, ry_h)

    ang = 2.0 * math.pi * (k / n) * 1.35
    sx, sy = prev_g
    jx, jy = prev_r
    head_jit = 0.0 if log_m < 3.6 else (log_m - 3.6) * 0.22 * math.sin(k * 2.3)

    # Dual quaternion spacecraft (red: wobbles & drifts once ||q_d||^2 blows up!)
    fr.dot(jx, jy, 7, (239, 68, 68))
    fr.line(jx, jy, jx + 24 * math.cos(ang + math.pi / 2 + head_jit), jy + 24 * math.sin(ang + math.pi / 2 + head_jit), (239, 68, 68), 2)

    # Compact S3xS3 bi-rotor spacecraft (emerald: locked on smooth trajectory!)
    fr.dot(sx, sy, 8, (52, 211, 153))
    fr.line(sx, sy, sx + 26 * math.cos(ang + math.pi / 2), sy + 26 * math.sin(ang + math.pi / 2), (52, 211, 153), 3)

    if log_m < 3.6:
        stage_txt, stage_col = "LOCAL SCALE (< 4 KM): BOTH STABLE", (56, 189, 248)
    else:
        stage_txt, stage_col = f"PLANETARY SCALE: DUAL QUAT JITTER = {dq_pos_err_m:.1f} M!", (239, 68, 68)
    fr.text(26, 74, stage_txt, stage_col, 2)

    fr.box(24, 348, 460, 418, (7, 12, 24), (251, 191, 36))
    km_str = f"{dist_m:,.0f} M" if dist_m < 1000.0 else f"{dist_m / 1000.0:,.1f} KM"
    fr.text(36, 357, f"HORIZON |T| = {km_str} (10^{log_m:.1f} M)", (251, 191, 36), 2)
    fr.text(36, 378, "RED: DUAL QUAT (||Q_D||^2 = |T|^2/4 -> FP32 JITTER)", (239, 68, 68), 1)
    fr.text(36, 396, "GREEN: S3xS3 BI-ROTOR (UNIT S7, 0 JITTER, 0 TRIG)", (52, 211, 153), 1)

    # Right: Live State Norm Oscilloscope
    fr.box(484, 44, W - 12, 428, (11, 18, 35), (35, 55, 90))
    fr.text_center(716, 54, "STATE NORM LOG10(||POSE||^2) OSCILLOSCOPE", (52, 211, 153), 2)

    gx0, gy0, gw, gh = 516, 82, 404, 246
    fr.box(gx0, gy0, gx0 + gw, gy0 + gh, (6, 10, 20), (51, 65, 85))
    for grid_i in range(1, 4):
        yy = gy0 + (gh * grid_i) // 4
        fr.line(gx0, yy, gx0 + gw, yy, (20, 30, 50), 1)

    # FP32 24-bit mantissa ceiling threshold line (~ 10^7)
    y_fp32 = gy0 + gh - 22 - int((7.2 / 18.0) * (gh - 52))
    for x_dash in range(gx0 + 6, gx0 + gw - 8, 12):
        fr.line(x_dash, y_fp32, x_dash + 6, y_fp32, (251, 191, 36), 1)
    fr.text(gx0 + 12, y_fp32 - 14, "FP32 MANTISSA STARVATION LIMIT (10^7)", (251, 191, 36), 1)

    prev_dq = None
    prev_s7 = None
    for s in range(k + 1):
        u_x = s / max(1, n - 1)
        p_s = _pose_prog(s, n)
        lm = 8.0 * p_s
        ly = math.log10(1.0 + 0.25 * (10.0 ** (2.0 * lm)))
        px = gx0 + int(u_x * (gw - 8)) + 4
        py_dq = gy0 + gh - 22 - int((ly / 18.0) * (gh - 52))
        py_s7 = gy0 + gh - 22
        if prev_dq:
            fr.line(prev_dq[0], prev_dq[1], px, py_dq, (239, 68, 68), 3)
            fr.line(prev_s7[0], prev_s7[1], px, py_s7, (52, 211, 153), 3)
        prev_dq = (px, py_dq)
        prev_s7 = (px, py_s7)

    fr.dot(prev_dq[0], prev_dq[1], 5, (239, 68, 68))
    fr.dot(prev_s7[0], prev_s7[1], 5, (52, 211, 153))

    dq_stat = "STABLE" if dq_log_norm < 7.0 else "BLOW-UP!"
    fr.text(gx0 + 12, gy0 + 8, f"DUAL QUAT LOG10(||Q_D||^2) = {dq_log_norm:5.2f} ({dq_stat})", (239, 68, 68), 2)
    fr.text(gx0 + 12, gy0 + gh - 18, "S3xS3 IN S7: N_{1,1} = 1.000000 (FLAT = 0 DRIFT)", (52, 211, 153), 1)

    fr.box(500, 352, W - 24, 418, (7, 18, 20), (52, 211, 153))
    fr.text(512, 364, "199.08 MPOSE/S (2.18X FASTER THAN TRIG SE(3))", (52, 211, 153), 2)
    fr.text(512, 388, "EXACT CAYLEY ENCODE/DECODE (LEAN MODULE 10)", (203, 213, 225), 2)
    return fr


# ============================================================================
# 4. GPU Shader Stress Test: 7D Split-Octonion Light-Cone (0 NaN)
# ============================================================================
def anim4_frame(k: int, n: int) -> Frame:
    fr = Frame()
    fr.box(10, 8, W - 10, 36, (14, 24, 46), (45, 75, 120))
    fr.text_center(W // 2, 17, "GPU SHADER STRESS TEST: 7D SPLIT-OCTONION LIGHT-CONE (0 NAN / 813 MINV/S)", (244, 114, 182), 2)

    t = 2.0 * math.pi * k / n
    sweep = 0.55 * math.sin(t)

    # Left: Naive 1 / N_{1,-1}(x) shader field with NaN fireflies along light-cone cross
    fr.box(12, 44, 472, 428, (11, 18, 35), (120, 40, 60))
    fr.text_center(242, 54, "NAIVE CAYLEY-DICKSON: X_BAR / N_{1,-1}(X)", (239, 68, 68), 2)

    sx0, sy0, sw, sh = 42, 78, 400, 256
    dx0 = 518
    fr.box(484, 44, W - 12, 428, (11, 18, 35), (35, 95, 80))
    fr.text_center(716, 54, "DIPOLAR REGULARIZER: N/(N^2+EPS^2) X_BAR", (52, 211, 153), 2)

    eps2 = 0.035
    step = 4
    for py in range(0, sh, step):
        v = (py - sh * 0.5) / (sh * 0.42)
        for px in range(0, sw, step):
            u = (px - sw * 0.5) / (sw * 0.42) + sweep * 0.35
            # Split norm N_{1,-1} = u^2 - v^2 (vanishes on diagonal light-cone u = +-v!)
            n_split = u * u - v * v
            # Left naive pixel
            if abs(n_split) < 0.055:
                # Flashing NaN/Inf firefly band!
                flash = ((px + py + k * 7) // 4) % 2 == 0
                ncol = (255, 50, 190) if flash else (255, 255, 255)
            else:
                val = max(-3.0, min(3.0, 0.4 / n_split))
                if val >= 0:
                    c_int = int(min(255, 40 + 70 * val))
                    ncol = (20, c_int // 2, c_int)
                else:
                    c_int = int(min(255, 40 + 70 * (-val)))
                    ncol = (c_int, 35, 65)
            fr.rect(sx0 + px, sy0 + py, sx0 + px + step, sy0 + py + step, ncol)

            # Right dipolar pixel: smooth, bounded <= 1/(2*eps), zero fireflies!
            d_val = n_split / (n_split * n_split + eps2)
            norm_d = d_val / (0.5 / math.sqrt(eps2))  # in [-1, 1]
            if norm_d >= 0:
                dcol = (int(18 + 34 * norm_d), int(60 + 165 * norm_d), int(95 + 145 * norm_d))
            else:
                an = -norm_d
                dcol = (int(30 + 135 * an), int(45 + 70 * an), int(95 + 150 * an))
            fr.rect(dx0 + px, sy0 + py, dx0 + px + step, sy0 + py + step, dcol)

    fr.box(24, 352, 460, 418, (24, 8, 16), (239, 68, 68))
    fr.text(36, 364, "2,500,000 / 10,000,000 NAN & INF FAILURES!", (239, 68, 68), 2)
    fr.text(36, 388, "CORRUPTS GPU WARPS ON 7D CONE N1(A) = N1(B)", (244, 114, 182), 1)

    fr.box(500, 352, W - 24, 418, (7, 18, 20), (52, 211, 153))
    fr.text(512, 364, "0 / 10,000,000 NAN! |SCALE| <= 1 / (2*EPS)", (52, 211, 153), 2)
    fr.text(512, 388, "EXACT MOUFANG CANCEL: (X*Y)*INV(Y)+R*X = X", (203, 213, 225), 2)
    return fr


# ============================================================================
# 5. 64D Strategic Tensor Board, 3-Ply Pin Torsion & Moufang Loop Cipher
# ============================================================================
def anim5_frame(k: int, n: int) -> Frame:
    fr = Frame()
    fr.box(10, 8, W - 10, 36, (14, 24, 46), (45, 75, 120))
    fr.text_center(W // 2, 17, "64D (8x8) STRATEGIC TENSOR BOARD, PIN TORSION & MOUFANG LOOP CIPHER", (167, 139, 250), 2)

    t = 2.0 * math.pi * k / n

    # Left: 8x8 = 64D Strategic Manifold Board
    fr.box(12, 44, 472, 428, (11, 18, 35), (35, 55, 90))
    fr.text_center(242, 54, "8x8 = 64D BOARD: ISOMETRY & 3-PLY PIN RAYS", (167, 139, 250), 2)

    bx, by, cell = 94, 78, 34
    for r in range(8):
        for c in range(8):
            v = math.sin(0.8 * r + 0.65 * c + t) * math.cos(0.45 * r - 0.75 * c + t)
            if v >= 0:
                col = (int(18 + 38 * v), int(85 + 130 * v), int(145 + 105 * v))
            else:
                av = -v
                col = (int(75 + 145 * av), int(38 + 55 * av), int(135 + 110 * av))
            fr.rect(bx + c * cell, by + r * cell, bx + c * cell + cell - 3, by + r * cell + cell - 3, col)

    # Animated 3-ply tactical pin/X-ray triad overlay across 3 squares
    p_a = (bx + 1 * cell + 15, by + 6 * cell + 15)
    p_b = (bx + 4 * cell + 15, by + 3 * cell + 15)
    p_c = (bx + 6 * cell + 15, by + 1 * cell + 15)
    fr.line(p_a[0], p_a[1], p_b[0], p_b[1], (251, 191, 36), 3)
    fr.line(p_b[0], p_b[1], p_c[0], p_c[1], (244, 114, 182), 3)
    for pt in (p_a, p_b, p_c):
        fr.dot(pt[0], pt[1], 6, (255, 255, 255))

    torsion_val = 2.0 + 1.8 * math.sin(t * 2.0)
    fr.box(24, 356, 460, 418, (7, 12, 24), (167, 139, 250))
    fr.text(36, 366, "64D UNIT ISOMETRY: SUM N(U_R * B_R) = 8.000000", (56, 189, 248), 2)
    fr.text(36, 388, f"3-PLY PIN TORSION ||[A,B,C]||^2 = {torsion_val:.4f}", (251, 191, 36), 2)

    # Right: Bilateral Moufang Cipher & 16D Sedenion Shield
    fr.box(484, 44, W - 12, 428, (11, 18, 35), (35, 55, 90))
    fr.text_center(716, 54, "MOUFANG CIPHER & 16D SEDENION ZERO-DIVISORS", (52, 211, 153), 2)

    mid_y = 175
    fr.line(506, mid_y, 932, mid_y, (71, 85, 105), 1)
    fr.text(510, 76, "BLUE=PLAINTEXT M | PINK=CIPHER (K*M)*K | GREEN=DECRYPTED:", (203, 213, 225), 1)
    for ch_i in range(8):
        plain = 0.85 * math.sin(0.85 * ch_i + 0.5)
        ciph = 0.92 * math.cos(1.6 * ch_i + 2.0 * t)
        rec = plain
        xb = 516 + ch_i * 52
        for dx, val, col in [(0, plain, (56, 189, 248)), (13, ciph, (244, 114, 182)), (26, rec, (52, 211, 153))]:
            bh = int(abs(val) * 72)
            y0 = mid_y - bh if val >= 0 else mid_y
            fr.rect(xb + dx, y0, xb + dx + 10, y0 + max(2, bh), col)

    fr.box(500, 262, W - 24, 342, (18, 10, 26), (244, 114, 182))
    fr.text(512, 272, "MULTI-ROUND TRAPDOOR: E4*(E2*E1) != (E4*E2)*E1", (244, 114, 182), 2)
    fr.text(512, 294, "DEFEATS LINEAR KEY COLLAPSE ACROSS ROUNDS!", (226, 232, 240), 1)
    fr.text(512, 314, "MOUFANG DECRYPT D_K(E_K(M)) = M (ERR = 0.00E+00)", (52, 211, 153), 2)

    fr.box(500, 352, W - 24, 418, (7, 18, 20), (52, 211, 153))
    fr.text(512, 364, "16D SEDENION WALL: (E1+E10)*(E4-E15) = 0", (251, 191, 36), 2)
    fr.text(512, 388, "16D DIPOLAR SHIELD: 0 NAN ACROSS ZERO DIVISORS!", (52, 211, 153), 2)
    return fr


if __name__ == "__main__":
    encode_video_and_gif("01_fano_plane_and_s7_hopf_hinge", anim1_frame, 96)
    encode_video_and_gif("02_e8_240_lightcone_and_ai_quantizer", anim2_frame, 96)
    encode_video_and_gif("03_planetary_6dof_birotor_vs_dual_quat", anim3_frame, 180)
    encode_video_and_gif("04_split_octonion_lightcone_zero_nan_shader", anim4_frame, 72)
    encode_video_and_gif("05_64d_strategic_board_and_moufang_cipher", anim5_frame, 72)
    print("All 5 full-width 960x440 HD animations generated successfully.")
