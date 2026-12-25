extends SceneTree
## Layar Pengurus: semua bagian, tiap jenis setelan, racikan, usulan, aturan, laporan, dan tidak ada teks yang keluar layar.
## ./run.sh headless -s res://tests/uji_ui_pengurus.gd ; dengan `win` dan `-- --dir=C:/x [--ukuran=1920x1200]` juga menyimpan gambar.
const TIRUAN := """extends "res://logic/sekte/urus/bidang.gd"
const NAMA := "Kuil"
const IKON := "b_s_kuil"
const KET := "Bidang tiruan untuk uji layar."
const KHUSUS := {"n": "Sikap per daerah", "b": 0, "p": [[0, "Ikut umum"], [1, "Jaga ketat"], [2, "Biarkan"]]}
const SETEL := [
	{"id": "banyak", "n": "Banyaknya", "t": "Sekian sehari, tidak lebih dari sekian.", "j": "angka", "b": 10, "min": 0, "maks": 100, "l": 5},
	{"id": "cara", "n": "Caranya", "t": "Cara yang dipakai.", "j": "pilih", "b": "a", "p": [["a", "Pelan dan hati-hati"], ["b", "Biasa saja"], ["c", "Secepat mungkin"], ["d", "Tergantung isi gudang"]]},
	{"id": "boleh", "n": "Boleh malam hari", "t": "Tetap bekerja sesudah gelap.", "j": "ya", "b": false},
]
func sasaran() -> Array: return range(45).map(func(i: int) -> Dictionary: return {"id": "x%d" % i, "nama": "Daerah %d" % i, "ket": "Penjaga %d orang" % i})
func boleh(a: Dictionary) -> Dictionary: return {"ok": a.j == "ya", "why": "" if a.j == "ya" else "Gudang tidak punya cukup kayu untuk pekerjaan sebesar ini"}
func lakukan(a: Dictionary) -> Dictionary:
	Sekte.kas.bayar(a.n, "cerita")
	return {"ok": true, "why": ""}
"""
var gagal := 0
var dir := ""
var ui: Node
var S: Node
var P: RefCounted

func ok(c: bool, t: String) -> void:
	if not c: gagal += 1
	print("ok   " if c else "GAGAL ", t)

func _initialize() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--dir="): dir = a.substr(6)
	await process_frame
	var GS := root.get_node("GS")
	var W := root.get_node("World")
	S = root.get_node("Sekte"); P = S.pengurus
	GS.save_path = "user://save_uji_ui_pengurus.json"
	var main: Node = load("res://core/main.tscn").instantiate()
	root.add_child(main); current_scene = main
	await process_frame
	main.start("api", false)
	GS.stage = 32
	GS.bendera["benua"] = true
	S.set_process(false)
	S.berdiri = true
	S.hari = 12; W.day = 12; W.tod = 0.42
	main.pergi("w63")
	for i in 20: await process_frame
	ui = main.find_children("*", "CanvasLayer", true, false).filter(func(x: Node) -> bool: return x.get("PANEL_KINDS") != null)[0]
	ui.playing = true
	var ukuran := Vector2i(1920, 1200)
	for a in OS.get_cmdline_user_args(): if a.begins_with("--ukuran="): ukuran = Vector2i(int(a.get_slice("=", 1).get_slice("x", 0)), int(a.get_slice("x", 1)))
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = ukuran
	for i in 40: S.murid.masukkan(S.murid.buat({"tahap": 6 + i % 9, "lahir": S.hari - 24 * 20}))
	S.murid.semua()[3].pangkat = "tetua"
	S.kas.masuk(50000, "cerita")
	var asli: RefCounted = P._b["kuil"]
	var tiru := GDScript.new()
	tiru.source_code = TIRUAN
	tiru.reload()
	P._b["kuil"] = tiru.new()
	P._b["kuil"].id = "kuil"
	for x: Dictionary in P.setelan("kuil"): P._peta["kuil:" + x.id] = x

	# ---------- pintu masuk ----------
	ui.open("sekte")
	await _tekan("pengurus", false)
	ok(ui.kind == "pengurus" and ui.back == "sekte" and ui.panel.bagian == "arah", "tombol Pengurus membuka bagian Arah")
	await _periksa("arah_mati")
	# ---------- arah ----------
	await _tekan("nyala")
	ok(P.aktif(), "satu tekan menyalakan")
	await _tekan("arah_makmur")
	ok(P.s.arah == "makmur", "pilih arah")
	await _tekan("besar_1")
	ok(P.s.besar, "keputusan besar diserahkan")
	await _tekan("besar_0")
	P.atur("kuil", "banyak", 20)
	await _tekan("arah_perang")
	ok(P.s.arah == "makmur" and P.diubah("kuil", "banyak"), "ganti arah bertanya dulu bila ada pengaturan sendiri")
	await _periksa("arah_yakin")
	await _tekan("simpan_1", false)
	ok(P.s.racikan.has("1") and P.s.arah == "makmur", "racikan tersimpan")
	await _tekan("arah_perang")
	ok(P.s.arah == "perang" and P.s.setel.is_empty(), "arah berganti tanpa bertanya kalau racikannya tersimpan")
	await _tekan("simpan_1")
	ok(P.s.racikan["1"].arah == "makmur", "menimpa racikan bertanya dulu")
	await _tekan("pakai_1")
	ok(P.s.arah == "perang", "memakai racikan bertanya dulu")
	await _tekan("pakai_1", false)
	ok(P.s.arah == "makmur" and P.nilai("kuil", "banyak") == 20, "racikan dipakai")
	# ---------- isi: catatan, permintaan, kendala, usulan ----------
	for i in 60: P.s.catat.append({"hari": 3 + i / 6, "b": P.BIDANG[i % 11], "t": "Mengerjakan urusan nomor %d yang keterangannya agak panjang supaya baris ini turun sekali" % i, "biaya": i * 7})
	P.minta("pembangun", "kayu", 40); P.minta("kuil", "kayu", 5); P.minta("kuil", "herb", 8)
	P.macet("pembangun", "Kayu di gudang kurang 45. Misi mencari kayu baru pulang tiga hari lagi, jadi bangunan berikutnya menunggu dulu.")
	P._timbang(); P._bagi()
	P.atur("kuil", "_tingkat", 1)
	P._sisa["kuil"] = 9
	P._dana["kuil"] = 9999      # kuil sungguhan tidak punya anggaran
	for i in 6: P.laksana("kuil", {"j": "ya" if i != 1 else "tidak", "n": 100 + i}, "Memperbaiki altar nomor %d di halaman belakang" % i, 100 + i)
	ok(P.usulan().size() == 6, "enam usulan %d" % P.usulan().size())
	await _bagian("arah")
	await _periksa("arah_nyala")
	await _jangkau("arah")
	# ---------- bidang ----------
	await _bagian("bidang")
	ok(ui.panel.rows.size() == 11 and ui.panel.scroll.get_parent() != null, "sebelas bidang")
	for i in 11:
		ui.panel._select(i)
		await _periksa("bidang_" + P.BIDANG[i])
	await _pilih("kuil")
	await _tekan("kepala", false)
	await _periksa("kepala")
	await _tekan("m_%d" % S.murid.semua()[3].no, false)
	ok(P.kepala("kuil").get("no", -1) == S.murid.semua()[3].no and not ui.panel._memilih, "kepala bidang diangkat, yang berpangkat tinggi ada di daftar")
	await _tekan("kepala", false)
	await _esc()
	ok(ui.kind == "pengurus" and not ui.panel._memilih, "Esc saat memilih kepala tidak menutup layar")
	P.pulihkan("kuil")
	await _pilih("kuil")
	await _tekan("set__tingkat_1")
	ok(P.nilai("kuil", "_tingkat") == 1 and ui.panel.list.get_child(P.BIDANG.find("kuil")).get_child(0).get_child(2).text == "Usul", "tingkat berubah, juga di daftar kiri")
	await _tekan("set_banyak_2")
	ok(P.nilai("kuil", "banyak") == 15, "angka naik selangkah")
	await _tekan("set_banyak_0"); await _tekan("set_banyak_0")
	ok(P.nilai("kuil", "banyak") == 0, "angka berhenti di batas bawah")
	await _tekan("set_cara_2")
	ok(P.nilai("kuil", "cara") == "c", "pilihan")
	await _tekan("set_boleh_0")
	ok(P.nilai("kuil", "boleh") == true, "ya atau tidak")
	await _periksa("bidang_diubah")
	await _jangkau("bidang")
	await _tekan("khusus_12_1")
	ok(P.khusus("kuil", "x12") == 1, "khusus satu sasaran")
	await _periksa("bidang_khusus")
	await _tekan("lagi", false)
	ok(ui.panel.find_child("khusus_29_0", true, false) != null, "sisanya tampil")
	await _tekan("samakan_2")
	ok(P.khusus("kuil", "x3") == 0, "samakan bertanya dulu")
	await _tekan("samakan_2")
	ok(P.khusus("kuil", "x3") == 2 and P.khusus("kuil", "x12") == 2, "samakan semua")
	await _tekan("pulihkan", false)
	ok(not P.diubah("kuil", "banyak") and P.nilai("kuil", "banyak") == 10, "pulihkan")
	var kiri := ui.panel.find_child("khusus_9_0", true, false) as Button
	kiri.grab_focus()
	await process_frame
	await _kunci(KEY_LEFT)
	ok(root.gui_get_focus_owner() == ui.panel.list.get_child(P.BIDANG.find("kuil")), "panah kiri kembali ke bidang yang sedang dibuka, bukan ke %s" % root.gui_get_focus_owner())
	ok(ui.panel.detail.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text == "10 sehari, tidak lebih dari 10."), "penjelasan menyebut angkanya")
	var tiruan: RefCounted = P._b["kuil"]
	P._b["kuil"] = asli
	# tiap setelan bidang sungguhan bisa ditekan tanpa galat dan hasilnya sah
	for b: String in P.BIDANG:
		await _pilih(b)
		for x: Dictionary in P.setelan(b):
			var t := ui.panel.detail.find_child("set_%s_1" % x.id, true, false) as Button
			ok(t != null, "%s punya tombol untuk %s" % [b, x.id])
			if t: t.pressed.emit(); await process_frame
	ok(P.periksa().is_empty(), "semua pengaturan sah %s" % [P.periksa()])
	P.s.setel = {}
	P._b["kuil"] = tiruan
	# ---------- usulan ----------
	ui.open("sekte")
	await process_frame
	ok(ui.panel.saran().any(func(x: Dictionary) -> bool: return x.ke == "pengurus") and "6" in ui.panel.find_child("pengurus", true, false).text, "halaman sekte menyebut usulan")
	await _periksa("sekte")
	await _tekan("pengurus", false)
	ok(ui.panel.bagian == "usulan", "langsung ke usulan")
	await _periksa("usulan")
	await _jangkau("usulan")
	ok(ui.panel.find_child("ya_1", true, false).disabled, "yang belum bisa tidak bisa disetujui")
	var kas: int = S.kas.isi()
	await _tekan("ya_0", false)
	ok(P.usulan().size() == 5 and S.kas.isi() == kas - 100, "disetujui dan dibayar")
	await _tekan("tidak_1")
	ok(P.usulan().size() == 4 and P.s.tolak.size() == 1, "ditolak")
	await _tekan("semua", false)
	ok(P.usulan().size() == 1, "setujui semua menyisakan yang belum bisa, sisa %d" % P.usulan().size())
	await _tekan("tidak_0", false)
	await _periksa("usulan_kosong")
	# ---------- aturan ----------
	await _bagian("aturan")
	await _periksa("aturan")
	await _jangkau("aturan")
	await _tekan("tambah", false)
	await _tekan("jika_makan_kurang"); await _tekan("angka_2"); await _tekan("maka_arah"); await _tekan("isi_bertahan")
	await _periksa("aturan_tulis")
	await _jangkau("aturan_tulis")
	await _tekan("simpan", false)
	ok(P.s.aturan.size() == 3 and P.s.aturan[2] == {"jika": "makan_kurang", "nilai": 4, "maka": "arah:bertahan"}, "aturan baru %s" % [P.s.aturan])
	await _tekan("naik_2", false)
	ok(P.s.aturan[1].jika == "makan_kurang", "aturan naik")
	await _tekan("ubah_1", false)
	await _tekan("maka_henti"); await _tekan("isi_misi")
	await _tekan("simpan", false)
	ok(P.s.aturan.size() == 3 and P.s.aturan[1].maka == "henti:misi", "aturan diubah")
	await _tekan("hapus_1")
	ok(P.s.aturan.size() == 3, "hapus bertanya dulu")
	await _tekan("hapus_1", false)
	ok(P.s.aturan.size() == 2, "aturan dihapus")
	await _tekan("tambah", false)
	await _esc()
	ok(ui.kind == "pengurus" and ui.panel._draf.is_empty() and P.s.aturan.size() == 2, "Esc membatalkan aturan yang ditulis")
	# ---------- laporan ----------
	await _bagian("laporan")
	await _periksa("laporan")
	ui.panel._select(1)
	await _periksa("laporan_bahan")
	ui.panel._select(5)
	await _periksa("laporan_bidang")
	await _esc()
	ok(ui.kind == "sekte", "Esc kembali ke halaman sekte")
	print("LULUS" if gagal == 0 else "GAGAL %d" % gagal)
	quit(mini(gagal, 1))

func _esc() -> void: await _kunci(KEY_ESCAPE)
func _kunci(k: Key) -> void:
	for t in [true, false]:
		var e := InputEventKey.new()
		e.pressed = t; e.keycode = k; e.physical_keycode = k
		root.push_input(e)
	for i in 3: await process_frame

func _bagian(t: String) -> void:
	ui.panel.tab_[t].button_pressed = true
	ui.panel.tab_[t].pressed.emit()
	for i in 3: await process_frame

## Semua tombol rincian terjangkau panah dari tab atau dari baris terpilih.
func _jangkau(t: String) -> void:
	var p: Control = ui.panel
	var lihat := {}
	var antre: Array = [p.list.get_child(p.sel) if p.list else p.tab_[p.bagian]]
	while antre:
		var c: Control = antre.pop_back()
		if lihat.has(c): continue
		lihat[c] = true
		c.grab_focus()
		await process_frame
		for sisi in 4:
			var n := c.find_valid_focus_neighbor(sisi)
			if n and p.detail.is_ancestor_of(n): antre.append(n)
	for b: Button in p._tombol_rincian(): if not lihat.has(b): ok(false, "%s: tak terjangkau panah: %s" % [t, b.name])

func _pilih(b: String) -> void:
	if ui.panel.bagian != "bidang": await _bagian("bidang")
	ui.panel.list.get_child(P.BIDANG.find(b)).grab_focus()
	for i in 3: await process_frame

## Menekan seperti pemain: tombolnya difokus (jadi tergulung ke layar), lalu fokus dan letaknya harus tetap.
func _tekan(t: String, tetap := true) -> void:
	var b := ui.panel.find_child(t, true, false) as Button
	if b == null or b.disabled: ok(false, "tombol tidak ada atau mati: " + t); return
	b.grab_focus()
	for i in 2: await process_frame
	var g: ScrollContainer = ui.panel.get("gulung")
	var y := g.scroll_vertical if g else 0
	b.pressed.emit()
	for i in 4: await process_frame
	if not tetap: return
	ok(root.gui_get_focus_owner() == ui.panel.find_child(t, true, false), "fokus tetap di " + t)
	ok(ui.panel.gulung.scroll_vertical == y, "gulungan tetap di %s: %d lalu %d" % [t, y, ui.panel.gulung.scroll_vertical])

func _periksa(t: String) -> void:
	for i in 4: await process_frame
	_susuri(ui.panel, root.get_visible_rect(), t)
	if dir == "": return
	for i in 10: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [dir, t])

## Yang di dalam gulungan boleh keluar ke bawah, tidak pernah ke samping.
func _susuri(c: Control, luas: Rect2, t: String) -> void:
	if not c.is_visible_in_tree(): return
	var r := c.get_global_rect()
	if c is ScrollContainer: luas = Rect2(r.position.x, -1e5, r.size.x, 2e5)
	if not luas.grow(1.0).encloses(r): ok(false, "%s: %s '%s' keluar %s dari %s" % [t, c.get_class(), c.get("text"), r, luas])
	var p := c.get_parent() as Control
	if p is Button and not p.get_global_rect().grow(1.0).encloses(r): ok(false, "%s: isi tombol %s melebihi tombolnya %s > %s" % [t, p.name, r, p.get_global_rect()])
	if c is Label and c.text != "":
		var f: Font = c.get_theme_font("font")
		if c.autowrap_mode != TextServer.AUTOWRAP_OFF:
			if c.max_lines_visible < 0 and c.get_line_count() * c.get_line_height() > c.size.y + 2.0: ok(false, "%s: '%s' lebih tinggi dari kotaknya" % [t, c.text])
		elif c.text_overrun_behavior == TextServer.OVERRUN_NO_TRIMMING and f.get_string_size(c.text, HORIZONTAL_ALIGNMENT_LEFT, -1, c.get_theme_font_size("font_size")).x > c.size.x + 1.0: ok(false, "%s: '%s' terpotong" % [t, c.text])
	for k in c.get_children(): if k is Control: _susuri(k, luas, t)
