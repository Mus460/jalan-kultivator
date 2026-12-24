extends SceneTree
## Uji antarmuka. headless: hanya pernyataan. Jendela dengan `-- --dir=C:/x`: juga menyimpan gambar tiap layar.
var cfg := ""
var dir := ""
var main: Node
var ui: Node
var gs: Node
var world: Node
var bus: Node
var fails := 0

func _initialize() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--dir="): dir = a.substr(6)
	_run()

func ok(c: bool, what: String) -> void:
	if not c: fails += 1
	print("ok   " if c else "GAGAL ", what)

func wait(s := 0.25) -> void: await create_timer(s, true).timeout

func shot(n: String, s := 0.35) -> void:
	await wait(s)
	if dir == "": return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [dir, n])

func key(code: Key) -> void:
	for down in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code; e.physical_keycode = code; e.pressed = down
		Input.parse_input_event(e)
		await process_frame
		await process_frame

func mouse(p: Vector2, click := false) -> void:
	var m := InputEventMouseMotion.new()
	var w := root.get_final_transform() * p
	m.position = w; m.global_position = w
	Input.parse_input_event(m)
	await process_frame
	await process_frame
	if not click: return
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT; e.pressed = down; e.position = w; e.global_position = w
		Input.parse_input_event(e)
		await process_frame
		await process_frame

## Pilihan, teman, kisah sampingan, jurnal, hadiah, perahu, dan judul bab.
func cerita(pl: Node2D) -> void:
	gs.bendera.merge({"kenal_laras": true, "teman_laras": true, "teman_kirana": true})
	gs.hati.laras = 5
	var lines := [{"pilih": [{"t": "Terkunci.", "jika": "hati:laras:9"}, {"t": "Kedua.", "set": "uji_a"}, {"t": "Ketiga.", "set": "uji_b", "hati": {"laras": 2}, "isi": ["Lanjutan."]}]}]
	ui.open("talk", {"id": "laras", "lines": lines})
	await wait()
	var c: Control = ui.panel._choices
	ok(c.get_child(0).disabled and root.gui_get_focus_owner() == c.get_child(1), "fokus melompati pilihan terkunci")
	await key(KEY_1)
	ok(ui.panel._memilih, "angka pilihan terkunci tidak bereaksi")
	await key(KEY_S)
	ok(root.gui_get_focus_owner() == c.get_child(2), "S pindah ke pilihan berikutnya")
	root.gui_release_focus()
	await wait(0.1)
	ok(root.gui_get_focus_owner() == c.get_child(2), "fokus yang lepas kembali ke pilihan terakhir")
	await mouse(c.get_child(1).get_global_rect().get_center())
	ok(root.gui_get_focus_owner() == c.get_child(1), "tetikus memindahkan fokus")
	await key(KEY_3)
	ok(gs.bendera.has("uji_b") and not gs.bendera.has("uji_a") and gs.hati.laras == 7, "angka 3 memilih jawaban ketiga")
	await shot("21_hati", 0.3)
	while ui.kind == "talk" and not ui.panel._selesai: await key(KEY_E)
	ui.close()
	await wait()
	ui.open("talk", {"id": "", "lines": [{"pilih": [{"t": "Mustahil.", "jika": "hati:bayu:10"}]}, "Sesudahnya."]})
	ok(not ui.panel._memilih, "pilihan tanpa jalan keluar dilewati")
	for i in 6: if ui.kind == "talk": await key(KEY_E)
	await wait()
	ok(ui.kind == "" and not paused, "adegan tanpa warga menutup sendiri")
	# teman
	gs.ajak("laras")
	await wait(0.6)
	var p: Node2D = get_first_node_in_group("pendamping")
	ok(p.id == "laras" and p.position.distance_to(pl.position) < 60.0, "teman berdiri di dekat pemain")
	ok(world.npcs.any(func(n: Dictionary) -> bool: return n.id == "laras" and n.get("ikut", false) and n.pos == p.position), "teman terdaftar sebagai warga yang ikut")
	p.ucap = "Aku di kiri, setengah langkah di belakang. Itu bukan formasi, itu kebiasaan lama."
	p._ucap_t = 60.0
	ui.hud.prompt.visible = true; ui.hud.prompt_text = "Bicara dengan Elder Ruan"
	for d: Vector2 in [Vector2.ZERO, Vector2(60, -40), Vector2(-90, 10)]:
		ui.hud.prompt.position = ui.hud.world_to_ui(p.position + Vector2(0, -38)) + d
		ui.hud._update_bubble()
		var r: Rect2 = ui.hud._kotak_bubble()
		ok(not Rect2(r.position + ui.hud.bubble.position, r.size + Vector2(0, 14)).intersects(ui.hud._kotak_prompt()), "celetukan teman tidak menutupi petunjuk E %s" % d)
	p._ucap_t = 0.0
	pl.position += Vector2(600, 0)
	await wait(0.4)
	ok(p.position.distance_to(pl.position) < 60.0, "teman yang tertinggal jauh menyusul")
	gs.sampingan = {"utang": 0}
	bus.quest_changed.emit()
	await shot("22_teman_kisah", 0.5)
	ok(ui.hud.kisah_box.visible and ui.hud.teman_box.visible, "kisah sampingan dan teman tampil di HUD")
	await key(KEY_L)
	ok(ui.kind == "jurnal", "L membuka jurnal")
	await shot("23_jurnal")
	await key(KEY_ESCAPE)
	await wait()
	for k in [["hadiah", "laras"], ["layar", null]]:
		ui.open(k[0], k[1])
		await shot("24_" + k[0])
		ok(ui.kind == k[0] and root.gui_get_focus_owner() != null, "panel %s berfokus" % k[0])
		await key(KEY_ESCAPE)
		await wait()
	gs.ajak("")
	await wait()
	ok(not p.visible and not world.npcs.any(func(n: Dictionary) -> bool: return n.get("ikut", false)), "berpisah")
	# judul bab
	ui.pembuka = true
	gs.quest = gs.D.misi("berlayar"); gs.bendera.erase("bab_2")
	ok(ui._sambut() and ui.kind == "bab", "bab baru dibuka dengan judulnya")
	await shot("25_bab", 1.5)
	await key(KEY_E)
	await wait()
	ok(ui.kind == "" and not paused and not ui._sambut(), "judul bab ditutup tombol dan tidak berulang")
	gs.quest = gs.D.misi("duel"); gs.bendera.erase("bab_3")
	ok(not ui._sambut() and gs.bendera.has("bab_3"), "simpanan di tengah bab tidak disela")
	ui.pembuka = false
	gs.quest = gs.D.misi("tempa")
	gs.sampingan = {}

## Tiga slot di layar judul, memakai klik saja: menyalin, menghapus dua langkah, perjalanan baru di slot yang disebut.
func slot() -> void:
	var tombol := func(t: String, no: int) -> Button:
		return ui.panel._slot.get_child(no - 1).find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == t).pop_back()
	var klik := func(t: String, no: int) -> void: await mouse(tombol.call(t, no).get_global_rect().get_center(), true); await wait(0.05)
	await klik.call("Salin", 1)
	await shot("20b_menyalin")
	await klik.call("Salin slot 1 ke sini", 2)
	ok(gs.has_save(2) and gs.has_save(1) and not gs.has_save(3), "menyalin ke slot 2")
	await klik.call("Hapus", 2)
	ok(gs.has_save(2), "satu klik belum menghapus")
	await shot("20c_hapus", 0.5)
	await klik.call("Hapus", 1)
	ok(gs.has_save(1) and tombol.call("Hapus", 2) != null, "pindah tombol membatalkan kepastian")
	await wait(0.5)
	await klik.call("Hapus", 2)
	await wait(0.5)
	await klik.call("Ya, lanjut", 2)
	ok(not gs.has_save(2) and gs.has_save(1), "klik kedua menghapus slot 2 saja")
	await klik.call("Mulai baru", 1)
	ok(ui.kind == "roots" and ui.panel.arg == 1, "mulai baru di slot terisi")
	await shot("20d_akar_timpa")
	await key(KEY_ESCAPE)
	await klik.call("Perjalanan baru", 3)
	await shot("20e_akar_slot3")
	ok(ui.kind == "roots" and ui.panel.arg == 3, "perjalanan baru menyebut slot 3")
	await key(KEY_ESCAPE)
	var f := FileAccess.open(gs.jalur(1), FileAccess.WRITE); f.store_string("rusak"); f.close()
	f = FileAccess.open(gs.jalur(3), FileAccess.WRITE); f.store_string("rusak"); f.close()
	ui.open("title")
	await shot("20f_rusak")
	ok(tombol.call("Lanjutkan", 1) != null and tombol.call("Lanjutkan", 3) == null and tombol.call("Hapus", 3) != null, "cadangan masih bisa dilanjutkan, yang rusak semua hanya bisa dihapus atau dimulai baru")
	gs.hapus_slot(3)
	ui.open("title")
	await wait()

func _run() -> void:
	create_timer(110.0, true).timeout.connect(func(): print("GAGAL waktu habis"); quit(1))
	await process_frame
	gs = root.get_node("/root/GS"); world = root.get_node("/root/World"); bus = root.get_node("/root/Bus")
	gs.save_path = "user://save_uji_ui_%d.json" % OS.get_process_id()
	if dir != "": root.size = Vector2i(1920, 1080)
	main = load("res://core/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	await wait(0.3)
	ui = main.ui
	cfg = "user://settings_uji_%d.cfg" % OS.get_process_id()
	ui.cfg_path = cfg
	ok(ui.kind == "title", "layar judul saat mulai")
	await shot("01_judul", 0.6)
	ui.open("settings", null, "title")
	await shot("02_pengaturan")
	ui.set_cfg("music", 0.5); ui.set_cfg("quality", 0)
	ok(absf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music")) - linear_to_db(0.5)) < 0.01, "volume musik sampai ke bus")
	ok(Engine.max_fps == 30, "mutu hemat membatasi 30 fps")
	ui.set_cfg("quality", 2)
	await key(KEY_ESCAPE)
	ok(ui.kind == "title", "Esc dari pengaturan kembali ke judul")
	ui.open("roots")
	await wait()
	await key(KEY_D)
	await shot("03_akar")
	await key(KEY_ENTER)   # akar kedua = es
	await wait(0.05)
	for i in 100:
		if ui.playing: break
		await wait(0.1)
	ok(ui.playing and gs.root_element == "es", "keyboard memilih akar es lalu mulai")
	var pl: Node2D = get_first_node_in_group("player")
	gs.stones = 1234; gs.skills["petir"] = 3; gs.hp = 62.0; gs.xp = 40.0
	gs.inv = {"p_heal": 3, "p_qi": 2, "herb": 9, "lotus": 6, "core": 4, "ore": 5, "p_fondasi": 1}
	bus.toast.emit("Pedang ditempa: tingkat 1")
	bus.item_gained.emit("herb", 2)
	pl.cooldowns["es"] = 2.4
	var npc: Dictionary = world.npcs[0]
	pl.position = npc.pos + Vector2(12, 14)
	await shot("04_hud", 1.0)
	ok(ui.hud.prompt.visible, "petunjuk E muncul dekat NPC")
	# klik di atas tombol HUD bukan serangan, klik di dunia serangan
	var before: int = gs.item_count("p_heal")
	pl.cooldowns.clear(); pl._atk_t = 0.0
	await mouse(ui.hud.heal.get_global_rect().get_center(), true)
	ok(gs.item_count("p_heal") == before - 1, "klik tombol pil menelan satu pil")
	ok(pl._atk_t <= 0.0 and not pl._hold_attack, "klik tombol HUD tidak memicu serangan")
	for p in [Vector2(960, 640), ui.hud.slots[2].get_global_rect().get_center(), Vector2(200, 100)]:
		pl._atk_t = 0.0
		await mouse(p)
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT; e.pressed = true; e.position = root.get_final_transform() * p; e.global_position = e.position
		Input.parse_input_event(e)
		await process_frame; await process_frame
		ok(pl._hold_attack, "klik di %s sampai ke pemain" % p)
		e = e.duplicate(); e.pressed = false
		Input.parse_input_event(e)
		await process_frame; await process_frame
		ok(not pl._hold_attack, "lepas klik sampai ke pemain")
	await wait(0.6)
	# tas
	await key(KEY_I)
	ok(ui.kind == "bag" and paused, "I membuka tas dan menjeda")
	await shot("05_tas")
	await key(KEY_I)
	await wait()
	ok(ui.kind == "" and not paused, "I menutup tas dan melanjutkan")
	await key(KEY_M)
	ok(ui.kind == "map", "M membuka peta")
	await shot("06_peta")
	await key(KEY_ESCAPE)
	await wait()
	ok(not paused, "Esc menutup peta")
	await key(KEY_ESCAPE)
	ok(ui.kind == "menu", "Esc membuka jeda")
	await shot("07_jeda")
	await key(KEY_ESCAPE)
	await wait()
	# racik lewat keyboard
	gs.quest = gs.D.misi("fondasi")
	bus.ui_open.emit("craft")
	await wait()
	var n0: int = gs.item_count("p_heal")
	await key(KEY_ENTER)
	await key(KEY_ENTER)
	ok(gs.item_count("p_heal") == n0 + 1, "Enter, Enter meracik Healing Pill")
	await key(KEY_ENTER)
	ok(gs.item_count("p_heal") == n0 + 2, "Enter lagi meracik lagi")
	await key(KEY_A)
	await key(KEY_S)
	await key(KEY_S)
	await shot("08_racik")
	ok(ui.panel.sel == 2, "A lalu S S memilih resep ketiga")
	ui.open("shop")
	await shot("09_toko")
	ui.panel.tab = 2; ui.panel._fill_shop()
	await shot("10_tempa")
	await key(KEY_ENTER); await key(KEY_ENTER)
	ok(gs.sword == 1, "tempa pedang lewat keyboard")
	ui.panel.tab = 1; ui.panel.sel = 0; ui.panel._fill_shop()
	await wait()
	var st: int = gs.stones
	await key(KEY_ENTER); await key(KEY_ENTER)
	ok(gs.stones > st, "menjual lewat keyboard")
	gs.stage = 3
	ui.open("learn")
	await shot("11_jurus")
	await key(KEY_ENTER); await key(KEY_ENTER)
	ok(gs.skills.has("api"), "belajar Fireball lewat keyboard")
	await key(KEY_ESCAPE)
	await wait()
	# dialog
	for id in ["tetua", "alkemis"]:
		gs.quest = 0 if id == "tetua" else gs.D.misi("tempa")
		bus.talk.emit(id)
		await shot("12_dialog_" + id, 0.8)
		ok(ui.kind == "talk" and paused, "dialog " + id)
		for i in 40:
			if ui.kind != "talk" or ui.panel._selesai: break
			await key(KEY_E)
		await shot("13_pilihan_" + id)
		if ui.kind == "talk": await key(KEY_E)      # layanan warga; adegan misi menutup sendiri
		await wait()
		ok(ui.kind == ("" if id == "tetua" else "craft"), "dialog %s berakhir di tempatnya" % id)
		if ui.kind != "": await key(KEY_ESCAPE)
		await wait()
	ok(gs.quest == gs.D.misi("tempa"), "alkemis di luar gilirannya tidak memajukan quest")
	await cerita(pl)
	# terobosan, bos, mati, naik ranah, tamat
	gs.xp = gs.xp_need()
	await shot("14_terobos", 0.6)
	ok(ui.hud.brk.visible, "tombol terobosan muncul saat siap")
	var btn: Control = ui.hud.brk
	var s0: int = gs.stage
	await mouse(btn.get_global_rect().get_center(), true)
	ok(gs.stage == s0 + 1, "klik tombol terobosan menaikkan lapis")
	await shot("15_lapis_naik", 0.5)
	var b := Node2D.new()
	var bs := GDScript.new()
	bs.source_code = "extends Node2D\nvar kind := 'naga'\nvar level := 15\nvar hp := 7200.0\nvar max_hp := 11000.0\nvar is_boss := true\nvar radius := 18.0\n"
	bs.reload(); b.set_script(bs)
	b.position = pl.position + Vector2(90, 0)
	b.add_to_group("enemies")
	main.root.add_child(b)
	await mouse(Vector2(960, 700))
	await shot("16_bos", 0.5)
	ok(ui.hud.boss_box.visible, "bar bos muncul")
	b.free()
	pl._die()
	gs.hp = 0.0
	await shot("17_mati", 1.0)
	ok(ui.kind == "dead", "layar mati")
	await wait(3.0)
	ok(ui.kind == "" and not paused, "layar mati hilang saat hidup lagi")
	gs.stage = 9
	bus.stage_up.emit(9, true)
	await shot("18_ranah", 2.2)
	ok(ui.kind == "ascend", "layar naik ranah")
	await key(KEY_ENTER)
	await wait()
	gs.quest = gs.D.awal_babak_dua() - 1; gs.stage = 24
	bus.talk.emit(gs.D.QUESTS[gs.quest].npc)
	await wait()
	for i in 120:
		if ui.kind != "talk": break
		await key(KEY_E)
	await shot("19_tamat", 0.5)
	ok(ui.kind == "ending", "layar tamat setelah misi terakhir babak pertama")
	await key(KEY_ENTER)
	await wait()
	ok(ui.kind == "" and not paused, "lanjut setelah tamat")
	# kembali ke judul lalu lanjutkan
	ui.to_title()
	await wait(0.6)
	ui = current_scene.ui
	ok(ui.kind == "title" and not ui.playing, "kembali ke judul")
	await shot("20_judul_simpanan")
	await slot()
	await key(KEY_ENTER)
	for i in 100:
		if ui.playing: break
		await wait(0.1)
	await wait(0.5)
	ok(ui.playing and gs.slot == 1 and gs.stage == 24, "Lanjutkan memuat simpanan")
	ok(ui.hud.toasts.get_children().any(func(t: Node) -> bool: return "cadangannya" in str(t.get_meta("text", ""))), "pemain diberi tahu cadangan dipakai")
	await shot("26_cadangan", 0.1)
	print("selesai, gagal = ", fails)
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(gs.save_path + x)
	DirAccess.remove_absolute(cfg)      # bukan ui.cfg_path: ui sudah diganti dan menunjuk settings.cfg milik pemain
	quit(1 if fails else 0)
