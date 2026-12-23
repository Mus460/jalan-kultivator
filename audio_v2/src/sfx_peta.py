"""Efek suara untuk banyak peta (bab 2-8). Argumen sama dengan sfx_make.py: python sfx_peta.py [awalan ...] | --check | --spec nama --out=x.png"""
import sys
import sfx_make as S
from sfx_make import *

REG.clear()   # hanya bunyi di berkas ini
def creak(sec, f0, f1, mat="kayu"):
    """Kayu berderit: gesek-lepas yang makin rapat, dibunyikan lewat badan papan."""
    t = T(sec); ph = np.cumsum(lpts(t, (0, f0), (sec * .6, f1), (sec, f0 * 1.2)) * (1 + .12 * L.slow(len(t), 14))) / SR
    x = np.diff(np.floor(ph), prepend=0) * R.uniform(.5, 1, len(t)); b = modal(310, .12, mat, n=8, hard=2600, tan=.06)
    return u(sg.fftconvolve(x, b)[:len(t)] * np.sin(np.pi * t / sec) ** .7)

@s("big", 1, None)
def perahu_naik(v):   # tali dilepas, papan berderit, layar menangkap angin (0,9 dtk), air menetes dari lambung, lalu terangkat
    k = lambda t: pts(t, (0, 0), (.7, .15), (1.15, 1), (2.2, .6), (3.4, 0))
    udara = two(lambda: shape(noise(3.4), lambda t, f: bump(f, lpts(t, (0, 260), (1.2, 900), (3.4, 420)), .8) + .15 * bump(f, 6200, .6)) * k(T(3.4)))
    layar = mix(.5, (thump(190, 88, .07, .4), 0, 1), (u(bp(noise(.3), 250, 1500) * dec(T(.3), .006, .05)), 0, .9))
    return room(sat(mix(3.6, (modal(300, .2, "kayu", n=6, hard=1800), .02, .5), (creak(.75, 26, 58), .12, .42), (creak(.6, 34, 70), 1.45, .22), (layar, .92, .95), (u(udara), 0, .8),
        (bubbles(1.6, 60, .0015, .009, decay=1.6), .75, .45), *[(pan(zheng(m, 1.6, .6), p), a, .3) for m, a, p in ((62, 1.1, -.4), (69, 1.28, -.1), (74, 1.46, .2), (78, 1.7, .4))], (qi(2.3, (50, 57, 62), bell_env(2.3, .7), .2), .95, .25)), 1.3), "lembah", .14, True)
@s("cast", 1, None)
def hati(v):   # dua petikan yang saling menjawab (3 -> 2', lompatan motif Melati), hangat, tanpa kilau tajam
    return room(mix(1.7, (pan(zheng(66, 1.4, .55), -.25), 0, .75), (pan(zheng(76, 1.4, .6), .25), .17, .9), (thump(120, 78, .05, .25, a=.012), 0, .35), (thump(120, 78, .05, .25, a=.012), .19, .3), (bowl(74, 1.3, .02), .19, .3), (qi(1.4, (57, 62, 66), bell_env(1.4, .35), .2), .05, .4)), "balai", .22, True)
@s("ui", 2, None)
def pilihan(v):   # ketuk kayu lembut lalu satu petikan: jawaban sudah diberikan
    m = pick(v, 69, 71); return mix(.6, (modal(440 * rnd(.98, 1.02), .12, "kayu", n=5, hard=2200), 0, .8), (zheng(m, .5, .4), .035, .7), (zheng(m - 12, .5, .35), .035, .4))

if __name__ == "__main__": sys.exit(1 if S.main() else 0)
