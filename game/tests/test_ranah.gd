extends SceneTree
## 27 ranah, resep benua, perlengkapan, jurus agung, penunjuk arah benua, dan simpanan lama. ./run.sh headless -s res://tests/test_ranah.gd
var D: GDScript      # bukan preload: data.gd menarik skrip yang memakai autoload, yang belum ada saat skrip utama disusun
const Ranah := preload("res://logic/sekte/data/ranah.gd")
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const Barang := preload("res://logic/sekte/data/barang.gd")
var gs: Node
var world: Node
var sekte: Node
var fails := 0
var selesai := 0      # galat skrip memutus satu uji diam-diam; semuanya harus sampai akhir

class Bangunan extends RefCounted:
	var pustaka := 0
	var qi := 0.0
	func lv(_id: String) -> int: return pustaka
	func efek(_n: String) -> float: return qi

func ok(c: bool, what: String) -> void:
	if not c:
		fails += 1
		printerr("GAGAL: ", what)

func _initialize() -> void: run.call_deferred()

func run() -> void:
	await process_frame
	D = load("res://logic/data.gd")
	gs = root.get_node("/root/GS")
	world = root.get_node("/root/World")
	sekte = root.get_node("/root/Sekte")
	gs.save_path = "user://save_test_ranah_%d.json" % OS.get_process_id()
	test_kurva()
	test_lama_tahap()
	test_naik_sampai_puncak()
	test_resep()
	test_jurus_pedang()
	test_pil()
	test_alat()
	test_agung()
	test_arah()
	test_simpanan()
	ok(selesai == 10, "semua uji sampai akhir: %d dari 10" % selesai)
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(gs.save_path + x)
	DirAccess.remove_absolute(gs.save_path.trim_suffix(".json") + "_v2.5.json")
	print("test_ranah: ", "LULUS" if fails == 0 else "%d GAGAL" % fails)
	quit(1 if fails else 0)

func test_kurva() -> void:
	gs.new_game("api", 1)
	ok(gs.MAX_STAGE == 84 and gs.REALMS.size() == 27 and gs.MAJOR.size() == 26, "27 ranah")
	ok(gs.MAJOR[9] == ["p_fondasi", 3] and gs.MAJOR[24] == ["p_abadi", 9] and gs.MAJOR[27] == ["p_r7", 9] and gs.MAJOR[84] == ["p_r26", 18], "pil dan petir")
	for s in 25:      # kurva lama tidak bergeser
		gs.stage = s
		ok(is_equal_approx(gs.xp_need(), 80.0 * pow(1.33, mini(s, 18)) * pow(1.15, maxi(0, s - 18))), "xp tahap %d" % s)
		ok(is_equal_approx(gs.max_hp(), 100.0 * pow(1.2, s)) and is_equal_approx(gs.atk(), 10.0 * pow(1.2, s)) and is_equal_approx(gs.max_qi(), 60.0 + 12.0 * s), "angka tahap %d" % s)
		ok(is_equal_approx(gs.meditation_rate(1.8), 1.5 * pow(1.18, s) * 1.8), "meditasi tahap %d" % s)
	for s in 84:
		gs.stage = s
		var a: float = gs.xp_need()
		var n: String = gs.stage_name()
		gs.stage = s + 1
		ok(gs.xp_need() > a and gs.stage_name() != n and gs.realm() == Ranah.ranah(s + 1), "tahap %d naik" % s)
	selesai += 1

## Main wajar: 40% waktu melawan musuh setingkat, 30% meditasi di Qi 1,8, sisanya jalan, panen, dan mengurus sekte.
func test_lama_tahap() -> void:
	gs.new_game("api", 1)
	var base: GDScript = load("res://actors/enemy_base.gd")
	var catat := ""
	for s in range(24, 84):
		gs.stage = s
		gs.sword = 10 + (s - 24) / 3
		gs.skills.api = 8
		while not gs.skill_price("api").is_empty() and gs.skill_price("api").stage <= s: gs.skills.api += 1
		var hp: float = base.HP0 * base.tumbuh(s) * 1.7
		var satu: float = hp / (gs.atk() * (0.9 + 0.25 * gs.skill_mult("api"))) + 12.0      # tebas, cari sasaran berikutnya, pulih
		var laju: float = 0.4 * gs.kill_xp("boar", s) / satu + 0.3 * gs.meditation_rate(1.8)
		var menit: float = gs.xp_need() / laju / 60.0
		ok(menit >= 6.0 and menit <= 12.0, "lama tahap %d wajar: %.1f menit" % [s, menit])
		if s % 10 == 4 or s == 83: catat += "%d: %.1f' | " % [s, menit]
	print("  lama tahap  ", catat)
	selesai += 1

func test_naik_sampai_puncak() -> void:
	gs.new_game("api", 1)
	gs.stage = 24
	while gs.stage < 84:
		gs.xp = gs.xp_need()
		if gs.MAJOR.has(gs.stage + 1):
			var pil: String = gs.MAJOR[gs.stage + 1][0]
			ok(not gs.can_breakthrough().ok and gs.can_breakthrough().need_item == pil, "butuh " + pil)
			gs.quest = 0
			ok(not gs.recipe_open(pil) and gs.resep_kurang(pil) != "" and gs.can_breakthrough().major, pil + " tertutup sebelum benua")
			gs.quest = D.QUESTS.size()
			for k in D.RECIPES[pil].need: gs.add_item(k, D.RECIPES[pil].need[k])
			ok(gs.craft(pil), "racik " + pil)
			ok(gs.try_breakthrough() and gs.tribulation, "petir " + pil)
			gs.finish_tribulation(true)
		else: ok(gs.try_breakthrough(), "terobos %d" % gs.stage)
	ok(gs.stage_name() == "Primordial Origin" and gs.xp == 0.0 and not gs.can_breakthrough().ok, "puncak")
	gs.gain_xp(1e9)
	ok(gs.xp == 0.0 and gs.inv.keys() == ["p_heal"], "di puncak xp berhenti, bahan pas habis")
	selesai += 1

func test_resep() -> void:
	var khas := {}
	for p in Wil.PROVINSI: khas[Wil.PROVINSI[p].khas] = p
	for id: String in D.RESEP_BENUA:
		var need: Dictionary = D.RESEP_BENUA[id]
		var nilai := 0
		var prov := []
		for k: String in need:
			ok(D.ITEMS.has(k) and Barang.dagang(k), "%s: bahan %s bisa didapat di kota" % [id, k])
			nilai += Barang.harga(k) * need[k]
			if khas.has(k):
				prov.append(k)
				if id.begins_with("p_r"):      # ada daerah penghasilnya yang tidak jauh lebih berat dari ranah saat itu
					var lv := 99
					for w in Wil.W: if Wil.provinsi(w) == khas[k]: lv = mini(lv, Wil.TK_LV[Wil.tingkat(w)])
					ok(lv <= Ranah.awal(int(id.substr(3))) + 1, "%s: %s terjangkau" % [id, k])
		ok(D.ITEMS.has(id), "barang " + id)
		if id.begins_with("p_r"):
			var r := int(id.substr(3))
			ok(D.RECIPES[id].tahap == Ranah.awal(r) - 3, id + " terbuka seranah sebelumnya")
			ok(prov.size() >= (2 if r >= 10 else 1), id + " jumlah provinsi")
			ok(need.keys().any(func(k: String) -> bool: return k.begins_with("core")) and need.keys().any(func(k: String) -> bool: return Barang.B.get(k, ["", "pangan"])[1] == "pangan") or r == 25, id + " inti dan tanaman")
		else:
			ok(1.12 * nilai >= 0.9 * Barang.harga(id), "%s: beli bahan, buat, jual tidak untung (%d dari %d)" % [id, nilai, Barang.harga(id)])
			ok(nilai <= Barang.harga(id) * 1.2, id + " bahannya tidak kemahalan")
	for r in range(7, 27): ok(D.RECIPES.has("p_r%d" % r) and Barang.harga("p_r%d" % r) == 0, "pil ranah %d ada dan tidak bisa dijual" % r)
	selesai += 1

func test_jurus_pedang() -> void:
	gs.new_game("api", 1)
	ok(D.SKILL_MAX == 20 and D.EVO_LV == [3, 6, 10, 15], "tingkat jurus")
	for id in D.SKILLS:
		ok(D.SKILLS[id].evo.size() == D.EVO_LV.size(), "nama evolusi " + id)
		gs.stage = 84
		var stone := 0
		var tahap := -1
		var nama := {}
		for lv in 20:
			var c: Dictionary = gs.skill_price(id) if lv > 0 or id != "api" else {"stone": 0, "stage": 1}
			ok(c.stage >= tahap and c.stage <= 72 and c.stone >= stone, "%s tingkat %d makin mahal" % [id, lv + 1])
			tahap = c.stage
			stone = c.stone
			gs.stage = c.stage - 1
			gs.stones = c.stone
			if c.stone > 0:
				ok(not gs.learn(id), "%s tingkat %d menunggu ranah" % [id, lv + 1])
				gs.stage += 1
				ok(gs.learn(id) and gs.stones == 0, "%s tingkat %d" % [id, lv + 1])
			nama[gs.skill_name(id)] = true
			ok(gs.skill_desc(id) != "", "arti " + id)
		ok(gs.skill_price(id).is_empty() and nama.size() == 5 and gs.evo(id) == 5, id + " sempurna dengan lima wujud")
	var lalu := 0
	while gs.sword < D.SWORD_MAX:
		var c: Dictionary = gs.sword_price()
		ok(c.stone > lalu and (c.size() == 2) == (gs.sword < 10), "harga tempa +%d" % (gs.sword + 1))
		lalu = c.stone
		gs.stones = 0
		gs.inv = {}
		for k in c: gs.add_item(k, c[k])
		if c.size() > 2:
			var k: String = c.keys()[-1]
			gs.take_item(k, 1)
			var uang: int = gs.stones
			ok(not gs.upgrade_sword() and gs.stones == uang, "bahan kurang tidak memakan uang")
			gs.add_item(k, 1)
		ok(gs.upgrade_sword() and gs.stones == 0 and gs.inv.is_empty(), "tempa +%d" % gs.sword)
	ok(gs.sword == 30 and gs.sword_price().is_empty(), "pedang puncak")
	selesai += 1

func test_pil() -> void:
	gs.new_game("api", 1)
	gs.stage = 30
	gs.hp = 1.0
	gs.qi = 0.0
	gs.inv = {"p_heal2": 2, "p_qi2": 2, "p_latih": 2, "p_latih2": 1, "p_akar": 1, "p_r8": 1, "beras": 1}
	ok(gs.use_pill("p_heal2") and gs.hp == gs.max_hp() and not gs.use_pill("p_heal2") and gs.inv.p_heal2 == 1, "Great Healing Pill")
	gs.hp = 1.0
	ok(not gs.use_pill("p_heal2") and gs.inv.p_heal2 == 1, "pil penyembuh berjeda")
	gs.jeda_pil = 0.0
	gs.hp = 1.0
	ok(gs.use_pill("p_heal") and gs.hp == gs.max_hp() and not gs.inv.has("p_heal2"), "tombol Healing Pill memakai Great Healing Pill bila yang biasa habis")
	gs.inv.p_heal2 = 1
	ok(gs.use_pill("p_qi2") and gs.qi == gs.max_qi() and not gs.use_pill("p_qi2") and gs.inv.p_qi2 == 1, "Great Qi Pill")
	ok(gs.use_pill("p_latih") and is_equal_approx(gs.xp, gs.meditation_rate(1.0) * gs.SEMEDI_DETIK), "Meridian Pill = satu hari")
	ok(not gs.use_pill("p_latih") and not gs.use_pill("p_latih2") and gs.inv.p_latih == 1, "satu butir sehari")
	world.day += 1
	ok(gs.use_pill("p_latih2") and not gs.inv.has("p_latih2") and gs.xp < gs.xp_need() * 2.0, "Heavenly Meridian Pill besoknya")
	for id in ["p_akar", "p_r8", "beras"]: ok(not gs.use_pill(id) and gs.inv[id] == 1, id + " bukan untuk ditelan begitu saja")
	gs.peta = Wil.RUMAH
	var asli: RefCounted = sekte.bangunan
	var b := Bangunan.new()
	sekte.bangunan = b
	sekte.berdiri = true
	b.qi = 2.0
	ok(is_equal_approx(gs.meditation_rate(1.0), 1.5 * pow(1.18, 30) * 3.0), "bangunan menambah Qi di rumah")
	b.qi = 50.0
	ok(is_equal_approx(gs.meditation_rate(1.0), 1.5 * pow(1.18, 30) * gs.KEPADATAN_MAX), "kepadatan Qi ada batasnya")
	sekte.bangunan = asli
	sekte.berdiri = false
	selesai += 1

func test_alat() -> void:
	gs.new_game("api", 1)
	gs.stage = 24
	var a: float = gs.atk()
	gs.inv = {"ped1": 1, "ped5": 1, "jub3": 1, "jim4": 1, "herb": 1}
	ok(gs.pakai_alat("ped1") and is_equal_approx(gs.atk(), a * 1.04) and not gs.inv.has("ped1"), "pakai pedang")
	ok(gs.pakai_alat("ped5") and is_equal_approx(gs.atk(), a * 1.2) and gs.inv.ped1 == 1 and not gs.inv.has("ped5"), "ganti pedang, yang lama kembali")
	ok(gs.pakai_alat("jub3") and gs.pakai_alat("jim4") and is_equal_approx(gs.max_hp(), 100.0 * pow(1.2, 24) * 1.12) and is_equal_approx(gs.max_qi(), 348.0 * 1.4), "jubah dan jimat")
	ok(not gs.pakai_alat("herb") and not gs.pakai_alat("jub1") and not gs.pakai_alat("ngawur") and gs.alat.jubah == "jub3", "yang bukan alat ditolak")
	gs.hp = gs.max_hp()
	gs.save_game()
	gs.new_game("es", 2)
	ok(gs.alat.senjata == "" and gs.load_game() and gs.alat == {"senjata": "ped5", "siaga": "", "jubah": "jub3", "jimat": "jim4"} and is_equal_approx(gs.hp, gs.max_hp()), "alat tersimpan")
	ok(gs.lepas_alat("jubah") and gs.inv.jub3 == 1 and gs.hp <= gs.max_hp() and not gs.lepas_alat("jubah") and not gs.lepas_alat("topi"), "lepas jubah")
	selesai += 1

func test_agung() -> void:
	gs.new_game("api", 1)
	var asli: RefCounted = sekte.bangunan
	var b := Bangunan.new()
	sekte.bangunan = b
	for id in D.AGUNG:
		var j: Dictionary = D.AGUNG[id]
		gs.stage = Ranah.awal(j.ranah)
		b.pustaka = j.pustaka
		sekte.berdiri = false
		ok(not gs.agung_terbuka(id), id + " butuh sekte")
		sekte.berdiri = true
		ok(gs.agung_terbuka(id) and gs.agung_kurang(id) == "", id + " terbuka")
		ok(gs.agung_qi(id) < gs.max_qi() * 0.6, id + " ongkosnya terjangkau")
		b.pustaka -= 1
		ok(not gs.agung_terbuka(id), id + " butuh pustaka")
		b.pustaka += 1
		gs.stage -= 1
		ok(not gs.agung_terbuka(id) and gs.agung_kurang(id) != "", id + " butuh ranah")
	ok(not gs.agung_terbuka("ngawur"), "jurus asing")
	sekte.bangunan = asli
	sekte.berdiri = false
	selesai += 1

## Misi babak dua dibuat di sini supaya uji tidak bergantung pada naskah.
func arah(q: Dictionary) -> Dictionary:
	var v := {"id": "uji", "title": "Uji", "desc": "Uji.", "peta": Wil.RUMAH, "what": "", "goal": 1, "npc": "", "say": {}, "reward": {}, "bab": 9, "done": ["."]}
	v.merge(q, true)
	v.merge({"lapor": v.peta})
	D.QUESTS.append(v)
	gs.quest = D.QUESTS.size() - 1
	var out: Dictionary = gs.quest_info()
	out.tuju = gs.tujuan_peta()
	gs.quest = 0
	D.QUESTS.pop_back()
	return out

func di(id: String) -> void:
	gs.peta = id
	world.peta = id
	gs.segarkan_peta()

func test_arah() -> void:
	gs.new_game("api", 1)
	world.reset()
	world.masuk = {"barat": Vector2(50, 900), "timur": Vector2(4040, 900), "utara": Vector2(900, 50), "selatan": Vector2(900, 4040)}
	for w: String in Wil.W:
		di(w)
		ok(world.lv_dasar == float(Wil.TK_LV[Wil.tingkat(w)]), "tingkat musuh " + w)
	di("w83")
	var q := arah({"type": "go", "what": "w63", "peta": "w63"})
	ok(q.target == world.masuk.barat and q.tuju == "w63", "rumah di barat pelabuhan")
	q = arah({"type": "talk", "npc": "tetua", "peta": "w33"})
	ok(q.target == world.masuk.barat and "Zhaojing" in q.desc and "barat" in q.desc, "ibu kota: " + q.desc)
	di("w63")
	q = arah({"type": "tempat", "what": "gua_kabut", "peta": "w82"})
	ok(q.target == world.masuk.timur, "sumbu terjauh dulu")
	di("w62")
	ok(arah({"type": "tempat", "what": "gua_kabut", "peta": "w65"}).target == world.masuk.selatan, "ke selatan")
	di("w65")
	ok(arah({"type": "tempat", "what": "gua_kabut", "peta": "w62"}).target == world.masuk.utara, "ke utara")
	di("w82")
	world.tempat = {"gua_kabut": Vector2(700, 700)}
	ok(arah({"type": "tempat", "what": "gua_kabut", "peta": "w82"}).target == Vector2(700, 700), "sudah di daerahnya")
	q = arah({"type": "talk", "npc": "tetua", "peta": "embun"})
	ok(q.target == world.masuk.selatan and "Cloud Boat" in q.desc, "pulau lama lewat pelabuhan: " + q.desc)
	world.gerbang = Vector2(300, 300)
	ok(arah({"type": "go", "what": "surga", "peta": "surga"}).target == Vector2(300, 300) if D.PETA.has("surga") else true, "surga lewat Cloud Boat")
	di("embun")
	q = arah({"type": "talk", "npc": "tetua", "peta": "w63"})
	ok(q.target == Vector2(300, 300) and "Nine Veins Port" in q.desc and "Cloudrest" in q.desc, "dari pulau lama: " + q.desc)
	world.gerbang = Vector2.ZERO
	di("w63")
	q = arah({"type": "collect", "what": "sumsum_es", "goal": 3})
	ok(q.tuju != "" and Wil.provinsi(q.tuju) == "salju" and q.target is Vector2, "bahan khas menunjuk provinsinya: " + q.tuju)
	di(q.tuju)
	ok(arah({"type": "collect", "what": "sumsum_es", "goal": 3}).tuju == q.tuju, "sudah di provinsi es")
	di("w45")
	ok(arah({"type": "sekte", "what": "bangunan:aula", "goal": 99}).tuju == "w63", "membangun di rumah")
	ok(arah({"type": "sekte", "what": "wilayah", "goal": 99}).tuju == "" and arah({"type": "stage", "goal": 84}).tuju == "", "bisa di mana saja")
	gs.stage = 26      # pil belum ada: cari tempat meracik
	ok(arah({"type": "stage", "goal": 27}).target == world.masuk.timur, "meracik di rumah")
	di("w63")
	world.buildings = [{"art": "b_s_alkimia", "pos": Vector2(1000, 1000)}] as Array[Dictionary]
	ok(arah({"type": "stage", "goal": 27}).target == Vector2(1000, 1000), "Alchemy Pavilion")
	world.buildings.clear()
	for w: String in ["w63", "w45", "w06"]:      # buruan yang bukan penghuni daerah tidak menggantung atau galat
		di(w)
		arah({"type": "kill", "what": "wolf", "goal": 3, "peta": w})
	ok(not gs.syarat("misi:ngawur") and not gs.syarat("sesudah:ngawur") and gs.syarat("stage:26") and not gs.syarat("stage:27"), "syarat misi yang tidak ada")
	ok(not gs.peta_terbuka("w83"), "benua terkunci")
	gs.bendera.benua = true
	ok(gs.peta_terbuka("w83") and gs.peta_terbuka("w06"), "benua terbuka")
	di("embun")
	selesai += 1

func tulis(d: Dictionary) -> void:
	var f := FileAccess.open(gs.save_path, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()

func test_simpanan() -> void:
	var awal: int = D.awal_babak_dua()
	ok(awal == 68, "babak satu 68 misi, dapat %d" % awal)
	# v2.5 yang sudah tamat; babak2 belum ada di berkasnya
	var tamat := {"v": 2, "misi": "", "peta": "embun", "bendera": {"tamat": true, "tamat_dilihat": true, "akhir_damai": true}, "hati": {"laras": 8, "bayu": 2, "kirana": 1}, "pasangan": "laras",
		"teman": "", "sampingan": {}, "hadiah": {}, "tunda": "", "seed": 9, "root": "es", "stage": 24, "xp": 0, "hp": 5000, "qi": 300, "stones": 23456, "inv": {"herb": 3, "p_heal": 9},
		"skills": {"es": 8, "api": 4}, "sword": 10, "quest": 54, "counts": {"wolf": 40, "base": 3}, "pos": [2000, 2000], "play_time": 30000, "tod": 0.4, "day": 40}
	tulis(tamat)
	gs.new_game("api", 1)
	ok(gs.load_game(), "muat simpanan tamat")
	ok(gs.quest == awal and gs.stage == 24 and gs.stones == 23456 and gs.pasangan == "laras" and gs.hati.laras == 8 and gs.hati.lian == 0 and gs.skills.es == 8 and gs.sword == 10, "isi simpanan tamat utuh")
	if D.QUESTS.size() > awal:
		var q: Dictionary = D.QUESTS[awal]
		ok(q.bab == 9 and q.id == "papan_nama" and gs.quest_info().title == q.title and gs.bab_sekarang().begins_with("Bab 9"), "langsung ke misi pertama bab 9")
		if q.type == "talk":
			world.peta = q.lapor
			gs._talk_key = []
			gs.on_talk(q.npc)
			ok(gs.quest == awal + 1, "misi pertama bab 9 bisa diselesaikan")
	else: print("  bab 9 belum ditulis: uji misi pertamanya dilewati")
	gs.save_game()
	var n: int = gs.quest
	gs.new_game("api", 1)
	ok(gs.load_game() and gs.quest == n, "simpan dan muat lagi tidak bergeser")
	gs.quest = awal
	gs.xp = 0.0
	gs.gain_xp(gs.xp_need())
	ok(gs.try_breakthrough() and gs.stage == 25, "ranah berlanjut sesudah tahap 24")
	tamat.bendera.tamat2 = true      # tamat babak dua: tidak diulang dari bab 9
	tamat.quest = 9999
	tulis(tamat)
	ok(gs.load_game() and gs.quest == D.QUESTS.size() and gs.quest_info().target == null, "tamat babak dua tetap tamat")
	# simpanan di tengah cerita lama; Dao Fruit dari misi yang sudah lewat memang menyusul
	for i in [0, 5, 30, awal - 1]:
		var tengah := tamat.duplicate(true)
		tengah.bendera = {"kenal_laras": true}
		tengah.misi = D.QUESTS[i].id
		tengah.quest = i
		tengah.stage = 14
		tengah.peta = D.QUESTS[i].peta
		tulis(tengah)
		gs.new_game("api", 1)
		ok(gs.load_game() and gs.quest == i and gs.stage == 14 and gs.peta == D.QUESTS[i].peta and gs.bendera.keys().filter(func(k: String) -> bool: return not k.begins_with("buah_dao_")) == ["kenal_laras"] and gs.alat.senjata == "", "simpanan di tengah cerita: " + D.QUESTS[i].id)
		ok(gs.quest_info().title == D.QUESTS[i].title, "misi berjalan " + D.QUESTS[i].id)
	selesai += 1
