extends "res://ui/uji_tata.gd"
## Layar fitur pulau: halaman Morning Dew, pasar pulau sebelum benua, peta dunia, petunjuk. Tata letak diperiksa di tiap ukuran.
## ./run.sh headless -s res://tests/uji_ui_rintis.gd [-- --sentuh] ; dengan jendela dan --dir=C:/x gambarnya disimpan.
var S: Node

func misi(id: String) -> void: gs.quest = gs.D.misi(id)
func tutup() -> void:
	ui.back = ""
	if ui.kind != "": ui.close()
	await wait(0.15)
## check() menelusuri semua tombol, jadi pilihannya berpindah: kembali ke baris pertama.
func awal() -> void:
	ui.panel.sel = 0
	ui.panel._segar(true)
	await process_frame; await process_frame
func tab(t: String) -> void:
	for b: Button in ui.panel.find_children("*", "Button", true, false): if b.text == t: b.button_pressed = true; b.pressed.emit(); return
	bad("tab %s tidak ada" % t)
func tab_ada() -> Array: return ui.panel.TAB.filter(func(t: Array) -> bool: return ui.panel.find_children("*", "Button", true, false).any(func(b: Button) -> bool: return b.text == t[1])).map(func(t: Array) -> String: return t[0])

func _run() -> void:
	create_timer(400.0, true).timeout.connect(func() -> void: print("GAGAL waktu habis"); quit(1))
	await process_frame
	gs = root.get_node("GS"); world = root.get_node("World"); bus = root.get_node("Bus"); S = root.get_node("Sekte")
	gs.save_path = "user://uji_layar_%d.json" % OS.get_process_id()
	var main: Node = load("res://core/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	await wait(0.4)
	ui = main.ui
	ui.cfg_path = "user://uji_layar_%d.cfg" % OS.get_process_id()
	ui.cfg.jeda = false
	main.start("api", false)
	await wait(0.5)
	ui.close()
	var pl: Node2D = get_first_node_in_group("player")
	pl.set("_inv", 9999.0)
	var liar: Node = main.root.get_node("Entities/Enemies")
	liar.auto = false
	for e in get_nodes_in_group("enemies"): e.free()
	var tenang := func() -> void: pl._calm = 99.0; ui.hud.hint._walked = 99.0; ui.hud.hint._tick = 0.0
	# sebelum fitur pertama
	tag = "awal"
	await key(KEY_G)
	ok(ui.kind == "" and not ui.hud.g_btn.visible, "belum ada halaman sekte sebelum atap_bocor")
	ui.open("map"); await key(KEY_TAB)
	ok(ui.kind == "layar" and ui.panel.action == null, "Tab dari peta: melihat peta dunia tanpa berlayar")
	await check("30_peta_dunia_awal", 0.2)
	await key(KEY_TAB)
	ok(ui.kind == "map", "Tab kembali ke peta daerah")
	await tutup()
	# bangunan
	misi("atap_bocor"); gs.stage = 1
	tenang.call()
	await wait(0.4)
	ok(ui.hud.hint.cur == "pohon", "Dao Point pertama lebih dulu (%s)" % ui.hud.hint.cur)
	await key(KEY_Y); await wait(0.2); await tutup()
	tenang.call()
	await wait(0.4)
	ok(ui.hud.hint.cur == "rintis_bangun", "petunjuk bangunan (%s)" % ui.hud.hint.cur)
	ok(ui.hud.g_btn.visible, "tombol sekte di HUD")
	await check("31_petunjuk", 0.2, false)
	await key(KEY_G)
	ok(ui.kind == "rintis" and tab_ada() == ["bangun"], "G membuka Morning Dew, baru satu tab")
	await check("32_bangunan_rusak", 0.2)
	ok(ui.panel.action.disabled, "bahan belum ada = tombol mati")
	for b: String in S.rintis.ongkos("dapur"): gs.add_item(b, 200)
	await awal()
	ui.panel.action.pressed.emit()
	ok(S.rintis.lv("dapur") == 1 and "Tingkat 1" in ui.panel.rows[0].right, "dapur diperbaiki lewat layar")
	misi("serigala")      # adegan penutup misinya jangan menyela
	gs.tunda = ""
	await key(KEY_G)
	ok(ui.kind == "", "G menutup")
	tenang.call()
	await wait(0.4)
	ok(ui.hud.hint.cur != "rintis_bangun", "petunjuk hilang sesudah dibuka")
	if world.tempat.has("rintis_kebun"):
		pl.position = world.tempat.rintis_kebun + Vector2(0, 8)
		await wait(0.3)
		ok(ui.hud.titik == ["rintis", "kebun"], "petunjuk E di depan kebun (%s)" % [ui.hud.titik])
		await key(KEY_E)
		ok(ui.kind == "rintis" and ui.panel.rows[ui.panel.sel].id == "kebun", "E membuka bangunannya")
		await tutup()
	else: print("LEWAT tempat rintis_kebun belum ada di peta")
	# semua tab
	misi("surat_tiga_ketua")
	gs.bendera.erase("benua")
	S.rintis.siap()
	for id: String in gs.D.ITEMS: if id != "stone": gs.inv[id] = 40
	gs.stones = 5000
	ui.open("rintis")
	ok(tab_ada() == ["bangun", "murid", "buru", "karavan", "sekutu"], "lima tab sesudah semua fitur terbuka")
	await check("33_bangunan", 0.2)
	tab("Murid"); await check("34_murid", 0.2)
	await awal()
	ui.panel.detail.find_children("*", "Button", true, false)[0].pressed.emit()
	ok(S.rintis.murid()[0].tugas == "kebun", "tugas diberikan")
	await check("35_murid_pergi")
	S.rintis.s.murid.fangyu.sampai = 0
	S.rintis.tiba()
	await awal()
	ui.panel.action.pressed.emit()
	ok(S.rintis.murid()[0].tugas == "" and S.rintis.hitung("rintis:tugas") >= 1, "hasil diterima")
	S.rintis._murid("fangyu").tahap = 12
	tab("Perburuan"); await check("35b_perburuan", 0.2)
	await awal()
	ui.panel.detail.find_children("*", "Button", true, false)[0].pressed.emit()
	ok(S.rintis.murid()[0].tugas == "bos:wolfking", "Fang Yu berangkat melawan bos")
	await check("35c_sedang_dilawan", 0.2)
	S.rintis.s.murid.fangyu.merge({"sampai": 0, "menang": false}, true)
	S.rintis.tiba()
	tab("Murid"); await check("35d_terluka", 0.2)
	S.rintis.s.murid.fangyu.sampai = 0
	S.rintis.tiba()
	tab("Karavan"); await check("36_karavan", 0.2)
	await awal()
	var punya: int = gs.stones
	ui.panel.action.pressed.emit()
	ok(S.rintis.karavan().size() == 1 and gs.stones < punya, "karavan berangkat")
	await check("37_karavan_jalan")
	tab("Sekutu"); await check("38_sekutu", 0.2)
	await awal()
	var hub: int = S.rintis.hubungan("lentera")
	ui.panel.action.pressed.emit()
	ok(S.rintis.hubungan("lentera") > hub, "hadiah menaikkan hubungan")
	var t: Button = ui.panel.body.find_child("topeng", true, false)
	t.pressed.emit()
	ok(S.rintis.menyamar() and t.text == "Lepas topeng", "topeng dipasang dari halaman")
	await tutup()
	await wait(0.3)
	ok(ui.hud.samar_btn.visible, "tanda bertopeng di HUD")
	await check("39_hud_topeng", 0.2, false)
	S.rintis.samar_pulau(false)
	# kota pulau sebelum benua
	misi("tikar_pertama")
	for id: String in gs.D.ITEMS: if not id in S.pasar.barang("lentera"): gs.inv.erase(id)
	main.pergi("lentera")
	await wait(1.0)
	await tutup()
	pl = get_first_node_in_group("player"); pl.set("_inv", 9999.0)
	tag = "lentera"
	ok(world.peta == "lentera" and not S.aktif() and S.dagang(), "di kota pulau, benua masih tertutup")
	for k: String in ["pasar", "papan"]:
		if not world.tempat.has(k): print("LEWAT tempat %s belum ada di lentera" % k); continue
		world.npcs.clear()
		pl.position = world.tempat[k]
		await wait(0.3)
		await key(KEY_E)
		ok(ui.kind == ("pasar" if k == "pasar" else "pesanan"), "E di %s membuka layarnya (%s)" % [k, ui.kind])
		await tutup()
	gs.bendera.kenalan_pasar = true
	ui.open("pasar", "lentera"); await check("40_pasar", 0.2)
	await awal()
	punya = gs.stones
	ui.panel.action.pressed.emit()
	ok(gs.stones < punya, "membeli di pasar pulau")
	tab("Jual"); await check("41_jual")
	ui.open("pesanan", "lentera", "pasar"); await check("42_pesanan", 0.2)
	ok(ui.panel.rows.size() > 0, "papan pesanan pulau berisi")
	ui.open("buku", "lentera", "pasar"); await check("43_buku", 0.2)
	for b: String in ["Ingatan harga", "Langganan", "Nama dagang"]: tab(b); await check("43_buku_" + b.left(4))
	ui.open("lapak", "lentera"); await check("44_lapak", 0.2)
	ui.panel._pilihkan()
	ui.panel._mulai()
	ok(S.lapak.s.sesi.get("kota", "") == "lentera", "lapak dibuka di pulau")
	await check("45_lapak_jaga", 0.6, false)
	S.lapak.tutup()
	ui.panel.fase = "usai"
	await tutup()
	# perahu: badai menipis, benua muncul
	misi("titik_api")
	ui.open("layar"); await check("46_layar_menipis", 0.2)
	ok(is_equal_approx(S.rintis.badai(), 1.0 / 6.0 * (6 - S.rintis.nadi())), "badai menurut nadi")
	await tutup()
	misi("seberang"); gs.bendera.benua = true
	ui.open("layar"); await check("47_layar_benua", 0.2)
	ok(ui.panel.find_children("*", "Button", true, false).any(func(b: Button) -> bool: return b.text == gs.D.PETA.w83.nama), "pelabuhan benua muncul dengan namanya")
	await tutup()
	S.berdiri = true
	ui.open("sekte"); await check("48_sekte", 0.2)
	tab("Morning Dew")
	ok(ui.kind == "rintis" and ui.back == "sekte", "Morning Dew tetap terbuka dari halaman sekte")
	print("%d kendali diperiksa" % checks)
	print("GAGAL: %d" % fails if fails else "LULUS")
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(gs.save_path + x)
	DirAccess.remove_absolute(ui.cfg_path)
	quit(1 if fails else 0)
