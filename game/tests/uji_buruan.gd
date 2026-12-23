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
	for s in [7, 4242]:
		var lalu := ""
		for i in D.QUESTS.size():
			var q: Dictionary = D.QUESTS[i]
			if not q.type in ["kill", "collect"] or q.peta == "embun": continue
			var kind: String = q.what
			if q.type == "collect":
				kind = ""
				for k in D.TEMPUR: if D.TEMPUR[k].get("jatuh", {}).has(q.what): kind = k
			if kind == "" or not D.ENEMIES.has(kind) or D.ENEMIES[kind].get("boss", false): continue
			if q.peta != lalu:
				lalu = q.peta
				GS.new_game("api", s)
				GS.peta = lalu; W.reset(); W.peta = lalu
				load("res://world/gen_%s.gd" % lalu).new().generate(s + 7919 * D.PETA.keys().find(lalu))
			GS.quest = i
			GS._hab = {}
			var at: Variant = GS._habitat(kind)
			if at == null: at = W.spawn      # sudah di tempatnya
			var n := 0
			var m := 0
			for k in 2000:
				var p: Vector2 = at + Vector2.from_angle(randf() * TAU) * randf_range(310.0, 430.0)
				if not W.inside(W.tile(p)) or W.blocked(p) or p.distance_to(W.spawn) < E.SAFE: continue
				n += 1
				m += int(E.pick_kind(p) == kind)
			# permainan sungguhan: dalam ±25 detik buruan harus hidup di dekat pemain, walau peta sudah penuh musuh lain
			var mgr: Node = E.new()
			root.add_child(mgr)
			mgr.set_physics_process(false)
			var lain: String = "kalajengking" if kind == "mumi" else ""
			if lain != "": for k in 14: mgr.spawn(lain, at + Vector2(200, k * 9), 5)
			for k in 10: mgr._spawner(3.5, at)
			var hidup: int = mgr.list.filter(func(e: Node) -> bool: return e.kind == kind).size()
			mgr.free()
			if hidup == 0: gagal += 1
			var x := 100 * m / maxi(n, 1)
			if x < 10: gagal += 1
			print("  %s %s %s %s: %d%%, muncul %d" % ["ok   " if x >= 10 and hidup > 0 else "GAGAL", lalu, q.id, kind, x, hidup])
	print("selesai, gagal = ", gagal)
	quit(gagal)
