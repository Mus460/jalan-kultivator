"""Palet bersama Jalan Kultivator. Cahaya dari KIRI ATAS.
RAMP[nama] = 6 warna RGB gelap -> terang, bayangan bergeser ke biru/ungu, terang ke kuning.
Indeks 0 = garis tepi, 1-2 = bayangan, 3 = dasar, 4 = terang, 5 = kilau (sedikit saja).
"""
from pathlib import Path

ART = Path(__file__).resolve().parent.parent / "game" / "art"
LIGHT = (-0.55, -0.62, 0.56)   # arah menuju cahaya: x kanan, y bawah, z ke penonton


def _r(s):
    return [tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) for h in s.split()]


RAMP = {k: _r(v) for k, v in {
    # alam
    "grass":   "17302f 23503c 34703f 4f9247 7db653 b5d873",
    "forest":  "12262b 1a3d36 27573b 3b7341 5c924a 8eb65c",
    "bamboo":  "1b3328 2c5537 467a3e 6c9f48 9cc45c d2e58c",
    "pine":    "0f2230 16373d 205046 2f6c4d 4a8a58 7aae6c",
    "sand":    "6b4a3f 9a704f c49a63 e0c07d f1db9c fdf2c6",
    "dirt":    "3a2430 5a3a38 7d5743 a07a55 c29f70 e2c897",
    "path":    "4a3a45 6d5a5c 8f7f78 b0a292 cdc2ab e8e0c8",
    "stone":   "24233a 3b3d57 595f79 7f889c a9b3bd d8dfdc",
    "snow":    "4a5a8c 7288b8 a3b9dc cfdff0 ecf5fb ffffff",
    "ash":     "1c1520 2e2430 453841 605055 7f6e6e a89a92",
    "volcano": "1e1020 391a2a 5a2a33 7f4240 a8644f d19570",
    "lava":    "4a0f24 8f1d24 d23f1f f5791f ffbc3a fff0a0",
    "water":   "10234f 183f78 20659c 2f92b8 5fc3d0 b8f0ea",
    "ice":     "24447c 3a72b0 5fa6d6 95d3ee c9f0fa ffffff",
    "crystal": "2a1c66 4a35a8 6c62dc 8f9cf5 bcd6ff f4ffff",
    # bahan
    "wood":    "2c1a28 4a2b30 6e4238 966044 bd8757 e0b67e",
    "bark":    "241a2a 3b2a36 583f42 795a4e 9d7c62 c4a681",
    "roof":    "15223c 1f3a58 2c5a74 3f8088 66a99a a6d3b0",   # genteng hijau-biru sekte
    "redwood": "35102a 611c30 922c33 bf4537 e06f4a f5a573",   # tiang merah
    "plaster": "6a5a70 97869a c0b1b4 e0d5c8 f3ebda fffaf0",
    "gold":    "4d2526 8a4a26 c17d2c eab043 fbdc6e fff8c0",
    "metal":   "20243e 3b4664 62748f 95a9ba c9d7dd ffffff",
    "cloth_r": "2d0f2c 5b1836 8f2540 c23d48 e76d5c fbab85",
    "peach":   "5b2450 93386c c9588a ec85a6 fbb7c4 ffe6e4",
    # tokoh
    "skin":    "5a2a35 9c5548 cd8462 efb488 fbd6ab fff0d2",
    "hair":    "130f22 211c38 34304f 4d4a6c 73759a a5adc6",
    "white":   "3c4270 6a76a6 9dadd0 cfdcec f1f7fa ffffff",   # jubah pemain
    "blue":    "141a44 20336e 2f559c 4481c4 74b3e2 b9e4f7",
    "teal":    "0f2a3a 17494f 226d66 38967c 6cc097 b6e6b8",
    "purple":  "1e1240 38206a 57359a 7d55c2 aa86de dcc3f5",
    "grey":    "27243a 42405a 65647e 8f90a4 bcbfc8 e8eae6",
    "brown":   "2a1626 4a2632 6f3b38 985840 c3814e e8b476",
    "black":   "0b0a18 16152a 25253f 3a3b58 575b7a 8a91a8",
    "fur_wolf": "1f2138 363c58 545f7c 7b8a9f a9b7bf dde4dc",
    "fur_fox": "4a1730 86282f c44a2a ec7c30 fbb04e ffe39a",
    "fur_boar": "23141f 402530 623a38 875644 ae7c58 d6ab7e",
    "scale_g": "0f2b33 16503f 24784a 45a24e 85c95a cdec86",   # ular
    "scale_n": "0a2440 0f4258 146c70 25998a 5cc9a2 b4f2c4",   # naga giok
    "bone":    "5a4450 8c7570 b9a78f ddd0ae f3ead0 fffdf0",
    # efek (dipakai dengan aditif atau biasa)
    "fire":    "5c1030 a81c28 e8461c fb8a20 ffcb48 fff8c8",
    "bolt":    "2b1a78 4f3fd0 7f7cf8 b3b8ff dfeaff ffffff",
    "wind":    "14504e 238474 45b896 80e0b4 bff7d4 f6fff2",
    "qi":      "0f3d6e 1a73a8 2cb0d2 66e0e4 b4faf0 ffffff",
    "smoke":   "2a2740 45425a 67657a 8f8d9c b8b6bc dedcda",
}.items()}

# tanah sesuai urutan enum G di world.gd
GROUND = ["sand", "grass", "forest", "snow", "stone", "ash", "path", "water", "volcano", "wood", "lava", "bamboo"]


def ramp(name):
    return RAMP[name] if isinstance(name, str) else name


def pick(name, v):
    """v 0..1 -> warna ramp tanpa garis tepi (indeks 1..5)."""
    return ramp(name)[1 + max(0, min(4, int(v * 5)))]


def line_of(rgb):
    """Warna garis tepi dari warna isi: gelap, bergeser ke ungu-biru."""
    r, g, b = (int(c) for c in rgb[:3])
    return (int(r * .28 + 8), int(g * .22 + 6), int(b * .36 + 20))


if __name__ == "__main__":   # lembar contoh
    import sys
    from PIL import Image
    im = Image.new("RGB", (6, len(RAMP)))
    for y, r in enumerate(RAMP.values()):
        assert len(r) == 6
        for x, c in enumerate(r):
            im.putpixel((x, y), c)
    im.resize((6 * 40, len(RAMP) * 16), 0).save(sys.argv[1])
