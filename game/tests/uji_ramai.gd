extends SceneTree
## Orang lalu-lalang: tidak ada yang di dalam dinding, jam dan cuaca berlaku, murid sungguhan menurut tugasnya, menyingkir, kagum, dan pembeli lapak.
## ./run.sh headless --fixed-fps 60 -s res://tests/uji_ramai.gd [-- --only=kota,sekte]
## Gambar: ./run.sh win -s res://tests/uji_ramai.gd -- --dir=C:/x [--only=foto_kota,foto_sekte,foto_kosong,laju]
var gagal := 0
var dir := ""
var W: Node
var GS: Node
var S: Node
var main: Node
var R: Node2D
func ok(c: bool, t: String) -> void:
	if not c: gagal += 1
	print("ok   " if c else "GAGAL ", t)
func _initialize() -> void:
	var only: PackedStringArray = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--dir="): dir = a.substr(6)
		if a.begins_with("--only="): only = a.substr(7).split(",")
	if dir != "": DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	await process_frame
	W = root.get_node("World"); GS = root.get_node("GS"); S = root.get_node("Sekte")
	GS.save_path = "user://save_uji_ramai.json"
	main = load("res://core/main.tscn").instantiate()
	root.add_child(main); current_scene = main
	await process_frame
	main.start("api", false)
	GS.stage = 20
	GS.bendera["benua"] = true
	if "--klasik" in OS.get_cmdline_user_args(): W.miring = false
	for f: String in (only if not only.is_empty() else ["kota", "tingkah", "sekte"] if dir == "" else ["foto_kota", "foto_sekte", "foto_kosong", "laju"]): await call("_" + f)
	print("LULUS" if gagal == 0 else "GAGAL %d" % gagal)
	main.queue_free()
	await process_frame
	quit(mini(gagal, 1))

func _ke(peta: String, tod := 0.45) -> void:
	W.tod = tod
	main.pergi(peta)
	W.tod = tod
	R = get_first_node_in_group("ramai")
	if R == null:      # main.gd belum memanggilnya
		R = load("res://actors/ramai.gd").new()
		R.name = "Ramai"
		main.root.get_node("Entities").add_child(R)
	await _bingkai(25)
	_cerah()
func _cerah() -> void: call_group("weather", "force", "cerah", 9999.0); W.rain = 0.0
func _bingkai(n: int) -> void: for i in n: await process_frame
func _pemain() -> Node2D: return get_first_node_in_group("player")
func _luar(jenis := "") -> Array: return R._orang.filter(func(o: Object) -> bool: return o.ada and (jenis == "" or o.jenis == jenis))
func _di_dinding() -> int: return R._orang.filter(func(o: Object) -> bool: return o.ada and W.blocked(o.pos) and not R._dalam.has(W.tile(o.pos)) and _sebut(o)).size()
func _sebut(o: Object) -> bool:
	var i: int = W.idx(W.tile(o.pos))
	print("     di dinding: ", [o.jenis, o.peran, o.pos, o.jalur.size(), o.t, "solid", W.solid[i], "cliff", W.cliff[i], "obj", W.obj[i], "grid", R._grid.is_point_solid(W.tile(o.pos))])
	return true

func _kota() -> void:
	for peta: String in ["w33", "w73", "w43", "w83", "w32"]:
		await _ke(peta)
		var siang := _luar().size()
		ok(siang >= 25, "%s siang ramai: %d orang" % [peta, siang])
		var dari := {}
		for o in R._orang: dari[o] = o.pos
		var dinding := 0
		for i in 12:
			await _bingkai(40)
			dinding += _di_dinding()
		ok(dinding == 0, "%s: tidak ada yang di dalam dinding (%d)" % [peta, dinding])
		var jalan: int = R._orang.filter(func(o: Object) -> bool: return dari.get(o, o.pos).distance_to(o.pos) > 20.0).size()
		ok(jalan >= siang / 4, "%s: %d dari %d berpindah" % [peta, jalan, siang])

func _tingkah() -> void:
	await _ke("w73")
	var siang := _luar("warga").size()
	call_group("weather", "force", "hujan", 9999.0)
	for i in 30: W.rain = 0.8; await _bingkai(20)
	ok(_luar("warga").size() < siang * 0.8, "hujan: %d dari %d warga masih di luar" % [_luar("warga").size(), siang])
	ok(_luar().any(func(o: Object) -> bool: return o.bawa == 2 or o.bawa == 3), "ada yang berpayung")
	_cerah()
	await _ke("w73", 0.95)
	ok(_luar("warga").size() < siang * 0.5, "malam: %d warga" % _luar("warga").size())
	ok(not _luar("prajurit").is_empty(), "prajurit tetap berjaga malam")
	await _ke("w73")
	# kabar kota
	S.pasar.s.berita = [{"kota": "w73", "jenis": "wabah", "sampai": S.hari + 5}]
	R._suasana()
	ok(R._kabar == "wabah" and R._aktif < 0.6, "wabah membuat jalan sepi")
	S.pasar.s.berita = []
	# kagum pada aura, tidak saat menyamar
	var pl := _pemain()
	GS.stage = 40
	R._suasana()
	var o: Object = _taruh_dekat(pl)
	await _bingkai(20)
	ok(o.tahan > 0.0, "orang berhenti melihat aura")
	S.samar.s.topeng = "pengemis"
	R._suasana()
	ok(R._undak == 0 and R._topeng == "pengemis", "menyamar: aura tidak terasa")
	S.samar.s.topeng = ""
	# obrolan ikut keadaan
	for c: Array in R.Kata.CERITA: ok(GS.D.misi(c[0].get_slice(":", 1)) >= 0 or c[0] == "tamat2", "syarat obrolan cerita " + c[0])
	o.jenis = "warga"; o.peran = "rute"
	var misi: int = GS.quest
	GS.quest = GS.D.misi("wasiat") + 1
	R._suasana()
	var kata := {}
	for i in 400: kata[R._jawab(o)] = true
	ok(R.Kata.CERITA.any(func(c: Array) -> bool: return c[0] == "sesudah:wasiat" and c[1].all(func(t: String) -> bool: return kata.has(t))) and not R.Kata.CERITA[0][1].any(func(t: String) -> bool: return kata.has(t)), "warga membahas kejadian terbaru saja")
	GS.quest = misi
	# memberi jalan
	o = _taruh_dekat(pl)
	o.kagum = 99.0; o.jalur.clear(); o.t = 99.0; o.tahan = 0.0
	o.pos = pl.position + Vector2(2, 0)
	await _bingkai(40)
	ok(o.pos.distance_to(pl.position) > 10.0, "memberi jalan pada pemain")
	# menyapa
	o.pos = R._dekat(pl.position + Vector2(20, 0)); o.t = 99.0; o.jalur.clear()
	R._hitung = 4
	R._bidik = o
	R.sapa(o)
	ok(o.ucap != "" and o.tahan > 0.0, "menjawab: " + o.ucap)
	R._bidik = o
	o.ucap = ""
	for t: Key in [KEY_E, KEY_T]:
		R._gedung = t == KEY_T
		o.ucap = ""
		var ev := InputEventKey.new(); ev.pressed = true; ev.physical_keycode = t; ev.keycode = t
		R._bidik = o
		R._unhandled_input(ev)
		ok(o.ucap != "", "tombol %s menyapa" % OS.get_keycode_string(t))
	# bahaya
	await _bingkai(20)
	var dekat: Array = _luar("warga").filter(func(x: Object) -> bool: return x.pos.distance_to(pl.position) < 130.0)
	root.get_node("Bus").explosion.emit(pl.position, 40.0, "api")
	await _bingkai(30)
	ok(dekat.size() > 0 and dekat.all(func(x: Object) -> bool: return x.takut > 0.0 or not x.ada or not x.tampak), "%d warga lari dari ledakan" % dekat.size())
	# pembeli lapak, juga saat dijeda
	var hasil := {}
	R.pembeli_tiba.connect(func(id: int) -> void: hasil["tiba"] = id)
	R.pembeli_pergi.connect(func(id: int) -> void: hasil["pergi"] = id)
	var titik: Vector2 = R._dekat(W.spawn + Vector2(40, 30))
	var id: int = R.undang(titik, {"lembar": "o_bangsawan1"})
	paused = true
	for i in 900:
		await process_frame
		if hasil.has("tiba"): break
	ok(hasil.get("tiba", 0) == id and R.posisi(id).distance_to(titik) < 4.0, "pembeli sampai di lapak")
	R.pulangkan(id, "Terima kasih, ya.")
	for i in 900:
		await process_frame
		if hasil.has("pergi"): break
	paused = false
	ok(hasil.get("pergi", 0) == id and R.posisi(id) == Vector2.INF, "pembeli pulang")
	root.get_node("Bus").pertempuran.emit({})
	for i in 30: await _bingkai(20)
	ok(_luar().size() < 15, "pertempuran mengosongkan jalan: %d" % _luar().size())
	root.get_node("Bus").pertempuran_usai.emit({})

func _taruh_dekat(pl: Node2D) -> Object:
	var o: Object = _luar("warga").filter(func(x: Object) -> bool: return not x.masuk)[0]
	o.pos = R._dekat(pl.position + Vector2(24, 0))
	o.kagum = 0.0
	o.takut = 0.0
	return o

func _bangun_sekte(daftar: Array) -> void:
	var B: RefCounted = S.bangunan
	var sp: Vector2i = W.tile(W.spawn)
	B.s.spawn = [sp.x, sp.y]
	for b in daftar:
		var uk: Array = B.D.B[b[0]][2]
		var ada := false
		for r in range(4, 60, 2):
			for k in r * 3:
				var p := sp + Vector2i(Vector2.from_angle(TAU * k / (r * 3) - PI / 2.0) * r) - Vector2i(uk[0] / 2, uk[1] / 2)
				if B.boleh_tempat(b[0], p).ok:
					B.s.b.append({"no": B.s.no, "id": b[0], "x": p.x, "y": p.y, "lv": b[1], "sisa": 0, "rusak": 0.0, "pindah": false}); B.s.no += 1
					ada = true; break
			if ada: break
		if not ada: print("tak muat ", b[0])
	B._lupa()
	B.pasang()

func _isi_murid(n: int) -> void:
	S.berdiri = true
	main.pergi("w63")
	_bangun_sekte([["aula", 8], ["asrama", 7], ["asrama", 7], ["asrama", 7], ["asrama", 7], ["asrama", 7], ["asrama", 7], ["arena", 6], ["sawah", 5], ["sawah", 5], ["tempa", 6], ["alkimia", 5], ["dapur", 4], ["kebun", 5], ["klinik", 4], ["meditasi", 5], ["pasar", 5],
		["kedai_teh", 3], ["taman", 3], ["rumah_ketua", 4], ["sekolah", 3], ["menara", 4], ["penginapan", 4], ["pustaka", 4], ["kolam", 3]])
	for i in n: S.murid.masukkan(S.murid.buat({"tahap": i % 20, "lahir": S.hari - 24 * (19 + i % 40), "pangkat": ["luar", "luar", "luar", "dalam", "inti", "tetua"][i % 6] if i % 7 == 0 else "luar", "setia": float(i * 13 % 100)}))
	S.murid.isi_otomatis()
	S.perang.s.prajurit = 60
	for u: int in [0, 5, 13]: S.keluarga._tambah({"lahir": S.hari - 24 * u, "asal": "angkat"})
	for i in 3: S.murid.s.calon.append(S.murid.buat({}).merged({"sampai": S.hari + 9}))

func _sekte() -> void:
	S.berdiri = true
	await _ke("w63")
	ok(_luar("murid").is_empty() and R._orang.filter(func(o: Object) -> bool: return o.jenis != "calon").is_empty(), "sekte kosong: tidak ada orang karangan")
	_isi_murid(300)
	await _ke("w63")
	ok(R._milik.size() + S.murid.penjaga().size() == 300, "300 murid dikenal, penjaga digambar sendiri: %d" % R._milik.size())
	ok(_luar("murid").size() > 220, "siang: %d murid di luar" % _luar("murid").size())
	ok(_luar("keluarga").size() == 3 and _luar("calon").size() == 3 and _luar("prajurit").size() == 5 and _luar("anak").size() > 3, "anak, calon, prajurit, dan anak sekolah hadir")
	var tepat := 0; var tugas := 0
	for m: Dictionary in S.murid.semua():
		if not m.tugas.begins_with("b:") or not R._milik.has(m.no) or not R._milik[m.no].ada: continue
		tugas += 1
		var b: Dictionary = W.buildings.filter(func(x: Dictionary) -> bool: return x.get("no", -1) == int(m.tugas.substr(2)))[0]
		var pas: bool = b.tapak.grow(3).has_point(W.tile(R._milik[m.no].pos))
		tepat += int(pas)
		if not pas: print("     jauh dari tugasnya: ", [b.art, b.tapak, W.tile(R._milik[m.no].pos), m.luka, R._jam(R._milik[m.no])])
	ok(tugas > 10 and tepat >= tugas * 0.9, "%d dari %d petugas ada di bangunannya" % [tepat, tugas])
	var dinding := 0
	for i in 15:
		await _bingkai(40)
		dinding += _di_dinding()
	ok(dinding == 0, "sekte: tidak ada yang di dalam dinding (%d)" % dinding)
	var t0 := Time.get_ticks_usec()
	for i in 300: R._process(1.0 / 60.0)
	print("     %.2f ms per bingkai, %d di layar" % [(Time.get_ticks_usec() - t0) / 300000.0, R._orang.filter(func(o: Object) -> bool: return o.tampak).size()])
	# gugur, misi, ikut: hilang
	var m: Dictionary = S.murid.semua()[4]
	S.murid.gugur(m.no, "diuji")
	S.murid.semua()[7].tugas = "misi:1"
	var pergi: int = S.murid.semua()[7].no
	R._kotor = true
	await _bingkai(120)
	ok(not R._milik.has(m.no) and not R._orang.any(func(o: Object) -> bool: return o.jenis == "murid" and o.id == m.no), "yang gugur tidak muncul lagi")
	ok(not R._milik.has(pergi), "yang bertugas di luar tidak terlihat")
	for x: Dictionary in S.murid.semua().slice(0, 60): if R._jawab_murid(x) == "": ok(false, "murid tanpa ucapan")
	for w: String in S.murid.Data.WATAK: ok(R.Kata.WATAK.has(w), "ucapan watak " + w) if not R.Kata.WATAK.has(w) else null
	for a: String in S.murid.Data.ASAL: if not R.Kata.ASAL.has(a): ok(false, "ucapan asal " + a)
	for b: String in S.bangunan.D.B: if S.bangunan.D.B[b][8] > 0 and not R.Kata.TUGAS.has(b): ok(false, "ucapan tugas " + b)
	await _ke("w63", 0.96)
	ok(_luar("murid").size() < 40, "malam: %d murid masih di luar" % _luar("murid").size())
	W.tod = 0.4
	for i in 40: await _bingkai(20)
	ok(_luar("murid").size() > 200, "pagi: %d murid keluar lagi" % _luar("murid").size())

# ---------------------------------------------------------------- gambar
func _jepret(n: String) -> void:
	await _bingkai(20)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [dir, n])
	print("jadi ", n, " fps=", Engine.get_frames_per_second(), " di layar ", R._orang.filter(func(o: Object) -> bool: return o.tampak).size())

func _foto_kota() -> void:
	await _ke("w73", 0.42)
	_pemain().position = W.lapang(W.spawn + Vector2(230, 10))
	await _bingkai(200)
	await _jepret("kota_pasar")
	GS.stage = 5
	R._undak = 0
	GS.hp = GS.max_hp() if GS.has_method("max_hp") else GS.hp
	var pl := _pemain()
	var o: Object = _taruh_dekat(pl)
	o.jalur.clear(); o.t = 9.0; o.kagum = 99.0
	await _bingkai(20)
	await _jepret("kota_ajakan")
	R.sapa(o)
	await _jepret("kota_sapa")
	call_group("weather", "force", "hujan", 9999.0)
	await _bingkai(500)
	await _jepret("kota_hujan")
	_cerah()
	W.tod = 0.9
	await _bingkai(300)
	await _jepret("kota_malam")

func _foto_sekte() -> void:
	_isi_murid(300)
	await _ke("w63", 0.42)
	await _bingkai(120)
	await _jepret("sekte_halaman")
	for id: String in ["arena", "sawah", "rumah_ketua", "tempa"]:
		_pemain().position = W.lapang(R._depan(id) + Vector2(0, 10))
		await _bingkai(100)
		if id == "arena" and R._bidik: R.sapa(R._bidik)
		await _jepret("sekte_" + id)

func _foto_kosong() -> void:
	S.baru(); S.berdiri = true
	await _ke("w63", 0.42)
	await _jepret("sekte_kosong")

func _laju() -> void:
	print("kartu grafis: ", RenderingServer.get_video_adapter_name())
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	for peta: String in ["w33", "w63"]:
		if peta == "w63": _isi_murid(300)
		await _ke(peta, 0.42)
		for pakai: bool in [true, false]:
			R.visible = pakai; R.set_process(pakai)
			await _bingkai(120)
			var t := Time.get_ticks_usec()
			await _bingkai(240)
			print("laju %s ramai=%s: %.1f ms/bingkai, di layar %d, gambar %d" % [peta, pakai, (Time.get_ticks_usec() - t) / 240000.0, R._orang.filter(func(o: Object) -> bool: return o.tampak).size(), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
