extends RefCounted
## Kota Langit Runtuh. Format: CERITA.md dan KONTRAK.md bagian "Banyak peta".
const INFO := {
	"nama": "Kota Langit Runtuh", "judul": "Pagi yang tidak pernah selesai", "buka": "misi:naik", "di_peta": Vector2(420, 34), "gen": "res://world/gen_langit.gd",
	"lv": [["", 21.0, 3.0]], "musik": "langit", "bangun": "Kelopak-kelopak putih menahan jatuhmu. Kau akan terbangun di tangga kota",
}
const ITEMS := {
	"benang": {"name": "Benang Langit", "kind": "bahan", "buy": 0, "sell": 40, "desc": "Sehelai nadi yang dipintal. Berdenyut seperti pergelangan tangan."},
}
const NPCS := {
	"melati": {"name": "Melati", "title": "Gema di Kota Langit", "art": "npc_melati", "role": "cerita", "ada": {"langit": "sebelum:arga"}, "obrol": [["", ["Pagi. Selalu pagi di sini. Aku sudah bosan sopan pada matahari."]]]},
	"arga": {"name": "Arga", "title": "Murid Pertama", "art": "npc_arga", "role": "cerita", "ada": {"embun": "tamat & akhir_damai"}, "obrol": [["", ["Encer. Aku sudah hampir bisa."]]]},
	"murid": {"name": "Murid Baru", "title": "Kaki kesemutan", "art": "npc_murid", "role": "cerita", "ada": {"embun": "tamat"}, "obrol": [["", ["Guru, kakiku kesemutan. Apa ini pencerahan?"]]]},
}
const ENEMIES := {
	"jubah": {"name": "Jubah Hampa", "xp": 2.2}, "hampa": {"name": "Bayang Hampa", "xp": 1.9}, "patung": {"name": "Patung Bintang", "xp": 2.8},
	"arga": {"name": "Arga, Penahan Langit", "xp": 30.0, "boss": true, "syarat": "misi:arga", "sekali": true, "lv": 24},
}
const K := {}
const SPAWN := {}
const SIDE := {}
