"""Bangunan sekte (b_s_*): satu model per bangunan, tiga rupa (tingkat 1..3, 4..6, 7 ke atas), digambar miring dan tampak depan oleh make_iso.py.
python tools/make_iso.py b_s_            -> tulis gambar + iso.gd
python tools/benua_sekte.py lembar.png [awalan ...]  -> lembar contoh
Ruang: x timur, y selatan (0 = tepi depan tapak), z atas. Tapak: x -X..X, y -Y..0."""
import numpy as np
from make_iso import Iso, R, TEDUH, acak, balok, dinding, hx, papan, plakat, polos, ubin

R["marmer"] = hx("5f6480 8a92ad b2bac9 d0d6da e8e9e1 fdfcf4")
R["giok"] = hx("0f2f2c 1a5044 2b7a5c 4ba578 84cf98 c8f0c4")
R["emas"] = hx("4a2418 8a4a1c bf7c24 e2a838 f6d060 fff2b0")
R["arang"] = hx("14141f 23242f 383a47 555866 7c8090 aab0ba")
R["merah"] = hx("35101c 641826 96283a c2443f e07254 f6ab7c")
R["awan"] = hx("8fa4cf b4c6e4 d2e0f2 e9f2fa f8fcff ffffff")
R["padi"] = hx("4a4a1c 7a7a28 a8a238 d2c04c f0de72 fff6b0")
R["lumpur"] = hx("2c2028 47333a 644a44 80634f 9c7f60 bba27a")
R["perunggu"] = hx("22261f 3d4430 66683c 97894a c9b066 f0e09a")
R["teh"] = hx("132e24 1f4a30 32693a 4f8a42 7cad50 b4d272")
ACAK = np.random.default_rng(21)
TAU = np.pi * 2


class Seni(Iso):
    busur = np.pi + .15      # tampak depan butuh setengah tabung sebelah barat juga

    def __init__(s, w, d, t, ky=.6):
        super().__init__()
        s.X, s.Y, s.t, s.ky, s.l3, s.paruh = w * 8, d * 16, t, ky, [], []
        s.tiang = ["wood", "redwood", "redwood"][t - 1]; s.batu = ["path", "path", "marmer"][t - 1]
        s.ujung = [None, "gold", "gold"][t - 1]; s.naik = [2, 5, 8][t - 1]; s.zd = [5, 7, 10][t - 1]

    def cahaya(s, x, y, z, r=44): s.l3.append((x, y, z, r))

    def lentera(s, x, y, z, ramp="cloth_r"):
        super().lentera(x, y, z, ramp); s.cahaya(x, y, z)

    def _lampu(s):
        """Paling banyak enam lampu yang tersebar: cahaya layar terbatas."""
        o = []
        for q in sorted(s.l3, key=lambda q: -q[3]):
            if len(o) < 6 and all(np.hypot(q[0] - p[0], q[1] - p[1]) + abs(q[2] - p[2]) > 26 for p in o): o.append(q)
        s.lampu = [(x - y, (x + y) / 2 - z, r) for x, y, z, r in o]; s.lampu_depan = [(x, y * s.ky - z, r) for x, y, z, r in o]

    def gambar(s, nama, bayang=True):
        s._lampu(); return super().gambar(nama, bayang)

    def depan(s, nama, lebar, ky=.6, bayang=True):
        for i, y, x in s.paruh: q = s.p[i]; s.p[i] = q[(q[:, 1] > y) & (abs(q[:, 0] - x + .2) > .01)]      # lereng utara atap dan lisplang timur tidak mengintip
        for i in s.sisi: s.p[i] = s.p[i][:0]
        return super().depan(nama, lebar, ky, bayang)

    # ---------- kerangka ----------
    def undak(s, x0, x1, y0, z, r=None):
        """Tangga dari y0 turun ke selatan, tiap undak 2 px dalam."""
        n = max(1, round(z / 2.5))
        for k in range(n):
            h = z * (n - k - .4) / n
            s.kotak(x0, x1, y0 + k * 2, y0 + k * 2 + 2, 0, max(h, 1), lambda a, b, w, h: (R[r or s.batu][np.where(b >= h - 1, 5, 2)], None), polos(r or s.batu, 4))
        for x in (x0 - 3, x1): s.kotak(x, x + 3, y0, y0 + n * 2, 0, z * .55, polos(r or s.batu, 3), polos(r or s.batu, 5))

    def alas(s, z=None, r=None, tg=14, m=1, tepi=9, y0=None):
        z = s.zd if z is None else z; r = r or s.batu; y = -max(tepi, round(z / 2.5) * 2 + 1)
        s.kotak(-s.X + m, s.X - m, (-s.Y if y0 is None else y0) + 1, y, 0, z, balok(r, 11, 4), ubin(r))
        if s.t == 3: s.kotak(-s.X + m - .6, s.X - m + .6, y - 1, y + .6, z - 1, z, polos("gold", 3)); s.timur(s.X - m + .6, -s.Y + 1, y, z - 1, z, polos("gold", 3))
        if tg: s.undak(-tg / 2, tg / 2, y, z, r)
        return z, y

    def ruang(s, x0, x1, y0, y1, z, h, pola, sisi="ww", terang=True, **k):
        k.setdefault("tiang", s.tiang); k.setdefault("bawah", k["tiang"])
        s.selatan(x0, x1, y1, z, z + h, dinding(pola, **k)); s.timur(x1, y0, y1, z, z + h, dinding(sisi, **k))
        lb = (x1 - x0) / len(pola)
        for i, c in enumerate(pola):
            if terang and c in "wmr": s.cahaya(x0 + lb * (i + .5), y1 + 5, z + h * .4, 50)

    def genteng(s, x0, x1, y0, y1, z, h, ramp, hip=None, **k):
        k.setdefault("naik", s.naik); k.setdefault("ujung", s.ujung)
        hip = min((y1 - y0) / 2, (x1 - x0) * .42) if hip is None else hip
        i = len(s.p); s.atap(x0, x1, y0, y1, z, h, hip, ramp, **k); s.paruh += [(j, (y0 + y1) / 2 - 2, x1) for j in range(i, len(s.p))]
        if s.t == 3:      # bibir dan bubungan bersepuh emas
            n = k["naik"]
            for a0, a1, f in ((x0, x1, 0), (y0, y1, 1)):
                a, b = np.meshgrid(np.arange(a0, a1, .4), np.arange(0, 1.4, .4)); da = np.minimum(a - a0, a1 - a)
                z1 = z + n * np.clip(1 - da / 24, 0, 1) ** 2 + b + .3
                c = R["gold"][np.where(np.floor(a) % 5 == 0, 2, 4)]
                if f: s.sisi.add(len(s.p)); s.add(x1 + .2, a, z1, c * TEDUH)
                else: s.add(a, y1 + .2, z1, c)
            if x1 - x0 - 2 * hip > 3: s.kotak(x0 + hip, x1 - hip, (y0 + y1) / 2 - 1.8, (y0 + y1) / 2 + 1.8, z + h + 1.6, z + h + 3.6, lambda a, b, w, t: (R["gold"][np.where(a % 6 < 2, 5, 3)], None), polos("gold", 5))

    def pelana(s, x0, x1, y0, y1, z, h, ramp, gaya="genteng", kulit="plaster", luber=4, hias="wood"):
        """Atap pelana: bubungan timur-barat, tembok segitiga di sisi timur."""
        my, hy = (y0 + y1) / 2, (y1 - y0) / 2
        X, Y = np.meshgrid(np.arange(x0, x1, .25), np.arange(y0, y1, .25)); dy = np.minimum(Y - y0, y1 - Y); t = dy / hy
        q, d = np.floor(X - x0).astype(int), np.floor(dy).astype(int)
        k = np.where(Y > my, 3, 2)
        if gaya == "genteng": k = k + np.where(q % 4 == 0, -1, 0) + np.where(q % 4 == 2, 1, 0) - (d % 5 == 4) + (acak(q // 4 + 3, d // 5) > .9)
        elif gaya == "papan": k = k - (d % 5 == 4) + (acak(q // 9, d // 5) > .6) - ((q + d // 5 * 4) % 9 == 0)
        else: k = k + (acak(q, d // 4) > .7) - (acak(q + 7, d // 3) > .75) - (d % 7 == 6)
        k = np.where((q < 2) | (q >= x1 - x0 - 2), 5, k)
        s.add(X, Y, z + h * (.7 * t + .3 * t * t), R[ramp][np.clip(k, 0, 5)])
        a, b = np.meshgrid(np.arange(x0, x1, .4), np.arange(-3, 0, .4)); s.add(a, y1 - .1, z + b, R[hias][np.where(np.floor(b) == -1, 1, 3)])
        a, b = np.meshgrid(np.arange(y0, y1, .4), np.arange(0, h + 1, .4)); t = np.minimum(a - y0, y1 - a) / hy; f = h * (.7 * t + .3 * t * t)
        s.sisi.add(len(s.p)); s.add(x1 - luber, a, z + b - 2, R[kulit][np.where(np.floor(a) % 6 == 0, 2, 3)] * TEDUH, b < f + 1)
        s.sisi.add(len(s.p)); s.add(x1, a, z + b - 2.4, R[hias][3] * TEDUH, (b < f + 2) & (b > f - 1.6))
        s.kotak(x0 - .5, x1 + .5, my - 1.4, my + 1.4, z + h - 1, z + h + 2, polos(ramp, 4), polos(ramp, 5))
        if s.ujung:
            for e in (x0, x1): s.bola(e, my, z + h + 3, 2.2, s.ujung, 1.2)

    def kerucut(s, cx, cy, r, z, h, ramp, n=None, naik=2, puncak=True):
        """Atap bundar."""
        a, b = np.meshgrid(np.arange(-r, r, .3), np.arange(-r, r, .3)); q = np.hypot(a, b); t = np.clip(1 - q / r, 0, 1); th = np.arctan2(b, a)
        n = n or max(12, int(r * 1.7)); u = (th / TAU * n) % 1; d = np.floor(q).astype(int)
        k = np.round(2.6 + 1.1 * np.cos(th - 2.2)).astype(int) + np.where(u < .28, -1, 0) + np.where((u > .5) & (u < .8), 1, 0) - (d % 5 == 4)
        k = np.where(q > r - 1.6, 5, k)
        s.add(cx + a, cy + b, z + h * (.5 * t + .5 * t ** 2.2) + naik * np.clip(1 - t * 5, 0, 1), R[ramp][np.clip(k, 0, 5)], q < r)
        th, b = np.meshgrid(np.linspace(-1, np.pi + .2, int(r * 8)), np.arange(-3, 0, .4)); s.add(cx + (r - .5) * np.cos(th), cy + (r - .5) * np.sin(th), z + naik + b, R["wood"][np.where(np.floor(b) == -1, 1, 2)])
        if puncak: s.bola(cx, cy, z + h + 1, 2.6, "gold"); s.tabung(cx, cy, 1.3, z + h + 2, z + h + 8 + 3 * s.t, "gold", .3)

    def susun(s, x, y0, y1, z, tg, ramp, pola, sisi="ww", sx=9, sy=5, ha=13, hp=26, lb=6, langkan=True, **k):
        """Gedung bertingkat; tiap lantai menciut dan beratap sendiri. Balik: tinggi puncak."""
        n = len(tg)
        for i, t in enumerate(tg):
            akhir = i == n - 1; h = hp if akhir else ha
            s.ruang(-x, x, y0, y1, z, t, pola[i], sisi if i == 0 else "w" * max(1, len(sisi) - i), **k)
            if i and langkan: s.pagar(-x - 3, x + 3, y0 - 3, y1 + 3, z + 1, s.tiang, 5)
            s.genteng(-x - lb, x + lb, y0 - lb, y1 + lb, z + t - 2, h, ramp)
            if akhir: return z + t - 2 + h
            z += t - 2 + h * .45; x -= sx; y0 += sy; y1 -= sy

    def pagar(s, x0, x1, y0, y1, z, ramp="wood", t=7, sisi="st"):
        m = lambda a, b, w, h: (R[ramp][np.where(b >= h - 1, 5, 3)], (b >= h - 2) | (a % 7 < 2) | (b == 2))
        if "s" in sisi: s.selatan(x0, x1, y1, z, z + t, m)
        if "u" in sisi: s.selatan(x0, x1, y0, z, z + t, m)
        if "t" in sisi: s.timur(x1, y0, y1, z, z + t, m)
        if "b" in sisi: s.timur(x0, y0, y1, z, z + t, m)

    # ---------- bentuk dasar ----------
    def putar(s, cx, cy, z0, prof, ramp, hias=None, busur=None):
        """Benda bubut: prof = [(z, jari-jari), ...]."""
        pz, pr = np.array(prof, float).T; rm = pr.max()
        t, z = np.meshgrid(np.linspace(-np.pi / 4 - .3, np.pi + .15, max(14, int(rm * 9))), np.arange(pz[0], pz[-1], .35))
        r = np.interp(z, pz, pr); sl = (np.interp(z + .5, pz, pr) - np.interp(z - .5, pz, pr)); nz = -sl / np.hypot(1, sl)
        k = np.clip(np.round(2.5 + 1.8 * np.sqrt(1 - nz * nz) * np.cos(t - 2.0) + 1.5 * nz), 0, 5).astype(int); c = R[ramp][k]
        if hias: c = hias(c, t, z, k)
        s.add(cx + r * np.cos(t), cy + r * np.sin(t), z0 + z, c)
        if pr[-1] > .5: s.cakram(cx, cy, z0 + pz[-1], pr[-1], ramp, 4)

    def cakram(s, cx, cy, z, r, ramp, k=4, r0=0, f=None):
        a, b = np.meshgrid(np.arange(-r, r, .4), np.arange(-r, r, .4)); q = np.hypot(a, b)
        c = R[ramp][k] if f is None else f(a, b, q)
        s.add(cx + a, cy + b, z, c, (q < r) & (q >= r0))

    def garis(s, p, q, ramp, k=3, r=1.0):
        p, q = np.array(p, float), np.array(q, float); n = int(np.abs(q - p).sum() * 3) + 2
        t = np.linspace(0, 1, n)[:, None]; o = p + (q - p) * t
        d = np.arange(-r / 2, r / 2 + .1, .4)
        for a in d:
            for b in d: s.add(o[:, 0] + a, o[:, 1] + .3 * a, o[:, 2] + b, R[ramp][np.clip(k + (b > 0) - (a > .5), 0, 5)])

    def kristal(s, cx, cy, z, r, h, ramp="qi", mx=0.0, my=0.0):
        t, u = np.meshgrid(np.linspace(0, TAU, max(24, int(r * 14))), np.arange(0, h, .35)); f = np.floor(t / TAU * 6 + .3).astype(int) % 6
        q = r * np.where(u < h * .62, .8 + .2 * u / h / .62, (h - u) / (h * .38)) * (1 - .1 * np.abs(np.sin(t * 3 + .9)))
        k = np.array([2, 3, 4, 5, 2, 1])[f] + np.where(u > h * .62, 1, 0); k = np.where((t / TAU * 6 + .3) % 1 < .12, 5, k)
        s.add(cx + q * np.cos(t) + mx * u, cy + q * np.sin(t) + my * u, z + u, R[ramp][np.clip(k, 0, 5)])

    def cincin(s, cx, cy, cz, r, tb, ramp, bidang="xz", hias=None):
        t, u = np.meshgrid(np.linspace(0, TAU, int(r * 24)), np.linspace(-tb / 2, tb / 2, max(4, int(tb * 3)))); q = r + u
        k = np.clip(np.round(3 + 1.6 * np.sin(t + .8)), 1, 5).astype(int)
        if hias: k = hias(t, u, k)
        a, b = q * np.cos(t), q * np.sin(t); c = R[ramp][k]
        for d in (-.6, 0, .6):
            if bidang == "xz": s.add(cx + a, cy + d, cz + b, c)
            elif bidang == "xy": s.add(cx + a, cy + b, cz + d, c)
            else: s.add(cx + a, cy + b * .75 + d, cz + b * .66, c)

    def daun(s, cx, cy, cz, r, ramp, pipih=.85):
        n = int(r * r * 40); u = ACAK.uniform(-1, 1, n); t = ACAK.uniform(0, TAU, n); q = np.sqrt(1 - u * u)
        nx, ny = q * np.cos(t), q * np.sin(t); rr = r * ACAK.uniform(.86, 1.1, n)
        x, y, z = cx + rr * nx, cy + rr * ny, cz + rr * pipih * u
        g = acak(np.floor(x / 1.7) * 7 + np.floor(y / 1.7), np.floor(z / 1.7) + 31)
        s.add(x, y, z, R[ramp][np.clip(np.round(2.35 + 1.7 * (-.35 * nx + .4 * ny + .8 * u) + (g - .5) * 2), 1, 5).astype(int)])

    def pohon(s, x, y, h, r, ramp="forest", z=0, batang="bark"):
        s.garis((x, y, z), (x + 1, y, z + h * .6), batang, 3, 2.6); s.garis((x + 1, y, z + h * .55), (x - r * .5, y, z + h), batang, 2, 1.6); s.garis((x + 1, y, z + h * .55), (x + r * .6, y, z + h), batang, 3, 1.6)
        for a, b, c, q in ((-.55, 0, .05, .62), (.6, .1, 0, .6), (0, .45, -.12, .6), (0, -.2, .5, .72)): s.daun(x + a * r, y + b * r, z + h + c * r, q * r, ramp)

    def cemara(s, x, y, h, r, ramp="pine", z=0):
        s.tabung(x, y, 1.6, z, z + h * .3, "bark")
        for i in range(4): s.daun(x, y, z + h * (.32 + .2 * i), r * (1 - .22 * i), ramp, .8)

    def rumpun(s, x, y, z, h, ramp="padi", n=5):
        for _ in range(n):
            a, b = ACAK.uniform(-1.6, 1.6, 2); u = np.arange(0, h * ACAK.uniform(.75, 1.1), .4)
            s.add(x + a * (.4 + u / h), y + b * (.4 + u / h), z + u, R[ramp][np.clip((2 + 3 * u / h).astype(int), 1, 5)])

    def panji(s, x, y, z, h, ramp="merah", lb=10, tg=16, lambang=True, tiang="wood"):
        s.tabung(x, y, .9, z, z + h, tiang); s.bola(x, y, z + h + .5, 1.5, "gold")
        a, b = np.meshgrid(np.arange(0, lb, .4), np.arange(0, tg, .4)); g = np.sin(a * .7 + b * .12)
        k = np.clip(np.round(3 + g), 1, 5).astype(int); c = R[ramp][k]
        if lambang: c = np.where((np.abs(np.hypot(a - lb / 2, b - tg * .55) - 2.4) < .9)[..., None], R["gold"][4], c)
        s.add(x + 1 + a, y + .5 + g, z + h - 1 - tg + b, c, b > 2.5 * (np.floor(a) % 4 < 2))

    def kain(s, x0, x1, y, z0, z1, ramp, lipat=.9, k=3):
        f = lambda a, b, w, h: (R[ramp][np.clip(np.round(k + 1.1 * np.sin(a * lipat)) - (b > h - 2) + (b < 1), 1, 5).astype(int)], None)
        s.selatan(x0, x1, y, z0, z1, f)

    # ---------- perabot ----------
    def tong(s, x, y, z=0, r=3.4, h=8, isi=None):
        s.putar(x, y, z, [(0, r * .85), (h * .5, r), (h, r * .85)], "wood", lambda c, t, zz, k: np.where(((np.abs(zz - 1.6) < .6) | (np.abs(zz - h + 1.6) < .6))[..., None], R["metal"][2], c))
        if isi: s.cakram(x, y, z + h + .2, r * .7, isi, 4)

    def guci(s, x, y, z=0, r=3.4, h=9, ramp="teal", tutup="cloth_r"):
        s.putar(x, y, z, [(0, r * .55), (h * .45, r), (h * .8, r * .55), (h, r * .7)], ramp)
        if tutup: s.cakram(x, y, z + h + .3, r * .7, tutup, 4)

    def karung(s, x, y, z=0, r=3.4, ramp="jerami"):
        s.bola(x, y, z + r * .8, r, ramp, .9); s.tabung(x, y, .9, z + r * 1.5, z + r * 1.5 + 2, ramp, 1.5)

    def peti(s, x, y, z=0, w=9, d=6, h=6, ramp="wood", isi=None):
        s.kotak(x - w / 2, x + w / 2, y - d, y, z, z + h, lambda a, b, W, H: (R[ramp][np.where((a < 1) | (a >= W - 1) | (b < 1) | (b >= H - 1), 4, np.where(b % 3 == 0, 1, 3))], None), polos(isi, 4) if isi else papan(ramp))

    def karang(s, x, y, r, z=0, ramp="stone", tinggi=.8):
        n = int(r * r * 90); u = ACAK.uniform(-.2, 1, n); t = ACAK.uniform(0, TAU, n); f = np.floor(t / TAU * 7) + np.floor(u * 2.4) * 11
        q = np.sqrt(1 - u * u) * (.82 + .3 * acak(f + x, f * 3 + r)); nx, ny = np.cos((np.floor(t / TAU * 7) + .5) / 7 * TAU), np.sin((np.floor(t / TAU * 7) + .5) / 7 * TAU)
        s.add(x + r * q * np.cos(t), y + r * q * np.sin(t), z + r * tinggi * u * (.9 + .25 * acak(f * 5, f + 9)), R[ramp][np.clip(np.round(2.3 - .7 * nx + .7 * ny + 1.5 * u + acak(f, f * 7) - .5), 1, 5).astype(int)])

    def lampu_batu(s, x, y, z=0, ramp="stone"):
        s.kotak(x - 3, x + 3, y - 3, y + 3, z, z + 2, polos(ramp, 3), polos(ramp, 4)); s.tabung(x, y, 1.2, z + 2, z + 8, ramp)
        s.kotak(x - 2.5, x + 2.5, y - 2.5, y + 2.5, z + 8, z + 13, lambda a, b, w, h: (np.where(((a > 0) & (a < w - 1) & (b > 0) & (b < h - 1))[..., None], R["fire"][5], R[ramp][3]), None))
        s.atap(x - 5, x + 5, y - 5, y + 5, z + 13, 4, 5, ramp, 1, "jerami", None, 1); s.bola(x, y, z + 18, 1.4, ramp); s.cahaya(x, y, z + 10, 40)

    def tiang_qi(s, x, y, z=0, h=16):
        """Lampu kristal bertumpu tiang marmer: ciri sekte yang sudah makmur."""
        s.kotak(x - 3, x + 3, y - 3, y + 3, z, z + 4, polos("marmer", 3), polos("gold", 4)); s.tabung(x, y, 1.6, z + 4, z + h, "marmer"); s.tabung(x, y, 2.6, z + h, z + h + 1.5, "gold")
        s.kristal(x, y, z + h + 2, 2.4, 9, "qi"); s.cahaya(x, y, z + h + 6, 44)

    def meja(s, x, y, z, w=12, d=7, h=5, ramp="wood"):
        s.kotak(x - w / 2, x + w / 2, y - d, y, z + h - 1.5, z + h, polos(ramp, 3), papan(ramp))
        for a in (x - w / 2 + 1, x + w / 2 - 1): s.tabung(a, y - 1, .8, z, z + h - 1, ramp)

    def bangku(s, x, y, z=0, w=12, ramp="wood", basah=False):
        s.meja(x, y, z, w, 4, 4, ramp)
        if basah:
            for a in (-3, 1, 4): s.cakram(x + a, y - 2, z + 4.3, 1.2, "water", 4)

    def rak_senjata(s, x0, x1, y, z=0, h=15):
        for a in (x0, x1): s.tabung(a, y - 1, .9, z, z + h - 3, "wood")
        s.garis((x0, y, z + h - 4), (x1, y, z + h - 4), "wood", 4, 1.4); s.garis((x0, y, z + 3), (x1, y, z + 3), "wood", 3, 1.2)
        for i, a in enumerate(np.arange(x0 + 2.5, x1 - 1, 3.6)):
            if i % 3 == 2: s.garis((a, y + 1, z), (a, y + 1, z + h + 4), "wood", 4, .9); s.kristal(a, y + 1, z + h + 3, 1.3, 5, "metal")
            else: s.garis((a, y + 1, z + 1), (a, y + 1, z + h - 5), "metal", 5, 1.1); s.garis((a - 1.5, y + 1.3, z + h - 5), (a + 1.5, y + 1.3, z + h - 5), "gold", 4, .8); s.garis((a, y + 1, z + h - 5), (a, y + 1, z + h - 1), "cloth_r" if i % 2 else "blue", 3, 1.1)

    def pedang(s, x, y, z, h, lb=3.0, ramp="metal", gagang="cloth_r"):
        """Pedang tegak menghadap selatan, ujung di bawah."""
        s.selatan(x - lb, x + lb, y, z, z + h * .72, lambda a, b, w, H: (R[ramp][np.where(np.abs(a - w / 2 + .5) < .8, 2, np.where(a < w / 2, 5, 3))], b * .8 > np.abs(a - w / 2 + .5) * 1.2)); s.timur(x + lb, y - 1.2, y, z + 5, z + h * .72, polos(ramp, 3))
        s.kotak(x - lb - 3, x + lb + 3, y - 2, y + 1, z + h * .72, z + h * .72 + 3, polos("gold", 3), polos("gold", 5)); s.tabung(x, y - .5, 1.6, z + h * .72 + 3, z + h * .95, gagang); s.bola(x, y - .5, z + h * .97, 2.2, "gold")

    def kuda(s, x, y, z=0, ramp="brown", surai="hair", putar=1):
        for a in (-4, 4):
            for b in (-1.5, 1.5): s.tabung(x + a, y + b, 1, z, z + 6, ramp)
        for a in (-3, 0, 3): s.bola(x + a, y, z + 8.5, 3.4, ramp, .9)
        q = putar; s.garis((x + 5 * q, y, z + 10), (x + 8 * q, y, z + 16), ramp, 3, 3); s.garis((x + 8 * q, y, z + 16), (x + 12 * q, y + .5, z + 14.5), ramp, 3, 2.4)
        s.garis((x + 5 * q, y, z + 13), (x + 7 * q, y, z + 18), surai, 2, 1.4); s.garis((x - 6 * q, y, z + 10), (x - 8 * q, y, z + 4), surai, 2, 1.6)

    def kambing(s, x, y, z=0):
        for a in (-4, 4):
            for b in (-1.5, 1.5): s.tabung(x + a, y + b, 1, z, z + 5, "white")
        for a in (-3, 0, 3): s.bola(x + a, y, z + 7.5, 3.4, "bone", .85)
        s.garis((x + 4.5, y, z + 9), (x + 7, y, z + 13), "bone", 4, 3); s.garis((x + 7, y + .5, z + 13.5), (x + 10, y + .5, z + 12.5), "bone", 4, 2.4); s.garis((x + 9, y + 1, z + 11), (x + 9, y + 1, z + 8), "white", 4, 1.2)      # janggut
        for a, b in ((0, 1), (1, -1)): s.garis((x + 6.5 + a, y + b, z + 15), (x + 3 + a, y + b, z + 20), "bark", 2, 1.4)
        s.garis((x + 8, y + 2, z + 14), (x + 8.4, y + 2, z + 14), "black", 0, .8)

    def bangau(s, x, y, z=0):
        for a in (-1, 1): s.garis((x + a, y, z), (x + a, y, z + 6), "volcano", 2, .7)
        s.bola(x, y, z + 8, 2.8, "white", .8); s.garis((x - 2, y, z + 8), (x - 5, y, z + 7), "black", 1, 1.6); s.garis((x + 2, y, z + 9), (x + 3, y, z + 15), "white", 4, 1.1); s.garis((x + 3, y, z + 15.5), (x + 6.5, y, z + 15), "gold", 2, .8); s.bola(x + 3, y, z + 16, 1.1, "cloth_r")

    def ayam(s, x, y, z=0):
        s.bola(x, y, z + 2.6, 2, "white"); s.bola(x + 1.8, y, z + 4.8, 1.2, "white"); s.garis((x + 1.8, y, z + 6.2), (x + 2.4, y, z + 6.2), "cloth_r", 4, 1); s.garis((x + 3, y, z + 4.7), (x + 3.4, y, z + 4.7), "gold", 4, .7); s.garis((x - 1.5, y, z + 3.5), (x - 3, y, z + 5), "white", 3, 1)

    def orang_batu(s, x, y, z, h, ramp, pedang=True):
        """Patung pendiri: jubah bubut, lengan bersedekap memegang pedang."""
        q = h / 60; p = lambda *a: [(b * q, c * q) for b, c in a]
        lipat = lambda c, t, zz, k: np.where((np.sin(t * 9) > .72)[..., None] & (zz < 34 * q)[..., None], R[ramp][np.clip(k - 1, 0, 5)], c)
        s.putar(x, y, z, p((0, 13), (4, 12), (18, 9), (30, 7.5), (34, 8.5), (42, 9.5), (45, 7), (47, 3), (49, 3)), ramp, lipat)
        for a in (-1, 1): s.bola(x + a * 9 * q, y + 1, z + 40 * q, 4.6 * q, ramp, 1.1); s.garis((x + a * 10 * q, y + 2 * q, z + 39 * q), (x + a * 3 * q, y + 9 * q, z + 31 * q), ramp, 3, 5.4 * q); s.garis((x + a * 5 * q, y + 8 * q, z + 29 * q), (x + a * 7 * q, y + 8 * q, z + 19 * q), ramp, 2, 4 * q)
        s.bola(x, y, z + 53 * q, 5.4 * q, ramp, 1.15, .6); s.bola(x, y - .8, z + 55 * q, 5.5 * q, ramp, 1.05, -1.2); s.bola(x, y - 1, z + 62 * q, 2.6 * q, ramp, 1.1, -.6); s.garis((x - 5 * q, y - 1, z + 62 * q), (x + 5 * q, y - 1, z + 62 * q), "gold", 4, 1)
        s.garis((x, y + 5.6 * q, z + 53 * q), (x, y + 6 * q, z + 51 * q), ramp, 5, 1.2)      # hidung yang dibuat dua kali
        for a in (-2, 2): s.garis((x + a * q, y + 5.2 * q, z + 54 * q), (x + a * q + .4, y + 5.2 * q, z + 54 * q), ramp, 0, .8)
        s.garis((x, y + 6 * q, z + 44 * q), (x, y + 8 * q, z + 36 * q), ramp, 1, 1)
        if pedang: s.pedang(x, y + 11 * q, z + 1, 40 * q, 1.7 * q, "metal" if ramp == "stone" else ramp)

    def awan(s, x, y, z, r, n=5):
        for i in range(n): a = (i - (n - 1) / 2) / max(1, n - 1) * 2; s.bola(x + a * r * 1.5, y + ACAK.uniform(-2, 2), z + ACAK.uniform(-1, 1), r * (1 - .45 * abs(a)), "awan", .7)

    def bidang(s, x0, x1, y0, y1, z, mat, tepi="stone", tb=2):
        """Petak rata berbingkai: kolam, sawah, kebun."""
        s.atas(x0, x1, y0, y1, z, mat)
        for a, b, c, d in ((x0 - tb, x1 + tb, y1, y1 + tb), (x0 - tb, x1 + tb, y0 - tb, y0), (x0 - tb, x0, y0, y1), (x1, x1 + tb, y0, y1)): s.kotak(a, b, c, d, 0, z + 1.5, polos(tepi, 3), polos(tepi, 4))


# ---------- bahan ----------
def air(a, b, w, h): return R["water"][np.where((b + np.round(1.4 * np.sin(a / 5.0))).astype(int) % 7 == 0, 4, np.where(acak(a // 3, b // 2 + 9) > .9, 4, np.where((a < 3) | (b < 3), 1, 2)))], None
def rumput(a, b, w, h): return R["grass"][np.where(acak(a, b) > .86, 4, np.where(acak(a // 3 + 5, b // 3) > .7, 2, 3))], None
def tanah(a, b, w, h): return R["lumpur"][np.where(b % 6 < 1, 1, np.where(b % 6 < 3, 3, 2)) + (acak(a, b) > .9)], None
def pasir(a, b, w, h): return R["path"][np.where(acak(a, b) > .93, 2, np.where(acak(a // 5, b // 5 + 3) > .8, 4, 3))], None
def tirai_bambu(a, b, w, h): return R["jerami"][np.where(b % 3 == 0, 2, np.where(a % 9 == 0, 1, 4))], None
def bersilang(ramp="wood", isi="plaster"): return lambda a, b, w, h: (np.where(((np.abs((a - b) % 8) < 1.5) | (np.abs((a + b) % 8) < 1.5) | (b < 1) | (b >= h - 2) | (a < 2) | (a >= w - 2))[..., None], R[ramp][3], R[isi][3]), None)
def kertas_tempel(a, b, w, h):
    g = acak(a // 6 + 2, b // 7 + 4)
    k = (a % 6 > 0) & (b % 7 > 0) & (g > .22) & (a > 1) & (a < w - 2) & (b > 1) & (b < h - 2)
    return np.where(k[..., None], np.where(((b % 7 % 2 == 0) & (a % 6 > 1) & (a % 6 < 5))[..., None], R["hair"][3], np.where((g > .85)[..., None], R["cloth_r"][4], R["plaster"][4])), R["wood"][np.where((a < 2) | (a >= w - 2) | (b < 2) | (b >= h - 2), 4, 1)]), None
def rak_buku(a, b, w, h): return np.where(((b % 8 < 1) | (a % 14 < 1))[..., None], R["wood"][4], np.where((b % 8 > 6)[..., None], R["black"][1], np.stack([R[r][np.where(a % 2, 3, 4)] for r in ("cloth_r", "blue", "teal", "gold")])[(acak(a // 2, b // 8) * 4).astype(int), np.arange(a.shape[0])[:, None], np.arange(a.shape[1])])), None


# ---------- inti ----------
def aula(t):
    s = Seni(9, 4, t); z, y = s.alas(tg=26); m = "cloth_r"
    if t == 1:
        s.ruang(-60, 60, -58, -18, z, 32, "wwdww"); s.genteng(-69, 69, -63, -11, z + 30, 32, "roof", 24, ujung="gold", naik=4)
        for a in np.linspace(-60, 60, 6): s.tabung(a, -14, 1.8, z, z + 31, "wood")
        s.garis((38, -10, z), (42, -14, z + 17), "wood", 4, 1); s.putar(38, -10, z, [(0, 3), (5, 1)], "jerami")      # sapu Old Gu
        s.bangku(-42, -10, z, 13)
        plakat(s, 0, -10.8, z + 26, 24, 9)
    else:
        s.susun(60 if t == 2 else 58, -57, -21, z, [36, 17] if t == 2 else [36, 17, 14], "roof", ["wwdww", "wwwww", "www"], sx=16, sy=5, ha=17, hp=30, lb=9)
        for a in np.linspace(-62, 62, 6): s.tabung(a, -15, 2, z, z + 35, s.tiang); s.kotak(a - 3, a + 3, -18, -12, z, z + 3, polos("stone", 4))
        plakat(s, 0, -14, z + 41, 28, 11)
        for a in (-44, -20, 20, 44): s.lentera(a, -12, z + 24)
        for a in (-1, 1): s.karang(a * 20, -5, 3.6, 5, s.batu if t == 3 else "stone", 1); s.kotak(a * 20 - 4, a * 20 + 4, -9, -1, 0, 5, polos("stone", 3)); s.bola(a * 20, -4, 10, 2.8, "stone")
    if t == 3:
        for a in (-1, 1): s.tiang_qi(a * 34, -5, 0, 15); s.panji(a * 66 - (4 if a > 0 else 6), -4, 0, 44, m, 9, 22)
    return s

def asrama(t):
    s = Seni(6, 3, t); z, y = s.alas(tg=9); x = 44; w = s.tiang
    if t == 1:
        s.ruang(-x, x, -44, -18, z, 27, "wdwdwd", "p"); s.pelana(-x - 3, x + 3, -48, -12, z + 26, 23, "bata")
    else:
        for i in range(t):
            s.ruang(-x, x, -44, -19, z + i * 25, 25, "wdwdwd" if i == 0 else "wwdww", "w")
            if i: s.kotak(-x, x, -19, -12, z + i * 25 - 2, z + i * 25, papan("wood"), papan("wood")); s.pagar(-x, x, -19, -12, z + i * 25, w, 7)
        for a in np.linspace(-x + 1, x - 1, 5): s.tabung(a, -13, 1.2, z, z + 25 * t, w)
        s.pelana(-x - 3, x + 3, -48, -9, z + 25 * t, 25, "bata", kulit="plaster"); s.lentera(-15, -11, z + 14); s.lentera(16, -11, z + 14)
    for i, a in enumerate((-36, -25, -14)): s.kain(a, a + 8, -5, 9, 18 - i % 2, ("white", "blue", "white")[i], 1.3)      # jemuran jubah
    s.garis((-42, -5, 18.5), (-6, -5, 18.5), "jerami", 4, .7)
    for a in (-42, -5): s.tabung(a, -5, 1, 0, 20, "wood")
    for a in (22, 27, 32): s.garis((a, -10, z + .6), (a + 2, -10, z + .6), "cloth_r", 2, 1.4)      # sandal berderet
    s.guci(39, -11, z, 3, 8)
    return s

def gudang(t):
    s = Seni(5, 3, t); r = "wood"; x = 34; n = [30, 33, 46][t - 1]
    for a in np.linspace(-34, 34, 5): s.tabung(a, -11, 2.4, 0, 9, "stone"); s.tabung(38 - 4, -11 - (a + 34) * .4, 2.4, 0, 9, "stone")
    s.kotak(-37, 37, -46, -9, 8, 11, papan(r), papan(r)); s.undak(-7, 7, -9, 9, "wood")
    kul = papan("bark" if t < 3 else "redwood", True)
    s.selatan(-x, x, -13, 11, 11 + n, kul); s.timur(x, -44, -13, 11, 11 + n, kul)
    s.selatan(-9, 9, -12.8, 11, 33, bersilang("wood", "bark")); s.selatan(-.8, .8, -12.6, 11, 33, polos("black", 1)); s.kotak(-3, 3, -13, -12, 20, 24, polos("gold", 3))
    for a in (-24, 24): s.selatan(a - 5, a + 5, -12.8, 22, 30, lambda a, b, w, h: (R["black"][np.where(a % 3 == 0, 3, 1)], None))
    s.pelana(-39, 39, -48, -8, 10 + n, [22, 25, 22][t - 1], ["jerami", "volcano", "roof"][t - 1], ["jerami", "genteng", "genteng"][t - 1], "bark")
    if t > 1:      # loteng dengan kerekan
        q = 10 + n + 9
        s.kotak(-9, 9, -26, -10, q - 6, q + 11, papan("wood", True)); s.selatan(-5, 5, -9.8, q - 3, q + 7, polos("black", 1)); s.pelana(-12, 12, -28, -7, q + 10, 10, "volcano" if t == 2 else "roof")
        s.garis((0, -12, q + 9), (0, -3, q + 9), "wood", 4, 1.8); s.garis((0, -3.5, q + 9), (0, -3.5, 20), "jerami", 4, .7); s.karung(0, -3.5, 13, 3.4)
    if t == 3: 
        for a in (-26, 26): s.lentera(a, -8, 42)
        s.kotak(-34, 34, -12.9, -12.4, 38, 40, polos("gold", 3))
    for a, b, c in ((-33, -4, 0), (-26, -5, 0), (-30, -4, 5)): s.karung(a, b, c, 3.7)
    s.tong(20, -5); s.tong(28, -5, 0, 3.4, 8, "padi"); s.peti(35.5, -2, 0, 8, 6, 7); s.peti(35, -2, 7, 6, 5, 5, "bark")
    if t == 3: s.peti(13, -1, 0, 9, 6, 6, "redwood", "gold")
    return s

def harta(t):
    s = Seni(4, 3, t); z, y = s.alas(tg=12, r="stone" if t < 3 else "marmer"); m = "stone"; h = [30, 36, 40][t - 1]
    for i in range(h):      # tembok miring tebal
        q = 27 - i * .13; s.selatan(-q, q, -17 - i * .12, z + i, z + i + 1, lambda a, b, w, H, i=i: (balok(m, 11, 6)(a, b + i, w, h)[0], None)); s.timur(q, -45 + i * .12, -17 - i * .12, z + i, z + i + 1, lambda a, b, w, H, i=i: (balok(m, 11, 6)(a, b + i, w, h)[0], None))
    y0 = -16.5; r = 12
    a, b = np.meshgrid(np.arange(-r - 3, r + 3, .4), np.arange(-r - 3, r + 3, .4)); q = np.hypot(a, b); th = np.arctan2(b, a)
    k = np.where(q > r, 2, np.where(np.abs(q - r + 2.5) < .7, 5, np.where(np.abs(np.sin(th * 4)) < .16, 2, 3 + (a + b * -1 < 0))))
    s.add(a, y0, z + 14 + b, np.where((q > r)[..., None], R["black"][2], R["perunggu" if t < 3 else "gold"][k]), (q < r + 2) & (b > -14))      # pintu bundar
    s.cincin(0, y0 + 2, z + 14, 4.5, 1.6, "gold"); s.bola(0, y0 + 2, z + 14, 2, "gold")
    for a in np.arange(-24, 25, 8): s.kotak(a - 2.5, a + 2.5, -22, -18, z + h, z + h + 5, balok(m, 6, 5))
    for a in np.arange(-42, -24, 8): s.kotak(19, 23, a, a + 5, z + h, z + h + 5, balok(m, 6, 5))
    s.kotak(-23, 23, -41, -21, z + h - 1, z + h, polos(m, 3)); s.ruang(-15, 15, -38, -24, z + h, 9 + t * 2, "ww", "w", tiang="wood", kulit="stone")
    s.genteng(-22, 22, -44, -18, z + h + 8 + t * 2, 17 + t * 2, "emas" if t > 1 else "arang", naik=3 + t * 2, ujung="gold" if t > 1 else "metal")
    for a in ((-1, 1) if t > 1 else (1,)): s.tabung(a * 24, -12, 1.2, z, z + 12, "metal"); s.bola(a * 24, -12, z + 14, 3, "fire", 1.3, .6); s.cahaya(a * 24, -12, z + 14, 50)
    if t == 3:
        for a, b, q in ((-22, -5, 4), (-17, -4, 3)): s.putar(a, b, 0, [(0, q), (q * .7, q * .7), (q * 1.2, .4)], "gold", lambda c, th, zz, k: R["gold"][np.where(acak(th * 9 + 9, zz * 2) > .5, 5, 3)])
    s.peti(18, -2, 0, 11, 6, 6, "redwood", "gold"); s.bola(18, -5, 6.5, 2.6, "qi", .7)
    return s


# ---------- pangan ----------
def sawah(t):
    s = Seni(6, 5, t, 1); g = "padi" if t > 1 else "bamboo"
    petak = [(-45, 0, -38, -3, 1), (3, 45, -38, -3, 1), (-45, 0, -77, -42, 3), (3, 45, -77, -42, 3)] if t == 1 else [(-45, 9, -28, -3, 1), (12, 45, -28, -3, 1), (-45, 9, -52, -32, 5), (12, 45, -52, -32, 5), (-45, 12, -77, -56, 9)]
    for i, (a, b, c, d, z) in enumerate(petak):
        s.bidang(a, b, c, d, z, air, "lumpur" if t < 3 else "stone", 1.6)
        for q in np.arange(c + 4, d - 1, 5.2):
            for p in np.arange(a + 4, b - 2, 5): (t > 1 and p > -14 and p < 10 and c < -50) or s.rumpun(p, q, z, 6 + t if (i + t) % 3 else 4 + t, "qi" if t == 3 and i % 2 else g if (i + t) % 4 else "bamboo", 3)
    x, y, z = [(26, -56, 3), (30, -66, 0), (31, -66, 0)][t - 1]
    if t == 1:      # orang-orangan sawah
        s.tabung(-22, -18, .9, 1, 20, "wood"); s.garis((-30, -18, 15), (-14, -18, 15), "wood", 3, 1.2); s.kain(-26, -18, -17, 6, 16, "blue", 1.1); s.bola(-22, -18, 19.5, 2.8, "jerami"); s.kerucut(-22, -18, 6, 20.5, 5, "jerami", 14, 0, False); s.garis((-28, -18, 16), (-28, -18, 18), "black", 2, 2)
        s.kerucut(30, -20, 7, 1, 13, "padi", 16, 0, False)
    else:
        s.kotak(x - 14, x + 13, y - 10, y + 9, 0, 9, balok("stone")); s.ruang(x - 11, x + 11, y - 8, y + 5, 9, 19 + t, "wd", "w", tiang="wood"); s.pelana(x - 14, x + 14, y - 12, y + 9, 27 + t, 14, "jerami" if t == 2 else "roof", "jerami" if t == 2 else "genteng")
        # kincir air
        for r in (13, 10): s.cincin(x - 19, y + 6, 17, r, 1.6, "wood")
        for i in range(8): q = i / 8 * TAU + .2; s.garis((x - 19, y + 6, 17), (x - 19 + 14 * np.cos(q), y + 6, 17 + 14 * np.sin(q)), "wood", 4, 1.2); s.kotak(x - 20.5 + 13 * np.cos(q), x - 17.5 + 13 * np.cos(q), y + 3, y + 9, 16 + 13 * np.sin(q), 18.5 + 13 * np.sin(q), papan("wood"))
        s.tabung(-22, -14, .9, 1, 20, "wood"); s.garis((-29, -14, 15), (-15, -14, 15), "wood", 3, 1.2); s.kain(-26, -18, -13, 6, 16, "cloth_r", 1.1); s.bola(-22, -14, 19.5, 2.8, "jerami"); s.kerucut(-22, -14, 6, 20.5, 5, "jerami", 14, 0, False)
    if t == 3: 
        for a, b in ((10.5, -30), (-46, -30)): s.tiang_qi(a, b, 4, 9)
    s.ayam(1.5, -40, 3) if t == 1 else s.bangau(28, -10, 1)
    return s

def kebun(t):
    s = Seni(5, 4, t, 1); s.bidang(-38, 38, -62, -3, 1, rumput, "wood" if t == 1 else s.batu, 1.6)
    bunga = [("peach", "teh"), ("purple", "bamboo"), ("fire", "teh"), ("qi", "giok"), ("cloth_r", "bamboo"), ("snow", "teh")]
    n = 0
    for y in (-8, -21, -34):
        for x0, x1 in ((-35, -4), (4, 35)):
            if t > 1 and y == -34: continue
            s.kotak(x0, x1, y - 7, y + 2, 1, 3 + t, papan("wood") if t < 3 else balok("marmer", 8, 5), tanah); f, d = bunga[n]; n += 1
            for x in np.arange(x0 + 3.5, x1 - 1, 5.6):
                s.daun(x, y - 2.5, 5 + t, 2.7, d)
                for _ in range(2 + t): s.bola(x + ACAK.uniform(-2, 2), y - 2.5 + ACAK.uniform(-2, 2), 7.5 + t + ACAK.uniform(0, 2), 1, f, 1, .8)
    if t == 1:
        for x in (-32, -14): s.tabung(x, -50, 1.1, 1, 24, "wood"); s.tabung(x, -60, 1.1, 1, 24, "wood")      # para-para labu
        for a in np.arange(-34, -10, 4): s.garis((a, -62, 24), (a, -48, 24), "wood", 4, 1)
        for a, b in ((-28, -51), (-20, -50), (-15, -52), (-33, -52)): s.daun(a, b, 25, 3.6, "bamboo", .5); s.putar(a, b + 1, 13, [(0, 2.4), (4, 2.4), (6, 1.1), (8, 1.5), (10, .4)], "padi")
        s.ruang(8, 30, -60, -46, 1, 18, "d", "p"); s.pelana(4, 34, -63, -42, 18, 13, "jerami", "jerami")
    else:      # rumah kaca bambu dan kertas
        k = dict(kulit="crystal" if t == 3 else "plaster", kaca="giok" if t == 3 else "bamboo", tiang="wood" if t == 2 else "plaster", bawah="wood" if t == 2 else "giok")
        s.kotak(-34, 34, -61, -34, 0, 5, balok(s.batu)); s.ruang(-30, 30, -58, -38, 5, 22, "wwdww", "ww", **k); s.genteng(-35, 35, -62, -33, 26, 16, "giok", naik=3 + t)
        if t == 3: s.ruang(-15, 15, -53, -43, 36, 11, "www", "w", **k); s.genteng(-21, 21, -58, -37, 46, 14, "giok", naik=6)
    s.guci(-1, -6, 1, 2.6, 6, "teal", "water"); s.tong(37 - 2, -38, 1, 2.6, 6)
    if t == 3: s.lampu_batu(-37 + 2, -30, 0, "marmer"); s.kristal(0, -21, 1, 2.6, 10, "qi"); s.cahaya(0, -21, 8)
    return s

def kebun_teh(t):
    s = Seni(6, 4, t, 1); n = 3 + t; dy = 60 / n
    for i in range(n):
        a = -2 - i * dy; z = 2 + i * (4 + t); x = 46 - i * 1.5
        s.kotak(-x, x, -63, a, 0 if i == 0 else z - 5 - t, z, balok("stone" if t > 1 else "lumpur", 9, 4), rumput)
        for q in np.arange(-x + 5, x - 3, 6.5):
            if abs(q - 1) > 5 and not (i >= n - 2 and q > 8): s.daun(q, a - dy * .5, z + 2.6, 3.7, "teh", .75)
        s.atas(-3, 4, a - dy, a, z + .3, pasir)
        for k in range(2): s.kotak(-3, 4, a - .5 + k, a + .5 + k * 1.2, z - 4 - t if i else 0, z - 1.5 - k * 2, polos(s.batu, 3), polos(s.batu, 5))
    zz = 2 + (n - 1) * (4 + t); x = 26; y = -60 + 2
    if t == 1: s.ruang(15, 38, y, y + 12, zz - 5, 24, "wd", "w"); s.pelana(11, 42, y - 3, y + 17, zz + 17, 13, "jerami", "jerami")
    else:
        for a in (14, 39):
            for b in (y, y + 14): s.tabung(a, b, 1.5, zz - 5, zz + 22, s.tiang)
        s.meja(x, y + 11, zz, 11, 6, 5); s.putar(x, y + 8, zz + 5, [(0, 1.5), (2, 2.2), (4, .8)], "volcano"); s.pagar(14, 39, y, y + 14, zz, s.tiang, 5); s.genteng(8, 45, y - 3, y + 21, zz + 20, 16, "teal")
        if t == 3: s.genteng(17, 36, y + 3, y + 15, zz + 33, 13, "teal"); s.lentera(14, y + 18, zz + 12); s.lentera(39, y + 18, zz + 12)
    for a, b in ((-34, -2.5), (-28, -2)): s.putar(a, b, 2, [(0, 2), (4, 3.2)], "jerami"); s.daun(a, b, 6, 2.6, "teh", .5)      # keranjang petik
    if t == 3: s.tiang_qi(-41, -57, zz, 9)
    return s

def kolam(t):
    s = Seni(5, 4, t, 1); s.bidang(-37, 37, -61, -4, 1, air, "stone" if t < 3 else "marmer", 2)
    for x in np.arange(-36, 37, 7.5): s.karang(x, -5, 3 + acak(x + 60, 3) * 1.4, 0)
    for y in np.arange(-58, -6, 8.5): s.karang(36, y, 2.4 + acak(y + 70, 5) * 1.4, 0)
    warna = ["fire", "snow", "gold", "cloth_r"]
    for i in range(5 + t * 2):      # ikan
        x, y = ACAK.uniform(-30, 30), ACAK.uniform(-52, -12); d = 1 if i % 2 else -1; q = warna[i % 4]
        a = np.arange(-3.5, 3.6, .4); 
        for b in (-.8, 0, .8): s.add(x + a * d, y + b + a * .25, 1.4, R[q][np.where(a < 1, 3, 4)], np.abs(b) < 1.1 - np.abs(a) * .25 + .2)
        s.cakram(x - 4.2 * d, y - 1, 1.4, 1.3, q, 4)
    for x, y in ((-27, -46), (-20, -51), (-30, -38), (24, -16), (17, -12), (-6, -54)):      # teratai
        s.cakram(x, y, 2, 4.2, "bamboo", 3, f=lambda a, b, q: np.where(((q > 3.4) | (np.abs(b) < .4) & (a > 0))[..., None], R["bamboo"][2], R["bamboo"][4]))
        if (x + y) % 2: s.bola(x, y, 4, 1.9, "peach", .9); s.bola(x, y, 5.4, .8, "gold")
    if t == 1:
        s.kotak(-4, 4, -64, -28, 5, 6.5, papan("wood"), papan("wood"))
        for a in (-3, 3): s.tabung(a, -29, 1.1, 1, 9, "wood")
        s.garis((3, -30, 9), (9, -20, 17), "wood", 4, .8); s.garis((9, -20, 17), (9, -20, 2), "plaster", 3, .5); s.bola(9, -20, 2, 1.1, "cloth_r"); s.putar(-1, -36, 6.5, [(0, 2.2), (4, 2.7)], "jerami")
    else:      # jembatan lengkung merah
        a, b = np.meshgrid(np.arange(-34, 34, .4), np.arange(-36, -24, .4)); z = 3 + (9 + t) * (1 - (a / 34) ** 2)
        s.add(a, b, z, R["wood"][np.where(np.floor(a) % 4 == 0, 2, 4)])
        a, b = np.meshgrid(np.arange(-34, 34, .4), np.arange(0, 11, .4)); z = 1 + (9 + t) * (1 - (a / 34) ** 2)
        for y in (-36, -24): s.add(a, y, z + b, R["redwood"][np.where(b > 9, 5, 3)], (b > 8.6) | (b < 3) | (np.floor(a) % 8 < 1.5) | (np.abs(b - 6) < .6))
        for c in (-33, 33): 
            for y in (-36, -24): s.tabung(c, y, 1.5, 0, 14, "redwood"); s.bola(c, y, 15, 1.8, "gold")
    if t == 3:      # ikan mas yang hampir jadi naga
        s.karang(20, -50, 8, 0, tinggi=1.2); s.putar(20, -50, 8, [(0, 3.6), (6, 4.4), (12, 3.6), (18, 2.2), (22, 3.4)], "gold", lambda c, th, zz, k: R["gold"][np.clip(k + ((th * 6 + zz.round()) % 2 < 1), 1, 5).astype(int)]); s.garis((16, -50, 31), (12, -50, 35), "gold", 4, 1.6); s.garis((24, -50, 31), (28, -50, 35), "gold", 4, 1.6); s.garis((20, -46, 16), (20, -40, 2), "qi", 4, 1.8)
        s.lampu_batu(-33, -57, 0, "marmer")
    elif t == 2: s.lampu_batu(30, -56)
    return s

def dapur(t):
    s = Seni(5, 3, t); z, y = s.alas(tg=0, m=2, tepi=3); x = 33; h = 30
    k = dict(tiang="wood", bawah="stone")
    s.selatan(-x, x, -34, z, z + h, dinding("ppp", **k)); s.timur(x, -44, -14, z, z + h, dinding("wp", **k)); s.selatan(12, x, -14, z, z + h, dinding("w", **k)); s.cahaya(-8, -14, z + 14, 70)
    s.kotak(-31, 8, -26, -15, z, z + 10, balok("bata", 8, 4), polos("stone", 4))      # tungku panjang dan wajan
    for a in (-23, -9, 3)[:1 + t]:
        q, b = np.meshgrid(np.arange(-3.5, 3.6, .4), np.arange(0, 6.5, .4)); s.add(a + q, -14.8, z + 1 + b, R["fire"][np.clip(np.round(5 - b * .7), 1, 5).astype(int)], np.abs(q) < 3.4 - b * .35)
        s.putar(a, -20.5, z + 10, [(0, 3), (3, 5.6)], "metal"); s.cakram(a, -20.5, z + 13.4, 4.7, ("padi", "jerami", "cloth_r")[int(a) % 3], 4)
    for a in (-x + 1, 10): s.tabung(a, -13, 1.6, z, z + h, "wood")
    for i, a in enumerate(np.arange(-28, 8, 5)): s.garis((a, -13, z + h), (a, -13, z + h - 4), "jerami", 4, .6); s.bola(a, -13, z + h - 6, 1.7, ("cloth_r", "gold", "bamboo", "cloth_r")[i % 4], 1.3)
    s.pelana(-x - 5, x + 5, -48, -7, z + h - 1, 24, ["volcano", "volcano", "merah"][t - 1])
    for a, b in ((22, 0), (-20, 1), (0, 2))[:t]:
        s.kotak(a - 5, a + 5, -34, -25, z + h + 2, z + h + 36 + b * 4, balok("bata", 6, 4), polos("black", 1)); s.kotak(a - 6, a + 6, -35, -24, z + h + 32 + b * 4, z + h + 35 + b * 4, polos("stone", 3), polos("black", 1)) 
    for j in range(3):      # kayu bakar
        for i in range(4 - j): s.garis((17 + i * 5 + j * 2.5, -6, 2.5 + j * 4), (17.1 + i * 5 + j * 2.5, -1, 2.5 + j * 4), "wood", 4 - j % 2, 4)
    s.guci(-34, -5, 0, 3.6, 9, "volcano"); s.guci(-26, -4, 0, 3, 7, "teal", "water"); s.karung(-17, -4, 0, 3.4); s.putar(-9, -3.5, 0, [(0, 2.4), (3, 3.6)], "jerami")
    for a, c in ((-10, "cloth_r"), (-8, "bamboo"), (-9, "padi")): s.bola(a, -4 + (a + 9), 4.4, 1.5, c)
    if t > 1: s.meja(4, -2, 0, 13, 6, 6); s.bola(2, -5, 7, 1.7, "plaster", .6); s.bola(7, -5, 7, 1.7, "plaster", .6)
    if t == 3: s.lentera(-34, -9, z + 20); s.lentera(12, -8, z + 20)
    return s


# ---------- produksi ----------
def tambang(t):
    s = Seni(5, 4, t); r = "stone"
    for a, b, q, h in ((-20, -40, 19, 1.3), (17, -42, 20, 1.6 + t * .15), (0, -46, 17, 2.2 + t * .25), (-30, -26, 9, 1), (30, -28, 9, 1.1), (6, -36, 15, 1.7)): s.karang(a, b, q, 0, r, h)
    s.daun(-24, -42, 25, 5, "pine", .6); s.daun(23, -44, 33 + t * 3, 5, "pine", .6)
    y = -17; s.kotak(-12, 12, -34, y - 1, 0, 25, polos("black", 1)); s.selatan(-9, 9, y, 0, 21, lambda a, b, w, h: (R["black"][np.where(np.hypot(a - w / 2, b - 6) < 5, 1, 0)], None))
    for a in (-11, 11): s.kotak(a - 2, a + 2, y - 3, y + 2, 0, 24, papan("wood", True))
    s.kotak(-15, 15, y - 4, y + 3, 23, 27, papan("wood"), papan("wood")); s.garis((-10, y + 2, 17), (-4, y + 2, 23), "wood", 3, 2); s.garis((10, y + 2, 17), (4, y + 2, 23), "wood", 3, 2); s.lentera(0, y + 4, 15)
    for a in (-5, 5): s.garis((a, y - 6, .8), (a, -1, .8), "metal", 4, 1.1)      # rel dan gerobak
    for b in np.arange(y + 1, -1, 4): s.kotak(-8, 8, b, b + 1.6, 0, .6, papan("wood"))
    s.kotak(-6, 6, -11, -4, 3, 10, papan("wood"), polos("black", 1))
    for a in (-4, 4): s.cincin(a, -3.4, 3, 2, 1.2, "metal")
    for a, b in ((-3, -8), (2, -9), (0, -6), (3, -6)): s.karang(a, b, 2.6, 10, "crystal" if t > 1 or a == 0 else "stone")
    for a, b, h in ((-27, -14, 13), (26, -16, 15), (31, -14, 9), (-32, -13, 8))[:1 + t]: s.kristal(a, b, 0, 2.4 + t * .5, h + t * 3, "qi", .12 * np.sign(a)); s.cahaya(a, b, 8, 40)
    s.garis((20, -5, 0), (26, -9, 13), "wood", 4, 1.2); s.garis((22, -9, 14), (30, -9, 11), "metal", 4, 1.4); s.peti(-24, -2, 0, 11, 7, 6, "bark", "metal"); s.karang(-30, -4, 3, 0, "volcano")
    if t > 1:      # menara kerek
        c = -36; z = 48 + t * 9
        for a in (-1, 1):
            for b in (-1, 1): s.garis((a * 13 + 4, c + b * 9 + 6, 14), (a * 4 + 4, c + b * 3, z), "wood", 3, 2)
        for q in (30, 46): u = 13 - (q - 14) / (z - 14) * 9; s.garis((4 - u, c + 6, q), (4 + u, c + 6, q), "wood", 4, 1.6)
        s.cincin(4, c + 4, z + 1, 7, 2, "metal"); s.garis((-3, c + 4, z + 1), (11, c + 4, z + 1), "metal", 4, 1); s.garis((4, c + 4, z - 6), (4, c + 4, z + 8), "metal", 4, 1); s.garis((4, c + 5, z), (4, c + 5, 40), "jerami", 4, .7)
        s.pelana(-7, 15, c - 6, c + 10, z + 9, 9, "bata")
    if t == 3: s.kristal(-14, -40, 22, 7, 38, "qi", -.18); s.kristal(-22, -38, 18, 4, 22, "qi", -.35); s.kristal(20, -40, 32, 5, 26, "crystal", .22); s.cahaya(-16, -34, 40, 70)
    return s

def gergaji(t):
    s = Seni(5, 3, t); s.kotak(-38, 38, -47, -3, 0, 3, papan("wood"), papan("wood")); h = 30 + t * 3
    for a in (-34, -11, 12, 35):
        for b in (-44, -12): s.tabung(a, b, 1.8, 3, 3 + h, "bark" if t < 3 else "redwood")
    s.selatan(-34, 35, -44, 3, 3 + h, papan("bark", True))
    s.kotak(-28, 18, -30, -20, 3, 12, papan("wood"), papan("wood")); s.garis((-30, -25, 16), (10, -25, 16), "bark", 4, 7)
    for d in (-1.2, 0, 1.2): s.cincin(-6, -24.5 + d, 14, 7, 7, "metal", hias=lambda th, u, k: np.where(u > 2.6, np.where(np.sin(th * 18) > 0, 5, 1), k))      # gergaji bundar
    s.bola(-6, -23, 14, 1.8, "gold")
    s.pelana(-39, 39, -48, -7, 2 + h, 20, ["jerami", "bata", "roof"][t - 1], ["jerami", "genteng", "genteng"][t - 1], "bark")
    x, r = 27 - t, 13 + t      # kincir
    for q in (r, r - 4): s.cincin(x, -6, r + 2, q, 1.8, "wood")
    for i in range(8): q = i / 8 * TAU + .3; s.garis((x, -6, r + 2), (x + r * np.cos(q), -6, r + 2 + r * np.sin(q)), "wood", 4, 1.3); s.kotak(x - 1.6 + r * np.cos(q), x + 1.6 + r * np.cos(q), -9, -3, r + 1 + r * np.sin(q), r + 3 + r * np.sin(q), papan("bark"))
    s.tabung(x, -4, 2.2, r, r + 4, "metal"); s.kotak(x - 11, 38, -11, -1, 0, 2.6, polos("stone", 3), air)
    for j in range(1 + t):
        for i in range(5 - j): s.garis((-35 + i * 6 + j * 3, -7, 3 + j * 5), (-34.9 + i * 6 + j * 3, -1, 3 + j * 5), "bark", 3, 5.4); s.cincin(-35 + i * 6 + j * 3, -.7, 3 + j * 5, 1.2, 1.6, "wood")
    for j in range(3): s.kotak(0, 12, -8 + j, -2, j * 2, j * 2 + 1.6, polos("wood", 4), papan("wood"))
    if t > 1: s.lentera(-11, -9, 22)
    if t == 3: s.lentera(12, -9, 22); s.panji(-37, -5, 0, 50, "roof", 9, 15)
    return s

def labu(s, x, y, z, q, ramp="gold", tali="cloth_r"):
    s.putar(x, y, z, [(0, 3 * q), (2.5 * q, 6 * q), (6 * q, 6.6 * q), (10 * q, 4 * q), (12 * q, 2.4 * q), (15 * q, 4 * q), (18 * q, 3.4 * q), (20 * q, 1.2 * q), (23 * q, .8 * q)], ramp); s.cincin(x, y, z + 12 * q, 2.5 * q, 1.5, tali, "xy")

def kuali(s, x, y, z, q, ramp="perunggu", isi="teal"):
    for a, b in ((-1, .5), (1, .5), (0, -.9)): s.tabung(x + a * 5.5 * q, y + b * 5 * q, 1.4 * q, z, z + 6 * q, ramp)
    s.putar(x, y, z + 4 * q, [(0, 4 * q), (3 * q, 7.6 * q), (7 * q, 8.6 * q), (11 * q, 7.6 * q), (12 * q, 9 * q), (13.4 * q, 9 * q)], ramp, lambda c, t, zz, k: np.where(((np.abs(zz - 7 * q) < 1.2 * q) & (np.sin(t * 9) > 0))[..., None], R["giok"][3], c))
    s.cakram(x, y, z + 17.6 * q, 7.6 * q, isi, 4, f=lambda a, b, r: R[isi][np.where(np.sin(r * 1.4 + np.arctan2(b, a) * 2) > .3, 5, 3)])
    for a in (-1, 1): s.cincin(x + a * 9 * q, y, z + 19 * q, 2.6 * q, 1.4 * q, ramp)

def alkimia(t):
    s = Seni(5, 4, t); z, y = s.alas(tg=12); n = [28, 28, 30][t - 1]
    s.ruang(-31, 31, -59, -30, z, n + 4, "wpw", "ww", kulit="plaster"); 
    for a in (-31, -12, 12, 31): s.tabung(a, -13, 1.9, z, z + n + 3, s.tiang)
    kuali(s, 0, -20, z, 1.05 + t * .12, isi=["bamboo", "qi", "purple"][t - 1]); s.cahaya(0, -12, z + 14, 80)
    for a in (-4, 0, 4): s.bola(a, -18, z + 2, 2.4, "fire", 1.2, .6)
    for i in range(3): s.daun(2 * i - 3, -19, z + 29 + i * 4, 2.4 + i * .5, ("bamboo", "qi", "purple")[t - 1])
    s.genteng(-37, 37, -62, -8, z + n + 10, 18, "ungu", naik=3 + 2 * t)
    q = z + n + 20
    if t > 1: s.ruang(-19, 19, -47, -25, q - 4, 16, "www", "w"); s.genteng(-26, 26, -54, -18, q + 11, 17, "ungu"); q += 24
    if t == 3: s.kerucut(0, -36, 15, q + 5, 13, "ungu", puncak=False); s.tabung(0, -36, 9, q - 3, q + 6, "redwood"); q += 13
    labu(s, 0, -36, q - 1 + (4 if t == 1 else 3), .75 + t * .13, "gold" if t > 1 else "volcano")
    for a, c in ((-34, "teal"), (-28, "volcano"), (33, "blue")): s.guci(a, -4, 0, 2.8, 8, c)
    for a in (22, 27): s.putar(a, -4, 0, [(0, 2), (3, 3)], "jerami"); s.daun(a, -4, 3.5, 2.3, "teh" if a == 22 else "peach", .5)
    if t > 1: s.lentera(-21, -9, z + 18); s.lentera(21, -9, z + 18)
    if t == 3: s.tiang_qi(-17, -5, 0, 11); s.tiang_qi(15, -5, 0, 11)
    return s

def tempa(t):
    s = Seni(5, 4, t); z, y = s.alas(tg=0, r="stone", tepi=4); h = 32
    k = dict(kulit="stone", bawah="stone", tiang="wood")
    s.selatan(-33, 33, -46, z, z + h, dinding("ppp", **k)); s.timur(33, -58, -20, z, z + h, dinding("wp", **k)); s.selatan(10, 33, -20, z, z + h, dinding("w", **k)); s.timur(10, -46, -20, z, z + h, dinding("pp", **k))
    s.kotak(-30, -8, -46, -32, z, z + h + 6, balok("bata", 8, 4)); s.selatan(-28, -10, -31.6, z, z + 22, dinding("r", kulit="bata", tiang="bata", bawah="bata")); s.cahaya(-18, -24, z + 9, 86)
    for a in (-32, 9): s.tabung(a, -18, 2, z, z + h, "wood")
    s.genteng(-38, 38, -62, -12, z + h - 2, 23, ["volcano", "bata", "merah"][t - 1], naik=2 + t * 2)
    for a, q in ((-19, 34), (22, 26), (2, 44))[:t]:
        c = z + h + 6 + q
        s.kotak(a - 6, a + 6, -50, -38, z + h, c, balok("stone", 7, 4), polos("black", 1)); s.kotak(a - 7.5, a + 7.5, -51.5, -36.5, c - 5, c, balok("bata", 6, 5), polos("lava", 3)); s.bola(a, -44, c, 3.6, "fire", .8, .5); s.cahaya(a, -44, c, 40) 
    s.tabung(-3, -14, 3.4, z, z + 6, "bark"); s.kotak(-10, 4, -17, -11, z + 6, z + 10, polos("metal", 3), polos("metal", 5)); s.garis((-13, -14, z + 9), (-10, -14, z + 9), "metal", 4, 2); s.garis((-7, -14, z + 11), (3, -14, z + 11), "lava", 4, 1.6)      # landasan dan bilah membara
    s.garis((2, -11, z), (6, -13, z + 9), "wood", 4, 1.2); s.kotak(4, 9, -14, -11, z + 8, z + 12, polos("metal", 3), polos("metal", 4))
    s.tong(-14, -8, 0, 3.4, 8, "water"); s.rak_senjata(12, 32, -9, 0, 17)
    x, b = -29, -10; s.karang(x, b, 6 + t, 0, tinggi=.7); s.pedang(x, b + 2, 3, [30, 42, 56][t - 1], 2 + t * .7, "metal" if t < 3 else "ice")      # pedang yang tidak bisa dicabut siapa pun
    if t == 3: s.cahaya(x, b, 30, 50); s.kristal(-20, -4, 0, 2, 8, "lava")
    return s

def tenun(t):
    s = Seni(5, 3, t); z, y = s.alas(tg=0, m=2, tepi=15); w = ["cloth_r", "gold", "teal", "blue", "purple", "peach", "white"]
    if t < 3: s.ruang(-33, 33, -44, -21, z, 27, "wdw", "w", tiang="wood"); s.pelana(-37, 37, -47, -16, z + 26, 21, ["jerami", "ungu"][t - 1], ["jerami", "genteng"][t - 1])
    if t > 1 : s.lentera(-13, -15, z + 17); s.lentera(13, -15, z + 17)
    if t == 3: s.susun(32, -44, -22, z, [27, 17], "ungu", ["wdw", "www"], "w", sx=8, sy=3, ha=12, hp=20, lb=5)
    q = [27, 31, 35][t - 1]      # bingkai jemur: kain panjang aneka warna
    for i, a in enumerate(np.linspace(-37, 25, 4 + t)): 
        b = 52 / (3 + t) * .92
        s.kain(a, a + b, -5 - (i % 2) * 5, 5 + (i * 5) % 8, q - (i % 2) * 2, w[i % 7], .8)
    for d in (-5, -10): s.garis((-39, d, q - (d == -10) * 2), (38, d, q - (d == -10) * 2), "wood", 4, 1.6)
    for a in (-38, 37): s.garis((a, -2, 0), (a, -6, q + 3), "wood", 3, 1.8); s.garis((a, -13, 0), (a, -9, q + 1), "wood", 3, 1.8)
    for a, c in ((-30, "cloth_r"), (-24, "gold"), (30, "blue")): s.putar(a, -2.5, 0, [(0, 2.6), (1, 1.6), (5, 1.6), (6, 2.6)], "wood", lambda cc, th, zz, k, c=c: np.where(((zz > 1) & (zz < 5))[..., None], R[c][k], cc))      # gelendong
    s.putar(19, -3, 0, [(0, 3), (4, 3.6)], "jerami"); s.bola(18, -3, 5, 1.8, "peach"); s.bola(21, -3, 5, 1.6, "teal")
    return s


# ---------- latihan ----------
def meditasi(t):
    s = Seni(4, 4, t); r = 29; cy = -32
    for i in range(t + 1): s.putar(0, cy, i * 3, [(0, r - i * 2.5), (3, r - i * 2.5)], s.batu)
    z = 3 * t + 3; q = 22 - t * 1.2
    s.cakram(0, cy, z + .2, q, "stone", f=lambda a, b, u: np.where(((np.abs(u - q + 3) < .8) | (np.abs(u - 8) < .7))[..., None], R["gold"][3], R["marmer" if t == 3 else "path"][np.where((np.floor(np.arctan2(b, a) / TAU * 16) + np.floor(u / 6)) % 2 == 0, 4, 3)]))
    s.undak(-6, 6, cy + r - (t + 1) * 2 + 1, z)
    n = 6; h = 27 + t
    for i in range(n): th = i / n * TAU + .5; s.tabung(q * np.cos(th), cy + q * np.sin(th), 1.7, z, z + h, s.tiang)
    s.putar(0, cy, z, [(0, 5), (2.4, 5.4), (3, 4)], "cloth_r"); s.kerucut(0, cy, 28, z + h - 2, 20, "biru", naik=t * 1.5, puncak=t == 1)
    zz = z + h + 9
    if t > 1: s.tabung(0, cy, 11, zz, zz + 11, s.tiang); s.kerucut(0, cy, 19, zz + 9, 17, "biru", naik=t * 1.5, puncak=t == 2); zz += 24
    if t == 3:      # manik qi yang mengorbit
        s.bola(0, cy, zz + 8, 4.4, "qi", 1, .8); s.cincin(0, cy, zz + 8, 9, 1.2, "gold", "miring"); s.cahaya(0, cy, zz + 8, 60)
        for a in (-1, 1): s.tiang_qi(a * 27, -4, 0, 9)
    s.putar(15, -7, 0, [(0, 2), (3, 3.2), (5, 2.6)], "perunggu"); 
    for a in (-1, .4, 1.6): s.garis((15 + a, -7, 5), (15 + a, -7, 10), "cloth_r", 3, .6)
    s.cahaya(0, cy + 10, z + 10, 56)
    s.karang(-24, -6, 4, 0); s.daun(-20, -4, 1.5, 2.6, "bamboo")
    return s

def arena(t):
    s = Seni(8, 6, t, .9); z = 3 + t * 2
    s.kotak(-54, 54, -84, -14, 0, z, balok(s.batu if t < 3 else "stone", 12, 4), lambda a, b, w, h: (R[s.batu][np.where((a < 2) | (b < 2) | (a >= w - 2) | (b >= h - 2), 5, np.where((a % 12 == 0) | (b % 12 == 0), 2, np.where(acak(a // 12, b // 12) > .7, 4, 3)))], None))
    c = -49; r = 25      # taiji
    def tj(a, b, q):
        yin = (((a > 0) | (np.hypot(a, b + r / 2) < r / 2)) & ~(np.hypot(a, b - r / 2) < r / 2)); k = np.where(yin[..., None], R["arang"][2], R["marmer"][4])
        k = np.where((np.hypot(a, b + r / 2) < 3.4)[..., None], R["marmer"][4], k); k = np.where((np.hypot(a, b - r / 2) < 3.4)[..., None], R["arang"][2], k)
        return np.where((q > r)[..., None], R["gold" if t > 1 else "cloth_r"][3], k)
    s.cakram(0, c, z + .3, r + 2, "stone", f=tj); s.undak(-9, 9, -14, z)
    for a in (-56, 56):
        for b in (-86, -12): s.kotak(a - 3.5, a + 3.5, b - 3.5, b + 3.5, 0, z + 9, balok("stone", 5, 4), polos("stone", 5)); (s.panji(a - (0 if a < 0 else 6), b, z + 9, 24 + t * 5, "merah" if a < 0 else "biru", 9, 15 + t * 2) if b < -50 or t > 1 else s.bola(a, b, z + 11, 2.6, "stone"))
    if t > 1: s.pagar(-54, 54, -84, -16, z, "redwood" if t == 3 else "wood", 7, "ut" )
    if t > 1:      # genderang perang
        s.kotak(-8, 8, -93, -87, 0, z + 5, papan("wood")); g = z + 14; 
        for d in np.arange(-4, 2.1, .6): s.cincin(0, -88 + d, g, 4.6, 9.4, "cloth_r", hias=lambda th, u, k: np.minimum(k, 3) + (np.sin(th * 16) > .8))
        s.cincin(0, -85.6, g, 3.6, 7.4, "plaster"); s.cincin(0, -85.4, g, 2, 1, "cloth_r")
    for a in (-38, 38)[:1 + (t > 1)]:      # boneka latih
        b = -26; s.tabung(a, b, 1.6, z, z + 20, "wood"); s.putar(a, b, z + 7, [(0, 3.4), (5, 4), (10, 3.2)], "jerami"); s.bola(a, b, z + 21, 3, "jerami"); s.garis((a - 7, b, z + 14), (a + 7, b, z + 14), "wood", 4, 1.7); s.garis((a - 1.5, b + 3.4, z + 12), (a + 1.5, b + 3.4, z + 12), "cloth_r", 4, 1.4)
    s.rak_senjata(-47, -22, -4, 0, 16); s.tong(24, -5, 0, 3, 7); s.bangku(42, -4, 0, 18, "wood")
    if t == 3:
        for a in (-1, 1): s.tiang_qi(a * 16, -7, 0, 12)
        for a in (-44, 44): s.cahaya(a, -80, 20)
    return s

def pustaka(t):
    s = Seni(5, 4, t); z, y = s.alas(tg=11); q = [[30, 22], [30, 20, 18], [30, 20, 17, 15, 13]][t - 1]; r = "nila"
    s.susun(30, -60, -19, z, q, r, ["wdw", "ww", "ww", "w", "w"], sx=[6, 5, 3.6][t - 1], sy=[5, 4, 3.2][t - 1], ha=11, hp=22 + t * 2, lb=6, kulit="plaster")
    s.selatan(-28, -10, -18.6, z + 5, z + 26, rak_buku); s.selatan(10, 28, -18.6, z + 5, z + 26, rak_buku); s.timur(30.4, -54, -26, z + 5, z + 26, rak_buku)
    for a in (-30, -9, 9, 30): s.tabung(a, -16, 1.6, z, z + 29, s.tiang)
    plakat(s, 0, -11, z + 30, 18, 9)
    g = 0
    for i, c in enumerate(("cloth_r", "blue", "teal", "gold", "purple")[:2 + t]): s.kotak(-34 + (i % 2), -25 + (i % 2), -9, -3, g, g + 2.4, polos(c, 3), polos(c, 4)); s.selatan(-33 + (i % 2), -26 + (i % 2), -2.9, g + .6, g + 1.8, polos("plaster", 4)); g += 2.4
    s.meja(24, -2, 0, 14, 7, 7); s.garis((18, -5, 7.8), (25, -4, 7.8), "plaster", 4, 2.6); s.garis((18, -5, 8.4), (18.2, -2.5, 8.4), "cloth_r", 3, 1.4); s.tabung(29, -4, .6, 7, 11, "bone"); s.bola(29, -4, 12, 1, "fire")
    if t > 1: s.lentera(-15, -12, z + 17); s.lentera(15, -12, z + 17)
    if t == 3: s.tiang_qi(-15, -4, 0, 10); s.tiang_qi(10, -4, 0, 10)
    return s

def urat(t):
    s = Seni(4, 4, t); cy = -32
    for i in range(1 + t): s.putar(0, cy, i * 4, [(0, 30 - i * 5), (4, 30 - i * 5)], "stone" if t < 3 else "marmer")
    z = 4 + 4 * t; q = 30 - t * 5
    s.cakram(0, cy, z + .2, q, "stone", f=lambda a, b, u: np.where((np.abs(np.sin(np.arctan2(b, a) * 3 + u * .5)) < .24)[..., None], R["qi"][5], np.where((np.abs(u - q + 2) < .8)[..., None], R["gold"][4], R["stone"][3])))
    th = np.linspace(-.6, np.pi, 260); 
    for i in range(1 + t): 
        m = np.sin(th * 14 + i) > .1; s.add(30.2 * np.cos(th) * (1 - i / 6), cy + 30.2 * np.sin(th) * (1 - i / 6), 2 + i * 4 + np.sin(th * 28 + i), R["qi"][5], m)
    s.undak(-5, 5, cy + 30 - t * 5, z)
    H = [30, 46, 66][t - 1]
    s.kristal(0, cy, z, 5 + t * 1.6, H, "qi")
    for i in range(4 + t): a = i / (4 + t) * TAU + .4; s.kristal(np.cos(a) * (8 + t), cy + np.sin(a) * (7 + t), z, 2.4 + t * .6, H * (.36 + .22 * acak(i, 9)), "qi" if i % 3 else "crystal", .3 * np.cos(a), .2 * np.sin(a))
    s.cahaya(0, cy + 6, z + H * .4, 96); s.cahaya(0, cy, z + H * .85, 60)
    for a, b in ((-25, -9), (25, -9), (-25, -56), (25, -56)):
        s.kotak(a - 3, a + 3, b - 3, b + 3, 0, 14 + t * 5, balok("stone" if t < 3 else "marmer", 6, 6), polos("gold", 4)); s.selatan(a - 1, a + 1, b + 3.2, 3, 11 + t * 5, lambda p, q, w, h: (R["qi"][5], q % 4 < 2.6)); s.bola(a, b, 17 + t * 5, 2.4, "qi", 1, .6)
        if t == 3: s.garis((a, b, 31), (a * .2, cy + (b - cy) * .2, z + H * .5), "qi", 4, .6)
    if t > 1: s.cincin(0, cy, z + H * .6, 16 + t * 2, 1.6, "gold", "miring")
    s.putar(12, -4, 0, [(0, 2), (3, 3)], "perunggu")
    return s

def petir(t):
    s = Seni(5, 5, t, .7); cy = -40; b = "arang"
    for i in range(1 + t): s.putar(0, cy, i * 4, [(0, 37 - i * 6), (4, 37 - i * 6)], b)
    z = 4 + 4 * t; q = 37 - t * 6
    s.cakram(0, cy, z + .2, q, b, f=lambda a, d, u: np.where((np.abs(d - 5 * np.sin(np.floor(a / 5) * 2.4 + a * .9)) < 1)[..., None], R["bolt"][4], np.where(((np.abs(u - q + 3) < .9) | (np.abs(u - 9) < .8))[..., None], R["perunggu"][4], R[b][np.where(acak(a // 4 + 20, d // 4 + 20) > .7, 1, 3)])))
    s.undak(-6, 6, cy + q, z, b)
    H = [58, 78, 98][t - 1]
    s.putar(0, cy, z, [(0, 7), (4, 5), (8, 3), (H * .8, 2), (H, 1.2)], "perunggu")      # tonggak penangkap petir
    for j in range(2 + t): s.cincin(0, cy, z + 14 + j * (H - 24) / (2 + t), 6.5 - j * .8, 1.6, "gold", "xy")
    s.kristal(0, cy, z + H - 2, 3 + t * .6, 14, "bolt"); s.cahaya(0, cy, z + H + 4, 80)
    p = np.array([0, cy, z + H + 11.]); 
    n = 4 + t * 2
    for i in range(n):
        a = i / n * TAU + (.4 if n != 8 else .2); x, y = 31 * np.cos(a), cy + 31 * np.sin(a); h = 24 + t * 6
        s.kotak(x - 3, x + 3, y - 3, y + 3, 0, 5, polos(b, 3), polos(b, 4)); s.tabung(x, y, 1.6, 5, h, "metal"); s.putar(x, y, h, [(0, 3), (2, 1.6), (4, 2.4), (6, 1), (11, .3)], "gold" if t > 1 else "metal")
        if t > 1 or i % 2: m = (x * .55 + 2, cy + (y - cy) * .55, z + H * .42); s.garis((x, y, h + 9), (x * .75 - 3, cy + (y - cy) * .75, h + 4), "bolt", 4, .9); s.garis((x * .75 - 3, cy + (y - cy) * .75, h + 4), m, "bolt", 4, .9); s.garis(m, (0, cy, z + H * .66), "bolt", 4, .9)
    if t == 3: s.cincin(0, cy, z + H * .8, 15, 1.6, "bolt", "miring"); s.cincin(0, cy, z + H * .5, 21, 1.4, "gold", "miring")
    return s


# ---------- dagang ----------
def lapak(s, x, y, w, d, z, ramp, isi, h=22):
    for a in (x - w / 2 + 1, x + w / 2 - 1):
        for b in (y - d + 1, y - 1): s.tabung(a, b, 1, z, z + h, "wood")
    s.kotak(x - w / 2 + 1, x + w / 2 - 1, y - d + 4, y - 1, z, z + 9, papan("wood"), papan("wood")); s.selatan(x - w / 2 + 1, x + w / 2 - 1, y - .8, z + 4, z + 9, lambda a, b, W, H: (R[ramp][3 + (a % 4 < 2)], b > (a % 4 < 1)))
    for i, a in enumerate(np.arange(x - w / 2 + 4, x + w / 2 - 2, 4.2)):
        for b in (y - 4, y - 8): s.bola(a, b, z + 10.4, 1.8, isi[(i + (b < y - 5)) % len(isi)], .9)
    s.atap(x - w / 2 - 2, x + w / 2 + 2, y - d - 2, y + 3, z + h - 2, 9, d / 2 + 1, ramp, 0, "kain", None, 4); s.cahaya(x, y, z + 14, 40)

def pasar(t):
    s = Seni(8, 4, t); s.kotak(-62, 62, -62, -2, 0, 2, polos("path", 3), pasir if t == 1 else ubin(s.batu))
    if t == 1:
        s.pelana(-60, -14, -61, -34, 28, 16, "bata"); s.ruang(-57, -18, -58, -38, 2, 26, "wd", "w"); s.pelana(-6, 60, -61, -34, 26, 15, "jerami", "jerami"); s.ruang(-2, 56, -58, -38, 2, 24, "wdw", "w")
    else:
        s.susun(56, -59, -39, 2, [27, 17] if t == 2 else [27, 18, 15], "bata" if t == 2 else "merah", ["wdwwwdw", "wwwwww", "www"], "w", sx=10, sy=2.5, ha=11, hp=18, lb=5, tiang="redwood")
    for x, w, c, isi in ((-44, 27, "cloth_r", ("cloth_r", "gold", "fire")), (-10 + 26, 24, "blue", ("crystal", "teal", "snow")), (45, 25, "teal", ("bamboo", "peach", "padi"))): lapak(s, x, -12, w, 14, 2, c, isi)
    for a in (-19, 0): s.kotak(a - 1.6, a + 1.6, -14, -10, 0, 40 + t * 2, polos("redwood", 3), polos("redwood", 5))      # gapura
    h = 40 + t * 2; s.kotak(-23, 4, -13.4, -10.6, h - 7, h - 4, polos("redwood", 3)); s.genteng(-27, 8, -18, -6, h - 1, 9 + t, "gold" if t == 3 else "bata", naik=4 + t); plakat(s, -9.5, -9.5, h - 13, 17, 8, "cloth_r"); s.lentera(-15, -9, h - 24); s.lentera(-4, -9, h - 24)
    s.tong(-28, -5, 0, 3, 7, "water"); s.karung(-60, -4, 0, 3.2); s.peti(-54, -1, 0, 9, 6, 5, "wood", "bamboo"); s.peti(30.5, -2, 0, 8, 6, 6); s.guci(60, -5, 0, 2.6, 7, "volcano"); s.putar(8, -3, 0, [(0, 2.4), (3, 3.4)], "jerami"); s.bola(8, -3, 4, 2.4, "cloth_r", .6)
    if t > 1:
        s.garis((-62, -24, 41), (62, -24, 41), "jerami", 3, .6)
        for i, a in enumerate(np.arange(-55, 60, 14)): (s.lentera(a, -24, 37, ("cloth_r", "gold")[i % 2]) if t == 3 or i % 2 else s.kain(a - 3, a + 3, -24, 33, 40, ("gold", "teal", "peach")[i % 3], 1))
    return s

def inap(t):
    s = Seni(5, 4, t); z, y = s.alas(tg=11, tepi=13); w = s.tiang; n = t + 1
    for i in range(n):
        q = z + i * 26
        s.ruang(-30, 30, -58, -26, q, 26, "wdw" if i == 0 else "www", "ww", kulit="wood" if t == 1 else "plaster")
        if i:
            s.kotak(-33, 33, -60, -18, q - 2, q, papan("wood"), papan("wood")); s.pagar(-33, 33, -60, -18, q, w, 7)
            for a in (-24, -8, 8, 24): s.lentera(a, -17, q - 10)
    for a in (-32, -11, 11, 32): s.tabung(a, -19, 1.5, z, z + n * 26, w)
    s.genteng(-39, 39, -63, -12, z + n * 26 - 2, 26, "merah" if t > 1 else "volcano", 20)
    s.tabung(-36, -6, 1.4, 0, 46 + t * 6, "wood"); s.garis((-37, -6, 44 + t * 6), (-24, -6, 44 + t * 6), "wood", 4, 1.4)      # panji arak
    s.kain(-34, -25, -5.6, 22 + t * 4, 43 + t * 6, "gold", .7, 4); s.selatan(-32, -27, -4.4, 26 + t * 4, 39 + t * 6, lambda a, b, W, H: (R["cloth_r"][2], ((a + b) % 3 < 2) & (b % 6 < 4)))
    s.kuda(23, -5, 0, "brown"); s.garis((14, -6, 0), (14, -6, 11), "wood", 3, 1.8); s.garis((14, -6, 9), (33, -5, 14), "jerami", 3, .6)
    for a, c in ((-19, 0), (-13, 0), (-16, 5.6)): s.guci(a, -5, c, 2.8, 7, "volcano")
    if t == 3: s.tiang_qi(-28, -11, 0, 9)
    return s

def kedai(t):
    s = Seni(4, 3, t); z, y = s.alas(tg=0, m=1, tepi=4, r="wood" if t == 1 else None); w = "wood"
    s.ruang(-26, 26, -45, -25, z, 25, "wdw", "w", tiang=w)
    r = ["jerami", "teal", "giok"][t - 1]; g = ["jerami", "genteng", "genteng"][t - 1]
    if t < 3: s.genteng(-31, 31, -47, -14, z + 24, 17, r, gaya=g); q = z + 38
    else: s.genteng(-31, 31, -47, -14, z + 24, 11, r); s.ruang(-17, 17, -42, -24, z + 30, 15, "www", "w"); s.genteng(-24, 24, -47, -18, z + 43, 16, r); q = z + 56
    for a in (-25, 25): s.tabung(a, -17, 1.4, z, z + 24, w)
    x, b, u = 0, -31, .85 + t * .12      # teko raksasa di atap
    s.putar(x, b, q - 2, [(0, 5 * u), (3 * u, 9 * u), (8 * u, 10 * u), (13 * u, 7 * u), (15 * u, 5 * u), (17 * u, 3 * u)], "volcano" if t < 3 else "gold"); c = "volcano" if t < 3 else "gold"
    s.bola(x, b, q + 16.5 * u, 2 * u, c); s.garis((x + 8 * u, b, q + 5 * u), (x + 16 * u, b, q + 14 * u), c, 3, 3.4 * u); s.cincin(x - 10 * u, b, q + 6 * u, 5 * u, 2.2 * u, c) 
    s.meja(-17, -5, z, 13, 8, 6); s.putar(-17, -9, z + 6, [(0, 1.4), (1.6, 2), (3, .8)], "volcano"); s.bola(-21, -8, z + 6.6, .9, "white"); s.bola(-13, -8, z + 6.6, .9, "white")
    for a in (-27, -8): s.putar(a, -7, z, [(0, 2), (4, 1.8)], w)
    s.meja(17, -5, z, 12, 8, 6); s.tabung(17, -9, .9, z + 5, z + 21, w); s.kerucut(17, -9, 11, z + 19, 7, "cloth_r", 10, 0, False); s.bola(20, -7, z + 6.6, .9, "white")
    if t > 1: s.lentera(-9, -14, z + 14)
    if t == 3: s.lentera(27, -14, z + 14); s.lentera(-28, -14, z + 14)
    s.kain(-6, 6, -24, z + 14, z + 23, "blue", .9)
    return s

def dermaga(t):
    s = Seni(6, 4, t); z = 10 
    for a in np.linspace(-43, 43, 5):
        for b in (-26, -3): s.tabung(a, b, 1.8, 0, z, "bark")
    s.kotak(-46, 46, -28, -1, z, z + 3, papan("wood"), lambda a, b, w, h: papan("wood", True)(a, b, w, h)); z += 3
    for a in (-45, 45): s.tabung(a, -2, 1.5, z, z + 8, "wood"); s.bola(a, -2, z + 9, 1.8, "gold" if t > 1 else "wood")
    s.garis((-45, -2, z + 6), (-14, -2, z + 5), "jerami", 3, .8); s.garis((14, -2, z + 5), (45, -2, z + 6), "jerami", 3, .8)
    for a, r in ((-36, 7), (-20, 8), (-2, 9), (16, 8), (33, 7), (40, 5)): s.awan(a, -46, 5, r, 3)      # laut awan
    L = 36 + t * 2.5; cy = -43; zz = 20      # kapal awan
    a, b = np.meshgrid(np.arange(-L, L, .35), np.linspace(-1, 1, 70)); q = a / L; lb = 11 * np.sqrt(np.clip(1 - np.abs(q) ** 3.2, 0, 1)); top = 13 + 13 * np.abs(q) ** 2.6
    for v in np.arange(0, 1.001, .025): 
        w = 3 - int(v * 8) % 2
        s.add(a, cy + b * lb * np.sqrt(v * .95 + .05), zz - 11 + top * v + 2 * q * q, R["bark" if t == 1 else "redwood"][w], np.abs(b) > .9)
    s.add(a, cy + b * lb, zz - 11 + top * .82 + 2 * q * q, R["wood"][np.where(np.floor(b * lb) % 4 == 0, 2, 4)])
    s.add(a, cy + b * lb, zz - 10 + top + 2 * q * q, R["gold"][4], np.abs(b) > .95)
    for k, x in enumerate((-16, 12)):      # layar berusuk
        h = 48 + t * 9 - k * 6; s.tabung(x, cy, 1.5, zz + 2, zz + h, "wood"); n = 14 + t
        s.selatan(x - n + 3, x + n - 2, cy + 2, zz + 13, zz + h - 2, lambda a, b, w, h, c=("plaster", "cloth_r", "gold")[t - 1]: (np.where((b % 9 < 1)[..., None], R["wood"][2], R[c][np.where(b % 9 > 6, 3, 4)]), a > (b / h) ** 2 * w * .35))
        s.panji(x, cy, zz + h, 8, "cloth_r", 7, 5, False)
    if t > 1: s.ruang(-L + 7, -L + 24, cy - 6, cy + 6, zz + 6, 13, "ww", "w"); s.genteng(-L + 3, -L + 28, cy - 10, cy + 10, zz + 18, 10, "roof", naik=4)
    s.lentera(L - 4, cy + 3, zz + 20)
    if t == 3: s.garis((L - 2, cy, zz + 15), (L + 4, cy, zz + 27), "gold", 4, 3); s.bola(L + 3, cy, zz + 29, 3.6, "gold"); s.kristal(0, cy + 11, zz - 6, 2.6, 8, "qi")
    s.peti(-30, -10, z, 11, 8, 8); s.peti(-19, -8, z, 9, 7, 6, "bark", "teh"); s.peti(-29, -11, z + 8, 7, 6, 5, "redwood"); s.tong(32, -10, z); s.tong(39, -9, z, 3, 7, "padi"); s.karung(25, -8, z, 3.4)
    s.garis((4, -26, z), (4, -34, zz + 1), "wood", 4, 5)
    return s


# ---------- pertahanan ----------
def gerbang(t):
    s = Seni(8, 1, t); y0, y1 = -14, -3; h = [22, 28, 34][t - 1]; m = ["wood", "stone", "marmer"][t - 1]
    mat = papan("bark", True) if t == 1 else balok("stone" if t == 2 else "marmer", 11, 5)
    for x0, x1 in ((-63, -22), (22, 63)):
        s.kotak(x0, x1, y0 + 1, y1, 0, h, mat, ubin("stone") if t > 1 else papan("wood"))
        if t == 1:
            for a in np.arange(x0 + 2, x1 - 1, 5): s.putar(a, y1 - 2, h - 4, [(0, 2.4), (6, 2.3), (12, .3)], "bark")
            s.garis((x0, y1 + .6, h - 7), (x1, y1 + .6, h - 7), "wood", 4, 2)
        else:
            for a in np.arange(x0 + 1, x1 - 4, 8): s.kotak(a, a + 5, y1 - 3, y1, h, h + 6, mat)
            s.selatan(x0, x1, y1 + .3, h - 4, h - 2, polos("gold" if t == 3 else "path", 4))
        a = (x0 + x1) / 2
        if t > 1: s.kain(a - 5, a + 5, y1 + 1, h - 21 + (t == 3) * -4, h - 3, "blue" if t == 2 else "merah", .8); s.cincin(a, y1 + 2.2, h - 13, 2.6, 1.2, "gold")
        else: s.kain(a - 4, a + 4, y1 + 1.5, 5, 15, "blue", .9)
    H = h + 12
    s.kotak(-23, 23, y0, y1 + 1, 0, H, mat if t > 1 else balok("path", 11, 5), papan("wood"))
    r = 11
    a, b = np.meshgrid(np.arange(-r, r, .4), np.arange(0, 28, .4)); q = np.where(b < 17, np.abs(a), np.hypot(a, b - 17)); c = np.where((np.abs(a) < .6)[..., None], R["black"][0], R["redwood"][np.where(np.floor(np.abs(a)) % 5 == 0, 2, 3)]); c = np.where(((np.floor(np.abs(a)) % 4 == 2) & (np.floor(b) % 5 == 2))[..., None], R["gold"][4], c)
    s.add(a, y1 + 1.3, b, np.where((q > r - 1.8)[..., None], R["stone"][5], c), q < r)
    for a in (-3, 3): s.cincin(a, y1 + 2, 11, 1.8, 1, "gold")
    z = H; u = s.tiang
    s.ruang(-21, 21, y0 + 1, y1 - 1, z, 15, "www", "w", tiang=u); s.genteng(-28, 28, y0 - 1, y1 + 3, z + 13, [15, 9, 9][t - 1], "roof", 10, naik=2 + t * 2, ujung="gold")
    if t > 1: s.ruang(-14, 14, y0 + 2, y1 - 2, z + 19, 11, "ww", "w"); s.genteng(-21, 21, y0 - 1, y1 + 3, z + 28, 14 if t == 2 else 8, "roof", 10); 
    if t == 3: s.ruang(-8, 8, y0 + 3, y1 - 3, z + 34, 9, "w", "w"); s.genteng(-14, 14, y0 - 1, y1 + 3, z + 41, 14, "roof", 9)
    plakat(s, 0, y1 + 2.4, H - 9, 24, 9)
    for a in (-17, 17): s.lentera(a, y1 + 2.6, H - 15)
    if t > 1:
        for a in (-59, 59): s.kotak(a - 5, a + 5, y0, y1 + 1, 0, h + 12, mat); s.genteng(a - 7.5, a + 7, y0 - 1, y1 + 3, h + 11, 11, "roof", 7, naik=3, ujung=None); s.selatan(a - 1.5, a + 1.5, y1 + 1.3, h, h + 6, polos("gold", 4))
    return s

def menara(t):
    s = Seni(3, 3, t); cy = -25
    if t == 1:
        H = 50
        for a in (-1, 1):
            for b in (-1, 1): s.garis((a * 17, cy + b * 16, 0), (a * 11, cy + b * 11, H), "wood", 3, 2.6)
        for q in (2, 24): 
            u, v = 17 - q * .12, 17 - (q + 20) * .12
            s.garis((-u, cy + u, q), (v, cy + v, q + 20), "wood", 4, 1.5); s.garis((u, cy + u, q), (-v, cy + v, q + 20), "wood", 3, 1.5); s.garis((-v, cy + v, q + 20), (v, cy + v, q + 20), "wood", 4, 1.6); s.garis((u, cy + u, q), (v, cy - v, q + 20), "wood", 2, 1.5); s.garis((v, cy + v, q + 20), (v, cy - v, q + 20), "wood", 2, 1.5)
        for q in np.arange(2, H, 4): s.garis((-3, cy + 15.5 - q * .1, q), (3, cy + 15.5 - q * .1, q), "wood", 5, 1)
        for a in (-3.4, 3.4): s.garis((a, cy + 15.6, 0), (a, cy + 11, H), "wood", 4, 1)
        q0, r = H, "jerami"
    else:
        H = [0, 54, 74][t - 1]; m = "stone" if t == 2 else "marmer"
        s.kotak(-21, 21, cy - 20, cy + 20, 0, 5, balok(m))
        for i in range(H - 5):
            u = 17.5 - i * [0, .09, .07][t - 1]; f = lambda a, b, w, h, i=i: (balok(m, 9, 5)(a, b + i, w, 99)[0], None)
            s.selatan(-u, u, cy + u, 5 + i, 6 + i, f); s.timur(u, cy - u, cy + u, 5 + i, 6 + i, f)
        s.selatan(-5, 5, cy + 18, 5, 22, dinding("d", tiang="redwood")) ; s.undak(-5, 5, cy + 20, 5)
        for q in (30, 48, 62)[:t]: s.selatan(-2, 2, cy + 17, q, q + 8, lambda a, b, w, h: (np.where(((a > 0) & (a < 3))[..., None], R["gold"][4], R["wood"][1]), None)); s.cahaya(0, cy + 18, q + 3, 36)
        q0, r = H, "biru"
    s.kotak(-18, 18, cy - 17, cy + 17, q0, q0 + 3, papan("wood"), papan("wood")); s.pagar(-18, 18, cy - 17, cy + 17, q0 + 3, s.tiang, 8, "stu")
    for a in (-14, 14):
        for b in (-13, 13): s.tabung(a, cy + b, 1.3, q0 + 3, q0 + 24, s.tiang)
    if t > 1: s.ruang(-10, 10, cy - 10, cy + 8, q0 + 3, 20, "w", "w")
    s.garis((-6, cy + 15, q0 + 14), (6, cy + 16, q0 + 17), "metal", 3, 2) if t == 1 else s.lentera(0, cy + 15, q0 + 15)
    s.bola(10, cy + 6, q0 + 18, 3, "perunggu", 1.1)      # kentongan
    if t < 3: s.genteng(-23, 23, cy - 22, cy + 22, q0 + 22, 20, r, gaya="jerami" if t == 1 else "genteng", ujung="gold" if t > 1 else "wood")
    else: s.genteng(-23, 23, cy - 22, cy + 22, q0 + 22, 11, r); s.ruang(-11, 11, cy - 11, cy + 11, q0 + 30, 11, "w", "w"); s.genteng(-18, 18, cy - 18, cy + 18, q0 + 39, 20, r)
    z = q0 + [42, 42, 64][t - 1]; s.panji(1, cy, z, 14, "cloth_r", 10, 7, False)
    s.karung(-19, -3, 0, 3); s.garis((15, -4, 0), (18, -7, 14), "wood", 4, 1); s.garis((18, -4, 0), (18.5, -7, 14), "wood", 3, 1); s.tong(20, -3, 0, 2.6, 6)
    return s

def formasi(t):
    s = Seni(4, 4, t); cy = -32; m = "stone" if t < 3 else "marmer"
    s.putar(0, cy, 0, [(0, 30), (4, 30)], m); s.putar(0, cy, 4, [(0, 24), (3, 24)], m); z = 7
    def pola(a, b, u):
        th = np.arctan2(b, a); k = R["arang"][np.where(acak(a // 5 + 9, b // 5 + 9) > .7, 3, 2)]
        g = (np.abs(u - 22) < .8) | (np.abs(u - 14) < .8) | ((u > 14) & (u < 22) & (np.abs(np.sin(th * 4)) * u < 1.1)); r = (u > 15.5) & (u < 20.5) & (np.abs(np.sin(th * 4 + np.pi / 2)) * u < 5) & (np.floor(u) % 2 == 0)
        return np.where(g[..., None], R["gold"][4], np.where(r[..., None], R["qi"][5], np.where((u < 6)[..., None], R["qi"][4], k)))
    s.cakram(0, cy, z + .3, 24, m, f=pola); s.undak(-5, 5, cy + 24, 7, m)
    n = [4, 6, 8][t - 1]
    for i in range(n):
        a = i / n * TAU + (.785 if n == 4 else .52 if n == 6 else .39); x, y = 26 * np.cos(a), cy + 26 * np.sin(a); h = 18 + t * 5
        s.putar(x, y, 3, [(0, 3.4), (h * .8, 2.2), (h, .4)], "arang"); s.garis((x, y + 3, 8), (x, y + 2.6, h - 2), "qi", 4, 1.2); s.bola(x, y, h + 6, 2, "qi", 1, .7); s.cahaya(x, y, h + 4, 34)
    c = z + 26 + t * 4; q = 5 + t * 1.6
    s.garis((0, cy, z), (0, cy, c - q), "qi", 4, 2); s.bola(0, cy, c, q, "qi", 1, .9); s.cahaya(0, cy, c, 96)
    s.cincin(0, cy, c, q + 7, 2.2, "gold", "miring", lambda th, u, k: np.where(np.sin(th * 12) > .7, 1, k))
    if t > 1: s.cincin(0, cy, c, q + 11, 2, "gold", "xz", lambda th, u, k: np.where(np.sin(th * 14) > .7, 1, k))
    if t == 3: s.cincin(0, cy, c, q + 17, 1.8, "qi", "xy"); s.cincin(0, cy, z + 8, 20, 1.2, "qi", "xy")
    return s

def barak(t):
    s = Seni(7, 4, t); s.kotak(-55, 55, -62, -2, 0, 2, polos("path", 3), pasir); w = ["bark", "wood", "redwood"][t - 1]
    if t == 1: s.ruang(-50, 32, -58, -32, 2, 26, "wdpdw", "p", kulit="bark", tiang="wood", bawah="stone"); s.pelana(-54, 36, -61, -26, 27, 20, "arang", "papan", "bark")
    else: s.susun(44, -57, -32, 2, [28, 16] if t == 2 else [28, 17, 15], "arang", ["wdpdw", "wwww", "www"], "w", sx=9, sy=2, ha=11, hp=19, lb=6, kulit="stone", bawah="stone", langkan=False)
    for a in np.arange(-54, -20, 5): s.putar(a, -4, 0, [(0, 2.4), (13 + t * 2, 2.2), (19 + t * 2, .3)], "bark")      # pagar runcing
    for a in np.arange(26, 55, 5): s.putar(a, -4, 0, [(0, 2.4), (13 + t * 2, 2.2), (19 + t * 2, .3)], "bark")
    for x0, x1 in ((-56, -19), (24, 54)): s.garis((x0, -1.6, 9), (x1, -1.6, 9), "wood", 4, 1.6)
    for i, a in enumerate((-46, -34, 34, 46)[: 4 if t > 1 else 3]): s.cincin(a, -1, 9, 2, 4, "cloth_r" if i % 2 else "blue"); s.bola(a, -1, 9, 1.4, "gold")      # perisai
    s.rak_senjata(-12, 10, -22, 2, 16); x = 44
    for q in np.arange(-3, 3.1, .6): s.cincin(x, -22 + q, 17, 4.6, 9.2, "cloth_r", hias=lambda th, u, k: np.minimum(k, 3) + (np.sin(th * 16) > .8))      # genderang
    s.cincin(x, -18.4, 17, 3.6, 7.2, "plaster"); 
    for a in (-9, 9): s.garis((x + a, -20, 2), (x + a * .5, -22, 12), "wood", 3, 2)
    s.putar(-26, -16, 2, [(0, 3), (3, 4.6)], "metal"); s.bola(-26, -16, 6, 3.6, "fire", 1.3, .6); s.cahaya(-26, -16, 8, 60)
    for a in (-19, 24): s.kotak(a - 2, a + 2, -7, -3, 0, 24 + t * 3, papan(w, True), polos(w, 4)); s.panji(a - (8 if a > 0 else 0), -5, 24 + t * 3, 20, "merah", 9, 14)
    if t > 1: s.lentera(-14, -4, 17); s.lentera(18, -4, 17); s.garis((-19, -5, 25 + t * 2), (24, -5, 25 + t * 2), w, 4, 2.6)
    s.tong(14, -10, 2, 2.8, 7); s.peti(50, -36, 2, 9, 7, 7)
    return s


# ---------- kehidupan ----------
def klinik(t):
    s = Seni(5, 3, t); z, y = s.alas(tg=12, tepi=13); k = dict(kulit="snow", tiang=["wood", "teal", "teal"][t - 1], bawah="teal")
    if t == 1: s.ruang(-33, 33, -45, -20, z, 28, "wdw", "w", **k); s.genteng(-38, 38, -47, -13, z + 27, 22, "giok", 15)
    else: s.susun(33, -45, -21, z, [28, 16] if t == 2 else [28, 17, 14], "giok", ["wwdww", "www", "ww"], "w", sx=9, sy=2.6, ha=11, hp=18, lb=6, **k)
    for a in (-31, -10, 10, 31): s.tabung(a, -16, 1.4, z, z + 27, k["tiang"])
    labu(s, -21, -12, z + 11, .62, "volcano" if t == 1 else "gold"); s.garis((-21, -12, z + 24), (-21, -14, z + 29), "jerami", 4, .8)      # labu tabib
    s.kain(-8, 8, -15.4, z + 17, z + 26, "white", .8, 4); s.cincin(0, -14, z + 21.5, 1.4, 3.4, "teal")
    for a in (-7, 0, 7): s.garis((15 + a * .8, -13, z + 26), (15 + a * .8, -13, z + 21), "jerami", 3, .5); s.daun(15 + a * .8, -13, z + 19, 2, ("teh", "bamboo", "peach")[int(a) % 3], 1.3)
    s.meja(26, -4, 0, 16, 8, 5); s.kotak(18.5, 33.5, -11, -4.6, 5, 6.4, polos("white", 4), polos("white", 4)); s.bola(21, -8, 7.4, 1.8, "white", .7)      # ranjang tandu
    s.putar(-31, -5, 0, [(0, 2.4), (3, 3.4), (6, 2.6), (7, 3)], "volcano"); s.bola(-31, -3, 1, 1.8, "fire"); s.putar(-22, -4, 0, [(0, 2), (3, 3)], "jerami"); s.daun(-22, -4, 3.6, 2.2, "teh", .5)
    if t == 3: s.tiang_qi(-12, -4, 0, 10); s.tiang_qi(11, -4, 0, 10)
    return s

def leluhur(t):
    s = Seni(6, 4, t); z, y = s.alas(tg=16, r="stone", tepi=22); x = 38; h = 30 + t * 2; w = ["bark", "arang", "redwood"][t - 1]
    s.selatan(-x, x, -44, z, z + h, lambda a, b, W, H: (np.where(((b % 9 > 1) & (b % 9 < 7.6) & (a % 6 > 1) & (a % 6 < 5) & (b > 4) & (b < 30))[..., None], np.where(((a % 6 > 2) & (a % 6 < 4) & (b % 9 > 2) & (b % 9 < 7))[..., None], R["gold"][4], R["redwood"][2]), R["black"][1]), None))      # papan nama leluhur
    for i in range(3): s.kotak(-x + 6, x - 6, -43, -38 + i * -1.5, z, z + 4 - i * .1, papan("redwood"))
    s.timur(x, -59, -30, z, z + h, dinding("ww", kulit="stone", tiang=w, bawah=w))
    for a in np.arange(-30, 31, 7.5): s.tabung(a, -36, .8, z + 4, z + 8, "bone"); s.bola(a, -36, z + 9.4, 1.1, "fire", 1.4, 1)
    s.cahaya(-16, -30, z + 10, 60); s.cahaya(16, -30, z + 10, 60)
    for a in (-x, -13, 13, x): s.tabung(a, -29, 2.1, z, z + h, w)
    s.selatan(-x, x, -29, z + h - 7, z + h - 2, bersilang(w, "gold"))
    s.genteng(-45, 45, -62, -22, z + h - 2, 14 if t > 1 else 25, "arang", 19, ujung="gold" if t > 1 else "stone", naik=3 + 2 * t)
    if t > 1: s.ruang(-28, 28, -54, -34, z + h + 6, 13, "wwww", "w", tiang=w, kulit="stone"); s.genteng(-36, 36, -60, -26, z + h + 17, 22, "arang", 16)
    plakat(s, 0, -20.5, z + h - 9, 22, 9, "black")
    kuali(s, 0, -12, z, .62 + t * .06, isi="ash")      # pedupaan
    for a in (-3, 0, 3): s.garis((a, -12, z + 11), (a, -12, z + 18), "cloth_r", 3, .7); s.bola(a, -12, z + 18.6, .8, "fire") 
    for a in (-42, 41): s.cemara(a, -7, 30 + t * 4, 5.6)
    s.lampu_batu(-24, -5); s.lampu_batu(24, -5)
    if t == 3: s.panji(-35, -4, 0, 36, "white", 8, 22, True, "metal"); s.panji(29, -4, 0, 36, "white", 8, 22, True, "metal")
    return s

def sekolah(t):
    s = Seni(5, 4, t); s.kotak(-38, 38, -62, -2, 0, 2, polos("path", 3), rumput)
    if t == 1: s.ruang(-34, 14, -58, -36, 2, 26, "wdw", "w", tiang="wood"); s.pelana(-38, 18, -61, -31, 27, 19, "bata")
    else: s.susun(33, -58, -36, 2, [26, 17] if t == 2 else [26, 17, 15], "bata", ["wdwww", "wwww", "ww"], "w", sx=8, sy=2.5, ha=11, hp=18, lb=5, bawah="blue", tiang="wood" if t == 2 else "redwood")
    x = 27 if t == 1 else 0; b = 30 if t == 1 else [0, 67, 86][t - 1]      # lonceng kecil sekolah
    if t == 1:
        for a in (21, 33): s.tabung(a, -40, 1.3, 2, 34, "wood")
        s.pelana(17, 37, -46, -34, 33, 8, "bata"); s.garis((21, -40, 32), (33, -40, 32), "wood", 4, 1.6)
    if t == 1: s.putar(27, -40, 22, [(0, 4), (2, 3.2), (6, 2.4), (8, .8)], "gold")
    s.kotak(-34, -14, -28, -26.5, 9, 23, papan("wood")); s.selatan(-33, -15, -26.2, 10, 22, lambda a, b, w, h: (np.where(((b % 4 > 1) & (acak(a // 2, b // 4) > .45) & (a > 1) & (a < w - 3))[..., None], R["white"][4], R["pine"][2]), None))      # papan tulis penuh coretan
    for a in (-33, -15): s.garis((a, -26, 2), (a, -27, 10), "wood", 3, 1.4)
    for i, (a, q) in enumerate(((-28, -16), (-13, -16), (-28, -6), (-13, -6))): s.meja(a, q, 2, 9, 5, 4); s.garis((a - 2, q - 3, 6.6), (a + 2, q - 3, 6.6), ("plaster", "blue", "plaster", "cloth_r")[i], 4, 1.8)
    # ayunan
    for a in (10, 33): s.garis((a, -20, 2), (a + 1, -17, 24), "wood", 4, 1.8); s.garis((a + 1, -14, 2), (a + 1, -17, 24), "wood", 3, 1.8)
    s.garis((11, -17, 24), (34, -17, 24), "wood", 4, 2)
    for a, c in ((18, -2), (27, 3)): 
        for d in (-2.5, 2.5): s.garis((a + d, -17, 24), (a + d, -17 + c, 9), "jerami", 4, .6)
        s.kotak(a - 3.4, a + 3.4, -18 + c, -15 + c, 8, 9.4, polos("cloth_r", 3), polos("cloth_r", 4))
    s.garis((35, -5, 2), (22, -9, 38 + t * 4), "wood", 5, .3); z = 40 + t * 4      # layangan tersangkut
    a, b = np.meshgrid(np.arange(-7, 7.1, .4), np.arange(-7, 7.1, .4)); s.add(21 + a, -9, z + b, R["cloth_r"][np.where(np.abs(a) < .6, 1, np.where(np.abs(b) < .6, 1, np.where(a * b > 0, 5, 3)))], np.abs(a) + np.abs(b) < 7); s.garis((21, -9, z - 7), (26, -9, z - 15), "gold", 4, 1)
    s.bola(4, -6, 4, 2, "gold"); s.ayam(29, -5, 2)
    if t == 3: s.tiang_qi(-36 + 1, -5, 0, 10)
    return s

def rumah_ketua(t):
    s = Seni(6, 4, t); z, y = s.alas(tg=10, m=1, tepi=12); w = s.tiang
    s.ruang(12, 42, -56, -18, z, 28, "wp" if t == 1 else "ww", "ww", tiang=w); s.genteng(7, 47, -61, -13, z + 27, 21, "roof", 17)      # sayap timur
    s.ruang(-42, 12, -58, -34, z, 30 + (t > 1) * 1, "wdw", "w", tiang=w)
    if t == 1: s.genteng(-47, 18, -62, -20, z + 29, 23, "roof", 18, ujung="gold")
    else:
        s.genteng(-47, 18, -62, -20, z + 29, 12, "roof", 18); s.ruang(-36, 6, -55, -34, z + 35, 17, "www", "w", tiang=w); s.pagar(-39, 9, -57, -29, z + 36, w, 6); s.genteng(-43, 13, -61, -26, z + 50, 20, "roof", 16)
        if t == 3: s.ruang(-26, -4, -51, -39, z + 63, 12, "ww", "w", tiang=w); s.genteng(-33, 3, -57, -31, z + 73, 17, "roof", 13)
    for a in (-42, -25, -5, 9): s.tabung(a, -23, 1.6, z, z + 30, w)      # beranda
    s.pagar(-42, -22, -34, -23, z, w, 6, "s")
    s.bangku(-29, -13.5, z, 17, "wood", True); s.cakram(-29, -12.6, z + .3, 5, "water", 3)      # bangku basah
    s.putar(-15, -15, z, [(0, 1.4), (1.6, 1.9), (3, .8)], "volcano"); s.garis((-39, -12, z), (-38, -14, z + 13), "cloth_r", 3, 2.4); s.garis((-38, -14, z + 13), (-37.8, -14, z + 16), "wood", 4, 1)      # payung bersandar
    s.pohon(36, -8, 25 + t * 3, 9 + t, "peach"); s.guci(17, -13, z, 2.8, 7, "teal", "bamboo"); s.daun(17, -13, z + 9, 3, "bamboo")
    if t > 1: s.lentera(-15, -21, z + 19); s.lentera(27, -14, z + 17)
    if t == 3: s.lampu_batu(-41, -5, 0, "marmer"); s.lampu_batu(13, -5, 0, "marmer")
    s.ayam(-14, -4, 0)
    return s

def taman(t):
    s = Seni(6, 5, t, .9); s.kotak(-46, 46, -78, -2, 0, 1.5, polos("path", 3), rumput)
    a, b = np.meshgrid(np.arange(-46, 46, .4), np.arange(-78, -2, .4)); j = np.abs(a - 14 * np.sin(b / 17)); s.add(a, b, 1.8, R[s.batu][np.where(acak(a // 5 + 20, b // 4 + 40) > .75, 5, 4)], (j < 5) & ((np.floor(a + b * .4) % 6 > 0) & (np.floor(b) % 6 > 0)))
    for x, y, h, r in ((-32, -58, 27, 13), (33, -62, 28, 13), (-34, -22, 23, 11), (34, -13, 24, 11))[:3 + (t > 1)]: s.pohon(x, y, h + t * 2, r, "peach", 1)
    r = 17      # gerbang bulan
    y = -70 if t > 1 else -72; m = ["stone", "plaster", "marmer"][t - 1]
    if t > 1:
        a, b = np.meshgrid(np.arange(-24, 24, .4), np.arange(0, 38, .4)); q = np.hypot(a, b - 16); s.add(a, y, b + 1, np.where((q < r - 1)[..., None], R["roof"][3], np.where((q < r + 1)[..., None], R["stone"][4], R[m][np.where(acak(a // 4 + 30, b // 4) > .8, 3, 4)])), q > r - 3); s.timur(24, y - 5, y, 1, 39, polos(m, 3)); s.pelana(-26, 26, y - 8, y + 4, 38, 9, "roof")
        a, b = np.meshgrid(np.arange(-r, r, .4), np.arange(-5, 0, .4)); s.add(a, y + b, 17 - np.sqrt(np.maximum(0, (r - 3) ** 2 - np.minimum(np.abs(a), r - 3) ** 2)), R["stone"][3], np.abs(a) < r - 3)
    x, y = 14, -36      # kolam kecil
    s.cakram(x + 6, y, 2.2, 13, "water", f=lambda a, b, q: np.where((q > 11)[..., None], R["stone"][np.where(np.floor(np.arctan2(b, a) * 5) % 2 == 0, 4, 3)], R["water"][np.where(np.abs(np.sin(q * .9)) > .92, 4, 2)]))
    s.cakram(x + 2, y + 3, 2.6, 2.8, "bamboo", 4); s.bola(x + 2, y + 3, 4, 1.4, "peach"); s.cakram(x + 10, y - 2, 2.6, 1.6, "fire", 4)
    s.bangku(-14, -34, 1.5, 15, "wood" if t < 3 else "redwood", False); s.karang(30, -30, 5, 0); s.karang(-6, -9, 3.6, 0); s.karang(38, -40, 4, 0)
    for _ in range(26 + t * 10): s.cakram(ACAK.uniform(-44, 44), ACAK.uniform(-74, -4), 2, .8, "peach", 4)
    s.lampu_batu(-22, -8, 1, "stone" if t < 3 else "marmer"); 
    if t > 1: s.lampu_batu(20, -52, 1, "stone" if t < 3 else "marmer")
    if t == 3: s.bangau(6, -30, 2); s.bangau(-24, -38, 2); s.tiang_qi(-43, -42, 1, 10); s.cahaya(0, -50, 20, 60)
    return s

def misi(t):
    s = Seni(5, 3, t); z, y = s.alas(tg=0, m=1, tepi=14); w = s.tiang; r = "merah" if t > 1 else "bata"
    s.ruang(-32, 32, -45, -24, z, 28, "wdw", "w", tiang=w)
    if t < 3: s.genteng(-38, 38, -47, -15, z + 27, 20 if t == 1 else 11, r, 15); 
    if t == 2: s.ruang(-20, 20, -42, -26, z + 32, 13, "www", "w", tiang=w); s.genteng(-27, 27, -47, -20, z + 43, 17, r)
    if t == 3: s.susun(32, -45, -24, z, [28, 16, 13], r, ["wdw", "www", "ww"], "w", sx=8, sy=2.4, ha=11, hp=17, lb=6)
    for a in (-32, -11, 11, 32): s.tabung(a, -18, 1.5, z, z + 27, w)
    h = 25 + t * 2      # papan tugas raksasa
    for a in (-26, 6): s.kotak(a - 1.2, a + 1.2, -7, -5, 0, h + 3, papan("wood", True))
    s.kotak(-28, 8, -6, -5, 6, h, polos("wood", 2)); s.selatan(-27, 7, -4.6, 7, h - 1, kertas_tempel); s.pelana(-31, 11, -11, -1, h + 2, 6, r, luber=2)
    x = 24; s.panji(x - 8, -7, 0, 42 + t * 6, "blue", 11, 19); s.panji(x + 5, -9, 0, 36 + t * 6, "merah", 9, 16)      # panji regu
    q = z + [47, 66, 88][t - 1]; b = -31      # pedang bersilang di bubungan
    if t > 1:
        for d in (-1, 1): s.garis((-10 * d, b, q - 4), (10 * d, b, q + 15), "metal", 4, 1.8); s.garis((-13 * d, b, q + 2 - 8), (-10 * d, b, q - 4), "cloth_r", 3, 2.2); s.garis((-11.6 * d - 2, b + .5, q - 4 - 2), (-11.6 * d + 2, b + .5, q - 6 + d * 0), "gold", 4, 1.4)
    s.peti(16, -1, 0, 10, 6, 6); s.garis((14, -4, 7), (19, -3, 7), "plaster", 4, 2); s.garis((31, -3, 0), (33, -5, 14), "wood", 4, 1)
    if t == 3: s.tiang_qi(-34, -4, 0, 12)
    return s

def tamu(t):
    s = Seni(6, 4, t); z, y = s.alas(tg=20, tepi=16); w = s.tiang if t > 1 else "wood"; m = "ungu"; h = 31
    s.ruang(-38, 38, -57, -32, z, h, "wwdww", "ww", tiang=w, kulit="plaster")
    if t == 1: s.genteng(-46, 46, -62, -22, z + h - 1, 24, m, 19, ujung="gold")
    else: s.genteng(-46, 46, -62, -22, z + h - 1, 13, m, 19); s.ruang(-26, 26, -54, -34, z + h + 6, 15, "wwww", "w", tiang=w); s.genteng(-35, 35, -60, -27, z + h + 19, 21, m, 16)
    for a in (-38, 38): s.tabung(a, -25, 1.8, z, z + h, w)
    for a in (-13, 13): s.tabung(a, -17, 2, z, z + h - 3, w)      # serambi tamu menjorok
    s.pelana(-19, 19, -34, -12, z + h - 4, 15 + t, m, kulit="gold", hias="redwood"); plakat(s, 0, -11.4, z + h - 9, 20, 8, "purple")
    s.atas(-6, 6, -31, -16, z + .4, polos("cloth_r", 3)); s.kotak(-5.6, 5.6, -16, -1, 0, 1, polos("cloth_r", 3), polos("cloth_r", 3))
    n = round(z / 2.5)
    for k in range(n): q = z * (n - k - .4) / n; s.kotak(-5, 5, -16 + k * 2, -13.8 + k * 2, 0, q + .5, polos("cloth_r", 3), polos("cloth_r", 4))
    for i, a in enumerate((-43, -32, 24, 35)[:4 if t > 1 else 3:1 if t > 1 else 2]): s.panji(a, -5, 0, 42 + t * 4, ("blue", "cloth_r", "teal", "gold")[i], 9, 18)
    if t > 1: s.lentera(-18, -12, z + 18); s.lentera(18, -12, z + 18)
    x = -22 if t > 1 else -28; s.kotak(x - 6, x + 6, -11, -3, 4, 17, lambda a, b, W, H: (np.where(((a > 2) & (a < W - 3) & (b > 4) & (b < H - 2))[..., None], R["gold"][3 + (a % 2 < 1)], R["cloth_r"][3]), None)) if t == 3 or t == 1 else None      # tandu
    if t != 2: s.genteng(x - 9, x + 9, -14, 0, 16, 6, "gold", 7, naik=2, ujung=None); [s.garis((x - 14, b, 7), (x + 14, b, 7), "wood", 4, 1.2) for b in (-11, -2.6)]; [s.tabung(x + a, -4, .9, 0, 5, "wood") for a in (-5, 5)]
    if t == 3: s.tiang_qi(16, -4, 0, 13)
    return s

def kandang(t):
    s = Seni(6, 5, t, .8); s.kotak(-46, 46, -78, -2, 0, 1.5, polos("lumpur", 3), lambda a, b, w, h: (np.where((acak(a, b) > .8)[..., None], R["jerami"][3], R["dirt"][np.where(acak(a // 5, b // 5) > .7, 4, 3)]), None)); w = ["bark", "wood", "redwood"][t - 1]; h = 27
    s.selatan(-42, 42, -58, 1, 1 + h, polos("black", 1)); s.timur(42, -76, -44, 1, 1 + h, papan(w, True))
    n = 3 + (t > 1)
    for i in range(n + 1): a = -42 + 84 / n * i; s.kotak(a - 1.6, a + 1.6, -58, -43, 1, 1 + h, papan(w, True))
    for i in range(n):      # penghuni melongok
        a0 = -42 + 84 / n * i; a = a0 + 42 / n; s.selatan(a0, a0 + 84 / n, -44, 1, 12, bersilang("wood", w)); c = ("brown", "white", "hair", "volcano")[i]
        s.garis((a - 4, -48, 9), (a - 1, -43, 19), c, 3, 5); s.garis((a - 1, -43, 19), (a + 5, -41, 16), c, 3, 3.8); s.garis((a - 2, -43, 23), (a - 2.4, -43, 21), c, 4, 1.4); s.garis((a - 5, -47, 13), (a - 3, -44, 22), "hair" if c != "hair" else "cloth_r", 2, 1.6); s.garis((a + 1, -40, 18), (a + 1.4, -40, 18), "black", 0, .9)
    s.pelana(-46, 46, -78, -38, h, 26, ["jerami", "volcano", "roof"][t - 1], ["jerami", "genteng", "genteng"][t - 1], w)
    if t > 1:      # menara jerami di tengah
        s.kotak(-11, 11, -66, -48, h + 12, h + 31, papan(w, True)); s.selatan(-6, 6, -47.8, h + 15, h + 27, polos("black", 1)); s.karung(0, -48, h + 14, 4); s.genteng(-16, 16, -72, -42, h + 30, 15, "volcano" if t == 2 else "roof", ujung="gold")
    s.kambing(-25, -58, h + 25)      # kambing sombong di bubungan
    s.pagar(-44, 44, -40, -3, 1, "wood", 9, "st"); s.pagar(-44, 44, -40, -3, 1, "wood", 9, "b")
    s.kuda(20, -20, 1, "white" if t == 3 else "brown", "qi" if t == 3 else "hair", -1); s.bangau(-8, -14, 1)
    if t > 1: s.bangau(0, -26, 1); s.kuda(-26, -18, 1, "hair", "cloth_r")
    s.kotak(-40, -22, -11, -6, 1, 5, papan("wood"), polos("water", 3)); s.kerucut(36, -30, 7, 1, 10, "padi", 16, 0, False); s.garis((30, -8, 1), (33, -9, 15), "wood", 4, 1)
    if t == 3: s.tiang_qi(-43, -6, 0, 13); s.tiang_qi(42, -6, 0, 13); s.lentera(-14, -36, 22); s.lentera(16, -36, 22)
    return s


# ---------- agung ----------
def genta(s, x, y, z, q, ramp="perunggu"):
    s.putar(x, y, z, [(0, 9.4 * q), (2 * q, 8.6 * q), (8 * q, 7.6 * q), (15 * q, 6.6 * q), (18 * q, 4.4 * q), (19.5 * q, 1.5 * q)], ramp, lambda c, t, zz, k: np.where(((np.abs(zz - 5 * q) < .7) | (np.abs(zz - 13 * q) < .7) | ((zz > 6 * q) & (zz < 12 * q) & (np.abs(np.sin(t * 3)) < .14)))[..., None], R[ramp][1], np.where(((zz > 7 * q) & (zz < 12 * q) & (np.sin(t * 12) > .5) & (np.floor(zz) % 2 == 0))[..., None], R[ramp][5], c)))
    s.cincin(x, y, z + 21 * q, 2.4 * q, 1.5 * q, ramp)

def lonceng(t):
    s = Seni(4, 4, t); z, y = s.alas(tg=12, tepi=10); q = 1.25 + t * .16; cy = -36; H = 26 * q + 14
    s.kotak(-24, 24, cy - 21, cy + 21, z, z + 5 + t * 2, balok("stone" if t < 3 else "marmer"), ubin(s.batu)); z += 5 + t * 2
    for a in (-20, 20):
        for b in (-17, 17): s.tabung(a, cy + b, 2.4, z, z + H, s.tiang); s.kotak(a - 3.4, a + 3.4, cy + b - 3.4, cy + b + 3.4, z, z + 3, polos("stone", 4))
    s.kotak(-22, 22, cy - 2, cy + 2, z + H - 5, z + H - 1, polos("wood", 3)); genta(s, 0, cy, z + H - 6 - 23 * q, q, "perunggu" if t < 3 else "gold"); s.cahaya(0, cy + 14, z + H * .5, 56)
    s.garis((13, cy + 12, z + 12), (27, cy + 14, z + 14), "bark", 4, 4.4); s.garis((17, cy + 12.6, z + 13), (17, cy + 12.6, z + H), "jerami", 4, .7); s.garis((25, cy + 13.8, z + 14), (25, cy + 13.8, z + H), "jerami", 4, .7)      # balok pemukul
    s.pagar(-20, 20, cy - 17, cy + 17, z, s.tiang, 6, "tu")
    s.genteng(-31, 31, -63, -8, z + H - 2, 22 if t == 1 else 13, "emas" if t == 3 else "teal", 24, ujung="gold")
    if t > 1: 
        for a in (-13, 13): s.tabung(a, cy + 9, 1.5, z + H + 4, z + H + 19, s.tiang)
        s.ruang(-12, 12, cy - 11, cy + 6, z + H + 6, 13, "ww", "w"); s.genteng(-21, 21, cy - 19, cy + 17, z + H + 17, 20, "emas" if t == 3 else "teal")
    if t > 1: s.lentera(-26, -9, z + H - 14); s.lentera(26, -9, z + H - 14)
    s.garis((-27, -7, 0), (-25, -8, 13), "jerami", 4, 1.6); s.bangku(21, -3, 0, 11)
    return s

def kuil(t):
    s = Seni(8, 6, t); m = "marmer" if t > 1 else "stone"; n = 1 + t; zz = 0
    for i in range(n):      # piramida undak
        s.kotak(-62 + i * 6, 62 - i * 6, -94 + i * 3, -14 - i * 7, zz, zz + 8, balok(m, 12, 4), ubin(m))
        if t > 1: s.selatan(-62 + i * 6, 62 - i * 6, -13.8 - i * 7, zz + 6, zz + 8, polos("gold", 4)); s.timur(62.2 - i * 6, -94 + i * 3, -14 - i * 7, zz + 6, zz + 8, polos("gold", 4))
        s.undak(-13, 13, -14 - i * 7, 8, m) if i == 0 else [s.kotak(-13, 13, -14 - i * 7 + k * 2, -12 - i * 7 + k * 2, zz, zz + 6 - k * 2.4, polos(m, 2), polos(m, 5)) for k in range(3)]
        zz += 8
    y1 = -14 - (n - 1) * 7 - 7; x = 60 - n * 6; c = -72; y0 = -90; h = 34
    q = zz + [54, 76, 92][t - 1]; r = [26, 32, 38][t - 1]      # cakra di belakang atap
    s.cincin(0, y0 + 6, q, r, 3.4, "gold"); s.cincin(0, y0 + 6, q, r - 7, 1.8, "gold")
    for i in range(12 + 4 * t): a = i / (12 + 4 * t) * TAU; s.garis((np.cos(a) * (r - 7), y0 + 6, q + np.sin(a) * (r - 7)), (np.cos(a) * (r + (7 if i % 2 else 3)), y0 + 6, q + np.sin(a) * (r + (7 if i % 2 else 3))), "gold", 4 if i % 2 else 3, 1.5)
    s.cahaya(0, y0 + 10, q + 14, 80)
    s.selatan(-x, x, y1 - 14, zz, zz + h, dinding("wwoww", kulit="snow", tiang="redwood" if t < 3 else "gold", bawah="redwood", kaca="gold")); s.timur(x, y0, y1 - 14, zz, zz + h, dinding("www", kulit="snow", tiang="redwood", bawah="redwood"))
    for a in (-x * .8, -x * .4, x * .4, x * .8): s.cahaya(a, y1 - 8, zz + 14, 50)
    s.orang_batu(0, y1 - 9, zz, 27, "gold", False)
    for i, a in enumerate(np.linspace(-x - 1, x + 1, 6)): s.tabung(a, y1 - 5, 2.3, zz, zz + h, "gold" if t == 3 else "redwood")
    ramp = "emas" if t > 1 else "ungu"
    s.genteng(-x - 9, x + 9, y0 - 3, y1 + 2, zz + h - 2, 15 if t > 1 else 28, ramp, 26, ujung="gold", naik=5 + t)
    if t > 1: s.ruang(-x + 14, x - 14, y0 + 8, y1 - 18, zz + h + 6, 15, "wwww", "ww", kulit="snow", tiang="redwood"); s.genteng(-x + 5, x - 5, y0, y1 - 9, zz + h + 19, 25 if t == 2 else 13, ramp, 20)
    if t == 3: s.ruang(-15, 15, y0 + 14, y1 - 24, zz + h + 31, 11, "ww", "w", kulit="snow", tiang="gold"); s.genteng(-23, 23, y0 + 6, y1 - 15, zz + h + 40, 21, ramp, 16)
    kuali(s, -30, -7, 0, .62, "gold", "ash"); kuali(s, 30, -7, 0, .62, "gold", "ash")      # pedupaan peziarah
    for a in (-30, 30):
        for d in (-2, 0, 2): s.garis((a + d, -7, 10), (a + d, -7, 17), "cloth_r", 3, .7) 
    for a in (-52, 52): s.panji(a - 5, -6, 0, 46 + t * 6, "gold", 10, 26)
    if t == 3: s.tiang_qi(-18, -7, 0, 15); s.tiang_qi(18, -7, 0, 15); s.awan(-46, -92, 6, 8, 3); s.awan(48, -92, 6, 8, 3)
    for a, c in ((-43, "peach"), (-39, "fire"), (40, "peach"), (44, "gold")): s.bola(a, -4, 1.6, 2, c); s.bola(a + 2, -3, 1.2, 1.4, c)
    return s

def patung(t):
    s = Seni(3, 3, t); m = "stone" if t < 3 else "marmer"; cy = -25; r = ["stone", "perunggu", "gold"][t - 1]
    s.kotak(-22, 22, -46, -4, 0, 4, balok(m), ubin(m)); s.kotak(-17, 17, -41, -9, 4, 8 + t * 3, balok(m, 9, 5), ubin(m)); z = 8 + t * 3
    if t > 1: s.putar(0, cy, z, [(0, 15), (2, 16.5), (4, 14.5)], "gold" if t == 3 else "stone", lambda c, th, zz, k: R["gold" if t == 3 else "stone"][np.clip(k + (np.sin(th * 10) > 0), 1, 5).astype(int)]); z += 4
    H = [56, 74, 94][t - 1]
    if t == 3:      # lingkar cahaya
        q = z + 54 / 60 * H; s.cincin(0, cy - 6, q, 17, 2, "gold")
        for i in range(16): a = i / 16 * TAU; s.garis((np.cos(a) * 17, cy - 6, q + np.sin(a) * 17), (np.cos(a) * (21 if i % 2 else 19), cy - 6, q + np.sin(a) * (21 if i % 2 else 19)), "gold", 5, 1.2)
        s.cahaya(0, cy, q, 70)
    s.orang_batu(0, cy, z, H, r)
    if t == 1: s.daun(-13, cy + 14, 9, 2.4, "bamboo", .5); s.garis((-14, -5, 0), (-7, -9, 26), "wood", 3, 1.2); s.garis((-9, -5, 0), (-3, -9, 26), "wood", 4, 1.2); [s.garis((-13.6 + q * .27, -5 - q * .15, q), (-8.8 + q * .24, -5 - q * .15, q), "wood", 5, .9) for q in range(3, 25, 4)]      # tangga tukang yang membetulkan hidung
    plakat(s, 0, -8.6, 5 if t == 1 else 6, 16, 7, "black")
    for a, c in ((-18, "peach"), (-14, "gold"), (15, "cloth_r"), (19, "peach")): s.daun(a, -4.5, 5, 1.8, "teh"); s.bola(a, -4, 6.6, 1.3, c)
    s.tabung(9, -5.6, .8, 4, 8, "bone"); s.bola(9, -5.6, 9, 1, "fire"); s.cahaya(9, -5, 9, 36)
    if t > 1: 
        for a in (-20, 20): s.lampu_batu(a, -42, 4, m); s.lampu_batu(a, -8, 4, m)
    return s

def istana(t):
    s = Seni(12, 7, t); m = "marmer"; q = t * 5; r = ["biru", "roof", "emas"][t - 1]; gd = dict(kulit="snow", tiang="redwood" if t < 3 else "gold", bawah="redwood" if t < 3 else "purple")
    for a in (-84, -67, -50, -34, 34, 50, 67, 84): s.awan(a, -6, 5, 7 + a % 3, 3)
    for b in range(-98, -8, 15): s.awan(84, b, 5, 7, 3); s.awan(-84, b, 5, 7, 3)
    s.kotak(-88, 88, -106, -13, 5, 13, balok(m, 13, 4), ubin(m)); s.selatan(-88, 88, -12.8, 11, 13, polos("gold", 4)); s.timur(88.2, -106, -13, 11, 13, polos("gold", 4))
    s.pagar(-88, 88, -106, -13.5, 13, m, 6)
    s.undak(-17, 17, -13, 13, m)
    z = 13
    # menara sayap, paviliun samping, lalu aula besar
    for a in (-72, 72):
        i, j = len(s.p), len(s.l3)
        s.susun(12, -100, -74, z, [30, 20, 17, 15, 14][:2 + t], r, "wwwww", "w", sx=1.4, sy=1.4, ha=9, hp=22, lb=5, **gd)
        for q in s.p[i:]: q[:, 0] += a
        s.l3[j:] = [(q[0] + a, *q[1:]) for q in s.l3[j:]]
    for a0, a1 in ((-84, -52), (52, 84)): s.ruang(a0, a1, -58, -34, z, 25, "ww", "w", **gd); s.genteng(a0 - 4, a1 + 4, -63, -28, z + 23, 18, r, 14, ujung="gold")
    s.kotak(-52, 52, -100, -30, z, z + 8, balok(m, 12, 4), ubin(m)); s.undak(-15, 15, -30, 8, m) ; Z = z + 8
    s.susun(45, -95, -45, Z, [36, 20, 17][:2 + (t > 1)], r, ["wwdww", "wwwww", "www"], "www", sx=11, sy=6, ha=17, hp=30 + t * 2, lb=8, **gd)
    for a in np.linspace(-46, 46, 6): s.tabung(a, -39, 2.3, Z, Z + 35, gd["tiang"]); s.kotak(a - 3.4, a + 3.4, -42.4, -35.6, Z, Z + 3, polos("gold", 3))
    plakat(s, 0, -36, Z + 40, 30, 12, "purple" if t == 3 else "blue")
    if t > 1:      # puncak bermahkota kristal qi
        q = Z + [0, 118, 122][t - 1]; s.kristal(0, -70, q, 4 + t, 20 + t * 4, "qi"); s.cahaya(0, -66, q + 12, 90)
        if t == 3: s.cincin(0, -70, q + 12, 21, 2, "gold", "miring"); s.cincin(0, -70, q + 12, 28, 1.6, "qi", "miring")
    for a in (-34, 34): s.tiang_qi(a, -19, 13, 14)
    for a in (-24, 24): s.panji(a - 5, -17, 13, 34 + t * 5, "purple" if t > 1 else "blue", 10, 20)
    for a in (-30, -10, 10, 30): s.lentera(a, -35, Z + 23)
    for a in (-46, 46): s.pohon(a, -20, 18, 7, "peach", 13)
    s.bangau(-60, -20, 13); s.bangku(62, -18, 13, 13)      # bangku tetap ada, bahkan di sini
    return s

def lahan(_=1):
    s = Seni(6, 3, 1, .45); s.lebar = 96; s.kotak(-44, 44, -46, -2, 0, 1.4, polos("lumpur", 3), tanah)
    s.kotak(-34, 32, -42, -16, 1, 5, balok("path"), ubin("path"))      # pondasi
    s.selatan(-34, 6, -41, 5, 24, lambda a, b, w, h: (balok("bata", 7, 4)(a, b, w, h)[0], b < h - 9 + 5 * (a < 16) - (a // 5 % 2) * 2)); s.timur(32, -42, -26, 5, 18, lambda a, b, w, h: (balok("bata", 7, 4)(a, b, w, h)[0], b < h - (a // 5) * 3))
    for a in (-34, -12, 10, 32):
        for b in (-42, -14): s.tabung(a, b, 1.2, 1, 41, "wood")
    for z in (20, 36):
        for b in (-42, -14): s.garis((-37, b, z), (35, b, z), "wood", 4, 1.4)
        s.garis((32, -44, z), (32, -12, z), "wood", 3, 1.4)
    s.kotak(-36, 11, -22, -12, 20, 21.6, papan("wood"), papan("wood")); s.kotak(-12, 34, -22, -12, 36, 37.4, papan("wood"), papan("wood")); s.garis((-34, -13, 2), (-12, -13, 20), "wood", 3, 1.3); s.garis((10, -13, 21), (32, -13, 36), "wood", 3, 1.3)
    for a in (14, 19): s.garis((a, -7, 1), (a, -14, 37), "wood", 4, 1.1)
    for q in range(4, 36, 4): s.garis((14, -7 - q * .19, q), (19, -7 - q * .19, q), "wood", 5, .9)
    s.garis((23, -24, 37), (23, -24, 49), "wood", 3, 1.6); s.garis((23, -24, 49), (6, -16, 48), "wood", 4, 1.4); s.garis((7, -16.5, 48), (7, -16.5, 30), "jerami", 4, .6); s.kotak(2, 12, -19, -14, 25, 30, papan("bark"))      # kerekan
    for j in range(3): s.peti(-34 + j * 1.5, -3, 1 + j * 3, 14 - j * 3, 6, 3, "bata")
    for j in range(2):
        for i in range(3 - j): s.garis((-6 + i * 5 + j * 2.5, -9, 4 + j * 4.4), (-5.9 + i * 5 + j * 2.5, -2, 4 + j * 4.4), "bark", 3, 4.6)
    s.kerucut(35, -9, 7, 1, 7, "sand", 9, 0, False); s.garis((35, -6, 3), (38, -5, 17), "wood", 4, 1); s.tong(28, -4, 1, 2.6, 6, "water"); s.kain(-30, -22, -11.6, 24, 34, "cloth_r", 1); s.garis((-31, -12, 34.4), (-14, -12, 34.4), "jerami", 4, .6)
    return s


def perancah(_=1):
    """Tanda bangunan sedang dinaikkan: perancah bambu setinggi dinding, kerekan, dan tumpukan bahan di depannya."""
    s = Seni(3, 1, 1, .45); s.lebar = 64
    for a in (-20, 0, 20): s.tabung(a, -10, 1.1, 0, 44, "bamboo")
    for z in (16, 32): s.garis((-23, -10, z), (23, -10, z), "bamboo", 4, 1.4); s.kotak(-21, 21, -13, -7, z, z + 1.4, papan("wood"), papan("wood"))
    s.garis((-20, -9, 2), (0, -9, 16), "bamboo", 3, 1.2); s.garis((0, -9, 17), (20, -9, 32), "bamboo", 3, 1.2)
    s.garis((20, -10, 44), (20, -10, 52), "wood", 3, 1.6); s.garis((20, -10, 52), (9, -6, 50), "wood", 4, 1.4); s.garis((10, -6, 50), (10, -6, 28), "jerami", 4, .6); s.kotak(6, 14, -9, -3, 23, 28, papan("bark"))
    for j in range(3): s.peti(-14 + j * 1.5, -1, j * 3, 14 - j * 3, 6, 3, "bata")
    s.tong(16, -3, 0, 2.6, 6, "water"); s.kain(-18, -11, -6.6, 34, 42, "cloth_r", 1)
    return s


BANGUNAN = {      # gambar: (pembuat, lebar, dalam) sama dengan game/logic/sekte/data/bangunan.gd
    "aula": (aula, 9, 4), "asrama": (asrama, 6, 3), "gudang": (gudang, 5, 3), "harta": (harta, 4, 3), "sawah": (sawah, 6, 5), "kebun": (kebun, 5, 4), "teh": (kebun_teh, 6, 4), "kolam": (kolam, 5, 4), "dapur": (dapur, 5, 3),
    "tambang": (tambang, 5, 4), "gergaji": (gergaji, 5, 3), "alkimia": (alkimia, 5, 4), "tempa": (tempa, 5, 4), "tenun": (tenun, 5, 3), "meditasi": (meditasi, 4, 4), "arena": (arena, 8, 6), "pustaka": (pustaka, 5, 4), "urat": (urat, 4, 4), "petir": (petir, 5, 5),
    "pasar": (pasar, 8, 4), "inap": (inap, 5, 4), "kedai": (kedai, 4, 3), "dermaga": (dermaga, 6, 4), "gerbang": (gerbang, 8, 1), "menara": (menara, 3, 3), "formasi": (formasi, 4, 4), "barak": (barak, 7, 4),
    "klinik": (klinik, 5, 3), "leluhur": (leluhur, 6, 4), "sekolah": (sekolah, 5, 4), "rumah": (rumah_ketua, 6, 4), "taman": (taman, 6, 5), "misi": (misi, 5, 3), "tamu": (tamu, 6, 4), "kandang": (kandang, 6, 5),
    "lonceng": (lonceng, 4, 4), "kuil": (kuil, 8, 6), "patung": (patung, 3, 3), "istana": (istana, 12, 7),
}
def _buat(f, t):
    def g():
        global ACAK
        ACAK = np.random.default_rng(21); return f(t)      # tiap gambar berdiri sendiri: membuat ulang satu tidak mengubah yang lain
    return g
ISO = {f"b_s_{n}{a}": (_buat(f, t), w, d) for n, (f, w, d) in BANGUNAN.items() for t, a in ((1, ""), (2, "_2"), (3, "_3"))}
ISO["b_s_lahan"] = (_buat(lahan, 1), 6, 3)
ISO["b_s_perancah"] = (_buat(perancah, 1), 3, 1)


def lembar(ke, awal, W=1500, skala=2):
    from PIL import Image
    from palette import ART
    o = Image.new("RGBA", (W, 9000), (98, 142, 88, 255)); x = y = 6; h = 0
    for n in ISO:
        if awal and not n.startswith(tuple("b_s_" + q for q in awal)): continue
        for p in ("", "iso_"):
            a = Image.open(ART / f"{p}{n}.png"); a = a.resize((a.width * skala, a.height * skala), 0)
            if x + a.width > W: x = 6; y += h + 8; h = 0
            o.alpha_composite(a, (x, y)); x += a.width + 8; h = max(h, a.height)
    o.crop((0, 0, W, y + h + 8)).convert("RGB").save(ke)

if __name__ == "__main__":
    import re, sys
    from palette import ART
    T = (ART.parent / "logic" / "sekte" / "data" / "bangunan.gd").read_text(encoding="utf-8")
    d = {m[2]: (int(m[0]), int(m[1])) for m in re.findall(r'\[(\d+), (\d+)\], \d+, \d+, \d+, .*?"(b_s_\w+)"', T)}
    assert d == {"b_s_" + n: q[1:] for n, q in BANGUNAN.items()}, "tapak atau nama tidak sama dengan data/bangunan.gd"
    lembar(sys.argv[1], sys.argv[2:])
