extends SceneTree
## Antarmuka inti babak dua: pintu masuk layar sekte, HUD sekte, kabar, kejadian, peta benua, tas, racik, jurnal, tombol agung.
## Jendela dengan `-- --dir=C:/x` juga menyimpan gambar; --kecil = 1280x720; --murid=300 mengisi sekte, bawaannya 12.
var gagal := 0
var dir := ""
var murid := 12
var main: Node
var ui: Node
var GS: Node
var S: Node
var W: Node
var B: Node
var pl: Node2D

func ok(c: bool, t: String) -> void:
	if not c: gagal += 1
	print("ok   " if c else "GAGAL ", t)

func tunggu(s := 0.2) -> void: await create_timer(s, true).timeout

func tekan(k: Key) -> void:
	for turun in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k; e.physical_keycode = k; e.pressed = turun
		Input.parse_input_event(e)
		await process_frame
		await process_frame

func foto(n: String) -> void:
	await tunggu(0.35)
	if dir == "": return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [dir, n])

func tutup() -> void:
	ui.back = ""
	if ui.kind != "": ui.close()
	await tunggu(0.15)

func pilih(id: Variant) -> void:
	await process_frame
	var p: Control = ui.panel
	for i in p.rows.size(): if typeof(p.rows[i].id) == typeof(id) and p.rows[i].id == id: p.list.get_child(i).grab_focus(); await process_frame; return
	ok(false, "baris tidak ada: %s" % id)

func gedung(id: String) -> Dictionary:
	for b: Dictionary in S.bangunan.daftar(): if b.id == id: return b
	return {}

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dir="): dir = a.substr(6)
		if a.begins_with("--murid="): murid = int(a.substr(8))
	create_timer(56.0, true).timeout.connect(func() -> void: print("GAGAL waktu habis"); quit(1))
	await process_frame
	if dir != "": root.size = Vector2i(1280, 720) if "--kecil" in OS.get_cmdline_user_args() else Vector2i(1600, 900)
	GS = root.get_node("GS"); S = root.get_node("Sekte"); W = root.get_node("World"); B = root.get_node("Bus")
	GS.save_path = "user://save_uji_ui_inti_%d.json" % OS.get_process_id()
	main = load("res://core/main.tscn").instantiate()
	root.add_child(main); current_scene = main
	await process_frame
	ui = main.ui
	ui.cfg_path = "user://settings_uji_inti_%d.cfg" % OS.get_process_id()
	main.start("api", false)
	ok(ui.K.num(9500) == "9500" and ui.K.num(1.2e9) == "1,2 M" and ui.K.num(3.4e12) == "3,4 T" and ui.K.num(999960000.0) == "1,0 M", "angka sampai triliun")
	# sebelum benua: resep dan jurus agung belum diperlihatkan
	ui.open("craft")
	ok(not ui.panel.rows.any(func(r: Dictionary) -> bool: return GS.D.RECIPES[r.id].has("tahap")), "resep benua tersembunyi di pulau pertama")
	await tutup()
	await tekan(KEY_G)
	ok(ui.kind == "", "G belum berbuat apa-apa sebelum sekte berdiri")
	GS.quest = GS.D.misi("bertahan_dulu"); GS.stage = 32
	GS.bendera.merge({"benua": true, "tamat": true, "tamat_dilihat": true, "kenal_lian": true})
	for h in 60: W.day += 1; await process_frame
	while S.hari < W.day or S._antre: await process_frame      # satu hari dihitung dalam beberapa bingkai
	main.pergi("w63")
	await tunggu(0.6)
	await foto("01_hud_belum_sekte")
	S.berdiri = true
	var no := 1
	var c := Vector2i(W.spawn / W.T)
	for b: Array in [["aula", 3], ["alkimia", 1], ["gudang", 2], ["pasar", 1], ["leluhur", 1], ["sawah", 1], ["asrama", 8], ["dermaga", 1], ["tempa", 1], ["pustaka", 2], ["meditasi", 2], ["rumah_ketua", 1], ["barak", 2]]:
		S.bangunan.s.b.append({"no": no, "id": b[0], "x": c.x - 24 + (no - 1) % 5 * 11, "y": c.y - 24 + (no - 1) / 5 * 8, "lv": b[1], "sisa": 0, "rusak": 0.0, "pindah": false}); no += 1
	S.bangunan.s.no = no
	S.kas.masuk(50000, "cerita")
	for i in murid: S.murid.masukkan(S.murid.buat({"tahap": i % 20, "lahir": S.hari - 24 * 25}))
	S.bangunan.pasang()
	B.sekte_berubah.emit(); B.bangunan_berubah.emit()
	pl = get_first_node_in_group("player")
	ui.hud._kabar.clear()
	await tunggu(0.5)
	await foto("02_hud_sekte")
	ok(ui.hud.g_btn.visible and ui.hud.kalender.visible, "tombol sekte dan kalender tampil")
	ok(ui.hud.agung.filter(func(s: Control) -> bool: return s.visible).size() == 2 and not ui.hud.agung[0].locked and ui.hud.agung[1].locked, "satu jurus agung terbuka, satu sasaran berikutnya")
	# kabar, ancaman, samaran
	get_nodes_in_group("enemies").map(func(e: Node) -> void: e.queue_free())
	pl._calm = 99.0
	S.kabar("Teh musim ini harum sekali. Harganya di Dewmarket City naik dua hari berturut-turut.", "dagang", true)
	S.perang.s.p.append({"no": 900, "wilayah": "w63", "menyerang": false, "faksi": "crow", "berangkat": S.hari, "tiba": S.hari + 3, "tempur": 0, "kita": {"prajurit": 0, "murid": []}, "lawan": {"prajurit": 40, "jago": [], "dp": 10.0}, "cerita": "", "ulang": 0, "panji": false, "bekal": false, "balik": {}})
	S.samar.s.menyamar = 99
	S.samar.pakai("tabib"); S.samar.s.kisah = {"id": "x", "prov": S.samar._prov(), "hari": S.hari, "teks": "Penjaga menyuruhmu lewat pintu belakang.", "balik": "Ia menjatuhkan tombaknya."}
	await tunggu(0.5)
	ok(ui.hud.kabar_btn.visible and "Teh musim ini" in ui.hud.kabar_btn.text, "kabar tampil di kiri layar")
	ok(ui.hud.toasts.get_children().all(func(t: Node) -> bool: return not "Teh musim ini" in t.get_meta("text", "")), "kabar yang sama tidak muncul dua kali")
	ok(ui.hud.ancam_btn.visible and "3 hari lagi" in ui.hud.ancam_btn.text, "serangan dengan hitungan hari")
	ok(ui.hud.samar_btn.visible, "tanda sedang menyamar")
	await foto("03_hud_kabar")
	for i in 5: S.kabar("Kabar nomor %d" % i)
	pl._calm = 0.0
	ui.hud._kabar_t = 0.0
	ui.hud._pesan_sekte(pl)
	ok(not ui.hud.kabar_btn.visible, "kabar menunggu selama bertarung")
	pl._calm = 99.0
	ui.hud._pesan_sekte(pl)
	ok("5 kabar baru" in ui.hud.kabar_btn.text and ui.hud._kabar.is_empty(), "kabar yang menumpuk diringkas")
	ui.hud.kabar_btn.pressed.emit()
	ok(ui.kind == "kabar", "klik kabar membuka arsip")
	for j: String in ui.K.KABAR: for i in 12: S.log_kabar.append({"hari": S.hari - i, "t": "Kabar %s ke-%d dari penjuru benua yang panjangnya sengaja melewati lebar kolom daftar." % [j, i], "j": j})
	ui.panel._segar()
	await foto("04_kabar")
	ok(ui.panel.rows.size() == 41, "satu halaman arsip 40 kabar dan tombol yang lebih lama")
	ui.panel.saring = "perang"; ui.panel._segar()
	ok(ui.panel.rows.size() == 12, "saringan jenis kabar")
	await tekan(KEY_N)
	await tunggu()
	ok(ui.kind == "" and not paused, "N menutup kabar")
	# gedung
	for x: Array in [["aula", "sekte"], ["gudang", "gudang"], ["leluhur", "leluhur"], ["sawah", "bangun"], ["alkimia", "bangunan"], ["pustaka", "learn"], ["dermaga", "layar"]]:
		var b := gedung(x[0])
		var r: Rect2i = S.bangunan._tapak(b.id, Vector2i(b.x, b.y))
		pl.position = Vector2(r.position.x + r.size.x * 0.5, r.end.y) * W.T + Vector2(0, 8)
		W.npcs.clear()
		W.gerbang = Vector2.ZERO
		await tunggu(0.1)
		ok(ui.hud.gedung.get("id", "") == x[0], "petunjuk di depan %s" % x[0])
		if x[0] == "alkimia": await foto("05_petunjuk_gedung")
		await tekan(KEY_E)
		ok(ui.kind == x[1] or not ui._sekte(x[1]) and not x[1] in ui.PANEL_KINDS, "%s membuka %s, dapat '%s'" % [x[0], x[1], ui.kind])
		if x[0] in ["alkimia", "pustaka", "dermaga"]: await foto("06_" + x[0])
		await tutup()
	ui.open("bangunan", gedung("alkimia").no)
	ui.panel.body.get_child(4).pressed.emit()
	ok(ui.kind == "craft", "meracik sendiri dari Alchemy Pavilion")
	await foto("07_racik")
	var terkunci: Array = ui.panel.rows.filter(func(r: Dictionary) -> bool: return GS.resep_kurang(r.id) != "")
	ok(not terkunci.is_empty(), "resep benua yang terkunci terlihat")
	await pilih(terkunci[0].id)
	await foto("08_racik_terkunci")
	ok(ui.panel.action.disabled, "resep terkunci tidak bisa ditekan")
	await tutup()
	ui.open("shop", "tempa")
	await foto("09_tempa")
	ok(ui.panel.rows[0].id == "sword", "Sword Forge langsung ke tempaan")
	await tutup()
	# tas
	GS.inv.merge({"p_heal2": 2, "p_latih": 1, "p_akar": 1, "ped2": 1, "jub1": 1, "jim2": 1, "teh": 12, "sutra": 3, "inti_besi": 2}, true)
	GS.hp = 10.0
	ui.open("bag")
	await pilih("ped2")
	var kuat: float = GS.atk()
	ui.panel.action.pressed.emit()
	ok(GS.alat.senjata == "ped2" and GS.atk() > kuat, "pedang dipakai dari tas")
	await foto("10_tas")
	await pilih("pakai:senjata")
	ui.panel.action.pressed.emit()
	ok(GS.alat.senjata == "" and GS.item_count("ped2") == 1, "pedang dilepas lagi")
	await pilih("p_heal2")
	ui.panel.action.pressed.emit()
	ok(GS.hp >= GS.max_hp(), "Great Healing Pill ditelan")
	await pilih("p_akar")
	ok(ui.panel.action == null, "pil murid tidak bisa ditelan")
	await tutup()
	ui.open("jurnal")
	ok(ui.panel.rows.any(func(r: Dictionary) -> bool: return r.id == "hati:lian"), "Zhao Lian ada di jurnal")
	await pilih("hati:lian")
	await foto("11_jurnal")
	await tutup()
	# peta
	await tekan(KEY_M)
	ok(ui.kind == "map" and GS.bendera.has("kenalan_peta_benua"), "M di benua membuka peta benua")
	await foto("12_peta_benua")
	var lama: String = ui.panel.detail.get_child(0).text
	await tekan(KEY_D)
	ok(ui.panel.detail.get_child(0).text != lama, "panah memindahkan pilihan daerah")
	await foto("13_peta_benua_pilih")
	ok(ui.panel._tolak_layar("w80") != "" and not main.boleh_berlabuh("w80") and main.boleh_berlabuh("w63"), "Cloud Boat hanya ke daerah sendiri dan yang pernah didatangi")
	await tekan(KEY_TAB)
	await foto("14_peta_daerah")
	ok(ui.kind == "map" and not ui.panel._lihat_benua, "Tab menukar ke peta daerah")
	await tekan(KEY_TAB)
	await tutup()
	ui.open("semedi")
	await foto("15_semedi")
	await tutup()
	# tombol agung
	ui.open("settings", null, "")
	await foto("16_pengaturan")
	ui.open("tombol", null, "settings")
	await tunggu()      # fokus awal dipasang di akhir bingkai
	var ganti := func(a: String, k: Key) -> void:
		ui.panel._tombol_[a].grab_focus(); ui.panel._tombol_[a].pressed.emit()
		await tekan(k)
	ok(ui.panel._tombol_.keys() == B.KEYS.keys(), "semua tindakan bisa diganti")
	await ganti.call("agung1", KEY_LEFT)
	ok(B.kode("agung1") == KEY_Z and ui.panel._tunggu == "agung1", "tombol panah ditolak dan tetap menunggu")
	await tekan(KEY_ESCAPE)
	ok(ui.kind == "tombol" and ui.panel._tunggu == "", "Esc hanya membatalkan")
	await ganti.call("agung1", KEY_U)
	ok(B.kode("agung1") == KEY_U and InputMap.action_get_events("agung1")[0].physical_keycode == KEY_U and ui.hud.agung[0].key == "U", "jurus agung pertama diganti ke U, juga di layar")
	await ganti.call("agung1", KEY_M)
	ok(B.kode("agung1") == KEY_M and B.kode("map") == KEY_U and ui.hud.bottom[1].get_child(2).text == "U  Peta", "tombol yang sudah dipakai ditukar tempat")
	await ganti.call("menu", KEY_T)
	ok(B.kode("menu") == KEY_ESCAPE and B.kode("sapa") == KEY_T, "Esc tidak bisa diberikan ke tindakan lain")
	await ganti.call("menu", KEY_P)
	await ganti.call("interact", KEY_K)
	await foto("16b_tombol")
	ok(InputMap.action_get_events("ui_accept").any(func(e: InputEvent) -> bool: return e is InputEventKey and e.physical_keycode == KEY_K) and not InputMap.action_get_events("ui_accept").any(func(e: InputEvent) -> bool: return e is InputEventKey and e.physical_keycode == KEY_E), "tombol pilih di dalam panel ikut berganti")
	await tutup()
	await tekan(KEY_U)
	ok(ui.kind == "map", "U membuka peta")
	await tekan(KEY_P)
	await tunggu()
	ok(ui.kind == "", "P menutup")
	await tekan(KEY_P)
	ok(ui.kind == "menu", "P membuka jeda")
	await tekan(KEY_ESCAPE)
	await tunggu()
	ok(ui.kind == "", "Esc tetap menutup")
	await foto("16c_hud_tombol")
	# pilihan bertahan di setelan; yang bentrok dan yang aneh kembali ke bawaan; setelan v3.0 terbawa
	var f := ConfigFile.new()
	ok(f.load(ui.cfg_path) == OK and f.get_value("ui", "tombol") == {"agung1": KEY_M, "map": KEY_U, "menu": KEY_P, "interact": KEY_K, "ganti": KEY_E}, "tersimpan di setelan %s" % [f.get_value("ui", "tombol", {})])
	ok(B.pasang({"bag": KEY_M, "tak_ada": KEY_P, "fly": KEY_ENTER, "heal": "x"}).is_empty() and B.kode("map") == KEY_M, "pilihan rusak dibuang")
	f.clear(); f.set_value("ui", "agung", [KEY_U, KEY_X, KEY_C, KEY_V]); f.save(ui.cfg_path)
	ui.cfg.tombol = {}
	ui._load_cfg()
	ok(B.kode("agung1") == KEY_U and ui.cfg.tombol == {"agung1": KEY_U}, "tombol jurus agung dari v3.0 terbawa")
	ui.set_cfg("tombol", {})
	ok(B.KEYS.keys().all(func(a: String) -> bool: return B.kode(a) == B.KEYS[a][0]) and B.isi_tombol("[meditate], [tak_ada]") == "Q, [tak_ada]", "kembali ke bawaan")
	# cara main dan kesulitan
	ui.open("bantuan", null, "menu")
	for b: Control in ui.panel.first.get_parent().get_children(): b.grab_focus(); await foto("16d_bantuan_" + b.text)
	await tutup()
	ui.open("settings", null, "menu")
	var santai: Button = ui.panel.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == "Santai")[0]
	santai.button_pressed = true; santai.pressed.emit()
	ok(GS.kesulitan == "santai", "kesulitan diganti dari pengaturan")
	GS.kesulitan = "biasa"
	await tutup()
	ui.open("menu")
	await foto("17_jeda")
	await tutup()
	# kejadian
	S.peristiwa.s.antre.clear()
	S.peristiwa.paksa("telinga" if S.peristiwa.P.has("telinga") else S.peristiwa.P.keys()[0])
	ok(not S.peristiwa.antre().is_empty(), "satu kejadian antre")
	ui.pembuka = true
	GS.bendera["bab_%d" % GS.D.QUESTS[GS.quest].bab] = true
	if ui.hud.ada_spanduk(): ui.hud._banner.queue_free()
	get_nodes_in_group("enemies").map(func(e: Node) -> void: e.queue_free())
	ui._bebas = 3.9
	await tunggu(0.6)
	ok(ui.kind == "talk" and ui.panel._id == "", "kejadian diputar saat senggang")
	await foto("18_kejadian")
	ui.pembuka = false
	S.peristiwa.s.jalan = {}
	await tutup()
	# kota
	S.samar._copot(); S.perang.s.p.clear()
	main.pergi("w73")
	await tunggu(0.6)
	B.talk.emit("w73_toko")
	for i in 30: if ui.kind == "talk" and not ui.panel._selesai: await tekan(KEY_E)
	await foto("19_pedagang")
	ok(ui.panel._aksi.get_children().map(func(b: Button) -> String: return b.text).slice(0, 2) == ["Lihat pasar", "Gelar lapak"], "pedagang kota menawarkan pasar dan lapak")
	ui.panel._aksi.get_child(0).pressed.emit()
	ok(ui.kind == "pasar" and ui.panel.kota == "w73", "pasar kota terbuka dari pedagangnya")
	await tutup()
	B.talk.emit("w73_racik")
	for i in 30: if ui.kind == "talk" and not ui.panel._selesai: await tekan(KEY_E)
	ok(ui.panel._aksi.get_child_count() >= 3, "perajin meracik dan menempa")
	await tutup()
	# Esc menelusuri balik layar demi layar, dan benua <-> faksi tidak berputar tanpa akhir
	ui.open("sekte")
	ui.open("benua", "w53", "sekte")
	ui.open("faksi", "iron", "benua")
	ui.open("perang", "prajurit", "faksi")
	ui.close()
	ok(ui.kind == "faksi" and ui.panel.rows[ui.panel.sel].id == "iron", "Esc dari perang kembali ke faksi yang tadi")
	ui.close()
	ok(ui.kind == "benua" and ui.panel.di == "w53", "lalu ke daerah yang tadi")
	ui.open("faksi", "iron", "benua")
	ui.open("benua", "w53", "faksi")
	ui.close()
	ok(ui.kind == "sekte", "benua dan faksi yang saling merujuk tidak menumpuk")
	ui.hud.add_toast("Uji pesan singkat")
	await foto("19_pesan_di_panel")
	ok(ui.hud.toasts.get_child(-1).get_global_rect().end.y < ui.panel.frame.get_global_rect().position.y + 90.0, "pesan singkat di atas, bukan di tombol bawah")
	for k: String in ["sekte", "murid", "pasar", "lapak", "bag", "semedi"]:
		GS.bendera.erase("kenalan_" + k)
		ui.open(k)
		var tepi: float = ui.panel.frame.get_global_rect().position.y
		if ui._tip:
			await foto("19a_kenalan_" + k)
			var q: Rect2 = ui._tip.get_global_rect()
			ok(q.position.y >= 0.0 and (q.end.y <= tepi + 4.0 or q.position.y > tepi + 12.0 and q.end.x < ui.panel.head.get_child(-1).get_global_rect().position.x), "pengenalan tidak menimpa tepi atas panel %s (%d-%d, tepi %d)" % [k, q.position.y, q.end.y, tepi])
		ui.hud.add_toast("Pesan di " + k)
		await foto("19b_pesan_" + k)
		var p: Rect2 = ui.hud.toasts.get_child(-1).get_global_rect()
		ok(p.position.y >= 0.0 and (p.end.y <= tepi or p.position.y > tepi + 24.0), "pesan tidak menimpa tepi atas panel %s (%d-%d, tepi %d)" % [k, p.position.y, p.end.y, tepi])
	await tutup()
	# layar penuh
	GS.stage = 84
	for r: int in [12, 26]:
		ui.open("ascend", r)
		await tunggu(1.4)
		await foto("20_naik_%d" % r)
		await tutup()
	ui.open("bab", 17)
	await tunggu(0.9)
	await foto("21_bab17")
	await tutup()
	GS.pasangan = "lian"      # yang terpanjang: kalimat pasangan ikut tampil
	ui.open("ending", "tamat2")
	await foto("22_tamat2")
	await tutup()
	GS.skills = {"api": 20, "es": 9, "petir": 15, "angin": 1}
	GS.stones = 2147000000
	await foto("23_hud_puncak")
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(GS.save_path + x)
	DirAccess.remove_absolute(ui.cfg_path)
	print("LULUS" if gagal == 0 else "GAGAL %d" % gagal)
	quit(1 if gagal else 0)
