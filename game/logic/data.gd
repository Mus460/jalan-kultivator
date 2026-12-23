extends RefCounted
## Data tetap: preload("res://logic/data.gd").ITEMS dst. Urutan kunci = urutan tampil.
## Isi tiap peta di logic/peta/<peta>.gd dan misi utama di logic/cerita/bab*.gd digabung di sini. Format cerita: CERITA.md.
const PETA_SKRIP := {
	"embun": preload("res://logic/peta/embun.gd"), "lentera": preload("res://logic/peta/lentera.gd"), "kabut": preload("res://logic/peta/kabut.gd"),
	"pasir": preload("res://logic/peta/pasir.gd"), "puncak": preload("res://logic/peta/puncak.gd"), "langit": preload("res://logic/peta/langit.gd"),
}
const BAB := [preload("res://logic/cerita/bab1.gd"), preload("res://logic/cerita/bab2.gd"), preload("res://logic/cerita/bab3.gd"), preload("res://logic/cerita/bab4.gd"),
	preload("res://logic/cerita/bab5.gd"), preload("res://logic/cerita/bab6.gd"), preload("res://logic/cerita/bab7.gd"), preload("res://logic/cerita/bab8.gd")]
const URUTAN_LAMA := ["pagi", "napas", "sumur", "serigala", "tempa", "jurus", "pasang", "fondasi", "jubah", "raja", "teratai", "inti", "bara", "salju", "jiwa", "golem", "naga", "surat", "dewa"]   # indeks misi di simpanan v1

static var PETA := {}            # id -> INFO
static var ITEMS := _gabung("ITEMS", ITEMS_DASAR)
static var NPCS := _gabung("NPCS", {})
static var ENEMIES := _gabung("ENEMIES", ENEMIES_DASAR)
static var TEMPUR := _gabung("K", {})      # angka tempur musuh peta; musuh dasar ada di actors/enemy_base.gd
static var SIDE := _gabung("SIDE", {})
static var QUESTS := _misi()
static var RECIPES := _resep()

static func _gabung(nama: String, dasar: Dictionary) -> Dictionary:
	var out := dasar.duplicate()
	for p: String in PETA_SKRIP:
		var c: Dictionary = PETA_SKRIP[p].get_script_constant_map()
		PETA[p] = c.INFO
		for k in c.get(nama, {}):
			var v: Dictionary = c[nama][k].duplicate()
			if nama == "SIDE":
				v.merge({"id": k, "peta": p, "npc": v.get("dari", ""), "goal": 1, "what": "", "buka": "", "say": [], "reward": {}, "hati": {}})
				v.merge({"lapor": v.peta})
			out[k] = v
	return out

static func _misi() -> Array:
	var out := []
	for i in BAB.size():
		for q: Dictionary in BAB[i].QUESTS:
			var v := q.duplicate()
			v.merge({"peta": "embun", "what": "", "goal": 1, "say": {}, "reward": {}, "bab": i + 1})
			v.merge({"lapor": v.peta})
			out.append(v)
	return out

static func misi(id: String) -> int:
	for i in QUESTS.size(): if QUESTS[i].id == id: return i
	return -1

## Resep terbuka sejak misi "buka" dimulai; disimpan sebagai indeks di "quest".
static func _resep() -> Dictionary:
	var out := RESEP_DASAR.duplicate(true)
	for id in out: out[id].quest = maxi(0, misi(out[id].buka)) if out[id].buka != "" else 0
	return out


## buy/sell = harga di pedagang (0 = tidak dijual / tidak diterima). kind: bahan | pil | terobosan | uang
const ITEMS_DASAR := {
	"herb": {"name": "Rumput Embun", "kind": "bahan", "buy": 6, "sell": 2, "desc": "Tumbuh di padang dan hutan. Pahit, tetapi jujur."},
	"lotus": {"name": "Teratai Bening", "kind": "bahan", "buy": 16, "sell": 5, "desc": "Mekar di air tenang. Kelopaknya menyimpan Qi semalam."},
	"flame": {"name": "Bunga Bara", "kind": "bahan", "buy": 20, "sell": 7, "desc": "Hanya mau tumbuh di abu selatan. Jangan digenggam lama-lama."},
	"ore": {"name": "Bijih Besi Roh", "kind": "bahan", "buy": 16, "sell": 5, "desc": "Batu yang berdenging bila diketuk. Bahan tempa pedang."},
	"core": {"name": "Inti Siluman", "kind": "bahan", "buy": 60, "sell": 18, "desc": "Qi yang mengeras di dada siluman. Masih hangat."},
	"scale": {"name": "Sisik Naga", "kind": "bahan", "buy": 110, "sell": 32, "desc": "Rontok dari naga atau keturunannya, para ular air. Selalu basah."},
	"p_heal": {"name": "Pil Pemulih", "kind": "pil", "buy": 20, "sell": 4, "desc": "Memulihkan 50% darah."},
	"p_qi": {"name": "Pil Qi", "kind": "pil", "buy": 34, "sell": 7, "desc": "Memulihkan 60% Qi."},
	"p_fondasi": {"name": "Pil Fondasi", "kind": "terobosan", "buy": 0, "sell": 0, "desc": "Syarat menerobos ke Pembangunan Fondasi. Habis saat petir kesengsaraan datang."},
	"p_inti": {"name": "Pil Inti Emas", "kind": "terobosan", "buy": 0, "sell": 0, "desc": "Syarat menerobos ke Inti Emas."},
	"p_jiwa": {"name": "Pil Jiwa Baru", "kind": "terobosan", "buy": 0, "sell": 0, "desc": "Syarat menerobos ke Jiwa Baru Lahir."},
	"p_dewa": {"name": "Pil Pelepas Raga", "kind": "terobosan", "buy": 0, "sell": 0, "desc": "Resep terakhir Guru Tirta. Syarat Transformasi Dewa."},
	"p_hampa": {"name": "Pil Penyatu Hampa", "kind": "terobosan", "buy": 0, "sell": 0, "desc": "Resep istana es, tiga ratus tahun tidak dibaca orang. Syarat Penyatuan Hampa."},
	"p_abadi": {"name": "Pil Pagi Terakhir", "kind": "terobosan", "buy": 0, "sell": 0, "desc": "Resep Nyai Sekar sendiri. Syarat menjadi Abadi Bumi."},
	"stone": {"name": "Batu Roh", "kind": "uang", "buy": 0, "sell": 0, "desc": "Mata uang para kultivator."},
}

## kunci = id hasil. need = bahan; quest = nomor quest minimal supaya resepnya terbuka.
const RESEP_DASAR := {
	"p_heal": {"need": {"herb": 2}, "buka": ""},
	"p_qi": {"need": {"herb": 1, "lotus": 1}, "buka": ""},
	"p_fondasi": {"need": {"herb": 15, "lotus": 6, "core": 5}, "buka": "fondasi"},
	"p_inti": {"need": {"lotus": 12, "flame": 12, "core": 12}, "buka": "inti"},
	"p_jiwa": {"need": {"lotus": 16, "flame": 18, "core": 18, "scale": 8}, "buka": "jiwa"},
	"p_dewa": {"need": {"herb": 30, "lotus": 20, "flame": 24, "core": 28, "scale": 20}, "buka": "dewa"},
	"p_hampa": {"need": {"lotus": 30, "flame": 30, "core": 34}, "buka": "hampa"},
	"p_abadi": {"need": {"herb": 40, "lotus": 34, "flame": 34, "core": 40, "scale": 24}, "buka": "abadi"},
}

## power = pengali atk() pada tingkat 1 (sudah termasuk di GS.skill_mult), qi = biaya, cd = detik, cost = batu roh tingkat 1.
const SKILLS := {
	"api": {"name": "Bola Api", "element": "api", "qi": 10, "cd": 0.8, "power": 1.6, "cost": 60, "stage": 1, "desc": "Meledak dan menyulut rumput serta pohon. Hati-hati arah angin."},
	"es": {"name": "Tapak Es", "element": "es", "qi": 14, "cd": 2.5, "power": 1.8, "cost": 90, "stage": 2, "desc": "Membekukan musuh, juga air di bawahnya jadi jalan licin."},
	"petir": {"name": "Petir Langit", "element": "petir", "qi": 22, "cd": 4.0, "power": 3.2, "cost": 180, "stage": 4, "desc": "Merambat lewat air ke siapa pun di dalamnya. Termasuk kamu."},
	"angin": {"name": "Tebasan Angin", "element": "angin", "qi": 12, "cd": 1.4, "power": 1.5, "cost": 90, "stage": 2, "desc": "Menembus barisan, mendorong musuh, dan membesarkan api."},
	"tanah": {"name": "Dinding Bumi", "element": "tanah", "qi": 16, "cd": 6.0, "power": 1.4, "cost": 120, "stage": 3, "desc": "Dinding batu yang menahan musuh dan membelokkan banjir."},
}
const SKILL_MAX := 8
const SWORD_MAX := 10

## Angka tempur & jatuhan ada di actors/enemy_base.gd (K). xp = pengali GS.kill_xp.
const ENEMIES_DASAR := {
	"wolf": {"name": "Serigala Abu", "xp": 1.0},
	"boar": {"name": "Babi Hutan Taring Besi", "xp": 1.4},
	"fox": {"name": "Rubah Angin", "xp": 1.2},
	"snake": {"name": "Ular Air Pasang", "xp": 1.3},
	"golem": {"name": "Golem Penjaga", "xp": 2.8},
	"icewolf": {"name": "Serigala Salju", "xp": 1.6},
	"firespirit": {"name": "Roh Bara", "xp": 1.7},
	"rogue": {"name": "Kultivator Sesat", "xp": 2.0},
	"wolfking": {"name": "Raja Serigala Bulan Pucat", "xp": 14.0, "boss": true},
	"naga": {"name": "Naga Banjir Arus Purba", "xp": 26.0, "boss": true},
}

## Tempat buruan muncul: jenis tanah (World.G) dan jarak minimum dari sekte dalam petak. Cocokkan dengan enemies.gd pick_kind().
const HABITAT := {
	"wolf": {"ground": [1, 2], "far": 20.0}, "snake": {"ground": [], "far": 20.0}, "rogue": {"ground": [2, 11, 4, 5], "far": 44.0},
	"firespirit": {"ground": [5], "far": 20.0}, "icewolf": {"ground": [3], "far": 20.0}, "golem": {"ground": [4], "far": 20.0},
}
