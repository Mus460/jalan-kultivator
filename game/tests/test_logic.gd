extends SceneTree
## ./run.sh headless -s res://tests/test_logic.gd
const D := preload("res://logic/data.gd")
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
	FOES = load("res://actors/enemy_base.gd").K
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
	test_save()
	test_habitat()
	for el in D.SKILLS: simulate(el)
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(gs.save_path + x)
	print("test_logic: ", "LULUS" if fails == 0 else "%d GAGAL" % fails)
	quit(1 if fails else 0)

func test_data() -> void:
	ok(D.QUESTS.size() >= 12, "minimal 12 quest")
	var sources := {} # bahan yang selalu bisa didapat lagi: dibeli, dipanen, atau jatuhan musuh biasa
	for h in world.HARVEST.values(): sources[h] = true
	for k in D.ENEMIES:
		ok(FOES.has(k), "musuh %s ada di enemy_base" % k)
		for i in ["core", "scale"]:
			if not D.ENEMIES[k].get("boss", false) and FOES[k][i] > 0.0: sources[i] = true
	for id in D.RECIPES:
		var cost := 0
		for k in D.RECIPES[id].need:
			ok(sources.has(k), "%s terbarukan" % k)
			ok(D.ITEMS[k].buy > 0, "%s dijual pedagang" % k)
			cost += D.ITEMS[k].buy * D.RECIPES[id].need[k]
		ok(D.ITEMS[id].sell < cost, "tak ada untung beli-racik-jual " + id)
	for id in D.ITEMS: ok(D.ITEMS[id].buy == 0 or D.ITEMS[id].sell < D.ITEMS[id].buy, "harga jual < beli " + id)
	for i in D.QUESTS.size():
		var q: Dictionary = D.QUESTS[i]
		ok(D.NPCS.has(q.npc) and not q.done.is_empty(), "quest %s npc/done" % q.id)
		for n in D.NPCS: ok(q.say.has(n) or q.type == "talk" and q.npc == n, "quest %s ucapan %s" % [q.id, n])
		for r in q.reward: ok(r == "xp" or D.ITEMS.has(r), "hadiah " + r)
		if q.type == "kill": ok(D.ENEMIES.has(q.what), "musuh " + q.what)
		if q.type == "collect": ok(D.ITEMS.has(q.what), "barang " + q.what)
		# resep pil terbuka sebelum quest yang membutuhkannya
		if q.type == "stage" and gs.MAJOR.has(q.goal): ok(D.RECIPES[gs.MAJOR[q.goal][0]].quest <= i, "resep terbuka di " + q.id)

func test_numbers() -> void:
	gs.new_game("es", 5)
	ok(gs.skills == {"es": 1}, "hanya jurus akar yang gratis")
	ok(is_equal_approx(gs.skill_mult("es"), D.SKILLS.es.power * 1.5) and gs.skill_mult("api") == 0.0, "bonus akar roh")
	gs.skills.api = 1
	ok(is_equal_approx(gs.skill_mult("api"), D.SKILLS.api.power), "tanpa bonus bukan akar")
	var names := {0: "Pemurnian Qi Lapis 1", 8: "Pemurnian Qi Lapis 9", 9: "Pembangunan Fondasi Awal", 14: "Inti Emas Akhir", 16: "Jiwa Baru Lahir Tengah", 18: "Transformasi Dewa"}
	for s in names:
		gs.stage = s
		ok(gs.stage_name() == names[s], "nama tahap %d: %s" % [s, gs.stage_name()])
	ok(gs.realm() == 4, "ranah 4")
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
		if q.type != "kill" or D.ENEMIES[q.what].get("boss", false): continue
		gs.new_game("api", 7)
		gs.quest = i
		var at: Variant = gs.quest_info().target
		ok(at is Vector2, "penunjuk arah " + q.id)
		if not at is Vector2: continue
		var n := 0
		for k in 200: n += int(foes.pick_kind(at) == q.what)
		ok(n > 40, "%s sering muncul di tujuannya (%d/200)" % [q.what, n])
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
	ok(gs.quest == 1 and gs.dialog("tetua") == Array(D.QUESTS[0].done, TYPE_STRING, "", null), "talk sekali, dialog selesai")
	ok(gs.dialog("kitab")[0] == D.QUESTS[1].say.kitab[0], "dialog mengikuti quest")
	gs.quest = 3
	gs.counts = {"wolf": 9, "base": 9}
	ok(gs.quest_progress() == 0, "bunuh dihitung sejak quest mulai")
	bus.enemy_killed.emit("wolf", 1, Vector2.ZERO)
	ok(gs.quest_progress() == 1 and gs.xp > 0.0, "bunuh menambah kemajuan & xp")
	gs.quest = 9
	gs.counts = {"wolfking": 1}
	ok(gs.quest_ready(), "bos yang sudah kalah tetap dihitung")

func test_save() -> void:
	gs.new_game("petir", 4242)
	gs.stage = 4
	gs.stones = 77
	gs.pos = Vector2(100, 200)
	gs.quest = 5
	gs.save_game()
	gs.stones = 88
	gs.save_game()
	gs.new_game("api", 1)
	ok(gs.has_save() and gs.load_game(), "muat")
	ok(gs.world_seed == 4242 and gs.stones == 88 and gs.pos == Vector2(100, 200) and gs.skills.petir is int and gs.quest == 5, "isi simpanan")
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

func put(p: String, s: String) -> void:
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_string(s)
	f.close()

# ---------- Simulasi tamat ----------
# Bot memakai API GS sungguhan; hanya lamanya jalan, tebas, dan petik yang diperkirakan.
const WALK := {"wolf": 25.0, "boar": 25.0, "snake": 45.0, "fox": 45.0, "rogue": 55.0, "golem": 70.0, "icewolf": 75.0, "firespirit": 75.0, "wolfking": 70.0, "naga": 90.0}
const LV := {"wolf": 2, "boar": 3, "snake": 5, "fox": 5, "rogue": 7, "golem": 9, "icewolf": 11, "firespirit": 11, "wolfking": 9, "naga": 15}
var t := 0.0
var kills := 0
var stuck := false
var failed := false

func simulate(el: String) -> void:
	gs.new_game(el, 1)
	t = 0.0
	kills = 0
	stuck = false
	failed = false
	var log := ""
	while gs.quest < D.QUESTS.size() and not stuck:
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
		t += 25.0 + q.done.size() * 6.0 # pulang & baca
		gs._talk_key = []
		bus.talk.emit(q.npc)
		spend()
		log += "%s %d' | " % [q.id, t / 60.0]
	print("%s: %.2f jam, %d musuh, batu %d, pedang %d, jurus %s\n  %s" % [el, t / 3600.0, kills, gs.stones, gs.sword, gs.skills, log])
	ok(not stuck and gs.stage == 18, "tamat dengan akar " + el)
	ok(t > 2 * 3600 and t < 4 * 3600, "waktu tamat wajar %s: %.2f jam" % [el, t / 3600.0])

func fight(kind: String) -> void:
	var e: Dictionary = FOES[kind]
	var hp: float = 35.0 * pow(1.22, LV[kind]) * e.hp
	var best := 0.0
	for s in gs.skills: best = maxf(best, gs.skill_mult(s))
	t += hp / (gs.atk() * (0.9 + 0.25 * best)) + 9.0 # mencari sasaran berikutnya
	kills += 1
	bus.enemy_killed.emit(kind, LV[kind], Vector2.ZERO)
	gs.add_item("stone", roundi(e.stones * (1.0 + LV[kind] * 0.22)))
	for i in ["core", "scale"]:
		var c: float = e[i]
		if c > 0.0 and c < 1.0: c += LV[kind] * 0.012
		gs.add_item(i, int(c) + int(randf() < c - floorf(c)))
	if kills % 4 == 0: t += 12.0 # pulih

func hunt(kind: String, n: int) -> void:
	# bos dan daerah jauh dihadapi setelah cukup kuat
	while gs.stage < mini(LV[kind], 17) and gs.stage + 1 not in gs.MAJOR: minor()
	t += WALK[kind]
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
	ok(gs.try_breakthrough(), "mulai kesengsaraan")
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

func forge() -> void:
	var c: Dictionary = gs.sword_price()
	gather("ore", c.ore)
	while gs.stones < c.stone: fight("wolf")
	ok(gs.upgrade_sword(), "tempa")

func learn_any() -> void:
	var id: String = "angin" if not gs.skills.has("angin") else "es"
	while gs.stage < gs.skill_price(id).stage: minor()
	while gs.stones < gs.skill_price(id).stone: fight("wolf")
	ok(gs.learn(id), "belajar")

func spend() -> void:
	if gs.quest < 6: return
	while true:
		var c: Dictionary = gs.sword_price()
		if c.is_empty() or gs.stones < c.stone or gs.stage < gs.sword: break
		gather("ore", c.ore)
		gs.upgrade_sword()
	for id in gs.skills.keys():
		var c: Dictionary = gs.skill_price(id)
		if not c.is_empty() and gs.stage >= c.stage and gs.stones >= c.stone: gs.learn(id)
