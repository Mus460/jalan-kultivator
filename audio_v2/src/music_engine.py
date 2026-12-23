"""Mesin musik Jalan Kultivator v2: instrumen sintetis, mixer melingkar, master. Dipakai music_songs.py."""
import os, wave, numpy as np
from functools import lru_cache
from scipy.signal import lfilter, sosfilt, butter, fftconvolve, resample_poly
from scipy.ndimage import map_coordinates, minimum_filter1d, uniform_filter1d
SR = 44100; TAU = 2 * np.pi
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "music")
rng = np.random.default_rng(7)

# ---------- dasar ----------
def hz(m): return 440.0 * 2 ** ((np.asarray(m, float) - 69) / 12)
def T(n): return np.arange(n) / SR
def bq(kind, f, q=.7, db=0.):   # RBJ
    w = TAU * f / SR; c, a = np.cos(w), np.sin(w) / (2 * q); A = 10 ** (db / 40)
    if kind == "hp": b = [(1 + c) / 2, -(1 + c), (1 + c) / 2]; d = [1 + a, -2 * c, 1 - a]
    elif kind == "lp": b = [(1 - c) / 2, 1 - c, (1 - c) / 2]; d = [1 + a, -2 * c, 1 - a]
    elif kind == "bp": b = [a, 0, -a]; d = [1 + a, -2 * c, 1 - a]
    elif kind == "pk": b = [1 + a * A, -2 * c, 1 - a * A]; d = [1 + a / A, -2 * c, 1 - a / A]
    elif kind == "hs":
        s = 2 * np.sqrt(A) * a
        b = [A * (A + 1 + (A - 1) * c + s), -2 * A * (A - 1 + (A + 1) * c), A * (A + 1 + (A - 1) * c - s)]; d = [A + 1 - (A - 1) * c + s, 2 * (A - 1 - (A + 1) * c), A + 1 - (A - 1) * c - s]
    return np.array(b + d) / d[0]
def eq(x, *fs, circ=False):
    if not fs: return x
    s = np.array([bq(*f) for f in fs]); k = min(2 * SR, x.shape[-1]) if circ else 0
    return sosfilt(s, np.concatenate([x[..., -k:], x], -1) if k else x, axis=-1)[..., k:]
def noise(n): return rng.standard_normal(n)
def unit(x): return x / (np.abs(x).max() + 1e-9)
def smooth(x, sec):
    k = max(3, int(sec * SR)); w = np.hanning(k + 2)[1:-1]; w /= w.sum()
    return fftconvolve(np.pad(x, (k // 2, k - 1 - k // 2), mode="edge"), w, "valid")
def fade(x, a=.002, r=.03):
    a, r = int(a * SR), min(int(r * SR), len(x) // 2)
    x = x.copy(); x[:a] *= np.linspace(0, 1, a); x[-r:] *= np.cos(np.linspace(0, np.pi / 2, r)) ** 2; return x
def warp(x, cents):   # baca ulang dengan kurva nada (sen)
    pos = np.concatenate([[0], np.cumsum(2 ** (cents / 1200))[:-1]])
    return map_coordinates(x, [pos], order=3, mode="constant")

# ---------- petik: Karplus-Strong diperluas ----------
def _ks(f, sec, t60, thf, width, pos, rough, seed):
    """t60 = dekai nada dasar, thf = dekai pada 3 kHz, width = lebar kuku (dtk), pos = letak petikan."""
    r = np.random.default_rng(seed); N = SR / f; n = int(sec * SR)
    g = 10 ** (-3 / (f * t60)); a = np.clip((1 - 10 ** (-3 / (f * thf))) / .18, .01, .24)
    D = int(N) - 2; fr = 1 + N - int(N); i = np.arange(4)
    lag = np.array([np.prod([(fr - j) / (k - j) for j in i if j != k]) for k in i])   # Lagrange orde 3
    h = np.convolve([a, 1 - 2 * a, a], lag) * g; den = np.zeros(D + len(h)); den[0] = 1; den[D:] -= h
    e = np.zeros(n); k = max(4, int(width * SR)); e[:k] = np.hanning(k + 2)[1:-1] * (4 / k) ** .6
    m = int(N); e[:m] += rough * lfilter([.4], [1, -.6], r.standard_normal(m)) * np.exp(-np.arange(m) / m * 2)
    d = pos * N; c = e.copy(); j = int(d); u = d - j; c[j + 1:] -= .92 * ((1 - u) * e[1:n - j] + u * e[:n - j - 1])
    return lfilter([1], den, c)
BODY = {"zheng": (("hp", 90, .7), ("pk", 230, 1.2, 4), ("pk", 480, 1.6, 2.5), ("pk", 1500, .8, -2), ("pk", 2900, 1.2, 2.5), ("lp", 9500, .6)),
        "pipa": (("hp", 140, .7), ("pk", 420, 1.3, 4), ("pk", 1100, 1.2, 3), ("pk", 2600, 1.2, 1), ("lp", 6500, .6)),
        "qin": (("hp", 55, .7), ("pk", 160, 1.1, 4), ("pk", 400, 1.4, 2), ("lp", 3200, .6))}
@lru_cache(maxsize=900)
def _pluck(kind, m, lv, var):
    f = float(hz(m)); v = lv / 6; s = int(m * 100 + var)
    if kind == "zheng": t, th, w, p, ro, sec = np.clip(5.5 * (220 / f) ** .45, 1.6, 6.5), .75 + .5 * v, .0010 - .0007 * v, .11 + .03 * var, .05 + .08 * v, 4.6
    elif kind == "pipa": t, th, w, p, ro, sec = np.clip(1.5 * (300 / f) ** .4, .6, 2), .22 + .2 * v, .0008 - .0005 * v, .08 + .02 * var, .1 + .1 * v, 1.6
    else: t, th, w, p, ro, sec = np.clip(7 * (110 / f) ** .4, 2.5, 8), .35, .0022 - .0008 * v, .19 + .03 * var, .03, 5.5
    x = .62 * _ks(f, sec, t, th, w, p, ro, s) + .38 * _ks(f * 2 ** (.9 / 1200), sec, t * .38, th * .7, w, p + .05, ro, s + 1)   # dua polarisasi
    n = int(.02 * SR); x[:n] += .05 * v * eq(np.random.default_rng(s).standard_normal(n), ("bp", 1900, 1.)) * np.exp(-T(n) / .004) * np.abs(x[:2000]).max()   # kuku & papan
    x = eq(x, *BODY[kind]); return fade(x / np.sqrt((x[:int(.4 * SR)] ** 2).mean()) * .1, .0005, .5)
def pluck(kind, m, v=.7, ring=3., bend=0., vib=0., fall=0., dur=1.):
    """bend: mulai sekian seminada di bawah lalu ditekan naik; vib: seminada, masuk belakangan; fall: turun di ujung nada."""
    x = _pluck(kind, m, int(np.clip(round(v * 6), 1, 6)), int(rng.integers(0, 3)))
    n = min(len(x), int((ring + .3) * SR)); t = T(n); c = np.zeros(n) + rng.normal(0, 2)
    if bend: at, w = .07 + .05 * rng.random(), .1; c -= 100 * bend * .5 * (1 + np.cos(np.pi * np.clip((t - at) / w, 0, 1)))
    if vib: c += 100 * vib * np.clip((t - .28) / .35, 0, 1) * np.exp(-np.maximum(t - 1, 0) / 1.1) * (np.sin(TAU * (4.9 + .4 * rng.random()) * t) * .5 + .35)   # guzheng: tekanan hanya menaikkan nada
    if fall: c -= 100 * fall * np.clip((t - dur) / .12, 0, 1)
    if bend or vib or fall: x = warp(x, c[:len(x)])
    return fade(x[:n], .0005, .3) * v

# ---------- suara panjang: suling, xiao, erhu, terompet, koor ----------
PENTA = {2, 4, 6, 9, 11}   # kelas nada D gong = B yu
def above(m):
    m += 1
    while m % 12 not in PENTA: m += 1
    return m
VOX = {  # harmonik (dB), kilau vs tekanan, geser nada, celah lidah, vibrato (sen, Hz, mulai), napas, hiasan
    "dizi": dict(h=(0, -9, -13, -21, -23, -31, -33, -40), glide=.03, gap=.45, vib=(15, 5.2, .3), breath=.05, bband=(2600, .7), grace=.55, atk=.045),
    "xiao": dict(h=(0, -15, -17, -30, -34), glide=.06, gap=.35, vib=(17, 4.5, .4), breath=.085, bband=(1500, .6), grace=.2, atk=.09),
    "erhu": dict(h=None, glide=.085, gap=.28, vib=(30, 5.7, .26), breath=.018, bband=(3000, .8), grace=.15, atk=.07),
    "horn": dict(h=None, glide=.05, gap=.4, vib=(7, 4.8, .6), breath=.006, bband=(900, .8), grace=0, atk=.08)}
def _phrase(kind, notes, spb):
    p = VOX[kind]; t0 = notes[0][0] * spb; tail = .3; n = int(((notes[-1][0] + notes[-1][1]) * spb - t0 + tail) * SR)
    pit = np.zeros(n); amp = np.zeros(n); vib = np.zeros(n); air = np.zeros(n); t = T(n); prev = None
    vd, vr, von = p["vib"]
    for i, (b, d, m, v) in enumerate(notes):
        s = 0 if i == 0 else int((b * spb - t0 + rng.normal(0, .007)) * SR); e = n if i == len(notes) - 1 else int((notes[i + 1][0] * spb - t0) * SR) + 600
        s = max(s, 0); L = min(e, n) - s; u = T(L); L0 = d * spb; pit[s:s + L] = m
        if d * spb > .5 and rng.random() < p["grace"] and (prev is None or m >= prev): pit[s:s + int(.065 * SR)] = above(m)
        elif prev is None and kind in ("erhu", "horn"): pit[s:s + int(.06 * SR)] = m - 1.2
        sw = 1 + (.16 * np.sin(np.pi * np.clip(u / L0, 0, 1)) if L0 > .7 else 0)
        amp[s:s + L] = v * sw * (1 - p["gap"] * np.exp(-u / (p["atk"] * .7)) * (1 if prev is not None else 0)) * (1 - .3 * np.clip(u / L0 - .75, 0, .25) * 4 * (L0 > .5))
        vib[s:s + L] = np.clip((u - von) / .45, 0, 1) * (L0 > .45); air[s:s + L] += np.exp(-u / .03) * v; prev = m
    k = int(tail * SR); amp[-k:] *= np.cos(np.linspace(0, np.pi / 2, k)) ** 2; amp *= np.clip(t / p["atk"], 0, 1) ** .7
    amp = smooth(amp, .02); drift = smooth(noise(n), .25); drift *= 3.5 / (drift.std() + 1e-9)
    pit = smooth(pit, p["glide"]) + (drift + vd * smooth(vib, .1) * np.sin(TAU * np.cumsum(vr + .35 * drift / 3.5) / SR)) / 100
    f = hz(pit); ph = TAU * np.cumsum(f) / SR; fm = f.max(); y = np.zeros(n); br = np.clip(amp, 0, 1.2)
    if p["h"]:
        for j, db in enumerate(p["h"], 1): y += 10 ** (db / 20) * br ** (.35 * (j - 1)) * np.sin(j * ph + j * .7)
    else:
        roll = 1.05 if kind == "erhu" else 1.5; top = 7000 if kind == "erhu" else 3500
        for j in range(1, min(36, int(top / f.min())) + 1):
            y += np.sin(j * ph + .3 * j * j % TAU) / j ** roll * br ** (.05 * j if kind == "erhu" else .22 * j) * np.clip((top - j * f) / 800, 0, 1)
        fm = ((("hp", 180, .7), ("pk", 480, 1.4, 5), ("pk", 1050, 1.5, 3), ("pk", 1900, 1., -5), ("pk", 2900, 1.3, 1), ("lp", 4600, .6)) if kind == "erhu"
              else (("pk", 420, 1., 4), ("pk", 1100, 1., 1), ("lp", 2800, .6)))
        y = eq(y, *fm)
    y *= amp * (1 + .03 * drift / 3.5)
    y += p["breath"] * eq(noise(n), ("bp", *p["bband"]), ("lp", 6000, .7)) * (amp * 1. + 1.6 * smooth(air, .012)) * (.8 + .2 * np.sin(ph))
    return t0, fade(y, .004, .05) * .1

# ---------- alas: dawai, piano listrik, bas, koor ----------
def _wt(nh, roll): p = np.arange(4096) / 4096; return sum(np.sin(TAU * k * p + k * k * .7) / k ** roll for k in range(1, nh + 1))
def _osc(tab, f, ph0): p = np.cumsum(f) / SR + ph0; return np.interp(p % 1, np.arange(4097) / 4096, np.append(tab, tab[0]))
def pad(ms, sec, a=1., r=1.4, bright=.35, form=None):
    """Dawai ansambel stereo; versi gelap dan terang bersilang pelan supaya bergerak."""
    n = int((sec + r) * SR); t = T(n); L = np.zeros((2, n)); lfo = .5 + .5 * np.sin(TAU * t / (sec * .9 + 1) + rng.random() * TAU)
    for m in ms:
        f0 = float(hz(m)); dark, lite = _wt(3, 1.5), _wt(max(4, int(3200 / f0)), 1.25)
        for i in range(4):
            f = f0 * 2 ** (((i - 1.5) * 5 + 2.5 * np.sin(TAU * (.17 + .06 * i) * t + rng.random() * TAU)) / 1200); ph = rng.random(); pan = (i / 3 * 2 - 1) * .8
            x = _osc(dark, f, ph) * (1 - bright * lfo) + _osc(lite, f, ph) * bright * lfo; L[0] += x * np.sqrt((1 - pan) / 2); L[1] += x * np.sqrt((1 + pan) / 2)
    if form: L = .35 * L + sum(eq(L, ("bp", fr, 5.)) * g for fr, g in form)
    e = np.minimum(1, t / a) ** 1.3 * np.where(t > sec, np.cos(np.clip((t - sec) / r, 0, 1) * np.pi / 2) ** 2, 1); return L * e * .02
def ep(m, v=.6, sec=3.):   # piano listrik lembut: FM + getar panorama
    n = int(sec * SR); t = T(n); f = float(hz(m)); w = TAU * f * t
    x = np.sin(w + (.9 * v * np.exp(-t / .5) + .12) * np.sin(w)) + .10 * v * np.sin(w * 7.02) * np.exp(-t / .05) + .22 * np.sin(2 * w) * np.exp(-t / .7)
    x *= np.exp(-t / (1.5 * (260 / f) ** .3)) * np.minimum(1, t / .006); g = .22 * np.sin(TAU * 1.6 * t + rng.random() * TAU)
    return np.stack([fade(x * (1 + g), .001, .3), fade(x * (1 - g), .001, .3)]) * v * .1
def bass(m, v=.8, sec=1., soft=1.):   # sub + harmonik agar terdengar di laptop
    n = int((sec + .12) * SR); t = T(n); ph = TAU * float(hz(m)) * t
    x = np.tanh(1.5 * (np.sin(ph) + .28 * np.sin(2 * ph) + .1 * np.sin(3 * ph) * np.exp(-t / .3))) * np.exp(-t / (1.6 * soft + .5))
    return fade(x, .008, .12) * v * .1 + .35 * (1.2 - soft) * _pad0(_pluck("qin", m, 4, 0), n) * v
def _pad0(x, n): return np.pad(x[:n], (0, max(0, n - len(x))))
def bowl(m, v=.5, sec=8., bloom=.03):   # mangkuk bernyanyi, tiap mode berpasangan supaya berdenyut
    n = int(sec * SR); t = T(n); f = float(hz(m)); x = sum(a * np.exp(-t / (sec * d)) * (np.sin(TAU * f * r * t) + .7 * np.sin(TAU * (f * r + b) * t + 1)) for r, a, d, b in ((1, 1, .3, .5), (2.71, .3, .17, .9), (5.18, .08, .08, 1.4)))
    return fade(x * np.minimum(1, t / bloom), .002, 1.) * v * .06
def drop(m, v=.5):   # tetes embun bernada
    n = int(.5 * SR); t = T(n); f = hz(m) * (1 - .28 * np.exp(-t / .012)); return fade(np.sin(TAU * np.cumsum(f) / SR) * np.exp(-t / .075), .002, .1) * v * .1

# ---------- perkusi ----------
def _modes(f, rs, amps, ds, sec, bendy=0.):
    n = int(sec * SR); t = T(n); sw = 1 + bendy * np.exp(-t / .035); ph = TAU * f * np.cumsum(sw) / SR; return sum(a * np.sin(ph * r + i) * np.exp(-t / d) for i, (r, a, d) in enumerate(zip(rs, amps, ds)))
def _nz(sec, dec, *fs): n = int(sec * SR); return eq(noise(n), *fs) * np.exp(-T(n) / dec)
def _mix(*xs): n = max(map(len, xs)); return sum(_pad0(x, n) for x in xs)
def kick(v=1.): return fade(np.tanh(1.4 * _mix(_modes(48, (1,), (1,), (.16,), .45, 1.7), .12 * _nz(.02, .004, ("bp", 2200, .7)))), .001, .1) * v
def brush(v=1.): return fade(_mix(.5 * _nz(.3, .075, ("bp", 2400, .5), ("lp", 6500, .7)), .22 * _modes(185, (1, 1.6), (1, .5), (.06, .04), .25, .2)), .003, .05) * v
def hat(v=1., d=.03): return fade(_nz(.02 + d * 4, d, ("hp", 6500, .7), ("lp", 11000, .6)), .001, .01) * v * .5
def shaker(v=1.): n = int(.09 * SR); return eq(noise(n), ("bp", 5600, .9)) * np.hanning(n) ** 1.5 * v * .5
def block(m=79, v=1.): return fade(_modes(float(hz(m)), (1, 2.42), (1, .35), (.035, .018), .2), .001, .02) * v * .5
def tanggu(v=1., f=112): return fade(_mix(_modes(f, (1, 1.59, 2.14, 2.65), (1, .55, .3, .18), (.24, .13, .09, .06), .7, .22), (.25 + .3 * v) * _nz(.1, .014, ("bp", 1300, .6))), .001, .1) * v
def dagu(v=1., f=58): return fade(np.tanh(1.3 * _mix(_modes(f, (1, 1.55, 2.1, 2.9), (1, .5, .28, .14), (.5, .24, .16, .1), 1.6, .35), (.15 + .25 * v) * _nz(.12, .02, ("bp", 700, .6)))), .001, .3) * v
def crash(v=1., sec=3., rise=0.):
    n = int(sec * SR); t = T(n); x = eq(noise(n), ("hp", 2500, .7), ("lp", 8500, .6)) * .5 + _modes(410, (2.7, 4.1, 5.6, 7.3, 9.9, 13.1), (.2,) * 6, (.7, .6, .5, .4, .3, .2), sec)
    e = np.exp(-t / (sec * .24)); 
    if rise: k = int(rise * SR); e = np.concatenate([np.linspace(0, 1, k) ** 2.5, np.exp(-t[:n - k] / (sec * .15))])
    return fade(x * e, .003, .2) * v * .3
def gong(v=1., f=74, sec=7.):
    n = int(sec * SR); t = T(n); x = sum(a * np.sin(TAU * f * r * t * (1 + .002 * np.exp(-t)) + r) * np.exp(-t / d) * (1 - np.exp(-t / b)) for r, a, d, b in ((1, 1, 2.2, .01), (1.51, .6, 1.8, .03), (2.03, .5, 1.5, .06), (2.74, .4, 1.1, .1), (3.63, .3, .9, .16), (4.9, .22, .7, .22), (6.4, .12, .5, .28)))
    return fade(x, .004, 1.5) * v * .3

# ---------- gema konvolusi stereo ----------
@lru_cache(maxsize=8)
def ir(sec, dark):
    r = np.random.default_rng(11); n = int(sec * 1.25 * SR); t = T(n); out = np.zeros((2, n))
    for c in range(2):
        for lo, hi, k in ((120, 500, 1.), (500, 1600, .95), (1600, 4000, .62), (4000, 9000, .32)):   # treble mati lebih dulu
            out[c] += sosfilt(butter(2, [lo, hi], "bandpass", fs=SR, output="sos"), r.standard_normal(n)) * 10 ** (-3 * t / (sec * k)) * (dark / 3000 if hi > 3000 else 1)
        out[c] *= np.minimum(1, t / .03); pre = int((.018 + .004 * c) * SR); out[c] = np.concatenate([np.zeros(pre), out[c][:-pre]]) * .5
        for d in (.011, .017, .023, .031, .041, .053): out[c, int((d + r.uniform(0, .004)) * SR)] += r.choice([-1, 1]) * 6 * (1 - d * 10)
    return out / np.sqrt((out ** 2).sum(1, keepdims=True))

# ---------- kenyaringan BS.1770 ----------
def _k(x):
    return sosfilt(np.array([[1.53512485958697, -2.69169618940638, 1.19839281085285, 1, -1.69065929318241, .73248077421585], [1, -2, 1, 1, -1.99004745483398, .99007225036621]]), x, axis=-1)
def lufs(x, rel=-10., win=.4):   # koefisien 48 kHz pada 44,1 kHz: selisih < 0,1 LU untuk musik
    y = _k(np.atleast_2d(x)) ** 2; w = int(win * SR); h = w // 4; c = np.concatenate([np.zeros((len(y), 1)), np.cumsum(y, 1)], 1)
    s = np.arange(0, max(1, y.shape[1] - w + 1), h); e = np.minimum(s + w, y.shape[1]); p = ((c[:, e] - c[:, s]) / w).sum(0); l = -.691 + 10 * np.log10(p + 1e-12); g = l > -70
    if not g.any(): return -99.
    g &= l > -.691 + 10 * np.log10(p[g].mean()) + rel; return -.691 + 10 * np.log10(p[g].mean())

# ---------- lagu ----------
DEG = {"1": 0, "2": 2, "3": 4, "4": 5, "5": 7, "6": 9, "7": 11}
def tune(txt, tr=0):
    """Notasi angka, 1 = D4: 3/.5 6,/1 (oktaf bawah) 2'/1.5 r/1; dicek tiap birama 4 ketuk -> [(ketuk, lama, midi)]"""
    out = []; b = 0.
    for bar in txt.split("|"):
        s = b
        for w in bar.split():
            a, d = w.split("/"); d = float(d)
            if a != "r": out.append((b, d, 62 + tr + DEG[a[0]] + 12 * (a.count("'") - a.count(","))))
            b += d
        assert abs(b - s - 4) < 1e-6, f"birama tidak penuh: {bar}"
    return out
class Song:
    def __init__(s, bpm, bars, loop=True, tail=0., seed=1):
        global rng; rng = np.random.default_rng(seed)
        s.spb = 60 / bpm; s.loop = loop; s.beats = bars * 4; s.n = round((s.beats * s.spb + tail) * SR); s.b = {}; s.notes = {}; s.bars = bars
    def put(s, k, x, beat, g=1., pan=0., hum=.006):
        x = np.atleast_2d(x) * g; b = s.b.setdefault(k, np.zeros((2, s.n))); i = round((beat * s.spb + (np.clip(rng.normal(0, hum), -2 * hum, 2 * hum) if hum else 0)) * SR)
        if len(x) == 1: x = x * np.array([[np.cos((pan + 1) * np.pi / 4)], [np.sin((pan + 1) * np.pi / 4)]]) * 1.2
        if not s.loop:
            i = max(i, 0); x = x[:, :max(0, s.n - i)]; b[:, i:i + x.shape[1]] += x; return
        i %= s.n; j = 0
        while j < x.shape[1]: m = min(s.n - i, x.shape[1] - j); b[:, i:i + m] += x[:, j:j + m]; j += m; i = 0
    def log(s, k, b, d, m): s.notes.setdefault(k, []).append((float(b), float(d), int(m)))
    def _dyn(s, ns, base):   # aksen birama, nada tinggi sedikit lebih kuat, ujung frasa melembut
        mid = np.mean([m for *_, m in ns])
        return [np.clip(base * (1 + (.10 if b % 4 < .01 else .03 if b % 2 < .01 else -.06 if b % 1 > .01 else 0) + .012 * (m - mid)) * rng.uniform(.93, 1.05), .1, 1.) for b, d, m in ns]
    def play(s, k, txt, at, v=.75, tr=0, kind="zheng", pan=0., orn=.35, octv=0., trem=0.):
        """melodi petik. octv = kekuatan nada oktaf bawah, trem = panjang nada (ketuk) yang dimainkan bergulir (lun)"""
        ns = tune(txt, tr)
        for (b, d, m), w in zip(ns, s._dyn(ns, v)):
            s.log(k, at + b, d, m); L = d * s.spb
            if trem and d >= trem:
                q = max(4, round(L / .085)); 
                for i in range(q): s.put(k, pluck(kind, m, w * (.45 + .4 * np.sin(np.pi * (i + 1) / (q + 1))) * (1.35 if i == 0 else 1), .5), at + b + i * d / q, .7, pan, .004)
                continue
            long = L > .55; bend = (2 if m % 12 in (11, 4) else 3 if m % 12 in (2, 9) else 2) if long and rng.random() < orn else 0
            s.put(k, pluck(kind, m, w, min(L + 1.6, 4.2), bend, rng.uniform(.25, .5) if long else 0, 0, L), at + b, 1, pan)
            if octv and d >= 1: s.put(k, pluck(kind, m - 12, w * octv, L + 1.2), at + b + .02, 1, pan)
    def sing(s, k, kind, txt, at, v=.8, tr=0, pan=0.):
        ns = tune(txt, tr); vs = s._dyn(ns, v); ph = []
        for (b, d, m), w in zip(ns, vs):
            s.log(k, at + b, d, m)
            if ph and abs(ph[-1][0] + ph[-1][1] - b) < 1e-6: ph.append((b, d, m, w)); continue
            if ph: s._out(k, kind, ph, at, pan)
            ph = [(b, d, m, w)]
        s._out(k, kind, ph, at, pan)
    def _out(s, k, kind, ph, at, pan): t0, x = _phrase(kind, ph, s.spb); s.put(k, x, at + t0 / s.spb, 1, pan, .008)
    def gliss(s, k, lo, hi, beat, dur, v=.45, pan=0., down=False):
        ms = [m for m in range(lo, hi + 1) if m % 12 in PENTA]; ms = ms[::-1] if down else ms
        for i, m in enumerate(ms): s.put(k, pluck("zheng", m, v * (.5 + .5 * i / len(ms)), 1.6), beat + dur * (i / len(ms)) ** .85, 1, pan, .003)
    def render(s, lev, rev=(2.2, 3000), wet=1., target=-17., duck=None, master=(), stem=None, comp=1.8):
        """lev: jalur -> (LU relatif terhadap jalur utama, kirim gema, eq...). Semua proses melingkar bila loop."""
        n = s.n; dry = np.zeros((2, n)); send = np.zeros((2, n)); st = np.zeros((2, n)); assert set(lev) == set(s.b), set(lev) ^ set(s.b)
        env = 0
        if duck:   # alas mundur sebentar tiap bas drum
            a = np.abs(s.b[duck[0]]).max(0); a = uniform_filter1d(a, int(.05 * SR), mode="wrap"); a = a / (a.max() + 1e-9); env = uniform_filter1d(a, int(.09 * SR), mode="wrap") * duck[1]
        for k, (db, w, *fs) in lev.items():
            x = eq(s.b[k], ("hp", 32, .7), *fs, circ=s.loop); x *= 10 ** ((db - 20 - lufs(x)) / 20)
            if duck and k in duck[2:]: x *= 1 - env
            dry += x; send += x * w
            if stem and k in stem: st += x
        h = ir(*rev); m = n if s.loop else n + h.shape[1]; H = lambda x: np.fft.irfft(np.fft.rfft(eq(x, ("hp", 200, .7), circ=s.loop), m) * np.fft.rfft(np.stack([np.bincount(np.arange(h.shape[1]) % m, c, m) for c in h]) if h.shape[1] > m else h, m), m)[:, :n]
        fin = (("hp", 30, .7), ("hs", 9000, .7, -1.5), *master); g0 = 1.
        y = eq(dry + H(send) * wet, *fin, circ=s.loop)
        e = np.sqrt(uniform_filter1d((y ** 2).mean(0), int(.12 * SR), mode="wrap" if s.loop else "nearest") + 1e-9); ld = 20 * np.log10(e); th = np.percentile(ld, 60)
        gr = 10 ** (-np.maximum(ld - th, 0) * (1 - 1 / comp) / 20); gr = uniform_filter1d(gr, int(.15 * SR), mode="wrap" if s.loop else "nearest"); y = y * gr
        for _ in range(3): g = 10 ** ((target - lufs(y)) / 20); g0 *= g; y = _limit(y * g, s.loop)
        if stem: stem = _limit(eq(st + H(st * .25) * wet, *fin, circ=s.loop) * gr * g0, s.loop)
        return (y, stem) if stem is not None else y
def _limit(x, loop, ceil=10 ** (-1.6 / 20)):
    k = int(.004 * SR) | 1; pk = np.abs(x).max(0); md = "wrap" if loop else "nearest"; g = np.minimum(1, ceil / np.maximum(pk, 1e-9))
    return x * uniform_filter1d(minimum_filter1d(g, 2 * k + 1, mode=md), k, mode=md)
def save(name, x, loop=True):
    if not loop:
        e = np.cumsum((x[:, ::-1] ** 2).sum(0))[::-1]; x = x[:, :int(np.searchsorted(-e, -e[0] * 1e-6)) + 1]; r = int(.4 * SR); x[:, -r:] *= np.linspace(1, 0, r) ** 2; x[:, :44] *= np.linspace(0, 1, 44)
    r = np.random.default_rng(3); q = np.clip(np.round(x.T * 32767 + r.random(x.T.shape) - r.random(x.T.shape)), -32768, 32767).astype("<i2")   # dither TPDF
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w: w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes(q.tobytes())
def symbolic(name, s, allow=()):
    """tabrakan setengah nada (1/11/13) antar jalur yang berbunyi bersama >= 0,5 ketuk, jangkauan, kepadatan"""
    ks = list(s.notes); hits = []
    for i, a in enumerate(ks):
        for b in ks[i + 1:]:
            for x in s.notes[a]:
                for y in s.notes[b]:
                    o = min(x[0] + x[1], y[0] + y[1]) - max(x[0], y[0])
                    if o >= .5 and abs(x[2] - y[2]) in (1, 13): hits.append((x[0], a, x[2], b, y[2], o))
    print(f"[{name}] {s.n / SR:.2f} dtk, tabrakan {len(hits)}", *[f"\n   birama {int(h[0] // 4) + 1} ketuk {h[0] % 4 + 1:.1f}: {h[1]} {h[2]} x {h[3]} {h[4]} ({h[5]:.1f} ketuk)" for h in hits[:12]])
    for k in ks: m = [x[2] for x in s.notes[k]]; print(f"   {k:9} midi {min(m)}-{max(m)}  {len(m) / (s.n / SR):.2f} nada/dtk")
