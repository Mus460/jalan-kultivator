extends RefCounted
## Data tetap: preload("res://logic/data.gd").ITEMS dst. Urutan kunci = urutan tampil.
## Isi tiap peta di logic/peta/<peta>.gd dan misi utama di logic/cerita/bab*.gd digabung di sini. Format cerita: CERITA.md.
const PETA_SKRIP := {
	"embun": preload("res://logic/peta/embun.gd"), "lentera": preload("res://logic/peta/lentera.gd"), "kabut": preload("res://logic/peta/kabut.gd"),
	"pasir": preload("res://logic/peta/pasir.gd"), "puncak": preload("res://logic/peta/puncak.gd"), "langit": preload("res://logic/peta/langit.gd"),
}
static var BAB: Array = BAB_SATU + _bab_dua()
const BAB_SATU := [preload("res://logic/cerita/bab1.gd"), preload("res://logic/cerita/bab2.gd"), preload("res://logic/cerita/bab3.gd"), preload("res://logic/cerita/bab4.gd"),
	preload("res://logic/cerita/bab5.gd"), preload("res://logic/cerita/bab6.gd"), preload("res://logic/cerita/bab7.gd"), preload("res://logic/cerita/bab8.gd")]
const BAB_DUA := ["bab9", "bab10", "bab11", "bab12", "bab13", "bab14", "bab15", "bab16", "bab17", "bab18", "bab19", "bab20"]      # logic/cerita/<nama>.gd; yang belum ditulis dilewati
## Isi benua tanpa peta sendiri: tokoh, musuh, kisah sampingan. Boleh punya ITEMS, NPCS, ENEMIES, K, SIDE.
const BENUA := ["res://logic/peta/benua_satwa.gd", "res://logic/peta/benua_tokoh.gd", "res://logic/peta/benua_kisah.gd", "res://logic/peta/benua_kisah2.gd", "res://logic/peta/surga.gd"]
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const Barang := preload("res://logic/sekte/data/barang.gd")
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
	if nama == "ITEMS": out.merge(Barang.items())
	for p: String in PETA_SKRIP.keys() + BENUA:
		if p in BENUA and not ResourceLoader.exists(p): continue
		var c: Dictionary = (load(p) if p in BENUA else PETA_SKRIP[p]).get_script_constant_map()
		if p in BENUA:
			if c.has("INFO"): PETA[p.get_file().get_basename()] = c.INFO
		else: PETA[p] = c.INFO
		for k in c.get(nama, {}):
			var v: Dictionary = c[nama][k].duplicate()
			if nama == "SIDE":
				v.merge({"id": k, "peta": p, "npc": v.get("dari", ""), "goal": 1, "what": "", "buka": "", "say": [], "reward": {}, "hati": {}})
				v.merge({"lapor": v.peta})
			out[k] = v
	PETA.merge(Wil.info())
	return out

## Kemunculan musuh menurut jenis tanah di sebuah peta; daerah benua memakai tabel biomanya.
static func spawn_di(peta: String) -> Dictionary:
	if PETA_SKRIP.has(peta): return PETA_SKRIP[peta].get_script_constant_map().get("SPAWN", {})
	for p: String in BENUA:
		if p.get_file().get_basename() == peta: return load(p).get_script_constant_map().get("SPAWN", {})
	if not Wil.ada(peta) or not ResourceLoader.exists(BENUA[0]): return {}
	return load(BENUA[0]).get_script_constant_map().get("SPAWN", {}).get(Wil.bioma(peta), {})

static func _bab_dua() -> Array:
	return BAB_DUA.map(func(n: String) -> String: return "res://logic/cerita/%s.gd" % n).filter(func(p: String) -> bool: return ResourceLoader.exists(p)).map(func(p: String) -> GDScript: return load(p))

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
	"herb": {"name": "Spirit Dew Grass", "kind": "bahan", "buy": 6, "sell": 2, "desc": "Tumbuh di padang dan hutan. Rasanya pahit, tapi manjur."},
	"lotus": {"name": "Clear Jade Lotus", "kind": "bahan", "buy": 16, "sell": 5, "desc": "Mekar di air tenang. Kelopaknya penuh Qi."},
	"flame": {"name": "Ember Flower", "kind": "bahan", "buy": 20, "sell": 7, "desc": "Hanya tumbuh di tanah abu sebelah selatan. Panas kalau dipegang lama."},
	"ore": {"name": "Spirit Iron Ore", "kind": "bahan", "buy": 16, "sell": 5, "desc": "Batu yang berdenging bila diketuk. Bahan tempa pedang."},
	"core": {"name": "Beast Core", "kind": "bahan", "buy": 60, "sell": 18, "desc": "Qi yang mengeras di dada siluman. Masih hangat."},
	"scale": {"name": "Dragon Scale", "kind": "bahan", "buy": 110, "sell": 32, "desc": "Rontok dari naga atau keturunannya, para ular air. Selalu basah."},
	"p_heal": {"name": "Healing Pill", "kind": "pil", "buy": 20, "sell": 4, "desc": "Memulihkan 50% darah."},
	"p_qi": {"name": "Qi Pill", "kind": "pil", "buy": 34, "sell": 7, "desc": "Memulihkan 60% Qi."},
	"p_fondasi": {"name": "Foundation Pill", "kind": "terobosan", "buy": 0, "sell": 0, "desc": "Syarat menerobos ke Foundation Establishment. Habis saat heavenly tribulation datang."},
	"p_inti": {"name": "Golden Core Pill", "kind": "terobosan", "buy": 0, "sell": 0, "desc": "Syarat menerobos ke Golden Core."},
	"p_jiwa": {"name": "Nascent Soul Pill", "kind": "terobosan", "buy": 0, "sell": 0, "desc": "Syarat menerobos ke Nascent Soul."},
	"p_dewa": {"name": "Body Shedding Pill", "kind": "terobosan", "buy": 0, "sell": 0, "desc": "Resep terakhir Master Shen. Syarat Spirit Severing."},
	"p_hampa": {"name": "Void Fusion Pill", "kind": "terobosan", "buy": 0, "sell": 0, "desc": "Resep kuno dari istana es. Syarat Void Refinement."},
	"p_abadi": {"name": "Last Dawn Pill", "kind": "terobosan", "buy": 0, "sell": 0, "desc": "Resep Madam Su sendiri. Syarat menjadi Earth Immortal."},
	"stone": {"name": "Spirit Stone", "kind": "uang", "buy": 0, "sell": 0, "desc": "Mata uang para kultivator."},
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
	"api": {"name": "Fireball", "element": "api", "qi": 10, "cd": 0.8, "power": 1.6, "cost": 60, "stage": 1, "desc": "Meledak dan menyulut rumput serta pohon. Hati-hati arah angin.",
		"evo": [["Blazing Lotus", "Ledakannya mekar jadi teratai api yang membakar sekelilingnya."], ["Nine Suns Inferno", "Teratai api, lalu sembilan matahari jatuh memburu musuh di sekitarnya."]]},
	"es": {"name": "Frost Palm", "element": "es", "qi": 14, "cd": 2.5, "power": 1.8, "cost": 90, "stage": 2, "desc": "Membekukan musuh, juga air di bawahnya jadi jalan licin.",
		"evo": [["Glacial Bloom", "Tiga jalur es melebar seperti kipas dan membekukan lebih lama."], ["Absolute Zero Domain", "Es meledak ke segala arah. Musuh yang beku pecah dan terluka lagi."]]},
	"petir": {"name": "Heavenly Thunder", "element": "petir", "qi": 22, "cd": 4.0, "power": 3.2, "cost": 180, "stage": 4, "desc": "Merambat lewat air ke siapa pun di dalamnya. Termasuk kamu.",
		"evo": [["Chain Lightning", "Petirnya meloncat ke tiga musuh terdekat."], ["Tribulation Dragon", "Naga petir bangkit dari titik sambaran, dan petirnya meloncat ke enam musuh."]]},
	"angin": {"name": "Gale Slash", "element": "angin", "qi": 12, "cd": 1.4, "power": 1.5, "cost": 90, "stage": 2, "desc": "Menembus barisan, mendorong musuh, dan membesarkan api.",
		"evo": [["Triple Gale Fangs", "Tiga bilah angin sekaligus, menyebar ke depan."], ["Heaven-Splitting Typhoon", "Tiga bilah angin, disusul topan yang menyeret musuh ke pusarannya."]]},
	"tanah": {"name": "Earth Wall", "element": "tanah", "qi": 16, "cd": 6.0, "power": 1.4, "cost": 120, "stage": 3, "desc": "Dinding batu yang menahan musuh dan membelokkan banjir.",
		"evo": [["Stone Spear Array", "Tombak batu menyembul di balik dinding dan membuat musuh pusing."], ["Mountain Emperor Seal", "Dinding, tombak batu, lalu segel gunung jatuh dari langit."]]},
}
const SKILL_MAX := 8
const EVO_LV := [3, 6]             # tingkat saat jurus berevolusi; nama dan artinya di SKILLS[id].evo
const SWORD_MAX := 10

## Angka tempur & jatuhan ada di actors/enemy_base.gd (K). xp = pengali GS.kill_xp.
const ENEMIES_DASAR := {
	"wolf": {"name": "Ash Wolf", "xp": 1.0},
	"boar": {"name": "Iron-Tusk Boar", "xp": 1.4},
	"fox": {"name": "Wind Fox", "xp": 1.2},
	"snake": {"name": "Tidal Serpent", "xp": 1.3},
	"golem": {"name": "Guardian Golem", "xp": 2.8},
	"icewolf": {"name": "Snow Wolf", "xp": 1.6},
	"firespirit": {"name": "Ember Spirit", "xp": 1.7},
	"rogue": {"name": "Rogue Cultivator", "xp": 2.0},
	"wolfking": {"name": "Pale Moon Wolf King", "xp": 14.0, "boss": true},
	"naga": {"name": "Ancient Tide Flood Dragon", "xp": 26.0, "boss": true},
}

## Tempat buruan muncul: jenis tanah (World.G) dan jarak minimum dari sekte dalam petak. Cocokkan dengan enemies.gd pick_kind().
const HABITAT := {
	"wolf": {"ground": [1, 2], "far": 20.0}, "snake": {"ground": [], "far": 20.0}, "rogue": {"ground": [2, 11, 4, 5], "far": 44.0},
	"firespirit": {"ground": [5], "far": 20.0}, "icewolf": {"ground": [3], "far": 20.0}, "golem": {"ground": [4], "far": 20.0},
}
