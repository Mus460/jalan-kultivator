"""Seni surga, Heavenly Court: putih, bersih, luas. python tools/peta_surga.py [nama ...] -> PNG ke game/art
Meminjam alat peta_langit.py (medan) dan benua_satwa.py (kerangka makhluk). Sengaja tidak ada satu pun tempat duduk di sini."""
import math
import sys
import numpy as np
import peta_langit as P
import benua_satwa as B
from palette import ART, RAMP, _r

RAMP.update({k: _r(v) for k, v in {
    "suci":   "6c7696 a6b0c8 cfd6e4 e7ebf3 f7f8fc ffffff",
    "padi":   "86a09e a8c2b6 c8dccc deeedd eef8ec fcfffa",
    "bening": "4c74a0 7ba8cc a9d2e6 cfebf2 ecfafa ffffff",
    "kudus":  "8c5a34 c08a3c e6b852 f8da84 fff0b8 fffce8",
}.items()})
E, M, C, S, TAU = P.E, B.M, P.C, P.S, math.tau
M.NAMES[:] = list(RAMP)
M.LUT = np.array([RAMP[n] for n in M.NAMES], np.uint8)
soft, noise, ganti, strip = P.soft, P.noise, P.ganti, P.strip
SUCI = dict(marmer="suci", rumput="padi", kelopak="suci", perak="suci", awan="suci", gold="kudus", genteng="bening", emas="kudus", benang="bening", path="suci", stone="suci", redwood="suci", bark="suci")


# ================================================================ medan
def lempeng(seed, rp, n=9):      # lempeng lebar tanpa retak
    c, _ = P.slab(n, seed, rp, nat=1.1, tone=(1, 1, 1, 2))
    return c


def g_koyak():      # lantai biru bening: langit terlihat di bawahnya
    c = C(S, S)
    E.base(c, 61, [soft("bening", 3, 2, .4), RAMP["bening"][3], soft("bening", 3, 4, .5)], [.3, .74], 6)
    E.sprinkle(c, 62, 8, lambda x, y, r: E.wput(c, x, y, "suci", 5))
    return c


def ground():
    path = C(S, S); path.blit(paving(), 0, 0)
    return strip([lempeng(5, "suci", 7), P.g_rumput(), P.g_taman(), lempeng(6, "bening", 7), lempeng(51, "suci"), g_koyak(), path, P.g_awan(), lempeng(8, "suci"), P.g_jembatan(), g_koyak(), P.g_ilalang()])


def paving():
    """Ubin 32 px tanpa noda; garis emas tipis hanya di persilangan."""
    w, q = 256, 32
    c = C(w, w)
    c.px[:] = (226, 234, 253); c.a[:] = True      # sedikit biru: cahaya siang yang hangat membuatnya putih
    X, Y = c.X % q, c.Y % q
    c.px[(X == 1) | (Y == 1)] = RAMP["suci"][5]
    c.px[(X == 0) | (Y == 0)] = soft("suci", 3, 2, .6)
    a, b = (c.X + 8) % q - 8, (c.Y + 8) % q - 8
    d = np.abs(a) + np.abs(b)
    c.put(d < 4, "kudus", np.where(a + b < 0, 4, 3)); c.put(d == 4, "suci", 2)
    kilap = ((c.X + c.Y * 2) % 128 < 5) & (X > 3) & (Y > 3)      # kilap lantai yang baru dipel
    c.px[kilap] = RAMP["suci"][5]
    return c


def emblem():       # lingkaran kosong: di tempat lain ada lambang, di sini tidak ada
    w, h = 176, 132
    c = C(w, h)
    r = np.hypot(c.X + .5 - w / 2, (c.Y + .5 - h / 2) * w / h)
    for r0, r1, rp, i in ((0, 86, "suci", 4), (82, 86, "suci", 2), (78, 81, "kudus", 3), (56, 58, "kudus", 3), (54, 56, "suci", 3)): c.put((r >= r0) & (r < r1), rp, i)
    return c


def cliff():
    with ganti(volcano="bening", lava="kudus"): return E.cliff()


def tree_dead():    # pohon gundul yang dipangkas licin
    out = []
    for i in range(3):
        rng = np.random.default_rng(40 + i); c = C(40, 48)
        E.trunk(c, 20, 20, 46, 4, 5, rng, "suci")
        for a, l in ((-2.4, 11), (-1.57, 13), (-.75, 11)): E.branch(c, 20, 25, a, l, 3, rng, "suci")
        out.append(c.outline())
    return strip(out)


def rock():         # batu bulat bersusun, dipoles
    out = []
    for i in range(3):
        c = C(24, 20)
        for x, y, rx, ry in (((12, 15, 8, 4), (12, 9, 5.4, 3.4), (12, 4.6, 3, 2.4)), ((9, 13, 7, 5.4), (17, 15.6, 4.6, 3.2)), ((12, 14, 9, 4.6), (13, 7.6, 5, 3.6)))[i]:
            d = ((c.X + .5 - x) / rx) ** 2 + ((c.Y + .5 - y) / ry) ** 2
            c.put(d < 1, "suci", np.clip(4.8 - (c.Y - y) / ry * 1.3 - (c.X - x) / rx * .8, 2, 5)); c.put((d < 1) & (d > .78) & (c.Y > y), "suci", 2)
        out.append(c.outline())
    return strip(out)


# ================================================================ bangunan
def b_surga_gerbang():
    """Pintu masuk tanpa daun pintu: siapa pun boleh naik, tidak ada yang bilang soal pulang."""
    c = C(176, 136)
    for x, y in ((12, 52), (50, 36), (114, 36), (152, 52)): P.pilar_utuh(c, x, y, 134, 12); P.kepala(c, x, y - 4, 12)
    for x, y, w, h in ((44, 26, 88, 12), (8, 44, 42, 8), (126, 44, 42, 8), (52, 46, 72, 6)):
        c.rect(x, y, w, h, "suci", 3); c.rect(x, y, w, 2, "suci", 5); c.rect(x, y + h - 1, w, 1, "suci", 2); c.rect(x, y + h // 2, w, 1, "kudus", 3)
    E.roof(c, 88, 8, 30, 38, 54, 7, rp="bening", rows=4.5)
    for x in (29, 147): E.roof(c, x, 30, 46, 14, 27, 5, rp="bening", rows=3.5)
    r = np.hypot(c.X + .5 - 88, c.Y + .5 - 44)      # cakram kosong
    c.put(r < 14, "kudus", np.where(c.X + c.Y < 130, 4, 2)); c.put(r < 11, "suci", 5); c.put((r < 11) & (r > 9.6), "kudus", 1)
    return c.outline()


def balai(w, h, tingkat):
    """Balai bertingkat: tiang rapat dan dinding cahaya, tanpa pintu. tingkat = [(alas, setengah lebar, setengah atap)]"""
    c = C(w, h); m = w // 2
    E.plinth(c, 8, h - 17, w - 16, 15)
    for yb, hw, rw in tingkat:
        yt = yb - 30
        c.rect(m - hw, yt, hw * 2, 30, "bening", 3)
        c.put((c.X >= m - hw) & (c.X < m + hw) & (c.Y >= yt + 4) & (c.Y < yb), "bening", np.clip(3 + (c.Y - yt) / 14, 3, 5))      # pijar putih dari dalam
        E.under(c, m - hw, yt, hw * 2, 5)
        n = max(2, hw * 2 // 17)
        for j in range(n + 1): E.column(c, int(round(m - hw + (hw * 2 - 5) * j / n)), yt, yb, 5, "suci")
        c.rect(m - hw - 3, yb - 1, hw * 2 + 6, 2, "kudus", 3)
    for i, (yb, hw, rw) in enumerate(tingkat): E.roof(c, m, yb - 50, yb - 28, hw - 5, rw, 7, rp="suci", ridge=i == len(tingkat) - 1, rows=4.5); c.rect(m - rw + 6, yb - 29, rw * 2 - 12, 1, "kudus", 3)
    E.stairs(c, m - 14, h - 15, 28, 6)
    return c


def b_surga_balai(): return balai(192, 136, [(119, 78, 92), (79, 46, 62)]).outline()


def b_surga_arsip():
    c = balai(112, 152, [(135, 36, 50), (99, 28, 42), (63, 20, 34)])
    c.rect(54, 6, 4, 10, "kudus", 3); c.rect(55, 1, 2, 6, "kudus", 5)
    return c.outline()


def b_surga_pilar():
    c = C(24, 88)
    P.pilar_utuh(c, 7, 8, 86, 10); P.kepala(c, 7, 4, 10)
    return c.outline()


def orang_pilar(kain, rambut, gaya):
    """Pilar yang ternyata orang: berdiri menahan langit terlalu lama sampai kakinya jadi batu."""
    def f(c, _f):
        b = "suci"
        c.tube([(12, 2), (12, 12)], [5, 3], "bening", line=1, top=5, glow=True)
        c.poly([(5, 55), (7, 50), (17, 50), (19, 55)], b, top=4)
        c.poly([(8, 28), (16, 28), (18, 51), (6, 51)], b, top=4)      # jubah membatu
        for k in (9, 12, 15): c.seg((k, 36), (k + (k - 12) * .4, 50), b, 2)
        c.poly([(7.6, 25), (16.4, 25), (16, 36), (8, 36)], kain, top=4, line=0)
        for k in range(9): c.px([(7 + k + (k % 2), 36 + k % 3)], b, 4)
        c.poly([(8, 32), (16, 32), (16, 34), (8, 34)], "kudus", top=4, line=0)
        for s in (-1, 1):      # dua tangan ke atas
            e = (12 + s * 7, 20) if gaya != 1 or s < 0 else (12 + s * 6, 27)
            t = (12 + s * 3.4, 11) if gaya != 1 or s < 0 else (12 + s * 3, 24)
            c.tube([(12 + s * 3.6, 26), e], [2, 1.7], kain, line=1); c.tube([e, t], [1.7, 1.2], b if gaya == 2 else "skin", line=1)
        c.ell(12, 20.4, 3.8, 4, "skin" if gaya != 2 else b, line=1); c.poly([(8, 20), (8, 16.6), (12, 14.6), (16, 16.6), (16, 20), (14, 18), (10, 18)], rambut, top=4, line=0)
        c.px([(10, 21), (11, 21), (13, 21), (14, 21)], "skin" if gaya != 2 else b, 1)      # terpejam
        if gaya == 0: c.tube([(12, 23.6), (12, 28)], [1.8, .5], rambut, line=1)
    return f


def b_surga_mimbar():
    """Tempat Yun Cang berdiri: panggung, lingkar langit, dan dua bekas telapak kaki. Tidak ada kursinya."""
    c = C(176, 152)
    r, a = np.hypot(c.X + .5 - 88, c.Y + .5 - 62), np.arctan2(c.Y + .5 - 62, c.X + .5 - 88)
    c.put(r < 58, "bening", np.clip(4.6 - r / 26 + (noise(176, 152, 9, 3) - .5), 2, 5))
    for r0, r1, i in ((55, 60, 3), (58, 60, 1), (55, 56.4, 5), (38, 39.4, 4)): c.put((r >= r0) & (r < r1), "kudus", i)
    for k in range(9): q = k * TAU / 9 - math.pi / 2; d = np.hypot(c.X + .5 - 88 - math.cos(q) * 47, c.Y + .5 - 62 - math.sin(q) * 47); c.put(d < 4.4, "suci", 5); c.put((d < 4.4) & (d > 3.2), "kudus", 2)
    for x, y, w, h in ((30, 116, 116, 14), (16, 126, 144, 14), (4, 137, 168, 14)): E.plinth(c, x, y, w, h); c.rect(x, y + 2, w, 1, "kudus", 3)
    E.stairs(c, 72, 118, 32, 16)
    for x in (12, 154): P.pilar_utuh(c, x, 60, 140, 10); P.kepala(c, x, 56, 10)
    c.outline()
    for x in (82, 91): c.rect(x, 112, 4, 2, "suci", 1); c.rect(x, 110, 3, 1, "suci", 1)
    return c


def b_surga_timbangan():
    """Timbangan jasa: dua piring selalu setara, karena tidak pernah ada yang ditaruh di atasnya."""
    c = C(72, 80)
    E.plinth(c, 18, 68, 36, 10); P.pilar_utuh(c, 32, 22, 70, 8)
    c.rect(6, 18, 60, 3, "kudus", 3); c.rect(6, 18, 60, 1, "kudus", 5); c.put(np.hypot(c.X + .5 - 36, c.Y + .5 - 14) < 6, "kudus", np.where(c.X + c.Y < 49, 5, 3))
    for x in (12, 60):
        for s in (-7, 7): c.line(x, 20, x + s, 44, "kudus", 2)
        m = ((c.X + .5 - x) / 10) ** 2 + ((c.Y + .5 - 44) / 6) ** 2; c.put((m < 1) & (c.Y >= 44), "kudus", 3); c.rect(x - 10, 43, 20, 2, "kudus", 5)
    return c.outline()


ENV = {"ground": (768, 64), "paving": (256, 256), "emblem": (176, 132), "cliff": (128, 96), "tree_oak": (144, 56), "tree_peach": (144, 56), "tree_pine": (120, 60), "tree_snowpine": (120, 60), "tree_dead": (120, 48),
       "tree_bamboo": (96, 56), "rock": (72, 20), "tuft": (48, 12), "reed": (24, 18), "lotus": (16, 16), "flame": (16, 16), "lantern": (16, 32), "crystal": (24, 36)}
GEDUNG = (b_surga_gerbang, b_surga_balai, b_surga_arsip, b_surga_pilar, b_surga_mimbar, b_surga_timbangan)


# ================================================================ penghuni
B.orang("prajurit_langit", dict(robe="suci", trim="kudus", sash="blue", hair="hair", head=B.TOPENG, rib="blue", steel="bolt", boot="suci", sheath=False))


@B.satwa(48, 42)
def singa_giok(c, f): B.singa_batu(c, f, "giok2", "white", ("bolt", 5))


@B.satwa(44, 40)
def burung_fajar(c, f):
    def ekor(c, x, y, f):
        for q in range(4): c.tube([(x + 2, y), (x - 5, y + (q - 1) * 2), (x - 12 + q, y + 2 + q * 3.4 + math.sin(f * 1.6 + q))], [2, 1.6, .5], ("bara2", "gold", "peach", "bara2")[q], line=1, top=5); c.px([(x - 12 + q, y + 2 + q * 3.4 + math.sin(f * 1.6 + q))], "blue", 4)
    B.burung(c, f, dict(F="gold", S="peach", ujung="bara2", B="white", L="gold", pusat=(21, 18), besar=1.25, leher=6, paruh=4, P="cloth_r", K="cloth_r", ekor=ekor, mata=("black", 0),
                        jambul=lambda c, x, y, f: [c.tube([(x - 1, y - 2), (x - 4 - q, y - 6 + q * 2)], [1, .5], "bara2", line=1, top=5) for q in range(3)]))


@B.satwa(30, 40)
def juru_catat(c, f):
    def kepala(c, x, y, f):
        c.ell(x + .6, y, 3.8, 4.2, "skin", line=1); c.poly([(x - 4, y - 1), (x - 4, y - 6), (x + 4.6, y - 6), (x + 4.6, y - 2)], "black", top=4); c.seg((x - 9, y - 4), (x + 10, y - 4), "black", 3)
        c.px([(x + 1, y), (x + 3, y)], "black", 0); c.seg((x + 1, y + 2.6), (x + 3, y + 2.6), "skin", 1)
    def gulungan(c, x, y, f):
        a = math.sin(f * 1.5)
        c.poly([(x + 5, y + 5), (x + 12, y + 4), (x + 12, y + 14), (x + 9 + a, y + 21), (x + 3 + a, y + 21), (x + 5, y + 14)], "kertas", idx=np.where(c.X < x + 9, 5, 4))
        for q in range(5): c.seg((x + 6, y + 7 + q * 2.4), (x + 10, y + 6.6 + q * 2.4), "tinta", 2)
        c.tube([(x + 4.6, y + 5), (x + 12.4, y + 4)], 1.2, "kudus", line=1)
    B.hantu(c, f, dict(F="suci", T="blue", pusat=(12, 13), panjang=20, lebar=5, kepala=kepala, badan=gulungan))


@B.satwa(52, 44)
def qilin_langit(c, f): B.qilin(c, f, "suci", "kudus", "bolt")


MAKHLUK = ("prajurit_langit", "singa_giok", "burung_fajar", "juru_catat", "qilin_langit")


def main(names):
    with ganti(**SUCI):
        for n, sz in ENV.items():
            if names and n not in names: continue
            im = globals().get(n, getattr(P, n, None))().rgba()
            assert im.size == sz, (n, im.size)
            im.save(ART / f"{n}_surga.png")
        for f in GEDUNG:
            if not names or f.__name__ in names: f().rgba().save(ART / f"{f.__name__}.png")
    for i, a in enumerate((("teal", "white", 0), ("peach", "hair", 1), ("suci", "suci", 2), ("rimba2", "grey", 3))):
        if not names or f"b_surga_orang{i + 1}" in names: M.sheet(f"b_surga_orang{i + 1}", 24, 56, 1, orang_pilar(*a))
    B.buat([n for n in MAKHLUK if not names or n in names] or ["-"])


if __name__ == "__main__":
    main(sys.argv[1:])
