"""Sintesis semua suara & musik -> game/audio/*.wav (22050 Hz, mono, 16 bit).
python tools/make_audio.py [nama ...]     buat (semua / yang disebut), lalu periksa
python tools/make_audio.py --check        hanya periksa berkas yang ada
Loop & musik ditulis ke penyangga melingkar (ekor nada, gema, dan filter FFT membungkus ke awal), jadi sambungannya mulus."""
import os, sys, wave, zlib
import numpy as np

SR = 22050
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "game", "audio")
TAU = 2 * np.pi
rng = np.random.default_rng(1)

# ---------- alat dasar ----------
def T(sec): return np.arange(int(sec * SR)) / SR
def noise(n): return rng.standard_normal(n)
def gain(x, curve):
    """Filter fase nol lewat FFT (melingkar). curve(f) -> penguatan."""
    f = np.fft.rfftfreq(len(x), 1 / SR)
    return np.fft.irfft(np.fft.rfft(x) * curve(f), len(x))
def band(x, lo, hi, order=2):
    def c(f):
        f = np.maximum(f, 1e-3)
        a = 1 / np.sqrt(1 + (lo / f) ** (2 * order)) if lo else 1.0
        return a / np.sqrt(1 + (f / hi) ** (2 * order)) if hi else a
    return gain(x, c)
def peaks(x, ps, dry=1.0):
    """Resonansi: ps = [(frekuensi, lebar relatif, penguatan)]"""
    return gain(x, lambda f: dry + sum(g * np.exp(-(np.log(np.maximum(f, 1) / p) / w) ** 2) for p, w, g in ps))
def curve(n, *pts):
    """Garis patah halus dari (t 0..1, nilai)."""
    p = np.array(pts, float)
    return np.interp(np.linspace(0, 1, n), p[:, 0], p[:, 1])
def fcurve(n, *pts): return np.exp(curve(n, *[(t, np.log(v)) for t, v in pts]))
def osc(f, phase=0.0): return np.sin(TAU * np.cumsum(f) / SR + phase)
def saw(f, bright=1.0, nmax=40):
    """Gergaji aditif tanpa aliasing."""
    ph = TAU * np.cumsum(f) / SR
    y = np.zeros(len(f))
    for k in range(1, nmax + 1):
        if k * f.min() > 9500: break
        y += np.sin(k * ph) / k ** bright * (k * f < 10000)
    return y
def env(n, a, d, curve_=5.0):
    """Serang linier a detik lalu luruh eksponensial dengan tetapan d detik; ujung dipaksa nol."""
    t = np.arange(n) / SR
    e = np.minimum(t / max(a, 1e-4), 1) * np.exp(-np.maximum(t - a, 0) / d)
    k = min(n, int(0.02 * SR))
    e[-k:] *= np.linspace(1, 0, k)
    return e
def sweep(n, f, width=0.45, bands=22):
    """Derau pita yang frekuensi tengahnya bergerak: f larik panjang n (boleh melingkar)."""
    fk = np.geomspace(max(40, f.min() * 0.5), min(10000, f.max() * 2), bands)
    lf, y = np.log(f), np.zeros(n)
    step = np.log(fk[1] / fk[0])
    src = np.fft.rfft(noise(n)); fr = np.maximum(np.fft.rfftfreq(n, 1 / SR), 1)
    for k in fk:
        b = np.fft.irfft(src * np.exp(-(np.log(fr / k) / step) ** 2) / np.sqrt(k / 1000), n)
        y += b * np.exp(-((lf - np.log(k)) / width) ** 2)
    return y / (y.std() + 1e-9)
def add(buf, x, at, g=1.0):
    """Tambah x ke buf pada detik `at`, terpotong di ujung."""
    i = int(at * SR); n = min(len(x), len(buf) - i)
    if n > 0: buf[i:i + n] += x[:n] * g
def wrap(buf, x, at, g=1.0):
    """Tambah x melingkar."""
    i = int(at * SR) % len(buf)
    while len(x):
        n = min(len(x), len(buf) - i)
        buf[i:i + n] += x[:n] * g
        x, i = x[n:], 0
def ir(sec, dark=3500.0, seed=5):
    r = np.random.default_rng(seed); n = int(sec * SR); t = np.arange(n) / SR
    x = r.standard_normal(n) * np.exp(-t * 6.9 / sec)
    lo = band(x, 180, dark); hi = band(x, dark, None) * np.exp(-t * 14 / sec)
    y = lo + hi * 0.5
    y[:int(0.012 * SR)] = 0
    return y / np.sqrt((y ** 2).sum())
def reverb(x, sec=1.6, wet=0.25, loop=False, dark=3500.0):
    h = ir(sec, dark); n = len(x) if loop else len(x) + len(h)
    w = np.fft.irfft(np.fft.rfft(x, n) * np.fft.rfft(h, n), n)
    d = x if loop else np.concatenate([x, np.zeros(len(h))])
    return d + w * wet
def soft(x, drive=1.0): return np.tanh(x * drive) / np.tanh(drive)
def unit(x): return x / (np.abs(x).max() + 1e-9)

# ---------- alat musik ----------
_cache = {}
def hz(midi): return 440.0 * 2 ** ((midi - 69) / 12)
def pluck(f, sec=2.6, bright=0.55, damp=0.9965, pos=0.13, bend=0.0, vib=0.0, body=((210, .5, .9), (430, .4, .6), (1100, .5, .4))):
    """Karplus-Strong. damp per putaran pada 220 Hz; bend = semiton awal yang ditarik ke nada; vib = kedalaman semiton."""
    key = (round(f, 2), sec, bright, damp, pos, bend, vib, body)
    if key in _cache: return _cache[key]
    s = 0.5 - 0.42 * bright              # penghalus dalam putaran (tunda s sampel)
    P = SR / f
    N = int(P - s)
    r = np.random.default_rng(int(f * 100) % 9973)
    ex = r.uniform(-1, 1, N)
    ex = band(ex, 0, 1200 + 8000 * bright, 1)
    ex = ex - np.roll(ex, max(1, int(N * pos)))   # posisi petik
    ex -= ex.mean()
    g = damp ** (220.0 / f)
    n = int(sec * SR); m = n // N + 3
    out = np.empty((m, N)); cur = ex; last = 0.0
    for k in range(m):
        out[k] = cur
        prev = np.empty(N); prev[0] = last; prev[1:] = cur[:-1]
        last = cur[-1]
        cur = g * ((1 - s) * cur + s * prev)
    y = out.ravel()
    t = np.arange(n) / SR
    semi = -bend * np.exp(-t / 0.05) + vib * np.sin(TAU * 5.4 * t) * np.clip((t - 0.18) / 0.25, 0, 1)
    rd = np.cumsum((N + s) / P * 2 ** (semi / 12))
    y = np.interp(rd, np.arange(len(y)), y)
    y = peaks(y, body, 0.7)
    k = int(0.0015 * SR); y[:k] *= np.linspace(0, 1, k)
    y = unit(y); k = int(0.25 * SR); y[-k:] *= np.linspace(1, 0, k) ** 2
    _cache[key] = y
    return y
def zheng(m, v=1.0, sec=2.6, **k): return pluck(hz(m), sec, 0.35 + 0.35 * v, **k) * v
def pipa(m, v=1.0, sec=0.7): return pluck(hz(m), sec, 0.85, 0.985, 0.08, body=((500, .4, .8), (1400, .4, .9), (2600, .4, .5))) * v
def bassz(m, v=1.0, sec=1.6): return pluck(hz(m), sec, 0.3, 0.992, 0.2, body=((90, .5, .9), (180, .5, .7))) * v

def line(notes, spb, glide=0.045):
    """Rangkaian (midi|None, ketukan) -> f(t), amplitudo(t), legato bernapas."""
    n = int(sum(d for _, d in notes) * spb * SR)
    f = np.zeros(n); a = np.zeros(n); at = 0.0
    prev = next(m for m, _ in notes if m is not None)
    for m, d in notes:
        i, j = int(at * SR), min(n, int((at + d * spb) * SR)); at += d * spb
        L = j - i
        if m is None:
            f[i:j] = hz(prev); continue
        t = np.arange(L) / SR
        f[i:j] = hz(m) * 2 ** ((prev - m) / 12 * np.exp(-t / glide))
        rel = min(0.09, d * spb * 0.3)
        a[i:j] = np.minimum(1, 0.35 + t / 0.09) * np.clip((L / SR - t) / rel, 0.12, 1) * (0.82 + 0.18 * np.sin(np.pi * t / (L / SR)))
        prev = m
    k = int(0.03 * SR); w = np.hanning(k); w /= w.sum()
    a = np.convolve(np.pad(a, k), w, "same")[k:-k]
    a[:k] *= np.linspace(0, 1, k); a[-k:] *= np.linspace(1, 0, k)
    return f, a
def vibrato(n, rate, depth):
    t = np.arange(n) / SR
    return 2 ** (depth * np.sin(TAU * rate * t + 0.6 * np.sin(TAU * 0.31 * t)) / 12)
def flute(notes, spb, breath=0.16, vib=0.18, harm=(1, .32, .16, .05, .03)):
    f, a = line(notes, spb); n = len(f)
    f = f * vibrato(n, 5.0, vib)
    ph = TAU * np.cumsum(f) / SR
    y = sum(h * a ** (1 + 0.5 * k) * np.sin((k + 1) * ph) for k, h in enumerate(harm))
    air = sweep(n, np.clip(f * 2, 200, 9000), 0.35) * 0.6 + band(noise(n), 2500, 7000) * 0.5
    return y + air * breath * a ** 1.5 * (1 + 0.2 * osc(np.full(n, 5.0)))
def bowed(notes, spb, vib=0.3, bright=1.0, form=((650, .3, 1.6), (1250, .25, 1.5), (2600, .3, .9))):
    f, a = line(notes, spb, 0.06); n = len(f)
    y = saw(f * vibrato(n, 5.8, vib), bright)
    y += sweep(n, np.clip(f * 5, 300, 9000), 0.5) * 0.08
    return peaks(y, form, 0.35) * a * 0.5
def pad(ms, sec, a=1.2, warm=1100.0):
    """Paduan gesek/suara lembut, memudar di kedua ujung."""
    n = int(sec * SR); t = np.arange(n) / SR; y = np.zeros(n)
    for m in ms:
        for det in (-0.07, 0.05):
            y += saw(np.full(n, hz(m + det)) * vibrato(n, 0.37 + abs(det) * 3, 0.05), 1.3, 14) * (1 + 0.15 * np.sin(TAU * 0.23 * t + m))
    y = band(y, 90, warm, 1)
    return y * np.minimum(1, t / a) * np.minimum(1, (sec - t) / a) / (len(ms) * 2)
def drum(f=75.0, sec=0.8, tone=1.0, slap=0.35):
    t = T(sec); n = len(t)
    fr = f * (1 + 0.9 * np.exp(-t / 0.028))
    y = osc(fr) * np.exp(-t / (0.17 * tone)) + 0.4 * osc(fr * 1.59) * np.exp(-t / (0.08 * tone)) + 0.2 * osc(fr * 2.3) * np.exp(-t / 0.05)
    y += band(noise(n), 300, 3200) * np.exp(-t / 0.012) * slap
    return soft(y * env(n, 0.001, 9), 1.5)
def rim(f=900.0):
    t = T(0.12); return (osc(np.full(len(t), f)) + 0.6 * osc(np.full(len(t), f * 1.53))) * env(len(t), 0.0008, 0.016) + band(noise(len(t)), 1500, 6000) * env(len(t), 0.0005, 0.006) * 0.3
def shaker(sec=0.07):
    n = int(sec * SR); return band(noise(n), 4500, 9500) * env(n, 0.008, 0.02)
def bell(f, sec=1.8, parts=((1, 1, 1), (2.0, .45, .6), (3.01, .3, .4), (4.2, .18, .25), (5.43, .1, .16)), a=0.002):
    t = T(sec)
    return sum(g * np.sin(TAU * f * r * t) * np.exp(-t / (sec * 0.3 * d)) for r, g, d in parts if f * r < 10500) * env(len(t), a, 99)
def gong(f=92.0, sec=5.0):
    t = T(sec); n = len(t); r = np.random.default_rng(3); y = np.zeros(n)
    for k in range(34):
        q = f * (1 + k * 0.53 + r.uniform(-.14, .14)); bloom = 0.02 + k * 0.012
        y += np.sin(TAU * q * t * (1 + 0.002 * np.exp(-t)) + r.uniform(0, TAU)) / (1 + k * 0.28) * (1 - np.exp(-t / bloom)) * np.exp(-t / (1.7 / (1 + k * 0.09)))
    y += band(noise(n), 900, 5000) * (1 - np.exp(-t / 0.08)) * np.exp(-t / 0.5) * 0.5
    return unit(y) * env(n, 0.003, 99)

# ---------- efek tunggal ----------
def bubbles(n, count, lo=350, hi=1600, spread=1.0):
    y = np.zeros(n)
    for _ in range(count):
        d = rng.uniform(0.02, 0.07); m = int(d * SR); f0 = np.exp(rng.uniform(np.log(lo), np.log(hi)))
        add(y, osc(f0 * (1 + np.linspace(0, 0.7, m) ** 2)) * env(m, 0.003, d * 0.35), rng.uniform(0, max(0.01, (n - m) / SR * spread)), rng.uniform(0.2, 1))
    return y
def crackle(n, count, power=2.5, wrapit=False):
    y = np.zeros(n)
    for _ in range(count):
        m = int(rng.uniform(0.003, 0.018) * SR); c = rng.uniform(900, 6500)
        x = band(noise(m + 40), c * 0.6, min(c * 1.6, 10000))[:m] * env(m, 0.0004, m / SR * 0.25)
        (wrap if wrapit else add)(y, unit(x), rng.uniform(0, n / SR), rng.uniform(0.05, 1) ** power)
    return y
def grunt(f0, f1, sec, forms=((620, .22, 3), (1100, .2, 2), (2500, .2, .7))):
    n = int(sec * SR); y = saw(fcurve(n, (0, f0), (.25, f0 * 1.12), (1, f1)) * (1 + 0.02 * band(noise(n), 0, 60) * 5), 0.9)
    return peaks(y + noise(n) * 0.5, forms, 0.1) * env(n, 0.012, sec * 0.45)

def s_slash(v):
    n = int(0.26 * SR); k = [1, 1.18, 0.86][v]
    y = sweep(n, fcurve(n, (0, 900 * k), (.32, 5200 * k), (1, 1300 * k)), .4) * curve(n, (0, 0), (.25, 1), (.5, .45), (1, 0)) ** 1.5
    return y + bell(2900 * k, 0.26, ((1, 1, 1), (1.47, .7, .8), (2.09, .5, .6)), 0.03) * 0.22 * curve(n, (0, 0), (.3, 1), (1, 0))
def s_hit(v):
    n = int(0.24 * SR); k = [1, .85, 1.15][v]
    y = osc(fcurve(n, (0, 210 * k), (.2, 85 * k), (1, 48))) * env(n, .001, .06) * 1.3
    y += band(noise(n), 500 * k, 4500) * env(n, .0008, .016) * 1.1 + band(noise(n), 180, 1100) * env(n, .004, .035) * .9
    return soft(y, 1.6)
def s_hurt(v=0):
    y = np.zeros(int(0.36 * SR)); add(y, s_hit(1), 0, .9); add(y, unit(grunt(205, 120, .3)), 0.02, .8); return y
def s_dash(v=0):
    n = int(0.34 * SR)
    return sweep(n, fcurve(n, (0, 260), (.35, 1700), (1, 320)), .55) * curve(n, (0, 0), (.22, 1), (.5, .5), (1, 0)) ** 1.6 + osc(fcurve(n, (0, 130), (1, 60))) * env(n, .02, .07) * .7
def step(v, lo, hi, d, thud, grains=0, glo=0, ghi=0):
    n = int(0.16 * SR); k = [1, .9, 1.12][v]
    y = band(noise(n), lo * k, hi * k) * env(n, .004, d) + osc(fcurve(n, (0, 150 * k), (1, 70))) * env(n, .002, .025) * thud
    for _ in range(grains): add(y, band(noise(260), glo, ghi) * env(260, .001, .003), rng.uniform(0, .09), rng.uniform(.3, 1.2))
    return y
def s_step(v): return step(v, 500, 3200, .025, .7, 7, 1800, 7000)
def s_step_stone(v): return step(v, 900, 5000, .008, 1.4) + np.pad(rim(620 + 90 * v), (0, 10000))[:int(.16 * SR)] * .35
def s_step_snow(v): return step(v, 300, 1800, .035, .4, 22, 1200, 4500)
def s_step_wood(v): return step(v, 250, 1500, .012, 1.0) + np.pad(rim(290 + 40 * v), (0, 10000))[:int(.16 * SR)] * .9
def s_splash(v):
    n = int(0.62 * SR); y = sweep(n, fcurve(n, (0, 700), (.12, 2600), (1, 900)), .8) * env(n, .008, .11)
    add(y, unit(bubbles(int(.5 * SR), 16 + 4 * v, 300, 1500)), .06, 1.0)
    return y + osc(fcurve(n, (0, 160), (.2, 65), (1, 55))) * env(n, .003, .05)
def s_fire(v=0):
    n = int(0.75 * SR); y = sweep(n, fcurve(n, (0, 250), (.18, 1500), (1, 260)), .75) * curve(n, (0, 0), (.1, 1), (.35, .55), (1, 0)) ** 1.4
    y += band(noise(n), 40, 220) * 3 * env(n, .02, .16)
    return y * (1 + .35 * band(noise(n), 0, 35) * 12) + crackle(n, 34) * 1.6 * curve(n, (0, .2), (.3, 1), (1, .1))
def s_ice(v=0):
    n = int(0.85 * SR); y = band(noise(n), 2500, 9500) * env(n, .001, .02) * 1.3 + crackle(n, 16, 1.5) * env(n, .001, .12)
    for k in range(16):
        f = rng.uniform(1700, 7200); add(y, bell(f, .55, ((1, 1, 1), (2.76, .3, .4))), rng.uniform(0, .16) ** 1.3, rng.uniform(.12, .4))
    return y
def s_bolt(v=0):
    n = int(0.75 * SR); gate = np.repeat(rng.random(n // 90 + 1) ** 3, 90)[:n]
    y = band(noise(n), 1200, 10000) * env(n, .0004, .05) * 1.7 + band(noise(n), 700, 8000) * gate * env(n, .004, .16) * 2.2
    y += soft(saw(fcurve(n, (0, 130), (1, 62)) * (1 + .5 * gate), .6), 2) * gate * env(n, .004, .12) * .6
    return soft(y + osc(fcurve(n, (0, 150), (.3, 50), (1, 38))) * env(n, .003, .16) * 1.4, 1.3)
def s_wind(v=0):
    n = int(0.72 * SR); f = fcurve(n, (0, 450), (.3, 2400), (.55, 1100), (1, 500))
    return (sweep(n, f, .3) + .5 * sweep(n, f * 1.9, .2)) * curve(n, (0, 0), (.2, 1), (.6, .5), (1, 0)) ** 1.5
def s_quake(v=0):
    n = int(1.1 * SR); y = band(noise(n), 28, 130) * env(n, .01, .3) * 3.2 + osc(fcurve(n, (0, 95), (.3, 42), (1, 34))) * env(n, .003, .25) * 1.2
    for _ in range(16):
        m = int(rng.uniform(.04, .1) * SR); c = rng.uniform(180, 900)
        add(y, band(noise(m), c * .6, c * 2) * env(m, .001, .018), rng.uniform(0, .75) ** 1.4, rng.uniform(.4, 1.8))
    return soft(y, 1.2)
def s_pickup(v=0):
    y = np.zeros(int(.5 * SR)); add(y, bell(hz(86), .4), 0, .8); add(y, bell(hz(93), .42), .07, 1); return y
def s_craft(v=0):
    y = np.zeros(int(1.5 * SR)); A = ((1, 1, .5), (1.51, .8, .4), (2.37, .7, .35), (3.19, .5, .3), (4.6, .3, .2))
    for at, f, g in ((0, 1150, .8), (.24, 1180, .7), (.48, 1120, 1)):
        add(y, bell(f, .6, A, .0006), at, g); add(y, band(noise(900), 2000, 9000) * env(900, .0004, .008), at, g * .9); add(y, drum(140, .2), at, g * .5)
    for i, m in enumerate((81, 86, 88, 93)): add(y, bell(hz(m), .8), .62 + i * .055, .4)
    return y
def s_levelup(v=0):
    y = np.zeros(int(1.9 * SR))
    for i, m in enumerate((62, 64, 66, 69, 71, 74, 76, 78, 81, 83, 86)): add(y, zheng(m, .8, 1.5), i * .042, .7)
    add(y, bell(hz(86), 1.3), .47, .7); add(y, bell(hz(90), 1.3), .47, .45); add(y, bell(hz(93), 1.2), .56, .45)
    return reverb(y, .9, .3)
def s_breakthrough(v=0):
    y = np.zeros(int(4.6 * SR)); n = int(1.25 * SR)
    add(y, unit(sweep(n, fcurve(n, (0, 200), (1, 5200)), .5) * np.linspace(0, 1, n) ** 3), 0, .5)
    for i in range(18): add(y, drum(70 + i, .3), 1.2 * (1 - (1 - i / 18) ** 1.7), .1 + .02 * i)
    add(y, gong(73, 3.2), 1.2, .9); add(y, drum(52, 1.2, 2.2), 1.2, 1.1)
    for i, m in enumerate((50, 57, 62, 66, 69, 74, 78, 81, 86, 90, 93)): add(y, zheng(m, 1, 2.4), 1.22 + i * .05, .5)
    add(y, unit(pad((62, 66, 69, 74), 3.1, .5, 2200)), 1.25, .45)
    for i, m in enumerate((86, 90, 93, 98)): add(y, bell(hz(m), 1.8), 1.75 + i * .11, .3)
    return reverb(y, 1.3, .3)
def s_thunder(v=0):
    n = int(3.6 * SR); y = band(noise(n), 700, 7000) * env(n, .001, .07) * 1.0
    r = np.zeros(n)
    for at, g, d in ((0, 1, .5), (.28, .8, .4), (.7, .7, .55), (1.25, .45, .6), (1.9, .25, .55)):
        m = n - int(at * SR); add(r, band(noise(m), 25, 420 / (1 + at)) * env(m, .03 + at * .05, d), at, g)
    return soft(y + r * 3.4, 1.4)
def s_howl(v=0):
    n = int(1.9 * SR); f = fcurve(n, (0, 290), (.16, 560), (.3, 610), (.65, 585), (.85, 470), (1, 330)) * vibrato(n, 5.2, .22)
    y = saw(f, 1.9, 9) + sweep(n, f * 2, .3) * .07
    return reverb(peaks(y, ((620, .35, 1.6), (1250, .3, .7)), .4) * curve(n, (0, 0), (.1, .7), (.3, 1), (.7, .8), (1, 0)), 1.2, .5)
def s_roar(v=0):
    n = int(1.6 * SR); f = fcurve(n, (0, 85), (.15, 135), (.5, 105), (1, 52)); jit = band(noise(n), 0, 50); jit /= jit.std()
    g = saw(f * (1 + .05 * jit), .55, 60) * (.6 + .4 * osc(f * .5)) + sweep(n, f * 7, .8) * 1.1 * (.6 + .4 * osc(np.full(n, 31.)))
    y = peaks(g, ((420, .35, 2.4), (900, .3, 1.9), (2300, .35, .9)), .25) + band(noise(n), 30, 120) * 5
    return reverb(soft(unit(y) * curve(n, (0, 0), (.08, .9), (.35, 1), (1, 0)), 2.6), .8, .25)
def s_click(v=0): return np.pad(rim(1150), (0, 200)) + np.pad(rim(1720) * .4, (0, 200))
def s_denied(v=0):
    y = np.zeros(int(.4 * SR))
    for at, m in ((0, 52), (.13, 46)): add(y, bassz(m, 1, .26), at); add(y, rim(330 - at * 500), at, .5)
    return y
def s_heal(v=0):
    n = int(1.5 * SR); y = np.zeros(n)
    for i, m in enumerate((74, 78, 81, 86, 90)): add(y, bell(hz(m), 1.1, a=.03), i * .09, .55)
    add(y, unit(pad((62, 69, 74), 1.4, .4, 1800)), 0, .5)
    return reverb(y + sweep(n, fcurve(n, (0, 2500), (1, 7000)), .3) * .05 * np.hanning(n), .9, .35)
def s_gong(v=0): y = gong(82, 4.5); add(y, drum(58, 1, 2), 0, .7); return y
def s_death(v=0):
    y = np.zeros(int(3.2 * SR)); add(y, drum(48, 1.4, 2.5), 0, 1.1); add(y, gong(61, 3.1), .02, .7)
    for i, m in enumerate((69, 67, 62, 60, 57, 50)): add(y, zheng(m, .7, 2), .15 + i * .19, .6)
    return reverb(y, 1.4, .4)
def s_talk(v=0):
    y = np.zeros(int(.9 * SR)); add(y, zheng(74, .6, .8), 0, .8); add(y, zheng(81, .5, .8), .07, .7); return y
def s_page(v=0):
    n = int(.24 * SR); return sweep(n, fcurve(n, (0, 1800), (.4, 5200), (1, 2600)), .5) * curve(n, (0, 0), (.2, 1), (.45, .3), (.65, .7), (1, 0)) ** 1.4
def s_bird(v):
    y = np.zeros(int(1.1 * SR)); at = .02
    for f0, f1, d in ([(3300, 4300, .07), (4300, 3500, .09), (3300, 4400, .07), (4500, 3200, .16)], [(2600, 2500, .22), (2150, 2050, .34)], [(4800, 3900, .045)] * 7)[v]:
        n = int(d * SR); add(y, osc(np.linspace(f0, f1, n) * vibrato(n, 28, .25)) * np.hanning(n), at); at += d + (.05 if v != 1 else .09)
    return reverb(y, .7, .35)

# ---------- loop suasana (melingkar) ----------
def lfo(n, *ks):
    """Gelombang periodik terhadap panjang loop, 0..1."""
    t = np.arange(n) / n; y = sum(np.sin(TAU * k * t + p) / (i + 1) for i, (k, p) in enumerate(ks))
    return (y - y.min()) / (y.max() - y.min())
def l_rain():
    n = 8 * SR; y = band(noise(n), 900, 7500, 1) * (.8 + .2 * lfo(n, (2, 0), (5, 1))) + band(noise(n), 200, 700) * .35
    for _ in range(900):
        m = int(rng.uniform(.004, .014) * SR); f = rng.uniform(1200, 5200)
        wrap(y, osc(np.linspace(f, f * 1.25, m)) * env(m, .0006, m / SR * .3), rng.uniform(0, 8), rng.uniform(.3, 2.2) ** 1.5)
    return y
def l_wind():
    n = 12 * SR; g = lfo(n, (1, 0), (3, 1.2), (7, 2.1)); f = 260 * 2 ** (1.6 * g)
    return sweep(n, f, .5) * (.35 + .65 * g) + sweep(n, f * 2.6, .14) * .22 * g ** 2 + band(noise(n), 40, 180) * 1.6 * (.5 + .5 * g)
def l_fire():
    n = 7 * SR; y = band(noise(n), 40, 260) * 2.6 * (.65 + .35 * lfo(n, (5, 0), (13, 1), (29, 2))) + band(noise(n), 400, 2600) * .3 * (.5 + .5 * lfo(n, (9, 1), (17, 0), (41, 2)))
    return y + crackle(n, 330, 4, True) * 3.4
def l_river():
    n = 9 * SR; y = band(noise(n), 250, 1500, 1) * (.8 + .2 * lfo(n, (3, 0), (8, 2))) + band(noise(n), 1500, 5000) * .3 * (.6 + .4 * lfo(n, (5, 1), (11, 0)))
    for _ in range(420):
        d = rng.uniform(.02, .08); m = int(d * SR); f = np.exp(rng.uniform(np.log(280), np.log(1300)))
        wrap(y, osc(f * (1 + np.linspace(0, .5, m) ** 2)) * env(m, .004, d * .35), rng.uniform(0, 9), rng.uniform(.2, 1) ** 2 * 1.8)
    return y
def l_night():
    n = 12 * SR; y = band(noise(n), 200, 900, 1) * .035 * (.5 + .5 * lfo(n, (1, 0), (4, 1)))
    for f, per, g, ph in ((4350, .75, .5, 0), (3820, 1.0, .33, .4), (5100, .6, .2, .15)):   # jangkrik; periode membagi 12 detik
        for i in range(round(12 / per)):
            if rng.random() < .12: continue
            for k in range(3): m = int(.028 * SR); wrap(y, osc(np.full(m, f)) * np.hanning(m), i * per + ph + k * .042, g * rng.uniform(.75, 1))
    for at in (1.7, 2.15, 6.9, 7.4, 7.85, 10.6):   # katak
        m = int(.2 * SR); x = saw(np.linspace(190, 160, m), .8) * (.5 + .5 * osc(np.full(m, 42.))) * np.hanning(m)
        wrap(y, peaks(x, ((520, .3, 2), (1300, .3, 1)), .1), at, .16)
    return reverb(y, .8, .3, True)

# ---------- musik ----------
def deg(scale, root, d): return root + 12 * (d // len(scale)) + scale[d % len(scale)]
def parse(s, scale, root):
    """'5:1.5 4:.5 -:1' -> [(midi|None, ketukan)]"""
    return [(None if a == "-" else deg(scale, root, int(a)), float(b)) for a, b in (w.split(":") for w in s.replace("|", " ").split())]
class Song:
    def __init__(s, bpm, bars, scale, root):
        s.spb = 60 / bpm; s.beats = bars * 4; s.buf = {}; s.n = round(s.beats * s.spb * SR); s.scale, s.root = scale, root
    def bus(s, k): return s.buf.setdefault(k, np.zeros(s.n))
    def put(s, k, x, beat, g=1.0, hum=.006): wrap(s.bus(k), x, max(0, beat * s.spb + rng.normal(0, hum)), g * rng.uniform(.9, 1.06))
    def tune(s, txt, octave=0):
        for bar in txt.split("|"): assert sum(float(w.split(":")[1]) for w in bar.split()) == 4, f"birama tidak penuh: {bar}"
        return parse(txt, s.scale, s.root + 12 * octave)
    def plucked(s, k, txt, beat, g=1.0, octave=0, orn=.3, inst=zheng):
        for m, d in s.tune(txt, octave):
            if m is not None:
                v = rng.uniform(.75, 1)
                if inst is zheng:
                    x = zheng(m, round(v * 5) / 5, 2.8, bend=2.0 if rng.random() < orn else 0., vib=.25 if d >= 1.5 else 0.)
                    if d >= 3: s.put(k, zheng(m - 12, .6), beat + .02, g * .5)      # oktaf
                else: x = inst(m, 1)
                s.put(k, x, beat, g)
            beat += d
    def sung(s, k, fn, txt, beat, g=1.0, octave=0, **kw): wrap(s.bus(k), fn(s.tune(txt, octave), s.spb, **kw), beat * s.spb, g)
    def gliss(s, k, a, b, beat, dur, g=.4):
        st = 1 if b > a else -1; ds = list(range(a, b + st, st))
        for i, d in enumerate(ds): s.put(k, zheng(deg(s.scale, s.root, d), .5, 2.0), beat + dur * (i / len(ds)) ** .85, g * (.5 + .5 * i / len(ds)), .002)
    def mix(s, levels, sec=2.0, wet=.35, dark=3500.):
        """levels: bus -> (rms sasaran, kiriman gema)"""
        dry = np.zeros(s.n); send = np.zeros(s.n)
        for k, (g, w) in levels.items():
            x = s.buf[k]; a = np.abs(x); x = x / (np.sqrt((x[a > a.max() * .02] ** 2).mean()) + 1e-9) * g
            dry += x; send += x * w
        return band(dry + reverb(send, sec, 1, True, dark) * wet - send * wet, 35, 10000)

GONG = (0, 2, 4, 7, 9); YU = (0, 3, 5, 7, 10); GELAP = (0, 1, 5, 7, 10)
def m_day():
    s = Song(76, 20, GONG, 62)
    A = "5:1.5 4:.5 3:1 2:1 | 3:3 -:1 | 2:1.5 3:.5 4:1 5:1 | 3:4"
    A2 = "5:1.5 6:.5 7:1 6:1 | 5:2 4:1 3:1 | 2:1 1:1 2:.5 3:.5 1:1 | 0:4"
    B = "7:2 6:1 5:1 | 6:1.5 5:.5 4:2 | 5:1 4:.5 3:.5 2:1 3:1 | 1:3 -:1"
    C = "3:1 5:1 6:1.5 7:.5 | 8:2 7:1 6:1 | 5:.5 6:.5 5:.5 4:.5 3:1 5:1 | 6:3 -:1"
    s.plucked("lead", A, 0); s.plucked("lead", A2, 16)
    s.sung("suling", flute, B, 32); s.sung("suling", flute, C, 48); s.sung("suling", flute, A2, 64)
    s.plucked("lead", "-:3 9:.5 8:.5 | -:4 | -:3 7:.5 6:.5 | 5:1 3:1 6:1 8:1 | -:2 8:1 10:1 | -:4 | -:2 5:.5 6:.5 8:1 | -:1 8:1 6:1 5:1", 32, .6)
    s.plucked("lead", A2, 64, .6, 0, .1)
    roots = [0, 3, 1, 3, 0, 4, 1, 0, 4, 3, 2, 1, 0, 4, 3, 1, 0, 4, 1, 0]
    for b, r in enumerate(roots):
        pat = (0, 2, 3, 5, 7, 5, 3, 2) if b % 2 == 0 else (0, 3, 5, 6, 8, 6, 5, 3)
        for i, p in enumerate(pat):
            if b < 4 and i % 2: continue
            s.put("iring", zheng(deg(GONG, 50, (r - 5 if r > 3 else r) + p), .4, 2.4), b * 4 + i * .5, 1 if i == 0 else .62)
        s.put("bas", bassz(deg(GONG, 38, r), 1, 2.4), b * 4)
        ch = (r, r + 2, r + 3)
        wrap(s.bus("pad"), pad([deg(GONG, 50, c) for c in ch], 5 * s.spb, .9), (b * 4 - .5) * s.spb)
        if b >= 8:
            for i, (at, g) in enumerate(((0, 1), (1.5, .45), (2, .7), (3.5, .4))): s.put("gendang", drum(105 if i % 2 == 0 else 150, .5, .7, .2), b * 4 + at, g)
            for i in range(8): s.put("kocok", shaker(), b * 4 + i * .5, 1 if i % 2 else .5)
    s.gliss("lead", 2, 12, 30.8, 1.1, .35); s.gliss("lead", 12, 4, 63, .9, .28); s.gliss("lead", 0, 9, 78.8, 1.1, .25)
    return s.mix({"lead": (.12, .8), "suling": (.105, 1), "iring": (.05, .7), "bas": (.06, .2), "pad": (.032, .8), "gendang": (.05, .5), "kocok": (.009, .5)})
def m_night():
    s = Song(60, 13, YU, 57)
    s.sung("xiao", flute, "0:3 2:1 | 3:4 | 4:1.5 3:.5 2:2 | 0:3 -:1", 4, vib=.24, breath=.26, harm=(1, .18, .12, .02))
    s.sung("xiao", flute, "5:2 4:1 3:1 | 4:3 -:1 | 3:1 2:1 1:1 2:1 | 0:4", 28, vib=.24, breath=.26, harm=(1, .18, .12, .02))
    s.plucked("lead", "-:4 | -:2 8:1 7:1 | -:4 | -:2 5:.5 7:.5 8:1 | -:2 10:2", 4, .7, 0, .5)
    s.plucked("lead", "5:2 7:1 8:1 | 7:2 5:2", 20, 1, 0, .6)
    s.plucked("lead", "-:4 | -:2 7:.5 8:.5 9:1 | -:4 | -:1 7:1 8:1 5:1 | 3:2 0:2 | -:4", 28, .7, 0, .5)
    for b, r in enumerate([0, 0, 3, 2, 0, 4, 2, 0, 4, 1, 0, 3, 0]):
        for at, p in ((0, 0), (1, 3), (2, 5), (3, 7 if b % 2 else 6)): s.put("iring", zheng(deg(YU, 45, r + p - (5 if r > 2 else 0)), .3, 2.8), b * 4 + at, 1 if at == 0 else .55, .015)
        wrap(s.bus("pad"), pad([deg(YU, 45, c + r - (5 if r > 2 else 0)) for c in (0, 3, 5)], 5.4 * s.spb, 1.5, 700), (b * 4 - .7) * s.spb)
        if b % 2 == 0: s.put("lonceng", bell(hz(deg(YU, 81, (r + b) % 5)), 2.6, a=.01), b * 4 + 2.5)
    s.put("gong", gong(55, 5), 0); s.put("gong", gong(55, 5), 28, .6); s.gliss("lead", 12, 2, 48.4, 2.0, .22)
    return s.mix({"xiao": (.125, 1), "lead": (.085, 1), "iring": (.055, .8), "pad": (.045, .8), "lonceng": (.018, 1.2), "gong": (.03, .6)}, 3.0, .5, 2600.)
def m_battle():
    s = Song(138, 28, YU, 64)
    A = "5:1 5:.5 4:.5 3:1 4:1 | 5:1.5 7:.5 6:2 | 5:1 4:.5 3:.5 2:1 3:1 | 0:3 -:1"
    A2 = "5:1 5:.5 4:.5 3:1 4:1 | 5:1.5 7:.5 8:2 | 7:1 6:.5 5:.5 4:1 3:1 | 5:3 -:1"
    B = "8:2 7:1 6:1 | 7:1.5 6:.5 5:2 | 6:1 5:.5 4:.5 3:1 5:1 | 4:3 3:1"
    s.sung("erhu", bowed, A, 16); s.sung("erhu", bowed, A2, 32); s.sung("erhu", bowed, B, 48); s.sung("erhu", bowed, A2, 64)
    s.plucked("pipa2", A, 80, 1, 0, 0, pipa); s.sung("suling", flute, B, 48, .8, 0, breath=.22); s.sung("suling", flute, A, 80, 1); s.sung("erhu", bowed, "-:4 | -:4 | 0:1 2:1 3:1 4:1 | 5:4", 96)
    for b, r in enumerate([0, 0, 0, 4, 0, 1, 2, 0, 0, 1, 4, 0, 2, 3, 1, 4, 0, 1, 4, 0, 0, 1, 2, 0, 0, 0, 3, 4]):
        rr = r - 5 if r > 2 else r; quiet = b in (24, 25)
        for i, p in enumerate((0, 5, 3, 5, 0, 5, 4, 5, 0, 5, 3, 5, 2, 3, 4, 3)):
            s.put("pipa", pipa(deg(YU, 52, rr + p), 1, .35), b * 4 + i * .25, 1 if i % 4 == 0 else .55, .003)
        if not quiet:
            for at in (0, 1.5, 2, 3, 3.5): s.put("bas", bassz(deg(YU, 40, rr) - (12 if deg(YU, 40, rr) > 46 else 0), 1, .7), b * 4 + at, 1 if at in (0, 2) else .7, .003)
        big = ((0, 1), (.75, .6), (1.5, .8), (2.5, .9), (3, .5)) if b % 2 == 0 else ((0, 1), (.75, .6), (1.5, .8), (2, .6), (2.5, .9), (3.25, .7), (3.5, .8), (3.75, .9))
        for at, g in big: s.put("tambur", drum(72, .7, 1.1, .5), b * 4 + at, g * (.5 if quiet else 1), .003)
        if b >= 4:
            for i in range(16): s.put("rim", rim(1050 if i % 4 else 800), b * 4 + i * .25, (1, .3, .5, .35)[i % 4] * (1.6 if i in (4, 12) else .8), .002)
            for i in range(8): s.put("kocok", shaker(.05), b * 4 + i * .5 + .25, .8, .002)
        wrap(s.bus("pad"), pad([deg(YU, 52, rr + c) for c in (0, 3, 5)], 4.8 * s.spb, .25, 1300), b * 4 * s.spb)
    for b in (0, 16, 48, 80): s.put("gong", gong(98, 3), b, .8)
    for i in range(16): s.put("tambur", drum(95, .3, .7, .6), 108 + i * .25, .3 + .045 * i, .002)
    return s.mix({"erhu": (.095, .8), "suling": (.05, .8), "pipa": (.05, .3), "pipa2": (.08, .5), "bas": (.085, .1), "tambur": (.15, .3), "rim": (.035, .3), "kocok": (.012, .2), "pad": (.035, .6), "gong": (.03, .5)}, 1.3, .3)
def m_boss():
    s = Song(104, 24, GELAP, 50); brass = dict(vib=.12, bright=1.15, form=((300, .5, 1.6), (700, .4, 1.4), (1500, .4, .6)))
    A = "0:2 1:1 0:1 | 3:3 2:1 | 1:1.5 2:.5 1:1 0:1 | -1:3 -:1"
    B = "5:2 6:1 5:1 | 4:2 3:2 | 6:1.5 5:.5 4:1 3:1 | 1:2 0:2"
    s.sung("suona", bowed, A, 16, 1, 0, **brass); s.sung("suona", bowed, B, 32, 1, 0, **brass)
    s.sung("erhu", bowed, B, 48, 1, 1); s.sung("suona", bowed, A, 64, 1, 0, **brass); s.sung("erhu", bowed, "5:1 6:.5 5:.5 4:2 | 3:1 4:.5 3:.5 2:2 | 1:1 2:1 3:1 4:1 | 5:3 -:1", 64, 1, 1)
    s.sung("erhu", bowed, "0:4 | 1:4 | 3:2 4:2 | 6:4", 80, .8, 1)
    for b, r in enumerate([0, 0, 1, 0, 0, 3, 1, 0, 0, 4, 1, 0, 0, 4, 3, 1, 0, 3, 1, 0, 0, 1, 3, 1]):
        rr = r - 5 if r > 2 else r
        for i, p in enumerate((0, 0, 5, 0, 1, 0, 5, 4)): s.put("ost", pipa(deg(GELAP, 50, rr + p), 1, .5), b * 4 + i * .5, 1 if i in (0, 4) else .6, .003)
        for at in (0, 1.5, 2, 3.5): s.put("bas", bassz(deg(GELAP, 38, rr) + (12 if deg(GELAP, 38, rr) < 34 else 0), 1, 1.1), b * 4 + at, 1, .003)
        for at, g in ((0, 1.2), (.5, .4), (1, .7), (1.75, .5), (2, 1), (2.75, .6), (3, .8), (3.5, .6)) if b % 4 != 3 else ((0, 1.2), (1, .9), (2, 1), (2.33, .7), (2.66, .8), (3, 1), (3.25, .9), (3.5, 1), (3.75, 1.1)):
            s.put("tambur", drum(56, 1.1, 1.7, .5) if at in (0, 2) else drum(84, .6, 1, .5), b * 4 + at, g, .003)
        if b >= 8:
            for i in range(8): s.put("rim", rim(760), b * 4 + i * .5, 1 if i % 4 == 2 else .4, .002)
        ch = pad([deg(GELAP, 50, rr + c) for c in (0, 3, 5)] + [38 + (r == 1)], 4.9 * s.spb, .5, 1500)
        wrap(s.bus("koor"), peaks(ch, ((550, .25, 2.2), (950, .22, 1.6), (2700, .2, .6)), .3), b * 4 * s.spb)
    for b in (0, 32, 64, 80): s.put("gong", gong(61, 5), b)
    n = int(4 * s.spb * SR); wrap(s.bus("gong"), unit(sweep(n, fcurve(n, (0, 300), (1, 4500)), .5) * np.linspace(0, 1, n) ** 3), 92 * s.spb, .7)
    return s.mix({"suona": (.1, .7), "erhu": (.06, .9), "ost": (.055, .4), "bas": (.09, .1), "tambur": (.16, .4), "rim": (.025, .4), "koor": (.06, .9), "gong": (.045, .5)}, 2.2, .4)

# ---------- daftar: nama -> (fungsi, kenyaringan jendela 50 ms terkeras dBFS) ----------
ONE = {
    "slash": (s_slash, -15, 3), "hit": (s_hit, -12, 3), "hurt": (s_hurt, -12, 1), "dash": (s_dash, -16, 1),
    "step": (s_step, -21, 3), "step_stone": (s_step_stone, -21, 3), "step_snow": (s_step_snow, -21, 3), "step_wood": (s_step_wood, -21, 3),
    "splash": (s_splash, -15, 2), "fire": (s_fire, -13, 1), "ice": (s_ice, -15, 1), "bolt": (s_bolt, -11, 1), "wind": (s_wind, -14, 1), "quake": (s_quake, -11, 1),
    "pickup": (s_pickup, -18, 1), "craft": (s_craft, -15, 1), "levelup": (s_levelup, -14, 1), "breakthrough": (s_breakthrough, -11, 1), "thunder": (s_thunder, -10, 1),
    "howl": (s_howl, -15, 1), "roar": (s_roar, -11, 1), "click": (s_click, -21, 1), "denied": (s_denied, -17, 1), "heal": (s_heal, -16, 1),
    "gong": (s_gong, -12, 1), "death": (s_death, -12, 1), "talk": (s_talk, -18, 1), "page": (s_page, -23, 1), "bird": (s_bird, -24, 3),
}
LOOP = {"rain_loop": (l_rain, -21), "wind_loop": (l_wind, -20), "fire_loop": (l_fire, -20), "river_loop": (l_river, -21), "night_loop": (l_night, -27),
    "music_day": (m_day, -19), "music_night": (m_night, -20), "music_battle": (m_battle, -17), "music_boss": (m_boss, -16.5)}
CEIL = 0.89

def limiter(x, ceil, loop):
    """Pembatas halus: penguatan minimum bergeser 5 ms lalu dirata-rata; melingkar untuk loop."""
    k = int(.005 * SR); g = np.minimum(1, ceil / np.maximum(np.abs(x), 1e-9)); g = np.pad(g, 2 * k, mode="wrap" if loop else "edge")
    m = np.lib.stride_tricks.sliding_window_view(g, 2 * k + 1).min(1); w = np.hanning(2 * k + 1); w /= w.sum()
    return x * np.convolve(m, w, "valid")
def finish(x, db, loop):
    x = x - x.mean()
    if loop: loud = np.sqrt((x ** 2).mean())
    else:
        x = np.trim_zeros(x)
        e = np.cumsum(x[::-1] ** 2)[::-1]; x = x[:max(400, int(np.searchsorted(-e, -e[0] * 1e-6)))]   # buang ekor di bawah -60 dB
        k = min(len(x), int(.05 * SR)); loud = np.sqrt(np.convolve(x ** 2, np.ones(k) / k, "valid").max())
        x[:12] *= np.linspace(0, 1, 12); k = min(len(x) // 3, int(.03 * SR)); x[-k:] *= np.linspace(1, 0, k)
    return limiter(x * 10 ** (db / 20) / loud, CEIL, loop)
def save(name, x):
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(np.round(x * 32767).astype("<i2").tobytes())
def read(name):
    with wave.open(os.path.join(OUT, name + ".wav"), "rb") as w:
        assert (w.getframerate(), w.getnchannels(), w.getsampwidth()) == (SR, 1, 2), name
        return np.frombuffer(w.readframes(w.getnframes()), "<i2") / 32768

def files():
    for n, (fn, db, k) in ONE.items():
        for v in range(k): yield n + (f"_{v + 1}" if v else ""), False, (lambda fn=fn, v=v: fn(v)), db
    for n, (fn, db) in LOOP.items(): yield n, True, fn, db
def check():
    bad = 0
    print(f"{'nama':14}{'detik':>7}{'puncak':>8}{'rms dB':>8}{'DC':>9}  sambungan/ujung")
    for n, loop, _, _ in files():
        x = read(n); a = np.abs(x); pk = a.max(); err = []
        if pk > .9 or (a > .885).sum() > 0 and np.convolve(a > .8885, np.ones(4), "valid").max() >= 4: err.append("clipping")
        if pk < .02 or not np.isfinite(x).all(): err.append("senyap")
        if abs(x.mean()) > .004: err.append("DC")
        if loop:
            # loncatan & tekukan di sambungan dibanding sebaran seluruh berkas; lalu rms & isi treble 40 ms di kedua sisi
            w = np.concatenate([x[-3:], x[:3]]); d1, d2 = np.abs(np.diff(w)).max(), np.abs(np.diff(w, 2)).max()
            q1, q2 = d1 / np.quantile(np.abs(np.diff(x)), .999), d2 / np.quantile(np.abs(np.diff(x, 2)), .999)
            r = lambda y: 20 * np.log10(np.sqrt((y ** 2).mean()) + 1e-6)
            k = 2205; jump = abs(r(x[-k:]) - r(x[:k])); steps = np.array([r(x[i:i + k]) for i in range(0, len(x) - k, k)]); lim = np.abs(np.diff(steps)).max()
            info = f"loncat {q1:.2f} tekuk {q2:.2f} (<1) beda rms {jump:.1f} dB (terbesar di tempat lain {lim:.1f})"
            if q1 > 1 or q2 > 1 or jump > lim + 1: err.append("sambungan")
        else:
            info = f"awal {a[0]:.4f} akhir {a[-1]:.4f}"
            if a[0] > .01 or a[-1] > .004: err.append("klik ujung")
        bad += bool(err)
        print(f"{n:14}{len(x) / SR:7.2f}{pk:8.3f}{20 * np.log10(np.sqrt((x ** 2).mean())):8.1f}{x.mean():9.5f}  {info} {'GAGAL ' + ','.join(err) if err else 'ok'}")
    for m in (45, 57, 69, 81, 88):   # nada petik harus sumbang < 8 sen
        x = pluck(hz(m), 2.0)[2000:34000]; S = np.abs(np.fft.rfft(x * np.hanning(len(x)), 2 ** 19)); f = np.arange(len(S)) * SR / 2 ** 19
        s = (f > hz(m) * .97) & (f < hz(m) * 1.03); c = 1200 * np.log2(f[s][S[s].argmax()] / hz(m)); bad += abs(c) > 8
        print(f"nada {m}: {c:+.1f} sen")
    print("SEMUA LULUS" if not bad else f"{bad} GAGAL"); return bad

if __name__ == "__main__":
    want = [a for a in sys.argv[1:] if a != "--check"]
    if "--check" not in sys.argv:
        for n, loop, fn, db in files():
            if want and n not in want and n.rstrip("_123") not in want: continue
            rng = np.random.default_rng(zlib.crc32(n.encode()))   # hasil tetap sama walau dibuat satuan
            save(n, finish(fn(), db, loop))
    sys.exit(check() > 0)
