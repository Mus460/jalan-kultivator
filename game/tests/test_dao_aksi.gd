extends "res://tests/test_combat.gd"
## Uji pelaksana pohon jurus. Headless: -s res://tests/test_dao_aksi.gd ; gambar: ./run.sh win -s res://tests/test_dao_aksi.gd -- --shots=C:/folder
const UJI := ["_aksi", "_status", "_dot", "_kontrol", "_bos", "_pukulan", "_rantai", "_kawan", "_bunuh", "_pemain", "_medan", "_panggilan", "_pantau", "_angka", "_data", "_biaya"]
var ak: Node2D

func _initialize() -> void:
	await process_frame
	W = root.get_node("World"); GS = root.get_node("GS"); bus = root.get_node("Bus")
	for a in OS.get_cmdline_user_args(): if a.begins_with("--shots="):
		await _foto(a.substr(8))
		return quit()
	_setup()
	GS.save_path = "user://uji_dao_aksi.json"
	ak = cb.get("dao")
	if GS.get("dao") == null or ak == null:
		print("BELUM DISAMBUNG: jalankan kemajuan/dao_aksi_titipan.py dan pasang GS.dao")
		return quit(1)
	ak.set_physics_process(false)
	for t: String in UJI:
		print("-- ", t)
		_bersih()
		await call("_t" + t)
	print("SELESAI gagal=", fails)
	quit(fails)

func _bersih() -> void:
	_reset()
	ak._bersih(); ak.st.clear(); ak._catat.clear(); ak._dulu.clear(); ak._tempur_t = 0.0; ak._bos.clear(); ak._kejar.clear()
	pasang([])

## Pohon berisi satu simpul buatan.
func pasang(e: Array) -> void:
	GS.dao._data["uji"] = {"n": "Uji", "j": "besar", "cabang": "api", "maks": 1, "grup": "", "dari": ["inti"], "at": Vector2i.ZERO, "e": e, "t": ""}
	GS.dao._punya = {"uji": 1}
	GS.dao._lupa()
	GS.dao._berubah()

func jalan(sec: float, musuh := false) -> void:
	for i in int(sec / DT):
		GS.play_time += DT
		GS.dao._bingkai = -1
		pl._physics_process(DT)
		if musuh: mobs._physics_process(DT)
		cb._physics_process(DT)
		ak._physics_process(DT)

func aksi(nama: String, p: Dictionary, e: Node2D = null, k := {}) -> void:
	if e: k.merge({"target": e, "at": e.global_position})
	k.merge({"tingkat": 1, "asal": []})
	ak.lakukan(nama, p, k)

func sasaran(off := Vector2(40, 0), kind := "boar", lv := 5) -> Node2D:
	var e := dummy(off, kind, lv)
	e.max_hp = 1e6; e.hp = 1e6; e.d = e.d.duplicate(); e.d.res = {}
	return e
func luka(e: Node2D) -> float: return e.max_hp - e.hp

func _t_aksi() -> void:
	var a := sasaran()
	var b := sasaran(Vector2(60, 0))
	aksi("ledak", {"daya": 1.0, "r": 40, "unsur": "phys"}, a)
	ok(luka(a) > 0.0 and luka(b) > 0.0, "ledak mengenai sekitarnya %.0f %.0f" % [luka(a), luka(b)])
	var l := luka(b)
	aksi("petir", {"daya": 0.5, "r": 12, "loncat": 2}, a); jalan(0.3)
	ok(luka(b) > l and a.stun_t > 0.0, "petir meloncat ke sebelahnya")
	_bersih(); a = sasaran(Vector2(0, 90))
	aksi("peluru", {"jenis": "api", "jumlah": 3, "daya": 0.5, "kejar": 1}, a)
	ok(cb.shots.size() == 3, "tiga peluru"); jalan(1.2)
	ok(luka(a) > 0.0, "peluru mengejar kena %.0f" % luka(a))
	a.vel = Vector2.ZERO
	aksi("tarik", {"r": 120, "daya": 1.0}, null, {"at": W.spawn}); ok(a.vel.y < 0.0, "tarik")
	a.vel = Vector2.ZERO
	aksi("dorong", {"r": 120, "daya": 1.0}, null, {"at": W.spawn}); ok(a.vel.y > 0.0, "dorong")
	a.face = Vector2.DOWN
	aksi("teleport", {"ke": "belakang"}, a)
	ok(pl.position.y < a.position.y and pl.position.distance_to(a.position) < 40.0, "pindah ke belakang musuh")
	GS.hp = GS.max_hp() * 0.5; GS.qi = 0.0
	aksi("pulih", {"darah": 0.1, "qi": 0.2}); ok(absf(GS.hp / GS.max_hp() - 0.6) < 0.001 and absf(GS.qi / GS.max_qi() - 0.2) < 0.001, "pulih")
	aksi("tukar", {"darah": 0.1, "qi": 0.2}); ok(absf(GS.hp / GS.max_hp() - 0.5) < 0.001 and absf(GS.qi / GS.max_qi() - 0.4) < 0.001, "tukar")
	GS.hp = 2.0; aksi("tukar", {"darah": 0.1, "qi": 0.2}); ok(GS.hp == 2.0, "tukar tidak pernah membunuh")
	pl.cooldowns = {"api": 5.0, "es": 5.0, "dash": 0.5}
	aksi("kurangi_jeda", {"jurus": "api", "detik": 2.0}); aksi("kurangi_jeda", {"jurus": "semua", "detik": 1.0})
	ok(pl.cooldowns.api == 2.0 and pl.cooldowns.es == 4.0 and pl.cooldowns.dash == 0.5, "kurangi jeda")
	aksi("kebal", {"lama": 1.0}); ok(pl._inv >= 1.0, "kebal")
	_bersih(); a = sasaran()
	aksi("rapal", {"jurus": "angin", "daya": 0.5}, a); ok(cb.shots.size() > 0, "rapal gratis"); jalan(0.6); ok(luka(a) > 0.0, "rapal kena")
	l = luka(a); pl._atk_dir = Vector2.RIGHT
	aksi("ulang_tebas", {"daya": 1.0}, a); jalan(0.2); ok(luka(a) > l, "ulang tebas")
	_bersih(); a = dummy(Vector2(40, 0)); a.hp = a.max_hp * 0.1
	aksi("eksekusi", {"batas": 0.08}, a); ok(not a.dead, "eksekusi menunggu batasnya")
	aksi("eksekusi", {"batas": 0.12}, a); ok(a.dead, "eksekusi")
	a = dummy(Vector2(40, 40)); var ada: int = cb.drops.size()
	aksi("jatuhkan", {"uang": 1.0}, a); aksi("jatuhkan", {"uang": 1.0}, a)
	var batu: Array = cb.drops.filter(func(o: Object) -> bool: return o.id == "stone" and o.p.distance_to(a.position) < 5.0)
	ok(cb.drops.size() == ada + 1 and batu[0].n < 40, "uang sekali per musuh: %d" % batu[0].n)
	cb.shoot("orb", W.spawn + Vector2(50, 0), Vector2.LEFT, 1.0, "enemy")
	aksi("lompat_waktu", {"r": 90, "lama": 2.0}); ok(cb.shots[-1].v.length() < 80.0 and ak.punya(a, "lamban"), "waktu melambat")

func _t_status() -> void:
	var a := sasaran()
	var b := sasaran(Vector2(70, 0))
	for s: String in ak.STATUS:
		ak.status(a, s, 2.0)
		ok(a.punya_status(s), "kena " + s)
	a.apply_status("racun", 2.0); a.apply_status("racun", 2.0)
	ok(ak.st[a].racun.n == 3, "racun bertumpuk lewat apply_status")
	aksi("sebar", {"status": "racun", "r": 60}, a); ok(ak.punya(b, "racun"), "sebar racun")
	aksi("status", {"nama": "terbakar", "lama": 3.0}, a); aksi("sebar", {"status": "terbakar", "r": 60}, a)
	ok(b.burn_t > 0.0, "sebar terbakar")
	jalan(8.0); ok(ak.st.is_empty(), "semua status habis")
	a.apply_status("beku", 1.0); ak.status(a, "beku", 1.0); ok(a.freeze_t > 0.0, "beku lama tetap jalan")

func _t_dot() -> void:
	var a := sasaran()
	for i in 20: ak.status(a, "racun", 6.0)
	ok(ak.st[a].racun.n == 10, "racun paling banyak 10")
	jalan(4.0)
	var dps: float = luka(a) / 4.0 / GS.atk()
	ok(dps > 0.7 and dps < 1.2, "racun penuh %.2f serangan per detik" % dps)
	var b := sasaran(Vector2(40, 60)); var c := sasaran(Vector2(40, -60))
	ak.status(b, "luka", 5.0); ak.status(c, "luka", 5.0)
	for i in 200: c.vel = Vector2(60, 0); jalan(DT * 1.01)
	ok(luka(c) > luka(b) * 2.0, "berdarah lebih sakit saat bergerak: %.0f lawan %.0f" % [luka(c), luka(b)])

func _t_kontrol() -> void:
	var a := sasaran(Vector2(60, 0), "fox")
	a._windup("orb", 2.0, Vector2.LEFT); ak.status(a, "bungkam", 2.0); jalan(DT * 1.5)
	ok(a.state != 3, "bungkam memutus jurus")
	a._windup("gigit", 2.0, Vector2.LEFT); jalan(DT * 1.5); ok(a.state == 3, "bungkam tidak memutus gigitan")
	_bersih(); a = sasaran(Vector2(60, 0), "wolf"); a.provoke(); ak.status(a, "takut", 2.0); jalan(1.0, true)
	ok(a.position.distance_to(pl.position) > 80.0, "takut lari menjauh %.0f px" % a.position.distance_to(pl.position))
	_bersih(); a = sasaran(Vector2(150, 0), "wolf"); a.state = 2; a.vel = Vector2(84, 0)
	ak.status(a, "lamban", 3.0); jalan(DT * 1.5); ok(absf(a.vel.length() - 42.0) < 1.0, "lamban memotong laju jadi %.0f" % a.vel.length())

func _t_bos() -> void:
	var a := sasaran(Vector2(60, 0), "wolfking"); a.is_boss = true
	ak.status(a, "racun", 5.0); ok(absf(ak.st[a].racun.t - 2.0) < 0.01, "lama di bos 40%")
	ak.status(a, "bungkam", 2.0); ok(ak.punya(a, "bungkam") and a._guard > 6.0, "bos dibungkam lalu kebal")
	ak.status(a, "takut", 2.0); ok(not ak.punya(a, "takut"), "bos kebal sesaat")
	a.hp = 1.0; aksi("eksekusi", {"batas": 0.5}, a); ok(not a.dead, "bos tidak bisa dieksekusi")

func _pukul(e: Node2D, el := "tanah") -> float:
	e.hp = e.max_hp; e.freeze_t = 0.0; e.state = 2; e.face = Vector2.LEFT
	cb._deal(e, 100.0, el, Vector2.ZERO, W.spawn)
	return luka(e)

func _t_pukulan() -> void:
	var a := sasaran()
	ok(absf(_pukul(a) - 100.0) < 0.1, "tanpa pohon luka tetap %.1f" % _pukul(a))
	pasang([["tanah_daya", 0.2], ["ke_sendiri", 0.1]]); jalan(0.3)
	ok(absf(_pukul(a) - 130.0) < 0.1, "tanah 20%% + sendirian 10%% = %.1f" % _pukul(a))
	pasang([]); ak.status(a, "rapuh", 3.0); ok(absf(_pukul(a) - 125.0) < 0.1, "rapuh %.1f" % _pukul(a))
	ak.st.clear(); ak.status(a, "tanda", 3.0); ok(absf(_pukul(a) - 160.0) < 0.1, "tanda dipicu"); ok(absf(_pukul(a) - 100.0) < 0.1, "tanda sekali pakai")
	pasang([["krit", 1.0], ["krit_daya", 0.5]])
	var kena := 0
	for i in 200: kena += int(_pukul(a) > 150.0)
	ok(kena > 90 and kena < 150, "krit dibatasi 60%%: %d dari 200" % kena)
	pasang([["serap", 1.0]]); GS.hp = 1.0; ak._serap = GS.max_hp() * 0.06
	for i in 50: _pukul(a)
	ok(GS.hp > 5.0 and GS.hp < 8.0, "serap dibatasi 6%% darah per detik: %.1f" % GS.hp)

func _t_rantai() -> void:
	pasang([{"saat": "kena", "maka": ["ledak", {"daya": 0.1, "r": 30, "unsur": "phys"}]}])
	var a := sasaran(); _pukul(a)
	ok(absf(luka(a) - 100.0 - GS.atk() * 0.1) < 0.1, "tidak memicu dirinya sendiri: %.1f" % luka(a))
	pasang([{"saat": "kena", "maka": ["peluru", {"jenis": "wind", "jumlah": 1, "daya": 0.1, "kejar": 1}]}, {"saat": "status:racun", "maka": ["status", {"nama": "luka", "lama": 3.0}]}])
	_pukul(a); jalan(3.0); ok(cb.shots.is_empty(), "peluru dari pemicu tidak beranak lagi")
	ak.status(a, "racun", 3.0); ok(ak.punya(a, "luka"), "status baru memicu status:racun")

func _t_kawan() -> void:
	pasang([{"saat": "kena", "maka": ["tumpuk", {"nama": "x", "maks": 9, "lama": 9.0}]}, ["krit", 0.6], ["phys_daya", 1.0]])
	var a := sasaran(Vector2(20, 0))
	cb.sumber = {"kawan": true}; cb.melee(W.spawn, Vector2.RIGHT, 10.0, 34.0); cb.shoot("orb", W.spawn, Vector2.RIGHT, 10.0, "player"); cb.sumber = {}
	jalan(0.5); ok(luka(a) > 0.0 and GS.dao.tumpukan("x") == 0, "pukulan kawan tidak memicu")
	cb.melee(W.spawn, Vector2.RIGHT, 10.0, 34.0); ok(GS.dao.tumpukan("x") == 1, "pukulan pemain memicu")
	pasang([{"saat": "kena", "jika": ["jurus:petir"], "maka": ["tumpuk", {"nama": "x", "maks": 9, "lama": 9.0}]}])
	pl.aim_override = a.position; pl.cast("petir"); jalan(0.6); ok(GS.dao.tumpukan("x") > 0, "asal jurus terbawa lewat pewaktu")

func _t_bunuh() -> void:
	pasang([{"saat": "bunuh", "jika": ["target:racun"], "maka": ["tumpuk", {"nama": "x", "maks": 9, "lama": 9.0}]}, {"saat": "bunuh", "maka": ["tumpuk", {"nama": "y", "maks": 9, "lama": 9.0}]}])
	var a := dummy(Vector2(40, 0)); cb._deal(a, 1e9, "phys", Vector2.ZERO, W.spawn)
	ok(a.dead and GS.dao.tumpukan("y") == 1, "bunuh dipicu sekali")
	a = dummy(Vector2(40, 0)); var b := sasaran(Vector2(70, 0)); a.hp = 0.5
	aksi("kutuk", {"nama": "racun", "lama": 5.0}, a); jalan(0.6)
	ok(a.dead and GS.dao.tumpukan("y") == 2 and GS.dao.tumpukan("x") == 1, "racun yang membunuh tetap milik pemain, statusnya masih terbaca")
	ok(ak.punya(b, "racun"), "kutukan pindah ke yang terdekat")

func _t_pemain() -> void:
	pasang([{"saat": "luka", "maka": ["tumpuk", {"nama": "l", "maks": 9, "lama": 9.0}]}, {"saat": "sekarat", "maka": ["tumpuk", {"nama": "s", "maks": 9, "lama": 9.0}]}, {"saat": "hindar_tepat", "maka": ["tumpuk", {"nama": "h", "maks": 9, "lama": 9.0}]}, ["tahan", 0.5]])
	var a := sasaran(Vector2(20, 0))
	pl.hurt(20.0, "phys", a.position); ok(absf(GS.hp - 90.0) < 0.1 and GS.dao.tumpukan("l") == 1, "tahan 50%% dan pemicu luka: %.0f" % GS.hp)
	aksi("perisai", {"bagian": 0.1, "lama": 5.0}); pl._inv = 0.0
	pl.hurt(30.0, "phys", a.position); ok(absf(GS.hp - 85.0) < 0.1 and ak.perisai == 0.0, "perisai menyerap 10: %.0f" % GS.hp)
	aksi("pantulkan", {"bagian": 0.5, "lama": 3.0}); pl._inv = 0.0
	pl.hurt(130.0, "phys", a.position); ok(absf(luka(a) - 32.5) < 12.0, "pantulan %.1f" % luka(a)); ok(GS.dao.tumpukan("s") == 1, "sekarat sekali")
	pl._inv = 0.0; pl.cooldowns.clear(); pl.dash(); pl.hurt(5.0, "phys", a.position); pl.hurt(5.0, "phys", a.position)
	ok(GS.dao.tumpukan("h") == 1, "hindar tepat sekali tiap hindaran")

func _t_medan() -> void:
	var a := sasaran()
	aksi("medan", {"unsur": "es", "r": 30, "lama": 2.0, "daya": 0.2}, a); aksi("medan", {"unsur": "es", "r": 30, "lama": 2.0, "daya": 0.2}, a)
	ok(ak._medan.size() == 1, "medan di tempat sama tidak bertumpuk"); jalan(2.2)
	ok(absf(luka(a) / GS.atk() - 0.8 * 1.3) < 0.35 and ak._medan.is_empty(), "medan %.2f serangan, lalu hilang" % (luka(a) / GS.atk()))

func _t_panggilan() -> void:
	for j: String in ["serigala", "naga kecil", "pedang terbang", "boneka batu", "burung api"]:
		_bersih(); var a := sasaran(Vector2(70, 0))
		aksi("panggil", {"jenis": j, "lama": 6.0, "daya": 0.5}); jalan(5.0)
		ok(luka(a) > 0.0 and ak._roh.size() == 1, "%s: %.2f serangan per detik" % [j, luka(a) / 5.0 / GS.atk()])
		jalan(1.5); ok(ak._roh.is_empty(), j + " pulang")
	_bersih(); var b := sasaran(Vector2(50, 0))
	aksi("bayangan", {"jumlah": 9, "lama": 3.0, "daya": 0.25}); ok(ak._roh.size() == ak.ROH_MAKS, "panggilan dibatasi %d" % ak._roh.size()); jalan(2.0); ok(luka(b) > 0.0, "bayangan menebas")

func _t_pantau() -> void:
	var d := []
	for s: String in ["mulai", "bos_mulai", "detik", "hindar", "rapal", "pil", "tangkis", "status:basah", "pecah_beku", "semedi_usai"]:
		d.append({"saat": s, "maka": ["tumpuk", {"nama": s, "maks": 99, "lama": 99.0}]})
	pasang(d)
	var a := sasaran(Vector2(90, 0), "wolfking"); a.is_boss = true; a.state = 2; a.t = 99.0
	jalan(1.0); a.apply_status("wet", 2.0); jalan(0.1)
	var t := func(s: String) -> int: return GS.dao.tumpukan(s)
	ok(t.call("mulai") == 1 and t.call("bos_mulai") == 1 and t.call("detik") > 2, "mulai, bos_mulai, detik")
	ok(t.call("status:basah") == 1, "status:basah")
	pl.dash(); jalan(0.3); ok(t.call("hindar") == 1, "hindar")
	pl.cast("api"); ok(t.call("rapal") == 1, "rapal")
	a.is_boss = false; a.apply_status("freeze", 3.0); cb._deal(a, 5.0, "phys", Vector2.ZERO, W.spawn); await process_frame; ok(t.call("pecah_beku") == 1, "pecah beku")
	cb.shots.clear(); cb.shoot("orb", pl.position + Vector2(15, 0), Vector2.LEFT, 1.0, "enemy"); cb.melee(pl.position, Vector2.RIGHT, 1.0, 31.0); ok(t.call("tangkis") == 1, "tangkis")
	GS.inv = {"p_heal": 1}; GS.jeda_pil = 0.0; GS.hp = 10.0; GS.use_pill("p_heal"); ok(t.call("pil") == 1, "pil")
	a.free(); pl.vel = Vector2.ZERO; pl.position = W.spawn; pl._atk_t = 0.0; pl._cast_t = 0.0
	pl.meditate(); jalan(6.0); pl._stop_meditation(); jalan(0.1); ok(t.call("semedi_usai") == 1, "semedi usai")

func _t_angka() -> void:
	var h: float = GS.max_hp(); var a: float = GS.atk(); var q: float = GS.max_qi()
	pasang([["darah", 0.5], ["serang", 0.5], ["qi", 0.5], ["jeda", 0.2], ["api_jeda", 0.1], ["ongkos", 0.5], ["larang", "terbang"], ["larang", "es"], ["larang", "pil"]])
	ok(absf(GS.max_hp() / h - 1.5) < 0.01 and absf(GS.atk() / a - 1.5) < 0.01 and absf(GS.max_qi() / q - 1.5) < 0.01, "darah, serangan, Qi")
	GS.qi = GS.max_qi(); var s: float = GS.qi; pl.cast("api")
	ok(absf(pl.cooldowns.api - GS.D.SKILLS.api.cd * 0.7) < 0.01 and absf(s - GS.qi - GS.D.SKILLS.api.qi * 0.5) < 0.01, "jeda dan ongkos")
	pl.cast("es"); ok(not pl.cooldowns.has("es"), "jurus terlarang")
	GS.stage = 9; pl.toggle_fly(); ok(not pl.flying, "terbang terlarang"); GS.inv = {"p_heal": 1}; GS.hp = 1.0; ok(not GS.use_pill("p_heal"), "pil terlarang")

## Semua aksi "maka" di data cabang yang sudah ada dijalankan sungguhan.
func _t_data() -> void:
	var n := [0]
	var jenis := {}
	var coba := func(m: Array, ulang: Callable) -> void:
		if m[0] == "habiskan":
			if not m[1].has("maka"): return
			for x: Array in (m[1].maka if m[1].maka[0] is Array else [m[1].maka]): ulang.call(x, ulang)
			return
		if m[0] in ["tumpuk", "kuat"]: return
		var a := sasaran()
		aksi(m[0], m[1], a)
		jalan(0.05)
		n[0] += 1
		jenis[m[0]] = true
		if m[0] in ["status", "kutuk"] and not ak.punya(a, m[1].nama) or m[0] == "panggil" and ak._roh.is_empty(): ok(false, str(m))
		_bersih()
	for id: String in GS.dao._data.keys():
		for e: Variant in GS.dao._data[id].e:
			if e is Dictionary: for m: Array in (e.maka if e.maka[0] is Array else [e.maka]): coba.call(m, coba)
	ok(n[0] > 100, "%d aksi dari data, %d jenis" % [n[0], jenis.size()])

## Dibandingkan dengan otak 24 musuh di mesin yang sama, supaya tidak bergantung pada beban laptop.
func _t_biaya() -> void:
	for i in 24:
		var e := sasaran(Vector2.from_angle(i * TAU / 24.0) * 150.0, "wolf")
		e.provoke()
		for s: String in ["racun", "luka", "lamban"]: ak.status(e, s, 60.0)
	aksi("bayangan", {"jumlah": 5, "lama": 60.0, "daya": 0.1})
	jalan(0.3, true)
	var t := [0, 0]
	for i in 300:
		var a := Time.get_ticks_usec(); mobs._physics_process(DT)
		var b := Time.get_ticks_usec(); ak._physics_process(DT)
		t[0] += b - a; t[1] += Time.get_ticks_usec() - b
	ok(t[1] < t[0] * 2, "24 musuh berstatus tiga dan 5 panggilan: %.2f md, otak musuhnya %.2f md" % [t[1] / 300000.0, t[0] / 300000.0])

func _foto(dir: String) -> void:
	change_scene_to_file("res://core/main.tscn") if ResourceLoader.exists("res://core/main.tscn") else null
	await create_timer(6.0).timeout
	pl = get_first_node_in_group("player"); cb = get_first_node_in_group("combat"); mobs = get_first_node_in_group("enemies_mgr") if get_first_node_in_group("enemies_mgr") else pl.get_node("../Enemies")
	ak = cb.dao; mobs.auto = false
	pl.position = W.lapang(W.spawn + Vector2(420, 0), false)
	for e in get_nodes_in_group("enemies"): e.free()
	await create_timer(0.5).timeout
	var i := 0
	for s: String in ak.STATUS:
		var e: Node2D = mobs.spawn("boar", pl.position + Vector2(-105 + i * 35, -45 + i % 2 * 14), 5)
		e.max_hp = 1e6; e.hp = 1e6; e.stun_t = 99.0
		for k in 1 + int(s == "racun") * 6: ak.status(e, s, 30.0)
		if i == 3: ak.status(e, "rapuh", 30.0); ak.status(e, "luka", 30.0)
		i += 1
	ak.lakukan("perisai", {"bagian": 0.2, "lama": 30.0}, {})
	await create_timer(1.0).timeout
	root.get_texture().get_image().save_png(dir + "/status.png")
	for j: String in ["serigala", "naga", "pedang", "boneka", "burung"]: ak.lakukan("panggil", {"jenis": j, "lama": 20.0, "daya": 0.3}, {})
	ak.lakukan("medan", {"unsur": "api", "r": 40, "lama": 9.0, "daya": 0.1}, {"at": pl.position + Vector2(90, 30)})
	ak.lakukan("medan", {"unsur": "es", "r": 40, "lama": 9.0, "daya": 0.1}, {"at": pl.position + Vector2(-90, 30)})
	await create_timer(0.7).timeout
	root.get_texture().get_image().save_png(dir + "/panggilan.png")
	for r in ak._roh.duplicate(): ak._lepas_roh(r)
	ak.lakukan("bayangan", {"jumlah": 3, "lama": 9.0, "daya": 0.3}, {})
	await create_timer(0.8).timeout
	root.get_texture().get_image().save_png(dir + "/bayangan.png")
