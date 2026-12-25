extends SceneTree
## ./run.sh headless -s res://tests/test_logic.gd
const Bot := preload("res://tests/bot_jujur.gd")
var D: GDScript      # bukan preload: data.gd menarik skrip yang memakai autoload, yang belum ada saat skrip utama disusun
var FOES: Dictionary # angka tempur & jatuhan yang sungguh dipakai
var gs: Node
var bus: Node
var world: Node
var fails := 0
var events := {}

func ok(c: bool, what: String) -> void:
	if not c:
		fails += 1
		printerr("GAGAL: ", what)

func _initialize() -> void: run.call_deferred()

func run() -> void:
	await process_frame
	D = load("res://logic/data.gd")
	var dasar: GDScript = load("res://actors/enemy_base.gd")
	for k in D.ENEMIES: FOES[k] = dasar.stat(k)
	gs = root.get_node("/root/GS")
	bus = root.get_node("/root/Bus")
	world = root.get_node("/root/World")
	gs.save_path = "user://save_test_logic_%d.json" % OS.get_process_id()
	for s in ["stage_up", "tribulation_started", "tribulation_ended", "quest_changed", "item_gained"]:
		var cb := func(_a = null, _b = null): events[s] = events.get(s, 0) + 1
		bus.connect(s, cb)
	seed(7)
	test_data()
	test_numbers()
	test_economy()
	test_tribulation()
	test_quest_talk()
	test_syarat()
	test_efek()
	test_sampingan()
	test_pelapor()
	test_save()
	test_migrasi()
	test_slot()
	test_kesulitan()
	test_habitat()
	for el in D.SKILLS: simulate(el)
	bersih()
	print("test_logic: ", "LULUS" if fails == 0 else "%d GAGAL" % fails)
	quit(1 if fails else 0)

func test_data() -> void:
	ok(D.QUESTS.size() >= 12, "minimal 12 quest")
	var sources := {} # bahan yang selalu bisa didapat lagi: dibeli, dipanen, atau jatuhan musuh biasa
	for h in world.HARVEST.values(): sources[h] = true
	for k in D.ENEMIES:
		ok(load("res://actors/enemy_base.gd").K.has(k) or D.TEMPUR.has(k), "angka tempur musuh " + k)
		for i in ["core", "scale"]:
			if not D.ENEMIES[k].get("boss", false) and FOES[k][i] > 0.0: sources[i] = true
	for id in D.RECIPES:
		if D.RECIPES[id].has("tahap"): continue      # resep benua dijaga test_ranah.gd
		var cost := 0
		for k in D.RECIPES[id].need:
			ok(sources.has(k), "%s terbarukan" % k)
			ok(D.ITEMS[k].buy > 0, "%s dijual pedagang" % k)
			cost += D.ITEMS[k].buy * D.RECIPES[id].need[k]
		ok(D.ITEMS[id].sell < cost, "tak ada untung beli-racik-jual " + id)
	for id in D.ITEMS: ok(D.ITEMS[id].buy == 0 or D.ITEMS[id].sell < D.ITEMS[id].buy, "harga jual < beli " + id)
	for i in D.QUESTS.size():
		var q: Dictionary = D.QUESTS[i]
		ok(not q.done.is_empty() and D.misi(q.id) == i, "quest %s adegan/id" % q.id)
		ok(D.PETA.has(q.peta) and D.PETA.has(q.lapor), "quest %s peta" % q.id)
		if q.npc == "": ok(q.type in ["go", "tempat", "kill", "sekte", "stage"], "quest %s tanpa pelapor" % q.id)
		else:
			ok(D.NPCS.has(q.npc), "quest %s npc" % q.id)
			ok(D.NPCS[q.npc].get("ada", {}).is_empty() or D.NPCS[q.npc].ada.has(q.lapor), "%s ada di %s" % [q.npc, q.lapor])
		for n in q.say: ok(D.NPCS.has(n) and not q.say[n].is_empty(), "quest %s ucapan %s" % [q.id, n])
		if q.type == "go": ok(D.PETA.has(q.what) and q.peta == q.what, "tujuan " + q.id)
		for r in q.reward: ok(r == "xp" or D.ITEMS.has(r), "hadiah " + r)
		if q.type == "kill": ok(D.ENEMIES.has(q.what), "musuh " + q.what)
		if q.type == "collect": ok(D.ITEMS.has(q.what), "barang " + q.what)
		# resep pil terbuka sebelum quest yang membutuhkannya
		if q.type == "stage" and gs.MAJOR.has(q.goal): ok(D.RECIPES[gs.MAJOR[q.goal][0]].quest <= i, "resep terbuka di " + q.id)
	for n in D.NPCS: ok(not D.NPCS[n].get("obrol", []).is_empty(), "obrolan " + n)
	for id in D.SIDE:
		var s: Dictionary = D.SIDE[id]
		ok(D.NPCS.has(s.dari) and D.NPCS.has(s.npc) and not s.tawar.is_empty() and not s.done.is_empty(), "kisah %s npc/adegan" % id)
		ok(s.type in ["kill", "collect", "tempat"], "kisah %s jenis" % id)
		if s.type == "kill": ok(D.ENEMIES.has(s.what), "kisah %s musuh" % id)
		if s.type == "collect": ok(D.ITEMS.has(s.what), "kisah %s barang" % id)
		for r in s.reward: ok(r == "xp" or D.ITEMS.has(r), "kisah %s hadiah %s" % [id, r])
	for id in D.URUTAN_LAMA: ok(D.misi(id) >= 0, "misi lama " + id)

func test_numbers() -> void:
	gs.new_game("es", 5)
	ok(gs.skills == {"es": 1}, "hanya jurus akar yang gratis")
	ok(is_equal_approx(gs.skill_mult("es"), D.SKILLS.es.power * 1.5) and gs.skill_mult("api") == 0.0, "bonus akar roh")
	gs.skills.api = 1
	ok(is_equal_approx(gs.skill_mult("api"), D.SKILLS.api.power), "tanpa bonus bukan akar")
	var names := {0: "Qi Condensation Layer 1", 8: "Qi Condensation Layer 9", 9: "Foundation Establishment Early", 14: "Golden Core Late", 16: "Nascent Soul Middle", 18: "Spirit Severing Early", 23: "Void Refinement Late", 24: "Earth Immortal Early", 84: "Primordial Origin"}
	for s in names:
		gs.stage = s
		ok(gs.stage_name() == names[s], "nama tahap %d: %s" % [s, gs.stage_name()])
	gs.stage = 24
	ok(gs.realm() == 6, "ranah 6")
	gs.stage = 0
	ok(gs.spend_qi(60) and not gs.spend_qi(1) and gs.qi == 0.0, "spend_qi")
	ok(not gs.try_breakthrough() and gs.stage == 0, "qi kurang tak bisa menerobos")
	gs.gain_xp(100)
	ok(gs.try_breakthrough() and gs.stage == 1 and is_equal_approx(gs.xp, 20), "minor membawa sisa xp")

## Quest berburu selalu menunjuk wilayah walau belum ada buruan yang lahir, dan jenis itu memang muncul di sana.
func test_habitat() -> void:
	world.reset()
	load("res://world/world_gen.gd").new().generate(7)
	world.tod = 0.5; world.rain = 0.0
	var foes: GDScript = load("res://actors/enemies.gd")
	for i in D.QUESTS.size():
		var q: Dictionary = D.QUESTS[i]
		if q.type != "kill" or q.peta != "embun" or not D.HABITAT.has(q.what): continue      # peta lain dijaga uji muatnya sendiri
		gs.new_game("api", 7)
		gs.quest = i
		var at: Variant = gs.quest_info().target
		ok(at is Vector2, "penunjuk arah " + q.id)
		if not at is Vector2: continue
		var n := 0
		for k in 200: n += int(foes.pick_kind(at) == q.what)
		ok(n > 30, "%s sering muncul di tujuannya (%d/200)" % [q.what, n])
		if q.what == "snake": ok(at.distance_to(world.boss_naga) > 700.0, "pemburu ular tidak dikirim ke naga")
	gs.new_game("api", 1)

func test_economy() -> void:
	gs.new_game("api", 1)
	ok(not gs.buy("herb") and not gs.buy("p_dewa") and not gs.buy("ngawur"), "beli ditolak")
	gs.add_item("stone", 100)
	ok(gs.buy("herb", 2) and gs.stones == 88 and gs.craft("p_heal"), "beli & racik")
	ok(gs.item_count("p_heal") == 3 and gs.item_count("herb") == 0, "bahan habis")
	ok(gs.sell("p_heal") and gs.stones == 92, "jual")
	gs.inv = {"herb": 99, "lotus": 99, "core": 99, "ore": 3}
	ok(not gs.craft("p_fondasi") and gs.item_count("herb") == 99, "resep terkunci tak memakan bahan")
	ok(gs.upgrade_sword() and gs.sword == 1 and gs.stones == 52 and not gs.upgrade_sword(), "tempa")
	ok(is_equal_approx(gs.atk(), 11.0), "pedang menambah serangan")
	ok(not gs.learn("es") and gs.stones == 52, "ranah kurang")
	var simpan := [gs.stage, gs.stones, gs.skills.duplicate()]
	gs.stage = 20; gs.stones = 999999; gs.skills["petir"] = 1
	var nama := []
	for i in 6:
		gs.learn("petir")
		nama.append(gs.skill_name("petir"))
	ok(nama == ["Heavenly Thunder", "Chain Lightning", "Chain Lightning", "Chain Lightning", "Tribulation Dragon", "Tribulation Dragon"], "evolusi di tingkat 3 dan 6")
	gs.stage = simpan[0]; gs.stones = simpan[1]; gs.skills = simpan[2]
	ok(not gs.use_pill("p_heal"), "tak punya pil")
	gs.inv = {"p_heal": 1}
	ok(not gs.use_pill("p_heal") and gs.item_count("p_heal") == 1, "darah penuh tak membuang pil")
	gs.hp = 10
	ok(gs.use_pill("p_heal") and is_equal_approx(gs.hp, 60) and gs.inv.is_empty(), "pil pemulih")

func test_tribulation() -> void:
	gs.new_game("api", 1)
	events.clear()
	gs.stage = 8
	gs.xp = gs.xp_need()
	var c: Dictionary = gs.can_breakthrough()
	ok(not c.ok and c.major and c.need_item == "p_fondasi", "major butuh pil")
	gs.add_item("p_fondasi", 2)
	ok(gs.try_breakthrough() and gs.tribulation and gs.stage == 8 and events.tribulation_started == 1, "tribulasi mulai")
	ok(not gs.try_breakthrough() and gs.item_count("p_fondasi") == 1, "tak bisa dobel")
	gs.save_game()
	gs.load_game()
	ok(not gs.tribulation and gs.item_count("p_fondasi") == 2, "keluar saat tribulasi mengembalikan pil")
	gs.try_breakthrough()
	gs.hp = 0.0
	bus.player_died.emit()
	ok(not gs.tribulation and gs.stage == 8 and gs.xp < gs.xp_need() and events.tribulation_ended == 1, "mati = gagal")
	bus.player_respawned.emit()
	gs.xp = gs.xp_need()
	gs.try_breakthrough()
	gs.finish_tribulation(true)
	gs.finish_tribulation(true)
	ok(gs.stage == 9 and events.stage_up == 1 and gs.hp == gs.max_hp(), "berhasil sekali saja")

func test_quest_talk() -> void:
	gs.new_game("api", 1)
	bus.talk.emit("tetua")
	gs.on_talk("tetua") # UI memanggil lagi pada frame yang sama
	ok(gs.quest == 1 and gs.dialog("tetua") == D.QUESTS[0].done, "talk sekali, dialog selesai")
	ok(gs.tunda == "pagi", "adegan ditandai belum habis dibaca")
	var batu: int = gs.stones      # jendela ditutup di tengah adegan: akibat yang sudah berlaku tidak ikut tersimpan, karena adegannya diputar ulang utuh
	paused = true
	gs.stones += 500
	gs.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)
	paused = false
	ok(gs.load_game() and gs.stones == batu and gs.tunda == "pagi" and gs.quest == 1, "ditutup di tengah adegan: %d, semula %d" % [gs.stones, batu])
	gs.on_talk("tetua")
	gs._said["tetua"] = D.QUESTS[0].done
	gs.adegan_habis()
	ok(gs.tunda == "", "adegan habis")
	ok(gs.dialog("kitab")[0] == D.QUESTS[1].say.kitab[0], "dialog mengikuti quest")
	gs.quest = D.misi("atap_pertama")      # simpanan bab 9 yang kehilangan tanda "benua" pulih saat dimuat
	gs.save_game()
	ok(gs.load_game() and gs.bendera.has("benua"), "tanda benua dipulihkan")
	gs.new_game("api", 1)
	gs.quest = 1
	ok(D.QUESTS.filter(func(q: Dictionary) -> bool: return D.SIDE.has(q.id)).map(func(q: Dictionary) -> String: return q.id) == ["papan_nama"], "id misi dan kisah sampingan tidak bertabrakan (papan_nama ditangani ui.gd)")
	gs.quest = D.misi("serigala")
	gs.counts = {"wolf": 9, "base": 9}
	ok(gs.quest_progress() == 0, "bunuh dihitung sejak quest mulai")
	bus.enemy_killed.emit("wolf", 1, Vector2.ZERO)
	ok(gs.quest_progress() == 1 and gs.xp > 0.0, "bunuh menambah kemajuan & xp")
	gs.quest = D.misi("raja")
	gs.counts = {"wolfking": 1}
	ok(gs.quest_ready(), "bos yang sudah kalah tetap dihitung")
	var warga: Array = world.npcs.duplicate()      # warga lain lebih dekat, tetapi yang ditunggu misi didahulukan
	world.npcs.assign([{"id": "lain", "pos": Vector2(5, 0)}, {"id": D.QUESTS[gs.quest].npc, "pos": Vector2(30, 0)}])
	ok(gs.npc_dekat(Vector2.ZERO).id == D.QUESTS[gs.quest].npc, "yang ditunggu misi didahulukan")
	gs.counts = {}
	ok(gs.npc_dekat(Vector2.ZERO).id == "lain" and gs.npc_dekat(Vector2(500, 0)).is_empty(), "selain itu yang terdekat")
	world.npcs.assign(warga)
	gs.quest = D.misi("penari")
	gs._talk_key = []
	bus.talk.emit("laras")
	ok(gs.quest == D.misi("penari"), "tidak bisa melapor dari peta lain")
	gs.quest = D.misi("berlayar")
	ok(not gs.quest_ready() and gs.tujuan_peta() == "lentera", "berlayar menunggu perahu")
	gs.quest = D.QUESTS.size()
	ok(gs.bab_sekarang() == "Tamat" and gs.quest_info().target == null and not gs.quest_ready(), "sesudah misi terakhir")

func test_syarat() -> void:
	gs.new_game("api", 1)
	gs.quest = D.misi("kabut")
	gs.bendera = {"x": true}
	gs.hati.laras = 6
	gs.pasangan = "laras"
	var benar := ["", "x", "!y", "x & !y", "y | x", "hati:laras:6", "pasangan", "pasangan:laras", "!teman", "peta:embun", "misi:kabut", "!sesudah:kabut", "sebelum:kabut", "sesudah:inti"]
	for s in benar: ok(gs.syarat(s), "syarat benar: " + s)
	for s in ["y", "x & y", "hati:laras:7", "hati:bayu:1", "pasangan:bayu", "teman:laras", "peta:pasir", "misi:duel", "sebelum:inti", "y | !x"]: ok(not gs.syarat(s), "syarat salah: " + s)
	# jalan pemain: cabang di luar senjata yang paling banyak poinnya, dan senjata yang dipegang
	ok(not gs.syarat("dao:api") and gs.syarat("senjata:pedang") and not gs.syarat("senjata:tombak"), "pohon kosong dan jian latihan")
	gs.stage = 20
	for id in ["api_01", "api_01", "es_01", "pedang_01", "pedang_01", "pedang_01"]: ok(gs.dao.buka(id), "membuka " + id)
	ok(gs.syarat("dao:api") and not gs.syarat("dao:es") and not gs.syarat("dao:pedang"), "cabang utama api")

func test_efek() -> void:
	gs.new_game("api", 1)
	gs.terap({"set": "punya_cermin", "hati": {"laras": 99, "bayu": -5}, "beri": {"herb": 2}, "jam": 0.8})
	ok(gs.bendera.has("punya_cermin") and gs.hati.laras == gs.HATI_MAX and gs.hati.bayu == 0 and gs.item_count("herb") == 2 and is_equal_approx(world.tod, 0.8), "efek adegan")
	gs.terap({"pasangan": "laras"})
	ok(gs.pasangan == "laras" and gs.teman == "laras" and gs.boleh_ajak("laras") and not gs.boleh_ajak("bayu"), "pasangan ikut berjalan")
	gs.terap({"set": "laras_khianat"})
	ok(gs.teman == "" and not gs.boleh_ajak("laras"), "Hong Ling pergi malam itu")
	gs.terap({"set": "laras_pulang"})
	ok(gs.boleh_ajak("laras"), "Hong Ling bisa diajak lagi")
	# hadiah
	gs.hati.laras = 0
	var suka: Dictionary = D.NPCS.laras.suka
	for k in suka: gs.add_item(k, 2)
	var k0: String = suka.keys()[0]
	ok(gs.beri_hadiah("laras", k0) == suka[k0] and gs.hati.laras == suka[k0], "hadiah kesukaan")
	var sisa: int = gs.item_count(k0)
	ok(gs.beri_hadiah("laras", k0) == 0 and gs.item_count(k0) == sisa, "satu hadiah sehari")
	world.day += 1
	ok(gs.beri_hadiah("laras", k0) > 0, "besok boleh lagi")
	ok(gs.beri_hadiah("tetua", k0) == 0, "tetua tidak menerima hadiah")

func test_sampingan() -> void:
	for id in D.SIDE:
		var s: Dictionary = D.SIDE[id]
		gs.new_game("api", 1)
		gs.bendera.tamat = true
		for x in D.SIDE: if x != id: gs.sampingan[x] = -1
		gs.quest = D.QUESTS.size()      # misi terjauh yang membuka kisah ini, dan yang pelapornya tidak menyela
		while gs.quest > 0 and (not gs.syarat(s.buka) or gs._q().get("npc", "") in [s.dari, s.npc]): gs.quest -= 1
		gs.counts[s.what] = 50      # hitungan lama tidak ikut
		ok(gs.sampingan_status(id) == "tawar", id + " ditawarkan")
		gs._talk_key = []
		gs.on_talk(s.dari)
		ok(gs.dialog(s.dari)[-1].pilih[0].ambil == id, id + " punya tombol terima")
		gs.terap({"ambil": id})
		ok(gs.sampingan_status(id) == "jalan", id + " berjalan")
		ok(gs.kisah_berjalan().size() == 1 and gs.kisah_berjalan()[0].progress < s.goal, id + " di jurnal")
		match s.type:
			"collect": gs.add_item(s.what, s.goal)
			"kill": for i in s.goal: bus.enemy_killed.emit(s.what, 1, Vector2.ZERO)
			"tempat": gs.bendera["tiba_" + id] = true
		ok(gs.sampingan_status(id) == "siap", id + " siap dilaporkan")
		gs._talk_key = []
		gs.on_talk(s.npc)
		ok(gs.sampingan_status(id) == "selesai" and gs.dialog(s.npc) == s.done, id + " selesai")
		ok(gs.load_game() and gs.tunda == id and gs.sampingan_status(id) == "selesai", id + " adegan penutupnya diputar ulang bila ditutup di tengah")
		gs.adegan_habis()
		if s.type == "collect": ok(gs.item_count(s.what) == int(s.reward.get(s.what, 0)), id + " bahan diserahkan")

## Pelapor yang pindah peta diikuti, dan titipan Su Moli lepas dari jurnal sesudah Mo Chen kalah.
func test_pelapor() -> void:
	gs.new_game("api", 1)
	for id: String in D.SIDE:
		var s: Dictionary = D.SIDE[id]
		for q: int in D.QUESTS.size():
			gs.quest = q
			var ada: Dictionary = D.NPCS[s.npc].get("ada", {})
			var di: String = gs.lapor_di(s)
			ok(di == s.lapor or gs.syarat(ada[di]) and not (ada.has(s.lapor) and gs.syarat(ada[s.lapor])), id + " pelapornya di " + di)
	gs.quest = range(D.QUESTS.size()).filter(func(i: int) -> bool: return D.QUESTS[i].id == "arga")[0]
	gs.sampingan = {"cangkir": 0}
	gs.save_game()
	ok(gs.load_game() and gs.sampingan.has("cangkir"), "titipan Su Moli masih ada sebelum Mo Chen kalah")
	gs._selesai()
	ok(not gs.sampingan.has("cangkir"), "titipan Su Moli lepas")

## Simpanan versi 1: hanya nomor misi, tanpa peta dan cerita. Dao Fruit dari misi yang sudah lewat memang menyusul.
func test_migrasi() -> void:
	for i in D.URUTAN_LAMA.size() + 1:
		var lama := {"v": 1, "seed": 9, "root": "es", "stage": 12, "xp": 0, "hp": 50, "qi": 10, "stones": 5, "sword": 2, "quest": i, "inv": {"herb": 3}, "skills": {"es": 2}, "counts": {"wolf": 4, "base": 1}, "pos": [10, 20]}
		put(gs.save_path, JSON.stringify(lama))
		gs.new_game("api", 1)
		ok(gs.load_game() and gs.pos == Vector2.ZERO, "muat simpanan v1 misi %d, mulai di titik datang" % i)
		var id: String = D.URUTAN_LAMA[i] if i < D.URUTAN_LAMA.size() else "dewa"
		ok(gs.quest < D.QUESTS.size() and D.QUESTS[gs.quest].id == id, "v1 misi %d menjadi %s" % [i, id])
		ok(gs.peta == "embun" and gs.pasangan == "" and gs.bendera.keys().all(func(k: String) -> bool: return k.begins_with("buah_dao_")) and gs.counts.wolf == 4 and gs.skills.es == 2, "v1 cerita kosong, sisanya utuh")
		gs.save_game()
		gs.load_game()
		ok(D.QUESTS[gs.quest].id == id, "v1 disimpan ulang sebagai v2")

func test_save() -> void:
	gs.new_game("petir", 4242)
	gs.stage = 4
	gs.stones = 77
	gs.pos = Vector2(100, 200)
	gs.quest = 5
	gs.peta = "lentera"
	gs.bendera = {"kenal_laras": true}
	gs.hati.laras = 5
	gs.pasangan = "laras"
	gs.teman = "laras"
	gs.sampingan = {"kuali": -1}
	gs.hadiah = {"laras": 3}
	gs.tunda = "tempa"
	gs.save_game()
	gs.stones = 88
	gs.save_game()
	gs.new_game("api", 1)
	ok(gs.has_save() and gs.load_game(), "muat")
	ok(gs.world_seed == 4242 and gs.stones == 88 and gs.pos == Vector2(100, 200) and gs.skills.petir is int and gs.quest == 5, "isi simpanan")
	ok(gs.peta == "lentera" and gs.bendera.has("kenal_laras") and gs.hati.laras == 5 and gs.pasangan == "laras" and gs.teman == "laras" and gs.sampingan == {"kuali": -1} and gs.hadiah == {"laras": 3} and gs.tunda == "tempa", "isi simpanan cerita")
	var good := FileAccess.get_file_as_string(gs.save_path)
	for bad in ["", "{rusak", "[]", "{\"v\":1}", good.left(good.length() / 2)]:
		put(gs.save_path, bad)
		gs.new_game("api", 1)
		ok(gs.load_game() and gs.stones == 77, "pulih dari cadangan: " + bad.left(12))
	gs.save_game()
	put(gs.save_path, "rusak")
	gs.save_game() # yang rusak tidak menimpa cadangan
	put(gs.save_path, "rusak")
	ok(gs.load_game() and gs.stones == 77, "cadangan bertahan")
	put(gs.save_path, "rusak")
	put(gs.save_path + ".bak", "rusak")
	gs.new_game("angin", 9)
	ok(not gs.has_save() and not gs.load_game() and gs.world_seed == 9, "rusak semua: false, keadaan utuh")

func bersih() -> void:
	var awal: String = gs.save_path.get_file().trim_suffix(".json")
	for f in DirAccess.get_files_at("user://"): if f.begins_with(awal): DirAccess.remove_absolute("user://" + f)

## Tiga slot, salin, hapus, cadangan, dan salinan sekali sebelum simpanan versi lama ditulis ulang.
func test_slot() -> void:
	bersih()
	gs.slot = 1
	ok(gs.jalur(1) == gs.save_path and gs.ringkas(1).is_empty() and gs.slot_terakhir([{}, {}, {}]) == 1, "slot kosong, slot 1 memakai berkas lama")
	gs.new_game("es", 11); gs.stones = 5; gs.play_time = 3700.0; gs.save_game()
	var satu := FileAccess.get_file_as_string(gs.jalur(1))
	gs.slot = 2
	gs.new_game("api", 22); gs.stage = 10; gs.stones = 9; gs.save_game()
	ok(FileAccess.get_file_as_string(gs.jalur(1)) == satu and gs.has_save(1) and gs.has_save(2) and not gs.has_save(3), "slot 2 tidak menyentuh slot 1")
	var r: Dictionary = gs.ringkas(1)
	ok(r.lama == 3700.0 and r.hari == 1 and r.bab.begins_with("Bab 1") and r.ranah == gs.Ranah.nama_tahap(0) and r.tempat == D.PETA.embun.nama and not r.cadangan, "ringkasan %s" % r)
	ok(not gs.salin_slot(3, 1) and not gs.salin_slot(1, 1) and FileAccess.get_file_as_string(gs.jalur(1)) == satu, "menyalin yang kosong ditolak")
	ok(gs.salin_slot(1, 3) and FileAccess.get_file_as_string(gs.jalur(3)) == satu, "salin ke slot kosong")
	ok(gs.salin_slot(2, 3) and gs._read(gs.jalur(3)).seed == 22 and gs._read(gs.jalur(3) + ".bak").seed == 11, "salin menimpa, isi lama jadi cadangan")
	ok(gs.slot_terakhir([1, 2, 3].map(gs.ringkas)) == 2, "salinan tidak dihitung lebih baru dari aslinya")
	put(gs.jalur(3), "rusak")
	r = gs.ringkas(3)
	ok(r.cadangan and not r.rusak, "cadangan dipakai dan disebut")
	gs.slot = 3
	ok(gs.load_game() and gs.world_seed == 11 and gs.dari_cadangan, "memuat dari cadangan ditandai")
	gs.save_game()
	ok(gs.load_game() and not gs.dari_cadangan, "sesudah disimpan lagi utuh")
	put(gs.jalur(3), "rusak"); put(gs.jalur(3) + ".bak", "rusak")
	ok(gs.ringkas(3) == {"rusak": true}, "rusak semua tidak disebut kosong")
	gs.hapus_slot(3)
	ok(gs.ringkas(3).is_empty() and gs.has_save(1) and gs.has_save(2), "hapus hanya satu slot")
	# versi lama
	var tua: Dictionary = JSON.parse_string(satu)
	tua.erase("versi")
	var isi := JSON.stringify(tua)
	put(gs.jalur(2), isi)
	gs.slot = 2
	ok(gs.load_game() and not FileAccess.file_exists(gs.jalur(2).trim_suffix(".json") + "_v3.0.json"), "memuat saja tidak menyalin")
	gs.save_game(); gs.stones = 77; gs.save_game()
	ok(FileAccess.get_file_as_string(gs.jalur(2).trim_suffix(".json") + "_v3.0.json") == isi and gs._read(gs.jalur(2)).versi == gs.VERSI, "salinan v3.0 persis aslinya")
	put(gs.jalur(2), isi.replace("\"seed\":11", "\"seed\":12"))
	gs.save_game()
	ok(FileAccess.get_file_as_string(gs.jalur(2).trim_suffix(".json") + "_v3.0.json") == isi, "salinannya sekali saja")
	tua.erase("babak2")
	ok(gs._versi(tua) == "2.5" and gs._versi({"v": 1.0}) == "1" and not "/" in gs._versi({"versi": "../x"}), "versi lama dikenali")
	gs.slot = 1
	bersih()

func test_kesulitan() -> void:
	var pl: Node2D = load("res://actors/player.gd").new()
	var mati := func(k: String) -> float:
		gs.new_game("api", 1); gs.kesulitan = k; gs.xp = gs.xp_need()
		bus.player_died.emit()
		return gs.xp / gs.xp_need()
	ok(mati.call("santai") == 1.0 and is_equal_approx(mati.call("biasa"), 0.9) and is_equal_approx(mati.call("berat"), 0.9), "hukuman mati")
	for k: String in gs.LUKA:
		gs.new_game("api", 1); gs.kesulitan = k
		gs.hp = 100.0
		pl._lose(10.0, "phys")
		ok(is_equal_approx(gs.hp, 100.0 - 10.0 * {"santai": 0.6, "biasa": 1.0, "berat": 1.4}[k]), "luka %s" % k)
	pl.free()
	gs.kesulitan = "santai"
	gs.stage = 8; gs.xp = gs.xp_need(); gs.add_item("p_fondasi", 1)
	gs.try_breakthrough(); bus.player_died.emit()
	ok(gs.xp == gs.xp_need() and gs.stage == 8 and gs.item_count("p_fondasi") == 0, "santai: gagal petir, kultivasi utuh, pil tetap habis")
	gs.save_game(); gs.kesulitan = "berat"
	ok(gs.load_game() and gs.kesulitan == "santai", "kesulitan tersimpan")
	var d: Dictionary = gs._read(gs.save_path)
	d.kesulitan = "dewa"; put(gs.save_path, JSON.stringify(d))
	ok(gs.load_game() and gs.kesulitan == "biasa", "kesulitan tak dikenal jadi biasa")

func put(p: String, s: String) -> void:
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_string(s)
	f.close()

# ---------- Simulasi tamat ----------
# Bot memakai API GS sungguhan; hanya lamanya jalan, tebas, dan petik yang diperkirakan.
# Jalan dan tingkat untuk musuh Pulau Embun; peta lain memakai rentang tingkat petanya.
const WALK := {"wolf": 25.0, "boar": 25.0, "snake": 45.0, "fox": 45.0, "rogue": 55.0, "golem": 70.0, "icewolf": 75.0, "firespirit": 75.0, "wolfking": 70.0, "naga": 90.0}
const LV := {"wolf": 2, "boar": 3, "snake": 5, "fox": 5, "rogue": 7, "golem": 9, "icewolf": 11, "firespirit": 11, "wolfking": 9, "naga": 15}
var t := 0.0
var kills := 0
var stuck := false
var failed := false

func tingkat(kind: String) -> int:
	if D.ENEMIES[kind].has("lv"): return D.ENEMIES[kind].lv
	var q: Dictionary = D.QUESTS[mini(gs.quest, D.QUESTS.size() - 1)]
	var lv := 0
	for r in D.PETA[q.peta].lv: if gs.syarat(r[0]): lv = roundi(r[1] + r[2] * 0.5)
	return LV[kind] if LV.has(kind) and gs.quest < D.misi("gurun") else maxi(lv, LV.get(kind, 0))

func simulate(el: String) -> void:
	gs.new_game(el, 1)
	world.reset()
	var orang := Node2D.new()
	orang.add_to_group("player")
	root.add_child(orang)
	t = 0.0
	kills = 0
	stuck = false
	failed = false
	var log := ""
	while gs.quest < D.awal_babak_dua() and not stuck:      # babak dua punya simulasi sendiri
		var q: Dictionary = D.QUESTS[gs.quest]
		var guard := 0
		while not gs.quest_ready() and not stuck:
			guard += 1
			if guard > 3000: stuck = true
			match q.type:
				"stage": cultivate()
				"collect": gather(q.what, q.goal)
				"kill": hunt(q.what, q.goal)
				"sword": forge()
				"learn": learn_any()
				"sekte": rintis(q)
				"go", "tempat":
					t += 60.0
					gs.peta = q.peta
					world.peta = q.peta
					world.tempat = {q.what: Vector2.ZERO}
		t += 25.0 + q.done.size() * 6.0 # pulang & baca
		if stuck: break
		gs.peta = q.lapor
		world.peta = q.lapor
		gs._talk_key = []
		var i: int = gs.quest
		if q.npc != "": bus.talk.emit(q.npc)
		else: for k in 20: if gs.quest == i: gs._otomatis()
		ok(gs.quest == i + 1, "misi %s selesai dengan akar %s" % [q.id, el])
		stuck = gs.quest != i + 1
		gs.adegan_habis()
		spend()
		log += "%s %d' | " % [q.id, t / 60.0]
	print("%s: %.2f jam, %d musuh, batu %d, pedang %d, jurus %s\n  %s" % [el, t / 3600.0, kills, gs.stones, gs.sword, gs.skills, log])
	orang.free()
	world.peta = "embun"
	ok(not stuck and gs.stage == 24, "tamat dengan akar " + el)
	ok(t > 5 * 3600 and t < 14 * 3600, "waktu tamat wajar %s: %.2f jam" % [el, t / 3600.0])

func fight(kind: String) -> void:
	var e: Dictionary = FOES[kind]
	var lv := tingkat(kind)
	var hp: float = 35.0 * pow(1.22, lv) * e.hp
	var best := 0.0
	for s in gs.skills: best = maxf(best, gs.skill_mult(s))
	t += hp / (gs.atk() * (0.9 + 0.25 * best)) + 9.0 # mencari sasaran berikutnya
	kills += 1
	bus.enemy_killed.emit(kind, lv, Vector2.ZERO)
	gs.add_item("stone", roundi(e.stones * (1.0 + lv * 0.22)))
	for i in ["core", "scale"]:
		var c: float = e.get(i, 0.0)
		if c > 0.0 and c < 1.0: c += lv * 0.012
		gs.add_item(i, int(c) + int(randf() < c - floorf(c)))
	if kills % 4 == 0: t += 12.0 # pulih

func hunt(kind: String, n: int) -> void:
	# bos dan daerah jauh dihadapi setelah cukup kuat
	while gs.stage < mini(tingkat(kind), 23) and gs.stage + 1 not in gs.MAJOR: minor()
	t += WALK.get(kind, 60.0)
	for i in n: fight(kind)

func minor() -> void:
	while gs.xp < gs.xp_need():
		t += 5.0
		gs.gain_xp(gs.meditation_rate(1.8) * 5.0)
	ok(gs.try_breakthrough(), "terobos kecil")

func cultivate() -> void:
	if not gs.MAJOR.has(gs.stage + 1):
		minor()
		return
	var pill: String = gs.MAJOR[gs.stage + 1][0]
	var need: Dictionary = D.RECIPES[pill].need
	for k in need: gather(k, need[k])
	ok(gs.craft(pill), "racik " + pill)
	while gs.xp < gs.xp_need():
		t += 5.0
		gs.gain_xp(gs.meditation_rate(1.8) * 5.0)
	ok(gs.try_breakthrough(), "mulai tribulation")
	t += 90.0
	var fail: bool = gs.stage == 11 and not failed # sekali gagal di Inti Emas: harus bisa meracik ulang
	failed = failed or fail
	gs.finish_tribulation(not fail)

func gather(id: String, n: int) -> void:
	if gs.item_count(id) >= n: return
	t += 60.0
	while gs.item_count(id) < n:
		match id:
			"herb", "ore":
				t += 9.0
				gs.add_item(id, 1)
			"lotus", "flame":
				t += 14.0
				gs.add_item(id, 1)
			"core": fight("rogue" if gs.stage < 11 else "icewolf")
			"scale": fight("snake")
			_:      # bahan peta: jatuhan musuhnya, kira-kira satu dari dua
				t += 20.0
				gs.add_item(id, 1)

func forge() -> void:
	var c: Dictionary = gs.sword_price()
	gather("ore", c.ore)
	while gs.stones < c.stone: fight("wolf")
	ok(gs.upgrade_sword(), "tempa")

## Rintisan pulau lewat API-nya; menunggu sehari = 12 menit semedi.
func rintis(q: Dictionary) -> void:
	var sekte: Node = root.get_node("Sekte")
	var di: Array = Bot.rintis_di(q, sekte)
	if di[0] != "":
		gs.peta = di[0]
		world.peta = di[0]
	t += 60.0
	var h: Array = Bot.rintis(q, gs, sekte)
	match h[0]:
		"barang":
			if h[1] == "stone": while gs.stones < h[2]: fight("wolf")
			elif h[1] in ["herb", "lotus", "flame", "ore", "core", "scale"]: gather(h[1], h[2])
			else: gs.add_item(h[1], h[2]); t += 60.0
		"hari", "tolak":
			t += 720.0
			gs.gain_xp(gs.meditation_rate(1.8) * 720.0)
			world.day += 1
			sekte.hari += 1
			sekte._satu_hari()
		"tunggu":
			t += 180.0
			gs.gain_xp(gs.meditation_rate(1.8) * 180.0)
			world.tod += 0.25
			if world.tod >= 1.0: world.tod -= 1.0; world.day += 1
		"serbuan":
			t += 150.0
			sekte.rintis.catat_bertahan(true)
		"tempat": world.tempat = {"kemah_void": Vector2.ZERO}
	sekte.rintis.tiba()

func learn_any() -> void:
	var id: String = "angin" if not gs.skills.has("angin") else "es"
	while gs.stage < gs.skill_price(id).stage: minor()
	while gs.stones < gs.skill_price(id).stone: fight("wolf")
	ok(gs.learn(id), "belajar")

func spend() -> void:
	if gs.quest < D.misi("pasang"): return
	while true:
		var c: Dictionary = gs.sword_price()
		if c.is_empty() or c.size() > 2 or gs.stones < c.stone or gs.stage < gs.sword: break      # +11 ke atas butuh bahan benua
		gather("ore", c.ore)
		gs.upgrade_sword()
	for id in gs.skills.keys():
		var c: Dictionary = gs.skill_price(id)
		if not c.is_empty() and gs.stage >= c.stage and gs.stones >= c.stone: gs.learn(id)
