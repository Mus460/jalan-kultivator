extends SceneTree
## Penunjuk arah buruan tiap misi harus mengantar ke tempat buruannya benar-benar muncul. ./run.sh headless -s res://tests/uji_buruan.gd
func _initialize() -> void:
	await process_frame
	var W := root.get_node("World"); var GS := root.get_node("GS")
	var D: GDScript = GS.D
	GS.save_path = "user://save_uji_buruan_%d.json" % OS.get_process_id()
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	var main: Node = load("res://core/main.tscn").instantiate()
	root.add_child(main); current_scene = main
	await process_frame
	var E: GDScript = load("res://actors/enemies.gd")
	var gagal := 0
	for s in ([7] if "--cepat" in OS.get_cmdline_user_args() else [7, 4242]):
		var lalu := ""
		var samping: Array = D.SIDE.keys()
		samping.sort_custom(func(a: String, b: String) -> bool: return D.SIDE[a].peta < D.SIDE[b].peta)
		for i in D.QUESTS.size() + samping.size():
			var q: Dictionary = D.QUESTS[i] if i < D.QUESTS.size() else D.SIDE[samping[i - D.QUESTS.size()]]
			if not q.type in ["kill", "collect"] or q.peta == "embun": continue
			var kind: String = q.what
			if q.type == "collect":
				kind = ""
				for k in D.TEMPUR: if D.TEMPUR[k].get("jatuh", {}).has(q.what) and kind == "": kind = k
			if kind == "" or not D.ENEMIES.has(kind) or D.ENEMIES[kind].get("boss", false): continue
			var peta: String = q.peta
			if D.Wil.ada(peta) and q.type == "collect" and not D.spawn_di(peta).values().any(func(g: Dictionary) -> bool: return g.has(kind)):      # bahan dari provinsi lain, seperti kata misinya
				for w: String in D.Wil.W: if D.spawn_di(w).values().any(func(g: Dictionary) -> bool: return g.has(kind)): peta = w; break
			if peta != lalu:
				lalu = peta
				GS.new_game("api", s)
				GS.peta = lalu; W.reset(); W.peta = lalu
				load(D.PETA[lalu].gen).new().generate(s if D.Wil.ada(lalu) else s + 7919 * D.PETA.keys().find(lalu))
			GS.quest = mini(i, D.QUESTS.size())
			GS.sampingan = {} if i < D.QUESTS.size() else {samping[i - D.QUESTS.size()]: 0}
			GS._hab = {}
			var cari: Array = GS.buruan()      # bahan bisa dijatuhkan beberapa jenis hewan
			var at: Variant = GS._habitat(kind)
			if GS._target(q, false) == null: gagal += 1; print("  GAGAL %s %s: tidak ada penunjuk arah" % [lalu, q.get("id", q.get("title", ""))])
			if at == null: at = W.spawn      # sudah di tempatnya
			var n := 0
			var m := 0
			for k in 2000:
				var p: Vector2 = at + Vector2.from_angle(randf() * TAU) * randf_range(310.0, 430.0)
				if not W.inside(W.tile(p)) or W.blocked(p) or p.distance_to(W.spawn) < E.SAFE: continue
				n += 1
				m += int(E.pick_kind(p) in cari)
			# permainan sungguhan: dalam ±25 detik buruan harus hidup di dekat pemain, walau peta sudah penuh musuh lain
			var mgr: Node = E.new()
			root.add_child(mgr)
			mgr.set_physics_process(false)
			var lain: String = "kalajengking" if kind == "mumi" else ""
			if lain != "": for k in 14: mgr.spawn(lain, at + Vector2(200, k * 9), 5)
			for k in 10: mgr._spawner(3.5, at)
			var hidup: int = mgr.list.filter(func(e: Node) -> bool: return e.kind in cari).size()
			mgr.free()
			if hidup == 0: gagal += 1
			var x := 100 * m / maxi(n, 1)
			if x < 10: gagal += 1
			print("  %s %s %s %s: %d%%, muncul %d" % ["ok   " if x >= 10 and hidup > 0 else "GAGAL", lalu, q.get("id", q.get("title", "")), kind, x, hidup])
	print("selesai, gagal = ", gagal)
	quit(gagal)
