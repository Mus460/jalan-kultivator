"""Gambar remake bab 1 sampai 9: tokoh baru, bangunan pulau rintis_*, peta dunia dan badainya, dinding badai, dua gambar cerita.
python tools/remake_gambar.py [nama ...]   tanpa nama: semuanya kecuali rintis_
python tools/make_iso.py rintis_           bangunan (depan, miring, dan logic/iso.gd) lewat daftar ISO di bawah"""
import sys
import numpy as np
from PIL import Image
import palette
palette.RAMP["rambut_h"] = palette._r("0c1620 14262c 22403e 386055 5c8872 9cc0a0")      # hitam kehijauan Qiao Qiao; didaftarkan sebelum make_chars membaca RAMP
palette.RAMP["kain_hampa"] = palette._r("0b0a18 16152a 25253f 3a3b58 575b7a 8a8ea8")      # warna jubah.png
import benua_orang as bo                         # noqa: E402
import make_chars as mc                          # noqa: E402
from benua_orang import ganti_kulit, geser, kepala, keriput, lembar, lengan2   # noqa: E402
from palette import ART                          # noqa: E402


# ============================================================ wajah
def baoshan(s, r):
    """Juru hitung: rapi sampai ke kumis, sempoa tidak pernah lepas."""
    s.kulit = "skin"
    R = "hair"
    geser(s, r, 30, 30)
    s.cel([(-11, -8), (-13, 3), (-10, 11), (10, 11), (12, 3), (11, -8)], R, 1, hl=0)
    s.leher(4.6)
    s.at(30, 0)
    s.bahu(24, 48, "teal")
    s.kerah("gold", y=47, dalam="bone", w=3)
    s.lipat([[(-17, 56), (-15, 65)], [(15, 56), (13, 65)]], "teal", 1)
    geser(s, r, 30, 30)
    s.muka(w=10.6, rahang=.8, lancip=3, dagu=14.6)
    s.telinga(-11, 2)
    s.cel([(-11, -1), (-12, -8), (-7, -14), (0, -16), (7, -14), (12, -8), (11, -1), (9.6, -7), (5, -11), (-3, -11), (-9, -7)], R, 2)
    for q in ([(-1, -11), (-6, -14), (-7, -16)], [(3, -11), (4, -14), (4, -16)]):
        s.grs(q, R, 1)
    s.kilau(R, -13, .04)
    s.cel([(-9, -13, 1), (-8, -22), (-3, -24), (4, -24), (9, -22), (10, -13, 1), (0, -15)], "black", 3, sh=(2, 1))      # peci juru tulis
    s.cel([(-10, -12), (0, -14.6), (11, -12), (11, -15), (0, -17.6), (-10, -15)], "gold", 3, sh=(1, 0))
    s.dot([(0, -20), (1, -20), (0, -19), (1, -19)], "teal", 5)
    s.teduh(R, "gold")
    s.mata(y=0, w=6, h=4, iris="brown", alis=R, ai=1, tebal=2, tinggi=4, lentik=False)
    s.dot([(-8, 4), (-7, 5), (-6, 5), (-5, 5), (5, 5), (6, 5), (7, 5), (8, 4)], s.kulit, 3)                             # kantung mata orang yang begadang menghitung
    s.hidung(5, 1)
    s.lok([(1, 8.4), (-3, 8.8), (-6, 10.6)], 1, .5, R, line=0)
    s.lok([(2, 8.4), (5, 8.8), (8, 10.4)], 1, .5, R, line=0)
    s.mulut(y=11, w=4, bentuk={"senyum": "naik", "marah": "turun"}.get(r))
    s.lok([(1, 14), (1, 17.4)], 1.3, .5, R, line=1)
    if r == "senyum":
        s.pipi(y=6)
    if r == "sedih":
        s.tetes([(-7, 6)])
    if r == "kaget":
        s.tetes([(11, -4)])
    s.at(32, 0)                                                             # sempoa di dada
    s.cel([(5, 49), (31, 49), (31, 64), (5, 64)], "wood", 3, sh=(1, 1), keras=True)
    s.cel([(7, 51), (29, 51), (29, 62), (7, 62)], "bone", 4, sh=(0, 0), hl=0, keras=True)
    s.dot([(x, 54) for x in range(7, 29)], "wood", 2)
    for k in range(5):
        x = 9 + k * 4
        s.dot([(x, y) for y in range(51, 62)], "wood", 1)
        for y in (52, 56 + (k * 2 + SEMPOA[r]) % 3, 60):
            s.dot([(x - 1, y), (x, y), (x + 1, y)], "cloth_r", 4)
            s.dot([(x - 1, y + 1), (x, y + 1), (x + 1, y + 1)], "cloth_r", 2)
    for k in range(3):
        s.lok([(3, 55 + k * 2.6), (7, 54.6 + k * 2.6)], 1.4, 1.2, s.kulit, line=1)


SEMPOA = {"biasa": 0, "senyum": 1, "sedih": 2, "marah": 1, "kaget": 0}


def fangyu(s, r):
    """Anak nelayan: rambut diterpa angin asin, ikat kepala, tali yang selalu sedang disimpul."""
    s.kulit = "k_sawo"
    R = "r_coklat"
    geser(s, r, 31, 30)
    for q in ([(8, -8), (17, -9), (22, -4)], [(9, -7), (16, -4), (20, 3)]):                # ujung ikat kepala
        s.lok(q, 1.6, .8, "blue")
    s.cel([(-11, -8), (-13, 3), (-10, 11), (10, 11), (12, 4), (11, -8)], R, 1, hl=0)
    s.leher(4.6)
    s.at(32, 0)
    s.bahu(23, 49, "blue")
    s.cel([(-6, 48), (7, 48), (1, 61)], s.kulit, 4, sh=(2, 0), hl=0)
    s.kerah("bone", y=48, dalam=None, w=3)
    s.lipat([[(-15, 57), (-13, 65)], [(16, 57), (14, 65)]], "blue", 1)
    geser(s, r, 31, 30)
    s.muka(w=10.6, rahang=.74, lancip=3, dagu=14)
    s.telinga(-11, 2)
    s.cel([(-12, 0), (-13, -8), (-9, -15), (-2, -18), (6, -17), (12, -10), (12, -1), (9, -7), (3, -9), (-4, -9), (-9, -6)], R, 3)
    for q in ([(9, -12), (14, -15), (16, -12)], [(-7, -12), (-13, -15), (-16, -12)], [(6, -14), (11, -20), (15, -20)], [(-5, -14), (-10, -19), (-14, -20)], [(3, -14), (3, -21), (8, -24)], [(0, -13), (-3, -20), (-7, -23)]):
        s.lok(q, 4, .4, R, mid=3.2)
    s.cel([(-12, -8), (-6, -10.6), (3, -11), (12, -8.6), (12, -5), (3, -7.6), (-6, -7), (-12, -4.4)], "blue", 4, sh=(0, 1))
    for x in (-8, -2, 4, 9):
        s.dot([(x, -8), (x + 1, -9)], "white", 5)
    for q in ([(-5, -8), (-7, -4), (-6, -2)], [(3, -8), (5, -5), (4, -3)]):                # poni lolos dari ikat kepala
        s.lok(q, 1.7, .5, R)
    s.teduh(R, "blue")
    s.mata(y=1, w=6, h=5, iris="teal", alis=R, ai=1, tebal=2, tinggi=3, lentik=False)
    s.hidung(6)
    s.dot([(-3, 5), (-6, 6), (5, 5), (7, 6), (-1, 4)], s.kulit, 2)                          # bintik matahari
    s.mulut(y=10, w=6, tawa=True, bentuk={"biasa": "naik", "marah": "teriak"}.get(r))
    s.pipi(y=6, x=7, kuat=2 if r == "senyum" else 1, ramp="cloth_r" if r == "senyum" else "peach")
    if r == "sedih":
        s.tetes([(-7, 6)])
    if r == "kaget":
        s.tetes([(11, -4), (14, 0)])
    s.at(32, 0)                                                             # tali bersimpul
    s.lok([(-22, 57), (-14, 61), (-4, 62), (4, 59)], 1.5, 1.5, "sand")
    for a, b in (((5, 57), (11, 61)), ((5, 61), (11, 56))):
        s.lok([a, b], 1.8, 1.8, "sand")
    s.lok([(11, 58), (19, 62), (25, 59)], 1.5, 1.4, "sand")
    for x in (-17, -10, -3, 14, 20):
        s.dot([(x, 60 if abs(x) < 15 else 61), (x + 1, 61 if abs(x) < 15 else 62)], "sand", 1)


def qiaoqiao(s, r):
    """Pemahat bambu: poni lurus, tatapan lurus, serutan di rambut yang tidak ia sadari."""
    s.kulit = "k_terang"
    R = "rambut_h"
    geser(s, r, 31, 29)
    s.cel([(-12, -8), (-15, 4), (-14, 17), (-9, 22), (9, 22), (14, 16), (14, 3), (12, -8), (0, -16)], R, 2, hl=0)
    s.leher(3.8)
    s.at(31, 0)
    s.bahu(20, 48, "bamboo", 2)
    s.kerah("bone", y=47, dalam="white", w=3)
    s.cel([(-13, 66), (-11, 57), (12, 57), (14, 66)], "rami", 3, sh=(2, 0), keras=True)                 # celemek bengkel
    s.lok([(-11, 57), (-9, 50)], 1.2, 1.2, "rami")
    s.lok([(12, 57), (10, 50)], 1.2, 1.2, "rami")
    geser(s, r, 31, 29)
    s.muka(w=10.6, rahang=.7, lancip=2.4, dagu=14)
    s.cel([(-12, 0), (-13, -7), (-8, -15), (0, -17.6), (8, -15), (13, -7), (12.4, 0), (10, -4.6), (4, -4.4), (-4, -4.4), (-10, -4.6)], R, 2)      # poni rata
    for x in (-8, -5, -2, 1, 4, 7):
        s.grs([(x * .5, -15), (x * .9, -10), (x, -5)], R, 1)
    s.lok([(-10, -8), (-13, 2), (-13, 12), (-11, 19)], 2.6, 1.4, R)
    s.lok([(10, -8), (13, 2), (13, 11), (11, 18)], 2.4, 1.4, R)
    s.kilau(R, -11, .05)
    s.ell(s.o[0], s.o[1] - 20, 7, 5.6, R, top=5)
    s.grs([(-4, -20), (0, -23), (4, -20)], R, 1)
    s.lok([(-11, -22), (11, -17)], 1, .9, "bamboo", top=5)                              # tusuk bambu
    for x in (-9, 8):
        s.dot([(x, -22 if x < 0 else -18), (x, -21 if x < 0 else -17)], "bamboo", 1)
    s.dot([(7, -11), (8, -12), (9, -12), (9, -11), (-7, -13), (-6, -14)], "sand", 5)         # serutan
    s.teduh(R)
    s.mata(y=2, w=7, h=5, iris="bamboo", alis=R, ai=1, tebal=1, tinggi=2, bentuk="buka" if r == "senyum" else None, sipit=1 if r in ("biasa", "senyum") else 0)
    s.hidung(6)
    s.mulut(y=11, w=4, bentuk={"senyum": "naik", "marah": "turun"}.get(r))
    s.pipi(y=7, x=7, kuat=2 if r == "senyum" else 1)
    if r == "sedih":
        s.tetes([(-7, 7)])
    if r == "marah":
        s.dot([(9, -9), (10, -10), (9, -11), (11, -9), (11, -11)], "cloth_r", 4)
    s.at(32, 0)                                                             # boneka bambu yang lucu tanpa sengaja
    s.cel([(12, 56), (23, 56), (22, 66), (13, 66)], "bamboo", 3, sh=(2, 0))
    s.ell(17.5 + 32, 50, 6, 5.4, "sand", top=5)
    s.dot([(14, 49), (15, 49), (20, 50), (20, 51)], "black", 0)
    s.dot([(16, 53), (17, 53), (18, 52)], "cloth_r", 2)
    s.lok([(17, 45), (15, 41)], .9, .5, "bamboo")
    s.lok([(18, 45), (21, 42)], .9, .5, "bamboo")
    for k in range(3):
        s.lok([(10, 58 + k * 2.4), (14, 57.6 + k * 2.4)], 1.3, 1.1, s.kulit, line=1)


def wei(s, r):
    """Pembuat garam tujuh puluh tahun: kerudung diikat kencang, dagu terangkat."""
    s.kulit = "k_sawo"
    R = "r_abu"
    geser(s, r, 31, 32)
    s.at(s.o[0], s.o[1] + 1)
    s.cel([(-13, -6), (-15, 4), (-11, 14), (11, 14), (15, 4), (13, -6)], "layang", 1, hl=0)
    s.leher(4)
    s.at(32, 0)
    s.bahu(22, 51, "grey", 2)
    s.cel([(-22, 66), (-20, 56), (-7, 50), (0, 55), (8, 50), (20, 56), (22, 66)], "bone", 2, sh=(3, 1))         # selendang tenun kasar
    s.lipat([[(-15, 55), (-12, 65)], [(15, 55), (12, 65)], [(-7, 52), (-3, 64)], [(8, 52), (4, 64)]], "bone", 1)
    for x in range(-20, 21, 5):
        s.dot([(x, 63), (x + 1, 62), (x + 2, 63)], "layang", 3)
    geser(s, r, 31, 33)
    s.muka(w=11, rahang=.86, lancip=3.6, dagu=13, pipi=1)
    s.cel([(-11, -4), (-7, -10), (0, -12), (8, -10), (11, -4), (5, -8), (0, -7.4), (-5, -8)], R, 3)                 # belahan uban di bawah kerudung
    for q in ([(0, -11), (-5, -9), (-9, -5)], [(1, -11), (6, -9), (9, -5)]):
        s.grs(q, R, 1)
    s.cel([(-14, 3), (-15, -6), (-10, -15), (0, -19), (10, -15), (15, -6), (14, 3), (11.4, -5), (7, -10.6), (0, -13), (-7, -10.6), (-11.4, -5)], "layang", 3)
    for a, b in ((-10, -9), (-5, -14), (1, -16), (7, -14), (11, -8), (-13, -3), (13, -2)):
        s.dot([(a, b)], "white", 5)
        s.dot([(a + 1, b), (a, b + 1)], "layang", 4)
    s.lok([(-13, 2), (-9, 11), (0, 16)], 2.2, 1.6, "layang")
    s.lok([(13, 2), (10, 11), (1, 16)], 2, 1.6, "layang")
    s.lok([(0, 16), (-5, 21)], 2, 1, "layang")                                                  # simpul di bawah dagu
    s.lok([(1, 16), (6, 21)], 2, 1, "layang")
    s.ell(s.o[0] + .5, s.o[1] + 16, 2.2, 2, "layang", top=5)
    s.teduh(R, "layang")
    keriput(s, 10, True)
    s.dot([(-9, 4), (-8, 5), (-10, 5), (9, 4), (8, 5), (-5, 9), (6, 9), (-6, 10), (7, 10)], s.kulit, 2)
    s.mata(y=1, w=6, h=4, iris="grey", alis=R, ai=3, tebal=2, tinggi=2, lentik=False, bentuk={"senyum": "ceria"}.get(r, "buka"), galak=1 if r == "biasa" else 0, sipit=1 if r == "biasa" else 0)
    s.hidung(5, 1)
    s.mulut(y=10, w=6, bentuk={"biasa": "miring", "senyum": "tawa", "marah": "teriak"}.get(r))
    if r == "senyum":
        s.dot([(1, 10), (2, 10)], "bibir", 1)                                                  # gigi yang tinggal sebagian
    s.pipi(y=5, x=8, kuat=2 if r == "senyum" else 1, ramp="cloth_r" if r == "senyum" else "peach")
    if r == "sedih":
        s.tetes([(-7, 6)])
    if r == "kaget":
        s.tetes([(11, -4)])


def jubah(s, r):
    """Orang Void Robes di kemah pasir: tudung gelap, janggut lama tidak dicukur, matanya kurang tidur."""
    s.kulit = "k_sawo"
    R, K = "hair", "kain_hampa"
    geser(s, r, 31, 32)
    s.cel([(-14, -6), (-16, 5), (-12, 16), (12, 16), (16, 5), (14, -6)], K, 1, hl=0)
    s.leher(4.4)
    s.at(32, 0)
    s.bahu(24, 50, K, 2)
    s.kerah("purple", y=49, dalam="grey", w=3)
    s.lipat([[(-16, 56), (-13, 65)], [(16, 56), (13, 65)]], K, 1)
    geser(s, r, 31, 32)
    s.muka(w=10.6, rahang=.84, lancip=3.4, dagu=14)
    s.cel([(-10, 6), (-6, 9), (0, 7.4), (7, 9), (10.6, 6), (8, 13), (2, 16), (-5, 14)], R, 3, sh=(1, 1))      # janggut
    s.cel([(-10.6, -3), (-6, -10), (0, -12), (7, -10), (10.6, -3), (5, -7.4), (-1, -9), (-6, -6)], R, 2)
    s.cel([(-14, 9), (-16, -5), (-11, -16), (0, -21), (11, -16), (16, -5), (14, 9), (11.6, -3), (7, -10), (0, -13), (-7, -10), (-11.6, -3)], K, 3)
    s.grs([(-12, 5), (-12.6, -5), (-8, -11), (0, -14.4), (8, -11), (12.6, -5), (12, 5)], "purple", 4)
    s.teduh(R, K)
    s.dot([(-7, 5), (-6, 5), (-5, 5), (5, 5), (6, 5), (7, 5)], s.kulit, 2)                      # kantung mata
    s.mata(y=1, w=6, h=4, iris="purple", alis=R, ai=1, tebal=2, tinggi=3, lentik=False)
    s.hidung(5, 1)
    s.mulut(y=10, w=6)
    if r == "sedih":
        s.tetes([(-7, 6)])


# ============================================================ npc_<id>
def n_baoshan(c, f):
    st = dict(robe="teal", trim="gold", sash="black", hat="black", boot="black")
    x, y = mc.npc_base(c, f, st, belly=.6)
    mc.arm(c, (x - 5, y + 2), (x - 3.4, y + 7), st)
    mc.arm(c, (x + 5, y + 2), (x + 3.4, y + 7), st)
    c.poly([(x - 5, y + 5), (x + 5, y + 5), (x + 5, y + 10), (x - 5, y + 10)], "wood", idx=3)
    c.poly([(x - 4, y + 6), (x + 4, y + 6), (x + 4, y + 9), (x - 4, y + 9)], "bone", idx=4, line=0)
    c.px([(x - 3 + k, y + 6) for k in range(0, 7, 2)] + [(x - 3 + k, y + 8 + (k == 2 + f * 2)) for k in range(0, 7, 2)], "cloth_r", 3)
    kepala(c, x, y, ["....KKKKk...", "...KjjKKkk..", "...KjKKKkk..", "..gGGGGGgg..", "..bcdddccb..", ".bcsssssrrb.", ".bsssssssrb.", ".rsEsssErrq.", ".qsessserrq.", "..rsbbbbrq..", "..bqsmmrqb..", "...qrbrq....", "....qbq....."], st)


def n_fangyu(c, f):
    st = dict(robe="blue", trim="bone", sash="sand", hair="r_coklat", boot="k_sawo")
    c.tube([(17, 8 + f), (20, 9 + f), (21, 12 + f * 2)], [1.1, 1, .6], "blue", top=5)
    x, y = mc.npc_base(c, f, st)
    lengan2(c, x, y, st, (-6, 7), (6, 7))
    for k in (0, 1.8):                                                          # gulungan tali di bahu
        c.tube([(x - 5 + k, y + 1), (x + 1 + k, y + 5), (x + 5, y + 9 - k)], .8, "sand", line=1)
    c.px([(x - 2, y + 3), (x + 1, y + 5), (x + 3, y + 7)], "sand", 2)
    c.ell(x + 6.6, y + 11, 1.8, 2.2, "sand")
    c.px([(x + 6, y + 10), (x + 6, y + 11)], "blue", 2)
    kepala(c, x, y, ["..c..cc..c..", "..cdcdcbdb..", ".bcddcddccb.", ".bcdddddccb.", ".KjKjKKjKkk.", ".bcscsscsrb.", ".bsssssssrb.", ".rsEsssErrq.", ".qsessserrq.", "..rssssrrq..", "..qrWWWrq...", "...qrrrq...."], st | {"hat": "blue"})
    ganti_kulit(c, "k_sawo")


def n_qiaoqiao(c, f):
    st = dict(robe="bamboo", trim="bone", sash="rami", hair="rambut_h", boot="brown")
    x, y = mc.npc_base(c, f, st)
    c.poly([(x - 3.6, y + 7), (x + 3.6, y + 7), (x + 4.6, 26), (x - 4.6, 26)], "rami", top=4, line=1)
    mc.arm(c, (x - 4.6, y + 2), (x - 4, y + 7), st)
    mc.arm(c, (x + 4.6, y + 2), (x + 5, y + 6), st)
    c.poly([(x + 5, y + 4), (x + 10, y + 4), (x + 9.4, y + 9), (x + 5.6, y + 9)], "bamboo", idx=3)      # boneka
    c.ell(x + 7.5, y + 2.4 + f * .4, 2.9, 2.6, "sand", top=5)
    c.px([(x + 6, y + 2), (x + 9, y + 2)], "black", 0)
    c.px([(x + 7, y + 4), (x + 8, y + 3)], "cloth_r", 2)
    kepala(c, x, y, ["....bccb....", "..GGcddcGg..", "...bccccb...", "..bcdddccb..", ".bcddddddcb.", ".bcdddddccb.", ".bcccccccba.", ".bccbcbccba.", ".bcsEssErba.", ".bcsessesba.", ".bcpsssspba.", ".abqsmsrqba.", ".ab.qrrq.ba."], st, G=("bamboo", 5), g=("bamboo", 2), p=("peach", 4))
    ganti_kulit(c, "k_terang")


def n_wei(c, f):
    st = dict(robe="grey", trim="layang", sash="bone", hair="r_abu", boot="lumpur")
    c.tube([(19.6, 13 + f), (20, 31)], .9, "wood")                                 # penggaruk garam jadi tongkat
    c.poly([(15.6, 10 + f), (23.4, 10 + f), (23.4, 13 + f), (15.6, 13 + f)], "wood", idx=4)
    c.px([(16, 9 + f), (18, 9 + f), (22, 9 + f)], "white", 5)
    x, y = mc.npc_base(c, f + 3, st, belly=1)
    c.poly([(x - 6, y + 1), (x + 6, y + 1), (x + 7, y + 6), (x, y + 9), (x - 7, y + 6)], "bone", idx=None, top=4)
    c.px([(x - 5, y + 6), (x - 3, y + 7), (x - 1, y + 8), (x + 1, y + 8), (x + 3, y + 7), (x + 5, y + 6)], "layang", 3)
    mc.arm(c, (x - 5, y + 3), (x - 3, y + 9), st)
    mc.arm(c, (x + 5, y + 3), (x + 6.4, y + 5), st)
    kepala(c, x, y, ["....KKKk....", "..KjjKKKkk..", ".KjWKKWKKkk.", ".KKKKKKKKkk.", ".KKcdddccKk.", ".KcssssrbKk.", ".KbbssbbrKk.", ".KsEssErrKk.", ".KrsssrrrKk.", "..KqsmmqKk..", "...KKjKkk...", "....KKk....."], st | {"hat": "layang"})
    ganti_kulit(c, "k_sawo")

# ============================================================ bangunan pulau: rintis_<id>_<lv>, 0 = rusak, tapak 5x4 di embun
from benua_kota import retak       # noqa: E402
from benua_sekte import Seni, _buat, rumput, tanah, tirai_bambu   # noqa: E402
from make_iso import R, acak, balok, dinding, papan, plakat, polos, ubin   # noqa: E402


def lantai_rusak(s, x0, x1, y0, y1, z, r="path"):
    s.kotak(x0, x1, y0, y1, 0, z, balok(r, 9, 4), lambda a, b, w, h: (np.where((acak(a // 6 + 3, b // 6) > .72)[..., None], R["grass"][np.where(acak(a, b) > .7, 4, 3)], R[r][np.where((a % 8 == 0) | (b % 8 == 0), 1, np.where(acak(a // 8, b // 8) > .6, 4, 3))]), None))


def semak(s, titik, h=7):
    for x, y in titik: s.rumpun(x, y, 0, h, "grass", 8)


def rangka(s, x, y0, y1, z, h, naik, bolong):
    """Atap yang tinggal sebagian: kasau telanjang, dan genteng di sisi yang bertahan."""
    my = (y0 + y1) / 2
    s.garis((-x, my, z + h), (x - 6, my, z + h - naik), "wood", 3, 2)
    for i, a in enumerate(np.arange(-x + 2, x - 6, 8)):
        t = z + h - naik * (a + x) / (2 * x)
        s.garis((a, my, t), (a, y0 if i % 3 else my - 9, z if i % 3 else z + h * .45), "bark", 3, 1.6)
        s.garis((a, my, t), (a, y1 if i % 4 != 2 else my + 8, z if i % 4 != 2 else z + h * .45), "wood", 3, 1.6)
    a, b = np.meshgrid(np.arange(-x - 2, bolong, .25), np.arange(0, 1, .012)); q, d = np.floor(a).astype(int), np.floor(b * 24).astype(int)
    k = 3 - (q % 4 == 0) + (q % 4 == 2) - (d % 5 == 4) - (acak(q // 4, d // 5 + 9) > .75)
    ada = (a < bolong - 9 * acak(d // 5 + 2, d * 0 + 5) - b * 4) & (acak(q // 5 + 21, d // 5 + 4) > .1)
    s.add(a, my + (y1 - my + 3) * b, z + h * (1 - b) + 1.6, R["roof"][np.clip(k, 0, 5)], ada)


def cerobong(s, x, y, z0, z1):
    s.kotak(x - 5, x + 5, y - 5, y + 5, z0, z1, balok("bata", 6, 4), polos("black", 1)); s.kotak(x - 6, x + 6, y - 6, y + 6, z1, z1 + 3, polos("stone", 3), polos("black", 1))


def r_dapur(lv):
    s = Seni(5, 3, max(lv, 1)); x = 33; k = dict(tiang="wood", bawah="stone")
    if lv == 0:
        lantai_rusak(s, -36, 36, -46, -3, 4)
        s.selatan(-x, x, -40, 4, 32, retak(lambda a: 26 - 9 * np.abs(np.sin(a / 13)) - (a > 40) * 9, dinding("pwp", **k))); s.timur(x, -40, -12, 4, 20, retak(lambda a: 13 - a // 6 * 1.5, dinding("p", **k)))
        s.kotak(-31, 0, -28, -17, 4, 12, retak(lambda a: 9 - 5 * (a > 22), balok("bata", 8, 4)), polos("bata", 2)); s.kotak(-26, -16, -17.2, -16.8, 4, 10, polos("black", 1))      # tungku dingin
        for a, h in ((-x + 1, 30), (0, 28), (x - 1, 15)): s.tabung(a, -11, 1.6, 4, h, "wood")
        rangka(s, x + 2, -46, -8, 29, 20, 13, -6)
        cerobong(s, 24, -33, 4, 36)
        s.garis((8, -8, 5), (34, -15, 7), "wood", 3, 3); s.garis((14, -18, 5), (24, -5, 6), "bark", 3, 2.4)
        for a, b in ((16, -20), (27, -9), (4, -13), (21, -4)): s.kotak(a, a + 5, b - 4, b, 4, 5.4, polos("roof", 3), polos("roof", 4))
        s.guci(-30, -6, 4, 3.6, 8, "volcano", None); s.cakram(-8, -6, 4.4, 4, "water", 4)      # genangan dari atap bocor
        semak(s, ((-36, -3), (-20, -2), (10, -2), (35, -6), (37, -30))); s.daun(-34, -36, 27, 5, "forest"); s.daun(-29, -38, 32, 3.6, "forest")
        return s
    z, y = s.alas(4 if lv == 1 else None, "path", tg=0, m=2, tepi=3); h = 28
    s.selatan(-x, x, -38, z, z + h, dinding("ppp", **k)); s.timur(x, -44, -14, z, z + h, dinding("wp", **k)); s.selatan(12, x, -14, z, z + h, dinding("w", **k)); s.cahaya(-8, -14, z + 14, 70)
    s.kotak(-31, 8, -28, -17, z, z + 10, balok("bata", 8, 4), polos("stone", 4))
    for a in (-22, -6)[:max(1, lv - 1)]:
        q, b = np.meshgrid(np.arange(-3.5, 3.6, .4), np.arange(0, 6.5, .4)); s.add(a + q, -16.8, z + 1 + b, R["fire"][np.clip(np.round(5 - b * .7), 1, 5).astype(int)], np.abs(q) < 3.4 - b * .35)
        s.putar(a, -22.5, z + 10, [(0, 3), (3, 5.6)], "metal"); s.cakram(a, -22.5, z + 13.4, 4.7, "gold", 4)
    for a in (-x + 1, 10): s.tabung(a, -13, 1.6, z, z + h, "wood")
    for i, a in enumerate(np.arange(-26, 8, 6)[:2 + lv * 2]): s.garis((a, -13, z + h), (a, -13, z + h - 4), "jerami", 4, .6); s.bola(a, -13, z + h - 6, 1.7, ("cloth_r", "gold", "bamboo")[i % 3], 1.3)
    if lv < 3: s.pelana(-x - 5, x + 5, -48, -7, z + h - 1, 23, "roof")
    else:
        s.genteng(-x - 6, x + 6, -50, -6, z + h - 2, 14, "roof", 17, naik=5, ujung="gold")
        s.ruang(-17, 17, -36, -20, z + h + 9, 11, "www", "w", tiang="wood", bawah="wood"); s.genteng(-24, 24, -42, -13, z + h + 18, 14, "roof", 13, naik=5, ujung="gold")
    if lv == 1:      # tambalan jerami: atapnya sudah tidak bocor, belum cantik
        a, b = np.meshgrid(np.arange(-24, -6, .3), np.arange(0, 1, .02)); s.add(a, -27 + 13 * b, z + h + 21 - 13.5 * b, R["jerami"][np.clip(3 + (acak(a * 2 + 90, b * 9) > .6) - (np.floor(b * 9) % 4 == 3), 1, 5).astype(int)])
    cerobong(s, 25, -32, z + h, z + h + 27 + lv * 2)
    for j in range(min(lv + 1, 3)):      # kayu bakar
        for i in range(4 - j): s.garis((17 + i * 5 + j * 2.5, -6, 2.5 + j * 4), (17.1 + i * 5 + j * 2.5, -1, 2.5 + j * 4), "wood", 4 - j % 2, 4)
    s.guci(-34, -5, 0, 3.6, 9, "volcano"); s.guci(-26, -4, 0, 3, 7, "teal", "water")
    if lv > 1: s.karung(-17, -4, 0, 3.4); s.putar(-9, -3.5, 0, [(0, 2.4), (3, 3.6)], "jerami"); s.bola(-10, -4, 4.4, 1.5, "cloth_r"); s.bola(-8, -4, 4.4, 1.5, "bamboo"); s.lentera(12, -8, z + 20)
    if lv > 2: s.lentera(-34, -9, z + 20); s.meja(4, -2, 0, 13, 6, 6); s.bola(2, -5, 7, 1.7, "plaster", .6); s.bola(7, -5, 7, 1.7, "plaster", .6)
    return s


def r_kebun(lv):
    s = Seni(5, 4, 1, 1); r = np.random.default_rng(4)
    petak = [(y, x0, x1) for y in (-8, -21, -34) for x0, x1 in ((-35, -4), (4, 35))]
    if lv == 0:
        s.bidang(-38, 38, -62, -3, 1, lambda a, b, w, h: (np.where((acak(a // 4 + 2, b // 4 + 7) > .55)[..., None], tanah(a, b, w, h)[0], rumput(a, b, w, h)[0]), None), "bark", 1)
        for y, x0, x1 in petak: s.kotak(x0, x1, y - 7, y + 2, 1, 2.6, lambda a, b, w, h: (papan("bark")(a, b, w, h)[0], acak(a // 6 + 1, b * 0 + 5) > .3), tanah)
        for _ in range(26): s.rumpun(r.uniform(-35, 35), r.uniform(-58, -5), 1, r.uniform(5, 11), ("grass", "jerami", "padi")[int(r.integers(3))], 6)
        for a, h in ((-32, 22), (-14, 13)): s.garis((a, -50, 1), (a + 3, -50, h), "bark", 3, 2)
        s.garis((-34, -52, 22), (-11, -48, 13), "bark", 4, 1.6)
        s.garis((10, -48, 2), (30, -52, 3), "wood", 3, 3); s.garis((14, -55, 2), (24, -43, 3), "bark", 3, 2.4)      # gubuk alat yang roboh
        a, b = np.meshgrid(np.arange(8, 34, .3), np.arange(-60, -46, .3)); s.add(a, b, 5 + (b + 60) * .35 + 1.5 * acak(a // 3, b // 3), R["jerami"][np.clip((1.6 + 2 * acak(a * 2, b // 3)).astype(int), 1, 4)], acak(a // 4 + 8, b // 4 + 1) > .16)
        s.guci(-1, -7, 1, 2.6, 5, "teal", None); s.karang(30, -14, 3, 1); s.karang(-22, -37, 2.6, 1)
        return s
    s.bidang(-38, 38, -62, -3, 1, rumput, "wood" if lv < 3 else "path", 1.6)
    hasil = [("snow", "teh"), ("purple", "bamboo"), ("fire", "teh"), ("qi", "giok"), ("cloth_r", "bamboo"), ("peach", "teh")]
    for n, (y, x0, x1) in enumerate(petak):
        s.kotak(x0, x1, y - 7, y + 2, 1, 4, papan("wood"), tanah)
        if n >= lv * 2: s.rumpun(x0 + 8, y - 2, 4, 3, "bamboo", 2); s.rumpun(x1 - 8, y - 2, 4, 3, "bamboo", 2); continue      # baru disemai
        f, d = hasil[n]
        for a in np.arange(x0 + 3.5, x1 - 1, 5.6):
            s.daun(a, y - 2.5, 6, 2.4 + lv * .2, d)
            for _ in range(1 + lv): s.bola(a + r.uniform(-2, 2), y - 2.5 + r.uniform(-2, 2), 8.4 + r.uniform(0, 2), 1, f, 1, .8)
    if lv > 1:
        for a in (-32, -14): s.tabung(a, -50, 1.1, 1, 24, "wood"); s.tabung(a, -60, 1.1, 1, 24, "wood")
        for a in np.arange(-34, -10, 4): s.garis((a, -62, 24), (a, -48, 24), "wood", 4, 1)
        for a, b in ((-28, -51), (-20, -50), (-15, -52), (-33, -52)): s.daun(a, b, 25, 3.6, "bamboo", .5); s.putar(a, b + 1, 13, [(0, 2.4), (4, 2.4), (6, 1.1), (8, 1.5), (10, .4)], "padi")
    else:
        for a in (-32, -23, -14): s.garis((a, -52, 1), (a, -52, 13), "bamboo", 4, 1.2)
        s.garis((-33, -52, 11), (-13, -52, 11), "bamboo", 3, 1)
    s.ruang(8, 30, -60, -46, 1, 18, "d" if lv < 3 else "dw", "p", tiang="wood", bawah="wood"); s.pelana(4, 34, -63, -42, 18, 13, "jerami" if lv < 3 else "roof", "jerami" if lv < 3 else "genteng")
    s.guci(-1, -6, 1, 2.6, 6, "teal", "water"); s.tong(35, -40, 1, 2.6, 6, "water")
    if lv == 3: s.lampu_batu(-35, -42, 0); s.lentera(19, -42, 14); s.kristal(0, -21, 1, 2.4, 9, "qi"); s.cahaya(0, -21, 8)
    return s


def r_bale(lv):
    s = Seni(5, 3, max(lv, 1)); x = 35; k = dict(tiang="redwood", bawah="redwood")
    if lv == 0:
        lantai_rusak(s, -38, 38, -46, -3, 5)
        s.selatan(-x, x, -40, 5, 34, retak(lambda a: 27 - 8 * np.abs(np.sin(a / 11 + 1)) - (a < 22) * 8, dinding("wpw", kaca="black", **k)))
        for a, h in ((-x, 14), (-12, 33), (12, 31), (x, 35)): s.tabung(a, -10, 2, 5, h, "redwood")
        for a, h in ((x, 33),): s.tabung(a, -38, 2, 5, h, "redwood")
        s.garis((-12, -10, 32), (x, -10, 34), "redwood", 3, 3); s.garis((-x + 2, -12, 6), (-13, -10, 26), "redwood", 3, 3)      # tiang patah bersandar
        rangka(s, x + 2, -46, -6, 32, 18, -3, -20)
        a, b = np.meshgrid(np.arange(14, 38, .25), np.arange(0, 1, .012)); q, d = np.floor(a).astype(int), np.floor(b * 24).astype(int)
        s.add(a, -26 + 23 * b, 52 - 19 * b, R["roof"][np.clip(3 - (q % 4 == 0) + (q % 4 == 2) - (d % 5 == 4), 0, 5)], (a > 14 + 8 * acak(d // 5, d * 0 + 8)) & (acak(q // 4 + 2, d // 5) > .08))
        s.selatan(-6, 16, -14, 5, 13, retak(lambda a: 8 - (a > 14) * 2, lambda a, b, w, h: (np.where(((a < 1) | (b < 1) | (b > 6))[..., None], R["gold"][2], R["blue"][1]), None)))      # papan nama jatuh
        for a, b in ((-28, -20), (-20, -6), (2, -5), (24, -7)): s.kotak(a, a + 5, b - 4, b, 5, 6.4, polos("roof", 3), polos("roof", 4))
        semak(s, ((-37, -4), (-14, -2), (22, -2), (38, -14))); s.daun(-30, -39, 24, 4.4, "forest")
        return s
    z, y = s.alas(5 if lv == 1 else None, "path", tg=14 if lv > 1 else 10, m=1, tepi=5)
    if lv == 1:      # balai terbuka: tikar, meja rendah, tirai bambu
        s.ruang(-x, x, -45, -36, z, 27, "pwp", "p", **k)
        for a in (-x, -12, 12, x): s.tabung(a, -10, 1.8, z, z + 28, "redwood")
        s.tabung(x, -24, 1.8, z, z + 28, "redwood"); s.kain(-x + 2, -14, -9.6, z + 16, z + 28, "jerami", .5, 4)
        for a in (-24, 0, 24): s.kotak(a - 7, a + 7, -28, -16, z, z + 1, polos("jerami", 4), tirai_bambu)
        s.meja(0, -20, z, 14, 6, 5); s.bola(-3, -23, z + 6, 1.5, "plaster", .7); s.bola(3, -23, z + 6, 1.5, "teal", .7); s.pelana(-x - 4, x + 4, -49, -4, z + 27, 22, "roof"); s.lentera(12, -7, z + 18)
        s.guci(33, -8, z, 2.8, 7)
    else:
        s.ruang(-x, x, -44, -15, z, 27, "wwdww", "ww", **k)
        for a in np.linspace(-x - 1, x + 1, 4): s.tabung(a, -8, 1.7, z, z + 28, "redwood")
        s.pagar(-x - 1, -12, -15, -8, z, "redwood", 6, "s"); s.pagar(12, x + 1, -15, -8, z, "redwood", 6)
        if lv == 2: s.genteng(-x - 5, x + 5, -50, -2, z + 26, 22, "roof", 20, naik=5, ujung="gold"); plakat(s, 0, -1.2, z + 25, 22, 9)
        else:
            s.genteng(-x - 5, x + 5, -50, -2, z + 26, 13, "roof", 17, naik=6, ujung=None); s.ruang(-22, 22, -36, -17, z + 35, 14, "wwww", "ww", **k); s.pagar(-25, 25, -39, -14, z + 35, "redwood", 5)
            s.genteng(-30, 30, -43, -9, z + 47, 17, "roof", 15, naik=6, ujung="gold"); plakat(s, 0, -8, z + 46, 22, 9)
        for a in (-13, 13): s.lentera(a, -6, z + 18)
        if lv == 3:
            for a in (-34, 34): s.lampu_batu(a, -1, 0, "path")
    for i, a in enumerate((-31, -23)[:lv]): s.garis((a, -4, z + .6), (a + 2.5, -4, z + .6), "cloth_r" if i else "blue", 3, 1.6)      # sandal murid
    return s


def r_gerbang(lv):
    s = Seni(5, 1, max(lv, 1)); y0, y1 = -14, -3; s.lebar = 96
    if lv == 0:
        for x0, x1, h in ((-39, -14, 14), (16, 39, 10)):
            m = retak(lambda a, h=h: h - 5 * acak(a // 5 + 3, a * 0 + h) - (a < 5) * 4 * (h < 12), balok("stone", 9, 5)); s.selatan(x0, x1, y1, 0, 16, m); s.selatan(x0, x1, y0, 0, 16, m); s.kotak(x0, x1, y0, y1, 0, h * .55, balok("stone", 9, 5), polos("stone", 4))
        for a, h in ((-15, 40), (15, 19)): s.kotak(a - 4, a + 4, y0 + 1, y1 - 1, 0, 6, balok("stone", 6, 6)); s.tabung(a, -8.5, 2.8, 6, h, "redwood")
        s.garis((-24, -8, 36), (4, -8, 29), "redwood", 3, 4); s.garis((17, -7, 3), (36, -2, 6), "redwood", 3, 4)
        a, b = np.meshgrid(np.arange(-27, -3, .25), np.arange(0, 1, .02)); q, d = np.floor(a).astype(int), np.floor(b * 14).astype(int); z = 45 - (a + 27) * .26
        for t in (-1, 1): s.add(a, -8.5 + t * 8 * b, z - 8 * b, R["roof"][np.clip((3 if t > 0 else 2) - (q % 4 == 0) + (q % 4 == 2) - (d % 5 == 4), 0, 5)], (a < -4 - 5 * acak(d // 4, d * 0 + 3)) & (acak(q // 4 + 6, d // 5) > .1))
        for a, b in ((2, -5), (8, -10), (-6, -2), (26, -1)): s.karang(a, b, 2.6, 0)
        for a, b in ((-2, -9), (12, -2)): s.kotak(a, a + 5, b - 4, b, 0, 1.6, polos("roof", 3), polos("roof", 4))
        semak(s, ((-35, -3), (-20, -3), (14, -3), (35, -4))); s.daun(-36, -8, 13, 4, "forest"); s.daun(-31, -9, 15, 3, "forest")
        return s
    h = [17, 21, 27][lv - 1]
    for x0, x1 in ((-39, -15), (15, 39)):
        if lv == 1:
            for a in np.arange(x0 + 2.4, x1 - 1, 4.8): s.putar(a, -8, 0, [(0, 2.4), (h - 5, 2.3), (h + 2, .3)], "bark")
            s.garis((x0, -5.4, 11), (x1, -5.4, 11), "wood", 4, 2); s.garis((x0, -5.4, 4), (x1, -5.4, 4), "wood", 3, 2)
        else:
            m = balok("stone", 10, 5); s.kotak(x0, x1, y0, y1, 0, h, m, ubin("stone"))
            for a in np.arange(x0, x1 - 4, 8): s.kotak(a, a + 5, y1 - 3, y1, h, h + 5, m)
            s.selatan(x0, x1, y1 + .3, h - 3, h - 1, polos("path", 4))
    H = [33, 38, 46][lv - 1]
    for a in (-15, 15): s.kotak(a - 5, a + 5, y0, y1 + 1, 0, 7 if lv < 3 else 14, balok("stone", 6, 6), polos("stone", 5)); s.tabung(a, -8, 3, 7, H + 4, "redwood")
    s.kotak(-19, 19, -10, -6, H - 7, H - 3, polos("redwood", 3)); s.kotak(-16, 16, -11, -5, H, H + 4, papan("redwood"))
    r = 11
    if lv > 1:
        a, b = np.meshgrid(np.arange(-r, r, .4), np.arange(0, H - 8, .4)); c = np.where((np.abs(a) < .6)[..., None], R["black"][0], R["redwood"][np.where(np.floor(np.abs(a)) % 5 == 0, 2, 3)]); s.add(a, -7, b, np.where(((np.floor(np.abs(a)) % 4 == 2) & (np.floor(b) % 6 == 3))[..., None], R["gold"][4], c))
        for a in (-3, 3): s.cincin(a, -6.2, 12, 1.8, 1, "gold")
    else:      # palang bambu yang bisa digeser
        for b in (6, 13): s.garis((-13, -5, b), (13, -5, b), "bamboo", 4, 2)
    s.genteng(-24, 24, y0 - 3, y1 + 6, H + 3, 13 if lv < 3 else 9, "roof", 10, naik=5, ujung="gold")
    if lv == 3: s.ruang(-11, 11, y0 + 2, y1, H + 12, 9, "ww", "w"); s.genteng(-18, 18, y0 - 2, y1 + 4, H + 19, 12, "roof", 9, naik=5, ujung="gold")
    plakat(s, 0, y1 + 4, H - 6, 22, 9)
    for a in (-17, 17): s.lentera(a, 0, H - 12)
    if lv > 1:
        for a in (-27, 27): s.kain(a - 4, a + 4, y1 + 1, 3, h - 4, "blue", .9); s.cincin(a, y1 + 2, h - 10, 2.2, 1, "gold")
    if lv == 3:
        for a in (-35, 35): s.kotak(a - 4, a + 4, y0, y1 + 1, 0, h + 9, balok("stone", 8, 5)); s.genteng(a - 6.5, a + 6.5, y0 - 1, y1 + 3, h + 8, 9, "roof", 6, naik=3, ujung=None); s.selatan(a - 1.5, a + 1.5, y1 + 1.3, h - 2, h + 4, polos("gold", 4))
    return s


ISO = {f"rintis_{n}_{lv}": (_buat(f, lv), w, d) for n, f, w, d in (("dapur", r_dapur, 5, 3), ("kebun", r_kebun, 5, 4), ("bale", r_bale, 5, 3), ("gerbang", r_gerbang, 5, 1)) for lv in range(4)}



# ============================================================ peta dunia, badai, gambar cerita
import cerita_cg as cc                          # noqa: E402
from benua_cg import kecil, petir               # noqa: E402
from cerita_kit import F, H, W, air, awan, bayer, bintang, dith, gumpal, gunung, hujan, hx, jalur_cahaya, kurva, langit, noise, tepi_dalam, topeng   # noqa: E402
from scipy import ndimage as ndi                # noqa: E402

PESISIR = [(500, 66), (462, 68), (440, 70), (424, 80), (428, 96), (408, 108), (413, 126), (397, 140), (404, 158), (388, 172), (395, 190), (383, 206), (398, 220), (392, 236), (410, 262), (500, 272)]


def _laut():
    """Laut yang sama persis dengan cerita_cg.peta_dunia, untuk menutup hiasan yang dipindah. -> gambar, topeng laut"""
    tep = np.minimum(np.minimum(X - 14, W - 15 - X), np.minimum(Y - 12, H - 13 - Y)) + (noise(W, H, 7, 8) - .5) * 14
    dl = noise(W, H, 34, 11) * .7 + noise(W, H, 9, 12) * .3
    q = dith(1.0 + (dl - .5) * 1.8 + np.clip(1 - tep / 40, 0, 1) * 2.2, hx("4c8088 68a09c 8cbcac b0d0b8 cfdcbc"))
    b = Y // 5; u, v = (X + (b % 2) * 7) % 14 - 6.5, Y % 5
    k = ((np.abs(np.hypot(u, (5 - v) * 1.3) - 6.4) < .6) | (np.abs(np.hypot(u, (5 - v) * 1.3) - 3.2) < .5)) & (noise(W, H, 16, 13) > .5) & (tep > 10)
    q[k] = (q[k] * np.array((.78, .86, .9))).astype(np.uint8)
    return q, tep > 4


X, Y = F().X, F().Y


def peta_dunia():
    c = cc.peta_dunia(); laut, m = _laut()
    hias = [(328, 138, 456, 182, -128, 54), (416, 204, 461, 249, -398, -68), (276, 200, 324, 228, 0, 0)]      # naga dan mawar angin pindah memberi tempat benua, pusaran dihapus
    asal = [(c.px[y0:y1, x0:x1].copy(), (c.px != laut)[y0:y1, x0:x1].any(-1) & m[y0:y1, x0:x1]) for x0, y0, x1, y1, _, _ in hias]
    for x0, y0, x1, y1, _, _ in hias: c.px[y0:y1, x0:x1] = laut[y0:y1, x0:x1]
    for (x0, y0, x1, y1, dx, dy), (q, beda) in zip(hias[:2], asal): c.px[y0 + dy:y1 + dy, x0 + dx:x1 + dx][beda] = q[beda]
    f = F(cahaya=(-.6, -.75)); g = topeng(kurva(PESISIR)); d = ndi.distance_transform_edt(~g)
    for r0, col in ((9, (176, 210, 190)), (6, (204, 224, 196)), (3, (240, 224, 168))): c.px[(d < r0 + (noise(W, H, 3, 9) - .5) * 3) & ~g & m] = col
    c.px[(np.abs(d - 12 - (noise(W, H, 4, 10) - .5) * 4) < .7) & m] = (92, 144, 148)
    f.isi(g & m, "grass", 3, 6, 1.8)
    n = noise(W, H, 12, 21) * .6 + noise(W, H, 4, 22) * .4
    f.put(g & m & ~tepi_dalam(g & m) & (n > .6), "grass", 4); f.put(g & m & (n < .3) & ~tepi_dalam(g & m), "forest", 3)
    f.put(g & m & (Y > 226 + n * 18) & ~tepi_dalam(g & m), "sand", 3)
    f.gores([(446, 122), (436, 140), (444, 160), (424, 176), (412, 190), (392, 192)], "water", 4, 1.6, 3, dalam=g & m)
    for q in ([(408, 246), (420, 240), (434, 246)], [(430, 254), (444, 247), (458, 252)], [(436, 238), (446, 233), (456, 238)]): f.gores(q, "sand", 1, 1.4, dalam=m); f.gores([(a, b + 1) for a, b in q], "sand", 5, 1, dalam=m)
    for x, y, w, h, salju in ((441, 92, 9, 17, 1), (459, 96, 10, 20, 1), (425, 114, 9, 17, 0), (463, 118, 9, 18, 0), (443, 120, 16, 38, 1), (416, 132, 7, 12, 0), (458, 134, 9, 15, 0)):
        q = f.isi([(x - w, y, 1), (x - w * .45, y - h * .5), (x - w * .1, y - h, 1), (x + w * .15, y - h * .92), (x + w * .5, y - h * .42), (x + w, y, 1)], "stone", 3, 3, 1.6, dalam=m)
        f.put(q & (f.X > x + (f.Y - y + h) * .12) & ~tepi_dalam(q), "stone", 2)
        if salju: z = q & (f.Y < y - h * .62 + np.abs((f.X * 3) % 7 - 3)) & ~tepi_dalam(q); f.put(z, "snow", 5); f.put(z & (f.X > x + 1), "snow", 3)
    f.rect(438, 76, 9, 6, "plaster", 3); f.rect(441, 78, 3, 4, "wood", 1); f.isi([(434, 77, 1), (438, 72), (442, 67, 1), (447, 72), (451, 77, 1)], "roof", 3, 2, 2)      # Cloudrest di puncak
    def kota(L, atap):
        for x, y, w in L:
            f.rect(x, y - 6, w, 6, "plaster", 3); f.rect(x + w // 2 - 1, y - 3, 2, 3, "fire", 4); f.isi([(x - 3, y - 5, 1), (x + 1, y - 9), (x + w / 2, y - 12, 1), (x + w - 1, y - 9), (x + w + 3, y - 5, 1)], atap, 3, 2, 2)
    kota(((432, 206, 10), (452, 206, 10)), "gold"); kota(((441, 211, 12),), "gold"); f.isi([(441, 196, 1), (447, 188, 1), (453, 196, 1)], "gold", 3, 2, 2)      # Zhaojing
    kota(((402, 172, 9), (416, 170, 9), (408, 181, 11)), "cloth_r")                    # Nine Veins Port dan dermaganya
    for x, y in ((392, 176), (390, 184)): f.rect(x - 9, y, 15, 2, "wood", 4); f.rect(x - 7, y + 2, 1, 3, "wood", 1); f.rect(x - 1, y + 2, 1, 3, "wood", 1)
    for x, y in ((436, 150), (452, 148), (460, 160), (454, 174), (434, 170), (420, 154), (412, 150), (462, 184), (426, 192), (406, 204), (400, 210), (418, 212)): f.isi([(x - 3, y, 1), (x, y - 8, 1), (x + 3, y, 1)], "forest", 3, 2, 1.6, dalam=m)
    f.a &= m; c.blit(f, 0, 0)
    gumpal(c, 112, 6, 43, (244, 244, 236), .5, .8, 418, 462, 12, 1.4); gumpal(c, 100, 5, 47, (244, 244, 236), .5, .75, 424, 462, 12, 1.4)
    return c


def peta_badai():
    """Tembok awan dari ujung ke ujung; di kadar penuh pesisir benua tidak terlihat sama sekali."""
    m = _laut()[1]; c = F(); r = np.random.default_rng(8)
    c.a[:] = False
    tepi = lambda y: 366 + 14 * np.clip((120 - y) / 20, 0, 1) + 9 * np.sin(y / 19) + 5 * np.sin(y / 7 + 2)
    k = (X > tepi(Y) + 14) & (Y > 68); c.px[k] = hx("262c4c")[0]; c.a |= k      # alas gelap: tidak ada celah ke pesisir
    for y in range(66, 262, 13):      # belakang ke depan
        awan(c, y, 300 + y, hx("171a34 262c4c 3a4468 566489 7c8caa a9b8c8"), 9, (9, 16), 5, 2.4, tepi(y) + 8, 474)
        awan(c, y + 4, 700 + y, hx("171a34 262c4c 3a4468 566489 7c8caa a9b8c8"), 3, (8, 13), 4, 2.4, tepi(y), tepi(y) + 26)
    c.px[:] = np.clip(c.px * (.86 + .3 * noise(W, H, 24, 31))[..., None], 0, 255).astype(np.uint8)
    for p, sd in ((((392, 88), (384, 112), (396, 138)), 3), (((420, 150), (408, 178), (416, 204)), 6), (((388, 196), (380, 220), (390, 244)), 9)):
        q = F(); q.a[:] = c.a; q.px[:] = c.px; petir(q, p, 1.6, (255, 250, 214), (150, 130, 255), sd, 3); c.px[c.a] = q.px[c.a]
    for _ in range(90):      # hujan miring di kaki badai, di atas laut
        y = r.uniform(80, 250); x = tepi(y) - r.uniform(2, 20)
        for k in range(6):
            a, b = int(x - k * .5), int(y + k)
            if not c.a[b, a]: c.rgb((X.astype(int) == a) & (Y.astype(int) == b), (92, 120, 150))
    c.a &= m & (Y > 58)
    return np.dstack([c.px, np.where(c.a, 255, 0)]).astype(np.uint8) * np.where(c.a, 1, 0).astype(np.uint8)[..., None]


def badai_dinding():
    """Dinding badai 256x160, bersambung kiri ke kanan; dasar dan puncaknya larut supaya bisa ditumpuk."""
    c = F(); c.a[:] = False; r = np.random.default_rng(5); w, h = 256, 160; c.px[:] = (24, 29, 56); c.a[:h, :w] = (Y + 8 * np.sin(X * np.pi / 32) > 48)[:h, :w] & (Y + 9 * np.sin(X * np.pi / 64 + 1) < 124)[:h, :w]; cols = hx("12162e 1e2442 303a5e 4a5a80 7084a2 9fb2c4")
    for y in range(34, 140, 9):
        for _ in range(9):
            x, a, sd = r.uniform(0, w), r.uniform(13, 25) * (1.1 - y / 400), int(r.integers(9999))
            y2 = y + r.normal(0, 5); q = noise(64, 64, 2.4, sd)
            for g in (-w, 0, w):      # digambar tiga kali supaya sambungannya mulus
                nx, ny = (X - x - g) / a, (Y - y2) / (a * .72); e = nx * nx + ny * ny + (q[(Y.astype(int)) % 64, (X.astype(int) - int(x) - g) % 64] - .5) * .5
                k = (e < 1) & (X < w) & (Y < h)
                c.px[k] = dith(1.5 - nx * 1.4 - ny * 1.8 + np.sqrt(np.maximum(0, 1 - e)) * 1.6 + (70 - y) / 60, cols, .6)[k]; c.a |= k
    t = np.clip(np.minimum((Y - 6) / 30, (h - Y) / 44), 0, 1); c.a &= t > bayer()
    im = np.dstack([c.px, np.where(c.a, 255, 0)]).astype(np.uint8)[:h, :w]; im[im[..., 3] == 0] = 0
    return im


def cg_kapal_timur():
    c = langit(hx("0e1228 1a2240 2c3a5c 4a6078 8098a0 c8c8a8 f0dca8"), 146, 1.3)
    c.sinar(286, 128, 170, (255, 232, 170), .75)
    gumpal(c, 20, 30, 3, (20, 24, 48), .36, .8, sy=5); gumpal(c, 52, 20, 7, (44, 56, 88), .5, .6, sy=4)
    for x0, x1, n in ((-20, 190, 26), (378, 500, 20)):      # dinding badai yang terbelah
        for k, y in enumerate((34, 62, 90, 118)): awan(c, y, 40 + k + x0, hx("10142c 1c2444 303e62 506486 7e94a8 b4c0bc"), n // 2, (18, 34), 9, 3, x0, x1 - k * 4 if x0 < 0 else x1, cahaya=(.7 if x0 < 0 else -.7, -.3))
    for a, sd in ((((34, -4), (56, 60), (40, 132)), 5), (((440, -4), (424, 50), (446, 126)), 9)): petir(c, a, 2.2, seed=sd, cabang=4)
    air(c, 142, hx("d8cca0 7c98a0 3c6c84 224c6c 143254 0c2040"), pantul=.35); jalur_cahaya(c, 286, 143, 216, (255, 240, 196), 12, 70, 4, .8, .7)
    f = F(cahaya=(.2, -.8)); x, y = 286, 148                                    # kapal tua bertambal, miring dihantam badai
    f.pita([(x - 6, y), (x - 2, y - 92)], "wood", 2.6, 5, 3); f.pita([(x + 38, y - 4), (x + 43, y - 58)], "wood", 2.6, 4, 2)
    q = f.isi([(x - 46, y - 78, 1), (x + 32, y - 88, 1), (x + 38, y - 60), (x + 30, y - 24, 1), (x - 8, y - 20), (x - 40, y - 28, 1), (x - 50, y - 52)], "rami", 3.4, 8, 2)
    for i in range(1, 5): f.gores([(x - 47 + i, y - 78 + i * 11), (x + 35 - i, y - 87 + i * 13)], "wood", 2, 1.4, dalam=q)
    for a, b, rp in ((x - 34, y - 66, "blue"), (x + 8, y - 52, "cloth_r"), (x - 18, y - 40, "bone")): f.isi([(a, b, 1), (a + 13, b - 2, 1), (a + 14, b + 10, 1), (a + 1, b + 11, 1)], rp, 3, 3, 1, dalam=q, halus=False)
    for a, b in ((x + 20, y - 72), (x - 36, y - 45)): f.a &= ~(topeng([(a, b), (a + 7, b + 3), (a + 4, b + 13), (a - 2, b + 8)]) & q)      # layar robek
    q = f.isi([(x + 24, y - 54, 1), (x + 58, y - 56, 1), (x + 62, y - 34), (x + 54, y - 14, 1), (x + 28, y - 16, 1)], "rami", 3, 6, 2)
    for i in (1, 2): f.gores([(x + 25, y - 54 + i * 13), (x + 59, y - 55 + i * 13)], "wood", 2, 1.2, dalam=q)
    q = f.isi([(x - 78, y - 30, 1), (x - 62, y - 14), (x - 20, y - 8), (x + 34, y - 9), (x + 64, y - 18), (x + 76, y - 36, 1), (x + 68, y + 8), (x + 44, y + 22), (x - 40, y + 22), (x - 64, y + 6)], "wood", 2.8, 8, 1.8)
    for i in range(1, 4): f.gores([(x - 72 + i * 4, y - 20 + i * 9), (x, y - 5 + i * 7), (x + 70 - i * 3, y - 24 + i * 9)], "wood", 1, 1, dalam=q)
    f.gores([(x - 78, y - 30), (x - 62, y - 14), (x - 20, y - 8), (x + 34, y - 9), (x + 64, y - 18), (x + 76, y - 36)], "wood", 4, 2.4)
    for a, b in ((x - 40, y + 3), (x + 18, y + 6)): f.isi([(a, b, 1), (a + 17, b - 2, 1), (a + 16, b + 6, 1), (a + 2, b + 8, 1)], "sand", 3, 2, 1, halus=False); f.dot(a + 2, b + 2, "wood", 0); f.dot(a + 14, b + 1, "wood", 0)
    r = np.random.default_rng(6)
    for i in range(15):      # orang berdesakan di geladak
        a = x - 52 + i * 7.4 + r.uniform(-1, 1); b = y - 11 - (abs(i - 7) > 4) * 4 - r.uniform(0, 3); rp = ("grey", "rami", "brown", "blue", "teal", "lumpur")[int(r.integers(6))]
        f.isi([(a - 4, b + 6, 1), (a - 3, b - 5), (a, b - 8), (a + 3, b - 5), (a + 4, b + 6, 1)], rp, 3, 2, 1.6); f.isi(np.hypot(f.X - a, f.Y - b + 11) < 3.3, ("rambut", "rambut_c", "r_abu")[i % 3], 3, 2, 1.8); f.isi(np.hypot(f.X - a + .6, f.Y - b + 10) < 1.9, "kulit", 3, 1, 1, garis=False)
    a, b = x - 60, y - 14      # Granny Wei di haluan, paling depan
    f.isi([(a - 6, b + 9, 1), (a - 5, b - 5), (a, b - 8), (a + 5, b - 5), (a + 6, b + 9, 1)], "bone", 3, 2, 1.6); f.isi(np.hypot(f.X - a, f.Y - b + 12) < 4.6, "merah", 3.6, 2, 1.8); f.isi(np.hypot(f.X - a - .5, f.Y - b + 11) < 2.4, "kulit", 3, 1, 1, garis=False)
    f.warnai((.78, .74, .82)); f.pinggir((0, -1), (255, 236, 180), 1); f.a &= f.Y < y + 13 + 2 * np.sin(f.X / 5)
    c.blit(f, 0, 0); cc.lentera_gantung(c, x - 74, y - 24, .7, .7)
    for a in range(x - 74, x + 74, 3): b = int(y + 12 + 2 * np.sin(a / 5)); c.px[b, a:a + 2] = (236, 240, 228); c.px[b + 2, a + 1] = (150, 180, 188)
    jalur_cahaya(c, x, y + 15, y + 40, (18, 30, 54), 60, 80, 7, .9, .5)
    hujan(c, 420, (170, 190, 220), 4, (8, 18), .5, .4, m=(X < 200) | (X > 372))
    f = F(cahaya=(.6, -.8)); q = f.isi([(-5, 172, 1), (150, 172, 1), (160, 182, 1), (-5, 182, 1)], "wood", 3, 4, .8, halus=False); f.rect(0, 182, 158, 5, "wood", 1)
    for a in range(12, 150, 17): f.gores([(a, 173), (a + 3, 181)], "wood", 1, 1)
    for a in (20, 74, 140): f.rect(a, 180, 7, 90, "wood", 2); f.rect(a, 180, 1, 90, "wood", 0); f.rect(a + 5, 180, 2, 90, "wood", 1)
    f.warnai((.6, .58, .76)); c.blit(f, 0, 0)
    kecil(c, 112, 177, .66, (.62, .62, .8), (255, 236, 180), (1, -1))      # pemain di ujung dermaga
    return c


def cg_titik_api():
    """Dari Fallen Sky City: benua gelap terhampar jauh di bawah, satu nyala yang tidak padam."""
    c = langit(hx("070a1e 0c1230 141c44 20305c 38507a 6c88a0"), 96, 1.2); bintang(c, 130, 74, 4)
    gumpal(c, 84, 10, 5, (110, 140, 160), .5, .5)
    m = Y > 92; n = noise(W, H, 40, 3, 9); c.px[m] = dith(.8 + (Y - 92) / 90 + (n - .5) * 1.4, hx("38546c 24405c 16304c 0e2240 0a1a34"), .8)[m]
    # benua: hamparan hitam dengan garis pantai yang nyaris tak terbaca
    g = topeng(kurva([(96, 128), (128, 112), (178, 108), (220, 101), (280, 104), (330, 99), (392, 107), (440, 114), (468, 132), (440, 152), (452, 172), (400, 186), (340, 180), (280, 194), (220, 184), (170, 190), (140, 170), (106, 158), (118, 142)])) ; q = noise(W, H, 5, 12, 2.4)
    g = ndi.gaussian_filter(g.astype(float), 3) + (q - .5) * .5 > .5
    d = ndi.distance_transform_edt(~g); c.px[(d < 2.2) & ~g] = (92, 124, 144)
    v = noise(W, H, 9, 14, 3) - np.roll(noise(W, H, 9, 14, 3), 2, 0); c.px[g] = dith(1.6 + v * 16 + (q - .5) * 1.2, hx("05060f 0a0d1c 11162a 1a2238 28324a"), .8)[g]
    f = F(cahaya=(-.5, -.8))
    for x, y, w, h in ((168, 122, 13, 13), (190, 118, 11, 10), (214, 116, 14, 15), (372, 118, 14, 13), (396, 124, 13, 15), (420, 130, 10, 9), (184, 136, 12, 11), (236, 121, 10, 9), (350, 113, 9, 8)):
        f.isi([(x - w, y, 1), (x - w * .4, y - h * .5), (x, y - h, 1), (x + w * .45, y - h * .4), (x + w, y, 1)], "malam", 2.2, 3, 1.4, garis=False)
    f.gores([(318, 104), (306, 124), (322, 142), (308, 164), (318, 183)], "malam", 4, 1.4, 2.6); f.gores([(306, 126), (276, 134), (244, 130)], "malam", 4, 1.2); c.blit(f, 0, 0)
    # kota mati: jendela tanpa lampu
    r = np.random.default_rng(3)
    for x0, y0 in ((338, 146), (232, 158), (404, 158)):
        for _ in range(16): a, b = int(x0 + r.normal(0, 9)), int(y0 + r.normal(0, 3)); c.px[b - 2:b, a:a + 3] = (46, 54, 78); c.px[b - 3, a:a + 3] = (70, 80, 104)
    x, y = 266, 146                                                              # satu titik api
    c.sinar(x, y, 74, (255, 130, 50), .6, 40); c.sinar(x, y, 22, (255, 210, 120), .9, 14)
    f = F(); f.isi([(x - 4, y + 2), (x - 3, y - 4), (x, y - 12, 1), (x + 2, y - 5), (x + 4, y + 2)], "fire", 3.8, 2, 1.4, garis=False); f.isi([(x - 2, y + 2), (x, y - 5, 1), (x + 2, y + 2)], "fire", 5, 1, 1, garis=False); c.blit(f, 0, 0)
    for k in range(26): c.px[y - 13 - k, int(x + np.sin(k * .3) * 2 + k * .35)] = (150, 120, 128) if k % 3 else (92, 84, 110)
    # sisa badai melingkar, lalu awan dekat di bawah kaki
    awan(c, 112, 6, hx("101632 1c2648 304066 50688c 84a0b4 b8ccd0"), 14, (10, 18), 7, 3, -10, 92); awan(c, 114, 9, hx("101632 1c2648 304066 50688c 84a0b4 b8ccd0"), 7, (9, 15), 6, 3, 458, 500)
    petir(c, ((470, 92), (462, 112), (474, 134)), 1.6, seed=4, cabang=3)
    awan(c, 206, 17, hx("1a2044 2c3866 48588a 7088ae a4bccc dce8e4"), 40, (16, 30), 7, 3); awan(c, 246, 19, hx("1a2044 2c3866 48588a 7088ae a4bccc dce8e4"), 34, (20, 36), 8, 3)
    f = F(cahaya=(.6, -.7)); q = f.isi([(-5, 172, 1), (44, 168), (94, 172), (118, 178, 1), (104, 196), (74, 208), (62, 232), (26, 250), (-5, 256, 1)], "stone", 2.6, 6, 1.8); f.put(q & (noise(W, H, 4, 9, 2) > .68) & ~tepi_dalam(q), "stone", 1.6)
    f.warnai((.56, .58, .86)); f.pinggir((0, -1), (170, 190, 220), 1); c.blit(f, 0, 0)
    kecil(c, 74, 178, .72, (.6, .62, .86), (255, 176, 110), (1, -1))
    return c


WAJAH = [baoshan, fangyu, qiaoqiao, wei]
GAMBAR = {"wajah_" + f.__name__: (lambda f=f: bo.potret(f)) for f in WAJAH}
GAMBAR["wajah_jubah"] = lambda: bo.potret(jubah)      # badannya memakai lembar musuh jubah.png
GAMBAR |= {"npc_" + f.__name__: (lambda n="n_" + f.__name__: lembar(24, 32, 2, globals()[n])) for f in WAJAH}
GAMBAR |= {f.__name__: f for f in (peta_dunia, peta_badai, badai_dinding, cg_kapal_timur, cg_titik_api)}


if __name__ == "__main__":
    for n in sys.argv[1:] or GAMBAR:
        if n in ISO:      # gambar saja; mendaftarkannya di logic/iso.gd lewat make_iso.py
            q = ISO[n][0](); q.gambar(n); print(n, q.depan(n, q.lebar or ISO[n][1] * 16 + 8, q.ky, True)); continue
        q = GAMBAR[n]()
        if isinstance(q, F):
            assert q.px.shape == (H, W, 3) and q.a.all(), n + ": kanvas bolong"
            q.simpan(ART / f"{n}.png", 256); print(n); continue
        if n.startswith(("wajah_", "npc_")): bo.periksa(n, q)
        Image.fromarray(q).save(ART / f"{n}.png", optimize=True)
        print(n, q.shape)
