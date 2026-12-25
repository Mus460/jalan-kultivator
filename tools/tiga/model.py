"""Bangunan, pohon, dan batu 3D untuk gaya 3D, dari resep yang sama dengan gambar 2,5D (make_iso, benua_sekte, benua_kota).
python tools/tiga/model.py [awalan ...] -> tools/tiga/hasil/<nama>.m3 ; lalu tests/panggang_tiga.gd menjadikannya .res
Bentuk dasar (kotak, atap, tabung, ...) diganti versi segitiga; ruangnya sama: x timur, y selatan, z atas, dalam px."""
import sys
from pathlib import Path
import numpy as np
sys.path.insert(0, str(Path(__file__).parents[1]))
import make_iso as M
import benua_sekte as B
import benua_kota as K
from make_iso import R, Iso
from benua_sekte import Seni

OUT = Path(__file__).parent / "hasil"
PX = np.array([1 / 16, 1 / 19.596, 1 / 16])      # px dunia -> petak; tinggi dibagi 16 * sqrt(1.5) supaya sama panjang di layar
TAU = 2 * np.pi
POLOS, GENTENG, PLESTER, KAYU, BALOK, UBIN, JERAMI, KAIN, LOGAM, PAPAN, KARANG = range(11)
DAUN = 20                                        # 20 + kartu daun: permukaan berlubang
NYALA = {"fire", "qi", "crystal", "bara"}
JENIS = {**dict.fromkeys(("gold", "emas", "metal", "perunggu", "besi", "k_ujung"), LOGAM), **dict.fromkeys(("wood", "redwood", "bark", "k_tiang", "bamboo", "brown"), KAYU),
    **dict.fromkeys(("stone", "marmer", "path", "k_batu", "tulang"), KARANG), **dict.fromkeys(("cloth_r", "k_kain", "k_kain2", "blue", "netral", "merah"), KAIN), **dict.fromkeys(("jerami", "k_jerami"), JERAMI), "grass": 11, "water": 12}
rng = np.random.default_rng(3)

def warna(r, k=3.0):
    c = R[r][int(np.clip(round(k), 0, 5))] / 255 if isinstance(r, str) else np.asarray(r, float) / 255
    g = c @ (.3, .59, .11); return np.clip(g + (c - g) * .76, 0, 1)      # palet piksel terlalu jenuh untuk bahan nyata
def jenis(r): return JENIS.get(r, POLOS)

class Bahan:
    """Bahan bertanda: lapis tekstur, warna, px per ulangan tekstur; tetap bisa dipanggil seperti fungsi aslinya."""
    def __init__(s, f, lapis, ramp, k=3, skala=(48, 48), lumut=0.0, tinggi=None, dinding=None): s.f, s.lapis, s.ramp, s.k, s.skala, s.lumut, s.tinggi, s.dinding = f, lapis, ramp, k, skala, lumut, tinggi, dinding
    def __call__(s, *a): return s.f(*a)
    def ganti(s, **k): b = Bahan(s.f, s.lapis, s.ramp, s.k, s.skala, s.lumut, s.tinggi, s.dinding); b.__dict__.update(k); return b

_a = {n: getattr(M, n) for n in ("polos", "balok", "papan", "ubin", "dinding")}; _lumut, _retak = K.lumut, K.retak
def polos(r, k=3, v=1): return Bahan(_a["polos"](r, k, v), jenis(r), r, k)
def balok(r, bw=9, bh=4): return Bahan(_a["balok"](r, bw, bh), BALOK, r, 3.6, (bw * 4, bh * 8))
def papan(r, tegak=False): return Bahan(_a["papan"](r, tegak), PAPAN, r, 3.4, (-40 if tegak else 40, 32))
def ubin(r): return Bahan(_a["ubin"](r), UBIN, r, 4, (40, 40))
def dinding(pola, kulit="plaster", tiang="redwood", bawah="redwood", kaca="gold", gelap=False): return Bahan(_a["dinding"](pola, kulit, tiang, bawah, kaca, gelap), PLESTER, kulit, 4, dinding=(pola, kulit, tiang, bawah, kaca))
def lumut(ramp, banyak=.62, f=None): f = f if isinstance(f, Bahan) else balok(ramp, 10, 5); return f.ganti(lumut=1.25 - banyak)
def retak(tinggi, mat): mat = mat if isinstance(mat, Bahan) else tebak(mat, 10, 10); return mat.ganti(tinggi=tinggi)
for m in (M, B, K):
    for n, f in dict(polos=polos, balok=balok, papan=papan, ubin=ubin, dinding=dinding, lumut=lumut, retak=retak).items():
        if hasattr(m, n): setattr(m, n, f)
for n, l, r, k in (("air", 12, "water", 3), ("rumput", 11, "grass", 3), ("tanah", KARANG, "lumpur", 3), ("pasir", KARANG, "path", 3), ("tirai_bambu", PAPAN, "jerami", 3)):
    for m in (B, K):
        if hasattr(m, n): setattr(m, n, Bahan(getattr(m, n), l, r, k, (40, 24)))

def tebak(mat, w, h):
    """Bahan tanpa tanda: warna rata-ratanya, kasar halusnya dari ramp yang paling dekat."""
    if isinstance(mat, Bahan): return mat
    a, b = np.meshgrid(np.arange(max(1, int(w))), np.arange(max(1, int(h)))); c, m = mat(a, b, w, h); c = np.broadcast_to(c, a.shape + (3,)); c = c[np.broadcast_to(m, a.shape)] if m is not None else c.reshape(-1, 3)
    c = c.mean(0) if len(c) else np.array([90., 80, 70]); q = min((k for k in R if not k.startswith("ap")), key=lambda k: np.abs(R[k][2:5] - c).sum(-1).min())
    return Bahan(mat, KAIN if q == "cloth_r" else jenis(q), c, 0)

class J:
    """Kumpulan segitiga: posisi, normal, uv, warna, (lapis, lumut + / nyala -)."""
    def __init__(s): s.t = []
    def segi(s, P, N, UV, C, lapis, x=0.0):
        """P (n,3,3); N dan C boleh satu nilai."""
        P = np.asarray(P, float); n = len(P)
        s.t.append(np.concatenate([P, np.broadcast_to(np.asarray(N, float), (n, 3, 3)), np.broadcast_to(np.asarray(UV, float), (n, 3, 2)), np.broadcast_to(np.asarray(C, float), (n, 3, 3)), np.broadcast_to([float(lapis), float(x)], (n, 3, 2))], -1))
    def kisi(s, P, N, UV, C, lapis, x=0.0):
        """Permukaan (a, b, 3) jadi segitiga; N None = dihitung dari bentuknya."""
        P = np.asarray(P, float)
        if N is None:
            u, v = np.gradient(P, axis=0), np.gradient(P, axis=1); N = np.cross(u, v); N = N / np.maximum(np.linalg.norm(N, axis=-1, keepdims=True), 1e-9)
            if (N[..., 2].mean() < 0 and abs(N[..., 2].mean()) > .05): N = -N
        A = [np.broadcast_to(np.asarray(q, float), P.shape[:2] + (d,)) for q, d in ((P, 3), (N, 3), (UV, 2), (C, 3))]
        f = lambda q: np.concatenate([np.stack([q[:-1, :-1], q[1:, :-1], q[1:, 1:]], 2), np.stack([q[:-1, :-1], q[1:, 1:], q[:-1, 1:]], 2)]).reshape(-1, 3, q.shape[-1])
        s.segi(*[f(q) for q in A], lapis, x)
    def muka(s, o, u, v, n, C, lapis, uv0=(0, 0), uv1=(1, 1), x=0.0, ao=(1, 1)):
        """Persegi: pojok o, sisi u dan v; ao = terang di bawah dan atas."""
        o, u, v = (np.asarray(q, float) for q in (o, u, v)); P = np.array([[o, o + v], [o + u, o + u + v]]); UV = np.array([[[uv0[0], uv0[1]], [uv0[0], uv1[1]]], [[uv1[0], uv0[1]], [uv1[0], uv1[1]]]])
        s.kisi(P, n, UV, np.asarray(C) * np.array([[[ao[0]], [ao[1]]]] * 2), lapis, x)
    def balok3(s, a, b, C, lapis, x=0.0, L=40.0):
        """Kotak penuh dari pojok a ke b: lima muka."""
        a, b = np.minimum(a, b).astype(float), np.maximum(a, b).astype(float); d = b - a; X, Y, Z = np.eye(3) * d; q = d / L
        s.muka((a[0], b[1], a[2]), X, Z, (0, 1, 0), C, lapis, (a[0] / L, 0), (a[0] / L + q[0], q[2]), x); s.muka((a[0], a[1], a[2]), X, Z, (0, -1, 0), C, lapis, (0, 0), (q[0], q[2]), x)
        s.muka((b[0], a[1], a[2]), Y, Z, (1, 0, 0), C, lapis, (a[1] / L, 0), (a[1] / L + q[1], q[2]), x); s.muka((a[0], a[1], a[2]), Y, Z, (-1, 0, 0), C, lapis, (0, 0), (q[1], q[2]), x)
        s.muka((a[0], a[1], b[2]), X, Y, (0, 0, 1), C, lapis, (0, 0), (q[0], q[1]), x)
    def putaran(s, cx, cy, z, r, C, lapis, x=0.0, n=0, sb=(1, 1), uv=None):
        """Permukaan putar dari profil z, r."""
        z, r = np.asarray(z, float), np.asarray(r, float); n = n or int(np.clip(r.max() * 2.2 + 6, 8, 36)); t = np.linspace(0, TAU, n + 1)[:, None]
        P = np.stack([cx + r * np.cos(t) * sb[0], cy + r * np.sin(t) * sb[1], np.broadcast_to(z, (n + 1, len(z)))], -1); dz, dr = np.gradient(z), np.gradient(r); l = np.hypot(dz, dr) + 1e-9
        N = np.stack([dz / l * np.cos(t), dz / l * np.sin(t), np.broadcast_to(-dr / l, (n + 1, len(z)))], -1); pj = np.concatenate([[0], np.cumsum(np.hypot(np.diff(z), np.diff(r)))])
        UV = np.stack([np.broadcast_to(t / TAU * max(1, round(TAU * r.max() / 40)), (n + 1, len(z))), np.broadcast_to(pj / 40, (n + 1, len(z)))], -1) if uv is None else uv(t, pj, n)
        s.kisi(P, N, UV, C, lapis, x)

# ---------- pengganti bentuk dasar ----------
def init(s): s.p = []; s.lampu = []; s.sisi = set(); s.ky = 0; s.lebar = 0; s.lampu_depan = []; s.j = J()
Iso.__init__ = init; Iso.hilang = 0
def add(s, *a, **k): Iso.hilang += 1
Iso.add = add

def sisi(s, o, u, n, w, h, mat, g=1.0):
    """Bidang tegak: o pojok kiri bawah, u arah mendatar satuan, n normal."""
    o, u, n, z = (np.asarray(q, float) for q in (o, u, n, (0, 0, 1))); m = tebak(mat, w, h)
    if m.dinding and h > 10: return tembok(s.j, o, u, n, w, h, *m.dinding)
    C = warna(m.ramp, m.k) * g; e0 = (o @ np.abs(u)) / abs(m.skala[0]); q = (w / abs(m.skala[0]), h / m.skala[1])
    if m.tinggi is not None:      # puncaknya patah
        a = np.linspace(0, w, max(3, int(w / 2.5)) + 1); t = np.clip(np.nan_to_num(np.broadcast_to(m.tinggi(np.minimum(np.floor(a), w - 1)), a.shape).astype(float)), 0, h); t = t + rng.uniform(-1.2, 1.2, len(t)) * (t > 0) * (t < h)
        P = o + a[:, None, None] * u + np.stack([t * 0, t], -1)[..., None] * z; UV = np.stack([np.broadcast_to(e0 + a[:, None] / abs(m.skala[0]), (len(a), 2)), np.stack([t * 0, t], -1) / m.skala[1]], -1)
        s.j.kisi(P, n, UV, C, m.lapis, m.lumut); s.j.kisi(P - n * 5, -n, UV, C * .8, m.lapis, m.lumut)
        A = P[:, 1]; s.j.kisi(np.stack([A, A - n * 5], 1), None, np.stack([UV[:, 1], UV[:, 1] + .1], 1), C * 1.05, KARANG, m.lumut); return
    if m.skala[0] < 0: s.j.kisi(np.array([[o, o + z * h], [o + u * w, o + u * w + z * h]]), n, np.array([[[0, 0], [h / 40, 0]], [[0, w / 32], [h / 40, w / 32]]]), C, m.lapis, m.lumut); return
    s.j.muka(o, u * w, z * h, n, C, m.lapis, (e0, 0), (e0 + q[0], q[1]), m.lumut, (.82, 1) if h > 8 else (1, 1))
Iso.selatan = lambda s, x0, x1, y, z0, z1, mat, g=1.0: sisi(s, (x0, y, z0), (1, 0, 0), (0, 1, 0), x1 - x0, z1 - z0, mat, g)
Iso.timur = lambda s, x, y0, y1, z0, z1, mat, g=1.0: sisi(s, (x, y1, z0), (0, -1, 0), (1, 0, 0), y1 - y0, z1 - z0, mat, g)
def atas(s, x0, x1, y0, y1, z, mat):
    m = tebak(mat, x1 - x0, y1 - y0); L = np.abs(m.skala); L = (L[0], L[0]) if m.lapis != PAPAN else L
    s.j.muka((x0, y0, z), (x1 - x0, 0, 0), (0, y1 - y0, 0), (0, 0, 1), warna(m.ramp, m.k), m.lapis if m.lapis != BALOK else UBIN, (x0 / L[0], y0 / L[1]), (x1 / L[0], y1 / L[1]), m.lumut)
Iso.atas = atas

def tembok(j, o, u, n, w, h, pola, kulit, tiang, bawah, kaca):
    """Dinding berangka kayu: plester, umpak papan, jendela berkisi menjorok ke dalam, daun pintu, balok dan siku di atas."""
    z = np.array([0, 0, 1.]); K_ = len(pola); lb = w / K_; ti, ba, ku = warna(tiang, 3), warna(bawah, 2.4), warna(kulit, 4)
    def kt(a0, a1, b0, b1, d0, d1, C, lapis=KAYU, x=0.0): j.balok3(o + u * a0 + z * b0 + n * d0, o + u * a1 + z * b1 + n * d1, C, lapis, x)
    def bd(a0, a1, b0, b1, d, C, lapis, x=0.0, L=60.0, ao=(1, 1)): j.muka(o + u * a0 + z * b0 + n * d, u * (a1 - a0), z * (b1 - b0), n, C, lapis, (a0 / L, b0 / L), (a1 / L, b1 / L), x, ao)
    lp = PLESTER if jenis(kulit) != KAYU else PAPAN; cahaya = np.array([1, .72, .36]); kisi = warna("wood", 2) * .8; tp = h - 7
    bd(0, w, 0, h * .55, 0, ku, lp, ao=(.78, 1)); bd(0, w, h * .55, h, 0, ku, lp, ao=(1, .5))      # teduh di bawah atap
    kt(0, w, 0, 1.2, 0, 1.2, ti * .9)
    for i, c in enumerate(pola):
        a0, a1 = i * lb + 3, (i + 1) * lb; a = a0 + 1.2; b = a1 - 1.2
        if c != "m" and c != "d" and c != "o" and c != "r": bd(a0, a1, 1.2, 6, .4, ba, PAPAN, L=40); kt(a0, a1, 5.4, 6.4, 0, 1, ti)
        if c == "w" and b - a > 4:
            kt(a, b, 7, 8.2, 0, 1.6, ti * .9); kt(a, b, tp, tp + 1.2, 0, 1.4, ti * .9); kt(a, a + 1.1, 7, tp + 1, 0, 1.4, ti * .9); kt(b - 1.1, b, 7, tp + 1, 0, 1.4, ti * .9)
            bd(a + 1, b - 1, 8, tp, .15, cahaya, POLOS, -1.0)
            m = max(3, int((b - a) / 2.6))
            for q in range(1, m): e = a + 1 + (b - a - 2) * q / m; kt(e - .28, e + .28, 8, tp, .1, .75, kisi)
            for q in range(1, 5): e = 8 + (tp - 8) * q / 5; kt(a + 1, b - 1, e - .28, e + .28, .1, .7, kisi)
        elif c == "d":
            m = (a + b) / 2; bd(a, b, 0, tp + 1, .1, ti * .55, KAYU)
            for e0, e1 in ((a, m - .25), (m + .25, b)):
                kt(e0, e1, 0, tp + .5, 0, .8, ti * .85); bd(e0 + 1.2, e1 - 1.2, tp * .42, tp - .8, .86, cahaya, POLOS, -.7)
                for q in range(1, 4): e = e0 + 1.2 + (e1 - e0 - 2.4) * q / 4; kt(e - .25, e + .25, tp * .42, tp - .8, .8, 1.25, kisi)
                for q in range(0, 5): e = tp * .42 + (tp * .58 - .8) * q / 4; kt(e0 + 1, e1 - 1, e - .28, e + .28, .8, 1.25, kisi)
                kt(e0 + 1.2, e1 - 1.2, 2, tp * .36, .7, 1.1, ti)
            j.putaran(*(o + u * m + n * 1.6)[:2], o[2] + np.array([tp * .4, tp * .4 + .7, tp * .4 + 1.4]), [.1, .8, .1], warna("gold", 4), LOGAM)
            kt(a - .6, b + .6, tp + .8, tp + 2.4, 0, 1.6, ti * .9)
        elif c == "o": bd(a, b, 0, tp + 1, .1, (.03, .025, .035), POLOS); kt(a - .4, b + .4, tp + .6, tp + 2, 0, 1.4, ti)
        elif c in "mr":
            ro = min(lb / 2 - 2, h / 2 - 3) if c == "m" else 7; cz = ro + 1 if c == "m" else 7; t = np.linspace(0, TAU, 33); m = (a0 + a1) / 2; T = lambda q, d: o + u * (m + q * np.cos(t))[:, None] + z * np.maximum(cz + q * np.sin(t), 0)[:, None] + n * d
            j.kisi(np.stack([T(0, .5), T(ro, .5)], 1), n, (0, 0), cahaya if c == "m" else (1, .45, .12), POLOS, -1.0 if c == "m" else -2.2); j.kisi(np.stack([T(ro, 1.6), T(ro + 2.4, 1.6)], 1), n, np.stack([np.stack([t, t * 0], -1), np.stack([t, t * 0 + .1], -1)], 1), warna("stone", 4), KARANG)
            if c == "m": kt(m - .4, m + .4, 1, 2 * ro + 1, .5, 1.2, kisi); kt(m - ro, m + ro, cz - .4, cz + .4, .5, 1.2, kisi)
    for i in range(K_ + 1): e = min(i * lb, w - 3); kt(e, e + 3, 0, h, 0, 1.8, ti)
    kt(0, w, h - 4.6, h - 2.4, 0, 2.2, ti * 1.05); kt(0, w, h - 1.6, h, 0, 2.6, ti * .9)
    for e in np.arange(3, w - 2, 6): kt(e, e + 2, h - 4, h - 1.2, 0, 4.2, ti * .8); kt(e + .4, e + 1.6, h - 2.6, h - 1.4, 0, 5.4, warna("gold", 3) if jenis(tiang) == KAYU and tiang != "wood" else ti)

def kotak(s, x0, x1, y0, y1, z0, z1, mat, top=None):
    s.selatan(x0, x1, y1, z0, z1, mat); s.timur(x1, y0, y1, z0, z1, mat); top = top or mat
    m = tebak(top, x1 - x0, y1 - y0); s.atas(x0, x1, y0, y1, z1, m if m.dinding is None else polos(m.ramp))
    if (x1 - x0) > 20 and isinstance(mat, Bahan) and mat.lapis == BALOK and z1 - z0 > 3: C = warna(mat.ramp, 4.2); s.j.balok3((x0 - .8, y1 - 1.5, z1 - 1.4), (x1 + .8, y1 + .8, z1 + .15), C, KARANG); s.j.balok3((x1 - 1.5, y0, z1 - 1.4), (x1 + .8, y1 + .8, z1 + .15), C, KARANG)      # bibir batu
Iso.kotak = kotak

def tabung(s, cx, cy, r, z0, z1, ramp, r1=None, hias=None):
    r1 = r if r1 is None else r1; ny = -1.4 if ramp in NYALA else 0; C = warna(ramp, 3.4); z = np.linspace(z0, z1, 2 if r == r1 else 4)
    s.j.putaran(cx, cy, z, np.interp(z, (z0, z1), (r, r1)), C, jenis(ramp), ny)
    if r1 > .4: s.j.putaran(cx, cy, [z1, z1], [r1, .01], C, jenis(ramp), ny) if False else cakram(s, cx, cy, z1, r1, ramp, 4)
    if z1 - z0 > 24 and jenis(ramp) == KAYU and r > 1.6: s.j.putaran(cx, cy, [z0, z0 + 1, z0 + 2.2, z0 + 3], [r * 1.7, r * 1.75, r * 1.35, r], warna("stone", 4), KARANG)      # umpak
Iso.tabung = tabung

def cakram(s, cx, cy, z, r, ramp, k=4, r0=0, f=None):
    n = int(np.clip(r * 2.2 + 6, 8, 36)); t = np.linspace(0, TAU, n + 1); T = lambda q: np.stack([cx + q * np.cos(t), cy + q * np.sin(t), t * 0 + z], -1)
    P = np.stack([T(r0), T(r)], 1); s.j.kisi(P, (0, 0, 1), P[..., :2] / 40, warna(ramp, k), jenis(ramp), -1.4 if ramp in NYALA else 0)
Seni.cakram = cakram

def bola(s, cx, cy, cz, r, ramp, tinggi=1.0, geser=0):
    u = np.linspace(-np.pi / 2, np.pi / 2, int(np.clip(r * 1.2 + 6, 7, 18))); s.j.putaran(cx, cy, cz + r * tinggi * np.sin(u), r * np.cos(u) + 1e-4, warna(ramp, 3.3 + geser), jenis(ramp), -1.8 if ramp in NYALA else 0)
Iso.bola = bola
if "bola" in K.Kota.__dict__: del K.Kota.bola

def lentera(s, x, y, z, ramp="cloth_r"):
    r = "cloth_r" if ramp in ("cloth_r", "fire") else ramp
    s.j.putaran(x, y, z + np.array([-3.2, -2.6, -1.4, 0, 1.4, 2.6, 3.2]), [1.2, 2.1, 2.9, 3.15, 2.9, 2.1, 1.2], np.array([1, .30, .10]) if r == "cloth_r" else warna(ramp, 4), KAIN, -1.1)
    for q in (-3.6, 3.1): s.j.putaran(x, y, [z + q, z + q + .6], [1.4, 1.4], warna("gold", 4), LOGAM)
    s.j.putaran(x, y, [z + 3.6, z + 7], [.2, .2], warna("wood", 1), KAYU, n=4); s.j.putaran(x, y, [z - 7, z - 3.6], [.5, .25], warna("cloth_r", 3), KAIN, n=5)
    s.lampu.append((x - y, (x + y) / 2 - z, 44))
Iso.lentera = lentera
def lentera2(s, x, y, z, ramp="cloth_r"): lentera(s, x, y, z, ramp); s.cahaya(x, y, z)
Seni.lentera = lentera2

def lereng(j, A, B, C, D, lift, ramp, lapis, x=0.0, ku=32.0, tebal=1.6, nu=0):
    """Satu bidang atap: tepi bawah A-B, tepi atas D-C, melengkung menurut t; lift(P) menaikkan sudut."""
    A, B, C, D = (np.asarray(q, float) for q in (A, B, C, D)); W = np.linalg.norm((B - A)[:2]); nu = nu or max(2, int(W / 5)); u = np.linspace(0, 1, nu + 1)[:, None, None]; t = np.linspace(0, 1, 9)[None, :, None]
    P = (A * (1 - u) + B * u) * (1 - t) + (D * (1 - u) + C * u) * t; e = (B - A) / max(W, 1e-6); dalam = np.linalg.norm(((D + C) / 2 - (A + B) / 2)[:2])
    hz = (C[2] + D[2] - A[2] - B[2]) / 2; P[..., 2] = (A[2] + B[2]) / 2 + hz * (.55 * t + .45 * t * t)[..., 0] + lift(P)
    a = (P - A) @ e; dn = t[..., 0] * np.hypot(dalam, hz); UV = np.stack([a / ku, np.broadcast_to(dn / ku, a.shape)], -1); ny = np.array([e[1], -e[0], 0]) * (1 if (np.array([e[1], -e[0]]) @ ((A + B) / 2 - (C + D) / 2)[:2]) > 0 else -1)
    j.kisi(P, None, UV, warna(ramp, 3) * np.linspace(.92, 1.08, 9)[None, :, None], lapis, x)
    E = P[:, 0]; bw = E - (0, 0, 2.6) - ny * .6; j.kisi(np.stack([bw, E], 1), ny, np.stack([np.stack([a[:, 0] / 40, a[:, 0] * 0], -1), np.stack([a[:, 0] / 40, a[:, 0] * 0 + .06], -1)], 1), warna("wood", 1.6), KAYU)      # lisplang
    j.kisi(np.stack([bw, bw - ny * min(9, dalam * .5) + (0, 0, 2)], 1), (0, 0, -1), np.stack([UV[:, 0], UV[:, 1]], 1), warna("wood", 1) * .6, PAPAN)      # kolong
    if lapis == GENTENG:      # ujung tabung genteng
        for q in np.arange(2, W - 1, 4.0):
            p = np.array([np.interp(q / W, u[:, 0, 0], E[:, i]) for i in range(3)]); th = np.linspace(0, TAU, 7); R_ = lambda r, d: p + e * (r * np.cos(th))[:, None] + np.array([0, 0, 1.]) * (r * np.sin(th) + .5)[:, None] + ny * d
            j.kisi(np.stack([R_(.01, .7), R_(1.25, .7)], 1), ny, (0, 0), warna(ramp, 4), POLOS)
    return P

def bubung(j, P, r, ramp, lapis=POLOS):
    """Tabung sepanjang garis P."""
    P = np.asarray(P, float); d = np.gradient(P, axis=0); d /= np.linalg.norm(d, axis=-1, keepdims=True) + 1e-9; a = np.cross(d, (0, 0, 1)); a /= np.linalg.norm(a, axis=-1, keepdims=True) + 1e-9; b = np.cross(a, d); t = np.linspace(0, TAU, 8)[None, :, None]
    N = a[:, None] * np.cos(t) + b[:, None] * np.sin(t); L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=-1))]); r = np.broadcast_to(r, (len(P),))[:, None, None]
    j.kisi(P[:, None] + N * r, N, np.stack(np.broadcast_arrays(L[:, None] / 40, t[..., 0] / 12), -1), warna(ramp, 3.6), lapis)

def atap(s, x0, x1, y0, y1, z0, h, hip, ramp, naik=5, gaya="genteng", ujung="gold", tepi=3):
    hy = (y1 - y0) / 2; my = (y0 + y1) / 2; hip = min(hip, (x1 - x0) / 2); lapis = {"genteng": GENTENG, "jerami": JERAMI}.get(gaya, KAIN)
    if ramp in ("stone", "marmer", "k_batu"): lapis = KARANG
    lift = lambda P: naik * np.clip(1 - np.hypot(np.minimum(P[..., 0] - x0, x1 - P[..., 0]), np.minimum(P[..., 1] - y0, y1 - P[..., 1])) / 24, 0, 1) ** 2
    a, b, c, d = (x0, y0), (x1, y0), (x1, y1), (x0, y1); k, l = (x0 + hip, my), (x1 - hip, my); z = lambda q, e: (*q, e)
    F = [lereng(s.j, z(d, z0), z(c, z0), z(l, z0 + h), z(k, z0 + h), lift, ramp, lapis), lereng(s.j, z(c, z0), z(b, z0), z(l, z0 + h), z(l, z0 + h), lift, ramp, lapis), lereng(s.j, z(b, z0), z(a, z0), z(k, z0 + h), z(l, z0 + h), lift, ramp, lapis), lereng(s.j, z(a, z0), z(d, z0), z(k, z0 + h), z(k, z0 + h), lift, ramp, lapis)]
    if gaya != "kain":
        for f in F: q = f[0] + (0, 0, .7); bubung(s.j, q, np.linspace(1.7, 1.3, len(q)) if gaya == "genteng" else 1.1, ramp, POLOS if gaya == "genteng" else lapis)
        if gaya == "genteng":
            for f in F: bola(s, *(f[0, 0] + (0, 0, 1.4)), 1.5, ujung or ramp)
    rx0, rx1 = x0 + hip, x1 - hip
    if rx1 - rx0 > 2:
        s.j.balok3((rx0 - 1.5, my - 1.5, z0 + h - 1), (rx1 + 1.5, my + 1.5, z0 + h + 2.4), warna(ramp, 3.4), POLOS if gaya == "genteng" else lapis); bubung(s.j, [(rx0 - 2.4, my, z0 + h + 3.4), (rx0 + 2, my, z0 + h + 2.6), (rx1 - 2, my, z0 + h + 2.6), (rx1 + 2.4, my, z0 + h + 3.4)], 1.7, ramp)
        if ujung:
            for e in (rx0 - 1, rx1 + 1): s.j.putaran(e, my, z0 + h + np.array([2, 4, 5.4, 6.6, 8.6]), [1.9, 2.4, 1.2, 1.6, .1], warna(ujung, 4), LOGAM)
    elif ujung: s.j.putaran((x0 + x1) / 2, my, z0 + h + np.array([-1, 1.5, 3, 5, 6.5, 9, 14]), [3, 2.6, 1.3, 2.3, 1.1, .8, .1], warna(ujung, 4), LOGAM)
Iso.atap = atap
def genteng(s, x0, x1, y0, y1, z, h, ramp, hip=None, **k):
    k.setdefault("naik", s.naik); k.setdefault("ujung", s.ujung); s.atap(x0, x1, y0, y1, z, h, min((y1 - y0) / 2, (x1 - x0) * .42) if hip is None else hip, ramp, **k)
    if s.t == 3: s.j.balok3((x0 + 14, y1 - .4, z - .6), (x1 - 14, y1 + .5, z + .3), warna("gold", 4), LOGAM); s.j.balok3((x1 - .4, y0 + 14, z - .6), (x1 + .5, y1 - 14, z + .3), warna("gold", 4), LOGAM)
Seni.genteng = genteng
def pelana(s, x0, x1, y0, y1, z, h, ramp, gaya="genteng", kulit="plaster", luber=4, hias="wood"):
    my = (y0 + y1) / 2; lapis = {"genteng": GENTENG, "papan": PAPAN}.get(gaya, JERAMI); nol = lambda P: 0
    F = lereng(s.j, (x0, y1, z), (x1, y1, z), (x1, my, z + h), (x0, my, z + h), nol, ramp, lapis); lereng(s.j, (x1, y0, z), (x0, y0, z), (x0, my, z + h), (x1, my, z + h), nol, ramp, lapis)
    t = np.linspace(-1, 1, 17); f = 1 - np.abs(t); Z = z + h * (.55 * f + .45 * f * f); Y = my + t * (y1 - y0) / 2; A = np.stack([np.full(17, x1 - luber), Y, np.full(17, z - 2.)], -1); B_ = np.stack([np.full(17, x1 - luber), Y, Z], -1); G = np.stack([A, B_], 1); s.j.kisi(G, (1, 0, 0), G[..., 1:] / 60, warna(kulit, 3.6) * .85, PLESTER if jenis(kulit) != KAYU else PAPAN)
    for e in (x0, x1): bubung(s.j, np.stack([np.full(17, e), Y, Z + .4], -1), 1.1, hias, KAYU)
    bubung(s.j, [(x0 - .5, my, z + h + .8), (x1 + .5, my, z + h + .8)], 1.8, ramp, POLOS if gaya == "genteng" else lapis)
    if s.ujung:
        for e in (x0, x1): bola(s, e, my, z + h + 2.6, 1.9, s.ujung, 1.2)
Seni.pelana = pelana
def kerucut(s, cx, cy, r, z, h, ramp, n=None, naik=2, puncak=True):
    q = np.linspace(1, .02, 9); t = 1 - q; Z = z + h * (.5 * t + .5 * t ** 2.2) + naik * np.clip(1 - t * 5, 0, 1); lapis = JERAMI if jenis(ramp) == JERAMI else KAIN if jenis(ramp) == KAIN else KARANG if ramp == "sand" else GENTENG
    pr = np.concatenate([[0], np.cumsum(np.hypot(np.diff(Z), np.diff(q * r)))]); m = max(2, round(TAU * r / 32)); s.j.putaran(cx, cy, Z, q * r, warna(ramp, 3), lapis, n=40, uv=lambda t, pj, n: np.stack(np.broadcast_arrays(t / TAU * m, pr / 32), -1)); s.j.putaran(cx, cy, [Z[0] - 2.6, Z[0]], [r - .8, r], warna("wood", 1.6), KAYU)
    if puncak: s.j.putaran(cx, cy, z + h + np.array([-1, 1, 3, 4, 6, 8 + 3 * s.t]), [2, 2.7, 1.4, 1.9, .8, .1], warna("gold", 4), LOGAM)
Seni.kerucut = kerucut

def undak(s, x0, x1, y0, z, r=None):
    r = r or s.batu; n = max(1, round(z / 2.5)); C = warna(r, 4)
    for k in range(n): s.j.balok3((x0, y0 - 1, 0), (x1, y0 + k * 2 + 2, max(z * (n - k - .4) / n, 1)), C * (1 - .03 * (k % 2)), KARANG)
    for x in (x0 - 3, x1): s.j.balok3((x, y0 - 1, 0), (x + 3, y0 + n * 2, z * .55), C, KARANG)
Seni.undak = undak
def tangga(s, x0, x1, z, r="path"):
    n = max(1, int(z // 2.5))
    for k in range(n): s.j.balok3((x0, -1, 0), (x1, (k + 1) * 2.5, max(z * (n - k - .5) / n, 1)), warna(r, 4), KARANG)
M.tangga = tangga
def pagar_garis(s, p, q, z, t, ramp):
    p, q = np.array(p, float), np.array(q, float); L = np.abs(q - p).sum(); C = warna(ramp, 3.6); l = jenis(ramp); d = np.array([.55, .55])
    for a, b in ((t - 1.3, t), (1.6, 2.4)): s.j.balok3((*(p - d), z + a), (*(q + d), z + b), C, l)
    for e in np.arange(0, L + .1, 3.5): c = p + (q - p) * e / max(L, 1e-6); g = e % 10.5 < .1; w = .8 if g else .4; s.j.balok3((*(c - w), z), (*(c + w), z + t + (1.4 if g else -1)), C, l)
def pagar(s, x0, x1, y0, y1, z, ramp="wood", t=7, sisi="st"):
    for c, p, q in (("s", (x0, y1), (x1, y1)), ("u", (x0, y0), (x1, y0)), ("t", (x1, y0), (x1, y1)), ("b", (x0, y0), (x0, y1))):
        if c in sisi: pagar_garis(s, p, q, z, t, ramp)
Seni.pagar = pagar; M.pagar = lambda s, x0, x1, y0, y1, z, ramp="redwood", t=6: pagar(s, x0, x1, y0, y1, z, ramp, t)
def plakat(s, x, y, z, w=20, h=9, r="blue"):
    s.j.balok3((x - w / 2, y - 1, z), (x + w / 2, y + .3, z + h), warna("gold", 3.6), LOGAM); s.j.balok3((x - w / 2 + 1.2, y, z + 1.2), (x + w / 2 - 1.2, y + .6, z + h - 1.2), warna(r, 1.4), KAYU)
    g = np.random.default_rng(int(abs(w * 7 + h)))
    for i in range(3):      # goresan huruf emas
        cx, cz = x + (i - 1) * w * .27, z + h / 2; e = h * .24
        for _ in range(6): a, b = g.uniform(-e, e, 2); q = g.uniform(1, 2.4); tg = g.random() > .5; s.j.balok3((cx + a - (.28 if tg else q / 2), y, cz + b * .8 - (q / 2 if tg else .28)), (cx + a + (.28 if tg else q / 2), y + .95, cz + b * .8 + (q / 2 if tg else .28)), warna("gold", 5), LOGAM)
for m in (M, B, K): m.plakat = plakat

def putar(s, cx, cy, z0, prof, ramp, hias=None, busur=None):
    z, r = np.array(prof, float).T; s.j.putaran(cx, cy, z0 + z, r + 1e-3, warna(ramp, 3.4), jenis(ramp), -1.4 if ramp in NYALA else 0)
    if r[-1] > .5: cakram(s, cx, cy, z0 + z[-1], r[-1], ramp, 3)
Seni.putar = putar
def garis(s, p, q, ramp, k=3, r=1.0):
    P = np.linspace(p, q, 3); d = P[1] - P[0]
    if np.linalg.norm(d) < 1e-6: return
    if abs(d[0]) + abs(d[1]) < 1e-3: P[:, 0] += (0, .01, .02)
    s.j.t_sebelum = len(s.j.t); bubung(s.j, P, r * .55 + .1, ramp, jenis(ramp)); s.j.t[-1][..., 8:11] = warna(ramp, k + .4)
Seni.garis = garis
def kristal(s, cx, cy, z, r, h, ramp="qi", mx=0.0, my=0.0):
    t = np.linspace(0, TAU, 7) + .3
    for a, b, q0, q1 in ((0, .62, .8, 1), (.62, 1, 1, .02)):
        for i in range(6):
            f = lambda th, u, q: (cx + r * q * np.cos(th) + mx * h * u, cy + r * q * np.sin(th) + my * h * u, z + h * u); m = (t[i] + t[i + 1]) / 2
            s.j.kisi([[f(t[i], a, q0), f(t[i], b, q1)], [f(t[i + 1], a, q0), f(t[i + 1], b, q1)]], (np.cos(m) * .9, np.sin(m) * .9, .43 if a else 0), (0, 0), warna(ramp, 3 + i % 3), LOGAM if ramp == "metal" else POLOS, 0 if ramp == "metal" else -(.7 + .25 * (i % 3)))
Seni.kristal = kristal
def cincin(s, cx, cy, cz, r, tb, ramp, bidang="xz", hias=None):
    t = np.linspace(0, TAU, int(np.clip(r * 3, 14, 48))); a, b = r * np.cos(t), r * np.sin(t); P = {"xz": (cx + a, cy + 0 * a, cz + b), "xy": (cx + a, cy + b, cz + 0 * a)}.get(bidang, (cx + a, cy + b * .75, cz + b * .66)); bubung(s.j, np.stack(P, -1) + 1e-4, tb * .5, ramp, jenis(ramp)); s.j.t[-1][..., 12] = -1.4 if ramp in NYALA else 0
Seni.cincin = cincin

# ---------- tumbuhan ----------
def kartu(j, P, N, uk, C, k, g=rng, miring=.6):
    """Kartu daun di titik P menghadap kira-kira N; normalnya N supaya gugusnya membulat."""
    P, N = np.atleast_2d(P), np.atleast_2d(N); n = len(P); F = N * miring + g.normal(size=(n, 3)) * .55; F /= np.linalg.norm(F, axis=-1, keepdims=True); a = np.cross(F, g.normal(size=(n, 3))); a /= np.linalg.norm(a, axis=-1, keepdims=True); b = np.cross(F, a); u = np.broadcast_to(uk, (n,))[:, None] / 2
    Q = [P + a * u * x + b * u * y for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))]; UV = np.array([[0, 0], [1, 0], [1, 1], [0, 1]], float)
    for i in ((0, 1, 2), (0, 2, 3)): j.segi(np.stack([Q[q] for q in i], 1), N[:, None], UV[list(i)][None], np.asarray(C).reshape(-1, 1, 3), DAUN + k)
def daun(s, cx, cy, cz, r, ramp, pipih=.85):
    n = int(np.clip(r * r * 1.1, 14, 130)); g = B.ACAK; u = g.uniform(-.9, 1, n); t = g.uniform(0, TAU, n); q = np.sqrt(1 - u * u); N = np.stack([q * np.cos(t), q * np.sin(t), u], -1); k = {"peach": 3, "pine": 1, "bamboo": 2, "kelopak": 3}.get(ramp, 0)
    C = np.array([warna(ramp, 3)] * n) * (np.clip(.62 + .3 * u + g.uniform(-.1, .12, n), .3, 1.15))[:, None]; kartu(s.j, np.array([cx, cy, cz]) + N * r * np.array([1, 1, pipih]) * g.uniform(.45, 1, n)[:, None], N, np.clip(r * .95, 4, 13), C, k, g)
Seni.daun = daun
def rumpun(s, x, y, z, h, ramp="padi", n=5):
    for i in range(3): a = i * np.pi / 3 + B.ACAK.uniform(0, 1); e = np.array([np.cos(a), np.sin(a), 0]) * h * .6; o = np.array([x, y, z], float); s.j.kisi(np.array([[o - e, o - e + (0, 0, h * 1.15)], [o + e, o + e + (0, 0, h * 1.15)]]), (0, 0, 1), np.array([[[0, 1], [0, 0]], [[1, 1], [1, 0]]]), warna(ramp, 3.6), DAUN + 4)
Seni.rumpun = rumpun
def batu(j, x, y, z, r, C, g, tinggi=.8, x_=0.0, halus=9):
    u = np.linspace(-.5, np.pi / 2, halus); t = np.linspace(0, TAU, halus * 2 + 1); T, U = np.meshgrid(t, u, indexing="ij"); D = np.stack([np.cos(T) * np.cos(U), np.sin(T) * np.cos(U), np.sin(U)], -1)
    q = np.ones(T.shape)
    for _ in range(9): n = g.normal(size=3); n /= np.linalg.norm(n); q = np.minimum(q, g.uniform(.66, .95) / np.maximum(D @ n, .05))      # dipangkas bidang acak: sisi-sisi batu pecah
    q = q * (1 + .05 * np.sin(D @ g.normal(size=3) * 7)); P = np.array([x, y, z]) + D * (q * r)[..., None] * np.array([1.08, .95, tinggi * 1.2]); P[-1] = P[0]
    j.kisi(P, None, np.stack([T / TAU * max(1, round(r / 6)), U * r / 26], -1), C, KARANG, x_)
    N = j.t[-1]; N[..., 3:6] *= np.sign((N[..., 3:6] * (N[..., :3] - (x, y, z))).sum(-1, keepdims=True) + 1e-9)
def karang(s, x, y, r, z=0, ramp="stone", tinggi=.8): batu(s.j, x, y, z, r, warna(ramp, 3.6), B.ACAK, tinggi, .5 if ramp == "k_batu" else 0, 7)
Seni.karang = karang
def panji(s, x, y, z, h, ramp="merah", lb=10, tg=16, lambang=True, tiang="wood"):
    s.tabung(x, y, .8, z, z + h, tiang); bola(s, x, y, z + h + .5, 1.4, "gold"); kain(s, x + 1, x + 1 + lb, y + .8, z + h - 1 - tg, z + h - 1, ramp, .7)
    if lambang: cincin(s, x + 1 + lb / 2, y + 2, z + h - 1 - tg * .45, 2.4, .9, "gold")
Seni.panji = panji
def kain(s, x0, x1, y, z0, z1, ramp, lipat=.9, k=3):
    a = np.linspace(x0, x1, max(4, int((x1 - x0) * 1.2))); b = np.linspace(z0, z1, 5); X, Z = np.meshgrid(a, b, indexing="ij"); G = np.sin((X - x0) * lipat) * .9 * np.linspace(1, .25, 5); P = np.stack([X, y + G, Z], -1); N = np.stack([-np.cos((X - x0) * lipat) * .8 * lipat, X * 0 + 1, X * 0], -1); N /= np.linalg.norm(N, axis=-1, keepdims=True)
    s.j.kisi(P, N, np.stack([X, Z], -1) / 14, warna(ramp, k + .4), KAIN)
Seni.kain = kain
def balik(s, w, d):
    for i, q in enumerate(s.j.t): q = q.copy(); q[..., 0], q[..., 1] = s.j.t[i][..., 1] + d * 8, s.j.t[i][..., 0] - w * 8; q[..., 3], q[..., 4] = s.j.t[i][..., 4], s.j.t[i][..., 3]; s.j.t[i] = q
    return s
K.Kota.balik = balik
def perahu(s, cx, cy, L, z, ramp="bark", layar="k_kain", tinggi=40):
    a = np.linspace(-1, 1, 25)[:, None]; t = np.linspace(-1, 1, 11)[None]; lb = L * .3 * np.sqrt(np.clip(1 - np.abs(a) ** 3, 0, 1)); top = 9 + 9 * np.abs(a) ** 2.6; v = np.abs(t) ** .6
    P = np.stack(np.broadcast_arrays(cx + a * L, cy + t * lb, z + top * v), -1); N = np.stack(np.broadcast_arrays(a * .3, np.sign(t) * .9, 0 * a - .1), -1); s.j.kisi(P, N, np.stack([P[..., 0] / 40, np.broadcast_to(v, P.shape[:2]) / 2], -1), warna(ramp, 3.4), PAPAN)
    D = np.stack(np.broadcast_arrays(cx + a * L * .96, cy + np.array([[-.92, .92]]) * lb, z + 6.), -1); s.j.kisi(D, (0, 0, 1), D[..., :2] / 40, warna("wood", 4), PAPAN)
    for q in (-1, 1): bubung(s.j, np.stack([cx + a[:, 0] * L, cy + q * lb[:, 0], z + top[:, 0]], -1), .8, "wood", KAYU)
    s.tabung(cx - 2, cy, 1.2, z + 6, z + tinggi, "wood"); kain(s, cx - L * .45, cx + L * .45, cy + 2, z + 15, z + tinggi - 2, layar, .25)
K.Kota.perahu = perahu
def busur_api(s, x, y, z, r, h, ramp="bara"):
    for a, b, q in ((0, 0, 1), (-.6, .15, .62), (.6, .15, .72)): s.j.putaran(x + a * r, y + b * r, z + h * q * np.linspace(0, 1, 7), r * .5 * np.array([.5, .9, 1, .8, .5, .25, .02]), (1, .4, .08), POLOS, -2.5)
    s.cahaya(x, y, z + h * .4, 80)
K.Kota.busur_api = busur_api

class Pohon(Seni):
    def __init__(s): super().__init__(1, 1, 2)
def dahan(j, P, r0, r1, C=(.36, .27, .20), lapis=KARANG): bubung(j, P, np.linspace(r0, r1, len(P)), "bark", lapis); j.t[-1][..., 8:11] = C
def pohon(jenis_, i):
    s = Pohon(); j = s.j; g = np.random.default_rng(40 + i * 7 + len(jenis_)); z1 = np.array([0, 0, 1.])
    def lengkung(p, d, L, m=6, l=.16):
        P = [np.array(p, float)]; d = np.array(d, float); d /= np.linalg.norm(d)
        for _ in range(m): d = d + g.normal(size=3) * l + z1 * .05; d /= np.linalg.norm(d); P.append(P[-1] + d * L / m)
        return np.array(P)
    def tajuk(c, r, n, k, w, uk, pipih=.8):
        u = g.uniform(-.85, 1, n); t = g.uniform(0, TAU, n); q = np.sqrt(1 - u * u); N = np.stack([q * np.cos(t), q * np.sin(t), u], -1); d = g.uniform(.35, 1, n) ** .5; C = np.asarray(w) * (.36 + .34 * (u * .5 + .5) + .34 * d + g.uniform(-.09, .1, n))[:, None]; N2 = N * .75 + (c - pusat) / 40; N2 /= np.linalg.norm(N2, axis=-1, keepdims=True)
        kartu(j, c + N * (r * d)[:, None] * (1, 1, pipih), N2, uk * g.uniform(.8, 1.2, n), C, k, g)
    if jenis_ in ("ek", "persik"):
        T = 62 if jenis_ == "ek" else 50; pusat = np.array([0, 0, T * .7]); w = (.30, .43, .15) if jenis_ == "ek" else (1.0, .62, .70); B_ = lengkung((0, 0, -2), (g.normal(0, .12), g.normal(0, .12), 1), T * .5); dahan(j, B_, 3.4, 2.2)
        for a in np.arange(5) * TAU / 5: dahan(j, [(0, 0, 4), (np.cos(a) * 4, np.sin(a) * 4, .8), (np.cos(a) * 8, np.sin(a) * 8, -2)], 1.8, .5)
        for a in np.arange(6) * TAU / 6 + g.uniform(0, 1): D = lengkung(B_[-1 - int(g.integers(0, 2))], (np.cos(a), np.sin(a), g.uniform(.5, 1.1)), T * .32); dahan(j, D, 1.6, .5); tajuk(D[-1], T * .19, 62 if jenis_ == "ek" else 58, 0 if jenis_ == "ek" else 3, np.array(w) * g.uniform(.88, 1.08), 11 if jenis_ == "ek" else 9)
        tajuk(np.array([B_[-1][0], B_[-1][1], T * .84]), T * .22, 90, 0 if jenis_ == "ek" else 3, w, 11 if jenis_ == "ek" else 9)
    elif jenis_ in ("pinus", "pinus_salju"):
        T = 74; w = np.array((.17, .29, .16)); dahan(j, lengkung((0, 0, -2), (0, 0, 1), T, 7, .03), 2.8, .4)
        for q in np.arange(15): 
            z = 13 + q * 4.1; L = (T - z) * .36 + 2; m = max(4, int(11 - q * .5))
            for a in np.arange(m) * TAU / m + q * .8 + g.uniform(-.15, .15, m):      # dahan melandai turun, tiga lembar
                d = np.array([np.cos(a), np.sin(a), 0]); sm = np.cross(d, z1); L2 = L * g.uniform(.85, 1.1); ujung = d * L2 - z1 * L2 * .36; o = np.array([0, 0, z]); lb = L2 * .46 + 1.4; C = w * g.uniform(.78, 1.2) * (.7 + .035 * q)
                for t in (-.5, .5):
                    n = d * .55 + z1 * .75 + sm * t * .5; P = np.array([[o - sm * lb + z1 * lb * t, o + ujung - sm * lb + z1 * lb * t], [o + sm * lb - z1 * lb * t, o + ujung + sm * lb - z1 * lb * t]]); j.kisi(P, n / np.linalg.norm(n), np.array([[[0, 1], [0, 0]], [[1, 1], [1, 0]]]), np.array([[C * .55, C * 1.25]] * 2), DAUN + 1, .9 if jenis_ == "pinus_salju" else 0)
        pusat = np.array([0, 0, 40])
    elif jenis_ == "bambu":
        pusat = np.array([0, 0, 40])
        for b in range(7):
            a, r = g.uniform(0, TAU), g.uniform(1, 7); T = g.uniform(52, 74); P = lengkung((np.cos(a) * r, np.sin(a) * r, -1), (np.cos(a) * .10, np.sin(a) * .10, 1), T, 9, .045); w = np.array((.40, .52, .20)) * g.uniform(.8, 1.1); dahan(j, P, 1.15, .4, w, POLOS)
            for q in P[1:-1]: j.putaran(q[0], q[1], [q[2] - .3, q[2] + .3], [1.35, 1.35], w * .7, POLOS, n=7)
            for q in P[5:]: tajuk(q + g.normal(0, 2, 3), 6, 5, 2, (.36, .50, .16), 12, .7)
    else:      # mati
        pusat = np.zeros(3); B_ = lengkung((0, 0, -2), (.1, 0, 1), 30); dahan(j, B_, 3, 1.6, (.33, .29, .26))
        for a in np.arange(5) * TAU / 5: D = lengkung(B_[-1 - int(g.integers(0, 3))], (np.cos(a), np.sin(a), .8), 20, 5, .3); dahan(j, D, 1.3, .2, (.33, .29, .26)); dahan(j, lengkung(D[2], (np.cos(a + 1), np.sin(a + 1), .6), 9, 4, .3), .6, .1, (.33, .29, .26))
    return s
def batu_alam(i): s = Pohon(); g = np.random.default_rng(90 + i); batu(s.j, 0, 0, 0, 9, (.62, .60, .55), g, .75, .55, 13); batu(s.j, 8, 3, 0, 4, (.6, .58, .54), g, .7, .5); batu(s.j, -6, 6, 0, 3, (.6, .58, .54), g, .7, .5); return s

ALAM = {f"p_{n}{i}": (lambda n=n, i=i: pohon(n, i)) for n in ("ek", "persik", "pinus", "bambu", "pinus_salju", "mati") for i in range(2)} | {f"p_batu{i}": (lambda i=i: batu_alam(i)) for i in range(3)}

def hias(n):
    s = Pohon()
    if n == "lentera": s.lampu_batu(0, 0)
    elif n == "kristal":
        for x, y, r, h, a, b in ((0, 0, 3.4, 26, 0, 0), (-4, 1, 2.2, 16, -.28, .1), (4.4, 1.6, 2.4, 14, .3, .1), (1, -4, 2, 17, .1, -.25), (-1, 4.6, 1.6, 9, -.1, .4)): s.kristal(x, y, -1, r, h, "qi", a, b)
        batu(s.j, 0, 0, 0, 6, (.45, .47, .5), np.random.default_rng(4), .4)
    else:
        batu(s.j, 0, 0, 0, 7, (.42, .40, .40), np.random.default_rng(8), .8, 0, 11)
        for x, y, z in ((-3, 4, 4), (2, 5, 3), (4, 1, 6), (0, 2, 8), (-4, -1, 6)): s.kristal(x, y, z, 1.3, 4, "metal", x * .06, y * .06)
    return s
ALAM |= {f"p_{n}": (lambda n=n: hias(n)) for n in ("lentera", "kristal", "bijih")}

def simpan(nama, s):
    T = np.concatenate(s.j.t); P, N, UV, C, X = T[..., :3], T[..., 3:6], T[..., 6:8], T[..., 8:11], T[..., 11:]
    P = P[..., [0, 2, 1]] * PX; N = N[..., [0, 2, 1]] / PX; N /= np.maximum(np.linalg.norm(N, axis=-1, keepdims=True), 1e-9)
    e1, e2 = P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]; g = np.cross(e1, e2); ok = np.linalg.norm(g, axis=-1) > 1e-9
    d1, d2 = UV[:, 1] - UV[:, 0], UV[:, 2] - UV[:, 0]; de = d1[:, 0] * d2[:, 1] - d1[:, 1] * d2[:, 0]; aman = np.where(np.abs(de) < 1e-12, 1, de); tg = (e1 * d2[:, 1:] - e2 * d1[:, 1:]) / aman[:, None]; bt = (e2 * d1[:, :1] - e1 * d2[:, :1]) / aman[:, None]; tg = np.where(np.abs(de)[:, None] < 1e-12, e1, tg)
    tg = tg[:, None] - N * (tg[:, None] * N).sum(-1, keepdims=True); tg /= np.maximum(np.linalg.norm(tg, axis=-1, keepdims=True), 1e-9); tw = np.where((np.cross(N, tg) * bt[:, None]).sum(-1) < 0, -1., 1.)
    salah = (g * N.mean(1)).sum(-1) > 0; V = np.concatenate([P, N, tg, tw[..., None], UV, C, X], -1); V[salah] = V[salah][:, [0, 2, 1]]      # Godot: muka depan searah jarum jam
    V = V[ok]; lubang = V[:, 0, 15] >= DAUN; B_ = [np.array([0x4d33, 0], "<i4").tobytes()]; jml = 0
    for m in (~lubang, lubang):
        q = V[m].reshape(-1, 17).astype("<f4"); q, i = np.unique(np.round(q, 5), axis=0, return_inverse=True) if len(q) else (q, np.zeros(0, int)); jml += len(i) // 3
        B_.append(np.array([len(q), len(i)], "<i4").tobytes()); B_ += [q[:, a:b].astype("<f4").tobytes() for a, b in ((0, 3), (3, 6), (6, 10), (10, 12), (12, 15), (15, 17))] + [i.astype("<i4").tobytes()]
    (OUT / f"{nama}.m3").write_bytes(b"".join(B_)); return jml

if __name__ == "__main__":
    DIPAKAI = ("aula_runtuh", "sapu", "tiang_runtuh", "tembok_runtuh", "tembok_runtuh_y", "puing", "gapura_runtuh", "patung", "kedai", "lapak", "lapak2", "gubuk")      # yang berdiri di Cloudrest Peak
    semua = {**ALAM, **{n: q[0] for n, q in {**B.ISO, **{f"b_k_{n}": K.ISO[f"b_k_{n}"] for n in DIPAKAI}}.items()}}; pilih = tuple(sys.argv[1:]); tot = 0
    for n, f in semua.items():
        if pilih and not n.startswith(pilih): continue
        Iso.hilang = 0; s = f(); q = simpan(n, s); tot += q; print(f"{n}:{q}" + (f"(tak tertiru {Iso.hilang})" if Iso.hilang else ""), end=" ", flush=True)
    print("\nsegitiga", tot)
