"""Orang babak dua: wajah_<id>.png (320x64), npc_<id>.png (48x32), orang lalu-lalang o_*.png (susunan player.png), laku_lian/laku_shuo.
`python tools/benua_orang.py [nama berkas ...]`. Tanpa nama: semuanya."""
import math
import sys
import numpy as np
from PIL import Image
from palette import ART, RAMP, _r

RAMP.update({k: _r(v) for k, v in {      # didaftarkan sebelum make_chars membaca RAMP
    "seragam":  "3a3a3a 666666 8e8e8e b4b4b4 d6d6d6 f2f2f2",      # r = g = b: hanya kain yang boleh diwarnai menurut faksi
    "matahari": "3c1020 7c2420 c24a1c f08024 ffb648 ffe89a",
    "kaisar":   "4a2418 8a5420 c88c28 ecc148 fbe28a fffad2",
    "gandum":   "4a3a4a 8a7266 c0a884 e4d2a6 f8ecca fffdf0",
    "giok":     "0e2c30 1a4c48 2c7862 4ea684 8cd0a8 d2f2d4",
    "rami":     "2a2024 4a3a38 74604e 9c8668 c2ae88 e4d6b4",
    "lumpur":   "261a1e 46302c 6c4c3a 94704e bc9a70 e0c8a0",
    "dedalu":   "1c2c2a 34502e 58783c 84a24e b2ca78 dceab2",
    "nether":   "0c0820 22123e 3e226a 6236a0 9264d2 ccb0f4",
    "bintang":  "08092a 171a50 2c3582 4c5cba 8292e4 ccd4ff",
    "guntur":   "24143e 463070 6c50a4 9678d0 c2aaf0 ece0ff",
    "layang":   "3c0c22 7c1e2c b83634 e0624c f69a78 ffd6b4",
    "langit_p": "6c7098 a2a8ca ced6e8 ecf1f8 fafcff ffffff",
    "alang":    "0c1018 1c2430 303c4c 4a5868 72828e a6b4b8",
    "katak":    "1e2a2c 384a44 566c5c 7a8f76 a4b698 d2dcc0",
    "bulu":     "1a1622 342a30 564640 7c6854 a89272 d6c6a0",
    "tungku":   "2e0c18 641a1e a42c22 dc5430 f88c50 ffcc90",
    "k_tua":    "4a2a38 90604e c08a6a dfb08a f2d2ae fcecd2",
    "k_pucat":  "3a3058 7a6c90 b09cb4 dcccd4 f4ebec ffffff",
    "k_langit": "3a5a9c 6c94cc a2c4ea d2e8fa f0f9ff ffffff",
    "r_coklat": "1c1018 341f20 543428 7a523a a47a58 d0aa82",
    "r_api":    "2a0a18 5a1620 90301e c85422 f08a3c ffcc80",
    "r_abu":    "20222e 3c4050 60667a 8a909e b6bcc4 e2e4e4",
    "tanpa":    "ff00ff ff00ff ff00ff ff00ff ff00ff ff00ff",      # piksel yang dibuang sebelum disimpan
    "r_pudar":  "24283a 40485c 626c80 8690a0 aeb6c0 d8dee2",
}.items()})
import cerita_wajah as cw                        # noqa: E402
import make_chars as mc                          # noqa: E402
from cerita_wajah import RAUT, P, geser, keriput, uap   # noqa: E402
from make_chars import C, NAMES, shift           # noqa: E402


# ============================================================ wajah
def uban(s, R, L, i=4):
    for q in L:
        s.lok(q, .8, .5, R, line=0, top=i)


def gutao(s, r):
    """Penyapu empat puluh tahun: datar. Senyumnya cuma setengah sudut bibir."""
    s.kulit = "k_tua"
    R = "r_abu"
    s.at(32, 0)
    s.lok([(20, 66), (24, 24)], 1.5, 1.4, "wood")                              # sapu terbalik di bahu
    s.cel([(20, 26), (18, 6), (22, 2), (27, 1), (31, 5), (29, 26)], "sand", 3, sh=(2, 0), keras=True)
    s.lipat([[(21, 24), (20, 7)], [(24, 24), (24, 4)], [(27, 24), (28, 6)]], "sand", 1)
    s.lok([(20, 24), (28, 24)], 1.5, 1.5, "cloth_r")
    geser(s, "biasa" if r == "senyum" else r, 29, 30)
    s.cel([(-11, -8), (-13, 4), (-10, 12), (10, 12), (13, 4), (11, -8)], R, 1, hl=0)
    s.leher(4.4)
    s.at(30, 0)
    s.bahu(23, 48, "rami")
    s.kerah("lumpur", y=47, dalam="bone", w=3)
    s.lipat([[(-15, 56), (-13, 65)], [(15, 57), (13, 65)]], "rami", 1)
    s.cel([(-19, 56), (-12, 55), (-11, 62), (-18, 63)], "blue", 2, sh=(1, 1), keras=True)           # tambalan
    s.dot([(-19, 57), (-19, 60), (-16, 55), (-13, 54), (-11, 58), (-11, 61), (-14, 63), (-17, 63)], "bone", 4)
    s.at(32, 0)
    for k in range(3):
        s.lok([(18, 53 + k * 2.6), (24, 52 + k * 2.6)], 1.4, 1.3, s.kulit, line=1)
    geser(s, "biasa" if r == "senyum" else r, 29, 30)
    s.muka(w=10, rahang=.76, lancip=3, dagu=16, dahi=16)
    s.telinga(-11, 2, 2.6, 4.2)
    s.cel([(-11, -2), (-12, -9), (-7, -15.6), (0, -17.4), (7, -15.6), (12, -9), (11, -2), (9.4, -9), (3, -13), (-3, -13), (-9, -9)], R, 3)
    s.grs([(-8, -10), (-3, -15), (-1, -17)], R, 1)
    s.grs([(8, -10), (4, -15), (1, -17)], R, 1)
    s.ell(s.o[0], s.o[1] - 19, 3.6, 3.2, R, top=4)
    s.lok([(-6, -20.5), (7, -18)], .8, .8, "wood")                             # tusuk dari ranting
    s.lok([(-3, -20), (-6, -24)], .7, .4, R)
    s.lok([(9, -13), (13, -16)], .7, .4, R)
    s.teduh(R)
    keriput(s, 10, True)
    s.dot([(-8, 1), (-9, 2), (-8, 3)], s.kulit, 2)
    s.mata(y=1, w=6, h=3 if r != "kaget" else 4, iris="grey", alis=R, ai=2, tebal=2, tinggi=3, lentik=False, bentuk="buka" if r != "senyum" else "ceria")
    if r == "biasa":                                                # kelopak berat
        s.dot([(x, -1) for x in (-7, -6, -5, -4, -3, 4, 5, 6, 7, 8)], s.kulit, 2)
    s.hidung(6, 1)
    s.lok([(1, 16), (1, 20), (0, 25)], 2, .5, R, mid=1.6)
    s.lok([(0, 9.6), (-5, 11)], .9, .5, R, line=0)
    s.lok([(3, 9.6), (7, 11)], .9, .5, R, line=0)
    s.mulut(y=11, w=5, bentuk={"senyum": "miring", "marah": "turun", "sedih": "lurus"}.get(r))
    if r == "sedih":
        s.tetes([(-6, 6)])
    if r == "marah":
        s.dot([(9, -9), (10, -10), (9, -11), (11, -9), (11, -11)], "cloth_r", 3)


def xiaoman(s, r):
    """Bekas pencopet: rambut asal ikat, cengiran sebelah, koin yang tadi masih milikmu."""
    s.kulit = "skin"
    R = "r_coklat"
    geser(s, r, 31, 30)
    for q in ([(8, -13), (18, -20), (25, -15), (27, -4)], [(8, -12), (19, -14), (23, -6), (22, 3)], [(8, -14), (15, -23), (23, -24)]):
        s.lok(q, 2.6, .6, R, mid=3.6)
    s.lok([(9.4, -17), (12, -9)], 1.7, 1.7, "scale_g")                           # ikatan dari potongan kain
    s.cel([(-11, -8), (-13, 3), (-11, 12), (10, 12), (12, 4), (11, -8)], R, 1, hl=0)
    s.leher(3.8)
    s.at(32, 0)
    s.bahu(21, 49, "scale_g", 2)
    s.kerah("bone", y=47, dalam="cloth_r", w=3)
    s.lipat([[(-13, 57), (-12, 65)], [(14, 56), (12, 65)]], "scale_g", 1)
    s.cel([(-19, 55), (-13, 53), (-11, 60), (-17, 62)], "gold", 2, sh=(1, 1), keras=True)
    s.dot([(-19, 57), (-17, 53), (-14, 52), (-11, 56), (-12, 61), (-15, 62)], "bone", 4)
    geser(s, r, 31, 30)
    s.muka(w=10.4, rahang=.66, lancip=2, dagu=13.4)
    s.telinga(-11, 1.5, 2.2, 3.4)
    s.cel([(-11.4, -1), (-12.4, -8), (-8, -15), (0, -17), (8, -15), (12, -8), (11.6, 0), (9, -6), (2, -9), (-8, -6)], R, 2)
    for q in ([(4, -15), (-4, -12), (-10, -5), (-12, 1)], [(4, -15), (-1, -10), (-5, -6), (-6, -3)], [(4, -15), (3, -10), (0, -6), (1, -3.6)], [(5, -15), (9, -10), (11, -4), (12.6, 4)]):
        s.lok(q, 2.6, .4, R)
    s.lok([(-6, -14), (-11, -18), (-10, -21)], 1.4, .4, R)
    s.lok([(-2, -16), (-4, -21)], 1.2, .4, R)
    s.lok([(-10, -3), (-13, 5), (-11, 12)], 1.5, .5, R)
    s.kilau(R, -12.5, .05)
    s.teduh(R)
    s.mata(w=7, h=6, iris="gold", alis=R, ai=0, tinggi=3, lentik=True, lirik={"biasa": 1, "marah": 1}.get(r, 0), sipit=1 if r == "biasa" else 0,
           bentuk="buka" if r != "senyum" else "ceria", warna_bulu=R)
    s.hidung()
    s.dot([(-6, 5), (-4, 6), (-7, 7), (6, 5), (8, 6)], s.kulit, 2)                # bintik
    s.mulut(y=9, w={"senyum": 6, "marah": 6}.get(r, 5), bentuk={"biasa": "miring", "senyum": "tawa", "marah": "teriak"}.get(r))
    if r in ("biasa", "senyum"):
        s.dot([(3, 10)], "white", 5)                                            # gingsul
    if r in ("marah", "kaget"):                                                 # ketahuan kagum
        s.pipi(kuat=2)
    if r == "sedih":
        s.tetes([(-7, 5)])
    s.lok([(-6, -2.8), (-9, -4.8)], .7, .6, "bone", line=0)                       # plester di pelipis
    y = {"kaget": 0, "senyum": -3}.get(r, 0)                                    # koin
    s.at(32, 0)
    if r != "sedih":
        s.ell(53, 48 + y, 4.4, 4.4, "gold", top=5)
        s.dot([(20, 47 + y), (21, 47 + y), (20, 48 + y), (21, 48 + y)], "gold", 1)
    for k in range(3):
        s.lok([(15 + k * 3.4, 60), (17.4 + k * 3, 53.6)], 1.5, 1.2, s.kulit, line=1)
    s.lok([(15, 62), (24, 62)], 2.6, 2.4, s.kulit, line=1)
    s.lok([(12, 66), (26, 66)], 2.2, 2.2, "bone")


def ayam(s, x, y, r):
    """Jenderal. Raut mukanya selalu lebih besar daripada raut tuannya."""
    n = {"kaget": -2, "sedih": 2}.get(r, 0)
    s.lok([(x - 5, y + 5), (x - 11, y - 1 if r != "sedih" else y + 7)], 3, 1.4, "bone")
    s.lok([(x - 5, y + 4), (x - 12, y + 3 if r != "sedih" else y + 9)], 2.4, 1, "r_api")
    s.ell(32 + x, y + 5, 7, 5.6, "bone", top=5)
    s.lok([(x + 3, y + 4), (x + 4, y - 4 + n)], 4, 3.2, "bone", top=5)
    for k in (0, 2.6, 5):
        s.ell(32 + x + 2 + k, y - 8 + n - (k == 2.6) * 1.2, 1.5, 1.8, "cloth_r", line=1)
    s.cel([(x + 7, y - 6 + n), (x + 12, y - 4 + n), (x + 7, y - 2.4 + n)], "gold", 4, sh=(0, 1), hl=0, keras=True)
    if r in ("kaget", "marah"):
        s.cel([(x + 7, y - 2.6 + n), (x + 11, y - 1 + n), (x + 7, y - .4 + n)], "gold", 3, sh=(0, 0), hl=0, keras=True)
    s.ell(32 + x + 7, y + .6 + n, 1.4, 2, "cloth_r", line=1)
    if r == "senyum":
        s.dot([(x + 3, y - 5 + n), (x + 4, y - 6 + n), (x + 5, y - 5 + n)], "black", 1)
    else:
        s.dot([(x + 4, y - 5 + n), (x + 4, y - 4 + n)] + ([(x + 5, y - 5 + n), (x + 5, y - 4 + n)] if r == "kaget" else []), "black", 0)
    if r in ("biasa", "marah"):
        s.dot([(x + 3, y - 7 + n), (x + 4, y - 6 + n), (x + 5, y - 6 + n)], "black", 1)
    s.grs([(x - 4, y + 3), (x - 1, y + 6), (x + 2, y + 5)], "bone", 2)


def heshi(s, r):
    """Badan sebesar pintu, mata selembut orang yang baru bangunin ayamnya pelan-pelan."""
    s.kulit = "k_sawo"
    geser(s, r, 28, 27)
    s.leher(8.4, 46)
    s.at(30, 0)
    s.cel([(-31, 66, 1), (-30, 54), (-22, 46), (-8, 43), (8, 43), (24, 46), (33, 54), (34, 66, 1)], s.kulit, 3, sh=(3, 1))
    s.cel([(-16, 66), (-17, 47), (-9, 43), (-4, 52), (6, 52), (10, 43), (19, 47), (18, 66)], "rami", 3, sh=(3, 1), keras=True)     # rompi kuli
    s.lipat([[(1, 53), (1, 65)], [(-11, 54), (-10, 65)], [(13, 54), (12, 65)]], "rami", 1)
    s.grs([(-24, 53), (-25, 58), (-22, 62)], s.kulit, 2)
    geser(s, r, 28, 27)
    s.muka(w=12.6, rahang=.94, lancip=6, dagu=16, dahi=17)
    s.telinga(-13.4, 2, 2.6, 4)
    s.cel([(-13.4, -2), (-13.4, -12), (-8, -18.6), (6, -19), (13, -12.6), (13.4, -2), (11, -8), (8, -11), (-7, -11), (-11, -8)], "hair", 2)
    for x in (-10, -6, -2, 2, 6, 10):                                          # cepak
        s.lok([(x, -15 - (11 - abs(x)) * .2), (x + .6, -20 + abs(x) * .3)], 1.2, .4, "hair")
    s.teduh("hair")
    s.mata(y=1, w=5, h=5, iris="brown", jarak=4, tebal=3, tinggi=3, lentik=False)
    s.hidung(6, 1)
    s.mulut(y=11, w=6, bentuk={"biasa": "lurus", "senyum": "naik", "marah": "turun"}.get(r))
    s.grs([(-10, 6), (-8, 9)], s.kulit, 5)                                       # serpihan batu lama
    if r == "senyum":
        s.pipi(y=6, x=8, kuat=2, ramp="bibir")
    if r == "sedih":
        s.tetes([(-8, 6), (9, 6)])
    if r == "kaget":
        s.tetes([(12, -4)])
    s.at(32, 0)
    ayam(s, 19, 35, r)


def yuze(s, r):
    """Tuan muda yang kabur: dagu terangkat, jubah mahal yang lambangnya disobek, lentera kecil yang selalu 'kebetulan' menyala."""
    s.kulit = "k_terang"
    R = "hair"
    geser(s, r, 30, 29)
    s.lok([(-1, -19), (-12, -23), (-20, -14), (-20, 2), (-25, 16)], 2.8, .7, R, mid=4.8)
    s.lok([(-2, -18), (-13, -18), (-17, -5), (-16, 10), (-20, 24)], 2.2, .6, R, mid=3.4)
    s.cel([(-11, -8), (-12, 4), (-10, 12), (10, 12), (12, 4), (11, -8)], R, 1, hl=0)
    s.leher(4.2)
    s.at(31, 0)
    s.bahu(23, 47, "matahari", 3)
    s.kerah("black", y=46, dalam="white", w=3, bi=3)
    s.lipat([[(-15, 56), (-13, 65)], [(15, 56), (13, 65)]], "matahari", 1)
    s.cel([(-21, 53), (-13, 52), (-12, 60), (-20, 61)], "tungku", 2, sh=(0, 0), hl=0, keras=True)       # bekas lambang matahari
    s.dot([(-22, 54), (-20, 51), (-17, 51), (-12, 54), (-11, 58), (-14, 61), (-18, 62), (-21, 59)], "gandum", 4)
    s.dot([(-17, 55), (-16, 57), (-15, 55), (-18, 58)], "matahari", 4)
    geser(s, r, 30, 28 if r in ("biasa", "marah") else 29)
    s.muka(w=10, rahang=.66, lancip=2.1, dagu=14.6)
    s.telinga(-10.6)
    s.cel([(-11, -1), (-12, -8), (-7, -15.4), (0, -17.4), (7, -15.4), (12, -8), (11, -1), (9, -8), (4, -13), (-2, -13), (-9, -7)], R, 2)
    s.lok([(-1, -16), (-6, -12), (-9.4, -5), (-9, 3)], 2.3, .5, R)
    s.lok([(1, -16), (7, -12), (10.6, -5), (10.6, 4)], 2.5, .5, R)
    s.lok([(1, -16), (3, -12), (2, -8), (4, -5)], 1.4, .4, R)
    s.kilau(R, -13, .05)
    s.teduh(R)
    s.cel([(-5, -16.5), (-5.4, -21), (-2, -19.6), (0, -23), (2, -19.6), (5.4, -21), (5, -16.5)], "gold", 4, sh=(1, 1), line=2, keras=True)    # mahkota kecil
    s.dot([(0, -19)], "lava", 4)
    s.mata(w=7, h=5, iris="fire", alis=R, ai=0, tinggi=4, galak=1 if r == "biasa" else 0, sipit=1 if r == "biasa" else 0, lentik=False, warna_bulu=R,
           lirik=1 if r in ("biasa", "senyum") else 0, bentuk="buka")
    if r == "biasa":                                                          # memandang dari atas
        s.dot([(x, -2) for x in (-6, -5, -4, -3, 5, 6, 7)], s.kulit, 3)
    s.hidung(5)
    s.mulut(y=10, w=4 if r != "kaget" else 5, bentuk={"senyum": "miring", "marah": "geram", "biasa": "turun"}.get(r))
    if r == "senyum":
        s.pipi(kuat=1)
    if r == "sedih":
        s.dot([(-6, 4), (-5, 4), (6, 4), (7, 4)], s.kulit, 2)
        s.tetes([(8, 6)])
    if r == "kaget":
        s.tetes([(10, -4), (-9, 3)])
    s.at(32, 0)                                                               # lentera
    x, y = 23, 48 if r != "kaget" else 44
    s.lok([(x - 9, y + 13), (x, y - 9)], .8, .8, "wood", line=1)
    s.ell(32 + x, y + 2, 5.4, 6, "lava", top=5)
    s.dot([(x, y), (x + 1, y), (x, y + 1), (x, y + 2), (x + 1, y + 2), (x, y + 3), (x - 1, y + 1)], "lava", 5)
    for a in (-4, 8):
        s.lok([(x - 3, y + a), (x + 3, y + a)], 1, 1, "gold")
    if r == "kaget":                                                          # didekap dengan dua tangan
        for k in range(3):
            s.lok([(x - 6, y + k * 2.6), (x - 2, y + 1 + k * 2.6)], 1.4, 1.2, s.kulit, line=1)
            s.lok([(x + 7, y + 4 + k * 2.6), (x + 3, y + 4 + k * 2.6)], 1.4, 1.2, s.kulit, line=1)


def qian7(s, r):
    """Nomor tujuh. Warnanya sedikit lebih pudar dari orang lain, dan rautnya berubah sedikit sekali."""
    s.kulit = "k_terang"
    R = "r_pudar"
    geser(s, "biasa", 32, 30)
    s.cel([(-12, -8), (-14, 4), (-13, 15), (-9, 19), (9, 19), (13, 15), (13.6, 4), (12, -8), (0, -16)], R, 2, hl=0)
    s.leher(3.8)
    s.at(32, 0)
    s.bahu(20, 49, "r_pudar", 3)
    s.kerah("white", y=47, dalam="white", w=2.8, bi=3)
    s.lipat([[(-12, 57), (-11, 65)], [(13, 57), (12, 65)]], "r_pudar", 2)
    geser(s, "biasa", 32, 30)
    s.muka(w=10, rahang=.68, lancip=2.2, dagu=13.4)
    s.cel([(-12, 5), (-12.8, -7), (-8, -15), (0, -17), (8, -15), (12.8, -7), (12, 5), (9.6, -3), (0, -6), (-9.6, -3)], R, 3, sh=(2, 1))
    for q in ([(0, -15), (-6, -11), (-9, -5), (-8.6, 1)], [(0, -15), (-3, -10), (-5, -5), (-4, 0)], [(1, -15), (1, -9), (-1, -5), (1, -2.6)], [(1, -15), (5, -10), (5, -6), (7, -3)], [(2, -15), (9, -10), (11, -3), (11, 5)]):
        s.lok(q, 2.3, .5, R)
    s.lok([(-10, -6), (-13, 4), (-11.4, 13), (-13, 19)], 1.9, .7, R, mid=2.4)
    s.lok([(10, -6), (13, 4), (11.4, 13), (13, 19)], 1.8, .7, R, mid=2.2)
    s.teduh(R)
    s.mata(y=1, w=6, h=5, iris="water", alis=R, ai=1, tinggi=2, lentik=False, warna_bulu=R, bentuk={"senyum": "tutup"}.get(r, "buka"), sipit=1 if r in ("biasa", "marah") else 0)
    s.lok([(-3, -13), (-6, -7), (-7.4, -1), (-7, 4)], 2, .5, R)                      # poni menutup separuh mata
    s.hidung(6)
    s.mulut(y=10, w=4 if r != "kaget" else 4, bentuk={"marah": "lurus", "kaget": "bulat"}.get(r))
    if r == "senyum":
        s.pipi(y=6)
    if r == "sedih":
        s.tetes([(7, 6)])
    if r == "marah":
        s.dot([(-3, -3), (4, -3), (0, -4), (2, -4)], s.kulit, 2)
    s.at(32, 0)                                                              # papan absen bernomor tujuh, dipegang di dada
    y = {"senyum": 47, "sedih": 53, "kaget": 48}.get(r, 50)
    s.grs([(-7, 47), (0, y), (9, 47)], "cloth_r", 3)
    s.cel([(-5, y), (8, y), (8, y + 14), (-5, y + 14)], "wood", 4, sh=(2, 1), keras=True)
    s.dot([(x, y + 6 - (x > 3)) for x in range(-2, 7)] + [(2, y + 3), (2, y + 4), (2, y + 5), (2, y + 6), (2, y + 7), (2, y + 8), (3, y + 9), (4, y + 9), (5, y + 9), (6, y + 8)], "wood", 0)      # 七
    acak = np.random.default_rng(3).random((64, 64))                            # tepinya nyaris hilang
    s.r[(abs(s.X - 32) > 17 + acak * 8) & (s.Y > 46) & ((s.X.astype(int) + s.Y.astype(int)) % 2 == 0)] = -1


def bibisun(s, r):
    """Tahu semua kapal dan semua utang, termasuk utangmu."""
    s.kulit = "k_sawo"
    R = "hair"
    geser(s, r, 30, 30)
    s.ell(s.o[0] - 6, s.o[1] - 17, 7, 6, R, top=4)                                # sanggul miring
    s.grs([(-11, -18), (-6, -22), (-2, -18), (-6, -14)], R, 1)
    s.lok([(-15, -22), (1, -14)], .9, .9, "gold", top=5)
    s.ell(s.o[0] - 15.5, s.o[1] - 22.5, 2, 2, "cloth_r")
    s.cel([(-13, -8), (-14, 4), (-11, 12), (11, 12), (14, 4), (12, -8)], R, 1, hl=0)
    s.leher(5)
    s.at(32, 0)
    s.bahu(26, 48, "peach", 2)
    s.cel([(-6, 47), (7, 47), (1, 56)], s.kulit, 4, sh=(2, 0), hl=0)
    s.kerah("teal", y=47, dalam=None, w=3.4)
    s.cel([(-13, 66), (-12, 58), (12, 58), (14, 66)], "teal", 3, sh=(2, 0), keras=True)
    s.lipat([[(-19, 56), (-17, 65)], [(19, 56), (17, 65)]], "peach", 1)
    for x, y in ((-20, 59), (-16, 52), (21, 60), (18, 53)):
        s.dot([(x, y - 1), (x - 1, y), (x + 1, y), (x, y + 1)], "peach", 4)
        s.dot([(x, y)], "gold", 5)
    geser(s, r, 30, 30)
    s.muka(w=12, rahang=.86, lancip=4, dagu=14, pipi=.8)
    s.cel([(-12.8, 0), (-13, -8), (-8, -15), (0, -17), (8, -15), (13, -8), (12.6, 0), (10, -7), (2, -12), (-9, -6)], R, 2)
    s.lok([(3, -15), (-5, -12), (-10, -6), (-12, 1)], 2.6, .8, R)
    s.lok([(3, -15), (8, -11), (12, -5), (12.4, 2)], 2.4, .8, R)
    uban(s, "r_perak", [[(4, -15.4), (-3, -13), (-9, -8)], [(5, -15), (9, -11), (11.6, -5)]])
    s.lok([(11, -2), (14, 5), (12, 10)], 1, .4, R)
    s.kilau(R, -13.5, .05)
    s.teduh(R)
    keriput(s, 11)
    s.mata(w=7, h=5, iris="brown", alis=R, ai=0, tebal=1, tinggi=4, bentuk="buka" if r != "senyum" else "ceria", kiri=None, lirik=-1 if r == "biasa" else 0, sipit=1 if r == "biasa" else 0)
    s.hidung(5)
    s.mulut(y=10, w=6, bibir="cloth_r" if r != "senyum" else None, bentuk={"biasa": "miring", "senyum": "tawa", "marah": "teriak"}.get(r))
    s.dot([(-4, 10)], R, 0)                                                     # tahi lalat pemilik warung
    s.pipi(y=5, x=8, kuat=2 if r == "senyum" else 1, ramp="peach")
    s.grs([(-12, 5), (-14, 8), (-12, 11), (-10, 8), (-12, 5)], "gold", 4)
    if r == "sedih":
        s.tetes([(-7, 6)])
    if r == "kaget":
        s.tetes([(11, -4)])
    s.at(32, 0)                                                              # buku utang dan kuas
    s.cel([(12, 50), (27, 47), (30, 63), (15, 66)], "cloth_r", 3, sh=(2, 1), keras=True)
    s.cel([(16, 53), (25, 51), (26, 56), (17, 58)], "bone", 4, sh=(0, 0), hl=0, keras=True)
    s.dot([(18, 54), (20, 54), (22, 53), (19, 56), (21, 55), (23, 55)], "black", 1)
    for k in range(3):
        s.lok([(11, 57 + k * 2.6), (16, 56.4 + k * 2.6)], 1.4, 1.2, s.kulit, line=1)


def lian(s, r):
    """Putri yang menghitung gandum: rapi, kerah tertutup, setangkai gandum di tempat orang lain menaruh emas."""
    s.kulit = "k_terang"
    R = "hair"
    geser(s, r, 32, 30)
    s.cel([(-12, -8), (-14, 4), (-13, 20), (-15, 34), (15, 34), (14, 20), (14, 4), (12, -8), (0, -16)], R, 2, hl=0)
    s.leher(3.8, 48)
    s.at(32, 0)
    s.bahu(20, 49, "gandum", 4)
    s.cel([(-6, 45), (-3, 50), (1, 52), (6, 50), (8, 45), (12, 50), (3, 66), (-1, 66), (-11, 50)], "giok", 3, sh=(2, 0))     # kerah tegak giok
    s.grs([(-6, 45), (-2, 50), (1, 53), (5, 50), (8, 45)], "gold", 4)
    s.grs([(-11, 51), (-4, 59), (0, 65)], "gold", 4)
    s.grs([(12, 51), (6, 59), (3, 65)], "gold", 3)
    s.ell(33, 54.5, 1.8, 1.8, "gold", top=5)
    s.lipat([[(-14, 57), (-12, 65)], [(15, 57), (13, 65)]], "gandum", 2)
    for a in (-1, 1):                                                           # sulam bulir padi di bahu
        s.grs([(a * 17, 63), (a * 15, 58), (a * 12, 54)], "gold", 3)
        s.dot([(a * 17, 59), (a * 13, 58), (a * 15, 56), (a * 18, 61), (a * 14, 61)], "gold", 4)
    geser(s, r, 32, 30)
    s.muka(w=9.9, rahang=.62, lancip=1.7, dagu=14)
    # sanggul rendah rapi
    s.ell(s.o[0] - 1, s.o[1] - 18.5, 6.6, 4.8, R, top=4)
    s.grs([(-6, -19), (-1, -22), (4, -19), (0, -17), (-3, -18)], R, 1)
    s.cel([(-11.6, 1), (-12, -8), (-7, -15.4), (0, -17), (7, -15.4), (12, -8), (11.6, 1), (9.4, -4), (3, -10.4), (-9, -4)], R, 2)
    s.lok([(3, -15), (-4, -11), (-8.4, -6), (-10, 3)], 3, .7, R)
    s.lok([(3, -15), (-1, -10.6), (-5, -7.4), (-7, -4)], 2.2, .4, R)
    s.lok([(3, -15), (7, -11), (9.6, -6), (11, 3)], 2.8, .7, R)
    s.lok([(-10.6, -3), (-13, 7), (-11.6, 18), (-14, 31)], 2.1, .8, R, mid=2.6)
    s.lok([(10.8, -3), (13, 7), (12, 18), (14, 31)], 2, .8, R, mid=2.4)
    s.kilau(R, -13, .05)
    s.teduh(R)
    s.lok([(-5.6, -17), (4, -17)], 1.2, 1.2, "giok", top=5)
    s.lok([(5, -17), (12, -20), (17, -25)], .7, .6, "gold", line=1)                   # gandum
    for k in range(4):
        x, y = 10 + k * 2.1, -19 - k * 1.7
        s.lok([(x, y), (x - 1.6, y - 2.4)], 1.1, .6, "kaisar", top=5, line=1)
        s.lok([(x, y), (x + 2.6, y + .2)], 1.1, .6, "kaisar", top=5, line=1)
    s.grs([(17, -25), (20, -28)], "gold", 3)
    s.grs([(-10.8, 5), (-11.4, 8)], "gold", 4)
    s.lok([(-11.4, 9), (-11.6, 13)], 1.1, .7, "giok", top=5)
    s.mata(w=7, h=5, iris="giok", alis=R, ai=0, tinggi=3, galak=.6 if r == "biasa" else 0, bentuk="buka" if r != "senyum" else "ceria", warna_bulu=R)
    s.hidung()
    s.mulut(y=9, w=5, bibir="bibir", bentuk={"senyum": "naik", "marah": "turun", "biasa": "miring"}.get(r))
    if r == "senyum":
        s.pipi(kuat=2)
    if r == "sedih":
        s.tetes([(-7, 5)])
    if r == "kaget":
        s.pipi()


def shuo(s, r):
    """Juara turnamen yang lebih bangga pada kuahnya. Rambut merah berantakan, luka di alis, sendok sayur di samping golok."""
    s.kulit = "k_sawo"
    R = "r_api"
    s.at(32, 0)
    s.lok([(13, 54), (22, 33)], 1.7, 1.7, "black")                              # gagang golok
    s.lok([(18, 33), (27, 37)], 1.3, 1.3, "gold", top=5)
    s.lok([(-14, 54), (-24, 30)], 1.1, 1.1, "wood", line=1)                        # sendok sayur
    s.ell(7, 27, 4.6, 5.2, "metal", rot=-.4)
    s.ell(7.4, 27.4, 2.6, 3, "metal", rot=-.4, line=0, dim=2)
    geser(s, r, 32, 28)
    s.lok([(-2, -17), (-11, -22), (-18, -17), (-19, -6)], 2.6, .7, R, mid=4.2)
    s.lok([(-2, -17), (-12, -17), (-16, -6), (-14, 5), (-18, 14)], 2.2, .5, R, mid=3.6)
    s.cel([(-11, -8), (-13, 4), (-10, 13), (10, 13), (12.6, 4), (11, -8)], R, 1, hl=0)
    s.leher(6, 47)
    s.at(32, 0)
    s.bahu(28, 47, "bata", 2, naik=1)
    s.cel([(-6, 46), (8, 46), (2, 56)], s.kulit, 3, sh=(2, 0), hl=0)
    s.kerah("black", y=46, dalam=None, w=3.4, bi=3)
    s.cel([(14, 47), (24, 49), (30, 58), (29, 66), (16, 66)], "black", 3, sh=(3, 1))         # pelindung bahu tersisa sebelah
    s.lok([(15, 50), (24, 52), (29, 59)], .9, .9, "gold", top=5)
    s.lok([(15, 56), (22, 58), (27, 65)], .9, .9, "gold", top=4)
    s.lipat([[(-20, 55), (-18, 65)], [(-14, 55), (-13, 65)]], "bata", 1)
    s.lok([(-9, 45), (-1, 50), (9, 45)], 2.4, 2.4, "cloth_r")                       # syal
    s.lok([(-7, 48), (-12, 56), (-11, 63)], 2.2, 1.2, "cloth_r")
    geser(s, r, 32, 28)
    s.muka(w=10.8, rahang=.84, lancip=3.6, dagu=15.4)
    s.telinga(-11.6)
    s.cel([(-11.4, -1), (-12.4, -8), (-8, -15.4), (0, -18), (8, -15.4), (12.4, -8), (11.6, -1), (9, -7), (4, -11), (-3, -11), (-9, -6)], R, 2)
    for q in ([(0, -16), (-6, -13), (-11, -7), (-13, 0)], [(0, -16), (-4, -11), (-8, -7), (-8, -3)], [(1, -16), (0, -11), (-3, -7), (-2, -4)], [(2, -16), (7, -13), (11, -7), (14, -1)], [(2, -16), (5, -11), (8, -7), (9, -3)],
              [(-4, -16), (-8, -20), (-7, -23)], [(1, -17), (2, -22), (6, -24)], [(6, -15), (11, -18), (15, -17)]):
        s.lok(q, 2.4, .4, R)
    s.lok([(-10, -3), (-12.6, 4), (-11.6, 10)], 1.4, .4, R)
    s.kilau(R, -13, .06)
    s.teduh(R)
    s.mata(w=7, h=4 if r != "senyum" else 5, iris="gold", alis=R, ai=0, tebal=2, tinggi=3, lentik=False, warna_bulu="hair", bentuk="buka" if r != "senyum" else "ceria")
    s.dot([(8, -7), (8, -6), (7, -5), (7, -4), (8, 3), (8, 4)], s.kulit, 5)             # luka di alis
    s.hidung(5, 1)
    m = s.wajah & (s.Y - s.o[1] > 11 - .02 * (s.X - s.o[0]) ** 2) & s.ada(s.kulit) & (s.i > 2) & ((s.X.astype(int) + s.Y.astype(int)) % 2 == 0)   # janggut tipis
    s.i[m] = 3
    s.mulut(y=10, w=7 if r == "senyum" else 6, bentuk={"biasa": "miring", "senyum": "tawa"}.get(r))
    if r == "senyum":
        s.pipi(y=5, ramp="bibir")
    if r == "sedih":
        s.dot([(-7, 5), (-6, 5), (7, 5)], s.kulit, 2)
    if r == "kaget":
        s.pipi(y=6, kuat=2)
        s.tetes([(11, -3)])


def zhaoheng(s, r):
    """Kaisar yang pura-pura tidur saat rapat: matanya terpejam, kecuali kalau ada yang menarik."""
    s.kulit = "k_tua"
    R = "white"
    s.at(32, 0)
    s.cel([(-26, 66), (-27, 14), (-20, 8), (0, 4), (21, 8), (28, 14), (27, 66)], "redwood", 2, sh=(3, 0))          # sandaran takhta
    s.lok([(-26, 40), (-26.4, 15), (-19, 9), (1, 5.4), (21, 9), (27.4, 15), (27, 40)], 1.6, 1.6, "gold", top=5)
    for a in (-24, 25):
        s.ell(32 + a, 13, 3, 3, "gold", top=5)
    geser(s, r, 32, 32)
    s.leher(4, 50)
    s.at(32, 0)
    s.bahu(25, 49, "kaisar", 3)
    s.lipat([[(-9, 58), (-8, 65)], [(12, 58), (11, 65)]], "kaisar", 1)
    for a in (-1, 1):                                                        # selimut bulu
        for x, y, q in ((23, 58, 5), (19, 53, 4.6), (13, 50, 4.2), (24, 64, 5), (8, 49, 3.4)):
            s.ell(32 + a * x, y, q, q * .9, "bone", line=1, top=5)
        for x, y in ((21, 57), (15, 51), (23, 63)):
            s.dot([(a * x, y), (a * x, y + 1)], "black", 1)
    geser(s, r, 32, 32)
    s.muka(w=10, rahang=.72, lancip=3, dagu=14, dahi=14)
    s.telinga(-11, 2, 2.4, 4)
    s.lok([(-9, -9), (-11.4, -2), (-11, 5), (-13, 14)], 2, .7, R)
    s.lok([(9, -9), (11.6, -2), (11, 5), (13, 14)], 1.8, .7, R)
    s.dot([(-7, 6), (-7, 7), (-6, 8), (8, 6), (8, 7), (7, 8)], s.kulit, 3)
    keriput(s, 10, True)
    B = {"biasa": "tutup", "senyum": "tutup", "sedih": "tutup"}.get(r, "buka")
    s.mata(y=1, w=6, h=4, iris="brown", alis=R, ai=3, tebal=2, tinggi=2, lentik=False, bentuk=B, kiri="buka" if r == "senyum" else None, lirik=1 if r == "senyum" else 0)
    s.hidung(6, 1)
    s.cel([(-6, 12), (1, 14), (8, 12), (7, 19), (3, 29), (1, 33, 1), (-2, 28), (-5, 19)], R, 4, sh=(2, 1))
    s.lipat([[(-2, 17), (0, 27)], [(4, 17), (3, 26)]], R, 2)
    s.lok([(0, 9), (-4, 10), (-7, 15), (-7, 21)], 1.4, .5, R, line=1)
    s.lok([(3, 9), (6, 10), (9, 15), (9, 21)], 1.4, .5, R, line=1)
    s.mulut(y=12, w=4, bentuk={"biasa": "bulat", "senyum": "miring", "marah": "geram"}.get(r))
    # mahkota papan berjurai
    s.cel([(-10, -8), (-10, -15), (11, -15), (11, -8), (0, -10)], "black", 3, sh=(3, 0), keras=True)
    s.lok([(-10, -9), (0, -10.6), (11, -9)], 1.2, 1.2, "gold", top=5)
    s.ell(s.o[0] + 1, s.o[1] - 12, 1.8, 1.8, "cloth_r", top=5)
    s.cel([(-15, -19), (16, -19), (18, -15), (-17, -15)], "black", 3, sh=(0, 1), keras=True)
    s.grs([(-16, -15), (17, -15)], "gold", 4)
    goyang = {"kaget": 2, "marah": 1}.get(r, 0)
    for k, x in enumerate((-15, -11, 12, 16)):
        for j in range(5 if abs(x) > 13 else 4):
            s.dot([(x + (goyang * j // 2), -13 + j * 2.4)], ("cloth_r", "bone", "scale_n")[(j + k) % 3], 4)
            s.dot([(x + (goyang * j // 2), -12 + j * 2.4)], ("cloth_r", "bone", "scale_n")[(j + k) % 3], 2)
    if r == "biasa":                                                           # gelembung tidur
        s.ell(s.o[0] + 8, s.o[1] + 8, 2.6, 2.6, "ice", top=5)
    if r == "sedih":
        s.tetes([(-7, 6), (7, 6)])


def kun(s, r):
    """Pangeran yang yakin dunia butuh satu tangan. Semuanya lurus: alis, kerah, garis rahang."""
    s.kulit = "skin"
    R = "black"
    s.at(32, 0)
    s.cel([(-27, 66), (-29, 48), (-20, 44), (-12, 46), (12, 46), (21, 44), (30, 48), (28, 66)], "cloth_r", 2, sh=(3, 1))       # jubah
    geser(s, r, 32, 28)
    s.cel([(-11, -8), (-12.4, 4), (-11, 20), (11, 20), (12.4, 4), (11, -8)], R, 1, hl=0)
    s.leher(5, 47)
    s.at(32, 0)
    s.bahu(22, 47, "black", 2)
    s.cel([(-9, 52), (-10, 41), (-6, 43), (-2, 53)], "black", 3, sh=(1, 0))
    s.cel([(10, 52), (12, 41), (8, 43), (4, 53)], "black", 2, sh=(1, 0), hl=0)
    s.grs([(-10, 41), (-6, 43), (-2, 53)], "gold", 5)
    s.grs([(12, 41), (8, 43), (4, 53)], "gold", 4)
    for k in range(3):                                                        # sisik zirah
        for x in range(-9 + k, 12 - k, 5):
            s.cel([(x - 2, 55 + k * 4), (x + 3, 55 + k * 4), (x + 3, 58 + k * 4), (x + .5, 60 + k * 4), (x - 2, 58 + k * 4)], "gold", 3, sh=(1, 1), keras=True)
    for a in (-1, 1):                                                        # bahu berlapis bertanduk
        for k in (2, 1, 0):
            s.cel([(a * 12, 47 + k * 5), (a * 20, 45 + k * 5), (a * (29 + k), 50 + k * 5), (a * (30 + k), 56 + k * 5), (a * 21, 53 + k * 5), (a * 13, 54 + k * 5)], "black" if k == 1 else "gold", 3, sh=(1, 2), keras=True)
        s.lok([(a * 22, 47), (a * 27, 43), (a * 28, 37)], 2, .5, "gold", top=5)
        s.ell(32 + a * 17, 50, 1.6, 1.6, "cloth_r", top=5)
    geser(s, r, 32, 28)
    s.muka(w=10, rahang=.8, lancip=2.8, dagu=15.4)
    s.telinga(-10.8)
    s.cel([(-11, -1), (-12, -8), (-7, -15), (0, -17), (7, -15), (12, -8), (11, -1), (9.4, -7), (4, -11), (-3, -11), (-9, -7)], R, 2)
    for a in (-8, -4, 0, 4, 8):                                                # disisir licin ke belakang
        s.grs([(a * .4, -17), (a * .9, -13), (a * 1.1, -10)], R, 4 if a < 3 else 3)
    s.lok([(-10, -8), (-11.6, 0), (-11, 9)], 1.5, .5, R)
    s.lok([(10, -8), (11.8, 0), (11, 9)], 1.4, .5, R)
    s.teduh(R)
    s.cel([(-6, -15.6), (-7, -20), (-4, -25), (1, -27), (6, -25), (8, -20), (7, -15.6)], "gold", 4, sh=(2, 1), keras=True)     # guan tinggi
    s.grs([(-4, -17), (-3, -23)], "gold", 2)
    s.grs([(5, -17), (4, -23)], "gold", 2)
    s.ell(s.o[0] + 1, s.o[1] - 20, 1.8, 2.4, "cloth_r", top=5)
    s.lok([(-11, -19), (12, -21)], .8, .8, "gold", top=5)
    s.mata(w=7, h=4, iris="brown", alis=R, ai=0, tebal=2, tinggi=2, lentik=False, warna_bulu=R, galak=1.6 if r in ("biasa", "senyum") else 0, bentuk="buka", sipit=1 if r == "senyum" else 0)
    s.hidung(5, 1)
    s.lok([(0, 8.8), (-4, 9.4)], .8, .4, R, line=0)                              # kumis tipis dan janggut runcing
    s.lok([(2, 8.8), (6, 9.4)], .8, .4, R, line=0)
    s.lok([(1, 14), (1, 17.6)], 1.6, .5, R, line=1)
    s.mulut(y=11, w=5, bentuk={"senyum": "miring", "marah": "teriak"}.get(r))
    if r == "marah":
        s.dot([(9, -8), (10, -9), (9, -10), (11, -8), (11, -10)], "cloth_r", 3)
    if r == "sedih":
        s.dot([(-7, 4), (-6, 4), (-5, 4), (6, 4), (7, 4)], s.kulit, 2)
    if r == "kaget":
        s.tetes([(10, -3)])


def fugui(s, r):
    """Menghitung segalanya. Kacamata, sempoa, cincin, dan senyum yang sudah termasuk ongkos."""
    s.kulit = "k_terang"
    s.at(32, 0)
    s.bahu(29, 48, "kaisar", 2)
    s.lipat([[(-22, 57), (-20, 65)], [(22, 57), (20, 65)]], "kaisar", 1)
    for x, y in ((-17, 60), (-24, 62), (17, 58)):                               # sulam koin
        s.grs([(x - 2, y), (x, y - 2), (x + 2, y), (x, y + 2), (x - 2, y)], "gold", 5)
    s.cel([(-7, 47), (8, 47), (1, 60)], "white", 4, sh=(2, 0), hl=0)
    for a in (-1, 1):
        for x, y, q in ((9, 48, 4), (14, 51, 4.2), (11, 56, 4), (7, 61, 4), (4, 66, 4)):       # kerah bulu musang
            s.ell(32 + a * x + (a > 0), y, q, q, "fur_boar", line=1, top=5)
    geser(s, r, 32, 31)
    s.muka(w=13, rahang=.88, lancip=5.4, dagu=14.6, pipi=1.2)
    s.telinga(-14.2, 1, 2.6, 4)
    s.grs([(-6, 14.4), (1, 16), (8, 14.4)], s.kulit, 2)                             # dagu dua
    s.lok([(-12, -8), (-13.6, -3), (-13, 2)], 1.6, .5, "hair")
    s.lok([(12, -8), (13.6, -3), (13, 2)], 1.4, .5, "hair")
    s.cel([(-14, -7), (-13, -15), (-7, -19), (-6, -25), (1, -27), (8, -25), (9, -19), (14, -15), (15, -7), (0, -10)], "nether", 2, sh=(4, 1))
    s.lok([(-13.4, -8), (0, -10.6), (14, -8)], 1.6, 1.6, "gold", top=5)
    s.cel([(-5, -14), (-3, -17), (0, -16), (2, -16), (5, -17), (7, -14), (4, -11.6), (-2, -11.6)], "gold", 4, sh=(1, 1), keras=True)       # batang emas
    s.teduh("nether", "gold")
    s.mata(y=0, w=5, h=4, iris="gold", jarak=4, tebal=1, tinggi=4, lentik=False, alis="hair", ai=0, bentuk="buka" if r != "senyum" else "ceria", sipit=1 if r == "biasa" else 0)
    for a in (-1, 1):                                                          # kacamata bundar
        x = s.o[0] + 1.5 + a * 6.4
        d = np.hypot(s.X - x, s.Y - s.o[1] - .5)
        s.paint((d < 5.4) & (d > 4.3), "gold", np.where(s.X + s.Y < x + s.o[1], 3, 1), line=0)
    s.dot([(0, 0), (1, -1), (2, -1), (3, 0)], "gold", 2)
    if r in ("biasa", "marah"):                                                 # kilat lensa saat menghitung
        s.dot([(-7, -3), (-8, -2), (-6, -3), (6, -3), (5, -2)], "white", 5)
    s.hidung(6, 1)
    s.lok([(0, 8.6), (-4, 8.4), (-7, 11), (-7, 16)], 1.1, .5, "hair")                # kumis lele
    s.lok([(3, 8.6), (7, 8.4), (10, 11), (10, 16)], 1.1, .5, "hair")
    s.mulut(y=11, w=5, tawa=True, bentuk={"biasa": "naik"}.get(r))
    if r == "senyum":
        s.dot([(2, 11)], "gold", 5)
        s.dot([(3, 11)], "gold", 4)
    s.pipi(y=6, x=9, ramp="peach")
    if r in ("kaget", "sedih"):
        s.tetes([(12, -3)] + ([(-11, 0)] if r == "kaget" else []))
    s.at(32, 0)                                                               # sempoa
    y = {"kaget": 53, "senyum": 55}.get(r, 56)
    s.cel([(-24, y), (6, y), (6, y + 14), (-24, y + 14)], "wood", 3, sh=(1, 1), keras=True)
    s.cel([(-22, y + 2), (4, y + 2), (4, y + 13), (-22, y + 13)], "bone", 2, sh=(0, 0), hl=0, keras=True)
    k0 = RAUT.index(r)
    for k in range(6):
        s.grs([(-20 + k * 4.4, y + 2), (-20 + k * 4.4, y + 12)], "wood", 2)
        for j in (0, 1, 2):
            s.ell(32 - 19.6 + k * 4.4, y + 4 + j * 2.6 + (k * 7 + k0 * 3 + j) % 3 * .8, 1.7, 1.2, "cloth_r" if j else "gold", line=0)
    for k in range(3):
        s.lok([(8, y + 2 + k * 3), (3.4, y + 1.6 + k * 3)], 1.6, 1.3, s.kulit, line=1)
        s.dot([(5, y + 1 + k * 3), (5, y + 2 + k * 3)], ("scale_n", "gold", "cloth_r")[k], 5)


def wuming(s, r):
    """Tanpa Nama: setengah wajahnya topeng putih polos. Suaranya lembut; itu yang membuat orang tinggal."""
    s.kulit = "k_pucat"
    R = "nether"
    s.at(32, 0)
    m = (np.hypot(s.X - 33, s.Y - 27) < 26) & (np.hypot(s.X - 37, s.Y - 22) > 23.6)       # bulan sabit di belakang
    s.paint(m, "guntur", np.where(s.X + s.Y * 1.2 > 62, 4, 5), line=1)
    geser(s, "biasa" if r == "marah" else r, 32, 30)
    s.cel([(-12, -8), (-15, 6), (-16, 22), (-21, 36), (21, 36), (17, 22), (15, 6), (12, -8), (0, -17)], R, 1, hl=0)
    s.leher(3.8)
    s.at(32, 0)
    s.bahu(21, 49, "nether", 2)
    s.kerah("guntur", y=46, dalam="black", w=2.6, bi=3)
    s.lipat([[(-14, 57), (-12, 65)], [(15, 57), (13, 65)]], "nether", 1)
    for x, y in ((-15, 56), (16, 56)):                                           # teratai hitam
        for a in range(5):
            t = -math.pi + a * math.pi / 4
            s.lok([(x, y + 2), (x + 5 * math.cos(t), y + 2 + 4.6 * math.sin(t))], 1.2, .5, "guntur", line=1)
    geser(s, "biasa" if r == "marah" else r, 32, 30)
    s.muka(w=9.8, rahang=.62, lancip=1.8, dagu=14.4)
    s.cel([(-11.4, 1), (-12, -8), (-7, -15), (0, -17.4), (7, -15), (12, -8), (11.4, 1), (9.4, -5), (1, -13), (-9, -5)], R, 2)
    s.lok([(1, -16), (-5, -12), (-9, -5), (-10.6, 4), (-12, 16), (-15, 32)], 2.6, .8, R, mid=2.4)
    s.lok([(1, -16), (7, -12), (10, -5), (11.4, 4), (13, 16), (16, 32)], 2.6, .8, R, mid=2.4)
    s.lok([(1, -16), (-1, -11), (-4, -7), (-4, -3)], 1.7, .4, R)
    s.kilau(R, -13, .05)
    s.teduh(R)
    kosong = s.wajah & ~s.ada(R)
    s.mata(w=7, h=5, iris="guntur", alis=R, ai=2, tinggi=4, warna_bulu=R, bentuk={"senyum": "tutup", "marah": "buka"}.get(r, "buka"), sipit=1 if r in ("biasa", "marah") else 0)
    s.hidung()
    s.mulut(y=10, w=5, bentuk={"biasa": "naik", "marah": "lurus", "senyum": "naik"}.get(r))
    # topeng menutup sisi kanan layar
    X, Y = s.X - s.o[0], s.Y - s.o[1]
    m = kosong & (X > 2.2 + (Y > 6) * (Y - 6) * .5) & (Y > -12) & (Y < 11)
    s.paint(m, "bone", np.where(X > 8, 3, np.where(Y < -5, 5, 4)), line=2)
    mt = {"senyum": [(4, 0), (5, 1), (6, 1), (7, 1), (8, 0)], "sedih": [(4, 0), (5, 0), (6, 1), (7, 2), (8, 2)], "marah": [(4, 2), (5, 1), (6, 1), (7, 0), (8, 0)]}.get(r, [(4, 1), (5, 1), (6, 1), (7, 1), (8, 1)])
    s.dot(mt, "nether", 0)                                                      # celah mata
    if r in ("kaget", "marah"):
        s.dot([(p[0], p[1] + 1) for p in mt[1:-1]], "guntur", 5)
    if r == "kaget":                                                          # topengnya retak
        s.grs([(9, -10), (6, -7), (8, -4), (5, -1), (7, 4), (6, 8)], "nether", 1)
    if r == "sedih":
        s.dot([(6, 4), (6, 5), (6, 6), (6, 7), (6, 8)], "guntur", 3)
        s.tetes([(-6, 5)])
    if r == "marah":
        for x, y in ((-24, 40), (25, 38), (-27, 30), (28, 48)):
            s.ell(32 + x, y, 1.8, 2.6, "guntur", glow=True, line=0)
            s.dot([(x + 32 - s.o[0], y - 3 - s.o[1])], "guntur", 5, glow=True)


def yanzhuo(s, r):
    """Matahari yang takut terbenam: surai api yang sudah memutih di ujungnya."""
    s.kulit = "k_sawo"
    R = "matahari"
    s.at(32, 0)
    for k in range(9):                                                        # cakram matahari
        t = -math.pi + k * math.pi / 8
        s.lok([(24 * math.cos(t), 27 + 21 * math.sin(t)), (31 * math.cos(t), 27 + 27 * math.sin(t))], 2, .5, "gold", top=5)
    s.ell(32, 27, 25, 23, "gold", top=4)
    s.ell(32, 27, 21.6, 19.8, "tungku", top=3, dim=1)
    geser(s, r, 32, 28)
    for q in ([(-6, -14), (-16, -12), (-21, -18)], [(-8, -9), (-19, -4), (-25, -8)], [(-9, 0), (-20, 7), (-26, 5)], [(-9, 6), (-18, 17), (-25, 18)],
              [(6, -14), (16, -12), (21, -18)], [(8, -9), (19, -4), (25, -8)], [(9, 0), (20, 7), (26, 5)], [(9, 6), (18, 17), (25, 18)], [(-3, -14), (-7, -23), (-13, -26)], [(4, -14), (8, -23), (14, -26)]):
        s.lok(q, 5, .7, R, mid=5)
        s.lok([((q[1][0] * 2 + q[2][0]) / 3, (q[1][1] * 2 + q[2][1]) / 3), q[2]], 1.8, .5, "bone", line=0)          # ujungnya memutih
    s.leher(7)
    s.at(32, 0)
    s.bahu(30, 47, "tungku", 2)
    s.kerah("gold", y=47, dalam=None, w=4)
    for a in (-1, 1):                                                        # bulu gagak emas di bahu
        for k in range(4):
            s.lok([(a * (14 + k * 3), 48 + k), (a * (22 + k * 3), 54 + k * 3.4)], 2.8, .8, "black" if k % 2 else "gold", top=5)
    geser(s, r, 32, 28)
    s.muka(w=11.6, rahang=.86, lancip=4.6, dagu=15, dahi=16)
    s.telinga(-12.4, 1, 2.6, 4)
    s.cel([(-12, -3), (-13, -11), (-8, -17), (0, -19), (8, -17), (13, -11), (12.4, -3), (9, -10), (1, -12), (-9, -10)], R, 3)
    for a in (-7, -3, 1, 5, 9):
        s.lok([(a, -12), (a * 1.2, -17), (a * 1.6, -23)], 2, .4, R)
    s.teduh(R)
    keriput(s, 11, True)
    dy = {"sedih": (-2, 2), "marah": (3, -1), "kaget": (-2, -3), "senyum": (0, -1)}.get(r, (2, 0))
    s.mata(y=1, w=6, h=4, iris="gold", tebal=0, lentik=False, warna_bulu="tungku", bentuk="buka", sipit=1 if r == "senyum" else 0)
    for a in (-1, 1):                                                        # alis menyala
        s.lok([(1 + a * 2, -4 + dy[0]), (1 + a * 7, -5 + sum(dy) / 2), (1 + a * 13, -8 + dy[1])], 1.7, .6, R, top=5, line=1)
    s.hidung(6, 1)
    s.cel([(-11, 4), (-8, 9), (1, 8), (9, 9), (12, 4), (13, 14), (8, 23), (1, 28), (-6, 23), (-12, 14)], R, 3, sh=(3, 2))
    for q in ([(-9, 11), (-12, 19), (-17, 24)], [(-5, 12), (-6, 21), (-9, 28)], [(1, 13), (1, 22), (2, 31)], [(6, 12), (8, 21), (11, 28)], [(10, 11), (13, 19), (18, 24)]):
        s.lok(q, 2.8, .5, R)
        s.lok([q[1], q[2]], 1.3, .4, "bone", line=0)
    s.lok([(1, 8.4), (-6, 8.6), (-11, 12)], 2, .5, R, top=5)
    s.lok([(2, 8.4), (8, 8.6), (13, 12)], 2, .5, R, top=5)
    s.mulut(y=12, w=6, bentuk={"marah": "teriak", "senyum": "tawa", "biasa": "turun"}.get(r))
    if r == "sedih":
        s.tetes([(-7, 6)])
    if r == "kaget":
        s.tetes([(11, -1)])


def lingxiao(s, r):
    """Sopan sekali, bersih sekali. Rautnya nyaris tidak bergerak; matanya yang memberi tahu."""
    s.kulit = "k_terang"
    R = "langit_p"
    s.at(32, 0)
    d = np.hypot(s.X - 33, s.Y - 24)
    s.paint((d < 25) & (d > 23), "gold", np.where(s.X < 33, 5, 4), line=0, glow=True)                 # cincin langit
    for k in range(8):
        t = k * math.tau / 8
        s.ell(33 + 24 * math.cos(t), 24 + 24 * math.sin(t), 1.5, 1.5, "gold", line=0, top=5, glow=True)
    s.at(33, 30)
    s.cel([(-11, -8), (-12.4, 4), (-13, 20), (-14, 36), (14, 36), (13, 20), (12.4, 4), (11, -8), (0, -16)], R, 2, hl=0)
    s.leher(3.6)
    s.at(33, 0)
    s.bahu(21, 49, "langit_p", 4)
    s.cel([(-8, 50), (-7, 42), (-4, 45), (0, 50), (1, 66), (-6, 66)], "langit_p", 4, sh=(1, 0))         # kerah tinggi simetris
    s.cel([(9, 50), (8, 42), (5, 45), (1, 50), (1, 66), (8, 66)], "langit_p", 3, sh=(1, 0), hl=0)
    s.grs([(-7, 42), (-3, 46), (0, 51), (0, 65)], "gold", 4)
    s.grs([(8, 42), (4, 46), (1, 51), (1, 65)], "gold", 4)
    s.dot([(0, 54), (1, 54), (0, 59), (1, 59)], "qi", 4)
    for a in (-1, 1):
        s.grs([(a * 20, 57), (a * 13, 53), (a * 7, 53)], "gold", 4)
        s.grs([(a * 15, 58), (a * 14, 65)], "langit_p", 2)
    s.at(33, 30)
    s.muka(w=9.6, rahang=.62, lancip=1.9, dagu=14)
    s.cel([(-11, 2), (-11.6, -8), (-7, -15), (0, -17), (7, -15), (11.6, -8), (11, 2), (9, -6), (0, -14), (-9, -6)], R, 3, sh=(2, 1))
    for a in (-1, 1):                                                        # belah tengah, setangkup
        s.lok([(a, -15), (a * 6, -11), (a * 9.6, -5), (a * 10.4, 4), (a * 11, 18), (a * 11.6, 33)], 2.2, 1.2, R, mid=2)
    s.teduh(R)
    for a in (-1, 1):                                                        # pita topi
        s.lok([(a * 7, -20), (a * 16, -19), (a * 19, -8), (a * 18, 6)], 1, .7, "gold", top=5)
    s.cel([(-6, -14.6), (-7, -20), (-5, -28), (6, -28), (8, -20), (7, -14.6)], "langit_p", 4, sh=(3, 0), keras=True)
    s.grs([(-6, -16), (7, -16)], "gold", 4)
    s.grs([(-5, -27), (6, -27)], "gold", 4)
    s.ell(s.o[0] + .5, s.o[1] - 21.5, 2, 2.6, "qi", top=5)
    mt = {"biasa": "buka", "senyum": "ceria"}.get(r, "buka")
    s.mata(w=6, h=5 if r != "marah" else 4, iris="gold" if r != "marah" else "gold", alis=R, ai=1, tinggi=4, lentik=False, warna_bulu="blue", bentuk=mt, sipit=1 if r == "biasa" else 0)
    if r == "marah":                                                          # mata menyala penuh, mulutnya tetap sopan
        m = (s.ada("white", "gold") & (abs(s.Y - s.o[1]) < 4) & s.wajah)
        s.i[m] = 5
        s.r[m] = NAMES.index("gold")
        for a in (-1, 1):
            s.dot([(a * 10 + 1, -1), (a * 11 + 1, -2), (a * 12 + 1, -3)], "gold", 5)
    s.dot([(0, -10), (1, -10), (0, -9), (1, -9), (0, -8), (1, -7)], "gold", 4)           # cap di dahi
    s.hidung()
    s.mulut(y=9, w=4 if r != "senyum" else 5, bentuk={"biasa": "naik", "marah": "naik", "sedih": "lurus"}.get(r))
    if r == "sedih":
        s.dot([(-6, 4), (-5, 4), (6, 4), (7, 4)], s.kulit, 2)
    if r == "kaget":                                                          # setitik debu: bencana
        s.dot([(-7, 6), (-6, 6), (-7, 7), (-6, 7), (-5, 7), (-6, 8)], "lumpur", 2)


def yuncang(s, r):
    """Pendiri Cloudrest yang jadi suara langit: rambutnya sudah awan, kulitnya sudah retak seperti pilar, tusuk rambutnya masih pensil tukang kayu."""
    s.kulit = "k_langit"
    R = "snow"
    s.at(32, 0)
    for x0, y0, k in ((-20, 13, 1), (21, 24, 1), (-23, 40, .8), (22, 6, .7)):      # awan
        for x, y, q in ((-8, 3, 4), (8, 3, 4.4), (-4, 0, 5), (3, -2, 6), (0, 3, 6)):
            s.ell(32 + x0 + x * k, y0 + y * k, q * k, q * k * .8, R, top=5, line=0)
        s.dot([(x0 + x, y0 + 7 * k) for x in range(-9, 10, 3)], R, 2)
    geser(s, r, 32, 29)
    s.cel([(-12, -10), (-17, 2), (-17, 18), (-24, 36), (24, 36), (18, 18), (17, 2), (12, -10), (0, -18)], R, 2, hl=0)
    s.leher(5)
    s.at(32, 0)
    s.bahu(25, 48, "blue", 3)
    s.kerah("langit_p", y=46, dalam="k_langit", w=3.6, bi=4)
    s.lipat([[(-17, 57), (-15, 65)], [(17, 57), (15, 65)]], "blue", 1)
    for x, y in ((-20, 60), (-13, 63), (19, 61), (14, 57), (-17, 54), (22, 56)):
        s.dot([(x, y)], "white", 5)                                           # bintang di kain
    geser(s, r, 32, 29)
    s.muka(w=10.6, rahang=.76, lancip=3, dagu=15, dahi=14)
    s.cel([(-12, 0), (-12.6, -8), (-8, -16), (0, -18), (8, -16), (12.6, -8), (12, 0), (9.4, -7), (1, -13), (-9, -7)], R, 3, sh=(2, 1))
    s.lok([(0, -16), (-6, -12), (-10, -5), (-13, 6), (-12, 18), (-19, 32)], 2.8, 1, R, mid=3)
    s.lok([(2, -16), (8, -12), (11, -5), (14, 6), (13, 18), (20, 32)], 2.8, 1, R, mid=3)
    s.ell(s.o[0], s.o[1] - 20, 5, 4, R, top=5)
    s.lok([(-9, -18), (11, -23)], 1, 1, "wood")                                  # pensil tukang
    s.lok([(11, -23), (13, -23.6)], .8, .4, "black", line=0)
    s.teduh(R)
    keriput(s, 10)
    for a in (-1, 1):                                                        # mata tanpa manik
        x = 1 + a * 6
        if r == "senyum":
            s.grs([(x - 3, 2), (x, -1), (x + 3, 2)], "blue", 2)
        else:
            h = {"kaget": 3.4, "sedih": 1.8, "marah": 1.8}.get(r, 2.2)
            s.ell(s.o[0] + x + .5, s.o[1] + 1, 3.6, h, "gold", line=2, top=5, dim=-3)
            s.dot([(x + k, round(1 - h)) for k in range(-3, 4)], "blue", 1)
        dy = {"sedih": (-2, 2), "marah": (3, -1), "kaget": (-3, -3), "senyum": (-1, 0)}.get(r, (0, 0))
        s.lok([(1 + a * 2.6, -4 + dy[0]), (1 + a * 7, -6 + sum(dy) / 2), (1 + a * 11, -4 + dy[1])], 1.2, .5, R, top=5, line=1)
    s.hidung(6, 1)
    s.cel([(-6, 12), (1, 14), (8, 12), (8, 20), (4, 28), (1, 33, 1), (-3, 28), (-6, 20)], R, 4, sh=(2, 1))
    s.lipat([[(-2, 17), (0, 28)], [(4, 17), (3, 27)]], R, 2)
    s.mulut(y=11, w=5, bentuk={"marah": "geram", "biasa": "lurus"}.get(r))
    s.r[s.ada("bibir")] = NAMES.index("blue")
    n = 5 if r == "marah" else 4                                               # retak bercahaya emas
    s.grs([(6, -12), (4, -8), (7, -5)], "gold", n)
    s.grs([(9, 3), (7, 6), (9, 9), (7, 12)], "gold", n)
    if r in ("marah", "sedih"):
        s.grs([(-9, 3), (-7, 6), (-8, 10), (-6, 12)], "gold", n)
        s.grs([(-5, -12), (-6, -9), (-3, -8)], "gold", n)
    if r == "sedih":
        s.dot([(-6, 4), (-6, 5), (-6, 6), (7, 4), (7, 5)], "gold", 5)


def jianwuchen(s, r):
    """Azure Sword Palace: berdiri seperti pedang yang disarungkan rapi. Belum tahu cara menilai tawa."""
    R = "r_biru"
    s.kulit = "k_terang"
    s.at(32, 0)
    for x, y0, x1 in ((-20, 28, -25), (-12, 13, -16), (13, 13, 17), (21, 28, 26)):         # kipas pedang di punggung
        s.lok([(x * .5, 50), (x1, y0)], 1.6, 1.4, "metal", top=5)
        s.lok([(x1 + (x1 - x * .5) * -.12 - 2.6, y0 + 5 - abs(x) * .06), (x1 + (x1 - x * .5) * -.12 + 2.6, y0 + 5 + abs(x) * .06)], .9, .9, "gold", top=5)
        s.lok([(x1, y0 + 2), (x1 + (x1 - x * .5) * .1, y0 - 5)], 1.3, 1.3, "blue")
    geser(s, r, 32, 30)
    s.cel([(-11, -8), (-13, 6), (-13, 22), (-16, 34), (16, 34), (13.6, 22), (13, 6), (11, -8), (0, -16)], R, 1, hl=0)
    s.leher(4.4)
    s.at(32, 0)
    s.bahu(23, 48, "blue", 3, naik=1)
    s.kerah("white", y=45, dalam="white", w=3.4, bi=4)
    s.lipat([[(-15, 57), (-13, 65)], [(16, 57), (14, 65)]], "blue", 1)
    for a in (-1, 1):
        s.grs([(a * 22, 58), (a * 16, 53), (a * 10, 51)], "metal", 5)
    geser(s, r, 32, 30)
    s.muka(w=9.8, rahang=.68, lancip=2.2, dagu=15.6)
    s.telinga(-10.6, 1.5, 2, 3.4)
    s.cel([(-11, 0), (-11.8, -8), (-7, -15.4), (0, -17.4), (7, -15.4), (11.8, -8), (11.2, 0), (9, -8), (1, -13.6), (-8.6, -8)], R, 2)
    s.lok([(-9.4, -8), (-11.6, 3), (-11, 16), (-13, 31)], 1.9, .7, R, mid=2)
    s.lok([(9.6, -8), (11.8, 3), (11.4, 16), (14, 31)], 1.8, .7, R, mid=1.9)
    s.lok([(5, -15.4), (9.6, -10), (11.6, -1), (11.6, 12)], .9, .5, "r_perak", line=0)       # pelipis memutih
    s.lok([(-5, -15.4), (-9.4, -10), (-11.4, -1), (-11, 12)], .9, .5, "r_perak", line=0)
    s.kilau(R, -13.5, .05)
    s.ell(s.o[0], s.o[1] - 19.5, 4.2, 4, R, top=4)
    s.cel([(-4, -16), (-4.6, -20), (0, -22), (4.6, -20), (4, -16)], "metal", 4, sh=(1, 1), keras=True)
    s.lok([(-10, -18.6), (11, -18.6)], .9, .6, "metal", top=5)                        # tusuk berbentuk pedang
    s.lok([(-8, -20.6), (-8, -16.6)], .7, .7, "gold", line=0)
    s.teduh(R)
    s.dot([(0, -9), (1, -9), (0, -8), (1, -8), (0, -7), (1, -10)], "blue", 3)
    s.dot([(-3, 7), (-4, 8), (5, 7), (6, 8)], s.kulit, 3)
    s.mata(w=6, h=4, iris="blue", alis=R, ai=0, tebal=2, tinggi=3, lentik=False, warna_bulu=R, galak=1.4 if r == "biasa" else 0, bentuk="buka" if r != "senyum" else "tutup")
    s.hidung(5, 1)
    s.mulut(y=11, w=4, bentuk={"marah": "turun", "senyum": "naik"}.get(r))
    if r == "senyum":                                                         # kaku, tapi sungguh-sungguh
        s.pipi(y=6)
    if r == "sedih":
        s.dot([(-6, 4), (-5, 4), (6, 4), (7, 4)], s.kulit, 2)
    if r == "kaget":
        s.tetes([(9, -4)])
    if r == "marah":                                                          # bilah berkilat
        for x, y in ((-26, 24), (18, 20)):
            s.dot([(x + 32 - s.o[0], y - s.o[1] + k) for k in (-2, -1, 0, 1, 2)] + [(x + 32 - s.o[0] + k, y - s.o[1]) for k in (-2, -1, 1, 2)], "white", 5, glow=True)


def huomei(s, r):
    """Crimson Furnace: alisnya tinggal satu, dan menurutnya itu hampir berhasil."""
    s.kulit = "k_sawo"
    R = "r_api"
    geser(s, r, 32, 30)
    for q in ([(0, -14), (-9, -24), (-6, -28)], [(3, -14), (4, -25), (9, -28)], [(-4, -13), (-15, -19), (-18, -25)], [(6, -13), (14, -20), (19, -24)], [(-8, -9), (-17, -9), (-23, -13)], [(9, -9), (18, -10), (23, -7)]):
        s.lok(q, 3.6, .5, R, mid=3.6)
        s.lok([((q[1][0] + q[2][0]) / 2, (q[1][1] + q[2][1]) / 2), q[2]], 1.3, .4, "black", line=0)       # ujung gosong
    s.cel([(-11, -8), (-13, 4), (-10, 13), (10, 13), (13, 4), (11, -8)], R, 1, hl=0)
    s.leher(4.6)
    s.at(32, 0)
    s.bahu(24, 48, "tungku", 3)
    s.cel([(-6, 47), (7, 47), (1, 55)], s.kulit, 4, sh=(2, 0), hl=0)
    s.cel([(-13, 66), (-11, 53), (12, 53), (14, 66)], "brown", 2, sh=(2, 1), keras=True)        # celemek kulit
    s.lok([(-11, 54), (-8, 46)], 1.4, 1.4, "brown")
    s.lok([(12, 54), (9, 46)], 1.4, 1.4, "brown")
    s.dot([(-9, 55), (10, 55), (-4, 60), (5, 62), (6, 62), (5, 61)], "gold", 4)
    s.dot([(-3, 59), (-2, 61), (0, 63), (8, 58)], "black", 1)
    s.lipat([[(-18, 57), (-16, 65)], [(19, 57), (17, 65)]], "tungku", 1)
    geser(s, r, 32, 30)
    s.muka(w=10.6, rahang=.74, lancip=2.6, dagu=14)
    s.telinga(-11.2, 2, 2.2, 3.4)
    s.cel([(-11.4, 0), (-12.4, -8), (-7, -15), (0, -17), (7, -15), (12.4, -8), (11.6, 0), (9, -7), (1, -11), (-9, -7)], R, 3)
    for q in ([(1, -15), (-6, -12), (-10, -6), (-12, 2)], [(2, -15), (8, -12), (11, -6), (13, 2)], [(1, -15), (-2, -11), (-6, -9)]):
        s.lok(q, 2.4, .5, R)
    s.lok([(-12, -11.4), (0, -14.4), (12.4, -11.4)], 1.7, 1.7, "brown")              # kacamata tungku
    for a in (-5, 6):
        s.ell(s.o[0] + a, s.o[1] - 13.4, 4.4, 3.6, "gold", top=4)
        s.ell(s.o[0] + a, s.o[1] - 13.4, 2.8, 2.2, "qi", line=0, top=5)
    s.teduh(R)
    r0, i0 = s.r.copy(), s.i.copy()
    s.mata(w=7, h=6, iris="fire", alis=R, ai=0, tebal=2, tinggi=3, bentuk="buka", warna_bulu="hair")
    m = (s.X > s.o[0] + 1) & (s.Y < s.o[1] - 4 - (r == "kaget"))                       # alis kanan: hangus
    s.r[m], s.i[m] = r0[m], i0[m]
    s.hidung(5)
    s.mulut(y=10, w=6, bibir="bibir" if r in ("sedih",) else None, bentuk={"biasa": "miring", "senyum": "tawa", "marah": "teriak"}.get(r))
    for x, y in ((-8, 6), (-7, 6), (-7, 7), (-6, 7), (-8, 8), (8, 4), (9, 5), (-1, 13)):       # jelaga
        s.dot([(x, y)], "black", 3)
    if r == "senyum":
        s.pipi(kuat=2, ramp="bibir")
        for x, y in ((-20, 2), (21, 6), (18, -16), (-22, -4)):
            s.dot([(x, y - 1), (x - 1, y), (x + 1, y), (x, y + 1)], "fire", 4, glow=True)
            s.dot([(x, y)], "fire", 5, glow=True)
    if r == "sedih":
        s.tetes([(-6, 5)])
    if r == "kaget":
        s.tetes([(11, -2)])


def tieshan(s, r):
    """Iron Mountain: jarang bicara, dan suaranya seperti paron."""
    s.kulit = "k_gelap"
    geser(s, r, 32, 27)
    s.leher(9, 47)
    s.at(32, 0)
    s.cel([(-31, 66, 1), (-31, 53), (-22, 45), (-8, 44), (9, 44), (23, 45), (32, 53), (32, 66, 1)], "grey", 2, sh=(3, 1))
    for a in (-1, 1):                                                        # pelat bahu berpaku
        s.cel([(a * 13, 45), (a * 24, 43), (a * 32, 50), (a * 32, 60), (a * 22, 58), (a * 13, 54)], "metal", 3 if a < 0 else 2, sh=(2, 2))
        for x, y in ((17, 49), (24, 48), (28, 54), (20, 55)):
            s.ell(32 + a * x, y, 1.3, 1.3, "metal", top=5)
    s.lok([(-9, 47), (0, 52), (10, 47)], 2, 2, "metal", top=5)                      # kalung rantai besi
    s.dot([(-7, 48), (-4, 50), (0, 52), (4, 50), (7, 48)], "metal", 1)
    geser(s, r, 32, 27)
    s.muka(w=12.4, rahang=.96, lancip=6, dagu=16, dahi=20)
    s.telinga(-13.4, 2, 2.8, 4.2)
    s.dot([(-6, -14), (-5, -15), (-4, -16), (-3, -16), (-6, -13), (-5, -14)], s.kulit, 5)       # kepala gundul mengilap
    s.dot([(-14, 7), (-14, 8), (-13, 9), (-12, 8)], "metal", 5)
    keriput(s, 12, True)
    s.grs([(-9, -10), (-6, -5), (-8, 0), (-7, 6)], s.kulit, 5)
    s.mata(y=1, w=5, h=3, iris="grey", jarak=4, tebal=3, tinggi=3, lentik=False, alis="r_abu", ai=1, warna_bulu="black", galak=.8 if r == "biasa" else 0, bentuk="buka" if r != "senyum" else "tutup")
    s.hidung(6, 1)
    s.cel([(-12, 3), (-9, 9), (1, 8.4), (10, 9), (13, 3), (13, 13), (8, 21), (1, 23), (-6, 21), (-12, 13)], "r_abu", 2, sh=(3, 1))
    s.lipat([[(-8, 11), (-7, 18)], [(8, 11), (7, 18)], [(-10, 9), (-10, 14)], [(11, 9), (11, 14)]], "r_abu", 0)
    s.lok([(1, 8.6), (-5, 9), (-10, 13)], 1.9, .7, "r_abu")
    s.lok([(2, 8.6), (7, 9), (12, 13)], 1.9, .7, "r_abu")
    for y in range(5):                                                        # janggut dikepang, bercincin besi
        s.ell(s.o[0] + 1, s.o[1] + 20 + y * 3.4, 3.6 - y * .3, 2.4, "r_abu", top=4, line=1)
        if y in (1, 4):
            s.lok([(-2.4, 21 + y * 3.4), (4.4, 21 + y * 3.4)], 1.2, 1.2, "metal", top=5)
    s.mulut(y=12, w=5, bentuk={"marah": "geram", "senyum": "naik", "biasa": "turun"}.get(r))
    if r == "sedih":
        s.tetes([(-7, 6)])
    if r == "kaget":
        s.tetes([(12, -4)])
    if r == "marah":
        s.dot([(9, -10), (10, -11), (9, -12), (11, -10), (11, -12)], "cloth_r", 3)


def manqiu(s, r):
    """Thousand Beast Ridge: tudung kepala serigala; lebih percaya hewan daripada tamu."""
    s.kulit = "k_gelap"
    R = "r_coklat"
    geser(s, r, 32, 31)
    s.cel([(-14, -12), (-19, 2), (-20, 20), (-26, 35), (26, 35), (21, 20), (20, 2), (15, -12), (0, -20)], "fur_wolf", 2, hl=0)
    s.leher(4.6, 50)
    s.at(32, 0)
    s.bahu(25, 50, "bulu", 2)
    for a in (-1, 1):
        for x, y, q in ((22, 57, 5), (16, 53, 4.6), (10, 51, 4), (24, 64, 5)):
            s.lok([(a * (x - 3), y - 2), (a * (x + 3), y + 5)], q * .9, 1, "fur_wolf")
    for k, x in enumerate((-8, -4, 0.5, 5, 9)):                                    # kalung taring
        y = 54 + (2 - abs(k - 2)) * 1.6
        s.cel([(x - 1.4, y), (x + 1.8, y), (x + .2, y + 5 + (k == 2) * 2)], "bone", 4, sh=(1, 0), hl=0, keras=True)
    s.grs([(-9, 53), (0, 57), (10, 53)], "cloth_r", 3)
    geser(s, r, 32, 31)
    s.muka(w=10.4, rahang=.76, lancip=2.8, dagu=14.4)
    s.cel([(-11, 2), (-12, -8), (-6, -14), (1, -15), (7, -14), (12, -8), (11.4, 2), (9, -5), (1, -8), (-9, -5)], R, 2)
    for q in ([(-1, -13), (-6, -9), (-8, -3)], [(2, -13), (1, -8), (3, -4)], [(3, -13), (8, -9), (10, -3)]):
        s.lok(q, 2.4, .4, R)
    for a in (-1, 1):                                                        # kepang berhias tulang
        for k in range(6):
            s.ell(s.o[0] + a * (12 + (k % 2) * .8), s.o[1] + 1 + k * 4, 2.6, 2.6, R, line=1, top=4)
        s.lok([(a * 10, 10), (a * 15, 10)], 1.2, 1.2, "bone", top=5)
    # tudung serigala
    s.cel([(-14, -4), (-15.6, -13), (-9, -21), (0, -23.4), (9, -21), (16, -13), (14.6, -4), (10, -9), (1, -11.6), (-9, -9)], "fur_wolf", 3, sh=(3, 1))
    t = {"marah": 3, "sedih": 5, "kaget": -1}.get(r, 0)
    for a in (-1, 1):
        s.cel([(a * 5, -20), (a * (13 + t * .5), -31 + t, 1), (a * 15, -16)], "fur_wolf", 3 if a < 0 else 2)
        s.cel([(a * 8, -20), (a * (12.4 + t * .5), -27 + t, 1), (a * 13, -18)], "bulu", 1, hl=0, line=0)
        if r == "senyum":
            s.grs([(a * 7 - 2, -15), (a * 7, -17), (a * 7 + 2, -15)], "black", 0)
        else:
            s.ell(s.o[0] + a * 7, s.o[1] - 15.6, 1.8, 1.5, "gold" if r != "marah" else "lava", line=2, top=5)
            s.dot([(a * 7 - (a < 0), -16)], "black", 0)
    s.ell(s.o[0] + 1, s.o[1] - 11.6, 3, 2, "black", top=4)
    for x in (-9, -5, 6, 10):
        s.cel([(x - 1.4, -9.6 + abs(x) * .1), (x + 1.6, -9.6 + abs(x) * .1), (x, -5.6 + abs(x) * .1)], "bone", 5, sh=(0, 0), hl=0, keras=True, line=1)
    s.teduh("fur_wolf", R)
    s.mata(w=7, h=4, iris="scale_g", alis=R, ai=0, tebal=2, tinggi=3, galak=1.2 if r == "biasa" else 0, bentuk="buka")
    s.hidung(5)
    for a in (-1, 1):                                                        # cat perang
        s.grs([(1 + a * 5, 4), (1 + a * 9, 5)], "dedalu", 4)
        s.grs([(1 + a * 5, 6), (1 + a * 8, 7)], "dedalu", 4)
    s.grs([(1, 12), (1, 14)], "dedalu", 4)
    s.mulut(y=10, w=5, bentuk={"senyum": "miring", "biasa": "turun", "marah": "teriak"}.get(r))
    if r == "marah":
        s.dot([(-1, 9), (3, 9)], "white", 5)
    if r == "sedih":
        s.tetes([(7, 6)])
    if r == "kaget":
        s.tetes([(10, -1)])


def miaoyin(s, r):
    """Kepala biara yang tidak pandai meminta, jadi ia hanya memberitahu."""
    s.kulit = "k_terang"
    K = "giok"
    geser(s, r, 32, 30)
    s.cel([(-13, -10), (-15, 4), (-16, 18), (-23, 36), (23, 36), (17, 18), (15, 4), (13, -10), (0, -20)], "white", 3, sh=(4, 1))
    s.leher(4)
    s.at(32, 0)
    s.bahu(23, 49, K, 3)
    s.kerah("white", y=47, dalam="white", w=3.4, bi=4)
    s.lipat([[(-16, 57), (-14, 65)], [(17, 57), (15, 65)]], K, 1)
    s.grs([(-9, 49), (-10, 57), (-5, 63), (1, 65), (7, 63), (12, 57), (11, 49)], "wood", 3)
    for x, y in ((-9.6, 52), (-9.4, 57), (-6, 61.6), (8, 61.6), (11.6, 57), (11.4, 52)):       # tasbih
        s.ell(32 + x, y, 2.2, 2.2, "wood", top=5)
    geser(s, r, 32, 30)
    s.muka(w=10.4, rahang=.72, lancip=2.6, dagu=14, dahi=13)
    s.cel([(-12, 4), (-13, -7), (-8, -17), (0, -20), (8, -17), (13.4, -7), (12.4, 4), (10.4, -4), (6, -9), (0, -10.4), (-6, -9), (-10.4, -4)], "white", 4, sh=(3, 1))
    s.lok([(-11, 0), (-14, 12), (-16, 24)], 2.6, 1.6, "white")
    s.lok([(11.4, 0), (14, 12), (17, 24)], 2.6, 1.6, "white")
    for a in range(5):                                                        # mahkota teratai
        t = -math.pi / 2 + (a - 2) * .5
        s.cel([(-3 + a * 1.6, -14), (1 + 13 * math.cos(t) - 2.4, -13 + 9 * math.sin(t)), (1 + 16 * math.cos(t), -13 + 14 * math.sin(t), 1), (1 + 13 * math.cos(t) + 2.4, -13 + 9 * math.sin(t)), (-1 + a * 1.6, -14)], "peach", 4, sh=(1, 1))
    s.ell(s.o[0] + 1, s.o[1] - 13.6, 3, 2, "gold", top=5)
    s.teduh("white")
    s.ell(s.o[0] + 1, s.o[1] - 7.4, 1, 1, "cloth_r", line=0)                        # tanda dahi
    keriput(s, 10)
    s.mata(w=7, h=4, iris="giok", alis="r_coklat", ai=2, tinggi=4, bentuk={"biasa": "tutup", "senyum": "tutup"}.get(r, "buka"))
    s.hidung(5)
    s.mulut(y=10, w=5, bibir="bibir", bentuk={"biasa": "lurus", "marah": "turun"}.get(r))
    if r == "senyum":
        s.pipi()
    if r == "sedih":
        s.tetes([(-7, 5), (7, 5)])


def leiyin(s, r):
    """Thunder Drum: kepala biara yang separuh tuli karena genderangnya sendiri. Semua dianggapnya kabar baik."""
    s.kulit = "k_sawo"
    s.at(32, 0)
    s.ell(32, 27, 27, 24, "redwood", top=4)                                      # genderang di belakang
    s.ell(32, 26.6, 22.6, 20, "bone", top=5, dim=1)
    for k in range(14):
        t = k * math.tau / 14
        s.ell(32 + 24.8 * math.cos(t), 27 + 22 * math.sin(t), 1.2, 1.2, "gold", line=0, top=5)
    geser(s, r, 32, 31)
    s.leher(8, 52)
    s.at(32, 0)
    s.bahu(30, 50, "gold", 2)
    s.cel([(-8, 48), (10, 48), (16, 56), (12, 66), (-2, 66)], s.kulit, 4, sh=(3, 1), hl=0)            # dada terbuka separuh
    s.cel([(-30, 66), (-28, 54), (-14, 47), (-4, 52), (18, 66)], "guntur", 3, sh=(2, 1))              # kasaya
    s.lipat([[(-22, 55), (-18, 65)], [(-14, 52), (-4, 65)]], "guntur", 1)
    s.grs([(-14, 47), (-3, 53), (18, 65)], "gold", 5)
    s.grs([(12, 54), (6, 58), (0, 58)], s.kulit, 3)
    geser(s, r, 32, 31)
    s.muka(w=12.6, rahang=.92, lancip=5.4, dagu=14.6, dahi=19, pipi=.8)
    for a in (-1, 1):                                                        # telinga panjang
        s.ell(s.o[0] + a * 13.6 + (a > 0), s.o[1] + 3, 2.6, 6, s.kulit, line=1)
        s.dot([(a * 13 + (a > 0), 1), (a * 13 + (a > 0), 2), (a * 13 + (a > 0), 3)], s.kulit, 2)
        s.dot([(a * 13 + (a > 0), 8)], "gold", 5)
    for x, y in ((-3, -14), (1, -15), (5, -14), (-3, -11), (1, -12), (5, -11)):        # enam titik dupa
        s.dot([(x, y), (x + 1, y)], s.kulit, 1)
    s.dot([(-8, -11), (-7, -13), (-6, -14), (-8, -10)], s.kulit, 5)
    s.grs([(-6, 14), (1, 15.4), (8, 14)], s.kulit, 2)
    keriput(s, 12)
    s.mata(y=1, w=6, h=4, iris="guntur", jarak=3, tebal=0, lentik=False, bentuk={"biasa": "ceria", "senyum": "ceria"}.get(r))
    dy = {"sedih": (-2, 2), "marah": (3, -2), "kaget": (-4, -3), "senyum": (-2, 0)}.get(r, (-1, 0))
    for a in (-1, 1):                                                        # alis sepanjang bahu
        s.lok([(1 + a * 2.4, -5 + dy[0]), (1 + a * 8, -7 + sum(dy) / 2), (1 + a * 13, -3 + dy[1]), (1 + a * 14.6, 8 + dy[1])], 1.7, .7, "white", top=5, line=1)
    s.hidung(6, 1)
    s.mulut(y=10, w={"biasa": 6, "senyum": 8, "marah": 8, "kaget": 7}.get(r, 6), bentuk={"biasa": "naik", "senyum": "tawa", "marah": "teriak", "kaget": "teriak"}.get(r))
    if r in ("biasa", "senyum"):
        s.pipi(y=6, x=9, kuat=2 if r == "senyum" else 1, ramp="bibir")
    if r == "sedih":
        s.tetes([(-8, 6), (8, 6)])
    if r in ("marah", "kaget"):                                                 # petir kecil
        for a in (-1, 1):
            s.grs([(a * 19, -20), (a * 16, -16)], "guntur", 5)
            s.grs([(a * 16, -16), (a * 20, -14)], "guntur", 5)
            s.grs([(a * 20, -14), (a * 17, -9)], "guntur", 5)


def xinglan(s, r):
    """Star Gazer: hafal seluruh langit, lupa sarapan. Kantung matanya sudah punya nama rasi sendiri."""
    s.kulit = "k_terang"
    R = "r_biru"
    s.at(32, 0)
    s.lok([(27 * math.cos(t), 25 + 22.5 * math.sin(t)) for t in np.linspace(0, math.tau, 25)], .9, .9, "gold", top=5)      # cincin falak
    for u, q, c in ((-2.3, 2.6, "bintang"), (-.75, 3.4, "gold"), (-3.3, 1.8, "ice")):
        s.ell(32 + 27 * math.cos(u), 25 + 22.5 * math.sin(u), q, q, c, top=5)
    geser(s, r, 32, 31)
    for q in ([(-6, -12), (-17, -14), (-23, -4)], [(-8, -6), (-19, -2), (-22, 8), (-26, 12)], [(8, -10), (18, -10), (23, -2)], [(8, -4), (18, 4), (22, 14), (26, 17)], [(-7, 2), (-15, 14), (-22, 22)], [(8, 2), (16, 15), (22, 24)]):
        s.lok(q, 3.6, .6, R, mid=3.6)
    s.cel([(-12, -8), (-15, 4), (-15, 20), (-10, 30), (10, 30), (16, 20), (15, 4), (12, -8), (0, -16)], R, 1, hl=0)
    s.leher(3.8, 50)
    s.at(32, 0)
    s.bahu(22, 50, "bintang", 2)
    s.kerah("metal", y=48, dalam="white", w=2.8, bi=3)
    for x, y in ((-17, 57), (-12, 61), (-20, 63), (15, 56), (19, 62), (12, 64)):
        s.dot([(x, y)], "white", 5)
    s.grs([(-17, 57), (-12, 61), (-20, 63)], "bintang", 4)
    s.grs([(15, 56), (19, 62), (12, 64)], "bintang", 4)
    geser(s, r, 32, 31)
    s.muka(w=10, rahang=.68, lancip=2.2, dagu=13.6)
    s.cel([(-11.8, 2), (-12.6, -8), (-8, -15.4), (0, -17.6), (8, -15.4), (12.6, -8), (12, 2), (9.6, -4), (1, -8), (-9.6, -4)], R, 2)
    for q in ([(1, -15), (-6, -12), (-10, -5), (-11, 4)], [(1, -15), (-3, -10), (-7, -6), (-6, -2)], [(2, -15), (2, -9), (-1, -5)], [(2, -15), (6, -10), (6, -5)], [(3, -15), (9, -11), (11, -4), (12.6, 4)], [(-3, -16), (-8, -20), (-12, -19)], [(3, -17), (7, -21)]):
        s.lok(q, 2.5, .4, R)
    s.kilau(R, -13, .05)
    s.teduh(R)
    for x, y, q in ((-9, -12, 3), (9, -14, 2.4), (13, -4, 1.8)):                      # jepit bintang
        s.dot([(x, y)] + [(x + k, y) for k in range(-int(q), int(q) + 1)] + [(x, y + k) for k in range(-int(q), int(q) + 1)], "gold", 4)
        s.dot([(x, y), (x - 1, y), (x, y - 1)], "gold", 5)
    s.mata(w=7, h=5, iris="bintang", alis=R, ai=1, tinggi=3, sipit=2 if r in ("biasa", "marah") else 0, bentuk={"senyum": "tutup"}.get(r, "buka"), warna_bulu=R)
    s.dot([(-8, 4), (-7, 5), (-6, 5), (-5, 5), (-4, 4), (5, 5), (6, 5), (7, 5), (8, 4)], "guntur", 3)      # kantung mata
    if r in ("kaget", "senyum"):                                               # bintang di matanya
        for x in (-5, 6):
            if r == "kaget":
                s.dot([(x, 0), (x - 1, 0), (x + 1, 0), (x, -1), (x, 1)], "white", 5)
    s.hidung(6)
    s.dot([(7, 7), (8, 7), (8, 8), (9, 6)], "bintang", 2)                              # noda tinta
    s.mulut(y=10, w=4, bentuk={"biasa": "bulat" if False else "lurus", "marah": "turun"}.get(r))
    if r == "senyum":
        s.pipi(y=7)
    if r == "sedih":
        s.tetes([(-7, 7)])


def hanyuxi(s, r):
    """Frost Feather: suratnya kecil-kecil dan sangat sopan, dinginnya terasa sampai amplop."""
    s.kulit = "k_terang"
    R = "r_salju"
    geser(s, r, 32, 31)
    s.lok([(3, -16), (13, -22), (19, -14), (18, -2)], 3, .8, R, mid=4)                      # rambut disampir ke satu sisi
    s.cel([(-11, -8), (-13, 4), (-12, 18), (12, 18), (14, 4), (12, -8)], R, 2, hl=0)
    s.leher(3.8, 50)
    s.at(32, 0)
    s.bahu(20, 50, "ice", 2)
    s.cel([(-6, 48), (7, 48), (3, 58), (-2, 58)], "white", 4, sh=(2, 0), hl=0, keras=True)
    s.ell(33, 57, 2, 2.4, "blue", top=5)
    s.lipat([[(-10, 60), (-9, 65)], [(12, 60), (11, 65)]], "ice", 1)
    for a in (-1, 1):                                                        # kerah bulu burung
        for x, y, x1, y1 in ((20, 58, 29, 50), (17, 55, 27, 43), (13, 53, 22, 38), (9, 52, 16, 36), (22, 63, 31, 58)):
            s.lok([(a * (x - 4), y + 3), (a * x1, y1)], 3, 1, "langit_p", top=5)
            s.grs([(a * (x - 2), y + 1), (a * (x1 - 1), y1 + 1)], "ice", 3)
    geser(s, r, 32, 31)
    s.muka(w=9.8, rahang=.62, lancip=1.7, dagu=14.4)
    s.telinga(-10.4, 1.5, 2, 3)
    s.cel([(-11, 0), (-12, -8), (-7, -15.4), (0, -17.4), (7, -15.4), (12, -8), (11.4, 0), (9.6, -6), (-3, -13), (-9, -6)], R, 3)
    s.lok([(-5, -15), (2, -13), (8, -8), (10.6, 1)], 2.8, .8, R)
    s.lok([(-5, -15), (-9, -9), (-11, 0)], 2.2, .6, R)
    s.lok([(-5, -15.4), (5, -15), (11, -10), (13, 0), (12, 14), (17, 28)], 2.6, .9, R, mid=2.8)
    s.kilau(R, -13, .05)
    s.teduh(R)
    for k, (x, y, c) in enumerate(((-16, -23, "langit_p"), (-19, -17, "ice"), (-18, -11, "langit_p"))):      # tusuk bulu
        s.lok([(-7, -13), ((-7 + x) / 2 - 1, (-13 + y) / 2 - 1), (x, y)], 1.6, .5, c, mid=2.2, top=5)
    s.ell(s.o[0] - 7.5, s.o[1] - 13, 2, 2, "blue", top=5)
    s.lok([(-10.6, 6), (-10.8, 12)], .9, .5, "ice", top=5)
    s.mata(w=7, h=5, iris="ice", alis=R, ai=1, tinggi=4, galak=1.4 if r == "biasa" else 0, warna_bulu="r_biru", sipit=1 if r in ("biasa", "marah") else 0,
           bentuk={"senyum": "tutup"}.get(r, "buka"))
    s.hidung()
    s.mulut(y=10, w=4, bibir="cloth_r", bentuk={"senyum": "naik", "biasa": "lurus", "marah": "turun"}.get(r))
    s.dot([(7, 6)], "blue", 2)
    if r == "senyum":
        s.pipi(y=5)
    if r == "sedih":
        s.tetes([(-7, 5)])
    if r in ("marah", "kaget"):                                                 # napasnya membeku
        for x, y in ((14, 8), (18, 5), (17, 11)):
            s.dot([(x, y), (x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)], "ice", 4, glow=True)
            s.dot([(x, y)], "ice", 5, glow=True)


def shalang(s, r):
    """Serigala gurun: satu mata, satu gigi emas, dan selalu tahu isi kantongmu."""
    s.kulit = "k_gelap"
    s.at(32, 0)
    s.lok([(-14, 60), (-27, 40), (-29, 22), (-23, 9)], 2.6, .6, "metal", mid=3, top=5)              # golok lengkung
    s.lok([(-20, 60), (-13, 54)], 1.4, 1.4, "gold", top=5)
    geser(s, r, 32, 30)
    s.cel([(-13, -10), (-17, 4), (-17, 20), (-10, 26), (11, 26), (18, 20), (17, 4), (14, -10)], "sand", 2, hl=0)
    s.leher(6)
    s.at(32, 0)
    s.bahu(27, 48, "brown", 2)
    s.cel([(-7, 47), (8, 47), (2, 60)], s.kulit, 3, sh=(2, 0), hl=0)
    s.lipat([[(-20, 57), (-18, 65)], [(20, 57), (18, 65)]], "brown", 1)
    s.lok([(-16, 50), (14, 68)], 2, 2, "black")
    s.dot([(-8, 54), (-7, 55), (0, 59), (1, 60)], "gold", 4)
    s.cel([(-15, 43), (-6, 48), (2, 47), (10, 48), (17, 43), (17, 52), (6, 57), (-8, 57), (-17, 52)], "sand", 3, sh=(2, 2))       # kain leher
    s.lipat([[(-12, 48), (-2, 52), (10, 50)], [(-8, 53), (2, 55), (12, 51)]], "sand", 1)
    geser(s, r, 32, 30)
    s.muka(w=10.8, rahang=.84, lancip=3.4, dagu=15)
    s.cel([(-13, -3), (-15, -11), (-9, -19), (1, -22), (11, -19), (15.6, -11), (13.6, -3), (7, -9), (-5, -9)], "sand", 3, sh=(3, 1))
    s.lipat([[(-13, -7), (-3, -14), (9, -18)], [(13, -6), (5, -13), (-6, -17)]], "sand", 1)
    s.lok([(-13, -6), (0, -10), (13.6, -6)], 1.5, 1.5, "cloth_r")
    s.lok([(-13, -4), (-15, 6), (-13, 16)], 2.4, 1.4, "sand")
    s.lok([(13.4, -4), (15.6, 6), (14, 16)], 2.4, 1.4, "sand")
    s.cel([(-1.4, -11), (0, -13), (3, -13), (4.4, -11), (3, -7), (0, -7)], "bone", 5, sh=(1, 1), keras=True)         # tengkorak kecil
    s.dot([(0, -11), (2, -11)], "black", 0)
    s.teduh("sand", "cloth_r")
    m = s.wajah & (s.Y - s.o[1] > 8 - .03 * (s.X - s.o[0]) ** 2) & s.ada(s.kulit)
    s.i[m & ((s.X.astype(int) + s.Y.astype(int)) % 2 == 0)] = 2
    s.mata(w=6, h=4, iris="gold", alis="black", ai=0, tebal=2, tinggi=2, lentik=False, warna_bulu="black", galak=1 if r == "biasa" else 0, bentuk="buka", lirik=1 if r == "biasa" else 0)
    s.cel([(3, -4), (11, -4), (11, 2), (7.4, 4.4), (3.6, 2)], "black", 2, sh=(1, 1), keras=True)                # penutup mata
    s.grs([(3, -4), (-6, -9)], "black", 1)
    s.grs([(10, -4), (12, -5)], "black", 1)
    s.grs([(8, 5), (7, 8), (9, 11)], s.kulit, 5)
    s.hidung(6, 1)
    s.mulut(y=10, w=7 if r in ("biasa", "senyum") else 6, bentuk={"biasa": "miring", "senyum": "tawa", "marah": "teriak"}.get(r))
    if r in ("senyum", "marah"):
        s.dot([(2, 10 if r == "senyum" else 8), (3, 10 if r == "senyum" else 8)], "gold", 5)
    if r == "biasa":
        s.dot([(4, 10)], "gold", 5)
    if r == "sedih":
        s.tetes([(-7, 5)])
    if r == "kaget":
        s.tetes([(-10, -1)])


def liusan(s, r):
    """Liu Sanqian: menagih tol untuk melamun. Kuenya gratis, daftarnya dibaca dulu saja."""
    s.kulit = "k_terang"
    geser(s, r, 31, 30)
    s.cel([(-10, -8), (-11, 4), (-9, 12), (9, 12), (11, 4), (10, -8)], "hair", 1, hl=0)
    s.leher(3.2, 48)
    s.at(31, 0)
    s.bahu(19, 48, "dedalu", 3)
    s.kerah("bone", y=46, dalam="white", w=3, bi=3)
    s.lipat([[(-12, 56), (-11, 65)], [(13, 56), (12, 65)]], "dedalu", 1)
    geser(s, r, 31, 30)
    s.muka(w=9.2, rahang=.56, lancip=1.8, dagu=16)                                 # muka tikus
    s.telinga(-10.6, 1, 3, 4)
    s.ell(s.o[0] + 11, s.o[1] + 1, 2, 3.4, s.kulit, line=1)
    s.dot([(-6, 7), (-6, 8), (-5, 9), (7, 7), (7, 8), (6, 9)], s.kulit, 3)
    s.lok([(-7, -9), (-9.4, -4), (-9.4, 1)], 1.6, .5, "hair")
    s.lok([(7, -9), (9.6, -4), (9.4, 1)], 1.6, .5, "hair")
    s.cel([(-10.6, -7), (-9, -14), (-7, -26), (0, -27.4), (8, -26), (10, -14), (11, -7), (0, -9.4)], "dedalu", 2, sh=(4, 1))     # topi tinggi
    s.grs([(-8, -20), (0, -21.4), (8.6, -20)], "dedalu", 0)
    s.lok([(-10.6, -7.6), (0, -10), (11, -7.6)], 1.2, 1.2, "bone")
    s.cel([(-2, -19), (4, -19), (4, -13), (-2, -13)], "gold", 4, sh=(1, 1), keras=True)              # keping tol
    s.dot([(1, -17), (1, -16), (0, -16)], "gold", 1)
    s.lok([(7, -24), (13, -27), (17, -22), (16, -14)], .7, .5, "dedalu", top=5)                 # ranting dedalu
    for x, y in ((14, -25), (17, -20), (15.6, -15), (17.4, -16)):
        s.lok([(x, y), (x + 1.6, y + 3)], 1, .4, "dedalu", top=5, line=1)
    s.teduh("dedalu", "bone", "hair")
    s.mata(w=5, h=4, iris="black", jarak=3, tebal=1, tinggi=4, alis="hair", ai=0, lentik=False, bentuk="buka" if r != "senyum" else "ceria", lirik={"biasa": 1}.get(r, 0), galak=-.8 if r == "biasa" else 0)
    s.hidung(5, 1)
    s.dot([(3, 5), (4, 6)], "peach", 4)
    d = {"senyum": -3, "kaget": -4, "sedih": 3, "marah": -1}.get(r, 0)
    s.grs([(-1, 8), (-4, 9), (-7, 8 + d / 2), (-10, 6 + d), (-9, 4 + d)], "hair", 0)                     # kumis dua helai
    s.grs([(4, 8), (7, 9), (10, 8 + d / 2), (13, 6 + d), (12, 4 + d)], "hair", 0)
    s.mulut(y=11, w=5, bentuk={"biasa": "naik", "senyum": "tawa", "marah": "teriak"}.get(r))
    if r == "biasa":
        s.dot([(0, 11), (1, 11)], "white", 5)                                       # gigi depan
    if r in ("kaget", "sedih"):
        s.tetes([(9, -4)] + ([(-8, 4)] if r == "sedih" else []))
    s.at(32, 0)                                                               # daftar tarif menjuntai
    y = {"marah": 36, "kaget": 42}.get(r, 40)
    s.cel([(16, y), (29, y), (28, y + 12), (30, y + 28), (17, y + 28), (15, y + 12)], "bone", 4, sh=(2, 0), keras=True)
    s.lok([(15, y), (30, y)], 1.6, 1.6, "wood")
    for k in range(5):
        s.dot([(x, y + 4 + k * 4) for x in range(18, 25 - k % 2 * 2)], "black", 2)
        s.dot([(27, y + 4 + k * 4), (26, y + 4 + k * 4)], "cloth_r", 3)
    for k in range(3):
        s.lok([(12, y + 2 + k * 2.6), (17, y + 2 + k * 2.6)], 1.4, 1.2, s.kulit, line=1)


def fengbaobao(s, r):
    """Red Kite: semua layangannya bernama Baobao, dan semuanya sensitif."""
    s.kulit = "skin"
    R = "hair"
    s.at(32, 0)                                                               # layangan elang di punggung
    s.cel([(0, 30), (-14, 14), (-31, 9, 1), (-25, 20), (-30, 24), (-22, 30), (-26, 36), (-10, 42), (0, 46), (11, 42), (27, 36), (23, 30), (31, 24), (26, 20), (32, 9, 1), (15, 14)], "layang", 3, sh=(1, 2))
    for a in (-1, 1):
        s.grs([(a * 4, 30), (a * 16, 20), (a * 30, 10)], "gold", 4)
        s.grs([(a * 6, 36), (a * 16, 28), (a * 28, 24)], "layang", 1)
        s.ell(32 + a * 20, 22, 2.6, 2.2, "gold", top=5)
        s.dot([(a * 20, 22)], "black", 0)
    geser(s, r, 32, 31)
    s.leher(4, 50)
    s.at(32, 0)
    s.bahu(21, 49, "layang", 2)
    s.kerah("gold", y=47, dalam="white", w=3.6)
    s.lipat([[(-14, 57), (-13, 65)], [(15, 57), (13, 65)]], "layang", 1)
    geser(s, r, 32, 31)
    s.muka(w=11.6, rahang=.8, lancip=3, dagu=12.8, pipi=.8)
    s.telinga(-12.4, 1.5, 2.2, 3.4)
    s.cel([(-12, -2), (-13, -9), (-7, -15.4), (0, -17), (7, -15.4), (13, -9), (12, -2), (10, -8), (0, -11), (-10, -8)], R, 2)
    s.ell(s.o[0], s.o[1] - 18.6, 5.4, 4.6, R, top=4)
    for a in (-1, 1):                                                        # dua bulu elang mencuat
        s.lok([(a * 3, -18), (a * 10, -25), (a * 14, -29)], 1.8, .5, "layang", mid=2.4, top=5)
    s.lok([(-5, -16), (0, -15), (6, -16)], 1.7, 1.7, "gold", top=5)
    s.ell(s.o[0] + .5, s.o[1] - 15.4, 1.8, 1.8, "layang", top=5)
    s.lok([(0, -13), (-3, -10), (-1, -7)], 1.4, .4, R)                              # jambul kecil melengkung
    s.teduh(R)
    s.mata(w=6, h=6, iris="brown", alis=R, ai=0, tebal=2, tinggi=3, lentik=False, galak=1 if r == "biasa" else 0, bentuk="buka" if r != "senyum" else "ceria")
    s.hidung(5)
    s.mulut(y=9, w={"marah": 9, "kaget": 8, "senyum": 7}.get(r, 5), bentuk={"biasa": "turun", "marah": "teriak", "kaget": "teriak", "senyum": "tawa"}.get(r))
    s.pipi(y=5, x=9, kuat=2 if r != "biasa" else 1)
    s.dot([(-8, 11), (-7, 12), (8, 11), (9, 10)], s.kulit, 3)
    if r == "sedih":                                                          # banjir
        for x in (-6, 7):
            for y in (4, 6, 8, 10):
                s.dot([(x, y), (x, y + 1), (x + 1, y + 1), (x + 1, y)], "ice", 4 + (y // 2) % 2)
    if r == "marah":
        s.dot([(9, -9), (10, -10), (9, -11), (11, -9), (11, -11)], "cloth_r", 4)
    s.at(32, 0)                                                               # gulungan benang
    s.lok([(20, 66), (20, 50)], 1, 1, "wood")
    s.lok([(20, 53), (20, 61)], 5, 5, "gandum", top=5)
    for k in range(4):
        s.grs([(15, 53 + k * 3), (25, 54.6 + k * 3)], "layang", 3)
    s.lok([(15, 51.4), (25, 51.4)], 1.2, 1.2, "wood")
    s.grs([(24, 54), (28, 44), (29, 32)], "gandum", 4)


def hebairong(s, r):
    """Nine Crane: meminta maaf ke gerbang sesudah meminta maaf ke orangnya. Bangau nomor empat ikut."""
    s.kulit = "k_tua"
    R = "white"
    n = {"kaget": -3, "marah": -1}.get(r, 0)
    s.at(32, 0)                                                               # bangau nomor empat
    s.lok([(22, 66), (17, 52), (24, 38 + n), (22, 26 + n)], 5, 2.2, "white", mid=2.6, top=5)
    s.lok([(24, 40 + n), (22, 26 + n)], 2.2, 2.2, "black")
    s.ell(54, 22 + n, 3.8, 3.4, "white", top=5)
    s.lok([(20, 19.6 + n), (24, 19.6 + n)], 1.2, 1, "cloth_r", top=5)
    s.lok([(25, 22.6 + n), (31, 24 + n)], 1.2, .6, "sand", line=1)
    if r in ("kaget", "marah"):
        s.lok([(25, 24.6 + n), (30, 28 + n)], .9, .5, "sand", line=1)
    s.dot([(22, 21 + n), (23, 21 + n)] + ([(21, 20 + n)] if r != "kaget" else [(22, 20 + n)]), "black", 0)
    geser(s, r, 27, 31)
    s.leher(3.6, 50)
    s.at(27, 0)
    s.bahu(21, 49, "white", 3)
    s.kerah("black", y=47, dalam="white", w=3, bi=3)
    s.lipat([[(-13, 57), (-12, 65)], [(13, 57), (12, 65)]], "white", 1)
    for x in (-20, -17):
        s.lok([(x, 58), (x - 2, 66)], 1.8, 1, "black")
    geser(s, r, 27, 31)
    s.cel([(-11, -6), (-13, 4), (-11, 12), (11, 12), (13, 4), (11, -6)], R, 2, hl=0)
    s.muka(w=10, rahang=.74, lancip=2.8, dagu=14, dahi=16)
    s.telinga(-11, 2, 2.4, 4)
    for a in (-1, 1):                                                        # rambut halus di samping, atas botak
        s.lok([(a * 9, -11), (a * 13, -6), (a * 12.6, 3)], 2.6, 1, R, mid=3)
        s.lok([(a * 11, -8), (a * 16, -10), (a * 19, -8)], 1.6, .5, R)
    s.ell(s.o[0], s.o[1] - 15.4, 5, 2.6, "cloth_r", top=5)                          # topi mungil semerah jambul bangau
    s.dot([(-5, -11), (-4, -12), (-6, -10)], s.kulit, 5)
    keriput(s, 10, True)
    d = {"marah": (1, 0), "kaget": (-3, -2), "senyum": (-2, 1)}.get(r, (-2, 2))                  # selalu cemas
    s.mata(y=1, w=5, h=4, iris="brown", tebal=0, lentik=False, bentuk="buka" if r != "senyum" else "ceria")
    for a in (-1, 1):
        s.lok([(1 + a * 2.4, -4 + d[0]), (1 + a * 6, -4.6 + sum(d) / 2), (1 + a * 10, -3 + d[1])], 1.3, .6, R, top=5, line=1)
    s.hidung(5, 1)
    s.lok([(0, 8.6), (-4, 9), (-8, 13), (-8, 19)], 1.2, .5, R, line=1)
    s.lok([(3, 8.6), (6, 9), (10, 13), (10, 19)], 1.2, .5, R, line=1)
    s.lok([(1, 14.6), (1, 21), (2, 28)], 2.6, .5, R, mid=2)
    s.mulut(y=11, w=4, bentuk={"biasa": "turun", "marah": "turun", "senyum": "naik"}.get(r))
    if r == "biasa":
        s.tetes([(9, -7)])
    if r == "sedih":
        s.tetes([(-6, 6), (7, 6)])
    if r == "kaget":
        s.tetes([(9, -7), (-9, -3)])
    if r == "senyum":
        s.pipi(y=6)
    if r == "marah":
        s.pipi(y=6, kuat=2)


def ou(s, r):
    """Granny Ou: lumpurnya dibawa sendiri, dua gentong. Payungnya daun teratai."""
    s.kulit = "k_sawo"
    R = "bone"
    geser(s, r, 32, 38)
    s.cel([(-14, -4), (-15, 6), (-11, 13), (11, 13), (15, 6), (14, -4)], R, 2, hl=0)
    s.leher(4, 56)
    s.at(32, 0)
    s.cel([(-21, 66, 1), (-19, 57), (-10, 52), (11, 52), (20, 57), (22, 66, 1)], "lumpur", 3, sh=(3, 1))
    s.kerah("dedalu", y=52, dalam=None, w=3)
    s.lipat([[(-13, 59), (-12, 65)], [(14, 59), (13, 65)]], "lumpur", 1)
    geser(s, r, 32, 38)
    s.muka(w=11.6, rahang=.84, lancip=3, dagu=12, dahi=13, pipi=1)
    s.telinga(-12.8, 2, 2.4, 3.6)
    s.cel([(-12.6, 0), (-13, -8), (-6, -13), (1, -14), (8, -13), (13.4, -8), (13, 0), (9, -6), (1, -8), (-8, -6)], R, 3)
    s.lok([(-10, -4), (-15, 1), (-13, 7)], 2, .6, R)
    s.lok([(10.6, -4), (15.6, 1), (14, 7)], 2, .6, R)
    s.lok([(-3, -10), (-6, -6), (-10, -5)], 1.4, .4, R)
    # daun teratai jadi caping
    s.cel([(-28, -8), (-20, -17), (-7, -24), (3, -25), (15, -22), (25, -14), (29, -7), (20, -9), (12, -6), (3, -9), (-8, -6), (-18, -9)], "giok", 3, sh=(2, 2))
    for q in ([(1, -23), (-10, -17), (-25, -8)], [(1, -23), (-3, -15), (-8, -7)], [(2, -23), (6, -15), (11, -7)], [(2, -23), (14, -16), (26, -9)]):
        s.grs(q, "giok", 1)
        s.grs([(x, y - 1) for x, y in q], "giok", 4)
    s.ell(s.o[0] + 1, s.o[1] - 23.4, 2.4, 1.6, "dedalu", top=5)
    s.ell(s.o[0] - 15, s.o[1] - 14.6, 1.7, 1.5, "ice", top=5)                            # embun menggelinding
    s.teduh("giok", R)
    keriput(s, 11, True)
    s.dot([(-9, 5), (-10, 6), (-9, 7), (10, 5), (11, 6), (10, 7), (-2, 11), (4, 11)], s.kulit, 2)
    s.mata(y=1, w=6, h=3, iris="brown", alis=R, ai=2, tebal=1, tinggi=3, lentik=False, bentuk={"biasa": "ceria", "senyum": "ceria"}.get(r))
    s.hidung(5, 1)
    s.dot([(3, 4), (4, 5)], "bibir", 4)
    s.mulut(y=9, w={"senyum": 7}.get(r, 5), bentuk={"biasa": "naik", "senyum": "teriak", "marah": "turun"}.get(r))
    if r == "senyum":                                                         # giginya tinggal satu
        s.r[s.ada("white") & (s.Y > s.o[1] + 6) & (s.Y < s.o[1] + 9) & (abs(s.X - s.o[0]) < 7)] = NAMES.index("bibir")
        s.dot([(2, 7), (3, 7), (2, 8), (3, 8)], "white", 5)
    s.pipi(y=5, x=8, ramp="bibir", kuat=2 if r == "senyum" else 1)
    for x, y in ((-7, 8), (-6, 8), (-7, 9), (-6, 9), (-5, 9), (9, 1), (10, 1), (10, 2), (9, 2)):           # cipratan lumpur
        s.dot([(x, y)], "lumpur", 2)
    if r == "sedih":
        s.tetes([(-7, 5)])
    if r == "kaget":
        s.tetes([(12, -3)])


def luheizi(s, r):
    """Black Reed: sudah duduk di ruang kerjamu, padahal pintunya terkunci."""
    s.kulit = "k_sawo"
    R = "alang"
    s.at(32, 0)
    for x, y in ((-27, 20), (-23, 10), (24, 16), (28, 26)):                          # alang-alang
        s.grs([(x * .8, 66), (x, y + 12), (x, y)], "dedalu", 1)
        s.lok([(x, y - 1), (x, y + 6)], 1.7, 1.5, "bark")
    geser(s, r, 32, 32)
    s.cel([(-11, -8), (-12, 4), (-9, 12), (10, 12), (12, 4), (11, -8)], "black", 1, hl=0)
    s.leher(4.2, 50)
    s.at(32, 0)
    s.bahu(23, 49, R, 2)
    s.kerah("black", y=47, dalam="grey", w=3.4, bi=2)
    s.lipat([[(-15, 57), (-13, 65)], [(16, 57), (14, 65)]], R, 1)
    s.cel([(-13, 45), (-6, 49), (2, 48), (9, 49), (14, 45), (15, 52), (5, 56), (-7, 56), (-15, 52)], "alang", 3, sh=(2, 2))
    geser(s, r, 32, 32)
    s.muka(w=10, rahang=.66, lancip=2.2, dagu=14.6)
    s.lok([(-8, -8), (-10.6, -2), (-10, 6)], 1.9, .5, "black")
    s.lok([(8, -8), (10.8, -2), (10.4, 6)], 1.9, .5, "black")
    s.lok([(4, -9), (1, -4), (3, 1)], 1.7, .4, "black")
    m = s.wajah & (s.Y - s.o[1] < (1.4 if r != "kaget" else -5)) & s.ada(s.kulit)             # muka separuh dalam bayangan caping
    s.i[m] = np.maximum(s.i[m] - 2, 1)
    s.mata(w=6, h=4, iris="gold", alis="black", ai=0, tinggi=2, tebal=1, lentik=False, warna_bulu="black", galak=1 if r == "biasa" else 0, sipit=1 if r in ("biasa", "marah") else 0,
           lirik=1 if r in ("biasa", "senyum") else 0, bentuk="buka" if r != "senyum" else "buka", kiri="ceria" if r == "senyum" else None)
    s.hidung(5)
    s.dot([(1, 14), (1, 15), (0, 13), (2, 13)], "black", 1)
    s.mulut(y=10, w=5, bentuk={"biasa": "miring", "senyum": "miring", "marah": "geram"}.get(r))
    if r != "kaget":                                                          # batang alang-alang di gigi
        s.lok([(4, 9.6), (12, 7), (18, 9)], .7, .6, "dedalu", line=1)
        s.lok([(17, 8.4), (21, 11)], 1.4, 1, "bark")
    t = {"kaget": -5, "marah": 1}.get(r, 0)
    s.cel([(-27, -4 + t), (-13, -13 + t), (-3, -22 + t, 1), (4, -22 + t, 1), (15, -13 + t), (28, -4 + t), (14, -6 + t), (0, -7 + t), (-14, -6 + t)], "alang", 3, sh=(4, 1))      # caping hitam
    for x in (-20, -13, -6, 1, 8, 15, 22):
        s.grs([(1 + (x - 1) * .16, -20 + t), (x, -7 + abs(x) * .13 + t)], "alang", 1)
    s.grs([(-26, -4 + t), (-13, -7 + t), (0, -8 + t), (14, -7 + t), (27, -4 + t)], "alang", 5)
    if r == "sedih":
        s.tetes([(-6, 6)])
    if r == "kaget":
        s.tetes([(11, 0)])


def shidadan(s, r):
    """Shi Dadan, 'Nyali Besar', orang paling pemalu di selatan. Kodoknya yang berani menatap tamu."""
    s.kulit = "k_sawo"
    R = "katak"
    geser(s, r, 32, 35)
    s.leher(9, 56)
    s.at(32, 0)
    s.cel([(-30, 66, 1), (-28, 57), (-16, 50), (17, 50), (29, 57), (31, 66, 1)], R, 3, sh=(3, 1))
    s.kerah("lumpur", y=51, dalam="bone", w=4)
    s.lipat([[(-20, 58), (-18, 65)], [(20, 58), (18, 65)]], R, 1)
    for x, y in ((-23, 60), (-15, 62), (23, 62), (16, 58)):
        s.ell(32 + x, y, 1.8, 1.4, R, top=5)
    geser(s, r, 32, 35)
    s.muka(w=15, rahang=.9, lancip=7, dagu=13, dahi=13, pipi=1.4)                        # lebar seperti kodok batu
    s.telinga(-16.4, 1, 2.2, 3.4)
    s.cel([(-15, -2), (-15.6, -9), (-9, -14.4), (0, -16), (10, -14.4), (16, -9), (15.6, -2), (11, -7), (0, -9), (-10, -7)], "hair", 2)
    for x in (-11, -6, -1, 4, 9, 13):                                            # rambut mangkuk
        s.lok([(x * .7, -13), (x, -6.6 + abs(x) * .16)], 2.4, 1.4, "hair", line=1)
    s.teduh("hair")
    s.mata(y=0, w=6, h=6, iris="katak", jarak=6, tebal=2, tinggi=2, lentik=False, bentuk="buka" if r != "senyum" else "ceria", lirik={"biasa": -1, "marah": 0}.get(r, 0))
    s.hidung(5, 1)
    b = {"biasa": [(-9, 9), (-5, 10), (1, 9), (7, 10), (11, 9)], "senyum": [(-11, 6), (-7, 9), (1, 11), (9, 9), (13, 6)], "sedih": [(-8, 11), (-3, 9), (1, 9), (6, 9), (10, 11)],
         "marah": [(-9, 11), (-4, 9), (1, 9), (7, 9), (11, 11)]}.get(r)
    if b:
        s.grs(b, s.kulit, 1)                                                     # mulut selebar muka
        s.grs([(x, y + 1) for x, y in b[1:-1]], s.kulit, 2)
    else:
        s.mulut(y=9, w=8, bentuk="teriak")
    s.pipi(y=5, x=11, kuat=2, ramp="bibir" if r in ("senyum", "marah") else "peach")
    s.grs([(-8, 14), (1, 15.4), (10, 14)], s.kulit, 2)
    if r in ("biasa", "kaget"):
        s.tetes([(14, -3)])
    if r == "sedih":
        s.tetes([(-10, 5), (11, 5)])
    # kodok di kepala; rautnya kebalikan dari tuannya
    y = -18
    s.ell(s.o[0] + 1, s.o[1] + y, 8, 5, "scale_g", top=4)
    s.ell(s.o[0] + 1, s.o[1] + y + 2.4, 5, 2.4, "dedalu", line=0, top=5)
    for a in (-1, 1):
        s.ell(s.o[0] + 1 + a * 4.6, s.o[1] + y - 4.6, 2.8, 2.8, "scale_g", top=5, line=1)
        if r == "senyum":
            s.dot([(a * 5 - 1, y - 5), (a * 5, y - 6), (a * 5 + 1, y - 5)], "black", 0)
        else:
            s.dot([(a * 5, y - 5), (a * 5 + 1, y - 5), (a * 5, y - 6), (a * 5 + 1, y - 6)], "gold", 5)
            s.dot([(a * 5, y - 5), (a * 5 + 1, y - 5)], "black", 0)
        s.ell(s.o[0] + 1 + a * 7.4, s.o[1] + y + 3.4, 2.6, 1.6, "scale_g", top=4)
    s.grs([(-4, y - 1), (1, y + (1 if r != "marah" else -2)), (6, y - 1)], "scale_g", 0)


WAJAH = [gutao, xiaoman, heshi, yuze, qian7, bibisun, lian, shuo, zhaoheng, kun, fugui, wuming, yanzhuo, lingxiao, yuncang, jianwuchen,
         huomei, tieshan, manqiu, miaoyin, leiyin, xinglan, hanyuxi, shalang, liusan, fengbaobao, hebairong, ou, luheizi, shidadan]


def potret(f):
    im = np.zeros((64, 320, 4), np.uint8)
    for i, r in enumerate(RAUT):
        s = P(r)
        f(s, r)
        im[:, i * 64:i * 64 + 64] = s.out()
        assert (im[:, i * 64:i * 64 + 64, 3] > 0).sum() > 900, f.__name__
        for j in range(i):
            assert (im[:, j * 64:j * 64 + 64] != im[:, i * 64:i * 64 + 64]).any(-1).sum() > 6, (f.__name__, RAUT[j], RAUT[i], "nyaris sama")
    return im


# ============================================================ npc_<id>: 24x32, dua bingkai napas
def kepala(c, x, y, art, st, /, **ganti):
    """Cap kepala; baris terakhir menempel di leher (y)."""
    c.stamp(x - len(art[0]) // 2, y + 1 - len(art), art, mc.human_key(st) | ganti)


def ganti_kulit(c, r):
    c.r[c.r == NAMES.index("skin")] = NAMES.index(r)


def lengan2(c, x, y, st, kiri, kanan, lebar=4.6, wide=2.3, hand=True):
    for s, (dx, dy) in ((-1, kiri), (1, kanan)):
        mc.arm(c, (x + s * lebar, y + 2), (x + dx, y + dy), st, wide=wide, hand=hand)


def bersedekap(c, x, y, st, lebar=4.6):
    """Tangan masuk lengan baju di depan perut."""
    for s in (-1, 1):
        c.tube([(x + s * lebar, y + 2.4), (x + s * (lebar + .6), y + 5.4), (x + s * 1.4, y + 7)], [1.7, 2.1, 2.1], st["robe"], top=4)
    c.seg((x, y + 5.4), (x, y + 8.4), st["trim"], 4)


def n_gutao(c, f):
    st = dict(robe="rami", trim="lumpur", sash="lumpur", hair="r_abu", boot="lumpur")
    c.tube([(19.4, 11 + f), (20, 31)], .9, "wood")
    c.poly([(17, 24), (22, 24), (23.6, 31), (15.4, 31)], "sand", top=5)
    c.seg((17, 24), (22, 24), "cloth_r", 3)
    for k in (17, 19, 21):
        c.seg((k, 26), (k, 30), "sand", 2)
    x, y = mc.npc_base(c, f, st)
    c.poly([(x - 5, y + 10), (x - 1.6, y + 10), (x - 1.6, y + 13), (x - 5, y + 13)], "blue", idx=2)
    lengan2(c, x, y, st, (-5.2, 7), (6.6, 4))
    kepala(c, x, y, ["....XXXXg...", "....bcb.....", "...bccdb....", "..bcdddcb...", ".bcsssssrcb.", ".bsssssssrb.", ".bsbbssbbrb.", ".rsEsssErrb.", ".qsssrssrq..", "..rccrccrq..", "..qrsmsrq...", "...qrcrq....", "....bcb....."],
           st, X=("wood", 3), g=("wood", 4))
    ganti_kulit(c, "k_tua")


def n_xiaoman(c, f):
    st = dict(robe="scale_g", trim="bone", sash="cloth_r", hair="r_coklat", boot="brown")
    c.tube([(17, 3 + f), (20.6, 4.6 + f), (21, 10 + f * 2)], [1.8, 2.2, .7], "r_coklat", top=4)
    x, y = mc.npc_base(c, f, st)
    c.poly([(x - 6.4, 25), (x + 6.4, 25), (x + 7, 30), (x - 7, 30)], "scale_g", idx=0, line=0)      # celana pendek dan kaki
    c.r[25:31] = np.where(c.r[25:31] >= 0, -1, -1)
    for s in (-1, 1):
        c.tube([(x + s * 2.4, 24), (x + s * 2.6, 29)], 1.7, "rami", dim=1)
        c.ell(x + s * 2.8, 29.8, 2, 1.4, "brown", top=4)
    c.poly([(x - 5, y + 2), (x - 2, y + 2), (x - 2, y + 5), (x - 5, y + 5)], "gold", idx=2)
    mc.arm(c, (x - 4.6, y + 2), (x - 4.6, y + 6.6), st)
    mc.arm(c, (x + 4.6, y + 2), (x + 7, y + 3), st)
    c.ell(x + 8.6, y - 1 - f * 2.4, 1.8, 1.8, "gold", top=5)                      # koin dilempar-lempar
    kepala(c, x, y, ["...bd.cb....", "..bccdccb.xx", ".bcddddccbxx", ".bcdddcdccx.", ".bcdcddcdcb.", ".bdcsdsccdb.", ".bcssssssrb.", ".bcsEssErrb.", ".bcsesserqb.", "..bqrssrrb..", "..b.qrmmb...", "....qrrq...."], st | {"rib": "teal"},
           m=("cloth_r", 3), e=("gold", 2))


def n_heshi(c, f):
    st = dict(robe="rami", trim="lumpur", sash="lumpur", hair="hair", boot="brown")
    x, y = mc.npc_base(c, f, st, belly=2.2)
    for s in (-1, 1):                                                        # lengan telanjang sebesar batang kayu
        c.tube([(x + s * 7, y + 2), (x + s * 8.4, y + 6), (x + s * 7.6, y + 10)], [2.6, 2.6, 2], "skin", top=4)
        c.seg((x + s * 8 - 2, y + 8), (x + s * 8 + 2, y + 8), "bone", 4)
    kepala(c, x, y, ["...bcbcbcb...", "..bcdcdcdcb..", ".bcdddddccba.", ".bcddddddcba.", ".bdsssssssrb.", ".rsbbsssbbrq.", ".rsEssssEsrq.", ".qsessssesrq.", ".rssssrssssq.", "..rsssmmssrq.", "..qrssssssq..", "...qqrrrrq..."], st)
    ganti_kulit(c, "k_sawo")
    q = -f                                                                    # Jenderal di bahu kanan
    c.ell(x + 8, y - 1.6 + q, 3, 2.4, "bone", top=5)
    c.tube([(x + 9.4, y - 2 + q), (x + 10, y - 5.4 + q)], [1.5, 1.2], "bone", top=5)
    c.px([(x + 9, y - 8 + q), (x + 10, y - 8 + q), (x + 10, y - 7 + q)], "cloth_r", 4)
    c.px([(x + 10, y - 6 + q)], "black", 0)
    c.px([(x + 11, y - 5 + q)], "gold", 4)
    c.px([(x + 5, y - 3 + q), (x + 4, y - 4 + q)], "r_api", 3)


def n_yuze(c, f):
    st = dict(robe="matahari", trim="black", sash="black", hair="hair", boot="black", eye=("fire", 1))
    c.tube([(10, 2 + f), (5, 3 + f), (4, 9 + f), (3.6 - f * .5, 15 + f)], [1.6, 2.2, 1.9, .7], "hair", top=4)
    x, y = mc.npc_base(c, f, st)
    c.poly([(x - 4.6, y + 1.6), (x - 2, y + 1.6), (x - 2, y + 4.4), (x - 4.6, y + 4.4)], "tungku", idx=2)
    c.px([(x - 5, y + 2), (x - 4, y + 4), (x - 2, y + 1)], "gandum", 4)
    mc.arm(c, (x - 4.6, y + 2), (x - 3, y + 6), st)                              # berkacak pinggang
    mc.arm(c, (x + 4.6, y + 2), (x + 6.6, y + 4.4), st)
    c.tube([(x + 7, y + 4), (x + 10, y + 3.4)], .6, "wood", line=1)
    c.ell(x + 9.6, y + 8, 2.3, 2.7, "lava", top=5)
    c.px([(x + 9, y + 7), (x + 9, y + 8), (x + 9 + f, y + 9)], "lava", 5)
    c.px([(x + 8, y + 5), (x + 9, y + 5), (x + 10, y + 5), (x + 8, y + 10), (x + 9, y + 10), (x + 10, y + 10)], "gold", 3)
    kepala(c, x, y, ["....G.G.G...", "....gGGGg...", "...bcddcb...", "..bcdddccb..", ".bcdddcccba.", ".bcdcddccba.", ".bcscdccrba.", ".bcsscsrrba.", ".bsEssrErba.", "..sesssesb..", "..rsssrsq...", "...rsmsq....", "....qrq....."], st)
    ganti_kulit(c, "k_terang")


def n_qian7(c, f):
    st = dict(robe="r_pudar", trim="white", sash="grey", hair="r_pudar", boot="grey", eye=("water", 2))
    x, y = mc.npc_base(c, f, st)
    lengan2(c, x, y, st, (-3, 6.6), (3, 6.6), wide=2)
    c.poly([(x - 3, y + 3), (x + 3, y + 3), (x + 3, y + 8.6), (x - 3, y + 8.6)], "wood", idx=4, line=2)
    c.px([(x - 2, y + 5), (x - 1, y + 5), (x, y + 5), (x + 1, y + 5), (x - 1, y + 4), (x - 1, y + 6), (x, y + 7), (x + 1, y + 7)], "wood", 0)
    kepala(c, x, y, ["............", "...bccccb...", "..bcdddccb..", ".bcdddcccba.", ".bcddcdccba.", ".bcdcdcdcba.", ".bcdccdscba.", ".bccbssErba.", ".bccessesba.", ".bcqsssrrba.", ".bcbrsmrbba.", ".bcb.qrq.bb.", ".b........b."], st)
    ganti_kulit(c, "k_terang")
    m = (c.r >= 0) & (c.Y > 24) & (abs(c.X - 12) > 4) & ((c.X.astype(int) + c.Y.astype(int) + f) % 2 == 0)      # nyaris terlewat oleh mata
    c.a[m] = 120


def n_bibisun(c, f):
    st = dict(robe="peach", trim="teal", sash="teal", hair="hair", boot="teal")
    x, y = mc.npc_base(c, f, st, belly=1.4)
    c.poly([(x - 4, y + 8), (x + 4, y + 8), (x + 5.4, 26), (x - 5.4, 26)], "teal", top=4, line=1)
    c.px([(x - 3, y + 10), (x + 2, y + 12)], "gold", 4)
    mc.arm(c, (x - 5.6, y + 2), (x - 5.4, y + 7), st)                            # tangan di pinggul
    mc.arm(c, (x + 5.6, y + 2), (x + 7, y + 4), st)
    c.poly([(x + 5.4, y + 1), (x + 11, y), (x + 11.6, y + 6), (x + 6, y + 7)], "cloth_r", idx=3, line=2)
    c.poly([(x + 7, y + 2.4), (x + 10, y + 2), (x + 10, y + 4), (x + 7, y + 4.4)], "bone", idx=5, line=0)
    kepala(c, x, y, ["g..bccb.....", ".gbcddcb....", "..gcddcb....", "..bcdddccb..", ".bcdddddccb.", ".bcddjdjccb.", ".bcdsssssrb.", ".bcsssssrrb.", ".bsEsssErrb.", ".Gsesssesrb.", ".gpsssrspb..", "..qrsmmsrq..", "...qrrrrq..."], st | {"hat": "r_abu"},
           m=("cloth_r", 3), p=("peach", 3))
    ganti_kulit(c, "k_sawo")


def n_lian(c, f):
    st = dict(robe="gandum", trim="gold", sash="giok", hair="hair", boot="giok", eye=("giok", 1))
    c.poly([(7.6, y0 := 8 + f), (16.4, y0), (17.6, y0 + 13), (6.4, y0 + 13)], "hair", top=3)
    x, y = mc.npc_base(c, f, st)
    for s in (-1, 1):                                                        # selempang giok jatuh
        c.poly([(x + s * 1.4, y + .6), (x + s * 3.8, y + .6), (x + s * 3, y + 6), (x + s * .8, y + 6)], "giok", idx=4 if s < 0 else 3)
        c.seg((x + s * 1.6, y + 9), (x + s * 2.6, 25), "giok", 4 if s < 0 else 3)
    c.px([(x, y + 1), (x - 1, y + 1)], "gold", 5)
    lengan2(c, x, y, st, (-2.6, 6.4), (2.6, 6.4), wide=2.4)
    c.poly([(x - 3, y + 5), (x + 3, y + 5), (x + 3, y + 8.4), (x - 3, y + 8.4)], "bone", idx=5, line=2)          # catatan gandum
    c.px([(x - 2, y + 6), (x - 1, y + 6), (x + 1, y + 6), (x - 2, y + 7), (x, y + 7)], "black", 2)
    kepala(c, x, y, ["....bccb..Gg", "...bcddcbGg.", "...jjjjjg...", "..bcdddccb..", ".bcddddccba.", ".bcddcddcba.", ".bcdcsscrba.", ".bcsssssrba.", ".bcsEssErba.", ".bjsessesba.", ".bbpsssrpba.", ".bb.rmsq.ba.", ".bb..qq..ba."], st | {"hat": "giok"},
           m=("cloth_r", 4), p=("peach", 4))
    for s in (-1, 1):
        c.seg((x + s * 5.2, y), (x + s * 5.6, y + 7 + f), "hair", 3 if s < 0 else 2)
    ganti_kulit(c, "k_terang")


def n_shuo(c, f):
    st = dict(robe="bata", trim="black", sash="black", hair="r_api", boot="black")
    c.tube([(18, 13 + f), (6, 27)], 1.5, "black", dim=-1)                          # golok di punggung
    c.tube([(18, 13 + f), (20.6, 9 + f)], .9, "gold")
    c.tube([(9, 4 + f), (5, 5 + f), (4, 11 + f)], [2, 2, .6], "r_api", top=4)
    x, y = mc.npc_base(c, f, st, belly=.8)
    c.px([(x - 1, y + 1), (x, y + 1), (x + 1, y + 1), (x, y + 2), (x - 1, y + 2), (x, y + 3)], "skin", 4)
    c.poly([(x + 3, y), (x + 7.6, y + 1), (x + 8, y + 6), (x + 4, y + 5)], "black", idx=3)              # pelindung bahu
    c.seg((x + 4, y + 2), (x + 8, y + 3), "gold", 4)
    mc.arm(c, (x + 5.4, y + 3), (x + 5.4, y + 7), st)
    mc.arm(c, (x - 5.2, y + 2), (x - 7.4, y + 3), st)
    c.tube([(x - 8.6, y + 5), (x - 9.6, y - 4)], .7, "wood", line=1)                  # sendok sayur diangkat
    c.ell(x - 9.4, y - 5.6 - f * .4, 2, 1.7, "metal", top=5)
    c.tube([(x - 3.6, y + 1), (x, y + 2.4), (x + 3.6, y + 1)], 1.2, "cloth_r", top=4, line=1)
    kepala(c, x, y, ["..b..cb..d..", "..cb.cdbcd..", ".bcddcddcdb.", ".cdddddccdcb", ".bcddcddccb.", ".bdcdscdcrb.", ".bcsbssbbrb.", ".rsEsssErrb.", ".qsesssesq..", "..rsssrssq..", "..rsWWWsrq..", "..qrsmsrq...", "...qrrrq...."], st)
    ganti_kulit(c, "k_sawo")


def n_zhaoheng(c, f):
    st = dict(robe="kaisar", trim="cloth_r", sash="cloth_r", hair="white", boot="black")
    c.poly([(3, 12), (21, 12), (22, 31), (2, 31)], "redwood", top=4)                    # kursi yang dibawa ke mana-mana
    for k in (3, 20):
        c.tube([(k + .5, 10), (k + .5, 30)], 1.1, "gold")
        c.ell(k + .5, 9.4, 1.5, 1.5, "gold", top=5)
    y, x = 16 + f, 12
    c.tube([(x - 5, 26.6), (x + 5, 26.6)], 3, "kaisar", top=4)                        # duduk
    c.poly([(x - 5, y + 1), (x + 5, y + 1), (x + 6, 26), (x - 6, 26)], "kaisar", top=4)
    c.seg((x - 7, 29), (x + 7, 29), "cloth_r", 4)
    c.ell(x - 3, 30, 1.8, 1.2, "black", top=4)
    c.ell(x + 3, 30, 1.8, 1.2, "black", top=4)
    c.poly([(x - 6.6, y + 1), (x + 6.6, y + 1), (x + 7, y + 4.4), (x, y + 6), (x - 7, y + 4.4)], "bone", top=5)     # selimut bulu
    c.px([(x - 5, y + 3), (x + 5, y + 2), (x + 3, y + 4)], "black", 2)
    c.tube([(x - 6, y + 5), (x - 2, y + 9)], 1.8, "kaisar")
    c.tube([(x + 6, y + 5), (x + 2, y + 9)], 1.8, "kaisar")
    c.ell(x, y + 9.4, 1.8, 1.2, "skin")
    kepala(c, x, y + 1, ["KKKKKKKKKKKK", "gGgggggggggg", "X..kKKKk..X.", "j..gGGGg..j.", "X.csssrrc.X.", "j.csssrrc.j.", "..csssssrc..", "..cEEsEEqc..", "..csssssrc..", "..cddccddb..", "..cddmddcb..", "...ddddcb...", "...cdddb....", "....cdb.....", "....cd......"],
           st, X=("cloth_r", 4), j=("scale_n", 4), E=("skin", 1))
    if f:
        c.ell(x + 5, y - 3, 1.3, 1.3, "ice", top=5)                                  # gelembung tidur
    ganti_kulit(c, "k_tua")


def n_kun(c, f):
    st = dict(robe="black", trim="gold", sash="gold", hair="black", boot="black")
    c.poly([(5, 14 + f), (19, 14 + f), (21.6, 29), (2.4, 29)], "cloth_r", top=4)
    x, y = mc.npc_base(c, f, st)
    c.poly([(x - 3.4, y + 1.4), (x + 3.4, y + 1.4), (x + 3, y + 6), (x - 3, y + 6)], "gold", idx=3, line=1)
    c.px([(x - 3, y + 2), (x - 1, y + 2), (x + 1, y + 2), (x - 2, y + 4), (x, y + 4), (x + 2, y + 4)], "gold", 5)
    for s in (-1, 1):
        c.poly([(x + s * 3, y), (x + s * 8, y + .4), (x + s * 8.4, y + 4), (x + s * 4, y + 4)], "gold", idx=4 if s < 0 else 3)
        c.seg((x + s * 4, y + 2.4), (x + s * 8, y + 2.4), "gold", 1)
        c.px([(x + s * 8, y - 1), (x + s * 9, y - 2)], "gold", 5)
        mc.arm(c, (x + s * 5.6, y + 4), (x + s * 2, y + 8), st, wide=2)
    c.tube([(x, y + 7), (x, 29)], 1, "metal", top=5)                                 # pedang ditumpukan di depan
    c.tube([(x - 2.4, y + 9.4), (x + 2.4, y + 9.4)], .8, "gold")
    c.tube([(x, y + 6), (x, y + 9)], .9, "cloth_r")
    kepala(c, x, y, ["....gGg.....", "...gGGGg....", ".gggGXGggg..", "...gGGGg....", "...bcccb....", "..bcddccb...", ".bcdcdcccb..", ".bcssssrcb..", ".bcbbsbbrb..", ".bsEssErrb..", "..sesssesb..", "..rbbmbbq...", "...rsbsq....", "....qbq....."], st | {"rib": "cloth_r"})


def n_fugui(c, f):
    st = dict(robe="kaisar", trim="fur_boar", sash="nether", hair="hair", boot="black")
    x, y = mc.npc_base(c, f, st, belly=2.6)
    for s in (-1, 1):
        c.tube([(x + s * 6, y + 1), (x + s * 2, y + 5), (x + s * .8, y + 12)], [2, 1.8, 1.4], "fur_boar", top=5)
    lengan2(c, x, y, st, (-5, 7), (5, 7), lebar=6.4, wide=2.6)
    c.poly([(x - 6, y + 6), (x + 6, y + 6), (x + 6, y + 11), (x - 6, y + 11)], "wood", idx=3, line=2)               # sempoa
    c.poly([(x - 5, y + 7), (x + 5, y + 7), (x + 5, y + 10), (x - 5, y + 10)], "bone", idx=2, line=0)
    for k in range(5):
        c.px([(x - 4 + k * 2, y + 7 + (k + f) % 2)], "gold", 5)
        c.px([(x - 4 + k * 2, y + 9)], "cloth_r", 4)
    kepala(c, x, y, ["....kKKKk....", "...kKjjKKk...", "...kKjGKKk...", "..kKKGGGKKk..", ".gGGGGGGGGgg.", ".rsssssssrrq.", ".rgGgssgGgrq.", ".rGEGGGGEGrq.", ".qgGgssgGgrq.", ".rsssrrssssq.", ".rsbbbbbbsrq.", "..bsssmmsrb..", "...qrsssrq..."], st | {"hat": "nether"})
    ganti_kulit(c, "k_terang")


def n_wuming(c, f):
    st = dict(robe="nether", trim="guntur", sash="guntur", hair="nether", boot="black", eye=("guntur", 3))
    m = (np.hypot(c.X - 12, c.Y - 12) < 11.4) & (np.hypot(c.X - 14.6, c.Y - 9.6) > 10.4)
    c.paint(m, "guntur", 5, line=0)
    c.poly([(7, 7 + f), (17, 7 + f), (19, 27 - f), (15, 25), (12, 28 - f), (9, 25), (5, 27 - f)], "nether", top=3)
    x, y = mc.npc_base(c, f, st)
    bersedekap(c, x, y, st)
    kepala(c, x, y, ["............", "....bccb....", "...bcddcb...", "..bcddddcb..", ".bcdddddccb.", ".bcddcWWccb.", ".bcdcsWWWcb.", ".bcsssWWWcb.", ".bcsEsWkkcb.", ".bbsesWWWbb.", ".bb.ssWWb.b.", ".bb.rsmW..b.", ".bb..qq...b."], st | {"hat": "nether"})
    for s in (-1, 1):
        c.seg((x + s * 5, y), (x + s * 5.6, y + 10 + f), "nether", 4 if s < 0 else 3)
    ganti_kulit(c, "k_pucat")
    c.px([(3, 22 - f * 3), (21, 18 + f * 2)], "guntur", 5, glow=True)


def n_yanzhuo(c, f):
    st = dict(robe="tungku", trim="gold", sash="gold", hair="matahari", boot="black")
    for k in range(9):
        t = -math.pi + k * math.pi / 8
        c.tube([(12 + 8 * math.cos(t), 10 + f + 8 * math.sin(t)), (12 + 11.6 * math.cos(t), 10 + f + 10 * math.sin(t))], [1.2, .5], "gold", line=0, top=5)
    c.ell(12, 10 + f, 9, 8.6, "gold", top=4)
    x, y = mc.npc_base(c, f, st, belly=1.8)
    for s in (-1, 1):
        for k in range(3):
            c.tube([(x + s * (4 + k * 1.4), y + .6 + k), (x + s * (7.6 + k * 1.2), y + 4 + k * 2)], [1.7, .7], "black" if k % 2 else "gold", top=5, line=1)
    lengan2(c, x, y + 1, st, (-7, 8), (7, 8), lebar=6)
    c.stamp(x - 8, y - 13, ["...d...d...d....", "..cd.dcdcd.dc...", ".dccdcdddcdccd..", "..cdddddddddc.d.", "dccddccccddccd..", ".cdcssssssrcdc..", "dccrbbssbbrccd..", ".cdrsEssEsrcdcd.", "dccqsessesqccd..", ".cddcccccccddc..", "dccdddcmcdddccd.", ".dcddcdmddcddc..", "..dcdddcddddcd..", "...cdcddcdcd....", "....dcddcd......", ".....cddc.......", "......dc........"], mc.human_key(st))
    ganti_kulit(c, "k_sawo")


def n_lingxiao(c, f):
    st = dict(robe="langit_p", trim="gold", sash="gold", hair="langit_p", boot="langit_p", eye=("gold", 2))
    d = np.hypot(c.X - 12, c.Y - 8 - f)
    c.paint((d < 8.6) & (d > 7.5), "gold", 5, line=0, glow=True)
    x, y = mc.npc_base(c, f, st)
    c.r[(c.Y > 28) & (c.r == NAMES.index("langit_p")) & (c.i < 2)] = -1
    c.seg((x - .5, y + 1), (x - .5, 26), "gold", 4)
    bersedekap(c, x, y, st)
    c.poly([(x - 1.4, y + 4), (x + 1.4, y + 4), (x + 1.4, y + 9), (x - 1.4, y + 9)], "bone", idx=5, line=2)          # gulungan tata cara
    c.seg((x - 1, y + 4), (x + 1, y + 4), "gold", 4)
    c.seg((x - 1, y + 8), (x + 1, y + 8), "gold", 4)
    kepala(c, x, y, ["...gGGGGg...", "...cdxdcb...", "...cddddb...", "...gGGGGg...", "...cdddcb...", "..cddddccb..", "..cdcccdcb..", "..cdsGsscb..", "..csssssrb..", "..csEssErb..", "..csesserb..", "..cbssrrbb..", "..cb.rrq.b..", "..cb.....b.."], st, x=("qi", 3))
    for s in (-1, 1):
        c.seg((x + s * 4.6, y), (x + s * 4.8, y + 7), "langit_p", 4 if s < 0 else 2)
    ganti_kulit(c, "k_terang")
    c.px([(3, 26 - f * 4), (20, 21 - f * 3), (21, 10)], "gold", 5, glow=True)


def n_yuncang(c, f):
    st = dict(robe="blue", trim="langit_p", sash="langit_p", hair="snow", eye=("gold", 5))
    c.poly([(6, 8 + f), (18, 8 + f), (20, 25), (4, 25)], "snow", top=4)
    x, y = mc.npc_base(c, f, st)
    lengan2(c, x, y, st, (-6.4, 6.6), (6.4, 6.6), wide=2.6)
    for a, b in ((-3, 11), (2, 13), (-1, 9), (4, 10)):
        c.px([(x + a, y + b)], "white", 5)
    kepala(c, x, y, ["...bccccb.zz", "..bcddddXXz.", "..cXXXXXdcb.", ".XXcdddddcb.", ".bcddddddcb.", ".bcdcsscdcb.", ".bcsssssgcb.", ".bddssddrcb.", ".bcEsssErcb.", ".bcesssegcb.", ".bcdddddccb.", ".bcddmddccb.", ".bc.dddc.cb.", ".b..cddb..b.", ".....dc....."], st, X=("wood", 3), z=("black", 2), g=("gold", 3), E=("blue", 1), e=("gold", 4))
    ganti_kulit(c, "k_langit")
    c.r[c.Y > 26] = -1                                                       # tubuhnya larut jadi awan
    for a, b, q in ((-6, 26, 3), (-1.6, 27.4, 3.4), (3.6, 26.6, 3.2), (7.4, 28, 2.4), (-8.6, 28.4, 2.2), (1, 29.4, 2.8)):
        c.ell(x + a + f * .6, b, q, q * .7, "snow", top=5, line=0)


def n_jianwuchen(c, f):
    st = dict(robe="blue", trim="white", sash="white", hair="r_biru", boot="black")
    for a, b, d, e in ((6, 22, 2, 7), (10, 18, 7, 2), (14, 18, 17, 2), (18, 22, 22, 7)):
        c.tube([(a, b + f), (d, e + f)], 1, "metal", top=5)
        c.tube([(d - 1.4, e + 2.6 + f), (d + 1.4, e + 2.6 + f)], .6, "gold", line=0)
        c.tube([(d, e + 2 + f), (d, e - .6 + f)], .8, "blue", line=1)
    c.poly([(7.4, 8 + f), (16.6, 8 + f), (17.6, 24), (6.4, 24)], "r_biru", top=3)
    x, y = mc.npc_base(c, f, st)
    mc.arm(c, (x - 4.6, y + 2), (x - 5.4, y + 7), st)                              # satu tangan di belakang
    mc.arm(c, (x + 4.6, y + 2), (x + 2.4, y + 5), st)
    c.seg((x + 1, y + 3), (x + 1, y + .4), "skin", 4)                                  # dua jari pedang
    c.seg((x + 2, y + 3), (x + 2, y + .4), "skin", 3)
    kepala(c, x, y, ["....bccb....", "..gWWWWWWWW.", "...bcddcb...", "..bcdddccb..", ".bjddddccjb.", ".bjdcsscdjb.", ".bcdsXsscrb.", ".bcsssssrrb.", ".bcsEssErrb.", ".bb.essesbb.", ".bb.sssrrbb.", ".bb.rsmsqbb.", ".bb..qrq.bb."], st | {"hat": "r_perak", "rib": "blue"})
    ganti_kulit(c, "k_terang")


def n_huomei(c, f):
    st = dict(robe="tungku", trim="brown", sash="brown", hair="r_api", boot="brown", eye=("fire", 1))
    x, y = mc.npc_base(c, f, st)
    c.poly([(x - 3.6, y + 2), (x + 3.6, y + 2), (x + 5.4, 26), (x - 5.4, 26)], "brown", top=4, line=1)
    c.px([(x - 2, y + 9), (x + 3, y + 11), (x + 1, y + 5)], "gold", 4)
    mc.arm(c, (x - 4.6, y + 2), (x - 6.4, y + 6), st)
    mc.arm(c, (x + 4.6, y + 2), (x + 6.8, y + 2), st)
    c.ell(x + 9, y - 1, 2.2, 2.4, "ice", top=5)                                       # botol yang sudah mulai berasap
    c.ell(x + 9, y - .4, 1.6, 1.5, "lava", line=0, top=5)
    c.px([(x + 9, y - 4), (x + 8, y - 4)], "wood", 3)
    c.px([(x + 8 + f, y - 6), (x + 10 - f, y - 8), (x + 9, y - 9 - f)], "smoke", 4, glow=True)
    kepala(c, x, y, ["..k..k..k..k", "..cb.cb.cb.b", ".kbcdcddcdck", "..cddcddcdb.", ".jggGjjggGj.", ".bgxxgbgxxg.", ".bcggdccggb.", ".bcbbsssrrb.", ".bsEsssErrb.", ".bXesssesb..", "..rsssrsXq..", "..qrsWWrq...", "...qrrrq...."], st | {"hat": "black"}, j=("brown", 3), x=("qi", 4), X=("black", 3))
    ganti_kulit(c, "k_sawo")


def n_tieshan(c, f):
    st = dict(robe="grey", trim="metal", sash="metal", hair="r_abu", boot="black")
    c.tube([(20.4, 9), (20.4, 31)], 1, "wood")                                        # palu besar bertumpu di tanah
    c.poly([(16.6, 24), (24, 24), (24, 30.6), (16.6, 30.6)], "metal", idx=2)
    c.poly([(17, 24), (23, 24), (23, 26), (17, 26)], "metal", idx=4, line=0)
    c.seg((17, 29), (23, 29), "metal", 1)
    c.px([(20, 24), (20, 25)], "wood", 3)
    x, y = mc.npc_base(c, f, st, belly=2)
    for s in (-1, 1):
        c.ell(x + s * 6.6, y + 2.2, 3, 2.6, "metal", top=5)
    mc.arm(c, (x - 6.4, y + 4), (x - 6.6, y + 8), st, wide=2.6)
    mc.arm(c, (x + 6.4, y + 4), (x + 7.4, y + 5), st, wide=2.6)
    kepala(c, x, y, ["...rssssr...", "..rtssssrq..", "..rssssssrq.", ".rssssssrrq.", ".rsbbssbbrq.", ".rsEsssEsrq.", ".qsessserrq.", ".rcccrrcccq.", ".bcddccdccb.", ".bcddmmdccb.", "..bcdddccb..", "...bcddcb..."], st)
    c.tube([(x, y), (x, y + 6)], [1.8, 1.2], "r_abu", top=4)
    c.seg((x - 1.4, y + 3), (x + 1, y + 3), "metal", 5)
    ganti_kulit(c, "k_gelap")


def n_manqiu(c, f):
    st = dict(robe="bulu", trim="bone", sash="cloth_r", hair="r_coklat", boot="bulu", eye=("scale_g", 2))
    c.poly([(6, 9 + f), (18, 9 + f), (21, 27), (3, 27)], "fur_wolf", top=4)
    c.tube([(20, 8 + f), (20.6, 31)], .9, "wood")                                       # tombak tulang
    c.tube([(20, 8 + f), (20, 2 + f)], [1.7, .5], "bone", top=5)
    x, y = mc.npc_base(c, f, st)
    for s in (-1, 1):
        c.poly([(x + s * 2.6, y), (x + s * 7.6, y + 1.4), (x + s * 8, y + 6), (x + s * 5.6, y + 4.6), (x + s * 4, y + 6)], "fur_wolf", idx=4 if s < 0 else 3)
    mc.arm(c, (x - 5, y + 4), (x - 5.4, y + 8), st)
    mc.arm(c, (x + 5, y + 4), (x + 6.8, y + 5), st)
    c.px([(x - 3, y + 2), (x - 1, y + 3), (x + 1, y + 3), (x + 3, y + 2)], "bone", 5)
    c.stamp(x - 7, y - 14, [".j..........j.", ".Kj........jK.", ".KKKKKKKKKKKk.", ".KKKjKKKKjKKk.", ".KgWKKKKKgWKk.", ".KKKKkkkkKKKk.", ".WkWkWkkWkWkW.", ".kcWccdcccWck.", ".kbcssssssrbk.", ".kbsEsssErrbk.", ".kbXXsssXXrbk.", ".kccqsssrqcck.", "..bc.rmmq.cb..", "..cb..qq..bc.."],
            mc.human_key(st | {"hat": "fur_wolf"}) | {"W": ("bone", 5), "X": ("dedalu", 4)})
    ganti_kulit(c, "k_gelap")


def n_miaoyin(c, f):
    st = dict(robe="giok", trim="white", sash="white", hair="white", boot="grey")
    c.poly([(6, 8 + f), (18, 8 + f), (20, 25), (4, 25)], "white", top=4)
    x, y = mc.npc_base(c, f, st)
    lengan2(c, x, y, st, (-1.6, 5.6), (1.6, 5.6), wide=2.6, hand=False)
    c.poly([(x - 1.4, y + 1.6), (x + 1.4, y + 1.6), (x + 1.4, y + 5), (x - 1.4, y + 5)], "skin", idx=4, line=2)          # telapak bertemu
    c.seg((x, y + 2), (x, y + 4), "skin", 2)
    for q in ((-3, 6), (-3, 8), (-2, 10), (0, 11), (2, 10), (2, 8), (2, 6)):
        c.px([(x + q[0], y + q[1])], "wood", 4)
    kepala(c, x, y, ["...X..X..X..", "...XXXXXXX..", "....XGGX....", "...bcddcb...", "..bcdddccb..", ".bcddddddcb.", ".bcdssssdcb.", ".bcssmsssrb.", ".bcsssssrrb.", ".bcEEsEErcb.", ".bcsssssrcb.", ".bcqrsmrqcb.", ".bcd.rrq.cb.", ".bcd.....cb."], st | {"rib": "peach"}, m=("cloth_r", 3), E=("skin", 1))
    ganti_kulit(c, "k_terang")


def n_leiyin(c, f):
    st = dict(robe="guntur", trim="gold", sash="gold", hair="white", boot="lumpur")
    c.ell(12, 13, 11.6, 10.6, "redwood", top=4)
    c.ell(12, 13, 9.6, 8.6, "bone", top=5, dim=1)
    for k in range(10):
        t = k * math.tau / 10
        c.px([(12 + 10.4 * math.cos(t), 13 + 9.6 * math.sin(t))], "gold", 5)
    x, y = mc.npc_base(c, f, st, belly=3)
    c.poly([(x - 1, y + 1), (x + 5, y + 1), (x + 6, y + 8), (x + 1, y + 8)], "skin", idx=4, line=1)
    c.ell(x + 2, y + 8, 3.4, 2.6, "skin", line=1, top=5)
    c.seg((x - 5, y + 1), (x + 4, y + 12), "gold", 5)
    mc.arm(c, (x - 6.4, y + 2), (x - 8, y + 5 - f * 2), st)
    c.tube([(x + 6.4, y + 2.4), (x + 8, y + 5 + f * 2)], [2, 1.7], "skin", top=4)
    for s, q in ((-1, -2 * f), (1, 2 * f)):                                           # dua tabuh
        c.tube([(x + s * 9, y + 6 + q), (x + s * 10.4, y - 1 + q)], .8, "gold", line=2)
        c.ell(x + s * 10.4, y - 2 + q, 1.5, 1.5, "cloth_r", top=5)
    kepala(c, x, y, ["....rsssr....", "..rssssssrq..", "..rspspspsrq.", ".rsspspspsrq.", ".rsssssssrrq.", ".cddcsscddcb.", ".dEEssssEEbd.", ".dsssssssrqd.", ".csssrrsssqc.", "..rsWWWWWsr..", "..qrsmmmrrq..", "...qrrrrrq..."], st)
    ganti_kulit(c, "k_sawo")


def n_xinglan(c, f):
    st = dict(robe="bintang", trim="metal", sash="metal", hair="r_biru", boot="black", eye=("bintang", 3))
    c.poly([(6, 6 + f), (18, 6 + f), (20.6, 22 + f), (16, 25), (8, 25), (3.4, 22 + f)], "r_biru", top=3)
    x, y = mc.npc_base(c, f, st)
    for q in ((-3, 10), (2, 12), (-1, 13), (4, 9), (-4, 12)):
        c.px([(x + q[0], y + q[1])], "white", 5)
    lengan2(c, x, y, st, (-5.4, 7), (5.6, 3.4), wide=2.5)
    c.tube([(x + 5, y + 4), (x + 10.4, y - 3)], [1.1, 1.8], "gold", top=5)                  # teropong
    c.px([(x + 10, y - 5), (x + 11, y - 4)], "qi", 5)
    kepala(c, x, y, ["...b..cb.b..", "..bcb.cdbc..", ".bcddcddcdb.", "bcddddddcccb", ".cdGdddcdcb.", "bcGGGddcccb.", ".bdGdcdcdcb.", "bcdcscsccrb.", ".bcEsssErbcb", "bcbesssebbc.", ".bbXXsrXXbb.", ".cb.rmrq.bc.", "bc...qq...cb"], st, X=("guntur", 3))
    ganti_kulit(c, "k_terang")


def n_hanyuxi(c, f):
    st = dict(robe="ice", trim="white", sash="blue", hair="r_salju", boot="blue", eye=("ice", 1))
    c.tube([(15, 3 + f), (19.4, 4 + f), (20, 11 + f), (19, 17 + f * 2)], [1.8, 2.2, 1.6, .6], "r_salju", top=5)
    x, y = mc.npc_base(c, f, st)
    for s in (-1, 1):                                                        # kerah bulu
        for dx, dy in ((9.6, -2.6), (10.4, .6), (10, 3.6), (7.6, -4.4)):
            c.tube([(x + s * 2.4, y + 2.6), (x + s * dx, y + dy)], [1.7, .5], "langit_p", top=5, line=1)
    bersedekap(c, x, y + 1, st)
    kepala(c, x, y, ["X..bccb.....", ".XbcddcbX...", "XXgcdddccb..", "..bcdddccb..", ".bcddddccba.", ".bcddccdcba.", ".bcdssscdba.", ".bcsssssdcb.", ".bsEssErdcb.", "..sesserdcb.", "..qsssrqcb..", "...rmrq.cb..", "....qq..cb.."], st | {"rib": "ice"}, g=("blue", 3), E=("r_biru", 0), m=("cloth_r", 3))
    ganti_kulit(c, "k_terang")
    c.px([(3, 24 - f * 3), (21, 26 - f * 2)], "ice", 5, glow=True)


def n_shalang(c, f):
    st = dict(robe="brown", trim="sand", sash="cloth_r", hair="black", boot="brown", eye=("gold", 3))
    c.poly([(5, 12 + f), (19, 12 + f), (21, 26 + f), (17, 28), (4, 27 - f)], "sand", top=3)
    x, y = mc.npc_base(c, f, st, belly=.6)
    c.seg((x - 4, y + 1), (x + 4, y + 8), "black", 2)
    c.seg((x - 4, y + 2), (x + 3, y + 8), "gold", 3)
    mc.arm(c, (x - 5, y + 2), (x - 5.6, y + 7), st)
    mc.arm(c, (x + 5, y + 2), (x + 7, y + 4), st)
    c.tube([(x + 8, y + 5.6), (x + 10.4, y), (x + 10, y - 6), (x + 7.6, y - 10)], [1, 1.5, 1.4, .5], "metal", top=5)          # golok lengkung
    c.tube([(x + 6.4, y + 4.4), (x + 9.6, y + 5.8)], .7, "gold", line=0)
    kepala(c, x, y + 1, ["...bcccb....", "..bcddccb...", ".bcdddcccb..", ".cddccdccb..", ".XxXxWWxXxX.", ".cXxsssxXcb.", ".cdbbsaaacb.", ".cdEssaaacb.", ".cdessrasdb.", ".cdqpqpqqcb.", ".ccpqmmGpcb.", ".cddpqpqdcb.", ".bcddddddcb.", "..bcddddcb.."],
           st | {"rib": "cloth_r"}, b=("sand", 1), c=("sand", 2), d=("sand", 3), a=("black", 1))
    ganti_kulit(c, "k_gelap")


def n_liusan(c, f):
    st = dict(robe="dedalu", trim="bone", sash="lumpur", hair="hair", boot="black")
    x, y = mc.npc_base(c, f, st, belly=-.6)
    mc.arm(c, (x - 4.2, y + 2), (x - 6.4, y + 4), st)
    mc.arm(c, (x + 4.2, y + 2), (x + 5.4, y + 1.4), st)
    c.poly([(x + 5, y - 1), (x + 10, y - 1), (x + 10.4 + f * .5, y + 12), (x + 5.4 + f * .5, y + 12)], "bone", idx=4)       # daftar tarif
    c.tube([(x + 4.6, y - 1), (x + 10.4, y - 1)], .9, "wood")
    for k in range(4):
        c.seg((x + 6, y + 2 + k * 2.4), (x + 8 - k % 2, y + 2 + k * 2.4), "black", 2)
        c.px([(x + 9, y + 2 + k * 2.4)], "cloth_r", 3)
    c.ell(x - 7.6, y + 5.6, 2.2, 2, "bone")                                            # mangkuk tol
    c.px([(x - 8, y + 4), (x - 7, y + 4)], "gold", 5)
    kepala(c, x, y, ["...kKKKk.jj.", "...KjjKk...j", "...KjjKk...j", "...KGGKk....", "...KGGKk....", "..kKjjKKk...", "..WWWWWWW...", ".sbssssrbq..", ".rssssssrq..", "..sEssErr...", "..rsssprq...", "..bbbrbbb...", "...rWWsq....", "....rsq....."], st | {"hat": "dedalu"}, W=("bone", 4), p=("peach", 4))
    ganti_kulit(c, "k_terang")


def n_fengbaobao(c, f):
    st = dict(robe="layang", trim="gold", sash="gold", hair="hair", boot="black")
    c.poly([(12, 25), (4, 20), (1, 22), (2, 15), (0, 9), (7, 13), (12, 9), (17, 13), (24, 9), (22, 15), (23, 22), (20, 20)], "layang", idx=4)          # layangan di punggung
    c.seg((1, 10), (8, 15), "gold", 4)
    c.seg((22, 10), (16, 15), "gold", 4)
    c.px([(4, 15), (19, 15)], "gold", 5)
    x, y = mc.npc_base(c, f, st)
    mc.arm(c, (x - 4.6, y + 2), (x - 5, y + 7), st)
    mc.arm(c, (x + 4.6, y + 2), (x + 6, y + 6), st)
    c.tube([(x + 7.4, y + 6), (x + 7.4, y + 11)], 2, "gandum", top=5)                      # gulungan benang
    c.px([(x + 6, y + 8), (x + 7, y + 9), (x + 8, y + 8)], "layang", 3)
    kepala(c, x, y, ["..X.....X...", "..XX...XX...", "...XX.XX....", "...gGXGg....", "...bcddcb...", "..bcddddcb..", ".bcddddccba.", ".bdsscssrdb.", ".rsbbssbbrq.", ".rsEsssErrq.", ".qXesssesXq.", "..rssrssrq..", "..qrWWWrq...", "...qrrrq...."], st | {"rib": "layang"}, W=("bibir", 1))


def n_hebairong(c, f):
    st = dict(robe="white", trim="black", sash="black", hair="white", boot="black")
    x, y = mc.npc_base(c, f, st)
    for s in (-1, 1):
        c.seg((x + s * 4, 26), (x + s * 6, 28), "black", 2)
    lengan2(c, x, y, st, (-2, 6), (2, 6), wide=2.2)
    c.tube([(20.6, 31), (20.6, 26)], .6, "black", line=0)                                # bangau nomor empat
    c.ell(20.4, 24, 2.6, 3, "white", top=5)
    c.px([(22, 26), (22, 25), (21, 26)], "black", 2)
    c.tube([(20, 22), (21.4, 18), (20, 14 + f)], .9, "white", top=5)
    c.tube([(21, 19), (20.6, 16 + f)], .8, "black", line=0)
    c.ell(20, 13 + f, 1.5, 1.3, "white", top=5)
    c.px([(20, 11 + f), (19, 11 + f)], "cloth_r", 4)
    c.seg((21.6, 13 + f), (23.4, 14 + f), "sand", 3)
    c.px([(20, 13 + f)], "black", 0)
    kepala(c, x, y, ["....XXX.....", "...rXXXr....", "..rsssssrq..", ".cssssssrrc.", "ccsddsddrrcc", ".csssssssrc.", ".csEsssErrc.", "..sesssesq..", "..rsssrsrq..", "..dddcddcb..", "...rsmsrq...", "....cddb...."], st | {"rib": "cloth_r"})
    c.poly([(x - 1.6, y), (x + 1.6, y), (x + .6, y + 6), (x - .6, y + 6)], "white", idx=4)
    c.px([(x + 5, y - 9 + f)], "ice", 5)
    ganti_kulit(c, "k_tua")


def n_ou(c, f):
    st = dict(robe="lumpur", trim="dedalu", sash="dedalu", hair="bone")
    x, y = mc.npc_base(c, f + 5, st, belly=.4)
    for s in (-1, 1):                                                        # telanjang kaki
        c.ell(x + s * 2.8, 30, 2.1, 1.3, "skin", top=4)
        c.px([(x + s * 2.8, 30), (x + s * 2.8 + 1, 30)], "lumpur", 2)
    mc.arm(c, (x - 4.6, y + 2), (x - 5.4, y + 6), st)
    mc.arm(c, (x + 4.6, y + 2), (x + 6, y + 5), st)
    c.poly([(x + 4.6, 25), (x + 11.4, 25), (x + 10.6, 31), (x + 5.4, 31)], "bata", idx=None)       # gentong lumpur
    c.seg((x + 5, 25), (x + 11, 25), "lumpur", 1)
    c.px([(x + 7, 24), (x + 8, 24), (x + 9, 23)], "lumpur", 2)
    kepala(c, x, y, ["..bccccccb..", ".bcdddddccb.", ".bcssssssrb.", ".csssssssrb.", ".cEEsssEEqb.", ".bspssrspqb.", "..rXsssrrq..", "..qrsmmrq...", "...qrrrq...."], st, E=("skin", 1), p=("bibir", 4), X=("lumpur", 2))
    c.poly([(x - 10, y - 6), (x - 7, y - 9.6), (x - 1, y - 12), (x + 5, y - 11), (x + 10, y - 7), (x + 10.6, y - 5), (x + 5, y - 6.4), (x, y - 5.4), (x - 5, y - 6.4)], "giok", idx=3)
    for q in (-7, -2, 3, 8):
        c.seg((x, y - 11), (x + q, y - 6.4), "giok", 1)
    c.seg((x - 7, y - 9), (x - 1, y - 11.4), "giok", 5)
    c.px([(x + 6, y - 9 + f)], "ice", 5)
    ganti_kulit(c, "k_sawo")


def n_luheizi(c, f):
    st = dict(robe="alang", trim="black", sash="black", hair="black", boot="black", eye=("gold", 4))
    c.poly([(5, 15 + f), (19, 15 + f), (20, 28), (4, 28)], "alang", idx=1)
    x, y = mc.npc_base(c, f, st)
    bersedekap(c, x, y, st)
    c.tube([(x - 4, y + 1), (x, y + 2.2), (x + 4, y + 1)], 1.7, "alang", top=4)
    kepala(c, x, y, ["..bcccccb...", ".bcqqqqqcba.", ".bqcqqcqrba.", ".bqEqqEqrba.", "..reqqeqrb..", "..rsssrsq...", "..qrsmXXXX..", "...qrbq...Xx", "............"], st, X=("dedalu", 3), x=("bark", 3))
    c.poly([(x - 11, y - 6), (x - 5, y - 9), (x - 1, y - 13), (x + 1, y - 13), (x + 5, y - 9), (x + 11, y - 6), (x + 5, y - 7), (x - 5, y - 7)], "alang", idx=3)
    for q in (-7, -3, 1, 5):
        c.seg((x + q * .1, y - 12), (x + q, y - 7.4), "alang", 1)
    c.seg((x - 10, y - 7), (x + 10, y - 7), "alang", 5)
    ganti_kulit(c, "k_sawo")


def n_shidadan(c, f):
    st = dict(robe="katak", trim="lumpur", sash="lumpur", hair="hair", boot="lumpur")
    x, y = mc.npc_base(c, f + 1, st, belly=3)
    for q in ((-6, 12), (5, 10), (-4, 9), (7, 13)):
        c.px([(x + q[0], y + q[1]), (x + q[0] + 1, y + q[1])], "katak", 5)
    lengan2(c, x, y, st, (-1.6, 7.4), (1.6, 7.4), lebar=6.8, wide=2.3)                    # telunjuk beradu, malu
    kepala(c, x, y, [".....K...K.....", "....KWKKKWK....", "....KKKKKKK....", "...kKjjjjjKk...", "..bcdcdcdcdcb..", ".bcdcdcdcdccba.", ".bcdcdcddcdcba.", ".bdsdssdssdsrb.", ".rEEssssssEErq.", ".sEWssssssEWrq.", ".spssssrssspsq.", "..rmmmmmmmmrq..", "...qrsssssrq..."], st | {"hat": "scale_g"}, W=("gold", 5), p=("peach", 3), m=("skin", 1))
    ganti_kulit(c, "k_sawo")


def lembar(w, h, kol, fn, baris=1):
    """Seperti make_chars.sheet, tetapi mengembalikan gambarnya."""
    im = np.zeros((h * baris, w * kol, 4), np.uint8)
    for d in range(baris):
        for f in range(kol):
            c = C(w, h)
            fn(c, f, d) if baris > 1 else fn(c, f)
            im[d * h:(d + 1) * h, f * w:(f + 1) * w] = c.out()
    return im


# ============================================================ orang lalu-lalang: 24x32, susunan player.png (8 kolom x 3 baris)
# 0-3 jalan, 4 mengangkat alat, 5 memakai alat, 6 duduk/semedi, 7 terluka. Alat menggantikan pedang lewat mc.blade.
D0 = mc.HEAD
def atas(*baris):
    """Ganti baris teratas kepala dasar."""
    return lambda k, n=0: list(baris) + D0[k][len(baris) + n:]


POLOS = {"front": ["............", "....bccb....", "...bcddcb...", "..bcdddccb.."] + D0["front"][4:8] + [".bsssssrrb..", "..sEssErq...", "..sesserq...", "..qsmsrq....", "...qrrq.....", "............"],
         "back": ["............", "....bccb....", "...bcddcb...", "..bcdddccb.."] + D0["back"][4:9] + ["..bccccbb...", "..bbccbb....", "...rrqq.....", "...qrrq.....", "............"],
         "side": ["............", "....bccb....", "...bcddcb...", "..bcdddccb..", "..bcdddccb..", ".bcdddcccb..", ".bcddcccrb..", ".bcddccrrs..", ".bccrqrrss..", "..bbrqrrEs..", "...bqqrress.", "....qqrrm...", ".....qrr....", "............"]}
CEPOL = {"front": ["....bcb.....", "...bcddb....", "...xXXXx....", "...bccccb..."] + D0["front"][4:9] + [".bsEssErrb..", "..sesserq...", "..Xsssr.X...", "...qmrq.....", "............"],
         "back": ["....bcb.....", "...bcddb....", "...xXXXx....", "...bccccb..."] + D0["back"][4:9] + [".bccccccb...", "..bbccbb....", "...rrqq.....", "...qrrq.....", "............"],
         "side": ["..bcb.......", ".bcddb......", ".xXXxb......", "..bbcccb....", "..bcdddccb..", ".bcdddcccb..", ".bcddcccrb..", ".bcddccrrs..", ".bccrqrrss..", "..bbrqrrEs..", "...bqqrress.", "....qXrrm...", ".....qrr....", "............"]}
BOTAK = {"front": ["............", "............", "...rssrr....", "..rsttssrq..", ".rsttssssrq.", ".rstsssssrq.", ".csssssssrc.", ".cddssdddrc.", ".csssssssrc.", ".csEssErrqc.", "..sesserrq..", "..cddcddcc..", "..cdcmcdcb..", "...bcddcb..."],
         "back": ["............", "............", "...rssrr....", "..rsttssrq..", ".rsttssssrq.", ".rsssssssrq.", ".csssssssrc.", ".cdsssssrcc.", ".cddcccddcb.", ".bcdddddccb.", "..bcccccbb..", "...rrrqq....", "...qrrrq....", "............"],
         "side": ["............", "............", "...rssrr....", "..rsttssr...", ".rsttssssr..", ".rssssssssr.", ".ccssssssss.", ".cddcsssdds.", ".cddcsqssss.", "..cccqrsEss.", "...bcqrsesss", "....ccdddc..", ".....cddcd..", "......cdc..."]}
KERUDUNG = {"front": ["............", "............", "...KKKKKk...", "..KjjKKKKk..", ".KjjKKKKKkk.", ".KjKKccKKKk.", ".KKcccccbKk.", ".KKcsscsbKk.", ".KKsssssrKk.", ".KKsEssErKk.", ".kKsesserkk.", "..kXsssrXk..", "..KkqmrqKk..", "...KKkkKk..."],
            "back": ["............", "............", "...KKKKKk...", "..KjjKKKKk..", ".KjjKKKKKkk.", ".KjKKKKKKKk.", ".KjKKKKKKKk.", ".KKKKKKKKkk.", ".KKKKKKKKkk.", ".KKKKKKKKkk.", ".kKKKKKKkk..", "..kKKKKkk...", "...kKKKk....", "....KKk....."],
            "side": ["............", "............", "...KKKKk....", "..KjjKKKk...", ".KjjKKKKKk..", ".KjKKKKKcb..", ".KKKKKKccr..", ".KKKKKkcrs..", ".KKKKkqrss..", ".KKKKkqrEs..", ".kKKKkqress.", "..kKKkXrrm..", "..KKkkqrr...", "...KKk......"]}
SANGGUL = {"front": ["..g.bccb.G..", "..GbcddcbG..", "...gGXGGg...", "..bcddddcb..", ".bcdddddccb.", ".bcddcdcccb.", ".bcdcsscrcb.", ".bcsssssrcb.", ".gcsssssrcG.", ".GbEssErrbg.", ".X.sesserbX.", "...Xsssr.X..", "....qmrq....", "............"],
           "back": ["..G.bccb.g..", "..GbcddcbG..", "...gGXGGg...", "..bcddddcb..", ".bcdddddccb.", ".bcdddcdccb.", ".bcddccdccb.", ".bcddcccccb.", ".gbcddccbbG.", ".GbccccccbG.", ".X.bbccbb.X.", "....rrqq....", "....qrrq....", "............"],
           "side": ["..bccb..G...", ".bcddcb.G...", "..gGXGGg....", "..bcddddb...", ".bcdddddcb..", ".bcddddccb..", ".bcdddccrb..", ".bcddccrrs..", ".bccgqrrss..", "..bbGqrrEs..", "...bXqrress.", "....qXrrm...", ".....qrr....", "............"]}
TOPI = {"front": ["............", "............", "...KKKKk....", "..KjjKKKk...", ".KjjKKKKkk..", ".KjKKKKKkkk.", ".gGGXGGGggg.", ".bcsssssrrb.", ".bsEssErrrb.", ".rsesserrrq.", ".qsssrrrrq..", "..bbbrbbbq..", "..qrsmsrq...", "...qrrrq...."],
        "back": ["............", "............", "...KKKKk....", "..KjjKKKk...", ".KjjKKKKkk..", ".KjKKKKKkkk.", ".gGGGGGGggg.", ".bcdcccccbb.", ".bcccccccbb.", ".rbccccbbrq.", ".qrrrrrrqq..", "..qrrrrqq...", "...rrrqq....", "............"],
        "side": ["............", "............", "...KKKKk....", "..KjjKKKk...", ".KjjKKKKKk..", ".KjKKKKKKk..", ".gGGGGGGGgg.", ".bcccbrrss..", ".bccbrrsbb..", "..bbqqrsEs..", "...bqrrsess.", "....qrrbbb..", "....qqrsm...", ".....qrr...."]}
HELM = {"front": [".....XX.....", ".....Xx.....", "....jKKk....", "...jKKKKk...", "..jKKKKKKk..", ".jKKKKKKKkk.", ".gGGGjGGGgg.", ".KkssssrrkK.", ".Kkbbsbbrkk.", ".KkEssErrkk.", ".Kksesserkk.", ".kKrsssrKkk.", "..kKrmrKkk..", "...kKKKk...."],
        "back": [".....XX.....", ".....Xx.....", "....jKKk....", "...jKKKKk...", "..jKKKKKKk..", ".jKKKKKKKkk.", ".gGGGGGGGgg.", ".KKKKKKKKkk.", ".KjKKKKKkkk.", ".KkkkkkkkkK.", ".KKKKKKKKkk.", ".kKKKKKKkkk.", "..kkkkkkkk..", "............"],
        "side": ["..XX........", ".Xx.X.......", "....jKKk....", "...jKKKKk...", "..jKKKKKKk..", ".jKKKKKKKk..", ".gGGGGGGGgg.", ".KKKKkrrss..", ".KjKKkrsbb..", ".KkkkkqsEs..", ".KKKkqrress.", "..kKKkqrm...", "...kkKkk....", "............"]}
SURGAWI = {"front": ["G....XX....G", "gG..jKKk..Gg", ".Gg.KjGKk.gG", "..gjKGGKkg..", "..jKKjGKKk..", ".jKKKGGKKkk.", ".KKkssssrkk.", ".KksssssrkK.", ".KkssssrrkK.", ".KkEssErrkk.", ".KksesserkK.", ".kKrsssrKkk.", "..kKqmqKkk..", "...kKKKk...."],
           "back": ["G....XX....G", "gG..jKKk..Gg", ".Gg.KjKKk.gG", "..gjKKKKkg..", "..jKKKKKKk..", ".jKKKKKKKkk.", ".KKKKKKKKkk.", ".KjKKKKKkkk.", ".gGGGGGGGgg.", ".KKKKKKKKkk.", ".KjKKKKKKkk.", ".kKKKKKKkkk.", "..kkkkkkkk..", "............"],
           "side": [".G..XX......", ".gG.jKKk....", "..GgKjKKk...", "..gjKKGGKk..", "..jKKKGGKk..", ".jKKKKKKkk..", ".KKKKkrrss..", ".KKKkkrsss..", ".KjKkqrsss..", ".KKKkqrsEs..", ".KKKkqrress.", "..kKKkqrm...", "...kkKkk....", "............"]}
SETENGAH = {"front": ["...bc..cb...", "..bcdbbdcb..", "..xXcddcXx..", "..bcddddcb.."] + D0["front"][4:8] + [".bcssssrrba.", ".bcsEssErba.", ".bbsessesba.", ".bbXsssrXba.", ".bb.qmrq.ba.", ".b........b."],
            "back": ["...bc..cb...", "..bcdbbdcb..", "..xXcddcXx..", "..bcddddcb.."] + D0["back"][4:], "side": ["...bcb......", "..bcddb.....", "..xXXxb.....", "..bcddccb..."] + D0["side"][4:]}
SETENGAH1 = {"front": ["............", "...bccccb...", "..bcdddccb..", ".bcddddccba."] + D0["front"][4:6] + [".bcdcdcdcba.", ".bcdcsdscba.", ".bcssssrrba.", ".bcsEssErba.", ".bXsessesXa.", ".bXqsssrqXa.", ".cc.qmrq.cb.", ".cb......bc."],
             "back": ["............", "...bccccb...", "..bcdddccb..", ".bcddcdccba."] + D0["back"][4:10] + [".bXcbbcbXa..", ".bX.rqq.Xa..", ".cc.qrq.cb..", ".cb......bc."],
             "side": ["............", "...bccccb...", "..bcdddccb..", ".bcddddccb.."] + D0["side"][4:10] + [".aXcbqrress.", ".cXb.qrrm...", ".cc...qrr...", ".cb........."]}
KEPANG = {"front": ["............", "...bccccb...", "..bcddccdb.."] + D0["front"][3:4] + D0["front"][4:8] + [".bcssssrrb..", "..sEssErq...", "..sesserqcb.", "..Xsssr.Xcb.", "...qmrq..xb.", ".........cb."],
          "back": ["............", "...bccccb...", "..bcddccdb..", "...bcddcb..."] + D0["back"][4:9] + ["..bccccbb...", "...bcddb....", "....xXb.....", "....bcb.....", "....bdb....."],
          "side": ["............", "...bccccb...", "..bcdddccb..", "..bcddccb..."] + D0["side"][4:8] + [".bccrqrrss..", ".bbbrqrrEs..", ".cbbqqrress.", ".xX.qXrrm...", ".cb..qrr....", ".b.........."]}
PENDEK = {"front": ["............", "............", "...bcbcb....", "..bcdcddcb.."] + D0["front"][4:6] + [".bcdcsdccb..", ".bcssssrrb..", ".bsssssrrq..", "..sEssErq...", "..sesserq...", "..qsmsrq....", "...qrrq.....", "............"],
          "back": ["............", "............", "...bcbcb....", "..bcdcddcb.."] + D0["back"][4:8] + [".bcccccbb...", "..bbccbb....", "..rrrrqq....", "...rrqq.....", "...qrrq.....", "............"],
          "side": ["............", "............", "...bcbcb....", "..bcdcddcb..", ".bcdddccb...", ".bcddcccrb..", ".bcdccrrs...", ".bccrrrrss..", ".bbbrqrrss..", "...rqqrrEs..", "....qqrress.", "....qqrrm...", ".....qrr....", "............"]}
KAKEK = {k: [b.replace("m", "d") for b in v] for k, v in D0.items()}


def tongkat(ramp, r=.8, ujung=None, pj=1.0):
    """Alat panjang pengganti pedang di bingkai 4 dan 5."""
    def f(c, a, b, st):
        dx, dy = b[0] - a[0], b[1] - a[1]
        p, q = (a[0] - dx * .45, a[1] - dy * .45), (a[0] + dx * pj, a[1] + dy * pj)
        c.tube([p, q], r, ramp, line=1)
        if ujung:
            ujung(c, q, dx, dy)
    return f


def u_sapu(c, q, dx, dy):
    n = math.hypot(dx, dy)
    c.tube([(q[0] - dx / n * 1.5, q[1] - dy / n * 1.5), (q[0] + dx / n * 1.6, q[1] + dy / n * 1.6)], [1.3, 2.6], "sand", top=5)


def u_cangkul(c, q, dx, dy):
    n = math.hypot(dx, dy)
    c.tube([(q[0], q[1]), (q[0] - dy / n * 4, q[1] + dx / n * 4)], [1, 1.6], "metal", top=5)


def u_tombak(c, q, dx, dy):
    n = math.hypot(dx, dy)
    c.tube([(q[0] - dx / n * 2.6, q[1] - dy / n * 2.6), (q[0] + dx / n, q[1] + dy / n)], [1.6, .5], "metal", top=5)
    c.px([(q[0] - dx / n * 4, q[1] - dy / n * 4)], "cloth_r", 4)


def u_petir(c, q, dx, dy):
    n = math.hypot(dx, dy)
    c.tube([(q[0] - dx / n * 3, q[1] - dy / n * 3), (q[0] + dx / n, q[1] + dy / n)], [2, .6], "gold", top=5)
    c.px([q], "white", 5)


def kipas(warna):
    def f(c, a, b, st):
        t = math.atan2(b[1] - a[1], b[0] - a[0])
        U = [(a[0] + 6.4 * math.cos(t + k * .32), a[1] + 6.4 * math.sin(t + k * .32)) for k in range(-3, 4)]
        c.poly([a] + U, warna, idx=4)
        for u in U[1::2]:
            c.seg(a, u, warna, 2)
    return f


def busur(c, a, b, st):
    t = math.atan2(b[1] - a[1], b[0] - a[0])
    U = [(a[0] + 5.6 * math.cos(t + k * .42) * (1.0 if abs(k) < 3 else .9), a[1] + 5.6 * math.sin(t + k * .42)) for k in range(-3, 4)]
    c.tube(U, .8, "wood", line=1, top=5)
    c.seg(U[0], U[-1], "bone", 4)
    c.seg((a[0], a[1]), (a[0] + 8 * math.cos(t), a[1] + 8 * math.sin(t)), "bone", 5)
    c.px([(a[0] + 8 * math.cos(t), a[1] + 8 * math.sin(t))], "metal", 5)


def kebut(c, a, b, st):
    """Kebutan ekor kuda milik tetua."""
    m = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
    c.tube([a, m], .7, "wood", line=1)
    c.tube([m, b, (b[0] + 1, b[1] + 2.4)], [1, 1.7, .6], "white", top=5)


def benda(ramp, r=2.2, extra=None):
    """Barang dagangan yang diacungkan."""
    def f(c, a, b, st):
        n = math.hypot(b[0] - a[0], b[1] - a[1])
        q = (a[0] + (b[0] - a[0]) / n * 2.4, a[1] + (b[1] - a[1]) / n * 2.4)
        c.ell(*q, r, r, ramp, top=5)
        if extra:
            c.px([(q[0], q[1] - r)], *extra)
    return f


def letak(f, d):
    """(kiri kepala, atap kepala, tengah badan, bahu) menurut mc.human."""
    if f == 6:
        return 6, 5, 12, 18
    y = 14 + ((0, -1, 0, -1)[f] if f < 4 else 0)
    if d < 2:
        return 6, y - 13 + (f in (5, 7)), 12, y
    tx = {4: 11, 5: 8, 7: 13}.get(f, 12) + {5: 1.5, 4: -1, 7: 2}.get(f, 0)
    return int(tx - 6 + {5: 1.5, 4: -1, 7: 2}.get(f, 0) * .4), y - 13 + (f == 5), tx, y


def celemek(ramp):
    def g(c, f, d, hx, hy, x, y):
        if f == 6 or d == 1:
            return
        if d == 0:
            c.poly([(x - 3, y + 6), (x + 3, y + 6), (x + 3.6, y + 12.4), (x - 3.6, y + 12.4)], ramp, idx=4, line=1)
        elif f < 6:
            c.poly([(x + .6, y + 6), (x + 3, y + 6), (x + 3.4, y + 12), (x + 1, y + 12)], ramp, idx=4, line=1)
    return g


def caping(ramp):
    def g(c, f, d, hx, hy, x, y):
        m = hx + 6
        c.poly([(m - 9, hy + 8), (m - 4, hy + 4.4), (m - 1, hy + 1), (m + 1, hy + 1), (m + 4, hy + 4.4), (m + 9, hy + 8), (m + 4, hy + 7.2), (m - 4, hy + 7.2)], ramp, idx=4)
        for k in (-5, -1, 3):
            c.seg((m + k * .2, hy + 2), (m + k, hy + 7), ramp, 3)
        c.seg((m - 8, hy + 7.4), (m + 8, hy + 7.4), ramp, 2)
    return g


def jenggot(ramp, pj=5):
    def g(c, f, d, hx, hy, x, y):
        if d == 1:
            return
        a, b = (hx + 6, hy + 11) if d == 0 or f == 6 else (hx + 9, hy + 11)
        c.poly([(a - 3, b), (a + 3, b), (a + 1.4, b + pj), (a, b + pj + 1.4), (a - 1.6, b + pj)], ramp, idx=4, line=1)
        c.px([(a - 1, b), (a, b)], "bibir", 1)
    return g


def ransel(c, f, d, hx, hy, x, y):
    if f == 6:
        return
    if d == 1:
        c.poly([(x - 5, y - 1), (x + 5, y - 1), (x + 5, y + 10), (x - 5, y + 10)], "wood", top=4)
        c.tube([(x - 5, y - 2), (x + 5, y - 2)], 1.6, "cloth_r")
        c.seg((x - 4, y + 4), (x + 4, y + 4), "wood", 1)
    elif d == 2:
        c.poly([(x - 8, y), (x - 3, y), (x - 3, y + 10), (x - 8, y + 10)], "wood", top=4)
        c.tube([(x - 8, y - 1), (x - 3, y - 1)], 1.6, "cloth_r")
    else:
        for s in (-1, 1):
            c.seg((x + s * 3, y + 1), (x + s * 3, y + 6), "wood", 2)


def keranjang(isi):
    def g(c, f, d, hx, hy, x, y):
        if f > 3:
            return
        q = x + (6 if d == 0 else -6 if d == 1 else 4.4)
        c.poly([(q - 3, y + 7), (q + 3, y + 7), (q + 2.4, y + 11), (q - 2.4, y + 11)], "sand", top=4)
        c.px([(q - 2, y + 6), (q, y + 6), (q + 1, y + 6)], *isi)
        c.px([(q - 1, y + 6), (q - 1, y + 5)], "grass", 4)
    return g


def baju_besi(ramp):
    """Zirah dada dan bahu abu-abu yang ikut diwarnai."""
    def g(c, f, d, hx, hy, x, y):
        if f == 6:
            y += 1
        if d == 2 and f != 6:
            c.ell(x - .2, y + 2.6, 2.4, 2, ramp, top=5)
            c.seg((x - 2, y + 9), (x + 2, y + 9), "brown", 2)
            return
        for s in (-1, 1):
            c.ell(x + s * 5, y + 2.4, 2.4, 2, ramp, top=5)
        c.poly([(x - 3, y + 1), (x + 3, y + 1), (x + 3, y + 5), (x - 3, y + 5)], ramp, idx=4, line=1)
        for k in (2, 4):
            c.px([(x + q, y + k) for q in (-2, 0, 2)], ramp, 2)
    return g


def pita_langit(c, f, d, hx, hy, x, y):
    """Selendang yang melayang sendiri dan cincin tipis di belakang kepala."""
    baju_besi("gold")(c, f, d, hx, hy, x, y)
    if f < 4:
        g = (0, 1, 0, -1)[f]
        for s in ((-1, 1) if d < 2 else (-1,)):
            c.tube([(x + s * 6, y - 2), (x + s * 9.4, y + 3 + g), (x + s * 8, y + 9), (x + s * 10, y + 13 + g)], [.7, .8, .8, .5], "gold", top=5, line=1)


def orang(robe, trim, sash, head, kulit="skin", hair="hair", boot="black", celana=None, alat=None, tambah=(), rib=None, hat="black", panjang=False, gemuk=0., **k):
    st = dict(robe=robe, trim=trim, sash=sash, hair=hair, boot=boot, rib=rib or "tanpa", hat=hat, head=head, sheath=k.pop("sheath", False), longhair=panjang) | k

    def fn(c, f, d):
        hx, hy, x, y = letak(f, d)
        asli, mc.blade = mc.blade, (lambda *a: None) if alat is None else mc.blade if alat == "pedang" else alat
        mc.human(c, d, f, st)
        mc.blade = asli
        if not rib:                                                           # tanpa pita rambut
            c.r[c.r == NAMES.index("tanpa")] = -1
        if f == 6 and d == 1 and not panjang:                                  # semedi selalu berambut terurai; rambut pendek tidak
            c.r[(c.r == NAMES.index(hair)) & (c.Y > 19)] = NAMES.index(robe)
        if gemuk and f != 6 and f != 7:
            c.ell(x + (.8 if d == 2 else 0), y + 6.4, 4.4 + gemuk, 4, robe, line=0, top=4)
            c.seg((x - 4, y + 8.6), (x + 4, y + 8.6), sash, 3)
        for t in tambah:
            t(c, f, d, hx, hy, x, y)
        if celana and f not in (6, 7):                                        # baju pendek: kain di bawah lutut jadi celana
            m = np.isin(c.r, [NAMES.index(robe), NAMES.index(trim)]) & (c.Y > y + 9.6) & (abs(c.X - x) < 9)
            c.r[m] = NAMES.index(celana)
            c.i[m] = np.maximum(c.i[m] - 1, 0)
            if d < 2:
                c.i[m & (abs(c.X - x) < 1)] = 0
        ganti_kulit(c, kulit)
    return lambda: lembar(24, 32, 8, fn, 3)


SG = "seragam"
ORANG = {
    # warga: tani, ibu berkerudung, kakek, nenek penyapu, kuli, gadis penjual bunga, juru tulis, ibu warung
    "o_warga1": orang("rami", "lumpur", "lumpur", POLOS, "k_sawo", boot="lumpur", celana="lumpur", alat=tongkat("wood", .8, u_cangkul), tambah=(caping("sand"),)),
    "o_warga2": orang("teal", "bone", "lumpur", KERUDUNG, "k_terang", hat="peach", boot="brown", alat=benda("cloth_r"), tambah=(celemek("bone"), keranjang(("cloth_r", 4)))),
    "o_warga3": orang("grey", "black", "lumpur", BOTAK, "k_tua", "white", boot="lumpur", alat=tongkat("wood", .9, pj=1.2)),
    "o_warga4": orang("bata", "gandum", "lumpur", CEPOL, "k_tua", "r_abu", boot="lumpur", rib="teal", alat=tongkat("wood", .7, u_sapu)),
    "o_warga5": orang("blue", "white", "cloth_r", PENDEK, "k_gelap", boot="lumpur", celana="rami", alat=benda("stone", 3.2)),
    "o_warga6": orang("peach", "white", "giok", KEPANG, "skin", "r_coklat", boot="cloth_r", rib="gold", alat=benda("peach", 2, ("gold", 5)), tambah=(keranjang(("peach", 4)),)),
    "o_warga7": orang("bintang", "bone", "bone", TOPI, "k_terang", hat="black", alat=benda("bone", 2.2, ("black", 1))),
    "o_warga8": orang("dedalu", "bone", "cloth_r", CEPOL, "k_sawo", "hair", boot="brown", rib="cloth_r", gemuk=.8, alat=tongkat("wood", .7, lambda c, q, dx, dy: c.ell(*q, 1.9, 1.7, "metal", top=5)), tambah=(celemek("white"),)),
    "o_bangsawan1": orang("purple", "gold", "gold", TOPI, "k_terang", hat="purple", gemuk=1, alat=kipas("bone")),
    "o_bangsawan2": orang("cloth_r", "gold", "gold", SANGGUL, "k_terang", boot="cloth_r", rib="peach", alat=kipas("peach")),
    "o_pedagang1": orang("bata", "gold", "brown", TOPI, "k_sawo", hat="brown", gemuk=1, alat=benda("gold", 2.2), tambah=(ransel,)),
    "o_pedagang2": orang("teal", "gold", "purple", KERUDUNG, "k_gelap", hat="cloth_r", boot="brown", alat=benda("crystal", 2), tambah=(ransel,)),
    # murid, tetua, prajurit: kain ramp seragam
    "o_murid_l1": orang(SG, "white", SG, D0, "skin", alat="pedang", sheath=True, panjang=True, rib="white"),
    "o_murid_l2": orang(SG, "white", SG, PENDEK, "k_sawo", "r_coklat", celana="black", alat="pedang", sheath=True),
    "o_murid_l3": orang(SG, "white", SG, POLOS, "k_terang", alat=tongkat("wood", .9, pj=1.3), celana="black"),
    "o_murid_p1": orang(SG, "white", SG, SETENGAH, "k_terang", alat="pedang", sheath=True, panjang=True, rib="white"),
    "o_murid_p2": orang(SG, "white", SG, KEPANG, "skin", "r_coklat", alat="pedang", sheath=True, rib="white"),
    "o_murid_p3": orang(SG, "white", SG, SETENGAH1, "k_sawo", alat=tongkat("wood", .9, pj=1.3), rib="white"),
    "o_inti_l": orang(SG, "gold", "black", D0, "k_terang", alat="pedang", sheath=True, panjang=True, rib="gold", tambah=(lambda c, f, d, hx, hy, x, y: [c.ell(x + s * 5, y + 2, 2, 1.6, "gold", top=5) for s in (-1, 1)] if d < 2 and f < 6 else None,)),
    "o_inti_p": orang(SG, "gold", "black", SANGGUL, "k_terang", alat="pedang", sheath=True, rib=SG, tambah=(lambda c, f, d, hx, hy, x, y: [c.ell(x + s * 5, y + 2, 2, 1.6, "gold", top=5) for s in (-1, 1)] if d < 2 and f < 6 else None,)),
    "o_tetua_l": orang(SG, "gold", "white", KAKEK, "k_tua", "white", alat=kebut, panjang=True, rib="gold", tambah=(jenggot("white"),)),
    "o_tetua_p": orang(SG, "gold", "white", CEPOL, "k_tua", "r_perak", alat=kebut, rib="gold"),
    "o_prajurit": orang(SG, "brown", "brown", HELM, "k_sawo", hat="metal", celana="brown", rib=SG, alat=tongkat("wood", .8, u_tombak, 1.25), tambah=(baju_besi(SG),)),
    "o_pemanah": orang(SG, "brown", "brown", PENDEK, "skin", "r_coklat", celana="brown", alat=busur,
                       tambah=(lambda c, f, d, hx, hy, x, y: (c.tube([(x - 5, y - 1), (x - 1, y + 7)], 1.5, "brown", top=4), c.px([(x - 6, y - 3), (x - 5, y - 4), (x - 4, y - 3)], "bone", 5)) if d == 1 and f != 6 else
                               (c.tube([(x - 4, y), (x - 5, y + 7)], 1.3, "brown", top=4), c.px([(x - 4, y - 2), (x - 5, y - 2), (x - 3, y - 3)], "bone", 5)) if d == 2 and f < 6 else c.px([(x + 5, y - 2), (x + 6, y - 2), (x + 6, y - 3)], "bone", 5),)),
    "o_langit": orang("langit_p", "gold", "gold", SURGAWI, "k_terang", hat="langit_p", boot="gold", rib="qi", eye=("qi", 3), alat=tongkat("gold", .8, u_petir, 1.25), tambah=(pita_langit,)),
}


# ---- anak 16x24 dan remaja 16x24: bingkai sama dengan player.png
ANAK_L = {"front": ["....bcb...", "..bcddcb..", ".bcddddcb.", ".bcdcsdcb.", ".bsssssrb.", ".sEssErsq.", ".sessesrq.", ".Xssssr.X.", "..qmmrq..."],
          "back": ["....bcb...", "..bcddcb..", ".bcddddcb.", ".bcdddccb.", ".bcddcccb.", ".bcccccbb.", ".rbccccbq.", "..rrrrqq..", "..qrrrq..."],
          "side": ["...bcb....", "..bcddcb..", ".bcdddccb.", ".bcddccrb.", ".bcccrrss.", ".bbrqrrEs.", "..rqqrres.", "...qXrrm..", "....qrr..."]}
ANAK_P = {"front": ["bcb....bcb", "cdcbccbcdc", "bxbcddcbxb", ".bcdcdccb.", ".bcsdscrb.", ".sEssErsq.", ".sessesrq.", ".Xssssr.X.", "..qmmrq..."],
          "back": ["bcb....bcb", "cdcbccbcdc", "bxbcddcbxb", ".bcddcccb.", ".bcddcccb.", ".bccccccb.", ".rbccccbq.", "..rrrrqq..", "..qrrrq..."],
          "side": [".bcb......", ".cdcbccb..", ".bxbcddcb.", ".bcdddccb.", ".bcccrrss.", ".bbrqrrEs.", "..rqqrres.", "...qXrrm..", "....qrr..."]}
REMAJA_L = {"front": ["...bcb....", "...xXx....", "..bcddcb..", ".bcdddccb.", ".bcdcsdcb.", ".bsssssrb.", ".bsEsErrb.", "..sessrq..", "..qsmrq...", "...qrq...."],
            "back": ["...bcb....", "...xXx....", "..bcddcb..", ".bcdddccb.", ".bcddcccb.", ".bcdccccb.", ".bccccccb.", "..rbccbq..", "..qrrrq...", "...qrq...."],
            "side": ["..bcb.....", "..xXx.....", "..bcddcb..", ".bcdddccb.", ".bcddccrb.", ".bcccrrss.", ".bbrqrrEs.", "..rqqrres.", "...qqrrm..", "....qrr..."]}
REMAJA_P = {"front": ["..........", "...bccb...", "..bcddcb..", ".bcdddccb.", ".bcdcdccb.", ".bcssssrb.", ".bsEsErrb.", ".bsessrqb.", ".xXsmrqXx.", ".cb.rq.bc."],
            "back": ["..........", "...bccb...", "..bcddcb..", ".bcdddccb.", ".bcddcccb.", ".bcddcccb.", ".bcdccccb.", ".bcbccbcb.", ".xXrrqqXx.", ".cb.rq.bc."],
            "side": ["..........", "...bccb...", "..bcddcb..", ".bcdddccb.", ".bcddccrb.", ".bcccrrss.", ".bbbqrrEs.", ".bcbqrres.", ".xXbqrrm..", ".cb..qrr.."]}


def bocah(robe, trim, sash, head, kulit="skin", hair="hair", rib="cloth_r", celana=None, tinggi=0, mainan=None):
    """tinggi 0 = anak (kepala besar, 18 px), 3 = remaja (22 px)."""
    st = dict(robe=robe, trim=trim, sash=sash, hair=hair, rib=rib)

    def kaki(c, x, y):
        c.ell(x, y, 1.5, 1.1, "brown", top=4)

    def fn(c, f, d):
        jalan = f < 4
        sw = (1, 0, -1, 0)[f] if jalan else 0
        n = len(head["front"])
        x, y = 8, 23 - 8 - tinggi + ((0, -1, 0, -1)[f] if jalan else 0)                  # y = bahu
        tangan = lambda a, b: (c.tube([a, b], [1.2, 1.4], robe, top=4), c.px([(b[0] - .5, b[1] + 1), (b[0] + .2, b[1] + 1)], "skin", 4))
        muka = ("front", "back", "side")[d]
        if f == 6:                                                             # duduk bersila
            y = 17 - tinggi * .3
            c.tube([(x - 3.6, 21), (x + 3.6, 21)], 1.8, celana or robe, top=4)
            c.poly([(x - 3, y), (x + 3, y), (x + 3, 21), (x - 3, 21)], robe, top=4)
            for s in (-1, 1):
                c.tube([(x + s * 3, y + 1), (x + s * 3.6, 20)], 1.2, robe, top=4)
                c.px([(x + s * 3.6, 21)], "skin", 4)
            c.seg((x - 2, y + 2.6), (x + 2, y + 2.6), sash, 3)
            c.stamp(x - 5, y - n + 1, head["back" if d == 1 else "front"], mc.human_key(st, False))
            return ganti_kulit(c, kulit)
        if f == 7:                                                             # jatuh terduduk: kaki terjulur
            y = 16 - tinggi * .3
            for s in ((-1, 1) if d < 2 else (0, 1)):
                a = (x + s * 2, 19), (x + (s * 3.6 if d < 2 else 5 + s), 21.4 - (s if d == 2 else 0))
                c.tube(list(a), 1.3, celana or robe, top=4)
                kaki(c, *a[1])
            c.poly([(x - 2.8, y), (x + 2.8, y), (x + 3.2, 20.4), (x - 3.2, 20.4)], robe, top=4)
            for s in (-1, 1):
                tangan((x + s * 2.6, y + 1.4), (x + s * 5, 19.4))
            c.stamp(x - 5, y - n + 1, head[muka], mc.human_key(st, True))
            return ganti_kulit(c, kulit)
        dasar = 22.2
        if d < 2:
            for s in (-1, 1):
                up = max(0, s * sw) * 1.8
                c.tube([(x + s * 1.6, y + 4), (x + s * 1.8, dasar - 1 - up)], 1.2, celana or robe, dim=1, top=4)
                kaki(c, x + s * 1.8, dasar - up)
        else:
            L = [(2.4 * sw, 0 if sw > 0 else 1), (-2.4 * sw, 1 if sw > 0 else 0)] if sw else [(-.8, 0), (1, 0)]
            if f == 5:
                L = [(-2.4, 0), (2.4, 0)]
            for k, (dx, up) in enumerate(L):
                c.tube([(x, y + 4), (x + dx, dasar - 1 - up)], 1.2, celana or robe, dim=1 - k, top=4)
                kaki(c, x + dx + .5, dasar - up)
        panjang = 4.6 + tinggi * .7 if celana else 6 + tinggi
        c.poly([(x - 2.8, y), (x + 2.8, y), (x + 3.6, y + panjang), (x - 3.6, y + panjang)], robe, top=4)
        c.seg((x - 3, y + panjang - .6), (x + 2.6, y + panjang - .6), trim, 3)
        c.seg((x - 3, y + 2.8 + tinggi * .3), (x + 2.4, y + 2.8 + tinggi * .3), sash, 3)
        if d == 0:
            c.px([(x - 1, y), (x, y + 1), (x + 1, y)], trim, 4)
        s0 = 1 if d == 0 else -1
        if jalan and d < 2:
            for s in (-1, 1):
                tangan((x + s * 3, y + 1), (x + s * 3.8, y + 3.6 + tinggi * .4 - s * sw * s0 * .9))
        elif jalan:
            tangan((x, y + 1.2), (x + .4 + sw * 2, y + 4 + tinggi * .4))
        elif f == 4:                                                           # mengangkat mainan
            if d < 2:
                tangan((x - 3, y + 1), (x - 3.8, y + 4))
            tangan((x + (3 if d < 2 else 1), y + 1), (x + 5, y - 2))
        else:                                                                  # mengayun mainan ke depan
            if d < 2:
                tangan((x - 3, y + 1), (x - 5, y + 2))
            tangan((x + (3 if d < 2 else 1), y + 1), (x + 5, y + 2.6))
        c.stamp(x - 5, y - n + 1, head[muka], mc.human_key(st))
        if mainan and f in (4, 5):
            mainan(c, x + 6, y - 3 if f == 4 else y + 3)
        ganti_kulit(c, kulit)
    return lambda: lembar(16, 24, 8, fn, 3)


def kincir(c, x, y):
    c.seg((x, y + 1), (x, y + 4), "wood", 3)
    for k, (a, b) in enumerate(((0, -2), (1, 0), (-1, 1), (-2, -1))):
        c.px([(x + a, y + b - 1), (x, y - 1)], ("cloth_r", "gold", "qi", "peach")[k], 4)


def manisan(c, x, y):
    c.seg((x, y - 1), (x, y + 3), "sand", 3)
    c.px([(x, y - 3), (x, y - 2), (x, y - 1), (x - 1, y - 2)], "cloth_r", 4)


def pedang_kayu(c, x, y):
    c.seg((x, y + 1), (x, y - 5), "wood", 4)
    c.seg((x - 1, y), (x + 1, y), "wood", 2)


ORANG |= {
    "o_anak_l": bocah("blue", "bone", "cloth_r", ANAK_L, "skin", celana="lumpur", mainan=kincir),
    "o_anak_p": bocah("bata", "gold", "gold", ANAK_P, "k_terang", rib="teal", mainan=manisan),
    "o_remaja_l": bocah("rami", "bone", "blue", REMAJA_L, "k_sawo", celana="black", rib="blue", tinggi=3, mainan=pedang_kayu),
    "o_remaja_p": bocah("giok", "white", "cloth_r", REMAJA_P, "k_terang", "r_coklat", rib="gold", tinggi=3, mainan=pedang_kayu),
}


# ---- pendamping: lian dan shuo bisa dinikahi, jadi perlu berjalan seperti laku_laras
def u_golok(c, a, b, st):
    n = math.hypot(b[0] - a[0], b[1] - a[1])
    c.tube([a, b], [1.1, 2.1], "metal", line=1, top=5)
    c.tube([a, (a[0] - (b[0] - a[0]) / n * 2.4, a[1] - (b[1] - a[1]) / n * 2.4)], .8, "black", line=0)
    c.px([a], "gold", 4)


LIAN = {"front": ["....bccb..Gg", "...bcddcbGg.", "...jjjjjg..."] + D0["front"][3:7] + [".bcdcsscrba.", ".bcssssrrba.", ".bcsEssErba.", ".bjsessesba.", ".bbXsssrXba.", ".bb.qXrq.ba.", ".b........b."],
        "back": ["gG..bccb....", ".gGbcddcb...", "..gjjjjj...."] + D0["back"][3:],
        "side": ["...bccb.Gg..", "..bcddcbg...", "..jjjjjg...."] + D0["side"][3:]}
SHUO = {"front": ["..b..cb..d..", "..cb.cdbcd..", ".bcddcddcdb.", ".cdddddccdcb"] + ["..bcdddccdb.", ".bcdddcccb..", ".bcdcsdccba.", ".bcsscssrb..", ".bsbbsbbrb..", ".rsEssErrb..", "..sesserq...", "..rsWWsrq...", "...qmmrq....", "............"],
        "back": ["..d..cb..b..", "..dcbcd.bc..", ".bdcddcddcb.", "bcdcdddddcb.", ".bcddddccdb."] + [b[:2] + "cd" + b[4:] if k % 2 else b for k, b in enumerate(D0["back"][5:9])] + ["..bccccbb...", "...bccbb....", "...rrqq.....", "...qrrq.....", "............"],
        "side": ["..b.cb.d....", ".cb.cdbcd...", "bcddcddcdb..", ".cddddddccb.", "bcdddddccb..", ".bcdddcccb..", ".bcddcccrb..", ".bcddccrrs..", ".bcdrqrrbb..", "..bbrqrrEs..", "...bqqrress.", "....qqrrW...", ".....qrr....", "............"]}
ORANG |= {
    "laku_lian": orang("gandum", "gold", "giok", LIAN, "k_terang", boot="giok", hat="giok", rib="peach", panjang=True, eye=("giok", 1), alat=kipas("giok")),
    "laku_shuo": orang("bata", "black", "black", SHUO, "k_sawo", "r_api", panjang=False, alat=u_golok,
                       tambah=(lambda c, f, d, hx, hy, x, y: (c.ell(x + (5 if d == 0 else -5 if d == 1 else -.4), y + 2.4, 2.4, 2, "black", top=5), c.tube([(x - 3, y + .6), (x, y + 1.6), (x + 3, y + .6)], 1, "cloth_r", top=4, line=1)) if f != 6 else None,)),
}


# ============================================================ barang bawaan orang lalu-lalang (ramai.gd): 32x32 per kolom, kaki orangnya di (16, 32)
def bawaan(c, f):
    if f == 0:      # pikulan bambu, dua keranjang
        c.tube([(3, 17.5), (16, 15.6), (29, 17.5)], .9, "bamboo", top=4)
        for x in (4.5, 27.5):
            c.seg((x, 18), (x, 21), "rami", 3)
            c.ell(x, 23.5, 3.6, 3, "wood")
            c.ell(x, 21.8, 2.8, 1.2, "forest" if x < 9 else "peach", line=0)
    elif f == 1:      # karung di bahu
        c.ell(23, 14, 4.6, 3.6, "sand", rot=-.25)
        c.px([(18, 13), (18, 14)], "brown", 2)
    elif f in (2, 3):      # payung kertas minyak
        w = ("cloth_r", "teal")[f - 2]
        c.seg((21, 4), (21, 19), "wood", 2)
        c.poly([(16, -1), (7, 5), (5, 8), (27, 8), (25, 5)], w, idx=3)
        for x in (10, 16, 22):
            c.seg((16, 0), (x, 7), w, 4 if x < 16 else 2)
        c.px([(16, 0)], "gold", 4)
    else:      # lentera ronda
        c.seg((21, 15), (25, 15), "wood", 2)
        c.ell(25, 19, 2.2, 2.8, "fire", dim=0)
        c.px([(25, 16), (25, 22)], "gold", 3)


GAMBAR = {"wajah_" + f.__name__: (lambda f=f: potret(f)) for f in WAJAH}
GAMBAR |= {"npc_" + f.__name__: (lambda n="n_" + f.__name__: lembar(24, 32, 2, globals()[n])) for f in WAJAH}
GAMBAR |= ORANG
GAMBAR["o_bawaan"] = lambda: lembar(32, 32, 5, bawaan)


def periksa(n, im):
    """Ukuran, isi tiap bingkai, dan kain seragam yang benar-benar netral supaya bisa diwarnai."""
    if n == "o_bawaan": return
    ukuran = (64, 320) if n.startswith("wajah_") else (32, 48) if n.startswith("npc_") else (72, 128) if n.startswith(("o_anak", "o_remaja")) else (96, 192)
    assert im.shape[:2] == ukuran, (n, im.shape)
    if n.startswith(("o_", "laku_")):
        h, w = ukuran[0] // 3, ukuran[1] // 8
        for d in range(3):
            for f in range(8):
                b = im[d * h:(d + 1) * h, f * w:(f + 1) * w]
                assert (b[..., 3] > 0).sum() > w * h * .2 and (f == 7 or b[-3:, :, 3].any()), (n, d, f)     # terpental: kaki melayang
        assert not ((im[..., 0] == 255) & (im[..., 1] == 0) & (im[..., 2] == 255) & (im[..., 3] > 0)).any(), n
    if n.startswith(("o_murid", "o_inti", "o_tetua", "o_prajurit", "o_pemanah")):
        s = im[..., :3].astype(int)
        netral = (np.ptp(s, axis=2) == 0) & (im[..., 3] > 0)
        assert netral.sum() > 24 * 60, (n, netral.sum())


def main(a):
    for n in a or GAMBAR:
        im = GAMBAR[n]()
        periksa(n, im)
        Image.fromarray(im).save(ART / f"{n}.png", optimize=True)


if __name__ == "__main__":
    main(sys.argv[1:])
