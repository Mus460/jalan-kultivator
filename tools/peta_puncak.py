"""Seni peta Puncak Sembilan Salju: python tools/peta_puncak.py [--lihat folder] [nama ...]
Tanah, tebing, pohon, bangunan es, prajurit es, beruang, peri salju, Permaisuri Beku, Kirana, Tuan Salju."""
import math
import sys
import numpy as np
from PIL import Image
import make_chars as M
import make_env as E
from palette import ART, RAMP, _r
from make_env import C, base, facets, foliage, noise, shard, soft, sprinkle, strip, voronoi, wput

TAU = math.tau
RAMP.update({k: _r(v) for k, v in {
    "gletser": "1c3f78 2f6fae 57a3d6 86cbe9 b9ebf7 f2ffff",
    "sabak": "1f2340 333c60 4d5c82 7082a2 9db0c6 d4e2ec",
    "tundra": "243447 38525e 58787a 829f94 adc2aa dde6d0",
    "embunbeku": "34386b 5a62a0 8b94cc b0bde4 d2def5 f6fbff",
    "cemara": "0d1f33 143344 1e4c58 2f6a6c 4d8c84 7fb3a0",
    "malam": "0b1634 142650 1f3d72 2f5c96 4b84ba 86bfdf",
}.items()})
M.NAMES[:] = list(RAMP)
M.LUT = np.array([RAMP[n] for n in M.NAMES], np.uint8)
S = 64


class ganti:
    """Pinjam pembuat gambar pulau dengan palet lain."""
    def __init__(s, **k): s.k = k
    def __enter__(s):
        s.lama = {a: RAMP[a] for a in s.k}
        RAMP.update({a: RAMP[b] for a, b in s.k.items()})
    def __exit__(s, *_): RAMP.update(s.lama)


# ---------------------------------------------------------------- tanah
def t_salju():
    """Salju dengan riak angin (sastrugi)."""
    c = C(S, S)
    base(c, 41, [soft("snow", 3, 2, .3), soft("snow", 3, 4, .12), soft("snow", 3, 4, .6), RAMP["snow"][4]], [.14, .42, .78], 8, 5)
    w = np.sin((c.Y + c.X * .5) * TAU * 4 / S + np.sin(c.X * TAU / S) * 1.4 + np.sin(c.Y * TAU * 2 / S) * .6)
    n = noise(S, S, 5, 9)
    m = (w > .95) & (n > .52)
    c.px[m] = soft("snow", 3, 2, .55)
    c.px[np.roll(m, -1, 0) & ~m] = RAMP["snow"][5]
    sprinkle(c, 42, 7, lambda x, y, r: wput(c, x, y, "snow", 5))
    return c


def t_tundra():
    c = C(S, S)
    base(c, 11, [soft("tundra", 3, 2, .45), RAMP["tundra"][3], soft("tundra", 3, 4, .5)], [.28, .7], 6)
    E.blades(c, 12, 24, "tundra", 2, 5)
    n = noise(S, S, 5, 17)
    c.px[n > .87] = soft("snow", 3, 4, .5)
    c.px[(n > .84) & (n <= .87)] = soft("snow", 3, 2, .5)
    sprinkle(c, 14, 4, lambda x, y, r: [wput(c, x, y, "cloth_r", 4), wput(c, x + 1, y, "cloth_r", 3), wput(c, x, y + 1, "tundra", 1)])
    return c


def t_hutan():
    """Salju teduh, jarum cemara, jejak kecil."""
    c = C(S, S)
    base(c, 21, [soft("snow", 2, 1, .35), RAMP["snow"][2], soft("snow", 2, 3, .55), soft("snow", 3, 4, .1)], [.2, .55, .84], 6)
    def f(x, y, r):
        s = r.choice([-1, 1])
        for k in range(r.integers(2, 4)): wput(c, x + k * s, y + k // 2, "cemara", r.choice([1, 2, 3]))
    sprinkle(c, 22, 34, f)
    def g(x, y, r):
        for k in range(3): wput(c, x + k * 3, y - k * 2, "snow", 1); wput(c, x + k * 3, y - k * 2 + 1, "snow", 4)
    sprinkle(c, 24, 2, g)
    return c


def t_gletser():
    """Es tua: bidang biru, retak dalam, urat putih."""
    c = C(S, S)
    base(c, 1, [soft("gletser", 2, 3, .2), soft("gletser", 2, 3, .65), RAMP["gletser"][3], soft("gletser", 3, 4, .55)], [.2, .5, .82], 7)
    k, e, dx, dy = voronoi(9, 33, sx=.7, relax=2)
    n = noise(S, S, 4, 5)
    cr = (e < 1.2) & (n > .35)
    c.px[(np.roll(cr, 1, 0) | np.roll(cr, 1, 1)) & ~cr] = RAMP["gletser"][4]
    c.px[cr] = soft("gletser", 1, 2, .35)
    d = (c.X - c.Y) % 32
    c.px[(d < 2) & (noise(S, S, 6, 8) > .7) & ~cr] = RAMP["gletser"][4]
    c.px[noise(S, S, 5, 12) > .93] = soft("snow", 3, 4, .5)
    return c


def t_sabak():
    with ganti(stone="sabak"): c = E.g_stone()
    n = noise(S, S, 4.5, 58)
    c.px[n > .74] = soft("snow", 3, 4, .3)
    c.px[(n > .70) & (n <= .74)] = soft("snow", 2, 3, .35)
    return c


def t_embunbeku():
    """Halaman istana: rumput beku dan bunga es."""
    c = C(S, S)
    base(c, 31, [soft("embunbeku", 3, 2, .4), RAMP["embunbeku"][3], soft("embunbeku", 3, 4, .5), RAMP["embunbeku"][4]], [.2, .55, .85], 6)
    def f(x, y, r):
        for k in range(3): wput(c, x + k * 2, y, "embunbeku", 2); wput(c, x + k * 2, y - 1, "embunbeku", 5)
    sprinkle(c, 32, 18, f)
    def g(x, y, r):
        for a, b in ((0, 0), (1, 1), (-1, 1), (1, -1), (-1, -1), (2, 0), (-2, 0), (0, 2), (0, -2)): wput(c, x + a, y + b, "gletser", 5 if a == 0 or b == 0 else 3)
    sprinkle(c, 34, 4, g)
    return c


def t_dasar():
    c = C(S, S)
    base(c, 81, [RAMP["malam"][2], soft("malam", 2, 3, .5), RAMP["malam"][3]], [.3, .75], 6)
    k, e, _, _ = voronoi(10, 82)
    c.px[(e < 1.4) & (noise(S, S, 3, 83) > .5)] = soft("malam", 3, 4, .4)
    return c


def t_cair():
    c = C(S, S)
    base(c, 91, [soft("dirt", 1, 0, .4), RAMP["dirt"][1], soft("dirt", 1, 2, .4)], [.3, .8], 4)
    E.blades(c, 92, 12, "dirt", 0, 3)
    n = noise(S, S, 4, 95)
    c.px[n > .9] = soft("snow", 2, 3, .3)
    return c


def t_jembatan():
    """Balok es berjajar, embun beku di sela."""
    c = C(S, S)
    rng = np.random.default_rng(100)
    for r in range(8):
        tone = rng.uniform(-.3, .3)
        m = c.Y // 8 == r
        g = noise(S, 8, 6, 110 + r, .7)
        v = np.zeros((S, S)); v[r * 8:r * 8 + 8] = 3.4 + tone + (g - .5) * 1.2
        c.put(m, "gletser", np.clip(v, 2, 4))
        c.put(m & (c.Y % 8 == 0), "gletser", 5)
        c.put(m & (c.Y % 8 == 7), "gletser", 1)
        x = int(rng.integers(0, 64))
        c.put(m & ((c.X - x) % 32 == 0), "gletser", 2)
        c.put(m & ((c.X - c.Y - x) % 32 < 2) & (c.Y % 8 > 1) & (c.Y % 8 < 6), "gletser", 5)
    c.px[noise(S, S, 4, 119) > .9] = RAMP["snow"][4]
    return c


def ground():
    p = E.g_path()
    return strip([t_gletser(), t_tundra(), t_hutan(), t_salju(), t_sabak(), t_dasar(), p, t_dasar(), t_cair(), t_jembatan(), E.g_lava(), t_embunbeku()])


def paving():
    """Lempeng sabak yang disapu tiap pagi: salju tersisa di nat."""
    with ganti(path="sabak", grass="sabak"): c = E.paving()      # lumut pulau tidak tumbuh di sini
    c.px[:] = np.minimum(255, c.px * .86 + np.array([34, 38, 44])).astype(np.uint8)
    w = 256
    k, e, dx, dy = voronoi(350, 71, w, w, sx=.8, relax=3)
    n = noise(w, w, 9, 78)
    c.px[(e < 1.3)] = soft("sabak", 2, 1, .1)
    c.px[(e < 1.0 + (n - .66) * 10) & (n > .66)] = soft("snow", 3, 4, .35)
    c.px[n > .95] = soft("snow", 3, 4, .6)
    c.px[c.px[..., 1] >= c.px[..., 2]] = soft("sabak", 2, 3, .3)
    return c


def emblem():
    """Kepingan salju bersudut sembilan di pelataran perkemahan."""
    w, h = 176, 132
    c = C(w, h)
    x, y = c.X + .5 - w / 2, (c.Y + .5 - h / 2) * w / h
    r, a = np.hypot(x, y), np.arctan2(y, x) + math.pi / 2
    for r0, r1, rp, v in ((74, 78, "gletser", 2), (70, 72, "gletser", 4)): c.put((r >= r0) & (r < r1), rp, v)
    b = (a + math.pi / 9) % (TAU / 9) - math.pi / 9
    u, v = r * np.cos(b), np.abs(r * np.sin(b))
    m = (v < 2.4) & (u < 64)
    for at, ln in ((24, 12), (40, 14), (54, 8)): m |= (np.abs(v - (u - at)) < 2.2) & (v < ln * .7) & (u >= at)
    m |= (np.abs(u - 17) < 1.8) & (r < 20)
    c.put(m, "gletser", 4)
    c.put(m & ~np.roll(m, 1, 0), "gletser", 5)
    c.put(np.roll(m, 1, 0) & ~m, "sabak", 1)
    c.a &= noise(w, h, 1.8, 82) < .95
    return c


# ---------------------------------------------------------------- tebing
def cliff():
    with ganti(stone="gletser"): a = E.cliff()
    with ganti(stone="sabak", volcano="malam", lava="gletser"): b = E.cliff()
    c = C(128, 96)
    c.px[:], c.a[:] = b.px, True
    c.px[:32] = a.px[:32]
    rng = np.random.default_rng(3)
    for r in (0, 1):
        for y in range(8, 30):       # punggung undak menahan salju
            for x in range(128):
                if tuple(c.px[r * 32 + y, x]) == RAMP["gletser" if r == 0 else "sabak"][4] and tuple(c.px[r * 32 + y - 1, x]) == RAMP["gletser" if r == 0 else "sabak"][1]:
                    c.px[r * 32 + y, x] = RAMP["snow"][4]; c.px[r * 32 + y - 1, x] = RAMP["snow"][5]
    for r, n in ((0, 26), (1, 12)):  # untai es dari bibir
        for x in rng.choice(128, n, False):
            ln = int(rng.integers(4, 13))
            for y in range(ln):
                c.px[r * 32 + y, x] = RAMP["gletser"][5 if y < ln * .7 else 4]
                if y < ln * .5: c.px[r * 32 + y, (x + 1) % 128] = RAMP["gletser"][3]
    return c


# ---------------------------------------------------------------- tumbuhan
def salju_atas(c, tebal, seed, peluang=1.):
    """Tumpukan salju di tepi atas siluet."""
    rng = np.random.default_rng(seed)
    a = c.a.copy()
    for x in range(c.w):
        run = 0
        for y in range(c.h):
            if not a[y, x]: run = 0; continue
            run += 1
            if run == 1: t = tebal + (x * 3 // 4) % 2 + int(rng.random() < .3) if rng.random() < peluang else 0
            if run <= t: c.dot(x, y, "snow", 5 if run == 1 else 4 if run < t else 2)


def cemara(seed, w, h, tiers, muat, lean=0):
    """Cemara dengan bantal salju berat di tiap tingkat dahan."""
    rng = np.random.default_rng(seed)
    c = C(w, h)
    cx = w / 2
    E.trunk(c, w // 2, h - 12, h - 2, 5, 6, rng)
    top, bot = 3, h - 8
    for i in range(tiers, 0, -1):
        yb = top + (bot - top) * (i / tiers) ** .9
        yt = max(top, yb - (bot - top) / tiers * 1.8)
        hw = 3 + (w / 2 - 5) * (i / tiers) ** .8 + rng.uniform(-1, .8)
        mx = cx + lean * (1 - i / tiers)
        ph = rng.uniform(0, 6)
        for x in range(int(mx - hw), int(mx + hw) + 1):
            u = (x + .5 - mx) / hw
            if abs(u) >= 1: continue
            droop = 2.6 * u * u
            y1 = yb - 2 + droop + [0, 2, 1, 2, 0, 1][(x + i) % 6]
            y0 = yt + (yb - yt) * abs(u) ** .85 * .86
            cap = y0 + (y1 - y0) * (muat + .14 * math.sin(x * .9 + ph))
            for y in range(int(y0), int(y1) + 1):
                if not (1 <= y < h - 1 and 1 <= x < w - 1): continue
                if y <= cap: v, rp = 5 - (u > .15) - (y > cap - 1.5) * 1.6 - (u > .6) * .8, "snow"
                else: v, rp = 3.4 - u * 1.2 - (y - cap) / max(1, y1 - cap) * 1.6 + ((x * 2 + y) % 5 == 0) * .8, "cemara"
                c.dot(x, y, rp, np.clip(v + .3, 1, 5))
    return c.outline()


def tree_oak(): return strip([cemara(1, 48, 56, 4, .62), cemara(2, 48, 56, 5, .56, 2), cemara(3, 48, 56, 4, .68, -2)])
def tree_pine(): return strip([cemara(4, 40, 60, 6, .16), cemara(5, 40, 60, 7, .22, 1), cemara(6, 40, 60, 6, .1, -1)])
def tree_snowpine(): return strip([cemara(7, 40, 60, 5, .5), cemara(8, 40, 60, 6, .44, 2), cemara(9, 40, 60, 5, .54, -1)])


def tree_bamboo():
    """Birka beku: batang pucat, ranting menjuntai berbutir es."""
    out = []
    for i in range(3):
        rng = np.random.default_rng(170 + i)
        c = C(32, 56)
        lean = [2, -3, 1][i]
        for y in range(8, 55):
            t = (54 - y) / 46
            x = 16 + lean * t * t * 2
            w = 4 if t < .3 else 3 if t < .7 else 2
            for k in range(w): c.dot(x - w // 2 + k, y, "bone", [5, 4, 3, 2][k] if w > 2 else [5, 3][k])
            if y % 6 == (i * 2) % 6: c.dot(x - 1, y, "hair", 1); c.dot(x, y, "hair", 2)
        for k in range(17):
            t = rng.uniform(.38, 1)
            x, y, s = 16 + lean * t * t * 2, 54 - 46 * t, rng.choice([-1, 1])
            ln = rng.integers(6, 12)
            for q in range(ln):          # naik sedikit lalu menjuntai
                X, Y = x + s * q * .95, y - 2.4 * math.sin(min(1, q / 4) * 1.6) + max(0, q - 3) ** 2 * .22
                c.dot(X, Y, "bark" if q < 4 else "embunbeku", 3 if q < 4 else 4)
                if q > 2 and (q + k) % 2: c.dot(X, Y + 1, "gletser", 5 if q % 3 else 3); c.dot(X, Y + 2, "gletser", 4)
        c.a[:, :1] = c.a[:, -1:] = False
        out.append(c.outline())
    return strip(out)


def tree_dead():
    """Jarum es yang tumbuh dari tanah."""
    out = []
    for i, s in enumerate([[(13, 40, 26, 9, -4), (28, 42, 20, 8, 5), (20, 45, 41, 12, 1), (9, 45, 13, 7, -3), (31, 46, 11, 6, 2)],
                           [(27, 41, 34, 11, 4), (14, 44, 38, 11, -3), (22, 46, 18, 9, 1), (33, 46, 12, 6, 3)],
                           [(20, 41, 36, 10, -2), (11, 43, 22, 8, -5), (30, 44, 29, 10, 4), (20, 46, 16, 9, 0)]]):
        c = C(40, 48)
        for x, yb, h, w, l in s:
            o = C(40, 48)
            shard(o, x, yb, h, w, l, "gletser")
            c.blit(o.outline(), 0, 0)
        for x, r in ((8, 6), (20, 8), (32, 6)):
            m = ((c.X - x) / r) ** 2 + ((c.Y - 46.5) / 2.6) ** 2 < 1
            c.put(m & (c.Y < 47), "snow", 4 - (c.X > x + 2) - (c.Y > 45))
        out.append(c.outline())
    return strip(out)


def tree_peach():
    """Plum musim dingin: ranting hitam, bunga merah muda, salju di atasnya."""
    out = []
    for i, s in enumerate([[(24, 12, 6), (12, 19, 6), (36, 18, 6), (8, 29, 5), (40, 28, 5), (24, 24, 5)], [(17, 12, 6), (32, 14, 6), (9, 25, 5), (39, 25, 6), (24, 22, 5)],
                           [(28, 11, 6), (14, 15, 6), (38, 22, 6), (9, 27, 5), (22, 23, 6)]]):
        rng = np.random.default_rng(240 + i)
        c = C(48, 56)
        E.trunk(c, 24, 34, 54, 5, 7, rng, "hair", bend=[3, -3, 2][i])
        for x, y, r in s:
            n = 26
            for q in np.linspace(0, 1, n): c.dot(24 + (x - 24) * q + math.sin(q * 5) * 1.5, 37 + (y - 37) * q ** .8, "hair", 2 + (q < .6)); c.dot(25 + (x - 24) * q + math.sin(q * 5) * 1.5, 37 + (y - 37) * q ** .8, "hair", 1)
        foliage(c, s, "peach", rng, hi=.35)
        salju_atas(c, 1, 9 + i, .55)
        c.a[:, :1] = c.a[:, -1:] = False
        c.outline()
        for k in range(6): c.dot(24 + rng.integers(-15, 16), 54 - rng.integers(0, 4), "peach", 4)
        out.append(c)
    return strip(out)


def rock():
    out = []
    for i, g in enumerate([[(12, 11.5, 10.5, 9.3)], [(8.5, 11.5, 7.2, 9), (17, 14, 5.6, 5.6)], [(14, 11.5, 8.6, 9.3), (5.5, 14.8, 4.2, 4.4)]]):
        c = C(24, 20)
        for j, (x, y, a, b) in enumerate(g): facets(c, x, y, a, b, 7 * i + j + 3, "sabak")
        salju_atas(c, 3, i)
        out.append(c.outline())
    return strip(out)


def tuft():
    out = []
    for i in range(4):
        rng = np.random.default_rng(130 + i)
        c = C(12, 12)
        for x0 in rng.permutation([3, 4, 5, 6, 7, 8]):
            s, h, v = (x0 - 5.5) * .6 + rng.normal(0, .3), rng.integers(4, 9), rng.choice([2, 3, 4])
            for k in range(int(h)): c.dot(np.clip(x0 + s * (k / h) ** 2 * 2.4, 0, 11), 11 - k, "tundra" if k < h * .55 else "snow", v if k < h * .55 else 4 + (k > h * .8))
        if i == 3:
            for a, b in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)): c.dot(5 + a, 3 + b, "gletser", 5 if a or b else 2)
        out.append(c)
    return strip(out)


def reed():
    out = []
    for i in range(2):
        rng = np.random.default_rng(150 + i)
        c = C(12, 18)
        for x0 in (2, 4, 6, 7, 9):
            h, s = rng.integers(9, 16), (x0 - 5.5) * .4 + rng.normal(0, .3)
            for k in range(h): c.dot(np.clip(x0 + s * (k / h) ** 2 * 1.6, 0, 11), 17 - k, "sand" if k < h * .6 else "gletser", 2 + (x0 % 2) if k < h * .6 else 5)
        out.append(c)
    return strip(out)


def lantern():
    """Lentera balok es berisi nyala kecil."""
    c = C(16, 32)
    c.rect(5, 26, 6, 5, "sabak", 3); c.rect(5, 26, 6, 1, "snow", 5); c.rect(10, 27, 1, 4, "sabak", 1)
    c.rect(6, 20, 4, 6, "sabak", 2); c.rect(6, 20, 1, 6, "sabak", 4)
    c.rect(3, 19, 10, 2, "sabak", 3); c.rect(3, 19, 10, 1, "sabak", 5)
    c.rect(4, 9, 8, 10, "gletser", 3); c.rect(4, 9, 1, 10, "gletser", 5); c.rect(11, 9, 1, 10, "gletser", 2)
    d = np.hypot((c.X - 7.6) / 3.1, (c.Y - 14.5) / 4.6)
    c.put(d < 1, "fire", np.clip(5.4 - d * 2.6, 3, 5))
    for y, w in ((5, 2), (6, 6), (7, 10), (8, 12)): c.rect(8 - w // 2, y, w, 1, "snow", 5 if y < 8 else 3)
    c.dot(3, 9, "gletser", 5); c.dot(12, 9, "gletser", 4); c.dot(12, 10, "gletser", 4)
    return c.outline()


# ---------------------------------------------------------------- bangunan
def tumpuk(c, x, y, w, h=3, seed=0):
    """Gundukan salju di kaki bangunan."""
    m = ((c.X - x) / (w / 2)) ** 2 + ((c.Y - y) / h) ** 2 < 1
    c.put(m & (c.Y <= y), "snow", np.clip(4.6 - (c.X - x) / w * 2 - (c.Y > y - h * .4), 2, 5))


def kolom_es(c, x, y0, y1, w=5):
    for k in range(w): c.rect(x + k, y0, 1, y1 - y0, "gletser", [5, 4, 3, 3, 2, 1][k if w > 4 else k + (k > 1)])
    c.rect(x - 1, y0, w + 2, 2, "gletser", 5); c.rect(x - 1, y0 + 2, w + 2, 1, "gletser", 1)
    c.rect(x - 1, y1 - 3, w + 2, 3, "sabak", 3); c.rect(x - 1, y1 - 3, w + 2, 1, "snow", 5)
    for y in range(y0 + 6, y1 - 5, 7): c.dot(x + 1, y, "gletser", 5); c.dot(x + 2, y + 1, "gletser", 5)


def jendela(c, x, y, w, h):
    m = (c.X >= x) & (c.X < x + w) & (c.Y >= y + w // 2 - np.sqrt(np.maximum(0, (w / 2) ** 2 - (c.X + .5 - x - w / 2) ** 2))) & (c.Y < y + h)
    c.put(m, "malam", 2 + (c.Y - y) / h * 2.6)
    c.put(m & ((c.X - x) == w // 2), "gletser", 4)
    c.put(m & (c.Y == y + h // 2 + 1), "gletser", 4)
    c.dot(x + 1, y + h // 2 - 1, "gletser", 5)


def b_istana():
    """Istana Sembilan Salju: menara jarum es di belakang aula bertingkat."""
    c = C(192, 160)
    for x, yb, h, w, l in ((30, 112, 62, 17, -5), (162, 112, 62, 17, 5), (52, 100, 76, 18, -4), (140, 100, 76, 18, 4), (76, 80, 72, 17, -2), (116, 80, 72, 17, 2), (96, 80, 79, 20, 0)):
        o = C(192, 160)
        shard(o, x, yb, h, w, l, "gletser")
        for q in range(3): jendela(o, int(x + l * (.25 + q * .16)) - 2, int(yb - h * (.26 + q * .18)) - 4, 5, 7)
        c.blit(o.outline(), 0, 0)
    # alas bertangga
    with ganti(path="sabak"):
        E.plinth(c, 12, 138, 168, 16)
    c.rect(12, 138, 168, 2, "snow", 5)
    # sayap kiri kanan
    for x0 in (20, 132):
        c.rect(x0, 106, 40, 33, "gletser", 3); c.rect(x0, 106, 40, 33, "embunbeku", 3)
        c.put((c.X >= x0) & (c.X < x0 + 40) & (c.Y > 106) & (c.Y < 138) & ((c.X + c.Y * 2) % 23 < 2), "embunbeku", 5)
        for x in (x0 + 7, x0 + 25): jendela(c, x, 114, 9, 17)
        for x in (x0 - 1, x0 + 17, x0 + 36): kolom_es(c, x, 106, 139)
        E.under(c, x0 - 2, 105, 44, 6)
    # aula tengah
    c.rect(60, 88, 72, 51, "embunbeku", 3)
    c.put((c.X >= 60) & (c.X < 132) & (c.Y > 88) & (c.Y < 138) & ((c.X - c.Y) % 29 < 2), "embunbeku", 5)
    pintu = (np.abs(c.X - 95.5) < 13) & (c.Y > 104) & (((c.X - 95.5) / 13) ** 2 + ((c.Y - 114) / 12) ** 2 < 1) | (np.abs(c.X - 95.5) < 13) & (c.Y >= 114) & (c.Y < 139)
    c.put(pintu, "malam", 1 + (c.Y - 100) / 39 * 2.4)
    tepi = pintu & ~(np.roll(pintu, 2, 1) & np.roll(pintu, -2, 1) & np.roll(pintu, 2, 0))
    c.put(tepi, "gletser", 5)
    c.put(pintu & (np.abs(c.X - 95.5) < 1), "gletser", 4)
    for s in (-1, 1):                 # kepingan salju di daun pintu
        for a in range(6):
            for q in range(5): c.dot(95.5 + s * 6 + math.cos(a * TAU / 6) * q, 122 + math.sin(a * TAU / 6) * q, "gletser", 5)
    for x in (59, 74, 113, 127): kolom_es(c, x, 88, 139, 6)
    E.under(c, 58, 87, 76, 7)
    # lantai atas
    c.rect(70, 54, 52, 18, "embunbeku", 3)
    for x in (75, 91, 107): jendela(c, x, 57, 9, 13)
    for x in (68, 85, 101, 118): kolom_es(c, x, 54, 74, 4)
    E.under(c, 66, 53, 60, 5)
    # atap es, bersalju
    atap = []
    with ganti(roof="gletser", gold="snow"):
        for cx, y0, y1, wt, wb, lift in ((40, 88, 108, 14, 25, 5), (152, 88, 108, 14, 25, 5), (96, 70, 91, 26, 45, 6), (96, 38, 56, 10, 34, 5)):
            atap.append(E.roof(c, cx, y0, y1, wt, wb, lift, rows=3.5))
    for m in atap:                    # salju menebal di punggung atap
        ys = np.argmax(m, 0)
        for x in np.flatnonzero(m.any(0)):
            t = 4 + int(2.5 * math.sin(x * .55) + 1.5 * math.sin(x * .23))
            for y in range(ys[x], ys[x] + max(2, t)): c.dot(x, y, "snow", 5 if y < ys[x] + t - 1 else 3)
        b = m & ~np.roll(m, -1, 0)
        for x in np.flatnonzero(b.any(0)):
            y = int(np.argmax(b[:, x]))
            for q in range([5, 1, 0, 3, 0, 2, 0][x % 7]): c.dot(x, y + 1 + q, "gletser", 5 if q < 3 else 3)
    # lambang di puncak atap
    for a in range(9):
        for q in range(7): c.dot(96 + math.cos(a * TAU / 9 - 1.57) * q, 31 + math.sin(a * TAU / 9 - 1.57) * q, "snow", 5 if q else 4)
    with ganti(path="sabak"): E.stairs(c, 80, 141, 32, 6)
    for x, w in ((20, 26), (60, 18), (134, 20), (172, 24)): tumpuk(c, x, 153, w, 5)
    return c.outline()


def b_pilar_es():
    c = C(28, 64)
    kolom_es(c, 9, 8, 58, 6)
    for x, h, l in ((9, 12, -3), (15, 10, 3), (12, 16, 0)): shard(c, x, 9, h - 6 if h > 14 else h - 4, 5, l, "gletser")
    c.rect(5, 55, 18, 6, "sabak", 3); c.rect(5, 55, 18, 2, "snow", 5); c.rect(19, 57, 4, 4, "sabak", 2); c.rect(5, 60, 18, 1, "sabak", 1)
    for y in range(14, 50, 5):
        c.line(9, y + 3, 14, y, "gletser", 5); c.line(9, y + 4, 14, y + 1, "gletser", 2)
    tumpuk(c, 7, 62, 12, 3); tumpuk(c, 21, 62, 10, 2)
    return c.outline()


def b_peti_es():
    """Bongkahan bening: seseorang berdiri di dalamnya, telapak di dinding es, pita merah melayang."""
    c = C(56, 72)
    pts = [(14, 66), (6, 48), (9, 20), (18, 6), (30, 3), (42, 8), (49, 24), (50, 50), (43, 66)]
    m = c.poly(pts)
    c.put(m, "gletser", 3)
    c.put(m & (c.X < 14 - (c.Y - 20) * .02), "gletser", 4)
    c.put(m & (c.X > 42), "gletser", 2)
    c.put(m & (c.Y > 58), "gletser", 2)
    c.put(m & (((c.X + c.Y * .6) % 34) < 3), "gletser", 4)
    inti = ((c.X - 28) / 13) ** 2 + ((c.Y - 37) / 26) ** 2 < 1
    c.put(m & inti, "malam", 3)
    c.put(m & inti & (((c.X - 28) / 11) ** 2 + ((c.Y - 37) / 23) ** 2 < 1), "malam", 2)
    # Kirana
    def isi(x0, x1, y, rp, v): c.rect(x0, y, x1 - x0, 1, rp, v)
    for y in range(34, 58):
        w = 4 + (y - 34) * .22
        for x in range(int(28 - w), int(28 + w) + 1): c.dot(x, y, "white", 4 if x < 27 else 3 if x < 30 else 2)
    for y in range(20, 48): 
        w = 5 - (y > 34) * .8 + (y > 40) * .6
        for s in (-1, 1): c.dot(28 + s * w, y, "embunbeku", 5 if s < 0 else 3); c.dot(28 + s * (w - 1), y, "embunbeku", 4 if s < 0 else 2)
    for y in range(17, 38): isi(24 - (y > 19), 33 + (y > 19), y, "embunbeku", 5 if y < 20 else 3)
    for y in range(23, 31): isi(25, 32, y, "skin", 5 if y < 28 else 4)
    isi(25, 32, 22, "embunbeku", 5); isi(25, 27, 23, "embunbeku", 5); isi(30, 32, 23, "embunbeku", 4); isi(26, 31, 31, "skin", 4); isi(27, 30, 32, "skin", 3)
    for x in (26, 30): c.dot(x, 26, "blue", 2); c.dot(x, 27, "blue", 4)
    c.dot(28, 29, "cloth_r", 3)
    isi(24, 33, 42, "cloth_r", 4)
    for s in (-1, 1):                 # telapak menempel
        c.line(28 + s * 4, 36, 28 + s * 8, 33, "white", 4); c.line(28 + s * 4, 37, 28 + s * 8, 34, "white", 3)
        c.rect(28 + s * 9 - 1, 31, 2, 3, "skin", 5)
    for y in range(33, 37): isi(25, 32, y, "white", 4 if y > 33 else 5)
    for s in (-1, 1): c.rect(28 + s * 3 - (s < 0), 16, 2, 2, "cloth_r", 4); c.dot(28 + s * 2, 17, "cloth_r", 3)
    for q in range(16): c.rect(31 + q * .55, 16 - 3 * math.sin(q * .5) - q * .25, 1, 2, "cloth_r", 3); c.dot(24 - q * .4, 17 - 2 * math.sin(q * .55) - q * .3 + 1, "cloth_r", 3)
    for q in range(16): c.dot(31 + q * .55, 16 - 3 * math.sin(q * .5) - q * .25, "cloth_r", 4 if q % 3 else 5); c.dot(24 - q * .4, 17 - 2 * math.sin(q * .55) - q * .3, "cloth_r", 4)
    # rusuk dan kilap
    for a, b in ((0, 1), (1, 2), (2, 3), (3, 4), (4, 5)): c.line(*pts[a], *pts[b], "gletser", 5)
    c.line(18, 6, 15, 24, "gletser", 5); c.line(15, 24, 9, 20, "gletser", 5); c.line(15, 24, 13, 52, "gletser", 5); c.line(42, 8, 43, 28, "gletser", 4); c.line(43, 28, 49, 24, "gletser", 4); c.line(43, 28, 43, 58, "gletser", 4)
    c.line(19, 14, 17, 22, "snow", 5, 2)
    for x, h, w, l in ((8, 18, 7, -3), (48, 21, 7, 3), (15, 11, 6, -1), (42, 12, 6, 2)):
        o = C(56, 72); shard(o, x, 69, h, w, l, "gletser"); c.blit(o.outline(), 0, 0)
    for x, w in ((12, 20), (30, 26), (46, 18)): tumpuk(c, x, 70, w, 4)
    return c.outline()


def b_takhta():
    """Takhta puncak: kipas sembilan jarum es, dudukan sabak, permadani beku."""
    c = C(112, 104)
    for k in (0, 8, 1, 7, 2, 6, 3, 5, 4):
        a = (k - 4) / 4
        o = C(112, 104)
        shard(o, 56 + a * 30, 78, 72 - abs(a) * 34, 13, a * 17, "gletser")
        c.blit(o.outline(), 0, 0)
    with ganti(path="sabak"):
        E.plinth(c, 14, 84, 84, 14); E.stairs(c, 44, 88, 24, 5)
    c.rect(14, 84, 84, 2, "snow", 5)
    c.rect(38, 34, 36, 52, "embunbeku", 3); c.rect(38, 34, 3, 52, "embunbeku", 5); c.rect(71, 34, 3, 52, "embunbeku", 2)
    c.rect(43, 40, 26, 30, "malam", 2); c.put((c.X >= 43) & (c.X < 69) & (c.Y >= 40) & (c.Y < 70) & ((c.X + c.Y) % 6 == 0), "malam", 3)
    for a in range(9):
        for q in range(9): c.dot(55.5 + math.cos(a * TAU / 9 - 1.57) * q, 53 + math.sin(a * TAU / 9 - 1.57) * q, "gletser", 5 if q > 2 else 4)
    c.rect(41, 70, 30, 7, "gletser", 4); c.rect(41, 70, 30, 2, "snow", 5); c.rect(41, 77, 30, 8, "gletser", 2)
    for x in (34, 71):
        c.rect(x, 62, 7, 24, "gletser", 3); c.rect(x, 62, 2, 24, "gletser", 5); c.rect(x + 6, 62, 1, 24, "gletser", 1); c.rect(x - 1, 60, 9, 3, "snow", 5)
        shard(c, x + 3, 60, 12, 5, (-2 if x < 50 else 2), "gletser")
    for x in range(36, 77, 4): shard(c, x, 35, 7 + (x * 7) % 5, 4, (x - 56) * .08, "gletser")
    for x, w in ((18, 24), (94, 24)): tumpuk(c, x, 98, w, 6)
    return c.outline()


def b_tenda_kulit():
    """Tenda ekspedisi: kulit tebal, ambang hangat, salju di punggungnya."""
    c = C(72, 56)
    m = c.poly([(5, 51), (31, 9), (41, 9), (67, 51)])
    u = (c.X - 36) / 31
    c.put(m, "brown", np.clip(4 - (u + .8) * 1.4 + ((c.X + c.Y // 2) % 9 == 0) * -.8, 1, 4))
    for y in (24, 38): c.put(m & (c.Y == y), "bone", 3); c.put(m & (c.Y == y + 1), "brown", 1)
    pintu = c.poly([(27, 51), (35, 24), (38, 24), (46, 51)])
    c.put(pintu, "fire", np.clip(1.4 + (c.Y - 26) / 25 * 2.6, 1, 4))
    c.put(pintu & (c.Y > 45), "brown", 2)
    c.line(27, 51, 35, 24, "bone", 4, 2); c.line(45, 51, 37, 24, "bone", 2, 2)
    lipat = c.poly([(46, 51), (38, 25), (52, 46), (50, 51)]); c.put(lipat, "brown", 3)
    for x, y in ((30, 10), (41, 10)): c.line(x, y, x + (4 if x < 35 else -4), 1, "wood", 4, 2)
    for x in range(8, 65):            # salju
        ys = np.flatnonzero(m[:, x])
        t = 3 + int(2 * math.sin(x * .5)) + (28 < x < 44) * 3
        for y in range(ys[0], min(ys[0] + t + 1, 52)): c.dot(x, y, "snow", 5 - (y == ys[0] + t) * 2 - (x > 42))
    for x, w in ((8, 14), (62, 16), (21, 10)): tumpuk(c, x, 53, w, 4)
    return c.outline()


def b_unggun():
    c = C(32, 36)
    for x, y in ((5, 30), (10, 32), (16, 33), (22, 32), (27, 30)):
        facets(c, x, y, 3.6, 3.2, x, "sabak", n=7)
    c.line(8, 30, 22, 25, "wood", 3, 3); c.line(23, 30, 10, 25, "wood", 4, 3)
    d = np.hypot((c.X - 15.5) / 8, (c.Y - 24) / 6) 
    for cx, h, w, k in ((11, 13, 3.4, 1), (20, 12, 3.2, 2), (15.5, 22, 5, 3)):
        for y in range(int(28 - h), 29):
            t = (28 - y) / h
            hw = w * (1 - t) ** .7 * (1 + .25 * math.sin(t * 9 + k))
            for x in range(int(cx - hw), int(cx + hw) + 1):
                q = abs(x + .5 - cx) / max(.5, hw)
                c.dot(x + math.sin(t * 5 + k) * 1.2, y, "fire", 5 - q * 1.8 - t * 1.6)
    return c.outline()


def b_patung_es():
    """Prajurit yang membeku saat menari."""
    c = C(32, 48)
    c.rect(5, 40, 22, 6, "sabak", 3); c.rect(5, 40, 22, 2, "snow", 5); c.rect(22, 42, 5, 4, "sabak", 2)
    G = "gletser"
    def kap(x0, y0, x1, y1, r):
        t = np.clip(((c.X - x0) * (x1 - x0) + (c.Y - y0) * (y1 - y0)) / max(1, (x1 - x0) ** 2 + (y1 - y0) ** 2), 0, 1)
        dx, dy = c.X - x0 - (x1 - x0) * t, c.Y - y0 - (y1 - y0) * t
        c.put(np.hypot(dx, dy) < r + .3, G, np.clip(3.4 - dx / r * 1.3 - dy / r * .5, 1, 5))
    kap(14, 32, 12, 39, 2); kap(17, 31, 23, 34, 2); kap(23, 34, 24, 38, 1.6)
    c.put(c.poly([(10, 34), (12, 20), (20, 20), (23, 33)]), G, np.clip(4.4 - (c.X - 11) / 4, 1, 4))
    kap(12, 20, 5, 13, 1.7); kap(5, 13, 8, 6, 1.5); kap(20, 20, 27, 23, 1.7); kap(27, 23, 29, 17, 1.4)
    e = ((c.X - 16) / 4.4) ** 2 + ((c.Y - 13) / 4.6) ** 2 < 1
    c.put(e, G, np.clip(4.2 - (c.X - 13) / 3, 2, 5)); c.rect(12, 9, 9, 2, G, 5); shard(c, 16, 10, 8, 3, 2, G)
    c.dot(14, 13, G, 0); c.dot(18, 13, G, 0); c.rect(14, 15, 4, 1, G, 1)
    salju_atas(c, 2, 4, .8)
    return c.outline()


def b_kapal_beku():
    """Kapal undangan yang terlambat tiga ratus tahun, separuh ditelan gletser."""
    c = C(144, 104)
    # tiang miring dan layar beku
    c.line(66, 74, 78, 6, "wood", 3, 4); c.line(66, 74, 78, 6, "wood", 4, 1)
    layar = c.poly([(54, 22), (99, 14), (95, 44), (84, 52), (77, 47), (68, 58), (58, 50)])
    c.put(layar, "cloth_r", np.clip(3.6 - (c.X - 54) / 24 + ((c.X + c.Y // 3) % 11 < 2) * -.9, 1, 4))
    for y in (24, 34, 44): c.put(layar & (np.abs(c.Y + (c.X - 76) * .17 - y) < .6), "wood", 2)
    c.put(layar & (noise(144, 104, 3, 5) > .9), "malam", 1)
    # lambung
    hull = c.poly([(10, 58), (22, 62), (112, 58), (136, 42), (128, 72), (114, 92), (30, 94), (16, 80)])
    c.put(hull, "wood", np.clip(3.7 - (c.Y - 60) / 18, 1, 4))
    for y in (68, 75, 82, 89): c.put(hull & (np.abs(c.Y - y + (c.X - 70) ** 2 * .0012) < .6), "wood", 1)
    c.put(hull & (c.X % 17 == 0) & (c.Y > 64), "wood", 2)
    atas = hull & ~np.roll(hull, 2, 0)
    c.put(atas, "gold", 3); c.put(hull & ~np.roll(hull, 1, 0), "gold", 4)
    for x in (44, 62, 80, 98):
        e = np.hypot(c.X - x, c.Y - 72) < 3.4
        c.put(e, "gold", 2); c.put(np.hypot(c.X - x, c.Y - 72) < 2.4, "malam", 2)
    # rumah geladak kecil dengan gong
    c.rect(28, 42, 26, 20, "redwood", 2); c.rect(28, 42, 2, 20, "redwood", 4); c.rect(33, 47, 6, 9, "malam", 1); c.rect(43, 47, 6, 9, "malam", 1)
    with ganti(roof="roof"): m = E.roof(c, 41, 31, 43, 8, 19, 3, rows=3)
    # kepala naga haluan
    c.line(130, 48, 138, 32, "gold", 3, 4); c.rect(134, 26, 8, 6, "gold", 4); c.dot(139, 28, "cloth_r", 4); c.rect(133, 24, 2, 3, "gold", 5)
    salju_atas(c, 3, 7, .85)
    # es yang menelannya
    for x, h, w, l in ((8, 40, 14, -3), (24, 27, 13, 3), (40, 22, 14, -4), (58, 18, 14, 2), (76, 26, 13, -2), (92, 18, 14, 4), (108, 33, 15, 5), (124, 25, 13, 6), (137, 16, 9, 2)):
        o = C(144, 104); shard(o, x, 99, h, w, l, "gletser"); c.blit(o.outline(), 0, 0)
    for x, w in ((14, 26), (42, 34), (74, 36), (108, 34), (130, 24)): tumpuk(c, x, 101, w, 5)
    return c.outline()


ENV = {"ground": (ground, 768, 64), "paving": (paving, 256, 256), "emblem": (emblem, 176, 132), "cliff": (cliff, 128, 96), "tree_oak": (tree_oak, 144, 56), "tree_pine": (tree_pine, 120, 60),
       "tree_snowpine": (tree_snowpine, 120, 60), "tree_bamboo": (tree_bamboo, 96, 56), "tree_dead": (tree_dead, 120, 48), "tree_peach": (tree_peach, 144, 56), "rock": (rock, 72, 20),
       "tuft": (tuft, 48, 12), "reed": (reed, 24, 18), "lantern": (lantern, 16, 32)}
BANGUNAN = {f.__name__: f for f in (b_istana, b_pilar_es, b_peti_es, b_takhta, b_tenda_kulit, b_unggun, b_patung_es, b_kapal_beku)}


# ================================================================ tokoh dan makhluk (kanvas make_chars: bayangan dan garis tepi otomatis)
HELM = {
    "front": ["....X.......", "...XxX......", "....kX......", "...kKKk.....", "..kKjjKKk...", ".kKjjKKKKk..", ".kKjKKKKKk..", ".gGGGGGGgg..", ".kaaaaaaak..", ".kaEeaEeak..", ".kKaaaaaKk..", "..kKkakKk...", "...kKKKk....", "............"],
    "back": ["....X.......", "...XxX......", "....kX......", "...kKKk.....", "..kKjjKKk...", ".kKjjKKKKk..", ".kKjKKKKKk..", ".gGGGGGGgg..", ".kKKKKKKKk..", ".kKKkKKkKk..", ".kKKKKKKkk..", "..kKKKKkk...", "...kKkKk....", "............"],
    "side": [".XX.........", "XxXX........", ".X.kX.......", "...kKKk.....", "..kKjjKKk...", ".kKjjKKKKk..", ".kKjKKKKKk..", ".gGGGGGGGgg.", ".kKKKaaaaa..", ".kKKKaaaEe..", ".kKKKKaaaa..", "..kKKKkKk...", "...kKKk.....", "............"],
}
HELM = {k: [("." + b)[:12] if k != "side" else b for b in v] for k, v in HELM.items()}


def prajurit(c, f, d):
    """Zirah es kosong: tidak ada siapa pun di balik topengnya."""
    st = dict(robe="ice", trim="blue", sash="blue", hair="malam", hat="metal", rib="cloth_r", head=HELM, eye=("ice", 5), steel="ice", dao=True, sheath=False, longhair=False, boot="blue")
    M.human(c, d, f, st)
    kulit = c.r == M.NAMES.index("skin")
    c.r[kulit] = M.NAMES.index("malam"); c.i[kulit] = 2
    if f == 6: return
    y = 14 + ((0, -1, 0, -1)[f] if f < 4 else 0)
    x = 12 if d < 2 else {4: 11, 5: 9.5, 7: 14}.get(f, 12)
    for s in ((-1, 1) if d < 2 else (0,)):       # pelindung bahu berjarum es
        X = x + s * 5
        c.ell(X, y + 2.2, 2.7, 2.1, "metal", top=5)
        c.poly([(X - 1.6, y + 1), (X + s * 1.6, y - 3.4), (X + 1.4, y + 1)], "ice", idx=4 if s <= 0 else 3)
    if d != 1:                                    # retak di dada
        c.px([(x, y + 3), (x + 1, y + 4), (x, y + 5)], "blue", 2)
    for k in range(3): c.px([(x - 4 + k * 4 + (f + k) % 2, 28)], "ice", 5)


def s_prajurit(): M.sheet("prajurit_es", 24, 32, 8, prajurit, 3)


def beruang(c, f):
    """Beruang gletser: punggung menggunung berkerak es, moncong pendek, cakar biru."""
    ph = f / 4 * TAU
    dy = -(f % 2) * .9 if f < 4 else (2 if f == 4 else -1)
    dx = 0 if f < 4 else (-3 if f == 4 else 1.4)
    F = "bone"

    def kaki(x, fase, far):
        if f < 4: fx, up = x + 3.4 * math.cos(ph + fase), max(0, -math.sin(ph + fase)) * 2.8
        elif f == 4: fx, up = x + 1.5, 0
        else: fx, up = x + (5 if x > 22 else -5), (3 if x > 22 else 0)
        c.tube([(x, 22 + dy), (fx, 30.6 - up)], [4.4, 2.9], F, dim=far)
        c.tube([(fx - .4, 32.2 - up), (fx + 2, 32.6 - up)], [2.2, 1.7], F, dim=far, line=0)
        for k in range(3): c.px([(fx + 1.4 + k * 1.2, 33.4 - up)], "blue", 2 + far)
    kaki(31 + dx, math.pi, 1)
    kaki(12 + dx, 0, 1)
    c.ell(5.4 + dx, 19 + dy, 2.2, 2, F, dim=1)
    c.tube([(12 + dx, 19 + dy), (21 + dx, 17 + dy), (30 + dx, 16.4 + dy)], [8.4, 8.8, 9.4], F, top=4)
    c.tube([(13 + dx, 26 + dy), (29 + dx, 25.4 + dy)], 1.3, "white", line=0, dim=1)
    for k, (x, y) in enumerate(((9, 20), (14, 22), (19, 19), (24, 22), (17, 25), (12, 16))): c.px([(x + dx, y + dy), (x + 1 + dx, y + 1 + dy)], F, 2)
    # kerak es di punggung
    for x, h, w, l in ((9, 5, 2.6, -2), (14, 8, 3, -1.6), (19.5, 10, 3.2, -1), (25, 9, 3, -.4), (30, 6, 2.6, .6)):
        y = 12.6 + abs(x - 21) * .22 + dy
        c.poly([(x - w + dx, y), (x + l + dx, y - h), (x + dx, y + 1)], "ice", idx=4, line=1)
        c.poly([(x + dx, y + 1), (x + l + dx, y - h), (x + w + dx, y)], "ice", idx=2, line=0)
    kaki(28 + dx, 0, 0)
    kaki(9.6 + dx, math.pi, 0)
    # kepala
    X, Y = 37.5 + dx + (1 if f == 5 else 0), 17 + dy + (4 if f == 4 else (-2 if f == 5 else 0))
    c.tube([(30 + dx, 16 + dy), (X - 1, Y)], [7.6, 5.6], F, top=4, line=1)
    c.ell(X - 3.4, Y - 5.4, 1.9, 1.9, F, dim=1); c.ell(X - .6, Y - 5.4, 1.9, 1.9, F)
    c.px([(X - 1, Y - 6)], "cloth_r", 2)
    c.ell(X, Y, 5.4, 4.9, F, top=4)
    if f == 5:                                    # mengaum
        c.tube([(X + 2.6, Y + 3.6), (X + 6, Y + 4.8)], [1.9, 1.3], F, dim=1)
        c.poly([(X + 2.6, Y + 1.2), (X + 7.4, Y + 1), (X + 6.4, Y + 4.4), (X + 2.8, Y + 3.8)], "cloth_r", idx=1, line=0)
        c.px([(X + 4, Y + 2), (X + 6, Y + 2), (X + 5.4, Y + 3.4)], "white", 5)
        c.tube([(X + 2.4, Y - .6), (X + 6.4, Y - .6)], [2.5, 1.7], "white", line=0, top=4)
    else:
        c.tube([(X + 2.4, Y + 1.2), (X + 6, Y + 1.8)], [2.8, 1.9], "white", line=0, top=4)
        c.seg((X + 3, Y + 3.4), (X + 6.6, Y + 3), F, 1)
    n = Y - 1 if f == 5 else Y + .8
    c.px([(X + 6.4, n), (X + 7.2, n), (X + 6.4, n + 1)], "black", 1)
    c.px([(X + 2, Y - 1.8)], "black", 0); c.px([(X + 1, Y - 2.8), (X + 2, Y - 2.8)], F, 1)
    c.seg((X - 2, Y - 2.4), (X + .4, Y + 1.6), "ice", 3)      # bekas luka beku di pipi


def s_beruang(): M.sheet("beruang", 48, 36, 6, beruang)


def peri(c, f):
    """Peri salju: tubuh lonceng es, sayap keping, wajah bulat tak berkedip."""
    p = f % 4
    hop = (0, -1, 0, 1)[p] if f < 4 else (1 if f == 4 else -1)
    dx = {4: -1, 5: 2}.get(f, 0)
    x, y = 12 + dx, 14 + hop
    buka = (1., .55, .2, .6)[p] if f < 4 else (1.25 if f == 4 else .35)
    for s in (-1, 1):                             # sayap keping salju
        for a, ln in ((-.95, 10), (-.25, 9), (.5, 7)):
            q = a * buka - .1
            ex, ey = x + s * math.cos(q) * ln, y + 2 + math.sin(q) * ln
            mx, my = x + s * math.cos(q) * ln * .55, y + 2 + math.sin(q) * ln * .55
            nx, ny = -math.sin(q) * 1.9, math.cos(q) * 1.9
            c.poly([(x, y + 2), (mx + s * nx, my - abs(ny)), (ex, ey), (mx - s * nx, my + abs(ny))], "ice", idx=4 if s < 0 else 3, line=1)
            c.seg((x + s, y + 2), (ex, ey), "ice", 5)
    ay = math.sin(p * TAU / 4) * 1.2
    c.poly([(x - 2.4, y + 2), (x + 2.4, y + 2), (x + 4.8, y + 10), (x + 2, y + 9), (x + .6 + ay, y + 15), (x - 1.6, y + 9.4), (x - 4.6, y + 10)], "white", top=5)
    c.px([(x - 3, y + 9), (x, y + 10), (x + 3, y + 9), (x + ay, y + 13)], "ice", 3)
    c.px([(x - 1, y + 4), (x, y + 5), (x + 1, y + 4)], "ice", 2)
    for s in (-1, 1):
        hx, hy = (x + s * 4.4, y + 6 - (p % 2)) if f < 4 else (x + s * 4, y - 4) if f == 4 else (x + 6.4, y + 3 + s * 1.4)
        c.tube([(x + s * 1.8, y + 3.4), (hx, hy)], [1, .8], "ice", line=1)
    if f == 4:                                    # serpih yang dikumpulkan
        c.ell(x, y - 11.4, 2, 2, "ice", top=5); c.px([(x, y - 14), (x, y - 9), (x - 3, y - 11.4), (x + 2.6, y - 11.4)], "ice", 5, glow=True)
    c.ell(x, y - 2.4, 4.3, 4.1, "snow", top=5, dim=-1)
    for k in range(5):                            # mahkota jarum
        a = -math.pi / 2 + (k - 2) * .52
        c.poly([(x + math.cos(a - .2) * 3.7, y - 2.4 + math.sin(a - .2) * 3.7), (x + math.cos(a) * (6.6 + (k == 2) * 1.6), y - 2.4 + math.sin(a) * (6.6 + (k == 2) * 1.6)), (x + math.cos(a + .2) * 3.7, y - 2.4 + math.sin(a + .2) * 3.7)], "ice", idx=4 - (k > 2), line=1)
    for e in (-1.6, 1.8): c.px([(x + e, y - 2.6), (x + e, y - 1.6)], "malam", 0 if f < 4 else 1); c.px([(x + e, y - 2.6)], "ice", 1)
    c.px([(x, y + .2)] if f < 5 else [(x, y), (x, y + 1)], "malam", 1)
    c.px([(x - 3, y - .4), (x + 3, y - .4)], "peach", 3)
    for k in range(3):
        e = (p / 4 + k / 3) % 1
        c.px([(5 + k * 7 + math.sin(e * 6 + k), 22 + e * 9)], "ice", 5 - int(e * 2), glow=True)


def s_peri(): M.sheet("peri_salju", 24, 32, 6, peri)


def permaisuri(c, f, r):
    """Permaisuri Beku 56x64. Kolom: 0-3 melayang, 4 ancang (tongkat naik), 5 lepas (tongkat menusuk), 6 merapal (tangan terentang), 7 berlutut.
    Baris 0 = topeng utuh; baris 1 = topeng pecah, rambut lepas, matanya menyala."""
    hop = (0, -1, -1, 0)[f] if f < 4 else {4: 1, 5: 0, 6: -2, 7: 7}[f]
    lag = (1, 0, -1, 0)[f % 4] if f < 4 else 0
    x, y = 27 + {4: -1, 5: 2}.get(f, 0), 25 + hop
    dasar = 59
    # jubah ekor: jarum es di belakang bahu
    for k in (0, 6, 1, 5, 2, 4, 3):
        a = -math.pi / 2 + (k - 3) * .36
        ln = (20 - abs(k - 3) * 2.2) * (1.12 if f == 6 else .62 if f == 7 else 1)
        bx, by = x + math.cos(a) * 5, y + 3 + math.sin(a) * 4
        ex, ey = bx + math.cos(a) * ln, by + math.sin(a) * ln
        nx, ny = -math.sin(a) * 2.5, math.cos(a) * 2.5
        c.poly([(bx - nx, by - ny), (ex, ey), (bx, by)], "ice", idx=4 if k < 4 else 3, line=1)
        c.poly([(bx, by), (ex, ey), (bx + nx, by + ny)], "ice", idx=2 if k < 4 else 1, line=0)
    # rambut belakang
    w = 2.4 if r else 0
    c.poly([(x - 6, y - 8), (x + 6, y - 8), (x + 7 + w, y + 6), (x + 5 + w + lag, y + 17 + w), (x + 1, y + 12), (x - 4 + lag, y + 18 + w), (x - 8 - w, y + 5)], "hair", top=4)
    for k in (-5, -2, 3, 6): c.seg((x + k, y - 2), (x + k + lag, y + 13), "hair", 4 if k < 0 else 3)
    # gaun
    lebar = 15 if f == 7 else 12
    c.poly([(x - 4, y + 8), (x + 4, y + 8), (x + 7, y + 17), (x + lebar + lag, dasar - 1), (x + 7 + lag, dasar + 1), (x + 3, dasar - 1), (x - 1 + lag, dasar + 1), (x - 6, dasar - 1), (x - lebar + 3 + lag, dasar + 1), (x - lebar - 1 + lag, dasar - 2), (x - 7, y + 17)], "blue", top=5)
    c.poly([(x - 2.4, y + 10), (x + 2.4, y + 10), (x + 4.4 + lag, dasar - 1), (x - 4.4 + lag, dasar - 1)], "white", line=1)
    for k in range(3): c.px([(x - 1 + lag * k * .3, y + 14 + k * 6), (x, y + 13 + k * 6), (x + 1, y + 14 + k * 6), (x, y + 15 + k * 6)], "ice", 3)
    for k in (-9, -6, 6, 9): c.seg((x + k * .5, y + 16), (x + k + lag, dasar - 2), "blue", 2 if k < 0 else 1)
    c.seg((x - lebar + 1 + lag, dasar - 2), (x - 5, dasar - 2), "ice", 5); c.seg((x + 5, dasar - 2), (x + lebar - 1 + lag, dasar - 2), "ice", 4)
    for k in range(-3, 4): c.poly([(x + k * 3.6 - 1.4 + lag, dasar), (x + k * 3.6 + lag, dasar + 3.4), (x + k * 3.6 + 1.4 + lag, dasar)], "ice", idx=4 if k < 1 else 3, line=0)
    # badan
    c.poly([(x - 5.4, y + 1), (x + 5.4, y + 1), (x + 3.8, y + 9), (x - 3.8, y + 9)], "blue", top=5, line=1)
    c.poly([(x - 2.4, y + 1), (x + 2.4, y + 1), (x, y + 6)], "skin", idx=5, line=0)
    c.poly([(x - 4, y + 8), (x + 4, y + 8), (x + 4, y + 10.4), (x - 4, y + 10.4)], "cloth_r", top=4, line=0)      # pita merah, sama dengan milik adiknya
    c.seg((x + 2, y + 10), (x + 4 + lag, y + 20), "cloth_r", 4); c.seg((x + 3, y + 10), (x + 6 + lag, y + 17), "cloth_r", 3)
    for s in (-1, 1): c.ell(x + s * 5.6, y + 2, 3.2, 2.4, "ice"); c.poly([(x + s * 5, y + 1), (x + s * 10, y - 3), (x + s * 7.4, y + 3)], "ice", idx=4 if s < 0 else 3)

    def tongkat(ax, ay, bx, by):
        c.tube([(ax, ay), (bx, by)], 1.1, "metal", line=1)
        n = math.hypot(bx - ax, by - ay); ux, uy = (bx - ax) / n, (by - ay) / n
        for a, ln in ((0, 9), (.8, 6), (-.8, 6)):
            vx, vy = ux * math.cos(a) - uy * math.sin(a), ux * math.sin(a) + uy * math.cos(a)
            c.poly([(bx - vy * 1.7, by + vx * 1.7), (bx + vx * ln, by + vy * ln), (bx + vy * 1.7, by - vx * 1.7)], "ice", idx=5 if a <= 0 else 3, line=1)
        c.ell(bx, by, 1.9, 1.9, "cloth_r", line=1)
    def lengan(s, hx, hy):
        c.tube([(x + s * 5, y + 3), ((x + s * 5 + hx) / 2 + s * .8, (y + 3 + hy) / 2 + 1), (hx, hy)], [2, 2.4, 3.2], "blue", top=5)
        c.ell(hx + s * .6, hy, 1.4, 1.4, "skin", line=1)
        c.px([(hx - s * 1.6, hy + 2.4), (hx - s * .6, hy + 2.8)], "ice", 5)
    if f < 4:
        lengan(-1, x - 8.4, y + 11 + lag * .4); tongkat(x + 10, y + 26, x + 12, y - 5); lengan(1, x + 10, y + 10)
    elif f == 4:
        lengan(-1, x - 9, y + 6); tongkat(x + 7, y + 6, x + 14, y - 15); lengan(1, x + 9.4, y - 2)
    elif f == 5:
        lengan(-1, x - 9.6, y + 5); tongkat(x + 5, y + 8, x + 18, y + 5); lengan(1, x + 9.4, y + 6.6)
    elif f == 6:
        lengan(-1, x - 13, y - 3); tongkat(x + 13, y + 8, x + 15, y - 14); lengan(1, x + 13.4, y - 3)
    else:
        tongkat(x + 9, y + 26, x + 11, y - 6); lengan(1, x + 10, y + 6); lengan(-1, x - 5, y + 13)
    # kepala
    h = y - 5 + (1 if f == 7 else 0)
    c.ell(x, h, 5.6, 5.9, "hair")
    c.ell(x + .4, h + 1.4, 4.4, 4.6, "skin", top=5, line=1, dim=-1)
    c.poly([(x - 5.4, h - 1), (x - 4, h - 5), (x + 1, h - 5.4), (x - 1.4, h - 1.6), (x - 4, h + 1)], "hair", idx=3, line=0)
    c.poly([(x + 1, h - 5.4), (x + 4.4, h - 4.6), (x + 5.4, h), (x + 3.4, h - 1.6)], "hair", idx=2, line=0)
    for s in (-1, 1): c.tube([(x + s * 5, h), (x + s * 5.8, h + 9 + (r * 2))], [1.4, .7], "hair", line=1)
    topeng = [(x - 4, h - .6), (x + 4.8, h - .6), (x + 4.4, h + 3), (x + 1.4, h + 2.2), (x + .4, h + 3.4), (x - .8, h + 2.2), (x - 3.4, h + 3)]
    if r:
        topeng = [(x - 4, h - .6), (x + .4, h - .8), (x - .4, h + .8), (x + .6, h + 2), (x - .8, h + 2.4), (x - 3.4, h + 3)]
    c.poly(topeng, "ice", idx=4, line=0)
    c.seg((x - 3.4, h - .6), ((x + 4.2) if not r else x, h - .6), "ice", 5)
    ec = ("bolt", 5) if r else ("malam", 0)
    c.px([(x - 2, h + 1), (x - 1, h + 1)], *(("malam", 0)))
    c.px([(x + 2, h + 1), (x + 3, h + 1)], *(("malam", 0) if not r else ("blue", 1)))
    if r:
        c.px([(x - 1, h + 1)], *ec); c.px([(x + 3, h + 1)], "ice", 5)
        c.px([(x + 3, h + 2.4), (x + 3, h + 3.4)], "ice", 4)      # air mata yang tidak sempat membeku
    c.px([(x, h + 4.4), (x + 1, h + 4.4)], "cloth_r", 3 if f not in (5, 6) else 1)
    # mahkota sembilan ujung, tiga patah di fase kedua
    for k in (0, 8, 1, 7, 2, 6, 3, 5, 4):
        a = -math.pi / 2 + (k - 4) * .23
        ln = 9.4 - abs(k - 4) * 1.05
        if r and k in (5, 6, 8): ln = 2.4
        bx, by = x + math.cos(a) * 5.2, h - .4 + math.sin(a) * 5.4
        c.poly([(bx - 1.2, by + .6), (bx + math.cos(a) * ln, by + math.sin(a) * ln), (bx + 1.2, by + .6)], "ice", idx=5 if k < 4 else 4 if k == 4 else 3, line=1)
    c.tube([(x - 5, h - 3), (x, h - 5), (x + 5, h - 3)], .9, "metal", line=0)
    c.px([(x, h - 5.4), (x, h - 4.4)], "cloth_r", 4)
    for k in range(4):                            # serpih melayang
        e = (f / 4 + k / 4) % 1
        c.px([(6 + k * 14 + math.sin(e * 6.3 + k) * 2, 56 - e * 30)], "ice", 5 - int(e * 3), glow=True)


def s_permaisuri(): M.sheet("permaisuri", 56, 64, 8, permaisuri, 2)


def npc_kirana(c, f):
    """Kirana: gaun putih, mantel es, rambut perak panjang, pita merah."""
    st = dict(robe="white", trim="ice", sash="cloth_r", hair="embunbeku", rib="cloth_r", boot="blue", eye=("blue", 3))
    y = 14 + f
    c.poly([(7, y - 7), (17, y - 7), (18.6, y + 6), (17 + f * .6, y + 13), (14, y + 9), (10, y + 9), (6.6 - f * .6, y + 13), (5.4, y + 6)], "embunbeku", top=4)
    x, y = M.npc_base(c, f, st)
    for s in (-1, 1):
        M.arm(c, (x + s * 4.6, y + 2), (x + s * 2.6, y + 7.4), st, wide=2.3)
    c.ell(x, y + 8.6, 2, 1.5, "skin", line=1, top=5)
    c.px([(x, y + 7)], "gold", 5)                 # kancing yang ia pegang
    c.stamp(x - 6, y - 12, ["..XX....XX..", ".XxXbccbXxX.", "..XcdddcbX..", "..cdddddcb..", ".cdddcddccb.", ".cddcddcdcb.", ".cdcsscsscb.", ".cdsssssrcb.",
                            ".cdEssssEcb.", ".cdesssserb.", ".cbsssssrcb.", ".cbqsmmsrcb.", ".cb.qrrq.cb.", ".c........b."], M.human_key(st))
    c.px([(x - 3, y - 2), (x + 3, y - 2)], "peach", 4)
    for s in (-1, 1):                             # ujung pita
        c.seg((x + s * 5, y - 10), (x + s * 7, y - 5 + f), "cloth_r", 4 if s < 0 else 3)
        c.seg((x + s * 5.4, y - 1), (x + s * 5.8, y + 9 + f), "embunbeku", 4 if s < 0 else 3)
    c.px([(4, 26 - f * 2), (20, 23 + f * 2)], "ice", 5, glow=True)


def s_kirana(): M.sheet("npc_kirana", 24, 32, 2, npc_kirana)


def npc_tuan_salju(c, f):
    """Tuan Salju: tiga bola, topi pelayan, dasi, hidung batu biru, kain lap di lengan."""
    c.ell(12, 25, 7.2, 5.8, "snow", top=5)
    c.ell(12, 17 + f * .5, 5.4, 4.6, "snow", top=5)
    y = 10 + f
    c.tube([(7.4, 17 + f), (3.6, 19.4 + f), (2.8, 17 + f)], [.8, .7, .5], "wood")
    c.tube([(16.6, 17 + f), (19.6, 19 + f), (21, 16.4 + f)], [.8, .7, .5], "wood")
    c.poly([(17.4, 18 + f), (20.4, 18 + f), (20.8, 24 + f), (17.6, 24 + f)], "cloth_r", idx=4, line=1)            # lap
    c.seg((17.6, 23 + f), (20.6, 23 + f), "white", 5); c.seg((19, 18 + f), (19, 23 + f), "cloth_r", 3)
    c.ell(12, y, 4.6, 4.3, "snow", top=5)
    c.poly([(9, y + 4), (12, y + 5.2), (9, y + 7)], "black", idx=3); c.poly([(15, y + 4), (12, y + 5.2), (15, y + 7)], "black", idx=2)
    c.px([(12, y + 5)], "cloth_r", 4)
    for k in (0, 4): c.px([(11.6, 21 + k)], "black", 2)
    c.px([(10, y - 1), (14, y - 1)], "black", 0); c.px([(10, y - 2)], "black", 2)
    c.seg((9, y - 2.6), (10.4, y - 3), "black", 2); c.seg((14, y - 3), (15.4, y - 2.6), "black", 2)
    c.poly([(12, y), (16.6, y + .9), (12, y + 1.9)], "blue", idx=4)                                              # hidung batu biru
    c.px([(9.6, y + 2.4), (10.6, y + 3), (11.6, y + 3)], "black", 2)
    c.poly([(7, y - 3), (17, y - 3), (17, y - 4.6), (7, y - 4.6)], "black", idx=2)                               # topi
    c.poly([(8.6, y - 4), (15.4, y - 4), (15, y - 9.4), (9, y - 9.4)], "black", top=4)
    c.poly([(8.6, y - 4), (15.4, y - 4), (15.4, y - 5.6), (8.7, y - 5.6)], "cloth_r", idx=3, line=0)
    c.px([(9, y - 9.4), (11, y - 10), (13, y - 9.4)], "snow", 5)


def s_tuan(): M.sheet("npc_tuan_salju", 24, 32, 2, npc_tuan_salju)


def ikon_lembar(c, f=0):
    """Lembar buku tamu yang membeku."""
    c.poly([(5, 4), (17, 2.6), (20, 19), (7.4, 21.4)], "bone", idx=np.where(c.X + c.Y < 20, 5, 4))
    for k in range(5): c.seg((8 + k * .4, 7 + k * 2.6), (15.4 + k * .5 - (k == 4) * 4, 5.8 + k * 2.6), "blue", 2)
    c.poly([(14, 15), (19.4, 14), (20, 19), (15, 20)], "ice", idx=4); c.poly([(5, 4), (9, 3.6), (6, 9)], "ice", idx=4)
    c.px([(16, 16), (6, 5)], "ice", 5)


def s_lembar(): M.sheet("ikon_lembar_tamu", 24, 24, 1, ikon_lembar)


TOKOH = {"prajurit_es": s_prajurit, "beruang": s_beruang, "peri_salju": s_peri, "permaisuri": s_permaisuri, "npc_kirana": s_kirana, "npc_tuan_salju": s_tuan, "ikon_lembar_tamu": s_lembar}


def main():
    a = sys.argv[1:]
    lihat = None
    if a[:1] == ["--lihat"]: lihat, a = a[1], a[2:]
    jadi = {}
    for n, (f, w, h) in ENV.items():
        if a and n not in a: continue
        im = f().rgba()
        assert im.size == (w, h), (n, im.size)
        im.save(ART / f"{n}_puncak.png"); jadi[n] = im
    for n, f in BANGUNAN.items():
        if a and n not in a: continue
        im = f().rgba(); im.save(ART / f"{n}.png"); jadi[n] = im
    for n, f in TOKOH.items():
        if a and n not in a: continue
        f(); jadi[n] = Image.open(ART / f"{n}.png")
    if lihat and jadi:                # lembar contoh diperbesar
        W = max(300, max(i.width for i in jadi.values()) + 4)
        x = y = 2; rh = 0; at = []
        for n, i in jadi.items():
            if x + i.width > W: x, y, rh = 2, y + rh + 3, 0
            at.append((i, x, y)); x += i.width + 3; rh = max(rh, i.height)
        s = Image.new("RGBA", (W, y + rh + 2), (170, 190, 220, 255))
        for i, x, y in at: s.alpha_composite(i.convert("RGBA"), (x, y))
        z = max(1, min(6, 1500 // W))
        s.resize((s.width * z, s.height * z), 0).convert("RGB").save(lihat)


if __name__ == "__main__":
    main()
