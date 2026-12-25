extends SceneTree
## Uji tata letak: tiap layar di 1280x720, 1920x1080, dan 1024x768 diperiksa untuk teks terpotong, isi keluar bingkai, tumpang tindih HUD,
## dan tombol yang tak terjangkau panah. ./run.sh win --audio-driver Dummy -s res://ui/uji_tata.gd -- --dir=C:/folder [--ukuran=1280x720]  (butuh WAKTU=300 untuk tiga ukuran)
var dir := ""
var sizes := [Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(1024, 768)]
var ui: Node
var gs: Node
var world: Node
var bus: Node
var fails := 0
var checks := 0
var tag := ""

func _initialize() -> void:
	if "--sentuh" in OS.get_cmdline_user_args(): sizes = [Vector2i(2400, 1080), Vector2i(1920, 1200), Vector2i(1024, 768)]      # HP, tablet, dan layar lipat
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dir="): dir = a.substr(6)
		if a.begins_with("--ukuran="): sizes = [Vector2i(int(a.get_slice("=", 1).get_slice("x", 0)), int(a.get_slice("x", 1)))]
	_run()

## Sifat musuh yang dibaca jurus Dao dari musuh mana pun, juga dari tiruan di uji ini.
const SIFAT := "var dead := false\nvar state := 0\nvar atk := \"\"\nvar face := Vector2.RIGHT\nvar burn_t := 0.0\nvar freeze_t := 0.0\nvar stun_t := 0.0\nvar wet_t := 0.0\nvar fear_t := 0.0\n"

func bad(what: String) -> void:
	fails += 1
	print("GAGAL %s: %s" % [tag, what])

func wait(s := 0.12) -> void: await create_timer(s, true).timeout

func texts(n: Node) -> String:
	if n is Label or n is Button: return n.text.left(40)
	for c in n.get_children():
		var t := texts(c)
		if t != "": return t
	return ""

## Label terpotong, isi keluar dari induk, apa pun keluar layar.
func walk(c: Control, view: Rect2) -> void:
	if not c.is_visible_in_tree(): return
	checks += 1
	var r := c.get_global_rect()
	var name_ := "%s '%s'" % [c.get_class(), texts(c)]
	var p := c.get_parent() as Control
	if c is Label and c.text != "":
		if c.autowrap_mode == TextServer.AUTOWRAP_OFF:
			var w: float = c.get_theme_font("font").get_multiline_string_size(c.text, HORIZONTAL_ALIGNMENT_LEFT, -1, c.get_theme_font_size("font_size")).x
			if w > c.size.x + 1.0: bad("%s teks %d px di kotak %d" % [name_, w, c.size.x])
		elif c.max_lines_visible < 0 and c.get_line_count() * c.get_line_height() > c.size.y + 2.0: bad("%s %d baris melebihi kotaknya" % [name_, c.get_line_count()])
	if p and not ui.hud.is_ancestor_of(c) and not p is ScrollContainer and p.size.x > 0.0 and p.size.y > 0.0 and not p.get_parent() is ScrollContainer and not p.get_global_rect().grow(4.0).encloses(r):
		bad("%s keluar dari induknya %s > %s" % [name_, r, p.get_global_rect()])
	if not view.grow(1.0).encloses(r) and not _in_scroll(c): bad("%s keluar layar %s" % [name_, r])
	for k in c.get_children(): if k is Control: walk(k, view)

func _in_scroll(c: Node) -> bool:
	while c:
		if c is ScrollContainer: return true
		c = c.get_parent()
	return false

func overlap(names: Array) -> void:
	for i in names.size():
		for j in range(i + 1, names.size()):
			var a: Control = names[i][1]
			var b: Control = names[j][1]
			if a and b and a.is_visible_in_tree() and b.is_visible_in_tree() and a.get_global_rect().grow(-1).intersects(b.get_global_rect().grow(-1)):
				bad("%s %s menimpa %s %s" % [names[i][0], a.get_global_rect(), names[j][0], b.get_global_rect()])

## Tombol bulat layar sentuh: tidak saling menimpa dan tidak menimpa HUD.
func jempol(h: Control) -> void:
	var s: Control = h.slots[0].get_parent()
	var ada: Array = s.tombol.filter(func(t: Dictionary) -> bool: return s._ada(t))
	for i in ada.size():
		var c: Vector2 = s._pusat(ada[i])
		for j in i: if c.distance_to(s._pusat(ada[j])) < (ada[i].r + ada[j].r) * s.k: bad("tombol %s menimpa %s" % [ada[i].aksi, ada[j].aksi])
		for q: Control in h.bottom[1].get_children() + h.kiri.get_children() + [h.quest_box, h.kisah_box, h.hint.box]:
			var r := q.get_global_rect()
			if q.is_visible_in_tree() and c.distance_to(c.clamp(r.position, r.end)) < ada[i].r * s.k: bad("tombol %s menimpa %s '%s'" % [ada[i].aksi, q.get_class(), texts(q)])

## Bab 5: Dao Tree terisi, jurus baru di petak, dua senjata, ditemani, dan poin sengaja ditabung.
func jurus(pl: Node2D) -> void:
	var liar: Node = current_scene.root.get_node("Entities/Enemies")      # yang kebetulan mendekat menyembunyikan penanda
	liar.auto = false
	for e in get_nodes_in_group("enemies"): e.free()
	gs.quest = gs.D.misi("gurun"); gs.stage = 26; gs.hp = gs.max_hp(); gs.qi = 0.0
	gs.alat.senjata = "gol2"; gs.alat.siaga = "pal2"
	gs.dao.terapkan("phoenix")
	var baru: Array = gs.dao.jurus_terbuka()
	ok(baru.size() >= 2, "susunan membuka jurus %s" % [baru])
	var lama: Array = gs.petak.duplicate()
	gs.petak[1] = baru[0]; gs.petak[2] = baru[1]; gs.petak[4] = ""
	gs.skills = {"api": 5, "es": 2, "petir": 1, "angin": 3}
	gs.ajak("laras")
	gs.bendera.erase("kenalan_siaga")
	pl._stop_meditation(); pl._calm = 9.0
	await hint("siaga")
	await check("08b_hud_jurus", 0.4, false)
	ok(ui.hud.dao_btn.visible == (gs.dao.poin() > 0), "penanda Dao Point menurut sisanya (%d)" % gs.dao.poin())
	await key(KEY_K)
	ok(gs.alat.senjata == "pal2" and gs.alat.siaga == "gol2", "K menukar senjata")
	if not bus.sentuh:
		await mouse(ui.hud.siaga_btn.get_global_rect().get_center())
		ok(gs.alat.senjata == "gol2" and not pl._hold_attack, "klik tombol siaga menukar tanpa menebas")
	pl._calm = 9.0
	await wait(0.4)
	ok(ui.hud.hint.cur != "siaga", "petunjuk siaga selesai sesudah dipakai")
	if bus.sentuh:      # semua jurus terbuka, kalender tampil: kotak misi terpanjang pun tidak masuk ke tombol
		gs.petak[4] = "tanah"; gs.skills["tanah"] = 1; gs.bendera["benua"] = true
		var q_: int = gs.quest
		for q in gs.D.QUESTS.size():
			gs.quest = q
			await wait(0.3)
			tag = "misi %d dengan lima jurus" % q
			if ui.kind == "": jempol(ui.hud)
			if q == 60: await check("08f_hud_benua", 0.1, false)
		gs.bendera.erase("benua"); gs.quest = q_; pl._calm = 9.0
	gs.stage += 3; pl._calm = 9.0
	await wait(0.3)
	ok("belum dipakai" in ui.hud.dao_btn.text, "Dao Point baru diumumkan")
	ui.open("pohon"); await wait(0.2); ui.close(); pl._calm = 9.0; await wait(0.4)
	ok(ui.hud.dao_btn.visible and not "\n" in ui.hud.dao_btn.text, "poin yang ditabung cukup satu baris")
	ui.open("bag"); await check("08c_tas_senjata", 0.2, false)
	ui.open("bantuan", null, "menu")
	for b: Control in ui.panel.first.get_parent().get_children(): b.grab_focus(); await check("08d_bantuan_" + b.text.replace(" ", "_"), 0.12, false)
	ui.open("menu"); await check("08e_jeda")
	ui.close(); await wait(0.3)
	liar.auto = true
	gs.ajak(""); gs.dao.baru(); gs.petak.assign(lama); gs.alat.senjata = ""; gs.alat.siaga = ""

## Semua tombol panel harus terjangkau panah dari fokus awal.
func reach() -> void:
	var f := root.gui_get_focus_owner()
	if f == null: return bad("tidak ada fokus awal")
	var seen := {}
	var todo: Array = [_id(f)]
	while todo:
		var at: int = todo.pop_back()
		if seen.has(at): continue
		var c: Control = ui.panel.action if at == -1 else instance_from_id(at)
		if c == null: continue
		seen[at] = true
		c.grab_focus()
		if not c.has_focus(): continue
		await process_frame
		for s in 4:
			var n := c.find_valid_focus_neighbor(s)
			if n and ui.panel.is_ancestor_of(n): todo.append(_id(n))
	for c in _focusables():
		if not seen.has(_id(c)): bad("tak terjangkau panah: '%s'" % texts(c))

func _focusables() -> Array: return ui.panel.find_children("*", "Control", true, false).filter(func(c: Control) -> bool: return c.focus_mode == Control.FOCUS_ALL and c.is_visible_in_tree() and not (c is Button and c.disabled))
## Tombol aksi dibuat ulang tiap baris dipilih, jadi dikenali lewat perannya.
func _id(c: Control) -> int: return -1 if c == ui.panel.get("action") else c.get_instance_id()

func check(n: String, s := 0.12, nav := true) -> void:
	for z in sizes:
		if root.size != z: root.size = z
		tag = "%s@%dx%d" % [n, z.x, z.y]
		await wait(s if z == sizes[0] else 0.12)
		var view := root.get_visible_rect()
		for c in ui.root.get_children(): walk(c, view)
		var h: Control = ui.hud
		if h.visible:
			var l := [["darah", h.hp], ["qi", h.qi], ["xp", h.xp], ["terobos", h.brk], ["catatan", h.brk_note], ["keadaan", h.state_lbl], ["peta", h.minimap],
				["jam", h.clock.get_parent()], ["misi", h.quest_box], ["jurus", null if bus.sentuh else h.slots[0].get_parent()], ["menu", h.bottom[1]], ["bos", h.boss_box], ["judul", h._banner if is_instance_valid(h._banner) else null], ["petunjuk", h.hint.box], ["nama ranah", h.stage], ["batu", h.stones], ["kisah", h.kisah_box], ["teman", h.teman_box if gs.teman + gs.pasangan != "" else null]]
			for t in h.toasts.get_children(): l.append(["pesan", t])
			if bus.sentuh: for t in h.slots + h.agung + [h.heal_slot, h.qi_slot]: l.append(["ikon " + t.id, t])
			for c in h.kiri.get_children().filter(func(x: Control) -> bool: return x != h.teman_box) + ([] if bus.sentuh else [h.siaga_btn]): l.append(["pesan kiri " + texts(c), c])
			if ui.kind == "talk": l.append(["dialog", ui.panel.frame])
			elif bus.sentuh and ui.kind == "": jempol(h)
			overlap(l)
		if dir != "":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/%s_%d.png" % [dir, n, z.x])
	if nav and ui.panel: await reach()

func ok(c: bool, what: String) -> void:
	if c: print("ok   ", what)
	else: bad(what)

func key(code: Key, down := true, up := true) -> void:
	for d in [true, false]:
		if d and not down or not d and not up: continue
		var e := InputEventKey.new()
		e.keycode = code; e.physical_keycode = code; e.pressed = d
		Input.parse_input_event(e)
		await process_frame; await process_frame

func hint(want: String) -> void:
	await wait(0.4)
	ok(ui.hud.hint.cur == want, "petunjuk '%s' (tampil '%s')" % [want, ui.hud.hint.cur])

## Dua menit pertama: tiap petunjuk muncul saat perlu dan hilang sesudah dilakukan.
func newbie(pl: Node2D) -> void:
	tag = "pemula"
	await hint("jalan")
	var liar: Node = current_scene.root.get_node("Entities/Enemies")      # musuh yang kebetulan lewat mengubah petunjuk
	liar.auto = false
	for e in get_nodes_in_group("enemies"): e.hurt(1e9, "phys", Vector2.ZERO)
	await key(KEY_S, true, false)
	for i in 40: if ui.hud.hint._walked < 70.0: await wait(0.1)
	await key(KEY_S, false, true)
	await hint("")
	await check("05b_tanda", 0.2, false)
	pl.position = world.npcs.filter(func(n): return n.id == "tetua")[0].pos + Vector2(10, 14)
	await wait(0.3)
	ok(ui.hud.prompt.visible, "petunjuk E di dekat Elder")
	await key(KEY_E)
	for i in 60:
		if ui.kind != "talk": break
		await key(KEY_E)
	await wait(0.3)
	ok(gs.quest == 1 and ui.kind == "", "misi pertama selesai lewat E saja")
	await hint("duduk")
	await check("05c_duduk", 0.2, false)
	await key(KEY_Q)
	await hint("diam")
	await check("05d_diam", 0.2, false)
	gs.gain_xp(gs.xp_need())
	await hint("terobos")
	await key(KEY_B)
	await hint("berdiri")
	await key(KEY_Q)
	await hint("")
	await check("05g_tujuan", 0.2, false)
	ok(gs.stage == 1, "B menerobos")
	gs.quest = 2
	pl._calm = 9.0
	await hint("pohon")
	await check("05h_pohon", 0.2, false)
	await key(KEY_Y); await wait(0.2)
	ok(ui.kind == "pohon", "Y membuka Dao Tree")
	await key(KEY_Y); await wait(0.3)
	await hint("petik")
	await check("05e_petik", 0.2, false)
	var home := pl.position
	pl.position = ui.hud.minimap.target + Vector2(0, 6)
	await key(KEY_E); await wait(1.2)
	ok(gs.item_count("herb") >= 1, "tanda emas menunjuk rumput yang bisa dipetik")
	await hint("")
	gs.inv.erase("herb")
	pl.position = home
	var w := Node2D.new()
	var s := GDScript.new()
	s.source_code = "extends Node2D\n" + SIFAT + "var kind := 'wolf'\nvar level := 1\nvar hp := 40.0\nvar max_hp := 40.0\nvar is_boss := false\nvar radius := 8.0\nfunc hit_dist(p: Vector2) -> float: return p.distance_to(position) - 8.0\nfunc hurt(_a, _b, _c): pass\nfunc apply_status(_a, _b): pass\n"
	s.reload(); w.set_script(s); w.add_to_group("enemies"); w.position = pl.position + Vector2(70, 0)
	current_scene.root.add_child(w)
	await hint("serang")
	await check("05f_serang", 0.2, false)
	await key(KEY_J); await hint("jurus")
	await key(KEY_1); await hint("hindar")
	await key(KEY_SPACE); await hint("petik")
	gs.hp = 30.0
	await hint("sembuh")
	await key(KEY_H); await hint("petik")
	w.free()
	liar.auto = true
	gs.hp = gs.max_hp(); gs.stage = 0; gs.xp = 0.0; gs.inv = {"p_heal": 2}; gs.quest = 0

func mouse(p: Vector2, down := true, up := true) -> void:
	var m := InputEventMouseMotion.new()
	var w := root.get_final_transform() * p
	m.position = w; m.global_position = w
	Input.parse_input_event(m)
	await process_frame; await process_frame
	for d in [true, false]:
		if d and not down or not d and not up: continue
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT; e.pressed = d; e.position = w; e.global_position = w
		Input.parse_input_event(e)
		await process_frame; await process_frame

## Klik pada panel tidak pernah menjadi serangan, juga klik yang menutupnya.
func clicks(pl: Node2D) -> void:
	tag = "klik"
	ui.close(); await wait(0.3)
	pl._stop_meditation(); pl.cooldowns.clear(); gs.hp = gs.max_hp()
	for k in ["bag", "map", "craft", "shop", "learn", "menu", "settings", "ascend", "ending"]:
		ui.open(k, "" if k == "ending" else 1); await wait(0.15)
		pl._atk_t = 0.0; pl._atk_i = -1
		var v := root.get_visible_rect().size
		for p in [Vector2(30, 30), Vector2(v.x * 0.5, v.y - 30), v * 0.5 + Vector2(-60, -310)]:   # tepi layar, bawah, badan panel
			await mouse(p)
			if ui.kind == "": break
		if ui.kind in ["bag", "map", "craft", "shop", "learn"]: await mouse(ui.panel.head.get_child(-1).get_global_rect().get_center())
		else: ui.close()
		await wait(0.3)
		ok(pl._atk_i == -1 and not pl._hold_attack, "klik di %s tidak tembus ke dunia" % k)
		while ui.kind != "": ui.close(); await wait(0.1)
	ui.open("map"); await wait(0.2)
	await key(KEY_D)
	var a: Vector2 = ui.panel.find_children("*", "Control", true, false).filter(func(c): return c.has_method("marks"))[0].pick
	await key(KEY_D)
	var b: Vector2 = ui.panel.find_children("*", "Control", true, false).filter(func(c): return c.has_method("marks"))[0].pick
	ok(a != Vector2.INF and a != b, "panah menelusuri tanda peta")
	await check("17_peta_sorot", 0.2)
	await key(KEY_M); await wait(0.3)
	# tombol serang dilepas saat tumbang
	for how in ["J", "klik"]:
		pl._inv = 0.0
		if how == "J": await key(KEY_J, true, false)
		else: await mouse(Vector2(960, 700), true, false)
		gs.hp = 0.0; pl._die()
		await wait(0.3)
		if how == "J": await key(KEY_J, false, true)
		else: await mouse(Vector2(960, 700), false, true)
		await wait(3.5)
		if pl._hold_attack: fails += 1; print("GAGAL %s dilepas saat tumbang: pemain terus menyerang" % how)

## Semua baris adegan termasuk isi cabangnya.
func _semua(l: Array) -> Array:
	var out := []
	for b in l:
		if b is String: b = {"t": b}
		out.append(b)
		for k in ["isi", "lain"]: out += _semua(b.get(k, []))
		for o in b.get("pilih", []): out += _semua(o.get("isi", []))
	return out

func cerita() -> void:
	gs.bendera.merge({"kenal_laras": true, "kenal_bayu": true, "kenal_kirana": true, "teman_laras": true, "punya_cermin": true})
	gs.hati = {"laras": 7, "bayu": 4, "kirana": 2}
	gs.pasangan = "laras"
	for id in gs.D.SIDE: gs.sampingan[id] = 0
	# pilihan terpanjang dan terbanyak dari naskah, lalu empat yang sengaja kepanjangan
	var berat := []
	var skor := 0
	for s in gs.D.QUESTS + gs.D.SIDE.values():
		for b in _semua(s.done):
			var n := 0
			for o in b.get("pilih", []): n += 60 + o.t.length()
			if n > skor: skor = n; berat = b.pilih
	var p := "Aku memilih yang tidak pernah menjawab lurus, sebab orang yang selalu menjawab lurus belum tentu pernah ditanya hal yang benar-benar penting baginya."
	for x in [["20_pilihan_naskah", berat], ["21_pilihan_panjang", [{"t": p}, {"t": p}, {"t": p, "jika": "hati:laras:10"}, {"t": p}]]]:
		ui.open("talk", {"id": "laras", "lines": [p, {"pilih": x[1]}]})
		for i in 3: if not ui.panel._memilih: ui.panel.advance()
		await check(x[0])
		if ui.panel._choices.get_global_rect().position.y < 0.0: bad("pilihan keluar layar atas")
		if ui.panel._choices.get_global_rect().end.y > ui.panel.frame.get_global_rect().position.y: bad("pilihan menimpa kotak dialog")
	gs.quest = gs.D.QUESTS.size() - 2      # semua orang sudah dikenal di jurnal
	ui.open("jurnal"); await check("22_jurnal")
	for r in ui.panel.rows.size():
		ui.panel._select(r)
		await wait(0.05)
		tag = "jurnal baris %d" % r
		for c in ui.root.get_children(): walk(c, root.get_visible_rect())
	ui.open("hadiah", "laras"); await check("23_hadiah")
	ui.open("layar"); await check("24_layar")
	for i in gs.D.BAB.size(): ui.open("bab", i + 1); await check("25_bab%d" % (i + 1), 1.2, false)
	ui.close(); await wait(0.3)
	gs.ajak("laras")
	get_first_node_in_group("pendamping").ucap = "Aku di kiri, setengah langkah di belakang. Itu bukan formasi. Itu kebiasaan."
	get_first_node_in_group("pendamping")._ucap_t = 60.0
	gs.xp = 0.0
	for t in ui.hud.toasts.get_children(): t.free()
	for q in gs.D.QUESTS.size():
		gs.quest = q
		await wait(0.13)
		tag = "misi %d dengan kisah" % q
		if ui.hud.kisah_box.visible and ui.hud.kisah_box.get_global_rect().end.y > 1000.0: bad("daftar kisah terlalu rendah %s" % ui.hud.kisah_box.get_global_rect())
	await check("26_hud_cerita", 0.6, false)
	gs.sampingan = {}; gs.pasangan = ""
	gs.ajak("")

func _run() -> void:
	create_timer(400.0, true).timeout.connect(func(): print("GAGAL waktu habis"); quit(1))
	await process_frame
	gs = root.get_node("/root/GS"); world = root.get_node("/root/World"); bus = root.get_node("/root/Bus")
	gs.save_path = "user://save_uji_tata_%d.json" % OS.get_process_id()
	var main: Node = load("res://core/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	await wait(0.4)
	ui = main.ui
	ui.cfg_path = "user://settings_uji_tata_%d.cfg" % OS.get_process_id()
	await check("01_judul", 0.5)
	ui.open("settings", null, "title"); await check("02_pengaturan")
	ui.open("tombol", null, "settings"); await check("02b_tombol")
	ui.open("bantuan", null, "title"); await check("02c_bantuan", 0.12, false)
	ui.open("roots"); await check("03_akar")
	ui.open("loading", "Menggambar pulau baru"); await check("04_muat", 0.12, false)
	main.start("api", false)
	await check("05_hud_awal", 1.0, false)
	var pl: Node2D = get_first_node_in_group("player")
	pl.set("_inv", 9999.0)
	await newbie(pl)
	ui.open("bag"); await check("06_tas_kosong")
	gs.inv = {}
	for id in gs.D.ITEMS: if id != "stone": gs.inv[id] = 128
	gs.stones = 1234567
	for q in gs.D.QUESTS.size():      # keterangan misi terpanjang tidak boleh keluar layar
		gs.quest = q
		ui.close(); await wait(0.15)
		tag = "misi %d" % q
		if ui.hud.quest_box.get_global_rect().end.y > 940.0: bad("kotak misi terlalu tinggi %s" % ui.hud.quest_box.get_global_rect())
	gs.quest = 7; gs.stage = 10; gs.xp = gs.xp_need(); gs.hp = 20.0
	ui.open("bag"); ui.close(); await wait(0.3)
	for t in ["Terbang di atas pedang butuh ranah Foundation Establishment", "Selesai: Yang Datang Bersama Pasang", "Terobosan gagal. Pil hancur, tetapi jalannya masih ada"]: bus.toast.emit(t)
	for id in ["p_heal", "scale", "stone"]: bus.item_gained.emit(id, 120)
	var b := Node2D.new()
	var bs := GDScript.new()
	bs.source_code = "extends Node2D\n" + SIFAT + "var kind := 'wolfking'\nvar level := 15\nvar hp := 7200.0\nvar max_hp := 11000.0\nvar is_boss := true\nvar radius := 18.0\n"
	bs.reload(); b.set_script(bs); b.add_to_group("enemies"); b.position = pl.position + Vector2(90, 0)
	main.root.add_child(b)
	ui.hud.banner("Foundation Establishment Middle", "9 sambaran. Hindari lingkaran cahaya, jauhi air.")
	pl.meditate()
	await check("07_hud_penuh", 0.5, false)
	b.free()
	gs.stage = 8; gs.xp = gs.xp_need(); gs.take_item("p_fondasi", 128)
	await check("08_hud_pil_kurang", 0.4, false)
	await jurus(pl)
	gs.quest = 7; gs.stage = 8; gs.xp = gs.xp_need(); gs.skills = {"api": 1}
	gs.add_item("p_fondasi", 1)
	for p in ["bag", "map", "craft", "learn"]: ui.open(p); await check("09_" + p)
	ui.open("shop")
	for i in 3: ui.panel.tab = i; ui.panel.sel = 0; ui.panel._fill_shop(); await check("10_toko%d" % i)
	ui.open("menu"); await check("11_jeda")
	ui.open("settings", null, "menu"); await check("12_pengaturan_main")
	var longest := ""
	for q in gs.D.QUESTS:
		for l in _semua(q.done): if l.get("t", "").length() > longest.length(): longest = l.t
	ui.open("talk", {"id": "pedagang", "lines": [longest]})
	ui.panel.advance(); await check("13_dialog")
	await cerita()
	ui.open("dead", "Belum waktunya kamu mati. Kamu akan terbangun di sekte, tapi kultivasimu berkurang sedikit."); await check("14_mati", 0.8, false)
	for r in [1, 4]: ui.open("ascend", r); await check("15_ranah%d" % r, 1.8)
	ui.open("ending"); await check("16_tamat")
	await clicks(pl)
	gs.save_game()
	ui.open("title"); await check("18_judul_simpanan")
	ui.open("roots"); await wait(0.2)
	await key(KEY_D); await key(KEY_ENTER); await wait(0.3)
	ok(ui.kind == "roots", "satu tekanan tidak menimpa simpanan lama")
	await check("19_akar_timpa", 0.2, false)
	await key(KEY_ENTER); await wait(0.1)
	ok(gs.root_element == "es", "tekanan kedua memulai permainan baru")
	await wait(1.0)
	print("selesai, %d kendali diperiksa, gagal = %d" % [checks, fails])
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(gs.save_path + x)
	DirAccess.remove_absolute(ui.cfg_path)
	quit(1 if fails else 0)
