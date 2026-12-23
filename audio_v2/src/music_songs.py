"""Komposisi musik Jalan Kultivator v2. python music_songs.py [nama...]; tanpa nama = semua. Nada: 1 = D (gong), 6 = B (yu)."""
import sys
from music_engine import *
import music_engine as E

# ---------- tema ----------
MOTIF = "3/.5 6/.5 5/1 2'/1.5 1'/.5"          # "Embun": dua tetes naik, satu aliran turun; mendarat di 6
A1 = f"{MOTIF} | 6/2.5 r/.5 5/.5 6/.5 | 5/.5 1'/.5 6/1 3'/1.5 2'/.5 | 1'/1.5 2'/.5 6/2"
A2 = "3/.5 6/.5 5/1 2'/1.5 3'/.5 | 5'/1.5 3'/.5 2'/2"
HALF = "3'/.5 2'/.5 1'/1 6/1 1'/1 | 2'/3 r/1"          # menggantung
FULL = "3'/.5 2'/.5 6/1 1'/.5 2'/1.5 | 1'/3 r/1"       # pulang
B = "3'/3 2'/.5 1'/.5 | 2'/1.5 6/.5 5/2 | 6/1.5 1'/.5 2'/1 1'/1 | 5/3 r/1 | 6/1 1'/1 2'/1.5 3'/.5 | 5'/2 3'/1 2'/1 | 3'/1.5 2'/.5 1'/1 6/1 | 2'/3.5 r/.5"
KONTRA = "6,/4 | 5,/1 6,/1 1/1 2/1 | 3/4 | 2/1 1/1 2/1 3/1 | 1/4 | 3/1 2/1 1/2 | 1/2 6,/2 | 5,/3 r/1"
REST = "r/4"
# akor: nama -> (bas, susunan alas)
CH = {"G": (43, (59, 62, 66, 69)), "A": (45, (57, 59, 64, 69)), "F#m": (42, (57, 59, 64, 66)), "Bm": (47, (57, 62, 66, 69)), "D": (38, (57, 62, 64, 66)), "Em": (40, (55, 59, 62, 66)),
      "Asus": (45, (57, 62, 64, 67)), "D/F#": (42, (57, 62, 64, 66)), "C": (36, (55, 62, 64, 66)), "F#5": (42, (54, 61, 66)), "D5": (38, (57, 62, 69))}
KA = "G A F#m Bm G A Bm Asus".split(); KA2 = "G A F#m Bm G A Em D".split(); KB = "Bm F#m G D Em F#m G A".split()

def chords(s, ks, at, k="alas", bright=.35, a=1., r=1.6, bars=1, **kw):
    for i, c in enumerate(ks):
        s.put(k, pad(CH[c][1], 4 * bars * s.spb, a, r, bright, **kw), at + i * 4 * bars - .12, 1, 0, 0)
        for m in CH[c][1]: s.log(k, at + i * 4 * bars, 4 * bars, m)
def pool(c): b, v = CH[c]; r = b + 12 if b < 43 else b; return [r, r + (5 if c == "F#m" else 7), r + 12] + [m for m in v if m > r + 12] + [m + 12 for m in v if m + 12 <= 78 and m + 11 not in v and m + 13 not in v]
def arp(s, ks, at, pat, step=.5, k="iring", v=.45, pan=0., kind="zheng", swing=0., ring=2.2, alt=None):
    for i, c in enumerate(ks):
        p = pool(c)
        for j, x in enumerate(alt if alt and i % 2 else pat):
            if x is None: continue
            m = p[min(x, len(p) - 1)]; b = at + i * 4 + j * step; s.log(k, b, step, m)
            s.put(k, pluck(kind, m, v * (1.2 if j == 0 else 1 if j * step % 1 == 0 else .82) * rng_u(.88, 1.08), ring), b + (swing if j * step % 1 else 0), 1, pan, .009)
def rng_u(a, b): return E.rng.uniform(a, b)
def low(s, ks, at, pat, k="bas", soft=1., v=.8, up=0):
    """pat: (ketuk, lama, interval)"""
    for i, c in enumerate(ks):
        for b, d, iv in pat: m = CH[c][0] + iv; m -= 12 if m > 50 else 0; m += up; s.log(k, at + i * 4 + b, d, m); s.put(k, bass(m, v * (1 if b == 0 else .85), d * s.spb, soft), at + i * 4 + b, 1, 0, .004)
def keys(s, ks, at, hits, k="kunci", v=.5):
    for i, c in enumerate(ks):
        for b, g in hits:
            for j, m in enumerate(CH[c][1]): s.put(k, ep(m, v * g * rng_u(.85, 1.05), 3.2), at + i * 4 + b + j * .012, 1, 0, .006)
def beat(s, bars, at, parts, skip=()):
    """parts: jalur -> [(ketuk, fungsi)]"""
    for i in range(bars):
        for k, hs in parts.items():
            if (i, k) in skip: continue
            for b, f in hs: s.put(k, f(rng_u(.86, 1.06)), at + i * 4 + b, 1, {"hat": .3, "shk": -.35, "blk": .4}.get(k, 0), .005)

# ---------- perkusi lembut lo-fi ----------
SW = .07
LOFI = {"kick": [(0, kick), (2.5 + SW, lambda v: kick(.75 * v))], "brs": [(1, brush), (3, brush)],
        "hat": [(i / 2 + (SW if i % 2 else 0), (lambda v, g=(.7 if i % 2 else 1): hat(v * g, .02 if i % 2 else .03))) for i in range(8)]}
LOFI2 = {**LOFI, "kick": LOFI["kick"] + [(1.5 + SW, lambda v: kick(.45 * v))], "brs": LOFI["brs"] + [(3.75, lambda v: brush(.3 * v))]}
SOFT = {"kick": [(0, lambda v: kick(.8 * v))], "shk": [(i / 2 + (SW if i % 2 else 0), lambda v, i=i: shaker(v * (1 if i % 2 else .55))) for i in range(8)]}

def m_title():   # 72 bpm, 40 birama: gerbang cerita; guzheng sendiri -> penuh -> kembali sepi
    s = Song(72, 40, seed=11); a, b, c, d, e = 0, 32, 64, 96, 128
    s.play("guzheng", f"{A1} | {A2} | {HALF}", a, .75, octv=.5, orn=.35); s.sing("dizi", "dizi", f"{A1} | {A2} | {FULL}", b, .75)
    s.sing("erhu", "erhu", B, c, .8, pan=-.12); s.sing("dizi", "dizi", " | ".join([REST, "r/2 3'/.5 5'/.5 3'/1", REST, "r/1 1'/.5 2'/.5 3'/2", REST, REST, REST, "r/1 5/.5 6/.5 1'/1 6/1"]), c, .55, pan=.2)
    s.sing("dizi", "dizi", f"{A1} | {A2} | {FULL}", d, .85); s.play("guzheng", f"{A1} | {A2} | {FULL}", d, .7, octv=.5); s.sing("erhu", "erhu", KONTRA, d, .7, pan=-.2); s.sing("erhu", "erhu", KONTRA, b, .5, pan=-.2)
    s.play("guzheng", " | ".join([MOTIF, "6/4", "r/4", "r/2 5/.5 6/.5 1'/1", "3/.5 6/.5 5/1 2'/2", "1'/.5 6/3.5", "5/1 6/1 1'/1 3'/1", "2'/3 r/1"]), e, .72, octv=.4, orn=.5)
    KC = "G G Bm Bm Em F#m G A".split()
    chords(s, KA + KA2 + KB + KA2 + KC, a, bright=.3, a=1.4, r=2.)
    arp(s, KA, a, (0, 1, 2, None, 3, None, 4, None), v=.35, pan=-.25); arp(s, KA2 + KB + KA2, b, (0, 1, 2, 3, 4, 3, 2, 1), v=.42, pan=-.25, alt=(0, 1, 3, 4, 5, 4, 3, 1)); arp(s, KC, e, (0, None, 1, None, 2, None, 4, None), v=.5, pan=-.25)
    low(s, KA2 + KB + KA2, b, ((0, 4, 0),)); low(s, KA + KC, a, ()); low(s, KC, e, ((0, 4, 0),), v=.6); low(s, KA[4:], 16, ((0, 4, 0),), v=.6)
    soft_d = {"dagu": [(0, lambda v: dagu(.8 * v)), (2.5, lambda v: dagu(.4 * v))], "shk": SOFT["shk"]}; beat(s, 8, b, {"shk": SOFT["shk"], "dagu": soft_d["dagu"][:1]}); beat(s, 8, c, soft_d); beat(s, 8, d, {**soft_d, "brs": LOFI["brs"]})
    for at, r in ((c, 2.2), (d, 2.6)): s.put("simbal", crash(.8, 5, r), at - r / s.spb, 1, 0, 0)
    s.gliss("guzheng", 57, 86, d - 1.6, 1.5, .4); s.gliss("guzheng", 59, 81, b - 1.2, 1.1, .3); s.put("gong", gong(.8), d); s.put("gong", gong(.5), 0)
    return s, s.render({"guzheng": (0, .5), "dizi": (-1, .8, ("hs", 5000, .7, -3)), "erhu": (-2.5, .8), "alas": (-10, .7, ("hp", 160, .7), ("pk", 350, .8, -2)), "iring": (-9, .5), "bas": (-7, .08), "dagu": (-11, .35), "shk": (-23, .3), "brs": (-17, .4), "simbal": (-20, .6), "gong": (-16, .5)}, (2.8, 3000), 1., master=(("pk", 320, .7, -2), ("hs", 3500, .6, 2.5)))
def m_day():   # 80 bpm, 40 birama = 120 dtk; langkah lo-fi hangat
    s = Song(80, 40, seed=21); a, b, c, d, e = 0, 32, 64, 96, 128
    s.play("guzheng", f"{A1} | {A2} | {HALF}", a, .72, orn=.3, octv=.35)
    s.sing("dizi", "dizi", f"{A1} | {A2} | {FULL}", b, .72); s.play("guzheng", " | ".join([REST, "r/2 3'/.5 2'/.5 1'/1", REST, "r/2 r/.5 5/.5 6/.5 1'/.5", REST, "r/2 r/.5 3'/.5 2'/.5 6/.5", REST, "r/1 5/.5 6/.5 1'/1 3'/1"]), b, .5, pan=.15)
    s.sing("erhu", "erhu", B, c, .72, pan=-.1); s.play("guzheng", " | ".join([REST, "r/3 1'/.5 3'/.5", REST, "r/1 6/.5 1'/.5 2'/.5 3'/.5 1'/1", REST, REST, REST, "r/1 3'/.5 2'/.5 1'/.5 6/.5 5/1"]), c, .5, pan=.15)
    s.sing("dizi", "dizi", f"{A1} | {A2} | {FULL}", d, .78); s.play("guzheng", f"{A1} | {A2} | {FULL}", d, .6, tr=-12, orn=.3); s.sing("erhu", "erhu", KONTRA, d, .55, pan=-.2)
    s.sing("xiao", "xiao", " | ".join(["3/.5 6/.5 5/1 2'/2", "1'/.5 6/2.5 r/1", REST, "r/2 5/1 6/1", "3/.5 6/.5 5/1 3'/2", "2'/.5 1'/2.5 r/1", REST, REST]), e, .7)
    s.play("guzheng", " | ".join([REST, "r/2 r/.5 1'/.5 6/.5 5/.5", "6/1 5/.5 3/.5 5/2", REST, REST, "r/2 r/.5 6/.5 5/.5 3/.5", "5/.5 6/.5 1'/1 2'/2", "r/1 6/.5 1'/.5 2'/2"]), e, .6, orn=.5)
    KC = "G D Em Bm G D Em Asus".split(); al = KA + KA2 + KB + KA2 + KC
    chords(s, al, a, bright=.28); keys(s, al[:32], a, ((0, 1), (1.5 + SW, .55), (2.5 + SW, .7))); keys(s, KC, e, ((0, .9), (2.5 + SW, .45)))
    arp(s, KA, a, (0, None, 1, None, 2, None, 3, None), v=.35, pan=-.3, swing=SW); arp(s, KA2 + KB + KA2, b, (0, 1, 2, None, 3, 2, 1, None), v=.4, pan=-.3, swing=SW, alt=(0, None, 2, 1, 3, None, 2, 4)); arp(s, KC, e, (0, 1, 2, 3, None, 4, None, None), v=.36, pan=-.3)
    low(s, al[:32], a, ((0, 2.3, 0), (2.5 + SW, 1.3, 0))); low(s, KC, e, ((0, 4, 0),), v=.65)
    beat(s, 4, a, SOFT); beat(s, 4, 16, {**LOFI, "shk": SOFT["shk"]}); beat(s, 8, b, LOFI2, skip={(7, "brs")}); beat(s, 8, c, {**LOFI, "shk": SOFT["shk"]}, skip={(0, "hat"), (7, "kick")}); beat(s, 8, d, {**LOFI2, "shk": SOFT["shk"]}); beat(s, 8, e, {"shk": SOFT["shk"]})
    s.gliss("guzheng", 57, 78, e + 30.9, 1., .26); s.put("brs", brush(.5), e + 31.5)
    for bt, m in ((130.5, 86), (139, 83), (146.5, 88), (154, 86), (30.5, 81), (62.5, 83)): s.put("embun", drop(m), bt, 1, .35); s.put("embun", drop(m, .25), bt + .75, 1, -.35)
    s.gliss("guzheng", 59, 81, b - 1, .9, .28); s.gliss("guzheng", 57, 83, d - 1.2, 1.1, .32)
    return s, s.render({"guzheng": (0, .45), "dizi": (-1, .7, ("hs", 5000, .7, -3)), "erhu": (-2.5, .7), "xiao": (-2, .8), "alas": (-11, .6, ("hp", 180, .7), ("pk", 350, .8, -2)), "kunci": (-8, .35, ("pk", 300, .8, -2), ("lp", 4000, .7)), "iring": (-9, .4), "bas": (-5.5, .04), "kick": (-7, .06), "brs": (-13, .25), "hat": (-20, .15), "shk": (-21, .2), "embun": (-17, 1.)}, (1.9, 2900), .85, master=(("pk", 320, .7, -2), ("hs", 3500, .6, 2.5)), duck=("kick", .3, "alas", "bas", "kunci"))
def m_night():   # 60 bpm, 32 birama = 128 dtk; jarang, renggang, xiao dan piano listrik
    s = Song(60, 32, seed=31)
    N1 = "3/.5 6/.5 5/1 2'/2 | 1'/.5 6/2.5 r/1 | 5/.5 1'/.5 6/1 3'/2 | 2'/.5 1'/2.5 r/1 | 3/.5 6/.5 5/1 2'/2 | 3'/1 2'/.5 1'/.5 6/2 | 5/1 6/1 3/2 | 6/3 r/1"
    N2 = "3/.5 6/.5 5/1 2'/2 | 1'/.5 6/2.5 r/1 | 5/.5 1'/.5 6/1 3'/2 | 5'/1 3'/2 r/1 | 3'/1 2'/.5 1'/.5 2'/2 | 6/1 1'/1 5/2 | 6/1 1'/.5 2'/.5 6/2 | 6/3 r/1"
    NB = "6,/1.5 1/.5 2/2 | 3/3 r/1 | 5/1 3/.5 2/.5 1/2 | 2/3 r/1 | 6/1.5 5/.5 3/2 | 5/1 6/1 1'/2 | 2'/1 1'/.5 6/.5 5/1 3/1 | 6/3 r/1"
    s.sing("xiao", "xiao", N1, 0, .75, tr=0); s.play("guzheng", NB, 32, .6, orn=.6, octv=.4); s.sing("xiao", "xiao", N2, 64, .78)
    s.play("guzheng", " | ".join([MOTIF.replace("2'/1.5 1'/.5", "2'/2"), REST, "r/1 1'/.5 6/.5 5/2", REST, "3/.5 6/.5 5/1 1'/2", REST, "r/2 5/1 3/1", REST]), 96, .5, orn=.7, octv=.4)
    s.play("guzheng", " | ".join([REST, "r/2 3'/.5 2'/.5 1'/1", REST, "r/2 5/.5 6/.5 1'/1"] * 2), 64, .4, pan=.2)
    s.sing("erhu", "erhu", "r/4 | r/2 1/1 2/1 | 3/4 | 2/2 1/2 | r/4 | r/2 1/1 2/1 | 3/3 1/1 | 6,/4", 96, .55, pan=-.2)
    K1 = "G D F#m Bm G A Em Bm".split(); K2 = "G D F#m Bm Em D G Bm".split(); K3 = "Em Bm G A Em F#m G Bm".split(); K4 = "G D Em Bm G D Em Bm".split(); al = K1 + K3 + K2 + K4
    chords(s, al, 0, bright=.16, a=1.8, r=2.4); keys(s, al, 0, ((0, .8), (2.5, .35)), v=.45); low(s, al, 0, ((0, 4, 0),), v=.6)
    arp(s, al, 0, (0, 1, 2, 3), 1., v=.35, pan=-.25, kind="qin", ring=4, alt=(0, None, 2, 4))
    for i, (b, m) in enumerate(((3, 86), (11.5, 83), (19, 88), (30.5, 81), (47, 86), (62, 83), (70.5, 88), (79, 81), (95, 86), (103.5, 83), (111, 86), (126, 81))): s.put("embun", drop(m), b, 1, .4 * (-1) ** i); s.put("embun", drop(m, .22), b + .6, 1, -.4 * (-1) ** i)
    for b in (0, 32, 64, 96): s.put("mangkuk", bowl(59), b)
    return s, s.render({"xiao": (0, .9), "guzheng": (-2, .6), "erhu": (-6, .9), "alas": (-9.5, .8, ("hp", 150, .7)), "kunci": (-8, .5, ("lp", 3200, .7)), "bas": (-8, .05), "iring": (-8, .5), "embun": (-17, 1.2), "mangkuk": (-13, .6)}, (3.2, 2200), 1.1, target=-17.5, master=(("pk", 320, .7, -2),))
def m_meditate():   # 48 bpm, 24 birama = 120 dtk; 1 birama = 1 napas 5 dtk, sama dengan meditate_loop (TIMING.md)
    s = Song(48, 24, seed=41)
    for i, c in enumerate("D5 G D5 Bm G D5 D5 G Bm A G D5".split()):
        for q in (0, 4): s.put("alas", pad(CH[c][1] if c != "D5" else (57, 62, 64, 69), 2.5, 2.3, 3.4, .3), i * 8 + q, 1 if q == 0 else .8, 0, 0)
        s.put("bas", bass({"D5": 38, "G": 43, "Bm": 47, "A": 45}[c], .6, 8.5, 3.), i * 8, 1, 0, 0)
        for m in CH[c][1]: s.log("alas", i * 8, 6, m)
        if i % 2 == 0: s.put("mangkuk", bowl((62, 57, 59)[i // 2 % 3], .6, 10, .05), i * 8)
        for j, x in enumerate((0, 1, 2, 3, 2)): s.put("iring", pluck("qin", pool(c)[min(x, 3)], .3, 5.), i * 8 + 1 + j * 1.5, 1, -.3 + .15 * j, .02)
    s.sing("xiao", "xiao", " | ".join(["3/1 6/1 5/2", "2'/3 1'/1", "6/4", REST, "5/1 1'/1 6/2", "3'/3 2'/1", "1'/4", REST, "6/2 5/1 3/1", "5/4", REST, REST, "3/1 6/1 5/2", "2'/3 3'/1", "5'/3 r/1", "3'/1 2'/1 1'/2", "6/4", REST, "5/2 6/1 1'/1", "2'/3 r/1", "6/1 1'/1 2'/2", "1'/4", REST, REST]), 0, .7)
    for i, b in enumerate((14.5, 30, 41.5, 46, 70.5, 90, 93.5)): m = (86, 83, 81, 88, 86, 93, 81)[i]; s.put("embun", drop(m), b, 1, .45 * (-1) ** i); s.put("embun", drop(m, .22), b + .5, 1, -.45 * (-1) ** i)
    return s, s.render({"xiao": (0, 1.), "alas": (-3, .8, ("hp", 120, .7)), "bas": (-7, .05), "mangkuk": (-8, .6), "iring": (-8, .7), "embun": (-16, 1.2)}, (4.2, 2000), 1.2, target=-18, master=(("pk", 320, .7, -1.5),))

BA1 = f"{MOTIF} | 6/1.5 6/.5 5/.5 6/.5 1'/1 | 5/.5 1'/.5 6/1 3'/1.5 2'/.5 | 2'/1.5 1'/.5 6/2 | {A2.replace(' 2' + chr(39) + '/2', ' 2' + chr(39) + '/1 1' + chr(39) + '/1')}"
BH, BF = "2'/.5 3'/.5 2'/.5 1'/.5 6/1 5/1 | 5/.5 6/.5 3/3", "2'/.5 3'/.5 2'/.5 1'/.5 6/1 5/1 | 6/3 r/1"
BB = "3'/3 2'/.5 1'/.5 | 2'/3 5'/1 | 3'/2 2'/1 1'/1 | 6/4 | 1'/3 2'/.5 3'/.5 | 5'/3 3'/1 | 2'/2 1'/1 2'/1 | 3'/3.5 r/.5"
def m_battle():   # 160 bpm = ganda dari music_day (birama 1,5 dtk; 2 birama tarung = 1 birama jelajah), 64 birama = 96 dtk
    s = Song(160, 64, seed=51); Kx = "Bm Bm G A Em G A F#m".split(); Ky = "Bm Bm G A Em G A Bm".split(); Kz = "G A Bm Bm G A F#m F#m".split(); Kq = "Bm Bm G G Em Em A F#m".split()
    seq = Kx + Ky + Kz + Ky + Kq + Kx + Kz + Ky; at = [i * 32 for i in range(8)]
    P = dict(kind="pipa", orn=.1, trem=2.); t1, t2 = f"{BA1} | {BH}", f"{BA1} | {BF}"
    s.play("pipa", t1, at[0], .85, **P); s.sing("dizi", "dizi", t2, at[1], .85); s.play("pipa", t2, at[1], .7, **P); s.sing("erhu", "erhu", BB, at[2], .85); s.sing("dizi", "dizi", t2, at[3], .9); s.play("pipa", t2, at[3], .8, tr=-12, **P)
    s.play("pipa", " | ".join(["3/.5 6/.5 5/1 2'/2", REST, "3/.5 6/.5 5/1 1'/2", REST, "3/.5 6/.5 5/1 2'/2", "r/2 1'/.5 6/.5 5/.5 3/.5", "5/.5 6/.5 1'/.5 2'/.5 3'/2", "2'/.5 1'/.5 6/.5 5/.5 3/2"]), at[4], .8, **P)
    s.sing("erhu", "erhu", t1, at[5], .85); s.sing("erhu", "erhu", BB, at[6], .9); s.sing("dizi", "dizi", " | ".join(["r/2 5/1 6/1", "6/3 r/1", "r/2 6/1 5/1", "3/4", "r/2 5/1 6/1", "6/3 r/1", "6/2 5/1 6/1", "5/3 r/1"]), at[6], .6, pan=.2)
    s.sing("erhu", "erhu", t2, at[7], .9); s.sing("dizi", "dizi", t2, at[7], .8, pan=.15); s.play("pipa", t2, at[7], .7, tr=-12, **P)
    for i, c in enumerate(seq):   # ostinato 3-3-2 guzheng
        p = pool(c); q = i // 8 == 4
        for j, x in enumerate((0, 1, 2, 0, 1, 3, 1, 2)): s.put("osti", pluck("zheng", p[x], (.62 if j in (0, 3, 6) else .36) * (.7 if q else 1), .55), i * 4 + j * .5, 1, -.3, .004); s.log("osti", i * 4 + j * .5, .5, p[x])
    chords(s, seq[::1], 0, bright=.5, a=.12, r=.5)
    for i, c in enumerate(seq):
        pat = ((0, 4, 0),) if i // 8 == 4 and i % 8 < 6 else ((0, 1.35, 0), (1.5, 1.35, 0), (3, .45, 0), (3.5, .45, 7)); low(s, [c], i * 4, pat, soft=.3)
    D1 = {"dagu": [(0, dagu), (1.5, lambda v: dagu(.7 * v)), (3, lambda v: dagu(.85 * v))], "tgu": [(b, lambda v, g=g: tanggu(g * v)) for b, g in ((.5, .3), (1, .55), (2, .45), (2.5, .6), (3.5, .5))], "brs": [(1, brush), (3, brush)], "hat": [(i / 2, lambda v, i=i: hat(v * (1 if i % 2 else .6), .025)) for i in range(8)]}
    D2 = {**D1, "kick": [(0, kick), (1.5, lambda v: kick(.7 * v)), (2.5, lambda v: kick(.8 * v))], "blk": [(b, lambda v, g=g: block(79, g * v)) for b, g in ((0, .6), (.75, .4), (1.5, .6), (2.25, .4), (3, .6))]}
    fill = [(i / 4, (.35 + .04 * i)) for i in range(16)]
    for sec in range(8):
        if sec == 4: beat(s, 6, at[4], {"dagu": [(0, dagu), (3, lambda v: dagu(.5 * v))], "hat": D1["hat"]}); beat(s, 2, at[4] + 24, D1)
        else: beat(s, 7, at[sec], D1 if sec in (0, 2) else D2); beat(s, 1, at[sec] + 28, {k: v for k, v in D1.items() if k != "tgu"})
        for b, g in fill[8 if sec % 2 == 0 and sec != 4 else 0:]: s.put("tgu", tanggu(g * rng_u(.9, 1.1), 112 if b < 2 else 96), at[sec] + 28 + b, 1, -.2 + .1 * b, .003)
        s.put("simbal", crash(1 if sec in (1, 3, 5, 7) else .7, 2.6), at[sec], 1, 0, 0)
    s.put("simbal", crash(.9, 3.4, 1.8), at[5] - 1.8 / s.spb, 1, 0, 0); s.put("gong", gong(1), at[0]); s.put("gong", gong(1), at[3]); s.put("gong", gong(1), at[7])
    dr = ("dagu", "tgu", "brs", "hat", "kick", "blk", "simbal")
    return s, s.render({"pipa": (0, .35), "dizi": (-1.5, .5, ("hs", 5000, .7, -4)), "erhu": (-1, .5), "osti": (-7, .25), "alas": (-10.5, .5, ("hp", 200, .7), ("pk", 400, .8, -2)), "bas": (-4, .03, ("pk", 90, .9, -2)), "dagu": (-2, .22, ("pk", 60, .8, -2)), "tgu": (-4, .25), "kick": (-7, .05), "brs": (-9, .2), "hat": (-20, .1), "blk": (-17, .3), "simbal": (-17, .4), "gong": (-16, .4)}, (1.4, 3000), .8, target=-16.5, master=(("pk", 110, .7, -2), ("hs", 3500, .6, 2.5)), duck=("dagu", .25, "alas", "bas"), stem=dr)
def m_boss():   # 120 bpm, 48 birama = 96 dtk; motif diperlebar oleh terompet rendah dan koor, akor C (bII) mengancam
    s = Song(120, 48, seed=61); at = [i * 32 for i in range(6)]
    KP, KS = "Bm G Bm F#5 Bm C G F#5".split(), "Bm G Bm F#5 Bm C F#5 Bm".split(); KM = "Em Em Bm Bm C C F#5 F#5".split(); KQ = "Bm Bm C C Bm Bm G F#5".split(); seq = KP + KS + KM + KS + KQ + KS
    BO1 = "3,/1 6,/1 5,/2 | 2/3 1/1 | 6,/4 | 6,/1 5,/1 3,/2 | 5,/1 1/1 6,/2 | 3/3 2/1 | 1/2 2/1 1/1 | 3/3.5 r/.5"; BO2 = "3,/1 6,/1 5,/2 | 2/3 1/1 | 6,/4 | 6,/1 5,/1 3,/2 | 5,/1 1/1 6,/2 | 3/3 2/1 | 3/1 2/1 3,/2 | 6,/3.5 r/.5"
    BM = "6/3 1'/1 | 2'/4 | 3'/2 2'/1 1'/1 | 6/4 | 3'/3 2'/1 | 5'/2 3'/2 | 6/2 5/1 6/1 | 3'/3.5 r/.5"
    JW = " | ".join(["r/4", "r/2 3'/.5 2'/.5 1'/1", "r/2 3/.5 6/.5 5/1", "3/3 r/1", "r/4", "r/2 3'/.5 5'/.5 3'/1", "r/2 6/.5 5/.5 3/1", "6/3 r/1"])   # jawaban pipa/erhu
    for i, t in ((0, BO1), (1, BO2), (3, BO2), (5, BO2)): s.sing("horn", "horn", t, at[i], .85)
    s.play("pipa", JW, at[1], .8, kind="pipa", trem=1., orn=.1); s.sing("erhu", "erhu", BM, at[2], .88); s.sing("erhu", "erhu", JW, at[3], .85); s.sing("erhu", "erhu", BM.replace("6/2 5/1 6/1 | 3'/3.5", "5'/2 3'/2 | 6/3.5").replace("6/3 1'/1 | 2'/4 | 3'/2 2'/1 1'/1 | 6/4", "3'/4 | 2'/4 | 6/2 5/1 6/1 | 5/3 r/1"), at[5], .8)
    s.play("pipa", " | ".join([MOTIF, "6/2 r/2", "3/.5 6/.5 5/1 2'/1 3'/1", "3'/2 r/2", MOTIF, "6/2 5/1 6/1", "1'/.5 2'/.5 3'/1 2'/.5 1'/.5 6/1", "3'/1 5'/1 3'/2"]), at[4], .85, kind="pipa", trem=2.); s.play("pipa", BM, at[2], .5, kind="pipa", tr=-12, trem=1.)
    koor = ((520, 1.), (900, .7), (2600, .15)); chords(s, seq, 0, "koor", .5, .25, .8, form=koor); chords(s, seq, 0, "alas", .5, .2, .6)
    for i, c in enumerate(seq):
        r = CH[c][0]; r2 = r + 12 if r < 42 else r; q = i // 8 == 4 and i % 8 < 4
        for j, x in enumerate((0, 0, 12, 0, 7, 0, 12, 7)): s.put("osti", pluck("pipa", r2 + x, (.75 if j in (0, 3, 6) else .42) * (.7 if q else 1), .5), i * 4 + j * .5, 1, .25, .004); s.log("osti", i * 4 + j * .5, .5, r2 + x)
        low(s, [c], i * 4, ((0, 4, 0),) if q else ((0, 1.4, 0), (1.5, 1.4, 0), (3, .9, 0)), soft=.4)
    BT = {"dagu": [(0, dagu), (.75, lambda v: dagu(.45 * v)), (1.5, lambda v: dagu(.75 * v)), (3, lambda v: dagu(.8 * v))], "tgu": [(b, lambda v, g=g: tanggu(g * v, 92)) for b, g in ((1, .7), (2, .5), (2.25, .35), (2.5, .5), (3.5, .6), (3.75, .4))], "blk": [(b, lambda v: block(71, v)) for b in (1, 3)], "hat": [(i / 2, lambda v, i=i: hat(v * (.6 if i % 2 else 1), .03)) for i in range(8)]}
    for sec in range(6):
        if sec == 4: beat(s, 4, at[4], {"dagu": [(0, dagu), (2, lambda v: dagu(.6 * v))]}); beat(s, 3, at[4] + 16, BT)
        else: beat(s, 7, at[sec], {k: v for k, v in BT.items() if sec or k != "hat"})
        for i in range(12): s.put("tgu", tanggu((.4 + .045 * i) * rng_u(.9, 1.1), 92), at[sec] + 28 + i / 3, 1, 0, .003)
        s.put("dagu", dagu(1), at[sec] + 28); s.put("gong", gong(1 if sec % 2 == 0 else .6, 61), at[sec]); s.put("simbal", crash(.9, 3), at[sec], 1, 0, 0)
    s.put("simbal", crash(1, 4.5, 2.4), at[5] - 2.4 / s.spb, 1, 0, 0)
    return s, s.render({"horn": (0, .5), "erhu": (0, .6), "pipa": (-1, .4), "koor": (-5, .8, ("hp", 180, .7)), "alas": (-8, .5, ("hp", 150, .7), ("pk", 350, .8, -2)), "osti": (-7, .2), "bas": (-4, .03), "dagu": (-1.5, .25, ("pk", 60, .8, -2)), "tgu": (-5, .3), "blk": (-16, .4), "hat": (-21, .1), "simbal": (-16, .4), "gong": (-12, .4)}, (2.1, 2700), .9, target=-16.5, master=(("pk", 300, .7, -1.5), ("hs", 3000, .6, 3)), duck=("dagu", .25, "alas", "bas", "koor"))

# ---------- potongan pendek ----------
def m_breakthrough():   # 100 bpm: motif naik lalu mekar ke D
    s = Song(100, 4, False, 4., 71)
    s.gliss("guzheng", 50, 86, 0, 1.4, .6); s.play("guzheng", "r/1.5 3/.25 6/.25 5/.5 2'/1 3'/.5 | 5'/3 r/1", 0, .85, octv=.5); s.sing("dizi", "dizi", "r/2 r/.5 6/.5 1'/.5 3'/.5 | 5'/4 ", 0, .8)
    for c, b, d in (("G", 0, 1.8), ("A", 2, 1.8), ("D", 4, 7)): s.put("alas", pad(CH[c][1] + (74,), d * s.spb, .15, 2.5, .5), b, 1, 0, 0); s.put("bas", bass(CH[c][0], .9, d * s.spb, 2.), b, 1, 0, 0); [s.log("alas", b, d, m) for m in CH[c][1]]
    s.put("drum", crash(1, 4.5, 2.2), 0.3, 1, 0, 0); s.put("drum", dagu(1), 4, 1, 0, 0); s.put("gong", gong(1), 4, 1, 0, 0); s.put("mangkuk", bowl(74, .7, 6, .01), 4)
    for i, b in enumerate((5, 5.5, 6, 6.75, 7.5)): s.put("guzheng", pluck("zheng", (81, 78, 76, 74, 69)[i], .35), b, 1, .3)
    return s, s.render({"guzheng": (0, .6), "dizi": (-2, .8, ("hs", 5000, .7, -3)), "alas": (-5, .7), "bas": (-5, .05), "drum": (-9, .5), "gong": (-10, .5), "mangkuk": (-9, .6)}, (2.8, 3000), target=-16.5)
def m_victory():
    s = Song(112, 3, False, 3., 72)
    s.play("pipa", "3/.5 6/.5 5/.5 2'/.5 r/.5 1'/.5 2'/.5 3'/.5 | 5'/3 r/1", 0, .85, kind="pipa", trem=3.); s.sing("dizi", "dizi", "3/.5 6/.5 5/.5 2'/.5 r/.5 1'/.5 2'/.5 3'/.5 | 5'/3.5 r/.5", 0, .8); s.play("guzheng", "r/4 | 1/.25 5/.25 1'/.25 3'/.25 5'/2 r/1", 0, .7)
    for c, b, d in (("G", 0, 1.9), ("A", 2, 1.9), ("D", 4, 4)): s.put("alas", pad(CH[c][1], d * s.spb, .08, 1.6, .5), b, 1, 0, 0); s.put("bas", bass(CH[c][0], .9, d * s.spb), b, 1, 0, 0); [s.log("alas", b, d, m) for m in CH[c][1]]
    for b, g in ((0, .8), (.5, .4), (1, .5), (2, .7), (2.5, .5), (3, .6), (3.25, .6), (3.5, .7), (3.75, .8), (4, 1)): s.put("drum", tanggu(g) if b < 4 else dagu(1), b, 1, 0, .003)
    s.put("simbal", crash(.9, 3), 4, 1, 0, 0)
    return s, s.render({"pipa": (0, .5), "dizi": (-2, .6, ("hs", 5000, .7, -3)), "guzheng": (-3, .6), "alas": (-6, .6), "bas": (-5, .05), "drum": (-5, .3), "simbal": (-12, .5)}, (2., 3000), target=-16.5)
def m_defeat():
    s = Song(60, 3, False, 4., 73); s.sing("xiao", "xiao", "3/.5 6/.5 5/1 2/1.5 1/.5 | 6,/4", 0, .75); s.play("guzheng", "r/4 | r/1 3/.5 1/.5 6,/2", 0, .5, orn=1.)
    for c, b, d in (("Em", 0, 3.8), ("Bm", 4, 5)): s.put("alas", pad(CH[c][1], d, .8, 2.6, .15), b, 1, 0, 0); s.put("bas", bass(CH[c][0], .7, d, 2.), b, 1, 0, 0); [s.log("alas", b, d, m) for m in CH[c][1]]
    s.put("gong", gong(.8, 61), 0, 1, 0, 0); s.put("embun", drop(83), 7.5, 1, .3); s.put("embun", drop(83, .25), 8.2, 1, -.3)
    return s, s.render({"xiao": (0, .9), "guzheng": (-4, .7), "alas": (-5, .8), "bas": (-7, .05), "gong": (-10, .5), "embun": (-14, 1.2)}, (3.4, 2200), target=-18)
def m_ending():   # 72 bpm, 18 birama: tema utuh lalu pulang ke D
    s = Song(72, 18, False, 6., 74); K = "G A F#m Bm G A Em D".split(); K2 = "G A F#m Bm G A Em A D D".split(); al = K + K2
    s.play("guzheng", f"{A1} | {A2} | {FULL}", 0, .72, octv=.5, orn=.5); s.sing("dizi", "dizi", f"{A1} | {A2} | 3'/.5 2'/.5 6/1 1'/2 | 2'/4 | 1'/4 | r/4", 32, .85); s.sing("erhu", "erhu", KONTRA.rsplit("|", 1)[0] + "| 5,/2 6,/2 | 1/4 | 1/3 r/1", 32, .7, pan=-.2)
    s.play("guzheng", f"{A1} | {A2} | 3'/.5 2'/.5 6/1 1'/2 | 2'/4 | 3/.5 6/.5 5/1 2'/2 | 1'/4", 32, .65, octv=.5)
    chords(s, al, 0, bright=.35, a=1.2, r=2.2); low(s, al, 0, ((0, 4, 0),)); arp(s, K, 0, (0, 1, 2, None, 3, None, 4, None), v=.35, pan=-.25); arp(s, K2[:-1], 32, (0, 1, 2, 3, 4, 3, 2, 1), v=.42, pan=-.25)
    beat(s, 8, 32, {"dagu": [(0, lambda v: dagu(.8 * v)), (2.5, lambda v: dagu(.4 * v))], "shk": SOFT["shk"]}); s.put("dagu", dagu(1), 64); s.put("simbal", crash(.9, 5, 2.6), 32 - 2.6 / s.spb, 1, 0, 0); s.put("simbal", crash(.9, 5, 2.6), 64 - 2.6 / s.spb, 1, 0, 0); s.put("gong", gong(1), 64); s.gliss("guzheng", 57, 86, 30.4, 1.5, .4)
    for b, m in ((68, 86), (70, 83), (71.5, 86)): s.put("embun", drop(m), b, 1, .3)
    return s, s.render({"guzheng": (0, .5), "dizi": (-1, .8, ("hs", 5000, .7, -3)), "erhu": (-3, .8), "alas": (-9.5, .7, ("hp", 160, .7)), "iring": (-9, .5), "bas": (-7, .08), "dagu": (-10, .35), "shk": (-23, .3), "simbal": (-18, .6), "gong": (-14, .5), "embun": (-17, 1.)}, (3., 3000), master=(("pk", 320, .7, -2), ("hs", 3500, .6, 2.5)))

SONGS = {"music_title": m_title, "music_day": m_day, "music_night": m_night, "music_battle": m_battle, "music_boss": m_boss, "music_meditate": m_meditate}
STING = {"stinger_breakthrough_major": m_breakthrough, "stinger_victory": m_victory, "stinger_defeat": m_defeat, "stinger_ending": m_ending}
if __name__ == "__main__":
    for n, f in {**SONGS, **STING}.items():
        if sys.argv[1:] and n not in sys.argv[1:]: continue
        s, y = f(); symbolic(n, s)
        if isinstance(y, tuple): y, st = y; save(n + "_drums", st)
        save(n, y, n in SONGS); sys.stdout.flush()
