extends RefCounted
## Bandar Seribu Lentera. Format: CERITA.md dan KONTRAK.md bagian "Banyak peta".
const INFO := {
	"nama": "Bandar Seribu Lentera", "judul": "Kota yang tidak memadamkan lentera", "buka": "misi:berlayar", "di_peta": Vector2(120, 196), "gen": "res://world/gen_lentera.gd",
	"lv": [["", 6.0, 5.0], ["misi:gurun", 14.0, 5.0], ["misi:naik", 20.0, 4.0]], "musik": "lentera", "bangun": "Kau akan terbangun di dermaga Bandar",
}
const ITEMS := {
	"suluh": {"name": "Minyak Suluh", "kind": "bahan", "buy": 0, "sell": 6, "desc": "Menyala biru. Berbau laut dan kenangan orang lain."},
}
const NPCS := {
	"laras": {"name": "Laras", "title": "Penari Lentera", "art": "npc_laras", "role": "cerita", "suka": {"lotus": 1}, "ada": {"lentera": "sebelum:karam | tamat", "pasir": "misi:cacing & sebelum:cacing", "embun": "laras_pulang"}, "obrol": [["", ["Kau lagi. Aku mulai curiga kau suka tempat ini."]]]},
	"sumi": {"name": "Nakhoda Sumi", "title": "Syahbandar", "art": "npc_sumi", "role": "cerita", "obrol": [["", ["Tambat yang benar, dan jangan menetes di atap orang."]]]},
	"lodra": {"name": "Pak Lodra", "title": "Penjual Mi Malam", "art": "npc_lodra", "role": "toko", "obrol": [["", ["Mi kuah. Pedas atau sedih?"]]]},
}
const ENEMIES := {
	"arwah": {"name": "Arwah Pelaut", "xp": 1.6}, "kepiting": {"name": "Kepiting Karang", "xp": 1.6}, "lentera_liar": {"name": "Lentera Liar", "xp": 1.7},
	"karam": {"name": "Nakhoda Karam", "xp": 16.0, "boss": true, "syarat": "misi:karam", "sekali": true, "lv": 11},
}
const K := {}
const SPAWN := {}
const SIDE := {}
