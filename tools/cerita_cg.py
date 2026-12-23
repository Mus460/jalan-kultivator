"""Gambar cerita satu layar 480x270: python tools/cerita_cg.py [nama ...] [--ke=folder]
Bagian bawah 95 px tertutup kotak dialog, jadi subjek ada di atas y=175."""
import sys
from pathlib import Path
import numpy as np
from make_env import BAYER, noise
from palette import ART
from cerita_kit import *
from cerita_tokoh import *

R = np.random.default_rng


# ---------------------------------------------------------------- benda bersama
def lentera_air(c, x, y, s=1.0, pantul=True, redup=0.0):
    """Lentera kertas mengapung: kotak hangat di atas daun kayu."""
    w, h = max(2, round(7 * s)), max(2, round(8 * s))
    x, y = int(x), int(y)
    if not (w < x < W - w and h < y < H - 1):
        return
    api = hx("8a2f22 d85a24 fb9434 ffc95c fff0b0")
    c.sinar(x, y - h / 2, 9 * s + 5, (255, 130, 50), .55 - redup, pangkat=1.8)
    for j in range(h):
        for i in range(-w // 2, w - w // 2):
            u = abs(i + .5) / (w / 2)
            v = 4.3 - u * 1.6 - abs(j - h * .62) / h * 2.6
            if 0 <= x + i < W and 0 <= y - h + j < H:
                c.px[y - h + j, x + i] = api[int(np.clip(v, 0, 4))]
    if s > .7:
        c.px[max(0, y - h):y - h + 1, max(0, x - w // 2):x + w - w // 2] = api[0]
        c.px[y - h // 2, max(0, x - w // 2)] = api[1]
    c.px[min(H - 1, y), max(0, x - w // 2 - 1):x + w - w // 2 + 1] = (40, 20, 36)
    if pantul:
        jalur_cahaya(c, x, y + 1, y + 5 + 13 * s, (250, 140, 60), w * .5, w * .8, int(x * 7 + y), .8, .6)


def lentera_gantung(c, x, y, s=1.0, kadar=.6):
    w, h = max(3, round(9 * s)), max(3, round(10 * s))
    x, y = int(x), int(y)
    c.sinar(x, y, 16 * s + 8, (255, 110, 50), kadar, pangkat=1.8)
    m = ((c.X - x + .5) / (w / 2)) ** 2 + ((c.Y - y) / (h / 2)) ** 2 < 1
    v = 3.6 - np.hypot((c.X - x) / w, (c.Y - y - 1) / h) * 5 - ((c.X - x) % 3 == 0) * .7
    c.px[m] = np.array(hx("7a1a22 b8302a ec5c2c ffa040 ffe08a"), np.uint8)[np.clip(np.round(v), 0, 4).astype(int)][m]
    if s > .6:
        c.px[y - h // 2 - 1:y - h // 2 + 1, x - 2:x + 2] = (90, 46, 30); c.px[y + h // 2:y + h // 2 + 2, x - 1:x + 1] = (220, 160, 60)


def rumah_panggung(c, x, y, w, h, cols, jendela, seed=0, lantai=2):
    """Siluet rumah panggung bertingkat, atap melengkung; y = garis air."""
    r = R(seed)
    f = F()
    rp = hx(cols)
    ka = 8
    for i in range(int(w / 9) + 1):
        f.rect(x + 2 + i * 9, y - ka, 2, ka, rp, 1)
    yb = y - ka
    for n in range(lantai):
        q = n * w * .1
        th = h / lantai
        f.rect(x + q, yb - th + 5, w - 2 * q, th - 5, rp, 2)
        for i in range(int((w - 2 * q) / 6)):
            f.rect(x + q + i * 6, yb - th + 5, 1, th - 5, rp, 1)
        f.rect(x + q - 2, yb - 2, w - 2 * q + 4, 2, rp, 3)
        for i in range(int((w - 2 * q - 6) / 11)):
            if r.random() < .75:
                jx, jy = int(x + q + 5 + i * 11), int(yb - th + 9)
                b = jendela[int(r.integers(len(jendela)))]
                f.rect(jx, jy, 6, max(3, th - 14), [b] * 6, 0); f.rect(jx + 3, jy, 1, max(3, th - 14), rp, 1); f.rect(jx, jy + max(3, th - 14) // 2, 6, 1, rp, 1)
        t = yb - th + 5
        f.isi([(x + q - 9, t - 1, 1), (x + q - 2, t - 4), (x + q + 5, t - 10, 1), (x + w - q - 5, t - 10, 1), (x + w - q + 2, t - 4), (x + w - q + 9, t - 1, 1), (x + w - q, t + 2), (x + q, t + 2)], rp, 3, 3, 1.4)
        for i in range(int(w - 2 * q) // 4):
            f.gores([(x + q + 4 + i * 4, t - 8), (x + q + 1 + i * 4.1, t)], rp, 2, 1)
        yb = t - 6
    c.blit(f, 0, 0)


def kain(f, p, w0, w1, w2):
    """Selendang: pipih, dengan garis lipatan memanjang."""
    m = f.pita(p, "merah", 3.1, w0, w1, w2, 1.1, 4)
    for d, v in ((-.28, 5), (-.05, 2), (.22, 1)):
        f.gores([(a, b + d * w1 * (1 + .3 * (k % 2))) for k, (a, b) in enumerate(p)], "merah", v, 1, dalam=m & ~tepi_dalam(m))
    return m


def ujung(f, x, y0, y1, w0, w1):
    """Ujung selendang tergantung dari (x, y0), berjumbai emas di y1."""
    t = (y1 - y0) / 68
    m = f.isi([(x - w0 / 2, y0, 1), (x + w0 / 2, y0, 1), (x - 1, y0 + 26 * t), (x + 4, y0 + 48 * t), (x + w1 / 2 - 6, y1, 1), (x - w1 / 2 - 7, y1 - 1, 1), (x - 11, y0 + 46 * t), (x - 13, y0 + 24 * t)], "merah", 3, 4, 1.6)
    f.gores([(x - 1, y0 + 2), (x - 7, y0 + 26 * t), (x - 4, y0 + 48 * t), (x - 7, y1)], "merah", 1, 1.4, dalam=m); f.gores([(x - 4, y0 + 2), (x - 10, y0 + 26 * t), (x - 8, y0 + 48 * t), (x - 12, y1)], "merah", 5, 1, dalam=m)
    for b, w in ((10, 1.6), (5, 1)): f.gores([(x - 20, y1 - b - 1), (x + 8, y1 - b)], "gold", 4, w, dalam=m & ~tepi_dalam(m))
    for k in range(int(w1 / 2.3)): f.gores([(x - w1 / 2 - 6 + k * 2.4, y1), (x - w1 / 2 - 7 + k * 2.5, y1 + 6)], "gold", 3 + k % 2, 1)


# ---------------------------------------------------------------- Bab 2: festival lentera
def cg_festival():
    c = langit(hx("070a24 0c1236 152050 26326c 443c80 6e4a88 a0607e"), 118)
    bintang(c, 130, 90)
    bulan(c, 262, 34, 15, kuat=.45)
    gumpal(c, 58, 12, 21, (90, 70, 130), .55); gumpal(c, 88, 12, 23, (150, 90, 130), .52)
    gunung(c, [(190, 84, 20), (240, 92, 22), (300, 80, 20), (340, 94, 16)], 11, hx("1c2354 263064 333c74 484a84"), 118, (120, 76, 124), 40)
    jd = hx("ffd070 ffb048 f58a34 8a4a40")
    for a in [(150, 116, 30, 26, 3), (180, 117, 26, 20, 4), (292, 117, 30, 22, 5), (322, 116, 30, 28, 6)]:
        rumah_panggung(c, *a[:4], "0a0c26 131638 20224a 34325e 504870 504870", jd, a[4])
    for a in [(92, 124, 58, 48, 7), (346, 124, 62, 52, 8)]:
        rumah_panggung(c, *a[:4], "080a20 14122e 241c3e 3c2c50 5e4260 5e4260", jd, a[4])
    rumah_panggung(c, 398, 134, 96, 88, "07081a 140f28 281a36 442c46 6c4656 6c4656", jd, 9)
    rumah_panggung(c, 2, 134, 92, 84, "07081a 140f28 281a36 442c46 6c4656 6c4656", jd, 12)
    for x0, y0, x1, y1, n in ((60, 60, 215, 84, 9), (270, 86, 402, 52, 8)):                      # untaian lentera
        for i in range(60):
            t = i / 59; y = y0 + (y1 - y0) * t + np.sin(t * np.pi) * 12
            c.px[int(y), int(x0 + (x1 - x0) * t)] = (30, 18, 40)
        for i in range(n):
            t = (i + .5) / n
            lentera_gantung(c, x0 + (x1 - x0) * t, y0 + (y1 - y0) * t + np.sin(t * np.pi) * 12 + 4, .55, .4)
    air(c, 118, hx("2c2a62 1c2050 121740 0b1030 080a24"), pantul=.42)
    jalur_cahaya(c, 262, 119, 200, (200, 200, 240), 5, 20, 2, .5, .5)
    r = R(5)
    ls = [(240 + r.normal(0, 26 + t * 120), 122 + t ** 1.5 * 125, .28 + t * 1.25) for t in np.sort(r.random(64))]
    for x, y, s in ls:
        lentera_air(c, x, y, s)
    # panggung papan
    f = F()
    pg = topeng([(-5, 214), (150, 210), (485, 222), (485, 275), (-5, 275)])
    f.isi(pg, "wood", 2, 5, .8)
    for i in range(6):
        f.gores([(-5, 222 + i * 10), (150, 218 + i * 10), (485, 230 + i * 10)], "wood", 0, 1, dalam=pg); f.gores([(-5, 223 + i * 10), (150, 219 + i * 10), (485, 231 + i * 10)], "wood", 3, 1, dalam=pg)
    c.blit(f, 0, 0)
    # Laras memegang lentera, tersenyum ke arah pemain
    t = F()
    x, y, s = 150, 88, 1.12
    laras_belakang(t, x, y, s)
    b = jubah(t, x, y, s, "laras", "gold", "bone", sabuk="gold", lebar=.88)
    lengan(t, [(118, 134), (112, 164), (128, 186), (158, 180)], "laras", 20, 24, 28)
    t.pita([(152, 192), (164, 182), (166, 168)], "gold", 3, 3, kuat=1)
    lengan(t, [(182, 134), (194, 156), (190, 172), (182, 178)], "laras", 16, 20, 24)
    laras(t, x, y, s, mata="sayu", mulut="senyum", nada=.8)
    # selendang
    ujung(t, 124, 132, 196, 11, 18)
    kain(t, [(119, 126), (134, 139), (160, 142), (181, 128)], 9, 13, 9)
    t.warnai((.9, .74, .82))
    t.pinggir((1, 1), (255, 190, 110), 1)
    t.sinar(174, 160, 95, (255, 150, 70), .55, tingkat=7)
    # lentera di telapak
    t.rect(162, 146, 24, 25, hx("8a2f22 d85a24 fb9434 ffc95c fff0b0 fffbe0"), 3)
    q = np.hypot((t.X - 174) / 15, (t.Y - 161) / 16)
    lm = (t.X >= 162) & (t.X < 186) & (t.Y >= 146) & (t.Y < 171)
    t.put(lm, hx("8a2f22 d85a24 fb9434 ffc95c fff0b0 fffbe0"), 5.4 - q * 3.2)
    for xx in (162, 185): t.rect(xx, 146, 1, 25, "wood", 1)
    t.rect(161, 145, 26, 2, "wood", 1); t.rect(161, 170, 26, 3, "wood", 1); t.rect(161, 170, 26, 1, "wood", 3)
    for i, (dx, dy) in enumerate(((0, 0), (3, 1), (-2, 4), (2, 5), (0, 9), (3, 8))): t.line(173 + dx, 151 + dy, 175 + dx, 151 + dy, "wood", 1)
    tangan(t, 164, 175, .95, .3, bentuk="genggam"); tangan(t, 186, 174, .95, -.3, bentuk="genggam")
    c.blit(t, 0, 0)
    c.sinar(174, 158, 46, (255, 140, 60), .4, m=~lm)
    # pemain dari belakang, kanan
    p = F(cahaya=(-.9, -.3))
    pemain_belakang(p, 316, 112, 1.12, tiup=4)
    p.warnai((.42, .42, .68))
    p.pinggir((-1, 0), (255, 176, 104), 2)
    p.sinar(190, 160, 150, (255, 140, 70), .4)
    c.blit(p, 0, 0)
    titik(c, 40, hx("ffd27a ff9a4a ffe9b0"), (90, 60, 420, 200), 3, .1)
    return c


# ---------------------------------------------------------------- Bab 2: wajah Kirana di Cermin Embun
def cg_cermin():
    c = langit(hx("080a22 0c1030 141a44 1e2450 2a2a58 1a1c42 0c0e2a"), 270)
    r = R(4)
    for _ in range(34):                                                # lentera kanal, kabur di kejauhan
        x, y, a = r.uniform(0, W), r.uniform(20, 170), r.uniform(5, 15)
        d = np.hypot(c.X - x, c.Y - y)
        c.layar((d < a) * r.uniform(.12, .4) + (np.abs(d - a + 1) < 1) * .15, (255, 150, 70) if r.random() < .8 else (230, 90, 90), 5)
    c.sinar(240, 90, 210, (80, 150, 230), .5)
    x, y, q = 240, 90, 82
    d = np.hypot(c.X - x, c.Y - y)
    f = F()
    # isi cermin: ruang es putih-biru
    k = F()
    k.a[:] = True
    k.px[:] = dith(3.2 - np.hypot(k.X - x + 14, k.Y - y + 22) / 34, hx("3a68a8 5a8cc4 86b6dc b4daee dcf2fa"))
    for g, w in (([(180, 20), (206, 60), (200, 110), (176, 160)], 16), ([(300, 10), (288, 60), (300, 120), (320, 160)], 20), ([(250, 0), (262, 40), (276, 60)], 9)):
        t = topeng(kurva(g + [(a + w, b) for a, b in g[::-1]]))
        k.px[t] = (k.px[t] * .7 + np.array((210, 240, 252)) * .3).astype(np.uint8); k.px[tepi_dalam(t)] = (120, 170, 214)
    t = F(cahaya=(-.5, -.8))
    kirana_belakang(t, 240, 92, 1.3)
    jubah(t, 240, 92, 1.3, "kirana", "white", "white", "kulit_k", v=3); bulu_kirana(t, 240, 92, 1.3)
    kirana(t, 240, 92, 1.3, mulut="o", nada=1.4)
    k.blit(t, 0, 0)
    k.tutup(np.clip((d - 40) / 40, 0, 1) ** 1.5 * .8, (206, 232, 246), 6)
    n = noise(W, H, 5, 3) * .7 + noise(W, H, 1.6, 4) * .3                  # embun beku merambat dari tepi
    b = n + (d - 60) / 34
    k.px[b > .98] = (196, 226, 244); k.px[b > 1.12] = (226, 244, 252)
    dn = np.random.default_rng(6)
    for _ in range(46):                                                # tetes embun
        a, e = dn.uniform(0, 6.3), dn.uniform(44, 68)
        u, w = int(x + np.cos(a) * e), int(y + np.sin(a) * e)
        k.px[w, u:u + 2] = (250, 255, 255); k.px[w + 1, u:u + 2] = (130, 178, 216)
    for u, w, l in ((206, 128, 16), (283, 118, 22), (262, 136, 10)):
        k.px[w:w + l, u] = (120, 172, 214); k.px[w:w + l, u + 1] = (236, 250, 255); k.px[w + l:w + l + 2, u:u + 2] = (240, 252, 255)
    # bingkai tembaga berukir awan
    f.isi(d < q, "tembaga", 2.8, 9, 3)
    a = np.arctan2(c.Y - y, c.X - x)
    ring = (d < q - 3) & (d > 68)
    f.put(ring & (np.abs(d - 74.5 - np.sin(a * 16) * 2.6) < 1.1), "tembaga", 1)
    f.put(ring & (np.abs(d - 73.4 - np.sin(a * 16) * 2.6) < .8), "tembaga", 5)
    f.put(np.abs(d - (q - 4)) < .8, "tembaga", 1); f.put((np.abs(d - 69) < 1.3), "tembaga", 0)
    for i in range(8):
        u, w = x + np.cos(i * np.pi / 4 + .39) * 75, y + np.sin(i * np.pi / 4 + .39) * 75
        f.isi(np.hypot(c.X - u, c.Y - w) < 3.4, "scale_n", 3.4, 2, 2)
    f.sinar(330, 60, 60, (255, 150, 70), .5); f.sinar(150, 120, 50, (255, 130, 60), .4)
    m = d < 68
    f.px[m], f.a[m] = k.px[m], True
    for g in ([(196, 62), (212, 40), (232, 28)], [(201, 68), (210, 54), (218, 46)]):
        f.gores(g, "white", 5, 1, 2.4, m, 1)
    c.blit(f, 0, 0)
    # dua tangan memegang tepi, lengan jubah putih
    h = F()
    for sg in (-1, 1):
        o = lambda p: [(x + sg * a, y + b, *z) for a, b, *z in p]
        lengan(h, o([(84, 180), (78, 130), (74, 104)]), "white", 74, 52, 40, v=2.6)
        for i, (a, b) in enumerate(((92, 34), (95, 46), (94, 58), (90, 69))):           # ujung jari di belakang bingkai
            h.pita(o([(80, b + 18), (a, b + 6), (a - 9, b - 2)]), "kulit", 3, 12, 11, 9, 1.4)
        h.isi(o([(96, 70), (100, 88), (90, 112), (58, 112), (56, 90), (72, 74)]), "kulit", 3.1, 8, 1.6)
        h.pita(o([(80, 98), (70, 74), (59, 53)]), "kulit", 3.6, 17, 14, 11, 1.6)
        h.isi(o([(56.5, 49), (61, 48), (64, 54), (60, 57)]), "kulit_k", 4, 2, .6, garis=False)
        h.pita(o([(48, 112), (76, 104), (104, 110)]), "blue", 3, 9, kuat=1.2)
    h.warnai((.62, .66, .92))
    h.sinar(240, 80, 120, (120, 200, 255), .5)
    c.blit(h, 0, 0)
    c.sinar(240, 88, 130, (150, 210, 255), .22, m=~m)
    titik(c, 60, hx("e8f8ff bfe4f8 ffffff"), (150, 10, 330, 170), 5, .2)
    return c


# ---------------------------------------------------------------- Bab 3: Bayu di Makam Pedang
def cg_makam():
    c = langit(hx("070d22 0b1630 12243f 1c3850 2c5262 487478 74988e"), 150, 1.1)
    bintang(c, 90, 80, 7)
    gumpal(c, 70, 12, 31, (60, 100, 112), .5); gumpal(c, 100, 14, 33, (110, 150, 146), .5)
    bulan(c, 300, 66, 44, "b6cfc6 cfe4d2 e6f4e0 f8fff0", (110, 180, 170), .55)
    gunung(c, [(60, 70, 26), (120, 96, 20), (400, 84, 24), (456, 62, 26), (210, 112, 18)], 14, hx("173240 1f404c 2c5258 3e6664 54807a"), 150, (112, 150, 142), 70)
    r = R(9)
    for lap, (n, cl, wd, a) in enumerate(((26, "16303c 1e4048 2c5656 3e6e64 3e6e64 3e6e64", 3, .0), (12, "081420 0d1f2c 163038 224448 2e5650 2e5650", 6, .0))):   # bambu raksasa
        f = F()
        for i in range(n):
            x = r.uniform(-5, 130) if i % 2 else r.uniform(350, 485)
            if lap and 60 < x < 410: x = x - 60 if x < 240 else x + 70
            b = r.normal(0, 5)
            m = f.pita([(x, 175), (x + b * .3, 80), (x + b, -6)], hx(cl), 2.4, wd + r.uniform(0, 2), kuat=1)
            for y in range(int(r.uniform(0, 14)), 172, 15 + lap * 5):
                f.put(m & (f.Y == y), hx(cl), 0)
                f.put(m & (f.Y == y + 1), hx(cl), 4)
            for _ in range(5 + lap * 4):
                lx, ly = x + r.normal(0, 14), r.uniform(-4, 60)
                f.gores([(lx, ly), (lx + r.uniform(-9, 9), ly + r.uniform(4, 10))], hx(cl), 3, 2, .8)
        c.blit(f, 0, 0)
        gumpal(c, 138 + lap * 10, 26, 41 + lap, (120, 158, 148), .42, .5)
    # ladang: punggung bukit rendah
    n = noise(W, H, 6, 3, 1.4)
    tp = 140 + 6 * np.sin(c.X[0] / 60.0) + (noise(W, 1, 4, 8)[0] - .5) * 4
    m = c.Y >= tp[None]
    c.px[m] = dith(4.2 - (c.Y - tp[None]) / 24 + (n - .5) * 2, hx("060e18 0a1824 102632 1a3840 2a5250 4a7668"))[m]
    f = F()
    for y in np.sort(r.uniform(142, 236, 120)):
        t = (y - 141) / 95
        x = r.uniform(-10, 490)
        if abs(x - 176) < 34 + 10 * t and y > 165 or abs(x - 250) < 24 and y > 160:
            continue
        l = 10 + t * 42 + r.uniform(0, 8)
        g = F()
        pedang(g, x, y, l, r.normal(0, .13), "metal", ("blue", "cloth_r", "grey", "teal")[int(r.integers(4))], 1.6 + t * 2.6, "cloth_r" if r.random() < .12 else None)
        d = .5 + .22 * t
        g.warnai((d * .75, d * .95, d), (22 * (1 - t), 40 * (1 - t), 42 * (1 - t)))
        g.tutup(np.clip((g.Y - y + l * .45) / (l * .5), 0, 1) * .8, (10, 26, 36), 5)
        f.blit(g, 0, 0)
    c.blit(f, 0, 0)
    gumpal(c, 160, 22, 51, (120, 162, 150), .56, .4)
    # pedang pendek Tara, rumbai merah, kue dan dupa
    g = F()
    pedang(g, 252, 186, 38, .07, "metal", "merah", 4.4, "merah")
    for k in range(5):
        g.isi([(238 + k * 7, 187 - (k % 2) * 2), (242 + k * 7, 183), (247 + k * 7, 186), (244 + k * 7, 190)], "stone", 2.4, 2, 2)
    g.line(272, 186, 272, 172, "wood", 3); g.dot(272, 171, "fire", 4); g.dot(272, 170, "fire", 5)
    g.warnai((.7, .78, .84)); g.sinar(262, 170, 40, (150, 200, 180), .3)
    c.blit(g, 0, 0)
    for k in range(26):
        c.px[168 - k, int(272 + np.sin(k * .35) * (1 + k * .12))] = (150, 180, 172)
    # Bayu, tegak, dari belakang
    b = F(cahaya=(.8, -.6))
    sosok(b, 172, 226, 1.62, "bayu", "metal", "metal", gaya="kuda", tiup=-9, v=2.4, rambut="rambut_b")
    b.pita([(188, 146), (206, 178), (224, 214)], "bayu", 3, 6, kuat=1); b.pita([(190, 140), (184, 132)], "metal", 3, 5)
    b.warnai((.72, .84, .92)); b.pinggir((1, -.0 or -1), (214, 240, 226), 1)
    c.blit(b, 0, 0)
    c.sinar(300, 66, 170, (120, 190, 170), .22)
    kelopak(c, 26, hx("8fb48a 4f7a62"), (60, 20, 460, 190), 4)
    return c


# ---------------------------------------------------------------- Bab 3: ingatan Nyai Ambar, Arga dan Melati muda
def cg_melati():
    c = langit(hx("6a4a78 8c5a84 b4708a d88c8c f0ac90 fccb9c ffe6b8 fff4d6"), 128)
    c.sinar(372, 96, 180, (255, 236, 190), .7)
    d = np.hypot(c.X - 372, c.Y - 92)
    c.px[d < 23] = (255, 252, 232)
    gumpal(c, 40, 16, 5, (250, 190, 160), .5); gumpal(c, 70, 12, 7, (255, 220, 180), .5)
    gunung(c, [(300, 84, 24), (430, 70, 28), (478, 90, 20), (240, 98, 20), (20, 80, 30)], 22, hx("a06a88 b47c90 cc9498 e0aca0 f0c4ac"), 130, (255, 222, 180), 60)
    gunung(c, [(340, 110, 26), (460, 104, 24), (270, 116, 20)], 24, hx("7a5078 8e6080 a87488 c48c92 daa49c"), 134, (250, 200, 168), 34)
    air(c, 132, hx("f8cfa8 e0a49c b87c94 8c5e8a 5e4478"), pantul=.5)
    jalur_cahaya(c, 372, 133, 230, (255, 250, 220), 8, 40, 3, .9, .8)
    f = F()
    # rubah ekor sembilan mengintip di seberang telaga
    f.isi([(396, 132), (410, 126), (430, 126), (452, 130), (460, 136), (396, 136)], "forest", 2.2, 3, 1.4)
    for i in (0, 8, 1, 7, 2, 6, 3, 5, 4):
        a = -2.95 + i * .35
        q = [(434, 124), (434 + np.cos(a) * 14, 120 + np.sin(a) * 15), (434 + np.cos(a - .12) * 30, 120 + np.sin(a - .12) * 32)]
        f.pita(q, "fur_fox", 3.4, 3, 7, 2, 1.4)
        f.gores([(434 + np.cos(a - .1) * 25, 120 + np.sin(a - .1) * 27), q[2]], "white", 4, 3, 1.4)
    f.isi([(412, 128), (414, 114), (422, 108), (434, 114), (438, 128)], "fur_fox", 3.4, 3, 2); f.isi([(413, 126), (415, 116), (419, 113), (420, 126)], "white", 3.6, 2, 1)
    f.isi([(403, 111), (407, 99, 1), (412, 103), (418, 97, 1), (420, 107), (414, 115)], "fur_fox", 3.6, 2, 2); f.gores([(409, 108), (411, 107)], "fur_fox", 0, 1); f.dot(403, 111, "fur_fox", 0)
    f.warnai((.92, .82, .86), (20, 10, 14))
    c.blit(f, 0, 0)
    for x, y, a in ((300, 158, 13), (330, 170, 17), (440, 164, 18), (386, 178, 15), (276, 176, 12)):       # teratai
        m = ((c.X - x) / a) ** 2 + ((c.Y - y) / (a * .28)) ** 2 < 1
        c.px[m] = np.array(hx("4c5a64 6e8070 98a47c"))[np.clip(((x - c.X) / a + 1.2).astype(int), 0, 2)][m]; c.px[tepi_dalam(m)] = (62, 54, 84)
        if a > 13:
            g = F(); [g.isi([(x, y - 1), (x + b - 3, y - 7), (x + b * 1.5, y - 12 + abs(b) * .6), (x + b + 2, y - 5)], "peach", 4, 2, 1.6) for b in (-6, 6, -3, 3, 0)]; c.blit(g, 0, 0)
    # Arga muda (kiri), Melati (depan)
    t = F(cahaya=(.8, -.5))
    x, y = 118, 78
    arga_belakang(t, x, y, 1.12)
    jubah(t, x, y, 1.12, "teal", "bone", "white", v=2.8, sabuk="brown", lebar=1.18)
    arga(t, x, y, 1.12, putih=False, mata="biasa", iris="purple", mulut="senyum", nada=.2)
    t.isi([(108, 52), (100, 44), (103, 33), (113, 32), (118, 40), (116, 51)], "rambut", 2.7, 4, 2.4); t.pita([(104, 50), (112, 48), (119, 48)], "gold", 3, 4, kuat=1)
    lengan(t, [(86, 128), (84, 154), (108, 176), (142, 172)], "teal", 24, 26, 30, v=2.8)
    t.warnai((1.0, .88, .9), (6, 0, 4)); t.pinggir((1, -1), (255, 236, 186), 1)
    c.blit(t, 0, 0)
    t = F(cahaya=(.8, -.5))
    x, y = 212, 84
    melati_belakang(t, x, y, 1.12)
    jubah(t, x, y, 1.12, "white", "peach", "peach", v=3.6, sabuk="peach", lebar=.86)
    lengan(t, [(184, 132), (180, 160), (196, 184), (222, 184)], "white", 20, 24, 28, v=3.6)
    melati(t, x, y, 1.12)
    t.warnai((1.0, .9, .88), (4, 0, 0)); t.pinggir((1, -1), (255, 246, 210), 1)
    c.blit(t, 0, 0)
    # cangkir teh di tangan Arga
    t = F(cahaya=(.8, -.5))
    tangan(t, 150, 168, 1.0, bentuk="genggam")
    t.isi([(143, 152, 1), (161, 152, 1), (159, 162), (152, 165), (145, 162)], "bone", 3.6, 3, 2); t.gores([(145, 153), (159, 153)], "wood", 3, 1)
    t.warnai((1, .9, .88)); c.blit(t, 0, 0)
    for k in range(24):
        for a in (149, 155):
            c.px[149 - k, int(a + np.sin(k * .4 + a) * 1.6)] = (255, 240, 216)
    # dahan persik di atas
    f = F(cahaya=(.8, -.5))
    dahan = [[(-6, 22), (50, 16), (110, 26), (170, 14), (238, 20), (300, 8)], [(110, 26), (150, 38), (186, 36)], [(30, 18), (56, 40), (60, 58)], [(238, 20), (270, 32), (292, 32)]]
    for i, p in enumerate(dahan):
        f.pita(p, "bark", 2, 8 if i == 0 else 4, 2, kuat=1.4)
    r = R(12)
    for p in dahan:
        for x, y in kurva(p, False, 7):
            for _ in range(3):
                a, b, q = x + r.normal(0, 9), y + r.normal(0, 6), r.uniform(4, 8)
                f.isi(((f.X - a) / q) ** 2 + ((f.Y - b) / (q * .8)) ** 2 + (noise(W, H, 1.4, 5) - .5) * .8 < 1, "peach", 3.6, 3, 2.4)
                f.dot(a, b, "gold", 4); f.dot(a - 2, b - 2, "peach", 5)
    f.warnai((.95, .86, .92)); c.blit(f, 0, 0)
    kelopak(c, 70, hx("fff0ec f4a8b8"), (20, 20, 470, 210), 9)
    c.layar(np.clip(1 - np.hypot((c.X - 372) / 420, (c.Y - 92) / 260), 0, 1) * .28, (255, 210, 150), 7)
    v = np.hypot((c.X - 240) / 300, (c.Y - 120) / 190)                    # tepi ingatan memudar
    c.tutup(np.clip(v - .72, 0, 1) * 1.6, (92, 56, 96), 6)
    return c


# ---------------------------------------------------------------- Bab 4: selendang di tangga, perahu pergi
def cg_perahu_malam():
    c = langit(hx("0a1026 0f1a38 17284c 243c60 3c5672 667684 9c948c cfa88c"), 112, 1.2)
    gumpal(c, 26, 18, 3, (34, 48, 78), .4, .7); gumpal(c, 52, 16, 5, (54, 72, 98), .45, .6); gumpal(c, 84, 13, 6, (128, 122, 130), .48, .5)
    gunung(c, [(300, 92, 18), (250, 100, 16), (470, 84, 26)], 9, hx("263a58 304864 40586e 526a7a 687c86"), 112, (150, 140, 136), 26)
    air(c, 112, hx("94908c 5c6c7c 36506a 203a58 122644 0a1830"), pantul=.35)
    jalur_cahaya(c, 352, 113, 180, (224, 180, 146), 26, 60, 4, .5, .35)
    # perahu kecil dengan Laras berdiri membelakangi pulau
    f = F(cahaya=(.6, -.6))
    x, y = 352, 128
    f.isi([(x - 42, y - 9, 1), (x - 26, y - 3), (x, y - 1), (x + 26, y - 4), (x + 46, y - 14, 1), (x + 34, y + 6), (x, y + 9), (x - 32, y + 5)], "wood", 1.8, 4, 1.6)
    f.gores([(x - 36, y), (x, y + 3), (x + 38, y - 4)], "wood", 0, 1)
    f.pita([(x + 38, y - 10), (x + 44, y - 32), (x + 36, y - 40)], "wood", 1.8, 2.4)
    sosok(f, x - 4, y + 2, .5, "laras", "gold", "gold", "rambut_c", "sanggul", tiup=-6, v=2.2)
    f.pita([(x + 8, y - 26), (x + 14, y - 14), (x + 22, y + 14)], "wood", 2.2, 1.8)
    f.warnai((.6, .58, .78)); f.pinggir((1, 0), (255, 176, 100), 0)
    c.blit(f, 0, 0)
    lentera_gantung(c, x + 36, y - 33, .75, .7)
    c.sinar(x + 34, y - 32, 40, (255, 140, 60), .4)
    jalur_cahaya(c, x + 36, y + 9, 190, (250, 150, 80), 4, 16, 6, .8, .7)
    jalur_cahaya(c, x - 2, y + 9, y + 26, (22, 24, 48), 40, 60, 7, .9, .6)
    for k in (1, 2, 3):                                                      # ekor riak ke arah pulau
        for i in range(60):
            for sg in (-1, 1):
                a, b = int(x - 20 - i * 2.2 * k), int(y + 6 + i * .13 * k * 2 + sg * i * .1)
                if 0 <= a < W and i % 5 < 3: c.px[b, a] = (120, 134, 146)
    # tangga batu basah
    f = F(cahaya=(.6, -.8))
    for i, (yy, xr) in enumerate(((86, 74), (112, 128), (142, 190), (178, 256), (220, 330))):
        h = 26 + i * 6
        f.isi([(-6, yy, 1), (xr, yy, 1), (xr + 14, yy + 9 + i * 1.5, 1), (-6, yy + 9 + i * 1.5, 1)], "stone", 3.0, 3, .6, halus=False)
        f.isi([(-6, yy + 9 + i * 1.5, 1), (xr + 14, yy + 9 + i * 1.5, 1), (xr + 14, yy + h + 12, 1), (-6, yy + h + 12, 1)], "stone", 1.6, 4, .8, halus=False)
    n = noise(W, H, 3, 6, 1.6)
    f.dark(f.a & (n > .72), (.8, .8, .86))
    f.put(f.a & (noise(W, H, 7, 9, 1) > .9) & (f.px.sum(-1) > 330), "stone", 5)
    for i, x0 in enumerate((40, 96, 30, 150, 80, 200)):
        yy = (95, 124, 124, 155, 155, 192)[i]
        f.gores([(x0, yy), (x0 + 2, yy + 9), (x0 - 1, yy + 22)], "stone", 0, 1)
    f.warnai((.50, .58, .86))
    f.sinar(28, 118, 170, (255, 150, 80), .5)
    c.blit(f, 0, 0)
    # tiang dan lentera beranda
    f = F()
    f.pita([(12, -6), (12, 120)], "redwood", 2, 12, kuat=1.6); f.isi([(-6, -6, 1), (120, -6, 1), (104, 6), (66, 15), (-6, 20, 1)], "roof", 2, 4, 1.6)
    for a in range(0, 110, 9): f.gores([(a, -4), (a - 4, 15 - a * .1)], "roof", 1, 1)
    f.warnai((.6, .55, .7)); c.blit(f, 0, 0)
    c.px[14:34, 46] = (40, 26, 40)
    lentera_gantung(c, 46, 42, 1.5, .8)
    # selendang merah terlipat rapi dengan surat
    f = F(cahaya=(-.5, -.8))
    atas = [(84, 134, 1), (168, 134, 1), (182, 146, 1), (70, 146, 1)]
    f.isi([(70, 144, 1), (182, 144, 1), (182, 163), (179, 167, 1), (73, 167, 1), (70, 163)], "merah", 2.3, 5, 1.2)
    for yy in (151, 157, 162):                                               # tepi lipatan bertumpuk
        f.gores([(70, yy), (181, yy)], "merah", 0, 1); f.gores([(72, yy + 1), (180, yy + 1)], "merah", 4, 1)
    f.isi(atas, "merah", 3.4, 5, 1, halus=False)
    f.gores([(82, 137), (170, 137)], "gold", 4, 1); f.gores([(75, 143), (177, 143)], "gold", 4, 1); f.gores([(75, 144), (177, 144)], "gold", 2, 1)
    m = f.isi([(134, 141, 1), (166, 141, 1), (168, 160), (171, 186, 1), (137, 189, 1), (135, 162)], "merah", 3.1, 6, 1.8)   # ujung terjuntai
    f.gores([(136, 178), (170, 175)], "gold", 4, 2, dalam=m); f.gores([(136, 173), (169, 170)], "gold", 3, 1, dalam=m)
    f.gores([(144, 143), (145, 165), (147, 187)], "merah", 2, 1.4, dalam=m); f.gores([(157, 143), (158, 165), (161, 186)], "merah", 2, 1.4, dalam=m)
    for i in range(12): f.gores([(138 + i * 3, 189 - i * .25), (138 + i * 3 + i % 2, 195)], "gold", 3 + i % 2, 1)
    m = f.isi([(88, 124, 1), (124, 127, 1), (118, 144, 1), (80, 141, 1)], "bone", 4.0, 5, .8, halus=False)
    for i in range(4): f.gores([(92 - i * 2, 128 + i * 3), (116 - i * 5 % 9, 130 + i * 3)], "wood", 2, 1, dalam=m)
    f.warnai((.86, .74, .8)); f.sinar(46, 60, 170, (255, 160, 80), .5)
    f.px, f.a = np.roll(f.px, -14, 0), np.roll(f.a, -14, 0)
    c.blit(f, 0, 0)
    hujan(c, 210, (150, 172, 196), 4, (6, 14), .2, .35)
    for a, b in ((60, 178), (200, 150), (220, 184), (30, 146), (120, 180), (110, 116)):
        c.px[b, a - 3:a + 4:2] = (190, 200, 216); c.px[b - 1, a] = (210, 220, 230)
    return c


def sisik(f, m, rp, v=1, w=8, h=5):
    """Pola sisik bertumpuk di dalam topeng."""
    b = f.Y // h
    u, d = (f.X + (b % 2) * (w // 2)) % w - w / 2 + .5, f.Y % h
    f.put(m & (np.abs(np.hypot(u, d * w / 2 / h) - w / 2 + .6) < .6), rp, v)
    f.put(m & (d == 1) & (np.abs(u + 1) < 1), rp, 5)


# ---------------------------------------------------------------- Bab 4: jiwa Tirta naik, naga menunduk
def cg_naga():
    c = langit(hx("060a20 0a1430 10244a 183a60 22567a 347a8e 66a4a4 a8ccb8"), 150, 1.15)
    bintang(c, 150, 100, 5)
    gumpal(c, 30, 20, 3, (20, 40, 74), .4, .7); gumpal(c, 66, 18, 5, (34, 74, 104), .42, .6); gumpal(c, 104, 16, 7, (86, 140, 150), .48, .5)
    awan(c, 140, 13, hx("1a4060 24587a 3a7a90 62a0a4 9cc8ba"), 34, (8, 20), 5)
    air(c, 144, hx("7ab4ac 3a7a8c 1e5270 123854 0a2240 061430"), pantul=.4)
    # jejak jiwa: garis cahaya naik berputar ke langit
    jejak = [(150 + np.sin(k * .16) * (3 + k * .28), 104 - k * 1.9) for k in range(58)]
    for i, (x, y) in enumerate(jejak):
        c.sinar(x, y, 9 + i * .14, (255, 220, 140), .22 * (1 - i / 80), tingkat=5)
    # lengkung tubuh naga di laut
    g = F(cahaya=(-.8, -.6))
    for p, w in (([(214, 176), (226, 134), (262, 122), (292, 140), (300, 180)], 26), ([(420, 190), (432, 150), (462, 138), (500, 156)], 36)):
        m = g.pita(p, "scale_n", 2.6, w * .8, w * .9, w, 2.4, 7)
        sisik(g, m & ~tepi_dalam(m), "scale_n")
        P = kurva(p, False, 6)
        for a, b in P[2:-2:2]:
            g.isi([(a - 5, b - w * .42), (a + 1, b - w * .42 - 12, 1), (a + 6, b - w * .4)], "merah", 3, 2, 1.6)
    g.a &= g.Y < 162 + np.sin(g.X * .7) * 1.4
    g.warnai((.62, .74, .84))
    c.blit(g, 0, 0)
    for x0, x1 in ((206, 246), (282, 322), (404, 480)):
        for y in range(160, 170):
            for x in range(x0, x1):
                if (x * 3 + y * 7) % 11 < 9 - (y - 160): c.px[y, x] = (150, 206, 200) if y < 164 else (70, 134, 150)
    jalur_cahaya(c, 158, 150, 200, (255, 224, 150), 5, 20, 4, .8, .7)
    # leher dan kepala
    f = F(cahaya=(-.8, -.5))
    for q in ([(360, 80), (404, 60), (440, 74), (452, 60, 1), (452, 84), (476, 88, 1), (458, 104), (478, 122, 1), (452, 126), (466, 152, 1), (430, 150), (430, 176, 1), (400, 146), (370, 130)],):
        m = f.isi(q, "merah", 2.6, 8, 2.4)
        for a, b, d, e in ((384, 84, 446, 70), (390, 96, 466, 92), (392, 108, 466, 122), (388, 120, 450, 146), (376, 126, 424, 168)):
            f.gores([(a, b), ((a + d) / 2, (b + e) / 2 - 4), (d, e)], "merah", 1, 2.4, 1, m); f.gores([(a, b - 3), ((a + d) / 2, (b + e) / 2 - 8), (d, e - 3)], "merah", 5, 1, dalam=m)
    m = f.isi([(388, 92), (420, 104), (446, 138), (462, 180), (474, 280, 1), (392, 280, 1), (396, 200), (384, 158), (352, 134)], "scale_n", 2.8, 12, 2.6)
    sisik(f, m & ~tepi_dalam(m), "scale_n", 1, 10, 6)
    b = f.isi([(356, 134), (384, 158), (396, 200), (392, 280, 1), (414, 280, 1), (414, 200), (402, 158), (376, 132)], "bone", 3.0, 6, 1.8)
    for k in range(9): f.gores([(362 + k * 5 - max(0, k - 5) * 5, 142 + k * 13), (386 + k * 4 - max(0, k - 5) * 4, 136 + k * 13)], "bone", 1, 1.4, dalam=b)
    for q in ([(344, 70), (372, 50), (404, 44), (432, 22, 1), (412, 58), (380, 66), (358, 80)], [(384, 50), (388, 34), (402, 20, 1), (400, 40), (396, 52)]):    # tanduk
        m = f.isi(q, "gold", 3, 4, 2.4)
    f.gores([(352, 72), (380, 57), (410, 50)], "gold", 5, 1); 
    f.isi([(250, 122), (290, 128), (334, 128), (362, 132), (350, 150), (312, 152), (272, 142), (254, 134)], "scale_n", 2.2, 6, 2)
    f.isi([(258, 134), (290, 143), (330, 149), (308, 156), (276, 148)], "bone", 3, 4, 1.6)
    m = f.isi([(236, 112), (240, 98), (252, 92), (264, 95), (286, 91), (300, 78), (322, 66), (352, 66), (382, 82), (394, 108), (378, 130), (346, 134), (300, 128), (262, 126), (242, 122)], "scale_n", 3.0, 12, 2.6)
    sisik(f, m & ~tepi_dalam(m) & (f.X > 338) & (f.Y > 82), "scale_n", 1, 9, 6)
    f.gores([(242, 122), (270, 121), (306, 126), (338, 124), (352, 114)], "scale_n", 0, 1.6)                         # garis mulut
    f.gores([(246, 123), (272, 122), (306, 127)], "scale_n", 0, 2)
    for a in (256, 268, 282, 296): f.isi([(a, 123, 1), (a + 5, 123, 1), (a + 3, 130, 1)], "bone", 5, 1, 0)
    f.isi([(244, 98), (252, 90), (262, 94), (258, 103), (248, 104)], "scale_n", 3.6, 3, 2); f.gores([(247, 101), (252, 99), (255, 101)], "scale_n", 0, 2)
    f.isi([(294, 84), (310, 72), (334, 72), (346, 84), (326, 82), (308, 88)], "gold", 3.2, 3, 2)                       # alis emas
    f.gores([(306, 97), (315, 102), (326, 102), (336, 95)], "scale_n", 0, 2.6); f.gores([(308, 95), (318, 98), (328, 98)], "scale_n", 5, 1)
    f.gores([(336, 95), (342, 92)], "scale_n", 0, 1.6)
    for a, b in ((312, 105), (319, 107), (326, 106)): f.gores([(a, b), (a - 1, b + 3)], "scale_n", 0, 1)
    f.gores([(266, 104), (290, 103), (304, 110), (330, 116)], "scale_n", 1, 1.6); f.gores([(268, 101), (290, 100), (300, 104)], "scale_n", 5, 1)
    f.isi([(352, 104), (372, 98), (392, 110, 1), (380, 116), (396, 130, 1), (372, 128), (356, 122)], "merah", 3.2, 4, 2)
    for q in ([(246, 106), (222, 100), (206, 116), (212, 140), (196, 158)], [(256, 112), (238, 128), (240, 152), (226, 172)]):    # sungut
        f.pita(q, "gold", 3.4, 3.4, 2.6, 1.4, 1)
    f.pinggir((-1, -1), (255, 230, 160), 1, peluang=.75)
    f.warnai((.80, .86, .92))
    f.sinar(150, 104, 230, (255, 214, 130), .5, pangkat=1.3)
    c.blit(f, 0, 0)
    # tubuh naga larut jadi butir cahaya
    r = R(3)
    t = np.clip((c.X - 400) / 90, 0, 1) * .9
    k = f.a & (noise(W, H, 1.6, 7) < t ** 1.2 * .7)
    c.px[k] = np.array(hx("e8f4c8 8ed8b8 3a8890"))[r.integers(0, 3, k.sum())]
    for _ in range(130):
        x, y = r.uniform(330, 480), r.uniform(4, 150)
        if r.random() < (x - 320) / 170: c.px[int(y), int(x)] = ((255, 246, 200), (150, 226, 190))[int(r.integers(2))]
    # batu pantai dan pemain
    n = noise(W, H, 3, 5, 2)
    tp = 168 + np.clip(c.X[0] - 130, 0, 400) * .55 + (noise(W, 1, 3, 4)[0] - .5) * 6 - np.clip(60 - c.X[0], 0, 60) * .22
    f = F(); m = f.Y >= tp[None]
    f.put(m, hx("060a1c 0c1630 142844 20405a 386478 6a9a9c"), 2.0 + (n - .5) * 1.5 - (f.Y - tp[None]) / 60 + (f.Y - tp[None] < 2) * 1.8)
    c.blit(f, 0, 0)
    f = F(cahaya=(.8, -.6))
    sosok(f, 84, 184, 1.0, tiup=-5)
    f.pita([(66, 114), (84, 128), (104, 146)], "blue", 3, 4.6, kuat=1); f.pita([(65, 113), (58, 108)], "gold", 3, 3)
    f.warnai((.55, .62, .82)); f.pinggir((1, -1), (255, 232, 170), 1); f.sinar(150, 104, 100, (255, 214, 130), .5)
    c.blit(f, 0, 0)
    # cahaya kecil: jiwa Tirta, di dalamnya kilau berbentuk ikan
    c.sinar(150, 104, 70, (255, 214, 120), .6); c.sinar(150, 104, 26, (255, 246, 200), .95, pangkat=1.1)
    f = F()
    f.isi([(141, 104), (147, 99), (155, 100), (160, 104), (167, 99, 1), (165, 105), (167, 110, 1), (160, 106), (154, 109), (146, 108)], hx("e8a850 ffd070 ffe49a fff2c4 fffbe8 ffffff"), 4.4, 3, 1)
    f.dot(145, 103, "wood", 1)
    c.blit(f, 0, 0)
    for k in range(6, 34, 4):
        for a, b in ((k, 0), (-k, 0), (0, k), (0, -k)): c.px[104 + b, 150 + a] = (255, 244, 200)
    titik(c, 60, hx("fff2c0 ffd070 c8f0d0"), (90, 6, 230, 150), 4, .15)
    return c


# ---------------------------------------------------------------- Bab 5: Laras di jangkar nadi, kota terkubur
def cg_kota_kubur():
    c = langit(hx("1a1020 2a1826 40242c 5c3630 7a4c38 8e6040 7a5038 5a3a30"), 200, .9)
    n = noise(W, H, 5, 3, 3)
    r = R(6)
    c.dark(n > .66, (.86, .84, .88))
    # rusuk naga raksasa menyangga langit-langit pasir
    f = F(cahaya=(.2, -.9))
    for i, x in enumerate((186, 250, 314, 384, 462)):
        f.pita([(x - 46, 196), (x - 40, 110), (x - 8, 44), (x + 44, 6), (x + 90, -10)], "bone", 2.6, 13, 10, 6, 2)
    f.pita([(150, 2), (260, 10), (380, 4), (490, 8)], "bone", 2.4, 14, kuat=1.8)
    f.warnai((.44, .34, .38), (14, 8, 8)); c.blit(f, 0, 0)
    c.tutup(np.clip((c.Y - 60) / 120, 0, 1) * .5, (120, 78, 52), 6)
    # bangunan karam
    def rumah(x, y, w, h, cl, jd):
        g = F(cahaya=(-.3, -.8)); rp = hx(cl)
        g.rect(x, y, w, h, rp, 2); m = g.a.copy()
        g.put(m & (noise(W, H, 2.4, int(x) + 20) > .7), rp, 1); g.put(m & (g.X < x + 3), rp, 3)
        g.rect(x - 3, y - 4, w + 6, 5, rp, 4); g.rect(x - 3, y, w + 6, 1, rp, 1)
        for j in range(int(h / 26)):
            for i in range(int((w - 8) / 16)):
                a, b = x + 7 + i * 16, y + 8 + j * 26
                g.isi([(a, b + 13, 1), (a, b + 3), (a + 4, b), (a + 8, b + 3), (a + 8, b + 13, 1)], rp, 0, 2, 0); g.rect(a - 1, b + 13, 11, 1, rp, 4)
        if h > 100 and x > 0 or w == 50:
            g.isi([(x + w * .2, y - 3, 1), (x + w * .2, y - w * .2), (x + w * .5, y - w * .42), (x + w * .8, y - w * .2), (x + w * .8, y - 3, 1)], rp, 3, 5, 1.8); g.gores([(x + w * .5, y - w * .42), (x + w * .5, y - w * .42 - 9)], rp, 4, 2, 1)
        q = noise(W, 1, 3, int(x) + 30)[0] * 16 - 8                               # atap gompal
        g.a &= ~((g.Y < y - 4 + np.maximum(0, q)[None]) & (g.X > x + w * .82))
        c.blit(g, 0, 0)
    for a in ((300, 104, 50, 90, "2c1a22 4a2e2e 6a4438 84583f 9c6c48 b88858"), (352, 90, 42, 110, "2a1822 44292c 623e36 7c523e 946646 ac7e54"), (250, 120, 46, 70, "2c1a22 503230 704a3a 8a6044 a2744e b88a5a"),
              (396, 66, 90, 140, "1e1220 34202a 4c2e30 644038 7c5442 946a4e"), (-8, 70, 74, 140, "1a101e 2e1c28 442a2e 5a3a36 70503f 8a684c")):
        rumah(*a[:4], a[4], 0)
    # jemuran membatu
    f = F()
    f.gores([(352, 92), (376, 106), (398, 98)], "wood", 1, 1); f.gores([(300, 108), (324, 118), (352, 112)], "wood", 1, 1)
    for a, b, w, h in ((360, 98, 11, 20), (376, 104, 9, 14), (388, 101, 8, 18), (308, 112, 10, 16), (326, 116, 12, 13), (341, 114, 7, 15)):
        m = f.isi([(a, b, 1), (a + w, b + 1, 1), (a + w - 1, b + h), (a + w / 2, b + h - 3), (a + 1, b + h + 1)], "stone", 2.8, 3, 1.6); f.gores([(a + w / 2, b + 3), (a + w / 2 - 1, b + h - 4)], "stone", 1, 1)
    f.warnai((.78, .62, .56)); c.blit(f, 0, 0)
    # berkas cahaya dari lubang di atas dan pasir yang jatuh
    for a0, a1, b0, b1, q in ((206, 250, 120, 300, .30), (218, 236, 170, 250, .3), (262, 272, 262, 312, .22)):
        u = np.clip(c.Y / 215.0, 0, 1)
        l, h = a0 + (b0 - a0) * u, a1 + (b1 - a1) * u
        c.layar(((c.X > l) & (c.X < h)) * q * (1.1 - u * .5), (255, 214, 140), 6)
    f = F(); f.isi([(196, -2), (206, 8), (228, 11), (252, 8), (276, 5), (284, -2)], hx("ffd890 ffe4a8 ffefc4 fff8e0 ffffff ffffff"), 3, 3, 0, garis=False); c.blit(f, 0, 0)
    for x, l in ((232, 190), (244, 180), (268, 170), (420, 60)):
        for y in range(6, l):
            for _ in range(2):
                a = int(x + r.normal(0, 1 + y * .008)); c.px[y, a] = ((255, 226, 160), (214, 164, 100))[int(r.integers(2))]
    # lantai pasir
    tp = 172 + 8 * np.sin(c.X[0] / 50.0 + 1) - 12 * np.exp(-((c.X[0] - 240) / 34.0) ** 2) + (noise(W, 1, 6, 4)[0] - .5) * 3
    m = c.Y >= tp[None]
    rp = noise(W, H, 10, 8, 1.2)
    v = 4.4 - np.abs(c.X - 230) / 90 - (c.Y - tp[None]) / 42 + (np.sin(c.Y * 1.1 + rp * 14) > .4) * .8 - .4
    c.px[m] = dith(v, hx("3a2028 5c3632 84543c b07c4c d8a864 f4d490"))[m]
    # jangkar nadi: tiang batu terpotong rata
    f = F(cahaya=(.7, -.7))
    m = f.isi([(84, 62, 1), (178, 62, 1), (186, 230, 1), (76, 230, 1)], "stone", 2.4, 10, 2.2, halus=False)
    s2 = noise(W, H, 2.4, 12, 5)
    f.put(m & (s2 > .74) & ~tepi_dalam(m), "stone", 1)
    f.isi([(84, 62), (104, 54), (131, 52), (158, 54), (178, 62), (158, 70), (131, 72), (104, 70)], "stone", 4.2, 5, .8)
    for q in (.72, .46, .2): f.gores([(131 + np.cos(a) * 42 * q, 62 + np.sin(a) * 8.6 * q) for a in np.linspace(0, 6.28, 14)], "stone", 2, 1)
    for y in (84, 206):
        f.gores([(83 - y * .02, y), (131, y + 9), (180, y)], "stone", 0, 1.6); f.gores([(83, y + 2), (131, y + 11), (180, y + 2)], "stone", 4, 1, dalam=m)
    for i, a in enumerate((94, 166)):                                            # ukiran nadi, padam
        for y in range(100, 200, 24):
            f.gores([(a - 4, y), (a + 4, y + 5), (a - 4, y + 11), (a + 4, y + 17)], "qi", 1, 1.4)
    f.warnai((.92, .74, .68)); f.sinar(240, 60, 130, (255, 210, 140), .4)
    c.blit(f, 0, 0)
    # Laras bersandar, terikat, tetap tersenyum
    t = F(cahaya=(.75, -.65))
    x, y = 138, 104
    laras_belakang(t, x, y, 1.1)
    jubah(t, x, y, 1.1, "laras", "gold", "bone", sabuk="gold", lebar=.9)
    lengan(t, [(108, 150), (98, 176), (92, 204)], "laras", 20, 22, 20); lengan(t, [(168, 150), (178, 176), (186, 204)], "laras", 16, 20, 20)
    laras(t, x, y, 1.1, mata="sayu", mulut="senyum", nada=1.2, rona=False)
    for q in ([(120, 74), (112, 90), (116, 108)], [(156, 80), (164, 96), (160, 116)], [(150, 74), (156, 84), (153, 92)]): t.gores(q, "rambut_c", 1, 1.4, 1)     # rambut lepas
    t.dot(x + 6, y + 15, "merah", 1); t.dot(x + 9, y + 16, "merah", 3)
    for u, z in ((100, 118), (130, 98)): t.gores([(u, z), (u + 5, z + 2)], "sand", 2, 1.4)
    t.warnai((.94, .8, .76))
    t.pinggir((1, -1), (255, 226, 160), 1)
    c.blit(t, 0, 0)
    f = F(cahaya=(.7, -.7))
    for i, y in enumerate((158, 166, 174)):
        q = [(80, y - 7 + i), (104, y + 2), (138, y + 6), (170, y + 1), (184, y - 7 + i)]
        m = f.pita(q, "sand", 2.6, 6, kuat=1.6)
        P = kurva(q, False, 9)
        for a, b in P: f.gores([(a - 2, b + 2), (a + 2, b - 2)], "sand", 1, 1, dalam=m)
    f.warnai((.8, .66, .6)); c.blit(f, 0, 0)
    titik(c, 90, hx("ffe8b0 f0c078 c89058"), (150, 0, 330, 190), 7, .1)
    c.tutup(np.clip(np.hypot((c.X - 210) / 330, (c.Y - 90) / 210) - .55, 0, 1) * 1.1, (24, 12, 26), 6)
    return c


# ---------------------------------------------------------------- Bab 6: Kirana di dalam es
def cg_kirana():
    c = langit(hx("16285a 1e3a74 2c5490 4474ac 6496c4 8cb6d8"), 190, .9)
    f = F(cahaya=(0, -.9))
    for x, w, cl in ((30, 34, 0), (108, 22, 1), (404, 24, 1), (462, 38, 0)):                             # pilar aula es
        m = f.isi([(x - w / 2 - 6, -5, 1), (x + w / 2 + 6, -5, 1), (x + w / 2, 30), (x + w / 2 - 2, 120), (x + w / 2 + 8, 200, 1), (x - w / 2 - 8, 200, 1), (x - w / 2 + 2, 120), (x - w / 2, 30)], "ice", 1.8 + cl * .6, 6, 1.4)
        for q in (-.24, .1, .3): f.gores([(x + w * q, 0), (x + w * q * .8, 100), (x + w * q * 1.2, 200)], "ice", 1 if q < 0 else 4, 1.4, dalam=m)
    r = R(4)
    for _ in range(34):
        x, l = r.uniform(0, W), r.uniform(8, 40)
        f.isi([(x - 3 - l * .06, -3, 1), (x + 3 + l * .06, -3, 1), (x, l, 1)], "ice", 3, 2, 2)
    f.warnai((.66, .74, .9)); c.blit(f, 0, 0)
    c.sinar(262, 60, 230, (190, 230, 255), .5)
    m = c.Y > 184; c.px[m] = dith(3 - (c.Y - 184) / 26 + (noise(W, H, 12, 3, 1.4) - .5) * 1.4, hx("1c3468 2e5490 4c7cb4 7aa8d4 b0d4ec"))[m]
    # bongkahan es
    es = [(156, 230, 1), (150, 120, 1), (166, 44, 1), (196, 10, 1), (258, -8, 1), (330, 4, 1), (366, 52, 1), (374, 130, 1), (366, 230, 1)]
    k = F(cahaya=(-.5, -.8))
    b = k.isi(es, "ice", 3.6, 20, .8, garis=False, halus=False)
    k.px[b] = dith(3.6 - np.hypot(k.X - 240, k.Y - 70) / 62, hx("3e78b4 62a0d0 8ec4e4 b8e0f2 dcf4fc"))[b]
    t = F(cahaya=(-.5, -.8))
    x, y = 262, 82
    kirana_belakang(t, x, y, 1.2, [(-8, -26), (-24, -20), (-32, -4), (-46, 8), (-62, 6, 1), (-54, 20), (-66, 34), (-78, 34, 1), (-60, 50), (-58, 70, 1), (-40, 60), (-26, 72), (-10, 58), (10, 60), (26, 66), (44, 58), (60, 62, 1), (54, 46), (72, 34, 1), (56, 26), (60, 8, 1), (40, 6), (30, -8), (20, -22)])
    for q in ([(-22, -10), (-40, 14), (-58, 12)], [(-22, 6), (-42, 32), (-66, 36)], [(-20, 24), (-36, 48), (-52, 58)], [(22, 0), (40, 14), (54, 14)], [(22, 14), (40, 32), (60, 36)], [(18, 30), (34, 48), (50, 56)]):
        z = [(x + a * 1.2, y + d * 1.2) for a, d in q]
        t.gores(z, "rambut_k", 1, 1.4, 1); t.gores([(a, d - 3) for a, d in z], "rambut_k", 5, 1.4, 1)
    jubah(t, x, y, 1.2, "kirana", "white", "white", "kulit_k", v=3, sabuk="ice", lebar=.88); bulu_kirana(t, x, y, 1.2)
    kirana(t, x, y, 1.2, ekor=[[(-17, -22), (-34, -24), (-46, -12), (-62, -20)], [(-16, -21), (-34, -10), (-44, 2), (-60, -4)]], mulut="o", nada=1.2)
    lengan(t, [(228, 134), (212, 162), (206, 150), (206, 136)], "kirana", 20, 24, 22); lengan(t, [(294, 132), (318, 160), (326, 146), (326, 134)], "kirana", 18, 22, 22)
    t.warnai((.9, .95, 1.0), (4, 8, 8))
    t.a &= b
    k.blit(t, 0, 0)
    # telapak menempel di es
    h = F(cahaya=(-.5, -.8))
    tangan(h, 205, 122, 1.25, -.12, "kulit_k"); h2 = F(cahaya=(.5, -.8)); tangan(h2, 326, 120, 1.25, -.12, "kulit_k"); h2.balik(326)
    k.sinar(205, 114, 34, (255, 255, 255), .55); k.sinar(326, 112, 34, (255, 255, 255), .55)
    k.blit(h, 0, 0); k.blit(h2, 0, 0)
    # bidang pecahan, kilap, gelembung, retak
    for q, a in (([(166, 44), (196, 10), (214, 60), (176, 130), (150, 120)], .26), ([(330, 4), (366, 52), (374, 130), (346, 150), (344, 60)], .2), ([(196, 10), (258, -8), (300, 0), (262, 26), (212, 40)], .24), ([(150, 120), (176, 130), (190, 230), (156, 230)], .16)):
        z = topeng(q); k.layar(z * a, (255, 255, 255), 5); 
        for u, w in zip(q, q[1:] + q[:1]): k.line(*u, *w, hx("d8f2fc e8f8ff f4fcff ffffff ffffff ffffff"), 2)
    for u in (232, 240, 352): k.layar(((k.X + k.Y * .5 - u - 40 > 0) & (k.X + k.Y * .5 - u - 40 < (10 if u != 240 else 3))) * .3, (255, 255, 255), 5, b)
    for _ in range(46):
        a, d = int(r.uniform(160, 366)), int(r.uniform(14, 200))
        if b[d, a]: k.px[d, a:a + 2] = (250, 255, 255); k.px[min(H - 1, d + 1), a:a + 1] = (120, 170, 214)
    for q in ([(166, 60), (180, 76), (176, 92), (192, 104)], [(180, 76), (194, 74)], [(368, 80), (354, 92), (358, 108), (348, 116)]): k.gores(q, "white", 5, 1)
    k.a &= b
    k.put(tepi_dalam(b), "ice", 1); z = np.roll(tepi_dalam(b), (1, 1), (0, 1)) & b; k.put(z, "ice", 5)
    c.blit(k, 0, 0)
    c.sinar(262, 74, 190, (200, 236, 255), .2, m=~b)
    # pemain di depan es, membelakangi kita
    p = F(cahaya=(.8, -.4))
    pemain_belakang(p, 74, 112, 1.12, tiup=-2)
    p.warnai((.40, .50, .80)); p.pinggir((1, 0), (206, 238, 255), 2); p.sinar(250, 90, 200, (150, 210, 255), .35)
    c.blit(p, 0, 0)
    titik(c, 70, hx("ffffff d0ecfa a8d0ec"), (0, 0, 480, 200), 5, .15)
    return c


def aurora(c, tirai, seed=3):
    """Tirai cahaya: [(garis bawah, tinggi, warna bawah, warna atas, kadar)]."""
    for i, (p, tg, w0, w1, q) in enumerate(tirai):
        P = kurva(p, False, 60)
        y0 = np.interp(c.X[0], P[:, 0], P[:, 1])
        g = noise(W, 1, 2.2, seed + i)[0] * .5 + noise(W, 1, 12, seed + 9 + i)[0] * .7
        h = tg * (.5 + g * .7)
        u = (y0[None] - c.Y) / h[None]
        t = np.where((u >= 0) & (u <= 1), np.clip(1 - u, 0, 1) ** 1.3 * np.clip(u * 9, 0, 1), 0) * (.35 + g[None] * .75) * q
        for w, z in ((w0, np.clip(1 - u * 1.5, 0, 1)), (w1, np.clip(u * 1.6, 0, 1))):
            c.layar(t * z, w, 7)


def danau_es(c, y0, y1=H):
    """Danau beku: pantulan tajam, retak putih, salju tipis."""
    air(c, y0, hx("5a8cae 34648e 1e4270 142c56 0c1c40"), 7, .62, y1, .35)
    r = R(8)
    for _ in range(26):
        x, y = r.uniform(0, W), y0 + 4 + (y1 - y0) * r.random() ** 1.6
        l = 6 + (y - y0) * .5
        a = r.uniform(-.3, .3)
        for k in range(3):
            x2, y2 = x + l * r.uniform(.5, 1), y + l * a * .3
            for u in np.linspace(0, 1, int(abs(x2 - x)) + 2):
                q, w = int(x + (x2 - x) * u), int(y + (y2 - y) * u)
                if 0 <= q < W and y0 <= w < y1: c.px[w, q] = c.px[w, q] * .5 + np.array((190, 226, 240)) * .5
            x, y, a = x2, y2, a + r.uniform(-.8, .8)
    n = noise(W, H, 16, 5, 2.2)
    m = (n > .8) & (c.Y > y0 + 3) & (c.Y < y1)
    c.px[m] = c.px[m] * .55 + np.array((190, 214, 238)) * .45


HIJAU, UNGU, TOSKA = (80, 255, 170), (190, 90, 250), (70, 210, 240)


# ---------------------------------------------------------------- Bab 6: semua orang di bawah aurora
def cg_aurora():
    c = langit(hx("050820 081030 0c1a42 122a58 1c4068 2a5878"), 130)
    bintang(c, 190, 118, 6)
    aurora(c, [([(-10, 66), (90, 84), (190, 60), (300, 88), (400, 66), (490, 90)], 88, HIJAU, UNGU, 1.1), ([(-10, 100), (120, 82), (250, 106), (370, 84), (490, 104)], 66, TOSKA, HIJAU, .8), ([(120, 40), (240, 28), (360, 46), (490, 30)], 50, HIJAU, UNGU, .7)])
    gunung(c, [(30, 72, 28), (92, 92, 22), (160, 100, 20), (330, 96, 22), (400, 66, 28), (462, 84, 24)], 17, hx("1c3462 2c4c80 4870a4 78a2c8 b4d6e6"), 134, (70, 130, 160), 44)
    danau_es(c, 132)
    f = F()
    # perahu Bang Jala tertambat di es
    f.isi([(330, 122, 1), (346, 132), (384, 136), (420, 131), (440, 116, 1), (430, 142), (384, 148), (344, 142)], "wood", 2.2, 4, 1.8)
    f.gores([(338, 134), (384, 141), (430, 131)], "wood", 0, 1); f.pita([(384, 134), (385, 72)], "wood", 2.2, 3); f.isi([(388, 76, 1), (424, 88), (430, 112), (388, 122, 1)], "bone", 2.6, 6, 1.8)
    for q in (90, 101, 112): f.gores([(388, q), (408, q + 2), (430, q)], "bone", 1, 1, dalam=f.a)
    f.warnai((.46, .52, .72)); f.pinggir((-1, 0), (250, 176, 110), 0); c.blit(f, 0, 0)
    c.sinar(232, 158, 130, (255, 140, 60), .55, 62)
    # barisan duduk melingkar; api di tengah
    f = F(cahaya=(.7, -.5))
    s = .74
    def org(x, y, d, cahaya, **q):
        g = F(cahaya=cahaya); sosok(g, x, y, s, **q)
        if d: d(g, x, y)
        g.warnai((.72, .66, .80)); g.pinggir((1 if x < 232 else -1, 0), (255, 196, 120), 0); g.sinar(232, 156, 100, (255, 150, 70), .42)
        c.blit(g, 0, 0)
    kn, kr = (.8, -.5), (-.8, -.5)
    def cepol(g, x, y):                                                             # Nyai Sekar: dua gelung, kantong garam
        for a in (-8, 8): g.isi([(x + a - 4, y - 51), (x + a, y - 57), (x + a + 4, y - 51), (x + a, y - 47)], "rambut", 2.8, 2, 2)
        g.isi([(x + 9, y - 14), (x + 12, y - 22), (x + 17, y - 22), (x + 20, y - 13)], "bone", 3.6, 2, 2)
    def topi(g, x, y):                                                              # Wira: topi juru kitab dan selimut
        g.isi([(x - 9, y - 47, 1), (x - 6, y - 56), (x, y - 59), (x + 6, y - 56), (x + 9, y - 47, 1)], "black", 2.8, 3, 1.8); g.pita([(x - 9, y - 50), (x - 17, y - 53)], "black", 2.6, 4); g.pita([(x + 9, y - 50), (x + 17, y - 53)], "black", 2.6, 4); g.dot(x, y - 54, "gold", 4)
        g.isi([(x - 18, y - 2), (x - 20, y - 20), (x - 13, y - 34), (x, y - 31), (x + 13, y - 34), (x + 20, y - 20), (x + 18, y - 2), (x + 4, y - 14), (x - 4, y - 14)], "sand", 2.4, 4, 2)
    def caping(g, x, y):                                                            # Bang Jala: gulungan emas di kepala, kumis
        g.isi([(x - 9, y - 48, 1), (x - 7, y - 55), (x, y - 58), (x + 7, y - 55), (x + 9, y - 48, 1)], "black", 3, 3, 1.8); g.pita([(x - 9, y - 49), (x, y - 51), (x + 9, y - 49)], "gold", 3.4, 3.4); g.gores([(x - 4, y - 37), (x, y - 38), (x + 4, y - 37)], "hair", 1, 1.6); 
    def sup(g, x, y):
        g.isi([(x + 8, y - 16, 1), (x + 24, y - 16, 1), (x + 21, y - 8), (x + 11, y - 8)], "tembaga", 2.8, 3, 2)
    org(112, 170, caping, kn, rp="cloth_r", kerah="gold", sabuk="gold", gaya="pendek", duduk=True, muka="biasa")
    org(158, 162, cepol, kn, rp="teal", kerah="gold", sabuk="gold", gaya="pendek", duduk=True, muka="biasa")
    org(200, 156, None, kn, rp="kirana", kerah="ice", sabuk="ice", rambut="rambut_k", gaya="perak", duduk=True, muka="tawa")
    org(322, 160, topi, kr, rp="blue", kerah="white", sabuk="white", gaya="pendek", duduk=True, muka="biasa")
    org(292, 156, None, kr, rp="laras", kerah="gold", sabuk="gold", rambut="rambut_c", gaya="sanggul", duduk=True, muka="tawa", tiup=6)
    org(366, 172, None, kr, rp="bayu", kerah="metal", sabuk="metal", gaya="kuda", muka="tutup", rambut="rambut_b")
    # api unggun
    f = F()
    for q in ([(214, 168), (250, 160)], [(250, 168), (214, 160)], [(218, 170), (246, 170)]): f.pita(q, "bark", 2.4, 6, kuat=1.6)
    api = hx("a81c28 e8461c fb8a20 ffcb48 fff8c8 ffffff")
    f.isi([(214, 162), (212, 146), (220, 150), (222, 128), (230, 138), (236, 116, 1), (240, 136), (247, 130), (246, 148), (253, 146), (250, 162), (232, 168)], api, 1.5, 3, 0, garis=False)
    f.isi([(219, 162), (220, 150), (226, 152), (229, 138), (235, 130, 1), (238, 146), (243, 144), (245, 160), (232, 166)], api, 2.6, 3, 0, garis=False)
    f.isi([(225, 162), (227, 152), (232, 142, 1), (236, 152), (239, 161), (232, 165)], api, 4, 3, 0, garis=False)
    c.sinar(232, 146, 46, (255, 170, 80), .6); c.blit(f, 0, 0)
    jalur_cahaya(c, 232, 172, 230, (255, 160, 80), 24, 34, 5, .8, .6)
    titik(c, 40, hx("ffd070 ff8a3a fff0b0"), (212, 60, 256, 140), 5, .1)
    g = F(cahaya=(0, -1)); sosok(g, 60, 206, .92, duduk=True)                       # pemain di sisi kita
    g.warnai((.42, .5, .78)); g.pinggir((1, -1), (255, 206, 140), 1); c.blit(g, 0, 0)
    titik(c, 60, hx("ffffff c4e0f0"), (0, 0, 480, 230), 9, .15)
    return c


def tepi_danau(tirai, langit_, kaki=138):
    """Latar bersama tiga adegan janji: aurora, puncak salju, danau beku."""
    c = langit(hx(langit_), 134)
    bintang(c, 170, 120, 11)
    aurora(c, tirai, 21)
    gunung(c, [(20, 74, 30), (88, 100, 22), (240, 98, 24), (300, 108, 18), (392, 88, 26), (466, 70, 28)], 27, hx("1a2e5c 2a487a 466c9e 749cc4 b0d0e4"), kaki, (64, 110, 150), 40)
    danau_es(c, kaki - 2)
    return c


# ---------------------------------------------------------------- Bab 6: janji, Laras
def cg_janji_laras():
    c = tepi_danau([([(-10, 60), (110, 76), (240, 54), (370, 78), (490, 58)], 80, (240, 120, 170), UNGU, .9), ([(-10, 96), (130, 80), (260, 100), (490, 84)], 50, (90, 200, 220), HIJAU, .6)], "080720 120c34 20164c 382460 583470 7c4c78")
    r = R(8)
    for q in np.sort(r.random(120)):                                                        # seribu dua ratus sekian lentera
        lentera_air(c, r.uniform(0, W), 138 + q ** 1.8 * 110, .22 + q * .9)
    for _ in range(26):
        x, y = r.uniform(0, W), r.uniform(20, 124)
        lentera_gantung(c, x, y, r.uniform(.3, .55), .3)
    # pemain (kiri, dari belakang), Laras (kanan, menghadap kiri)
    p = F(cahaya=(.8, -.3))
    pemain_belakang(p, 158, 86, 1.12, tiup=-3, pedang=False)
    p.warnai((.6, .58, .8)); p.pinggir((1, 0), (255, 190, 120), 2); p.sinar(240, 140, 150, (255, 150, 80), .35)
    c.blit(p, 0, 0)
    t = F(cahaya=(.7, -.6))                                                                 # digambar menghadap kanan lalu dicermin
    x, y = 284, 84
    laras_belakang(t, x, y, 1.15)
    jubah(t, x, y, 1.15, "laras", "gold", "bone", sabuk="gold", lebar=.88)
    lengan(t, [(253, 130), (246, 162), (258, 186), (290, 190)], "laras", 20, 24, 26)
    laras(t, x, y, 1.15, mata="sayu", mulut="senyum", nada=1.4)
    for i in range(4): t.dot(x - 20 * 1.15 + i % 2, y + i - 1, "merah", 5)                     # telinga merah
    t.balik(284)
    t.warnai((.96, .82, .86)); t.pinggir((-1, 0), (255, 206, 136), 1); t.sinar(230, 150, 130, (255, 160, 90), .35)
    c.blit(t, 0, 0)
    # satu selendang, dua leher
    f = F(cahaya=(.2, -.9))
    ujung(f, 134, 120, 188, 10, 17)
    kain(f, [(186, 118), (208, 140), (232, 146), (252, 136), (268, 124)], 11, 15, 11)
    kain(f, [(296, 118), (284, 127), (270, 127), (259, 118)], 12, 15, 11)
    kain(f, [(131, 113), (144, 122), (160, 125), (176, 122), (188, 113)], 11, 16, 11)
    f.warnai((.94, .84, .88)); f.sinar(230, 160, 110, (255, 170, 90), .3)
    c.blit(f, 0, 0)
    titik(c, 50, hx("ffe0a0 ffb060 ffffff"), (0, 10, 480, 200), 5, .15)
    return c


# ---------------------------------------------------------------- Bab 6: janji, Bayu
def cg_janji_bayu():
    c = tepi_danau([([(-10, 70), (90, 50), (210, 78), (330, 54), (490, 76)], 84, HIJAU, (60, 120, 240), 1.0), ([(-10, 104), (160, 86), (300, 106), (490, 90)], 50, TOSKA, (70, 110, 230), .7)], "040a22 081636 0e2650 183c68 285a7c 487e90")
    bulan(c, 238, 34, 14, kuat=.4)
    # batu dengan sarung tangan terlipat rapi
    f = F(cahaya=(0, -.9))
    f.isi([(196, 182), (208, 168), (236, 163), (262, 167), (276, 182), (282, 280, 1), (190, 280, 1)], "stone", 2.4, 6, 2); f.isi([(203, 172), (212, 165), (236, 161), (260, 165), (268, 173), (236, 176)], "snow", 3.4, 4, 1.4)
    f.isi([(222, 166, 1), (252, 165, 1), (254, 170, 1), (221, 171, 1)], "bayu", 3, 2, 1); f.isi([(223, 161, 1), (251, 160, 1), (253, 165, 1), (222, 166, 1)], "bayu", 3.6, 2, 1); f.gores([(246, 161), (247, 170)], "metal", 4, 1.4)
    f.warnai((.66, .78, .92)); c.blit(f, 0, 0)
    t = F(cahaya=(.5, -.8))
    x, y = 148, 78
    bayu_belakang(t, x, y, 1.15, tiup=10)
    jubah(t, x, y, 1.15, "bayu", "metal", "white", v=3, sabuk="metal", lebar=1.12)
    pelindung_bayu(t, x, y, 1.15)
    bayu(t, x, y, 1.15, mata="sayu", mulut="senyum", nada=1.0, rona=True)
    lengan(t, [(176, 126), (190, 146), (212, 149)], "bayu", 20, 18, 17)
    t.pita([(209, 142), (211, 156)], "metal", 3.4, 5, kuat=1)
    t.warnai((.84, .92, 1.0)); t.pinggir((1, -1), (180, 255, 224), 1)
    c.blit(t, 0, 0)
    p = F(cahaya=(-.6, -.7))
    pemain_belakang(p, 326, 88, 1.12, tiup=5, pedang=True)
    lengan(p, [(290, 134), (276, 148), (258, 150)], "white", 22, 20, 18)
    p.pita([(261, 142), (260, 157)], "blue", 3.2, 4, kuat=1)
    p.warnai((.6, .74, .92)); p.pinggir((-1, -1), (190, 255, 230), 1)
    c.blit(p, 0, 0)
    # dua tangan bertaut
    h = F(cahaya=(-.2, -.9))
    h.pita([(256, 151), (246, 149), (236, 148)], "kulit", 3.2, 12, 12, 9, 1.4)
    for i in range(3): h.pita([(240, 144 + i * 4), (232, 143 + i * 4), (227, 146 + i * 4)], "kulit", 3.4, 4.6, 4, kuat=1)
    h.pita([(213, 149), (224, 147), (236, 145)], "kulit", 3.6, 12, 12, 10, 1.4)
    for i in range(4): h.pita([(231, 141 + i * 3.6), (239, 141 + i * 3.6), (244, 144 + i * 3.4)], "kulit", 3.9, 4.6, 4, kuat=1)
    h.pita([(225, 144), (232, 138), (239, 137)], "kulit", 4, 5, 4, kuat=1)
    h.warnai((.94, .94, .98)); c.sinar(234, 146, 44, (220, 255, 236), .5); c.blit(h, 0, 0)
    titik(c, 110, hx("ffffff d4f0f4 a8d4e0"), (0, 0, 480, 230), 5, .2)
    return c


# ---------------------------------------------------------------- Bab 6: janji, Kirana memperlihatkan kancing
def cg_janji_kirana():
    c = tepi_danau([([(-10, 74), (100, 92), (220, 66), (340, 94), (490, 70)], 96, TOSKA, (150, 110, 255), 1.05), ([(-10, 108), (140, 96), (280, 110), (490, 98)], 56, (150, 220, 255), (230, 130, 220), .7)], "0a0c30 121846 1c2a60 2c447c 446898 74a0b8")
    c.sinar(212, 86, 170, (190, 230, 255), .35)
    # tepi salju dan pinus bersalju
    f = F()
    for x, y, s in ((24, 150, 1.0), (66, 144, .7), (452, 148, 1.05), (412, 142, .66), (478, 142, .7)):
        for i in range(5):
            w, b = (8 + i * 6) * s, y - (62 - i * 13) * s
            f.isi([(x, b - 14 * s, 1), (x + w * .6, b - 2 * s), (x + w, b + 5 * s, 1), (x, b + 3 * s), (x - w, b + 5 * s, 1), (x - w * .6, b - 2 * s)], "pine", 2.2, 4, 1.6)
            f.isi([(x, b - 14 * s, 1), (x + w * .5, b - 3 * s), (x + w * .2, b - 4 * s), (x, b - 1 * s), (x - w * .4, b - 2 * s), (x - w * .8, b + 3 * s, 1), (x - w * .5, b - 4 * s)], "snow", 3.6, 3, 1.4, garis=False)
    f.warnai((.6, .7, .9)); c.blit(f, 0, 0)
    t = F(cahaya=(-.6, -.75))
    x, y = 208, 82
    kirana_belakang(t, x, y, 1.2)
    jubah(t, x, y, 1.2, "kirana", "white", "white", "kulit_k", v=3, sabuk="ice", lebar=.9); bulu_kirana(t, x, y, 1.2)
    lengan(t, [(178, 134), (172, 164), (192, 186), (222, 186)], "kirana", 22, 26, 26)
    lengan(t, [(240, 132), (262, 164), (276, 160), (286, 138)], "kirana", 20, 26, 26)
    t.pita([(277, 138), (296, 141)], "white", 4.4, 7, kuat=1.4)
    kirana(t, x, y, 1.2, mata="besar", mulut="senyum", nada=.8)
    # tangan menjepit kancing
    t.isi([(281, 136), (279, 122), (284, 114), (294, 113), (299, 120), (297, 136)], "kulit_k", 3.4, 4, 1.4)
    for q in ([(284, 124), (290, 118), (294, 119)], [(284, 129), (291, 124), (295, 125)]): t.pita(q, "kulit_k", 3.7, 5, 4.4, kuat=1)
    t.pita([(286, 118), (289, 106), (294, 99)], "kulit_k", 3.8, 6, 4.6, kuat=1); t.pita([(296, 120), (301, 110), (303, 102)], "kulit_k", 3.6, 6, 4.6, kuat=1)
    t.warnai((.92, .95, 1.0)); t.pinggir((-1, -1), (222, 250, 255), 1); t.sinar(300, 88, 70, (255, 220, 160), .3)
    c.blit(t, 0, 0)
    # kancing di antara jari, benang pita merah
    c.sinar(300, 86, 46, (255, 214, 140), .6)
    k = F(cahaya=(-.6, -.7))
    k.gores([(302, 88), (318, 98), (324, 116), (312, 132), (318, 150), (306, 172), (290, 184)], "merah", 3, 1.6); k.gores([(302, 87), (318, 97), (324, 115)], "merah", 4, 1)
    k.isi(np.hypot(k.X - 299, k.Y - 88) < 12.4, "tembaga", 3.2, 4, 3); d = np.hypot(k.X - 299, k.Y - 88)
    k.put((d > 7.4) & (d < 8.8), "tembaga", 1); k.put(d < 7.2, "tembaga", 3)
    for a, b in ((-3, -3), (3, -2), (-2, 3), (4, 3)): k.rect(299 + a - 1, 88 + b - 1, 2, 2, "tembaga", 0)
    k.gores([(296, 85), (303, 91)], "merah", 4, 1.6); k.gores([(302, 86), (297, 91)], "merah", 3, 1.6)      # jahitan miring
    k.gores([(290, 84), (293, 80), (297, 78)], "tembaga", 5, 1.4)
    c.blit(k, 0, 0)
    titik(c, 120, hx("ffffff d8f0ff b4d8f0"), (0, 0, 480, 230), 7, .22)
    return c


# ---------------------------------------------------------------- Bab 7: Tetua Ranu di bangkunya
def cg_ranu():
    c = langit(hx("26344c 34465e 4a5e72 667a88 8a989c b0b4a8 ccc4ac"), 150)
    gumpal(c, 24, 26, 3, (52, 68, 88), .35, .7); gumpal(c, 60, 22, 5, (110, 126, 136), .42, .5)
    gunung(c, [(210, 84, 26), (270, 70, 28), (330, 92, 24), (400, 78, 26)], 19, hx("3c5064 4c6274 607886 7a9098 98a8a8"), 150, (164, 172, 164), 60)
    gumpal(c, 122, 24, 9, (176, 184, 176), .4, .55)
    # gerbang sekte dan pelataran
    f = F(cahaya=(-.4, -.8))
    for x in (300, 392):
        f.isi([(x - 6, 62, 1), (x + 6, 62, 1), (x + 7, 158, 1), (x - 7, 158, 1)], "redwood", 2.6, 4, 2); f.rect(x - 9, 154, 19, 7, "stone", 2); f.rect(x - 9, 154, 19, 1, "stone", 4)
    f.isi([(266, 66, 1), (282, 58), (296, 42, 1), (346, 38), (396, 42, 1), (410, 58), (426, 66, 1), (406, 68), (346, 64), (286, 68)], "roof", 2.8, 6, 2.2)
    for a in range(280, 416, 6): f.gores([(346 + (a - 346) * .8, 43), (a, 65)], "roof", 1, 1, dalam=f.a & (f.px[..., 0] < 90))
    f.rect(292, 72, 108, 6, "redwood", 2); f.rect(292, 72, 108, 1, "redwood", 4); f.rect(330, 66, 32, 16, "gold", 1); f.rect(332, 68, 28, 12, "redwood", 1)
    for x in (322, 370): f.pita([(x, 66), (x, 72)], "redwood", 2, 4)
    f.warnai((.64, .7, .8)); c.blit(f, 0, 0)
    m = c.Y >= 158
    c.px[m] = dith(1.2 + (c.Y - 158) / 40 + (noise(W, H, 12, 5, 1.2) - .5) * 2, hx("8a9694 6c7c82 526470 3c4c5e 2a384c"))[m]
    for a, b, rr in ((346, 172, 44), (346, 172, 58)):                                        # formasi yang meredup
        for u in np.linspace(0, 6.28, 420):
            x, y = int(a + np.cos(u) * rr), int(b + np.sin(u) * rr * .2)
            if int(u * 9) % 4 and y < H: c.px[y, x] = (214, 206, 150)
    c.sinar(346, 172, 80, (230, 214, 140), .35, 18)
    for a, b in ((250, 178), (290, 192), (420, 184), (460, 172), (380, 200), (230, 204)):        # genangan berlingkar
        for u in np.linspace(0, 6.28, 60): c.px[int(b + np.sin(u) * 2.4), min(W - 1, int(a + np.cos(u) * 9))] = (176, 190, 192)
    # beranda: tiang, atap, lentera
    f = F(cahaya=(.5, -.7))
    f.isi([(-6, -6, 1), (486, -6, 1), (486, 8, 1), (240, 13), (-6, 18, 1)], "wood", 1.6, 4, 1.4)
    for a in range(4, 480, 15): f.rect(a, 6, 7, 11 - a // 70, "wood", 2); f.rect(a, 6, 1, 11 - a // 70, "wood", 3)
    f.isi([(4, 12, 1), (24, 12, 1), (25, 280, 1), (3, 280, 1)], "redwood", 2.2, 5, 2)
    f.isi([(24, 40, 1), (54, 16, 1), (46, 14, 1), (24, 28, 1)], "redwood", 1.8, 3, 1)
    f.warnai((.62, .62, .74)); c.blit(f, 0, 0)
    c.px[15:30, 236] = (40, 30, 40); lentera_gantung(c, 236, 37, 1.3, .6)
    # bangku basah
    f = F(cahaya=(-.2, -.9))
    f.isi([(34, 168, 1), (286, 168, 1), (292, 178, 1), (28, 178, 1)], "wood", 3.4, 4, .8, halus=False); f.isi([(28, 178, 1), (292, 178, 1), (292, 188, 1), (28, 188, 1)], "wood", 1.8, 3, .8, halus=False)
    f.put(f.a & (noise(W, H, 9, 4, .8) > .74) & (f.Y < 178) & (f.Y > 169), "stone", 5)
    f.warnai((.7, .74, .84)); c.blit(f, 0, 0)
    # Tetua Ranu
    t = F(cahaya=(.55, -.75))
    x, y = 122, 78
    jubah(t, x, y, 1.18, "purple", "gold", "white", v=2.8, lebar=1.05)
    lengan(t, [(88, 128), (80, 152), (96, 170), (132, 168)], "purple", 24, 28, 28, v=2.8); t.pita([(133, 158), (139, 178)], "gold", 3, 4, kuat=1)
    lengan(t, [(154, 126), (170, 148), (164, 168), (142, 172)], "purple", 20, 26, 26, v=2.6)
    tangan(t, 143, 169, 1.05, .1, bentuk="genggam")
    ranu(t, x, y, 1.18, mulut="senyum")
    t.warnai((.84, .84, .94)); t.sinar(236, 40, 170, (255, 190, 120), .4); t.pinggir((1, -1), (246, 226, 190), 1)
    c.blit(t, 0, 0)
    # pedang bersih tersandar, tak pernah dihunus
    f = F(cahaya=(.5, -.7))
    f.pita([(60, 250), (52, 150), (47, 96)], "teal", 2.6, 8, 8, 7, 2); f.pita([(39, 97), (55, 95)], "gold", 3.2, 5, kuat=1.4); f.pita([(47, 92), (45, 72)], "wood", 2.8, 6, kuat=1.6); f.isi(np.hypot(f.X - 45, f.Y - 69) < 4, "gold", 3.4, 2, 2)
    f.pita([(48, 114), (54, 113)], "gold", 3.4, 3, kuat=1); f.gores([(43, 72), (34, 82), (35, 96)], "merah", 3, 1.6, 3)
    f.warnai((.76, .76, .88)); c.blit(f, 0, 0)
    # dua cangkir teh di antara mereka
    f = F(cahaya=(.5, -.7))
    for x in (196, 216):
        f.isi([(x - 8, 160, 1), (x + 8, 160, 1), (x + 6, 169), (x, 172), (x - 6, 169)], "bone", 3.4, 3, 2); f.gores([(x - 6, 161), (x + 6, 161)], "wood", 3, 1)
    f.warnai((.88, .86, .92)); c.blit(f, 0, 0)
    for k in range(20):
        c.px[156 - k, int(196 + np.sin(k * .4) * 1.8)] = (206, 212, 210)
    # pemain menemani di ujung bangku
    p = F(cahaya=(-.5, -.8))
    pemain_belakang(p, 262, 102, 1.0, tiup=2)
    p.warnai((.56, .62, .78)); p.pinggir((-1, -1), (232, 216, 186), 1)
    c.blit(p, 0, 0)
    luar = (c.Y > 18) & ~p.a & ~t.a
    hujan(c, 170, (206, 216, 220), 6, (6, 14), .15, .42, luar)
    for x in range(30, 480, 23):                                                             # tetes dari cucuran atap
        y = 20 + (x * 37) % 120
        if luar[y, x]: c.px[y:y + 3, x] = (226, 234, 236)
    return c


def robekan(c, pts, lebar, w0=(120, 60, 200), w1=(255, 240, 255), seed=2):
    """Luka Langit: celah bergerigi bercahaya dengan jurang bintang di dalamnya."""
    P = kurva(pts, False, 40)
    r = R(seed)
    n = len(P)
    g = noise(n, 1, 1.6, seed)[0] - .5; g2 = noise(n, 1, 1.6, seed + 1)[0] - .5
    T = np.gradient(P, axis=0); T /= np.hypot(*T.T)[:, None] + 1e-6
    N = np.c_[-T[:, 1], T[:, 0]]
    w = np.sin(np.linspace(0, np.pi, n)) ** .8 * lebar
    a, b = P + N * (w * (.5 + g * .7) + .6)[:, None], P - N * (w * (.5 + g2 * .7) + .6)[:, None]
    m = topeng(np.r_[a, b[::-1]])
    d = ndi.distance_transform_edt(~m)
    c.layar(np.clip(1 - d / (lebar * 2.6), 0, 1) ** 2 * .75, w0, 7)
    c.layar(np.clip(1 - d / (lebar * .7), 0, 1) ** 2 * .8, (230, 150, 230), 6)
    di = ndi.distance_transform_edt(m)
    c.px[m] = dith(4.6 - di / max(2, lebar) * 13, hx("080416 160a30 2e1458 6a34a4 d890e8 ffffff"), .8)[m]
    for y, x in zip(*np.nonzero(m & (di > 4))):
        if r.random() < .03: c.px[y, x] = (240, 230, 255)
    for k in range(6, n - 6, max(5, n // 22)):                                              # retak menjalar
        for q, z in ((a, 1), (b, -1)):
            x, y = q[k]; v = N[k] * z
            for _ in range(int(r.integers(6, 8 + int(lebar)))):
                x, y = x + v[0] * 1.2 + r.normal(0, .8), y + v[1] * 1.2 + r.normal(0, .8)
                if 0 <= x < W and 0 <= y < H: c.px[int(y), int(x)] = c.px[int(y), int(x)] * .3 + np.array((236, 190, 250)) * .7
    return m


def pulau_apung(c, x, y, w, h, seed, cols="1c1838 2e2850 483c6c 6a5688 9480a8 c4aec8", pilar=()):
    """Pulau batu melayang dengan pilar patah; y = permukaan."""
    f = F(cahaya=(-.5, -.8)); r = R(seed); rp = hx(cols)
    p = [(x - w / 2, y, 1), (x + w / 2, y, 1)] + [(x + w / 2 - w * (i + .5) / 7, y + h * (1 - abs(i - 3) / 4.2) * r.uniform(.7, 1.1), 1) for i in range(7)]
    m = f.isi(p, rp, 2.2, 5, 2, halus=False)
    f.put(m & (noise(W, H, 2, seed, 6) > .66) & ~tepi_dalam(m), rp, 1); f.put(m & (f.Y < y + 2), rp, 5); f.put(m & (f.Y == y + 2), rp, 3)
    for a, t, l in pilar:
        q = f.isi([(x + a - l / 2, y, 1), (x + a - l / 2, y - t, 1), (x + a - l * .1, y - t + r.uniform(1, 5), 1), (x + a + l * .2, y - t - 3, 1), (x + a + l / 2, y - t + 4, 1), (x + a + l / 2, y, 1)], rp, 3, 3, 2, halus=False)
        for u in (-.2, .15): f.gores([(x + a + l * u, y - t + 6), (x + a + l * u, y - 1)], rp, 1, 1, dalam=q)
        f.rect(x + a - l / 2 - 2, y - 3, l + 4, 3, rp, 4)
    c.blit(f, 0, 0)


# ---------------------------------------------------------------- Bab 8: jembatan patah, teh Arga
def cg_jembatan():
    c = langit(hx("120c30 1e1444 34205e 54307a 844a90 bc6e98 ee9e98 ffd0a4"), 176, 1.05)
    bintang(c, 130, 90, 4)
    gumpal(c, 40, 20, 3, (70, 44, 110), .45); gumpal(c, 84, 18, 5, (170, 90, 150), .5)
    robekan(c, [(196, -8), (222, 22), (214, 46), (236, 78)], 15)
    pulau_apung(c, 250, 128, 40, 28, 3, pilar=((-10, 16, 5), (6, 26, 5)))
    pulau_apung(c, 188, 112, 26, 18, 5, pilar=((2, 14, 4),)); pulau_apung(c, 440, 92, 60, 40, 7, pilar=((-16, 24, 6), (4, 38, 7), (18, 14, 6)))
    awan(c, 170, 51, hx("7a4a8c a4689a d08ca0 f4b8a8 ffe2c0"), 60, (10, 24), 6)
    awan(c, 206, 55, hx("5c3a80 84508e b06e98 d898a0 f8c8b0"), 46, (12, 28), 6); awan(c, 244, 57, hx("36245e 54387c 7c5090 a4709c c898ac"), 44, (16, 34), 7)
    # jembatan: ujung kiri tempat Arga, celah, ujung kanan tempat formasi
    f = F(cahaya=(.5, -.8))
    kiri = f.isi([(-6, 156, 1), (120, 152), (222, 158, 1), (230, 166, 1), (222, 172, 1), (236, 180, 1), (218, 190, 1), (150, 196), (90, 230), (60, 280, 1), (-6, 280, 1)], "stone", 2.8, 8, 2)
    kanan = f.isi([(290, 164, 1), (300, 158, 1), (390, 152), (486, 156, 1), (486, 280, 1), (420, 280, 1), (396, 230), (350, 194), (304, 188, 1), (296, 178, 1), (302, 172, 1)], "stone", 2.6, 8, 2)
    for m in (kiri, kanan):
        f.put(m & (noise(W, H, 2.4, 6, 1.6) > .78) & ~tepi_dalam(m), "stone", 1)
    for x in range(-2, 480, 18):
        f.gores([(x, 160), (x - 4, 178)], "stone", 1, 1, dalam=kiri | kanan)
    f.gores([(-6, 176), (120, 173), (232, 178)], "stone", 1, 1.4, dalam=kiri); f.gores([(292, 178), (390, 173), (486, 177)], "stone", 1, 1.4, dalam=kanan)
    for x, y, q in ((248, 172, 6), (262, 186, 8), (276, 168, 5), (254, 200, 5), (272, 204, 7)): f.isi([(x - q, y, 1), (x, y - q * .7, 1), (x + q, y + 1, 1), (x + 2, y + q, 1)], "stone", 3, 3, 2, halus=False)
    f.warnai((.7, .56, .82)); f.sinar(372, 110, 170, (255, 230, 190), .4)
    c.blit(f, 0, 0)
    # tiang cahaya dan bayangan seseorang: bisa siapa saja yang disayang
    u = np.abs(c.X - 372)
    c.layar(np.where(c.Y < 162, np.clip(1 - u / 46, 0, 1) ** 1.2 * .6, 0), (255, 224, 180), 7)
    c.layar(np.where(c.Y < 162, np.clip(1 - u / 26, 0, 1) ** .7 * .8, 0), (255, 246, 226), 7)
    for rr, v in ((52, 1), (44, 0), (30, 1)):
        for q in np.linspace(0, 6.28, 520):
            x, y = int(372 + np.cos(q) * rr), int(161 + np.sin(q) * rr * .17)
            if (int(q * 12) % 5 or v == 0) and x < W: c.px[y, x] = (255, 252, 230); c.px[y + 1, x] = (244, 170, 150)
    s = F(); sosok(s, 372, 162, .84, gaya="pendek", tiup=2)
    k = s.a & ((noise(W, H, 1.2, 5) > np.clip((s.Y - 116) / 60, 0, 1) * .8))
    c.px[k] = dith(np.hypot((s.X - 372) / 9, (s.Y - 122) / 60), hx("8a5480 a46c8c c08ca0 dcaeb0"))[k]
    for i in range(9):                                                                       # benang nadi naik ke robekan
        x0, y0 = 352 + i * 5, 132 + (i * 7) % 24
        for q in np.linspace(0, 1, 150):
            x, y = int(x0 + (232 - x0) * q), int(y0 + (62 - y0) * q - np.sin(q * np.pi) * (26 + i * 3))
            if int(q * 60 + i) % 3: c.px[max(0, y), x] = c.px[max(0, y), x] * .3 + np.array((255, 234, 214)) * .7
    # Arga menuang teh
    t = F(cahaya=(.8, -.4))
    x, y = 96, 72
    tudung(t, x, y, 1.12)
    arga_belakang(t, x, y, 1.12)
    jubah(t, x, y, 1.12, "arga", "purple", "grey", v=3.1, lebar=1.12, sabuk="purple")
    arga(t, x, y, 1.12, mata="sayu", mulut="biasa")
    lengan(t, [(62, 124), (58, 150), (78, 166), (112, 162)], "arga", 24, 28, 26, v=3.1)
    lengan(t, [(126, 122), (146, 136), (160, 134)], "arga", 20, 24, 22, v=3.1)
    t.pita([(159, 124), (162, 145)], "purple", 3, 4, kuat=1); t.pita([(113, 153), (117, 172)], "purple", 3, 4, kuat=1)
    t.warnai((1.0, .92, 1.02), (6, 2, 8)); t.pinggir((1, -1), (255, 214, 176), 1); t.sinar(372, 110, 330, (255, 210, 180), .25)
    c.blit(t, 0, 0)
    # meja rendah, teko, dua cangkir
    f = F(cahaya=(.7, -.7))
    f.isi([(96, 170, 1), (232, 170, 1), (238, 177, 1), (90, 177, 1)], "wood", 3.2, 4, 1, halus=False); f.isi([(90, 177, 1), (238, 177, 1), (238, 183, 1), (90, 183, 1)], "wood", 1.8, 3, .8, halus=False)
    for a in (102, 222): f.isi([(a, 183, 1), (a + 9, 183, 1), (a + 7, 204, 1), (a + 1, 204, 1)], "wood", 2, 3, 1)
    for a in (186, 214): f.isi([(a - 8, 159, 1), (a + 8, 159, 1), (a + 6, 168), (a, 171), (a - 6, 168)], "bone", 3.6, 3, 2); f.gores([(a - 6, 160), (a + 6, 160)], "wood", 3, 1)
    tk = F(cahaya=(.7, -.7))
    tk.pita([(158, 130), (164, 116), (178, 116), (182, 130)], "tembaga", 2.6, 3)
    tk.pita([(182, 134), (192, 132), (195, 142)], "tembaga", 3, 6, 5, 3); tk.isi([(154, 136), (160, 126), (178, 125), (186, 134), (183, 147), (172, 151), (160, 149)], "tembaga", 3, 5, 2.4); tk.isi([(163, 126), (170, 121), (177, 125)], "tembaga", 3.6, 2, 2)
    f.blit(tk, 0, -4)
    f.gores([(195, 139), (193, 148), (188, 160)], "bone", 5, 1.6)
    tangan(f, 163, 131, .95, .5, bentuk="genggam"); tangan(f, 118, 163, .95, .2, bentuk="genggam")
    f.warnai((.96, .82, .92)); f.sinar(372, 110, 300, (255, 220, 180), .25)
    c.blit(f, 0, 0)
    for k in range(26):
        for a in (186, 214): c.px[156 - k, int(a + np.sin(k * .4 + a) * 1.9)] = (246, 214, 214)
    kelopak(c, 46, hx("ffffff f8d8e4"), (10, 10, 470, 200), 5)
    return c


# ---------------------------------------------------------------- Bab 8: di bawah Luka Langit
def cg_luka():
    c = langit(hx("0a0620 140a34 24124e 3c1e6e 5e3088 8c4a9a c072a4 f0a8b4"), 190, 1.1)
    bintang(c, 170, 130, 9)
    gumpal(c, 30, 24, 3, (60, 30, 104), .4, .6); gumpal(c, 80, 22, 5, (110, 60, 140), .45, .5); gumpal(c, 130, 16, 8, (200, 120, 170), .5, .5)
    robekan(c, [(420, -14), (356, 14), (330, 44), (276, 58), (246, 92), (206, 112)], 56, seed=4)
    c.sinar(312, 54, 210, (220, 150, 240), .35)
    pulau_apung(c, 60, 104, 74, 40, 3, pilar=((-24, 34, 8), (-4, 52, 8), (18, 22, 8))); pulau_apung(c, 440, 126, 80, 36, 5, pilar=((-22, 40, 8), (6, 18, 8), (26, 58, 9))); pulau_apung(c, 138, 74, 24, 16, 8, pilar=((0, 12, 4),))
    awan(c, 176, 61, hx("4c2c74 744690 a868a4 dc98b4 fcd4cc"), 64, (10, 26), 6)
    # pelataran batu
    f = F(cahaya=(.5, -.8))
    m = f.isi([(-6, 186, 1), (60, 178), (200, 173), (340, 176), (486, 186, 1), (486, 280, 1), (-6, 280, 1)], "stone", 2.4, 9, 1.8)
    f.put(m & (noise(W, H, 2.6, 6, 1.4) > .76) & ~tepi_dalam(m), "stone", 1)
    for i in range(-12, 13): f.gores([(210 + i * 20, 174), (210 + i * 52, 275)], "stone", 1, 1, dalam=m)
    for y in (182, 194, 212, 238): f.gores([(-6, y + 3), (210, y - 2), (486, y + 3)], "stone", 1, 1, dalam=m)
    f.warnai((.62, .48, .84)); f.sinar(230, 176, 190, (240, 180, 240), .5, 60)
    c.blit(f, 0, 0)
    # Arga terduduk membelakangi kita, menengadah; benang jiwa di tangannya
    t = F(cahaya=(.7, -.7))
    s = 1.32; x, y = 158, 206
    t.isi([(x - 60, 200), (x - 52, 190), (x + 40, 190), (x + 66, 196), (x + 74, 206), (x - 68, 208)], "arga", 1.6, 4, 1.4)
    sosok(t, x, y, s, "arga", "purple", "purple", gaya="lepas", duduk=True, tiup=-6, v=2.6)
    lengan(t, [(x + 20, y - 54), (x + 38, y - 60), (x + 50, y - 78)], "arga", 14, 18, 20, v=2.8)
    t.pita([(x + 42, y - 84), (x + 58, y - 75)], "purple", 3, 3.4, kuat=1)
    tangan(t, x + 55, y - 91, .9, .35)
    lengan(t, [(x - 20, y - 54), (x - 32, y - 36), (x - 34, y - 12)], "arga", 14, 18, 20, v=2.4)
    t.gores([(x + 6, y - 84), (x + 9, y - 66), (x + 6, y - 44)], "metal", 4, 1.8, 1)
    t.warnai((.96, .86, 1.04), (4, 0, 8)); t.pinggir((1, -1), (250, 200, 255), 2, peluang=.9)
    c.blit(t, 0, 0)
    c.sinar(x + 57, y - 100, 34, (255, 230, 255), .75)
    r = R(5)
    for i in range(12):                                                                      # benang jiwa dari tangan ke luka
        a, b = 222 + i * 14, 100 - i * 6.4
        for q in np.linspace(0, 1, 200):
            u, v = x + 57 + (a - x - 57) * q, y - 100 + (b - y + 100) * q + np.sin(q * np.pi) * (10 - i * 2.4)
            if (int(q * 80) + i) % 4: c.px[int(v), int(u)] = c.px[int(v), int(u)] * .25 + np.array((255, 236, 255)) * .75
    # pusaran kelopak: gema seseorang, belum berbentuk
    for k in range(620):
        q = k / 620
        a = q * 13 + r.normal(0, .5); rr = 6 + np.sin(q * 2.6) * 28
        u, v = int(330 + np.cos(a) * rr * .8 + r.normal(0, 3.4)), int(168 - q * 84 + np.sin(a) * rr * .26 + r.normal(0, 3))
        w = 1 + (k % 3 == 0)
        c.px[v:v + w, u:u + w + k % 2] = ((255, 255, 255), (254, 226, 240), (240, 176, 212))[k % 3]
    c.sinar(330, 124, 62, (255, 226, 246), .3)
    # pedang jatuh
    f = F(cahaya=(.5, -.8))
    f.pita([(252, 196), (330, 187)], "metal", 3, 5, 3.4, kuat=1.6); f.gores([(254, 194), (330, 186)], "white", 5, 1); f.pita([(250, 189), (254, 203)], "purple", 3, 4, kuat=1); f.pita([(250, 197), (228, 200)], "black", 3, 5, kuat=1.4)
    f.warnai((.86, .76, .98)); c.blit(f, 0, 0)
    # dua cangkir
    f = F(cahaya=(.5, -.8))
    for a in (66, 84): f.isi([(a - 7, 184, 1), (a + 7, 184, 1), (a + 5, 192), (a, 194), (a - 5, 192)], "bone", 3.2, 3, 2); f.gores([(a - 5, 185), (a + 5, 185)], "wood", 2, 1)
    f.warnai((.8, .68, .9)); c.blit(f, 0, 0)
    kelopak(c, 60, hx("ffffff f4c4dc"), (0, 10, 480, 210), 6)
    return c


def benda(nama, frame=None, skala=1):
    """Gambar permainan yang sudah ada sebagai lapisan (kerapatan piksel sama)."""
    a = np.array(Image.open(ART / (nama + ".png")).convert("RGBA"))
    if frame: a = a[:, frame[0] * frame[1]:(frame[0] + 1) * frame[1]]
    f = F(a.shape[1], a.shape[0]); f.px[:], f.a[:] = a[..., :3], a[..., 3] > 127
    return f


# ---------------------------------------------------------------- Bab 8: pagi lagi di Pulau Embun
def cg_akhir():
    c = langit(hx("5a7cb0 7a9cc4 a4bccc d4ccbc f8d4a0 ffe4b0 fff2d0"), 128)
    c.sinar(330, 96, 240, (255, 236, 180), .8)
    c.px[np.hypot(c.X - 330, c.Y - 92) < 20] = (255, 254, 238)
    awan(c, 78, 33, hx("c49aa0 e4b8a4 fad4ae ffecc8 fffaec"), 12, (7, 15), 7, .4, 380, 500); awan(c, 60, 37, hx("a8a8bc ccc0bc ecd6be fff0d4 fffaf0"), 12, (6, 14), 6, .4, 150, 260)
    gunung(c, [(196, 72, 26), (250, 90, 22), (420, 76, 28), (474, 62, 26), (140, 84, 24)], 29, hx("6c88a0 809cac 9cb0b0 bcc4b4 e0d4b8"), 128, (250, 224, 180), 60)
    air(c, 118, hx("fce4b4 c8ccb4 8cb0b4 5c94a4"), pantul=.4, y1=134); jalur_cahaya(c, 330, 119, 133, (255, 252, 226), 10, 22, 4, .9, .8)
    # bukit makam yang tenang, bangunan sekte
    for a in ((90, 122, 60, 18), (420, 122, 90, 22), (240, 128, 120, 8)):
        f = F(cahaya=(.6, -.7)); f.isi([(a[0] - a[2], 140, 1), (a[0] - a[2] * .5, a[1] - a[3] * .4), (a[0], a[1] - a[3]), (a[0] + a[2] * .5, a[1] - a[3] * .4), (a[0] + a[2], 140, 1)], "grass", 3, 8, 2); f.warnai((.92, .92, .84), (14, 12, 4)); c.blit(f, 0, 0)
    r = R(3)
    for x, y, nm, fr in ((398, 122, "tree_pine", 0), (446, 116, "tree_pine", 1), (470, 126, "tree_pine", 2), (212, 134, "tree_oak", 1)):
        b = benda(nm, (fr, 40 if "pine" in nm else 48)); b.warnai((.86, .84, .82), (18, 14, 8)); c.blit(b, x - b.w // 2, y - b.h + 2)
    for nm, x, y in (("b_pagoda", 118, 134), ("b_hall", 30, 146), ("b_house", 372, 142)):
        b = benda(nm); b.warnai((.94, .9, .84), (12, 8, 0)); b.pinggir((1, -1), (255, 240, 200), 0, peluang=.5); c.blit(b, x - b.w // 2, y - b.h)
    m = c.Y >= 134 + (noise(W, 1, 5, 4)[0] - .5)[None] * 3
    n = noise(W, H, 8, 5, 1.6)
    c.px[m & ~((c.px == 0).all(-1))] = c.px[m & ~((c.px == 0).all(-1))]
    lantai = c.Y >= 142
    c.px[lantai] = dith(4.0 - (c.Y - 142) / 34 + (n - .5) * 1.4, hx("6c625c 8c8070 b0a084 d0be98 ecdcb0 fcf0cc"))[lantai]
    for y in (150, 160, 173, 190, 212, 240): c.px[y, ::1] = (c.px[y] * .82).astype(np.uint8)
    for i in range(-14, 15):
        for y in range(142, H):
            x = int(250 + i * (16 + (y - 142) * .5))
            if 0 <= x < W and (i + y // 12) % 2: c.px[y, x] = (c.px[y, x] * .84).astype(np.uint8)
    # kolam ikan mas berbelang
    f = F(cahaya=(.4, -.8))
    e = lambda q: ((f.X - 418) / (56 + q)) ** 2 + ((f.Y - 164) / (15 + q * .5)) ** 2 < 1
    f.isi(e(6), "stone", 3.6, 4, 1.8); f.put(e(0), "water", 3); f.put(e(0) & (noise(W, H, 9, 3, 1.2) > .6), "water", 4); f.put(e(0) & ~e(-2), "water", 1)
    f.isi([(396, 163), (404, 158), (416, 158), (424, 161), (433, 156, 1), (430, 163), (434, 168, 1), (424, 165), (412, 168), (402, 167)], "fur_fox", 3.6, 3, 1.4); f.isi([(408, 159), (413, 158), (412, 163), (407, 163)], "white", 4.4, 2, 1); f.gores([(415, 159), (414, 166)], "black", 2, 2); f.dot(400, 162, "black", 0)
    for a in (12, 20): f.gores([(410 + np.cos(q) * a * 1.6, 163 + np.sin(q) * a * .42) for q in np.linspace(0, 6.28, 16)], "water", 5, 1, dalam=e(-2))
    c.blit(f, 0, 0); b = benda("lotus"); c.blit(b, 446, 150)
    # murid baru bersila
    for x, y, rp, rb, g, mk in ((158, 164, "white", "rambut", "pendek", "tutup"), (196, 161, "white", "rambut_c", "pendek", "biasa"), (234, 160, "white", "rambut", "gelung", "tutup"), (272, 161, "white", "rambut", "pendek", "tutup"), (310, 164, "white", "rambut_c", "gelung", "biasa")):
        c.tutup((((c.X - x + 6) / 24) ** 2 + ((c.Y - y) / 5) ** 2 < 1) * .4, (90, 76, 90), 4)
        f = F(cahaya=(.5, -.8)); sosok(f, x, y, .56, rp, "teal", "teal", rb, g, duduk=True, muka=mk)
        if g == "pendek" and x != 196:
            for q in (-5, 5): f.isi(np.hypot(f.X - x - q, f.Y - y + 40) < 3.4, rb, 3, 2, 2)
        f.warnai((1, .95, .88)); f.pinggir((1, -1), (255, 246, 214), 0); c.blit(f, 0, 0)
    for k in range(16): c.px[118 - k, int(197 + np.sin(k * .6) * 2):int(197 + np.sin(k * .6) * 2) + 1 + k // 6] = (110, 104, 116)       # bersin asap
    # bangku basah di beranda, pemain, dua cangkir
    f = F(cahaya=(.5, -.8))
    f.isi([(-6, 176, 1), (214, 176, 1), (222, 187, 1), (-6, 187, 1)], "wood", 3.6, 4, .8, halus=False); f.isi([(-6, 187, 1), (222, 187, 1), (222, 198, 1), (-6, 198, 1)], "wood", 2, 3, .8, halus=False)
    f.put(f.a & (noise(W, H, 8, 4, .8) > .7) & (f.Y < 187) & (f.Y > 177), "white", 4)
    for a in (128, 150, 172):
        f.isi([(a - 8, 166, 1), (a + 8, 166, 1), (a + 6, 175), (a, 178), (a - 6, 175)], "bone", 3.8, 3, 2); f.gores([(a - 6, 167), (a + 6, 167)], "wood", 3, 1)
    f.warnai((1, .94, .88)); c.blit(f, 0, 0)
    for k in range(20):
        for a in (128, 150, 172): c.px[164 - k, int(a + np.sin(k * .4 + a) * 1.8)] = (255, 250, 236)
    p = F(cahaya=(.7, -.7))
    pemain_belakang(p, 62, 96, 1.12, tiup=4, pedang=False)
    p.warnai((.92, .88, .9), (4, 2, 0)); p.pinggir((1, -1), (255, 244, 206), 2)
    c.blit(p, 0, 0)
    # dahan persik dan atap beranda
    f = F(cahaya=(.5, -.7))
    f.pita([(486, 12), (440, 22), (396, 16), (352, 26)], "bark", 2.4, 8, 5, 2, 1.4); f.pita([(440, 22), (424, 38), (404, 44)], "bark", 2.4, 4, 2)
    for x, y in [q for p_ in ([(486, 12), (440, 22), (396, 16), (352, 26)], [(440, 22), (424, 38), (404, 44)]) for q in kurva(p_, False, 7)]:
        for _ in range(3):
            a, b, q = x + r.normal(0, 8), y + r.normal(0, 6), r.uniform(4, 7.5)
            f.isi(((f.X - a) / q) ** 2 + ((f.Y - b) / (q * .8)) ** 2 + (noise(W, H, 1.4, 5) - .5) * .8 < 1, "peach", 3.8, 3, 2.4); f.dot(a, b, "gold", 4)
    c.blit(f, 0, 0)
    kelopak(c, 40, hx("fff0f0 f4a8b8"), (120, 30, 480, 200), 9)
    c.sinar(330, 92, 330, (255, 224, 160), .22)
    hujan(c, 46, (255, 255, 250), 3, (4, 8), .15, .5)
    return c


# ---------------------------------------------------------------- peta dunia: gulungan tinta berwarna
def peta_dunia():
    rng = R(4)
    kertas = hx("8c6a48 b08c5c ccac78 e0c794 eed9ac f6e8c4")
    c = F(); c.a[:] = True
    n = noise(W, H, 18, 3) * .5 + noise(W, H, 5, 4) * .3 + noise(W, H, 1.2, 5, .8) * .2
    c.px[:] = dith(3.0 + (n - .5) * 2.0, kertas)
    # laut: sapuan tinta biru dengan riak sisik
    tempat = {"embun": (236, 150), "kabut": (330, 84), "langit": (420, 34), "lentera": (120, 196), "pasir": (70, 92), "puncak": (226, 40)}
    laut = hx("4c8088 68a09c 8cbcac b0d0b8 cfdcbc")
    tep = np.minimum(np.minimum(c.X - 14, W - 15 - c.X), np.minimum(c.Y - 12, H - 13 - c.Y)) + (noise(W, H, 7, 8) - .5) * 14
    dl = noise(W, H, 34, 11) * .7 + noise(W, H, 9, 12) * .3
    m = tep > 4
    c.px[m] = dith(1.0 + (dl - .5) * 1.8 + np.clip(1 - tep / 40, 0, 1) * 2.2, laut)[m]
    b = c.Y // 5
    u, v = (c.X + (b % 2) * 7) % 14 - 6.5, c.Y % 5
    pola = (np.abs(np.hypot(u, (5 - v) * 1.3) - 6.4) < .6) | (np.abs(np.hypot(u, (5 - v) * 1.3) - 3.2) < .5)
    k = m & pola & (noise(W, H, 16, 13) > .5) & (tep > 10)
    c.px[k] = (c.px[k] * np.array((.78, .86, .9))).astype(np.uint8)
    f = F(cahaya=(-.6, -.75))
    def pantai(pts, rp, v=3.2):
        g = topeng(kurva(pts))
        d = ndi.distance_transform_edt(~g)
        for r0, col in ((9, (176, 210, 190)), (6, (204, 224, 196))):
            q = (d < r0 + (noise(W, H, 3, 9) - .5) * 3) & ~g; c.px[q] = col
        q = (np.abs(d - 12 - (noise(W, H, 4, 10) - .5) * 4) < .7); c.px[q] = (92, 144, 148)
        return f.isi(pts, rp, v, 5, 1.8)
    def puncak(x, y, w, h, rp, salju=0.0):
        g = f.isi([(x - w, y, 1), (x - w * .45, y - h * .5), (x - w * .1, y - h, 1), (x + w * .15, y - h * .92), (x + w * .5, y - h * .42), (x + w, y, 1)], rp, 3, 3, 1.6)
        f.put(g & (f.X > x + (f.Y - y + h) * .12) & ~tepi_dalam(g), rp, 2)
        for q in (.3, .55): f.gores([(x + w * .05, y - h * .85), (x + w * q * .7, y - h * .4), (x + w * q, y - 2)], rp, 1, 1, dalam=g)
        if salju: 
            z = g & (f.Y < y - h * (1 - salju) + np.abs((f.X * 3) % 7 - 3)) & ~tepi_dalam(g); f.put(z, "snow", 5); f.put(z & (f.X > x + 1), "snow", 3)
    def pohon(x, y, rp="pine", s=3):
        f.isi([(x - s, y, 1), (x, y - s * 2.6, 1), (x + s, y, 1)], rp, 3, 2, 1.6)
    # Pulau Embun: sekte di tengah, hujan
    pantai([(196, 146), (206, 130), (228, 122), (252, 124), (272, 134), (278, 148), (262, 160), (236, 164), (210, 160)], "grass", 3)
    puncak(216, 142, 12, 24, "stone"); puncak(258, 142, 11, 20, "stone"); puncak(204, 148, 8, 13, "stone")
    for x, y in ((214, 154), (222, 157), (252, 154), (262, 150), (268, 146), (206, 152)): pohon(x, y, "forest")
    f.rect(232, 136, 11, 10, "plaster", 3); f.rect(236, 140, 3, 6, "wood", 1); f.isi([(227, 137, 1), (231, 131), (237, 126, 1), (243, 131), (248, 137, 1)], "roof", 3, 2, 2); f.isi([(231, 128, 1), (237, 120, 1), (243, 128, 1)], "roof", 3, 2, 2); f.rect(232, 146, 11, 1, "stone", 1)
    # Bandar Seribu Lentera: rumah panggung, kanal, lentera
    pantai([(84, 186), (98, 176), (120, 172), (144, 176), (158, 188), (150, 202), (124, 208), (98, 204)], "sand", 3.2)
    for x, y, w in ((94, 190, 11), (108, 184, 12), (124, 182, 14), (140, 188, 12), (116, 197, 13), (134, 199, 10)):
        f.rect(x, y - 7, w, 7, "wood", 3); f.isi([(x - 3, y - 6, 1), (x + 1, y - 10), (x + w / 2, y - 14, 1), (x + w - 1, y - 10), (x + w + 3, y - 6, 1)], "cloth_r", 3, 2, 2)
        for a in (x + 1, x + w - 2): f.rect(a, y, 1, 3, "wood", 1)
        f.rect(x + w // 2 - 1, y - 4, 2, 3, "fire", 4)
    f.gores([(88, 200), (110, 191), (132, 192), (154, 184)], "water", 4, 2.6)
    for x, y in ((90, 180), (102, 172), (150, 178), (132, 170), (156, 196), (88, 196), (118, 168)): f.dot(x, y, "fire", 4); f.dot(x + 1, y, "fire", 3); f.dot(x, y + 1, "fire", 2)
    # Lembah Kabut: bambu, teras, kuil, gumpalan kabut
    pantai([(292, 82), (300, 64), (318, 54), (344, 54), (364, 64), (372, 80), (358, 94), (330, 98), (304, 94)], "bamboo", 2.8)
    puncak(308, 78, 11, 30, "stone"); puncak(352, 78, 12, 34, "stone"); puncak(332, 72, 9, 26, "stone")
    for x in range(300, 368, 5):
        y = 90 - (x * 7) % 9; f.gores([(x, y), (x + 1, y - 13)], "bamboo", 1, 1); f.isi([(x - 2, y - 9, 1), (x + 1, y - 16, 1), (x + 4, y - 10, 1)], "bamboo", 4, 2, 1.4)
    f.rect(326, 76, 11, 8, "plaster", 3); f.isi([(321, 77, 1), (326, 72), (331, 67, 1), (337, 72), (342, 77, 1)], "blue", 2.6, 2, 2)
    # Gurun Tulang Naga: bukit pasir, tulang rusuk, tengkorak
    pantai([(28, 92), (36, 74), (58, 66), (88, 68), (110, 80), (112, 96), (92, 106), (60, 108), (36, 104)], "sand", 3.4)
    for q in ([(36, 90), (52, 82), (70, 90)], [(74, 98), (92, 88), (108, 94)], [(44, 102), (62, 95), (80, 103)]): f.gores(q, "sand", 1, 1.4); f.gores([(a, b + 1) for a, b in q], "sand", 5, 1)
    for i in range(6): f.pita([(56 + i * 8, 92), (54 + i * 8, 80 - (2.5 - abs(i - 2.5)) * 2), (62 + i * 8, 72 - (2.5 - abs(i - 2.5)) * 3)], "bone", 4, 2.6, 1.4, kuat=1)
    f.isi([(36, 88), (39, 78), (48, 76), (54, 81), (53, 89), (44, 92)], "bone", 3.8, 3, 1.8); f.rect(41, 83, 3, 3, "bone", 0); f.gores([(48, 77), (54, 70)], "bone", 3, 2, 1); f.gores([(38, 90), (46, 90)], "bone", 0, 1)
    f.isi([(94, 100), (100, 98), (105, 100), (100, 103)], "water", 4, 2, 1); f.gores([(103, 99), (104, 92)], "wood", 2, 1); f.gores([(100, 92), (104, 90), (108, 93)], "bamboo", 4, 1.6)
    # Puncak Sembilan Salju
    pantai([(182, 42), (194, 28), (218, 20), (246, 22), (266, 32), (272, 44), (252, 54), (222, 56), (194, 52)], "snow", 3)
    for x, y, w, h in ((206, 32, 9, 16), (246, 32, 10, 18), (226, 34, 13, 27), (194, 40, 8, 14), (262, 40, 8, 15), (214, 44, 9, 17), (240, 44, 10, 19), (252, 50, 7, 11), (204, 50, 7, 11)): puncak(x, y, w, h, "ice", .55)
    # Kota Langit Runtuh: pulau batu di atas awan, langit robek
    awn = hx("9c7ca4 c4a4bc e2c8cc f4e2d8 fff6e8")
    g = F(); awan(g, 46, 5, awn, 26, (6, 12), 4, 2, 384, 458); g.a &= np.hypot((g.X - 420) / 1.6, g.Y - 46) < 27
    f.blit(g, 0, 0)
    t = F(); t.a[:] = True; t.px[:] = c.px; t.blit(f, 0, 0)
    for x, y, w, h, s, p in ((402, 34, 26, 14, 3, ((-5, 11, 4), (5, 7, 4))), (436, 30, 30, 16, 5, ((-8, 8, 4), (0, 16, 5), (9, 10, 4))), (420, 44, 22, 11, 7, ((0, 9, 4),))): pulau_apung(t, x, y, w, h, s, "38285c 54407c 7860a0 a48cc0 cdb8d8 f0e4f0", p)
    robekan(t, [(400, 8), (412, 14), (420, 10), (434, 18), (448, 13)], 6, (150, 80, 210), seed=3)
    d = (t.px != c.px).any(-1) | f.a
    c.px[d] = t.px[d]
    # kabut Lembah
    gumpal(c, 78, 12, 43, (236, 240, 220), .55, .75, 302, 362, 12, 1.6); gumpal(c, 90, 8, 45, (236, 240, 220), .5, .7, 306, 356, 12, 1.4)
    # jalur Perahu Awan putus-putus
    for a, b, l in (("embun", "lentera", 14), ("embun", "kabut", -16), ("embun", "pasir", -14), ("embun", "puncak", 18), ("kabut", "langit", -12)):
        (x0, y0), (x1, y1) = tempat[a], tempat[b]
        for i, q in enumerate(np.linspace(0, 1, 90)):
            x, y = int(x0 + (x1 - x0) * q + l * np.sin(q * np.pi) * .6), int(y0 + (y1 - y0) * q + l * np.sin(q * np.pi))
            if i % 6 < 3 and not d[y - 3:y + 4, x - 3:x + 4].any(): c.px[y:y + 2, x:x + 2] = (160, 52, 46)
    # hiasan laut: perahu, paus-naga, pusaran, mawar angin, awan tinta
    f = F(cahaya=(-.6, -.75))
    x, y = 180, 112
    f.isi([(x - 13, y - 3, 1), (x - 5, y + 1), (x + 6, y + 1), (x + 14, y - 5, 1), (x + 9, y + 6), (x - 8, y + 6)], "wood", 3, 3, 1.6); f.gores([(x, y), (x, y - 19)], "wood", 1, 1.4); f.isi([(x + 1, y - 19, 1), (x + 12, y - 12), (x + 11, y - 3, 1), (x + 1, y - 2, 1)], "cloth_r", 3.4, 3, 1.8)
    for q in ([(388, 176), (392, 160), (406, 158), (412, 176)], [(414, 176), (418, 164), (430, 164), (434, 176)]):
        m = f.pita(q, "scale_n", 3, 8, 9, 7); sisik(f, m & ~tepi_dalam(m), "scale_n", 1, 6, 4)
    f.isi([(360, 150), (372, 146, 1), (371, 153), (380, 156, 1), (374, 161), (381, 168, 1), (372, 170), (362, 160)], "merah", 3, 3, 2); f.pita([(370, 180), (371, 166), (366, 156), (356, 154)], "scale_n", 3, 10, 9, 8); f.isi([(362, 160), (352, 163), (340, 161), (337, 156), (346, 151), (358, 148), (366, 153)], "scale_n", 3.4, 3, 2); f.dot(350, 154, "gold", 5); f.dot(351, 154, "wood", 0)
    f.gores([(358, 149), (366, 142), (372, 143)], "gold", 4, 2, 1); f.gores([(338, 157), (331, 162), (333, 168)], "gold", 4, 1); f.pita([(440, 176), (443, 166), (452, 162)], "scale_n", 3, 5, 3, 1)
    f.a &= f.Y < 175
    for a, b in ((358, 376), (384, 440), (436, 450)):
        for q in range(a, b, 3): f.dot(q, 175 + q % 2, "white", 5); f.dot(q + 1, 177, "water", 3)
    x, y = 438, 226                                                                          # mawar angin
    for i in range(8):
        a, l = i * np.pi / 4, 19 if i % 2 == 0 else 11
        for sg, v in ((-1, 4), (1, 1)):
            f.put(topeng([(x, y), (x + np.cos(a) * l, y + np.sin(a) * l), (x + np.cos(a + sg * .5) * 4.4, y + np.sin(a + sg * .5) * 4.4)]), "cloth_r" if i == 6 else "wood", v)
    f.put(np.abs(np.hypot(f.X - x, f.Y - y) - 14.5) < .6, "wood", 1); f.put(np.hypot(f.X - x, f.Y - y) < 2.4, "gold", 4)
    c.blit(f, 0, 0)
    x, y = 300, 214                                                                          # pusaran
    for q in np.linspace(0, 1, 700):
        a, l = q * 19, 3 + q * 20
        if int(q * 90) % 7 < 5: c.px[int(y + np.sin(a) * l * .5), int(x + np.cos(a) * l)] = (64, 116, 126) if int(q * 700) % 2 else (212, 228, 200)
    # tepi gulungan: kertas gosong, pigura tinta, batang kayu kiri dan kanan
    c.tutup(np.clip(1 - np.minimum(np.minimum(c.X, W - 1 - c.X), np.minimum(c.Y, H - 1 - c.Y)) / 16, 0, 1) * .5, (120, 80, 50), 6)
    for a in (7, 9):
        c.px[a, a:W - a] = c.px[H - 1 - a, a:W - a] = (110, 62, 44); c.px[a:H - a, a] = c.px[a:H - a, W - 1 - a] = (110, 62, 44)
    f = F()
    for x0 in (0, W - 6): f.rect(x0, 0, 6, H, "redwood", 2); f.rect(x0 + 1, 0, 1, H, "redwood", 4); f.rect(x0 + 5, 0, 1, H, "redwood", 0); f.rect(x0, 0, 6, 5, "gold", 3); f.rect(x0, H - 5, 6, 5, "gold", 2)
    c.blit(f, 0, 0)
    f = F()                                                                                  # cap merah tanpa tulisan: bulan dan ombak
    f.rect(28, 224, 21, 21, "cloth_r", 3); f.put((np.hypot(f.X - 38, f.Y - 232) < 5.4) & ~(np.hypot(f.X - 41, f.Y - 230) < 4.6), "bone", 4)
    for q in (238, 241): f.gores([(31, q), (35, q - 2), (39, q), (43, q - 2), (46, q)], "bone", 4, 1)
    c.blit(f, 0, 0)
    return c


SEMUA = {k: v for k, v in list(globals().items()) if k.startswith("cg_") or k == "peta_dunia"}

if __name__ == "__main__":
    ke = next((Path(a[5:]) for a in sys.argv if a.startswith("--ke=")), ART)
    for n in [a for a in sys.argv[1:] if not a.startswith("--")] or SEMUA:
        c = SEMUA[n]()
        assert c.px.shape == (H, W, 3) and c.a.all(), n + ": kanvas bolong"
        c.simpan(ke / (n + ".png"), 256)
        print(n)
