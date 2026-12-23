"""Pastikan penulisan ulang dialog tidak mengubah struktur naskah: python tools/cek_naskah.py [--dasar=<commit>] berkas..."""
import re, subprocess, sys
STR = re.compile(r'"((?:[^"\\]|\\.)*)"|#[^\n]*')
dasar = next((a[8:] for a in sys.argv if a.startswith("--dasar=")), "HEAD")
def teks(s, sebelum):      # kalimat tampil, bukan id/syarat
    return bool(re.search(r'"t": $', sebelum)) or (bool(re.search(r"[A-Z]|\.\.\.", s)) and not re.search(r"[&:]\w|^!", s) and not s.startswith("res://"))
def urai(src):
    isi = []
    def ganti(m):
        if m.group(1) is None: return m.group(0)
        if teks(m.group(1), src[max(0, m.start() - 5):m.start()]):
            isi.append((src[:m.start()].count("\n") + 1, m.group(1), src[max(0, m.start() - 6):m.start()] == '{"t": ')); return "@T"
        return m.group(0)
    return STR.sub(ganti, src), isi
buruk = 0
for f in (a for a in sys.argv[1:] if not a.startswith("--")):
    f = f.replace("\\", "/")
    lama = subprocess.run(["git", "show", f"{dasar}:{f}"], capture_output=True).stdout.decode("utf-8").replace("\r\n", "\n")
    a, ta = urai(lama); b, tb = urai(open(f, encoding="utf-8").read())
    for i, (x, y) in enumerate(zip(a.split("\n"), b.split("\n")), 1):
        if x != y: buruk += 1; print(f"{f}:{i} STRUKTUR berubah\n   - {x.strip()[:300]}\n   + {y.strip()[:300]}")
    if a.count("\n") != b.count("\n"): buruk += 1; print(f, "jumlah baris berkas berubah")
    for n, t, pilih in tb:
        for syarat, pesan in [(len(t) > (110 if pilih else 300), f"terlalu panjang ({len(t)})"), (re.search(r"\b[Kk]au(?!s\b)\w*", t), "masih 'kau'"), ("\u2014" in t, "tanda pisah panjang")]:
            if syarat: buruk += 1; print(f"{f}:{n} {pesan}: {t[:90]}")
    print(f"{f}: {len(tb)} teks, {sum(x[1] == y[1] for x, y in zip(ta, tb))} belum berubah")
sys.exit(buruk > 0)
