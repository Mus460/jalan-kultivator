"""Tekstur HD gaya 3D, semuanya dihitung (tanpa unduhan) dan bersambung di tepi.
python tools/tiga/tekstur.py -> tools/tiga/hasil/{tanah,bahan,daun}_<n>_{a,n}.png ; a = warna + tinggi/alfa, n = normal xy + kasar + celah."""
import numpy as np
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd
from scipy.spatial import cKDTree

S = 512
OUT = Path(__file__).parent / "hasil"
OUT.mkdir(exist_ok=True)
rng = np.random.default_rng(5)
Y, X = np.mgrid[0:S, 0:S].astype(float)
hx = lambda h: np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], float) / 255
gs = lambda a, r: nd.gaussian_filter(a, r, mode="wrap")
sm = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
n01 = lambda a: (a - a.min()) / (np.ptp(a) + 1e-9)

def derau(f, okt=5, mir=(1, 1), g=.55):
    """fBm bersambung lewat spektrum; f = gelombang per tekstur."""
    o = np.zeros((S, S)); a = 1
    fy, fx = np.meshgrid(np.fft.fftfreq(S, 1 / S), np.fft.fftfreq(S, 1 / S), indexing="ij")
    for i in range(okt):
        q = np.hypot(fx / mir[0], fy / mir[1]); w = np.exp(-((q - f * 2 ** i) / (f * 2 ** i * .4)) ** 2)
        b = np.real(np.fft.ifft2(np.fft.fft2(rng.normal(size=(S, S))) * w)); o += a * b / (b.std() + 1e-9); a *= g
    return o / o.std()

def sel(n, goyang=.45, geser=0.0):
    """Voronoi bersambung dari kisi n x n: jarak ke tepi, nomor sel."""
    g = (np.stack(np.meshgrid(np.arange(n), np.arange(n), indexing="ij"), -1).reshape(-1, 2) + .5 + rng.uniform(-goyang, goyang, (n * n, 2))) * S / n
    k = np.concatenate([g + (a * S, b * S) for a in (-1, 0, 1) for b in (-1, 0, 1)]); t = cKDTree(k)
    w = np.stack([Y, X], -1) + (np.stack([derau(6, 3), derau(6, 3)], -1) * geser if geser else 0)
    d, i = t.query(w, 2); p, q = k[i[..., 0]], k[i[..., 1]]
    tepi = np.abs(((p + q) / 2 - w) @ np.ones(2) * 0 + (((p + q) / 2 - w) * (q - p)).sum(-1) / np.maximum(np.hypot(*np.moveaxis(q - p, -1, 0)), 1e-6))
    return tepi, i[..., 0] % (n * n)

def warna(t, *k):
    k = np.array([hx(h) for h in k]); t = np.clip(t, 0, 1) * (len(k) - 1); i = np.minimum(t.astype(int), len(k) - 2)
    return k[i] + (k[i + 1] - k[i]) * (t - i)[..., None]

def simpan(nama, c, h, kuat, kasar=.85, alfa=None):
    h = np.asarray(h, float); dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * kuat; dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * kuat
    l = np.sqrt(dx * dx + dy * dy + 1); celah = np.clip(1 + (h - gs(h, 6)) * .9 * min(1, kuat / 6), .45, 1)
    n = np.dstack([-dx / l * .5 + .5, dy / l * .5 + .5, np.broadcast_to(kasar, h.shape), celah])
    a = np.dstack([c, h if alfa is None else alfa])
    for p, q in (("a", a), ("n", n)): Image.fromarray((np.clip(q, 0, 1) * 255 + .5).astype("uint8"), "RGBA").save(OUT / f"{nama}_{p}.png")

def helai(n, pj, lb, warna_, arah=None, lengkung=.5):
    """Lukis banyak helai (rumput, jerami, daun kering) yang saling menindih; balik: warna, tinggi."""
    k = 2; im = Image.new("RGB", (S * k, S * k)); ti = Image.new("L", (S * k, S * k)); d, e = ImageDraw.Draw(im), ImageDraw.Draw(ti)
    im.paste(tuple(int(v * 255) for v in warna_(0.0, 0.0)), (0, 0, S * k, S * k))
    for i in range(n):
        t = i / n; x, y = rng.uniform(0, S * k, 2); a = rng.uniform(0, 2 * np.pi) if arah is None else rng.normal(*arah); L = rng.uniform(*pj) * k; w = rng.uniform(*lb) * k; b = rng.normal(0, lengkung)
        u = np.linspace(0, 1, 6); an = a + b * u; px = x + np.cumsum(np.cos(an)) * L / 6; py = y + np.cumsum(np.sin(an)) * L / 6; q = w * np.sin(np.pi * (u * .85 + .12)) / 2
        P = np.concatenate([np.column_stack([px - np.sin(an) * q, py + np.cos(an) * q]), np.column_stack([px + np.sin(an) * q, py - np.cos(an) * q])[::-1]])
        c = tuple(int(np.clip(v, 0, 1) * 255) for v in warna_(t, rng.uniform())); z = int(255 * (.25 + .7 * t))
        for ox in {0, -S * k if P[:, 0].max() > S * k else 0, S * k if P[:, 0].min() < 0 else 0}:
            for oy in {0, -S * k if P[:, 1].max() > S * k else 0, S * k if P[:, 1].min() < 0 else 0}:
                q2 = [tuple(v) for v in P + (ox, oy)]; d.polygon(q2, fill=c); e.polygon(q2, fill=z)
    return np.asarray(im.resize((S, S), Image.LANCZOS), float) / 255, np.asarray(ti.resize((S, S), Image.LANCZOS), float) / 255

def tanah():
    bes, hal = derau(2, 4), derau(24, 4)
    ramp = lambda *k: (lambda t, r: warna(np.array([[np.clip(t * .75 + r * .3, 0, 1)]]), *k)[0, 0])
    # 0 rumput
    c, h = helai(26000, (9, 24), (1.2, 2.6), ramp("1c2a12", "2c4419", "42602a", "5b7a35", "7f9448")); m = sm(-1.5, 1.5, bes)[..., None]
    simpan("tanah_0", c * (.88 + .2 * m) * (1 + .06 * hal[..., None]), h, 5)
    # 1 lantai hutan: serasah, lumut, tanah
    c, h = helai(5200, (9, 22), (4, 8), ramp("2a2016", "3c2c1b", "59402a", "71532f", "8a6a3a"), lengkung=.9); lm = sm(.1, 1.3, derau(5, 5))[..., None]
    g, gh = helai(15000, (7, 15), (1.2, 2.4), ramp("1b2712", "2b3f1a", "3d5726", "5a7035")); simpan("tanah_1", c * (1 - lm) + g * lm, h * (1 - lm[..., 0]) + gh * lm[..., 0], 5)
    # 2 jalan batu pipih tak beraturan
    t, i = sel(9, .42, 5); r = rng.uniform(size=81)[i]; k = sm(3.2, 8, t); kecil = derau(20, 5)
    h = k * (.62 + .14 * r + .035 * kecil + .10 * sm(8, 26, t)); c = warna(r * .75 + .12 + .06 * kecil + .10 * derau(3, 4), "6c675d", "8a8375", "a19a89", "b5ad99")
    sela, sh = helai(16000, (5, 11), (1.2, 2.2), ramp("231f16", "383222", "46502a", "5d6a35"))
    simpan("tanah_2", c * k[..., None] + sela * (1 - k[..., None]), h + (1 - k) * sh * .35, 9, .62 + .3 * (1 - k))
    # 3 tanah berkerikil
    t, i = sel(38, .48); r = rng.uniform(size=38 * 38)[i]; k = sm(1.2, 4, t) * (r > .72); f = derau(4, 7)
    simpan("tanah_3", warna(.45 + .17 * f, "4a3826", "66503a", "7f674c", "9a8160") * (1 - k[..., None]) + warna(r * 3 - 2, "7c7468", "a39b8c") * k[..., None], n01(f) * .5 + k * .35, 6)
    # 4 pasir
    rk = .5 + .5 * np.sin((Y / S * 14 + derau(2, 3) * .35) * 2 * np.pi); f = derau(60, 3)
    simpan("tanah_4", warna(.5 + .12 * f + .12 * rk + .1 * bes, "a88d62", "c4a877", "dcc394", "eddcb4"), rk * .4 + n01(f) * .22, 4)
    # 5 salju
    f = derau(3, 6); simpan("tanah_5", warna(.55 + .16 * f, "b4c6da", "dbe5ee", "f4f7fa"), n01(f), 6, .55)
    # 6 karang tebing: lapisan mendatar dan retakan
    f = derau(3, 7, (2.4, 1)); t, i = sel(8, .48, 16); t2, i2 = sel(21, .48, 6); r = rng.uniform(size=64)[i]; r2 = rng.uniform(size=441)[i2]
    h = n01(f) * .35 + r * .30 + r2 * .15 + .16 * sm(0, 9, t) + .06 * sm(0, 4, t2)
    simpan("tanah_6", warna(h * 1.05 - .1 + .05 * hal, "35322f", "57534c", "7a7468", "989081", "b0a998"), h, 11, .9)
    # 7 abu / hangus
    f = derau(5, 7); simpan("tanah_7", warna(.4 + .17 * f, "1d1a1c", "332e30", "4c4547", "6a6060"), n01(f), 9, .92)

def bahan():
    """Dikalikan warna titik, jadi rata-ratanya terang dan hampir kelabu."""
    f, g = derau(3, 7), derau(40, 4); w = np.array([1, .985, .96])
    ab = lambda v: np.clip(v, 0, 1)[..., None] * w
    simpan("bahan_0", ab(.86 + .05 * f + .02 * g), n01(f), 2.0, .7)                                                    # 0 polos
    # 1 genteng: 8 lajur x 8 baris; lengkung cekung dan tabung penutup
    u, v = X / S * 8 % 1, Y / S * 8 % 1; no = (X // 64).astype(int) * 8 + (Y // 64).astype(int); r = rng.uniform(size=64)[no]
    tb = np.sqrt(np.clip(1 - ((u - .5) / .27) ** 2, 0, 1)); ck = .16 * (np.abs(u - .5) * 2) ** 2
    h = np.maximum(tb * .72, ck) + .22 * v; pg = sm(.0, .07, v)
    simpan("bahan_1", ab((.62 + .22 * r + .05 * f + .16 * tb) * (.45 + .55 * pg) * (.55 + .45 * sm(0, .1, np.abs(np.abs(u - .5) - .27)))), h * (.9 + .1 * pg) , 7, .45 + .25 * r)
    simpan("bahan_2", ab(.88 + .045 * f + .012 * g - .10 * sm(.9, 2.2, derau(4, 5, (.5, 2)))), n01(f) * .5 + n01(g) * .1, 3, .92)     # 2 plester
    s = derau(26, 4, (1, .035)); q = .5 + .5 * np.sin((Y / S * 9 + .55 * derau(2, 3, (1, .2))) * 2 * np.pi)
    simpan("bahan_3", ab(.80 + .07 * s - .10 * q ** 6 + .03 * f), n01(s) * .5 + q * .1, 3.4, .62)                          # 3 kayu, serat mendatar
    def bata(nx, ny, jr, bulat):
        by = Y / S * ny; o = (by.astype(int) % 2) * .5; bx = (X / S * nx + o) % nx; a, b = bx % 1 * S / nx, by % 1 * S / ny
        t = np.minimum(np.minimum(a, S / nx - a), np.minimum(b, S / ny - b)) + derau(18, 3) * 1.1; r = rng.uniform(size=nx * ny)[bx.astype(int) % nx * ny + by.astype(int)]
        return sm(jr, jr + bulat, t), r
    k, r = bata(4, 8, 2.5, 8); simpan("bahan_4", ab((.62 + .26 * r + .07 * f + .03 * g) * (.5 + .5 * k)), k * (.6 + .2 * r) + n01(f) * .22 + n01(g) * .05, 8, .88)      # 4 balok batu
    a, b = X % 128, Y % 128; t = np.minimum(np.minimum(a, 128 - a), np.minimum(b, 128 - b)) + derau(14, 3) * .6; r = rng.uniform(size=16)[((X // 128) * 4 + Y // 128).astype(int)]; k = sm(1.6, 5, t)
    simpan("bahan_5", ab((.74 + .16 * r + .05 * f) * (.52 + .48 * k)), k * (.7 + .07 * r) + n01(f) * .1, 7, .55)                  # 5 ubin
    c, h = helai(9000, (40, 110), (1.4, 3), lambda t, r: np.array([1, .95, .84]) * (.42 + .4 * t + .2 * r), (np.pi / 2, .10), .08); simpan("bahan_6", c, h, 6, .95)      # 6 jerami
    kn = .5 + .25 * np.sin(X / S * 128 * np.pi) + .25 * np.sin(Y / S * 128 * np.pi); simpan("bahan_7", ab(.80 + .12 * kn + .04 * f), kn, 1.6, .95)                        # 7 kain
    simpan("bahan_8", ab(.88 + .05 * f + .03 * derau(30, 3)), n01(f) * .6, 1.4, .30 + .06 * f)                          # 8 logam
    q = Y / S * 8 % 1; r = rng.uniform(size=8)[(Y / S * 8).astype(int)]; k = sm(.02, .07, np.minimum(q, 1 - q))
    simpan("bahan_9", ab((.66 + .22 * r + .07 * s) * (.4 + .6 * k)), k * .6 + n01(s) * .3, 5, .7)                             # 9 papan mendatar
    r0 = np.asarray(Image.open(OUT / "tanah_6_a.png"), float) / 255; l = r0[..., :3].mean(-1); simpan("bahan_10", ab(l / l.mean() * .74), r0[..., 3], 9, .9)      # 10 batu alam

def kartu(nama, gambar):
    k = 4; im = Image.new("RGBA", (256 * k, 256 * k)); gambar(ImageDraw.Draw(im), 256 * k); im = im.resize((256, 256), Image.LANCZOS)
    a = np.asarray(im, float) / 255; al = a[..., 3]; c = a[..., :3] / np.maximum(al, 1e-3)[..., None] if False else a[..., :3]
    # warna tepi dilebarkan supaya mipmap tidak menghitam
    i = nd.distance_transform_edt(al < .5, return_distances=False, return_indices=True); c = c[i[0], i[1]]
    Image.fromarray((np.dstack([c, al]) * 255).clip(0, 255).astype("uint8"), "RGBA").save(OUT / f"{nama}_a.png")

def daun():
    """Kartu gugus daun; kelabu terang, warnanya dari titik."""
    def lembar(d, x, y, a, L, w, t, urat=True, bentuk=.75):
        u = np.linspace(0, 1, 9); q = w * np.sin(np.pi * u ** bentuk); c, s = np.cos(a), np.sin(a)
        f = lambda m: [(x + c * L * b - s * e * m, y + s * L * b + c * e * m) for b, e in zip(u, q)]
        v = lambda z: tuple(int(255 * np.clip(z * e, 0, 1)) for e in (1, 1, .95)) + (255,)
        d.polygon(f(1) + f(0)[::-1], fill=v(t)); d.polygon(f(-1) + f(0)[::-1], fill=v(t * .84))
        if urat: d.line([(x, y), (x + c * L * .95, y + s * L * .95)], fill=v(t * .7), width=max(2, int(w * .1)))
    def gugus(n, L, w, sebar, bentuk=.75):
        def g(d, S_):
            for i in range(n):
                r = S_ * sebar * np.sqrt(rng.uniform()) * (1 - .55 * i / n); a = rng.uniform(0, 2 * np.pi)
                lembar(d, S_ / 2 + r * np.cos(a), S_ / 2 + r * np.sin(a), a + rng.normal(0, .7), S_ * rng.uniform(*L), S_ * rng.uniform(*w), .5 + .5 * i / n * rng.uniform(.8, 1.05), True, bentuk)
        return g
    kartu("daun_0", gugus(64, (.13, .2), (.035, .05), .34))
    def jarum(d, S_):
        for b in range(9):
            a0 = -np.pi / 2 + (b - 4) * .26; x0, y0 = S_ * .5, S_ * .96; L = S_ * (.88 - .05 * abs(b - 4)); 
            for q in np.linspace(.12, 1, 46):
                x, y = x0 + np.cos(a0) * L * q, y0 + np.sin(a0) * L * q
                for s in (-1, 1): e = a0 + s * rng.uniform(.5, .85); l = S_ * .085 * (1.15 - q * .7); v = int(255 * rng.uniform(.5, 1)); d.line([(x, y), (x + np.cos(e) * l, y + np.sin(e) * l)], fill=(v, v, int(v * .95), 255), width=9)
    kartu("daun_1", jarum)
    kartu("daun_2", gugus(30, (.28, .42), (.022, .034), .16, .6))      # bambu
    def bunga(d, S_):
        for i in range(46):
            r = S_ * .4 * np.sqrt(rng.uniform()); a = rng.uniform(0, 6.28); x, y = S_ / 2 + r * np.cos(a), S_ / 2 + r * np.sin(a); q = S_ * rng.uniform(.04, .058); a0 = rng.uniform(0, 6); t = rng.uniform(.78, 1)
            for p in range(5): e = a0 + p * 1.2566; px, py = x + np.cos(e) * q * .62, y + np.sin(e) * q * .62; v = t * (1 - .05 * (p % 2)); d.ellipse([px - q * .55, py - q * .55, px + q * .55, py + q * .55], fill=(int(255 * v), int(244 * v), int(248 * v), 255))
            d.ellipse([x - q * .22, y - q * .22, x + q * .22, y + q * .22], fill=(235, 150, 150, 255))
    kartu("daun_3", bunga)
    def rumput(d, S_):
        for i in range(26):
            x = S_ * rng.uniform(.2, .8); a = -np.pi / 2 + (x / S_ - .5) * 1.3 + rng.normal(0, .16); L = S_ * rng.uniform(.5, .95); w = S_ * rng.uniform(.012, .022); b = rng.normal(0, .5); u = np.linspace(0, 1, 9); an = a + b * u * u; px = x + np.cumsum(np.cos(an)) * L / 9; py = S_ + np.cumsum(np.sin(an)) * L / 9; q = w * (1 - u ** 2)
            for j in range(8):
                v = .35 + .65 * u[j]; d.polygon([(px[j] - q[j], py[j]), (px[j] + q[j], py[j]), (px[j + 1] + q[j + 1], py[j + 1]), (px[j + 1] - q[j + 1], py[j + 1])], fill=(int(255 * v), int(255 * v), int(225 * v), 255))
    kartu("daun_4", rumput)
    kartu("daun_5", gugus(14, (.16, .24), (.05, .07), .30))      # daun jarang, untuk semak

if __name__ == "__main__":
    tanah(); bahan(); daun()
    q = [Image.open(p).convert("RGB").resize((256, 256)) for p in sorted(OUT.glob("*_a.png"), key=lambda p: (p.name.split("_")[0], int(p.name.split("_")[1])))]
    o = Image.new("RGB", (256 * 7, 256 * -(-len(q) // 7)))
    for i, a in enumerate(q): o.paste(a, (i % 7 * 256, i // 7 * 256))
    o.save(OUT / "lembar.png")
    a = np.asarray(Image.open(OUT / "tanah_0_a.png")).astype(float); g = a[..., :3] @ (.3, .59, .11); g = g / g.mean() * 175      # bahan 11: rumput tanpa warna, untuk halaman di dalam bangunan
    Image.fromarray(np.concatenate([np.stack([g] * 3, -1), a[..., 3:]], -1).clip(0, 255).astype("uint8")).save(OUT / "bahan_11_a.png"); Image.open(OUT / "tanah_0_n.png").save(OUT / "bahan_11_n.png")
    for n, s in (("tanah", "a"), ("tanah", "n"), ("bahan", "a"), ("bahan", "n"), ("daun", "a")):      # satu lajur per larik; Godot memotongnya lagi (lihat .import)
        q = [Image.open(p).convert("RGBA") for p in sorted(OUT.glob(f"{n}_*_{s}.png"), key=lambda p: int(p.name.split("_")[1]))]; w, h = q[0].size; o = Image.new("RGBA", (w, h * len(q)))
        for i, a in enumerate(q): o.paste(a, (0, i * h))
        o.save(OUT.parents[2] / f"game/art3d/{n}_{s}.webp", lossless=True, exact=True)
