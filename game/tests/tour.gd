extends SceneTree
## Tur bergambar: satu permainan, banyak tempat dan keadaan.
## ./run.sh win -s res://tests/tour.gd -- --out=C:/folder [--only=siang,naga] [--seed=7]
var out := ""
var only := PackedStringArray()
var sd := 7
var W: Node
var GS: Node
var B: Node
var pl: Node2D
var ui: Node
var wx: Node
var mgr: Node
var tugas: Array[int] = []

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--only="): only = a.substr(7).split(",")
		if a.begins_with("--seed="): sd = int(a.substr(7))
	_run()

func wait(s: float) -> void: await create_timer(s, true).timeout

func snap(n: String, s := 2.0) -> void:
	await wait(s)
	await RenderingServer.frame_post_draw
	var im := root.get_texture().get_image()
	var p := "%s/%s.png" % [out, n]
	tugas.append(WorkerThreadPool.add_task(func() -> void: im.save_png(p)))      # 80-90 md: di thread utama mengotori angka fps
	print("%s fps=%d proc=%.1f ms fisika=%.1f ms draw=%d pos=%s" % [n, Engine.get_frames_per_second(), Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
		Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), World_tile()])

func World_tile() -> Vector2i: return W.tile(pl.position)
func want(n: String) -> bool: return only.is_empty() or n in only

func sky(kind: String, tod: float) -> void:
	W.tod = tod
	wx.force(kind, 600.0)
	var d: Dictionary = wx.KINDS[kind]
	W.cloud = d.cloud; W.rain = d.rain; W.storm = d.storm; W.fog = d.fog; wx.snow = d.snow

func go(p: Vector2) -> void:
	for k in 200:      # titik pijak terdekat
		var q := p + Vector2.from_angle(k * 2.4) * k * 1.5
		if not W.blocked(q):
			pl.position = q
			break
	pl.vel = Vector2.ZERO
	pl._reset_view()

## Petak yang memenuhi syarat dan dikelilingi paling banyak petak serupa.
func find(ok: Callable) -> Vector2:
	var best := Vector2.ZERO
	var top := -1
	for y in range(12, 244, 4):
		for x in range(16, 240, 4):
			var n := 0
			for q in 81: n += int(ok.call((y - 8 + q / 9 * 2) * 256 + x - 8 + q % 9 * 2))
			if n > top: top = n; best = Vector2(x * 16 + 8, y * 16 + 8)
	return best

func _run() -> void:
	await process_frame
	W = root.get_node("World"); GS = root.get_node("GS"); B = root.get_node("Bus")
	root.size = Vector2i(1920, 1080)
	GS.save_path = "user://save_uji_tur_%d.json" % OS.get_process_id()
	var main: Node = load("res://core/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	await process_frame
	seed(sd)
	main.start("api", false)
	W.reset(); GS.world_seed = sd
	main.start("api", false)
	ui = main.ui
	pl = get_first_node_in_group("player")
	wx = get_first_node_in_group("weather")
	mgr = main.root.get_node("Entities/Enemies")
	var cb: Node = get_first_node_in_group("combat")
	var sect: Vector2 = W.spawn
	var G: Dictionary = W.G
	GS.stage = 13; GS.hp = GS.max_hp(); GS.qi = GS.max_qi(); GS.xp = GS.xp_need() * 0.4; GS.stones = 342; GS.quest = GS.D.misi("berlayar")
	for s in ["api", "es", "petir", "angin", "tanah"]: GS.skills[s] = 3
	pl.aim_override = pl.position
	if want("siang"): sky("cerah", 0.45); go(sect); await snap("siang")
	if want("senja"): sky("cerah", 0.745); go(sect + Vector2(0, -90)); await snap("senja")
	if want("malam"): sky("cerah", 0.95); go(sect); await snap("malam")
	if want("kristal"): sky("cerah", 0.95); go(W.crystals[1]); pl.meditate(); await snap("kristal", 3.0); pl._stop_meditation()
	var riv := find(func(i: int) -> bool: return W.water[i] > 0.15 and absf(W.flow_x[i]) + absf(W.flow_y[i]) > 25.0)
	if want("sungai"): sky("cerah", 0.4); go(riv); await snap("sungai")
	if want("badai"): sky("badai", 0.55); go(riv); await snap("badai", 6.0)
	var br := find(func(i: int) -> bool: return W.ground[i] == G.BRIDGE)
	if want("jembatan"): sky("cerah", 0.35); go(br); await snap("jembatan")
	if want("hutan"): sky("berawan", 0.4); go(find(func(i: int) -> bool: return W.obj[i] in [1, 2])); await snap("hutan")
	if want("kabut"): sky("kabut", 0.3); go(find(func(i: int) -> bool: return W.ground[i] == G.BAMBOO)); await snap("kabut")
	if want("salju"): sky("salju", 0.5); go(find(func(i: int) -> bool: return W.ground[i] == G.SNOW)); await snap("salju", 5.0)
	if want("tebing"): sky("cerah", 0.4); go(find(func(i: int) -> bool: return W.cliff[i] == 1)); await snap("tebing")
	if want("lava"): sky("cerah", 0.55); go(find(func(i: int) -> bool: return W.ground[i] == G.LAVA)); pl.flying = true; pl.z = 14.0; await snap("lava"); pl.flying = false
	if want("lava_malam"): sky("cerah", 0.95); go(find(func(i: int) -> bool: return W.ground[i] == G.LAVA)); pl.flying = true; pl.z = 14.0; await snap("lava_malam"); pl.flying = false
	if want("pantai"): sky("cerah", 0.5); go(W.boss_naga.move_toward(sect, 230.0)); await snap("pantai")
	if want("danau"): sky("cerah", 0.6); go(find(func(i: int) -> bool: return W.obj[i] == W.O.LOTUS)); await snap("danau")
	if want("tarung"):
		sky("cerah", 0.42); go(sect + Vector2(420, 260))
		for k in 5: mgr.spawn(["wolf", "boar", "fox", "rogue", "golem"][k], pl.position + Vector2.from_angle(k * TAU / 5) * 85.0, 11).provoke()
		await wait(0.7)
		for s in ["api", "es", "angin", "petir", "tanah"]:
			pl.aim_override = pl.position + Vector2(75, 25).rotated(randf() * TAU)
			var near: Array = get_nodes_in_group("enemies")
			if not near.is_empty(): pl.aim_override = near[0].position
			GS.hp = GS.max_hp(); GS.qi = GS.max_qi()
			pl.cast(s); await snap("tarung_" + s, 0.28)
			for k in 3: pl.attack(); await wait(0.25)
		await snap("tarung_tebas", 0.05)
		if want("api"): cb.shoot("fireball", pl.position, Vector2(1, 0.2), 10.0, "player")
	if want("kebakaran"):
		sky("cerah", 0.9); go(find(func(i: int) -> bool: return W.obj[i] in [1, 2]))
		get_first_node_in_group("sim").ignite(pl.position + Vector2(90, 0), 30.0); await snap("kebakaran", 9.0)
	if want("serigala"):
		sky("cerah", 0.9); go(W.boss_wolf + Vector2(0, 110)); GS.hp = GS.max_hp()
		var k: Node2D = mgr.spawn("wolfking", W.boss_wolf, 10); k.provoke(); mgr._boss.wolfking = -1.0
		await snap("serigala_1", 1.6); GS.hp = GS.max_hp(); k.hurt(k.max_hp * 0.4, "phys", Vector2.ZERO); await snap("serigala_2", 1.0)
		GS.hp = GS.max_hp(); await snap("serigala_3", 2.0); k.queue_free()
	if want("naga"):
		sky("cerah", 0.6); go(W.boss_naga.move_toward(sect, 200.0)); GS.stage = 17; GS.hp = GS.max_hp()
		var n: Node2D = mgr.spawn("naga", W.boss_naga, 12); n.provoke(); mgr._boss.naga = -1.0
		for k in 6:
			GS.hp = GS.max_hp()
			await snap("naga_%d" % k, 1.7)
			if k == 2: n.hurt(n.max_hp * 0.4, "phys", Vector2.ZERO)
			if k == 4: n.hurt(n.max_hp * 0.35, "phys", Vector2.ZERO)
		n.queue_free()
	if want("petir"):
		GS.stage = 8; GS.hp = GS.max_hp(); GS.xp = GS.xp_need() * 1.1; GS.inv["p_fondasi"] = 1
		sky("cerah", 0.5); go(sect + Vector2(260, 200)); GS.try_breakthrough()
		pl.move_override = Vector2.ZERO
		await snap("petir_1", 4.0); await snap("petir_2", 1.2)
		pl.move_override = Vector2.INF; pl._inv = 99.0
		await wait(4.0); print("setelah tribulation: ", GS.stage_name(), " panel=", ui.kind)
		await snap("naik_ranah", 1.0); ui.close(); await wait(0.3)
	if want("panel"):
		sky("cerah", 0.45); go(sect)
		GS.stones = 900; GS.quest = GS.D.misi("fondasi"); GS.inv.merge({"herb": 20, "lotus": 7, "core": 6, "ore": 9, "flame": 4, "scale": 2, "p_qi": 3})
		for p in ["bag", "map", "craft", "shop", "learn", "menu", "settings"]: ui.open(p); await snap("panel_" + p, 0.4); ui.close(); await wait(0.15); if ui.kind != "": ui.close(); await wait(0.15)
		B.talk.emit("tetua"); await snap("panel_talk", 1.5)
	for t in tugas: WorkerThreadPool.wait_for_task_completion(t)
	print("tur selesai")
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(root.get_node("GS").save_path + x)
	quit()
