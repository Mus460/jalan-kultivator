"""Seni Gurun Tulang Naga. `python tools/peta_pasir.py [nama ...]` menulis PNG ke game/art.
Cahaya kiri atas, warna dari ramp enam anak tangga di bawah; bentuk besar diberi relief dari jarak ke tepi topengnya."""
import math
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
import palette

palette.RAMP.update({k: palette._r(v) for k, v in {
    "pasir":  "6b3d3a a8653f d3965a e9bd74 f6d999 fff0c4",
    "garam":  "5c5474 9890ae c6bccd e7dfdf f7f2ea ffffff",
    "karat":  "3a1a26 6a2c30 98472f bf6b3e dc9558 f3c587",
    "kubur":  "2c2133 4c3a46 705759 917768 b39a80 d5c09c",
    "tulang": "4e3a4a 87706b bca78e e2d3b0 f7edd0 fffdf0",
    "kaca":   "0c2b3a 13535e 1c8784 47bba4 98e6c6 f0fff4",
    "kering": "4a3530 7c5f38 aa8a45 cfae60 e8d489 f8efc0",
    "palem":  "12302f 1d5241 337a40 5fa347 a0c85a dcea90",
    "kaktus": "123233 1d5548 2f7a57 55a066 93c47c d9e8a4",
    "karang": "4a1e40 883852 c05c62 e38b7a f4bb9a fde4c8",
    "toska":  "102c40 1a5262 28808a 50b0ac 94dac8 dcf7e6",
    "cacing": "1e1a33 3a3557 5c587c 857f9c b3a9b2 e2d6c8",
}.items()})
import make_chars as K      # noqa: E402  (setelah ramp baru terdaftar)
import make_env as E        # noqa: E402
from palette import ART, ramp, line_of   # noqa: E402
from make_env import noise, soft, voronoi, sprinkle, wput, S   # noqa: E402

L = K.L
TAU = math.tau
_cat = K.C.paint


def _paint(c, m, *a, **k):
    c.last = m
    _cat(c, m, *a, **k)


K.C.paint = _paint        # c.last = topeng yang baru dicat, untuk menimpa motif di atasnya


def relief(c, m, rp, R=9, extra=0., seed=1, rough=.0, **k):
    """Isi topeng seperti benda membulat: tinggi = busur dari jarak ke tepi, ditambah `extra`."""
    d = np.minimum(ndi.distance_transform_edt(np.pad(m, 1))[1:-1, 1:-1] / R, 1)
    z = R * np.sqrt(1 - (1 - d) ** 2) + extra + (rough * R * noise(c.w, c.h, 1.4, seed) if rough else 0)
    gy, gx = np.gradient(ndi.gaussian_filter(z, .7))
    n = np.stack([-gx, -gy, np.ones_like(gx)], -1)
    v = (n / np.linalg.norm(n, axis=-1, keepdims=True)) @ L
    c.paint(m, rp, 1 + (v > .12) + (v > .45) + (v > .78) + (v > .95), **k)


def kaki_pasir(c, x, y, rx, ry=4, seed=1):
    """Pasir yang menumpuk di kaki benda."""
    w = noise(c.w, c.h, 2, seed) * 1.0
    d = ((c.X - x) / rx) ** 2 + ((c.Y - y) / ry) ** 2 + (w - .5) * .7
    m = (d < 1) & (c.Y < c.h - .2)
    c.paint(m, "pasir", np.where(c.Y < y - ry * .25, 4, 3), line=1, glow=True)
    c.paint(m & ~np.roll(m, 1, 0), "pasir", 5, line=0, glow=True)


def retak(c, pts, rp="tulang", i=1):
    for a, b in zip(pts, pts[1:]):
        c.seg(a, b, rp, i)


# ================================================================ tanah
def g_pasir():
    c = E.C(S, S)
    E.base(c, 501, [soft("pasir", 3, 2, .22), ramp("pasir")[3], soft("pasir", 3, 4, .45)], [.25, .7], 7)
    w = np.sin(c.Y * 2 * np.pi * 7 / S + np.sin(c.X * 2 * np.pi / S + 1) * 1.9 + np.sin(c.X * 6 * np.pi / S) * .5)     # riak angin
    n = noise(S, S, 5, 509)
    c.px[(w > .9) & (n > .42)] = soft("pasir", 3, 2, .42)
    c.px[(np.roll(w, -1, 0) > .9) & (w <= .9) & (n > .46)] = soft("pasir", 4, 5, .25)

    def f(x, y, r):
        wput(c, x, y, "tulang", 4); wput(c, x + 1, y, "tulang", 3); wput(c, x + 1, y + 1, "pasir", 1)
    sprinkle(c, 3, 3, f)
    return c


def g_oasis():
    c = E.C(S, S)
    E.base(c, 511, [soft("palem", 3, 2, .5), soft("palem", 3, 2, .1), soft("palem", 3, 4, .35)], [.3, .74], 6)
    p = noise(S, S, 5, 515)
    c.px[p > .84] = soft("pasir", 3, 2, .4)
    c.px[(p > .84) & (np.roll(p, 1, 0) <= .84)] = soft("pasir", 2, 1, .2)
    E.blades(c, 512, 30, "palem", 2, 4)
    E.blades(c, 513, 8, "kering", 2, 4)
    return c


def g_ngarai():
    """Tanah merah retak di dasar ngarai."""
    c = E.C(S, S)
    E.base(c, 521, [soft("karat", 3, 2, .6), soft("karat", 3, 2, .15), soft("karat", 3, 4, .3)], [.28, .74], 5)
    k, e, _, _ = voronoi(9, 523)
    m = (e < 1.0) & (noise(S, S, 4, 524) > .45)
    c.px[m] = soft("karat", 2, 1, .4)
    c.px[np.roll(m, 1, 0) & ~m] = soft("karat", 3, 4, .6)

    def f(x, y, r):
        wput(c, x, y, "karat", 5); wput(c, x + 1, y, "karat", 4); wput(c, x, y + 1, "karat", 1); wput(c, x + 1, y + 1, "karat", 1)
    sprinkle(c, 525, 7, f)
    E.blades(c, 526, 5, "kering", 2, 4)
    return c


def g_garam(seed=531):
    """Kerak garam bersegi: petak pucat dengan pematang putih."""
    c = E.C(S, S)
    k, e, dx, dy = voronoi(11, seed, relax=5)
    t = np.random.default_rng(seed).uniform(0, 1, 11)[k] * .7 + noise(S, S, 3, seed + 1) * .5
    pal = [soft("garam", 3, 2, .5), soft("garam", 3, 2, .2), ramp("garam")[3], soft("garam", 3, 4, .5)]
    c.px[:] = np.array(pal, np.uint8)[np.clip((t * 3.4).astype(int), 0, 3)]
    c.a[:] = True
    li = dx * L[0] + dy * L[1]
    r = (e < 2.6)
    c.px[r] = ramp("garam")[4]
    c.px[r & (e < 1.4) & (li > 0)] = ramp("garam")[5]
    c.px[(e >= 2.6) & (e < 4.0) & (li > 1.2)] = soft("garam", 2, 1, .25)     # bayangan jatuh di dalam petak
    c.px[(noise(S, S, 1.1, seed + 3) > .975) & ~r] = ramp("garam")[5]
    return c


def g_kubur():
    """Debu kota terkubur: abu ungu kecokelatan, pecahan ubin dan tulang."""
    c = E.C(S, S)
    E.base(c, 541, [soft("kubur", 3, 2, .6), soft("kubur", 3, 2, .1), soft("kubur", 3, 4, .3)], [.28, .74], 5)

    def f(x, y, r):
        rp, v = [("tulang", 4), ("toska", 3), ("karat", 3), ("kubur", 5)][r.integers(4)]
        wput(c, x, y, rp, v); wput(c, x + 1, y, rp, v); wput(c, x + r.integers(0, 2), y - 1, rp, min(5, v + 1)); wput(c, x, y + 1, "kubur", 1); wput(c, x + 1, y + 1, "kubur", 1)
    sprinkle(c, 542, 9, f)
    k, e, _, _ = voronoi(10, 543)
    c.px[(e < .9) & (noise(S, S, 4, 544) > .6)] = soft("kubur", 2, 1, .4)
    return c


def g_semak():
    c = g_oasis()
    E.blades(c, 552, 34, "kering", 2, 4)
    return c


def ground():
    g = [g_pasir, g_oasis, g_ngarai, lambda: g_garam(571), g_garam, g_kubur, E.g_path, g_dasar, E.g_burnt, E.g_bridge, E.g_lava, g_semak]
    return E.strip([f() for f in g])


def g_dasar():
    c = E.g_seabed()
    c.px[:] = (c.px * .55 + np.array(ramp("pasir")[3]) * .45).astype(np.uint8)
    return c


def paving():
    """Ubin batu pasir kota lama; pasir menutup sebagian."""
    n, w = 230, 256
    c = E.C(w, w)
    row = c.Y // 14
    off = (row % 2) * 11
    col = ((c.X + off) % w) // 22
    k = (row * 37 + col).astype(int)
    ex, ey = (c.X + off) % 22, c.Y % 14
    # 256 tidak habis dibagi 14 dan 22: baris dan lajur terakhir jadi ubin sempit, tetap mulus karena natnya di tepi
    t = np.random.default_rng(9).choice([0, 1, 1, 2, 3], 2000)[k]
    pal = [soft("pasir", 2, 1, .35), soft("pasir", 2, 1, .1), soft("pasir", 2, 3, .35), soft("karat", 4, 3, .3)]
    c.px[:] = np.array(pal, np.uint8)[t]
    c.a[:] = True
    jag = noise(w, w, 1.3, 91)
    nat = (ex < 1) | (ey < 1)
    c.px[(ey == 1) | (ex == 1)] = soft("pasir", 3, 4, .2)
    c.px[(ey == 13) | (ex == 21)] = soft("pasir", 2, 1, .6)
    c.px[nat | (((ex < 2) | (ey < 2)) & (jag > .86))] = soft("pasir", 1, 0, .35)
    crack = np.abs(noise(w, w, 7, 95) - .5) < .012
    c.px[crack & ~nat] = soft("pasir", 1, 0, .1)
    s = noise(w, w, 13, 96) * .75 + noise(w, w, 3, 97) * .25
    m = s > .60
    rip = np.sin(c.Y * 2 * np.pi * 32 / w + np.sin(c.X * 2 * np.pi * 3 / w) * 2) > .86
    c.px[m] = ramp("pasir")[3]
    c.px[m & (s > .72)] = soft("pasir", 3, 4, .4)
    c.px[m & rip & (s > .64)] = soft("pasir", 3, 2, .4)
    c.px[m & ~np.roll(m, 1, 0)] = soft("pasir", 4, 5, .3)
    c.px[~m & np.roll(m, 1, 0)] = soft("pasir", 1, 0, .1)
    return c


def emblem():
    """Mawar angin pelabuhan lama, tatahan di alun-alun kafilah."""
    w, h = 176, 132
    c = E.C(w, h)
    x, y = c.X + .5 - w / 2, (c.Y + .5 - h / 2) * w / h
    r, a = np.hypot(x, y), np.arctan2(y, x)
    c.a[:] = r < 80
    c.px[:] = soft("pasir", 3, 4, .3)
    ring = lambda a0, a1, q: c.px.__setitem__((r >= a0) & (r < a1), q)
    ring(77, 80, soft("pasir", 1, 0, .3)); ring(66, 77, soft("toska", 2, 3, .3)); ring(63, 66, soft("pasir", 4, 5, .4)); ring(61, 63, soft("pasir", 1, 0, .3))
    for q in range(24):
        aa = q * TAU / 24
        m = (np.abs(np.sin(a - aa)) * r < 1) & (np.cos(a - aa) > 0) & (r > 66) & (r < 77)
        c.px[m] = soft("pasir", 4, 5, .2)
    for n, ln, wd, lo, hi in ((8, 40, 11, soft("karat", 3, 2, .3), soft("karat", 4, 5, .2)), (4, 60, 15, soft("toska", 1, 2, .3), soft("toska", 3, 4, .3))):
        for q in range(n):      # jari-jari bintang: separuh gelap, separuh terang
            t = q * TAU / n + (TAU / 8 if n == 8 and False else 0)
            u, v = x * math.cos(t) + y * math.sin(t), -x * math.sin(t) + y * math.cos(t)
            hw = np.where(u < wd, u, (ln - u) * wd / (ln - wd))
            m = (u > 0) & (u < ln) & (np.abs(v) < hw * .62)
            c.px[m & (v < 0)] = hi
            c.px[m & (v >= 0)] = lo
    ring(0, 9, soft("pasir", 1, 0, .3)); ring(0, 7, ramp("gold")[3]); ring(0, 4, ramp("gold")[4])
    lt = noise(w, h, 3, 81)
    m = (lt > .78) & c.a
    c.px[m] = (c.px[m] * .6 + np.array(ramp("pasir")[3]) * .4).astype(np.uint8)
    s = noise(w, h, 7, 83)
    c.a &= ~(s > .80)
    return c


def cliff():
    """Tiga bahan: batu pasir berlapis (biasa), kerak garam, tembok bata kota."""
    W = 128
    out = E.C(W, 96)
    for r in range(3):
        c = E.C(W, 32)
        wob = (noise(W, 32, 6, 600 + r) - .5) * 3
        fine = noise(W, 32, 1.1, 610 + r)
        if r < 2:
            rp = "karat" if r == 0 else "garam"
            yy = c.Y + wob
            band = np.array([4, 3.3, 3, 3.6, 2.4, 2.9, 2.2, 3.2, 2.5, 2, 2.6, 1.8])[np.clip(yy / 2.75, 0, 11).astype(int)]
            v = band + (fine - .5) * .9
            edge = np.floor(yy / 2.75) != np.floor(np.roll(yy, 1, 0) / 2.75)
            v = np.where(edge, v - .9, v)
            for q, x in enumerate((9, 27, 38, 60, 77, 91, 112)):          # rekahan tegak
                a, b = ((3, 17), (11, 31), (6, 24))[q % 3]
                for y in range(a, b):
                    v[y, (x + y // 7) % W] = .9
                    v[y, (x + 1 + y // 7) % W] += .7
            c.put(np.ones((32, W), bool), rp, np.clip(v, 0, 4.4))
        else:
            row = c.Y // 6
            bx = (c.X + (row % 2) * 8) % 16
            tone = np.random.default_rng(6).uniform(-.5, .5, 500)[(row * 11 + ((c.X + (row % 2) * 8) % W) // 16).astype(int)]
            v = 3.2 + tone - c.Y / 32 * .8 + (fine - .5) * .7
            v = np.where(c.Y % 6 == 0, v + .9, v)
            v = np.where((c.Y % 6 == 5) | (bx == 15), .9, v)
            c.put(np.ones((32, W), bool), "kubur", np.clip(v, 0, 4.6))
            for x in (20, 84):                            # jendela buta berbingkai toska
                c.rect(x, 9, 12, 16, "toska", 2); c.rect(x + 1, 9, 10, 1, "toska", 4); c.rect(x + 2, 11, 8, 14, "kubur", 0); c.rect(x + 2, 20, 8, 5, "pasir", 2)
        out.blit(c, 0, r * 32)
    return out


# ================================================================ tumbuhan & benda kecil
def kurma(c, x, y0, tip, seed, n=9, ln=17, dates=False):
    """Pohon kurma: batang bersisik miring, mahkota pelepah melengkung."""
    rng = np.random.default_rng(seed)
    tx, ty = tip
    for y in range(y0, ty, -1):
        t = (y0 - y) / (y0 - ty)
        mx = x + (tx - x) * t ** 1.6
        w = 5 - 2 * t + (t < .08) * 2
        for q in range(int(round(mx - w / 2)), int(round(mx + w / 2))):
            u = (q + .5 - mx) / (w / 2)
            v = 3.2 - u * 1.3 - ((y + (q > mx)) % 3 == 0) * 1.2
            c.dot(q, y, "bark", max(1, v + .5))
    fr = []
    for k in range(n):
        a = math.pi * (1.08 * k / (n - 1) - .04) + rng.normal(0, .06)
        fr.append((a, ln * rng.uniform(.85, 1.05)))
    fr.sort(key=lambda q: -abs(q[0] - math.pi / 2))
    for a, l in [(q, l * .8) for q, l in fr[::2]] + fr:
        px, py = tx, ty
        for i in range(int(l)):
            t = i / l
            px, py = tx + math.cos(a) * l * t, ty - math.sin(a) * l * .62 * t + 13 * t * t * (.55 + .45 * abs(math.cos(a)))
            hi = 4 if math.cos(a) < .25 else 3
            c.dot(px, py, "palem", hi)
            c.dot(px + 1, py, "palem", hi)
            d = 1 + round(4.4 * math.sin(min(1, t * 1.05 + .12) * 3.05))
            for j in range(1, d + 1):          # helai daun menggantung
                if (i + j) % 4 != 3:
                    c.dot(px + (j // 2) * (1 if math.cos(a) > 0 else -1), py + j, "palem", max(1, hi - 1 - (j > d * .55)))
        c.dot(px, py, "palem", 5)
    if dates:
        for sx in (-4, 0, 4):
            for q in range(5):
                c.dot(tx + sx + rng.integers(-1, 2), ty + 3 + q, "fire" if q % 2 else "cloth_r", 3)
                c.dot(tx + sx + rng.integers(-1, 2), ty + 4 + q, "cloth_r", 2)


def tree_oak():
    o = []
    for i, (x, tip) in enumerate((((22), (27, 17)), ((27), (21, 14)), ((24), (24, 20)))):
        c = E.C(48, 56)
        if i == 2:
            kurma(c, 17, 53, (14, 27), 8, 7, 12)
            kurma(c, 27, 54, (31, 17), 9, 9, 15)
        else:
            kurma(c, x, 54, tip, 3 + i, 9 + i, 18)
        o.append(c.outline())
    return E.strip(o)


def tree_peach():
    o = []
    for i, (x, tip) in enumerate(((26, (22, 16)), (22, (26, 19)), (24, (23, 13)))):
        c = E.C(48, 56)
        kurma(c, x, 54, tip, 20 + i, 10, 17, True)
        o.append(c.outline())
    return E.strip(o)


def batang_kaktus(c, pts, r, rp="kaktus"):
    """Ruas kaktus: rusuk tegak berselang terang dan gelap, duri pucat."""
    c.tube(pts, r, rp, top=4)
    m = c.r == K.NAMES.index(rp)
    c.i[m & ((c.X.astype(int)) % 3 == 0)] -= 1
    c.i[:] = np.clip(c.i, 0, 5)


def tree_pine():
    im = np.zeros((60, 120, 4), np.uint8)
    for i in range(3):
        c = K.C(40, 60)
        if i == 0:
            batang_kaktus(c, [(28, 41), (32, 40), (32.5, 26)], [2.4, 2.8, 2.6]); batang_kaktus(c, [(12, 35), (8, 34), (7.5, 20)], [2.4, 2.8, 2.6]); batang_kaktus(c, [(20, 57), (20, 12)], [5, 4.6])
        elif i == 1:
            batang_kaktus(c, [(27, 34), (31, 33), (31.5, 21)], [2.2, 2.6, 2.4]); batang_kaktus(c, [(20, 57), (20.5, 16)], [4.8, 4.2]); batang_kaktus(c, [(17, 44), (11, 43), (10.5, 33)], [2.2, 2.6, 2.4])
        else:
            for x, y, a, b in ((20, 51, 7, 6.6), (12, 41, 5.4, 6), (28, 40, 5.6, 6.2), (21, 33, 5, 6), (31, 30, 4, 4.8)):
                c.ell(x, y, a, b, "kaktus", top=4)
            rng = np.random.default_rng(4)
            for _ in range(26):
                x, y = rng.integers(7, 35), rng.integers(26, 56)
                if c.r[y, x] >= 0: c.px([(x, y)], "tulang", 4)
        rng = np.random.default_rng(i)
        if i < 2:
            for y in range(14, 55, 4):
                for x in (17, 22):
                    if c.r[y, x] >= 0: c.px([(x + y // 4 % 2, y)], "tulang", 4)
        for x, y in (((20, 11), (32, 24)), ((20, 14), (10, 32)), ((21, 26), (31, 25)))[i]:    # bunga
            c.ell(x, y, 2.4, 2, "karang"); c.px([(x - 1, y - 1)], "gold", 4)
        im[:, i * 40:i * 40 + 40] = c.out()
    return Image.fromarray(im)


def tree_snowpine():
    """Terumbu karang yang membatu: kipas, tanduk, dan otak."""
    im = np.zeros((60, 120, 4), np.uint8)
    for i in range(3):
        c = K.C(40, 60)
        rng = np.random.default_rng(60 + i)

        def cab(x, y, a, l, w, d):
            ex, ey = x + math.cos(a) * l, y + math.sin(a) * l
            c.tube([(x, y), (ex, ey)], [w, w * .72], "karang", line=1, top=4)
            if d == 0:
                c.ell(ex, ey, w * .95 + .4, w * .95 + .4, "karang", line=0); c.px([(ex - .5, ey - .7)], "karang", 5)
                return
            for s in ((-1, 1) if d < 3 else (-1, 0, 1)):
                cab(ex, ey, a + s * rng.uniform(.32, .6), l * rng.uniform(.68, .88), w * .74, d - 1)
        if i < 2:
            cab(20, 57, -1.57 + (.1 if i else -.08), 13 - i * 2, 3.6, 3)
        else:
            m = ((c.X - 20) / 17) ** 2 + ((c.Y - 46) / 13) ** 2 < 1
            m &= c.Y < 58
            relief(c, m, "karang", 12, top=4)
            w = np.sin(c.X * .9 + 3 * np.sin(c.Y * .35)) + np.sin(c.Y * .8 + 2.4 * np.sin(c.X * .3))
            c.i[m & (np.abs(w) < .32)] -= 1
            c.i = np.clip(c.i, 1, 5)
            cab(27, 37, -1.3, 8, 2.4, 2); cab(12, 37, -1.8, 6, 2, 1)
        kaki_pasir(c, 20, 57.5, 11, 2.6, 5 + i)
        im[:, i * 40:i * 40 + 40] = c.out()
    return Image.fromarray(im)


def tree_dead():
    o = []
    for i in range(3):          # akasia mati: payung ranting datar
        rng = np.random.default_rng(191 + i * 7)
        c = E.C(40, 48)
        E.trunk(c, 20, 22, 46, 3, 5, rng, "kubur", bend=[2.5, -3, 1.5][i])
        for a, l in ((-2.6, 13), (-2.0, 11), (-1.2, 11), (-.55, 13)):
            E.branch(c, 20 + [1, -2, 1][i], 26, a + rng.normal(0, .12), l, 2.6, rng, "kubur")
        c.a[:1] = c.a[:, :1] = c.a[:, -1:] = False
        o.append(c.outline())
    return E.strip(o)


def tree_bamboo():
    """Semak tamariska tinggi: sapu ranting keemasan."""
    o = []
    for i in range(3):
        rng = np.random.default_rng(170 + i)
        c = E.C(32, 56)
        for k in rng.permutation(46):
            s = (k / 45 - .5) * 2
            h = rng.uniform(20, 36) * (1 - .35 * abs(s))
            v = rng.choice([2, 3, 3, 4]) + (s < 0) * .6
            for q in range(int(h)):
                t = q / h
                x, y = 16 + s * 3 + s * 11 * t ** 1.4, 54 - q + t * t * 5 * abs(s)
                c.dot(x, y, "bark" if t < .22 else "kering", v - (t < .4) + (t > .85))
                if t > .5 and rng.random() < .35: c.dot(x + rng.choice([-1, 1]), y, "palem" if rng.random() < .3 else "kering", v)
        c.a[:, :1] = c.a[:, -1:] = False
        o.append(c.outline())
    return E.strip(o)


def tengkorak_kecil(c, x, y):
    c.ell(x, y, 5.4, 4.4, "tulang"); c.tube([(x + 3, y + 1.6), (x + 8, y + 3)], [2.8, 2], "tulang", line=0)
    c.ell(x + 2.4, y - .4, 1.5, 1.6, "tulang", line=0, dim=4); c.px([(x + 8, y + 2)], "tulang", 0)
    c.tube([(x - 2, y - 3), (x - 6, y - 6), (x - 7, y - 9)], [1.4, 1, .4], "tulang")


def rock():
    im = np.zeros((20, 72, 4), np.uint8)
    for i in range(3):
        e = E.C(24, 20)
        if i == 0: E.facets(e, 12, 11.5, 10.5, 9.3, 5, "karat", base=3.1)
        elif i == 1:
            E.facets(e, 8.5, 11.5, 7.2, 9, 12, "karat", base=3.1); E.facets(e, 17, 14, 5.6, 5.6, 13, "karat", base=3.1)
        if i < 2: im[:, i * 24:i * 24 + 24] = np.array(e.outline().rgba())
        else:
            c = K.C(24, 20)
            tengkorak_kecil(c, 10, 12)
            c.tube([(3, 17), (9, 18.4)], [1.1, 1.1], "tulang"); c.ell(3, 16.4, 1.5, 1.3, "tulang", line=0); c.ell(3, 18, 1.5, 1.3, "tulang", line=0)
            im[:, 48:] = c.out()
    return Image.fromarray(im)


def ore():
    c = E.C(20, 20)
    E.facets(c, 10, 11, 9.4, 9.5, 21, "karat", base=2.6)
    for x, y, s in ((6, 6, 2), (11, 8, 3), (6, 12, 2), (14, 13, 2), (10, 14, 1), (13, 4, 1)):
        for dy in range(s + 1):
            for dx in range(s + 1):
                if dx + dy <= s and not (dx == s and dy == s): c.dot(x + dx, y + dy, "kaca", 5 if dx + dy == 0 else 4 - dx)
    return c.outline()


def tuft():
    o = []
    for i in range(4):
        rng = np.random.default_rng(230 + i)
        c = E.C(12, 12)
        for x0 in rng.permutation([3, 4, 5, 6, 7, 8]):
            s, h, v = (x0 - 5.5) * .7 + rng.normal(0, .3), rng.integers(5, 10) - abs(x0 - 5.5) * .6, rng.choice([2, 3, 4])
            for k in range(int(h)):
                t = k / h
                c.dot(np.clip(x0 + s * t * t * 2.4, 0, 11), 11 - k, "kering", v - (t < .25) + (t > .7))
        o.append(c)
    return E.strip(o)


def reed():
    c = E.reed()
    g, k = np.array(palette.RAMP["bamboo"], int), np.array(palette.RAMP["palem"], np.uint8)
    for j in range(6): c.px[(c.px == g[j]).all(-1)] = k[j]
    return c


def lantern():
    """Tiang rusuk kecil dengan lentera kaca toska."""
    c = K.C(16, 32)
    c.tube([(5, 30), (3.6, 20), (4.4, 10), (8, 5), (11, 6)], [1.8, 1.6, 1.4, 1.1, .7], "tulang")
    c.px([(4, 24), (3, 17), (4, 12)], "tulang", 2)
    c.seg((11, 7), (11, 9), "gold", 2)
    c.ell(11, 14, 3.8, 4.4, "fire", top=5, dim=-1)
    c.px([(10, 12), (10, 13), (11, 13)], "fire", 5)
    c.poly([(8, 10), (14, 10), (13, 8.6), (9, 8.6)], "toska", idx=3); c.poly([(8, 17.4), (14, 17.4), (13, 19.4), (9, 19.4)], "toska", idx=2)
    c.px([(11, 20), (11, 21), (11, 22)], "karang", 3)
    kaki_pasir(c, 5, 30.6, 4.5, 1.6, 3)
    return Image.fromarray(c.out())


# ================================================================ bangunan
def bezier(p, n=24):
    p = np.array(p, float)
    t = np.linspace(0, 1, n)[:, None]
    while len(p.shape) == 2 or p.shape[1] > 1:
        if len(p.shape) == 2: p = np.repeat(p[None], n, 0)
        p = p[:, :-1] * (1 - t[..., None]) + p[:, 1:] * t[..., None]
    return [tuple(q) for q in p[:, 0]]


def rusuk(w, h, r0, seed, patah=False):
    """Sepasang rusuk melengkung ke dalam; jalan lewat di antaranya."""
    c = K.C(w, h)
    rng = np.random.default_rng(seed)
    for s in (-1, 1):
        X = lambda f: w / 2 + s * f * w
        p = bezier([(X(.385), h - 3), (X(.475), h * .60), (X(.47), h * .10), (X(.22), h * -.01), (X(.055), h * .13)], 30)
        n = 30
        if patah and s > 0: n = 17
        rad = [r0 * (1.12 - .82 * (k / 29) ** 1.3) for k in range(n)]
        c.tube(p[:n], rad, "tulang", top=4)
        for k in range(3, n - 3):                     # alur panjang di sisi dalam dan retak melintang
            x, y = p[k]
            nx, ny = p[k + 1][1] - y, -(p[k + 1][0] - x)
            q = math.hypot(nx, ny) or 1
            o = rad[k] * .42 * (1 if s > 0 else -1)
            if k % 9 != 0: c.px([(x - nx / q * o, y - ny / q * o)], "tulang", 2 if s < 0 else 2)
        for k in rng.choice(np.arange(4, n - 5), 3, False):
            x, y = p[k]
            retak(c, [(x - rad[k] * .8, y - 1), (x - 1, y + 1), (x + rad[k] * .5, y)])
        if n < 30:                                    # ujung patah bergerigi
            x, y = p[n - 1]
            c.poly([(x - rad[-1], y + 1), (x - rad[-1] * .5, y - 3), (x, y), (x + rad[-1] * .6, y - 4), (x + rad[-1], y + 2)], "tulang", idx=4)
            c.px([(x - 1, y + 1), (x, y + 2), (x + 1, y + 1)], "tulang", 1)
        kaki_pasir(c, X(.385), h - 2.6, r0 * 2.1, max(3, r0 * .62), seed + s)
    return Image.fromarray(c.out())


def b_rusuk1(): return rusuk(168, 132, 8.6, 1)
def b_rusuk2(): return rusuk(128, 100, 6.8, 2)
def b_rusuk3(): return rusuk(88, 68, 5, 3)
def b_rusuk4(): return rusuk(168, 124, 8.4, 4, True)


def b_ruas():
    """Ruas ekor: tonjolan tulang punggung dengan taju."""
    c = K.C(40, 32)
    c.poly([(15, 14), (17, 1.5), (22, 3), (26, 14)], "tulang", idx=3); c.seg((17, 3), (15, 13), "tulang", 5); c.seg((22, 5), (24, 13), "tulang", 1)
    c.tube([(10, 19), (2.6, 14)], [3.4, 1.6], "tulang"); c.tube([(30, 19), (37.4, 14)], [3.4, 1.6], "tulang", dim=1)
    c.ell(20, 20, 11, 8, "tulang", top=4); c.ell(20, 21, 5, 4.4, "tulang", line=1, dim=2); c.ell(20.4, 21.6, 3, 2.6, "tulang", line=0, dim=3)
    kaki_pasir(c, 20, 29.4, 17, 3.6, 7)
    return Image.fromarray(c.out())


def b_tengkorak():
    """Tengkorak naga terbesar, rahang terbuka jadi gerbang. Kosong di tengah: x 64..112."""
    W, H = 176, 144
    c = K.C(W, H)
    cx = W / 2
    f = lambda pts: [(cx + x, y) for x, y in pts]
    m = lambda pts: c.mask(f(pts)) | c.mask(f([(-x, y) for x, y in pts]))
    # tanduk
    for s in (-1, 1):
        p = bezier([(cx + s * 34, 44), (cx + s * 66, 34), (cx + s * 88, 24), (cx + s * 72, 1)], 26)
        c.tube(p, [9 - 8 * (k / 25) ** 1.2 for k in range(26)], "tulang", dim=0, top=4)
        for k in range(2, 23, 3):
            x, y = p[k]; r = 9 - 8 * (k / 25) ** 1.2
            q = p[k + 1]; a = math.atan2(q[1] - y, q[0] - x) + math.pi / 2
            retak(c, [(x + math.cos(a) * r * .85, y + math.sin(a) * r * .85), (x - math.cos(a) * r * .85, y - math.sin(a) * r * .85)], i=2)
        p = bezier([(cx + s * 40, 60), (cx + s * 62, 62), (cx + s * 74, 54)], 12)
        c.tube(p, [6 - 5 * k / 11 for k in range(12)], "tulang", top=4)
    # liang mulut gelap, dengan anak tangga turun dan cahaya toska jauh di dalam
    g = m([(0, 70), (34, 74), (34, 143), (0, 143)])
    c.paint(g, "kubur", np.where(c.Y > 132, 1, 0), line=0)
    for i in range(5):
        y, hw = 141 - i * 4.4, 24 - i * 3
        c.paint((np.abs(c.X - cx) < hw) & (c.Y > y - 3) & (c.Y < y), "kubur", 3 - (i > 1) - (i > 3), line=0)
        c.paint((np.abs(c.X - cx) < hw) & (np.abs(c.Y - y + 3) < .6), "toska", 3 - (i > 2), line=0)
    # rahang bawah: dua lengan yang terbenam
    for s in (-1, 1):
        p = bezier([(cx + s * 50, 74), (cx + s * 62, 104), (cx + s * 48, 128), (cx + s * 35, 139)], 20)
        c.tube(p, [9 + 2.5 * math.sin(k / 19 * 3) for k in range(20)], "tulang", top=4)
        for k, h in ((8, 9), (11, 12), (14, 10), (17, 8)):
            x, y = p[k]
            c.poly([(x - s * 9 - 3, y + 2), (x - s * 12, y - h), (x - s * 9 + 3, y + 2)], "tulang", idx=4); c.seg((x - s * 9 + 1.6, y + 1), (x - s * 11.4, y - h + 3), "tulang", 2)
    # tempurung dan moncong
    atap = m([(0, 14), (17, 16), (32, 26), (44, 42), (50, 60), (52, 74), (44, 84), (35, 82), (31, 90), (22, 98), (0, 101)])
    ex = 8 * np.exp(-((c.X - cx) / 6) ** 2) * (c.Y < 92) + 9 * np.exp(-(((np.abs(c.X - cx) - 27) / 13) ** 2 + ((c.Y - 40) / 6) ** 2)) + 5 * np.exp(-(((np.abs(c.X - cx) - 13) / 8) ** 2 + ((c.Y - 88) / 7) ** 2))
    relief(c, atap, "tulang", 15, ex, 5, .10, top=5)
    # rongga mata
    for s in (-1, 1):
        eye = c.mask([(cx + s * 13, 58), (cx + s * 24, 46), (cx + s * 40, 48), (cx + s * 41, 60), (cx + s * 30, 69), (cx + s * 17, 67)])
        c.paint(eye, "kubur", 0, line=2)
        c.paint(eye & ~np.roll(eye, -2, 0), "tulang", 1, line=0)
        c.paint(eye & (((c.X - cx - s * 27) ** 2 + (c.Y - 58.5) ** 2) < 9), "toska", 3, line=0)
        c.px([(cx + s * 27 - 1, 57), (cx + s * 27, 57), (cx + s * 27 - 1, 58)], "toska", 5)
        hd = c.mask([(cx + s * 5, 80), (cx + s * 11, 76), (cx + s * 15, 84), (cx + s * 9, 89)])
        c.paint(hd, "kubur", 0, line=1)
    # taring atas
    for x, h in ((-29, 20), (-20, 13), (-12, 11), (-4, 9), (4, 9), (12, 11), (20, 13), (29, 20)):
        y = 97 - abs(x) * .28 - (abs(x) > 28) * 3
        w = 4.6 if abs(x) > 28 else 3.4
        c.poly([(cx + x - w, y - 1), (cx + x - w * .7, y + h * .5), (cx + x + .4, y + h), (cx + x + w, y - 1)], "tulang", idx=4)
        c.seg((cx + x + w * .5, y), (cx + x + 1, y + h - 3), "tulang", 2); c.seg((cx + x - w + 1.4, y), (cx + x - w * .4, y + h * .5), "tulang", 5)
    # retak dan lubang tua
    retak(c, f([(-8, 16), (-12, 25), (-9, 32), (-15, 40)]), i=1); retak(c, f([(20, 22), (24, 30), (21, 36)]), i=1); retak(c, f([(36, 72), (41, 76), (40, 81)]), i=1)
    retak(c, f([(-46, 66), (-41, 72), (-43, 79)]), i=1)
    for s, x in ((3, -58), (8, 58)): kaki_pasir(c, cx + x, 140, 27, 6, s)
    return Image.fromarray(c.out())


def kain(c, pts, a, b, per=9, miring=.0, seed=2):
    """Kain tenda bergaris dengan lipatan."""
    m = c.mask(pts)
    band = np.floor((c.X + (c.Y - c.h) * miring) / per).astype(int) % 2
    f = np.sin((c.X + (c.Y - c.h) * miring) * TAU / per)
    v = np.clip(np.floor(3.3 + f * .8 - (c.X / c.w - .5) * 1.6 + (noise(c.w, c.h, 2, seed) - .5) * .8), 1, 5)
    c.paint(m & (band == 0), a, v, line=0); c.paint(m & (band == 1), b, v, line=0)
    return m


def tenda(w, h, a, b, seed):
    c = K.C(w, h)
    cx = w / 2
    for x0, y0, x1, y1 in ((cx - w * .30, 8, 3, h - 6), (cx + w * .30, 8, w - 3, h - 6)):
        c.seg((x0, y0 + 6), (x1, y1), "bark", 3)                                  # tali
    for x in (cx - w * .26, cx, cx + w * .26):                                    # tiang
        t = 3 if x == cx else 9
        c.tube([(x, t), (x, 24)], 1.1, "wood"); c.px([(x - .5, t - 1)], "gold", 4)
    # badan depan
    y1, y2 = h * .52, h - 5
    kain(c, [(w * .10, y1), (w * .90, y1), (w * .93, y2), (w * .07, y2)], a, b, 9, 0, seed)
    # atap melendut di antara tiang
    xs = np.linspace(.05 * w, .95 * w, 40)
    top = [8 + 9 * abs(math.sin((x - cx) / (w * .26) * math.pi)) ** 1.0 * (.9 if abs(x - cx) < w * .27 else 1) + max(0, abs(x - cx) - w * .26) * .95 - (6 * (1 - min(1, abs(x - cx) / (w * .26)))) for x in xs]
    bot = [y1 + 5 + 1.6 * math.sin(k * 1.4) for k in range(40)]
    roof = list(zip(xs, top)) + list(zip(xs, bot))[::-1]
    m = kain(c, roof, a, b, 9, -.35, seed + 1)
    c.i[m] = np.clip(c.i[m] + (c.Y[m] < y1 - 6) * 1 - (c.Y[m] > y1 + 1) * 1, 1, 5)
    low = grow_down(m) & (c.r >= 0) & ~m
    c.i[low] = np.maximum(c.i[low] - 2, 0)
    for k in range(1, 39, 2):                                                     # rumbai
        x = xs[k]; c.seg((x, bot[k]), (x, bot[k] + 2.4), "gold", 3 + (k % 4 == 1))
    # pintu tersibak, cahaya hangat dari dalam
    d = c.mask([(cx - 3, y1 + 7), (cx + 3, y1 + 7), (cx + 11, y2 + 1), (cx - 11, y2 + 1)])
    c.paint(d, "fire", np.clip(np.floor(1 + (c.Y - y1) / (y2 - y1) * 2.4), 1, 3), line=2)
    c.ell(cx, y2 - 6, 2.2, 2.6, "fire", line=0, dim=-1); c.px([(cx - .5, y2 - 7)], "fire", 5)
    for s in (-1, 1): c.poly([(cx + s * 3, y1 + 7), (cx + s * 13, y2 + 1), (cx + s * 16, y2 + 1), (cx + s * 8, y1 + 8)], b, idx=4 if s < 0 else 2)
    c.poly([(cx - 13, y2), (cx + 13, y2), (cx + 16, h - .5), (cx - 16, h - .5)], "karang", idx=2, line=0)      # tikar
    for x in range(int(cx - 14), int(cx + 15), 4): c.px([(x, h - 3), (x + 1, h - 3)], "gold", 3)
    c.seg((cx - 13, y2), (cx + 13, y2), "gold", 4)
    return c


def grow_down(m):
    o = m.copy()
    for k in range(1, 5): o |= np.roll(m, k, 0)
    return o


def guci(c, x, y, r, rp="karat"):
    c.ell(x, y - r, r, r * 1.05, rp, top=4); c.poly([(x - r * .5, y - r * 2.4), (x + r * .5, y - r * 2.4), (x + r * .4, y - r * 1.6), (x - r * .4, y - r * 1.6)], rp, idx=3)
    c.seg((x - r * .6, y - r * 2.4), (x + r * .6, y - r * 2.4), rp, 5); c.seg((x - r * .8, y - r), (x + r * .7, y - r), "gold", 3)


def b_tenda():
    c = tenda(104, 72, "cloth_r", "tulang", 5)
    guci(c, 13, 69, 5); guci(c, 22, 71, 3.6, "toska"); guci(c, 92, 70, 4.6)
    return Image.fromarray(c.out())


def b_tenda2():
    c = tenda(80, 60, "toska", "tulang", 9)
    guci(c, 70, 58, 4)
    return Image.fromarray(c.out())


def b_unta():
    """Unta kafilah duduk, pelana bertumpuk."""
    c = K.C(56, 44)
    F = "kering"
    c.tube([(9, 33), (6, 38)], [1.4, .8], F)
    c.tube([(14, 32), (24, 30), (38, 32)], [9, 10.5, 8], F, top=4)
    c.ell(25, 19, 8, 7, F, top=4)
    c.tube([(40, 32), (47, 27), (46, 15)], [5, 3.4, 2.6], F, top=4)
    c.tube([(45, 11), (52, 13)], [3.4, 2.3], F, top=4)
    c.poly([(42.6, 9), (42, 5.6), (45, 8)], F, idx=3)
    c.px([(47, 10)], "black", 1); c.px([(46, 9), (47, 9), (48, 9)], F, 1); c.seg((50, 15), (54, 14), F, 1)
    c.tube([(36, 39), (46, 40)], [3, 2], F, top=4); c.tube([(12, 39), (24, 40)], [3.6, 2.4], F, top=4)
    m = c.mask([(16, 17), (24, 11), (33, 17), (36, 35), (14, 35)]) & (c.r >= 0)
    c.paint(m, "cloth_r", np.where((c.Y.astype(int) % 6) < 1, 5, 3 - (c.X > 30)), line=1)
    for x in range(14, 36, 3): c.px([(x, 36), (x, 37)], "gold", 4)
    c.ell(16, 26, 4, 5.4, "toska"); c.ell(33, 26, 4, 5.4, "toska", dim=1)
    c.tube([(17, 13), (32, 13)], 2.6, "karang"); c.px([(17, 11), (17, 12), (17, 13), (31, 11), (31, 12), (31, 13)], "gold", 4)
    c.seg((44, 20), (49, 20), "cloth_r", 4); c.px([(46, 22)], "gold", 5)
    return Image.fromarray(c.out())


def b_suar():
    """Mercusuar di laut yang sudah tidak ada."""
    W, H = 80, 160
    c = K.C(W, H)
    cx = 40
    # badan meruncing bergaris
    y0, y1 = 44, 152
    hw = 13 + 11 * np.clip((c.Y - y0) / (y1 - y0), 0, 1) ** 1.3
    m = (np.abs(c.X - cx) < hw) & (c.Y > y0) & (c.Y < y1)
    u = (c.X - cx) / hw
    v = np.floor(np.clip(4.6 - (u + .45) ** 2 * 2.2 - (u > .3) * 1. + (noise(W, H, 1.5, 3) - .5) * .9, 1, 5))
    st = (np.floor((c.Y - y0) / 18) % 2).astype(int)
    c.paint(m & (st == 0), "garam", v, line=0); c.paint(m & (st == 1), "cloth_r", v, line=0)
    row = ((c.Y - y0) % 6 < 1) | (((c.X + (np.floor((c.Y - y0) / 6) % 2) * 5) % 10 < 1) & (noise(W, H, 1, 5) > .35))
    c.i[m & row] = np.maximum(c.i[m & row] - 1, 1)
    p = m & (noise(W, H, 4, 8) > .82)                        # plester rontok
    c.paint(p, "karat", np.clip(v - 1 - (c.Y.astype(int) % 4 == 0), 1, 4), line=0)
    for y in (70, 98, 124):                                  # jendela
        c.paint((np.abs(c.X - cx - 2) < 3) & (c.Y > y) & (c.Y < y + 10), "kubur", 0, line=2); c.seg((cx - 1, y + 10), (cx + 5, y + 10), "garam", 5)
    # balkon
    for k in range(19): c.paint((np.abs(c.X - cx) < 19) & (np.abs(c.Y - 44) < 2.6), "bark", np.where(c.Y < 43, 4, 2), line=2 if k == 0 else 0)
    for x in range(22, 60, 5): c.seg((x, 34), (x, 41), "metal", 2)
    c.seg((21, 34), (59, 34), "metal", 4)
    # rumah lampu
    c.paint((np.abs(c.X - cx) < 10) & (c.Y > 20) & (c.Y < 42), "kaca", np.clip(np.floor(3.4 - (c.X - cx) * .12), 1, 4), line=0)
    for x in (30, 36, 43, 49): c.seg((x, 20), (x, 41), "metal", 1)
    c.ell(cx, 32, 5, 6, "gold", line=1); c.px([(38, 29), (39, 29), (38, 30)], "gold", 5)
    c.seg((22, 34), (58, 34), "metal", 4)
    c.poly([(cx - 13, 21), (cx - 9, 11), (cx, 6), (cx + 9, 11), (cx + 13, 21)], "toska"); c.tube([(cx, 7), (cx, 1)], .8, "metal")
    c.seg((cx, 2), (cx + 7, 3), "gold", 4)
    # pintu dan jangkar bersandar
    c.paint((np.abs(c.X - cx) < 7) & (c.Y > 134) & (c.Y < 153), "wood", 2, line=2); c.paint(((c.X - cx) ** 2 + (c.Y - 135) ** 2) < 49, "wood", 2, line=0)
    for x in (35, 39, 43): c.seg((x, 131), (x, 152), "wood", 1)
    c.px([(44, 143), (44, 144)], "gold", 4)
    c.tube([(63, 154), (70, 132)], 1.5, "metal", dim=1); c.tube([(57, 146), (60, 154), (67, 155), (72, 150)], [.8, 1.5, 1.5, .8], "metal", dim=1); c.ell(70.6, 130, 2.4, 2.4, "metal", dim=1); c.px([(70, 129), (70, 130)], "kubur", 0)
    kaki_pasir(c, 20, 155, 20, 5, 4); kaki_pasir(c, 60, 156, 18, 4, 6)
    return Image.fromarray(c.out())


def b_kapal():
    """Bangkai kapal niaga, terbenam miring di garam."""
    W, H = 176, 120
    c = K.C(W, H)
    # tiang patah dan layar sobek
    c.tube([(98, 82), (90, 12)], [3.2, 2.2], "wood"); c.tube([(62, 26), (122, 18)], [1.6, 1.4], "wood")
    s = c.mask([(66, 27), (118, 20), (121, 46), (114, 41), (109, 58), (100, 45), (94, 62), (84, 48), (77, 56), (70, 44)])
    c.paint(s, "tulang", np.clip(np.floor(3.4 + np.sin(c.X * .42 + c.Y * .05) * 1.0 - (c.X - 92) * .012), 1, 5), line=1)
    c.paint(s & (np.abs(c.Y - 34 + (c.X - 90) * .12) < 2), "karang", 3, line=0)
    c.tube([(136, 74), (143, 38), (147, 36)], [2.6, 1.8, .8], "wood")
    for a, b in (((90, 14), (24, 60)), ((91, 14), (150, 66))): c.seg(a, b, "bark", 2)
    # lambung: buritan tinggi di kanan, haluan di kiri
    top = bezier([(12, 46), (40, 84), (100, 84), (166, 52)], 40)
    hull = top + [(163, 82), (154, 116), (34, 116), (20, 82)]
    m = c.mask(hull)
    t = np.zeros(c.X.shape)
    xs = np.array([p[0] for p in top]); ys = np.array([p[1] for p in top])
    ty = np.interp(c.X[0], xs, ys)
    rel = (c.Y - ty[None]) / (118 - ty[None])
    pl = np.floor(rel * 7.5)
    v = 3.6 - rel * 1.8 - (c.X - 88) / 176 * .9 + (noise(W, H, 3, 7, .6) - .5) * 1.2
    v -= ((rel * 7.5) % 1 < .14) * 1.4
    c.paint(m, "wood", np.clip(np.floor(v + .3), 1, 4), line=2)
    for q in range(8):                                          # sambungan papan
        xx = 26 + q * 17 + (q % 3) * 4
        c.i[m & (np.abs(c.X - xx) < .6) & (pl % 2 == q % 2)] = 1
    lub = c.mask([(66, 98), (72, 90), (84, 88), (97, 92), (101, 102), (95, 114), (74, 115), (64, 108)])   # lambung jebol, gading-gading terlihat
    c.paint(lub, "kubur", 0, line=2)
    for x in (73, 81, 89, 96): c.tube([(x, 88), (x + 2, 101), (x, 114)], 1.3, "wood", dim=1, line=0)
    c.paint(m & (rel < .1), "karang", np.clip(np.floor(v), 1, 4), line=0)      # lis merah pudar
    c.paint(m & (rel >= .1) & (rel < .15), "gold", 2, line=0)
    for k in range(0, 40, 3):                                   # pagar geladak
        x, y = top[k]
        if x > 28: c.seg((x, y - 5), (x, y), "wood", 3)
    for k in range(5, 39):
        c.seg((top[k][0], top[k][1] - 6), (top[k + 1][0], top[k + 1][1] - 6), "wood", 4)
    # buritan
    c.poly([(134, 60), (166, 48), (170, 26), (138, 40)], "wood", idx=3); c.seg((138, 40), (170, 26), "wood", 5)
    for x in (143, 151, 159): c.poly([(x, 52 - (x - 143) * .4), (x + 5, 50 - (x - 143) * .4), (x + 5.4, 42 - (x - 143) * .4), (x + .6, 44 - (x - 143) * .4)], "kubur", idx=0, line=1); c.seg((x, 53 - (x - 143) * .4), (x + 5, 51 - (x - 143) * .4), "gold", 3)
    # hiasan haluan: kepala ikan
    c.tube([(16, 54), (9, 42), (11, 33)], [4.4, 3.6, 3], "gold"); c.tube([(11, 31), (4, 30)], [3.4, 1.6], "gold", line=0); c.px([(9, 29)], "kubur", 0); c.poly([(12, 28), (18, 22), (17, 32)], "gold", idx=3)
    # kerak garam di dasar
    w = noise(W, H, 4, 21)
    g = (c.Y > 107 + w * 7 + np.abs((c.X - 92) / 82) ** 6 * 12) & (c.X > 6) & (c.X < 174)
    c.paint(g, "garam", np.where(c.Y < 113, 4, 3), line=1, glow=True); c.paint(g & ~np.roll(g, 1, 0), "garam", 5, line=0, glow=True)
    for x in (30, 52, 118, 150): c.poly([(x - 3, 110), (x, 98 - x % 5), (x + 4, 110)], "garam", idx=4); c.seg((x + 1, 100), (x + 3, 109), "garam", 2)
    return Image.fromarray(c.out())


def bata(c, m, rp="kubur", v0=3.3, seed=3, h=6, w=12):
    row = np.floor(c.Y / h).astype(int)
    bx = (c.X + (row % 2) * w / 2) % w
    tone = np.random.default_rng(seed).uniform(-.6, .6, 4000)[(row * 23 + np.floor((c.X + (row % 2) * w / 2) / w)).astype(int)]
    v = v0 + tone - (c.X / c.w - .5) * .8 + (noise(c.w, c.h, 1.2, seed) - .5) * .7
    v = np.where(c.Y % h < 1, v + .8, v)
    v = np.where((c.Y % h > h - 1) | (bx > w - 1), v - 1.5, v)
    c.paint(m, rp, np.clip(np.floor(v), 1, 5), line=2)


def lis(c, x0, x1, y):
    """Lis ubin toska."""
    c.paint((c.X > x0) & (c.X < x1) & (c.Y > y) & (c.Y < y + 6), "toska", np.where(c.Y < y + 1, 5, np.where(c.Y > y + 5, 1, 3)), line=0)
    for x in np.arange(x0 + 3, x1 - 2, 6): c.poly([(x, y + 3), (x + 2, y + 1.4), (x + 4, y + 3), (x + 2, y + 4.8)], "gold", idx=4, line=0)


def b_gapura():
    """Gerbang kota lama: lengkung tapal kuda, menara kiri runtuh. Kosong di tengah."""
    W, H = 128, 120
    c = K.C(W, H)
    j = (noise(W, 1, 2, 5)[0] * 9)[None]
    m = (c.X > 6) & (c.X < 122) & (c.Y > 30) & (c.Y < 117)
    m |= (c.X > 90) & (c.X < 122) & (c.Y > 10)
    m &= ~((c.X < 38) & (c.Y < 46 + j + (38 - c.X) * .5))
    m &= c.Y < 117
    o = ((c.X - 64) ** 2 + (c.Y - 74) ** 2 < 23 ** 2) | ((np.abs(c.X - 64) < 19) & (c.Y > 74))
    bata(c, m & ~o, "kubur", 3.4)
    r = np.hypot(c.X - 64, c.Y - 74)
    a = np.arctan2(c.Y - 74, c.X - 64)
    vo = m & (r > 23) & (r < 30) & (c.Y < 84)
    c.paint(vo, "pasir", np.where(np.floor(a / .3) % 2 == 0, 3, 2), line=1); c.paint(vo & (r < 24.4), "pasir", 1, line=0)
    lis(c, 40, 122, 32); lis(c, 91, 121, 14)
    for x in range(92, 121, 7): c.paint((c.X > x) & (c.X < x + 5) & (c.Y > 3) & (c.Y < 12), "kubur", 3 + (c.Y < 4.5) - (c.X > x + 3.5), line=1)
    c.paint((np.abs(c.X - 106) < 4) & (c.Y > 46) & (c.Y < 62) , "kubur", 0, line=2); c.paint((c.X - 106) ** 2 + (c.Y - 46) ** 2 < 16, "kubur", 0, line=0)
    for x, y, s in ((16, 112, 1), (28, 114, 2)): c.poly([(x - 6, y + 4), (x - 5, y - 4), (x + 3, y - 6), (x + 7, y + 4)], "kubur", idx=3)
    kaki_pasir(c, 24, 116, 26, 7, 4); kaki_pasir(c, 104, 117, 21, 4, 5)
    c.a[:] = 255
    m2 = (np.abs(c.X - 64) < 18) & (c.Y > 100); c.r[m2 & (c.Y > 116)] = -1
    return Image.fromarray(c.out())


def b_puing():
    """Rumah kota berkubah, setengah tertelan pasir."""
    W, H = 104, 84
    c = K.C(W, H)
    m = (c.X > 10) & (c.X < 94) & (c.Y > 40) & (c.Y < 80)
    bata(c, m, "kubur", 3.4, 8)
    d = (((c.X - 40) / 25) ** 2 + ((c.Y - 40) / 27) ** 2 < 1) & (c.Y < 41)
    hole = c.mask([(47, 10), (70, 10), (70, 34), (58, 31), (54, 22), (49, 20)])
    c.ell(40, 40, 25, 27, "toska", top=4)
    c.r[~d & (c.Y > 41) & (c.r == K.NAMES.index("toska"))] = -1
    bata(c, m, "kubur", 3.4, 8)
    c.i[d & ~hole & (((c.X * .7 + c.Y) % 6 < 1) | ((c.Y - c.X * .7) % 6 < 1))] -= 1
    c.i = np.clip(c.i, 0, 5)
    c.paint(d & hole & (c.Y > 20), "kubur", 0, line=2)
    c.tube([(40, 13), (40, 7)], 1, "gold")
    lis(c, 11, 93, 41)
    for x in (24, 70):
        c.paint((np.abs(c.X - x) < 5) & (c.Y > 56) & (c.Y < 72), "kubur", 0, line=2); c.paint(((c.X - x) ** 2 + (c.Y - 56) ** 2) < 25, "kubur", 0, line=0)
        c.seg((x, 52), (x, 71), "wood", 2); c.seg((x - 4, 62), (x + 4, 62), "wood", 2)
    c.seg((58, 50), (92, 54), "bark", 3)                              # jemuran yang membatu
    for x, k in ((74, "tulang"), (82, "karang"), (62, "tulang")): c.poly([(x, 52), (x + 6, 52.6), (x + 5.4, 61), (x + 1, 60)], k, idx=3)
    w = noise(W, H, 5, 9)
    g = (c.Y > 82 - 24 * np.exp(-((c.X - 92) / 22) ** 2) - 12 * np.exp(-((c.X - 8) / 16) ** 2) + (w - .5) * 5) & (c.X > 1) & (c.X < W - 1)
    c.paint(g, "pasir", 3, line=1, glow=True); q = ~np.roll(g, 2, 0) & g; c.paint(q, "pasir", 4, line=0, glow=True); c.paint(g & ~np.roll(g, 1, 0), "pasir", 5, line=0, glow=True)
    return Image.fromarray(c.out())


def b_pilar():
    """Tiang alun-alun yang patah berjajar."""
    c = K.C(72, 64)
    for x, t, k in ((12, 12, 0), (36, 30, 1), (58, 4, 0)):
        c.poly([(x - 6, t + (3 if k else 0)), (x, t + 4 * k), (x + 3, t - 2 * k), (x + 6, t + 2 * k), (x + 6, 58), (x - 6, 58)], "pasir")
        for q in (-3, 0, 3): c.seg((x + q, t + 5), (x + q, 56), "pasir", 2)
        c.poly([(x - 8, 56), (x + 8, 56), (x + 8, 61), (x - 8, 61)], "pasir", idx=3); c.seg((x - 8, 56), (x + 7, 56), "pasir", 5)
        if not k: c.poly([(x - 9, t - 3), (x + 9, t - 3), (x + 6, t + 4), (x - 6, t + 4)], "toska", idx=3); c.seg((x - 9, t - 3), (x + 8, t - 3), "toska", 5)
        kaki_pasir(c, x, 61, 12, 3, x)
    return Image.fromarray(c.out())


# ================================================================ musuh
def _fase(f):
    return f / 4 * TAU if f < 4 else 0.


def kalajengking(c, f):
    """Tubuh kaca: tembus, berkilau tajam, racun jingga di ujung ekor."""
    ph, F = _fase(f), "kaca"
    dy = -(f % 2) * .6 if f < 4 else (1.4 if f == 4 else 0)
    dx = {4: -1.6, 5: 1}.get(f, 0)
    Y = 14 + dy

    def capit(px, py, g, far):
        """Capit terbuka: pangkal bulat dan dua jari."""
        c.ell(px, py, 2.6, 2.3, F, dim=far, top=4, line=1)
        c.tube([(px + 1.2, py - 1.4), (px + 3.4, py - 1.8 - g * .6), (px + 5.2, py - .7)], [1.3, 1, .4], F, dim=far, line=0)
        c.tube([(px + 1.2, py + 1.3), (px + 3, py + 1.5 + g * .4), (px + 4.4, py + .8)], [1, .8, .4], F, dim=far, line=0)
        c.px([(px - 1, py - 1.6), (px, py - 1.6)], F, 5 - far)
    for k in range(4):                                    # kaki jauh lalu dekat
        q = math.sin(ph + k * 1.7 + math.pi) if f < 4 else 0
        x = 7 + k * 3.2 + dx
        c.tube([(x, Y), (x - 2.4 + k * 1.3 + q, Y - 1.4), (x - 3.4 + k * 1.7 + q * 1.4, 20)], [.7, .7, .5], F, dim=2, line=0)
    if f != 5: c.tube([(17 + dx, Y - 1), (20 + dx, Y - 3)], [1.1, 1.1], F, dim=1); capit(22.4 + dx, Y - 3.6, 1 if f < 4 else 2.2, 1)
    else: c.tube([(18, Y - 1), (22, Y - 2)], [1.1, 1.1], F, dim=1); capit(24.4, Y - 1.6, 0, 1)
    if f < 4:                                             # ekor
        w = math.sin(ph) * .7
        tail = [(6, Y), (2.6, 11.4), (2.2, 7 + w), (5.2, 3.8 + w), (9.6, 3 + w), (12.6, 4.4 + w)]
    elif f == 4: tail = [(5, Y), (2, 12), (1.8, 7), (3.4, 3.2), (6.4, 1.8), (8.8, 2.8)]
    else: tail = [(8, Y), (5.4, 8.6), (8.6, 3.8), (15, 2.2), (21.4, 3.8), (25.6, 7.4)]
    for a, b, r in zip(tail, tail[1:], (2.1, 1.9, 1.8, 1.6, 1.4)):
        c.tube([a, b], [r, r * .8], F, top=4, line=1); c.px([(b[0] - 1, b[1] - 1)], F, 5)
    tx, ty = tail[-1]
    ux, uy = (1.4, 2.4) if f != 5 else (1.8, 2.8)
    c.ell(tx, ty, 2.1, 1.9, "fire"); c.px([(tx - 1, ty - 1)], "fire", 5)
    c.tube([(tx + ux * .5, ty + uy * .5), (tx + ux * 1.4, ty + uy * 1.4)], [.9, .35], "fire", line=0)
    for x, a, b in ((6.6, 2.8, 2.5), (10, 3.4, 3), (13.6, 3.6, 3.2), (17, 3.1, 2.7)):     # badan beruas
        c.ell(x + dx, Y, a, b, F, top=4, line=1)
        c.px([(x + dx - 1, Y - b * .7), (x + dx, Y - b * .7)], F, 5)
        c.px([(x + dx + .6, Y + 1)], "toska", 5)
    c.px([(18 + dx, Y - 1.4), (19 + dx, Y - .6)], "fire", 4)
    for k in range(4):
        q = math.sin(ph + k * 1.7) if f < 4 else (.5 if f == 5 else -.4)
        x = 7.4 + k * 3.2 + dx
        c.tube([(x, Y + 1.4), (x - 2.6 + k * 1.5 + q, Y + 1), (x - 3.8 + k * 2 + q * 1.4, 22 - max(0, q) * 1.4)], [.9, .8, .5], F, line=0)
    if f == 5: c.tube([(17.6 + dx, Y + 1.4), (22, Y + 3)], [1.3, 1.2], F, line=1); capit(24.6, Y + 3, .2, 0)
    elif f == 4: c.tube([(16 + dx, Y + 1.4), (18.6, Y + 3)], [1.3, 1.2], F, line=1); capit(20.6, Y + 2.6, 2.4, 0)
    else: c.tube([(17.6 + dx, Y + 1.4), (20.6, Y + 3.4)], [1.3, 1.2], F, line=1); capit(23, 17.4 + dy + math.sin(ph) * .6, 1.4, 0)


def elang(c, f):
    """Elang pasir melayang; kaki gambar dibiarkan kosong supaya bayangannya terpisah."""
    F = "brown"
    ang = (-1.05, -.35, .45, -.2)[f] if f < 4 else (-1.25 if f == 4 else .75)
    y = 11.4 + (0, -.6, -1.2, -.4)[f % 4] if f < 4 else (12.4 if f == 4 else 11)
    x = 15 if f < 4 else (13.6 if f == 4 else 17)

    def sayap(far):
        ox = 1.6 if far else 0
        a = ang * (1 if not far else .85)
        s = (x + ox, y - 1.2)
        e = (s[0] - 3.4, s[1] + math.sin(a) * 6)
        t = (e[0] - 6.4, e[1] + math.sin(a * 1.15) * 5.4)
        for k in range(5):                               # bulu primer
            u = k / 4
            bx, by = e[0] + (t[0] - e[0]) * u, e[1] + (t[1] - e[1]) * u
            c.tube([(bx, by), (bx - 2.6 + u, by + 4.6 - u * 2.4)], [1.5, .6], "black" if k > 2 else F, dim=far, line=0 if k else 1, top=3)
        c.tube([s, e, t], [2.1, 1.7, .8], F, dim=far, top=4, line=1)
        c.seg((s[0] - 1, s[1] - .6), (e[0], e[1] - 1), "kering", 4 - far)
    sayap(1)
    c.poly([(x - 5, y + .4), (x - 11.6, y + 1.4), (x - 11.2, y + 4), (x - 5, y + 3)], F, idx=2); c.seg((x - 11, y + 2), (x - 11, y + 4), "tulang", 4)
    c.tube([(x - 5, y + 1.4), (x, y + 1), (x + 4, y)], [1.8, 3.2, 2.4], F, top=4)
    c.tube([(x - 2, y + 3), (x + 3, y + 2)], [1, 1.2], "kering", line=0)
    hx, hy = x + 7 + (1 if f == 5 else 0), y - 1.2
    c.tube([(x + 3.6, y - .4), (hx, hy)], [2.3, 2.3], "tulang", top=5, line=1)
    c.poly([(hx + 1.6, hy - 1.4), (hx + 4.6, hy - .4), (hx + 4.8, hy + 2.2), (hx + 3, hy + 1), (hx + 1.4, hy + 1.2)], "gold", idx=3); c.px([(hx + 2, hy - 1)], "gold", 5)
    c.px([(hx + .6, hy - .6)], "black", 0); c.px([(hx, hy - 1.6), (hx + 1, hy - 1.6)], F, 2)
    for k in (0, 2.4):                                    # cakar
        d = (3, 3.4) if f == 5 else (-1.6, 2.4)
        c.tube([(x - 1 + k, y + 3.4), (x - 1 + k + d[0], y + 3.4 + d[1])], [.9, .6], "gold", line=1); 
        if f == 5: c.px([(x + 2.6 + k, y + 7)], "black", 2)
    if f == 4: c.px([(hx + 6, hy + 1), (hx + 7, hy - 1), (hx + 7, hy + 3)], "pasir", 5, glow=True)
    sayap(0)


def mumi(c, f):
    """Penjaga Kubur: tubuh besar berbalut kain, topeng upacara emas dan toska, garam mengalir dari matanya."""
    B = "tulang"
    ph = _fase(f)
    dy = -(f % 2) if f < 4 else (1 if f == 4 else 2)
    dx = {4: -2, 5: 2}.get(f, 0)
    sw = math.cos(ph) if f < 4 else 0

    def balut(pts, rad, dim=0, step=3.2):
        c.tube(pts, rad, B, top=4, dim=dim)
        m = c.last
        a = (c.X * .45 + c.Y) % step
        c.i[m & (a < .9)] -= 1; c.i[:] = np.clip(c.i, 0, 5)

    def kaki(far, x, p):
        fx = x + dx * .4 - sw * p * 2.6
        up = max(0, -math.sin(ph) * p) * 2 if f < 4 else 0
        balut([(x + dx * .7, 26 + dy), (fx, 35 - up)], [3.6, 3.1], far)
        c.tube([(fx - .6, 37 - up), (fx + 2.8, 37.2 - up)], [2.3, 1.7], "gold", dim=1 + far, line=1)

    def lengan(far, sh, el, ha):
        balut([sh, el], [3.4, 2.9], far); balut([el, ha], [2.9, 3.2], far)
        c.tube([((el[0] * .45 + ha[0] * .55), (el[1] * .45 + ha[1] * .55)), ((el[0] * .25 + ha[0] * .75), (el[1] * .25 + ha[1] * .75))], 3.5, "gold", dim=far, line=1, top=4)
        c.ell(ha[0], ha[1], 3.9, 3.7, B, dim=far, top=4)
        for k in (-1.6, .4, 2.2): c.px([(ha[0] + k, ha[1] + 1.6)], B, 1)
    kaki(1, 23.5, -1)
    if f < 4: lengan(1, (28 + dx, 15 + dy), (31 + sw, 21 + dy), (31.4 + sw * 2.6, 27.6 + dy))
    elif f == 4: lengan(1, (27, 15 + dy), (32, 11), (30, 4.6))
    else: lengan(1, (29, 18 + dy), (33.6, 24), (33.4, 31.6))
    kaki(0, 16, 1)
    # badan
    balut([(20 + dx * .8, 27 + dy), (20 + dx, 18 + dy)], [6.6, 9.4])
    c.poly([(14 + dx * .7, 25 + dy), (26.4 + dx * .7, 25 + dy), (24.6 + dx * .5, 34 + dy * .5), (20 + dx * .4, 35.6), (16 + dx * .5, 34 + dy * .5)], "toska", idx=2)
    c.seg((20.4 + dx * .6, 26 + dy), (20 + dx * .4, 34), "gold", 3)
    c.poly([(12.6 + dx * .7, 23.4 + dy), (27.6 + dx * .7, 23.4 + dy), (27.2 + dx * .7, 26.4 + dy), (13.2 + dx * .7, 26.4 + dy)], "gold", idx=3); c.seg((13 + dx * .7, 24 + dy), (27 + dx * .7, 24 + dy), "gold", 4)
    # kalung lebar
    for r, rp, i in ((9, "gold", 3), (7.4, "toska", 3), (5.6, "karat", 3), (4, "gold", 4)):
        m = (((c.X - 21.4 - dx) / r) ** 2 + ((c.Y - 11.6 - dy) / (r * .92)) ** 2 < 1) & (c.Y > 11 + dy)
        c.paint(m, rp, np.where(c.X < 18 + dx, i + 1, np.where(c.X > 25 + dx, i - 1, i)), line=1 if r == 9 else 0)
    # kepala: tutup kepala bergaris, topeng
    hx, hy = 23 + dx * 1.3, 9.4 + dy + (1.4 if f == 5 else 0)
    c.poly([(hx - 7, hy + 7), (hx - 6.4, hy - 3), (hx - 2.4, hy - 7), (hx + 3.4, hy - 6.8), (hx + 5.6, hy - 2), (hx + 5, hy + 1), (hx - 1.6, hy + 6.8)], "toska", top=4)
    m = c.last & ((c.Y + c.X * .3).astype(int) % 3 == 0); c.paint(m, "gold", np.where(c.X < hx - 2, 4, 3), line=0)
    c.poly([(hx - 1.8, hy - 4), (hx + 5, hy - 4), (hx + 6, hy), (hx + 4.6, hy + 5), (hx + 1.6, hy + 6), (hx - 1.6, hy + 3)], "gold", idx=3)
    c.seg((hx - 1, hy - 4), (hx + 4, hy - 4), "gold", 5); c.seg((hx - 1, hy - 3), (hx - 1, hy + 2), "gold", 4)
    c.px([(hx + 1, hy - 1), (hx + 2, hy - 1), (hx + 4, hy - 1), (hx + 5, hy - 1)], "black", 0)
    c.px([(hx + 1, hy - 1), (hx + 4, hy - 1)], "qi" if f not in (4, 5) else "lava", 4)
    c.px([(hx + 1, hy + 0), (hx + 1, hy + 1), (hx + 1, hy + 2 + f % 2), (hx + 4, hy), (hx + 4, hy + 1 + f % 2)], "ice", 5)       # air mata garam
    c.seg((hx + 2, hy + 3.4), (hx + 4, hy + 3.4), "gold", 1); c.tube([(hx + 3, hy + 6), (hx + 3, hy + 8.6)], .9, "toska", line=1)
    c.tube([(hx + 2.6, hy - 6), (hx + 4.4, hy - 8.6)], [1.1, .6], "gold", line=1)
    if f < 4: lengan(0, (11.6 + dx, 15.6 + dy), (8.6 - sw, 22 + dy), (9 - sw * 2.6, 28.6 + dy))
    elif f == 4: lengan(0, (11, 16 + dy), (6, 12), (7.6, 5))
    else:
        lengan(0, (13, 20 + dy), (20, 28), (27, 34))
        c.px([(33, 38), (37, 36), (22, 38), (38, 33), (38, 38)], "pasir", 5)
    if f in (0, 2): c.tube([(6 + dx, 17 + dy), (2.6, 20 + dy), (3 + sw, 25 + dy)], [.8, .8, .5], B, line=1, dim=1)     # ujung kain terlepas


# ================================================================ Cacing Purba
def teritip(c, seed, n, box):
    """Teritip mati menempel di kulit: sisa dari laut."""
    rng = np.random.default_rng(seed)
    nm = K.NAMES.index("cacing")
    k = 0
    while k < n:
        x, y = rng.uniform(box[0], box[2]), rng.uniform(box[1], box[3])
        if c.r[int(y), int(x)] != nm: continue
        c.ell(x, y, 1.7, 1.5, "garam", line=1); c.px([(x, y)], "kubur", 1)
        k += 1


def ruas_kulit(c, m, pts, r, gap=7.5):
    """Lipatan melingkar sepanjang tubuh; alur kerongkongan pucat seperti perut paus di sisi depan."""
    seg = np.zeros(c.X.shape); side = np.zeros(c.X.shape); best = np.full(c.X.shape, 1e9); acc = 0.
    for (ax, ay), (bx, by) in zip(pts, pts[1:]):
        dx, dy = bx - ax, by - ay
        ln = math.hypot(dx, dy) or 1
        t = np.clip(((c.X - ax) * dx + (c.Y - ay) * dy) / ln ** 2, 0, 1)
        d = np.hypot(c.X - ax - dx * t, c.Y - ay - dy * t)
        b = d < best
        best[b] = d[b]; seg[b] = (acc + t * ln)[b]; side[b] = (((c.X - ax) * -dy + (c.Y - ay) * dx) / ln)[b]
        acc += ln
    lk = (seg + (side / r) ** 2 * 3.4) % gap
    v = side / r
    pucat = m & (np.abs(v - .12) < .5)
    c.paint(pucat, "tulang", np.where(np.abs(v - .12) > .4, 2, np.where(v < 0, 4, 3)), line=0)
    c.i[pucat & (np.floor(v * r / 2.6).astype(int) != np.floor((v * r + 1) / 2.6).astype(int))] -= 1
    c.i[m & (lk < 1.1)] -= 2
    c.i[m & (lk > 1.1) & (lk < 2.4)] += 1
    c.i[:] = np.clip(c.i, 0, 5)


def moncong(c, x, y, rx, ry, buka):
    """Mulut bundar bergerigi, menghadap penonton, dikelilingi duri tulang."""
    for k in range(9):
        a = math.pi * (1.12 * k / 8 - .06) + math.pi
        o = lambda rr, d: (x + math.cos(a + d) * rx * rr, y + math.sin(a + d) * ry * rr)
        c.poly([o(.86, -.17), o(1.28 + .12 * (k % 2 == 0), 0), o(.86, .17)], "tulang", idx=4 if k < 5 else 2, line=1)
    c.ell(x, y, rx, ry, "cacing", top=4)
    q = .5 + .32 * buka
    e = ((c.X - x) / rx) ** 2 + ((c.Y - y) / ry) ** 2
    c.paint(e < (q + .1) ** 2, "karang", np.where(c.Y < y, 1, 3), line=1)
    c.paint(e < q ** 2, "cloth_r", np.where(c.Y < y, 0, 1), line=0)
    c.paint(e < (q * .52) ** 2, "kubur", 0, line=0)
    for ring, n, l in ((q, 14, .30), (q * .62, 9, .2)):
        for k in range(n):
            a = k * TAU / n + ring
            ca, sa = math.cos(a), math.sin(a)
            p = lambda rr, o: (x + math.cos(a + o) * rx * rr, y + math.sin(a + o) * ry * rr)
            c.poly([p(ring + .03, -.15), p(ring - l, 0), p(ring + .03, .15)], "tulang", idx=5 if sa > -.2 else 3, line=0)
            c.px([p(ring - l * .4, .05)], "tulang", 3)


def cacing(c, f):
    """Menyembul dari pasir. 0-1 diam, 2 separuh terbuka, 3 mengaum, 4 menyembur ke kanan, 5 terkulai."""
    P = {0: [(32, 90), (31, 62), (33, 40), (32, 24)], 1: [(32, 90), (34, 62), (31, 40), (30, 25)], 2: [(32, 90), (30, 62), (30, 40), (31, 24)],
         3: [(32, 90), (32, 62), (32, 40), (32, 22)], 4: [(30, 90), (24, 62), (24, 40), (36, 25)], 5: [(28, 90), (26, 58), (34, 46), (44, 58)]}[f]
    p = bezier(P, 22)
    r = [15.5 - 1.5 * k / 21 for k in range(22)]
    c.tube(p, r, "cacing", top=4)
    ruas_kulit(c, c.last, p, 15)
    x, y = p[-1]
    if f in (0, 1, 2, 3): moncong(c, x, y - 1, 16, 14, (-.1, .1, .55, 1)[f])
    elif f == 4: moncong(c, x + 3, y + 1, 13.5, 15, .95)
    else: moncong(c, x + 3, y + 3, 15, 13, .5)
    ex = (-12, 12) if f < 4 else ((-9,) if f == 4 else (-10,))
    for q in ex:                                          # mata kecil yang lelah
        yy = y + (6 if f < 4 else -8)
        c.ell(x + q, yy, 2.5, 2.1, "kubur", line=1, dim=2); c.px([(x + q, yy - .4)], "toska", 5); c.seg((x + q - 2, yy - 2), (x + q + 2, yy - 2), "cacing", 1)
    teritip(c, 5 + f * 0, 7, (18, 40, 47, 74) if f != 5 else (16, 40, 40, 74))


def cacing_ruas(c, f):
    c.poly([(13, 6 + f * 2), (9, 0 + f * 2.4), (20, 6 + f * 2)], "tulang", idx=4)
    c.ell(16, 18, 14 - f * 2.5, 12.6 - f * 2.5, "cacing", top=4)
    m = c.last
    c.i[m & (np.abs(np.hypot((c.X - 13) / 1., c.Y - 16) - 12 + f * 2) < .9)] -= 2
    c.i[m & (np.abs(np.hypot((c.X - 13) / 1., c.Y - 16) - 6) < .8)] -= 1
    b = m & (c.Y > 20 - f)
    c.paint(b, "tulang", np.where(c.X < 15, 4, 3), line=0); c.i[b & (c.Y.astype(int) % 3 == 0)] -= 1
    c.i[:] = np.clip(c.i, 0, 5)
    if f == 0: c.ell(12, 9, 1.8, 1.5, "garam", line=1); c.px([(12, 9)], "kubur", 1)


def cacing_kepala(c, f):
    """Kepala dari samping, menghadap kanan; 1 = mulut terbuka lebar."""
    for x in (6, 14, 22): c.poly([(x - 4, 11), (x - 5, 2), (x + 4, 10)], "tulang", idx=4 if x < 20 else 3)
    p = [(4, 22), (18, 21), (28, 21)]
    c.tube(p, [14, 15, 13.5], "cacing", top=4); m = c.last
    c.i[m & (((c.X + ((c.Y - 21) / 9) ** 2 * 2) % 8) < 1.1)] -= 2
    b = m & (c.Y > 26)
    c.paint(b, "tulang", np.where(c.Y > 32, 2, 4), line=0); c.i[b & (c.Y.astype(int) % 3 == 0)] -= 1; c.i[:] = np.clip(c.i, 0, 5)
    if f == 0:
        c.ell(33, 21, 10, 12.4, "cacing", top=4); c.seg((43, 21), (30, 24), "cacing", 0); c.seg((42, 22), (32, 25), "karang", 2)
        for x in (33, 36, 39): c.px([(x, 24 - (x - 33) * .3), (x, 25 - (x - 33) * .3)], "tulang", 5)
    else:
        c.ell(34, 21, 9, 15.4, "cacing", top=4)
        e = lambda k: ((c.X - 37) / 6.4) ** 2 + ((c.Y - 21) / 13.4) ** 2 < k * k
        c.paint(e(1), "karang", np.where(c.Y < 21, 1, 3), line=1); c.paint(e(.84), "cloth_r", np.where(c.Y < 21, 0, 1), line=0); c.paint(e(.45), "kubur", 0, line=0)
        for k in range(12):
            a = k * TAU / 12
            q = lambda rr, o: (37 + math.cos(a + o) * 6.4 * rr, 21 + math.sin(a + o) * 13.4 * rr)
            c.poly([q(.95, -.16), q(.5, 0), q(.95, .16)], "tulang", idx=5 if math.sin(a) > -.2 else 3, line=0)
    c.ell(25, 14, 2.5, 2.2, "kubur", line=1, dim=2); c.px([(25, 13.6)], "toska", 5); c.seg((22, 11.6), (28, 12), "cacing", 1)
    teritip(c, 3, 3, (6, 10, 22, 24))


def cacing_gunduk(c, f):
    """Gundukan pasir yang berjalan ke kanan."""
    q = math.sin(f / 4 * TAU) * .8
    m = c.mask([(1, 26), (8, 21), (18, 11 - q), (28, 7 + q), (37, 11), (44, 20), (47, 26)])
    relief(c, m, "pasir", 13, seed=f + 2, rough=.22, top=5)
    for k in range(3):
        x = 12 + k * 9 + q
        retak(c, [(x, 25), (x + 2 + k, 19 - k), (x + 7, 12 + k * 2 - q)], "pasir", 1)
    rng = np.random.default_rng(f)
    for _ in range(9):
        x, y = rng.uniform(4, 45), rng.uniform(1, 13)
        c.px([(x, y), (x + 1, y)], "pasir", 4 if y > 6 else 5, glow=True)
    k = (c.Y > 24.5) & m
    c.glow[k] = True


def cacing_pusar(c, f):
    """Mulut menganga setinggi pasir, di dasar pusaran."""
    e = ((c.X - 36) / 34) ** 2 + ((c.Y - 24) / 21) ** 2
    a = np.arctan2((c.Y - 24) / 21, (c.X - 36) / 34) + f / 4 * TAU / 5
    v = (a * 5 / TAU + np.sqrt(e) * 2.2) % 1
    c.paint(e < 1, "pasir", np.where(v < .3, 2, np.where(v < .62, 3, 4)), line=0, glow=True)
    c.paint((e < 1) & (e > .8) & (v < .5), "pasir", 1, line=0, glow=True)
    moncong(c, 36, 24, 21, 14, 1)


# ================================================================ warga dan barang
def npc_nadira(c, f):
    """Kerudung toska pudar, jubah berdebu, sekop di punggung."""
    st = dict(robe="pasir", trim="toska", sash="karat", hair="hair", boot="brown")
    c.tube([(17.6, 5), (4.6, 26)], .9, "wood", line=0)
    c.poly([(16, 6.4), (19.4, 1), (22, 2.4), (20.6, 8.4), (18, 8.6)], "metal", idx=3); c.seg((19, 2), (17, 6), "metal", 5)
    x, y = K.npc_base(c, f, st)
    c.poly([(x - 5, y + .4), (x + 5, y + .4), (x + 6.4, y + 7), (x + 3, y + 10), (x - 1, y + 7.6), (x - 6.4, y + 8)], "toska", top=4)    # selempang kerudung
    c.seg((x - 4, y + 3), (x + 2, y + 6), "toska", 1); c.seg((x - 5, y + 6), (x, y + 7), "toska", 2)
    K.arm(c, (x - 5, y + 3), (x - 3, y + 8.6), st); K.arm(c, (x + 5, y + 3), (x + 3.4, y + 8), st)
    c.tube([(x - 1.6, y + 9.4), (x + 2, y + 9)], 1.5, "skin", line=1)
    c.stamp(x - 6, y - 12, ["....kKKk....",
                            "..kKjjjKKk..",
                            ".kKjjjjKKKk.",
                            ".kjjjKKKKkk.",
                            "kKjccccbbKkk",
                            "kKcssssrrbkk",
                            "kKsssssrrrkk",
                            "kKsEssrErrkk",
                            "kKqessserqkk",
                            ".kKrssmrrkk.",
                            ".kKkqrrqkKk.",
                            "..kKKkkKKk..",
                            "..kjKKKKkk.."], K.human_key(st | {"hat": "toska"}))
    c.px([(x + 4, y - 3)], "gold", 4)                      # anting


def npc_genta(c, f):
    """Kurus, botak, janggut garam, pikulan dua guci air."""
    st = dict(robe="karat", trim="tulang", sash="toska", hair="garam", boot="skin")
    x, y = K.npc_base(c, f, st, belly=-.6)
    c.tube([(1.4, y + 2.6), (12, y + .2), (22.6, y + 2.6)], .9, "wood")
    for s in (-1, 1):
        gx = 12 + s * 9.4
        c.seg((gx, y + 3), (gx - 1.6, y + 7), "bark", 2); c.seg((gx, y + 3), (gx + 1.6, y + 7), "bark", 2)
        guci(c, gx, y + 14 + (f if s > 0 else -f) * .6, 2.6, "toska" if s < 0 else "karat")
    K.arm(c, (x - 4, y + 2), (x - 6, y + .4), st, wide=1.9); K.arm(c, (x + 4, y + 2), (x + 6, y + .4), st, wide=1.9)
    c.stamp(x - 6, y - 11, ["...rsssr....",
                            "..rsttssrq..",
                            "..sttssssrq.",
                            ".csssssssrc.",
                            ".dcssssrrcb.",
                            ".ddcsssrcdb.",
                            ".rsEssrErrq.",
                            ".qsesttserq.",
                            "..cdsttsdb..",
                            "..cddmmddb..",
                            "..bcddddcb.."], K.human_key(st))
    c.poly([(x - 3.4, y - .6), (x + 3.4, y - .6), (x + 2.4, y + 4), (x + .4 + f * .8, y + 9.4), (x - 2.4, y + 4)], "garam", line=2)
    c.seg((x - 1, y + 1), (x - .4, y + 6), "garam", 2); c.seg((x + 1, y + 1), (x + .8, y + 5), "garam", 2)


def ikon_air_mata(c, f):
    """Butir garam yang selalu basah: tetes berfaset."""
    c.poly([(12, 2), (17, 9), (19.4, 14.6), (16.6, 20), (12, 21.6), (7.4, 20), (4.6, 14.6), (7, 9)], "ice", idx=3)
    c.poly([(12, 2), (12, 12), (4.6, 14.6), (7, 9)], "ice", idx=4, line=0); c.poly([(12, 12), (12, 21.6), (7.4, 20), (4.6, 14.6)], "ice", idx=3, line=0)
    c.poly([(12, 12), (19.4, 14.6), (16.6, 20), (12, 21.6)], "ice", idx=2, line=0); c.poly([(12, 2), (17, 9), (19.4, 14.6), (12, 12)], "ice", idx=3, line=0)
    c.seg((12, 3), (12, 12), "garam", 5); c.seg((11, 12), (5, 14), "garam", 5); c.seg((8, 9), (7, 12), "ice", 5); c.px([(9, 7), (8, 8)], "ice", 5)
    for x, y in ((3, 5), (20, 6), (21, 20)): c.px([(x, y)], "qi", 5, glow=True)
    c.seg((8, 23), (15, 23), "qi", 3, glow=True)


def ikon_sengat_kaca(c, f):
    c.tube([(5, 19), (6, 11), (11, 6), (16, 7)], [3.6, 3.2, 2.6, 2.2], "kaca", top=4); c.px([(4, 16), (4, 15), (5, 12), (7, 8), (8, 7)], "kaca", 5)
    c.tube([(16, 7), (19, 11), (18.6, 18)], [2.6, 2, .4], "fire"); c.px([(16, 6), (17, 7)], "fire", 5)
    c.seg((3, 20), (7, 21), "kaca", 1)


# ================================================================ keluaran
GAMBAR = ["ground", "paving", "emblem", "cliff", "tree_oak", "tree_peach", "tree_pine", "tree_snowpine", "tree_dead", "tree_bamboo", "rock", "ore", "tuft", "reed", "lantern"]      # -> nama_pasir.png
BANGUNAN = ["b_rusuk1", "b_rusuk2", "b_rusuk3", "b_rusuk4", "b_ruas", "b_tengkorak", "b_tenda", "b_tenda2", "b_unta", "b_suar", "b_kapal", "b_gapura", "b_puing", "b_pilar"]
LEMBAR = {"kalajengking": (32, 24, 6), "elang": (32, 24, 6), "mumi": (40, 40, 6), "cacing": (64, 80, 6), "cacing_ruas": (32, 32, 3), "cacing_kepala": (48, 42, 2), "cacing_gunduk": (48, 28, 4),
          "cacing_pusar": (72, 48, 4), "npc_nadira": (24, 32, 2), "npc_genta": (24, 32, 2), "ikon_air_mata": (24, 24, 1), "ikon_sengat_kaca": (24, 24, 1)}

if __name__ == "__main__":
    mau = sys.argv[1:] or GAMBAR + BANGUNAN + list(LEMBAR)
    for n in mau:
        if n in LEMBAR:
            K.sheet(n, *LEMBAR[n], globals()[n])
            continue
        im = globals()[n]()
        im = im.rgba() if hasattr(im, "rgba") else im
        if n in E.SIZES: assert im.size == E.SIZES[n], (n, im.size)
        im.save(ART / (n + ("_pasir" if n in GAMBAR else "") + ".png"))
        if n in BANGUNAN: print(f'"{n}": Vector2i{im.size}', end=", ")
    print("\nok", len(mau))
