extends SceneTree
## Layar sekte, bangunan, bengkel, gudang: tombol dan papan tombolnya benar-benar bekerja. Dengan jendela dan `-- --dir=C:/x` juga menyimpan gambar.
var gagal := 0
var dir := ""
var ui: Node
var S: Node
var GS: Node
var W: Node
func ok(c: bool, t: String) -> void:
	if not c: gagal += 1
	print("ok   " if c else "GAGAL ", t)
func _initialize() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--dir="): dir = a.substr(6)
	await process_frame
	GS = root.get_node("GS"); S = root.get_node("Sekte"); W = root.get_node("World")
	GS.save_path = "user://save_uji_rumah.json"
	W.miring = not "--klasik" in OS.get_cmdline_user_args()
	var main: Node = load("res://core/main.tscn").instantiate()
	root.add_child(main); current_scene = main
	await process_frame
	main.start("api", false)
	GS.stage = 32
	main.pergi("w63")
	for i in 20: await process_frame
	ui = main.find_children("*", "CanvasLayer", true, false).filter(func(x: Node) -> bool: return x.get("PANEL_KINDS") != null)[0]
	ui.playing = true
	W.tod = 0.42
	# ---------- sekte belum berdiri, lalu kosong ----------
	ui.open("sekte")
	ok(ui.panel.kunci("bangun") != "" and ui.panel.kunci("benua") == "", "sebelum berdiri hanya sebagian pintu terbuka")
	await _foto("hub_belum")
	S.berdiri = true
	S.hari = 5
	S.bangunan.pasang()
	GS.stones = 5000
	ui.open("sekte")
	await process_frame
	await _foto("hub_kosong")
	ui.panel._ganti_nama(true)
	await process_frame
	ui.panel._nama_.text = ""
	for c in "Mimi I": await _ketik(c)
	ok(ui.kind == "sekte" and ui.panel._nama_.text == "Mimi I", "huruf i dan m masuk ke kotak nama, dapat '%s'" % ui.panel._nama_.text)
	await _foto("hub_nama")
	await _tombol(KEY_ENTER)
	ok(S.nama == "Mimi I", "nama sekte berganti")
	await process_frame
	ui.panel._ganti_nama(true)
	await _tombol(KEY_ESCAPE)
	ok(ui.kind == "sekte" and S.nama == "Mimi I", "Esc saat mengetik hanya membatalkan nama")
	S.nama = "Cloudrest Sect"
	# ---------- setor ----------
	ui.open("gudang", null, "sekte")
	var p: Control = ui.panel
	await process_frame
	await _tekan(p, "n_3")
	await _tekan(p, "n_4")
	p.action.pressed.emit()
	ok(S.kas.isi() == 5000 and GS.stones == 0, "setor semua")
	ok(p.action.disabled, "tidak ada uang lagi: tombol mati")
	p._select(1)
	p.action.pressed.emit()
	ok(S.kas.isi() == 4900 and GS.stones == 100, "tarik 100")
	GS.add_item("kayu", 60); GS.add_item("batu", 60); GS.add_item("herb", 40)
	await _tab(p, "Titip barang")
	p._select(p.rows.map(func(r: Dictionary) -> String: return r.id).find("kayu"))
	await _tekan(p, "n_4")
	p.action.pressed.emit()
	ok(S.kas.gudang("kayu") == 60 and GS.item_count("kayu") == 0, "titip 60 kayu")
	await _tab(p, "Ambil barang")
	await _tekan(p, "n_3")
	p.action.pressed.emit()
	ok(S.kas.gudang("kayu") == 49, "ambil 11 kayu, sisa %d" % S.kas.gudang("kayu"))
	# ---------- menaruh ----------
	ui.open("bangun", "asrama", "sekte")
	p = ui.panel
	await process_frame
	ok(p.action.disabled and p.rows[p.sel].id == "asrama", "asrama menunggu Main Hall")
	await _foto("bangun_kosong")
	p._select(0)
	await _klik(p, "Pilih tempat sendiri")
	await process_frame
	ok(p.tata != null and p.tata.cek.ok and not p.frame.visible, "bayangan Main Hall langsung di tempat yang boleh: " + p.tata.cek.why)
	await _foto("taruh_hijau")
	var dulu: Vector2i = p.tata.petak
	for k in [KEY_LEFT, KEY_UP, KEY_D]: await _tombol(k)
	ok(p.tata.petak != dulu, "panah dan WASD menggeser bayangan %s ke %s" % [dulu, p.tata.petak])
	dulu = p.tata.petak
	for i in 60: await process_frame
	await _tetikus(Vector2(960, 540))
	var v: Viewport = p.tata.get_viewport()
	ok((v.canvas_transform * p.tata._titik * 4.0).distance_to(Vector2(960, 540)) < 20.0, "bayangan mengikuti tetikus")
	p.tata._titik = W.spawn; p.tata._atur()
	ok(not p.tata.cek.ok and p.taruh_.disabled and p.alasan.text == p.tata.cek.why + ".", "merah dengan alasan: " + p.alasan.text)
	p.tata.langkah(Vector2.ZERO)
	root.get_node("Bus").toast.emit("+1 Uji")
	await process_frame
	ok(p.papan.visible and not ui.hud.toasts.get_child(-1).get_global_rect().intersects(p.papan.get_global_rect()), "pesan singkat tidak menutupi alasan")
	await _foto("taruh_merah")
	await _tombol(KEY_E)
	ok(S.bangunan.daftar().is_empty(), "E di tempat merah tidak menaruh apa pun")
	await _tombol(KEY_ESCAPE)
	ok(ui.kind == "bangun" and p.tata == null and p.frame.visible, "Esc kembali ke daftar, panel tidak tertutup")
	await _klik(p, "Pilih tempat sendiri")
	await process_frame
	await _tombol(KEY_E)
	ok(S.bangunan.daftar().size() == 1 and S.bangunan.daftar()[0].id == "aula", "Main Hall ditaruh dengan E")
	ok(p.tata == null, "sesudah batasnya habis kembali ke daftar")
	await _tab(p, "Antrean tukang (1)")
	await _foto("antrean")
	ok(p.rows.size() == 1 and p._kapan(1) == 1, "satu di antrean, selesai sehari")
	S.bangunan.harian(6)
	ok(S.bangunan.lv("aula") == 1, "Main Hall jadi")
	S.kas.masuk(3000, "cerita")
	ui.open("bangun", "asrama", "sekte")
	p = ui.panel
	await process_frame
	await _klik(p, "Pilih tempat sendiri")
	await process_frame
	for i in 60: await process_frame      # kamera sampai di bayangannya
	var di: Vector2 = p.tata.get_viewport().canvas_transform * p.tata._titik * 4.0
	await _tetikus(di)
	await _tetikus(di, MOUSE_BUTTON_LEFT)
	ok(S.bangunan.jumlah("asrama") == 0 and S.bangunan.daftar().size() == 2, "asrama ditaruh dengan klik kiri, dalam pengerjaan")
	if p.tata: await _tombol(KEY_ESCAPE)
	# ---------- bangunan yang ada ----------
	S.bangunan.harian(7)
	for i in 12: S.murid.masukkan(S.murid.buat({"tahap": 6 + i, "lahir": S.hari - 24 * 25}))
	S.kas.masuk(20000, "cerita")
	S.kas.simpan_barang("kayu", 60); S.kas.simpan_barang("batu", 40)
	ui.open("bangun", 1, "sekte")
	p = ui.panel
	ok(p.bagian == "punya" and p.rows[p.sel].id == 1, "arg nomor membuka bangunan itu")
	await _foto("naik")
	p.action.pressed.emit()
	ok(S.bangunan.satu(1).sisa > 0, "Main Hall dinaikkan")
	p._select(1)
	await _klik(p, "Pindahkan")
	await process_frame
	ok(p.tata != null and p.tata.no == 2, "mode memindah")
	await _tombol(KEY_RIGHT)
	await _foto("pindah")
	# yang dicari letak sah selain letak lama, lewat tombol panah seperti pemain
	for k in [KEY_LEFT, KEY_UP, KEY_RIGHT, KEY_DOWN]:
		for i in 12:
			if p.tata.cek.ok and p.tata.petak != Vector2i(S.bangunan.satu(2).x, S.bangunan.satu(2).y): break
			await _tombol(k)
	var tuju: Vector2i = p.tata.petak
	ok(p.tata.cek.ok, "ada letak baru yang sah %s" % p.tata.cek.why)
	await _tombol(KEY_E)
	ok(Vector2i(S.bangunan.satu(2).x, S.bangunan.satu(2).y) == tuju, "asrama dipindah ke %s" % tuju)
	p._select(1)
	await _klik(p, "Bongkar")
	ok(S.bangunan.daftar().size() == 2, "bongkar menunggu kepastian")
	await _foto("bongkar")
	await _klik(p, "Jangan")
	ok(S.bangunan.daftar().size() == 2 and p._bongkar == -1, "Jangan = tidak dibongkar")
	await _klik(p, "Bongkar")
	p.action.pressed.emit()
	ok(S.bangunan.daftar().size() == 1, "dibongkar sesudah yakin")
	# ---------- denah: bangun, naikkan semua, rapikan ----------
	S.kas.masuk(90000, "cerita")
	for k in ["kayu", "batu"]: S.kas.simpan_barang(k, 100)
	S.bangunan.harian(8); S.bangunan.harian(9)
	ui.open("bangun", "asrama", "sekte")
	p = ui.panel
	await process_frame
	await _foto("denah_baru")
	p.action.pressed.emit()
	await process_frame
	ok(p.tata == null and S.bangunan.daftar().size() == 2 and Vector2i(S.bangunan.daftar()[1].x, S.bangunan.daftar()[1].y) in S.bangunan.Denah.slot("asrama"), "Bangun langsung menaruh di denah")
	S.bangunan.harian(10); S.bangunan.harian(11)
	S.bangunan.satu(1).x += 12      # Main Hall tidak di tempatnya
	S.bangunan.pasang()
	ui.open("bangun", 1, "sekte")
	p = ui.panel
	await process_frame
	await _klik(p, "Naikkan semua yang bisa")
	await _foto("denah_naik")
	await _tekan(p, "jatah")
	await _klik(p, "Jangan")
	ok(S.bangunan.s.antre.is_empty(), "Jangan = tidak ada yang dinaikkan")
	await _klik(p, "Naikkan semua yang bisa")
	await _tekan(p, "jatah")
	ok(p.action.text == "Naikkan 1 bangunan", "asrama bisa dinaikkan: " + p.action.text)
	p.action.pressed.emit()
	ok(S.bangunan.s.antre.size() == 1 and p._rencana == "", "satu bangunan masuk antrean")
	await _klik(p, "Rapikan sekte")
	await _foto("denah_rapi")
	p.action.pressed.emit()
	ok(Vector2i(S.bangunan.satu(1).x, S.bangunan.satu(1).y) == S.bangunan.Denah.slot("aula")[0], "Main Hall kembali ke denah")
	await process_frame
	ok(p.alat.find_children("*", "Button", true, false)[1].disabled, "Rapikan mati bila sudah rapi")
	await _foto("denah_sudah")
	# ---------- sekte ramai ----------
	await _ramai(main)
	ui.open("sekte")
	await _foto("hub_ramai")
	S.kas.simpan_barang("batu", S.kas.ruang())
	var gd: Array = ui.panel.saran().filter(func(x: Dictionary) -> bool: return x.t.begins_with("Gudang hampir penuh"))
	ok(gd.size() == 1 and gd[0].arg is String and S.bangunan.boleh(gd[0].arg).why != "%s sudah sebanyak yang boleh" % S.bangunan.D.B.gudang[0] or gd and gd[0].arg is int, "gudang penuh: ada saran yang bisa dikerjakan %s" % [gd])
	S.kas.ambil_barang("batu", S.kas.gudang("batu") / 2)
	ui.open("bangun", null, "sekte")
	p = ui.panel
	await _tab(p, "Bangunanmu (%d)" % S.bangunan.daftar().size())
	var al: Dictionary = S.bangunan.daftar().filter(func(b: Dictionary) -> bool: return b.id == "alkimia")[0]
	p._select(p.rows.map(func(r: Dictionary) -> int: return r.id).find(al.no))
	await _foto("petugas")
	var isi: int = S.murid.petugas(al.no).size()
	await _tekan(p, "petugas_0")
	ok(S.murid.petugas(al.no).size() == isi - 1, "satu petugas dilepas")
	await _tekan(p, "petugas_1", false)
	ok(S.murid.petugas(al.no).size() == isi, "satu petugas ditambah")
	await _tab(p, "Bangun baru")
	for k in ["Agung", "Pertahanan"]:
		await _tab(p, k)
		await _foto("baru_" + k.to_lower())
	p._mulai("menara", -1)
	await _foto("taruh_ramai")
	p._selesai()
	# ---------- bengkel ----------
	ui.open("bengkel", null, "sekte")
	p = ui.panel
	await _foto("bengkel")
	await process_frame      # fokus awal baris pertama datang di akhir bingkai
	p._select(p.rows.map(func(r: Dictionary) -> String: return r.id).find("p_luka"))
	await _tekan(p, "n_2")
	await _tekan(p, "n_3")
	ok(p.n == 12, "jumlah 12, dapat %d" % p.n)
	await _foto("bengkel_kurang")
	p.action.pressed.emit()
	ok(S.bangunan.pesanan()[-1].id == "p_luka" and S.bangunan.pesanan()[-1].n == 12, "pesanan 12 masuk %s %s" % [S.bangunan.pesanan(), S.bangunan.boleh_pesan("p_luka", 12)])
	await _tab(p, "Tempa")
	await _foto("bengkel_tempa")
	S.bangunan.harian(S.hari + 1)
	await _tab(p, p.tab_pesan.text)
	await _foto("bengkel_pesanan")
	var banyak: int = S.bangunan.pesanan().size()
	p.action.pressed.emit()
	ok(S.bangunan.pesanan().size() == banyak - 1, "pesanan dibatalkan")
	# ---------- gudang ramai ----------
	ui.open("gudang", "laporan", "sekte")
	p = ui.panel
	await _foto("laporan")
	p._select(1)
	await _foto("laporan_sebab")
	await _tab(p, "Kas")
	await _foto("kas")
	await _tab(p, "Ambil barang")
	await _foto("ambil")
	# ---------- semua bangunan muat di rinciannya ----------
	ui.open("bangun")
	p = ui.panel
	for kel: String in p.KEL:
		p.kel = kel; p.bagian = "baru"; p.sel = 0; p._segar()
		for i in p.rows.size(): p._select(i); await _muat(p, "baru " + p.rows[i].id)
	p.bagian = "punya"; p._segar()
	for i in p.rows.size(): p._select(i); await _muat(p, "punya " + p.rows[i].name)
	ui.open("bengkel")
	p = ui.panel
	for j: String in p.JALUR:
		p.jalur = j; p._segar()
		for i in p.rows.size(): p._select(i); await _muat(p, "bengkel " + p.rows[i].id)
	GS.quest = GS.D.QUESTS.size(); GS.stage = GS.MAX_STAGE; GS.bendera["benua"] = true
	GS.inv = {}; GS.stones = 1_000_000
	ui.open("craft")
	p = ui.panel
	for i in p.rows.size(): p._select(i); await _muat(p, "kuali " + p.rows[i].id)
	p._select(p.rows.find_custom(func(r: Dictionary) -> bool: return r.id == "p_r26"))
	await _foto("kuali_p_r26")
	ok(S.periksa().is_empty(), "sekte tetap sehat %s" % [S.periksa()])
	print("LULUS" if gagal == 0 else "GAGAL %d" % gagal)
	quit(gagal)

func _muat(p: Control, apa: String) -> void:
	await process_frame
	var luas: float = p.frame.get_global_rect().end.y - 30.0
	var dasar: float = p.detail.get_global_rect().end.y
	if dasar > luas: ok(false, "%s melewati panel %d px" % [apa, dasar - luas])

func _ramai(main: Node) -> void:
	var B: RefCounted = S.bangunan
	var sp: Vector2i = W.tile(W.spawn)
	B.s.b.clear(); B.s.antre.clear()
	for m: Dictionary in S.murid.semua(): m.tugas = ""
	for b in [["aula",9],["istana",2],["pasar",7],["alkimia",7],["tempa",5],["tenun",4],["pustaka",7],["leluhur",6],["rumah_ketua",6],["asrama",7],["asrama",7],["asrama",7],["asrama",7],["asrama",7],["asrama",7],["asrama",7],["asrama",7],["meditasi",7],["arena",7],["sawah",6],["sawah",6],["kebun",5],["klinik",5],["gudang",7],["gudang",7],["barak",6],["aula_misi",4],["dermaga",3],["tembok",6]]:
		var uk: Array = B.D.B[b[0]][2]
		var ada := false
		for r in range(4, 80, 3):
			for k in r * 2:
				var q := sp + Vector2i(Vector2.from_angle(TAU * k / (r * 2) - PI / 2.0) * r) - Vector2i(uk[0] / 2, uk[1] / 2)
				if B.boleh_tempat(b[0], q).ok:
					B.s.b.append({"no": B.s.no, "id": b[0], "x": q.x, "y": q.y, "lv": b[1], "sisa": 0, "rusak": 0.0, "pindah": false}); B.s.no += 1
					ada = true; break
			if ada: break
		if not ada: print("     tidak muat: ", b[0])
	B._ubah()
	while S.murid.jumlah() < 300: S.murid.masukkan(S.murid.buat({"tahap": 5 + S.murid.jumlah() % 24, "lahir": S.hari - 24 * 25}))
	root.get_node("Bus").sekte_berubah.emit()
	for x in [["beras", 1500], ["kayu", 400], ["batu", 400], ["ore", 60], ["core", 6], ["herb", 100], ["lotus", 30], ["giok", 12], ["sutra", 40], ["kulit", 60], ["ped2", 8]]: S.kas.simpan_barang(x[0], x[1])
	S.kas.masuk(400000, "cerita")
	S.murid.isi_otomatis()
	for i in 26:
		S.hari += 1
		S.kas.masuk(3000 + 700 * (i % 5), "dagang")
		if i % 6 == 3: S.kas.masuk(6000, "karavan")
		for m in S.modul(): m.harian(S.hari)
		if S.murid.jumlah() < 300: S.murid.masukkan(S.murid.buat({"tahap": 9, "lahir": S.hari - 24 * 25}))
	S.kas.simpan_barang("core4", 1)
	B.pesan("ped2", 20); B.pesan("jub4", 3)
	S.perang.terap("ancam", {"faksi": "willow", "wilayah": "w63", "hari": 2, "daya": 0.8})
	W.tod = 0.42

func _ketik(c: String) -> void:
	var e := InputEventKey.new()
	e.pressed = true
	e.unicode = c.unicode_at(0)
	e.keycode = OS.find_keycode_from_string(c.to_upper()) if c != " " else KEY_SPACE
	e.physical_keycode = e.keycode
	root.push_input(e)
	await process_frame
func _tombol(k: Key) -> void:
	for t in [true, false]:
		var e := InputEventKey.new()
		e.pressed = t; e.keycode = k; e.physical_keycode = k
		root.push_input(e)
	await process_frame
func _tetikus(q: Vector2, tombol := MOUSE_BUTTON_NONE) -> void:
	for t in [true, false] if tombol else [true]:
		var e: InputEventMouse = InputEventMouseButton.new() if tombol else InputEventMouseMotion.new()
		if tombol: e.button_index = tombol; e.pressed = t
		e.position = root.get_final_transform() * q
		e.global_position = e.position
		root.push_input(e)
	await process_frame
func _tekan(p: Control, t: String, fokus := true) -> void:
	var b := p.body.find_child(t, true, false) as Button
	if b == null: ok(false, "tombol tidak ada: " + t); return
	await process_frame
	b = p.body.find_child(t, true, false)
	b.pressed.emit()
	await process_frame
	if fokus: ok(root.gui_get_focus_owner() == p.body.find_child(t, true, false), "fokus tetap di " + t)
func _klik(p: Control, t: String) -> void:
	for b: Button in p.find_children("*", "Button", true, false):
		if b.text == t and not b.disabled: b.pressed.emit(); await process_frame; return
	ok(false, "tombol tidak ada: " + t)
func _tab(p: Control, t: String) -> void:
	for b: Button in p.find_children("*", "Button", true, false): if b.text == t and b.toggle_mode: b.button_pressed = true; b.pressed.emit(); await process_frame; return
	ok(false, "tab tidak ada: " + t)
func _foto(t: String) -> void:
	if dir == "": return
	for i in 14: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [dir, t])
