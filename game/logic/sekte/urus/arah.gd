extends RefCounted
## Arah sekte: sekumpulan pengaturan jadi. setel memakai kunci "<bidang>:<id>", termasuk _bobot (bagian anggaran 0..5) dan _tingkat (0 mati, 1 usul dulu, 2 jalan sendiri).
const ARAH := {
	"seimbang": {"n": "Seimbang", "t": "Semua bidang jalan bersama. Cocok kalau kamu belum tahu mau ke mana.", "setel": {"pembangun:_bobot": 4}},
	"makmur": {"n": "Makmur", "t": "Uang dulu. Kios, karavan, dan daerah penghasil didahulukan.", "setel": {
		"pembangun:_bobot": 4, "pembangun:dulu": "dagang", "pedagang:_bobot": 3, "pedagang:gaya": "cepat", "pedagang:sisa": 10, "wilayah:_bobot": 3, "wilayah:resah": 40,
		"bengkel:untung": 10, "misi:cari": "uang", "pelatih:latih": 10, "pelatih:promosi": "dalam",
		"panglima:_bobot": 1, "panglima:sasaran": "kaya", "diplomat:_bobot": 1, "diplomat:sekutu": 2, "diplomat:hadiah": 1000, "diplomat:perang": 0}},
	"kultivasi": {"n": "Kultivasi", "t": "Murid sedikit tapi kuat. Latihan, pil, dan guru didahulukan.", "setel": {
		"pembangun:_bobot": 4, "pembangun:dulu": "murid", "pelatih:_bobot": 3, "pelatih:latih": 50, "pelatih:promosi": "tetua", "pelatih:sisa": 0, "gerbang:bakat": 50, "gerbang:longgar": "bakat",
		"bengkel:stok_pil": 10, "bengkel:langka": true, "pedagang:beli": 2, "pedagang:_bobot": 3, "misi:cari": "jasa", "panglima:_bobot": 1, "wilayah:_bobot": 1, "diplomat:_bobot": 1, "diplomat:perang": 0}},
	"damai": {"n": "Persahabatan", "t": "Merangkul sekte lain dengan hadiah dan dagang. Perang jalan terakhir.", "setel": {
		"diplomat:_bobot": 5, "diplomat:sekutu": 8, "diplomat:hadiah": 10000, "diplomat:hemat": 8, "diplomat:perang": 0, "diplomat:damai": 2, "pembangun:_bobot": 3, "panglima:_bobot": 1, "wilayah:resah": 20, "misi:cari": "nama"}},
	"perang": {"n": "Penaklukan", "t": "Prajurit, benteng, dan daerah baru didahulukan.", "setel": {
		"panglima:_bobot": 5, "panglima:sikap": 2, "panglima:isi": 100, "panglima:rumah": 10, "panglima:peluang": 65, "panglima:seminggu": 4, "wilayah:_bobot": 2, "wilayah:perbatasan": 20, "wilayah:dalam": 5, "wilayah:rumah": 0, "pembangun:_bobot": 4, "pembangun:dulu": "pertahanan",
		"diplomat:_bobot": 1, "diplomat:gaya": "lawan", "diplomat:sekutu": 1, "diplomat:perang": 2, "diplomat:unggul": 150, "gerbang:bakat": 15, "pelatih:pil": "kuat", "bengkel:stok_alat": 4, "pedagang:beli": 2}},
	"bertahan": {"n": "Bertahan", "t": "Tutup gerbang, perkuat benteng, dan simpan uang untuk masa sulit.", "setel": {
		"bendahara:cadangan": 10, "gerbang:_tingkat": 0, "panglima:_bobot": 4, "panglima:sikap": 0, "panglima:isi": 100, "wilayah:_bobot": 4, "wilayah:benteng": 5, "wilayah:perbatasan": 60, "wilayah:kemajuan": 4,
		"pembangun:_bobot": 4, "pembangun:dulu": "pertahanan", "pedagang:_bobot": 1, "pedagang:risiko": 10, "diplomat:_bobot": 1, "diplomat:perang": 0, "diplomat:damai": 2, "misi:bahaya": 0, "misi:rumah": 10}},
}
