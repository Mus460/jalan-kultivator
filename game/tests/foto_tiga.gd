extends SceneTree
## Potret gaya 3D di beberapa tempat dan waktu dalam satu jalan, sekaligus mengukur fps.
## ./run.sh win --audio-driver Dummy --resolution 1920x1080 -s res://tests/foto_tiga.gd -- --dir=<folder> [--mutu=0..2] [--gaya=2] [--lapis] nama:x,y:tod[:cuaca] ...
func _initialize() -> void: _run.call_deferred()
func _run() -> void:
	await process_frame
	var W: Node = root.get_node("World")
	var GS: Node = root.get_node("GS")
	GS.save_path = "user://save_foto_tiga.json"
	var a := {"dir": "user://", "mutu": "1", "gaya": "2", "peta": "w63"}
	var titik: Array[String] = []
	for s in OS.get_cmdline_user_args():
		if s.begins_with("--"): a[s.get_slice("=", 0).substr(2)] = s.get_slice("=", 1)
		else: titik.append(s)
	var main: Node = load("res://core/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.ui.cfg_path = "user://settings_foto_tiga.cfg"
	main.ui.set_cfg("gaya", int(a.gaya))
	main.ui.set_cfg("quality", int(a.mutu))
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	GS.new_game("api", 7)
	GS.peta = a.peta
	main._bangun()
	if a.has("sekte"):
		var B: Object = root.get_node("Sekte").bangunan
		for q: String in String(a.sekte).split(","):      # id atau id+tingkat
			var id := q.rstrip("0123456789")
			var d: Dictionary = B.letak(id)
			if not d.get("ok", true): print(id, " ", d); continue
			B.s.b.append({"no": B.s.no, "id": id, "x": d.petak.x, "y": d.petak.y, "lv": maxi(1, int(q.trim_prefix(id))), "sisa": 0, "rusak": 0.0, "pindah": false})
			B.s.no += 1
			print(id, " ", d.petak)
			B._lupa()
			B.pasang()
		root.get_node("Bus").bangunan_berubah.emit()
	for s in titik:
		var p := s.split(":")
		var pl: Node2D = get_first_node_in_group("player")
		if p[1].begins_with("O") or p[1] == "tebing":      # petak pertama berisi benda itu, mis. O3; berdiri di belakangnya
			for i in range(W.N * 60, W.N * W.N):
				if (W.cliff[i] if p[1] == "tebing" else W.obj[i] == int(p[1].substr(1))) and i % W.N > 60 and i % W.N < 200: pl.position = Vector2(i % W.N - 1.4, i / W.N - 1.4) * 16.0; break
		elif p[1] != "": pl.position = W.center(Vector2i(int(p[1].get_slice(",", 0)), int(p[1].get_slice(",", 1))))
		pl._reset_view()
		W.tod = float(p[2])
		call_group("weather", "force", p[3] if p.size() > 3 else "cerah", 600.0)
		await create_timer(2.5).timeout
		if a.has("jurus"):      # semua jurus dasar berturut-turut ke arah kanan bawah
			pl.aim_override = pl.position + Vector2(60, 10)
			for id: String in ["api", "es", "petir", "angin"]:
				if not GS.skills.has(id): GS.skills[id] = 5
				GS.qi = 9999.0
				pl._cast_t = 0.0
				pl.cast(id)
				await create_timer(0.12).timeout
		if a.has("tata"):      # mode menaruh bangunan: dunia dijeda, kamera digeser menjauh dari pemain
			main.ui.open("bangun", a.tata)
			await create_timer(0.3).timeout
			main.ui.panel._mulai(a.tata, -1)
			await create_timer(0.3).timeout
			if main.ui.panel.tata: main.ui.panel.tata.gulir(Vector2(90, 40), true)
			await create_timer(1.0).timeout
		var t := Time.get_ticks_usec()
		for i in 40: await process_frame
		print("%s fps %.0f petak %s" % [p[0], 4e7 / (Time.get_ticks_usec() - t), W.tile(pl.position)])
		root.get_texture().get_image().save_png(a.dir + "/" + p[0] + ".png")
		if a.has("lapis"):
			var d: Node = main.root.get_node("Tiga")
			d.gambar.get_texture().get_image().save_png(a.dir + "/" + p[0] + "_3d.png")
			var l: Image = d._letak.get_texture().get_image()
			l.convert(Image.FORMAT_RGBA8)
			l.save_png(a.dir + "/" + p[0] + "_letak.png")
			print(d.gambar.size, d._kam.current, d._kam.position, d._kam.size, d._tanah.position, d._env.background_color, d._surya.light_energy)
	main.queue_free()
	await process_frame
	quit()
