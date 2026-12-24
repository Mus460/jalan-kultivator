extends SceneTree
## Tombol setor, atur otomatis, urusan harian, dan daftar belanja benar-benar bekerja di layar dan HUD.
## Dengan jendela dan `-- --dir=C:/x [--ukuran=1280x720] [--klasik]` juga menyimpan gambar.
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
	GS.save_path = "user://save_uji_ui_bahan.json"
	root.get_node("World").miring = not "--klasik" in OS.get_cmdline_user_args()
	var main: Node = load("res://core/main.tscn").instantiate()
	root.add_child(main); current_scene = main
	await process_frame
	main.start("api", false)
	GS.stage = 32
	GS.bendera["benua"] = true
	S.berdiri = true
	S.hari = 5
	root.get_node("World").day = 5
	root.get_node("World").tod = 0.42
	main.pergi("w63")
	for i in 20: await process_frame
	ui = main.find_children("*", "CanvasLayer", true, false).filter(func(x: Node) -> bool: return x.get("PANEL_KINDS") != null)[0]
	ui.playing = true
	for a in OS.get_cmdline_user_args(): if a.begins_with("--ukuran="): DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED); DisplayServer.window_set_size(Vector2i(int(a.get_slice("=", 1).get_slice("x", 0)), int(a.get_slice("x", 1))))
	var no := 1
	for b in [["aula", 2], ["asrama", 2], ["sawah", 2]]:
		S.bangunan.s.b.append({"no": no, "id": b[0], "x": no * 12, "y": 10, "lv": b[1], "sisa": 0, "rusak": 0.0, "pindah": false}); no += 1
	S.bangunan.s.no = no
	root.get_node("Bus").sekte_berubah.emit()
	for i in 8: S.murid.masukkan(S.murid.buat({"tahap": 6, "lahir": S.hari - 24 * 20}))
	S.kas.masuk(300, "cerita")
	GS.stones = 1200
	ui.open("sekte")
	await _foto("hub_kosong")
	ok(ui.panel.find_child("setor", true, false).disabled and ui.panel.find_child("setor", true, false).text == "Tidak ada bahan di tas", "tombol mati menyebut alasannya")
	for x: Array in [["kayu", 24], ["batu", 30], ["ore", 9], ["herb", 14], ["beras", 12], ["p_heal", 3]]: GS.add_item(x[0], x[1])
	# ---------- kejar ----------
	ui.open("bangun", "tambang", "sekte")
	await process_frame
	await _tekan("kejar")
	ok(S.kas.mengejar("tambang") and root.gui_get_focus_owner().name == "kejar", "Kejar ini dari layar bangunan, fokus tetap")
	await _foto("bangun_kejar")
	ui.open("bangun", 1, "sekte")
	await process_frame
	await _foto("naik_kejar")
	ui.open("sekte")
	await _foto("hub_kejar")
	ok(ui.panel.frame.get_global_rect().encloses(ui.panel.body.get_global_rect()), "isi halaman sekte muat")
	await _tekan("setor")
	ok(ui.kind == "sekte" and GS.item_count("kayu") == 0 and S.kas.gudang("kayu") == 24 and GS.item_count("p_heal") >= 3, "setor sekali tekan")
	ok(ui.panel.find_child("setor", true, false).disabled, "sesudah itu tombolnya mati")
	await _tekan("atur")
	ok(S.murid.semua().filter(func(m: Dictionary) -> bool: return m.tugas != "").size() == 4, "atur otomatis mengisi sawah")
	await _foto("hub_sesudah")
	for x: Dictionary in ui.panel.saran():
		if x.ke == "": continue
		ui.open(x.ke, x.arg, "sekte")
		await process_frame
		ok(ui.kind == x.ke, "saran '%s' membuka %s" % [x.t, x.ke])
		ui.open("sekte")
	# ---------- gudang ----------
	GS.add_item("kayu", 7); GS.add_item("kulit", 5)
	ui.open("gudang", null, "sekte")
	await process_frame
	ui.panel.setor_.pressed.emit()
	await _foto("gudang_masuk")
	ok(ui.panel.rows.size() == 3 and S.kas.gudang("kulit") == 5, "gudang menampilkan yang pindah")
	ui.open("gudang", "urus", "sekte")
	await process_frame
	ui.panel._select(2)
	ui.panel.action.pressed.emit()
	await _tekan("batas_2")
	ok(S.kas.s.auto.beras and S.kas.s.auto.batas == 250, "beras otomatis nyala, batas 250")
	S.kas.harian(5)
	ui.panel._segar()
	await _foto("gudang_urus")
	# ---------- HUD di rumah dan di kota ----------
	ui.close(); ui.close()
	for i in 30: await process_frame
	ok(ui.kind == "" and _hud().visible, "daftar belanja di HUD")
	await _foto("hud_rumah")
	main.pergi("w73")
	for i in 40: await process_frame
	await _foto("hud_kota")
	var beli: Button = _hud().find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return b.text == "Beli")[0]
	beli.pressed.emit()
	await process_frame
	await process_frame
	ok(ui.kind == "pasar" and ui.panel.rows[ui.panel.sel].id == "kayu" and ui.panel.n == 9, "Beli membuka pasar di kayu, dapat %s" % ui.panel.rows[ui.panel.sel].id)
	await _foto("pasar_kayu")
	ui.close()
	S.kas.masuk(5000, "cerita"); S.kas.simpan_barang("kayu", 100); S.kas.simpan_barang("batu", 100)
	for i in 40: await process_frame
	await _foto("hud_lengkap")
	S.kas.berhenti_kejar()
	for i in 40: await process_frame
	ok(not _hud().visible, "berhenti: hilang dari HUD")
	ok(S.kas.periksa().is_empty(), "kas sehat")
	print("LULUS" if gagal == 0 else "GAGAL %d" % gagal)
	quit(mini(gagal, 1))

func _hud() -> Control: return ui.hud.find_children("*", "PanelContainer", true, false).filter(func(x: Node) -> bool: return x.get("ringkas") != null)[0]
func _tekan(t: String) -> void:
	var b := ui.panel.find_child(t, true, false) as Button
	if b == null or b.disabled: ok(false, "tombol tidak ada atau mati: " + t); return
	b.pressed.emit()
	await process_frame
	await process_frame
func _foto(t: String) -> void:
	if dir == "": return
	for i in 40: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [dir, t])
