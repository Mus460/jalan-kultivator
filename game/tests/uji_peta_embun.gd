extends "res://tests/test_world.gd"
## Morning Dew Isle hasil remake: semua tempat, warga, tapak rintis, dan desa bisa dicapai jalan kaki TANPA berenang, di banyak benih, sebelum dan sesudah tembok dan kapal pengungsi.
## ./run.sh headless -s res://tests/uji_peta_embun.gd [-- --seeds=1,2] [--out=C:/folder]
var EMBUN: GDScript
func _run(sd: int, out: String) -> void:
	EMBUN = load("res://world/gen_embun.gd")      # bukan preload: skripnya memakai autoload
	var GS: Node = root.get_node("GS")
	for quest: int in [0, GS.D.misi("teh")]:
		GS.quest = quest
		W.reset()
		var t0 := Time.get_ticks_msec()
		EMBUN.new().generate(sd)
		var ms := Time.get_ticks_msec() - t0
		_ok(ms < 4000, "waktu %d ms" % ms)
		if quest == 0:
			for id: String in EMBUN.RINTIS:
				var t: Vector2i = W.tile(W.tempat["rintis_" + id])
				for y in range(t.y - 3, t.y + 1):
					for x in range(t.x - 2, t.x + 3):
						var i := y * N + x
						_ok(not W.solid[i] and not W.obj[i] and not W.cliff[i] and W.base_water[i] <= 0.0 and absf(W.height[i] - W.height[t.y * N + t.x]) < 0.5, "%d: tapak %s tidak kosong di %d,%d" % [sd, id, x, y])
		for id: String in EMBUN.RINTIS:      # padat seperti saat dimainkan (World.pasang_rintis)
			var t: Vector2i = W.tile(W.tempat["rintis_" + id])
			for y in range(t.y - 2, t.y + 1): for x in range(t.x - 2, t.x + 3): W.solid[y * N + x] = 1
		var r := _kaki()
		for k: String in W.tempat: _ok(_dekat(r, W.idx(W.tempat[k])), "%d: tempat %s" % [sd, k])
		for n: Dictionary in W.warga: _ok(r[W.idx(n.pos)] == 1, "%d: warga %s" % [sd, n.id])
		for k: Dictionary in W.keramaian: for p: Vector2 in k.get("jalur", [k.get("titik")]): _ok(_dekat(r, W.idx(p)), "%d: jalur ramai %s" % [sd, W.tile(p)])
		_ok(r[W.idx(W.gerbang)] == 1, "%d: perahu" % sd)
		_ok(_reach()[W.idx(W.boss_naga)] == 1 and W.boss_naga.distance_to(W.tempat.dermaga_timur) > 40 * 16.0, "%d: naga jauh dari dermaga" % sd)
		_ok(W.tempat.dermaga_timur.x > W.tempat.pantai_timur.x and W.ground[W.idx(W.tempat.dermaga_timur)] == W.G.BRIDGE, "%d: dermaga di atas air" % sd)
		var badai: Dictionary = load("res://render/badai.gd").get_script_constant_map()
		var kiri := int((W.tempat.dermaga_timur.x + badai.UJUNG.embun.slice(1).min() - badai.LEBAR[1] * 0.6) / 16.0)
		_ok(range(N * N).all(func(i: int) -> bool: return (i & 255) < kiri or (i & 255) > 251 or W.base_water[i] > 0.0 or W.ground[i] == W.G.BRIDGE), "%d: Storm Wall hanya di atas laut" % sd)
		_ok(W.ground[W.idx(W.tempat.pantai_timur)] == W.G.SAND, "%d: pantai berpasir" % sd)
		_ok(W.buildings.any(func(b: Dictionary) -> bool: return b.art == "b_lentera_suar"), "%d: suar" % sd)
		print("benih %d misi %d: %d ms, %d bangunan" % [sd, quest, ms, W.buildings.size()])
		if out: _map(r).save_png("%s/embun_%d_%d.png" % [out, sd, quest])

## Jalan kaki saja: air dangkal boleh, berenang tidak.
func _kaki() -> PackedByteArray:
	var r := PackedByteArray(); r.resize(N * N)
	var q := PackedInt32Array([W.idx(W.spawn)])
	r[q[0]] = 1
	var k := 0
	while k < q.size():
		for st: int in [1, -1, N, -N]:
			var j := q[k] + st
			var p: Vector2 = W.center(Vector2i(j & 255, j >> 8))
			if r[j] or W.ground[j] == W.G.LAVA or W.blocked(p) or W.depth_at(p) > W.DEEP: continue
			r[j] = 1
			q.append(j)
		k += 1
	return r

func _dekat(r: PackedByteArray, i: int) -> bool:
	for y in range(-1, 2): for x in range(-1, 2): if r[i + y * N + x]: return true
	return false
