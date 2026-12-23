"""Lagu peta dan adegan (bab 2-8). python music_peta.py [nama...]; tanpa nama = semua. Alatnya milik music_engine.py dan music_songs.py.
Benang merah: "Embun" (3 6 5 2' 1' | 6) = pemain dan rumah. "Melati" (3 . . 2' 1' | 6) = Embun yang kehilangan dua nada tengahnya = cinta.
Nada 8 = C alami, nadi yang dipotong Arga: 1' yang jatuh setengah nada. Hanya terdengar di gurun, sekali di kabut, dan pada Arga."""
import sys
from music_songs import *
import music_engine as E

E.DEG["8"] = 10
CH.update({"Am": (45, (57, 60, 64, 67))})
_tune = E.tune; SWG = .5     # letak paruh ketuk: .5 lurus, .62 berayun
def w(b): f = b % 1; return b - f + (f * 2 * SWG if f < .5 else SWG + (f - .5) * 2 * (1 - SWG))
def tune(txt, tr=0): return [(w(b), w(b + d) - w(b), m) for b, d, m in _tune(txt, tr)]
E.tune = tune                # Song.play dan Song.sing mencari nama ini
def ayun(r): global SWG; SWG = r
J = " | ".join
def G(f, g, *a): return lambda v: f(g * v, *a)

def bell(m, v=.6, sec=5.):   # lonceng es: ragam batang, mula lembut
    n = int(sec * SR); t = T(n); f = float(hz(m))
    x = sum(a * np.sin(TAU * f * r * t + r) * np.exp(-t / (sec * d)) for r, a, d in ((1, 1, .26), (1.004, .5, .24), (2.76, .26 * v, .1), (5.4, .1 * v, .035)) if f * r < 9000)
    return fade(x * np.minimum(1, t / .003), .001, .6) * v * .1
def bells(s, k, txt, at, v=.6, tr=0, pan=0., octv=0.):
    for b, d, m in tune(txt, tr):
        s.log(k, at + b, d, m); s.put(k, bell(m, v * rng_u(.88, 1.06)), at + b, 1, pan)
        if octv: s.put(k, bell(m - 12, v * octv), at + b + .02, 1, -pan)
def dew(s, *at):
    for i, (b, m) in enumerate(at): s.put("embun", drop(m), b, 1, .4 * (-1) ** i); s.put("embun", drop(m, .24), b + .7, 1, -.4 * (-1) ** i)
def rebana(v=1., tek=False): return fade(E._mix(E._modes(205, (1, 1.6, 2.4), (.5, .5, .3), (.07, .05, .03), .3), .5 * E._nz(.1, .02, ("bp", 2100, .7))), .001, .05) * v * .7 if tek else tanggu(v, 82)

# "Melati": lompatan yang makin lebar, selalu jatuh ke 6
M4 = "3/1 2'/2 1'/1 | 6/3 5/1 | 3/1 1'/2 6/1 | 5/3 3/1"
MA = f"{M4} | 5/1 3'/2 2'/1 | 1'/2 6/1 1'/1 | 2'/1.5 1'/.5 6/1 1'/1 | 2'/3 r/1"
MF = f"{M4} | 6/1 5'/2 3'/1 | 2'/1 1'/1 6/2 | 5/1 6/1 2'/1.5 1'/.5 | 1'/3 r/1"

def m_lentera():   # 96 bpm berayun, 40 birama = 100 dtk: malam pasar; Embun terlambat setengah ketuk seperti Laras menjawab pertanyaan
    ayun(.62); s = Song(96, 40, seed=101); a, b, c, d, e = 0, 32, 64, 96, 128
    L = "r/.5 3/.5 6/.5 5/.5 2'/1.5 1'/.5 | 6/.5 5/.5 6/1 3/2 | r/.5 5/.5 1'/.5 6/.5 3'/1.5 2'/.5 | 1'/.5 2'/.5 1'/.5 6/.5 5/2 | r/.5 3/.5 6/.5 5/.5 2'/1.5 3'/.5 | 5'/1 3'/.5 2'/.5 1'/1 6/1"
    L1, L2 = f"{L} | 5/.5 6/.5 1'/1 3'/.5 2'/.5 1'/1 | 2'/3 r/1", f"{L} | 5/.5 6/.5 1'/1 2'/.5 1'/.5 6/.5 2'/.5 | 1'/3 r/1"
    LB = "3'/1.5 2'/.5 3'/1 5'/1 | 3'/.5 2'/.5 1'/1 6/2 | 2'/1.5 1'/.5 2'/1 3'/1 | 1'/.5 6/.5 5/1 3/2 | 6/1.5 1'/.5 2'/1 1'/1 | 3'/1.5 2'/.5 1'/1 6/1 | 5/1 6/.5 1'/.5 2'/1 3'/1 | 2'/3 r/1"
    K1, K2, K3, K4 = "D Bm G A D Bm Em Asus".split(), "D Bm G A G Bm Em D".split(), "G F#m Em Bm G F#m Em Asus".split(), "G A Bm Bm Em F#m G Asus".split(); al = K1 + K2 + K3 + K2 + K4
    s.play("guzheng", L1, a, .72, octv=.35, orn=.2); s.sing("dizi", "dizi", L2, b, .74)
    s.play("pipa", J([REST, "r/2 r/.5 3'/.5 2'/.5 1'/.5", REST, "r/2 r/.5 6/.5 1'/.5 3'/.5", REST, REST, REST, "r/1 5/.5 6/.5 1'/.5 3'/.5 5'/1"]), b, .55, kind="pipa", pan=.25, orn=0)
    s.sing("erhu", "erhu", LB, c, .74, pan=-.1); s.play("pipa", J([REST, "r/2 r/.5 1'/.5 3'/.5 2'/.5", REST, "r/2 r/.5 5/.5 6/.5 1'/.5"] * 2), c, .5, kind="pipa", pan=.25, orn=0)
    s.sing("dizi", "dizi", L2, d, .8); s.play("guzheng", L2, d, .6, tr=-12, orn=.2); s.sing("erhu", "erhu", KONTRA.replace("5,/3 r/1", "1/3 r/1"), d, .5, pan=-.2)
    s.sing("xiao", "xiao", J(["3/1 2'/2 1'/1", "6/3 r/1", REST, REST, "3/1 1'/2 6/1", "5/3 r/1", REST, REST]), e, .7)     # Melati lewat sebentar di antara pedagang
    s.play("guzheng", J([REST, "r/2 r/.5 6/.5 5/.5 3/.5", "6/.5 1'/.5 6/.5 5/.5 3/2", REST, REST, "r/2 r/.5 3/.5 5/.5 6/.5", "1'/.5 2'/.5 1'/.5 6/.5 5/1 6/1", "r/.5 5/.5 6/.5 1'/.5 2'/2"]), e, .6, orn=.4)
    o = w(.5)
    chords(s, al, a, bright=.26, a=.7, r=1.2); keys(s, al[:32], a, ((o, .8), (1 + o, .5), (3, .7))); keys(s, K4, e, ((0, .8), (2 + o, .5)))
    arp(s, K1, a, (0, None, 2, None, 3, None, 2, None), v=.34, pan=-.3); arp(s, K2 + K3 + K2, b, (0, 2, 3, 2, 4, None, 3, 2), v=.36, pan=-.3, swing=o - .5); arp(s, K4, e, (0, 1, 2, 3, None, 4, None, None), v=.36, pan=-.3, swing=o - .5)
    low(s, al[:32], a, ((0, .9, 0), (1 + o, .8, 7), (2 + o, .5, 0), (3, .9, 7)), soft=.6); low(s, K4, e, ((0, 3.8, 0),), v=.7)
    P0 = {"shk": [(q / 2 if q % 2 == 0 else q // 2 + o, G(shaker, 1 if q % 2 else .5)) for q in range(8)], "kick": [(0, G(kick, .8)), (2 + o, G(kick, .5))]}
    P1 = {**P0, "brs": [(1, brush), (3, brush)], "tgu": [(1 + o, G(tanggu, .35, 150)), (3 + o, G(tanggu, .45, 150))]}; P2 = {**P1, "blk": [(0, G(lambda v: block(79, v), .5)), (o + 1, G(lambda v: block(76, v), .6)), (3, G(lambda v: block(79, v), .5))]}
    beat(s, 4, a, P0); beat(s, 4, 16, P1); beat(s, 8, b, P2); beat(s, 8, c, P1); beat(s, 8, d, P2, skip={(7, "kick")}); beat(s, 8, e, {"shk": P0["shk"], "tgu": P1["tgu"]})
    dew(s, (31, 86), (63, 83), (130.5, 88), (142.5, 86), (158, 81)); s.gliss("guzheng", 57, 81, b - 1, .9, .28); s.gliss("guzheng", 57, 83, d - 1.1, 1., .3)
    for i in range(6): s.put("lonceng", bell((86, 83, 90, 81, 88, 86)[i], .35, 3.), (15.5, 47.5, 79.5, 111.5, 136.5, 152.5)[i], 1, .5 * (-1) ** i)   # lentera berdenting ditiup angin
    ayun(.5); return s, s.render({"guzheng": (0, .45), "pipa": (-4, .4), "dizi": (-1, .65, ("hs", 5000, .7, -3)), "erhu": (-2, .7), "xiao": (-2, .8), "alas": (-11, .6, ("hp", 180, .7), ("pk", 350, .8, -2)), "kunci": (-8, .35, ("pk", 300, .8, -2), ("lp", 4000, .7)), "iring": (-10, .4), "bas": (-5.5, .04), "kick": (-8, .06), "brs": (-14, .25), "tgu": (-13, .3), "blk": (-20, .4), "shk": (-22, .2), "embun": (-17, 1.), "lonceng": (-17, 1.)},
        (1.8, 2900), .85, master=(("pk", 320, .7, -2), ("hs", 3500, .6, 2.5)), duck=("kick", .3, "alas", "bas", "kunci"))
def m_kabut():   # 56 bpm, 24 birama = 103 dtk: suling dan guqin; yang tegang adalah jeda dan bas yang tidak mau pulang
    s = Song(56, 24, seed=102); a, b, c = 0, 32, 64
    s.sing("xiao", "xiao", "3/.5 6/.5 5/1 2'/2 | 1'/.5 6/3.5 | r/4 | 3/1 5/1 6/2 | 3/.5 6/.5 5/1 1'/2 | 6/1.5 5/.5 3/2 | r/2 2/1 3/1 | 6,/3 r/1", a, .76)
    s.play("qin", "6,/1 1/1 2/2 | 3/3 r/1 | 5/1.5 3/.5 2/2 | 3/3 r/1 | 6/1 5/1 3/2 | 2/1 1/1 6,/2 | 8,/2 1/1 2/1 | 3/3 r/1", b, .7, kind="qin", orn=.8, octv=.4)
    s.sing("xiao", "xiao", J([REST, "r/2 6/1 5/1", REST, "r/1 3'/2 2'/1", "1'/3 r/1", REST, "r/2 r/1 3/1", "6/4"]), b, .6)
    s.sing("xiao", "xiao", "3/.5 6/.5 5/1 2'/2 | 1'/.5 6/2.5 r/1 | 5/.5 1'/.5 6/1 3'/2 | 2'/.5 1'/.5 6/3 | 5'/1.5 3'/.5 2'/2 | 1'/1 6/1 5/2 | 3/1 5/1 2/2 | 6,/3 r/1", c, .82)
    s.play("qin", J([REST, "r/2 3/.5 5/.5 6/1", REST, "r/2 5/.5 3/.5 2/1", REST, "r/2 1/1 2/1", REST, "r/1 6,/3"]), c, .55, kind="qin", orn=.8); s.play("qin", J([REST, REST, "6,/.5 3/.5 2/3", REST, REST, REST, "6,/4", REST]), a, .55, kind="qin", orn=.8)
    KA_, KB_, KC_ = "Bm Bm Em G Bm F#5 Em Bm".split(), "Bm F#5 G Bm Em Bm C F#5".split(), "Bm Bm G Em D/F# G Em Bm".split(); al = KA_ + KB_ + KC_
    chords(s, al, 0, bright=.1, a=2., r=2.6); low(s, al, 0, ((0, 4, 0),), soft=2., v=.55); arp(s, al, 0, (0, None, 2, None, 3, None, None, None), .5, v=.3, pan=-.3, kind="qin", ring=4, alt=(None, None, 0, 2, None, 4, None, None))
    for i in range(6): s.put("mangkuk", bowl((47, 54, 47, 54, 47, 47)[i], .55, 9, .04), (0, 28, 32, 56, 64, 92)[i])
    for i, q in enumerate((10.5, 27.5, 43, 58.5, 76.5, 91.5)):      # ruas bambu beradu, makin rapat lalu berhenti
        for j in range(4): s.put("bambu", block(66 + (i + j) % 2 * 5, .5 - .1 * j), q + (0, .55, .95, 1.2)[j], 1, .5 * (-1) ** i)
    for q in (30, 62): s.put("dagu", dagu(.5), q, 1, 0); s.put("dagu", dagu(.35), q + .75, 1, 0)
    dew(s, (7, 86), (22, 83), (45, 81), (61, 86), (71, 88), (94.5, 81))
    return s, s.render({"xiao": (0, .9), "qin": (-1.5, .6), "alas": (-10, .8, ("hp", 140, .7)), "bas": (-9, .05), "iring": (-9, .5), "mangkuk": (-12, .7), "bambu": (-15, .9), "dagu": (-13, .6), "embun": (-17, 1.2)}, (3.4, 2100), 1.1, target=-17.5, master=(("pk", 320, .7, -2),))
def m_pasir():   # 84 bpm, 36 birama = 103 dtk: laut yang lupa; 1' digantikan 8
    s = Song(84, 36, seed=103); a, b, c, d = 0, 32, 64, 112
    P1 = "3/.5 6/.5 5/1 2'/1.5 8/.5 | 6/3 r/1 | 8/.5 1'/.5 2'/1 8/1.5 6/.5 | 5/1 6/3 | 3/.5 6/.5 5/1 2'/1.5 3'/.5 | 5'/1.5 3'/.5 2'/2 | 8/.5 1'/.5 2'/.5 8/.5 6/1 5/1 | 6/3 r/1"
    P2 = "3'/2.5 2'/.5 1'/1 | 2'/1 8/1 6/2 | 1'/2.5 8/.5 6/1 | 5/1 6/3 | 2/1.5 3/.5 5/1 6/1 | 8/2 6/1 5/1 | 6/.5 8/.5 6/.5 5/.5 3/2 | 6/3 r/1"
    LAUT = "3'/3 2'/.5 1'/.5 | 2'/1.5 6/.5 5/2 | 6/1.5 1'/.5 2'/2 | 5/3 r/1 | 3/1 2'/2 1'/1 | 6/3 5/1 | 6/1 1'/1 2'/2 | 6/3 r/1"          # B dari tema utama: di sini dulu ada air, nada 1' kembali
    s.play("pipa", P1, a, .78, kind="pipa", trem=1.5, orn=.3); s.sing("xiao", "xiao", P1, b, .82); s.play("pipa", J([REST, "r/2 6/.5 8/.5 6/.5 5/.5"] * 4), b, .5, kind="pipa", pan=.25)
    s.sing("erhu", "erhu", LAUT, c, .74, pan=-.1); s.play("guzheng", J([REST, "r/2 r/.5 5/.5 6/.5 1'/.5", REST, "r/1 3/.5 5/.5 6/.5 1'/.5 2'/1"] * 2), c, .5, pan=.2)
    s.play("pipa", J(["r/4", "r/2 3/.5 6/.5 5/1", "2'/1.5 8/.5 6/2", "r/4"]), 96, .6, kind="pipa", orn=.4)
    s.sing("xiao", "xiao", P2, d, .84); s.play("pipa", P2, d, .55, tr=-12, kind="pipa", trem=2.)
    K1, K2, KL, KD = "Bm Bm C Em Bm Bm C Bm".split(), "Bm Am C Em Em C Bm Bm".split(), "G D Em A G F#m Em Bm".split(), "Bm Bm Bm Bm".split(); al = K1 + K1 + KL + KD + K2
    chords(s, al, 0, bright=.18, a=1.4, r=2.); low(s, al[:16] + KL, 0, ((0, 2.4, 0), (2.5, 1.3, 0)), soft=1.2, v=.75); low(s, KD, 96, ((0, 4, 0),), soft=2., v=.6); low(s, K2, d, ((0, 1.4, 0), (1.5, 1, 7), (2.5, 1.3, 0)), v=.8)
    arp(s, K1 + K1, a, (0, None, None, 1, None, 2, None, 1), v=.36, pan=-.3, kind="qin", ring=3); arp(s, KL, c, (0, 1, 2, 3, 4, 3, 2, 1), v=.4, pan=-.25); arp(s, K2, d, (0, None, 1, 2, None, 1, 2, None), v=.38, pan=-.3, kind="qin", ring=3)
    dum, tek = lambda v: rebana(v), lambda v: rebana(v, True)
    R1 = {"rbn": [(0, dum), (1.5, G(tek, .5)), (2.5, G(dum, .6)), (3, G(tek, .7))], "shk": [(q / 2, G(shaker, .9 if q % 2 else .45)) for q in range(8)]}; R2 = {"rbn": [(0, dum), (.5, G(tek, .6)), (1.5, G(tek, .7)), (2, G(dum, .75)), (3, G(tek, .8)), (3.5, G(tek, .35)), (3.75, G(tek, .3))], "shk": R1["shk"]}
    beat(s, 4, 0, {"rbn": R1["rbn"][:1] + R1["rbn"][2:3]}); beat(s, 4, 16, R1); beat(s, 8, b, R2); beat(s, 8, c, {"shk": R1["shk"], "rbn": R1["rbn"][:1]}); beat(s, 4, 96, {"rbn": [(0, G(dum, .7)), (3, G(tek, .3))]}); beat(s, 8, d, R2)
    for q, r in ((c, 2.4), (d, 2.4)): s.put("angin", crash(.7, 5, r), q - r / s.spb, 1, 0, 0)
    s.put("gong", gong(.6, 61), 96); s.put("gong", gong(.4, 61), 0); dew(s, (77.5, 86), (91, 83), (94.5, 88))
    return s, s.render({"pipa": (-1, .5), "xiao": (0, .85), "erhu": (-1.5, .8), "guzheng": (-4, .6), "alas": (-9.5, .8, ("hp", 130, .7)), "bas": (-6, .05), "iring": (-9, .5), "rbn": (-7, .4), "shk": (-23, .3), "angin": (-20, .7), "gong": (-15, .5), "embun": (-17, 1.1)}, (2.7, 2600), 1., target=-17, master=(("pk", 320, .7, -2), ("hs", 3500, .6, 2)))
def m_puncak():   # 60 bpm, 24 birama = 96 dtk: lonceng es; orang yang tidur tiga ratus tahun mengeja Embun satu nada demi satu
    s = Song(60, 24, seed=104); a, b, c = 0, 32, 64
    N = "3/1 6/1 5/2 | 2'/3 1'/1 | 6/4 | r/4 | 5/1 1'/1 6/2 | 3'/3 2'/1 | 1'/2 2'/2 | 6/3 r/1"
    bells(s, "lonceng", N, a, .62, 12, .15, .35)
    s.sing("erhu", "erhu", "r/4 | r/2 6,/1 1/1 | 3/4 | 2/2 1/2 | r/4 | r/2 1/1 2/1 | 3/2 5/2 | 6/3 r/1", a, .55, pan=-.2)
    s.sing("xiao", "xiao", MA.replace("2'/3 r/1", "6/3 r/1"), b, .8); bells(s, "lonceng", J([REST, "r/2 3'/1 5'/1", REST, "r/1 1'/1 6/1 5/1", REST, "r/2 6/1 5'/1", REST, "r/1 3'/1 2'/1 1'/1"]), b, .4, 0, .35)
    bells(s, "lonceng", N, c, .6, 12, .15, .35); s.sing("erhu", "erhu", "3/1 2'/2 1'/1 | 6/3 r/1 | 3/1 1'/2 6/1 | 5/3 r/1 | 6/2 1'/2 | 3'/3 2'/1 | 1'/1 6/1 5/2 | 6/3 r/1", c, .72, pan=-.15)
    s.play("guzheng", J([REST, "r/3 6/.5 5/.5", REST, "3/.5 5/.5 6/1 2/2", REST, REST, "r/2 5/.5 6/.5 3/1", REST]), a, .4, pan=.3, orn=.5)
    K1, K2, K3 = "Bm G D D Em G A Bm".split(), "G A F#m Bm G A Em Bm".split(), "G D F#m Bm Em G A Bm".split(); al = K1 + K2 + K3
    chords(s, al, 0, bright=.22, a=1.8, r=2.6); low(s, al, 0, ((0, 4, 0),), soft=2., v=.55); keys(s, K2 + K3, b, ((0, .8), (2.5, .35)), v=.42)
    arp(s, al, 0, (0, 1, 2, 3, 4, 3, 2, 1), v=.3, pan=-.3, ring=3, alt=(0, None, 2, 3, None, 4, None, 2))
    for q in (0, 32, 64): s.put("mangkuk", bowl(59, .6, 9), q)
    for q, r in ((b, 3.), (c, 3.)): s.put("angin", crash(.5, 6, r), q - r / s.spb, 1, 0, 0)
    dew(s, (14, 90), (30, 93), (47, 88), (62, 90), (79, 93), (95, 88))
    return s, s.render({"lonceng": (0, .9), "erhu": (-3, .9), "xiao": (0, .9), "guzheng": (-6, .7), "alas": (-8.5, .8, ("hp", 150, .7)), "bas": (-8, .05), "kunci": (-10, .5, ("lp", 3200, .7)), "iring": (-10, .6), "mangkuk": (-13, .6), "angin": (-22, .8), "embun": (-18, 1.2)}, (3.6, 3200), 1.1, target=-17.5, master=(("pk", 320, .7, -2), ("hs", 4000, .6, 1.5)))
def m_langit():   # 66 bpm, 28 birama = 102 dtk: Embun ditiup besar dan lambat, Melati menjawab di sela napasnya
    s = Song(66, 28, seed=105); a, b, c, d = 0, 32, 64, 80
    BESAR = "3,/1 6,/1 5,/2 | 2/3 1/1 | 6,/4 | r/4 | 5,/1 1/1 6,/2 | 3/3 2/1 | 1/1 2/1 6,/2 | 5,/3 r/1"
    BESAR2 = "3,/1 6,/1 5,/2 | 2/3 1/1 | 6,/4 | r/4 | 5,/1 1/1 6,/2 | 3/2 5/2 | 2/3 1/1 | 1/3 r/1"
    s.sing("horn", "horn", BESAR, a, .78); s.sing("erhu", "erhu", J([REST, REST, "r/1 3/1 2'/2", "1'/1 6/3", REST, REST, "r/2 3'/2", "2'/3 r/1"]), a, .65, pan=-.15)
    s.sing("horn", "horn", BESAR2, b, .85); s.sing("erhu", "erhu", MF, b, .85, pan=-.1); s.sing("dizi", "dizi", J([REST, REST, "r/2 6/.5 1'/.5 2'/1", "3'/3 r/1", REST, REST, "r/2 5'/1 3'/1", "3'/3 r/1"]), b, .55, pan=.25)
    s.play("guzheng", "3/1 2'/2 1'/1 | 6/3 r/1 | 3/1 1'/2 6/1 | 5/3 r/1", c, .6, orn=.7, octv=.4)          # semua berhenti; tinggal suara Melati
    s.sing("erhu", "erhu", B, d, .85, pan=-.1); s.sing("horn", "horn", "6,/4 | 5,/4 | 3,/2 5,/2 | 6,/4 | 5,/2 6,/2 | 1/4 | 6,/2 1/2 | 5,/3 r/1", d, .6); s.play("guzheng", J([REST, "r/2 5'/.5 3'/.5 2'/1", REST, "r/1 5/.5 6/.5 1'/.5 2'/.5 3'/1"] * 2), d, .5, pan=.25)
    K1, K2, K3, K4 = "G A F#m Bm G A Em A".split(), "G A F#m Bm G D Em D".split(), "G A F#m Bm".split(), KB; al = K1 + K2 + K3 + K4
    koor = ((520, 1.), (900, .7), (2600, .15)); chords(s, al, 0, "koor", .4, 1.6, 2.2, form=koor); chords(s, al, 0, bright=.35, a=1.3, r=2.); low(s, al[:16], 0, ((0, 4, 0),)); low(s, K3, c, ((0, 4, 0),), v=.4); low(s, K4, d, ((0, 4, 0),))
    arp(s, K1, a, (0, 1, 2, None, 3, None, 4, None), v=.36, pan=-.3); arp(s, K2, b, (0, 1, 2, 3, 4, 3, 2, 1), v=.42, pan=-.3); arp(s, K4, d, (0, 1, 2, 3, 4, 3, 2, 1), v=.42, pan=-.3, alt=(0, 1, 3, 4, 5, 4, 3, 1))
    D1 = {"dagu": [(0, G(dagu, .8)), (2.5, G(dagu, .4))]}; beat(s, 8, a, {"dagu": D1["dagu"][:1]}); beat(s, 8, b, D1); beat(s, 8, d, D1)
    for q, r in ((b, 2.8), (d, 2.8), (0, 2.8)): s.put("simbal", crash(.8, 5.5, r), q - r / s.spb, 1, 0, 0)
    s.put("gong", gong(.7), 0); s.put("gong", gong(.9), b); s.put("gong", gong(.6), d); s.gliss("guzheng", 57, 86, b - 1.5, 1.4, .35); s.gliss("guzheng", 57, 86, d - 1.5, 1.4, .35)
    for i, q in enumerate((14, 30, 66.5, 70.5, 74.5, 78.5, 95, 110)): s.put("lonceng", bell((86, 90, 86, 83, 90, 81, 88, 86)[i], .4), q, 1, .4 * (-1) ** i)
    return s, s.render({"horn": (-1, .7), "erhu": (0, .85), "dizi": (-4, .9, ("hs", 5000, .7, -3)), "guzheng": (-2, .6), "koor": (-7, 1., ("hp", 180, .7)), "alas": (-9, .7, ("hp", 160, .7), ("pk", 350, .8, -2)), "iring": (-9, .5), "bas": (-7, .08), "dagu": (-9, .4), "simbal": (-19, .7), "gong": (-14, .5), "lonceng": (-14, 1.)}, (3.4, 2900), 1.05, target=-17, master=(("pk", 320, .7, -2.5), ("hs", 3500, .6, 2.5)))
def m_romansa():   # 72 bpm, 24 birama = 80 dtk: Melati utuh; dua alat bergantian, lalu bersama
    s = Song(72, 24, seed=106); a, b, c = 0, 32, 64
    s.play("guzheng", MA, a, .66, orn=.45, octv=.35)
    RB = "6/1.5 1'/.5 2'/2 | 3'/1 2'/1 1'/2 | 6/1.5 1'/.5 3'/2 | 2'/3 r/1 | 5'/2 3'/1 2'/1 | 3'/2 1'/1 6/1 | 5/1 6/1 1'/1 3'/1 | 2'/3 r/1"
    s.sing("xiao", "xiao", RB, b, .76); s.play("guzheng", J([REST, "r/2 r/.5 6/.5 5/.5 3/.5", REST, "r/1 5/.5 6/.5 1'/1 3'/1"] * 2), b, .48, pan=.2, orn=.4)
    s.sing("erhu", "erhu", MF, c, .74, pan=-.1); s.sing("xiao", "xiao", J([REST, "r/2 3/.5 6/.5 5/1", REST, "r/2 5/.5 1'/.5 6/1", REST, REST, "r/2 6/1 5/1", "5/3 r/1"]), c, .55, pan=.2); s.play("guzheng", MF, c, .42, tr=-12, orn=.2)
    K2 = "Em F#m G A G F#m Em Asus".split(); al = KA + K2 + KA2
    chords(s, al, 0, bright=.18, a=1.4, r=2.); keys(s, al, 0, ((0, .8), (1.5, .4), (2.5, .5)), v=.42); low(s, al, 0, ((0, 3.8, 0),), soft=1.5, v=.6)
    arp(s, KA, a, (0, None, 1, None, 2, None, 3, None), v=.32, pan=-.3); arp(s, K2 + KA2, b, (0, 1, 2, 3, 4, 3, 2, None), v=.34, pan=-.3, alt=(0, None, 2, 3, None, 4, None, 2))
    beat(s, 8, b, {"shk": [(q / 2, G(shaker, .8 if q % 2 else .4)) for q in range(8)]}); beat(s, 8, c, {"shk": [(q / 2, G(shaker, .8 if q % 2 else .4)) for q in range(8)], "kick": [(0, G(kick, .5)), (2.5, G(kick, .3))]})
    dew(s, (15, 86), (31, 83), (47, 88), (63, 86), (79, 90), (95, 86)); s.gliss("guzheng", 57, 78, c - 1.1, 1., .24)
    for i, q in enumerate((0, 32, 64)): s.put("lonceng", bell((86, 83, 90)[i], .4), q, 1, .3)
    return s, s.render({"guzheng": (0, .55), "xiao": (-1, .85), "erhu": (-1.5, .8), "alas": (-10, .7, ("hp", 170, .7)), "kunci": (-7, .4, ("lp", 3600, .7)), "iring": (-10, .5), "bas": (-7, .05), "shk": (-25, .3), "kick": (-13, .1), "embun": (-17, 1.1), "lonceng": (-17, 1.)}, (2.5, 2500), 1., target=-17.5, master=(("pk", 320, .7, -2), ("hs", 3500, .6, 1.5)))
def m_duka():   # 54 bpm, 20 birama = 89 dtk: Embun yang lompatannya gagal, 2 bukan 2' (sama dengan stinger_defeat); banyak birama kosong
    s = Song(54, 20, seed=107); a, b, c = 0, 32, 48
    s.sing("xiao", "xiao", "3/.5 6/.5 5/1 2/2 | 1/1 6,/3 | r/4 | 5,/1 6,/1 2/2 | 3/.5 6/.5 5/1 2/2 | 3/1 1/3 | 2/1 1/1 6,/2 | 6,/3 r/1", a, .74)
    s.play("guzheng", "3/1 2'/2 1'/1 | 6/3 r/1 | r/4 | 5/1 3/3", b, .5, orn=.6, octv=.5)
    s.sing("erhu", "erhu", "3/1 2'/2 1'/1 | 6/3 5/1 | 3/1 1'/2 6/1 | 5/3 r/1 | 3/.5 6/.5 5/1 2/2 | 3/1 1/3 | 2/1.5 1/.5 6,/2 | 6,/3 r/1", c, .78, pan=-.1)
    s.play("guzheng", J([REST, REST, "r/1 6,/.5 1/.5 2/2", REST, REST, "r/2 6,/.5 5,/.5 3,/1", REST, "r/1 3/1 6,/2"]), a, .45, orn=.8, pan=.2)
    K1, K2, K3 = "Em Bm G D Em F#m G Bm".split(), "G D Em Bm".split(), "G D F#m Bm Em D G Bm".split(); al = K1 + K2 + K3
    chords(s, al, 0, bright=.12, a=2., r=2.8); low(s, al, 0, ((0, 4, 0),), soft=2., v=.5); keys(s, al, 0, ((0, .8), (2, .35)), v=.4); arp(s, K3, c, (0, None, 2, None, 3, None, 2, None), v=.3, pan=-.3, kind="qin", ring=4)
    for q in (0, 32, 48): s.put("mangkuk", bowl(59 if q else 47, .6, 10, .05), q)
    s.put("dagu", dagu(.45), 0, 1, 0); s.put("dagu", dagu(.35), 48, 1, 0); dew(s, (10.5, 83), (30.5, 86), (41, 81), (46.5, 83), (78, 86))
    return s, s.render({"xiao": (0, .95), "guzheng": (-2, .7), "erhu": (0, .95), "alas": (-8, .8, ("hp", 130, .7)), "bas": (-8, .05), "kunci": (-9, .5, ("lp", 2600, .7)), "iring": (-10, .6), "mangkuk": (-12, .6), "dagu": (-14, .6), "embun": (-16, 1.2)}, (3.8, 2000), 1.15, target=-18, master=(("pk", 320, .7, -2),))
def m_arga():   # 132 bpm, 56 birama = 102 dtk: Melati yang tidak dilepas; 1' ditarik jatuh jadi 8, kalimatnya selalu putus sebelum pulang
    s = Song(132, 56, seed=108); at = [i * 32 for i in range(7)]
    PATAH = "3/1 2'/2 8/1 | 6/2.5 r/1.5 | 3/1 8/2 6/1 | 5/2 r/2 | 5/1 3'/2 2'/1 | 8/2 6/1 5/1 | 6/1 8/1 2'/2 | 3/3 r/1"; PATAH2 = PATAH.replace("6/1 8/1 2'/2 | 3/3 r/1", "2'/1 8/1 5/2 | 6/3.5 r/.5")
    TANYA = "3,/1 6,/1 5,/2 | 2/3 8,/1 | 6,/4 | r/4 | 5,/1 1/1 6,/2 | 3/3 2/1 | 8,/2 2/2 | 3/3 r/1"             # Embun di terompet, bertanya balik
    KP, KS, KT, KM, KZ = "Bm Bm C G Bm C Am F#5".split(), "Bm Bm C G Bm C Am Bm".split(), "Bm Am Bm Bm G Em C F#5".split(), "G A F#m Bm G A Em Asus".split(), "Bm C Bm C Em Em F#5 F#5".split(); seq = KP + KT + KS + KZ + KM + KT + KS
    diam = lambda i: i // 8 == 4
    s.sing("erhu", "erhu", PATAH, at[0], .85); s.sing("horn", "horn", TANYA, at[1], .88); s.play("pipa", J([REST, "r/2 3'/.5 2'/.5 8/1", "6/1 5/.5 3/.5 6/2", "r/1 6/.5 1'/.5 2'/2", REST, "r/2 5'/.5 3'/.5 2'/1", REST, "r/1 6/.5 5/.5 3/2"]), at[1], .75, kind="pipa", trem=2., orn=.1)
    s.sing("erhu", "erhu", PATAH2, at[2], .9); s.sing("dizi", "dizi", PATAH2, at[2], .7, pan=.2); s.play("pipa", PATAH2, at[2], .6, tr=-12, kind="pipa", trem=1.)
    s.play("pipa", J([MOTIF.replace("1'", "8"), "6/2 r/2", MOTIF.replace("1'", "8"), "6/2 r/2", "5/.5 6/.5 1'/.5 2'/.5 3'/1 2'/1", "3'/.5 2'/.5 1'/.5 6/.5 5/2", "3/.5 5/.5 6/.5 3/.5 5/.5 6/.5 2'/1", "3'/3 r/1"]), at[3], .85, kind="pipa", trem=2.)
    s.play("guzheng", MA, at[4], .62, orn=.6, octv=.4); s.sing("xiao", "xiao", J([REST, "r/2 3/1 5/1", REST, "r/2 6/2", REST, REST, REST, REST]), at[4], .5)      # dua cangkir teh: Melati utuh, genderang berhenti
    s.sing("horn", "horn", TANYA, at[5], .9); s.sing("erhu", "erhu", J(["r/4", "r/2 3'/1 2'/1", "3'/2 1'/1 2'/1", "6/3 r/1", "r/4", "r/2 5'/1 3'/1", "2'/4", "3'/3 r/1"]), at[5], .85)
    s.sing("erhu", "erhu", f"{M4} | 6/1 5'/2 3'/1 | 2'/2 6/2 | 5/1 6/1 2'/2 | 6/3.5 r/.5", at[6], .92); s.sing("dizi", "dizi", f"{M4} | 6/1 5'/2 3'/1 | 2'/2 6/2 | 5/1 6/1 2'/2 | 6/3.5 r/.5", at[6], .7, pan=.2)     # akhirnya nadanya benar, dan tetap Bm
    seq[48:] = "Bm Bm Em G Bm G Em Bm".split()
    s.sing("horn", "horn", "6,/4 | 6,/2 5,/2 | 5,/2 6,/2 | 5,/4 | 3/4 | 2/4 | 1/2 2/2 | 6,/3.5 r/.5", at[6], .75)
    koor = ((520, 1.), (900, .7), (2600, .15)); chords(s, seq, 0, "koor", .45, .3, .9, form=koor); chords(s, seq, 0, "alas", .45, .25, .7)
    for i, c in enumerate(seq):
        r = CH[c][0]; r2 = r + 12 if r < 42 else r
        if diam(i): arp(s, [c], i * 4, (0, None, 1, None, 2, None, 3, None), k="iring", v=.4, pan=-.25); low(s, [c], i * 4, ((0, 3.8, 0),), v=.45); continue
        for j, x in enumerate((0, 12, 7, 0, 12, 0, 7, 12)): s.put("osti", pluck("pipa", r2 + x, (.72 if j in (0, 3, 6) else .4), .5), i * 4 + j * .5, 1, .28, .004); s.log("osti", i * 4 + j * .5, .5, r2 + x)
        low(s, [c], i * 4, ((0, 1.4, 0), (1.5, 1.4, 0), (3, .9, 0)), soft=.4)
    T1 = {"dagu": [(0, dagu), (1.5, G(dagu, .7)), (3, G(dagu, .8))], "tgu": [(q, G(tanggu, g, 96)) for q, g in ((1, .6), (2, .45), (2.5, .5), (3.5, .55), (3.75, .35))], "hat": [(q / 2, G(hat, .6 if q % 2 else 1)) for q in range(8)]}; T2 = {**T1, "brs": [(1, brush), (3, brush)], "kick": [(0, kick), (2.5, G(kick, .7))]}
    for sec in range(7):
        if sec == 4: beat(s, 1, at[4], {"dagu": [(0, dagu)]})
        elif sec == 3: beat(s, 4, at[3], {"dagu": [(0, dagu), (2, G(dagu, .5))], "hat": T1["hat"]}); beat(s, 3, at[3] + 16, T1)
        else: beat(s, 7, at[sec], T1 if sec in (0, 1) else T2)
        if sec not in (3, 4):
            for q in range(12): s.put("tgu", tanggu((.38 + .045 * q) * rng_u(.9, 1.1), 96), at[sec] + 28 + q / 3, 1, 0, .003)
            s.put("dagu", dagu(1), at[sec] + 28)
        if sec != 4: s.put("simbal", crash(.9, 3), at[sec], 1, 0, 0); s.put("gong", gong(1 if sec in (0, 2, 6) else .5, 61), at[sec])
    for q in range(20): s.put("dagu", dagu(.2 + .035 * q), at[5] - 8 + q * .4, 1, 0, .003)
    s.put("simbal", crash(1, 5, 2.6), at[5] - 2.6 / s.spb, 1, 0, 0); s.put("lonceng", bell(86, .5), at[4], 1, .2); s.put("lonceng", bell(83, .5), at[4] + 16, 1, -.2)
    return s, s.render({"erhu": (0, .6), "horn": (-.5, .5), "dizi": (-3, .6, ("hs", 5000, .7, -4)), "pipa": (-1, .4), "guzheng": (-3, .7), "xiao": (-6, .9), "koor": (-6, .8, ("hp", 180, .7)), "alas": (-9, .5, ("hp", 150, .7), ("pk", 350, .8, -2)), "osti": (-7.5, .2), "iring": (-11, .5), "bas": (-4, .03, ("pk", 90, .9, -1.5)), "dagu": (-2, .25, ("pk", 60, .8, -2)), "tgu": (-5, .3), "kick": (-8, .05), "brs": (-11, .25), "hat": (-21, .1), "simbal": (-16, .4), "gong": (-13, .4), "lonceng": (-13, 1.)},
        (2., 2800), .9, target=-16.5, master=(("pk", 300, .7, -1.5), ("hs", 3000, .6, 3)), duck=("dagu", .25, "alas", "bas", "koor"))

LAGU = {f.__name__.replace("m_", "music_"): f for f in (m_lentera, m_kabut, m_pasir, m_puncak, m_langit, m_romansa, m_duka, m_arga)}
if __name__ == "__main__":
    for n, f in LAGU.items():
        if sys.argv[1:] and n not in sys.argv[1:]: continue
        s, y = f(); symbolic(n, s); print(f"   birama {4 * s.spb:.4f} dtk"); save(n, y); sys.stdout.flush()
