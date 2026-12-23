"""Gambar cerita babak dua (cg_b9_* .. cg_b20_*, cg_p_*) 480x270 dan peta benua: python tools/benua_cg.py [nama ...] [--ke=folder]
Daftar isi tiap gambar: kemajuan/gambar_barang_cg.md. Bagian bawah 95 px tertutup kotak dialog."""
import re
import sys
from pathlib import Path
import numpy as np
from make_env import BAYER, noise
from palette import ART
from cerita_kit import *
from cerita_tokoh import *
from cerita_cg import benda, lentera_gantung, lentera_air, pulau_apung, robekan, aurora, R

LOGIKA = Path(__file__).resolve().parent.parent / "game"


# ================================================================ peta benua 9 x 7 sel
def _data():
    t = (LOGIKA / "logic/sekte/data/wilayah.gd").read_text("utf8")
    prov = dict(re.findall(r'"(\w+)": \{"nama": "[^"]+", "bioma": "(\w+)"', t))
    w = {}
    for m in re.finditer(r'"w(\d)(\d)": \["[^"]+", "(\w+)", (\d), "(\w*)", \[([^\]]*)\]', t):
        w[int(m[1]), int(m[2])] = (prov[m[3]], re.findall(r'"([\w:]+)"', m[6]))
    g = (LOGIKA / "world/gen_benua.gd").read_text("utf8")
    rupa = {(int(m[1]), int(m[2])): m[3] for m in re.finditer(r'"w(\d)(\d)": \{((?:[^{}])*)\}', g)}
    alir = {(int(m[1]), int(m[2])): m[3] for m in re.finditer(r'"w(\d)(\d)": "(\w+)"', g)}
    f = (LOGIKA / "logic/sekte/data/faksi.gd").read_text("utf8")
    warna = {m[1]: m[2] for m in re.finditer(r'"(\w+)": \{"nama".*?"warna": "(\w+)"', f)}
    return w, rupa, alir, warna


def _ramp(h):
    """Enam warna dari satu warna faksi."""
    c = np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float)
    g = np.array((24, 16, 44), float)
    return [tuple(int(v) for v in q) for q in (c * .18 + g * .7, c * .42 + g * .5, c * .7 + g * .25, c, c * .75 + 64, c * .45 + 140)]


TANAH = {   # bioma: warna tanah gelap -> terang
    "gunung": "4a4a50 66645e 847c6c a49878 c0b48c", "salju": "8ca4cc acc4e0 cadcee e4eff8 fbfdff", "bintang": "3a3c6c 4c5488 6470a0 8290b8 a8b4d0",
    "pasir": "a4724a c49458 dcb46c eccc84 f8e2a4", "padang": "4c7c3c 6a9a44 8cb650 b0cc64 d4e084", "awan": "3c7458 549068 70ac78 94c48c bcdca4",
    "rimba": "163c34 1e5038 2c663c 407c42 5c944c", "api": "3a2028 542a2c 743a32 985040 b86c50", "bambu": "2c7450 409458 60b05c 8cc86c b8dc88"}


def benua_dunia():
    LW, LH, S = 864, 672, 96
    w, rupa, alir, warna = _data()
    assert len(w) == 63
    r = R(7)
    c = F(LW, LH); c.a[:] = True
    X, Y = c.X, c.Y
    n1, n2, n3 = noise(LW, LH, 22, 1), noise(LW, LH, 22, 2), noise(LW, LH, 5, 3)
    halus = noise(LW, LH, 1.3, 4)
    b = bayer(LW, LH)
    # bioma tiap piksel: sel terdekat sesudah koordinat digoyang, jadi batas provinsi tidak kotak
    wx = np.clip(((X + (n1 - .5) * 46 + (n3 - .5) * 16) // S).astype(int), 0, 8); wy = np.clip(((Y + (n2 - .5) * 46 + (n3[::-1] - .5) * 16) // S).astype(int), 0, 6)
    nama = list(TANAH)
    peta = np.array([[nama.index(w[x, y][0]) for x in range(9)] for y in range(7)])
    bio = peta[wy, wx]
    # laut di sekeliling, teluk dan tanjung di timur
    tep = np.minimum(np.minimum(X + 1, LW - X), np.minimum(Y + 1, LH - Y)).astype(float) + (n1 - .5) * 22 + (n3 - .5) * 14
    tep -= np.clip((X - 800) / 64, 0, 1) * 10
    tep[(np.hypot((X - 864) / 1.0, (Y - 344) / 1.2) < 34)] = 0                       # teluk pelabuhan
    darat = tep > 9
    # tinggi: dasar + punggung di gunung
    kasar = np.array([3.4, 2.2, 1.6, 1.0, .9, 1.3, 1.5, 2.2, 1.1])[bio]
    t = (noise(LW, LH, 9, 5) + noise(LW, LH, 3.5, 6) * .35) * ndi.gaussian_filter(kasar, 8) * 7
    gy, gx = np.gradient(ndi.gaussian_filter(t, 1.2))
    v = 2.1 + (gx + gy) * 1.5 + (halus - .5) * 1.0 + (n1 - .5) * .9
    kol = np.array([hx(TANAH[k]) for k in nama], np.uint8)
    c.px[:] = kol[bio, np.clip(np.floor(v + (b - .5) * .8 + .5), 0, 4).astype(int)]
    gumuk = (bio == nama.index("pasir")) & (np.sin((Y + X * .25 + (n3 - .5) * 26) * .62) > .86); c.px[gumuk] = hx("b88450")[0]
    # laut
    d = ndi.distance_transform_edt(~darat)
    laut = dith(3.6 - d / 7 + (n3 - .5) * 1.2, hx("123060 1a4478 246494 3a92b0 74c4c8"), .8, LW, LH); c.px[~darat] = laut[~darat]
    c.px[(d > 0) & (d < 1.6)] = (222, 240, 228); c.px[(np.abs(d - 5 - (n3 - .5) * 3) < .6)] = (150, 214, 214)
    dalam = ndi.distance_transform_edt(darat); k = (dalam > 0) & (dalam < 3) & (halus > .3); c.px[k] = hx("e8d49c")[0]
    # titik situs utama tiap sel, sungai, danau
    pus = {q: (q[0] * S + 48 + r.integers(-3, 4), q[1] * S + 52 + r.integers(-3, 4)) for q in w}
    arah = {"barat": (-1, 0), "timur": (1, 0), "utara": (0, -1), "selatan": (0, 1)}
    f = F(LW, LH)
    simpul = {q: (pus[q][0] + (17 if (q[0] + q[1]) % 2 else -17), pus[q][1] + 14) for q in w}
    def garis(P, rp, v0, lbr):
        for x, y in P:
            m = (slice(max(0, int(y - lbr)), int(y + lbr + 1)), slice(max(0, int(x - lbr)), int(x + lbr + 1)))
            q = np.hypot(X[m] - x, Y[m] - y) <= lbr / 2; f.px[m][q] = rp[v0]; f.a[m] |= q
    hulu = {tuple(int(i) for i in v[1:]) for v in alir.values() if v[0] == "w"}
    for lbr, vv in ((4.6, 0), (3.0, 1), (1.0, 2)):
        for q, ke in alir.items():
            if q not in w: continue
            a = simpul[q]
            z = simpul[int(ke[1]), int(ke[2])] if ke[0] == "w" else (a[0] + arah[ke][0] * 70, a[1] + arah[ke][1] * 60)
            tg = ((a[0] + z[0]) / 2 + (7 if q[1] % 2 else -7), (a[1] + z[1]) / 2 + (7 if q[0] % 2 else -7))
            pts = ([] if q in hulu else [(a[0] - 14, a[1] - 18)]) + [a, tg, z]
            garis(kurva(pts, False, 70), hx("1f5480 3c94b8 9cdce0"), vv, lbr)
    f.a &= tep > 7
    for q, s in rupa.items():
        m = re.search(r'"danau": (\d+)', s)
        if not m or q not in w: continue
        rr = int(m[1]) * S / 256 * (1.7 if int(m[1]) < 40 else 1.55); pulau = '"pulau"' in s; beku = '"beku"' in s
        ox, oy = pus[q] if pulau or rr > 9 else simpul[q]
        e = np.hypot((X - ox) / rr, (Y - oy - 5) / (rr * .72)) + (n3 - .5) * .3
        gelap = q == (0, 6)
        rp = hx("140c30 281850 4a2c84 9c74dc") if gelap else hx("3c6ca8 78acd8 a8d8f0 e4f8ff") if beku else hx("1f5480 2c74a0 3c94b8 9cdce0")
        f.px[e < 1.12] = rp[0]; f.a |= e < 1.12
        z = dith(2.0 - np.clip(1 - e, 0, 1) * 1.6 + (n3 - .5) * 1.4 + (.9 if beku else 0), rp[1:], .7, LW, LH); f.px[e < 1] = z[e < 1]
        if pulau:
            z = np.hypot((X - ox) / 18, (Y - oy - 7) / 9) + (n3 - .5) * .3 < 1; f.a &= ~z
    c.blit(f, 0, 0)
    # lava
    q3 = noise(LW, LH, 6, 21); urat = np.abs(q3 - .5)
    kuat = np.zeros((9, 9));
    for q, s in rupa.items():
        m = re.search(r'"lava": ([\d.]+)', s)
        if m: kuat[q[1], q[0]] = float(m[1])
    kl = ndi.gaussian_filter(kuat[np.clip(Y // S, 0, 6), np.clip(X // S, 0, 8)], 14) * (bio == nama.index("api")) * darat
    for t0, col in ((.04, "8f1d24"), (.027, "e8501f"), (.012, "ffc040")): c.px[(urat < t0 * kl * 1.6) & (kl > .12)] = hx(col)[0]
    # jalan antar situs: titik-titik pucat
    for (x, y) in w:
        for dx, dy in ((1, 0), (0, 1)):
            if (x + dx, y + dy) not in w: continue
            a, z = pus[x, y], pus[x + dx, y + dy]
            P = kurva([a, ((a[0] + z[0]) / 2 + (x * 5 % 7 - 3) * 2, (a[1] + z[1]) / 2 + (y * 3 % 7 - 3) * 2), z], False, 48)
            for i, (u, j) in enumerate(P):
                if i % 4 < 2: c.px[int(j), int(u)] = c.px[int(j), int(u)] * .35 + np.array((250, 232, 190)) * .65
    # ---- cap kecil: gunung, pohon, bangunan; digambar menurut y
    def cap(wd, ht, isi):
        g = F(wd, ht, (-.6, -.75)); isi(g); return g
    def puncak(wd, ht, rp, salju):
        def isi(g):
            j = r.uniform(-.08, .08); m = wd / 2
            q = g.isi([(0, ht - 1, 1), (m * .5, ht * .5), (m * (.95 + j), 1, 1), (m * 1.3, ht * .4), (wd - 1, ht - 1, 1)], rp, 3, 3, 1.4)
            g.put(q & (g.X > m + (g.Y) * .13 + (noise(wd, ht, 2, int(r.integers(999))) - .5) * 5) & ~tepi_dalam(q), rp, 2)
            for u in (.45, .75): g.gores([(m * 1.05, ht * .25), (m * (1 + u * .5), ht * .6), (m * (1 + u), ht - 2)], rp, 1, 1, dalam=q)
            if salju:
                z = q & (g.Y < ht * salju + np.abs(g.X * 3 % 7 - 3) - 1) & ~tepi_dalam(q); g.put(z, "snow", 5); g.put(z & (g.X > m + 1), "snow", 3)
        return cap(wd, ht, isi)
    def pohon(rp, jenis):
        def isi(g):
            if jenis == "cemara": g.isi([(0, 8, 1), (3, 0, 1), (6, 8, 1)], rp, 3, 1.4, 1.6); g.dot(3, 9, "bark", 1)
            elif jenis == "bambu":
                for x, h in ((1, 2), (3, 0), (5, 3)): g.line(x, 9, x, h, "bamboo", 2); g.dot(x + 1, h, rp, 4); g.dot(x - 1, h + 1, rp, 4); g.dot(x + 1, h + 3, rp, 3)
            elif jenis == "mati": g.gores([(3, 9), (3, 2)], "bark", 1, 1); g.gores([(3, 5), (0, 2)], "bark", 1, 1); g.gores([(3, 4), (6, 1)], "bark", 1, 1)
            else: g.isi(np.hypot(g.X - 3.2, (g.Y - 3.6) * 1.1) < 3.7, rp, 3, 1.4, 2); g.dot(3, 8, "bark", 1); g.dot(3, 9, "bark", 1)
        return cap(8, 10, isi)
    def rumah(g, x, y, wd, rp, dd="plaster", ht=5):
        g.rect(x, y - ht, wd, ht, dd, 3); g.rect(x + wd - 2, y - ht, 2, ht, dd, 2); g.rect(x + wd // 2 - 1, y - 3, 2, 3, "wood", 1)
        g.isi([(x - 2, y - ht + 1, 1), (x + 1, y - ht - 2), (x + wd / 2, y - ht - 5, 1), (x + wd - 1, y - ht - 2), (x + wd + 1, y - ht + 1, 1)], rp, 3, 2, 1.8, halus=False)
    def menara(g, x, y, rp, n, wd=14, dd="plaster"):
        for i in range(n):
            q = wd - i * 3; rumah(g, x + (wd - q) // 2, y - i * 7, q, rp, dd, 5)
        g.line(x + wd // 2, y - n * 7 - 5, x + wd // 2, y - n * 7 + 1, "gold", 4)
    def tembok(g, x, y, wd, v=3):
        g.rect(x, y - 6, wd, 6, "stone", v); g.rect(x, y - 1, wd, 1, "stone", 1)
        for i in range(x, x + wd, 3): g.rect(i, y - 8, 2, 2, "stone", 4)
        g.rect(x + wd // 2 - 2, y - 5, 4, 5, "wood", 1)
    def situs(j):
        def isi(g):
            if j == "ibukota":
                rumah(g, 5, 26, 8, "gold"); rumah(g, 41, 26, 8, "gold"); menara(g, 18, 30, "gold", 3, 20, "redwood"); rumah(g, 3, 36, 9, "redwood"); rumah(g, 44, 36, 9, "redwood"); rumah(g, 14, 38, 8, "roof"); rumah(g, 34, 38, 8, "roof"); tembok(g, 0, 46, 56, 4)
            elif j == "kota":
                rumah(g, 3, 17, 8, "roof"); menara(g, 14, 19, "redwood", 2, 11); rumah(g, 27, 18, 8, "roof"); rumah(g, 1, 27, 9, "redwood"); rumah(g, 13, 28, 9, "roof"); rumah(g, 25, 27, 10, "redwood")
            elif j == "pelabuhan":
                rumah(g, 2, 19, 9, "blue"); menara(g, 13, 20, "redwood", 2, 9); rumah(g, 2, 30, 9, "blue"); g.rect(12, 28, 24, 3, "wood", 3); g.rect(12, 30, 24, 1, "wood", 1)
                for i in range(14, 36, 5): g.rect(i, 31, 1, 3, "wood", 1)
                g.isi([(25, 22, 1), (38, 22, 1), (35, 27, 1), (27, 27, 1)], "wood", 3, 2, 1.4, halus=False); g.isi([(31, 8, 1), (31, 20, 1), (38, 19, 1)], "white", 4, 2, 1.4); g.isi([(30, 11, 1), (30, 20, 1), (25, 19, 1)], "cloth_r", 3.4, 2, 1.4)
            elif j == "desa": rumah(g, 1, 11, 7, "wood"); rumah(g, 12, 13, 7, "wood"); rumah(g, 5, 20, 8, "wood")
            elif j == "benteng": tembok(g, 0, 18, 28); rumah(g, 0, 12, 7, "redwood", "stone"); rumah(g, 21, 12, 7, "redwood", "stone")
            elif j == "tambang":
                g.isi([(0, 15, 1), (4, 5), (10, 1), (17, 5), (21, 15, 1)], "stone", 2.6, 3, 2); g.isi([(6, 15, 1), (7, 8), (11, 6), (15, 8), (16, 15, 1)], "black", 1, 2, .5); g.gores([(6, 15), (6, 7), (16, 7), (16, 15)], "wood", 4, 1.4); g.rect(17, 12, 5, 3, "metal", 3); g.dot(18, 11, "gold", 4); g.dot(20, 11, "gold", 5)
            elif j == "kuil": rumah(g, 3, 15, 13, "purple"); g.rect(1, 15, 17, 2, "stone", 4); g.rect(0, 17, 19, 2, "stone", 3); g.dot(9, 3, "gold", 5); g.dot(9, 4, "gold", 4)
            elif j == "reruntuhan":
                for x, h in ((1, 9), (7, 14), (13, 6), (18, 11)): g.rect(x, 17 - h, 3, h, "bone", 3); g.rect(x + 2, 17 - h, 1, h, "bone", 1); g.rect(x - 1, 16, 5, 1, "bone", 2)
                g.rect(6, 2, 5, 2, "bone", 4); g.rect(12, 15, 5, 2, "stone", 3)
            elif j == "rumah":
                g.isi([(0, 44, 1), (9, 26), (18, 20, 1), (38, 20, 1), (47, 27), (55, 44, 1)], "stone", 3.4, 4, 2); g.gores([(20, 24), (16, 34), (18, 43)], "stone", 1.6, 1); g.gores([(38, 24), (42, 33), (40, 43)], "stone", 1.6, 1)
                menara(g, 19, 22, "roof", 2, 18); rumah(g, 10, 27, 8, "roof"); rumah(g, 38, 27, 8, "roof"); g.rect(26, 23, 4, 20, "path", 5)
                for x, y, q in ((4, 38, 5), (11, 41, 6), (49, 39, 6), (42, 42, 5), (20, 43, 5), (33, 44, 5)): g.isi(np.hypot(g.X - x, (g.Y - y) * 1.5) < q, "white", 4.4, 2, 1.4, garis=False)
            elif j.startswith("markas:"):
                rp = _ramp(warna[j[7:]]); besar = j[7:] not in ("willow", "redkite", "ninecrane", "mudlotus", "blackreed", "stonefrog")
                if besar: menara(g, 8, 32, rp, 3, 18); g.rect(4, 32, 26, 2, "stone", 4); g.rect(2, 34, 30, 2, "stone", 2); px = (1, 32)
                else: menara(g, 9, 32, rp, 2, 13); g.rect(6, 32, 19, 2, "stone", 3); px = (3, 27)
                for x in px: g.line(x, 34, x, 17, "wood", 1); g.rect(x + 1 if x < 9 else x - 5, 17, 5, 8, rp, 3); g.rect(x + 1 if x < 9 else x - 5, 17, 5, 1, "gold", 4)
        g = cap(58, 48, isi); ys, xs = np.nonzero(g.a); z = F(int(np.ptp(xs)) + 1, int(np.ptp(ys)) + 1); sl = np.s_[ys.min():ys.max() + 1, xs.min():xs.max() + 1]; z.px, z.a = g.px[sl].copy(), g.a[sl].copy(); z.outline(); return z
    urut, pakai = [], np.zeros((LH, LW), bool)
    def taruh(g, x, y, teduh=True): urut.append((y, x, g, teduh))
    KEDUA = [(-27, -22), (27, 27), (25, -24)]
    for q, (bm, ss) in w.items():
        ss = [s for s in ss if s != "markas:zhao"]
        for i, s in enumerate(ss):
            ox, oy = (0, 12) if i == 0 else KEDUA[(q[0] + q[1]) % 2]
            g = situs(s); x, y = pus[q][0] + ox, pus[q][1] + oy + (8 if s in ("ibukota", "rumah") else 0)
            taruh(g, x, y); pakai[max(0, y - g.h - 3):y + 5, max(0, x - g.w // 2 - 4):x + g.w // 2 + 5] = True
    air_ = np.zeros((LH, LW), bool); air_ |= ndi.binary_dilation(f.a, iterations=2) | (tep < 16)
    rpg = {"gunung": ("stone", .22), "salju": ("ice", .55), "bintang": ("malam_b", .3), "api": ("volcano", 0), "awan": ("batu_awan", 0), "pasir": ("sand", 0), "rimba": ("forest", 0), "bambu": ("bamboo", 0), "padang": ("grass", 0)}
    RAMP["malam_b"] = hx("20204c 343a70 545c98 7c88bc b0bce0 e4ecff"); RAMP["batu_awan"] = hx("2c4450 46686c 6c9488 98b8a0 c4d8bc f0f8e4")
    CP = {}
    for bm, (rp, sj) in rpg.items(): CP[bm] = [puncak(int(a), int(a * r.uniform(.8, 1.15) * (.6 if bm in ("pasir", "padang", "rimba", "bambu") else 1)), rp, sj) for a in (16, 20, 24, 28, 18, 22)]
    jml = {"gunung": 17, "salju": 11, "bintang": 7, "api": 10, "awan": 5, "pasir": 6, "rimba": 5, "bambu": 5, "padang": 2}
    for (cx, cy), (bm, _) in w.items():
        for _ in range(jml[bm] * 6):
            if jml[bm] <= sum(1 for u in urut if u[3] is None and u[1] // S == cx and (u[0] - 1) // S == cy): break
            g = CP[bm][int(r.integers(6))]; x, y = int(cx * S + r.integers(4, 92)), int(cy * S + r.integers(18, 96))
            sl = np.s_[max(0, y - g.h + 4):y, max(0, x - g.w // 2 + 2):x + g.w // 2 - 2]
            if y >= LH or pakai[sl].any() or air_[max(0, y - 6):y + 2, sl[1]].any(): continue
            pakai[max(0, y - g.h // 2):y + 1, max(0, x - g.w // 3):x + g.w // 3] = True; urut.append((y, x, g, None))
    PH = {"gunung": [("pine", "cemara")], "salju": [("ice", "cemara"), ("pine", "cemara")], "bintang": [("pine", "cemara"), ("purple", "bulat")], "pasir": [("bamboo", "mati")], "padang": [("grass", "bulat"), ("forest", "bulat")],
          "awan": [("forest", "bulat"), ("peach", "bulat"), ("pine", "cemara")], "rimba": [("forest", "bulat"), ("scale_g", "bulat"), ("forest", "cemara")], "api": [("bark", "mati")], "bambu": [("bamboo", "bambu"), ("bamboo", "bambu"), ("peach", "bulat")]}
    CT = {k: [pohon(*z) for z in v] for k, v in PH.items()}
    JP = {"gunung": 14, "salju": 26, "bintang": 18, "pasir": 4, "padang": 22, "awan": 40, "rimba": 150, "api": 10, "bambu": 60}
    rumpun = noise(LW, LH, 8, 31)
    for (cx, cy), (bm, _) in w.items():
        for _ in range(JP[bm] * 2):
            x, y = int(cx * S + r.integers(0, S)), int(cy * S + r.integers(10, S));
            if x > LW - 6 or x < 6 or pakai[y - 3:y + 1, x - 3:x + 3].any() or air_[y, x] or rumpun[y, x] < (.35 if bm == "rimba" else .5): continue
            pakai[y - 1:y + 1, x - 1:x + 2] = True; taruh(CT[bm][int(r.integers(len(CT[bm])))], x, y, False)
    for y, x, g, td in sorted(urut, key=lambda u: u[0]):
        if td: m = (np.hypot((X[max(0, y - 9):y + 8, :] - x - 3) / (g.w * .62), (Y[max(0, y - 9):y + 8, :] - y) / 5.0) < 1); s_ = c.px[max(0, y - 9):y + 8, :]; s_[m] = (s_[m] * np.array((.62, .6, .74))).astype(np.uint8)
        c.blit(g, x - g.w // 2, y - g.h)
    # kapal dan awan di tepi
    for x, y in ((850, 330), (846, 470), (420, 664)):
        g = cap(16, 14, lambda g: (g.isi([(1, 9, 1), (14, 9, 1), (12, 13, 1), (3, 13, 1)], "wood", 3, 2, 1.4, halus=False), g.isi([(8, 0, 1), (8, 8, 1), (14, 8, 1)], "white", 4, 2, 1.2), g.isi([(7, 2, 1), (7, 8, 1), (3, 8, 1)], "cloth_r", 3, 2, 1.2)))
        c.blit(g, x - 8, y - 12)
    return c


# ================================================================ alat bersama gambar cerita
RAMP["mawar"] = hx("4a1238 84204e c43c6c ec6c8c ffacb4 ffe8e4"); RAMP["daun"] = hx("14302c 24583a 3c8444 6cb050 a8d868 e4f8a0")
RAMP.update({   # warna kain dan rambut mengikuti potret di benua_orang.py
    "rami": hx("2a2024 4a3a38 74604e 9c8668 c2ae88 e4d6b4"), "matahari": hx("3c1020 7c2420 c24a1c f08024 ffb648 ffe89a"), "kaisar": hx("4a2418 8a5420 c88c28 ecc148 fbe28a fffad2"),
    "gandum": hx("4a3a4a 8a7266 c0a884 e4d2a6 f8ecca fffdf0"), "giok": hx("0e2c30 1a4c48 2c7862 4ea684 8cd0a8 d2f2d4"), "nether": hx("0c0820 22123e 3e226a 6236a0 9264d2 ccb0f4"),
    "langit_p": hx("6c7098 a2a8ca ced6e8 ecf1f8 fafcff ffffff"), "dedalu": hx("1c2c2a 34502e 58783c 84a24e b2ca78 dceab2"), "bata2": hx("2a1220 5c2224 943c2c c0603c e08c5a f8c496"),
    "k_tua": hx("4a2a38 90604e c08a6a dfb08a f2d2ae fcecd2"), "k_langit": hx("3a5a9c 6c94cc a2c4ea d2e8fa f0f9ff ffffff"), "k_pucat": hx("3a3058 7a6c90 b09cb4 dcccd4 f4ebec ffffff"), "k_sawo": hx("46202c 844838 b8704c dc9c6c f0c090 fce2b8"),
    "r_coklat": hx("1c1018 341f20 543428 7a523a a47a58 d0aa82"), "r_api": hx("2a0a18 5a1620 90301e c85422 f08a3c ffcc80"), "r_abu": hx("20222e 3c4050 60667a 8a909e b6bcc4 e2e4e4"),
    "r_pudar": hx("24283a 40485c 626c80 8690a0 aeb6c0 d8dee2"), "seragam": hx("1a2444 2c4470 4a74a4 78a8cc b0d4e4 e8f8fc"),
})
PONI = {   # rambut depan
    "belah": [(15, -5, 1), (13, -14), (8, -21), (4, -14), (-3, -6), (-10, -1), (-12, 10), (-12, 22), (-16, 32, 1), (-19, 12), (-20, -6), (-15, -20), (-5, -28), (6, -28), (15, -21), (18, -9), (18, 8), (16, 22, 1), (14.5, 8)],
    "acak": [(16, -4, 1), (14, -13), (10, -8, 1), (8, -14), (4, -5, 1), (2, -13), (-4, -7, 1), (-6, -12), (-12, -2), (-14, 9, 1), (-18, 2), (-19, -10), (-14, -22), (-5, -28), (6, -27), (15, -20), (18, -9)],
    "samping": [(16, -4, 1), (13, -12), (9, -15), (4, -11), (-3, -8), (-9, -6), (-12, 0), (-13, 8), (-15, 14, 1), (-18, 4), (-19, -8), (-15, -20), (-6, -27), (6, -27), (15, -20), (18, -10)],
    "sisir": [(16, -5, 1), (13, -13), (6, -18), (-3, -17), (-10, -11), (-13, 0), (-15, 9, 1), (-18, 2), (-19, -8), (-15, -20), (-6, -27), (6, -27), (15, -20), (18, -10)],
    "cepak": [(15, -8, 1), (12, -15), (4, -18), (-6, -16), (-13, -8), (-15, 2, 1), (-18, -4), (-17, -16), (-8, -25), (6, -25), (15, -19), (17, -12)],
}
BELAKANG = {
    "panjang": [(-6, -26), (-19, -18), (-23, 2), (-25, 30), (-28, 60), (-14, 66), (-4, 40), (14, 26), (18, 8), (16, -12)],
    "ekor": [(-9, -29), (-20, -33), (-28, -24), (-31, -6), (-28, 16), (-34, 36, 1), (-22, 24), (-20, 4), (-17, -12), (-9, -20)],
    "bob": [(-6, -26), (-19, -18), (-22, 0), (-20, 16), (-10, 20), (8, 18), (16, 10), (17, -8), (12, -20)],
}


def tokoh(f, x, y, s=1.0, rp="white", kerah="blue", dalam="white", sabuk=None, rambut="rambut", poni="belah", belakang="panjang", gelung=None, kulit="kulit", iris="tembaga", mata="biasa", mulut="senyum",
          nada=0.0, lebar=1.0, rahang=0.0, v=3.0, janggut=None, rona=True, badan=True, wlebar=1.0):
    """Tokoh setengah badan menghadap kanan. janggut: None | "tipis" | "panjang"."""
    k = L(x, y, s)
    if belakang:
        m = f.isi(k(BELAKANG[belakang]), rambut, 2.3, 6, 2)
        helai(f, k, m, rambut, [[(-19, -8), (-21, 14), (-24, 48)], [(-14, 6), (-15, 30), (-18, 58)]] if belakang != "ekor" else [[(-13, -26), (-24, -16), (-27, 8), (-30, 26)]])
    if gelung:
        g = f.isi(k([(-6, -25), (-11, -33), (-7, -42), (3, -43), (8, -35), (5, -25)]), rambut, 2.8, 4, 2.4)
        f.gores(k([(-3, -28), (-4, -36), (2, -40)]), rambut, 1, 1, dalam=g)
    if badan: jubah(f, x, y, s, rp, kerah, dalam, kulit, v, sabuk, lebar=lebar)
    if badan and lebar > 1.1: f.isi(k([(-11, 6), (-15, 24), (-24, 34), (22, 34), (14, 24), (10, 10)]), kulit, 2.6, 4, 1.4)
    wajah(f, x, y, s, kulit, mata, iris, mulut, rambut, nada, rona, rahang=rahang, lebar=wlebar)
    if poni:
        m = f.isi(k(PONI[poni]), rambut, 2.7, 5, 2.4); teduh(f, m)
        helai(f, k, m, rambut, [[(5, -25), (-2, -18), (-10, -7)], [(2, -26), (-8, -20), (-15, -6)], [(8, -25), (13, -17), (16, -6)]])
        kilau(f, k, m, rambut, [(-13, -18), (-5, -21), (3, -21)], 4)
    if gelung: f.pita(k([(-8, -26), (-1, -25), (6, -26)]), gelung, 3.4, 4 * s, kuat=1.2)
    if janggut == "tipis":
        f.gores(k([(4, 10.5), (0, 11), (-3, 15)]), rambut, 1, 1.6 * s, 1); f.gores(k([(8, 10.5), (11, 11), (12, 15)]), rambut, 1, 1.6 * s, 1); f.isi(k([(2, 18), (8, 18), (7, 25), (5, 32, 1), (3, 25)]), rambut, 2.8, 3, 2)
    elif janggut:
        j = f.isi(k([(-13, 4), (-9, 12), (-1, 12), (5, 15), (10, 12), (14, 6), (15, 18), (12, 32), (6, 46), (2, 54, 1), (-3, 44), (-9, 30), (-14, 16)]), rambut, 3.2, 6, 2)
        helai(f, k, j, rambut, [[(-6, 16), (-4, 32), (0, 48)], [(2, 20), (3, 34), (2, 48)], [(9, 18), (8, 32), (4, 44)]], 2); f.gores(k([(2, 16), (5, 17), (8, 16)]), kulit, 0, 1)
        f.pita(k([(5, 12), (-1, 13), (-7, 19), (-8, 26)]), rambut, 4, 4 * s, 3 * s, 1); f.pita(k([(7, 12), (12, 13), (15, 19), (15, 25)]), rambut, 4, 3.5 * s, 3 * s, 1)
    return k


def tempel(c, f, kali=(1, 1, 1), tambah=(0, 0, 0), tepi=None, arah=(1, -1), tebal=1):
    """Rona cahaya adegan + cahaya tepi, lalu ditumpuk ke kanvas."""
    f.warnai(kali, tambah)
    if tepi: f.pinggir(arah, tepi, tebal)
    c.blit(f, 0, 0)


def pemain(c, x, y, s=1.0, kali=(1, 1, 1), tepi=None, arah=(1, -1), tiup=4, pedang=False):
    p = F(cahaya=(arah[0] * .8, -.6)); pemain_belakang(p, x, y, s, tiup=tiup, pedang=pedang); tempel(c, p, kali, (0, 0, 0), tepi, arah, 2)


def kecil(c, x, y, s=.5, kali=(1, 1, 1), tepi=None, arah=(1, -1), **q):
    c.tutup((((c.X - x) / (26 * s + 4)) ** 2 + ((c.Y - y) / (5 * s + 1)) ** 2 < 1) * .4, (40, 34, 60), 4)
    f = F(cahaya=(arah[0] * .7, -.7)); sosok(f, x, y, s, **q); tempel(c, f, kali, (0, 0, 0), tepi, arah, 0)


def gedung(c, nama, x, y, kali=(1, 1, 1), tambah=(0, 0, 0), frame=None, tepi=None, arah=(1, -1), balik=False):
    b = benda(nama, frame)
    if balik: b.px, b.a = b.px[:, ::-1].copy(), b.a[:, ::-1].copy()
    b.warnai(kali, tambah)
    if tepi: b.pinggir(arah, tepi, 0)
    c.blit(b, int(x - b.w // 2), int(y - b.h))


def pohon2(c, daftar, kali, tambah=(0, 0, 0)):
    for nm, fr, x, y in daftar: gedung(c, "tree_" + nm, x, y, kali, tambah, (fr, 48 if nm in ("oak", "peach") else 40 if "pine" in nm else 32 if nm == "bamboo" else 40))


def lantai(c, y0, cols, ubin=True, seed=4, x0=240):
    """Pelataran batu berpetak menuju cakrawala; cols gelap -> terang."""
    cols = hx(cols); n = noise(W, H, 8, seed, 1.6); m = c.Y >= y0
    c.px[m] = dith(len(cols) - 1.6 - (c.Y - y0) / 40 + (n - .5) * 1.4, cols, .9)[m]; c.a |= m
    if not ubin: return
    y, d = y0 + 6, 7
    while y < H: c.px[int(y)] = (c.px[int(y)] * .8).astype(np.uint8); y += d; d *= 1.32
    for i in range(-22, 23):
        for y in range(y0, H):
            x = int(x0 + i * (12 + (y - y0) * .55))
            if 0 <= x < W: c.px[y, x] = (c.px[y, x] * .84).astype(np.uint8)


def tanah(c, y0, cols, seed=4, kasar=6):
    """Tanah atau rumput bergelombang."""
    cols = hx(cols); e = y0 + (noise(W, 1, 18, seed)[0] - .5)[None] * kasar; n = noise(W, H, 6, seed, 1.8); m = c.Y >= e
    c.px[m] = dith(len(cols) - 1.5 - (c.Y - e) / 30 + (n - .5) * 1.9, cols, .9)[m]; c.a |= m


def api_obor(c, x, y, s=1.0, sinar=.5):
    c.sinar(x, y - 3 * s, 22 * s + 6, (255, 140, 50), sinar, pangkat=2)
    for q, h, col in ((3.4, 9, (216, 72, 32)), (2.4, 6.5, (252, 160, 48)), (1.3, 4, (255, 236, 160))):
        m = (np.abs(c.X - x - np.sin(c.Y * .6 + x) * .6 * s) < q * s * np.clip((c.Y - (y - h * s)) / (h * s), 0, 1)) & (c.Y <= y); c.px[m] = col


def papan_kayu(c, y0, kali=(1, 1, 1)):
    f = F(); m = f.isi([(-5, y0, 1), (485, y0, 1), (485, 275, 1), (-5, 275, 1)], "wood", 2.4, 5, .8, halus=False)
    y, d = y0 + 9, 10
    while y < H: f.rect(0, y, W, 1, "wood", 0); f.rect(0, y + 1, W, 1, "wood", 3); y += d; d += 3
    f.put(m & (noise(W, H, 14, 5, .9) > .74), "wood", 1.6); tempel(c, f, kali)


def meja(f, x0, x1, y, h=9, kaki=20, rp="wood"):
    f.isi([(x0 + 6, y, 1), (x1 - 6, y, 1), (x1, y + h, 1), (x0, y + h, 1)], rp, 3.4, 4, 1, halus=False); f.rect(x0, y + h, x1 - x0, 5, rp, 2); f.rect(x0, y + h + 4, x1 - x0, 1, rp, 0)
    for a in (x0 + 5, x1 - 11): f.rect(a, y + h + 5, 6, kaki, rp, 1)


def bangku(f, x0, x1, y, rp="wood"):
    f.isi([(x0 + 4, y, 1), (x1 - 4, y, 1), (x1, y + 7, 1), (x0, y + 7, 1)], rp, 3.8, 4, 1, halus=False); f.rect(x0, y + 7, x1 - x0, 4, rp, 2); f.rect(x0, y + 10, x1 - x0, 1, rp, 0)
    for a in (x0 + 6, x1 - 12): f.rect(a, y + 11, 6, 14, rp, 2); f.rect(a, y + 11, 1, 14, rp, 0); f.rect(a + 5, y + 11, 1, 14, rp, 0)


def cangkir(f, x, y, s=1.0):
    f.isi([(x - 8 * s, y - 10 * s, 1), (x + 8 * s, y - 10 * s, 1), (x + 6 * s, y - 2 * s), (x, y), (x - 6 * s, y - 2 * s)], "bone", 3.8, 3, 2); f.gores([(x - 6 * s, y - 9 * s), (x + 6 * s, y - 9 * s)], "wood", 3, 1)


def uap(c, x, y, n=20, col=(255, 250, 236)):
    for k in range(n): c.px[max(0, y - k), int(x + np.sin(k * .4 + x) * 1.8)] = col


def petir(c, pts, tebal=3.0, col=(255, 250, 220), pendar=(150, 120, 255), seed=1, cabang=5):
    """Kilat bergerigi bercabang."""
    r = R(seed); P = [np.array(p, float) for p in pts]
    for _ in range(4): P = [q for a, b in zip(P, P[1:]) for q in (a, (a + b) / 2 + r.normal(0, np.hypot(*(b - a)) * .13, 2))] + [P[-1]]
    f = F(); f.gores([tuple(p) for p in P], "white", 5, tebal, tebal * .6)
    for i in r.integers(4, len(P) - 4, cabang):
        a = P[i]; d = r.normal(0, 1, 2) * (26, 12) + (0, 22); q = [a, a + d * .4 + r.normal(0, 4, 2), a + d]; f.gores([tuple(p) for p in q], "white", 5, 1.4, .6)
    c.layar(np.clip(1 - ndi.distance_transform_edt(~f.a) / (tebal * 9), 0, 1) ** 2 * .8, pendar, 7); c.px[f.a] = col


def lentera_untai(c, x0, y0, x1, y1, n, s=.6, turun=12, kadar=.45):
    for t in np.linspace(0, 1, 160): c.px[int(np.clip(y0 + (y1 - y0) * t + np.sin(t * np.pi) * turun, 0, H - 1)), int(np.clip(x0 + (x1 - x0) * t, 0, W - 1))] = (40, 24, 44)
    for i in range(n): t = (i + .5) / n; lentera_gantung(c, x0 + (x1 - x0) * t, y0 + (y1 - y0) * t + np.sin(t * np.pi) * turun + 5 * s + 2, s, kadar)


def panji(f, x, y, h, rp, arah=1, l=26, lambang=None, robek=False):
    """Panji di tiang; (x, y) kaki tiang."""
    f.rect(x, y - h, 2, h, "wood", 2); f.dot(x, y - h - 1, "gold", 5); f.dot(x + 1, y - h - 1, "gold", 4)
    a, t = x + (2 if arah > 0 else 0), y - h + 2
    p = [(a, t, 1), (a + arah * l * .5, t + 3), (a + arah * l, t - 1, 1), (a + arah * l * (.8 if not robek else .5), t + l * .35, 1), (a + arah * l, t + l * .72, 1), (a + arah * l * .5, t + l * .74), (a, t + l * .68, 1)]
    m = f.isi(p, rp, 3.2, 3, 2.2); f.gores([(a + arah * l * .3, t + 1), (a + arah * l * .25, t + l * .7)], rp, 2, 1.4, dalam=m)
    if lambang: f.isi(np.hypot(f.X - a - arah * l * .42, f.Y - t - l * .36) < l * .17, lambang, 4, 2, 1)


def puncak_awan(c, y, seed=5, hangat=True):
    awan(c, y, seed, hx("a898b8 ccb4bc ecd0c0 fae6d0 fffaf0" if hangat else "5c6c98 8494bc aebcd8 d4deee f6faff"), 50, (10, 24), 6)


# ================================================================ Bab 9
def cg_b9_1():
    c = langit(hx("1c2444 2c3c64 4c6488 7c98ac bcc4b4 f4dca4 fff2c4"), 140, 1.1)
    c.sinar(300, 116, 230, (255, 226, 150), .8)
    gumpal(c, 26, 34, 3, (30, 36, 66), .32, .75, sy=5); gumpal(c, 58, 22, 7, (60, 74, 108), .48, .6, sy=4)
    gunung(c, [(190, 92, 22), (232, 70, 22), (268, 82, 18), (312, 40, 26), (356, 72, 22), (396, 58, 24), (440, 84, 26)], 12, hx("5c7494 7490a4 94acb0 b8c4b4 dcd8b8"), 142, (244, 224, 176), 50)
    for i in range(9): c.layar(np.clip(1 - np.abs(c.X - 300 - (i - 4) * (c.Y - 0) * .24 - (i - 4) * 14) / 9, 0, 1) * (c.Y < 142) * .3 * (i % 2 == 0), (255, 240, 190), 5)
    air(c, 140, hx("f0dca4 9cb4a8 4c84a0 285880 183a64"), pantul=.35); jalur_cahaya(c, 300, 141, 210, (255, 246, 206), 14, 60, 4, .8, .7)
    for a, b in (((60, -4), (92, 96)), ((424, -4), (452, 104))): petir(c, (a, ((a[0] + b[0]) / 2 + 12, 44), b), 2, seed=a[0], cabang=3)
    hujan(c, 260, (170, 190, 220), 4, (8, 18), .5, .4, m=(c.X < 150) | (c.X > 430))
    for x in (0, 452): awan(c, 92, 22 + x, hx("141c38 202c50 344468 506484 7c90a4"), 14, (18, 34), 20, 3, x - 60, x + 70)
    # haluan perahu: lancip ke cakrawala
    f = F(cahaya=(.2, -.9))
    m = f.isi([(150, 280, 1), (190, 216), (236, 168), (254, 152, 1), (272, 168), (318, 216), (356, 280, 1)], "wood", 3, 8, 1.4)
    for i in range(-5, 6): f.gores([(254 + i * 3, 168), (254 + i * 22, 275)], "wood", 1, 1, dalam=m & ~tepi_dalam(m))
    for q in (-1, 1): f.pita([(254, 148), (254 + q * 26, 168), (254 + q * 70, 214), (254 + q * 112, 280)], "redwood", 3.2, 6, 9, 12)
    f.pita([(254, 160), (252, 140), (258, 126), (270, 122)], "gold", 3.2, 8, 7, 4); f.isi([(266, 116), (278, 114), (288, 121, 1), (280, 126), (268, 128)], "gold", 3.6, 3, 2); f.dot(277, 118, "black", 0); f.gores([(268, 117), (262, 108)], "gold", 4, 2, 1)
    tempel(c, f, (.86, .8, .82), (6, 2, 0), (255, 232, 170), (0, -1))
    pemain(c, 176, 104, 1.05, (.7, .7, .84), (255, 236, 176), (1, -1), tiup=-14)
    # peta yang tadinya halaman kosong di tangan
    f = F(cahaya=(.6, -.7)); m = f.isi([(214, 158, 1), (262, 150, 1), (268, 182, 1), (220, 191, 1)], "bone", 4, 4, 1, halus=False); f.gores([(222, 180), (232, 166), (240, 172), (254, 158)], "cloth_r", 3, 1.4, dalam=m)
    for a, b in ((226, 168), (246, 178), (256, 166)): f.isi(np.hypot(f.X - a, f.Y - b) < 3, "teal", 3, 1, 1)
    tangan(f, 218, 186, .8, .2, bentuk="genggam"); tempel(c, f, (.96, .9, .86)); c.sinar(242, 168, 40, (255, 240, 180), .35)
    titik(c, 30, hx("fff4d0 ffe0a0"), (170, 60, 430, 170), 3)
    return c


def cg_b9_2():
    c = langit(hx("6c84b4 90a8c8 b8c4d0 dcd4cc f8dcb0 ffecc8"), 130)
    c.sinar(112, 84, 200, (255, 236, 190), .7)
    gunung(c, [(40, 70, 26), (110, 92, 20), (180, 66, 26), (430, 60, 28)], 14, hx("7888a8 8c9cb4 a8b4c0 c8ccc8 e8e0cc"), 134, (248, 228, 196), 60)
    puncak_awan(c, 134, 5); lantai(c, 150, "5c5460 787078 989490 bcb8a8 dcd6bc f0ead0", x0=330)
    m = (noise(W, H, 5, 8, 1.6) > .74) & (c.Y > 154); c.px[m] = (c.px[m] * np.array((.62, .8, .58))).astype(np.uint8)
    for nm, x, y in (("b_langit_pilar2", 262, 156), ("b_langit_pilar", 300, 160), ("b_langit_pilar2", 446, 170), ("b_langit_pilar3", 404, 176)): gedung(c, nm, x, y, (1, .98, .9), (6, 4, 0))
    gedung(c, "b_langit_gerbang", 360, 166, (.96, .94, .88), (8, 6, 0)); gedung(c, "b_langit_pilar3", 210, 162, (.98, .96, .9), (6, 4, 0))
    pohon2(c, [("pine", 0, 462, 150), ("peach", 0, 34, 158)], (.92, .9, .84), (14, 10, 4))
    # daun gugur yang terkumpul rapi, dan satu bangku
    f = F(cahaya=(-.7, -.7)); bangku(f, 236, 306, 172); tempel(c, f, (.95, .9, .85))
    r = R(4)
    for _ in range(420):
        x, y = 196 + r.normal(0, 12), 196 - abs(r.normal(0, 6)); c.px[int(y), int(x):int(x) + 2] = hx("c8502c f08c3c e8b048 984028 f4d070")[int(r.integers(5))]
    t = F(cahaya=(-.7, -.7)); x, y = 118, 84
    t.pita([(186, 92), (168, 150), (158, 190)], "wood", 3, 4, 4, kuat=1.2)
    tokoh(t, x, y, 1.1, "rami", "bata2", "bone", "blue", "r_abu", "sisir", "bob", "wood", "k_tua", "grey", "sayu", "biasa", 1.0, .92, 1.6, janggut="tipis", rona=False)
    k = L(x, y, 1.1)
    for q in ([(-10, -12), (-2, -14), (8, -12)], [(12, 4), (14, 7)], [(-13, 5), (-15, 9)]): t.gores(k(q), "k_tua", 1, 1)
    t.isi([(84, 158, 1), (98, 156, 1), (99, 170, 1), (86, 172, 1)], "blue", 3, 3, 1)                         # tambalan
    lengan(t, [(82, 126), (88, 160), (124, 176), (154, 170)], "rami", 18, 20, 22); lengan(t, [(146, 122), (166, 128), (176, 116)], "rami", 15, 18, 19)
    tangan(t, 163, 168, .9, .4, "k_tua", "genggam"); tangan(t, 181, 111, .9, -.2, "k_tua", "genggam")
    t.isi([(152, 186), (166, 188), (178, 226), (184, 250), (130, 246), (142, 222)], "sand", 3, 5, 2)
    for a in range(134, 184, 5): t.gores([(159, 190), (a, 246)], "sand", 1, 1)
    t.gores([(148, 200), (168, 202)], "cloth_r", 3, 3)
    tempel(c, t, (1, .97, .92), (4, 2, 0), (255, 246, 214), (-1, -1))
    kelopak(c, 40, hx("f08c3c c8502c f4d070"), (60, 20, 470, 190), 9); c.sinar(100, 80, 260, (255, 230, 170), .22)
    return c


# ================================================================ Bab 10
def cg_b10_1():
    c = langit(hx("0c1030 181c4c 30306c 54407c 8c5480 cc7478"), 120); bintang(c, 90, 70)
    gunung(c, [(120, 80, 22), (330, 74, 26), (400, 90, 22)], 11, hx("20285c 2c3468 44447c 60508c"), 124, (150, 90, 124), 40)
    for nm, x, y in (("b_lentera_toko", 190, 146), ("b_s_kedai_2", 262, 144), ("b_s_pasar_2", 330, 148), ("b_s_inap", 32, 152)): gedung(c, nm, x, y, (.72, .56, .74), (10, 2, 6))
    lantai(c, 144, "2c1c34 4c2c40 7c4848 b07454 dca468", x0=250)
    for a in ((0, 26, 210, 44, 7), (200, 40, 480, 14, 9), (120, 70, 390, 66, 9)): lentera_untai(c, *a, .7 if a[4] == 9 else .8, 16)
    r = R(8)
    for x, y, s, rp in ((214, 160, .4, "teal"), (240, 164, .44, "bata2"), (284, 158, .4, "purple"), (306, 166, .46, "dedalu"), (346, 160, .4, "gandum")): kecil(c, x, y, s, (.82, .66, .74), rp=rp, gaya=("sanggul", "pendek", "gelung")[int(r.integers(3))], muka=("biasa", "tawa", None)[int(r.integers(3))], tepi=(255, 180, 100))
    # lapak topeng di kiri belakang Xiaoman
    f = F(cahaya=(.5, -.8)); f.rect(20, 96, 3, 90, "wood", 2); f.rect(70, 96, 3, 90, "wood", 2); f.isi([(8, 92, 1), (84, 92, 1), (78, 104, 1), (14, 104, 1)], "cloth_r", 3.2, 3, 1.4, halus=False)
    for i, (rp, yy) in enumerate((("white", 118), ("cloth_r", 118), ("giok", 118), ("gold", 142), ("black", 142), ("blue", 142))):
        x = 30 + i % 3 * 16; f.isi([(x - 6, yy - 7), (x + 6, yy - 7), (x + 6, yy + 3), (x, yy + 9), (x - 6, yy + 3)], rp, 3.4, 3, 2); f.rect(x - 4, yy - 2, 3, 2, "black", 0); f.rect(x + 2, yy - 2, 3, 2, "black", 0)
    tempel(c, f, (.9, .72, .78)); c.sinar(50, 130, 60, (255, 160, 80), .35)
    t = F(cahaya=(.6, -.7)); x, y = 172, 84
    k = tokoh(t, x, y, 1.12, "scale_g", "bone", "cloth_r", "bark", "r_coklat", "acak", "ekor", None, "kulit", "gold", "senyum", "tawa", -.4, .84)
    t.isi(k([(-11, -31), (-15, -25), (-8, -21), (-4, -26)]), "scale_g", 3.6, 2, 1)
    for a, b in ((-7, 8), (-5, 9), (9, 9)): t.dot(x + a, y + b, "kulit", 2)
    lengan(t, [(140, 124), (136, 154), (156, 170)], "scale_g", 17, 18, 18); lengan(t, [(202, 124), (226, 130), (236, 112)], "scale_g", 15, 17, 18)
    tangan(t, 164, 166, .9, .4, bentuk="genggam"); tangan(t, 241, 100, .95, .1)
    # topeng rubah putih di tangan, koin di udara
    m = t.isi([(228, 58, 1), (236, 66), (250, 66), (258, 56, 1), (260, 78), (252, 94), (244, 99), (236, 94), (227, 78)], "white", 4, 5, 1.6)
    t.gores([(233, 78), (239, 80)], "black", 0, 2); t.gores([(248, 80), (255, 77)], "black", 0, 2); t.gores([(244, 70), (244, 62)], "merah", 3, 2); t.gores([(232, 86), (238, 88)], "merah", 3, 1); t.gores([(250, 88), (256, 85)], "merah", 3, 1); t.isi([(241, 88), (247, 88), (244, 92)], "black", 1, 1, 1)
    t.isi(np.hypot(t.X - 200, t.Y - 150) < 5, "gold", 4, 2, 2)
    tempel(c, t, (1, .86, .86), (6, 0, 0), (255, 196, 110), (1, -1)); c.sinar(200, 150, 12, (255, 220, 120), .6)
    pemain(c, 356, 106, 1.12, (.66, .56, .76), (255, 176, 96), (-1, -1), 4)
    titik(c, 40, hx("ffd27a ff9a4a"), (60, 40, 460, 190), 3, .1)
    return c


def cg_b10_2():
    c = F(); c.a[:] = True; c.px[:] = dith(4 - np.abs(c.X - 240) / 80 - c.Y / 120 + (noise(W, H, 10, 3) - .5), hx("1c0c1c 34141c 54201c 7c3424 a45030"))
    f = F(cahaya=(0, -1))
    for x in (28, 118, 356, 446): f.isi([(x - 9, -5, 1), (x + 9, -5, 1), (x + 9, 170, 1), (x - 9, 170, 1)], "redwood", 2.8, 6, 2, halus=False); f.rect(x - 12, 160, 24, 10, "gold", 2); f.rect(x - 9, 34, 18, 4, "gold", 4)
    f.isi([(-5, 14, 1), (485, 14, 1), (485, 28, 1), (-5, 28, 1)], "wood", 2.4, 4, 1.4, halus=False)
    for x in range(8, 480, 18): f.rect(x, 18, 9, 6, "gold", 3)
    for x0, x1 in ((40, 106), (368, 434)):
        f.rect(x0, 44, x1 - x0, 92, "wood", 1)
        for a in range(x0, x1, 11): f.rect(a, 44, 2, 92, "wood", 3)
        for b in range(44, 136, 15): f.rect(x0, b, x1 - x0, 2, "wood", 3)
    f.isi([(150, 28, 1), (326, 28, 1), (314, 60), (290, 44), (238, 58), (186, 44), (162, 60)], "cloth_r", 3, 5, 2.2); tempel(c, f, (.8, .66, .7))
    c.sinar(238, 40, 200, (255, 200, 110), .6, 150)
    for x in (72, 400, 140, 336): lentera_gantung(c, x, 46, 1.2, .5)
    papan_kayu(c, 150, (.8, .62, .62))
    # mimbar dan Jin Fugui
    t = F(cahaya=(.5, -.8)); x, y = 236, 74
    k = tokoh(t, x, y, .98, "kaisar", "bone", "white", "purple", "brown", "sisir", None, None, "kulit", "gold", "sayu", "senyum", 0, 1.12, 3.4, wlebar=1.1)
    fugui_topi(t, k, .98)
    lengan(t, [(200, 112), (192, 136), (212, 146)], "kaisar", 18, 20, 20); lengan(t, [(270, 112), (286, 126), (276, 142)], "kaisar", 16, 19, 20); tangan(t, 219, 143, .85, .3, bentuk="genggam"); tangan(t, 268, 140, .85, -.4, bentuk="telapak")
    m = t.isi([(178, 148, 1), (304, 148, 1), (298, 196, 1), (184, 196, 1)], "redwood", 2.8, 6, 1.6, halus=False); t.rect(174, 144, 134, 6, "gold", 3); t.rect(174, 144, 134, 1, "gold", 5); t.isi(np.hypot(t.X - 241, t.Y - 172) < 15, "gold", 3, 3, 1.6); t.isi(np.abs(t.X - 241) + np.abs(t.Y - 172) < 7, "redwood", 2, 2, 1)
    t.rect(204, 128, 66, 18, "wood", 2); t.rect(206, 130, 62, 14, "black", 1)
    for i in range(10):
        t.rect(208 + i * 6, 130, 1, 14, "gold", 2)
        for j in (131 + (i * 7 % 3), 137, 140 + (i % 2)): t.rect(207 + i * 6, j, 3, 2, "gold", 5)
    tempel(c, t, (1, .9, .86), (4, 0, 0), (255, 222, 150), (1, -1)); c.sinar(238, 130, 60, (255, 214, 120), .3)
    # hadirin menoleh ke pemain
    for x, y, s, rp, g, mk in ((58, 184, .66, "teal", "gelung", "biasa"), (102, 178, .62, "purple", "sanggul", "biasa"), (140, 186, .68, "bata2", "pendek", "biasa"), (346, 184, .66, "dedalu", "gelung", "biasa"), (396, 179, .62, "blue", "sanggul", "biasa"), (440, 188, .7, "gandum", "pendek", "biasa")):
        kecil(c, x, y, s, (.72, .56, .64), (255, 190, 110), rp=rp, gaya=g, muka=mk)
    f = F(); sosok(f, 32, 190, .84, "cloth_r", "gold", "gold", gaya="gelung", muka="tawa"); panji(f, 8, 190, 104, "cloth_r", 1, 22, "gold"); tempel(c, f, (.86, .66, .7), (4, 0, 0), (255, 200, 120))
    pemain(c, 326, 128, 1.0, (.52, .44, .6), (255, 206, 120), (-1, -1), 2)
    return c


# ================================================================ Bab 11
def cg_b11_1():
    c = F(); c.a[:] = True; c.px[:] = dith(3.6 - np.abs(c.X - 220) / 110 - c.Y / 150 + (noise(W, H, 12, 3) - .5), hx("2c1a28 4a2c30 74483c a46c48 cc9458"))
    f = F(cahaya=(0, -1))
    for y in range(8, 130, 14): f.rect(0, y, W, 1, "wood", 1)
    for x in (60, 236, 412): f.isi([(x - 7, -5, 1), (x + 7, -5, 1), (x + 7, 150, 1), (x - 7, 150, 1)], "bark", 2.6, 5, 2, halus=False)
    for x0 in (90, 270):
        f.rect(x0, 34, 116, 62, "bark", 1); f.put((f.X >= x0 + 4) & (f.X < x0 + 112) & (f.Y >= 38) & (f.Y < 92), "malam", 1.4 + (f.Y - 38) / 40)
        for a in range(x0 + 4, x0 + 112, 18): f.rect(a, 38, 2, 54, "bark", 3)
        f.rect(x0, 64, 116, 2, "bark", 3)
    tempel(c, f, (.9, .76, .72));
    for x in (118, 236, 354): lentera_gantung(c, x, 26, 1.2, .55)
    papan_kayu(c, 146, (.84, .66, .62))
    # murid di balik meja menghadap kita: He Shi, Xiaoman, dua murid, Yuze
    for x, y, s, rp, rb, g, mk in ((78, 232, 1.62, "rami", "rambut", "pendek", "tawa"), (140, 226, 1.3, "scale_g", "r_coklat", "kuda", "tawa"), (196, 226, 1.26, "seragam", "rambut_c", "gelung", "tawa"), (250, 226, 1.26, "seragam", "rambut", "sanggul", "tawa"), (308, 228, 1.38, "matahari", "rambut", "kuda", "tutup")):
        f = F(cahaya=(.2, -.9)); sosok(f, x, y, s, rp, "white", "gold", rb, g, muka=mk); f.a &= f.Y < 170; sawo(f) if x == 78 else None; tempel(c, f, (1, .9, .86), (4, 0, 0), (255, 214, 140), (0, -1))
    q = F(cahaya=(-.4, -.8)); sosok(q, 420, 226, 1.3, "r_pudar", "white", "seragam", "r_pudar", "lepas", muka="biasa"); q.a &= q.Y < 170                 # Qi An: setengah hilang, tak seorang pun menoleh
    m = q.a & (bayer() > .3); c.px[m] = (c.px[m] * .3 + q.px[m] * .7).astype(np.uint8)
    f = F(cahaya=(0, -1)); f.isi([(20, 158, 1), (460, 158, 1), (474, 176, 1), (6, 176, 1)], "wood", 3.6, 5, 1, halus=False); f.isi([(6, 176, 1), (474, 176, 1), (474, 190, 1), (6, 190, 1)], "wood", 2.2, 4, 1, halus=False)
    for a in (26, 436): f.rect(a, 190, 18, 80, "wood", 1)
    for x in (84, 142, 198, 252, 310): f.isi([(x - 12, 156, 1), (x + 12, 156, 1), (x + 8, 169), (x - 8, 169)], "bone", 3.8, 3, 2); f.isi([(x - 9, 156), (x, 150), (x + 9, 156)], "white", 4.6, 2, 1)
    f.isi([(212, 163, 1), (240, 163, 1), (235, 176), (217, 176)], "tembaga", 3, 3, 2); f.isi([(166, 168), (184, 166), (188, 173), (168, 175)], "fur_fox", 3.6, 2, 2); f.isi([(270, 168), (286, 168), (288, 174), (268, 174)], "daun", 3.6, 2, 2)
    f.isi([(410, 157, 1), (432, 157, 1), (428, 169), (414, 169)], "bone", 3.2, 3, 2); f.gores([(412, 158), (430, 158)], "bone", 1, 1.4)       # mangkuk nomor tujuh, kosong
    f.isi([(16, 152), (20, 138), (30, 142), (40, 132), (46, 134), (47, 148), (40, 160), (24, 160)], "bone", 4, 4, 2); f.dot(43, 138, "black", 0); f.rect(39, 126, 6, 5, "cloth_r", 3); f.isi([(47, 138, 1), (53, 141, 1), (47, 144, 1)], "gold", 4, 1, 1)   # Jenderal
    tempel(c, f, (1, .86, .78), (4, 0, 0))
    for x in (84, 142, 198, 252, 310, 226): uap(c, x, 148, 16)
    c.tutup(np.clip((c.X - 350) / 60, 0, 1) * .34, (40, 40, 78), 6); c.sinar(200, 90, 240, (255, 190, 100), .26)
    return c


def cg_b11_2():
    c = langit(hx("506480 6c8094 8ca0a8 acbcbc ccd4cc e0e4d8"), 170)
    c.sinar(330, 60, 150, (250, 246, 220), .5); air(c, 134, hx("b4c4c0 8ca4a8 6c8894 50707c 3c5864"), pantul=.4)
    gunung(c, [(60, 76, 30), (18, 60, 30)], 5, hx("5c7484 708894 8ca0a4 a8b8b4"), 136, (184, 200, 196), 60)
    for y, s in ((60, 3), (96, 5), (126, 7)): gumpal(c, y, 18, s, (216, 226, 220), .42, .55, sy=3)
    # rangka lonceng raksasa
    f = F(cahaya=(.5, -.8))
    for x in (262, 398): f.isi([(x - 6, 30, 1), (x + 6, 30, 1), (x + 9, 196, 1), (x - 9, 196, 1)], "bark", 2.8, 4, 2, halus=False)
    f.isi([(240, 26, 1), (420, 26, 1), (428, 40, 1), (232, 40, 1)], "bark", 3, 4, 1.6, halus=False); f.isi([(222, 24, 1), (250, 14), (330, 4, 1), (410, 14), (438, 24, 1), (420, 30), (240, 30)], "roof", 2.8, 4, 2)
    f.pita([(330, 38), (330, 54)], "metal", 2, 6); m = f.isi([(306, 54), (330, 46), (354, 54), (366, 90), (372, 128), (382, 144, 1), (278, 144, 1), (288, 128), (294, 90)], "tembaga", 2.8, 9, 2.4)
    for y in (72, 100, 132): f.gores([(292, y + 3), (330, y + 7), (370, y + 3)], "tembaga", 1, 2, dalam=m & ~tepi_dalam(m))
    for a in (308, 326, 344): f.isi(np.hypot(f.X - a, f.Y - 87) < 4, "tembaga", 4, 2, 1.6)
    f.put(m & (noise(W, H, 4, 9) > .72) & ~tepi_dalam(m), "teal", 3); tempel(c, f, (.66, .74, .78), (36, 42, 44))
    c.tutup(np.clip(1 - np.abs(c.Y - 130) / 60, 0, 1) * .4, (206, 216, 212), 6); tanah(c, 176, "2c4048 40585c 5c7474 80948c a4b4a4", 6)
    for x, y, h in ((40, 190, 30), (70, 196, 26), (440, 188, 34), (460, 196, 28), (418, 200, 22)):
        for i in range(5): c.px[y - h - i * 2:y, x + i * 3] = (70, 92, 92)
    t = F(cahaya=(.5, -.8)); x, y = 158, 88
    k = tokoh(t, x, y, 1.1, "r_pudar", "white", "white", "seragam", "r_pudar", "belah", "bob", None, "kulit_k", "water", "sayu", "biasa", .8, .84, rona=False)
    t.gores(k([(3, -20), (-1, -8), (-3, 2), (-2, 9)]), "r_pudar", 3, 3.4, 1)
    lengan(t, [(186, 128), (206, 144), (222, 138)], "r_pudar", 16, 18, 19); lengan(t, [(126, 128), (120, 158), (140, 176)], "r_pudar", 17, 19, 20); tangan(t, 228, 133, .9, .2, "kulit_k", "genggam")
    a = noise(W, H, 1.4, 5); t.a &= ~((t.X < 148) & (a > .35 + (t.X - 108) / 60))                            # tepi kiri larut dalam kabut
    tempel(c, t, (.86, .92, .96), (16, 18, 18), (255, 232, 180), (1, 0))
    f = F(); f.gores([(230, 126), (232, 142)], "wood", 1, 1.4); tempel(c, f); lentera_gantung(c, 232, 154, 1.9, .9)
    c.sinar(232, 154, 90, (255, 190, 100), .4)
    for y, s in ((168, 11), (200, 14)): gumpal(c, y, 16, s, (222, 230, 224), .5, .5, sy=3)
    return c


# ================================================================ Bab 12
def cg_b12_1():
    c = langit(hx("080a20 101634 1c2450 343264 54406c"), 170); bintang(c, 150, 100, 5); bulan(c, 70, 38, 13, kuat=.4)
    gunung(c, [(30, 96, 30), (110, 80, 26), (420, 60, 40)], 12, hx("101a3c 18244c 24305c 34406c"), 176, (60, 54, 96), 70)
    gumpal(c, 96, 16, 5, (60, 60, 104), .5, .5)
    f = F(cahaya=(-.6, -.6)); m = f.isi([(150, 210, 1), (190, 160), (250, 118), (330, 78), (400, 60), (486, 46, 1), (486, 280, 1), (150, 280, 1)], "stone", 1.7, 12, 2.2); f.put(m & (noise(W, H, 4, 5) > .6) & ~tepi_dalam(m), "pine", 1.6); tempel(c, f, (.6, .6, .9))
    # ular obor
    P = kurva([(470, 66), (400, 82), (352, 92), (410, 106), (444, 118), (372, 128), (302, 134), (340, 150), (398, 160), (330, 176), (262, 178)], False, 60)
    for i in range(0, len(P) - 1, 9):
        x, y = P[i]; s = .35 + i / len(P) * .75; c.px[int(y):int(y + 7 * s), int(x) - 1:int(x + 1 + s)] = (24, 18, 40); api_obor(c, x + 2 * s, y - 1, s * .7, .32)
    for i in range(3): x = 290 + i * 44; f = F(); panji(f, x, 176 - i * 3, 34, "dedalu", 1, 16); tempel(c, f, (.7, .6, .6), (10, 0, 0))
    # tembok gerbang di depan, prajurit dan murid
    f = F(cahaya=(.7, -.6)); m = f.isi([(-6, 186, 1), (486, 186, 1), (486, 280, 1), (-6, 280, 1)], "stone", 2.2, 6, 1.4, halus=False)
    for x in range(-4, 480, 40): f.isi([(x, 170, 1), (x + 24, 170, 1), (x + 24, 190, 1), (x, 190, 1)], "stone", 2.8, 4, 1.6, halus=False)
    for j, y in enumerate(range(200, 270, 13)): f.rect(0, y, W, 1, "stone", 1); [f.rect(x + j % 2 * 14, y, 1, 13, "stone", 1) for x in range(0, W, 28)]
    for x, s, rp, rb, g in ((40, .92, "rami", "rambut", "pendek"), (96, .76, "scale_g", "r_coklat", "kuda"), (244, .78, "matahari", "rambut", "kuda"), (300, .74, "seragam", "rambut_c", "gelung"), (346, .74, "seragam", "rambut", "sanggul"), (440, .74, "seragam", "rambut", "gelung")):
        t = F(cahaya=(.8, -.4)); sosok(t, x, 214, s, rp, "white", "gold", rb, g, tiup=-5); tempel(c, t, (.44, .42, .68), (0, 0, 0), (255, 160, 80), (1, -1))
    pemain(c, 168, 102, .92, (.46, .46, .74), (255, 166, 88), (1, -1), -10, True); tempel(c, f, (.5, .48, .74), (0, 0, 0), (200, 120, 90), (0, -1))
    for x in (12, 212, 392): api_obor(c, x, 170, 1.8, .5)
    titik(c, 40, hx("ffb060 ff7830"), (240, 40, 470, 170), 3, .1)
    return c


def cg_b12_2():
    c = langit(hx("78b0d8 9cc8e0 c4dce0 e4ecd8 fcf4d4"), 124); awan(c, 46, 5, hx("b8cce0 d4e0ec ecf2f4 ffffff"), 16, (8, 18), 8)
    gunung(c, [(80, 84, 30), (190, 70, 26), (420, 78, 36)], 4, hx("6c9cac 80b0b0 a0c4b4 c0d4b8"), 128, (226, 236, 212), 50)
    tanah(c, 122, "3c7058 548c60 74a868 9cc478 c4dc90", 3); air(c, 138, hx("b4dccc 80c0c4 50a0b4 34809c 286484"), pantul=.35)
    gedung(c, "b_s_rumah_2", 420, 142, (1, .98, .92), (6, 6, 0)); gedung(c, "b_house", 60, 138, (1, .98, .92), (6, 6, 0))
    f = F(cahaya=(-.5, -.8)); m = f.isi([(-10, 214, 1), (90, 178), (240, 160), (390, 178), (490, 214, 1), (490, 280, 1), (-10, 280, 1)], "stone", 3.4, 8, 1.6)
    for i in range(22): x = i * 24 - 10; f.gores([(x, 170), (x - 8, 280)], "stone", 2, 1, dalam=m)
    P = kurva([(-10, 180), (90, 146), (240, 128), (390, 146), (490, 180)], False, 30)
    for i in range(0, len(P), 10): x, y = P[i]; f.rect(x - 3, y, 6, 36, "stone", 4); f.rect(x - 4, y - 3, 8, 4, "stone", 5); f.rect(x + 2, y, 1, 36, "stone", 1)
    f.gores([tuple(p) for p in P[::15]], "stone", 4, 4); f.gores([(a, b + 14) for a, b in P[::15]], "stone", 3, 3); tempel(c, f, (1, .98, .94))
    t = F(cahaya=(-.5, -.8)); x, y = 170, 86
    tokoh(t, x, y, 1.1, "dedalu", "gold", "bone", "bark", "rambut", "sisir", "bob", None, "kulit", "wood", "sayu", "senyum", 2.2, .94, 2.6)
    k = L(x, y, 1.1); t.isi(k([(-17, -15), (-15, -40), (-4, -46), (12, -42), (16, -15), (0, -19)]), "dedalu", 2.4, 5, 2.2); t.pita(k([(-18, -16), (0, -20), (18, -15)]), "bone", 3.6, 4); t.isi(k([(-4, -29), (5, -30), (5, -21), (-4, -20)]), "gold", 4, 2, 1.4); t.pita(k([(12, -40), (22, -44), (25, -30)]), "dedalu", 3, 4, 5, 2)
    t.pita(k([(6, 11), (-1, 11), (-7, 14), (-11, 9)]), "rambut", 1.6, 2.6, 2, 1, 1); t.pita(k([(7, 11), (12, 11), (16, 13), (19, 9)]), "rambut", 1.6, 2.6, 2, 1, 1)
    lengan(t, [(136, 126), (132, 158), (160, 172), (196, 164)], "dedalu", 18, 20, 22); lengan(t, [(202, 126), (222, 144), (234, 158)], "dedalu", 16, 18, 20)
    t.isi([(196, 164, 1), (262, 160, 1), (258, 172), (204, 176)], "wood", 3.2, 3, 1.6)                          # nampan kue miring
    for i, (a, b) in enumerate(((208, 158), (222, 157), (236, 156), (250, 155), (215, 149), (229, 148), (243, 147), (229, 139))): t.isi([(a - 7, b + 5), (a - 5, b - 3), (a, b - 5), (a + 6, b - 3), (a + 7, b + 5)], "gandum" if i % 2 else "peach", 3.6, 3, 1.8); t.dot(a, b - 3, "cloth_r", 3)
    tangan(t, 200, 169, .9, .8, bentuk="genggam"); tangan(t, 250, 167, .9, -.6, bentuk="genggam"); tempel(c, t, (1, .98, .95), (0, 0, 0), (255, 255, 230), (-1, -1))
    pemain(c, 338, 104, 1.1, (.94, .94, .96), (255, 255, 236), (-1, -1), 4)
    f = F(cahaya=(-.5, -.8)); r = R(5)                                                                      # dahan dedalu menjuntai
    for i in range(26):
        x = i * 19 + r.integers(-5, 5); h = 26 + 46 * abs(np.cos(i * .24 + .3)) + r.integers(0, 14)
        q = [(x, -4), (x + 3, h * .5), (x - 2 + r.integers(-4, 4), h)]; f.gores(q, "dedalu", 2, 1)
        for u, v in kurva(q, False, 14)[::2]: f.gores([(u, v), (u + r.integers(-4, 5), v + 5)], "dedalu", int(r.integers(3, 6)), 1.4, 1)
    tempel(c, f); kelopak(c, 26, hx("dceab2 b2ca78"), (0, 40, 480, 190), 4)
    return c


def sawo(f, ke="k_sawo"):
    """Kulit gelap: ganti ramp kulit pada lapisan yang sudah jadi."""
    p = f.px.copy()
    for a, b in zip(RAMP["kulit"], RAMP[ke]): f.px[(p == np.array(a)).all(-1) & f.a] = b


def lian(t, x, y, s=1.1, **q):
    k = L(x, y, s)
    tokoh(t, x, y, s, **{"rp": "gandum", "kerah": "giok", "dalam": "giok", "sabuk": "giok", "rambut": "rambut", "poni": "belah", "belakang": "panjang", "iris": "giok", "lebar": .84, "v": 3.4, **q})
    t.isi(k([(-12, -24), (-10, -34), (0, -37), (8, -33), (7, -24)]), "rambut", 2.8, 4, 2.2); t.pita(k([(-10, -25), (-1, -27), (7, -25)]), "giok", 3.6, 3.4 * s, kuat=1.2)
    t.gores(k([(6, -29), (16, -36), (25, -46)]), "gold", 3, 1.6)
    for i in range(5):
        a, b = 13 + i * 3, -34 - i * 2.6
        for u, v in ((-3, -4), (4, 0)): t.isi(k([(a, b), (a + u * .4 - 1, b + v - 1), (a + u, b + v - 2), (a + u * .8 + 1, b + v + 1)]), "kaisar", 4, 1.4, 1.4)
    t.gores(k([(-16, 8), (-16, 14)]), "giok", 4, 2)


def shuo(t, x, y, s=1.1, **q):
    k = L(x, y, s)
    t.isi(k([(-6, -26), (-14, -40), (-26, -42), (-36, -28), (-34, -8), (-40, 10, 1), (-28, 2), (-24, -14), (-16, -22)]), "r_api", 3, 5, 2.4)
    tokoh(t, x, y, s, **{"rp": "merah", "kerah": "black", "dalam": "k_sawo", "sabuk": "black", "rambut": "r_api", "poni": "acak", "belakang": None, "kulit": "k_sawo", "iris": "gold", "lebar": 1.1, "rahang": 2.0, "rona": False, **q})
    t.gores(k([(9, -10), (8, -4)]), "k_sawo", 5, 1)
    t.pita(k([(-14, 22), (0, 32), (15, 24)]), "cloth_r", 3.6, 9 * s, 11 * s, 8 * s); t.pita(k([(-10, 26), (-20, 40), (-18, 62)]), "cloth_r", 3.4, 7 * s, 8 * s, 5 * s)


def fugui_topi(t, k, s):
    t.isi(k([(-19, -14), (-17, -26), (-10, -30), (-12, -44), (-2, -50), (9, -46), (10, -30), (17, -25), (19, -14), (0, -18)]), "purple", 2.6, 5, 2); t.pita(k([(-19, -15), (0, -19), (19, -14)]), "gold", 3.6, 5 * s); t.isi(k([(-3, -25), (4, -27), (8, -22), (4, -17), (-3, -18)]), "gold", 4, 2, 1.6)
    for a in (-4, 10): t.put(np.abs(np.hypot(t.X - k([(a, 3)])[0][0], t.Y - k([(a, 3)])[0][1]) - 6.4 * s) < .8, "gold", 3)
    t.pita(k([(6, 11), (-2, 10), (-9, 16), (-14, 13)]), "brown", 3, 5 * s, 5 * s, 2 * s); t.pita(k([(7, 11), (12, 10), (16, 15), (20, 12)]), "brown", 3, 5 * s, 4 * s, 2 * s)


# ================================================================ Bab 13
def penonton(c, y0, y1, seed=3, kali=1.0, x0=0, x1=W):
    """Tribun penuh orang: baris kepala warna-warni."""
    r = R(seed); cs = ["teal", "bata2", "purple", "dedalu", "gandum", "blue", "matahari", "rami", "cloth_r"]
    y = y0
    while y < y1:
        s = 3 + (y - y0) / 16; f = F(cahaya=(-.5, -.8))
        for x in np.arange(x0 - 4, x1 + 4, s * 2.6):
            a, b = x + r.normal(0, 1.2), y + r.normal(0, 1.2); rp = cs[int(r.integers(len(cs)))]
            f.put((np.abs(f.X - a) < s * 1.1) & (f.Y > b + s * .5) & (f.Y < b + s * 2.6), rp, 2 + (f.X < a)); f.put(np.hypot(f.X - a, f.Y - b) < s * .8, "kulit", 3); f.put((np.hypot(f.X - a, f.Y - b + s * .3) < s * .82) & (f.Y < b), "rambut", 1)
            if r.random() < .16: f.gores([(a + s, b + s), (a + s * 1.5, b - s * 1.6)], "kulit", 3, 1.4)
        f.warnai((kali, kali * .94, kali)); c.blit(f, 0, 0); y += s * 1.9


def cg_b13_1():
    c = langit(hx("4c9cd8 70b4e0 98cce4 c4e4e8 f0f4e0"), 90); awan(c, 26, 5, hx("b8d0e4 d8e8f0 f4f8fa ffffff"), 14, (8, 18), 8)
    for x, a in ((60, 58), (420, 58)): gedung(c, "b_s_menara_2", x, a + 24, (.96, .96, .94))
    gedung(c, "b_s_istana", 240, 92, (.94, .94, .94))
    f = F(cahaya=(-.5, -.8)); f.isi([(-6, 74, 1), (486, 74, 1), (486, 160, 1), (-6, 160, 1)], "redwood", 2.2, 5, 1, halus=False); tempel(c, f); penonton(c, 80, 146, 3)
    for i, (x, rp) in enumerate(((14, "matahari"), (92, "blue"), (168, "giok"), (318, "purple"), (392, "cloth_r"), (462, "kaisar"))): f = F(); panji(f, x, 88, 62, rp, -1 if x > 440 else 1, 26, "gold"); tempel(c, f)
    f = F(cahaya=(-.4, -.8)); f.isi([(-6, 146, 1), (486, 146, 1), (486, 160, 1), (-6, 160, 1)], "stone", 3.6, 4, 1.4, halus=False)
    for x in range(0, W, 24): f.rect(x, 147, 1, 12, "stone", 1)
    tempel(c, f); lantai(c, 160, "6c5450 947464 bc9c80 dcc0a0 f0dcc0 fcf0d8")
    # pusaran api golok
    c.sinar(150, 130, 130, (255, 150, 50), .5)
    f = F(cahaya=(.5, -.7)); f.pita([(262, 74), (214, 36), (140, 24), (76, 44), (40, 84)], "fire", 4, 3, 18, 4, 1); f.pita([(256, 72), (212, 42), (144, 32), (86, 50)], "fire", 5, 2, 7, 2, .4); c.blit(f, 0, 0)
    t = F(cahaya=(.5, -.8)); x, y = 168, 86
    # golok di atas bahu
    t.pita([(226, 118), (242, 96)], "wood", 2, 6, kuat=1.2); t.pita([(234, 92), (252, 104)], "gold", 3.4, 5, kuat=1.2)
    m = t.isi([(240, 94, 1), (252, 100, 1), (292, 52), (304, 20, 1), (282, 24), (262, 48)], "metal", 3.4, 6, 2); t.gores([(252, 97), (288, 52), (302, 22)], "white", 5, 2); t.gores([(246, 90), (268, 52), (286, 28)], "fire", 4, 2, dalam=m)
    shuo(t, x, y, 1.12, mata="senyum", mulut="tawa", nada=-.6)
    lengan(t, [(206, 124), (226, 136), (232, 118)], "merah", 20, 22, 20); lengan(t, [(130, 126), (112, 152), (132, 168)], "merah", 21, 22, 20); tangan(t, 232, 108, 1, .5, "k_sawo", "genggam"); tangan(t, 138, 164, 1, .3, "k_sawo", "genggam")
    t.isi([(196, 118), (212, 122), (222, 140), (206, 142), (194, 132)], "black", 2.8, 4, 2); t.gores([(200, 124), (214, 134)], "gold", 4, 1.6)
    tempel(c, t, (1, .96, .92), (0, 0, 0), (255, 220, 140), (1, -1)); pemain(c, 356, 106, 1.12, (.94, .92, .94), (255, 224, 160), (-1, -1), 14, True)
    titik(c, 70, hx("ffd860 ff9030 fff4c0"), (30, 10, 330, 180), 4, .3)
    return c


def cg_b13_2():
    c = langit(hx("5c5488 8c6494 c07c8c e8a07c fcc880 ffe8a8"), 128); c.sinar(368, 104, 220, (255, 224, 140), .8); c.px[np.hypot(c.X - 368, c.Y - 100) < 17] = (255, 250, 220)
    awan(c, 60, 9, hx("a86c84 d0907c f0b888 ffdca0"), 14, (7, 15), 10, .5); gunung(c, [(300, 92, 26), (440, 88, 30)], 6, hx("7c6488 90708c b08890 d0a090"), 126, (250, 204, 140), 40)
    # ladang gandum
    n = noise(W, H, 3, 4, 1.2); m = c.Y >= 122 + (n - .5) * 4; c.px[m] = dith(3.8 - (c.Y - 122) / 34 + (n - .5) * 2.4, hx("7c4830 a86c38 d49848 ecc064 fce498"))[m]
    r = R(4)
    for i in range(800):
        y = int(126 + r.random() ** .8 * 144); x = int(r.integers(0, W)); h = int(2 + (y - 120) * .1); c.px[max(0, y - h):y, x] = hx("a86c38 ecc064 fce498")[int(r.integers(3))]; c.px[max(0, y - h - 2):max(0, y - h), x:x + 1 + (h > 7)] = (255, 236, 160)
    gedung(c, "b_s_gudang_2", 60, 148, (1, .82, .76), (10, 2, 0)); pohon2(c, [("oak", 1, 446, 140)], (1, .72, .6), (14, 2, 0))
    f = F(cahaya=(.8, -.5))
    for x, y, s in ((26, 184, 1), (52, 188, 1.1), (80, 184, .95), (40, 164, .95), (66, 164, 1)): f.isi([(x - 15 * s, y), (x - 13 * s, y - 14 * s), (x - 5 * s, y - 20 * s), (x + 5 * s, y - 20 * s), (x + 13 * s, y - 14 * s), (x + 15 * s, y)], "rami", 3.2, 5, 2); f.gores([(x - 6 * s, y - 18 * s), (x + 6 * s, y - 18 * s)], "cloth_r", 3, 2)
    tempel(c, f, (1, .86, .78), (6, 0, 0), (255, 220, 140))
    t = F(cahaya=(.8, -.5)); x, y = 186, 82
    lian(t, x, y, 1.12, mata="sayu", mulut="senyum", nada=.4)
    lengan(t, [(152, 124), (148, 152), (176, 166)], "gandum", 18, 22, 25, v=3.4); lengan(t, [(216, 124), (230, 146), (216, 160)], "gandum", 16, 19, 22, v=3.4)
    t.isi([(176, 146, 1), (206, 140, 1), (212, 168, 1), (182, 174, 1)], "giok", 3, 3, 1.4, halus=False); t.isi([(180, 144, 1), (207, 139, 1), (210, 160, 1), (185, 166, 1)], "bone", 4.4, 3, .8, halus=False)
    for i in range(4): t.gores([(186, 149 + i * 4), (202, 146 + i * 4)], "wood", 1, 1)
    tangan(t, 182, 172, .9, .3, bentuk="genggam"); tangan(t, 214, 156, .85, -.4, bentuk="genggam"); t.gores([(214, 152), (222, 132)], "bamboo", 4, 2)
    tempel(c, t, (1, .9, .84), (6, 2, 0), (255, 226, 150), (1, -1), 2); pemain(c, 326, 116, 1.0, (.78, .66, .72), (255, 220, 140), (1, -1), 5)
    titik(c, 40, hx("ffe8a0 fff8d8"), (60, 90, 470, 200), 6); c.sinar(368, 100, 320, (255, 200, 120), .24)
    return c


# ================================================================ Bab 14
def cg_b14_1():
    c = langit(hx("0a1030 141c4c 24306c 3c4888"), 150); bintang(c, 170, 110, 7); bulan(c, 392, 44, 17)
    gunung(c, [(300, 92, 26), (350, 80, 28), (440, 96, 30)], 6, hx("18285c 203468 304478 40548c"), 150, (70, 84, 140), 50); puncak_awan(c, 152, 5, False); c.tutup((c.Y > 128) * .35, (30, 40, 90), 5)
    tanah(c, 160, "10242c 1c3c3c 2c5448 407058", 3); pohon2(c, [("peach", 1, 446, 170), ("oak", 0, 306, 160)], (.52, .5, .78))
    # rumah: tiang, atap beranda, lantai kayu
    f = F(cahaya=(.2, -.9)); f.isi([(-6, 20, 1), (232, 20, 1), (232, 180, 1), (-6, 180, 1)], "wood", 2.2, 8, 1, halus=False)
    for x0 in (20, 124):
        f.rect(x0, 50, 88, 118, "fire", 5); f.put((f.X >= x0) & (f.X < x0 + 88) & (f.Y >= 50) & (f.Y < 168), "gandum", 4.6 - np.hypot(f.X - x0 - 44, f.Y - 100) / 70)
        for a in range(x0, x0 + 89, 22): f.rect(a, 50, 2, 118, "wood", 1)
        for b in (50, 78, 106, 134, 166): f.rect(x0, b, 90, 2, "wood", 1)
    f.isi([(-6, -6, 1), (262, -6, 1), (276, 24, 1), (258, 28), (-6, 26, 1)], "roof", 2, 5, 1.6)
    for x in range(4, 262, 9): f.gores([(x, -4), (x + 3, 24)], "roof", 1, 1)
    f.rect(-6, 27, 262, 4, "wood", 1); f.isi([(224, 28, 1), (238, 28, 1), (238, 186, 1), (224, 186, 1)], "redwood", 2.8, 4, 2, halus=False); tempel(c, f, (.78, .6, .66))
    c.sinar(120, 108, 170, (255, 190, 100), .5)
    f = F(cahaya=(-.2, -.9)); f.isi([(-6, 170, 1), (300, 170, 1), (340, 200, 1), (-6, 200, 1)], "wood", 3, 6, 1, halus=False); f.isi([(-6, 200, 1), (340, 200, 1), (340, 216, 1), (-6, 216, 1)], "wood", 1.8, 4, 1, halus=False)
    for a in range(20, 330, 34): f.gores([(a, 170), (a + a * .1, 200)], "wood", 1, 1)
    tempel(c, f, (.86, .68, .7)); lentera_gantung(c, 180, 42, 1.4, .6); lentera_gantung(c, 60, 42, 1.4, .6)
    pemain(c, 112, 108, .96, (.72, .6, .74), (255, 214, 140), (-1, -1), 3)
    # meja rendah: dua cangkir dan mangkuk benih teratai jiwa
    f = F(cahaya=(.3, -.8)); meja(f, 176, 300, 162, 10, 14); cangkir(f, 194, 166); cangkir(f, 282, 166)
    m = f.isi([(214, 148, 1), (262, 148, 1), (256, 162), (246, 168), (230, 168), (220, 162)], "giok", 3.2, 4, 2); tempel(c, f, (.9, .76, .8)); uap(c, 194, 153, 16); uap(c, 282, 153, 16)
    c.sinar(238, 138, 66, (255, 180, 230), .8); f = F(cahaya=(0, -1))
    for a, b in ((-16, -8), (16, -8), (-9, -15), (9, -15)): f.isi([(238, 148, 1), (238 + a * .9, 146 + b * .3), (238 + a, 146 + b, 1), (238 + a * .3, 142 + b * .6)], "mawar", 4, 2, 1.4)
    f.isi([(238, 120, 1), (244, 132), (242, 146), (234, 146), (232, 132)], "gold", 4.6, 3, 1.4); tempel(c, f); c.sinar(238, 134, 30, (255, 246, 220), .7)
    titik(c, 40, hx("ffd0ec fff0c0 ffe8f8"), (196, 70, 290, 150), 4, .2); titik(c, 24, hx("e8ffa0"), (290, 90, 470, 200), 9, .2)
    return c


def cg_b14_2():
    c = F(); c.a[:] = True; c.px[:] = dith(3.2 - np.hypot((c.X - 330) / 1.3, c.Y - 90) / 62 + (noise(W, H, 12, 3) - .5) * .6, hx("0e0c20 1c1830 342440 583848 885444"))
    f = F(cahaya=(.8, -.4))
    f.rect(36, 24, 92, 76, "wood", 1); f.put((f.X >= 40) & (f.X < 124) & (f.Y >= 28) & (f.Y < 96), "malam", 2 + (f.Y - 28) / 60)
    for a in (40, 67, 94, 121): f.rect(a, 28, 2, 68, "wood", 2)
    f.rect(36, 60, 92, 2, "wood", 2); tempel(c, f, (.8, .72, .86)); bintang(c, 1, 2)
    r = R(2)
    for _ in range(60):                                                          # salju turun di luar jendela
        x, y = int(r.integers(43, 120)), int(r.integers(29, 95)); c.px[y, x] = (200, 216, 240) if (x - 40) % 27 > 2 else c.px[y, x]
    # ranjang
    f = F(cahaya=(.7, -.6)); f.isi([(150, 40, 1), (164, 40, 1), (164, 200, 1), (150, 200, 1)], "bark", 2.6, 4, 2, halus=False); f.isi([(150, 96, 1), (150, 82), (172, 74), (196, 82, 1), (196, 150, 1), (150, 150, 1)], "bark", 2.4, 4, 2)
    f.isi([(158, 128, 1), (460, 128, 1), (478, 200, 1), (150, 200, 1)], "bone", 3.2, 8, 1.2, halus=False); f.isi([(170, 108), (190, 98), (232, 98), (250, 110), (248, 134), (176, 136)], "white", 3.6, 7, 1.6)     # bantal
    # anak tidur miring menghadap kita
    x, y = 214, 112
    f.isi([(x - 21, y - 2), (x - 14, y - 19), (x + 4, y - 23), (x + 19, y - 13), (x + 22, y + 4), (x + 12, y + 16), (x - 14, y + 14)], "rambut", 2.6, 5, 2.2)
    m = f.isi([(x - 14, y - 4), (x - 6, y - 11), (x + 8, y - 11), (x + 16, y - 3), (x + 15, y + 9), (x + 6, y + 17), (x - 5, y + 17), (x - 14, y + 9)], "kulit", 3.7, 5, 1.4)
    for a in (-8, 7): f.gores([(x + a - 3, y + 5), (x + a, y + 7), (x + a + 3, y + 5)], "rambut", 0, 1.4)
    for a in (-9, 9): f.isi(((f.X - x - a) / 5) ** 2 + ((f.Y - y - 10) / 3) ** 2 < 1, "mawar", 3.8, 2, .6, garis=False, dalam=m)
    f.gores([(x - 1, y + 13), (x + 1, y + 12), (x + 3, y + 13)], "kulit", 0, 1)
    f.isi([(x - 16, y - 12), (x, y - 16), (x + 17, y - 11), (x + 17, y - 2), (x, y - 5), (x - 16, y - 2)], "blue", 4.4, 3, 1.4)           # kompres
    f.isi([(168, 146), (184, 130), (214, 134), (250, 128), (330, 134), (420, 138), (470, 160), (480, 212, 1), (150, 212, 1)], "cloth_r", 3, 10, 2.2)
    for q in ([(210, 140), (230, 170), (224, 208)], [(290, 138), (300, 170), (290, 208)], [(370, 142), (388, 176), (384, 208)]): f.gores(q, "cloth_r", 1.6, 2.4, 1)
    r = R(6)
    for _ in range(16): a, b = r.integers(190, 450), r.integers(152, 206); f.dot(a, b, "gold", 5); f.dot(a + 1, b, "gold", 4); f.dot(a, b + 1, "gold", 4)
    f.pita([(236, 134), (262, 141), (288, 143)], "white", 4, 16, 13); tangan(f, 296, 143, .7, 1.4, bentuk="telapak"); tempel(c, f, (.92, .78, .84), (0, 0, 0), (255, 214, 150), (1, -1))
    # pemain duduk di tepi ranjang, menggenggam tangan itu
    pemain(c, 372, 88, 1.08, (.7, .58, .74), (255, 210, 140), (1, -1), 0)
    f = F(cahaya=(.8, -.5)); lengan(f, [(336, 130), (320, 148), (314, 146)], "white", 20, 20, 18, v=2.8); tangan(f, 303, 146, 1, -1.4, bentuk="genggam"); tempel(c, f, (.84, .7, .8), (0, 0, 0), (255, 214, 150))
    # meja kecil: lilin dan Frost Marrow
    f = F(cahaya=(0, -1)); meja(f, 414, 484, 148, 9, 40); f.rect(436, 126, 7, 22, "bone", 4); f.rect(441, 126, 2, 22, "bone", 2); f.isi([(450, 138, 1), (476, 138, 1), (472, 150), (454, 150)], "blue", 3, 3, 2)
    for a, b in ((456, 134), (463, 130), (469, 134)): f.isi([(a - 4, b + 5), (a - 2, b - 5, 1), (a + 3, b - 6, 1), (a + 4, b + 5)], "ice", 4, 2, 1.6)
    tempel(c, f, (.94, .8, .8)); api_obor(c, 440, 125, 1.1, .8); c.sinar(463, 132, 22, (150, 220, 255), .6); c.sinar(440, 118, 240, (255, 180, 100), .36)
    return c


# ================================================================ Bab 15
def takhta(f, x, y, rp="kaisar", s=1.0):
    k = L(x, y, s)
    f.isi(k([(-46, 60, 1), (-46, -30), (-54, -44), (-36, -48), (-20, -66), (0, -76, 1), (20, -66), (36, -48), (54, -44), (46, -30), (46, 60, 1)]), rp, 3, 8, 2.2); f.isi(k([(-34, 60, 1), (-34, -28), (-16, -48), (16, -48), (34, -28), (34, 60, 1)]), "cloth_r", 2.6, 8, 1.6)
    for a in (-1, 1): f.isi(k([(a * 46, 22), (a * 66, 18), (a * 70, 30), (a * 62, 34), (a * 62, 70, 1), (a * 46, 70, 1)]), rp, 3, 4, 2); f.isi(np.hypot(f.X - x - a * 47 * s, f.Y - y + 44 * s) < 7 * s, "cloth_r", 4, 3, 2)
    f.isi(np.hypot(f.X - x, f.Y - y + 60 * s) < 8 * s, "giok", 4, 3, 2)


def aula_istana(c, senja=False):
    c.a[:] = True; c.px[:] = dith(3.4 - np.abs(c.X - 240) / 100 - c.Y / 170 + (noise(W, H, 12, 3) - .5) * .7, hx("1c0c20 38142c 5c1c2c 84302c ac5434"))
    f = F(cahaya=(0, -1))
    for x in (22, 92, 388, 458): f.isi([(x - 13, -5, 1), (x + 13, -5, 1), (x + 13, 176, 1), (x - 13, 176, 1)], "redwood", 2.8, 8, 2, halus=False); f.rect(x - 17, 166, 34, 10, "gold", 2); f.pita([(x - 12, 40), (x + 12, 62), (x - 12, 86), (x + 12, 110), (x - 10, 134)], "gold", 3, 5, 6, 4)
    f.rect(0, 0, W, 16, "wood", 1); f.rect(0, 16, W, 3, "gold", 3)
    for x in range(4, W, 20): f.rect(x, 4, 12, 8, "teal", 3); f.rect(x + 4, 6, 4, 4, "gold", 4)
    tempel(c, f, (.86, .7, .74)); lantai(c, 158, "2c1424 4c2030 74303c a04c48 c87c5c", x0=240)


def cg_b15_1():
    c = F(); aula_istana(c); c.sinar(240, 60, 220, (255, 206, 120), .5, 150)
    f = F(cahaya=(-.3, -.9))
    for i, y in enumerate((176, 164, 152)): f.isi([(120 + i * 16, y, 1), (360 - i * 16, y, 1), (366 - i * 16, y + 13, 1), (114 + i * 16, y + 13, 1)], "stone", 3.6, 4, 1.4, halus=False); f.rect(120 + i * 16, y, 240 - i * 32, 2, "gold", 4)
    takhta(f, 240, 88, s=1.15); tempel(c, f, (1, .9, .84), (0, 0, 0), (255, 230, 150), (0, -1))
    # kaisar: mata satu terbuka, gelembung ingus palsu
    t = F(cahaya=(-.3, -.9)); x, y = 236, 78
    k = tokoh(t, x, y, 1.0, "kaisar", "bone", "white", "cloth_r", "bone", "sisir", "bob", None, "k_tua", "gold", "tutup", "biasa", .8, 1.0, janggut="panjang", rona=False)
    t.cap(int(x + 10) - 3, y + 1, [".####.", "######", "wwppw#", "wwppw.", "......"], {"#": ("k_tua", 0), "w": ("white", 5), "p": ("black", 0)})
    for a, b in ((-30, 34), (-36, 44), (-38, 56), (28, 34), (32, 44), (34, 56), (-22, 30), (20, 30)): t.isi(np.hypot(t.X - x - a, t.Y - y - b) < 6.4, "bone", 4, 3, 1.6)
    t.isi(k([(-17, -20), (-14, -34), (12, -35), (16, -20)]), "gold", 3, 4, 2); t.isi(k([(-26, -40, 1), (30, -40, 1), (32, -35, 1), (-26, -35, 1)]), "black", 2, 2, 1.4, halus=False)
    for a in range(-24, 32, 5): t.gores(k([(a, -34), (a, -24)]), ("cloth_r", "gold", "giok")[a % 3], 4, 1)
    t.isi(np.hypot(t.X - x - 13, t.Y - y - 13) < 5, "ice", 4.4, 3, 2); lengan(t, [(208, 116), (196, 138), (214, 150)], "kaisar", 17, 19, 22); lengan(t, [(268, 116), (282, 134), (268, 150)], "kaisar", 16, 19, 22); tangan(t, 224, 148, .8, .4, "k_tua", "genggam"); tangan(t, 260, 148, .8, -.4, "k_tua", "genggam")
    t.a &= t.Y < 154; tempel(c, t, (1, .94, .88)); f = F(); f.isi([(196, 150), (240, 144), (284, 150), (290, 178, 1), (190, 178, 1)], "kaisar", 3, 6, 2); tempel(c, f, (.96, .86, .82))
    # menteri membungkuk berjajar, ada yang mengintip
    for x, y, s, rp, g in ((60, 186, .86, "purple", "gelung"), (112, 180, .78, "teal", "gelung"), (156, 188, .84, "blue", "gelung"), (326, 188, .84, "bata2", "gelung"), (372, 180, .78, "dedalu", "gelung"), (424, 186, .86, "purple", "gelung")):
        f = F(cahaya=(0, -1)); sosok(f, x, y, s, rp, "gold", "gold", "rambut", g); f.isi([(x - 11 * s, y - 100 * s), (x + 11 * s, y - 100 * s), (x + 9 * s, y - 112 * s), (x - 9 * s, y - 112 * s)], "black", 2.4, 3, 2); f.rect(x - 24 * s, y - 104 * s, 48 * s, 2, "black", 2); tempel(c, f, (.66, .5, .62), (0, 0, 0), (255, 206, 120), (1 if x < 240 else -1, -1))
    for i, (a, b, s) in enumerate(((290, 60, 4), (300, 46, 5), (314, 28, 7))):                       # z tidur, digambar
        f = F(); f.gores([(a, b), (a + s, b)], "white", 4, 1.4); f.gores([(a + s, b), (a, b + s)], "white", 4, 1.4); f.gores([(a, b + s), (a + s, b + s)], "white", 4, 1.4); c.blit(f, 0, 0)
    return c


def cg_b15_2():
    c = F(); aula_istana(c); c.warnai((.62, .5, .76))
    c.sinar(240, 50, 90, (255, 180, 100), .5)
    f = F(cahaya=(-.3, -.9))
    for i, y in enumerate((176, 164, 152)): f.isi([(120 + i * 16, y, 1), (360 - i * 16, y, 1), (366 - i * 16, y + 13, 1), (114 + i * 16, y + 13, 1)], "stone", 3.4, 4, 1.4, halus=False)
    takhta(f, 240, 88, s=1.15); tempel(c, f, (.9, .72, .78), (0, 0, 0), (255, 214, 140), (0, -1))
    m = np.clip(1 - np.abs(c.X - 240 - (c.Y - 90) * .1) / (18 + c.Y * .22), 0, 1); c.layar(m * .55, (255, 190, 110), 6)
    f = F(cahaya=(-.3, -.9)); f.isi([(196, 140), (240, 132), (284, 140), (288, 156, 1), (192, 156, 1)], "cloth_r", 3.4, 5, 2)     # bantal dan mahkota
    f.isi([(218, 136, 1), (214, 110, 1), (226, 122), (232, 104, 1), (240, 120), (248, 104, 1), (254, 122), (266, 110, 1), (262, 136, 1)], "gold", 3.8, 4, 2.2); f.pita([(217, 134), (240, 138), (263, 134)], "gold", 3, 5)
    for a in (228, 240, 252): f.isi(np.hypot(f.X - a, f.Y - 128) < 3, "cloth_r" if a == 240 else "giok", 4, 2, 1.4)
    tempel(c, f, (1, .9, .84)); c.sinar(240, 122, 60, (255, 230, 150), .6)
    # Lian di kiri, Kun di kanan, keduanya setengah gelap
    t = F(cahaya=(.8, -.4)); lian(t, 84, 96, 1.0, mata="sayu", mulut="biasa", nada=1.0); lengan(t, [(56, 136), (56, 160), (84, 172)], "gandum", 16, 19, 22, v=3.4); lengan(t, [(110, 136), (116, 158), (92, 172)], "gandum", 15, 18, 22, v=3.4); tempel(c, t, (.76, .64, .78), (0, 0, 0), (255, 206, 130), (1, -1), 2)
    t = F(cahaya=(.8, -.4)); x, y = 84, 90
    tokoh(t, x, y, 1.04, "black", "gold", "black", "gold", "rambut", "belah", "panjang", "gold", "kulit", "wood", "tajam", "biasa", -1.4, 1.16, 1.8, 3.2, "tipis", rona=False)
    for a in (-1, 1):
        for i in range(3): t.isi([(x + a * (20 + i * 3), y + 34 + i * 9), (x + a * (42 + i * 2), y + 36 + i * 10), (x + a * (48 + i), y + 48 + i * 11, 1), (x + a * (24 + i * 2), y + 46 + i * 10)], "gold" if i % 2 else "black", 3, 4, 2)
        t.pita([(x + a * 42, y + 38), (x + a * 54, y + 26), (x + a * 52, y + 14)], "gold", 3.4, 7, 5, 2)
    t.isi([(x - 12, y - 28), (x - 16, y - 44, 1), (x - 6, y - 36), (x, y - 50, 1), (x + 6, y - 36), (x + 14, y - 44, 1), (x + 10, y - 28)], "gold", 3.6, 3, 2); t.balik(84); u = F(); u.px, u.a = np.roll(t.px, 312, 1), np.roll(t.a, 312, 1); tempel(c, u, (.72, .6, .74), (0, 0, 0), (255, 206, 130), (-1, -1), 2)
    pemain(c, 240, 176, .8, (.4, .34, .52), (255, 206, 130), (0, -1), 2)
    titik(c, 40, hx("ffd890 fff0c8"), (190, 20, 290, 160), 4)
    return c


# ================================================================ Bab 16
def cg_b16_1():
    c = langit(hx("04101c 082030 0c3444 144c58 2c6c70"), 200); r = R(6)
    for x in range(20, 480, 58): c.layar(np.clip(1 - np.abs(c.X - x - (c.Y - 200) * .16) / 14, 0, 1) * np.clip(c.Y / 160, 0, 1) * .22, (140, 230, 220), 5)
    for x, y, k in ((40, 176, .6), (104, 166, .5), (376, 166, .5), (440, 176, .6)): gedung(c, "b_langit_pilar", x, y, (.34, .62, .66)); gedung(c, "b_langit_pilar", x + 2, y - 60, (.34, .62, .66)) if x in (40, 440) else None
    f = F(cahaya=(0, 1)); f.isi([(20, 60, 1), (96, 38), (240, 24, 1), (384, 38), (460, 60, 1), (440, 74), (240, 56), (40, 74)], "teal", 2, 6, 2); tempel(c, f, (.5, .72, .76))
    for i in range(16): x = 30 + i * 28; h = r.integers(8, 34); c.px[70:70 + h, x] = c.px[70:70 + h, x + 1] = (36, 96, 78)
    air(c, 160, hx("5cc4b8 34909c 1c6078 0e3c54 082438"), pantul=.42)
    # bulan bersinar dari bawah air
    e = np.hypot((c.X - 240) / 92, (c.Y - 196) / 26); c.sinar(240, 190, 250, (190, 240, 255), .75, 130)
    c.px[e < 1] = dith(3.4 - e * 1.6 + (noise(W, H, 7, 4, 1.4) - .5) * 1.6, hx("74b4d0 a4dcec d4f4fa ffffff"))[e < 1]; c.px[(np.abs(e - 1.12) < .03) | (np.abs(e - 1.32) < .02)] = (150, 220, 226)
    f = F(cahaya=(0, 1)); f.isi([(182, 158, 1), (298, 158, 1), (314, 172, 1), (166, 172, 1)], "stone", 2.6, 5, 2, halus=False); f.isi([(166, 172, 1), (314, 172, 1), (308, 182, 1), (172, 182, 1)], "stone", 3.6, 4, 2, halus=False); tempel(c, f, (.56, .8, .86), (0, 0, 0), (220, 250, 255), (0, 1), 2)
    # Qi An berlutut, topeng putih Nether Moon di pangkuan altar
    f = F(cahaya=(0, 1)); sosok(f, 240, 164, 1.06, "r_pudar", "white", "seragam", "r_pudar", "lepas", duduk=True); f.gores([(233, 104), (231, 124), (234, 146)], "r_pudar", 4, 2); tempel(c, f, (.6, .8, .9), (0, 0, 0), (220, 250, 255), (0, 1), 2)
    f = F(cahaya=(0, 1)); f.isi([(284, 150), (298, 150), (300, 160), (291, 168), (282, 160)], "white", 4, 3, 1.6); f.rect(286, 156, 3, 2, "black", 0); f.rect(293, 156, 3, 2, "black", 0); f.isi([(180, 152, 1), (200, 150, 1), (202, 164, 1), (182, 166, 1)], "wood", 3, 3, 1, halus=False); f.gores([(187, 157), (195, 156)], "wood", 0, 1); f.gores([(191, 154), (191, 162), (196, 161)], "wood", 0, 1); tempel(c, f, (.74, .88, .92))
    pemain(c, 392, 118, 1.02, (.3, .46, .56), (180, 244, 250), (-1, 1), 4); titik(c, 60, hx("c8fff4 80e0d8 ffffff"), (90, 30, 400, 190), 3, .2)
    return c


def cg_b16_2():
    c = langit(hx("06030f 0e0820 1c1040 30186a 5830a0 8c54d0"), 250); bintang(c, 90, 90, 6, "6c5cb0 b0a0f0 f0e8ff")
    # bulan raksasa terbit dari jurang
    c.sinar(262, 190, 260, (150, 90, 230), .8); d = np.hypot(c.X - 262, c.Y - 184)
    n = noise(W, H, 16, 5) * .6 + noise(W, H, 6, 6) * .4; m = d < 104; c.px[m] = dith(2.8 + ((c.Y - 184) * -.4 - (c.X - 262) * .4) / 104 - (n > .66) * 1.0, hx("7c50c0 a880e0 ccb0f4 e8dcff ffffff"), .6)[m]
    f = F(cahaya=(.2, .9)); a = f.isi([(-6, 90, 1), (40, 104), (96, 140), (124, 176), (112, 280, 1), (-6, 280, 1)], "nether", 1.2, 10, 2); b = f.isi([(486, 96, 1), (440, 116), (404, 152), (396, 190), (410, 280, 1), (486, 280, 1)], "nether", 1.2, 10, 2)
    for m in (a, b): f.put(m & (noise(W, H, 3, 6, 6) > .68) & ~tepi_dalam(m), "nether", 0)
    tempel(c, f, (.9, .9, 1), (0, 0, 0), (204, 176, 244), (0, -1), 1)
    for x, y in ((14, 96), (52, 112), (460, 112)): gedung(c, "tree_dead", x, y + 8, (.36, .24, .52), (0, 0, 0), (0, 40))
    # orang bertopeng putih di dua tebing
    for x, y, s in ((24, 122, .6), (52, 134, .64), (80, 156, .7), (106, 182, .76), (30, 170, .8), (66, 194, .86), (464, 130, .6), (436, 146, .66), (412, 176, .74), (454, 180, .84)):
        f = F(cahaya=(.8 if x < 240 else -.8, .3)); sosok(f, x, y, s, "nether", "purple", "purple", "black", "pendek", muka="biasa"); f.isi([(x - 7 * s, y - 100 * s), (x + 7 * s, y - 100 * s), (x + 7 * s, y - 88 * s), (x, y - 81 * s), (x - 7 * s, y - 88 * s)], "white", 4, 2, 1.2); f.dot(x - 3 * s, y - 94 * s, "black", 0); f.dot(x + 3 * s, y - 94 * s, "black", 0); f.dot(x - 3 * s, y - 93 * s, "black", 0); f.dot(x + 3 * s, y - 93 * s, "black", 0); tempel(c, f, (.8, .74, .96), (0, 0, 0), (214, 190, 250), (1 if x < 240 else -1, 0))
    t = F(cahaya=(.5, .4)); x, y = 214, 80
    k = tokoh(t, x, y, 1.14, "nether", "purple", "purple", "purple", "purple", "belah", "panjang", None, "k_pucat", "purple", "sayu", "biasa", 1.0, .92, .8, 2.8, rona=False)
    q = topeng(kurva(k([(5, -21), (14, -13), (15, 5), (11, 13), (5, 20), (4, 6)]))); w = q & (t.px[..., 0] > 120); t.put(w, "bone", 4); t.gores(k([(5, -18), (4, 4), (5, 19)]), "bone", 1, 1); t.gores(k([(8, 3), (14, 3)]), "black", 0, 1.4)      # separuh topeng
    lengan(t, [(250, 124), (272, 140), (280, 126)], "nether", 17, 22, 26, v=2.8); lengan(t, [(178, 124), (168, 152), (190, 170)], "nether", 18, 22, 28, v=2.8); tangan(t, 284, 114, .95, .2, "k_pucat"); tempel(c, t, (1, .96, 1.04), (4, 2, 8), (226, 200, 255), (1, 1), 2)
    f = F(cahaya=(-.4, -.8)); e = (np.hypot(f.X - 150, f.Y - 76) < 48) & (np.hypot(f.X - 168, f.Y - 70) > 44);     # sabit tipis melayang
    f.isi(e, "white", 4, 4, 1.6); g = F(); g.px, g.a = f.px, f.a & ~t.a; c.sinar(118, 82, 50, (200, 170, 255), .4); c.blit(g, 0, 0)
    pemain(c, 352, 136, .92, (.34, .26, .54), (226, 200, 255), (-1, 0), 6, True); kelopak(c, 30, hx("ccb0f4 e8dcff"), (60, 20, 460, 200), 5)
    return c


ANGKAT = [[(-12, -78), (-20, -96), (-15, -122)], [(12, -78), (20, -96), (15, -122)]]
SORAK = [[(-12, -78), (-17, -64), (-19, -44)], [(12, -78), (21, -92), (22, -116)]]


def surai(t, k, s, rp="r_api"):
    """Surai matahari: rambut dan janggut Yan Zhuo menyatu jadi duri api."""
    t.isi(k([(np.cos(a) * 31, np.sin(a) * 31 - 4) for a in np.arange(0, 6.28, .4)]), rp, 2.2, 6, 2); r = R(3)
    for lp, (r0, l0, n) in enumerate(((27, 58, 13), (22, 45, 12))):
        for i in range(n):
            a = -np.pi * .5 + (i - (n - 1) / 2) * 4.7 / n; l = l0 + r.uniform(-5, 6); u = np.array((np.cos(a), np.sin(a))); v = np.array((-u[1], u[0])); q = lambda p, w: tuple(u * p + v * w + (0, -4))
            t.isi(k([q(r0 - 6, -9), q(l * .62, -9 + lp), (*q(l, 5), 1), q(l * .6, 7), q(r0 - 6, 9)]), rp, 2.8 + lp * .5, 4, 2.6); t.gores(k([q(r0, 0), q(l * .7, 0), q(l * .92, 3)]), rp, 4 if lp else 3, 1.6)


# ================================================================ Bab 17
def cg_b17_1():
    c = langit(hx("240c1c 4c1620 842820 c04c24 ec8434 fcc464"), 152); c.sinar(238, 150, 230, (255, 170, 70), .7, 120)
    gumpal(c, 30, 30, 3, (40, 14, 28), .35, .75, sy=5); gumpal(c, 70, 22, 6, (90, 28, 30), .5, .6, sy=4)
    gunung(c, [(60, 104, 40), (420, 100, 40)], 5, hx("4c1c24 5c2428 74302c 8c4030"), 158, (190, 90, 50), 40); r = R(4)
    # tiga barisan: emas-api, hitam-emas, pasir
    for y, s, n in ((148, .16, 60), (156, .22, 48), (166, .3, 34)):
        f = F(cahaya=(0, -1))
        for i in range(n):
            x = (i + .5) * W / n + r.normal(0, 2); rp = ("matahari", "black", "sand")[int(x * 3 // W)]
            f.isi([(x - 13 * s, y), (x - 9 * s, y - 62 * s), (x + 9 * s, y - 62 * s), (x + 13 * s, y)], rp, 2.2, 2, 1.4); f.isi(np.hypot(f.X - x, f.Y - y + 72 * s) < 11 * s, "black", 2, 1.4, 1); f.gores([(x + 14 * s, y), (x + 14 * s, y - 118 * s)], "black", 1, 1); f.dot(x + 14 * s, y - 120 * s, "gold", 5)
        tempel(c, f, (.6, .36, .36), (10, 0, 0), (255, 180, 90), (0, -1), 0)
    for x, y, h, rp, lb in ((44, 156, 74, "matahari", "gold"), (112, 162, 84, "matahari", "gold"), (206, 154, 76, "black", "gold"), (278, 162, 86, "black", "gold"), (366, 156, 74, "sand", "black"), (430, 162, 84, "sand", "black")): f = F(); panji(f, x, y, h, rp, 1, 30, lb); tempel(c, f, (.86, .62, .56), (6, 0, 0), (255, 200, 110))
    tanah(c, 170, "2c1018 48181c 6c2824 984430 c06c40", 3)
    # tiang gerbang di tepi gambar
    f = F(cahaya=(0, -1))
    for x0, x1 in ((-10, 56), (424, 490)):
        f.isi([(x0, 26, 1), (x1, 26, 1), (x1, 280, 1), (x0, 280, 1)], "stone", 2.2, 9, 2, halus=False)
        for j, y in enumerate(range(30, 270, 14)): f.rect(x0, y, x1 - x0, 1, "stone", 1); [f.rect(x, y, 1, 14, "stone", 1) for x in range(x0 + j % 2 * 12, x1, 24) if x0 < x < x1]
    f.isi([(-6, -6, 1), (486, -6, 1), (486, 18, 1), (440, 26), (240, 20), (40, 26), (-6, 18, 1)], "roof", 1.8, 5, 1.6); f.rect(-6, 24, 492, 5, "redwood", 2); tempel(c, f, (.62, .46, .56), (0, 0, 0), (255, 170, 90), (0, 1))
    # He Shi dari belakang, balok gerbang di bahu, Jenderal di atasnya
    t = F(cahaya=(0, -1)); x, y = 240, 74; k = L(x, y, 1.0)
    b = t.isi(k([(-14, 14), (-34, 22), (-56, 34), (-62, 60), (-52, 110), (-50, 210, 1), (50, 210, 1), (52, 110), (62, 60), (56, 34), (34, 22), (14, 14)]), "k_sawo", 2.8, 12, 2.2); m = t.isi(k([(-26, 24), (-32, 60), (-40, 110), (-44, 210, 1), (44, 210, 1), (40, 110), (32, 60), (26, 24), (8, 30), (-8, 30)]), "rami", 2.8, 10, 2.2)
    for g in ([(-18, 40), (-22, 80), (-24, 140)], [(18, 40), (22, 80), (24, 140)], [(0, 50), (2, 100), (0, 150)]): t.gores(k(g), "rami", 1.4, 3, 1.2, m, 2)
    t.pita(k([(-40, 92), (0, 98), (40, 92)]), "cloth_r", 3, 11, kuat=1.4, dalam=m)
    for a in (-1, 1):
        t.pita(k([(a * 52, 48), (a * 84, 62), (a * 92, 34)]), "k_sawo", 2.8, 26, 24, 20); t.pita(k([(a * 88, 54), (a * 92, 40)]), "bone", 3.4, 22, 20)
    t.isi([(108, 88, 1), (372, 88, 1), (372, 108, 1), (108, 108, 1)], "bark", 3, 6, 2, halus=False)
    for a in (120, 356): t.rect(a, 87, 5, 22, "metal", 3)
    t.isi(k([(-15, 8), (-20, -6), (-17, -22), (-8, -31), (8, -31), (17, -22), (20, -6), (15, 8), (8, 18), (-8, 18)]), "k_sawo", 2.8, 6, 2); t.isi(k([(-17, 0), (-19, -12), (-15, -26), (0, -34), (15, -26), (19, -12), (17, 0), (10, 5), (-10, 5)]), "rambut", 2.6, 6, 2.2)
    for a in (-1, 1): t.isi(np.hypot((t.X - x - a * 20) / 4, (t.Y - y + 2) / 6) < 1, "k_sawo", 2.8, 2, 1.6); tangan(t, x + a * 93, y + 24, 1.3, 0, "k_sawo", "genggam")
    u = F(cahaya=(0, -1)); t, badan_ = u, t
    j = [(x + 36, 58), (x + 30, 46), (x + 36, 36), (x + 46, 38), (x + 52, 26), (x + 60, 27), (x + 62, 40), (x + 56, 54), (x + 48, 58)]; t.isi(j, "bone", 4, 5, 2.2); t.isi([(x + 30, 46), (x + 20, 34), (x + 28, 34), (x + 36, 42)], "r_api", 3.4, 3, 2); t.isi([(x + 52, 26), (x + 53, 18), (x + 57, 22), (x + 60, 17), (x + 62, 27)], "cloth_r", 3.4, 2, 1.6); t.isi([(x + 61, 30, 1), (x + 69, 33, 1), (x + 61, 36, 1)], "gold", 4, 1.4, 1); t.dot(x + 58, 30, "black", 0); t.dot(x + 58, 31, "black", 0); badan_.blit(t, 8, 30); t = badan_
    tempel(c, t, (.66, .5, .58), (0, 0, 0), (255, 190, 100), (0, -1), 2)
    for x, y in ((90, 178), (392, 182)): api_obor(c, x, y, 2.4, .6)
    titik(c, 90, hx("ffb050 ff7028 ffe0a0"), (0, 30, 480, 230), 4, .25); r = R(9)
    for _ in range(16):                                                      # hujan panah
        a, b = r.integers(60, 420), r.integers(34, 120); f = F(); f.gores([(a, b), (a - 7, b + 12)], "black", 1, 1); c.blit(f, 0, 0)
    return c


def cg_b17_2():
    c = langit(hx("3c0c28 741c2c b0342c e4642c fca040 ffd870"), 190); d = np.hypot(c.X - 196, c.Y - 112)
    for i in range(20): a = np.arctan2(c.Y - 112, c.X - 196); c.layar((np.sin(a * 14 + .4) > .55) * np.clip(1 - d / 330, 0, 1) * .16 * (i == 0), (255, 220, 120), 4)
    c.sinar(196, 112, 260, (255, 190, 80), .6); m = d < 92; c.px[m] = dith(4.4 - np.clip((c.Y - 40) / 130, 0, 1) * 3.4 + (noise(W, H, 20, 4, 1.4) - .5) * .9, hx("d83c28 f0642c fc9838 ffc858 ffeca0"))[m]
    for y, w in ((132, 2), (144, 3), (156, 5), (168, 7)): c.px[(np.abs(c.Y - y) < w / 2) & m] = (196, 60, 48)
    awan(c, 182, 5, hx("4c1430 7c2434 b84438 e87c40 fcbc64"), 60, (12, 28), 7)
    gedung(c, "tree_dead", 452, 158, (.4, .14, .22), (0, 0, 0), (1, 40))
    f = F(cahaya=(-.2, -.9)); m = f.isi([(-6, 204, 1), (70, 190), (196, 184), (330, 190), (420, 180), (486, 194, 1), (486, 280, 1), (-6, 280, 1)], "volcano", 2.2, 9, 2); q = noise(W, H, 6, 21); f.put(m & (np.abs(q - .5) < .02) & (f.Y > 194), "fire", 4); tempel(c, f, (.8, .6, .66), (0, 0, 0), (255, 200, 100), (0, -1))
    for x, h in ((26, 96), (66, 84), (420, 86)): f = F(); panji(f, x, 196, h, "matahari", 1, 26, "gold", True); tempel(c, f, (.62, .4, .42), (0, 0, 0), (255, 200, 110))
    t = F(cahaya=(.3, -.7)); x, y, s = 190, 84, 1.2; k = L(x, y, s)
    surai(t, k, s); tokoh(t, x, y, s, "merah", "gold", "black", "gold", "r_api", None, None, None, "k_sawo", "gold", "tajam", "biasa", -2.0, 1.2, 3, 2.8, rona=False)
    for g in ([(-9, -8), (0, -10), (9, -8)], [(-7, -13), (0, -15), (8, -13)]): t.gores(k(g), "k_sawo", 1, 1)
    for a, l, z in ((-17, 26, 6), (16, 26, 6), (-12, 36, 7), (13, 35, 7), (-5, 46, 8), (8, 44, 8), (2, 54, 9)): t.isi(k([(a - z, 9), (a + z, 9), (a + z * .6 + (a - 2) * .2, l * .6), (a + (a - 2) * .5, l, 1), (a - z * .7 + (a - 2) * .2, l * .6)]), "r_api", 3 + (abs(a - 2) < 5) * .4, 4, 2.4); t.gores(k([(a, 14), (a + (a - 2) * .3, l * .8)]), "r_api", 4, 1.4)
    for a in (-13, -6, 1, 8, 14): t.isi(k([(a - 5, -19), (a - 1, -13), (a + 1, -6 - abs(a) * .1, 1), (a + 3, -13), (a + 5, -20)]), "r_api", 3.2, 3, 2)
    t.pita(k([(5, 11), (-4, 11), (-14, 17)]), "r_api", 3.8, 6, 6, 2); t.pita(k([(7, 11), (14, 11), (21, 17)]), "r_api", 3.8, 6, 6, 2); t.gores(k([(3, 15), (9, 15)]), "merah", 0, 1.6)
    for a in (-1, 1): t.isi(k([(a * 22, 32), (a * 46, 28), (a * 66, 14, 1), (a * 56, 40), (a * 42, 52), (a * 26, 46)]), "black", 2.8, 5, 2.2); t.gores(k([(a * 26, 40), (a * 44, 36), (a * 60, 20)]), "gold", 4, 1.6)
    lengan(t, [(236, 138), (258, 150), (262, 130)], "merah", 22, 24, 26); lengan(t, [(144, 138), (132, 164), (156, 184)], "merah", 23, 25, 26); tangan(t, 264, 114, 1.05, .1, "k_sawo"); tempel(c, t, (.94, .74, .74), (0, 0, 0), (255, 224, 140), (-1, -1), 1)
    c.sinar(266, 84, 40, (255, 220, 120), .9); m = np.hypot(c.X - 266, c.Y - 82) < 11; c.px[m] = (255, 246, 200)
    pemain(c, 374, 116, 1.05, (.5, .34, .46), (255, 210, 120), (-1, -1), 16, True); titik(c, 90, hx("ffc050 ff7828 ffecb0"), (10, 10, 470, 210), 4, .25)
    return c


def cg_b17_3():
    c = F(); c.a[:] = True; c.px[:] = dith(2.8 - np.abs(c.X - 190) / 110 - np.abs(c.Y - 90) / 140 + (noise(W, H, 12, 3) - .5) * .6, hx("0c0c1c 181828 2c2434 443038 684438"))
    # pintu terbuka ke hujan di kanan
    f = F(); f.rect(330, 10, 130, 176, "bark", 2); f.put((f.X >= 338) & (f.X < 452) & (f.Y >= 18) & (f.Y < 186), "malam", 2 + f.Y / 90); tempel(c, f, (.86, .86, .96)); m = (c.X >= 338) & (c.X < 452) & (c.Y >= 18) & (c.Y < 186)
    for x, y in ((356, 160), (430, 168)): c2 = benda("tree_pine", (0, 40)); c2.warnai((.36, .42, .66)); c.blit(c2, x - 20, y - 60)
    hujan(c, 330, (150, 170, 214), 4, (8, 16), .2, .55, m); papan_kayu(c, 184, (.46, .38, .5))
    # altar bertingkat dengan papan nama tanpa tulisan
    f = F(cahaya=(0, 1))
    for i, (y, x0, x1) in enumerate(((78, 40, 270), (112, 28, 282), (148, 14, 296))): f.isi([(x0, y, 1), (x1, y, 1), (x1 + 4, y + 9, 1), (x0 - 4, y + 9, 1)], "redwood", 3, 4, 1.4, halus=False); f.rect(x0 - 4, y + 9, x1 - x0 + 8, 26, "redwood", 1)
    for y, x0, n, d in ((78, 62, 7, 31), (112, 54, 7, 34), (148, 48, 6, 42)):
        for i in range(n):
            x = x0 + i * d; baru = y == 148 and i == 3; h = 26 if not baru else 32; rp = "bark" if not baru else "bone"
            f.isi([(x - 7, y, 1), (x - 7, y - h + 5), (x, y - h - 2), (x + 7, y - h + 5), (x + 7, y, 1)], rp, 3 if not baru else 4, 3, 1.6); f.rect(x - 3, y - h + 7, 7, h - 11, "gold" if not baru else "cloth_r", 2 if not baru else 3); f.rect(x - 9, y - 3, 19, 3, rp, 2)
    for x in (30, 68, 112, 152, 196, 236, 280): f.rect(x - 1, 140, 3, 8, "bone", 4)
    tempel(c, f, (.86, .68, .66), (0, 0, 0), (255, 200, 120), (0, 1))
    for x in (30, 68, 112, 152, 196, 236, 280): api_obor(c, x + .5, 139, .55, .5)
    f = F(cahaya=(0, -1)); f.isi([(70, 160, 1), (110, 160, 1), (104, 176), (76, 176)], "tembaga", 3, 4, 2); [f.gores([(84 + i * 6, 162), (83 + i * 6, 146)], "cloth_r", 3, 1) for i in range(3)]; tempel(c, f, (.92, .78, .74))
    for i in range(3): c.px[145, 83 + i * 6] = (255, 190, 90); uap(c, 83 + i * 6, 143, 46, (170, 150, 150))
    # Xiaoman berlutut menunduk, satu koin di depan papan baru
    t = F(cahaya=(-.8, -.4)); sosok(t, 256, 216, 1.12, "scale_g", "bone", "bark", "r_coklat", "kuda", duduk=True); tempel(c, t, (.62, .54, .62), (0, 0, 0), (255, 196, 110), (-1, -1), 2)
    f = F(); f.isi(np.hypot(f.X - 174, f.Y - 153) < 4, "gold", 4, 2, 2); c.blit(f, 0, 0); pemain(c, 356, 122, 1.0, (.46, .42, .6), (255, 190, 110), (-1, -1), 2)
    c.sinar(170, 120, 210, (255, 180, 100), .3); return c


# ================================================================ Bab 18
def cg_b18_1():
    c = langit(hx("5c94c8 84b4d8 b4d4e0 dce8dc f8f0d0"), 90); awan(c, 40, 5, hx("b8d0e4 d8e8f0 f4f8fa ffffff"), 14, (8, 18), 8); gunung(c, [(60, 40, 30), (150, 54, 26), (330, 50, 26), (430, 36, 30)], 4, hx("7898b0 90acb8 acc4c0 c8d8c8"), 92, (232, 236, 214), 40)
    puncak_awan(c, 94, 5); lantai(c, 102, "6c6460 948c80 bcb4a0 dcd4bc f0ecd8", x0=240)
    f = F(cahaya=(-.5, -.8))
    for x in (34, 446): f.isi([(x - 9, -5, 1), (x + 9, -5, 1), (x + 9, 170, 1), (x - 9, 170, 1)], "redwood", 3, 6, 2.2, halus=False); f.rect(x - 13, 162, 26, 9, "stone", 4)
    f.isi([(-6, -6, 1), (486, -6, 1), (486, 12, 1), (430, 22), (240, 14), (50, 22), (-6, 12, 1)], "roof", 2.4, 5, 1.8); tempel(c, f)
    # barisan belakang: enam ketua menghadap kita
    for x, y, s, rp, rb, g, kl in ((96, 168, .74, "langit_p", "r_abu", "gelung", None), (146, 154, .72, "blue", "rambut", "gelung", None), (194, 146, .72, "tungku", "r_api", "pendek", "k_sawo"), (286, 146, .72, "giok", "bone", "lepas", None), (334, 154, .72, "guntur", "bone", "pendek", "k_sawo"), (384, 168, .76, "malam", "rambut_b", "lepas", None)):
        RAMP.setdefault("tungku", hx("2e0c18 641a1e a42c22 dc5430 f88c50 ffcc90")); RAMP.setdefault("guntur", hx("24143e 463070 6c50a4 9678d0 c2aaf0 ece0ff"))
        f = F(cahaya=(-.5, -.8)); sosok(f, x, y, s, rp, "gold", "gold", rb, g, muka="biasa"); sawo(f, kl) if kl else None; tempel(c, f, (1, .98, .94), (0, 0, 0), (255, 255, 230), (-1, -1), 0)
    f = F(); a = 194; f.gores([(a - 9, 72), (a, 70), (a + 9, 72)], "gold", 4, 3); a = 286; f.isi([(a - 8, 76), (a - 9, 66), (a, 70), (a + 9, 66), (a + 8, 76)], "peach", 4, 2, 1.6); c.blit(f, 0, 0)
    # kursi kosong di ujung sana
    f = F(cahaya=(-.5, -.8)); f.isi([(226, 84, 1), (254, 84, 1), (254, 130, 1), (226, 130, 1)], "wood", 3, 4, 1.8, halus=False); f.isi([(231, 90, 1), (249, 90, 1), (249, 122, 1), (231, 122, 1)], "bark", 2, 4, 1.4, halus=False); f.isi([(222, 122, 1), (258, 122, 1), (262, 132, 1), (218, 132, 1)], "wood", 4, 3, 1, halus=False); tempel(c, f); c.sinar(240, 108, 46, (255, 246, 200), .4)
    # meja bundar dengan peta benua
    f = F(cahaya=(-.5, -.8)); e = lambda rx, ry, y=166: ((f.X - 240) / rx) ** 2 + ((f.Y - y) / ry) ** 2 < 1
    f.isi(e(150, 38, 176) & (f.Y > 166), "wood", 1.8, 5, 1); f.isi(e(150, 36), "wood", 3.4, 6, 1.2); f.isi(e(138, 31), "wood", 4, 5, .8); tempel(c, f, (1, .94, .88))
    p = np.array(Image.open(ART / "benua_dunia.png").convert("RGB").resize((168, 40), Image.BOX)); g = F()
    for j in range(40):
        w = 128 + j; ix = (np.arange(w) * 168 / w).astype(int); g.px[146 + j, 240 - w // 2:240 - w // 2 + w] = p[j, ix]; g.a[146 + j, 240 - w // 2:240 - w // 2 + w] = True
    c.blit(g, 0, 0); f = F(cahaya=(-.5, -.8))
    for x, y in ((132, 160), (152, 148), (330, 148), (350, 160), (128, 174), (352, 176)): cangkir(f, x, y + 6, .7)
    tempel(c, f)
    # barisan depan dari belakang, di tepi supaya meja terlihat
    for x, y, s, rp, rb, g, kl in ((60, 214, .96, "grey", "rambut", "pendek", None), (112, 224, .98, "matahari", "r_api", "kuda", None), (372, 224, .98, "dedalu", "rambut", "gelung", None), (424, 214, .96, "ice", "rambut_k", "lepas", None)): f = F(cahaya=(-.5, -.8)); sosok(f, x, y, s, rp, "gold", "gold", rb, g); tempel(c, f, (.92, .9, .94), (0, 0, 0), (255, 255, 230), (-1, -1), 1)
    pemain(c, 240, 170, .84, (.94, .94, .98), (255, 255, 236), (-1, -1), 2); return c


def cg_b18_2():
    c = langit(hx("060a20 0c1438 142456 24387c 3c549c"), 120); bintang(c, 260, 110, 5)
    c.a[:] = True; m = c.Y >= 104; n = noise(W, H, 12, 4, 3); c.px[m] = dith(.6 + (n - .5) * 2 + (c.Y - 104) / 90, hx("0a1430 101e40 182c50 243c5c"), .8)[m]
    gunung(c, [(40, 84, 30), (130, 90, 26), (230, 80, 30), (340, 88, 30), (440, 78, 34)], 6, hx("0e1a40 14224c 1c2c58 263a68"), 118, (40, 66, 116), 30)
    # sembilan nadi bercahaya bertemu di puncak
    r = R(4); f = F()
    for i in range(9):
        x1 = 18 + i * 55; y1 = 108 + abs(i - 4) * 2; P = kurva([(240, 206), (240 + (x1 - 240) * .4 + r.normal(0, 14), 164 + r.normal(0, 6)), (240 + (x1 - 240) * .72 + r.normal(0, 14), 132 + r.normal(0, 4)), (x1, y1)], False, 60)
        for j, (x, y) in enumerate(P): w = 3.4 * (1 - j / len(P)) + .8; f.a |= (np.abs(f.X - x) < w) & (np.abs(f.Y - y) < w * .5)
        q = np.clip(1 - np.abs(c.X - x1) / 5, 0, 1) * (c.Y < y1) * np.clip(c.Y / y1, 0, 1); c.layar(q * .8, hx("ffd070 ff8c50 c8a0ff 80e8ff a0ffc0 fff0a0 ff90b0 90b0ff ffffff")[i], 6)
    c.layar(np.clip(1 - ndi.distance_transform_edt(~f.a) / 9, 0, 1) ** 1.6 * .8, (90, 220, 255), 7); c.px[f.a] = (224, 255, 250)
    for _ in range(170):                                                          # lampu kota di dataran
        x, y = int(r.integers(4, 476)), int(108 + r.random() ** 1.4 * 64); c.px[y, x:x + 1 + (y > 130)] = ((255, 208, 120), (255, 170, 80))[int(r.integers(2))]
    # atap-atap sekte
    awan(c, 218, 8, hx("142450 24386c 3c5890 5c7cb4 88a8d0"), 34, (12, 24), 6)
    for nm, x, y in (("b_s_aula_3", 62, 276), ("b_s_pustaka_3", 150, 290), ("b_s_kuil_2", 420, 318), ("b_s_asrama_2", 342, 276)): gedung(c, nm, x, y, (.62, .56, .86), (0, 0, 10)); c.sinar(x, min(y - 40, 220), 46, (255, 180, 90), .4)
    f = F(cahaya=(0, -1)); f.isi([(-6, 240, 1), (486, 240, 1), (486, 280, 1), (-6, 280, 1)], "stone", 2.4, 5, 1.4, halus=False); tempel(c, f, (.5, .5, .8), (0, 0, 0), (140, 220, 255), (0, -1))
    pemain(c, 262, 130, .98, (.5, .54, .84), (170, 240, 255), (0, -1), 10); lentera_untai(c, 0, 176, 214, 184, 9, .7, 14)
    titik(c, 60, hx("a0f0ff ffffff ffe0a0"), (0, 90, 480, 210), 6, .2); return c


# ================================================================ Bab 19
def cg_b19_1():
    c = langit(hx("3c4c6c 546884 748c9c 98acb0 bcc8c0"), 130); gumpal(c, 30, 30, 3, (62, 74, 100), .4, .7, sy=5); gunung(c, [(40, 76, 30), (440, 70, 34)], 4, hx("5c7088 6c8494 8498a0 9cb0b0"), 130, (170, 186, 184), 50)
    gedung(c, "b_s_aula_2", 330, 150, (.74, .78, .86)); gedung(c, "b_s_menara_2", 40, 152, (.7, .76, .86)); pohon2(c, [("pine", 1, 88, 150), ("peach", 0, 440, 154)], (.7, .76, .82))
    lantai(c, 148, "3c4858 546474 748890 98a8a8 b8c4bc", x0=200); m = c.Y > 152; k = m & (noise(W, H, 16, 6, 1.4) > .62); c.px[k] = (c.px[k] * .8 + np.array((40, 52, 60)) * .8).clip(0, 255).astype(np.uint8)
    f = F(cahaya=(-.2, -.9)); bangku(f, 236, 330, 172); [f.dot(x, 171, "ice", 5) for x in range(240, 328, 5)]; tempel(c, f, (.8, .82, .88))
    # hujan di mana-mana kecuali di sekeliling Ling Xiao
    e = np.hypot((c.X - 160) / 74, (c.Y - 120) / 128); hujan(c, 900, (196, 212, 232), 4, (8, 16), .15, .55, e > 1); r = R(7)
    for _ in range(140):
        x, y = int(r.integers(3, 476)), int(r.integers(156, 268))
        if e[y, x] > 1.05: c.px[y, x - 2:x + 3:2] = (220, 232, 244); c.px[y - 1, x] = (220, 232, 244)
    c.px[(np.abs(e - 1) < .008) & (c.Y < 230)] = (240, 244, 250); c.sinar(160, 100, 130, (255, 250, 226), .5, m=e < 1.1)
    t = F(cahaya=(-.2, -.9)); x, y = 160, 88; s = 1.1; k = L(x, y, s)
    t.put(np.abs(np.hypot(t.X - x, t.Y - y + 4) - 42) < 1.5, "gold", 5); [t.isi(k([(np.cos(a) * 38, np.sin(a) * 38 - 4), (np.cos(a + .08) * 44, np.sin(a + .08) * 44 - 4), (np.cos(a - .08) * 44, np.sin(a - .08) * 44 - 4)]), "gold", 4, 1.4, 1) for a in np.arange(0, 6.28, .785)]
    tokoh(t, x, y, s, "langit_p", "gold", "white", "gold", "langit_p", "belah", "panjang", None, "kulit", "gold", "senyum", "senyum", 0, .86, v=3.6, rona=False)
    t.isi(k([(-12, -24), (-10, -44), (10, -45), (12, -24), (0, -27)]), "langit_p", 3.8, 4, 1.8); t.pita(k([(-12, -25), (0, -28), (12, -25)]), "gold", 3.6, 3.4); t.isi(k([(0, -42), (5, -36), (0, -30), (-5, -36)]), "qi", 3.6, 2, 1.6)
    lengan(t, [(126, 128), (130, 154), (164, 160)], "langit_p", 18, 22, 26, v=3.6); lengan(t, [(190, 128), (196, 150), (166, 160)], "langit_p", 16, 20, 26, v=3.6); t.pita([(154, 148), (160, 174)], "gold", 3.4, 4); t.pita([(172, 147), (168, 174)], "gold", 3.4, 4)
    tempel(c, t, (1, .99, 1), (0, 0, 0), (255, 255, 240), (-1, -1), 1); pemain(c, 392, 116, 1.05, (.66, .7, .84), (220, 232, 250), (-1, -1), 2); hujan(c, 120, (206, 220, 240), 9, (8, 16), .15, .5, c.X > 330)
    return c


def cg_b19_2():
    c = langit(hx("1c1840 342c5c 5c4c80 8c74a0 c4a0a8"), 200); c.sinar(240, 10, 240, (255, 240, 180), .7, 110)
    awan(c, 70, 5, hx("342c58 544c7c 8478a0 b8a8bc ecd8c8"), 60, (14, 30), 8, 3); awan(c, 26, 8, hx("6c6490 9c90b0 ccbcc8 f4e4d0 fffcec"), 44, (12, 26), 8, 3)
    i = Image.open(ART / "b_surga_gerbang.png").convert("RGBA"); a = np.array(i.resize((int(i.width * .66), int(i.height * .66)), Image.NEAREST)); g = F(a.shape[1], a.shape[0]); g.px, g.a = a[..., :3].copy(), a[..., 3] > 127; g.warnai((1, .96, .86), (10, 6, 0)); c.blit(g, 240 - g.w // 2, 2); c.sinar(240, 60, 60, (255, 250, 220), .7)
    for i in range(11): f = F(cahaya=(0, 1)); x = 30 + i * 42; sosok(f, x, 80 + abs(i - 5) * 3, .3, "langit_p", "gold", "gold", "rambut_k", "gelung", muka="biasa"); f.gores([(x + 7, 80 + abs(i - 5) * 3), (x + 7, 42 + abs(i - 5) * 3)], "gold", 5, 1); (tempel(c, f) if abs(i - 5) > 1 else None)
    tanah(c, 176, "14182c 20283c 304048 48605c 6c8470", 4)
    for nm, x, y in (("b_s_asrama_2", 130, 200), ("b_s_pustaka_2", 350, 200), ("b_s_aula_3", 240, 208)): gedung(c, nm, x, y, (.6, .56, .78), (4, 2, 8))
    # kubah pelindung sekte
    q = np.hypot((c.X - 240) / 178, (c.Y - 208) / 112); k = (q < 1) & (c.Y < 214); c.layar(np.clip((q - .72) / .28, 0, 1) * k * .7, (90, 220, 240), 7); c.px[(np.abs(q - 1) < .012) & (c.Y < 214)] = (210, 255, 255)
    hx6 = (np.abs(np.sin(c.X * .11 + c.Y * .06)) < .05) | (np.abs(np.sin(c.X * .11 - c.Y * .06)) < .05); c.layar(hx6 * k * np.clip((q - .5) / .5, 0, 1) * .4, (160, 250, 255), 5)
    for i, (a, b, d) in enumerate((((190, 70), (176, 90), (160, 108)), ((250, 66), (262, 82), (252, 98)), ((330, 72), (338, 92), (356, 122)), ((96, 76), (84, 130), (60, 190)), ((420, 80), (430, 130), (438, 194)))): petir(c, (a, b, d), 3.2, pendar=(230, 210, 255), seed=i + 3, cabang=3); c.sinar(d[0], d[1], 34, (255, 250, 220), .9)
    for x, s, rp, rb, g in ((60, .74, "seragam", "rambut", "gelung"), (100, .8, "matahari", "rambut", "kuda"), (146, .78, "scale_g", "r_coklat", "kuda"), (334, .78, "seragam", "rambut_c", "sanggul"), (380, .94, "rami", "rambut", "pendek"), (426, .76, "r_pudar", "r_pudar", "lepas")): f = F(cahaya=(0, -1)); sosok(f, x, 234, s, rp, "white", "gold", rb, g, tangan_ke=ANGKAT, tiup=5); tempel(c, f, (.5, .5, .74), (0, 0, 0), (190, 246, 255), (0, -1), 1)
    pemain(c, 240, 142, .94, (.56, .56, .84), (230, 250, 255), (0, -1), 10, True); hujan(c, 160, (220, 226, 255), 4, (8, 16), .1, .4); return c


# ================================================================ Bab 20
def surga_latar(c, y=150, cols="4c78c0 78a4dc a8ccf0 d4e8fa f4fafe fffef4"):
    c0 = langit(hx(cols), y); c.px[:], c.a[:] = c0.px, True


def cg_b20_1():
    c = F(); surga_latar(c, 200, "5c70b0 8498cc acbce0 d0d8ee ece8ec fff4e0"); c.sinar(240, 40, 260, (255, 252, 230), .5)
    gumpal(c, 40, 24, 3, (200, 210, 238), .5, .5); awan(c, 150, 5, hx("8c9cd0 b0bee4 d4dcf4 f0f2fc ffffff"), 60, (12, 26), 8, 3)
    f = F(cahaya=(0, 1)); f.isi([(-6, -6, 1), (486, -6, 1), (486, 20, 1), (380, 30), (240, 24), (100, 30), (-6, 20, 1)], "langit_p", 3, 6, 1.8); [f.rect(x, 4, 14, 3, "gold", 4) for x in range(6, 480, 26)]; tempel(c, f, (.92, .94, 1))
    # orang-orang yang jadi pilar: kaki batu, tangan menyangga langit
    def pilar_orang(x, y, s, rp, rb, g, retak=.5, kali=(1, 1, 1)):
        f = F(cahaya=(-.5, -.6)); h = 126 * s; yy = y - 26 * s
        ya = yy - 118 * s; f.isi([(x - 17 * s, 18, 1), (x + 17 * s, 18, 1), (x + 17 * s, ya, 1), (x - 17 * s, ya, 1)], "langit_p", 3.2, 7 * s, 2.2, halus=False); [f.rect(x + a * s, 18, 1.6 * s, ya - 18, "langit_p", 2) for a in (-9, -1, 7)]
        for q in (26, ya - 4 * s): f.isi([(x - 23 * s, q, 1), (x + 23 * s, q, 1), (x + 20 * s, q + 7 * s, 1), (x - 20 * s, q + 7 * s, 1)], "langit_p", 3.8, 3, 1.6, halus=False); f.rect(x - 20 * s, q + 7 * s, 40 * s, 2, "gold", 4)
        kolom = f.a.copy(); sosok(f, x, yy, s, rp, "gold", "gold", rb, g, tangan_ke=ANGKAT, muka="tutup")
        batu_ = f.a & (noise(W, H, 5 * s + 1, int(x)) < retak + (f.Y - (yy - 50 * s)) / (90 * s)) & ~kolom; L_ = f.px[batu_].mean(-1, keepdims=True); f.px[batu_] = np.clip(L_ * .55 + np.array((104, 112, 140)), 0, 255)
        f.isi([(x - 24 * s, yy - 4 * s, 1), (x + 24 * s, yy - 4 * s, 1), (x + 28 * s, y, 1), (x - 28 * s, y, 1)], "langit_p", 3, 4, 1.8, halus=False); f.rect(x - 24 * s, yy - 4 * s, 48 * s, 2, "gold", 4); m = f.a & (np.abs(noise(W, H, 4, int(x) + 3) - .5) < .012) & (f.Y > ya); f.px[m] = (255, 224, 130); tempel(c, f, kali)
    for x, y, s, rp, rb, g in ((150, 158, .5, "teal", "rambut", "gelung"), (206, 154, .46, "purple", "bone", "lepas"), (276, 154, .46, "bata2", "rambut_c", "sanggul"), (330, 158, .5, "blue", "r_abu", "gelung")): pilar_orang(x, y, s, rp, rb, g, .5, (.86, .9, 1))
    awan(c, 168, 9, hx("9cace0 c0ccee e0e6fa f6f8ff ffffff"), 40, (10, 22), 5, 3); lantai(c, 182, "8c98c4 b0bcdc d0d8ee e8ecf8 fafafe", x0=240)
    pilar_orang(82, 206, .96, "white", "rambut", "gelung", .42); pilar_orang(400, 206, .96, "teal", "bone", "gelung", .42)      # guru Shen dan Ruan
    c.sinar(82, 110, 60, (255, 240, 180), .35); c.sinar(400, 110, 60, (255, 240, 180), .35); pemain(c, 240, 136, .92, (.8, .84, .98), (255, 252, 230), (0, -1), 3); titik(c, 50, hx("ffe8a0 ffffff"), (30, 40, 450, 200), 4, .2); return c


def yuncang(t, x, y, s=1.0, **q):
    k = L(x, y, s)
    tokoh(t, x, y, s, **{"rp": "blue", "kerah": "langit_p", "dalam": "white", "sabuk": "gold", "rambut": "langit_p", "poni": "belah", "belakang": "panjang", "kulit": "k_langit", "iris": "gold", "mata": "sayu", "mulut": "biasa", "nada": 1.4, "janggut": "panjang", "rona": False, "v": 3.2, **q})
    t.isi(k([(-8, -25), (-11, -32), (-4, -38), (5, -36), (8, -26)]), "langit_p", 3.6, 3, 2); t.gores(k([(-18, -28), (2, -33), (18, -38)]), "wood", 2, 3 * s, 2); t.gores(k([(12, -36), (17, -43)]), "wood", 2, 1.4)
    for g in ([(9, -14), (12, -8), (10, -3)], [(12, 7), (14, 12), (12, 16)], [(-9, 6), (-11, 10)]): t.gores(k(g), "gold", 4, 1.2)


def cg_b20_2():
    c = F(); surga_latar(c, 190, "2c4c9c 5078c0 84a8dc b8d0f0 e4eef8 fff8e4"); c.sinar(240, 60, 250, (255, 250, 224), .8); awan(c, 120, 5, hx("7c94d0 a8bce4 d0dcf4 f0f4fc ffffff"), 50, (12, 26), 8, 3)
    d = np.hypot(c.X - 240, c.Y - 66)
    for a, w, col in ((76, 1.6, (255, 236, 160)), (88, .8, (255, 250, 220)), (104, 1, (255, 226, 140))): c.px[np.abs(d - a) < w] = col
    for i in range(24): a = i * np.pi / 12; f = F(); f.gores([(240 + np.cos(a) * 80, 66 + np.sin(a) * 80), (240 + np.cos(a) * (100 if i % 2 else 112), 66 + np.sin(a) * (100 if i % 2 else 112))], "gold", 4, 2, 1); f.a &= f.Y < 170; c.blit(f, 0, 0)
    for x in (40, 104, 376, 440): gedung(c, "b_surga_pilar", x, 176 + (x in (40, 440)) * 10, (.94, .96, 1)); gedung(c, "b_surga_pilar", x, 92 + (x in (40, 440)) * 10, (.94, .96, 1))
    f = F(cahaya=(-.3, -.9)); n = 9
    for i in range(n): y = 134 + i * i * .9 + i * 5; w = 62 + i * 14; y2 = 134 + (i + 1) ** 2 * .9 + (i + 1) * 5; f.isi([(240 - w, y, 1), (240 + w, y, 1), (240 + w + 6, y2, 1), (240 - w - 6, y2, 1)], "langit_p", 3.8 if i % 2 == 0 else 3.4, 3, 1, halus=False); f.rect(240 - w, y, 2 * w, 1.4 + i * .1, "white", 5); f.rect(240 - w, y + 2, 2 * w, 1, "gold", 4)
    takhta(f, 240, 74, "langit_p", 1.0); tempel(c, f, (1, .99, .97)); t = F(cahaya=(-.3, -.9)); yuncang(t, 236, 72, .92); lengan(t, [(210, 106), (196, 124), (200, 134)], "blue", 16, 19, 20, v=3.2); lengan(t, [(264, 106), (280, 122), (278, 134)], "blue", 15, 19, 20, v=3.2)
    tangan(t, 200, 133, .7, .2, "k_langit", "genggam"); tangan(t, 279, 133, .7, -.2, "k_langit", "genggam"); t.a &= t.Y < 138; tempel(c, t); f = F(cahaya=(-.3, -.9)); f.isi([(204, 134), (240, 128), (276, 134), (284, 158, 1), (196, 158, 1)], "blue", 3.4, 6, 2); tempel(c, f)
    awan(c, 206, 9, hx("90a4dc b8c8ee dce4fa f6f8ff ffffff"), 26, (12, 24), 6, 3, -20, 130); awan(c, 206, 12, hx("90a4dc b8c8ee dce4fa f6f8ff ffffff"), 26, (12, 24), 6, 3, 350, 500)
    pemain(c, 240, 190, .74, (.84, .88, 1), (255, 252, 224), (0, -1), 4); titik(c, 50, hx("fff0b0 ffffff"), (100, 10, 380, 180), 4, .2); return c


def benua_bawah(c, x, y, rx, ry):
    """Benua yang hidup, dilihat dari langit lewat celah awan."""
    p = np.array(Image.open(ART / "benua_dunia.png").convert("RGB").resize((int(rx * 2), int(ry * 2)), Image.BOX)); e = np.hypot((c.X - x) / rx, (c.Y - y) / ry) + noise(W, H, 9, 5) * .3
    u, v = np.clip((c.X - x + rx).astype(int), 0, p.shape[1] - 1), np.clip((c.Y - y + ry).astype(int), 0, p.shape[0] - 1); c.px[e < .95] = p[v, u][e < .95]; e = np.where((np.abs(c.X - x) >= rx - 1) | (np.abs(c.Y - y) >= ry - 1), 1, e); k = (e >= .95) & (e < 1.0); c.px[k] = (255, 255, 255)


def cg_b20_3():
    c = F(); surga_latar(c, 120, "3c5cac 6488cc 98b8e4 ccdef4 f0f6fc fffcec"); c.sinar(150, 60, 260, (255, 250, 224), .6); awan(c, 110, 5, hx("8ca0d8 b4c4ea dce4f8 f6f8fe ffffff"), 50, (12, 24), 8, 3)
    benua_bawah(c, 336, 146, 124, 56); awan(c, 210, 9, hx("8ca0d8 b4c4ea dce4f8 f6f8fe ffffff"), 60, (14, 30), 7, 3); awan(c, 92, 12, hx("a0b0e0 c4d0f0 e4eafa fafbff ffffff"), 12, (10, 20), 5, 3, 210, 470)
    f = F(cahaya=(.4, -.8)); k = L(128, 104, 1.5); takhta(f, 128, 112, "langit_p", 1.5); f.isi(k([(-46, 60, 1), (-46, -30), (-54, -44), (-36, -48), (-20, -66), (0, -72, 1), (20, -66), (36, -48), (54, -44), (46, -30), (46, 60, 1)]), "langit_p", 3.4, 8, 1.6)      # punggung takhta
    f.isi(k([(-30, 60, 1), (-30, -22), (0, -44), (30, -22), (30, 60, 1)]), "langit_p", 2.8, 8, 1.6); f.isi(np.hypot(f.X - 128, f.Y - 100) < 15, "gold", 3.6, 4, 2); f.isi(np.hypot(f.X - 128, f.Y - 100) < 9, "qi", 4, 3, 2); tempel(c, f, (.92, .94, 1), (0, 0, 0), (255, 246, 210), (1, -1), 1)
    # pemain berdiri di sisi takhta miliknya, mahkota cahaya tipis
    pemain(c, 236, 96, 1.0, (.92, .94, 1), (255, 248, 214), (1, -1), 10); e = np.hypot((c.X - 237) / 30, (c.Y - 50) / 7); m = np.abs(e - 1) < .1; c.px[m] = (255, 232, 140); c.sinar(237, 60, 60, (255, 240, 180), .4)
    f = F(cahaya=(.4, -.8)); lengan(f, [(204, 134), (190, 150), (194, 154)], "white", 18, 19, 18, v=3); tangan(f, 194, 160, .9, .4, bentuk="genggam"); tempel(c, f, (.92, .94, 1)); titik(c, 70, hx("fff0b0 ffffff"), (180, 20, 470, 200), 4, .2); return c


def pintu_langit(c, x, y, s=1.0):
    """Pintu bundar terbuka: bumi pagi di dalamnya."""
    f = F(cahaya=(-.5, -.8)); q = np.hypot(f.X - x, f.Y - y); f.isi((q < 74 * s) & (f.Y < y + 60 * s), "langit_p", 3.4, 6, 2); f.isi((q < 68 * s) & (q > 62 * s) & (f.Y < y + 60 * s), "gold", 3.6, 3, 1.4); tempel(c, f)
    return (np.hypot(c.X - x, c.Y - y) < 61 * s) & (c.Y < y + 60 * s)


def cg_b20_4():
    c = F(); surga_latar(c, 170, "5484cc 80a8e0 b0d0f0 dcecf8 fcf6e8 ffeccc"); awan(c, 130, 5, hx("8ca0d8 b4c4ea dce4f8 f6f8fe ffffff"), 60, (12, 26), 8, 3); m = pintu_langit(c, 240, 88)
    g = langit(hx("6ca4d4 98c4dc d0dcc8 fce4b0 ffd898"), 110); g.sinar(210, 80, 100, (255, 244, 190), .9); gunung(g, [(196, 84, 14), (226, 70, 16), (268, 78, 18), (296, 88, 14)], 4, hx("6c98a4 84acac a4c4b0 c4d8b0"), 122, (244, 232, 180), 30); tanah(g, 118, "2c6048 4c8450 78a85c a8cc78 d4e498", 3)
    for nm, x, y in (("b_s_rumah_2", 264, 148), ("tree_peach", 200, 142)): gedung(g, nm, x, y, (1, .98, .92), (4, 4, 0), (0, 48) if "tree" in nm else None)
    c.px[m] = g.px[m]; c.sinar(240, 96, 150, (255, 244, 200), .4, m=~m)
    lantai(c, 146, "8c98c4 b0bcdc d0d8ee e8ecf8 fafafe", x0=240); [c.layar(((np.abs(c.X - 240) < 58 + (c.Y - 146) * .9) & (c.Y >= 146)) * .3, (255, 226, 150), 5)]
    # orang lalu-lalang dua arah lewat pintu
    for x, y, s, rp, g_, mk in ((196, 154, .4, "teal", "gelung", "tawa"), (222, 150, .34, "bata2", "pendek", None), (284, 154, .4, "purple", "sanggul", "tawa"), (262, 149, .32, "seragam", "gelung", None)): kecil(c, x, y, s, rp=rp, gaya=g_, muka=mk)
    f = F(cahaya=(-.2, -.9)); bangku(f, 120, 360, 196); f.rect(345, 217, 12, 5, "stone", 3); tempel(c, f); f = F(cahaya=(-.2, -.9))       # kaki yang pendek diganjal batu
    s = 1.22
    for x, y, rp, rb, g_, sb in ((190, 208, "white", "rambut", "gelung", "blue"), (282, 208, "blue", "langit_p", "lepas", "gold")): sosok(f, x, y, s, rp, "blue" if rp == "white" else "langit_p", sb, rb, g_, duduk=True)
    f.gores([(266, 128), (298, 122)], "wood", 2, 2.6); tempel(c, f, (.96, .96, 1), (0, 0, 0), (255, 244, 200), (0, -1), 2); f = F(cahaya=(-.2, -.9)); cangkir(f, 236, 197, .9); tempel(c, f); uap(c, 236, 184, 20)
    kelopak(c, 40, hx("fff0f0 f4a8b8"), (100, 30, 400, 190), 9); titik(c, 30, hx("fff0b0 ffffff"), (60, 10, 420, 180), 4, .2); return c


def cg_b20_5():
    c = F(); surga_latar(c, 190, "2c3c84 5470b4 90a8d8 ccd4ec f4e4dc ffdcb0"); c.sinar(240, 190, 260, (255, 226, 160), .6); awan(c, 170, 5, hx("7c8cc8 a8b0dc d8d0e8 f8e8e4 fff8ec"), 60, (12, 26), 8, 3)
    f = F(cahaya=(0, 1)); m = f.isi([(-6, -6, 1), (486, -6, 1), (486, 74, 1), (400, 86), (240, 80), (80, 86), (-6, 74, 1)], "langit_p", 2.8, 12, 2); f.put(m & (np.abs(noise(W, H, 9, 5) - .5) < .012), "gold", 4); [f.rect(x, q, 16, 3, "gold", 4) for q in (8, 62) for x in range(6, 480, 28)]; tempel(c, f, (.8, .84, .98), (0, 0, 0), (255, 226, 160), (0, 1), 1); c.sinar(240, 82, 230, (255, 240, 190), .6, 44)
    lantai(c, 184, "6c70a8 9498c4 bcbcdc e0d8e8 f8ece4", x0=240); T = lambda y, s: [[(-12, -78), (-19, -96), (-14, -(y - 86) / s)], [(12, -78), (19, -96), (14, -(y - 86) / s)]]
    for x, y, s, rp, rb, g, kl in ((66, 176, .74, "blue", "rambut", "gelung", 0), (118, 172, .7, "tungku2", "r_api", "pendek", 1), (166, 170, .68, "giok", "bone", "lepas", 0), (314, 170, .68, "guntur2", "bone", "pendek", 1), (362, 172, .7, "ice", "rambut_k", "lepas", 0), (414, 176, .74, "nether", "purple", "lepas", 0)):
        RAMP.setdefault("tungku2", hx("2e0c18 641a1e a42c22 dc5430 f88c50 ffcc90")); RAMP.setdefault("guntur2", hx("24143e 463070 6c50a4 9678d0 c2aaf0 ece0ff")); f = F(cahaya=(0, 1)); sosok(f, x, y, s, rp, "gold", "gold", rb, g, tangan_ke=T(y, s), muka="tawa"); sawo(f) if kl else None; tempel(c, f, (.92, .9, .98), (0, 0, 0), (255, 230, 170), (0, -1), 0)
    for x, y, s, rp, rb, g in ((30, 208, .98, "matahari", "rambut", "kuda"), (96, 226, 1.1, "rami", "rambut", "pendek"), (156, 208, .96, "scale_g", "r_coklat", "kuda"), (330, 208, .96, "r_pudar", "r_pudar", "lepas"), (392, 208, .98, "gandum", "rambut", "sanggul"), (450, 208, 1.0, "langit_p", "langit_p", "lepas")): f = F(cahaya=(0, -1)); sosok(f, x, y, s, rp, "white", "gold", rb, g, tangan_ke=T(y, s)); tempel(c, f, (.74, .72, .88), (0, 0, 0), (255, 236, 180), (0, -1), 1)
    p = F(cahaya=(0, -1)); [lengan(p, q, "white", 18, 17, 20, v=3) for q in ([(206, 182), (194, 140), (208, 104)], [(274, 182), (286, 140), (272, 104)])]; tangan(p, 208, 98, 1, .1); tangan(p, 272, 98, 1, -.1); tempel(c, p, (.84, .82, .94), (0, 0, 0), (255, 240, 190), (0, -1), 1); pemain(c, 240, 142, .96, (.84, .82, .94), (255, 240, 190), (0, -1), 3)
    titik(c, 70, hx("fff0b0 ffffff"), (20, 40, 460, 200), 4, .2); return c


def cg_b20_6():
    c = langit(hx("5c94c8 88b4d4 bcd0cc f4dcac ffe4ac fff4d4"), 124); c.sinar(96, 88, 240, (255, 240, 190), .8); c.px[np.hypot(c.X - 96, c.Y - 84) < 18] = (255, 254, 236)
    awan(c, 58, 33, hx("c4a8b0 e8c4b0 fce0bc fff4dc ffffff"), 14, (7, 15), 7, .4); gunung(c, [(40, 80, 26), (150, 76, 26), (440, 70, 30)], 29, hx("6c90a4 84a4b0 a4bcb4 c8d0b8 e8dcbc"), 126, (252, 232, 190), 50); puncak_awan(c, 128, 5)
    pohon2(c, [("pine", 0, 60, 146), ("peach", 0, 424, 150), ("pine", 1, 460, 150)], (.98, .94, .88), (8, 6, 0)); gedung(c, "b_s_pustaka_2", 120, 148, (1, .96, .88), (6, 4, 0)); gedung(c, "b_s_asrama_3", 356, 148, (1, .96, .88), (6, 4, 0)); gedung(c, "b_s_aula_3", 240, 152, (1, .96, .88), (6, 4, 0))
    lantai(c, 148, "786a58 a08c70 c8b48c e4d4a8 f8ecc8", x0=240); f = F(cahaya=(-.6, -.7)); bangku(f, 34, 446, 186); f.rect(240, 197, 6, 16, "wood", 2); tempel(c, f, (1, .96, .9))
    # duduk berjejer menghadap kita: Yuze, Xiaoman, Qi An, Old Gu, (kosong), Lian, Shuo, He Shi + Jenderal, Yun Cang
    for x, s, rp, rb, g, mk, kl in ((62, .92, "matahari", "rambut", "kuda", "tutup", 0), (106, .86, "scale_g", "r_coklat", "kuda", "tawa", 0), (150, .86, "r_pudar", "r_pudar", "lepas", "tawa", 0), (194, .88, "rami", "r_abu", "gelung", "biasa", "k_tua"), (286, .86, "gandum", "rambut", "sanggul", "tutup", 0), (328, .94, "merah", "r_api", "kuda", "tawa", "k_sawo"), (376, 1.08, "rami", "rambut", "pendek", "tawa", "k_sawo"), (424, .92, "blue", "langit_p", "lepas", "tutup", "k_langit")):
        f = F(cahaya=(-.6, -.7)); sosok(f, x, 196, s, rp, "white" if rp != "gandum" else "giok", "gold", rb, g, duduk=True, muka=mk); sawo(f, kl) if kl else None; tempel(c, f, (1, .97, .92), (0, 0, 0), (255, 248, 216), (-1, -1), 0)
    f = F(cahaya=(-.6, -.7)); cangkir(f, 240, 187, .9); f.isi([(394, 142), (398, 132), (404, 133), (408, 124), (413, 125), (414, 134), (410, 144)], "bone", 4, 3, 2); f.rect(409, 121, 3, 3, "cloth_r", 3); f.dot(411, 128, "black", 0); f.rect(414, 128, 3, 2, "gold", 4); tempel(c, f); uap(c, 240, 175, 18)
    kelopak(c, 50, hx("fff0f0 f4a8b8"), (120, 30, 480, 200), 9); titik(c, 30, hx("fff4c8 ffffff"), (20, 50, 460, 190), 4, .2); c.sinar(96, 84, 330, (255, 230, 170), .22); return c


# ================================================================ peristiwa
def cg_p_lamaran():
    c = langit(hx("080c28 101a48 1c2c68 304088 5058a0"), 120); bintang(c, 190, 100, 7); bulan(c, 380, 40, 18); gunung(c, [(60, 84, 26), (160, 92, 24), (430, 90, 30)], 6, hx("16245c 1e306c 2c407c 3c508c"), 122, (76, 88, 150), 40)
    air(c, 120, hx("34488c 24387c 182a64 0e1c48 081030"), pantul=.45); jalur_cahaya(c, 380, 121, 220, (210, 220, 250), 6, 30, 4, .7, .6); f = F()
    for x, h in ((16, 70), (30, 92), (44, 60), (452, 80), (466, 100), (440, 56)): f.gores([(x, 270), (x + 3, 240 - h * .5), (x + 8, 230 - h)], "forest", 2, 2, 1); f.isi([(x + 5, 232 - h), (x + 9, 218 - h), (x + 11, 230 - h), (x + 8, 240 - h)], "bark", 2.6, 2, 1.4)
    tempel(c, f, (.5, .5, .8)); c.sinar(238, 110, 120, (170, 255, 210), .55)
    # dua tangan: jubah putih pemain di kiri, lengan gelap netral di kanan
    t = F(cahaya=(.2, -.9))
    for sg, rp in ((-1, "white"), (1, "seragam")):
        lengan(t, [(240 + sg * 250, 236), (240 + sg * 150, 204), (240 + sg * 74, 178)], rp, 70, 62, 54, v=3); t.pita([(240 + sg * 84, 150), (240 + sg * 66, 178), (240 + sg * 74, 206)], "gold" if sg < 0 else "purple", 3.4, 6, kuat=1.2)
        m = t.isi([(240 + sg * 78, 164), (240 + sg * 52, 156), (240 + sg * 20, 160), (240 + sg * 4, 168), (240 + sg * 8, 178), (240 + sg * 34, 190), (240 + sg * 62, 196), (240 + sg * 78, 190)], "kulit", 3.6, 8, 1.8)
        for i in range(3): t.gores([(240 + sg * (12 + i * 3), 171 + i * 5), (240 + sg * (30 + i * 3), 168 + i * 6), (240 + sg * (46 + i * 2), 170 + i * 7)], "kulit", 1.6, 1.4, dalam=m)
        t.pita([(240 + sg * 62, 162), (240 + sg * 44, 148), (240 + sg * 26, 148)], "kulit", 3.8, 14, 12, 9, 1.4)
    tempel(c, t, (.86, .84, 1), (0, 0, 0), (200, 255, 224), (0, -1), 2); c.sinar(240, 128, 80, (190, 255, 220), .6); f = F(cahaya=(-.5, -.8))
    for x, y in ((222, 126), (256, 122)): q = np.hypot(f.X - x, (f.Y - y)); m = f.isi((q < 23) & (q > 14), "giok", 3.8, 3, 2.4); f.put(m & (np.abs(q - 18) < 1) & (f.X < x - 4) & (f.Y < y), "giok", 5); f.put(m & (np.abs(np.arctan2(f.Y - y, f.X - x) - 1.6) < .24), "gold", 4)
    m = (np.hypot(f.X - 222, f.Y - 126) < 23) & (np.hypot(f.X - 222, f.Y - 126) > 14) & (f.Y > 126) & (f.X > 230); f.put(m & ~(np.abs(np.hypot(f.X - 222, f.Y - 126) - 23) < .8), "giok", 3); f.gores([(239, 146), (232, 162), (238, 174)], "merah", 3, 2); f.gores([(241, 146), (250, 160), (246, 174)], "merah", 4, 2); tempel(c, f)
    for x, y in ((210, 112), (270, 106), (240, 96)): c.sinar(x, y, 9, (255, 255, 255), .8); c.px[y - 4:y + 5, x] = c.px[y, x - 4:x + 5] = (255, 255, 255)
    r = R(8)
    for _ in range(46): x, y = r.integers(10, 470), r.integers(60, 230); c.sinar(x, y, 6, (200, 255, 120), .6); c.px[y, x] = (244, 255, 190)
    return c


def cg_p_anak():
    c = langit(hx("1c1440 34246c 5c3c90 9460a8 d08cb8 f8c4c8"), 200); bintang(c, 160, 120, 5); c.sinar(240, 116, 250, (255, 210, 230), .7); air(c, 156, hx("c888b8 8c60a8 5c4490 3c3078 28205c"), pantul=.5); jalur_cahaya(c, 240, 160, 262, (255, 226, 240), 40, 90, 4, .8, .6)
    f = F(cahaya=(-.3, -.9))
    for x, y, rx in ((90, 190, 44), (390, 196, 50), (150, 226, 40), (340, 232, 38), (40, 236, 36), (446, 240, 36)): e = ((f.X - x) / rx) ** 2 + ((f.Y - y) / (rx * .26)) ** 2 < 1; f.isi(e & ~((np.abs(f.X - x) < (y - f.Y) * .4)), "giok", 2.8, 4, 1.8); [f.gores([(x, y), (x + np.cos(a) * rx * .8, y + np.sin(a) * rx * .2)], "giok", 4, 1) for a in np.arange(.3, 6.2, .7)]
    tempel(c, f, (.7, .66, .9)); t = F(cahaya=(0, -1)); P = lambda a, w, h, v, y0=186, rp="mawar": (lambda u, n: t.isi([(240 + u[0] * 8, y0 + u[1] * 4, 1), *[(240 + u[0] * h * q + n[0] * w * z, y0 + u[1] * h * q + n[1] * w * z) for q, z in ((.35, -.8), (.72, -.9))], (240 + u[0] * h, y0 + u[1] * h, 1), *[(240 + u[0] * h * q + n[0] * w * z, y0 + u[1] * h * q + n[1] * w * z) for q, z in ((.72, .9), (.35, .8))]], rp, v, 7, 2.4))((np.cos(a), np.sin(a)), (-np.sin(a), np.cos(a)))
    for a in (-.95, -1.25, -1.57, -1.9, -2.2): P(a, 26, 138, 3.0)
    for a in (-.42, -2.72, -.75, -2.4): P(a, 26, 128, 3.5)
    # bayi terbungkus kain, tidur
    t.isi([(188, 158), (206, 134), (252, 128), (290, 142), (300, 164), (280, 182), (212, 184)], "gandum", 3.8, 8, 2); [t.gores(q, "gandum", 2, 2, 1) for q in ([(236, 134), (256, 158), (244, 182)], [(262, 134), (280, 160), (268, 180)])]
    t.isi([(188, 140), (198, 118), (222, 112), (240, 124), (244, 146), (228, 162), (202, 160)], "gandum", 4, 6, 2); m = t.isi(np.hypot((t.X - 218) / 18, (t.Y - 138) / 17) < 1, "kulit", 3.8, 6, 1.4); t.isi([(206, 126), (216, 118), (230, 124), (222, 127), (218, 133, 1), (213, 127)], "rambut", 2.8, 2, 1.6)
    for a in (210, 226): t.gores([(a - 4, 140), (a, 142), (a + 4, 140)], "rambut", 0, 1.4)
    for a in (205, 231): t.isi(((t.X - a) / 4) ** 2 + ((t.Y - 146) / 2.6) ** 2 < 1, "mawar", 4, 2, .6, garis=False, dalam=m)
    t.gores([(216, 149), (218, 150), (220, 149)], "merah", 2, 1.2); t.gores([(218, 144), (219, 144)], "kulit", 2, 1); t.isi([(246, 140), (252, 134), (259, 138), (257, 146), (249, 147)], "kulit", 4, 2, 1.4)
    for a, h in ((-.12, 124), (-3.02, 124), (.12, 104), (3.02, 104)): P(a, 24, h, 3.8)
    for a in (.5, 1.1, 1.57, 2.04, 2.64): P(a, 22, 46, 4.0, 176)
    tempel(c, t, (1, .94, 1), (0, 0, 0), (255, 240, 236), (0, -1), 1); c.sinar(240, 120, 120, (255, 240, 220), .3); titik(c, 90, hx("fff0c0 ffd0ec ffffff"), (90, 20, 390, 190), 4, .25); kelopak(c, 24, hx("ffe8e4 ffacb4"), (0, 20, 480, 200), 7); return c


def cg_p_petir():
    c = langit(hx("0a0818 181034 2c1c58 4c2c80 7848a0 b878b0"), 220); q = np.hypot((c.X - 240) / 1.0, (c.Y - 34) * 2.6); a = np.arctan2((c.Y - 34) * 2.6, c.X - 240)
    s = np.sin(a * 3 + np.log(q + 6) * 5.2 + (noise(W, H, 8, 5) - .5) * 2.4); n = noise(W, H, 10, 6, 5); m = q < 330; v = 2.0 + s * 1.3 + (n - .5) * 2 - np.clip(1 - q / 60, 0, 1) * -2; c.px[m] = dith(v, hx("0c0a20 1c1438 342458 584088 8c6cb4 d8b8e8"), .8)[m]; k = np.clip((q - 250) / 80, 0, 1); g = langit(hx("0a0818 181034 2c1c58 4c2c80 7848a0 b878b0"), 220); z = (bayer() < k) & m; c.px[z] = g.px[z]
    c.sinar(240, 34, 120, (255, 236, 170), .9, 50); gunung(c, [(40, 170, 30), (110, 184, 26), (380, 180, 30), (450, 164, 30)], 4, hx("140e30 1e1640 2c2050 3c2c64"), 226, (90, 56, 120), 40); awan(c, 214, 5, hx("1c1440 30245c 503c84 7c5ca8 b48cc8"), 50, (12, 26), 6)
    f = F(cahaya=(0, -1)); m = f.isi([(130, 280, 1), (150, 236), (186, 212), (204, 202, 1), (276, 202, 1), (298, 214), (328, 238), (350, 280, 1)], "stone", 2.4, 8, 2.2); f.put(m & (noise(W, H, 3, 6, 5) > .72) & ~tepi_dalam(m), "stone", 1); tempel(c, f, (.66, .56, .86), (0, 0, 0), (255, 236, 190), (0, -1), 2)
    c.sinar(240, 130, 110, (255, 226, 150), .6); petir(c, ((240, 36), (228, 66), (246, 96)), 6, pendar=(230, 190, 255), seed=5, cabang=7); petir(c, ((214, 40), (150, 80), (96, 170)), 2.4, seed=8, cabang=4); petir(c, ((270, 40), (340, 90), (400, 176)), 2.4, (255, 236, 170), (255, 180, 80), 9, 4)
    f = F(cahaya=(0, -1)); sosok(f, 240, 210, 1.08, tiup=16, tangan_ke=[[(-12, -78), (-24, -70), (-34, -84)], [(12, -78), (24, -70), (34, -84)]]); tempel(c, f, (.74, .66, .92), (0, 0, 0), (255, 246, 210), (0, -1), 2)
    for rr in (52, 64): e = np.hypot((c.X - 240) / rr, (c.Y - 150) / (rr * 1.15)); c.px[(np.abs(e - 1) < .014) & (bayer() > .3) & (c.Y < 212)] = (255, 240, 190)
    r = R(4)
    for _ in range(26): x, y, w = 240 + r.normal(0, 80), r.uniform(110, 215), r.uniform(2, 5); f = F(cahaya=(0, -1)); f.isi([(x - w, y, 1), (x, y - w, 1), (x + w, y - 1, 1), (x + 1, y + w, 1)], "stone", 3, 2, 1.6, halus=False); tempel(c, f, (.8, .7, .9))
    hujan(c, 200, (200, 190, 240), 4, (8, 18), .3, .4); return c


def cg_p_menang():
    c = langit(hx("5470a8 8c98c0 d0b0b4 f8c890 ffe4a8 fff6d4"), 150); c.sinar(300, 130, 280, (255, 236, 170), .9); c.px[np.hypot(c.X - 300, c.Y - 128) < 24] = (255, 252, 230); awan(c, 60, 5, hx("a88cac d8a8a8 f8ccb0 ffe8cc"), 18, (8, 18), 12, .5); gunung(c, [(60, 104, 30), (160, 110, 24), (420, 100, 34)], 4, hx("80809c 9c94a4 c0aca4 e0c8a8"), 150, (252, 220, 160), 40)
    tanah(c, 148, "4c3c44 6c5450 947458 bc9864 e0c07c", 3, 10); f = F(cahaya=(.4, -.8)); f.isi([(100, 280, 1), (160, 214), (214, 184), (262, 182), (320, 212), (386, 280, 1)], "dirt", 3, 10, 2); tempel(c, f, (1, .92, .86), (0, 0, 0), (255, 240, 180), (1, -1), 2)
    r = R(5); f = F(cahaya=(.5, -.8))
    for x, y in ((40, 176), (92, 188), (420, 180), (456, 194), (384, 172)): pedang(f, x, y, 20, r.uniform(-.4, .4), lebar=2)
    panji(f, 66, 170, 30, "dedalu", 1, 20, None, True); panji(f, 402, 166, 26, "cloth_r", -1, 18, None, True); tempel(c, f, (.82, .74, .76))
    # panji putih sekte di puncak
    f = F(cahaya=(.5, -.8)); f.rect(246, 20, 4, 168, "wood", 3); f.isi(np.hypot(f.X - 248, f.Y - 18) < 5, "gold", 4, 2, 2); m = f.isi([(250, 26, 1), (290, 34), (330, 24), (366, 30, 1), (352, 54, 1), (366, 80, 1), (328, 76), (288, 86), (250, 78, 1)], "white", 4, 8, 2.4); f.put(np.abs(np.hypot((f.X - 300), (f.Y - 54)) - 15) < 1.4, "blue", 3); [f.gores([(286 + i * 9, 58 - (i == 1) * 4), (290 + i * 9, 52 - (i == 1) * 6), (295 + i * 9, 58 - (i == 1) * 4)], "blue", 3, 2) for i in range(3)]; tempel(c, f, (1, .96, .92), (0, 0, 0), (255, 246, 200), (1, 0), 1)
    for x, y, s, rp, rb, g, sk in ((44, 226, .94, "seragam", "rambut", "gelung", 1), (98, 220, .9, "matahari", "rambut", "kuda", 0), (146, 226, .94, "scale_g", "r_coklat", "kuda", 1), (330, 224, 1.12, "rami", "rambut", "pendek", 1), (386, 222, .92, "r_pudar", "r_pudar", "lepas", 0), (438, 228, .96, "seragam", "rambut_c", "sanggul", 1)): f = F(cahaya=(.5, -.8)); sosok(f, x, y, s, rp, "white", "gold", rb, g, tiup=5, tangan_ke=SORAK if sk else None); f.gores([(x + 22 * s, y - 112 * s), (x + 26 * s, y - 150 * s)], "metal", 5, 2) if sk else None; tempel(c, f, (.8, .72, .78), (0, 0, 0), (255, 236, 170), (1, -1), 1)
    pemain(c, 218, 112, .94, (.84, .78, .84), (255, 240, 180), (1, -1), -14, True); titik(c, 50, hx("fff0b0 ffffff"), (20, 40, 460, 210), 4, .2); return c


def cg_p_kalah():
    c = langit(hx("0a0814 1c1020 3c1824 702820 b04420 e87830"), 176); c.sinar(300, 160, 250, (255, 120, 40), .7, 120); gumpal(c, 30, 36, 3, (30, 18, 26), .3, .8, sy=6); gumpal(c, 80, 26, 6, (56, 26, 28), .45, .7, sy=5)
    for nm, x, y in (("b_s_asrama_2", 160, 184), ("b_s_aula_2", 296, 188), ("b_s_gudang_2", 424, 190)): gedung(c, nm, x, y, (.42, .24, .28))
    r = R(4)
    for x, y, s in ((130, 100, 3.4), (170, 90, 4.4), (196, 120, 3), (260, 84, 4), (300, 66, 5.4), (340, 88, 4.4), (320, 130, 3), (404, 112, 4), (436, 104, 5), (380, 170, 3), (240, 170, 2.6), (120, 172, 3)):
        for i in range(4): api_obor(c, x + r.normal(0, s * 2.2), y + r.normal(0, 4), s * r.uniform(.6, 1.1), .16)
    for x, y0 in ((170, 84), (300, 56), (436, 92)): n = noise(W, H, 5, int(x), 8); c.tutup(np.clip(1 - np.abs(c.X - x - (y0 - c.Y) * .35) / (10 + (y0 - c.Y) * .3), 0, 1) * (c.Y < y0) * (.4 + n * .5), (34, 22, 30), 6)
    tanah(c, 186, "140c18 281820 482428 743830 a85838", 3); f = F(cahaya=(.5, -.7)); [f.isi([(x - w, y, 1), (x - w * .3, y - h, 1), (x + w * .5, y - h * .7, 1), (x + w, y, 1)], "stone", 2.6, 3, 2, halus=False) for x, y, w, h in ((60, 214, 22, 14), (240, 210, 16, 9), (410, 216, 26, 13), (460, 206, 16, 10))]
    f.rect(100, 128, 4, 82, "wood", 2); f.gores([(100, 130), (106, 122)], "wood", 3, 3); f.pita([(104, 196), (74, 214), (40, 216)], "wood", 2.4, 4); f.isi([(80, 208), (62, 204), (36, 214), (30, 228), (54, 224), (70, 232), (84, 220)], "white", 3, 4, 2.2); tempel(c, f, (.6, .42, .46), (0, 0, 0), (255, 170, 90), (1, -1), 1)
    for x, y, s, rp, rb, g in ((356, 220, .78, "seragam", "rambut", "gelung"), (452, 226, .84, "scale_g", "r_coklat", "kuda")): f = F(cahaya=(.5, -.7)); sosok(f, x, y, s, rp, "white", "gold", rb, g, duduk=x == 356); tempel(c, f, (.44, .34, .44), (0, 0, 0), (255, 170, 90), (-1 if x > 400 else 0, -1), 1)
    pemain(c, 216, 106, 1.05, (.36, .28, .42), (255, 160, 80), (1, -1), -12); titik(c, 120, hx("ffa040 ff6020 ffe090"), (60, 10, 480, 220), 4, .25); return c


def cg_p_topeng():
    c = langit(hx("3c5c94 6c88b4 a8b8c8 e4d8bc fcecc0"), 120)
    for nm, x, y in (("b_s_kedai_3", 60, 148), ("b_lentera_toko", 134, 146), ("b_s_inap_2", 346, 150), ("b_s_pasar_2", 432, 152)): gedung(c, nm, x, y, (.8, .74, .72), (6, 4, 0))
    lantai(c, 146, "4c3c3c 74584c a08060 ccaa78 f0d49c", x0=240); d = np.hypot((c.X - 240) / 1.0, (c.Y - 130) / .9); a = np.arctan2(c.Y - 130, c.X - 240)
    c.tutup(np.clip((d - 90) / 160, 0, 1) * .5, (44, 32, 60), 6); c.layar((np.sin(a * 13 + 1) > .3) * np.clip(1 - d / 250, 0, 1) * .55, (255, 220, 110), 6); c.sinar(240, 130, 190, (255, 220, 110), .9)
    for rr in (96, 128, 164): e = np.hypot((c.X - 240) / rr, (c.Y - 196) / (rr * .22)); c.px[(np.abs(e - 1) < .02) & (c.Y > 150)] = (255, 246, 190)
    r = R(6)
    for x, y, s, rp, g, t_ in ((62, 196, .72, "cloth_r", "gelung", -22), (104, 178, .6, "teal", "pendek", -16), (376, 178, .6, "purple", "sanggul", 16), (420, 198, .74, "bata2", "gelung", 22), (24, 180, .6, "dedalu", "pendek", -14), (458, 182, .6, "gandum", "sanggul", 14)):      # terpental kaget
        sg = -1 if x < 240 else 1; f = F(cahaya=(-sg * .7, -.6)); sosok(f, x, y, s, rp, "gold", "gold", gaya=g, muka="biasa", tiup=t_, tangan_ke=[[(-12, -78), (-28, -86), (-38, -72)], [(12, -78), (28, -86), (38, -72)]]); f.isi(((f.X - x) / (2.6 * s)) ** 2 + ((f.Y - y + 86.6 * s) / (3.4 * s)) ** 2 < 1, "merah", 1, 1, .6); tempel(c, f, (.9, .8, .82), (0, 0, 0), (255, 236, 150), (-sg, 0), 1)
    f = F()
    for i in range(22): x, y = 240 + r.normal(0, 110), r.uniform(40, 200); w = r.uniform(2, 5); f.isi([(x - w, y, 1), (x, y - w * .6, 1), (x + w, y + 1, 1), (x, y + w * .7, 1)], ("wood", "stone", "cloth_r")[i % 3], 3.4, 2, 1.4, halus=False)
    tempel(c, f); f = F(); [f.pita([(240 + sg * 20, 200), (240 + sg * (56 + i * 12), 150 - i * 14), (240 + sg * (30 + i * 26), 92 - i * 26), (240 + sg * (60 + i * 26), 40 - i * 14)], "gold", 5, 7 - i * 2, 4, 1, .8) for sg in (-1, 1) for i in range(3)]; q = f.a.copy(); c.layar(np.clip(1 - ndi.distance_transform_edt(~q) / 8, 0, 1) * .6, (255, 200, 80), 6); c.px[q & (bayer() > .25)] = (255, 240, 170)
    pemain(c, 240, 98, 1.08, (.92, .86, .84), (255, 246, 190), (-1, -1), 18)
    f = F(cahaya=(-.5, -.8))                               # topeng kayu terbelah dua
    f.isi([(306, 84), (320, 78), (322, 90, 1), (316, 100, 1), (324, 110, 1), (316, 124), (304, 112)], "bone", 4, 4, 1.8); f.isi([(338, 88, 1), (352, 96), (352, 116), (338, 130), (334, 118, 1), (342, 108, 1), (334, 98, 1)], "bone", 3.6, 4, 1.8); f.gores([(308, 100), (314, 101)], "black", 0, 2.4); f.gores([(344, 106), (349, 107)], "black", 0, 2.4); f.gores([(312, 114), (316, 115)], "merah", 3, 1.6); tempel(c, f); titik(c, 90, hx("fff0b0 ffd060 ffffff"), (90, 10, 390, 210), 4, .3); return c


def cg_p_pesta():
    c = langit(hx("080a24 101644 20266c 40388c 7c5098"), 170); bintang(c, 170, 110, 6)
    for x, y, r_, col in ((96, 44, 34, "ff7060 ffc0a0"), (214, 30, 26, "ffd060 fff4c0"), (300, 56, 24, "70e0ff d8ffff"), (396, 40, 38, "ff90d0 ffe0f4"), (160, 78, 16, "a0ff90 e8ffd8")):
        a, b = hx(col); c.sinar(x, y, r_ * 1.6, a, .4)
        for i in range(22):
            q = i * 6.2832 / 22
            for l in np.linspace(.3, 1, 11):
                u, v = int(x + np.cos(q) * r_ * l), int(y + np.sin(q) * r_ * l + l * l * 5)
                if 0 <= v < H - 1 and 0 <= u < W - 1: c.px[v, u] = b if l > .8 else a
    for nm, x, y in (("b_s_dapur_3", 52, 160), ("b_s_aula_3", 240, 162), ("b_s_teh_2", 428, 170)): gedung(c, nm, x, y, (.82, .66, .8), (8, 2, 0))
    lantai(c, 154, "2c1c34 4c2c40 7c4c48 b07c58 dcac70", x0=240); [lentera_untai(c, *q, .75, 18) for q in ((-4, 78, 160, 86, 7), (160, 86, 322, 86, 7), (322, 86, 484, 76, 7))]
    for x, y, s, rp, rb, g, mk, tg in ((172, 178, .62, "scale_g", "r_coklat", "kuda", "tawa", SORAK), (214, 172, .58, "seragam", "rambut", "gelung", "tawa", SORAK), (270, 172, .58, "peach", "rambut", "sanggul", "tawa", SORAK), (310, 178, .62, "matahari", "rambut", "kuda", "tawa", None)): kecil(c, x, y, s, (.98, .84, .86), (255, 210, 130), (0, -1), rp=rp, rambut=rb, gaya=g, muka=mk, tangan_ke=tg, tiup=6)
    c.sinar(240, 170, 130, (255, 190, 90), .4, 50)
    for x0, x1, orang in ((-10, 150, ((26, "rami", "rambut", "pendek"), (72, "teal", "rambut_c", "gelung"), (118, "purple", "rambut", "sanggul"))), (330, 490, ((362, "rami", "r_abu", "gelung"), (408, "blue", "rambut", "gelung"), (452, "gandum", "rambut_c", "sanggul")))):
        for x, rp, rb, g in orang: f = F(cahaya=(0, -1)); sosok(f, x, 234, .92, rp, "white", "gold", rb, g, muka="tawa"); f.a &= f.Y < 192; tempel(c, f, (.98, .84, .84), (0, 0, 0), (255, 214, 140), (0, -1), 1)
        f = F(cahaya=(0, -1)); meja(f, x0, x1, 184, 12, 60); [f.isi([(x - 9, 182, 1), (x + 9, 182, 1), (x + 6, 191), (x - 6, 191)], ("bone", "tembaga")[i % 2], 3.8, 3, 2) for i, x in enumerate(range(x0 + 24, x1 - 8, 24))]; [f.isi([(x - 6, 183), (x, 177), (x + 6, 183)], ("white", "fur_fox", "daun")[i % 3], 4, 2, 1) for i, x in enumerate(range(x0 + 24, x1 - 8, 24))]; tempel(c, f, (.98, .82, .78))
    pemain(c, 240, 160, .86, (.6, .5, .72), (255, 210, 130), (0, -1), 3); titik(c, 60, hx("ffd070 ff9050 ffffff"), (10, 40, 470, 200), 4, .2); return c


def cg_p_tamu():
    c = langit(hx("70a8d4 98c4dc c8dcd8 f4e8c4 fff4d4"), 130); c.sinar(90, 90, 230, (255, 246, 206), .7); awan(c, 44, 5, hx("b8d0e4 d8e8f0 f4f8fa ffffff"), 14, (8, 16), 8); gunung(c, [(60, 76, 30), (140, 92, 24), (430, 70, 34)], 4, hx("7898b0 90acb8 acc4c0 c8d8c8"), 132, (240, 236, 210), 40); puncak_awan(c, 134, 5)
    f = F(cahaya=(-.6, -.7)); m = f.isi([(-6, 200, 1), (60, 176), (150, 154), (260, 142), (486, 136, 1), (486, 280, 1), (-6, 280, 1)], "grass", 3, 10, 1.8); f.put(m & (noise(W, H, 5, 6) > .7) & ~tepi_dalam(m), "forest", 3); tempel(c, f); gedung(c, "b_s_gerbang_3", 340, 158, (1, .98, .92), (4, 4, 0)); pohon2(c, [("pine", 0, 250, 150), ("peach", 0, 440, 160), ("pine", 1, 466, 172)], (.98, .96, .9), (4, 4, 0))
    # jalan setapak berkelok dari kaki gunung ke gerbang, penuh calon murid
    P = kurva([(340, 158), (300, 172), (214, 170), (120, 180), (60, 196), (110, 216), (220, 222), (330, 236), (400, 280)], False, 40); f = F(cahaya=(-.5, -.8)); m = np.zeros((H, W), bool)
    for i, (x, y) in enumerate(P[::3]): w = 12 + i / (len(P) / 3) * 34; m |= ((f.X - x) / w) ** 2 + ((f.Y - y) / (w * .3)) ** 2 < 1
    f.isi(m, "path", 3.6, 4, 1.2); f.put(m & (noise(W, H, 4, 9) > .84) & ~tepi_dalam(m), "path", 2); tempel(c, f); r = R(3); cs = ("teal", "bata2", "purple", "dedalu", "gandum", "blue", "rami", "cloth_r", "peach", "scale_g")
    for i in range(12, len(P) - 70, 9): x, y = P[i] + r.normal(0, (2.4, .8)); s = .2 + (y - 158) / 78 * .5; kecil(c, x, y + 2, s, tepi=(255, 252, 226), arah=(-1, -1), rp=cs[int(r.integers(10))], gaya=("gelung", "pendek", "sanggul", "kuda")[int(r.integers(4))], rambut=("rambut", "r_coklat", "rambut_c")[int(r.integers(3))])
    # Old Gu di meja pendaftaran dekat gerbang
    kecil(c, 396, 180, .74, tepi=(255, 252, 226), arah=(-1, -1), rp="rami", rambut="r_abu", gaya="gelung", muka="biasa"); f = F(cahaya=(-.6, -.7)); meja(f, 368, 424, 158, 7, 16); f.isi([(384, 155, 1), (404, 155, 1), (408, 162, 1), (380, 162, 1)], "bone", 4.4, 2, .8, halus=False); f.gores([(386, 158), (402, 158)], "black", 1, 1); tempel(c, f)
    kelopak(c, 40, hx("fff0f0 f4a8b8"), (40, 20, 480, 200), 9); return c


def _semua(): return {k: v for k, v in globals().items() if k.startswith(("cg_b", "cg_p_")) or k == "benua_dunia"}


if __name__ == "__main__":
    ke = next((Path(a[5:]) for a in sys.argv if a.startswith("--ke=")), ART)
    for n in [a for a in sys.argv[1:] if not a.startswith("--")] or _semua():
        c = _semua()[n]()
        assert c.px.shape == ((672, 864, 3) if n == "benua_dunia" else (H, W, 3)) and c.a.all(), n + ": kanvas bolong"
        c.simpan(ke / (n + ".png"), 256)
        print(n)
