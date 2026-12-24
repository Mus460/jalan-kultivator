"""Ikon 24x24 barang benua (logic/sekte/data/barang.gd): python tools/benua_barang.py [id ...]
python tools/benua_barang.py --lembar out.png -> semua ikon 4x berjajar menurut urutan data."""
import re
import sys
from pathlib import Path
import numpy as np
from PIL import Image
from cerita_kit import F, hx, tepi_dalam
from palette import ART, RAMP

RAMP.update({
    "giok": hx("0f3a36 1c6656 34987a 62c89e a4ecc4 e8fff0"), "hijau": hx("1a3a34 3c6a58 6a9c80 9cc8a4 cce8c8 f4fff0"),
    "madu": hx("4a1c1c 8a3a1e c8702a f0a840 ffd878 fff8d0"), "malam2": hx("0c0c24 1a1c48 2e347c 4c5cb4 8494e0 d4e0ff"),
    "mawar": hx("4a1238 84204e c43c6c ec6c8c ffacb4 ffe8e4"), "daun": hx("14302c 24583a 3c8444 6cb050 a8d868 e4f8a0"),
})
IK = {}


def ik(f):
    IK[f.__name__.rstrip("_")] = f
    return f


class I(F):
    def __init__(s): super().__init__(24, 24)
    def b(s, pts, rp, v=3.0, h=False, k=1.6): return s.isi(pts, rp, v, 2, k, halus=h)
    def bola(s, x, y, r, rp, v=3.0, ry=None, k=2.0):
        m = ((s.X - x) / r) ** 2 + ((s.Y - y) / (ry or r)) ** 2 <= 1.0
        s.isi(m, rp, v, max(1.6, r / 2.6), k)
        return m
    def cincin(s, x, y, r, rp, v=4, t=.55, ry=None, jeda=None):
        q = np.hypot((s.X - x), (s.Y - y) * r / (ry or r))
        m = np.abs(q - r) < t
        if jeda: m &= np.sin(np.arctan2(s.Y - y, s.X - x) * jeda) > -.2
        s.put(m, rp, v)
    def g(s, pts, rp, v, w=1.0, w1=None): return s.gores(pts, rp, v, w, w1)
    def kil(s, *q):                                       # kilau kecil
        for x, y in q:
            for a, b in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)): s.dot(x + a, y + b, "white", 5 if a == b == 0 else 3)


# ---------------------------------------------------------------- pangan
@ik
def beras(f):
    f.b([(4, 10), (2, 17), (5, 22), (12, 23), (19, 22), (22, 17), (20, 10)], "bone", 2.8, True)
    f.b([(5, 10), (8, 4), (12, 2), (17, 4), (19, 10), (12, 12)], "white", 4.2, True)
    for x, y in ((9, 6), (12, 4), (14, 7), (11, 9), (16, 9), (8, 9)): f.dot(x, y, "bone", 2); f.dot(x + 1, y, "white", 5)
    f.g([(4, 11), (12, 13), (20, 11)], "cloth_r", 3, 2); f.b([(10, 15), (14, 15), (14, 20), (10, 20)], "daun", 3); f.g([(12, 14), (12, 21)], "gold", 4)
@ik
def daging(f):
    f.g([(14, 14), (20, 20)], "bone", 4, 3.4); f.bola(20, 21, 2, "bone", 4); f.bola(21.5, 18.5, 2, "bone", 4)
    f.b([(2, 9), (4, 3), (11, 2), (17, 6), (18, 13), (14, 17), (8, 17), (3, 14)], "cloth_r", 2.8, True)
    f.b([(6, 8), (9, 5), (13, 7), (14, 11), (10, 13), (7, 11)], "peach", 4, True); f.bola(10, 9, 1.8, "bone", 4)
@ik
def ikan(f):
    f.b([(15, 9), (22, 4, 1), (20, 11), (23, 17, 1), (15, 14)], "metal", 2.8, True)
    f.b([(1, 13), (6, 7), (12, 6), (18, 11), (12, 17), (5, 17)], "metal", 3.6, True)
    f.b([(8, 7), (12, 3), (14, 7)], "metal", 2.6)
    for x, y in ((9, 10), (12, 9), (11, 12), (14, 11), (9, 14), (12, 14)): f.dot(x, y, "metal", 2); f.dot(x, y + 1, "white", 5)
    f.dot(4, 12, "black", 0); f.dot(4, 11, "white", 5); f.g([(7, 9), (8, 12), (7, 15)], "metal", 1); f.g([(3, 15), (5, 14)], "metal", 0)
@ik
def teh(f):
    f.b([(4, 12), (20, 12), (18, 19), (15, 22), (9, 22), (6, 19)], "giok", 3.4); f.bola(12, 12, 8, "giok", 4, 2.6); f.bola(12, 12, 6.2, "daun", 3, 1.7, 0)
    f.b([(10, 11), (12, 9), (16, 9), (14, 12)], "daun", 4)
    for x in (8, 12, 16): f.g([(x, 8), (x - 1, 6), (x + 1, 4), (x, 2)], "white", 4)
@ik
def arak(f):
    f.b([(8, 7), (16, 7), (21, 13), (20, 20), (16, 23), (8, 23), (4, 20), (3, 13)], "brown", 2.8, True)
    f.b([(8, 3), (16, 3), (17, 7), (7, 7)], "cloth_r", 3.4); f.g([(7, 8), (17, 8)], "gold", 4, 1.6)
    f.b([(12, 11), (17, 16), (12, 21), (7, 16)], "cloth_r", 3.2); f.bola(12, 16, 1.6, "gold", 4)
@ik
def garam(f):
    f.b([(1, 21), (5, 14), (9, 9), (12, 5), (16, 10), (20, 15), (23, 21)], "snow", 4, True)
    for x, y in ((8, 14), (13, 10), (16, 16), (11, 18), (6, 19)): f.b([(x - 2, y), (x, y - 2), (x + 2, y), (x, y + 2)], "ice", 4.6)
    f.kil((18, 6), (5, 8))
# ---------------------------------------------------------------- bahan
@ik
def kayu(f):
    for x, y in ((3, 13), (9, 13), (6, 6)):
        f.b([(x + 3, y - 3), (x + 14, y - 5), (x + 14, y + 2), (x + 3, y + 5)], "bark", 2.8); f.g([(x + 7, y), (x + 13, y - 1)], "bark", 1)
        f.bola(x + 3, y + 2, 3.6, "wood", 4); f.cincin(x + 3, y + 2, 1.8, "wood", 2)
@ik
def batu(f):
    f.b([(2, 15), (5, 7), (12, 3), (19, 6), (22, 14), (19, 21), (6, 22)], "stone", 3.4); f.b([(5, 7), (12, 3), (19, 6), (13, 10)], "stone", 4.6, k=.6); f.g([(13, 10), (12, 21)], "stone", 2)
    f.b([(3, 20), (7, 17), (12, 19), (17, 17), (22, 20), (17, 23), (7, 23)], "white", 4.4, True)
@ik
def kulit(f):
    f.b([(3, 3, 1), (8, 5), (12, 3, 1), (16, 5), (21, 3, 1), (19, 10), (22, 16, 1), (18, 18), (17, 23, 1), (12, 20), (7, 23, 1), (6, 18), (2, 16, 1), (5, 10)], "fur_boar", 3, True)
    f.b([(8, 8), (12, 7), (16, 8), (15, 14), (12, 17), (9, 14)], "fur_boar", 4.4, True, .6)
    for x in range(8, 17, 2): f.dot(x, 11, "fur_boar", 2)
@ik
def kertas(f):
    for d, v in ((3, 3), (0, 4)):
        f.b([(4 + d * 2, 4 - d), (14 + d * 2, 2 - d + 2), (17 + d, 20 - d), (7 + d, 22 - d)], "gold" if d == 0 else "madu", v, k=.8)
    f.g([(8, 7), (13, 6)], "cloth_r", 3, 1.6); f.g([(11, 7), (12, 18)], "cloth_r", 3, 1.6); f.g([(9, 12), (14, 11)], "cloth_r", 3); f.g([(10, 16), (15, 15)], "cloth_r", 3)
@ik
def tinta(f):
    f.b([(3, 15), (8, 11), (20, 11), (22, 14), (21, 20), (16, 22), (4, 21)], "black", 3, True); f.bola(12, 15, 7, "cloth_r", 3.2, 2.7, .8); f.dot(9, 14, "cloth_r", 5); f.dot(10, 14, "cloth_r", 5)
    f.g([(21, 1), (15, 10)], "bamboo", 3, 2); f.g([(15, 10), (13, 14)], "bone", 4, 2.6, 1); f.dot(12, 15, "cloth_r", 2)
@ik
def giok(f):
    f.b([(2, 14), (6, 5), (14, 2), (21, 8), (22, 17), (15, 22), (6, 21)], "stone", 2.8); f.b([(6, 13), (9, 7), (15, 5), (19, 10), (18, 16), (12, 19)], "giok", 3.6); f.g([(9, 8), (13, 12), (12, 18)], "giok", 5); f.g([(13, 12), (18, 11)], "giok", 2); f.kil((16, 7))
# ---------------------------------------------------------------- mewah
@ik
def keramik(f):
    f.b([(9, 2, 1), (15, 2, 1), (14, 6), (20, 11), (19, 18), (15, 23, 1), (9, 23, 1), (5, 18), (4, 11), (10, 6)], "hijau", 3.4, True)
    f.g([(5, 11), (12, 13), (19, 11)], "giok", 2); f.g([(6, 18), (12, 20), (18, 18)], "giok", 2)
    for x in (8, 12, 16): f.bola(x, 15.5, 1.5, "blue", 3)
    f.g([(8, 9), (7, 13)], "hijau", 5, 1.4)
@ik
def sutra(f):
    f.b([(3, 6), (17, 3), (21, 8), (21, 15), (7, 19), (3, 14)], "mawar", 3.2); f.bola(5, 12, 3.6, "mawar", 4, 6); f.cincin(5, 12, 1.6, "mawar", 2, ry=3)
    f.b([(15, 9), (21, 8), (22, 21), (18, 19), (15, 22)], "mawar", 3.8); f.g([(8, 8), (18, 5)], "mawar", 5); f.g([(9, 16), (15, 14)], "gold", 4); f.g([(16, 18), (21, 17)], "gold", 4)
@ik
def mutiara(f):
    f.b([(1, 15), (5, 19), (12, 21), (19, 19), (23, 15), (12, 17)], "purple", 3.4, True); f.b([(2, 13), (3, 6), (12, 2), (21, 6), (22, 13), (12, 16)], "purple", 3, True)
    for x in (6, 9, 15, 18): f.g([(12, 15), (x, 5)], "purple", 5 if x < 12 else 2)
    f.bola(12, 14, 4.6, "white", 4.2); f.dot(10, 12, "white", 5); f.kil((18, 9))
@ik
def lukisan(f):
    f.rect(3, 4, 18, 16, "bone", 4); f.b([(3, 19), (7, 10), (10, 15), (14, 7), (21, 19)], "teal", 3); f.b([(11, 12), (14, 7), (17, 12)], "teal", 4.6, k=.4); f.bola(8, 7, 1.8, "cloth_r", 4)
    f.g([(3, 16), (9, 15), (14, 17), (20, 15)], "white", 5, 2)
    for y in (3, 20): f.rect(1, y - 1, 22, 3, "wood", 2); f.rect(2, y - 1, 20, 1, "wood", 4); f.rect(0, y - 1, 2, 3, "gold", 4); f.rect(22, y - 1, 2, 3, "gold", 3)
# ---------------------------------------------------------------- khas provinsi
@ik
def inti_besi(f):
    f.b([(12, 22, 1), (4, 15), (2, 8), (6, 4), (12, 8), (17, 3), (22, 8), (20, 15)], "grey", 2.4, True, 2); f.g([(12, 8), (9, 12), (13, 15), (11, 20)], "lava", 4, 1.8); f.g([(9, 12), (5, 10)], "lava", 3); f.g([(13, 15), (18, 11)], "lava", 3)
    f.g([(17, 3), (18, 1)], "grey", 2, 3); f.g([(8, 4), (7, 1)], "grey", 3, 2.6)
@ik
def sumsum_es(f):
    f.b([(4, 17), (15, 5), (19, 9), (8, 21)], "ice", 3.4, True); f.g([(8, 17), (16, 9)], "cloth_r", 4, 2); f.g([(9, 16), (15, 10)], "peach", 5)
    for x, y in ((4, 17), (8, 21), (15, 4), (20, 9)): f.bola(x, y, 3, "ice", 4)
    f.kil((5, 6), (19, 18))
@ik
def debu_bintang(f):
    f.b([(7, 8), (17, 8), (20, 15), (17, 22), (7, 22), (4, 15)], "malam2", 3, True); f.rect(8, 5, 8, 3, "malam2", 4); f.rect(9, 2, 6, 3, "wood", 3); f.b([(5, 16), (9, 14), (14, 16), (19, 14), (17, 21), (7, 21)], "gold", 3.6, True)
    for x, y in ((8, 17), (12, 19), (16, 17), (11, 12), (15, 11)): f.dot(x, y, "white", 5)
    f.kil((3, 5), (20, 4), (12, 16))
@ik
def tulang_gurun(f):
    f.g([(4, 21), (3, 12), (8, 5), (17, 3)], "bone", 3, 4.6, 2); f.g([(6, 19), (6, 12), (10, 7), (17, 4)], "bone", 5)
    for a, b, c, d in ((6, 10, 13, 12), (6, 15, 14, 17), (10, 6, 17, 8)): f.g([(a, b), (c, d)], "bone", 3, 3, 1.4); f.g([(a, b - 1), (c, d - 1)], "bone", 5)
    f.b([(1, 23), (6, 19), (13, 21), (19, 19), (23, 23)], "sand", 3.4, True)
@ik
def tinta_naga(f):
    f.b([(5, 9), (19, 9), (22, 15), (18, 22), (6, 22), (2, 15)], "black", 3, True); f.rect(8, 5, 8, 4, "black", 4); f.rect(7, 3, 10, 3, "gold", 4)
    f.g([(16, 12), (9, 12), (8, 15), (16, 16), (15, 19), (8, 19)], "gold", 4, 1.6); f.dot(17, 11, "gold", 5); f.dot(18, 13, "gold", 4); f.dot(16, 10, "gold", 5)
@ik
def embun_awan(f):
    f.b([(12, 1, 1), (17, 9), (17, 14), (12, 17), (7, 14), (7, 9)], "qi", 3.6, True); f.g([(10, 9), (9, 12)], "qi", 5, 1.6)
    f.b([(1, 19), (4, 15), (8, 17), (12, 14), (17, 16), (20, 15), (23, 19), (19, 22), (5, 22)], "white", 4.2, True); f.g([(6, 20), (18, 20)], "white", 3)
@ik
def taring_purba(f):
    f.b([(5, 3, 1), (16, 2, 1), (18, 9), (15, 16), (7, 23, 1), (9, 15), (8, 9)], "bone", 3.6, True, 2.2); f.b([(4, 1), (17, 0), (18, 6), (5, 7)], "forest", 3); f.g([(5, 7), (18, 6)], "gold", 4, 1.6)
    f.g([(11, 9), (12, 13), (10, 18)], "bone", 5); f.dot(8, 4, "forest", 5); f.dot(13, 3, "forest", 5)
@ik
def bara_matahari(f):
    for i in range(8):
        a = i * np.pi / 4; f.g([(12 + np.cos(a) * 6, 12 + np.sin(a) * 6), (12 + np.cos(a) * 11, 12 + np.sin(a) * 11)], "fire", 3, 3.4, 1)
    f.bola(12, 12, 7.2, "volcano", 2.4); f.g([(7, 10), (11, 13), (16, 9)], "fire", 5, 1.6); f.g([(11, 13), (10, 18)], "fire", 4, 1.4); f.g([(13, 12), (17, 15)], "fire", 4)
@ik
def akar_giok(f):
    f.g([(4, 5), (9, 9), (13, 13), (19, 19)], "giok", 3, 6, 5)
    for x, y in ((6, 6), (12, 12), (18, 18)): f.bola(x, y, 4, "giok", 3.6)
    for x, y in ((5, 5), (7, 6), (12, 11), (11, 13), (18, 17)): f.dot(x, y, "giok", 1)
    f.g([(9, 9), (7, 15), (9, 20)], "giok", 2); f.g([(15, 15), (13, 20)], "giok", 2); f.b([(13, 7), (16, 2), (22, 3), (19, 8)], "daun", 3.6, True)
# ---------------------------------------------------------------- inti
def _inti(rp, hias, n):
    def g(f):
        for i in range(n):
            a = i * 2 * np.pi / n - np.pi / 2
            f.b([(12 + np.cos(a - .3) * 7, 12 + np.sin(a - .3) * 7), (12 + np.cos(a) * 11.6, 12 + np.sin(a) * 11.6), (12 + np.cos(a + .3) * 7, 12 + np.sin(a + .3) * 7)], hias, 3.6)
        f.bola(12, 12, 8, rp, 3); f.g([(12, 6), (16, 9), (13, 12), (8, 13), (10, 17)], rp, 5, 2); f.dot(9, 8, "white", 5); f.dot(8, 9, "white", 5)
    return g
IK["core2"] = _inti("dirt", "stone", 4); IK["core3"] = _inti("blue", "metal", 6); IK["core4"] = _inti("madu", "white", 8); IK["core5"] = _inti("purple", "gold", 10)
# ---------------------------------------------------------------- pil: alas berbeda menurut kegunaan
def _botol(rp, tutup, lambang):
    def g(f):
        f.b([(9, 6), (15, 6), (20, 12), (19, 19), (15, 23), (9, 23), (5, 19), (4, 12)], rp, 3.2, True); f.rect(9, 3, 6, 4, rp, 4); f.rect(8, 1, 8, 3, tutup, 3); lambang(f)
    return g
def _silang(f): f.rect(10, 11, 4, 10, "white", 5); f.rect(7, 14, 10, 4, "white", 5)
def _pusar(f):
    f.b([(12, 9), (14, 13), (18, 15), (14, 17), (12, 21), (10, 17), (6, 15), (10, 13)], "white", 5, k=0)
IK["p_heal2"] = _botol("cloth_r", "gold", _silang); IK["p_qi2"] = _botol("blue", "gold", _pusar)
@ik
def p_latih(f):
    f.bola(12, 12, 9, "teal", 3.2)
    for q in ([(12, 4), (12, 20)], [(5, 9), (12, 12), (19, 9)], [(6, 17), (12, 14), (18, 17)]): f.g(q, "wind", 5)
    f.dot(12, 12, "gold", 5); f.dot(8, 6, "white", 5)
@ik
def p_latih2(f):
    f.cincin(12, 12, 10.6, "gold", 4, .9, jeda=6); f.bola(12, 12, 8.4, "malam2", 3)
    for q in ([(12, 5), (12, 19)], [(6, 9), (12, 12), (18, 9)], [(7, 17), (12, 14), (17, 17)]): f.g(q, "gold", 4)
    for x, y in ((12, 12), (12, 5), (6, 9), (18, 9), (7, 17), (17, 17)): f.dot(x, y, "white", 5)
@ik
def p_akar(f):
    f.bola(12, 8, 7, "white", 4); f.dot(9, 5, "white", 5); f.g([(7, 9), (10, 11), (14, 10), (17, 11)], "qi", 3, 1.8); f.g([(8, 12), (12, 13), (15, 12)], "qi", 4)
    for a, b in ((4, 20), (8, 23), (12, 22), (16, 23), (20, 20)): f.g([(12, 14), ((12 + a) / 2, 18), (a, b)], "brown", 4, 2, 1)
@ik
def p_umur(f):
    f.b([(12, 6), (17, 3), (22, 9), (21, 16), (12, 23, 1), (3, 16), (2, 9), (7, 3)], "peach", 3.4, True); f.g([(12, 6), (10, 12), (12, 21)], "peach", 2); f.b([(12, 6), (6, 1), (2, 4), (6, 7)], "daun", 3.2, True); f.b([(12, 6), (17, 0), (22, 3), (18, 6)], "daun", 3.8, True); f.g([(6, 11), (5, 14)], "peach", 5, 1.6)
@ik
def p_luka(f):
    f.b([(3, 12), (21, 12), (20, 20), (16, 22), (8, 22), (4, 20)], "wood", 3); f.bola(12, 12, 9, "bone", 3.6, 3.2); f.bola(12, 12, 7, "daun", 4, 2.2); f.g([(8, 12), (13, 11), (15, 13)], "daun", 5)
    f.g([(8, 18), (16, 16)], "white", 5, 2.4); f.g([(8, 16), (16, 18)], "white", 4, 2.4); f.g([(14, 9), (20, 2)], "bamboo", 4, 2)


# ---------------------------------------------------------------- senjata: makin tinggi makin lebar dan ramai
def _pedang(rp, lebar, gagang, jaga, hias=None):
    def g(f):
        if hias: hias(f)
        f.b([(6.5 - lebar * .5, 15.5 - lebar * .5), (19 - lebar * .3, 2.5), (22.6, 1), (21.5, 5 + lebar * .3), (8.5 + lebar * .5, 17.5 + lebar * .5)], rp, 3.4, k=2); f.g([(8, 16), (20, 4)], rp, 5)
        f.g([(4, 13), (11, 20)], jaga, 3, 2.6); f.g([(5, 13), (10, 18)], jaga, 5); f.g([(6, 18), (2, 22)], gagang, 3, 2.6); f.bola(2, 22, 1.6, jaga, 4)
    return g
def _bilah_roh(f):
    f.g([(4, 9), (9, 3), (16, 1)], "wind", 4); f.g([(12, 21), (19, 16), (22, 9)], "wind", 4); f.g([(5, 11), (9, 6)], "wind", 5)
def _bilah_abadi(f):
    f.sayap = 1
    for a in (0, 3, 6): f.g([(6 + a, 15 - a), (2 + a, 7 - a * .6)], "gold", 4, 1.6, 1); f.g([(9 + a, 18 - a), (17 + a * .5, 21 - a)], "gold", 3, 1.6, 1)
def _bilah_langit(f):
    f.cincin(13, 11, 10, "gold", 3, .8, jeda=9); f.b([(9, 3), (12, 7), (7, 10)], "fire", 4); f.b([(20, 13), (16, 12), (14, 17)], "fire", 4); f.b([(4, 6), (8, 8), (5, 13)], "bolt", 3); f.b([(17, 20), (15, 16), (11, 20)], "bolt", 3)
IK["ped1"] = _pedang("metal", 1.4, "wood", "brown"); IK["ped2"] = _pedang("ice", 2, "blue", "metal"); IK["ped3"] = _pedang("giok", 2.4, "purple", "gold", _bilah_roh)
IK["ped4"] = _pedang("white", 3.2, "cloth_r", "gold", _bilah_abadi); IK["ped5"] = _pedang("purple", 4, "black", "gold", _bilah_langit)
# ---------------------------------------------------------------- jubah
def _jubah(rp, kerah, sabuk, hias=None, lebar=0):
    def g(f):
        f.b([(8, 2), (3, 4), (0 + lebar, 14), (4, 16), (6, 11), (5, 23), (19, 23), (18, 11), (20, 16), (24 - lebar, 14), (21, 4), (16, 2)], rp, 3)
        f.g([(9, 2), (13, 9), (10, 14)], kerah, 4, 1.8); f.g([(15, 2), (12, 9)], kerah, 3, 1.8); f.rect(6, 14, 12, 2, sabuk, 4); f.rect(11, 14, 2, 3, sabuk, 5); f.g([(8, 17), (7, 22)], rp, 2); f.g([(15, 17), (16, 22)], rp, 2)
        if hias: hias(f)
    return g
def _zirah(f):
    for y in (17, 20): f.g([(6, y), (12, y + 1), (18, y)], "bark", 1)
    for x in (3, 20): f.bola(x, 5, 2.8, "bone", 3)
    for x, y in ((8, 10), (16, 10), (8, 12), (16, 12)): f.dot(x, y, "metal", 5)
def _roh(f):
    f.g([(6, 21), (10, 19), (14, 21), (18, 19)], "wind", 5); f.g([(2, 12), (4, 13)], "wind", 5); f.g([(20, 13), (22, 12)], "wind", 5); f.bola(8, 9, 1.4, "wind", 4)
def _abadi(f):
    f.g([(4, 4), (1, 1)], "gold", 4, 1.8); f.g([(20, 4), (23, 1)], "gold", 4, 1.8); f.g([(5, 21), (12, 22), (19, 21)], "gold", 4, 1.6); f.kil((8, 19), (16, 10))
def _sembilan(f):
    for x, y in ((3, 8), (3, 12), (8, 8), (8, 19), (12, 20), (16, 19), (16, 8), (20, 8), (20, 12)): f.dot(x, y, "gold", 5); f.dot(x + 1, y, "gold", 4)
    f.g([(5, 22), (19, 22)], "gold", 4, 1.8); f.g([(3, 3), (6, 1)], "gold", 4, 2); f.g([(21, 3), (18, 1)], "gold", 4, 2)
IK["jub1"] = _jubah("grey", "blue", "blue"); IK["jub2"] = _jubah("fur_boar", "bone", "bark", _zirah, 1); IK["jub3"] = _jubah("teal", "white", "gold", _roh)
IK["jub4"] = _jubah("white", "gold", "cloth_r", _abadi); IK["jub5"] = _jubah("malam2", "gold", "gold", _sembilan)
# ---------------------------------------------------------------- jimat
@ik
def jim1(f):
    f.b([(6, 5), (18, 5), (18, 21), (6, 21)], "gold", 3.6); f.g([(12, 1), (12, 5)], "cloth_r", 4, 2); f.b([(12, 8), (16, 12), (12, 16), (8, 12)], "cloth_r", 3); f.dot(12, 12, "gold", 5); f.g([(9, 19), (15, 19)], "cloth_r", 3); f.g([(10, 21), (9, 23)], "cloth_r", 4); f.g([(14, 21), (15, 23)], "cloth_r", 4)
@ik
def jim2(f):
    f.g([(4, 1), (12, 6), (20, 1)], "cloth_r", 4, 1.4); m = f.bola(12, 13, 7.6, "giok", 3.6); f.a[np.hypot(f.X - 12, f.Y - 13) < 2.4] = False; f.cincin(12, 13, 2.8, "giok", 1); f.cincin(12, 13, 5.2, "giok", 5, jeda=3)
    f.g([(12, 21), (12, 23)], "gold", 4, 2.6)
@ik
def jim3(f):
    f.b([(8, 5), (12, 3), (16, 5), (18, 13), (21, 18), (3, 18), (6, 13)], "purple", 3.2, True); f.g([(3, 18), (21, 18)], "gold", 4, 2.4); f.bola(12, 21, 2, "gold", 4); f.cincin(12, 2.5, 1.8, "gold", 4); f.g([(6, 13), (18, 13)], "gold", 4); f.bola(12, 9, 2, "wind", 4); f.g([(9, 7), (8, 11)], "purple", 5, 1.4)
@ik
def jim4(f):
    f.bola(12, 12, 10.8, "gold", 3); f.bola(12, 12, 8, "malam2", 2.4, k=.8)
    for x, y in ((8, 7), (16, 7), (7, 16), (17, 16)): f.dot(x, y, "white", 5)
    f.b([(12, 5), (14, 12), (10, 12)], "cloth_r", 4); f.b([(10, 12), (14, 12), (12, 19)], "white", 4); f.dot(12, 12, "gold", 5)
# ---------------------------------------------------------------- khusus
def _bendera(kain, ujung, hias, ekor):
    def g(f):
        f.g([(5, 3), (5, 23)], "wood", 3, 2.2); f.bola(5, 2.5, 1.8, ujung, 4)
        f.b([(6, 4), (21, 5), (19, 10), (21, 16), (6, 15)] if not ekor else [(6, 3), (22, 3), (22, 19), (18, 16), (14, 20), (10, 16), (6, 19)], kain, 3); hias(f)
    return g
def _formasi(f): f.cincin(13, 10, 3.6, "gold", 4); f.b([(13, 7), (16, 12), (10, 12)], "gold", 4); f.dot(13, 10, "qi", 5)
def _perang(f): f.b([(9, 7), (13, 9), (14, 5), (15, 9), (19, 7), (17, 13), (11, 13)], "gold", 4); f.g([(6, 5), (22, 5)], "gold", 3)
IK["formasi"] = _bendera("blue", "qi", _formasi, False); IK["panji"] = _bendera("cloth_r", "gold", _perang, True)
@ik
def benih_jiwa(f):
    f.sinar(12, 12, 12, (255, 200, 240), .5)
    for a, b, v in ((2, 13, 3.6), (22, 13, 4), (5, 7, 4.2), (19, 7, 4.6)): f.b([(12, 20), ((12 + a) / 2 - 2, (18 + b) / 2 - 3), (a, b, 1), ((12 + a) / 2 + 3, (22 + b) / 2 + 1)], "mawar", v, True)
    f.b([(12, 3, 1), (16, 9), (15, 17), (12, 20), (9, 17), (8, 9)], "gold", 4, True); f.g([(12, 6), (12, 17)], "white", 5, 1.6); f.kil((4, 5), (20, 4)); f.g([(5, 21), (12, 22), (19, 21)], "daun", 3, 2.4)
@ik
def cincin(f):
    for x, y, rp in ((8, 14, "giok"), (16, 14, "giok")):
        q = np.hypot(f.X - x, f.Y - y); f.isi((q < 7) & (q > 3.6), rp, 3.6 if x < 12 else 3.0, 1.6, 2)
    f.b([(8, 5), (10, 7), (8, 9), (6, 7)], "cloth_r", 4); f.b([(16, 5), (18, 7), (16, 9), (14, 7)], "cloth_r", 4); f.g([(11, 11), (12, 14), (11, 18)], "giok", 4, 2.6); f.kil((12, 2))
@ik
def token(f):
    f.g([(12, 0), (12, 4)], "cloth_r", 4, 2); f.b([(5, 6), (12, 2), (19, 6), (19, 17), (12, 21), (5, 17)], "wood", 3.2); f.b([(8, 8), (12, 6), (16, 8), (16, 15), (12, 18), (8, 15)], "gold", 3.2, k=.8)
    f.b([(9, 14), (12, 9), (15, 14)], "teal", 3); f.g([(9, 15), (12, 14), (15, 15)], "white", 5); f.g([(10, 21), (10, 23)], "cloth_r", 3); f.g([(14, 21), (14, 23)], "cloth_r", 3)


# ---------------------------------------------------------------- dua puluh pil terobosan: bola + lambang yang sesuai namanya
def _pil(n, rp, lambang, luar=None):
    def g(f):
        if luar: luar(f)
        f.bola(12, 12, 8, rp, 3.0); f.dot(8, 7, "white", 5); f.dot(9, 7, "white", 5); f.dot(8, 8, "white", 5)
        lambang(f)
    IK["p_r%d" % n if isinstance(n, int) else n] = g
def _g(*gs): return lambda f: [f.g(p, r, v, w) for p, r, v, w in gs]
def _b(*bs): return lambda f: [f.b(p, r, v, k=.8) for p, r, v in bs]
def _sinar(n, rp, v=4, r=11.4):
    def g(f):
        for i in range(n):
            a = i * 2 * np.pi / n - np.pi / 2; f.g([(12 + np.cos(a) * 7, 12 + np.sin(a) * 7), (12 + np.cos(a) * r, 12 + np.sin(a) * r)], rp, v, 2.4, 1)
    return g
def _ring(rp, v=4, **q): return lambda f: f.cincin(12, 12, 10.4, rp, v, .8, **q)
def _titik(n, r, rp, v=5, x=12, y=12, b=1.0):
    def g(f):
        for i in range(n):
            a, c = x + np.cos(i * 6.2832 / n - 1.57) * r, y + np.sin(i * 6.2832 / n - 1.57) * r
            f.bola(a, c, b, rp, v, k=.5) if b > 1 else f.rect(round(a - .5), round(c - .5), 2, 2, rp, v)
    return g
def _dua(*fs): return lambda f: [q(f) for q in fs]
_pil(7, "bone", _g(([(9, 15), (15, 9)], "cloth_r", 3, 2.6), ([(8, 14), (10, 16)], "cloth_r", 3, 2), ([(14, 8), (16, 10)], "cloth_r", 3, 2)))                          # sumsum
_pil(8, "qi", _b(([(12, 6), (15, 12), (14, 16), (10, 16), (9, 12)], "white", 4)))                                                                                          # embun
_pil(9, "gold", _dua(_b(([(9, 11), (15, 11), (17, 17), (7, 17)], "madu", 2)), lambda f: f.bola(12, 9, 2.2, "madu", 2)))                                                       # tubuh emas
_pil(10, "wind", _g(([(6, 11), (13, 11), (15, 8), (12, 7)], "teal", 1, 1.4), ([(7, 14), (17, 14), (18, 17), (15, 17)], "teal", 1, 1.4)), lambda f: f.g([(1, 18), (6, 21), (15, 22)], "wind", 4, 1.6))  # napas
_pil(11, "cloth_r", _dua(_b(([(12, 7), (15, 13), (12, 17), (9, 13)], "merah", 1)), _b(([(8, 4), (9, 0), (11, 2), (12, -1), (13, 2), (15, 0), (16, 4)], "gold", 4))))                # darah raja
_pil(12, "purple", _b(([(6, 15), (6, 9), (9, 12), (12, 7), (15, 12), (18, 9), (18, 15)], "gold", 4)), _ring("gold", 3))                                                     # mahkota kaisar
_pil(13, "peach", lambda f: (f.bola(12, 12, 4.6, "madu", 4), f.g([(14, 10), (11, 10), (10, 13), (13, 14)], "cloth_r", 3, 1.6), f.dot(13, 11, "black", 0)))                    # janin suci
_pil(14, "white", _g(([(8, 8), (16, 16)], "grey", 2, 2), ([(16, 8), (8, 16)], "grey", 2, 2)), _titik(4, 10, "bone", 4, b=1.8))                                                # tulang suci
_pil(15, "giok", _b(([(12, 6), (15, 10), (15, 16), (9, 16), (9, 10)], "bone", 4), ([(11.4, 6), (12.6, 6), (12.6, 16), (11.4, 16)], "bone", 2)), _sinar(8, "giok", 4))           # ikrar: telapak bertemu
_pil(16, "malam2", _titik(9, 5.4, "gold", 5, b=1.0), _ring("gold", 4))                                                                                                     # sembilan takhta
_pil(17, "fire", _dua(_b(([(4, 14), (20, 14), (18, 18), (12, 20), (6, 18)], "merah", 1)), _g(([(5, 14), (19, 14)], "gold", 5, 1.2))), _sinar(12, "gold", 4))                      # matahari terbit
_pil(18, "daun", _dua(_b(([(12, 9), (15, 13), (12, 17), (9, 13)], "brown", 3)), _g(([(12, 9), (12, 5), (15, 4)], "daun", 5, 1.4))), lambda f: f.b([(13, 4), (17, 0), (20, 2), (17, 5)], "daun", 4, True))  # biji dao
_pil(19, "black", _g(([(5, 9), (12, 6), (18, 11), (8, 14), (13, 18), (18, 15)], "gold", 5, 1.2)), lambda f: f.g([(18, 15), (22, 18), (20, 23)], "gold", 4))                      # benang dao
def _musim(f):
    d = f.X - 12, f.Y - 12
    m = np.hypot(*d) < 7
    for (a, b), rp in {(0, 0): "daun", (1, 0): "fire", (1, 1): "madu", (0, 1): "ice"}.items(): f.put(m & ((d[0] >= 0) == bool(a)) & ((d[1] >= 0) == bool(b)), rp, 3 + ((d[0] + d[1]) < -5))
    f.dot(8, 8, "white", 5); f.g([(12, 5), (12, 19)], "white", 5); f.g([(5, 12), (19, 12)], "white", 5)
_pil(20, "grey", _musim)
_pil(21, "smoke", lambda f: f.cincin(12, 12, 4, "white", 5, .7, jeda=1), lambda f: f.cincin(12, 12, 10.4, "smoke", 4, .7, jeda=5))                                           # nama yang belum lahir: lingkar kosong
_pil(22, "madu", _b(([(12, 5), (14, 10), (12, 13), (10, 10)], "fire", 5), ([(9, 14), (15, 14), (14, 18), (10, 18)], "cloth_r", 2)), _sinar(3, "gold", 5))                       # doa pertama: lilin
_pil(23, "ice", _b(([(8, 6), (16, 6), (16, 12), (18, 13), (18, 17), (6, 17), (6, 13), (8, 12)], "gold", 4), ([(10, 8), (14, 8), (14, 13), (10, 13)], "cloth_r", 3)), lambda f: f.b([(0, 19), (5, 16), (12, 19), (19, 16), (24, 19), (18, 23), (6, 23)], "white", 4.4, True))  # kursi langit
def _star(x, y, r, rp="gold", v=4): return lambda f: f.b([(x + np.cos(i * .6283 - 1.57) * (r if i % 2 == 0 else r * .42), y + np.sin(i * .6283 - 1.57) * (r if i % 2 == 0 else r * .42)) for i in range(10)], rp, v, k=.6)
_pil(24, "malam2", _star(12, 12, 6), lambda f: (f.g([(2, 7), (7, 2), (16, 1)], "gold", 4, 1.6), _star(20, 4, 3.4)(f), f.g([(22, 15), (18, 21), (10, 23)], "gold", 3, 1.4)))      # pemindah bintang
def _petak(f):
    for i in range(9): f.rect(8 + i % 3 * 3, 8 + i // 3 * 3, 2, 2, ("daun", "ice", "gold", "madu", "white", "wind", "cloth_r", "purple", "qi")[i], 4)
_pil(25, "teal", _petak, lambda f: (_ring("gold", 4)(f), _titik(4, 10.4, "cloth_r", 4, b=1.6)(f)))                                                                              # sembilan provinsi
def _asal(f):
    d = np.hypot(f.X - 12, f.Y - 12); m = d < 7; a = np.arctan2(f.Y - 12, f.X - 12) + d * .35
    f.put(m & (np.sin(a) > 0), "white", 5); f.put(m & (np.sin(a) <= 0), "black", 1); f.bola(12, 12, 1.6, "gold", 5, k=0)
_pil(26, "gold", _asal, _dua(_sinar(8, "white", 5), _ring("gold", 5)))                                                                                                   # asal mula

_pil("p_hampa", "ice", lambda f: (f.bola(12, 12, 4.4, "black", .6, k=0), f.g([(9, 9), (12, 12), (15, 15)], "ice", 5, 1.2)), _ring("purple", 4, jeda=3))                      # bulatan es berlubang hampa
_pil("p_abadi", "fire", _dua(_b(([(4, 14), (20, 14), (18, 18), (12, 20), (6, 18)], "malam2", 1)), _g(([(5, 14), (19, 14)], "white", 5, 1.2))), _sinar(7, "madu", 5))              # fajar terakhir di atas malam


def ids():
    t = (Path(__file__).resolve().parent.parent / "game/logic/sekte/data/barang.gd").read_text("utf8")
    return [n for n in re.findall(r'"(\w+)": \["', t[:t.index("const LAMA")]) if n[:3] not in ("gol", "tom", "pal", "kip", "bus", "bel", "kec") or not n[3:].isdigit()] + ["p_hampa", "p_abadi"]      # senjata lain: senjata_gambar.py


def buat(n):
    f = I(); IK[n](f)
    return Image.fromarray(np.dstack([f.px, f.a.astype(np.uint8) * 255]), "RGBA")


if __name__ == "__main__":
    semua = ids()
    assert set(semua) == set(IK), set(semua) ^ set(IK)
    arg = sys.argv[1:]
    if arg[:1] == ["--lembar"]:
        im = Image.new("RGB", (12 * 78, (len(semua) + 11) // 12 * 78), (58, 60, 78))
        for i, n in enumerate(semua):
            q = buat(n).resize((72, 72), 0); im.paste(q, (i % 12 * 78 + 3, i // 12 * 78 + 3), q)
        im.save(arg[1])
    else:
        for n in arg or semua: buat(n).save(ART / ("ikon_%s.png" % n), optimize=True)
        print(len(arg or semua), "ikon")
