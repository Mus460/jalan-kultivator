"""Seni peta Bandar Seribu Lentera: tanah, pohon, bangunan kayu, musuh, bos, warga.
python tools/peta_lentera.py [nama ...]        -> tulis PNG ke game/art (tanpa nama = semua)
python tools/peta_lentera.py --lihat out.png nama ...   -> lembar kontak 5x dari berkas yang sudah jadi
"""
import math
import sys
import numpy as np
from PIL import Image
import palette

# ramp khusus peta: senja lembap, kayu tua, lentera
palette.RAMP |= {k: palette._r(v) for k, v in {
    "bakau":   "0d2032 143643 1e524f 2f745c 5a9a6a a6c983",
    "rawa":    "14263a 1d3d49 2b5a58 427a60 6f9f6b b9cc86",
    "lumpur":  "1f1a30 322a42 4a3e54 685864 8c7875 bda58f",
    "pasir":   "3a2c42 594656 7d6569 a3887c c6ab91 e8d3ae",
    "papan":   "281a2c 402a37 5f3f42 83594c ab7c5a d8ad78",
    "tar":     "120f22 1f1a30 2f2840 433951 5f5268 8a7c86",
    "kertas":  "4a1228 7c1c2c b8322c e65a30 ff9a3e ffe796",
    "layar":   "3a2f48 5e4c60 8a7480 b8a49c dccdb4 f6ecd2",
    "karang":  "3a1030 6a1c3c a83442 de5c48 f79468 ffd0a0",
    "hantu":   "15304a 1f5570 3a8a96 6cc0b8 a8e8d4 eafff4",
    "biru":    "1a1a66 2440b4 2c80e6 4cc4f6 a0f0ff f4ffff",
    "genteng": "1c1a38 2c2a52 43406e 625c88 8c82a4 c4b4c4",
    "ilalang": "2a2038 4d3a48 7a5f55 a98a62 d1b578 f0dfa6",
}.items()}

import make_chars as H      # noqa: E402  (ramp harus terdaftar dulu)
import make_env as E        # noqa: E402
from make_env import C, S, base, blades, foliage, noise, ramp, soft, sprinkle, strip, trunk, voronoi, wput  # noqa: E402
from palette import ART     # noqa: E402

TAU = math.tau


# ================================================================ tanah
def g_pasir():
    c = C(S, S)
    base(c, 501, [soft("pasir", 3, 2, .45), soft("pasir", 3, 2, .15), soft("pasir", 3, 4, .3)], [.3, .74])
    w = np.sin((c.Y * TAU * 4 / S) + np.sin(c.X * TAU / S) * 1.9 + np.sin(c.X * 2 * TAU / S + 1) * .8)
    n = noise(S, S, 4, 502)
    c.px[(w > .92) & (n > .5)] = soft("pasir", 2, 3, .15)
    c.px[(np.roll(w, -1, 0) > .92) & (n > .55) & (w <= .92)] = soft("pasir", 4, 5, .1)

    def kerang(x, y, r):
        wput(c, x, y, "layar", 5); wput(c, x + 1, y, "layar", 4); wput(c, x, y + 1, "pasir", 1); wput(c, x + 1, y + 1, "pasir", 1)
    sprinkle(c, 503, 6, kerang)
    return c


def g_rawa():
    c = C(S, S)
    base(c, 511, [soft("rawa", 3, 2, .6), soft("rawa", 3, 2, .2), soft("rawa", 3, 4, .28)], [.26, .76], 6)
    blades(c, 512, 32, "rawa", 2, 4)

    def bunga(x, y, r):
        k = r.choice(["kertas", "ilalang"])
        wput(c, x, y, k, 4); wput(c, x, y - 1, k, 5); wput(c, x, y + 1, "rawa", 1)
    sprinkle(c, 513, 5, bunga)
    return c


def g_bakau():
    c = C(S, S)
    base(c, 521, [ramp("bakau")[1], soft("bakau", 1, 2, .55), soft("bakau", 2, 3, .15)], [.28, .72], 6)
    E.leaf_litter(c, 522, 18, [("lumpur", 3), ("lumpur", 2), ("bakau", 4)])

    def napas(x, y, r):     # akar napas mencuat
        for k in range(r.integers(2, 4)):
            for q in range(3):
                wput(c, x + k * 3, y - q, "lumpur", 2 + q)
            wput(c, x + k * 3 + 1, y, "bakau", 0)
    sprinkle(c, 523, 9, napas)
    return c


def g_bambu():
    c = C(S, S)
    base(c, 531, [soft("rawa", 2, 1, .45), ramp("rawa")[2], soft("rawa", 2, 3, .55)], [.28, .72], 6)

    def daun(x, y, r):
        sx, v, rp = r.choice([-1, 1]), r.choice([3, 4]), r.choice(["bamboo", "bamboo", "ilalang"])
        for k in range(r.integers(3, 6)):
            wput(c, x + k * sx, y + k // 2, rp, v if k else v - 1)
    sprinkle(c, 532, 26, daun)
    return c


def g_tar():
    """Lumpur hitam kuburan kapal: kayu lapuk, paku, minyak yang mengilap."""
    c = C(S, S)
    base(c, 541, [soft("tar", 2, 1, .4), ramp("tar")[2], soft("tar", 2, 3, .6)], [.3, .74], 5)

    def serpih(x, y, r):
        n, s = r.integers(4, 8), r.choice([-1, 1])
        for k in range(n):
            wput(c, x + k, y + s * (k // 3), "papan", 4 if k == 0 else 3); wput(c, x + k, y + s * (k // 3) + 1, "tar", 0)
    sprinkle(c, 542, 7, serpih)

    def kilap(x, y, r):
        wput(c, x, y, "hantu", 3); wput(c, x + 1, y, "hantu", 2); wput(c, x - 1, y + 1, "hantu", 1)
    sprinkle(c, 543, 6, kilap)
    return c


def g_dasar():
    c = C(S, S)
    mix = lambda i, f: tuple(int(a + (b - a) * f) for a, b in zip(ramp("lumpur")[i], ramp("water")[2]))
    base(c, 551, [mix(2, .5), mix(3, .5), mix(3, .36)], [.32, .76], 6)

    def batu(x, y, r):
        wput(c, x, y, "lumpur", 5); wput(c, x + 1, y, "lumpur", 4); wput(c, x, y + 1, "lumpur", 1); wput(c, x + 1, y + 1, "lumpur", 1)
    sprinkle(c, 552, 7, batu)
    return c


def papan_kolom(c, seed, rp, lebar, tinggi, terang=0.0):
    """Papan mendatar berjajar, sambungan bergeser, paku, urat kayu. Mulus diulang."""
    rng = np.random.default_rng(seed)
    n = c.h // tinggi
    for r in range(n):
        g = noise(c.w, tinggi, 6, seed + 10 + r, .5)
        off = int(rng.integers(0, lebar))
        m = (c.Y // tinggi) == r
        v = np.zeros((c.h, c.w))
        v[r * tinggi:(r + 1) * tinggi] = 2.75 + terang + (g - .5) * .9
        nada = rng.uniform(-.38, .38, c.w // lebar + 1)
        v += nada[((c.X + off) % c.w) // lebar]
        c.put(m, rp, np.clip(v, 1.6, 4))
        c.put(m & (c.Y % tinggi == 0), rp, np.clip(v + .8, 2, 4.4))
        c.put(m & (c.Y % tinggi == tinggi - 1), rp, 1)
        j = (c.X + off) % lebar
        c.put(m & (j == lebar - 1), rp, 1)
        for x in (1, lebar - 3):
            k = m & (j == x) & (c.Y % tinggi == tinggi // 2)
            c.put(k, "genteng", 4)
            c.put(np.roll(k, 1, 0), "tar", 1)


def g_jembatan():
    c = C(S, S)
    papan_kolom(c, 561, "papan", 32, 8, .35)
    return c


def paving():
    """Lantai kota: papan lebar menghitam, sebagian ditambal, lumut di sela."""
    c = C(256, 256)
    papan_kolom(c, 571, "papan", 64, 8, -.35)
    basah = noise(256, 256, 12, 572)
    m = basah > .72
    c.px[m] = (c.px[m] * np.array([.80, .82, .94])).astype(np.uint8)
    sela = c.Y % 8 == 7
    c.px[sela & (noise(256, 256, 9, 573) > .86)] = ramp("bakau")[1]
    rng = np.random.default_rng(574)
    for _ in range(9):       # papan tambalan berwarna lain
        x, y, w = int(rng.integers(0, 256)), int(rng.integers(0, 32)) * 8, int(rng.integers(12, 26))
        for k in range(w):
            for q in range(7):
                c.dot((x + k) % 256, y + q, "ilalang" if _ % 2 else "lumpur", 3 if q == 0 else (1 if k in (0, w - 1) else 2))
        for k in (2, w - 3):
            c.dot((x + k) % 256, y + 3, "genteng", 5)
    return c


def ground():
    fn = list(E.GROUND_FN)
    fn[0], fn[1], fn[2], fn[5], fn[7], fn[9], fn[11] = g_pasir, g_rawa, g_bakau, g_tar, g_dasar, g_jembatan, g_bambu
    fn[6] = lambda: _potong(paving())
    return strip([f() for f in fn])


def _potong(o):
    c = C(S, S)
    c.px[:] = o.px[:S, :S]; c.a[:] = True
    return c


def emblem():
    """Roda lentera di pelataran dermaga: teratai delapan kelopak dari kuningan di lantai batu."""
    w, h = 176, 132
    c = C(w, h)
    x, y = c.X + .5 - w / 2, (c.Y + .5 - h / 2) * w / h
    r, a = np.hypot(x, y), np.arctan2(y, x)
    batu = np.array([soft("genteng", 3, 2, .35), ramp("genteng")[3], soft("genteng", 3, 4, .35)], np.uint8)
    k, e, dx, dy = voronoi(90, 580, w, h, relax=3)
    c.px[:] = batu[np.random.default_rng(58).integers(0, 3, 90)[k]]
    c.px[e < 1.2] = soft("genteng", 1, 2, .4)
    c.a[:] = r < 86
    ring = lambda r0, r1, col: c.px.__setitem__((r >= r0) & (r < r1), col)
    ring(82, 86, ramp("genteng")[1]); ring(79, 82, soft("gold", 2, 3, .3)); ring(77, 79, ramp("genteng")[1])
    p = 8
    lob = np.abs(np.cos(a * p / 2))
    for R, col, col2 in ((70, soft("kertas", 2, 1, .3), soft("kertas", 2, 3, .15)), (46, soft("gold", 2, 1, .2), soft("gold", 3, 2, .4))):
        m = r < R * (.52 + .48 * lob ** .7)
        t = r < (R - 4) * (.52 + .48 * lob ** .7)
        c.px[m] = ramp("genteng")[1]
        c.px[t] = col
        c.px[t & (np.sin(a * p / 2) * np.cos(a * p / 2) > 0)] = col2
    ring(0, 19, ramp("genteng")[1]); ring(0, 17, soft("kertas", 4, 3, .3)); ring(0, 11, soft("kertas", 5, 4, .35)); ring(0, 5, ramp("kertas")[5])
    m = (noise(w, h, 3, 585) > .78) & c.a
    c.px[m] = (c.px[m] * .7 + np.array(ramp("genteng")[3]) * .3).astype(np.uint8)
    c.a &= ~((noise(w, h, 1.6, 586) > .98) & (r > 24))
    return c


def cliff():
    """Karang pesisir: baris batu diwarnai ulang ke batu tulis, garis pasang dan teritip di kaki."""
    o = E.cliff()
    a, b = np.array(ramp("stone")), np.array(ramp("genteng"))
    for i in range(6):
        m = (o.px == a[i]).all(-1)
        o.px[m] = b[i]
        o.px[(o.px == np.array(ramp("volcano")[i])).all(-1)] = ramp("lumpur")[i]
        o.px[(o.px == np.array(ramp("lava")[i])).all(-1)] = ramp("bakau")[3]
    n = noise(128, 96, 1.4, 590)
    for r in range(3):
        kaki = (o.Y >= r * 32 + 21) & (o.Y < r * 32 + 32)
        o.px[kaki & (n > .55)] = ramp("bakau")[2]
        o.px[kaki & (n > .8)] = ramp("bakau")[3]
        o.px[kaki & (n < .05)] = ramp("layar")[4]
    return o


# ================================================================ pohon & benda
def tree_oak():
    """Bakau: tajuk rendah melebar di atas akar tunjang yang mengangkang."""
    out = []
    sets = [[(24, 14, 10), (12, 20, 8), (36, 19, 9), (24, 25, 10), (9, 27, 6), (39, 27, 7)],
            [(18, 14, 9), (31, 13, 9), (9, 22, 7), (23, 24, 10), (38, 23, 8), (32, 29, 6)],
            [(29, 13, 10), (15, 17, 9), (39, 23, 7), (8, 26, 6), (23, 26, 9), (34, 28, 7)]]
    for i, s in enumerate(sets):
        rng = np.random.default_rng(610 + i)
        c = C(48, 56)
        trunk(c, 24, 28, 43, 5, 5, rng, "lumpur", bend=[1, -1, .5][i])
        for k, (dx, y0) in enumerate(((-17, 39), (-10, 37), (-4, 41), (5, 40), (11, 37), (17, 40))):   # akar tunjang
            for t in np.linspace(0, 1, 40):
                x = 24 + dx * t ** .75
                y = y0 + (54 - y0 - (k % 2)) * t ** 1.9
                c.dot(x, y, "lumpur", 4 if dx < 0 else 3); c.dot(x + 1, y, "lumpur", 2 if dx < 0 else 1)
        c.dark(c.Y < 38, (.66, .62, .8))
        foliage(c, s, "bakau", rng, hi=.12)
        for k in range(5):       # buah bakau panjang menggantung
            x, y = 24 + rng.integers(-15, 16), 31 + rng.integers(0, 4)
            for q in range(4):
                c.dot(x, y + q, "ilalang", 4 - (q > 1))
        out.append(c.outline())
    return strip(out)


def tree_pine():
    """Nyiur pesisir: batang melengkung, pelepah menyirip."""
    out = []
    for i, lean in enumerate((-9, 8, 3)):
        rng = np.random.default_rng(620 + i)
        c = C(40, 60)
        x0 = 20 - lean * .55
        for y in range(57, 15, -1):
            t = (57 - y) / 42
            x = x0 + lean * t ** 1.6
            w = 4 if t < .12 else 3
            for k in range(w):
                c.dot(x + k - 1, y, "lumpur", [5, 4, 2, 1][k] if y % 4 else 2)
        tx, ty = x0 + lean, 16
        for n, a in enumerate(rng.permutation([-2.9, -2.35, -1.8, -1.25, -.75, -.2, .35, 2.8])):
            ln = rng.uniform(13, 16)
            for t in np.linspace(0, 1, 34):
                x = tx + math.cos(a) * ln * t
                y = ty + math.sin(a) * ln * .75 * t + 11 * t * t
                v = 4.4 - t * 1.2 - (math.cos(a) > 0) * .8
                c.dot(x, y, "bakau", v)
                q = int(5 * math.sin(min(1, t * 1.15 + .1) * math.pi) + 1)
                for z in range(1, q):
                    c.dot(x - .3 * z, y + z, "bakau", max(1, v - 1 - (z == q - 1)))
        for dx, dy in ((-2, 2), (1, 3), (3, 1)):
            c.rect(tx + dx, ty + dy, 3, 3, "ilalang", 2); c.dot(tx + dx, ty + dy, "ilalang", 4)
        c.a[:, 0] = c.a[:, -1] = False
        c.a[0] = False
        out.append(c.outline())
    return strip(out)


def tree_bamboo():
    """Bambu air: rumpun kebiruan, buku pucat, sesekali lampion kecil tersangkut."""
    o = E.tree_bamboo()
    a = np.array(ramp("bamboo"))
    b = np.array(palette._r("10283c 1c4a52 2f7364 57a076 97cc8c e2f0ae"))
    garis = {tuple(palette.line_of(q)) for q in a}
    for i in range(6):
        o.px[(o.px == a[i]).all(-1)] = b[i]
    for g in garis:
        o.px[(o.px == np.array(g)).all(-1)] = (12, 26, 44)
    for x, y in ((74, 26),):
        E.hang_lantern(o, x, y)
    return o


def tree_peach():
    """Dedalu lentera: ranting terkulai berlampion. Pohon kota ini."""
    out = []
    for i in range(3):
        rng = np.random.default_rng(640 + i)
        c = C(48, 56)
        trunk(c, 24, 22, 54, 5, 7, rng, "lumpur", bend=[2.5, -2.5, 1.5][i])
        c.dark(c.Y < 34)
        foliage(c, [[(24, 13, 10), (14, 17, 8), (35, 17, 8)], [(20, 13, 9), (31, 13, 9), (12, 19, 7), (38, 19, 6)], [(28, 13, 10), (16, 16, 9), (37, 19, 7)]][i], "rawa", rng, hi=.25)
        for x0 in list(range(4, 45, 3)):
            u = (x0 - 24) / 21
            top = 15 + 6 * u * u + rng.integers(-1, 2)
            ln = int(rng.integers(12, 22) - 3 * abs(u))
            for q in range(ln):
                x = x0 + math.sin(q * .28 + x0) * .8 + u * q * .06
                v = 3.7 - u * .9 - q / ln * 1.1 + (q % 4 == 0)
                c.dot(x, top + q, "rawa", max(1, v)); c.dot(x + 1, top + q, "rawa", max(1, v - 1.2)) if q % 3 else None
        c.a[:, :1] = c.a[:, -1:] = False
        c.outline()
        for x, y in ([(9, 27), (31, 31), (39, 24)], [(6, 25), (20, 33), (35, 28)], [(11, 31), (27, 26), (38, 31)])[i]:
            lampion(c, x, y)
        out.append(c)
    return strip(out)


def lampion(c, x, y, rp="kertas"):
    """Lampion 7x8 menyala dengan tepi sendiri."""
    L = [".0330.", "034430", "045540", "035430", ".0330.", "..00.."]
    for r, row in enumerate(L):
        for k, q in enumerate(row):
            if q != ".":
                c.dot(x + k - 3, y + r, "gold" if r in (0, 4) and q != "0" else rp, int(q))
    c.dot(x, y + 6, rp, 4); c.dot(x - 1, y + 6, rp, 3)


def tree_dead():
    """Tiang patah di lumpur: tiang layar, gading perahu, jala tersangkut."""
    out = []
    # tiang dengan sisa layar
    c = C(40, 48)
    for y in range(5, 47):
        x = 16 + (46 - y) * .12
        c.dot(x, y, "papan", 5); c.dot(x + 1, y, "papan", 3); c.dot(x + 2, y, "papan", 2)
    c.line(8, 14, 34, 10, "papan", 4, 1); c.line(8, 15, 34, 11, "papan", 2, 1)
    m = c.poly([(22, 13), (33, 11), (32, 22), (29, 19), (28, 27), (25, 22), (22, 25)])
    c.put(m, "layar", 3.6 - (c.X - 20) * .1 + (c.Y % 6 < 2) * .7)
    c.line(9, 15, 7, 24, "layar", 2)
    out.append(c)
    # gading perahu
    c = C(40, 48)
    for k, x0 in enumerate((8, 15, 22, 29)):
        hh = (17, 25, 28, 20)[k]
        for t in np.linspace(0, 1, 60):
            x, y = x0 + 7 * t - 5 * t * t, 45 - hh * math.sin(t * 1.9) / .95
            c.dot(x, y, "papan", 4 - (k > 2)); c.dot(x + 1, y, "papan", 2)
    c.rect(4, 43, 33, 3, "papan", 3); c.rect(4, 43, 33, 1, "papan", 4); c.rect(4, 45, 33, 1, "papan", 1)
    out.append(c)
    # tonggak dermaga, tali, dan jala
    c = C(40, 48)
    for x, y0 in ((8, 24), (28, 18)):
        c.rect(x, y0, 5, 46 - y0, "papan", 3); c.rect(x, y0, 2, 46 - y0, "papan", 4); c.rect(x + 4, y0, 1, 46 - y0, "papan", 1)
        c.rect(x, y0 - 1, 5, 2, "papan", 5); c.rect(x - 1, y0 + 6, 7, 2, "ilalang", 3)
    for x in range(12, 29):
        y = 27 - (x - 12) * .4 + 7 * math.sin((x - 12) / 16 * math.pi)
        c.dot(x, y, "ilalang", 3)
        for q in range(1, 13):
            if (x + q) % 4 == 0 or (x - q) % 4 == 0:
                c.dot(x, y + q, "layar", 2 + (q < 4))
    out.append(c)
    return strip([q.outline() for q in out])


def rock():
    """Batu berteritip, peti dan gulungan tali, tong garam."""
    c0 = C(24, 20)
    E.facets(c0, 12, 11.5, 10.5, 9.3, 703, "genteng", moss="bakau", base=2.7)
    rng = np.random.default_rng(70)
    for _ in range(9):
        x, y = rng.integers(4, 20), rng.integers(11, 18)
        if c0.a[y, x]:
            c0.dot(x, y, "layar", 5); c0.dot(x + 1, y, "layar", 2)
    c1 = C(24, 20)
    E.facets(c1, 8.5, 11.5, 7.2, 8.4, 710, "genteng", moss="bakau", base=2.7)
    E.facets(c1, 17.5, 14, 5.4, 5.4, 711, "genteng", base=2.9)
    c2 = C(24, 20)
    c2.rect(3, 5, 12, 13, "papan", 3); c2.rect(3, 5, 12, 4, "papan", 4); c2.rect(3, 9, 12, 1, "papan", 1); c2.rect(3, 5, 12, 1, "papan", 5)
    c2.rect(3, 10, 2, 8, "papan", 4); c2.rect(13, 10, 2, 8, "papan", 2); c2.line(5, 11, 12, 17, "papan", 2, 2); c2.rect(3, 17, 12, 1, "papan", 1)
    for x in range(15, 23):
        for y in range(11, 18):
            u = (x - 18.5) / 4
            c2.dot(x, y, "ilalang", (3.6 - u * 1.3) if y % 2 else 1.6)
    c2.rect(17, 11, 4, 1, "tar", 1)
    return strip([q.outline() for q in (c0, c1, c2)])


def lantern():
    """Tiang tiga lampion, miring seperti kotanya."""
    c = C(16, 32)
    c.rect(2, 3, 2, 27, "papan", 3); c.put((c.X == 2) & (c.Y > 3) & (c.Y < 30), "papan", 5)
    c.rect(1, 28, 5, 3, "papan", 2); c.rect(1, 28, 5, 1, "papan", 4)
    c.rect(1, 3, 13, 2, "papan", 3); c.rect(1, 3, 13, 1, "papan", 5); c.dot(14, 2, "papan", 4)
    c.line(4, 9, 7, 5, "papan", 2)
    c.outline()
    c.dot(10, 5, "gold", 4)
    for y in (6, 14):
        L = [".03330.", "0344430", "0345540", "0345540", "0344430", ".03330."]
        for r, row in enumerate(L):
            for k, q in enumerate(row):
                if q != ".":
                    c.dot(7 + k, y + r, "gold" if r in (0, 5) and q != "0" else "kertas", int(q))
        c.dot(10, y + 6, "gold", 4); c.dot(10, y + 7, "gold", 2)
    c.dot(10, 22, "kertas", 3); c.dot(10, 23, "kertas", 4); c.dot(9, 24, "kertas", 3); c.dot(11, 24, "kertas", 3)
    return c


def lotus():
    """Teratai yang menampung lilin hanyut."""
    c = C(16, 16)
    e = ((c.X - 7.5) / 7.2) ** 2 + ((c.Y - 11.5) / 3.4) ** 2
    c.put(e < 1, "rawa", np.where(c.X + c.Y < 18, 4, 3)); c.put((e < 1) & (c.Y > 13), "rawa", 2)
    c.put((np.abs(c.X - 11) < (c.Y - 9) * .5) & (e < 1) & (c.Y < 12) & (c.X > 8), "rawa", 1)
    for x, y, v in ((3, 9, 3), (4, 8, 4), (11, 9, 2), (12, 8, 3), (5, 10, 4), (10, 10, 3), (6, 11, 4), (9, 11, 3), (7, 11, 4), (8, 11, 3), (4, 9, 5), (11, 8, 3), (5, 9, 5), (10, 9, 4), (6, 10, 5), (9, 10, 4), (7, 10, 4), (8, 10, 4)):
        c.dot(x, y, "peach", v)
    c.outline()
    for x, y, q in ((7, 9, 5), (8, 9, 5), (7, 8, 5), (8, 8, 4), (7, 7, 4), (8, 7, 4), (7, 6, 3), (6, 8, 4), (9, 8, 3), (6, 9, 4), (9, 9, 4), (7, 5, 3)):
        c.dot(x, y, "kertas", q)
    return c


def tuft():
    o = E.tuft()
    a, b = np.array(ramp("grass")), np.array(ramp("rawa"))
    for i in range(6):
        o.px[(o.px == a[i]).all(-1)] = b[i]
    return o


def reed():
    o = E.reed()
    a, b = np.array(ramp("bamboo")), np.array(ramp("ilalang"))
    for i in range(6):
        o.px[(o.px == a[i]).all(-1)] = b[i] if i > 3 else ramp("rawa")[i]
    return o


# ================================================================ bangunan (tapak = lebar gambar kira-kira 1-2 petak lebih besar)
def tiang_air(c, xs, y0, y1):
    """Kaki panggung: tonggak dengan garis pasang dan silang."""
    for x in xs:
        c.rect(x, y0, 4, y1 - y0, "papan", 2); c.rect(x, y0, 1, y1 - y0, "papan", 4); c.rect(x + 3, y0, 1, y1 - y0, "papan", 1)
        c.rect(x, y1 - 4, 4, 4, "bakau", 2); c.rect(x, y1 - 4, 1, 4, "bakau", 3)


def dinding(c, x, y, w, h, rp="papan", v=3.0):
    """Dinding papan tegak."""
    n = noise(c.w, c.h, 2, 800 + x + y, 6)
    m = (c.X >= x) & (c.X < x + w) & (c.Y >= y) & (c.Y < y + h)
    c.put(m, rp, np.clip(v + (n - .5) * 1.0 - ((c.X - x) % 5 == 4) * 1.6 + ((c.X - x) % 5 == 0) * .6, 1, 4.4))


def jendela(c, x, y, w, h):
    """Kertas jendela menyala hangat, kisi tipis."""
    c.rect(x - 1, y - 1, w + 2, h + 2, "papan", 1)
    m = (c.X >= x) & (c.X < x + w) & (c.Y >= y) & (c.Y < y + h)
    d = np.hypot((c.X - x - w * .45) / w, (c.Y - y - h * .55) / h)
    c.put(m, "kertas", np.clip(5.3 - d * 2.4, 3, 5))
    c.put(m & (((c.X - x) % 4 == 3) | ((c.Y - y) % 5 == 4)), "papan", 2)
    c.rect(x - 2, y + h + 1, w + 4, 1, "papan", 5)


def untai(c, x0, y0, x1, y1, n, turun=5, rp="kertas"):
    """Tali lampion menjuntai."""
    for t in np.linspace(0, 1, int(abs(x1 - x0)) * 2):
        c.dot(x0 + (x1 - x0) * t, y0 + (y1 - y0) * t + turun * math.sin(t * math.pi), "tar", 2)
    for k in range(n):
        t = (k + .5) / n
        lampion(c, int(x0 + (x1 - x0) * t), int(y0 + (y1 - y0) * t + turun * math.sin(t * math.pi)) + 1, rp if k % 3 != 1 else "ilalang")


def pagar(c, x, y, w, celah=None):
    for k in range(x, x + w):
        if celah and celah[0] <= k < celah[1]:
            continue
        c.dot(k, y, "papan", 5); c.dot(k, y + 1, "papan", 2)
        if (k - x) % 5 == 0:
            c.rect(k, y, 2, 7, "papan", 4); c.rect(k + 1, y + 1, 1, 6, "papan", 2)


def lantai(c, x, y, w, h):
    m = (c.X >= x) & (c.X < x + w) & (c.Y >= y) & (c.Y < y + h)
    c.put(m, "papan", 3.4 - ((c.Y - y) % 4 == 3) * 1.8 + ((c.Y - y) % 4 == 0) * .6)
    c.rect(x, y + h, w, 2, "papan", 2); c.rect(x, y + h, w, 1, "papan", 5); c.rect(x, y + h + 1, w, 1, "papan", 1)


def b_lentera_rumah():
    """Rumah panggung: 80x76, tapak 5x3."""
    c = C(80, 76)
    tiang_air(c, (9, 24, 52, 67), 62, 75)
    c.dark(c.Y < 67, (.55, .5, .7))
    lantai(c, 6, 55, 68, 7)
    dinding(c, 13, 33, 54, 23)
    jendela(c, 18, 39, 11, 10); jendela(c, 52, 39, 11, 10)
    c.rect(34, 37, 13, 19, "papan", 1); c.rect(35, 38, 11, 18, "kertas", 2)
    c.put((c.X >= 35) & (c.X < 46) & (c.Y >= 38) & (c.Y < 56), "kertas", 3 - ((c.X - 35) % 6 == 5) * 2 + (c.Y < 41) * .8)
    for k in range(3):      # tirai pintu bergambar ombak
        c.dot(37 + k * 3, 46, "layar", 5); c.dot(38 + k * 3, 45, "layar", 5)
    c.rect(35, 52, 11, 4, "tar", 1); c.rect(36, 52, 9, 4, "kertas", 5)
    E.under(c, 12, 33, 56, 5)
    for x in (12, 31, 48, 65):
        E.column(c, x, 34, 56, 3, "papan")
    E.roof(c, 40, 9, 35, 19, 37, 6, "genteng", rows=4.5)
    pagar(c, 6, 50, 68, (31, 50))
    for x in (9, 27, 50, 69):
        lampion(c, x, 39)
    c.rect(37, 62, 8, 3, "papan", 4); c.rect(37, 65, 8, 1, "papan", 1); c.rect(36, 67, 10, 3, "papan", 4); c.rect(36, 70, 10, 1, "papan", 1)
    # guci dan jemuran ikan
    c.rect(56, 57, 6, 5, "genteng", 3); c.rect(56, 57, 2, 5, "genteng", 5); c.rect(55, 56, 8, 1, "genteng", 5)
    return c.outline()


def b_lentera_toko():
    """Kedai dua lantai: 72x100, tapak 4x3."""
    c = C(72, 100)
    tiang_air(c, (9, 32, 58), 88, 99)
    c.dark(c.Y < 92, (.55, .5, .7))
    lantai(c, 5, 81, 62, 7)
    dinding(c, 11, 58, 50, 24, v=2.7)
    jendela(c, 15, 64, 16, 11)
    c.rect(38, 62, 18, 20, "papan", 1)
    c.put((c.X >= 39) & (c.X < 55) & (c.Y >= 63) & (c.Y < 82), "kertas", np.clip(5 - np.hypot((c.X - 46) / 9, (c.Y - 74) / 12) * 2.4, 2, 5))
    c.rect(43, 70, 8, 12, "tar", 1); c.rect(44, 69, 6, 2, "tar", 1)       # siluet pemilik kedai
    c.rect(39, 63, 16, 5, "karang", 2)
    for k in range(4):
        c.rect(39 + k * 4, 63, 3, 5 + k % 2, "karang", 3); c.rect(39 + k * 4, 63, 1, 5, "karang", 4)
    E.under(c, 10, 58, 52, 4)
    for x in (10, 34, 59):
        E.column(c, x, 59, 82, 3, "papan")
    E.roof(c, 36, 46, 60, 28, 35, 4, "genteng", ridge=False, rows=2.5)
    # lantai atas dengan balkon
    dinding(c, 15, 28, 42, 20, v=3.1)
    jendela(c, 19, 33, 9, 10); jendela(c, 32, 33, 9, 10); jendela(c, 45, 33, 9, 10)
    E.under(c, 14, 28, 44, 4)
    c.rect(11, 46, 50, 2, "papan", 4); c.rect(11, 47, 50, 1, "papan", 1)
    pagar(c, 11, 41, 50)
    E.roof(c, 36, 8, 30, 14, 31, 6, "genteng", rows=4)
    # papan nama tegak
    c.rect(62, 50, 7, 24, "papan", 1); c.rect(63, 51, 5, 22, "kertas", 2); c.rect(63, 51, 1, 22, "kertas", 3)
    for y in (53, 59, 65):
        for a, b in ((0, 0), (1, 0), (2, 0), (1, 1), (1, 2), (0, 3), (2, 3), (0, 2)):
            c.dot(64 + a, y + b, "gold", 5)
    untai(c, 7, 58, 36, 58, 4, 3)
    for x in (10, 61):
        lampion(c, x, 33)
    return c.outline()


def b_lentera_panggung():
    """Panggung lentera di atas laguna: 160x112, tapak 9x3; geladak depannya petak jembatan."""
    c = C(160, 112)
    tiang_air(c, (12, 40, 76, 116, 144), 98, 111)
    c.dark(c.Y < 102, (.55, .5, .7))
    lantai(c, 6, 82, 148, 16)
    for k in range(10, 150, 12):       # tepi geladak berukir
        c.rect(k, 95, 8, 3, "kertas", 2); c.rect(k, 95, 8, 1, "kertas", 3); c.dot(k + 3, 96, "gold", 4); c.dot(k + 4, 96, "gold", 4)
    # layar latar: bulan dan ombak
    c.rect(30, 42, 100, 41, "papan", 1)
    m = (c.X >= 32) & (c.X < 128) & (c.Y >= 44) & (c.Y < 82)
    c.put(m, "blue", 1 + (c.Y > 56) + (noise(160, 112, 9, 820) > .7) * .6)
    d = np.hypot(c.X - 80, c.Y - 62)
    c.put(m & (d < 15), "kertas", np.clip(5.4 - d / 9, 4, 5)); c.put(m & (d >= 15) & (d < 16.5), "gold", 3)
    for b, y0 in enumerate((71, 75, 79)):
        w = y0 + 2.6 * np.sin((c.X + b * 7) * .42)
        c.put(m & (c.Y >= w), "blue", 3 + (b == 1) * .8 - (b == 2) * .6); c.put(m & (np.abs(c.Y - w) < .6), "layar", 5)
    for x, y in ((40, 50), (47, 56), (112, 49), (119, 57), (104, 54), (56, 48)):
        c.dot(x, y, "kertas", 5); c.dot(x, y + 1, "kertas", 4)
    # tirai merah di kedua sisi
    for s, x0 in ((0, 32), (1, 113)):
        for x in range(x0, x0 + 15):
            u = (x - x0) if not s else (x0 + 14 - x)
            bawah = 80 - int(max(0, u - 6) * 2.4)
            for y in range(44, bawah):
                c.dot(x, y, "kertas", [3, 3, 2, 1, 2][x % 5] + (y < 47))
            c.dot(x, bawah, "gold", 4)
    E.beam(c, 22, 40, 116); E.under(c, 26, 42, 108, 6)
    for x in (24, 128):
        E.column(c, x, 43, 84, 5, "redwood")
    for x in (20, 134):
        E.column(c, x, 46, 84, 4, "redwood")
    # genderang
    for x in (17, 141):
        e = np.hypot((c.X - x) / 8, (c.Y - 76) / 8)
        c.put(e < 1, "redwood", np.clip(3.6 - (c.X - x) * .16, 1, 4)); c.put(e < .72, "layar", np.clip(4.6 - e * 1.2, 2, 5)); c.put((e > .3) & (e < .42), "kertas", 2)
        c.rect(x - 6, 83, 3, 4, "papan", 3); c.rect(x + 4, 83, 3, 4, "papan", 2)
    E.roof(c, 80, 22, 46, 46, 74, 8, "genteng", rows=4.5)
    E.roof(c, 80, 8, 24, 16, 30, 5, "genteng", rows=3)
    c.rect(66, 26, 29, 10, "gold", 2); c.rect(66, 26, 29, 1, "gold", 5); c.rect(67, 27, 27, 8, "kertas", 1)
    for gx in (70, 78, 86):
        for a, b in ((0, 1), (1, 1), (2, 1), (3, 1), (4, 1), (2, 0), (2, 2), (1, 3), (3, 3), (0, 5), (4, 5), (2, 4)):
            c.dot(gx + a, 28 + b, "gold", 5)
    untai(c, 9, 40, 36, 46, 3, 5); untai(c, 124, 46, 151, 40, 3, 5); untai(c, 42, 45, 118, 45, 7, 4)
    for x in (24, 56, 104, 136):       # lampu kaki panggung
        c.rect(x - 2, 88, 5, 4, "papan", 2); c.rect(x - 1, 86, 3, 4, "kertas", 5); c.rect(x - 1, 86, 3, 1, "gold", 4)
    return c.outline()


def b_lentera_suar():
    """Menara suar: 64x144, tapak 3x2."""
    c = C(64, 144)
    E.plinth(c, 8, 128, 48, 15)
    a = np.array(ramp("path")); b = np.array(ramp("genteng"))
    for i in range(6):
        c.px[(c.px == a[i]).all(-1)] = b[i]
    n = noise(64, 144, 1.3, 830)
    for y in range(46, 130):       # badan mengecil ke atas, gelang bata merah
        t = (y - 46) / 84
        w = 10.5 + 8 * t
        for x in range(int(32 - w), int(32 + w)):
            u = (x + .5 - 32) / w
            j = ((x + (y // 5 % 2) * 4) % 8 == 0) or y % 5 == 4
            merah = 62 <= y < 76 or 96 <= y < 110
            v = 3.7 - u * 1.5 - max(0, u) * .8 + (n[y, x] - .5) * .8 - j * .8
            c.dot(x, y, "karang" if merah else "layar", np.clip(v, 1, 4.6))
    for y in (82, 116):
        jendela(c, 29, y - 4, 6, 9)
    c.rect(26, 116, 12, 14, "papan", 1); c.rect(27, 117, 10, 13, "papan", 3); c.rect(27, 117, 2, 13, "papan", 4); c.dot(34, 124, "gold", 5); c.rect(26, 114, 12, 2, "genteng", 4)
    # balkon dan ruang lampu
    c.rect(16, 43, 32, 4, "papan", 3); c.rect(16, 43, 32, 1, "papan", 5); c.rect(16, 46, 32, 1, "papan", 1)
    for x in range(18, 48, 6):
        c.line(x, 47, 32 + (x - 32) * .8, 51, "papan", 2)
    m = (c.X >= 22) & (c.X < 42) & (c.Y >= 23) & (c.Y < 43)
    d = np.hypot((c.X - 31) / 11, (c.Y - 33) / 11)
    c.put(m, "kertas", np.clip(5.6 - d * 1.5, 3, 5)); c.put(m & (d < .38), "snow", 5)
    for x in (22, 28, 35, 41):
        c.rect(x, 23, 1, 20, "papan", 1)
    pagar(c, 16, 37, 32)
    E.roof(c, 32, 8, 25, 3, 18, 5, "genteng", rows=3.5)
    c.rect(31, 1, 2, 6, "gold", 3); c.rect(31, 1, 1, 6, "gold", 5); c.rect(29, 3, 6, 1, "gold", 4)
    return c.outline()


def b_lentera_mi():
    """Gerobak dan kedai mi Pak Lodra: 72x64, tapak 4x2."""
    c = C(72, 64)
    c.rect(8, 30, 56, 26, "tar", 2)
    m = (c.X >= 8) & (c.X < 64) & (c.Y >= 26) & (c.Y < 46)
    c.put(m, "kertas", np.clip(3.4 - np.hypot((c.X - 34) / 26, (c.Y - 42) / 16) * 1.8, 1, 4))
    for x in range(12, 60, 8):       # mangkuk di rak
        for y in (30,):
            c.rect(x, y, 5, 3, "layar", 4); c.rect(x + 1, y + 3, 3, 1, "layar", 2); c.rect(x, y, 5, 1, "blue", 4)
    c.rect(9, 34, 54, 1, "papan", 4)
    # panci besar mengepul
    e = ((c.X - 24) / 10) ** 2 + ((c.Y - 44) / 5) ** 2
    c.rect(14, 41, 21, 7, "metal", 2); c.rect(14, 41, 5, 7, "metal", 4); c.rect(31, 41, 4, 7, "metal", 1)
    r = ((c.X - 24) / 10.5) ** 2 + ((c.Y - 41) / 3) ** 2
    c.put(r < 1, "metal", 4); c.put(r < .6, "ilalang", 4); c.dot(22, 41, "layar", 5); c.dot(26, 40, "layar", 5)
    c.rect(4, 47, 64, 3, "papan", 4); c.rect(4, 47, 64, 1, "papan", 5); c.rect(4, 50, 64, 1, "papan", 1)
    dinding(c, 7, 51, 58, 10, "karang", 2.8)
    for x in (18, 44):       # aksara 'mi'
        c.rect(x, 51, 11, 9, "layar", 4); c.rect(x, 51, 11, 1, "layar", 5)
        for a, b in ((1, 1), (3, 1), (5, 1), (3, 2), (1, 3), (2, 3), (3, 3), (4, 3), (5, 3), (3, 4), (2, 5), (4, 5), (1, 6), (5, 6)):
            c.dot(x + 2 + a, 51 + b, "karang", 1)
    for x in (6, 63):
        E.column(c, x, 20, 61, 3, "papan")
    # atap kain bergaris dan kain tirai
    for y in range(8, 24):
        t = (y - 8) / 16
        for x in range(int(12 - 9 * t), int(60 + 9 * t)):
            k = int((x - 36) / (1 + t * .35) + 60) // 6 % 2
            c.dot(x, y, "karang" if k else "layar", np.clip(4.3 - t * 1.3 - (x - 36) / 60, 1, 5))
    for x in range(3, 69):
        k = int((x - 36) / 1.35 + 60) // 6 % 2
        for q in range(4 - ((x - 3) % 8 in (0, 7))):
            c.dot(x, 24 + q, "karang" if k else "layar", 2 + (q == 0))
    E.under(c, 8, 28, 56, 2)
    c.outline()
    for x, y in ((6, 28), (36, 28), (66, 28)):
        lampion(c, x, y)
    for x, y, v in ((21, 36, 5), (22, 33, 5), (20, 31, 4), (27, 37, 5), (28, 34, 4), (27, 31, 5), (24, 38, 5)):       # uap
        c.dot(x, y, "layar", v); c.dot(x + 1, y - 1, "layar", v)
    return c


def b_lentera_karam():
    """Bangkai kapal Nakhoda Karam: 208x144, kandas miring, lambung robek, layar compang-camping. Tapak 11x3."""
    c = C(208, 144)
    n, urat = noise(208, 144, 2.2, 840, 1), noise(208, 144, 7, 841, 1)
    # tiang di belakang lambung
    def tiang(x0, y0, x1, y1, w):
        for t in np.linspace(0, 1, 260):
            x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
            for k in range(w):
                c.dot(x + k, y, "papan", 4 if k == 0 else (1 if k == w - 1 else 3 - (int(t * 60) % 9 == 0)))
    tiang(70, 92, 58, 10, 5); tiang(118, 88, 126, 30, 5)
    tiang(30, 30, 92, 20, 3); tiang(36, 58, 98, 48, 3); tiang(104, 44, 152, 52, 3)
    for pts, sd in ((((33, 32), (90, 23), (94, 49), (84, 44), (78, 58), (66, 47), (58, 62), (50, 52), (38, 57)), 1),
                    (((107, 47), (148, 54), (146, 78), (138, 70), (130, 84), (122, 70), (112, 76)), 2)):
        m = c.poly(pts)
        lip = np.sin((c.X + c.Y * .3) * .32 + sd)
        c.put(m, "layar", np.clip(2.7 + lip * .7 - (c.X - pts[0][0]) * .012 - (c.Y - pts[0][1]) * .016 + (noise(208, 144, 5, 842 + sd) - .5), 1, 4.4))
        lub = m & (noise(208, 144, 3, 845 + sd) > .93)
        c.a[lub] = False
    # simbol bulan sabit pudar di layar besar
    d1, d2 = np.hypot(c.X - 62, c.Y - 39), np.hypot(c.X - 65.5, c.Y - 37)
    c.put((d1 < 8) & (d2 > 7) & c.a, "kertas", 2)
    for a in (((60, 14), (12, 92)), ((61, 14), (112, 86)), ((126, 34), (180, 74)), ((58, 12), (128, 34))):       # tali-temali
        c.line(*a[0], *a[1], "tar", 2)
    # lambung: garis geladak melengkung, haluan kanan naik
    X = c.X.astype(float)
    u = (X - 104) / 92
    atas = 92 - 6 * u + 20 * u ** 2 * -1 + 2 - np.where(u > .55, (u - .55) * 34, 0) - np.where(u < -.6, (-.6 - u) * 26, 0)
    bawah = 138 - 9 * np.abs(u) ** 3 - np.where(u > .62, (u - .62) * 62, 0)
    m = (c.Y >= atas) & (c.Y <= bawah) & (X <= 195 - (c.Y - 76) * .42) & (X >= 12 + (c.Y - 90) * .12)
    t = (c.Y - atas) / np.maximum(1, bawah - atas)
    baris = np.floor(t * 8)
    tepi = np.floor(t * 8) != np.floor(np.roll(t, 1, 0) * 8)
    v = 3.35 - t * 1.5 + (n - .5) * .9 + (urat - .5) * .7 - u * .35 - tepi * 1.3
    v -= ((c.X + baris * 17) % 34 == 0) * 1.4
    c.put(m, "papan", np.clip(v, 1, 4.4))
    c.put(m & (c.Y - atas < 3), "papan", np.where(c.Y - atas < 1, 5, 3)); c.put(m & (c.Y - atas >= 3) & (c.Y - atas < 4), "papan", 1)
    c.put(m & (t > .24) & (t < .32), "karang", np.clip(v - .6, 1, 3))
    lumut = m & (t > .62) & (noise(208, 144, 4, 850, 2) > .56)
    c.put(lumut, "bakau", np.clip(v, 1, 4))
    # robekan lambung dengan gading dan cahaya hantu di dalam
    rob = np.hypot((c.X - 96) / 25, (c.Y - 118) / 13) + (noise(208, 144, 2.4, 851) - .5) * .5
    g = m & (rob < 1)
    c.put(g, "tar", 1); c.put(g & (rob < .55), "hantu", 1); c.put(g & (rob < .3), "hantu", 2)
    for x in range(76, 118, 9):
        for y in range(102, 134):
            if g[y, min(207, int(x + (y - 118) * .12))]:
                xx = x + (y - 118) * .12
                c.dot(xx, y, "papan", 4); c.dot(xx + 1, y, "papan", 2)
    c.put(m & (rob >= 1) & (rob < 1.12), "papan", np.where(c.Y < 118, 1, 5))
    r2 = np.hypot((c.X - 158) / 10, (c.Y - 108) / 7) + (noise(208, 144, 2, 852) - .5) * .5
    c.put(m & (r2 < 1), "tar", 1); c.put(m & (r2 >= 1) & (r2 < 1.2), "papan", 5)
    # anjungan buritan di kiri
    dinding(c, 14, 66, 38, 24, v=2.7)
    c.rect(11, 62, 45, 4, "papan", 4); c.rect(11, 62, 45, 1, "papan", 5); c.rect(11, 65, 45, 1, "papan", 1)
    pagar(c, 11, 55, 45, (30, 38))
    for x in (18, 30, 41):
        c.rect(x, 71, 8, 9, "papan", 1); c.rect(x + 1, 72, 6, 7, "hantu", 2); c.rect(x + 1, 72, 3, 3, "hantu", 4); c.rect(x + 4, 72, 1, 7, "papan", 2)
    E.under(c, 14, 66, 38, 3)
    # pagar geladak patah
    for x in list(range(58, 90, 7)) + list(range(110, 166, 7)):
        y = atas[0, x]
        c.rect(x, y - 7, 2, 8, "papan", 4); c.rect(x + 1, y - 6, 1, 7, "papan", 2)
    c.line(58, atas[0, 58] - 6, 86, atas[0, 86] - 6, "papan", 4); c.line(110, atas[0, 110] - 6, 166, atas[0, 166] - 7, "papan", 4)
    # cucur dan patung haluan
    tiang(184, 78, 205, 58, 4)
    for q in range(12):
        c.rect(186 + q // 3, 82 + q, 6 - q // 3, 1, "hantu", 4 - q // 4)
    d = np.hypot(c.X - 190, c.Y - 79)
    c.put(d < 4.5, "hantu", np.clip(4.6 - (c.X - 188) * .4, 2, 5)); c.dot(191, 79, "tar", 0); c.dot(191, 80, "tar", 0)
    # lentera hantu buritan, teritip, jangkar bekas
    c.outline()
    for x, y in ((10, 50), (57, 50)):
        lampion(c, x, y, "hantu")
    rng = np.random.default_rng(85)
    for _ in range(46):
        x, y = int(rng.integers(22, 176)), int(rng.integers(118, 137))
        if m[y, x] and not g[y, x]:
            c.dot(x, y, "layar", 5); c.dot(x + 1, y, "layar", 3); c.dot(x, y + 1, "tar", 1)
    return c


GEDUNG = {f.__name__: f for f in (b_lentera_rumah, b_lentera_toko, b_lentera_panggung, b_lentera_suar, b_lentera_mi, b_lentera_karam)}


# ================================================================ makhluk (kanvas make_chars: ramp + indeks)
KERUDUNG = {      # ikat kepala pelaut; dipakai arwah
    "front": ["............",
              "....KKKK....",
              "..KKjjjKKk..",
              ".KjjjjjKKkk.",
              ".KKjjKKKKkk.",
              "kkkkkkkkkkkk",
              ".bdsssssrcb.",
              ".bsEEssEErb.",
              ".bsEesseErb.",
              ".bssssssrrb.",
              "..bssmmsrb..",
              "...bssrrb...",
              "....brrb....",
              "............"],
    "back": ["............",
             "....KKKK....",
             "..KKjjjKKk..",
             ".KjjjjjKKkk.",
             ".KKjjKKKKkk.",
             "kkkkkkkkkkkk",
             ".bcddccccbkk",
             ".bcdccccbakK",
             ".bcdcccbba.k",
             ".bcdccbbba..",
             "..bccbbba...",
             "...bcbba....",
             "....bba.....",
             "............"],
    "side": ["............",
             "....KKKK....",
             "..KKjjjKKk..",
             ".KKjjjjKKkk.",
             ".KKKjKKKKkk.",
             "kkkkkkkkkkkk",
             "Kkbcdsssrr..",
             ".kbccssEEr..",
             ".kbccssEer..",
             "..bbcssssrr.",
             "...bbssmm...",
             "....bssrr...",
             ".....rr.....",
             "............"],
}


def arwah(c, d, f, r=None):
    """Arwah pelaut: baju basah, ikat kepala, kaki larut jadi kabut, lentera padam di tangan."""
    p = (f % 4) / 4
    y = 13 + (0, -1, -1, 0)[f % 4]
    x = {4: 11, 5: 13}.get(f, 12)
    sw = math.sin(p * TAU)
    B = "hantu"
    # ekor kabut
    for k, (ox, ln) in enumerate(((-3.2, 14), (0, 17), (3.2, 13))):
        s = math.sin(p * TAU + k * 1.7) * 1.6
        c.tube([(x + ox * .8, y + 6), (x + ox + s * .4, y + 11), (x + ox * 1.1 - s, y + ln - 1)], [2.6, 2.0, .5], B, dim=1 + (k % 2), line=1)
    c.poly([(x - 4.4, y + .4), (x + 4.4, y + .4), (x + 5.2, y + 9), (x + 3, y + 11.6 + sw), (x + 1, y + 9.8), (x - 1.4, y + 12.4 - sw), (x - 3.4, y + 9.8), (x - 5.2, y + 10.6)], B, top=4)
    for k in (2, 5, 8):       # garis baju pelaut
        c.seg((x - 4, y + k), (x + 4, y + k), B, 1)
    if d != 1:
        c.seg((x - 1, y + 1), (x, y + 5), B, 5); c.seg((x + 2, y + 1), (x, y + 4), B, 1)
    c.poly([(x - 4.4, y + 6.6), (x + 4.4, y + 6.6), (x + 4.4, y + 8), (x - 4.4, y + 8)], "karang", top=3, line=0, dim=1)
    # lengan
    st = dict(robe=B, trim=B)
    lentera = None
    if d == 2:
        if f == 4:
            H.arm(c, (x - 1, y + 2), (x - 6, y - 2), st, hand=False); lentera = (x - 8, y - 6)
        elif f == 5:
            H.arm(c, (x + 1, y + 2.4), (x + 6.6, y + 3), st, hand=False); lentera = (x + 9, y + 3)
        else:
            H.arm(c, (x + .6, y + 2), (x + 4.6, y + 5 + sw * .6), st, hand=False); lentera = (x + 6.4, y + 7 + sw * .6)
    else:
        s = 1 if d == 0 else -1
        up = -5 if f == 4 else (3 if f == 5 else 0)
        H.arm(c, (x - 4.4 * s, y + 2), (x - 6.4 * s, y + 6.6 - sw * .8), st, hand=False)
        H.arm(c, (x + 4.4 * s, y + 2), (x + 6.6 * s, y + 5.6 + up), st, hand=False); lentera = (x + 8 * s, y + 8 + up * 1.4)
    if f == 6:
        lentera = (x, y + 8)
    lx, ly = lentera
    lx = min(max(lx, 3), 21)
    c.ell(lx, ly, 2.2, 2.6, "biru", line=2)
    c.px([(lx - .5, ly - .5), (lx - .5, ly + .5)], "biru", 5); c.px([(lx - .5, ly - 3), (lx - .5, ly - 4)], "ilalang", 3); c.px([(lx - .5, ly + 2.4)], "ilalang", 2)
    head = KERUDUNG[("front", "back", "side")[d]]
    key = {q: (B, i) for q, i in zip("abcd", (0, 1, 2, 3))} | {q: (B, i) for q, i in zip("rst", (3, 4, 5))} | {
        "E": ("tar", 0), "e": ("biru", 5), "m": ("tar", 1), "k": ("karang", 1), "K": ("karang", 2), "j": ("karang", 3)}
    tilt = 1 if f == 7 else 0
    c.stamp(x - 6 + tilt + (1 if f == 5 and d == 2 else 0), y - 12 + tilt, head, key)
    c.a[c.Y > y + 13] = 170
    c.a[(c.Y > y + 11) & (c.Y <= y + 13)] = 215


def kepiting(c, f):
    """Kepiting karang: cangkang berduri bertumbuh karang, satu capit raksasa di depan."""
    p = f / 4 * TAU
    dy = (0, -.8, 0, -.8)[f] if f < 4 else (1 if f == 4 else -.5)
    dx = 0 if f < 4 else (-1.5 if f == 4 else 1.5)
    K = "karang"
    for n, x0 in enumerate((7, 11, 16, 20)):       # kaki jauh lalu dekat
        for jauh in (1, 0):
            s = math.sin(p + n * 1.6 + jauh * 2) if f < 4 else 0
            kx = x0 + dx + (-3.6 if x0 < 14 else 2.6) + s * 1.2
            c.tube([(x0 + dx, 14 + dy), (kx, 13.4 + dy - jauh * 2), (kx + (-1.4 if x0 < 14 else 1) + s, 21.6 - jauh * 1.6 - max(0, s) * 1.4)], [1.5, 1.3, .5], K, dim=jauh * 1 + 1, line=1)
    # capit kecil belakang
    c.tube([(20 + dx, 13 + dy), (24 + dx, 15 + dy)], [1.4, 1.2], K, dim=1)
    # cangkang
    c.ell(13.4 + dx, 12.6 + dy, 9.4, 6, K, top=4)
    c.ell(13.4 + dx, 15.8 + dy, 7.6, 2.4, "ilalang", dim=1, line=1)
    for x, y in ((6, 9), (9, 6.8), (13, 6), (17, 6.8), (20.4, 9)):
        c.tube([(x + dx, y + dy + 1), (x + dx + (x - 13) * .12, y + dy - 1.6)], [1.3, .4], K, line=0)
    for x, y in ((8, 11), (12, 9.6), (16, 11), (11, 13), (18, 12.6)):
        c.px([(x + dx, y + dy)], K, 5); c.px([(x + dx, y + dy + 1), (x + dx + 1, y + dy + 1)], K, 1)
    for bx, h, q in ((9, 4, "peach"), (11.5, 5.6, "peach"), (14.6, 3.6, "bakau")):       # karang tumbuh di punggung
        c.tube([(bx + dx, 8 + dy), (bx + dx - .6, 8 - h + dy)], [1, .8], q, line=1)
        c.tube([(bx + dx, 7 - h * .4 + dy), (bx + dx + 1.6, 6.6 - h * .8 + dy)], [.8, .6], q, line=0)
    # mata bertangkai
    for ex in (19.5, 22.5):
        c.tube([(ex + dx, 11 + dy), (ex + dx + .8, 7.2 + dy)], .8, K, line=1)
        c.ell(ex + dx + 1, 6.4 + dy, 1.5, 1.5, "tar", line=1); c.px([(ex + dx + .6, 5.6 + dy)], "layar", 5)
    # capit raksasa
    if f == 4:
        X, Y, buka = 24.4, 8.6, 3.4
    elif f == 5:
        X, Y, buka = 26, 14.4, .4
    else:
        X, Y, buka = 24.6 + dx, 14 + dy + math.sin(p) * .7, 1.8
    c.tube([(19 + dx, 15 + dy), (X - 3, Y + 1.6)], [2, 2], K, line=1)
    c.ell(X, Y + 1, 4.8, 3.7, K, top=5, line=2)
    c.tube([(X + 1, Y - 1.4), (X + 4.2, Y - 2.4 - buka * .4), (min(30.4, X + 6), Y - buka * .3)], [2, 1.5, .5], K, line=1)
    c.tube([(X + 1, Y + 2.6), (X + 4, Y + 3.2 + buka * .3), (min(30.4, X + 5.6), Y + 1.4 + buka * .3)], [1.7, 1.2, .5], K, line=1, dim=1)
    c.px([(X - 2, Y - 1), (X - 1, Y - 2)], K, 5)


def lentera_liar(c, f):
    """Lentera liar: lampion kota yang ditinggal menyala. Kertasnya robek jadi mulut, apinya biru."""
    p = (f % 4) / 4
    hop = (0, -1, -1, 0)[f] if f < 4 else 0
    dx = {4: -1.5, 5: 2}.get(f, 0)
    miring = {4: -.18, 5: .3}.get(f, math.sin(p * TAU) * .1)
    x, y = 12 + dx, 14 + hop
    s = math.sin(p * TAU)
    H.flame(c, x - 1 - s, 32, 4.6, 11, p, "biru", seed=4, glow=False, bands=(.02, .22, .46, .72, .95), lean=-2 - (f == 5) * 3, cell=3.2)     # ekor api
    for ox in (-3, 0, 3):       # rumbai hangus
        c.tube([(x + ox, y + 8), (x + ox * 1.1 - s * 1.2, y + 12.6 - abs(ox) * .5)], [.9, .4], "kertas", dim=1, line=1)
    H.flame(c, x + 1, y - 5, 3.2, 9 + (f in (4, 5)) * 2, (p + .5) % 1, "biru", seed=9, glow=False, bands=(.02, .22, .46, .72, .95), lean=-1.5, cell=3)       # api dari atas
    R = 7.6 if f != 4 else 8.2
    c.ell(x, y + 1, R, 7.4 if f != 5 else 6.8, "kertas", rot=miring, top=4)
    for k in (-4.6, -1.6, 1.6, 4.6):       # rangka bambu
        for q in range(-6, 8):
            w = math.sqrt(max(0, 1 - (q / 7.6) ** 2))
            c.px([(x + k * w + 0.0, y + 1 + q)], "kertas", 1)
    c.poly([(x - 4, y - 7.4), (x + 4, y - 7.4), (x + 4, y - 5.4), (x - 4, y - 5.4)], "gold", line=1, top=4)
    c.poly([(x - 4, y + 7.2), (x + 4, y + 7.2), (x + 3.4, y + 9), (x - 3.4, y + 9)], "gold", line=1, top=3)
    # wajah robekan: mata sipit menyala, mulut bergerigi
    a = f in (4, 5)
    for ex, m in ((-2.4, 1), (3.6, -1)):       # mata sipit marah
        c.poly([(x + ex - 2 * m, y - 3), (x + ex + 2.2 * m, y - .6), (x + ex + 1.6 * m, y + .8), (x + ex - 1.6 * m, y - .2)], "biru", idx=5, line=1)
    h = 3.6 if a else 2
    c.poly([(x - 3.4, y + 2.4), (x + 6, y + 2.2), (x + 5, y + 2.6 + h), (x - 2.4, y + 2.6 + h)], "biru", idx=3 if a else 2, line=2)
    for k in range(4):
        c.px([(x - 2.4 + k * 2.2, y + 2.6)], "kertas", 4)
        if a:
            c.px([(x - 1.4 + k * 2.2, y + 1.6 + h)], "kertas", 4)
    c.poly([(x - 7, y - 1), (x - 4.4, y + 1), (x - 5.4, y + 3.4), (x - 7.2, y + 3)], "biru", idx=2, line=1)      # sobekan samping
    for k in range(3):
        e = (p + k / 3) % 1
        c.px([(4 + k * 8 + math.sin(e * 6 + k) * 1.5, 12 - e * 11)], "biru", 4 - int(e * 2), glow=True)


def jangkar_di(c, x, y, a, L=20, dim=0):
    """Jangkar besi berkarat; (x, y) = cincin, a = arah ke mata jangkar."""
    ux, uy = math.cos(a), math.sin(a)
    q = lambda t, s: (x + ux * t - uy * s, y + uy * t + ux * s)
    c.tube([q(2, 0), q(L, 0)], [1.5, 1.9], "genteng", dim=dim, line=2)
    c.tube([q(5, -5), q(5, 5)], [1.2, 1.2], "papan", dim=dim, line=1)
    c.tube([q(L - 5.5, -8.4), q(L - 1.4, -6.2), q(L + 1, 0), q(L - 1.4, 6.2), q(L - 5.5, 8.4)], [1, 1.7, 2.1, 1.7, 1], "genteng", dim=dim, line=1)
    for s in (-1, 1):
        c.poly([q(L - 8.6, s * 8.6), q(L - 4, s * 10.6), q(L - 4.4, s * 5.6)], "genteng", idx=4 - dim, line=1)
    c.px([q(L - 4, 0), q(9, 0), q(L, 3)], "karang", 3)
    for k in range(10):
        t = k / 10 * TAU
        c.px([(x + math.cos(t) * 2.4, y + math.sin(t) * 2.4)], "genteng", 4 if math.sin(t) < 0 else 2, line=0)


def rantai(c, a, b, turun=3):
    n = int(math.hypot(b[0] - a[0], b[1] - a[1]) / 2) + 1
    for k in range(n + 1):
        t = k / n
        px = (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t + turun * math.sin(t * math.pi))
        c.px([px, (px[0] + 1, px[1])] if k % 2 else [px], "genteng", 4 if k % 2 else 2, line=0)


def karam(c, f):
    """Nakhoda Karam 72x72: mantel nakhoda yang masih menetes, janggut ganggang, dada berlubang cahaya. 8 bingkai."""
    p = (f % 4) / 4
    s = math.sin(p * TAU)
    dy = (0, -1, -2, -1)[f] if f < 4 else {4: 1, 5: -1, 6: 0, 7: -2}[f]
    lean = {4: -4, 5: 5, 6: 0, 7: -2}.get(f, 0)
    x, y = 33, 30 + dy            # bahu
    G, T = "hantu", "blue"
    # jangkar di belakang badan
    if f < 4:
        rantai(c, (x + 13, y + 16), (x - 14, y + 14), 6)
        jangkar_di(c, x - 13, y + 11 + s, 1.9, 20)
    elif f == 4:
        jangkar_di(c, x - 13, y - 9, -1.95, 17)
    # kabut dan ombak di bawah mantel
    for k, ox in enumerate((-13, -7, 0, 7, 13)):
        w = math.sin(p * TAU + k * 1.5) * 2.2
        c.tube([(x + ox * .8, y + 22), (x + ox + w * .5, y + 31), (x + ox * 1.15 - w, y + 39.4 - abs(ox) * .28)], [5, 3.6, .7], G, dim=1 + k % 2, line=1)
    # mantel
    kib = {7: 6, 6: 5, 5: 3}.get(f, 0)
    hem = [(x - 11 + lean, y), (x + 11 + lean, y), (x + 14, y + 14), (x + 18 + kib, y + 30 - kib * .6), (x + 13, y + 28 + s), (x + 10, y + 34 - s), (x + 5, y + 28), (x + 1, y + 33 + s), (x - 4, y + 28), (x - 9, y + 35 + s), (x - 13, y + 28), (x - 19 - kib, y + 31 - kib * .6), (x - 14, y + 14)]
    c.poly(hem, T, top=4, dim=1)
    for k in (-9, -4, 5, 10):
        c.seg((x + k * .8 + lean * .5, y + 13), (x + k * 1.2, y + 28), T, 1)
    # belahan mantel: rongga dada bercahaya dan rusuk
    c.poly([(x - 4 + lean, y + 1), (x + 6 + lean, y + 1), (x + 6, y + 14), (x + 7, y + 27), (x + 1, y + 29), (x - 3, y + 26), (x - 3, y + 14)], G, idx=1, line=1)
    c.ell(x + 1.4 + lean * .7, y + 7.4, 3.6, 4.4, G, line=0, top=5)
    for k in range(4):
        c.seg((x - 3 + lean * .7, y + 3 + k * 3), (x + 5 + lean * .7, y + 4 + k * 3), "layar", 5 if k < 2 else 4)
        c.seg((x - 3 + lean * .7, y + 4 + k * 3), (x + 5 + lean * .7, y + 5 + k * 3), "tar", 1)
    c.seg((x - 4.6 + lean, y + 1), (x - 4, y + 26), "gold", 3); c.seg((x + 7 + lean, y + 1), (x + 7.6, y + 26), "gold", 2)
    for k in range(4):
        c.px([(x - 7 + lean * (1 - k * .25), y + 5 + k * 5)], "gold", 5); c.px([(x - 7 + lean * (1 - k * .25), y + 6 + k * 5)], "gold", 2)
    c.poly([(x - 12.4 + lean * .4, y + 13), (x + 12.6 + lean * .4, y + 13), (x + 13, y + 16.4), (x - 13, y + 16.4)], "papan", line=1, top=4)
    c.poly([(x - 2, y + 12.4), (x + 3.6, y + 12.4), (x + 3.6, y + 17), (x - 2, y + 17)], "gold", line=1, top=4)
    # tanda pangkat dan bahu
    for sd in (-1, 1):
        c.ell(x + sd * 11.4 + lean, y + 1.6, 5.6, 4, T, line=2, dim=0, top=4)
        c.poly([(x + sd * 8 + lean, y - 1.6), (x + sd * 16 + lean, y + 1), (x + sd * 15.4 + lean, y + 3), (x + sd * 7.6 + lean, y + .6)], "gold", line=1, top=4)
        for k in range(4):
            c.px([(x + sd * (9.4 + k * 1.9) + lean, y + 3.4 + k * .4), (x + sd * (9.4 + k * 1.9) + lean, y + 4.4 + k * .4)], "gold", 3 - k % 2)
    # lengan
    def lengan(sd, siku, tangan):
        c.tube([(x + sd * 12 + lean, y + 3), siku, tangan], [3.8, 3.6, 3.9], T, line=2, top=4)
        c.ell(tangan[0], tangan[1], 4.2, 3.4, "gold", line=1, top=3, dim=1)
        dx, dy_ = tangan[0] - siku[0], tangan[1] - siku[1]
        n = math.hypot(dx, dy_) or 1
        c.ell(tangan[0] + dx / n * 4, tangan[1] + dy_ / n * 4, 3.2, 3.2, G, line=2)
    if f < 4:
        lengan(-1, (x - 16, y + 9), (x - 13, y + 14 + s * .6)); lengan(1, (x + 16.4, y + 9), (x + 13.6, y + 15.6 - s * .6))
    elif f == 4:
        lengan(1, (x + 13, y + 10), (x + 11, y + 1)); lengan(-1, (x - 18, y - 1), (x - 14, y - 8))
    elif f == 5:
        lengan(-1, (x - 11, y + 9), (x - 17, y + 13)); lengan(1, (x + 20, y + 4), (x + 27, y + 6))
    elif f == 6:
        lengan(-1, (x - 18, y + 3), (x - 24, y + 5)); lengan(1, (x + 18, y + 3), (x + 24, y + 5))
    else:
        lengan(-1, (x - 18, y - 1), (x - 21, y - 9)); lengan(1, (x + 19, y - 1), (x + 24, y - 9))
    # kepala: tengkorak hijau laut, janggut ganggang, topi nakhoda tiga sudut
    hx, hy = x + 1.6 + lean * 1.25, y - 8 + (1 if f == 5 else 0)
    c.ell(hx - 1, hy + 1, 8.2, 8, "bakau", dim=2, line=1)
    c.ell(hx + 1, hy, 7, 7.2, G, line=1)
    buka = 3.6 if f == 7 else (1.6 if f in (4, 5) else 0)
    for k in range(7):       # janggut
        bx = hx - 5 + k * 1.9
        ln = (7, 10, 12, 13, 11, 9, 6)[k]
        c.tube([(bx, hy + 5 + buka * .5), (bx + math.sin(p * TAU + k) * 1.1 - lean * .2, hy + 5 + ln * .55), (bx + math.sin(p * TAU + k * .8) * 1.8 - lean * .5, hy + 5 + ln)], [1.7, 1.4, .5], "bakau", line=1, dim=k % 2)
    if f == 7:
        c.ell(hx + 2.6, hy + 5, 3.6, 3.8, "tar", line=1, dim=2); c.ell(hx + 3, hy + 5.4, 1.8, 2, "biru", line=0)
    else:
        c.seg((hx - 1, hy + 4.4), (hx + 5, hy + 4.2), "tar", 0)
        if buka:
            c.seg((hx, hy + 5.4), (hx + 4, hy + 5.4), "biru", 4)
    for ex in (-1.6, 4.2):       # mata cekung menyala
        c.ell(hx + ex, hy - .4, 2.1, 1.9, "tar", line=0, dim=3)
        c.px([(hx + ex, hy - .8), (hx + ex + .9, hy - .8)] + ([(hx + ex, hy), (hx + ex + .9, hy)] if f >= 4 else []), "kertas", 5)
    c.px([(hx + 1.6, hy + 2)], "tar", 1)
    c.poly([(hx - 12.4, hy - 3), (hx - 9, hy - 7), (hx - 6, hy - 12.6), (hx, hy - 10.6), (hx + 6.6, hy - 13), (hx + 9.6, hy - 7), (hx + 13, hy - 3.4), (hx + 7, hy - 2.2), (hx, hy - 4), (hx - 7, hy - 1.8)], "tar", line=2, top=4)
    pts = [(hx - 12, hy - 3), (hx - 7, hy - 2.4), (hx, hy - 4.6), (hx + 7, hy - 2.8), (hx + 12.4, hy - 3.6)]
    for a_, b_ in zip(pts, pts[1:]):
        c.seg(a_, b_, "gold", 4)
    c.ell(hx + .6, hy - 7.4, 2.3, 2.3, "gold", line=1); c.px([(hx + .2, hy - 8), (hx + .2, hy - 7)], "karang", 3)
    for tx, ty in ((hx - 8, hy - 6), (x - 12 + lean, y + 8), (x + 10, y + 21), (x - 10, y + 24), (hx + 8, hy - 8)):       # teritip
        c.px([(tx, ty)], "layar", 5); c.px([(tx + 1, ty)], "layar", 3); c.px([(tx, ty + 1)], "tar", 1)
    if f == 5:
        rantai(c, (x + 30, y + 6), (x - 18, y + 16), 8)
    c.a[c.Y > 63] = 185
    c.a[c.Y > 67] = 140


def karam_jangkar(c, f=0):
    jangkar_di(c, 5, 14, 0, 19)


# ================================================================ warga
def npc_laras(c, f):
    """Penari lentera: merah bata dan emas, selendang, lampion di ujung tongkat."""
    st = dict(robe="cloth_r", trim="gold", sash="gold", hair="hair", rib="gold")
    # tongkat lampion
    c.tube([(19.4, 29), (20, 9)], .8, "papan", line=0); c.tube([(20, 9), (17.4, 7.4)], .7, "papan", line=0)
    x, y = H.npc_base(c, f, st)
    # rok bertingkat
    for k, w in ((0, 5.4), (4, 6.4)):
        c.poly([(x - w + .8, y + 9 + k), (x + w - .8, y + 9 + k), (x + w, y + 13 + k), (x + 2, y + 12.2 + k), (x - 2, y + 13.2 + k), (x - w, y + 12.6 + k)], "cloth_r" if k else "kertas", top=4, line=1)
        c.seg((x - w + .6, y + 12.8 + k), (x + w - .6, y + 12.8 + k), "gold", 4)
    H.arm(c, (x - 4.4, y + 2), (x - 6, y + 5.6), st)
    H.arm(c, (x + 4.4, y + 2), (x + 6.6, y + 4), st)
    # selendang melingkar tertiup
    c.tube([(x - 8, y + 6), (x - 9.4, y + 11), (x - 7.4 - f, y + 15), (x - 9 - f, y + 19)], [1, 1.2, 1.1, .5], "gold", line=1, top=5)
    c.tube([(x - 6, y + 1), (x, y + 3.4), (x + 6, y + .8)], .9, "gold", line=1, top=5)
    c.stamp(x - 7, y - 13, ["..bcb....bcb..",
                            ".bcdcbggbcdcb.",
                            ".bcdcGttGcdcb.",
                            "..bccddddccb..",
                            ".xbcdddddccb..",
                            ".GbcddcccccbxG",
                            "..bcdsccrccb.X",
                            "..bcsssssrcb..",
                            "..bsEssssErb..",
                            "..bsesssserb..",
                            "..bXssssssXb..",
                            "..bcssmmsrcb..",
                            "..bc.qrrq.cb..",
                            "..b........b.."], H.human_key(st) | {"X": ("peach", 3), "x": ("kertas", 3), "m": ("karang", 2)})
    ly = 10 + f
    c.ell(17.6 + .4, ly + 2, 3, 3.2, "kertas", line=2, top=5)
    c.px([(17, ly + 1), (17, ly + 2), (18, ly + 2)], "kertas", 5); c.seg((16.4, ly - 1.4), (19.4, ly - 1.4), "gold", 4); c.seg((16.4, ly + 5), (19.4, ly + 5), "gold", 3); c.px([(18, ly + 6), (18, ly + 7)], "kertas", 4)


def npc_sumi(c, f):
    """Syahbandar enam puluh tahun: mantel laut, kaki kayu, buku tambat, pipa."""
    st = dict(robe="blue", trim="layar", sash="papan", hair="bone")
    x, y = 12, 14 + f
    c.ell(x - 2.6, 29.6, 2.2, 1.5, "black", top=4)
    c.tube([(x + 2.8, 24), (x + 2.8, 30)], [1.4, .9], "papan", line=1); c.seg((x + 1.6, 26), (x + 4, 26), "gold", 4)
    c.poly([(x - 5.4, y + .6), (x + 5.4, y + .6), (x + 5, y + 8), (x + 7, 26.4), (x + 1, 25.4), (x, 27.4), (x - 6.8, 27.4), (x - 5, y + 8)], "blue", top=4)
    c.seg((x, y + 2), (x, 26), "layar", 4); c.seg((x - 6, 26.4), (x - 1, 26.6), "gold", 3); c.seg((x + 2, 24.8), (x + 6, 25.6), "gold", 3)
    for k in range(3):
        c.px([(x - 2, y + 3 + k * 3), (x + 2, y + 3 + k * 3)], "gold", 5)
    c.poly([(x - 5, y + 7.4), (x + 5, y + 7.4), (x + 5, y + 9.4), (x - 5, y + 9.4)], "papan", top=4, line=0); c.px([(x - 1, y + 8), (x, y + 8)], "gold", 5)
    H.arm(c, (x + 5, y + 2), (x + 7, y + 7), st)
    H.arm(c, (x - 5, y + 2), (x - 5, y + 6), st)
    c.poly([(x - 9, y + 4), (x - 3, y + 5), (x - 3.4, y + 11), (x - 9.2, y + 10)], "karang", idx=2); c.poly([(x - 8, y + 5), (x - 4, y + 5.8), (x - 4.2, y + 9.8), (x - 8.2, y + 9)], "layar", idx=5, line=0)
    for k in (6, 8):
        c.seg((x - 7.4, y + k), (x - 5, y + k + .4), "tar", 2)
    c.stamp(x - 8, y - 12, ["......KKKK......",
                            "....KKjjjKKk....",
                            "...KjjjjjjKKk...",
                            "...kgGGGGGggk...",
                            ".kKKKKKKKKKKKkk.",
                            "..ccdssssrrcc...",
                            ".bcddsssssrdcb..",
                            ".bcsqssssqrccb..",
                            ".bcsEssssErcb...",
                            "..csesrresrc....",
                            "..brsssssrrb....",
                            "...rssmmmr......",
                            "....rsssr......."], H.human_key(st | {"hat": "blue"}) | {"q": ("bone", 2)})
    c.tube([(x + 3.4, y - 1), (x + 7, y - .4)], .6, "papan", line=1); c.ell(x + 7.6, y - 1.4, 1.2, 1.4, "papan", line=1)      # pipa
    c.px([(x + 7.4, y - 2.6)], "lava", 4)
    c.px([(x + 8 + f, y - 5), (x + 7, y - 7 - f)], "smoke", 4, glow=True)


def npc_lodra(c, f):
    """Penjual mi: celemek, handuk di leher, sendok sayur dan mangkuk mengepul; bekas sobekan jubah hitam di ikat lengannya."""
    st = dict(robe="ilalang", trim="papan", sash="papan", hair="black")
    x, y = H.npc_base(c, f, st, belly=1.8)
    c.poly([(x - 4, y + 3), (x + 4, y + 3), (x + 6, 27), (x - 6, 27)], "layar", top=5, line=1)
    c.seg((x - 5, y + 9), (x + 5, y + 9), "layar", 2); c.poly([(x - 2, y + 10), (x + 3, y + 10), (x + 3, y + 13), (x - 2, y + 13)], "layar", idx=3, line=1)
    c.px([(x + 2, 25), (x + 3, 24), (x - 4, 23)], "ilalang", 2)
    H.arm(c, (x - 6, y + 2), (x - 7, y + 6), st)
    H.arm(c, (x + 6, y + 2), (x + 8, y + 1), st)
    c.seg((x - 8.4, y + 3.6), (x - 5, y + 4.4), "black", 2); c.seg((x - 8.4, y + 4.6), (x - 5, y + 5.4), "black", 1)
    c.tube([(x + 9, y + 1), (x + 9.4, y - 7)], .7, "papan", line=1); c.ell(x + 9, y - 8.4, 2, 1.6, "metal", line=1)
    # mangkuk
    c.poly([(x - 10, y + 7), (x - 2, y + 7), (x - 3.4, y + 11), (x - 8.6, y + 11)], "blue", line=1, top=5)
    c.seg((x - 9.4, y + 7), (x - 2.8, y + 7), "layar", 5); c.px([(x - 8, y + 6), (x - 6, y + 6), (x - 4, y + 6)], "gold", 4); c.px([(x - 7, y + 6)], "karang", 3)
    c.px([(x - 7 + f, y + 4), (x - 6 - f, y + 2), (x - 8 + f, y + 1)], "layar", 5, glow=True)
    c.tube([(x - 4, y + 1.6), (x, y + 3), (x + 4, y + 1.6)], 1.2, "karang", line=1, top=4)
    c.stamp(x - 6, y - 11, ["............",
                            "...bcccb....",
                            "..bcddccb...",
                            ".XxXxXxXxXx.",
                            ".rssssssrrq.",
                            ".rsbbssbbrq.",
                            ".rsEsssEsrq.",
                            ".qsssrssrrq.",
                            ".rsssrrssrq.",
                            ".qrbbbbbbrq.",
                            "..bssmmsrb..",
                            "..qbbbbbrq..",
                            "...qbbbq...."], H.human_key(st) | {"X": ("layar", 5), "x": ("karang", 3)})


def ikon_suluh(c, f=0):
    """Botol minyak suluh: kaca, minyak biru menyala, sumbat, label ombak."""
    c.ell(12, 15, 7.4, 7, "genteng", line=0, top=4)
    c.ell(12, 15.6, 6, 5.6, "biru", line=0, top=5)
    c.poly([(6.4, 11), (17.6, 11), (18, 13), (6, 13)], "genteng", idx=3, line=0)
    for x in range(6, 18):
        c.px([(x, 13 + (x % 4 in (1, 2)))], "biru", 5)
    c.poly([(9.6, 4.6), (14.4, 4.6), (14.4, 10), (9.6, 10)], "genteng", line=1, top=4)
    c.poly([(9, 2), (15, 2), (14.4, 5), (9.6, 5)], "papan", line=1, top=4)
    c.seg((9.4, 9), (14.4, 9), "ilalang", 4); c.seg((14, 9), (17, 11), "ilalang", 3)
    c.px([(8, 14), (8, 15), (8, 16), (9, 12)], "layar", 5)
    c.poly([(11.8, 12.4), (14.4, 17), (12, 19.6), (9.8, 17)], "biru", idx=5, line=1); c.px([(12, 17), (12, 18)], "layar", 5)


MAKHLUK = {"arwah": (24, 32, 8, arwah, 3), "kepiting": (32, 24, 6, kepiting, 1), "lentera_liar": (24, 32, 6, lentera_liar, 1), "karam": (72, 72, 8, karam, 1),
           "karam_jangkar": (32, 28, 1, karam_jangkar, 1), "npc_laras": (24, 32, 2, npc_laras, 1), "npc_sumi": (24, 32, 2, npc_sumi, 1), "npc_lodra": (24, 32, 2, npc_lodra, 1),
           "ikon_suluh": (24, 24, 1, ikon_suluh, 1)}


ENV = {"ground": ground, "paving": paving, "emblem": emblem, "cliff": cliff, "tree_oak": tree_oak, "tree_pine": tree_pine, "tree_bamboo": tree_bamboo,
       "tree_peach": tree_peach, "tree_dead": tree_dead, "rock": rock, "lantern": lantern, "lotus": lotus, "tuft": tuft, "reed": reed}


def simpan(n):
    if n in ENV:
        ENV[n]().rgba().save(ART / f"{n}_lentera.png")
    elif n in MAKHLUK:
        w, h, k, fn, baris = MAKHLUK[n]
        H.sheet(n, w, h, k, (lambda c, f, r: fn(c, r, f)) if baris > 1 else fn, baris)
    else:
        GEDUNG[n]().rgba().save(ART / f"{n}.png")


def lihat(out, names, k=5, W=1500):
    ims = [Image.open(ART / (n + ".png")).convert("RGBA") for n in names]
    x = y = rh = 2
    tempat = []
    for i in ims:
        if x + i.width > W // k:
            x, y, rh = 2, y + rh + 3, 0
        tempat.append((i, x, y)); x += i.width + 3; rh = max(rh, i.height)
    s = Image.new("RGBA", (W // k, y + rh + 2), (66, 96, 92, 255))
    for i, x, y in tempat:
        s.alpha_composite(i, (x, y))
    s.resize((s.width * k, s.height * k), 0).convert("RGB").save(out)


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["--lihat"]:
        lihat(a[1], a[2:])
    else:
        for n in a or [*ENV, *GEDUNG, *MAKHLUK]:
            simpan(n)
