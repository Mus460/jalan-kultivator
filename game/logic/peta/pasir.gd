extends RefCounted
## Gurun Tulang Naga. Format: CERITA.md dan KONTRAK.md bagian "Banyak peta".
const INFO := {
	"nama": "Gurun Tulang Naga", "judul": "Laut yang lupa dirinya", "buka": "misi:gurun", "di_peta": Vector2(70, 92), "gen": "res://world/gen_pasir.gd",
	"lv": [["", 14.0, 4.0], ["misi:naik", 20.0, 4.0]], "musik": "pasir", "bangun": "Kau akan terbangun di tepi oasis",
}
const ITEMS := {
	"air_mata": {"name": "Air Mata Laut", "kind": "bahan", "buy": 0, "sell": 20, "desc": "Sebutir garam yang selalu basah. Tempelkan ke telinga: ombak."},
}
const NPCS := {
	"nadira": {"name": "Nadira", "title": "Kepala Kafilah", "art": "npc_nadira", "role": "toko", "obrol": [["", ["Air dulu. Bicara kemudian."]]]},
	"genta": {"name": "Kakek Genta", "title": "Tukang Air", "art": "npc_genta", "role": "cerita", "obrol": [["", ["Dengar? Ombak. ...Belum? Coba lebih dekat."]]]},
}
const ENEMIES := {
	"kalajengking": {"name": "Kalajengking Kaca", "xp": 1.7}, "mumi": {"name": "Penjaga Kubur", "xp": 2.6}, "elang": {"name": "Elang Pasir", "xp": 1.7},
	"cacing": {"name": "Cacing Purba", "xp": 22.0, "boss": true, "syarat": "misi:cacing", "sekali": true, "lv": 17},
}
const K := {}
const SPAWN := {}
const SIDE := {}
