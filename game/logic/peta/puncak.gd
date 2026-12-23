extends RefCounted
## Puncak Sembilan Salju. Format: CERITA.md dan KONTRAK.md bagian "Banyak peta".
const INFO := {
	"nama": "Puncak Sembilan Salju", "judul": "Tiga ratus tahun terlambat bangun", "buka": "misi:puncak", "di_peta": Vector2(226, 40), "gen": "res://world/gen_puncak.gd",
	"lv": [["", 18.0, 3.0], ["misi:naik", 21.0, 3.0]], "musik": "puncak", "bangun": "Tuan Salju menyeretmu ke teras istana, sambil minta maaf. Kau akan terbangun di sana",
}
const NPCS := {
	"kirana": {"name": "Kirana", "title": "Penjaga Nadi Salju", "art": "npc_kirana", "role": "cerita", "suka": {"flame": 1}, "ada": {"puncak": "kenal_kirana & sebelum:asap", "embun": "sesudah:asap"}, "obrol": [["", ["Halo. Aku sudah lebih baik dalam menyapa. Kau perhatikan?"]]]},
	"tuan_salju": {"name": "Tuan Salju", "title": "Kepala Pelayan Istana", "art": "npc_tuan_salju", "role": "toko", "obrol": [["", ["Mohon bersihkan alas kaki."]]]},
}
const ENEMIES := {
	"prajurit_es": {"name": "Prajurit Es", "xp": 2.1}, "beruang": {"name": "Beruang Gletser", "xp": 2.2}, "peri_salju": {"name": "Peri Salju", "xp": 1.8},
	"permaisuri": {"name": "Permaisuri Beku", "xp": 24.0, "boss": true, "syarat": "misi:permaisuri", "sekali": true, "lv": 21},
}
const K := {}
const SPAWN := {}
const SIDE := {}
