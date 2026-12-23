"""Seni Kota Langit Runtuh. python tools/peta_langit.py [nama ...] -> PNG ke game/art
Gaya dan alatnya meminjam make_env.py (E) dan make_chars.py (H); ramp khusus langit ditambahkan ke palet sebelum keduanya diimpor."""
import math
import sys
import numpy as np
from PIL import Image, ImageDraw
import palette
from palette import ART, RAMP

RAMP.update({k: palette._r(v) for k, v in {
    "marmer":  "55466a 8d7d9c b9adc0 dcd4d4 f3ece2 fffdf4",
    "rumput":  "3a4c50 5d7a68 86a283 aac294 cbdba9 e9f0c8",   # rumput pucat
    "kelopak": "6a5080 a585b2 d3b6d0 f0dce4 fbf1f0 ffffff",
    "emas":    "5a2c3a 96503a cd883c ecb856 fbdd88 fff5c4",   # daun emas
    "perak":   "36405e 5d6c8c 8b9db4 b7c8d2 dde8e8 ffffff",
    "hampa":   "160e2a 281a48 42306c 684f9a 9c84cc d6c6f4",
    "benang":  "5a3a9c 8d6ee0 c6a6fc fcd8c8 fff3d2 ffffff",
    "awan":    "b49fc4 cdb9d2 e4d0d9 f5e4dc fff4e4 ffffff",
    "genteng": "2a2250 45397c 675cac 8f89d0 bcb8ea e8e4ff",
}.items()})
import make_env as E       # noqa: E402
import make_chars as H     # noqa: E402

C, S, noise, soft, strip = E.C, E.S, E.noise, E.soft, E.strip
TAU = math.tau


class ganti:
    """Pinjam fungsi make_env dengan ramp lain: with ganti(stone="marmer"): ..."""
    def __init__(s, **k): s.k = k
    def __enter__(s):
        s.old = {a: RAMP[a] for a in s.k}
        new = {a: RAMP[b] for a, b in s.k.items()}
        RAMP.update(new)
    def __exit__(s, *_): RAMP.update(s.old)


# ================================================================ tanah
def g_pasir():      # serpih marmer dan debu awan
    c = C(S, S)
    E.base(c, 1, [soft("awan", 3, 2, .45), ramp3("awan"), soft("awan", 3, 4, .5)], [.28, .74])
    def f(x, y, r):
        E.wput(c, x, y, "marmer", 5); E.wput(c, x + 1, y, "marmer", 3); E.wput(c, x, y + 1, "marmer", 2); E.wput(c, x + 1, y + 1, "marmer", 1)
    E.sprinkle(c, 3, 12, f)
    return c


def ramp3(n): return RAMP[n][3]


def g_rumput():
    c = C(S, S)
    E.base(c, 11, [soft("rumput", 3, 2, .38), ramp3("rumput"), soft("rumput", 3, 4, .4)], [.26, .74], 6)
    E.blades(c, 12, 30, "rumput", 2, 4)
    def f(x, y, r):
        E.wput(c, x, y, "gold", 4)
        for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)): E.wput(c, x + a, y + b, "kelopak", 5 if b < 1 else 3)
    E.sprinkle(c, 14, 4, f)
    return c


def g_taman():      # rumput di bawah guguran kelopak putih
    c = C(S, S)
    E.base(c, 21, [RAMP["rumput"][2], soft("rumput", 2, 3, .4), soft("rumput", 3, 4, .1)], [.3, .72], 6)
    n = noise(S, S, 5, 24)
    m = (n > .52) & (noise(S, S, 1.1, 25) > .34)
    c.px[m] = soft("kelopak", 4, 3, .55)
    c.px[m & (noise(S, S, 1.0, 26) > .55)] = RAMP["kelopak"][4]
    c.px[(n > .52) & ~m] = soft("kelopak", 3, 2, .8)
    def f(x, y, r):
        s = r.choice([-1, 1])
        E.wput(c, x, y, "kelopak", 5); E.wput(c, x + s, y, "kelopak", 4); E.wput(c, x, y + 1, "kelopak", 2)
    E.sprinkle(c, 23, 26, f)
    return c


def g_ilalang():    # padang perak
    c = C(S, S)
    E.base(c, 31, [soft("perak", 2, 1, .3), RAMP["perak"][2], soft("perak", 2, 3, .55)], [.28, .72], 6)
    E.blades(c, 32, 46, "perak", 1, 4)
    return c


def slab(n, seed, rp, w=S, sx=.8, nat=1.3, tone=(0, 1, 1, 2)):
    """Lempeng batu besar bernat; kembalikan kanvas dan jarak ke nat."""
    c = C(w, w)
    k, e, dx, dy = E.voronoi(n, seed, w, w, sx=sx, relax=4)
    t = np.random.default_rng(seed).choice(tone, n)[k]
    c.px[:] = np.array([soft(rp, 3, 2, .4), RAMP[rp][3], soft(rp, 3, 4, .55)], np.uint8)[t]
    c.a[:] = True
    li = dx * E.L[0] + dy * E.L[1]
    rim = e < 3.0
    c.px[rim & (li > 1.5)] = soft(rp, 4, 5, .3)
    c.px[rim & (li < -1.5)] = soft(rp, 3, 2, .8)
    vein = np.abs(noise(w, w, 6, seed + 2) - .5) < .012
    c.px[vein & ~rim] = soft(rp, 3, 2, .55)       # urat marmer
    c.px[e < nat] = soft(rp, 2, 1, .5)
    return c, e


def g_marmer():     # lantai pecah: lempeng, retak, dan rumput di selanya
    c, e = slab(15, 51, "marmer", nat=1.5)
    g = (e < 2.6) & (noise(S, S, 3, 55) > .62)
    c.put(g, "rumput", 2.4 + (noise(S, S, 1, 56) > .5) * 1.2)
    return c


def g_koyak():      # tanah di sekitar Luka: gelap, berbutir bintang, berurat benang
    c = C(S, S)
    E.base(c, 61, [soft("hampa", 2, 1, .5), RAMP["hampa"][2], soft("hampa", 2, 3, .55)], [.3, .74], 5)
    k, e, _, _ = E.voronoi(7, 63)
    m = (e < 1.1) & (noise(S, S, 4, 64) > .4)
    c.put(m, "hampa", 0)
    c.put(m & (noise(S, S, 2, 65) > .66), "benang", 1.6)
    def f(x, y, r):
        E.wput(c, x, y, "benang", r.choice([3, 4, 5]))
        if r.random() < .3:
            for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)): E.wput(c, x + a, y + b, "hampa", 4)
    E.sprinkle(c, 62, 14, f)
    return c


def g_awan():       # dasar di bawah laut awan
    c = C(S, S)
    E.base(c, 81, [soft("awan", 3, 2, .5), ramp3("awan"), soft("awan", 4, 3, .4), RAMP["awan"][4]], [.2, .5, .8], 7)
    return c


def g_hangus():
    c = C(S, S)
    E.base(c, 91, [RAMP["hampa"][0], soft("hampa", 1, 0, .4), RAMP["hampa"][1], soft("hampa", 2, 1, .3)], [.2, .45, .82], 4)
    E.blades(c, 92, 16, "ash", 1, 3)
    return c


def g_jembatan():   # balok marmer selebar petak, bergaris emas
    c = C(S, S)
    rng = np.random.default_rng(100)
    for r in range(4):
        for q in range(2):
            x0, t = q * 32 + (r % 2) * 16, rng.uniform(-.2, .35)
            m = ((c.X - x0) % 64 < 32) & (c.Y // 16 == r)
            u, v = (c.X - x0) % 64, c.Y % 16
            c.put(m, "marmer", np.clip(3.2 + t + (noise(S, S, 3, 110 + r) - .5) * .7, 2, 4))
            c.put(m & ((v == 0) | (u == 0)), "marmer", 5)
            c.put(m & ((v == 15) | (u == 31)), "marmer", 1)
            c.put(m & (np.abs(u - 15.5) + np.abs(v - 7.5) < 4.2), "gold", 4 if (r + q) % 2 else 3)
            c.put(m & (np.abs(u - 15.5) + np.abs(v - 7.5) < 2.4), "marmer", 4)
    return c


def g_beludru():    # jurang (tidak dipakai generator, disediakan supaya atlasnya utuh)
    c = C(S, S); E.base(c, 71, [RAMP["hampa"][0], RAMP["hampa"][1]], [.6]); return c


def ground():
    with ganti(snow="kelopak"): salju = E.g_snow()
    path = C(S, S); path.blit(paving(), 0, 0)
    return strip([g_pasir(), g_rumput(), g_taman(), salju, g_marmer(), g_koyak(), path, g_awan(), g_hangus(), g_jembatan(), g_beludru(), g_ilalang()])


def paving():
    """Ubin persegi pucat dengan titik emas di sudutnya, sebagian retak dan ditumbuhi rumput."""
    w = 256
    c = C(w, w)
    rng = np.random.default_rng(7)
    q = 16
    t = rng.choice([0, 1, 1, 1, 2], (w // q, w // q)).repeat(q, 0).repeat(q, 1)
    c.px[:] = np.array([soft("marmer", 3, 2, .35), RAMP["marmer"][3], soft("marmer", 3, 4, .6)], np.uint8)[t]
    c.a[:] = True
    vein = np.abs(noise(w, w, 8, 75) - .5) < .009
    c.px[vein] = soft("marmer", 3, 2, .5)
    X, Y = c.X % q, c.Y % q
    c.px[(X == 1) | (Y == 1)] = soft("marmer", 4, 5, .3)
    c.px[(X == q - 1) | (Y == q - 1)] = soft("marmer", 3, 2, .8)
    c.px[(X == 0) | (Y == 0)] = soft("marmer", 2, 1, .25)
    a, b = (c.X + 8 + (c.Y + 8) // (q * 2) % 2 * q * 2) % (q * 4) - 8, (c.Y + 8) % (q * 2) - 8
    d = np.abs(a) + np.abs(b)
    c.put(d < 4, "gold", np.where(a + b < 0, 4, 3)); c.put(d == 4, "marmer", 1); c.put(d < 1, "gold", 5)
    pick = lambda p: (rng.random((w // q, w // q)) < p).repeat(q, 0).repeat(q, 1)
    crack = (np.abs(noise(w, w, 5, 76) - .5) < .016) & pick(.22)
    c.px[crack] = soft("marmer", 1, 2, .3)
    g = (noise(w, w, 10, 77) > .70) & ((X < 2) | (Y < 2)) & (noise(w, w, 1.2, 78) > .3) | (noise(w, w, 9, 79) > .93) & (noise(w, w, 1.2, 80) > .5)
    c.put(g, "rumput", 2.5 + (noise(w, w, 1, 81) > .5))
    return c


def emblem():
    """Kompas bintang sembilan sinar di tangga kota."""
    w, h = 176, 132
    c = C(w, h)
    x, y = c.X + .5 - w / 2, (c.Y + .5 - h / 2) * w / h
    r, a = np.hypot(x, y), np.arctan2(y, x) + math.pi / 2
    c.px[:] = soft("marmer", 4, 3, .5); c.a[:] = r < 86
    ring = lambda r0, r1, col: c.px.__setitem__((r >= r0) & (r < r1), col)
    ring(82, 86, soft("marmer", 2, 1, .4)); ring(78, 82, RAMP["gold"][4]); ring(62, 78, soft("genteng", 3, 2, .3)); ring(59, 62, RAMP["gold"][3]); ring(57, 59, soft("marmer", 2, 1, .3))
    rng = np.random.default_rng(3)
    for _ in range(60):        # titik bintang di cincin
        q, z = rng.uniform(0, TAU), rng.uniform(64, 76)
        c.dot(w / 2 + math.cos(q) * z, h / 2 + math.sin(q) * z * h / w, "genteng", 5)
    f = np.abs((a / TAU * 9 + .5) % 1 - .5) * 2      # 0 di tengah sinar
    side = ((a / TAU * 9 + .5) % 1) < .5
    R = 16 + 40 * (1 - f) ** 1.6
    star = (r < R)
    c.px[star & side] = RAMP["gold"][4]; c.px[star & ~side] = RAMP["gold"][2]
    c.px[(r < R + 1.6) & ~star] = soft("marmer", 1, 2, .4)
    ring(0, 13, RAMP["marmer"][5]); ring(11.5, 13, RAMP["gold"][2]); ring(0, 6, soft("genteng", 2, 3, .5))
    worn = (noise(w, h, 3, 81) > .8) & c.a
    c.px[worn] = (c.px[worn] * .7 + np.array(RAMP["marmer"][3]) * .3).astype(np.uint8)
    c.a &= ~((noise(w, h, 2.2, 82) > .97) & (r > 22))
    return c


def cliff():
    with ganti(stone="marmer", volcano="hampa", lava="benang"): return E.cliff()


# ================================================================ tumbuhan dan benda
def tree_oak():     # pohon emas
    with ganti(grass="emas", forest="emas", bark="marmer"): return E.tree_oak()


def tree_peach():   # pohon kelopak putih
    with ganti(peach="kelopak", bark="perak", cloth_r="kelopak"): return E.tree_peach()


def tree_pine():    # saru langsing seperti lidah api hijau perak
    out = []
    for i, (hw, top, lean) in enumerate(((8.5, 3, 0), (7, 8, 1.5), (9.5, 12, -1))):
        rng = np.random.default_rng(300 + i)
        c = C(40, 60)
        E.trunk(c, 20, 46, 58, 4, 4, rng, "perak")
        c.dark(c.Y < 52)
        cl = []
        for t in np.linspace(0, 1, 9):
            r = 2 + (hw - 2) * math.sin(min(1, t * 1.15) * math.pi * .62)
            cl.append((20 + lean * math.sin(t * 5), top + 3 + t * (50 - top - r), r))
        with ganti(pine="rumput"): E.foliage(c, cl, "pine", rng, hi=-.55)
        out.append(c.outline())
    return strip(out)


def tree_snowpine(): return tree_pine()


def tree_dead():    # pohon putih gundul yang disangkuti benang langit
    out = []
    for i in range(3):
        rng = np.random.default_rng(191 + i * 3)
        c = C(40, 48)
        tips = []
        E.trunk(c, 20, 24, 46, 4, 6, rng, "perak", bend=[2.5, -2.5, 1.5][i])
        for a, l in ((-2.5, 12), (-1.6, 12), (-.75, 13)):
            E.branch(c, 20, 27, a + rng.normal(0, .15), l, 3, rng, "perak", tips=tips)
        c.a[:1] = c.a[:, :1] = c.a[:, -1:] = False
        c.outline()
        for x, y in tips[::2]:
            for k in range(int(rng.integers(6, 13))):
                if y + k < 42 and not c.a[int(np.clip(y + k, 0, 47)), int(np.clip(x, 0, 39))]: c.dot(x + (k > 6), y + k, "benang", 4 if k % 4 else 2)
        out.append(c)
    return strip(out)


def tree_bamboo():  # ilalang raksasa berbulu perak
    out = []
    for i in range(3):
        rng = np.random.default_rng(70 + i)
        c = C(32, 56)
        for x, top, ln in sorted(zip(rng.permutation([9, 13, 16, 19, 23]), rng.permutation([5, 9, 14, 19, 23]), rng.uniform(-5, 5, 5)), key=lambda q: q[1]):
            for y in range(54, int(top) + 8, -1):
                t = (54 - y) / (54 - top)
                c.dot(x + ln * t * t, y, "rumput", 3); c.dot(x + 1 + ln * t * t, y, "rumput", 1)
            tx = x + ln
            for k in range(17):       # malai
                t = k / 16
                w = 3.2 * math.sin(min(1, t + .12) * math.pi) ** .7
                for q in np.arange(-w, w + .5):
                    c.dot(tx - ln * .02 * k + q, top + k, "perak", np.clip(4.4 - (q + w) / (2 * w + .1) * 2.3 + rng.normal(0, .5), 2, 5))
        for k in range(16):
            s = rng.choice([-1, 1]); x0 = 16 + rng.integers(-5, 6); h = rng.integers(10, 22)
            for j in range(h): c.dot(np.clip(x0 + s * (j / h) ** 2 * 9, 1, 30), 54 - j, "rumput", 2 + (j > h * .6) + (s < 0))
        out.append(c.outline())
    return strip(out)


def drum(c, x, y, w, h, tilt=0):
    """Potongan pilar: silinder beralur, muka atas elips."""
    for X in range(int(x - w / 2), int(x + w / 2)):
        u = (X + .5 - x) / (w / 2)
        e = math.sqrt(max(0, 1 - u * u)) * w * .16
        for Y in range(int(y - h + tilt * u), int(y + e)):
            c.dot(X, Y, "marmer", np.clip(3.9 - (u + .55) * 1.35 - ((X - int(x)) % 3 == 0) * .9 + .5, 1, 4))
    m = ((c.X + .5 - x) / (w / 2)) ** 2 + ((c.Y + .5 - (y - h)) / (w * .17)) ** 2 < 1
    c.put(m, "marmer", 5 - ((c.X - x) > w * .2) * 1.0)


def rock():
    out = []
    a = C(24, 20); drum(a, 13, 15, 14, 7); E.facets(a, 5, 15, 4.4, 4.2, 4, "marmer", n=7); out.append(a.outline())
    b = C(24, 20)
    E.facets(b, 9, 11.5, 8, 9, 13, "marmer", moss="rumput", base=3.3); E.facets(b, 18, 14.4, 5, 5, 15, "marmer", base=3.2); out.append(b.outline())
    d = C(24, 20)          # pilar rebah
    for X in range(3, 19):
        for Y in range(7, 17):
            v = (Y - 11.5) / 5
            d.dot(X, Y, "marmer", np.clip(4.1 - (v + .6) * 1.5 - (Y % 3 == 0) * .8 + .5, 1, 4))
    m = ((d.X - 19) / 2.6) ** 2 + ((d.Y - 11.5) / 5.3) ** 2 < 1
    d.put(m, "marmer", 2.2 + (d.Y < 11)); d.put(((d.X - 19) / 1.4) ** 2 + ((d.Y - 11.5) / 3) ** 2 < 1, "marmer", 1)
    d.rect(3, 6, 3, 12, "gold", 3); d.rect(3, 6, 1, 12, "gold", 4)
    out.append(d.outline())
    return strip(out)


def tuft():
    with ganti(grass="rumput", snow="kelopak"): t = E.tuft()
    for k in (0, 2):       # dua varian lain ikut berbunga
        x = k * 12 + 6
        t.dot(x, 3, "gold", 4)
        for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)): t.dot(x + a, 3 + b, "kelopak", 5 if b < 1 else 3)
    return t


def lotus():
    with ganti(peach="kelopak", teal="rumput"): return E.lotus()


def flame():        # bunga api keemasan
    with ganti(fire="emas", volcano="hampa"): return E.flame()


def reed():         # gumpal awan kecil di bibir pulau
    out = []
    for i in range(2):
        c = C(12, 18)
        for x, y, r in (((3, 14, 3), (8, 13, 4), (6, 15, 3)) if i == 0 else ((4, 13, 4), (9, 15, 2.6), (6, 15, 3))):
            d = ((c.X + .5 - x) / r) ** 2 + ((c.Y + .5 - y) / (r * .75)) ** 2
            c.put(d < 1, "awan", np.clip(4.6 - (c.Y - y) / r * 1.3, 2, 5))
        out.append(c)
    return strip(out)


def lantern():      # tiang marmer memanggul bola bintang
    c = C(16, 32)
    c.rect(3, 28, 10, 3, "marmer", 3); c.rect(3, 28, 9, 1, "marmer", 5); c.rect(11, 29, 2, 2, "marmer", 2)
    c.rect(6, 16, 4, 12, "marmer", 3); c.rect(6, 16, 1, 12, "marmer", 5); c.rect(9, 16, 1, 12, "marmer", 1)
    c.rect(4, 14, 8, 2, "gold", 3); c.rect(4, 14, 7, 1, "gold", 4); c.rect(5, 22, 6, 1, "gold", 3)
    r = np.hypot(c.X + .5 - 8, c.Y + .5 - 8.5)
    c.put(r < 5.6, "fire", np.clip(5.9 - np.hypot(c.X + .5 - 7.4, c.Y + .5 - 7.8) * .62, 2, 5))
    for y in range(3, 14): c.dot(2, y, "gold", 4 if y < 10 else 3); c.dot(13, y, "gold", 2)
    c.rect(3, 2, 10, 1, "gold", 4); c.rect(5, 1, 6, 1, "gold", 4); c.rect(7, 0, 2, 1, "gold", 5)
    return c.outline()


def crystal():      # serpih Luka: cahaya yang membeku
    c = C(24, 36)
    with ganti(crystal="benang"):
        for x, y, h, w, l in ((6, 24, 15, 5, -2), (18, 26, 17, 5, 2), (12, 28, 26, 7, 0)): E.shard(c, x, y, h, w, l)
    c.outline()
    for i, x in enumerate((5, 10, 15, 19)): E.facets(c, x, 31 + i % 2, 3.8, 3.4, 60 + i, "marmer", n=7, base=3.2)
    return c.outline()


# ================================================================ bangunan
def pilar_utuh(c, x, y0, y1, w=10):
    """Pilar beralur dengan kepala dan alas berhias emas. x = kiri."""
    for k in range(w):
        u = k / (w - 1)
        c.rect(x + k, y0, 1, y1 - y0, "marmer", np.clip(4.8 - u * 3.2 - (k % 3 == 2) * .8, 1, 5))
    c.rect(x - 2, y1 - 5, w + 4, 5, "marmer", 3); c.rect(x - 2, y1 - 5, w + 4, 1, "marmer", 5); c.rect(x + w, y1 - 4, 2, 4, "marmer", 2); c.rect(x - 1, y1 - 7, w + 2, 2, "gold", 3); c.rect(x - 1, y1 - 7, w, 1, "gold", 4)


def kepala(c, x, y, w=10):
    c.rect(x - 1, y + 4, w + 2, 2, "gold", 3); c.rect(x - 1, y + 4, w, 1, "gold", 4)
    c.rect(x - 3, y, w + 6, 4, "marmer", 4); c.rect(x - 3, y, w + 6, 1, "marmer", 5); c.rect(x + w, y + 1, 3, 3, "marmer", 2); c.rect(x - 3, y + 3, w + 6, 1, "marmer", 1)


def patah(c, x0, x1, y, seed, amp=4):
    """Kikis bagian atas menjadi patahan bergerigi dan terangi bibirnya."""
    rng = np.random.default_rng(seed)
    v = 0
    for x in range(int(x0), int(x1)):
        v = np.clip(v + rng.integers(-2, 3), -amp, amp)
        yy = int(y + v)
        c.a[:yy, x] = False
        for k, q in ((0, 5), (1, 4)):
            if c.a[min(c.h - 1, yy + k), x]: c.dot(x, yy + k, "marmer", q)


def b_langit_pilar():
    c = C(24, 72)
    pilar_utuh(c, 7, 8, 70); kepala(c, 7, 4)
    for y, l in ((30, 5), (31, 4), (32, 3), (48, 3)): c.rect(12 - l // 2, y, 1, 3, "marmer", 1)
    for x, y in ((6, 62), (7, 58), (6, 55), (8, 60), (16, 64), (17, 61)): c.rect(x, y, 2, 3, "rumput", 3); c.dot(x, y, "rumput", 5)
    return c.outline()


def b_langit_pilar2():
    c = C(24, 48)
    pilar_utuh(c, 7, 4, 46); patah(c, 5, 19, 14, 5, 5)
    E.facets(c, 4, 44, 3.6, 3.6, 8, "marmer", n=7, base=3.3)
    for x, y in ((15, 40), (16, 36), (15, 33)): c.rect(x, y, 2, 3, "rumput", 3); c.dot(x, y, "rumput", 5)
    return c.outline()


def b_langit_pilar3():
    c = C(64, 32)
    for a, b, dy in ((3, 23, 1), (25, 42, 0), (45, 58, 2)):
        for X in range(a, b):
            for Y in range(12 + dy, 27 + dy):
                v = (Y - 12 - dy) / 14
                c.dot(X, Y, "marmer", np.clip(5 - v * 3.4 - (Y % 3 == 0) * .7, 1, 5))
        m = ((c.X - b) / 3) ** 2 + ((c.Y - 19 - dy) / 7.6) ** 2 < 1
        c.put(m, "marmer", 2.6 + (c.Y < 18) - (c.X > b) * .5); c.put(((c.X - b) / 1.6) ** 2 + ((c.Y - 19 - dy) / 4.5) ** 2 < 1, "marmer", 1)
    c.rect(3, 10, 4, 19, "marmer", 4); c.rect(3, 10, 1, 19, "marmer", 5); c.rect(7, 12, 2, 16, "gold", 3)
    E.facets(c, 56, 26, 5, 4, 9, "marmer", n=8, base=3.2)
    for x, y in ((22, 26), (24, 24), (43, 26), (41, 28), (12, 28)): c.line(x, y + 2, x - 1, y - 2, "rumput", 4); c.line(x + 2, y + 2, x + 3, y - 1, "rumput", 3)
    return c.outline()


def b_langit_gerbang():
    """Gerbang Langit: empat pilar, palang berukir, cakram matahari; sayap kanannya runtuh dan melayang."""
    c = C(144, 120)
    for x, y in ((12, 44), (42, 30), (92, 30)): pilar_utuh(c, x, y, 118); kepala(c, x, y - 4)
    pilar_utuh(c, 122, 60, 118); patah(c, 118, 137, 76, 3, 5)
    # palang tengah
    c.rect(34, 20, 76, 12, "marmer", 3); c.rect(34, 20, 76, 2, "marmer", 5); c.rect(34, 30, 76, 2, "marmer", 1)
    for x in range(38, 106, 8): c.rect(x, 24, 5, 3, "gold", 4); c.rect(x + 1, 25, 3, 1, "genteng", 1)
    c.rect(38, 40, 68, 6, "marmer", 3); c.rect(38, 40, 68, 1, "marmer", 5); c.rect(38, 45, 68, 1, "marmer", 1); E.under(c, 38, 46, 68, 3)
    # sayap kiri utuh, sayap kanan putus
    c.rect(8, 36, 34, 8, "marmer", 3); c.rect(8, 36, 34, 1, "marmer", 5); c.rect(8, 43, 34, 1, "marmer", 1)
    c.rect(104, 36, 14, 8, "marmer", 3); c.rect(104, 36, 14, 1, "marmer", 5); c.rect(104, 43, 12, 1, "marmer", 1)
    c.a[36:39, 114:118] = c.a[41:44, 112:118] = False
    with ganti(roof="genteng"):
        E.roof(c, 72, 6, 24, 32, 46, 6, rows=4.5); E.roof(c, 24, 24, 38, 12, 23, 4, rows=3.5)
    # cakram matahari
    r = np.hypot(c.X + .5 - 72, c.Y + .5 - 38)
    a = np.arctan2(c.Y + .5 - 38, c.X + .5 - 72)
    c.put(r < 12.5, "gold", 1); c.put(r < 11.5, "gold", np.where(c.X + c.Y < 108, 5, 3)); c.put(r < 9, "genteng", 1); c.put(r < 3.4 + 4.6 * np.abs(np.cos(a * 4.5)) ** 3, "gold", 4); c.put(r < 2.5, "fire", 5)
    # panji
    for x in (30, 111):
        if x == 30:
            c.rect(x - 6, 46, 9, 24, "genteng", 2); c.rect(x - 6, 46, 3, 24, "genteng", 3); c.rect(x - 6, 46, 9, 1, "gold", 4); c.rect(x - 4, 53, 4, 4, "gold", 4)
            for k in range(3): c.a[68 + k:70, x - 5 + k * 3:x - 4 + k * 3] = False
    c.outline()
    # pecahan melayang di sisi yang runtuh
    for x, y, rx, ry, s in ((126, 30, 8, 6, 5), (136, 48, 5, 4, 6), (119, 54, 4, 3.4, 8), (133, 14, 4, 3, 11)):
        o = C(144, 120); E.facets(o, x, y, rx, ry, s, "marmer", n=8, base=3.3); c.blit(o.outline(), 0, 0)
    return c


def b_langit_pagoda():
    """Pagoda kitab: dua lantai masih berdiri, lantai atasnya terlepas dan melayang miring."""
    c = C(112, 144)
    for i, (yb, hw, rw) in enumerate(((132, 34, 45), (100, 27, 37))):
        yt = yb - 22
        x0, w = 54 - hw, hw * 2
        c.rect(x0, yt - 2, w, yb - yt + 2, "marmer", 3)
        c.put((c.Y >= yt) & (c.Y < yb) & (c.X >= x0) & (c.X < x0 + w) & (noise(112, 144, 2.5, 9 + i) > .84), "marmer", 2)
        n = 5 - i * 2
        for j in range(n):
            ww = w / n; x = int(x0 + ww * j)
            if j == n // 2: c.rect(x + 1, yt + 2, int(ww) - 1, yb - yt - 2, "hampa", 1); c.rect(x + 2, yt + 3, int(ww) - 3, yb - yt - 3, "hampa", 0); c.rect(x + 1, yt + 2, int(ww) - 1, 1, "gold", 4)
            else:
                with ganti(redwood="genteng"): E.lattice(c, x + 3, yt + 5, int(ww) - 4, 11, lit=j % 2 == 0)
        E.under(c, x0, yt - 2, w, 6)
        for j in range(n + 1): E.column(c, int(round(x0 + (w - 4) * j / n)), yt, yb, 4, "marmer")
        c.rect(x0 - 3, yb - 1, w + 6, 2, "gold", 3)
    with ganti(path="marmer"): E.plinth(c, 12, 131, 84, 11)
    with ganti(roof="genteng"):
        E.roof(c, 54, 96, 114, 29, 45, 6, ridge=False, rows=4)
        E.roof(c, 54, 64, 82, 23, 37, 6, ridge=False, rows=4)
    c.rect(24, 94, 60, 3, "marmer", 3); c.rect(24, 94, 60, 1, "marmer", 5)
    # lantai tiga: tinggal dinding patah
    c.rect(33, 44, 42, 22, "marmer", 3); c.rect(33, 64, 42, 2, "gold", 3)
    for x in (33, 46, 59, 71): E.column(c, x, 40, 66, 4, "marmer")
    c.rect(48, 50, 10, 14, "hampa", 1)
    patah(c, 30, 60, 50, 21, 6); patah(c, 60, 78, 60, 22, 3)
    c.a[60:76, 80:92] &= noise(12, 16, 1.4, 5) > .4      # atap bolong di sudut
    with ganti(path="marmer"): E.stairs(c, 46, 133, 16, 4)
    for x, y in ((20, 128), (22, 120), (21, 112), (24, 104), (86, 126), (84, 118)): c.rect(x, y, 3, 5, "rumput", 2); c.dot(x, y, "rumput", 4); c.dot(x + 1, y + 2, "rumput", 4)
    c.outline()
    # atap puncak yang melayang
    o = C(80, 48)
    o.rect(26, 28, 28, 10, "marmer", 3); E.under(o, 26, 28, 28, 4)
    for x in (26, 38, 50): E.column(o, x, 28, 38, 4, "marmer")
    with ganti(roof="genteng"): E.roof(o, 40, 12, 30, 4, 25, 5, ridge=False, rows=4, power=1.5)
    for y, w, v in ((11, 6, 3), (9, 4, 4), (7, 6, 4), (5, 3, 4), (3, 2, 5)): o.rect(40 - w // 2, y, w, 2, "gold", v)
    im = o.outline().rgba().rotate(-13, Image.NEAREST)
    q = np.array(im); r = C(80, 48); r.px[:] = q[..., :3]; r.a[:] = q[..., 3] > 0
    c.blit(r, 28, 0)
    for x, y, a in ((30, 34, 4), (92, 44, 5), (84, 58, 3), (24, 22, 3)):
        o = C(112, 144); E.facets(o, x, y, a, a * .8, x, "marmer", n=7, base=3.3); c.blit(o.outline(), 0, 0)
    return c


def b_house():      # rumah kota langit: dinding marmer, atap lembayung, jendela tetap menyala
    c = C(80, 72)
    with ganti(path="marmer"): E.plinth(c, 7, 62, 66, 9)
    c.rect(12, 38, 56, 25, "marmer", 4); c.put((c.Y > 40) & (c.Y < 62) & (c.X > 12) & (c.X < 68) & (noise(80, 72, 2, 3) > .84), "marmer", 3)
    c.rect(12, 58, 56, 4, "marmer", 2); c.rect(12, 58, 56, 1, "gold", 4)
    with ganti(redwood="genteng"): E.lattice(c, 17, 43, 14, 12); E.lattice(c, 49, 43, 14, 12)
    d = ((c.X + .5 - 40) / 7) ** 2 + ((c.Y + .5 - 49) / 7) ** 2       # pintu bulan
    c.put((d < 1.35) | (np.abs(c.X + .5 - 40) < 8.2) & (c.Y > 49) & (c.Y < 62), "gold", 3)
    c.put((d < 1) | (np.abs(c.X + .5 - 40) < 7) & (c.Y > 49) & (c.Y < 62), "hampa", 1); c.put((d < .8) & (c.Y < 50), "hampa", 2)
    c.rect(36, 52, 3, 10, "genteng", 3); c.rect(36, 52, 1, 10, "genteng", 4)
    E.under(c, 10, 37, 60, 6)
    for x in (10, 66): E.column(c, x, 39, 64, 4, "marmer")
    with ganti(roof="genteng"): E.roof(c, 40, 9, 39, 20, 36, 7, rows=4.5)
    n = noise(80, 72, 3, 8)
    hole = (np.hypot((c.X - 60) / 7, (c.Y - 27) / 5) + (n - .5) * .7 < 1)      # atap bolong
    c.put(hole, "hampa", 0); c.put(hole & (c.Y % 4 == 0), "wood", 3)
    with ganti(path="marmer"): E.stairs(c, 34, 63, 12, 3)
    E.foliage(c, [(16, 58, 5), (13, 61, 4), (65, 60, 4)], "kelopak", np.random.default_rng(4))
    return c.outline()


def b_langit_luka():
    """Altar Luka Langit: tangga marmer koyak, dua pilar, dan robekan di udara yang dijahit benang."""
    w, h = 192, 176
    c = C(w, h)
    for i, (x, y, ww, hh) in enumerate(((22, 150, 148, 24), (38, 138, 116, 16), (56, 128, 80, 14))):
        with ganti(path="marmer"): E.plinth(c, x, y, ww, hh)
    with ganti(path="marmer"): E.stairs(c, 82, 129, 28, 22)
    for x, y0 in ((30, 62), (152, 84)): pilar_utuh(c, x, y0, 146, 10)
    kepala(c, 30, 58); patah(c, 148, 166, 96, 4, 5)
    crack = (np.abs(noise(w, h, 7, 14) - .5) < .02) & (c.Y > 128) & c.a & (np.abs(c.X - 96) > 18)
    c.put(crack, "hampa", 1); c.put(crack & (noise(w, h, 2, 15) > .7), "benang", 2)
    c.outline()
    # robekan
    rng = np.random.default_rng(12)
    ys = np.arange(4, 126)
    t = (ys - 4) / 121
    half = 24 * np.sin(t * math.pi) ** .8 * (1 - .25 * t)
    jag = lambda s: np.interp(ys, np.arange(0, 130, 5), np.random.default_rng(s).uniform(-4.5, 4.5, 26))
    mid = 96 + 7 * np.sin(t * 5.2) + jag(5) * .5
    le, ri = mid - half + jag(1) * np.sin(t * math.pi), mid + half + jag(2) * np.sin(t * math.pi)
    n = noise(w, h, 9, 21)
    for i, y in enumerate(ys):
        a, b = le[i], ri[i]
        for x in range(int(a) - 9, int(b) + 10):
            d = min(x - a, b - x)
            if d < 0:                     # pijar di luar bibir, ditabur
                k = -d / 9
                if E.BAYER[y % 4, x % 4] > k * 1.15 + .25: c.dot(x, y, "benang", 3 if k < .3 else 2)
            elif d < 2: c.dot(x, y, "benang", 5)
            elif d < 4: c.dot(x, y, "gold", 5)
            elif d < 6: c.dot(x, y, "benang", 3)
            elif d < 8.5: c.dot(x, y, "benang", 1)
            else: c.dot(x, y, "hampa", 0 if n[y, x] < .5 else 1 if n[y, x] < .74 else 2 if n[y, x] < .9 else 3)
    for _ in range(46):                   # bintang di balik langit
        y = int(rng.integers(20, 108)); i = y - 4
        if ri[i] - le[i] > 20: c.dot(rng.uniform(le[i] + 9, ri[i] - 9), y, "benang", rng.choice([3, 5, 5]))
    for y in range(16, 118, 11):          # jahitan yang menahan luka tetap terbuka
        i = y - 4; a, b = le[i] - 6, ri[i] + 6
        for x in np.arange(a, b + 1):
            u = (x - a) / (b - a)
            yy = y + 5 * math.sin(u * math.pi) + (y % 2) * u * 3
            c.dot(x, yy, "gold", 5); c.dot(x, yy + 1, "gold", 2)
        for x in (a, b): c.rect(int(x) - 1, y - 1, 3, 3, "gold", 4)
    for x, y, r, s in ((58, 44, 6, 31), (136, 30, 7, 32), (142, 66, 4, 33), (52, 84, 4, 34), (70, 16, 4, 35), (128, 106, 3.4, 36), (62, 112, 3.4, 37)):
        o = C(w, h); E.facets(o, x, y, r, r * .8, s, "marmer", n=8, base=3.3); c.blit(o.outline(), 0, 0)
    for k, q in ((58, 44), (136, 30), (142, 66)):          # helai yang menarik batu
        i = q - 4
        e = le[i] if k < 96 else ri[i]
        c.line(k + (6 if k < 96 else -6), q, e, q + 4, "benang", 4)
    return c


def b_langit_teh():
    """Meja teh Arga: dua bantal, dua cangkir, satu teko. Satu cangkir selalu utuh."""
    c = C(48, 32)
    for x, rp in ((8, "genteng"), (40, "kelopak")):
        m = ((c.X + .5 - x) / 7) ** 2 + ((c.Y + .5 - 24) / 4.4) ** 2
        c.put(m < 1, rp, np.clip(3.9 - (c.Y - 22) * .5, 1, 5)); c.put((m < 1) & (m > .7) & (c.Y < 24), rp, 5); c.put((m < .1), "gold", 4)
    c.rect(15, 20, 3, 9, "wood", 2); c.rect(30, 20, 3, 9, "wood", 1); c.rect(15, 20, 1, 9, "wood", 4)
    c.rect(12, 14, 24, 6, "wood", 4); c.rect(12, 14, 24, 1, "wood", 5); c.rect(12, 19, 24, 2, "wood", 2)
    m = ((c.X + .5 - 24) / 5) ** 2 + ((c.Y + .5 - 11) / 4) ** 2 < 1
    c.put(m, "perak", np.clip(4.2 - (c.X - 21) * .4, 1, 5)); c.rect(22, 6, 4, 1, "perak", 4); c.dot(23, 5, "gold", 5); c.line(29, 11, 31, 8, "perak", 3); c.line(18, 9, 18, 12, "perak", 2)
    for x in (14, 32): c.rect(x, 13, 3, 3, "kelopak", 5); c.rect(x + 2, 14, 1, 2, "kelopak", 2); c.rect(x, 13, 3, 1, "emas", 3)
    return c.outline()


def b_langit_lonceng():
    """Lonceng Pagi: lonceng perunggu di gantungan marmer, retak tetapi masih berdengung."""
    c = C(64, 80)
    with ganti(path="marmer"): E.plinth(c, 6, 68, 52, 10)
    for x in (9, 47): pilar_utuh(c, x, 20, 71, 8)
    c.rect(5, 16, 54, 7, "marmer", 3); c.rect(5, 16, 54, 1, "marmer", 5); c.rect(5, 22, 54, 1, "marmer", 1)
    with ganti(roof="genteng"): E.roof(c, 32, 5, 19, 14, 30, 5, rows=3.5)
    c.rect(31, 23, 3, 5, "gold", 3)
    for y in range(27, 58):
        t = (y - 27) / 30
        hw = 6 + 5 * min(1, t * 2.4) ** .6 + 3.4 * max(0, t - .7) / .3
        for x in range(int(32 - hw), int(32 + hw) + 1):
            u = (x + .5 - 32.5) / hw
            v = 4.4 - (u + .5) * 2.5 + (.8 if abs(u + .45) < .13 else 0)
            if y in (35, 36, 48, 49): v -= 1.4
            c.dot(x, y, "gold", np.clip(v, 1, 5))
    for x in range(24, 42, 5): c.rect(x, 40, 2, 4, "gold", 1); c.dot(x, 40, "gold", 5)
    c.line(36, 57, 34, 50, "gold", 0); c.line(34, 50, 37, 45, "gold", 0); c.line(37, 45, 35, 41, "gold", 0)
    c.rect(22, 57, 22, 2, "gold", 1); c.rect(30, 58, 5, 4, "gold", 3)
    return c.outline()


def b_langit_bola():
    """Bola Langit: cincin-cincin perunggu mengitari bintang; satu cincinnya putus."""
    c = C(96, 104)
    with ganti(path="marmer"): E.plinth(c, 20, 88, 56, 14)
    pilar_utuh(c, 40, 74, 92, 16)
    cx, cy = 48, 42
    def ring(rx, ry, rot, rp, wd, lo=0., hi=TAU, back=None):
        for q in np.arange(lo, hi, .006):
            if back is not None and (math.sin(q) < 0) != back: continue
            x, y = rx * math.cos(q), ry * math.sin(q)
            X, Y = cx + x * math.cos(rot) - y * math.sin(rot), cy + x * math.sin(rot) + y * math.cos(rot)
            for k in range(wd):
                c.dot(X, Y + k, rp, np.clip(4.7 - (X - 12) / 38 - k * .9 - (1.2 if back else 0), 1, 5))
    ring(36, 12, -.45, "gold", 3, back=True); ring(35, 11, .5, "perak", 3, back=True)
    d = np.hypot(c.X + .5 - cx, c.Y + .5 - cy); a = np.arctan2(c.Y + .5 - cy, c.X + .5 - cx)
    c.put(d < 7 + 7 * np.abs(np.cos(a * 2)) ** 6, "fire", np.clip(5.9 - d * .2, 3, 5)); c.put(d < 6, "benang", 5)
    ring(36, 12, -.45, "gold", 3, back=False); ring(35, 11, .5, "perak", 3, .2, 2.3)
    ring(38, 38, 0, "gold", 4, -1.1, 4.05)
    for q in np.arange(0, TAU, TAU / 12):
        if -1.1 < q < 4.05: c.rect(int(cx + 38 * math.cos(q)) - 1, int(cy + 38 * math.sin(q)), 3, 3, "genteng", 3)
    return c.outline()


ENV = {"ground": (768, 64), "paving": (256, 256), "emblem": (176, 132), "cliff": (128, 96), "tree_oak": (144, 56), "tree_peach": (144, 56), "tree_pine": (120, 60), "tree_snowpine": (120, 60),
       "tree_dead": (120, 48), "tree_bamboo": (96, 56), "rock": (72, 20), "tuft": (48, 12), "reed": (24, 18), "lotus": (16, 16), "flame": (16, 16), "lantern": (16, 32), "crystal": (24, 36), "b_house": (80, 72),
       "b_langit_pilar": (24, 72), "b_langit_pilar2": (24, 48), "b_langit_pilar3": (64, 32), "b_langit_gerbang": (144, 120), "b_langit_pagoda": (112, 144), "b_langit_luka": (192, 176),
       "b_langit_teh": (48, 32), "b_langit_lonceng": (64, 80), "b_langit_bola": (96, 104)}


def main(names):
    for n, sz in ENV.items():
        if names and n not in names: continue
        im = globals()[n]().rgba()
        assert im.size == sz, (n, im.size)
        im.save(ART / f"{n if n.startswith('b_langit') else n + '_langit'}.png")
    for n, f in TOKOH.items():
        if not names or n in names: f()


# ================================================================ tokoh (kanvas make_chars)
KERUDUNG = {      # tudung hitam; hanya dagu dan dua titik mata yang terlihat
    "front": ["....kKk.....", "...kKjKk....", "..kKjjKKk...", "..KjjKKKkk..", ".kKjKKKKKkk.", ".KjKaaaaKKk.", ".KjaaaaaaKk.", ".KKaaaaaaKk.", ".KKaeaaeaKk.", ".kKapaapakk.", ".kKkqrrqKkk.", "..kKqrsqKk..", "..kkKqqKkk..", "...kkkkkk..."],
    "back": ["....kKk.....", "...kKjKk....", "..kKjjKKk...", "..KjjjKKkk..", ".kKjjKKKKkk.", ".KjjKKKKKKk.", ".KjKKKKKKKk.", ".KKKKKkKKKk.", ".KKKKKkKKkk.", ".kKKKkKKKkk.", ".kKKKkKKkkk.", "..kKKkKKkk..", "..kkKKKkkk..", "...kkkkkk..."],
    "side": ["..kKkk......", ".kKjjKkk....", ".KjjjKKKk...", "kKjjKKKKkk..", "KjjKKKKKKKk.", "KjKKKKKaaKk.", "KjKKKKaaaak.", "KKKKKKaaaa..", "KKKKKKaaea..", "kKKKKKapqq..", "kKKkKKkqrs..", ".kKKkKKqrq..", ".kkKKKkkk...", "..kkkkk....."],
}
JUBAH = dict(robe="black", trim="hampa", sash="white", hat="black", hair="black", head=KERUDUNG, eye=("benang", 4), sheath=False, longhair=False, rib="black", steel="perak")


def jubah(c, d, f):
    """Jubah Hampa: tudung runcing, mantel robek, pita kabung putih di pinggang dan lengan."""
    kibar = (0, 1, 2, 1, 2, 4, 0, 1)[f]
    if f != 6 and d == 2:      # mantel di belakang badan
        x = {4: 10, 5: 8}.get(f, 11)
        c.poly([(x - 1, 14), (x + 3, 15), (x + 1, 27), (x - 1.5, 25), (x - 3, 28 - kibar * .5), (x - 4.5, 25), (x - 7 - kibar, 27 - kibar)], "hampa", top=3)
    elif f != 6 and d == 0:
        c.poly([(6, 14), (18, 14), (20 + kibar * .5, 27), (17, 25.5), (15, 28), (9, 28), (7, 25.5), (4 - kibar * .5, 27)], "hampa", top=3)
    H.human(c, d, f, JUBAH)
    if f != 6 and d == 1:
        c.poly([(7, 14), (17, 14), (19 + kibar * .5, 27), (16.6, 25), (14, 28.4), (11.6, 25.6), (9, 28), (7.4, 25.4), (5 - kibar * .5, 27)], "black", top=4)
        c.seg((12, 16), (12, 24), "black", 1); c.seg((9, 17), (8, 25), "hampa", 3); c.seg((15, 17), (16, 25), "hampa", 2)
        c.stamp(6, 14 + ((0, -1, 0, -1)[f] if f < 4 else 0) - 13, KERUDUNG["back"], H.human_key(JUBAH))
    if d != 1 and f < 4:       # pita kabung di lengan
        c.px([(6, 18), (7, 18)] if d == 0 else [(11, 18), (12, 18), (13, 18)], "white", 5)


def hampa(c, f):
    """Bayang Hampa: sisa rindu tanpa wajah, memintal benang di antara dua tangan panjang."""
    p = (f % 4) / 4 if f < 4 else .25
    hop = (0, -1, -1, 0)[f] if f < 4 else 0
    dx = {4: -2, 5: 3}.get(f, 0)
    w = math.sin(p * TAU)
    x, y = 14 + dx, 12 + hop
    for ox, h, ww, k in ((-4, 14, 3.2, 2), (4, 13, 3, 5), (0, 17, 5.4, 3)):      # ujung jubah mengabut ke bawah
        m = H.C(32, 32)
        H.flame(m, 16, 26, ww, h, (p + k * .3) % 1, ramp="hampa", seed=k, bands=(.02, .3, .6), glow=False, cell=3.4)
        up = m.r[::-1] >= 0
        sh = H.shift(up, int(y + 1), int(x + ox - 16))
        c.paint(sh, "hampa", H.shift(m.i[::-1], int(y + 1), int(x + ox - 16)), line=0)
    c.tube([(x, y + 3), (x - 1 - w, y + 9), (x - 3 + w, y + 14)], [6, 4.4, 1.6], "hampa", dim=1, top=4)
    t = np.clip((c.Y - y - 5) / 14, 0, 1)
    sobek = 2.4 * np.sin(c.X * 1.5 + p * TAU) * t
    c.r[(np.abs(c.X - (x - 3.4 * t + 2 * w * t)) > 8 * (1 - t) ** .75) | (c.Y + sobek > y + 18.5)] = -1
    # tudung kosong
    c.tube([(x - 2, y - 6), (x, y - 2), (x + .6, y + 1)], [3.4, 5.6, 5.4], "hampa", top=4)
    c.poly([(x - 5, y - 6), (x - 7.5, y - 10 + w), (x - 1, y - 8.4)], "hampa", idx=3, line=0)
    c.ell(x + 2.4, y - .6, 3.6, 4.4, "hampa", dim=9)
    c.px([(x + 1, y - 2), (x + 4, y - 2)], "benang", 5); c.px([(x + 1, y - 1), (x + 4, y - 1)], "benang", 3)
    c.seg((x + 1, y), (x + 1, y + 2), "benang", 2)       # air mata cahaya
    if f < 4: a, b = (x + 9, y + 2 + w), (x + 5, y + 8 - w)
    elif f == 4: a, b = (x + 10, y - 5), (x + 10, y + 5)
    else: a, b = (x + 12, y - 1), (x + 11, y + 4)
    for (hx, hy), s in ((b, 1), (a, 0)):
        c.tube([(x + 2, y + 3), ((x + hx) / 2 + 1, max(y + 5, hy) + (1 if s else -1)), (hx, hy)], [2, 1.3, .9], "hampa", dim=-s)
        for q in (-1, 0, 1): c.px([(hx + 1, hy + q)], "hampa", 5)
    if f != 5:
        for t in np.linspace(0, 1, 10): c.px([(a[0] + (b[0] - a[0]) * t + 1.5 + 2.6 * math.sin(t * math.pi), a[1] + (b[1] - a[1]) * t)], "benang", 5 if int(t * 9) % 3 else 3, glow=True)
    else:
        for t in range(5): c.px([(min(31, a[0] + 1 + t), a[1] + 2 + (t % 2))], "benang", 5 if t % 2 else 3, glow=True)
    for k in range(3):       # serpih melayang
        e = (p + k / 3) % 1
        c.px([(4 + k * 9 + dx, 30 - e * 9)], "benang", 4 - int(e * 3), glow=True)


def patung(c, f):
    """Patung Bintang: penjaga marmer berhalo emas, separuh wajahnya pecah dan berisi langit malam."""
    M = "marmer"
    ph = f / 4 * TAU
    dy = -(f % 2) if f < 4 else (1 if f == 4 else 3)
    dx = {4: -2, 5: 2}.get(f, 0)
    sw = math.cos(ph) if f < 4 else 0
    x, y = 19 + dx, 18 + dy
    # halo
    hx, hy = x + 1 + dx * .4, y - 8 + (1 if f == 5 else 0)
    r = np.hypot(c.X - hx, c.Y - hy)
    c.paint((r < 9.4) & (r > 7.2), "gold", np.where(c.X + c.Y < hx + hy - 3, 5, np.where(c.X > hx + 3, 2, 3)))
    for k in range(9):
        a = k / 9 * TAU - math.pi / 2
        c.seg((hx + math.cos(a) * 9, hy + math.sin(a) * 9), (hx + math.cos(a) * 11.4, hy + math.sin(a) * 11.4), "gold", 4 if k in (7, 8, 0, 6) else 3)
    # kaki
    for far, sx, p in ((1, 4, -1), (0, -4, 1)):
        fx = x + sx - sw * p * 2.4 + (-3.4 * p if f == 5 else 0)
        up = max(0, -math.sin(ph) * p) * 2 if f < 4 else 0
        c.tube([(x + sx * .6, y + 14), (fx, 42 - up)], [3.6, 3], M, dim=far, top=4)
        c.poly([(fx - 4, 46.4 - up), (fx - 3.4, 42 - up), (fx + 3.4, 42 - up), (fx + 5.6, 46.4 - up)], M, idx=np.where(c.Y < 43 - up, 5, np.where(c.X < fx, 4, 3)), dim=far)
        c.seg((fx - 3, 40 - up), (fx + 3, 40 - up), "gold", 3 - far)
    # gada bintang dan lengan: angkat lalu hantam
    if f < 4: ha, hb, head = (x + 9, y + 9 + sw), (x + 12, y + 3 + sw), (x + 13.6, y - 6 + sw)
    elif f == 4: ha, hb, head = (x - 2, y - 9), (x - 5, y - 11), (x - 11, y - 11)
    else: ha, hb, head = (x + 11, y + 13), (x + 13, y + 17), (x + 15, y + 23)
    def lengan(s, h, dim):
        c.tube([(x + s, y + 1), ((x + s + h[0]) / 2 + (2 if f == 4 else -1), (y + 1 + h[1]) / 2 + 2), h], [3.4, 2.8, 2.6], M, dim=dim, top=4)
        c.ell(h[0], h[1], 2.7, 2.7, M, dim=dim)
    lengan(5, hb, 1)
    # rok lempeng
    c.poly([(x - 7, y + 8), (x + 7, y + 8), (x + 9.4 + sw, y + 19), (x + 4, y + 17.4), (x, y + 20), (x - 4, y + 17.4), (x - 9.4 + sw, y + 19)], M, top=4)
    for k in (-4, 0, 4): c.seg((x + k * .8, y + 11), (x + k * 1.2, y + 17), M, 2)
    c.seg((x - 9 + sw, y + 18), (x - 4, y + 16.6), "gold", 4); c.seg((x + 4, y + 16.6), (x + 9 + sw, y + 18), "gold", 3)
    # dada
    c.poly([(x - 9, y - 1), (x - 5, y - 3), (x + 6, y - 3), (x + 9, y), (x + 7, y + 9), (x - 7, y + 9)], M, top=4)
    c.seg((x - 7, y + 9), (x + 6, y + 9), "gold", 3); c.seg((x - 7, y + 8), (x + 2, y + 8), "gold", 4)
    for a, b in (((x + 2, y - 2), (x, y + 2)), ((x, y + 2), (x + 3, y + 4)), ((x + 3, y + 4), (x + 1, y + 7)), ((x, y + 2), (x - 5, y + 4))): c.seg(a, b, "hampa", 1)
    hot = 5 if f in (4, 5) else 4
    c.ell(x + 1, y + 3, 2.4, 2.4, "hampa", dim=1); c.px([(x, y + 2), (x + 1, y + 2), (x, y + 3), (x + 1, y + 3)], "benang", hot)
    c.ell(x - 8, y, 4, 3.4, M, top=5); c.seg((x - 11, y + 2), (x - 6, y + 2), "gold", 3)
    # kepala
    c.tube([(hx, hy + 1), (hx + .6, hy + 4)], [4.8, 4], M, top=4)
    c.poly([(hx - 5, hy - 1), (hx - 4, hy - 5), (hx + 1, hy - 8), (hx + 5, hy - 5), (hx + 5.4, hy - 1)], M, idx=np.where(c.X < hx, 5, 3))
    c.seg((hx - 5, hy - 1), (hx + 5, hy - 1), "gold", 4)
    c.poly([(hx + 1, hy), (hx + 5, hy), (hx + 4.6, hy + 6), (hx + 2, hy + 7), (hx + .6, hy + 4)], "hampa", idx=1, line=0)      # bagian pecah
    c.px([(hx + 3, hy + 2)], "benang", 5); c.px([(hx + 2, hy + 5)], "benang", 3)
    c.seg((hx - 3, hy + 2), (hx - 1, hy + 2), M, 1); c.px([(hx - 1, hy + 5)], M, 1)
    # gada di depan
    c.tube([(ha[0] - (head[0] - ha[0]) * .25, ha[1] - (head[1] - ha[1]) * .25), head], [1.1, 1.1], "gold")
    c.ell(head[0], head[1], 4, 4, M, line=2, top=5)
    for k in range(6):
        a = k / 6 * TAU + .3
        c.tube([(head[0] + math.cos(a) * 3, head[1] + math.sin(a) * 3), (head[0] + math.cos(a) * 5.4, head[1] + math.sin(a) * 5.4)], [1.2, .5], "gold", line=0)
    lengan(-6, ha, 0)
    for x0, y0 in ((x - 8, y - 3), (x - 9, y - 2), (x - 5, y + 12), (x - 6, y + 13)): c.px([(x0, y0)], "rumput", 4)
    if f == 5: c.px([(34, 45), (37, 43), (29, 46), (39, 40), (38, 46)], M, 4)


# ---- Arga, 40x48: 3 arah x 8 kolom (0-3 jalan, 4 ancang, 5 tebas, 6 menarik benang, 7 ragu/tumbang)
KEPALA_ARGA = {      # disanggul dengan mahkota perak kecil, belah tengah, sisanya tergerai ke punggung
    "front": [".....cd.....", "....bcdb....", "....xgGx....", "...bcddcb...", "..bcdbbdcb..", ".bcdbssbdcb.", ".bdbssssbdb.", ".cbsssssrbc.", ".cbEEssEEbb.", ".cseessesrb.", "..qsssssrq..", "..qssrrsrq..", "...qrmmrq...", "....qrrq...."],
    "back": [".....cd.....", "....bcdb....", "....xgGx....", "...bcddcb...", "..bcdddccb..", ".bcdddcdccb.", ".bcddcdcccb.", ".bcdcdcdccb.", ".bccdcdcbcb.", ".bccdcccbbb.", "..bcdccbcb..", "..bccdccbb..", "..bcccdcbb..", "..bcccccbb.."],
    "side": ["....cd......", "...bcdb.....", "...xgGx.....", "...bcddcb...", "..bcdddccb..", ".bcdddccsb..", ".bcddccbsss.", ".bcdccbsssss", ".bcdcbqsEEs.", ".bcdcbqsess.", "..bccbqrsssr", "..bccb.qrsm.", "...bcb.qrrq.", "...bcb.qr..."],
}
ARGA = dict(hair="hair", robe="black", trim="perak", sash="hampa", steel="perak")


def lengan_arga(c, a, b, dim=0, wide=3.6):
    """Lengan jubah lebar menjuntai dari bahu a ke tangan b."""
    dx, dy = b[0] - a[0], b[1] - a[1]
    n = math.hypot(dx, dy) or 1
    c.tube([a, b], [2.2, 2.4], "black", dim=dim, top=4)
    c.poly([(b[0] - dx / n * 6, b[1] - dy / n * 6), (b[0] + 1, b[1] - 1), (b[0] + 1.4, b[1] + 2), (b[0] - dx / n * 1.5, b[1] + wide + 3), (b[0] - dx / n * 5, b[1] + wide)], "black", line=1, dim=dim, top=4)
    c.seg((b[0] + 1.2, b[1] - 1), (b[0] - dx / n * 1.5, b[1] + wide + 2.4), "perak", 3 - dim)
    c.px([(b[0] + dx / n * 2, b[1] + dy / n * 2), (b[0] + dx / n * 2, b[1] + dy / n * 2 - 1), (b[0] + dx / n * 3, b[1] + dy / n * 3 - 1)], "skin", 4 - dim)


def pedang(c, a, b):
    n = math.hypot(b[0] - a[0], b[1] - a[1]); ux, uy = (b[0] - a[0]) / n, (b[1] - a[1]) / n
    c.tube([a, b], [1.3, .9], "perak", line=1)
    c.seg((a[0] + ux * 2, a[1] + uy * 2), b, "benang", 5)
    c.tube([(a[0] - uy * 2.4, a[1] + ux * 2.4), (a[0] + uy * 2.4, a[1] - ux * 2.4)], .8, "gold", line=0)
    c.tube([a, (a[0] - ux * 3.6, a[1] - uy * 3.6)], .9, "hampa", line=0)


def tarik(c, x, y, s):
    """Helai benang dari jari."""
    for k in range(3):
        for t in range(7): c.px([(x + s * t, y - 2 + k * 2 + (k - 1) * t * .5)], "benang", 5 if (t + k) % 3 else 3, glow=True)


def arga(c, d, f):
    walk = f < 4
    bob = (0, -1, 0, -1)[f] if walk else 0
    sw = (1, 0, -1, 0)[f] if walk else 0
    lag = (1, 0, -1, 0)[(f - 1) % 4] if walk else (2 if f == 5 else 0)
    x, y, hem = 20, 20 + bob, 45
    key = H.human_key(ARGA) | {"E": ("hair", 0), "e": ("perak", 2), "m": ("skin", 1), "g": ("perak", 3), "G": ("perak", 5), "x": ("hair", 2)}
    if f == 7:      # berlutut satu kaki, kepala tertunduk, pedang jadi tongkat
        y = 27
        c.poly([(x - 5, y + 4), (x + 5, y + 4), (x + 12, hem), (x + 5, hem + 1), (x - 6, hem + 1), (x - 13, hem)], "black", top=4)
        c.seg((x - 12, hem), (x + 11, hem), "perak", 3)
        c.poly([(x - 6.4, y + 1), (x + 6.4, y + 1), (x + 5, y + 10), (x - 5, y + 10)], "black", top=4)
        s = 1 if d != 1 else -1
        pedang(c, (x + 10 * s, y + 2), (x + 10 * s, hem + 1))
        lengan_arga(c, (x - 6, y + 3), (x - 8, y + 11)); lengan_arga(c, (x + 6 * s, y + 3), (x + 9 * s, y + 3), wide=3)
        c.stamp(x - 6 + (2 if d == 2 else 0), y - 9, KEPALA_ARGA[("front", "back", "side")[d]], key | {"E": ("skin", 4), "e": ("hair", 1)})
        if d == 1: c.poly([(x - 5, y + 3), (x + 5, y + 3), (x + 3, y + 15), (x, y + 17), (x - 4, y + 14)], "hair", top=4)
        return
    if d < 2:
        if d == 0: c.poly([(x - 5, y - 6), (x + 5, y - 6), (x + 8.6 + lag, y + 7), (x + 5, y + 5), (x - 5, y + 5), (x - 8.6 + lag, y + 7)], "hair", top=3)
        for s in (-1, 1): c.ell(x + s * 3 + sw * s * .5, hem - max(0, s * sw) * 1.4, 2.4, 1.7, "hampa", top=4)
        fl = 4 if f == 5 else 2.4 if f == 6 else 0
        c.poly([(x - 4.6, y + 8), (x + 4.6, y + 8), (x + 9 + fl + lag, hem - 2 - fl * .5), (x + 5.4 + lag, hem), (x + 1.6 + lag, hem - 1.4), (x - 2 + lag, hem + .4), (x - 5.6 + lag, hem - 1), (x - 9 - fl + lag, hem - 1.6 - fl * .5)], "black", top=4)
        for k in (-4, 4): c.seg((x + k * .7, y + 12), (x + k * 1.5 + lag, hem - 2), "black", 1)
        c.seg((x, y + 10), (x + lag, hem - 2), "perak", 3); c.seg((x + 1, y + 10), (x + 1 + lag, hem - 2), "hampa", 3)
        c.seg((x - 8 - fl * .6 + lag, hem - 2), (x + 8 + fl * .6 + lag, hem - 2), "perak", 2)
        c.poly([(x - 7.4, y + 1.4), (x - 4, y - 1), (x + 4, y - 1), (x + 7.4, y + 1.4), (x + 5, y + 10), (x - 5, y + 10)], "black", top=4, line=0)
        if d == 0:
            for k in range(6): c.px([(x - 4 + k * .8, y + k), (x + 4 - k * .8, y + k)], "perak", 4)
            c.px([(x - 1, y), (x, y), (x - 1, y + 1), (x, y + 1), (x - 1, y + 2)], "skin", 3)
        c.poly([(x - 5, y + 8), (x + 5, y + 8), (x + 5, y + 10.4), (x - 5, y + 10.4)], "hampa", top=5, line=0); c.px([(x - 1, y + 8), (x, y + 8), (x - 1, y + 9), (x, y + 9)], "benang", 4)
        c.seg((x + 2, y + 11), (x + 3 + lag, y + 18), "hampa", 4)
        dep = 1 if d == 0 else -1
        if walk:
            lengan_arga(c, (x - 6, y + 2.6), (x - 9, y + 11 - sw)); lengan_arga(c, (x + 6, y + 2.6), (x + 9, y + 11 + sw))
        elif f == 4:
            pedang(c, (x + 10, y - 4), (x + 6, y - 18)); lengan_arga(c, (x + 6, y + 2), (x + 9, y - 2)); lengan_arga(c, (x - 6, y + 2.6), (x - 10, y + 9))
        elif f == 5:
            lengan_arga(c, (x + 6, y + 2.6), (x + 11, y + 6)); lengan_arga(c, (x - 6, y + 2.6), (x - 7, y + 9)); pedang(c, (x - 7, y + 12), (x - 15, y + 23)) if d == 0 else pedang(c, (x - 8, y + 6), (x - 17, y - 6))
        else:
            for s in (-1, 1): lengan_arga(c, (x + s * 6, y + 2.4), (x + s * 13, y - 1)); tarik(c, x + s * 15, y - 2, s * .6)
        c.stamp(x - 6, y - 14, KEPALA_ARGA["front" if d == 0 else "back"], key)
        if d == 0:
            for s in (-1, 1): c.seg((x + s * 4.6 - .5, y - 5), (x + s * 5.4 - .5 + lag * .5, y + 4), "hair", 4 if s < 0 else 2)
            c.px([(x - 5, y - 8), (x - 5, y - 7), (x - 5, y - 6), (x - 5, y - 4), (x - 5, y - 3), (x - 6, y - 1)], "perak", 4)      # uban
        else:
            c.poly([(x - 5, y - 2), (x + 5, y - 2), (x + 4.4 + lag, y + 12), (x + 1 + lag, y + 15), (x - 4 + lag, y + 12)], "hair", top=4)
            c.seg((x - 2, y), (x - 2 + lag, y + 11), "perak", 3)
        return
    lean = {4: -1.6, 5: 3, 6: -.6}.get(f, 0)
    tx = x + lean - (3 if f == 5 else 0)
    st = 5 if f == 5 else 2 if f == 4 else 0
    for n, lx in enumerate((-3 * sw - st, 3 * sw + st)): c.tube([(x + lx, hem - 5), (x + lx + 1.4, hem - .4)], [1.8, 1.7], "hampa", dim=1 - n, top=4)
    if f == 6: lengan_arga(c, (tx + 2, y + 2), (tx + 11, y - 5), dim=1); tarik(c, tx + 13, y - 6, .8)
    elif f == 5: lengan_arga(c, (tx, y + 2), (tx - 8, y + 5), dim=1)
    else: lengan_arga(c, (tx + 1, y + 2), (tx + 3 - sw * 4, y + 10), dim=1)
    w = abs(sw) * 1.4 + st * .8
    c.poly([(tx - 4, y + 7), (tx + 4, y + 7), (x + 6 + w, hem - 1.6), (x + 2, hem), (x - 1 - lag, hem - 1.4), (x - 5, hem), (x - 9 - w - abs(lag) * 2, hem - 2 - abs(lag) - st * .6)], "black", top=4)
    c.seg((tx + 2, y + 11), (x + 4 + w * .6, hem - 2), "perak", 3); c.seg((tx - 1, y + 11), (x - 3 - w * .5, hem - 2), "black", 1)
    c.seg((x + 5 + w, hem - 2), (x - 8 - w, hem - 2 - st * .5), "perak", 2)
    c.poly([(tx - 5, y), (tx + 4, y - .6), (tx + 4.6, y + 9), (tx - 4, y + 9)], "black", top=4, line=0)
    c.seg((tx + 3, y), (tx + 2, y + 7), "perak", 4)
    c.poly([(tx - 4.4, y + 8), (tx + 4.4, y + 8), (tx + 4.4, y + 10.4), (tx - 4.4, y + 10.4)], "hampa", top=5, line=0); c.px([(tx + 2, y + 8), (tx + 3, y + 8)], "benang", 4)
    b = abs(lag) + (4 if f == 5 else 1)
    c.tube([(tx - 3, y - 4), (tx - 5 - b * .5, y + 4), (tx - 5 - b * 1.4, y + 13 - (4 if f == 5 else 0))], [2.6, 2.4, .8], "hair", top=4)
    c.seg((tx - 3, y - 2), (tx - 5 - b * .8, y + 7), "perak", 3)
    c.stamp(tx - 6, y - 14 + (1 if f == 5 else 0), KEPALA_ARGA["side"], key)
    if walk: lengan_arga(c, (tx - 1, y + 2.6), (tx - 1 + sw * 4, y + 11))
    elif f == 4: pedang(c, (tx - 9, y + 1), (tx - 13, y - 14)); lengan_arga(c, (tx - 1, y + 2.6), (tx - 7, y + 2.6))
    elif f == 5: pedang(c, (tx + 10, y + 5), (39, y + 6)); lengan_arga(c, (tx, y + 2.6), (tx + 7, y + 5))
    else: lengan_arga(c, (tx, y + 2.6), (tx + 10, y + 3)); tarik(c, tx + 13, y + 3, .8)


def npc_melati(c, f):
    """Gadis cahaya: gaun putih memudar jadi kelopak di bawah lutut, melati di rambut."""
    st = dict(robe="kelopak", trim="gold", sash="rumput", hair="perak")
    y = 13 + f
    x = 12
    c.tube([(x - 4.6, y - 5), (x - 6.4, y + 4), (x - 6 - f, y + 12)], [2, 1.8, .6], "perak", top=5); c.tube([(x + 4.6, y - 5), (x + 6.2, y + 4), (x + 6.4 + f, y + 11)], [2, 1.8, .6], "perak", top=4)
    c.poly([(x - 3.6, y + 1), (x + 3.6, y + 1), (x + 3.6, y + 6), (x + 6.4, y + 13), (x + 4, y + 12), (x + 1.4, y + 15), (x - 1, y + 12.4), (x - 3.6, y + 14.6), (x - 6.6, y + 12.6), (x - 3.6, y + 6)], "kelopak", top=5)
    for k in (-2, 2): c.seg((x + k, y + 8), (x + k * 1.6, y + 12), "kelopak", 2)
    c.poly([(x - 3.6, y + 5), (x + 3.6, y + 5), (x + 3.6, y + 7), (x - 3.6, y + 7)], "rumput", top=5, line=0); c.seg((x + 1, y + 7), (x + 2, y + 11), "rumput", 4)
    c.px([(x - 2, y + 1), (x - 1, y + 2), (x, y + 3), (x + 2, y + 1), (x + 1, y + 2)], "gold", 4)
    for s in (-1, 1): H.arm(c, (x + s * 3.8, y + 2), (x + s * 2.4, y + 7.4), st, wide=2)
    c.ell(x - .5, y + 8.6, 1.6, 1.4, "gold"); c.px([(x - 1, y + 7), (x, y + 7), (x - 2, y + 8), (x + 1, y + 8)], "kelopak", 5)       # setangkai melati
    c.stamp(x - 6, y - 12, ["....bccb....", "...bcddcb...", "..bcddddcb..", ".bcdddcdccb.", ".bcddcdcccb.", ".bcdsccsrcb.", ".bcssssssbb.", ".bcsEssEsbb.", ".bcsessesbb.", ".bbtssssrbb.", ".bcbssmsbcb.", ".bcb.qr.bcb.", ".bc..qr..cb."],
            H.human_key(st) | {"E": ("hampa", 2), "e": ("hampa", 3), "s": ("skin", 5), "r": ("skin", 4), "q": ("skin", 3), "t": ("peach", 4), "m": ("peach", 2)})
    for a, b in ((x + 3, y - 10), (x + 5, y - 8)): c.px([(a - 1, b), (a + 1, b), (a, b - 1), (a, b + 1)], "kelopak", 5); c.px([(a, b)], "gold", 4)
    # tubuh menipis ke bawah: titik selang-seling, lalu kelopak lepas
    fade = (c.Y > y + 9) & ((c.X.astype(int) + c.Y.astype(int)) % 2 == 0) | (c.Y > y + 13)
    c.a[c.Y > y - 13] = 226; c.a[(c.Y > y + 9)] = 170; c.r[fade] = -1
    for a, b, v in ((7, 27, 5), (13, 29, 4), (17, 26, 5), (10, 30, 3), (19, 29, 4), (4, 23, 4)): c.px([(a + f, b - f), (a + 1 + f, b - f)], "kelopak", v, glow=True)
    c.glow[c.Y > y + 11] = True


def npc_arga(c, f):
    """Arga sesudah pulang: jubah abu-abu kekecilan pinjaman, rambut diikat, teko di tangan."""
    st = dict(robe="grey", trim="bone", sash="brown", hair="black")
    x, y = H.npc_base(c, f, st)
    H.arm(c, (x - 4.6, y + 2), (x - 3, y + 7.4), st); H.arm(c, (x + 4.6, y + 2), (x + 4, y + 7), st)
    c.ell(x + 1, y + 8, 3.4, 2.8, "perak"); c.px([(x, y + 5), (x + 1, y + 5)], "perak", 5); c.tube([(x + 4, y + 8), (x + 6.4, y + 6)], .7, "perak", line=1)
    c.stamp(x - 6, y - 13, ["....bcdb....", "....cddc....", "...bnNNnb...", "...bcddcb...", "..bcdddccb..", ".bcddcdcccb.", ".bcdscccrcb.", ".bcssssssbb.", ".bcsEssEsbb.", ".bbsessesb..", "..bqssrrqb..", "...bqmmqb...", ".....qrq...."], H.human_key(st) | {"n": ("brown", 3), "N": ("brown", 4)} | {"m": ("skin", 2)})
    c.px([(x - 5, y - 6), (x - 5, y - 5), (x - 4, y - 8)], "perak", 4)
    for k in range(2): c.px([(x + 7 + (f + k) % 2, y + 4 - k * 2)], "white", 5, glow=True)       # uap teh


def npc_murid(c, f):
    """Anak delapan tahun, jubah kebesaran, satu kaki kesemutan diangkat."""
    st = dict(robe="white", trim="teal", sash="teal", hair="hair")
    y, x = 20 + f, 12
    c.ell(x - 2, 29.8, 1.8, 1.3, "black", top=4); c.ell(x + 3, 29.6 - f * 1.5, 1.8, 1.3, "black", top=4)
    c.poly([(x - 3.6, y + .6), (x + 3.6, y + .6), (x + 5, 28.6), (x + 2, 29), (x, 28.4), (x - 2, 29), (x - 5, 28.6)], "white", top=4)
    c.seg((x - 4.6, 28), (x + 4, 28), "teal", 3); c.px([(x - 2, y + 1), (x - 1, y + 2), (x, y + 3), (x + 2, y + 1), (x + 1, y + 2)], "teal", 3)
    c.poly([(x - 3.6, y + 4), (x + 3.6, y + 4), (x + 3.6, y + 5.6), (x - 3.6, y + 5.6)], "teal", top=4, line=0)
    for s in (-1, 1): H.arm(c, (x + s * 3.6, y + 2), (x + s * 5.4, y + 4.6 - f * (s > 0)), st, wide=2)
    c.stamp(x - 7, y - 11, ["..bcb....bcb..", ".bcdcb..bcdcb.", ".bccbbccbbccb.", "..bbcddddcbb..", "...cddddccb...", "..bcddcdccba..", "..bcdscsrcba..", "..bcssssssba..", "..bsEEssEEsa..", "..bseessees...", "...tssssst....", "....qsmsq....."],
            H.human_key(st) | {"t": ("peach", 3), "m": ("skin", 1)})
    if f: c.px([(x + 7, 27), (x + 8, 25), (x + 7, 24)], "gold", 5, glow=True)       # kesemutan


def ikon_benang(c, f=0):
    """Benang Langit: segulung nadi pada gelendong gading, ujungnya melayang."""
    c.tube([(6.5, 20), (17.5, 5)], 1.3, "bone")
    c.ell(7, 19.4, 2.4, 2.4, "gold"); c.ell(17, 5.6, 2.2, 2.2, "gold")
    c.tube([(9, 16.4), (12, 12.4), (15, 8.6)], [3.2, 5, 3], "benang", top=5)
    for k in range(-3, 4):
        a, b = 12 + k * 1.05, 12.4 - k * 1.4
        r = 4.4 - abs(k) * .5
        c.seg((a - r * .8, b - r * .6), (a + r * .8, b + r * .6), "benang", 2 if k % 2 else 4)
    c.tube([(16, 12), (20, 13), (19, 17), (22, 20)], .7, "benang", line=1); c.px([(22, 20)], "benang", 5)
    c.px([(4, 5), (20, 21), (7, 9)], "benang", 5, glow=True)


def lembar(n, w, h, k, fn, rows=1): return lambda: H.sheet(n, w, h, k, fn, rows)


TOKOH = {"jubah": lembar("jubah", 24, 32, 8, lambda c, f, r: jubah(c, r, f), 3), "hampa": lembar("hampa", 32, 32, 6, hampa), "patung": lembar("patung", 40, 48, 6, patung),
         "arga": lembar("arga", 40, 48, 8, lambda c, f, r: arga(c, r, f), 3), "npc_melati": lembar("npc_melati", 24, 32, 2, npc_melati), "npc_arga": lembar("npc_arga", 24, 32, 2, npc_arga),
         "npc_murid": lembar("npc_murid", 24, 32, 2, npc_murid), "ikon_benang": lembar("ikon_benang", 24, 24, 1, ikon_benang)}
if __name__ == "__main__":
    main(sys.argv[1:])
