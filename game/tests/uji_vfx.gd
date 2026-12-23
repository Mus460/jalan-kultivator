extends SceneTree
## Lembar kontak efek: tiap adegan dipicu lewat fungsi game asli, bingkai diambil dari SubViewport 480x270.
## run.sh win --fixed-fps 60 -s res://tests/uji_vfx.gd -- --out=C:/folder [--only=a,b] [--tod=0.9]   (tanpa --only: semua)
## Periksa: run.sh headless --fixed-fps 60 -s res://tests/uji_vfx.gd -- --cek
## Ukur: run.sh win -s res://tests/uji_vfx.gd -- --ukur
var W: Node
var GS: Node
var B: Node
var pl: Node2D
var mgr: Node
var cb: Node
var wx: Node
var vx: Node
var main: Node
var out := ""
var only := PackedStringArray()
var tod := 0.42
var tempat := Vector2.ZERO

func _initialize() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--only="): only = a.substr(7).split(",")
		if a.begins_with("--tod="): tod = float(a.substr(6))
	await process_frame
	W = root.get_node("World"); GS = root.get_node("GS"); B = root.get_node("Bus")
	GS.save_path = "user://save_uji_vfx_%d.json" % OS.get_process_id()
	main = load("res://core/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	await process_frame
	seed(7)
	main.start("api", false)
	W.reset(); GS.world_seed = 7
	main.start("api", false)
	pl = get_first_node_in_group("player")
	wx = get_first_node_in_group("weather")
	cb = get_first_node_in_group("combat")
	vx = get_first_node_in_group("vfx")
	mgr = main.root.get_node("Entities/Enemies")
	mgr.auto = false
	tempat = W.spawn + Vector2(420, 260)
	var jarang := 99999
	for y in range(28, 228, 6):      # tempat paling lapang, supaya pohon tidak menutupi yang diuji
		for x in range(40, 216, 6):
			var n := 0
			for j in range(-12, 13): for i in range(-18, 19):
				var k: int = (y + j) * 256 + x + i
				n += int(W.solid[k]) + 3 * int(W.cliff[k] == 1) + 3 * int(W.water[k] > 0.2)
			if W.ground[y * 256 + x] == W.G.GRASS and n < jarang:
				jarang = n
				tempat = Vector2(x, y) * 16.0
	print("tempat ", tempat, " halangan ", jarang)
	if "--cek" in OS.get_cmdline_user_args(): await _cek()
	elif "--ukur" in OS.get_cmdline_user_args(): await _ukur()
	else:
		for m: Dictionary in get_method_list():
			var n: String = m.name
			if n.begins_with("a_") and (only.is_empty() or n.substr(2) in only):
				await _siap()
				await call(n)
	print("selesai")
	quit()

func bingkai(n := 1) -> void:
	for i in n: await process_frame

func _siap(stage := 13, lv := 1) -> void:
	paused = false
	for e in mgr.list: if is_instance_valid(e): e.queue_free()
	cb.shots.clear(); cb.marks.clear(); cb._timers.clear(); cb.medan.clear()
	vx.resep._lepas_ikut()
	while not cb.drops.is_empty(): cb._remove_drop(0)
	GS.tribulation = false; pl._trib = {}
	GS.stage = stage; GS.hp = GS.max_hp(); GS.qi = GS.max_qi()
	for s in ["api", "es", "petir", "angin", "tanah"]: GS.skills[s] = lv
	W.tod = tod
	wx.force("cerah", 900.0)
	W.cloud = 0.0; W.rain = 0.0; W.storm = 0.0; W.fog = 0.0
	W.burn.fill(0.0); W.wall.fill(0.0); W.ice.fill(0.0)
	pl.flying = false; pl.z = 0.0; pl.meditating = false; pl.dead = false; pl.cooldowns.clear(); pl._combo_t = 0.0; pl._inv = 0.0
	pl.move_override = Vector2.ZERO
	await pergi(tempat)

func pergi(p: Vector2) -> void:
	pl.position = p; pl.vel = Vector2.ZERO; pl._in_water = false
	pl.aim_override = p + Vector2(60, 0)
	pl.facing = Vector2.RIGHT
	pl._reset_view()
	await bingkai(150)
	GS.hp = GS.max_hp()

func musuh(k: String, off: Vector2, lv := 11) -> Node2D:
	var e: Node2D = mgr.spawn(k, pl.position + off, lv)
	return e

## Ambil bingkai ke-`ke` (dihitung dari pemicu) di sekitar titik, susun jadi satu lembar 3x.
func lembar(nama: String, ke: Array, titik: Callable, uk := Vector2i(120, 90), kolom := 4, k := 3) -> void:
	var gambar: Array[Image] = []
	var f := 0
	for t: int in ke:
		while f < t:
			await process_frame
			f += 1
		await RenderingServer.frame_post_draw
		var im: Image = main.view.get_texture().get_image()
		im.convert(Image.FORMAT_RGB8)
		var s: Vector2 = main.view.get_canvas_transform() * (titik.call() as Vector2)
		var at := Vector2i(s) - uk / 2
		at = at.clamp(Vector2i.ZERO, Vector2i(im.get_size()) - uk)
		gambar.append(im.get_region(Rect2i(at, uk)))
	var brs := ceili(gambar.size() / float(kolom))
	var besar := Image.create((uk.x + 2) * kolom, (uk.y + 2) * brs, false, Image.FORMAT_RGB8)
	for i in gambar.size(): besar.blit_rect(gambar[i], Rect2i(Vector2i.ZERO, uk), Vector2i(i % kolom * (uk.x + 2), i / kolom * (uk.y + 2)))
	besar.resize(besar.get_width() * k, besar.get_height() * k, Image.INTERPOLATE_NEAREST)
	besar.save_png("%s/%s.png" % [out, nama])
	print("lembar ", nama)

func diri() -> Vector2: return pl.global_position + Vector2(0, -14)

# ---------------------------------------------------------------- adegan
func a_combo() -> void:
	musuh("boar", Vector2(30, 2), 30).cd = 99.0
	await bingkai(4)
	var pilih := [5, 6, 7, 9, 12, 15]
	for i in 3:
		pl.attack()
		await lembar("combo_%d" % (i + 1), pilih if i < 2 else [6, 9, 10, 12, 15, 18, 22, 28], func(): return diri() + Vector2(10, 0), Vector2i(130, 100), 3 if i < 2 else 4)
		await bingkai(3)

func a_arah() -> void:
	for i in 8:
		pl._combo_t = 0.0 if i % 2 == 0 else 1.0
		pl._atk_i = 1 if i % 4 >= 2 else pl._atk_i
		pl.aim_override = pl.position + Vector2.from_angle(i * TAU / 8.0) * 60.0
		pl.attack()
		await lembar("arah_%d" % i, [7, 9], diri, Vector2i(110, 100), 2)
		await bingkai(40)

func a_dash() -> void:
	pl.move_override = Vector2(1, 0.2)
	pl.dash()
	await lembar("dash", [1, 3, 6, 9, 12, 16, 20, 26], func(): return tempat + Vector2(40, -10), Vector2i(170, 80), 4)

var tingkat := [1, 4, 7]
func jurus(id: String, ke: Array, jauh := 75.0, uk := Vector2i(170, 110), fokus := 45.0) -> void:
	for lv in tingkat:
		await _siap(13, lv)
		var e := musuh("golem", Vector2(jauh, 4), 40)
		e.cd = 99.0
		pl.aim_override = e.position
		await bingkai(3)
		pl.cast(id)
		await lembar("%s_t%d" % [id, GS.evo(id)], ke, func(): return tempat + Vector2(fokus, -14), uk, 4)

func a_api() -> void: await jurus("api", [12, 21, 27, 36, 50, 66, 84, 110], 75.0, Vector2i(230, 190), 60.0)
func a_es() -> void: await jurus("es", [4, 10, 16, 22, 34, 50, 62, 80], 75.0, Vector2i(270, 190), 20.0)
func a_petir() -> void: await jurus("petir", [7, 13, 16, 22, 34, 48, 66, 90], 60.0, Vector2i(230, 230), 40.0)
func a_angin() -> void: await jurus("angin", [5, 9, 15, 24, 36, 60, 90, 110], 75.0, Vector2i(270, 170), 80.0)
func a_tanah() -> void: await jurus("tanah", [3, 9, 15, 24, 36, 44, 60, 96], 50.0, Vector2i(230, 230), 70.0)

## Wujud keempat dan kelima, seluruh layar.
func evo45(id: String, ke4: Array, ke5: Array) -> void:
	for i in 2:
		tingkat = [[10], [15]][i]
		await jurus(id, [ke4, ke5][i], 75.0, Vector2i(400, 262), 40.0)
	tingkat = [1, 4, 7]
func a_api45() -> void: await evo45("api", [44, 52, 62, 80], [50, 66, 74, 90])
func a_es45() -> void: await evo45("es", [42, 60, 80, 110], [20, 60, 120, 220])
func a_petir45() -> void: await evo45("petir", [16, 50, 70, 100], [20, 31, 36, 60])
func a_angin45() -> void: await evo45("angin", [14, 40, 70, 100], [8, 14, 20, 34])
func a_tanah45() -> void: await evo45("tanah", [40, 62, 80, 110], [24, 44, 54, 90])

## Sembilan undak aura: berdiri di siang hari, malam hari, dan saat menghadap ke belakang.
func a_aura() -> void:
	for u in range(1, 10):
		await _siap([9, 15, 24, 33, 42, 51, 60, 69, 78][u - 1])
		W.tod = 0.42
		await bingkai(40)
		var ke := [1, 14, 28]
		await lembar("aura_%d" % u, ke, diri, Vector2i(160, 140), 3, 3)
	await _siap(78)
	W.tod = 0.95
	await lembar("aura_malam", [90], diri, Vector2i(300, 200), 1, 3)
	await _siap(51)
	W.tod = 0.95
	await lembar("aura_malam6", [90], diri, Vector2i(300, 200), 1, 3)

func agung(id: String, ke: Array) -> void:
	await _siap(75)
	for i in 5:
		var e := musuh(["golem", "wolf", "rogue", "boar", "fox"][i], Vector2(70, 0) + Vector2.from_angle(i * 1.3) * 34.0, 60)
		e.cd = 99.0
	pl.aim_override = pl.position + Vector2(72, 4)
	await bingkai(3)
	pl._cast_t = cb.AGUNG[id].kena
	pl.facing = Vector2.RIGHT
	cb.agung(id, pl.position, pl.aim_override, GS.atk() * 0.02)
	await lembar("agung_" + id, ke, diri, Vector2i(480, 270), 2, 2)
func a_agung_aura() -> void: await agung("aura", [24, 34, 42, 56, 80, 160])
func a_agung_pedang() -> void: await agung("pedang", [30, 50, 80, 150, 226, 262])
func a_agung_dharma() -> void: await agung("dharma", [24, 56, 72, 76, 110, 170])
func a_agung_domain() -> void: await agung("domain", [40, 62, 74, 100, 200, 400])

func a_aura_bos() -> void:
	for k: String in ["yanzhuo", "lingxiao", "wuming", "yuncang", "shuo_duel"]:
		if not GS.D.ENEMIES.has(k): print("bos belum ada: ", k); continue
		await _siap(60)
		var e := musuh(k, Vector2(70, 0), {"yanzhuo": 40, "lingxiao": 66, "wuming": 72, "yuncang": 80, "shuo_duel": 30}[k])
		e.provoke()
		await bingkai(40)
		await lembar("bos_" + k, [1, 60, 120], func() -> Vector2: return e.global_position + W.naik(Vector2(0, -20)) if is_instance_valid(e) else diri(), Vector2i(260, 180), 3, 2)

func a_terobosan2() -> void:
	B.stage_up.disconnect(main.ui._on_stage)
	for st in [18, 42, 69, 81]:
		await _siap(st - 1)
		GS._advance(true)
		await lembar("terobosan_%d" % st, [10, 50, 80, 130], diri, Vector2i(480, 270), 2, 2)

func a_ukuran_nyata() -> void:
	await _siap(13, 4)
	for k in 4: musuh(["wolf", "boar", "fox", "golem"][k], Vector2.from_angle(k * 1.3) * 70.0, 20).provoke()
	pl.cast("api")
	await lembar("penuh", [21, 40], diri, Vector2i(480, 270), 1, 2)

func a_meditasi() -> void:
	for st in [3, 10, 13, 16]:
		await _siap(st)
		pl.meditate()
		await lembar("meditasi_%d" % st, [10, 40, 90, 130], diri, Vector2i(120, 100), 4)
	await _siap(13)
	await pergi(W.crystals[1] + Vector2(34, 20))
	pl.meditate()
	await lembar("urat_roh", [20, 60, 90, 140], func(): return diri() + Vector2(-14, -8), Vector2i(150, 110), 2)

func a_terbang() -> void:
	pl.toggle_fly()
	await lembar("terbang_naik", [1, 6, 12, 18], diri, Vector2i(110, 90), 4)
	pl.move_override = Vector2(1, 0.3)
	await lembar("terbang", [30, 50, 60, 70], diri, Vector2i(170, 90), 2)

func a_naik() -> void:
	await _siap(4)
	GS._advance(false)
	await lembar("naik_lapis", [1, 5, 12, 24, 32, 44, 60, 80], diri, Vector2i(140, 150), 4)

func a_terobosan() -> void:
	await _siap(11)
	W.tod = 0.5
	GS.xp = GS.xp_need() * 1.1
	GS.inv["p_inti"] = 1
	GS.try_breakthrough()
	await lembar("tribulasi_awal", [4, 40, 90, 140], diri, Vector2i(320, 220), 2, 2)
	for i in 4:     # sampai sambaran pertama
		while cb.marks.is_empty(): await process_frame
		break
	await lembar("tribulasi_tanda", [10, 50, 75, 85], diri, Vector2i(200, 160), 2)
	while not cb.marks.is_empty() and pl._trib.t > 0.02: await process_frame
	await lembar("tribulasi_sambar", [1, 2, 4, 7, 11, 18, 30, 60], diri, Vector2i(240, 220), 4, 2)
	B.stage_up.disconnect(main.ui._on_stage)      # tanpa panel yang menjeda
	await _siap(11)
	GS._advance(true)
	await lembar("terobosan", [2, 10, 22, 36, 50, 66, 84, 100], diri, Vector2i(400, 260), 4, 1)
	await _siap(14)
	GS._advance(true)
	await lembar("terobosan_ungu", [40, 90], diri, Vector2i(300, 240), 2, 2)

func serangan(k: String, nama: String, off: Vector2, dur: float, ke: Array, uk := Vector2i(170, 110), aksi := Callable()) -> void:
	await _siap(13)
	pl._inv = 99.0
	var e := musuh(k, off)
	e.provoke()
	await bingkai(2)
	e.cd = 0.0
	if aksi.is_valid(): aksi.call(e)
	e._windup(nama, dur, pl.position - e.position)
	await lembar("musuh_%s_%s" % [k, nama], ke, func(): return tempat + off * 0.5 + Vector2(0, -12), uk, 4)

func a_musuh() -> void:
	await serangan("wolf", "terkam", Vector2(66, 6), 0.42, [2, 12, 18, 24, 28, 32, 38, 46])
	await serangan("boar", "seruduk", Vector2(100, 0), 0.75, [8, 24, 30, 42, 48, 54, 60, 66], Vector2i(190, 100))
	await serangan("fox", "orb", Vector2(90, 0), 0.55, [4, 16, 24, 31, 34, 40, 46, 52], Vector2i(190, 100))
	await serangan("snake", "gigit", Vector2(40, 0), 0.34, [4, 14, 20, 23, 25, 28, 32, 40])
	await serangan("golem", "hantam", Vector2(30, 0), 0.95, [10, 30, 50, 56, 58, 61, 68, 84], Vector2i(180, 130))
	await serangan("firespirit", "bola", Vector2(90, 0), 0.55, [4, 16, 24, 31, 34, 42, 50, 58], Vector2i(190, 110))
	await serangan("firespirit", "terjang", Vector2(60, 0), 0.45, [4, 14, 22, 28, 32, 38, 44, 50])
	await serangan("rogue", "tebas", Vector2(28, 0), 0.34, [4, 12, 18, 21, 23, 26, 34, 40])
	await serangan("rogue", "jurus", Vector2(80, 0), 0.65, [6, 18, 30, 38, 42, 48, 56, 66], Vector2i(180, 110), func(e): e._skill = "angin")

func a_mati() -> void:
	for k in ["wolf", "boar", "fox", "snake", "golem", "icewolf", "firespirit", "rogue"]:
		await _siap(13)
		var e := musuh(k, Vector2(45, 0), 3)
		await bingkai(3)
		e.hurt(99999.0, "phys", Vector2(160, 0))
		await lembar("mati_" + k, [1, 6, 14, 26], func(): return tempat + Vector2(40, -14), Vector2i(120, 90), 4)

func a_serigala() -> void:
	await serangan("wolfking", "cakar", Vector2(46, 0), 0.5, [4, 18, 28, 31, 33, 36, 40, 48], Vector2i(190, 130))
	await serangan("wolfking", "auman", Vector2(90, 0), 1.3, [10, 40, 60, 74, 80, 88, 96, 110], Vector2i(260, 180))
	await serangan("wolfking", "lompat", Vector2(110, 0), 0.7, [10, 38, 46, 70, 95, 98, 102, 112], Vector2i(260, 170))
	await _siap(13)
	var e := musuh("wolfking", Vector2(60, 0), 3)
	await bingkai(3)
	e.hurt(999999.0, "phys", Vector2(160, 0))
	await lembar("mati_wolfking", [1, 5, 12, 30, 60, 90, 120, 170], func(): return tempat + Vector2(40, -40), Vector2i(260, 230), 4, 2)

func a_naga() -> void:
	for s: Array in [["semburan", 0.8, [10, 40, 52, 60, 80, 110, 130, 150]], ["banjir", 1.1, [10, 40, 62, 67, 70, 76, 84, 100]], ["terjang", 0.85, [10, 40, 53, 58, 66, 76, 86, 100]], ["badai", 1.6, [10, 50, 90, 97, 102, 110, 130, 160]]]:
		await _siap(16)
		W.tod = 0.6
		await pergi(W.boss_naga.move_toward(W.spawn, 200.0))
		pl._inv = 99.0
		var n := musuh("naga", (W.boss_naga - pl.position).limit_length(105.0), 12)
		n.provoke()
		n.storm_cast = true
		await bingkai(30)
		n._windup(s[0], s[1], pl.position - n.position)
		await lembar("naga_" + s[0], s[2], func(): return (pl.position + n.position) * 0.5 + Vector2(0, -10) if is_instance_valid(n) else pl.position, Vector2i(300, 200), 4, 1)
		if s[0] == "badai":
			n.hurt(1e9, "phys", Vector2.ZERO)
			await lembar("mati_naga", [1, 8, 30, 60, 100, 140, 190, 250], func(): return pl.position + Vector2(20, -20), Vector2i(400, 250), 4, 1)

func a_hadiah() -> void:
	W.obj[W.idx(pl.position + Vector2(16, 0))] = W.O.LOTUS
	B.tile_changed.emit(W.tile(pl.position + Vector2(16, 0)))
	await bingkai(5)
	pl.interact()
	await lembar("panen", [1, 5, 9, 14, 20, 28, 36, 60], diri, Vector2i(100, 80), 4)
	await _siap()
	GS.inv["p_heal"] = 2
	GS.hp = GS.max_hp() * 0.3
	await bingkai(3)
	GS.use_pill("p_heal")
	await lembar("pil", [1, 5, 10, 18, 26, 32, 44, 60], diri, Vector2i(110, 100), 4)
	await _siap()
	pl.hurt(20.0, "phys", pl.position + Vector2(-20, 0))
	await lembar("terluka", [1, 3, 6, 10], diri, Vector2i(110, 90), 4)

func a_alam() -> void:
	var lava := Vector2.ZERO
	var top := -1
	for y in range(20, 236, 5):
		for x in range(20, 236, 5):
			var n := 0
			for q in 49: n += int(W.ground[(y - 3 + q / 7) * 256 + x - 3 + q % 7] == W.G.LAVA)
			if n > top: top = n; lava = Vector2(x * 16 + 8, y * 16 + 8)
	W.tod = tod
	pl.flying = true; pl.z = 14.0
	await pergi(lava)
	pl._inv = 99.0
	await lembar("lava", [5, 25, 45, 65], diri, Vector2i(240, 160), 2, 2)

func a_air() -> void:
	await _siap(13, 7)
	await pergi(W.boss_naga.move_toward(W.spawn, 180.0))
	pl.flying = true; pl.z = 14.0
	pl.move_override = Vector2(1, 0)
	await lembar("terbang_air", [30, 60, 80, 100], diri, Vector2i(200, 110), 2)
	pl.aim_override = pl.position + Vector2(200, 0)
	pl.cast("angin")
	await lembar("angin_air", [4, 10, 16, 26], func(): return diri() + Vector2(50, 0), Vector2i(200, 110), 2)
	pl.move_override = Vector2.ZERO
	pl.aim_override = pl.position + Vector2(70, 20)
	pl.cast("petir")
	await lembar("petir_air", [13, 16, 22, 34], func(): return diri() + Vector2(40, 0), Vector2i(240, 180), 2, 2)

# ---------------------------------------------------------------- periksa
func _cek() -> void:
	var ok := func(b: bool, n: String) -> void:
		print("ok    " if b else "GAGAL ", n)
		if not b: OS.set_environment("VFX_GAGAL", "1")
	await _siap()
	# 1. petir bertubi-tubi: paling banyak 3 kilat per detik, layar tidak pernah berkedip
	var naik := 0
	var lama := 0.0
	for i in 120:
		vx.resep.petir(pl.position, 1.0)
		await process_frame
		if vx._kilat > lama + 0.02: naik += 1
		lama = vx._kilat
	ok.call(naik <= 6 and naik >= 1, "kilat dalam 2 detik: %d (batas 6)" % naik)
	# 2. waktu henti dibatasi dan selalu kembali
	await bingkai(120)
	var diam := 0
	for i in 60:
		vx.henti(0.1)
		await process_frame
		if Engine.time_scale < 0.5: diam += 1
	ok.call(diam > 3 and diam <= 22, "waktu henti saat pukulan bertubi: %d dari 60 bingkai" % diam)
	await bingkai(60)
	ok.call(Engine.time_scale == 1.0, "waktu kembali normal")
	vx.lambat(0.3, 5.0)
	await bingkai(3)
	paused = true
	ok.call(Engine.time_scale == 1.0, "jeda memulihkan waktu")
	paused = false
	await bingkai(3)
	# 3. id lama tidak boleh menyentuh slot yang sudah dipakai efek lain
	var a: int = vx.muat(3, 2, pl.position, 5.0, 0.01, 0)
	await bingkai(5)
	for i in 128: vx.muat(3, 2, pl.position, 5.0, 9.0, 0)
	vx.usai(a)
	var hidup := 0
	for d: Vector4 in vx._data[3]: hidup += int(d.x + d.y > vx.now + 5.0)
	ok.call(hidup == 128, "slot hidup setelah usai(id lama): %d" % hidup)
	# 4. setelan kurangi mematikan kilat dan gelombang layar
	Engine.set_meta("kurangi_efek", true)
	await bingkai(90)
	vx.resep.petir(pl.position, 1.0)
	await process_frame
	ok.call(vx._kilat == 0.0 and vx._gel.is_empty(), "setelan kurangi")
	Engine.set_meta("kurangi_efek", false)
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(GS.save_path + x)
	quit(1 if OS.get_environment("VFX_GAGAL") == "1" else 0)

# ---------------------------------------------------------------- ukur
func _ukur() -> void:
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	RenderingServer.viewport_set_measure_render_time(main.view.get_viewport_rid(), true)
	for aktif in ([false, true] if vx else [false]):      # tanpa simpul Vfx = pembanding permainan lama
		var puncak := "--puncak" in OS.get_cmdline_user_args()      # keadaan terberat: undak 8, wujud kelima, jurus agung bergiliran
		await _siap(75 if puncak else 13, 15 if puncak else 7)
		if vx: vx.set_process(false)                   # dipanggil sendiri supaya waktunya terukur
		pl._inv = 9999.0
		var ms := PackedFloat64Array()
		var gpu := 0.0
		var cpu := 0.0
		var total := 0.0
		var n := 0
		var mulai := Time.get_ticks_msec()
		var urut := 0
		var lanjut := 0
		while Time.get_ticks_msec() - mulai < 14000:
			if Time.get_ticks_msec() > lanjut:
				lanjut = Time.get_ticks_msec() + 260
				while mgr.list.filter(func(e): return is_instance_valid(e) and not e.dead).size() < 12:
					musuh(["wolf", "boar", "fox", "golem", "rogue", "firespirit"].pick_random(), Vector2.from_angle(randf() * TAU) * randf_range(50, 110), 12).provoke()
				GS.qi = GS.max_qi(); GS.hp = GS.max_hp(); pl.cooldowns.clear()
				var dekat: Array = get_nodes_in_group("enemies")
				if not dekat.is_empty(): pl.aim_override = dekat.pick_random().position
				if urut % 3 == 2: pl.attack()
				else: pl.cast(["api", "es", "petir", "angin", "tanah"][urut % 5])
				if puncak and urut % 8 == 0: cb.agung(["domain", "dharma", "aura", "pedang"][(urut / 8) % 4], pl.position, pl.aim_override, 1.0)
				urut += 1
			var t0 := Time.get_ticks_usec()
			if aktif:
				vx._process(root.get_process_delta_time())
				ms.append((Time.get_ticks_usec() - t0) / 1000.0)
			await process_frame
			total += (Time.get_ticks_usec() - t0) / 1000.0
			gpu += RenderingServer.viewport_get_measured_render_time_gpu(main.view.get_viewport_rid())
			cpu += RenderingServer.viewport_get_measured_render_time_cpu(main.view.get_viewport_rid())
			n += 1
		print("vfx=%s bingkai=%d rata bingkai=%.2f ms gpu dunia=%.2f ms cpu render=%.2f ms" % [aktif, n, total / n, gpu / n, cpu / n])
		if aktif:
			ms.sort()
			var jml := 0.0
			for x in ms: jml += x
			print("skrip vfx: rata %.3f ms, p95 %.3f ms, p99 %.3f ms, puncak %.3f ms" % [jml / ms.size(), ms[int(ms.size() * 0.95)], ms[int(ms.size() * 0.99)], ms[-1]])

func a_zsetelan() -> void:
	main.ui.open("settings")
	for i in 30: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out + "/setelan.png")
