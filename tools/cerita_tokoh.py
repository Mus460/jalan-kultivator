"""Kepala dan tangan tokoh untuk gambar cerita. Semua menghadap KANAN (tiga perempat); cerminkan dengan F.balik.
Urutan: x_belakang(...) -> badan -> kepala(...)."""
import numpy as np
from cerita_kit import RAMP, F, hx, kurva, tepi_dalam, topeng


def L(x, y, s):
    """Pengubah koordinat lokal kepala -> kanvas."""
    return lambda pts: [(x + p[0] * s, y + p[1] * s, *p[2:]) for p in pts]


# mata dekat (kiri) dan jauh (kanan): # bulu mata, w putih, i iris, p pupil, h kilau, d garis, c iris terang
MATA = {
    "biasa": (["..######.", ".########", "##whppi##", "#.wippi.#", "..wiici..", "...iii..."],
              [".####.", "######", "whppi#", "wippi.", ".icci.", "......"]),
    "besar": ([".#######.", "#########", "##whpppi#", "#.whpppi.", "..wippii.", "..wiccii.", "...iiii.."],
              ["#####.", "######", "whppi#", "whppi.", "wippi.", ".icci.", "......"]),
    "senyum": (["..#####..", ".#######.", "##.....##", "#.......#"], [".####.", "######", "#....#"]),
    "tutup": (["#.......#", "##.....##", ".#######.", "..#####.."], ["#....#", "######", ".####."]),
    "sayu": (["#########", ".########", "..wippi##", "..wicci.#", "...iii..."], ["######", "#####.", "wippi.", "wicci.", "......"]),
    "tajam": (["#######..", ".########", "..wippi##", "..wippi..", "...ici..."], ["..####", "######", "wippi.", "wippi.", ".ici.."]),
    "atas": (["..######.", ".########", "##whppi##", "#.wippiw#", "..wiciiw.", "..wwwww.."], [".####.", "######", "whppi#", "wippi.", "wicci.", ".www.."]),
}
MULUT = {
    "biasa": (["#####", ".ddd."], 0), "senyum": (["#.....#", ".#####.", "..ddd.."], -1), "sedih": ([".####.", "#....."], 0),
    "buka": ([".####.", "#mmmm#", ".mrr#.", "..##.."], -1), "tawa": (["########", "#wwwwww#", ".#mrrm#.", "..####.."], -1), "o": ([".##.", "#mm#", ".##."], 0),
}


def wajah(f, x, y, s=1.0, kulit="kulit", mata="biasa", iris="tembaga", mulut="senyum", alis="rambut", nada=0.0, rona=True, telinga=True, lebar=1.0, dv=3.65, rahang=0.0):
    k = L(x, y, s)
    g = lambda p: k([(a * lebar if a < 0 else a, *b) for a, *b in p])
    if telinga:
        t = f.isi(g([(-15, -3), (-19, -5), (-20, 1), (-17, 7), (-13, 7)]), kulit, dv - .3, 2, 1)
        f.gores(g([(-17, -2), (-18, 2), (-16, 4)]), kulit, 1, 1, dalam=t)
    m = f.isi(g([(-15, -14), (-6, -22), (7, -21), (14, -13), (14, -4), (13.4, 0), (15, 5), (13 + rahang * .6, 11 + rahang), (8.5 + rahang * 1.2, 17 + rahang * .6), (4 + rahang * .6, 20.5 + rahang * .5), (0 - rahang * .5, 20 + rahang * .5), (-7 - rahang, 15.5 + rahang * .6), (-13, 8 + rahang), (-15.5, 0)]), kulit, dv, 7, 1.25)
    f.muka = (m & ~tepi_dalam(m), kulit)
    e = [("#", (alis, 0)), ("w", ("white", 4)), ("i", (iris, 2)), ("c", (iris, 4)), ("p", (iris, 0)), ("h", ("white", 5))]
    w = dict(e)
    a, b = MATA[mata]
    ya = int(y + 1 * s) + (2 if mata in ("senyum",) else 3 if mata == "tutup" else 0)
    f.cap(int(x - 6 * s) - 3, ya, a, w)
    f.cap(int(x + 10 * s) - 3, ya, b, w)
    n = nada                                              # alis: + sedih, - marah
    f.gores(k([(-10.5, -4.5 + n), (-5, -6.5 - n * .3), (0, -5 - n)]), alis, 1, 1.6 * s, 1)
    f.gores(k([(7, -5 - n), (10.5, -6.5 - n * .2), (13.5, -4.5 + n)]), alis, 1, 1.3 * s, 1)
    f.dot(x + 7 * s, y + 9 * s, kulit, 1); f.dot(x + 6 * s, y + 9 * s, kulit, 2); f.dot(x + 7 * s, y + 8 * s, kulit, 4)
    b, o = MULUT[mulut]
    f.cap(int(x + 4.5 * s) - len(b[0]) // 2, int(y + 13 * s) + o, b, {"#": (kulit, 0), "d": (kulit, 2), "m": ("merah", 1), "r": ("merah", 4), "w": ("white", 5)})
    if rona:
        for i in range(5):
            f.dot(x - 9 * s + i, y + 9 * s + (i % 2), "merah", 5 if kulit == "kulit" else 5)
        for i in range(2):
            f.dot(x + 11 * s + i, y + 9 * s + (i % 2), "merah", 5)
    return m


def teduh(f, rambut, n=3):
    """Bayangan poni jatuh di kulit wajah."""
    m, kulit = f.muka
    b = np.zeros_like(rambut)
    for i in range(1, n + 1):
        b |= np.roll(rambut, i, 0)
    terang = np.any([(f.px == np.array(c)).all(-1) for c in RAMP[kulit][3:]], 0)
    f.put(m & b & ~rambut & terang, kulit, 2)


def helai(f, k, m, rp, garis, v=1, w=1.0):
    for g in garis:
        f.gores(k(g), rp, v, w, .8, dalam=m, w2=w)


def kilau(f, k, m, rp, pts, v=5, n=0):
    """Pita kilau rambut bergerigi."""
    P = kurva(k(pts), False, 12)
    r = np.random.default_rng(n)
    for i, (x, y) in enumerate(P):
        for q in range(int(r.integers(1, 4))):
            yy, xx = int(y) + q, int(x)
            if 0 <= yy < f.h and 0 <= xx < f.w and m[yy, xx] and i % 5 != 4:
                f.dot(xx, yy, rp, v - (q > 1))


# ---------------------------------------------------------------- Laras: sanggul miring, jepit emas, anting, poni samping
def laras_belakang(f, x, y, s=1.0):
    k = L(x, y, s)
    m = f.isi(k([(-14, -16), (-22, -6), (-22, 10), (-25, 26), (-21, 42), (-13, 47), (-9, 34), (-5, 18), (0, -10)]), "rambut_c", 2.5, 6, 2)
    helai(f, k, m, "rambut_c", [[(-18, -4), (-18, 14), (-20, 38)], [(-13, 4), (-14, 20), (-16, 42)]])
    helai(f, k, m, "rambut_c", [[(-20, 2), (-21, 20), (-22, 32)]], 4)
    b = f.isi(k([(-20, -28), (-13, -36), (-4, -34), (-1, -26), (-7, -18), (-17, -18)]), "rambut_c", 2.8, 5, 2.4)
    helai(f, k, b, "rambut_c", [[(-17, -24), (-11, -30), (-4, -27)], [(-15, -20), (-9, -25), (-4, -23)]])
    kilau(f, k, b, "rambut_c", [(-15, -31), (-9, -33)], 4)


def laras(f, x, y, s=1.0, **q):
    k = L(x, y, s)
    wajah(f, x, y, s, **{"mata": "biasa", "iris": "gold", "alis": "rambut_c", **q})
    m = f.isi(k([(16, -4, 1), (13, -12), (9, -15), (4, -11), (-3, -8), (-9, -6), (-12, 0), (-13, 8), (-15, 14, 1), (-18, 4), (-19, -8), (-15, -20), (-6, -27), (6, -27), (15, -20), (18, -10)]), "rambut_c", 2.8, 5, 2.4)
    teduh(f, m)
    helai(f, k, m, "rambut_c", [[(5, -25), (0, -18), (-8, -9)], [(6, -25), (10, -20), (15, -9)], [(2, -26), (-8, -20), (-14, -8)], [(-4, -26), (-13, -18), (-16, -4)]])
    kilau(f, k, m, "rambut_c", [(-13, -19), (-4, -22), (3, -22)], 4)
    kilau(f, k, m, "rambut_c", [(9, -21), (14, -16)], 4, 2)
    f.isi(k([(16, -9), (18, -2), (17, 7), (15, 12, 1), (15, 3)]), "rambut_c", 2.6, 2, 1)                     # helai jatuh sisi jauh
    # sisir kipas emas, untai merah, anting lingkar
    for a, b in ((-25, -36), (-20, -42), (-13, -45), (-6, -45), (0, -42)):
        f.pita(k([(-10, -28), (a, b)]), "gold", 3, 2.4, kuat=1); f.isi(k([(a - 2, b), (a, b - 2.4), (a + 2, b), (a, b + 2.4)]), "gold" if a % 2 else "merah", 4, 1, 1)
    f.pita(k([(-18, -31), (-10, -26), (-1, -28)]), "gold", 3.4, 4 * s, kuat=1.4)
    f.gores(k([(-24, -30), (-25, -20)]), "gold", 4, 1); f.isi(k([(-28, -19), (-25, -21), (-22, -19), (-22, -14), (-25, -12), (-28, -14)]), "merah", 3.2, 2, 2)
    for a in (-26.5, -25, -23.5): f.gores(k([(a, -12), (a, -5)]), "gold" if a == -25 else "merah", 3, 1)
    f.gores(k([(-17, 6), (-20, 10), (-17, 14), (-14, 10), (-17, 6)]), "gold", 4, 1)


# ---------------------------------------------------------------- Bayu: rambut diikat tinggi, pita perak, alis tegas
def bayu_belakang(f, x, y, s=1.0, tiup=0):
    k = L(x, y, s)
    t = tiup
    m = f.isi(k([(-9, -29), (-20, -33), (-28 - t, -24), (-31 - t, -6), (-28 - t, 16), (-34 - t * 1.6, 36, 1), (-22 - t, 24), (-20 - t * .5, 4), (-17, -12), (-9, -20)]), "rambut_b", 2.5, 5, 2.4)
    helai(f, k, m, "rambut_b", [[(-14, -27), (-24 - t, -18), (-27 - t, 6), (-29 - t, 26)], [(-13, -24), (-20, -14), (-23 - t, 8)]])
    helai(f, k, m, "rambut_b", [[(-18, -31), (-28 - t, -14), (-30 - t, 0)]], 4)


def bayu(f, x, y, s=1.0, **q):
    k = L(x, y, s)
    wajah(f, x, y, s, **{"mata": "tajam", "iris": "blue", "alis": "rambut_b", "mulut": "biasa", "nada": -1.0, "rona": False, "rahang": 1.8, **q})
    m = f.isi(k([(16, -4, 1), (14, -13), (10, -8, 1), (8, -14), (4, -5, 1), (2, -13), (-4, -7, 1), (-6, -12), (-12, -2), (-14, 9, 1), (-18, 2), (-19, -10), (-14, -22), (-5, -28), (6, -27), (15, -20), (18, -9)]), "rambut_b", 2.7, 5, 2.4)
    teduh(f, m)
    helai(f, k, m, "rambut_b", [[(-9, -26), (0, -22), (3, -12)], [(-9, -26), (4, -24), (13, -13)], [(-10, -25), (-10, -16), (-14, -2)], [(-9, -26), (-5, -18), (-5, -11)]])
    kilau(f, k, m, "rambut_b", [(-14, -17), (-6, -20), (3, -20), (11, -17)], 4)
    f.isi(k([(-11, -35), (-17, -29), (-15, -21), (-6, -20), (-3, -24), (-9, -24), (-12, -28)]), "metal", 4.4, 2, 1)   # bulan sabit perak


# ---------------------------------------------------------------- Kirana: rambut perak panjang, pita merah
def kirana_belakang(f, x, y, s=1.0, pts=None):
    k = L(x, y, s)
    m = f.isi(k(pts or [(-8, -26), (-20, -16), (-24, 6), (-27, 30), (-32, 56), (-24, 72), (-10, 66), (0, 40), (14, 34), (21, 18), (19, -4), (12, -20)]), "rambut_k", 2.4, 7, 2)
    if not pts:
        helai(f, k, m, "rambut_k", [[(-19, -4), (-21, 20), (-26, 52)], [(-15, 6), (-16, 30), (-20, 60)], [(16, 6), (17, 18), (13, 30)]])
        helai(f, k, m, "rambut_k", [[(-22, 8), (-24, 30), (-28, 50)]], 5)
    return m


def pita_kirana(f, x, y, s=1.0, ekor=None):
    k = L(x, y, s)
    for e in ekor or [[(-17, -22), (-28, -12), (-27, 4), (-35, 14)], [(-16, -21), (-22, -8), (-20, 6), (-25, 18)]]:
        f.pita(k(e), "merah", 3, 3.4 * s, 4 * s, 2 * s)
    f.isi(k([(-16, -23), (-26, -32), (-31, -25), (-26, -18)]), "merah", 3.2, 3, 2.4)
    f.isi(k([(-16, -23), (-15, -35), (-7, -36), (-7, -27)]), "merah", 3.2, 3, 2.4)
    f.isi(k([(-19, -26), (-14, -27), (-12, -22), (-17, -20)]), "merah", 3.6, 2, 2)


def kirana(f, x, y, s=1.0, ekor=None, **q):
    k = L(x, y, s)
    wajah(f, x, y, s, **{"kulit": "kulit_k", "mata": "besar", "iris": "ice", "alis": "rambut_k", "mulut": "buka", **q})
    m = f.isi(k([(15, -7, 1), (12, -9), (6, -8), (0, -8), (-6, -8), (-11, -7), (-12, 2), (-12, 14), (-15, 24, 1), (-18, 10), (-20, -6), (-16, -20), (-6, -27), (6, -27), (15, -20), (18, -8), (18, 8), (16, 20, 1), (14.5, 6)]), "rambut_k", 3.0, 5, 2.2)
    teduh(f, m)
    helai(f, k, m, "rambut_k", [[(2, -26), (4, -18), (5, -9)], [(2, -26), (-2, -18), (-2, -9)], [(1, -26), (-8, -18), (-8, -9)], [(3, -26), (12, -18), (13, -10)], [(-2, -26), (-13, -16), (-16, 6)]], 2)
    kilau(f, k, m, "rambut_k", [(-13, -17), (-5, -19), (4, -20), (12, -16)], 5)
    pita_kirana(f, x, y, s, ekor)


# ---------------------------------------------------------------- Arga: rambut lepas panjang, seuntai putih, mata lelah
def arga_belakang(f, x, y, s=1.0, tiup=0):
    k = L(x, y, s)
    t = tiup
    m = f.isi(k([(-6, -26), (-19, -18), (-23, 2), (-24 - t * .5, 26), (-30 - t, 52), (-22 - t, 62, 1), (-12 - t * .5, 56), (-4, 34), (14, 28), (18, 10), (16, -12)]), "rambut", 1.9, 6, 2)
    helai(f, k, m, "rambut", [[(-19, 0), (-20, 24), (-25 - t, 50)], [(-14, 6), (-14, 28), (-18 - t, 54)]], 0)
    helai(f, k, m, "rambut", [[(-21, 4), (-22, 24), (-27 - t, 46)]], 3)


def arga(f, x, y, s=1.0, putih=True, **q):
    k = L(x, y, s)
    wajah(f, x, y, s, **{"mata": "sayu", "iris": "purple", "mulut": "biasa", "nada": 1.2, "rona": False, "rahang": 1.6, "dv": 3.4, **q})
    m = f.isi(k([(15, -5, 1), (13, -14), (8, -21), (4, -14), (-3, -6), (-10, -1), (-12, 10), (-12, 22), (-16, 32, 1), (-19, 12), (-20, -6), (-15, -20), (-5, -28), (6, -28), (15, -21), (18, -9), (18, 8), (16, 22, 1), (14.5, 8)]), "rambut", 2.3, 5, 2.3)
    teduh(f, m)
    helai(f, k, m, "rambut", [[(7, -26), (0, -18), (-9, -4), (-13, 12)], [(4, -27), (-8, -20), (-15, -4), (-16, 12)], [(9, -26), (15, -16), (16, -2)]])
    kilau(f, k, m, "rambut", [(-14, -16), (-6, -21), (1, -23)], 4)
    if putih:
        f.gores(k([(8, -25), (2, -16), (-6, -6), (-10, 6), (-12, 20)]), "metal", 4, 1.8 * s, 1, m); f.gores(k([(9, -25), (3, -15), (-5, -5), (-9, 7)]), "metal", 2, 1, 1, m)


# ---------------------------------------------------------------- Melati: hitam lurus, melati putih di telinga
def melati_belakang(f, x, y, s=1.0):
    k = L(x, y, s)
    m = f.isi(k([(-6, -26), (-19, -18), (-23, 2), (-25, 30), (-28, 60), (-14, 66), (-4, 40), (14, 26), (18, 8), (16, -12)]), "rambut_m", 2.3, 6, 2)
    helai(f, k, m, "rambut_m", [[(-19, 0), (-20, 26), (-23, 56)], [(-14, 6), (-14, 30), (-17, 58)]], 1)
    helai(f, k, m, "rambut_m", [[(-21, 6), (-22, 26), (-25, 50)]], 4)


def bunga_melati(f, x, y):
    f.cap(int(x) - 4, int(y) - 4, ["...##....", "..#ww#.#.", ".##ww#ww#", "#wwwgwww#", "#wwggww#.", ".#wwgww#.", "#ww##ww#.", "#ww#.##..", ".##......"],
          {"#": ("white", 1), "w": ("white", 5), "g": ("gold", 4)})


def melati(f, x, y, s=1.0, **q):
    k = L(x, y, s)
    wajah(f, x, y, s, **{"mata": "atas", "iris": "purple", "alis": "rambut_m", "mulut": "senyum", **q})
    m = f.isi(k([(15, -6, 1), (13, -14), (6, -22), (2, -14), (-5, -8), (-11, -4), (-12, 6), (-13, 18), (-16, 28, 1), (-19, 10), (-20, -6), (-15, -20), (-5, -27), (6, -27), (15, -20), (18, -8), (17, 8), (16, 14, 1), (14.5, 4)]), "rambut_m", 2.6, 5, 2.3)
    teduh(f, m)
    helai(f, k, m, "rambut_m", [[(5, -26), (-1, -17), (-10, -6), (-14, 8)], [(3, -27), (-8, -20), (-15, -4), (-16, 12)], [(7, -26), (14, -16), (16, -2)]])
    kilau(f, k, m, "rambut_m", [(-14, -16), (-6, -20), (2, -22)], 4)
    kilau(f, k, m, "rambut_m", [(10, -21), (15, -15)], 4, 1)
    bunga_melati(f, x - 15 * s, y - 9 * s); bunga_melati(f, x - 19 * s, y - 2 * s)


# ---------------------------------------------------------------- Tetua Ranu
def ranu(f, x, y, s=1.0, **q):
    k = L(x, y, s)
    b = f.isi(k([(-14, -8), (-20, 2), (-20, 16), (-14, 22), (-8, 10)]), "bone", 3, 4, 2)
    wajah(f, x, y, s, **{"mata": "tutup", "mulut": "biasa", "alis": "bone", "nada": 1.5, "rona": True, **q})
    for g in ([(-10, -13), (-2, -15), (8, -13)], [(-8, -17), (0, -18), (8, -17)]):
        f.gores(k(g), "kulit", 2, 1)
    f.gores(k([(-13, 3), (-15, 6)]), "kulit", 1, 1); f.gores(k([(-13, 5), (-14, 8)]), "kulit", 1, 1)
    m = f.isi(k([(-9, -20), (-15, -12), (-14, -2), (-13, 8), (-18, 12), (-21, 0), (-20, -14), (-13, -24)]), "bone", 3.2, 4, 2)
    helai(f, k, m, "bone", [[(-14, -20), (-18, -8), (-17, 6)]], 1)
    f.isi(k([(-13, -22), (-15, -29), (-8, -34), (1, -32), (2, -25), (-4, -22)]), "bone", 3.4, 4, 2.2)            # gelung
    f.pita(k([(-14, -24), (-6, -25), (2, -24)]), "gold", 3, 3 * s, kuat=1)
    # alis menjuntai, kumis, janggut
    j = f.isi(k([(-11, 9), (-5, 12), (1, 12), (5, 15), (9, 12), (14, 9), (15, 18), (12, 32), (6, 48), (1, 58, 1), (-3, 46), (-9, 32), (-13, 20)]), "bone", 3.2, 6, 2)
    helai(f, k, j, "bone", [[(-6, 16), (-4, 32), (0, 50)], [(0, 20), (2, 34), (2, 50)], [(9, 18), (8, 32), (4, 46)], [(-10, 16), (-8, 28), (-4, 42)]], 2)
    helai(f, k, j, "bone", [[(-3, 18), (-1, 32), (1, 46)], [(5, 20), (5, 34), (3, 44)]], 5)
    f.gores(k([(2, 16), (5, 17), (8, 16)]), "kulit", 0, 1)
    f.pita(k([(5, 12), (-1, 13), (-7, 19), (-8, 26)]), "bone", 4, 4 * s, 3 * s, 1); f.pita(k([(7, 12), (12, 13), (15, 19), (15, 25)]), "bone", 4, 3.5 * s, 3 * s, 1)
    f.pita(k([(-1, -7), (-7, -8), (-12, -3), (-13, 5)]), "bone", 4, 3.4 * s, 2.6 * s, 1); f.pita(k([(7, -7), (11, -8), (14, -4), (15, 2)]), "bone", 4, 3 * s, 2.4 * s, 1)


# ---------------------------------------------------------------- pemain dari belakang (tanpa wajah, tanpa jenis kelamin)
def pemain_belakang(f, x, y, s=1.0, tiup=0, pedang=True, badan=True, v=3.0, noleh=0):
    """Kepala belakang di (x, y), bahu dan punggung sampai bawah kanvas."""
    k = L(x, y, s)
    if badan:
        b = f.isi(k([(-8, 16), (-24, 22), (-37, 32), (-43, 54), (-46, 90), (-46, 200, 1), (46, 200, 1), (46, 90), (43, 54), (37, 32), (24, 22), (8, 16)]), "white", v, 10, 2.4)
        for g in ([(-27, 34), (-29, 60), (-26, 110)], [(27, 34), (29, 60), (26, 110)], [(-14, 50), (-13, 80), (-16, 120)], [(15, 56), (13, 86), (18, 120)]):
            f.gores(k(g), "white", max(1, v - 1.2), 2.6 * s, 1.2, b, 2 * s)
        for g in ([(-34, 40), (-37, 70), (-36, 110)], [(23, 34), (24, 56), (22, 80)]):
            f.gores(k(g), "white", v + 1.3, 1.6 * s, 1, b)
        f.isi(k([(-11, 13), (-13, 21), (0, 25), (13, 21), (11, 13)]), "blue", v + .2, 3, 1.4)                     # kerah
        if pedang:
            f.pita(k([(-36, 34), (6, 64), (44, 92)]), "blue", v, 7 * s, kuat=1.4)
            f.gores(k([(-34, 32), (6, 61), (43, 88)]), "blue", 4, 1.2)
            f.pita(k([(-37, 33), (-50, 24)]), "gold", 3, 5 * s); f.pita(k([(-33, 27), (-41, 39)]), "gold", 3.4, 3.4 * s)
    m = f.isi(k([(-2, -26), (-14, -22), (-20, -8), (-20, 8), (-17, 24), (-14, 46), (-6 + tiup * .4, 58), (2 + tiup, 64, 1), (8 + tiup * .4, 56), (14, 44), (17, 24), (20, 8), (20, -8), (14, -22)]), "rambut", 2.5, 8, 2.4)
    for a in (-13, -7, 0, 7, 13):
        f.gores(k([(a * .3, -24), (a * 1.1, -4), (a * .9, 24), (a * .5 + tiup * .5, 54)]), "rambut", 1, 1, dalam=m)
    f.gores(k([(-6, -20), (-13, -4), (-11, 20)]), "rambut", 4, 1.4 * s, .8, m)
    kilau(f, k, m, "rambut", [(-15, -10), (-8, -14), (0, -14)], 4)
    kilau(f, k, m, "rambut", [(4, -13), (11, -11)], 3, 3)
    # gelung, gelang emas, pita merah
    g = f.isi(k([(-6, -26), (-10, -34), (-6, -42), (4, -43), (9, -36), (6, -26)]), "rambut", 2.8, 4, 2.4)
    f.gores(k([(-3, -28), (-4, -36), (2, -40)]), "rambut", 1, 1, dalam=g)
    f.pita(k([(6, -26), (15, -20), (19 + tiup * .5, -6), (24 + tiup, 6)]), "merah", 3.2, 2.6 * s, 3 * s, 2 * s)
    f.pita(k([(-8, -26), (0, -25), (8, -26)]), "gold", 3.4, 4 * s, kuat=1.2)
    return m


def tangan(f, x, y, s=1.0, sudut=0.0, kulit="kulit", bentuk="telapak"):
    """Tangan kecil. telapak = jari ke atas, genggam = kepalan, pegang = jari melengkung ke kanan."""
    c, n = np.cos(sudut), np.sin(sudut)
    k = lambda p: [(x + (a * c - b * n) * s, y + (a * n + b * c) * s, *q) for a, b, *q in p]
    if bentuk == "telapak":
        for a, h, w in ((-5.2, -15, 3.2), (-1.8, -18.5, 3.4), (1.9, -17.5, 3.4), (5.2, -13.5, 3)):
            f.pita(k([(a * .8, -4), (a, h)]), kulit, 3.6, (w + 1.2) * s, w * s, kuat=.8)
        f.pita(k([(-5, 2), (-10, -3), (-11.5, -8)]), kulit, 3.4, 4.6 * s, 3.6 * s, kuat=.8)
        m = f.isi(k([(-6, -5), (0, -7), (6, -5), (7, 2), (5, 9), (-4, 9), (-7, 3)]), kulit, 3.7, 4, 1)
        for a in (-3.6, 0, 3.6):
            f.gores(k([(a, -5), (a * 1.05, -9)]), kulit, 2, 1)
        f.gores(k([(-5, 1), (-1, 3), (-1, 7)]), kulit, 2, 1, dalam=m)
    elif bentuk == "genggam":
        m = f.isi(k([(-7, -5), (0, -7), (7, -5), (8, 2), (5, 7), (-4, 7), (-8, 2)]), kulit, 3.5, 4, 1.4)
        for a in (-3, 1, 5):
            f.gores(k([(a, -5), (a + .6, 1)]), kulit, 1, 1, dalam=m)
        f.pita(k([(-7, 2), (-1, 3), (3, 1)]), kulit, 3.8, 3.6 * s, 3 * s, kuat=.8)
    else:
        f.isi(k([(-8, -4), (0, -6), (5, -3), (5, 5), (-2, 7), (-8, 5)]), kulit, 3.4, 4, 1.4)
        for i, (a, l) in enumerate(((-4, 9), (-1, 11), (2, 10), (5, 8))):
            f.pita(k([(2, a), (2 + l * .6, a - 1), (2 + l, a + 1)]), kulit, 3.7, 3.6 * s, 2.8 * s, kuat=.8)


def jubah(f, x, y, s=1.0, rp="laras", kerah="gold", dalam="white", kulit="kulit", v=3.0, sabuk=None, leher=True, bawah=200, lebar=1.0):
    """Leher, bahu, kerah silang menghadap kanan; (x, y) = pusat kepala. -> topeng badan"""
    k = L(x, y, s)
    if leher:
        f.isi(k([(-9, 8), (-8, 24), (-12, 32), (8, 36), (12, 30), (6, 24), (6, 12)]), kulit, 2.6, 4, 1.4)
        f.put(topeng(kurva(k([(-7, 12), (6, 16), (6, 24), (0, 24), (-7, 18)]))), kulit, 1.6)
    q = lebar
    m = f.isi(k([(-9, 22), (-20 * q, 29), (-32 * q, 36), (-37 * q, 52), (-37 * q, 80), (-34 * q, bawah, 1), (33 * q, bawah, 1), (33 * q, 80), (31 * q, 50), (26 * q, 37), (15 * q, 31), (9, 27), (4, 46, 1)]), rp, v, 9, 2.4)
    f.isi(k([(-7, 24), (3, 44), (9, 29), (13, 33), (6, 54, 1), (-3, 44), (-12, 26)]), dalam, 3.6, 3, 1)
    f.pita(k([(-12, 24), (-4, 42), (12, 66), (16, 76)]), kerah, 3.2, 5 * s, kuat=1.2, dalam=m)
    f.pita(k([(12, 30), (9, 44), (4, 54)]), kerah, 2.8, 5 * s, kuat=1.2)
    for g in ([(-24, 42), (-26, 60), (-20, 76)], [(-14, 40), (-10, 58), (0, 74)], [(24, 44), (24, 60), (18, 76)]):
        f.gores(k(g), rp, max(1, v - 1.3), 2.4 * s, 1, m)
    for g in ([(-30, 44), (-32, 60), (-29, 76)], [(-19, 38), (-17, 54), (-8, 72)]):
        f.gores(k(g), rp, v + 1.2, 1.6 * s, 1, m)
    if sabuk:
        f.pita(k([(-35 * q, 80), (0, 84), (32 * q, 80)]), sabuk, 3, 10 * s, kuat=1.4, dalam=m)
        f.gores(k([(-35 * q, 78), (0, 82), (32 * q, 78)]), sabuk, 4, 1, dalam=m)
    return m


def lengan(f, pts, rp, w0, w1, w2=None, v=3.0, lipat=True):
    """Lengan jubah melebar ke pergelangan."""
    m = f.pita(pts, rp, v, w0, w1, w2, 2.2, max(3, w1 / 4))
    if lipat:
        P = kurva(pts, False, 12)
        n = len(P)
        for u, d in ((.35, .3), (.55, -.2), (.75, .25)):
            i = min(n - 2, int(u * n))
            a, t = P[i], P[i + 1] - P[i - 1]
            t = t / (np.hypot(*t) + 1e-6); q = np.array([-t[1], t[0]]); w = w0 + (w1 - w0) * u
            f.gores([tuple(a - q * w * .45), tuple(a + t * w * .2 + q * w * d * .3), tuple(a + t * w * .1 + q * w * .3)], rp, max(1, v - 1.4), 1.8, 1, m)
    return m


# ---------------------------------------------------------------- sosok utuh dari belakang, s=1 setinggi 100 px; (x, y) = kaki
def sosok(f, x, y, s=1.0, rp="white", kerah="blue", sabuk="blue", rambut="rambut", gaya="gelung", tiup=0, v=3.0, tangan_ke=None, duduk=False, muka=None):
    k = lambda p: [(x + a * s, y + b * s, *q) for a, b, *q in p]
    t = tiup
    if duduk:                                                        # bersila, punggung ke penonton
        b = f.isi(k([(-8, -48), (-17, -42), (-21, -26), (-22, -12), (-34, -6), (-36, 0, 1), (36, 0, 1), (34, -6), (22, -12), (21, -26), (17, -42), (8, -48)]), rp, v, 7 * s, 2.4)
        ls = [[(-10, -40), (-12, -24), (-16, -8)], [(9, -40), (11, -24), (15, -8)], [(-24, -7), (-10, -4), (0, -2)], [(24, -7), (10, -4), (2, -2)]]
        yk, yp = -57, -20
    else:
        b = f.isi(k([(-6, -84), (-14, -79), (-16, -62), (-12, -48), (-18, -24), (-27 + t * .5, -2), (-10 + t * .5, 1), (12 + t, 0), (27 + t, -3), (18 + t * .4, -24), (12, -48), (16, -62), (14, -79), (6, -84)]), rp, v, 7 * s, 2.4)
        ls = [[(-8, -46), (-12, -24), (-15 + t * .5, -2)], [(4, -46), (4, -24), (4 + t * .6, 0)], [(12, -46), (15, -24), (19 + t, -2)], [(-12, -74), (-14, -60), (-12, -48)], [(12, -74), (14, -60), (12, -48)]]
        yk, yp = -93, -47
    for g in ls:
        f.gores(k(g), rp, max(1, v - 1.4), 2 * s, 1, b)
        f.gores(k([(a - 2.4, c) for a, c in g]), rp, v + 1.2, 1, .8, b)
    if not duduk:
        for q in ([(-12.5, -78), (-17, -64), (-19, -50), (-19, -40)], [(12.5, -78), (17, -64), (19, -50), (19, -40)]) if not tangan_ke else tangan_ke:
            f.pita(k(q), rp, v, 6.5 * s, 8 * s, 12 * s, 2)
    f.pita(k([(-19 if duduk else -13, yp), (0, yp + 2), (19 if duduk else 13, yp)]), sabuk, 3, 5 * s, kuat=1, dalam=b)
    f.pita(k([(-7, yk + 10), (0, yk + 12), (7, yk + 10)]), kerah, 3, 3.4 * s, kuat=1)
    h = lambda p: k([(a * 1.12, b * 1.12 + yk, *q) for a, b, *q in p])
    pjg = {"gelung": 30, "lepas": 42, "perak": 50}.get(gaya, 10) if not muka else 10
    if muka and gaya == "perak":
        for q in (-1, 1): f.pita(h([(q * 7, -2), (q * 9, 12), (q * 8, 28)]), rambut, 2.8, 5 * s, 7 * s, 3 * s)
    m = f.isi(h([(0, -11), (-8, -8), (-10, 0), (-9, 8), (-7, pjg * .7), (-2 + t * .5, pjg), (3 + t * .6, pjg), (7, pjg * .7), (9, 8), (10, 0), (8, -8)]), rambut, 2.6, 4 * s, 2.4)
    for a in (-4, 0, 4):
        f.gores(h([(a * .4, -9), (a, 2), (a * .8, pjg * .6)]), rambut, 1, 1, dalam=m)
    f.gores(h([(-4, -8), (-7, -1), (-6, 6)]), rambut, 4, 1, dalam=m)
    if gaya == "gelung":
        f.isi(h([(-3, -11), (-5, -16), (0, -20), (5, -16), (3, -11)]), rambut, 2.8, 2, 2)
        f.pita(h([(3, -11), (9, -7), (11 + t * .6, 3)]), "merah", 3, 1.8 * s); f.gores(h([(-4, -11), (4, -11)]), "gold", 4, 2 * s)
    elif gaya == "kuda":
        q = f.isi(h([(-3, -12), (3, -14), (8 + t * .4, -8), (10 + t, 6), (12 + t * 1.5, 26, 1), (4 + t * .8, 14), (-2, 2)]), rambut, 2.8, 3, 2.2)
        f.gores(h([(2, -11), (6 + t * .4, 0), (9 + t * 1.2, 18)]), rambut, 1, 1, dalam=q)
        f.isi(h([(-4, -13), (2, -15), (4, -10), (-2, -8)]), "metal", 3.6, 2, 2)
    elif gaya == "sanggul":
        f.isi(h([(-6, -10), (-7, -18), (1, -21), (7, -16), (5, -10)]), rambut, 2.8, 3, 2.4)
        f.gores(h([(-11, -19), (8, -12)]), "gold", 4, 1.4); f.dot(x - 11 * s, y + (yk - 19) * s, "merah", 4)
    elif gaya == "perak":
        f.isi(h([(0, -9), (-9, -15), (-10, -7)]), "merah", 3.2, 2, 2); f.isi(h([(0, -9), (8, -16), (10, -8)]), "merah", 3, 2, 2)
        f.pita(h([(-1, -8), (-6, 4), (-5, 16)]), "merah", 3, 2 * s); f.pita(h([(2, -8), (5, 5), (3, 14)]), "merah", 3, 2 * s)
    if muka:                                                         # wajah sederhana menghadap penonton: "biasa" | "tawa" | "tutup"
        kl = "kulit_k" if gaya == "perak" else "kulit"
        w = f.isi(h([(-7, -2), (-3, -4), (3, -4), (7, -2), (6.5, 5), (3, 9), (-3, 9), (-6.5, 5)]), kl, 3.9, 3, 1, garis=False)
        X, Y = int(x), int(y + yk * s)
        d = max(2, round(3.4 * s * 1.12))
        for sx in (-d, d):
            if muka == "biasa":
                f.dot(X + sx, Y + round(2 * s), kl, 0); f.dot(X + sx, Y + round(2 * s) + 1, kl, 0)
            else:
                for i in (-1, 0, 1): f.dot(X + sx + i, Y + round(2 * s) + (abs(i) if muka == "tawa" else 1 - abs(i)), kl, 0)
        f.dot(X, Y + round(6 * s), "merah" if muka == "tawa" else kl, 2 if muka == "tawa" else 1)
        if muka == "tawa": f.dot(X + 1, Y + round(6 * s), "merah", 3); f.dot(X, Y + round(6 * s) + 1, "merah", 2)
    return b


def pedang(f, x, y, l, miring=0.0, rp="metal", gagang="blue", lebar=3.0, rumbai=None):
    """Pedang tertancap: (x, y) titik masuk tanah, l = panjang bilah ke atas."""
    ux, uy = np.sin(miring), -np.cos(miring)
    p = lambda a, b=0: (x + ux * a - uy * b, y + uy * a + ux * b)
    f.pita([p(0), p(l)], rp, 3.2, lebar, kuat=1.4, bulat=2)
    f.gores([p(1, -.4), p(l, -.4)], rp, 5, 1)
    f.pita([p(l, -lebar * 1.2), p(l, lebar * 1.2)], "gold", 3, max(1.8, lebar * .8), kuat=1)
    f.pita([p(l + 1), p(l + 5 + lebar * 2.6)], gagang, 2.6, max(1.8, lebar * .75), kuat=1)
    f.dot(*p(l + 6 + lebar * 2.8), "gold", 4)
    if rumbai:
        a = p(l + 6 + lebar * 2.4)
        f.gores([a, (a[0] + lebar * .7, a[1] + lebar), (a[0] + lebar, a[1] + lebar * 3.4)], rumbai, 3, 1, lebar * .6)


def tudung(f, x, y, s=1.0):
    """Tudung jubah hampa di belakang kepala Arga."""
    k = L(x, y, s)
    m = f.isi(k([(0, -38), (-16, -33), (-27, -14), (-29, 12), (-34, 34), (-10, 42), (16, 40), (27, 30), (24, 8), (22, -14), (12, -33)]), "arga", 2.8, 8, 2.4)
    f.isi(k([(0, -32), (-13, -28), (-22, -12), (-24, 12), (-22, 34), (16, 36), (20, 10), (19, -12), (11, -28)]), hx("0b0716 1c1034 30205a 44307c 5c469c 8468c0"), 1.8, 5, 1.6)
    return m


def bulu_kirana(f, x, y, s=1.0):
    """Kerah bulu putih berbutir dan simpul merah kecil."""
    m = np.zeros((f.h, f.w), bool)
    for i, (a, b) in enumerate(((-23, 26), (-18, 29), (-13, 34), (-8, 38), (-3, 43), (1, 46), (5, 42), (9, 38), (13, 33), (17, 29), (21, 28))):
        m |= np.hypot(f.X - x - a * s, f.Y - y - b * s) < (4.6 + i % 2 * 1.2) * s
    f.isi(m, "white", 4.2, 3, 2)
    f.isi([(x - 5 * s, y + 48 * s), (x + 1 * s, y + 51 * s), (x + 8 * s, y + 48 * s), (x + 7 * s, y + 56 * s), (x + 1 * s, y + 53 * s), (x - 4 * s, y + 56 * s)], "merah", 3.4, 2, 2)


def pelindung_bayu(f, x, y, s=1.0):
    """Pelindung bahu perak bertumpuk di bahu dekat."""
    for i in range(3):
        a = i * 7
        f.isi([(x + p * s, y + q * s) for p, q in ((-20 - a * .3, 31 + a), (-32 - a * .4, 34 + a), (-41 - a * .3, 44 + a), (-41 - a * .2, 52 + a), (-30, 47 + a), (-18, 44 + a))], "metal", 3, 4, 2)
