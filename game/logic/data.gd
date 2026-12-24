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
const Senjata := preload("res://logic/jurus/senjata.gd")
const Ranah := preload("res://logic/sekte/data/ranah.gd")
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
				v.merge({"id": k, "peta": Wil.RUMAH if p in BENUA else p, "npc": v.get("dari", ""), "goal": 1, "what": "", "buka": "", "say": [], "reward": {}, "hati": {}})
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
			v.merge({"peta": "embun" if i < BAB_SATU.size() else Wil.RUMAH, "what": "", "goal": 1, "say": {}, "reward": {}, "bab": i + 1})
			v.merge({"lapor": v.peta})
			out.append(v)
	return out

static func misi(id: String) -> int:
	for i in QUESTS.size(): if QUESTS[i].id == id: return i
	return -1

## Indeks misi pertama babak dua (= jumlah misi babak satu).
static func awal_babak_dua() -> int:
	for i in QUESTS.size(): if QUESTS[i].bab > BAB_SATU.size(): return i
	return QUESTS.size()

## Resep terbuka sejak misi "buka" dimulai; disimpan sebagai indeks di "quest". Resep benua juga menunggu "tahap":
## pil terobosan sejak ranah sebelumnya, barang lain menurut kelangkaannya.
static func _resep() -> Dictionary:
	var out := RESEP_DASAR.duplicate(true)
	for id in out: out[id].quest = maxi(0, misi(out[id].buka)) if out[id].buka != "" else 0
	var seberang := misi("seberang")
	for id: String in RESEP_BENUA:
		var tahap := Ranah.awal(int(id.substr(3))) - 3 if id.begins_with("p_r") else 24 + 8 * maxi(0, Barang.tk(id) - 3)
		out[id] = {"need": RESEP_BENUA[id], "buka": "seberang", "quest": seberang if seberang >= 0 else QUESTS.size(), "tahap": tahap}
	for a: String in Senjata.AWALAN:      # semua jenis senjata: bahan sama dengan pedang setingkat
		for i in range(1, 6): out[a + str(i)] = out["ped%d" % i].duplicate(true)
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

## Resep babak dua. Pil ranah: bahan khas dari dua provinsi atau lebih mulai p_r10, inti siluman setingkat daerahnya, dan tanaman.
## Barang dagang: nilai dasar bahannya 80 sampai 100% harga jadinya, jadi membeli bahan lalu menjual hasilnya di kota yang sama-sama berharga wajar tidak untung (test_ranah.gd).
const RESEP_BENUA := {
	"p_r7": {"embun_awan": 3, "core2": 1, "herb": 30, "lotus": 15},
	"p_r8": {"akar_giok": 4, "core2": 2, "lotus": 30, "teh": 6},
	"p_r9": {"debu_bintang": 5, "core2": 2, "flame": 30, "herb": 30},
	"p_r10": {"akar_giok": 3, "debu_bintang": 3, "core2": 3, "lotus": 35},
	"p_r11": {"tinta_naga": 4, "embun_awan": 3, "core2": 3, "flame": 35},
	"p_r12": {"tinta_naga": 4, "inti_besi": 4, "core2": 4, "herb": 40},
	"p_r13": {"sumsum_es": 5, "akar_giok": 4, "core3": 2, "lotus": 40},
	"p_r14": {"inti_besi": 4, "sumsum_es": 4, "debu_bintang": 3, "core3": 3, "herb": 45},
	"p_r15": {"bara_matahari": 5, "tinta_naga": 6, "core3": 3, "flame": 45},
	"p_r16": {"bara_matahari": 5, "inti_besi": 5, "embun_awan": 4, "core3": 4, "lotus": 45},
	"p_r17": {"bara_matahari": 8, "tulang_gurun": 7, "core3": 5, "flame": 60},
	"p_r18": {"taring_purba": 5, "tulang_gurun": 5, "akar_giok": 6, "core4": 2, "herb": 50},
	"p_r19": {"taring_purba": 6, "sumsum_es": 6, "tinta_naga": 5, "core4": 3, "lotus": 50},
	"p_r20": {"akar_giok": 5, "bara_matahari": 5, "embun_awan": 5, "sumsum_es": 5, "core4": 3, "teh": 20},
	"p_r21": {"tulang_gurun": 8, "taring_purba": 7, "tinta_naga": 7, "core4": 4, "flame": 55},
	"p_r22": {"embun_awan": 8, "debu_bintang": 8, "taring_purba": 8, "core4": 5, "beras": 100},
	"p_r23": {"debu_bintang": 9, "inti_besi": 9, "bara_matahari": 9, "core5": 1, "lotus": 60},
	"p_r24": {"debu_bintang": 14, "sumsum_es": 8, "tulang_gurun": 8, "core5": 2, "herb": 70},
	"p_r25": {"inti_besi": 4, "sumsum_es": 4, "debu_bintang": 4, "tulang_gurun": 4, "tinta_naga": 4, "embun_awan": 4, "taring_purba": 4, "bara_matahari": 4, "akar_giok": 4, "core5": 3},
	"p_r26": {"inti_besi": 6, "sumsum_es": 6, "debu_bintang": 6, "tulang_gurun": 6, "tinta_naga": 6, "embun_awan": 6, "taring_purba": 6, "bara_matahari": 6, "akar_giok": 6, "core5": 4, "herb": 99},
	"p_heal2": {"herb": 16, "lotus": 4, "core": 1}, "p_qi2": {"lotus": 9, "core": 2}, "p_luka": {"herb": 10, "kulit": 5},
	"p_latih": {"core2": 1, "herb": 10, "lotus": 5}, "p_latih2": {"core3": 2, "embun_awan": 1, "lotus": 10}, "p_akar": {"core3": 3, "akar_giok": 3, "embun_awan": 1},
	"ped1": {"ore": 7}, "ped2": {"ore": 12, "core": 3, "kayu": 2}, "ped3": {"inti_besi": 2, "core2": 2, "ore": 20},
	"ped4": {"inti_besi": 6, "core3": 4, "giok": 7}, "ped5": {"inti_besi": 10, "bara_matahari": 10, "core5": 3},
	"jub1": {"kulit": 5}, "jub2": {"kulit": 18}, "jub3": {"sutra": 10, "core2": 1, "tinta": 1},
	"jub4": {"sutra": 20, "sumsum_es": 4, "core3": 2, "mutiara": 1}, "jub5": {"sutra": 40, "debu_bintang": 8, "sumsum_es": 5, "core5": 2},
	"jim1": {"kertas": 3, "tinta": 2}, "jim2": {"giok": 4, "kertas": 3, "tinta": 2}, "jim3": {"debu_bintang": 2, "giok": 6, "core3": 1, "tinta": 5},
	"jim4": {"debu_bintang": 8, "giok": 10, "core4": 2},
	"formasi": {"giok": 2, "kertas": 6, "tinta": 5}, "panji": {"sutra": 4, "kulit": 8, "tinta": 4, "kayu": 2},
}

## Perlengkapan yang dipakai pemain (GS.alat): bonus per tingkat barang (ped1..5, jub1..5, jim1..4).
const ALAT := {
	"senjata": {"bonus": 0.04, "arti": "Serangan"}, "jubah": {"bonus": 0.04, "arti": "Darah"}, "jimat": {"bonus": 0.10, "arti": "Qi"},
}

## Jurus agung: ranah minimum, tingkat Scripture Pavilion minimum, ongkos Qi, jeda detik. Tombol Z X C V berurutan.
const AGUNG := {
	"aura": {"name": "Aura Pressure", "ranah": 7, "pustaka": 1, "qi": 90, "cd": 12.0, "desc": "Lepaskan auramu. Semua musuh yang lebih lemah tertekan sampai sulit bergerak."},
	"pedang": {"name": "Ten Thousand Swords", "ranah": 10, "pustaka": 2, "qi": 160, "cd": 20.0, "desc": "Hujan pedang turun dari langit di tempat yang kamu tunjuk."},
	"dharma": {"name": "Dharma Colossus", "ranah": 14, "pustaka": 3, "qi": 260, "cd": 45.0, "desc": "Raksasa bayangan dari unsurmu berdiri di belakangmu dan ikut memukul."},
	"domain": {"name": "Domain: Cloudrest", "ranah": 19, "pustaka": 5, "qi": 400, "cd": 90.0, "desc": "Wilayah pribadimu. Di dalamnya, aturannya kamu yang buat."},
}

## power = pengali atk() pada tingkat 1 (sudah termasuk di GS.skill_mult), qi = biaya, cd = detik, cost = batu roh tingkat 1.
const SKILLS := {
	"api": {"name": "Fireball", "element": "api", "qi": 10, "cd": 0.9, "power": 1.6, "cost": 60, "stage": 1, "desc": "Meledak dan menyulut rumput serta pohon. Hati-hati arah angin.",
		"evo": [["Blazing Lotus", "Ledakannya mekar jadi teratai api yang membakar sekelilingnya."], ["Nine Suns Inferno", "Teratai api, lalu sembilan matahari jatuh memburu musuh di sekitarnya."], ["Vermilion Phoenix", "Sembilan matahari, lalu burung api menyapu lurus ke depan dan membakar jejaknya."], ["Heaven-Burning Sun", "Satu matahari kecil turun dan meledak. Tanah di bawahnya ikut menyala."]]},
	"es": {"name": "Frost Palm", "element": "es", "qi": 14, "cd": 2.5, "power": 2.2, "cost": 90, "stage": 2, "desc": "Membekukan musuh, juga air di bawahnya jadi jalan licin.",
		"evo": [["Glacial Bloom", "Tiga jalur es melebar seperti kipas dan membekukan lebih lama."], ["Absolute Zero Domain", "Es meledak ke segala arah. Musuh yang beku pecah dan terluka lagi."], ["Frozen River Dragon", "Es meledak, lalu naga es melingkar dan membekukan lagi yang sempat lolos."], ["Eternal Winter", "Musim dingin turun di sekitarmu. Yang bergerak melambat, yang beku pecah."]]},
	"petir": {"name": "Heavenly Thunder", "element": "petir", "qi": 22, "cd": 3.5, "power": 3.2, "cost": 180, "stage": 4, "desc": "Merambat lewat air ke siapa pun di dalamnya. Termasuk kamu.",
		"evo": [["Chain Lightning", "Petirnya meloncat ke tiga musuh terdekat."], ["Tribulation Dragon", "Naga petir bangkit dari titik sambaran, dan petirnya meloncat ke enam musuh."], ["Nine Heavens Judgment", "Naga petir, disusul sembilan sambaran yang mencari musuh satu per satu."], ["Thunder Emperor's Decree", "Langit sendiri yang memukul. Petirnya meloncat ke semua musuh di dekat sambaran."]]},
	"angin": {"name": "Gale Slash", "element": "angin", "qi": 12, "cd": 1.4, "power": 1.5, "cost": 90, "stage": 2, "desc": "Menembus barisan, mendorong musuh, dan membesarkan api.",
		"evo": [["Triple Gale Fangs", "Tiga bilah angin sekaligus, menyebar ke depan."], ["Heaven-Splitting Typhoon", "Tiga bilah angin, disusul topan yang menyeret musuh ke pusarannya."], ["Three Sky Cyclones", "Tiga topan berputar bersama dan menarik musuh ke tengahnya."], ["Void Wind Severance", "Satu tebasan angin selebar layar yang memotong semua di jalurnya."]]},
	"tanah": {"name": "Earth Wall", "element": "tanah", "qi": 16, "cd": 5.0, "power": 2.4, "cost": 120, "stage": 3, "desc": "Dinding batu yang menahan musuh dan membelokkan banjir.",
		"evo": [["Stone Spear Array", "Tombak batu menyembul di balik dinding dan membuat musuh pusing."], ["Mountain Emperor Seal", "Dinding, tombak batu, lalu segel gunung jatuh dari langit."], ["Nine Peaks Array", "Segel gunung, lalu sembilan puncak menyembul mengurung musuh."], ["World-Bearing Mountain", "Gunung utuh jatuh dari langit dan mengguncang seluruh medan."]]},
}
const SKILL_MAX := 20
const EVO_LV := [3, 6, 10, 15]     # tingkat saat jurus berevolusi; nama dan artinya di SKILLS[id].evo
const SWORD_MAX := 30
const BAHAN_PEDANG := [["inti_besi", "core2"], ["inti_besi", "core3"], ["inti_besi", "core4"], ["inti_besi", "core5"]]      # tempaan 11-15, 16-20, 21-25, 26-30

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
