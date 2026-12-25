extends "res://tests/main_babak2.gd"
## Semua gerbang, kota, dan situs di 63 daerah tersambung tanpa berjalan di jalur tepi (di sana pemain menyeberang ke daerah sebelah).
## WAKTU=170 ./run.sh headless --fixed-fps 60 -s res://tests/uji_gerbang.gd -- [--hanya=w53,w63] [--dari=0] [--peta]
func step_quest() -> void:
	var semua: Array = Wil.W.keys().slice(int(arg("dari", "0")))
	if arg("hanya", "") != "": semua = Array(arg("hanya", "").split(","))
	var t0 := Time.get_ticks_msec()
	for w: String in semua:
		if Time.get_ticks_msec() - t0 > 130000: print("SISANYA --dari=", Wil.W.keys().find(w)); break
		if W.peta != w: main.pergi(w)
		_ikat()
		await process_frame
		var g: AStarGrid2D = mgr._grid
		for i in 256: for t: Vector2i in [Vector2i(i, 0), Vector2i(i, 255), Vector2i(0, i), Vector2i(255, i)]:
			for k in 4:
				var u := t + (Vector2i(0, k) if t.y == 0 else Vector2i(0, -k) if t.y == 255 else Vector2i(k, 0) if t.x == 0 else Vector2i(-k, 0))
				g.set_point_solid(u, true)
		for s: String in W.masuk:
			var a: Vector2i = W.tile(W.lapang(W.masuk[s] - Vector2(main.SISI[s]) * 32.0))
			for b: Vector2 in [W.spawn] + W.masuk.values().map(func(p: Vector2) -> Vector2: return p):
				var u: Vector2i = W.tile(W.lapang(b))
				if W.tile(b) == W.tile(W.masuk[s]): continue
				if not g.is_point_solid(a) and not g.is_point_solid(u) and g.get_id_path(a, u).is_empty(): lapor("%s gerbang %s %s terputus dari %s" % [w, s, a, u])
		var luar: Vector2 = W.luar_arena()
		if luar.distance_to(W.spawn) < 260.0 or g.is_point_solid(W.tile(luar)) or g.get_id_path(W.tile(luar), W.tile(W.lapang(W.spawn))).is_empty(): lapor("%s tempat bangun di luar arena %s dari %s" % [w, W.tile(luar), W.tile(W.spawn)])
		if "--peta" in OS.get_cmdline_user_args():
			for y in range(120, 200, 2):
				var r := ""
				for x in range(200, 256): r += "#" if g.is_point_solid(Vector2i(x, y)) else "~" if W.water[y * 256 + x] > 0.1 else "."
				print(y, " ", r)
	GS.quest = D.QUESTS.size()      # selesai wajar; over = jatah habis dan selalu keluar 1
