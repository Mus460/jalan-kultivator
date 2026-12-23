"""Alat sintesis dan ukur untuk sfx_make.py. 44100 Hz, float64. Alasan tiap model: ../SFX.md"""
import wave, zlib
from functools import lru_cache
import numpy as np
from scipy import signal as sg
from scipy.ndimage import minimum_filter1d

SR = 44100
TAU = 2 * np.pi
R = np.random.default_rng(0)
def seed(name): R.bit_generator.state = np.random.default_rng(zlib.crc32(name.encode())).bit_generator.state   # objek R tetap: dipakai juga oleh sfx_make
def rnd(a, b): return R.uniform(a, b)
def lrnd(a, b): return float(np.exp(R.uniform(np.log(a), np.log(b))))

# ---------- dasar ----------
def N(sec): return int(round(sec * SR))
def T(sec): return np.arange(N(sec)) / SR
def noise(sec): return R.standard_normal(N(sec))
def u(x): return x / (np.abs(x).max() + 1e-12)
def pts(t, *p): a = np.array(p, float); return np.interp(t, a[:, 0], a[:, 1])
def lpts(t, *p): return np.exp(pts(t, *[(a, np.log(b)) for a, b in p]))
def dec(t, a, d):
    """Serang a detik, luruh eksponensial tetapan d."""
    return np.clip(t / max(a, 1e-4), 0, 1) * np.exp(-np.maximum(t - a, 0) / d)
@lru_cache(None)
def _but(o, q, kind): return sg.butter(o, 20 * 2 ** (q / 48), kind, fs=SR, output="sos")
def lp(x, f, o=2): return sg.sosfilt(_but(o, round(48 * np.log2(min(f, 20000) / 20)), "low"), x, axis=0)    # frekuensi dibulatkan 1/48 oktaf supaya rancangan saringan bisa dipakai ulang
def hp(x, f, o=2): return sg.sosfilt(_but(o, round(48 * np.log2(f / 20)), "high"), x, axis=0)
def bp(x, lo, hi, o=2): return lp(hp(x, lo, o), hi, o)
def mix(sec, *layers):
    """layers = (x, detik, penguatan); x mono atau stereo."""
    st = any(l[0].ndim == 2 for l in layers); y = np.zeros((N(sec), 2) if st else N(sec))
    for x, at, g in layers:
        i = N(at); m = min(len(x), len(y) - i)
        if m > 0: y[i:i + m] += (x[:m, None] if st and x.ndim == 1 else x[:m]) * g
    return y
def pan(x, p): a = (p + 1) * np.pi / 4; return np.stack([x * np.cos(a), x * np.sin(a)], 1) * 1.2
def slow(n, rate, loop=False):
    """Derau pelan -1..1 selebar `rate` Hz; loop = periodik terhadap n."""
    if loop:
        m = max(2, int(rate * n / SR)); k = np.arange(1, m + 1)
        s = np.zeros(n // 2 + 1, complex); s[k] = R.standard_normal(m) + 1j * R.standard_normal(m)
        y = np.fft.irfft(s, n)
    else:
        m = max(4, int(n / SR * rate * 2) + 4); y = np.interp(np.linspace(0, m - 3, n), np.arange(m), R.standard_normal(m))
        k = max(3, int(SR / rate / 4)); y = sg.fftconvolve(np.pad(y, k, "edge"), np.hanning(k) / np.hanning(k).sum(), "same")[k:-k]
    return y / (np.abs(y).max() + 1e-9)

# ---------- spektrum yang bergerak ----------
def shape(x, H, win=1024, loop=False):
    """Saringan berubah waktu lewat STFT. H(t[:,None], f[None,:]) -> penguatan. loop: melingkar."""
    n = len(x); hop = win // 4; L = n / SR
    pad = 4 * win if loop else win
    z = np.concatenate([x[-pad:], x, x[:pad]]) if loop else np.pad(x, pad)
    z = np.pad(z, (0, hop - len(z) % hop + win)); w = np.sqrt(np.hanning(win + 1)[:-1])
    idx = np.arange(0, len(z) - win + 1, hop)
    fr = z[idx[:, None] + np.arange(win)] * w
    t = (idx + win / 2 - pad) / SR; t = t % L if loop else np.clip(t, 0, L)
    f = np.maximum(np.fft.rfftfreq(win, 1 / SR), 1)
    fr = np.fft.irfft(np.fft.rfft(fr) * H(t[:, None], f[None, :]), win) * w
    y = np.zeros(len(z))
    for k in range(4):   # empat lapis tak bertumpuk
        b = fr[k::4]; s = idx[k]; y[s:s + b.size] += b.ravel()
    return y[pad:pad + n] / 2
def bump(f, c, w): return np.exp(-(np.log2(f / c) / w) ** 2)          # w dalam oktaf
def tilt(f, db, ref=1000): return (f / ref) ** (db / 6.02)

def follow(x, e, w=.03):
    """Ratakan naik-turun acak derau lalu pasang lengkung `e`, supaya puncak jatuh tepat pada waktunya."""
    k = np.hanning(N(w)); r = np.sqrt(np.maximum(sg.fftconvolve(x ** 2, k / k.sum(), "same"), 0)); return u(x / (r + r.max() * .03) * e)
def whoosh(sec, peak, top, w=0.55, rise=2.0, fall=1.6, parts=((1, 1), (1.9, .35), (.5, .5)), p=2.6, floor=.16, flut=0.0):
    """Nada aeolian: f = St v/d ikut laju; keras ikut pangkat laju. peak = saat laju tertinggi."""
    t = T(sec)
    def v(t): return np.where(t < peak, np.sin(np.pi / 2 * np.clip(t / peak, 0, 1)) ** rise, np.cos(np.pi / 2 * np.clip((t - peak) / (sec - peak), 0, 1)) ** fall)
    ph = R.uniform(0, TAU)
    def H(t, f):
        c = top * (floor + (1 - floor) * v(t)); g = sum(a * bump(f, c * r, w * (1 if r == 1 else .8)) for r, a in parts)
        return g * (1 + flut * np.sin(TAU * 27 * t + ph)) / np.sqrt(np.maximum(c, 60) / 1000)
    y = shape(noise(sec), H, 512 if peak < .12 else 1024) * v(t) ** p
    return follow(y, v(t) ** p)

# ---------- benda padat: sintesis modal ----------
BAHAN = {  # tan phi (redaman dalam), kerapatan ragam, kemiringan dB/okt
    "baja": (.0012, 1.0, -2), "perunggu": (.0009, 1.0, -4), "es": (.006, 1.1, -3), "batu": (.03, .55, -5), "kayu": (.045, .7, -7), "daging": (.35, .5, -9)}
def modal(f0, sec, mat="batu", modes=None, n=14, hard=6000, tan=None):
    """Jumlah ragam teredam: d = 1/(pi f tan phi). hard = frekuensi sudut pemukul (keras = tinggi)."""
    tp, dens, sl = BAHAN[mat]; tp = tan or tp; t = T(sec); y = np.zeros(len(t))
    rs = modes if modes is not None else np.cumsum(np.r_[1, R.uniform(.35, 1.25, n - 1) * dens])
    for r in rs:
        f = f0 * r * R.uniform(.985, 1.015)
        if f > 15000: continue
        g = tilt(f, sl, f0) / np.sqrt(1 + (f / hard) ** 4) * R.uniform(.5, 1)
        d = 1 / (np.pi * f * tp)
        y += g * np.sin(TAU * f * t + R.uniform(-.5, .5)) * np.exp(-t / min(d, 6))
    k = max(4, int(SR / hard)); y[:k] *= np.linspace(0, 1, k)
    return u(y) * (1 - np.clip((t - sec * .85) / (sec * .15), 0, 1))
def click(sec=.004, lo=800, hi=9000): t = T(.03); return u(bp(noise(.03), lo, hi) * dec(t, .0003, sec))
def thump(f0, f1, d, sec=None, drop=.035, a=.002):
    """Badan bernada turun: massa yang tertumbuk."""
    sec = sec or d * 6; t = T(sec); f = f1 + (f0 - f1) * np.exp(-t / drop)
    ph = TAU * np.cumsum(f) / SR
    y = np.sin(ph) + .35 * np.sin(1.59 * ph + 1) * np.exp(-t / (d * .4)) + bp(noise(sec), f1 * .8, f1 * 5) * .5 * np.exp(-t / (d * .3))
    return u(sat(y * dec(t, a, d), 1.4)) * fade(len(t))
def fade(n, a=.0005, r=.02):
    e = np.ones(n); i, j = max(2, N(a)), min(n // 2, N(r)); e[:i] = np.linspace(0, 1, i); e[-j:] *= np.cos(np.linspace(0, np.pi / 2, j)) ** 2
    return e
def grains(sec, count, make, when=lambda: R.uniform(0, 1), lo=.15, power=2.0, wrap=False, st=False, decay=0.0):
    """Hamburan butir (PhISEM): make() -> x; besar butir acak berpangkat; decay = energi sistem yang habis (per detik)."""
    n = N(sec); y = np.zeros((n, 2) if st else n)
    for _ in range(count):
        x = make() * (lo + (1 - lo) * R.uniform() ** power)
        if st: x = pan(x, rnd(-.9, .9))
        i = int(np.clip(when(), 0, .9999) * n); x = x * np.exp(-decay * i / SR)
        if wrap: np.add.at(y, (np.arange(len(x)) + i) % n, x)
        else: m = min(len(x), n - i); y[i:i + m] += x[:m]
    return y
def pebble(lo=350, hi=1900): return modal(lrnd(lo, hi), rnd(.03, .09), "batu", n=5, hard=5000)
def shard(lo=900, hi=1900):
    """Pecahan es: ragam rendah dan sangat tinggi, wilayah 2-5 kHz dilewati."""
    f = lrnd(lo, hi) if R.uniform() < .45 else lrnd(5600, 9800)
    return modal(f, rnd(.08, .35), "es", modes=(1, 1.47 if f > 5000 else 4.9, 6.3), hard=12000)
def snap(lo=1200, hi=9000): c = lrnd(lo, hi); t = T(.025); return u(bp(noise(.025), c * .7, c * 1.5) * dec(t, .0003, rnd(.0015, .006)))

# ---------- air: gelembung Minnaert ----------
def bubble(r, xi=.1, sec=None):
    """r meter. f = 3/r; redaman 0,13/r + 0,0072 r^-1,5; nada naik sigma = xi d."""
    f, d = 3 / r, .13 / r + .0072 * r ** -1.5
    sec = sec or min(6 / d, .4); t = T(sec)
    ph = f * (t + xi * d * t * t / 2)
    return np.sin(TAU * ph) * np.exp(-d * t) * np.clip(t * f * 1.5, 0, 1) * fade(len(t), .0002, .004)
def bubbles(sec, count, rlo=.0015, rhi=.012, when=lambda: R.uniform(0, 1), wrap=False, st=False, xi=.1, power=2.0, decay=0.0):
    def one():
        r = lrnd(rlo, rhi); return bubble(r, xi * rnd(.3, 2)) * (r / rhi) ** .55
    return grains(sec, count, one, when, .1, power, wrap, st, decay)

# ---------- suara makhluk: sumber-saringan ----------
def glot(f, jit=.02, rough=0.0, shim=.12):
    """Gergaji PolyBLEP bergetar; rough = subharmonik (keras-lembut bergantian)."""
    n = len(f); f = f * (1 + jit * slow(n, 45) + jit * .6 * slow(n, 9))
    ph = np.cumsum(f) / SR; dt = f / SR; p = ph % 1; y = 2 * p - 1
    a = p < dt; b = p > 1 - dt
    q = p[a] / dt[a]; y[a] -= q + q - q * q - 1
    q = (p[b] - 1) / dt[b]; y[b] -= q * q + q + q + 1
    c = np.floor(ph).astype(int); am = R.uniform(1 - shim, 1 + shim, c[-1] + 2)
    am[::2] *= 1 - rough
    return y * am[c], .5 + .5 * np.cos(TAU * p)
def voice(sec, f, env, forms, size=1.0, jit=.02, rough=0.0, breath=.25, bright=-7, mouth=None, dip=True):
    """forms = [(F Hz, lebar Hz, dB)] pada tubuh ukuran 1; tubuh besar = forman lebih rendah. mouth(t) 0..1 membuka F1."""
    t = T(sec); s, pulse = glot(f(t), jit, rough)
    x = s + noise(sec) * breath * (.35 + .65 * pulse)
    mouth = mouth or (lambda t: np.ones_like(t))
    def H(t, f):
        m = mouth(t); g = .03
        for i, (F, B, db) in enumerate(forms):
            c = F / size * ((.62 + .38 * m) if i == 0 else (.85 + .15 * m) if i == 1 else 1)
            g = g + 10 ** (db / 20) / np.sqrt(1 + ((f - c) / (B / size / 2)) ** 2)
        return g * tilt(np.maximum(f, 150), bright + 5, 500)   # +5: pancaran bibir menguatkan nada tinggi
    return follow(shape(x, H, 1024), env(t))
def bell_env(sec, peak, a=1.5, b=1.5):
    return lambda t: np.where(t < peak, np.sin(np.pi / 2 * np.clip(t / peak, 0, 1)) ** a, np.cos(np.pi / 2 * np.clip((t - peak) / (sec - peak), 0, 1)) ** b)

# ---------- api, listrik ----------
def lapping(sec, loop=False, st=1):
    x = noise(sec); n = len(x)
    y = shape(x, lambda t, f: bump(f, 70, 1.3) + .35 * bump(f, 260, 1.0), 2048, loop) if n > 4096 else bp(x, 40, 400)
    return u(np.tanh(u(y) * 2.5) * (.55 + .45 * slow(n, 9, loop)))
def arc(sec, rate, lo=900, hi=9000, jit=.6):
    """Busur listrik: letupan pendek tak beraturan di sekitar `rate` per detik."""
    y = np.zeros(N(sec)); at = 0.0
    while at < sec:
        x = snap(lo, hi) * R.uniform(.2, 1) ** 1.5; i = N(at); m = min(len(x), len(y) - i); y[i:i + m] += x[:m]
        at += max(.0008, (1 / rate) * (1 + jit * R.standard_normal()))
    return u(y)
def thunder(sec, dist, height=900., seg=9., wide=500., bright=1.0):
    """Ribner-Roy: saluran berliku, tiap ruas mengirim gelombang N, tiba sesuai jaraknya; jauh = redup di nada tinggi."""
    m = int(height / seg); big = np.repeat(R.normal(0, seg * 1.5, (m // 14 + 1, 3)), 14, 0)[:m]      # belokan besar: tiap ruas panjang yang tegak lurus = satu gelegar
    d = np.cumsum(R.normal(0, seg * .45, (m, 3)) + big + [0, 0, seg * .8], 0); pos = d + [dist, 0, 0]
    out = []
    for ear in (-1.2, 1.2):
        q = pos - [0, ear * 6, 1.5]; r = np.sqrt((q ** 2).sum(1)); at = (r - r.min()) / 340
        dirn = np.gradient(pos, axis=0); cosv = np.abs((dirn * q).sum(1)) / (np.linalg.norm(dirn, axis=1) * r)
        g = (1 - cosv) ** 3.5 * (r.min() / r) * R.uniform(.4, 1, m)
        y = np.zeros(N(sec))
        for lo, hi in ((0, 1.6), (1.6, 4), (4, 1e9)):
            k = (r / r.min() >= lo) & (r / r.min() < hi) & (at < sec - .05)
            if not k.any(): continue
            imp = np.zeros(N(sec)); np.add.at(imp, (at[k] * SR).astype(int), g[k])
            L = rnd(.006, .009) * (1 + lo * .5); w = np.linspace(1, -1, N(L))
            b = sg.fftconvolve(imp, w)[:N(sec)]
            y += lp(b, max(180, 7000 * bright / (1 + r[k].mean() / 160)), 1)
        out.append(y)
    y = np.stack(out, 1); return y / np.abs(y).max()

# ---------- ruang ----------
_ir = {}
def ir(sec, dark, pre, sd):
    k = (sec, dark, pre, sd)
    if k not in _ir:
        r = np.random.default_rng(sd); t = T(sec * 1.1); y = np.zeros(len(t))
        for lo, hi, m in ((90, 400, 1.1), (400, 1600, 1.0), (1600, 5000, .6), (5000, 14000, .3)):
            y += bp(r.standard_normal(len(t)), lo, hi, 1) * np.exp(-6.9 * t / (sec * m)) / np.sqrt(1 + (lo / dark) ** 2)
        y *= np.clip((t - pre) / .015, 0, 1)
        for _ in range(9): y[N(pre * .5 + r.uniform(.002, .045))] += r.choice((-1, 1)) * 3
        _ir[k] = y / np.sqrt((y ** 2).sum())
    return _ir[k]
RUANG = {"rapat": (.35, 2500, .003), "hutan": (.9, 1800, .018), "lembah": (2.2, 1400, .035), "balai": (2.8, 2600, .02)}
def room(x, name="rapat", wet=.2, st=False, loop=False):
    s, d, p = RUANG[name]; st = st or x.ndim == 2; chans = []
    for c in range(2 if st else 1):
        a = x[:, c] if x.ndim == 2 else x; h = ir(s, d, p, 11 + c)
        if loop:
            m = len(a); H = np.zeros(m); np.add.at(H, np.arange(len(h)) % m, h); w = np.fft.irfft(np.fft.rfft(a) * np.fft.rfft(H), m); chans.append(a + wet * w)
        else: w = sg.fftconvolve(a, h); w[:len(a)] += a / wet; chans.append(w * wet)
    return np.stack(chans, 1) if st else chans[0]
def sat(x, drive=1.5, asym=.0):
    """Jenuh halus dengan pengambilan 2x supaya harmonik tidak melipat."""
    y = sg.resample_poly(x, 2, 1, axis=0); y = np.tanh(y * drive + asym) - np.tanh(asym)
    return sg.resample_poly(y, 1, 2, axis=0)[:len(x)] / np.tanh(drive)

# ---------- ukur ----------
def _k():
    def shelf(f0, G, Q):
        K = np.tan(np.pi * f0 / SR); V = 10 ** (G / 20); Vb = V ** .4996667741545416; a = 1 + K / Q + K * K
        return [(V + Vb * K / Q + K * K) / a, 2 * (K * K - V) / a, (V - Vb * K / Q + K * K) / a, 1, 2 * (K * K - 1) / a, (1 - K / Q + K * K) / a]
    K = np.tan(np.pi * 38.13547087602444 / SR); Q = .5003270373238773; a = 1 + K / Q + K * K
    return np.array([shelf(1681.974450955533, 3.999843853973347, .7071752369554196), [1, -2, 1, 1, 2 * (K * K - 1) / a, (1 - K / Q + K * K) / a]])
KW = _k()
def lufs(x, integrated=False):
    """BS.1770: maksimum jendela 400 ms (bunyi pendek diberi hening), atau rata-rata seluruh berkas untuk loop.
    Mono dihitung sebagai dua kanal sama, seperti Godot memutarnya."""
    y = sg.sosfilt(KW, np.pad(x if x.ndim == 2 else np.stack([x, x], 1), ((0, N(.4)), (0, 0))), axis=0) ** 2
    y = y.sum(1); c = np.cumsum(np.r_[0, y]); w = N(.4); e = y[:len(x)].mean() if integrated else (c[w:] - c[:-w]).max() / w
    return -.691 + 10 * np.log10(e + 1e-12)
def tpeak(x): return 20 * np.log10(np.abs(sg.resample_poly(x, 4, 1, axis=0)).max() + 1e-12)
def mono(x): return x.mean(1) if x.ndim == 2 else x
def psd(x):
    x = mono(x); m = 8192; x = np.pad(x, (0, max(0, m - len(x)))); f, p = sg.welch(x, SR, nperseg=m, noverlap=m // 2, window="hann"); return f, p
def third(x):
    """Tingkat 1/6 oktaf (dB) dan pusatnya."""
    f, p = psd(x); c = 50 * 2 ** (np.arange(0, 52) / 6)
    return c, np.array([10 * np.log10(p[(f >= a * 2 ** (-1 / 12)) & (f < a * 2 ** (1 / 12) + 5.4)].sum() + 1e-16) for a in c])
def harsh(x):
    """Bagian energi (bobot K) di 2-5 kHz, 0..1; dan tonjolan puncak sempitnya terhadap tetangga (dB)."""
    f, p = psd(sg.sosfilt(KW, mono(x))); b = (f >= 2000) & (f <= 5000); c, l = third(x); k = [i for i, a in enumerate(c) if 2000 <= a <= 5000]
    near = np.array([np.median(l[max(0, i - 4):i + 5]) for i in k])
    return p[b].sum() / (p[f > 40].sum() + 1e-20), float((l[k] - near).max())
def centroid(x): f, p = psd(x); return (f * p).sum() / (p.sum() + 1e-20)
def env_ms(x, w=.012):
    """Selubung 12 ms berbobot K: yang terasa keras di telinga, bukan yang besar di gelombang."""
    return np.sqrt(np.convolve(sg.sosfilt(KW, mono(x)) ** 2, np.ones(N(w)) / N(w), "same"))
def small(x): return lufs(hp(x, 200, 4)) - lufs(x)   # dB yang hilang di pengeras laptop (di bawah 200 Hz tak terdengar)

# ---------- penyelesaian ----------
def limit(x, ceil=.79):
    a = np.abs(x) if x.ndim == 1 else np.abs(x).max(1); w = N(.002)
    g = minimum_filter1d(np.minimum(1, ceil / np.maximum(a, 1e-9)), 2 * w + 1)
    g = sg.fftconvolve(np.pad(g, w, "edge"), np.hanning(w * 2 + 1) / w, "valid")
    return np.clip(x * (g if x.ndim == 1 else g[:, None]), -ceil, ceil)
def tame(x, cap, loop=False):
    """Bila 2-5 kHz melebihi bagian `cap`, turunkan lebar dan halus di 3,2 kHz sampai pas."""
    for _ in range(6):
        h = harsh(x)[0]
        if h <= cap: break
        cut = min(9, max(1.0, 10 * np.log10(h * (1 - cap) / (cap * (1 - h) + 1e-9))))
        f = np.fft.rfftfreq(len(x), 1 / SR); g = 10 ** (-cut / 20 * bump(np.maximum(f, 1), 3200, 1.0))
        x = np.fft.irfft(np.fft.rfft(x, axis=0) * (g if x.ndim == 1 else g[:, None]), len(x), axis=0)
    return x
def lean(x, lim):
    """Kurangi beban di bawah 200 Hz (rak orde satu, kausal) sampai bunyi tetap ada di pengeras kecil."""
    for _ in range(14):
        if small(x) >= -lim: break
        x = x - .25 * lp(x, 200, 1)
    return x
def aim(x, pk, tol):
    """Puncak yang terasa harus jatuh pada `pk` ms: bagian lain yang lebih keras diturunkan halus. Balik: x, penurunan terbesar (dB)."""
    e = env_ms(x); a, b = max(0, N((pk - max(tol * .7, 4)) / 1000)), N((pk + tol * .7) / 1000); w = e[a:b + 1].max()
    g = np.minimum(1, .8 * w / np.maximum(e, 1e-9)); g[a:b + 1] = 1; k = np.hanning(N(.02)); g = np.minimum(1, sg.fftconvolve(np.pad(g, len(k), "edge"), k / k.sum(), "same")[len(k):-len(k)])
    return x * (g if x.ndim == 1 else g[:, None]), 20 * np.log10(g.min() + 1e-9)
def master(x, target, cap=.33, loop=False, light=4.5, pk=None, tol=0, name=""):
    if loop:
        f = np.fft.rfftfreq(len(x), 1 / SR); g = 1 / np.sqrt(1 + (28 / np.maximum(f, .1)) ** 4); g[0] = 0
        x = np.fft.irfft(np.fft.rfft(x, axis=0) * (g if x.ndim == 1 else g[:, None]), len(x), axis=0)
        x = tame(x, cap); x = x * 10 ** ((target - lufs(x, True)) / 20)
        return .8 * np.tanh(x / .8)
    x = tame(lean(hp(x, 28), light), cap)
    e = np.abs(x).max(1) if x.ndim == 2 else np.abs(x); last = np.nonzero(e > e.max() * 10 ** (-62 / 20))[0][-1] + 1
    x = x[:last]
    if pk is not None:
        cut = 0
        for _ in range(3): x, c = aim(x, pk, tol); cut += c
        if cut < -5: print(f"  catatan {name}: puncak lain diturunkan {cut:.1f} dB")
    for _ in range(4): x = limit(x * 10 ** ((target - lufs(x)) / 20))
    # ancang-ancang memuncak di ujung: ekornya jangan dipudarkan panjang
    n = len(x); fd = fade(n, .0004, .02 if pk and pk / 1000 > .6 * n / SR else min(.12, n / SR * .15)); fd = fd if x.ndim == 1 else fd[:, None]; x = x * fd; x = x - fd * x.sum(0) / fd.sum()
    return x
def write(path, x):
    d = R.uniform(-.5, .5, x.shape) + R.uniform(-.5, .5, x.shape); q = np.round(x * 32767 + d * (np.abs(x) > 0)).astype("<i2")
    if len(q) and "_loop" not in path: q[0] = 0; q[-1] = 0
    with wave.open(path, "wb") as w: w.setnchannels(x.ndim); w.setsampwidth(2); w.setframerate(SR); w.writeframes(q.tobytes())
def read(path):
    with wave.open(path) as w: a = np.frombuffer(w.readframes(w.getnframes()), "<i2") / 32768; return (a.reshape(-1, 2) if w.getnchannels() == 2 else a), w.getframerate()
