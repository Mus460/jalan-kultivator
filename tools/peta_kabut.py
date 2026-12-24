"""Seni Lembah Kabut: medan karst, bambu, Sekte Pedang Bulan, musuh, bos, warga, ikon.
python tools/peta_kabut.py [nama ...]   -> tulis PNG ke game/art (tanpa nama = semua)
Alat gambar dipinjam dari make_env.py (medan, bangunan) dan make_chars.py (makhluk); bentuknya milik peta ini.
"""
import math
import sys
from contextlib import contextmanager
import numpy as np
import palette
from palette import ART, RAMP

RAMP.update({k: palette._r(v) for k, v in {
    "lumut":   "122c30 1d4643 316357 4b8370 76a689 b3cfa8",   # rumput lembah, hijau berkabut
    "rimbun":  "0e2029 17363b 26504d 3a6b5f 5b8c74 93b492",
    "daunkering": "1f3132 354c47 556b57 7a8b66 a6ab7c d6d2a2",   # hamparan daun bambu
    "bilah":   "10302f 1f5146 367458 5c9a62 95c176 d6e6a0",   # batang dan daun bambu
    "kapur":   "232b3d 3d495d 65768a 94a6b0 c1cecf edf2ea",   # batu karst
    "hampar":  "2c3246 454e64 687389 8c98a8 b0bbc3 d7dedc",   # batu hampar sekte
    "malam":   "0c1130 172150 273872 3f589c 6a87c4 b0c8ea",   # genteng Sekte Pedang Bulan
    "eboni":   "171325 2a2036 473348 684a5c 8f6d70 bfa090",
    "perak":   "20263e 445070 74839f a6b4c6 d3dde4 ffffff",
    "bulan":   "3a4a78 7288b4 a9c0da d6e6ee f3f8ee ffffff",
    "plum":    "4a3a62 8a76a0 bda8c6 e2d3e2 f6eef0 ffffff",
    "ambar":   "43182c 7e3226 b8601f e39a35 f9cd6c fff2bd",
    "kabutbulu": "2c3450 4d5c80 7c90b0 aabdd0 d6e2e8 ffffff",
    "rambutbiru": "0a0f26 151e42 243362 384c86 5e76b0 94aad2",
    "jerami":  "3a2c34 6a5040 987a4e c4a462 e4cf8c f6ecbe",
    "hijaulaba": "0f2432 1c4448 2f6a55 57925a 93b964 d9e08e",
}.items()})

import make_env as E      # sesudah palet ditambah: make_chars membuat tabel warnanya saat diimpor
import make_chars as M
from make_env import C, noise, strip, facets, foliage, roof, under, column, lattice, beam, plinth, stairs, hang_lantern, soft, S

L = E.L


@contextmanager
def tema(**ganti):
    """Pinjam pelukis lama dengan ramp lain untuk sementara."""
    lama = {k: RAMP[k] for k in ganti}
    RAMP.update({k: RAMP[v] for k, v in ganti.items()})
    try:
        yield
    finally:
        RAMP.update(lama)


SEKTE = dict(roof="malam", redwood="eboni", teal="malam", path="hampar", stone="kapur", cloth_r="blue")


# ---------------------------------------------------------------- tanah
def g_anak_tangga():
    """Kolom BRIDGE: undakan batu, juga jadi titian di atas sungai."""
    c = C(S, S)
    rng = np.random.default_rng(3)
    n = noise(S, S, 1.6, 5)
    for r in range(8):
        off, tone = rng.integers(0, 24), rng.uniform(-.25, .25)
        for y in range(8):
            for x in range(S):
                v = [4.6, 3.6, 3.3, 3.2, 3.1, 2.7, 1.5, .8][y] + tone * (y < 6) + (n[r * 8 + y, x] - .5) * (.9 if 0 < y < 6 else .3)
                j = (x + off) % 32
                if j == 0 and y < 7: v = 1.6
                elif j == 1 and 0 < y < 6: v += .5
                c.dot(x, r * 8 + y, "hampar", v + .5)
        for k in range(3):
            x = rng.integers(0, S)
            for q in range(rng.integers(2, 6)): c.dot((x + q) % S, r * 8 + 6, "lumut", 2 + q % 2)
    return c


def g_hutan():
    c = C(S, S)
    E.base(c, 21, [soft("rimbun", 2, 1, .3), RAMP["rimbun"][2], soft("rimbun", 2, 3, .7)], [.3, .72], 6)
    E.blades(c, 22, 18, "rimbun", 1, 4)
    E.leaf_litter(c, 23, 12, [("daunkering", 3), ("daunkering", 4), ("rimbun", 4)])
    return c


def g_daun_bambu():
    """Daun bambu gugur bertumpuk: goresan lancip dua arah."""
    c = C(S, S)
    E.base(c, 31, [soft("daunkering", 2, 1, .45), RAMP["daunkering"][2], soft("daunkering", 2, 3, .4)], [.3, .74], 5)
    def f(x, y, r):
        sx, n = r.choice([-1, 1]), r.integers(3, 6)
        rp, v = [("daunkering", 3), ("daunkering", 4), ("bilah", 3), ("daunkering", 1)][r.choice(4, p=[.4, .22, .18, .2])]
        for k in range(n): E.wput(c, x + k * sx, y + k // 2, rp, v + (k == 1 and v > 1))
    E.sprinkle(c, 32, 44, f)
    return c


def ground():
    with tema(grass="lumut", sand="hampar", stone="kapur", path="hampar"):
        g = [E.g_sand(), E.g_grass(), None, E.g_snow(), E.g_stone(), E.g_ash(), E.g_path(), E.g_seabed(), E.g_burnt(), None, E.g_lava(), None]
    g[2], g[9], g[11] = g_hutan(), g_anak_tangga(), g_daun_bambu()
    return strip(g)


def paving():
    """Lempeng batu persegi bersusun, bukan batu acak: pelataran sekte yang disapu tiap pagi."""
    w = 256
    c = C(w, w)
    rng = np.random.default_rng(9)
    n, moss, wear = noise(w, w, 1.4, 90), noise(w, w, 12, 91), noise(w, w, 7, 92)
    y = 0
    while y < w:
        hh = int(rng.choice([12, 16, 20])) if w - y > 32 else w - y if w - y <= 20 else 12
        x = x0 = int(rng.integers(0, 24))
        while x < x0 + w:
            ww = int(rng.choice([16, 22, 28]))
            if x0 + w - x - ww < 12: ww = x0 + w - x
            tone = rng.choice([-.4, 0, 0, .15, .35])
            for yy in range(hh):
                for xx in range(ww):
                    X, Y = (x + xx) % w, y + yy
                    v = 3.0 + tone * .8 + (n[Y, X] > .93) * -.6 + (n[Y, X] < .05) * .5
                    if yy == 0 or xx == 0: v += .7
                    if yy == hh - 2 or xx == ww - 2: v -= .55
                    if yy == hh - 1 or xx == ww - 1: v = 1.4
                    f = v - math.floor(v)
                    a = int(np.clip(math.floor(v), 0, 4))
                    c.px[Y, X] = soft("hampar", a, a + 1, round(f * 4) / 4)
                    if (yy == hh - 1 or xx == ww - 1) and moss[Y, X] > .62: c.px[Y, X] = soft("lumut", 2, 3, .3)
                    elif (yy >= hh - 2 or xx >= ww - 2) and moss[Y, X] > .84 and n[Y, X] > .4: c.px[Y, X] = RAMP["lumut"][3]
            if rng.random() < .16:      # retak
                a, b = x + rng.integers(3, ww - 3), y + 1
                for q in range(hh - 2):
                    c.px[b + q, int(a) % w] = soft("hampar", 1, 2, .6)
                    a += rng.integers(-1, 2)
            x += ww
        y += hh
    c.a[:] = True
    return c


def emblem():
    """Bulan sabit memangku pedang, dalam cincin riak."""
    w, h = 176, 132
    c = C(w, h)
    x, y = c.X + .5 - w / 2, (c.Y + .5 - h / 2) * w / h
    r, a = np.hypot(x, y), np.arctan2(y, x)
    c.px[:] = soft("hampar", 3, 4, .3)
    c.a[:] = r < 86
    ring = lambda r0, r1, col: c.px.__setitem__((r >= r0) & (r < r1), col)
    ring(83, 86, soft("hampar", 1, 2, .5)); ring(80, 83, RAMP["hampar"][5]); ring(68, 80, soft("malam", 1, 2, .7)); ring(66, 68, soft("hampar", 1, 2, .5))
    for q in range(28):      # fase bulan mengelilingi cincin
        t = q * math.tau / 28
        d = np.hypot(x - math.cos(t) * 74, y - math.sin(t) * 74)
        k = (q % 14 - 7) / 7 * 5.5
        m = (d < 3.6) & (np.hypot(x - math.cos(t) * 74 - k, y - math.sin(t) * 74) > 3.2)
        c.px[m] = RAMP["perak"][4]
    ring(0, 62, soft("malam", 2, 3, .35)); ring(60, 62, RAMP["hampar"][5]); ring(62, 64, soft("hampar", 2, 3, .2))
    for k, rr in enumerate((22, 33, 44, 54)):
        m = (np.abs(r - rr) < .9) & (np.abs(np.sin(a * 2 + k)) > .25)
        c.px[m] = soft("malam", 3, 4, .3)
    sabit = (np.hypot(x, y - 2) < 40) & (np.hypot(x, y + 14) > 36)
    c.px[sabit] = RAMP["bulan"][3]
    c.px[sabit & (np.hypot(x + 2, y) > 38.5)] = RAMP["bulan"][2]
    c.px[sabit & (np.hypot(x, y + 14) < 38)] = RAMP["bulan"][5]
    bilah = (np.abs(x) < 3.2) & (y > -52) & (y < 14) | (np.abs(x) < (y + 60) * .4) & (y > -60) & (y <= -52)
    c.px[bilah] = RAMP["perak"][3]; c.px[bilah & (x < -.5)] = RAMP["perak"][5]; c.px[bilah & (np.abs(x) < 1)] = RAMP["perak"][2]
    c.px[(np.abs(x) < 11) & (np.abs(y - 16) < 2.4)] = RAMP["gold"][3]
    c.px[(np.abs(x) < 2.6) & (y > 18) & (y < 33)] = RAMP["eboni"][3]
    c.px[np.hypot(x, y - 35) < 3.6] = RAMP["gold"][4]
    n = noise(w, h, 3, 81)
    m = (n > .8) & c.a
    c.px[m] = (c.px[m] * .72 + np.array(RAMP["hampar"][3]) * .28).astype(np.uint8)
    c.a &= ~((noise(w, h, 1.6, 82) > .985) & (r > 20))
    return c


def cliff():
    """Muka karst: alur air tegak yang dalam, bercak karat, lumut di bibir retakan."""
    W = 128
    o = C(W, 96)
    for r in range(3):
        rng = np.random.default_rng(600 + r)
        n1, n2 = noise(W, 32, 1.1, 610 + r, 7), noise(W, 32, 5, 620 + r, 3)
        x = 0
        while x < W:
            ww = int(rng.integers(6, 13))
            if W - x - ww < 6: ww = W - x
            tone, foot = rng.uniform(-.4, .5), int(rng.integers(20, 30))
            for y in range(32):
                for k in range(ww):
                    u = k / max(1, ww - 1)
                    v = 4.0 - u * 1.9 + tone - y * .022 + (n1[y, x + k] - .5) * 1.5 + (.5 if n2[y, x + k] > .8 else 0)
                    if k == ww - 1: v = .9
                    elif k == 0: v += .5
                    if y > foot: v -= .8
                    if y == foot: v += .7
                    o.dot(x + k, r * 32 + y, "kapur" if r < 2 else "ash", np.clip(v, 1, 5))
            if r < 2 and rng.random() < .75:      # lumut merambat turun dari bibir dan undak
                a, b = x + int(rng.integers(1, ww - 2)), int(rng.choice([0, 0, foot]))
                for q in range(int(rng.integers(4, 12))):
                    for k in range(1 + (q < 4)): o.dot((a + k) % W, r * 32 + min(31, b + q), "lumut", 3 - (k > 0) - (q > 5) + (q == 0))
            x += ww
    return o


# ---------------------------------------------------------------- tumbuhan & benda kecil
def bambu_batang(c, x, y0, top, ln, rng, w=3, seg=8, rp="bilah"):
    tone = rng.uniform(-.4, .3)
    for y in range(int(y0), int(top), -1):
        t = (y0 - y) / (y0 - top)
        X = x + ln * t * t
        ww = w if t < .6 else max(2, w - 1)
        node = (y0 - y) % seg == seg - 1
        for k in range(ww):
            v = np.interp(k / max(1, ww - 1), [0, .3, 1], [4, 3.6, 1.8]) + tone
            c.dot(X + k, y, rp, (5 if k < ww / 2 else 3) if node else v + .5)
        if (y0 - y) % seg == 0 and t: 
            for k in range(ww): c.dot(X + k, y, rp, 1)
    return lambda t: (x + ln * t * t + w / 2, y0 - (y0 - top) * t)


def bambu_daun(c, x, y, rng, n=7, r=8, hi=0., rp="bilah"):
    """Kipas daun lancip menggantung dari satu ranting."""
    for q in range(n):
        s = rng.choice([-1, 1])
        ang, ln = rng.uniform(-.25, 1.1), rng.integers(r // 2, r + 1)
        v = rng.choice([2, 3, 3, 4]) + (s < 0) * .6 - (ang > .8) * .6 + hi
        ox, oy = rng.uniform(-2, 2), rng.uniform(-2, 2)
        for m in range(ln):
            X, Y = x + ox + s * math.cos(ang) * m, y + oy + math.sin(ang) * m + m * m * .035
            if 1 <= X < c.w - 1 and 1 <= Y < c.h - 1:
                c.dot(X, Y, rp, v + (m == ln - 1) * .7)
                if 0 < m < ln - 2 and Y + 1 < c.h - 1: c.dot(X, Y + 1, rp, v - 1)


def tree_bamboo():
    out = []
    for i in range(3):
        rng = np.random.default_rng(170 + i)
        c = C(32, 56)
        dx = [[-7, 5, -1, 9], [-9, -3, 3, 8], [-5, 1, 7]][i]
        f = [bambu_batang(c, 14 + d, 54 - abs(d) // 4, t, rng.uniform(-3, 3), rng, 3, int(rng.integers(7, 10))) for d, t in zip(dx, rng.permutation([6, 11, 17, 9])[:len(dx)])]
        for g in f:
            for t in (.98, .85, .7, .55 if i else .6): bambu_daun(c, *g(t), rng, 5, 7, (t - .7) * 1.6)
        out.append(c.outline())
    return strip(out)


def tree_oak():
    """Pinus gunung: batang meliuk, tajuk datar seperti awan."""
    out = []
    for i, (bend, pads) in enumerate([(7, [(30, 12, 13), (14, 22, 11), (36, 30, 9)]), (-8, [(18, 11, 13), (35, 20, 11), (13, 31, 9)]), (5, [(26, 9, 11), (12, 18, 9), (37, 19, 9), (22, 29, 10)])]):
        rng = np.random.default_rng(210 + i)
        c = C(48, 56)
        for y in range(12, 55):
            t = (y - 12) / 42
            x, w = 24 + bend * math.sin(t * 4.2) * (1 - t * .5), 2.5 + t * 3.5 + max(0, t - .85) * 14
            for X in range(round(x - w / 2), round(x + w / 2)):
                c.dot(X, y, "bark", 3.8 - (X + .5 - x) / w * 3 - ((X * 5 + y) % 7 == 0) + .3)
        for x, y, r in pads:
            c.line(24 + bend * math.sin((y - 6) / 42 * 4.2) * .8, y + 6, x, y + 2, "bark", 2, 2)
        for x, y, r in sorted(pads, key=lambda q: q[1]):
            for q in range(int(r * 9)):
                a, k = rng.uniform(0, math.tau), math.sqrt(rng.uniform(0, 1))
                X, Y = x + math.cos(a) * k * r, y + math.sin(a) * k * r * .38
                v = 2.7 - math.sin(a) * k * 1.5 - math.cos(a) * k * .7 + rng.normal(0, .3)
                for d in range(3):      # jarum: goresan pendek tegak
                    if 1 <= X < 47 and 1 <= Y - d < 54: c.dot(X, Y - d, "rimbun", max(1, v + d * .55))
        out.append(c.outline())
    return strip(out)


def tree_pine():
    with tema(pine="rimbun"): return E.tree_pine()


def tree_peach():
    with tema(peach="plum", cloth_r="purple"): return E.tree_peach()


def rock():
    """Batu cendekia: tegak, berlubang, bertudung lumut."""
    out = []
    for i, g in enumerate([[(12, 10.5, 9, 10.5)], [(8, 9.5, 6.6, 10), (17, 14, 5.8, 5.6)], [(15, 9.5, 7, 10), (6, 14, 5, 5)]]):
        c = C(24, 20)
        for j, q in enumerate(g): facets(c, *q, 11 * i + j + 5, "kapur", moss="lumut" if j == 0 else None, base=3.2, flat=.85)
        x, y = int(g[0][0]) + 1, 10
        c.rect(x, y, 2, 3, "kapur", 0); c.dot(x + 2, y + 1, "kapur", 1); c.dot(x, y + 3, "kapur", 5)
        out.append(c.outline())
    return strip(out)


def ore():
    with tema(stone="kapur"): return E.ore()


def tuft():
    """Pakis dan rumput bilah."""
    out = []
    for i in range(4):
        rng = np.random.default_rng(230 + i)
        c = C(12, 12)
        for q in range(5):
            a, ln = math.pi * (.14 + .18 * q) + rng.normal(0, .08), rng.integers(6, 10) - abs(q - 2)
            for m in range(ln):
                X, Y = 5.5 + math.cos(a) * m * .8, 11 - math.sin(a) * m + max(0, m - 4) ** 2 * .16 * abs(math.cos(a)) * 1.6
                c.dot(np.clip(X, 0, 11), min(11, Y), "lumut", (2 if m < 2 else 4 if q in (1, 2) else 3) + (m == ln - 1))
                if i % 2 and m > 2 and m % 2: c.dot(np.clip(X + 1, 0, 11), min(11, Y + 1), "lumut", 2)
        if i == 3:
            for x, y in ((2, 4), (8, 3)): c.dot(x, y, "bulan", 5); c.dot(x + 1, y, "bulan", 3); c.dot(x, y + 1, "bulan", 3)
        out.append(c)
    return strip(out)


def reed():
    with tema(bamboo="bilah", wood="daunkering", sand="bulan"): return E.reed()


def lantern():
    """Lentera batu kuil."""
    c = C(16, 32)
    c.rect(3, 28, 10, 3, "kapur", 3); c.rect(3, 28, 10, 1, "kapur", 5); c.rect(11, 29, 2, 2, "kapur", 1)
    c.rect(6, 18, 4, 10, "kapur", 3); c.rect(6, 18, 1, 10, "kapur", 4); c.rect(9, 18, 1, 10, "kapur", 1)
    c.rect(3, 16, 10, 2, "kapur", 3); c.rect(3, 16, 10, 1, "kapur", 5)
    c.rect(4, 9, 8, 7, "kapur", 2); c.rect(4, 9, 1, 7, "kapur", 4)
    c.rect(5, 10, 6, 5, "fire", 4); c.rect(6, 11, 3, 3, "fire", 5); c.rect(8, 10, 1, 5, "kapur", 1)
    for q in range(5): c.rect(6 - q, 4 + q, 4 + 2 * q, 1, "kapur", 5 - q * .5 if q < 4 else 2)
    c.rect(1, 7, 1, 1, "kapur", 5); c.rect(14, 7, 1, 1, "kapur", 3)
    c.rect(7, 1, 2, 3, "kapur", 4)
    for x, y in ((3, 7), (4, 6), (10, 8), (3, 28), (4, 28), (6, 24), (6, 25)): c.dot(x, y, "lumut", 3)
    return c.outline()


# ---------------------------------------------------------------- bangunan
def karst(w, h, seed, pinus=True):
    """Pilar batu kapur berdiri sendiri: pinggang sempit, kepala berumput."""
    rng = np.random.default_rng(seed)
    c = C(w, h)
    n1, n2, n3 = noise(w, h, 1.0, seed, 9), noise(w, h, 3, seed + 1, 5), noise(1, h, 1, seed + 2, 5)[:, 0]
    top = 20 if pinus else 8
    wl, wr = noise(1, h, 1, seed + 3, 4)[:, 0], noise(1, h, 1, seed + 4, 4)[:, 0]
    for y in range(top, h - 1):
        t = (y - top) / (h - top)
        hw = (w / 2 - 3) * (.80 - .26 * math.sin(min(1, t * 1.15) * 3.14) + .16 * t) * min(1, .45 + (y - top) / 7)
        a, b = w / 2 - hw - (wl[y] - .5) * w * .12 + (n3[y] - .5) * 4, w / 2 + hw + (wr[y] - .5) * w * .12 + (n3[y] - .5) * 4
        for x in range(max(1, round(a)), min(w - 1, round(b))):
            u = (x + .5 - a) / (b - a)
            v = 4.5 - u * 2.7 + (n1[y, x] - .5) * 2.0 + (n2[y, x] > .84) * .6 - (n2[y, x] < .1) * .9 - max(0, t - .86) * 7
            c.dot(x, y, "kapur", np.clip(v, 1, 5))
    m = c.a.copy()
    for q in range(2 + h // 34):      # undak: bibir batu terang, lumut menggantung di bawahnya
        y, x = int(rng.uniform(top + 14, h - 16)), int(rng.uniform(w * .22, w * .5))
        for k in range(int(rng.integers(w // 5, w // 2))):
            X = x + k
            if X >= w or not m[y, X]: continue
            Y = y + round(math.sin(k * .5) * 1.2)
            c.dot(X, Y, "kapur", 5 - k * .12); c.dot(X, Y + 1, "kapur", 1)
            for j in range(int(rng.integers(0, 6) * (.4 + .6 * (n2[y, X] > .4)))): c.dot(X, Y - 1 + j, "lumut", 4.4 - j * .7)
    foliage(c, [(w * .5 + dx, top + dy, r) for dx, dy, r in ((-w * .2, 2, w * .15), (w * .18, 3, w * .15), (0, 0, w * .18))], "lumut", rng, .2)
    if pinus:
        c.line(w * .5, top - 1, w * .5 + 3, top - 10, "bark", 2, 2)
        for x, y, r in ((w * .5 + 5, 8, 8), (w * .5 - 4, 12, 6)):
            for q in range(int(r * 9)):
                a, k = rng.uniform(0, math.tau), math.sqrt(rng.uniform(0, 1))
                X, Y = x + math.cos(a) * k * r, y + math.sin(a) * k * r * .4
                for d in range(3): c.dot(np.clip(X, 1, w - 2), max(1, Y - d), "rimbun", max(1, 2.7 - math.sin(a) * k * 1.4 - math.cos(a) * k * .7 + d * .5))
    for q in range(w // 7): foliage(c, [(rng.uniform(5, w - 5), h - 4, 3.2)], "lumut", rng, -.1)
    return c.outline()


def b_karst(): return karst(56, 104, 31)
def b_karst_kecil(): return karst(36, 60, 44, False)


def b_bambu():
    """Rumpun bambu raksasa."""
    rng = np.random.default_rng(77)
    c = C(56, 116)
    f = [bambu_batang(c, x, y, t, ln, rng, w, 13) for x, y, t, ln, w in ((14, 110, 14, -6, 5), (36, 110, 8, 7, 5), (25, 112, 4, -1, 7), (43, 113, 26, 5, 5), (7, 113, 34, -3, 4))]
    for g in f:
        for t in (.99, .9, .8, .68): bambu_daun(c, *g(t), rng, 11, 11, (t - .75) * 1.5)
    for g in f[2:]: bambu_daun(c, *g(.45), rng, 4, 7, -.4)
    for x, y in ((11, 113), (33, 114), (47, 114)):      # rebung
        for k in range(7): c.rect(x - (k + 2) // 3, y - 6 + k, 1 + (k + 2) // 3 * 2, 1, "daunkering", 4 - k % 3)
    return c.outline()


def b_air_terjun():
    """Tirai air dua undak di muka karst, kolam berbuih di kaki."""
    rng = np.random.default_rng(5)
    c = C(80, 96)
    n, m2 = noise(80, 96, .8, 6, 9), noise(80, 96, 1.2, 7, 4)
    for y in range(4, 95):      # bingkai batu
        t = y / 95
        a, b = 12 - t * 6 + (m2[y, 3] - .5) * 5, 68 + t * 6 + (m2[y, 60] - .5) * 5
        for x in range(max(1, int(a)), min(79, int(b))):
            c.dot(x, y, "kapur", np.clip(3.6 - (x - a) / (b - a) * 1.6 + (n[y, x] - .5) * 2.2 - (y > 84), 1, 5))
    def tirai(x0, x1, y0, y1):
        for y in range(y0, y1):
            for x in range(x0, x1):
                u = (x + .5 - x0) / (x1 - x0)
                e = min(u, 1 - u) * (x1 - x0)
                if e < 1.5 + 2 * m2[y, x]: 
                    if e < 1: continue
                    c.dot(x, y, "water", 2); continue
                v = 3.1 + (n[y, x] - .5) * 3.4 + (.9 if y - y0 < 3 else 0) + (y > y1 - 7) * .8
                c.dot(x, y, "water" if v < 4.4 else "bulan", np.clip(v, 2, 5))
    tirai(26, 54, 6, 46)
    c.rect(20, 46, 40, 4, "kapur", 4); c.put((c.Y == 49) & (c.X > 20) & (c.X < 60), "kapur", 1)
    tirai(18, 62, 47, 90)
    for q in range(90):      # buih
        x, y = rng.normal(40, 15), 90 - abs(rng.normal(0, 3))
        if 8 < x < 72: c.dot(x, y, "bulan", rng.integers(3, 6)); c.dot(x + 1, y, "bulan", 4)
    for q in range(24):
        x = rng.normal(40, 9); c.dot(x, 45 - abs(rng.normal(0, 1.6)), "bulan", rng.integers(4, 6))
    for x, y, r in ((11, 10, 7), (69, 9, 7), (20, 5, 5), (60, 5, 5), (10, 52, 5), (71, 56, 5), (8, 86, 5), (72, 88, 6)): foliage(c, [(x, y, r)], "lumut", rng, .1)
    return c.outline()


def b_aula_bulan():
    """Aula Bulan: dua atap malam, pintu bundar bercahaya, sayap berkisi."""
    with tema(**SEKTE):
        c = C(176, 124)
        plinth(c, 6, 109, 164, 14)
        c.rect(20, 76, 136, 34, "plaster", 4); c.rect(20, 102, 136, 8, "eboni", 2); c.rect(20, 102, 136, 1, "eboni", 4)
        for x in (27, 47, 113, 133): lattice(c, x, 82, 15, 17)
        beam(c, 16, 74, 144); under(c, 16, 74, 144, 7)
        for x in (18, 41, 64, 107, 130, 153): column(c, x, 77, 111, 5)
        under(c, 16, 74, 144, 4)
        # dinding atas
        c.rect(52, 34, 72, 16, "plaster", 3)
        for x in range(56, 118, 13): lattice(c, x, 39, 11, 9)
        beam(c, 50, 33, 76); under(c, 50, 33, 76, 5)
        roof(c, 88, 50, 76, 46, 83, 7, ridge=False, rows=4.5)
        c.rect(43, 47, 90, 4, "roof", 2); c.rect(43, 47, 90, 1, "roof", 5); c.rect(43, 50, 90, 1, "roof", 0)
        roof(c, 88, 12, 37, 34, 56, 7, rows=4.5)
        # pintu bulan: lingkaran terang membelah atap bawah
        d = np.hypot(c.X + .5 - 88, c.Y + .5 - 90)
        c.put((d < 20.5) & (c.Y < 110), "eboni", 1)
        c.put((d < 19.5) & (c.Y < 110), "perak", 3 - (c.X - 88) / 14)
        c.put((d < 16.6) & (c.Y < 110), "eboni", 0)
        c.put((d < 15.6) & (c.Y < 110), "bulan", np.clip(4.7 - np.hypot(c.X - 84, c.Y - 86) / 9, 2, 5))
        c.put((np.hypot(c.X - 95, c.Y - 85) < 13) & (d < 15.6), "gold", np.clip(4.6 - (c.Y - 76) / 13, 3, 5))
        c.rect(83, 98, 10, 12, "eboni", 1); c.rect(84, 99, 8, 11, "gold", 4); c.rect(87, 99, 2, 11, "eboni", 2)      # meja teh di balik pintu
        # pucuk: cakram bulan
        d = np.hypot(c.X + .5 - 88, c.Y + .5 - 7)
        c.put(d < 6.6, "perak", 3); c.put((d < 6.6) & (np.hypot(c.X - 90, c.Y - 5) > 5.2), "bulan", 5); c.put((d < 6.6) & (d > 5.6), "perak", 2)
        stairs(c, 72, 111, 32, 6)
        for x in (46, 126): hang_lantern(c, x, 81)
        for x in (56, 112):      # pedang batu berdiri di kiri kanan tangga
            c.rect(x, 97, 9, 15, "kapur", 3); c.rect(x, 110, 9, 3, "kapur", 2); c.rect(x, 97, 9, 1, "kapur", 5)
            c.rect(x + 3, 84, 3, 13, "perak", 3); c.rect(x + 3, 84, 1, 13, "perak", 5); c.rect(x + 4, 82, 1, 2, "perak", 5); c.rect(x + 1, 95, 7, 2, "gold", 3); c.rect(x + 1, 95, 7, 1, "gold", 5)
        return c.outline()


def b_gerbang_bulan():
    with tema(**SEKTE):
        c = C(96, 76)
        for x in (9, 29, 62, 82):
            c.rect(x - 3, 67, 11, 8, "kapur", 3); c.rect(x - 3, 67, 11, 1, "kapur", 5); c.rect(x + 6, 68, 2, 7, "kapur", 1)
            column(c, x, 28, 69, 5)
        beam(c, 5, 38, 86); beam(c, 26, 28, 44)
        c.rect(5, 43, 86, 2, "eboni", 3); c.rect(5, 44, 86, 1, "eboni", 1)
        under(c, 5, 34, 86, 3)
        for cx in (17, 79): roof(c, cx, 24, 37, 9, 16, 4, rows=3.5)
        roof(c, 48, 14, 31, 17, 28, 5, rows=4)
        d = np.hypot(c.X + .5 - 48, c.Y + .5 - 35)
        c.put(d < 9.5, "eboni", 1); c.put(d < 8.6, "malam", 1); c.put((d < 7.6) & (np.hypot(c.X - 51, c.Y - 32) > 6.4), "bulan", 4); c.put((d < 7.6) & (np.hypot(c.X - 51, c.Y - 32) > 6.4) & (c.X < 45), "bulan", 5)
        d = np.hypot(c.X + .5 - 48, c.Y + .5 - 7)
        c.put(d < 5.4, "perak", 2); c.put(d < 4.4, "bulan", 4); c.put((d < 4.4) & (c.X < 47), "bulan", 5)
        for x in (19, 73): hang_lantern(c, x, 46)
        for x in (12, 85):      # panji
            c.rect(x - 1, 47, 6, 17, "blue", 2); c.rect(x - 1, 47, 2, 17, "blue", 3); c.dot(x + 1, 52, "bulan", 5); c.dot(x + 2, 51, "bulan", 5); c.dot(x + 1, 53, "bulan", 5); c.dot(x + 2, 54, "bulan", 5); c.rect(x + 1, 63, 2, 1, "blue", 0)
        return c.outline()


def b_house():
    with tema(**SEKTE, plaster="plaster"): return E.b_house()
def b_pagoda():
    with tema(**SEKTE): return E.b_pagoda()
def b_forge():
    with tema(volcano="malam", path="hampar", redwood="kapur"): return E.b_forge()


def b_paviliun():
    """Paviliun enam sisi di tepi telaga, terbuka, satu bangku menghadap air."""
    with tema(**SEKTE):
        c = C(72, 72)
        plinth(c, 8, 60, 56, 10)
        c.rect(16, 36, 40, 24, "malam", 0); c.a[36:60, 16:56] = False
        for x in (22, 46): column(c, x, 33, 58, 3)
        c.rect(12, 52, 48, 1, "eboni", 4); c.rect(12, 53, 48, 1, "eboni", 1)
        for x in range(13, 59, 4): c.rect(x, 54, 1, 6, "eboni", 3)
        c.rect(27, 55, 18, 3, "wood", 4); c.rect(27, 57, 18, 1, "wood", 1); c.rect(29, 58, 2, 3, "wood", 2); c.rect(41, 58, 2, 3, "wood", 2)
        c.rect(34, 51, 4, 4, "teal", 4); c.rect(33, 52, 1, 2, "teal", 3); c.rect(38, 52, 1, 1, "teal", 2)      # poci
        for x in (10, 58): column(c, x, 33, 63, 4)
        beam(c, 9, 31, 54)
        roof(c, 36, 12, 34, 4, 34, 7, ridge=False, rows=4.5, power=1.5)
        c.rect(33, 9, 6, 3, "perak", 3); c.rect(34, 6, 4, 3, "perak", 4); c.rect(35, 3, 2, 3, "bulan", 5)
        hang_lantern(c, 15, 36); hang_lantern(c, 53, 36)
        return c.outline()


def b_papan():
    """Papan pesanan kota lereng: dua tiang bambu, atap genteng kecil, kertas tempelan."""
    c = C(36, 40)
    for x in (5, 28): c.rect(x, 12, 3, 27, "bilah", 3); c.rect(x, 12, 1, 27, "bilah", 4); c.rect(x + 2, 12, 1, 27, "bilah", 1)
    c.rect(4, 14, 28, 17, "wood", 1); c.rect(5, 15, 26, 15, "wood", 3); c.rect(5, 15, 26, 1, "wood", 4)
    for x, y, w, h, r in ((7, 17, 7, 8, "white"), (15, 16, 6, 6, "plaster"), (22, 18, 7, 9, "white"), (15, 24, 6, 5, "peach")):
        c.rect(x, y, w, h, r, 4); c.rect(x + 1, y + 2, w - 2, 1, "wood", 2); c.rect(x + 1, y + 4, w - 3, 1, "wood", 2); c.rect(x + w // 2, y, 1, 1, "cloth_r", 3)
    roof(c, 18, 3, 17, 3, 13, 3, ridge=False, rows=3, power=1.4)
    return c.outline()


def b_bengkel():
    """Bengkel boneka terbengkalai: atap jerami bolong, lengan-lengan kayu tergantung."""
    rng = np.random.default_rng(12)
    c = C(104, 80)
    with tema(stone="kapur"):
        plinth(c, 5, 69, 94, 9)
        c.rect(12, 40, 80, 30, "black", 1)
        for x in range(12, 92, 5):
            if x in (47, 52): continue
            c.rect(x, 42 + rng.integers(0, 3), 4, 27, "wood", 2); c.rect(x, 42, 1, 27, "wood", 3); c.rect(x + 3, 44, 1, 25, "wood", 1)
        c.rect(30, 45, 40, 25, "black", 1); c.rect(30, 45, 40, 1, "wood", 1)
        c.rect(32, 48, 36, 1, "wood", 3)
        for x, k in ((35, 0), (43, 1), (51, 2), (60, 0)):      # lengan, kepala, kaki tergantung
            c.rect(x + 1, 49, 1, 2, "bone", 2)
            if k == 2:
                c.put(np.hypot(c.X - x - 1, c.Y - 55) < 4.2, "wood", 4 - (c.X > x + 1) * 1.2); c.rect(x - 1, 55, 5, 1, "black", 0); c.dot(x + 1, 53, "cloth_r", 4)
            else:
                c.rect(x, 51, 3, 6, "wood", 4); c.rect(x + 2, 51, 1, 6, "wood", 2); c.dot(x + 1, 57, "metal", 4); c.rect(x + k, 58, 3, 5 - k, "wood", 3); c.rect(x + k, 58, 1, 4, "wood", 5)
        c.rect(30, 64, 40, 3, "wood", 4); c.rect(30, 66, 40, 1, "wood", 1); c.rect(33, 67, 3, 5, "wood", 2); c.rect(64, 67, 3, 5, "wood", 2)
        c.rect(38, 62, 7, 2, "metal", 4); c.rect(54, 61, 4, 3, "wood", 5); c.rect(47, 63, 5, 1, "bone", 4)
        for x in (10, 27, 71, 90): column(c, x, 38, 71, 4, "wood")
        under(c, 8, 38, 88, 5)
    for x in range(3, 101):      # atap jerami
        u = (x - 52) / 49
        y1 = 42 + abs(u) ** 2 * 3 + rng.integers(0, 3)
        for y in range(int(12 + abs(u) ** 1.6 * 14), int(y1)):
            t = (y - 12) / 30
            if np.hypot((x - 74) / 1.4, y - 27) < 5 + rng.uniform(0, 1.5): c.dot(x, y, "black", 1); continue
            c.dot(x, y, "daunkering", np.clip(3.9 - u * .9 - (y % 7 == 6) * 1.6 + (y % 7 == 0) * .6 + rng.normal(0, .55) - t * .4, 1, 5))
    c.rect(36, 9, 32, 4, "wood", 3); c.rect(36, 9, 32, 1, "wood", 5); c.rect(36, 12, 32, 1, "wood", 1)
    for x in (40, 50, 60): c.line(x, 7, x + 4, 15, "wood", 4)
    foliage(c, [(16, 32, 5), (24, 29, 4), (90, 36, 4)], "lumut", rng)
    c.line(86, 20, 95, 60, "bilah", 3); bambu_daun(c, 90, 38, rng, 5, 6)
    # tumpukan boneka rusak di samping
    c.put(np.hypot(c.X - 20, c.Y - 71) < 4.4, "wood", 4 - (c.X > 20) * 1.2); c.rect(18, 71, 5, 1, "black", 0); c.line(24, 75, 33, 72, "wood", 3, 2)
    return c.outline()


def b_jangkar():
    """Jangkar nadi: tiang batu sebesar pohon, terpotong rata, sisa Qi menyala di lukanya."""
    rng = np.random.default_rng(8)
    c = C(56, 64)
    n = noise(56, 64, 1.0, 9, 6)
    for y in range(18, 60):
        t = (y - 18) / 42
        hw = 17 + 6 * max(0, t - .55) ** 1.5 * 3
        for x in range(max(1, round(28 - hw)), min(55, round(28 + hw))):
            u = (x + .5 - 28) / hw
            c.dot(x, y, "kapur", np.clip(3.4 - u * 1.7 + (n[y, x] - .5) * 1.4 - (t > .9), 1, 5))
    e = ((c.X + .5 - 28) / 17) ** 2 + ((c.Y + .5 - 17) / 6) ** 2
    c.put(e < 1, "kapur", 5)      # potongan halus
    for k, r in enumerate((.72, .46, .2)): c.put(np.abs(e - r) < (.09, .1, .12)[k], "qi", 3 + (k > 0))
    c.put(e < .08, "qi", 5)
    for x0, dx in ((16, -1), (27, 1), (38, 1)):      # urat nadi
        x = x0
        for y in range(23, 58):
            c.dot(x, y, "qi", 4 if (y // 3) % 3 else 2); c.dot(x + 1, y, "qi", 2)
            if rng.random() < .3: x += rng.choice([-1, 1])
    for y in (30, 46):      # lilitan rantai dan jimat
        for x in range(11, 46):
            Y = y + round(3 * math.sin((x - 11) / 34 * 3.14))
            if c.a[Y, x]: c.dot(x, Y, "metal", 4 if x % 4 < 2 else 1); c.dot(x, Y + 1, "metal", 1)
    for x, y in ((20, 34), (32, 35)):
        c.rect(x, y, 5, 9, "bone", 4); c.rect(x + 4, y, 1, 9, "bone", 2); c.rect(x + 1, y + 2, 3, 1, "cloth_r", 3); c.rect(x + 2, y + 2, 1, 5, "cloth_r", 3)
    for x in (6, 15, 27, 40, 49): facets(c, x, 58, 5.5, 5, 70 + x, "kapur", n=7, moss="lumut")
    return c.outline()


def pedang(c, x, y0, top, w, gagang, kain=None, miring=0, karat=False):
    """Pedang tertancap: gagang di atas."""
    X = lambda y: x + round(miring * (y0 - y) / (y0 - top))
    g = top + 7
    for y in range(g + 2, y0):
        for k in range(w):
            c.dot(X(y) + k, y, "volcano" if karat and (y * 3 + k) % 5 == 0 else "metal", 5 if k == 0 else 3 if k < w - 1 or w < 3 else 2)
    for k in range(-2, w + 2): c.dot(X(g) + k, g + 1, gagang, 4 if k < w else 2); c.dot(X(g) + k, g, gagang, 5 if k < 1 else 3)
    for y in range(top + 1, g):
        for k in range(min(2, w)): c.dot(X(y) + k, y, "eboni", 4 - k - y % 2)
    c.dot(X(top), top, gagang, 5); c.dot(X(top) + 1, top, gagang, 3)
    if kain:
        for k in range(7): c.dot(X(g) + w + (k > 2) + (k > 4), g + 1 + k, kain, 4 - k % 2); c.dot(X(g) + w + 1 + (k > 3), g + 1 + k, kain, 2)


def _gundukan(c, x, y, rng):
    for k in range(-5, 6):
        for j in range(3 - abs(k) // 2): c.dot(x + k, y - j, "lumut" if (k + j) % 3 else "kapur", 3 - (k > 1) + (j == 2 - abs(k) // 2))


def _nisan(i):
    rng = np.random.default_rng(40 + i)
    c = C(18, 32)
    [lambda: pedang(c, 8, 29, 4, 3, "gold", "cloth_r", 1), lambda: pedang(c, 8, 29, 7, 2, "perak", None, -3, True),
     lambda: pedang(c, 7, 29, 2, 4, "perak", "blue", 0), lambda: pedang(c, 8, 29, 12, 3, "wood", None, 3, True)][i]()
    _gundukan(c, 8, 30, rng)
    return c.outline()


def b_pedang_0(): return _nisan(0)
def b_pedang_1(): return _nisan(1)
def b_pedang_2(): return _nisan(2)
def b_pedang_3(): return _nisan(3)


def b_pedang_tara():
    """Yang pendek, pedang kebesaran milik anak sebelas tahun. Seseorang rutin menaruh manisan."""
    c = C(24, 26)
    pedang(c, 10, 23, 7, 4, "gold", "peach", 0)
    _gundukan(c, 11, 24, None)
    c.rect(16, 21, 6, 2, "bone", 4); c.rect(16, 22, 6, 1, "bone", 2); c.rect(17, 19, 2, 2, "cloth_r", 4); c.rect(19, 19, 2, 2, "peach", 4)
    c.dot(4, 22, "bulan", 5); c.dot(3, 23, "bulan", 4); c.dot(5, 23, "bulan", 4); c.dot(4, 23, "gold", 4)
    return c.outline()


def b_boneka():
    """Boneka latihan: tiang kayu berlengan, penuh bekas tebasan."""
    c = C(26, 34)
    column(c, 11, 8, 33, 4, "wood")
    c.rect(7, 12, 12, 12, "daunkering", 3); c.rect(7, 12, 3, 12, "daunkering", 4); c.rect(16, 12, 3, 12, "daunkering", 2)
    for y in (14, 21): c.rect(7, y, 12, 1, "cloth_r", 3)
    c.line(9, 17, 15, 20, "black", 1); c.line(10, 20, 16, 16, "black", 1)
    for x0, x1, y in ((2, 7, 15), (19, 24, 17)): c.rect(x0, y, x1 - x0, 3, "wood", 3); c.rect(x0, y, x1 - x0, 1, "wood", 5)
    c.put(np.hypot(c.X + .5 - 13, c.Y + .5 - 7) < 5, "wood", np.clip(4.3 - (c.X - 9) * .32, 2, 5))
    c.rect(10, 7, 2, 1, "black", 0); c.rect(14, 7, 2, 1, "black", 0); c.rect(12, 9, 2, 1, "cloth_r", 3)
    return c.outline()


def b_rak_pedang():
    c = C(36, 32)
    for x in (3, 30): c.rect(x, 8, 3, 22, "eboni", 3); c.rect(x, 8, 1, 22, "eboni", 5); c.rect(x - 1, 29, 5, 2, "eboni", 2)
    for y in (11, 23): c.rect(2, y, 32, 2, "eboni", 4); c.rect(2, y + 1, 32, 1, "eboni", 1)
    for x, k in ((8, "blue"), (14, "cloth_r"), (20, "blue"), (26, "bone")): 
        c.rect(x, 9, 2, 19, "metal", 4); c.rect(x, 9, 1, 19, "metal", 5); c.rect(x - 1, 8, 4, 1, "gold", 4); c.rect(x, 3, 2, 5, "eboni", 4); c.rect(x + 2, 9, 1, 5, k, 3)
    return c.outline()


# ---------------------------------------------------------------- makhluk
def boneka(c, f, d):
    """Boneka Pedang: caping jerami, wajah kayu tanpa mata, lengan kanan langsung bilah."""
    walk = f < 4
    bob = -(f % 2) if walk else (1 if f in (4, 7) else 0)
    sw = (1, 0, -1, 0)[f] if walk else 0
    x, y = 12, 15 + bob
    sisi = d == 2
    if f == 5 and sisi: x -= 3
    if f == 6: y += 5
    kayu = "wood"

    def kaki(k):
        if sisi:
            hx, fx = x + k * .8, x + (4 * sw * k if walk else (4.5 * k if f == 5 else 2.6 * k))
        else:
            hx, fx = x + 2.4 * k, x + (3 if f != 5 else 4.4) * k
        up = max(0, sw * k) * 2.2
        kn = ((hx + fx) / 2 + (.9 if sisi else .5 * k), (y + 9 + 29 - up) / 2)
        c.tube([(hx, y + 8), kn], [1.5, 1.2], kayu, dim=int(sisi and k < 0))
        c.tube([kn, (fx, 28.6 - up)], [1.1, 1.5], kayu, dim=int(sisi and k < 0))
        c.ell(*kn, 1.2, 1.2, "metal", line=0)
        c.tube([(fx - (0 if sisi else .6), 29.2 - up), (fx + (2 if sisi else .6), 29.4 - up)], 1.2, "eboni", dim=-1)

    def lengan_bilah(a, b, u):
        c.tube([a, b], [1.5, 1.3], kayu); c.ell(*a, 1.5, 1.5, "metal", line=1)
        n = math.hypot(u[0] - b[0], u[1] - b[1])
        c.tube([b, u], [1.5, .5], "metal", line=1)
        c.seg(((b[0] * 2 + u[0]) / 3, (b[1] * 2 + u[1]) / 3), u, "metal", 5)
        c.ell(*b, 1.4, 1.4, "gold", line=0)

    def lengan(a, b, h):
        c.tube([a, b, h], [1.4, 1.1, 1.2], kayu); c.ell(*b, 1.1, 1.1, "metal", line=0); c.ell(*a, 1.4, 1.4, "metal", line=1)
        c.px([(h[0] - 1, h[1] + 1), (h[0] + 1, h[1] + 1)], kayu, 4)

    if sisi: lengan((x + 1, y + 2), (x + 3.4, y + 5), (x + 5.6, y + (3 if f == 4 else 7) - sw))
    if sisi and f == 4: pass
    kaki(-1); kaki(1)
    # rok kain sekte yang tinggal sobekan
    for k in (-3, -1, 1, 3) if not sisi else (-2, 0, 2):
        c.poly([(x + k - 1.4, y + 7), (x + k + 1.4, y + 7), (x + k * 1.25 + .6, y + 12 + (k % 4 == 1) * 1.5), (x + k * 1.2 - 1, y + 11)], "malam", idx=3 - (k > 0), line=1)
    # dada: tong kayu berpita besi
    w = 3.4 if sisi else 4.6
    c.poly([(x - w + .6, y), (x + w - .6, y), (x + w, y + 4), (x + w - 1.2, y + 8), (x - w + 1.2, y + 8), (x - w, y + 4)], kayu, top=5)
    for yy in (y + 1, y + 6): c.seg((x - w + 1, yy), (x + w - 2, yy), "metal", 2)
    for k in (-1.6, 1.4): c.seg((x + k, y + 2), (x + k, y + 5), kayu, 1)
    if d == 0:
        c.poly([(x - 2, y + 1), (x + 2, y + 1), (x + 2, y + 7), (x - 2, y + 7)], "bone", idx=4, line=0)      # jimat perintah
        c.px([(x - 1, y + 2), (x, y + 2), (x, y + 3), (x - 1, y + 4), (x, y + 5)], "cloth_r", 3)
    elif d == 1: c.ell(x, y + 3.4, 1.8, 1.8, "gold", line=1); c.px([(x - .5, y + 3)], "eboni", 0)      # kunci putar di punggung
    if not sisi:
        k = -1 if d == 0 else 1
        lengan((x - 5 * k, y + 2), (x - 7 * k, y + 5), (x - 6.4 * k, y + 8.4 + sw)) if False else None
        lengan((x + 5 * -k, y + 2), (x + 7 * -k, y + 5 - (f == 5)), (x + 6.6 * -k, y + 8 + sw * k))
        a = (x + 5 * k, y + 2)
        if walk or f > 5: lengan_bilah(a, (x + 6.8 * k, y + 5), (x + 8.6 * k, min(29, y + 14)))
        elif f == 4: lengan_bilah(a, (x + 7.4 * k, y - 1), (x + 5 * k, y - 11))
        else: lengan_bilah(a, (x + 5 * k, y + 6 if d == 0 else y - 1), (x - 5 * k, y + 14) if d == 0 else (x - 3 * k, y - 11))
    else:
        a = (x - .6, y + 2)
        if walk or f > 5: lengan_bilah(a, (x - 1 - sw, y + 6), (x + 3.4 - sw * 2, y + 14))
        elif f == 4: lengan_bilah(a, (x - 5, y + .4), (x - 9, y - 7))
        else: lengan_bilah(a, (x + 4, y + 3.6), (x + 13.6, y + 4))
    # kepala bola dan caping
    hx, hy = x + (1 if sisi else 0) + (1 if f == 5 and sisi else 0) + (1.4 if f in (6, 7) else 0), y - 3.6 + (1 if f in (6, 7) else 0)
    c.ell(hx, hy + .6, 3.6, 3.6, "jerami")
    if d == 0: c.seg((hx - .4, hy), (hx - .4, hy + 2.6), "lava", 3); c.px([(hx - .4, hy + 1)], "lava", 5)
    elif sisi: c.seg((hx + 2, hy), (hx + 2, hy + 2), "lava", 4)
    hy -= .6
    c.poly([(hx - 7.4, hy - .6), (hx - 1, hy - 7), (hx + 1, hy - 7), (hx + 7.4, hy - .6), (hx + 4, hy + .4), (hx - 4, hy + .4)], "jerami", top=5, line=1)
    for k in (-4, -1.4, 1.4, 4): c.seg((hx + k * .3, hy - 5.6), (hx + k, hy - 1.2), "jerami", 2 if k > 0 else 3)
    c.seg((hx - 6, hy - .8), (hx + 6, hy - .8), "jerami", 1)


def laba(c, f):
    """Laba-laba Bambu: perut beruas seperti batang bambu, kaki panjang menyiku ke dua sisi."""
    ph = f / 4 * M.TAU
    dy, dx = (0, -.6, 0, -.6, 1.4, -1.6)[f], (0, 0, 0, 0, -1.6, 2)[f]
    H = "hijaulaba"

    def kaki(k, far):
        ax, ay = 18.6 + dx - k * 1.3, 13 + dy + (0 if far else 1.6)
        gx = (10.5, 4.6, -5.4, -12.4)[k]
        if f < 4: ay2, rx = max(0, math.sin(ph + k * 2.1 + far * 3.1)) * 1.8, gx + 1.4 * math.cos(ph + k * 2.1 + far * 3.1)
        elif f == 4: ay2, rx = (7 if k == 0 else 0), gx * (.8 if k == 0 else 1)
        else: ay2, rx = (3 if k == 0 else 0), gx + (2 if k < 2 else -1.6)
        fx, fy = min(30.6, max(1.2, ax + rx)), (13.6 if far else 21.8) - ay2
        kx, ky = ax + rx * .58, max(1.4, (4.4 if far else 11.6) - ay2 * .5 + (abs(gx) < 6) * -.8)
        c.tube([(ax, ay), (kx, ky)], [.8, .75], H, dim=far, line=1, top=4)
        c.tube([(kx, ky), (fx, fy)], [.7, .4], H, dim=far, line=1, top=3)
        c.px([(kx, ky)], "bilah", 5 - far)
    for k in range(4): kaki(k, 1)
    ab = dy - (1.6 if f == 4 else 0)      # perut terangkat saat mengancang
    c.ell(8.6 + dx * .4, 12 + ab, 6.6, 5.2, "bilah", line=2)
    for px, ry in ((4.6, 3.8), (8.2, 5), (11.8, 4.2)):      # ruas bambu
        X = px + dx * .4
        c.seg((X, 12 + ab - ry), (X, 12 + ab + ry - 1), "bilah", 1); c.seg((X + 1, 12 + ab - ry), (X + 1, 12 + ab), "bilah", 5)
    c.px([(9.8 + dx * .4, 9 + ab), (9.8 + dx * .4, 11 + ab), (6 + dx * .4, 10 + ab)], "cloth_r", 3)
    c.ell(18.4 + dx, 13.6 + dy, 4, 3.3, H, line=2, top=5)
    c.px([(20 + dx, 12 + dy), (21.4 + dx, 12.8 + dy)], "lava", 5); c.px([(19 + dx, 11.4 + dy), (21 + dx, 11.4 + dy)], "lava", 3)
    for q in (0, 1.8): c.tube([(20.8 + dx - q, 15.6 + dy), (22 + dx - q, 18 + dy)], [.9, .4], "bone", line=1)
    for k in range(4): kaki(k, 0)


def rubah(c, f, s, o):
    """Rubah roh menghadap kanan, ruang 32x24 dikali s. o: fur, belly, sock, off, ekor (daftar sudut), panjang, tebal."""
    ox, oy = o["off"]
    P = lambda x, y: (x * s + ox, y * s + oy)
    F, B, K = o["fur"], o["belly"], o["sock"]
    ph = f / 4 * M.TAU
    dy, dx, hx, hy = [(0, 0, 0, 0), (-.7, 0, 0, .4), (0, 0, 0, 0), (-.7, 0, 0, .4), (2.2, -1.8, -1.4, 2.6), (-1.2, 1.6, 1.8, 1.0)][f]
    # ekor: tiap helai melengkung sendiri
    for k, a in enumerate(o["ekor"]):
        g = math.sin(ph + k * .9) * .10 if f < 4 else (.16 * (-1) ** k if f == 4 else -.12)
        ln = o["panjang"] * (1 + .12 * ((k * 5) % 3 - 1))
        p = [P(8.4 + dx, 11.6 + dy)]
        for q in range(1, 6):
            t = q / 5
            b = a + g * t * 2 + (t - .3) * o.get("ikal", .7) * (1 if a > math.pi else -1) * -1
            p.append((p[-1][0] + math.cos(b) * ln * s / 5, p[-1][1] + math.sin(b) * ln * s / 5))
        r = [o["tebal"] * s * v for v in (.45, .8, 1.05, 1.1, .8, .25)]
        c.tube(p, r, F, line=2, top=4, dim=int(k % 2 and len(o["ekor"]) > 3))
        c.tube(p[3:], [r[3] * .62, r[4] * .75, r[5]], B, line=0, top=5)

    def kaki(hipx, phase, far, back):
        if f < 4: fx, up = hipx + 3 * math.cos(ph + phase), max(0, -math.sin(ph + phase)) * 2.4
        elif f == 4: fx, up = hipx + 2, 0
        else: fx, up = hipx + (6.4 if not back else -4.8), (5 if not back else 0) + far
        hipy, fy = 14 + dy, 22 - up
        kx, ky = (hipx + fx) / 2 + (-1.8 if back else .9), (hipy + fy) / 2 + .2
        c.tube([P(hipx, hipy), P(kx, ky)], [1.9 * s, .95 * s], F, dim=far)
        c.tube([P(kx, ky), P(fx, fy - .3), P(fx + 1.1, fy)], [.9 * s, .72 * s, .75 * s], K, dim=far, line=1)
    kaki(20.6 + dx, math.pi, 1, False); kaki(10.6 + dx, 0, 1, True)
    c.tube([P(10 + dx, 12.6 + dy), P(15 + dx, 12 + dy), P(20.4 + dx, 12.2 + dy)], [3.1 * s, 2.5 * s, 3.4 * s], F, top=4)
    c.tube([P(12.6 + dx, 14.4 + dy), P(19 + dx, 15 + dy)], [.7 * s, 1.1 * s], B, line=0)
    kaki(18.6 + dx, 0, 0, False); kaki(9.4 + dx, math.pi, 0, True)
    X, Y = 24.4 + dx + hx, 7.4 + dy + hy
    c.tube([P(20.4 + dx, 11.4 + dy), P(X - .8, Y + 1)], [3 * s, 2 * s], F, top=4, line=1)
    for q in range(4): c.tube([P(20.2 + dx + q * .9, 11 + dy + q * .5), P(20.6 + dx + q * .8, 16 + dy - q * 1.0)], [1.5 * s, .4 * s], B, line=1, top=5)      # surai dada
    c.poly([P(X - 1, Y - 1), P(X - .4, Y - 7), P(X + 1.8, Y - 1.2)], F, idx=2)
    c.ell(*P(X, Y), 2.7 * s, 2.35 * s, F, top=4)
    c.tube([P(X + 1.2, Y + .7), P(X + 5.4, Y + 1.7)], [1.5 * s, .55 * s], F, line=0, top=4)
    c.tube([P(X + .4, Y + 1.9), P(X + 4.6, Y + 2.2)], [.9 * s, .4 * s], B, line=0)
    if f == 5: c.poly([P(X + 1.4, Y + 1.8), P(X + 5, Y + 2.4), P(X + 3.6, Y + 4.2), P(X + 1, Y + 3.2)], "cloth_r", idx=2, line=1); c.px([P(X + 3.4, Y + 2.5), P(X + 4.4, Y + 2.5)], "white", 5)
    c.poly([P(X - 2.4, Y - .4), P(X - 2.6, Y - 7), P(X + .6, Y - 1.8)], F, idx=4)
    c.poly([P(X - 1.8, Y - 1.8), P(X - 2.1, Y - 5), P(X - .2, Y - 2)], o.get("telinga", "cloth_r"), idx=3, line=0)
    c.px([P(X + 5.6, Y + 1.3)] + ([P(X + 5.6 + .5, Y + 1.3)] if s > 1.5 else []), "black", 0)
    m = o["mata"]
    if s < 1.5:
        c.px([P(X + 1.4, Y - .2)], *m); c.px([P(X + .4, Y - 1)], F, 1)
    else:
        e = P(X + 1, Y - .1)
        c.seg(e, (e[0] + 3, e[1] - 1), F, 0); c.seg((e[0], e[1] + 1), (e[0] + 2, e[1]), *m); c.px([(e[0] + 1, e[1])], m[0], 5)
        for q in range(3): c.px([P(X - .2 + q * .2, Y - 2 + q * .45)], "cloth_r", 4)      # tanda di dahi
        c.seg(P(X - 1.4, Y + 1.2), P(X + .4, Y + .9), "cloth_r", 3)


def rubah_kabut(c, f):
    rubah(c, f, .92, dict(fur="kabutbulu", belly="bulan", sock="kabutbulu", off=(3, 2.6), ekor=[math.pi * 1.12, math.pi * .96], panjang=9.5, tebal=2.0, mata=("qi", 5), telinga="malam", ikal=1.1))
    # kaki dan ujung ekor larut jadi kabut
    for y in range(c.h):
        for x in range(c.w):
            if c.r[y, x] >= 0 and (y > 18 and (x + y * 2) % 4 < (y - 17) * 1.1 or x < 4 and (x * 3 + y) % 4 < 4 - x): c.r[y, x] = -1
    for k in range(5):
        q = (k * 6.1 + f * 1.7) % 27 + 2
        c.px([(q + j, 21 - k % 2) for j in range(4)] + [(q + 1, 20 - k % 2), (q + 2, 20 - k % 2)], "kabutbulu", 3 + k % 2, glow=True)


def ambar(c, f):
    a = [math.pi * (.80 + .088 * k) for k in range(9)]
    a = [a[k] for k in (0, 8, 1, 7, 2, 6, 3, 5, 4)]      # ekor tengah paling depan
    rubah(c, f, 1.9, dict(fur="ambar", belly="bone", sock="eboni", off=(30, 19), ekor=a, panjang=15, tebal=1.75, mata=("gold", 5), ikal=.35))


# ---------------------------------------------------------------- tokoh
KEPALA_BAYU = {
    "front": ["....bccb....", "...bcddcb...", "....xXXx....", "...bcddcb...", "..bcdddccb..", ".bcdddcdcba.", ".bcddcddcba.", ".bcdscdcrba.",
              ".bcsssccrba.", ".bbEssrErb..", ".b.sesserb..", ".a.qsmsr.a..", "....qrrq....", "............"],
    "back": ["....bccb....", "...bcddcb...", "....xXXx....", "...bccdcb...", "..bccddccb..", ".bccdddccba.", ".bcddcdccba.", ".bcdccdccba.",
             ".bcdccdcbba.", ".bccdcccbba.", "..bcdccbba..", "...bcccba...", "....bccb....", "....bcb....."],
    "side": ["..bccb......", ".bcddcb.....", "..xXXx......", "...bcddcb...", "..bcdddccb..", ".bcdddcdcb..", ".bcddcdcrb..", ".bcddccrrs..",
             ".bcdcqrrss..", ".bccbqrrEs..", ".abcbqrress.", "..abbqrrm...", "...bb.qrr...", "............"],
}
BAYU = dict(robe="malam", trim="perak", sash="bulan", rib="perak", hair="rambutbiru", head=KEPALA_BAYU, longhair=True)


def bayu_duel(c, f, d):
    if f != 6:
        M.human(c, d, f, BAYU)
        y = 16 - (f % 2 if f < 4 else 0)      # pelindung bahu perak di sisi kirinya
        x = {4: 10, 5: 9.5, 7: 15}.get(f, 11.6) if d == 2 else (7.2 if d == 0 else 16.8)
        c.ell(x, y + .4, 2.4, 2, "perak", line=1); c.px([(x - 1, y + 1.4), (x, y + 1.4), (x + 1, y + 1.4)], "perak", 1)
        return
    # kalah: berlutut satu kaki, bertumpu pada pedang
    x = 11
    M.blade(c, (x + 7.4, 15), (x + 7.4, 29.4), BAYU)
    c.tube([(x - 1, 23), (x - 5, 28.6), (x - 7.6, 28.8)], [2.6, 1.9, 1.4], "malam", dim=1)
    c.ell(x - 8, 28.6, 1.8, 1.5, "black", top=5)
    c.tube([(x, 23), (x + 3.6, 23.6), (x + 3.6, 28.4)], [2.6, 2.3, 1.6], "malam", top=4)
    c.ell(x + 4.2, 29, 2.1, 1.4, "black", top=5)
    c.poly([(x - 4, 14.4), (x + 3.6, 14.4), (x + 4, 24), (x - 5.6, 25.4)], "malam", top=4)
    c.seg((x - 5, 24.6), (x + 3, 23.6), "perak", 3)
    c.poly([(x - 4, 20), (x + 3.6, 20), (x + 3.8, 22), (x - 4.4, 22)], "bulan", line=0, top=4)
    M.arm(c, (x + 2.4, 16), (x + 5.6, 17), BAYU); M.arm(c, (x - 3.4, 16), (x + .4, 20.6), BAYU)
    c.stamp(x - 5.4, 4, KEPALA_BAYU[("front", "back", "side")[d]], M.human_key(BAYU, True))


def npc_bayu(c, f):
    st = BAYU | dict(sash="bulan")
    c.poly([(16, 14 + f), (19, 15 + f), (21, 26), (17, 27)], "malam", idx=2)      # jubah luar tersampir
    x, y = M.npc_base(c, f, st)
    for s in (-1, 1): c.poly([(x + s * 3, y + .4), (x + s * 7, y + 1.6), (x + s * 5.6, y + 4)], "perak", idx=4 if s < 0 else 3)      # pelindung bahu
    c.tube([(x, y + 9), (x, 28.6)], 1.2, "malam", dim=1); c.seg((x, y + 10), (x, 27), "perak", 4)      # pedang bersarung di depan
    c.tube([(x - 2, y + 8), (x + 2, y + 8)], .8, "gold", line=1); c.tube([(x, y + 4), (x, y + 7)], .9, "eboni", dim=-1)
    for s in (-1, 1): M.arm(c, (x + s * 4.6, y + 2), (x + s * 2.8, y + 5), st, wide=2.1)
    c.stamp(x - 6, y - 13, KEPALA_BAYU["front"], M.human_key(st))


def npc_wulung(c, f):
    st = dict(robe="grey", trim="malam", sash="malam", hair="perak", rib="perak")
    c.poly([(5, 14 + f), (19, 14 + f), (21.6, 28), (2.6, 28)], "malam", top=4)      # mantel ketua
    c.seg((3, 27.4), (21, 27.4), "perak", 4)
    x, y = M.npc_base(c, f, st)
    for s in (-1, 1): c.poly([(x + s * 2.4, y), (x + s * 7.6, y + 1), (x + s * 6.4, y + 14), (x + s * 3.8, y + 14)], "malam", idx=3 if s < 0 else 2, line=1); c.seg((x + s * 3, y + 1), (x + s * 4, y + 13), "perak", 3)
    for s in (-1, 1): M.arm(c, (x + s * 5, y + 3), (x + s * 2.6, y + 7), dict(robe="malam", trim="perak"), wide=2.4)
    c.poly([(x - 2, y + 5), (x + 2, y + 5), (x + 1.4, y + 8), (x - 1.4, y + 8)], "bone", idx=4)      # cangkir teh
    c.seg((x - 2, y + 5), (x + 1, y + 5), "ambar", 2)
    c.px([(x - 1 + f, y + 3), (x - f, y + 2), (x - 1 + f, y + 1)], "bulan", 4, glow=True)
    c.stamp(x - 6, y - 13, ["...K.K.K....", "...KjKjK....", "...kKjKk....", "..bcdddccb..", ".bcddcddcba.", ".bcdsssdcba.", ".bsssssrrba.", ".bbbssrbbba.",
                            ".bsEssrErba.", ".cqsssrrqb..", ".cqddcdcqb..", ".bcdrmrcba..", ".bcqdcrqba..", ".b..dc..ba.."], M.human_key(st) | {"k": ("perak", 1), "K": ("perak", 3), "j": ("perak", 5)})
    c.poly([(x - 1.6, y), (x + 1.4, y), (x + .4, y + 4), (x - .4, y + 4.4)], "perak", line=1)      # janggut sempit


def npc_suri(c, f):
    st = dict(robe="blue", trim="bulan", sash="malam", rib="teal", hair="hair")
    x, y = M.npc_base(c, f, st)
    c.poly([(x - 5, y + 9), (x + 5, y + 9), (x + 5.6, y + 13), (x - 5.6, y + 13)], "bulan", top=4, line=1)      # celemek dagangan
    M.arm(c, (x - 4.6, y + 2), (x - 5.6, y + 7), st)
    M.arm(c, (x + 4.6, y + 2), (x + 8, y - 2 - f * 2), st)      # melambai
    c.poly([(x + 7, y - 9 - f * 2), (x + 11.6, y - 8 - f * 2), (x + 11, y - 4 - f * 2), (x + 7, y - 5 - f * 2)], "bone", idx=4)      # tiket
    c.px([(x + 8, y - 7 - f * 2), (x + 9, y - 7 - f * 2), (x + 10, y - 6 - f * 2)], "cloth_r", 3)
    c.tube([(x - 6, y - 1), (x + 5, y + 10)], .5, "eboni", line=0); c.tube([(x + 3, y + 9), (x + 7, y + 13)], 1, "malam", dim=-1)
    c.stamp(x - 9, y - 13, [".bccb........bccb.", "bcddcb.bccb.bcddcb", "bcddccbcddcbccddcb", "bcdcxXcddddcXxcdcb", ".bcbbxWWWWWWxbbcb.", ".bcb.bWWWWWWcb.bcb", "..b..bcddccdcb..b.",
                            "..b..bcsdscrcb..b.", ".....bcsssssrb....", ".....bsEssrErb....", ".....bsesssesb....", "......tsWWWrt.....", "......rmmmmr......", ".......qrrq......."],
            M.human_key(st) | {"t": ("peach", 3)})


# ---------------------------------------------------------------- ikon bahan
def ikon_benang_kabut(c, f):
    """Gulungan benang laba-laba di kumparan bambu."""
    c.tube([(6, 17), (18, 6)], 1.6, "bilah")
    c.tube([(8.4, 14.8), (15.6, 8.2)], [4.4, 4.4], "kabutbulu", line=2)
    for k in range(5): c.seg((6.6 + k * 2, 10.4 - k * 1.6), (11 + k * 2, 17.4 - k * 2), "bulan", 5 if k % 2 == 0 else 3)
    c.seg((14, 15), (17, 19), "bulan", 4); c.seg((17, 19), (20, 18), "bulan", 5); c.px([(21, 17)], "qi", 5)


def _lembar(n, w, h, kol, fn, baris=1): M.sheet(n, w, h, kol, fn, baris)


MAKHLUK = {
    "boneka": lambda n: _lembar(n, 24, 32, 8, boneka, 3), "bayu_duel": lambda n: _lembar(n, 24, 32, 8, bayu_duel, 3),
    "laba": lambda n: _lembar(n, 32, 24, 6, laba), "rubah_kabut": lambda n: _lembar(n, 32, 24, 6, rubah_kabut), "ambar": lambda n: _lembar(n, 96, 64, 6, ambar),
    "npc_bayu": lambda n: _lembar(n, 24, 32, 2, npc_bayu), "npc_wulung": lambda n: _lembar(n, 24, 32, 2, npc_wulung), "npc_suri": lambda n: _lembar(n, 24, 32, 2, npc_suri),
    "ikon_benang_kabut": lambda n: _lembar(n, 24, 24, 1, ikon_benang_kabut),
}
MEDAN = {f.__name__: (f, "_kabut") for f in (ground, paving, emblem, cliff, tree_bamboo, tree_oak, tree_pine, tree_peach, rock, ore, tuft, reed, lantern, b_house, b_pagoda, b_forge)}
MEDAN |= {f.__name__: (f, "") for f in (b_aula_bulan, b_gerbang_bulan, b_karst, b_karst_kecil, b_bambu, b_air_terjun, b_paviliun, b_papan, b_bengkel, b_jangkar,
                                        b_pedang_0, b_pedang_1, b_pedang_2, b_pedang_3, b_pedang_tara, b_boneka, b_rak_pedang)}


def main(nama):
    for n, (f, akhiran) in MEDAN.items():
        if nama and n not in nama: continue
        im = f().rgba()
        if akhiran and n in E.SIZES: assert im.size == E.SIZES[n], (n, im.size, E.SIZES[n])
        im.save(ART / f"{n}{akhiran}.png")
        print(n, im.size)
    for n, f in MAKHLUK.items():
        if not nama or n in nama: f(n)


if __name__ == "__main__":
    main(sys.argv[1:])
