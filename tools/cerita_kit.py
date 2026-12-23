"""Alat gambar cerita: kanvas 480x270, bentuk lengkung berbayang, cahaya bertingkat, langit, awan, air.
Dipakai cerita_tokoh.py dan cerita_cg.py. Semua tanpa anti-alias; gradasi memakai pola Bayer."""
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as ndi
from make_env import BAYER, C, noise
from palette import RAMP, line_of

W, H = 480, 270


def hx(s):
    return [tuple(int(q[i:i + 2], 16) for i in (0, 2, 4)) for q in s.split()]


# kain dan rambut khas tokoh, gelap -> terang
RAMP.update({
    "laras": hx("2e0d1e 5e1a26 97302c c94f38 ea7d4c ffb878"),
    "bayu": hx("0c1130 18224c 27386e 3b5595 6583bd a9c4e4"),
    "kirana": hx("2a4684 5584bc 86b6e0 b0daf2 daf2fc ffffff"),
    "arga": hx("08070f 14121f 232032 3a354c 5c5670 8d8799"),
    "rambut": hx("0f0c1c 1d1830 302a48 4a4468 726c92 a8a4c4"),
    "rambut_c": hx("120c1a 221a2c 372c42 54465e 7e6c84 b4a0b0"),   # Laras: hitam hangat
    "rambut_b": hx("0a1026 14203e 22345c 32507e 4a74a8 86b0d8"),   # Bayu: biru malam
    "rambut_m": hx("12222c 203a42 34565a 507872 7a9e92 aecabc"),   # Melati semasa hidup: hijau kelabu tua, versi gelap potret gemanya
    "rambut_k": hx("4a4f86 7f8cbc aebcdc d4e0f0 f0f7fc ffffff"),   # Kirana: perak
    "kulit": hx("5a2a35 ae685c dc9a78 f8cda2 fde0c0 fff4e0"),
    "kulit_k": hx("5a4470 a884a4 d8b4bc f3d9d2 fff0e6 ffffff"),
    "merah": hx("3a0a1c 6e1226 a81e30 d83a3c f46a50 ffb088"),
    "tembaga": hx("2c141a 5c2a20 95502c c98440 efb95e ffeca8"),
    "malam": hx("050716 0a0f26 121a3c 1e2b58 32467c 5470a4"),
})


def kurva(pts, tutup=True, n=10):
    """Catmull-Rom. Titik (x, y, 1) = sudut tajam."""
    P = [(p[0], p[1]) for p in pts]
    t = [len(p) > 2 for p in pts]
    k, o = len(P), []
    for i in range(k if tutup else k - 1):
        a, b = np.array(P[i], float), np.array(P[(i + 1) % k], float)
        p = np.array(P[(i - 1) % k] if tutup or i else P[i], float)
        q = np.array(P[(i + 2) % k] if tutup or i + 2 < k else P[(i + 1) % k], float)
        m0 = np.zeros(2) if t[i] else (b - p) / 2
        m1 = np.zeros(2) if t[(i + 1) % k] else (q - a) / 2
        for u in np.arange(n) / n:
            o.append((2 * u**3 - 3 * u**2 + 1) * a + (u**3 - 2 * u**2 + u) * m0 + (-2 * u**3 + 3 * u**2) * b + (u**3 - u**2) * m1)
    if not tutup:
        o.append(np.array(P[-1], float))
    return np.array(o)


def topeng(P, w=W, h=H):
    im = Image.new("1", (w, h))
    ImageDraw.Draw(im).polygon([(float(x), float(y)) for x, y, *_ in P], fill=1)
    return np.array(im)


def tepi_dalam(m):
    return m & ~ndi.binary_erosion(m, border_value=1)


def bayer(w=W, h=H):
    return np.tile(BAYER, (h // 4 + 1, w // 4 + 1))[:h, :w]


class F(C):
    """Lapisan gambar. cahaya = arah menuju cahaya (x, y)."""

    def __init__(s, w=W, h=H, cahaya=(-.7, -.7)):
        super().__init__(w, h)
        s.cahaya = cahaya

    def isi(s, pts, rp, v=3.0, bulat=6, kuat=2.2, garis=True, dalam=None, halus=True, sudut=0):
        """Bentuk berisi dengan bayangan menurut lengkung tepi. -> topeng"""
        m = pts if isinstance(pts, np.ndarray) and pts.dtype == bool else topeng(kurva(pts) if halus else pts, s.w, s.h)
        if dalam is not None:
            m = m & dalam
        if not m.any():
            return m
        f = ndi.gaussian_filter(m.astype(float), bulat)
        gy, gx = np.gradient(f)
        n = -(gx * s.cahaya[0] + gy * s.cahaya[1]) * bulat * 2.5
        s.put(m, rp, np.clip(v + n * kuat, 1, 5))
        if garis:
            s.put(tepi_dalam(m), rp, 0)
        return m

    def gores(s, pts, rp, v, w0=1.0, w1=None, dalam=None, w2=None):
        """Garis lengkung, tebal w0 -> w1 (-> w2)."""
        pj = max(np.hypot(b[0] - a[0], b[1] - a[1]) for a, b in zip(pts, pts[1:]))
        P = kurva(pts, False, max(8, int(pj * 1.6)))
        n = len(P)
        ws = np.interp(np.linspace(0, 1, n), [0, .5, 1] if w2 is not None else [0, 1], [w0, w1 if w1 is not None else w0] + ([w2] if w2 is not None else []))
        m = np.zeros((s.h, s.w), bool)
        for (x, y), w in zip(P, ws):
            if w <= 1.2:
                if w > .3 and 0 <= round(y) < s.h and 0 <= round(x) < s.w:
                    m[round(y), round(x)] = True
            else:
                r = w / 2
                y0, y1, x0, x1 = max(0, int(y - r - 1)), min(s.h, int(y + r + 2)), max(0, int(x - r - 1)), min(s.w, int(x + r + 2))
                if y0 < y1 and x0 < x1:
                    m[y0:y1, x0:x1] |= (s.X[y0:y1, x0:x1] - x) ** 2 + (s.Y[y0:y1, x0:x1] - y) ** 2 <= r * r
        if dalam is not None:
            m &= dalam
        s.put(m, rp, v)
        return m

    def pita(s, pts, rp, v, w0, w1=None, w2=None, kuat=1.6, bulat=3, dalam=None):
        """Goresan tebal bergaris tepi dan berbayang: lengan, selendang, tali."""
        t = F(s.w, s.h)
        return s.isi(t.gores(pts, rp, 3, w0, w1, dalam, w2), rp, v, bulat, kuat)

    def cap(s, x, y, baris, warna):
        """Gambar kecil dari huruf; warna {huruf: (ramp, indeks) atau rgb}."""
        for j, b in enumerate(baris):
            for i, ch in enumerate(b):
                if ch in warna:
                    c = warna[ch]
                    s.dot(x + i, y + j, *(c if isinstance(c[0], str) else ([c] * 6, 0)))

    def rgb(s, m, col):
        s.px[m] = col
        s.a |= m

    def balik(s, x):
        """Cermin mendatar terhadap sumbu x (bulat)."""
        px, a = s.px.copy(), s.a.copy()
        s.px[:], s.a[:] = 0, False
        src = 2 * x - np.arange(s.w)
        k = (src >= 0) & (src < s.w)
        s.px[:, k], s.a[:, k] = px[:, src[k]], a[:, src[k]]
        s.cahaya = (-s.cahaya[0], s.cahaya[1])
        return s

    def pinggir(s, arah, col, tebal=1, dalam=None, peluang=1.0, seed=1):
        """Cahaya tepi: piksel di balik garis luar yang menghadap arah."""
        dx, dy = arah
        luar = ~s.a
        k = np.zeros_like(s.a)
        for t in range(1, tebal + 2):
            k |= np.roll(luar, (-dy * t, -dx * t), (0, 1))
        k &= s.a & ~tepi_dalam(s.a)
        if dalam is not None:
            k &= dalam
        if peluang < 1:
            k &= noise(s.w, s.h, 2, seed) < peluang
        k &= ~((s.px[..., 0] > 120) & (s.px[..., 1] < 90) & (s.px[..., 2] < 90))    # pita dan tali merah tetap merah
        s.px[k] = col

    def warnai(s, kali=(1, 1, 1), tambah=(0, 0, 0), m=None):
        q = np.clip(s.px * np.array(kali, float) + np.array(tambah, float), 0, 255).astype(np.uint8)
        k = s.a if m is None else m & s.a
        s.px[k] = q[k]

    def sinar(s, x, y, r, col, kuat=.6, ry=None, tingkat=6, pangkat=1.6, m=None):
        """Cahaya tambah bertingkat (Bayer), layar 'screen'."""
        d = np.hypot((s.X - x) / r, (s.Y - y) / (ry or r))
        t = np.clip(1 - d, 0, 1) ** pangkat * kuat
        s.layar(t, col, tingkat, m)

    def layar(s, t, col, tingkat=6, m=None):
        t = np.floor(np.clip(t, 0, 1) * tingkat + bayer(s.w, s.h)) / tingkat
        if m is not None:
            t = t * m
        k = (t > 0) & s.a
        p = s.px.astype(float)
        q = 255 - (255 - p) * (1 - np.array(col) / 255.0 * t[..., None])
        s.px[k] = q[k].astype(np.uint8)

    def tutup(s, t, col, tingkat=6, m=None):
        """Selubung warna (kabut, gelap) dengan kadar t bertingkat."""
        t = np.floor(np.clip(t, 0, 1) * tingkat + bayer(s.w, s.h)) / tingkat
        if m is not None:
            t = t * m
        k = (t > 0) & s.a
        q = s.px * (1 - t[..., None]) + np.array(col, float) * t[..., None]
        s.px[k] = q[k].astype(np.uint8)

    def simpan(s, path, warna=None):
        im = Image.fromarray(s.px, "RGB")
        if warna:
            im = im.quantize(warna, method=Image.MAXCOVERAGE, kmeans=2, dither=Image.NONE).convert("RGB")
        im.save(path, optimize=True)


def dith(v, cols, s=1.0, w=W, h=H):
    b = (bayer(w, h) - .5) * s
    return np.array(cols, np.uint8)[np.clip(np.floor(v + b + .5), 0, len(cols) - 1).astype(int)]


def langit(cols, y1=200, pangkat=1.0, y0=0):
    c = F()
    c.a[:] = True
    c.px[:] = dith(np.clip((c.Y - y0) / (y1 - y0), 0, 1) ** pangkat * (len(cols) - 1), cols)
    return c


def bintang(c, n, y1, seed=3, cols="7f86c8 c4ccf4 fff8e6", hindar=None):
    r = np.random.default_rng(seed)
    cs = hx(cols)
    for _ in range(n):
        x, y, b = int(r.integers(0, W)), int(r.random() ** 1.5 * y1), r.random()
        if hindar is not None and hindar[y, x]:
            continue
        c.px[y, x] = cs[0 if b < .6 else 1 if b < .92 else 2]
        if b > .965 and 1 < x < W - 2 and y > 1:
            for a, e in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                c.px[y + e, x + a] = cs[0]


def bulan(c, x, y, r, cols="b9c4e4 d3dcf0 e9eef8 fbfcff", halo=(120, 140, 220), kuat=.5):
    c.sinar(x, y, r * 4.2, halo, kuat, pangkat=2.2)
    d = np.hypot(c.X - x, c.Y - y)
    n = noise(W, H, r / 6, 5) * .6 + noise(W, H, r / 14, 6) * .4
    c.px[d < r] = dith(2.6 + ((c.X - x) * -.6 + (c.Y - y) * -.6) / r * .8 - (n > .64) * 1.0, hx(cols), .5)[d < r]


def awan(c, y0, seed, cols, n, rr, amp=5, datar=2, x0=-20, x1=W + 20, cahaya=(-.55, -.7), pipih=.62):
    """Gumpalan awan bola-bola, belakang ke depan."""
    r = np.random.default_rng(seed)
    q = noise(W, H, 2.0, seed + 1)
    for x, y, a in sorted([(r.uniform(x0, x1), y0 + r.normal(0, amp), r.uniform(*rr)) for _ in range(n)], key=lambda p: p[1]):
        nx, ny = (c.X - x) / a, (c.Y - y) / (a * pipih)
        e = nx * nx + ny * ny + (q - .5) * .34
        m = (e < 1) & (ny < datar)
        v = len(cols) * .27 + (nx * cahaya[0] + ny * cahaya[1] * 1.25 + np.sqrt(np.maximum(0, 1 - e)) * .56) * len(cols) * .54 - np.clip(ny, 0, 1)
        c.px[m] = dith(v, cols, .55)[m]
        c.a |= m


def gumpal(c, y0, th, seed, col, lo, kadar=.6, x0=0, x1=W, sx=22, sy=2.2):
    """Awan tipis atau kabut melintang."""
    q = noise(W, 80, sx, seed, sy)
    for k in range(80):
        y, e = y0 + k - 40, 1 - abs(k - 40) / th
        if e > 0 and 0 <= y < H:
            m = (q[k] * e > lo) & (c.X[0] >= x0) & (c.X[0] < x1)
            c.px[y, m] = c.px[y, m] * (1 - kadar) + np.array(col) * kadar


def gunung(c, puncak, seed, cols, y1, kabut=None, larut=80, kasar=5, cahaya=-1, tajam=1.45, lereng=14.0):
    """Punggung gunung karst; kaki larut dalam warna kabut."""
    pr, ow = np.full(W, 999.0), np.zeros(W)
    j = (noise(W, 1, 2.0, seed)[0] - .5) * kasar + (noise(W, 1, 7, seed + 1)[0] - .5) * kasar * 2
    for px, py, pw in puncak:
        dx = np.abs(c.X[0] - px) / pw
        y = py + (y1 - py) * (1 - np.exp(-dx ** tajam * 1.2)) + j * np.clip(dx * 2, .25, 1)
        k = y < pr
        pr[k], ow[k] = y[k], px
    s, s2 = noise(W, H, 3.2, seed + 2, 9), noise(W, H, 1.3, seed + 3, 3.5)
    side = -cahaya * (c.X - ow[None] + (s - .5) * 34 + np.sin(c.Y * .21) * 3) / lereng
    v = 2.7 - np.clip(side, -1.3, 1.3) + (s2 - .5) * 1.7
    v = np.where((c.Y - pr[None] < 2.2) & (side < .6), 4.4, v)
    m = c.Y >= pr[None]
    col = dith(v, cols, .7).astype(float)
    if kabut is not None:
        t = np.floor(np.clip((c.Y - (y1 - larut)) / larut, 0, 1) ** 1.4 * 6 + bayer()) / 6
        col = col * (1 - t[..., None]) + np.array(kabut) * t[..., None]
    c.px[m] = np.clip(col, 0, 255).astype(np.uint8)[m]
    c.a |= m
    return pr


def air(c, y0, cols, seed=9, pantul=None, y1=H, riak=1.0):
    """Permukaan air mulai garis y0: pantulan bagian atas (kadar pantul) ditambah riak mendatar."""
    n = noise(W, H, 14, seed, 1.0) * .6 + noise(W, H, 5, seed + 1, .7) * .4
    dep = (c.Y - y0) / max(1, y1 - y0)
    v = np.clip(dep, 0, 1) * (len(cols) - 2.2) + (n - .5) * 1.6 * riak
    base = dith(v, cols, .6).astype(float)
    if pantul:
        yy = np.clip(2 * y0 - c.Y - 1, 0, H - 1)
        xx = np.clip(c.X + ((n - .5) * (4 + dep * 26) * riak).astype(int), 0, W - 1)
        base = base * (1 - pantul) + c.px[yy, xx] * pantul
    m = (c.Y >= y0) & (c.Y < y1)
    c.px[m] = base.astype(np.uint8)[m]
    c.a |= m
    return n


def jalur_cahaya(c, x, y0, y1, col, w0=3, w1=16, seed=5, lebat=.55, kadar=.8):
    """Kilau cahaya memantul memanjang di air."""
    r = np.random.default_rng(seed)
    for y in range(int(y0), int(min(H, y1))):
        t = (y - y0) / max(1, y1 - y0)
        w = w0 + (w1 - w0) * t
        for _ in range(1 + int(w * .22)):
            if r.random() < lebat * (1 - t * .6):
                a = int(x + r.normal(0, w * .45)); b = a + int(r.integers(1, 3 + int(w * .45)))
                q = c.px[y, max(0, a):max(0, b)]
                q[:] = q * (1 - kadar) + np.array(col) * kadar


def hujan(c, n, col, seed=4, pj=(5, 12), miring=.25, kadar=.45, m=None):
    r = np.random.default_rng(seed)
    for _ in range(n):
        x, y, l = r.uniform(-10, W + 30), r.uniform(-10, H), r.integers(*pj)
        for k in range(l):
            a, b = int(x - k * miring), int(y + k)
            if 0 <= a < W and 0 <= b < H and (m is None or m[b, a]):
                c.px[b, a] = c.px[b, a] * (1 - kadar) + np.array(col) * kadar


def titik(c, n, cols, kotak, seed=6, besar=.2):
    """Serbuk melayang: salju, bunga api, kunang-kunang."""
    r = np.random.default_rng(seed)
    for _ in range(n):
        x, y = int(r.uniform(kotak[0], kotak[2])), int(r.uniform(kotak[1], kotak[3]))
        col = cols[int(r.integers(len(cols)))]
        k = 2 if r.random() < besar else 1
        c.px[max(0, y):y + k, max(0, x):x + k] = col


def kelopak(c, n, cols, kotak, seed=8):
    r = np.random.default_rng(seed)
    bt = (((0, 0), (1, 0)), ((0, 0), (1, 1)), ((0, 0), (1, 0), (1, 1)), ((0, 0), (0, 1), (1, 0), (1, 1), (2, 1)), ((0, 0),))
    for _ in range(n):
        x, y = int(r.uniform(kotak[0], kotak[2])), int(r.uniform(kotak[1], kotak[3]))
        for i, (a, b) in enumerate(bt[int(r.integers(len(bt)))]):
            if 0 <= x + a < W and 0 <= y + b < H:
                c.px[y + b, x + a] = cols[min(i // 2, len(cols) - 1)]
