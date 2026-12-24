extends SceneTree
## Ringkasan "Sejauh ini", riwayat obrolan, jeda saat jendela ditinggal, dan Tunggu. ./run.sh headless --fixed-fps 60 -s res://tests/uji_cerita_ringkas.gd
## Jendela dengan `-- --dir=C:/x` juga menyimpan gambar; --kecil = 1280x720; --klasik = gaya lama.
var gagal := 0
var dir := ""
var main: Node
var ui: Node
var GS: Node
var S: Node
var W: Node
var R: GDScript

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
func klik(c: Control) -> void:
	var p := root.get_final_transform() * c.get_global_rect().get_center()
	var m := InputEventMouseMotion.new()
	m.position = p; m.global_position = p
	Input.parse_input_event(m)
	await process_frame
	for turun in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT; e.pressed = turun; e.position = p; e.global_position = p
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
func tombol(t: String) -> Button:
	for b: Button in ui.panel.find_children("*", "Button", true, false): if b.text == t: return b
	return null

func _initialize() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--dir="): dir = a.substr(6)
	create_timer(100.0, true).timeout.connect(func() -> void: print("GAGAL waktu habis"); quit(1))
	await process_frame
	if dir != "": root.size = Vector2i(1280, 720) if "--kecil" in OS.get_cmdline_user_args() else Vector2i(1600, 900)
	GS = root.get_node("GS"); S = root.get_node("Sekte"); W = root.get_node("World")
	GS.save_path = "user://save_uji_ringkas_%d.json" % OS.get_process_id()
	R = load("res://logic/cerita/ringkas.gd")
	_kalimat()
	main = load("res://core/main.tscn").instantiate()
	root.add_child(main); current_scene = main
	await process_frame
	ui = main.ui
	ui.cfg_path = "user://settings_uji_ringkas_%d.cfg" % OS.get_process_id()
	if "--klasik" in OS.get_cmdline_user_args(): ui.cfg.gaya = 0; W.miring = false
	main.start("api", false)
	await tunggu()
	await _sejauh()
	await _riwayat()
	await _jeda()
	await _tunggu_hari()
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(GS.save_path + x)
	DirAccess.remove_absolute(ui.cfg_path)
	print("LULUS" if gagal == 0 else "GAGAL %d" % gagal)
	quit(1 if gagal else 0)

# ---------- isi ringkasan ----------
const PILIHAN := [["wulung_mengaku", "wulung_bayu", "wulung_ampun"], ["maaf_laras", "dingin_laras"], ["akhir_damai", "akhir_pedang"], ["ingat_qian", "qian_khianat"], ["obor_willow"], ["niat_nikah"], ["angkat_dou", "tanpa_anak"],
	["takhta_lian", "takhta_kun", "takhta_kosong"], ["bulan_damai", "bulan_bubar"], ["heshi_gugur", "heshi_selamat"], ["yanzhuo_turun", "yanzhuo_gugur"], ["satu_panji", "persekutuan"], ["akhir_takhta", "akhir_bangku", "akhir_pilar"]]

func _kalimat() -> void:
	var D: GDScript = GS.D
	GS.new_game("api", 3)
	var naskah := str(D.QUESTS)
	var salah := []
	ok(R.R.size() == D.BAB.size(), "ringkasan untuk ke-%d bab" % D.BAB.size())
	for n in R.R.size(): for x: Array in R.R[n]:
		if D.misi(x[0]) < 0 or D.QUESTS[D.misi(x[0])].bab != n + 1: salah.append("bab %d: misi %s" % [n + 1, x[0]])
		for k: String in x[1].replace("!", "").split(" & ", false): if not k.begins_with("pasangan:") and not '"set": "%s"' % k in naskah: salah.append("bendera %s tidak ada di naskah" % k)
		if "—" in x[2] or "–" in x[2]: salah.append("tanda pisah: " + x[2])
	var acak := RandomNumberGenerator.new()
	acak.seed = 5
	for i in 300:
		GS.bendera = {}
		for p: Array in PILIHAN:
			var j := acak.randi_range(0, p.size())
			if j < p.size(): GS.bendera[p[j]] = true      # p.size() = simpanan lama tanpa bendera ini
		GS.pasangan = ["", "laras", "bayu", "kirana", "lian", "shuo"][i % 6]
		GS.quest = D.QUESTS.size()
		for n in range(1, D.BAB.size() + 1): if R.bab(n).size() < 2 or R.bab(n).size() > 4: salah.append("bab %d: %d kalimat, %s" % [n, R.bab(n).size(), GS.bendera])
		GS.quest = i % (D.QUESTS.size() + 1)
		var kini: int = R.kini()
		if R.sejauh_ini().size() < 2 or R.sejauh_ini().size() > 4: salah.append("misi %d: %d kalimat" % [GS.quest, R.sejauh_ini().size()])
		for n in range(1, D.BAB.size() + 1): for x: Array in R.R[n - 1]:
			if D.misi(x[0]) >= GS.quest and (x[2] in R.sejauh_ini() or x[2] in R.bab(n)): salah.append("misi %d membocorkan %s" % [GS.quest, x[0]])
	ok(salah.is_empty(), "2 sampai 4 kalimat untuk semua pilihan, tanpa bocoran %s" % [salah.slice(0, 4)])
	GS.bendera = {}
	GS.pasangan = ""

# ---------- layar dan jurnal ----------
func _muat() -> void:
	GS.save_game()
	ui.playing = false
	ui.continue_game()
	while not ui.playing: await process_frame
	await tunggu()

func _sejauh() -> void:
	var D: GDScript = GS.D
	ui.pembuka = true
	GS.bendera["bab_1"] = true
	await _muat()
	ok(ui.kind == "sejauh" and paused, "melanjutkan simpanan membuka Sejauh ini, dapat '%s'" % ui.kind)
	await foto("01_sejauh_awal")
	await tekan(KEY_K)
	ok(ui.kind == "", "satu tombol apa pun menutupnya")
	GS.quest = D.misi("sesudah_perang"); GS.pasangan = "laras"; GS.teman = "laras"
	GS.bendera.merge({"bab_17": true, "teman_laras": true, "laras_pulang": true, "heshi_gugur": true})
	await _muat()
	ok(ui.kind == "sejauh", "terbuka lagi di bab 17")
	await foto("02_sejauh_bab17")
	var tepi: Rect2 = ui.panel.get_child(0).get_global_rect()
	ok(ui.panel.get_child(0).get_child(0).get_global_rect().end.y <= tepi.end.y - 40.0, "isinya muat di bingkai")
	await klik(ui.panel.get_child(0))
	ok(ui.kind == "", "satu klik menutupnya")
	ui.open("jurnal")
	ok(ui.panel.rows.filter(func(r: Dictionary) -> bool: return r.id.begins_with("bab:")).size() == 16 and ui.panel.rows[1].id == "sejauh", "jurnal memuat bab yang sudah lewat saja")
	await tunggu()
	ui.panel.list.get_child(1).grab_focus()
	await foto("03_jurnal_sejauh")
	for i in ui.panel.rows.size(): ui.panel._select(i)
	ui.panel._select(ui.panel.rows.find_custom(func(r: Dictionary) -> bool: return r.id == "bab:8"))
	await foto("04_jurnal_bab8")
	await tutup()
	ui.open("settings", null, "menu")
	await foto("05_pengaturan")
	tombol("Hanya di jurnal").button_pressed = true
	tombol("Hanya di jurnal").pressed.emit()
	var f := ConfigFile.new()
	ok(f.load(ui.cfg_path) == OK and f.get_value("ui", "ringkas") == false, "pilihannya tersimpan")
	await tutup()
	await _muat()
	ok(ui.kind == "", "dimatikan: langsung main, dapat '%s'" % ui.kind)
	ui.set_cfg("ringkas", true)
	GS.tunda = "sesudah_perang"
	await _muat()
	ok(ui.kind == "talk", "adegan yang terputus didahulukan")
	GS.tunda = ""
	await tutup()
	ui.pembuka = false
	await _muat()
	ok(ui.kind == "", "uji otomatis lain tidak terjeda ringkasan")

# ---------- riwayat ----------
func _riwayat() -> void:
	ui.riwayat.clear()
	ui.open("talk", {"id": "", "lines": [{"w": "tetua", "t": "Baris satu yang agak panjang supaya sempat diketik."}, {"w": "", "t": "Baris dua."},
		{"w": "tetua", "t": "Mau teh?"}, {"pilih": [{"t": "Mau.", "isi": [{"w": "tetua", "t": "Bagus."}]}, {"t": "Tidak."}]}, {"w": "tetua", "t": "Baris akhir."}]})
	var p: Control = ui.panel
	await tekan(KEY_L)
	ok(p._riwayat != null, "L membuka riwayat di tengah baris")
	var huruf: int = p._text.visible_characters
	await tunggu()
	ok(p._text.visible_characters == huruf and huruf >= 0, "ketikan menunggu selama riwayat terbuka")
	await tekan(KEY_ESCAPE)
	ok(p._riwayat == null and ui.panel == p and p._baris.w == "tetua" and ui.riwayat.size() == 1, "Esc kembali ke baris yang sama, tidak mempercepat")
	await tekan(KEY_E); await tekan(KEY_E)
	ok(p._text.text == "Baris dua.", "E tetap meneruskan")
	await klik(p._lihat)
	ok(p._riwayat != null and p._text.text == "Baris dua.", "klik tombol Riwayat tidak meneruskan dialog")
	await klik(p)
	ok(p._riwayat != null and p._text.text == "Baris dua.", "klik di riwayat tidak meneruskan dialog")
	await klik(p._riwayat.get_parent().get_child(0).get_child(-1))
	ok(p._riwayat == null and p._text.text == "Baris dua.", "tombol Tutup")
	while not p._memilih: await tekan(KEY_E)
	await foto("06_pilihan")
	await tekan(KEY_L)
	await tekan(KEY_2)
	ok(p._memilih and p._riwayat != null, "angka tidak memilih di balik riwayat")
	await tekan(KEY_E)
	ok(p._memilih and p._riwayat == null and root.gui_get_focus_owner() == p._choices.get_child(0), "kembali ke pilihan yang sama")
	await tekan(KEY_1)
	ok(ui.riwayat.has(["Pilihanmu", "Mau.", true]) and ui.riwayat[-1][1] == "Bagus.", "pilihan tercatat")
	for i in 70: p._catat("Elder Ruan", "Baris %d yang cukup panjang untuk mengisi riwayat supaya bisa digulir ke atas dan ke bawah." % i, false)
	ok(ui.riwayat.size() == p.RIWAYAT, "paling banyak 60 baris")
	p._catat("Pilihanmu", "Mau, tapi tehnya jangan pahit.", true)
	p._catat("", "Elder Ruan menuang tehnya pelan-pelan.", false)
	await tekan(KEY_L)
	await tunggu()
	var bawah: int = p._riwayat.scroll_vertical
	await foto("07_riwayat")
	await tekan(KEY_W); await tekan(KEY_UP)
	ok(bawah > 0 and p._riwayat.scroll_vertical == bawah - 240, "dibuka di baris terbaru dan bisa digulir")
	await tekan(KEY_L)
	while ui.kind == "talk" and not p._selesai: await tekan(KEY_E)
	ok(ui.kind == "" and ui.riwayat[-1][1] == "Baris akhir.", "adegan selesai seperti biasa")
	await tunggu()

# ---------- jeda ----------
func _jeda() -> void:
	var bus := AudioServer.get_bus_index("Music")
	var keras := AudioServer.get_bus_volume_db(bus)
	ok(not ui.jaga_fokus, "uji otomatis tidak terjeda saat jendelanya ditinggal")
	ui._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	ok(ui.kind == "" and not paused, "tidak ada yang terjadi")
	ui.jaga_fokus = true
	ui._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	ok(ui.kind == "menu" and paused and AudioServer.get_bus_volume_db(bus) < keras - 6.0, "jendela ditinggal: jeda, musik mengecil")
	ui._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
	ok(ui.kind == "menu" and absf(AudioServer.get_bus_volume_db(bus) - keras) < 0.01, "kembali: musik pulih, jeda menunggu pemain")
	await tekan(KEY_ESCAPE)
	await tunggu()
	ok(ui.kind == "" and not paused, "Esc melanjutkan")
	for k: String in ["bag", "talk"]:
		ui.open(k, {"id": "", "lines": ["Baris yang cukup panjang supaya masih diketik saat ditinggal pergi sebentar."]} if k == "talk" else null)
		var p: Control = ui.panel
		ui._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
		var huruf: int = p._text.visible_characters if k == "talk" else 0
		await tunggu()
		ok(ui.panel == p and (k != "talk" or p._text.visible_characters == huruf), "%s tidak ditumpuk, cuma dibekukan" % k)
		ui._notification(NOTIFICATION_APPLICATION_FOCUS_IN)
		await tunggu()
		ok(p.can_process() and (k != "talk" or p._text.visible_characters != huruf), "%s jalan lagi" % k)
		await tutup()
	ui.set_cfg("jeda", false)
	ui._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
	ok(ui.kind == "" and not paused, "dimatikan di Pengaturan")
	ui.set_cfg("jeda", true)
	ui.jaga_fokus = false

# ---------- tunggu ----------
func _tunggu_hari() -> void:
	GS.quest = GS.D.QUESTS.size(); GS.stage = 32
	GS.bendera.merge({"benua": true, "tamat": true, "tamat_dilihat": true, "tamat2": true, "tamat2_dilihat": true})
	main.pergi("w63")
	await tunggu(0.6)
	S.berdiri = true
	S.hari = W.day
	S.bangunan.s.b.append({"no": 1, "id": "asrama", "x": 40, "y": 40, "lv": 3, "sisa": 0, "rusak": 0.0, "pindah": false})
	S.bangunan.s.no = 2
	S.bangunan.pasang()
	for i in 6: S.murid.masukkan(S.murid.buat({"tahap": 5, "lahir": S.hari - 24 * 25}))
	S.kas.masuk(40, "cerita")
	await tunggu()
	W.tod = 0.6
	ui.open("sekte")
	var b: Button = ui.panel.find_child("tunggu", true, false)
	ok(b.text == "Tunggu" and not b.disabled, "tombol Tunggu di halaman sekte")
	await foto("08_sekte")
	b.pressed.emit()
	ok(ui.kind == "tunggu", "layar Tunggu terbuka")
	var xp: float = GS.xp
	var hari: int = W.day
	await tunggu()
	ui.panel.list.get_child(2).grab_focus()
	await tunggu()
	ok(ui.panel._peringatan(2).size() == 2, "peringatan beras dan kas %s" % [ui.panel._peringatan(2)])
	await foto("09_tunggu")
	ui.panel.action.pressed.emit()
	ok(ui.kind == "tunggu" and ui.panel.arg is Dictionary and (W.day == hari + 2 or ui.panel.arg.sebab != "") and S.hari == W.day and GS.xp == xp, "dua hari lewat tanpa Cultivation")
	await foto("10_hasil")
	tombol("Tunggu lagi").pressed.emit()
	hari = W.day
	ui.panel.action.pressed.emit()
	ok(W.day == hari + 1 and W.tod == S.FAJAR, "sampai pagi")
	await tekan(KEY_ESCAPE)
	ok(ui.kind == "sekte", "Esc kembali ke halaman sekte")
	await tutup()
	S.kas.masuk(90000, "cerita"); S.kas.simpan_barang("beras", 60)
	ui.open("tunggu", null, "sekte")
	ok(ui.panel._peringatan(3).is_empty(), "tanpa peringatan bila cukup")
	await tutup()
	GS.peta = "w73"
	ui.open("sekte")
	b = ui.panel.find_child("tunggu", true, false)
	ok(b.disabled and "pulang dulu" in b.text, "jauh dari rumah: mati dengan alasan")
	GS.peta = "w63"
	await tutup()
