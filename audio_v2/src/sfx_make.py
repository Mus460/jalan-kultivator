"""Membuat semua efek suara v2 -> audio_v2/sfx/*.wav
python sfx_make.py [awalan nama ...]   buat (semua / yang cocok) lalu periksa
python sfx_make.py --check             hanya periksa; keluar 1 bila ada yang gagal
python sfx_make.py --spec nama ...     lembar spektrogram -> berkas PNG di argumen --out=
Waktu puncak mengikuti ../TIMING.md; target kenyaringan dan alasan ada di ../SFX.md."""
import os, sys, json
os.environ.setdefault("OMP_NUM_THREADS", "2")
import sfx_lib as L
from sfx_lib import *

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "sfx")
#         target LUFS (maks 400 ms; loop = rata-rata berkas)
CAT = {"step": -27, "ui": -26, "foley": -22, "voice": -19, "swing": -20, "cast": -18, "hit": -17, "impact": -15, "boss": -14, "big": -14, "thunder": -12, "amb": -22, "hum": -26}
REG = {}   # nama -> (fungsi, kategori, jumlah variasi, puncak ms | None, toleransi ms, batas 2-5 kHz)
def s(cat, var=1, pk=None, tol=25, cap=.33):
    def d(fn): REG[fn.__name__] = (fn, cat, var, pk, tol, cap); return fn
    return d
def pick(v, *a): return a[v % len(a)]
def loopn(sec): return round(sec * SR / 1024) * 1024
def two(fn): return np.stack([fn(), fn()], 1)
hz = lambda m: 440 * 2 ** ((m - 69) / 12)

# ================= bahan bersama =================
def zheng(m, sec=1.8, v=.8, pos=.15, bend=0.0):
    """Dawai aditif: ragam ke-k redup dan luruh lebih cepat; dua polarisasi sedikit sumbang; badan kayu."""
    f = hz(m); t = T(sec); y = np.zeros(len(t)); g = 1 + (2 ** (bend / 12) - 1) * np.exp(-t / .05); ph = TAU * np.cumsum(f * g) / SR
    for k in range(1, 26):
        if k * f > 11000: break
        a = abs(np.sin(np.pi * k * pos)) / k * np.exp(-k * f / (1400 + 3500 * v)); st = np.sqrt(1 + 1.2e-4 * k * k)
        y += a * (np.sin(k * st * ph) + .5 * np.sin(k * st * 1.0009 * ph + k)) * np.exp(-t * (.9 + .5 * k ** 1.25) * (f / 300) ** .45)
    y = u(y) + .12 * mix(sec, (click(.003, 500, 5000), 0, 1), (modal(210, .15, "kayu", n=6), 0, 1.6))
    return u(y) * fade(len(t), .0008, .2) * v
def bowl(m, sec=2.5, a=.01, v=1.0, beat=1.1):
    """Mangkuk perunggu: tiap ragam berpasangan dan berlayang."""
    f = hz(m); t = T(sec); y = np.zeros(len(t))
    for r, g, d in ((1, 1, 1), (2.71, .42, .5), (5.1, .2, .28), (8.0, .08, .16)):
        if f * r > 9500: continue
        for q in (-1, 1): y += g * .5 * np.sin(TAU * (f * r + q * beat * r ** .5 / 2) * t + rnd(0, 6)) * np.exp(-t / (sec * .34 * d))
    return u(y) * np.clip(t / a, 0, 1) ** 2 * fade(len(t), .0005, .25) * v
def qi(sec, notes, env, air=.25, width=.006):
    """Aliran Qi: kipas nada yang saling melayang, disaring bernapas, plus udara. Bukan sinus polos."""
    t = T(sec); y = np.zeros(len(t))
    for m in notes:
        for k in range(1, 8):
            f = hz(m) * k
            if f > 6000: break
            y += np.sin(TAU * f * (t + width * .02 * L.slow(len(t), 3)) * (1 + rnd(-width, width)) + rnd(0, 6)) / k ** 1.5 * (.6 + .4 * L.slow(len(t), 4))
    c = hz(np.mean(notes)) * 2
    return u(u(y) + air * u(shape(noise(sec), lambda t, f: bump(f, c, .8) + .35 * bump(f, 7500, .7)))) * env(t)
def gong_(f, sec, bloom=.012, hit=.6):
    """Gong: energi merambat dari ragam rendah ke tinggi sesudah dipukul."""
    t = T(sec); y = np.zeros(len(t))
    for k in range(46):
        q = f * (1 + k * .47 + rnd(-.16, .16)); y += np.sin(TAU * q * t + rnd(0, 6)) / (1 + k * .2) * (1 - np.exp(-t / (.004 + k * bloom))) * np.exp(-t * (1 + k * .13) / (sec * .33))
    y = u(y) + hit * thump(f * 1.4, f * .8, .14, sec) + .12 * u(shape(noise(sec), lambda t, f: bump(f, 1600, 1.1))) * (1 - np.exp(-t / .07)) * np.exp(-t / .5)
    return u(y) * fade(len(t), .001, .5)
def drum(f=70, d=.22, sec=None): sec = sec or d * 5; return u(thump(f * 2, f, d, sec, .025) + .3 * mix(sec, (modal(f * 3.1, .2, "kayu", n=6, tan=.08), 0, 1), (click(.006, 300, 3500), 0, .8)))
def debris(sec, n, lo=300, hi=1900, bias=1.6): return grains(sec, n, lambda: pebble(lo, hi), lambda: R.uniform() ** bias * .85, .1, 2.5, decay=2.2 if bias > 1 else 0)
def swordair(sec, peak, top, v=0, **k): return whoosh(sec, peak, top * rnd(.94, 1.06), **k)
def sing(sec, env, f=1180, d=.25):
    """Bilah berdengung karena digesek udara: ragam baja diberi derau, dibentuk laju."""
    t = T(sec); x = noise(sec) * env(t); y = np.zeros(len(t))
    for r, g in ((1, 1), (1.51, .6), (2.76, .2), (5.4, .55), (6.3, .4)):
        b, a = sg.iirpeak(min(f * r, 15000), 260 / d, fs=SR); y += g * u(sg.lfilter(b, a, x))
    return u(y)
def steamy(sec, d, lo=5200): t = T(sec); return u(shape(noise(sec), lambda t, f: bump(f, lo * (1 + .5 * np.exp(-t / .1)), .9) + .4 * bump(f, 900, .8)) * dec(t, .012, d))
def flesh(k=1.0, wet=.0):
    """Kontak + tamparan + badan + serat."""
    t = T(.24); slap = u(bp(noise(.24), 260 * k, 1500 * k) * dec(t, .0015, .02))
    return mix(.3, (click(.005, 700 * k, 5500), 0, 1.15), (slap, .001, 1.6), (thump(330 * k, 125 * k, .045, .28), .002, 1.0), (modal(240 * k, .2, "daging", n=7), .003, .7),
               (grains(.12, 9, lambda: snap(500, 1700)), .012, .35), *([(bubbles(.16, 7, .003, .009), .02, .4)] if wet else []))

# ================= pemain: gerak =================
@s("swing", 4, 80, 12)
def swing_1(v): return sat(mix(.34, (swordair(.3, .08, 2000, w=.42, rise=1.6, fall=1.5, p=2.4, floor=.1, parts=((1, 1), (1.7, .4), (.45, .45))), 0, 1), (sing(.3, bell_env(.3, .085, 2, 1.2), 1250 * rnd(.95, 1.05)), 0, .11)), 1.3)
@s("swing", 4, 80, 12)
def swing_2(v):   # tebasan balik: dua sisi bilah lewat, lebih gelap, melorot
    return sat(mix(.36, (swordair(.24, .08, 1050, w=.4, p=2.6, floor=.1, parts=((1, 1), (.5, .7))), 0, 1), (swordair(.2, .045, 1900, w=.35, p=2.2), .125, .5), (sing(.3, bell_env(.3, .1, 2, 1), 980 * rnd(.95, 1.05)), 0, .1)), 1.3)
@s("swing", 4, 140, 15)
def swing_3(v):   # berat: tarikan, ledakan udara rendah, bilah berdengung sesudahnya
    t = T(.56)
    return sat(mix(.6, (swordair(.52, .14, 1250, w=.5, rise=2.6, fall=1.7, p=2.4, floor=.08, parts=((1, 1), (2.1, .35), (.42, .9)), flut=.25), 0, 1), (thump(150, 72, .07, .4, a=.02), .115, .6),
        (sing(.56, lambda t: pts(t, (0, 0), (.14, 1), (.56, .05)), 860 * rnd(.96, 1.04), .4), 0, .2), (whoosh(.3, .05, 420, w=.7), .11, .35)), 1.7)
@s("swing", 4, 30, 15)
def slash(v): return sat(mix(.3, (swordair(.26, .03, pick(v, 1700, 1300, 2000, 1500), w=.6, p=1.8, parts=((1, 1), (1.8, .35), (.5, .5))), 0, 1), (sing(.26, bell_env(.26, .03, 1, 1), 1250 * rnd(.9, 1.1)), 0, .11)), 1.3)
@s("foley", 4, 70, 25)
def dash(v): return sat(mix(.42, (whoosh(.38, .07, 900 * rnd(.9, 1.1), w=.6, fall=1.3, p=1.6, parts=((1, 1), (.4, .9), (3.2, .22)), flut=.35), 0, 1), (thump(140, 70, .04, .2), 0, .4),
    (grains(.2, 10, lambda: u(bp(noise(.03), 300, 1500) * dec(T(.03), .004, .008))), .02, .4)), 1.4)
@s("hit", 4, 20, 45)
def hurt(v):
    k = rnd(.93, 1.07); f = lambda t: lpts(t, (0, 165 * k), (.05, 215 * k), (.28, 120 * k))
    return sat(mix(.4, (flesh(.85), 0, 1), (voice(.28, f, bell_env(.28, .05, .8, 1.3), [(640, 130, 0), (1150, 160, -4), (2500, 300, -16)], rough=.25, breath=.5, bright=-8), .012, .75)), 1.6)
@s("big", 1, 10, 30)
def death(v):
    y = mix(4.4, (drum(46, .5, 2.2), 0, 1.2), (gong_(62, 4.2, .02), .01, .8), (whoosh(1.4, .12, 300, w=.9, fall=1), .05, .5), *[(pan(zheng(m, 2.2, .7, bend=-.6), p), .28 + i * .27, .42) for i, (m, p) in enumerate(((69, -.3), (66, .3), (62, -.2), (59, .2), (57, 0), (50, 0)))])
    return room(sat(y, 1.2), "lembah", .4, True)
@s("big", 1, 900, 120)
def respawn(v):
    y = mix(2.6, (qi(2.4, (50, 57, 62, 69), bell_env(2.4, .9, 1.6, 1.2), .3), 0, .8), (whoosh(1.5, .9, 1100, w=.7, rise=2.5), 0, .28), *[(pan(bowl(m, 1.7, .004), p), .82 + i * .07, .4) for i, (m, p) in enumerate(((69, -.4), (74, .4), (78, 0)))])
    return room(y, "balai", .35, True)
@s("foley", 4, 120, 25)
def swim(v): return sat(mix(.55, (whoosh(.42, .12, 520 * rnd(.9, 1.1), w=.9, p=1.4), 0, .9), (bubbles(.45, 24, .002, .011, lambda: rnd(.12, .8)), 0, .9)), 1.2)
@s("cast", 1, 260, 45)
def fly_start(v): return sat(room(mix(1.05, (whoosh(1.0, .26, 1250, w=.7, fall=1.2, flut=.2), 0, 1), (sing(.95, lambda t: pts(t, (0, 0), (.25, 1), (.95, 0)), 740, .8), 0, .3), (thump(130, 62, .1, .5, a=.03), .2, .5)), "hutan", .12), 1.4)
@s("foley", 1, 233, 30)
def fly_end(v): return sat(mix(.7, (whoosh(.36, .19, 700, w=.8), 0, .55), (thump(170, 80, .05, .3), .225, 1), (u(bp(noise(.2), 250, 1300) * dec(T(.2), .004, .03)), .228, .6), (sing(.4, lambda t: np.exp(-t / .1), 740, .4), .24, .12)), 1.3)

def stepper(v, body, dust, gap=.045, sec=.19):
    """Tumit lalu ujung kaki: dua tumbukan, yang kedua lebih ringan (kurva gaya tekan tanah)."""
    return mix(sec, (body(1.0), 0, 1), (body(1.25), gap * rnd(.85, 1.15), rnd(.35, .6)), (dust(), .004, 1))
def soft(lo, hi, d, a=.004): return u(bp(noise(.12), lo, hi) * dec(T(.12), a, d))
@s("step", 5, 5, 25)
def step(v): return stepper(v, lambda k: mix(.12, (thump(170 * k, 95 * k, .018, .1), 0, 1), (soft(220 * k, 900, .012), 0, .9)), lambda: grains(.13, 12, lambda: snap(700, 1900), lambda: R.uniform() ** 1.5 * .9) * .35 + grains(.13, 7, lambda: snap(5500, 9000)) * .10)
@s("step", 5, 4, 25)
def step_stone(v): return stepper(v, lambda k: mix(.12, (modal(410 * k * rnd(.94, 1.06), .1, "batu", n=8, hard=3500), 0, 1), (click(.0018, 600, 3500), 0, .5), (thump(210 * k, 120, .014, .08), 0, .7)), lambda: grains(.12, 4, lambda: snap(900, 2000)) * .2, .05)
@s("step", 5, 12, 30)
def step_snow(v): return stepper(v, lambda k: soft(180 * k, 750, .022, .008), lambda: grains(.15, 55, lambda: u(bp(noise(.012), 700, 1900) * dec(T(.012), .001, .003)), lambda: rnd(0, .85)) * .55 + grains(.15, 14, lambda: snap(5600, 8500)) * .07, .06, .2)
@s("step", 5, 5, 25)
def step_wood(v): return stepper(v, lambda k: mix(.16, (modal(185 * k * rnd(.93, 1.07), .15, "kayu", n=9, hard=2200), 0, 1), (thump(120, 82, .025, .12), 0, .8), (click(.002, 500, 2500), 0, .3)), lambda: soft(300, 900, .02) * .15, .055, .2)
@s("step", 5, 20, 35)
def step_water(v): return mix(.32, (whoosh(.22, .02, 650 * rnd(.9, 1.1), w=1, p=1.2), 0, .6), (thump(190, 95, .02, .1), 0, .6), (bubbles(.28, 13, .0022, .009, lambda: rnd(.05, .7)), .01, .9))
@s("step", 5, 14, 35)
def step_mud(v): return mix(.26, (soft(150, 620, .02, .008), 0, 1), (thump(120, 78, .02, .1), 0, .7), (bubbles(.2, 7, .005, .014, lambda: rnd(.25, .8), xi=.25), .02, .8))
@s("step", 5, 12, 35)
def step_sand(v): return stepper(v, lambda k: soft(200 * k, 700, .02, .009), lambda: u(shape(noise(.16), lambda t, f: bump(f, 1500, .6) + .5 * bump(f, 6500, .6)) * dec(T(.16), .014, .032)) * .6, .06, .2)
@s("step", 5, 4, 30)
def step_ice(v): return stepper(v, lambda k: mix(.16, (modal(560 * k, .14, "es", n=5, hard=2500, tan=.02), 0, .9), (click(.0015, 600, 2500), 0, .5)), lambda: grains(.15, 7, lambda: snap(5600, 9500)) * .16 + np.pad(soft(300, 900, .02), (0, N(.15) - N(.12))) * .4)

# ================= benturan =================
@s("hit", 5, 6, 18)
def hit(v): return sat(mix(.34, (flesh(pick(v, 1, .88, 1.12, .95, 1.05)), 0, 1), (whoosh(.12, .008, 1500, w=.5), 0, .28)), 1.9)
@s("hit", 4, 8, 22)
def hit_heavy(v): return sat(mix(.6, (flesh(.78), 0, 1), (thump(210, 58, .1, .5), .004, 1), (sing(.45, lambda t: np.exp(-t / .12), 900, .5), .005, .14), (room(flesh(.7), "rapat", .5), .01, .3)), 2.2)
@s("hit", 5, 4, 18)
def hit_stone(v):   # baja pada batu: denting pendek, badan batu, kerikil
    k = rnd(.92, 1.08)
    return sat(mix(.6, (modal(430 * k, .3, "batu", n=12, hard=5000), 0, 1), (click(.002, 800, 8000), 0, .6), (thump(240 * k, 105, .035, .25), 0, .8), (modal(1450 * k, .4, "baja", modes=(1, 3.9, 5.3), tan=.004), 0, .15), (debris(.5, 9, 500, 1900), .03, .35)), 1.6)
@s("hit", 4, 15, 20)
def hit_water(v): return sat(mix(.55, (soft(250, 1500, .02, .002), 0, .8), (thump(260, 95, .04, .25), 0, .8), (bubbles(.45, 18, .002, .013, lambda: .06 + R.uniform() ** 1.6 * .7, decay=5), .015, 1.1), (steamy(.35, .06, 6000), .005, .18)), 1.5)
@s("hit", 3, 5, 12)
def hit_wood(v): return sat(mix(.45, (modal(210 * rnd(.9, 1.1), .35, "kayu", n=12, hard=3000), 0, 1), (click(.002, 600, 5000), 0, .5), (thump(170, 90, .035, .2), 0, .7), (grains(.3, 6, lambda: snap(700, 1900)), .02, .25)), 1.6)
@s("hit", 3, 4, 12)
def parry(v):   # dua bilah bertemu: ragam baja tak serasi, 2-5 kHz sengaja jarang
    f = 690 * rnd(.93, 1.07)
    return room(sat(mix(.85, (modal(f, .8, "baja", modes=(1, 1.53, 2.37, 7.9, 9.6, 12.3), tan=.0035), 0, 1), (modal(f * 1.19, .7, "baja", modes=(1, 1.71, 8.3, 10.7), tan=.004), .004, .7), (click(.002, 900, 9000), 0, .6), (thump(260, 130, .03, .2), 0, .6)), 1.4), "rapat", .2)

# ================= jurus =================
@s("cast", 3, 60, 30)
def fire(v):   # nyala terhisap lalu melesat
    t = T(.78)
    roar = shape(noise(.78), lambda t, f: bump(f, lpts(t, (0, 260), (.06, 900), (.78, 230)), 1.0) + .5 * bump(f, 160, .8)) * pts(t, (0, 0), (.055, 1), (.2, .55), (.78, 0)) * (1 + .5 * L.slow(len(t), 28))
    return sat(mix(.82, (u(roar), 0, 1), (thump(170, 62, .09, .4, a=.012), .03, .8), (lapping(.7) * pts(T(.7), (0, .4), (.1, 1), (.7, 0)), 0, .5), (grains(.7, 26, lambda: snap(700, 8000), lambda: .08 + R.uniform() * .8), 0, .28), (steamy(.5, .09, 6500), .03, .14)), 1.8)
@s("impact", 4, 15, 25)
def fire_hit(v):
    y = mix(1.3, (thump(230, 50, .15, .9), 0, .95), (u(bp(noise(.5), 200, 2000) * dec(T(.5), .004, .055)), 0, 1.4), (click(.005, 500, 6000), 0, .9), (lapping(1.1) * np.exp(-T(1.1) / .3), .04, .5), (whoosh(.9, .05, 520, w=1, fall=1.2, p=1.2), .02, .6),
            (grains(1.1, 34, lambda: snap(700, 8000), lambda: .06 + R.uniform() ** 1.7 * .85), 0, .3), (debris(.9, 6), .12, .15))
    return room(sat(y, 2.2), "hutan", .16)
@s("hit", 4, 6, 30, .38)
def ice(v):   # retak: badan padat + pecahan yang berjatuhan
    k = rnd(.9, 1.12)
    return sat(mix(.8, (modal(520 * k, .3, "es", n=7, hard=3000, tan=.03), 0, .9), (click(.003, 700, 9000), 0, .6), (thump(250 * k, 110, .03, .2), 0, .7), (grains(.09, 16, lambda: snap(700, 9000)), .002, .5),
        (grains(.75, 26, shard, lambda: R.uniform() ** 1.6 * .75, decay=5), .01, .6)), 1.4)
@s("cast", 2, 305, 45, .38)
def ice_cast(v):   # enam bongkah pada 30, 85, .. 305 ms, makin besar dan makin rendah
    y = [(whoosh(.5, .28, 1100, w=.7), 0, .3), (qi(1.0, (74, 81), bell_env(1.0, .3), .5), 0, .14)]
    for k in range(6):
        at, g, q = .03 + k * .055, .42 + .116 * k, 1.35 - .12 * k
        y += [(modal(560 * q, .22, "es", n=6, hard=3200, tan=.03), at, g), (thump(300 * q, 120 * q, .025, .15), at, g * .7), (grains(.06, 9, lambda: snap(800, 9000)), at, g * .5), (grains(.6, 5, shard, lambda: R.uniform() ** 2 * .7), at, g * .38)]
    return room(sat(mix(1.2, *y), 1.4), "rapat", .2)
@s("cast", 3, 200, 25)
def bolt_charge(v):   # muatan naik, putus tepat saat menyambar
    e = lambda t: (t / .2) ** 2.4
    y = mix(.21, (arc(.2, 420, 700, 9000) * e(T(.2)), 0, 1), (shape(noise(.2), lambda t, f: bump(f, lpts(t, (0, 350), (.2, 1900)), .45), 512) * e(T(.2)) * .04, 0, 1), (glot(lpts(T(.2), (0, 95), (.2, 190)), .05, .4)[0] * e(T(.2)), 0, .35))
    return sat(y, 1.8)
@s("impact", 4, 3, 12)
def bolt(v):   # retak gelombang N, busur berderak, badan rendah
    t = T(1.0); w = np.linspace(1, -1, N(.0045))
    crack = mix(1.0, *[(w * R.choice((-1, 1)), at, g) for at, g in ((0, 1.6), (.006, .8), (.013, 1), (.024, .6), (.041, .7), (.068, .4))])
    y = mix(1.0, (crack, 0, .8), (u(bp(noise(.3), 400, 9000) * dec(T(.3), .0004, .026)), 0, 2.6), (arc(.7, 260, 700, 9000) * np.exp(-T(.7) / .16), .01, .8), (thump(230, 55, .11, .8), .002, .7),
            (sat(glot(lpts(T(.5), (0, 118), (.5, 70)), .12, .5)[0], 2) * np.exp(-T(.5) / .1), .01, .22))
    return room(sat(y, 2.2), "hutan", .18)
@s("hit", 2, 60, 60)
def bolt_water(v): return sat(mix(.75, (arc(.62, 180, 700, 9000) * pts(T(.62), (0, .3), (.05, 1), (.62, 0)), 0, 1), (bubbles(.65, 40, .0015, .007), 0, .7), (steamy(.6, .15), .02, .3), (glot(np.full(N(.6), 100.), .04, .5)[0] * np.exp(-T(.6) / .18), 0, .2)), 1.6)
@s("cast", 3, 70, 25)
def wind(v):   # bilah angin: siulan tepi di atas hempasan lebar
    k = pick(v, 1, .84, 1.2)
    return sat(mix(.76, (whoosh(.72, .07, 1300 * k, w=.8, fall=1.5, p=1.5, parts=((1, 1), (.4, .8), (4.6, .15))), 0, 1), (whoosh(.7, .08, 1700 * k, w=.09, fall=1.1, p=1.5, parts=((1, 1), (.503, .7))), 0, .33), (thump(130, 70, .05, .3, a=.02), .03, .4)), 1.4)
@s("hit", 3, 15, 20)
def wind_hit(v): return sat(mix(.4, (whoosh(.34, .015, 1100 * rnd(.9, 1.1), w=1, p=1.3), 0, 1), (thump(240, 95, .035, .22), 0, .9), (grains(.3, 14, lambda: u(bp(noise(.02), 500, 1900) * dec(T(.02), .003, .005))), .02, .35)), 1.6)
@s("impact", 3, 20, 35)
def quake(v):   # tanah terangkat: hentakan 0..140 ms lalu runtuhan
    hits = [(mix(.5, (thump(150 * rnd(.8, 1.2), 50, .1, .5), 0, 1), (modal(rnd(170, 330), .25, "batu", n=12, hard=2500), 0, .7)), at + rnd(0, .008), g) for at, g in ((.0, 1), (.03, .6), (.056, .7), (.084, .5), (.112, .55), (.14, .5))]
    return room(sat(mix(1.35, *hits, (u(bp(noise(1.2), 35, 260) * dec(T(1.2), .02, .28)), 0, 1), (debris(1.2, 46, 220, 1600), .03, .7), (u(shape(noise(.9), lambda t, f: bump(f, 700, .9))) * dec(T(.9), .06, .2), .02, .25)), 1.9), "hutan", .1)
@s("impact", 2, 60, 50)
def wall_crumble(v): return room(sat(mix(1.3, (debris(1.1, 60, 200, 1700, 1.3), .02, 1), (thump(120, 48, .13, .7, a=.02), .04, .9), (u(bp(noise(1.1), 60, 900) * dec(T(1.1), .05, .2)), 0, .9)), 1.7), "hutan", .1)
@s("cast", 3, 40, 25)
def orb(v): k = pick(v, 0, 2, -3); return sat(mix(.6, (qi(.5, (57 + k, 64 + k), lambda t: dec(t, .035, .11), .4, .02), 0, 1), (whoosh(.45, .045, 900, w=.6), 0, .7), (thump(200, 85, .05, .3, a=.01), .01, .6)), 1.5)
@s("hit", 3, 5, 20)
def orb_hit(v): return sat(mix(.55, (flesh(1.1), 0, .7), (modal(330 * rnd(.93, 1.07), .5, "perunggu", modes=(1, 1.48, 2.3, 5.6), tan=.012), 0, .7), (arc(.3, 150, 700, 8000) * np.exp(-T(.3) / .06), .005, .35)), 1.5)
@s("cast", 3, 30, 25)
def water_shot(v): return sat(mix(.5, (whoosh(.32, .03, 620 * rnd(.9, 1.1), w=.9, p=1.3), 0, .9), (thump(230, 100, .03, .2, a=.006), .005, .6), (bubbles(.42, 22, .002, .011, lambda: R.uniform() ** 1.4 * .8), .01, .9)), 1.4)
@s("hit", 3, 20, 30)
def steam(v): return sat(mix(1.0, (steamy(.95, .2, 5600), 0, .8), (u(shape(noise(.9), lambda t, f: bump(f, 1000 * np.exp(-t * .9) + 300, .9))) * dec(T(.9), .012, .17), 0, .9), (thump(180, 90, .04, .25), 0, .5), (bubbles(.8, 26, .002, .008), .02, .35)), 1.3)
@s("hit", 5, 15, 30)
def splash(v):   # permukaan pecah, rongga menutup (~90 ms), butir jatuh
    k = pick(v, 1, .85, 1.15, .7, 1.05)
    return sat(mix(.85, (u(shape(noise(.4), lambda t, f: bump(f, lpts(t, (0, 700 * k), (.03, 1500 * k), (.4, 600)), .9) + .15 * bump(f, 7000, .7))) * dec(T(.4), .01, .07), 0, 1), (thump(210 * k, 90 * k, .035, .2), 0, .7),
        (bubble(.0105 / k, .25), .085, .7), (bubble(.0075 / k, .2), .11, .5), (bubbles(.7, 44, .0014, .008, lambda: .1 + R.uniform() ** 1.5 * .8, decay=4), 0, .95)), 1.4)
@s("impact", 2, 20, 35)
def splash_big(v): return room(sat(mix(1.7, (splash(3), 0, .9), (u(shape(noise(1.3), lambda t, f: bump(f, lpts(t, (0, 500), (.06, 1100), (1.3, 380)), 1.1))) * dec(T(1.3), .015, .22), 0, 1), (thump(130, 46, .14, .8), 0, 1), (bubbles(1.5, 110, .0015, .018, lambda: .05 + R.uniform() ** 1.6 * .85, decay=2.2), 0, .9)), 1.8), "hutan", .12)

# ================= musuh =================
SERIGALA = [(520, 150, 0), (1150, 230, -5), (2500, 500, -18)]
def growl(sec, f0, f1, size=1.0, peak=None, rough=.55, breath=.5, forms=SERIGALA, flut=26):
    peak = peak or sec * .93; t = T(sec); fl = 1 - .45 * (.5 + .5 * np.sin(TAU * np.cumsum(flut * (1 + .15 * L.slow(len(t), 6))) / SR))
    return sat(voice(sec, lambda t: lpts(t, (0, f0), (sec, f1)), bell_env(sec, peak, 1.1, .7), forms, size, .05, rough, breath, -6, lambda t: t / sec) * fl, 2.2)
def bark(sec, f0, f1, f2, size=1.0, peak=.05, rough=.35, forms=SERIGALA, breath=.4):
    return sat(voice(sec, lambda t: lpts(t, (0, f0), (peak, f1), (sec, f2)), bell_env(sec, peak, .8, 1.5), forms, size, .04, rough, breath, -5, lambda t: np.sin(np.pi * np.clip(t / sec, 0, 1))), 2)
def cry(sec, f0, f1, f2, size=1.0): return voice(sec, lambda t: lpts(t, (0, f0), (sec * .25, f1), (sec, f2)), bell_env(sec, sec * .2, .8, 1.2), [(900, 250, 0), (1700, 300, -6)], size, .025, .1, .2, -9)
def lunge(sec, top): return whoosh(sec, .06, top * rnd(.92, 1.08), w=.9, p=1.4)
def fall(k=1.0): return mix(.4, (thump(150 * k, 68 * k, .05, .3), 0, 1), (soft(160, 700, .03, .005), 0, .7))

@s("voice", 3, 400, 60)
def wolf_growl(v): return growl(.44, 84 * rnd(.93, 1.08), 112)
@s("voice", 3, 60, 30)
def wolf_attack(v): return mix(.42, (bark(.26, 190, 330 * rnd(.93, 1.07), 150), .01, 1), (lunge(.36, 750), 0, .5), (mix(.05, (click(.002, 900, 6000), 0, 1), (modal(900, .05, "kayu", n=4), 0, .6)), .18, .3))
@s("voice", 3, 60, 40)
def wolf_hurt(v): return mix(.32, (cry(.28, 420, 760 * rnd(.9, 1.1), 380), 0, 1), (bark(.2, 200, 260, 140), 0, .4))
@s("voice", 2, 70, 60)
def wolf_die(v): return room(mix(.8, (cry(.6, 520, 640 * rnd(.93, 1.07), 210), 0, 1), (growl(.5, 110, 62, peak=.08), .08, .5), (fall(), .36, .55)), "hutan", .12)
@s("voice", 2, 700, 500)
def howl(v):
    k = pick(v, 1, .88); f = lambda t: lpts(t, (0, 270 * k), (.28, 520 * k), (.55, 590 * k), (1.3, 565 * k), (1.75, 470 * k), (2.1, 330 * k)) * (1 + .012 * np.sin(TAU * 5 * t) * np.clip(t - .5, 0, 1))
    return room(voice(2.1, f, lambda t: pts(t, (0, 0), (.2, .6), (.6, 1), (1.4, .85), (2.1, 0)), [(560, 260, 0), (1150, 220, -9)], 1, .008, .04, .16, -11), "lembah", .45)
@s("voice", 3, 400, 60)
def icewolf_growl(v): return mix(.46, (growl(.44, 96 * rnd(.95, 1.06), 134, .92, breath=.8), 0, 1), (grains(.42, 12, lambda: shard(1000, 1800), lambda: R.uniform() ** .6 * .9), 0, .22))
@s("voice", 3, 60, 30)
def icewolf_attack(v): return mix(.5, (bark(.26, 220, 380 * rnd(.94, 1.06), 170, .92, breath=.8), .01, 1), (lunge(.36, 950), 0, .5), (grains(.4, 12, lambda: shard(1000, 1800), lambda: .1 + R.uniform() ** 1.6 * .7), .03, .35))
BABI = [(420, 170, 0), (980, 260, -3), (2100, 500, -14)]
@s("voice", 2, 700, 80)
def boar_charge(v):   # dua garukan kaki (120, 400 ms) lalu dengus memuncak
    scr = lambda: mix(.24, (u(shape(noise(.22), lambda t, f: bump(f, 620, .8))) * bell_env(.22, .06)(T(.22)), 0, 1), (debris(.22, 9, 400, 1500), 0, .5))
    return sat(mix(.8, (scr(), .06, .6), (scr(), .34, .7), (growl(.36, 70, 118 * rnd(.94, 1.06), 1.25, .31, .6, 1.0, BABI, 34), .4, 1)), 1.4)
@s("voice", 2, 90, 90)
def boar_run(v):
    hoof = lambda k: mix(.14, (thump(150 * k, 72, .028, .13), 0, 1), (soft(200, 900, .012, .002), 0, .6))
    e = np.linspace(1, .5, 8)
    return sat(mix(1.15, (bark(.42, 150, 300 * rnd(.94, 1.06), 170, 1.2, .08, .5, BABI, .7), 0, 1), *[(hoof(rnd(.9, 1.1)), i * .125 + d, e[i] * g) for i in range(8) for d, g in ((0, .75), (.045, .5))], (growl(.9, 95, 80, 1.25, .2, .6, .9, BABI, 16), .2, .4)), 1.4)
@s("voice", 2, 380, 60)
def boar_snort(v): return mix(.42, (growl(.4, 78, 125 * rnd(.94, 1.06), 1.2, rough=.6, breath=1.3, forms=BABI, flut=38), 0, 1))
@s("voice", 2, 20, 40)
def boar_attack(v): return sat(mix(.36, (bark(.26, 170, 230, 120, 1.2, .03, .5, BABI, .8), 0, 1), (lunge(.28, 700), 0, .5), (fall(.9), .01, .4)), 1.3)
@s("impact", 2, 5, 15)
def boar_crash(v): return room(sat(mix(.9, (fall(.8), 0, 1), (modal(160, .4, "kayu", n=12, hard=2500), 0, .8), (click(.004, 500, 5000), 0, .5), (debris(.7, 18, 250, 1500), .03, .5), (cry(.3, 330, 420, 200, 1.3), .05, .35)), 2), "hutan", .12)
@s("voice", 2, 60, 50)
def boar_hurt(v): return mix(.34, (bark(.3, 260, 470 * rnd(.93, 1.07), 240, 1.05, .06, .3, BABI, .5), 0, 1))
@s("voice", 2, 100, 70)
def boar_die(v): return room(mix(.95, (bark(.65, 330, 430, 95, 1.2, .1, .5, BABI, .7), 0, 1), (fall(.8), .42, .9)), "hutan", .12)
@s("foley", 2, 40, 30)
def fox_hop(v): return mix(.42, (lunge(.35, 1050), 0, .8), (thump(190, 110, .02, .1), 0, .4), (cry(.13, 700, 980 * rnd(.93, 1.07), 800, .85), .02, .35), (fall(1.4), .345, .3))
@s("voice", 2, 530, 60)
def fox_charge(v):   # nada gaib menanjak, bisikan mundur
    e = lambda t: pts(t, (0, 0), (.3, .35), (.53, 1), (.56, 0)); t = T(.56); g = lpts(t, (0, 1), (.56, 1.5)); y = 0
    for r, a in ((1, 1), (1.498, .7), (2.01, .4), (2.99, .25), (13, .08)): y = y + a * np.sin(TAU * np.cumsum(330 * r * g * (1 + .008 * np.sin(TAU * 7 * t + r))) / SR + r) * (.7 + .3 * L.slow(len(t), 12))
    return sat(mix(.57, (u(y) * e(t), 0, .8), (u(shape(noise(.56), lambda t, f: bump(f, lpts(t, (0, 600), (.56, 1500)), .35) + .3 * bump(f, 6500, .5))) * e(t), 0, .7)), 1.4)
@s("voice", 2, 40, 40)
def fox_hurt(v): return cry(.24, 620, 1050 * rnd(.93, 1.06), 600, .8)
@s("voice", 2, 90, 70)
def fox_die(v): return room(mix(.75, (cry(.5, 800, 980, 330, .85), 0, 1), (qi(.7, (69, 76), lambda t: dec(t, .1, .2), .8, .02), .12, .4), (fall(1.3), .33, .35)), "hutan", .2)
@s("voice", 3, 320, 60, .36)
def snake_hiss(v):
    e = lambda t: pts(t, (0, 0), (.1, .4), (.32, 1), (.38, 0))
    return mix(.4, (u(shape(noise(.38), lambda t, f: bump(f, 6400, .5) + .55 * bump(f, 1500, .5) + .3 * bump(f, 700, .5))) * e(T(.38)) * (1 + .25 * L.slow(N(.38), 40)), 0, 1), (grains(.36, 26, lambda: snap(900, 1900), lambda: R.uniform() ** .7), 0, .3))
@s("voice", 3, 50, 30, .36)
def snake_bite(v): return sat(mix(.34, (u(shape(noise(.26), lambda t, f: bump(f, 5800, .7) + .8 * bump(f, 1100, .8))) * bell_env(.26, .045)(T(.26)), 0, .8), (lunge(.24, 900), 0, .6), (flesh(1.35), .045, .7)), 1.4)
@s("voice", 2, 480, 80)
def snake_gurgle(v): return sat(mix(.53, (bubbles(.5, 34, .003, .014, lambda: R.uniform() ** .55 * .95, xi=.2), 0, 1), (growl(.5, 60, 92, 1.3, rough=.5, breath=1), 0, .4)), 1.5)
@s("voice", 2, 40, 40, .36)
def snake_hurt(v): return mix(.3, (u(shape(noise(.26), lambda t, f: bump(f, 6200, .6) + .8 * bump(f, 1300, .6))) * bell_env(.26, .04)(T(.26)), 0, 1), (cry(.2, 300, 420, 200, 1.1), 0, .35))
@s("voice", 2, 60, 60, .36)
def snake_die(v): return mix(.85, (u(shape(noise(.75), lambda t, f: bump(f, lpts(t, (0, 6500), (.75, 5200)), .6) + .8 * bump(f, lpts(t, (0, 1500), (.75, 600)), .6))) * bell_env(.75, .06, 1, 2)(T(.75)), 0, 1), (fall(1.2), .28, .8), (grains(.5, 20, lambda: snap(800, 1900)), .25, .3))
@s("boss", 2, 900, 120)
def golem_raise(v):   # batu menggesek batu, makin rapat
    t = T(.95); e = pts(t, (0, .1), (.88, 1), (.95, .2))
    grind = shape(noise(.95) * (.35 + .65 * np.abs(L.slow(len(t), 55))), lambda t, f: bump(f, lpts(t, (0, 170), (.95, 330)), .5) + .5 * bump(f, 620, .3) + .3 * bump(f, 1150, .3))
    return sat(mix(1.0, (u(grind) * e, 0, 1), (debris(.95, 40, 250, 1500, .6), 0, .5), (u(bp(noise(.95), 35, 120)) * e, 0, .7)), 1.7)
@s("impact", 2, 8, 20)
def golem_slam(v): return room(sat(mix(1.6, (thump(190, 46, .17, 1.1), 0, 1.0), (modal(210, .5, "batu", n=16, hard=2600), 0, 1), (click(.008, 300, 4000), 0, 1.4), (debris(1.4, 50, 220, 1600), .03, .7), (u(bp(noise(.8), 60, 700) * dec(T(.8), .005, .13)), 0, .8)), 2.3), "hutan", .16)
@s("impact", 1, 20, 90)
def golem_die(v): return room(sat(mix(1.7, *[(modal(rnd(130, 260), .35, "batu", n=12, hard=2500), a, g) for a, g in ((0, 1), (.09, .7), (.17, .9), (.3, .6), (.42, .5))], (thump(120, 44, .2, 1), .01, 1.1), (debris(1.5, 90, 200, 1700, 1.4), 0, .9), (growl(.7, 58, 36, 2.4, .1, .6), 0, .4)), 2), "hutan", .14)
@s("voice", 2, 530, 70)
def spirit_charge(v):
    e = lambda t: pts(t, (0, .05), (.53, 1), (.57, 0)); return sat(mix(.6, (u(shape(noise(.57), lambda t, f: bump(f, lpts(t, (0, 260), (.57, 1100)), .7))) * e(T(.57)) * (1 + .45 * L.slow(N(.57), 30)), 0, 1), (lapping(.57) * e(T(.57)), 0, .6), (grains(.55, 20, lambda: snap(700, 8000), lambda: R.uniform() ** .6), 0, .3), (voice(.55, lambda t: lpts(t, (0, 130), (.55, 230)), e, SERIGALA, .9, .08, .5, 3, -6), 0, .35)), 1.6)
@s("voice", 2, 430, 60)
def spirit_flare(v): return sat(mix(.48, (u(shape(noise(.46), lambda t, f: bump(f, lpts(t, (0, 200), (.46, 700)), .9))) * pts(T(.46), (0, .05), (.43, 1), (.46, 0)) * (1 + .5 * L.slow(N(.46), 24)), 0, 1), (lapping(.46) * pts(T(.46), (0, .1), (.44, 1), (.46, 0)), 0, .9)), 1.7)
@s("voice", 2, 90, 50)
def spirit_dash(v): return sat(mix(.62, (whoosh(.6, .09, 700, w=1, p=1.2, flut=.5), 0, 1), (lapping(.55) * np.exp(-T(.55) / .2), 0, .7), (grains(.55, 16, lambda: snap(700, 8000)), .03, .3)), 1.7)
@s("voice", 2, 50, 50)
def spirit_hurt(v): return sat(mix(.4, (whoosh(.36, .04, 850, w=.9, p=1.2, flut=.6), 0, 1), (voice(.3, lambda t: lpts(t, (0, 300), (.3, 160)), bell_env(.3, .04), SERIGALA, .85, .1, .5, 2.5, -5), 0, .6)), 1.5)
@s("voice", 1, 60, 60)
def spirit_die(v): return room(sat(mix(1.0, (whoosh(.95, .05, 900, w=1, p=1.1, fall=1.2, flut=.5), 0, 1), (voice(.7, lambda t: lpts(t, (0, 320), (.7, 75)), bell_env(.7, .05, 1, 1.6), SERIGALA, 1, .1, .5, 2.5, -6), 0, .7), (grains(.9, 26, lambda: snap(700, 8000), lambda: R.uniform() ** 1.6), 0, .3)), 1.5), "hutan", .15)
NAPAS = [(700, 300, 0), (1300, 350, -3), (6200, 1800, -12)]
def breath_(sec, peak, g=1): return u(shape(noise(sec), lambda t, f: bump(f, 750, .4) + .6 * bump(f, 1450, .35) + .2 * bump(f, 6000, .5))) * bell_env(sec, peak, 1.2, 1)(T(sec)) * g
@s("voice", 2, 320, 60)
def rogue_draw(v): e = lambda t: pts(t, (0, 0), (.06, .25), (.3, 1), (.34, .3), (.7, 0)); return mix(.7, (sing(.7, e, 1010 * rnd(.95, 1.05), .35), 0, .8), (u(shape(noise(.36), lambda t, f: bump(f, lpts(t, (0, 700), (.36, 1700)), .4) + .3 * bump(f, 6500, .5))) * pts(T(.36), (0, 0), (.3, 1), (.36, 0)), 0, .8), (breath_(.34, .2), 0, .25))
@s("foley", 2, 180, 40)
def rogue_ready(v): return mix(.24, (whoosh(.22, .17, 700, w=.7), 0, 1), (grains(.2, 9, lambda: u(bp(noise(.02), 400, 1600) * dec(T(.02), .003, .005))), 0, .4))
@s("voice", 2, 630, 70)
def rogue_focus(v): return sat(mix(.7, (qi(.68, (50, 57, 58), lambda t: pts(t, (0, 0), (.63, 1), (.68, 0)), .5, .012), 0, 1), (breath_(.6, .4), 0, .45), (whoosh(.66, .62, 1100, w=.6), 0, .4)), 1.4)
@s("voice", 1, 900, 200)
def rogue_pill(v): return mix(1.15, (modal(1250, .08, "kayu", n=4), .2, .5), (click(.003, 600, 4000), .24, .35), (bubble(.012, .5), .42, .5), (thump(150, 95, .03, .15), .41, .4), (qi(.75, (57, 62, 66), lambda t: pts(t, (0, 0), (.5, 1), (.75, 0)), .3), .4, 1.6))
@s("voice", 3, 45, 40)
def rogue_hurt(v): k = rnd(.92, 1.08); return voice(.26, lambda t: lpts(t, (0, 135 * k), (.04, 180 * k), (.26, 100 * k)), bell_env(.26, .045, .8, 1.4), [(600, 120, 0), (1020, 150, -4), (2400, 300, -18)], 1.05, .03, .3, .55, -8)
@s("voice", 2, 60, 60)
def rogue_die(v): return room(mix(.95, (voice(.6, lambda t: lpts(t, (0, 170), (.08, 200), (.6, 82)), bell_env(.6, .06, .8, 1.6), [(620, 130, 0), (980, 160, -4), (2400, 300, -18)], 1.05, .03, .4, .7, -8), 0, 1), (fall(.95), .42, .8), (modal(820, .5, "baja", modes=(1, 1.55, 7.4), tan=.006), .5, .16)), "hutan", .12)

# ================= bos =================
RAJA = [(480, 150, 0), (1080, 230, -4), (2300, 450, -16)]
def king_growl_(sec, f0, f1, **k): return mix(sec, (growl(sec, f0, f1, 1.55, forms=RAJA, flut=19, **k), 0, 1), (growl(sec, f0 / 2, f1 / 2, 2.1, forms=RAJA, flut=13, **k), 0, .7))
@s("boss", 1, 1300, 250)
def king_howl(v):
    f = lambda d: lambda t: lpts(t, (0, 120), (.35, 175), (1.1, 330), (1.35, 392), (1.9, 370), (2.6, 170)) * d * (1 + .012 * np.sin(TAU * 4.4 * t) * np.clip(t - .9, 0, 1)); e = lambda t: pts(t, (0, 0), (.3, .3), (1.05, .7), (1.3, 1), (1.8, .8), (2.6, 0))
    return room(sat(mix(2.7, (voice(2.6, f(1), e, RAJA, 1.35, .012, .15, .2, -8), 0, 1), (voice(2.6, f(1.006), e, RAJA, 1.6, .02, .5, .4, -7), 0, .5), (growl(1.2, 62, 90, 1.8, 1.0, forms=RAJA), 0, .5)), 1.4), "lembah", .4)
@s("boss", 2, 480, 120)
def king_growl(v): return king_growl_(.6, 66 * rnd(.95, 1.05), 96, peak=.48)
@s("boss", 2, 320, 60)
def king_snarl(v): return mix(.38, (king_growl_(.36, 84, 128 * rnd(.95, 1.05)), 0, 1), (breath_(.34, .3), 0, .2))
@s("boss", 2, 70, 35)
def king_lunge(v): return sat(mix(.72, (bark(.45, 120, 210 * rnd(.95, 1.05), 88, 1.5, .07, .45, RAJA, .5), 0, 1), (whoosh(.6, .07, 520, w=1, p=1.3), 0, .7), (thump(130, 54, .08, .4), .27, .4)), 1.6)
@s("boss", 2, 20, 20)
def king_claw(v): return sat(mix(.55, *[(whoosh(.24, .02, f, w=.5, p=1.5), a, .8) for a, f in ((0, 1300), (.028, 1050), (.06, 860))], (bark(.36, 140, 190, 85, 1.5, .03, .5, RAJA, .6), 0, .7), (thump(170, 65, .06, .3), .01, .6)), 1.8)
@s("boss", 1, 680, 90)
def king_crouch(v): return mix(.75, (king_growl_(.72, 50, 112, peak=.67), 0, 1), (debris(.7, 14, 300, 1300, .7), 0, .25))
@s("boss", 1, 60, 60)
def king_leap(v): return room(sat(mix(1.0, (bark(.85, 120, 235, 100, 1.5, .1, .5, RAJA, .5), 0, 1), (whoosh(.95, .06, 420, w=1, p=1, fall=.9), 0, .8), (thump(150, 50, .1, .5), 0, .8)), 1.7), "hutan", .15)
@s("boss", 1, 8, 20)
def king_slam(v): return room(sat(mix(2.0, (thump(180, 42, .2, 1.4), 0, 1.1), (modal(190, .5, "batu", n=16, hard=2400), 0, .8), (click(.009, 250, 4000), 0, 1.5), (u(bp(noise(1.2), 70, 800) * dec(T(1.2), .006, .16)), 0, .9), (debris(1.7, 60, 200, 1500), .05, .7), (growl(.8, 70, 50, 1.7, .1, forms=RAJA), .1, .35)), 2.4), "lembah", .16)
@s("boss", 3, 60, 40)
def king_hurt(v): return sat(bark(.36, 150, 250 * rnd(.94, 1.06), 105, 1.45, .06, .45, RAJA, .5), 1.4)
@s("big", 1, 120, 150)
def king_die(v):
    e = lambda t: pts(t, (0, 0), (.1, 1), (.6, .8), (1.3, .5), (2.1, 0))
    return room(sat(mix(2.6, (voice(2.1, lambda t: lpts(t, (0, 210), (.12, 360), (.8, 260), (2.1, 62)), e, RAJA, 1.45, .025, .3, .35, -7), 0, 1), (growl(1.5, 80, 38, 2, .15, forms=RAJA), .2, .6), (thump(110, 40, .2, 1.2), 1.15, .9), (debris(.8, 20), 1.18, .25)), 1.6), "lembah", .4, True)
NAGA = [(400, 130, 0), (880, 200, -3), (1750, 350, -9)]
def dragon(sec, f0, f1, f2, peak, a=1.2, b=1.2, size=2.0, breath=.6, rough=.5):
    """Tiga lapis: tenggorokan, dada satu oktaf di bawah, dan desis sisik."""
    f = lambda q: lambda t: lpts(t, (0, f0 * q), (peak, f1 * q), (sec, f2 * q)); e = bell_env(sec, peak, a, b); m = lambda t: e(t)
    return sat(mix(sec, (voice(sec, f(1), e, NAGA, size, .035, rough, breath, -5, m), 0, 1), (voice(sec, f(.5), e, NAGA, size * 1.35, .05, .6, .8, -6, m), 0, .85), (u(shape(noise(sec), lambda t, f: bump(f, 1300, .6) + .25 * bump(f, 6500, .6))) * e(T(sec)) * (1 + .5 * L.slow(N(sec), 24)), 0, .22)), 2.2)
@s("boss", 2, 500, 250)
def roar(v): k = pick(v, 1, .9); return room(dragon(1.7, 85 * k, 150 * k, 58 * k, .45, .9, 1.3), "lembah", .28)
@s("boss", 1, 830, 100)
def naga_rush_up(v): return mix(.9, (dragon(.88, 62, 142, 135, .82, 1.6, .6), 0, 1), (bubbles(.85, 40, .004, .02, lambda: R.uniform() ** .6), 0, .4))
@s("boss", 1, 120, 60)
def naga_rush(v): return room(sat(mix(1.2, (dragon(.9, 120, 175, 70, .12, .8, 1.3), 0, 1), (whoosh(1.1, .12, 420, w=1.1, p=1.1), 0, .8), (splash(1), .03, .6), (bubbles(1.0, 60, .002, .018), .05, .5)), 1.7), "hutan", .14)
@s("boss", 1, 780, 100)
def naga_inhale(v): e = lambda t: pts(t, (0, 0), (.78, 1), (.82, 0)); return mix(.84, (u(shape(noise(.82), lambda t, f: bump(f, lpts(t, (0, 260), (.82, 950)), .5) + .5 * bump(f, 420, .35))) * e(T(.82)), 0, 1), (dragon(.82, 48, 74, 70, .77, 1.8, .5, breath=1.5), 0, .6), (bubbles(.8, 26, .004, .016, lambda: R.uniform() ** .5), 0, .4))
@s("boss", 1, None)
def naga_spray(v):   # arus deras 1,5 dtk, berdenyut tiap 130 ms seperti pelurunya
    t = T(1.9); e = pts(t, (0, 0), (.08, 1), (1.5, .85), (1.9, 0)); pul = 1 + .3 * np.cos(TAU * t / .13)
    return sat(mix(1.95, (u(shape(noise(1.9), lambda t, f: bump(f, 750, 1.1) + .35 * bump(f, 240, .7) + .12 * bump(f, 6800, .6))) * e * pul, 0, 1), (bubbles(1.8, 190, .0015, .012), 0, .7), (dragon(1.7, 70, 88, 60, .3, .8, .8, breath=1), 0, .55)), 1.5)
@s("boss", 1, 1080, 130)
def naga_flood_up(v): return mix(1.15, (dragon(1.13, 50, 128, 120, 1.07, 1.8, .5), 0, .9), (u(bp(noise(1.13), 35, 200)) * pts(T(1.13), (0, 0), (1.08, 1), (1.13, 0)), 0, .7), (bubbles(1.1, 90, .003, .022, lambda: R.uniform() ** .5, xi=.2), 0, .6))
@s("boss", 1, 20, 40)
def naga_flood(v): return room(sat(mix(2.2, (splash_big(0), 0, 1), (mix(1, (splash_big(1), 0, 1)), .09, .5), (thump(120, 38, .22, 1.3), 0, 1.1), (u(shape(noise(1.9), lambda t, f: bump(f, lpts(t, (0, 900), (1.9, 300)), 1.0))) * dec(T(1.9), .03, .45), .02, .6)), 1.6), "lembah", .16)
@s("boss", 1, 1500, 200)
def naga_storm(v): return room(mix(1.75, (dragon(1.72, 55, 165, 150, 1.5, 1.5, .7), 0, 1), (arc(1.6, 90, 700, 8000) * (T(1.6) / 1.6) ** 2.5, .05, .4), (u(bp(noise(1.7), 30, 160)) * pts(T(1.7), (0, 0), (1.55, 1), (1.7, 0)), 0, .5)), "lembah", .25)
@s("boss", 3, 60, 40)
def naga_hurt(v): return dragon(.45, 120, 185 * rnd(.93, 1.07), 85, .06, .8, 1.3, 1.8)
@s("big", 1, 150, 250)
def naga_die(v):
    y = mix(4.0, (dragon(3.0, 110, 200, 30, .15, .8, .9), 0, 1), (dragon(1.4, 90, 120, 28, .1, .8, 1.2, 2.4), 1.0, .5), (bubbles(2.8, 160, .002, .02), .2, .4), (thump(100, 34, .3, 1.6), 1.9, .9), (splash_big(0), 1.92, .6))
    return room(y, "lembah", .4, True)

# ================= langit, kesengsaraan, terobosan =================
def rumble(sec, *e): return two(lambda: u(bp(noise(sec), 30, 170))) * pts(T(sec), *e)[:, None]
@s("thunder", 3, 40, 90)
def thunder(v):
    y = mix(4.8, (L.thunder(4.6, pick(v, 70, 110, 90), 1000, bright=1.8) * pts(T(4.6), (0, 1), (1, .7), (2.4, .3), (4.6, 0))[:, None], 0, 1), (u(bp(noise(1.2), 350, 6000) * dec(T(1.2), .002, .09)), 0, .5), (rumble(4.6, (0, .1), (.15, .6), (1.2, .35), (2.6, .15), (4.6, 0)) * (.4 + .6 * np.abs(L.slow(N(4.6), 3)))[:, None], 0, .3), (thump(110, 36, .2, 1.2), .004, .5))
    return room(sat(y, 2.4), "lembah", .22, True)
@s("thunder", 3, 800, 700)
def thunder_far(v):
    y = lp(L.thunder(6.2, pick(v, 700, 1000, 850), 1700, wide=900, bright=.35), 520, 1) * pts(T(6.2), (0, .25), (.6, 1), (2.5, .7), (6.2, 0))[:, None]
    return room(mix(6.4, (u(y), 0, 1), (rumble(6.2, (0, 0), (.8, 1), (2.4, .6), (3.4, .7), (6.2, 0)), 0, .6)), "lembah", .4, True)
@s("big", 1, 20, 60)
def gong(v): return room(mix(5.6, (two(lambda: gong_(73.4, 5.4)), 0, 1), (drum(52, .3, 1.6), 0, .5)), "balai", .25, True)
@s("big", 1, 2300, 250)
def trib_start(v):   # langit menutup selama 2,4 dtk lalu terputus
    e = pts(T(2.4), (0, .05), (1.2, .35), (2.32, 1), (2.4, 0))[:, None]
    return room(mix(2.5, (rumble(2.4, (0, .2), (2.3, 1), (2.4, 0)), 0, .8), (two(lambda: u(shape(noise(2.4), lambda t, f: bump(f, lpts(t, (0, 200), (2.4, 1100)), .6)))) * e, 0, .55), (arc(2.3, 60, 700, 8000) * (T(2.3) / 2.3) ** 2, 0, .25), (qi(2.4, (38, 45, 46), lambda t: pts(t, (0, .1), (2.3, 1), (2.4, 0)), .2), 0, .6)), "lembah", .2, True)
@s("cast", 3, 1040, 60)
def trib_charge(v):   # hitungan 1,05 dtk: berdenyut makin cepat, mengunci di 670 ms
    t = T(1.05); e = pts(t, (0, .06), (.66, .4), (.67, .62), (1.04, 1), (1.05, .6)); rate = lpts(t, (0, 5), (1.05, 24)); am = .6 + .4 * np.cos(TAU * np.cumsum(rate) / SR)
    y = mix(1.06, (qi(1.05, (57, 64, 69), lambda t: 1 + 0 * t, .3, .015) * e * am, 0, .8), (arc(1.05, 170, 700, 9000) * e ** 1.6, 0, .6), (u(shape(noise(1.05), lambda t, f: bump(f, lpts(t, (0, 400), (1.05, 1800)), .4))) * e, 0, .45), (modal(690, .35, "perunggu", modes=(1, 1.5, 2.6), tan=.01), .67, .5))
    return sat(y, 1.5)
@s("thunder", 4, 3, 25)
def trib_bolt(v):
    y = mix(3.2, (bolt(v), 0, 1.5), (L.thunder(3.0, 45, 700) * np.exp(-T(3.0) / .8)[:, None], 0, .55), (thump(150, 36, .26, 1.6), 0, .7), (rumble(3, (0, .5), (.4, .4), (3, 0)), 0, .3), (qi(1.6, (45, 52), lambda t: dec(t, .01, .35), .2, .02), 0, .25))
    return room(sat(y, 2.4), "lembah", .22, True)
@s("big", 1, 10, 40)
def trib_fail(v): return room(mix(2.2, (gong_(55, 2.0, .01), 0, .8), (grains(.5, 22, lambda: shard(700, 1500), lambda: R.uniform() ** 2), 0, .5), (thump(140, 40, .16, .9), 0, 1), *[(zheng(m, 1.6, .7, bend=-1), .16 + i * .16, .4) for i, m in enumerate((58, 57, 50))]), "balai", .3, True)
@s("big", 1, 280, 300)
def breakthrough(v):   # puncak di 0, 140, 280 ms: tepat tiga cincin emas
    y = [(gong_(73.4, 4.6), 0, .7), (rumble(2, (0, 1), (2, 0)), 0, .5)]
    for i, (m, g) in enumerate(((38, 1), (45, .85), (50, 1))): y += [(drum(56 + 8 * i, .24, 1.2), .14 * i, g), (zheng(m + 24, 2.6, 1), .14 * i, .5), (zheng(m + 12, 2.6, 1), .14 * i, .5)]
    for i, m in enumerate((62, 66, 69, 74, 78, 81, 86)): y.append((pan(zheng(m, 2.4, .8), (-1) ** i * .5), .42 + i * .06, .34))
    for i, m in enumerate((74, 81, 86)): y.append((pan(bowl(m, 2.8, .005), (-1) ** i * .6), .9 + i * .17, .25))
    y.append((qi(3.8, (50, 57, 62, 66, 69), lambda t: pts(t, (0, 0), (.5, 1), (1.6, .8), (3.8, 0)), .25), .1, .5))
    return room(mix(4.8, *y), "balai", .3, True)
@s("big", 1, 460, 450)
def levelup(v):
    y = [(pan(zheng(m, 1.8, .8), -.5 + i * .11), i * .046, .55) for i, m in enumerate((50, 57, 62, 64, 66, 69, 71, 74, 76, 78))]
    return room(mix(2.4, *y, (bowl(74, 1.9, .004), .46, .5), (bowl(81, 1.7, .004), .5, .3), (drum(82, .12), 0, .35), (qi(1.9, (62, 69), bell_env(1.9, .5), .3), 0, .2)), "balai", .25, True)

# ================= barang, UI, meditasi =================
@s("foley", 4, 90, 30)
def harvest(v): return mix(.42, (grains(.3, 16, lambda: u(bp(noise(.018), 500, 1900) * dec(T(.018), .002, .004)), lambda: rnd(.05, .7)), 0, .7), (modal(330 * rnd(.9, 1.1), .1, "kayu", n=5, hard=1800), .085, .7), (soft(350, 1500, .014, .002), .085, .7), (zheng(74 + pick(v, 0, 2, 4, 7), .3, .3), .1, .12))
@s("hit", 4, 5, 15)
def mine(v): k = rnd(.92, 1.08); return sat(mix(.75, (modal(1020 * k, .6, "baja", modes=(1, 1.49, 6.1, 8.4), tan=.006), 0, .5), (modal(390 * k, .25, "batu", n=11, hard=4500), 0, 1), (click(.002, 800, 8000), 0, .5), (thump(210, 100, .03, .2), 0, .7), (debris(.6, 12, 450, 1900), .05, .4)), 1.5)
@s("ui", 4, 30, 80)
def pickup(v): m = pick(v, 69, 71, 74, 76); return mix(.55, (modal(hz(m), .3, "kayu", modes=(1, 2.02, 7.1), tan=.014), 0, .7), (zheng(m, .5, .5), 0, .5), (zheng(m + 7 if v != 2 else m + 3, .48, .5), .07, .6))
@s("ui", 3, 30, 80)
def coin(v): return mix(.5, *[(modal(rnd(1050, 1400), .3, "perunggu", modes=(1, 1.42, 4.9, 6.2), tan=.008), a, g) for a, g in ((0, .7), (.055, 1), (.12, .5))], (click(.002, 700, 4000), .055, .3))
@s("cast", 2, 420, 330)
def heal(v):   # telan (120 ms), hangat menyebar (420 ms)
    y = mix(1.7, (bubble(.011, .5), .1, .5), (thump(160, 98, .03, .16), .1, .5), (qi(1.5, (50, 57, 62, 66), bell_env(1.5, .33, 1.3, 1.4), .3), .09, 1), *[(bowl(m, 1.1, .02), .36 + i * .1, .22) for i, m in enumerate(pick(v, (69, 74, 78), (66, 69, 74)))])
    return room(y, "balai", .25)
@s("hum", 1, 500, 300)
def meditate_start(v): return room(mix(2.2, (bowl(50, 2.1, .3, beat=.8), .1, 1), (breath_(1.1, .5), 0, .3), (bowl(57, 1.8, .3, beat=.9), .25, .5)), "balai", .3, True)
@s("hum", 1, None)
def meditate_end(v): return room(mix(1.3, (breath_(1.0, .25), 0, .6), (bowl(57, 1.2, .02), 0, .6), (bowl(50, 1.2, .02), 0, .5)), "balai", .25, True)
@s("ui", 3, 3, 10)
def click_(v): return mix(.09, (modal(720 * rnd(.97, 1.03), .07, "kayu", modes=(1, 2.7, 5.2), hard=6000), 0, 1), (click(.0012, 700, 4000), 0, .3), (thump(260, 180, .01, .05), 0, .4))
@s("ui", 2, 3, 15)
def ui_hover(v): return modal(980 * rnd(.98, 1.02), .05, "kayu", modes=(1, 2.7), hard=2500) * .5
@s("ui", 1, 90, 50)
def page(v): return mix(.34, (u(shape(noise(.3), lambda t, f: bump(f, lpts(t, (0, 700), (.09, 1700), (.3, 900)), .7) + .3 * bump(f, 6000, .6), 512)) * bell_env(.3, .09)(T(.3)) * (1 + .6 * L.slow(N(.3), 60)), 0, 1), (soft(180, 600, .02), .14, .35))
@s("ui", 1, 60, 45)
def ui_close(v): return mix(.27, (u(shape(noise(.22), lambda t, f: bump(f, lpts(t, (0, 1500), (.22, 600)), .7) + .2 * bump(f, 6000, .6), 512)) * bell_env(.22, .06)(T(.22)) * (1 + .6 * L.slow(N(.22), 60)), 0, 1), (modal(300, .1, "kayu", n=5, hard=1500), .11, .5))
@s("ui", 1, 60, 90)
def denied(v): return mix(.44, *[(mix(.3, (modal(f, .2, "kayu", n=6, hard=1500), 0, 1), (zheng(m, .28, .4), 0, .7)), a, 1) for a, f, m in ((0, 230, 50), (.12, 190, 45))])
@s("ui", 2, 40, 60)
def talk(v): return room(mix(.9, (zheng(pick(v, 69, 66), .9, .6), 0, .8), (zheng(pick(v, 74, 74), .85, .5), .075, .6)), "rapat", .2)
@s("ui", 1, None)
def quest_new(v): return room(mix(1.7, *[(zheng(m, 1.4, .7), a, g) for m, a, g in ((62, 0, .8), (69, .13, .7), (74, .26, .9))], (page(0), 0, .3)), "balai", .2, True)
@s("big", 1, None)
def quest_done(v): return room(mix(2.4, *[(zheng(m, 1.8, .8), a, g) for m, a, g in ((57, 0, .6), (62, 0, .7), (66, .14, .7), (69, .28, .8), (74, .42, 1), (62, .42, .6))], (bowl(74, 1.8, .004), .42, .45), (drum(80, .14), .42, .5)), "balai", .25, True)
@s("ui", 1, None)
def save(v): return room(mix(1.0, (soft(350, 1500, .05, .03), 0, .3), (modal(260, .15, "kayu", n=6, hard=1500), .12, .8), (bowl(69, .8, .004), .14, .4)), "rapat", .2)
@s("cast", 1, 800, 850)
def craft(v):   # tutup kuali, letupan tiga kali, lalu pil jadi di 800 ms
    y = [(modal(420, .5, "perunggu", modes=(1, 1.6, 2.4, 5.7), tan=.01), a, g) for a, g in ((.0, .4), (.06, .6))]
    y += [(bubbles(1.1, 46, .003, .014, lambda: rnd(.05, .8)), 0, .6), (lapping(1.1) * pts(T(1.1), (0, .2), (.75, 1), (1.1, 0)), 0, .5), (thump(170, 90, .04, .2), .42, .5)]
    y += [(bowl(m, 1.1, .004), .8 + i * .07, .55) for i, m in enumerate((69, 74, 81))] + [(steamy(.6, .12), .8, .15)]
    return room(mix(2.0, *y), "balai", .15, True)
@s("impact", 1, 520, 530)
def forge(v):   # palu di 0, 260, 520 ms, makin yakin
    y = []
    for i, (a, g) in enumerate(((0, .7), (.26, .75), (.52, 1))): y += [(modal(740 + 12 * i, .9, "baja", modes=(1, 1.51, 2.33, 7.3, 9.1), tan=.004), a, g * .7), (thump(210, 90, .04, .3), a, g), (click(.003, 700, 8000), a, g * .5), (grains(.35, 10, lambda: snap(5500, 9500)), a + .01, g * .14)]
    return room(sat(mix(2.1, *y, (bowl(74, 1.4, .01), .62, .4), (sing(1.2, lambda t: dec(t, .15, .4), 1100, .6), .6, .15)), 1.3), "balai", .15, True)
@s("big", 1, None)
def learn(v): return room(mix(2.4, (page(0), 0, .35), (qi(2.0, (50, 57, 62, 69), bell_env(2.0, .6), .35), 0, .8), *[(pan(zheng(m, 1.7, .7), p), .3 + i * .13, .5) for i, (m, p) in enumerate(((69, -.3), (76, .3), (74, -.1), (81, .1)))], (bowl(62, 1.8, .01), .6, .4)), "balai", .3, True)
@s("voice", 5, None, cap=.55)
def bird(v):   # tekukur, kedasih, kepodang, murai, pipit; sebagian besar di bawah 2 kHz supaya tidak menusuk
    N_ = [[(560, 575, .16), (0, 0, .05), (560, 545, .32), (0, 0, .08), (540, 520, .3)], [(760, 740, .2), (0, 0, .12), (610, 600, .34)], [(1250, 1700, .12), (1700, 1350, .14), (0, 0, .03), (1450, 1900, .1), (1900, 1150, .22)],
          [(1500, 1650, .09), (0, 0, .03), (1320, 1300, .13), (0, 0, .03), (1700, 1850, .08), (0, 0, .02), (1100, 1120, .22)], [(6200, 5600, .05), (0, 0, .05)] * 5][v % 5]
    y = np.zeros(N(1.4)); at = .02
    for a, b, d in N_:
        if a:
            t = T(d); f = np.linspace(a, b, len(t)) * (1 + .012 * np.sin(TAU * 26 * t)); ph = TAU * np.cumsum(f) / SR; x = np.sin(ph) + .16 * np.sin(2 * ph) + .06 * np.sin(3 * ph) + .1 * u(shape(noise(d), lambda t, q: bump(q, a, .15), 512)); y[N(at):N(at) + len(x)] += x * np.hanning(len(x)) ** .7
        at += d
    return room(y, "hutan", .2)
CLICK = REG.pop("click_"); REG["click"] = CLICK   # `click` sudah dipakai alat dasar

# ================= loop (melingkar) =================
def lnoise(n): return R.standard_normal(n)
def lshape(n, H, win=2048): return shape(lnoise(n), H, win, True)
def lgrain(sec, count, make, **k): return grains(sec, count, make, wrap=True, st=True, **k)
def ls(n, rate, lo=0.0): return lo + (1 - lo) * (.5 + .5 * L.slow(n, rate, True))
def at(c, n): return lambda t: np.interp(np.asarray(t) % (n / SR), np.arange(0, n, 256) / SR, c[::256])
@s("amb")
def rain_loop(v):   # butir di tanah, di daun, di genangan; derau hanya selimut jauh
    n = loopn(14); sec = n / SR; g = ls(n, .4, .75)
    far = two(lambda: lshape(n, lambda t, f: tilt(f, -4, 800) / (1 + (220 / f) ** 2) * (1 - .45 * bump(f, 3200, .8))) * g)
    leaf = lgrain(sec, 2600, lambda: u(bp(noise(.012), 500, 1900) * dec(T(.012), .0006, .0022)), power=3)
    pool = lgrain(sec, 900, lambda: bubble(lrnd(.0014, .0045), .1), power=3); fine = lgrain(sec, 2200, lambda: snap(5500, 10000), power=3)
    return u(far) * .5 + u(leaf) * .7 + u(pool) * .42 + u(fine) * .22
@s("amb")
def wind_loop(v):
    n = loopn(18); g = ls(n, .22); g2 = ls(n, .35); G, G2 = at(g, n), at(g2, n)
    body = two(lambda: lshape(n, lambda t, f: bump(f, 170 * 2 ** (1.5 * G(t)), .9) * (.3 + .7 * G(t)) + .10 * bump(f, 620 * 2 ** (.8 * G2(t)), .16) * G2(t) ** 2 + .06 * bump(f, 930 * 2 ** (.6 * G(t)), .12) * G(t) ** 3))
    leaves = two(lambda: lshape(n, lambda t, f: (bump(f, 1500, .7) + .5 * bump(f, 6500, .6)) * G2(t) ** 2, 1024) * ls(n, 9, .4))
    return u(body) + u(leaves) * .16
@s("amb")
def snow_loop(v):   # angin salju: teredam, kristal halus
    n = loopn(16); g = ls(n, .25); G = at(g, n)
    return u(two(lambda: lshape(n, lambda t, f: bump(f, 240 * 2 ** (.9 * G(t)), .8) * (.4 + .6 * G(t)) + .05 * bump(f, 780 * 2 ** (.5 * G(t)), .1) * G(t) ** 2))) + u(lgrain(n / SR, 1500, lambda: snap(6000, 10500), power=3)) * .08
@s("amb")
def fire_loop(v):   # Farnell: jilatan + desis + letupan
    n = loopn(12); sec = n / SR; lap = two(lambda: lapping(sec, True)[:n] if len(T(sec)) == n else np.resize(lapping(sec, True), n))
    body = two(lambda: lshape(n, lambda t, f: bump(f, 420, .9) + .2 * bump(f, 1100, .6)) * ls(n, 7, .35)); hiss = two(lambda: lshape(n, lambda t, f: bump(f, 6500, .7), 1024) * ls(n, 1.2) ** 4)
    pops = lgrain(sec, 260, lambda: snap(500, 7000) if R.uniform() < .8 else mix(.05, (snap(600, 1800), 0, 1), (thump(260, 140, .008, .04), 0, .8)), power=5)
    return u(lap) * .6 + u(body) * .5 + u(hiss) * .13 + u(pops) * .75
@s("amb")
def river_loop(v):
    n = loopn(14); sec = n / SR; g = ls(n, .8, .6); body = two(lambda: lshape(n, lambda t, f: bump(f, 430, 1.1) + .25 * bump(f, 1300, .7)) * ls(n, 1.5, .55))
    return u(body) * .55 * g[:, None] + u(bubbles(sec, 4200, .0013, .011, wrap=True, st=True, power=2.5)) * 1.0 + u(bubbles(sec, 160, .008, .022, wrap=True, st=True, xi=.2)) * .35 + u(two(lambda: lshape(n, lambda t, f: bump(f, 6300, .8)) * ls(n, 3, .3))) * .07 + u(bubbles(sec, 2500, .0004, .0013, wrap=True, st=True, power=3)) * .16
@s("amb")
def sea_loop(v):   # tiga ombak tiap 18 dtk: gulung, pecah, buih surut
    n = loopn(18); L_ = n / SR
    def one():
        y = 0
        for k in range(3):
            c = L_ * (k + .5) / 3 + rnd(-.5, .5); d = lambda t: (np.asarray(t) - c + L_ / 2) % L_ - L_ / 2
            y = y + lshape(n, lambda t, f: bump(f, np.where(d(t) < 0, 260, 260 + 650 * np.exp(-((d(t) - .4) / .8) ** 2)), 1.1) * np.exp(-(d(t) / 1.3) ** 2) + .16 * (bump(f, 1500, .6) + bump(f, 6500, .7)) * np.clip(d(t) / .3, 0, 1) * np.exp(-np.maximum(d(t), 0) / 1.5) * (d(t) > 0))
        return y
    st = R.bit_generator.state; a = one(); R.bit_generator.state = st; return u(np.stack([a, .6 * a + .5 * one()], 1)) + u(lshape(n, lambda t, f: bump(f, 200, 1)))[:, None] * .12
@s("amb")
def lava_loop(v):   # lumpur panas: gelembung besar lambat, gemuruh, desis
    n = loopn(14); sec = n / SR
    return u(two(lambda: lshape(n, lambda t, f: bump(f, 75, .9) + .25 * bump(f, 240, .7)) * ls(n, 1.2, .5))) * .6 + u(lgrain(sec, 60, lambda: mix(.4, (bubble(lrnd(.013, .028), .45, .3), 0, 1), (soft(200, 900, .02), .03, .35)), power=1.5)) * .9 + u(two(lambda: lshape(n, lambda t, f: bump(f, 6200, .7) + .5 * bump(f, 1300, .6)) * ls(n, 2) ** 3)) * .1 + u(lgrain(sec, 40, lambda: snap(600, 1900), power=3)) * .2
@s("amb", cap=.25)
def night_loop(v):   # jangkrik 5,2-6,3 kHz pelan, katak bersahutan, angin rendah
    n = loopn(18); sec = n / SR; y = np.zeros((n, 2)); y += u(two(lambda: lshape(n, lambda t, f: bump(f, 260, 1.1)) * ls(n, .4, .4))) * .3
    def put(x, t0, p, g):
        i = int(t0 * SR); q = pan(x, p) * g; np.add.at(y, (np.arange(len(q)) + i) % n, q)
    for f, per, p, g in ((5350, sec / 22, -.7, .050), (5900, sec / 17, .6, .040), (6300, sec / 29, .1, .022)):
        for i in range(round(sec / per)):
            if rnd(0, 1) < .2: continue
            t = T(.17); x = np.sin(TAU * f * (t + .0004 * np.sin(TAU * 60 * t))) * np.clip(np.sin(TAU * 27 * t), 0, 1) ** 1.5 * np.hanning(len(t)) + .15 * u(bp(noise(.17), f * .9, f * 1.1)) * np.hanning(len(t)); put(x, i * per + rnd(0, .02), p, g * rnd(.6, 1))
    def frog(f, d, rate): return voice(d, lambda t: lpts(t, (0, f), (d, f * .92)), lambda t: np.hanning(len(t)) * np.clip(np.sin(TAU * rate * t), .05, 1), [(620, 160, 0), (1350, 200, -8)], 1, .02, .3, .2, -9)
    for t0, p in ((1.1, -.5), (1.62, -.5), (2.1, .55), (6.4, -.5), (6.9, .55), (7.35, .55), (11.2, .2), (12.9, -.5), (13.4, .55), (16.2, .2)): put(frog(pick(int(t0 * 10), 128, 156, 182), .3, 24), t0, p, rnd(.07, .16))
    for t0 in (4.2, 9.6): put(voice(.55, lambda t: lpts(t, (0, 330), (.2, 370), (.55, 310)), lambda t: np.hanning(len(t)), [(380, 160, 0)], 1, .006, 0, .12, -12), t0, .3 if t0 < 5 else -.4, .11)   # burung hantu jauh
    return room(y, "hutan", .25, True, True)
def drone(n, notes, k0=1):
    """Nada tetap dengan bilangan putaran utuh sepanjang loop."""
    t = np.arange(n) / n; y = np.zeros((n, 2))
    for m, g in notes:
        for k in range(1, 7):
            c = round(hz(m) * k * n / SR)
            for q in (-1, 0, 1): y += pan(np.sin(TAU * (c + q * R.integers(2, 6)) * t + rnd(0, 6)), q * .7) * g / k ** 1.7 * .4
    return y
@s("hum")
def meditate_loop(v):   # napas lima detik, dawai kosong D-A
    n = loopn(20); t = np.arange(n) / n; br = (.5 - .5 * np.cos(TAU * 4 * t)); B = at(br, n)
    return room(u(drone(n, ((38, .6), (45, .5), (50, 1), (57, .7), (62, .25)))) * (.55 + .45 * br)[:, None] + u(two(lambda: lshape(n, lambda t, f: bump(f, 500 + 500 * B(t), .5) * (.15 + B(t)) + .2 * bump(f, 6500, .6) * B(t) ** 2))) * .22, "balai", .3, True, True)
@s("hum")
def fly_loop(v):
    n = loopn(10); g = ls(n, .8); G = at(g, n)
    return u(two(lambda: lshape(n, lambda t, f: bump(f, 380 * 2 ** (.7 * G(t)), .9) + .22 * bump(f, 1300 * 2 ** (.4 * G(t)), .35)) * ls(n, 13, .7))) + u(drone(n, ((57, 1), (64, .4)))) * .22 * (.5 + .5 * g)[:, None]
@s("hum")
def lowhp_loop(v):   # jantung: dua detak per 0,9 dtk
    n = loopn(3.6); y = np.zeros(n)
    for i in range(4):
        for d, g, f in ((0, 1, 1), (.26, .65, 1.2)): x = mix(.3, (thump(105 * f, 58 * f, .05, .25, a=.008), 0, 1), (soft(130, 420, .03, .01), 0, .5)); np.add.at(y, (np.arange(len(x)) + int((i * n / SR / 4 + d) * SR)) % n, x * g)
    return y

# ================= jalankan, periksa, gambar =================
def files(k): return [k if i == 0 else f"{k}_{i + 1}" for i in range(REG[k][2])]
def check(names):
    bad = 0; rows = []
    print(f"{'berkas':20s} dtk   kn LUFS  puncak  DC      harsh tonjol sentroid puncak@")
    for k in names:
        fn, cat, var, pk, tol, cap = REG[k]; loop = k.endswith("_loop"); sig = []
        for f in files(k):
            x, sr = read(f"{OUT}/{f}.wav"); m = mono(x); why = []
            lu, tp, dc, (h, pr), ce = lufs(x, loop), tpeak(x), float(np.abs(x.mean(0)).max()), harsh(x), centroid(x); e = env_ms(x); at_ = float(e.argmax()) / SR * 1000
            if sr != SR: why.append("laju")
            if tp >= -1: why.append("puncak")
            if abs(lu - CAT[cat]) > 1.5: why.append("kenyaringan")
            if dc > .001: why.append("DC")
            if h > cap + .03: why.append("2-5k")
            if pr > 14 and h > .2: why.append("tonjol")
            if not loop and small(x) < -5.5: why.append("hilang di laptop")
            if pk is not None and abs(at_ - pk) > tol: why.append(f"waktu(mau {pk})")
            if loop:
                j = np.abs(np.diff(np.concatenate([m[-2000:], m[:2000]]))); a = m[-N(.05):].std(); b = m[:N(.05)].std()
                if j[1999] > np.quantile(np.abs(np.diff(m)), .999): why.append("sambungan")
                rows.append((f, j[1999], float(np.quantile(np.abs(np.diff(m)), .999)), 20 * np.log10((a + 1e-9) / (b + 1e-9))))
            elif max(abs(m[0]), abs(m[-1])) > .001 or np.abs(m[-44:]).max() > .01: why.append("ujung")
            c, l = third(x); e = 20 * np.log10(e[np.linspace(0, len(e) - 1, 53).astype(int)[:-1]] / e.max() + 1e-3); sig.append(np.r_[l - l.mean(), e]); bad += bool(why)
            print(f"{f:20s} {len(x) / SR:5.2f} {x.ndim} {lu:6.1f} {tp:6.1f} {dc:7.5f} {h:5.2f} {pr:5.1f} {ce:6.0f} {at_:6.0f} {'GAGAL ' + ','.join(why) if why else ''}")
        if var > 1:
            dv = min(np.abs(a - b).mean() for i, a in enumerate(sig) for b in sig[:i])
            if dv < (.5 if cat == "ui" else .8): bad += 1; print(f"  GAGAL {k}: variasi terlalu mirip ({dv:.2f} dB)")
    for r in rows: print("loop %s: lompatan sambungan %.4f, kuantil 99,9%% isi %.4f, beda tingkat ujung %.1f dB" % r)
    print("berkas:", sum(REG[k][2] for k in names), "nama:", len(names), "GAGAL:" if bad else "SEMUA LULUS", bad or ""); return bad
def spec(names, out):
    from PIL import Image, ImageDraw
    W, HH = 300, 190; cols = 5; im = Image.new("RGB", (W * cols, (HH + 16) * -(-len(names) // cols))); dr = ImageDraw.Draw(im)
    fq = np.geomspace(40, 18000, HH - 30)
    for i, k in enumerate(names):
        x = mono(read(f"{OUT}/{k}.wav")[0]); x = np.pad(x, (1024, 1024)); f, t, S_ = sg.stft(x, SR, nperseg=2048, noverlap=2048 - max(32, len(x) // W), boundary=None); a = 20 * np.log10(np.abs(S_) + 1e-7); a -= a.max()
        a = np.stack([np.interp(fq, f, c) for c in a.T], 1)[::-1]; a = np.clip((a + 70) / 70, 0, 1); g = np.array(Image.fromarray((a * 255).astype("u1")).resize((W - 4, HH - 30))) / 255
        rgb = (np.stack([np.clip(g * 2.2, 0, 1), np.clip(g * 2 - .7, 0, 1), np.clip(np.sin(g * 3.1) * .7, 0, 1)], -1) * 255).astype("u1"); px, py = (i % cols) * W, (i // cols) * (HH + 16); im.paste(Image.fromarray(rgb), (px, py + 14))
        for hzz in (100, 500, 2000, 5000): yy = py + 14 + (HH - 30) * (1 - np.log(hzz / 40) / np.log(450)); dr.line([(px, yy), (px + W - 4, yy)], fill=(70, 110, 120))
        e = np.abs(x); b = e[:len(e) // (W - 4) * (W - 4)].reshape(W - 4, -1).max(1) / e.max()
        for j, q in enumerate(b): dr.line([(px + j, py + HH + 12), (px + j, py + HH + 12 - 26 * q)], fill=(150, 220, 160))
        dr.text((px + 2, py + 1), f"{k}  {(len(x) - 2048) / SR:.2f}s", fill="white")
    im.save(out)
def main():
    a = sys.argv[1:]; out = next((x[6:] for x in a if x.startswith("--out=")), "spec.png"); want = [x for x in a if not x.startswith("--")]
    if "--spec" in a: return spec(want, out)
    names = [k for k in REG if not want or any(k.startswith(w) for w in want)]
    if "--check" not in a:
        os.makedirs(OUT, exist_ok=True)
        for k in names:
            fn, cat, var, pk, tol, cap = REG[k]
            for i, f in enumerate(files(k)):
                seed(f); x = fn(i)
                if i and cat != "ui" and k != "bird" and (pk or 0) < 150: x = sg.resample_poly(x, 100, (100, 107, 94, 103, 97)[i], axis=0)      # tubuh sedikit lebih kecil atau besar
                write(f"{OUT}/{f}.wav", master(x, CAT[cat], cap, k.endswith("_loop"), {"hit": 2, "thunder": 3, "impact": 3.5, "boss": 4, "big": 5, "hum": 6}.get(cat, 4), pk, tol, f))
    if "--list" in a: print(json.dumps({k: [REG[k][1], REG[k][2]] for k in names}))
    return check(names)
if __name__ == "__main__": sys.exit(1 if main() else 0)
