extends SceneTree
## Bertahan di Morning Dew sebelum benua terbuka, keramaian pulau, bangunan rintis, dan Storm Wall.
## ./run.sh headless --fixed-fps 60 -s res://tests/uji_medan_pulau.gd [-- --only=serbuan,kalah,rintis,ramai]
## ... -- --seimbang=5     menang berapa kali per tingkat, dengan dan tanpa bantuan
## ./run.sh win --audio-driver Dummy -s res://tests/uji_medan_pulau.gd -- --dir=C:/x [--klasik]     potret dan ms per bingkai dengan dan tanpa Storm Wall
var gagal := 0
var arg := {}
var GS: Node
var S: Node
var W: Node
var B: Node
var main: Node
var usai: Array = []

func ok(c: bool, t: String) -> void:
	if not c: gagal += 1
	print("ok   " if c else "GAGAL ", t)

func _initialize() -> void:
	for a in OS.get_cmdline_user_args(): arg[a.trim_prefix("--").get_slice("=", 0)] = a.get_slice("=", 1)
	await process_frame
	GS = root.get_node("GS"); S = root.get_node("Sekte"); W = root.get_node("World"); B = root.get_node("Bus")
	GS.save_path = "user://uji_medan_pulau_%d.json" % OS.get_process_id()
	W.miring = not arg.has("klasik")
	B.pertempuran_usai.connect(func(h: Dictionary) -> void: if h.has("menang"): usai.append(h))
	main = load("res://core/main.tscn").instantiate()
	root.add_child(main); current_scene = main
	await process_frame
	if arg.has("dir"): await _potret()
	elif arg.has("seimbang"): await _seimbang(int(arg.seimbang))
	else: for f: String in arg.get("only", "serbuan,kalah,rintis,ramai").split(","): await call("_" + f)
	main.free()
	for x in ["", ".bak"]: DirAccess.remove_absolute(GS.save_path + x)
	print("LULUS" if gagal == 0 else "GAGAL %d" % gagal)
	quit(mini(1, gagal))

func _jalan(n: int) -> void: for i in n: paused = false; await process_frame
func _pl() -> Node2D: return get_first_node_in_group("player")
func _m() -> Node: return get_first_node_in_group("medan_perang")
## Dunia baru tepat di misi itu.
func _dunia(misi: String, tahap: int) -> void:
	main.start("api", false)
	GS.stage = tahap
	for id: String in ["api", "es", "petir"]: GS.skills[id] = 3
	GS.quest = GS.D.misi(misi)
	main.pergi("embun")
	main.ui.playing = true
	GS.hp = GS.max_hp(); GS.qi = GS.max_qi()
	usai.clear()
	await _jalan(3)
func _serbu(k: int) -> Node:
	S.terap({"serbuan_pulau": k})
	return _m()

func _bot(m: Node) -> void:
	var pl := _pl()
	pl.move_override = Vector2.ZERO
	if m.fase == "siap" and pl.position.distance_to(m.tengah) > 200.0: pl.position = m._titik(m.tengah - m.arah * 40.0)
	if m.fase != "tempur" or pl.dead: return
	var best := INF
	var e: Node2D
	for u: Node2D in m.pasukan[1]: if u.position.distance_to(pl.position) < best: best = u.position.distance_to(pl.position); e = u
	if e == null: return
	pl.aim_override = e.position
	if best > 24.0: pl.move_override = pl.position.direction_to(e.position)
	if best < 34.0: pl.attack()
	if best < 90.0 and Engine.get_process_frames() % 14 == 0: pl.cast(["api", "es", "petir"].pick_random())
	if GS.hp < GS.max_hp() * 0.35 and Engine.get_process_frames() % 150 == 0: GS.hp = minf(GS.max_hp(), GS.hp + GS.max_hp() * 0.4)
func _sampai_usai(m: Node) -> float:
	var t := 0.0
	while usai.is_empty() and t < 200.0:
		_bot(m)
		await _jalan(1)
		t += root.get_process_delta_time()
	return t

func _serbuan() -> void:
	await _dunia("obor_di_pantai", 14)
	var m := _serbu(1)
	ok(m.fase == "siap" and m.info.lawan.prajurit == 18, "efek adegan menyusun barisan di pulau")
	ok(not S.aktif() and S.perang.jalan().is_empty(), "tanpa benua dan tanpa Sekte.perang")
	for u: Node2D in m.pasukan[0] + m.pasukan[1]: if W.blocked(u.position): ok(false, "petarung lahir di dalam rintangan"); break
	ok(W.tempat.pantai_timur.distance_to(m.tengah) < 330.0, "penunjuk misi mengantar sampai ke barisan (%d px)" % W.tempat.pantai_timur.distance_to(m.tengah))
	_pl().position = W.spawn
	print("     medan %d px dari sekte" % W.spawn.distance_to(m.tengah))
	if W.spawn.distance_to(m.tengah) > 340.0:
		m._waktu = 90.0; m.tunggu = 99.0
		await _jalan(5)
		ok(m.fase == "siap" and main.root.get_node("Entities/Enemies").auto, "barisan menunggu pemain selama apa pun, siluman tetap lahir")
	GS.save_game()
	main.start("", true)
	await _jalan(3)
	m = _m()
	ok(m.fase == "siap" and m.info.tingkat == 1, "sesudah dimuat serbuannya masih menunggu")
	var awal: int = S.hitung("rintis:bertahan")
	var t := await _sampai_usai(m)
	ok(usai.size() == 1 and usai[0].menang, "serbuan kecil dimenangkan dalam %.0f detik" % t)
	ok(S.hitung("rintis:bertahan") == awal + 1 and not GS.counts.has("serbuan_pulau"), "tercatat sekali")
	await _jalan(660)
	ok(m.fase == "" and usai.size() == 1 and main.root.get_node("Entities/Enemies").auto, "medan bersih, tidak berulang")

func _kalah() -> void:
	await _dunia("serbuan", 22)
	var m := _serbu(2)
	ok(W.spawn.distance_to(m.tengah) < 330.0, "serbuan besar di depan gerbang (%d px)" % W.spawn.distance_to(m.tengah))
	while m.fase == "siap": _bot(m); await _jalan(1)
	var daya: float = m._awal[1]
	for i in 2:
		_pl()._lose(GS.max_hp() * 9.0, "phys")
		_pl()._respawn()
	ok(usai.size() == 1 and not usai[0].menang and GS.counts.serbuan_pulau == 2, "roboh dua kali: kalah, serbuannya belum selesai")
	m._waktu = 9.0; m._ulang = 0.5
	await _jalan(60)
	ok(m.fase == "siap" and m._awal[1] < daya, "penyerang datang lagi, sedikit lebih ringan")
	while m.fase == "siap": _bot(m); await _jalan(1)
	main.pergi("lentera")
	await _jalan(3)
	ok(_m().fase == "" and not S.samar._tempur, "keluar peta: barisan bubar")
	main.pergi("embun")
	await _jalan(3)
	ok(_m().fase == "siap" and GS.counts.serbuan_pulau == 2, "pulang: serbuannya menunggu lagi")
	GS.quest = GS.D.misi("serbuan") + 1
	main.pergi("embun")
	await _jalan(3)
	ok(_m().fase == "" and not GS.counts.has("serbuan_pulau"), "misinya sudah lewat: tidak ditagih lagi")

func _rintis() -> void:
	await _dunia("pagar", 12)
	var b := func(id: String) -> Array: return W.buildings.filter(func(x: Dictionary) -> bool: return x.get("rintis", "") == id)
	for id: String in ["dapur", "kebun", "bale", "gerbang"]:
		if not W.tempat.has("rintis_" + id): ok(false, "peta belum punya rintis_" + id); continue
		ok(b.call(id).size() == 1 and b.call(id)[0].art == "rintis_%s_%d" % [id, S.rintis.lv(id)] and W.blocked(W.tempat["rintis_" + id]), id + " berdiri dan padat")
		ok(root.get_node("Art").has(b.call(id)[0].art), "gambarnya ada: " + b.call(id)[0].art)
	var badai: Node2D = main.root.get_node("StormWall")
	ok(badai.visible, "Storm Wall ada di timur pulau")
	var tertutup := 0
	for y in 256: for x in range(int((badai._ujung - badai._lebar() * 0.6) / 16.0), 252): tertutup += int(W.water[y * 256 + x] <= 0.0 and W.ground[y * 256 + x] != W.G.BRIDGE)
	ok(tertutup == 0, "badainya hanya menutup laut (%d petak)" % tertutup)
	badai._tebal = -1.0
	GS.quest = GS.D.misi("pagi_lagi")
	badai._ukur()
	ok(not badai.visible, "enam nadi pulih: Storm Wall hilang")
	GS.quest = GS.D.misi("pagar")
	badai._ukur()
	var lama: int = S.rintis.lv("kebun")
	var o: Dictionary = S.rintis.ongkos("kebun")
	for k: String in o:
		if k == "stone": GS.stones += int(o[k])
		else: GS.add_item(k, int(o[k]))
	var r: Dictionary = S.rintis.bangun("kebun")
	await _jalan(3)
	ok(r.ok and b.call("kebun").size() == 1 and b.call("kebun")[0].art == "rintis_kebun_%d" % (lama + 1), "gambar berganti sesudah dibangun %s" % r.why)

func _ramai() -> void:
	await _dunia("pagar", 12)
	for peta: String in ["lentera", "kabut", "pasir"]:
		W.tod = 0.45
		main.pergi(peta)
		call_group("weather", "force", "cerah", 9999.0)
		await _jalan(120)
		var R: Node = get_first_node_in_group("ramai")
		var luar: Array = R._orang.filter(func(x: Object) -> bool: return x.ada)
		ok(luar.size() >= 12, "%s: %d orang di jalan sebelum benua terbuka" % [peta, luar.size()])
		ok(luar.all(func(x: Object) -> bool: return not W.blocked(x.pos)), peta + ": tidak ada yang di dalam dinding")
		if luar.is_empty(): continue
		var x: Object = luar[0]
		x.jenis = "warga"; x.peran = "rute"
		var kata := {}
		for i in 300: kata[R._jawab(x)] = true
		ok(R.Kata.BADAI[clampi(ceili(S.rintis.badai() * 3.0), 0, 3)].any(func(t: String) -> bool: return kata.has(t)) and R.Kata.PULAU[peta][0][1].any(func(t: String) -> bool: return kata.has(t)), peta + ": warga membahas badai dan pulaunya")
		ok(not R.Kata.WARGA.slice(0, 2).any(func(t: String) -> bool: return kata.has(t)), peta + ": tidak memakai ucapan benua")
	var K: Script = load("res://actors/ramai_kata.gd")
	for p: String in K.PULAU: for c: Array in K.PULAU[p]: for s: String in c[0].split(" & ", false): ok(GS.D.misi(s.get_slice(":", 1)) >= 0, "syarat ucapan " + s) if GS.D.misi(s.get_slice(":", 1)) < 0 else null

func _seimbang(n: int) -> void:
	for k: Array in [["obor_di_pantai", 14, 1], ["serbuan", 22, 2]]:
		var menang := 0
		for i in n:
			await _dunia(k[0], k[1])
			var m := _serbu(k[2])
			var t := await _sampai_usai(m)
			menang += int(usai.size() == 1 and usai[0].menang)
			print("  tingkat %d #%d %s %.0f dtk  daya %.2f  semangat %.0f/%.0f jatuh %d  roboh oleh pemain %d" % [k[2], i, usai[0].menang if usai else "?", t, m._awal[0] / m._awal[1], m.semangat[0], m.semangat[1], m._jatuh, m.ukur.oleh_pemain])
		print("tingkat %d: menang %d dari %d" % [k[2], menang, n])

func _foto(t: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/pulau_%s%s.png" % [arg.dir, t, "_klasik" if arg.has("klasik") else ""])
func _laju(n: int) -> float:
	await _jalan(30)
	var t := Time.get_ticks_usec()
	await _jalan(n)
	return (Time.get_ticks_usec() - t) / 1000.0 / n
func _potret() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await _dunia("pagar", 14)
	W.tod = 0.42
	call_group("weather", "force", "cerah", 9999.0)
	_pl().position = W.lapang(W.tempat.get("pantai_timur", Vector2(3700, 2048)))
	await _jalan(60)
	await _foto("badai")
	_pl().position = W.tempat.dermaga_timur
	await _jalan(60)
	await _foto("dermaga")
	var b: Node2D = main.root.get_node("StormWall")
	for i in 3:
		b.show(); b.set_process(true)
		var ada := await _laju(150)
		b.hide(); b.set_process(false)
		print("Storm Wall: %.2f ms per bingkai, tanpa %.2f" % [ada, await _laju(150)])
	b.show(); b.set_process(true)
	_pl().position = W.lapang(W.tempat.get("rintis_dapur", W.spawn) + Vector2(0, 24))
	await _jalan(60)
	await _foto("rintis")
	var m := _serbu(1)
	while m.fase == "siap": _bot(m); await _jalan(1)
	while m.fase == "tempur" and m._waktu < 4.0: _bot(m); await _jalan(1)
	await _foto("serbuan")
	GS.quest = GS.D.misi("jembatan")
	main.pergi("langit")
	_pl().position = W.lapang(W.tempat.get("tepi_timur", Vector2(3800, 1200)))
	await _jalan(60)
	await _foto("langit")
