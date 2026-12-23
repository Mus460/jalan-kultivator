"""Gambar satwa dan bos Benua Nine Provinces: python tools/benua_satwa.py [--lihat berkas.png] [nama ...]
Satu lembar per musuh menghadap kanan, 6 bingkai: 0-3 jalan, 4 ancang, 5 serang. Orang 8 x 3 (bawah, atas, kanan)."""
import math
import sys
import numpy as np
from PIL import Image
import make_chars as M
from palette import ART, RAMP, _r

TAU = math.tau
RAMP.update({k: _r(v) for k, v in {
    "karatan": "2a1620 4e2526 7f3a28 b05a30 d68a4c f2c486", "besi": "1a1e30 323a50 525e76 7d8a9e adb9c4 e6eeee", "lumut": "16282c 2a4436 456540 6b8a4a 9cb064 d2d890",
    "salju2": "3c4c80 6a82b4 9cb8dc cadcf0 ecf5fc ffffff", "malam2": "0c0c2c 1c1f52 30367e 4c57b0 7f8fe0 c8d4ff", "komet": "123a66 1f6aa0 3aa0cc 74d4e6 bdf4f0 ffffff",
    "pasir2": "5a3440 8a5a48 b98a58 dcb878 f2dca4 fff6d2", "kacahijau": "0f3a40 1b625e 339484 66c8a6 aeecc8 f4fff0", "debu": "4a3040 755058 a07a6c c8a686 e6ceaa fbf0d2",
    "tinta": "08080f 16162a 26283f 40445f 6e7490 b4bccc", "kertas": "6a5048 9c8068 cbb490 e8d8b4 f8efd4 fffdf0", "singa": "24303a 41525a 647a7c 91a69e c0cfbe eef2dc",
    "merah2": "330c26 6a1630 a4263a d6453f f07a50 fcbc84", "kabut2": "3e4664 63708e 8f9db4 bac6d2 dde6ea ffffff", "rimba2": "1c1a1a 47301e 80501f c07c2a eaae48 fbe08c",
    "daun2": "10261c 1d4428 316c30 559440 8cbc54 cce484", "daging": "3c0c2c 721a40 ac3050 dc5a68 f59a90 ffd8c4", "kelabang": "26101e 4e1c24 822e28 b84e2c e08440 f8c878",
    "obsidian": "0c0a16 1e1a2e 342c44 524660 7c6c88 b4a4b8", "bara2": "3c0a1c 7a1a20 c43c1c f07a20 ffbe42 fff2a8", "giok2": "0a2e30 125048 1e7c60 3cac7c 7ed8a0 d0f8cc",
    "panda": "14141e 26283a 3c4054 dcd8d0 f4f2e8 ffffff", "lumpur": "2a1c28 48323a 6c4c48 96705a be9a74 e4cca0", "koi": "6a1c30 b03030 e8582c fb8e3c ffca70 fff6d0",
    "ungu2": "1a0c34 341a5c 57308c 8650bc b888e4 e6ccfc", "abu2": "1c1820 383038 5a4e52 867672 b4a294 e0d2bc", "bulan2": "202850 3c4c84 6478b4 98acd8 cadaf2 ffffff", "hutan2": "121c1c 22342a 3a5038 5c7048 8c985c c4c484",
}.items()})
M.NAMES[:] = list(RAMP)
M.LUT = np.array([RAMP[n] for n in M.NAMES], np.uint8)
DAFTAR = {}      # nama: (w, h, kolom, fungsi, baris)


def satwa(w, h):
    def f(fn): DAFTAR[fn.__name__] = (w, h, 6, fn, 1); return fn
    return f


def gerak(f, naik=.8):
    """fase jalan, geser y, geser x."""
    return (f % 4) / 4 * TAU, (-(f % 2) * naik if f < 4 else (1.6 if f == 4 else -.6)), {4: -2., 5: .4}.get(f, 0.)


# ================================================================ kerangka bersama
def kaki4(c, f, o):
    """Hewan berkaki empat. o: F bulu, B perut, K kaki, y punggung, x (belakang, depan), r (belakang, depan), kaki tebal, lantai,
    kepala (x, y, rx, ry), moncong panjang; hiasan(c, kunci) dipanggil di 'badan', 'leher', 'kepala'."""
    ph, dy, dx = gerak(f)
    F, B, K = o["F"], o.get("B", o["F"]), o.get("K", o["F"])
    (xb, xd), y, (rb, rd), kr, lt = o["x"], o["y"] + dy, o["r"], o.get("kaki", 2.4), o["lantai"]
    hias = o.get("hiasan", lambda *_: None)
    ln = o.get("langkah", 3.)

    def kaki(x, fase, jauh, belakang):
        if f < 4: fx, up = x + ln * math.cos(ph + fase), max(0, -math.sin(ph + fase)) * ln * .8
        elif f == 4: fx, up = x + 1.6, 0
        else: fx, up = x + (ln * 1.8 if not belakang else -ln * 1.4), (ln if not belakang else 0) + jauh
        hy = y + (rb if belakang else rd) * .3
        fy = lt - up
        kx, ky = (x + fx) / 2 + (-1.4 if belakang else .8) * kr * .5, (hy + fy) / 2
        c.tube([(x, hy), (kx, ky)], [kr * 1.45, kr], F, dim=jauh)
        c.tube([(kx, ky), (fx, fy - .4), (fx + kr * .6, fy)], [kr * .95, kr * .72, kr * .8], K, dim=jauh, line=0 if not jauh else 1)
        if o.get("cakar"): c.px([(fx + kr * .9, fy + .4), (fx + kr * 1.5, fy + .4)], o["cakar"], 5 - jauh)
    kaki(xd + 1.5 + dx, math.pi, 1, False); kaki(xb + 1.5 + dx, 0, 1, True)
    if "ekor" in o: o["ekor"](c, xb - rb + dx, y, ph if f < 4 else (1.2 if f == 4 else -1.2), f)
    c.tube([(xb + dx, y + (rb - rd) * -.1), ((xb + xd) / 2 + dx, y - o.get("punuk", 0)), (xd + dx, y)], [rb, (rb + rd) / 2 * o.get("pinggang", .94), rd], F, top=4)
    c.tube([(xb + 1 + dx, y + rb * .72), (xd + dx, y + rd * .74)], [.9, 1.3], B, line=0)
    hias(c, "badan", xb + dx, xd + dx, y, f)
    kaki(xd - .5 + dx, 0, 0, False); kaki(xb - .6 + dx, math.pi, 0, True)
    hx, hy, rx, ry = o["kepala"]
    X, Y = hx + dx * 1.5, hy + dy + (2.4 if f == 4 else (.4 if f == 5 else 0))
    c.tube([(xd + 1 + dx, y - rd * .2), (X - rx * .4, Y + ry * .2)], [rd * .74, ry * .86], o.get("leher", F), top=4, line=1)
    hias(c, "leher", X, Y, y, f)
    e = o.get("telinga", 3.)
    if e: c.poly([(X - rx * .2, Y - ry * .5), (X + rx * .2, Y - ry - e * .8), (X + rx * .6, Y - ry * .5)], F, idx=2)
    m = o.get("moncong", 3.)
    buka = f == 5
    if buka and m:
        c.tube([(X + rx * .4, Y + ry * .75), (X + rx * .5 + m, Y + ry * 1.25)], [ry * .4, ry * .24], B, dim=1)
        c.poly([(X + rx * .4, Y + ry * .25), (X + rx * .7 + m, Y + ry * .3), (X + rx * .5 + m, Y + ry * 1.1), (X + rx * .4, Y + ry * .9)], "daging", idx=1, line=0)
        c.px([(X + rx * .5 + m * .8, Y + ry * .4), (X + rx * .5 + m * .4, Y + ry * .4), (X + rx * .5 + m * .6, Y + ry * 1.)], "white", 5)
    c.ell(X, Y, rx, ry, F, top=4)
    if m:
        t = .35 if buka else 0
        c.tube([(X + rx * .4, Y + ry * (.25 - t)), (X + rx * .55 + m, Y + ry * (.4 - t * 1.4))], [ry * .62, ry * o.get("hidung", .42)], o.get("M", F), line=0, top=4)
        c.px([(X + rx * .55 + m + ry * .25, Y + ry * (.2 - t * 1.4)), (X + rx * .55 + m + ry * .25 - 1, Y + ry * (.2 - t * 1.4))], "black", 1)
        if not buka: c.seg((X + rx * .7, Y + ry * .75), (X + rx * .4 + m, Y + ry * .75), F, 1)
    if e:
        c.poly([(X - rx * .85, Y - ry * .3), (X - rx * .6 - e * .15, Y - ry * .8 - e), (X + rx * .1, Y - ry * .7)], F, idx=4)
        c.seg((X - rx * .55, Y - ry * .7), (X - rx * .55 - e * .1, Y - ry * .8 - e * .5), o.get("dalam", "daging"), 3)
    mt = o.get("mata", ("gold", 4))
    ex, ey = X + rx * .42, Y - ry * .18
    c.px([(ex, ey), (ex + 1, ey)] if rx > 4 else [(ex, ey)], *mt); c.px([(ex - 1, ey - 1), (ex, ey - 1), (ex + 1, ey - 1)], F, 1)
    hias(c, "kepala", X, Y, y, f)


def burung(c, f, o):
    """Burung melayang; bagian bawah kosong supaya bayangannya terpisah."""
    F, S = o["F"], o.get("S", o["F"])
    ang = (-1.05, -.3, .5, -.2)[f] if f < 4 else (-1.25 if f == 4 else .75)
    k = o.get("besar", 1.)
    x, y = o["pusat"][0] + {4: -1.5, 5: 2}.get(f, 0), o["pusat"][1] + ((0, -.6, -1.2, -.4)[f % 4] if f < 4 else (1 if f == 4 else 0))

    def sayap(far):
        a = ang * (.85 if far else 1)
        s = (x + (2 if far else 0), y - 1.2 * k)
        e = (s[0] - 3.4 * k, s[1] + math.sin(a) * 6 * k)
        t = (e[0] - 7 * k, e[1] + math.sin(a * 1.15) * 6 * k)
        for q in range(6):
            u = q / 5
            bx, by = e[0] + (t[0] - e[0]) * u, e[1] + (t[1] - e[1]) * u
            c.tube([(bx, by), (bx - (2.8 - u) * k, by + (5 - u * 2.4) * k)], [1.6 * k, .6], o.get("ujung", S) if q > 3 else S, dim=far, line=0 if q else 1, top=4)
        c.tube([s, e, t], [2.2 * k, 1.8 * k, .8], F, dim=far, top=4, line=1)
    sayap(1)
    if "ekor" in o: o["ekor"](c, x - 5 * k, y + 1.4, f)
    else: c.poly([(x - 5 * k, y + .2), (x - 12 * k, y + 1.2), (x - 11.4 * k, y + 4), (x - 5 * k, y + 3)], S, idx=2)
    for q in (0, 2.4):
        d = (3, 4) if f == 5 else (-o.get("kaki", 2.2), o.get("kaki", 2.2) * .9)
        c.tube([(x - 1 + q, y + 2.6 * k), (x - 1 + q + d[0], y + 2.6 * k + d[1])], [.8, .55], o.get("K", "gold"), line=1)
    c.tube([(x - 5 * k, y + 1.4), (x, y + 1), (x + 4 * k, y)], [1.7 * k, 3.2 * k, 2.3 * k], F, top=4)
    c.tube([(x - 2 * k, y + 3 * k), (x + 3 * k, y + 2 * k)], [.9, 1.1], o.get("B", F), line=0)
    n = o.get("leher", 3.)
    hx, hy = x + (6 + n * .5) * k + (n * .4 if f == 5 else 0), y - (1 + n * .75) * k + (n * .55 if f == 5 else (-.6 if f == 4 else 0))
    c.tube([(x + 3.4 * k, y - .4), (x + (5.6 + n * .1) * k, y - n * .4 * k), (hx, hy)], [2.2 * k, 1.5 * k if n > 4 else 2.2 * k, 2.1 * k], o.get("L", F), top=5, line=1)
    b = o.get("paruh", 4.)
    c.poly([(hx + 1.2 * k, hy - 1.2 * k), (hx + 1.6 * k + b, hy + .2 + o.get("bengkok", 0)), (hx + 1.2 * k, hy + 1.4 * k)], o.get("P", "gold"), idx=3, line=1); c.px([(hx + 2 * k, hy - .4)], o.get("P", "gold"), 5)
    c.px([(hx + .6 * k, hy - .6)], *o.get("mata", ("black", 0)))
    if "jambul" in o: o["jambul"](c, hx, hy, f)
    sayap(0)
    if "hiasan" in o: o["hiasan"](c, x, y, f)


def ular(c, f, o):
    """Tubuh melata bergelombang dengan leher tegak."""
    S, B = o["S"], o.get("B", "gold")
    w, lt, r = o["w"], o["lantai"], o.get("r", 2.6)
    ph, n = (f % 4) / 4 * TAU, 28
    amp = (1.7 if f < 4 else 1.) * o.get("ayun", 1.)
    pts = [(2.5 + (w * .62) * t, lt - r + amp * math.sin(t * 9.5 - ph) * (1 - .3 * t)) for t in np.linspace(0, 1, n)]
    rad = [.6 + (r - .6) * min(1, q / n * 1.6) for q in range(n)]
    hx, hy = o["kepala"]
    if f < 4: hy += .7 * math.sin(ph)
    elif f == 4: hx, hy = hx - w * .17, hy - 1.2
    else: hx, hy = hx + 1, hy + (lt - hy) * .3
    akar = pts[-1]
    c.tube(pts, rad, S, top=4)
    for q in range(4, n, 3):
        x, y = pts[q]; c.px([(x, y - rad[q] + .6), (x + 1, y - rad[q] + 1)], B, 4)
        c.px([(x, y + rad[q] - .6)], B, 3)
    if "hias_badan" in o: o["hias_badan"](c, pts, rad, f)
    leher = [akar, (akar[0] + 2.6, lt - r * 2.2), (hx - 3.4, (lt - r + hy) / 2 + 1), (hx - 2, hy + 1.4)]
    c.tube(leher, [r, r * 1.02, r * .95, r * .85], S, top=4)
    c.tube([(a + r * .45, b + .5) for a, b in leher[1:]], r * .36, B, line=0, top=4)
    if "tudung" in o: o["tudung"](c, hx, hy, f)
    k = r / 2.6
    if f == 5:
        c.tube([(hx, hy + 1.4 * k), (hx + 3.8 * k, hy + 3.8 * k)], [1.7 * k, .8 * k], S, dim=1)
        c.poly([(hx + .4, hy - .4), (hx + 5 * k, hy - 1), (hx + 4 * k, hy + 3 * k), (hx + .4, hy + 2 * k)], "daging", idx=2, line=0)
        c.tube([(hx - 1, hy - 1), (hx + 4.6 * k, hy - 2.2 * k)], [2.4 * k, 1.2 * k], S, top=4, line=0)
        c.px([(hx + 4 * k, hy - .6), (hx + 4 * k, hy + .4), (hx + 3 * k, hy + 2.4 * k)], "white", 5)
        mt = (hx + 1, hy - 2 * k)
    else:
        c.tube([(hx - .6, hy), (hx + 3.6 * k, hy + .8 * k)], [2.7 * k, 1.6 * k], S, top=4)
        c.seg((hx + 1, hy + 1.8 * k), (hx + 4.4 * k, hy + 1.6 * k), S, 1)
        if f in (1, 3): c.px([(hx + 5.4 * k, hy + 1), (hx + 6.4 * k, hy), (hx + 6.4 * k, hy + 2)], "cloth_r", 4, glow=True)
        mt = (hx + 1, hy - .8 * k)
    c.px([mt], *o.get("mata", ("gold", 5))); c.px([(mt[0] - 1, mt[1] - 1), (mt[0], mt[1] - 1)], S, 1)
    if "hias_kepala" in o: o["hias_kepala"](c, hx, hy, f)


def hantu(c, f, o):
    """Arwah berjubah melayang: tudung atau kepala, dua lengan panjang, ujung kain memudar."""
    F, T = o["F"], o.get("T", o["F"])
    p = (f % 4) / 4 * TAU
    x, y = o["pusat"][0] + {4: -1.6, 5: 2.4}.get(f, 0), o["pusat"][1] + (math.sin(p) * .8 if f < 4 else (-1.4 if f == 4 else .6))
    L, w = o.get("panjang", 17.), o.get("lebar", 5.)
    def lengan(far):
        s = (x + (1.5 if far else -1.5), y + 3)
        if f == 4: h = (x + (7 if far else 3), y - 6 - far)
        elif f == 5: h = (x + 10 + far, y + 1 + far * 3)
        else: h = (x + (6.4 if far else 3.4) + math.sin(p + far) * .8, y + 7.4 + math.cos(p + far * 2) * .7)
        c.tube([s, ((s[0] + h[0]) / 2 + (1 if f != 4 else 2), (s[1] + h[1]) / 2 + 1), h], [1.9, 1.7, o.get("lengan", 2.6)], F, dim=far, top=4)
        c.ell(h[0] + .8, h[1] + .5, 1.3, 1.2, o.get("tangan", "skin"), dim=far, line=0)
    lengan(1)
    if "belakang" in o: o["belakang"](c, x, y, f)
    kx = [x + math.sin(p + q * .9) * q * .55 - q * (.35 if f != 5 else .9) for q in range(5)]
    c.tube([(kx[q], y + 2 + L * q / 4) for q in range(5)], [w * .72, w, w * 1.06, w * .72, .5], F, top=4)
    for q in (-1, 1): c.tube([(kx[2] + q * w * .5, y + 2 + L * .5), (kx[3] + q * w * (.7 + .2 * math.sin(p + q)), y + 2 + L * .82)], [w * .46, .4], F, line=0, dim=1 if q > 0 else 0)
    c.seg((x, y + 5), (kx[3], y + L * .72), T, 3); c.seg((x + 1, y + 5), (kx[3] + 1, y + L * .7), T, 4)
    if "badan" in o: o["badan"](c, x, y, f)
    lengan(0)
    o["kepala"](c, x + .6, y - 3, f)


def gempal(c, f, o):
    """Makhluk tegak besar berlengan panjang. o: F, T aksen, pusat dada, r dada (rx, ry), lantai, kaki, lengan (r), tangan (r), kepala fn, hiasan fn."""
    F, T = o["F"], o.get("T", o["F"])
    ph = f / 4 * TAU
    dy = -(f % 2) if f < 4 else (1 if f == 4 else 2)
    dx = {4: -2, 5: 2}.get(f, 0)
    sw = math.cos(ph) if f < 4 else 0
    x, y, lt = o["pusat"][0] + dx, o["pusat"][1] + dy, o["lantai"]
    rx, ry = o["r"]
    kr, lr, tr = o.get("kaki", 3.4), o.get("lengan", 3.), o.get("tangan", 4.)
    for far, s, p in ((1, .45, -1), (0, -.45, 1)):
        fx = o["pusat"][0] + s * rx - sw * p * 2.4 + (-3 * p if f == 5 else 0)
        up = max(0, -math.sin(ph) * p) * 2 if f < 4 else 0
        c.tube([(x + s * rx * .9, y + ry * .6), (fx, lt - kr - up)], [kr * 1.15, kr], F, dim=far)
        c.tube([(fx - 1, lt - 1.4 - up), (fx + kr * .9, lt - 1.2 - up)], [kr * .8, kr * .62], o.get("K", F), dim=far, line=1)

    def lengan(far):
        s = 1 if far else -1
        a = (x + s * rx * (.72 if not far else .55), y - ry * .35)
        if f < 4: h = (a[0] + s * 2.4 + sw * s * 2.4, lt - o.get("gantung", 9) + dy)
        elif f == 4: h = (a[0] + s * 1., y - ry - 5.4)
        else: h = (x + rx + 3.4 + far * 2, lt - 5 - far * 2)
        e = ((a[0] + h[0]) / 2 + s * 2.6 * (f != 5), (a[1] + h[1]) / 2)
        c.tube([a, e], [lr * 1.2, lr], F, dim=far); c.tube([e, h], [lr, lr * 1.1], F, dim=far, line=1)
        c.ell(h[0], h[1], tr, tr * .94, o.get("H", F), dim=far)
        if "genggam" in o: o["genggam"](c, h, far, f)
    lengan(1)
    if "belakang" in o: o["belakang"](c, x, y, f)
    c.ell(x, y, rx, ry, F, top=4)
    if "badan" in o: o["badan"](c, x, y, f)
    o["kepala"](c, x + o.get("maju", 3) + dx * .4, y - ry * .86 + (1.4 if f == 5 else 0), f)
    lengan(0)
    if f == 5 and o.get("debu", True): c.px([(x + rx + 9, lt), (x + rx + 6, lt - 3), (x + rx - 2, lt), (x + rx + 10, lt - 4)], "dirt", 4)


def tanduk(c, pts, r=1.4, ramp="bone", dim=0): c.tube(pts, [r] + [r * .75] * (len(pts) - 2) + [.4], ramp, line=1, dim=dim)


# ================================================================ gunung
@satwa(36, 30)
def kambing_besi(c, f):
    def h(c, k, X, Y, y, f):
        if k == "badan":
            for q in range(5): c.ell(X + q * 3.2, Y_(y) - 4.4 + (q % 2), 2.3, 1.9, "besi", line=1, top=5)
        elif k == "leher": tanduk(c, [(X - 1, Y - 2.6), (X - 3, Y - 7), (X - 7, Y - 6.4), (X - 7.4, Y - 2.6), (X - 4.6, Y - 1.6)], 1.7, "karatan", 1)
        elif k == "kepala":
            tanduk(c, [(X, Y - 2.4), (X - 2, Y - 6.4), (X - 6, Y - 5.4), (X - 6, Y - 1.2), (X - 3, Y + .4), (X - 1.6, Y - .8)], 2.1, "besi")
            c.tube([(X + 1.4, Y + 3), (X + .6, Y + 6.4)], [1.1, .4], "besi", line=1)
    Y_ = lambda y: y
    kaki4(c, f, dict(F="abu2", B="bone", K="black", x=(11, 21), y=15.4, r=(5, 5.6), kaki=2., lantai=27.6, kepala=(28, 11.4, 3.4, 3.2), moncong=2.6, telinga=0, hiasan=h, mata=("lava", 4),
                     ekor=lambda c, x, y, p, f: c.tube([(x + 1, y - 2), (x - 1.6, y + 1)], [1.4, .6], "abu2")))


@satwa(36, 28)
def kodok_batu(c, f):
    ph, dy, dx = gerak(f, 1.4)
    if f == 5: dy = -3
    S, y, sq = "stone", 17 + dy, 1.4 if f == 4 else 0
    for far, x in ((1, 24), (0, 21)):
        c.tube([(x + dx, y + 3), (x + 3 + dx, y + 6), (x + 2.4 + dx, 25 - (3 if f == 5 else 0))], [2.6, 2, 1.6], S, dim=far); c.tube([(x + 1.6 + dx, 25.4 - (3 if f == 5 else 0)), (x + 5.4 + dx, 25.6 - (3 if f == 5 else 0))], [1.2, .7], "lumut", dim=far)
    c.ell(16 + dx, y + sq, 11.6, 8.6 - sq * .6, S, top=4)
    for x, yy, r in ((8, -5, 2.2), (12, -7.4, 2.6), (17, -8, 2.2), (10, -1, 1.6), (15, -3, 1.8)):
        c.ell(x + dx, y + yy + sq, r, r * .8, S, line=1, top=5)
    for q in range(7): c.px([(7 + q * 1.6 + dx, y - 5.6 - 2.4 * math.sin(q / 6 * 3) + sq), (7 + q * 1.6 + dx, y - 4.6 - 2.4 * math.sin(q / 6 * 3) + sq)], "lumut", 4 - q % 2)
    c.ell(24 + dx, y - 3 + sq, 6.6, 5.4, S, top=4)
    c.ell(24 + dx, y + 2.4 + sq, 6 + (1.4 if f in (1, 3) else 0), 3.6, "pasir2", line=1)       # kantong suara
    c.seg((19 + dx, y + sq), (30 + dx, y - 1 + sq), S, 0)
    if f == 5: c.poly([(24 + dx, y - 1), (31 + dx, y - 3), (30 + dx, y + 2.6), (24 + dx, y + 2)], "daging", idx=2); c.tube([(27 + dx, y), (33.6, y + 1.6)], [1.2, 1.5], "daging", top=5)
    c.ell(24 + dx, y - 7.6 + sq, 2.6, 2.5, S, line=1); c.px([(24 + dx, y - 8 + sq), (25 + dx, y - 8 + sq)], "lava", 5); c.px([(24 + dx, y - 7 + sq), (25 + dx, y - 7 + sq)], "black", 0)
    for far in (0,):
        c.tube([(10 + dx, y + 3), (5 + dx - (3 if f == 5 else 0), y + 4.6), (11 + dx - (6 if f == 5 else 0), 24.6)], [4.4, 3.4, 1.8], S, top=4); c.tube([(9 + dx - (6 if f == 5 else 0), 25.6), (14.6 + dx - (6 if f == 5 else 0), 25.8)], [1.4, .8], "lumut")


@satwa(40, 32)
def burung_landasan(c, f):
    def hias(c, x, y, f):      # landasan besi digenggam
        d = (4, 3) if f == 5 else (0, 0)
        c.poly([(x - 4 + d[0], y + 6 + d[1]), (x + 6 + d[0], y + 6 + d[1]), (x + 3 + d[0], y + 8.6 + d[1]), (x + 4 + d[0], y + 11 + d[1]), (x - 2 + d[0], y + 11 + d[1]), (x - 1 + d[0], y + 8.6 + d[1])], "besi", top=5)
    burung(c, f, dict(F="obsidian", S="besi", ujung="black", L="daging", B="karatan", pusat=(18, 13), besar=1.15, leher=3.4, paruh=4, bengkok=1.6, K="karatan", mata=("gold", 5),
                      jambul=lambda c, x, y, f: [c.ell(x - 3, y + 2.6, 2.4, 1.8, "kertas", line=1)], hiasan=hias))


@satwa(44, 44)
def golem_karat(c, f):
    def kepala(c, x, y, f):
        c.poly([(x - 5, y - 6), (x + 4, y - 7), (x + 5.6, y - 1), (x + 4, y + 3.4), (x - 4, y + 3.4)], "besi", idx=np.where(c.X < x - 1, 4, 3)); c.seg((x - 4, y - 1.6), (x + 5, y - 1.6), "black", 0)
        c.px([(x + 2, y - 1.6), (x + 3, y - 1.6), (x - 1, y - 1.6)], "bolt", 5); c.tube([(x - 1, y - 6.6), (x - 2, y - 10)], [1, .7], "karatan")
        for q in range(4): c.px([(x - 3 + q * 2, y + 2.4)], "karatan", 2)
    def badan(c, x, y, f):
        c.poly([(x - 9, y - 3), (x + 9, y - 4), (x + 8, y + 2), (x - 8, y + 3)], "besi", top=5, line=1)
        for q in (-7, -3, 3, 7): c.px([(x + q, y - 2 - (q > 0))], "karatan", 5)
        r = np.hypot(c.X - x - 1, c.Y - y - 6); c.paint((r < 3.6), "karatan", 1, line=1); a = f * .5
        for q in range(3): c.seg((x + 1, y + 6), (x + 1 + math.cos(a + q * TAU / 3) * 3.2, y + 6 + math.sin(a + q * TAU / 3) * 3.2), "gold", 4)
        for q, yy in ((-6, 5), (6, 6), (-9, -6), (5, -8)): c.px([(x + q, y + yy), (x + q + 1, y + yy), (x + q, y + yy + 1)], "karatan", 1)
    gempal(c, f, dict(F="karatan", H="besi", K="besi", pusat=(20, 20), r=(11, 9.4), lantai=42, kaki=3.8, lengan=3, tangan=5, kepala=kepala, badan=badan, gantung=8))


@satwa(48, 32)
def trenggiling(c, f):
    def h(c, k, X, Y, y, f):
        if k == "badan":
            for b in range(3):
                for q in range(11 - b):
                    t = q / 10
                    x, yy = X - 6 + (Y - X + 11) * t + b, y - 7.6 * math.sin(.35 + t * 2.4) + b * 3.6 + 1.6
                    c.ell(x, yy, 2.7, 2.3, "karatan" if (q + b) % 4 == 0 else "besi", line=1, top=5)
        elif k == "kepala":
            for q in range(3): c.ell(X - 2.4 + q * 1.8, Y - 2.6 + q * .7, 1.9, 1.5, "besi", line=1, top=5)
    def ekor(c, x, y, p, f):
        pts = [(x + 5, y), (x - 1, y + 4), (x - 5.6, y + 6.4 + math.sin(p) * .8)]
        c.tube(pts, [5, 3.4, 1], "besi", top=5)
        for q in range(4): c.ell(x + 3 - q * 2.4, y + 1.4 + q * 1.4, 2, 1.7, "karatan" if q % 2 else "besi", line=1)
    kaki4(c, f, dict(F="lumpur", B="kertas", K="lumpur", x=(15, 30), y=18, r=(7.4, 7), kaki=2.8, lantai=29.4, langkah=2.4, kepala=(38.6, 18.4, 3.6, 3.2), moncong=5, hidung=.3, telinga=0, hiasan=h, ekor=ekor, cakar="bone", mata=("lava", 5)))


# ================================================================ salju
@satwa(36, 28)
def rubah_beku(c, f):
    def surai(c, P, bx, dy, X, Y, f):
        for x, y, h in ((17.5, 9, 5), (19.5, 11.5, 5), (20.4, 7, 6), (22.4, 5.6, 5.4)):
            c.poly([P(x + bx + 1.4, y + dy + 1.6), P(x + bx - h * .7, y + dy - h * .6), P(x + bx + 1.6, y + dy - 1.6)], "komet", idx=4, line=1)
    M.quad(c, f, 1.0, dict(off=(4, 3), fur="salju2", belly="white", sock="komet", eye=("komet", 2), ear=1.7, slim=.78, tails=2, inear="blue", spikes=surai, mane="salju2"))


@satwa(36, 28)
def serigala_bulan(c, f):
    def bulan(c, P, bx, dy, X, Y, f):
        x, y = P(14 + bx, 9.6 + dy)
        m = (np.hypot(c.X - x, c.Y - y) < 3.4) & (np.hypot(c.X - x - 1.8, c.Y - y + .8) > 2.7); c.paint(m, "gold", 5, line=1)
        for q in ((18, 8.6, 5), (20.4, 6.4, 6)): c.poly([P(q[0] + bx + 1, q[1] + dy + 2), P(q[0] + bx - q[2] * .7, q[1] + dy - q[2] * .6), P(q[0] + bx + 1.8, q[1] + dy - 1)], "malam2", idx=3, line=1)
    M.quad(c, f, 1.14, dict(off=(0, 1.6), fur="malam2", belly="bulan2", sock="black", eye=("gold", 5), ear=1.3, spikes=bulan, inear="bulan2", mane="malam2"))


@satwa(44, 44)
def kera_salju(c, f):
    def kepala(c, x, y, f):
        for s in (-1, 1): tanduk(c, [(x + s * 3 - 1, y - 4), (x + s * 6 - 1, y - 6), (x + s * 6.4 - 1, y - 10)], 1.6, "ice")
        c.ell(x, y - 1, 6.4, 5.8, "salju2", top=5)
        c.ell(x + 2, y + .8, 4.2, 4, "bulan2", line=1)
        c.px([(x + 1, y - 1), (x + 4, y - 1)], "cloth_r", 4); c.seg((x, y - 2), (x + 5, y - 2), "bulan2", 1)
        if f in (4, 5): c.poly([(x, y + 1.4), (x + 5, y + 1.4), (x + 4, y + 4.4), (x + 1, y + 4.4)], "daging", idx=1); c.px([(x + 1, y + 2), (x + 4, y + 2)], "white", 5)
        else: c.seg((x + 1, y + 3), (x + 4, y + 3), "bulan2", 1)
    def badan(c, x, y, f):
        c.ell(x + 2, y + 2.6, 6, 6, "bulan2", line=0, top=4)
        for q in range(9): xx = x - 10 + q * 2.4; c.poly([(xx, y - 5 + abs(q - 4) * .8), (xx - 1, y + 1.4 + abs(q - 4) * .8), (xx + 2.4, y - 4 + abs(q - 4) * .8)], "salju2", idx=4 + q % 2, line=1)
    def salju(c, h, far, f):
        if f == 4 and not far: c.ell(h[0] + 3, h[1] - 3, 6, 5.6, "snow", top=5)
    gempal(c, f, dict(F="salju2", H="bulan2", K="bulan2", pusat=(20, 23), r=(10.6, 9.6), lantai=42, kaki=3.6, lengan=3.8, tangan=3.8, kepala=kepala, badan=badan, genggam=salju, gantung=5))


@satwa(28, 38)
def gadis_salju(c, f):
    def kepala(c, x, y, f):
        c.tube([(x - 1, y - 2), (x - 3.4, y + 6), (x - 5, y + 15)], [4.4, 3.2, .8], "malam2", top=4)
        c.ell(x + 1, y, 3.6, 4, "snow", line=1); c.poly([(x - 3, y + 1), (x - 3, y - 3), (x + 1, y - 5), (x + 4.6, y - 2.4), (x + 2, y - 1.6), (x - 1, y + 1)], "malam2", top=4, line=1)
        c.px([(x + 1, y + .6), (x + 3, y + .6)], "black", 1); c.px([(x + 2, y + 2.6)], "cloth_r", 3)      # mata terpejam, bibir biru
        for s in (-2.4, 0, 2.4): c.poly([(x + s - .8, y - 4), (x + s, y - 8 - (s == 0) * 1.4), (x + s + .9, y - 4)], "ice", idx=5, line=1)
    hantu(c, f, dict(F="salju2", T="komet", pusat=(13, 13), panjang=18, lebar=4.8, tangan="snow", kepala=kepala, badan=lambda c, x, y, f: c.tube([(x - 3, y + 5), (x + 4, y + 5)], 1.1, "blue", line=0)))


@satwa(48, 48)
def rusa_kristal(c, f):
    def h(c, k, X, Y, y, f):
        if k == "badan":
            for q in range(4): c.poly([(X + q * 4, y - 5), (X + q * 4 - 2, y - 9 - q % 2 * 2), (X + q * 4 + 2.6, y - 5)], "crystal", idx=4, line=1)
            for q in range(5): c.px([(X + q * 3.4, y - 1 + q % 2 * 2)], "white", 5)
        elif k in ("leher", "kepala"):
            d = 1 if k == "leher" else 0; X -= d * 1.6
            batang = [(X - 1, Y - 3), (X - 4, Y - 9), (X - 3, Y - 16)]
            c.tube(batang, [1.5, 1.2, .5], "crystal", dim=d, top=5)
            for a, b in (((X - 3, Y - 7), (X + 3, Y - 12)), ((X - 4, Y - 9), (X - 9, Y - 12)), ((X - 3.4, Y - 12), (X + 1, Y - 17))): c.tube([a, b], [1.1, .4], "crystal", dim=d, top=5)
    kaki4(c, f, dict(F="bulan2", B="snow", K="malam2", x=(14, 28), y=27, r=(6, 6.4), kaki=1.9, lantai=45.6, langkah=4, kepala=(37, 17.4, 3.5, 3.2), moncong=3.6, telinga=2, hiasan=h, leher="snow", mata=("komet", 5),
                     ekor=lambda c, x, y, p, f: c.tube([(x + 2, y - 3), (x - 1.6, y - 5), (x - 2, y)], [2, 1.8, .6], "snow")))


# ================================================================ bintang
@satwa(36, 26)
def kumbang_bintang(c, f):
    ph, dy, dx = gerak(f, .6)
    y = 14 + dy
    for far in (1, 0):
        for q in range(3):
            s = math.sin(ph + q * 2.1 + far * 3) if f < 4 else 0; x = 9 + q * 6 + dx
            c.tube([(x, y + 2), (x - 2 + q * 2 + s, y + 4 - far), (x - 3 + q * 2.6 + s * 1.5, 24 - far - max(0, s))], [1.3, 1.1, .6], "black", dim=-1 - (1 - far), line=1)
    c.tube([(24 + dx, y + 1), (28 + dx, y + 2)], [4.2, 3.4], "obsidian", top=5)
    tanduk(c, [(29 + dx, y), (32 + dx, y - 3), (31.4 + dx - (f == 4) * 2, y - 9)], 1.7, "gold"); c.tube([(31.6 + dx, y - 3), (34.4 + dx, y - 5)], [1, .4], "gold", line=0)
    c.px([(29 + dx, y + 1), (30 + dx, y + 1)], "bolt", 5)
    a = 2.4 if f == 5 else 0
    if a: c.tube([(20, y - 4), (10, y - 3), (4, y - 7)], [2, 3, 1], "wind", glow=True)
    c.ell(15 + dx, y - 1 - a, 11, 8.2, "malam2", top=4)
    m = np.abs(c.X - 17 - dx - (c.Y - y) * .12) < .6; c.paint(m & (c.r == M.NAMES.index("malam2")), "malam2", 1, line=0)
    bint = [(8, -3), (12, -6), (16, -4), (20, -6), (22, -1), (13, 0), (7, 1)]
    for (ax, ay), (bx, by) in zip(bint, bint[1:]): c.seg((ax + dx, y + ay - a), (bx + dx, y + by - a), "malam2", 4)
    for q, (ax, ay) in enumerate(bint): c.px([(ax + dx, y + ay - a)] + ([(ax + dx + 1, y + ay - a), (ax + dx, y + ay - a - 1), (ax + dx, y + ay - a + 1), (ax + dx - 1, y + ay - a)] if q in (1, 4) else []), "gold", 5)


@satwa(38, 28)
def kucing_malam(c, f):
    def h(c, k, X, Y, y, f):
        if k == "badan":
            for q, (a, b) in enumerate(((0, -3), (3, 0), (6, -4), (9, -1), (12, -3), (4, -5), (14, 1))): c.px([(X + a, y + b)] + ([(X + a + 1, y + b)] if q % 3 == 0 else []), "gold" if q % 2 else "white", 5)
        elif k == "kepala":
            for s in (-1, 1): c.px([(X - 3.4 + s, Y - 7.4), (X - 3.4 + s * .5, Y - 6.6)], "bolt", 4)
            c.seg((X - 1, Y + 2.4), (X - 3.4, Y + 4.4), "bulan2", 4)
    def ekor(c, x, y, p, f): c.tube([(x + 1, y - 1), (x - 3, y - 3), (x - 4, y - 8 + math.sin(p)), (x - 1.4, y - 11 + math.sin(p))], [1.6, 1.4, 1.3, 1.6], "malam2", top=4); c.px([(x - 1.4, y - 12 + math.sin(p)), (x - 1, y - 11 + math.sin(p))], "bolt", 5)
    kaki4(c, f, dict(F="malam2", B="bulan2", K="malam2", x=(12, 23), y=15.6, r=(4, 4.6), kaki=1.8, lantai=25.6, langkah=4, pinggang=.82, kepala=(30, 11.4, 3.7, 3.4), moncong=1.4, telinga=3.4, hiasan=h, ekor=ekor, mata=("bolt", 5), cakar="bolt"))


def ekor_komet(c, x, y, f):
    for q, r in enumerate(("komet", "bulan2", "white")):
        c.tube([(x + 1, y), (x - 6, y + 1 + math.sin(f + q) * .8 + (q - 1) * 1.6), (x - 13 + q * 2, y + 3 + (q - 1) * 3 + math.sin(f * 1.6 + q))], [2 - q * .4, 1.6 - q * .3, .4], r, line=0, glow=q == 2)


@satwa(40, 38)
def bangau_komet(c, f):
    burung(c, f, dict(F="white", S="bulan2", ujung="malam2", L="white", pusat=(18, 19), besar=1.05, leher=10, paruh=6.4, P="gold", K="black", kaki=6, ekor=ekor_komet, mata=("cloth_r", 3),
                      jambul=lambda c, x, y, f: [c.ell(x - .6, y - 2, 1.8, 1.1, "komet", line=0), c.px([(x - 1, y - 3), (x, y - 3), (x - 4, y - 1), (x - 5, y)], "komet", 5)]))


@satwa(40, 48)
def patung_rasi(c, f):
    def kepala(c, x, y, f):
        c.poly([(x - 5, y + 3), (x - 5.6, y - 4), (x, y - 9), (x + 5, y - 5), (x + 4.6, y + 3)], "bulan2", idx=np.where(c.X < x, 4, 3)); c.poly([(x - 2, y - 2), (x + 5, y - 2), (x + 4, y + 3), (x - 1, y + 3)], "malam2", idx=1, line=0)
        c.px([(x + 1, y), (x + 3, y)], "bolt", 5)
        for q in range(5):
            a = -math.pi * (.15 + q * .175); c.px([(x + math.cos(a) * 10, y - 3 + math.sin(a) * 9), (x + math.cos(a) * 10 + 1, y - 3 + math.sin(a) * 9)], "gold", 5, glow=True)
            if q: b = -math.pi * (.15 + (q - 1) * .175); c.seg((x + math.cos(a) * 10, y - 3 + math.sin(a) * 9), (x + math.cos(b) * 10, y - 3 + math.sin(b) * 9), "bolt", 3, glow=True)
    def badan(c, x, y, f):
        c.poly([(x - 7, y - 5), (x + 7, y - 6), (x + 5, y + 8), (x - 5, y + 8)], "malam2", idx=2, line=1)
        t = [(-4, -3), (0, -1), (4, -4), (2, 2), (-3, 4), (3, 6)]
        for (a, b), (d, e) in zip(t, t[1:]): c.seg((x + a, y + b), (x + d, y + e), "malam2", 4)
        for a, b in t: c.px([(x + a, y + b)], "gold", 5)
        c.poly([(x - 8, y + 7), (x + 8, y + 7), (x + 9.6, y + 17), (x, y + 19), (x - 9.6, y + 17)], "bulan2", top=4)
        for q in (-4, 0, 4): c.seg((x + q, y + 9), (x + q * 1.2, y + 16), "bulan2", 2)
    gempal(c, f, dict(F="bulan2", H="malam2", K="malam2", pusat=(18, 23), r=(9, 9), lantai=46, kaki=3, lengan=2.8, tangan=3.6, kepala=kepala, badan=badan, maju=1.6, gantung=13))


@satwa(52, 44)
def qilin_muda(c, f):
    qilin(c, f, "giok2", "gold", "bolt")


def qilin(c, f, sisik, surai, tan):
    def h(c, k, X, Y, y, f):
        if k == "badan":
            for b in range(3):
                for q in range(8 - b): c.ell(X - 3 + q * 2.8 + b * 1.4, y - 4 + b * 3, 1.7, 1.5, sisik, line=1, top=5)
            for q in range(7): c.poly([(X - 4 + q * 3.6, y - 5.4), (X - 7.4 + q * 3.6, y - 9.6 - q % 2), (X - 1 + q * 3.6, y - 6)], surai, idx=4, line=1)
        elif k == "leher":
            for q in range(5): c.tube([(X - 2 - q * 1.6, Y - 2 + q * 2.4), (X - 7 - q * 1.2, Y - 3 + q * 2.8 + math.sin(f + q))], [2, .5], surai, line=1)
        elif k == "kepala":
            tanduk(c, [(X, Y - 3), (X - 2, Y - 8), (X - .6, Y - 13)], 1.5, tan); tanduk(c, [(X - 1.4, Y - 7), (X - 6, Y - 10)], 1., tan)
            c.tube([(X + 5, Y + 1.6), (X + 8, Y + 3.4), (X + 7, Y + 6)], [.6, .5, .4], surai, line=0); c.tube([(X + 1, Y + 3), (X, Y + 6.4)], [1.2, .4], surai, line=1)
    def ekor(c, x, y, p, f):
        for q in range(3): c.tube([(x + 2, y - 2), (x - 3, y - 6 + q * 2), (x - 6, y - 10 + q * 5 + math.sin(p + q))], [1.6, 2, .5], surai, line=1)
    kaki4(c, f, dict(F=sisik, B="kertas", K="obsidian", x=(17, 31), y=23, r=(6.4, 7), kaki=2.3, lantai=41.6, langkah=4.2, kepala=(40.4, 14.4, 4.4, 4), moncong=3.8, telinga=2.4, hiasan=h, ekor=ekor, mata=(tan, 5)))
    p = f % 4
    for q in range(4): c.px([(14 + q * 8 + p, 40 - (p + q) % 3), (14 + q * 8 + p, 39 - (p + q) % 3)], "bara2" if tan == "gold" else tan, 5 - q % 2, glow=True)


# ================================================================ pasir
@satwa(36, 32)
def kobra_gurun(c, f):
    def tudung(c, x, y, f):
        b = 1.25 if f in (4, 5) else 1.
        c.poly([(x - 2, y - 4), (x + 1, y + 1), (x + 1, y + 8), (x - 2, y + 12), (x - 5.4 * b, y + 8), (x - 6.4 * b, y + 2)], "pasir2", top=4); c.poly([(x - 1.6, y - 1), (x - 1, y + 6), (x - 2, y + 9), (x - 4 * b, y + 6), (x - 4.4 * b, y + 2)], "merah2", idx=3, line=0)
        c.ell(x - 2.4 * b, y + 3.4, 1.5, 1.8, "gold", line=0); c.px([(x - 2.4 * b, y + 3.4)], "black", 0)
    ular(c, f, dict(S="pasir2", B="merah2", w=36, lantai=30, r=2.9, kepala=(26, 7.6), tudung=tudung, mata=("lava", 5)))


@satwa(48, 42)
def unta_tulang(c, f):
    def h(c, k, X, Y, y, f):
        if k == "badan":
            for x in (X + 2, Y - 3): c.ell(x, y - 6.6, 4.6, 5.4, "debu", line=1)
            for q in range(6): c.seg((X + 1 + q * 2.6, y - 2), (X + 2.4 + q * 2.6, y + 4.6), "bone", 5); c.seg((X + 2 + q * 2.6, y - 2), (X + 3.4 + q * 2.6, y + 4.6), "bone", 1)
            c.poly([(X - 3, y - 9), (X + 6, y - 9), (X + 7, y - 3), (X - 4, y - 3)], "merah2", top=4); c.seg((X - 4, y - 4), (X + 7, y - 4), "gold", 4)
        elif k == "kepala": c.px([(X + 1, Y), (X + 2, Y), (X + 1, Y - 1), (X + 2, Y - 1)], "black", 0); c.px([(X + 1, Y)], "qi", 5); c.tube([(X - 5, Y + 7), (X - 5, Y + 9.4)], [1.4, 1.8], "gold", line=1)
    kaki4(c, f, dict(F="bone", B="debu", K="bone", x=(14, 27), y=21, r=(5.6, 6), kaki=1.7, lantai=39.6, langkah=3.6, kepala=(38, 10.6, 3.4, 3), moncong=4, telinga=1.4, hiasan=h, mata=("qi", 4),
                     ekor=lambda c, x, y, p, f: c.tube([(x + 1, y - 2), (x - 2, y + 2), (x - 1.6 + math.sin(p), y + 7)], [1, .7, .9], "bone")))


def kadal(c, f, F, B, punggung, nyala, w=40, h=24):
    ph, dy, dx = gerak(f, .5)
    y, lt = h - 9 + dy * .6, h - 2.2
    u = [(14 + dx, y), (8, y + 1.6), (3.6, y + 3 + math.sin(ph) * 1.4), (1.4, y + .4 + math.sin(ph) * 2)]
    def kaki(x, fase, far):
        s = math.cos(ph + fase) if f < 4 else (0 if f == 4 else (1.4 if x > 18 else -1.4))
        c.tube([(x + dx, y + 1.6), (x + dx + s * 2 - 1, y + 3 + (1 - far)), (x + dx + s * 3 + .6, lt - far)], [2, 1.5, 1.], F, dim=far); c.px([(x + dx + s * 3 + 2, lt - far), (x + dx + s * 3 + 3, lt - far)], nyala, 4)
    kaki(24, math.pi, 1); kaki(12, 0, 1)
    c.tube(u, [4, 3, 1.8, .5], F, top=4)
    c.tube([(12 + dx, y), (19 + dx, y - .6), (26 + dx, y - .4)], [4, 5, 4], F, top=4); c.tube([(12 + dx, y + 3.4), (26 + dx, y + 3.2)], .9, B, line=0)
    punggung(c, dx, y, f)
    kaki(22.6, 0, 0); kaki(10.6, math.pi, 0)
    X, Y = 31 + dx * 1.3, y - 1.6 + (1.6 if f == 4 else 0)
    if f == 5:
        c.tube([(X, Y + 2), (X + 5.4, Y + 4)], [1.9, 1], B, dim=1); c.poly([(X, Y), (X + 6, Y - .6), (X + 5, Y + 3.4), (X, Y + 2.4)], nyala, idx=4, line=0)
        c.tube([(X - 2, Y - .4), (X + 5.6, Y - 1.8)], [3.2, 1.5], F, top=4); c.px([(X + 4, Y), (X + 2, Y)], "white", 5)
    else: c.tube([(X - 2, Y), (X + 4.4, Y + 1)], [3.4, 2], F, top=4); c.seg((X + 1, Y + 2.2), (X + 6, Y + 2), F, 1)
    c.px([(X + 1, Y - 1.4), (X + 2, Y - 1.4)], nyala, 5); c.px([(X, Y - 2.4), (X + 1, Y - 2.4), (X + 2, Y - 2.4)], F, 1)


@satwa(40, 24)
def kadal_kaca(c, f):
    def p(c, dx, y, f):
        for q in range(7):
            x, h = 9 + q * 3 + dx, 4 + 3 * math.sin(q / 6 * math.pi)
            c.poly([(x - 1.6, y - 3), (x - 1.4, y - 3 - h), (x + 1.8, y - 3)], "kacahijau", idx=np.where(c.X < x, 5, 3), line=1)
    kadal(c, f, "pasir2", "kertas", p, "bara2")


@satwa(36, 42)
def jin_debu(c, f):
    p = (f % 4) / 4 * TAU
    x, y = 17 + {4: -2, 5: 2}.get(f, 0), 14
    for q in range(9):      # pusaran pasir di bawah pinggang
        t = q / 8; w = 8.4 * (1 - t) ** .8 + 1.2
        c.tube([(x - w + math.sin(p + q) * 1.4, y + 7 + q * 2.6), (x + w + math.sin(p + q) * 1.4, y + 6.4 + q * 2.6)], 1.7, "debu" if q % 2 else "pasir2", line=1, top=5)
    for far, s in ((1, 1), (0, -1)):
        a = (x + s * 6, y + 1); h = (x + s * 9 + math.sin(p) * s, y + 8) if f < 4 else ((x + s * 9, y - 9) if f == 4 else (x + 13 + far * 2, y + 2 - far * 5))
        c.tube([a, ((a[0] + h[0]) / 2 + s * 1.6, (a[1] + h[1]) / 2 + 1), h], [3, 2.4, 1.8], "debu", dim=far); c.ell(h[0], h[1], 2.4, 2.3, "debu", dim=far); c.tube([(h[0] - 1.6, h[1] - 2 * (1 if f != 4 else -1)), (h[0] + 1.6, h[1] - 2 * (1 if f != 4 else -1))], .8, "gold", line=0)
    c.poly([(x - 8, y - 1), (x + 8, y - 1), (x + 5, y + 9), (x - 5, y + 9)], "debu", top=5); c.seg((x, y + 1), (x, y + 6), "debu", 2); c.seg((x - 5, y + 3), (x - 1, y + 4), "debu", 2); c.seg((x + 1, y + 4), (x + 5, y + 3), "debu", 2)
    c.ell(x + 1, y - 5, 4.6, 5, "debu", top=5); c.poly([(x - 5, y - 6), (x - 3, y - 11), (x + 3, y - 11.6), (x + 6.4, y - 7), (x + 5, y - 5.6), (x - 3, y - 6)], "merah2", top=5); c.ell(x + 2, y - 9, 1.4, 1.4, "qi", line=1)
    c.px([(x + 1, y - 4), (x + 4, y - 4)], "bara2", 5); c.tube([(x + 2, y - .6), (x + 2.6, y + 3)], [1.7, .5], "obsidian", line=1)


@satwa(56, 42)
def kura_kubur(c, f):
    ph, dy, dx = gerak(f, .5)
    y = 27 + dy
    def kaki(x, fase, far):
        s = math.cos(ph + fase) if f < 4 else 0
        c.tube([(x + dx, y + 2), (x + dx + s * 2, 37)], [4, 3.6], "lumut", dim=far); c.px([(x + dx + s * 2 + q, 39.6) for q in (-1, 1, 3)], "bone", 4 - far)
    kaki(37, math.pi, 1); kaki(17, 0, 1)
    c.tube([(8 + dx, y + 4), (3 + dx, y + 6)], [2, .6], "lumut")
    X, Y = 48 + dx * 1.4 + (0 if f != 4 else -4), y - 2 + (1 if f == 4 else 0)
    c.tube([(38 + dx, y + 1), (X - 2, Y + .6)], [4.4, 3.6], "lumut")
    c.ell(X, Y, 4.8, 4.2, "lumut", top=4); c.poly([(X + 2, Y - 1), (X + 7, Y + 1.4), (X + 3, Y + (4.6 if f == 5 else 3))], "bone", idx=3); c.px([(X + 1, Y - 1.4), (X + 2, Y - 1.4)], "qi", 5); c.tube([(X - 1, Y + 3.4), (X - 2, Y + 9)], [1.6, .4], "kertas", line=1)
    c.ell(25 + dx, y - 1, 18.6, 8.4, "debu", top=4); c.seg((7 + dx, y + 2), (43 + dx, y + 2), "debu", 1)
    # makam bertingkat di punggung
    for q, (w, h) in enumerate(((14, 6), (10, 6), (6, 6))):
        yb = y - 4 - q * 6
        c.poly([(25 - w + dx, yb), (25 - w + 2 + dx, yb - h), (25 + w - 2 + dx, yb - h), (25 + w + dx, yb)], "pasir2", idx=np.where(c.X < 25 + dx - w * .3, 4, np.where(c.X < 25 + dx + w * .4, 3, 2)))
        c.seg((25 - w + 2 + dx, yb - h), (25 + w - 2 + dx, yb - h), "pasir2", 5); c.seg((25 - w + 1 + dx, yb - 3), (25 + w - 1 + dx, yb - 3), "pasir2", 2)
    c.poly([(23 + dx, y - 4), (23 + dx, y - 9), (27 + dx, y - 9), (27 + dx, y - 4)], "black", idx=0, line=0); c.px([(24 + dx, y - 7), (26 + dx, y - 7)], "qi", 5 if f in (4, 5) else 3)
    c.tube([(25 + dx, y - 22), (25 + dx, y - 25)], [1.6, .6], "gold", line=1)
    kaki(33, 0, 0); kaki(13, math.pi, 0)


# ================================================================ padang
@satwa(28, 22)
def belalang_lumbung(c, f):
    ph, dy, dx = gerak(f, 1.6)
    if f == 5: dy = -4
    y = 11 + dy
    c.tube([(13 + dx, y - 1), (6 + dx, y - 5 - (3 if f in (1, 3, 5) else 0)), (1.6 + dx, y - 4 - (4 if f in (1, 3, 5) else 0))], [1.4, 2.4, .6], "wind", dim=1, glow=False)
    for q in range(2): c.tube([(16 + q * 3 + dx, y + 2), (18 + q * 3 + dx, 19.6 + (dy if f == 5 else 0))], [.9, .5], "daun2", line=1)
    c.tube([(3.4 + dx, y + 2.4), (10 + dx, y + 1.4), (17 + dx, y)], [1.6, 3, 3], "daun2", top=5)
    for q in range(4): c.seg((6 + q * 2.6 + dx, y), (5.6 + q * 2.6 + dx, y + 3.4), "daun2", 2)
    c.tube([(17 + dx, y - 2), (8 + dx, y - 1.6), (2 + dx, y + .4)], [1.6, 1.6, .4], "rimba2", top=5, line=1)
    k = (-2, 3) if f == 5 else (0, 0)
    c.tube([(13 + dx, y + 1), (7 + dx + k[0], y - 5 + k[1]), (4 + dx + k[0] * 2, 19.4 + (dy * .3 if f == 5 else 0))], [2, 1.5, .5], "daun2", top=5, line=2)
    X = 21.4 + dx
    c.ell(X, y - 1, 3, 3.6, "daun2", top=5); c.ell(X + 1, y - 2.4, 1.4, 1.6, "merah2", line=1); c.px([(X + 1, y - 3)], "white", 5); c.tube([(X + 1, y - 4), (X + 4, y - 8 + math.sin(ph))], [.5, .4], "daun2", line=0); c.px([(X + 2, y + 1.4), (X + 3, y + 1)], "rimba2", 5)


@satwa(42, 32)
def celeng_istana(c, f):
    def h(c, k, X, Y, y, f):
        if k == "badan":
            c.poly([(X - 4, y - 7), (Y + 2, y - 8), (Y + 3, y - 1), (X - 3, y + 1)], "merah2", top=4)
            c.seg((X - 3, y), (Y + 3, y - 1), "gold", 4); c.seg((X - 4, y - 6), (Y + 2, y - 7), "gold", 3)
            for q in range(4): c.px([(X + q * 4, y - 3), (X + q * 4 + 1, y - 3), (X + q * 4, y - 4)], "gold", 5)
            for q in range(6): c.poly([(X + 2 + q * 2.6, y - 6), (X + q * 2.6, y - 10.4 - (q > 2) * 1.4), (X + 4 + q * 2.6, y - 6.4)], "black", idx=3 + q % 2, line=1)
        elif k == "kepala":
            for s in (0, 1.6): tanduk(c, [(X + 3 - s, Y + 3.4), (X + 6.6 - s, Y + 3), (X + 7 - s, Y - 2)], 1.2, "bone")
            c.poly([(X - 2, Y - 3.4), (X + 2, Y - 4), (X + 3, Y - 1.6), (X - 1, Y - 1)], "gold", idx=4, line=1); c.px([(X + 1, Y - 2.6)], "merah2", 4)
    kaki4(c, f, dict(F="lumpur", B="debu", K="black", x=(13, 25), y=17, r=(6.6, 7.6), kaki=2.2, lantai=29.6, langkah=2.6, kepala=(32.4, 18, 4.4, 4.2), moncong=3.4, hidung=.55, M="daging", telinga=2.6, hiasan=h, mata=("lava", 5),
                     ekor=lambda c, x, y, p, f: c.tube([(x + 1, y - 2), (x - 1.6, y - 3), (x - 1.4, y)], [.8, .7, .8], "lumpur")))


@satwa(28, 36)
def hantu_utang(c, f):
    def kepala(c, x, y, f):
        c.poly([(x - 5, y - 5), (x + 5, y - 6), (x + 6, y + 4), (x - 4, y + 5)], "kertas", idx=np.where(c.X < x - 1, 4, 3)); c.seg((x - 4, y - 4), (x + 4, y - 5), "merah2", 3)
        for q in range(3): c.px([(x - 3 + q * 3, y - 2.6), (x - 3 + q * 3, y - 1.6)], "tinta", 1)
        c.px([(x, y), (x + 3, y)], "bolt", 3); c.px([(x, y - 1), (x + 3, y - 1)], "tinta", 0); c.seg((x, y + 3), (x + 4, y + (3 if f < 4 else 2.4)), "tinta", 1)
        c.ell(x + 4, y + 3, 1.6, 1.6, "merah2", line=0)
    def badan(c, x, y, f):
        for q in range(4):
            s = -1 if q % 2 else 1; a = math.sin(f * 1.6 + q)
            c.poly([(x + s * 2, y + 5 + q * 3), (x + s * 8, y + 5 + q * 3 + a), (x + s * 8.6, y + 9 + q * 3 + a), (x + s * 2.6, y + 8.4 + q * 3)], "kertas", idx=4 - q % 2); c.seg((x + s * 3.4, y + 6.6 + q * 3), (x + s * 7, y + 6.6 + q * 3 + a), "tinta", 2)
        c.tube([(x - 4, y + 6), (x + 4, y + 9)], .7, "gold", line=0)
    hantu(c, f, dict(F="tinta", T="merah2", pusat=(12.6, 12), panjang=17, lebar=4.6, tangan="kertas", kepala=kepala, badan=badan))


@satwa(48, 42)
def singa_gerbang(c, f):
    singa_batu(c, f, "singa", "gold", ("lava", 5))


def singa_batu(c, f, F, bola, mata):
    def h(c, k, X, Y, y, f):
        if k == "badan":
            for q in range(3): r = np.hypot(c.X - X - 2 - q * 5, c.Y - y + 1); c.paint((r < 2.6) & (r > 1.5), F, 5, line=0)
        elif k == "leher":
            for q in range(9):
                a = 1.2 + q * .52; c.ell(X - 1.6 + math.cos(a) * 6.4, Y + .6 + math.sin(a) * 6.2, 2.8, 2.7, F, line=1, top=5); c.px([(X - 1.6 + math.cos(a) * 6.4, Y + .6 + math.sin(a) * 6.2)], F, 1)
        elif k == "kepala":
            c.tube([(X + 1, Y - 2.6), (X + 4.6, Y - 2)], [1.4, 1], F, line=1, top=5)
            if f != 5: c.px([(X + 3, Y + 3), (X + 5, Y + 3), (X + 7, Y + 2.6)], "white", 5)
    def ekor(c, x, y, p, f):
        for q in range(3): c.tube([(x + 2, y - 1), (x - 1 - q, y - 5 - q * 2), (x + 1 - q * 1.6, y - 9 - q)], [2.2, 2, .8], F, line=1)
    kaki4(c, f, dict(F=F, B=F, K=F, x=(14, 27), y=23, r=(6.4, 7.4), kaki=3.2, lantai=39, langkah=3, kepala=(35, 14, 6, 5.4), moncong=2.4, hidung=.6, telinga=1.6, hiasan=h, ekor=ekor, cakar=F, mata=mata))
    x = 36 + (4 if f == 5 else 0) + {4: -2}.get(f, 0)
    c.ell(x, 36.6, 3.8, 3.8, bola, top=5); c.seg((x - 2, 36), (x + 2, 38), bola, 2); c.seg((x + 2, 35), (x - 2, 39), bola, 2)


@satwa(56, 40)
def naga_tinta_kecil(c, f):
    naga_kecil(c, f, "tinta", "kertas", "ungu2", ("bolt", 5))


def naga_kecil(c, f, S, B, surai, mata):
    def bdn(c, pts, rad, f):
        for q in range(3, len(pts), 2): x, y = pts[q]; c.poly([(x - 1.4, y - rad[q] + 1), (x - 2.6, y - rad[q] - 3.4), (x + 1.6, y - rad[q] + 1)], surai, idx=4, line=1)
        for q in (10, 22): x, y = pts[q]; c.tube([(x, y + 1), (x + 2, y + 3.4), (x + 4.4, y + 3)], [1.6, 1.2, .7], S, line=1); c.px([(x + 5, y + 3.4), (x + 5, y + 2.4)], "bone", 5)
    def kpl(c, x, y, f):
        for q in range(4): c.tube([(x - 2.4, y + q * 1.6 - 1), (x - 7.4 - q * .4, y - 3 + q * 3 + math.sin(f * 1.5 + q))], [1.6, .4], surai, line=1)
        for s in (0, 1.8): tanduk(c, [(x - 1 + s, y - 2.6), (x - 3.4 + s, y - 6), (x - 2.4 + s, y - 9.6)], 1.2, "bone", int(s == 0))
        c.tube([(x + 5, y + 1), (x + 9, y - 1 + math.sin(f)), (x + 9.4, y + 3)], [.6, .5, .4], surai, line=0)
        c.poly([(x + 1, y + 3), (x - 1, y + 7), (x + 3, y + 3.4)], surai, idx=4, line=1)
    ular(c, f, dict(S=S, B=B, w=56, lantai=36, r=3.8, ayun=2.2, kepala=(43, 12), hias_badan=bdn, hias_kepala=kpl, mata=mata))
    if S == "tinta":
        for q in range(6): c.px([(4 + q * 7, 37 - (q + f) % 3), (5 + q * 7, 37 - (q + f) % 3)], "tinta", 2, glow=True)


# ================================================================ awan
@satwa(36, 30)
def domba_awan(c, f):
    def h(c, k, X, Y, y, f):
        if k == "badan":
            for q, (a, b, r) in enumerate(((-3, 1, 3.6), (1, -4, 4), (6, -5, 4.4), (11, -4, 4), (13, 0, 3.4), (3, 2, 4), (8, 2, 4.2), (6, -1, 4.6))): c.ell(X + a, y + b + math.sin(f * 1.5 + q) * .4, r, r * .86, "white", line=1, top=5)
        elif k == "kepala": tanduk(c, [(X - .4, Y - 2.4), (X - 3.6, Y - 4), (X - 4.6, Y), (X - 2, Y + 1.6)], 1.7, "rimba2"); c.ell(X - 1, Y - 3.6, 2.8, 1.9, "white", line=1)
    kaki4(c, f, dict(F="kabut2", B="white", K="obsidian", x=(12, 21), y=15.6, r=(5, 5), kaki=1.6, lantai=27.6, kepala=(28, 13, 3.2, 3), moncong=2.4, telinga=0, hiasan=h, mata=("komet", 3)))
    for q in range(4): c.ell(8 + q * 6.4 + math.sin(f + q), 27.6, 2.6, 1.2, "white", line=0, glow=True, dim=q % 2)


@satwa(40, 34)
def layang_liar(c, f):
    x, y = 23 + {4: -2, 5: 3}.get(f, 0), 14 + (math.sin(f / 4 * TAU) * 1.4 if f < 4 else 0)
    k = {4: -.5, 5: .35}.get(f, math.sin(f / 4 * TAU) * .12)
    R = lambda a, b: (x + a * math.cos(k) - b * math.sin(k), y + a * math.sin(k) + b * math.cos(k))
    for q in range(3):      # ekor pita
        p = [R(-9 + q, (q - 1) * 3)] + [(x - 12 - j * 3.4, y + (q - 1) * 4 + 3 * j * .5 + math.sin(f * 1.6 + j * 1.3 + q) * 2) for j in range(1, 4)]
        c.tube(p, [1, 1.2, 1, .4], ("gold", "merah2", "white")[q], line=1)
    c.poly([R(13, 0), R(-1, -12), R(-9, -2), R(-9, 2), R(-1, 12)], "merah2", idx=np.where(c.Y < y, 4, 3)); c.poly([R(9, 0), R(-1, -7), R(-5, 0), R(-1, 7)], "kertas", idx=np.where(c.Y < y, 5, 4), line=1)
    c.seg(R(12, 0), R(-9, 0), "wood", 2); c.seg(R(-1, -11), R(-1, 11), "wood", 2)
    for b in (-3, 3): c.ell(*R(3, b), 1.8, 1.8, "black", line=0, dim=0); c.px([R(3.4, b)], "gold", 5)
    c.seg(R(7, -2), R(7, 2), "merah2", 1)
    if f in (4, 5): c.poly([R(5, -2.4), R(10, 0), R(5, 2.4)], "merah2", idx=1, line=0); c.px([R(6, -1), R(6, 1)], "white", 5)


@satwa(38, 28)
def kepiting_kabut(c, f):
    p, dy = f / 4 * TAU, (0, -.8, 0, -.8, 1, -.5)[f]
    dx = {4: -1.5, 5: 1.5}.get(f, 0)
    K = "kabut2"
    for n, x0 in enumerate((8, 12, 18, 23)):
        for jauh in (1, 0):
            s = math.sin(p + n * 1.6 + jauh * 2) if f < 4 else 0; b = -1 if x0 < 15 else 1
            c.tube([(x0 + dx, 17 + dy), (x0 + dx + b * 4 + s, 16 + dy - jauh * 2), (x0 + dx + b * 5.4 + s * 1.6, 25.6 - jauh * 1.6 - max(0, s) * 1.4)], [1.6, 1.3, .5], K, dim=jauh, line=1)
    def capit(X, Y, buka, far):
        c.ell(X, Y, 4.2 - far, 3.4 - far * .6, K, dim=far, top=5); c.tube([(X + 1, Y - 1.6), (X + 4.4, Y - 2.4 - buka), (X + 6, Y - buka * .4)], [1.8, 1.3, .5], K, dim=far, line=1); c.tube([(X + 1, Y + 2), (X + 4, Y + 2.8 + buka * .3), (X + 5.4, Y + 1.4)], [1.4, 1, .4], K, dim=far + 1, line=1)
    c.tube([(23 + dx, 16 + dy), (27 + dx, 14 + dy)], [1.6, 1.4], K, dim=1); capit(28 + dx, 12 + dy - (4 if f == 4 else 0), 2 if f < 5 else 0, 1)
    c.ell(15.4 + dx, 14 + dy, 11, 7.6, K, top=4); c.ell(15.4 + dx, 18.4 + dy, 8.4, 2.4, "bone", dim=1, line=1)
    for q in range(3):      # rumah kerang berulir berkabut
        r = np.hypot(c.X - 13 - dx - q, c.Y - 9 - dy + q); c.paint((r < 7 - q * 2.3), ("teal", "kabut2", "teal")[q], np.where(c.X + c.Y < 20 + dx + dy, 4, 3), line=1)
    c.tube([(9 + dx, 3 + dy), (7 + dx + math.sin(p), 0)], [1.6, .6], "white", glow=True)
    for ex in (21.5, 24.5): c.tube([(ex + dx, 12 + dy), (ex + dx + .8, 7.6 + dy)], .8, K, line=1); c.ell(ex + dx + 1, 6.8 + dy, 1.5, 1.5, "black", line=1); c.px([(ex + dx + .6, 6 + dy)], "komet", 5)
    c.tube([(20 + dx, 18 + dy), (25, 19)], [1.8, 1.8], K, line=1); capit(27.6 + dx, 18.6 + dy, .3 if f == 5 else 1.6, 0)


@satwa(30, 38)
def arwah_kabut(c, f):
    def kepala(c, x, y, f):
        c.poly([(x - 9, y + 1.4), (x, y - 7), (x + 9, y + 1.4), (x, y + 3)], "jerami2", top=4); c.seg((x - 8, y + 1.6), (x + 8, y + 1.6), "jerami2", 1)
        for q in (-4, -1, 3): c.seg((x + q * .3, y - 5.4), (x + q * 1.4, y + .6), "jerami2", 2)
        c.poly([(x - 3, y + 2.4), (x + 5, y + 2.4), (x + 3.4, y + 6), (x - 2, y + 6)], "black", idx=0, line=0); c.px([(x + 1, y + 4), (x + 3, y + 4)], "komet", 5)
    def lentera(c, x, y, f):
        X, Y = x + (9 if f < 5 else 11), y + (2 if f != 4 else -9) + math.sin(f * 1.6)
        c.tube([(x + 5, y + 4), (X, Y - 3)], .6, "wood", line=0); c.ell(X, Y + 1, 2.7, 3.4, "komet", line=1, top=5); c.px([(X, Y + 1), (X, Y)], "white", 5)
    hantu(c, f, dict(F="kabut2", T="komet", pusat=(13, 13), panjang=19, lebar=5.4, tangan="kabut2", kepala=kepala, badan=lentera))
    for y in range(26, 38):
        for x in range(30):
            if c.r[y, x] >= 0 and (x + y * 2) % 4 < (y - 26) * .45: c.r[y, x] = -1


RAMP["jerami2"] = _r("3c2a34 6a4c40 9c7a50 c8a868 e8d298 fcf2cc")


@satwa(48, 46)
def bangau_embun(c, f):
    def ekor(c, x, y, f):
        for q in range(4): c.tube([(x + 1, y), (x - 5, y + q * 1.6), (x - 11 + q, y + 5 + q * 2.4 + math.sin(f * 1.5 + q))], [2, 1.7, .4], "komet" if q % 2 else "giok2", line=1, top=5)
    def hias(c, x, y, f):
        for q in range(6): e = (f * .25 + q / 6) % 1; c.px([(x - 14 + q * 6, y + 10 + e * 9), (x - 14 + q * 6, y + 11 + e * 9)], "komet", 5 - int(e * 2), glow=True)
    burung(c, f, dict(F="white", S="white", ujung="giok2", L="white", pusat=(21, 21), besar=1.35, leher=10.4, paruh=7.4, P="giok2", K="obsidian", kaki=7, ekor=ekor, mata=("merah2", 3), hiasan=hias,
                      jambul=lambda c, x, y, f: [c.ell(x - 1, y - 2.8, 2.3, 1.4, "merah2", line=0)] + [c.tube([(x - 2, y - 2), (x - 7, y - 4 - q * 2)], [1, .4], "giok2", line=1) for q in range(3)]))


# ================================================================ rimba
@satwa(46, 32)
def harimau_akar(c, f):
    def h(c, k, X, Y, y, f):
        if k == "badan":
            for q in range(6): c.tube([(X - 2 + q * 3.4, y - 6), (X - 3 + q * 3.4, y - 1 + q % 2)], [1, .5], "black", line=0)
            for q in range(4): c.tube([(X + 1 + q * 4, y - 6), (X - 1 + q * 4, y - 9), (X + 1 + q * 4, y - 11 - q % 2)], [1.1, .8, .4], "bark", line=1); c.px([(X + 1 + q * 4, y - 12 - q % 2), (X + 2 + q * 4, y - 11 - q % 2)], "daun2", 5)
        elif k == "kepala":
            for q in range(3): c.seg((X - 2 + q * 1.6, Y - 3.6), (X - 2 + q * 1.6, Y - 1.8), "black", 1)
            c.seg((X - 3.4, Y), (X - 1.6, Y + 1), "black", 1); c.ell(X - 2.6, Y + 2.8, 2, 1.7, "bone", line=0)
    def ekor(c, x, y, p, f):
        pts = [(x + 2, y - 1), (x - 3, y), (x - 6, y - 5 + math.sin(p)), (x - 4, y - 9 + math.sin(p))]
        c.tube(pts, [1.8, 1.6, 1.5, 1], "rimba2", top=4)
        for a in pts[1:]: c.px([a, (a[0] + 1, a[1])], "black", 1)
    kaki4(c, f, dict(F="rimba2", B="bone", K="bark", x=(14, 28), y=17, r=(5.6, 6.4), kaki=2.6, lantai=29.4, langkah=4.6, kepala=(36, 13.4, 4.9, 4.5), moncong=2, hidung=.5, M="bone", telinga=2, hiasan=h, ekor=ekor, mata=("daun2", 5), cakar="bone"))


@satwa(38, 36)
def kera_lolong(c, f):
    def kepala(c, x, y, f):
        c.ell(x, y, 4.8, 4.6, "hutan2", top=5)
        c.ell(x + 1.6, y + .8, 3.4, 3.2, "daging", line=1)
        for q in range(5): c.poly([(x - 4 + q * 1.8, y - 3), (x - 5 + q * 2, y - 7.4 - (q % 2)), (x - 2 + q * 1.8, y - 3.4)], "daun2", idx=4, line=1)
        c.px([(x + 1, y), (x + 3, y)], "gold", 5)
        if f in (4, 5): c.ell(x + 2.4, y + 3, 2, 2.2, "black", line=0); c.ell(x + 1, y + 7.4, 3.4, 2.8, "merah2", line=1)
        else: c.seg((x + 1, y + 2.6), (x + 4, y + 2.6), "daging", 1)
    def belakang(c, x, y, f):
        p = f / 4 * TAU
        c.tube([(x - 5, y + 6), (x - 11, y + 5), (x - 13, y - 3 + math.sin(p)), (x - 9, y - 6 + math.sin(p)), (x - 8, y - 3)], [1.5, 1.3, 1.2, 1, .7], "hutan2")
    gempal(c, f, dict(F="hutan2", H="daging", K="daging", pusat=(17, 20), r=(6.6, 7), lantai=34, kaki=2.2, lengan=1.9, tangan=2.2, kepala=kepala, belakang=belakang, gantung=5, debu=False, badan=lambda c, x, y, f: c.ell(x + 2, y + 1.4, 3.6, 4.6, "jerami2", line=0, top=4)))


@satwa(48, 26)
def kelabang(c, f):
    p, S = f / 4 * TAU, "kelabang"
    n = 11
    hx, hy = {4: (33, 8), 5: (42, 15)}.get(f, (39, 11 + math.sin(p) * .6))
    pts = [(3 + q * 3.2, 19 + math.sin(q * .9 - p) * 1.6) for q in range(n - 1)] + [((hx + 28) / 2 + 1, (hy + 18) / 2)]
    for far in (1, 0):
        for q, (x, y) in enumerate(pts):
            s = math.sin(p * 1 + q * 1.1 + far * 2.6) * 1.8
            c.tube([(x, y), (x + s * .5 - .6, y + 2.4 - far * 5.6 if far else y + 2.4), (x + s, 24.6 if not far else y - 6)], [.9, .8, .4], "gold" if not far else "rimba2", dim=far, line=1)
        if far:
            for q, (x, y) in enumerate(pts): c.ell(x, y, 2.8, 2.9 + (q > 2) * .5, S, line=1, top=5); c.px([(x - .6, y - 1.8), (x + .4, y - 1.8)], "gold", 4); c.seg((x + 1.8, y - 2), (x + 1.8, y + 2), S, 1)
    for q in (0, 1.4): c.tube([(3, 19), (.8, 17 - q * 3)], [.8, .4], S, line=0)
    c.ell(hx, hy, 4, 3.6, "merah2", top=5); c.px([(hx + 1, hy - 1.4), (hx + 2, hy - 1.4)], "daun2", 5)
    for q in (0, 1): c.tube([(hx + 1, hy - 3), (hx + 4 + q, hy - 7 + math.sin(p + q)), (min(47, hx + 8 + q), hy - 6 + q * 2)], [.7, .6, .4], S, line=0)
    b = 2.4 if f == 4 else (0 if f == 5 else 1)
    for s in (-1, 1): tanduk(c, [(hx + 2.6, hy + 1.6 + s * .6), (hx + 5.6, hy + 2 + s * (1.4 + b)), (hx + 7, hy + 2 + s * b * .4)], 1.1, "bone")


@satwa(42, 44)
def bunga_rahang(c, f):
    p = f / 4 * TAU
    sw = math.sin(p) * 1.4 if f < 4 else {4: -5, 5: 6}[f]
    x, y = 21 + sw, 17 + {4: -1, 5: 7}.get(f, 0)
    for q in range(6):      # akar kaki
        s = -1 if q % 2 else 1; k = math.sin(p + q * 1.7) if f < 4 else 0
        c.tube([(20 + s, 34), (20 + s * (6 + q), 35 - q * .4 + k), (20 + s * (9 + q * 1.4), 42 - max(0, k) * 1.6)], [2.4, 1.7, .6], "bark", dim=int(q < 2), line=1)
    c.tube([(20, 36), (16 + sw * .3, 28), (x - 3, y + 6)], [4, 3, 3.2], "daun2", top=4)
    for q in range(4): c.px([(18 + sw * .3 * (1 - q * .2) + (-3 if q % 2 else 1), 33 - q * 2.6)], "bone", 5)
    for s in (-1, 1): c.poly([(17 + s * 2, 32), (17 + s * 10, 27 + math.sin(p + s)), (17 + s * 15, 31 + math.sin(p + s)), (17 + s * 9, 33.6)], "daun2", idx=4 if s < 0 else 2); c.seg((17 + s * 3, 32), (17 + s * 13, 30.6 + math.sin(p + s)), "daun2", 5 if s < 0 else 1)
    b = {4: 1.25, 5: .5}.get(f, .8 + .1 * math.sin(p))
    for q in range(7): a = -2.6 + q * .87 + .4; c.poly([(x + math.cos(a - .4) * 5, y + math.sin(a - .4) * 5), (x + math.cos(a) * 13, y + math.sin(a) * 11.4), (x + math.cos(a + .4) * 5, y + math.sin(a + .4) * 5)], "ungu2", idx=4 if math.sin(a) < .2 and math.cos(a) < .6 else 3)
    c.ell(x - 1, y, 7.4, 7, "merah2", top=5)
    c.poly([(x - 2, y - 1), (x + 9, y - 7 * b), (x + 11, y - 3 * b), (x + 2, y + 1)], "merah2", idx=4); c.poly([(x - 2, y + 1), (x + 9, y + 7 * b), (x + 11, y + 3 * b), (x + 2, y)], "merah2", idx=2)
    c.poly([(x, y), (x + 9.6, y - 4 * b), (x + 9.6, y + 4 * b)], "black", idx=0, line=0)
    for q in range(4): c.px([(x + 3 + q * 2, y - (1.2 + q * .9) * b), (x + 3 + q * 2, y - (.4 + q * .9) * b), (x + 3 + q * 2, y + (1.2 + q * .9) * b), (x + 3 + q * 2, y + (.4 + q * .9) * b)], "bone", 5)
    c.tube([(x + 2, y), (x + 8 + (6 if f == 5 else 0), y + math.sin(p) * 1.6)], [1.3, .7], "daging", line=0)
    for a, d in ((-4, -4), (-1, -5.4), (-5, 0)): c.px([(x + a, y + d), (x + a + 1, y + d)], "gold", 5)


@satwa(64, 50)
def gajah_purba(c, f):
    ph, dy, dx = gerak(f, .8)
    F, y = "hutan2", 24 + dy
    def kaki(x, fase, far):
        s = math.cos(ph + fase) if f < 4 else (0 if f == 4 else (1.6 if x > 30 else -1)); up = max(0, -math.sin(ph + fase)) * 2 if f < 4 else (3 if f == 5 and x > 30 else 0)
        c.tube([(x + dx, y + 4), (x + dx + s * 2, 42 - up)], [6, 4.6], F, dim=far); c.tube([(x - 1 + dx + s * 2, 45.4 - up), (x + 2.4 + dx + s * 2, 45.6 - up)], 3.6, F, dim=far, line=0); c.px([(x + dx + s * 2 + q, 47.4 - up) for q in (0, 2, 4)], "bone", 4 - far)
    kaki(40, math.pi, 1); kaki(19, 0, 1)
    c.tube([(9 + dx, y - 3), (5 + dx, y + 5 + math.sin(ph))], [1.3, .9], F)
    c.tube([(18 + dx, y - 1), (28 + dx, y - 3), (38 + dx, y - 2)], [12, 13.4, 12.6], F, top=4)
    for q, (a, b, r) in enumerate(((12, -10, 4), (18, -14, 5), (25, -16, 5.4), (32, -15, 5), (39, -12, 4), (22, -11, 4.4), (30, -11, 4.6))): c.ell(a + dx, y + b, r, r * .72, "daun2", line=1, top=5)      # hutan kecil di punggung
    for a, h in ((20, 5), (29, 7)): c.tube([(a + dx, y - 17), (a + dx + 1, y - 18 - h * .5)], 1, "bark", line=1); c.ell(a + dx + 1, y - 18 - h * .6, 3.4, 2.5, "daun2", line=1, top=5)
    kaki(36, 0, 0); kaki(15, math.pi, 0)
    X, Y = 47 + dx * 1.3, y - 3 + (3 if f == 4 else 0)
    c.ell(X, Y, 9, 8.8, F, top=4)
    b = {4: [(X + 6, Y + 3), (X + 9, Y + 10), (X + 5, Y + 15), (X + 2, Y + 12)], 5: [(X + 6, Y + 1), (X + 11, Y - 3), (X + 10, Y - 10), (X + 14, Y - 13)]}.get(f, [(X + 6, Y + 3), (X + 9.6, Y + 9), (X + 9 + math.sin(ph) * 1.4, Y + 16), (X + 12 + math.sin(ph) * 2, Y + 19)])
    tanduk(c, [(X + 4, Y + 6), (X + 10, Y + 10), (X + 15, Y + 6 - (f == 5) * 3)], 2.3, "bone", 1)
    c.tube(b, [4, 3, 2.2, 1.6], F, top=4)
    for q in range(3): t = (q + 1) / 4; a, e = b[0], b[1]; c.seg((a[0] + (e[0] - a[0]) * t - 2, a[1] + (e[1] - a[1]) * t), (a[0] + (e[0] - a[0]) * t + 2, a[1] + (e[1] - a[1]) * t), F, 2)
    tanduk(c, [(X + 2, Y + 6), (X + 7, Y + 12), (X + 13, Y + 10 - (f == 5) * 4)], 2.6, "bone")
    c.poly([(X - 4, Y - 5), (X - 11, Y - 5 + math.sin(ph)), (X - 12, Y + 5 + math.sin(ph)), (X - 6, Y + 9), (X - 2, Y + 3)], F, idx=np.where(c.X < X - 8, 4, 3)); c.seg((X - 9, Y - 2), (X - 7, Y + 5), "daging", 2)
    c.px([(X + 3, Y - 1), (X + 4, Y - 1)], "daun2", 5); c.px([(X + 2, Y - 2), (X + 3, Y - 2), (X + 4, Y - 2)], F, 1)
    for q in range(3): c.seg((X - 1 + q * 2.4, Y - 7), (X + q * 2.4, Y - 4.6), "jerami2", 5)


# ================================================================ api
@satwa(42, 26)
def salamander(c, f):
    def p(c, dx, y, f):
        for q in range(6):
            x = 10 + q * 3.2 + dx; c.ell(x, y - 3.6 + (q % 2), 1.7, 1.2, "bara2", line=1, top=5)
        for q in range(4): M.flame(c, 10 + q * 5 + dx, y - 3, 2.4, 7 + (q % 2) * 2, (f % 4) / 4 + q * .3, ramp="bara2", seed=q, bands=(.05, .3, .6), cell=3)
    kadal(c, f, "obsidian", "bara2", p, "bara2", 42, 26)


@satwa(38, 32)
def gagak_api(c, f):
    def ekor(c, x, y, f):
        for q in range(3): c.tube([(x + 2, y), (x - 5, y + (q - 1) * 2 + 1), (x - 9, y + (q - 1) * 4 + 1 + math.sin(f * 1.6 + q))], [1.7, 1.4, .4], "bara2" if q == 1 else "black", line=1, top=5)
    burung(c, f, dict(F="black", S="black", ujung="bara2", B="bara2", L="black", pusat=(18, 14), besar=1.06, leher=3, paruh=5, bengkok=.6, P="obsidian", K="bara2", ekor=ekor, mata=("lava", 5),
                      hiasan=lambda c, x, y, f: [c.px([(x - 8 + q * 5, y + 5 + (q + f) % 3 * 2)], "bara2", 5 - q % 2, glow=True) for q in range(4)]))
    c.i[(c.r == M.NAMES.index("black")) & (c.i > 1)] += 0


@satwa(28, 38)
def penari_abu(c, f):
    def kepala(c, x, y, f):
        M.flame(c, x - .4, y - 1, 4.4, 9, (f % 4) / 4, ramp="bara2", seed=3, bands=(.05, .3, .5, .7), lean=-3, cell=3.2)
        c.poly([(x - 2.6, y - 3), (x + 3.6, y - 3), (x + 3.4, y + 2), (x + .8, y + 4.4), (x - 2, y + 2)], "abu2", idx=np.where(c.X < x, 5, 4)); c.px([(x, y), (x + 2, y)], "lava", 3); c.px([(x, y - 1), (x + 2, y - 1)], "black", 0); c.seg((x, y + 2), (x + 2, y + 2), "lava", 2)
    def selendang(c, x, y, f):
        p = (f % 4) / 4 * TAU
        c.tube([(x - 9, y - 2 + math.sin(p) * 2), (x - 7, y + 5), (x, y + 7), (x + 7, y + 4), (x + 10, y - 3 - math.sin(p) * 2)], [.6, 1.3, 1.5, 1.3, .6], "bara2", line=1, top=5)
    hantu(c, f, dict(F="abu2", T="bara2", pusat=(13, 14), panjang=18, lebar=5.2, tangan="bara2", kepala=kepala, badan=selendang))
    for q in range(5): e = ((f % 4) / 4 + q / 5) % 1; c.px([(4 + q * 5, 34 - e * 14)], "bara2", 5 - int(e * 2), glow=True)


@satwa(44, 46)
def tungku_hidup(c, f):
    def kepala(c, x, y, f):
        M.flame(c, x - 1, y - 3, 4, 9, (f % 4) / 4, ramp="bara2", seed=2, bands=(.05, .3, .5, .7), cell=3.2)
        c.poly([(x - 7, y + 1), (x - 5, y - 4), (x + 4, y - 4), (x + 6, y + 1)], "obsidian", top=5); c.seg((x - 6, y), (x + 5, y), "gold", 4)
    def badan(c, x, y, f):
        c.seg((x - 11, y - 5), (x + 11, y - 5), "gold", 3); c.seg((x - 11, y + 6), (x + 11, y + 6), "gold", 3)
        X = x + 2
        c.poly([(X - 6, y - 2), (X + 6, y - 2), (X + 5, y + 5), (X - 5, y + 5)], "black", idx=0); c.poly([(X - 4.6, y - .6), (X + 4.6, y - .6), (X + 4, y + 4), (X - 4, y + 4)], "bara2", idx=5 if f in (4, 5) else 4, line=0)
        for q in range(4): c.seg((X - 4 + q * 2.6, y - 1), (X - 4 + q * 2.6, y + 4), "black", 1)
        c.px([(X - 3, y - 4), (X - 2, y - 4), (X + 3, y - 4), (X + 4, y - 4)], "lava", 5)
        for a, b in ((-9, 0), (-8, 2), (10, 1)): c.px([(x + a, y + b), (x + a + 1, y + b + 1)], "bara2", 3)
    gempal(c, f, dict(F="volcano", H="obsidian", K="obsidian", pusat=(20, 25), r=(11.6, 10.6), lantai=44, kaki=3.2, lengan=2.4, tangan=4, kepala=kepala, badan=badan, maju=0, gantung=9))


@satwa(56, 42)
def singa_surya(c, f):
    def h(c, k, X, Y, y, f):
        if k == "leher":
            for q in range(14): a = .7 + q * .36; r = 10 + (q % 2) * 2.6 + math.sin(f * 1.6 + q) * .8; c.poly([(X - 1.6 + math.cos(a - .3) * 5, Y + math.sin(a - .3) * 5), (X - 1.6 + math.cos(a) * r, Y + math.sin(a) * r), (X - 1.6 + math.cos(a + .3) * 5, Y + math.sin(a + .3) * 5)], "bara2", idx=5 if q % 2 else 4, line=1)
            c.ell(X - 1.4, Y, 6.8, 6.6, "bara2", line=1, dim=0)
        elif k == "kepala": c.ell(X, Y - 3.4, 1.4, 1.4, "white", line=1); c.px([(X - 3, Y + 1), (X - 2, Y + 2)], "merah2", 3)
        elif k == "badan":
            for q in range(4): c.tube([(X + q * 4.4, y - 5), (X + 2 + q * 4.4, y - 1), (X + q * 4.4, y + 2)], [.9, .8, .4], "bara2", line=0, top=5)
    def ekor(c, x, y, p, f): c.tube([(x + 2, y - 2), (x - 4, y - 2), (x - 7, y - 8 + math.sin(p))], [1.6, 1.3, 1], "gold"); M.flame(c, x - 7, y - 5 + math.sin(p), 3.4, 9, (f % 4) / 4, ramp="bara2", seed=5, bands=(.05, .3, .6), cell=3)
    kaki4(c, f, dict(F="gold", B="kertas", K="merah2", x=(17, 31), y=24, r=(6.4, 7.6), kaki=2.8, lantai=39.6, langkah=4.4, kepala=(41, 17, 5.2, 4.9), moncong=2.8, hidung=.5, M="kertas", telinga=0, hiasan=h, ekor=ekor, mata=("lava", 5), cakar="bone"))


# ================================================================ bambu
@satwa(38, 36)
def belalang_sembah(c, f):
    ph, dy, dx = gerak(f, .8)
    S, y = "daun2", 22 + dy
    for far in (1, 0):
        for q in range(2): s = math.sin(ph + q * 2 + far * 3) * 1.6 if f < 4 else 0; x = 11 + q * 6 + dx; c.tube([(x, y), (x - 4 + q * 5 + s, y - 4 + far), (x - 6 + q * 8 + s * 1.4, 33.6 - far)], [1.2, 1, .4], S, dim=far, line=1)
    c.tube([(4 + dx, y + 1), (9 + dx, y), (15 + dx, y - 1)], [1, 3.4, 2.4], S, top=4)
    if f == 5: c.tube([(15, y - 3), (8, y - 9), (2, y - 11)], [1.4, 3, .8], "giok2", line=1, top=5)
    c.tube([(15 + dx, y - 3), (8 + dx, y - 3), (2 + dx, y + 1)], [1.6, 1.8, .4], "giok2", top=5, line=1)
    c.tube([(15 + dx, y - 1), (19 + dx, y - 8), (21 + dx, y - 13)], [2, 1.7, 1.5], S, top=4)
    X, Y = 22 + dx * 1.3, y - 15
    def sabit(far):
        b = (20 + dx, y - 9 + far)
        if f == 4: e, h, t = (24 + dx, y - 14), (20 + dx, y - 20), (28 + dx, y - 21)
        elif f == 5: e, h, t = (27, y - 9), (32, y - 5 + far * 3), (36, y + 5)
        else: e, h, t = (26 + dx + far, y - 6), (28 + dx + far, y - 14), (31 + dx + far, y - 6 + math.sin(ph))
        c.tube([b, e, h], [1.3, 1.2, 1.4], S, dim=far, line=1); c.tube([h, ((h[0] + t[0]) / 2 + 1.6, (h[1] + t[1]) / 2 - (1 if f != 5 else 2)), t], [1.6, 1.6, .4], "wind", dim=far, line=1, top=5)
    sabit(1)
    c.poly([(X - 3.4, Y - 3), (X + 4, Y - 2.4), (X + 2, Y + 3)], S, idx=np.where(c.Y < Y - .6, 4, 3)); c.ell(X - 2, Y - 2, 1.7, 1.7, "merah2", line=1, top=5); c.ell(X + 3, Y - 1.6, 1.3, 1.5, "merah2", line=1, top=5)
    for q in (0, 2): c.tube([(X + q - 1, Y - 3.4), (X + q - 3, Y - 7 + math.sin(ph + q))], [.5, .4], S, line=0)
    sabit(0)


@satwa(46, 42)
def panda_tua(c, f):
    def kepala(c, x, y, f):
        for s in (-1, 1): c.ell(x + s * 5 - .6, y - 5, 2.4, 2.4, "black", dim=0)
        c.ell(x, y, 7, 6.2, "white", top=5); c.ell(x + 3, y + 2, 2.8, 2.2, "bone", line=0); c.px([(x + 4, y + 1), (x + 5, y + 1)], "black", 0)
        for s in (-1.6, 4.4): c.ell(x + s, y - .8, 1.7, 1.9, "black", line=0, dim=0); c.px([(x + s + .4, y - 1)], "white" if f < 4 else "lava", 5)
        c.poly([(x - 9, y - 4.4), (x, y - 10), (x + 9, y - 4.4), (x, y - 3)], "jerami2", top=4); c.seg((x - 8, y - 4), (x + 8, y - 4), "jerami2", 1)
        for s in (-1, 1): c.tube([(x + 3 + s, y + 3.6), (x + 3 + s * 2.6, y + 8)], [.9, .4], "white", line=1)
    def tongkat(c, h, far, f):
        if far: return
        a = {4: (-10, -3, 14, 4), 5: (-14, -6, 9, 4)}.get(f, (1, -17, -1, 12))
        c.tube([(h[0] + a[0], h[1] + a[1]), (h[0] + a[2], h[1] + a[3])], 1.3, "bamboo", top=5, line=1); c.ell(h[0], h[1], 3, 2.8, "black", dim=0)
        for q in (.3, .7): c.px([(h[0] + a[0] + (a[2] - a[0]) * q, h[1] + a[1] + (a[3] - a[1]) * q)], "bamboo", 1)
    def badan(c, x, y, f): c.poly([(x - 10, y - 6), (x + 10, y - 7), (x + 10, y - 2), (x - 10, y - 1)], "black", idx=3, line=0); c.ell(x + 1, y + 4, 8.4, 6, "white", line=0, top=5); c.tube([(x - 8, y - 5), (x + 9, y + 5)], .9, "merah2", line=0); c.ell(x + 8, y + 5.6, 2.2, 2.8, "rimba2", line=1)
    gempal(c, f, dict(F="black", H="black", K="black", pusat=(20, 24), r=(11.4, 10.4), lantai=40, kaki=3.8, lengan=3.6, tangan=3.4, kepala=kepala, badan=badan, genggam=tongkat, gantung=9, maju=3.4))


@satwa(34, 28)
def lumpur_teratai(c, f):
    p = f / 4 * TAU
    sx, sy = (1 + .08 * math.sin(p), 1 - .1 * math.sin(p)) if f < 4 else ((1.16, .76) if f == 4 else (.86, 1.16))
    x, b = 16 + {4: -1, 5: 2}.get(f, 0), 26
    c.tube([(x - 10 * sx, b - 1.4), (x + 10 * sx, b - 1.4)], 1.9, "lumpur", top=4)
    c.ell(x, b - 8 * sy, 11 * sx, 8.6 * sy, "lumpur", top=5)
    c.ell(x - 4, b - 11 * sy, 2.6, 1.6, "lumpur", line=0, dim=-1); c.px([(x - 6, b - 12 * sy), (x - 5, b - 12 * sy)], "white", 5)
    for q, (a, d) in enumerate(((-7, 4), (5, 3), (0, 5), (8, 7))): c.ell(x + a * sx, b - d * sy, 1.3, 1.1, "lumpur", line=1)
    for e in (2, 7): c.ell(x + e, b - 8 * sy, 1.5, 2, "black", line=0); c.px([(x + e, b - 9 * sy)], "white", 5)
    if f == 5: c.ell(x + 5, b - 4 * sy, 3, 2, "black", line=0)
    else: c.seg((x + 3, b - 4 * sy), (x + 7, b - 4.4 * sy), "lumpur", 0)
    y = b - 16.4 * sy
    c.ell(x - 1, y + 1.4, 6, 1.7, "giok2", line=1)
    for q in range(5): a = -math.pi * (.1 + q * .2); c.poly([(x - 1 - 1.6, y), (x - 1 + math.cos(a) * 5.6, y + math.sin(a) * 6.4), (x - 1 + 1.6, y)], "peach", idx=5 - q % 2 - (q < 2), line=1)
    c.px([(x - 1, y - 1), (x, y - 1)], "gold", 5)


@satwa(40, 30)
def ular_giok(c, f):
    def kpl(c, x, y, f):
        c.ell(x, y - 3, 1.6, 1.3, "wind", line=1, top=5)
        for q in range(3): c.poly([(x - 2.4 - q * 1.4, y - 1 + q * 2), (x - 6.4 - q, y - 3 + q * 2.4), (x - 2.8 - q * 1.4, y + 1.6 + q * 2)], "daun2", idx=4, line=1)
    def bdn(c, pts, rad, f):
        for q in range(5, len(pts), 5): x, y = pts[q]; c.poly([(x - 1, y - rad[q] + 1), (x - 3, y - rad[q] - 3), (x + 1.4, y - rad[q] + 1)], "bamboo", idx=4, line=1)
    ular(c, f, dict(S="giok2", B="wind", w=40, lantai=28, r=2.9, kepala=(30, 9), hias_kepala=kpl, hias_badan=bdn, mata=("merah2", 4)))


@satwa(52, 36)
def koi_langit(c, f):
    p = (f % 4) / 4 * TAU
    x, y = 25 + {4: -2, 5: 3}.get(f, 0), 17 + math.sin(p) * 1 * (f < 4)
    e = math.sin(p) * 2.4 if f < 4 else (3 if f == 4 else -3)
    for s in (-1, 1): c.poly([(x - 13, y + e * .4), (x - 23, y + s * 10 + e), (x - 21, y + s * 3 + e), (x - 15, y + e * .5 + s)], "koi", idx=4 if s < 0 else 3)
    c.poly([(x - 8, y - 6), (x - 4, y - 14), (x + 5, y - 13), (x + 7, y - 6)], "koi", idx=4)
    for q in range(4): c.seg((x - 5 + q * 3, y - 7), (x - 3 + q * 3, y - 12), "koi", 2)
    c.poly([(x + 3, y + 4), (x - 4, y + 14 + e * .5), (x - 7, y + 12 + e * .5), (x - 2, y + 4)], "koi", idx=2)
    c.tube([(x - 14, y + e * .3), (x - 6, y), (x + 5, y - .4), (x + 13, y + .6)], [2.4, 7, 8, 4.8], "white", top=5)
    for a, b, r, q in ((-7, -2, 5, 3.4), (3, -4, 5, 3), (11, -2, 3.6, 2.6)): c.ell(x + a, y + b, r, q, "koi", line=0, dim=-1)
    for r in range(3):
        for q in range(6): c.px([(x - 9 + q * 3 + r % 2 * 1.5, y - 2 + r * 2.6)], "bulan2", 3)
    c.px([(x + 14, y - 1), (x + 15, y - 1)], "black", 0); c.px([(x + 14, y - 2)], "gold", 5); c.ell(x + 17.4, y + 1.6, 1.6, 1.5 + (f == 5), "daging", line=1)
    for s in (0, 1): c.tube([(x + 15, y + 3), (x + 19, y + 7 + s * 2), (x + 17 - s * 2, y + 10 + s + math.sin(p + s))], [.8, .6, .4], "gold", line=0)
    c.poly([(x + 5, y + 3), (x + 1, y + 11 - e), (x + 7, y + 10 - e), (x + 9, y + 4)], "koi", idx=4)
    for q in range(6): t = ((f % 4) / 4 + q / 6) % 1; c.ell(6 + q * 8, 32 - t * 8, 1.5 - t, 1.4 - t, "komet", line=0, glow=True)


# ================================================================ orang: 8 x 3
def orang(nama, st, w=24, h=32, tambah=None):
    def fn(c, f, d):
        M.human(c, d, f, st)
        if tambah: tambah(c, f, d)
    DAFTAR[nama] = (w, h, 8, fn, 3)


def kpl(depan, belakang, samping): return {"front": depan, "back": belakang, "side": samping}


IKAT = kpl(["............", "...kkkkkk...", "..kKKKKKKk..", ".kKKKkKKKKk.", ".kkkkkkkkkk.", ".xXXxXXxXXx.", ".bssssssssb.", ".bsEEssEEsb.", ".bssessessb.", "..qsssssrq..", "..bcccccbb..", "..bcbmmcbb..", "...bcccbb...", "....bbb....."],
           ["............", "...kkkkkk...", "..kKKKKKKk..", ".kKKKKKKKKk.", ".kkKKKKKkkk.", ".xXXXXXXXXx.", ".bxxbbbbbbb.", ".bXxbccbbbb.", ".bxXbccbbbb.", "..bXxcccbb..", "..bbxcccbb..", "...bbccbb...", "....bbbb....", "............"],
           ["............", "..kkkkkk....", ".kKKKKKKk...", ".kKKKKKKKk..", ".kkkkkkkkk..", "xxXXxXXxXX..", "xXbbcsssss..", ".xbbqrsEEs..", "x.bbqrssess.", "...bqrrsss..", "...bccccm...", "...bbcccc...", "....bbcb....", "............"])
TOPENG = kpl(["....bccb....", "...bcddcb...", "...xXXXXx...", "..bcdddccb..", ".bcdddcdcba.", ".bcddcddcba.", ".bGGGGGGGgb.", ".bGEEGGEEgb.", ".bGGGgGGGgb.", ".bgGGgGGgga.", "..gGmmmGg...", "..bgGGGgb...", "...bggga....", "............"],
             ["....bccb....", "...bcddcb...", "...xXXXXx...", "..bcdddccb..", ".bcdddcdcba.", ".bcddcdccba.", ".bcddccdcba.", ".xxxxxxxxxx.", ".bcdccdcbba.", ".bccdcccbba.", "..bcdccbba..", "...bcccba...", "....bccb....", ".....cb....."],
             ["..bccb......", ".bcddcb.....", "..xXXx......", "...bcddcb...", "..bcdddccb..", ".bcdddcdcb..", ".bcddcGGGG..", ".bcddcGGEEG.", ".xxxxxGGGGG.", ".bccbbgGGGg.", ".abcbbgGmm..", "..abb.gGGg..", "...bb..gg...", "............"])
KOSONG = kpl(["....bbbb....", "...bcccbb...", "..bcccccbb..", ".bcccdcccbb.", ".bccccccccb.", ".bcWWWWWWcb.", ".bWWWWWWWWb.", ".bWWWWWWWWb.", ".bWWWWWWWWb.", ".bcWWWWWWcb.", ".bcWWWWWWcb.", ".bc.WWWW.cb.", ".bc......cb.", ".b........b."],
             ["....bbbb....", "...bcccbb...", "..bcccccbb..", ".bcccdcccbb.", ".bccccccccb.", ".bccdcccccb.", ".bccdccdccb.", ".bccdccdccb.", ".bcccccdccb.", ".bccccccccb.", ".bccccccccb.", ".bccccccccb.", ".bcccccccb..", "..bccc.cb..."],
             ["...bbbb.....", "..bcccbb....", ".bcccccbb...", ".bccdcccbb..", ".bccccccccb.", ".bcccccWWW..", ".bcccbWWWWW.", ".bcccbWWWWW.", ".bcccbWWWWW.", ".bcccbWWWW..", ".bccccWWWW..", ".bccc..WW...", ".bcc........", "..bc........"])
orang("bajak", dict(robe="teal", trim="bone", sash="merah2", hair="hair", head=IKAT, hat="merah2", rib="gold", dao=True, boot="wood", longhair=False, sheath=False))
orang("jagoan", dict(robe="rimba2", trim="gold", sash="blue", hair="hair", head=TOPENG, rib="blue", steel="metal", boot="black", sheath=False))
orang("terlupa", dict(robe="kabut2", trim="bulan2", sash="malam2", hair="malam2", head=KOSONG, rib="malam2", steel="bulan2", boot="grey", sheath=False, eye=("white", 5)))


# ================================================================ bos: orang besar 8 x 3 (6 = kalah, 7 = merapal)
def besar(nama, w, h, o):
    """o: R jubah, T tepi, S ikat pinggang, L lapisan luar, rambut, kepala, senjata(c, a, b), bahu(c, x, y, d), punggung(c, x, y, d, f), lebar."""
    def lengan(c, a, b, tebal=2.6, dim=0):
        c.tube([a, b], [2.6, tebal], o["R"], top=4, dim=dim); n = math.hypot(b[0] - a[0], b[1] - a[1]) or 1
        c.tube([(b[0] - (b[0] - a[0]) / n * 1.2, b[1] - (b[1] - a[1]) / n * 1.2), b], tebal, o["T"], line=0, dim=dim)
        c.ell(b[0] + (b[0] - a[0]) / n * 2, b[1] + (b[1] - a[1]) / n * 2, 1.8, 1.7, "skin", dim=dim)

    def fn(c, f, d):
        jalan = f < 4
        bob, sw = ((0, -1, 0, -1)[f], (1, 0, -1, 0)[f]) if jalan else (0, 0)
        lag = (1, 0, -1, 0)[(f - 1) % 4] if jalan else (2 if f == 5 else 0)
        x, bw = w / 2, o.get("lebar", 7.)
        hem = h - 3
        y = h - 28 + bob
        key = M.human_key(dict(hair=o["rambut"], rib=o["S"], hat=o.get("topi", "black"), eye=o.get("mata", ("hair", 0))), f == 6)
        kep = o["kepala"][("front", "back", "side")[d]]
        R, T, S, L = o["R"], o["T"], o["S"], o.get("L", o["R"])
        if f == 6:      # berlutut, senjata tergeletak
            y = h - 20
            c.poly([(x - 5, y + 4), (x + 5, y + 4), (x + bw + 6, hem), (x + 5, hem + 1), (x - 6, hem + 1), (x - bw - 6, hem)], R, top=4); c.seg((x - bw - 5, hem), (x + bw + 5, hem), T, 3)
            o["senjata"](c, (x - 6, hem - .6), (x + 13, hem + .4))
            c.poly([(x - bw + .6, y + 1), (x + bw - .6, y + 1), (x + 5, y + 10), (x - 5, y + 10)], L, top=4); c.poly([(x - 5, y + 8), (x + 5, y + 8), (x + 5, y + 10), (x - 5, y + 10)], S, top=4, line=0)
            for s in (-1, 1): lengan(c, (x + s * (bw - 1), y + 3), (x + s * (bw - 1.6), y + 10))
            if "bahu" in o: o["bahu"](c, x, y + 1, d)
            c.stamp(x - 6 + (1.6 if d == 2 else 0), y - 10, kep, key)
            return
        lean = {4: -1.6, 5: 2.4}.get(f, 0) if d == 2 else 0
        X = x + lean
        if "punggung" in o and d != 1: o["punggung"](c, X, y, d, f)
        if d == 2:
            for s, far in ((1, 1), (-1, 0)):
                a = s * (4 * sw if jalan else (5 if f == 5 else 2)); c.tube([(x, y + 12), (x + a, hem - 1 - max(0, -a * (1 if jalan else 0)) * .3)], [2.4, 1.9], "black", dim=-far); c.tube([(x + a - 1, hem), (x + a + 2, hem + .4)], [1.7, 1.3], o.get("sepatu", "black"), dim=-1 - far)
            wd = 5.4 + abs(sw) * 1.2 + (2.4 if f == 5 else 0)
            c.poly([(X - 3.8, y + 8), (X + 3.8, y + 8), (x + wd, hem - 1.6), (x + 1.4, hem), (x - 1.6 - lag, hem - 1.2), (x - 4, hem), (x - wd - 1.6 - abs(lag), hem - 2.4)], R, top=4)
            c.seg((x + wd, hem - 2), (x + 1, hem - .6), T, 3); c.seg((x - 3.6, hem - .6), (x - wd - 1, hem - 3), T, 3); c.seg((X, y + 11), (x + 1, hem - 2), R, 2)
            if jalan: lengan(c, (X + 1.4, y + 3), (X + 2 - sw * 4, y + 10), dim=1)
            elif f == 4: lengan(c, (X + 2, y + 3), (X + 8, y + 5), dim=1)
            elif f == 5: lengan(c, (X, y + 3), (X - 7, y + 7), dim=1)
            else: lengan(c, (X + 1, y + 2), (X + 9, y - 4), dim=1)
            c.poly([(X - 4.4, y), (X + 4, y), (X + 4.4, y + 9), (X - 4.2, y + 9)], L, top=4, line=0); c.seg((X + 2.6, y + 1), (X + 3.4, y + 7), T, 4)
        else:
            for s in (-1, 1): c.ell(x + s * 3 + sw * s * .5, hem - max(0, s * sw) * 1.4, 2.4, 1.8, o.get("sepatu", "black"), top=4)
            fl = 3.4 if f in (5, 7) else 0
            c.poly([(x - 4.6, y + 8), (x + 4.6, y + 8), (x + bw + 2 + fl + lag, hem - 2), (x + 5 + lag, hem), (x + 1.6 + lag, hem - 1.2), (x - 2 + lag, hem + .2), (x - 5.4 + lag, hem - 1), (x - bw - 2 - fl + lag, hem - 2)], R, top=4)
            c.seg((x - bw - 1 - fl * .8 + lag, hem - 2.4), (x + bw + 1 + fl * .8 + lag, hem - 2.4), T, 3)
            for k in (-4, 4): c.seg((x + k * .7, y + 12), (x + k * 1.4 + lag, hem - 3), R, 2)
            if d == 0: c.seg((x, y + 10), (x + lag, hem - 3), T, 4)
            c.poly([(x - bw, y + 1.4), (x - 4, y - 1), (x + 4, y - 1), (x + bw, y + 1.4), (x + 5, y + 9), (x - 5, y + 9)], L, top=4, line=0)
            if d == 0:
                for k in range(6): c.px([(x - 4 + k * .8, y + k), (x + 4 - k * .8, y + k)], T, 4)
                c.px([(x - 1, y), (x, y), (x - 1, y + 1), (x, y + 1)], "skin", 3)
        c.poly([(X - 5, y + 7.6), (X + 5, y + 7.6), (X + 5, y + 10), (X - 5, y + 10)], S, top=5, line=0); c.seg((X + 2, y + 10), (X + 3 + lag, y + 17), S, 4)
        if d == 0: c.px([(x - 1, y + 8), (x, y + 8)], "gold", 5)
        def senjata(a, b): o["senjata"](c, a, b)
        if "bahu" in o: o["bahu"](c, X, y, d)
        ln = o.get("jangkau", 17)
        if d == 2:
            hy = y - 13 + (1 if f == 5 else 0); hx = X - 6 + lean * .3
            if o.get("panjang", True): c.tube([(hx + 3, hy + 8), (hx + 1 - abs(lag), hy + 14), (hx - .6 - abs(lag) * 1.6, hy + 21)], [2.8, 2.2, .7], o["rambut"], top=4)
            c.stamp(hx, hy, kep, key)
            if jalan: senjata((X - 1 + sw * 4, y + 11), (X - 1 + sw * 4 - ln * .62, y + 11 + ln * .42)); lengan(c, (X - .6, y + 3), (X - .4 + sw * 4, y + 10))
            elif f == 4: senjata((X - 6, y - 2), (X - 6 - ln * .5, y - 2 - ln * .8)); lengan(c, (X - 1, y + 3), (X - 5, y))
            elif f == 5: senjata((X + 8, y + 5), (min(w - 1, X + 8 + ln), y + 7)); lengan(c, (X, y + 3), (X + 6, y + 5))
            else: senjata((X + 8, y - 8), (X + 8, max(1, y - 8 - ln))); lengan(c, (X - 1, y + 3), (X + 7, y - 6))
            return
        s = 1 if d == 0 else -1
        if d == 1: c.stamp(x - 6, y - 13, kep, key); 
        if d == 1 and o.get("panjang", True): c.poly([(x - 4, y - 3), (x + 4, y - 3), (x + 3 + lag, y + 10), (x + lag, y + 13), (x - 3 + lag, y + 9)], o["rambut"], top=4, line=1)
        if jalan:
            senjata((x - 9 * s, y + 11 - sw), (x - 9 * s - 4 * s, min(h - 1, y + 11 + ln * .9)))
            for q in (-1, 1): lengan(c, (x + q * (bw - 1), y + 2.6), (x + q * (bw + 2), y + 10 + q * sw))
        elif f == 4:
            senjata((x + 9 * s, y - 4), (x + 5 * s, max(1, y - 4 - ln))); lengan(c, (x + (bw - 1) * s, y + 2), (x + 9 * s, y - 2)); lengan(c, (x - (bw - 1) * s, y + 2.6), (x - 10 * s, y + 8))
        elif f == 5:
            if d == 0: lengan(c, (x + bw - 1, y + 2.6), (x + 11, y + 6)); lengan(c, (x - bw + 1, y + 2.6), (x - 7, y + 9)); senjata((x - 7, y + 11), (max(1, x - 7 - ln * .6), min(h - 1, y + 11 + ln * .7)))
            else: senjata((x + 8, y + 4), (min(w - 1, x + 8 + ln * .6), y + 4 - ln * .7)); lengan(c, (x + bw - 1, y + 2.6), (x + 8, y + 4)); lengan(c, (x - bw + 1, y + 2.6), (x - 11, y + 6))
        else:
            for q in (-1, 1): lengan(c, (x + q * (bw - 1), y + 2), (x + q * (bw + 5), y - 5))
            senjata((x + (bw + 6), y - 8), (x + (bw + 6), max(1, y - 8 - ln)))
        if d == 0: c.stamp(x - 6, y - 13, kep, key)
        if "punggung" in o and d == 1: o["punggung"](c, X, y, d, f)
    DAFTAR[nama] = (w, h, 8, fn, 3)


def golok(c, a, b):      # golok lebar bersinar bara
    c.tube([a, b], [1.4, 3], "metal", line=1, top=5); c.seg(a, b, "bara2", 4); c.ell(a[0], a[1], 1.8, 1.8, "gold", line=0)


def sabit(c, a, b):      # tongkat dengan bulan sabit
    c.tube([(a[0] * 1.5 - b[0] * .5, a[1] * 1.5 - b[1] * .5), b], .9, "obsidian", line=1)
    m = (np.hypot(c.X - b[0], c.Y - b[1]) < 5) & (np.hypot(c.X - b[0] - 2, c.Y - b[1] + 1.6) > 4); c.paint(m, "bulan2", 5, line=1)


def surya(c, a, b):      # tongkat matahari
    c.tube([(a[0] * 1.4 - b[0] * .4, a[1] * 1.4 - b[1] * .4), b], 1.1, "gold", line=1)
    for q in range(8): k = q * TAU / 8; c.tube([(b[0], b[1]), (b[0] + math.cos(k) * 5.4, b[1] + math.sin(k) * 5.4)], [1.2, .4], "bara2", line=0, top=5)
    c.ell(b[0], b[1], 3, 3, "gold", line=1, top=5)


def pedang(ramp, hias):
    def f(c, a, b): c.tube([a, b], [1.3, .7], ramp, line=1, top=5); c.seg(a, b, ramp, 5); c.ell(a[0], a[1], 1.7, 1.7, hias, line=0)
    return f


SHUO = kpl(["..d.dcd.d...", "..cddcddc...", ".bcdddddcb..", ".bdcddcddcb.", "bcdcddcdccb.", ".xXXXXXXXXx.", ".bdssssssdb.", ".cbEEssEEbc.", ".bsessssesb.", "..qsssssrq..", "..qsWWWWrq..", "...qrrrrq...", "....qrrq....", "............"],
           ["..d.dcd.d...", "..cddcddc...", ".bcdddddcb..", ".bdcddcddcb.", "bcdcddcdccb.", ".xXXXXXXXXx.", ".bcddcdccbb.", ".bdcddcdcbb.", ".bcdcdccdcb.", "..bcdccdbb..", "..bccdccbb..", "...bccbbb...", "....bcbb....", "............"],
           [".d.dcd......", "..cddcdd....", ".bcddddcb...", "bdcddcddcb..", "bcdcddcdccb.", "xxXXXXXXXx..", "xbcddcsssss.", ".bdcdqsEEs..", "x.bcqrsesss.", "...bqrsssss.", "...bqrsWWW..", "....bqrrr...", ".....qr.....", "............"])
WUMING = kpl(["....KKKK....", "...KKKKKK...", "..KKWWWKKK..", "..KKWKKKKK..", ".kKKKWWKKKk.", ".kKbbbbbbKk.", ".kbsssssabk.", ".kbEEssEEbk.", ".kbsessesbk.", ".kbqsssrqbk.", ".kKqsmmsqKk.", ".kKKqrrqKKk.", ".kkKKqqKKkk.", "..kkk..kkk.."],
             ["....KKKK....", "...KKKKKK...", "..KKKKKKKK..", "..KKKKKKKK..", ".kKKKKKKKKk.", ".kKKKkKKKKk.", ".kKKKkKKKKk.", ".kKKKkKkKKk.", ".kKKKkKkKKk.", ".kKKKKKkKKk.", ".kKKKKKKKKk.", ".kKKKKKKKKk.", ".kkKKKKKKkk.", "..kkkkkkkk.."],
             ["...KKKK.....", "..KKKKKK....", ".KKKWWKKK...", ".KKKWKKKK...", "kKKKKWWKKk..", "kKKKbbbbbk..", "kKKbbssssa..", "kKKbqsEEs...", "kKKbqrsess..", "kKKbqrsss...", "kKKKqrsmm...", "kkKKKqrr....", ".kkKKKqq....", "..kkkk......"])
YANZHUO = kpl(["...g.G.g....", "..gGgGgGg...", "..GGGWGGG...", "..gGGGGGg...", "..bcdddcb...", ".bcdssscdb..", ".bcsssssrb..", ".bdEEsEEdb..", ".bsessesrb..", "..qsssssq...", "..cddddcb...", "..cdmmdcb...", "..bcdddcb...", "...bcdcb...."],
              ["...g.G.g....", "..gGgGgGg...", "..GGGGGGG...", "..gGGGGGg...", "..bcdddcb...", ".bcdddccbb..", ".bcddcdcbb..", ".bcdcddcbb..", ".bcddcdcbb..", "..bcdccbb...", "..bcdccbb...", "...bccbb....", "...bccb.....", "....bb......"],
              ["..g.G.g.....", ".gGgGgGg....", ".GGGGWGG....", ".gGGGGGg....", ".bcdddcb....", ".bcddcssss..", ".bcddqsssss.", ".bcdcqsEEs..", ".bccbqsesss.", "..bcbqrsss..", "..bccdddcc..", "...bccdmm...", "....bcddd...", ".....bcdd..."])
LINGXIAO = kpl(["...kKKKKk...", "...kKGGKk...", "..kKKKKKKk..", "..gGGGGGGg..", ".bcddddddcb.", ".bcdssssdcb.", ".bcssssssrb.", ".bsEEssEEsb.", ".bssessessb.", "..qsssssrq..", "..qssmmsrq..", "...qrrrrq...", "....qrrq....", "............"],
               ["...kKKKKk...", "...kKKKKk...", "..kKKKKKKk..", "..gGGGGGGg..", ".bcdddddccb.", ".bcddddcccb.", ".bcddcddccb.", ".bcddcddccb.", ".bcdccdcccb.", "..bcdccccb..", "..bcdcccbb..", "...bccccb...", "...bccccb...", "....bccb...."],
               ["..kKKKk.....", "..kKKGk.....", ".kKKKKKk....", ".gGGGGGg....", ".bcddddddb..", ".bcdddcsss..", ".bcddcqssss.", ".bcddcqsEEs.", ".bcdccqsess.", "..bccbqssss.", "..bccbqrsm..", "...bccbqrr..", "...bcc.qr...", "............"])
YUNCANG = kpl(["....dDDd....".replace("D", "d"), "....cddc....", "...xgGGgx...", "...cdddddc..", "..cdddddddc.", ".cdddssdddc.", ".cddssssddc.", ".cdEEssEEdc.", ".cdsessesdc.", ".cdqsssrqdc.", ".ccddddddcc.", "..cdddmddc..", "..cddddddc..", "...cddddc..."],
              ["....dddd....", "....cddc....", "...xgGGgx...", "...cdddddc..", "..cdddddddc.", ".cddddddddc.", ".cddcddcddc.", ".cddcddcddc.", ".cddcddcddc.", ".cddcddcddc.", ".ccddcddccc.", "..cddcddcc..", "..ccddddc...", "...cdddc...."],
              ["...dddd.....", "...cddc.....", "..xgGGg.....", "...cddddc...", "..cdddddddc.", ".cdddddsss..", ".cddddqssss.", ".cdddcqsEEs.", ".cdddcqsess.", ".cddcbqssss.", ".cddccddddd.", "..cddcddmm..", "..ccdcdddd..", "...cc.cddd.."])


def bahu_api(c, x, y, d):
    for s in ((-1, 1) if d != 2 else (-.3,)): c.ell(x + s * 7.4, y + 1.4, 3.4, 2.8, "merah2", top=5); c.px([(x + s * 7.4 - 1, y), (x + s * 7.4, y)], "gold", 5)


def sayap_gagak(c, x, y, d, f):
    k = 1.25 if f in (4, 7) else 1.
    for s in ((-1, 1) if d != 2 else (-1,)):
        for q in range(5): a = -.9 + q * .42; c.tube([(x + s * 4, y + 3), (x + s * (4 + math.cos(a) * 13 * k), y + 3 + math.sin(a) * 13 * k)], [2.4, .7], "bara2" if q % 2 else "black", line=1, top=5)


def pita_langit(c, x, y, d, f):
    w = math.sin(f * 1.5)
    for s in ((-1, 1) if d != 2 else (-1,)): c.tube([(x + s * 4, y + 4), (x + s * 11, y - 2 + w), (x + s * 14, y + 7), (x + s * 11, y + 15 - w)], [1.2, 1.4, 1.3, .5], "komet", line=1, top=5)


def lengkung_awan(c, x, y, d, f):
    for q in range(5): a = math.pi * (1.1 + q * .2); c.ell(x + math.cos(a) * 11, y + 2 + math.sin(a) * 9 + math.sin(f + q) * .5, 4, 3, "snow", line=1, top=5)


besar("shuo_duel", 44, 48, dict(R="merah2", T="gold", S="black", L="skin", rambut="fur_fox", kepala=SHUO, senjata=golok, bahu=bahu_api, lebar=8, jangkau=18, panjang=False))
besar("wuming", 40, 48, dict(R="malam2", T="bulan2", S="bulan2", L="malam2", rambut="bulan2", topi="malam2", kepala=WUMING, senjata=sabit, jangkau=15, mata=("bulan2", 2), panjang=False))
besar("yanzhuo", 44, 52, dict(R="gold", T="merah2", S="merah2", L="merah2", rambut="abu2", kepala=YANZHUO, senjata=surya, bahu=bahu_api, punggung=sayap_gagak, lebar=8.4, jangkau=15, mata=("lava", 2)))
besar("lingxiao", 40, 48, dict(R="white", T="gold", S="komet", L="white", rambut="hair", topi="white", kepala=LINGXIAO, senjata=pedang("bolt", "gold"), punggung=pita_langit, jangkau=16, sepatu="white"))
besar("yuncang", 44, 52, dict(R="kabut2", T="blue", S="blue", L="white", rambut="white", kepala=YUNCANG, senjata=pedang("metal", "blue"), punggung=lengkung_awan, lebar=8, jangkau=17, sepatu="blue"))

M.NAMES[:] = list(RAMP)
M.LUT = np.array([RAMP[n] for n in M.NAMES], np.uint8)


def buat(names=()):
    for n, (w, h, k, fn, b) in DAFTAR.items():
        if names and n not in names: continue
        M.sheet(n, w, h, k, fn, b)


def lihat(out, names):
    ims = [Image.open(ART / f"{n}.png") for n in names]
    W, x, y, rh, pos = 560, 2, 2, 0, []
    for i in ims:
        if x + i.width > W: x, y, rh = 2, y + rh + 2, 0
        pos.append((x, y)); x += i.width + 4; rh = max(rh, i.height)
    s = Image.new("RGBA", (W, y + rh + 2), (104, 140, 92, 255))
    for i, p in zip(ims, pos): s.alpha_composite(i.convert("RGBA"), p)
    s.resize((s.width * 3, s.height * 3), 0).convert("RGB").save(out)


if __name__ == "__main__":
    a = sys.argv[1:]
    out = a[a.index("--lihat") + 1] if "--lihat" in a else None
    names = [q for q in a if q in DAFTAR]
    buat(names)
    if out: lihat(out, names or list(DAFTAR))
