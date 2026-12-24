extends SceneTree
## Bangun tiap peta lewat permainan sungguhan, lalu periksa semua tempat yang dituntut misi bisa dicapai.
## ./run.sh headless --fixed-fps 60 -s res://tests/uji_peta.gd [-- --only=lentera,kabut] [--benih=7]
var gagal := 0
func _init() -> void: _jalan.call_deferred()
func cek(ok: bool, s: String) -> void:
	if not ok:
		gagal += 1
		print("GAGAL: ", s)

func _jalan() -> void:
	await process_frame
	var GS: Node = root.get_node("GS")
	var W: Node = root.get_node("World")
	var B: Node = root.get_node("Bus")
	var D: Variant = load("res://logic/data.gd")
	GS.save_path = "user://save_uji_peta.json"
	var hanya: PackedStringArray = []
	var benih := 7
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="): hanya = a.substr(7).split(",")
		if a.begins_with("--benih="): benih = int(a.substr(8))
	var main: Node = load("res://core/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.start("api", false)
	GS.world_seed = benih
	for id: String in D.PETA:
		if hanya and not id in hanya or not D.PETA_SKRIP.has(id): continue      # benua: uji_benua.gd
		GS.bendera["kenal_kirana"] = true
		var t := Time.get_ticks_msec()
		main.pergi(id)
		print("%s: dibangun %d ms" % [id, Time.get_ticks_msec() - t])
		for i in 40: await process_frame
		paused = false
		var ruang := _ruang(W, W.tile(W.spawn))
		var bisa := func(p: Vector2) -> bool:      # 3 petak dari titiknya sudah cukup dekat
			var t0: Vector2i = W.tile(p)
			for y in range(-3, 4): for x in range(-3, 4): if ruang.has(t0 + Vector2i(x, y)): return true
			return false
		cek(W.gerbang != Vector2.ZERO and bisa.call(W.gerbang), id + ": gerbang")
		var warga := {}
		for n in W.warga: warga[n.id] = n.pos
		for n: String in D.NPCS:
			if not D.NPCS[n].get("ada", {id: ""} if D.PETA_SKRIP[id].NPCS.has(n) else {}).has(id): continue
			cek(warga.has(n) and bisa.call(warga.get(n, Vector2.ZERO)), "%s: warga %s" % [id, n])
		for q: Dictionary in D.QUESTS + D.SIDE.values():
			if q.peta != id: continue
			if q.type == "tempat": cek(W.tempat.has(q.what) and bisa.call(W.tempat.get(q.what, Vector2.ZERO)), "%s: tempat %s" % [id, q.what])
			if q.type == "kill" and D.ENEMIES[q.what].get("boss", false): cek(W.bos.get(q.what, Vector2.ZERO) != Vector2.ZERO and (q.what == "naga" or bisa.call(W.bos.get(q.what, Vector2.ZERO))), "%s: bos %s" % [id, q.what])
			elif q.type == "kill" and not q.get("serbu", false): cek(GS._habitat(q.what) != null, "%s: tidak ada tempat untuk %s" % [id, q.what])
		cek(not W.crystals.is_empty(), id + ": tanpa spirit vein")
		var en: Node = main.root.get_node("Entities/Enemies")
		for k: String in D.PETA_SKRIP[id].ENEMIES:      # tiap musuh hidup, memukul, dan mati tanpa galat
			if id == "langit" and k == "jubah": pass
			var e: Node2D = en.spawn(k, W.spawn + Vector2(60, 40), 3)
			cek(e != null and e.max_hp > 0.0, "%s: musuh %s" % [id, k])
			for i in 30: await physics_frame
			if is_instance_valid(e): e.hurt(1e9, "phys", Vector2.ZERO)
			for i in 10: await physics_frame
	print("GAGAL %d" % gagal if gagal else "LULUS")
	quit(mini(gagal, 1))

func _ruang(W: Node, dari: Vector2i) -> Dictionary:
	var g := {dari: true}
	var q: Array[Vector2i] = [dari]
	while not q.is_empty():
		var c: Vector2i = q.pop_back()
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n: Vector2i = c + d
			if g.has(n) or not W.inside(n) or W.solid[n.y * W.N + n.x] > 0 or W.depth_at(W.center(n)) > 1.2: continue
			g[n] = true
			q.append(n)
	return g
