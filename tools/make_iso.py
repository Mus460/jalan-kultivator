"""Bangunan bersisi dua untuk gaya 2,5D: python tools/make_iso.py
Bentuk dihitung di ruang (x timur, y selatan, z atas), diproyeksikan sama dengan World.MIRING, lalu disimpan sebagai gambar piksel.
Titik (0,0,0) = tengah sisi selatan tapak = World.buildings[].pos. Keluaran: game/art/iso_b_*.png + game/logic/iso.gd."""
import numpy as np
import re
from PIL import Image
from palette import RAMP, ART

TUJUAN = ART.parent / "logic" / "iso.gd"

R = {k: np.array(v, float) for k, v in RAMP.items()}
hx = lambda s: np.array([[int(h[i:i + 2], 16) for i in (0, 2, 4)] for h in s.split()], float)
R["biru"] = hx("151a3c 1f2b5e 2c4386 4464b0 6c90d4 a8c6f0")
R["nila"] = hx("1c1734 2e2650 463c70 655a92 8a80b4 b9b2d6")
R["bata"] = hx("2c1522 4e2430 743634 9c5042 c0704f dfa070")
R["ungu"] = hx("2c2658 453c82 6a5eb0 9186d2 b9b0ea e2dcfb")
R["jerami"] = hx("2e2c2a 4d4a35 716c45 959058 b8b474 dcd89c")
R["pasir"] = hx("3a2a38 5d4348 7d6058 a08068 c2a47e e2caa0")
R["es"] = hx("2c4a86 4678b4 6ea6d6 9ccdec cdeefa ffffff")
TEDUH = np.array([0.64, 0.66, 0.82])      # sisi timur membelakangi matahari
BAYU = np.random.default_rng(7).random((64, 64))
acak = lambda a, b: BAYU[np.asarray(a).astype(int) % 64, np.asarray(b).astype(int) % 64]


class Iso:
    busur = 3 * np.pi / 4 + .2      # sisi tabung yang terlihat dari tenggara
    def __init__(s): s.p = []; s.lampu = []; s.sisi = set(); s.ky = 0; s.lebar = 0; s.lampu_depan = []      # ky > 0: gambar depannya dibuat dari model ini juga

    def add(s, x, y, z, c, m=None):
        x, y, z = np.broadcast_arrays(np.asarray(x, float), y, z)
        c = np.broadcast_to(c, x.shape + (3,))
        if m is None: m = np.ones(x.shape, bool)
        m = np.broadcast_to(m, x.shape)
        s.p.append(np.column_stack([x[m], y[m], z[m], c[m]]))

    def selatan(s, x0, x1, y, z0, z1, mat, g=1.0):
        a, b = np.meshgrid(np.arange(x0 + .25, x1, .5), np.arange(z0 + .25, z1, .5))
        c, m = mat(np.floor(a - x0), np.floor(b - z0), x1 - x0, z1 - z0)
        s.add(a, y, b, c * g, m)

    def timur(s, x, y0, y1, z0, z1, mat, g=1.0):      # a dihitung dari sudut selatan ke utara
        a, b = np.meshgrid(np.arange(y0 + .25, y1, .5), np.arange(z0 + .25, z1, .5))
        c, m = mat(np.floor(y1 - a), np.floor(b - z0), y1 - y0, z1 - z0)
        s.sisi.add(len(s.p)); s.add(x, a, b, c * TEDUH * g, m)

    def atas(s, x0, x1, y0, y1, z, mat):
        a, b = np.meshgrid(np.arange(x0, x1, .4), np.arange(y0, y1, .4))
        c, m = mat(np.floor(a - x0), np.floor(b - y0), x1 - x0, y1 - y0)
        s.add(a, b, z, c, m)

    def kotak(s, x0, x1, y0, y1, z0, z1, mat, top=None):
        s.selatan(x0, x1, y1, z0, z1, mat); s.timur(x1, y0, y1, z0, z1, mat); s.atas(x0, x1, y0, y1, z1, top or mat)

    def tabung(s, cx, cy, r, z0, z1, ramp, r1=None, hias=None):
        r1 = r if r1 is None else r1
        t, z = np.meshgrid(np.linspace(-np.pi / 4 - .2, s.busur, max(12, int(r * 9))), np.arange(z0, z1, .4))
        q = r + (r1 - r) * (z - z0) / max(z1 - z0, .1)
        k = np.clip(np.round(2.6 + 1.9 * np.cos(t - 2.0)), 0, 5).astype(int)
        c = R[ramp][k]
        if hias: c = hias(c, t, z - z0, k)
        s.add(cx + q * np.cos(t), cy + q * np.sin(t), z, c)
        if r1 > .5:
            a, b = np.meshgrid(np.arange(-r1, r1, .4), np.arange(-r1, r1, .4))
            s.add(cx + a, cy + b, z1, R[ramp][4], a * a + b * b < r1 * r1)

    def bola(s, cx, cy, cz, r, ramp, tinggi=1.0, geser=0):
        t, u = np.meshgrid(np.linspace(0, 2 * np.pi, 60), np.linspace(-1.5, 1.5, 40))
        nx, ny, nz = np.cos(t) * np.cos(u), np.sin(t) * np.cos(u), np.sin(u)
        k = np.clip(np.round(2.8 + geser + 2.2 * (-.35 * nx + .45 * ny + .7 * nz)), 1, 5).astype(int)
        s.add(cx + r * nx, cy + r * ny, cz + r * tinggi * nz, R[ramp][k])

    def lentera(s, x, y, z, ramp="cloth_r"):
        s.tabung(x, y, .6, z + 2, z + 6, "wood")
        s.bola(x, y, z, 2.6, "fire" if ramp == "cloth_r" else ramp, 1.1, .6)
        s.lampu.append((x - y, (x + y) / 2 - z, 44))

    def atap(s, x0, x1, y0, y1, z0, h, hip, ramp, naik=5, gaya="genteng", ujung="gold", tepi=3):
        X, Y = np.meshgrid(np.arange(x0, x1, .25), np.arange(y0, y1, .25))
        dx, dy, hy = np.minimum(X - x0, x1 - X), np.minimum(Y - y0, y1 - Y), (y1 - y0) / 2
        sx, sy = dx / hip, dy / hy
        t = np.minimum(np.minimum(sx, sy), 1)
        lif = lambda a, b: naik * np.clip(1 - np.hypot(a, b) / 24, 0, 1) ** 2
        Z = z0 + h * (.55 * t + .45 * t * t) + lif(dx, dy)
        ns = sy <= sx
        q = np.where(ns, np.floor(X - (x0 + x1) / 2), np.floor(Y - (y0 + y1) / 2)).astype(int)
        d = np.where(ns, dy, dx)
        k = np.where(ns, np.where(Y > (y0 + y1) / 2, 3, 2), np.where(X > (x0 + x1) / 2, 2, 3))
        if gaya == "genteng":
            k = k + np.where(q % 4 == 0, -1, 0) + np.where(q % 4 == 2, 1, 0) - (np.floor(d).astype(int) % 5 == 4)
            k = k + np.where(acak(q // 4 + 9, d // 5 + 3 * ns) > .88, 1, 0)
            k = np.where((d < 2) & (q % 4 != 0), 4, k)
            col = R[ramp][np.clip(k, 0, 5)]
        elif gaya == "jerami":
            k = k + np.where(acak(q, d // 4) > .7, 1, 0) - np.where(acak(q + 7, d // 3) > .75, 1, 0) - (np.floor(d).astype(int) % 7 == 6)
            col = R[ramp][np.clip(k, 0, 5)]
        else:      # kain bergaris
            belang = (q // 6) % 2 == 0
            col = np.where(belang[..., None], R[ramp][np.clip(k + 1, 0, 5)], R["plaster"][np.clip(k + 1, 0, 5)])
        jurai = np.abs(sx - sy) * min(hip, hy) < 1.3
        jurai &= t < .98
        if gaya != "kain":
            col = np.where(jurai[..., None], R[ramp][np.where(X + Y > x1 + y0 + 1, 4, 5)], col); Z = Z + jurai * 1.5
        s.add(X, Y, Z, col)
        for sisi in (0, 1):      # lisplang di bawah tepi
            a0, a1 = (x0, x1) if sisi == 0 else (y0, y1)
            a, b = np.meshgrid(np.arange(a0, a1, .4), np.arange(-tepi, 0, .4))
            da = np.minimum(a - a0, a1 - a)
            c = np.where((np.floor(b) == -1)[..., None], R[ramp][1], R["wood" if gaya != "kain" else ramp][1 + (np.floor(a).astype(int) % 4 == 1)])
            zz = z0 + lif(da, 0) + b
            s.add(*((a, y1 - .2) if sisi == 0 else (x1 - .2, a)), zz, c * (1 if sisi == 0 else TEDUH))
        # bubungan
        rx0, rx1, my = x0 + hip, x1 - hip, (y0 + y1) / 2
        if rx1 - rx0 > 2:
            s.kotak(rx0 - 1, rx1 + 1, my - 1.5, my + 1.5, z0 + h - 1, z0 + h + 3, lambda a, b, w, t: (R[ramp][np.where(b >= t - 1, 5, np.where(a.astype(int) % 6 == 0, 2, 4))], None))
            if ujung:
                for e in (rx0 - 1, rx1 + 1): s.bola(e, my, z0 + h + 4, 2.6, ujung, 1.2)
        elif ujung:
            s.tabung(my * 0 + (x0 + x1) / 2, my, 2.6, z0 + h - 2, z0 + h + 3, ujung, 2)
            s.tabung((x0 + x1) / 2, my, 1.8, z0 + h + 3, z0 + h + 14, ujung, .3)
        if ujung and naik:
            for ex, ey in ((x0, y1), (x1, y1), (x1, y0), (x0, y0)): s.bola(ex, ey, z0 + naik + 1, 1.5, ujung)

    def teduh(s, P):
        """Bayangan jatuh: titik yang tertutup titik lain di arah matahari (barat daya, atas). Sisi timur sudah diredupkan sendiri."""
        l = np.array([-.42, .52, .74]); u = np.cross(l, (0, 0, 1)); u /= np.hypot(*u[:2]); v = np.cross(l, u)
        a, b = (np.floor(P[:, :3] @ q / 1.3).astype(int) for q in (u, v)); d = P[:, :3] @ l
        i = (a - a.min()) * (b.max() - b.min() + 1) + b - b.min(); M = np.full(i.max() + 1, -1e9); np.maximum.at(M, i, d)
        sisi = np.concatenate([np.full(len(q), k in s.sisi) for k, q in enumerate(s.p)])
        return (M[i] - d > 5) & ~sisi

    def gambar(s, nama, bayang=False):
        P = np.concatenate(s.p)
        return s._lukis(nama, P, np.floor(P[:, 0] - P[:, 1]).astype(int), np.floor((P[:, 0] + P[:, 1]) / 2 - P[:, 2]).astype(int), P[:, 0] + P[:, 1] + P[:, 2], bayang)

    def depan(s, nama, lebar, ky=.6, bayang=False):
        """Gambar tampak depan (gaya klasik) dari model yang sama: lebar tetap, (0,0,0) di tengah bawah."""
        P = np.concatenate(s.p)
        return s._lukis(nama, P, np.floor(P[:, 0]).astype(int), np.floor(P[:, 1] * ky - P[:, 2]).astype(int), P[:, 1] + P[:, 2] * ky, bayang, lebar)

    def _lukis(s, nama, P, sx, sy, D2, bayang, lebar=0):
        x0, y0 = sx.min() - 2, sy.min() - 2
        W, H = sx.max() - x0 + 3, sy.max() - y0 + 3
        D = np.full(W * H, -1e9)
        i = (sy - y0) * W + sx - x0
        o = np.argsort(D2, kind="stable")
        C = np.zeros((W * H, 3)); C[i[o]] = P[o, 3:]; D[i[o]] = D2[o]
        if bayang:
            T = np.zeros(W * H); T[i[o]] = s.teduh(P)[o]; T = T.reshape(H, W)
            T = sum(np.roll(T, (a, b), (0, 1)) for a in (-1, 0, 1) for b in (-1, 0, 1)) >= 5
            C[T.ravel()] *= (.70, .68, .84)
        D = D.reshape(H, W); C = C.reshape(H, W, 3); A = D > -1e8
        # lubang satu piksel ditambal
        for _ in range(2):
            n = sum(np.roll(A, v, (0, 1)).astype(int) for v in ((1, 0), (-1, 0), (0, 1), (0, -1)))
            for yy, xx in zip(*np.where(~A & (n >= 3))):
                y2 = yy - 1 if A[yy - 1, xx] else yy + 1
                C[yy, xx], D[yy, xx], A[yy, xx] = C[y2, xx], D[y2, xx], True
        # garis dalam: di mana benda depan memotong benda yang jauh di belakangnya
        G = np.where(A, D, 0)
        for v in ((0, 1), (0, -1), (1, 0)):
            q = np.roll(G, v, (0, 1)); a2 = np.roll(A, v, (0, 1))
            C[A & a2 & (q - G > 9)] *= (.60, .60, .72)
        tepi = ~A & (np.roll(A, (0, 1), (0, 1)) | np.roll(A, (0, -1), (0, 1)) | np.roll(A, (1, 0), (0, 1)) | np.roll(A, (-1, 0), (0, 1)))
        C[tepi] = (24, 20, 38)
        im = np.dstack([np.clip(C, 0, 255), np.where(A | tepi, 255, 0)]).astype("uint8")
        if lebar:
            q = Image.new("RGBA", (lebar, 1 - y0)); q.paste(Image.fromarray(im, "RGBA"), (lebar // 2 + x0, 0)); q.save(ART / f"{nama}.png")
            if -x0 - 1 > lebar // 2 or x0 + W - 1 > lebar // 2 or y0 + H - 2 > 1: print("terpotong:", nama, x0 + 1, x0 + W - 1, "lebar", lebar, "bawah", y0 + H - 2)
            return q.size
        Image.fromarray(im, "RGBA").save(ART / f"iso_{nama}.png")
        return (W, H, -x0, -y0)


# ---------- bahan: f(a, b, lebar, tinggi) -> warna, masker ----------
def polos(r, k=3, v=1): return lambda a, b, w, h: (R[r][np.clip(k + np.where(acak(a, b) > .9, v, 0), 0, 5)], None)
def balok(r, bw=9, bh=4):
    def f(a, b, w, h):
        g = b // bh; q = (a + (g % 2) * (bw // 2)) % bw
        k = np.where(acak((a + (g % 2) * (bw // 2)) // bw + 5, g + 11) > .6, 4, 3)
        return R[r][np.where((b % bh == 0) | (q == 0), 1, np.where(b % bh == bh - 1, np.minimum(k + 1, 5), k))], None
    return f
def papan(r, tegak=False): return lambda a, b, w, h: (R[r][np.where((a if tegak else b) % 4 == 0, 1, np.where(acak(a // 7, b // 4) > .5, 4, 3))], None)
def ubin(r): return lambda a, b, w, h: (R[r][np.where((a % 8 == 0) | (b % 8 == 0), 2, np.where(acak(a // 8, b // 8) > .7, 5, 4))], None)

def dinding(pola, kulit="plaster", tiang="redwood", bawah="redwood", kaca="gold", gelap=False):
    """pola: satu huruf per ruang. w jendela, d pintu, p polos, m gerbang bulan, o terbuka gelap, r tungku"""
    n = len(pola)
    def f(a, b, w, h):
        lb = w / n; i = np.minimum(a // lb, n - 1).astype(int); q = a - np.floor(i * lb); lb = np.floor(lb)
        jenis = np.array(list(pola))[i]
        c = R[kulit][np.where(acak(a // 3, b // 3) > .85, 3, 4)].copy()
        def isi(m, warna): c[m] = np.broadcast_to(warna, c.shape)[m]
        isi((b < 6) & (jenis != "m"), R[bawah][np.where(b == 5, 4, np.where(a % 5 == 0, 1, 2))[..., None].squeeze(-1)])
        tp = h - 7
        jw = (jenis == "w") & (q >= 5) & (q < lb - 3) & (b >= 8) & (b < tp)
        isi((jenis == "w") & (q >= 4) & (q < lb - 2) & (b >= 7) & (b < tp + 1), R["wood"][1])
        isi(jw, R[kaca][np.where(b > (8 + tp) / 2, 4, 3)]); isi(jw & (((q - 5) % 4 == 3) | ((b - 8) % 4 == 3)), R["wood"][2])
        dw = (jenis == "d") & (q >= 4) & (q < lb - 2) & (b < tp + 2)
        isi(dw, R[tiang][np.where((np.abs(q - (lb + 1) / 2) < 1), 0, 3)]); isi(dw & (b > tp * .45) & (q % 3 == 1), R[kaca][4])
        isi(dw & ((b >= tp + 1) | (q == 4) | (q == lb - 3)), R["gold"][2])
        isi((jenis == "o") & (q >= 3) & (q < lb - 1) & (b < tp + 2), hx("1a1426")[0])
        cx, ro = (lb + 1) / 2, min(lb / 2 - 2, h / 2 - 3)
        rr = np.hypot(q - cx, b - ro + 1)
        isi((jenis == "m") & (rr < ro + 2), R["stone"][4]); isi((jenis == "m") & (rr < ro), R["gold"][4]); isi((jenis == "m") & (rr < ro) & (q > cx + 1), R["wood"][1])
        rr = np.hypot((q - cx) * .9, np.maximum(b - 7, 0))
        isi((jenis == "r") & (rr < 9), R["stone"][1]); isi((jenis == "r") & (rr < 7), R["fire"][2]); isi((jenis == "r") & (rr < 4.5), R["fire"][4])
        tg = (q < 3) | (a >= w - 3)
        isi(tg, R[tiang][np.where(q == 0, 4, np.where(q == 1, 3, 2))])
        isi(b >= h - 4, R[tiang][np.where(b == h - 4, 1, 2)]); isi((b == h - 2) & (a % 6 < 2), R["gold"][3])
        c[b >= h - 6] *= .72
        return c, None
    return f

def tangga(s, x0, x1, z, r="path"):
    n = max(1, int(z // 2.5))
    for k in range(n):
        t = z * (n - k) / (n + 0.0) - 0.01
        s.kotak(x0, x1, k * 2.5, (k + 1) * 2.5, 0, max(t - z / n * .5, 1), lambda a, b, w, h: (R[r][np.where(b >= h - 1, 5, 3)], None))

def pagar(s, x0, x1, y0, y1, z, ramp="redwood", t=6):
    m = lambda a, b, w, h: (R[ramp][np.where(b >= h - 1, 4, 3)], (b >= h - 2) | (a % 7 < 2) | (b == 2))
    s.selatan(x0, x1, y1, z, z + t, m); s.timur(x1, y0, y1, z, z + t, m)

def plakat(s, x, y, z, w=20, h=9, r="blue"):
    s.selatan(x - w / 2, x + w / 2, y, z, z + h, lambda a, b, W, H: (np.where(((a < 1) | (a >= W - 1) | (b < 1) | (b >= H - 1))[..., None], R["gold"][3], np.where(((a % 5 > 1) & (b > 2) & (b < H - 2) & ((a + b) % 2 == 0))[..., None], R["gold"][5], R[r][1])), None))


# ---------- bangunan: lebar x dalam tapak dalam petak ----------
def rumah(w, d, atap="roof", pola="wdw", sisi="wp", dasar="path", z=6, t=33, h=22, **k):
    s = Iso(); x = w * 8; y = d * 16
    s.kotak(-x, x, -y, 0, 0, z, balok(dasar), ubin(dasar)); tangga(s, -7, 7, z, dasar)
    m = dinding(pola, **k); a = dinding(sisi, **k)
    s.selatan(-x + 5, x - 5, -5, z, z + t, m); s.timur(x - 5, -y + 5, -5, z, z + t, a)
    s.atap(-x - 5, x + 5, -y - 5, 5, z + t - 2, h, min(y / 2 + 5, x * .55), atap)
    n = len(pola); lb = (2 * x - 10) / n
    for i, c in enumerate(pola):
        if c in "wmr": s.lampu.append((-x + 5 + lb * (i + .5) + 5, (-x + 5 + lb * (i + .5) - 5) / 2 - z - t * .45, 56))
    return s

def aula(w, d, atap="roof", pola="wwdww", sisi="ww", dasar="path", tiang="redwood", bulan=False, **k):
    s = Iso(); x = w * 8; y = d * 16; z = 9; t = 42
    s.kotak(-x, x, -y, 0, 0, z, balok(dasar, 11, 4), ubin(dasar)); tangga(s, -15, 15, z, dasar)
    s.selatan(-x + 9, x - 9, -10, z, z + t, dinding(pola, tiang=tiang, bawah=tiang, **k)); s.timur(x - 9, -y + 6, -10, z, z + t, dinding(sisi, tiang=tiang, bawah=tiang, **k))
    n = len(pola)
    for i in range(n + 1):
        if n % 2 and i in (n // 2, n // 2 + 1): pass
        s.tabung(-x + 6 + (2 * x - 12) * i / n, -4, 2, z, z + t, tiang)
    for i in range(1, 4): s.tabung(x - 4, -4 - (y - 8) * i / 3, 2, z, z + t, tiang)
    s.atap(-x - 7, x + 7, -y - 6, 7, z + t - 2, 24, y / 2 + 4, atap, 7)
    z2 = z + t + 12; ix, iy = x * .58, y * .27
    s.selatan(-ix, ix, -y / 2 + iy, z2 - 6, z2 + 13, dinding("w" * n, tiang=tiang, bawah=tiang, **k)); s.timur(ix, -y / 2 - iy, -y / 2 + iy, z2 - 6, z2 + 13, dinding("w", tiang=tiang, bawah=tiang, **k))
    s.atap(-ix - 9, ix + 9, -y / 2 - iy - 9, -y / 2 + iy + 9, z2 + 11, 24, iy + 9, atap, 7)
    plakat(s, 0, -y / 2 + iy + 9.5, z2 + 6, 26, 10)
    if bulan: s.bola(0, -y / 2, z2 + 44, 7, "snow")
    lb = (2 * x - 18) / n
    for i in range(n): cx = -x + 9 + lb * (i + .5); s.lampu.append((cx + 10, (cx - 10) / 2 - z - 12, 64))
    s.lampu.append((x - 9 + y / 2, (x - 9 - y / 2) / 2 - z - 12, 60)); s.lampu.append((0, -y / 2 - z2, 60))
    for q in (-22, 22): s.lentera(q, 4, z + t - 9)
    return s

def pagoda(w, d, atap="roof", tingkat=4, tiang="redwood", dasar="path", **k):
    s = Iso(); x = w * 8; y = d * 16; cy = -y / 2; r = min(x, y / 2 + 3)
    s.kotak(-x, x, -y, 0, 0, 7, balok(dasar), ubin(dasar)); tangga(s, -8, 8, 7, dasar)
    z = 7
    for i in range(tingkat):
        q = r - 6 - i * 3; t = 30 if i == 0 else 19
        s.selatan(-q, q, cy + q, z, z + t, dinding("wdw" if i == 0 else "ww", tiang=tiang, bawah=tiang, **k)); s.timur(q, cy - q, cy + q, z, z + t, dinding("ww", tiang=tiang, bawah=tiang, **k))
        s.lampu.append((0, cy + q / 2 - z - 8, 42)); 
        if i: pagar(s, -q - 3, q + 3, cy - q - 3, cy + q + 3, z, tiang, 5)
        e = q + 9
        s.atap(-e, e, cy - e, cy + e, z + t - 2, 26 if i == tingkat - 1 else 12, e, atap, 5, ujung="gold" if i == tingkat - 1 else None)
        z += t + 7
    return s

def gerbang(w, atap="roof", tiang="redwood", batu="stone", tinggi=42, plak="blue", bulan=False):
    s = Iso(); x = w * 8; y = -8
    for q in ([-x + 7, x - 7] if w < 6 else [-x + 7, -x * .42, x * .42, x - 7]):
        s.kotak(q - 5, q + 5, y - 5, y + 5, 0, 6, balok(batu, 6, 6)); s.tabung(q, y, 3, 6, tinggi + 4, tiang)
    s.kotak(-x - 2, x + 2, y - 2, y + 2, tinggi - 8, tinggi - 4, polos(tiang, 3)); s.kotak(-x + 2, x - 2, y - 3, y + 3, tinggi, tinggi + 5, lambda a, b, W, H: (R[tiang][np.where(a % 8 < 3, 2, 3)], None))
    s.atap(-x - 6, x + 6, y - 11, y + 11, tinggi + 3, 11, 12, atap, 6)
    s.atap(-x * .5, x * .5, y - 10, y + 10, tinggi + 14, 13, 11, atap, 6)
    if bulan: s.bola(0, y + 8, tinggi + 8, 7, "snow")
    else: plakat(s, 0, y + 11.6, tinggi - 2, 22, 10, plak)
    for q in (-x * .55, x * .55): s.lentera(q, y + 6, tinggi - 12)
    return s

def paviliun(w, d, atap="biru"):
    s = Iso(); x = w * 8; y = d * 16; r = min(x, y / 2 + 6)
    s.kotak(-x, x, -y, 0, 0, 6, balok("stone"), ubin("stone")); tangga(s, -7, 7, 6, "stone")
    for a in (-x + 5, x - 5):
        for b in (-y + 5, -5): s.tabung(a, b, 2, 6, 34, "wood")
    pagar(s, -x + 5, x - 5, -y + 5, -y + 5, 6, "wood"); s.timur(x - 5, -y + 5, -5, 6, 12, lambda a, b, w, h: (R["wood"][3], (b >= h - 2) | (a % 6 < 2)))
    s.kotak(-6, 6, -y / 2 - 4, -y / 2 + 4, 6, 12, polos("wood", 3)); s.atap(-x - 6, x + 6, -y - 6, 6, 32, 24, min(x + 6, y / 2 + 6), atap, 6, ujung="metal")
    s.lentera(-x + 9, -2, 24); s.lentera(x - 9, -2, 24)
    return s

def bengkel(w, d):
    s = Iso(); x = w * 8; y = d * 16
    s.kotak(-x, x, -y, 0, 0, 5, balok("path"), ubin("path"))
    s.selatan(-x + 6, x - 6, -y + 8, 5, 39, papan("wood", True)); s.selatan(-x + 6, -x + 24, -6, 5, 39, papan("bark", True)); s.selatan(x - 24, x - 6, -6, 5, 39, papan("bark", True)); s.timur(x - 6, -y + 6, -6, 5, 39, papan("bark", True))
    s.selatan(-x + 24, x - 24, -10, 5, 39, dinding("o")); s.kotak(-16, 14, -8, -2, 5, 13, papan("wood")); s.bola(-6, -5, 15, 3, "gold"); s.bola(6, -5, 15, 2.5, "teal")
    s.atap(-x - 6, x + 6, -y - 6, 7, 37, 25, y / 2 + 4, "jerami", 0, "jerami", None, 5)
    return s

def tempa(atap="bata"):
    s = rumah(4, 3, atap, "rw", "pw", "path", 5, 33, 20, kulit="stone", bawah="stone", tiang="wood")
    s.kotak(12, 22, -36, -26, 38, 72, balok("stone", 6, 4), polos("black", 1)); s.kotak(9, 21, 1, 8, 0, 8, polos("metal", 3), polos("metal", 4))
    return s

def panggung(w, d):
    s = Iso(); x = w * 8; y = d * 16
    for q in np.linspace(-x + 5, x - 5, 6): s.tabung(q, -3, 2, 0, 6, "wood")
    s.kotak(-x, x, -y, 0, 5, 15, papan("wood"), papan("wood"))
    s.selatan(-x + 6, x - 6, -y + 8, 15, 62, lambda a, b, W, H: (np.where((np.hypot(a - W / 2, b - 27) < 12)[..., None], R["fire"][np.where(np.hypot(a - W / 2, b - 27) < 8, 5, 4)], np.where((b < 11 + 2.5 * np.sin(a / 4))[..., None], R["water"][np.where((b + 2 * np.sin(a / 4)).astype(int) % 5 == 0, 5, 3)], R["blue"][np.where(acak(a, b) > .97, 5, 1)])), None))
    tirai = lambda a, b, W, H: (R["cloth_r"][np.array([2, 3, 4, 3])[(a % 4).astype(int)]], None)
    s.selatan(-x + 6, -x + 22, -7, 15, 62, tirai); s.selatan(x - 22, x - 6, -7, 15, 62, tirai); s.timur(x - 6, -y + 8, -6, 15, 62, tirai)
    for q in (-x + 5, x - 5): s.tabung(q, -4, 2.2, 15, 64, "redwood")
    s.atap(-x - 7, x + 7, -y - 6, 8, 60, 22, y / 2 + 4, "nila", 7); s.atap(-x * .45, x * .45, -y / 2 - 15, -y / 2 + 15, 76, 22, 15, "nila", 6)
    plakat(s, 0, 8.5, 54, 32, 11, "cloth_r")
    for q in np.linspace(-x + 14, x - 14, 7): s.lentera(q, 7, 50)
    s.lampu.append((y - 12, -y / 2 - 30, 110))
    return s

def toko(w, d):
    s = Iso(); x = w * 8; y = d * 16; k = dict(kulit="wood", tiang="wood", bawah="wood")
    s.kotak(-x, x, -y, 0, 0, 7, papan("wood"), papan("wood"))
    s.selatan(-x + 5, x - 5, -6, 7, 38, dinding("wd", **k)); s.timur(x - 5, -y + 5, -6, 7, 38, dinding("ww", **k))
    s.atap(-x - 4, x + 4, -y - 4, 5, 36, 11, y / 2 + 2, "nila", 4, ujung=None)
    s.selatan(-x + 9, x - 9, -10, 46, 68, dinding("www", **k)); s.timur(x - 9, -y + 9, -10, 46, 68, dinding("ww", **k)); pagar(s, -x + 5, x - 5, -y + 5, -6, 46, "wood", 6)
    s.atap(-x - 2, x + 2, -y - 2, 2, 66, 24, y / 2 - 2, "nila", 6)
    for q in (-x + 6, 0, x - 6): s.lentera(q, 5, 28)
    s.lentera(-x + 4, -1, 58); s.lentera(x - 4, -1, 58)
    s.selatan(x - 3, x + 5, 3, 14, 38, lambda a, b, W, H: (np.where(((a > 1) & (a < W - 2) & (b % 6 > 1))[..., None], R["gold"][4], R["cloth_r"][3]), None))
    return s

def warung(w, d):
    s = Iso(); x = w * 8; y = d * 16
    s.kotak(-x + 2, x - 2, -y + 4, -4, 0, 14, lambda a, b, W, H: (np.where(((b > 11))[..., None], R["wood"][4], np.where((a // 5 % 2 == 0)[..., None], R["cloth_r"][3], R["cloth_r"][2])), None), papan("wood"))
    for a in (-x + 3, x - 3):
        for b in (-y + 4, -3): s.tabung(a, b, 1.4, 0, 34, "wood")
    s.tabung(-10, -y / 2, 6, 14, 20, "metal"); s.bola(-10, -y / 2, 20, 5, "gold", .4); s.bola(8, -y / 2, 16, 3, "plaster"); s.bola(16, -y / 2 + 4, 16, 3, "plaster")
    s.atap(-x - 4, x + 4, -y - 4, 6, 32, 15, y / 2 + 3, "cloth_r", 0, "kain", None, 5)
    for q in (-x + 4, 0, x - 4): s.lentera(q, 6, 24)
    return s

def istana(w, d):
    s = aula(w, d, "es", "wwdww", "www", "stone", "es", kulit="es", kaca="crystal")
    x = w * 8; y = d * 16
    for a, b, h in ((-x + 8, -y + 6, 78), (x - 8, -y + 6, 78), (-x * .5, -y + 2, 104), (x * .5, -y + 2, 104), (0, -y, 124), (x - 8, -12, 58), (-x + 8, -12, 58)):
        s.tabung(a, b, 8, 0, h * .72, "es"); s.tabung(a, b, 9, h * .72, h, "es", .3)
    return s

def gerbang_langit(w):
    s = gerbang(w, "ungu", "plaster", "plaster", 58, "purple"); return s

def gapura(w):
    s = Iso(); x = w * 8; r = 26
    tinggi = lambda a: np.where(a < 34, 52 + a // 5 * 3, np.where(a > 2 * x - 34, 92, 74))
    def bt(a, b, W, H):
        c, _ = balok("pasir", 10, 5)(a, b, W, H); g = np.hypot(a - x, np.maximum(b - 30, 0))
        c = np.where(((g < r + 5))[..., None], R["sand"][3], c); c = np.where(((b > 66) & (b < 71) & (a > 30))[..., None], R["teal"][np.where(a % 6 < 2, 5, 3)], c)
        return c, (g > r) & (b < tinggi(a)) & ~((a > 2 * x - 34) & (b > 85) & (a % 8 > 4))
    s.selatan(-x, x, 0, 0, 92, bt); s.timur(x, -15, 0, 0, 90, balok("pasir", 10, 5))
    a, b = np.meshgrid(np.arange(-x, x, .4), np.arange(-15, 0, .4)); s.add(a, b, tinggi(np.floor(a + x)), R["pasir"][4])
    b, z = np.meshgrid(np.arange(-15, 0, .4), np.arange(0, 30, .4)); s.add(-r, b, z, R["pasir"][2] * TEDUH)
    b, t = np.meshgrid(np.arange(-15, 0, .4), np.linspace(np.pi / 2, np.pi, 90)); s.add(r * np.cos(t), b, 30 + r * np.sin(t), R["pasir"][1])
    return s

def pagoda_langit(w, d):
    s = pagoda(w, d, "ungu", 3, "plaster", "plaster", kulit="plaster"); return s


def rel(mem_x):
    s = Iso(); m = lambda a, b, w, h: (R["redwood"][np.where(b >= 9, 5, np.where(b >= 7, 4, 3))], (b >= 7) & (b < 10) | (b == 3) | (a % 8 < 2))
    if mem_x: s.selatan(-8, 8, 0, 0, 11, m)
    else: s.timur(0, -16, 0, 0, 11, m)
    return s

MALAM = dict(kulit="plaster", tiang="wood", bawah="wood")
SEMUA = {      # nama: (pembuat, lebar, dalam)
    "b_hall": (lambda: aula(9, 4), 9, 4), "b_aula_bulan": (lambda: aula(10, 4, "biru", "wwmww", "ww", "stone", "wood", True), 10, 4),
    "b_house": (lambda: rumah(5, 3), 5, 3), "b_house_kabut": (lambda: rumah(5, 3, "biru", dasar="stone", **MALAM), 5, 3), "b_house_langit": (lambda: rumah(5, 3, "ungu", dasar="plaster", tiang="plaster", bawah="purple"), 5, 3),
    "b_pagoda": (lambda: pagoda(4, 3), 4, 3), "b_pagoda_kabut": (lambda: pagoda(4, 3, "biru", 4, "wood", "stone"), 4, 3),
    "b_forge": (tempa, 4, 3), "b_forge_kabut": (lambda: tempa("biru"), 4, 3),
    "b_gate": (lambda: gerbang(5), 5, 1), "b_gerbang_bulan": (lambda: gerbang(6, "biru", "wood", bulan=True), 6, 1),
    "b_paviliun": (lambda: paviliun(4, 3), 4, 3), "b_bengkel": (lambda: bengkel(6, 3), 6, 3),
    "b_lentera_rumah": (lambda: rumah(5, 3, "nila", dasar="wood", z=7, kulit="wood", tiang="wood", bawah="wood"), 5, 3), "b_lentera_toko": (lambda: toko(4, 3), 4, 3),
    "b_lentera_panggung": (lambda: panggung(9, 3), 9, 3), "b_lentera_mi": (lambda: warung(4, 2), 4, 2),
    "b_istana": (lambda: istana(11, 5), 11, 5), "b_langit_gerbang": (lambda: gerbang_langit(9), 9, 1), "b_langit_pagoda": (lambda: pagoda_langit(5, 3), 5, 3), "b_gapura": (lambda: gapura(8), 8, 1),
    "rel_x": (lambda: rel(True), 1, 0), "rel_y": (lambda: rel(False), 0, 1),
}

if __name__ == "__main__":
    import importlib.util, sys
    for q in ("benua_sekte", "benua_kota", "remake_gambar"):      # daftar titipan: ISO = {nama: (pembuat, lebar, dalam)}
        if importlib.util.find_spec(q): SEMUA.update(__import__(q).ISO)
    lama = [dict(re.findall(r'^\t"(\w+)": (.*),$', q, re.M)) for q in (TUJUAN.read_text(encoding="utf-8") + "\nconst DEPAN").split("const DEPAN")[:2]]
    pilih = tuple(sys.argv[1:])      # tanpa argumen: semua; dengan awalan nama: hanya itu, sisanya tetap
    L = ["extends RefCounted", "## Dibuat tools/make_iso.py. nama: [ukuran gambar, titik (0,0) tapak di gambar, lebar x dalam tapak px, lampu [dx, dy layar, jari-jari]]", "const B := {"]
    F = ["## Tampak depan (gaya klasik) dari model yang sama. nama: [ukuran gambar, lampu]", "const DEPAN := {"]
    tl = lambda q: "[" + ", ".join(f"[{round(a)}, {round(b)}, {c}]" for a, b, c in q) + "]"
    for n, (f, w, d) in SEMUA.items():
        if pilih and n in lama[0] and not n.startswith(pilih):
            L.append(f'\t"{n}": {lama[0][n]},')
            if n in lama[1]: F.append(f'\t"{n}": {lama[1][n]},')
            continue
        s = f(); W, H, ox, oy = s.gambar(n, s.ky > 0)
        L.append(f'\t"{n}": [Vector2i({W}, {H}), Vector2({ox}, {oy}), Vector2({w * 16}, {d * 16}), {tl(s.lampu)}],')
        print(n, W, H, end=" ")
        if s.ky: 
            W, H = s.depan(n, s.lebar or w * 16 + 8, s.ky, True); F.append(f'\t"{n}": [Vector2i({W}, {H}), {tl(s.lampu_depan)}],'); print("depan", W, H, end="")
        print()
    TUJUAN.write_text("\n".join(L + ["}"] + F + ["}", ""]), encoding="utf-8", newline="\n")
