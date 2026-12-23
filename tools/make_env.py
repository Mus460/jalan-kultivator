"""Seni lingkungan: tanah, pohon, objek, tebing, bangunan, UI, layar judul.
python tools/make_env.py [nama ...]            -> tulis PNG ke game/art
python tools/make_env.py --sheet out.png       -> lembar kontak 4x + adegan contoh
Cahaya kiri atas. Semua bentuk dihitung sebagai indeks ramp (0..5) lalu diwarnai dari palet.
"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
from palette import ART, LIGHT, RAMP, line_of, ramp

L = np.array(LIGHT) / np.linalg.norm(LIGHT)
BAYER = (np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) + .5) / 16


def noise(w, h, s, seed, sy=None):
    """Derau periodik, sebaran rata 0..1 (ambang = persen luas)."""
    r = np.random.default_rng(seed).standard_normal((h, w))
    f = ndi.gaussian_filter(r, (sy or s, s), mode="wrap")
    o = np.empty(w * h)
    o[np.argsort(f, axis=None)] = np.linspace(0, 1, w * h)
    return o.reshape(h, w)


class C:
    """Kanvas pixel art: warna + topeng."""

    def __init__(s, w, h):
        s.w, s.h = w, h
        s.px = np.zeros((h, w, 3), np.uint8)
        s.a = np.zeros((h, w), bool)
        s.Y, s.X = np.mgrid[0:h, 0:w]

    def put(s, m, rp, v):
        """v = indeks ramp (skalar/larik), dibulatkan."""
        i = np.clip(np.floor(np.broadcast_to(v, m.shape) + .5), 0, 5).astype(int)
        s.px[m] = np.array(ramp(rp), np.uint8)[i[m]]
        s.a |= m

    def dot(s, x, y, rp, v):
        x, y = int(x), int(y)
        if 0 <= x < s.w and 0 <= y < s.h:
            s.px[y, x] = ramp(rp)[int(min(5, max(0, v)))]
            s.a[y, x] = True

    def rect(s, x, y, w, h, rp, v):
        x, y = int(x), int(y)
        s.put((s.X >= x) & (s.X < x + w) & (s.Y >= y) & (s.Y < y + h), rp, v)

    def line(s, x0, y0, x1, y1, rp, v, w=1):
        n = int(max(abs(x1 - x0), abs(y1 - y0)) * 2) + 1
        for t in np.linspace(0, 1, n):
            for k in range(w):
                s.dot(round(x0 + (x1 - x0) * t) + k, round(y0 + (y1 - y0) * t), rp, v)

    def poly(s, pts):
        """Topeng poligon."""
        from PIL import ImageDraw
        im = Image.new("1", (s.w, s.h))
        ImageDraw.Draw(im).polygon([tuple(p) for p in pts], fill=1)
        return np.array(im)

    def dark(s, m, k=(.62, .56, .74)):
        m = m & s.a
        s.px[m] = (s.px[m] * np.array(k)).astype(np.uint8)

    def outline(s):
        """Garis tepi luar 1 px, warna gelap dari piksel tetangganya."""
        a, p = s.a.copy(), s.px.copy()
        for dx, dy in ((0, -1), (0, 1), (-1, 0), (1, 0)):   # tetangga atas menang terakhir
            sh = np.zeros_like(a)
            q = np.zeros_like(p)
            ys, yd = slice(max(0, -dy), s.h - max(0, dy)), slice(max(0, dy), s.h - max(0, -dy))
            xs, xd = slice(max(0, -dx), s.w - max(0, dx)), slice(max(0, dx), s.w - max(0, -dx))
            sh[yd, xd], q[yd, xd] = a[ys, xs], p[ys, xs]
            for y, x in zip(*np.nonzero(sh & ~a)):
                s.px[y, x] = line_of(q[y, x])
                s.a[y, x] = True
        return s

    def blit(s, o, x, y):
        m = o.a
        yy, xx = np.nonzero(m)
        k = (yy + y >= 0) & (yy + y < s.h) & (xx + x >= 0) & (xx + x < s.w)
        yy, xx = yy[k], xx[k]
        s.px[yy + y, xx + x] = o.px[yy, xx]
        s.a[yy + y, xx + x] = True

    def rgba(s):
        return Image.fromarray(np.dstack([s.px, s.a.astype(np.uint8) * 255]), "RGBA")


def strip(cs):
    o = C(sum(c.w for c in cs), max(c.h for c in cs))
    x = 0
    for c in cs:
        o.blit(c, x, o.h - c.h)
        x += c.w
    return o


# ---------------------------------------------------------------- pohon
LEAVES = [[(0, 0), (1, 0), (2, 0), (1, 1), (0, 1)], [(0, 0), (1, 0), (0, 1), (-1, 0)],
          [(0, 0), (1, 0), (1, 1), (2, 1)], [(0, 0), (-1, 1), (0, 1), (1, 0)]]


def foliage(c, clumps, rp, rng, hi=0.0):
    """Gumpalan daun: tiap gumpal bola berdaun; yang depan (bawah) menutup bayang gumpal belakang."""
    xs = np.array(clumps, float)
    gx, gy = (xs[:, 0] - xs[:, 2]).min(), (xs[:, 1] - xs[:, 2]).min()
    gw, gh = (xs[:, 0] + xs[:, 2]).max() - gx, (xs[:, 1] + xs[:, 2]).max() - gy
    for x, y, r in sorted(clumps, key=lambda q: q[1]):
        d2 = (c.X - x) ** 2 + ((c.Y - y) * 1.12) ** 2
        c.put(d2 < (r - 1.2) ** 2, rp, 1)
        n = int(r * r * 1.5)
        a, q = rng.uniform(0, 6.283, n), np.sqrt(rng.uniform(0, 1, n))
        lx, ly = np.cos(a) * q, np.sin(a) * q
        nz = np.sqrt(np.maximum(0, 1 - q * q))
        li = lx * L[0] + ly * L[1] + nz * L[2]
        px, py = x + lx * (r - 1.5), y + ly * (r - 1.5) / 1.12
        gl = (px - gx) / gw * L[0] + (py - gy) / gh * L[1] * 1.3 + .6
        v = 1.6 + li * 1.85 + gl * 1.6 + rng.normal(0, .22, n) + hi
        for i in np.argsort(li + rng.normal(0, .12, n)):
            val = min(v[i], 4.4) if rng.random() > .16 else v[i]
            for ox, oy in LEAVES[rng.integers(4)]:
                X, Y = int(px[i] + ox), int(py[i] + oy)
                if 1 <= X < c.w - 1 and 1 <= Y < c.h - 1:
                    c.dot(X, Y, rp, max(1, val + .5))


def trunk(c, x, y0, y1, w0, w1, rng, rp="bark", bend=0.0):
    for y in range(int(y0), int(y1) + 1):
        t = (y - y0) / max(1, y1 - y0)
        w = w0 + (w1 - w0) * t + max(0, t - .78) * 10 * (w1 / 6)
        mx = x + bend * np.sin(t * 3)
        for X in range(int(round(mx - w / 2)), int(round(mx + w / 2))):
            u = (X + .5 - mx) / (w / 2)
            v = 3.1 - u * 1.4 - (1 - t) * .9
            if (X * 7 + y // 3 * 5) % 6 == 0:
                v -= 1
            c.dot(X, y, rp, max(1, v + .5))


def branch(c, x, y, a, ln, w, rng, rp="bark", depth=0, tips=None):
    """Cabang rekursif."""
    n = int(ln)
    for i in range(n):
        a += rng.normal(0, .09)
        x += np.cos(a)
        y += np.sin(a)
        ww = max(1, round(w * (1 - .5 * i / n)))
        for k in range(ww):
            c.dot(x + k - ww // 2, y, rp, 4 if k == 0 and ww > 1 else (2 if k == ww - 1 else 3))
    if tips is not None:
        tips.append((x, y))
    if ln > 5:
        for s in (-1, 1):
            branch(c, x, y, a + s * rng.uniform(.35, .75), ln * rng.uniform(.55, .75), w * .6, rng, rp, depth + 1, tips)


def tree_oak():
    out = []
    sets = [[(24, 13, 10), (13, 20, 10), (35, 20, 10), (24, 24, 11), (11, 30, 8), (37, 30, 9), (24, 34, 9)],
            [(20, 12, 9), (32, 16, 10), (11, 22, 9), (24, 23, 11), (38, 27, 8), (14, 32, 9), (29, 33, 10)],
            [(27, 12, 10), (15, 16, 9), (36, 23, 10), (10, 26, 8), (23, 26, 11), (33, 34, 8), (17, 35, 8)]]
    for i, s in enumerate(sets):
        rng = np.random.default_rng(10 + i)
        c = C(48, 56)
        trunk(c, 24, 34, 54, 6, 7, rng, bend=[1, -1, .5][i])
        c.dark(c.Y < 45)
        foliage(c, s, "grass" if i != 1 else "forest", rng, hi=-.1 if i != 1 else .45)
        out.append(c.outline())
    return strip(out)


def tree_peach():
    out = []
    sets = [[(24, 13, 9), (13, 19, 9), (36, 19, 9), (24, 24, 9), (9, 29, 7), (39, 30, 7)],
            [(17, 13, 9), (31, 13, 9), (9, 23, 7), (24, 22, 9), (38, 24, 8), (31, 32, 7)],
            [(28, 11, 9), (15, 15, 8), (38, 21, 8), (9, 25, 7), (24, 24, 10), (15, 33, 6)]]
    for i, s in enumerate(sets):
        rng = np.random.default_rng(40 + i)
        c = C(48, 56)
        trunk(c, 24, 36, 54, 5, 6, rng, bend=[2.5, -2.5, 2][i])
        for a in (-2.5, -1.95, -1.2, -.6):
            branch(c, 24, 38, a + rng.normal(0, .1), 10, 3, rng)
        c.a[:, :3] = c.a[:, -3:] = False
        c.dark(c.Y < 40, (.8, .72, .85))
        foliage(c, s, "peach", rng, hi=.25)
        for k in range(16):    # kelopak putih & celah tua supaya bunga terbaca
            x, y, r = s[rng.integers(len(s))]
            X, Y = x + rng.normal(0, r * .45), y + rng.normal(0, r * .4)
            if 2 < X < 45 and 2 < Y < 40:
                c.dot(X, Y, "peach", 5)
                if k % 3 == 0:
                    c.dot(X + 1, Y + 1, "cloth_r", 3)
        c.outline()
        for k in range(5):
            c.dot(24 + rng.integers(-15, 16), 54 - rng.integers(0, 4), "peach", 4)
        out.append(c)
    return strip(out)


def pine(seed, rp, snow, h=60, w=40, tiers=6, lean=0):
    rng = np.random.default_rng(seed)
    c = C(w, h)
    cx = w // 2
    trunk(c, cx, h - 14, h - 2, 5, 5, rng)
    c.dark(c.Y < h - 7)
    top, bot = 2, h - 10
    for i in range(tiers, 0, -1):       # bawah dulu, tingkat atas menimpa
        yb = top + (bot - top) * (i / tiers) ** .92
        yt = max(top, yb - (bot - top) / tiers * 1.95)
        hw = 3.5 + (w / 2 - 5.5) * (i / tiers) ** .85 + rng.uniform(-1, .6)
        mx = cx + lean * (1 - i / tiers)
        for x in range(int(mx - hw), int(mx + hw) + 1):
            u = (x + .5 - mx) / hw
            if abs(u) >= 1:
                continue
            tooth = [0, 1, 2, 1, 0][(x + i * 2) % 5]      # ujung dahan bergerigi
            y1 = yb - 1.8 * abs(u) ** 2 * 2 + tooth - (0 if (x + i) % 7 else 1)
            y0 = yt + (yb - yt) * abs(u) ** .9 * .9
            for y in range(int(y0), int(y1) + 1):
                if not 1 <= y < h - 1 or not 1 <= x < w - 1:
                    continue
                t = (y - y0) / max(1, y1 - y0)
                v = 3.55 - t * 1.5 - u * 1.05 + (.75 if (x * 2 + y + i) % 5 == 0 else 0) - (.6 if (x - y + i) % 4 == 0 else 0)
                if y >= y1 - 1:
                    v = 1.2 if u > -.1 else 2
                c.dot(x, y, rp, np.clip(v + .5, 1, 5))
                if snow:
                    cap = .42 + .2 * np.sin(x * 1.1 + i * 2) - .1 * u
                    if t < cap:
                        c.dot(x, y, "snow", np.clip(4.3 - u * 1.2 - t * 1.6 + .5, 1.5, 5))
    return c.outline()


def tree_pine():
    return strip([pine(1, "pine", 0), pine(2, "pine", 0, tiers=7, lean=1), pine(3, "pine", 0, tiers=5, lean=-1)])


def tree_snowpine():
    return strip([pine(4, "pine", 1), pine(5, "pine", 1, tiers=5, lean=-1), pine(6, "pine", 1, tiers=7, lean=1)])


def tree_bamboo():
    out = []
    for i in range(3):
        rng = np.random.default_rng(70 + i)
        c = C(32, 56)
        stalks = sorted([(16 + dx + rng.integers(-1, 2), 54 - abs(dx) // 4 - rng.integers(0, 3), top, ln)
                         for dx, top, ln in zip([-6, 5, -1, 1][:3 + (i == 1)], rng.permutation([4, 8, 13, 18]), rng.uniform(-4, 4, 4))],
                        key=lambda q: q[1])
        for x, y0, top, ln in stalks:
            tone = rng.uniform(-.35, .3)
            seg = rng.integers(6, 9)
            for y in range(y0, top, -1):
                t = (y0 - y) / (y0 - top)
                X = x + ln * t * t
                node = (y0 - y) % seg == seg - 1
                w = 3 if t < .55 else 2
                for k in range(w):
                    v = [4, 3, 2][k] if w == 3 else [4, 2][k]
                    c.dot(X + k, y, "bamboo", (5 if k == 0 else 1.6) if node else v + tone + .5)
            for k in range(11):          # sembur daun runcing dari ruas atas
                t = rng.uniform(.35, 1)
                X, Y = x + ln * t * t + 1, y0 - (y0 - top) * t
                s = rng.choice([-1, 1])
                v = rng.choice([2, 3, 4, 4]) + (s < 0) * .5
                for q in range(3):
                    ang = rng.uniform(-.1, .95)
                    n = rng.integers(4, 8)
                    for m in range(n):
                        xx, yy = X + s * np.cos(ang) * (m + 1), Y + np.sin(ang) * (m + 1) + (m * m) * .04
                        if 1 <= xx < 31 and 1 <= yy < 50:
                            c.dot(xx, yy, "bamboo", v if m < n - 1 else v + .6)
                            if 0 < m < n - 2:
                                c.dot(xx, yy + 1, "bamboo", v - 1)
        out.append(c.outline())
    return strip(out)


def tree_dead():
    out = []
    for i in range(3):
        rng = np.random.default_rng(91 + i * 3)
        c = C(40, 48)
        trunk(c, 20, 24, 46, 4, 6, rng, "ash", bend=[1.5, -2, 1][i])
        for a, l in ((-2.35, 12), (-1.5, 13), (-.85, 12)):
            branch(c, 20, 26, a + rng.normal(0, .15), l, 3, rng, "ash")
        c.a[:1] = c.a[:, :1] = c.a[:, -1:] = False
        for k in range(3):
            c.dot(19 + rng.integers(0, 3), 34 + k * 4, "ash", 0)
        out.append(c.outline())
    return strip(out)


# ---------------------------------------------------------------- batu & objek kecil
def facets(c, cx, cy, rx, ry, seed, rp, n=11, moss=None, base=2.9, flat=.82):
    """Batu bersudut: selubung cembung dari bidang acak, tiap bidang satu nada."""
    rng = np.random.default_rng(seed)
    a = np.linspace(0, 6.283, n, False) + rng.uniform(-.25, .25, n)
    tilt = rng.uniform(.25, 1.0, n)
    N = np.stack([np.cos(a) * np.sin(tilt * 1.5), np.sin(a) * np.sin(tilt * 1.5), np.cos(tilt * 1.5)], -1)
    N = np.vstack([N, [[-.1, -.25, .96]]])
    d = np.append(rng.uniform(.68, .92, n), .62)
    x, y = (c.X + .5 - cx) / rx, (c.Y + .5 - cy) / ry
    z = np.stack([(d[i] - N[i, 0] * x - N[i, 1] * y) / N[i, 2] for i in range(len(N))])
    k, zz = z.argmin(0), z.min(0)
    m = (zz > 0) & (x * x + y * y < 1.15) & (y < flat)
    v = base + (N[k] @ L - .45) * 3.0 + (noise(c.w, c.h, .8, seed) - .5) * .7
    v[(np.roll(k, 1, 1) != k) & (N[k] @ L > .35)] += .8      # rusuk terang
    v[m & (y > flat - .3)] -= .7
    c.put(m, rp, np.clip(v, 1, 5))
    if moss:
        mm = m & (N[k][..., 1] < .15) & (noise(c.w, c.h, 1.6, seed + 5) > .62)
        c.put(mm, moss, np.clip(v - .5, 1, 3.4))
    return m


def rock():
    out = []
    for i, g in enumerate([[(12, 11.5, 10.5, 9.3)], [(8.5, 11.5, 7.2, 9), (17, 14, 5.6, 5.6)], [(14, 11.5, 8.6, 9.3), (5.5, 14.8, 4.2, 4.4)]]):
        c = C(24, 20)
        for j, (x, y, a, b) in enumerate(g):
            facets(c, x, y, a, b, 7 * i + j + 3, "stone", moss="grass" if j == 0 else None)
        out.append(c.outline())
    return strip(out)


def ore():
    c = C(20, 20)
    m = facets(c, 10, 11, 9.4, 9.5, 21, "stone", base=2.5)
    for x, y, s in ((6, 6, 2), (11, 8, 3), (6, 12, 2), (14, 13, 2), (10, 14, 1), (13, 4, 1)):
        for dy in range(s + 1):
            for dx in range(s + 1):
                if dx + dy <= s + (s > 1) - 1 + 1 and not (dx == s and dy == s):
                    c.dot(x + dx, y + dy, "gold", 5 if dx + dy == 0 else 4 - dx)
        c.dot(x + s, y + s, "stone", 0)
    return c.outline()


def flower_leaf(c, x0, y0, x1, y1, rp, v, w=2):
    """Daun lengkung dengan urat."""
    n = int(max(abs(x1 - x0), abs(y1 - y0)) * 2)
    for t in np.linspace(0, 1, n):
        x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t - np.sin(t * 3.14) * 1.6
        k = max(1, round(w * np.sin(min(1, t + .15) * 3.0)))
        for j in range(k):
            c.dot(x, y + j, rp, v - j)


def herb():
    c = C(16, 16)
    for x1, y1, v in ((1, 9, 3), (14, 8, 3), (3, 5, 4), (12, 5, 4)):
        flower_leaf(c, 8, 13, x1, y1, "teal" if v == 3 else "bamboo", v, 2)
    c.line(7, 13, 7, 5, "bamboo", 4)
    c.line(8, 13, 8, 5, "bamboo", 2)
    for x, y in ((7, 2), (5, 4), (9, 4), (7, 5)):       # buah roh biru
        c.rect(x, y, 2, 2, "qi", 3)
        c.dot(x, y, "qi", 5)
        c.dot(x + 1, y + 1, "qi", 2)
    return c.outline()


def lotus():
    c = C(16, 16)
    e = ((c.X - 7.5) / 7) ** 2 + ((c.Y - 11.5) / 3.2) ** 2
    c.put(e < 1, "teal", 3 + (e > .62) * (c.X < 8) * 1.0 - (c.Y > 12))
    c.line(8, 12, 12, 14, "teal", 1)
    c.line(3, 10, 6, 11, "teal", 5)
    def petal(cx, tx, ty, w, v):
        for y in range(ty, 12):
            t = (y - ty) / (11 - ty)
            hw = w * np.sin(min(1, t * .8 + .12) * 3.14) ** .8
            mx = tx + (cx - tx) * t
            for x in range(int(round(mx - hw)), int(round(mx + hw))):
                c.dot(x, y, "peach", v + (x < mx) - (t > .75) + (t < .2))
    petal(8, 2, 6, 2, 3); petal(8, 14, 6, 2, 2)
    petal(8, 4, 3, 2.2, 3); petal(8, 12, 3, 2.2, 3)
    petal(8, 8, 1, 2.6, 4)
    c.rect(7, 9, 2, 1, "gold", 4)
    return c.outline()


def flame():
    c = C(16, 16)
    for x1, y1 in ((2, 12), (13, 12), (4, 9), (12, 9)):
        flower_leaf(c, 8, 14, x1, y1, "volcano", 4, 2)
    c.line(7, 14, 7, 8, "volcano", 3)
    c.line(8, 14, 8, 8, "volcano", 2)
    fl = ["...#....", "..##..#.", ".###.##.", ".######.", "########", "########", "########", ".######.", "..####.."]
    for y, r in enumerate(fl):
        for x, q in enumerate(r):
            if q == "#":
                d = np.hypot((x - 3.5) * 1.1, (y - 6) * .75)
                c.dot(x + 4, y + 1, "fire", 5 if d < 1.3 else 4 if d < 2.5 else 3 if d < 3.6 else 2)
    return c.outline()


def lantern():
    c = C(16, 32)
    c.rect(3, 4, 2, 26, "wood", 3); c.put((c.X == 3) & (c.Y > 3) & (c.Y < 30), "wood", 4); c.rect(5, 5, 1, 25, "wood", 1)
    c.rect(1, 28, 7, 3, "stone", 3); c.rect(1, 28, 6, 1, "stone", 5); c.rect(6, 29, 2, 2, "stone", 2)
    c.rect(2, 4, 11, 2, "wood", 3); c.rect(2, 4, 11, 1, "wood", 5); c.dot(13, 3, "wood", 4); c.dot(1, 3, "wood", 4)
    c.line(6, 9, 8, 6, "wood", 2)
    c.rect(10, 6, 1, 3, "gold", 3)
    c.rect(8, 9, 5, 1, "gold", 4); c.rect(8, 19, 5, 1, "gold", 2)
    e = ((c.X - 10) / 4.6) ** 2 + ((c.Y - 14) / 4.9) ** 2
    m = (e < 1) & (c.Y > 9) & (c.Y < 19)
    d = np.hypot((c.X - 9.4) / 4.2, (c.Y - 14) / 5)
    c.put(m, "fire", np.clip(5.2 - d * 3.2, 2, 5))
    c.put(m & ((c.X == 7) | (c.X == 12)), "fire", 2)
    c.rect(10, 20, 1, 4, "cloth_r", 4); c.dot(9, 23, "cloth_r", 3); c.dot(11, 23, "cloth_r", 3)
    return c.outline()


def shard(c, x, yb, h, w, lean, rp="crystal"):
    """Prisma kristal tiga sisi."""
    tip = x + lean
    for y in range(int(yb - h), int(yb) + 1):
        t = (yb - y) / h
        cap = np.clip((1 - t) / .28, 0, 1)
        hw = w / 2 * cap
        mx = x + lean * t
        for X in range(int(round(mx - hw)), int(round(mx + hw)) + (cap > .25)):
            u = (X + .5 - mx) / max(.6, hw)
            v = 4 if u < -.35 else 3 if u < .35 else 2
            if t > .74:
                v += 1
            if abs(u + .35) < 1.1 / max(1, hw) and .1 < t < .74:
                v = 5
            v -= (1 - t) * .9
            c.dot(X, y, rp, np.clip(v + .5, 1, 5))


def crystal():
    c = C(24, 36)
    shard(c, 7, 29, 19, 6, -3); shard(c, 17, 29, 16, 6, 4)
    shard(c, 12, 32, 30, 9, 0)
    shard(c, 5, 32, 10, 5, -2); shard(c, 18, 33, 11, 5, 1)
    c.outline()
    for i, x in enumerate((4.5, 9.5, 14.5, 19.5)):
        facets(c, x, 32 + i % 2 * .6, 3.6, 3.4, 60 + i, "stone", n=7)
    return c.outline()


def tuft():
    out = []
    for i in range(4):
        rng = np.random.default_rng(130 + i)
        c = C(12, 12)
        for x0 in rng.permutation([3, 4, 5, 6, 7, 8]):
            s = (x0 - 5.5) * .55 + rng.normal(0, .3)
            h = rng.integers(5, 10) - abs(x0 - 5.5) * .6
            v = rng.choice([2, 3, 3, 4])
            for k in range(int(h)):
                t = k / h
                c.dot(np.clip(x0 + s * t * t * 2.4, 0, 11), 11 - k, "grass", v - (t < .25) + (t > .7))
        if i == 3:
            for x, y in ((3, 3), (8, 2)):
                c.dot(x, y, "gold", 4); c.dot(x + 1, y, "snow", 5); c.dot(x - 1, y, "snow", 5); c.dot(x, y - 1, "snow", 5); c.dot(x, y + 1, "snow", 4)
        out.append(c)
    return strip(out)


def reed():
    out = []
    for i in range(2):
        rng = np.random.default_rng(150 + i)
        c = C(12, 18)
        for x0 in (2, 4, 5, 7, 8, 9):
            h, s, v = rng.integers(8, 14), (x0 - 5.5) * .5 + rng.normal(0, .4), rng.choice([2, 3, 4])
            for k in range(h):
                t = k / h
                c.dot(np.clip(x0 + s * t * t * 1.6, 0, 11), 17 - k, "bamboo", v - (t < .3) + (t > .8))
        for x0, h in (((4, 14), (8, 11)) if i == 0 else ((6, 15), (3, 10))):
            c.line(x0, 17, x0, 18 - h, "bamboo", 3)
            c.rect(x0, 18 - h, 2, 5, "wood", 3); c.rect(x0, 18 - h, 1, 4, "wood", 4)
            c.dot(x0, 17 - h, "sand", 3)
        out.append(c)
    return strip(out)


# ---------------------------------------------------------------- tanah
S = 64


def voronoi(n, seed, w=S, h=S, sx=1.0, relax=4):
    """Sel periodik: (id, jarak ke tepi sel, dx, dy dari pusat)."""
    rng = np.random.default_rng(seed)
    p = rng.uniform(0, 1, (n, 2)) * [w, h]
    Y, X = np.mgrid[0:h, 0:w] + .5
    for it in range(relax + 1):
        dx = (X[None] - p[:, 0, None, None] + w / 2) % w - w / 2
        dy = (Y[None] - p[:, 1, None, None] + h / 2) % h - h / 2
        d = np.hypot(dx * sx, dy)
        k = d.argmin(0)
        if it < relax:
            p = np.array([[p[i, 0] + dx[i][k == i].mean(), p[i, 1] + dy[i][k == i].mean()] if (k == i).any() else p[i] for i in range(n)]) % [w, h]
    s = np.sort(d, 0)
    g = np.take_along_axis
    return k, s[1] - s[0], g(dx, k[None], 0)[0], g(dy, k[None], 0)[0]


def wput(c, x, y, rp, v):
    c.dot(x % S, y % S, rp, v)


def sprinkle(c, seed, n, fn):
    """Taburan berjarak (Poisson) yang membungkus tepi."""
    rng = np.random.default_rng(seed)
    pts = []
    for _ in range(n * 60):
        x, y = rng.integers(0, S, 2)
        if all(np.hypot((x - a + 32) % 64 - 32, (y - b + 32) % 64 - 32) > 40 / np.sqrt(n) for a, b in pts):
            pts.append((x, y))
            fn(int(x), int(y), rng)
        if len(pts) == n:
            break


def soft(rp, i, j, f):
    """Warna di antara dua anak tangga ramp, supaya tanah tenang."""
    a, b = np.array(ramp(rp)[i], float), np.array(ramp(rp)[j], float)
    return tuple(int(q) for q in a + (b - a) * f)


def base(c, seed, cols, cuts, s=5.0, sy=None):
    """Bercak lembut beberapa nada berdekatan."""
    n = noise(S, S, s, seed, sy) * .8 + noise(S, S, 1.6, seed + 1) * .2
    n = np.argsort(np.argsort(n, axis=None)).reshape(S, S) / (S * S)
    i = np.searchsorted(cuts, n)
    c.px[:] = np.array(cols, np.uint8)[i]
    c.a[:] = True
    return n


def blades(c, seed, n, rp, lo, hi):
    def f(x, y, r):
        for k in range(r.integers(2, 4)):
            xx = x + k * 2
            wput(c, xx, y, rp, lo); wput(c, xx + (k > 0), y - 1, rp, hi)
            if r.random() < .5:
                wput(c, xx + (k > 0), y - 2, rp, hi)
    sprinkle(c, seed, n, f)


def g_sand():
    c = C(S, S)
    base(c, 1, [soft("sand", 3, 2, .22), ramp("sand")[3], soft("sand", 3, 4, .4)], [.25, .72])
    w = np.sin((c.Y * 2 * np.pi * 5 / S) + np.sin(c.X * 2 * np.pi / S) * 1.7 + np.sin(c.X * 4 * np.pi / S + 1) * .7)
    n = noise(S, S, 4, 9)
    c.px[(w > .93) & (n > .52)] = soft("sand", 3, 2, .4)
    c.px[(np.roll(w, -1, 0) > .93) & (n > .56) & (w <= .93)] = soft("sand", 3, 4, .85)
    def f(x, y, r):
        wput(c, x, y, "sand", 5); wput(c, x + 1, y, "sand", 4); wput(c, x, y + 1, "sand", 1); wput(c, x + 1, y + 1, "sand", 1)
    sprinkle(c, 3, 5, f)
    return c


def g_grass():
    c = C(S, S)
    base(c, 11, [soft("grass", 3, 2, .38), ramp("grass")[3], soft("grass", 3, 4, .3)], [.24, .76], 6)
    blades(c, 12, 30, "grass", 2, 4)
    def f(x, y, r):
        k = r.choice(["snow", "gold", "peach"])
        wput(c, x, y, "gold" if k != "gold" else "fire", 3)
        for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            wput(c, x + a, y + b, k, 4)
    sprinkle(c, 14, 3, f)
    return c


def leaf_litter(c, seed, n, cols):
    def f(x, y, r):
        rp, v = cols[r.integers(len(cols))]
        s = r.choice([-1, 1])
        wput(c, x, y, rp, v); wput(c, x + s, y, rp, v); wput(c, x + s, y - 1, rp, v + 1); wput(c, x + 1, y + 1, "forest", 1)
    sprinkle(c, seed, n, f)


def g_forest():
    c = C(S, S)
    base(c, 21, [soft("forest", 2, 1, .4), ramp("forest")[2], soft("forest", 2, 3, .75)], [.28, .72], 6)
    blades(c, 22, 20, "forest", 1, 4)
    leaf_litter(c, 23, 16, [("dirt", 2), ("dirt", 3), ("forest", 4)])
    return c


def g_bamboo():
    c = C(S, S)
    base(c, 31, [soft("bamboo", 2, 1, .35), ramp("bamboo")[2], soft("bamboo", 2, 3, .5)], [.28, .72], 6)
    def f(x, y, r):
        sx, v = r.choice([-1, 1]), r.choice([3, 4])
        rp = r.choice(["bamboo", "bamboo", "sand"])
        for k in range(r.integers(3, 6)):
            wput(c, x + k * sx, y + k // 2, rp, v if k else v - 1)
    sprinkle(c, 32, 30, f)
    return c


def g_snow():
    c = C(S, S)
    n = base(c, 41, [soft("snow", 3, 2, .3), ramp("snow")[3], soft("snow", 3, 4, .6), ramp("snow")[4]], [.16, .42, .74], 8, 5)
    def f(x, y, r):
        wput(c, x, y, "snow", 5)
        if r.random() < .4:
            for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                wput(c, x + a, y + b, "snow", 5)
    sprinkle(c, 42, 12, f)
    return c


def g_stone():
    c = C(S, S)
    k, e, dx, dy = voronoi(17, 51)
    rng = np.random.default_rng(5)
    t = rng.uniform(-.25, .25, 17)[k] + (dx * L[0] + dy * L[1]) * .035 + (noise(S, S, 2, 53) - .5) * .5
    pal = [soft("stone", 3, 2, .75), soft("stone", 3, 2, .4), soft("stone", 3, 2, .12), soft("stone", 3, 4, .25)]
    c.px[:] = np.array(pal, np.uint8)[np.clip(np.floor(t * 2 + 2), 0, 3).astype(int)]
    c.a[:] = True
    cr = (e < 1.1) & (noise(S, S, 3, 55) > .3)
    c.px[cr] = soft("stone", 2, 1, .35)
    c.px[np.roll(cr, 1, 0) & ~cr] = soft("stone", 3, 4, .55)
    return c


def g_ash():
    c = C(S, S)
    base(c, 61, [soft("ash", 2, 1, .4), ramp("ash")[2], soft("ash", 2, 3, .55)], [.28, .74], 5)
    def f(x, y, r):
        wput(c, x, y, "ash", 4); wput(c, x + 1, y, "ash", 3); wput(c, x, y + 1, "ash", 1); wput(c, x + 1, y + 1, "ash", 1)
    sprinkle(c, 62, 12, f)
    k, e, _, _ = voronoi(7, 63)
    m = (e < 1.0) & (noise(S, S, 4, 64) > .5)
    c.put(m, "volcano", 1)
    c.put(m & (noise(S, S, 2, 65) > .86), "lava", 1)
    return c


def g_path():
    """Batu hampar tak beraturan dengan nat."""
    c = C(S, S)
    k, e, dx, dy = voronoi(26, 71, sx=.8, relax=6)
    rng = np.random.default_rng(7)
    t = rng.choice([0, 1, 1, 2], 26)[k]
    pal = [soft("path", 3, 2, .4), ramp("path")[3], soft("path", 3, 4, .4)]
    c.px[:] = np.array(pal, np.uint8)[t]
    c.a[:] = True
    li = dx * L[0] + dy * L[1]
    rim = (e < 3.0)
    c.px[rim & (li > 1.5)] = soft("path", 3, 4, .85)
    c.px[rim & (li < -1.5)] = soft("path", 3, 2, .75)
    c.px[(noise(S, S, 1.2, 74) > .95) & ~rim] = soft("path", 3, 2, .6)
    c.px[e < 1.3] = soft("path", 2, 1, .45)
    c.px[(e < 1.3) & (noise(S, S, 1.6, 73) > .84)] = (84, 98, 80)
    return c


def g_seabed():
    c = C(S, S)
    mix = lambda i, f: tuple(int(a + (b - a) * f) for a, b in zip(ramp("sand")[i], ramp("water")[3]))
    base(c, 81, [mix(2, .55), mix(3, .52), mix(3, .4)], [.3, .75], 6)
    k, e, _, _ = voronoi(12, 82)
    c.px[(e < 1.6) & (noise(S, S, 3, 83) > .4)] = mix(3, .38)      # kaustik samar
    def f(x, y, r):
        wput(c, x, y, "stone", 4); wput(c, x + 1, y, "stone", 3); wput(c, x, y + 1, "stone", 2); wput(c, x + 1, y + 1, "stone", 1)
    sprinkle(c, 84, 7, f)
    return c


def g_burnt():
    c = C(S, S)
    base(c, 91, [ramp("ash")[0], soft("ash", 1, 0, .4), ramp("ash")[1], soft("ash", 2, 1, .3)], [.2, .45, .82], 4)
    blades(c, 92, 16, "ash", 0, 3)
    def f(x, y, r):
        wput(c, x, y, "lava", 3); wput(c, x + 1, y, "lava", 1); wput(c, x, y + 1, "lava", 1)
    sprinkle(c, 93, 6, f)
    return c


def g_bridge():
    c = C(S, S)
    rng = np.random.default_rng(100)
    for r in range(8):
        off, tone = [0, 32][r % 2], rng.uniform(-.3, .3)
        g = noise(S, 8, 6, 110 + r, .5)
        m = (c.Y // 8) == r
        v = np.zeros((S, S)); v[r * 8:r * 8 + 8] = 2.9 + tone + (g - .5) * 1.1
        c.put(m, "wood", np.clip(v, 2, 4))
        c.put(m & (c.Y % 8 == 0), "wood", 4)
        c.put(m & (c.Y % 8 == 7), "wood", 1)
        c.put(m & ((c.X + off) % 64 == 15), "wood", 1)
        for x in (13, 17):
            wput(c, x - off, r * 8 + 3, "metal", 1); wput(c, x - off, r * 8 + 2, "metal", 3)
    return c


def g_lava():
    """Lelehan jingga, kerak gelap mengapung."""
    c = C(S, S)
    k, e, dx, dy = voronoi(11, 121, relax=1)
    n = noise(S, S, 3.5, 122)
    h = e + (n - .5) * 9
    c.px[:] = np.array([ramp("lava")[4], soft("lava", 3, 4, .45), ramp("lava")[3], soft("lava", 3, 2, .55), ramp("lava")[2]], np.uint8)[
        np.clip(np.floor(h * .75 + 1.2), 0, 4).astype(int)]
    c.a[:] = True
    crust = h > 7.5
    c.put(crust, "volcano", 2 + (dx * L[0] + dy * L[1] > 2) * 1.0 - (n < .5) * .6)
    c.put(crust & ~np.roll(crust, -1, 0), "volcano", 0)
    c.put(crust & ~np.roll(crust, 1, 0), "volcano", 3)
    return c


GROUND_FN = [g_sand, g_grass, g_forest, g_snow, g_stone, g_ash, g_path, g_seabed, g_burnt, g_bridge, g_lava, g_bamboo]


def ground():
    return strip([f() for f in GROUND_FN])


# ---------------------------------------------------------------- hamparan besar (ulangan 256 px, dibaca terrain.gdshader)
def paving():
    """Batu hampar jalan & pelataran: ubin kecil-besar, retak, lumut di nat."""
    n, w = 350, 256
    c = C(w, w)
    k, e, dx, dy = voronoi(n, 71, w, w, sx=.8, relax=3)
    rng = np.random.default_rng(7)
    t = rng.choice([0, 1, 1, 1, 2], n)[k]
    pal = [soft("path", 3, 2, .4), ramp("path")[3], soft("path", 3, 4, .4)]
    c.px[:] = np.array(pal, np.uint8)[t]
    c.a[:] = True
    li = dx * L[0] + dy * L[1]
    rim = e < 3.0
    c.px[rim & (li > 1.5)] = soft("path", 3, 4, .85)
    c.px[rim & (li < -1.5)] = soft("path", 3, 2, .75)
    c.px[(noise(w, w, 1.2, 74) > .96) & ~rim] = soft("path", 3, 2, .6)
    crack = (np.abs(noise(w, w, 7, 75) - .5) < .012) & (rng.random(n) < .22)[k] & ~rim     # retak di sebagian batu
    c.px[crack] = soft("path", 2, 3, .3)
    c.px[e < 1.3] = soft("path", 2, 1, .45)
    moss = noise(w, w, 11, 76)
    c.px[(e < 1.3) & (moss > .66)] = (84, 98, 80)
    c.px[(e < 2.4) & (moss > .86) & (noise(w, w, 1.3, 77) > .45)] = (88, 116, 76)
    return c


def emblem():
    """Tatahan pelataran sekte: cincin, delapan trigram, dan yin-yang."""
    w, h = 176, 132
    c = C(w, h)
    x, y = c.X + .5 - w / 2, (c.Y + .5 - h / 2) * w / h
    r, a = np.hypot(x, y), np.arctan2(y, x)
    d = lambda i, j, f=0.: soft("path", i, j, f)
    c.px[:] = d(3, 4, .25)
    c.a[:] = r < 86
    ring = lambda r0, r1, col: c.px.__setitem__((r >= r0) & (r < r1), col)
    ring(83, 86, d(2, 1, .4)); ring(80, 83, d(4, 5)); ring(66, 80, soft("stone", 3, 2, .45)); ring(64, 66, d(2, 1, .4)); ring(62, 64, d(4, 5))
    for q in range(16):                                       # nat radial pada cincin gelap
        m = (np.abs(np.sin(a - (q + .5) * np.pi / 8)) * r < .8) & (np.cos(a - (q + .5) * np.pi / 8) > 0) & (r > 66) & (r < 80)
        c.px[m] = soft("stone", 2, 1, .3)
    for q, bits in enumerate((7, 3, 5, 1, 0, 4, 2, 6)):          # trigram: garis utuh atau terputus
        t = q * np.pi / 4 - np.pi / 2
        u, v = x * np.cos(t) + y * np.sin(t), -x * np.sin(t) + y * np.cos(t)
        for j in range(3):
            m = (np.abs(u - (45 + j * 5.4)) < 1.5) & (np.abs(v) < 9 + j) & ((bits >> j & 1 == 1) | (np.abs(v) > 2.2))
            c.px[m] = soft("roof", 2, 3, .25)
    R = 34
    ring(R, R + 3, soft("gold", 2, 3, .35)); ring(R + 3, R + 4, d(2, 1, .4))
    yin = (r < R) & (((x > 0) | (np.hypot(x, y + R / 2) < R / 2)) & ~(np.hypot(x, y - R / 2) < R / 2))
    c.px[r < R] = d(4, 5, .45)
    c.px[yin] = soft("roof", 1, 2, .55)
    for sg, col in ((1, d(4, 5, .45)), (-1, soft("roof", 1, 2, .55))):
        c.px[np.hypot(x, y + sg * R / 2) < 5.5] = col
    lt = noise(w, h, 3, 81)                                    # aus terinjak
    m = (lt > .8) & c.a
    c.px[m] = (c.px[m] * .75 + np.array(ramp("path")[3]) * .25).astype(np.uint8)
    c.a &= ~((noise(w, h, 1.6, 82) > .985) & (r > 20))
    return c


# ---------------------------------------------------------------- tebing
def cliff():
    """Muka batu mulus mendatar 128 x 32: baris batu, salju, vulkanik. Dipahat dari pilar bertingkat; bibirnya digambar shader."""
    W = 128
    out = C(W, 96)
    for r, rp in enumerate(["stone", "stone", "volcano"]):
        rng = np.random.default_rng(300 + r)
        c = C(W, 32)
        def tier(y0, y1, lo, hi, tone0):
            """Satu undak pilar dari y0 (berombak) sampai y1."""
            cuts = [0]
            while cuts[-1] < W - hi: cuts.append(cuts[-1] + int(rng.integers(lo, hi)))
            wob = [np.round((noise(1, 32, 1, 400 + r * 90 + y0 * 7 + q, 3)[:, 0] - .5) * 3).astype(int) for q in range(len(cuts))]
            for q, x0 in enumerate(cuts):
                nx = (q + 1) % len(cuts)
                x1 = cuts[nx] + (W if nx == 0 else 0)
                top = y0 + (int(rng.integers(-3, 4)) if y0 else 0)
                tone, jy = rng.uniform(-.45, .45), int(rng.integers(6, 15))
                for y in range(top, y1):
                    a, b = x0 + wob[q][y], x1 + wob[nx][y]
                    for x in range(a, b):
                        u = (x - a) / max(1, b - a - 1)
                        v = 3.5 - u * 1.5 + tone + tone0
                        k = y - top - jy - int(u * 3)
                        if u > .2 and k == 0: v -= 1.2
                        elif u > .2 and k == 1: v += .7
                        if x == b - 1: v = .8
                        elif x == a: v += .6
                        if y0 and y == top: v = 4.4           # punggung undak menangkap cahaya
                        elif y0 and y == top + 1: v += .5
                        c.dot(x % W, y, rp, np.clip(v + .5, 0, 4))
                if y0:
                    for x in range(x0 + wob[q][top], x1 + wob[nx][top]): c.dot(x % W, top - 1, rp, 1)
                if rp == "volcano" and rng.random() < .3:     # urat magma
                    for y in range(max(top + 3, 4), min(top + 13, y1 - 1)): c.dot((x1 + wob[nx][y] - 1) % W, y, "lava", 3 if y % 5 else 2)
        tier(0, 32, 7, 13, .1)
        tier(16, 32, 6, 12, -.45)
        out.blit(c, 0, r * 32)
    return out


def wall_earth():
    c = C(16, 28)
    n = noise(16, 28, 1.2, 201, 2.2)
    top = c.Y < 11
    c.put(top, "dirt", 3.7 + (noise(16, 28, 1.4, 202) - .5) * 1.6)
    c.put((c.Y == 10) | (c.Y == 11), "dirt", 5)
    c.put(c.Y > 11, "dirt", np.clip(3.3 - (c.Y - 12) / 16 * 1.5 + (n - .5) * 2.2, 1, 4))
    for x, y, w, h in ((1, 14, 6, 4), (9, 16, 5, 5), (3, 21, 5, 4)):
        c.rect(x, y, w, h, "stone", 3); c.rect(x, y, w, 1, "stone", 4); c.rect(x + w - 1, y + 1, 1, h - 1, "stone", 2)
        c.rect(x, y + h, w, 1, "dirt", 1)
    for x in (2, 6, 12):
        c.line(x, 11, x, 13, "grass", 3); c.dot(x + 1, 11, "grass", 4); c.dot(x, 14, "grass", 2)
    c.put(c.Y == 0, "dirt", 1); c.put(c.Y == 27, "dirt", 0)
    c.put((c.X == 0) & (c.Y > 11), "dirt", 1); c.put((c.X == 15) & (c.Y > 11), "dirt", 0)
    for x, y in ((0, 0), (15, 0)):
        c.a[y, x] = False
    return c


# ---------------------------------------------------------------- bangunan
def roof(c, cx, y0, y1, wt, wb, lift, rp="roof", ridge=True, per=4, rows=4.0, power=1.9):
    """Atap lengkung: badan cekung, sudut melenting, genteng berkolom, bubungan emas."""
    H = y1 - y0
    U, T = np.meshgrid(np.linspace(-1, 1, int(wb * 6)), np.linspace(0, 1, int(H * 6)))
    w = wt + (wb - wt) * T ** power
    X = np.floor(cx + U * w).astype(int)
    Y = np.floor(y0 + T * (H - lift * np.abs(U) ** 3.2)).astype(int)
    ok = (X >= 0) & (X < c.w) & (Y >= 0) & (Y < c.h)
    t, u, m = np.zeros((c.h, c.w)), np.zeros((c.h, c.w)), np.zeros((c.h, c.w), bool)
    t[Y[ok], X[ok]], u[Y[ok], X[ok]], m[Y[ok], X[ok]] = T[ok], U[ok], True
    m = ndi.binary_closing(m, np.ones((1, 3)))
    k = (c.X - int(cx)) % per
    prof = np.array([.9, .3, -.3, -1.0] if per == 4 else [.8, 0, -.9])[k]
    sl = t * H / rows
    notch = (np.floor(sl) != np.floor(np.roll(sl, 1, 0))) & (k != per - 1)
    v = 2.55 + prof + t * .8 - u * .55 - notch * .8
    c.put(m, rp, np.clip(v, 1, 4))
    c.put(m & (np.roll(notch, 1, 0)) & (k == 0) & (u < .5), rp, 5)
    # ujung genteng di bibir atap
    b1 = m & ~np.roll(m, -1, 0)
    b2 = m & ~np.roll(m, -2, 0) & ~b1
    c.put(b1, rp, np.where((k == 1) | (k == 0), 1.5, 0))
    c.put(b2, rp, np.where((k == 1) | (k == 0), 5, 1))
    # jurai miring
    for s in (-1, 1):
        for q in np.linspace(0, 1, int(H * 4)):
            ww = wt + (wb - wt) * q ** power
            x = cx + s * (ww - (1.5 if s > 0 else .5)); y = y0 + q * (H - lift)
            c.dot(x, y, rp, 5 if s < 0 else 4); c.dot(x - s, y, rp, 4 if s < 0 else 3); c.dot(x - s, y + 1, rp, 1); c.dot(x, y + 1, rp, 2)
        ex, ey = cx + s * wb - (s > 0), y1 - lift            # ujung melenting
        for i, (a, b) in enumerate(((0, 0), (1, -1), (2, -2), (2, -3))):
            c.dot(ex + s * a, ey + b, "gold", 4 - (s > 0) + (i == 3))
            c.dot(ex + s * a - s, ey + b, rp, 3)
        for q in (.35, .55, .75):                             # patung kecil penjaga
            if wb > 34:
                ww = wt + (wb - wt) * q ** power
                c.dot(cx + s * (ww - 1), y0 + q * (H - lift) - 1, "gold", 4)
    if ridge:
        x0, x1 = int(cx - wt - 1), int(cx + wt + 1)
        c.rect(x0, y0 - 2, x1 - x0, 4, rp, 3); c.rect(x0, y0 - 2, x1 - x0, 1, rp, 5); c.rect(x0, y0 + 1, x1 - x0, 1, rp, 1)
        for x in range(x0 + 2, x1 - 2, 6):
            c.dot(x, y0, "gold", 4); c.dot(x + 1, y0, "gold", 2)
        for s, x in ((-1, x0), (1, x1 - 1)):                  # chiwen
            for a, b, q in ((0, -2, 3), (0, -3, 4), (0, -4, 4), (-1, -5, 5), (-2, -5, 4), (-1, -2, 3), (-1, -3, 3), (1, -1, 2), (0, -1, 3), (0, 0, 2)):
                c.dot(x - s * a * -1, y0 + b, "gold", q)
    return m


def under(c, x, y, w, h=4):
    """Bayangan atap jatuh ke dinding."""
    c.dark((c.X >= x) & (c.X < x + w) & (c.Y >= y) & (c.Y < y + h), (.5, .44, .66))
    c.dark((c.X >= x) & (c.X < x + w) & (c.Y == y + h) & ((c.X + c.Y) % 2 == 0), (.62, .56, .74))


def column(c, x, y0, y1, w=4, rp="redwood"):
    for k in range(w):
        c.rect(x + k, y0, 1, y1 - y0, rp, [4, 3, 3, 2, 1][k] if w > 3 else [4, 3, 1][k])
    c.rect(x - 1, y1 - 2, w + 2, 2, "stone", 3); c.rect(x - 1, y1 - 2, w + 1, 1, "stone", 4)


def lattice(c, x, y, w, h, lit=True):
    """Jendela/pintu kisi bercahaya hangat."""
    c.rect(x, y, w, h, "redwood", 1)
    rp = "gold" if lit else "black"
    m = (c.X > x) & (c.X < x + w - 1) & (c.Y > y) & (c.Y < y + h - 1)
    c.put(m, rp, 3.9 - (c.Y - y) / h * 1.1)
    g = m & (((c.X - x) % 3 == 0) | ((c.Y - y) % 4 == 0))
    c.put(g, "redwood", 2)


def beam(c, x, y, w):
    """Balok berlukis + dougong."""
    c.rect(x, y, w, 4, "teal", 2); c.rect(x, y, w, 1, "teal", 1); c.rect(x, y + 3, w, 1, "gold", 2)
    for k in range(x + 2, x + w - 3, 7):
        c.rect(k, y + 1, 3, 1, "gold", 4); c.rect(k, y + 2, 3, 1, "blue", 4); c.dot(k + 1, y + 2, "cloth_r", 4)


def plinth(c, x, y, w, h):
    c.rect(x, y, w, h, "path", 3); c.rect(x, y, w, 2, "path", 5); c.rect(x, y + 2, w, 1, "path", 2)
    for r in range(y + 3, y + h):
        for k in range(x, x + w):
            j = (k + ((r - y - 3) // 4) * 5) % 10
            if (r - y - 3) % 4 == 3 or j == 0:
                c.dot(k, r, "path", 2)
            elif j == 1:
                c.dot(k, r, "path", 4)
    c.rect(x, y + h - 1, w, 1, "path", 1)


def stairs(c, x, y, w, n, dy=2):
    for i in range(n):
        c.rect(x - i // 2, y + i * dy, w + (i // 2) * 2, dy, "path", 5); c.rect(x - i // 2, y + i * dy + dy - 1, w + (i // 2) * 2, 1, "path", 2)
    for s in (x - 4, x + w + 1):
        c.rect(s, y - 1, 3, n * dy + 1, "path", 4); c.rect(s + 2, y - 1, 1, n * dy + 1, "path", 2); c.rect(s, y - 1, 3, 1, "path", 5)


def hang_lantern(c, x, y):
    c.dot(x + 1, y - 1, "gold", 3); c.rect(x - 1, y + 1, 6, 3, "cloth_r", 3); c.rect(x, y, 4, 5, "cloth_r", 4); c.rect(x, y, 4, 1, "gold", 4); c.rect(x + 1, y + 1, 2, 3, "fire", 4); c.rect(x + 4, y + 1, 1, 3, "cloth_r", 2)
    c.rect(x, y + 4, 4, 1, "gold", 2); c.rect(x + 1, y + 5, 1, 2, "cloth_r", 4); 


def b_hall():
    c = C(144, 112)
    plinth(c, 6, 97, 132, 14)
    # lantai bawah
    c.rect(18, 68, 108, 30, "plaster", 3); c.rect(18, 90, 108, 8, "redwood", 2); c.rect(18, 90, 108, 1, "redwood", 4)
    for x in (24, 43, 89, 108):
        lattice(c, x, 74, 13, 15)
    for x in (62, 72):
        lattice(c, x, 74, 10, 24)
        c.rect(x, 88, 10, 9, "redwood", 3); c.rect(x + 1, 89, 8, 1, "redwood", 4); c.rect(x + 2, 91, 6, 4, "redwood", 2)
    c.rect(70, 85, 1, 2, "gold", 5); c.rect(73, 85, 1, 2, "gold", 5)
    beam(c, 14, 66, 116)
    under(c, 14, 66, 116, 8)
    for x in (15, 37, 57, 83, 103, 125):
        column(c, x, 69, 99)
    under(c, 14, 66, 116, 5)
    # lantai atas
    c.rect(38, 30, 68, 16, "redwood", 2)
    for x in range(42, 100, 12):
        lattice(c, x, 35, 10, 9)
    beam(c, 36, 29, 72); under(c, 36, 29, 72, 6)
    roof(c, 72, 44, 68, 38, 67, 6, ridge=False, rows=4.5)
    c.rect(36, 41, 72, 4, "roof", 2); c.rect(36, 41, 72, 1, "roof", 5); c.rect(36, 44, 72, 1, "roof", 0)
    # papan nama di antara atap
    roof(c, 72, 8, 32, 30, 48, 6, rows=4.5)
    c.rect(61, 33, 22, 11, "gold", 2); c.rect(61, 33, 22, 1, "gold", 4); c.rect(62, 34, 20, 9, "blue", 1)
    for gx in (64, 70, 76):       # tiga aksara emas
        for a, b in ((0, 1), (1, 1), (2, 1), (3, 1), (1, 0), (1, 2), (1, 3), (2, 4), (0, 5), (3, 5), (2, 3), (0, 3)) if gx != 70 else ((1, 0), (1, 1), (1, 2), (0, 2), (2, 2), (3, 2), (0, 4), (1, 4), (2, 4), (3, 4), (2, 5), (1, 6)):
            c.dot(gx + a, 35 + b, "gold", 5 if b < 3 else 4)
    stairs(c, 58, 99, 28, 6)
    for x in (30, 50, 91, 111):
        hang_lantern(c, x, 74)
    lion = ["..###...", ".#####..", ".##o###.", ".######.", "..#####.", ".######.", ".#######", ".##.####", ".##.####"]
    for sx, x in ((1, 45), (-1, 91)):                          # singa batu di sisi tangga
        c.rect(x - 1, 105, 10, 6, "stone", 3); c.rect(x - 1, 105, 10, 1, "stone", 5); c.rect(x + 7, 106, 2, 5, "stone", 2); c.rect(x - 1, 110, 10, 1, "stone", 1)
        for y, r in enumerate(lion):
            for k, q in enumerate(r):
                if q != ".":
                    X = x + (k if sx > 0 else 7 - k)
                    c.dot(X, 96 + y, "stone", 0 if q == "o" else 5 if y == 0 or X < x + 3 else 4 if X < x + 5 else 2)
                    if y == 8 or (y + 1 < 9 and lion[y + 1][k] == "."): c.dot(X, 96 + y, "stone", 2)
    return c.outline()


def b_house():
    c = C(80, 72)
    plinth(c, 7, 62, 66, 9)
    c.rect(12, 38, 56, 25, "plaster", 4); c.rect(12, 56, 56, 7, "wood", 2); c.rect(12, 56, 56, 1, "wood", 4)
    c.put((c.Y > 40) & (c.Y < 56) & (c.X > 12) & (c.X < 68) & (noise(80, 72, 2, 3) > .85), "plaster", 3)
    lattice(c, 18, 44, 13, 10); lattice(c, 49, 44, 13, 10)
    c.rect(34, 42, 12, 21, "wood", 1)
    for x in (35, 40):
        c.rect(x, 43, 5, 19, "wood", 3); c.rect(x, 43, 1, 19, "wood", 4); c.rect(x + 1, 45, 3, 7, "gold", 3); c.rect(x + 2, 45, 1, 7, "wood", 2); c.rect(x + 1, 48, 3, 1, "wood", 2)
    c.dot(39, 54, "gold", 5); c.dot(40, 54, "gold", 4)
    c.rect(12, 37, 56, 3, "wood", 3); c.rect(12, 39, 56, 1, "wood", 1)
    under(c, 10, 37, 60, 7)
    for x in (11, 31, 46, 66):
        column(c, x, 39, 64, 3, "wood")
    under(c, 10, 37, 60, 3)
    roof(c, 40, 9, 39, 22, 36, 6, rows=4.5)
    stairs(c, 34, 64, 12, 3)
    hang_lantern(c, 27, 44); hang_lantern(c, 50, 44)
    # pot & guci
    c.rect(13, 58, 6, 6, "teal", 3); c.rect(13, 58, 2, 5, "teal", 4); c.rect(12, 57, 8, 1, "teal", 5); c.rect(18, 59, 1, 5, "teal", 1)
    foliage(c, [(16, 53, 5)], "bamboo", np.random.default_rng(4))
    return c.outline()


def b_pagoda():
    c = C(64, 128)
    plinth(c, 6, 117, 52, 10)
    fl = [(118, 21, 28), (94, 17.5, 24), (72, 14, 20), (52, 10.5, 16)]      # dasar, setengah dinding, setengah atap
    for i, (yb, hw, rw) in enumerate(fl):
        yt = yb - 15 + i
        x0, w = int(32 - hw), int(hw * 2)
        c.rect(x0, yt - 2, w, yb - yt + 2, "plaster", 4)
        nn = [5, 5, 3, 3][i]
        for j in range(nn):
            ww = w / nn
            x = int(x0 + ww * j)
            if j == nn // 2:
                c.rect(x + 1, yt + 2, int(ww) - 1, yb - yt - 2, "redwood", 1); c.rect(x + 2, yt + 3, int(ww) - 3, yb - yt - 3, "gold", 4); c.rect(x + int(ww) // 2 + 1, yt + 2, 1, yb - yt - 2, "redwood", 2)
            else:
                lattice(c, x + 2, yt + 3, int(ww) - 2, 7 if i < 3 else 6)
        under(c, x0, yt - 2, w, 5)
        for j in range(nn + 1):
            column(c, int(round(x0 + (w - 3) * j / nn)), yt, yb, 3)
        under(c, x0 - 1, yt - 2, w + 2, 3)
        if i:                                                              # langkan
            c.rect(x0 - 2, yb - 5, w + 4, 1, "redwood", 5)
            for x in range(x0 - 2, x0 + w + 2, 3):
                c.rect(x, yb - 4, 1, 4, "redwood", 3)
            c.rect(x0 - 2, yb - 1, w + 4, 2, "redwood", 2)
    for i in range(3):          # atap tiap lantai, bawah dulu
        yb, hw, rw = fl[i]
        yn = fl[i + 1][0]
        roof(c, 32, yn, yb - 12 + i, fl[i + 1][1] + 2, rw, 4, ridge=False, rows=3.5, per=4, power=1.6)
        c.rect(int(32 - fl[i + 1][1] - 3), yn - 1, int(fl[i + 1][1] * 2 + 6), 2, "redwood", 2)
        for s in (-1, 1):
            c.dot(32 + s * rw - (s > 0), yb - 13 + i, "gold", 5); c.dot(32 + s * rw - (s > 0), yb - 12 + i, "gold", 3)
    roof(c, 32, 22, 41, 2.5, 18, 4, ridge=False, rows=3.5, power=1.5)
    # puncak menara
    for y, w, v in ((22, 8, 3), (21, 6, 4), (20, 4, 3), (18, 6, 4), (17, 6, 3), (15, 4, 3), (13, 5, 4), (11, 3, 3), (9, 4, 4), (7, 2, 4)):
        c.rect(32 - w // 2, y, w, 2, "gold", v); c.rect(32 - w // 2, y, 1, 2, "gold", 5); c.rect(32 + w - w // 2 - 1, y, 1, 2, "gold", 2)
    c.rect(31, 3, 2, 5, "gold", 5); c.rect(31, 2, 1, 2, "fire", 5)
    stairs(c, 26, 119, 12, 4)
    return c.outline()


def b_forge():
    c = C(72, 64)
    plinth(c, 4, 56, 64, 7)
    c.rect(8, 30, 56, 27, "black", 2)
    for y in range(30, 56, 5):
        for x in range(8 + (y // 5 % 2) * 4, 64, 8):
            c.rect(x, y, 7, 4, "stone", 2); c.rect(x, y, 7, 1, "stone", 3)
    # tungku
    c.rect(12, 34, 24, 23, "dirt", 2)
    for y in range(34, 57, 4):
        for x in range(12 + (y // 4 % 2) * 3, 36, 6):
            c.rect(x, y, min(5, 36 - x), 3, "redwood", 2); c.rect(x, y, min(5, 36 - x), 1, "redwood", 3)
    e = ((c.X - 23.5) / 8) ** 2 + ((c.Y - 53) / 12) ** 2
    m = (e < 1) & (c.Y < 56)
    c.put((e < 1.45) & (c.Y < 56), "stone", 2); c.put(m, "black", 1)
    d = np.hypot((c.X - 23.5) / 8, (c.Y - 54) / 11) + (noise(72, 64, 1.1, 9, 2) - .5) * .5
    c.put(m & (d < .95), "fire", np.clip(5.6 - d * 4.2, 1, 5))
    for x in range(17, 31, 3):
        c.rect(x, 54, 2, 2, "lava", 1); c.dot(x, 54, "lava", 4)
    # rak pedang
    c.rect(42, 36, 20, 2, "wood", 4); c.rect(42, 38, 20, 1, "wood", 1); c.rect(42, 47, 20, 1, "wood", 3)
    for x, h in ((44, 13), (49, 15), (54, 12), (59, 14)):
        c.rect(x, 38, 1, h, "metal", 5); c.rect(x + 1, 38, 1, h - 1, "metal", 3); c.rect(x - 1, 38, 4, 1, "gold", 4); c.rect(x, 34, 2, 4, "cloth_r", 3)
    under(c, 8, 30, 56, 5)
    for x in (6, 37, 62):
        column(c, x, 30, 58, 4, "wood")
    under(c, 5, 30, 62, 3)
    # cerobong lalu atap
    c.rect(50, 1, 11, 18, "stone", 2); c.rect(50, 1, 4, 18, "stone", 3); c.rect(49, 1, 13, 3, "stone", 4); c.rect(58, 4, 3, 15, "stone", 1); c.rect(51, 1, 9, 1, "black", 1)
    roof(c, 36, 9, 33, 20, 32, 5, "volcano", rows=4.5)
    # landasan & palu
    c.rect(43, 57, 6, 5, "wood", 2); c.rect(43, 57, 2, 5, "wood", 3)
    c.rect(39, 52, 15, 3, "metal", 3); c.rect(39, 52, 15, 1, "metal", 5); c.rect(43, 55, 7, 2, "metal", 1); c.dot(38, 52, "metal", 4)
    c.rect(46, 51, 5, 1, "lava", 4)
    c.rect(57, 53, 8, 9, "wood", 3); c.rect(57, 53, 2, 9, "wood", 4); c.rect(63, 53, 2, 9, "wood", 2); c.rect(57, 55, 8, 1, "metal", 2); c.rect(57, 60, 8, 1, "metal", 2); c.rect(58, 53, 6, 1, "water", 4)
    return c.outline()


def b_cauldron():
    c = C(32, 36)
    for x, s in ((6, -1), (15, 0), (24, 1)):          # kaki
        c.rect(x, 26, 3, 8, "gold", 2); c.rect(x, 26, 1, 8, "gold", 3); c.rect(x - 1, 32, 4, 2, "gold", 3)
    for x, h in ((10, 5), (12, 7), (18, 7), (21, 5), (13, 4), (19, 4)):
        c.rect(x, 34 - h, 2, h, "fire", 3); c.rect(x, 35 - h // 2 - 1, 2, h // 2, "fire", 5); c.dot(x, 33 - h, "fire", 2)
    c.line(9, 34, 22, 33, "wood", 2, 2)
    e = ((c.X - 15.5) / 13) ** 2 + ((c.Y - 19) / 9.5) ** 2
    m = (e < 1) & (c.Y > 11)
    nx, ny = (c.X - 15.5) / 13, (c.Y - 19) / 9.5
    v = 1.7 + (nx * L[0] + ny * L[1] + np.sqrt(np.maximum(0, 1 - e)) * L[2]) * 2.6
    c.put(m, "gold", np.clip(v, 1, 4.4))
    c.put(m & (c.Y == 16), "gold", 1); c.put(m & (c.Y == 23), "gold", 1)
    for x in range(6, 27, 4):
        c.rect(x, 18, 3, 1, "teal", 4); c.rect(x, 18, 1, 3, "teal", 3); c.rect(x + 2, 20, 1, 1, "teal", 3); c.dot(x + 2, 21, "teal", 2)
    rim = ((c.X - 15.5) / 13.5) ** 2 + ((c.Y - 10.5) / 4.2) ** 2
    c.put(rim < 1, "gold", np.where(c.X < 13, 4.6, 3)); c.put((rim < 1) & (c.Y > 12), "gold", 3)
    inn = ((c.X - 15.5) / 11) ** 2 + ((c.Y - 10) / 2.9) ** 2
    c.put(inn < 1, "teal", 3 + (inn < .45) - (c.Y < 9) * 1.5)
    for x, y in ((10, 10), (17, 11), (20, 9), (14, 9)):
        c.dot(x, y, "bamboo", 5); c.dot(x + 1, y, "teal", 5)
    for s, x in ((-1, 2), (1, 27)):                    # gagang
        c.rect(x, 4, 3, 6, "gold", 3); c.rect(x, 4, 3, 1, "gold", 5); c.rect(x + 1, 6, 1, 3, "gold", 0)
    return c.outline()


def b_gate():
    c = C(80, 64)
    for x in (9, 28, 47, 66):
        c.rect(x - 2, 56, 9, 7, "path", 3); c.rect(x - 2, 56, 9, 1, "path", 5); c.rect(x + 5, 57, 2, 6, "path", 2); c.rect(x - 2, 62, 9, 1, "path", 1)
        column(c, x, 24, 57, 5)
    beam(c, 6, 31, 68); beam(c, 24, 23, 32)
    c.rect(6, 35, 68, 2, "redwood", 3); c.rect(6, 36, 68, 1, "redwood", 1)
    c.rect(31, 24, 18, 11, "gold", 3); c.rect(31, 24, 18, 1, "gold", 5); c.rect(32, 25, 16, 9, "blue", 1)
    for gx in (34, 41):
        for a, b in ((0, 1), (1, 1), (2, 1), (3, 1), (4, 1), (2, 0), (2, 2), (1, 3), (3, 3), (0, 5), (1, 4), (3, 4), (4, 5), (2, 5), (2, 6)):
            c.dot(gx + a, 26 + b, "gold", 5)
    under(c, 6, 28, 22, 4); under(c, 52, 28, 22, 4)
    for cx, w in ((14, 14), (66, 14)):
        roof(c, cx, 19, 31, 8, w - 1, 3, rows=3.5)
    roof(c, 40, 7, 25, 16, 25, 5, rows=4)
    hang_lantern(c, 19, 40); hang_lantern(c, 57, 40)
    return c.outline()


# ---------------------------------------------------------------- UI
def panel():
    c = C(48, 48)
    d = np.minimum.reduce([c.X, c.Y, 47 - c.X, 47 - c.Y])
    a = np.ones((48, 48), bool)
    c.put(a, "black", 2)
    tl = (c.X + c.Y) < 47
    c.put(d == 0, "gold", 0); c.put(d == 1, "gold", np.where(tl, 4, 2)); c.put(d == 2, "gold", np.where(tl, 3, 1)); c.put(d == 3, "black", 0)
    c.put((d == 4), "blue", 1); c.put(d == 5, "black", 1)
    c.px[(d == 6)] = (31, 31, 54)
    for sx, sy in ((0, 0), (1, 0), (0, 1), (1, 1)):            # sudut awan (huiwen)
        pat = ["111111111", "144444441", "14333333.", "143111...", "1431541..", "1431411..", "143111...", "143......", "11......."]
        for y, r in enumerate(pat):
            for x, q in enumerate(r):
                if q != ".":
                    c.dot(47 - x if sx else x, 47 - y if sy else y, "gold", int(q) if q != "1" else 0 if min(x, y) == 0 else 1)
    for x, y in ((0, 0), (47, 0), (0, 47), (47, 47)):
        c.a[y, x] = False
    return c


def button():
    c = C(48, 24)
    d = np.minimum.reduce([c.X, c.Y, 47 - c.X, 23 - c.Y])
    c.put(np.ones((24, 48), bool), "teal", np.where(c.Y < 12, 2, 1.4))
    c.put(d == 0, "gold", 0); c.put(d == 1, "gold", np.where(c.Y < 12, 4, 2)); c.put(d == 2, "teal", np.where(c.Y < 12, 3, 0))
    for x in (0, 47):
        for y in (0, 23):
            c.a[y, x] = False
            s, t = (1 if x == 0 else -1), (1 if y == 0 else -1)
            c.dot(x + s, y + t, "gold", 0); c.dot(x + 2 * s, y + 2 * t, "gold", 5); c.dot(x + 3 * s, y + 2 * t, "gold", 3); c.dot(x + 2 * s, y + 3 * t, "gold", 3)
    return c


def slot():
    c = C(32, 32)
    d = np.minimum.reduce([c.X, c.Y, 31 - c.X, 31 - c.Y])
    tl = (c.X + c.Y) < 31
    r = np.hypot(c.X - 15.5, c.Y - 15.5)
    c.put(np.ones((32, 32), bool), "black", np.where(r < 11, 2, 1))
    c.put(d == 0, "gold", 0); c.put(d == 1, "gold", np.where(tl, 3, 2)); c.put(d == 2, "black", np.where(tl, 0, 3)); c.put((d == 3) & tl, "black", 0)
    for x, y in ((0, 0), (31, 0), (0, 31), (31, 31)):
        c.a[y, x] = False
        s, t = (1 if x == 0 else -1), (1 if y == 0 else -1)
        c.dot(x + s, y + t, "gold", 5); c.dot(x + 2 * s, y + t, "gold", 4); c.dot(x + s, y + 2 * t, "gold", 4)
    return c


# ---------------------------------------------------------------- layar judul
def hexs(s):
    return np.array([[int(h[i:i + 2], 16) for i in (0, 2, 4)] for h in s.split()], float)


def dith(field, cols, w, h, amt=1.0):
    """Gradien indeks pecahan -> warna dengan dither teratur."""
    b = np.tile(BAYER, (h // 4 + 1, w // 4 + 1))[:h, :w]
    i = np.clip(np.floor(field + (b - .5) * amt + .5), 0, len(cols) - 1).astype(int)
    return cols[i].astype(np.uint8)


def title():
    W, H = 480, 270
    c = C(W, H)
    c.a[:] = True
    X, Y = c.X, c.Y
    sky = hexs("0b0f33 10183f 17214f 222b63 343576 4c4088 6b4c96 8f5a9e b56c9f d8839a f0a094 fcc49c")
    mx, my, mr = 330, 92, 47
    d = np.hypot(X - mx, Y - my)
    c.px[:] = dith((Y / 205.0) ** 1.25 * 10.5 + np.clip(1 - d / 190, 0, 1) ** 2 * 3.2, sky, W, H)
    rng = np.random.default_rng(3)
    for _ in range(170):
        x, y = rng.integers(0, W), int(rng.uniform(0, 1) ** 1.6 * 150)
        if d[y, x] > mr + 24:
            b = rng.random()
            c.px[y, x] = (hexs("8f8fd0 cfd3ff fff6e0")[0 if b < .55 else 1 if b < .9 else 2]) if y < 95 else (150, 130, 190)
            if b > .965 and 2 < x < W - 2 and y > 2:
                for a, e in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    c.px[y + e, x + a] = (120, 125, 200)
    # bulan
    m = d < mr
    n = noise(W, H, 7, 5) * .6 + noise(W, H, 3, 6) * .4
    c.px[m] = dith(3.4 - ((X - mx) * -L[0] + (Y - my) * -L[1]) / mr * .9 - (n > .63) * 1.0, hexs("e6b79a f4d3ab fce9c4 fff6dc fffdf2"), W, H, .5)[m]
    ring = (d >= mr) & (d < mr + 3)
    c.px[ring] = (250, 205, 175)
    # awan tipis melintang
    def wisp(y0, th, seed, col, lo, x0=0, x1=W):
        q = noise(W, 40, 22, seed, 2.2)
        for k in range(40):
            y = y0 + k - 20
            env = 1 - abs(k - 20) / th
            if env > 0 and 0 <= y < H:
                mm = (q[k] * env > lo) & (X[0] >= x0) & (X[0] < x1)
                c.px[y, mm] = c.px[y, mm] * .35 + np.array(col) * .65
    wisp(66, 12, 21, (180, 116, 168), .52)
    wisp(110, 14, 22, (244, 178, 160), .5)
    wisp(34, 10, 24, (86, 76, 150), .55)

    def mountains(peaks, seed, cols, mist, base_y, fade, rough=5):
        """Puncak karst: sisi kiri terang, kanan gelap, kaki larut dalam kabut."""
        r = np.random.default_rng(seed)
        prof = np.full(W, 999.0); own = np.zeros(W)
        j = (noise(W, 1, 2.0, seed)[0] - .5) * rough + (noise(W, 1, 7, seed + 1)[0] - .5) * rough * 2
        for px, py, pw in peaks:
            dx = np.abs(X[0] - px) / pw
            y = py + (base_y - py) * (1 - np.exp(-dx ** 1.45 * 1.2)) + j * np.clip(dx * 2, .25, 1)
            k = y < prof
            prof[k], own[k] = y[k], px
        s = noise(W, H, 3.2, seed + 2, 9); s2 = noise(W, H, 1.3, seed + 3, 3.5)
        side = (X - own[None] + (s - .5) * 34 + np.sin(Y * .21) * 3) / 14.0
        v = 2.7 - np.clip(side, -1.3, 1.3) + (s2 - .5) * 1.7
        rimlit = (Y - prof[None]) < 2.2
        v = np.where(rimlit & (side < .6), 4.4, v)
        mk = Y >= prof[None]
        col = dith(v, cols, W, H, .7).astype(float)
        t = np.clip((Y - (base_y - fade)) / fade, 0, 1) ** 1.4
        b = np.tile(BAYER, (H // 4 + 1, W // 4 + 1))[:H, :W]
        t = np.floor(t * 6 + b) / 6
        col = col * (1 - t[..., None]) + np.array(mist) * t[..., None]
        c.px[mk] = np.clip(col, 0, 255).astype(np.uint8)[mk]
        return prof

    mountains([(20, 118, 26), (70, 96, 24), (118, 128, 28), (176, 108, 22), (228, 134, 24), (400, 112, 26), (452, 92, 28)], 31,
              hexs("6a4f94 7a5a9c 8d67a4 a678ab c48db0"), (240, 168, 160), 200, 80)
    mountains([(-6, 100, 34), (44, 138, 22), (100, 118, 20), (148, 150, 24), (205, 146, 20), (262, 156, 22), (418, 142, 22), (478, 118, 26)], 41,
              hexs("383a7a 464486 5a5294 7763a2 a07cae"), (224, 150, 164), 226, 90)

    def cloudbank(y0, seed, cols, n, rr, amp, flat):
        """Lautan awan: gumpal bola bercahaya."""
        r = np.random.default_rng(seed)
        ps = sorted([(r.uniform(-20, W + 20), y0 + r.normal(0, amp) + np.sin(i) * amp * .4, r.uniform(*rr)) for i in range(n)], key=lambda q: q[1])
        q = noise(W, H, 2.0, seed + 1)
        for x, y, a in ps:
            nx, ny = (X - x) / a, (Y - y) / (a * .62)
            e = nx * nx + ny * ny + (q - .5) * .34
            mm = (e < 1) & (ny < flat)
            v = 1.35 + (nx * L[0] + ny * L[1] * 1.25 + np.sqrt(np.maximum(0, 1 - e)) * L[2]) * 2.7 - np.clip(ny, 0, 1) * 1.0
            c.px[mm] = dith(v, cols, W, H, .55)[mm]

    cloudbank(204, 51, hexs("a4699e c483a6 e3a0a8 f7c0ac ffe0c4"), 90, (9, 22), 5, 2)
    c.px[Y > 212] = (138, 92, 154)

    # puncak utama di depan bulan, dengan pagoda dan jembatan
    pr = mountains([(330, 130, 25), (300, 160, 18), (366, 158, 17)], 61, hexs("141c44 1d2a56 2b3f6c 456488 7d9ca8"), (200, 134, 162), 246, 74, 6)
    dark_im = b_pagoda()
    small = dark_im.rgba().resize((32, 64), Image.NEAREST)      # setengah ukuran, tetap tajam
    a = np.array(small)
    pm = a[..., 3] > 0
    py, px = 72, 314
    reg = c.px[py:py + 64, px:px + 32]
    col = a[..., :3].astype(float)
    lum = col.mean(-1)
    pcol = hexs("0c1030 18204a 263868 3f6488 86b4b0")[np.clip((lum / 46), 0, 4).astype(int)]
    warm = (col[..., 0] > 180) & (col[..., 2] < 110)
    pcol[warm] = (255, 206, 110)
    reg[pm] = pcol[pm].astype(np.uint8)
    for x, s in ((299, 3), (293, 2), (306, 2), (367, 3), (374, 2), (360, 2), (316, 2), (346, 3), (352, 2), (311, 2)):   # pinus kecil
        y = int(pr[x]) + 3
        for k in range(s * 3):
            hw = (k % 3) + k // 3
            c.rect(x - hw, y - s * 3 + k, hw * 2 + 1, 1, [tuple(int(z) for z in q) for q in hexs("0c1838 12264a 1b3a5a 2c5870 4c8088 4c8088")], 2)
    for x0, y0, ln in ((341, 172, 46), (317, 180, 36)):          # air terjun
        for k in range(ln):
            w = 1 + k // 16
            c.px[y0 + k, x0 - w // 2:x0 + w // 2 + 1] = (226, 236, 250) if (k * 3) % 7 else (160, 180, 220)
            if k % 2: c.px[y0 + k, x0 - w // 2 - 1] = (120, 140, 190)
    cloudbank(226, 71, hexs("6d4f94 9365a0 bd80a8 e2a2ae fbcdbc"), 95, (10, 26), 6, 2)
    c.px[Y > 238] = (90, 70, 138)
    cloudbank(250, 75, hexs("3f3678 5a4a8e 8462a2 ab7cae d49fb4"), 80, (14, 32), 6, 2)
    cloudbank(270, 77, hexs("28265e 3a3372 54478a 745a9c 9a74ac"), 50, (18, 38), 5, 2)
    # burung bangau
    for x, y, s in ((236, 74, 1), (250, 66, 1), (262, 78, 0), (222, 86, 0), (276, 62, 0)):
        for k in range(1, 6 + s * 2):
            yy = y - int(2.6 * np.sin(k * .55)) + (k > 4)
            for q in (-1, 1):
                c.px[yy, x + q * k] = (255, 246, 236) if k < 5 + s else (150, 140, 190)
        c.px[y:y + 2, x - 1:x + 2] = (255, 250, 240)

    # tebing depan kiri: pertapa berjubah memandang bulan di bawah pinus tua
    fg = C(W, H)
    j = (noise(W, 1, 3, 81)[0] - .5) * 7
    edge = 206 + j + np.clip((X[0] - 128) / 26, 0, 9) ** 2.6 * 6 + np.clip((28 - X[0]) / 28, 0, 1) * -16
    s, s2 = noise(W, H, 2.4, 82, 6), noise(W, H, 1.0, 83, 2.5)
    mk = Y >= edge[None]
    dep = Y - edge[None]
    rk = [tuple(int(z) for z in q) for q in hexs("080b22 10163a 1a2450 2a3a6a 47608c 93a9b8")]
    fg.put(mk, rk, np.clip(2.3 + (s - .5) * 2.6 + (s2 - .5) * 1.4 - dep * .022 + (np.roll(s, 2, 1) < s) * .5, .5, 4))
    gr = [tuple(int(z) for z in q) for q in hexs("0b1a2c 10293a 194048 2a6056 4e8a64 a6c67e")]
    fg.put(mk & (dep < 3 + 4 * noise(W, H, 1.2, 84, 9)), gr, 3.2 + (s2 - .5) * 2 + (dep < 1.5) * 1.2)
    # akar dan pinus tua melengkung
    bk = [tuple(int(z) for z in q) for q in hexs("0a0a20 171433 2a2146 45335a 6e5070 a8809a")]
    pth = [(18, 214), (24, 190), (20, 165), (32, 140), (54, 122), (78, 112)]
    def limb(ps, w0, w1):
        P = np.array(ps, float)
        tt = np.linspace(0, len(P) - 1, 400)
        xs, ys = np.interp(tt, range(len(P)), P[:, 0]), np.interp(tt, range(len(P)), P[:, 1])
        xs, ys = ndi.gaussian_filter1d(xs, 22, mode="nearest"), ndi.gaussian_filter1d(ys, 22, mode="nearest")
        for i in range(400):
            w = w0 + (w1 - w0) * i / 400
            for k in range(int(-w / 2), int(w / 2) + 1):
                v = 3.4 - k / max(1, w) * -2.6 + ((i // 5 + k) % 4 == 0) * -1      # sisi kanan disinari bulan
                fg.dot(xs[i] + k, ys[i], bk, v); fg.dot(xs[i] + k, ys[i] + 1, bk, v - .6)
    limb(pth, 11, 3)
    limb([(22, 168), (8, 150), (-6, 146)], 6, 3)
    limb([(30, 142), (24, 122), (34, 104), (52, 94)], 5, 2)
    limb([(48, 124), (70, 128), (96, 126), (112, 130)], 4, 1)
    def pad(x, y, rx, ry, seed):
        """Bantalan jarum pinus tua, mendatar."""
        r = np.random.default_rng(seed)
        for k in np.argsort(-(zz := r.uniform(-1, 1, int(rx * ry * 2.4)))):
            t = r.uniform(-1, 1); hh = np.sqrt(1 - t * t)
            X0, Y0 = x + t * rx, y + zz[k] * hh * ry
            v = 2.4 - zz[k] * 1.5 + t * .55 + r.normal(0, .3)
            for q in range(-2, 3):
                fg.dot(X0 + q, Y0 - abs(q) // 2 * -1, gr, v if abs(q) < 2 else v - 1)
    for i, p in enumerate([(-2, 138, 20, 7), (30, 96, 24, 8), (56, 86, 20, 7), (12, 112, 18, 6), (84, 106, 22, 7), (60, 113, 17, 5), (114, 126, 19, 6), (92, 121, 14, 4)]):
        pad(*p, 90 + i)
    # tokoh: jubah & rambut berkibar, pedang di punggung
    fx, fy = 146, int(edge[146]) + 1
    wh = [tuple(int(z) for z in q) for q in hexs("141a40 34407a 5f74ac 9db4d8 dfeaf6 fffaf0")]
    rows = [(-31, -1, 3, 0), (-30, -2, 3, 0), (-29, -2, 3, 0), (-28, -2, 3, 0), (-27, -2, 3, 0), (-26, -1, 2, 0)]
    for k in range(25):                                         # jubah melebar ke bawah, tertiup ke kiri
        l = 2.5 + k * .16 + max(0, k - 12) * .34 + np.sin(k * .7) * .6
        r_ = 3 + k * .1
        for x in range(int(-l), int(r_) + 1):
            u = (x + l) / (l + r_)
            v = 1.6 + u * 3.2 + ((x + k // 4) % 4 == 0) * -.9
            fg.dot(fx + x, fy - 25 + k, wh, v + .3)
    for k in range(13):                                          # lengan & selendang
        fg.dot(fx - 3 - k, fy - 20 + k // 3 + int(np.sin(k * .8) * 1.5), "cloth_r", 4 if k % 4 else 3)
        fg.dot(fx - 3 - k, fy - 19 + k // 3 + int(np.sin(k * .8) * 1.5), "cloth_r", 2)
    fg.rect(fx - 3, fy - 16, 7, 2, "cloth_r", 3)
    fg.rect(fx - 1, fy - 31, 5, 6, "hair", 1); fg.rect(fx + 2, fy - 30, 2, 4, "skin", 4); fg.rect(fx, fy - 33, 3, 2, "hair", 2); fg.dot(fx + 1, fy - 33, "gold", 4)
    for k in range(12):
        fg.dot(fx - 1 - k * .7, fy - 29 + k * .8 + np.sin(k * .9), "hair", 1); fg.dot(fx - k * .7, fy - 28 + k * .8 + np.sin(k * .9), "hair", 2)
    fg.line(fx - 9, fy - 10, fx + 6, fy - 27, "metal", 4); fg.line(fx - 8, fy - 10, fx + 7, fy - 27, "metal", 2)
    fg.line(fx + 6, fy - 27, fx + 9, fy - 30, "gold", 4)
    # rumput tebing
    for k in range(60):
        x = rng.integers(0, 190); y = int(edge[x]); hgt = rng.integers(3, 8); b = rng.uniform(-.5, .2)
        for q in range(hgt):
            fg.dot(x + b * q, y - q + 1, gr, 3 + (q > hgt - 3))
    # dahan persik berbunga di kanan bawah
    pf = [tuple(int(z) for z in q) for q in hexs("3a1c50 6a2f6c a34d8a dc7ba4 fbb4c4 fff0ec")]
    limb([(486, 262), (462, 246), (440, 240), (416, 226), (398, 224)], 7, 1)
    limb([(452, 244), (444, 226), (428, 212)], 4, 1)
    limb([(474, 254), (470, 232), (458, 214)], 4, 1)
    fr = np.random.default_rng(8)
    for x, y in ((398, 224), (410, 224), (420, 229), (430, 212), (438, 221), (434, 238), (448, 238), (446, 226), (458, 212), (463, 224), (470, 236), (478, 246), (460, 248), (474, 222)):
        foliage(fg, [(x, y - 1, fr.uniform(4, 7.5)), (x + fr.normal(0, 5), y + fr.normal(0, 3), 4)], pf, fr, hi=.1)
        for q in range(3):
            fg.dot(x + fr.normal(0, 4), y + fr.normal(0, 3), "gold" if q == 0 else pf, 4 if q == 0 else 5)
    c.blit(fg, 0, 0)
    for _ in range(46):                                          # kelopak & kunang-kunang qi
        x, y = int(rng.uniform(120, W - 6)), int(rng.uniform(100, H - 8))
        c.dot(x, y, pf, 4); c.dot(x + 1, y, pf, 3)
    for _ in range(26):
        x, y = int(rng.uniform(6, 210)), int(rng.uniform(140, 235))
        c.dot(x, y, "qi", 5)
        for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if 0 <= y + b < H: c.px[y + b, x + a] = (c.px[y + b, x + a] * .55 + np.array(ramp("qi")[3]) * .45).astype(np.uint8)
    return c


SIZES = {"ground": (768, 64), "tree_oak": (144, 56), "tree_pine": (120, 60), "tree_bamboo": (96, 56), "tree_snowpine": (120, 60), "tree_dead": (120, 48),
         "tree_peach": (144, 56), "rock": (72, 20), "herb": (16, 16), "lotus": (16, 16), "flame": (16, 16), "ore": (20, 20), "lantern": (16, 32),
         "crystal": (24, 36), "tuft": (48, 12), "reed": (24, 18), "cliff": (128, 96), "paving": (256, 256), "emblem": (176, 132), "wall_earth": (16, 28), "b_hall": (144, 112), "b_house": (80, 72),
         "b_pagoda": (64, 128), "b_forge": (72, 64), "b_cauldron": (32, 36), "b_gate": (80, 64), "panel": (48, 48), "button": (48, 24), "slot": (32, 32),
         "title": (480, 270)}


def sheet(path):
    """Tiga lembar: path (objek 4x), *_scene (adegan 3x), *_title 3x."""
    g = lambda n: Image.open(ART / f"{n}.png").convert("RGBA")
    o = Image.new("RGBA", (480, 420), (88, 120, 84, 255))
    x = y = rowh = 0
    for n in SIZES:
        if n in ("ground", "title", "paving"):
            continue
        im = g(n)
        if x + im.width > 480:
            x, y, rowh = 0, y + rowh + 2, 0
        o.alpha_composite(im, (x, y)); x += im.width + 4; rowh = max(rowh, im.height)
    o.resize((1920, 1680), 0).convert("RGB").save(path)
    gr = g("ground")
    # tanah: tiap jenis 2x2 ulangan
    t = Image.new("RGBA", (128 * 6, 256))
    for i in range(12):
        for a in range(4):
            t.paste(gr.crop((i * 64, 0, i * 64 + 64, 64)), (i % 6 * 128 + a % 2 * 64, i // 6 * 128 + a // 2 * 64))
    t.resize((768 * 2, 512), 0).convert("RGB").save(path.replace(".png", "_ground.png"))
    s = Image.new("RGBA", (480, 270))
    tile = lambda k, X, Y: s.paste(gr.crop((k * 64 + X * 16 % 64, Y * 16 % 64, k * 64 + X * 16 % 64 + 16, Y * 16 % 64 + 16)), (X * 16, Y * 16))
    for Y in range(17):
        for X in range(30):
            tile(6 if 12 <= X <= 17 or (9 <= X <= 20 and 7 <= Y <= 10) else 2 if X < 6 else 11 if X > 25 else 1, X, Y)
    cl = g("cliff")
    for X in range(30):
        if not 12 <= X <= 17:
            s.alpha_composite(cl.crop((X % 8 * 16, 0, X % 8 * 16 + 16, 24)), (X * 16, 0))
    r = np.random.default_rng(1)
    for _ in range(60):
        k = r.integers(4); s.alpha_composite(g("tuft").crop((k * 12, 0, k * 12 + 12, 12)), (int(r.integers(0, 190) if r.random() < .5 else r.integers(300, 468)), int(r.integers(40, 258))))
    items = [("b_hall", 240, 150, 0), ("b_pagoda", 120, 160, 0), ("b_house", 368, 170, 0), ("b_forge", 380, 262, 0), ("b_cauldron", 316, 226, 0), ("b_gate", 240, 262, 0),
             ("tree_oak", 30, 120, 0), ("tree_oak", 62, 170, 1), ("tree_pine", 18, 200, 0), ("tree_pine", 48, 238, 1), ("tree_peach", 180, 190, 0), ("tree_peach", 306, 178, 1),
             ("tree_bamboo", 428, 110, 0), ("tree_bamboo", 452, 140, 1), ("tree_bamboo", 440, 200, 2), ("rock", 92, 210, 0), ("rock", 160, 250, 1), ("lantern", 196, 222, 0),
             ("lantern", 284, 222, 0), ("crystal", 100, 250, 0), ("herb", 140, 215, 0), ("ore", 80, 262, 0), ("wall_earth", 176, 262, 0), ("tree_snowpine", 84, 90, 0), ("tree_dead", 340, 90, 0)]
    W3 = {"tree_oak": 48, "tree_peach": 48, "tree_pine": 40, "tree_snowpine": 40, "tree_dead": 40, "tree_bamboo": 32, "rock": 24}
    for n, x, y, v in sorted(items, key=lambda q: q[2]):
        im = g(n); w = W3.get(n, im.width)
        s.alpha_composite(im.crop((v * w, 0, v * w + w, im.height)), (max(0, x - w // 2), max(0, y - im.height)))
    s.resize((1440, 810), 0).convert("RGB").save(path.replace(".png", "_scene.png"))


if __name__ == "__main__":
    args = sys.argv[1:]
    if args[:1] == ["--sheet"]:
        sheet(args[1])
        sys.exit()
    ART.mkdir(parents=True, exist_ok=True)
    for n in args or SIZES:
        im = globals()[n]().rgba()
        assert im.size == SIZES[n], (n, im.size)
        im.save(ART / f"{n}.png")
    g = np.array(Image.open(ART / "ground.png").convert("RGB"), int)
    for i in range(12):
        t = g[:, i * 64:i * 64 + 64]
        for ax in (0, 1):
            d = np.abs(np.roll(t, -1, ax) - t).sum(2).mean(1 - ax)
            assert d[-1] <= d[:-1].max() * 1.3, ("tanah tidak mulus", i, ax)
    print("ok", len(args or SIZES))
