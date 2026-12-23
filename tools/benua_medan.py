"""Medan benua: ubin tanah, tebing, pelataran, pohon, batu, dan rumput tiap provinsi. python tools/benua_medan.py [--lihat lembar.png] [tema ...]
Bentuk dipinjam dari pembuat gambar pulau dengan palet provinsi, lalu diberi ciri sendiri. Arti tiap kolom ground tetap (rumput tetap rumput),
karena dua bioma bercampur di batas daerah. Tema pasir memakai tools/peta_pasir.py."""
import math
import sys
import numpy as np
from PIL import Image
import palette
from palette import ART, RAMP

RAMP.update({k: palette._r(v) for k, v in {
    # Iron Spine: besi, karat, cemara gelap
    "gu_rumput": "26282c 414238 636144 878058 a99f6c d0c491", "gu_hutan": "161f26 26343a 384a44 4d6049 6d7b56 9aa274", "gu_batu": "1c1e2e 30364a 4c5468 6c7588 929ba7 c8cdcc",
    "gu_karat": "33141c 5f2822 8f4226 bd6530 de9450 f5cd8e", "gu_cemara": "0d1a26 152d38 204448 315c54 527e64 86a686",
    # Stargaze Highlands: senja biru ungu, bintang emas
    "bi_rumput": "241f48 383162 514a82 6d679e 9691c0 d0cce8", "bi_hutan": "191a3c 27284f 38396a 4c4e86 7072a8 a4a8d2", "bi_batu": "141430 25264c 3b3d6a 575a8a 8084ae babeda",
    "bi_perak": "1a2a4a 2c4868 487090 70a0b4 a4ccd4 e6f8f6", "bi_wisteria": "2b1c58 50378c 7a5abe a688e0 cdb8f4 f2e8ff", "bi_pinus": "101a40 1a3058 284c72 3f6e8c 659aa8 a2cccc", "bi_putih": "2c2e5c 565a92 8c92c2 bcc4e2 e2e8f6 ffffff",
    # Imperial Heartland: gandum, ginkgo, bata krem
    "pa_rumput": "2f3a22 52602a 808836 abaa48 d0c868 f0e6a0", "pa_hutan": "2b2b20 4a4426 6e622e 93803a b79e4e dcc67c", "pa_ginkgo": "58281c 96551e cc8622 eeb636 fbdc66 fff6ba", "pa_mapel": "48122a 80202e b83830 de623a f39a56 fdd092",
    "pa_saru": "13282a 1d4034 2e5a3e 47764a 6e9858 a6c07e", "pa_bata": "58443e 846a5a ac8f74 cdb396 e4d0b2 f8edd4", "pa_loess": "482a2a 744838 9e6e4a c4965f e0ba82 f6deb0",
    # Cloudrest: hijau berembun, batu pucat
    "aw_rumput": "1c3a3e 2c5a56 44806c 66a684 96c8a4 d6f0cc", "aw_hutan": "15303a 20494e 316662 4a8874 74aa90 aed4b4", "aw_batu": "343e5c 566480 8090a4 a8b7c2 cfdbdc f6fbf6", "aw_pinus": "11302e 1b4a40 2a6a52 428a66 6cac7e aad4a0",
    "aw_bunga": "64467a a06e9c d29cba f2c6d4 fde4e8 ffffff",
    # Thousand Beast Wilds: zamrud tua
    "ri_rumput": "0e2620 173e28 24602e 387a36 5e9c40 a4cc5e", "ri_hutan": "0a1a1c 102c26 1a4230 285a38 447a42 7ca656", "ri_batu": "141e22 263638 3e5050 5a6e64 82967c b6c6a2", "ri_bunga": "4c0e2c 8c1c30 cc3a30 f06c3c fcaa58 ffe49c", "ri_daun": "0c2822 16482e 22683a 38883e 64aa46 aad464",
    # Crimson Basin: abu, obsidian, bara
    "ap_abu": "1a0f18 301e28 4a3038 674647 8c6660 bc9a88", "ap_rumput": "2a1018 501e20 7c3428 a85434 ce7e4a eeb67c", "ap_hutan": "200c18 3c161e 5e242a 803a3a a65c50 d0907a", "ap_obsidian": "0b0916 181424 2b2536 453c4c 6a6070 aa9eb0", "ap_krimson": "34081e 681024 a01c28 d03a2c f07040 fdb46c",
    "ap_arang": "0c0914 1a131e 2c2028 42303a 62464c 906c68",
    # Jade River: hijau muda, karst, dedalu
    "ba_rumput": "1a3a28 2c5e36 4a8642 72ac4c a4ce66 dcf09e", "ba_hutan": "16342c 225440 34744c 4e9458 7ab66e b6da9a", "ba_batu": "364244 586a6a 84958c aebcac d2dcc8 f8faea", "ba_dedalu": "1e4028 38682e 5e9038 8cb84a bcdc70 eaf8ae", "ba_bambu": "14302a 1e5a3c 30824a 52ac58 8cd274 d6f6a6",
}.items()})
import make_env as E          # noqa: E402
import peta_kabut as K        # noqa: E402
import peta_langit as A       # noqa: E402
import peta_lentera as T      # noqa: E402
import peta_pasir as D        # noqa: E402
import peta_puncak as P       # noqa: E402
from make_env import C, S, facets, noise, soft, sprinkle, strip, wput      # noqa: E402

ganti = P.ganti
UKURAN = {"ground": (768, 64), "cliff": (128, 96), "paving": (256, 256), "tree_oak": (144, 56), "tree_peach": (144, 56), "tree_pine": (120, 60), "tree_snowpine": (120, 60), "tree_bamboo": (96, 56), "tree_dead": (120, 48),
          "rock": (72, 20), "tuft": (48, 12), "reed": (24, 18), "lantern": (16, 32)}


# ---------------------------------------------------------------- tanah
def bintik(c, seed, n, *titik):
    """Taburan bentuk kecil: titik = (dx, dy, ramp, nada)."""
    sprinkle(c, seed, n, lambda x, y, r: [wput(c, x + a, y + b, rp, v) for a, b, rp, v in titik])


def bercak(c, seed, ambang, rp, i, f=0., s=5):
    """Bercak ramp lain dengan tepi satu nada lebih gelap."""
    n = noise(S, S, s, seed) * .85 + noise(S, S, 1.5, seed + 1) * .15
    c.px[n > ambang - .03] = soft(rp, i, i - 1, .6); c.px[n > ambang] = soft(rp, i, i + 1, f); c.px[n > ambang + .07] = soft(rp, i, i + 1, f + .35)


def rasi(c, pts, garis, bintang):
    """Rasi bintang tertatah di batu."""
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        n = int(max(abs(x1 - x0), abs(y1 - y0)))
        for q in range(0, n, 2): wput(c, round(x0 + (x1 - x0) * q / n), round(y0 + (y1 - y0) * q / n), *garis)
    for x, y in pts:
        for a, b in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)): wput(c, x + a, y + b, bintang, 5 if a == b else 3)


BUNGA = lambda rp, pusat="gold": [(1, 0, rp, 4), (-1, 0, rp, 4), (0, 1, rp, 3), (0, -1, rp, 5), (0, 0, pusat, 4)]


def tanah(rumput, hutan, batu, abu, bambu, kayu="wood", pasir="sand"):
    with ganti(sand=pasir, grass=rumput, forest=hutan, stone=batu, ash=abu, bamboo=bambu, wood=kayu):
        g = [f() for f in E.GROUND_FN]
    return g      # kolom 6 (jalan) tidak dipakai shader: jalan digambar dari paving


def g_gunung():
    g = tanah("gu_rumput", "gu_hutan", "gu_batu", "ash", "gu_rumput")
    bercak(g[1], 901, .90, "gu_karat", 2, .1, 4); g[1].px[:] = (g[1].px * .72 + np.array(RAMP["gu_rumput"][3]) * .28).astype(np.uint8)
    bintik(g[1], 902, 6, (0, 0, "gu_batu", 5), (1, 0, "gu_batu", 4), (0, 1, "gu_batu", 2), (1, 1, "gu_batu", 1))
    bintik(g[2], 903, 12, (0, 0, "gu_karat", 3), (1, 0, "gu_karat", 2), (1, 1, "gu_hutan", 1))
    v = np.abs(noise(S, S, 7, 904) - .5) < .014      # urat bijih besi di batu
    g[4].px[v] = soft("gu_karat", 2, 3, .4); g[4].px[np.roll(v, 1, 0) & ~v] = soft("gu_batu", 2, 1, .2)
    bintik(g[4], 905, 4, (0, 0, "gu_karat", 5), (1, 0, "gu_karat", 4), (0, 1, "gu_karat", 2))
    return g


def g_salju():
    g = tanah("tundra", "tundra", "sabak", "ash", "embunbeku", pasir="path")
    g[0].px[:] = (g[0].px * .72 + np.array(RAMP["sabak"][4]) * .28).astype(np.uint8)
    g[1], g[2], g[3], g[4], g[7], g[11] = P.t_tundra(), P.t_hutan(), P.t_salju(), P.t_sabak(), P.t_dasar(), P.t_embunbeku()
    bintik(g[2], 911, 3, (0, 0, "cloth_r", 4), (1, 1, "cloth_r", 3), (2, 0, "cloth_r", 4), (1, -1, "cemara", 3))
    return g


def g_bintang():
    g = tanah("bi_rumput", "bi_hutan", "bi_batu", "ash", "bi_hutan")
    bintik(g[1], 921, 5, (0, 0, "gold", 5), (1, 0, "gold", 3), (-1, 0, "gold", 3), (0, 1, "gold", 3), (0, -1, "gold", 4))
    bintik(g[1], 922, 9, (0, 0, "bi_wisteria", 4), (0, -1, "bi_wisteria", 5), (0, 1, "bi_rumput", 1))
    bintik(g[2], 923, 10, (0, 0, "bi_perak", 5), (0, 1, "bi_hutan", 1))
    rasi(g[4], [(8, 10), (20, 18), (33, 12), (44, 26), (40, 42), (54, 52)], ("bi_perak", 3), "gold"); rasi(g[4], [(12, 50), (22, 40)], ("bi_perak", 3), "bi_perak")
    return g


def g_padang():
    g = tanah("pa_rumput", "pa_hutan", "pa_bata", "ash", "pa_rumput")
    E.blades(g[1], 931, 16, "pa_ginkgo", 3, 4)
    bintik(g[1], 932, 3, *BUNGA("cloth_r"))
    bintik(g[2], 933, 26, (0, 0, "pa_ginkgo", 4), (1, 0, "pa_ginkgo", 3), (0, -1, "pa_ginkgo", 5), (1, 1, "pa_hutan", 1))
    bintik(g[2], 934, 9, (0, 0, "pa_mapel", 4), (1, 0, "pa_mapel", 3), (1, 1, "pa_hutan", 1))
    return g


def g_awan():
    g = tanah("aw_rumput", "aw_hutan", "aw_batu", "ash", "aw_hutan")
    bintik(g[1], 941, 7, *BUNGA("snow"))
    bintik(g[1], 942, 8, (0, 0, "qi", 5), (0, 1, "aw_rumput", 2))      # embun
    bintik(g[2], 943, 8, (0, 0, "qi", 5), (0, 1, "aw_hutan", 1)); bintik(g[2], 944, 5, (0, 0, "aw_bunga", 4), (1, 0, "aw_bunga", 3))
    n = noise(S, S, 5, 945); g[4].px[n > .88] = soft("aw_rumput", 2, 3, .5); g[4].px[(n > .85) & (n <= .88)] = soft("aw_batu", 2, 1, .2)
    return g


def g_rimba():
    g = tanah("ri_rumput", "ri_hutan", "ri_batu", "ash", "ri_rumput", pasir="dirt")
    def pakis(x, y, r):
        s = r.choice([-1, 1])
        for k in range(6):
            wput(g[2], x + k * s, y - k, "ri_daun", 3 + (k > 3))
            if k % 2: wput(g[2], x + k * s + 1, y - k + 1, "ri_daun", 2); wput(g[2], x + k * s - 1, y - k - 1, "ri_daun", 4)
    sprinkle(g[2], 951, 9, pakis)
    v = np.abs(noise(S, S, 9, 952) - .5) < .016      # akar merayap
    v &= noise(S, S, 6, 958) > .45; g[2].px[np.roll(v, 1, 0)] = RAMP["ri_hutan"][1]; g[2].px[v] = soft("ri_batu", 2, 3, .3)
    for k in (1, 2): bintik(g[k], 953 + k, 3, (0, 0, "ri_bunga", 3), (1, 0, "ri_bunga", 3), (0, -1, "ri_bunga", 4), (1, -1, "bone", 5), (0, 1, "bone", 3))      # jamur
    n = noise(S, S, 4, 956); g[4].px[n > .72] = soft("ri_rumput", 2, 3, .4); g[4].px[(n > .69) & (n <= .72)] = RAMP["ri_batu"][1]
    E.blades(g[1], 957, 14, "ri_daun", 2, 5)
    return g


def g_api():
    g = tanah("ap_rumput", "ap_hutan", "ap_obsidian", "ap_abu", "ap_rumput", pasir="ap_abu")
    with ganti(sand="ap_rumput"): g[0] = E.g_sand()
    g[0].px[:] = (g[0].px * .55 + np.array(RAMP["ap_abu"][4]) * .45).astype(np.uint8)
    for k, sd in ((5, 961), (4, 962)):
        v = np.abs(noise(S, S, 8, sd) - .5) < .011; m = noise(S, S, 4, sd + 5) > .55      # retak membara
        g[k].px[v] = RAMP["ap_obsidian"][0]; g[k].px[v & m] = RAMP["lava"][2]; g[k].px[v & m & (noise(S, S, 1.5, sd + 9) > .7)] = RAMP["lava"][4]
    bintik(g[5], 963, 7, (0, 0, "ap_abu", 5), (1, 0, "ap_abu", 4), (0, 1, "ap_abu", 1), (1, 1, "ap_abu", 1))
    bintik(g[2], 964, 9, (0, 0, "ap_krimson", 4), (1, 0, "ap_krimson", 3), (1, 1, "ap_hutan", 1)); bintik(g[1], 965, 5, *BUNGA("ap_krimson"))
    return g


def g_bambu():
    g = tanah("ba_rumput", "ba_hutan", "ba_batu", "ash", "ba_rumput")
    bintik(g[1], 971, 6, *BUNGA("peach")); bintik(g[1], 972, 4, *BUNGA("snow"))
    with ganti(bamboo="ba_bambu"): g[11] = E.g_bamboo()
    g[11].px[:] = (g[11].px * .8 + np.array(RAMP["ba_rumput"][3]) * .2).astype(np.uint8)
    bintik(g[2], 973, 14, (0, 0, "ba_dedalu", 4), (1, 1, "ba_dedalu", 3), (2, 1, "ba_dedalu", 3))
    n = noise(S, S, 5, 974); g[4].px[n > .82] = soft("ba_rumput", 2, 3, .6)
    return g


# ---------------------------------------------------------------- pelataran
def hampar(batu, nat=None, lumut=None):
    """Batu tak beraturan milik pulau dengan nat dan lumut provinsi."""
    with ganti(path=batu): c = E.paving()
    for lama, baru in (((84, 98, 80), nat), ((88, 116, 76), lumut)):
        if baru: c.px[(c.px == np.array(lama)).all(-1)] = baru
    return c


def p_gunung():
    """Lempeng besi dan batu gelap, karat di sambungan, paku di sudut."""
    with ganti(hampar="gu_batu", lumut="gu_karat"): c = K.paving()
    c.px[:] = np.clip(c.px * 1.02 + 6, 0, 255).astype(np.uint8)
    return c


def p_bintang():
    with ganti(marmer="bi_batu", rumput="bi_hutan"): c = A.paving()
    for x, y in ((48, 80), (144, 32), (208, 176), (80, 208)):      # rasi emas di antara ubin
        for a, b in ((0, 0), (32, 0), (32, 32)):
            for q in range(4, 28, 2): c.dot((x + a + (q if b == 0 and a == 0 else 0)) % 256, (y + b + (q if a == 32 and b == 0 else 0)) % 256, "gold", 3)
    return c


def p_padang():
    """Bata krem anyaman tikar kekaisaran."""
    w = 256; c = C(w, w); rng = np.random.default_rng(31); tone = rng.choice([0, 1, 1, 2], (64, 64))
    X, Y = c.X, c.Y; sel = (X // 16 + Y // 16) % 2 == 0
    a, b = np.where(sel, X % 16, Y % 16), np.where(sel, Y % 8, X % 8); id_ = tone[(X // 8) * np.where(sel, 0, 1) + np.where(sel, X // 16 * 2, 0), np.where(sel, Y // 8, Y // 16 * 2)]
    c.px[:] = np.array([soft("pa_bata", 3, 2, .4), RAMP["pa_bata"][3], soft("pa_bata", 3, 4, .45)], np.uint8)[id_]; c.a[:] = True
    c.px[(a == 1) | (b == 1)] = soft("pa_bata", 4, 5, .1); c.px[(a == 15) | (b == 7)] = soft("pa_bata", 2, 3, .1); c.px[(a == 0) | (b == 0)] = soft("pa_bata", 2, 1, .4)
    aus, g = noise(w, w, 1.2, 32), noise(w, w, 11, 33)
    c.px[(aus > .97) & (a > 1) & (b > 1)] = soft("pa_bata", 3, 2, .6)
    c.px[((a == 0) | (b == 0)) & (g > .74)] = soft("pa_rumput", 2, 3, .2); c.px[((a < 2) | (b < 2)) & (g > .9) & (aus > .5)] = RAMP["pa_rumput"][3]
    return c


def p_api():
    """Basal hitam dengan bara di sela-selanya."""
    c = hampar("ap_obsidian"); c.px[:] = np.clip(c.px * 1.12 + np.array([14, 8, 10]), 0, 255).astype(np.uint8)
    nat = (c.px == np.clip(np.array(soft("ap_obsidian", 2, 1, .45)) * 1.12 + np.array([14, 8, 10]), 0, 255).astype(np.uint8)).all(-1)
    for m in ((98, 98, 80), (84, 98, 80), (88, 116, 76)): nat |= (np.abs(c.px.astype(int) - np.clip(np.array(m) * 1.12 + np.array([14, 8, 10]), 0, 255).astype(int)) < 2).all(-1)
    n = noise(256, 256, 12, 41); c.px[nat] = soft("ap_obsidian", 1, 0, .3); c.px[nat & (n > .62)] = RAMP["lava"][1]; c.px[nat & (n > .76)] = RAMP["lava"][2]; c.px[nat & (n > .9)] = RAMP["lava"][3]
    return c


def p_rimba():
    c = hampar("ri_batu", soft("ri_rumput", 2, 3, .3), RAMP["ri_rumput"][3]); w = 256
    n = noise(w, w, 9, 51) * .8 + noise(w, w, 1.4, 52) * .2      # hutan mengambil kembali jalannya
    c.px[n > .70] = soft("ri_rumput", 2, 1, .5); c.px[n > .73] = soft("ri_rumput", 2, 3, .3); c.px[n > .82] = soft("ri_rumput", 3, 4, .2)
    v = (np.abs(noise(w, w, 16, 53) - .5) < .007); c.px[np.roll(v, 1, 0)] = RAMP["ri_batu"][0]; c.px[v] = RAMP["bark"][3]
    return c


# ---------------------------------------------------------------- tebing
def ukir(c, seed, n, fn, W=128):
    """Tambahan kecil pada muka tebing, membungkus mendatar. fn(titik(x, y, ramp, nada), rng)."""
    rng = np.random.default_rng(seed)
    for r in (0, 1, 2):
        for _ in range(n): x0 = int(rng.integers(0, W)); fn(lambda x, y, rp, v, r=r, x0=x0: c.dot((x0 + x) % W, r * 32 + min(31, max(0, y)), rp, v), rng, r)
    return c


def t_gunung():
    with ganti(stone="gu_batu", volcano="gu_batu", lava="gu_karat"): c = E.cliff()
    w = (noise(128, 96, 5, 61, 1.2) > .80)      # lapisan karat mendatar
    c.px[w] = (c.px[w] * .45 + np.array(RAMP["gu_karat"][3]) * .55).astype(np.uint8)
    def leleh(p, r, _):
        y0 = int(r.integers(4, 16))
        for q in range(int(r.integers(5, 13))): p(0, y0 + q, "gu_karat", 4 if q < 2 else 3 if q < 7 else 2)
    ukir(c, 62, 14, leleh)
    return ukir(c, 63, 6, lambda p, r, _: [p(0, 14, "gold", 5), p(1, 14, "gold", 4), p(0, 15, "gold", 3), p(1, 15, "gu_batu", 0)])


def t_bintang():
    with ganti(stone="bi_batu", volcano="bi_batu", lava="bi_wisteria"): c = E.cliff()
    def kristal(p, r, _):
        y, h = int(r.integers(10, 26)), int(r.integers(4, 8))
        for q in range(h): p(0, y - q, "bi_perak", 5 if q > h - 3 else 4); p(1, y - q + 1, "bi_wisteria", 3); p(-1, y - q // 2, "bi_batu", 0)
    ukir(c, 71, 7, kristal)
    return ukir(c, 72, 22, lambda p, r, _, : p(0, int(r.integers(2, 30)), "bi_perak", 5))


def t_padang():
    with ganti(karat="pa_loess", garam="pa_bata"): c = D.cliff()
    with ganti(stone="pa_loess", volcano="ash"): b = E.cliff()
    c.px[64:] = b.px[64:]
    def akar(p, r, _):
        for q in range(int(r.integers(5, 12))): p(q // 4, q, "pa_rumput", 3 - (q > 5))
    return ukir(c, 81, 9, akar)


def t_karst(batu, lumut, seed, n):
    def f():
        with ganti(kapur=batu, lumut=lumut, ash="ash"): c = K.cliff()
        def sulur(p, r, _):
            y0 = int(r.choice([0, 0, 0, 12]))
            for q in range(int(r.integers(8, 24))):
                p(round(math.sin(q * .5)), y0 + q, lumut, 3 + (q % 4 == 0) - (q > 14))
                if q % 3 == 1: p(round(math.sin(q * .5)) + 1, y0 + q, lumut, 2)
        return ukir(c, seed, n, sulur) if n else c
    return f


def t_api():
    with ganti(stone="ap_obsidian", volcano="ap_obsidian"): c = E.cliff()
    def bara(p, r, baris):      # urat magma merambat turun
        x, y0 = 0, int(r.integers(0, 14))
        for q in range(int(r.integers(8, 18))):
            x += int(r.choice([-1, 0, 0, 1])); p(x, y0 + q, "lava", 4 if q % 5 < 2 else 3); p(x + 1, y0 + q, "lava", 1)
    ukir(c, 91, 8, bara)
    k = c.a & (c.Y % 32 > 27) & (noise(128, 96, 2, 92) > .7); c.px[k] = RAMP["lava"][1]
    return c


# ---------------------------------------------------------------- pohon
def hias(im, seed, n, rp, atas=0, bawah=99, v=5):
    """Titik terang di dalam tajuk: bunga, bara, buah, bintang."""
    rng = np.random.default_rng(seed); a = im.a & ~(np.roll(im.a, 2, 0) & 0 > 0); y, x = np.nonzero(a & (im.Y >= atas) & (im.Y < bawah))
    for k in rng.choice(len(x), n, False):
        if a[y[k], max(0, x[k] - 1):x[k] + 2].all(): im.dot(x[k], y[k], rp, v); im.dot(x[k], y[k] + 1, rp, v - 2)
    return im


def dedalu(daun, batang):
    """Ranting terkulai: dedalu sungai, atau wisteria di dataran bintang."""
    lama, T.lampion = T.lampion, lambda *_: None
    try:
        with ganti(rawa=daun, lumpur=batang): return T.tree_peach()
    finally: T.lampion = lama


def biasa(fn, **k):
    def f():
        with ganti(**k): return fn()
    return f


def o_rimba():
    """Raksasa berakar banir, digantungi sulur."""
    with ganti(bakau="ri_daun", lumpur="bark", ilalang="ri_rumput"): c = T.tree_oak()
    rng = np.random.default_rng(101)
    for i in range(3):
        for x0 in rng.choice(np.arange(8, 41), 6, False):
            for q in range(int(rng.integers(9, 18))): c.dot(i * 48 + x0 + round(math.sin(q * .4)), 28 + q, "ri_daun", 4 if q % 3 else 2)
    return hias(c, 102, 16, "ri_bunga", 4, 30, 4)


def d_membara():
    with ganti(ash="ap_arang"): c = E.tree_dead()
    a = c.a.copy()
    v = a & (np.abs(noise(c.w, c.h, 3, 111) - .5) < .10) & np.roll(a, 1, 1) & np.roll(a, -1, 1)
    c.px[v] = RAMP["lava"][3]; c.px[v & (c.Y > 32)] = RAMP["lava"][4]
    rng = np.random.default_rng(112); y, x = np.nonzero(a & ~np.roll(a, 1, 0) & (c.Y < 24))
    for k in rng.choice(len(x), 26, False): c.dot(x[k], y[k], "lava", rng.choice([3, 4]))
    return c


def s_obsidian():
    """Taring obsidian dengan urat magma."""
    out = []
    for s in ([(10, 47, 30, 8, -3), (22, 49, 42, 10, 2), (15, 53, 20, 9, -1)], [(20, 48, 38, 10, 3), (9, 52, 24, 8, -3), (26, 53, 14, 6, 2)], [(15, 49, 45, 10, -2), (25, 52, 26, 8, 3), (6, 53, 13, 6, -2)]):
        c = C(32, 56)
        for j, (x, yb, h, w, l) in enumerate(s):
            o = C(32, 56); E.shard(o, x, yb, h, w, l, "ap_obsidian")
            for q in range(int(h * .7)):
                X, Y = round(x + l * q / h + math.sin(q * .7 + j) * 1.2), yb - 2 - q
                if o.a[min(55, Y), min(31, X)]: o.dot(X, Y, "lava", 4 if q < h * .3 else 3 if q < h * .5 else 2)
            c.blit(o.outline(), 0, 0)
        c.a[:, 0] = c.a[:, -1] = False; out.append(c)
    return strip(out)


def d_bintang():
    """Pohon kering putih, ujung rantingnya menyala seperti rasi."""
    with ganti(ash="bi_putih"): c = E.tree_dead()
    rng = np.random.default_rng(121); y, x = np.nonzero(c.a & ~np.roll(c.a, 1, 0) & (c.Y > 1) & (c.Y < 22) & (c.X % 40 > 2) & (c.X % 40 < 37))
    for k in rng.choice(len(x), 24, False):
        for a, b in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)): c.dot(x[k] + a, y[k] + b, "gold", 5 if a == b else 3)
    return c


def d_rimba():
    """Batang mati jadi rumah jamur bercahaya."""
    with ganti(ash="ri_batu"): c = E.tree_dead()
    rng = np.random.default_rng(131)
    for i in range(3):
        for y, s in ((26, -1), (31, 1), (36, -1), (40, 1)):
            x = i * 40 + 20 + s * 3 + int(rng.integers(-1, 2))
            for k in range(5): c.dot(x + (k - 1) * s, y, "qi", 4 if k < 3 else 3)
            for k in range(3): c.dot(x + k * s, y - 1, "qi", 5)
            c.dot(x + s, y + 1, "qi", 1)
    return c


def p_membara():
    """Cemara hangus yang ujung dahannya belum padam."""
    with ganti(pine="ap_arang"): c = E.tree_pine()
    a = c.a; tepi = a & ~np.roll(a, -1, 0) & (c.Y < 49); n = noise(c.w, c.h, 2.5, 141)
    c.px[np.roll(tepi, -1, 0) & (n > .35)] = RAMP["lava"][2]; c.px[np.roll(tepi, -1, 0) & (n > .6)] = RAMP["lava"][3]; c.px[np.roll(tepi, -1, 0) & (n > .85)] = RAMP["lava"][4]
    return c


def batu(rp, lumut, isi=None, f=E.rock):
    def g():
        with ganti(stone=rp, kapur=rp, grass=lumut, lumut=lumut): c = f()
        if isi: hias(c, 151, 9, isi, 5, 16, 4)
        return c
    return g


def b_bintang():
    with ganti(stone="bi_batu", grass="bi_hutan"): c = E.rock()
    for x, y, h, l in ((7, 12, 9, -2), (12, 11, 11, 1), (43, 14, 8, 2), (60, 13, 10, -1)):
        o = C(72, 20); E.shard(o, x, y, h, 4, l, "bi_perak"); c.blit(o.outline(), 0, 0)
    c.a[0] = False
    return c


def semak(daun, bunga="snow"): return biasa(E.tuft, grass=daun, snow=bunga)
def ilalang(daun, bulir="wood", ujung="sand"): return biasa(E.reed, bamboo=daun, wood=bulir, sand=ujung)


TEMA = {
    "gunung": {"ground": g_gunung, "cliff": t_gunung, "paving": p_gunung, "tree_oak": biasa(E.tree_oak, grass="gu_karat", forest="gu_karat"), "tree_peach": biasa(E.tree_peach, peach="pa_ginkgo", cloth_r="gu_karat"),
               "tree_pine": biasa(E.tree_pine, pine="gu_cemara"), "tree_snowpine": biasa(E.tree_snowpine, pine="gu_cemara"), "tree_bamboo": biasa(E.tree_bamboo, bamboo="gu_rumput"), "tree_dead": biasa(E.tree_dead, ash="gu_batu"),
               "rock": batu("gu_batu", "gu_karat", "gu_karat"), "tuft": semak("gu_rumput", "gu_karat"), "reed": ilalang("gu_rumput")},
    "salju": {"ground": g_salju, "cliff": P.cliff, "paving": P.paving, "tree_oak": P.tree_oak, "tree_peach": P.tree_peach, "tree_pine": P.tree_pine, "tree_snowpine": P.tree_snowpine, "tree_bamboo": P.tree_bamboo, "tree_dead": P.tree_dead,
              "rock": P.rock, "tuft": P.tuft, "reed": P.reed, "lantern": P.lantern},
    "bintang": {"ground": g_bintang, "cliff": t_bintang, "paving": p_bintang, "tree_oak": lambda: hias(biasa(E.tree_oak, grass="bi_perak", forest="bi_perak")(), 161, 30, "gold", 4, 38), "tree_peach": lambda: dedalu("bi_wisteria", "bi_batu"),
                "tree_pine": biasa(E.tree_pine, pine="bi_pinus"), "tree_snowpine": biasa(E.tree_snowpine, pine="bi_pinus"), "tree_bamboo": biasa(A.tree_bamboo, rumput="bi_rumput", perak="bi_wisteria"), "tree_dead": d_bintang,
                "rock": b_bintang, "tuft": semak("bi_rumput", "bi_wisteria"), "reed": ilalang("bi_rumput", "bi_wisteria", "gold")},
    "padang": {"ground": g_padang, "cliff": t_padang, "paving": p_padang, "tree_oak": biasa(E.tree_oak, grass="pa_ginkgo", forest="pa_ginkgo"), "tree_peach": biasa(E.tree_peach, peach="pa_mapel", cloth_r="pa_mapel"),
               "tree_pine": biasa(A.tree_pine, rumput="pa_saru", perak="bark"), "tree_snowpine": biasa(E.tree_snowpine, pine="pa_saru"), "tree_bamboo": biasa(E.tree_bamboo, bamboo="pa_rumput"), "tree_dead": biasa(E.tree_dead, ash="bark"),
               "rock": batu("pa_loess", "pa_rumput"), "tuft": semak("pa_rumput", "cloth_r"), "reed": ilalang("pa_rumput", "pa_ginkgo")},
    "awan": {"ground": g_awan, "cliff": t_karst("aw_batu", "aw_rumput", 201, 5), "paving": lambda: hampar("aw_batu", soft("aw_rumput", 2, 3, .3), RAMP["aw_rumput"][3]), "tree_oak": biasa(K.tree_oak, rimbun="aw_pinus"), "tree_peach": biasa(E.tree_peach, peach="aw_bunga"),
             "tree_pine": biasa(E.tree_pine, pine="aw_pinus"), "tree_snowpine": biasa(E.tree_snowpine, pine="aw_pinus"), "tree_bamboo": biasa(E.tree_bamboo, bamboo="aw_rumput"), "tree_dead": biasa(E.tree_dead, ash="aw_batu"),
             "rock": batu("aw_batu", "aw_rumput", f=K.rock), "tuft": semak("aw_rumput"), "reed": ilalang("aw_rumput", "aw_bunga")},
    "rimba": {"ground": g_rimba, "cliff": t_karst("ri_batu", "ri_rumput", 202, 26), "paving": p_rimba, "tree_oak": o_rimba, "tree_peach": biasa(E.tree_peach, peach="ri_bunga"),
              "tree_pine": biasa(T.tree_pine, bakau="ri_daun", lumpur="bark", ilalang="ri_bunga"), "tree_snowpine": biasa(E.tree_snowpine, pine="ri_hutan"), "tree_bamboo": biasa(E.tree_bamboo, bamboo="ri_daun"), "tree_dead": d_rimba,
              "rock": batu("ri_batu", "ri_rumput", "ri_bunga"), "tuft": semak("ri_daun", "ri_bunga"), "reed": ilalang("ri_daun")},
    "api": {"ground": g_api, "cliff": t_api, "paving": p_api, "tree_oak": biasa(E.tree_oak, grass="ap_krimson", forest="ap_krimson", bark="ap_arang"), "tree_peach": biasa(E.tree_peach, peach="fire", bark="ap_arang"),
            "tree_pine": p_membara, "tree_snowpine": biasa(E.tree_snowpine, pine="ap_arang", snow="ap_abu"), "tree_bamboo": s_obsidian, "tree_dead": d_membara,
            "rock": batu("ap_obsidian", "ap_abu", "lava"), "tuft": semak("ap_rumput", "ap_krimson"), "reed": ilalang("ap_rumput", "ap_arang", "lava")},
    "bambu": {"ground": g_bambu, "cliff": t_karst("ba_batu", "ba_hutan", 203, 10), "paving": biasa(K.paving, hampar="ba_batu", lumut="ba_rumput"), "tree_oak": lambda: dedalu("ba_dedalu", "bark"), "tree_peach": E.tree_peach,
              "tree_pine": biasa(E.tree_pine, pine="ba_hutan"), "tree_snowpine": biasa(E.tree_snowpine, pine="ba_hutan"), "tree_bamboo": biasa(K.tree_bamboo, bilah="ba_bambu"), "tree_dead": biasa(E.tree_dead, ash="bark"),
              "rock": batu("ba_batu", "ba_rumput", f=K.rock), "tuft": semak("ba_rumput", "peach"), "reed": ilalang("ba_dedalu")},
}


def lembar(ke, tema):
    o = Image.new("RGB", (1200, 140 * len(tema)), (60, 60, 66)); buka = lambda n: Image.open(ART / f"{n}.png").convert("RGBA")
    for r, t in enumerate(tema):
        y = 4 + r * 140; g = buka(f"ground_{t}"); o.paste(g, (4, y)); x = 4
        utama = {"salju": 3, "api": 5, "pasir": 0, "rimba": 2, "bambu": 11}.get(t, 1)
        for k in range(12): o.paste(g.crop((utama * 64, 0, utama * 64 + 64, 64)), (4 + k * 64, y + 66))
        for n in ("tree_oak", "tree_peach", "tree_pine", "tree_bamboo", "tree_dead", "tree_snowpine"):
            q = buka(f"{n}_{t}"); w = q.width // 3; o.paste(q.crop((0, 0, w * 2, q.height)), (x, y + 126 - q.height), q.crop((0, 0, w * 2, q.height))); x += w * 2 + 2
        for n, a, b in (("rock", 540, 106), ("tuft", 620, 112), ("reed", 680, 106)):
            if (ART / f"{n}_{t}.png").exists(): q = buka(f"{n}_{t}"); o.paste(q, (a, y + b), q)
        o.paste(buka(f"cliff_{t}"), (780, y)); o.paste(buka(f"paving_{t}").crop((0, 0, 256, 132)), (916, y))
    o.resize((1800, 210 * len(tema)), 0).save(ke)


if __name__ == "__main__":
    a = sys.argv[1:]; lihat = None
    if a[:1] == ["--lihat"]: lihat, a = a[1], a[2:]
    for t in a or TEMA:
        for n, f in TEMA.get(t, {}).items():
            im = f(); im = strip(im) if n == "ground" else im
            im = im.rgba(); assert im.size == UKURAN[n], (t, n, im.size)
            if n in ("ground", "cliff", "paving"): assert np.array(im)[..., 3].min() == 255, (t, n, "berlubang")
            im.save(ART / f"{n}_{t}.png")
        print(t)
    if lihat: lembar(lihat, a or list(TEMA) + ["pasir"])
