extends RefCounted
## Lembah Kabut. Format: CERITA.md dan KONTRAK.md bagian "Banyak peta".
const INFO := {
	"nama": "Lembah Kabut", "judul": "Pedang tidak bertanya", "buka": "misi:kabut", "di_peta": Vector2(330, 84), "gen": "res://world/gen_kabut.gd",
	"lv": [["", 10.0, 4.0], ["misi:gurun", 15.0, 4.0], ["misi:naik", 20.0, 4.0]], "musik": "kabut", "bangun": "Kau akan terbangun di anak tangga kuil",
}
const NPCS := {
	"bayu": {"name": "Bayu", "title": "Pedang Pertama Sekte Pedang Bulan", "art": "npc_bayu", "role": "cerita", "suka": {"ore": 1}, "ada": {"kabut": "sebelum:ambar", "embun": "sesudah:ambar"}, "obrol": [["", ["Punggung lurus. Napas pelan. ...Maaf, kebiasaan."]]]},
	"wulung": {"name": "Guru Wulung", "title": "Ketua Sekte Pedang Bulan", "art": "npc_wulung", "role": "cerita", "obrol": [["", ["Tehnya pahit. Duduklah kalau tidak keberatan."]]]},
	"suri": {"name": "Suri", "title": "Murid Bermulut Besar", "art": "npc_suri", "role": "toko", "obrol": [["", ["Tahu tidak? Tentu tidak. Makanya kutanya!"]]]},
}
const ENEMIES := {
	"boneka": {"name": "Boneka Pedang", "xp": 1.9}, "laba": {"name": "Laba-laba Bambu", "xp": 1.5}, "rubah_kabut": {"name": "Rubah Kabut", "xp": 1.6},
	"bayu_duel": {"name": "Bayu, Pedang Pertama", "xp": 8.0, "boss": true, "syarat": "misi:duel & sebelum:duel", "sekali": true, "lv": 12},
	"ambar": {"name": "Nyai Ambar, Ekor Sembilan", "xp": 18.0, "boss": true, "syarat": "misi:ambar", "sekali": true, "lv": 14},
}
const K := {}
const SPAWN := {}
const SIDE := {}
