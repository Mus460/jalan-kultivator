extends SceneTree
## Layar benua, faksi, perang, samar, dewa: tombolnya mengubah permainan, isinya muat, dan aman saat sekte masih kosong.
## Dengan jendela dan `-- --dir=C:/x` juga menyimpan gambar. --hanya=<layar> membatasi.
var gagal := 0
var dir := ""
var hanya := ""
var tag := ""
var ui: Node
var S: Node
var GS: Node
func ok(c: bool, t: String) -> void:
	if not c: gagal += 1
	print("ok   " if c else "GAGAL ", t)

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dir="): dir = a.substr(6)
		if a.begins_with("--hanya="): hanya = a.substr(8)
	await process_frame
	GS = root.get_node("GS"); S = root.get_node("Sekte")
	GS.save_path = "user://save_uji_ui_dunia.json"
	var main: Node = load("res://core/main.tscn").instantiate()
	root.add_child(main); current_scene = main
	await process_frame
	main.start("api", false)
	GS.stage = 32
	GS.bendera["benua"] = true
	ui = main.find_children("*", "CanvasLayer", true, false).filter(func(x: Node) -> bool: return x.get("PANEL_KINDS") != null)[0]
	ui.playing = true
	for i in 5: await process_frame
	tag = "belum"
	for l in ["benua", "faksi", "perang", "samar", "dewa"]: await _jelajah(l)
	S.berdiri = true
	S.hari = 30
	_ubah()
	tag = "kosong"
	for l in ["benua", "faksi", "perang", "samar", "dewa"]: await _jelajah(l)
	_besar()
	tag = "besar"
	for l in ["benua", "faksi", "perang", "samar", "dewa"]: await _jelajah(l)
	if hanya in ["", "benua"]: await _benua()
	if hanya in ["", "perang"]: await _perang()
	if hanya in ["", "faksi"]: await _faksi()
	if hanya in ["", "samar"]: await _samar()
	if hanya in ["", "dewa"]: await _dewa()
	ok(S.periksa().is_empty(), "keadaan sekte utuh %s" % [S.periksa()])
	print("LULUS" if gagal == 0 else "GAGAL %d" % gagal)
	quit(gagal)

func _ubah() -> void: root.get_node("Bus").sekte_berubah.emit()

## Sekte besar: 300 murid, delapan daerah, perang, sekutu.
func _besar() -> void:
	var no := 1
	for b in [["aula", 8], ["barak", 5], ["menara", 4], ["asrama", 8], ["asrama", 8], ["asrama", 8], ["asrama", 8], ["asrama", 8], ["asrama", 8], ["asrama", 8], ["gudang", 5], ["paviliun_tamu", 2]]:
		S.bangunan.s.b.append({"no": no, "id": b[0], "x": no * 10, "y": 10, "lv": b[1], "sisa": 0, "rusak": 0.0, "pindah": false}); no += 1
	S.bangunan.s.no = no
	_ubah()
	for i in 300: S.murid.masukkan(S.murid.buat({"tahap": i % 34, "lahir": S.hari - 24 * 25}))
	for i in S.murid.kebutuhan(2): S.murid.beri_tugas(S.murid.semua()[200 + i].no, "b:2")
	for w in ["w73", "w83", "w82", "w81", "w74", "w52", "w51", "w41"]: S.wilayah.ganti_pemilik(w, "kita", "cerita")
	S.kas.masuk(90000, "cerita")
	for x in [["kayu", 300], ["batu", 400], ["panji", 2]]: S.kas.simpan_barang(x[0], x[1])
	S.perang.tambah(110)
	S.samar.ubah_nama(140, "cerita", "awan")
	S.faksi.terap("status", {"willow": "perang", "redkite": "bawahan", "ninecrane": "sekutu", "ledger": "dagang", "stonefrog": "runtuh"})
	S.wilayah.tempatkan("w73", 30, S.murid.semua().slice(280, 290).map(func(m: Dictionary) -> int: return m.no))
	S.wilayah.s.w.w82.resah = 71.0
	S.perang.terap("ancam", {"faksi": "willow", "wilayah": "w63", "hari": 2, "daya": 0.9})
	S.perang.terap("ancam", {"faksi": "", "wilayah": "w74", "hari": 3, "daya": 1.4})
	for i in 10: S.perang.s.usai.append({"no": 900 + i, "wilayah": "w53", "menyerang": i % 2 == 0, "faksi": "willow", "hari": 12 + i, "peluang": 0.4, "gugur": S.murid.semua().slice(0, i * 2).map(func(m: Dictionary) -> int: return m.no), "luka": [], "menang": i % 3 != 0, "sisa_kita": 20, "sisa_lawan": 8})
	_ubah()

## Buka layar, lalu pilih tiap baris atau daerah sambil memeriksa tata letaknya.
func _jelajah(l: String) -> void:
	if hanya != "" and hanya != l: return
	ui.open(l)
	await process_frame
	await process_frame
	var p: Control = ui.panel
	ok(root.gui_get_focus_owner() != null, "%s %s punya fokus awal" % [tag, l])
	await _foto(l)
	if l == "benua":
		for w: String in p.Wil.W:
			p._ganti(w, "daerah")
			var milik: bool = S.wilayah.pemilik(w) == "kita" and w != "w63"
			for b: String in ["daerah", "pajak", "bangun", "jaga"] if milik else ["daerah"]:
				p._ganti(w, b)
				await _muat("%s %s" % [w, b])
		return
	var bagian: Array = {"perang": ["serang", "ancaman", "prajurit", "laporan"], "faksi": ["tawaran", "kenalan"], "samar": ["topeng", "nama"]}.get(l, [""])
	for b: String in bagian:
		if b != "": p.bagian = b; p.sel = 0; p._segar()
		for i in p.rows.size():
			p._select(i)
			if l == "faksi" and b == "tawaran":
				for j: String in p.TAWAR: p.jenis = j; p._select(i); await _muat("faksi %s %s" % [p.rows[i].id, j])
			else: await _muat("%s %s %s" % [l, b, p.rows[i].id])

func _muat(t: String) -> void:
	await process_frame
	await process_frame
	var luar: Rect2 = ui.panel.frame.get_global_rect()
	for c: Control in ui.panel.frame.find_children("*", "Control", true, false):
		if not c.is_visible_in_tree(): continue
		if c is Label and c.text != "" and c.autowrap_mode == TextServer.AUTOWRAP_OFF:
			var lebar: float = c.get_theme_font("font").get_string_size(c.text, HORIZONTAL_ALIGNMENT_LEFT, -1, c.get_theme_font_size("font_size")).x
			var induk := c.get_parent_control().get_global_rect()
			if lebar > c.size.x + 1.0: ok(false, "%s %s: terpotong '%s' %d > %d" % [tag, t, c.text, lebar, c.size.x])
			elif ui.panel.list and ui.panel.list.is_ancestor_of(c) and c.get_global_rect().end.x > ui.panel.list.get_global_rect().end.x: ok(false, "%s %s: keluar dari baris '%s'" % [tag, t, c.text])
			elif c.get_global_rect().end.x > induk.end.x + 2.0: ok(false, "%s %s: keluar '%s'" % [tag, t, c.text])
		if c == ui.panel.detail and c.get_global_rect().end.y > luar.end.y - 20.0: ok(false, "%s %s: rincian keluar bingkai %d > %d" % [tag, t, c.get_global_rect().end.y, luar.end.y])
		if c == ui.panel.detail and c.get_global_rect().end.x > luar.end.x - 20.0: ok(false, "%s %s: rincian terlalu lebar" % [tag, t])

func _tekan(t: String, fokus := true) -> void:
	var b := ui.panel.body.find_child(t, true, false) as Button
	if b == null or b.disabled: ok(false, "tombol tidak ada atau mati: " + t); return
	b.pressed.emit()
	await process_frame
	if fokus: ok(root.gui_get_focus_owner() == ui.panel.body.find_child(t, true, false), "fokus tetap di " + t)
func _papan(a: String) -> void:
	for x in [true, false]:
		var e := InputEventAction.new()
		e.action = a; e.pressed = x
		Input.parse_input_event(e)
		await process_frame
	await process_frame
func _baris(id: Variant) -> void:
	for i in ui.panel.rows.size(): if str(ui.panel.rows[i].id) == str(id): ui.panel.list.get_child(i).grab_focus()
	await process_frame
func _kerjakan() -> void:
	var b: Button = ui.panel.action
	ok(b != null and not b.disabled, "tombol utama menyala: " + (b.text if b else "?"))
	if b and not b.disabled: b.pressed.emit()
	await process_frame

func _benua() -> void:
	ui.open("benua", "w73")
	await process_frame
	await process_frame
	var p: Control = ui.panel
	await _papan("ui_right")
	ok(p.di == "w83", "panah memindahkan pilihan, dapat " + p.di)
	await _papan("ui_left")
	await _papan("ui_accept")
	ok(root.gui_get_focus_owner().name == "t_daerah", "E masuk ke rincian")
	await _foto("daerah_kita")
	await _tekan("t_pajak")
	await _foto("pajak")
	await _tekan("pajak_2")
	ok(S.wilayah.info("w73").pajak == 2, "pajak jadi berat")
	await _tekan("t_bangun")
	await _foto("bangun")
	await _tekan("naik_benteng", false)
	ok(S.wilayah.info("w73").kerja.get("jenis", "") == "benteng", "benteng mulai dibangun")
	await _tekan("t_jaga")
	ok(p.regu.size() == 10 and p.n == 30, "penjaga yang ada terbaca")
	await _tekan("n_3")
	await _tekan("regu_1")
	await _tekan("hal_1")
	await _foto("jaga")
	var cadangan: int = S.perang.prajurit()
	await _kerjakan()
	var g: Dictionary = S.wilayah.info("w73").garnisun
	ok(g.prajurit == 40 and g.murid.size() == 9 and S.perang.prajurit() == cadangan - 10, "penjaga berubah %d dan %d" % [g.prajurit, g.murid.size()])
	p._ganti("w53", "daerah")
	await _foto("daerah_musuh")
	p.mode = "hubungan"; p._segar()
	await _foto("hubungan")
	await _kerjakan()
	ok(ui.kind == "perang" and ui.panel.rows[ui.panel.sel].id == "w53", "langsung ke susunan serangan")
	ui.close()
	ok(ui.kind == "benua" and ui.panel.di == "w53", "kembali ke daerah yang sama")

func _perang() -> void:
	ui.open("perang", "w53")
	await process_frame
	await process_frame
	var p: Control = ui.panel
	for t in ["n_4", "n_0", "regu_3", "hal_1"]: await _tekan(t)
	await _tekan("m_%d" % p._siap(func(m: Dictionary) -> bool: return S.murid.boleh_tempur(m) and not m.tugas.begins_with("garnisun:"))[7].m.no)
	ok(p.regu.size() == 9, "satu murid dicopot, sisa %d" % p.regu.size())
	await _foto("serang")
	var kas: int = S.kas.isi()
	var rumah: int = S.perang.prajurit()
	var kirim: int = p.n
	await _kerjakan()
	var j: Array = S.perang.jalan().filter(func(x: Dictionary) -> bool: return x.menyerang)
	ok(j.size() == 1 and j[0].kita.murid.size() == 9 and S.perang.prajurit() == rumah - kirim and S.kas.isi() == kas - kirim * 4 - 180, "pasukan berangkat")
	ok(p.bagian == "ancaman", "pindah ke daftar yang berjalan")
	await _foto("ancaman")
	p._ke("prajurit")
	await process_frame
	await _tekan("n_3")
	await _foto("prajurit")
	rumah = S.perang.prajurit()
	kirim = p.n
	await _kerjakan()
	ok(S.perang.prajurit() == rumah + kirim, "rekrut %d" % kirim)
	p._ke("laporan")
	await _foto("laporan")

func _faksi() -> void:
	S.faksi.terap("hubungan", {"ninecrane": 40, "ledger": 30})
	S.faksi.s.f.ninecrane.sejak = 5
	S.wilayah.ganti_pemilik("w41", "", "cerita"); S.wilayah.ganti_pemilik("w51", "", "cerita")
	S.kas.masuk(60000, "cerita")
	ui.open("faksi", "ledger")
	await process_frame
	await process_frame
	var p: Control = ui.panel
	await _tekan("j_hadiah", false)
	var hub: int = S.faksi.hubungan("ledger")
	await _kerjakan()
	ok(S.faksi.hubungan("ledger") > hub, "hadiah diterima")
	await _foto("faksi_hadiah")
	await _tekan("t_kenalan")
	await _foto("faksi_kenalan")
	await _tekan("t_tawaran")
	await _baris("mudlotus")
	await _tekan("j_perang", false)
	await _kerjakan()
	ok(S.faksi.status("mudlotus") != "perang", "perang perlu ditekan dua kali")
	await _foto("faksi_perang")
	await _kerjakan()
	ok(S.faksi.status("mudlotus") == "perang" and p.rows[p.sel].id == "mudlotus", "perang dinyatakan, pilihan tetap")
	await _baris("ninecrane")
	S.bangunan.s.b[0].lv = 1      # Main Hall kecil: melebur melampaui batas dan harus diperingatkan
	_ubah()
	p._pilih_tawaran("lebur")
	ok("melebihi batas" in p._akibat("ninecrane", S.faksi.info("ninecrane")) and p.action.disabled, "lebur yang kebanyakan daerah diperingatkan dan ditolak")
	await _foto("faksi_lebur")
	S.bangunan.s.b[0].lv = 8
	_ubah()
	p._segar()
	ok(not p.action.disabled, "lebur boleh lagi")
	await _kerjakan()
	await _kerjakan()
	ok(S.faksi.status("ninecrane") in ["lebur", "sekutu"] and p.jawab != "" or S.faksi.status("ninecrane") == "lebur", "lebur dijawab: " + S.faksi.status("ninecrane"))
	await _foto("faksi_melebur")

func _samar() -> void:
	S.wilayah.s.w.w73.pajak = 1
	GS.peta = "w73"
	ui.open("samar")
	await process_frame
	await process_frame
	var p: Control = ui.panel
	await _baris("pengemis")
	await _kerjakan()
	ok(S.samar.s.topeng == "pengemis", "topeng dipakai")
	S.samar.s.kisah = {}
	S.samar.diremehkan("batu_uji")
	p._segar()
	await _foto("samar_diremehkan")
	var nama: int = S.samar.nama_baik()
	await _kerjakan()
	for i in 40: await process_frame
	await _foto("samar_adegan1")
	root.gui_get_focus_owner().pressed.emit()
	for i in 8: await process_frame
	await _foto("samar_adegan2")
	await create_timer(1.8, true).timeout
	await _foto("samar_adegan3")
	ok(S.samar.nama_baik() > nama and S.samar.topeng().is_empty(), "topeng dibuka, nama baik naik")
	root.gui_get_focus_owner().pressed.emit()
	await process_frame
	ok(p.frame.visible, "panel kembali")
	await _baris("kuli")
	ok(p.action.disabled, "wajah masih diingat orang")
	await _foto("samar_ditolak")
	p.bagian = "nama"; p.sel = 5; p._segar()
	await _foto("samar_nama")
	GS.peta = "w63"

func _dewa() -> void:
	GS.stage = 74
	S.bangunan.s.b.append({"no": S.bangunan.s.no, "id": "kuil_dewa", "x": 0, "y": 40, "lv": 4, "sisa": 0, "rusak": 0.0, "pindah": false})
	S.bangunan.s.no += 1
	_ubah()
	S.dewa.terap("iman", 900)
	S.dewa.s.pengikut = 640
	tag = "dewa"
	await _jelajah("dewa")
	await _baris("tanda")
	await _tekan("di_1")
	await _foto("dewa_tanda")
	await _baris("hujan")
	await _foto("dewa_hujan")
	var beras: int = S.kas.gudang("beras")
	await _kerjakan()
	ok(S.kas.gudang("beras") > beras and S.dewa.iman() < 900, "hujan turun")
	await _baris("hujan")
	ok(ui.panel.action.disabled, "mukjizat punya jeda")

func _foto(t: String) -> void:
	if dir == "" or tag == "belum" and t != "perang": return
	for i in 12: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s_%s.png" % [dir, tag, t])
