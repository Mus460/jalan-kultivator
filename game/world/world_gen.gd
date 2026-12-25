extends RefCounted
## generate(seed) mengisi World: bentuk pulau -> danau -> priority-flood -> sungai -> tebing -> sekte
## -> lava -> jalan -> bioma -> pohon -> flood fill keterjangkauan -> kristal, bos, tanaman.
const N := 256
const NN := N * N
const DX: Array[int] = [1, -1, 0, 0, 1, -1, 1, -1]
const DY: Array[int] = [0, 0, 1, -1, 1, 1, -1, -1]
const STEP: Array[int] = [1, -1, N, -N, N + 1, N - 1, -N + 1, -N - 1]
const CX := 128.5   # pusat alun-alun, dalam tile
const CY := 128.5
const TIER0 := 5.0  # tebing pertama, lalu tiap TIER meter
const TIER := 4.0
const BLUFF := 1.5  # tebing pantai

var W := World
var rng := RandomNumberGenerator.new()
var h := PackedFloat32Array()       # tinggi akhir
var s := PackedFloat32Array()       # tinggi halus sebelum diteras; garis tebing = konturnya
var fill := PackedFloat32Array()    # tinggi limpas ke laut
var parent := PackedInt32Array()    # sel berikutnya ke arah laut
var water := PackedFloat32Array()
var fx := PackedFloat32Array()
var fy := PackedFloat32Array()
var ground := PackedByteArray()
var cliff := PackedByteArray()
var obj := PackedByteArray()
var solid := PackedByteArray()
var lake := PackedFloat32Array()    # 0 = bukan danau, makin ke tengah makin 1
var lakes: Array[Vector3] = []      # x, y, jari-jari
var river := PackedByteArray()
var keep := PackedByteArray()       # 1 = jangan ditumbuhi
var reach := PackedByteArray()      # 1 = terjangkau dari spawn
var volcano := Vector2.ZERO
var crystals: Array[Vector2i] = []
var _seed := 0

func generate(seed_value: int) -> void:
	_seed = seed_value
	rng.seed = seed_value
	for a in ["h", "s", "fill", "water", "fx", "fy", "lake"]:
		var f := PackedFloat32Array(); f.resize(NN); set(a, f)
	for a in ["ground", "cliff", "obj", "solid", "river", "keep", "reach"]:
		var b := PackedByteArray(); b.resize(NN); set(a, b)
	parent.resize(NN)
	W.buildings.clear(); W.warga.clear(); W.crystals.clear()
	_shape()
	_lakes()
	_flood()
	_rivers()
	_cliffs()
	_biomes()
	_sect()
	_lava()
	_roads()
	_micro_relief()
	_trees()
	_connect()
	_places()
	_plants()
	_publish()

func _noise(salt: int, freq: float, oct := 3) -> FastNoiseLite:
	var n := FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.seed = _seed * 31 + salt
	n.frequency = freq
	n.fractal_octaves = oct
	return n

# ---------- bentuk daratan ----------
func _shape() -> void:
	var coast := _noise(1, 0.014, 4)
	var hills := _noise(2, 0.022, 3)
	var ridge := _noise(3, 0.016, 2)
	ridge.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	var gap := _noise(4, 0.035, 1)
	volcano = Vector2(128 + rng.randf_range(-20, 20), rng.randf_range(191, 197))
	for y in N:
		for x in N:
			var i := y * N + x
			var px := x - CX
			var py := y - CY
			# superelips supaya pulau mengisi peta persegi
			var d := pow(pow(absf(px), 2.6) + pow(absf(py), 2.6), 1.0 / 2.6)
			var edge := minf(minf(x, y), minf(N - 1 - x, N - 1 - y))
			var m := minf(103.0 - d + coast.get_noise_2d(x, y) * 34.0, edge - 9.0)  # kira-kira jarak ke pantai, tile
			var v := Vector2(x, y).distance_to(volcano)
			m = maxf(m, 28.0 - v)
			if m < 0.0:
				s[i] = maxf(-7.0, m * 0.17)
				h[i] = s[i]
				continue
			var hl := hills.get_noise_2d(x, y)
			var e := 0.1 * minf(m, 8.0) + 2.4 * smoothstep(6.0, 26.0, m) + (hl * 3.4 + maxf(0.0, hl - 0.22) * 9.0) * smoothstep(8.0, 24.0, m)
			var north := smoothstep(98.0, 48.0, y + hl * 14.0) * smoothstep(5.0, 34.0, m)
			e += north * (8.0 + 12.0 * (ridge.get_noise_2d(x, y) * 0.5 + 0.5))
			if v < 34.0:
				var cone := 19.0 * pow(1.0 - v / 34.0, 1.25) + hl * 2.0
				e = lerpf(e, maxf(e, 3.0) * 0.4 + cone, smoothstep(34.0, 22.0, v))
				if v < 7.0: e = minf(e, 13.0)
			var c := Vector2(px, py).length()
			e = lerpf(e, 5.7, smoothstep(33.0, 23.0, c + hl * 7.0))
			e = maxf(e, 0.08 * minf(m, 8.0) + 0.06)
			s[i] = e
			var t := e * 0.6
			if e >= TIER0:
				var k := floorf((e - TIER0) / TIER)
				t = TIER0 + k * TIER + (e - TIER0 - k * TIER) * 0.35
			h[i] = lerpf(t, e * 0.9, smoothstep(0.2, 0.45, gap.get_noise_2d(x, y)))

# ---------- air ----------
var telaga: Array = [[72, 134, 12.0], [172, 78, 8.5], [206, 150, 7.0], [84, 186, 8.0]]      # barat (teratai), timur laut (telaga gunung), bambu, barat daya
func _lakes() -> void:
	var wob := _noise(5, 0.07, 2)
	for spec: Array in telaga:
		var c := Vector2(spec[0] + rng.randf_range(-7, 7), spec[1] + rng.randf_range(-8, 8))
		var r: float = spec[2]
		var ry := r * rng.randf_range(0.7, 0.95)
		var cells := PackedInt32Array()
		var ok := true
		for y in range(int(c.y - r * 1.6), int(c.y + r * 1.6)):
			for x in range(int(c.x - r * 1.6), int(c.x + r * 1.6)):
				var q := Vector2((x - c.x) / r, (y - c.y) / ry).length() + wob.get_noise_2d(x, y) * 0.55
				if q >= 1.0: continue
				if s[y * N + x] < 1.2: ok = false
				cells.append(y * N + x)
				lake[y * N + x] = clampf(1.0 - q, 0.01, 1.0)
		if ok: lakes.append(Vector3(c.x, c.y, r))
		for i in cells:
			if ok: h[i] = 0.0
			else: lake[i] = 0.0

## Priority-flood dari tepi peta dengan antrean ember 5 cm. fill < 0 berarti laut.
func _flood() -> void:
	var buckets: Array[PackedInt32Array] = []
	for k in 1400: buckets.append(PackedInt32Array())
	parent.fill(-2)
	for k in N:
		for i: int in [k, (N - 1) * N + k, k * N, k * N + N - 1]:
			if parent[i] != -2: continue
			parent[i] = -1
			fill[i] = h[i]
			buckets[int((h[i] + 10.0) * 20.0)].append(i)
	for q in buckets.size():
		var k := 0
		while k < buckets[q].size():
			var i := buckets[q][k]
			k += 1
			var x := i & 255
			var y := i >> 8
			for d in 8:
				var nx := x + DX[d]
				var ny := y + DY[d]
				if nx < 0 or ny < 0 or nx >= N or ny >= N: continue
				var j := ny * N + nx
				if parent[j] != -2: continue
				parent[j] = i
				var f := maxf(h[j], fill[i])
				fill[j] = f
				buckets[maxi(q, int((f + 10.0) * 20.0))].append(j)

func _rivers() -> void:
	var surf := PackedFloat32Array(); surf.resize(NN)
	for i in NN:
		if fill[i] < 0.0: water[i] = -h[i]
		elif lake[i] > 0.0: surf[i] = maxf(0.0, fill[i] - 0.15)   # semua sel satu danau punya fill sama
		else: h[i] = fill[i]   # cekungan besar diratakan; cekungan genangan datang dari relief mikro
	# mata air: pegunungan utara, berjauhan, ditambah limpasan tiap danau
	var springs: Array[int] = []
	for tries in 4000:
		if springs.size() >= 5: break
		var i := rng.randi_range(40, 95) * N + rng.randi_range(45, 210)
		if s[i] < 10.0 or lake[i] > 0.0: continue
		var far := true
		var steps := 0
		var e := i
		while e >= 0 and fill[e] >= 0.0:
			e = parent[e]
			steps += 1
		if steps < 48 - tries / 100: continue   # utamakan sungai panjang
		for o in springs:
			if Vector2(i & 255, i >> 8).distance_to(Vector2(o & 255, o >> 8)) < 30.0: far = false
		if far: springs.append(i)
	var seen := {}
	for i in NN:
		if lake[i] > 0.0 and not seen.has(fill[i]):
			seen[fill[i]] = true
			springs.append(i)
	# permukaan dihitung dari laut ke hulu supaya monoton; debit = jumlah sel di hulu
	var paths: Array[PackedInt32Array] = []
	var debit := PackedInt32Array(); debit.resize(NN)
	for sp in springs:
		var p := PackedInt32Array()
		var i := sp
		while i >= 0 and fill[i] >= 0.0:
			p.append(i)
			debit[i] = maxi(debit[i], p.size())
			i = parent[i]
		paths.append(p)
		var sf := 0.0
		for k in range(p.size() - 1, -1, -1):
			var c := p[k]
			if lake[c] <= 0.0: surf[c] = maxf(sf, fill[c] - 0.35)
			sf = surf[c]
	var bend_x := _noise(15, 0.035, 2)
	var bend_y := _noise(16, 0.035, 2)
	# kelokan: garis tengah digeser medan halus, sehingga percabangan tetap menyatu; nol di muara dan danau
	var bent := func(c: int) -> Vector2:
		var q := Vector2(c & 255, c >> 8)
		var amp := 13.0 * smoothstep(0.3, 2.6, s[c]) * (1.0 - 0.6 * smoothstep(8.0, 12.0, s[c]))
		for l in lakes: amp *= smoothstep(l.z * 1.2, l.z * 1.2 + 10.0, q.distance_to(Vector2(l.x, l.y)))
		return q + Vector2(bend_x.get_noise_2d(q.x, q.y), bend_y.get_noise_2d(q.x, q.y)) * amp
	# ukir: tiap sel memakai garis tengah terdekat
	var near := PackedFloat32Array(); near.resize(NN); near.fill(99.0)
	var bank_s := PackedFloat32Array(); bank_s.resize(NN)
	var bank_d := PackedFloat32Array(); bank_d.resize(NN); bank_d.fill(99.0)
	var done := PackedByteArray(); done.resize(NN)
	for p in paths:
		for k in p.size():
			var c := p[k]
			if done[c]: break
			done[c] = 1
			if lake[c] > 0.0: continue
			var r := 1.15 + minf(debit[c], 110.0) / 110.0 * 1.5
			if k < 3: r = 2.1   # kolam mata air
			var dir := Vector2.ZERO
			var a := c
			for z in 5:
				if parent[a] >= 0: a = parent[a]
			var at: Vector2 = bent.call(c)
			var to: Vector2 = bent.call(a)
			dir = (to - at).normalized()
			var drop := surf[c] - maxf(0.0, surf[a] if fill[a] >= 0.0 else 0.0)
			var speed := clampf(26.0 + drop * 14.0, 26.0, 75.0)
			var nx: Vector2 = bent.call(parent[c]) if parent[c] >= 0 else at
			for o: Vector2 in ([at, (at + nx) * 0.5] if at.distance_to(nx) > 1.6 else [at]):   # tutup celah renggang
				var cx := roundi(o.x)
				var cy := roundi(o.y)
				for y in range(maxi(1, cy - 6), mini(N - 1, cy + 7)):
					for x in range(maxi(1, cx - 6), mini(N - 1, cx + 7)):
						var j := y * N + x
						if fill[j] < 0.0 or lake[j] > 0.0: continue
						var d := sqrt((x - cx) * (x - cx) + (y - cy) * (y - cy))
						if d <= r:
							if d >= near[j]: continue
							near[j] = d
							river[j] = 1
							var dep := 0.22 + (0.25 + 0.27 * r) * (1.0 - d / (r + 0.4))
							water[j] = dep
							h[j] = surf[c] - dep
							fx[j] = dir.x * speed * (1.0 - 0.45 * d / r)
							fy[j] = dir.y * speed * (1.0 - 0.45 * d / r)
						elif d - r < bank_d[j]:
							bank_d[j] = d - r
							bank_s[j] = surf[c]
	# danau: dasar mangkuk, dan tepinya ikut landai seperti tepi sungai
	for y in range(6, N - 6):
		for x in range(6, N - 6):
			var i := y * N + x
			if lake[i] <= 0.0: continue
			var dep := 0.2 + 2.4 * lake[i]
			water[i] = dep
			h[i] = surf[i] - dep
			if lake[i - 1] > 0.0 and lake[i + 1] > 0.0 and lake[i - N] > 0.0 and lake[i + N] > 0.0: continue
			for yy in range(-5, 6):
				for xx in range(-5, 6):
					var j := i + yy * N + xx
					var d := sqrt(xx * xx + yy * yy)
					if lake[j] <= 0.0 and d < bank_d[j]:
						bank_d[j] = d
						bank_s[j] = surf[i]
	# kelokan yang berimpitan bisa membuat lubang: naikkan permukaan dari laut ke hulu sampai monoton
	var lvl := PackedFloat32Array(); lvl.resize(NN); lvl.fill(1e9)
	var q := PackedInt32Array()
	for i in NN:
		if fill[i] < 0.0:
			lvl[i] = 0.0
			q.append(i)
	var qk := 0
	while qk < q.size():
		var i := q[qk]
		qk += 1
		var x := i & 255
		var y := i >> 8
		if x < 1 or y < 1 or x > N - 2 or y > N - 2: continue
		for st: int in STEP:
			var j := i + st
			if water[j] <= 0.0 or fill[j] < 0.0: continue
			var up := maxf(h[j] + water[j], lvl[i])
			if up < lvl[j] - 0.0005:
				lvl[j] = up
				q.append(j)
	for i in NN:
		if water[i] > 0.0 and fill[i] >= 0.0:
			if lvl[i] < 1e8: h[i] = lvl[i] - water[i]
			else:   # sisa potongan yang terpisah dari aliran
				h[i] = h[i] + water[i]
				water[i] = 0.0
				river[i] = 0
				fx[i] = 0.0
				fy[i] = 0.0
	for i in NN:
		if bank_d[i] < 6.0 and water[i] <= 0.0:
			h[i] = clampf(h[i], bank_s[i] + 0.14, bank_s[i] + 0.2 + bank_d[i] * 0.75)
		elif water[i] <= 0.0: h[i] = maxf(h[i], 0.12)

# ---------- tebing ----------
func _tier(e: float) -> int:
	return 0 if e < TIER0 else 1 + int((e - TIER0) / TIER)

func _cliffs() -> void:
	var gap := _noise(4, 0.035, 1)
	var bluff := _noise(6, 0.02, 2)
	for y in range(2, N - 2):
		for x in range(2, N - 2):
			var i := y * N + x
			if water[i] > 0.0 or s[i] < BLUFF: continue
			var lo := minf(minf(s[i - 1], s[i + 1]), minf(s[i - N], s[i + N]))
			var is_cliff := _tier(lo) < _tier(s[i]) and gap.get_noise_2d(x, y) < 0.32
			# lereng curam: lewati tiap tebing kedua supaya undakan tidak berdempetan
			if is_cliff and _tier(s[i]) % 2 == 0 and Vector2(s[i + 1] - s[i - 1], s[i + N] - s[i - N]).length() > 1.0: is_cliff = false
			if not is_cliff and lo < BLUFF: is_cliff = bluff.get_noise_2d(x, y) > 0.12
			if is_cliff: cliff[i] = 1
	_prune(9)

## Buang gugus tebing yang lebih kecil dari least petak.
func _prune(least: int) -> void:
	var seen := PackedByteArray(); seen.resize(NN)
	for i in NN:
		if not cliff[i] or seen[i]: continue
		var comp := PackedInt32Array([i])
		seen[i] = 1
		var k := 0
		while k < comp.size():
			for st in STEP:
				var j := comp[k] + st
				if cliff[j] and not seen[j]:
					seen[j] = 1
					comp.append(j)
			k += 1
		if comp.size() < least:
			for j in comp: cliff[j] = 0

# ---------- bioma ----------
func _biomes() -> void:
	var warp := _noise(7, 0.03, 3)
	var wood := _noise(8, 0.018, 3)
	var patch := _noise(9, 0.06, 2)
	for y in N:
		for x in N:
			var i := y * N + x
			if water[i] > 0.0:
				ground[i] = W.G.SEABED
				continue
			var w := warp.get_noise_2d(x, y)
			var pt := patch.get_noise_2d(x, y)
			var g: int = W.G.GRASS
			var v := Vector2(x, y).distance_to(volcano) + w * 16.0
			var b := Vector2((x - 203.0) / 36.0, (y - 126.0) / 36.0).length() + w * 0.5
			var c := Vector2(x - CX, y - CY).length() + w * 14.0
			if v < 34.0:
				g = W.G.STONE if pt > 0.34 else W.G.ASH
			elif y + w * 20.0 - (s[i] - 9.0) * 1.2 < 76.0:
				g = W.G.STONE if pt + (s[i] - 14.0) * 0.012 > 0.32 else W.G.SNOW
			elif s[i] < 0.75: g = W.G.SAND
			elif b < 1.0 and c > 32.0: g = W.G.BAMBOO
			elif c > 27.0 and wood.get_noise_2d(x, y) + (0.16 if x < 110 else 0.0) + smoothstep(30.0, 60.0, c) * 0.12 > 0.1: g = W.G.FOREST
			elif s[i] > 9.0 and pt > 0.0: g = W.G.STONE
			# tepi danau & sungai berpasir di dataran rendah
			if (g == W.G.GRASS or g == W.G.FOREST) and pt > 0.05 and x > 2 and y > 2 and x < N - 2 and y < N - 2:
				if water[i - 1] > 0.0 or water[i + 1] > 0.0 or water[i - N] > 0.0 or water[i + N] > 0.0: g = W.G.SAND
			ground[i] = g

# ---------- sekte ----------
func _pave(x0: int, y0: int, x1: int, y1: int) -> void:
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			ground[y * N + x] = W.G.PATH
			keep[y * N + x] = 1

## cx = tengah (tile, boleh setengah), bottom = baris tapak terbawah, w x d = tapak dalam tile; gate = hanya kedua ujungnya yang padat
func _building(art: String, cx: float, bottom: int, w: int, d: int, gate := false) -> void:
	W.buildings.append({ "art": art, "pos": Vector2(cx * 16.0, (bottom + 1) * 16.0) })
	var x0 := roundi(cx - w / 2.0)
	for y in range(bottom - d - 1, bottom + 2):
		for x in range(x0 - 1, x0 + w + 1):
			var i := y * N + x
			keep[i] = 1
			cliff[i] = 0
			if y > bottom - d and y <= bottom and x >= x0 and x < x0 + w:
				if not gate or (x == x0 or x == x0 + w - 1 if w > 1 else y == bottom or y == bottom - d + 1): solid[i] = 1

func _sect() -> void:
	var rough := _noise(10, 0.15, 1)
	for y in range(100, 158):
		for x in range(100, 158):
			var i := y * N + x
			var c := Vector2(x + 0.5 - CX, y + 0.5 - CY - 1.0).length()
			if c < 21.0 and water[i] <= 0.0: cliff[i] = 0
			if c < 8.6 + rough.get_noise_2d(x, y): _pave(x, y, x, y)
	_pave(125, 120, 131, 128)   # ke aula
	_pave(112, 122, 145, 123)   # depan pagoda
	_pave(111, 132, 147, 133)   # depan rumah & tempa
	_pave(127, 130, 130, 148)   # ke gerbang
	_pave(116, 139, 141, 139)   # rumah murid
	_building("b_hall", CX, 119, 9, 4)
	_building("b_pagoda", 114.0, 121, 4, 3)
	_building("b_pagoda", 143.0, 121, 4, 3)
	_building("b_house", 113.5, 131, 5, 3)
	_building("b_forge", 145.0, 131, 4, 3)
	_building("b_house", 118.5, 138, 5, 3)
	_building("b_house", 138.5, 138, 5, 3)
	_building("b_cauldron", 120.0, 126, 2, 1)
	_building("b_gate", CX, 143, 5, 1, true)
	_building("b_perahu", 137.0, 146, 6, 2)
	W.gerbang = W.center(Vector2i(136, 148))
	_pave(130, 147, 139, 148)
	W.tempat["bangku"] = W.center(Vector2i(130, 124))
	for n: Array in [["tetua", 128, 122], ["alkemis", 122, 127], ["pedagang", 142, 132], ["kitab", 114, 123], ["laras", 134, 133], ["bayu", 146, 127], ["kirana", 121, 134], ["arga", 125, 135], ["murid", 128, 127]]:
		W.warga.append({ "id": n[0], "pos": W.center(Vector2i(n[1], n[2])) })
		keep[n[2] * N + n[1]] = 1
	for l: Vector2i in [Vector2i(124, 121), Vector2i(132, 121), Vector2i(119, 121), Vector2i(137, 121),
			Vector2i(120, 134), Vector2i(136, 134), Vector2i(126, 141), Vector2i(131, 141), Vector2i(126, 146),
			Vector2i(131, 146), Vector2i(110, 134), Vector2i(148, 134)]:
		_lantern(l.y * N + l.x)
	W.spawn = W.center(Vector2i(128, 130))

func _lantern(i: int) -> void:
	if solid[i] or water[i] > 0.0 or cliff[i]: return
	obj[i] = W.O.LANTERN
	keep[i] = 1

# ---------- lava ----------
func _lava() -> void:
	var wob := _noise(11, 0.12, 2)
	var vi := int(volcano.y) * N + int(volcano.x)
	for y in range(-9, 10):
		for x in range(-9, 10):
			var i := vi + y * N + x
			if sqrt(x * x + y * y) + wob.get_noise_2d(x, y) * 4.0 < 6.0:
				ground[i] = W.G.LAVA
				cliff[i] = 0
	var a0 := rng.randf() * TAU
	for k in 4:   # aliran menuruni kerucut, berkelok
		var ang := a0 + k * TAU / 4.0 + rng.randf_range(-0.4, 0.4)
		var p := volcano + Vector2.from_angle(ang) * 5.0
		var length := rng.randi_range(18, 30)
		for z in length:
			var turn := wob.get_noise_2d(z * 1.5, k * 90.0) * 1.9
			p += Vector2.from_angle(ang + turn)
			var i := int(p.y) * N + int(p.x)
			if water[i] > 0.0 or s[i] < 1.0: break
			# kerak dingin tiap beberapa tile supaya aliran bisa diseberangi
			var crust := z % 9 > 6
			for st: int in ([0, 1, N, N + 1] if z < length * 0.7 else [0, 1]):
				var j := i + st
				if water[j] > 0.0 or solid[j]: continue
				ground[j] = W.G.STONE if crust and z > 3 else W.G.LAVA
				cliff[j] = 0
	for y in range(-32, 33):     # kolam lava lepas
		for x in range(-32, 33):
			var i := vi + y * N + x
			if ground[i] == W.G.ASH and not cliff[i] and wob.get_noise_2d(x + 300, y) > 0.55: ground[i] = W.G.LAVA

# ---------- jalan ----------
## Titik kering, datar, bebas tebing, terdekat ke p.
func _dry_near(p: Vector2, r: int) -> Vector2i:
	var best := Vector2i(p)
	var bd := 1e9
	for y in range(int(p.y) - 22, int(p.y) + 23):
		for x in range(int(p.x) - 22, int(p.x) + 23):
			var d := Vector2(x, y).distance_to(p)
			if d >= bd or x < 8 or y < 8 or x > N - 9 or y > N - 9: continue
			var ok := true
			for yy in range(-r, r + 1):
				for xx in range(-r, r + 1):
					var j := (y + yy) * N + x + xx
					if water[j] > 0.0 or cliff[j] or s[j] < 1.0 or ground[j] == W.G.LAVA:
						ok = false
						break
				if not ok: break
			if ok:
				bd = d
				best = Vector2i(x, y)
	return best

func _roads() -> void:
	# tujuan jalan = altar kristal: puncak utara, telaga, bambu, kaki gunung api, hutan barat, danau barat
	var sites: Array[Vector2i] = []
	for q: Vector2 in [Vector2(122, 60), Vector2(182, 62), Vector2(202, 122), Vector2(volcano.x + 2, volcano.y - 27), Vector2(74, 172), Vector2(60, 118)]:
		sites.append(_dry_near(q + Vector2(rng.randf_range(-9, 9), rng.randf_range(-5, 5)), 3))
	_buka_jalan(146 * N + 128, sites, true)

var jejak: Array[PackedInt32Array] = []      # sel tiap jalan, dari tujuan ke start
## Jalan dari sel start ke tiap tujuan. altar = tiap tujuan diberi urat roh, dan minimal satu jalan menyeberang sungai.
func _buka_jalan(start: int, sites: Array[Vector2i], altar: bool) -> void:
	# Dijkstra tunggal dari alun-alun, antrean cincin; semua jalan bercabang dari pohon yang sama
	var wob := _noise(12, 0.08, 2)
	var dist := PackedInt32Array(); dist.resize(NN); dist.fill(1 << 30)
	var from := PackedInt32Array(); from.resize(NN); from.fill(-1)
	var ring: Array[PackedInt32Array] = []
	for k in 256: ring.append(PackedInt32Array())
	var mepet := PackedByteArray(); mepet.resize(NN)      # dua petak di sekitar bangunan; hanya benua, supaya pulau yang sudah dimainkan tidak bergeser
	if not altar:
		for i in range(2 * N + 2, NN - 2 * N - 2):
			if solid[i]: for y in range(-2, 3): for x in range(-2, 3): mepet[i + y * N + x] = 1
	dist[start] = 0
	ring[0].append(start)
	var c := 0
	var idle := 0
	while idle < 256:
		var b := ring[c & 255]
		idle = idle + 1 if b.is_empty() else 0
		for i in b:
			if dist[i] != c: continue
			var x := i & 255
			var y := i >> 8
			if x < 8 or y < 8 or x > N - 9 or y > N - 9: continue
			var wet := water[i] > 0.0
			for st: int in STEP:
				var diag := absi(st) != 1 and absi(st) != N
				if wet and st != i - from[i]: continue   # jembatan harus lurus
				var j := i + st
				if solid[j] or ground[j] == W.G.LAVA or obj[j] or (water[j] > 0.0 and not river[j]): continue
				if diag and river[j]: continue
				var cost := 10
				if river[j]: cost = 55
				elif ground[j] == W.G.PATH: cost = 4
				else: cost += int(wob.get_noise_2d(j & 255, j >> 8) * 14.0 + minf(absf(h[j] - h[i]), 2.0) * 25.0) + (60 if cliff[j] else 0)
				if not river[j] and river[j + 1] + river[j - 1] + river[j + N] + river[j - N] > 0: cost += 14
				if mepet[j] and ground[j] != W.G.PATH: cost += 40
				cost = clampi(cost, 4, 180) * (7 if diag else 5) / 5   # harus positif dan < 256 untuk antrean cincin
				if dist[i] + cost < dist[j]:
					dist[j] = dist[i] + cost
					from[j] = i
					ring[dist[j] & 255].append(j)
		ring[c & 255] = PackedInt32Array()
		c += 1
	# tiap sel tahu apakah jalannya menyeberang sungai; bila tak satu altar pun, tambah altar di seberang
	var over := func(i: int) -> bool:
		while i >= 0:
			if river[i]: return true
			i = from[i]
		return false
	if altar and not sites.any(func(q: Vector2i) -> bool: return over.call(q.y * N + q.x)):
		var best := 1 << 30
		var far_site := Vector2i.ZERO
		for y in range(12, N - 12, 3):
			for x in range(12, N - 12, 3):
				var i := y * N + x
				if dist[i] >= best or river[i] or cliff[i] or not over.call(i): continue
				var q := _dry_near(Vector2(x, y), 3)
				if absi(q.x - x) + absi(q.y - y) > 2 or not over.call(q.y * N + q.x): continue
				best = dist[i]
				far_site = q
		if best < 1 << 30: sites.append(far_site)
	var road := PackedInt32Array()
	for t in sites:
		var i := t.y * N + t.x
		var n := 0
		var sel := PackedInt32Array()
		jejak.append(sel)
		while i != start and from[i] >= 0:
			sel.append(i)
			var st := i - from[i]
			var side := N if absi(st) == 1 else 1
			if water[i] > 0.0:
				for lane: int in [-side, 0, side]:
					# tiap lajur diteruskan sampai menyentuh tepi
					for dir: int in [st, -st]:
						var j := i + lane
						for z in 5:
							if not river[j]: break
							ground[j] = W.G.BRIDGE
							keep[j] = 1
							j += dir
			else:
				for j: int in [i, i + 1, i + N, i + N + 1]: _road_cell(j, road)
				if n % 11 == 5:
					var l := i + side * (2 if n % 2 else -1)
					if ground[l] != W.G.PATH and ground[l] != W.G.LAVA: _lantern(l)
			n += 1
			i = from[i]
		jejak[-1] = sel
	if altar: for t in sites: _shrine(t, road)
	# landaikan jalan yang menembus tebing
	for pass_n in 4:
		for i in road:
			if water[i] <= 0.0 and not river[i - 1] and not river[i + 1] and not river[i - N] and not river[i + N]:
				h[i] = (h[i] * 2.0 + h[i - 1] + h[i + 1] + h[i - N] + h[i + N]) / 6.0
	for i in road:   # sprite pohon menjulang ke atas, jadi sisi selatan jalan dikosongkan lebih lebar
		for st: int in [1, -1, -N, N, 2 * N]: keep[i + st] = 1

func _road_cell(i: int, road: PackedInt32Array) -> void:
	if water[i] > 0.0 or solid[i]: return
	if obj[i] == W.O.LANTERN and ground[i] != W.G.PATH: obj[i] = W.O.NONE
	cliff[i] = 0
	for st: int in [1, -1, N, -N]:   # sisi selebar satu tile dibuka supaya celah tidak sempit
		if absf(h[i + st] - h[i]) < 1.0: cliff[i + st] = 0
	ground[i] = W.G.PATH
	keep[i] = 1
	road.append(i)

func _shrine(t: Vector2i, road: PackedInt32Array) -> void:
	for y in range(-3, 4):
		for x in range(-3, 4):
			if x * x + y * y < 11: _road_cell((t.y + y) * N + t.x + x, road)
	for q: Vector2i in [Vector2i(-2, -2), Vector2i(2, -2), Vector2i(-2, 2), Vector2i(2, 2)]:
		_lantern((t.y + q.y) * N + t.x + q.x)
	_crystal(t)

func _crystal(t: Vector2i) -> void:
	obj[t.y * N + t.x] = W.O.CRYSTAL
	keep[t.y * N + t.x] = 1
	crystals.append(t)
	W.crystals.append(W.center(t))

# ---------- relief mikro ----------
func _micro_relief() -> void:
	var n := _noise(13, 0.13, 2)
	for y in range(1, N - 1):
		for x in range(1, N - 1):
			var i := y * N + x
			if water[i] > 0.0 or solid[i]: continue
			var top := -1.0   # permukaan air tertinggi di sebelah: darat jadi tanggulnya
			for st: int in STEP:
				if water[i + st] > 0.0: top = maxf(top, h[i + st] + water[i + st])
			if top > -1.0:
				h[i] = maxf(h[i], top + 0.12)
				continue
			h[i] = maxf(0.1, h[i] + n.get_noise_2d(x, y) * (0.10 if ground[i] == W.G.PATH else 0.22))
	# sungai dan relief mengubah tinggi: tebing yang tidak lagi punya sisi rendah (>0,8 m) hanya penghalang tanpa bentuk
	var flat := PackedInt32Array()
	for y in range(2, N - 2):
		for x in range(2, N - 2):
			var i := y * N + x
			if not cliff[i]: continue
			var lo := h[i]
			for st: int in [1, -1, N, -N, N + 1, N - 1, -N + 1, -N - 1]: lo = minf(lo, h[i + st])
			if lo >= h[i] - 0.8: flat.append(i)
	for i in flat: cliff[i] = 0
	_prune(4)

# ---------- pohon & batu ----------
func _trees() -> void:
	var clump := _noise(14, 0.07, 2)
	var G := W.G
	var O := W.O
	for y in range(4, N - 4):
		for x in range(4, N - 4):
			var i := y * N + x
			if keep[i] or water[i] > 0.0 or cliff[i] or solid[i] or obj[i]: continue
			var c := clump.get_noise_2d(x, y)
			var r := rng.randf()
			var roll := rng.randf()
			var o: int = O.NONE
			var big := true
			match ground[i]:
				G.GRASS:
					var sect := Vector2(x - CX, y - CY).length() < 26.0
					if sect: o = O.PEACH if r < 0.10 else O.NONE
					elif r < 0.025 + maxf(0.0, c - 0.15) * 0.5: o = O.OAK if roll < 0.8 else (O.PEACH if roll < 0.88 else O.PINE)
					elif r > 0.993: o = O.ROCK
				G.FOREST:
					if r < clampf(0.24 + c * 0.45, 0.03, 0.4): o = O.OAK if roll + c < 0.55 else O.PINE
					elif r > 0.99: o = O.ROCK
				G.BAMBOO:
					big = false
					if r < clampf(0.34 + c * 0.9, 0.0, 0.5): o = O.BAMBOO
				G.SNOW:
					if r < clampf(0.10 + c * 0.35, 0.01, 0.28): o = O.SNOWPINE if roll < 0.93 else O.DEADTREE
					elif r > 0.985: o = O.ROCK
				G.ASH:
					if r < 0.035 + maxf(0.0, c) * 0.12: o = O.DEADTREE
					elif r > 0.975: o = O.ROCK
				G.STONE:
					if r < 0.07: o = O.ROCK
				G.SAND:
					if r < 0.012: o = O.ROCK
			if o != O.NONE and o != O.ROCK and big and (obj[i - 1] or obj[i - N] or obj[i - N - 1] or obj[i - N + 1]) and roll > 0.12: continue
			obj[i] = o

# ---------- keterjangkauan ----------
## Sel yang bisa dilalui berjalan/berenang, 4 arah.
func _open(i: int) -> bool:
	if cliff[i] or solid[i] or ground[i] == W.G.LAVA: return false
	var o := obj[i]
	return o == W.O.NONE or o == W.O.HERB or o == W.O.LOTUS or o == W.O.FLAMEFLOWER

## Flood fill dari spawn. Bila buntu, bobol satu tebing/pohon di batas daerah terkurung lalu lanjut,
## jadi setiap dataran tinggi mendapat jalan masuk.
func _connect() -> void:
	var start: int = W.idx(W.spawn)
	var q := PackedInt32Array([start])
	var walls := PackedInt32Array()
	reach[start] = 1
	var k := 0
	while true:
		while k < q.size():
			var i := q[k]
			k += 1
			var x := i & 255
			var y := i >> 8
			if x < 3 or y < 3 or x > N - 4 or y > N - 4: continue
			for st: int in [1, -1, N, -N]:
				var j := i + st
				if reach[j]: continue
				if _open(j):
					reach[j] = 1
					q.append(j)
				elif cliff[j] or obj[j] in W.TREES: walls.append(j)
		var opened := false
		while not walls.is_empty() and not opened:
			var p := rng.randi_range(0, walls.size() - 1)
			var i := walls[p]
			walls[p] = walls[-1]
			walls.resize(walls.size() - 1)
			var tree: bool = obj[i] in W.TREES
			if not cliff[i] and not tree: continue
			for st: int in ([1, -1, N, -N] if tree else STEP):
				var j := i + st
				if reach[j] or not _open(j): continue
				opened = true
				break
			if not opened: continue
			for st: int in ([0] if tree else [0, 1, -1, N, -N]):
				var j := i + st
				if solid[j] or ground[j] == W.G.LAVA: continue
				cliff[j] = 0
				if obj[j] in W.TREES or obj[j] == W.O.ROCK: obj[j] = W.O.NONE
			for st: int in [0, 1, -1, N, -N]:
				var j := i + st
				if reach[j]: q.append(j)   # sel lama diperiksa ulang karena tetangganya kini terbuka
		if not opened: break
	for i in NN:   # pulau batu di tengah kawah
		if not reach[i] and _open(i) and Vector2(i & 255, i >> 8).distance_to(volcano) < 12.0: ground[i] = W.G.LAVA

# ---------- bos & kristal liar ----------
func _free(i: int) -> bool:
	return reach[i] and not keep[i] and not obj[i] and water[i] <= 0.0 and _ring_open(i)

## Semua tetangga terbuka: menaruh benda padat di sini tidak pernah memutus jalan.
func _ring_open(i: int) -> bool:
	for st: int in STEP:
		if not reach[i + st]: return false
	return true

var bukan_naga := Rect2i()      # laut yang ramai orang: naga tidak bersarang di sini
func _places() -> void:
	var spawn := Vector2(CX, CY)
	var best := 1e9
	var wolf := Vector2i.ZERO
	var best_n := 1e9
	var naga := Vector2i.ZERO
	for y in range(18, N - 18, 2):
		for x in range(18, N - 18, 2):
			var i := y * N + x
			if not reach[i]: continue
			var p := Vector2(x, y)
			var d := p.distance_to(spawn)
			if ground[i] == W.G.FOREST and not keep[i] and d > 45.0 and d < 85.0:
				var sc := absf(d - 62.0) + rng.randf() * 4.0
				for a in 8:   # arena harus lega dan tetap di hutan
					for r: int in [3, 6]:
						var e := i + DX[a] * r + DY[a] * r * N
						if ground[e] != W.G.FOREST: sc += 6.0
						if cliff[e] or water[e] > 0.0: sc += 8.0
				for t in crystals:
					if Vector2(t).distance_to(p) < 14.0: sc += 30.0
				if sc < best:
					best = sc
					wolf = Vector2i(x, y)
			elif fill[i] < 0.0 and water[i] > 1.5 and x > 20 and y > 20 and x < N - 20 and y < N - 20 and not bukan_naga.has_point(Vector2i(x, y)):
				# dekat darat, ruang berenang luas, lebih suka selatan-timur yang jauh dari salju
				var near := 99
				var room := 0
				for a in 8:
					for r in range(2, 13):
						var e := i + DX[a] * r + DY[a] * r * N
						if water[e] <= 0.0:
							near = mini(near, r)
							break
						elif r <= 6 and water[e] > 0.7: room += 1
				if near > 11: continue
				var sc := (40 - room) * 1.5 + absf(near - 8) * 2.0 + absf(d - 98.0) * 0.4 - (x + y) * 0.05
				if sc < best_n:
					best_n = sc
					naga = Vector2i(x, y)
	W.boss_wolf = W.center(wolf)
	W.boss_naga = W.center(naga)
	for y in range(-5, 6):
		for x in range(-5, 6):
			var i := (wolf.y + y) * N + wolf.x + x
			if x * x + y * y > 27: continue
			if obj[i] in W.TREES or obj[i] == W.O.ROCK:
				obj[i] = W.O.NONE
				reach[i] = 1
			keep[i] = 1
	# kristal liar: satu dekat sekte untuk pemula, sisanya di tiap bioma
	var cells := _shuffled()
	for want: Array in [[W.G.GRASS, 14.0, 24.0], [W.G.FOREST, 45.0, 120.0], [W.G.SNOW, 60.0, 130.0], [W.G.BAMBOO, 60.0, 120.0], [W.G.ASH, 50.0, 130.0], [W.G.SAND, 70.0, 140.0]]:
		for i in cells:
			if ground[i] != want[0] or not _free(i): continue
			var p := Vector2(i & 255, i >> 8)
			var d := p.distance_to(spawn)
			if d < want[1] or d > want[2] or p.distance_to(Vector2(wolf)) < 12.0: continue
			var ok := true
			for t in crystals:
				if Vector2(t).distance_to(p) < 24.0: ok = false
			if ok:
				_crystal(Vector2i(p))
				reach[i] = 0
				break

func _shuffled() -> PackedInt32Array:
	var a := PackedInt32Array()
	for i in NN:
		if reach[i]: a.append(i)
	for k in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, k)
		var t := a[k]
		a[k] = a[j]
		a[j] = t
	return a

# ---------- tanaman & bijih ----------
var kuota := { W.O.HERB: 190, W.O.LOTUS: 60, W.O.FLAMEFLOWER: 60, W.O.ORE: 110 }
func _plants() -> void:
	var left := kuota
	for i in _shuffled():
		if not reach[i] or obj[i] or keep[i]: continue
		var o: int = W.O.NONE
		if water[i] > 0.0:
			if lake[i] > 0.0 and water[i] < 1.3 and not river[i]: o = W.O.LOTUS
		else:
			var g := ground[i]
			var rock := false
			for st: int in STEP: rock = rock or cliff[i + st] == 1
			if g == W.G.ASH: o = W.O.FLAMEFLOWER if not rock else W.O.ORE
			elif g == W.G.STONE or (rock and rng.randf() < 0.25): o = W.O.ORE
			elif g == W.G.GRASS or g == W.G.FOREST or g == W.G.BAMBOO: o = W.O.HERB
		if o == W.O.NONE or left[o] <= 0: continue
		if o == W.O.ORE:   # padat: jangan menyumbat celah
			var clear := true
			for st: int in STEP: clear = clear and (cliff[i + st] == 1 or reach[i + st] == 1)
			var side := cliff[i + 1] + cliff[i - 1] + cliff[i + N] + cliff[i - N]
			if not clear or side > 1 or (side == 0 and not _ring_open(i)): continue
			# tebing di satu sisi: sisi seberang dan kedua diagonalnya harus lapang
			if side == 1:
				var st := 0
				for z: int in [1, -1, N, -N]:
					if cliff[i + z]: st = z
				var lat := N if absi(st) == 1 else 1
				if not (reach[i - st] and reach[i - st + lat] and reach[i - st - lat]): continue
			reach[i] = 0
		obj[i] = o
		left[o] -= 1

func _publish() -> void:
	W.seed_value = _seed
	W.height = h
	W.base_water = water
	W.water = water.duplicate()
	W.flow_x = fx
	W.flow_y = fy
	W.ground = ground
	W.ground0 = ground.duplicate()
	W.cliff = cliff
	W.obj = obj
	W.solid = solid
