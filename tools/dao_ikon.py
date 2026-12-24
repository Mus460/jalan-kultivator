"""Gambar pohon jurus (JURUS.md): python tools/dao_ikon.py [awalan nama ...]
python tools/dao_ikon.py --lembar out.png -> semua 3x berjajar, ikon lama di baris pertama.
dao_c_ cabang 32x32 | dao_j_ jurus, dao_a_ aksi, dao_s_ pemicu, dao_st_ status 24x24 | dao_b_ bingkai | dao_latar | dao_roh_"""
import sys
import numpy as np
from PIL import Image
from benua_barang import I
from palette import ART, RAMP, line_of

G, TAU = {}, 2 * np.pi
UNSUR = ["api", "es", "petir", "angin", "tanah"]
SENJATA = ["pedang", "golok", "tombak", "palu", "kipas", "busur", "belati", "kecapi"]
LAKU = ["tubuh", "langkah", "qi", "sukma", "ikatan"]


def d(*nama):
    def w(f):
        for n in nama: G["dao_" + n] = f
        return f
    return w


def lama(n):                                              # sel ikon lama dari icons.png
    k = 14 + UNSUR.index(n)
    return Image.open(ART / "icons.png").convert("RGBA").crop((k * 24, 0, k * 24 + 24, 24))


def tempel(f, im, x=0, y=0):
    q = np.array(im); h, w = q.shape[:2]; m = np.zeros_like(f.a); m[y:y + h, x:x + w] = q[..., 3] > 0
    p = np.zeros_like(f.px); p[y:y + h, x:x + w] = q[..., :3]
    f.rgb(m, p[m])


# ---------------------------------------------------------------- potongan bersama
def sumbu(a, b):                                          # (bagian panjang, geser tegak lurus px) -> titik
    a, b = np.array(a, float), np.array(b, float); u = b - a; n = np.array([-u[1], u[0]]) / np.hypot(*u)
    return lambda t, s=0: tuple(a + u * t + n * s)


def bilah(f, a, b, w=2.2, rp="metal", gagang="cloth_r"):
    P = sumbu(a, b)
    f.b([P(.26, -w), P(.84, -w), P(1.02), P(.84, w), P(.26, w)], rp, 3.8); f.g([P(.32), P(.9)], rp, 5)
    f.g([P(0), P(.24)], gagang, 3, 2); f.g([P(.26, -3.4), P(.26, 3.4)], "gold", 4, 1.8); f.dot(*map(round, P(0)), "gold", 4)


def pisau(f, a, b, rp="metal"):
    P = sumbu(a, b); f.isi([P(.35, -2), P(.8, -1.8), P(1), P(.8, 1.8), P(.35, 2)], rp, 4, 1.6, 1.4, garis=False, halus=False); f.g([P(0), P(.32)], "purple", 3, 2); f.g([P(.35, -2.4), P(.35, 2.4)], "gold", 4)


def panah(f, a, b, rp="metal", batang="wood"):
    P = sumbu(a, b); f.g([P(0), P(.85)], batang, 4); q = np.hypot(b[0] - a[0], b[1] - a[1])
    f.b([P(1 - 6 / q, -2.8), P(1), P(1 - 6 / q, 2.8)], rp, 4.2)
    for t in (.02, .12): f.g([P(t, -2), P(t + .08), P(t, 2)], "cloth_r", 4)


def runcing(f, a, b, w, rp, v=4, lebar=.55):               # bilah polos tanpa garis tepi: tetap terbaca walau kecil
    P = sumbu(a, b); f.isi([P(0), P(lebar, -w), P(1), P(lebar, w)], rp, v, 1.6, 1.2, garis=False, halus=False)


def sabit(f, x, y, r, dx, dy, rp, v=3.6, r2=None):         # bulan sabit: tebasan
    m = (np.hypot(f.X - x, f.Y - y) <= r) & (np.hypot(f.X - x - dx, f.Y - y - dy) > (r2 or r)); f.isi(m, rp, v, 1.6, 1.6)


def lidah(f, x, y, s, rp="fire"):                          # nyala api, alas di (x, y)
    for k, v in ((1, 2), (.68, 3.4), (.36, 5)):
        q = s * k; f.isi([(x - q * .42, y - q * .22), (x - q * .3, y - q * .62), (x + q * .06, y - q * 1.12, 1), (x + q * .3, y - q * .6), (x + q * .42, y - q * .2), (x, y + q * .04)], rp, v, 1.6, .7, garis=k == 1)


def kilat(f, pts, v=4, rp="bolt"): f.g(pts, rp, 1, 3.2); f.g(pts, rp, v, 1.5)
def tetes(f, x, y, s, rp): f.b([(x, y - s * 1.5, 1), (x + s * .8, y), (x + s * .5, y + s * .9), (x, y + s * 1.1), (x - s * .5, y + s * .9), (x - s * .8, y)], rp, 3.4, True); f.dot(round(x - s * .3), round(y), rp, 5)
def bintang(f, x, y, r, rp, v=4, n=4, dalam=.34, sudut=0): f.b([(x + np.sin(i * np.pi / n + sudut) * r * (1 if i % 2 == 0 else dalam), y - np.cos(i * np.pi / n + sudut) * r * (1 if i % 2 == 0 else dalam)) for i in range(2 * n)], rp, v, k=.8)
def hati(f, x, y, s, rp="cloth_r"): f.b([(x, y + s, 1), (x - s, y), (x - s * .9, y - s * .75), (x - s * .4, y - s * .9), (x, y - s * .4, 1), (x + s * .4, y - s * .9), (x + s * .9, y - s * .75), (x + s, y)], rp, 3.4, True)
def tameng(f, x, y, s, rp): f.b([(x - s, y - s), (x, y - s * 1.25), (x + s, y - s), (x + s * .9, y + s * .2), (x, y + s * 1.25), (x - s * .9, y + s * .2)], rp, 3.4)
def mata(f, x, y, r, rp): f.b([(x - r, y, 1), (x, y - r * .6), (x + r, y, 1), (x, y + r * .6)], "bone", 4.4, True); f.bola(x, y, r * .42, rp, 3.4); f.dot(x, y, "black", 0)


def arah(f, a, b, rp, v=4, w=2.0, k=3.4):                  # anak panah penunjuk
    P = sumbu(a, b); q = np.hypot(b[0] - a[0], b[1] - a[1]); f.g([P(0), P(1 - k / q)], rp, v, w); f.b([P(1 - (k + 1) / q, -k), P(1), P(1 - (k + 1) / q, k)], rp, v, k=.6)


def orang(f, x, y, s, rp, v=3.4):                          # sosok kecil, alas di (x, y)
    f.b([(x - s * .5, y), (x - s * .42, y - s * .62), (x, y - s * .85), (x + s * .42, y - s * .62), (x + s * .5, y)], rp, v, True); f.bola(x, y - s * 1.1, max(2.2, s * .27), "skin" if rp in ("blue", "white", "giok") else rp, v + .6)


def putar(f, x, y, r, rp, v=4, n=3, lilit=.55, w=2.0, dalam=.2):    # pusaran
    for i in range(n):
        a = i * TAU / n; t = np.linspace(dalam, 1, 6)
        f.g([(x + np.cos(a + q * TAU * lilit) * r * q, y + np.sin(a + q * TAU * lilit) * r * q) for q in t], rp, v, w, w * .5)


def tengkorak(f, x, y, s, rp="bone"):
    f.b([(x - s, y - s * .2), (x - s * .6, y - s), (x + s * .6, y - s), (x + s, y - s * .2), (x + s * .5, y + s * .4), (x + s * .45, y + s), (x - s * .45, y + s), (x - s * .5, y + s * .4)], rp, 3.8, True)
    for q in (-1, 1): f.bola(x + q * s * .42, y - s * .1, max(1.1, s * .26), "black", 1, k=0)
    f.dot(round(x), round(y + s * .5), "black", 0)


def nada(f, x, y, rp="gold", v=4): f.bola(x, y, 2, rp, v, 1.6, 0); f.g([(x + 1.6, y), (x + 1.6, y - 6), (x + 4, y - 4.6)], rp, v)


# ---------------------------------------------------------------- senjata dan laku: dipakai lambang cabang
def g_pedang(f): bilah(f, (4, 20), (21, 3), 2.2)
def g_golok(f):
    f.b([(8, 14), (13, 8), (16, 2), (21, 3, 1), (21, 9), (17, 14), (11, 18)], "metal", 3.4, True); f.g([(9, 15), (15, 9), (18, 4)], "metal", 5); f.g([(7, 13), (12, 18)], "gold", 4, 2.2); f.g([(3, 21), (8, 16)], "wood", 3, 2.6); f.g([(3, 21), (2, 18)], "cloth_r", 4)
def g_tombak(f):
    f.g([(2, 22), (16, 8)], "wood", 3, 2); f.b([(13, 7), (17, 4), (22, 1, 1), (20, 7), (17, 11)], "metal", 3.8); f.g([(15, 9), (21, 3)], "metal", 5)
    f.b([(12, 9), (15, 12), (13, 17), (11, 14), (8, 15), (10, 11)], "cloth_r", 3.6)
def g_palu(f):
    f.g([(3, 21), (14, 10)], "wood", 3, 2.6); f.b([(8, 7), (14, 1), (22, 9), (16, 15)], "stone", 3.4); f.b([(14, 1), (18, 1), (22, 5), (22, 9)], "stone", 4.6, k=.6); f.g([(11, 4), (19, 12)], "gold", 4, 1.6)
def g_kipas(f):
    a = np.linspace(-2.75, -.4, 9); f.b([(12, 20)] + [(12 + np.cos(q) * 11, 20 + np.sin(q) * 16) for q in a], "metal", 3.2)
    f.b([(12 + np.cos(q) * 11, 20 + np.sin(q) * 16) for q in a] + [(12 + np.cos(q) * 7, 20 + np.sin(q) * 10.5) for q in a[::-1]], "teal", 3.6)
    for q in a[1:-1:2]: f.g([(12, 20), (12 + np.cos(q) * 10, 20 + np.sin(q) * 14)], "metal", 1)
    f.bola(12, 20, 1.8, "gold", 4, k=0)
def g_busur(f):
    f.g([(5, 3), (19, 19)], "white", 4); f.g([(4, 3), (12, 2), (19, 6), (21, 12), (20, 20)], "wood", 1, 4, 3); f.g([(4, 3), (12, 2), (19, 6), (21, 12), (20, 20)], "wood", 4, 1.8); f.g([(17, 5), (19.5, 8)], "gold", 4, 2.6)
    panah(f, (4, 20), (20, 4))
def g_belati(f): pisau(f, (4, 21), (20, 3)); runcing(f, (17, 18), (2, 1), 3.4, "black", 0, .6); pisau(f, (20, 21), (4, 3))
def g_kecapi(f):
    f.b([(1, 15), (5, 10), (20, 3), (23, 7), (20, 12), (5, 20), (2, 19)], "redwood", 3, True)
    for q in (0, 1.8, 3.6): f.g([(5 + q * .4, 12.5 + q), (20 + q * .4, 5.5 + q)], "gold", 5)
    f.g([(5, 11), (8, 17)], "wood", 5); f.g([(18, 4), (21, 10)], "wood", 5); f.g([(4, 19), (4, 22)], "cloth_r", 4)
def g_tubuh(f):                                           # kepal
    f.b([(6, 13), (5, 6), (8, 3), (18, 3), (21, 7), (20, 14), (17, 17), (17, 22), (8, 22), (8, 17)], "skin", 3.4)
    for x in (9, 13, 17): f.g([(x, 4), (x, 9)], "skin", 1)
    f.b([(5, 9), (13, 9), (15, 12), (12, 14), (6, 13)], "skin", 4.2, k=.8); f.g([(8, 18), (17, 18)], "gold", 4, 2.4); f.g([(8, 21), (17, 21)], "cloth_r", 3, 2)
def g_langkah(f):                                         # sepatu bersayap
    f.b([(9, 6), (16, 6), (16, 14), (22, 18), (22, 21), (8, 21), (9, 14)], "blue", 3.4); f.rect(8, 20, 15, 2, "bone", 4); f.g([(9, 8), (16, 8)], "gold", 4, 1.6)
    for y, x in ((7, 1), (10, 2), (13, 4)): f.b([(10, y + 2), (x, y - 4, 1), (x + 2, y + 1), (9, y + 5)], "white", 4.2, k=.8)
def g_qi(f):
    f.bola(12, 12, 7, "qi", 3.4); putar(f, 12, 12, 6, "white", 5, 2, .5, 1.2); f.cincin(12, 12, 10.2, "qi", 4, .6, jeda=3)
def g_sukma(f):                                           # nyala roh bertengkorak
    f.b([(12, 0, 1), (17, 6), (21, 9), (21, 17), (16, 23), (8, 23), (3, 17), (4, 9), (8, 7)], "purple", 3, True); f.b([(12, 5), (17, 11), (16, 20), (8, 20), (6, 12)], "purple", 4.4, True, .5); tengkorak(f, 12, 14, 5)
def g_ikatan(f):                                          # dua gelang bertaut dan simpul merah
    f.cincin(8.5, 11, 5.6, "gold", 2, 1.7); f.cincin(8.5, 11, 5.6, "gold", 4, .7); f.cincin(15.5, 11, 5.6, "giok", 2, 1.7); f.cincin(15.5, 11, 5.6, "giok", 4, .7)
    f.g([(10.5, 6), (13.5, 9)], "gold", 4, 1.6); f.b([(9, 17), (12, 15), (15, 17), (12, 19)], "cloth_r", 4); f.g([(12, 19), (10, 23)], "cloth_r", 3, 1.6); f.g([(12, 19), (14, 23)], "cloth_r", 3, 1.6)
def g_gabungan(f):                                        # taiji lima unsur
    m = np.hypot(f.X - 12, f.Y - 12); a = np.arctan2(f.Y - 12, f.X - 12) + m * .3; f.isi(m < 6.6, "black", 2, 2, 1); f.put((m < 5.6) & (np.sin(a) > 0), "white", 5)
    for i, rp in enumerate(("fire", "ice", "bolt", "wind", "gold")): q = i * TAU / 5 - TAU / 4; f.bola(12 + np.cos(q) * 9.4, 12 + np.sin(q) * 9.4, 2.4, rp, 4, k=.6)


CAB = {**dict(zip(UNSUR, "fire ice purple teal sand".split())), **dict.fromkeys(SENJATA, "metal"), **dict(zip(LAKU, "cloth_r blue qi purple giok".split())), "gabungan": "gold"}


def cabang(n):
    f = I(); (tempel(f, lama(n)) if n in UNSUR else globals()["g_" + n](f))
    g = I.__new__(I); super(I, g).__init__(32, 32); r = np.hypot(g.X - 15.5, g.Y - 15.5)
    g.put(r < 16, "gold", 0); g.put(r < 15, "gold", np.where(g.X + g.Y < 31, 4, 2)); g.put(r < 13.4, "black", 0); g.put(r < 12.6, CAB[n], 1)
    k = np.array(line_of(RAMP[CAB[n]][1])); g.px[r < 10.6] = (k * .5 + np.array((14, 14, 34)) * .5).astype(np.uint8)
    for i in range(4): x, y = 15.5 + 14.6 * np.array((np.cos(i * TAU / 4), np.sin(i * TAU / 4))); g.bola(x, y, 1.9, CAB[n], 4, k=.5)
    tempel(g, im(f), 4, 4)
    return g


def im(f): return Image.fromarray(np.dstack([f.px, f.a.astype(np.uint8) * 255]), "RGBA")


# ---------------------------------------------------------------- jurus: menurut nama dan cara kerja di logic/jurus/aktif.gd
@d("j_api_a")
def _(f):                                                 # matahari jatuh ke segel
    f.cincin(12, 20, 10, "fire", 2, 1.6, 3); f.cincin(12, 20, 10, "fire", 4, .7, 3)
    for i in range(9): a = i * TAU / 9; runcing(f, (12 + np.cos(a) * 5, 9 + np.sin(a) * 5), (12 + np.cos(a) * 9, 9 + np.sin(a) * 9), 1.8, "fire", 3.4, .2)
    f.bola(12, 9, 6, "fire", 4); f.bola(12, 9, 3.4, "fire", 5, k=0)
@d("j_api_b")
def _(f):                                                 # api melompat berantai
    for q in ([(4, 19), (7, 11), (11, 15)], [(11, 15), (15, 5), (19, 10)]): f.g(q, "fire", 3, 1.8)
    for x, y, k in ((5, 22, 9), (12, 18, 10), (19, 12, 11)): lidah(f, x, y, k)
@d("j_api_c")
def _(f):                                                 # jubah nirwana: sayap burung api
    for q in (-1, 1):
        for i, (x, y) in enumerate(((11, 3), (10, 9), (7.5, 14))): f.b([(12 + q * 1.5, 9 + i * 2), (12 + q * x * .6, y - 1), (12 + q * x, y - 2, 1), (12 + q * x * .7, y + 4), (12 + q * 1.5, 14 + i)], "fire", 3 + i * .5, True)
    f.b([(12, 4), (15, 10), (13, 17), (15, 23, 1), (12, 20), (9, 23, 1), (11, 17), (9, 10)], "fire", 4.4); f.bola(12, 5, 2.6, "gold", 4); f.dot(12, 1, "fire", 4); f.dot(11, 5, "black", 0); f.dot(13, 5, "black", 0)
@d("j_es_a")
def _(f):                                                 # peti es
    f.b([(8, 1), (16, 1), (21, 8), (17, 23), (7, 23), (3, 8)], "ice", 2.6); orang(f, 12, 20, 11, "malam2", 2.4)
    f.g([(8, 2), (4, 8), (8, 21)], "ice", 5, 1.4); f.g([(15, 3), (19, 8), (17, 15)], "ice", 4); f.kil((6, 6), (19, 19))
@d("j_es_b")
def _(f):                                                 # badai salju
    for y, x in ((6, 20), (11, 23), (16, 18)): f.g([(1, y + 2), (10, y), (x - 3, y + 1), (x, y - 2), (x - 3, y - 4)], "ice", 3, 2.2, 1)
    for x, y in ((5, 3), (13, 14), (6, 20), (20, 20)): f.kil((x, y)); f.dot(x + 1, y + 1, "ice", 4); f.dot(x - 1, y - 1, "ice", 4)
@d("j_es_c")
def _(f):                                                 # cermin es hitam
    f.bola(12, 10, 9.6, "metal", 3); f.bola(12, 10, 7, "malam2", 2.6); f.g([(8, 12), (14, 5)], "ice", 5, 1.6); f.g([(11, 14), (17, 8)], "ice", 4)
    f.g([(12, 19), (12, 23)], "metal", 4, 3); f.kil((20, 19), (3, 19))
@d("j_petir_a")
def _(f):                                                 # ular petir
    q = [(3, 21), (9, 22), (12, 17), (6, 12), (9, 7), (16, 10), (19, 6)]; f.g(q, "bolt", 1, 5); f.g(q, "bolt", 3, 3); f.g(q, "bolt", 5, 1)
    f.b([(15, 5), (18, 1), (23, 3), (23, 7), (18, 9)], "bolt", 4); f.dot(20, 4, "cloth_r", 4); kilat(f, [(15, 14), (18, 16), (16, 19), (21, 22)], 5)
@d("j_petir_b")
def _(f):                                                 # tiang petir di atas segel
    f.cincin(12, 20, 10, "bolt", 2, 1.6, 3); f.cincin(12, 20, 10, "bolt", 4, .7, 3)
    f.b([(7, 0), (17, 0), (15, 10), (18, 10), (12, 21, 1), (6, 10), (9, 10)], "bolt", 3); f.b([(10, 0), (14, 0), (13, 11), (12, 17, 1), (11, 11)], "white", 5, k=0)
@d("j_petir_c")
def _(f):                                                 # melesat jadi kilat
    kilat(f, [(0, 20), (6, 15), (7, 19), (13, 13)], 5); kilat(f, [(1, 10), (6, 7), (8, 10), (13, 7)], 4)
    f.b([(12, 21), (14, 12), (17, 8), (21, 10), (20, 15), (23, 21), (17, 17)], "bolt", 3.6); f.bola(19, 5, 3, "white", 4.4)
@d("j_angin_a")
def _(f):                                                 # satu sabetan sangat jauh
    runcing(f, (0, 22), (24, 1), 4, "wind", 2, .72); runcing(f, (1, 21), (23, 2), 2, "wind", 5, .72)
    f.g([(2, 13), (11, 6)], "wind", 4, 1.4); f.g([(12, 20), (21, 12)], "wind", 4, 1.4)
@d("j_angin_b")
def _(f):                                                 # puting beliung
    for i, (y, r) in enumerate(((3, 10), (7, 8), (11, 6), (15, 4.4), (19, 3), (22, 1.6))): f.bola(12 + (i % 2) * 1.6 - .8, y, r, "wind", 3.2 - i * .1, max(1.2, r * .27), 1); f.g([(12 - r * .6, y - .3), (12 + r * .3, y + .4)], "wind", 5)
@d("j_angin_c")
def _(f):                                                 # burung walet
    f.b([(23, 5, 1), (18, 5), (15, 8), (9, 1), (1, 0, 1), (7, 6), (9, 11), (1, 16, 1), (7, 17), (3, 23, 1), (11, 18), (16, 13), (20, 9)], "malam2", 3.4); f.b([(19, 6), (17, 10), (12, 15), (14, 9)], "white", 4.4, k=.5)
    f.g([(14, 21), (19, 18), (23, 13)], "wind", 4, 1.6)
@d("j_tanah_a")
def _(f):                                                 # tempurung kura-kura
    f.bola(12, 13, 11, "sand", 2.4, 9.6); f.b([(8, 9), (16, 9), (19, 14), (15, 19), (9, 19), (5, 14)], "giok", 3)
    for a, b in (((8, 9), (6, 5)), ((16, 9), (18, 5)), ((19, 14), (23, 14)), ((5, 14), (1, 14)), ((9, 19), (7, 22)), ((15, 19), (17, 22))): f.g([a, b], "sand", 0, 1.4)
    f.g([(9, 10), (6, 14)], "giok", 5)
@d("j_tanah_b")
def _(f):                                                 # tanah retak dan berduri
    for a, b, c in ((1, 9, 5), (15, 8, 19), (6, 1, 12)): f.b([(a, 22), (c - 1, b, 1), (c + 5 if a == 6 else c + 4, 22)], "sand", 3); f.g([(c - 1, b + 2), (c - 2, 20)], "sand", 5)
    f.b([(0, 23), (4, 19), (9, 21), (14, 19), (20, 21), (23, 20), (24, 23)], "dirt", 3.4); f.g([(1, 22), (8, 21), (14, 22), (22, 21)], "lava", 4)
@d("j_tanah_c")
def _(f):                                                 # prajurit tanah liat
    f.b([(4, 23), (5, 12), (9, 10), (16, 10), (20, 12), (20, 23)], "brown", 3.4); f.b([(8, 4), (12, 2), (16, 4), (17, 10), (12, 12), (8, 10)], "sand", 3.4); f.bola(12, 2, 2, "brown", 3)
    f.rect(9, 7, 2, 1, "black", 0); f.rect(14, 7, 2, 1, "black", 0); f.g([(11, 10), (14, 10)], "brown", 1)
    for y in (14, 17, 20): f.g([(8, y), (17, y)], "brown", 1); f.g([(8, y + 1), (16, y + 1)], "brown", 5)
    f.g([(22, 1), (22, 23)], "wood", 4, 1.6); f.b([(20, 5), (22, 0), (24, 5)], "metal", 4)
@d("j_pedang_a")
def _(f): # kawanan pedang terbang
    for i in range(6): a = i * TAU / 6 - TAU / 4; c, s = np.cos(a), np.sin(a); P = sumbu((12 + c * 3, 12 + s * 3), (12 + c * 12, 12 + s * 12)); runcing(f, P(.2), P(1), 2, "metal", 4, .45); f.g([P(.28, -2.2), P(.28, 2.2)], "gold", 4)
    f.bola(12, 12, 2.6, "qi", 4)
@d("j_pedang_b")
def _(f):                                                 # tiga bulan, makin besar
    for x, y, r in ((7, 17, 6), (9, 13, 8.6), (11, 10, 11)): sabit(f, x, y, r, -3.4, 3.2, "qi", 3.8)
@d("j_golok_a")
def _(f): # tebasan berdarah
    sabit(f, 10, 13, 11, -5, 5, "cloth_r", 3.4); f.g([(8, 3), (15, 5), (19, 10), (20, 16)], "peach", 5, .8, 1.6)
    for x, y, s in ((8, 17, 3), (14, 20, 2)): tetes(f, x, y, s, "cloth_r")
@d("j_golok_b")
def _(f):                                                 # harimau menerkam
    f.b([(3, 8), (2, 1, 1), (8, 4), (16, 4), (22, 1, 1), (21, 8), (22, 15), (16, 22), (8, 22), (2, 15)], "fur_fox", 3.6)
    for q in ([(12, 4), (12, 9)], [(8, 5), (9, 8)], [(16, 5), (15, 8)], [(3, 12), (6, 13)], [(21, 12), (18, 13)], [(4, 16), (7, 16)], [(20, 16), (17, 16)]): f.g(q, "black", 1, 1.5)
    f.b([(7, 15), (12, 13), (17, 15), (15, 21), (9, 21)], "bone", 4.4); f.rect(6, 10, 3, 2, "gold", 5); f.rect(15, 10, 3, 2, "gold", 5); f.dot(8, 11, "black", 0); f.dot(15, 11, "black", 0); f.rect(11, 14, 3, 2, "cloth_r", 3); f.rect(9, 18, 7, 2, "cloth_r", 1); f.dot(9, 18, "white", 5); f.dot(15, 18, "white", 5)
@d("j_tombak_a")
def _(f):                                                 # tusukan menembus
    for y in (6, 18): f.g([(1, y), (12, y)], "wind", 4); f.g([(5, y + (2 if y < 12 else -2)), (15, y + (2 if y < 12 else -2))], "wind", 3)
    f.g([(0, 12), (15, 12)], "wood", 3, 2.4); f.b([(12, 9), (15, 12), (12, 15), (9, 14), (9, 10)], "cloth_r", 3.8); f.b([(14, 9), (18, 8), (24, 12), (18, 16), (14, 15)], "metal", 3.8); f.g([(15, 12), (22, 12)], "white", 5)
@d("j_tombak_b")
def _(f):                                                 # hutan tombak tertancap
    for x, y in ((4, 18), (20, 18), (12, 22)): f.g([(x, y - 17), (x, y - 5)], "wood", 4, 1.8); f.b([(x - 3, y - 6), (x + 3, y - 6), (x, y, 1)], "metal", 4.2); f.g([(x - 2, y - 9), (x + 2, y - 9)], "cloth_r", 4, 2.4)
    f.cincin(12, 19, 11, "sand", 3, .7, 3.6)
@d("j_palu_a")
def _(f):                                                 # hantaman retak
    f.g([(20, 1), (13, 10)], "wood", 3, 2.4); f.b([(4, 8), (17, 8), (17, 16), (4, 16)], "stone", 3.4); f.g([(8, 9), (8, 15)], "gold", 4, 1.6); f.g([(13, 9), (13, 15)], "gold", 4, 1.6)
    for q in ([(10, 18), (5, 19), (1, 22)], [(10, 18), (11, 23)], [(12, 18), (18, 19), (23, 22)]): f.g(q, "lava", 2, 2.4); f.g(q, "lava", 4)
@d("j_palu_b")
def _(f):                                                 # batu menggelinding
    f.bola(14, 11, 9.4, "stone", 3); putar(f, 14, 11, 6.6, "stone", 1, 2, .4, 1.6); f.g([(9, 5), (14, 3)], "stone", 5, 1.6)
    for y, x in ((6, 3), (11, 3), (16, 5)): f.g([(0, y), (x, y)], "wind", 4)
    f.b([(0, 23), (5, 20), (10, 21), (18, 20), (24, 22), (24, 24), (0, 24)], "dirt", 3.4)
@d("j_kipas_a")
def _(f):                                                 # kipas cermin bulan
    f.bola(12, 9, 8.4, "white", 4); f.bola(12, 9, 5.6, "ice", 3.6, k=.6)
    a = np.linspace(-3, -.14, 8); f.b([(12, 22)] + [(12 + np.cos(q) * 11.6, 22 + np.sin(q) * 11) for q in a], "teal", 3.2)
    for q in a[1:-1]: f.g([(12, 22), (12 + np.cos(q) * 10, 22 + np.sin(q) * 9.4)], "metal", 4)
    f.bola(12, 21.4, 1.8, "gold", 4, k=0)
@d("j_kipas_b")
def _(f):                                                 # kibasan membawa bara
    a = np.linspace(-1.9, .1, 6); c = [(3 + np.cos(q) * 12, 20 + np.sin(q) * 13) for q in a]; f.b([(3, 21)] + c, "teal", 3.4)
    for x, y in c[1:-1]: f.g([(3, 21), (x, y)], "metal", 4)
    f.g([(12, 4), (16, 2), (20, 3)], "wind", 4, 1.8); lidah(f, 20, 10, 7); f.g([(16, 12), (21, 11), (23, 14), (21, 16)], "wind", 4, 1.8); lidah(f, 19, 23, 6)
@d("j_busur_a")
def _(f):                                                 # panah penjatuh matahari
    for i in range(8): a = i * TAU / 8; f.g([(15 + np.cos(a) * 6, 9 + np.sin(a) * 6), (15 + np.cos(a) * 8.6, 9 + np.sin(a) * 8.6)], "fire", 4, 1.6)
    f.bola(15, 9, 6, "fire", 3.6); runcing(f, (0, 24), (23, 1), 3, "gold", 2, .8); runcing(f, (1, 23), (22, 2), 1.5, "white", 5, .8)
@d("j_busur_b")
def _(f): # hujan panah
    for x, y in ((5, 16), (12, 22), (19, 15)): f.g([(x, y - 14), (x, y - 4)], "wood", 4, 1.6); f.b([(x - 3, y - 6), (x + 3, y - 6), (x, y, 1)], "metal", 4); f.g([(x - 2, y - 15), (x, y - 12), (x + 2, y - 15)], "cloth_r", 4, 1.4)
@d("j_belati_a")
def _(f): f.b([(4, 23), (5, 12), (8, 8), (12, 6), (16, 8), (19, 12), (20, 23)], "malam2", 2.6, True); f.b([(7, 13), (12, 9), (17, 13), (12, 16)], "black", 1, True, 0); f.dot(10, 13, "cloth_r", 5); f.dot(14, 13, "cloth_r", 5); sabit(f, 8, 15, 9, -2, 2, "metal", 4.4); sabit(f, 16, 15, 9, 2, 2, "metal", 4.4)
@d("j_belati_b")
def _(f):                                                 # kipas pisau beracun
    for q in (-1.05, -.52, 0, .52, 1.05): pisau(f, (12 + np.sin(q) * 5, 23 - np.cos(q) * 5), (12 + np.sin(q) * 21, 23 - np.cos(q) * 21), "daun")
@d("j_kecapi_a")
def _(f):                                                 # gelombang nada
    for r in (6, 11, 16, 21): f.cincin(1, 22, r, "gold" if r % 2 == 0 else "madu", 4, 1.2 if r < 12 else .8)
    nada(f, 13, 11, "white", 5); nada(f, 4, 6, "gold"); nada(f, 17, 21, "gold")
@d("j_kecapi_b")
def _(f):                                                 # senar pelindung
    f.bola(12, 14, 10.6, "malam2", 2.4, 11); f.cincin(12, 14, 10.6, "gold", 4, .7, 11)
    for x in (-7, -3.5, 0, 3.5, 7): f.g([(12 + x, 21), (12 + x * .75, 12), (12, 4)], "gold", 5 if x == 0 else 4)
    f.rect(0, 20, 24, 3, "redwood", 3); f.rect(1, 20, 22, 1, "redwood", 5)
@d("j_tubuh_a")
def _(f):                                                 # tapak Vajra emas
    for x, y, h in ((7, 9, 7), (10.5, 7, 7), (14, 7, 7), (17.5, 9, 6)): f.b([(x - 1.9, y + 5), (x - 1.7, y - h + 1), (x, y - h), (x + 1.7, y - h + 1), (x + 1.9, y + 5)], "gold", 3.4)
    f.b([(5, 12), (19, 12), (18, 19), (15, 23), (9, 23), (6, 19)], "gold", 3.2, True); f.b([(6, 19), (1, 14), (2, 11), (7, 14)], "gold", 3.6, True); f.cincin(12, 16, 3, "cloth_r", 3)
@d("j_langkah_a")
def _(f):                                                 # bayangan melesat
    for x, rp, v in ((4, "malam2", 2.4), (10, "blue", 2.8), (17, "white", 4)): f.b([(x - 4, 22), (x - 1, 14), (x, 8), (x + 4, 8), (x + 4, 14), (x + 5, 22), (x + 1, 17)], rp, v); f.bola(x + 2.6, 5, 2.7, rp, v + .5)
@d("j_qi_a")
def _(f):                                                 # Qi meledak dari dantian
    for i in range(10): a = i * TAU / 10; runcing(f, (12 + np.cos(a) * 5, 12 + np.sin(a) * 5), (12 + np.cos(a) * 12, 12 + np.sin(a) * 12), 1.7, "qi", 3 + i % 2, .4)
    f.cincin(12, 12, 7.4, "qi", 5, .7); f.bola(12, 12, 4.6, "qi", 4); f.bola(12, 12, 2, "white", 5, k=0)
@d("j_sukma_a")
def _(f):                                                 # lingkaran lentera biru
    f.cincin(12, 13, 8.4, "purple", 3, .7)
    for i in range(5): a = i * TAU / 5 - TAU / 4; x, y = 12 + np.cos(a) * 8.4, 13 + np.sin(a) * 8.4; f.b([(x - 1.6, y - 3), (x + 1.6, y - 3), (x + 2.8, y), (x + 1.6, y + 3), (x - 1.6, y + 3), (x - 2.8, y)], "ice", 3.8); f.dot(round(x), round(y), "white", 5); f.dot(round(x), round(y) - 4, "gold", 4)
@d("j_ikatan_a")
def _(f):                                                 # formasi napas bersama
    f.bola(12, 17, 11.4, "teal", 1.6, 6); f.cincin(12, 17, 10, "giok", 4, .7, 5); f.g([(5, 15), (19, 15), (12, 21), (5, 15)], "giok", 3)
    orang(f, 12, 13, 8.4, "white", 4); orang(f, 5, 20, 8.4, "blue", 3.8); orang(f, 19, 20, 8.4, "giok", 3.8)


# ---------------------------------------------------------------- aksi
@d("a_ledak")
def _(f): bintang(f, 12, 12, 11.6, "fire", 2.6, 8, .62); bintang(f, 12, 12, 8, "fire", 4, 8, .6, .2); f.bola(12, 12, 3.2, "white", 5, k=0)
@d("a_peluru")
def _(f):
    for x, y, s in ((9, 6, 3), (17, 12, 4), (9, 18, 3)): f.b([(x, y - s), (x - s * 2.6, y, 1), (x, y + s)], "qi", 3); f.bola(x, y, s, "qi", 4)
@d("a_petir")
def _(f): tempel(f, lama("petir"), 0, -0); f.cincin(12, 21, 9, "bolt", 3, .6, 2.4)
@d("a_medan")
def _(f):                                                 # tanah menyala
    f.bola(12, 18, 11, "volcano", 3, 4.6); f.cincin(12, 18, 9, "lava", 4, .7, 3.4)
    for x, y, s in ((6, 18, 9), (18, 18, 9), (12, 20, 14)): lidah(f, x, y, s)
@d("a_status")
def _(f): f.b([(5, 2), (19, 2), (19, 22), (12, 19), (5, 22)], "gold", 3.6); f.b([(12, 5), (16, 9), (12, 16), (8, 9)], "cloth_r", 3); f.g([(12, 6), (12, 14)], "cloth_r", 5)      # jimat tertempel
@d("a_sebar")
def _(f):
    for i in range(5): a = i * TAU / 5 - TAU / 4; x, y = 12 + np.cos(a) * 9, 12 + np.sin(a) * 9; f.g([(12, 12), (x, y)], "daun", 3, 1.5); f.bola(x, y, 2.6, "daun", 3.6)
    f.bola(12, 12, 4, "daun", 4)
@d("a_pulih")
def _(f): hati(f, 12, 13, 10); f.rect(10, 7, 4, 11, "white", 5); f.rect(7, 10, 10, 4, "white", 5)
@d("a_perisai")
def _(f): tameng(f, 12, 11.5, 9, "gold"); tameng(f, 12, 11.5, 6.4, "qi"); f.g([(12, 5), (12, 18)], "qi", 5)
@d("a_tumpuk")
def _(f):
    for i, y in enumerate((18, 13, 8)): f.b([(2, y), (12, y - 5), (22, y), (12, y + 5)], "giok", 2.6 + i * .8)
@d("a_habiskan")
def _(f):                                                 # guci pecah melepas simpanan
    bintang(f, 12, 8, 8, "gold", 4, 6, .4); f.b([(3, 13), (8, 15), (11, 12), (14, 15), (21, 12), (19, 20), (15, 23), (8, 23), (5, 20)], "giok", 3); f.g([(11, 14), (13, 18), (11, 21)], "giok", 0)
@d("a_kuat")
def _(f): arah(f, (12, 23), (12, 1), "gold", 4, 5, 7); arah(f, (4, 22), (4, 11), "cloth_r", 4, 2, 3.4); arah(f, (20, 22), (20, 11), "cloth_r", 4, 2, 3.4)
@d("a_kebal")
def _(f): f.cincin(12, 12, 10.4, "white", 5, .7); f.bola(12, 12, 9, "gold", 2.4); orang(f, 12, 19, 10, "white", 4.4)
@d("a_kurangi_jeda")
def _(f): f.bola(11, 12, 9.4, "gold", 3); f.bola(11, 12, 7, "bone", 4.4, k=.5); f.g([(11, 12), (11, 7)], "black", 1, 1.4); f.g([(11, 12), (15, 12)], "cloth_r", 3, 1.4); arah(f, (20, 23), (20, 13), "giok", 4, 2.4, 3.6)
@d("a_rapal")
def _(f):                                                 # gulungan bersinar
    f.b([(5, 4), (19, 4), (19, 20), (5, 20)], "bone", 4); f.rect(3, 2, 18, 4, "wood", 3); f.rect(3, 19, 18, 4, "wood", 3); bintang(f, 12, 12, 6, "qi", 4)
@d("a_tarik")
def _(f):
    for a, b in (((1, 1), (8, 8)), ((23, 1), (16, 8)), ((1, 23), (8, 16)), ((23, 23), (16, 16))): arah(f, a, b, "purple", 4, 2, 3.4)
    f.bola(12, 12, 3.4, "purple", 3)
@d("a_dorong")
def _(f):
    for a, b in (((8, 8), (1, 1)), ((16, 8), (23, 1)), ((8, 16), (1, 23)), ((16, 16), (23, 23))): arah(f, a, b, "wind", 4, 2, 3.8)
    f.bola(12, 12, 3.4, "wind", 4)
@d("a_bayangan")
def _(f): orang(f, 6, 21, 12, "malam2", 2.4); orang(f, 18, 21, 12, "malam2", 2.4); orang(f, 12, 23, 15, "blue", 3.6)
@d("a_panggil")
def _(f):                                                 # roh keluar dari lingkar panggil
    f.bola(12, 19, 11, "malam2", 2, 4); f.cincin(12, 19, 10, "gold", 4, .7, 3.4); f.b([(8, 19), (5, 11), (7, 3, 1), (10, 6), (14, 6), (17, 3, 1), (19, 11), (16, 19), (12, 16)], "qi", 3.6); f.rect(9, 9, 2, 2, "white", 5); f.rect(14, 9, 2, 2, "white", 5); f.dot(12, 13, "qi", 0)
@d("a_teleport")
def _(f): # keluar dari gerbang di belakang sasaran
    f.bola(17, 12, 6.4, "purple", 2, 10.6); f.bola(17, 12, 4.4, "purple", 4.4, 8.4, .4); orang(f, 17, 20, 9.4, "malam2", 2.4)
    f.g([(2, 16), (6, 13), (10, 12)], "purple", 4, 1.6); f.g([(1, 8), (5, 8), (10, 9)], "purple", 5); f.g([(3, 21), (7, 18), (10, 16)], "purple", 5)
@d("a_lompat_waktu")
def _(f):                                                 # jam pasir
    f.b([(6, 3), (18, 3), (17, 8), (13, 12), (17, 16), (18, 21), (6, 21), (7, 16), (11, 12), (7, 8)], "ice", 3.8); f.b([(8, 7), (16, 7), (12, 11)], "gold", 4, k=.5); f.b([(7, 20), (12, 15), (17, 20)], "gold", 4, k=.5); f.rect(4, 1, 16, 3, "wood", 3); f.rect(4, 20, 16, 3, "wood", 3)
@d("a_eksekusi")
def _(f): tengkorak(f, 12, 9, 7.4); bilah(f, (3, 23), (22, 13), 1.6)
@d("a_kutuk")
def _(f): f.b([(3, 7), (8, 1, 1), (9, 5), (15, 5), (16, 1, 1), (21, 7), (19, 16), (12, 23), (5, 16)], "purple", 2.6, True); f.b([(6, 9), (11, 12), (7, 13)], "cloth_r", 5, k=0); f.b([(18, 9), (13, 12), (17, 13)], "cloth_r", 5, k=0); f.g([(8, 17), (10, 16), (12, 17), (14, 16), (16, 17)], "black", 0, 1.4)
@d("a_tukar")
def _(f): tetes(f, 6, 13, 5, "cloth_r"); tetes(f, 18, 13, 5, "qi"); f.g([(6, 3), (12, 1), (17, 3)], "gold", 4, 1.5); f.b([(15, 1), (20, 5), (14, 5)], "gold", 4); f.g([(18, 21), (12, 23), (7, 21)], "gold", 4, 1.5); f.b([(9, 23), (4, 19), (10, 19)], "gold", 4)
@d("a_pantulkan")
def _(f): tameng(f, 6.5, 12, 6.4, "metal"); f.g([(23, 3), (13, 11)], "fire", 4, 2); arah(f, (13, 13), (23, 21), "fire", 4, 2, 3.8); bintang(f, 13, 12, 4.4, "white", 5)
@d("a_jatuhkan")
def _(f):                                                 # kantong dan koin
    f.b([(8, 5), (14, 5), (19, 13), (17, 21), (5, 21), (3, 13)], "brown", 3.2, True); f.b([(8, 1), (14, 1), (13, 6), (9, 6)], "brown", 4); f.g([(8, 6), (14, 6)], "gold", 4, 1.6)
    for x, y in ((18, 18), (12, 20)): f.bola(x, y, 3.6, "gold", 4); f.rect(x - 1, y - 1, 2, 2, "gold", 1)
@d("a_ulang_tebas")
def _(f): # dua tebasan beruntun
    sabit(f, 6, 10, 9, -4.4, 3.8, "metal", 3.4); sabit(f, 12, 14, 10.6, -5, 4.4, "qi", 4)
@d("a_angka")
def _(f): f.b([(12, 1), (23, 12), (12, 23), (1, 12)], "gold", 2.6); f.b([(12, 5), (19, 12), (12, 19), (5, 12)], "malam2", 2, k=.6); f.rect(11, 8, 2, 8, "gold", 5); f.rect(8, 11, 8, 2, "gold", 5)
@d("a_bentuk")
def _(f): f.bola(6, 12, 4.6, "qi", 4); arah(f, (11, 10), (21, 3), "gold", 4, 1.6, 3.2); arah(f, (12, 12), (23, 12), "gold", 4, 1.6, 3.2); arah(f, (11, 14), (21, 21), "gold", 4, 1.6, 3.2)
@d("a_larang")
def _(f): bilah(f, (5, 19), (19, 5), 1.8); f.cincin(12, 12, 10, "cloth_r", 1, 1.9); f.cincin(12, 12, 10, "cloth_r", 4, 1); f.g([(5, 5), (19, 19)], "cloth_r", 1, 4); f.g([(5, 5), (19, 19)], "cloth_r", 4, 2)


# ---------------------------------------------------------------- pemicu
@d("s_kena")
def _(f): bintang(f, 15, 9, 8.4, "gold", 4, 6, .45); bilah(f, (1, 23), (15, 9), 1.8)
@d("s_krit")
def _(f): bintang(f, 12, 12, 12, "cloth_r", 3, 4, .4); bintang(f, 12, 12, 9, "gold", 4, 4, .36, np.pi / 4); f.bola(12, 12, 2.4, "white", 5, k=0)
@d("s_bunuh")
def _(f): tengkorak(f, 12, 11, 9)
@d("s_tebas3")
def _(f): # pukulan ketiga paling terang
    for i, v in enumerate((3, 4, 4)): runcing(f, (2 + i * 6, 22), (9 + i * 6.4, 1), 2 + i * .5, "gold" if i == 2 else "metal", v - (i == 0), .5)
@d("s_rapal")
def _(f): f.cincin(12, 12, 10.4, "qi", 4, .7); f.cincin(12, 12, 8, "qi", 3, .5, jeda=6); bintang(f, 12, 12, 7, "qi", 4, 5, .45)
@d("s_hindar")
def _(f): orang(f, 16, 21, 13, "blue", 3.8); [f.g([(1, y), (x, y)], "wind", 4, 1.4) for y, x in ((8, 9), (13, 8), (18, 9))]
@d("s_hindar_tepat")
def _(f): orang(f, 8, 21, 12, "blue", 3.8); panah(f, (22, 23), (15, 2)); bintang(f, 14, 14, 4.4, "gold", 5)
@d("s_luka")
def _(f): hati(f, 12, 12, 10); f.g([(13, 4), (10, 9), (14, 13), (11, 20)], "cloth_r", 0, 2.4); f.g([(3, 21), (21, 3)], "white", 5, 1.2)
@d("s_sekarat")
def _(f): hati(f, 12, 12, 10, "black"); m = f.a & (f.Y > 14); f.put(m, "cloth_r", np.where(f.Y < 16, 5, 3)); f.g([(1, 11), (7, 11), (9, 7), (12, 15), (14, 11), (23, 11)], "white", 5, 1.2)
@d("s_status")
def _(f):
    for x, y, rp in ((7, 8, "fire"), (17, 8, "ice"), (12, 17, "daun")): f.bola(x, y, 5.4, rp, 3.4)
@d("s_pecah_beku")
def _(f):
    for x, y in ((3, 3), (12, 0), (21, 4), (22, 14), (17, 22), (6, 22), (1, 13)): P = sumbu((12, 12), (x, y)); f.b([P(.32), P(.62, -2.6), P(1), P(.62, 2.6)], "ice", 3.8)
    f.bola(12, 12, 2, "white", 5, k=0)
@d("s_tangkis")
def _(f): bilah(f, (3, 22), (18, 3), 1.7); bilah(f, (21, 22), (6, 3), 1.7); bintang(f, 12, 10.5, 5.4, "gold", 5)
@d("s_detik")
def _(f): f.bola(12, 12, 11, "gold", 3); f.bola(12, 12, 8.6, "bone", 4.4, k=.5); [f.dot(12 + x, 12 + y, "black", 0) for x, y in ((0, -7), (7, 0), (0, 7), (-7, 0))]; f.g([(12, 12), (12, 6)], "black", 1, 1.5); f.g([(12, 12), (16, 14)], "cloth_r", 3, 1.5)
@d("s_mulai")
def _(f):                                                 # genderang perang
    f.b([(3, 8), (21, 8), (20, 19), (16, 22), (8, 22), (4, 19)], "redwood", 3.2); f.bola(12, 8, 9.4, "bone", 4.4, 3.8); [f.dot(x, 13, "gold", 5) for x in range(5, 21, 3)]; f.g([(1, 1), (10, 7)], "wood", 4, 2); f.g([(23, 1), (14, 7)], "wood", 4, 2)
@d("s_bos_mulai")
def _(f): f.b([(3, 9), (2, 1, 1), (7, 5), (12, 1, 1), (17, 5), (22, 1, 1), (21, 9)], "gold", 3.6); tengkorak(f, 12, 15, 7.6)
@d("s_semedi_usai")
def _(f): f.cincin(12, 8, 8, "gold", 4, .7); f.b([(2, 21), (6, 17), (9, 11), (15, 11), (18, 17), (22, 21), (12, 23)], "white", 3.8, True); f.bola(12, 7, 3.6, "skin", 4); f.bola(12, 3.6, 1.6, "hair", 3); f.bola(12, 17, 1.8, "qi", 5)
@d("s_murid_tumbang")
def _(f): f.b([(2, 18), (8, 15), (17, 16), (18, 21), (3, 22)], "giok", 3.2, True); f.bola(20, 18, 3, "skin", 4); f.b([(12, 1), (15, 5), (13, 12), (11, 12), (9, 5)], "qi", 4, True); f.g([(5, 6), (5, 11)], "qi", 3); f.g([(19, 6), (19, 11)], "qi", 3)
@d("s_naik_tahap")
def _(f): [f.b([(1 + i * 7, 23), (1 + i * 7, 19 - i * 5), (8 + i * 7, 19 - i * 5), (8 + i * 7, 23)], "gold", 2.8 + i * .6) for i in range(3)]; bintang(f, 7, 6, 6, "white", 5)
@d("s_pil")
def _(f): f.bola(12, 13, 8.6, "cloth_r", 3.6); putar(f, 12, 13, 6.6, "gold", 5, 2, .5, 1.4); f.g([(6, 3), (8, 1)], "smoke", 4, 1.4); f.g([(12, 3), (13, 0)], "smoke", 5, 1.4); f.g([(18, 4), (19, 1)], "smoke", 4, 1.4)


# ---------------------------------------------------------------- status baru
@d("st_racun")
def _(f): tetes(f, 12, 13, 9, "daun"); tengkorak(f, 12, 15, 4)
@d("st_luka")
def _(f): # tiga cakaran
    for x in (5, 11, 17): runcing(f, (x + 4, 1), (x - 2, 20), 2.6, "cloth_r", 2.6); runcing(f, (x + 3.4, 3), (x - 1, 17), 1.3, "cloth_r", 5)
    tetes(f, 18, 20, 2.4, "cloth_r")
@d("st_rapuh")
def _(f): tameng(f, 12, 11.5, 9.4, "grey"); f.g([(14, 1), (10, 8), (15, 12), (11, 22)], "black", 0, 2.6); f.g([(10, 8), (4, 10)], "black", 0, 1.4); f.g([(15, 12), (20, 14)], "black", 0, 1.4)
@d("st_lamban")
def _(f):                                                 # siput
    f.b([(1, 20), (4, 17), (15, 18), (18, 11), (22, 11), (22, 17), (19, 22), (3, 22)], "sand", 3.4, True); f.bola(10, 12, 7.6, "blue", 3.4); putar(f, 10, 12, 6, "blue", 5, 1, 1.4, 1.3); f.g([(19, 11), (18, 6)], "sand", 4); f.g([(21, 11), (23, 6)], "sand", 4)
@d("st_takut")
def _(f): f.b([(12, 2), (19, 5), (20, 14), (17, 22), (7, 22), (4, 14), (5, 5)], "ice", 3, True); [f.bola(x, 10, 2.6, "white", 5, k=0) for x in (8.5, 15.5)]; f.dot(8, 10, "black", 0); f.dot(16, 10, "black", 0); f.bola(12, 17, 2.6, "black", 1, 3, 0); [f.g([(x, 6), (x, 9)], "white", 5) for x in (1, 22)]
@d("st_tanda")
def _(f): f.cincin(12, 12, 8, "cloth_r", 1, 1.8); f.cincin(12, 12, 8, "cloth_r", 4, .9); [f.g(q, "cloth_r", 5, 1.8) for q in ([(12, 0), (12, 6)], [(12, 18), (12, 23)], [(0, 12), (6, 12)], [(18, 12), (23, 12)])]; f.bola(12, 12, 2.4, "gold", 5)
@d("st_bungkam")
def _(f): f.bola(12, 12, 10.6, "skin", 3.6); f.g([(6, 8), (9, 9)], "hair", 0, 1.6); f.g([(18, 8), (15, 9)], "hair", 0, 1.6); f.b([(4, 13), (20, 12), (20, 17), (5, 19)], "gold", 4, k=.8); f.g([(8, 15), (16, 15)], "cloth_r", 3, 1.8); f.g([(12, 13), (12, 18)], "cloth_r", 3, 1.4)


for _n in UNSUR: G["dao_j_" + _n] = lambda n=_n: lama(n)
for _n in CAB: G["dao_c_" + _n] = lambda n=_n: cabang(n)


# ---------------------------------------------------------------- bingkai simpul: bagian dalam gelap supaya ikon terbaca
def bingkai(jenis, keadaan):
    s = {"kecil": 28, "besar": 36, "jurus": 40, "dao": 52, "gabungan": 44}[jenis]
    f = I.__new__(I); super(I, f).__init__(s, s); c = (s - 1) / 2; x, y = np.abs(f.X - c), np.abs(f.Y - c); r = np.hypot(x, y); a = np.arctan2(f.Y - c, f.X - c)
    q = {"kecil": r, "besar": np.maximum(np.maximum(x, y), (x + y) * .74), "jurus": np.maximum(np.maximum(x, y), (x + y) * .6), "dao": r / (.86 + .14 * np.abs(np.cos(a * 4))), "gabungan": np.minimum(np.maximum(x, y) * 1.17, (x + y) * .82)}[jenis]
    R = c + .4; rp, isi, tepi = {"kunci": ("grey", (24, 24, 38), 0), "bisa": ("giok", (18, 34, 48), 1), "buka": ("gold", (34, 36, 74), 2)}[keadaan]
    t = 3 if jenis in ("kecil", "besar") else 4
    f.put(q <= R, rp, 0); f.put(q <= R - 1, rp, np.where(f.X + f.Y < s - 1, 4, 2) - 0); f.put(q <= R - t + 1, rp, 0); k = q <= R - t; f.px[k] = isi
    if tepi:                                              # cahaya dalam bertingkat di tepi isi
        for i in range(2 * tepi): f.px[k & (q > R - t - 1 - i) & (q <= R - t - i)] = (np.array(RAMP[rp][2]) * (.75 - i * .16) + np.array(isi) * (.25 + i * .16)).astype(np.uint8)
    sudut = {"kecil": 0, "besar": 4, "jurus": 4, "dao": 8, "gabungan": 4}[jenis]
    for i in range(sudut):
        b = i * TAU / sudut + (TAU / 8 if jenis == "jurus" else 0); p = R - 1.8 if jenis != "jurus" else R * 1.17 - 2
        f.bola(c + np.cos(b) * p, c + np.sin(b) * p, 2.4 if s > 40 else 2, {"kunci": "stone", "bisa": "qi", "buka": "cloth_r" if jenis == "dao" else "gold"}[keadaan], 3 + tepi * .7, k=.8)
    return f


for _j in ("kecil", "besar", "jurus", "dao", "gabungan"):
    for _k in ("kunci", "bisa", "buka"): G["dao_b_%s_%s" % (_j, _k)] = lambda j=_j, k=_k: bingkai(j, k)


def latar(n=256):
    """Langit malam; semua gelombang berkala n supaya mulus bila diulang."""
    rng = np.random.default_rng(7); Y, X = np.mgrid[0:n, 0:n] / n * TAU; v = np.zeros((n, n))
    for _ in range(26):
        k = rng.integers(-5, 6, 2)
        if k.any(): v += np.sin(k[0] * X + k[1] * Y + rng.uniform(0, TAU)) / np.hypot(*k)
    bay = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16; bay = np.tile(bay, (n // 4, n // 4))
    v = (v - v.min()) / np.ptp(v); C = np.array([(11, 12, 28), (14, 16, 38), (19, 20, 50), (26, 25, 62)]); out = C[np.clip((v * 3.2 + bay * .8 - .3).astype(int), 0, 3)]
    w = np.sin(X + 1.1 * np.sin(Y) + .5 * np.sin(2 * Y + X)) + .8 * np.sin(2 * Y + 1.2 * np.sin(X + 1)); g = np.hypot(*[(np.roll(w, -1, i) - np.roll(w, 1, i)) / 2 for i in (0, 1)]) + 1e-3; q = np.abs(w) / g    # jarak piksel ke nadi
    alir = np.sin(3 * X - 2 * Y) > -.35
    out[(q < 3.2) & (bay < .4)] = (20, 30, 62); out[q < 1.1] = (24, 46, 82); out[(q < .55) & alir] = (34, 76, 106)
    for i in range(150):
        y, x = rng.integers(0, n, 2); out[y, x] = [(70, 74, 124), (120, 126, 178), (206, 210, 236)][i % 3]
        if i % 25 == 2:
            for a, b in ((0, 1), (1, 0), (0, -1), (-1, 0)): out[(y + a) % n, (x + b) % n] = (92, 100, 160)
    return Image.fromarray(out.astype(np.uint8), "RGB")


G["dao_latar"] = latar


# ---------------------------------------------------------------- roh panggilan: lembar mendatar menghadap kanan
def roh_dari(nama, rp, geser=.0):
    """Sprit lama diwarnai ulang menurut terangnya; garis tepi ikut warna roh."""
    q = np.array(Image.open(ART / (nama + ".png")).convert("RGBA")); t = q[..., :3] @ np.array((.3, .59, .11)) / 255
    q[..., :3] = np.array(RAMP[rp])[np.clip((t * 6.4 + geser).astype(int), 0, 5)]
    return Image.fromarray(q, "RGBA")


def lembar(w, h, n, gambar):
    im_ = Image.new("RGBA", (w * n, h))
    for i in range(n): f = I.__new__(I); super(I, f).__init__(w, h); gambar(f, i); im_.paste(im(f), (i * w, 0))
    return im_


def naga(f, i):
    p = i * TAU / 4; T = np.linspace(0, 1, 40); bx = 3 + T * 27; by = 13 + np.sin(T * 7.5 - p) * (5.4 - T * 2.4)
    r = np.interp(T, [0, .15, .6, 1], [.8, 2, 3.4, 2.8]); m = np.zeros_like(f.a); perut = m.copy()
    for x, y, q in zip(bx, by, r): m |= (f.X - x) ** 2 + (f.Y - y) ** 2 <= q * q; perut |= (np.abs(f.X - x) < 1) & (f.Y > y + q * .35) & (f.Y < y + q)
    for k in range(5, 36, 5): f.b([(bx[k] - 2.4, by[k] - r[k] + 1), (bx[k] - 2, by[k] - r[k] - 2.6, 1), (bx[k] + 1.6, by[k] - r[k] + 1)], "cloth_r", 4)
    f.b([(5, by[2]), (0, by[2] - 4, 1), (2, by[2]), (0, by[2] + 4, 1)], "cloth_r", 3.6)
    f.isi(m, "scale_n", 3.4, 1.6, 2.4); f.put(perut & m & (f.X < 30), "gold", 4)
    for k in (13, 28): f.g([(bx[k], by[k] + 2), (bx[k] - 1, by[k] + 5.4), (bx[k] + 2, by[k] + 6)], "scale_n", 2, 1.6)
    x, y = bx[-1], by[-1]; f.g([(x + 1, y - 3), (x - 4, y - 8)], "gold", 4, 1.6); f.g([(x + 3, y - 3), (x, y - 8)], "gold", 5, 1.4)
    f.b([(x - 4, y - 4), (x + 3, y - 4), (x + 5, y - 1), (x + 9.4, y - 1), (x + 9.4, y + 2), (x + 3, y + 4), (x - 3, y + 3)], "scale_n", 4); f.b([(x - 5, y - 2), (x - 9, y - 1, 1), (x - 6, y + 1), (x - 8, y + 4, 1), (x - 2, y + 3)], "cloth_r", 3.6)
    f.rect(round(x + 2), round(y - 2), 2, 1, "gold", 5); f.g([(x + 5, y + 2), (x + 9, y + 2)], "white", 5); f.g([(x + 8, y + 2), (x + 7, y + 6), (x + 9, y + 8)], "gold", 4)


def pedang_roh(f, i):
    for k, (y, j) in enumerate(((4, 9), (8, 12), (11, 8))): x = 2 + (i * 3 + k * 4) % 7; f.g([(x, y), (x + j, y)], "qi", 3 + k % 2)
    tempel(f, Image.open(ART / "sword_fly.png").convert("RGBA"), 8, 2); m = f.a & (f.px[..., 2] > 150) & (np.abs(f.X - (16 + i * 7)) < 2.2) & (f.X > 17); f.put(m, "qi", 5)


def boneka_batu(f, i):
    ay = (0, 1, 0, -1, 0, 0)[i]; n = 1 if i in (1, 3) else 0; c = 11 + (3 if i == 5 else 0); t = 10 + n
    for q, g in ((-1, ay), (1, -ay)): f.b([(11.5 + q * 4 - 3 + g, 24), (11.5 + q * 4 + 2 + g, 24), (11.5 + q * 4 + 3 + g * 2, 30.6), (11.5 + q * 4 - 3 + g * 2, 30.6)], "stone", 2.6)
    f.b([(c - 7, t + 4), (c - 4, t + 1), (c + 5, t + 1), (c + 8, t + 4), (c + 6, 25), (c - 5, 25)], "stone", 3.2)
    f.b([(c - 4, t - 7), (c + 5, t - 8), (c + 7, t - 3), (c + 5, t + 2), (c - 4, t + 2), (c - 6, t - 3)], "stone", 3.8); f.g([(c - 4, t - 7), (c + 3, t - 8)], "daun", 3, 2)
    f.rect(c, t - 4, 2, 2, "gold", 5); f.rect(c + 4, t - 4, 2, 2, "gold", 5); f.b([(c - 1, t + 5), (c + 4, t + 5), (c + 4, t + 11), (c - 1, t + 11)], "gold", 4, k=.6); f.g([(c + 1, t + 6), (c + 1, t + 10)], "cloth_r", 3, 1.6)
    if i == 4: P = [(c - 9, t - 5), (c + 9, t - 6)]
    elif i == 5: P = [(c - 8, t + 9), (c + 9, t + 7)]
    else: P = [(c - 9, t + 10 + ay), (c + 9, t + 10 - ay)]
    for (x, y), b in zip(P, (c - 6, c + 7)): f.pita([(b, t + 4), ((b + x) / 2 + np.sign(x - c), (t + 4 + y) / 2), (x, y)], "stone", 3, 4); f.bola(min(max(x, 3), 20.4), y, 3, "stone", 3.8)


def burung_api(i=None):
    q = roh_dari("elang", "fire", .6); g = Image.new("RGBA", (q.width, 28)); g.paste(q, (0, 2)); w = 32
    for k in range(6):
        f = I.__new__(I); super(I, f).__init__(w, 28)
        for j, (x, y) in enumerate(((5, 17), (3, 20), (8, 21))): lidah(f, x + (k + j) % 2, y + 3, 5 + (k * 2 + j) % 3)
        a = g.crop((k * w, 0, k * w + w, 28)); b = im(f); b.alpha_composite(a); g.paste(b, (k * w, 0))
    return g


G["dao_roh_serigala"] = lambda: roh_dari("wolf", "qi")
G["dao_roh_burung"] = burung_api
G["dao_roh_naga"] = lambda: lembar(40, 24, 6, naga)
G["dao_roh_pedang"] = lambda: lembar(40, 16, 4, pedang_roh)
G["dao_roh_boneka"] = lambda: lembar(24, 32, 6, boneka_batu)


def buat(n):
    if n[4] in "jas" and not (n[:6] == "dao_j_" and n[6:] in UNSUR):
        f = I(); G[n](f)
    else: f = G[n]()
    return f if isinstance(f, Image.Image) else im(f)


if __name__ == "__main__":
    aktif = UNSUR + [u + k for u in UNSUR for k in ("_a", "_b", "_c")] + [s + k for s in SENJATA for k in ("_a", "_b")] + [q + "_a" for q in LAKU]
    assert len(CAB) == 19 and {n[6:] for n in G if n.startswith("dao_j_")} == set(aktif) and len(aktif) == 41
    arg = sys.argv[1:]
    if arg[:1] == ["--lembar"]:
        im_ = Image.new("RGB", (1500, 1500), (26, 28, 46)); x = y = tinggi = 0; akhir = ""
        def taruh(q, n):
            global x, y, tinggi, akhir
            q = q.convert("RGBA").resize((q.width * 3, q.height * 3), 0); jenis = n.split("_")[1]
            if x + q.width > 1500 or jenis != akhir: x = 0; y += tinggi + 6; tinggi = 0
            im_.paste(q, (x, y), q); x += q.width + 8; tinggi = max(tinggi, q.height); akhir = jenis
        taruh(Image.open(ART / "icons.png").convert("RGBA"), "x_lama")
        for n in G:
            if n != "dao_latar": taruh(buat(n), n)
        im_.crop((0, 0, 1500, min(1500, y + tinggi))).save(arg[1])
    else:
        nama = [n for n in G if not arg or n.startswith(tuple(arg))]
        for n in nama: buat(n).save(ART / (n + ".png"), optimize=True)
        print(len(nama), "gambar")
