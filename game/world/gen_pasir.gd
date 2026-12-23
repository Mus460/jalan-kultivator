extends "res://world/world_gen.gd"
## Gurun Tulang Naga: dasar laut yang kering. Koordinat ditulis dalam satu kanvas; benih ganjil mencerminkannya kiri-kanan.
## Arti tanah di sini: SAND bukit pasir, STONE dataran garam, FOREST tanah merah ngarai, ASH debu kota terkubur, GRASS oasis, PATH paving kota lama.
const KEMAH := Vector2(100, 204)
const OASIS := Vector2(114, 187)
const GARAM := Vector2(56, 120)
const KOTA := Rect2(90, 14, 78, 46)
const TENGKORAK := Vector2(128, 80)
const ARENA := Vector2(163, 189)
const KARANG := Vector2(42, 184)
## Jalan (Catmull-Rom). Yang pertama menembus rusuk naga dari ekor sampai ke tengkorak.
const JALAN := [
	[Vector2(104, 200), Vector2(116, 201), Vector2(124, 190), Vector2(124, 174), Vector2(133, 156), Vector2(134, 138), Vector2(124, 122), Vector2(119, 106), Vector2(127, 92), Vector2(128, 82)],
	[Vector2(127, 90), Vector2(114, 86), Vector2(113, 72), Vector2(127, 66), Vector2(128, 48)],
	[Vector2(124, 180), Vector2(136, 186), Vector2(147, 189)],
	[Vector2(96, 200), Vector2(82, 188), Vector2(74, 166), Vector2(66, 144), Vector2(59, 125), Vector2(74, 108), Vector2(66, 86), Vector2(50, 70), Vector2(48, 55)],
	[Vector2(48, 58), Vector2(68, 50), Vector2(88, 48), Vector2(112, 46), Vector2(128, 48), Vector2(146, 46), Vector2(174, 48), Vector2(196, 58), Vector2(208, 78), Vector2(216, 96), Vector2(210, 112), Vector2(201, 132), Vector2(202, 152), Vector2(192, 170), Vector2(180, 182)],
	[Vector2(82, 188), Vector2(66, 190), Vector2(48, 185)],
]
const ALTAR: Array[Vector2] = [Vector2(88, 194), Vector2(65, 133), Vector2(53, 62), Vector2(128, 47), Vector2(212, 108), Vector2(134, 142), Vector2(145, 189), Vector2(46, 185)]
const TULANG := ["b_rusuk3", "b_rusuk3", "b_rusuk2", "b_rusuk2", "b_rusuk1", "b_rusuk4", "b_rusuk1", "b_rusuk1", "b_rusuk2", "b_rusuk1", "b_rusuk4", "b_rusuk2", "b_rusuk3"]

var balik := false
var jalan: Array[PackedVector2Array] = []
var dj := PackedFloat32Array()      # jarak ke jalan, dibatasi 10

func _m(p: Vector2) -> Vector2:
	return Vector2(255.0 - p.x, p.y) if balik else p

func _c(x: float, y: float) -> Vector2i:
	return Vector2i(_m(Vector2(x, y)))

func _ngarai(y: float) -> float:
	return 208.0 + 9.0 * sin((y - 80.0) * 0.062)

func _siapkan_jalan() -> void:
	jalan.clear()
	dj.resize(NN); dj.fill(10.0)
	for t: Array in JALAN:
		var out := PackedVector2Array()
		for k in t.size() - 1:
			var a: Vector2 = t[maxi(k - 1, 0)]; var b: Vector2 = t[k]; var c: Vector2 = t[k + 1]; var d: Vector2 = t[mini(k + 2, t.size() - 1)]
			var n := int(b.distance_to(c))
			for z in n: out.append(_m(b.cubic_interpolate(c, a, d, float(z) / n)))
		out.append(_m(t[-1]))
		jalan.append(out)
		for p in out:
			for y in range(int(p.y) - 10, int(p.y) + 11):
				for x in range(int(p.x) - 10, int(p.x) + 11):
					var i := y * N + x
					dj[i] = minf(dj[i], Vector2(x, y).distance_to(p))

func _shape() -> void:
	balik = _seed % 2 == 1
	volcano = Vector2(-999, -999)      # tidak ada gunung api di sini
	W.bos.clear(); W.tempat.clear()
	_siapkan_jalan()
	var wob := _noise(1, 0.022, 3)
	var amp := _noise(2, 0.017, 2)
	var mesa := _noise(3, 0.026, 2)
	var gap := _noise(4, 0.035, 1)
	for y in N:
		var xc := _ngarai(y)
		for x in N:
			var i := y * N + x
			var w := wob.get_noise_2d(x, y)
			var p := _m(Vector2(x, y))
			# bukit pasir: punggung landai di sisi angin, jatuh curam di sisi lindung
			var f := fposmod((p.y + p.x * 0.42 + w * 30.0) / 21.0, 1.0)
			var e := 2.1 + 2.5 * smoothstep(-0.35, 0.4, amp.get_noise_2d(x, y)) * (smoothstep(0.0, 0.74, f) if f < 0.74 else smoothstep(1.0, 0.74, f))
			var mz := mesa.get_noise_2d(x, y)
			if mz > 0.3: e = lerpf(e, 6.2, smoothstep(0.3, 0.42, mz))      # meja batu merah yang terkikis
			e = lerpf(e, 2.1, smoothstep(1.12, 0.92, ((p - GARAM) / Vector2(40, 47)).length() + w * 0.35))
			# ngarai: dataran tinggi terbelah lorong berkelok
			var ny := smoothstep(58.0, 72.0, p.y + w * 10.0) * smoothstep(166.0, 150.0, p.y + w * 10.0)
			var dx := absf(p.x - xc) + w * 7.0
			var tinggi := 10.6 * smoothstep(33.0, 23.0, dx) * ny
			if tinggi > e: e = tinggi
			if ny > 0.0: e = lerpf(e, 2.5, smoothstep(9.0, 6.6, dx) * minf(ny * 2.0, 1.0))
			# bekas garis pantai mengurung laut mati
			var tepi := minf(minf(x, y), minf(N - 1 - x, N - 1 - y)) + w * 9.0
			e = maxf(e, 10.4 * smoothstep(13.0, 5.0, tepi))
			for q: Array in [[KEMAH, 21.0], [OASIS, 18.0], [ARENA, 21.0], [Vector2(48, 50), 11.0], [TENGKORAK, 13.0]]:
				var dq := p.distance_to(q[0]) + w * 4.0
				if dq < q[1] + 6.0: e = lerpf(e, 2.3, smoothstep(q[1] + 6.0, q[1], dq))
			if dj[i] < 9.0: e = lerpf(e, minf(e, 2.7), smoothstep(8.5, 4.0, dj[i]))
			if KOTA.grow(3.0).has_point(p): e = _blok(p, i, e, w)
			s[i] = e
			var t := e * 0.9
			if e >= TIER0:
				var k := floorf((e - TIER0) / TIER)
				t = 4.8 + k * TIER + (e - TIER0 - k * TIER) * 0.35
			h[i] = lerpf(t, e * 0.9, smoothstep(0.2, 0.45, gap.get_noise_2d(x, y)))

## Atap rumah kota yang tertimbun rata: balok 13x9 tile dipisah lorong, sebagian sudah runtuh jadi landai.
func _blok(p: Vector2, i: int, e: float, w: float) -> float:
	var inn := smoothstep(0.0, 3.0, minf(minf(p.x - KOTA.position.x, KOTA.end.x - p.x), minf(p.y - KOTA.position.y, KOTA.end.y - p.y)) + 3.0)
	e = lerpf(e, 2.3, inn)
	var g := Vector2(p.x - KOTA.position.x, p.y - KOTA.position.y)
	var c := Vector2i(int(floorf(g.x / 13.0)), int(floorf(g.y / 11.0)))
	if c.x < 0 or c.y < 0 or c.x > 5 or c.y > 3: return e
	var q := Vector2(g.x - c.x * 13.0, g.y - c.y * 11.0)
	if (c.x * 7 + c.y * 5 + _seed) % 5 == 0 or p.distance_to(Vector2(128, 46)) < 13.0 or dj[i] < 3.4: return e
	var tebal := minf(minf(q.x, 12.0 - q.x), minf(q.y, 10.0 - q.y))
	return 6.3 + w if tebal > 1.4 + maxf(0.0, w) * 2.0 else e

func _lakes() -> void:
	var wob := _noise(5, 0.08, 2)
	var c := _m(OASIS)
	lakes.append(Vector3(c.x, c.y, 9.5))
	for y in range(int(c.y) - 12, int(c.y) + 13):
		for x in range(int(c.x) - 15, int(c.x) + 16):
			var q := Vector2((x - c.x) / 9.5, (y - c.y) / 7.0).length() + wob.get_noise_2d(x, y) * 0.45
			if q < 1.0: lake[y * N + x] = clampf(1.0 - q, 0.01, 1.0)

func _flood() -> void: pass      # tidak ada laut lagi

## Hanya oasis: dasar mangkuk dan tepi landai.
func _rivers() -> void:
	var muka := 1.7
	for i in NN:
		if lake[i] > 0.0:
			water[i] = 0.2 + 1.9 * lake[i]
			h[i] = muka - water[i]
	for i in range(8 * N, NN - 8 * N):
		if lake[i] > 0.0: continue
		var d := 9.0
		if (_m(OASIS) - Vector2(i & 255, i >> 8)).length() > 18.0: continue
		for yy in range(-4, 5):
			for xx in range(-4, 5):
				if lake[i + yy * N + xx] > 0.0: d = minf(d, sqrt(xx * xx + yy * yy))
		if d < 5.0: h[i] = clampf(h[i], muka + 0.14, muka + 0.16 + d * 0.16)

func _cliffs() -> void:
	var gap := _noise(4, 0.035, 1)
	for y in range(2, N - 2):
		for x in range(2, N - 2):
			var i := y * N + x
			if water[i] > 0.0 or s[i] < TIER0: continue
			var lo := minf(minf(s[i - 1], s[i + 1]), minf(s[i - N], s[i + N]))
			var kota := KOTA.has_point(_m(Vector2(x, y)))
			if _tier(lo) < _tier(s[i]) and (kota or gap.get_noise_2d(x, y) < 0.32): cliff[i] = 1
	_prune(9)

func _biomes() -> void:
	var warp := _noise(7, 0.035, 3)
	var patch := _noise(9, 0.06, 2)
	var G := W.G
	for y in N:
		for x in N:
			var i := y * N + x
			if water[i] > 0.0:
				ground[i] = G.SEABED
				continue
			var p := _m(Vector2(x, y))
			var w := warp.get_noise_2d(x, y)
			var pt := patch.get_noise_2d(x, y)
			var g: int = G.SAND
			if ((p - GARAM) / Vector2(39, 46)).length() + w * 0.4 < 1.0: g = G.STONE
			elif pt > 0.5 and s[i] < 3.0: g = G.STONE                      # cekungan garam kecil
			if p.y > 58.0 + w * 14.0 and p.y < 168.0 + w * 14.0 and absf(p.x - _ngarai(p.y)) < 26.0 + w * 14.0 and pt < 0.3: g = G.FOREST
			if KOTA.grow(4.0 + w * 9.0).has_point(p): g = G.ASH if pt < 0.24 else G.SAND
			if p.distance_to(OASIS) + w * 10.0 < 17.5 or p.distance_to(KEMAH + Vector2(2, -2)) + w * 10.0 < 11.0: g = G.GRASS
			if p.distance_to(ARENA) < 19.0: g = G.SAND
			ground[i] = g

func _bangun(art: String, cx: float, bottom: int, w: int, d: int, gate := false) -> void:
	_building(art, 256.0 - cx if balik else cx, bottom, w, d, gate)

func _lapik(c: Vector2, r: float, tepi: FastNoiseLite) -> void:
	var m := _m(c)
	for y in range(int(m.y - r) - 2, int(m.y + r) + 3):
		for x in range(int(m.x - r) - 2, int(m.x + r) + 3):
			if Vector2(x, y).distance_to(m) < r + tepi.get_noise_2d(x * 3, y * 3) * 1.6 and water[y * N + x] <= 0.0:
				_pave(x, y, x, y)
				cliff[y * N + x] = 0

func _sect() -> void:
	var tepi := _noise(10, 0.12, 1)
	# perkemahan kafilah
	_lapik(KEMAH, 6.5, tepi); _lapik(Vector2(117, 208), 3.4, tepi)
	_bangun("b_tenda", 91.5, 199, 6, 3)
	_bangun("b_tenda2", 105.5, 197, 5, 2)
	_bangun("b_tenda2", 86.5, 207, 5, 2)
	_bangun("b_tenda", 101.0, 215, 6, 3)
	_bangun("b_unta", 109.0, 206, 3, 1)
	_bangun("b_unta", 92.5, 212, 3, 1)
	_bangun("b_perahu", 119.0, 206, 6, 2)
	W.spawn = W.center(_c(100, 204))
	W.gerbang = W.center(_c(117, 209))
	for n: Array in [["nadira", 96, 201], ["genta", 107, 200], ["laras", 104, 205], ["bayu", 96, 207], ["kirana", 101, 209]]:
		var c := _c(n[1], n[2])
		W.warga.append({"id": n[0], "pos": W.center(c)})
		keep[c.y * N + c.x] = 1
	for q: Vector2 in [Vector2(95, 204), Vector2(105, 203), Vector2(99, 199), Vector2(114, 210), Vector2(120, 210)]: _lentera(q)
	# rangka naga: rusuk kecil di ekor, membesar di dada, mengecil lagi di leher
	var t := jalan[0]
	var ekor := 0
	var a := 34
	for k in 3:
		var v := t[a - 12 + k * 3]
		_building("b_ruas", v.x + (3.5 if k % 2 else -2.5), int(v.y), 2, 1)
	for art: String in TULANG:
		if a >= t.size() - 6: break
		var v := t[a]
		_rusuk(art, roundf(v.x) + 0.5, int(v.y))
		a += {"b_rusuk3": 5, "b_rusuk2": 6}.get(art, 7)
		ekor += 1
	_lapik(TENGKORAK + Vector2(0, 4), 5.0, tepi)
	_bangun("b_tengkorak", TENGKORAK.x + 0.5, int(TENGKORAK.y), 9, 3)
	W.tempat["gerbang_kubur"] = W.center(_c(TENGKORAK.x, TENGKORAK.y + 2))
	# kota terkubur
	_lapik(Vector2(128, 48), 9.0, tepi)
	_bangun("b_gapura", 128.0, 61, 8, 1, true)
	for q: Array in [["b_puing", 111.0, 40], ["b_puing", 148.5, 41], ["b_puing", 101.0, 56], ["b_pilar", 119.5, 42], ["b_pilar", 137.5, 42], ["b_gapura", 162.0, 51], ["b_puing", 158.0, 30], ["b_pilar", 104.0, 27]]:
		_bangun(q[0], q[1], q[2], {"b_puing": 6, "b_pilar": 4}.get(q[0], 8), {"b_puing": 2}.get(q[0], 1), q[0] == "b_gapura")
	for q: Vector2 in [Vector2(122, 52), Vector2(134, 52), Vector2(122, 44), Vector2(134, 44), Vector2(124, 63), Vector2(132, 63), Vector2(122, 83), Vector2(134, 83)]: _lentera(q)
	# bangkai kapal di dataran garam, mercusuar tanpa laut
	_bangun("b_kapal", 55.0, 117, 9, 3)
	W.tempat["kapal"] = W.center(_c(56, 120))
	_bangun("b_suar", 43.5, 50, 4, 2)
	W.tempat["suar"] = W.center(_c(44, 52))
	_lapik(Vector2(45, 53), 2.6, tepi)
	# ladang cacing: lempeng batu keras tempat berpijak, tiang patah di tepinya
	for k in 6:
		var v := Vector2.from_angle(k * TAU / 6.0 + 0.4) * (10.5 if k % 2 else 12.5)
		_lapik(ARENA + v, 2.3, tepi)
	_bangun("b_pilar", ARENA.x + 1.0, int(ARENA.y) - 16, 4, 1)
	_bangun("b_rusuk3", ARENA.x + 15.5, int(ARENA.y) + 3, 5, 1, true)
	W.bos["cacing"] = W.center(_c(ARENA.x, ARENA.y))
	for y in range(-14, 15):
		for x in range(-14, 15):
			if x * x + y * y < 196: keep[W.idx(W.bos["cacing"]) + y * N + x] = 1

func _lentera(p: Vector2) -> void:
	var c := _c(p.x, p.y)
	_lantern(c.y * N + c.x)

## Sepasang rusuk: hanya kakinya yang padat, jalan tetap lewat di tengah.
func _rusuk(art: String, cx: float, bottom: int) -> void:
	var lebar: float = {"b_rusuk1": 168.0, "b_rusuk4": 168.0, "b_rusuk2": 128.0}.get(art, 88.0)
	W.buildings.append({"art": art, "pos": Vector2(cx * 16.0, (bottom + 1) * 16.0)})
	for sisi: float in [-1.0, 1.0]:
		var kaki := cx + sisi * lebar * 0.385 / 16.0
		for x in range(int(floorf(kaki - 0.55)), int(floorf(kaki + 0.55)) + 1):
			solid[bottom * N + x] = 1
			for z: int in [-1, 0, 1]: cliff[(bottom + z) * N + x] = 0; keep[(bottom + z) * N + x] = 1

func _lava() -> void: pass

func _roads() -> void:
	var aus := _noise(12, 0.11, 2)
	var road := PackedInt32Array()
	for t in jalan:
		var n := 0
		for p in t:
			n += 1
			for y in range(int(p.y) - 2, int(p.y) + 3):
				for x in range(int(p.x) - 2, int(p.x) + 3):
					var i := y * N + x
					var d := Vector2(x, y).distance_to(p)
					if d > 2.3 or water[i] > 0.0: continue
					var tanah := ground[i]
					_road_cell(i, road)
					# paving tua: pinggirnya rontok dan di beberapa tempat tertelan pasir
					if d > 1.5 or aus.get_noise_2d(x, y) > 0.14 + (0.3 if tanah == W.G.ASH else 0.0): if not solid[i]: ground[i] = tanah
			if n % 17 == 9 and n < t.size() - 4:
				var arah := (t[n + 2] - p).normalized().orthogonal() * (3.2 if n % 2 else -3.2)
				var l := Vector2i(p + arah)
				if dj[l.y * N + l.x] > 2.4: _lantern(l.y * N + l.x)
	for a in ALTAR: _shrine(_c(a.x, a.y), road)
	for pass_n in 4:
		for i in road:
			if water[i] <= 0.0 and water[i - 1] + water[i + 1] + water[i - N] + water[i + N] <= 0.0: h[i] = (h[i] * 2.0 + h[i - 1] + h[i + 1] + h[i - N] + h[i + N]) / 6.0
	for i in road:
		for st: int in [1, -1, -N, N, 2 * N]: keep[i + st] = 1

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
			var p := _m(Vector2(x, y))
			var o: int = O.NONE
			var karang := p.distance_to(KARANG) + c * 14.0 < 27.0
			match ground[i]:
				G.GRASS:
					if r < 0.13 + maxf(0.0, c) * 0.4: o = O.OAK if roll < 0.62 else (O.PEACH if roll < 0.78 else O.BAMBOO)
				G.SAND:
					if karang: o = O.SNOWPINE if r < 0.10 + maxf(0.0, c) * 0.25 else O.NONE
					elif r < 0.006 + maxf(0.0, c - 0.12) * 0.16: o = O.PINE if roll < 0.62 else (O.DEADTREE if roll < 0.74 else O.BAMBOO)
					elif r > 0.994: o = O.ROCK
				G.STONE:
					if karang: o = O.SNOWPINE if r < 0.09 else O.NONE
					elif r < 0.008: o = O.ROCK
				G.FOREST:
					if r < 0.02 + maxf(0.0, c) * 0.12: o = O.PINE if roll < 0.4 else O.DEADTREE
					elif r > 0.975: o = O.ROCK
				G.ASH:
					if r < 0.012: o = O.DEADTREE
					elif r > 0.972: o = O.ROCK
			if o != O.NONE and o != O.ROCK and (obj[i - 1] or obj[i - N] or obj[i - N - 1] or obj[i - N + 1]) and roll > 0.12: continue
			obj[i] = o

func _places() -> void:
	# kristal liar: satu dekat perkemahan untuk pemula, sisanya menghargai yang keluar dari jalan
	var awal := Vector2(int(W.spawn.x / 16.0), int(W.spawn.y / 16.0))
	var sel := _shuffled()
	for want: Array in [[W.G.SAND, 18.0, 30.0], [W.G.SAND, 60.0, 150.0], [W.G.FOREST, 60.0, 190.0], [W.G.ASH, 100.0, 200.0], [W.G.STONE, 50.0, 150.0], [W.G.SAND, 90.0, 200.0]]:
		for i in sel:
			if ground[i] != want[0] or not _free(i): continue
			var p := Vector2(i & 255, i >> 8)
			var d := p.distance_to(awal)
			if d < want[1] or d > want[2]: continue
			if crystals.any(func(t: Vector2i) -> bool: return Vector2(t).distance_to(p) < 22.0): continue
			_crystal(Vector2i(p))
			reach[i] = 0
			break
