extends "res://world/gen_langit.gd"
## Heavenly Court: pelataran-pelataran putih yang lurus dan setangkup di laut awan. Semuanya dirancang untuk berdiri; tidak ada bangku, kursi, atau takhta.
## SAND lempeng tepi, GRASS padang hijau pucat, FOREST taman kelopak putih, STONE lempeng, ASH lantai bening, BAMBOO ilalang perak.
const GERBANG_ := Vector2(126, 214)
const TAMAN_PILAR := Vector2(126, 154)
const BALAI := Vector2(126, 92)
const MIMBAR := Vector2(126, 40)
const CERMIN := Vector2(46, 154)
const ARSIP := Vector2(206, 154)
const PADANG := Vector2(50, 84)
const FAJAR := Vector2(202, 84)
const DATARAN := [[GERBANG_, 34.0, 18.0], [TAMAN_PILAR, 50.0, 30.0], [BALAI, 40.0, 21.0], [MIMBAR, 44.0, 23.0], [CERMIN, 22.0, 26.0], [ARSIP, 22.0, 26.0], [PADANG, 27.0, 30.0], [FAJAR, 27.0, 30.0]]
const LORONG := [[GERBANG_, TAMAN_PILAR, "x", 126], [TAMAN_PILAR, BALAI, "x", 126], [BALAI, MIMBAR, "x", 126], [TAMAN_PILAR, CERMIN, "y", 154], [TAMAN_PILAR, ARSIP, "y", 154],
	[CERMIN, PADANG, "x", 48], [ARSIP, FAJAR, "x", 204], [PADANG, BALAI, "y", 88], [FAJAR, BALAI, "y", 88]]

func _shape() -> void:
	volcano = Vector2(-99, -99)
	W.bos.clear(); W.tempat.clear()
	tepi.resize(NN); tepi.fill(-99.0)
	var ombak := _noise(2, 0.034, 2)
	for q: Array in DATARAN:
		var c: Vector2 = q[0]
		for y in range(maxi(8, int(c.y - q[2]) - 7), mini(N - 8, int(c.y + q[2]) + 8)):
			for x in range(maxi(8, int(c.x - q[1]) - 7), mini(N - 8, int(c.x + q[1]) + 8)):
				var v := Vector2((x - c.x) / q[1], (y - c.y) / q[2])
				var m: float = (1.0 - pow(pow(absf(v.x), 5.0) + pow(absf(v.y), 5.0), 0.2)) * minf(q[1], q[2])      # persegi bersudut tumpul
				tepi[y * N + x] = maxf(tepi[y * N + x], m)
	for y in N:
		for x in N:
			var i := y * N + x
			var m := tepi[i]
			if m < 0.0:
				var g := absf(ombak.get_noise_2d(x, y * 1.6)) * 2.2
				h[i] = -minf(clampf(3.0 - 2.0 * pow(g, 0.6), 0.75, 3.0), 0.4 - m * 0.45)
				s[i] = -1.0
				fill[i] = -1.0
				water[i] = -h[i]
				continue
			var e := float(m >= TEPI)
			s[i] = 1.5 + e
			h[i] = 2.7 if e > 0.0 else 0.25

## Kolam cermin: persegi panjang, dangkal, tanpa riak.
func _lakes() -> void:
	lakes.append(Vector3(CERMIN.x - 6.0, CERMIN.y, 6.0))
	for y in range(int(CERMIN.y) - 13, int(CERMIN.y) + 14):
		for x in range(int(CERMIN.x) - 14, int(CERMIN.x) - 1):
			var i := y * N + x
			var q := maxf(absf(x - CERMIN.x + 8.0) / 5.6, absf(y - CERMIN.y) / 12.4)
			if q >= 1.0: continue
			lake[i] = clampf(1.0 - q, 0.01, 1.0)
			water[i] = 0.2 + 1.2 * lake[i]
			h[i] = 2.55 - water[i]

func _biomes() -> void:
	var petak := _noise(9, 0.05, 2)
	for y in N:
		for x in N:
			var i := y * N + x
			if water[i] > 0.0:
				ground[i] = W.G.SEABED
				continue
			var p := Vector2(x, y)
			var pt := petak.get_noise_2d(x, y)
			var g: int = W.G.STONE
			if _di(p, TAMAN_PILAR, 52, 32): g = W.G.STONE if absf(p.x - TAMAN_PILAR.x) < 32.0 else (W.G.FOREST if pt > -0.1 else W.G.GRASS)
			elif _di(p, BALAI, 42, 23): g = W.G.ASH if absf(p.x - BALAI.x) < 22.0 else W.G.STONE
			elif _di(p, MIMBAR, 46, 25): g = W.G.ASH
			elif _di(p, CERMIN, 24, 28): g = W.G.GRASS if pt > 0.0 else W.G.FOREST
			elif _di(p, ARSIP, 24, 28): g = W.G.STONE if pt > 0.0 else W.G.GRASS
			elif _di(p, PADANG, 29, 32): g = W.G.BAMBOO if pt > 0.05 else W.G.GRASS
			elif _di(p, FAJAR, 29, 32): g = W.G.FOREST if pt > -0.15 else W.G.GRASS
			if tepi[i] < TEPI + 1.6: g = W.G.STONE if tepi[i] >= TEPI else W.G.SAND
			ground[i] = g

func _di(p: Vector2, c: Vector2, a: float, b: float) -> bool: return absf(p.x - c.x) < a and absf(p.y - c.y) < b

func _sect() -> void:
	for q: Array in DATARAN: _rata(q[0], minf(q[1], q[2]) - 4.0)
	_pave(104, 206, 148, 222)
	_pave(98, 135, 154, 172)
	_pave(106, 84, 146, 102)
	_pave(104, 34, 148, 56)
	_building("b_surga_gerbang", GERBANG_.x + 0.5, 203, 11, 1)
	for x in range(121, 132): solid[203 * N + x] = int(not x in range(124, 129) and not x in [122, 130])      # hanya kaki tiangnya yang padat
	_building("b_perahu", 141.0, 218, 6, 2)
	W.gerbang = W.center(Vector2i(140, 220))
	W.spawn = W.center(Vector2i(126, 212))
	_building("b_surga_timbangan", 108.0, 211, 3, 1)
	# Taman Pilar: baris-baris rapi. Yang di pinggir pilar batu, yang di dalam orang.
	W.tempat["taman_pilar"] = W.center(Vector2i(TAMAN_PILAR))
	for by in 5:
		for bx in 9:
			var x := int(TAMAN_PILAR.x) + (bx - 4) * 6
			var y := int(TAMAN_PILAR.y) + (by - 2) * 8 - 2
			if bx == 4 or (by == 2 and absi(bx - 4) < 2) or y == 152: continue
			_building("b_surga_pilar" if bx in [0, 8] else "b_surga_orang%d" % (1 + (bx * 5 + by * 3) % 4), x + 0.5, y, 1, 1)
	# balai Ling Xiao dan mimbar Yun Cang: gedung di utara, lantai lapang di depannya
	_building("b_surga_balai", BALAI.x + 0.5, 81, 11, 4)
	W.bos["lingxiao"] = W.center(Vector2i(126, 91))
	W.tempat["balai_langit"] = W.center(Vector2i(126, 84))
	_building("b_surga_mimbar", MIMBAR.x + 0.5, 31, 11, 5)
	W.bos["yuncang"] = W.center(Vector2i(126, 41))
	W.tempat["mimbar_langit"] = W.center(Vector2i(126, 34))
	_building("b_surga_arsip", ARSIP.x + 0.5, 144, 7, 3)
	W.tempat["arsip_nama"] = W.center(Vector2i(206, 147))
	for q: Array in [[BALAI, 17, -3], [BALAI, 17, 8], [MIMBAR, 18, -4], [MIMBAR, 18, 6], [MIMBAR, 18, 14], [ARSIP, 9, 12], [PADANG, 10, 12], [FAJAR, 10, 12]]:
		for t: int in [-1, 1]: _building("b_surga_pilar", q[0].x + t * q[1] + 0.5, int(q[0].y) + q[2], 1, 1)
	_building("b_surga_timbangan", FAJAR.x + 0.5, 74, 3, 1)
	for l: Vector2i in [Vector2i(116, 206), Vector2i(136, 206), Vector2i(116, 222), Vector2i(134, 222), Vector2i(98, 134), Vector2i(154, 134), Vector2i(98, 173), Vector2i(154, 173), Vector2i(106, 103), Vector2i(146, 103), Vector2i(104, 57), Vector2i(148, 57)]: _lantern(l.y * N + l.x)
	# warga: siapa saja yang datanya menyebut peta ini
	var tempat_: Array[Vector2i] = [Vector2i(122, 158), Vector2i(130, 158), Vector2i(122, 148), Vector2i(130, 148), Vector2i(122, 214), Vector2i(130, 210), Vector2i(200, 148), Vector2i(212, 148), Vector2i(56, 150), Vector2i(56, 158)]
	var khusus := {"lingxiao": Vector2i(122, 88), "yuncang": Vector2i(122, 38)}
	var npcs: Dictionary = GS.D.NPCS
	for id: String in npcs:
		if not npcs[id].get("ada", {}).has("surga"): continue
		var c: Vector2i = khusus[id] if khusus.has(id) else tempat_.pop_front()
		W.warga.append({"id": id, "pos": W.center(c)})
		keep[c.y * N + c.x] = 1

func _roads() -> void:
	for q: Array in LORONG:
		var a := Vector2i(q[0])
		var b := Vector2i(q[1])
		var k: int = q[3]
		var siku: Array = [a, Vector2i(k, a.y), Vector2i(k, b.y), b] if q[2] == "x" else [a, Vector2i(a.x, k), Vector2i(b.x, k), b]
		for n in 3: _ruas(siku[n], siku[n + 1])
	for t: Vector2 in [GERBANG_ + Vector2(-20, -4), TAMAN_PILAR + Vector2(38, 12), CERMIN + Vector2(8, 14), ARSIP + Vector2(-10, 4), PADANG + Vector2(10, -10), FAJAR + Vector2(-10, -10), BALAI + Vector2(28, 8)]:
		_shrine(_dry_near(t, 2), _jalan)
	for n in 5:
		for i in _jalan:
			if water[i] <= 0.0 and water[i - 1] + water[i + 1] + water[i - N] + water[i + N] <= 0.0: h[i] = (h[i] * 2.0 + h[i - 1] + h[i + 1] + h[i - N] + h[i + N]) / 6.0
	for i in _jalan: for st: int in [1, -1, -N, N, 2 * N]: keep[i + st] = 1

## Pohon hanya di taman, berbaris menurut kisi; tidak ada yang tumbuh sembarangan di sini.
func _trees() -> void:
	for y in range(8, N - 8):
		for x in range(8, N - 8):
			var i := y * N + x
			if keep[i] or water[i] > 0.0 or cliff[i] or solid[i] or obj[i]: continue
			var kisi := x % 4 == 1 and y % 4 == 2
			match ground[i]:
				W.G.FOREST: if kisi: obj[i] = W.O.PEACH if (x + y) % 8 else W.O.OAK
				W.G.GRASS: if kisi and (x * 3 + y) % 16 == 1: obj[i] = W.O.PINE
				W.G.BAMBOO: if rng.randf() < 0.22: obj[i] = W.O.BAMBOO
				W.G.STONE, W.G.ASH: if rng.randf() < 0.006: obj[i] = W.O.ROCK

func _places() -> void:
	_jalan_kaki()
	var cells := _shuffled()
	for c: Vector2 in [GERBANG_, TAMAN_PILAR, CERMIN, ARSIP, PADANG, FAJAR]:
		for i in cells:
			var p := Vector2(i & 255, i >> 8)
			if p.distance_to(c) > 45.0 or not _free(i) or crystals.any(func(t: Vector2i) -> bool: return Vector2(t).distance_to(p) < 24.0): continue
			_crystal(Vector2i(p))
			reach[i] = 0
			break

func _jalan_kaki() -> void:
	var lihat := PackedByteArray(); lihat.resize(NN)
	var q := PackedInt32Array([W.idx(W.spawn)])
	lihat[q[0]] = 1
	var k := 0
	while k < q.size():
		for st: int in [1, -1, N, -N]:
			var j := q[k] + st
			if lihat[j] or not _open(j) or (water[j] > 0.1 and ground[j] != W.G.BRIDGE): continue
			lihat[j] = 1
			q.append(j)
		k += 1
	var semua := W.tempat.merged(W.bos).merged({"gerbang": W.gerbang})
	for w in W.warga: semua[w.id] = w.pos
	for id: String in semua: if not lihat[W.idx(semua[id])]: push_error("surga %d: %s tidak terjangkau jalan kaki" % [_seed, id])
