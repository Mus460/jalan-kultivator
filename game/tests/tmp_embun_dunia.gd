extends SceneTree
## ./run.sh headless -s res://tests/test_world.gd -- [--out=C:/folder] [--seeds=1,2,3]
## Flood fill di sini sengaja ditulis ulang dari World, tidak memakai hasil generator.
const N := 256
var W: Node
var fails := 0

func _initialize() -> void:
	await process_frame
	W = root.get_node("/root/World")
	var out := ""
	var seeds := PackedStringArray(["1", "7", "42", "1234", "99999", "777777"])
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
		if a.begins_with("--seeds="): seeds = a.substr(8).split(",")
	for sd in seeds: _run(int(sd), out)
	W.reset()
	load("res://world/gen_embun.gd").new().generate(7)
	var a: Array = [W.height, W.obj, W.ground, W.crystals.duplicate()]
	W.reset()
	load("res://world/gen_embun.gd").new().generate(7)
	_ok(a == [W.height, W.obj, W.ground, W.crystals], "deterministik")
	print("HASIL: ", "LULUS" if fails == 0 else "%d GAGAL" % fails)
	quit(mini(fails, 1))

func _ok(c: bool, what: String) -> void:
	if not c:
		fails += 1
		print("  GAGAL: ", what)

func _run(sd: int, out: String) -> void:
	W.reset()
	var t0 := Time.get_ticks_msec()
	load("res://world/gen_embun.gd").new().generate(sd)
	var ms := Time.get_ticks_msec() - t0
	_ok(ms < 4000, "waktu %d ms" % ms)
	var reach := _reach()
	var land := 0
	var land_ok := 0
	var g_count := {}
	var o_count := {}
	var o_bad := {}
	var leak := 0
	for i in N * N:
		var g: int = W.ground[i]
		g_count[g] = g_count.get(g, 0) + 1
		var o: int = W.obj[i]
		if o:
			o_count[o] = o_count.get(o, 0) + 1
			if (W.HARVEST.has(o) or o == W.O.CRYSTAL) and not _touch(reach, i): o_bad[o] = o_bad.get(o, 0) + 1
			_ok(not W.cliff[i] and not W.solid[i], "objek di tebing/bangunan")
			_ok(W.base_water[i] <= 0.0 or o == W.O.LOTUS, "objek darat di air")
		var x := i & 255
		var y := i >> 8
		if x < 3 or y < 3 or x > N - 4 or y > N - 4:
			_ok(W.base_water[i] > 0.7, "tepi peta harus laut dalam")
			continue
		if W.base_water[i] <= 0.0:
			if not W.cliff[i] and not W.solid[i] and g != W.G.LAVA and not o:
				land += 1
				land_ok += reach[i]
			# permukaan air tak boleh lebih tinggi dari darat di sebelahnya
			for st: int in [1, -1, N, -N]:
				if W.base_water[i + st] > 0.0 and W.height[i + st] + W.base_water[i + st] > W.height[i] + 0.001: leak += 1
	_ok(o_bad.is_empty(), "tanaman/kristal tak terjangkau %s" % o_bad)
	for o: int in [W.O.HERB, W.O.LOTUS, W.O.FLAMEFLOWER, W.O.ORE]: _ok(o_count.get(o, 0) >= 25, "jumlah tanaman %d = %d" % [o, o_count.get(o, 0)])
	for g: int in [W.G.SNOW, W.G.ASH, W.G.BAMBOO, W.G.FOREST, W.G.GRASS]: _ok(g_count.get(g, 0) > 700, "luas bioma %d = %d" % [g, g_count.get(g, 0)])
	_ok(g_count.get(W.G.LAVA, 0) > 60, "lava")
	_ok(g_count.get(W.G.BRIDGE, 0) > 0, "jembatan")
	_ok(land_ok > land * 0.97, "darat terjangkau %d/%d" % [land_ok, land])
	_ok(leak == 0, "air meluap di %d sisi" % leak)
	_ok(W.crystals.size() >= 10, "kristal %d" % W.crystals.size())
	var wi: int = W.idx(W.boss_wolf)
	var ni: int = W.idx(W.boss_naga)
	_ok(reach[wi] == 1 and W.ground[wi] == W.G.FOREST, "sarang serigala")
	_ok(reach[ni] == 1 and W.base_water[ni] > 1.5, "sarang naga")
	_ok(_near_land(ni, 12), "naga dekat darat")
	_ok(not W.blocked(W.spawn), "spawn bebas")
	_ok(W.warga.size() >= 4, "npc")
	for n in W.warga: _ok(reach[W.idx(n.pos)] == 1, "npc " + n.id)
	var rivers := _river_check()
	print("seed %d: %d ms, darat %d (%.1f%% terjangkau), sel sungai %d, jembatan %d, kristal %d, cekungan %.1f%%, objek %s" % [sd, ms, land, 100.0 * land_ok / land, rivers, g_count.get(W.G.BRIDGE, 0), W.crystals.size(), _puddles(), o_count])
	if out: _map(reach).save_png("%s/peta_%d.png" % [out, sd])

func _reach() -> PackedByteArray:
	var r := PackedByteArray(); r.resize(N * N)
	var q := PackedInt32Array([W.idx(W.spawn)])
	r[q[0]] = 1
	var k := 0
	while k < q.size():
		for st: int in [1, -1, N, -N]:
			var j := q[k] + st
			if r[j] or W.ground[j] == W.G.LAVA or W.blocked(W.center(Vector2i(j & 255, j >> 8))): continue
			r[j] = 1
			q.append(j)
		k += 1
	return r

func _touch(r: PackedByteArray, i: int) -> bool:
	return r[i] or r[i + 1] or r[i - 1] or r[i + N] or r[i - N]

func _near_land(i: int, d: int) -> bool:
	for y in range(-d, d + 1):
		for x in range(-d, d + 1):
			if W.base_water[i + y * N + x] <= 0.0: return true
	return false

## Tiap sel berarus: ikuti air ke tetangga yang permukaannya tidak lebih tinggi; harus sampai ke laut.
func _river_check() -> int:
	var sf := func(i: int) -> float: return W.height[i] + W.base_water[i]
	var ok := PackedByteArray(); ok.resize(N * N)
	var q := PackedInt32Array([0])
	ok[0] = 1
	var k := 0
	while k < q.size():   # dari laut naik ke hulu
		var i := q[k]
		k += 1
		for d in 8:
			var x: int = (i & 255) + [1, -1, 0, 0, 1, -1, 1, -1][d]
			var y: int = (i >> 8) + [0, 0, 1, -1, 1, 1, -1, -1][d]
			if x < 0 or y < 0 or x >= N or y >= N: continue
			var j := y * N + x
			if ok[j] or W.base_water[j] <= 0.0 or sf.call(j) < sf.call(i) - 0.001: continue
			ok[j] = 1
			q.append(j)
	var n := 0
	var bad := 0
	for i in N * N:
		if W.base_water[i] > 0.0:
			if W.flow_x[i] != 0.0 or W.flow_y[i] != 0.0: n += 1
			if not ok[i]: bad += 1
	_ok(n > 300, "sungai terlalu sedikit %d" % n)
	_ok(bad == 0, "%d sel air tidak mengalir ke laut" % bad)
	return n

## Persen darat yang lebih rendah dari semua tetangganya: benih genangan.
func _puddles() -> float:
	var n := 0
	var c := 0
	for i in range(N * 3, N * (N - 3)):
		if W.base_water[i] > 0.0 or W.cliff[i]: continue
		n += 1
		var lo := true
		for st: int in [1, -1, N, -N, N + 1, N - 1, -N + 1, -N - 1]:
			if W.height[i + st] <= W.height[i]: lo = false
		if lo: c += 1
	_ok(c > n * 0.004, "cekungan genangan %d" % c)
	return 100.0 * c / n

func _map(reach: PackedByteArray) -> Image:
	const Z := 4
	var pal := [Color("e3cf94"), Color("7fb554"), Color("4a8542"), Color("eef4fa"), Color("8f8f98"), Color("5a4c50"), Color("cbb089"), Color("2f6fae"), Color("332a26"), Color("9a5a2c"), Color("ff6a1c"), Color("9bbf4e")]
	var oc := { 1: Color("2d6330"), 2: Color("1f4f3a"), 3: Color("4f8a2c"), 4: Color("7fa3ad"), 5: Color("2c2224"), 6: Color("6f6c74"), 7: Color("ff3df2"), 8: Color("ffb0dc"), 9: Color("ffe23b"), 10: Color("1ee0ff"), 11: Color("fff3a0"), 12: Color("4dfff0"), 13: Color("ff9fc0") }
	var im := Image.create(N * Z, N * Z, false, Image.FORMAT_RGB8)
	for y in N:
		for x in N:
			var i := y * N + x
			var c: Color = pal[W.ground[i]]
			var w: float = W.base_water[i]
			if w > 0.0 and W.ground[i] != W.G.BRIDGE: c = Color("6cc3d8").lerp(Color("174a86"), clampf(w / 2.5, 0, 1))
			elif x > 0 and y > 0: c = c.lightened(clampf((W.height[i] - W.height[i - N - 1]) * 0.12, 0, 0.3)).darkened(clampf((W.height[i - N - 1] - W.height[i]) * 0.12, 0, 0.35))
			if w <= 0.0 and not reach[i] and not W.obj[i] and not W.cliff[i]: c = c.lerp(Color.RED, 0.5) if W.ground[i] != W.G.LAVA and not W.solid[i] else c
			if W.cliff[i]: c = Color("4b3a35")
			if W.solid[i]: c = Color("a02c2c")
			im.fill_rect(Rect2i(x * Z, y * Z, Z, Z), c)
			if W.obj[i]: im.fill_rect(Rect2i(x * Z + 1, y * Z + 1, 2 if W.obj[i] in W.TREES else 3, 2 if W.obj[i] in W.TREES else 3), oc[W.obj[i]])
	for p: Array in [[W.boss_wolf, Color.RED], [W.boss_naga, Color.MAGENTA], [W.spawn, Color.BLUE]]:
		im.fill_rect(Rect2i(Vector2i(p[0] / 16.0) * Z - Vector2i(5, 5), Vector2i(14, 14)), p[1])
	for p in W.crystals: im.fill_rect(Rect2i(Vector2i(p / 16.0) * Z - Vector2i(3, 3), Vector2i(10, 10)), Color("4dfff0"))
	return im
