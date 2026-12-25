extends RefCounted
## Arah sekte: sekumpulan pengaturan jadi. setel memakai kunci "<bidang>:<id>", termasuk _bobot (bagian anggaran 0..5) dan _tingkat (0 mati, 1 usul dulu, 2 jalan sendiri).
const ARAH := {
	"seimbang": {"n": "Seimbang", "t": "Semua bidang jalan bersama. Cocok kalau kamu belum tahu mau ke mana.", "setel": {}},
	"makmur": {"n": "Makmur", "t": "Uang dulu. Kios, karavan, dan daerah penghasil didahulukan.", "setel": {"pedagang:_bobot": 4, "wilayah:_bobot": 3, "panglima:_bobot": 1}},
	"kultivasi": {"n": "Kultivasi", "t": "Murid sedikit tapi kuat. Latihan, pil, dan guru didahulukan.", "setel": {"pelatih:_bobot": 4, "gerbang:_bobot": 1, "panglima:_bobot": 1}},
	"damai": {"n": "Persahabatan", "t": "Merangkul sekte lain dengan hadiah dan dagang. Perang jalan terakhir.", "setel": {"diplomat:_bobot": 4, "panglima:_bobot": 1}},
	"perang": {"n": "Penaklukan", "t": "Prajurit, benteng, dan daerah baru didahulukan.", "setel": {"panglima:_bobot": 5, "wilayah:_bobot": 3, "diplomat:_bobot": 1}},
	"bertahan": {"n": "Bertahan", "t": "Tutup gerbang, perkuat benteng, dan simpan uang untuk masa sulit.", "setel": {"panglima:_bobot": 4, "wilayah:_bobot": 4, "pedagang:_bobot": 1, "bendahara:cadangan": 10}},
}
