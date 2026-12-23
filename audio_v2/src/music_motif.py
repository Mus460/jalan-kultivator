"""Penilaian kandidat motif: bagian terukur dihitung, 'segar' (0-3) penilaian komponis (kemiripan yang ia kenali)."""
from music_engine import tune
K = {"K1 Embun": ("3/.5 6/.5 5/1 2'/1.5 1'/.5 | 6/4", 3), "K2 Rindu": ("5/1 3'/1 2'/.5 1'/1.5 | 6/4", 0), "K3 Tangga": ("6/.5 1'/.5 2'/1 3'/1 5'/1 | 3'/4", 1),
     "K4 Turun": ("1'/1 6/1 5/1 3/1 | 5/4", 1), "K5 Lompat": ("6/.5 3'/1 2'/.5 6/1 1'/1 | 5/4", 2), "K6 Desa": ("3/.5 5/.5 6/1 5/1 3/1 | 2/4", 0), "K7 Angin": ("5/.5 2'/1 1'/.5 3'/2 | 2'/2 6/2", 2)}
print("| Kandidat | Notasi angka | Jangkauan | Lompat (≥4 st) | Lompat lalu balik arah | Naik-lalu-turun | Irama khas | Mendarat di D & Bm | Segar | Jumlah |\n|---|---|---|---|---|---|---|---|---|---|")
for n, (t, new) in K.items():
    ns = tune(t); m = [x[2] for x in ns]; iv = [b - a for a, b in zip(m, m[1:])]; rg = max(m) - min(m); lp = [i for i, v in enumerate(iv) if abs(v) >= 4]
    sc = [2 if 7 <= rg <= 12 else 1 if rg < 14 else 0, min(len(lp), 2), 2 if lp and all(i + 1 < len(iv) and iv[i] * iv[i + 1] < 0 and abs(iv[i + 1]) <= 3 for i in lp) else 0, 2 if 0 < m.index(max(m)) < len(m) - 1 and m[-1] < max(m) else 0, min(2, len({x[1] for x in ns[:-1]}) - 1), 2 if m[-1] % 12 in (11, 2) or m[-1] % 12 == 6 else 1, new]
    print(f"| {n} | {t.replace('|', '¦')} | {rg} st → {sc[0]} | {len(lp)} → {sc[1]} | " + " | ".join(map(str, sc[2:])) + f" | **{sum(sc)}** |")
