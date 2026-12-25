extends SceneTree
## Bot memainkan alur utuh dari layar judul: berjalan, memetik, bicara, bertempur, meracik, terobos sampai tamat, kedua bos, mati, simpan-muat.
## ./run.sh headless --fixed-fps 60 -s res://tests/playthrough.gd [-- --root=es --seed=7]
## Gagal bila ada pernyataan yang meleset ATAU satu saja error/peringatan mesin maupun skrip.
class Watch extends Logger:
	var found: Array[String] = []
	func _log_error(fn: String, file: String, line: int, code: String, why: String, _n: bool, kind: int, _bt: Array[ScriptBacktrace]) -> void:
		if kind != ERROR_TYPE_WARNING or not why.contains("leaked"): found.append("%s:%d %s %s %s" % [file, line, fn, code, why])

var D: GDScript      # bukan preload: data.gd menarik skrip yang memakai autoload, yang belum ada saat skrip utama disusun
const Bot := preload("res://tests/bot_jujur.gd")
var log_ := Watch.new()
var W: Node
var GS: Node
var bus: Node
var main: Node
var ui: Node
var pl: Node2D
var mgr: Node2D
var cb: Node2D
var sim: Node2D
var fails := 0
var el := "api"
var sd := "7"

func _initialize() -> void:
	OS.add_logger(log_)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--root="): el = a.substr(7)
		if a.begins_with("--seed="): sd = a.substr(7)
	_run()

func ok(c: bool, what: String) -> bool:
	if not c: fails += 1
	print("  ok   " if c else "  GAGAL ", what)
	return c

func wait(s: float) -> void:
	for k in ceili(s * 60.0): await physics_frame

func until(f: Callable, sec: float) -> bool:
	for k in ceili(sec * 60.0):
		if f.call(): return true
		await physics_frame
	return f.call()

func key(code: Key) -> void:
	for down in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code; e.physical_keycode = code; e.pressed = down
		Input.parse_input_event(e)
		await process_frame
		await process_frame

func bind() -> void:
	pl = get_first_node_in_group("player")
	cb = get_first_node_in_group("combat")
	sim = get_first_node_in_group("sim")
	mgr = main.root.get_node("Entities/Enemies")

## Berjalan memakai masukan gerak, bukan teleport.
func walk(to: Vector2, near := 20.0, limit := 90.0) -> bool:
	var path: Array[Vector2i] = mgr.path(pl.position, to)
	var again := 0
	var k := 0
	var stuck := 0
	var last: Vector2 = pl.position
	for f in int(limit * 60.0):
		if pl.position.distance_to(to) < near: break
		if k >= path.size():       # terdorong dari jalur: cari lagi
			again += 1
			if again > 5: break
			path = mgr.path(pl.position, to)
			k = 0
			await physics_frame
			continue
		var at: Vector2 = W.center(path[k])
		if pl.position.distance_to(at) < 7.0: k += 1; continue
		pl.move_override = pl.position.direction_to(at)
		pl.aim_override = pl.position + pl.move_override * 40.0
		GS.hp = maxf(GS.hp, GS.max_hp() * 0.5)       # perjalanan bukan uji bertahan hidup
		await physics_frame
		if f % 60 == 59:
			stuck = stuck + 1 if pl.position.distance_to(last) < 4.0 else 0
			last = pl.position
			if stuck >= 2: path = mgr.path(pl.position, to); k = 0; pl.dash()
	pl.move_override = Vector2.ZERO
	await wait(0.4)
	if pl.position.distance_to(to) < near + 12.0: return true
	print("  tertahan di %s menuju %s, langkah %d dari %d, laju %s, api %s" % [pl.position, to, k, path.size(), pl.vel, W.burn[W.idx(pl.position)]])
	peek(W.tile(pl.position))
	return false

## Petak di sekitar titik bermasalah: # tebing, o benda, ~ air, . lapang, P pemain, X tujuan.
func peek(t: Vector2i) -> void:
	for y in range(t.y - 5, t.y + 6):
		var s := ""
		for x in range(t.x - 8, t.x + 9):
			var i := y * 256 + x
			s += "P" if W.tile(pl.position) == Vector2i(x, y) else "X" if t == Vector2i(x, y) else "#" if W.cliff[i] or W.solid[i] else "w" if W.wall[i] > 0.0 else "o" if W.obj[i] else "~" if W.water[i] > 0.1 else "."
		print("  ", s)

func npc(id: String) -> Vector2:
	for n in W.npcs: if n.id == id: return n.pos
	return Vector2.ZERO

## Hampiri, tekan E, baca sampai habis, pamit.
func talk(id: String) -> void:
	ok(await walk(npc(id) + Vector2(0, 18), 14.0), "sampai di dekat " + id)
	await key(KEY_E)
	if not ok(ui.kind == "talk" and ui.panel.arg.id == id, "E membuka dialog " + id): return
	ok(ui.panel.arg.lines.size() > 0 and str(ui.panel.arg.lines[0]) != "...", "%s: %s" % [id, str(ui.panel.arg.lines[0]).left(60)])
	for k in 200:      # E membaca baris, memilih jawaban pertama, dan menekan tombol yang terfokus di akhir
		if ui.kind != "talk" or ui.panel._selesai: break
		await key(KEY_E)
	if ui.kind == "talk": await key(KEY_ESCAPE)
	await until(func() -> bool: return ui.kind == "" and not paused or ui.kind == "ending", 2.0)
	if ui.kind == "ending": await key(KEY_ENTER)

## Bertarung sungguhan: dekati, tebas, dan rapalkan jurus. heal = pil tak terbatas.
func fight(e: Node2D, sec: float, range_ := 26.0) -> bool:
	var f := 0
	while is_instance_valid(e) and e.hp > 0.0 and f < sec * 60.0:
		if pl.dead: await wait(4.0); f += 240; continue
		var to: Vector2 = e.position - pl.position
		pl.aim_override = e.position
		var near: float = e.hit_dist(pl.position)
		if near > 40.0 and f % 90 == 89 and not e.los(pl.position): await walk(e.position, 40.0, 4.0)       # terhalang: memutar
		pl.move_override = to.normalized() if near > range_ else (to.orthogonal().normalized() * 0.4)
		if near < 30.0 and f % 12 == 0: pl.attack()
		if f % 40 == 7 and GS.petak[f / 40 % 5] != "": pl.cast(GS.petak[f / 40 % 5])
		if f % 150 == 90: pl.dash()
		if GS.hp < GS.max_hp() * 0.4: GS.hp = GS.max_hp()
		f += 1
		await physics_frame
	pl.move_override = Vector2.ZERO
	return not is_instance_valid(e) or e.hp <= 0.0

func place(p: Vector2) -> void:
	for k in 300:
		var q := p + Vector2.from_angle(k * 2.4) * k
		if not W.blocked(q) and W.depth_at(q) < 0.1: pl.position = q; break
	pl.vel = Vector2.ZERO
	pl._reset_view()

func tribulation(to_stage: int) -> void:
	var pill: String = GS.MAJOR[to_stage][0]
	GS.quest = maxi(GS.quest, D.RECIPES[pill].quest)
	for id in D.RECIPES[pill].need: GS.add_item(id, D.RECIPES[pill].need[id])
	ok(GS.craft(pill), "meracik " + D.ITEMS[pill].name)
	place(W.spawn + Vector2(0, 40))
	GS.stage = to_stage - 1
	GS.xp = GS.xp_need() * 1.05
	GS.hp = GS.max_hp()
	await key(KEY_B)
	if not ok(GS.tribulation, "B memulai tribulation"): return
	var hits := 0
	var t := 0
	while GS.tribulation and t < 60 * 60:       # berputar menghindar seperti pemain
		pl.move_override = Vector2.from_angle(t * 0.03)
		var was: float = GS.hp
		await physics_frame
		if GS.hp < was - 1.0: hits += 1; GS.hp = maxf(GS.hp, GS.max_hp() * 0.6)
		t += 1
	pl.move_override = Vector2.ZERO
	ok(GS.stage == to_stage, "selamat dari petir: %s (%d dtk, kena %d)" % [GS.stage_name(), t / 60, hits])
	await until(func() -> bool: return ui.kind == "ascend", 3.0)
	ok(ui.kind == "ascend" and paused, "layar naik ranah")
	await key(KEY_ENTER)
	await until(func() -> bool: return ui.kind == "" and not paused, 2.0)
	ok(ui.kind == "" and not paused, "lanjut setelah naik ranah")

func _run() -> void:
	await process_frame
	D = load("res://logic/data.gd")
	W = root.get_node("World"); GS = root.get_node("GS"); bus = root.get_node("Bus")
	GS.save_path = "user://save_uji_main_%d.json" % OS.get_process_id()      # salinan proyek lain bisa diuji bersamaan
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(GS.save_path + x)
	main = load("res://core/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	ui = main.ui
	ui.cfg_path = "user://settings_uji_%d.cfg" % OS.get_process_id()
	await wait(0.3)

	print("Mulai")
	ok(ui.kind == "title" and not GS.has_save(), "layar judul tanpa simpanan (%s, %s)" % [ui.kind, GS._read_any()])
	seed(int(sd))
	ui.begin(el)
	ok(await until(func() -> bool: return ui.playing, 20.0), "permainan baru dimulai (benih %d)" % GS.world_seed)
	bind()
	W.tod = 0.35
	ok(pl.position.distance_to(W.spawn) < 1.0 and GS.skills.has(el), "mulai di sekte dengan jurus akar")
	await key(KEY_M); ok(ui.kind == "map", "peta"); await key(KEY_M); await wait(0.2)

	print("Cerita awal")
	await talk("tetua"); ok(GS.quest == D.misi("napas"), "misi pertama selesai")
	pl.meditate()
	ok(await until(func() -> bool: return GS.xp >= GS.xp_need(), 120.0), "meditasi mengisi kultivasi")
	await key(KEY_B); ok(GS.stage == 1, "terobosan minor: " + GS.stage_name())
	await talk("tetua"); ok(GS.quest == D.misi("sumur"), "misi napas selesai")
	await key(KEY_Y)
	if ok(ui.kind == "pohon" and GS.dao.poin() > 0, "Y membuka Dao Tree, %d poin" % GS.dao.poin()):
		var sim_: String = GS.dao.saran()[0]
		var poin: int = GS.dao.poin()
		ui.panel._pilih(sim_)
		ui.panel.action.pressed.emit()
		ok(GS.dao.punya(sim_) == 1 and GS.dao.poin() == poin - GS.dao.harga(sim_), "simpul pertama terbuka: " + GS.dao.simpul()[sim_].n)
		await key(KEY_ESCAPE)
		await until(func() -> bool: return ui.kind == "" and not paused, 2.0)
	var got := 0
	for i in 65536:       # rumput terdekat dulu
		if got >= 5: break
		var best := Vector2i(-1, -1)
		for j in 65536:
			if W.obj[j] == W.O.HERB and (best.x < 0 or W.center(Vector2i(j & 255, j >> 8)).distance_squared_to(pl.position) < W.center(best).distance_squared_to(pl.position)): best = Vector2i(j & 255, j >> 8)
		for k in 4:       # serigala bisa mendorong menjauh sesaat sebelum memetik
			await walk(W.center(best), 10.0)
			await key(KEY_E)
			if W.obj[best.y * 256 + best.x] != W.O.HERB: break
		if W.obj[best.y * 256 + best.x] == W.O.HERB: ok(false, "rumput %s tidak terpetik dari %s, api %.1f, dinding %.1f, mati %s, layar %s, jeda %s" % [best, pl.position, W.burn[best.y * 256 + best.x], W.wall[best.y * 256 + best.x], pl.dead, ui.kind, paused]); peek(best); break
		got += 1
		await wait(1.6)
	await until(func() -> bool: return GS.item_count("herb") >= 5, 5.0)      # rumput yang dipetik melayang dulu ke pemain
	ok(GS.item_count("herb") >= 5, "memetik rumput sungguhan (%d kali)" % got)
	await talk("alkemis"); ok(GS.quest == D.misi("atap_bocor") and GS.item_count("herb") == D.QUESTS[D.misi("sumur")].reward.get("herb", 0), "rumput diserahkan")
	for k in 6:      # dapur yang bocor: berjalan ke tapaknya, membangun lewat API yang sama dengan layarnya
		if GS.quest != D.misi("atap_bocor") or GS.quest_ready(): break
		if k == 0: ok(await walk(W.tempat.rintis_dapur, 24.0), "berjalan ke dapur yang bocor")
		var h: Array = Bot.rintis(D.QUESTS[GS.quest], GS, root.get_node("Sekte"))
		if h[0] == "barang": GS.add_item(h[1], h[2])
		await wait(0.3)
	if D.QUESTS[D.misi("atap_bocor")].npc != "": await talk(D.QUESTS[D.misi("atap_bocor")].npc)
	else:
		await wait(2.0)
		while ui.kind == "talk": await key(KEY_E)
	ok(GS.quest == D.misi("serigala"), "dapur diperbaiki, misi atap selesai")
	place(W.spawn + Vector2(400, 0))
	mgr.auto = false
	for k in 5:
		var e: Node2D = mgr.spawn("wolf", pl.position + Vector2(70, 20), 0)
		e.provoke()
		if not await fight(e, 40.0): print("  serigala lolos: keadaan %d di %s, pemain %s, hp %.0f/%.0f" % [e.state, e.position, pl.position, e.hp, e.max_hp])
	ok(GS.counts.get("wolf", 0) >= 5, "lima serigala tumbang")
	await wait(2.0); ok(GS.stones > 50, "spirit stone terpungut: %d" % GS.stones)
	place(W.spawn)
	await talk("tetua"); ok(GS.quest == D.misi("tempa"), "misi serigala selesai")
	GS.add_item("ore", 3); GS.add_item("stone", 40)
	ok(GS.upgrade_sword(), "tempa pedang")
	await talk("pedagang"); ok(GS.quest == D.misi("jurus"), "misi tempa selesai")
	print("Senjata latihan")
	place(W.spawn + Vector2(420, 0))
	for id: String in ["gol1", "tom1", "pal1"]:
		ok(GS.pakai_alat(id), "memakai " + D.ITEMS[id].name)
		var e: Node2D = mgr.spawn("wolf", pl.position + Vector2(60, 10), 2)
		e.provoke()
		ok(await fight(e, 30.0), "serigala tumbang dengan " + GS.jenis_senjata())
	GS.lepas_alat("senjata")
	place(W.spawn)
	GS.stage = 5; GS.add_item("stone", 2000)
	for s in D.SKILLS: if not GS.skills.has(s): ok(GS.learn(s), "belajar " + s)
	await talk("kitab"); ok(GS.quest == D.misi("pasang"), "misi jurus selesai")

	print("Kelima jurus")
	GS.qi = GS.max_qi(); GS.hp = GS.max_hp()
	place(W.spawn + Vector2(420, 0)); await wait(0.5)
	for s in D.SKILLS:
		var e: Node2D = mgr.spawn("boar", pl.position + Vector2(60, 0), 6)
		for k in 200:
			if not W.blocked(e.position) and e.los(pl.position): break
			e.position = pl.position + Vector2(30 + k % 40, 0).rotated(k * 0.5)
		pl.cooldowns.clear(); GS.qi = GS.max_qi(); GS.hp = GS.max_hp()
		pl.aim_override = e.position
		var q0: float = GS.qi
		await key([KEY_1, KEY_2, KEY_3, KEY_4, KEY_5][D.SKILLS.keys().find(s)])
		var hurt := await until(func() -> bool: return not is_instance_valid(e) or e.hp < e.max_hp, 1.5)
		ok(GS.qi < q0 and hurt, "%s melukai dan memakai Qi" % D.SKILLS[s].name)
		if is_instance_valid(e): e.queue_free()
		await wait(0.3)
	var wet := -1
	for i in 65536: if W.water[i] > 0.4 and W.obj[i] == 0 and (wet < 0 or W.center(Vector2i(i & 255, i >> 8)).distance_to(W.spawn) < W.center(Vector2i(wet & 255, wet >> 8)).distance_to(W.spawn)): wet = i
	var wp: Vector2 = W.center(Vector2i(wet & 255, wet >> 8))
	place(wp); pl.cooldowns.clear(); GS.qi = GS.max_qi(); pl.aim_override = wp; await wait(0.3); pl.cast("es")
	ok(await until(func() -> bool: return Array(W.ice).any(func(x: float) -> bool: return x > 0.0), 2.0), "Frost Palm membekukan air")

	print("Racik dan toko")
	GS.add_item("herb", 3); GS.add_item("lotus", 1)
	ok(GS.craft("p_heal") and GS.craft("p_qi"), "racik Healing Pill dan Qi Pill")
	ok(GS.buy("p_heal") and GS.sell("p_heal"), "beli dan jual")
	GS.hp = 5.0; await key(KEY_H); ok(GS.hp > 5.0 + GS.max_hp() * 0.4, "H menelan Healing Pill")
	GS.qi = 1.0; await key(KEY_R); ok(GS.qi > GS.max_qi() * 0.5, "R menelan Qi Pill")

	print("Fondasi dan terbang")
	await tribulation(9)
	await key(KEY_Y)      # jurus baru dituju langsung di pohon: "Buka semuanya" menempuh jalannya sekaligus
	var baru := el + "_a"
	ui.panel._pilih(GS.dao.simpul().keys().filter(func(id: String) -> bool: return GS.dao.simpul()[id].get("jurus", "") == baru)[0])
	ui.panel.action.pressed.emit()
	await key(KEY_ESCAPE)
	await until(func() -> bool: return ui.kind == "" and not paused, 2.0)
	print("  simpul dibuka: ", ", ".join(Bot.tata_diri(GS)))
	if ok(baru in GS.petak, "jurus baru dari Dao Tree masuk petak: %s" % [GS.petak]):
		place(W.spawn + Vector2(420, 0)); await wait(0.3)
		GS.qi = GS.max_qi(); pl.cooldowns.clear()
		var q0: float = GS.qi
		await key([KEY_1, KEY_2, KEY_3, KEY_4, KEY_5][GS.petak.find(baru)])
		ok(GS.qi < q0 and pl.cooldowns.get(baru, 0.0) > 0.0, "tombol petak melepas " + Bot.Aktif.AKTIF[baru].n)
		await wait(1.0)
	GS.qi = GS.max_qi()
	place(W.spawn + Vector2(300, 0))
	await key(KEY_F); await wait(0.6)
	ok(pl.flying and pl.z > 10.0, "F terbang")
	pl.move_override = Vector2(1, 0.3); await wait(2.0); pl.move_override = Vector2.ZERO
	GS.qi = 0.5
	ok(await until(func() -> bool: return not pl.flying and pl.z <= 0.0, 4.0) and not W.blocked(pl.position), "Qi habis, mendarat di pijakan aman")

	print("Wolf King")
	mgr.auto = true
	await tribulation(12)
	print("  simpul dibuka: ", ", ".join(Bot.tata_diri(GS)))
	Bot.pilih_senjata(GS, "wolfking")
	ok(GS.jenis_senjata() == "tombak", "tombak dipilih melawan raja (%s)" % GS.jenis_senjata())
	place(W.boss_wolf.move_toward(W.spawn, 420.0))
	ok(await until(func() -> bool: return mgr._boss.wolfking < 0.0, 5.0), "raja muncul di sarangnya")
	ok(await walk(W.boss_wolf, 90.0), "berjalan ke sarang raja")
	var king: Node2D = null
	for e in get_nodes_in_group("enemies"): if e.kind == "wolfking": king = e
	if ok(king != null, "raja ditemukan"):
		king.provoke()
		ok(await fight(king, 240.0), "raja tumbang")
	ok(GS.counts.get("wolfking", 0) == 1 and mgr._boss.wolfking > 0.0, "kemenangan tercatat")
	await wait(3.0)

	print("Jiwa Baru dan Naga")
	await tribulation(15)
	print("  simpul dibuka: ", ", ".join(Bot.tata_diri(GS)))
	GS.stage = 17
	place(W.boss_naga.move_toward(W.spawn, 330.0))
	ok(await until(func() -> bool: return mgr._boss.naga < 0.0, 5.0), "naga muncul di laut")
	var naga: Node2D = null
	for e in get_nodes_in_group("enemies"): if e.kind == "naga": naga = e
	if ok(naga != null, "naga ditemukan"):
		var flood := [0]
		naga.provoke()
		ok(await fight(naga, 300.0, 22.0), "naga tumbang di fase %d" % (naga.phase if is_instance_valid(naga) else 3))
	ok(GS.counts.get("naga", 0) == 1, "kemenangan tercatat")
	await wait(4.0)

	print("Mati")
	var x0: float = GS.xp_need() * 0.5
	GS.xp = x0; pl._inv = 0.0; pl._dash_t = 0.0
	pl.hurt(1e9, "phys", pl.position + Vector2(5, 0))
	ok(pl.dead and GS.xp < x0, "tumbang dan kultivasi berkurang")
	await wait(0.3); ok(ui.kind == "dead", "layar mati")
	ok(await until(func() -> bool: return not pl.dead and ui.kind == "", 6.0) and pl.position.distance_to(W.spawn) < 30.0 and GS.hp > GS.max_hp() * 0.9, "bangkit di sekte")

	print("Simpan dan muat")
	place(W.spawn + Vector2(120, 60)); await wait(0.3)
	var before := {}
	for k in ["world_seed", "root_element", "stage", "stones", "inv", "skills", "sword", "quest", "counts", "peta", "bendera", "hati", "alat"]:
		before[k] = GS.get(k).duplicate() if GS.get(k) is Dictionary else GS.get(k)
	var pohon := [GS.dao.simpan(), GS.petak.duplicate()]
	var pos: Vector2 = pl.position
	var land: PackedFloat32Array = W.height.duplicate()
	ui.to_title()
	await wait(0.6)
	main = current_scene; ui = main.ui
	ok(ui.kind == "title" and GS.has_save(), "kembali ke judul, simpanan ada")
	for k in before: if not before[k] is Dictionary and k != "world_seed": GS.set(k, "api" if k == "root_element" else 0)
	ui.continue_game()
	await until(func() -> bool: return ui.playing, 20.0)
	bind()
	for k in before.counts.keys(): if before.counts[k] == 0: before.counts.erase(k)      # nol tidak disimpan
	for k in before: ok(GS.get(k) == before[k], "%s pulih" % k)
	ok([GS.dao.simpan(), GS.petak] == pohon, "Dao Tree dan petak jurus pulih (%d simpul)" % GS.dao.semua_punya().size())
	var beda := 0      # tembok dan tenda Morning Dew berganti menurut cerita, jadi tapaknya boleh berbeda
	for i in land.size(): if land[i] != W.height[i]: beda += 1
	ok(beda < land.size() / 50, "pulau yang sama (%d dari %d petak berbeda)" % [beda, land.size()])
	ok(pl.position.distance_to(pos) < 4.0, "tempat yang sama (geser %.0f dari %s)" % [pl.position.distance_to(pos), pos])
	ok(mgr._boss.naga > 0.0, "bos yang sudah kalah belum muncul lagi")

	print("Tamat")
	for t in [18, 21, 24]: await tribulation(t)
	GS.quest = D.awal_babak_dua() - 1
	bus.quest_changed.emit()
	await talk("kitab")
	ok(GS.quest == D.awal_babak_dua() and GS.stage == 24, "cerita tamat: " + GS.stage_name())
	await until(func() -> bool: return ui.kind == "", 3.0)
	await wait(60.0)      # hidup terus setelah tamat, siang-malam dan cuaca berjalan
	for m in log_.found: print("  LOG  ", m)
	ok(log_.found.is_empty(), "tanpa error atau peringatan (%d)" % log_.found.size())
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(GS.save_path + x)
	DirAccess.remove_absolute("user://settings_uji_%d.cfg" % OS.get_process_id())      # bukan ui.cfg_path: ui sudah diganti, itu settings.cfg milik pemain
	print("SELESAI gagal=", fails)
	main.queue_free()
	await process_frame
	OS.remove_logger(log_)
	quit(mini(fails, 1))
