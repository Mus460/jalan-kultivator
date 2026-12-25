extends SceneTree
## Memainkan semua misi berurutan, menyeberang keenam peta, sampai layar tamat. Syarat misi dipenuhi langsung (musuh dipanggil lalu dirobohkan), sisanya lewat permainan sungguhan:
## misi rintis lewat API Sekte (bot_jujur.gd rintis), serbuan pulau di medannya, dialog dengan E, Perahu Awan, adegan, pilihan, simpan-muat di tiap pindah peta.
## ./run.sh headless --fixed-fps 60 -s res://tests/tamat.gd [-- --pilih=0|1|2|-1 (jawaban ke-n, -1 = terakhir)] [--dari=<id misi>] [--sampai=<id misi>] [--bab=1..8] [--kejar=laras|bayu|kirana] [--kisah = semua kisah sampingan saja]
class Watch extends Logger:
	var found: Array[String] = []
	func _log_error(fn: String, file: String, line: int, code: String, why: String, _n: bool, kind: int, bt: Array[ScriptBacktrace]) -> void:
		var s := "%s:%d %s %s %s" % [file, line, fn, code, why]
		for b in bt: s += " <- " + b.format().replace("\n", " ").left(260)
		if (kind != ERROR_TYPE_WARNING or not why.contains("leaked")) and not s in found: found.append(s)

var D: GDScript      # bukan preload: data.gd menarik skrip yang memakai autoload, yang belum ada saat skrip utama disusun
const Bot := preload("res://tests/bot_jujur.gd")
var log_ := Watch.new()
var W: Node
var GS: Node
var S: Node
var main: Node
var ui: Node
var fails := 0
var pilih := 0
var kejar := ""

func _initialize() -> void:
	OS.add_logger(log_)
	_run()

func arg(k: String, def := "") -> String:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--%s=" % k): return a.substr(k.length() + 3)
	return def

func ok(c: bool, what: String) -> bool:
	if not c:
		fails += 1
		print("  GAGAL ", what)
	return c

func until(f: Callable, sec: float) -> bool:
	for k in ceili(sec * 60.0):
		if f.call(): return true
		await process_frame
	return f.call()

func pl() -> Node2D: return get_first_node_in_group("player")
func mgr() -> Node2D: return main.root.get_node("Entities/Enemies")

func place(p: Vector2) -> void:
	for k in 300:
		var q := p + Vector2.from_angle(k * 2.4) * k * 0.4
		if not W.blocked(q) and W.depth_at(q) < 0.1:
			pl().position = q
			break
	pl().vel = Vector2.ZERO

## Baca dialog yang terbuka sampai tertutup, menjawab pilihan menurut --pilih.
func baca() -> void:
	for n in 4000:
		if ui.kind == "ascend": ui.close()
		if ui.kind != "talk": break
		var p: Node = ui.panel
		if p._memilih:
			var b: Array = p._choices.get_children().filter(func(x: Button) -> bool: return not x.disabled)
			if not ok(not b.is_empty(), "pilihan tanpa jawaban yang bisa dipilih"): break
			var i := clampi(pilih, 0, b.size() - 1) if pilih >= 0 else b.size() - 1
			for j in b.size(): if kejar != "" and b[j].text == kejar.capitalize(): i = j
			b[i].pressed.emit()
		elif p._selesai: ui.close()
		else: p.advance()
		await process_frame
	await until(func() -> bool: return not paused or ui.kind != "", 1.0)

func bicara(id: String) -> void:
	var at := Vector2.ZERO
	for n in W.npcs: if n.id == id: at = n.pos
	if not ok(at != Vector2.ZERO, "warga %s tidak ada di %s (misi %s)" % [id, W.peta, GS._q().get("id", "tamat")]): return
	place(at + Vector2(0, 16))
	await process_frame
	root.get_node("Bus").talk.emit(id)
	await process_frame
	ok(ui.kind == "talk", "dialog %s tidak terbuka" % id)
	await baca()

func pergi(id: String) -> void:
	if W.peta == id: return
	ok(GS.peta_terbuka(id), "peta %s masih terkunci saat dituntut misi %s" % [id, GS._q().get("id", "tamat")])
	place(W.gerbang)
	await process_frame
	ui.berlayar(id)
	await until(func() -> bool: return W.peta == id and ui.kind != "loading", 20.0)
	ok(W.peta == id, "tiba di " + id)
	mgr().auto = false
	for i in 5: await process_frame

func penuhi(q: Dictionary) -> void:
	if q.get("serbu", false): await serbuan(false)
	match q.type:
		"sekte": await rintis(q)
		"kill":
			if D.ENEMIES[q.what].get("boss", false):
				if GS.counts.get(q.what, 0) > 0: return
				var at: Vector2 = W.bos[q.what]
				place(at.move_toward(W.spawn, 150.0 if D.ENEMIES[q.what].has("syarat") else 320.0))
				mgr().auto = true
				var bos := func() -> Node2D:
					for e in get_nodes_in_group("enemies"): if e.kind == q.what: return e
					return null
				if ok(await until(func() -> bool: return bos.call() != null, 6.0), "bos %s tidak muncul di sarangnya" % q.what):
					GS.hp = GS.max_hp()
					for i in 90: await physics_frame
					GS.hp = GS.max_hp()
					for k in 400:      # bos boleh kebal sesaat atau punya fase
						var e: Node2D = bos.call()
						if e == null or GS.counts.get(q.what, 0) > 0: break
						GS.hp = GS.max_hp()
						e.hurt(e.max_hp * 0.2, "api", Vector2.ZERO)
						for i in 6: await physics_frame
				mgr().auto = false
				ok(GS.counts.get(q.what, 0) > 0, "bos %s tidak tumbang" % q.what)
			else:
				place(W.spawn + Vector2(200, 60))
				for k in q.goal:
					var e: Node2D = mgr().spawn(q.what, pl().position + Vector2(50, 0), 1)
					await physics_frame
					e.hurt(1e9, "phys", Vector2.ZERO)
		"collect": GS.add_item(q.what, q.goal)
		"sword": GS.sword = maxi(GS.sword, q.goal)
		"learn": for s in D.SKILLS: if GS.skills.size() < q.goal: GS.skills[s] = 1
		"stage":
			var pil: String = GS.MAJOR.get(q.goal, [""])[0]
			if pil != "" and GS.stage < q.goal:      # resep harus sudah terbuka saat dibutuhkan
				ok(GS.recipe_open(pil), "resep %s belum terbuka pada misi %s" % [pil, q.id])
				for b in D.RECIPES[pil].need: GS.add_item(b, D.RECIPES[pil].need[b])
				ok(GS.craft(pil), "meracik " + pil)
			GS.stage = maxi(GS.stage, q.goal)
			GS.hp = GS.max_hp()
			root.get_node("Bus").quest_changed.emit()
		"tempat": place(W.tempat[q.what])

func medan() -> Node: return main.root.get_node_or_null("Entities/Medan")

## Misi rintis lewat API yang sama dengan layarnya; hanya barangnya yang diberi dan harinya yang dilompati.
func rintis(q: Dictionary) -> void:
	var i: int = GS.quest
	var kejadian := []
	for n in 40:
		if GS.quest != i or GS.quest_ready(): break
		var di: Array = Bot.rintis_di(q, S)
		if di[0] != "": await pergi(di[0])
		if di[1] != "":
			if not ok(W.tempat.has(di[1]), "tempat %s tidak ada di %s (misi %s)" % [di[1], di[0], q.id]): return
			place(W.tempat[di[1]])
		var h: Array = Bot.rintis(q, GS, S)
		kejadian.append(h)
		match h[0]:
			"barang": GS.add_item(h[1], h[2])
			"hari", "tolak", "tunggu": W.day += 1
			"serbuan": await serbuan(true)
		for k in 40: await process_frame
	ok(GS.quest != i or GS.quest_ready(), "misi %s tidak terpenuhi: %d/%d, langkah %s" % [q.id, GS.quest_progress(), q.goal, kejadian.slice(-4)])

## Barisan pulau: datangi, lalu robohkan penyerangnya.
func serbuan(wajib: bool) -> void:
	var m := medan()
	if not await until(func() -> bool: return m != null and m.fase != "", 4.0):
		ok(not wajib, "serbuan pulau tidak pernah dimulai (misi %s)" % GS._q().get("id", ""))
		return
	place(m.tengah)
	for k in 1200:
		if not m.fase in ["siap", "tempur"]: break
		GS.hp = GS.max_hp()
		if m.fase == "tempur": for u: Node2D in m.pasukan[1].duplicate(): if is_instance_valid(u) and u.is_in_group("enemies"): u.hurt(u.max_hp * 0.3, "phys", Vector2.ZERO)
		for f in 6: await physics_frame
	ok(not m.fase in ["siap", "tempur"], "serbuan pulau tidak pernah berakhir (%s)" % m.fase)

## Tiap kisah sampingan: cari titik cerita saat ia terbuka dan pemberinya ada, terima lewat dialog, kerjakan, laporkan.
func kisah() -> void:
	for id: String in D.SIDE:
		var k: Dictionary = D.SIDE[id]
		if not D.PETA_SKRIP.has(k.peta): continue      # kisah benua diuji uji_kisah.gd
		GS.new_game("api", 7)
		for b in ["kenal_laras", "kenal_bayu", "kenal_kirana", "punya_cermin", "laras_pulang", "teman_laras", "teman_bayu", "teman_kirana"]: GS.bendera[b] = true
		for b in k.buka.replace("|", "&").split("&"):      # bendera yang dituntut syaratnya
			b = b.strip_edges()
			if b != "" and not b.begins_with("!") and not ":" in b: GS.bendera[b] = true
			if b.begins_with("hati:"): GS.hati[b.get_slice(":", 1)] = int(b.get_slice(":", 2))
			if b.begins_with("pasangan"): GS.pasangan = "laras"
			if b.begins_with("sampingan:"): GS.sampingan[b.get_slice(":", 1)] = -1
		for l: String in D.SIDE: if l != id: GS.sampingan[l] = -1
		var asal := ""
		for q in D.awal_babak_dua() + 1:
			GS.quest = q
			if q > D.misi("serbuan"): GS.bendera["ranu_gugur"] = true
			if q == D.awal_babak_dua(): GS.bendera["tamat"] = true
			if GS.sampingan_status(id) != "tawar": continue
			for p: String in D.PETA:
				W.peta = p
				var ada: Dictionary = D.NPCS[k.dari].get("ada", {})
				if (D.PETA_SKRIP.has(p) and D.PETA_SKRIP[p].NPCS.has(k.dari) if ada.is_empty() else GS.npc_ada(k.dari)) and GS._q().get("npc", "") != k.dari: asal = p
			if asal != "": break
		W.peta = "x"
		if not ok(asal != "", "kisah %s tidak pernah bisa ditawarkan" % id): continue
		main.pergi(asal)
		mgr().auto = false
		for i in 5: await process_frame
		pilih = 0
		await bicara(k.dari)
		if not ok(GS.sampingan.has(id), "kisah %s tidak diterima (misi %d di %s)" % [id, GS.quest, asal]): continue
		if W.peta != k.peta: main.pergi(k.peta); mgr().auto = false
		if k.type != "talk": await penuhi(k)
		await until(func() -> bool: return GS.sampingan_status(id) == "siap", 3.0)
		ok(GS.sampingan_status(id) == "siap", "kisah %s tidak terpenuhi" % id)
		if W.peta != k.lapor: main.pergi(k.lapor); mgr().auto = false
		pilih = int(arg("pilih", "0"))
		await bicara(k.npc)
		ok(GS.sampingan.get(id) == -1 and not paused, "kisah %s tidak selesai" % id)
		print("kisah %-14s %s -> %s, dibuka misi %d" % [id, k.dari, k.npc, GS.quest])

func _run() -> void:
	await process_frame
	D = load("res://logic/data.gd")
	W = root.get_node("World"); GS = root.get_node("GS"); S = root.get_node("Sekte")
	pilih = int(arg("pilih", "0"))
	kejar = arg("kejar")
	GS.save_path = "user://save_uji_tamat_%d.json" % OS.get_process_id()
	main = load("res://core/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	ui = main.ui
	ui.cfg_path = "user://settings_uji_%d.cfg" % OS.get_process_id()
	await process_frame
	seed(int(arg("seed", "7")))
	main.start("api", false)
	await process_frame
	mgr().auto = false
	var isi: Array = D.QUESTS.filter(func(q: Dictionary) -> bool: return str(q.bab) == arg("bab")).map(func(q: Dictionary) -> String: return q.id)
	var dari: String = arg("dari", isi[0] if not isi.is_empty() else "")
	var sampai: String = arg("sampai", isi[-1] if not isi.is_empty() else "")
	if dari != "":
		GS.quest = D.misi(dari)
		var q0: Dictionary = D.QUESTS[GS.quest]
		for q in D.QUESTS.slice(0, GS.quest): if q.type == "stage": GS.stage = maxi(GS.stage, q.goal)
		for b in ["kenal_laras", "kenal_bayu", "kenal_kirana", "punya_cermin", "laras_pulang", "teman_laras", "teman_bayu"]: GS.bendera[b] = true
		Bot.isi_rintis(GS)
		main.pergi("embun" if q0.type == "go" else q0.peta)
		mgr().auto = false
	if "--kisah" in OS.get_cmdline_user_args(): await kisah()
	var habis: int = D.misi(sampai) if sampai != "" else D.awal_babak_dua() - 1
	while GS.quest <= habis and not "--kisah" in OS.get_cmdline_user_args():
		var i: int = GS.quest
		var q: Dictionary = D.QUESTS[i]
		if kejar != "" and q.id == "janji": GS.hati[kejar] = maxi(GS.hati[kejar], 6)
		var hati0 := str(GS.hati)
		Bot.tata_diri(GS)
		ok(GS.dao.poin() >= 0 and (GS.dao.terpakai() > 0 or GS.dao.jatah() == 0), "%s: Dao Point terpakai %d dari %d" % [q.id, GS.dao.terpakai(), GS.dao.jatah()])
		if q.type == "kill": Bot.pilih_senjata(GS, q.what)
		GS.hp = GS.max_hp()
		if q.type == "go": await pergi(q.what)
		else:
			await pergi(q.peta)
			if q.type != "talk": await penuhi(q)
			if q.lapor != W.peta: await pergi(q.lapor)
		if q.npc == "":
			await until(func() -> bool: return GS.quest > i, 6.0)
			await process_frame
			await baca()
		else: await bicara(q.npc)
		if ui.kind == "ending": break
		if not ok(GS.quest == i + 1, "misi %s tidak selesai (jenis %s, %d/%d, di %s)" % [q.id, q.type, GS.quest_progress(), q.goal, W.peta]): break
		ok(GS.tunda == "" and not paused, "%s: permainan tertahan sesudah adegan (%s, jeda %s, panel %s)" % [q.id, GS.tunda, paused, ui.kind])
		print("%3ds %2d %-10s %-8s lv %.0f-%.0f  tingkat %d  dao %d/%d %s  hati %s" % [Time.get_ticks_msec() / 1000, i, q.id, W.peta, W.lv_dasar, W.lv_dasar + W.lv_rentang, GS.stage, GS.dao.terpakai(), GS.dao.jatah(), GS.jenis_senjata(), str(GS.hati) if str(GS.hati) != hati0 else ""])
	var pohon := [GS.dao.simpan(), GS.petak.duplicate(), GS.alat.duplicate()]
	GS.save_game()
	ok(GS.load_game() and [GS.dao.simpan(), GS.petak, GS.alat] == pohon, "Dao Tree, petak, dan senjata berubah sesudah dimuat: %s" % [pohon])
	if habis == D.awal_babak_dua() - 1 and not "--kisah" in OS.get_cmdline_user_args():
		ok(ui.kind == "ending", "layar tamat tidak muncul (%s)" % ui.kind)
		ui.close()
		await until(func() -> bool: return not paused, 2.0)
		print("pasangan=%s hati=%s bendera=%s" % [GS.pasangan, GS.hati, GS.bendera.keys()])
		for n in W.npcs.duplicate(): await bicara(n.id)
	log_.found = log_.found.filter(func(m: String) -> bool: return not "belum ada" in m or arg("ketat") != "")
	for m in log_.found: print("  LOG  ", m)
	DirAccess.remove_absolute(GS.save_path.get_basename() + "_v3.3.json")      # salinan yang dibuat isi_rintis
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(GS.save_path + x)
	DirAccess.remove_absolute("user://settings_uji_%d.cfg" % OS.get_process_id())
	print("SELESAI gagal=%d log=%d" % [fails, log_.found.size()])
	OS.remove_logger(log_)
	quit(mini(fails + log_.found.size(), 1))
