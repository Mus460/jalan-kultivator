extends SceneTree
## Layar murid, misi, leluhur, keluarga: tombolnya benar-benar mengubah sekte, sekte kosong dan 300 murid tetap benar, dan tata letaknya utuh.
## Dengan jendela dan `-- --dir=C:/x [--ukuran=1600x900]` juga menyimpan gambar.
var gagal := 0
var dir := ""
var ui: Node
var S: Node
var GS: Node

func ok(c: bool, t: String) -> void:
	if not c: gagal += 1
	print("ok   " if c else "GAGAL ", t)

func _initialize() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--dir="): dir = a.substr(6)
	await process_frame
	GS = root.get_node("GS"); S = root.get_node("Sekte")
	GS.save_path = "user://save_uji_ui_murid.json"
	var main: Node = load("res://core/main.tscn").instantiate()
	root.add_child(main); current_scene = main
	await process_frame
	main.start("api", false)
	for i in 10: await process_frame
	ui = main.find_children("*", "CanvasLayer", true, false).filter(func(x: Node) -> bool: return x.get("PANEL_KINDS") != null)[0]
	ui.playing = true
	for a in OS.get_cmdline_user_args(): if a.begins_with("--ukuran="): DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED); DisplayServer.window_set_size(Vector2i(int(a.get_slice("=", 1).get_slice("x", 0)), int(a.get_slice("x", 1))))
	GS.stage = 32
	S.rng.seed = 7
	await _kosong()
	await _isi()
	await _murid()
	await _misi()
	await _leluhur()
	await _keluarga()
	await _ramai()
	for x: String in S.murid.periksa() + S.keluarga.periksa() + S.kas.periksa(): ok(false, x)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(GS.save_path))
	print("LULUS" if gagal == 0 else "GAGAL %d" % gagal)
	quit(mini(gagal, 1))

# ---------- keadaan ----------
func _kosong() -> void:
	S.hari = 3
	for t in [["murid", null], ["murid", "gerbang"], ["misi", null], ["leluhur", null], ["keluarga", null]]:
		ui.open(t[0], t[1])
		await _foto("kosong_%s%s" % [t[0], "_gerbang" if t[1] else ""])
	S.berdiri = true
	ui.open("murid", "gerbang")
	await _foto("kosong_berdiri")

func _isi() -> void:
	S.hari = 130
	var no := 1
	for b in [["aula", 3], ["asrama", 3], ["sawah", 2], ["kebun", 1], ["dapur", 1], ["gudang", 5], ["aula_misi", 1], ["klinik", 1], ["leluhur", 1], ["rumah_ketua", 2], ["sekolah", 1], ["pasar", 1]]:
		S.bangunan.s.b.append({"no": no, "id": b[0], "x": no * 10, "y": 10, "lv": b[1], "sisa": 0, "rusak": 0.0, "pindah": false}); no += 1
	S.bangunan.s.no = no
	Bus_ubah()
	for t in ["xiaoman", "heshi", "yuze", "qian7"]: S.murid.terap("murid_tokoh", t)
	for i in 10: S.murid.masukkan(S.murid.buat({"tahap": 4 + i * 2, "lahir": S.hari - 24 * (19 + i * 5)}))
	S.murid.masukkan(S.murid.buat({"nama": "Shangguan Changfeng", "tahap": 11, "lahir": S.hari - 24 * 16, "asal": "gembala"}))
	var m: Dictionary = S.murid.semua()[6]
	m.setia = 12.0; m.luka = 4; m.sehat = 0.4
	for i in 14: S.murid._kejadian_kecil()
	for a in ["bangsawan", "sepuh", "petani", "penyanyi"]: S.murid._calon_baru({"asal": a}, 3)
	S.kas.masuk(8000, "cerita")
	for x in [["teh", 20], ["ped2", 2], ["jub1", 3], ["jim1", 1], ["p_latih", 2], ["p_luka", 2], ["p_akar", 1], ["cincin", 1], ["benih_jiwa", 1]]: S.kas.simpan_barang(x[0], x[1])
	Bus_ubah()
	await process_frame

# ---------- murid ----------
func _murid() -> void:
	ui.open("murid")
	await _foto("murid")
	var p: Control = ui.panel
	ok(p.rows.size() == 15, "15 murid tampil, dapat %d" % p.rows.size())
	var u: RefCounted = S.murid
	var no: int = p.rows[0].id
	await _tekan(p, "r_tugas")
	await _foto("murid_tugas")
	await _tekan(p, "t_ikut", false)
	ok(u.satu(no).tugas == "ikut", "murid ikut")
	await _tekan(p, "t_b3", false)
	ok(u.satu(no).tugas == "b:3", "murid ke sawah")
	await _tekan(p, "r_barang")
	await _foto("murid_barang")
	await _tekan(p, "g_ped2", false)
	ok(u.satu(no).alat.senjata == "ped2" and S.kas.gudang("ped2") == 1, "pedang dipasang")
	await _tekan(p, "g_teh", false)
	ok(u.satu(no).hadiah == S.hari, "teh diterima")
	await _tekan(p, "r_riwayat")
	await _foto("murid_riwayat")
	await _tekan(p, "r_diri")
	var luar: Dictionary = u.semua()[4]
	luar.jasa = 9
	p._segar("", luar.no)
	ok(p.action.disabled and _ada(p, "kumpulkan jasa 1 lagi"), "alasan belum bisa naik pangkat terlihat")
	luar.jasa = 10; luar.tahap = 6
	p._segar("", luar.no)
	await _tekan(p, "angkat", false)
	ok(luar.pangkat == "dalam", "naik pangkat")
	_cermin_promosi(p)
	await _tekan(p, "sakit")
	ok(p.rows.size() == 1 and p.rows[0].id == u.semua()[6].no, "saringan terluka")
	await _foto("murid_sakit")
	ok(not p.scroll.get_v_scroll_bar().visible, "satu baris tidak butuh batang gulir")
	var jumlah: int = u.jumlah()
	await _tekan(p, "lepas", false)
	await _foto("murid_lepas")
	ok(root.gui_get_focus_owner().name == "batal", "fokus awal di Tidak jadi")
	await _tekan(p, "ya", false)
	ok(u.jumlah() == jumlah - 1, "murid dilepas")
	await _tekan(p, "semua")
	var kurang: int = p._butuh_petugas()
	p.auto_.pressed.emit()
	ok(kurang > 0 and p._butuh_petugas() < kurang, "isi otomatis: kurang %d jadi %d" % [kurang, p._butuh_petugas()])
	await _tekan(p, "gerbang", false)
	await _foto("gerbang")
	jumlah = u.jumlah()
	p.action.pressed.emit()
	await process_frame
	ok(u.jumlah() == jumlah + 1 and p.rows.size() == 3, "calon diterima")
	await _tekan(p, "tolak", false)
	ok(p.rows.size() == 2 or u.calon().any(func(m: Dictionary) -> bool: return m.has("lutut")), "calon ditolak")
	await _jangkau("murid")

## Alasan di layar harus sama dengan keputusan modul untuk setiap orang.
func _cermin_promosi(p: Control) -> void:
	for m: Dictionary in S.murid.semua().duplicate():
		var layar: bool = S.murid.boleh_promosi(m.no).ok and m.pangkat != "wakil"
		var pangkat: String = m.pangkat
		var asli: bool = S.murid.promosikan(m.no).ok
		if asli: m.pangkat = pangkat
		if layar != asli: ok(false, "alasan promosi berbeda: " + m.nama)

# ---------- misi ----------
func _misi() -> void:
	ui.open("misi")
	var p: Control = ui.panel
	ok(p.action.disabled, "belum memilih orang: tidak bisa berangkat")
	await _foto("misi")
	await _tekan(p, "pilihkan")
	ok(p._regu.size() >= S.murid._di_papan(p.rows[p.sel].id).min and not p.action.disabled, "regu terpilih otomatis")
	var orang: int = p._regu[0]
	await _tekan(p, "o_%d" % orang)
	ok(not orang in p._regu, "orang bisa dikeluarkan dari regu")
	await _tekan(p, "o_%d" % orang)
	await _foto("misi_regu")
	p.action.pressed.emit()
	await process_frame
	ok(S.murid.misi_jalan().size() == 1 and S.murid.satu(orang).tugas.begins_with("misi:") and p.bagian == "jalan", "regu berangkat")
	await _foto("misi_jalan")
	await _tekan(p, "lihat%d" % orang, false)
	ok(ui.kind == "murid" and ui.panel.rows[ui.panel.sel].id == orang, "buka murid dari regu")
	await _foto("murid_jauh")
	ui.close()
	ok(ui.kind == "misi", "Esc kembali ke misi")
	S.murid.misi_jalan()[0].peluang = 1.0
	S.murid._pulang_misi(S.murid.misi_jalan()[0])
	S.murid.s.jalan.clear()
	await _tekan(ui.panel, "hasil", false)
	ok(ui.panel.rows.size() == 1, "hasil misi tercatat")
	await _foto("misi_hasil")
	await _tekan(ui.panel, "papan", false)
	await _jangkau("misi")

# ---------- leluhur ----------
func _leluhur() -> void:
	for i in 20:
		var n: int = S.murid.masukkan(S.murid.buat({"tahap": 5 + i}))
		for k in 3: S.murid.tulis(n, S.murid.Data.KEJADIAN[(i + k) % 14][0].format({"t": "He Shi"}))
		S.murid.gugur(n, ["dalam misi \"Ayam Hilang\" di Mistfall", "menahan gerbang timur supaya yang lain sempat masuk"][i % 2])
	ui.open("leluhur")
	await _foto("leluhur")
	var p: Control = ui.panel
	ok(p.rak.get_child(0).get_child_count() == 6 and _ada(p, p.mati[0].nama), "yang terbaru di depan")
	await _tekan(p, "h1", false)
	ok(p.rak.get_child(0).get_child_count() == 2, "halaman kedua berisi 2 nama")
	await _tekan(p, "h-1", false)
	await _jangkau("leluhur")

# ---------- keluarga ----------
func _keluarga() -> void:
	var k: RefCounted = S.keluarga
	GS.pasangan = "laras"; GS.hati.laras = 7
	ui.open("keluarga")
	var p: Control = ui.panel
	await _tekan(p, "jalan", false)
	ok(GS.hati.laras == 8 and _ada(p, "lentera"), "kencan menampilkan ceritanya")
	await _foto("keluarga_kencan")
	await _tekan(p, "lamar", false)
	ok(k.menikah() and ui.kind == "talk", "lamaran diterima dan adegannya diputar")
	ui.open("keluarga", "rumah")
	p = ui.panel
	await _foto("keluarga_rumah")
	await _tekan(p, "tanam", false)
	ok(k.anak().size() == 1 and _ada(p, "Kuncupnya kecil sekali"), "Soul Lotus ditanam")
	await _tekan(p, "adopsi", false)
	ok(k.anak().size() == 2, "anak diangkat")
	await _foto("keluarga_adopsi")
	ui.open("keluarga", k.anak()[0].no)
	p = ui.panel
	await _foto("keluarga_benih")
	await _tekan(p, "asuh_siram", false)
	ok(_ada(p, "embun pagi"), "benih disiram")
	var a: Dictionary = k.anak()[1]
	ui.open("keluarga", a.no)
	p = ui.panel
	await _tekan(p, "asuh_dongeng", false)
	ok(a.asuh == S.hari and _ada(p, "bebek"), "dongeng dibacakan")
	await _foto("keluarga_anak")
	var e := p.body.find_child("nama", true, false) as LineEdit
	e.grab_focus(); e.select_all()
	for c in "Bam Lim":      # B, M, L adalah tombol pintas; huruf pertama menimpa pilihan
		var ev := InputEventKey.new()
		ev.unicode = c.unicode_at(0); ev.keycode = c.to_upper().unicode_at(0) as Key; ev.physical_keycode = ev.keycode; ev.pressed = true
		root.push_input(ev)
	ok(ui.kind == "keluarga" and e.text == "Bam Lim", "mengetik nama: %s" % e.text)
	p.body.find_child("ganti", true, false).pressed.emit()
	ok(a.nama == "Bam Lim", "nama diganti")
	for t in [[15, "remaja"], [19, "dewasa"]]:
		a.lahir = S.hari - 24 * t[0]; a.tahap_umur = t[1]; a.asuh = 0
		ui.open("keluarga", a.no)
		await _foto("keluarga_" + t[1])
	p = ui.panel
	await _tekan(p, "jadi", false)
	await _foto("keluarga_jadi")
	ok(_ada(p, "gugur"), "peringatan sebelum jadi murid")
	await _tekan(p, "ya", false)
	ok(a.murid > 0, "anak jadi murid")
	k.anak()[0].lahir = S.hari - 10; k.anak()[0].tahap_umur = "bayi"
	ui.open("keluarga", k.anak()[0].no)
	await _foto("keluarga_bayi")
	ui.open("keluarga", "laras")
	await _foto("keluarga_nikah")
	await _jangkau("keluarga")

# ---------- 300 murid ----------
func _ramai() -> void:
	S.murid.semua()[2].pangkat = "inti"
	for i in 300 - S.murid.jumlah(): S.murid._masuk(S.murid.buat({"tahap": i % 60, "lahir": S.hari - 24 * (18 + i % 60), "pangkat": ["luar", "luar", "dalam", "inti", "luar"][i % 5]}), "Bergabung dengan sekte.")
	Bus_ubah()
	ui.close()
	await process_frame
	var t := Time.get_ticks_usec()
	ui.open("murid")
	var buka := (Time.get_ticks_usec() - t) / 1000.0
	var p: Control = ui.panel
	await process_frame
	t = Time.get_ticks_usec()
	p._select(3)
	print("     300 murid: buka %.1f ms, pindah baris %.1f ms" % [buka, (Time.get_ticks_usec() - t) / 1000.0])
	ok(buka < 250.0 and p.rows.size() == 25, "300 murid dibagi halaman")
	await _foto("ramai")
	var satu: int = p.rows[0].id
	await _tekan(p, "h1")
	ok(p.rows[0].id != satu and p.hal == 1, "halaman berikutnya")
	for i in 5: await _tekan(p, "urut")
	await _foto("ramai_urut")
	ui.open("murid", S.murid.semua()[-1].no)
	ok(ui.panel.rows[ui.panel.sel].id == S.murid.semua()[-1].no, "langsung ke satu murid")
	ui.open("misi")
	await _foto("ramai_misi")

# ---------- alat uji ----------
func Bus_ubah() -> void: root.get_node("Bus").sekte_berubah.emit()

func _tekan(p: Control, t: String, tetap := true) -> void:
	var b := p.body.find_child(t, true, false) as Button
	if b == null: return ok(false, "tombol tidak ada: " + t)
	if b.disabled: return ok(false, "tombol mati: " + t)
	if b.toggle_mode: b.button_pressed = true
	b.pressed.emit()
	await process_frame
	await process_frame
	if tetap: ok(root.gui_get_focus_owner() == p.body.find_child(t, true, false), "fokus tetap di " + t)
	elif ui.panel and ui.kind != "talk": ok(root.gui_get_focus_owner() != null, "fokus tidak hilang sesudah " + t)

func _ada(p: Control, t: String) -> bool: return p.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text.contains(t))

func _foto(t: String) -> void:
	for i in 3: await process_frame
	_periksa(ui.panel.frame, t)
	if dir == "": return
	for x: Node in ui.hud.toasts.get_children(): x.queue_free()      # kabar dari penyiapan uji menutupi tombol bawah
	for i in 10: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [dir, t])

## Teks terpotong, isi keluar dari induknya, atau keluar bingkai.
func _periksa(c: Control, t: String) -> void:
	if not c.is_visible_in_tree(): return
	var p := c.get_parent() as Control
	if c is Label and c.text != "":
		if c.autowrap_mode == TextServer.AUTOWRAP_OFF:
			var w: float = c.get_theme_font("font").get_multiline_string_size(c.text, HORIZONTAL_ALIGNMENT_LEFT, -1, c.get_theme_font_size("font_size")).x
			if w > c.size.x + 1.0: ok(false, "%s: '%s' butuh %d px, dapat %d" % [t, c.text, w, c.size.x])
		elif c.get_line_count() * c.get_line_height() > c.size.y + 2.0: ok(false, "%s: '%s' terpotong" % [t, c.text])
	if c != ui.panel.frame and not p is ScrollContainer and not p.get_parent() is ScrollContainer and not p.get_global_rect().grow(4.0).encloses(c.get_global_rect()):
		ok(false, "%s: %s %s keluar dari induknya %s" % [t, c.get_class(), c.get_global_rect(), p.get_global_rect()])
	for k in c.get_children(): if k is Control: _periksa(k, t)

## Semua tombol hidup di layar yang sedang terbuka terjangkau panah dari fokus sekarang.
func _jangkau(t: String) -> void:
	for i in 3: await process_frame
	var lihat := {}
	var antre: Array = [str(root.gui_get_focus_owner().get_path())]
	while antre:
		var at: String = antre.pop_back()
		var c := root.get_node_or_null(at) as Control
		if lihat.has(at) or c == null: continue
		lihat[at] = true
		c.grab_focus()
		await process_frame
		for s in 4:
			var n := c.find_valid_focus_neighbor(s) if is_instance_valid(c) and c.is_inside_tree() else null
			# baris lain mengganti rincian, jadi yang diperiksa hanya rincian baris ini
			if n and n.get_parent() != ui.panel.list: antre.append(str(n.get_path()))
	for b: Button in ui.panel.find_children("*", "Button", true, false):
		if b.name != "" and not b.name.begins_with("@") and b.is_visible_in_tree() and not b.disabled and not lihat.has(str(b.get_path())): ok(false, "%s: tombol %s tidak terjangkau panah" % [t, b.name])
	ok(true, "%s: %d tempat terjangkau panah" % [t, lihat.size()])
