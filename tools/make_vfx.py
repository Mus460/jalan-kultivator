"""Tangga warna VFX -> art/vfx_ramp.png (6 x jumlah palet). Baris = enum Pal di render/vfx/vfx.gd. `python tools/make_vfx.py [folder art]`
Aturan: badan efek bernilai tengah, putih hanya indeks 5 dan sedikit berwarna; merah-jingga 'bahaya' khusus untuk serangan ke pemain."""
import sys
from pathlib import Path
from PIL import Image
from palette import ART, RAMP, _r

PAL = [
    ("api", RAMP["fire"]), ("es", RAMP["ice"]), ("petir", RAMP["bolt"]), ("angin", RAMP["wind"]),
    ("tanah", _r("3a2430 6b4030 a86a34 dba04a f6d384 fff4cc")), ("qi", RAMP["qi"]), ("emas", RAMP["gold"]), ("air", RAMP["water"]),
    ("asap", RAMP["smoke"]), ("hangus", _r("140e1c 1f1724 33222c 6e2a24 f5791f ffcb48")),
    ("bahaya", _r("3a0c22 8f1d24 dc3a2a ff6a3a ffb27a fff0d6")), ("jiwa", _r("0f3d35 1f7a5c 35c08a 7df0b4 c8ffd9 f8fff4")),
    ("baja", _r("2b2f4e 62748f a9bccb e2edf2 fff6d8 fffdf0")), ("api3", _r("3b1260 8a1f7a e23c1e ff8a26 ffd052 fffbe0")),
    ("ungu", _r("1e1240 4a2a8c 7d55c2 b18af0 e0ccff fbf6ff")), ("debu", _r("4a3a45 7d6858 a89272 c9b48c e2d2ac f4ead0")),
    ("es3", _r("1b2470 3a62d0 5fb4f6 a8ecff e4fdff ffffff")), ("petir3", _r("3a1470 7a3ff0 b07cff ffd6ff fff2c4 fffef4")),
    ("angin3", _r("0c4a5a 18908c 3cd6b4 8ff7cf e2ffe0 fffdf0")), ("tanah3", _r("4a1f28 8f4a26 e08a2a ffc64a fff09a fffdf0")),
    ("daun", RAMP["grass"]), ("darah", _r("2d0f2c 6b1836 b0263e e2504c ff9a80 ffe6d6")), ("bunga", RAMP["peach"]),
]

if __name__ == "__main__":
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else ART
    im = Image.new("RGB", (6, len(PAL)))
    for y, (n, r) in enumerate(PAL):
        assert len(r) == 6, n
        lum = [.3 * a + .59 * b + .11 * c for a, b, c in r]
        assert lum == sorted(lum), n      # tangga harus naik: urutan nilai yang membuat bentuk terbaca
        for x, c in enumerate(r):
            im.putpixel((x, y), c)
    im.save(out / "vfx_ramp.png")
