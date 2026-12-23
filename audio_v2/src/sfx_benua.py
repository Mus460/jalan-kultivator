"""Efek suara babak dua: aura, jurus tinggi, jurus agung, terobosan, sekte, perang, dan suasana benua.
Argumen sama dengan sfx_make.py: python sfx_benua.py [awalan ...] | --check | --spec nama --out=x.png"""
import sys
import sfx_make as S
from sfx_make import *

REG.clear()   # hanya bunyi di berkas ini
CAT.update({"siar": -18, "lirih": -21, "tancap": -20})   # siar = kabar sekte dan perang; lirih = sering terdengar atau batin

# ================= bahan bersama =================
A_ = [(700, 120, 0), (1150, 150, -4), (2500, 350, -20)]; O_ = [(470, 110, 0), (840, 130, -5), (2400, 350, -24)]; U_ = [(340, 100, 0), (720, 120, -9)]
CORONG = [(430, 260, 0), (980, 380, -5), (1700, 500, -16)]
def koor(sec, notes, env, forms=O_, n=3, lebar=.8):
    """Paduan suara: tiap nada dinyanyikan beberapa orang yang sedikit sumbang."""
    y = np.zeros((N(sec), 2))
    for m in notes:
        for _ in range(n):
            f0, vib, ph = hz(m) * rnd(.994, 1.006), rnd(4.3, 5.6), rnd(0, 6)
            y += pan(voice(sec, lambda t: f0 * (1 + .006 * np.sin(TAU * vib * t + ph)), env, forms, rnd(.95, 1.1), .006, .0, .12, -9), rnd(-lebar, lebar))
    return u(y)
def seru(sec, f, forms=A_, size=1.0, rough=.2):
    """Satu orang berseru: nada naik cepat lalu turun."""
    return voice(sec, lambda t: lpts(t, (0, f * .8), (sec * .2, f * 1.15), (sec * .6, f), (sec, f * .7)), bell_env(sec, sec * .22, .8, 1.3), forms, size, .025, rough, .4, -3)
def obrol(sec, f):
    """Celoteh jauh: suku kata tanpa kata, empat sampai enam per detik."""
    t = T(sec); m = max(3, int(sec * 6)); b = np.interp(np.linspace(0, m, len(t)), np.arange(m + 1), R.uniform(0, 1, m + 1)); suku = .15 + .85 * np.abs(np.sin(np.pi * rnd(4, 5.6) * t / 2 + b)) ** 1.5
    return voice(sec, lambda q: f * (1 + .16 * np.interp(q, t, b) - .12 * q / sec), lambda q: np.interp(q, t, suku) * np.sin(np.pi * np.clip(q / sec, 0, 1)) ** .5, R.choice([0, 1]) and A_ or O_, rnd(.88, 1.1), .03, .1, .3, -4, lambda q: np.interp(q, t, b))
def terompet_(sec, *nada):
    """Terompet perunggu panjang: nada = (detik, MIDI); napas mendorong nada sedikit dari bawah."""
    f = lambda t: lpts(t, *[(a, hz(m)) for a, m in nada]) * (1 - .06 * np.exp(-t / .05)) * (1 + .007 * np.sin(TAU * 5.2 * t) * np.clip(t - .5, 0, 1))
    e = lambda t: pts(t, (0, 0), (.09, .85), (sec * .6, 1), (sec * .85, .7), (sec, 0))
    return sat(voice(sec, f, e, CORONG, 1, .004, .05, .06, -6), 1.5)
def lonceng(m, sec, k=1.0):
    """Lonceng kuil dipukul balok kayu: badan dalam, ragam atas cepat hilang."""
    return mix(sec, (bowl(m, sec, .004, beat=.7), 0, 1), (bowl(m + 12, sec * .6, .004, beat=1.6), 0, .35), (gong_(hz(m), sec * .7, .006, .3), 0, .35 * k), (thump(210, 95, .05, .3), 0, .5 * k), (modal(260, .15, "kayu", n=6, hard=1500), 0, .25))
def taruh(y, x, t0, p, g):
    q = (pan(x, p) if x.ndim == 1 else x) * g; np.add.at(y, (np.arange(len(q)) + int(t0 * SR)) % len(y), q)
def langkah(k=1.0): return mix(.16, (thump(150 * k, 82 * k, .024, .13), 0, 1), (soft(200 * k, 850, .02), 0, .8), (grains(.1, 4, lambda: snap(900, 1900)), .004, .25))
def bilah(k=1.0): f = 640 * k * rnd(.88, 1.14); return mix(.6, (modal(f, .55, "baja", modes=(1, 1.53, 2.37, 7.9, 9.6), tan=.005), 0, 1), (click(.002, 900, 8000), 0, .4))

# ================= aura dan terobosan =================
def aura_(k):
    """Makin tinggi undaknya makin rendah, makin lebar, makin tenang: 1-3 napas Qi, 4-6 cincin berdenting, 7-9 langit ikut bernyanyi."""
    sec = 1.5 + .22 * k; pk = .4 + .05 * k; nada = [(62, 69), (57, 62, 69), (57, 62, 66, 69), (50, 57, 62, 69), (50, 57, 64, 69), (50, 57, 62, 66, 74), (45, 52, 57, 64, 69), (38, 50, 57, 62, 69), (38, 45, 50, 57, 62, 66, 69)][k - 1]
    y = [(two(lambda: qi(sec, nada, bell_env(sec, pk, 1.5, 1.3), .3 - .02 * k)), 0, .8), (whoosh(sec * .7, pk, 900 - 55 * k, w=.8, rise=1.8), 0, .4 - .03 * k), (thump(130, 74 - 3 * k, .08 + .02 * k, .8, a=.03), pk * .8, .2 + .03 * k)]
    if k >= 4: y += [(pan(bowl(m, 1.4 + .1 * k, .01), p), pk + i * .11, .2) for i, (m, p) in enumerate(((69, -.5), (74, .5), (78, -.2), (81, .2), (86, 0), (90, .4))[:k - 3])]
    if k >= 7: y.append((koor(sec, (50, 57, 62)[:k - 6], bell_env(sec, pk * 1.4, 1.4, 1.3)), 0, .4))
    return room(mix(sec + .5, *y), "balai", .2 + .02 * k, True)
for _k in range(1, 10):
    def _f(v, k=_k): return aura_(k)
    _f.__name__ = f"aura_{_k}"; s("lirih", 1, None)(_f)

def terobosan_(akar, atas, koornya, forms, guntur=0.0, n=3):
    """Puncak di 0, 140, 280 ms mengikuti tiga cincin emas, lalu ruang yang membuka. Stinger masuk di 1,2 dtk, jadi ekornya menipis."""
    y = [(two(lambda: gong_(hz(akar), 5.0)), 0, .7), (rumble(2.4, (0, 1), (2.4, 0)), 0, .45)]
    for i, g in enumerate((1, .85, 1)): y += [(drum(50 + 7 * i, .28, 1.4), .14 * i, g), (zheng(akar + 24 + (0, 7, 12)[i], 2.6, 1), .14 * i, .5)]
    y += [(pan(zheng(m, 2.4, .8), (-1) ** i * .6), .42 + i * .055, .3) for i, m in enumerate(atas)] + [(pan(bowl(m, 3.0, .005), (-1) ** i * .7), .95 + i * .16, .22) for i, m in enumerate(atas[-3:])]
    y.append((koor(4.4, koornya, lambda t: pts(t, (0, 0), (.45, 1), (1.4, .7), (4.4, 0)), forms, n), .1, .75))
    if guntur: y.append((L.thunder(3.4, 260, 900, bright=.7) * np.exp(-T(3.4) / 1.1)[:, None], .02, guntur))
    return room(sat(mix(5.4, *y), 1.15), "balai", .32, True)
@s("big", 1, 280, 320)
def terobosan_abadi(v): return terobosan_(38, (62, 66, 69, 74, 78, 81, 86), (50, 57, 62), U_)
@s("big", 1, 280, 320)
def terobosan_suci(v): return terobosan_(38, (62, 69, 74, 76, 78, 81, 86, 88), (50, 57, 62, 66), O_)
@s("big", 1, 280, 320)
def terobosan_dao(v): return terobosan_(33, (57, 64, 69, 71, 76, 81, 83, 88), (45, 52, 57, 64), O_, .3)
@s("big", 1, 280, 320)
def terobosan_dewa(v): return terobosan_(26, (62, 66, 69, 74, 78, 81, 86, 90, 93), (38, 50, 57, 62, 66, 69), A_, .5)

# ================= jurus agung (waktu puncak dari kemajuan/kekuatan.md) =================
@s("boss", 1, 600, 25)
def agung_aura(v):   # tarikan 0-450, senyap 450-600, hantaman, dengung turun
    e = lambda t: pts(t, (0, .05), (.43, 1), (.45, 0)); d = T(1.3)
    dengung = u(two(lambda: glot(lpts(d, (0, 74), (1.3, 38)), .02, .3)[0])); dengung = lp(dengung, 420) * np.exp(-d / .5)[:, None]
    return room(sat(mix(2.2, (u(shape(noise(.45), lambda t, f: bump(f, lpts(t, (0, 1400), (.45, 260)), .6))) * e(T(.45)), 0, .45), (thump(170, 44, .24, 1.4), .6, 1.2), (soft(200, 900, .05, .003), .6, .9), (u(dengung), .61, .55), (debris(.9, 22), .66, .3)), 2.0), "hutan", .12, True)
@s("cast", 1, 680, 60)
def agung_pedang(v):   # ratusan bilah berdenting naik sampai 700 ms, lalu putus: hujannya mulai di 900
    e = pts(T(.72), (0, .08), (.68, 1), (.72, 0))
    y = grains(.72, 130, lambda: modal(lrnd(620, 1700), rnd(.08, .25), "baja", modes=(1, 1.53, 7.9), tan=.007), lambda: R.uniform() ** .6, .1, 2.0, st=True) * e[:, None]
    return room(mix(1.2, (u(y), 0, 1), (two(lambda: sing(.72, lambda t: (t / .72) ** 2, 1180, .6)) * e[:, None], 0, .4), (qi(.72, (57, 64, 69), lambda t: np.interp(t, T(.72), e), .4), 0, .45), (whoosh(.72, .68, 1300, w=.6, rise=2.5), 0, .4)), "rapat", .2, True)
@s("tancap", 4, 4, 12)
def pedang_jatuh(v):   # besi menancap di tanah: tipis dan pendek supaya bisa rapat
    k = rnd(.9, 1.12); return sat(mix(.22, (modal(780 * k, .16, "baja", modes=(1, 1.53, 2.2, 7.6), tan=.02), 0, .6), (thump(230 * k, 120, .02, .12), 0, .9), (soft(400, 1500, .012, .001), 0, .9), (grains(.12, 4, lambda: snap(700, 1800)), .01, .25)), 1.4)
@s("boss", 1, 5, 20)
def pedang_agung(v): return room(sat(mix(2.3, (thump(190, 42, .2, 1.3), 0, 1), (click(.008, 300, 4000), 0, 1.4), (two(lambda: gong_(110, 2.2, .004)), 0, .7), (modal(410, 1.4, "baja", modes=(1, 1.53, 2.37, 7.9), tan=.003), 0, .35), (debris(1.5, 60, 220, 1600), .04, .7)), 2.0), "lembah", .16, True)
@s("boss", 1, 1200, 80)
def agung_dharma(v):   # paduan suara rendah membesar, raksasanya berdiri di 1200
    e = lambda t: pts(t, (0, 0), (.8, .6), (1.18, 1), (1.7, .6), (3.0, 0))
    return room(sat(mix(3.4, (koor(3.0, (38, 45, 50, 57), e, O_, 3), 0, 1), (rumble(2.6, (0, 0), (1.15, .8), (2.6, 0)), 0, .4), (drum(48, .34, 1.8), 1.18, 1), (two(lambda: gong_(73.4, 2.2)), 1.18, .6)), 1.4), "lembah", .28, True)
@s("boss", 1, 5, 20)
def dharma_telapak(v): return room(sat(mix(1.5, (thump(165, 40, .2, 1.1), 0, 1.2), (u(bp(noise(.6), 120, 1200) * dec(T(.6), .002, .06)), 0, 1.4), (click(.009, 250, 3000), 0, 1), (modal(170, .4, "batu", n=14, hard=1800), 0, .5), (qi(.9, (38, 50, 57), lambda t: dec(t, .01, .25), .2), 0, .4)), 2.2), "lembah", .14)
@s("boss", 1, 1100, 50)
def agung_domain(v):   # napas masuk, senyap, lonceng besar mekar
    e = lambda t: pts(t, (0, 0), (.85, 1), (.9, 0)); napas = two(lambda: u(shape(noise(.9), lambda t, f: bump(f, lpts(t, (0, 300), (.9, 1000)), .6) + .15 * bump(f, 6200, .5)))) * e(T(.9))[:, None]
    return room(mix(3.8, (napas, 0, .35), (lonceng(38, 2.6), 1.1, 1), (koor(2.4, (50, 57, 62, 69), bell_env(2.4, .5, 1.2, 1.2), U_, 2), 1.12, .5), *[(pan(bowl(m, 1.8, .02), p), 1.2 + i * .13, .2) for i, (m, p) in enumerate(((69, -.6), (74, .6), (78, -.3), (81, .3)))]), "balai", .3, True)
@s("lirih", 1, 560, 60)
def domain_tutup(v):   # lonceng terbalik: menggembung lalu padam
    x = mix(.62, (bowl(69, .62, .002), 0, 1), (bowl(76, .62, .002), 0, .5))[::-1]; return room(mix(.95, (x, 0, 1), (soft(250, 900, .03), .6, .3)), "balai", .2, True)

# ================= jurus wujud 4 dan 5 =================
@s("impact", 1, 80, 30)
def burung_api(v):
    t = T(.62); pekik = lambda q: lambda t: lpts(t, (0, 620 * q), (.07, 1240 * q), (.25, 1080 * q), (.5, 620 * q)) * (1 + .03 * np.sin(TAU * 17 * t))
    api = u(shape(noise(1.0), lambda t, f: bump(f, lpts(t, (0, 300), (.09, 800), (1, 220)), 1.0) + .5 * bump(f, 130, .8))) * pts(T(1.0), (0, 0), (.08, 1), (.5, .55), (1.0, 0))
    return room(sat(mix(1.1, (voice(.5, pekik(1), bell_env(.5, .08, .8, 1.2), [(1050, 420, 0), (1750, 400, -8)], 1, .02, .35, .4, -9), 0, .75), (voice(.5, pekik(.5), bell_env(.5, .08, .8, 1.2), [(700, 300, 0), (1400, 400, -6)], 1, .03, .4, .5, -8), 0, .6), (api, 0, 1.1), (grains(.9, 26, lambda: snap(700, 7000)), .03, .25), (thump(170, 60, .1, .5), .06, .6)), 1.8), "hutan", .2)
@s("cast", 1, 770, 60)
def matahari_jatuh(v):   # siulan turun yang makin dekat; ledakannya fire_hit di 800
    e = lambda t: pts(t, (0, .08), (.5, .4), (.78, 1), (.82, 0)); f = lambda t: lpts(t, (0, 1500), (.8, 330)); t = T(.82)
    return sat(mix(.84, (np.sin(TAU * np.cumsum(f(t) * (1 + .012 * L.slow(len(t), 30))) / SR) * e(t), 0, .35), (u(shape(noise(.82), lambda t, q: bump(q, f(t), .35) + .8 * bump(q, f(t) * .4, .8))) * e(t), 0, 1), (lapping(.82) * e(t), 0, .6)), 1.6)
@s("boss", 1, 150, 40)
def naga_es(v): return room(mix(1.5, (dragon(.95, 130, 215, 82, .15, .9, 1.3, 1.7), 0, 1), (grains(.9, 34, lambda: shard(700, 1500), lambda: .08 + R.uniform() ** 1.5 * .85), 0, .6), (modal(430, .35, "es", n=7, hard=2600, tan=.03), .12, .7), (steamy(.8, .2, 6000), .1, .1)), "lembah", .25)
@s("cast", 1, None)
def musim_dingin(v):
    e = pts(T(4.2), (0, 0), (.5, .8), (1.4, 1), (3.4, .7), (4.2, 0)); g = L.slow(N(4.2), 1.1)
    angin = two(lambda: u(shape(noise(4.2), lambda t, f: bump(f, 300 * 2 ** (.8 * np.interp(t, T(4.2), g)), .8) + .10 * bump(f, 820 * 2 ** (.4 * np.interp(t, T(4.2), g)), .12) + .05 * bump(f, 6500, .5)))) * e[:, None]
    return room(mix(4.4, (angin, 0, 1), (grains(4.0, 46, lambda: shard(800, 1500), st=True), .3, .22), (qi(4.0, (45, 52, 57), lambda t: pts(t, (0, 0), (1.2, 1), (4, 0)), .1), 0, .3), *[(pan(bowl(m, 2.2, .01), p), a, .14) for m, a, p in ((81, .5, -.5), (76, 1.4, .5), (83, 2.2, 0))]), "lembah", .25, True)
@s("cast", 1, 440, 40)
def titah_petir(v):   # geram langit, putus tepat sebelum sambaran
    e = lambda t: pts(t, (0, .1), (.43, 1), (.46, 0)); return room(sat(mix(.6, (dragon(.46, 50, 96, 92, .43, 1.4, .5, 2.4), 0, 1), (u(bp(noise(.46), 40, 260)) * e(T(.46)), 0, .8), (arc(.46, 200, 700, 8000) * e(T(.46)) ** 2, 0, .55)), 1.9), "rapat", .15)
@s("impact", 1, 222, 14)
def sayat_hampa(v):   # desis tipis 0-180, senyap, lalu robekan
    robek = mix(.7, (whoosh(.5, .012, 1500, w=.9, fall=1.2, p=1.2), 0, 1), (click(.006, 400, 6000), 0, .9), (thump(200, 62, .08, .4), 0, .8), (sing(.6, lambda t: np.exp(-t / .16), 900, .5), .004, .25))
    return room(sat(mix(1.1, (u(shape(noise(.18), lambda t, f: bump(f, 6200, .4) + .3 * bump(f, 1500, .3), 512)) * pts(T(.18), (0, 0), (.16, 1), (.18, 0)), 0, .10), (robek, .215, 1)), 1.8), "hutan", .14)
@s("thunder", 1, 6, 25)
def gunung_jatuh(v):
    y = mix(2.8, (thump(150, 34, .32, 1.9), 0, 1.3), (thump(260, 80, .08, .6), 0, .8), (click(.012, 200, 3000), 0, 1.6), (modal(140, .8, "batu", n=18, hard=1800), 0, 1), (u(bp(noise(2.2), 45, 700) * dec(T(2.2), .005, .35)), 0, .8), (debris(2.4, 120, 180, 1400), .05, .9))
    return room(sat(y, 2.5), "lembah", .2)

# ================= membangun, uang =================
@s("lirih", 3, None)
def palu(v):   # tukang: empat sampai lima ketukan pada balok, iramanya tidak persis
    y = []; a = 0.0
    for i in range(pick(v, 4, 5, 4)): y += [(mix(.35, (modal(rnd(235, 300), .28, "kayu", n=10, hard=2600), 0, 1), (click(.002, 600, 4000), 0, .4), (thump(180, 100, .025, .15), 0, .6), (modal(1150, .12, "baja", modes=(1, 1.5), tan=.02), 0, .12)), a, rnd(.65, 1))]; a += rnd(.23, .31)
    return room(mix(a + .5, *y), "rapat", .3)
@s("siar", 1, None)
def bangun_selesai(v):   # pasak terakhir, lalu petikan naik dan lonceng kecil
    return room(mix(2.6, (palu(1)[:N(.5)], 0, .5), (drum(78, .16), .52, .6), *[(pan(zheng(m, 1.8, .8), p), .52 + i * .1, .6) for i, (m, p) in enumerate(((50, 0), (57, -.3), (62, .3), (66, -.2), (69, .2), (74, 0)))], (bowl(74, 1.8, .004), 1.02, .4)), "balai", .22, True)
def biji(k=1.0): return mix(.08, (modal(720 * k * rnd(.94, 1.06), .05, "kayu", n=5, hard=3500), 0, 1), (click(.0012, 900, 5000), 0, .3))
@s("ui", 3, None)
def tawar(v):   # biji sempoa digeser, lalu satu ketukan memutuskan harga
    y = [(biji(rnd(.95, 1.1)), i * .045 + rnd(0, .012), rnd(.4, .8)) for i in range(pick(v, 5, 4, 6))]; return room(mix(.7, *y, (modal(330, .16, "kayu", n=7, hard=1800), .38, 1), (coin(0), .42, .22)), "rapat", .15)
@s("lirih", 1, None)
def koin_banyak(v):   # kantong dituang: rapat lalu jarang
    return room(sat(mix(1.5, (grains(1.2, 34, lambda: modal(rnd(950, 1500), rnd(.12, .3), "perunggu", modes=(1, 1.42, 4.9, 6.2), tan=.01), lambda: R.uniform() ** 1.7, .25, 1.5, st=True), 0, 1), (soft(250, 900, .05, .01), 0, .3), (thump(170, 95, .04, .2), .02, .3)), 1.2), "rapat", .2, True)

# ================= perang =================
@s("siar", 1, None)
def gong_perang(v):   # tiga pukulan yang merapat: bahaya datang
    y = [(two(lambda: gong_(98, 2.6, .005, .8)), a, g) for a, g in ((0, .8), (.62, .9), (1.12, 1))] + [(drum(62, .2), a, .7) for a in (0, .62, 1.12)]; return room(sat(mix(4.0, *y), 1.4), "lembah", .22, True)
@s("siar", 2, None)
def terompet(v):   # dua terompet panjang, kwint kosong
    a = pick(v, ((0, 50), (.55, 50), (.62, 57), (2.1, 57)), ((0, 50), (1.0, 50), (1.08, 55), (2.1, 55))); b = [(t, m - 12) for t, m in a]
    return room(mix(2.9, (pan(terompet_(2.1, *a), -.3), 0, 1), (pan(terompet_(2.0, *b), .35), .06, .6)), "lembah", .32, True)
@s("lirih", 2, None)
def pasukan(v):   # empat langkah barisan, setengah detik sekali; belasan kaki tidak pernah persis bersama
    y = [(pan(langkah(rnd(.85, 1.15)), rnd(-.8, .8)), .03 + i * .5 + abs(R.normal(0, .02)), rnd(.4, 1)) for i in range(4) for _ in range(15)] + [(pan(bilah(1.5)[:N(.12)] * np.exp(-T(.12) / .03), rnd(-.7, .7)), .05 + i * .5 + rnd(0, .08), .10) for i in range(4) for _ in range(4)]
    return room(sat(mix(2.2, *y), 1.4), "hutan", .12, True)
@s("siar", 2, None)
def sorak(v):   # puluhan orang berseru bersama lalu menyebar
    y = [(pan(seru(rnd(.7, 1.5), rnd(125, 290), pick(i, A_, O_), rnd(.88, 1.1), rnd(.1, .4)), rnd(-.9, .9)), .03 + (R.uniform() ** 1.6) * .55, rnd(.3, 1)) for i in range(34)]
    y += [(pan(seru(rnd(.4, .7), rnd(150, 300), A_, rnd(.9, 1.05)), rnd(-.9, .9)), rnd(.9, 1.6), rnd(.3, .6)) for _ in range(12)]
    return room(sat(mix(2.6, *y, (drum(64, .2), 0, .1)), 1.3), "hutan", .3, True)
@s("siar", 1, None)
def perang_kalah(v): return room(mix(4.0, *[(drum(52, .35, 1.6), a, g) for a, g in ((0, 1), (.9, .8), (1.9, .6))], (pan(terompet_(2.4, (0, 50), (.9, 50), (1.1, 46), (2.4, 45)), -.2), .15, .5), *[(pan(zheng(m, 2, .6, bend=-.5), p), a, .35) for m, a, p in ((57, .9, .3), (53, 1.4, -.3), (50, 1.9, 0))]), "lembah", .32, True)

# ================= kehidupan sekte =================
@s("siar", 1, 5, 60)
def papan_leluhur(v): return room(mix(6.2, (two(lambda: lonceng(50, 6.0, .4)), 0, 1)), "balai", .4, True)   # satu lonceng; heningnya dibuat sfx.gd
@s("lirih", 1, None)
def lonceng_subuh(v): return room(mix(7.0, (two(lambda: lonceng(45, 4.2)), 0, .9), (two(lambda: lonceng(45, 4.2)), 2.6, .7)), "lembah", .45, True)
@s("lirih", 1, None)
def murid_baru(v):   # langkah mendekat, salam kepalan tangan, dua petikan ramah
    return room(mix(1.9, (langkah(), 0, .35), (langkah(1.1), .24, .4), (soft(300, 1200, .025, .002), .5, .5), *[(pan(zheng(m, 1.2, .6), p), .56 + a, .7) for m, a, p in ((62, 0, -.2), (69, .14, .2), (71, .28, 0))]), "balai", .16, True)
@s("lirih", 1, None)
def ketuk_gerbang(v): k = lambda: mix(.4, (modal(165, .3, "kayu", n=10, hard=1700), 0, 1), (thump(130, 85, .04, .2), 0, .7), (modal(620, .15, "perunggu", modes=(1, 1.6, 2.4), tan=.02), .01, .15)); return room(mix(1.4, (k(), 0, .8), (k(), .28, .9), (k(), .52, 1)), "hutan", .2)
@s("siar", 1, None)
def kelahiran(v):   # ninabobo di kotak musik bambu, lalu seluruh rumah menarik napas lega
    lagu = ((74, 0), (78, .32), (81, .64), (78, .96), (76, 1.28), (74, 1.76)); return room(mix(4.2, *[(pan(bowl(m, 1.5, .004), (-1) ** i * .35), a, .55) for i, (m, a) in enumerate(lagu)], *[(zheng(m, 2, .5), a, .4) for m, a in ((50, 0), (57, .64), (62, 1.28), (50, 1.76))], (koor(2.6, (62, 66, 69), bell_env(2.6, 1.0), U_, 2), 1.3, .35)), "balai", .28, True)
def kain(g=1): return u(shape(noise(.3), lambda t, f: bump(f, lpts(t, (0, 700), (.1, 1500), (.3, 700)), .7) + .15 * bump(f, 6000, .5), 512)) * bell_env(.3, .1)(T(.3)) * (1 + .5 * L.slow(N(.3), 40)) * g
@s("ui", 1, None)
def pakai_topeng(v): return room(mix(.6, (kain(), 0, .8), (modal(410, .1, "kayu", n=6, hard=1800), .2, .9), (zheng(62, .4, .3), .22, .3)), "rapat", .2)
@s("siar", 1, None)
def buka_topeng(v):   # kain ditarik, satu ruangan terkesiap, lalu genderang mengumumkan siapa kamu
    kesiap = [(pan(breath_(.34, .2), rnd(-.8, .8)), .34 + rnd(0, .08), .16) for _ in range(9)]
    return room(sat(mix(3.0, (kain(), 0, .5), (modal(410, .12, "kayu", n=6, hard=1800), .24, .5), *kesiap, (drum(58, .3, 1.4), .84, 1), (two(lambda: gong_(110, 2.0)), .84, .5), *[(pan(zheng(m, 2.0, .9), p), .86 + i * .05, .5) for i, (m, p) in enumerate(((50, 0), (57, -.4), (62, .4), (69, -.2), (74, .2)))]), 1.2), "balai", .24, True)
@s("siar", 1, None)
def mukjizat(v): return room(mix(5.0, (koor(4.2, (50, 57, 62, 66), bell_env(4.2, 1.3, 1.5, 1.3), O_, 2), 0, .9), (two(lambda: qi(4.0, (62, 69, 74), bell_env(4.0, 1.2), .3)), 0, .4), *[(pan(bowl(m, 2.4, .02), (-1) ** i * .6), 1.0 + i * .17, .3) for i, m in enumerate((69, 74, 76, 78, 81))], (lonceng(38, 3.4, .4), 1.1, .5)), "balai", .35, True)
@s("lirih", 1, None)
def doa(v):   # bisik banyak orang dari jauh dan ikan kayu yang diketuk pelan
    y = [(pan(lp(obrol(rnd(1.4, 2.2), rnd(95, 200)), 1100), rnd(-.8, .8)), rnd(0, .7), rnd(.3, .7)) for _ in range(12)] + [(modal(330, .16, "kayu", n=5, hard=1300), .2 + i * .55, .45) for i in range(4)]
    return room(mix(3.2, *y, (bowl(62, 2.2, .03), .9, .35)), "balai", .45, True)
@s("ui", 1, None)
def panel_sekte(v): return room(mix(.8, (page(0), 0, .8), (page(0), .09, .4), (modal(230, .14, "kayu", n=7, hard=1500), .2, .7), (zheng(57, .6, .4), .21, .35)), "rapat", .2)   # gulungan kitab dibuka dan ditahan pemberat

# ================= suasana =================
@s("amb")
def kota_loop(v):   # keramaian beberapa jalan jauhnya
    n = loopn(18); sec = n / SR; y = u(two(lambda: lshape(n, lambda t, f: bump(f, 420, .8) + .25 * bump(f, 950, .5)) * ls(n, 1.3, .55))) * .35; z = np.zeros((n, 2))
    for _ in range(85): taruh(z, lp(obrol(rnd(.8, 2.0), lrnd(95, 250)), 2200), rnd(0, sec), rnd(-.9, .9), rnd(.15, .6))
    for _ in range(46): taruh(z, langkah(rnd(.9, 1.3)), rnd(0, sec), rnd(-.9, .9), rnd(.05, .2))
    for _ in range(9): taruh(z, modal(rnd(200, 420), .2, "kayu", n=7, hard=1500), rnd(0, sec), rnd(-.9, .9), rnd(.1, .25))
    return y + room(z, "hutan", .35, True, True) * .5
@s("amb")
def pasar_loop(v):   # lebih rapat: penjaja berseru, sempoa, koin, pisau di talenan
    n = loopn(17); sec = n / SR; z = np.zeros((n, 2))
    for _ in range(120): taruh(z, lp(obrol(rnd(.6, 1.6), lrnd(100, 270)), 3000), rnd(0, sec), rnd(-.9, .9), rnd(.15, .6))
    for _ in range(9): taruh(z, lp(seru(rnd(.5, .9), rnd(150, 260), O_), 2400), rnd(0, sec), rnd(-.9, .9), rnd(.18, .34))
    for _ in range(7):
        a, p = rnd(0, sec), rnd(-.9, .9)
        for i in range(R.integers(3, 7)): taruh(z, biji(), a + i * .06 + rnd(0, .02), p, rnd(.08, .2))
    for _ in range(5): taruh(z, coin(0), rnd(0, sec), rnd(-.8, .8), rnd(.06, .14))
    for _ in range(3):
        a, p = rnd(0, sec), rnd(-.8, .8)
        for i in range(5): taruh(z, modal(280, .12, "kayu", n=6, hard=1700), a + i * .19 + rnd(0, .03), p, .2)
    return u(two(lambda: lshape(n, lambda t, f: bump(f, 500, .8)) * ls(n, 1.6, .6))) * .25 + room(z, "rapat", .25, True, True) * .55
@s("amb")
def sekte_loop(v):   # halaman latihan dari jauh: tongkat kayu, sapu, lonceng angin, daun
    n = loopn(20); sec = n / SR; z = np.zeros((n, 2)); g = ls(n, .3); y = u(two(lambda: lshape(n, lambda t, f: bump(f, 330, 1.0) + .25 * bump(f, 1300, .6)) * ls(n, .5, .4))) * .5
    for _ in range(26): taruh(z, modal(rnd(300, 470), .16, "kayu", n=7, hard=1700), rnd(0, sec), rnd(-.7, .7), rnd(.08, .3))
    for a in (3.1, 11.7):   # satu regu berseru sambil memukul
        for _ in range(9): taruh(z, lp(seru(rnd(.3, .42), rnd(130, 230)), 1200), a + rnd(0, .05), rnd(-.5, .5), rnd(.1, .2))
        taruh(z, thump(140, 80, .04, .2), a + .05, 0, .3)
    for i in range(7): taruh(z, u(shape(noise(.55), lambda t, f: bump(f, 1300, .6) + .25 * bump(f, 6200, .5))) * bell_env(.55, .25)(T(.55)), 6.0 + i * .85 + rnd(0, .1), .5 - .04 * i, .16)
    for _ in range(16): taruh(z, bowl(R.choice((74, 76, 78, 81, 83)), 1.6, .003), rnd(0, sec), rnd(-.8, .8), rnd(.04, .12))
    for _ in range(14): taruh(z, lp(obrol(rnd(.7, 1.4), lrnd(110, 240)), 1100), rnd(0, sec), rnd(-.9, .9), rnd(.08, .22))
    return y * g[:, None] * .7 + room(z, "hutan", .5, True, True) * .9
@s("amb")
def perang_loop(v):   # pertempuran di sekeliling: seruan, bilah, derap, genderang
    n = loopn(16); sec = n / SR; z = np.zeros((n, 2)); y = u(two(lambda: lshape(n, lambda t, f: bump(f, 240, 1.0) + .3 * bump(f, 700, .7)) * ls(n, 2.2, .5))) * .5
    for _ in range(80): taruh(z, lp(seru(rnd(.35, 1.0), rnd(110, 270), R.choice((0, 1)) and A_ or O_, 1, rnd(.2, .5)), 2600), rnd(0, sec), rnd(-.95, .95), rnd(.1, .4))
    for _ in range(60): taruh(z, lp(bilah(), 3200), rnd(0, sec), rnd(-.95, .95), rnd(.12, .4))
    for _ in range(170): taruh(z, langkah(rnd(.8, 1.2)), rnd(0, sec), rnd(-.95, .95), rnd(.05, .22))
    k = sec / 32
    for i in range(32):
        if i % 8 in (0, 3, 4, 6): taruh(z, drum(60, .2, .9), i * k, -.1, .5 if i % 8 == 0 else .3)
    return y + room(z, "hutan", .4, True, True)
@s("amb")
def surga_loop(v):   # sangat bersih, sangat luas, tidak ada siapa-siapa
    n = loopn(22); sec = n / SR; z = np.zeros((n, 2)); y = u(drone(n, ((50, .5), (57, .8), (62, .6), (69, .35), (76, .15)))) * ls(n, .25, .5)[:, None]
    for i in range(11): taruh(z, bowl(R.choice((74, 76, 81, 83, 88)), 3.0, .03), i * sec / 11 + rnd(0, 1.2), rnd(-.9, .9), rnd(.06, .16))
    for a in (2.0, 13.0): taruh(z, koor(5.0, (57, 64, 69), bell_env(5.0, 2.2, 1.5, 1.5), U_, 2), a, 0, .3)
    return room(y * .8 + u(two(lambda: lshape(n, lambda t, f: bump(f, 700, .8) + .12 * bump(f, 6500, .5)) * ls(n, .4, .3))) * .3 + z, "balai", .35, True, True)

if __name__ == "__main__": sys.exit(1 if S.main() else 0)
