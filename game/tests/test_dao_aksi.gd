extends "res://tests/test_combat.gd"
## Uji pelaksana pohon jurus. Headless: -s res://tests/test_dao_aksi.gd ; gambar: ./run.sh win -s res://tests/test_dao_aksi.gd -- --shots=C:/folder
## Tiap simpul besar dan dao dalam pertarungan sungguhan: -- --simpul=1/2 dan --simpul=2/2 (boleh bersamaan), atau --simpul=api_10,gab_04
const UJI := ["_aksi", "_status", "_dot", "_kontrol", "_bos", "_pukulan", "_rantai", "_kawan", "_bunuh", "_pemain", "_medan", "_panggilan", "_pantau", "_angka", "_data", "_biaya"]
var ak: Node2D

func _initialize() -> void:
	await process_frame
	W = root.get_node("World"); GS = root.get_node("GS"); bus = root.get_node("Bus")
	for a in OS.get_cmdline_user_args(): if a.begins_with("--shots="):
		await _foto(a.substr(8))
		return quit()
	if "--bingkai" in OS.get_cmdline_user_args():
		await _bingkai()
		return quit(fails)
	_setup()
	GS.save_path = "user://uji_dao_aksi.json"
	ak = cb.get("dao")
	if GS.get("dao") == null or ak == null:
		print("BELUM DISAMBUNG: jalankan kemajuan/dao_aksi_titipan.py dan pasang GS.dao")
		return quit(1)
	for x: Node in [ak, cb.jurus, cb.senjata]: x.set_physics_process(false)
	for a in OS.get_cmdline_user_args(): if a.begins_with("--simpul="):
		await _simpul(a.substr(9))
		return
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
		cb.jurus._physics_process(DT)
		cb.senjata._physics_process(DT)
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
	ok(dps > 1.3 and dps < 1.8, "racun penuh %.2f serangan per detik" % dps)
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
	_bersih()
	var bekas: Array[Node2D] = []
	for i in 12:      # alamat memori musuh yang dibebaskan dipakai musuh berikutnya
		var m := sasaran(Vector2(40, 0)); ak.status(m, "luka", 4.0)
		if i < 11: m.free()
		else: bekas.append(m)
	await process_frame      # menggambar: dulu berputar tanpa akhir di sini
	ak._langkah_status(DT)
	ok(ak.punya(bekas[0], "luka") and ak.st.size() == 1, "status musuh yang sudah dibebaskan tidak memacetkan permainan dan dibersihkan")
	_bersih(); mobs.player = pl      # penembak jauh tetap dikenal sebagai penyerangnya
	pasang([{"saat": "luka", "maka": ["status", {"nama": "racun", "lama": 5.0}]}])
	var jauh := sasaran(Vector2(150, 0), "fox"); var dekat := sasaran(Vector2(-30, 0))
	jauh._shoot("orb", Vector2.LEFT, 0.01); jalan(1.5)
	ok(ak.punya(jauh, "racun") and not ak.punya(dekat, "racun"), "luka dari peluru dibalas ke penembaknya")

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
	pasang([["pulih_qi", 1.0]]); GS.qi = 0.0; jalan(1.0); ok(absf(GS.qi / GS.max_qi() - 0.07) < 0.004, "pulih_qi 100%% = dua kali pemulihan dasar: %.3f" % (GS.qi / GS.max_qi()))
	pasang([["jeda", 0.2], ["api_jeda", 0.1], ["ongkos", 0.5], ["larang", "terbang"], ["larang", "es"], ["larang", "pil"]])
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

# ---------------------------------------------------------------- tiap simpul besar, dari pemicu sampai akibat
const JURUS5 := ["api", "es", "petir", "angin", "tanah"]
const ALAT := {"pedang": "", "golok": "gol1", "tombak": "tom1", "palu": "pal1", "kipas": "kip1", "busur": "bus1", "belati": "bel1", "kecapi": "kec1"}

## Berdiri di antara pohon dan pelaksananya: tiap aksi diteruskan apa adanya lalu akibatnya diperiksa.
class Saksi extends Node:
	var u: SceneTree
	var baik := {}               # id simpul -> {aksi: true}
	var buruk := {}
	var tunda: Array = []        # [id, aksi, Callable] yang akibatnya baru terlihat nanti
	func lakukan(aksi: String, p: Dictionary, k: Dictionary) -> void:
		var id: String = k.asal[-1]
		var ak: Node2D = u.ak; var cb: Node2D = u.cb; var pl: Node2D = u.pl; var GS: Node = u.GS
		var t: Variant = k.get("target")
		var foes: Array = u.get_nodes_in_group("enemies")
		var hp := foes.map(func(e: Node2D) -> float: return e.hp)
		var v := foes.map(func(e: Node2D) -> Vector2: return e.vel)
		var awal := {"hp": GS.hp, "qi": GS.qi, "pos": pl.position, "cd": pl.cooldowns.duplicate(), "peluru": cb.shots.size(), "waktu": cb._timers.size(), "zona": cb.jurus.zona.size() + cb.jurus.benda.size() + cb.jurus.peluru.size(), "roh": ak._roh.duplicate(), "jatuh": cb.drops.size(), "inv": pl._inv, "slash": cb._slashes.size()}
		ak.lakukan(aksi, p, k)
		var luka := false
		for i in foes.size(): luka = luka or not is_instance_valid(foes[i]) or foes[i].hp < hp[i]
		var c := false
		match aksi:
			"ledak", "petir": c = luka
			"peluru":
				var isi: Array = cb.shots.slice(awal.peluru)
				c = isi.size() == int(p.get("jumlah", 1))
				if c: tunda.append([id, "peluru kena", func() -> bool: return isi.any(func(s: Object) -> bool: return not s.hit.is_empty())])
			"medan": c = not ak._medan.is_empty()
			"status", "kutuk": c = is_instance_valid(t) and ak.punya(t, p.nama)
			"sebar": c = is_instance_valid(t) and foes.any(func(e: Node2D) -> bool: return is_instance_valid(e) and e != t and ak.punya(e, p.status))
			"pulih": c = p.has("darah") and GS.hp > awal.hp or p.has("qi") and GS.qi > awal.qi
			"perisai": c = ak.perisai > 0.0
			"kebal": c = pl._inv >= p.lama
			"kurangi_jeda": c = pl.cooldowns.keys().any(func(j: String) -> bool: return pl.cooldowns[j] < awal.cd[j])
			"rapal": c = cb.shots.size() > awal.peluru or cb._timers.size() > awal.waktu or cb.jurus.zona.size() + cb.jurus.benda.size() + cb.jurus.peluru.size() > awal.zona
			"tarik", "dorong":
				for i in foes.size(): c = c or is_instance_valid(foes[i]) and foes[i].vel != v[i]
			"bayangan", "panggil": c = ak._roh.any(func(r: Node2D) -> bool: return not r in awal.roh)
			"teleport": c = pl.position != awal.pos
			"lompat_waktu": c = foes.any(func(e: Node2D) -> bool: return is_instance_valid(e) and ak.punya(e, "lamban"))
			"eksekusi": c = is_instance_valid(t) and t.dead
			"tukar": c = GS.hp < awal.hp and (p.qi == 0.0 or GS.qi > awal.qi) or p.darah < 0.0 and GS.qi < awal.qi
			"pantulkan": c = ak._pantul_t > 0.0
			"jatuhkan": c = cb.drops.size() > awal.jatuh
			"ulang_tebas":
				c = cb._timers.size() > awal.waktu
				var jml := foes.map(func(e: Variant) -> float: return e.hp if is_instance_valid(e) else 0.0)
				tunda.append([id, "ulang_tebas kena", func() -> bool: return range(foes.size()).any(func(i: int) -> bool: return not is_instance_valid(foes[i]) or foes[i].hp < jml[i])])
		(baik if c else buruk).get_or_add(id, {})[aksi] = true

var saksi: Saksi

func _simpul(bagian: String) -> void:
	saksi = Saksi.new()
	saksi.u = self
	root.add_child(saksi)
	mobs.player = pl; mobs.tamu = true      # titik mulai ada di dalam sekte: tanpa ini musuh tidak boleh memukul
	var semua: Array = GS.dao._data.keys().filter(func(id: String) -> bool: return GS.dao._data[id].j in ["besar", "dao"])
	var n := 0
	var pasangan := {}
	for id: String in semua: for x: Variant in GS.dao._data[id].e: if x is Array and x[0] == "bentuk": for k: String in x[2]: pasangan["%s.%s.%s" % [x[1], k, x[2][k] if x[2][k] is String or x[2][k] is Array else ""]] = [x[1], k, x[2][k], id]
	if "/" in bagian:
		var a := int(bagian.get_slice("/", 0)) - 1; var b := int(bagian.get_slice("/", 1))
		semua = range(a, semua.size(), b).map(func(i: int) -> String: return semua[i])
		var kunci := pasangan.keys()
		for i in kunci.size(): if i % b != a: pasangan.erase(kunci[i])
	elif bagian != "":
		semua = Array(bagian.split(","))
		for k: String in pasangan.keys(): if not pasangan[k][3] in semua: pasangan.erase(k)
	for id: String in semua:
		if GS.dao._data[id].e.any(func(x: Variant) -> bool: return x is Dictionary):
			n += 1
			await _satu(id)
	for k: String in pasangan: _uji_bentuk(k, pasangan[k])
	print("SELESAI %d simpul, %d bentuk, gagal=%d" % [n, pasangan.size(), fails])
	quit(mini(fails, 100))

## Hanya simpul ini (dan jurus yang dibutuhkannya) yang terbuka; tiap pemicunya harus menyala dari kejadian yang benar.
func _satu(id: String) -> void:
	saksi.baik.clear(); saksi.buruk.clear()
	var s: Dictionary = GS.dao._data[id]
	var macam: Array = s.e.filter(func(x: Variant) -> bool: return x is Dictionary)
	var kurang := []
	for i in macam.size():
		var d: Dictionary = macam[i]
		_bersih()
		_buka(id)
		saksi.tunda.clear()
		var p: Object = _pemicu(id, i, macam)
		await _panggung(id, d, p, macam)
		if p.siap <= 0.0: kurang.append("%s%s tidak menyala" % [d.saat, d.get("jika", [])])
		for x: Array in saksi.tunda: (saksi.baik if x[2].call() == true else saksi.buruk).get_or_add(x[0], {})[x[1]] = true
	for a: String in saksi.buruk.get(id, {}): if not saksi.baik.get(id, {}).has(a): kurang.append(a + " tanpa akibat")
	var minta := []
	for d: Dictionary in macam: _aksinya(d.maka, minta)
	for a: String in minta: if not saksi.baik.get(id, {}).has(a) and not saksi.buruk.get(id, {}).has(a): kurang.append(a + " tidak pernah dijalankan")
	if not kurang.is_empty(): ok(false, "%s %s: %s" % [id, s.n, "; ".join(kurang)])

func _aksinya(m: Array, out: Array) -> void:
	for x: Array in (m if m[0] is Array else [m]):
		if x[0] == "habiskan":
			if x[1].has("maka"): _aksinya(x[1].maka, out)
		elif not x[0] in ["tumpuk", "kuat"] and not x[0] in out: out.append(x[0])

func _buka(id: String) -> void:
	GS.dao._punya = {id: 1}
	for x: String in GS.dao._data: if GS.dao._data[x].j == "jurus": GS.dao._punya[x] = 1
	GS.dao._lupa()
	GS.dao._berubah()
	GS.dao.pelaksana = saksi

func _pemicu(id: String, i: int, macam: Array) -> Object:
	var saat: String = macam[i].saat
	var ke := 0
	for j in i: ke += int(macam[j].saat == saat)
	var semua: Array = GS.dao._rapal.get(saat.substr(6), []) if saat.begins_with("rapal:") else GS.dao._pemicu.get(saat, [])
	return semua.filter(func(p: Object) -> bool: return p.id == id)[ke]

## Menata keadaan yang diminta "jika", lalu mengulang kejadiannya sampai menyala (paling lama 24 kali).
func _panggung(id: String, d: Dictionary, p: Object, macam: Array) -> void:
	var jika := {}
	for q: String in d.get("jika", []): jika[q.get_slice(":", 0) + (":" + q.get_slice(":", 1) if q.get_slice(":", 0) in ["target", "aku", "tumpuk"] else "")] = q.get_slice(":", q.get_slice_count(":") - 1)
	var alat: String = jika.get("senjata", GS.dao._data[id].cabang if ALAT.has(GS.dao._data[id].cabang) else "pedang")
	GS.stage = 12; GS.hp = GS.max_hp(); GS.qi = GS.max_qi(); GS.teman = ""
	GS.alat.senjata = ALAT[alat]
	var saat: String = d.saat
	var aksi_ := []
	_aksinya(d.maka, aksi_)
	var banyak := maxi(int(jika.get("dekat", 1)), 2 if saat == "bunuh" else 1) + 2
	var e: Node2D
	var foes := []
	var kapan: float = W.tod
	W.tod = 0.0 if jika.has("malam") else 0.5
	W.storm = 1.0 if jika.has("badai") else 0.0
	if jika.has("hujan"): W.rain = 1.0
	for i in banyak:
		var x: Node2D = sasaran(Vector2(26 + 14 * i, 10 * (i % 3 - 1)) if i else Vector2(26, 0), "wolfking" if jika.has("target:bos") and i == 0 or saat == "bos_mulai" and i == 0 else "boar")
		x.is_boss = i == 0 and (jika.has("target:bos") or saat == "bos_mulai")
		foes.append(x)
	e = foes[0]
	if jika.has("aku:di_air") or jika.has("di_air"): W.water.fill(0.3)
	if jika.has("aku:terbang"): pl.flying = true; pl.z = 20.0
	# simpanan dari simpul lain dititipkan; dari simpul sendiri harus terkumpul lewat kejadiannya
	for q: String in jika: if q.begins_with("tumpuk:"):
		var nama := q.substr(7)
		if macam.any(func(x: Dictionary) -> bool: return x.maka is Array and _menumpuk(x.maka, nama)): continue
		var asal: Array = GS.dao._data.values().filter(func(s: Dictionary) -> bool: return s.e.any(func(x: Variant) -> bool: return x is Dictionary and _menumpuk(x.maka, nama, int(jika[q]))))
		if asal.is_empty(): ok(false, "%s: simpanan %s:%s tidak pernah diberikan simpul mana pun" % [id, nama, jika[q]])
		for i in int(jika[q]): GS.dao.tumpuk(nama, 99, 999.0)
	var kejadian := []      # kejadian yang mengisi simpanan ikut diulang
	for x: Dictionary in macam: if x == d or jika.keys().any(func(q: String) -> bool: return q.begins_with("tumpuk:") and _menumpuk(x.maka, q.substr(7))): kejadian.append(x)
	for ulang in 24:
		for x: Dictionary in kejadian:
			if x != d and _penuh(jika): continue
			if x == d and not _penuh(jika) and x.saat != "detik": continue
			_tata(foes, e, x, jika if x == d else _baca(x), aksi_, alat, ulang)
			await _kejadian(e, x, _baca(x), _baca(x).get("senjata", alat))
			if p.siap > 0.0:
				jalan(1.0)      # peluru dan tebasan susulan mendarat
				W.tod = kapan; W.storm = 0.0
				return
			if not is_instance_valid(e) or e.dead:
				e = sasaran(Vector2(26, 0))
				foes[0] = e
	W.tod = kapan; W.storm = 0.0

func _baca(d: Dictionary) -> Dictionary:
	var out := {}
	for q: String in d.get("jika", []): out[q.get_slice(":", 0) + (":" + q.get_slice(":", 1) if q.get_slice(":", 0) in ["target", "aku", "tumpuk"] else "")] = q.get_slice(":", q.get_slice_count(":") - 1)
	return out
func _penuh(jika: Dictionary) -> bool: return jika.keys().all(func(q: String) -> bool: return not q.begins_with("tumpuk:") or GS.dao.tumpukan(q.substr(7)) >= int(jika[q]))
func _menumpuk(m: Array, nama: String, maks := 0) -> bool: return (m if m[0] is Array else [m]).any(func(x: Array) -> bool: return x[0] == "tumpuk" and x[1].nama == nama and int(x[1].get("maks", 99)) >= maks)

func _tata(foes: Array, e: Node2D, d: Dictionary, jika: Dictionary, aksi_: Array, alat: String, ulang: int) -> void:
	pl.position = W.spawn; pl.vel = Vector2.ZERO; pl._inv = 0.0; pl._stun = 0.0; pl._dash_t = 0.0; pl._atk_t = 0.0; pl._cast_t = 0.0; pl.facing = Vector2.RIGHT
	pl.aim_override = W.spawn + Vector2(26, 0)
	pl.cooldowns.clear()
	if "kurangi_jeda" in aksi_: for j: String in JURUS5 + load("res://logic/jurus/aktif.gd").AKTIF.keys(): pl.cooldowns[j] = 30.0
	GS.hp = GS.max_hp() * (1.0 if jika.has("aku:penuh") else 0.25 if jika.has("aku:sekarat") else 0.6)
	GS.qi = GS.max_qi() * (0.99 if jika.has("qi_atas") else 0.85)
	if d.saat == "sekarat": GS.hp = GS.max_hp() * 0.31
	for i in foes.size():
		if not is_instance_valid(foes[i]) or foes[i].dead: continue
		var x: Node2D = foes[i]
		x.position = W.spawn + (Vector2(26 + 14 * i, 10 * (i % 3 - 1)) if i else Vector2(26, 0))
		x.vel = Vector2.ZERO; x.state = 2; x.t = 99.0; x.face = Vector2.LEFT; x._guard = 0.0
	e.hp = e.max_hp
	if jika.has("target:sekarat") or "eksekusi" in aksi_: e.hp = e.max_hp * 0.05
	for s: String in ["racun", "luka", "rapuh", "lamban", "takut", "tanda", "bungkam", "terbakar", "beku", "pusing", "basah"]:
		if jika.has("target:" + s):
			if s == "basah": W.rain = 0.0
			e._guard = 0.0
			ak.status(e, s, 9.0)
	if d.saat == "krit": GS.dao.kuat("krit", 0.6, 60.0, "uji")
	if d.saat == "bunuh": e.max_hp = 1.0; e.hp = 0.01

## Kejadian yang sungguh dilakukan pemain atau musuh, bukan picu() langsung.
func _kejadian(e: Node2D, d: Dictionary, jika: Dictionary, alat: String) -> void:
	var saat: String = d.saat
	var dari := {"unsur": jika.get("unsur", ""), "jurus": jika.get("jurus", "")}
	match saat.get_slice(":", 0):
		"kena", "krit", "bunuh":
			if dari.jurus != "" or dari.unsur != "" and dari.unsur != "phys": _rapalkan(dari.jurus if dari.jurus != "" else dari.unsur)
			else: _serang(alat, 0.8)
		"tebas3": _serang(alat, 2.6)
		"rapal": _rapalkan(saat.get_slice(":", 1) if ":" in saat else dari.jurus if dari.jurus != "" else dari.unsur if dari.unsur != "" else "api")
		"hindar": pl.move_override = Vector2.RIGHT; pl.dash(); pl.move_override = Vector2.ZERO; jalan(0.35)
		"hindar_tepat": pl.move_override = Vector2.LEFT; pl.dash(); pl.move_override = Vector2.ZERO; jalan(DT * 2.5); e._strike(90.0, 0.01); jalan(0.35)
		"luka": e._strike(90.0, 0.001); jalan(0.3)
		"sekarat": e._strike(90.0, GS.max_hp() * 0.05 / e.dmg); jalan(0.3)
		"status":
			W.rain = 0.0
			ak.st.erase(e); e.burn_t = 0.0; e.freeze_t = 0.0; e.stun_t = 0.0; e.wet_t = 0.0; jalan(DT * 1.5)
			e.apply_status(ak.LAMA.get(saat.get_slice(":", 1), [saat.get_slice(":", 1)])[0], 3.0); jalan(0.1)
		"pecah_beku": e.freeze_t = 3.0; _serang(alat, 0.8)
		"tangkis":
			for i in 3:
				cb.shoot("orb", W.spawn + Vector2(22 + i * 14, 0), Vector2.LEFT, 0.01, "enemy", true)
			_serang(alat, 0.8)
		"detik", "mulai", "bos_mulai": ak._tempur_t = 0.0 if saat != "detik" else ak._tempur_t; ak._bos.clear(); jalan(1.2)
		"semedi_usai":
			for x in get_nodes_in_group("enemies"): x.free()
			pl.meditate(); jalan(6.0); pl._stop_meditation(); jalan(0.1)
		"murid_tumbang": bus.murid_gugur.emit(0)
		"naik_tahap": bus.stage_up.emit(GS.stage, false)
		"pil": GS.inv = {"p_heal": 9}; GS.jeda_pil = 0.0; GS.use_pill("p_heal")
		_: ok(false, "pemicu tidak dikenal uji: " + saat)
	await process_frame
	jalan(0.1)

func _rapalkan(j: String) -> void:
	var butuh: String = load("res://logic/jurus/aktif.gd").senjata(j) if not j in JURUS5 else ""
	if butuh != "": GS.alat.senjata = ALAT[butuh]
	pl.cooldowns.erase(j)
	pl.cast(j)
	jalan(1.3)

func _serang(alat: String, sec: float) -> void:
	GS.alat.senjata = ALAT[alat]
	var diam := func() -> void: for x in get_nodes_in_group("enemies"): x.vel = Vector2.ZERO
	pl._hold_attack = true
	for i in int(sec / DT):
		if alat == "busur" and i > 5 and pl._tarik > 0.0 and cb.senjata.tarikan(pl._tarik) >= 2: pl._hold_attack = false
		elif alat == "busur" and not pl._hold_attack and pl._atk_t <= 0.0: pl._hold_attack = true
		jalan(DT * 1.01)
		diam.call()
	pl._hold_attack = false
	jalan(0.2)

## Satu rapalan dengan satu kunci bentuk, dibandingkan dengan rapalan yang sama tanpa bentuk.
func _uji_bentuk(nama: String, x: Array) -> void:
	var a := _sidik(x[0], {})
	if a != _sidik(x[0], {}): return ok(false, "bentuk %s: rapalannya tidak berulang sama, tidak bisa dibandingkan" % nama)
	ok(a != _sidik(x[0], {x[1]: x[2] if x[2] is String or x[2] is Array else 1 if x[1] == "kejar" else maxf(x[2], 0.5) if x[2] < 1.0 else x[2]}), "bentuk %s (%s)" % [nama, x[3]])

func _sidik(j: String, b: Dictionary) -> Array:
	_bersih()
	_buka("inti")
	GS.stage = 12; GS.hp = GS.max_hp(); GS.qi = GS.max_qi()
	if not b.is_empty(): GS.dao._bentuk[j] = b
	seed(5)
	for i in 45: sasaran(Vector2(44 + 23 * (i % 9), 24 * (i / 9 - 2)))
	seed(5)
	cb.jurus.bersih(); cb.jurus._lama.clear(); cb.jurus._jam = 0.0; cb.senjata.terbang.clear()
	ak._tik = ak.TIK; ak._hitung = 0.0; ak._jam = 0.0
	pl._muatan.clear()
	pl.aim_override = W.spawn + Vector2(70, 8)
	var butuh: String = load("res://logic/jurus/aktif.gd").senjata(j) if not j in JURUS5 else ""
	GS.alat.senjata = ALAT[butuh] if butuh != "" else ""
	jalan(DT * 1.5)
	pl.cast(j)
	var banyak := 0
	var medan := 0
	var status := {}
	for i in 120:
		jalan(DT * 2.02)
		if i == 30: pl.cast(j)
		banyak += cb.shots.size() + cb.jurus.peluru.size() + cb.jurus.zona.size() + ak._roh.size()
		medan += ak._medan.size()
		for e: Node2D in ak.st.keys(): for s: String in ak.st[e]: status[s] = status.get(s, 0) + 1
	var luka_ := 0.0
	var gerak := 0.0
	for e in get_nodes_in_group("enemies"): luka_ += luka(e); gerak += e.vel.length() + e.freeze_t + e.stun_t + e.burn_t
	return [snappedf(luka_, 0.1), banyak, medan, status, snappedf(gerak, 0.1)]

## Permainan sungguhan lewat main.tscn di tanah lapang, dengan simpanan sendiri. "--klasik" untuk gaya lama.
func _main_nyata() -> void:
	GS.save_path = "user://uji_dao_aksi_%d.json" % OS.get_process_id()
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	var main: Node = load("res://core/main.tscn").instantiate()
	root.add_child(main); current_scene = main
	await process_frame
	W.miring = not "--klasik" in OS.get_cmdline_user_args()
	main.start("api", false)
	main.ui.playing = true; paused = false
	await create_timer(1.5).timeout
	pl = get_first_node_in_group("player"); cb = get_first_node_in_group("combat"); mobs = pl.get_node("../Enemies")
	ak = cb.dao; mobs.auto = false; mobs.tamu = true
	pl.position = W.lapang(W.spawn + Vector2(420, 0), false)
	for e in get_nodes_in_group("enemies"): e.free()
	mobs.list.clear()
	await create_timer(0.5).timeout

func _hapus_simpanan() -> void:
	current_scene.free()
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(GS.save_path + x)

## Waktu tiap bingkai dengan 24 musuh dan semua jurus dirapal bergantian: pohon kosong lawan pohon penuh.
func _bingkai() -> void:
	await _main_nyata()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0
	GS.stage = 60
	for j: String in JURUS5: GS.skills[j] = 4
	var rata := {}
	for penuh in [false, true, false, true]:      # berselang-seling, supaya beban laptop mengenai keduanya
		GS.dao._punya = {}
		if penuh: for id: String in GS.dao._data: GS.dao._punya[id] = GS.dao._data[id].maks
		GS.dao._lupa(); GS.dao._berubah()
		for e in get_nodes_in_group("enemies"): e.free()
		mobs.list.clear()
		for i in 24:
			var e: Node2D = mobs.spawn("wolf", pl.position + Vector2.from_angle(i * TAU / 24.0) * (50.0 + i % 3 * 30.0), 5)
			e.max_hp = 1e9; e.hp = 1e9; e.provoke()
		var lama: Array[float] = []
		var t := Time.get_ticks_usec()
		for i in 420:
			paused = false
			GS.hp = GS.max_hp(); GS.qi = GS.max_qi()
			pl._hold_attack = true
			if i % 25 == 0:
				var j: String = JURUS5[i / 25 % 5]
				pl.cooldowns.clear(); pl.cast(j)
			await process_frame
			var k := Time.get_ticks_usec()
			if i > 60: lama.append((k - t) / 1000.0)
			t = k
		lama.sort()
		rata[penuh] = minf(rata.get(penuh, INF), lama[lama.size() / 2])
		print("pohon %s: tengah %.1f  p95 %.1f  p99 %.1f  terburuk %.1f md, %d simpul, %d panggilan, %d medan" % ["penuh " if penuh else "kosong", lama[lama.size() / 2], lama[int(lama.size() * 0.95)], lama[int(lama.size() * 0.99)], lama[-1], GS.dao._punya.size(), ak._roh.size(), ak._medan.size()])
	ok(rata[true] < 1000.0 / 60.0, "bertarung dengan pohon penuh di atas 60 fps (tengah %.1f md, pohon kosong %.1f md)" % [rata[true], rata[false]])
	_hapus_simpanan()

func _foto(dir: String) -> void:
	await _main_nyata()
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
	for r in ak._roh.duplicate(): ak._lepas_roh(r)
	for e in get_nodes_in_group("enemies"): e.free()      # tanpa lawan rohnya tidak tertutup ledakan
	mobs.list.clear()
	await create_timer(0.8).timeout
	for j: String in ["serigala", "naga", "pedang", "boneka", "burung"]:
		ak.lakukan("panggil", {"jenis": j, "lama": 20.0, "daya": 0.3}, {})
	await create_timer(1.0).timeout
	for k in 8: cb.shoot("panah", pl.position + Vector2.from_angle(k * TAU / 8.0) * 45.0, Vector2.from_angle(k * TAU / 8.0), 1.0, "enemy")
	await create_timer(0.08).timeout
	root.get_texture().get_image().save_png(dir + "/roh.png")
	_hapus_simpanan()
