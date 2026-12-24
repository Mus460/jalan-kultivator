extends SceneTree
## Layar pasar: tombolnya benar-benar memindahkan uang dan barang. Dengan jendela dan `-- --dir=C:/x` juga menyimpan gambar tiap bagian.
var gagal := 0
var dir := ""
var ui: Node
func ok(c: bool, t: String) -> void:
	if not c: gagal += 1
	print("ok   " if c else "GAGAL ", t)
func _initialize() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--dir="): dir = a.substr(6)
	await process_frame
	var GS: Node = root.get_node("GS"); var S: Node = root.get_node("Sekte")
	GS.save_path = "user://save_uji_pasar.json"
	var main: Node = load("res://core/main.tscn").instantiate()
	root.add_child(main); current_scene = main
	await process_frame
	main.start("api", false)
	GS.stage = 32
	S.berdiri = true
	S.hari = 3
	main.pergi("w73")
	for i in 20: await process_frame
	ui = main.find_children("*", "CanvasLayer", true, false).filter(func(x: Node) -> bool: return x.get("PANEL_KINDS") != null)[0]
	ui.playing = true
	var no := 1
	for b in [["aula", 3], ["pasar", 2], ["dermaga", 2], ["asrama", 3], ["gudang", 3], ["penginapan", 2]]:
		S.bangunan.s.b.append({"no": no, "id": b[0], "x": no * 10, "y": 10, "lv": b[1], "sisa": 0, "rusak": 0.0, "pindah": false}); no += 1
	S.bangunan.s.no = no
	Bus_ubah()
	for i in 16: S.murid.masukkan(S.murid.buat({"tahap": 14 + i, "lahir": S.hari - 24 * 25}))
	Bus_ubah()
	for i in 4: S.murid.beri_tugas(S.murid.semua()[i].no, "b:2")
	for i in 4: S.murid.beri_tugas(S.murid.semua()[4 + i].no, "b:3")
	S.kas.masuk(6000, "cerita")
	for x in [["teh", 60], ["sutra", 40], ["beras", 120], ["keramik", 30], ["ped2", 12], ["p_heal", 25]]: S.kas.simpan_barang(x[0], x[1])
	GS.stones = 2400
	GS.add_item("ore", 40); GS.add_item("core", 8); GS.add_item("teh", 25)
	S.lapak._tulis_harga("w53", "teh"); S.lapak._tulis_harga("w33", "teh")
	S.pasar.s.berita.append({"kota": "w73", "jenis": "pesta", "sampai": S.hari + 4})
	ui.open("pasar", "w73")
	await _foto("beli")
	var p: Control = ui.panel
	await _pilih(p, "beras")
	await _tekan(p, "n_3")
	await _tekan(p, "n_3")
	var mau: int = mini(21, p._beli_maks("beras"))      # stok kota diacak
	ok(p.n == mau and mau > 1, "jumlah %d, dapat %d" % [mau, p.n])
	await _foto("beli_beras")
	var h: int = S.pasar.harga_beli("w73", "beras", mau)
	p.action.pressed.emit()
	ok(GS.stones == 2400 - h and GS.item_count("beras") == mau, "beli %d beras seharga %d" % [mau, h])
	await _tab(p, "Jual")
	await _pilih(p, "teh")
	await _tekan(p, "n_4")
	ok(S.lapak.s.buku.has("w73") and p.detail.get_children().any(func(x: Node) -> bool: return x is Label and x.text == "Yang kamu ingat"), "harga kota lain teringat di tab jual")
	for t in ["ke_lapak", "ke_pesanan", "ke_buku"]: ok(p.body.find_child(t, true, false) != null, "ada tombol " + t)
	await _foto("jual")
	var u: int = GS.stones; var jual: int = p.n
	h = S.pasar.harga_jual("w73", "teh", jual)
	p.action.pressed.emit()
	ok(h > 0 and GS.stones == u + h and GS.item_count("teh") == 25 - jual, "jual %d teh seharga %d" % [jual, h])
	await _tab(p, "Kios sekte")
	p._select(0)
	await _tekan(p, "harga_2")
	await _foto("kios")
	p.action.pressed.emit()
	ok(S.pasar.kios()[0].sisa > 0, "kios terisi")
	await _tab(p, "Karavan")
	S.kas.simpan_barang("inti_besi", 2)
	S.lapak.s.pesanan["w83"] = [{"no": 9001, "barang": "inti_besi", "n": 2, "bayar": 300, "jaminan": 30, "sampai": S.hari + 9, "pemesan": "Uji", "teks": "", "ambil": true, "kas": false}]
	ok(not "inti_besi" in S.pasar.barang("w83") and p._diterima("w83", "inti_besi") and not p._diterima("w73", "inti_besi"), "barang pesanan boleh dimuat walau pedagang di sana tidak membelinya")
	for t in ["ke_1", "ke_1", "jaga_1", "jaga_1", "jaga_1"]: await _tekan(p, t)
	for id in ["sutra", "sutra", "keramik"]: if p.body.find_child("m_%s_1" % id, true, false): await _tekan(p, "m_%s_1" % id)
	await _foto("karavan")
	p.action.pressed.emit()
	ok(S.pasar.karavan().size() == 1 and S.pasar.karavan()[0].murid.size() == 3, "karavan berangkat dengan 3 pengawal")
	p._select(1)
	await _foto("karavan_jalan")
	ui.close()
	for i in 284: S.murid.masukkan(S.murid.buat({"tahap": 14, "lahir": S.hari - 24 * 25}))
	ui.open("pasar", "w73")
	for t in ["Kios sekte", "Karavan"]:
		await _tab(ui.panel, t)
		ok(not ui.panel.rows.is_empty() and ui.panel.detail.get_child_count() > 3, "%s dengan %d murid" % [t, S.murid.semua().size()])
		await _foto("300_" + t.get_slice(" ", 0).to_lower())
	ui.close()
	ui.open("pasar", "w63")
	ok(ui.panel.bagian == "kios", "di rumah langsung kios")
	print("LULUS" if gagal == 0 else "GAGAL %d" % gagal)
	quit(gagal)
func Bus_ubah() -> void: root.get_node("Bus").sekte_berubah.emit()
func _pilih(p: Control, id: String) -> void:
	for i in p.rows.size(): if p.rows[i].id is String and p.rows[i].id == id: p.list.get_child(i).grab_focus()
	await process_frame
func _tekan(p: Control, t: String) -> void:
	var b := p.body.find_child(t, true, false) as Button
	if b == null: ok(false, "tombol tidak ada: " + t); return
	b.pressed.emit()
	await process_frame
	ok(root.gui_get_focus_owner() == p.body.find_child(t, true, false), "fokus tetap di " + t)
func _tab(p: Control, t: String) -> void:
	for b: Button in p.find_children("*", "Button", true, false): if b.text == t: b.button_pressed = true; b.pressed.emit()
	await process_frame
func _foto(t: String) -> void:
	await process_frame                 # fokus awal panel dipasang tertunda
	if dir == "": return
	for i in 12: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/pasar_%s.png" % [dir, t])
