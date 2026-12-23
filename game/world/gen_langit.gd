extends "res://world/world_gen.gd"
## Kota Langit Runtuh: pulau-pulau marmer di laut awan, dihubungkan jembatan lurus.
## SAND kerikil marmer, GRASS rumput pucat, FOREST taman kelopak, STONE lempeng pecah, ASH tanah koyak, BAMBOO padang perak, air = awan.
const KOTA := Vector2(126, 206)
const PILAR := Vector2(120, 140)
const TAMAN := Vector2(206, 158)
const PAGODA := Vector2(46, 158)
const PATAH := Vector2(50, 70)
const LUKA := Vector2(136, 46)
const BINTANG := Vector2(214, 78)
const TEH := Vector2(196, 220)
const TANGGA := Vector2(58, 222)
const SELA := Vector2(131, 94)       # pulau kecil di antara alun-alun dan Luka
const RINDANG := Vector2(46, 114)
## pusat, setengah lebar, setengah tinggi
const PULAU := [[KOTA, 36.0, 24.0], [PILAR, 30.0, 23.0], [TAMAN, 31.0, 26.0], [PAGODA, 27.0, 26.0], [PATAH, 27.0, 22.0], [LUKA, 38.0, 25.0],
	[BINTANG, 25.0, 23.0], [TEH, 18.0, 13.0], [TANGGA, 19.0, 14.0], [SELA, 11.0, 9.0], [RINDANG, 11.0, 9.0]]
## Jalan: dari, ke, lalu sumbu lurus yang menyeberangi awan ("x" = tegak di x itu, "y" = mendatar di y itu)
const JALAN := [[KOTA, PILAR, "x", 126], [PILAR, SELA, "x", 126], [SELA, LUKA, "x", 136], [PILAR, PAGODA, "y", 148], [PILAR, TAMAN, "y", 146], [PAGODA, RINDANG, "x", 46],
	[RINDANG, PATAH, "x", 48], [LUKA, BINTANG, "y", 62], [TAMAN, BINTANG, "x", 212], [KOTA, TEH, "y", 214], [KOTA, TANGGA, "y", 216]]
const TEPI := 1.7        # lebar jalur rendah di luar tebing, supaya muka batu tidak tertutup awan
var tepi := PackedFloat32Array()     # kira-kira jarak ke bibir pulau, petak; negatif = awan
var _jalan := PackedInt32Array()

func _shape() -> void:
	volcano = Vector2(-99, -99)      # tidak ada gunung api di sini
	W.bos.clear(); W.tempat.clear()
	tepi.resize(NN); tepi.fill(-99.0)
	var gerigi := _noise(1, 0.05, 3)
	var ombak := _noise(2, 0.034, 2)
	var bukit := _noise(3, 0.045, 2)
	var pulau := PULAU.duplicate()
	for k in 60:      # serpihan kecil yang hanyut
		var p := Vector2(rng.randf_range(20, N - 20), rng.randf_range(20, N - 20))
		var r := rng.randf_range(3.6, 5.6)
		if pulau.size() < PULAU.size() + 12 and pulau.all(func(q: Array) -> bool: return ((p - q[0]) / Vector2(q[1] + r + 6.0, q[2] + r + 6.0)).length() > 1.0): pulau.append([p, r, r * 0.8])
	for q: Array in pulau:
		var c: Vector2 = q[0]
		var a: float = q[1]
		var b: float = q[2]
		for y in range(maxi(8, int(c.y - b - 7)), mini(N - 8, int(c.y + b + 8))):
			for x in range(maxi(8, int(c.x - a - 7)), mini(N - 8, int(c.x + a + 8))):
				var v := Vector2((x - c.x) / a, (y - c.y) / b)
				var m := (1.0 - v.length()) * minf(a, b) + gerigi.get_noise_2d(x, y) * minf(7.0, b * 0.45)
				tepi[y * N + x] = maxf(tepi[y * N + x], m)
	for y in N:
		for x in N:
			var i := y * N + x
			var m := tepi[i]
			if m < 0.0:
				# gumpal: puncak membulat (dangkal, putih) dipisah lipatan tajam (dalam, lembayung)
				var g := absf(ombak.get_noise_2d(x, y * 1.6)) * 2.2 + absf(ombak.get_noise_2d(x * 2.3 + 500.0, y * 3.4)) * 0.8
				h[i] = -minf(clampf(3.2 - 2.2 * pow(g, 0.6), 0.75, 3.2), 0.4 - m * 0.45)
				s[i] = -1.0
				fill[i] = -1.0
				water[i] = -h[i]
				continue
			var e := 0.0
			if m >= TEPI: e = 1.0 + float(m > 7.0 and bukit.get_noise_2d(x, y) > 0.3)
			s[i] = 1.5 + e      # undakan 0, 1, 2; _dry_near menuntut s >= 1
			h[i] = [0.25, 2.7, 4.8][int(e)] + (bukit.get_noise_2d(x * 2, y * 2) * 0.3 if e > 0.0 else 0.0)

## Satu kolam teratai di taman, di mangkuk datar.
func _lakes() -> void:
	var wob := _noise(5, 0.09, 2)
	var c := TAMAN + Vector2(11, 9)
	lakes.append(Vector3(c.x, c.y, 6.5))
	for y in range(int(c.y) - 10, int(c.y) + 11):
		for x in range(int(c.x) - 12, int(c.x) + 13):
			var i := y * N + x
			var q := Vector2((x - c.x) / 7.5, (y - c.y) / 5.4).length() + wob.get_noise_2d(x, y) * 0.4
			if q > 1.45: continue
			s[i] = 2.5
			h[i] = 2.7
			if q >= 1.0: continue
			lake[i] = clampf(1.0 - q, 0.01, 1.0)
			water[i] = 0.2 + 1.7 * lake[i]
			h[i] = 2.55 - water[i]

func _flood() -> void: pass
func _rivers() -> void: pass
func _lava() -> void: pass

func _cliffs() -> void:
	var celah := _noise(4, 0.07, 1)
	for y in range(3, N - 3):
		for x in range(3, N - 3):
			var i := y * N + x
			if s[i] < 2.0 or lake[i] > 0.0: continue
			var lo := minf(minf(s[i - 1], s[i + 1]), minf(s[i - N], s[i + N]))
			if lo < s[i] - 0.5 and (s[i] < 3.0 or celah.get_noise_2d(x, y) < 0.25): cliff[i] = 1
	_prune(5)

func _biomes() -> void:
	var warp := _noise(7, 0.05, 3)
	var petak := _noise(9, 0.06, 2)
	for y in N:
		for x in N:
			var i := y * N + x
			if water[i] > 0.0:
				ground[i] = W.G.SEABED
				continue
			var p := Vector2(x, y)
			var w := warp.get_noise_2d(x, y)
			var pt := petak.get_noise_2d(x, y)
			var g: int = W.G.GRASS
			if p.distance_to(LUKA) < 44.0: g = W.G.ASH if p.distance_to(LUKA + Vector2(0, -4)) < 19.0 + w * 12.0 else (W.G.STONE if pt > -0.12 else W.G.SAND)
			elif p.distance_to(TAMAN) < 40.0: g = W.G.FOREST if pt > -0.22 else W.G.GRASS
			elif p.distance_to(BINTANG) < 34.0: g = W.G.BAMBOO if pt > -0.2 else W.G.STONE
			elif p.distance_to(PATAH) < 34.0: g = W.G.STONE if pt > -0.05 else W.G.GRASS
			elif p.distance_to(PILAR) < 38.0: g = W.G.STONE if pt > 0.12 else W.G.GRASS
			elif p.distance_to(PAGODA) < 36.0: g = W.G.FOREST if pt > 0.22 else (W.G.STONE if pt < -0.25 else W.G.GRASS)
			elif p.distance_to(TEH) < 26.0: g = W.G.FOREST
			elif p.distance_to(TANGGA) < 26.0: g = W.G.BAMBOO if pt > 0.0 else W.G.GRASS
			if tepi[i] < TEPI + 1.3 + pt: g = W.G.ASH if g == W.G.ASH else (W.G.STONE if tepi[i] >= TEPI else W.G.SAND)
			ground[i] = g

## Ratakan cakram: tanpa tebing, tinggi seragam.
func _rata(c: Vector2, r: float) -> void:
	for y in range(int(c.y - r), int(c.y + r) + 1):
		for x in range(int(c.x - r), int(c.x + r) + 1):
			var i := y * N + x
			if water[i] > 0.0 or tepi[i] < TEPI + 1.0 or Vector2(x, y).distance_to(c) > r: continue
			cliff[i] = 0
			h[i] = 2.7

func _pelataran(c: Vector2, rx: float, ry: float) -> void:
	var kasar := _noise(10, 0.2, 1)
	for y in range(int(c.y - ry) - 1, int(c.y + ry) + 2):
		for x in range(int(c.x - rx) - 1, int(c.x + rx) + 2):
			if Vector2((x - c.x) / rx, (y - c.y) / ry).length() < 1.0 + kasar.get_noise_2d(x, y) * 0.25: _road_cell(y * N + x, _jalan)

func _sect() -> void:
	for q: Array in [[KOTA, 21.0], [PILAR, 15.0], [LUKA, 17.0], [TAMAN, 9.0], [PAGODA, 13.0], [PATAH, 9.0], [BINTANG, 10.0], [TEH, 7.0], [TANGGA, 7.0], [SELA, 5.0], [RINDANG, 5.0]]: _rata(q[0], q[1])
	_pelataran(KOTA, 9.5, 7.0)
	_pelataran(PILAR, 9.0, 7.0)
	_pelataran(LUKA + Vector2(0, -3), 7.0, 4.0)
	_pelataran(TAMAN, 5.0, 3.6)
	_pelataran(PAGODA + Vector2(0, 2), 6.0, 3.4)
	_pelataran(PATAH, 5.0, 3.6)
	_pelataran(BINTANG + Vector2(0, 2), 5.5, 3.6)
	_pave(114, 204, 139, 205)
	_pave(113, 214, 141, 215)
	# kota
	_gerbang(126, 196)
	_building("b_house", 112.5, 203, 5, 3)
	_building("b_house", 141.5, 203, 5, 3)
	_building("b_house", 107.5, 213, 5, 3)
	_building("b_house", 116.5, 212, 5, 3)
	_building("b_perahu", 138.0, 212, 6, 2)
	W.gerbang = W.center(Vector2i(137, 214))
	W.spawn = W.center(Vector2i(KOTA))
	for l: Vector2i in [Vector2i(119, 201), Vector2i(133, 201), Vector2i(119, 209), Vector2i(133, 209), Vector2i(123, 191), Vector2i(130, 191), Vector2i(144, 216), Vector2i(111, 216)]: _lantern(l.y * N + l.x)
	# alun-alun pilar: lingkaran pilar yang tinggal separuh, lonceng di utara
	_building("b_langit_lonceng", PILAR.x - 6.0, int(PILAR.y) - 8, 4, 2)
	W.tempat["lonceng"] = W.center(Vector2i(PILAR + Vector2(-6, -5)))
	for k in 12:
		var a := k * TAU / 12.0 + 0.26
		_taruh(["b_langit_pilar", "b_langit_pilar2", "b_langit_pilar", "b_langit_pilar2"][(k * 7 + 1) % 4], PILAR + Vector2.from_angle(a) * Vector2(14.0, 10.5), 1, 1, 2)
	# Luka Langit: altar, dan arena lapang di depannya
	_building("b_langit_luka", LUKA.x + 0.5, int(LUKA.y) - 9, 9, 4)
	W.bos["arga"] = W.center(Vector2i(LUKA + Vector2(0, 1)))
	for y in range(-7, 13): for x in range(-14, 15):
		if Vector2(x / 14.0, (y - 2) / 10.0).length() < 1.0: keep[(int(LUKA.y) + y) * N + int(LUKA.x) + x] = 1
	for k in 6: _taruh("b_langit_pilar2" if k % 2 else "b_langit_pilar", LUKA + Vector2(-16.0 if k < 3 else 16.0, -8.0 + (k % 3) * 8.0), 1, 1, 2)
	# pagoda, taman, kebun bintang, meja teh
	_building("b_langit_pagoda", PAGODA.x - 0.5, int(PAGODA.y) - 3, 5, 3)
	W.tempat["pagoda"] = W.center(Vector2i(PAGODA + Vector2(0, 1)))
	_taruh("b_langit_pilar3", PAGODA + Vector2(9, 7), 4, 1, 4)
	W.warga.append({"id": "melati", "pos": W.center(Vector2i(TAMAN + Vector2(0, -1)))})
	for k in 6: _taruh("b_langit_pilar2" if k % 3 else "b_langit_pilar", TAMAN + Vector2.from_angle(k * TAU / 6.0 + 0.5) * Vector2(8.0, 6.5), 1, 1, 2)
	_building("b_langit_bola", BINTANG.x, int(BINTANG.y) - 3, 4, 2)
	W.tempat["bola_langit"] = W.center(Vector2i(BINTANG + Vector2(0, 1)))
	_building("b_langit_teh", TEH.x + 0.5, int(TEH.y) - 1, 3, 1)
	W.tempat["meja_teh"] = W.center(Vector2i(TEH + Vector2(0, 1)))
	W.tempat["anak_tangga"] = W.center(Vector2i(TANGGA))

## Gerbang Langit 144x120: hanya kaki pilarnya yang padat.
func _gerbang(cx: int, bawah: int) -> void:
	_building("b_langit_gerbang", cx + 0.5, bawah, 9, 1)
	for x in range(cx - 4, cx + 5): solid[bawah * N + x] = int(x - cx + 4 in [1, 2, 6, 7])

func _roads() -> void:
	for q: Array in JALAN:
		var a := Vector2i(q[0])
		var b := Vector2i(q[1])
		var k: int = q[3]
		var siku: Array = [a, Vector2i(k, a.y), Vector2i(k, b.y), b] if q[2] == "x" else [a, Vector2i(a.x, k), Vector2i(b.x, k), b]
		for n in 3: _ruas(siku[n], siku[n + 1])
	_jembatan_patah()
	# Tangga kota yang satu anaknya longgar: deretan lempeng di ujung jalan barat daya
	for y in range(-1, 2): for x in range(-4, 5): if water[(int(TANGGA.y) + y) * N + int(TANGGA.x) + x] <= 0.0: ground[(int(TANGGA.y) + y) * N + int(TANGGA.x) + x] = W.G.BRIDGE
	for t: Vector2 in [KOTA + Vector2(-13, 5), PILAR + Vector2(7, -7), TAMAN + Vector2(-10, 9), PAGODA + Vector2(-9, 6), PATAH + Vector2(-9, 3), BINTANG + Vector2(9, 5), LUKA + Vector2(-17, 9)]:
		var c := _dry_near(t, 2)
		if keep[c.y * N + c.x]: c = _dry_near(t + Vector2(0, 6), 2)
		_shrine(c, _jalan)
	for x: int in [-7, 7]: _crystal(Vector2i(LUKA) + Vector2i(x, -8))      # serpih Luka yang berdenyut di kaki altar
	for n in 5:      # jalan menembus bibir pulau dengan landai
		for i in _jalan:
			if water[i] <= 0.0 and water[i - 1] + water[i + 1] + water[i - N] + water[i + N] <= 0.0: h[i] = (h[i] * 2.0 + h[i - 1] + h[i + 1] + h[i - N] + h[i + N]) / 6.0
	for i in _jalan: for st: int in [1, -1, -N, N, 2 * N]: keep[i + st] = 1

## Satu ruas lurus selebar tiga petak: jembatan di atas awan, ubin di darat.
func _ruas(a: Vector2i, b: Vector2i) -> void:
	var arah := (b - a).sign()
	if arah == Vector2i.ZERO: return
	var sisi := Vector2i(arah.y, arah.x)
	var p := a
	var n := 0
	while p != b + arah:
		for l: int in [-1, 0, 1]:
			var q := p + sisi * l
			var i := q.y * N + q.x
			if water[i] > 0.0 and lake[i] <= 0.0:
				ground[i] = W.G.BRIDGE
				keep[i] = 1
			elif l == 0 or rng.randf() < 0.86: _road_cell(i, _jalan)      # tepi ubin yang tanggal
			else:
				cliff[i] = 0
				_jalan.append(i)
		n += 1
		if n % 10 == 5:
			var q := p + sisi * (2 if n % 20 == 5 else -2)
			var i := q.y * N + q.x
			if tepi[i] > TEPI + 1.0 and not ground[i] in [W.G.PATH, W.G.ASH]: _lantern(i)
		p += arah

## Jembatan besar ke Luka yang putus di tengah: dua ujung bergerigi dan beberapa lempeng yang masih mengambang.
func _jembatan_patah() -> void:
	var y0 := int(PATAH.y) - 8
	var putus := 0
	for x in range(int(PATAH.x), int(LUKA.x) - 14):
		var awan := tepi[y0 * N + x] < 0.0
		if awan and putus == 0: putus = x + 13
		for y in range(-2, 3):
			var i := (y0 + y) * N + x
			if water[i] <= 0.0:
				if putus == 0: _road_cell(i, _jalan)
				continue
			if lake[i] > 0.0: continue
			if putus == 0 or x < putus - absi(y * 2 + 1) % 4 or (x > putus + 3 and rng.randf() < 0.10):
				ground[i] = W.G.BRIDGE
				keep[i] = 1
	for x in range(int(PATAH.x) - 1, int(PATAH.x) + 2): for y in range(y0, int(PATAH.y)): _road_cell(y * N + x, _jalan)
	W.tempat["jembatan_patah"] = W.center(Vector2i(putus - 5, y0))

## Bangunan w x d di tempat kering dan datar terdekat dari t.
func _taruh(art: String, t: Vector2, w: int, d: int, cari := 5) -> void:
	for r in cari + 1:
		for k in maxi(1, r * 6):
			var c := Vector2i((t + Vector2.from_angle(k * TAU / maxi(1, r * 6)) * r).round())
			if c.x < 12 or c.y < 14 or c.x > N - 13 or c.y > N - 13: continue
			var tengah := c.x + 0.5 * (w % 2)
			var x0 := roundi(tengah - w / 2.0)
			var ok := true
			for y in range(c.y - d, c.y + 2):
				for x in range(x0 - 1, x0 + w + 1):
					var i := y * N + x
					ok = ok and water[i] <= 0.0 and not cliff[i] and not solid[i] and not ground[i] in [W.G.PATH, W.G.BRIDGE] and not obj[i] in [W.O.LANTERN, W.O.CRYSTAL]
			if not ok: continue
			for y in range(c.y - d, c.y + 2): for x in range(x0 - 1, x0 + w + 1): obj[y * N + x] = W.O.NONE
			_building(art, tengah, c.y, w, d)
			return

func _trees() -> void:
	for k in 46:      # reruntuhan tersebar, sebelum pohon tumbuh
		var q: Array = PULAU[k % 9]
		_taruh(["b_langit_pilar2", "b_langit_pilar3", "b_langit_pilar"][k % 3], q[0] + Vector2.from_angle(rng.randf() * TAU) * Vector2(q[1], q[2]) * rng.randf_range(0.5, 0.8), 4 if k % 3 == 1 else 1, 1, 3)
	super()
	for y in range(4, N - 4):      # pepohonan taman putih semua; pohon gundul berbenang di dekat Luka
		for x in range(4, N - 4):
			var i := y * N + x
			if ground[i] == W.G.FOREST and obj[i] in W.TREES: obj[i] = W.O.PEACH if (x * 7 + y * 13) % 9 else W.O.OAK

func _plants() -> void:
	super()      # jatahnya untuk satu pulau penuh; kolam dan tanah koyak di sini kecil, jadi dijarangkan
	for i in NN: if obj[i] in [W.O.LOTUS, W.O.FLAMEFLOWER] and rng.randf() < 0.62: obj[i] = W.O.NONE

func _places() -> void:
	_jalan_kaki()
	var cells := _shuffled()
	for want: Array in [[W.G.GRASS, 14.0, 34.0], [W.G.FOREST, 50.0, 130.0], [W.G.STONE, 50.0, 180.0], [W.G.BAMBOO, 60.0, 180.0], [W.G.ASH, 90.0, 190.0]]:
		for i in cells:
			if ground[i] != want[0] or not _free(i): continue
			var p := Vector2(i & 255, i >> 8)
			var d := p.distance_to(KOTA)
			if d < want[1] or d > want[2]: continue
			if crystals.any(func(t: Vector2i) -> bool: return Vector2(t).distance_to(p) < 20.0): continue
			_crystal(Vector2i(p))
			reach[i] = 0
			break

## Periksa sendiri: semua tempat harus tercapai tanpa menginjak awan.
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
	var semua := W.tempat.merged(W.bos).merged({"gerbang": W.gerbang, "melati": W.warga[0].pos})
	for id: String in semua: if not lihat[W.idx(semua[id])]: push_error("langit %d: %s tidak terjangkau jalan kaki" % [_seed, id])
