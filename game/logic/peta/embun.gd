extends RefCounted
## Pulau Embun: rumah. Format: CERITA.md dan KONTRAK.md bagian "Banyak peta".
const INFO := {
	"nama": "Pulau Embun", "judul": "Pulau hujan, dan rumah", "buka": "", "di_peta": Vector2(236, 150), "gen": "res://world/world_gen.gd",
	"lv": [["", 0.0, 14.0], ["misi:bara", 3.0, 13.0], ["misi:gurun", 9.0, 9.0], ["misi:asap", 17.0, 5.0], ["misi:naik", 20.0, 4.0]],   # [syarat, tingkat dekat rumah, tambahan sampai tepi peta]; yang terakhir terpenuhi dipakai
	"bangun": "Kau akan terbangun di sekte",
}
const NPCS := {
	"tetua": {"name": "Tetua Ranu", "title": "Penjaga Sekte Embun Pagi", "art": "npc_tetua", "role": "cerita", "ada": {"embun": "!ranu_gugur"},
		"obrol": [["", ["Hujannya bagus hari ini. Duduklah, bangkunya basah."]]]},
	"alkemis": {"name": "Nyai Sekar", "title": "Alkemis", "art": "npc_alkemis", "role": "racik",
		"obrol": [["", ["Taruh bahannya di situ. Bukan di situ."]], ["misi:berlayar", ["Kau kelihatan kurus. Semua orang yang pulang dari laut kelihatan kurus. Taruh bahannya di situ."]],
			["sesudah:ambar", ["Kau sudah tahu soal Melati. Baik. Sekarang kita berdua bisa berhenti pura-pura aku cuma cerewet."]], ["ranu_gugur", ["Aku masih menyeduh satu cangkir lebih setiap pagi. Jangan dikomentari."]],
			["tamat", ["Aku sudah berhenti menghitung kelopak. Sekarang aku menghitung murid. Lebih berisik."]]]},
	"pedagang": {"name": "Bang Jala", "title": "Pedagang & Pandai Besi", "art": "npc_pedagang", "role": "toko",
		"obrol": [["", ["Lihat-lihat gratis. Menyentuh, setengah harga."]], ["misi:berlayar", ["Perahu Awan sudah kuberi makan. Jangan tanya apa. Dia suka kerupuk."]], ["ranu_gugur", ["Papan namanya berdenging kalau hujan. Do, re. Dua nada saja. Dia pasti mengeluh sumbang."]],
			["tamat", ["Papan baru: 'Penempa Pedang Penjahit Langit'. Harganya ikut naik, tentu saja."]]]},
	"kitab": {"name": "Wira", "title": "Juru Kitab", "art": "npc_kitab", "role": "jurus",
		"obrol": [["", ["Ssst. Sembilan kitab kering. Delapan, sekarang."]], ["misi:berlayar", ["Ceritakan semuanya. Pelan-pelan. Aku menulis dengan tangan yang sering kram."]], ["sesudah:ketua", ["Ketua sekte harus berwibawa. Aku berlatih di depan bebek. Bebeknya menang."]],
			["tamat", ["Bab terakhir selesai. Lalu kutambah satu halaman kosong. Siapa tahu."]]]},
}
const ENEMIES := {}
const K := {}
const SIDE := {}
