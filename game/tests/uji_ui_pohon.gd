extends "res://ui/uji_tata.gd"
## Panel pohon jurus: tata letak tiap ukuran, jarak simpul, geser, perbesar, cari, saring, jalan, buka, susunan, atur ulang, petak, cubit, laju gambar.
## ./run.sh headless -s res://tests/uji_ui_pohon.gd [-- --sentuh] ; dengan jendela dan --dir=C:/x gambarnya disimpan.
var dao: Object
var pn: Control
var _lama_gambar := 0
var _kali_gambar := 0

## Lewat ui.open bila panelnya sudah didaftarkan; sebelum itu dipasang sendiri.
func buka(arg: Variant = null) -> void:
	if "pohon" in ui.PANEL_KINDS and gs.get("dao"): ui.open("pohon", arg)
	else:
		ui._drop()
		ui.kind = "pohon"
		paused = true
		pn = load("res://ui/pohon.gd").new()
		pn.ui = ui; pn.kind = "pohon"; pn.arg = arg; pn.dao = dao
		ui.panel = pn
		ui.root.add_child(pn)
		if bus.sentuh: ui._perbesar()
		ui.hud.for_panel("pohon")
	pn = ui.panel

func tombol(t: String) -> Button:
	for b: Button in pn.find_children("*", "Button", true, false): if b.text.begins_with(t) or b.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text.begins_with(t)): return b
	bad("tombol '%s' tidak ada" % t)
	return Button.new()

func roda(q: Vector2, naik: bool) -> void:
	for d: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_WHEEL_UP if naik else MOUSE_BUTTON_WHEEL_DOWN
		e.pressed = d; e.position = q; e.global_position = q
		root.push_input(e, true)

func klik(q: Vector2, turun: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT; e.pressed = turun; e.position = q; e.global_position = q
	root.push_input(e, true)

func reach() -> void:
	await super()
	if ui.kind == "pohon": pn.kanvas.grab_focus()

func gerak(q: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = q; e.global_position = q
	root.push_input(e, true)

func jari(i: int, q: Vector2, turun: Variant) -> void:
	var e: InputEvent = InputEventScreenDrag.new() if turun == null else InputEventScreenTouch.new()
	if turun != null: e.pressed = turun
	e.index = i; e.position = q
	root.push_input(e, true)

func di_layar(p: Vector2) -> Vector2: return pn.kanvas.get_global_transform_with_canvas() * p

func _run() -> void:
	create_timer(280.0, true).timeout.connect(func() -> void: print("GAGAL waktu habis"); quit(1))
	await process_frame
	gs = root.get_node("GS"); world = root.get_node("World"); bus = root.get_node("Bus")
	gs.save_path = "user://uji_pohon_%d.json" % OS.get_process_id()
	var main: Node = load("res://core/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	await wait(0.4)
	ui = main.ui
	ui.cfg_path = "user://uji_pohon_%d.cfg" % OS.get_process_id()
	ui.cfg.jeda = false
	main.start("api", false)
	await wait(0.4)
	ui.close()
	get_first_node_in_group("player").set("_inv", 9999.0)
	dao = gs.get("dao")
	if dao == null: dao = load("res://logic/jurus/pohon.gd").new()
	gs.stage = 0; gs.quest = 0
	var utuh: Vector2i = sizes[0]
	# belum punya poin: panelnya menjelaskan dari mana poin pertama datang
	tag = "nol"
	buka()
	await wait(0.3)
	ok(dao.jatah() == 0 and pn.detail.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return "1 poin" in l.text and not "[" in l.text), "keterangan poin pertama ada")
	await check("59_nol")
	ui.close()
	gs.stage = 1
	# pemain baru, satu poin
	tag = "baru"
	buka()
	await wait(0.3)
	ok(dao.poin() == 1 and pn.mode == "ikhtisar", "pemain baru: %d poin" % dao.poin())
	ok(pn._bisa.keys().filter(func(id: String) -> bool: return Rect2(Vector2.ZERO, pn.kanvas.size).has_point(pn._kelayar(pn.at[id]))).size() == pn._bisa.size(), "semua simpul yang bisa dibuka terlihat dari awal (%d)" % pn._bisa.size())
	ok(pn.cabang.keys().all(func(c: String) -> bool: return c == "gabungan" or Rect2(Vector2.ZERO, pn.kanvas.size).encloses(pn._kotak_nama(c))), "semua nama cabang terbaca dari awal")
	var nama_: Array = pn.cabang.keys().filter(func(c: String) -> bool: return c != "gabungan").map(func(c: String) -> Rect2: return pn._kotak_nama(c))
	for i in nama_.size(): for k in range(i): if nama_[i].intersects(nama_[k]): bad("nama cabang bertumpuk")
	for id: String in pn._bisa: for q: Rect2 in nama_: if q.grow(pn.JARI.kecil * pn.zoom * 0.7).has_point(pn._kelayar(pn.at[id])): bad("nama menutupi simpul %s" % id)
	await check("60_baru")
	# tiap simpul punya tempat sendiri
	var ids: Array = pn.at.keys()
	var rapat := INF
	var siapa := ""
	for i in ids.size():
		for k in range(i):
			var d: float = pn.at[ids[i]].distance_to(pn.at[ids[k]])
			if d < rapat: rapat = d; siapa = "%s %s" % [ids[i], ids[k]]
			if d < pn.JARI[pn.simpul[ids[i]].j] + pn.JARI[pn.simpul[ids[k]].j]: bad("simpul bertumpuk %s %s (%.0f)" % [ids[i], ids[k], d])
	print("%d simpul, jarak terdekat %.0f (%s)" % [ids.size(), rapat, siapa])
	# tetikus
	var p: Vector2 = pn._kelayar(pn.at.api_01)
	await gerak(di_layar(p)); klik(di_layar(p), true); klik(di_layar(p), false)
	ok(pn.pilih == "api_01" and pn.mode == "simpul", "klik memilih simpul")
	await check("61_simpul")
	pn.action.pressed.emit()
	ok(dao.punya("api_01") == 1 and dao.poin() == 0, "simpul pertama dibuka")
	var tengah := Vector2(pn.kanvas.size * 0.5)
	var z: float = pn.zoom
	var tetap: Vector2 = pn._dunia(tengah * 0.5)
	roda(di_layar(tengah * 0.5), true)
	ok(pn.zoom > z and pn._dunia(tengah * 0.5).distance_to(tetap) < 1.0, "roda memperbesar di letak kursor")
	var lama: Vector2 = pn.lihat
	var sebelum: String = pn.pilih
	klik(di_layar(tengah), true)
	for i in 6: gerak(di_layar(tengah + Vector2(20, 10) * (i + 1)))
	klik(di_layar(tengah + Vector2(120, 60)), false)
	ok(lama.distance_to(pn.lihat) > 60.0 and pn.pilih == sebelum, "menggeser tidak memilih simpul")
	# cubit
	z = pn.zoom
	jari(0, di_layar(tengah - Vector2(50, 0)), true); jari(1, di_layar(tengah + Vector2(50, 0)), true)
	for i in 5: jari(1, di_layar(tengah + Vector2(50 + 20 * i, 0)), null)
	jari(1, di_layar(tengah), false); jari(0, di_layar(tengah), false)
	ok(pn.zoom > z * 1.2 and not pn._cubit and pn.pilih == sebelum, "cubit memperbesar (%.2f ke %.2f)" % [z, pn.zoom])
	# papan tik
	pn._pilih("api_01", true)
	if ui.kind == "pohon": pn.kanvas.grab_focus()
	await key(KEY_UP)
	ok(pn.pilih != "api_01", "panah pindah simpul (%s)" % pn.pilih)
	# jalan jauh
	gs.stage = 30
	pn._segar()
	pn._pilih("api_55", true)
	var j: Dictionary = pn.jalan("api_55")
	ok(j.size() > 5 and pn.biaya(j) == int(pn._harga.api_55), "jalan ke dao %d simpul, %d poin" % [j.size(), pn.biaya(j)])
	await wait(0.6)
	await check("62_jalan")
	var sisa: int = dao.poin()
	pn.action.pressed.emit()
	ok(dao.punya("api_55") == 1 and dao.poin() == sisa - pn.biaya(j), "seluruh jalan dibuka dengan harga yang tertulis")
	ok(pn._harga.get("api_54", INF) == INF, "dao saingan tertutup")
	pn._pilih("api_54", true); await wait(0.5); await check("63_tertutup")
	# cari
	pn.kotak_cari.text = "racun"; pn._cari("racun")
	ok(pn.mode == "cari" and pn.cocok.size() > 3, "mencari racun: %d" % pn.cocok.size())
	await check("64_cari")
	pn.kotak_cari.text = "zzz"; pn._cari("zzz"); await check("64_cari_kosong")
	pn.kotak_cari.text = ""; pn._cari("")
	# cabang
	pn._ganti("cabang"); await check("65_cabang")
	pn._sorot("es"); await wait(0.6); await check("66_es")
	if pn.cabang.has("gabungan"): pn._sorot("gabungan"); await wait(0.6); await check("66_gabungan")
	pn._sorot("")
	pn._terbangkan(Vector2.ZERO, pn.ZOOM_MIN); await wait(0.8); await check("67_semua")
	# susunan dan atur ulang
	pn._ganti("ulang"); await check("68_ulang")
	pn.action.pressed.emit()
	ok(dao.semua_punya().is_empty(), "atur ulang gratis di awal")
	gs.stage = 40; pn._segar()
	pn._ganti("susunan"); await check("69_susunan")
	tombol("Winter Sword").pressed.emit()
	ok(dao.semua_punya().size() > 20 and dao.poin() < 3, "susunan terpasang, sisa %d" % dao.poin())
	await wait(0.6); await check("70_isi")
	gs.quest = gs.D.QUESTS.size() - 1; gs.stones = 3
	pn._ganti("ulang")
	ok(dao.ongkos_ulang() > 3 and pn.action.disabled, "uang kurang: atur ulang mati")
	await check("71_ulang_mahal", 0.12, false)
	# petak dan senjata
	for s: String in gs.D.SKILLS: gs.skills[s] = 3
	for s: String in gs.D.ITEMS: if gs.D.ITEMS[s].kind == "senjata": gs.inv[s] = 1
	pn._segar(); pn.petak_ = 1; pn._ganti("petak"); await check("72_petak")
	if gs.get("petak") is Array:
		pn._pasang("petir")
		ok(gs.petak[1] == "petir" and gs.petak.count("petir") == 1, "jurus bertukar petak")
		pn._pasang("es")
	else: print("LEWAT GS.petak belum ada")
	pn._ganti("senjata"); await check("73_senjata")
	tombol(gs.D.ITEMS.ped2.name).pressed.emit()
	ok(gs.alat.senjata == "ped2", "senjata diganti dari panel")
	# laju
	root.size = utuh
	pn.gbr.draw.disconnect(pn._gambar)
	if "pohon" in ui.PANEL_KINDS and gs.get("dao"): await _pintu()
	pn.gbr.draw.connect(func() -> void:
		var t := Time.get_ticks_usec()
		pn._gambar()
		_kali_gambar += 1
		_lama_gambar += Time.get_ticks_usec() - t)
	for z2: float in [0.15, 0.5, 1.0]:
		pn._terbangkan(Vector2.ZERO if z2 < 0.4 else Vector2(0, -900), z2); await wait(0.8)
		var n := 0
		var t0 := Time.get_ticks_usec()
		_lama_gambar = 0
		_kali_gambar = 0
		while Time.get_ticks_usec() - t0 < 900000: pn._geser_ke(pn.lihat + Vector2(8.0 / z2, 0)); await process_frame; n += 1
		print("zoom %.2f: %d bingkai, digambar ulang %d kali, sekali %.2f ms, seluruh skrip %.1f ms" % [z2, n, _kali_gambar, _lama_gambar / 1000.0 / maxi(1, _kali_gambar), Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0])
	print("%d kendali diperiksa" % checks)
	print("GAGAL: %d" % fails if fails else "LULUS")
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(gs.save_path + x)
	DirAccess.remove_absolute(ui.cfg_path)
	quit(1 if fails else 0)

## Semua jalan masuk sesudah sambungan terpasang: tombol, Tas, menu jeda, penanda di HUD.
func _pintu() -> void:
	ui.close()
	dao.baru()
	gs.stage = 3
	get_first_node_in_group("player").set("_calm", 9.0)
	await wait(0.6)
	ok(ui.hud.dao_btn.is_visible_in_tree(), "penanda poin tampak saat poin sisa")
	tag = "penanda"; await shot_hud()
	ui.hud.dao_btn.pressed.emit(); await wait(0.2)
	ok(ui.kind == "pohon", "penanda membuka pohon")
	key(KEY_Y); await wait(0.2)
	ok(ui.kind == "", "Y menutup")
	key(KEY_Y); await wait(0.2)
	ok(ui.kind == "pohon", "Y membuka")
	ui.close()
	for k: String in ["bag", "menu"]:
		ui.open(k); await check("pintu_" + k, 0.3)
		pn = ui.panel
		tombol("Pohon jurus").pressed.emit(); await wait(0.2)
		ok(ui.kind == "pohon" and ui.back == k, "dari " + k)
		ui.close()
	buka(); await wait(0.4)

func shot_hud() -> void:
	for sz: Vector2i in sizes:
		root.size = sz; await wait(0.4)
		if dir != "": root.get_texture().get_image().save_png("%s/hud_%d.png" % [dir, sz.x])
	root.size = sizes[0]; await wait(0.3)
