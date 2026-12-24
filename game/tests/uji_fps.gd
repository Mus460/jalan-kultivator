extends SceneTree
## Waktu tiap bingkai di tempat terberat, tanpa vsync. ./run.sh win --gpu-index 1 -s res://tests/uji_fps.gd [-- --klasik --only=kota,sekte,perang,surga --rinci --dir=C:/x]
## Sasaran 60 fps (16,7 ms) di Intel UHD. Laptop yang sibuk hanya bisa memperlambat; angka terbaik dari beberapa kali jalan yang dipercaya.
var arg := {}
var main: Node
var GS: Node
var S: Node
var W: Node
var gagal := 0

func _initialize() -> void:
	for a in OS.get_cmdline_user_args(): arg[a.trim_prefix("--").get_slice("=", 0)] = a.get_slice("=", 1)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	await process_frame
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	DisplayServer.window_set_position(Vector2i.ZERO)
	GS = root.get_node("GS"); S = root.get_node("Sekte"); W = root.get_node("World")
	GS.save_path = "user://save_uji_fps_%d.json" % OS.get_process_id()
	main = load("res://core/main.tscn").instantiate()
	root.add_child(main); current_scene = main
	await process_frame
	W.miring = not arg.has("klasik")
	main.start("api", false)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	GS.stage = 60
	GS.hp = GS.max_hp()
	GS.bendera["benua"] = true
	GS.quest = GS.D.QUESTS.size()
	S.berdiri = true
	S.hari = W.day
	S.perang.s.mulai = 1
	S.perang.s.tenang = 9999
	RenderingServer.viewport_set_measure_render_time(main.view.get_viewport_rid(), true)
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	print("kartu grafis: ", RenderingServer.get_video_adapter_name(), "   gaya ", "miring" if W.miring else "klasik", "   jendela ", root.size)
	for f: String in arg.get("only", "kota,sekte,perang,surga").split(","): await call("_" + f)
	print("LULUS" if gagal == 0 else "GAGAL %d" % gagal)
	main.free()
	for x in ["", ".bak"]: DirAccess.remove_absolute(GS.save_path + x)
	quit(mini(gagal, 1))

func _bingkai(n: int) -> void:
	for i in n: paused = false; await process_frame
func _pl() -> Node2D: return get_first_node_in_group("player")
func _ke(peta: String) -> void:
	W.tod = 0.42
	main.pergi(peta)
	W.tod = 0.42
	main.ui.playing = true
	call_group("weather", "force", "cerah", 9999.0)
	await _bingkai(90)

func _ukur(nama: String, n := 300, tiap := Callable()) -> void:
	var lama: Array[float] = []
	var gpu := 0.0
	var cpu := 0.0
	var t := Time.get_ticks_usec()
	for i in n:
		if tiap.is_valid(): tiap.call(i)
		await _bingkai(1)
		var k := Time.get_ticks_usec()
		lama.append((k - t) / 1000.0)
		t = k
		cpu += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		for v: RID in [main.view.get_viewport_rid(), root.get_viewport_rid()]: gpu += RenderingServer.viewport_get_measured_render_time_gpu(v)
	var letak := lama.find(lama.max())
	lama.sort()
	var jumlah: float = lama.reduce(func(a: float, b: float) -> float: return a + b)
	print("%-18s rata %.1f ms (%d fps)  tengah %.1f  p95 %.1f  p99 %.1f  terburuk %.1f (bingkai %d)  gpu %.1f  gambar %d" % [nama, jumlah / n, roundi(1000.0 * n / jumlah), lama[n / 2], lama[int(n * 0.95)], lama[int(n * 0.99)], lama[-1], letak, gpu / n, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
	if jumlah / n > 1000.0 / 60.0: gagal += 1; print("GAGAL ", nama, " di bawah 60 fps")
	if arg.has("dir"):
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/fps_%s%s.png" % [arg.dir, nama.replace(" ", "_"), "_klasik" if arg.has("klasik") else ""])
	if arg.has("rinci"): await _rinci()

## Rata-rata dan p95 bila satu lapisan dimatikan, dibanding semuanya hidup.
func _rinci() -> void:
	for n: Node in [null] + main.root.get_children() + main.root.get_node("Entities").get_children() + [main.ui.hud]:
		if n and n.name.begins_with("@"): continue
		var cara := n.process_mode if n else 0
		if n: n.process_mode = Node.PROCESS_MODE_DISABLED
		await _bingkai(5)
		var lama := []
		for i in 90:
			var t := Time.get_ticks_usec()
			await _bingkai(1)
			lama.append((Time.get_ticks_usec() - t) / 1000.0)
		if n: n.process_mode = cara
		lama.sort()
		print("    tanpa %-12s rata %.2f  p95 %.1f" % [n.name if n else "(lengkap)", lama.reduce(func(a: float, b: float) -> float: return a + b) / 90.0, lama[85]])

func _kota() -> void:
	await _ke("w33")
	_pl().position = W.lapang(W.spawn + Vector2(120, 20))
	await _bingkai(60)
	await _ukur("Zhaojing siang")
	_pl().move_override = Vector2.RIGHT
	await _ukur("Zhaojing berjalan", 240, func(i: int) -> void: if i % 120 == 60: _pl().move_override *= -1.0)

func _sekte() -> void:
	await _ke("w63")
	var B: RefCounted = S.bangunan
	var sp: Vector2i = W.tile(W.spawn)
	B.s.spawn = [sp.x, sp.y]
	var ids: Array = B.D.B.keys()
	for i in 90:
		if B.s.b.size() >= 40: break
		var id: String = "aula" if i == 0 else "asrama" if i % 4 == 1 else ids[i % ids.size()]
		var uk: Array = B.D.B[id][2]
		var ada := false
		for r in range(4, 60, 2):
			for k in r * 3:
				var p := sp + Vector2i(Vector2.from_angle(TAU * k / (r * 3) - PI / 2.0) * r) - Vector2i(uk[0] / 2, uk[1] / 2)
				if B.boleh_tempat(id, p).ok:
					B.s.b.append({"no": B.s.no, "id": id, "x": p.x, "y": p.y, "lv": 7, "sisa": 0, "rusak": 0.0, "pindah": false}); B.s.no += 1
					ada = true; break
			if ada: break
	B._lupa()
	for i in 300: S.murid.masukkan(S.murid.buat({"tahap": i % 40, "lahir": S.hari - 24 * (19 + i % 40), "pangkat": ["luar", "dalam", "inti"][i % 3]}))
	S.murid.isi_otomatis()
	await _ke("w63")
	print("    %d bangunan, %d murid" % [B.s.b.size(), S.murid.jumlah()])
	await _ukur("Sekte 300 murid")

func _perang() -> void:
	S.perang.s.prajurit = 900
	if S.murid.jumlah() < 40: for i in 60: S.murid.masukkan(S.murid.buat({"tahap": 50 - i % 9, "lahir": S.hari - 24 * 25, "pangkat": ["inti", "dalam", "luar"][i % 3]}))
	await _ke("w63")
	var a: float = S.perang.daya_jaga("w63") + S.murid.DAYA[GS.stage] * 3.0
	var musuh: String = S.faksi.daftar()[0]
	S.faksi.s.f[musuh].prajurit = 5000
	S.perang._mulai(S.perang._kirim("w63", musuh, a, 0))
	var m: Node
	for x: Node in main.root.get_node("Entities").get_children(): if x.is_in_group("medan_perang"): m = x
	_pl().position = m._titik(m.tengah - m.arah * 40.0)
	while m.fase == "siap": await _bingkai(1)
	await _bingkai(240)
	print("    %d petarung, fase %s" % [m.pasukan[0].size() + m.pasukan[1].size(), m.fase])
	await _ukur("Perang 120", 240, func(_i: int) -> void: GS.hp = GS.max_hp())
	for id: String in ["pedang", "dharma", "domain", "aura"]:
		_pl().aim_override = m.tengah
		main.root.get_node("Combat").agung(id, _pl().position, m.tengah, GS.atk())
		await _ukur("  agung " + id, 200, func(_i: int) -> void: GS.hp = GS.max_hp())

func _surga() -> void:
	await _ke("surga")
	await _ukur("Surga")
