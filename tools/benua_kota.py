"""Bangunan kota (b_k_*) dan gedung utama markas (b_m_*) benua Nine Provinces.
python tools/benua_kota.py [--lihat lembar.png] [awalan ...]   -> gambar depan, miring, dan rupa tiap provinsi (b_k_<nama>_<tema>.png)
python tools/make_iso.py b_k_ b_m_                             -> sama untuk rupa dasar, sekaligus mendaftarkannya di logic/iso.gd
Model memakai ramp k_*: satu bentuk, warna genteng, dinding, tiang, batu, dan kain berganti menurut provinsi. Ukuran gambarnya sama,
jadi rupa provinsi tidak perlu baris sendiri di iso.gd. Tapak sama dengan TAPAK di game/world/situs.gd."""
import numpy as np
import benua_sekte as S
from benua_sekte import Seni, TAU, air, kuali, lapak, pasir, tanah
from make_iso import R, TEDUH, acak, balok, dinding, hx, papan, plakat, polos, ubin

R["netral"] = hx("44465a 72758a 9fa2b2 c6c8d2 e2e4ea ffffff")      # kain abu muda: diwarnai modulate menurut faksi
R["besi"] = hx("14151f 262a38 3d4456 5a647a 8490a4 bcc8d2")
R["tulang"] = hx("4e3c46 806c6a b0a088 d8cba8 f2e8cc fffcec")
R["kelopak"] = hx("7a2c60 b04c84 dc7ca8 f4a8c4 fdd4de ffffff")
R["ungu_gelap"] = hx("120c22 22163c 38245e 543888 7e5cb4 b89ade")
R["bara"] = hx("5a1020 a01c1c e04a1c fb8a20 ffc848 fff4b8")

# ---------- rupa provinsi ----------
RUPA = {
    "": dict(atap="roof", atap2="biru", dinding="plaster", tiang="redwood", batu="path", kain="biru", kain2="cloth_r", jerami="jerami", ujung="gold", pohon="forest"),      # Cloudrest
    "gunung": dict(atap="arang", atap2=hx("34141c 602a24 94482a be6c34 de9a56 f4cc92"), dinding=hx("44404a 6c6664 968c80 bcb09a d8ccb0 efe6cc"), tiang="bark", batu="stone", kain="bata", kain2="arang", ujung="perunggu", pohon="pine"),
    "salju": dict(atap=hx("56699c 8ba0ca b9cce6 dfeaf6 f3f9fd ffffff"), atap2=hx("24447c 5b86b8 a9c8e2 dcebf7 f3fafd ffffff"), dinding=hx("38283a 5a4048 845f58 a9826c c9a688 e6ccac"), tiang="blue", batu="stone", kain="teal", kain2="blue", jerami="snow", ujung="metal", pohon="pine"),
    "bintang": dict(atap="ungu", atap2=hx("1a1846 2c2a6c 454498 6663be 9896dc d4d2f8"), dinding=hx("58507c 867ca6 aea4c6 d0c8e0 e9e4f4 fffaff"), tiang="nila", batu=hx("2a2a52 444676 646a9a 8a92b8 b2bad4 dce2ee"), kain="gold", kain2="ungu", jerami="ungu", pohon="purple"),
    "pasir": dict(atap=hx("5a322e 8c5240 b8784e d89e62 eec486 fbe8b8"), atap2="teal", dinding=hx("6c4840 986c54 be9270 deb88c f1d8ae fdf0d2"), tiang="teal", batu="pasir", kain="cloth_r", kain2="teal", pohon="bamboo"),
    "padang": dict(atap="bata", atap2=hx("6a2e1c a05a1c d08c28 edb840 fbdc6c fff6b8"), dinding="plaster", tiang="redwood", batu=hx("58443e 846a5a ac8f74 cdb396 e4d0b2 f8edd4"), kain="gold", kain2="cloth_r", pohon="gold"),
    "rimba": dict(atap="jerami", atap2=hx("1a2a1c 2c4828 446a34 628e3e 8eb252 c4dc84"), dinding=hx("2e2a26 4c4434 6e6246 90825a b0a478 d4caa2"), tiang="wood", batu=hx("1c2a2c 30443f 4c6456 6c846c 94a888 c4d2ac"), kain="teh", kain2="bata", ujung="tulang", pohon="forest"),
    "api": dict(atap=hx("181018 2c1e28 443038 60464e 82646a b09298"), atap2=hx("2c0a1a 56122a 8c1e2a bc3a2c e06a3c f8b070"), dinding=hx("30222a 523c42 785a5a 9c7a72 bc9e90 dcc6b2"), tiang=hx("1a0c14 34141c 561c22 7c2c28 a84a34 d88458"), batu=hx("1c1624 30283a 4a4052 685c6e 8c8090 b8aeb8"), kain="merah", kain2="bara", jerami="lumpur", ujung="bara", pohon="cloth_r"),
    "bambu": dict(atap=hx("1c2836 2e3e50 46586a 64768a 8c9ca8 bcc8cc"), atap2="giok", dinding=hx("607078 8ea0a2 bccac6 dfe8e0 f3f7f0 ffffff"), tiang="wood", batu=hx("364244 586a6a 84958c aebcac d2dcc8 f8faea"), kain="giok", kain2="peach", jerami="jerami", ujung="metal", pohon="bamboo"),
}
def pakai(tema):
    for k, v in {**RUPA[""], **RUPA[tema]}.items(): R["k_" + k] = R[v] if isinstance(v, str) else v
pakai("")


def lumut(ramp, banyak=.62, f=None):
    """Bahan apa saja yang mulai ditumbuhi: bercak hijau, lebih rapat di kaki."""
    f = f or balok(ramp, 10, 5)
    def g(a, b, w, h):
        c, m = f(a, b, w, h); q = acak(a // 4 + 17, b // 3 + 5) * .6 + acak(a // 2, b // 2 + 9) * .4 - np.asarray(b) / max(h, 1) * .12
        return np.where((q > banyak)[..., None], R["k_pohon"][np.where(acak(a, b) > .5, 3, 2)], c), m
    return g

def retak(tinggi, mat):
    """Dinding yang puncaknya patah menurut tinggi(a)."""
    return lambda a, b, w, h: (mat(a, b, w, h)[0], b < tinggi(a))


class Kota(Seni):
    def __init__(s, w, d, ky=.6, naik=4):
        super().__init__(w, d, 2, ky); s.tiang, s.batu, s.ujung, s.naik, s.zd = "k_tiang", "k_batu", "k_ujung", naik, 6

    def ruang(s, *a, **k):
        k.setdefault("kulit", "k_dinding"); super().ruang(*a, **k)

    def busur_api(s, x, y, z, r, h, ramp="bara"):
        """Lidah api: inti terang di bawah, ujung meliuk merah."""
        for i, (a, b, q) in enumerate(((0, 0, 1), (-.6, .15, .62), (.6, .15, .72), (.15, .5, .5))):
            t, v = np.meshgrid(np.linspace(0, TAU, max(30, int(r * 12))), np.arange(0, 1, .35 / (h * q))); w = r * .62 * q ** .5 * np.sin(np.clip(v * .8 + .2, 0, 1) * np.pi) ** .8
            liuk = np.sin(v * 5.5 + i * 2.1) * r * .24 * v; k = np.clip(np.round(5.2 - v * 3.4 + 1.1 * np.sin(t * 2 + v * 7 + i)), 1, 5).astype(int)
            s.add(x + a * r + liuk + w * np.cos(t), y + b * r + w * np.sin(t), z + v * h * q, R[ramp][k])
        s.cahaya(x, y, z + h * .4, 80)

    def bola(s, cx, cy, cz, r, ramp, tinggi=1.0, geser=0):      # bola besar butuh titik lebih rapat
        if r < 7: return super().bola(cx, cy, cz, r, ramp, tinggi, geser)
        t, u = np.meshgrid(np.linspace(0, TAU, int(r * 18)), np.linspace(-1.5, 1.5, int(r * 9))); nx, ny, nz = np.cos(t) * np.cos(u), np.sin(t) * np.cos(u), np.sin(u)
        s.add(cx + r * nx, cy + r * ny, cz + r * tinggi * nz, R[ramp][np.clip(np.round(2.8 + geser + 2.2 * (-.35 * nx + .45 * ny + .7 * nz)), 1, 5).astype(int)])

    def acak2(s, x0, x1, y0, y1): return S.ACAK.uniform(x0, x1), S.ACAK.uniform(y0, y1)

    def gerigi(s, x0, x1, y0, y1, z, mat, t=5, lb=5, jeda=9):
        for a in np.arange(x0, x1 - lb + .1, jeda): s.kotak(a, a + lb, y0, y1, z, z + t, mat)

    def balik(s, w, d):
        """Bangunan yang sama menghadap timur: x dan y ditukar, sisi terang dan teduh ikut bertukar."""
        depan = {i for i, q in enumerate(s.p) if len(q) and np.ptp(q[:, 1]) < .01}
        for i, q in enumerate(s.p):
            q = q.copy(); q[:, 0], q[:, 1] = s.p[i][:, 1] + d * 8, s.p[i][:, 0] - w * 8
            q[:, 3:] = np.clip(q[:, 3:] * (TEDUH if i in depan else 1 / TEDUH if i in s.sisi else 1), 0, 255); s.p[i] = q
        s.sisi = depan; s.paruh = []; s.l3 = [(y + d * 8, x - w * 8, z, r) for x, y, z, r in s.l3]; s.lebar = d * 16 + (24 if d < 2 else 8)
        return s

    def perahu(s, cx, cy, L, z, ramp="bark", layar="k_kain", tinggi=40):
        a, b = np.meshgrid(np.arange(-L, L, .35), np.linspace(-1, 1, 60)); q = a / L; lb = L * .3 * np.sqrt(np.clip(1 - np.abs(q) ** 3, 0, 1)); top = 9 + 9 * np.abs(q) ** 2.6
        for v in np.arange(0, 1.001, .04): s.add(cx + a, cy + b * lb * np.sqrt(v * .95 + .05), z + top * v, R[ramp][3 - int(v * 5) % 2], np.abs(b) > .88)
        s.add(cx + a, cy + b * lb, z + 6, R["wood"][np.where(np.floor(b * lb) % 4 == 0, 2, 4)]); s.add(cx + a, cy + b * lb, z + top, R["wood"][5], np.abs(b) > .93)
        s.tabung(cx - 2, cy, 1.3, z + 6, z + tinggi, "wood"); n = L * .45
        s.selatan(cx - n, cx + n, cy + 1.5, z + 15, z + tinggi - 2, lambda a, b, w, h: (np.where((b % 8 < 1)[..., None], R["wood"][2], R[layar][np.where(b % 8 > 5, 3, 4)]), a > (b / h) ** 2 * w * .35))


# ================================================================ kota
def gerbang():
    """Lorong terbuka selebar empat petak; hanya dua menara tepinya yang padat."""
    s = Kota(6, 1); m = balok("k_batu", 9, 5)
    for a in (-40.5, 40.5):
        s.kotak(a - 7, a + 7, -16, 0, 0, 5, balok("k_batu", 7, 5)); s.kotak(a - 6, a + 6, -15, -1, 5, 45, m); s.kain(a - 3.5, a + 3.5, -.4, 16, 36, "netral", .9); s.cincin(a, .4, 28, 2.2, 1, "gold")
    s.kotak(-35, 35, -13, -3, 40, 47, lambda a, b, w, h: (R["k_tiang"][np.where((b == 0) | (b >= h - 1), 1, np.where(a % 10 < 3, 4, 3))], None))
    for a in (-1, 1):      # penyangga siku
        for q in range(9): s.kotak(a * (34 - q) - .6, a * (34 - q) + .6, -10, -6, 31 + q, 41, polos("k_tiang", 3))
    s.kotak(-47, 47, -16, 0, 45, 48, polos("k_batu", 4)); s.ruang(-37, 37, -13, -4, 48, 13, "wwpww", "w"); s.genteng(-48, 48, -20, 4, 59, 9, "k_atap2", 10)
    s.ruang(-20, 20, -12, -5, 65, 9, "www", "w"); s.genteng(-29, 29, -19, 3, 72, 13, "k_atap2", 10)
    plakat(s, 0, -2, 33, 26, 11)
    for a in (-22, 22): s.lentera(a, -1, 31)
    return s

def tembok():
    s = Kota(4, 1); s.lebar = 64; m = balok("k_batu", 11, 5)
    s.kotak(-32, 32, -14, -2, 0, 26, m, ubin("k_batu")); s.selatan(-32, 32, -1.7, 21, 23, polos("k_batu", 5)); s.selatan(-32, 32, -1.6, 0, 4, polos("k_batu", 2))
    s.gerigi(-23, 32, -5, -2, 26, m, 6, 6, 10); s.gerigi(-23, 32, -14, -12, 26, m, 5, 6, 10)
    s.kotak(-32, -24, -16, 0, 0, 31, balok("k_batu", 8, 5)); s.kotak(-32, -23.4, -16, .6, 31, 34, polos("k_batu", 4), polos("k_batu", 5))
    s.kain(0, 9, -1, 7, 21, "netral", .8)
    return s

def menara():
    s = Kota(3, 2); cy = -16; H = 52
    s.kotak(-17, 17, -32, 0, 0, 6, balok("k_batu", 9, 5))
    for i in range(H - 6):
        u = 14.5 - i * .07; f = lambda a, b, w, h, i=i: (balok("k_batu", 9, 5)(a, b + i, w, 99)[0], None)
        s.selatan(-u, u, cy + u, 6 + i, 7 + i, f); s.timur(u, cy - u, cy + u, 6 + i, 7 + i, f)
    s.selatan(-4.5, 4.5, -.8, 6, 21, dinding("d", tiang="k_tiang", bawah="k_tiang")); s.kain(-4, 4, -1.6, 28, 46, "netral", .9)
    for q in (30,): s.timur(13.4, cy - 2, cy + 2, q, q + 8, polos("gold", 4)); s.cahaya(12, cy, q, 36)
    s.kotak(-17, 17, cy - 16, cy + 16, H, H + 3, papan("wood")); s.pagar(-17, 17, cy - 16, cy + 16, H + 3, s.tiang, 7)
    for a in (-13, 13):
        for b in (-12, 12): s.tabung(a, cy + b, 1.3, H + 3, H + 22, s.tiang)
    s.ruang(-9, 9, cy - 9, cy + 7, H + 3, 18, "w", "w"); s.genteng(-22, 22, cy - 20, cy + 20, H + 20, 20, "k_atap2"); s.lentera(0, cy + 14, H + 13)
    return s

def rumah():
    s = Kota(5, 3); z, _ = s.alas(5, tg=9, tepi=8)
    s.ruang(-33, 33, -43, -17, z, 26, "wdw", "ww")
    for a in (-34, -11, 11, 34): s.tabung(a, -11, 1.4, z, z + 24, s.tiang)
    s.genteng(-39, 39, -47, -7, z + 23, 21, "k_atap", 15)
    s.kotak(17, 23, -34, -28, z + 32, z + 53, balok("k_batu", 5, 4), polos("k_batu", 1))      # cerobong
    s.bangku(-24, -11, z, 11); s.guci(29, -3, 0, 3, 8, "teal"); s.guci(35, -4, 0, 2.4, 6, "volcano")
    for q in range(3): s.garis((-37 + q * 3.4, -2, 1.5), (-37 + q * 3.4, -7, 1.5), "wood", 4, 3)
    s.garis((-35, -2, 4.5), (-35, -7, 4.5), "wood", 5, 3); s.rumpun(17, -4, 0, 7, "k_pohon", 9); s.lentera(8, -9, z + 14)
    return s

def rumah2():
    s = Kota(4, 3); z, _ = s.alas(5, tg=8, tepi=9)
    s.susun(24, -43, -17, z, [25, 15], "k_atap", ["dw", "www"], "w", sx=4, sy=2, ha=10, hp=19, lb=6)
    s.kotak(-31, -14, -8.6, -7, z, z + 7, lambda a, b, w, h: (R["wood"][np.where(b >= h - 1, 5, 3)], (a % 4 < 3)))
    s.pohon(24, -5, 21, 6.5, "k_pohon"); s.lentera(-3, -11, z + 14)
    s.garis((-29, -10, z), (-29, -10, z + 19), "wood", 4, 1.2); s.garis((-29, -10, z + 17), (-14, -10, z + 17), "jerami", 4, .6); s.kain(-27, -22, -9.6, z + 9, z + 17, "k_kain", 1); s.kain(-21, -17, -9.6, z + 11, z + 17, "k_kain2", 1)      # jemuran
    return s

def toko():
    s = Kota(5, 3); z, _ = s.alas(5, tg=0, tepi=5)
    s.ruang(-34, 34, -44, -18, z, 25, "odo", "ww"); s.genteng(-39, 39, -47, -14, z + 23, 9, "k_atap", 12)
    s.ruang(-26, 26, -42, -20, z + 27, 14, "wwww", "ww"); s.pagar(-29, 29, -44, -17, z + 28, s.tiang, 5); s.genteng(-33, 33, -47, -14, z + 40, 19, "k_atap", 14)
    for x, r, isi in ((-22, "k_kain", ("cloth_r", "gold", "teal")), (22, "k_kain2", ("gold", "peach", "bamboo"))): lapak(s, x, -4, 25, 12, z, r, isi, 21)
    s.kotak(-4, 0, -5.4, -4, 0, 44, polos("wood", 3), polos("gold", 4)); s.selatan(-6.4, 3, -3.6, 15, 41, lambda a, b, w, h: (np.where(((a < 1) | (a >= w - 1) | (b < 1) | (b >= h - 1))[..., None], R["gold"][4], np.where(((b % 7 > 1) & (b % 7 < 6) & (a > 2) & (a < 7) & ((a * 2 + b) % 3 > 0))[..., None], R["gold"][5], R["cloth_r"][2])), None))      # papan nama tegak
    s.lentera(9, -12, z + 14); s.peti(-37, -1, 0, 6, 4, 5); s.tong(37, -2.6, 0, 2.6, 6, "gold")
    return s

def kedai():
    s = Kota(5, 3); z, _ = s.alas(4, tg=0, tepi=3)
    s.ruang(-34, 34, -45, -26, z, 24, "wdwp", "w", tiang="wood", bawah="wood")
    s.genteng(-39, 39, -47, -13, z + 24, 20, "k_jerami", 15, gaya="jerami")
    for a in (-34, -11, 11, 34): s.tabung(a, -17, 1.4, z, z + 24, "wood")
    s.kain(-34, 34, -15, z + 18, z + 24, "k_kain", .45); 
    for x in (-23, 3): s.meja(x, -7, z, 13, 8, 6); s.putar(x, -11, z + 6, [(0, 1.4), (1.6, 2), (3, .8)], "volcano"); s.bola(x + 4, -9, z + 6.6, .9, "white"); s.bola(x - 4, -9, z + 6.6, .9, "white"); s.bangku(x, -2.6, z, 12)
    s.kotak(20, 34, -13, -5, z, z + 8, balok("k_batu", 5, 4)); s.putar(27, -9, z + 8, [(0, 4), (4, 5), (5, 5)], "metal"); s.cakram(27, -9, z + 13.4, 4, "padi", 4); s.selatan(24, 30, -4.6, z + 1, z + 6, polos("fire", 4)); s.cahaya(27, -4, z + 6, 50)
    for a, c in ((-36, 0), (-31, 0), (-33.5, 5.6)): s.guci(a, -20, c + z, 2.6, 7, "volcano")
    s.tabung(37, -3, 1.2, 0, 46, "wood"); s.garis((28, -3, 44), (38, -3, 44), "wood", 4, 1.2); s.kain(28, 36, -2.6, 23, 43, "k_kain2", .8, 4); s.cincin(32, -1.6, 33, 2.4, 1.2, "gold"); s.lentera(-23, -14, z + 14); s.lentera(23, -14, z + 16)
    return s

def lapak1():
    s = Kota(3, 1); lapak(s, 0, -1, 44, 14, 0, "k_kain", ("cloth_r", "gold", "bamboo", "peach"), 25); s.karung(-20, 0, 0, 3); s.lentera(17, 2, 15)
    return s

def lapak2():
    s = Kota(3, 1); s.kotak(-22, 14, -13, -1, 0, 1, polos("k_kain2", 3), lambda a, b, w, h: (R["k_kain2"][np.where((a < 2) | (b < 2) | (a >= w - 2) | (b >= h - 2), 5, 3)], None))
    s.tabung(-6, -8, 1, 0, 31, "wood"); s.kerucut(-6, -8, 17, 27, 9, "k_kain2", 10, 0, False); s.bola(-6, -8, 37, 1.6, "gold")
    for i, (a, c) in enumerate(((-18, "teal"), (-11, "volcano"), (0, "gold"), (7, "cloth_r"))): s.guci(a, -4 - (i % 2) * 4, 1, 2.4, 6 + i % 2 * 2, c, None)
    s.kotak(13, 23, -13, -4, 5, 11, papan("wood"), polos("wood", 2))      # gerobak
    for i in range(5): s.bola(15 + i % 3 * 3.2, -10 + i // 3 * 3.4, 12, 1.9, ("peach", "fire", "bamboo")[i % 3])
    s.cincin(18, -3, 4.5, 3.6, 1.6, "wood"); s.garis((18, -3, 1), (18, -3, 8), "wood", 4, .8); s.garis((14.6, -3, 4.5), (21.4, -3, 4.5), "wood", 4, .8)
    return s

def kuil():
    s = Kota(7, 4, naik=6); z = 10
    s.kotak(-55, 55, -63, -17, 0, 5, balok("k_batu", 11, 5), ubin("k_batu")); s.kotak(-50, 50, -61, -20, 5, z, balok("k_batu", 11, 5), ubin("k_batu")); s.undak(-10, 10, -17, z); s.pagar(-50, -14, -61, -20, z, "k_batu", 5, "s"); s.pagar(14, 50, -61, -20, z, "k_batu", 5)
    s.susun(42, -58, -29, z, [30, 15, 12], "k_atap2", ["wwdww", "wwww", "ww"], sx=12, sy=3, ha=13, hp=24, lb=7)
    for a in (-42, -25, 25, 42): s.tabung(a, -25, 1.8, z, z + 30, s.tiang)
    s.putar(0, -43.5, 106, [(0, 4), (4, 2), (7, 3.4), (10, 1.6), (13, 2.4), (22, .4)], "gold")
    kuali(s, -28, -6, 0, .75, "perunggu", "fire")
    for a in (-1.5, 1.5): s.garis((-28 + a, -6, 13), (-28 + a, -6, 22), "cloth_r", 3, .8)
    s.lampu_batu(22, -6); s.lampu_batu(48, -6); s.lampu_batu(-49, -6)
    s.pohon(38, -9, 20, 7, "k_pohon"); s.lentera(-14, -24, z + 20); s.lentera(14, -24, z + 20); plakat(s, 0, -22, z + 30, 20, 9)
    return s

def paviliun():
    s = Kota(4, 3); cy = -24; b = "k_batu"
    s.putar(0, cy, 0, [(0, 23), (5, 23)], b, lambda c, t, z, k: np.where(((np.floor(t * 9) % 2 == 0) & (z > 2) | (z > 4.2))[..., None], R[b][np.clip(k + 1, 0, 5)], c)); s.undak(-6, 6, cy + 22, 5, b)
    P = [(19 * np.cos(a), cy + 19 * np.sin(a)) for a in np.arange(6) / 6 * TAU + TAU / 12]
    for x, y in P: s.tabung(x, y, 1.5, 5, 33, s.tiang)
    for i, (x, y) in enumerate(P):
        if i != 1: u, v = P[(i + 1) % 6]; s.garis((x, y, 11), (u, v, 11), s.tiang, 4, 1.4); s.garis((x, y, 8), (u, v, 8), s.tiang, 3, 1)
    s.putar(0, cy, 5, [(0, 2), (4, 1.6), (5, 6), (6, 6)], b); s.putar(0, cy, 11, [(0, 1.4), (1.6, 2), (3, .8)], "teal")
    s.kerucut(0, cy, 27, 31, 15, "k_atap2", 24, 3, False); s.putar(0, cy, 40, [(0, 12), (7, 12)], s.tiang); s.kerucut(0, cy, 18, 46, 17, "k_atap2", 18, 3); s.lentera(0, cy + 20, 24)
    return s

def balai():
    s = Kota(7, 4, naik=6); z, _ = s.alas(8, tg=22, tepi=14)
    s.susun(47, -59, -26, z, [32, 16], "k_atap2", ["wwdww", "wwwww"], sx=11, sy=4, ha=15, hp=26, lb=8)
    for a in np.linspace(-49, 49, 6): s.tabung(a, -19, 1.9, z, z + 31, s.tiang)
    plakat(s, 0, -17.6, z + 30, 26, 10)
    for a in (-30, 30): s.kain(a - 5, a + 5, -16.6, z + 8, z + 30, "netral", .8); s.cincin(a, -15.6, z + 20, 2.8, 1.2, "gold")
    for q in np.arange(-3, 3.1, .6): s.cincin(-45, -7 + q, 13, 4.2, 8.4, "cloth_r", hias=lambda th, u, k: np.minimum(k, 3) + (np.sin(th * 16) > .8))      # genderang pengaduan
    s.cincin(-45, -3.4, 13, 3.2, 6.6, "plaster"); [s.garis((-45 + a, -6, 0), (-45 + a * .5, -7, 9), "wood", 3, 1.6) for a in (-7, 7)]
    s.kotak(36, 38, -5, -4, 0, 21, polos("wood", 3)); s.kotak(51, 53, -5, -4, 0, 21, polos("wood", 3)); s.selatan(37, 52, -3.6, 7, 21, S.kertas_tempel); s.atap(33, 56, -10, 1, 20, 5, 5, "k_atap", 1, ujung=None)      # papan maklumat
    for a in (-17, 17): s.kotak(a - 4, a + 4, -10, -2, 0, 4, polos("k_batu", 4)); s.karang(a, -6, 3.4, 4, "k_batu", 1); s.bola(a, -5, 9, 2.6, "k_batu")
    for a in (-14, 14): s.lentera(a, -15, z + 20)
    return s

def gudang():
    s = Kota(5, 3)
    for a in (-30, -10, 10, 30):
        for b in (-42, -14): s.kotak(a - 2.4, a + 2.4, b - 2, b + 2, 0, 7, polos("k_batu", 3))
    s.kotak(-37, 37, -46, -10, 7, 10, papan("wood")); s.ruang(-34, 34, -43, -14, 10, 26, "pp", "p", kulit="wood", tiang="bark", bawah="bark", terang=False)
    s.selatan(-11, 11, -13.4, 10, 31, lambda a, b, w, h: (np.where(((a < 1) | (a >= w - 1) | (b >= h - 1) | (np.abs(a - w / 2) < 1))[..., None], R["bark"][1], R["k_tiang"][np.where((b % 9 < 1) | (np.abs((a % 11) - (b % 11)) < 1), 5, 3)]), None)); s.bola(0, -12.6, 20, 2, "gold")
    s.pelana(-39, 39, -47, -8, 34, 23, "k_atap", kulit="k_dinding"); [s.kain(a - 3, a + 3, -12.6, 16, 31, "netral", .9) for a in (-22, 22)]
    s.undak(-7, 7, -10, 9, "path"); s.karung(-32, -4, 0, 3.6); s.karung(-25, -3, 0, 3.4); s.karung(-28.5, -4, 5, 3.2); s.peti(28, -2, 0, 12, 7, 8); s.peti(28, -3, 8, 8, 5, 6, "redwood"); s.tong(18, -4, 0, 3, 7, "padi")
    return s

def istana():
    s = Kota(14, 6, .55, naik=8); m = "marmer"
    for i, (x, y0, y1) in enumerate(((111, -95, -16), (104, -92, -21), (97, -89, -26))):
        s.kotak(-x, x, y0, y1, i * 6, i * 6 + 6, balok(m, 13, 6), ubin(m))
        for a, b in ((-x, -20), (20, x)): s.pagar(a, b, y0, y1, i * 6 + 6, m, 5, "st" if b == x else "s")
    z = 18; s.undak(-15, 15, -26, z, m); s.kotak(-4, 4, -26, -11, 0, 2, polos("cloth_r", 3), polos("cloth_r", 3))
    for k in range(7): q = z * (6.6 - k) / 7; s.kotak(-4, 4, -26 + k * 2, -23.8 + k * 2, 0, q + .6, polos("gold", 3), polos("gold", 4))
    s.t = 3
    for a in (-1, 1): s.ruang(a * 77 - 15, a * 77 + 15, -84, -40, z, 25, "wdw", "ww", kulit="merah"); s.genteng(a * 77 - 21, a * 77 + 21, -89, -34, z + 23, 12, "k_atap2", 16); s.ruang(a * 77 - 8, a * 77 + 8, -72, -52, z + 31, 11, "ww", "w", kulit="merah"); s.genteng(a * 77 - 15, a * 77 + 15, -79, -45, z + 40, 17, "k_atap2", 13)
    s.susun(58, -86, -36, z, [38, 19, 14], "k_atap2", ["wwwdwww", "wwwwwww", "wwww"], "www", sx=13, sy=6, ha=17, hp=30, lb=10, kulit="merah")
    for a in np.linspace(-60, 60, 8): s.tabung(a, -30, 2.2, z, z + 37, "redwood", hias=lambda c, t, zz, k: np.where((np.abs((t * 4 + zz * .5) % 6 - 3) < .8)[..., None], R["gold"][4], c))
    plakat(s, 0, -27, z + 43, 32, 12)
    for a in (-1, 1):
        s.kotak(a * 26 - 5, a * 26 + 5, -11, -1, 0, 5, polos(m, 3), polos(m, 4)); s.karang(a * 26, -6, 4.6, 5, "gold", 1); s.bola(a * 26, -4.6, 12, 3.6, "gold"); s.bola(a * 26, -7, 12, 4.2, "gold", 1, -1)
        kuali(s, a * 52, -7, 0, .8, "gold", "fire"); s.panji(a * 74 - 5, -7, 0, 50, "merah", 11, 26); s.panji(a * 98 - 5, -7, 0, 50, "gold", 11, 26, False); s.lentera(a * 26, -28, z + 25); s.lentera(a * 8.6, -28, z + 28)
    return s

def sumur():
    s = Kota(2, 1); s.putar(0, -9, 0, [(0, 9), (7, 8)], "k_batu", lambda c, t, z, k: np.where(((np.abs(z - 3.5) < .5) | ((np.floor(t * 4 + (z > 3.5) * .5) != np.floor(t * 4 + .3 + (z > 3.5) * .5)) & (z < 6)))[..., None], R["k_batu"][1], c)); s.cakram(0, -9, 7.4, 6, "water", 2)
    for a in (-8.5, 8.5): s.tabung(a, -9, 1.2, 0, 24, s.tiang)
    s.garis((-9, -9, 19), (9, -9, 19), "wood", 4, 1.8); s.garis((1, -9, 19), (1, -9, 12), "jerami", 4, .7); s.putar(1, -9, 8.6, [(0, 1.8), (4, 2.4)], "wood"); s.genteng(-14, 14, -18, 1, 23, 9, "k_atap", 7, naik=2, ujung=None); s.tong(12.6, -4, 0, 2, 5, "water")
    return s

def patung():
    s = Kota(2, 1); s.kotak(-13, 13, -16, 0, 0, 4, balok("k_batu", 7, 4), polos("k_batu", 4)); s.kotak(-10, 10, -14.6, -2, 4, 12, balok("k_batu", 7, 4), polos("k_batu", 5)); s.selatan(-6, 6, -1.6, 5.5, 10.5, polos("gold", 3))
    s.orang_batu(0, -9, 12, 42, "stone"); s.guci(-11, -1.4, 0, 1.6, 4, "teal", None); s.daun(-11, -1.4, 6, 2.2, "k_pohon")
    return s

def dermaga():
    s = Kota(6, 3); z = 8
    for a in np.linspace(-44, 44, 5):
        for b in (-24, -3): s.tabung(a, b, 1.8, 0, z, "bark")
    s.perahu(-8, -37, 34, 2, "bark", "k_kain2", 50); s.kotak(-46, 46, -26, -1, z - 3, z, papan("wood"), lambda a, b, w, h: papan("wood", True)(a, b, w, h))
    for a in (-45, -15, 15, 45): s.tabung(a, -2, 1.5, z, z + 8, "wood"); s.bola(a, -2, z + 8.6, 1.6, "wood")
    for a, b in ((-45, -15), (15, 45)): s.garis((a, -2, z + 6), ((a + b) / 2, -2, z + 4), "jerami", 3, .8); s.garis(((a + b) / 2, -2, z + 4), (b, -2, z + 6), "jerami", 3, .8)
    s.tabung(36, -16, 2, z, z + 34, "wood"); s.garis((37, -16, z + 33), (18, -16, z + 40), "wood", 4, 2); s.garis((18, -16, z + 40), (18, -16, z + 18), "jerami", 4, .7); s.peti(18, -13, z + 11, 9, 7, 7, "redwood"); s.garis((36, -16, z + 18), (27, -16, z + 36), "wood", 3, 1.4)      # derek
    s.peti(-32, -9, z, 11, 8, 8); s.peti(-21, -8, z, 9, 7, 6, "bark", "teh"); s.peti(-31, -10, z + 8, 7, 6, 5); s.tong(4, -9, z); s.tong(-3, -7, z, 2.8, 7, "blue"); s.karung(28, -6, z, 3.2); s.lampu_batu(40, -7, z, "k_batu")
    return s

def barak():
    s = Kota(7, 3); s.kotak(-55, 55, -47, -1, 0, 2, polos("k_batu", 3), pasir)
    s.ruang(-49, 31, -44, -22, 2, 26, "wdwdw", "w", bawah="k_batu"); s.pelana(-54, 36, -47, -16, 26, 21, "k_atap", kulit="k_dinding")
    for a in (-49, -22, 4, 31): s.tabung(a, -19, 1.3, 2, 26, s.tiang)
    s.rak_senjata(-31, -11, -12, 2, 16)
    for a in np.arange(-54, 56, 5):
        if abs(a) > 14: s.putar(a, -3, 0, [(0, 2.2), (11, 2), (16, .3)], "bark")
    for x0, x1 in ((-55, -16), (16, 55)): s.garis((x0, -1, 8), (x1, -1, 8), "wood", 4, 1.5)
    for a in (-13, 13): s.panji(a - 4 * (a > 0) - 3, -3, 0, 46, "netral", 11, 20, False)
    s.tabung(41, -12, 1.4, 2, 19, "wood"); s.garis((35, -12, 13), (47, -12, 13), "wood", 4, 1.6); s.bola(41, -12, 21, 3.4, "jerami"); s.putar(41, -12, 6, [(0, 3), (5, 4), (9, 3)], "jerami")      # orang-orangan latihan
    s.putar(44, -32, 2, [(0, 3), (3, 4.6)], "metal"); s.busur_api(44, -32, 5, 4, 9)
    s.lentera(-36, -17, 17); s.lentera(17, -17, 17)
    return s

def panji():
    """Seluruhnya abu muda: modulate memberi warna faksi."""
    s = Kota(1, 1); m = "netral"; s.kotak(-5, 5, -12, -3, 0, 4, polos(m, 2), polos(m, 3)); s.tabung(-5, -7, 1.1, 4, 58, m); s.bola(-5, -7, 59, 1.8, m); s.garis((-6, -7, 54), (8, -7, 54), m, 3, 1.2)
    a, b = np.meshgrid(np.arange(0, 12, .4), np.arange(0, 32, .4)); g = np.sin(a * .65 + b * .14); k = np.clip(np.round(3.4 + g), 2, 5).astype(int); q = np.hypot(a - 6, b - 18)
    c = np.where(((np.abs(q - 3.4) < .8) | (q < 1.2) | (b > 29.6) | (a < 1) | (a > 10.8))[..., None], R[m][2], R[m][k]); s.add(-3 + a, -6.4 + g * .8, 22 + b, c, b > 6 - np.abs(a - 6))
    return s

def puing():
    s = Kota(5, 2); m = "k_batu"; r = np.random.default_rng(5); s.kotak(-38, 38, -31, -3, 0, 3, balok(m, 9, 3), lambda a, b, w, h: (R[m][np.where((a % 9 == 0) | (b % 9 == 0), 1, np.where(acak(a // 9, b // 9) > .6, 3, 2))], acak(a // 5 + 3, b // 5) > .16))
    def patah(tinggi): return lambda a, b, w, h: (balok(m, 10, 5)(a, b, w, h)[0], b < tinggi(a))
    f = lambda a: 34 - a * .5 + 4 * acak(a // 5, a * 0 + 3); s.selatan(-37, 3, -26, 3, 40, patah(f)); s.selatan(-37, 3, -30, 3, 40, patah(f)); s.timur(-33, -30, -26, 3, 34, balok(m, 8, 5))
    a, b = np.meshgrid(np.arange(-37, 3, .4), np.arange(-30, -26, .4)); s.add(a, b, 3 + f(np.floor(a + 37)), R[m][5])
    s.selatan(-25, -14, -25.6, 3, 21, lambda a, b, w, h: (R["black"][1], np.hypot(a - 5.5, np.maximum(b - 12, 0)) < 5.5))
    for x, h in ((14, 30), (30, 16)): s.kotak(x - 5, x + 5, -25, -15, 3, 6, polos(m, 3), polos(m, 4)); s.tabung(x, -20, 3.4, 6, h, "k_tiang"); s.cakram(x, -20, h + .3, 3, "k_tiang", 1, f=lambda a, b, q: R["k_tiang"][np.where((a + b) > 0, 1, 2)])
    s.garis((-12, -9, 5), (22, -7, 6), "k_tiang", 3, 5); s.garis((8, -14, 4), (31, -9, 5), "bark", 3, 3)
    for _ in range(15): x, y = r.uniform(-34, 34), r.uniform(-20, -3); s.karang(x, y, r.uniform(1.6, 4), 1, m)
    for _ in range(9): x, y = r.uniform(-32, 8), r.uniform(-18, -5); s.kotak(x, x + 4, y - 3, y, 2.5, 3.8, polos("k_atap", 3), polos("k_atap", 4))      # genteng jatuh
    for x, y in ((-30, -24), (-6, -25), (26, -12), (-18, -4), (12, -5)): s.rumpun(x, y, 3, 8, "k_pohon", 9)
    s.daun(-36, -27, 26, 5, "k_pohon"); s.daun(-31, -26, 33, 4, "k_pohon")
    return s

# ---------- reruntuhan Cloudrest ----------
def aula_runtuh():
    """Balairung lama: atapnya sudah tidak ada, sebatang pinus duduk di tempat ketua, papan namanya jatuh di kaki tangga."""
    s = Kota(10, 5); m = "k_batu"; z = 10; lantai = lambda a, b, w, h: (np.where((acak(a // 5 + 3, b // 4) > .74)[..., None], R["k_pohon"][np.where(acak(a, b) > .5, 3, 2)], ubin(m)(a, b, w, h)[0]), None)
    s.kotak(-76, 76, -76, -14, 0, z, lumut(m), lantai)
    for k in range(4): s.kotak(-17 + k, 17 - k * 2, -14 + k * 2, -12 + k * 2, 0, z * (3.6 - k) / 4, lumut(m, .5), lumut(m, .55, polos(m, 4)))      # tangga berlumut, sudutnya gompal
    f = lambda a: 46 - np.abs(a - 14) * .55 + 6 * acak(a // 6, a * 0 + 3); g = lambda a: 13 + np.clip(a - 52, 0, 40) * .8 + 5 * acak(a // 5, a * 0 + 8)
    for x0, x1, t in ((-72, -14, f), (0, 72, g)):
        for y in (-70, -66): s.selatan(x0, x1, y, z, z + 52, retak(t, lumut("plaster", .74, balok("plaster", 14, 7)) if y == -66 else balok(m, 9, 5)))
        a, b = np.meshgrid(np.arange(x0, x1, .4), np.arange(-70, -66, .4)); s.add(a, b, z + t(np.floor(a - x0)), R[m][5])
    s.selatan(-60, -42, -65.6, z + 8, z + 30, lambda a, b, w, h: (R["black"][1], np.hypot(a - 9, b - 11) < 8.5))      # bekas jendela bulan
    for x, y, h in ((-60, -22, 40), (-36, -22, 9), (36, -22, 24), (60, -22, 34), (-62, -50, 22), (62, -50, 7)):
        s.kotak(x - 5, x + 5, y - 5, y + 5, z, z + 3, polos(m, 3), polos(m, 5)); s.tabung(x, y, 3.2, z + 3, z + h, "k_tiang"); s.cakram(x, y, z + h + .3, 3, "k_tiang", 1, f=lambda a, b, q: R["k_tiang"][np.where((a + b) > 0, 1, 2)])
    s.garis((-34, -26, z + 3), (4, -38, z + 3), "k_tiang", 3, 6); s.garis((30, -40, z + 2), (56, -28, z + 2), "k_tiang", 2, 5)      # tiang rebah
    X, Y = np.meshgrid(np.arange(-72, -46, .3), np.arange(-64, -30, .3)); u = (Y + 64) / 34; q = np.floor(X).astype(int)      # sudut atap terakhir, merosot
    s.add(X, Y, z + 40 - 30 * u - (X + 72) * .3, R["k_atap"][np.where(q % 4 == 0, 1, np.where(np.floor(Y).astype(int) % 5 == 4, 2, 3 + (q % 4 == 2)))], acak(q // 4, np.floor(Y / 5)) + (X + 72) / 60 < 1.02)
    s.pohon(14, -44, 40, 13, "k_pohon", z)      # pinus di tempat ketua duduk
    a, b = np.meshgrid(np.arange(0, 36, .3), np.arange(0, 13, .3)); tepi = (a < 1.4) | (a > 34.6) | (b < 1.4) | (b > 11.6); huruf = (a % 11 > 3) & (a % 11 < 9) & (b > 3) & (b < 10) & ((np.floor(a) + np.floor(b * 1.3)) % 3 != 0)
    s.add(21 + a, -7.5 - b * .35 + a * .05, 1 + b * .9 - a * .12 + 3, np.where(tepi[..., None], R["gold"][2], np.where(huruf[..., None], R["gold"][4], R["blue"][1])), ~((np.abs(a - 20 - b * .5) < .7) | (a > 29) & (b > 8)))      # papan nama, retak
    for _ in range(26): x, y = s.acak2(-72, 72, -62, -18); s.karang(x, y, 1.4 + 2.4 * abs(np.sin(x)), z - 1, m)
    for _ in range(14): x, y = s.acak2(-70, 10, -56, -18); s.kotak(x, x + 4, y - 3, y, z, z + 1.4, polos("k_atap", 3), polos("k_atap", 4))
    for x, y in ((-70, -18), (-22, -17), (50, -16), (70, -34), (-8, -62), (34, -62), (-48, -60), (24, -10), (-28, -9), (72, -12)): s.rumpun(x, y, z if y < -14 else 0, 9, "k_pohon", 9)
    s.daun(-74, -66, 48, 5, "k_pohon"); s.daun(-66, -65, 54, 4, "k_pohon"); s.daun(70, -66, 38, 5, "k_pohon")
    return s

def gapura_runtuh():
    """Gerbang lama: satu tiang masih berdiri memikul separuh balok, pasangannya tinggal tunggul."""
    s = Kota(6, 1); s.lebar = 112; m = "k_batu"
    s.kotak(-47, -34, -16, 0, 0, 6, lumut(m)); s.kotak(-46, -35, -15, -1, 6, 48, lumut(m, .66)); s.kotak(-47, -34, -16, 0, 48, 51, polos(m, 4), polos(m, 5))
    s.kotak(34, 47, -16, 0, 0, 6, lumut(m)); s.selatan(35, 46, -1, 6, 26, retak(lambda a: 17 - a * 1.1 + 3 * (a % 3 == 0), lumut(m, .6))); s.timur(46, -15, -1, 6, 11, balok(m, 9, 5)); s.kotak(35, 46, -14, -2, 5, 10, polos(m, 3), polos(m, 4))
    s.garis((-46, -8, 53), (6, -8, 47), "k_tiang", 3, 6); s.garis((-40, -8, 60), (-12, -8, 57), "k_tiang", 2, 4); s.garis((5, -8, 48), (9, -7, 40), "k_tiang", 1, 3)
    X, Y = np.meshgrid(np.arange(-50, -8, .3), np.arange(-20, 3, .3)); q = np.floor(X).astype(int); k = np.abs(Y + 8.5) / 11.5      # sisa atap di atas balok
    s.add(X, Y, 72 - 10 * k - (X + 50) * .11, R["k_atap2"][np.where(q % 4 == 0, 1, np.where(Y > -8.5, 3 + (q % 4 == 2), 2))], acak(q // 4, np.floor(Y / 4)) + (X + 50) / 60 < 1.1)
    s.garis((10, -3, 3), (44, -10, 5), "k_tiang", 3, 6); s.daun(-46, -6, 56, 5, "k_pohon"); s.daun(-40, -3, 50, 3.6, "k_pohon")
    for _ in range(12): x, y = s.acak2(8, 46, -14, -1); s.karang(x, y, 1.6 + 2.2 * abs(np.sin(x)), 0, m)
    for x, y in ((-48, -2), (-30, -4), (33, -3), (48, -2), (18, -2)): s.rumpun(x, y, 0, 9, "k_pohon", 8)
    return s

def tembok_runtuh():
    s = Kota(4, 1); s.lebar = 72; m = "k_batu"; f = lambda a: 27 - 20 * np.exp(-((a - 41) / 11) ** 2) - (a > 54) * 9 - (a // 6 % 2) * 3; d = lumut(m, .66)
    s.selatan(-32, 32, -2, 0, 30, retak(f, d)); s.timur(32, -14, -2, 0, 14, d); a, b = np.meshgrid(np.arange(-32, 32, .4), np.arange(-14, -2, .4)); s.add(a, b, f(np.floor(a + 32)), R[m][np.where(acak(a // 3, b // 3) > .5, 5, 4)])
    for z in np.arange(0, 28, .5): s.add(a, b, z, R[m][np.where(acak(a // 3, z // 3) > .5, 3, 2)], (z < f(np.floor(a + 32)) - .4) & (z > f(np.floor(a + 32) + 2) - 1))      # sisi patahan, tanpa lubang
    s.selatan(-32, 32, -14, 0, 30, retak(f, balok(m, 11, 5)))
    for x, y, r in ((6, 0, 4), (13, 2, 3), (2, 3, 2.4), (18, -1, 3.4), (28, 1, 2)): s.karang(x, y - 1, r, 0, m)
    for x in (-30, -14, 8, 24): s.rumpun(x, 0, 0, 8, "k_pohon", 7)
    s.daun(-24, -3, 26, 4.5, "k_pohon"); s.daun(-19, -2, 20, 3.4, "k_pohon")
    return s

def tiang_runtuh():
    """Tiang patah: tunggulnya tegak, badannya rebah di rumput."""
    s = Kota(3, 1); m = "k_batu"; s.kotak(-22, -9, -14, -1, 0, 5, lumut(m, .55), polos(m, 4)); s.tabung(-15.5, -7.5, 4.2, 5, 25, "k_tiang"); s.cakram(-15.5, -7.5, 25.3, 4, "k_tiang", 1, f=lambda a, b, q: R["k_tiang"][np.where((a * .7 + b) > 0, 1, 2)])
    s.garis((-4, -9, 3), (12, -6, 3), "k_tiang", 3, 6.4); s.garis((15, -6, 3), (22, -4, 3), "k_tiang", 3, 6.4); s.karang(-3, -2, 2.6, 0, m); s.karang(19, -11, 3, 0, m)
    for x, y in ((-23, -2), (-7, -1), (13, -1), (4, -13)): s.rumpun(x, y, 0, 8, "k_pohon", 7)
    return s

def sapu():
    """Bangku batu Old Gu, sapu yang bersandar, dan setumpuk daun yang baru saja dikumpulkan."""
    s = Kota(3, 1); m = "k_batu"
    for a in (-19, -3): s.kotak(a - 2.5, a + 2.5, -11, -4, 0, 6, balok(m, 5, 3))
    s.kotak(-24, 2, -13, -3, 6, 9, lumut(m, .8, polos(m, 4)), polos(m, 5)); s.garis((3, -9, 1), (-3, -13, 25), "wood", 4, 1.4)
    for a in np.linspace(-2.4, 2.4, 9): s.garis((3, -9, 9), (4 + a, -7 + a * .4, 0), "jerami", 3, .8)
    for i in range(70): x, y = s.acak2(-1, 1, -1, 1); q = max(0, 1 - np.hypot(x, y)); s.add(np.array([15 + x * 8, 16 + x * 8]), -6 + y * 5, q * 6, R[("fire", "peach", "k_pohon")[i % 3]][2 + i % 3])
    return s

# ---------- penanda kota ----------
def pohon_raya():
    """Mistroot: pohon yang masih tumbuh di tengah kota, akarnya jadi tangga, dahannya jadi tiang lentera."""
    s = Kota(5, 4); s.lebar = 120; cy = -32
    for i, q in enumerate(np.arange(9) * TAU / 9 + .3):
        u = np.linspace(0, 1, 26); l = 38 - 9 * (i % 2); x, y = 9 * np.cos(q + u * .5) + u * l * np.cos(q + u * .5), cy + (9 + u * l * .8) * np.sin(q + u * .5) * .8
        for k in range(25): s.garis((x[k], y[k], 13 * (1 - u[k]) ** 2), (x[k + 1], y[k + 1], 13 * (1 - u[k + 1]) ** 2), "bark", 3, 6 * (1 - u[k]) + 1.6)
    s.putar(0, cy, 0, [(0, 17), (10, 13), (30, 9.5), (58, 9), (70, 12)], "bark", lambda c, t, z, k: np.where(((np.floor(t * 9 + np.sin(z * .16) * 1.4) % 3) == 0)[..., None], R["bark"][1], c))
    for a, b, h in ((-30, 4, 84), (30, 0, 88), (-14, 18, 78), (16, 20, 80), (0, -14, 98)): s.garis((0, cy, 60), (a, cy + b, h), "bark", 3, 5)
    for a, b, h, r in ((-34, 2, 92, 17), (34, -2, 96, 18), (-14, 20, 88, 16), (18, 22, 90, 16), (0, -10, 114, 23), (-20, -16, 108, 17), (22, -18, 110, 17)): s.daun(a, cy + b, h, r, "k_pohon")
    for a, b, h in ((-38, 10, 66), (36, 10, 68), (-16, 30, 60), (18, 32, 58), (2, 26, 50)): s.garis((a, cy + b, h), (a, cy + b, h + 14), "jerami", 3, .7); s.lentera(a, cy + b, h - 6)
    s.selatan(-5, 5, cy + 12.6, 3, 17, lambda a, b, w, h: (R["black"][1], np.hypot(a - 5, np.maximum(b - 8, 0)) < 4.6)); s.cahaya(0, cy + 14, 9, 50)
    return s

def landasan():
    """Hammerfall: landasan raksasa dan palu yang tidak ada orang sanggup mengangkat."""
    s = Kota(4, 3); b = "besi"; cy = -22
    s.kotak(-31, 31, -45, -3, 0, 5, balok("k_batu", 11, 5), ubin("k_batu")); s.kotak(-24, 24, -39, -8, 5, 10, balok("k_batu", 9, 5), ubin("k_batu"))
    s.kotak(-15, 15, cy - 9, cy + 9, 10, 15, polos(b, 3), polos(b, 4)); s.kotak(-9, 9, cy - 6, cy + 6, 15, 24, polos(b, 2)); s.kotak(-17, 13, cy - 9, cy + 9, 24, 36, lambda a, h, w, t: (R[b][np.where(h >= t - 2, 5, np.where(h < 2, 1, 3))], None), polos(b, 4))
    x, t = np.meshgrid(np.arange(13, 29, .3), np.linspace(0, TAU, 60)); r = 7 * (1 - (x - 13) / 16.5); s.add(x, cy + r * np.cos(t), 31 + r * .7 * np.sin(t), R[b][np.clip(np.round(3 + 1.6 * np.sin(t)), 1, 5).astype(int)])
    s.garis((-6, cy, 40), (-6, cy, 86), "wood", 3, 4.6); s.kotak(-20, 8, cy - 8, cy + 8, 36, 52, lambda a, h, w, t: (R["k_ujung"][np.where((a < 3) | (a >= w - 3), 4, 2)], None), polos("k_ujung", 4)); s.kain(-9, -3, cy + 2.8, 58, 74, "k_kain")
    for a in (-1, 1): s.kotak(a * 27 - 4, a * 27 + 4, -11, -3, 5, 11, balok(b, 5, 3)); s.busur_api(a * 27, -7, 11, 4.4, 14)
    return s

def obor_raya():
    """Ashfall: menara api yang menyala siang malam supaya orang tidak tersesat dalam hujan abu."""
    s = Kota(4, 3); cy = -24
    s.kotak(-28, 28, -46, -3, 0, 6, balok("k_batu", 11, 5), ubin("k_batu")); s.kotak(-19, 19, cy - 15, cy + 15, 6, 12, balok("k_batu", 9, 5), ubin("k_batu"))
    s.putar(0, cy, 12, [(0, 13), (6, 10), (34, 7), (44, 9), (47, 15), (56, 19), (58, 19), (58, 16)], "besi", lambda c, t, z, k: np.where((np.abs(z - 40) < 1.6)[..., None], R["gold"][4], c)); s.cakram(0, cy, 68, 16, "bara", 3)
    s.busur_api(0, cy, 68, 15, 44); s.cahaya(0, cy, 84, 150)
    for a in (-1, 1):
        s.kain(a * 11 - 4, a * 11 + 4, cy + 15.4, 14, 30, "k_kain"); s.guci(a * 23, -8, 6, 3.6, 9, "volcano", None); s.busur_api(a * 23, -8, 14, 3, 9)
    return s

def tambang():
    s = Kota(5, 3); m = "k_batu"
    for x, y, r, t in ((-18, -30, 19, 1.35), (17, -31, 20, 1.5), (0, -33, 19, 1.9), (-31, -22, 9, 1), (32, -22, 9, 1.1)): s.karang(x, y, r * .92, 0, m, t)
    s.kotak(-11, 11, -20, -12, 0, 24, balok(m, 6, 4)); s.selatan(-9, 9, -11.6, 0, 21, lambda a, b, w, h: (R["black"][np.where(b < 6, 1, 0)], None))
    for a in (-10, 10): s.kotak(a - 2, a + 2, -13, -9, 0, 22, papan("wood", True))
    s.kotak(-15, 15, -13, -8, 22, 26, papan("wood"), papan("wood")); s.lentera(0, -9, 15)
    for a in (-4, 4): s.garis((a, -12, 1), (a, -1, 1), "metal", 3, 1)
    for b in (-10, -7, -4, -1): s.garis((-6, b, .5), (6, b, .5), "bark", 3, 1.2)
    s.kotak(-6, 6, -9, -2, 3, 9, polos("metal", 2), polos("black", 1)); [s.bola(a, b, 10, 2, r) for a, b, r in ((-3, -6, "gold"), (1, -4, "k_batu"), (4, -7, "gold"))]; [s.cincin(a, -1.6, 2.4, 1.4, 1.2, "black") for a in (-4, 4)]
    for x, y, z, h in ((-22, -14, 9, 8), (-27, -15, 6, 6), (22, -13, 9, 9), (28, -14, 5, 6), (17, -14, 18, 6)): s.kristal(x, y, z, 1.8, h, "k_kain2", .1 if x > 0 else -.1)
    s.garis((20, -3, 0), (26, -5, 13), "wood", 4, 1.4); s.garis((21, -5, 12), (30, -5, 11), "metal", 4, 1.6); s.peti(-22, -2, 0, 11, 7, 6, "wood", "gold"); s.karang(-33, -4, 4, 0, m); s.karang(35, -4, 3.4, 0, m)
    return s

def gubuk():
    s = Kota(4, 2); s.kotak(-31, 31, -31, -4, 0, 3, polos("k_batu", 2), pasir)
    s.ruang(-24, 18, -28, -12, 3, 20, "dw", "w", kulit="k_dinding", tiang="wood", bawah="wood"); s.pelana(-29, 23, -31, -5, 21, 19, "k_jerami", "jerami", "k_dinding")
    for a in (-26, 20): s.tabung(a, -8, 1.1, 0, 21, "wood")
    s.garis((23, -9, 0), (23, -9, 16), "wood", 4, 1.2); s.garis((31, -9, 0), (31, -9, 16), "wood", 4, 1.2); s.garis((22, -9, 15), (32, -9, 15), "wood", 4, 1)
    for a in (24.5, 27, 29.5): s.garis((a, -8.6, 14), (a, -8.6, 8), "k_kain2", 3, 1.8)      # ikan atau kulit yang dijemur
    s.guci(-28, -3, 0, 2.6, 7, "volcano"); s.putar(13, -4, 0, [(0, 2.6), (4, 3.6)], "jerami"); s.bola(13, -4, 4, 2.6, "k_pohon", .6); s.lentera(-4, -7, 14)
    return s

def tenda():
    s = Kota(5, 2); belang = lambda r: lambda c, t, z, k: np.where((np.floor(t / TAU * 18) % 2 == 0)[..., None], c, R["plaster"][np.clip(k + 1, 0, 5)])
    for x, cy, r, h, rp in ((-13, -17, 21, 14, "k_kain"), (25, -15, 12, 9, "k_kain2")):
        s.putar(x, cy * .9, 0, [(0, r * .72), (h, r * .74)], rp, belang(rp))
        a, b = np.meshgrid(np.arange(-r, r, .3), np.arange(-r, r, .3)); q = np.hypot(a, b) / r; q2 = np.clip(q, 0, 1); th = np.arctan2(b, a); k = np.clip(np.round(2.8 + 1.2 * np.cos(th - 2.2)), 1, 5).astype(int)
        s.add(x + a * .8, cy * .9 + b * .72, h + r * 1.15 * (1 - q2) ** 1.25 - 1, np.where((np.floor(th / TAU * 16) % 2 == 0)[..., None], R[rp][k], R["plaster"][np.clip(k + 1, 0, 5)]), q < 1)
        s.tabung(x, cy * .9, .8, h + r, h + r * 1.15 + 9, "wood"); s.kain(x + 1, x + 8, cy * .9, h + r * 1.15 + 3, h + r * 1.15 + 8, "netral", .9)
        u = r * .2; s.selatan(x - u, x + u, cy * .9 + r * .74, 0, h - 1, lambda a, b, w, H: (R["black"][1], np.abs(a - w / 2) < w / 2 * (1 - b / H * .6)))
    s.busur_api(9, -3, 1, 2.6, 7); [s.garis((9 + a, -3 + b, 1), (9 - a, -3 - b, 1.4), "bark", 3, 1.2) for a, b in ((4, 1), (3, -2))]; s.karung(-36, -4, 0, 3); s.peti(-30, -1, 0, 7, 5, 5)
    return s


# ================================================================ markas (tapak 10 x 5)
def m_zhao():
    """Dua atap emas bersusun, dinding merah, teras marmer: rumah rapat kekaisaran."""
    s = Kota(10, 5, naik=8); s.t = 3; m = "marmer"
    for i in range(3): s.kotak(-79 + i * 6, 79 - i * 6, -79 + i * 3, -16 - i * 4, i * 5, i * 5 + 5, balok(m, 12, 5), ubin(m))
    z = 15; s.undak(-13, 13, -24, z, m); s.pagar(-67, -16, -72, -24, z, m, 5, "s"); s.pagar(16, 67, -72, -24, z, m, 5)
    s.susun(54, -70, -34, z, [36, 18, 14], "k_atap2", ["wwwdwww", "wwwww", "www"], "ww", sx=14, sy=4, ha=16, hp=27, lb=9, kulit="merah", tiang="redwood")
    for a in np.linspace(-56, 56, 8): s.tabung(a, -29, 2, z, z + 35, "redwood", hias=lambda c, t, zz, k: np.where((np.abs((t * 4 + zz * .5) % 6 - 3) < .8)[..., None], R["gold"][4], c))
    plakat(s, 0, -26, z + 40, 28, 11)
    for a in (-1, 1): s.kotak(a * 24 - 5, a * 24 + 5, -12, -2, 0, 5, polos(m, 3), polos(m, 4)); s.karang(a * 24, -7, 4.6, 5, "gold", 1); s.bola(a * 24, -5.4, 12, 3.4, "gold"); s.bola(a * 24, -8, 12, 4, "gold", 1, -1); s.panji(a * 46 - 5, -8, 0, 54, "gold", 11, 28); s.panji(a * 70 - 5, -8, 0, 54, "merah", 11, 28); s.lentera(a * 24, -26, z + 24)
    return s

def m_azure():
    """Pedang raksasa menancap di halaman, aula biru membentang di belakangnya."""
    s = Kota(10, 5, naik=8); z, _ = s.alas(8, "marmer", tg=0, tepi=22); a2 = "biru"
    s.susun(66, -76, -42, z, [30], a2, ["wwwdwww"], "ww", hp=24, lb=9, kulit="k_dinding", tiang="blue")
    for a in (-1, 1): s.ruang(a * 50 - 13, a * 50 + 13, -72, -46, z + 38, 14, "ww", "w", tiang="blue"); s.genteng(a * 50 - 21, a * 50 + 21, -79, -39, z + 50, 24, a2, 18)
    for a in np.linspace(-66, 66, 7):
        if abs(a) > 3: s.tabung(a, -37, 1.9, z, z + 30, "blue")
    s.putar(0, -23, 0, [(0, 22), (5, 22)], "marmer"); s.putar(0, -23, 5, [(0, 16), (5, 14)], "marmer"); s.cincin(0, -23, 10.5, 11, 1.6, "qi", "xy")
    s.pedang(0, -21, 8, 126, 6.5, "metal", "blue"); s.garis((0, -20, 30), (0, -20, 84), "qi", 4, 1.4); s.cahaya(0, -14, 60, 100)
    for i, (x, h) in enumerate(((-58, 40), (-40, 32), (40, 32), (58, 40))): s.karang(x, -8, 5, 0, "stone"); s.pedang(x, -8, 3, h, 2.4, "metal", ("teal", "blue")[i % 2])
    for a in (-24, 24): s.lentera(a, -35, z + 20)
    return s

def m_crimson():
    """Tungku purba setinggi rumah; aula hanya pelengkapnya."""
    s = Kota(10, 5, naik=6); z, _ = s.alas(7, tg=0, tepi=10); a2 = "k_atap2"
    for a in (-1, 1):
        s.ruang(a * 55 - 20, a * 55 + 20, -72, -34, z, 28, "wrw", "ww", bawah="k_batu"); s.genteng(a * 55 - 25, a * 55 + 25, -77, -29, z + 26, 13, a2, 18); s.ruang(a * 55 - 11, a * 55 + 11, -62, -44, z + 34, 12, "ww", "w"); s.genteng(a * 55 - 19, a * 55 + 19, -70, -37, z + 44, 19, a2, 14)
        s.putar(a * 27, -66, z, [(0, 7), (60, 5), (62, 6.6), (68, 6.6)], "bata", lambda c, t, zz, k: np.where((np.floor(zz) % 5 == 0)[..., None], R["bata"][1], c)); s.cakram(a * 27, -66, z + 68.3, 5, "fire", 4); s.busur_api(a * 27, -66, z + 66, 4, 10)
    s.putar(0, -38, z, [(0, 30), (6, 30)], "k_batu"); s.cakram(0, -38, z + 6.2, 27, "lava", 3, f=lambda a, b, q: R["lava"][np.where(np.sin(q * .9 + np.arctan2(b, a) * 3) > .1, 4, 3)])
    for a in (-10, 0, 10): s.busur_api(a, -14, z + 6, 5, 15)
    kuali(s, 0, -38, z + 6, 2.7, "perunggu", "bara"); s.busur_api(0, -36, z + 52, 13, 34)
    for a in (-45, 45): s.panji(a - 5, -5, 0, 50, "merah", 11, 24); s.guci(a * .7, -4, 0, 3, 8, "volcano"); s.guci(a * .55, -4, 0, 2.4, 6, "teal")
    s.undak(-9, 9, -10, z)
    return s

def m_iron():
    """Benteng besi berpaku; landasan tempa raksasa bertengger di atap."""
    s = Kota(10, 5); b = "stone"
    baja = lambda a, h, w, t: (np.where(((a % 16 < 1) | (h % 14 < 1))[..., None], R["besi"][1], np.where(((a % 16 == 3) & (h % 14 == 3) | (a % 16 == 13) & (h % 14 == 3))[..., None], R["perunggu"][4], R["besi"][np.where(acak(a // 16, h // 14) > .5, 3, 2)])), None)
    s.kotak(-79, 79, -79, -12, 0, 9, balok(b, 13, 5), ubin(b)); s.kotak(-70, 70, -75, -22, 9, 42, baja, polos(b, 3)); s.gerigi(-70, 70, -25, -22, 42, polos("besi", 3), 6, 8, 14)
    for y in np.arange(-73, -26, 12): s.kotak(67, 70, y, y + 7, 42, 48, polos("besi", 3))
    s.kotak(-44, 44, -70, -30, 42, 60, balok(b, 11, 5), ubin(b)); s.genteng(-50, 50, -75, -24, 58, 9, "k_atap", 18, ujung="perunggu"); s.kotak(-30, 30, -60, -38, 60, 74, balok(b, 9, 5), polos(b, 4))
    s.kotak(-14, 14, -56, -42, 74, 78, polos("besi", 2)); s.kotak(-8, 8, -53, -45, 78, 88, polos("besi", 2)); s.kotak(-21, 19, -57, -41, 88, 99, polos("besi", 3), polos("besi", 5))      # landasan
    for q in range(12): s.kotak(19 + q, 20 + q, -56 + q * .5, -42 - q * .5, 90 + q * .5, 99, polos("besi", 4))
    s.garis((2, -49, 101), (22, -49, 124), "wood", 4, 4); s.kotak(-8, 6, -55, -43, 99.5, 111, polos("metal", 3), polos("metal", 5))
    for a in (-55, 55): s.putar(a, -60, 42, [(0, 8), (46, 6), (47, 8), (52, 8)], b, lambda c, t, zz, k: np.where((np.floor(zz) % 6 == 0)[..., None], R[b][1], c)); s.cakram(a, -60, 94.4, 6, "fire", 4); s.cahaya(a, -60, 92, 60)
    r = 15; a, h = np.meshgrid(np.arange(-r, r, .4), np.arange(0, 32, .4)); q = np.where(h < 15, np.abs(a), np.hypot(a, h - 15)); s.add(a, -21.4, 9 + h, np.where((q > r - 3)[..., None], R["perunggu"][3], R["bara"][np.clip(np.round(4.6 - h / 9 + np.sin(a * 1.3 + h * .5) * .6), 1, 5).astype(int)]), q < r); s.cahaya(0, -12, 22, 110)
    s.undak(-13, 13, -12, 9, b)
    for a in (-46, 46): s.kain(a - 7, a + 7, -21, 14, 38, "bata", .7); s.cincin(a, -20, 27, 4, 1.8, "perunggu")
    for a in (-30, 30): s.kotak(a - 5, a + 5, -8, -1, 0, 4, polos("bark", 3)); s.kotak(a - 7, a + 6, -7.6, -1.6, 4, 9, polos("besi", 3), polos("besi", 5))
    s.rak_senjata(44, 64, -7, 0, 17); s.karang(-52, -7, 4, 0, "volcano"); s.karang(-60, -8, 5, 0, "volcano"); s.peti(-42, -2, 0, 9, 6, 6, "wood", "gold")
    return s

def m_ledger():
    """Sempoa raksasa di muka paviliun emas bertingkat empat."""
    s = Kota(10, 5, naik=6); z, _ = s.alas(9, tg=0, tepi=20); g = "giok"
    s.susun(66, -74, -38, z, [36, 24, 16, 13], g, ["wwwwwwww", "wwwwww", "wwww", "ww"], "ww", sx=13, sy=3.5, ha=13, hp=24, lb=8, tiang="redwood", kulit="k_dinding")
    # sempoa
    y = -26; s.kotak(-44, 44, y - 2, y + 2, z + 1, z + 5, polos("wood", 3), polos("wood", 5)); s.kotak(-44, 44, y - 2, y + 2, z + 36, z + 40, polos("wood", 3), polos("wood", 5)); s.kotak(-44, 44, y - 1.6, y + 1.6, z + 25, z + 27.4, polos("gold", 4), polos("gold", 5))
    for a in (-44, 44): s.kotak(a - 2.4, a + 2.4, y - 2.4, y + 2.4, z, z + 42, polos("redwood", 3), polos("gold", 5))
    for i, a in enumerate(np.linspace(-35, 35, 8)):
        s.tabung(a, y, .7, z + 5, z + 36, "metal")
        n = [3, 1, 4, 2, 4, 0, 3, 2][i]
        for j in range(4): s.bola(a, y, z + 7.6 + j * 4 + (4.6 if j >= n else 0) * .8, 3.6, "gold" if i % 2 else "cloth_r", .55)
        s.bola(a, y, z + (33.4 if i % 3 else 29.6), 3.6, "gold" if i % 2 else "cloth_r", .55)
    for a in (-1, 1):      # keping uang berlubang persegi
        x = a * 62
        for d in np.arange(-1.6, 1.7, .4):
            u, h = np.meshgrid(np.arange(-12, 12, .4), np.arange(-12, 12, .4)); q = np.hypot(u, h); s.add(x + u, -9 + d, 14 + h, np.where(((q > 10) | (np.maximum(np.abs(u), np.abs(h)) < 5))[..., None], R["gold"][5], R["gold"][np.where(np.abs(np.sin(np.arctan2(h, u) * 2)) > .93, 2, 3)]), (q < 12) & (np.maximum(np.abs(u), np.abs(h)) > 3.4))
        s.kotak(x - 9, x + 9, -13, -5, 0, 3, polos("k_batu", 3), polos("k_batu", 4)); s.lentera(a * 52, -34, z + 25)
    s.undak(-14, 14, -20, z); s.peti(-30, -3, 0, 12, 8, 7, "redwood", "gold"); s.peti(33, -4, 0, 12, 8, 7, "wood", "gold"); s.bola(-30, -7, 8, 3.4, "gold", .7); s.bola(33, -8, 8, 3.4, "gold", .7); plakat(s, 0, -29, z + 42, 28, 11, "cloth_r")
    return s

def m_beast():
    """Rumah panjang beratap ilalang; pintunya mulut tengkorak binatang purba."""
    s = Kota(10, 5); t = "tulang"; s.kotak(-78, 78, -78, -8, 0, 4, polos("k_batu", 2), tanah)
    s.ruang(-64, 64, -72, -32, 4, 30, "pwppwp", "wp", kulit="bark", tiang="wood", bawah="k_batu"); s.pelana(-74, 74, -79, -23, 32, 42, "k_jerami", "jerami", "bark", 6)
    for a in (-74, 74):
        for b in (-1, 1): s.garis((a, -51 - b * 3, 70), (a, -51 + b * 9, 86), "wood", 4, 2.6)      # palang silang
    y = -25      # tengkorak
    s.bola(0, y - 4, 40, 23, t, .86); s.bola(0, y + 8, 29, 15, t, .8); 
    for a in (-1, 1):
        s.bola(a * 9.5, y + 12, 43, 5.6, "black", 1, -1.6); s.bola(a * 9.5, y + 16.5, 42.4, 1.6, "bara", 1, 1); s.bola(a * 3.4, y + 21, 32, 1.8, "black", 1.3, -1.4); s.bola(a * 17, y, 29, 6.6, t)
        p = [(a * (19 + 27 * np.sin(q * 1.7)), y - 4, 46 + 38 * q ** 1.5) for q in np.linspace(0, 1, 12)]      # tanduk
        for i, (u, v) in enumerate(zip(p, p[1:])): s.garis(u, v, t, 3, 7.4 - i * .55)
        for i, q in enumerate((4, 9, 14)): s.garis((a * q, y + 21 - i * 3, 24), (a * q * .96, y + 21 - i * 3, 13 + i * 2), t, 4, 2.6)
    s.selatan(-10, 10, y + 9, 4, 24, lambda a, b, w, h: (R["black"][np.where(b < 5, 1, 0)], np.abs(a - w / 2) < 9.5)); s.cahaya(0, y + 20, 38, 80)
    for a in (-1, 1):      # totem dan kulit terentang
        x = a * 44
        for i, r in enumerate(("bark", "bata", "teh", "wood")): s.putar(x, -12, 2 + i * 12, [(0, 5), (2, 6), (9, 6), (12, 5)], r); [s.bola(x + b, -6.4, 10 + i * 12, 1.2, "gold") for b in (-2.4, 2.4)]
        for b in (-1, 1): s.garis((x, -12, 52), (x + b * 11, -12, 58), t, 4, 3)
        s.garis((a * 58, -8, 0), (a * 58, -8, 26), "wood", 4, 1.6); s.garis((a * 72, -8, 0), (a * 72, -8, 26), "wood", 4, 1.6); s.garis((a * 57, -8, 25), (a * 73, -8, 25), "wood", 4, 1.6)
        s.selatan(a * 65 - 6, a * 65 + 6, -7, 5, 24, lambda q, b, w, h: (R["brown"][np.where((q + b // 3) % 5 < 1, 2, 4)], np.abs(q - w / 2) < 4 + 2 * np.sin(b * .8)))
    for a in (-24, 24): s.putar(a, -8, 0, [(0, 4), (4, 6)], "k_batu"); s.busur_api(a, -8, 3, 5, 13)
    return s

def m_lotus():
    """Pagoda giok yang duduk di atas teratai raksasa."""
    s = Kota(10, 5, naik=6); cy = -40
    s.putar(0, cy, 0, [(0, 39), (4, 39)], "marmer"); s.kotak(-79, 79, -78, -2, 0, 2, polos("marmer", 3), lambda a, b, w, h: air(a, b, w, h)); s.bidang(-76, 76, -76, -4, 3, air, "marmer", 3)
    for n, r, h, k in ((14, 37, 15, 3), (12, 30, 22, 4)):      # kelopak
        for i in range(n):
            th = (i + (n == 12) * .5) / n * TAU + .12; u, v = np.meshgrid(np.linspace(-1, 1, 40), np.linspace(0, 1, 46)); lb = 9.5 * np.sqrt(np.clip(np.sin(np.clip(v * .82 + .13, 0, 1) * np.pi), 0, 1)); rr = r - 7 + 11 * np.sin(v * 1.7)
            dx, dy = np.cos(th), np.sin(th); q = np.clip(np.round(k - .6 + v * 1.8 - np.abs(u) * .7 + (dy - dx) * .5), 1, 5).astype(int); q = np.where(np.abs(u) < .06, np.maximum(q - 1, 1), q)
            s.add(rr * dx - u * lb * dy, cy + rr * dy + u * lb * dx, 4 + h * v ** 1.2, R["kelopak"][q])
    s.putar(0, cy, 4, [(0, 26), (12, 27)], "giok"); s.cakram(0, cy, 16.4, 27, "marmer", 4); z = 16
    s.susun(20, cy - 19, cy + 18, z, [30, 19, 17], "giok", ["wmw", "www", "ww"], "ww", sx=3.5, sy=3.5, ha=12, hp=24, lb=8, kulit="marmer", tiang="teal")
    s.putar(0, cy, 119, [(0, 5), (3, 6), (7, 2), (10, 3.6), (18, .4)], "gold")
    for a in (-1, 1):
        for b in (-62, -20): s.kerucut(a * 60, b, 11, 27, 13, "giok", 16, 2); s.putar(a * 60, b, 2, [(0, 9), (3, 9)], "marmer"); [s.tabung(a * 60 + 7 * np.cos(q), b + 7 * np.sin(q), 1.1, 5, 28, "teal") for q in np.arange(4) * TAU / 4 + .785]; s.lentera(a * 60, b + 6, 20, "kelopak")
    for x, y in ((-44, -10), (-34, -5), (46, -9), (36, -6), (-70, -40), (69, -42), (-48, -68)): s.cakram(x, y, 3.8, 5, "bamboo", 3, f=lambda a, b, q: R["bamboo"][np.where(q > 4, 2, 4)]); s.bola(x + 1, y, 6, 2.4, "kelopak", 1, .6)
    s.kotak(-7, 7, -8, 0, 0, 5, polos("marmer", 3), papan("marmer", True)); s.undak(-6, 6, -13, 12, "marmer")
    return s

def m_nether():
    """Bulan sabit ungu di atas gerbang makam, menara runcing mengapit."""
    s = Kota(10, 5, naik=9); u = "ungu_gelap"; b = "besi"
    s.kotak(-79, 79, -79, -14, 0, 6, balok(b, 13, 5), ubin(b)); s.kotak(-70, 70, -76, -20, 6, 12, balok(b, 13, 5), ubin(b)); z = 12
    s.susun(44, -72, -32, z, [36, 18], u, ["wwmww", "wwww"], "ww", sx=13, sy=5, ha=16, hp=30, lb=9, kulit=b, tiang=u, kaca="purple")
    for a in (-1, 1):
        for x, y, h in ((a * 60, -30, 72), (a * 60, -64, 92)): s.putar(x, y, z, [(0, 11), (6, 9), (h * .6, 7), (h * .62, 9), (h * .68, 9)], b); s.kerucut(x, y, 12, z + h * .68, h * .42, u, 14, 3, False); s.selatan(x - 2, x + 2, y + 9, z + h * .3, z + h * .3 + 11, polos("purple", 4)); s.cahaya(x, y + 9, z + h * .35, 40)
        s.putar(a * 22, -7, 0, [(0, 5), (4, 3), (12, 2.4), (14, 5)], b); s.busur_api(a * 22, -7, 13, 4, 13, "purple")
        s.kain(a * 34 - 5, a * 34 + 5, -23, z + 6, z + 32, "ungu", .8); s.panji(a * 44 - 5, -6, 0, 50, u, 11, 26, False)
    t, r = np.meshgrid(np.linspace(0, TAU, 500), np.linspace(0, 22, 70)); x, h = r * np.cos(t), r * np.sin(t); m = np.hypot(x - 8, h - 6) > 17.5
    for d in np.arange(-1.6, 1.7, .4): s.add(x, -52 + d, z + 118 + h, R["ungu"][np.clip(np.round(4 - (r > 20) * 1.4 + (x < -8)), 1, 5).astype(int)], m)
    s.cahaya(0, -50, z + 118, 100); s.garis((-6, -52, z + 88), (-6, -52, z + 98), "gold", 3, 3); s.undak(-12, 12, -20, z, b)
    s.kotak(-9, 9, -31.6, -30, z, z + 2, polos("purple", 4)); s.cahaya(0, -26, z + 14, 90)
    return s

def m_thunder():
    """Genderang guntur setinggi atap, dijaga tonggak petir."""
    s = Kota(10, 5, naik=7); z, _ = s.alas(9, "k_batu", tg=0, tepi=20); a2 = "ungu"
    s.susun(64, -76, -42, z, [32, 17], a2, ["wdwwwdw", "wwwww"], "ww", sx=14, sy=4, ha=14, hp=26, lb=9, tiang="redwood")
    y = -26; c = z + 27      # genderang
    for q in np.arange(-8, 8.1, .5): s.cincin(0, y + q, c, 22 + 2.4 * (1 - (q / 8) ** 2), 3, "redwood", hias=lambda th, u, k, q=q: np.where((np.abs(abs(q) - 6.4) < .4) & (np.sin(th * 24) > .3), 5, np.minimum(k, 4)))
    u, h = np.meshgrid(np.arange(-22, 22, .35), np.arange(-22, 22, .35)); q = np.hypot(u, h); th = np.arctan2(h, u); pusar = (q > 5) & (q < 15) & (np.sin(th * 3 + q * .55) > .35)
    s.add(u, y + 8.6, c + h, np.where(pusar[..., None], R["ungu"][2], np.where(((q > 19) & (np.floor(th * 7) % 2 == 0))[..., None], R["gold"][4], R["plaster"][np.where(q < 4, 2, np.where(u + h < 0, 4, 5))])), q < 22)
    for a in (-1, 1):
        s.garis((a * 25, y - 5, z), (a * 14, y, c - 14), "redwood", 3, 4); s.garis((a * 25, y + 5, z), (a * 14, y + 2, c - 14), "redwood", 4, 4); s.garis((a * 34, y + 6, z + 2), (a * 30, y + 9, z + 26), "wood", 4, 2.4); s.bola(a * 30, y + 9, z + 28, 3.6, "cloth_r")
        for x, yy, t in ((a * 70, -12, 70), (a * 48, -9, 54)):
            s.kotak(x - 4, x + 4, yy - 4, yy + 4, 0, 6, polos("k_batu", 3), polos("k_batu", 4)); s.putar(x, yy, 6, [(0, 3), (t * .8, 1.6), (t, 1)], "perunggu"); [s.cincin(x, yy, 6 + t * q, 5 - q * 2, 1.4, "gold", "xy") for q in (.35, .55, .75)]; s.kristal(x, yy, t + 4, 3, 12, "bolt"); s.cahaya(x, yy, t + 8, 60)
        p, r = (a * 70, -12, 72), (a * 48, -9, 58); m = (a * 59, -10, 58); s.garis(p, (a * 63, -10, 70), "bolt", 4, 1); s.garis((a * 63, -10, 70), m, "bolt", 4, 1); s.garis(m, r, "bolt", 4, 1); s.lentera(a * 48, -36, z + 20)
    s.undak(-12, 12, -18, z)
    return s

def m_star():
    """Kubah pengamat langit dengan bola armilari emas di puncaknya."""
    s = Kota(10, 5, naik=6); z, _ = s.alas(8, tg=22, tepi=16); cy = -44; a2 = "k_atap2"
    for a in (-1, 1): s.ruang(a * 56 - 17, a * 56 + 17, -70, -34, z, 27, "wdw", "ww"); s.genteng(a * 56 - 23, a * 56 + 23, -76, -28, z + 25, 18, a2, 20)
    jd = lambda c, t, zz, k: np.where(((np.floor(zz) % 6 == 0) | (zz > 38))[..., None], R["k_batu"][np.clip(k - 1, 0, 5)], c)
    s.putar(0, cy, z, [(0, 31), (40, 29)], "k_batu", jd); s.putar(0, cy, z + 40, [(0, 32), (3, 32), (4, 29), (6, 29)], "gold")
    for a in np.linspace(.35, np.pi - .35, 5):
        if abs(a - np.pi / 2) > .3: x, y = 30.4 * np.cos(a), cy + 30.4 * np.sin(a); s.kotak(x - 3, x + 3, y - 1, y + 1, z + 14, z + 28, polos("gold", 4)); s.cahaya(x, y, z + 20, 44)
    s.selatan(-8, 8, cy + 31.6, z, z + 24, lambda a, b, w, h: (np.where((np.hypot(a - w / 2, np.maximum(b - 15, 0)) > 6)[..., None], R["gold"][4], np.where((np.abs(a - w / 2) < 1)[..., None], R["black"][0], R["nila"][3])), np.hypot(a - w / 2, np.maximum(b - 15, 0)) < 8))
    t, u = np.meshgrid(np.linspace(0, TAU, 420), np.linspace(0, np.pi / 2, 130)); nx, ny, nz = np.cos(t) * np.cos(u), np.sin(t) * np.cos(u), np.sin(u)      # kubah berbintang
    k = np.clip(np.round(2.6 + 2 * (-.35 * nx + .45 * ny + .7 * nz)), 1, 4).astype(int); rusuk = np.abs(np.sin(t * 6)) * np.cos(u) < .05; bt = acak(np.floor(t * 20), np.floor(u * 26)) > .965; celah = (np.abs(nx) < .16) & (ny > .1) & (nz < .97)
    s.add(29 * nx, cy + 29 * ny, z + 46 + 27 * nz, np.where(celah[..., None], np.where((np.abs(nx) > .12)[..., None], R["gold"][4], R["black"][1]), np.where(rusuk[..., None], R["gold"][3], np.where(bt[..., None], R["gold"][5], R["k_atap2"][k]))))
    s.garis((0, cy + 12, z + 58), (0, cy + 36, z + 84), "gold", 3, 6); s.garis((0, cy + 32, z + 80), (0, cy + 42, z + 91), "perunggu", 3, 8)      # teropong
    c = z + 98; s.putar(0, cy, z + 72, [(0, 5), (4, 3), (12, 1.6)], "gold"); s.bola(0, cy, c, 5.4, "bolt", 1, .6); s.cincin(0, cy, c, 18, 2, "gold", "xz"); s.cincin(0, cy, c, 15.6, 2, "gold", "xy"); s.cincin(0, cy, c, 17, 1.8, "perunggu", "miring"); s.cahaya(0, cy, c, 110)
    for a in (-1, 1): s.kotak(a * 30 - 5, a * 30 + 5, -11, -2, 0, 6, polos("k_batu", 3), polos("k_batu", 4)); s.cincin(a * 30, -6, 14, 7, 1.6, "gold", "miring"); s.bola(a * 30, -6, 14, 2.6, "bolt"); s.panji(a * 52 - 5, -6, 0, 48, "nila", 11, 24)
    return s

def m_frost():
    """Bulu-bulu es mengembang seperti sayap di belakang istana putih."""
    s = Kota(10, 5, naik=9); z, _ = s.alas(9, "es", tg=20, tepi=18); e = "es"
    for a in (-1, 1):
        for i in range(7):      # sayap
            q = i / 6; x = a * (15 + 6.4 * i); h = 118 - 72 * q ** 1.3; u, v = np.meshgrid(np.linspace(-1, 1, 34), np.arange(0, h, .4)); w = 7.2 * np.sin(np.clip(v / h * .9 + .1, 0, 1) * np.pi) ** .6; mir = a * (5 + 15 * q) * (v / h) ** 1.4
            k = np.clip(np.round(3.2 + v / h * 1.4 - (u * a > 0) * 1.1 - (np.floor(v + np.abs(u) * 7) % 7 == 0) * .9), 1, 5).astype(int); k = np.where(np.abs(u) < .1, 5, k); s.add(x + mir + u * w, -70 + i * 1.6 + np.abs(u), z + v, R[e][k])
    s.susun(50, -66, -32, z, [34, 18, 14], "k_atap", ["wwwdwww", "wwwww", "www"], "ww", sx=12, sy=4, ha=14, hp=26, lb=9, kulit="marmer", tiang="blue", bawah="blue", kaca="crystal")
    for a in np.linspace(-52, 52, 8): s.tabung(a, -26, 1.9, z, z + 34, e)
    for a in (-1, 1):
        for x, h in ((a * 66, 32), (a * 73, 20), (a * 59, 18)): s.kristal(x, -10, 0, h * .17, h, e, a * .05)
        s.bangau(a * 26, -5, 0); s.lampu_batu(a * 40, -7, 0, e); s.lentera(a * 22, -23, z + 22, "crystal"); s.kain(a * 37 - 5, a * 37 + 5, -23, z + 8, z + 30, "blue", .8)
    plakat(s, 0, -23, z + 34, 24, 10)
    return s

def m_sand():
    """Kapal gurun yang kandas dijadikan balai, tenda belang menempel di sampingnya."""
    s = Kota(10, 5); s.atas(-78, 78, -78, -4, .6, lambda a, b, w, h: (R["pasir"][np.where(np.sin(b * .5 + np.sin(a * .08) * 3) > .8, 3, 4)], np.hypot((a - w / 2) / w * 2, (b - h / 2) / h * 2) < 1.12))
    L = 66; cy = -52; a, b = np.meshgrid(np.arange(-L, L, .35), np.linspace(-1, 1, 110)); q = a / L; lb = 20 * np.sqrt(np.clip(1 - np.abs(q) ** 3.4, 0, 1)); top = 26 + 20 * np.abs(q) ** 2.4
    for v in np.arange(0, 1.001, .016): s.add(a, cy + b * lb * np.sqrt(v * .9 + .1), top * v, R["bark"][np.where(np.floor(a / 9 + int(v * 9) * .5) != np.floor((a - 1) / 9 + int(v * 9) * .5), 1, 2 + int(v * 9) % 2 + (v > .92) * 2)], np.abs(b) > .9)
    s.add(a, cy + b * lb, top * .78, R["wood"][np.where(np.floor(b * lb) % 4 == 0, 2, 4)]); s.add(a, cy + b * lb, top, R["gold"][3], np.abs(b) > .96)
    s.ruang(-54, -22, cy - 13, cy + 13, 28, 24, "www", "ww", kulit="wood", tiang="teal"); s.genteng(-61, -15, cy - 20, cy + 20, 50, 16, "k_atap2", 16); s.garis((L - 4, cy, 42), (L + 9, cy, 58), "gold", 3, 4); s.bola(L + 9, cy, 60, 4, "tulang"); s.bola(L + 12, cy + 1, 58, 2.6, "tulang")
    s.tabung(6, cy, 2.2, 22, 118, "wood"); s.garis((-20, cy, 102), (32, cy, 102), "wood", 4, 2)
    s.selatan(-18, 30, cy + 2, 52, 101, lambda u, h, w, H: (np.where((np.abs(np.hypot(u - w / 2, h - 27) - 9) < 1.6)[..., None], R["gold"][4], np.where(((u // 8) % 2 == 0)[..., None], R["cloth_r"][3], R["plaster"][4])), (h > 6 * np.abs(np.sin(u * .32)) + (acak(u // 4, h // 5) > .95) * 30))); s.panji(6, cy, 118, 14, "cloth_r", 14, 9, False)
    for x, y, r, h, rp in ((-46, -20, 19, 15, "k_kain"), (50, -17, 15, 12, "teal")):      # tenda belang
        s.putar(x, y, 0, [(0, r * .84), (h, r * .86)], rp, lambda c, t, zz, k: np.where((np.floor(t / TAU * 20) % 2 == 0)[..., None], c, R["plaster"][np.clip(k + 1, 0, 5)])); u, v = np.meshgrid(np.arange(-r, r, .3), np.arange(-r, r, .3)); d = np.hypot(u, v) / r; th = np.arctan2(v, u); k = np.clip(np.round(2.8 + 1.2 * np.cos(th - 2.2)), 1, 5).astype(int)
        s.add(x + u, y + v * .9, h + r * 1.1 * (1 - np.clip(d, 0, 1)) ** 1.25 - 1, np.where((np.floor(th / TAU * 18) % 2 == 0)[..., None], R[rp][k], R["plaster"][np.clip(k + 1, 0, 5)]), d < 1); s.selatan(x - 4, x + 4, y + r * .88, 0, h - 1, polos("black", 1)); s.bola(x, y, h + r * 1.1, 2, "gold")
    s.selatan(-9, 11, cy + 20.6, 0, 24, lambda u, h, w, H: (np.where((np.hypot(u - w / 2, np.maximum(h - 13, 0)) > 8)[..., None], R["gold"][3], R["black"][1]), np.hypot(u - w / 2, np.maximum(h - 13, 0)) < 10)); s.lentera(-13, cy + 21, 22); s.lentera(15, cy + 21, 22)
    for i in range(4): x = 14 + i * 5; s.garis((x, -24, 0), (x + 3, -26, 13 - i), "tulang", 4, 2.4)
    s.busur_api(6, -10, 1, 5, 12); s.peti(-20, -6, 1, 11, 8, 7, "redwood", "gold"); s.guci(-10, -4, 1, 3, 8, "teal"); s.karung(26, -5, 1, 3.6); s.tong(32, -8, 1)
    return s

def m_crow():
    """Kuil matahari: undakan basal, cakram emas bersinar, sepasang sayap gagak."""
    s = Kota(10, 5, naik=8); b = "k_batu"; z = 0
    for i in range(4): s.kotak(-78 + i * 9, 78 - i * 9, -79 + i * 4, -14 - i * 5, i * 8, i * 8 + 8, balok(b, 13, 8), ubin(b)); s.selatan(-78 + i * 9, 78 - i * 9, -13.6 - i * 5, i * 8 + 6, i * 8 + 8, polos("gold", 3)); s.timur(78.4 - i * 9, -79 + i * 4, -14 - i * 5, i * 8 + 6, i * 8 + 8, polos("gold", 3))
    z = 32
    for k in range(13): q = z * (12.6 - k) / 13; s.kotak(-11, 11, -30 + k * 2, -27.8 + k * 2, 0, max(q, 1), lambda a, h, w, t: (R[b][np.where(h >= t - 1, 5, 2)], None), polos("bara", 2))
    for a in (-1, 1):
        for i in range(8):      # bulu sayap
            q = i / 7; th = .25 + 1.15 * (1 - q); ln = 66 - 26 * q
            u, v = np.meshgrid(np.linspace(-1, 1, 26), np.arange(0, ln, .4)); w = 5 * np.sin(np.clip(v / ln * .86 + .14, 0, 1) * np.pi) ** .5; dx, dz = np.cos(th), np.sin(th); k = np.clip(np.round(3 + v / ln * 1.6 - (u > 0) * 1 - (np.floor(v + np.abs(u) * 5) % 8 == 0)), 1, 5).astype(int)
            s.add(a * (22 + dx * v - dz * u * w), -58 + i * 1.2, z + 40 + dz * v + dx * u * w - q * 14, R["emas" if i % 2 else "gold"][k])
    c = z + 78
    for d in np.arange(-2, 2.1, .4):
        u, h = np.meshgrid(np.arange(-34, 34, .35), np.arange(-34, 34, .35)); q = np.hypot(u, h); th = np.arctan2(h, u); sinar = 24 + 9 * np.abs(((th / TAU * 16) % 1) - .5) * 2
        gagak = (np.hypot(u, h - 1) < 7) | (np.hypot(u - 2, h - 9) < 4) | ((np.abs(h - 4 - np.abs(u) * .5) < 3.2) & (np.abs(u) < 15)) | ((h < -4) & (h > -14) & (np.abs(np.abs(u) - 4) < 1) | (np.abs(u) < 1) & (h < 0) & (h > -15)); m = np.where((q < 22) & gagak, 0, np.where((q > 20) & (q < 23), 1, np.where(q < 20, 2, 3)))
        s.add(u, -60 + d, c + h, np.stack([np.broadcast_to(R["ap"][1], q.shape + (3,)), np.broadcast_to(R["bara"][2], q.shape + (3,)), R["gold"][np.where(u + h * -1 < 0, 5, 4)], R["bara"][np.where(q > 28, 3, 4)]])[m, np.arange(q.shape[0])[:, None], np.arange(q.shape[1])], q < sinar)
    s.cahaya(0, -56, c, 140)
    s.ruang(-32, 32, -56, -36, z, 28, "wwdww", "w", kulit="merah", tiang="k_tiang"); s.genteng(-41, 41, -63, -30, z + 26, 20, "k_atap2", 15, ujung="gold")
    for a in (-1, 1): s.kotak(a * 60 - 6, a * 60 + 6, -30, -19, 8, 16, polos(b, 3), polos(b, 4)); s.putar(a * 60, -24, 16, [(0, 3), (5, 5), (8, 6.4)], "gold"); s.busur_api(a * 60, -24, 22, 7, 22); s.panji(a * 26 - 5, -8, 0, 48, "merah", 11, 26); s.panji(a * 70 - 5, -7, 0, 44, "bara", 11, 22, False); s.tabung(a * 20, -33, 2, z, z + 27, "gold")
    return s

def m_kecil():
    """Aula sekte kecil: rapi, sedikit miring rezekinya. Kainnya abu muda untuk warna sekte."""
    s = Kota(8, 4, naik=5); z, _ = s.alas(7, tg=16, tepi=16)
    s.ruang(-46, 46, -57, -26, z, 30, "wwdww", "ww"); s.genteng(-55, 55, -62, -17, z + 28, 15, "k_atap", 20); s.ruang(-20, 20, -51, -33, z + 37, 13, "www", "w"); s.genteng(-28, 28, -58, -26, z + 48, 20, "k_atap", 14)
    for a in np.linspace(-47, 47, 6): s.tabung(a, -21, 1.7, z, z + 29, s.tiang)
    plakat(s, 0, -19, z + 28, 24, 9)
    for a in (-1, 1): s.kain(a * 28 - 4.5, a * 28 + 4.5, -19.4, z + 7, z + 28, "netral", .8); s.cincin(a * 28, -18.4, z + 18, 2.6, 1.2, "gold"); s.panji(a * 56 - 5, -6, 0, 46, "netral", 11, 24, False); s.lentera(a * 11, -18, z + 18); s.lampu_batu(a * 19, -5, 0, "k_batu")
    s.pohon(-40, -7, 25, 8, "k_pohon"); s.tabung(40, -7, 2, 0, 18, "wood"); [s.garis((40 - 5, -7 + b, q), (40 + 5, -7 - b, q), "wood", 4, 1.4) for q, b in ((8, 2), (13, -2))]      # tonggak latihan
    s.guci(-32, -3, 0, 2.6, 7, "volcano")
    return s
R["ap"] = hx("0b0916 181424 2b2536 453c4c 6a6070 aa9eb0")


KOTA = {      # nama: (pembuat, lebar, dalam)
    "gerbang": (gerbang, 6, 1), "tembok": (tembok, 4, 1), "rumah": (rumah, 5, 3), "rumah2": (rumah2, 4, 3), "toko": (toko, 5, 3), "kedai": (kedai, 5, 3), "lapak": (lapak1, 3, 1), "lapak2": (lapak2, 3, 1), "menara": (menara, 3, 2),
    "kuil": (kuil, 7, 4), "istana": (istana, 14, 6), "paviliun": (paviliun, 4, 3), "balai": (balai, 7, 4), "gudang": (gudang, 5, 3), "sumur": (sumur, 2, 1), "patung": (patung, 2, 1), "dermaga": (dermaga, 6, 3), "barak": (barak, 7, 3),
    "gerbang_y": (lambda: gerbang().balik(6, 1), 1, 6), "tembok_y": (lambda: tembok().balik(4, 1), 1, 4), "rumah_y": (lambda: rumah().balik(5, 3), 3, 5), "rumah2_y": (lambda: rumah2().balik(4, 3), 3, 4), "toko_y": (lambda: toko().balik(5, 3), 3, 5),
    "aula_runtuh": (aula_runtuh, 10, 5), "gapura_runtuh": (gapura_runtuh, 6, 1), "tembok_runtuh": (tembok_runtuh, 4, 1), "tembok_runtuh_y": (lambda: tembok_runtuh().balik(4, 1), 1, 4), "tiang_runtuh": (tiang_runtuh, 3, 1), "sapu": (sapu, 3, 1),
    "pohon_raya": (pohon_raya, 5, 4), "landasan": (landasan, 4, 3), "obor_raya": (obor_raya, 4, 3),
    "panji": (panji, 1, 1), "puing": (puing, 5, 2), "tambang": (tambang, 5, 3), "gubuk": (gubuk, 4, 2), "tenda": (tenda, 5, 2),
}
MARKAS = {      # faksi: (pembuat, provinsi asal)
    "zhao": (m_zhao, "padang"), "azure": (m_azure, "bambu"), "crimson": (m_crimson, "api"), "iron": (m_iron, "gunung"), "ledger": (m_ledger, "padang"), "beast": (m_beast, "rimba"), "lotus": (m_lotus, "bambu"), "nether": (m_nether, "rimba"),
    "thunder": (m_thunder, "padang"), "star": (m_star, "bintang"), "frost": (m_frost, "salju"), "sand": (m_sand, "pasir"), "crow": (m_crow, "api"),
}
TETAP = {"istana": "padang", "panji": "", "pohon_raya": "rimba", "landasan": "gunung", "obor_raya": "api", "aula_runtuh": "", "gapura_runtuh": "", "tembok_runtuh": "", "tembok_runtuh_y": "", "tiang_runtuh": "", "sapu": ""}      # hanya punya satu rupa

def _buat(f, tema=""):
    def g():
        pakai(tema); S.ACAK = np.random.default_rng(21); return f()
    return g
ISO = {f"b_k_{n}": (_buat(f, TETAP.get(n, "")), w, d) for n, (f, w, d) in KOTA.items()}
ISO |= {f"b_m_{n}": (_buat(f, t), 10, 5) for n, (f, t) in MARKAS.items()} | {"b_m_kecil": (_buat(m_kecil), 8, 4)}


def lembar(ke, nama, W=1500, skala=2):
    from PIL import Image
    from palette import ART
    o = Image.new("RGBA", (W, 12000), (98, 142, 88, 255)); x = y = 6; h = 0
    for n in nama:
        a = Image.open(ART / f"{n}.png").convert("RGBA"); a = a.resize((a.width * skala, a.height * skala), 0)
        if x + a.width > W: x = 6; y += h + 8; h = 0
        o.alpha_composite(a, (x, y)); x += a.width + 8; h = max(h, a.height)
    o.crop((0, 0, W, y + h + 8)).convert("RGB").save(ke)


if __name__ == "__main__":
    import sys
    from PIL import Image
    from palette import ART
    import re
    tapak = {n: (int(w), int(d)) for n, w, d in re.findall(r'"(b_[km]_\w+)": Vector2i\((\d+), (\d+)\)', (ART.parent / "world/situs.gd").read_text(encoding="utf-8"))}
    for n, v in tapak.items(): assert ISO[n][1:] == v, f"{n}: tapak {ISO[n][1:]} beda dengan situs.gd {v}"
    a = sys.argv[1:]; ke = None
    if a[:1] == ["--lihat"]: ke, a = a[1], a[2:]
    dasar = "--dasar" in a; a = tuple(q for q in a if q != "--dasar"); jadi = []
    def tulis(f, w, nama):
        s = f(); s.gambar(nama, True); s.depan(nama, s.lebar or w * 16 + 8, s.ky, True); jadi.extend([nama, "iso_" + nama])
    for n, (f, w, d) in ISO.items():
        if a and not n.startswith(a): continue
        tulis(f, w, n); k = n[4:]
        if n.startswith("b_k_") and k not in TETAP or n == "b_m_kecil":
            for t in [] if dasar else list(RUPA)[1:]:
                tulis(_buat(KOTA[k][0] if n != "b_m_kecil" else m_kecil, t), w, f"{n}_{t}")
                for p in ("", "iso_"): assert Image.open(ART / f"{p}{n}_{t}.png").size == Image.open(ART / f"{p}{n}.png").size, f"{p}{n}_{t} beda ukuran"
        print(n, flush=True)
    if ke: lembar(ke, jadi)
