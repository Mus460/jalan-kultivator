extends RefCounted
## Data delapan jenis senjata (JURUS.md bagian 4). Yang menjalankan serangannya: actors/senjata_aksi.gd.
## combo: [lama, saat kena, pengali atk, jangkauan, terjang, bentuk]; busur menambah satu kolom: lama tali ditarik untuk sampai ke langkah itu.
## bentuk: tebas (sabit di depan) | tusuk (garis menembus) | hantam (lingkaran di depan) | kibas (kipas lebar) | panah | nada (mengejar).
## Daya per detik ke satu sasaran diam dijaga dalam 15% dari pedang oleh tests/test_senjata.gd: ubah lama dan pengali bersama-sama.
const AWALAN := {"ped": "pedang", "gol": "golok", "tom": "tombak", "pal": "palu", "kip": "kipas", "bus": "busur", "bel": "belati", "kec": "kecapi"}      # tiga huruf pertama id barang
const SENJATA := {
	"pedang": {"n": "Jian", "sifat": "Seimbang. Pukulan penutupnya memantulkan peluru.", "lemah": "Tidak menonjol di apa pun.",
		"combo": [[0.24, 0.08, 1.0, 31.0, 95.0, "tebas"], [0.24, 0.08, 1.1, 33.0, 95.0, "tebas"], [0.38, 0.14, 2.0, 41.0, 210.0, "tebas"]], "angka": {}},
	"golok": {"n": "Saber", "sifat": "Keras. Pukulan penutupnya membuka luka, dan musuh yang luka makin sakit kalau bergerak.", "lemah": "Jangkauannya pendek.",
		"combo": [[0.30, 0.11, 1.25, 26.0, 80.0, "tebas"], [0.30, 0.11, 1.35, 26.0, 80.0, "tebas"], [0.46, 0.18, 2.1, 30.0, 170.0, "tebas"]], "angka": {"gerak": 0.45}},
	"tombak": {"n": "Spear", "sifat": "Jauh, dan menembus semua yang berbaris di depannya.", "lemah": "25% lebih lemah kalau tiga musuh atau lebih sudah menempel.",
		"combo": [[0.32, 0.11, 1.3, 62.0, 60.0, "tusuk"], [0.32, 0.11, 1.4, 62.0, 60.0, "tusuk"], [0.46, 0.17, 2.3, 72.0, 150.0, "tusuk"]], "angka": {"kerumun": 0.75}},
	"palu": {"n": "War Hammer", "sifat": "Bikin pusing. Menghancurkan kulit batu, dinding bumi, dan bongkah bijih.", "lemah": "Sangat lambat.",
		"combo": [[0.62, 0.34, 2.6, 34.0, 60.0, "hantam"], [0.62, 0.34, 2.7, 34.0, 60.0, "hantam"], [0.92, 0.50, 4.6, 40.0, 120.0, "hantam"]], "angka": {"tembus_keras": 0.8}},
	"kipas": {"n": "Iron Fan", "sifat": "Mendorong lebar dan menangkis peluru di tiap kibasan. Jurus angin dan api 15% lebih kuat.", "lemah": "Lukanya kecil.",
		"combo": [[0.28, 0.09, 1.15, 42.0, 40.0, "kibas"], [0.28, 0.09, 1.15, 42.0, 40.0, "kibas"], [0.42, 0.14, 1.9, 48.0, 60.0, "kibas"]], "angka": {"angin_daya": 0.15, "api_daya": 0.15}},
	"busur": {"n": "Bow", "sifat": "Dari jauh. Makin lama talinya ditarik, makin sakit; tarikan penuh menembus dua musuh.", "lemah": "30% lebih lemah sambil jalan, 40% lebih lemah dari dekat.",
		"combo": [[0.30, 0.05, 1.1, 210.0, 0.0, "panah", 0.0], [0.28, 0.05, 3.1, 260.0, -25.0, "panah", 0.45], [0.28, 0.05, 5.6, 330.0, -60.0, "panah", 0.90]], "angka": {"jalan": 0.7, "dekat": 0.6}},
	"belati": {"n": "Twin Daggers", "sifat": "Sangat cepat, 60% lebih sakit dari belakang, dan beracun.", "lemah": "Harus sangat dekat.",
		"combo": [[0.14, 0.05, 0.6, 21.0, 70.0, "tebas"], [0.14, 0.05, 0.6, 21.0, 70.0, "tebas"], [0.14, 0.05, 0.65, 21.0, 70.0, "tebas"], [0.26, 0.08, 1.2, 23.0, 130.0, "tebas"]], "angka": {"belakang": 1.6}},
	"kecapi": {"n": "Guqin", "sifat": "Nadanya mengejar musuh sendiri. Pendamping dan murid 25% lebih kuat selama kamu bermain.", "lemah": "Luka tiap nadanya kecil.",
		"combo": [[0.36, 0.10, 1.5, 200.0, 0.0, "nada"], [0.36, 0.10, 1.5, 200.0, 0.0, "nada"], [0.50, 0.16, 2.3, 200.0, 0.0, "nada"]], "angka": {"semangat": 0.25}},
}
## Kebal dan rentan: jenis musuh dulu, lalu perilaku dasarnya. Paling rendah 0,6 supaya semua senjata tetap bisa menang.
const LAWAN := {
	"wolf": {"golok": 1.2, "palu": 0.85}, "icewolf": {"palu": 1.2, "belati": 0.85}, "boar": {"tombak": 1.3, "belati": 0.8}, "fox": {"busur": 1.3, "palu": 0.8},
	"snake": {"golok": 1.25, "tombak": 1.1, "palu": 0.85}, "golem": {"belati": 0.7, "busur": 0.7, "kipas": 0.8}, "firespirit": {"kipas": 1.4, "kecapi": 1.2, "golok": 0.75, "belati": 0.75},
	"rogue": {"belati": 1.2, "kipas": 0.85}, "wolfking": {"tombak": 1.2, "kipas": 0.8}, "naga": {"busur": 1.25, "tombak": 1.15, "belati": 0.75},
	"karam": {"kecapi": 1.35, "belati": 0.75}, "ambar": {"busur": 1.25, "kipas": 1.15, "palu": 0.75}, "bayu_duel": {"kipas": 1.2, "golok": 0.85}, "cacing": {"palu": 1.25, "golok": 1.15, "belati": 0.7},
	"permaisuri": {"palu": 1.3, "busur": 0.8}, "arga": {"tombak": 1.2, "kecapi": 1.15, "belati": 0.8}, "shuo_duel": {"tombak": 1.2, "golok": 0.85}, "wuming": {"kecapi": 1.3, "belati": 0.75},
	"yanzhuo": {"kipas": 1.3, "golok": 0.8}, "lingxiao": {"golok": 1.2, "kipas": 0.85}, "yuncang": {"palu": 1.15, "busur": 1.15},
}

## Jenis senjata dari id barang; tangan kosong = jian latihan yang dibawa sejak awal.
static func jenis(id: String) -> String: return AWALAN.get(id.left(3), "pedang")
static func angka(j: String, kunci: String) -> float: return SENJATA[j].angka.get(kunci, 0.0)
static func lawan(kind: String, laku: String, j: String) -> float: return LAWAN.get(kind, LAWAN.get(laku, {})).get(j, 1.0)
## Langkah busur untuk tali yang sudah ditarik sekian detik.
static func tarikan(detik: float) -> int: return 2 if detik >= 0.90 else 1 if detik >= 0.45 else 0
