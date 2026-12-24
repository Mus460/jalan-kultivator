extends SceneTree
## Pertempuran nyata: actors/medan_perang.gd dan prajurit.gd.
## ./run.sh headless --fixed-fps 60 -s res://tests/uji_medan.gd                      aturan, hasil, dan semua jalan keluar
## ... -- --seimbang=6 [--diam]     menang berapa kali di beberapa kekuatan; pemain bot atau berdiri diam
## ./run.sh win -s res://tests/uji_medan.gd -- --dir=C:/x [--klasik] [--murid=300 --prajurit=900 --tahap=54 --faksi=langit --rasio=1]     potret, dan beban 120 petarung
var Medan: GDScript              # dimuat sesudah autoload siap
var Perang: GDScript
const Ranah := preload("res://logic/sekte/data/ranah.gd")
var gagal := 0
var GS: Node
var S: Node
var W: Node
var B: Node
var main: Node
var usai: Array = []
var arg := {}

func ok(c: bool, t: String) -> void:
	if not c: gagal += 1
	print("ok   " if c else "GAGAL ", t)

func _initialize() -> void:
	for a in OS.get_cmdline_user_args(): arg[a.trim_prefix("--").get_slice("=", 0)] = a.get_slice("=", 1)
	await process_frame
	GS = root.get_node("GS"); S = root.get_node("Sekte"); W = root.get_node("World"); B = root.get_node("Bus")
	Medan = load("res://actors/medan_perang.gd"); Perang = load("res://logic/sekte/perang.gd")
	GS.save_path = "user://save_uji_medan_%d.json" % OS.get_process_id()
	W.miring = not arg.has("klasik")
	B.pertempuran_usai.connect(func(h: Dictionary) -> void: usai.append(h))
	main = load("res://core/main.tscn").instantiate()
	root.add_child(main); current_scene = main
	await process_frame
	if arg.has("dir"): await _potret()
	elif arg.has("seimbang"): await _seimbang(int(arg.seimbang))
	else: await _aturan()
	main.free()      # keluar dunia menyimpan sekali lagi
	for x in [".json", ".json.bak"]: DirAccess.remove_absolute(GS.save_path.trim_suffix(".json") + x)
	print("LULUS" if gagal == 0 else "GAGAL %d" % gagal)
	quit(mini(1, gagal))

## Dunia baru dengan sekte yang sudah jadi. Medan dipasang sendiri selama main.gd belum memuatnya.
func _dunia(tahap: int, murid: int, prajurit: int, peta := "w63") -> Node:
	main.start("api", false)
	GS.stage = tahap
	for id: String in ["api", "es", "petir", "angin", "tanah"]: GS.skills[id] = 3
	GS.bendera["benua"] = true
	S.berdiri = true
	S.hari = W.day
	S.perang.s.mulai = 1
	S.perang.s.tenang = 9999
	for i in murid: S.murid.masukkan(S.murid.buat({"tahap": maxi(0, tahap - 3 - i % 9), "lahir": S.hari - 24 * 25, "pangkat": ["inti", "dalam", "luar"][mini(i / 3, 2)]}))
	S.perang.s.prajurit = prajurit
	main.pergi(peta)
	GS.hp = GS.max_hp(); GS.qi = GS.max_qi()
	main.ui.playing = true
	usai.clear()
	return _medan()
func _medan() -> Node:
	var e: Node = main.root.get_node("Entities")
	for x: Node in e.get_children(): if x.is_in_group("medan_perang"): return x
	var m: Node2D = Medan.new()
	m.name = "Medan"
	e.add_child(m)
	return m
func _pl() -> Node2D: return get_first_node_in_group("player")
## Serangan datang, dayanya sekian kali daya bertahan (termasuk ketua). Mengembalikan nomornya.
func _serang(rasio: float, faksi := "willow", w := "w63") -> int:
	var a: float = S.perang.daya_jaga(w) + Ranah.daya(GS.stage) * Perang.PEMAIN
	if S.faksi.F.has(faksi): S.faksi.s.f[faksi].prajurit = 5000
	var p: Dictionary = S.perang._kirim(w, faksi, a * rasio, 0)
	S.perang._mulai(p)
	return p.no
func _jalan(n: int) -> void: for i in n: paused = false; await process_frame

## Pemain bot yang wajar: mendekati lawan, menebas, memakai jurus, sesekali minum pil.
func _bot(m: Node, diam := false) -> void:
	var pl := _pl()
	pl.move_override = Vector2.ZERO
	if m.fase == "siap":
		if pl.position.distance_to(m.tengah) > 200.0: pl.position = m._titik(m.tengah - m.arah * 40.0)
		return
	if diam or m.fase != "tempur" or pl.dead: return
	var best := INF
	var e: Node2D
	for u: Node2D in m.pasukan[1]: if u.position.distance_to(pl.position) < best: best = u.position.distance_to(pl.position); e = u
	if e == null: return
	pl.aim_override = e.position
	if best > 24.0: pl.move_override = pl.position.direction_to(e.position)
	if best < 34.0: pl.attack()
	if best < 90.0 and Engine.get_process_frames() % 14 == 0: pl.cast(["api", "es", "petir", "angin", "tanah"].pick_random())
	if GS.hp < GS.max_hp() * 0.35 and Engine.get_process_frames() % 100 == 0: GS.hp = minf(GS.max_hp(), GS.hp + GS.max_hp() * 0.4)

func _sampai_usai(m: Node, diam := false, maks := 240.0) -> float:
	var t := 0.0
	while usai.is_empty() and t < maks:
		_bot(m, diam)
		await _jalan(1)
		t += root.get_process_delta_time()
	return t

# ---------------------------------------------------------------- aturan
func _aturan() -> void:
	if arg.get("bagian", "1") == "1": await _aturan1()
	if arg.get("bagian", "2") == "2": await _aturan2()
func _aturan1() -> void:
	var m := _dunia(30, 12, 60)
	await _jalan(40)      # ramai baru memeriksa petanya sekitar 11 bingkai pertama
	var no := _serang(0.5)
	ok(m.fase == "siap" and m.info.no == no, "barisan tersusun")
	ok(m.orang(0) == 60 and m.orang(1) == m.info.lawan.prajurit, "jumlah di layar mewakili semua prajurit: %d dan %d" % [m.orang(0), m.orang(1)])
	ok(m.murid_tegak() == 12, "12 murid ikut, tampil %d" % m.murid_tegak())
	ok(m.pasukan[0].size() + m.pasukan[1].size() <= Medan.MAKS, "paling banyak %d petarung, ada %d" % [Medan.MAKS, m.pasukan[0].size() + m.pasukan[1].size()])
	for u: Node2D in m.pasukan[0] + m.pasukan[1]: if W.blocked(u.position): ok(false, "petarung lahir di dalam rintangan"); break
	var ramai: Node = get_first_node_in_group("ramai")
	ok(ramai != null and ramai._orang.any(func(o: RefCounted) -> bool: return o.jenis == "murid"), "warga dan murid ada di permainan sungguhan")
	ok(ramai._orang.all(func(o: RefCounted) -> bool: return o.jenis != "murid" or not o.id in m.info.kita.murid or not o.ada), "murid yang bertempur tidak tampil dobel")
	S.murid.satu(m.info.kita.murid[0]).tokoh = "heshi"
	ok(S.perang.tokoh_tempur("heshi") and not GS.npc_ada("heshi"), "tokoh yang bertempur tidak ikut berdiri sebagai warga")
	S.murid.satu(m.info.kita.murid[0]).tokoh = ""
	var fx: Node = get_first_node_in_group("fx")
	fx._pops.clear()
	for i in 6: B.damage_popup.emit(_pl().position + Vector2(i * 2, 0), 100, "api", false)
	B.damage_popup.emit(_pl().position, 7, "api", true)
	ok(fx._pops.size() == 2 and fx._pops[0].n == 600, "enam angka sejenis jadi satu, luka pemain tetap sendiri")
	await _sampai_usai(m)
	ok(usai.size() == 1 and usai[0].menang and usai[0].pemain_ikut, "lawan setengah kekuatan dikalahkan")
	ok(S.perang._satu(no).is_empty() and S.perang.hitung("bertahan") == 1, "perang.gd menerima hasilnya sekali")
	await _jalan(660)
	ok(usai.size() == 1 and m.fase == "" and m.get_children().filter(func(x: Node) -> bool: return not x.is_queued_for_deletion()).is_empty(), "medan bersih kembali")
	ok(main.root.get_node("Entities/Enemies").auto, "siluman boleh lahir lagi")
	# mundur butuh ditegaskan
	usai.clear()
	no = _serang(1.0)
	await _jalan(30)
	var ada: int = m.orang(0)
	m.perintahkan("mundur")
	ok(usai.is_empty(), "satu tekan belum mundur")
	m.perintahkan("mundur")
	ok(usai.size() == 1 and not usai[0].menang and usai[0].sisa_kita >= int(ada * 0.9), "mundur: kalah, %d dari %d selamat" % [usai[0].sisa_kita, ada])
	# menutup permainan: pertempuran yang sama dilanjutkan
	m = _dunia(30, 8, 50)
	await _jalan(3)
	no = _serang(1.0)
	while m.fase != "tempur" or m._waktu < 9.0: _bot(m); await _jalan(1)
	m._simpan()
	var sebelum: Dictionary = S.perang._satu(no).nyata.duplicate(true)
	GS.save_game()
	main.start("", true)
	m = _medan()
	await _jalan(3)
	ok(m.fase == "siap" and m.info.no == no and usai.is_empty(), "sesudah dimuat, pertempuran nomor %d dilanjutkan" % no)
	ok(m.orang(0) == sebelum.kita and m.orang(1) == sebelum.lawan and is_equal_approx(m._nasib, sebelum.nasib), "pasukan dan nasibnya sama: %d lawan %d" % [m.orang(0), m.orang(1)])
	# hari berganti tidak memotong barisan yang beradu
	W.day += 1
	await _jalan(5)
	ok(usai.is_empty() and m.fase != "", "hari berganti, pertempuran jalan terus")
	# meninggalkan daerah
	main.pergi("w73")
	m = _medan()
	await _jalan(3)
	ok(usai.size() == 1 and not usai[0].pemain_ikut and S.perang._satu(no).is_empty(), "pindah daerah: diputuskan tanpa ketua, sekali")
	# kabur dari barisan
	m = _dunia(30, 4, 30)
	await _jalan(3)
	_serang(1.0)
	_pl().position = W.lapang(m.tengah + m.tengah.direction_to(Vector2(2048, 2048)) * 1500.0)
	m.tunggu = Medan.TUNGGU - 0.5
	await _jalan(60)
	ok(usai.size() == 1 and not usai[0].pemain_ikut, "terlalu jauh terlalu lama: bertempur tanpa ketua")
func _aturan2() -> void:
	# ketua roboh dua kali
	var m := _dunia(30, 6, 40)
	await _jalan(3)
	_serang(1.0)
	while m.fase == "siap": _bot(m); await _jalan(1)
	var diam: float = m.tenaga(0)
	var e := InputEventKey.new()
	e.physical_keycode = KEY_6
	e.pressed = true
	root.push_input(e)
	ok(m.perintah[0] == "maju" and m.serbu[0] > 0.0 and m.tenaga(0) > diam * 1.5, "tombol 6: barisan menyerbu")
	var s: float = m.semangat[0]
	_pl()._lose(GS.max_hp() * 2.0, "phys")
	ok(m.semangat[0] <= s - Medan.JATUH + 0.1 and usai.is_empty(), "ketua roboh sekali: semangat turun, belum kalah")
	_pl()._respawn()
	_pl()._lose(GS.max_hp() * 2.0, "phys")
	ok(usai.size() == 1 and not usai[0].menang, "roboh dua kali: kalah")
	# semedi panjang di tengah pertempuran
	m = _dunia(30, 6, 40)
	await _jalan(3)
	_serang(1.0)
	S.semedi(2)
	ok(usai.size() == 1 and m.fase in ["", "usai"], "semedi: diputuskan, tidak menggantung")
	# sendirian tanpa pasukan
	m = _dunia(40, 0, 0)
	await _jalan(3)
	_serang(0.2, "")
	await _sampai_usai(m, false, 120.0)
	ok(usai.size() == 1, "ketua sendirian melawan perampok tetap ada akhirnya (%s)" % ("menang" if usai and usai[0].menang else "kalah"))
	# menyerang, dan tokoh cerita tidak gugur
	m = _dunia(33, 0, 80, "w53")
	S.murid.terap("murid_tokoh", "heshi")
	for i in 6: S.murid.masukkan(S.murid.buat({"tahap": 28, "lahir": S.hari - 24 * 25}))
	S.kas.masuk(50000, "cerita")
	S.wilayah.ganti_pemilik("w53", "willow", "cerita")
	S.faksi.s.f.willow.status = "perang"
	await _jalan(3)
	var r: Dictionary = S.perang.serang("w53", 70, S.murid.semua().map(func(x: Dictionary) -> int: return x.no))
	ok(r.ok and m.fase == "siap" and m.info.menyerang, "menyerang daerah tempat ketua berdiri langsung bertempur %s" % r.why)
	await _sampai_usai(m)
	ok(usai.size() == 1, "serangan selesai (%s)" % ("menang" if usai and usai[0].menang else "kalah"))
	if usai and usai[0].menang: ok(S.wilayah.pemilik("w53") == "kita", "daerahnya jadi milik kita")
	ok(S.murid.semua().any(func(x: Dictionary) -> bool: return x.tokoh == "heshi"), "tokoh cerita selamat")
	var salah: Array = S.periksa()
	ok(salah.is_empty(), "Sekte.periksa bersih %s" % str(salah))

# ---------------------------------------------------------------- keseimbangan
func _seimbang(n: int) -> void:
	for k: Array in [[30, 12, 60, 1.0], [30, 12, 60, 1.5], [54, 30, 150, 1.0]]:
		if arg.has("ke") and int(arg.ke) != [30, 31, 54].find(k[0] + int(k[3] > 1.2)): continue
		var menang := 0
		var harap := 0.0
		for i in n:
			var m := _dunia(k[0], k[1], k[2])
			S.rng.seed = 100 + i + int(arg.get("benih", "0"))
			await _jalan(3)
			var no := _serang(k[3])
			var p: float = S.perang.ramalan(no)
			harap += p
			var awal := [m.orang(0), m.orang(1)]
			var t := await _sampai_usai(m, arg.has("diam"))
			var h: Dictionary = usai[0] if usai else {}
			menang += int(h.get("menang", false))
			print("  tahap %d x%.1f #%d %s %.0f dtk  undian %.2f  nasib %.2f  sisa %d/%d lawan %d/%d  gugur %d luka %d  roboh oleh pemain %d  semangat %.0f/%.0f jatuh %d" % [k[0], k[3], i, "MENANG" if h.get("menang") else "kalah", t, p, m._nasib,
				h.get("sisa_kita", -1), awal[0], h.get("sisa_lawan", -1), awal[1], h.get("gugur", []).size(), h.get("luka", []).size(), m.ukur.oleh_pemain, m.semangat[0], m.semangat[1], m._jatuh])
		print("tahap %d x%.1f: menang %d dari %d, undian %.2f" % [k[0], k[3], menang, n, harap / n])

# ---------------------------------------------------------------- potret
func _foto(t: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/medan_%s.png" % [arg.dir, t])
func _potret() -> void:
	var m := _dunia(int(arg.get("tahap", "42")), int(arg.get("murid", "16")), int(arg.get("prajurit", "130")))
	W.tod = 0.42
	get_first_node_in_group("weather").force("cerah", 600.0)
	await _jalan(20)
	_serang(float(arg.get("rasio", "1.0")), arg.get("faksi", "crow"))
	await _jalan(10)
	await _foto("jauh")
	while m.fase == "siap": _bot(m); await _jalan(1)
	await _foto("siap")
	var jumlah: int = m.pasukan[0].size() + m.pasukan[1].size()
	var t := Time.get_ticks_msec()
	var puncak := 0
	var skrip := 0.0
	for i in 180:
		_bot(m)
		var a := Time.get_ticks_msec()
		await _jalan(1)
		puncak = maxi(puncak, Time.get_ticks_msec() - a)
		skrip += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)
	print("beban: %d petarung, rata-rata %.1f ms per bingkai, puncak %d ms, fisika %.2f ms" % [jumlah, (Time.get_ticks_msec() - t) / 180.0, puncak, skrip / 180.0 * 1000.0])
	for x: Array in [["adu", 5.0], ["ramai", 14.0]]:
		while m.fase == "tempur" and m._waktu < x[1]: _bot(m); await _jalan(1)
		await _foto(x[0])
	if m.fase == "tempur":
		for u: Node2D in m.pasukan[0].duplicate(): if u.orang.size() == 1 and m._gugur.is_empty(): m._nasib_murid(u, u.orang[0])
	await _jalan(25)
	await _foto("gugur")
	await _sampai_usai(m, false, 60.0)
	if usai.is_empty(): m._putus(true)
	await _jalan(50)
	await _foto("usai")
