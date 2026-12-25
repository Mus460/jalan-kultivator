extends SceneTree
## Wilayah aman, tidur, dan murid penjaga. ./run.sh headless --fixed-fps 60 -s res://tests/uji_tidur.gd   (jendela: -- --dir=<folder> menyimpan potret)
var gagal := 0
var dir := ""
func ok(c: bool, t: String) -> void:
	print("  ok    " if c else "GAGAL ", t)
	if not c: gagal += 1
func tunggu(d := 0.2) -> void: await create_timer(d, true).timeout
func foto(n: String) -> void:
	if dir == "": return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(dir + "/" + n + ".png")
func tekan(k: Key) -> void:
	for d in [true, false]:
		var e := InputEventKey.new()
		e.keycode = k; e.physical_keycode = k; e.pressed = d
		Input.parse_input_event(e)
		await process_frame
	await tunggu(0.15)
func _initialize() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--dir="): dir = a.trim_prefix("--dir=")
	create_timer(200.0, true).timeout.connect(func() -> void: print("GAGAL waktu habis"); quit(1))
	await process_frame
	var GS := root.get_node("GS"); var W := root.get_node("World"); var S := root.get_node("Sekte")
	GS.save_path = "user://uji_tidur_%d.json" % OS.get_process_id()
	var main: Node = load("res://core/main.tscn").instantiate()
	root.add_child(main); current_scene = main
	await tunggu(0.4)
	var ui: Node = main.ui
	ui.cfg_path = "user://uji_tidur_%d.cfg" % OS.get_process_id()
	ui.cfg.jeda = false
	main.start("api", false)
	await tunggu(0.5)
	ui.close()
	await tunggu()
	ui.pembuka = false
	GS.quest = GS.D.misi("tugas_pertama")
	GS.tunda = ""
	GS.stage = 6
	var pl: Node2D = get_first_node_in_group("player")
	pl.set("_inv", 1e9)
	var E: Node = main.root.get_node("Entities/Enemies")
	E.set_physics_process(false)
	E.player = pl
	# wilayah aman: berdiri di empat sisi halaman, siang dan malam
	var kotak: Rect2 = W.situs[0].kotak
	for jam: float in [0.4, 0.95]:
		W.tod = jam
		for p: Vector2 in [kotak.position, kotak.end, Vector2(kotak.end.x, kotak.position.y), Vector2(kotak.position.x, kotak.end.y)]:
			for e in E.list.duplicate(): e.free()
			for k in 60: E._spawner(4.0, p)
			ok(E.list.all(func(e: Node2D) -> bool: return not W.aman(e.position, 4 * 16.0)), "sudut %s jam %.2f: %d monster, semuanya di luar pagar" % [p / 16.0, jam, E.list.size()])
			ok(E.list.size() <= 9, "tidak berlebihan")
	for e in E.list.duplicate(): e.free()
	pl.position = W.lapang(kotak.position + Vector2(kotak.size.x - 40, kotak.size.y * 0.5))
	pl.meditating = true
	for k in 60: E._spawner(4.0, pl.position)
	ok(E.list.is_empty(), "semedi di dekat sekte tidak didatangi monster baru")
	ok(E.in_sanctuary(pl.position) and not E.player_ok(), "pengejar berbalik di pinggir halaman")
	# tidur
	W.tod = 0.35
	pl._calm = 99.0
	await tunggu(0.3)
	ok(ui.hud.titik.is_empty() and "tengah hari" in ui.hud.state_lbl.text, "pagi belum mengantuk (%s)" % ui.hud.state_lbl.text)
	W.tod = 0.6
	await tunggu(0.3)
	ok(ui.hud.titik == ["tidur"] and ui.hud.prompt.visible, "tawaran tidur (%s)" % ui.hud.prompt_text)
	await foto("tidur_tawar")
	GS.hp = 5.0
	var hari: int = W.day
	var xp: float = GS.xp
	await tekan(KEY_E)
	await tunggu(2.4)
	ok(W.day == hari + 1 and absf(W.tod - 0.25) < 0.02 and S.hari == W.day, "bangun besok pagi (hari %d jam %.2f)" % [W.day, W.tod])
	ok(GS.hp > GS.max_hp() * 0.99 and GS.xp < xp + GS.xp_need() * 0.05 and not paused and not pl.meditating, "segar, tanpa Cultivation, dunia berjalan lagi")
	ok(S.tidur(pl.position).sebab != "" and W.day == hari + 1, "tidak bisa tidur dua kali berturut-turut")
	W.tod = 0.6
	ok(S.tolak_tidur(kotak.end + Vector2(900, 900)) != "", "tidak bisa tidur di alam liar")
	W.tod = 0.1
	S.tidur(pl.position)
	ok(W.day == hari + 1 and W.tod == S.FAJAR, "tidur sebelum fajar tidak melompati hari")
	W.tod = 0.6
	ui.open("rintis", "murid")
	await tunggu(0.3)
	ok(ui.panel.find_child("tidur", true, false) != null, "tombol tidur di halaman Morning Dew")
	var bawah: float = ui.panel.detail.get_global_rect().end.y
	ok(bawah <= ui.panel.frame.get_global_rect().end.y - 20.0, "semua tugas muat di layar (%.0f)" % bawah)
	await foto("halaman_murid")
	ui.close()
	await tunggu()
	# murid penjaga
	GS.quest = GS.D.misi("tugas_pertama") + 1
	GS.tunda = ""
	S.rintis._murid("fangyu").tahap = 9
	ui.open("rintis", "buru")
	await tunggu(0.3)
	ok(ui.panel.detail.get_global_rect().end.y <= ui.panel.get_viewport_rect().size.y - 20.0, "perburuan muat di layar")
	await foto("perburuan")
	ui.close()
	await tunggu()
	GS.segarkan_warga()
	S.rintis.suruh("fangyu", "jaga")
	await tunggu(0.5)
	var J: Node = main.root.get_node("Entities/Penjaga")
	ok(J.get_child_count() == 1 and W.npcs.filter(func(n: Dictionary) -> bool: return n.id == "fangyu").size() == 1, "Fang Yu berjaga, tidak kembar")
	E.set_physics_process(true); E.auto = false
	var a: Node2D = J.get_child(0)
	var kena := [0]
	root.get_node("Bus").enemy_killed.connect(func(_a: Variant, _b: Variant, _c: Variant) -> void: kena[0] += 1)
	pl.position = W.lapang(a.position + a.position.direction_to(W.spawn) * 60.0)
	var batu: int = GS.stones
	xp = GS.xp
	var w: Node2D = E.spawn("wolf", W.lapang(a.position + W.spawn.direction_to(a.position) * 50.0), 3)
	await tunggu(1.2)
	await foto("jaga")
	for i in 60: if is_instance_valid(w): await tunggu(0.25)
	ok(not is_instance_valid(w), "serigala diusir penjaga")
	ok(kena[0] == 0 and GS.stones == batu and GS.xp <= xp + 1.0, "tanpa jarahan dan Cultivation")
	S.rintis.s.murid.fangyu.sampai = 0
	await tunggu(0.3)
	ok(J.get_child_count() == 0 and W.npcs.any(func(n: Dictionary) -> bool: return n.id == "fangyu" and not n.has("ikut")), "selesai berjaga, kembali ke tempatnya")
	var inti: int = GS.item_count("core")
	ok(S.rintis.ambil("fangyu").ok and GS.item_count("core") == inti + S.rintis.hasil("jaga").core, "hasilnya diterima")
	# Cloudrest
	GS.quest = GS.D.QUESTS.size() - 1
	GS.tunda = ""
	main.pergi("w63")
	await tunggu(0.6)
	S.berdiri = true
	S.hari = W.day
	for i in 5: S.murid.masukkan(S.murid.buat({"tahap": 5, "lahir": S.hari - 24 * 25}))
	S.kas.masuk(5000, "cerita")
	await tunggu(0.5)
	J = main.root.get_node("Entities/Penjaga")
	ok(J.get_child_count() == 3, "tiga murid menjaga Cloudrest (%d)" % J.get_child_count())
	var kulit: int = S.kas.gudang("kulit")
	S.murid._hasil_jaga()
	ok(S.kas.gudang("kulit") == kulit + 3, "hasil buruan masuk gudang")
	pl = get_first_node_in_group("player")
	pl.position = W.lapang(J.get_child(0).position + J.get_child(0).position.direction_to(W.spawn) * 40.0)
	await tunggu(1.5)
	await foto("jaga_benua")
	print("LULUS" if gagal == 0 else "%d GAGAL" % gagal)
	quit(mini(gagal, 1))
