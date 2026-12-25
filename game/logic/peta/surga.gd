extends RefCounted
## Heavenly Court, surga yang kosong: putih, bersih, luas, dan tidak ada tempat duduk. Itu disengaja (bab 20); jangan menambah bangku di sini.
const INFO := {
	"nama": "Heavenly Court", "judul": "Bersih, luas, dan tidak ada yang duduk", "buka": "misi:ke_langit", "di_peta": Vector2(330, 22), "gen": "res://world/gen_surga.gd",
	"lv": [["", 82.0, 4.0]], "musik": "langit", "bangun": "Seseorang memindahkanmu ke gerbang, meluruskan bajumu, lalu mengepel bekas jatuhmu. Kamu akan terbangun di sana",
	"cuaca": {"hujan": "cerah", "badai": "berawan", "salju": "cerah", "debu": "cerah", "kabut": "berawan"},
	"air": [Vector3(1.0, 1.0, 1.0), Vector3(0.97, 0.99, 1.0), Vector3(0.93, 0.97, 1.0), Vector3(0.87, 0.94, 1.0), Vector3(0.78, 0.89, 0.98), Vector3(0.66, 0.80, 0.95)],
	"gambar": {"b_surga_gerbang": Vector2i(176, 136), "b_surga_balai": Vector2i(192, 136), "b_surga_arsip": Vector2i(112, 152), "b_surga_pilar": Vector2i(24, 88), "b_surga_mimbar": Vector2i(176, 152),
		"b_surga_timbangan": Vector2i(72, 80), "b_surga_orang1": Vector2i(24, 56), "b_surga_orang2": Vector2i(24, 56), "b_surga_orang3": Vector2i(24, 56), "b_surga_orang4": Vector2i(24, 56)},
}
const ENEMIES := {
	"prajurit_langit": {"name": "Heavenly Guard", "xp": 2.2}, "juru_catat": {"name": "Celestial Clerk", "xp": 2.0}, "singa_giok": {"name": "Jade Lion", "xp": 2.9}, "burung_fajar": {"name": "Dawn Phoenix", "xp": 2.0},
	"qilin_langit": {"name": "Court Qilin", "xp": 7.0},
	"lingxiao": {"name": "Ling Xiao, the Spotless Envoy", "xp": 34.0, "boss": true, "syarat": "misi:lingxiao", "sekali": true, "lv": 83},
	"yuncang": {"name": "Yun Cang, Voice of Heaven", "xp": 40.0, "boss": true, "syarat": "misi:yuncang", "sekali": true, "lv": 84},
}
const K := {
	"prajurit_langit": {"skrip": "res://actors/musuh/satwa.gd", "laku": "rogue", "elemen": "petir", "tex": Vector2i(24, 32), "hp": 2.4, "dmg": 1.1, "spd": 84.0, "stones": 40, "res": {"petir": 0.4, "tanah": 1.3}, "jurus": ["jalur", "zigzag"], "kawan": 2},
	"juru_catat": {"skrip": "res://actors/musuh/satwa.gd", "laku": "fox", "elemen": "angin", "tex": Vector2i(30, 40), "hp": 1.5, "dmg": 0.95, "spd": 78.0, "res": {"api": 1.5, "angin": 0.4}, "jurus": ["kipas", "panggil", "kelip"], "apung": true, "jatuh": {"embun_awan": 0.12}},
	"singa_giok": {"skrip": "res://actors/musuh/satwa.gd", "laku": "golem", "elemen": "tanah", "tex": Vector2i(48, 42), "hp": 3.2, "dmg": 1.7, "spd": 42.0, "res": {"phys": 0.5, "tanah": 0.4, "petir": 1.3}, "jurus": ["timpa", "cincin"], "jatuh": {"embun_awan": 0.12}},
	"burung_fajar": {"skrip": "res://actors/musuh/satwa.gd", "laku": "fox", "elemen": "api", "tex": Vector2i(44, 40), "hp": 1.6, "dmg": 1.0, "spd": 100.0, "res": {"api": 0.1, "es": 1.5}, "jurus": ["hujan", "pulih", "napas"], "apung": true, "jatuh": {"embun_awan": 0.12}},
	"qilin_langit": {"skrip": "res://actors/musuh/satwa.gd", "laku": "boar", "elemen": "petir", "tex": Vector2i(52, 44), "hp": 6.4, "dmg": 1.45, "spd": 92.0, "mass": 4.0, "poise": 0.5, "res": {"petir": 0.1, "api": 0.8, "tanah": 1.2}, "jurus": ["zigzag", "hujan", "cincin"],
		"langka": true, "core": 2.0, "stones": 120, "jatuh": {"embun_awan": 2.0}},
	"lingxiao": {"laku": "rogue", "elemen": "petir", "skrip": "res://actors/musuh/lingxiao.gd", "tex": Vector2i(40, 48), "hp": 600.0, "dmg": 1.9, "spd": 92.0, "sight": 230.0, "r": 10.0, "mass": 6.0, "poise": 9.0,
		"res": {"petir": 0.3, "tanah": 1.2}, "stones": 300, "core": 4.0},
	"yuncang": {"laku": "rogue", "elemen": "angin", "skrip": "res://actors/musuh/yuncang.gd", "tex": Vector2i(44, 52), "hp": 900.0, "dmg": 1.3, "spd": 86.0, "sight": 240.0, "r": 11.0, "mass": 9.0, "poise": 9.0,
		"res": {"angin": 0.4, "tanah": 0.6, "api": 1.1}, "stones": 400, "core": 5.0},
}
const SPAWN := {
	1: {"singa_giok": 4, "juru_catat": 4, "burung_fajar": 4, "prajurit_langit": 3, "qilin_langit": 1}, 2: {"burung_fajar": 6, "juru_catat": 3, "singa_giok": 3, "prajurit_langit": 2, "qilin_langit": 1},
	3: {"burung_fajar": 4, "juru_catat": 4, "prajurit_langit": 3}, 4: {"prajurit_langit": 6, "singa_giok": 4, "juru_catat": 3, "qilin_langit": 1}, 5: {"juru_catat": 5, "prajurit_langit": 4, "burung_fajar": 3, "qilin_langit": 1},
	0: {"prajurit_langit": 3, "burung_fajar": 3}, 6: {"prajurit_langit": 5, "juru_catat": 2}, 11: {"burung_fajar": 5, "singa_giok": 4, "juru_catat": 3, "qilin_langit": 1},
}
