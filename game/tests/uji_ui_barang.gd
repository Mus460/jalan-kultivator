extends SceneTree
## Cari, urut, kunci, dan jumlah di layar tas, racik, toko, dan pasar, lewat tombol sungguhan. ./run.sh headless --fixed-fps 60 -s res://tests/uji_ui_barang.gd
## Dengan jendela dan `-- --dir=C:/x [--ukuran=1280x720] [--klasik]` juga menyimpan gambar.
var gagal := 0
var dir := ""
var ui: Node
var S: Node
var GS: Node
func ok(c: bool, t: String) -> void:
	if not c: gagal += 1
	print("ok   " if c else "GAGAL ", t)

func tekan(k: Key, huruf := 0) -> void:
	for turun in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k; e.physical_keycode = k; e.pressed = turun
		if turun: e.unicode = huruf
		Input.parse_input_event(e)
		await process_frame
		await process_frame
func ketik(t: String) -> void: for c in t: await tekan(OS.find_keycode_from_string(c.to_upper()), c.unicode_at(0))
func fokus() -> Control: return root.gui_get_focus_owner()
func tunggu() -> void: for i in 4: await process_frame

func pilih(id: String) -> void:
	await tunggu()
	for i in ui.panel.rows.size(): if ui.panel.rows[i].id is String and ui.panel.rows[i].id == id: ui.panel.list.get_child(i).grab_focus(); await process_frame; return
	ok(false, "baris tidak ada: " + id)
func klik(t: String) -> void:
	var b := ui.panel.find_child(t, true, false) as Button
	if b == null or b.disabled: return ok(false, "tombol tidak ada atau mati: " + t)
	b.pressed.emit()
	await tunggu()
	ok(fokus() == ui.panel.find_child(t, true, false), "fokus tetap di " + t)
func buka_tab(t: String) -> void:
	for b: Button in ui.panel.find_children("*", "Button", true, false): if b.text == t: b.button_pressed = true; b.pressed.emit()
	await tunggu()
func nama() -> Array: return ui.panel.rows.map(func(r: Dictionary) -> String: return r.name)

## Isi panel tidak keluar dari bingkainya, dan semua tombol terjangkau panah.
func rapi(t: String) -> void:
	await tunggu()
	var b: Rect2 = ui.panel.frame.get_global_rect()
	ok(b.encloses(ui.panel.body.get_global_rect()) and root.get_visible_rect().encloses(b), "%s: isi muat, %s dalam %s" % [t, ui.panel.body.size, ui.panel.frame.size])
	var awal := fokus()
	var lihat := {}
	var antre: Array = [awal]
	while antre:
		var c: Control = antre.pop_back()
		if not is_instance_valid(c) or lihat.has(c): continue
		lihat[c] = true
		for s in 4:
			var n := c.find_valid_focus_neighbor(s)
			if n and ui.panel.is_ancestor_of(n): antre.append(n)
	for c: Control in ui.panel.find_children("*", "BaseButton", true, false) + ui.panel.find_children("*", "LineEdit", true, false):
		if c.focus_mode == Control.FOCUS_ALL and c.is_visible_in_tree() and not (c is Button and c.disabled): ok(lihat.has(c), "%s: tak terjangkau panah: %s %s" % [t, c.name, c.get("text")])

func foto(t: String) -> void:
	await rapi(t)
	if dir == "": return
	for i in 30: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [dir, t])

func _initialize() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--dir="): dir = a.substr(6)
	await process_frame
	GS = root.get_node("GS"); S = root.get_node("Sekte")
	GS.save_path = "user://save_uji_ui_barang.json"
	root.get_node("World").miring = not "--klasik" in OS.get_cmdline_user_args()
	var main: Node = load("res://core/main.tscn").instantiate()
	root.add_child(main); current_scene = main
	await process_frame
	main.start("api", false)
	for i in 20: await process_frame
	ui = main.find_children("*", "CanvasLayer", true, false).filter(func(x: Node) -> bool: return x.get("PANEL_KINDS") != null)[0]
	ui.playing = true
	for a in OS.get_cmdline_user_args(): if a.begins_with("--ukuran="): DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED); DisplayServer.window_set_size(Vector2i(int(a.get_slice("=", 1).get_slice("x", 0)), int(a.get_slice("x", 1))))
	await babak_satu()
	main.pergi("w73")
	for i in 30: await process_frame
	await babak_dua()
	print("LULUS" if gagal == 0 else "GAGAL %d" % gagal)
	quit(mini(gagal, 1))

func babak_satu() -> void:
	GS.quest = GS.D.misi("fondasi")      # misi yang membuka resepnya
	GS.inv = {"herb": 47, "lotus": 6, "ore": 9, "core": 2, "p_heal": 3}
	GS.stones = 500
	ui.open("craft")
	await pilih("p_heal")
	await klik("banyak_3")
	ok(ui.panel.banyak_ == 10 and ui.panel.action.text == "Racik 10", "satu tekan jadi 10")
	await foto("racik_10")
	ui.panel.action.pressed.emit()
	await tunggu()
	ok(GS.item_count("p_heal") == 13 and GS.item_count("herb") == 27 and GS.counts.craft_p_heal == 10, "racik 10")
	await klik("banyak_4")
	ok(ui.panel.action.text == "Racik 13", "maks: %s" % ui.panel.action.text)
	await pilih("p_fondasi")
	ok(ui.panel.banyak_ == 1 and ui.panel.action.disabled, "ganti resep: kembali ke satu, tombolnya mati")
	await foto("racik_kurang")
	var pesan := ui.panel.detail.find_child("pesan_bahan", true, false) as Button
	ok(pesan != null and not pesan.disabled and "360" in pesan.text, "3 Beast Core yang kurang bisa dipesan 360")
	pesan.pressed.emit()
	await tunggu()
	ok(GS.stones == 140 and GS.item_count("p_fondasi") == 1 and GS.item_count("core") == 0, "bahan dipesan langsung jadi pil")
	GS.inv = {"herb": 27, "lotus": 6, "ore": 9, "core": 2, "p_heal": 13}
	GS.stones = 500
	ui.open("shop")
	await pilih("lotus")
	await klik("banyak_3")
	await foto("toko_beli")
	ui.panel.action.pressed.emit()
	await tunggu()
	ok(GS.stones == 340 and GS.item_count("lotus") == 16, "beli 10 lotus")
	await buka_tab("Jual")
	await pilih("ore")
	await klik("banyak_4")
	await foto("toko_jual")
	ui.panel.action.pressed.emit()
	await tunggu()
	ok(GS.stones == 385 and GS.item_count("ore") == 0, "jual semua ore")
	ok(fokus() != ui.panel.action, "barangnya habis: Enter berikutnya tidak menjual baris sebelahnya")
	GS.ubah_kunci("herb")
	ui.panel._fill_shop()
	await pilih("herb")
	ok(ui.panel.action.disabled, "terkunci: tombol jual mati")
	await foto("toko_terkunci")
	GS.ubah_kunci("herb")
	ui.open("bag")
	await foto("tas_awal")
	ui.close()

func babak_dua() -> void:
	GS.stage = 40
	GS.bendera["benua"] = true
	GS.quest = GS.D.QUESTS.size()
	S.berdiri = true
	S.hari = 5
	root.get_node("World").day = 5
	var no := 1
	for b in [["aula", 3], ["pasar", 2], ["gudang", 3], ["dermaga", 1]]:
		S.bangunan.s.b.append({"no": no, "id": b[0], "x": no * 12, "y": 10, "lv": b[1], "sisa": 0, "rusak": 0.0, "pindah": false}); no += 1
	S.bangunan.s.no = no
	root.get_node("Bus").sekte_berubah.emit()
	S.kas.masuk(3000, "cerita")
	GS.stones = 5000
	GS.hadiah["bayu"] = 1
	for x: Array in [["ore", 30], ["kayu", 60], ["teh", 25], ["sutra", 8], ["beras", 90], ["inti_besi", 3], ["p_latih", 2], ["ped2", 1], ["jub1", 1], ["giok", 12], ["core2", 4], ["lukisan", 1]]: GS.add_item(x[0], x[1])
	# ---------- tas: kunci ----------
	ui.open("bag")
	await pilih("ore")
	await foto("tas_ore")
	await tekan(KEY_ENTER)
	ok(fokus().name == "kunci", "Enter pada bahan menuju tombol kunci")
	await tekan(KEY_ENTER)
	await tunggu()
	ok(GS.kunci.has("ore") and fokus().name == "kunci" and fokus().text == "Buka kunci", "dikunci lewat papan tombol, fokus tetap")
	await foto("tas_terkunci")
	await pilih("ped2")
	await foto("tas_pedang")
	# ---------- tas: cari ----------
	ui.panel.kotak_cari.grab_focus()
	await tunggu()
	ok(ui.panel.kotak_cari.is_editing(), "kotak cari siap diketik")
	await ketik("imb")      # I = tas, M = peta, B = terobosan
	ok(ui.kind == "bag" and ui.panel.kotak_cari.text == "imb" and ui.panel.rows.is_empty(), "huruf masuk ke kotak, bukan tombol permainan: '%s'" % ui.panel.kotak_cari.text)
	for i in 3: await tekan(KEY_BACKSPACE)
	await ketik("we")      # E = pilih, W = naik
	ok(ui.kind == "bag" and ui.panel.kotak_cari.text == "we" and fokus() == ui.panel.kotak_cari, "W dan E juga diketik: '%s'" % ui.panel.kotak_cari.text)
	for i in 2: await tekan(KEY_BACKSPACE)
	await ketik("iron")
	ok(nama() == ["Spirit Iron Ore", "Ironwood", "Iron Heart"], "hasil cari iron: %s" % [nama()])
	await foto("tas_cari")
	await tekan(KEY_ESCAPE)
	ok(ui.kind == "bag" and not ui.panel.kotak_cari.is_editing(), "Esc pertama berhenti mengetik")
	ui.panel.kotak_cari.grab_focus(); ui.panel.kotak_cari.edit()
	await tekan(KEY_ENTER)
	await tunggu()
	ok(fokus() == ui.panel.list.get_child(ui.panel.sel) and ui.panel.sel == 0, "Enter ke hasil pertama, dapat baris %d, %s" % [ui.panel.sel, fokus()])
	await tekan(KEY_ESCAPE)
	await tunggu()
	ok(ui.kind == "", "Esc menutup tas")
	ui.open("bag")
	await klik("urutan")
	var urut := nama()
	var rapih := urut.duplicate(); rapih.sort()
	ok(urut == rapih, "urut nama: %s" % [urut])
	await klik("urutan")
	ok(ui.panel.rows[0].id == "beras", "urut jumlah: %s" % [nama()])
	await klik("urutan")
	ok(ui.panel.rows[0].id == "ped2" or ui.panel.rows[0].h >= ui.panel.rows[1].h, "urut harga: %s" % [nama()])
	await foto("tas_harga")
	await klik("jenis")
	ok(ui.panel.rows.all(func(r: Dictionary) -> bool: return GS.D.ITEMS[r.id].kind in ["bahan", "khas", "inti"]), "jenis bahan saja: %s" % [nama()])
	GS.take_item("ore", GS.item_count("ore"))
	ui.panel.jenis_ = 0; ui.panel._fill_bag()
	await pilih("ore")
	ok(ui.panel.action == null and ui.panel.find_child("kunci", true, false) != null, "barang terkunci yang habis masih bisa dibuka kuncinya")
	await foto("tas_habis")
	# ---------- pasar ----------
	GS.add_item("ore", 30)
	S.lapak._tulis_harga("w33", "teh")
	ui.open("pasar", "w73")
	await pilih("beras")
	await foto("pasar_beli")
	await klik("asal")
	await foto("pasar_asal")
	await klik("asal")
	for i in 6:
		var id: String = ui.panel.rows[ui.panel.sel].id
		await klik("n_3")
		ui.panel.action.pressed.emit()
		await tunggu()
		ok(ui.panel.rows[ui.panel.sel].id == id, "beli berkali-kali: barisnya tetap %s" % id)
	ui.panel.kotak_cari.grab_focus()
	await tunggu()
	await ketik("tea")
	ok(ui.kind == "pasar" and nama() == ["Cloud Mist Tea"], "cari di pasar: %s" % [nama()])
	ui.panel.kotak_cari.text = ""
	await buka_tab("Jual")
	await pilih("teh")
	await foto("pasar_jual")
	await pilih("ore")
	ok(ui.panel.action.disabled, "terkunci: tidak bisa dijual di pasar")
	await foto("pasar_terkunci")
	await klik("asal")
	await foto("pasar_terkunci_asal")
	for i in ui.panel.rows.size():
		ui.panel.list.get_child(i).grab_focus()
		await tunggu()
		ok(ui.panel.frame.size.y <= 1010.0, "keterangan %s muat: %s" % [ui.panel.rows[i].id, ui.panel.frame.size.y])
	S.kas.simpan_barang("teh", 60)
	await buka_tab("Karavan")
	await tunggu()
	ok(not ui.panel.alat_cari.visible, "karavan tanpa kotak cari")
	await foto("karavan")
	# ---------- lapak ----------
	ui.open("lapak", "w73")
	await tunggu()
	if ui.panel.fase == "siap":
		await pilih("ore")
		ok(ui.panel.action.disabled, "terkunci: tidak bisa ditaruh di tikar")
		await foto("lapak_terkunci")
		ui.panel._pilihkan()
		ok(not ui.panel.taruh.is_empty() and not ui.panel.taruh.has("ore"), "Pilihkan melewati yang terkunci: %s" % [ui.panel.taruh.keys()])
	else: ok(false, "lapak tidak siap: %s" % ui.panel.fase)
