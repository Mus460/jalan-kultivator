"""Menggambar semua tokoh, makhluk, ikon, dan efek ke game/art/. `python tools/make_chars.py [lembar_kontak_dir]`
Kanvas menyimpan (ramp, indeks) per piksel, jadi bayangan dan garis tepi selalu memakai warna palet."""
import math
import sys
import numpy as np
from PIL import Image
from palette import ART, LIGHT, RAMP

NAMES = list(RAMP)
LUT = np.array([RAMP[n] for n in NAMES], np.uint8)
L = np.array(LIGHT) / np.linalg.norm(LIGHT)
TAU = math.tau


class C:
    def __init__(s, w, h):
        s.w, s.h = w, h
        s.r = np.full((h, w), -1)
        s.i = np.zeros((h, w), int)
        s.a = np.full((h, w), 255)
        s.glow = np.zeros((h, w), bool)          # tanpa garis tepi
        s.Y, s.X = np.mgrid[0:h, 0:w] + .5

    # --- dasar
    def paint(s, m, ramp, idx, line=2, dim=0, top=5, glow=False):
        """line = turunkan piksel di belakang yang menempel, supaya bagian tubuh terpisah jelas."""
        if line:
            n = grow(m) & ~m & (s.r >= 0) & ~s.glow
            s.i[n] = np.maximum(s.i[n] - line, 0)
        s.r[m] = NAMES.index(ramp)
        s.i[m] = np.clip(np.broadcast_to(idx, m.shape)[m] - dim, 0 if np.ndim(idx) == 0 else 1, top)
        s.glow[m] = glow

    @staticmethod
    def lit(nx, ny, nz):
        d = nx * L[0] + ny * L[1] + nz * L[2]
        return 1 + (d > -.02) + (d > .36) + (d > .8) + (d > .97)

    def ell(s, cx, cy, rx, ry, ramp, rot=0., **k):
        c, q = math.cos(rot), math.sin(rot)
        x, y = s.X - cx, s.Y - cy
        u, v = (x * c + y * q) / rx, (-x * q + y * c) / ry
        d = u * u + v * v
        s.paint(d <= 1, ramp, s.lit(u * c - v * q, u * q + v * c, np.sqrt(np.clip(1 - d, 0, 1))), **k)

    def tube(s, pts, rad, ramp, **k):
        """Rantai kapsul meruncing; rad = angka atau daftar per titik."""
        rad = rad if isinstance(rad, (list, tuple)) else [rad] * len(pts)
        best = np.full(s.X.shape, 9.)
        nx, ny = np.zeros_like(s.X), np.zeros_like(s.X)
        for (ax, ay), (bx, by), ra, rb in zip(pts, pts[1:], rad, rad[1:]):
            dx, dy = bx - ax, by - ay
            t = np.clip(((s.X - ax) * dx + (s.Y - ay) * dy) / max(dx * dx + dy * dy, 1e-6), 0, 1)
            r = np.maximum(ra + (rb - ra) * t, .3)
            ex, ey = (s.X - ax - dx * t) / r, (s.Y - ay - dy * t) / r
            d = np.hypot(ex, ey)
            b = d < best
            best[b], nx[b], ny[b] = d[b], ex[b], ey[b]
        s.paint(best <= 1, ramp, s.lit(nx, ny, np.sqrt(np.clip(1 - best ** 2, 0, 1))), **k)
        return best

    def mask(s, pts):
        m = np.zeros(s.X.shape, bool)
        for (ax, ay), (bx, by) in zip(pts, pts[1:] + pts[:1]):
            if ay != by:
                m ^= ((ay > s.Y) != (by > s.Y)) & (s.X < (bx - ax) * (s.Y - ay) / (by - ay) + ax)
        return m

    def poly(s, pts, ramp, idx=None, **k):
        """idx None = kain: silinder per baris."""
        m = s.mask(list(pts))
        if idx is None:
            idx = np.full(m.shape, 3)
            for y in np.flatnonzero(m.any(1)):
                xs = np.flatnonzero(m[y])
                u = (s.X[y] - (xs[0] + xs[-1] + 1) / 2) / ((xs[-1] - xs[0] + 2) / 2)
                idx[y] = s.lit(u, u * 0, np.sqrt(np.clip(1 - u * u, 0, 1)))
        s.paint(m, ramp, idx, **k)

    def px(s, pts, ramp, idx, **k):
        m = np.zeros(s.X.shape, bool)
        for x, y in pts:
            x, y = int(x), int(y)
            if 0 <= x < s.w and 0 <= y < s.h:
                m[y, x] = True
        k.setdefault("line", 0)
        s.paint(m, ramp, idx, **k)

    def seg(s, a, b, ramp, idx, **k):
        n = int(max(abs(b[0] - a[0]), abs(b[1] - a[1]))) + 1
        s.px([(a[0] + (b[0] - a[0]) * t / n, a[1] + (b[1] - a[1]) * t / n) for t in range(n + 1)], ramp, idx, **k)

    def stamp(s, x0, y0, art, key, flip=False):
        m = np.zeros(s.X.shape, bool)
        todo = []
        for y, row in enumerate(art):
            for x, ch in enumerate(row[::-1] if flip else row):
                X, Y = int(x0) + x, int(y0) + y
                if ch != "." and 0 <= X < s.w and 0 <= Y < s.h:
                    m[Y, X] = True
                    todo.append((X, Y, key[ch]))
        n = grow(m) & ~m & (s.r >= 0)
        s.i[n] = np.maximum(s.i[n] - 2, 0)
        for X, Y, (r, i) in todo:
            s.r[Y, X], s.i[Y, X], s.glow[Y, X] = NAMES.index(r), i, False

    def out(s, outline=True):
        r, i, a = s.r.copy(), s.i.copy(), s.a.copy()
        if outline:
            solid = (s.r >= 0) & ~s.glow
            todo = s.r < 0
            for dy, dx in ((-1, 0), (0, -1), (0, 1), (1, 0)):   # warna garis dari tetangga
                n = shift(solid, dy, dx) & todo
                r[n], i[n] = shift(s.r, dy, dx)[n], 0
                todo &= ~n
        im = np.zeros((s.h, s.w, 4), np.uint8)
        im[..., :3] = LUT[np.maximum(r, 0), i]
        im[..., 3] = np.where(r >= 0, a, 0)
        im[r < 0] = 0
        return im


def shift(m, dy, dx):
    o = np.zeros_like(m)
    h, w = m.shape
    o[max(dy, 0):h + min(dy, 0), max(dx, 0):w + min(dx, 0)] = m[max(-dy, 0):h + min(-dy, 0), max(-dx, 0):w + min(-dx, 0)]
    return o


def grow(m):
    return m | shift(m, 1, 0) | shift(m, -1, 0) | shift(m, 0, 1) | shift(m, 0, -1)


def sheet(name, w, h, cols, fn, rows=1, outline=True):
    im = np.zeros((h * rows, w * cols, 4), np.uint8)
    for r in range(rows):
        for f in range(cols):
            c = C(w, h)
            fn(c, f, r) if rows > 1 else fn(c, f)
            im[r * h:(r + 1) * h, f * w:(f + 1) * w] = c.out(outline)
    Image.fromarray(im).save(ART / (name + ".png"))
    DONE[name] = (w, h)


DONE = {}

# ============================================================ manusia
# huruf: abcd rambut 1-4 | pqrst kulit 1-5 | E e mata atas/bawah | gG emas | xX pita | m mulut | W putih | kK topi
HEAD = {
    "front": ["....bcdb....",
              "....cddc....",
              "...xgGGgx...",
              "...bcddcb...",
              "..bcdddccb..",
              ".bcdddcccba.",
              ".bcdcddccba.",
              ".bcscdccrba.",
              ".bcssscsrba.",
              ".bcsEssErba.",
              ".bbsessesba.",
              ".abqsmsraba.",
              ".ab.qrrq.ba.",
              ".b........b."],
    "back": ["....bcdb....",
             "....cddc....",
             "...xgGGgx...",
             "...bcddcb...",
             "..bcdddccb..",
             ".bcddddccba.",
             ".bcddcdccba.",
             ".bcdccdccba.",
             ".bcdccccbba.",
             ".bcdccccbba.",
             ".abccccbba..",
             ".abccccbba..",
             "..abccbba...",
             "...bccba...."],
    "side": ["...bcdb.....",
             "...cddc.....",
             "..xgGGg.....",
             "...bcddcb...",
             "..bcdddccb..",
             ".bcdddcccb..",
             ".bcddcccrb..",
             ".bcddccrrs..",
             ".bcdcqrrss..",
             ".bccbqrrEs..",
             ".abcbqrress.",
             ".abcbbqrrm..",
             "..abb.qrr...",
             "..ab........"],
}
SHUT = {"E": "s", "e": "e"}


def human_key(st, shut=False):
    k = {c: (st.get("hair", "hair"), i) for c, i in zip("abcd", (1, 2, 3, 4))}
    k |= {c: ("skin", i) for c, i in zip("pqrst", (1, 2, 3, 4, 5))}
    k |= {"E": ("hair", 0), "e": ("hair", 0), "m": ("skin", 2), "g": ("gold", 3), "G": ("gold", 4), "W": ("white", 5),
          "x": (st.get("rib", "cloth_r"), 3), "X": (st.get("rib", "cloth_r"), 4),
          "k": (st.get("hat", "black"), 2), "K": (st.get("hat", "black"), 3), "j": (st.get("hat", "black"), 4)}
    if st.get("eye"):
        k["e"] = st["eye"]
    if shut:
        k["E"] = ("skin", 4)
        k["e"] = ("hair", 1)
    return k


def blade(c, a, b, st):
    """Pedang dari genggaman a ke ujung b."""
    n = math.hypot(b[0] - a[0], b[1] - a[1])
    ux, uy = (b[0] - a[0]) / n, (b[1] - a[1]) / n
    c.tube([a, b], [1.15, 1.0, ] if not st.get("dao") else [1.0, 1.7], st.get("steel", "metal"), line=1)
    c.seg((a[0] + ux * 2, a[1] + uy * 2), (b[0] - ux, b[1] - uy), st.get("steel", "metal"), 5)
    c.tube([(a[0] - uy * 1.9, a[1] + ux * 1.9), (a[0] + uy * 1.9, a[1] - ux * 1.9)], .75, "gold", line=0)
    c.tube([a, (a[0] - ux * 2.4, a[1] - uy * 2.4)], .8, st["sash"], line=0)


def arm(c, a, b, st, dim=0, hand=True, wide=2.3):
    dx, dy = b[0] - a[0], b[1] - a[1]
    n = math.hypot(dx, dy) or 1
    c.tube([a, b], [1.7, wide], st["robe"], dim=dim, top=4)
    ex, ey = b[0] + dx / n * 1.2, b[1] + dy / n * 1.2
    c.seg((ex - dy / n * (wide - .9), ey + dx / n * (wide - .9)), (ex + dy / n * (wide - .9), ey - dx / n * (wide - .9)), st["trim"], 3 - dim)
    if hand:
        hx, hy = b[0] + dx / n * 2.5, b[1] + dy / n * 2.5
        c.px([(hx - .5, hy - .5), (hx + .5, hy - .5)], "skin", 4 - dim)
        c.px([(hx - .5, hy + .5), (hx + .5, hy + .5)], "skin", 3 - dim)


def human(c, d, f, st):
    """d 0 bawah, 1 atas, 2 kanan; f 0-3 jalan, 4 ancang, 5 tebas, 6 meditasi, 7 terluka/terbang."""
    R, T, S = st["robe"], st["trim"], st["sash"]
    boot = st.get("boot", "black")
    head = st.get("head", HEAD)[("front", "back", "side")[d]]
    key = human_key(st, f in (6, ) or (f == 7 and not st.get("eye")))
    walk = f < 4
    bob = (0, -1, 0, -1)[f] if walk else 0
    sw = (1, 0, -1, 0)[f] if walk else 0
    lag = (1, 0, -1, 0)[(f - 1) % 4] if walk else 0
    x = 12
    if f == 6:
        return meditate(c, d, st, head, key)
    if d < 2:
        s = 1 if d == 0 else -1
        y = 14 + bob
        fly = f == 7
        ground = 29 if not fly else 27
        # rambut/pita belakang
        if d == 0 and st.get("sheath", True) and (f < 4 or fly):
            c.tube([(x + 6.5, y - 1), (x - 6, y + 11)], .9, S, line=0, dim=1)
            c.px([(x + 6, y - 1), (x + 7, y - 2)], "gold", 4)
        for side in (-1, 1):
            up = max(0, side * sw) * 3.4
            fx = x + side * (2.6 if not fly else 1.6)
            fy = ground + (.6 if side * sw < 0 else 0) - up * .6
            c.tube([(fx, fy - 4), (fx, fy)], 1.5, "grey" if boot == "black" else boot, dim=1)
            c.ell(fx, fy + .3, 1.9, 1.6, boot, top=5, dim=-1)
        fl = 3 if fly else (1.2 if f == 5 else 0)
        hem = ground - 1.4
        c.poly([(x - 3.6, y + 5), (x + 3.6, y + 5), (x + 5.6 + fl + lag, hem - (fl > 2) * 2), (x + 3.2 + lag, hem + .6), (x + 1 + lag, hem - .4),
                (x - 1.4 + lag, hem + .8), (x - 3.4 + lag, hem - .2), (x - 5.6 - fl + lag, hem - .3 - (fl > 2) * 2)], R, top=4)
        for k in (-3, 2.4):    # lipatan
            c.seg((x + k * .7, y + 9), (x + k + lag, hem - 1), R, 2)
        c.seg((x - .5, y + 7), (x - .5 + lag, hem - 1), T, 3)   # belahan depan
        c.seg((x - 5 - fl * .7 + lag, hem - .8), (x + 4.6 + fl * .7 + lag, hem - .8), T, 3) if not fly else None
        c.poly([(x - 4.8, y + .6), (x + 4.8, y + .6), (x + 3.7, y + 7), (x - 3.7, y + 7)], R, top=4, line=0)
        if d == 0:
            c.px([(x - 3, y + 1), (x - 2, y + 2), (x - 1, y + 3), (x, y + 4), (x + 2, y + 1), (x + 1, y + 2), (x + 1, y + 3)], T, 3)
            c.px([(x - 1, y + 1), (x, y + 1), (x - 1, y + 2), (x, y + 2)], "skin", 3)
        c.poly([(x - 4, y + 5), (x + 4, y + 5), (x + 4, y + 7), (x - 4, y + 7)], S, top=4, line=0)
        if d == 0:
            c.px([(x - 1, y + 5), (x, y + 5), (x - 1, y + 6), (x, y + 6)], "gold", 4)
            c.seg((x + 2, y + 7), (x + 3 + lag, y + 11), S, 4)
        else:
            c.seg((x - 1, y + 7), (x - 2 + lag, y + 12), S, 4)
            c.seg((x + 1, y + 7), (x + 1 + lag, y + 11), S, 3)
        # lengan
        if walk:
            for side in (-1, 1):
                arm(c, (x + side * 4.6, y + 2), (x + side * 6.2, y + 7 - side * sw * s * 1.3), st)
        elif fly:
            for side in (-1, 1):
                arm(c, (x + side * 4.2, y + 2), (x + side * 8, y + 4.5), st)
        elif d == 0 and f == 4:
            arm(c, (x - 4.6, y + 2), (x - 5.4, y + 6), st)
            blade(c, (x + 8, y - 4), (x + 3.5, y - 13), st)
            arm(c, (x + 4.6, y + 2), (x + 7.6, y - 2), st)
        elif d == 0:
            arm(c, (x + 4.6, y + 2), (x + 7.4, y + 4), st)
            arm(c, (x - 4.2, y + 2.5), (x - 4, y + 7), st)
            blade(c, (x - 3, y + 10), (x - 9.5, y + 16.4), st)
        elif f == 4:
            blade(c, (x + 8, y + 8), (x + 9.8, y + 16), st)
            for side in (-1, 1):
                arm(c, (x + side * 4.6, y + 2), (x + side * 6.8, y + 6), st)
        else:
            blade(c, (x + 7, y - 4), (x + 9.5, y - 13), st)
            arm(c, (x - 4.6, y + 2), (x - 7.4, y + 5), st)
            arm(c, (x + 4.6, y + 2), (x + 6.8, y - 2), st)
        hy = y - 13 + (1 if f == 5 or fly else 0)
        c.stamp(x - 6, hy, head, key)
        if d == 0 and st.get("mask"):
            c.poly([(x - 3, hy + 11), (x + 4, hy + 11), (x + 3, hy + 14), (x - 2, hy + 14)], st["mask"], line=0)
        if d == 1 and st.get("longhair", True):
            c.poly([(x - 3, hy + 12), (x + 3, hy + 12), (x + 2 + lag, hy + 19), (x - .5 + lag, hy + 20.5), (x - 2.5 + lag, hy + 18.5)], st.get("hair", "hair"), top=4, line=1)
            c.seg((x + 3, hy + 3), (x + 5 + lag, hy + 8), st.get("rib", "cloth_r"), 3)
        if d == 1 and st.get("sheath", True) and f not in (4, 5):
            c.tube([(x - 6, y), (x + 5.5, y + 11)], .95, S)
            c.px([(x - 7, y - 2), (x - 6, y - 1)], "gold", 4)
        return
    # ---- samping
    fly = f == 7
    y = 14 + bob
    x = {4: 11, 5: 8, 7: 13}.get(f, 12)
    lean = {5: 1.5, 4: -1, 7: 2}.get(f, 0)
    step = {4: 1.6, 5: 4}.get(f, 0)
    legs = [(4.2 * sw, 0 if sw > 0 else 1.6), (-4.2 * sw, 1.6 if sw > 0 else 0)] if sw else ([(.4, 0), (-2.4, 2.6)] if f == 1 else [(-2.4, 2.6), (.4, 0)])
    if f in (4, 5):
        legs = [(step, 0), (-step, 0)]
    if fly:
        legs = [(-5, 2.5), (-6.5, 4)]
    for n, (lx, up) in enumerate(legs[::-1]):
        dim = 1 - n
        fx, fy = x + lx, 29.4 - up
        c.tube([(x - .3, y + 9), (fx - .5, fy)], 1.6, "grey" if boot == "black" else boot, dim=1 + dim)
        c.tube([(fx - .8, fy), (fx + 1.6, fy + .3)], [1.5, 1.2], boot, dim=dim - 1, top=5)
    tx = x + lean
    if fly:
        arm(c, (tx + 1, y + 2), (tx - 5, y + 5), st, dim=1)
        sk = [(tx - 2.6, y + 5), (tx + 2.6, y + 5), (x + 2, y + 10), (x - 3, y + 13), (x - 9, y + 13.5), (x - 7, y + 11), (x - 10.5, y + 10), (x - 5, y + 7)]
    else:
        if f == 4:
            arm(c, (tx + 1, y + 2), (tx + 5, y + 4), st, dim=1)
        elif f == 5:
            arm(c, (tx, y + 2), (tx - 5.4, y + 4.5), st, dim=1)
        else:
            arm(c, (tx + .8, y + 2), (tx + 1.4 - sw * 3.4, y + 6.8), st, dim=1)
        w = abs(sw) * 1.1 + step * .6
        sk = [(tx - 2.8, y + 5), (tx + 2.8, y + 5), (x + 3.4 + w, 26.6), (x + 1.4, 27.6), (x - .6 - lag, 26.8), (x - 3, 27.6), (x - 4.4 - w - abs(lag) * .8, 26 - abs(lag) * .6 - step * .3)]
    c.poly(sk, R, top=4)
    if not fly:
        c.seg((tx - .8, y + 8), (x - 1.6 - w * .5, 26), R, 2)
        c.seg((tx + 1.4, y + 8), (x + 2.2 + w * .5, 26), R, 2)
        c.seg(sk[2], sk[3], T, 3)
        c.seg(sk[3], sk[4], T, 3)
        c.seg(sk[4], sk[5], T, 3)
        c.seg(sk[5], sk[6], T, 2)
    c.poly([(tx - 2.8 + lean * .4, y + .4), (tx + 2.6 + lean * .4, y + .4), (tx + 3, y + 6), (tx - 2.8, y + 6)], R, top=4, line=0)
    c.seg((tx + 1.6 + lean * .4, y + 1), (tx + 2.4, y + 4), T, 3)
    c.poly([(tx - 3, y + 5), (tx + 3, y + 5), (tx + 3, y + 7), (tx - 3, y + 7)], S, top=4, line=0)
    c.seg((tx - 2.6, y + 7), (tx - 4 - abs(lag) - (4 if fly or f == 5 else 0), y + 11 - (3 if fly else 0)), S, 4)
    if st.get("sheath", True) and f not in (4, 5):
        c.tube([(tx - 2, y), (tx - 6.5, y + 10)] if not fly else [(tx, y - .5), (tx - 9, y + 4)], .95, S)
        c.px([(tx - 2, y - 1), (tx - 2, y - 2)], "gold", 4)
    hy = y - 13 + (1 if f == 5 else 0)
    hx = tx - 6 + lean * .4 + (0 if not fly else 0)
    if st.get("longhair", True):
        back = 0 if walk and not sw else 1
        tail = [(hx + 3, hy + 9), (hx + 1.6 - back, hy + 13), (hx + .8 - back * 1.4 - abs(lag), hy + 17)]
        if fly or f == 5:
            tail = [(hx + 3, hy + 8), (hx, hy + 10), (hx - 3, hy + 10.5)]
        c.tube(tail, [2.2, 1.7, .7], st.get("hair", "hair"), top=4, line=1)
    c.stamp(hx, hy, head, key)
    if st.get("mask"):
        c.poly([(hx + 6, hy + 11), (hx + 10.5, hy + 11), (hx + 10, hy + 13.5), (hx + 6, hy + 13.5)], st["mask"], line=0)
    rb = 1 if walk and sw else 0
    c.seg((hx + 2, hy + 3), (hx - 1 - rb, hy + 5 - rb + (0 if not (fly or f == 5) else -1)), st.get("rib", "cloth_r"), 4)
    if fly:
        arm(c, (tx, y + 2.5), (tx - 6, y + 6.5), st)
    elif f == 4:
        blade(c, (tx - 6, y + .5), (tx - 8.5, y - 8.5), st)
        arm(c, (tx - .5, y + 2.4), (tx - 5, y + 3), st)
    elif f == 5:
        blade(c, (tx + 5.6, y + 4.4), (21.4 if st.get("dao") else 22.6, y + 4.4), st)
        arm(c, (tx + .5, y + 2.6), (tx + 2.8, y + 3.8), st, wide=2)
    else:
        arm(c, (tx - .3, y + 2.2), (tx + .2 + sw * 3.4, y + 7), st)


def meditate(c, d, st, head, key):
    x, R = 12, st["robe"]
    c.poly([(x - 4.5, 19), (x + 4.5, 19), (x + 4, 27), (x - 4, 27)], R, top=4)
    c.tube([(x - 7.5, 27.6), (x + 7.5, 27.6)], 2.7, R, top=4)
    if d != 1:
        c.tube([(x - 7, 26.6), (x + 2.5, 28.8)], 1.7, R, top=4)
        c.tube([(x + 7, 26.6), (x - 2.5, 28.8)], 1.7, R, top=4)
        c.ell(x - 4.5, 29.2, 1.6, 1.1, "black")
        c.ell(x + 4.5, 29.2, 1.6, 1.1, "black")
    c.seg((x - 8, 29), (x - 6, 29.6), st["trim"], 3)
    c.seg((x + 6, 29.6), (x + 7, 29), st["trim"], 3)
    if d == 0 or d == 2:
        c.px([(x - 3, 19), (x - 2, 20), (x - 1, 21), (x + 2, 19), (x + 1, 20), (x, 21), (x, 22)], st["trim"], 3)
    c.poly([(x - 4, 23), (x + 4, 23), (x + 4, 25), (x - 4, 25)], st["sash"], line=0, top=4)
    for s in (-1, 1):
        c.tube([(x + s * 4.4, 19.8), (x + s * 6.4, 23.2), (x + s * 3, 25.6)], [1.7, 2, 1.7], R, top=4)
    if d != 1:
        c.ell(x, 25.6, 2.2, 1.4, "skin")
        c.px([(x - 1, 24), (x, 24), (x - 1, 23), (x, 23)], "qi", 5)
    c.stamp(x - 6, 5, head if d == 1 else st.get("head", HEAD)["front"], key)
    if d == 1:
        c.poly([(x - 3, 17), (x + 3, 17), (x + 2, 24), (x - .5, 25.5), (x - 2.5, 24)], st.get("hair", "hair"), top=4, line=1)
    elif st.get("mask"):
        c.poly([(x - 3, 16), (x + 4, 16), (x + 3, 19), (x - 2, 19)], st["mask"], line=0)


PLAYER = dict(robe="white", trim="blue", sash="blue")
WILD = {
    "front": ["............",
              "...b.cb.b...",
              "..bccdcbcb..",
              ".bcdddcccbb.",
              ".cdddddccba.",
              "bcddcddcccba",
              "bcdccdcdccba",
              ".cdcccccdcb.",
              "bcbqrqrrbcba",
              ".cbErqqEbba.",
              "bbbesrrebcb.",
              ".abqrrrqbba.",
              ".ab.qrrq.ba.",
              ".b........b."],
    "back": ["............",
             "...b.cb.b...",
             "..bccdcbcb..",
             ".bcdddcccbb.",
             ".cdddddccba.",
             "bcddcddcccba",
             "bcdccdcdccba",
             ".cdcdcccdcb.",
             "bcdcdccbccba",
             ".cdccdcbbba.",
             "bcdccccbbcb.",
             ".abccccbbba.",
             ".abcbcbb.ba.",
             ".b.bb.b...b."],
    "side": ["............",
             "..b.bcb.....",
             ".bcbcddcb...",
             "bcbcdddccb..",
             ".cddddddcb..",
             "bcdddcdcccb.",
             "bcddccccrc..",
             ".cddcccrcrb.",
             "bcdcbqrrrs..",
             ".ccbbqqrEs..",
             "bcbcbqrresr.",
             ".abcbqqrrr..",
             "b.abb.qrr...",
             ".b.b........"],
}
ROGUE = dict(robe="black", trim="cloth_r", sash="cloth_r", hair="grey", head=WILD, mask="cloth_r", steel="metal", dao=True,
             eye=("lava", 4), sheath=False, rib="cloth_r")


# ---- NPC: 2 bingkai napas
def npc_base(c, f, st, belly=0., arms=True):
    R, T, S, x = st["robe"], st["trim"], st["sash"], 12
    y = 14 + f
    for s in (-1, 1):
        c.ell(x + s * 2.6, 29.6, 2, 1.4, st.get("boot", "black"), top=4)
    c.poly([(x - 4.6 - belly, y + .6), (x + 4.6 + belly, y + .6), (x + 4.4 + belly * 1.5, y + 7), (x + 6 + belly, 28.4), (x + 2.6, 29.2), (x, 28.4), (x - 2.6, 29.2), (x - 6 - belly, 28.4), (x - 4.4 - belly * 1.5, y + 7)], R, top=4)
    c.seg((x - 5 - belly, 28), (x + 5 + belly, 28), T, 3)
    c.seg((x - 5 - belly, 27), (x + 5 + belly, 27), T, 4)
    for k in (-3, 3):
        c.seg((x + k, y + 9), (x + k * 1.2, 26), R, 2)
    c.px([(x - 3, y + 1), (x - 2, y + 2), (x - 1, y + 3), (x, y + 4), (x + 2, y + 1), (x + 1, y + 2), (x + 1, y + 3)], T, 4)
    c.poly([(x - 4.2 - belly * 1.4, y + 6), (x + 4.2 + belly * 1.4, y + 6), (x + 4.2 + belly * 1.4, y + 8), (x - 4.2 - belly * 1.4, y + 8)], S, top=4, line=0)
    c.px([(x - 1, y + 6), (x, y + 6), (x - 1, y + 7), (x, y + 7)], "gold", 4)
    return x, y


def npc_tetua(c, f):
    st = dict(robe="purple", trim="gold", sash="white", hair="bone")
    # tongkat dengan labu
    c.tube([(19.5, 5), (20, 12), (19.4, 20), (20, 29.6)], [1.2, .9, .9, .9], "wood")
    c.tube([(19.5, 5), (17, 3), (18.5, 1.8), (21, 2.4)], [1.2, 1.1, 1, .7], "wood")
    x, y = npc_base(c, f, st)
    arm(c, (x - 4.6, y + 2), (x - 2.6, y + 8), dict(st))
    arm(c, (x + 4.6, y + 2), (x + 6.4, y + 4.4), st, wide=2.4)
    c.stamp(x - 6, y - 12, ["....bccb....",
                            "....gGGg....",
                            "...cddddb...",
                            "..crsssrcb..",
                            ".bcssssrrcb.",
                            ".cdsssssrdb.",
                            ".cddssrddcb.",
                            ".bsEssrErrb.",
                            ".cbssssrrbb.",
                            ".bcddmddcba.",
                            ".bcddddddba.",
                            "..bcdddcbb..",
                            "..bcdddccb.."], human_key(st) | {"E": ("hair", 0)})
    c.poly([(x - 3.6, y + 1), (x + 3.6, y + 1), (x + 2.8, y + 6), (x + .6 + f, y + 11), (x - 2.8, y + 6)], "bone", line=2)
    c.seg((x - 1, y + 2), (x - .5, y + 7), "bone", 2)
    c.seg((x + 1.5, y + 2), (x + 1, y + 6), "bone", 2)


def npc_alkemis(c, f):
    st = dict(robe="teal", trim="gold", sash="cloth_r", hair="hair")
    x, y = npc_base(c, f, st)
    for s in (-1, 1):   # lengan menopang tungku kecil
        arm(c, (x + s * 4.6, y + 2), (x + s * 4, y + 7), st, wide=2.5, hand=False)
    c.ell(x, y + 7, 4, 3.2, "gold")
    c.px([(x - 2, y + 6), (x - 1, y + 8), (x + 1, y + 7)], "gold", 5)
    c.poly([(x - 4, y + 3.6), (x + 4, y + 3.6), (x + 4, y + 5), (x - 4, y + 5)], "gold", line=0)
    c.px([(x - 2, y + 4), (x - 1, y + 4), (x, y + 4), (x + 1, y + 4)], "scale_n", 5)
    c.stamp(x - 7, y - 12, ["..bc......cb..",
                            ".bcdb.bb.bcdb.",
                            ".cddbcddcbddb.",
                            ".xbbcdddccbbx.",
                            "..bcddddccba..",
                            "..bcddcdccba..",
                            "..bcdsccrcba..",
                            "..bcsssrrrba..",
                            "..bsEssrErba..",
                            "..bsesssebba..",
                            "..bXssssrXa...",
                            "..b.qsmrq.b...",
                            "..b..qrq..b..."], human_key(st) | {"X": ("peach", 3)})
    for k, (sx, sy) in enumerate([(-1.5, 1.6), (1.5, .2)]):   # uap ramuan
        q = (f + k) % 2
        c.px([(x + sx + q, y + sy), (x + sx + 1 - q, y + sy + 1)], "scale_n", 5, glow=True)


def npc_pedagang(c, f):
    st = dict(robe="cloth_r", trim="gold", sash="brown")
    # ransel besar dengan gulungan kain
    c.poly([(3.6, 9), (20.4, 9), (21, 25), (3, 25)], "wood", top=4)
    for k in (3, 20):
        c.seg((k, 9), (k, 24), "wood", 1)
    c.tube([(4, 8), (20, 8)], 2, "blue")
    c.tube([(5, 4.6), (19, 4.6)], 1.8, "gold")
    c.px([(5, 4), (5, 5), (19, 4), (4, 8), (19, 8)], "bone", 4)
    x, y = npc_base(c, f, st, belly=1.6)
    arm(c, (x - 5.6, y + 2), (x - 7, y + 7), st)
    arm(c, (x + 5.6, y + 2), (x + 6.6, y + 5), st)
    c.ell(x + 7.6, y + 8.4, 2.4, 2.6, "gold")   # pundi
    c.px([(x + 7, y + 6), (x + 8, y + 6)], "cloth_r", 3)
    c.stamp(x - 6, y - 11, ["....kKKk....",
                            "...kKjjKk...",
                            "...KjjGKKk..",
                            "..gGGGGggg..",
                            ".qrsssssrrq.",
                            ".rssssssrrq.",
                            ".rsEsssEsrq.",
                            ".qsessserrq.",
                            ".rsssrrssrq.",
                            ".rabbbbbarq.",
                            "..rssmmsrq..",
                            "..qrsssrq..."], human_key(st | {"hat": "black"}))


def npc_kitab(c, f):
    st = dict(robe="blue", trim="white", sash="black")
    x, y = npc_base(c, f, st)
    for s in (-1, 1):
        arm(c, (x + s * 4.6, y + 2), (x + s * 5, y + 7), st, wide=2.4)
    # kitab terbuka, halaman membalik
    c.poly([(x - 6, y + 5), (x, y + 6), (x + 6, y + 5), (x + 6, y + 10), (x, y + 11.4), (x - 6, y + 10)], "cloth_r", idx=3)
    c.poly([(x - 5, y + 4), (x, y + 5.4), (x, y + 10.4), (x - 5, y + 9)], "bone", idx=5, line=0)
    c.poly([(x, y + 5.4), (x + 5, y + 4), (x + 5, y + 9), (x, y + 10.4)], "bone", idx=4, line=0)
    c.seg((x, y + 5), (x, y + 9), "bone", 2)
    for r in (6, 8):
        c.px([(x - 4, y + r), (x - 3, y + r), (x - 2, y + r + 1), (x + 2, y + r + 1), (x + 3, y + r), (x + 4, y + r)], "bone", 2)
    if f:
        c.poly([(x, y + 5), (x + 2.4, y + 2.4), (x + 3, y + 6), (x, y + 10)], "bone", idx=5)
    c.stamp(x - 8, y - 12, ["......kKKk......",
                            "......KjjKk.....",
                            ".....kKjjKKk....",
                            ".kk..kKjGKKk..kk",
                            "KjjKkkKjjKKkkKjK",
                            ".kk.kKKKKKKkk.k.",
                            "...bcssssrrcb...",
                            "...bssssrrrrb...",
                            "...bccssrccrb...",
                            "...qsEssrErrq...",
                            "....sesssesr....",
                            "....rssmrrq.....",
                            ".....qbbrq......"], human_key(st | {"hat": "black"}))
    c.seg((x, y + 1), (x, y + 3), "hair", 2)


# ============================================================ binatang
def quad(c, f, s, o):
    """Serigala/rubah/raja serigala menghadap kanan. s = skala, o = gaya. Satuan ruang 32x24."""
    ox, oy = o.get("off", (0, 0))
    P = lambda x, y: (x * s + ox, y * s + oy)
    F, B = o["fur"], o.get("belly", o["fur"])
    ph = f / 4 * TAU
    dy = dx = hx = hy = 0.
    mouth = False
    if f < 4:
        dy = -.6 * (f % 2)
        hy = .5 * (f % 2)
    elif f == 4:
        dy, dx, hx, hy = 1.8, -1.6, -1.2, 2.4
    else:
        dy, dx, hx, hy, mouth = -.6, 1, 1.2, .2, True
    slim = o.get("slim", 1.)

    def leg(hipx, hipy, phase, far, back):
        if f < 4:
            fx, up = hipx + 3.1 * math.cos(ph + phase), max(0, -math.sin(ph + phase)) * 2.4
        elif f == 4:
            fx, up = hipx + (1.6 if not back else 2.2), 0
        else:
            fx, up = hipx + (6 if not back else -4.6) - far, (4.4 if not back else .3) + far
        fx = max(2.6, min(fx, 28.6))
        fy = 21.6 - up
        kx = (hipx + fx) / 2 + (-1.3 if back else .7)
        ky = (hipy + fy) / 2 + .4
        R = o.get("sock", F)
        c.tube([P(hipx, hipy), P(kx, ky)], [2.3 * s * slim, 1.3 * s * slim], F, dim=far)
        c.tube([P(kx, ky), P(fx, fy), P(fx + .9, fy)], [1.25 * s * slim, .95 * s, 1. * s], R, dim=far, line=0 if not far else 2)

    bx = dx
    leg(20 + bx, 14.4 + dy, math.pi, 1, False)
    leg(9.6 + bx, 14 + dy, 0, 1, True)
    # ekor
    w = math.sin(ph) * 1.4 if f < 4 else (-2 if f == 4 else 1.5)
    for k in range(o.get("tails", 1)):
        a = k - (o.get("tails", 1) - 1) / 2
        p = [P(7 + bx, 11.4 + dy), P(3.4 + bx * .6, 10 + dy - a * 3.4), P(.2 + abs(a) * .6, 8.4 - a * 6 + w * .5 + dy), P(-2.6 + abs(a) * 1.6, 5.6 - a * 7.4 + w + dy)]
        if not o.get("tails"):
            p = [P(7.4 + bx, 11.2 + dy), P(4.2 + bx * .5, 10.6 + dy + w * .3), P(1.8, 12.4 + w + dy)]
            c.tube(p, [1.3 * s, 2.1 * s, .5 * s], F, dim=0, top=4)
        else:
            c.tube(p, [1.1 * s, 1.7 * s, 2. * s, .5 * s], F, top=4)
            c.tube(p[2:], [1.7 * s, .5 * s], "bone", line=0)
            if o.get("wisp"):
                c.px([p[3], (p[3][0], p[3][1] - 1)], "fire", 4, glow=True)
    # badan
    c.tube([P(9.4 + bx, 12.4 + dy), P(14 + bx, 12.2 + dy), P(19.4 + bx, 12 + dy)], [3.7 * s * slim, 3.3 * s * slim, 4.5 * s * slim], F, top=4)
    c.tube([P(12 + bx, 15.2 + dy), P(19 + bx, 15.4 + dy)], [.9 * s, 1.2 * s], B, line=0, dim=0)
    leg(18 + bx, 14.6 + dy, 0, 0, False)
    leg(8.6 + bx, 13.6 + dy, math.pi, 0, True)
    # surai leher
    X, Y = 24.2 + bx + hx, 8.6 + dy + hy
    c.tube([P(18.6 + bx, 11 + dy), P(X - 1.4, Y + .4)], [4.3 * s * slim, 3. * s * slim], o.get("mane", F), top=4, line=1)
    c.tube([P(20 + bx, 14 + dy), P(X - 1, Y + 2.4)], [1.7 * s, 1.3 * s], B, line=0)
    if o.get("spikes"):
        o["spikes"](c, P, bx, dy, X, Y, f)
    # telinga jauh, kepala, moncong
    e = o.get("ear", 1.)
    c.poly([P(X - .8, Y - 1.6), P(X + .5, Y - 2.8 - 2.6 * e), P(X + 2, Y - 1.4)], F, idx=2)
    j = 1.5 if mouth else 0
    if mouth:
        c.tube([P(X + 1.4, Y + 2.2), P(X + 4.4, Y + 3.6)], [1.1 * s, .7 * s], B, dim=1)
        c.poly([P(X + 1.6, Y + .8), P(X + 5.6, Y + 1), P(X + 4.6, Y + 3.2), P(X + 1.6, Y + 2.6)], "cloth_r", idx=1, line=0)
    c.ell(*P(X, Y), 3.1 * s, 2.8 * s, F, top=4)
    c.tube([P(X + 1.6, Y + .7 - j * .3), P(X + 5.2, Y + 1.1 - j * .7)], [1.8 * s, 1.05 * s], o.get("snout", F), line=0, top=4)
    c.tube([P(X + .6, Y + 2), P(X + 2.2, Y + 2 - j * .4)], [.8 * s, .7 * s], B, line=0)
    c.poly([P(X - 2.6, Y - .8), P(X - 1.6 - .5 * e, Y - 2.6 - 2.6 * e), P(X + .8, Y - 2)], F, idx=3)
    c.seg(P(X - 1.6, Y - 1.6), P(X - 1.6 - .3 * e, Y - 2.4 - 1.4 * e), o.get("inear", "cloth_r"), 3)
    nx, ny = P(X + 5.4, Y + .4 - j * .7)
    n = max(1, int(s))
    c.px([(nx + a, ny + b) for a in range(n) for b in range(n)], "black", 1)
    ex, ey = P(X + 1.5, Y - .5)
    ec = o.get("eye", ("gold", 4))
    if s < 1.5:
        c.px([(ex, ey)], *ec)
        c.px([(ex - 1, ey - 1), (ex, ey - 1)], F, 1)
    else:
        c.px([(ex, ey), (ex + 1, ey), (ex - 1, ey), (ex, ey - 1)], *ec)
        c.px([(ex + 1, ey)], ec[0], 5)
        c.seg((ex - 2, ey - 2), (ex + 2, ey - 1), F, 0)
        for q in (0, 1):                             # tanda api merah di dahi dan pipi
            c.seg(P(X - 1.4, Y - 1.4 + q * .5), P(X + 1, Y - 2. + q * .5), "cloth_r", 4 - q)
            c.seg(P(X - 2, Y + 1 + q * .5), P(X + .6, Y + .6 + q * .5), "cloth_r", 4 - q)
    if mouth:
        for q in ((3.2, 1.3), (4.8, 1.)):
            c.px([P(X + q[0], Y + q[1])] + ([P(X + q[0], Y + q[1] + .6)] if s > 1.5 else []), "white", 5)
        c.px([P(X + 3.8, Y + 2.8)], "white", 5)
    else:
        c.seg(P(X + 2.6, Y + 2), P(X + 5, Y + 1.8), F, 1)


def ice_spikes(c, P, bx, dy, X, Y, f):
    for k, (x, y, h) in enumerate([(9, 9.4, 3.4), (12.4, 9, 4.6), (16, 8, 5.4), (19.4, 6.4, 4.6)]):
        x, y = x + bx, y + dy
        c.poly([P(x - 1.4, y + 1.4), P(x - 3, y - h), P(x + 1.8, y + 1)], "crystal", idx=4)
        c.seg(P(x - 1.2, y), P(x - 2.8, y - h + 1), "crystal", 5)


def king_mane(c, P, bx, dy, X, Y, f):
    """Surai gelap berujung api ungu, rebah ke belakang."""
    w = (0, .5, 0, -.5, -.9, .9)[f]
    for k, (x, y, h) in enumerate([(15, 9.6, 4.4), (17.6, 12.6, 4.6), (18, 8.6, 6), (19.6, 11.4, 5.6), (20, 7, 7.4), (22, 9.4, 7), (23.4, 5.8, 6.4), (24, 8, 5.6)]):
        x, y = x + bx, y + dy
        if k > 3:
            x, y = x + (X - 24.2 - bx) * .6, y + (Y - 8.6 - dy) * .6
        a = P(x, y)
        m = P(x - h * .5, y - h * .34)
        e = P(x - h - w, y - h * (.62 + .1 * (k % 2)) + w * .4)
        c.tube([a, m, e], [4.4, 3, .5], "black", top=4, line=2)
        c.tube([((m[0] + e[0]) / 2, (m[1] + e[1]) / 2), e], [1.5, .5], "purple", line=0, dim=-1)


def king_extra(c, f):
    quad(c, f, 1.92, dict(fur="fur_wolf", belly="grey", mane="black", snout="fur_wolf", eye=("lava", 4), ear=1.3, spikes=king_mane, off=(1, 3.4), sock="black", slim=1.02))


def wolf(c, f):
    quad(c, f, 1, dict(fur="fur_wolf", belly="bone", eye=("gold", 4)))


def icewolf(c, f):
    quad(c, f, 1, dict(fur="ice", belly="snow", eye=("cloth_r", 4), spikes=ice_spikes, sock="blue", inear="blue"))


def fox(c, f):
    quad(c, f, .86, dict(off=(4.6, 3), fur="fur_fox", belly="bone", eye=("teal", 5), ear=1.55, slim=.78, tails=3, sock="brown", wisp=True, inear="brown"))


def boar(c, f):
    ph = f / 4 * TAU
    dy = -(f % 2) * .7 if f < 4 else (1.2 if f == 4 else -.4)
    dx = 0 if f < 4 else (-2 if f == 4 else 1.4)
    F = "fur_boar"

    def leg(x, phase, far):
        if f < 4:
            fx, up = x + 2.2 * math.cos(ph + phase), max(0, -math.sin(ph + phase)) * 1.8
        else:
            fx, up = x + ((3 if x > 14 else -3.4) if f == 5 else 1.4), (1.6 if f == 5 and x > 14 else 0)
        c.tube([(x, 15 + dy), (fx, 20.6 - up)], [2.3, 1.3], F, dim=far)
        c.tube([(fx, 21.4 - up), (fx + .8, 21.6 - up)], 1.05, "black", dim=0, top=3, line=0)
    leg(20 + dx, math.pi, 1)
    leg(9 + dx, 0, 1)
    c.tube([(5.4 + dx, 10 + dy), (3 + dx * .6, 9 + dy), (2.6 + dx * .6, 11 + dy + math.sin(ph))], [.8, .7, .8], F)
    c.tube([(8.4 + dx, 12.6 + dy), (13 + dx, 11.4 + dy), (18.6 + dx, 11 + dy)], [4.6, 5.4, 6.2], F, top=4)
    c.tube([(9 + dx, 16 + dy), (18 + dx, 16.4 + dy)], .9, F, line=0, dim=2)
    # bulu tegak di punggung
    for k in range(8):
        x = 7 + k * 2 + dx
        y = 8.2 - 3.6 * math.sin((k + 1) / 9 * 2.3) + dy
        c.poly([(x - 1, y + 2.4), (x - 2.2, y - 1.6 - (k > 3)), (x + 1.6, y + 1.8)], "hair", idx=2 + k % 2, line=1)
    leg(18 + dx, 0, 0)
    leg(7.6 + dx, math.pi, 0)
    X = 24 + dx
    Y = 13 + dy + (2 if f == 4 else (1 if f == 5 else 0))
    c.tube([(X - 3, Y - 1.4), (X + 1.4, Y + .4), (X + 4.4, Y + 1.8)], [4.2, 3.2, 1.9], F, top=4)
    c.ell(X + 5.1, Y + 1.9, 1.2, 2, "peach", line=1, dim=1)
    c.px([(X + 5, Y + 2)], "peach", 0)
    c.poly([(X - 4.4, Y - 3), (X - 4.8, Y - 7), (X - .4, Y - 3.6)], F, idx=2)
    c.seg((X - 4, Y - 4), (X - 4.4, Y - 5.6), "peach", 2)
    c.px([(X + .6, Y - 1.2)], "lava", 4)
    c.px([(X - .4, Y - 2.2), (X + .6, Y - 2.2), (X - .4, Y - 1.2)], F, 1)
    c.tube([(X + 1.8, Y + 4), (X + 3.8, Y + 3.6), (X + 4.4, Y + .2)], [.9, .8, .4], "bone", line=1)   # taring
    c.px([(X + 1.4, Y + 4)], "bone", 5)


def snake(c, f):
    S = "scale_g"
    n = 26
    if f < 4:
        ph = f / 4 * TAU
        pts = [(2.5 + 17.5 * t, 19.4 + 1.5 * math.sin(t * 9.5 - ph) * (1 - .3 * t)) for t in np.linspace(0, 1, n)]
        head, neck = (25, 8.4 + .6 * math.sin(ph)), [(22.6, 17), (21, 13), (22, 9.4 + .6 * math.sin(ph))]
    elif f == 4:
        pts = [(3 + 16 * t, 19.6 + 1.2 * math.sin(t * 12)) for t in np.linspace(0, 1, n)]
        head, neck = (19, 7), [(20.6, 17), (15.6, 13.4), (15.6, 8)]
    else:
        pts = [(2.5 + 15 * t, 19.6 + .9 * math.sin(t * 10)) for t in np.linspace(0, 1, n)]
        head, neck = (25, 11.4), [(19, 17.4), (20, 13.6), (22.6, 11.6)]
    pts = [(float(a), float(b)) for a, b in pts]
    rad = [.7 + 2.3 * min(1, k / n * 1.5) for k in range(n)]
    c.tube(pts, rad, S, top=4)
    for k in range(5, n, 4):   # belang
        x, y = pts[k]
        c.px([(x, y - rad[k] + .6), (x + 1, y - rad[k] + .6), (x, y - rad[k] + 1.6)], "gold", 3)
    # lingkar tubuh depan
    c.tube([pts[-1], (23.5, 19.8), (20, 20.6), (14, 20.4), (11, 19.4)] if f != 5 else [pts[-1], (20, 19.4)], [3, 2.8, 2.4, 2, 1] if f != 5 else [3, 2.6], S, top=4)
    if f != 5:
        for x in (14, 17, 20):
            c.px([(x, 19), (x + 1, 19), (x, 20)], "gold", 3)
    c.tube([pts[-1] if f == 5 else (22.6, 19)] + neck + [head], [2.7, 2.6, 2.5, 2.4, 2.2], S, top=4)
    c.tube([(a + 1.2, b + .4) for a, b in neck], .95, "gold", line=0, top=4)
    X, Y = head
    if f == 5:
        c.tube([(X, Y + 1), (X + 3.4, Y + 3.6)], [1.7, .9], S, dim=1)
        c.poly([(X + .4, Y - .6), (X + 5, Y - 1), (X + 4, Y + 3), (X + .4, Y + 2)], "cloth_r", idx=2, line=0)
        c.tube([(X - 1, Y - 1), (X + 4.4, Y - 2.4)], [2.4, 1.2], S, top=4, line=0)
        c.px([(X + 4, Y - 1), (X + 4, Y), (X + 3, Y + 2)], "white", 5)
        c.px([(X + 1, Y - 2)], "gold", 5)
        c.px([(X, Y - 3), (X + 1, Y - 3)], S, 1)
    else:
        c.tube([(X - .6, Y), (X + 3.2, Y + .7)], [2.7, 1.6], S, top=4)
        c.px([(X + 1, Y - 1)], "gold", 5)
        c.px([(X, Y - 2), (X + 1, Y - 2)], S, 1)
        c.seg((X + 1, Y + 1.6), (X + 4, Y + 1.4), S, 1)
        if f in (1, 3, 4):
            c.px([(X + 5, Y + 1), (X + 6, Y), (X + 6, Y + 2)], "cloth_r", 4, glow=True)


def golem(c, f):
    S = "stone"
    ph = f / 4 * TAU
    dy = -(f % 2) if f < 4 else (1 if f == 4 else 2)
    dx = {4: -2, 5: 2}.get(f, 0)
    sw = math.cos(ph) if f < 4 else 0

    def rock(cx, cy, w, h, seed, dim=0, glow=False):
        rng = np.random.default_rng(seed)
        n = 8
        pts = [(cx + math.cos(k / n * TAU + .3) * w * rng.uniform(.88, 1.1), cy + math.sin(k / n * TAU + .3) * h * rng.uniform(.88, 1.1)) for k in range(n)]
        m = c.mask(pts)
        u, v = (c.X - cx) / w, (c.Y - cy) / h
        idx = np.where(u * .7 + v < -.55, 4, np.where(u * .5 + v < .25, 3, 2))   # bidang patah
        idx = np.where((u > .5) & (v > -.2), 1 + (v < .3), idx)
        c.paint(m, S, idx, dim=dim)
        edge = (np.abs(u * .7 + v + .55) < .1) & m
        c.paint(edge, S, 5, line=0, dim=dim)
    # kaki
    for far, sx, p in ((1, 24, -1), (0, 15, 1)):
        fx = sx + dx * .4 - sw * p * 2.4 + (3 * p * -1 if f == 5 else 0)
        up = max(0, -math.sin(ph) * p) * 2 if f < 4 else 0
        rock(fx, 29 + dy * .5 - up, 3.8, 4, 3 + far, far)
        rock(fx + .8, 35 - up, 4.6, 3.2, 5 + far, far)
    # lengan jauh
    def limb(far, hand, elbow, sh):
        rock(*sh, 3.8, 3.8, 11 + far, far)
        rock(*elbow, 3.4, 3.8, 13 + far, far)
        rock(*hand, 4.9, 4.7, 15 + far, far)
    if f < 4:
        limb(1, (32 + sw * 2.5, 27 + dy), (31 + sw, 20.5 + dy), (28, 15 + dy))
    elif f == 4:
        limb(1, (31, 7), (31.5, 12.5), (27, 15 + dy))
    else:
        limb(1, (34, 31), (33, 24), (29, 18 + dy))
    rock(20 + dx, 24 + dy, 7, 4.6, 21)
    rock(20 + dx, 16.5 + dy, 11.4, 8, 23)
    # inti menyala & retakan
    X, Y = 22 + dx, 17 + dy
    hot = 5 if f in (4, 5) else 4
    for a, b in (((X, Y), (X - 7, Y - 3)), ((X, Y), (X + 6, Y - 4)), ((X, Y), (X - 3, Y + 6)), ((X - 5, Y - 2), (X - 8, Y + 2))):
        c.seg(a, b, "lava", 3)
    c.ell(X, Y, 3.4, 3.4, "stone", dim=2)
    c.ell(X, Y, 2.5, 2.5, "lava")
    c.px([(X - 1, Y - 1), (X, Y - 1), (X - 1, Y), (X, Y)], "lava", hot)
    # kepala
    hx, hy = 24 + dx * 1.4, 8 + dy + (1 if f == 5 else 0)
    rock(hx, hy, 5.8, 5, 31)
    c.poly([(hx - 5, hy - 2.4), (hx + 6, hy - 1.4), (hx + 6, hy + .2), (hx - 4, hy - .4)], S, idx=1, line=0)
    c.px([(hx + 1, hy), (hx + 2, hy), (hx + 5, hy)], "lava", 4)
    c.px([(hx + 1, hy + 1), (hx + 2, hy + 1), (hx + 5, hy + 1)], "lava", 3)
    c.seg((hx, hy + 3), (hx + 4, hy + 3), S, 1)
    # lumut
    for x, y in ((hx - 4, hy - 4), (hx - 3, hy - 5), (hx - 2, hy - 5), (hx - 1, hy - 5), (hx - 3, hy - 4), (hx - 2, hy - 4), (hx - 4, hy - 3), (hx + 1, hy - 5)):
        c.px([(x, y)], "forest", 4 if y < hy - 4 else 3)
    for k in range(7):
        c.px([(11 + dx + k, 11 + dy - (k > 1) - (k > 4))], "forest", 5 if k % 3 == 1 else 4)
        if k % 2 == 0:
            c.px([(11 + dx + k, 12 + dy - (k > 1) - (k > 4)), (11 + dx + k, 13 + dy - (k > 1) - (k > 4))], "forest", 3)
    if f < 4:
        limb(0, (8 - sw * 2.5, 28 + dy), (8.5 - sw, 21 + dy), (10.5, 15 + dy))
    elif f == 4:
        limb(0, (6.5, 6), (6, 12), (9, 16 + dy))
    else:
        limb(0, (27, 33), (19, 28), (13, 21 + dy))
        c.px([(33, 37), (36, 35), (22, 37), (37, 33), (38, 37)], "dirt", 4)


def fbm(x, y, seed, per=1 << 30):
    """Derau nilai halus; `per` = periode y supaya nyala berulang mulus."""
    def h(i, j):
        n = (i.astype(np.int64) * 374761393 + np.mod(j, per).astype(np.int64) * 668265263 + seed * 1274126177) & 0xffffffff
        n = ((n ^ (n >> 13)) * 1274126177) & 0xffffffff
        return ((n ^ (n >> 16)) & 0xffff) / 65535
    i, j = np.floor(x), np.floor(y)
    u, v = x - i, y - j
    u, v = u * u * (3 - 2 * u), v * v * (3 - 2 * v)
    return (h(i, j) * (1 - u) + h(i + 1, j) * u) * (1 - v) + (h(i, j + 1) * (1 - u) + h(i + 1, j + 1) * u) * v


def flame(c, cx, base, w, h, phase, ramp="fire", seed=1, line=0, bands=(0, .2, .42, .68, .88), lean=0., glow=True, cell=4.):
    """Lidah api: derau bergulir ke atas; phase 0..1 satu putaran mulus."""
    t = (base - c.Y) / h                       # 0 dasar, 1 ujung
    per = 4
    n = fbm(c.X / cell + 7, (c.Y / cell) + phase * per, seed, per) * .7 + fbm(c.X / cell * 2, c.Y / cell * 2 + phase * per * 2, seed + 5, per * 2) * .3
    x = (c.X - cx - lean * np.clip(t, 0, 1) ** 1.5 - (n - .5) * w * 1.1 * np.clip(t, 0, 1)) / w
    prof = np.sqrt(np.clip(t * 3.6 + .25, 0, 1)) * np.clip(1.08 - t, 0, 1) ** .75
    v = prof - np.abs(x) + (n - .5) * .75 * np.clip(t + .15, 0, 1)
    v = np.where((t < -.04) | (t > 1.1), -1, v)
    idx = np.zeros(v.shape, int)
    for b in bands:
        idx += v > b
    c.paint(v > bands[0], ramp, idx, line=line, glow=glow)


def firespirit(c, f):
    """Roh api: topeng arang bertanduk di dalam kobaran, ekor meruncing."""
    p = (f % 4) / 4
    dx = {4: -1.5, 5: 1.5}.get(f, 0)
    hop = (0, -1, 0, 1)[f] if f < 4 else 0
    y = 17 + hop
    lean = {4: 1, 5: -6}.get(f, -1.5)
    sway = math.sin(p * TAU) * 1.4
    c.tube([(12 + dx, y + 4), (10 + dx + sway * .5, y + 9), (12.6 + dx - sway, y + 13)], [6, 3.6, .5], "fire", dim=1)
    for ox, h, w, k in ((-5, 15, 3.6, 2), (5, 14, 3.4, 5), (0, 22, 6.6, 3)):
        flame(c, 12 + dx + ox, 24 + hop, w, h, (p + k * .3) % 1, seed=k, bands=(.02, .2, .42, .7, 9), lean=lean, glow=False, cell=3.4)
    c.tube([(12 + dx, y + 5), (11 + dx + sway * .4, y + 8.5), (12.2 + dx - sway * .7, y + 11)], [4.4, 2.4, .4], "fire", line=0, dim=-1)
    # tangan api
    hands = [(3.6 + dx, y + 3 + hop), (20.4 + dx, y + 3 - hop)] if f < 4 else [(4, y - 5), (20, y - 6)] if f == 4 else [(20.4, y - 1), (20.8, y + 5)]
    for q, (hx, hy) in enumerate(hands):
        c.tube([(12 + dx + (q * 2 - 1) * 4, y + 3), (hx, hy)], [1.4, 1], "fire", line=1)
        c.ell(hx, hy, 2.1, 2.1, "fire", line=2)
        c.px([(hx - (f + q) % 2, hy - 3), (hx, hy - 3)], "fire", 3)
    # topeng
    X = 13 + dx
    c.tube([(X - 3, y - 3), (X - 5, y - 5.4), (X - 4.4, y - 8)], [1.3, 1, .4], "volcano")
    c.tube([(X + 3, y - 3), (X + 5, y - 5.4), (X + 4.8, y - 8)], [1.3, 1, .4], "volcano")
    c.poly([(X - 4.4, y - 3), (X, y - 4.6), (X + 4.6, y - 3), (X + 4, y + 2), (X + .4, y + 5), (X - 3.4, y + 2)], "volcano",
           idx=np.where(c.X + c.Y < X + y - 3, 3, np.where(c.X > X + 2, 1, 2)))
    a = f in (4, 5)
    for e in (-3, 2):
        c.px([(X + e, y), (X + e + 1, y)], "fire", 5)
        c.px([(X + e, y - 1), (X + e + 1, y - 1)] if a else [(X + e + (e > 0), y - 1)], "fire", 4)
    c.px([(X - 2, y + 2), (X - 1, y + 3), (X, y + 2), (X + 1, y + 3), (X + 2, y + 2)] + ([(X - 1, y + 2), (X + 1, y + 2), (X, y + 3)] if a else []), "fire", 4)
    for k in range(3):   # bara lepas
        e = (p + k / 3) % 1
        c.px([(4 + k * 8 + math.sin(e * 6 + k) * 1.5, 12 - e * 10)], "fire", 4 - int(e * 2), glow=True)


# ============================================================ naga giok
N, NM = "scale_n", "cloth_r"


def naga_head(c, f):
    j = 5. * f
    c.tube([(4, 22), (16, 21)], [8.6, 8.4], N, top=4)          # leher
    # surai menjuntai ke belakang, dua lapis
    for lay in (0, 1):
        for k, (x, y, a, l) in enumerate([(19, 9, 3.62, 13), (17, 13, 3.42, 15), (16, 18, 3.2, 15), (16, 23, 2.98, 14.4), (17, 28, 2.72, 13), (19, 31, 2.4, 9)]):
            l = l * (1 if lay == 0 else .62)
            y += lay * 1.6
            wv = math.sin(k * 1.9 + f * 2.2) * 1.4
            c.tube([(x + 2, y), (x + math.cos(a + .25) * l * .55, y + math.sin(a + .25) * l * .55 + wv), (max(1.4, x + math.cos(a) * l), y + math.sin(a) * l + wv * .4)],
                   [3.2, 2.4, .4], NM, top=4 + lay, dim=1 - lay)
    c.tube([(23, 10), (20, 4.6), (14, 3.4)], [1.3, 1.1, .4], "gold", dim=1)      # tanduk jauh
    # rahang bawah
    c.tube([(20, 26 + j * .2), (27, 28.4 + j * .7), (36, 27 + j)], [4.4, 3, 1.9], N, top=4)
    c.tube([(22, 29.6 + j * .4), (28, 30.6 + j * .75), (35, 28.6 + j)], [1.3, 1.2, .7], "bone", line=0)
    if f:
        c.poly([(22, 22), (41, 22), (38.6, 25), (37, 29.6), (28, 31), (23, 28)], NM, idx=1, line=0)
        c.tube([(24, 28), (30, 29), (35, 26.4), (38.6, 27)], [1.8, 1.7, 1.2, .5], "peach", line=1)
        for x in (27, 31, 35):
            c.poly([(x - 1.2, 31), (x + .2, 27), (x + 1.2, 30.8)], "bone", idx=5, line=0)
    # tengkorak tinggi, lekuk dahi, moncong tebal berhidung bulat
    c.ell(22, 17, 7.6, 7.8, N, top=4)
    c.tube([(23, 19), (31, 20), (38.4, 18.6)], [5.6, 4, 4.2], N, top=4, line=0)
    c.tube([(27, 15.6), (33, 16.4)], [1.6, 1.2], N, line=1, dim=-1)
    c.ell(39.4, 15.6, 3, 2.7, N, line=1, top=5)
    c.px([(40, 16), (41, 16), (41, 17)], N, 0)
    c.tube([(38, 14), (39.6, 11.4), (42.4, 11.2)], [1.3, 1, .4], "gold", line=1)     # cula hidung
    c.seg((25, 23.6), (42, 22.4), "bone", 4)
    if not f:
        c.seg((25, 24.6), (41, 23.4), N, 0)
    for x in (28, 32, 36, 40):
        h = 4 if x in (28, 40) else 2.6
        c.poly([(x - 1.3, 23), (x + 1.3, 22.8), (x + .2, 23 + h)], "bone", idx=5, line=1)
    # pipi berduri
    for x, y, a in ((21, 21, 2.7), (21.5, 24, 2.4), (23, 26, 2.05)):
        c.tube([(x, y), (x + math.cos(a) * 6.4, y + math.sin(a) * 6.4)], [2.1, .4], N, top=5, line=2)
    # alis emas dan mata
    c.ell(27, 17.4, 3, 2.3, "black", line=0, dim=2)
    c.ell(27.4, 17.4, 2.2, 1.7, "fire", line=0)
    c.px([(28, 16), (28, 17), (28, 18)], "hair", 0)
    c.px([(26, 16)], "fire", 5)
    c.tube([(19.6, 13), (24, 12), (29, 14), (31.4, 16.4)], [1, 1.9, 1.6, .5], "gold")
    for x, y in ((19, 16), (22, 19), (31, 20), (34, 19), (36, 20)):
        c.px([(x, y), (x + 1, y + 1), (x + 2, y)], N, 2)
        c.px([(x + 1, y)], N, 5)
    # tanduk dekat bercabang
    c.tube([(20.6, 11.4), (17, 6), (10.4, 3.4), (6, 3.8)], [1.9, 1.6, 1.1, .4], "gold")
    c.tube([(16.8, 6), (17, 1.6)], [1.3, .5], "gold", line=0)
    c.tube([(12, 4), (10, 1.4)], [1, .4], "gold", line=0)
    # telinga, janggut, kumis panjang
    c.tube([(19.6, 14.6), (14, 13.4), (10, 15.4)], [1.6, 2.1, .4], N, top=5)
    c.tube([(27, 31 + j * .7), (24.4, 35.4 + j * .4), (27, 38.4)], [1.9, 1.5, .4], NM, top=4)
    c.tube([(23, 29.6 + j * .4), (20, 34 + j * .3), (21.6, 37.6)], [1.8, 1.3, .4], NM, top=4)
    c.tube([(40, 19), (44.6, 21.6 + f), (43.6, 27 + f * 2), (46, 31 + f * 2), (44.6, 35 + f)], [.9, .85, .75, .65, .5], "gold")


def naga_scales(c, cx, cy, r):
    for q, y in enumerate(range(5, 17, 3)):
        for x in range(-2 + (q % 2) * 2, 25, 4):
            d = c.r[y, min(max(x, 0), 23)] if 0 <= x < 24 else -1
            if d == NAMES.index(N):
                c.px([(x, y), (x + 1, y + 1), (x + 2, y + 1), (x + 3, y)], N, 1 + (y < 12))
                c.px([(x + 1, y), (x + 2, y)], N, 5 if y < 8 else 4 if y < 13 else 3)


def naga_body(c, f):
    # tersambung bila ditumpuk mendatar tiap ~14 px; sirip merah di atas, perut di bawah
    for x in (3, 9, 15):
        c.poly([(x, 7), (x - 2, .8), (x + 6.6, 6.4)], NM, idx=3)
        c.seg((x, 5), (x - 1, 2), NM, 4)
    c.tube([(9, 13), (15, 13)], [8.8, 8.8], N, top=4)
    naga_scales(c, 12, 13, 8.8)
    m = (c.r == NAMES.index(N)) & (c.Y > 19.4)
    c.paint(m, "scale_n", 1, line=0)          # perut dalam bayangan: ruas yang bertumpuk terbaca sebagai satu tubuh
    c.paint(m & (c.Y > 20.4), "bone", 1, line=0)


def naga_tail(c, f):
    for x in (10, 15):
        c.poly([(x, 9), (x - 2.4, 3), (x + 5, 7.4)], NM, idx=3)
    c.tube([(17, 13), (10, 13), (6, 13)], [7.4, 4.4, 2.2], N, top=4)
    naga_scales(c, 12, 13, 8)
    m = (c.r == NAMES.index(N)) & (c.Y > 13 + (c.X - 4) * .3 + .6)
    c.paint(m, "bone", 3, line=1)
    for a, l in ((-.7, 8), (0, 5), (.7, 8)):    # jumbai api
        c.tube([(8.4, 13), (6 - l * .3, 13 + a * 5), (1.5 + abs(a) * 1.6, 13 + a * 11)], [1.6, 1.9, .4], NM, top=4)


# ============================================================ ikon 24x24
def pill(c, ramp, mark=None):
    c.ell(12, 13, 7.4, 7.4, ramp, top=4)
    c.tube([(6.6, 14), (9, 18), (13, 19.4)], .7, ramp, line=0, dim=0)
    c.ell(9.4, 10, 2, 1.5, ramp, rot=-.7, line=0)
    c.px([(8, 9), (9, 9), (9, 8), (10, 9), (8, 10)], ramp, 5)
    for k in range(3) if mark else []:
        a = k * TAU / 3 - 1.2
        c.tube([(13 + math.cos(a) * 1.4, 14 + math.sin(a) * 1.4), (13 + math.cos(a + .8) * 3.8, 14 + math.sin(a + .8) * 3.8)], [1, .4], mark, line=0)


def ic_herb(c):
    c.tube([(12, 22), (11.6, 15), (12.4, 8)], [1, .9, .8], "bamboo")
    for x, y, a, l in ((11.6, 18, 3.6, 8), (12, 17, -.35, 8), (11.8, 13, 3.8, 7.4), (12.2, 12, -.7, 7.4)):
        c.tube([(x, y), (x + math.cos(a) * l * .55, y + math.sin(a) * l * .7), (x + math.cos(a) * l, y + math.sin(a) * l * .8)], [.6, 2.2, .4], "grass")
        c.seg((x, y), (x + math.cos(a) * l * .8, y + math.sin(a) * l * .72), "grass", 5)
    for x, y in ((12, 4), (10, 7), (14.4, 6.6)):
        c.ell(x, y, 2.1, 2.1, "ice")       # kuncup embun biru, sama dengan herb.png di dunia
        c.px([(int(x), int(y))], "ice", 5)


def ic_lotus(c):
    c.ell(12, 19.8, 9.4, 2.8, "teal")
    c.seg((5, 20), (9, 21), "teal", 5)
    for a, l, w, dim in ((-2.85, 10, 2.5, 1), (-.29, 10, 2.5, 1), (-2.05, 13, 3, 1), (-1.09, 13, 3, 1), (-2.45, 10.6, 2.9, 0), (-.69, 10.6, 2.9, 0), (-1.57, 13, 3.6, 0)):
        ex, ey = 12 + math.cos(a) * l, 18.6 + math.sin(a) * l
        c.tube([(12 + math.cos(a) * 2, 18.4), (12 + math.cos(a) * l * .55, 18.6 + math.sin(a) * l * .5), (ex, ey)], [1.6, w, .3], "peach", dim=dim, line=2)
    c.ell(12, 18.6, 2.4, 1.3, "gold", line=1)


def ic_flame(c):
    c.tube([(12, 22.4), (11, 18), (12, 14)], [.9, .8, .8], "volcano")
    c.tube([(11, 20), (7, 18.6), (4.6, 19.6)], [.6, 1.6, .4], "volcano")
    c.tube([(12, 20), (16, 18), (19, 19)], [.6, 1.6, .4], "volcano")
    for a, l in ((-2.8, 8.4), (-.35, 8.4), (-2.25, 9.6), (-.9, 9.6), (-1.57, 12)):
        ex, ey = 12 + math.cos(a) * l, 14.4 + math.sin(a) * l
        c.tube([(12, 14.6), ((12 + ex) / 2 + math.cos(a) * 1.4, (14.4 + ey) / 2 + 1), (ex, ey)], [1.6, 2.5, .3], "fire", top=4)
        c.seg((12, 14), ((12 + ex) / 2 + math.cos(a), (14 + ey) / 2 + 1), "fire", 5)
    c.ell(12, 13.6, 1.9, 1.7, "fire", dim=-2)


def facet(c, pts, center, ramp, tones):
    n = len(pts)
    for k in range(n):
        c.poly([pts[k], pts[(k + 1) % n], center], ramp, idx=tones[k], line=0)


def ic_ore(c):
    facet(c, [(2, 19), (4, 11), (9, 5), (16, 5), (21, 12), (21, 20), (12, 22)], (11, 14), "stone", (3, 4, 5, 3, 2, 1, 2))
    for x, y, r in ((8, 13, 2.2), (13.4, 11, 2.6), (12, 17.4, 2.4), (17.6, 15, 2), (6.4, 17.6, 1.4)):    # butir emas, sama dengan ore.png di dunia
        c.ell(x, y, r, r * .85, "gold", line=1)
        c.px([(int(x - .5), int(y - 1))], "gold", 5)


def ic_core(c):
    for r, i in ((9.4, 1), (8.2, 2)):
        c.paint(((c.X - 12) ** 2 + (c.Y - 12) ** 2) < r * r, "purple", i, line=0)
    c.ell(12, 12, 7, 7, "lava", top=4)
    a = np.arctan2(c.Y - 12, c.X - 12)
    r = np.hypot(c.X - 12, c.Y - 12)
    c.paint((r < 6) & (np.sin(a * 2 + r * 1.1) > .72), "lava", 5, line=0)
    c.px([(8, 7), (9, 7), (8, 8)], "white", 5)


def ic_scale(c):
    """Tiga sisik naga bertumpuk, tepi emas."""
    for x, y, q in ((12, 6.6, .78), (6.8, 10.4, .8), (17.2, 10.4, .8), (12, 15.6, .86)):
        def sh(k):
            return [(x + a * k * q, y + b * k * q) for a, b in ((-6, -5), (-3, -6.6), (0, -5.6), (3, -6.6), (6, -4), (6, 2), (4.6, 5), (2, 7), (0, 7.4), (-2, 7), (-4.6, 5), (-6, 2))]
        c.poly(sh(1), "gold", idx=np.where(c.X + c.Y < x + y, 4, 3))
        c.poly(sh(.76), N, idx=np.where(c.X + c.Y < x + y - 3, 5, np.where(c.X + c.Y < x + y + 2, 4, 3)), line=0)
        c.seg((x + .5, y - 2), (x + .5, y + 3 * q), N, 2)


def ic_heal(c):
    pill(c, "cloth_r")
    c.poly([(11, 10), (14, 10), (14, 12), (16, 12), (16, 15), (14, 15), (14, 17), (11, 17), (11, 15), (9, 15), (9, 12), (11, 12)], "white", idx=5, line=1)


def ic_qi(c):
    pill(c, "blue", "qi")


def ic_fondasi(c):
    pill(c, "gold")
    c.poly([(9, 10), (17, 10), (17, 18), (9, 18)], "brown", idx=1, line=0)      # segel empat penjuru
    c.poly([(10, 11), (16, 11), (16, 17), (10, 17)], "gold", idx=5, line=0)
    c.poly([(12, 13), (14, 13), (14, 15), (12, 15)], "cloth_r", idx=2, line=0)


def ic_inti(c):
    ic_glow(c, "fire")
    pill(c, "gold", "fire")


def ic_jiwa(c):
    ic_glow(c, "purple")
    pill(c, "purple")
    c.ell(13, 12.4, 1.8, 1.8, "white", line=0)     # bayi jiwa
    c.tube([(10.4, 17), (15.6, 17)], 1.4, "white", line=0)
    c.tube([(13, 14), (13, 16.4)], 1.5, "white", line=0)


def ic_dewa(c):
    ic_glow(c, "gold")
    pill(c, "white", "gold")
    for k in range(8):
        a = k * TAU / 8
        c.px([(12 + math.cos(a) * 10.4, 13 + math.sin(a) * 10)], "gold", 5)


def ic_glow(c, ramp):
    r = np.hypot(c.X - 12, c.Y - 13)
    a = np.arctan2(c.Y - 13, c.X - 12)
    c.paint(r < 9.3 + 1.2 * np.sin(a * 6), ramp, 2, line=0)


def ic_stone(c):
    for x, y, s, r in ((16, 15, .72, "qi"), (7.4, 16, .62, "qi"), (11.6, 12, 1, "qi")):
        facet(c, [(x - 5 * s, y - 3 * s), (x - 1.6 * s, y - 9.4 * s), (x + 3 * s, y - 7 * s), (x + 5 * s, y + 2 * s), (x + 1.4 * s, y + 9 * s), (x - 3.8 * s, y + 5.6 * s)], (x - .4 * s, y - 1.6 * s), r, (5, 4, 3, 1, 2, 4))


def ic_sword(c):
    c.tube([(8.6, 15.4), (20.4, 3.4)], [1.9, 1.2], "metal", line=1)
    c.seg((9, 15), (19, 5), "metal", 5)
    c.seg((10, 16), (20, 5), "metal", 2)
    c.tube([(5.4, 14), (10, 18.8)], 1.3, "gold")
    c.tube([(6.8, 17.4), (3.6, 20.6)], 1.2, "cloth_r")
    c.ell(3, 21, 1.4, 1.4, "gold")
    c.tube([(3, 22), (6, 22.4)], [.6, .8], "cloth_r")


def ic_api(c):
    flame(c, 12, 22.4, 8.6, 21, .1, seed=8, bands=(0, .16, .34, .55, .78), glow=False)


def ic_es(c):
    for k in range(6):
        a = k * TAU / 6 - TAU / 4
        p = lambda r, o=0: (12 + math.cos(a + o) * r, 12 + math.sin(a + o) * r)
        c.tube([p(1), p(9.8)], [1.3, .9], "ice", line=0)
        c.tube([p(5.4), p(8.8, .42)], .8, "ice", line=0)
        c.tube([p(5.4), p(8.8, -.42)], .8, "ice", line=0)
    c.ell(12, 12, 2.6, 2.6, "ice", line=1)


def ic_petir(c):
    m = [(14, 1.4), (5, 13), (11, 13), (7.6, 22.4), (19, 9.4), (12.6, 9.4), (17, 1.4)]
    c.poly([(x + 1, y + .6) for x, y in m], "bolt", idx=2)
    c.poly(m, "gold", idx=np.where(c.X + c.Y * .3 < 14.6, 5, 4), line=0)


def ic_angin(c):
    for y, x1, r, s in ((8, 15, 3.2, -1), (13, 18, 2.6, -1), (17, 12, 2.4, 1)):
        c.tube([(2.6, y), (8, y - .4), (x1, y)] + [(x1 + math.sin(t) * r, y + s * (r - math.cos(t) * r)) for t in np.linspace(.3, 4.2, 9)], [.4, 1, 1.25] + [1.2 - k * .08 for k in range(9)], "wind")


def ic_tanah(c):
    facet(c, [(2.4, 21.6), (4, 13), (8, 10), (11, 21.6)], (7, 15), "sand", (4, 5, 2, 1))
    facet(c, [(13, 21.6), (14, 12), (18, 9), (21.8, 21.6)], (17.4, 15), "sand", (4, 5, 2, 1))
    facet(c, [(6.4, 22), (8, 8), (12, 2), (15.4, 7), (17, 22)], (11.6, 11), "dirt", (4, 5, 4, 2, 2))
    c.seg((12, 12), (13, 18), "dirt", 1)
    c.seg((12, 14), (10, 17), "dirt", 1)


ICONS = [ic_herb, ic_lotus, ic_flame, ic_ore, ic_core, ic_scale, ic_heal, ic_qi, ic_fondasi, ic_inti, ic_jiwa, ic_dewa,
         ic_stone, ic_sword, ic_api, ic_es, ic_petir, ic_angin, ic_tanah]


# ============================================================ efek (menghadap kanan, tanpa garis tepi)
def smoke(c, f):
    rng = np.random.default_rng(4)
    R = (3.6, 4.6, 5.2, 5.4)[f]
    for k in range(5):
        a = k * TAU / 5 + .4
        c.ell(8 + math.cos(a) * (1.6 + f * .6), 8.4 - f * .4 + math.sin(a) * (1.4 + f * .4), R * .62, R * .58, "smoke", line=0, glow=True, top=5)
    c.r[fbm(c.X / 2, c.Y / 2 + f, 7) < (0, .1, .26, .42)[f]] = -1
    c.a[:] = (230, 205, 165, 110)[f]


def flame_loop(c, f):
    flame(c, 8, 23.6, 6.6, 22, f / 6, seed=11, bands=(0, .15, .32, .54, .76), cell=3.6)


def leaf(c, f):
    c.stamp(0, 0, [["......", "..de..", ".bcde.", ".abc..", "a.....", "......"],
                   ["......", "......", ".bcde.", "abbcd.", "......", "......"],
                   [".e....", ".dd...", ".bcd..", "..bc..", "....a.", "......"],
                   ["..e...", "..d...", "..cb..", "..cb..", "..b...", "..a..."]][f],
            {k: ("peach", i + 1) for i, k in enumerate("abcde")})


def drop_item(c, f):
    c.ell(6, 7.4, 4, 3.6, "brown")          # kantong barang
    c.poly([(4, 4), (3, 1.4), (6, 2.4), (9, 1.4), (8, 4)], "brown", idx=4)
    c.seg((4, 4), (7, 4), "gold", 4)
    c.px([(6, 7), (5, 8), (6, 8), (7, 8), (6, 9)], "gold", 4)


def shadow(c, f):
    d = ((c.X - 12) / 11) ** 2 + ((c.Y - 5) / 4.4) ** 2
    c.paint(d < 1, "black", 0, line=0)
    c.a[:] = np.where(d < .55, 110, 65)


def sword_fly(c, f):
    c.tube([(9, 6), (27, 6), (30.6, 6)], [1.9, 1.9, .5], "metal")
    c.seg((10, 5), (28, 5), "metal", 5)
    c.seg((10, 6), (27, 6), "qi", 4)
    c.tube([(8.6, 2.8), (8.6, 9.2)], 1.2, "gold")
    c.tube([(3, 6), (7.4, 6)], 1.1, "cloth_r")
    c.ell(2.6, 6, 1.4, 1.4, "gold")


def cursor(c, f):
    # pedang kecil, ujung di kiri atas = titik klik
    c.poly([(1, 1), (5.4, 2.6), (11, 9), (9, 11), (2.6, 5.4)], "metal", idx=np.where(c.X > c.Y, 5, 3))
    c.tube([(11.6, 7.6), (7.6, 11.6)], 1.1, "gold")
    c.tube([(10.6, 10.6), (13, 13)], 1.1, "cloth_r")
    c.ell(13.6, 13.6, 1.3, 1.3, "gold")


def main(out=None):
    ART.mkdir(parents=True, exist_ok=True)
    sheet("player", 24, 32, 8, lambda c, f, r: human(c, r, f, PLAYER), 3)
    sheet("rogue", 24, 32, 8, lambda c, f, r: human(c, r, f, ROGUE), 3)
    for fn in (npc_tetua, npc_alkemis, npc_pedagang, npc_kitab):
        sheet(fn.__name__, 24, 32, 2, fn)
    for fn in (wolf, icewolf, boar, fox, snake):
        sheet(fn.__name__, 32, 24, 6, fn)
    sheet("golem", 40, 40, 6, golem)
    sheet("firespirit", 24, 32, 6, firespirit)
    sheet("wolfking", 64, 48, 6, king_extra)
    sheet("naga_head", 48, 40, 2, naga_head)
    sheet("naga_body", 24, 24, 1, naga_body)
    sheet("naga_tail", 24, 24, 1, naga_tail)
    sheet("icons", 24, 24, len(ICONS), lambda c, f: ICONS[f](c))
    for fn, w, h, n in ((smoke, 16, 16, 4), (flame_loop, 16, 24, 6), (leaf, 6, 6, 4), (shadow, 24, 10, 1)):
        sheet(fn.__name__, w, h, n, fn, outline=False)
    for fn, w, h in ((drop_item, 12, 12), (sword_fly, 32, 12), (cursor, 16, 16)):
        sheet(fn.__name__, w, h, 1, fn)
    for n, (w, h) in DONE.items():      # tiap bingkai harus berisi
        a = np.array(Image.open(ART / (n + ".png")))[..., 3]
        for y in range(0, a.shape[0], h):
            for x in range(0, a.shape[1], w):
                assert (a[y:y + h, x:x + w] > 0).sum() >= 4, (n, x // w, y // h)
    if out:
        contact(out)


def contact(out):
    groups = {"a_player": ["player"], "b_rogue_npc": ["rogue", "npc_tetua", "npc_alkemis", "npc_pedagang", "npc_kitab"], "c_beast": ["wolf", "icewolf", "boar", "fox", "snake"],
              "d_big": ["golem", "firespirit", "wolfking"], "e_naga": ["naga_head", "naga_body", "naga_tail"], "f_icons": ["icons"],
              "h_small": ["smoke", "flame_loop", "leaf", "drop_item", "shadow", "sword_fly", "cursor"]}
    for g, names in groups.items():
        ims = [Image.open(ART / (n + ".png")) for n in names]
        rows, x, y, rh, W = [], 2, 2, 0, max(260, max(i.width for i in ims) + 4) if g != "f_icons" else 460
        for i in ims:
            if x + i.width > W:
                x, y, rh = 2, y + rh + 2, 0
            rows.append((i, x, y))
            x += i.width + 2
            rh = max(rh, i.height)
        s = Image.new("RGBA", (W, y + rh + 2), (78, 122, 74, 255) if g != "g_fx" else (52, 60, 84, 255))
        for i, x, y in rows:
            s.alpha_composite(i, (x, y))
        s.resize((s.width * 6, s.height * 6), 0).convert("RGB").save(f"{out}/{g}.png")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else None)
