"""Potret tokoh wajah_<id>.png (320x64: biasa senyum sedih marah kaget) dan lembar gerak laku_*.png pendamping.
`python tools/cerita_wajah.py [folder_lembar_kontak] [id ...]`. Titik nol kepala = tengah di antara dua mata (s.at)."""
import math
import sys
import numpy as np
from PIL import Image
import palette
from palette import ART, RAMP, _r

RAMP.update({k: _r(v) for k, v in {      # ramp khusus potret; didaftarkan sebelum make_chars membaca RAMP
    "k_terang": "4a2a45 9a5a6c d48c86 f3c3aa fde3cc fff6e6",
    "k_sawo":   "3a1a26 74382f a8603c cf8a56 e8b07a f8d4a2",
    "k_gelap":  "2c1420 5a2a2a 8a4a34 b26e48 cf9468 ecbd92",
    "k_es":     "2c3a70 6478b4 9db4dc cfe0f2 e8f3fb ffffff",
    "k_arwah":  "0c2a3a 1c5058 34807c 62b09c 9cd8ba dcf8dc",
    "r_perak":  "2e3454 545e80 8791ac b4bfcf dbe3e9 ffffff",
    "r_salju":  "3a4a86 7088c0 a4bce2 d3e2f5 f0f7fd ffffff",
    "r_biru":   "080a20 121836 1e2850 304274 5068a0 94aeda",
    "malam":    "0a0e2a 141c48 22306a 34488c 5470b4 8ca8dc",
    "bata":     "340e22 64182a 9a2c30 c84a38 e6785a f8b48a",
    "r_gema":   "2c4256 4c6a7c 7898a0 a4c0bc cce0d4 f2fcf0",
    "bibir":    "4a1428 84283c b8444c dc6e66 f29c8c ffd0bc",
}.items()})
import make_chars as mc                  # noqa: E402
from make_chars import C, NAMES, grow, shift   # noqa: E402

RAUT = ["biasa", "senyum", "sedih", "marah", "kaget"]


def lengkung(pts, tutup=True, n=6):
    """Catmull-Rom; titik (x, y, 1) menjadi sudut tajam."""
    q = [p[:2] for p in pts for _ in range(2 if len(p) > 2 else 1)]
    if not tutup:
        q = [q[0]] + q + [q[-1]]
    o, m = [], len(q)
    for i in range(m if tutup else m - 3):
        a, b, c, d = (np.array(q[(i + k) % m], float) for k in range(4))
        for t in np.arange(n) / n:
            o.append(tuple(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3)))
    return o if tutup else o + [q[-1]]


class P(C):
    def __init__(s, raut):
        super().__init__(64, 64)
        s.raut, s.kulit, s.o = raut, "skin", (0, 0)

    def at(s, x, y):
        s.o = (x, y)

    def g(s, pts):
        return [(p[0] + s.o[0], p[1] + s.o[1], *p[2:]) for p in pts]

    # --- bentuk
    def cel(s, pts, ramp, base=3, sh=(2, 1), hl=1, line=2, keras=False):
        """Bidang datar: bayangan tegas di sisi kanan bawah selebar sh, terang tipis di kiri atas."""
        p = s.g(pts)
        m = s.mask([q[:2] for q in p] if keras else lengkung(p))
        idx = np.full(m.shape, base)
        if sh[0] or sh[1]:
            idx[m & ~shift(m, -sh[1], -sh[0])] = base - 1
        if hl:
            idx[m & ~shift(m, hl, hl)] = base + 1
        s.paint(m, ramp, idx, line=line)
        return m

    def lok(s, pts, r0, r1, ramp, top=4, line=2, dim=0, mid=None):
        """Helai rambut meruncing."""
        q = lengkung(s.g(pts), False, 5)
        t = np.linspace(0, 1, len(q))
        rad = r0 + (r1 - r0) * t if mid is None else np.interp(t, [0, .45, 1], [r0, mid, r1])
        s.tube(q, list(rad), ramp, top=top, line=line, dim=dim)

    def grs(s, pts, ramp, i, tutup=False):
        """Garis satu piksel melengkung."""
        q = lengkung(s.g(pts), tutup, 5) if len(pts) > 2 else s.g(pts)
        for a, b in zip(q, q[1:]):
            s.seg(a, b, ramp, i)

    def dot(s, pts, ramp, i, **k):
        s.px(s.g(pts), ramp, i, **k)

    def ubah(s, m, d, lo=1, hi=5):
        s.i[m] = np.clip(s.i[m] + d, lo, hi)

    def ada(s, *ramp):
        return np.isin(s.r, [NAMES.index(r) for r in ramp])

    def kilau(s, ramp, y, k=.05, tebal=1.6, x0=-10, x1=6, d=1):
        """Pita kilap rambut bergerigi."""
        X, Y = s.X - s.o[0], s.Y - s.o[1]
        g = np.array([0, 1, 0, 2, 1, 0, 1])[(s.X.astype(int)) % 7]
        s.ubah(s.ada(ramp) & (abs(Y - y - k * X * X - g * .8) < tebal) & (X > x0) & (X < x1) & (s.i > 1), d, hi=4 + (d > 1))

    # --- kepala
    def leher(s, w=4.5, y=48):
        ox, oy = s.o
        s.cel([(-w + 1, 6), (-w + 1, y - oy + 3), (w + 1, y - oy + 3), (w + 1, 6)], s.kulit, 3, sh=(3, 0), hl=0, keras=True)

    def muka(s, w=10.5, dagu=14, rahang=.68, lancip=2.5, dahi=14, pipi=0.):
        """Tiga perempat menghadap kanan. rahang 0..1 = lebar rahang, lancip = lebar dagu."""
        j = w * rahang
        m = s.cel([(-w, -5), (-w - pipi, 3), (-j - .6, dagu - 5.2), (1 - lancip, dagu - .4), (1 + lancip, dagu - .4), (j + 1.4, dagu - 5.6), (w + pipi, 2.4),
                   (w, -5), *([(w * .7, -dahi + 2), (0, -dahi), (-w * .7, -dahi + 2)] if dahi < 16 else [(w * .86, -dahi + 6), (w * .5, -dahi + 1.4), (0, -dahi), (-w * .5, -dahi + 1.4), (-w * .86, -dahi + 6)])], s.kulit, 4, sh=(2, 1), hl=0, line=3)
        s.wajah = m
        return m

    def telinga(s, x=-11, y=1.5, r=2.4, h=3.6):
        s.ell(s.o[0] + x, s.o[1] + y, r, h, s.kulit, line=1)
        s.dot([(x, y - 1), (x, y), (x + .5, y + 1)], s.kulit, 2)

    def teduh(s, *rambut, d=2):
        """Rambut menjatuhkan bayangan ke kulit di bawahnya."""
        m = s.ada(*rambut)
        for k in range(1, d + 1):
            n = shift(m, k, min(k, 1)) & s.ada(s.kulit) & (s.i > 3) & s.wajah
            s.i[n] = 3

    def mata(s, y=0, w=7, h=6, iris="blue", jarak=3, alis="hair", ai=1, tebal=1, tinggi=4, lentik=True, bentuk=None, lirik=0, sipit=0, warna_bulu="hair",
             galak=0, kiri=None):
        """Sepasang mata dan alis. bentuk/kiri menimpa raut (kiri hanya untuk mata kiri layar): buka tutup ceria."""
        r = s.raut
        gambar = {"senyum": "ceria"}.get(r, "buka") if bentuk is None else bentuk
        for sisi in (-1, 1):
            b = kiri if kiri and sisi < 0 else gambar
            ww = w - (1 if sisi > 0 and w > 5 else 0)           # mata jauh lebih sempit
            hh = h + (1 if r == "kaget" and b == "buka" else 0) - (sipit if r != "kaget" else 0) - (1 if r in ("sedih", "marah") and h > 3 else 0)
            x0 = 1 + sisi * jarak + (0 if sisi > 0 else -1)
            X = lambda u: x0 + sisi * u
            atas = y - hh / 2 + (.5 if r in ("sedih", "marah") else 0)
            t = []
            for u in range(ww):
                f = u / max(ww - 1, 1)
                q = (1 if u == 0 and hh > 2 else 0) + (1 if u == ww - 1 and hh > 3 else 0)
                if r == "sedih":
                    q += round(1.5 * f)
                elif r == "marah":
                    q += round(1.7 * (1 - f))
                elif galak:
                    q += round(galak * (1 - f))
                t.append(q)
            if b == "ceria":
                c = [2, 1, 0, 0, 0, 1, 2, 3] if ww > 5 else [1, 0, 0, 1, 2]
                L = [(X(u), y + c[u]) for u in range(ww)]
                s.dot(L, warna_bulu, 0)
                s.dot([(a, q + 1) for a, q in L[1:-1]] if lentik else [], s.kulit, 2)
                if lentik:
                    s.dot([(X(ww - 1), y + c[ww - 1] - 1), (X(ww), y + c[ww - 1] - 1)], warna_bulu, 0)
            elif b == "tutup":
                c = [0, 1, 2, 2, 2, 1, 0] if ww > 5 else [0, 1, 1, 1, 0]
                s.dot([(X(u), y + c[u]) for u in range(ww)], warna_bulu, 0)
                if lentik:
                    s.dot([(X(ww - 2), y + 3), (X(ww), y + 1)], warna_bulu, 1)
            else:
                iw = max(2, round(ww * .62)) - (1 if r == "kaget" and ww > 5 else 0)
                xs = sorted(X(u) for u in range(ww))
                pusat = (xs[0] + xs[-1]) / 2 + .5 + lirik
                ix0 = math.floor(pusat - iw / 2 + .5)
                for u in range(ww):
                    x, a, z = X(u), t[u], hh - 1 - (1 if u in (0, ww - 1) and hh > 3 else 0)
                    for q in range(a, z + 1):
                        k = round(x) - ix0
                        baris = (q - 0) / max(hh - 1, 1)
                        if 0 <= k < iw:
                            i = 1 if baris < .34 else 2 if baris < .67 else 4
                            if 0 < k < iw - 1 and .2 < baris < .72 or (iw == 2 and k == 1 and baris < .7):
                                i = 0
                            s.dot([(x, atas + q)], iris, i)
                        else:
                            s.dot([(x, atas + q)], "white", 3 if q == a else 5)
                    s.dot([(x, atas + a - 1)], warna_bulu, 0)
                    if lentik and u >= ww * .55:
                        s.dot([(x, atas + a)], warna_bulu, 0)
                    if u >= ww // 2 and hh > 3:
                        s.dot([(x, atas + z + 1)], s.kulit, 2)
                if lentik:
                    s.dot([(X(ww), atas + t[-1] - 1), (X(ww), atas + t[-1]), (X(ww + 1), atas + t[-1] - 2)], warna_bulu, 0)
                hy = atas + max(t[ww // 2], 0) + (1 if lentik and hh > 4 else 0)
                s.dot([(ix0, hy)] + ([(ix0 + 1, hy), (ix0, hy + 1)] if hh > 5 else []), "white", 5)
                if hh > 5:
                    s.dot([(ix0 + iw - 1, atas + hh - 2)], "white", 5)
            # alis
            if tebal:
                n = ww + 1
                dy = {"biasa": (0, 0), "senyum": (-1, 0), "sedih": (-2, 1), "marah": (2, -1), "kaget": (-2, -2)}[r]
                A = []
                for u in range(n):
                    f = u / (n - 1)
                    A.append((X(u - .4), y - h / 2 - tinggi + dy[0] * (1 - f) + dy[1] * f - (1 if .25 < f < .8 and r != "marah" else 0) + (galak * .6 * (1 - f))))
                s.dot(A, alis, ai)
                if tebal > 1:
                    s.dot([(a, q + 1) for a, q in A[:-2]], alis, ai)
                if tebal > 2:
                    s.dot([(a, q - 1) for a, q in A[1:-1]], alis, ai + 1)

    def hidung(s, y=5, besar=0):
        s.dot([(2, y - 1), (3, y)] if not besar else [(2, y - 3), (3, y - 2), (3, y - 1), (4, y)], s.kulit, 3)
        s.dot([(1, y + 1), (2, y + 1)] if not besar else [(0, y + 1), (1, y + 2), (2, y + 2), (3, y + 1)], s.kulit, 2)
        s.dot([(1, y)] if not besar else [(1, y - 1), (1, y), (2, y)], s.kulit, 5)

    def mulut(s, y=9, w=5, bibir=None, tawa=False, bentuk=None):
        """bibir = ramp warna bibir. tawa = senyum terbuka bergigi."""
        b = bentuk or {"biasa": "lurus", "senyum": "tawa" if tawa else "naik", "sedih": "turun", "marah": "geram", "kaget": "bulat"}[s.raut]
        x, a = 1 - w // 2, w // 2
        L = [(x + k, y) for k in range(w)]
        k1 = s.kulit
        if b == "lurus":
            s.dot(L, k1, 1)
            s.dot([L[-1]], k1, 2)
        elif b == "naik":
            s.dot(L[1:-1], k1, 1)
            s.dot([(L[0][0], y - 1), (L[-1][0], y - 1), (L[-1][0] + 1, y - 2)], k1, 1)
        elif b == "miring":
            s.dot(L[:-1], k1, 1)
            s.dot([(L[-1][0], y - 1), (L[-1][0] + 1, y - 2)], k1, 1)
        elif b == "turun":
            s.dot(L[1:-1], k1, 1)
            s.dot([(L[0][0], y + 1), (L[-1][0], y + 1)], k1, 1)
        elif b == "tawa":
            s.dot([(L[0][0] - 1, y - 2)] + [(p[0], y - 1) for p in L] + [(L[-1][0] + 1, y - 2)], k1, 1)
            s.dot([(p[0], y) for p in L], "white", 5)
            s.dot([(p[0], y + 1) for p in L[:]], "bibir", 1)
            s.dot([(p[0], y + 2) for p in L[1:-1]], "bibir", 3)
            s.dot([(L[0][0], y + 1), (L[-1][0], y + 1), (L[0][0], y), (L[-1][0], y)], k1, 1)
            s.dot([(p[0], y + 3) for p in L[1:-1]], k1, 1)
            return
        elif b == "geram":
            s.dot([(p[0], y - 1) for p in L[1:]], k1, 1)
            s.dot([(p[0], y) for p in L], "white", 4)
            s.dot([(x + 1, y), (x + 3, y)] if w > 4 else [], "white", 2)
            s.dot([(L[0][0], y), (L[-1][0] + 1, y)], k1, 1)
            s.dot([(p[0], y + 1) for p in L], k1, 1)
        elif b == "teriak":
            s.cel([(x, y - 2), (x + w, y - 2), (x + w, y + 3), (x, y + 3)], "bibir", 1, hl=0, line=3, keras=True)
            s.dot([(x + k, y - 2) for k in range(w)], "white", 5)
            s.dot([(x + k, y + 2) for k in range(1, w - 1)], "bibir", 3)
        elif b == "bulat":
            s.dot([(0, y - 1), (1, y - 1), (2, y - 1), (0, y + 2), (1, y + 2), (2, y + 2), (-1, y), (-1, y + 1), (3, y), (3, y + 1)], k1, 1)
            s.dot([(0, y), (1, y), (2, y)], "bibir", 0)
            s.dot([(0, y + 1), (1, y + 1), (2, y + 1)], "bibir", 2)
        if bibir and b != "bulat":
            yy = y + (2 if b == "geram" else 1)
            s.dot([(p[0], yy) for p in L[1:-1]], bibir, 3)
            s.dot([(1, yy)], bibir, 4)
            if b in ("lurus", "naik", "miring", "turun"):
                s.dot([(p[0], y - 1) for p in L[1:-1]], bibir, 3)
                s.dot(L[1:-1], bibir, 1)

    def pipi(s, y=5, x=7, kuat=1, ramp="peach"):
        """Rona pipi berupa garis miring."""
        for c in (-x, x + 1):
            for k in range(-1, 2):
                s.dot([(c + k * 2, y), (c + k * 2 - 1, y + 1)], ramp, 4 if kuat < 2 else 3)
            if kuat > 1:
                s.dot([(c + k, y + 2) for k in (-2, 0)], ramp, 4)

    def tetes(s, pts, ramp="ice"):
        """Air mata atau keringat."""
        for x, y in pts:
            s.dot([(x, y - 1)], ramp, 4)
            s.dot([(x, y), (x, y + 1), (x - 1, y + 1)], ramp, 5)
            s.dot([(x + 1, y + 1), (x, y + 2), (x + 1, y)], ramp, 2)

    # --- badan (x terhadap tengah, y mutlak): panggil at(32, 0) dulu
    def bahu(s, w, y, ramp, base=3, kiri=0, naik=0):
        return s.cel([(-w + kiri, 66, 1), (-w + 1 + kiri, y + 9), (-w + 6 + kiri, y + 3 - naik), (-6, y), (6, y), (w - 6, y + 3 - naik), (w - 1, y + 9), (w, 66, 1)], ramp, base, sh=(3, 1))

    def kerah(s, trim, y=46, yb=64, dalam="white", w=3.4, bi=3):
        """Kerah silang: kiri menutup kanan."""
        if dalam:
            s.cel([(-5, y), (6, y), (1, yb - 4)], dalam, 4, sh=(1, 0), hl=0, keras=True)
        s.cel([(5, y - 1), (5 + w, y), (-1 + w, yb), (-3, yb)], trim, bi, sh=(1, 0), hl=0, keras=True)
        s.cel([(-5 - w + 1, y), (-4, y - 1), (8, yb + 4), (4 - w + 1, yb + 4)], trim, bi, sh=(1, 0), hl=1, keras=True)

    def lipat(s, L, ramp, i=1):
        for p in L:
            s.grs(p, ramp, i)


# ============================================================ tokoh
def geser(s, r, x=32, y=29):
    s.at(x + {"kaget": -1}.get(r, 0), y + {"sedih": 1, "marah": 1, "kaget": -1}.get(r, 0))


def kau(s, r):
    s.at(32, 0)
    s.lok([(-17, 66), (17, 41)], 2.2, 2.2, "blue")                  # sarung dan gagang di punggung
    s.lok([(17, 41), (24, 35)], 1.5, 1.7, "bata")
    s.lok([(15, 38), (20, 44)], 1.3, 1.3, "gold")
    geser(s, r)
    s.lok([(-3, -18), (-14, -17), (-20, -8), (-24, -9)], 1.6, .8, "cloth_r")      # pita
    s.lok([(-3, -17), (-15, -12), (-17, -2), (-21, 3)], 1.7, .7, "cloth_r")
    s.cel([(-13, -6), (-14, 6), (-13, 18), (-9, 24), (9, 24), (14, 17), (13, 4), (12, -8), (0, -15)], "hair", 2, hl=0)
    s.leher()
    s.at(32, 0)
    s.bahu(24, 46, "white")
    s.kerah("blue")
    s.lipat([[(-16, 56), (-14, 60), (-15, 64)], [(16, 55), (14, 60), (15, 64)], [(-10, 52), (-6, 58)]], "white", 2)
    geser(s, r)
    s.muka(rahang=.66)
    s.ell(s.o[0], s.o[1] - 19.5, 5.4, 5, "hair", top=4)               # gelung
    s.cel([(-12, 0), (-12, -8), (-7, -15), (0, -17), (7, -15), (12, -8), (12, -1), (10, -6), (4, -9), (-4, -9), (-10, -5)], "hair", 2)
    for a in ([(-2, -14), (-6, -9), (-7, -3)], [(0, -14), (-1, -9), (-3, -5)], [(1, -14), (4, -9), (8, -4)], [(3, -14), (9, -9), (11, -2)]):
        s.lok(a, 2.6, .6, "hair")
    s.lok([(-9, -10), (-12.4, -1), (-12, 9), (-13, 17)], 2.4, .7, "hair")
    s.lok([(9, -10), (12.4, -1), (12, 8), (13, 15)], 2.2, .7, "hair")
    s.lok([(-3.4, -16), (0, -15.4), (3.4, -16)], 1.5, 1.5, "gold", top=5)
    s.kilau("hair", -11, .06)
    s.teduh("hair")
    s.mata(w=6, h=5, iris="blue", tinggi=3, lentik=False, bentuk="buka" if r == "senyum" else None)
    s.hidung()
    s.mulut(w=5)
    if r == "senyum":
        s.pipi()
    if r == "sedih":
        s.tetes([(-7, 5)])
    if r == "kaget":
        s.tetes([(10, -4)])


def laras(s, r):
    s.kulit = "k_terang"
    R = "hair"
    geser(s, r, 31, 29)
    s.at(s.o[0] + (1 if r == "senyum" else 0), s.o[1])
    # rambut ikal besar jatuh ke bahu kiri
    s.cel([(-13, -8), (-17, 2), (-15, 12), (-21, 20), (-18, 30), (-10, 34), (-3, 27), (8, 22), (14, 14), (12, 4), (14, -6), (2, -16)], R, 2, hl=0)
    s.leher(4, 47)
    s.at(32, 0)
    s.cel([(-20, 66, 1), (-18, 55), (-12, 50), (-5, 48), (6, 48), (13, 50), (19, 55), (21, 66, 1)], s.kulit, 4, sh=(3, 1))   # bahu terbuka
    s.grs([(-6, 52), (-2, 54), (0, 53)], s.kulit, 3)
    s.grs([(8, 52), (4, 54), (2, 53)], s.kulit, 2)
    s.cel([(-14, 66), (-11, 55), (-4, 58), (1, 60), (6, 58), (12, 55), (15, 66)], "cloth_r", 2, hl=0, keras=True)
    s.grs([(-11, 55), (-4, 58), (1, 60), (6, 58), (12, 55)], "gold", 4)
    s.grs([(-11, 56), (-4, 59), (1, 61), (6, 59), (12, 56)], "gold", 2)
    s.cel([(-26, 66, 1), (-24, 56), (-17, 50), (-9, 48), (-8, 52), (-12, 58), (-6, 66, 1)], "bata", 3)     # selendang
    s.cel([(27, 66, 1), (25, 56), (18, 50), (10, 48), (9, 52), (13, 58), (4, 66, 1)], "bata", 3)
    s.grs([(-9, 49), (-10, 54), (-10, 59), (-5, 65)], "gold", 4)
    s.grs([(10, 49), (11, 54), (11, 59), (4, 65)], "gold", 4)
    s.lipat([[(-20, 58), (-18, 65)], [(24, 59), (22, 65)], [(15, 52), (17, 57), (15, 65)]], "bata", 1)
    for x, y in ((19, 55), (20, 62), (-16, 55), (-21, 61)):                  # sulam lentera
        s.dot([(x, y - 1), (x - 1, y), (x + 1, y), (x, y + 1)], "gold", 3)
    geser(s, r, 31, 29)
    s.at(s.o[0] + (1 if r == "senyum" else 0), s.o[1])
    s.muka(w=10, rahang=.6, lancip=1.6)
    # sanggul samping, tusuk emas, lentera mungil
    for a in range(5):
        t = -2.35 + a * .42
        s.lok([(8, -13), (8 + 15 * math.cos(t), -13 + 13 * math.sin(t))], .8, .9, "gold", top=5)
        s.ell(s.o[0] + 8 + 16 * math.cos(t), s.o[1] - 13 + 13.5 * math.sin(t), 1.6, 1.6, "bata" if a % 2 else "gold")
    s.ell(s.o[0] + 9, s.o[1] - 14, 7, 6, R, top=4)
    s.grs([(5, -15), (9, -18), (13, -15), (11, -12), (8, -14)], R, 1)
    s.cel([(-12, 2), (-13, -7), (-8, -15), (1, -17), (9, -14), (12, -7), (11.6, 0), (9, -7), (3, -12), (-3, -8), (-9, -3)], R, 2)
    s.lok([(3, -14), (-4, -12), (-9, -6), (-10, 0)], 3.2, .8, R)
    s.lok([(3, -14), (-2, -10), (-6, -6), (-8, -3)], 2.4, .5, R)
    s.lok([(3, -14), (8, -10), (10, -4), (11, 3)], 2.8, .7, R)
    s.lok([(-10, -8), (-14, 0), (-11, 8), (-16, 15), (-13, 23), (-18, 30)], 2.6, 1, R, mid=3.6)
    s.lok([(-11, 6), (-9, 14), (-12, 21), (-9, 29)], 2.2, .6, R, mid=2.8)
    s.lok([(11, -6), (13, 4), (11, 10), (14, 17)], 1.8, .6, R)
    s.kilau(R, -13, .05, x0=-10, x1=4)
    s.teduh(R)
    s.grs([(17, -10), (18, -4)], "gold", 3)                              # lentera gantung
    s.ell(s.o[0] + 18.5, s.o[1], 3, 3.6, "bata")
    s.dot([(17, -4), (18, -4), (19, -4), (17, 3), (18, 3), (19, 3)], "gold", 4)
    s.dot([(17, -1), (18, -1), (17, 0), (18, 0), (18, 1)], "lava", 4)
    s.dot([(17, 0)], "lava", 5)
    s.grs([(18, 4), (18, 8)], "bata", 3)
    s.grs([(-11, 5), (-13, 8), (-11, 11), (-9, 8), (-11, 5)], "gold", 4)       # anting
    s.dot([(-13, 7), (-13, 8)], "gold", 5)
    s.mata(w=7, h=6, iris="gold", alis=R, ai=1, tinggi=3, bentuk="buka", kiri="ceria" if r == "senyum" else None, warna_bulu=R, lirik=0)
    s.hidung()
    s.mulut(w=5, bibir="bibir", bentuk={"biasa": "miring", "senyum": "tawa"}.get(r))
    s.dot([(7, 6)], R, 0)                                                 # tahi lalat
    if r in ("senyum", "kaget"):
        s.pipi(kuat=2 if r == "senyum" else 1)
    if r == "sedih":
        s.tetes([(-6, 5), (6, 8)])


def bayu(s, r):
    R = "r_biru"
    s.at(32, 0)
    s.lok([(12, 52), (22, 34)], 1.6, 1.6, "malam")                     # gagang pedang
    s.lok([(17, 36), (25, 40)], 1.2, 1.2, "metal", top=5)
    s.ell(54.5, 32.5, 2.2, 2.2, "metal")
    geser(s, r, 32, 29)
    # ekor kuda tinggi
    s.lok([(-2, -18), (-13, -21), (-21, -12), (-19, 2), (-24, 14)], 3, .8, R, mid=5.4)
    s.lok([(-4, -18), (-13, -16), (-16, -4), (-15, 8), (-20, 20)], 2.4, .6, R, mid=3.6)
    s.cel([(-11, -8), (-12, 4), (-10, 12), (10, 12), (12, 4), (11, -8)], R, 1, hl=0)
    s.leher(5.5, 48)
    s.at(32, 0)
    s.bahu(27, 47, "malam", naik=1)
    s.kerah("r_perak", y=45, dalam="white", w=3)
    s.cel([(-9, 50), (-8, 42), (-5, 45), (-3, 52)], "malam", 3)               # kerah tegak
    s.cel([(10, 50), (10, 42), (7, 45), (5, 52)], "malam", 2, hl=0)
    s.grs([(-8, 42), (-4, 47), (-2, 52)], "r_perak", 4)
    s.grs([(10, 42), (6, 47), (4, 52)], "r_perak", 3)
    for k in range(3):                                                    # pelindung bahu
        s.cel([(-29 + k, 52 + k * 5), (-24, 48 + k * 5), (-15 - k, 49 + k * 5), (-13 - k, 55 + k * 5), (-21, 56 + k * 5), (-29 + k, 59 + k * 5)], "metal", 3, sh=(2, 2))
    s.lok([(-14, 50), (14, 66)], 1.4, 1.4, "metal", top=4)
    s.lipat([[(17, 54), (15, 59), (17, 65)], [(22, 57), (21, 65)]], "malam", 1)
    geser(s, r, 32, 29)
    s.muka(w=10.4, rahang=.78, lancip=3.2, dagu=15)
    s.telinga(-11)
    s.cel([(-11, -2), (-12, -8), (-8, -15), (0, -18), (8, -15), (12, -8), (11, -2), (9, -7), (4, -11), (-3, -11), (-9, -7)], R, 2)
    s.lok([(-1, -16), (-6, -12), (-9, -6), (-8, -2)], 2.6, .5, R)
    s.lok([(1, -16), (-1, -11), (-4, -7), (-3, -4)], 2.4, .4, R)
    s.lok([(1, -16), (6, -12), (10, -7), (12, 2)], 2.8, .6, R)
    s.lok([(-9, -10), (-12.6, -4), (-12, 3), (-14, 9)], 1.8, .5, R)
    s.lok([(9, -9), (12, 0), (11, 8)], 1.6, .5, R)
    s.kilau(R, -13.5, .06, x0=-9, x1=7)
    s.teduh(R)
    m = np.hypot(s.X - s.o[0] - 1, s.Y - s.o[1] + 20) < 5.2                      # bulan sabit
    m &= np.hypot(s.X - s.o[0] - 3.4, s.Y - s.o[1] + 20.6) > 4.3
    s.paint(m, "metal", np.where(s.X + s.Y < s.o[0] + s.o[1] - 18, 5, 4))
    s.mata(w=7, h=4, iris="blue", alis=R, ai=0, tebal=2, tinggi=3, lentik=False, bentuk="buka", galak=.9 if r == "biasa" else 0, warna_bulu=R,
           lirik=1 if r == "senyum" else 0)
    s.hidung(5, 1)
    s.mulut(y=10, w=5, bentuk={"senyum": "miring"}.get(r))
    if r == "senyum":
        s.pipi(y=5, kuat=2)
    if r == "sedih":
        s.dot([(-8, 4), (-7, 4), (7, 4)], s.kulit, 3)
    if r == "kaget":
        s.tetes([(10, -3)])
        s.pipi(y=5)


def kirana(s, r):
    s.kulit = "k_terang"
    R, B = "r_salju", "cloth_r"
    geser(s, r, 32, 30)
    # rambut melayang seperti di dalam air
    for q in ([(-6, -12), (-20, -10), (-24, 2), (-29, -2)], [(-8, -6), (-20, 2), (-21, 14), (-29, 16)], [(8, -10), (20, -8), (23, 4), (29, 0)], [(8, -4), (20, 5), (21, 17), (29, 20)],
              [(-8, 0), (-15, 14), (-19, 25), (-28, 30)], [(8, 0), (15, 15), (19, 26), (27, 31)]):
        s.lok(q, 4, .7, R, mid=3.8)
    s.cel([(-13, -6), (-16, 8), (-17, 24), (-12, 36), (12, 36), (17, 24), (16, 8), (13, -6), (0, -16)], R, 2, hl=0)
    s.leher(3.8, 48)
    s.at(32, 0)
    s.bahu(20, 49, "ice", 3)
    s.cel([(-6, 50), (7, 50), (1, 66)], "white", 4, keras=True)
    s.lipat([[(-14, 58), (-12, 65)], [(14, 58), (12, 65)]], "ice", 1)
    for x, y, q in ((-17, 56, 3.6), (18, 56, 3.6), (-13, 52, 3.8), (14, 52, 3.8), (-8, 50, 3.6), (9, 50, 3.6), (-4, 54, 3), (5, 54, 3)):   # kerah bulu
        s.ell(32 + x, y, q, q * .85, "r_salju", line=1)
    s.lok([(1, 57), (-3, 66)], 1.2, 1, B)
    s.lok([(1, 57), (5, 66)], 1.2, 1, B)
    s.ell(33, 57.5, 2.2, 2, "crystal", top=5)
    geser(s, r, 32, 30)
    s.muka(w=10.4, rahang=.7, lancip=2.4, dagu=13)
    s.cel([(-13, 4), (-13.4, -7), (-8, -15), (0, -17), (8, -15), (13.4, -7), (13, 4), (10, -3), (0, -5), (-10, -3)], R, 3, sh=(2, 2))
    for x in (-9, -6.4, -3.6, -.8, 2.4, 5.4, 8.4):                          # poni rata
        s.lok([(x * .55, -14), (x * .95, -9), (x, -5.4 + abs(x) * .12)], 1.9, 1, R, line=1)
    s.lok([(-10, -8), (-13, 2), (-12, 12), (-14, 22)], 2.4, .8, R, mid=2.8)
    s.lok([(10, -8), (13, 2), (12, 12), (14, 22)], 2.2, .8, R, mid=2.6)
    s.teduh(R)
    # pita merah besar
    s.lok([(-9, -14), (-17, -13), (-23, -19), (-29, -16)], 1.6, .8, B)
    s.lok([(-9, -14), (-16, -8), (-23, -9), (-28, -5)], 1.6, .8, B)
    s.cel([(-9, -16, 1), (-19, -25, 1), (-21, -19), (-19, -11, 1)], B, 3)
    s.cel([(-9, -16, 1), (-2, -27, 1), (2, -23), (2, -15, 1)], B, 3)
    s.grs([(-11, -16), (-17, -19)], B, 1)
    s.grs([(-11, -15), (-17, -15)], B, 1)
    s.grs([(-7, -18), (-2, -22)], B, 1)
    s.grs([(-7, -16), (-1, -18)], B, 1)
    s.cel([(-11.5, -18), (-7, -18), (-7, -13), (-11.5, -13)], B, 4, sh=(1, 1))
    for x, y, h in ((7, -14, 5), (14, -9, 5), (11, -12, 8)):                   # jepit kristal
        s.cel([(x - 2.4, y + 1), (x - 2, y - h + 3), (x + .3, y - h), (x + 2.4, y - h + 3), (x + 2.4, y + 1)], "crystal", 4, sh=(2, 0), hl=1, line=1, keras=True)
    s.mata(w=7, h=7, iris="qi", alis=R, ai=1, tinggi=3 if r in ("biasa", "senyum") else 2, bentuk="buka", warna_bulu="r_salju")
    s.hidung(5)
    s.mulut(y=9, w={"biasa": 3, "marah": 3, "sedih": 4}.get(r, 5), tawa=True, bentuk="lurus" if r == "marah" else None)
    s.pipi(y=5, kuat=2 if r in ("senyum", "marah") else 1)
    if r == "marah":                                                           # pipi digembungkan
        s.dot([(-9, 8), (-10, 7), (9, 8), (10, 7)], s.kulit, 2)
    if r == "sedih":
        s.tetes([(-7, 6), (7, 7)], "ice")
    for x, y in ((-22, -24), (22, -18), (25, 10), (-25, 9)) if r == "senyum" else ((22, -19), (-24, 7)):   # butir salju
        s.dot([(x, y), (x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)], "ice", 4)
        s.dot([(x, y)], "ice", 5)


def uap(s, x, y, ramp="smoke", n=3):
    for k in range(n):
        a, b = x + k * 4, y - k % 2 * 2
        s.dot([(a, b), (a, b - 1), (a + 1, b - 2), (a + 1, b - 3), (a, b - 4), (a, b - 5), (a + 1, b - 6)], ramp, 4, glow=True)


def cawan(s, x, y, ramp="white"):
    """Cangkir teh dipegang dua jari."""
    s.cel([(x - 5, y), (x + 5, y), (x + 3.6, y + 7), (x - 3.6, y + 7)], ramp, 4, sh=(2, 0), hl=0, keras=True)
    s.dot([(x + k, y) for k in range(-4, 5)], "brown", 3)
    for k in range(3):
        s.lok([(x + 7, y + 3 + k * 2), (x + 2.4, y + 3 + k * 2)], 1.3, 1.1, s.kulit, line=1)
    uap(s, x - 3, y - 2, n=2)


def keriput(s, w, dalam=False):
    """Kantung mata, garis senyum, kerut dahi."""
    k = s.kulit
    s.dot([(-7, 4), (-6, 5), (-5, 5), (6, 5), (7, 5), (8, 4)], k, 3)
    s.grs([(-2, 6), (-4, 8), (-4.5, 10)], k, 3 - dalam)
    s.grs([(5, 6), (6.5, 8), (7, 10)], k, 3 - dalam)
    if dalam:
        s.dot([(x, -8) for x in range(-4, 6)] + [(x, -10) for x in range(-2, 5)], k, 3)


def tetua(s, r):
    s.at(32, 0)
    s.lok([(22, 66), (21, 40), (23, 16)], 1.8, 2, "wood")                      # tongkat dan labu
    s.lok([(23, 16), (22, 7), (15, 6), (16, 11)], 2.2, 1.2, "wood")
    s.grs([(25, 15), (27, 20)], "cloth_r", 3)
    s.ell(59, 24, 2.7, 2.8, "gold")
    s.ell(59, 30, 4, 4.4, "gold")
    s.dot([(26, 20), (27, 20)], "wood", 3)
    geser(s, r, 29, 28)
    s.cel([(-12, -8), (-15, 4), (-14, 16), (-8, 24), (9, 24), (14, 16), (14, 4), (11, -9)], "bone", 2, hl=0)
    s.leher(5)
    s.at(30, 0)
    s.bahu(24, 47, "purple")
    s.kerah("gold", y=46, dalam="white")
    s.lipat([[(-17, 56), (-14, 65)], [(17, 56), (14, 65)]], "purple", 1)
    s.at(32, 0)
    s.lok([(24, 66), (22, 58)], 3.4, 3.2, "purple")
    for k in range(3):
        s.lok([(18.5, 52 + k * 2.4), (24, 52 + k * 2.4)], 1.4, 1.3, "skin", line=1)
    geser(s, r, 29, 28)
    s.muka(w=10.8, rahang=.8, lancip=4, dahi=16)
    s.telinga(-11.5, 2, 2.6, 4.2)
    s.lok([(-9, -13), (-13, -7), (-13, 1), (-15, 9)], 2.6, 1, "bone", mid=3)
    s.lok([(9, -13), (12.6, -7), (12.4, 2), (14, 9)], 2.2, 1, "bone", mid=2.6)
    s.lok([(-8, -14), (0, -17), (8, -14)], 1.6, 1.4, "bone")
    s.ell(s.o[0], s.o[1] - 20, 4, 3.8, "bone")
    s.lok([(-3.4, -17), (3.4, -17)], 1.5, 1.5, "gold", top=5)
    keriput(s, 11, True)
    s.mata(y=1, w=6, h=3, iris="brown", tebal=0, lentik=False)
    dy = {"sedih": (-1, 2), "marah": (2, 0), "kaget": (-3, -2)}.get(r, (0, 1))
    for a in (-1, 1):                                                          # alis lebat menjuntai
        s.lok([(1 + a * 2.4, -4 + dy[0]), (1 + a * 7, -5.5 + (dy[0] + dy[1]) / 2), (1 + a * 11, -2 + dy[1]), (1 + a * 12.6, 3 + dy[1])], 1.5, .6, "bone", top=5, line=1)
    s.hidung(4, 1)
    # janggut panjang
    s.cel([(-10, 5), (-8, 8), (1, 7), (9, 8), (11, 5), (10, 14), (8, 24), (4, 33), (1, 38, 1), (-3, 32), (-7, 23), (-10, 14)], "bone", 4, sh=(3, 1))
    s.lipat([[(-5, 12), (-4, 20), (-1, 30)], [(5, 13), (4, 22), (2, 31)], [(0, 16), (0, 24)]], "bone", 2)
    s.lok([(1, 7.4), (-5, 8), (-10, 13)], 1.9, .6, "bone", top=5)
    s.lok([(2, 7.4), (8, 8), (12, 12)], 1.9, .6, "bone", top=5)
    s.kulit = "bone"
    s.mulut(y=11, w=4, bentuk={"senyum": "naik", "marah": "turun"}.get(r))
    s.kulit = "skin"
    if r == "senyum":
        s.pipi(y=4)
    if r == "kaget":
        s.tetes([(9, -9)])
    if r == "sedih":
        s.tetes([(-7, 5)])


def alkemis(s, r):
    R = "hair"
    geser(s, r, 32, 29)
    for a in (-1, 1):                                                          # dua gelung
        s.ell(s.o[0] + a * 13, s.o[1] - 15, 6.6, 6.4, R, top=4)
        s.grs([(a * 13 - 3, -16), (a * 13, -19), (a * 13 + 3, -15), (a * 13, -12)], R, 1)
        s.lok([(a * 13 - 5, -9.5), (a * 13 + 4, -9.5)], 1.2, 1.2, "cloth_r")
    s.lok([(10, -17), (24, -23)], .8, .8, "gold", top=5)
    s.ell(s.o[0] + 25, s.o[1] - 23.5, 2, 2, "scale_n")
    s.cel([(-12, -8), (-13, 4), (-12, 16), (12, 16), (13, 4), (12, -8), (0, -16)], R, 1, hl=0)
    s.leher(4)
    s.at(32, 0)
    s.bahu(23, 47, "teal")
    s.kerah("gold", dalam="scale_n")
    s.lipat([[(-15, 55), (-13, 65)], [(16, 54), (15, 60)]], "teal", 1)
    geser(s, r, 32, 29)
    s.muka(w=10, rahang=.7, lancip=2, dagu=14)
    s.cel([(-11.6, 3), (-12, -8), (-7, -15), (0, -17), (7, -15), (12, -8), (11.6, 3), (9.6, -5), (1, -12), (-9.6, -5)], R, 2)
    s.lok([(1, -15), (-5, -11), (-9.4, -5), (-10.4, 3)], 2.2, .7, R)
    s.lok([(1, -15), (7, -11), (10, -5), (11, 3)], 2.2, .7, R)
    s.lok([(2, -15.4), (8, -12), (11, -5), (11.6, 1)], .9, .5, "r_perak", line=0)     # uban
    s.lok([(0, -15.4), (-6, -12), (-10, -5), (-11, 1)], .9, .5, "r_perak", line=0)
    s.lok([(-10.6, 0), (-12, 7), (-11, 14)], 1.4, .5, R)
    s.kilau(R, -13, .05)
    s.teduh(R)
    s.grs([(-3, 7), (-4, 9)], s.kulit, 3)
    s.grs([(6, 7), (7, 9)], s.kulit, 3)
    s.mata(w=7, h=4, iris="teal", alis=R, ai=0, tinggi=4, galak=1.2 if r == "biasa" else 0)
    s.hidung()
    s.mulut(w=5, bibir="bibir", bentuk={"senyum": "miring"}.get(r))
    s.grs([(-11, 4), (-12, 8)], "gold", 4)
    s.ell(s.o[0] - 11.5, s.o[1] + 9, 1.3, 1.6, "scale_n")
    if r == "senyum":
        s.pipi()
    if r == "sedih":
        s.tetes([(8, 5)])
    s.at(32, 0)                                                                # kuali kecil
    s.ell(48, 60, 9.5, 8, "gold", top=4)
    s.lok([(8, 54), (24, 54)], 1.7, 1.7, "gold", top=5)
    s.dot([(x, 53) for x in range(9, 24)], "scale_n", 5)
    s.dot([(x, 59) for x in range(9, 23, 3)] + [(x + 1, 60) for x in range(9, 23, 3)], "gold", 1)
    for k in range(3):
        s.lok([(7, 58 + k * 2.6), (11, 58 + k * 2.6)], 1.4, 1.2, "skin", line=1)
    uap(s, 11, 50, "scale_n" if r != "marah" else "smoke", 4 if r in ("marah", "kaget") else 3)


def pedagang(s, r):
    s.kulit = "k_sawo"
    s.at(32, 0)
    s.cel([(-23, 24), (24, 24), (28, 66), (-27, 66)], "wood", 3, sh=(4, 0), keras=True)    # ransel
    for x in (-22, 22):
        s.grs([(x, 25), (x * 1.15, 65)], "wood", 1)
    for x, y, q, c in ((-24, 22, 4.2, "blue"), (-22, 14, 3.8, "gold")):
        s.lok([(x, y), (-x, y)], q, q, c)
        for a in (x - 1, -x + 1):
            s.ell(32 + a, y, 2.6, q, "bone")
            s.dot([(a, y), (a, y - 1), (a + 1, y)], "bone", 1)
    s.lok([(19, 30), (25, 10)], 1.2, 1, "wood")                                  # palu
    s.lok([(21, 8), (27, 11)], 3, 3, "metal")
    s.at(32, 0)
    s.bahu(27, 48, "cloth_r")
    s.kerah("gold", y=47, dalam="bone", w=4)
    s.lok([(-15, 50), (-17, 66)], 2, 2, "brown")
    s.lok([(16, 50), (18, 66)], 2, 2, "brown")
    geser(s, r, 32, 32)
    s.muka(w=13, rahang=.86, lancip=5, dagu=15, pipi=1)
    s.telinga(-14, 1, 2.6, 3.8)
    s.grs([(-6, 14), (1, 15.4), (8, 14)], s.kulit, 2)
    s.cel([(-14, -6), (-12, -16), (-5, -21), (6, -21), (13, -16), (14, -6), (0, -9)], "black", 3, sh=(4, 1))   # songkok
    s.lok([(-13, -7), (0, -9.4), (13, -7)], 2, 2, "gold", top=5)
    s.ell(s.o[0] + 1, s.o[1] - 14, 2.4, 2.4, "gold")
    s.teduh("gold", "black")
    s.mata(y=0, w=5, h=5, iris="brown", jarak=4, tebal=3, tinggi=2, lentik=False)
    s.ell(s.o[0] + 1.5, s.o[1] + 5, 3.2, 2.6, s.kulit, line=1)
    s.dot([(0, 4), (1, 3)], s.kulit, 5)
    yk = {"senyum": -1, "kaget": -2, "sedih": 1.6}.get(r, 0)
    s.mulut(y=11, w=7, tawa=True)
    s.lok([(1.5, 8), (-5, 7.4), (-10, 9 + yk), (-13, 6 + yk * 1.6)], 2, .6, "hair")             # kumis
    s.lok([(1.5, 8), (8, 7.4), (12, 9 + yk), (15, 6 + yk * 1.6)], 2, .6, "hair")
    s.pipi(y=4, x=9, ramp="bibir" if r == "senyum" else "k_sawo")
    if r in ("kaget", "sedih"):
        s.tetes([(11, -2)])


def kitab(s, r):
    R = "hair"
    geser(s, r, 32, 28)
    for a in (-1, 1):                                                          # sayap topi
        s.lok([(a * 8, -9), (a * 17, -9), (a * 21, -7)], 1, 1, "black")
        s.ell(s.o[0] + a * 23, s.o[1] - 6, 5.4, 3.2, "black", rot=a * .25)
    s.cel([(-10, -6), (-11, 5), (-9, 12), (9, 12), (11, 5), (10, -6)], R, 1, hl=0)
    s.leher(3.6, 47)
    s.at(32, 0)
    s.bahu(20, 47, "blue", kiri=0)
    s.kerah("white", y=46, dalam="bone", w=3.6)
    s.lipat([[(-13, 55), (-12, 65)], [(14, 55), (12, 65)]], "blue", 1)
    geser(s, r, 32, 28)
    s.muka(w=9.4, rahang=.66, lancip=2, dagu=14)
    s.telinga(-10, 1.5, 2.2, 3.4)
    s.lok([(-7, -9), (-9.6, -4), (-9.6, 2)], 1.8, .5, R)
    s.lok([(7, -9), (9.8, -4), (9.6, 2)], 1.8, .5, R)
    s.lok([(-3, -9), (-5, -6), (-4, -4)], 1.8, .4, R)
    s.lok([(1, -9), (0, -6), (1.6, -4)], 1.6, .4, R)
    s.cel([(-11, -8), (-11, -14), (-6, -16), (-5, -25), (1, -27), (7, -25), (8, -16), (11, -14), (11, -8), (0, -10)], "black", 3, sh=(4, 1))
    s.grs([(-10, -13), (0, -15), (11, -13)], "black", 1)
    s.lok([(-10, -8.6), (0, -10.4), (10, -8.6)], 1.1, 1.1, "blue")
    s.ell(s.o[0] + 1, s.o[1] - 19, 2, 2.4, "gold", top=5)
    s.lok([(-11, -4), (-17, 4)], .8, .8, "wood")                                # kuas di telinga
    s.lok([(-17, 4), (-19, 7)], 1.2, .4, "black")
    s.teduh("black", "blue", R)
    s.mata(w=6, h=6, iris="brown", tinggi=3, lentik=False, bentuk="buka" if r == "senyum" else None)
    if r == "biasa":                                                          # selalu sedikit cemas
        s.dot([(-3, -7), (4, -7)], R, 1)
    s.hidung()
    s.mulut(w=4)
    s.dot([(1, 13), (1, 14), (2, 13)], R, 2)
    if r != "biasa":
        s.pipi(kuat=2 if r == "senyum" else 1)
    if r in ("kaget", "sedih", "marah"):
        s.tetes([(8, -4)] + ([(-8, 3)] if r == "kaget" else []))
    s.at(32, 0)
    n = -5 if r == "kaget" else -2 if r == "sedih" else 0                      # kitab didekap makin tinggi
    s.cel([(-14, 54 + n), (1, 57 + n), (16, 54 + n), (16, 70), (-14, 70)], "cloth_r", 3, keras=True)
    s.cel([(-12, 52 + n), (1, 56 + n), (1, 70), (-12, 70)], "bone", 5, sh=(3, 0), hl=0, keras=True)
    s.cel([(1, 56 + n), (14, 52 + n), (14, 70), (1, 70)], "bone", 4, sh=(2, 0), hl=0, keras=True)
    for y in (57, 60, 63):
        s.grs([(-10, y + n), (-2, y + n + 2)], "bone", 2)
        s.grs([(3, y + n + 2), (11, y + n)], "bone", 2)
    for a in (-14, 15):
        for k in range(3):
            s.lok([(a - 2, 57 + n + k * 2.4), (a + 2, 57 + n + k * 2.4)], 1.3, 1.3, "skin", line=1)


def sumi(s, r):
    s.kulit = "k_sawo"
    R = "bone"
    geser(s, r, 32, 29)
    s.lok([(8, -12), (17, -13), (23, -7), (27, -9)], 3, 1, "blue")               # simpul ikat kepala
    s.lok([(8, -11), (17, -8), (20, 0), (25, 3)], 2.6, 1, "blue")
    s.cel([(-13, -6), (-16, 4), (-14, 14), (-8, 17), (9, 17), (14, 13), (15, 3), (12, -7)], R, 2, hl=0)
    s.leher(5)
    s.at(32, 0)
    s.bahu(27, 48, "blue")
    s.cel([(-6, 48), (7, 48), (3, 66), (-3, 66)], "white", 4, sh=(2, 0), hl=0, keras=True)
    for y in (53, 57, 61):
        s.grs([(-5, y), (5, y)], "blue", 3)
    s.cel([(-8, 43), (-15, 45), (-21, 55), (-11, 57), (-13, 60), (-3, 68, 1), (-5, 52)], "blue", 4, sh=(2, 1))    # kerah lebar
    s.cel([(9, 43), (16, 45), (22, 55), (12, 57), (14, 60), (4, 68, 1), (6, 52)], "blue", 3, sh=(2, 1))
    for x, y in ((-9, 63), (10, 63), (-17, 62), (18, 62)):
        s.ell(32 + x, y, 1.6, 1.6, "gold", top=5)
    geser(s, r, 32, 29)
    s.muka(w=11, rahang=.84, lancip=3.6, dagu=14)
    for a in (-1, 1):                                                        # rambut keriting pendek
        for x, y, q in ((11, -4, 3), (13, 1, 3.2), (13.6, 6, 3), (12.4, 11, 3)):
            s.ell(s.o[0] + a * x, s.o[1] + y, q, q, R, line=1, top=4)
    s.cel([(-12.6, -5), (-12, -13), (-5, -19), (5, -19), (12.4, -13), (13, -5), (6, -9), (-5, -9)], "blue", 3, sh=(3, 1))
    s.lipat([[(12, -8), (4, -13), (-8, -15)], [(12, -9), (6, -16), (0, -18)]], "blue", 1)
    s.lok([(-12, -6), (-5, -9.6), (6, -9.6), (12, -6)], 1.2, 1.2, "gold")
    s.teduh("blue", "gold")
    keriput(s, 11, True)
    s.mata(w=6, h=4, iris="teal", alis=R, ai=2, tebal=2, tinggi=3, lentik=False, kiri="ceria" if r == "biasa" else None)
    s.hidung(5, 1)
    s.mulut(y=10, w=6, tawa=True, bibir="bibir" if r != "senyum" else None)
    if r == "senyum":
        s.dot([(3, 10)], "gold", 4)
    s.grs([(-12, 8), (-14, 11), (-12, 14), (-10, 11), (-12, 8)], "gold", 4)
    if r != "kaget":                                                           # cangklong
        s.lok([(5, 10.6), (11, 12), (15, 12)], .9, .9, "wood", line=1)
        s.cel([(13.6, 7), (18.6, 7), (17.8, 13.6), (14.4, 13.6)], "redwood", 3, keras=True)
        s.dot([(15, 7), (16, 7), (17, 7)], "lava", 4)
        uap(s, 15, 4, n=2)
    if r == "senyum":
        s.pipi(ramp="bibir")
    if r == "sedih":
        s.tetes([(-7, 5)])


def lodra(s, r):
    s.kulit = "k_sawo"
    geser(s, r, 31, 27)
    s.leher(8, 48)
    s.at(32, 0)
    s.bahu(30, 46, "grey", naik=1)
    s.cel([(-7, 45), (8, 45), (1, 55)], s.kulit, 3, sh=(2, 0), hl=0)
    s.grs([(-8, 45), (-3, 51), (1, 56)], "grey", 1)
    s.grs([(9, 45), (5, 51), (1, 56)], "grey", 1)
    s.cel([(-14, 66), (-13, 56), (14, 56), (15, 66)], "bone", 3, sh=(3, 0), keras=True)      # celemek
    s.lok([(-13, 57), (-9, 46)], 1.3, 1.3, "bone")
    s.lok([(14, 57), (11, 46)], 1.3, 1.3, "bone")
    s.lipat([[(-21, 55), (-19, 65)], [(22, 55), (20, 65)]], "grey", 1)
    geser(s, r, 31, 27)
    s.muka(w=12, rahang=.95, lancip=5.4, dagu=16, dahi=17)
    s.telinga(-13, 2, 2.8, 4)
    s.cel([(-13, -4), (-12.6, -12), (-6, -18.4), (6, -18.4), (12.6, -12), (13, -4), (0, -9)], "hair", 2)     # rambut cepak
    # cambang dan brewok pendek
    m = s.wajah & (s.Y - s.o[1] > 7.5 - .05 * (s.X - s.o[0]) ** 2 * .3) & (s.r == NAMES.index(s.kulit))
    s.i[m & ((s.X.astype(int) + s.Y.astype(int)) % 2 == 0)] = 2
    s.i[m & ((s.X.astype(int) + s.Y.astype(int)) % 2 == 1)] = 3
    s.lok([(-12, -7), (0, -10), (12, -7)], 2.7, 2.7, "white")                     # handuk dipilin
    s.lipat([[(x, -7.4 - (12 - abs(x)) * .22), (x + 3, -11 - (12 - abs(x)) * .22)] for x in (-10, -5, 0, 5, 9)], "cloth_r", 3)
    s.lok([(12, -8), (17, -12), (19, -10)], 2.2, 1.4, "white")
    s.lok([(12, -7), (17, -4), (19, 0)], 2.2, 1.2, "white")
    s.teduh("white")
    s.grs([(6, -4), (8, 1), (7, 6)], s.kulit, 5)                               # bekas luka lama
    s.mata(y=1, w=5, h=3, iris="brown", jarak=4, tebal=3, tinggi=3, lentik=False)
    s.hidung(6, 1)
    keriput(s, 12)
    s.mulut(y=11, w=6, tawa=True)
    s.lok([(1, 9), (-3, 9.4), (-6, 12)], 1.3, .5, "hair", line=0)
    s.lok([(2, 9), (6, 9.4), (9, 12)], 1.3, .5, "hair", line=0)
    if r == "sedih":
        s.tetes([(-7, 6)])
    if r == "kaget":
        s.tetes([(11, 0)])
    s.at(32, 0)                                                                # semangkuk mi
    s.lok([(12, 56), (24, 43)], .7, .7, "redwood")
    s.lok([(15, 56), (28, 45)], .7, .7, "redwood")
    s.cel([(-4, 56), (24, 56), (20, 68), (0, 68)], "blue", 4, sh=(5, 1), keras=True)
    s.dot([(x, 60 + (x // 2) % 2) for x in range(-2, 22)], "white", 5)
    s.ell(42, 56, 14, 2.8, "white", line=1)
    s.ell(42, 56, 12, 1.9, "gold", line=0)
    for x in (0, 5, 9, 14):
        s.grs([(x, 56), (x + 2, 55), (x + 5, 57)], "gold", 5)
    s.dot([(3, 56), (4, 56), (13, 55), (14, 55), (17, 56)], "grass", 3)
    s.ell(42, 55, 2.6, 1.6, "white", line=0)
    s.dot([(10, 54), (10, 55)], "gold", 3)
    uap(s, 2, 51, n=3)


def wulung(s, r):
    R = "r_perak"
    geser(s, r, 32, 28)
    s.cel([(-10, -12), (-15, 2), (-16, 20), (-20, 36), (20, 36), (16, 20), (15, 2), (10, -12)], R, 2, hl=0)
    s.leher(4)
    s.at(32, 0)
    s.cel([(-30, 66, 1), (-27, 48, 1), (-14, 50), (-6, 47), (6, 47), (15, 50), (28, 48, 1), (31, 66, 1)], "malam", 2)      # mantel bahu runcing
    s.lok([(-27, 48.5), (-14, 51), (-6, 48)], 1, 1, "metal")
    s.lok([(28, 48.5), (15, 51), (6, 48)], 1, 1, "metal")
    s.kerah("grey", dalam="white", w=3, bi=2)
    s.lipat([[(-20, 55), (-18, 65)], [(21, 55), (19, 65)], [(-13, 57), (-12, 65)]], "malam", 1)
    geser(s, r, 32, 28)
    s.muka(w=9.4, rahang=.62, lancip=2.4, dagu=16, dahi=16)
    s.dot([(-7, 7), (-7, 8), (-6, 9), (-6, 10), (8, 7), (8, 8), (7, 9)], s.kulit, 3)       # pipi cekung
    s.cel([(-10.4, 0), (-11, -8), (-6, -17), (1, -19), (7, -17), (11, -8), (10.6, 0), (8.6, -8), (1, -13), (-8, -8)], R, 3)
    for a in (-8, -4.6, -1, 3, 6.4, 9.6):
        s.grs([(a * .3, -18), (a * .8, -14), (a, -8)], R, 1)
    s.lok([(-10, -7), (-12, 3), (-12, 14), (-16, 26)], 2.2, 1, R, mid=2.6)
    s.lok([(10, -7), (12, 3), (12, 14), (16, 26)], 2, 1, R, mid=2.4)
    for x, h in ((-5, 5), (-2, 8), (1, 11), (4, 8), (7, 5)):                         # mahkota bulan
        s.lok([(x, -17), (x * 1.15, -17 - h)], 1.5, .5, "metal", top=5)
    s.lok([(-6, -16.6), (1, -18.4), (8, -16.6)], 1.3, 1.3, "metal", top=5)
    s.ell(s.o[0] + 1, s.o[1] - 18.5, 1.8, 1.8, "qi")
    s.teduh(R)
    keriput(s, 9)
    s.dot([(-7, 3), (-6, 3), (-5, 3), (6, 3), (7, 3)], s.kulit, 2)
    s.mata(w=6, h=3, iris="grey", alis=R, ai=2, tebal=2, tinggi=3, lentik=False, bentuk="tutup" if r in ("sedih", "senyum") else None)
    s.hidung(6, 1)
    s.mulut(y=11, w=4)
    s.lok([(0, 9), (-4, 10), (-6, 15), (-6, 24)], 1.2, .5, R, line=1)              # kumis menjuntai
    s.lok([(3, 9), (6, 10), (8, 15), (8, 24)], 1.2, .5, R, line=1)
    s.lok([(1, 15), (1, 22), (0, 32)], 2.4, .5, R)
    if r == "sedih":
        s.tetes([(6, 6)])


def suri(s, r):
    R = "hair"
    geser(s, r, 32, 31)
    for a in (-1, 1):                                                          # kuncir dua mencuat
        for q in ([(9, -11), (18, -20), (27, -19)], [(9, -10), (20, -14), (28, -9)], [(9, -9), (19, -8), (25, 0)]):
            s.lok([(a * x, y) for x, y in q], 2.6, .6, R, mid=4)
        s.lok([(a * 11, -14), (a * 13, -7)], 1.7, 1.7, "teal")
    s.cel([(-11, -8), (-12, 4), (-9, 11), (9, 11), (12, 4), (11, -8)], R, 1, hl=0)
    s.leher(3.6, 49)
    s.at(32, 0)
    s.bahu(19, 49, "ice", 3)
    s.kerah("malam", y=48, dalam="white", w=3)
    s.lipat([[(-12, 57), (-11, 65)], [(13, 57), (12, 65)]], "ice", 1)
    m = (np.hypot(s.X - 43, s.Y - 58) < 3.4) & (np.hypot(s.X - 45.4, s.Y - 58) > 3)      # lencana bulan
    s.paint(m, "white", 5, line=2)
    geser(s, r, 32, 31)
    s.muka(w=10.6, rahang=.72, lancip=2.6, dagu=12.6, pipi=.4)
    s.telinga(-11, 1.5, 2, 3)
    s.cel([(-11.6, 0), (-12, -8), (-7, -15), (0, -17), (7, -15), (12, -8), (11.6, 0), (9, -6), (0, -8), (-9, -6)], R, 2)
    for q in ([(-3, -13), (-8, -9), (-9, -4)], [(-2, -13), (-4, -8), (-4, -4)], [(1, -13), (1, -8), (3, -4)], [(3, -13), (8, -9), (10, -3)]):
        s.lok(q, 2.6, .5, R)
    s.lok([(-11.6, -8), (0, -11.6), (11.6, -8)], 1.5, 1.5, "white")               # ikat kepala
    s.teduh(R)
    s.mata(w=7, h=6, iris="teal", tinggi=2, alis=R)
    s.hidung()
    b = {"biasa": "tawa", "senyum": "tawa", "marah": "teriak", "kaget": "teriak"}.get(r)
    s.mulut(y=8, w=5 if r == "biasa" else 7, bentuk=b)
    if b == "tawa":
        s.dot([(-1, 9)], "white", 5)                                           # gingsul
    s.dot([(-7, 5), (-5, 6), (-8, 6), (6, 6), (8, 5)], s.kulit, 2)
    if r in ("senyum", "marah"):
        s.pipi(kuat=2)
    if r == "sedih":
        s.tetes([(-7, 5), (7, 5)])
    if r in ("marah", "kaget"):                                                 # garis suara
        for a in (-1, 1):
            for y, z in ((10, 9), (14, 15), (6, 3)):
                s.grs([(a * 17, y), (a * 21, z)], "gold", 5)


def nadira(s, r):
    s.kulit = "k_sawo"
    s.at(32, 0)
    s.lok([(14, 60), (25, 26)], 1.4, 1.4, "wood")                               # beliung
    s.lok([(15, 25), (24, 21), (31, 29)], 1, .7, "metal", mid=2.6)
    geser(s, r, 31, 30)
    s.cel([(-13, -8), (-17, 6), (-18, 24), (-10, 28), (10, 28), (15, 20), (14, 4), (12, -8)], "teal", 2, hl=1)     # kain jatuh
    s.lipat([[(-14, 0), (-15, 12), (-14, 24)], [(13, 4), (13, 16)]], "teal", 1)
    s.leher(4)
    s.at(32, 0)
    s.bahu(24, 49, "sand")
    s.lipat([[(-17, 57), (-15, 65)], [(18, 57), (16, 65)]], "sand", 1)
    s.lok([(-18, 51), (12, 68)], 1.6, 1.6, "wood")
    geser(s, r, 31, 30)
    s.muka(w=10, rahang=.72, lancip=2.2, dagu=14)
    s.lok([(-8, -8), (-10, -3), (-10, 4)], 1.7, .5, "hair")
    s.lok([(8, -8), (10, -3), (10, 3)], 1.7, .5, "hair")
    s.cel([(-13, -4), (-15, -12), (-9, -20), (2, -23), (12, -19), (15, -11), (13, -4), (6, -8), (-5, -8)], "teal", 3, sh=(3, 1))    # serban
    s.lok([(-14, -7), (-4, -13), (10, -19)], 2.6, 1.6, "teal")
    s.lok([(-12, -5), (0, -9), (13, -15)], 2.6, 2, "teal")
    s.lok([(13, -5), (4, -10), (-6, -8)], 2.2, 1.2, "teal")
    s.lok([(9, -19), (16, -23), (19, -19)], 2, .8, "teal")
    s.ell(s.o[0] + 2, s.o[1] - 12, 2.2, 2.6, "gold", top=5)
    s.teduh("teal")
    # celak dan parut di alis
    s.mata(w=7, h=5, iris="gold", tinggi=3, alis="hair", ai=0, tebal=2, sipit=1)
    s.dot([(8, -6), (8, -5), (7, -4), (8, 3), (8, 4), (7, 5)], s.kulit, 5)
    s.hidung(5)
    s.dot([(3, 5)], "gold", 5)
    s.mulut(w=5, bibir="bibir", bentuk={"senyum": "miring"}.get(r))
    s.cel([(-13, 14), (-6, 18), (1, 17), (8, 18), (14, 13), (15, 21), (6, 27), (-7, 27), (-15, 21)], "teal", 3, sh=(2, 2))     # cadar turun
    s.lipat([[(-11, 18), (-2, 22), (8, 20)], [(-8, 23), (2, 25), (11, 20)]], "teal", 1)
    if r == "sedih":
        s.tetes([(-6, 5)])
    if r == "kaget":
        s.tetes([(9, 1)])


def genta(s, r):
    s.kulit = "k_sawo"
    s.at(32, 0)
    s.lok([(-31, 45), (0, 39), (32, 45)], 1.6, 1.6, "bamboo")                      # pikulan air
    for a in (-1, 1):
        s.grs([(a * 27, 45), (a * 24, 54)], "bone", 3)
        s.grs([(a * 27, 45), (a * 30, 54)], "bone", 3)
    for a in (-27, 27):
        s.ell(32 + a, 61, 7, 7.5, "teal" if a < 0 else "redwood", top=4)
        s.ell(32 + a, 54.5, 4.4, 1.8, "teal" if a < 0 else "redwood", line=1)
        s.dot([(a + k, 54) for k in range(-3, 3)], "qi", 3)
    s.at(32, 0)
    s.cel([(-20, 66, 1), (-19, 52), (-13, 45), (-6, 47), (8, 47), (15, 45), (20, 52), (21, 66, 1)], "brown", 3, sh=(3, 1))      # bungkuk
    s.kerah("teal", y=48, dalam=None, w=3)
    s.lipat([[(-14, 55), (-13, 65)], [(15, 55), (14, 65)]], "brown", 1)
    geser(s, r, 32, 33)
    s.muka(w=11, rahang=.74, lancip=3, dagu=14, dahi=20)
    for a in (-1, 1):
        s.ell(s.o[0] + a * 13, s.o[1] + 1, 3.6, 5.6, s.kulit, line=1)
        s.dot([(a * 13, -1), (a * 13, 0), (a * 13 - a, 1), (a * 13, 2)], s.kulit, 2)
        s.lok([(a * 11, -7), (a * 14, -6), (a * 17, -9)], 1.8, .6, "white")
        s.lok([(a * 11, -5), (a * 15, -4), (a * 18, -5)], 1.6, .6, "white")
    s.dot([(-5, -14), (-4, -15), (-3, -15), (-2, -16), (-5, -13), (-4, -14), (-3, -16)], s.kulit, 5)
    s.dot([(5, -13), (6, -13), (7, -10), (5, -10)], s.kulit, 3)
    keriput(s, 11, True)
    s.dot([(-9, 1), (-10, 2), (-9, 3)], s.kulit, 2)
    s.mata(y=1, w=5, h=3, iris="blue", jarak=3, tebal=0, lentik=False, bentuk={"biasa": "ceria", "sedih": "tutup"}.get(r))
    dy = {"sedih": (-1, 2), "marah": (2, -1), "kaget": (-3, -2)}.get(r, (0, 0))
    for a in (-1, 1):
        s.lok([(1 + a * 2.4, -4 + dy[0]), (1 + a * 5, -5.6 + dy[0] / 2), (1 + a * 9, -3 + dy[1])], 1.5, .7, "white", top=5, line=1)
    s.hidung(6, 1)
    s.mulut(y=10, w=6, tawa=True, bentuk="naik" if r == "biasa" else None)
    if r == "senyum":
        s.dot([(-1, 10), (0, 10), (3, 10)], "bibir", 1)                          # ompong
    s.lok([(1, 16.5), (0, 20), (2, 25), (0, 30)], 2.8, .5, "white", mid=2.2)
    s.lok([(-2, 15.5), (-4, 19), (-3, 24)], 1.5, .4, "white")
    if r == "sedih":
        s.tetes([(7, 5)])


def tuan_salju(s, r):
    W = "snow"
    s.at(32, 0)
    s.lok([(-18, 58), (-26, 48), (-29, 38)], 1.3, .8, "bark")                     # tangan ranting
    s.lok([(-26, 48), (-31, 46)], .8, .6, "bark")
    s.lok([(-28, 42), (-25, 37)], .8, .5, "bark")
    q = {"kaget": -12, "senyum": -8}.get(r, 0)
    s.lok([(18, 58), (26, 54 + q / 3), (28, 46 + q)], 1.3, .8, "bark")
    s.lok([(27, 50 + q), (31, 47 + q)], .8, .6, "bark")
    s.ell(32, 65, 21, 18, W, top=5)
    geser(s, r, 32, 31)
    s.ell(s.o[0], s.o[1], 16, 14.6, W, top=5)
    s.at(32, 0)
    s.cel([(1, 50, 1), (-9, 45), (-10, 55)], "cloth_r", 3)                          # dasi kupu
    s.cel([(1, 50, 1), (11, 45), (12, 55)], "cloth_r", 3)
    s.ell(33, 50, 2.3, 2.6, "cloth_r", top=5)
    s.ell(33, 60, 1.8, 1.8, "black", top=5)
    s.lok([(-17, 55), (-10, 60), (-9, 66)], 2.4, 2.4, "malam")                      # rompi
    s.lok([(19, 55), (12, 60), (11, 66)], 2.4, 2.4, "malam")
    geser(s, r, 32, 31)
    n = {"kaget": -3}.get(r, 0)
    s.at(s.o[0], s.o[1] + n)                                                    # topi pelayan
    s.cel([(-10, -12, 1), (-9, -24), (1, -25), (11, -24), (12, -12, 1)], "black", 3, sh=(5, 0))
    s.lok([(-10, -15), (1, -14), (11.5, -15)], 1.7, 1.7, "cloth_r")
    s.lok([(-16, -11), (1, -9.6), (17, -11)], 1.5, 1.5, "black", top=5)
    s.dot([(8, -15), (8, -16), (9, -15)], "gold", 4)
    s.at(s.o[0], s.o[1] - n)
    dy = {"sedih": (-2, 1), "marah": (2, -1), "kaget": (-2, -2), "senyum": (-1, -1)}.get(r, (0, 0))
    for a in (-1, 1):
        x = 1 + a * 6
        if r == "senyum":
            s.grs([(x - 3, 1), (x - 1, -1), (x + 1, -1), (x + 3, 1)], "black", 1)
            s.grs([(x - 3, 2), (x - 1, 0), (x + 1, 0), (x + 3, 2)], "black", 1)
        else:
            s.ell(s.o[0] + x + .5, s.o[1] + .5, 2.4, 2.4 + (r == "kaget") * .8, "black", line=0)
            s.dot([(x - 1, -1)], "white", 5)
        s.grs([(1 + a * 3, -5 + dy[0]), (1 + a * 9, -5 + dy[1])], "bark", 1)
        s.grs([(1 + a * 3, -4 + dy[0]), (1 + a * 7, -4 + dy[1])], "bark", 1)
    s.cel([(0, 3), (4, 3), (10, 6), (4, 8), (0, 8)], "crystal", 3, sh=(1, 1), keras=True)           # batu biru pengganti wortel
    s.dot([(1, 4), (2, 4), (1, 5)], "crystal", 5)
    M = {"senyum": [(-8, 7), (-5, 9), (-2, 10), (1, 11), (4, 10), (7, 9), (10, 7)], "sedih": [(-5, 12), (-2, 11), (1, 10), (4, 11), (7, 12)],
         "marah": [(-5, 11), (-2, 11), (1, 11), (4, 11), (7, 11)], "kaget": []}.get(r, [(-5, 10), (-2, 11), (1, 11), (4, 11), (7, 10)])
    for x, y in M:
        s.dot([(x, y), (x + 1, y)], "black", 2)
        s.dot([(x, y + 1), (x + 1, y + 1)], "black", 1)
    if r == "kaget":
        s.ell(s.o[0] + 1.5, s.o[1] + 10.6, 2, 2.2, "black", line=0)
    s.pipi(y=5, x=11, ramp="peach", kuat=2 if r == "senyum" else 1)
    if r in ("kaget", "sedih"):                                                  # meleleh sedikit
        s.tetes([(12, 0), (-13, 6)], "ice")


def melati(s, r):
    s.kulit = "k_terang"
    R = "r_gema"
    s.at(32, 29)
    geser(s, r, 32, 29)
    s.cel([(-11, -10), (-15, 4), (-16, 20), (-22, 36), (22, 36), (17, 20), (15, 4), (11, -10), (0, -17)], R, 2, hl=0)
    s.leher(3.6, 48)
    s.at(32, 0)
    s.bahu(19, 49, "white", 4)
    s.cel([(-5, 48), (6, 48), (1, 57)], s.kulit, 4, sh=(2, 0), hl=0)
    s.lok([(-7, 48), (-2, 54), (1, 58)], 1.4, 1.4, "peach", top=5)
    s.lok([(8, 48), (4, 54), (1, 58)], 1.4, 1.4, "peach", top=5)
    s.lipat([[(-12, 57), (-10, 65)], [(12, 57), (11, 65)], [(1, 59), (1, 65)]], "white", 2)
    geser(s, r, 32, 29)
    s.muka(w=10, rahang=.64, lancip=1.9, dagu=13.6)
    s.cel([(-11.4, 0), (-12, -8), (-7, -15), (0, -17), (7, -15), (12, -8), (11.6, 0), (9.6, -5), (2, -12), (-9, -5)], R, 2)
    s.lok([(2, -15), (-5, -11), (-9, -5), (-11, 3)], 2.6, .8, R)
    s.lok([(2, -15), (7, -11), (10, -5), (11, 3)], 2.4, .8, R)
    s.lok([(-10, -6), (-13, 6), (-12, 18), (-17, 32)], 2.4, .8, R, mid=3.2)
    s.lok([(10, -6), (13, 6), (12, 18), (17, 32)], 2.2, .8, R, mid=3)
    s.kilau(R, -13, .05)
    s.teduh(R)
    for x, y, q in ((-9, -12, 2.2), (-12, -7, 1.9), (-5, -15.4, 1.8), (-12.4, -1.6, 1.5)):       # untaian melati
        for a in range(5):
            s.ell(s.o[0] + x + q * math.cos(a * 1.257), s.o[1] + y + q * math.sin(a * 1.257), q * .62, q * .62, "white", line=0, top=5, dim=-1)
        s.dot([(x, y)], "gold", 4)
    s.mata(w=7, h=5, iris="purple", alis=R, ai=2, tinggi=4, warna_bulu=R, bentuk={"senyum": "ceria", "sedih": "tutup"}.get(r))
    s.hidung()
    s.mulut(w=4, bibir="bibir")
    s.pipi(kuat=1)
    if r == "sedih":
        s.tetes([(-7, 5), (7, 5)])
    # tubuh terurai menjadi kelopak
    acak = np.random.default_rng(7).random((32, 32)).repeat(2, 0).repeat(2, 1)
    s.r[abs(s.X - 32) > 25 - np.maximum(0, s.Y - 44) * .75 - acak * 6 * (s.Y > 44)] = -1
    s.at(0, 0)
    for x, y in ((6, 58), (11, 47), (7, 34), (55, 40), (58, 54), (50, 60), (52, 20), (10, 18), (15, 62), (60, 28)):
        y += RAUT.index(r) * 2 % 5
        s.dot([(x, y), (x + 1, y), (x + 1, y - 1), (x + 2, y - 1)], "white", 5)
        s.dot([(x + 2, y), (x + 1, y + 1)], "peach", 4)


def arga(s, r):
    s.kulit = "k_terang"
    R = "black"
    s.at(32, 0)
    if r != "senyum":                                                       # ia hanya membuka tudung saat berdamai
        s.cel([(-18, 52), (-19, 34), (-17, 17), (-9, 6), (3, 1), (11, 6), (18, 17), (20, 34), (19, 52)], "black", 2, sh=(3, 1))       # tudung
        s.cel([(-13, 50), (-14.6, 32), (-12, 17), (-5, 10), (2, 8), (8, 10), (13, 17), (15, 32), (14, 50)], "purple", 0, sh=(0, 0), hl=0)
        s.lipat([[(1, 3), (-9, 11), (-15, 24)], [(4, 3), (12, 12), (17, 26)], [(-17, 30), (-16, 42)], [(17, 32), (17, 44)]], "black", 1)
    geser(s, r, 32, 29)
    s.cel([(-11, -8), (-13, 6), (-13, 22), (13, 22), (13, 6), (11, -8)], R, 1, hl=0)
    s.leher(4.4)
    s.at(32, 0)
    s.cel([(-29, 66, 1), (-26, 54), (-15, 47), (-6, 46), (7, 46), (16, 47), (27, 54), (30, 66, 1)], "black", 2, sh=(3, 1))
    s.kerah("grey", y=46, dalam="white", w=2.6, bi=2)
    s.cel([(-14, 45), (-9, 39), (-6, 48), (-2, 66, 1), (-14, 66)], "black", 3, sh=(2, 1))
    s.cel([(15, 45), (10, 39), (7, 48), (4, 66, 1), (15, 66)], "black", 2, sh=(2, 1))
    s.lipat([[(-20, 55), (-18, 65)], [(21, 55), (19, 65)]], "black", 1)
    for q in ([(-26, 58), (-22, 61), (-23, 65)], [(22, 57), (25, 61), (23, 65)]):              # retak langit di jubah
        s.grs(q, "purple", 4)
    geser(s, r, 32, 29)
    s.muka(w=10, rahang=.7, lancip=2.4, dagu=15)
    s.cel([(-11, 0), (-12, -8), (-7, -15), (0, -17.6), (7, -15), (12, -8), (11.4, 0), (9.4, -6), (1, -13), (-9, -6)], R, 2)
    s.lok([(0, -16), (-5, -11), (-8, -4), (-10, 6), (-11, 18)], 2.8, .7, R, mid=2.2)
    s.lok([(1, -16), (-1, -11), (-5, -6), (-5, -2)], 1.8, .4, R)
    s.lok([(2, -16), (7, -11), (10, -4), (11, 8), (12, 20)], 2.8, .7, R, mid=2.2)
    s.lok([(3, -15.4), (8, -9), (10.6, -1), (11, 10)], .9, .4, "white", line=0)               # sejumput putih
    s.kilau(R, -13, .05)
    s.teduh(R)
    s.dot([(-7, 3), (-6, 4), (-5, 4), (6, 4), (7, 4), (8, 3)], s.kulit, 3)        # kurang tidur
    s.mata(w=7, h=4, iris="purple", tinggi=3, alis="black", ai=1, tebal=2 if r == "marah" else 1, lentik=False, warna_bulu="black", bentuk="buka",
           kiri=None)
    s.hidung(5, 1)
    s.mulut(y=10, w=5, bentuk={"marah": "turun"}.get(r))
    if r == "sedih":
        s.tetes([(-6, 5)])
    s.at(32, 0)
    if r != "marah":
        cawan(s, 9, 56)
    else:                                                                    # telapak menggenggam robekan langit
        s.ell(42, 57, 6, 6, "purple", glow=True)
        s.ell(42, 57, 3.6, 4, "crystal", line=0, glow=True)
        s.dot([(9, 55), (10, 56), (10, 57), (9, 58), (10, 59)], "white", 5, glow=True)
        for k in range(4):
            s.lok([(3 + k * 4, 64), (4 + k * 3.6, 60)], 1.7, 1.3, s.kulit, line=1)


def murid(s, r):
    R = "hair"
    geser(s, r, 32, 38)
    for a in (-1, 1):                                                          # dua cepol kecil
        s.ell(s.o[0] + a * 10, s.o[1] - 15, 5, 4.8, R, top=4)
        s.grs([(a * 10 - 2, -16), (a * 10, -18), (a * 10 + 2, -15), (a * 10, -13)], R, 1)
        s.lok([(a * 10 - 3, -11), (a * 10 + 3, -11)], 1, 1, "teal")
    s.cel([(-11, -8), (-13, 2), (-10, 10), (10, 10), (13, 2), (11, -8)], R, 1, hl=0)
    s.leher(3, 53)
    s.at(32, 0)
    s.bahu(17, 53, "white")                                                     # jubah kebesaran
    s.cel([(-9, 66), (-9, 56), (-6, 52), (8, 52), (11, 56), (11, 66)], "teal", 3, sh=(2, 0), keras=True)       # rompi hijau
    s.kerah("white", y=52, dalam="bone", w=3.4, bi=4)
    s.lipat([[(-11, 60), (-10, 65)], [(11, 60), (11, 65)]], "white", 2)
    geser(s, r, 32, 38)
    s.muka(w=11, rahang=.8, lancip=3.4, dagu=12, pipi=.8)
    s.telinga(-12, 2, 2.4, 3)
    s.cel([(-12, 0), (-13, -8), (-8, -15), (0, -17), (8, -15), (13, -8), (12.4, 0), (10, -5), (0, -7), (-10, -5)], R, 2)
    for q in ([(-4, -13), (-10, -9), (-11, -3)], [(-3, -13), (-6, -8), (-7, -3)], [(0, -13), (-2, -8), (-2, -4)], [(2, -13), (4, -8), (3, -4)], [(4, -13), (9, -8), (10, -2)]):
        s.lok(q, 2.8, .5, R)
    s.lok([(1, -15), (0, -20), (5, -22), (7, -19)], 1.5, .4, R)                      # jambul
    s.kilau(R, -13, .05)
    s.teduh(R)
    s.mata(y=1, w=6, h=7, iris="brown", jarak=3, tinggi=2, lentik=False, alis=R, ai=1)
    s.hidung(5)
    s.mulut(y=8, w=5, tawa=True)
    if r == "senyum":
        s.dot([(2, 8)], "bibir", 0)                                             # gigi tanggal
    s.pipi(y=5, kuat=2 if r in ("senyum", "marah") else 1)
    s.lok([(6.5, 6), (9.4, 5)], .9, .9, "bone", line=0)                             # plester
    if r == "sedih":
        s.tetes([(-7, 6), (7, 6), (-8, 10)])
    if r == "kaget":
        s.tetes([(11, -5)])


def ambar(s, r):
    s.kulit = "k_terang"
    R, F = "fur_fox", "fur_fox"
    naik = {"marah": 2, "kaget": 3, "sedih": -4}.get(r, 0)
    s.at(32, 0)
    for a in (-1, 1):                                                          # sembilan ekor
        for q in ([(8, 60), (22, 59), (29, 50)], [(8, 56), (23, 46), (28, 33 - naik)], [(8, 50), (22, 34), (26, 17 - naik)], [(6, 44), (15, 24), (17, 6 - naik)]):
            q = [(a * x, y) for x, y in q]
            s.lok(q, 3, 1, F, mid=6.4, top=4)
            s.lok([((q[1][0] + q[2][0] * 2) / 3, (q[1][1] + q[2][1] * 2) / 3), q[2]], 3.4, .6, "bone", line=0)
    geser(s, r, 32, 30)
    s.cel([(-11, -10), (-14, 4), (-15, 20), (-12, 34), (12, 34), (16, 20), (14, 4), (11, -10), (0, -16)], R, 1, hl=0)
    s.leher(3.8)
    s.at(32, 0)
    s.bahu(20, 49, "purple", 2)
    s.kerah("bone", y=47, dalam="cloth_r", w=4)
    s.lipat([[(-13, 57), (-12, 65)], [(14, 57), (12, 65)]], "purple", 1)
    for x, y in ((-15, 58), (16, 61), (17, 55)):
        s.dot([(x, y), (x + 1, y), (x, y + 1), (x + 1, y - 1)], "gold", 4)
    geser(s, r, 32, 30)
    t = {"sedih": 4, "kaget": -2, "marah": 2}.get(r, 0)
    for a in (-1, 1):                                                        # telinga rubah
        s.cel([(a * 3, -13), (a * (11 + t * .8), -29 + t, 1), (a * 14, -8)], R, 3)
        s.cel([(a * 6, -13), (a * (10.6 + t * .7), -24 + t, 1), (a * 12, -10)], "peach", 3, hl=0, line=1)
        s.dot([(a * (11 + t * .8), -28 + t), (a * (11 + t * .8), -27 + t), (a * (11 + t * .8) - a, -26 + t)], "black", 2)
    s.muka(w=10, rahang=.58, lancip=1.5, dagu=14)
    s.cel([(-11.4, 1), (-12, -8), (-7, -15), (0, -17), (7, -15), (12, -8), (11.6, 1), (9.4, -4), (4, -12), (0, -13), (-3, -12), (-9, -4)], R, 2)
    s.lok([(0, -15), (-5, -11), (-8.6, -5), (-10, 4)], 2.4, .8, R)
    s.lok([(1, -15), (7, -11), (10, -5), (11, 4)], 2.4, .8, R)
    s.lok([(-10, -4), (-13, 8), (-11, 20), (-14, 32)], 2.4, .8, R, mid=2.8)
    s.lok([(10, -4), (13, 8), (12, 20), (15, 32)], 2.2, .8, R, mid=2.6)
    s.kilau(R, -13, .05)
    s.teduh(R)
    s.dot([(1, -11), (1, -10), (0, -9), (1, -9), (2, -9), (0, -8), (1, -8), (2, -8), (1, -7)], "cloth_r", 3)              # tanda dahi
    s.mata(w=7, h=5, iris="gold", alis=R, ai=0, tinggi=3, galak=1 if r == "biasa" else 0, warna_bulu="black", sipit=1 if r == "biasa" else 0)
    for a in (-1, 1):                                                          # celak merah
        s.dot([(1 + a * 11 - (a < 0), 2), (1 + a * 10 - (a < 0), 3), (1 + a * 9 - (a < 0), 3)], "cloth_r", 3)
    s.hidung()
    s.mulut(w=5, bibir="cloth_r", bentuk={"biasa": "miring", "senyum": "naik"}.get(r))
    if r in ("marah", "senyum"):
        s.dot([(-1, 10), (4, 10)], "white", 5)
    for a in (-1, 1):                                                          # kumis rubah
        s.dot([(1 + a * 6, 7), (1 + a * 7, 7), (1 + a * 6, 9), (1 + a * 7, 10)], s.kulit, 2)
    if r == "sedih":
        s.tetes([(-7, 6)])


def permaisuri(s, r):
    s.kulit = "k_es"
    R = "r_salju"
    s.at(32, 0)
    for a in (-1, 1):                                                          # kerah kristal
        for x, y, w in ((29, 34, 4), (24, 27, 4), (19, 33, 4), (14, 38, 3)):
            s.cel([(a * (x - 9), 64), (a * x, y), (a * (x - 9 + w * 1.7), 64)], "crystal", 3, sh=(2, 0), keras=True)
            s.grs([(a * (x - 1), y + 4), (a * (x - 7), 60)], "crystal", 5)
    geser(s, r, 32, 32)
    s.cel([(-11, -10), (-13, 6), (-14, 22), (-12, 34), (12, 34), (14, 22), (13, 6), (11, -10)], R, 2, hl=0)
    s.leher(3.8, 50)
    s.at(32, 0)
    s.bahu(20, 50, "blue", 2)
    s.cel([(-6, 50), (7, 50), (1, 66)], "ice", 3, sh=(2, 0), keras=True)
    s.grs([(-7, 50), (1, 65), (8, 50)], "metal", 5)
    for y in (54, 59):
        s.ell(33, y, 1.6, 2, "crystal", top=5)
    geser(s, r, 32, 32)
    s.muka(w=9.8, rahang=.62, lancip=1.8, dagu=14.4)
    s.cel([(-11, 2), (-12, -8), (-7, -15), (0, -17), (7, -15), (12, -8), (11.4, 2), (9.4, -5), (1, -12), (-9, -5)], R, 3)
    for a in (-9, -5, -1.6, 3.6, 7, 10):
        s.grs([(1, -16), (a * .75, -12), (a, -5)], R, 1)
    s.lok([(-10, -5), (-12, 8), (-11, 20), (-12, 32)], 2.2, 1.4, R)
    s.lok([(10, -5), (12, 8), (12, 20), (13, 32)], 2, 1.4, R)
    for x, h, w in ((-10, 10, 2), (-6, 14, 2.2), (-2.6, 11, 2), (1, 20, 2.8), (4.6, 11, 2), (8, 14, 2.2), (12, 10, 2)):     # mahkota es
        y = -13 - (12 - abs(x - 1)) * .25
        s.cel([(x - w, y + 1), (x * 1.25 - .5, y - h * .82), (x + w, y + 1)], "ice", 4, sh=(2, 0), hl=1, line=2, keras=True)
    s.lok([(-11, -12), (1, -15.4), (13, -12)], 1.3, 1.3, "metal", top=5)
    s.ell(s.o[0] + 1, s.o[1] - 15, 2, 2.4, "cloth_r")                             # serat pita merah yang sama
    s.teduh(R)
    s.mata(w=7, h=5, iris="ice", alis=R, ai=1, tinggi=3, galak=.8 if r == "biasa" else 0, warna_bulu="r_biru", bentuk={"senyum": "tutup", "sedih": "buka"}.get(r))
    s.hidung()
    s.mulut(w=4, bibir="blue")
    s.r[s.ada("bibir")] = NAMES.index("blue")
    s.grs([(6, -11), (4, -8), (6, -6)], "blue", 3)                  # retak beku
    s.grs([(9, 3), (7, 5), (8, 7), (6, 9)], "blue", 3)
    if r in ("sedih", "senyum"):
        s.tetes([(-6, 5), (-7, 9)] if r == "sedih" else [(-7, 6)])
    if r == "marah":
        s.grs([(-8, 2), (-6, 5), (-8, 8), (-5, 10)], "blue", 3)


def karam(s, r):
    s.kulit = "k_arwah"
    geser(s, r, 31, 31)
    s.lok([(-9, 0), (-15, 8), (-14, 18), (-19, 28)], 3, .8, "forest")
    s.lok([(9, 0), (15, 8), (15, 18), (20, 27)], 3, .8, "forest")
    s.leher(5)
    s.at(32, 0)
    s.bahu(28, 48, "blue", 2)
    s.cel([(-6, 48), (7, 48), (2, 66)], "k_arwah", 2, hl=0, keras=True)
    s.cel([(-9, 43), (-17, 46), (-20, 55), (-12, 57), (-3, 68, 1), (-5, 52)], "blue", 2, sh=(2, 1))
    s.cel([(10, 43), (18, 46), (21, 55), (13, 57), (4, 68, 1), (6, 52)], "blue", 2, sh=(2, 1))
    for a in (-1, 1):                                                          # epolet berteritip
        s.ell(32 + a * 22, 51, 6, 3.4, "gold", dim=1)
        for k in range(4):
            s.lok([(a * 22 - 4 + k * 3, 53), (a * 22 - 4 + k * 3, 58)], 1, .7, "gold", dim=1)
        s.ell(32 + a * 19, 50, 2, 2, "bone")
        s.dot([(a * 19, 50)], "bone", 0)
    geser(s, r, 31, 31)
    s.muka(w=10.6, rahang=.8, lancip=4, dagu=15)
    s.dot([(-7, 6), (-7, 7), (-6, 8), (8, 6), (8, 7), (7, 8)], s.kulit, 2)
    for a in (-1, 1):                                                        # rongga mata menyala
        x = 1 + a * 6
        s.ell(s.o[0] + x, s.o[1] + .5, 3.8, 3.4 + (r == "kaget"), "k_arwah", line=0)
        m = np.hypot((s.X - s.o[0] - x) / 3.6, (s.Y - s.o[1] - .5) / (3.2 + (r == "kaget"))) <= 1
        s.i[m] = 0
        if r == "senyum":
            s.grs([(x - 2, 1), (x, -1), (x + 2, 1)], "qi", 4)
        else:
            q = .8 if r == "sedih" else 0
            s.ell(s.o[0] + x + .5, s.o[1] + .8 + q, 1.7, 1.8 if r != "sedih" else 1.2, "qi" if r != "marah" else "lava", line=0)
            s.dot([(x, 0 + round(q))], "qi" if r != "marah" else "lava", 5)
        dy = {"sedih": (-1, 2), "marah": (2, -1), "kaget": (-3, -3), "senyum": (-1, 0)}.get(r, (0, 0))
        s.lok([(1 + a * 2, -4 + dy[0]), (1 + a * 10, -5 + dy[1])], 1.4, .8, "forest", top=4, line=0)
    s.hidung(6, 1)
    s.mulut(y=11, w=6, bentuk={"kaget": "teriak", "marah": "teriak"}.get(r))
    s.r[s.ada("bibir")] = NAMES.index("k_arwah")
    n = 3 if r in ("kaget", "marah") else 0
    for x, z, q in ((-9, -13, 2), (-6, -7, 2.4), (-2, -4, 2.4), (2, 3, 2.4), (6, 7, 2.4), (9.6, 14, 2)):       # janggut rumput laut
        s.lok([(x, 12 + abs(x) * -.5 + n * (abs(x) < 5)), (x * 1.1 + 1, 19 + n), (z, 27), (z + 2, 32 - abs(z) * .4)], q, .6, "scale_g", top=4)
    s.lok([(1, 9), (-5, 9), (-9, 13)], 1.7, .6, "scale_g")
    s.lok([(2, 9), (7, 9), (11, 13)], 1.7, .6, "scale_g")
    # topi miring
    s.cel([(-17, -5), (-20, -12), (-12, -14), (-8, -25), (4, -27), (12, -21), (14, -11), (19, -5), (17, 0), (8, -6), (-4, -9), (-12, -7)], "malam", 2, sh=(3, 2))
    s.lok([(-17, -6), (-4, -10), (8, -7), (17, -1)], 1.2, 1.2, "gold", dim=1)
    s.grs([(-12, -13), (0, -15), (13, -10)], "malam", 0)
    s.dot([(1, -23), (0, -22), (2, -22), (1, -21), (-1, -20), (0, -20), (1, -20), (2, -20), (3, -20), (1, -19), (1, -18), (1, -17), (0, -16), (1, -16), (2, -16),
           (-1, -17), (3, -17), (-2, -18), (4, -18)], "gold", 4)                    # jangkar
    for x, y, q in ((10, -16, 2.2), (13, -12, 1.6), (-10, -17, 1.7)):
        s.ell(s.o[0] + x, s.o[1] + y, q, q, "bone")
        s.dot([(x, y)], "bone", 0)
    s.tetes([(-19, -8), (18, 4)] + ([(-6, 5)] if r == "sedih" else []), "qi")


TOKOH = [kau, tetua, alkemis, pedagang, kitab, laras, sumi, lodra, bayu, wulung, suri, nadira, genta, kirana, tuan_salju, melati, arga, murid, ambar, permaisuri, karam]


def potret(f):
    im = np.zeros((64, 320, 4), np.uint8)
    for i, r in enumerate(RAUT):
        s = P(r)
        f(s, r)
        im[:, i * 64:i * 64 + 64] = s.out()
    Image.fromarray(im).save(ART / f"wajah_{f.__name__}.png")
    return im


# ============================================================ lembar gerak 24x32, susunan sama dengan player.png
H = mc.HEAD
KEPALA = {
    "laras": {"front": ["......g.g.g.", "......bccbg.", "...bccbddcb.", "..bcdddbccb.", ".bcddddccba.", ".bcdddcccba.", ".bcdcssccba.", ".bccsssscba.", ".bcsssssrba.",
                        ".bcsEssErba.", ".bbsessesba.", ".gbqsmsraba.", "..b.qrrq.ba.", ".bb......b.."],
              "back": [".g.g.g......", ".gbccb......", ".bcddbccb...", "..bccbdddcb.", ".bcdddddccb."] + H["back"][5:],
              "side": ["..g.g.g.....", "..bccbg.....", ".bcddcb.....", "..bccbddcb..", "..bcdddccb.."] + H["side"][5:]},
    "bayu": {"front": ["......W.....", "....bWWb....", "...bcdWWcb..", "..bcdddccb..", ".bcdddcccba.", ".bcdcddccba.", ".bcscdccrba.", ".bcsscsrrba.", ".bsbbssbbba.",
                       ".bqsEssErb..", "..qsessesb..", "..qqsmsrq...", "...qqrrq....", "............"],
             "back": ["............", "....bWWb....", "...bWWWWb...", "...bcddcb..."] + H["back"][4:],
             "side": ["............", "...bcWW.....", "..bcdWWb....", "..bcdddccb..", "..bcdddccb..", ".bcdddcccb..", ".bcddcccrb..", ".bcddccrrs..", ".bcdcqrrbb..",
                      ".bccbqrrEs..", "..bbqqrress.", "...bqqrrrm..", ".....qrrr...", "............"]},
    "kirana": {"front": [".XX..XX.....", ".XxXXxX.....", "..XxxXdcb...", ".XXcXXdccb..", ".bcddddccba.", ".bcddddccba.", ".bcdbdbccba.", ".bbcbcbcbba.", ".bcsssssrba.",
                         ".bcsEssErba.", ".bbsessesba.", ".bbqsmsraba.", ".bb.qrrq.ba.", ".b........b."],
               "back": [".....XX..XX.", ".....XxXXxX.", "...bcdXxxX..", "..bcddXXcXX."] + H["back"][4:],
               "side": [".XX..XX.....", ".XxXXxX.....", "..XxxXcb....", ".XXdXXccb..."] + H["side"][4:9] + [".bccbqrrEs..", ".abcbqrrers."] + H["side"][11:]},
}
BUSANA = {"laras": dict(robe="bata", trim="gold", sash="gold", hair="hair", rib="gold", sheath=False),
          "bayu": dict(robe="malam", trim="r_perak", sash="metal", hair="r_biru", rib="metal"),
          "kirana": dict(robe="ice", trim="white", sash="cloth_r", hair="r_salju", rib="cloth_r", steel="ice", sheath=False, eye=("qi", 2))}


def kipas(c, a, b, st):
    """Senjata Laras: kipas lentera, menggantikan pedang di gerak serang."""
    t = math.atan2(b[1] - a[1], b[0] - a[0])
    U = [(a[0] + 8.4 * math.cos(t + k * .3), a[1] + 8.4 * math.sin(t + k * .3)) for k in range(-3, 4)]
    c.poly([a] + U, "bata", idx=4)
    for k, u in enumerate(U):
        if k % 2:
            c.seg(a, u, "gold", 3)
    for u, v in zip(U, U[1:]):
        c.seg(u, v, "gold", 4)


def laku(nama):
    st = BUSANA[nama] | {"head": KEPALA[nama]}
    R = st["hair"]

    def fn(c, f, d):
        y = 5 if f == 6 else 2 if f in (5, 7) and not (f == 7 and d == 2) else 1 + (0, -1, 0, -1)[f] if f < 4 else 1          # atap kepala
        lag = (0, 1, 0, -1)[f] if f < 4 else 0
        depan = d == 0 or (f == 6 and d == 2)
        x = {4: 11, 5: 8, 7: 13}.get(f, 12) + {5: 2.1, 4: -1.4, 7: 2.8}.get(f, 0) - 6 if d == 2 and f != 6 else 6             # tepi kiri kepala
        if nama == "bayu" and depan:
            c.tube([(12, y + 2), (5.4, y + 2.6), (3.6, y + 7), (4 - lag, y + 12)], [1.6, 2.2, 1.9, .7], R, top=4)
        if nama == "kirana" and depan:
            for s in (-1, 1):
                c.tube([(12 + s * 4, y + 8), (12 + s * 7, y + 14), (12 + s * 9 + lag, min(y + 21, 27))], [2.4, 2.4, .8], R, top=4)
        mc.human(c, d, f, st if d < 2 or nama != "bayu" else st | {"longhair": False})
        if nama == "laras" and depan:
            c.tube([(7.4, y + 9), (6.8, y + 14), (8.4 + lag * .5, y + 18.5)], [1.4, 1.7, .7], R, top=4)
        if nama == "bayu":
            if depan:
                c.ell(6.6, y + 15, 2.8, 2, "metal")
                c.px([(5, y + 16), (6, y + 16), (7, y + 16)], "metal", 1)
            elif d == 1:
                c.ell(17.4, y + 15, 2.8, 2, "metal")
            else:
                L = [(x + 4, y + 2), (x - .4, y + 3), (x - 1.6 - abs(lag), y + 8), (x - .6 - abs(lag), y + 13)]
                if f in (5, 7):
                    L = [(x + 4, y + 2), (x - .4, y + 2.4), (x - 4, y + 4.6), (x - 6, y + 4)]
                c.tube(L, [1.4, 2, 1.8, .6], R, top=4, line=1)
        if nama == "kirana":
            if depan:
                for s in (-1, 1):
                    c.tube([(12 + s * 4.6, y + 9), (12 + s * 5, y + 13), (12 + s * 4.4, y + 17)], [1.2, 1.3, .6], R, top=5, line=1)
                c.px([(10, y + 13), (11, y + 14), (12, y + 14), (13, y + 13), (9, y + 13), (14, y + 13)], "white", 5)
            elif d == 1:
                c.poly([(7.4, y + 9), (16.6, y + 9), (17.6 + lag, y + 19), (14.6 + lag, 27), (12 + lag, 25), (9.6 + lag, 27), (6.4 + lag, y + 19)], R, top=5, line=1)
                for q in (10, 13.6):
                    c.seg((q, y + 11), (q + lag, 24), R, 2)
                c.seg((16, y + 3), (18 + lag, y + 9), "cloth_r", 3)
            else:
                L = [(x + 3, y + 9), (x + .6 - abs(lag), y + 15), (x - 1.4 - abs(lag) * 2, y + 23)]
                if f in (5, 7):
                    L = [(x + 3, y + 8), (x - 1.6, y + 11), (x - 6, y + 11)]
                c.tube(L, [2.4, 2.4, .8], R, top=5, line=1)
    asli, mc.blade = mc.blade, kipas if nama == "laras" else mc.blade
    mc.sheet("laku_" + nama, 24, 32, 8, fn, rows=3)
    mc.blade = asli
    a = np.array(Image.open(ART / f"laku_{nama}.png"))
    assert a.shape == np.array(Image.open(ART / "player.png")).shape
    return a


def main(out=None, *ids):
    T = [f for f in TOKOH if not ids or f.__name__ in ids]
    ims = {f.__name__: potret(f) for f in T}
    for n, a in ims.items():
        for i in range(5):
            assert (a[:, i * 64:i * 64 + 64, 3] > 0).sum() > 900, n
            assert i == 0 or (a[:, :64] != a[:, i * 64:i * 64 + 64]).any(), (n, "raut sama")
    gerak = [laku(n) for n in BUSANA if not ids or n in ids]
    if out:
        if gerak:
            t = np.vstack(gerak)
            bg = Image.new("RGBA", (t.shape[1], t.shape[0]), (78, 122, 74, 255))
            bg.alpha_composite(Image.fromarray(t))
            bg.resize((bg.width * 7, bg.height * 7), 0).convert("RGB").save(f"{out}/laku.png")
        L = list(ims.values())
        for k in range(0, len(L), 3):
            t = np.vstack(L[k:k + 3])
            bg = Image.new("RGBA", (t.shape[1], t.shape[0]), (85, 128, 111, 255))
            bg.alpha_composite(Image.fromarray(t))
            bg.resize((bg.width * 6, bg.height * 6), 0).convert("RGB").save(f"{out}/wajah{k // 3}.png")


if __name__ == "__main__":
    main(*sys.argv[1:])
