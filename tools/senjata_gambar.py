"""Gambar tujuh jenis senjata baru: ikon barang ikon_<gol|tom|pal|kip|bus|bel|kec><1..5>.png dan lembar pemain player_<jenis>.png.
python tools/senjata_gambar.py [--lembar out.png]   Pedang (ped1..5, player.png) tetap dari benua_barang.py dan make_chars.py."""
import math
import sys
import numpy as np
from PIL import Image
import benua_barang as bb
import make_chars as mc
from palette import ART

# ---------------------------------------------------------------- ikon: tingkat 1..5 = bahan, lebar, dan hiasan ped setingkat
TK = [("metal", 1.4, "wood", "brown", None), ("ice", 2, "blue", "metal", None), ("giok", 2.4, "purple", "gold", bb._bilah_roh),
      ("white", 3.2, "cloth_r", "gold", bb._bilah_abadi), ("purple", 4, "black", "gold", bb._bilah_langit)]


def golok(f, rp, w, g, j):
    f.b([(7, 13), (12, 7 - w * .3), (17, 1), (22.5, 1.5, 1), (21, 8), (15 + w * .4, 14 + w * .3), (10, 17)], rp, 3.4, True); f.g([(9, 14), (15, 7), (20, 3)], rp, 5)
    f.g([(5, 12), (11, 19)], j, 4, 2.4); f.g([(7, 17), (3, 21)], g, 3, 3); f.cincin(2.5, 21.5, 1.8, j, 4); f.g([(3, 23), (7, 22)], "cloth_r", 4, 1.6)


def tombak(f, rp, w, g, j):
    f.g([(1, 23), (15, 9)], g, 2, 2.6); f.g([(2, 21), (14, 9)], g, 4)
    f.b([(13, 10), (14 - w * .4, 5 - w * .3), (22.8, 1, 1), (19 + w * .3, 10 + w * .4)], rp, 3.6); f.g([(15, 9), (21, 3)], rp, 5)
    f.g([(11, 9), (15, 13)], j, 4, 2.4); f.g([(13, 13), (12, 17), (14, 19)], "cloth_r", 4, 2); f.g([(11, 12), (9, 15)], "cloth_r", 3, 1.6)


def palu(f, rp, w, g, j):
    f.g([(2, 22), (14, 10)], g, 2, 3); f.g([(3, 20), (13, 10)], g, 4); f.bola(2.5, 21.5, 1.6, j, 4)
    k = w * .45
    f.b([(8 - k, 7), (14, 1 - k * .3), (23, 10), (17 + k, 16 + k * .5)], rp, 3.0); f.g([(10, 7), (14, 3)], rp, 5, 1.6)
    f.g([(11, 4), (20, 13)], j, 4, 1.8); f.dot(15, 8, j, 5)


def kipas(f, rp, w, g, j):
    r = 15 + w * .8
    s = [(5 + math.cos(a) * r, 20 + math.sin(a) * r) for a in np.linspace(-1.72, .15, 9)]
    f.b([(5, 20, 1)] + [(x, y, 1) for x, y in s], rp, 3.0)
    for x, y in s[1:-1]: f.g([(6, 19), (x, y)], rp, 1)
    f.g([(5 + math.cos(a) * r * .62, 20 + math.sin(a) * r * .62) for a in np.linspace(-1.65, .08, 7)], j, 4, 1.6)
    f.g([(4, 21), (5, 5)], g, 3, 2); f.g([(4, 21), (20, 22)], g, 3, 2); f.bola(4.5, 20.5, 1.8, j, 4); f.g([(3, 21), (1, 23)], "cloth_r", 4, 1.6)


def busur(f, rp, w, g, j):
    f.g([(3, 3), (21, 21)], "bone", 5); t = 1.8 + w * .35
    f.g([(3, 3), (10, 2), (18, 6), (22, 14), (21, 21)], rp, 1, t + 1.6, t + 1.6); f.g([(4, 3), (10, 2.6), (17.6, 6.6), (21.4, 14), (21, 20)], rp, 4, t * .7)
    f.g([(16, 4), (20, 9)], g, 3, t + 2.4); f.bola(3, 3, 1.5, j, 4); f.bola(21, 21, 1.5, j, 4)
    f.g([(4, 20), (15, 9)], "wood", 4, 1.4); f.b([(14, 8), (18, 6, 1), (16, 10)], "metal", 5); f.g([(3, 19), (5, 21)], "cloth_r", 4, 1.8)


def belati(f, rp, w, g, j):
    for s in (0, 1):
        x = (lambda q: 23 - q) if s else (lambda q: q)
        k = w * .4
        f.b([(x(8 - k), 12), (x(15), 4 - k * .4), (x(20), 1, 1), (x(18 + k * .4), 7), (x(11 + k), 15)], rp, 3.4 - s * .5); f.g([(x(10), 12), (x(18), 3)], rp, 5)
        f.g([(x(6), 12), (x(11), 17)], j, 4, 2); f.g([(x(7.5), 15.5), (x(3.5), 20)], g, 3, 2.6); f.cincin(x(2.6), 21, 1.5, j, 4)


def kecapi(f, rp, w, g, j):
    k = w * .35
    f.b([(1, 18 - k), (4, 14 - k), (18, 1), (22.5, 3), (23, 6), (9 + k, 20 + k), (5, 23), (2, 22)], g if g != "wood" else "redwood", 3.2)
    f.b([(5, 17), (18, 4), (20, 6), (7.5, 19)], rp, 2.6, k=1)
    for a in (0, 1.6, 3.2): f.g([(4 + a, 17 + a), (18 + a, 3 + a)], "white", 5)
    f.g([(16, 3), (21, 8)], j, 4, 1.4); f.g([(4, 15), (8, 20)], j, 4, 1.4)
    for i in range(4): f.dot(9 + i * 2, 16 - i * 2, "gold", 5)
    f.g([(4, 22), (3, 23)], "cloth_r", 4, 1.8)


JENIS = {"gol": golok, "tom": tombak, "pal": palu, "kip": kipas, "bus": busur, "bel": belati, "kec": kecapi}


def ikon(aw, tk):
    f = bb.I(); rp, w, g, j, hias = TK[tk - 1]
    if hias: hias(f)
    JENIS[aw](f, rp, w, g, j)
    return Image.fromarray(np.dstack([f.px, f.a.astype(np.uint8) * 255]), "RGBA")


# ---------------------------------------------------------------- di tangan dan di punggung pemain
MUKA = [(0, 1), (0, -1), (1, 0)]
kini = [0, 0]                      # baris arah dan bingkai yang sedang digambar human()


def _arah(a, b):
    n = math.hypot(b[0] - a[0], b[1] - a[1])
    u = ((b[0] - a[0]) / n, (b[1] - a[1]) / n)
    return u, lambda s, t=0.: (a[0] + u[0] * s - u[1] * t, a[1] + u[1] * s + u[0] * t)


def t_golok(c, a, b):
    u, p = _arah(a, b)
    c.tube([p(1), p(5, .3), p(9.5, 1.2)], [1.2, 2.1, .8], "metal", line=1); c.seg(p(2, -.6), p(8, -.4), "metal", 5)
    c.tube([p(0, -1.8), p(0, 1.8)], .75, "gold", line=0); c.tube([a, p(-2.6)], .8, "cloth_r", line=0)


def t_tombak(c, a, b):
    u, p = _arah(a, b)
    c.tube([p(-10), p(4)], .8, "wood", line=1); c.tube([p(4), p(6), p(9.6)], [1.2, 1.7, .4], "metal", line=1); c.tube([p(3.4, -1.4), p(3.4, 1.4)], .9, "cloth_r", line=0)


def t_palu(c, a, b):
    u, p = _arah(a, b)
    c.tube([p(-5), p(6)], .9, "wood", line=1); c.tube([p(6, -3), p(6, 3)], 2.3, "metal", line=1); c.seg(p(6, -3), p(6, 3), "gold", 4); c.px([p(4.8, -3)], "metal", 5)


def t_kipas(c, a, b):
    u, p = _arah(a, b)
    s = [(a[0] + math.cos(q) * 7.6, a[1] + math.sin(q) * 7.6) for q in np.linspace(math.atan2(u[1], u[0]) - .95, math.atan2(u[1], u[0]) + .95, 7)]
    c.poly([a] + s, "teal", np.full(c.X.shape, 4), line=1)
    for q in s[::2]: c.seg(a, q, "metal", 2)
    for q, r in zip(s, s[1:]): c.seg(q, r, "gold", 4)


def t_busur(c, a, b):
    d, f = kini
    a = {0: (a[0] if f == 5 else 12, 24), 1: (12 if f == 5 else a[0], 13), 2: (18.5, 18)}[d]
    u, p = _arah(a, (a[0] + MUKA[d][0], a[1] + MUKA[d][1]))
    c.tube([p(-2, -6.5), p(1, -3.5), p(1.6), p(1, 3.5), p(-2, 6.5)], [.6, 1, 1.1, 1, .6], "redwood", line=1)
    tali = p(-5.5 if f == 4 else -2)
    c.seg(p(-2, -6.5), tali, "bone", 5); c.seg(tali, p(-2, 6.5), "bone", 5)
    if f == 4: c.seg(tali, p(4), "wood", 5); c.px([p(4), p(3)], "metal", 5)


def t_belati(c, a, b):
    d, f = kini
    u, p = _arah(a, b)
    c.tube([p(1), p(6.5)], [1.1, .5], "metal", line=1); c.seg(p(1.5), p(5.5), "metal", 5); c.tube([p(.4, -1.2), p(.4, 1.2)], .6, "purple", line=0)
    q = (24 - a[0], a[1] + 1.5) if d < 2 else (a[0] - 4, a[1] + 3)
    r = (q[0] - u[0] * 6, q[1] + u[1] * 6) if d < 2 else (q[0] + u[0] * 6, q[1] + u[1] * 6)
    c.tube([q, r], [1.1, .5], "metal", line=1); c.seg(q, r, "metal", 5)


def t_kecapi(c, a, b):
    d, f = kini
    if d == 1:
        for s in (-1, 1): c.tube([(12 + s * 6, 21), (12 + s * 9.4, 21 - s)], 1.7, "redwood", line=1)
        return
    x = 12 if d == 0 else 14
    c.tube([(x - 8.6, 22.6), (x + 8.2, 20.6)], [2.2, 1.9], "redwood", line=1)
    c.seg((x - 7, 21.6), (x + 7, 19.8), "bone", 5); c.seg((x - 7, 22.8), (x + 7, 21), "bone", 4); c.px([(x - 8, 23), (x + 8, 20)], "gold", 4)
    if f == 5: c.px([(x + 3, 17), (x + 6, 15), (x - 4, 18)], "gold", 5)


def punggung(j, c, d, f):
    """Senjata saat tidak dipakai. a = ujung dekat bahu, b = ujung dekat pinggul."""
    y = 14 + ((0, -1, 0, -1)[f] if f < 4 else 0)
    a, b = [((18.5, y - 1), (6, y + 11)), ((6, y), (17.5, y + 11)), ((10, y), (5.5, y + 10)) if f != 7 else ((15, y - .5), (6, y + 4))][d]
    if d == 2 and f != 7 and j in ("tombak", "palu", "kecapi"): a = (7.5, y + 1)      # jangan menutupi muka
    u, p = _arah(b, a)
    n = math.hypot(a[0] - b[0], a[1] - b[1])
    if j == "golok": c.tube([p(0), p(n)], [1.9, 1.3], "cloth_r"); c.tube([p(n), p(n + 2)], .8, "wood", line=0); c.px([p(n + 2.6)], "gold", 4)
    elif j == "tombak": c.tube([p(-3), p(n + 2)], .8, "wood"); c.tube([p(n + 2), p(n + 6)], [1.4, .4], "metal", line=0); c.px([p(n + 1), p(n + 1, 1)], "cloth_r", 4)
    elif j == "palu": c.tube([p(-1), p(n)], .9, "wood"); c.tube([p(n, -2.6), p(n, 2.6)], 2.2, "metal"); c.px([p(n)], "gold", 4)
    elif j == "kipas": c.tube([p(1), p(7)], [1, 1.7], "teal"); c.px([p(1), p(0)], "gold", 4)
    elif j == "busur":
        c.tube([p(-1), p(n * .3, 3), p(n * .7, 3), p(n + 1)], [.6, 1, 1, .6], "redwood"); c.seg(p(-1), p(n + 1), "bone", 4)
    elif j == "belati":
        for t in (-1.6, 1.6): c.tube([p(2, t), p(6.5, t)], .9, "purple"); c.px([p(7.2, t)], "gold", 4)
    elif j == "kecapi": c.tube([p(-1), p(n + 2)], [2.6, 2.1], "redwood"); c.seg(p(0, -.6), p(n + 1, -.6), "bone", 4); c.px([p(n + 2)], "gold", 4)


TANGAN = {"golok": t_golok, "tombak": t_tombak, "palu": t_palu, "kipas": t_kipas, "busur": t_busur, "belati": t_belati, "kecapi": t_kecapi}


def pemain(j):
    im = np.zeros((96, 192, 4), np.uint8)
    mc.blade = lambda c, a, b, st: TANGAN[j](c, a, b)
    for d in range(3):
        for f in range(8):
            c = mc.C(24, 32); kini[:] = d, f
            sandang = f not in (4, 5, 6)
            if sandang and d == 0: punggung(j, c, d, f)      # di balik tubuh
            mc.human(c, d, f, dict(mc.PLAYER, sheath=False))
            if sandang and d: punggung(j, c, d, f)
            im[d * 32:d * 32 + 32, f * 24:f * 24 + 24] = c.out()
    return Image.fromarray(im)


if __name__ == "__main__":
    ik = {"%s%d" % (a, t): ikon(a, t) for a in JENIS for t in range(1, 6)}
    pl = {j: pemain(j) for j in TANGAN}
    if sys.argv[1:2] == ["--lembar"]:
        im = Image.new("RGB", (5 * 78 + 576, 7 * 292), (78, 122, 74))
        for i, a in enumerate(JENIS):
            for t in range(5): q = ik["%s%d" % (a, t + 1)].resize((72, 72), 0); im.paste(q, (t * 78 + 3, i * 292 + 3), q)
        for i, q in enumerate(pl.values()): q = q.resize((576, 288), 0); im.paste(q, (5 * 78, i * 292), q)
        im.save(sys.argv[2])
    else:
        for n, q in ik.items(): q.save(ART / ("ikon_%s.png" % n), optimize=True)
        for j, q in pl.items(): q.save(ART / ("player_%s.png" % j), optimize=True)
        print(len(ik), "ikon,", len(pl), "lembar pemain")
