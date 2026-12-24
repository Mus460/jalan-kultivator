"""Gambar lapak pemain: wajah pembeli wajah_o_*.png (320x64, raut sama dengan wajah_<tokoh>), tikar lapak_tikar.png, dan peneduh lapak_payung.png.
python tools/benua_lapak.py [--lihat lembar.png] [awalan ...]"""
import sys
import numpy as np
from PIL import Image
import benua_orang as bo                          # noqa: F401  mendaftarkan ramp
from benua_orang import RAUT, geser, keriput
from cerita_wajah import P
from make_chars import C
from palette import ART, RAMP


def pembeli(robe, trim, kepala, kulit="skin", rambut="hair", w=10.8, dagu=14, rahang=.74, lancip=2.8, bahu=23, tua=False, perempuan=False, jenggot="", kumis=False, iris="brown", topi="black",
            alis=1, dalam="white", bawa=None, tampil=None, mata_h=5):
    def f(s, r):
        s.kulit, R = kulit, rambut
        geser(s, r, 32, 31)
        if kepala in ("surai", "setengah", "kepang", "kerudung"):                       # rambut belakang
            s.cel([(-13, -8), (-14, 4), (-13, 20), (13, 20), (14, 4), (13, -8), (0, -16)], topi if kepala == "kerudung" else R, 1, hl=0)
        s.leher(3.8 if perempuan else 4.8, 50)
        s.at(32, 0)
        s.bahu(bahu, 49, robe)
        s.kerah(trim, y=47, dalam=dalam)
        s.lipat([[(-bahu + 7, 58), (-bahu + 9, 65)], [(bahu - 7, 58), (bahu - 9, 65)]], robe, 1)
        geser(s, r, 32, 31)
        s.muka(w=w, rahang=rahang, lancip=lancip, dagu=dagu, pipi=.8 if rahang > .8 else 0)
        if kepala not in ("kerudung", "surai", "setengah"): s.telinga(-w - .6, 1.5, 2.4, 3.6)
        KEP[kepala](s, R, topi, w)
        s.teduh(R, topi)
        if tua: keriput(s, w, True)
        s.mata(w=7 if perempuan else 6, h=mata_h - tua, iris=iris, alis=R, ai=1, tebal=1 if perempuan else 1 + alis, tinggi=4 if perempuan else 3, lentik=perempuan and not tua)
        s.hidung(5, 0 if perempuan else 1)
        s.mulut(y=10, w=5, bibir="bibir" if perempuan and not tua else None, tawa=True)
        if kumis:
            y = {"senyum": -1, "sedih": 1.4}.get(r, 0)
            s.lok([(1, 8), (-4, 8), (-8, 10 + y)], 1.5, .5, R, line=1); s.lok([(2, 8), (7, 8), (10, 10 + y)], 1.4, .5, R, line=1)
        if jenggot:
            s.cel([(-6, 12.6), (1, 13.6), (8, 12.6), (6, 21), (1.6, 28 if jenggot == "panjang" else 20, 1), (-4, 21)], R, 4, sh=(2, 1))
            s.lipat([[(-1, 15), (0, 21)], [(4, 15), (3, 20)]], R, 2)
        if r == "senyum": s.pipi(y=5, x=8)
        if r == "sedih": s.tetes([(9, -4)])
        if r == "kaget": s.tetes([(11, -5), (-9, 2)])
        if r == "marah": s.dot([(8, -12), (9, -11), (8, -10), (11, -12), (10, -11), (11, -10)], "cloth_r", 4)
        s.at(32, 0)
        if bawa: bawa(s, r)
    return f


# ---------- kepala dan topi
def poni(s, R, w):
    s.cel([(-w - 1, 1), (-w - 1.6, -8), (-7, -15), (0, -17), (7, -15), (w + 1.6, -8), (w + 1, 1), (w - 1.4, -6), (1, -10.4), (-w + 1.4, -6)], R, 2)
    s.lok([(2, -15), (-5, -12), (-w + .6, -5), (-w - .2, 2)], 2.2, .6, R); s.lok([(2, -15), (7, -12), (w - .6, -5), (w + .4, 2)], 2.2, .6, R)
    s.kilau(R, -13, .05)
def k_caping(s, R, t, w):
    s.lok([(-w + 1, -7), (-w, 1)], 1.8, .5, R); s.lok([(w - 1, -7), (w, 1)], 1.8, .5, R)
    s.cel([(-25, -5), (-9, -19), (0, -25), (9, -19), (25, -5), (12, -7.6), (0, -8.6), (-12, -7.6)], t, 3, sh=(4, 2))
    for q in ([(0, -24), (-12, -14), (-22, -6)], [(0, -24), (-3, -15), (-7, -8)], [(1, -24), (6, -15), (10, -8)], [(1, -24), (14, -13), (22, -6)]): s.grs(q, t, 1)
    s.grs([(-18, -10), (0, -14), (18, -10)], t, 5)
    s.grs([(-11, -5), (-8, 9), (0, 15.4)], "cloth_r", 2); s.grs([(12, -5), (10, 8), (2, 15.4)], "cloth_r", 2)
def k_kerudung(s, R, t, w):
    s.lok([(-3, -11), (-w + 1, -7), (-w, -2)], 2, .6, R); s.lok([(0, -11), (w - 2, -8), (w, -2)], 2, .6, R)
    s.cel([(-w - 1.4, 11), (-w - 3, -6), (-9, -16), (0, -19), (9, -16), (w + 3, -6), (w + 1.4, 11), (w - .6, 4), (w - .8, -7), (1, -11.4), (-w + .8, -7), (-w + .6, 4)], t, 3, sh=(3, 1))
    s.lipat([[(-8, -14), (-w - 1, -4), (-w - .6, 6)], [(8, -14), (w + 1.4, -4), (w + .6, 6)], [(-6, -17), (2, -15), (9, -12)]], t, 1)
    s.lok([(-6, 15), (0, 17.6), (7, 15)], 2.4, 2.4, t); s.lok([(1, 17), (-3, 23)], 2, .8, t)
def k_botak(s, R, t, w):
    s.lok([(-w + .4, -4), (-w - .8, 1), (-w, 6)], 2, .8, R); s.lok([(w - .4, -4), (w + .8, 1), (w, 6)], 1.8, .8, R)
    s.dot([(-4, -11), (-3, -12), (-2, -12)], s.kulit, 5)
def k_cepol(s, R, t, w):
    s.ell(s.o[0] + .6, s.o[1] - 19, 5.6, 5, R, top=4); poni(s, R, w)
    s.lok([(-4, -15.6), (5, -15.6)], 1.4, 1.4, t); s.lok([(-8, -21), (10, -18)], .8, .8, "wood", top=5)
def k_pendek(s, R, t, w):
    poni(s, R, w)
    for q in ([(-6, -13), (-9, -18)], [(-1, -15), (-2, -21)], [(4, -14), (7, -19)]): s.lok(q, 2.6, .5, R)
def k_ikat(s, R, t, w):
    k_pendek(s, R, t, w); s.lok([(-w - .6, -8), (0, -11), (w + .6, -8)], 1.7, 1.7, t); s.lok([(-w - 1, -8), (-w - 7, -4), (-w - 9, 2)], 1.3, .6, t)
def k_kepang(s, R, t, w):
    poni(s, R, w)
    for a in (-1, 1):
        for k in range(4): s.ell(s.o[0] + a * (w + 1.6), s.o[1] + 5 + k * 5, 3, 3, R, top=4)
        s.lok([(a * (w + 1.6) - 2, 23), (a * (w + 1.6) + 2, 23)], 1.4, 1.4, t)
def k_setengah(s, R, t, w):
    s.ell(s.o[0] + 1, s.o[1] - 18, 4.4, 4, R, top=4); poni(s, R, w); s.lok([(-3, -15.4), (5, -15.4)], 1.4, 1.4, t)
    s.lok([(-w, -3), (-w - 2, 6), (-w - .6, 18)], 2, .7, R); s.lok([(w, -3), (w + 2, 6), (w + .6, 18)], 2, .7, R)
def k_surai(s, R, t, w):
    s.ell(s.o[0] + 1, s.o[1] - 18.6, 3.6, 4, R, top=4); s.lok([(-2, -15.6), (4, -15.6)], 1.5, 1.5, t)
    s.cel([(-w - .6, 0), (-w - 1.2, -8), (-7, -15), (0, -16.6), (7, -15), (w + 1.2, -8), (w + .6, 0), (w - 1.6, -8), (0, -13), (-w + 1.6, -8)], R, 2)
    s.lok([(-w, -4), (-w - 1.6, 6), (-w - .4, 17)], 1.8, .6, R); s.kilau(R, -13, .05)
def k_topi(s, R, t, w):
    s.lok([(-w + 1, -8), (-w - .2, -3), (-w, 2)], 1.6, .5, R); s.lok([(w - 1, -8), (w + .2, -3), (w, 2)], 1.6, .5, R)
    s.cel([(-w - 1.2, -7), (-w, -16), (-6, -21), (7, -21), (w, -16), (w + 1.2, -7), (0, -10)], t, 3, sh=(4, 1))
    s.lok([(-w - 1, -7.6), (0, -10.2), (w + 1, -7.6)], 1.5, 1.5, "gold", top=5); s.ell(s.o[0] + 1, s.o[1] - 14.6, 2, 2.2, "giok", top=5)
def k_sanggul(s, R, t, w):
    for x, y, q in ((-8, -17, 5), (8, -17, 5), (0, -20, 5.6)): s.ell(s.o[0] + x, s.o[1] + y, q, q * .9, R, top=4)
    poni(s, R, w)
    s.lok([(-13, -22), (12, -20)], .9, .9, "gold", top=5)
    for x, y in ((-14, -20), (-14, -17), (-14, -14)): s.ell(s.o[0] + x, s.o[1] + y, 1.2, 1.2, t, line=0, top=5)
    s.ell(s.o[0], s.o[1] - 17, 2.8, 2.6, t, top=5)
def k_helm(s, R, t, w):
    s.cel([(-w - 1.6, 5), (-w - 2, -8), (-8, -17), (0, -19), (8, -17), (w + 2, -8), (w + 1.6, 5), (w - .4, 3), (w - .8, -7), (0, -9), (-w + .8, -7), (-w + .4, 3)], t, 3, sh=(4, 1))
    s.lok([(-w - .4, -7), (0, -9.4), (w + .4, -7)], 1.4, 1.4, "gold"); s.lok([(0, -19), (1, -26)], 1.4, .8, t); s.lok([(1, -25), (-7, -27), (-11, -21)], 2.6, .8, "cloth_r")
KEP = {n[2:]: f for n, f in list(globals().items()) if n.startswith("k_")}


# ---------- yang dipegang (at(32, 0), y mutlak)
def jari(s, x, y, d=1):
    for k in range(3): s.lok([(x, y + k * 2.6), (x + 4 * d, y + .4 + k * 2.6)], 1.4, 1.2, s.kulit, line=1)
def keranjang(isi):
    def f(s, r):
        for i, x in enumerate((13, 18, 23, 27)): s.ell(32 + x, 54 - i % 2 * 2, 3.4, 3.2, isi[i % len(isi)], top=5)
        s.cel([(9, 55), (31, 55), (29, 67), (12, 67)], "sand", 3, sh=(2, 0), keras=True)
        for y in (58, 61): s.grs([(10, y), (30, y)], "sand", 1)
        jari(s, 8, 57)
    return f
def gagang(ramp, ujung):
    def f(s, r):
        s.lok([(-23, 66), (-25, 14)], 1.4, 1.4, ramp); ujung(s); jari(s, -27, 54)
    return f
def pacul(s): s.cel([(-27, 12), (-11, 15), (-11, 22), (-26, 17)], "metal", 4, sh=(1, 2), keras=True)
def tombak(s): s.cel([(-25, 1, 1), (-22, 9), (-25, 15, 1), (-28, 9)], "metal", 4); s.lok([(-25, 15), (-22, 21)], 2, .6, "cloth_r")
def tongkat(s): s.lok([(-25, 14), (-19, 10), (-21, 17)], 2, 1.6, "wood")
def kipas(ramp):
    def f(s, r):
        y = {"kaget": 40, "marah": 46}.get(r, 43)
        s.cel([(14, y + 16), (8, y + 2), (16, y - 4), (25, y - 3), (31, y + 5), (18, y + 18)], ramp, 4, sh=(1, 1), keras=True)
        for q in ((11, y + 1), (17, y - 2), (24, y - 1), (29, y + 5)): s.grs([(16, y + 16), q], ramp, 2)
        jari(s, 12, y + 13)
    return f
def kitab(s, r):
    s.cel([(6, 52), (22, 50), (24, 66), (8, 68)], "blue", 3, sh=(2, 1), keras=True); s.cel([(10, 54), (13, 53.6), (14, 62), (11, 62)], "bone", 5, sh=(0, 0), hl=0, keras=True); jari(s, 20, 55)
def pedang(s, r):
    s.lok([(15, 66), (21, 34)], 1.8, 1.8, "wood"); s.lok([(16, 39), (25, 41)], 1.4, 1.4, "gold", top=5); s.lok([(20.8, 36), (22.4, 28)], 1.6, 1.6, "cloth_r")
def busur(s, r):
    s.lok([(-23, 66), (-30, 44), (-23, 20)], 1.4, 1, "wood", mid=2); s.grs([(-23, 21), (-22, 65)], "bone", 5)
def karung(s, r):
    s.cel([(12, 40), (24, 36), (31, 44), (30, 60), (14, 62)], "sand", 3, sh=(3, 2)); s.lok([(16, 40), (24, 38)], 1.2, 1.2, "cloth_r"); jari(s, 10, 48)
def ransel(s, r):
    for x in (-15, 15): s.lok([(x, 50), (x * 1.15, 66)], 2, 2, "brown")
    s.ell(32 + 22, 60, 5.6, 5, "gold", top=5); s.lok([(19, 55), (25, 55)], 1.2, 1.2, "cloth_r"); jari(s, 13, 58)
def spatula(s, r):
    s.lok([(20, 66), (24, 40)], 1.3, 1.3, "wood"); s.ell(32 + 25, 36, 4.2, 5, "metal", top=5); jari(s, 17, 54)
def celemek(ramp, lanjut):
    def f(s, r):
        s.cel([(-11, 66), (-10, 57), (12, 57), (13, 66)], ramp, 4, sh=(2, 0), keras=True); lanjut(s, r)
    return f


ORANG = {
    "o_warga1": pembeli("rami", "lumpur", "caping", "k_sawo", topi="sand", rahang=.84, kumis=True, bawa=gagang("wood", pacul)),
    "o_warga2": pembeli("teal", "bone", "kerudung", "k_terang", topi="peach", perempuan=True, bawa=celemek("bone", keranjang(("ikan" if "ikan" in RAMP else "ice", "teal")))),
    "o_warga3": pembeli("grey", "black", "botak", "k_tua", "white", tua=True, jenggot="panjang", bahu=20, bawa=gagang("wood", tongkat)),
    "o_warga4": pembeli("bata", "gandum", "cepol", "k_tua", "r_abu", topi="teal", tua=True, perempuan=True, bahu=20, bawa=gagang("wood", tongkat)),
    "o_warga5": pembeli("blue", "white", "ikat", "k_gelap", topi="cloth_r", w=12, rahang=.9, lancip=4, bahu=28, dalam=None, bawa=karung),
    "o_warga6": pembeli("peach", "white", "kepang", "skin", "r_coklat", topi="gold", perempuan=True, bahu=20, mata_h=6, bawa=keranjang(("peach", "cloth_r", "gold"))),
    "o_warga7": pembeli("bintang", "bone", "topi", "k_terang", topi="black", rahang=.64, lancip=2, bahu=21, bawa=kitab),
    "o_warga8": pembeli("dedalu", "bone", "cepol", "k_sawo", topi="cloth_r", w=12.4, rahang=.9, lancip=4.4, bahu=27, perempuan=True, bawa=celemek("white", spatula)),
    "o_bangsawan1": pembeli("purple", "gold", "topi", "k_terang", topi="purple", w=12.6, rahang=.88, lancip=4.6, bahu=28, kumis=True, bawa=kipas("bone")),
    "o_bangsawan2": pembeli("cloth_r", "gold", "sanggul", "k_terang", topi="peach", perempuan=True, bawa=kipas("peach")),
    "o_pedagang1": pembeli("bata", "gold", "topi", "k_sawo", topi="brown", w=12.4, rahang=.88, lancip=4.6, bahu=27, kumis=True, jenggot="pendek", bawa=ransel),
    "o_pedagang2": pembeli("teal", "gold", "kerudung", "k_gelap", topi="cloth_r", perempuan=True, iris="gold", bawa=ransel),
    "o_murid_l1": pembeli("r_pudar", "white", "surai", "skin", topi="white", iris="blue", bahu=21, alis=0, bawa=pedang),
    "o_murid_l2": pembeli("r_pudar", "white", "pendek", "k_sawo", "r_coklat", bahu=22, bawa=pedang),
    "o_murid_l3": pembeli("r_pudar", "white", "ikat", "k_terang", topi="white", rahang=.68, bahu=21, bawa=gagang("wood", tongkat)),
    "o_murid_p1": pembeli("r_pudar", "white", "setengah", "k_terang", topi="white", iris="blue", perempuan=True, bahu=19, mata_h=6, bawa=pedang),
    "o_murid_p2": pembeli("r_pudar", "white", "kepang", "skin", "r_coklat", topi="white", perempuan=True, bahu=19, mata_h=6, bawa=pedang),
    "o_murid_p3": pembeli("r_pudar", "white", "setengah", "k_sawo", topi="white", perempuan=True, bahu=19, bawa=gagang("wood", tongkat)),
    "o_inti_l": pembeli("r_abu", "gold", "surai", "k_terang", topi="gold", rahang=.66, lancip=2, iris="purple", bawa=kitab),
    "o_inti_p": pembeli("r_abu", "gold", "sanggul", "k_terang", topi="white", iris="purple", perempuan=True, bahu=20, bawa=kitab),
    "o_tetua_l": pembeli("r_abu", "gold", "surai", "k_tua", "white", topi="gold", tua=True, jenggot="panjang", kumis=True, bahu=22),
    "o_tetua_p": pembeli("r_abu", "gold", "cepol", "k_tua", "r_perak", topi="gold", tua=True, perempuan=True, bahu=20),
    "o_prajurit": pembeli("r_pudar", "brown", "helm", "k_sawo", topi="metal", w=11.6, rahang=.88, lancip=4, bahu=27, bawa=gagang("wood", tombak)),
    "o_pemanah": pembeli("r_pudar", "brown", "ikat", "skin", "r_coklat", topi="cloth_r", bahu=22, bawa=busur),
}


def potret(f):
    im = np.zeros((64, 320, 4), np.uint8)
    for i, r in enumerate(RAUT):
        s = P(r); f(s, r); im[:, i * 64:i * 64 + 64] = s.out()
        for j in range(i): assert (im[:, j * 64:j * 64 + 64] != im[:, i * 64:i * 64 + 64]).any(-1).sum() > 6, (RAUT[j], RAUT[i], "nyaris sama")
    return im


# ---------- tikar: digambar datar di tanah (sumbu dunia), 3 tingkat nama dagang bersebelahan
TW, TH = 60, 38
def tikar():
    im = np.zeros((TH, TW * 3, 4), np.uint8)
    y, x = np.mgrid[0:TH, 0:TW]
    rng = np.random.default_rng(3); bintik = rng.random((TH, TW))
    tepi = np.minimum(np.minimum(x, TW - 1 - x), np.minimum(y, TH - 1 - y))
    for t, (dasar, pinggir) in enumerate((("sand", "bark"), ("blue", "gold"), ("cloth_r", "gold"))):
        k = 3 + ((x // 3 + y // 2) % 2 == 0) - ((x // 3 + y // 2) % 4 == 3) if t == 0 else np.where(bintik > .9, 4, 3)      # anyaman atau kain
        c = np.array(RAMP[dasar], np.uint8)[np.clip(k, 0, 5)]
        P_ = np.array(RAMP[pinggir], np.uint8)
        if t:      # sulaman kisi dan bunga di tengah
            d = abs(x - TW / 2 + .5) * .62 + abs(y - TH / 2 + .5)
            for a in (13, 9 if t == 2 else 99): c[(abs(d - a) < .7)] = P_[3]
            c[((x + y) % 8 == 0) & (d > 17) & (tepi > 4)] = np.array(RAMP[dasar])[2]
            c[d < 3] = P_[4]
        c[tepi == 0] = P_[0]; c[tepi == 1] = P_[3]; c[tepi == 2] = P_[4 if t else 2]
        c[tepi == 3] = np.array(RAMP[dasar])[1]
        a = np.full((TH, TW), 255, np.uint8)
        rumbai = ((x == 0) | (x == TW - 1)) & (y % 2 == 0)
        a[rumbai] = 0
        im[:, t * TW:(t + 1) * TW, :3], im[:, t * TW:(t + 1) * TW, 3] = c, a
    return im


# ---------- peneduh di pojok belakang: papan nama, payung lebar, payung bertingkat berlentera. 48x64, kaki di tengah bawah
def payung():
    out = np.zeros((64, 144, 4), np.uint8)
    for t in range(3):
        c = C(48, 64)
        c.tube([(24, 62), (24, 34 if t == 0 else 14)], 1.4, "wood", top=4)
        if t == 0:
            c.poly([(11, 30), (37, 30), (37, 43), (11, 43)], "bark", 2) if hasattr(c, "poly") else c.tube([(13, 36), (35, 36)], 6.4, "wood", top=4)
            c.px([(18, 33), (19, 33), (20, 33), (19, 34), (19, 35), (17, 36), (18, 36), (19, 36), (20, 36), (21, 36), (19, 37), (19, 38), (18, 39), (20, 39)], "gold", 5)      # 市 disederhanakan
            c.px([(27, 34), (28, 34), (29, 34), (28, 35), (27, 36), (28, 36), (29, 36), (28, 37), (27, 38), (28, 38), (29, 38), (28, 39)], "gold", 4)
        else:
            for k, (y, r) in enumerate(((22, 22), (11, 13))[:t]):
                m = "blue" if t == 1 else "cloth_r"
                X, Y = c.X - 24, c.Y - y
                kubah = (np.hypot(X / r, (Y - 2) / (r * .52)) < 1) & (Y < 2 + 1.6 * abs(np.sin(X / r * np.pi * 2.5)))
                jari_ = np.floor((X / r + 1) * 3.4).astype(int)
                c.paint(kubah, m if True else m, np.where(jari_ % 2 == 0, 4, 3) - (X > r * .45), line=2)
                c.paint(kubah & (abs(Y - 1) < .8), "gold", 4, line=0)
            c.tube([(24, y - r * .5 - 3), (24, y - r * .5 + 1)], 1.3, "gold", top=5)
            for x in ((5, 43) if t == 2 else ()):
                c.seg((x, 24), (x, 28), "wood", 1); c.ell(x, 31, 3, 3.6, "fire", top=5); c.px([(x - 1, 27), (x, 27), (x + 1, 27), (x, 35)], "gold", 4)
        out[:, t * 48:t * 48 + 48] = c.out()
    return out


GAMBAR = {"wajah_" + n: (lambda f=f: potret(f)) for n, f in ORANG.items()} | {"lapak_tikar": tikar, "lapak_payung": payung}

def main(a):
    lihat = a[a.index("--lihat") + 1] if "--lihat" in a else ""
    a = [x for x in a if x not in ("--lihat", lihat)]
    L = []
    for n in GAMBAR:
        if a and not n.startswith(tuple(a)): continue
        im = Image.fromarray(GAMBAR[n]()); im.save(ART / f"{n}.png", optimize=True); L.append(im)
    if lihat:
        q = Image.new("RGBA", (660, sum(i.height + 2 for i in L[::2]) + 80), (70, 84, 96, 255)); y = [0, 0]
        for k, im in enumerate(L): q.alpha_composite(im, (330 * (k % 2), y[k % 2])); y[k % 2] += im.height + 2
        q.resize((q.width * 2, q.height * 2), 0).save(lihat)

if __name__ == "__main__":
    main(sys.argv[1:])
