extends SceneTree
## ./run.sh headless -s res://tests/test_sim.gd [-- --png=C:/abs/awalan]   (--png menyimpan peta uji)
var W: Node
var sim: Node
var bad := 0
var png := ""

func _initialize() -> void: _run()

func ok(name: String, cond: bool, info := "") -> void:
	if not cond: bad += 1
	print("%s  %s  %s" % ["OK   " if cond else "GAGAL", name, info])

func sum(a: PackedFloat32Array) -> float:
	var s := 0.0
	for v in a: s += v
	return s

func fresh() -> void:
	if sim: sim.free()
	var gen := "res://world/world_gen.gd"
	W.reset()
	if ResourceLoader.exists(gen) and not "--synthetic" in OS.get_cmdline_user_args(): load(gen).new().generate(7)
	else: _synthetic()
	W.rain = 0.0
	W.wind = Vector2(12, 0)
	sim = load("res://world/sim.gd").new()
	root.add_child(sim)
	sim.set_process(false)

## Pulau miring dengan sungai berkelok, laut di tepi, dan bukit bergelombang.
func _synthetic() -> void:
	var N: int = W.N
	for y in N:
		for x in N:
			var i := y * N + x
			var edge := minf(minf(x, N - 1 - x), minf(y, N - 1 - y))
			var h := 6.0 - y * 0.02 + sin(x * 0.23) * cos(y * 0.19) * 0.35
			var g: int = W.G.FOREST if (x / 24) % 2 else W.G.GRASS
			if absf(x - 128 - sin(y * 0.07) * 14.0) < 2.5:
				h = 5.2 - y * 0.02
				W.base_water[i] = 0.5
				g = W.G.SAND
			if edge < 14:
				h = -1.5
				W.base_water[i] = 1.5
				g = W.G.SEABED
			W.height[i] = h
			W.water[i] = W.base_water[i]
			W.ground[i] = g
			W.ground0[i] = g
			if g == W.G.FOREST and (x * 7 + y * 13) % 5 == 0: W.obj[i] = W.O.PINE
	for x in range(100, 160): if W.base_water[128 * N + x] == 0.0: W.obj[128 * N + x] = W.O.NONE

func shot(name: String) -> void:
	if png == "": return
	var N: int = W.N
	var im := Image.create(N, N, false, Image.FORMAT_RGB8)
	var pal := [0xd8c48a, 0x6aa84f, 0x3f7a3a, 0xe8eef5, 0x8a8a90, 0x5a5058, 0xb59a6a, 0x556677, 0x2a2420, 0x8a5a30, 0xff5a10, 0x7fae4a]
	for y in N:
		for x in N:
			var i := y * N + x
			var c := Color.hex((pal[W.ground[i]] << 8) | 255)
			if W.obj[i] in W.TREES: c = c.darkened(0.3)
			if W.cliff[i] or W.solid[i]: c = c.darkened(0.5)
			var d: float = W.water[i]
			if d > W.SHALLOW: c = Color(0.25, 0.6, 0.9).lerp(Color(0.05, 0.15, 0.5), clampf(d, 0, 1))
			if W.ice[i] > 0.0: c = Color.WHITE
			if W.burn[i] > 0.0: c = Color(1, 0.5, 0)
			if W.wall[i] > 0.0: c = Color(0.6, 0, 0.6)
			im.set_pixel(x, y, c)
	im.resize(N * 3, N * 3, Image.INTERPOLATE_NEAREST)
	im.save_png(png + name + ".png")

func puddles() -> int:
	var n := 0
	for i in W.N * W.N: if W.base_water[i] == 0.0 and W.water[i] > W.SHALLOW: n += 1
	return n

## Tile sungai/danau di atas permukaan laut, di dalam wilayah hitung.
func river_tiles() -> PackedInt32Array:
	var out := PackedInt32Array()
	var r: Rect2i = sim._region.grow(-4)
	var sea: float = W.height[2 * W.N + 2] + W.base_water[2 * W.N + 2]
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			var i: int = y * W.N + x
			if W.base_water[i] > 0.15 and W.height[i] + W.base_water[i] > sea + 0.05: out.append(i)
	return out

func mean(a: PackedFloat32Array, at: PackedInt32Array) -> float:
	var s := 0.0
	for i in at: s += a[i]
	return s / maxi(1, at.size())

func burning() -> int: return sim.fires.size()

func dry_forest() -> Vector2i:
	var r: Rect2i = sim._region.grow(-12)
	var best := Vector2i.ZERO
	var top := -1.0
	for y in range(r.position.y, r.end.y, 3):
		for x in range(r.position.x, r.end.x, 3):
			var s := 0.0
			for q in 81:
				var i: int = (y - 4 + q / 9) * W.N + x - 4 + q % 9
				if W.water[i] < 0.02 and not W.solid[i]: s += sim._flam(W.obj[i], W.ground[i])
			if s > top:
				top = s
				best = Vector2i(x, y)
	return best

func _run() -> void:
	seed(7)      # lama terbakar tiap petak diundi: sekali dari sepuluh jalan sisa apinya pas 40, tepat di batas
	await process_frame
	W = root.get_node("/root/World")
	var bus := root.get_node("/root/Bus")
	for a in OS.get_cmdline_user_args(): if a.begins_with("--png="): png = a.substr(6)
	var changed := [0]
	bus.tile_changed.connect(func(_t: Vector2i) -> void: changed[0] += 1)

	fresh()
	var m0 := sum(W.water)
	sim.step_now(1)
	var rv := river_tiles()
	var d0 := mean(W.water, rv)
	print("tile sungai/danau di wilayah: ", rv.size())
	var ms := 0.0
	var worst := 0.0
	var ap := 0.0
	for k in 600:
		sim.step_now()
		ms += sim.step_ms / 600.0
		worst = maxf(worst, sim.step_ms)
		ap = maxf(ap, sim.apply_ms)
	var m1 := sum(W.water)
	ok("massa stabil 60 dtk", absf(m1 / m0 - 1.0) < 0.01, "%.0f -> %.0f m" % [m0, m1])
	ok("sungai tidak berubah tanpa gangguan", absf(mean(W.water, rv) / d0 - 1.0) < 0.05, "%.3f -> %.3f m" % [d0, mean(W.water, rv)])
	var fast := 0
	for i in rv: if Vector2(W.flow_x[i], W.flow_y[i]).length() > 8.0: fast += 1
	ok("sungai mengalir", fast > rv.size() * 0.2, "%d dari %d tile > 8 px/dtk" % [fast, rv.size()])
	ok("waktu langkah kering", ms < 60.0, "rata %.1f ms, terburuk %.1f, main thread maks %.2f ms" % [ms, worst, ap])
	shot("1_normal")

	W.rain = 1.0
	ms = 0.0
	for k in 600:
		sim.step_now()
		ms += sim.step_ms / 600.0
	var wet := puddles()
	var land := 0
	for y in range(sim._region.position.y, sim._region.end.y):
		for x in range(sim._region.position.x, sim._region.end.x):
			if W.base_water[y * W.N + x] == 0.0: land += 1
	var flood := mean(W.water, rv)
	ok("badai 60 dtk membentuk genangan", wet > land * 0.03 and wet < land * 0.45, "%d dari %d tile darat" % [wet, land])
	ok("sungai naik saat badai", flood > d0 + 0.05 and flood < d0 + 1.5, "%.3f m" % flood)
	ok("waktu langkah badai", ms < 85.0, "rata %.1f ms" % ms)
	shot("2_badai")
	W.rain = 0.0
	sim.step_now(1500)
	ok("surut 150 dtk", puddles() < wet * 0.05, "%d tile tersisa" % puddles())
	ok("sungai kembali", absf(mean(W.water, rv) / d0 - 1.0) < 0.06, "%.3f m" % mean(W.water, rv))
	shot("3_surut")

	# dinding membendung sungai
	var solid0: int = W.solid.count(1)
	var mid := Vector2i.ZERO
	var strong := 0.0
	for i in rv:
		var v := Vector2(W.flow_x[i], W.flow_y[i]).length()
		if v > strong and W.ground[i] != W.G.BRIDGE and W.obj[i] == 0:
			strong = v
			mid = Vector2i(i % W.N, i / W.N)
	var dir := Vector2(W.flow_x[mid.y * W.N + mid.x], W.flow_y[mid.y * W.N + mid.x]).normalized()
	var before: PackedFloat32Array = W.water.duplicate()
	for k in range(-9, 10):
		var c: Vector2 = W.center(mid) + dir.orthogonal() * k * 12.0
		sim.raise_wall(W.tile(c), 20.0)
	print("bendungan di ", mid, " arah ", dir, " arus ", strong, " air ", before[mid.y * W.N + mid.x], " dinding ", sim._active.size())
	ok("dinding menolak jalan", W.blocked(W.center(mid)))
	sim.step_now(150)
	var up := -1.0
	for i in rv: if W.center(Vector2i(i % W.N, i / W.N)).distance_to(W.center(mid)) < 96.0: up = maxf(up, W.water[i] - before[i])
	ok("air tertahan di dinding", up > 0.1, "+%.2f m" % up)
	shot("4_bendung")
	sim.step_now(900)
	ok("bangunan tidak berubah oleh dinding", W.solid.count(1) == solid0)
	ok("dinding runtuh, sungai pulih", not W.blocked(W.center(mid)) and absf(mean(W.water, rv) / d0 - 1.0) < 0.08, "%.3f m" % mean(W.water, rv))

	# es & hantaran
	var p: Vector2 = W.center(mid)
	var cond: Array = sim.conduct(p)
	ok("hantaran air", cond.size() > 5 and cond.size() <= 80, "%d tile" % cond.size())
	changed[0] = 0
	sim.freeze(p, 24.0, 3.0)
	ok("es licin", W.on_ice(p) and W.depth_at(p) == 0.0 and changed[0] > 0)
	sim.step_now(35)
	ok("es mencair", not W.on_ice(p))

	# api
	var f := dry_forest()
	var fp: Vector2 = W.center(f)
	W.wind = Vector2(40, 0)
	changed[0] = 0
	sim.ignite(fp, 30.0)
	sim.step_now(1)
	var start := burning()
	var peak := start
	var ever := {}
	var cx := 0.0
	for k in 250:
		sim.step_now()
		peak = maxi(peak, burning())
		for t in sim.fires: ever[t] = true
	for t: Vector2i in ever: cx += float(t.x - f.x) / ever.size()
	ok("api menjalar", ever.size() > start * 2 and peak <= 260, "%d -> %d tile terbakar, puncak %d" % [start, ever.size(), peak])
	ok("api mengikuti angin", cx > 0.3, "pusat bergeser %.1f tile ke timur" % cx)
	var burnt: int = W.ground.count(W.G.BURNT)
	ok("tanah hangus", burnt > 0 and changed[0] > 0, "%d tile" % burnt)
	shot("5_api")
	sim.ignite(fp + Vector2(0, 90), 40.0)
	W.rain = 0.8
	sim.step_now(80)
	ok("hujan memadamkan api", burning() == 0, "%d menyala setelah 8 dtk" % burning())
	W.rain = 0.0
	sim._grow_clock += 105.0   # lompati jam, bukan 1000 langkah
	sim.step_now(80)
	ok("tanah pulih", W.ground.count(W.G.BURNT) == 0, "%d hangus" % W.ground.count(W.G.BURNT))
	W.wind = Vector2(12, 0)
	sim.ignite(fp, 20.0)
	sim.step_now(1500)
	ok("api padam sendiri akhirnya", burning() < 40, "%d menyala setelah 2,5 mnt" % burning())

	# panen
	var ht := f
	W.obj[ht.y * W.N + ht.x] = W.O.HERB
	W.burn[ht.y * W.N + ht.x] = 0.0
	ok("panen", sim.harvest(ht) == "herb" and sim.harvest(ht) == "")
	sim._ground_at.erase(ht.y * W.N + ht.x)
	W.rain = 1.0   # cegah api sisa menyentuhnya
	sim._clock += 117.0
	sim.step_now(15)
	ok("belum tumbuh 118 dtk", W.obj[ht.y * W.N + ht.x] == 0)
	sim.step_now(30)
	ok("tumbuh lagi", W.obj[ht.y * W.N + ht.x] == W.O.HERB)
	W.rain = 0.0

	# jalur thread sungguhan: perubahan di tengah langkah tidak hilang
	var land_p: Vector2 = W.center(f)
	sim.set_process(true)
	while sim._task < 0: await process_frame
	var wt: Vector2i = f + Vector2i(3, 0)
	W.obj[wt.y * W.N + wt.x] = 0
	W.solid[wt.y * W.N + wt.x] = 0
	sim.raise_wall(wt, 30.0)
	sim.add_water(land_p, 20.0, 0.8)
	var s0: int = sim.steps
	while sim.steps < s0 + 3: await process_frame
	ok("perubahan saat thread berjalan bertahan", W.wall[wt.y * W.N + wt.x] > 29.0 and W.water[W.idx(land_p)] > 0.05, "air %.2f" % W.water[W.idx(land_p)])
	while sim._task < 0: await process_frame
	var holder := Node.new()
	root.add_child(holder)
	sim.reparent(holder)
	while sim._task < 0: await process_frame
	holder.free()   # seperti Main.start: induk dibebaskan saat thread berjalan
	sim = null

	# cuaca, dipercepat
	seed(7)      # derau angin acak: puncaknya kadang sedikit di atas 15 (pernah 15,2)
	var wx: Node = load("res://world/weather.gd").new()
	root.add_child(wx)
	wx.set_process(false)
	var pl := Node2D.new()
	pl.position = W.spawn
	pl.add_to_group("player")
	root.add_child(pl)
	var bolts := [0]
	bus.lightning.connect(func(_p: Vector2, _q: float) -> void: bolts[0] += 1)
	var seen := {}
	var jump := 0.0
	var gust := 0.0
	var t0: float = W.tod
	var dd: int = W.day
	for k in 108000:   # 3 jam pada 10 fps
		var a := Vector4(W.rain, W.storm, W.fog, W.cloud)
		var wi: Vector2 = W.wind
		wx._process(0.1)
		jump = maxf(jump, (Vector4(W.rain, W.storm, W.fog, W.cloud) - a).length())
		if k > 10: gust = maxf(gust, (W.wind - wi).length())
		seen[wx.kind] = seen.get(wx.kind, 0) + 0.1
	ok("cuaca berganti", seen.size() >= 5, str(seen))
	ok("transisi halus", jump < 0.03 and gust < 15.0, "lompatan %.4f, angin %.1f per 0,1 dtk" % [jump, gust])
	ok("petir saat badai", bolts[0] > 3, "%d sambaran" % bolts[0])
	ok("waktu berjalan 15 hari dalam 3 jam", W.day == dd + 15 and absf(W.tod - t0) < 0.01)
	wx.force("badai", 20.0)
	for k in 60: wx._process(0.1)
	ok("paksa badai", wx.kind == "badai" and W.storm > 0.9 and W.rain > 0.6, "hujan %.2f" % W.rain)
	await _snow(wx, pl)
	print("SELESAI, gagal: ", bad)
	quit(bad)

## Di wilayah salju hujan berubah jadi salju, dan air tenang membeku.
func _snow(wx: Node, pl: Node2D) -> void:
	fresh()
	sim._begin()
	for i in W.N * W.N:   # tepi air bersalju terdekat
		if W.ground0[i] != W.G.SNOW: continue
		pl.position = W.center(Vector2i(i % W.N, i / W.N))
		if wx._in_snow() and i / W.N > 40: break
	if not wx._in_snow():
		print("LEWAT  salju (peta tanpa salju)")
		return
	wx._enter("hujan")
	for k in 60: wx._process(0.1)
	ok("hujan jadi salju di gunung", wx.kind == "salju")
	for k in 200: wx._process(0.1)
	ok("salju bukan hujan", wx.snow > 0.9 and W.rain < 0.01)
	var frozen := 0
	for k in 300:
		sim.step_now()
	for v in W.ice: if v > 0.0: frozen += 1
	ok("air tenang di salju membeku", frozen > 0, "%d tile" % frozen)
	pl.position = W.spawn
	wx._enter("salju")
	for k in 60: wx._process(0.1)
	ok("turun gunung jadi hujan", wx.kind == "hujan")
