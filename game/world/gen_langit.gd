extends "res://world/world_gen.gd"
## Kota Langit Runtuh: pulau-pulau marmer di laut awan, dihubungkan jembatan lurus.
## SAND kerikil marmer, GRASS rumput pucat, FOREST taman kelopak, STONE lempeng pecah, ASH tanah koyak, BAMBOO padang perak, air = awan.
## Susunan: jalan raya lurus dari gerbang kota (selatan) lewat Alun-alun Pilar ke Heaven's Scar (utara). Lingkar timur lewat taman, balkon, dan bola langit; lingkar barat lewat pagoda ke jembatan yang putus.
const KOTA := Vector2(126, 206)
const PILAR := Vector2(126, 140)
const TAMAN := Vector2(203, 158)
const PAGODA := Vector2(46, 158)
const PATAH := Vector2(48, 70)
const LUKA := Vector2(126, 46)
const BINTANG := Vector2(210, 78)
const TEH := Vector2(196, 220)
const TANGGA := Vector2(58, 222)
const SELA := Vector2(126, 94)       # pulau kecil di antara alun-alun dan Luka
const RINDANG := Vector2(46, 114)
const BALKON := Vector2(214, 118)    # ujung timur kota, tempat benua terlihat
const POS := Vector2(171, 62)
# sudut rahasia, hanya tersambung titian selebar satu petak
const RUMAH := Vector2(88, 100)      # rumah lama Su Moli dan Mo Chen
const KEBUN := Vector2(168, 238)     # kebun liar di belakang bukit meja teh
const TILIK := Vector2(176, 28)      # batu besi langit di samping Luka
const SUNYI := Vector2(24, 206)      # makam para Void Robes
## pusat, setengah lebar, setengah tinggi
const PULAU := [[KOTA, 36.0, 24.0], [PILAR, 30.0, 23.0], [TAMAN, 29.0, 26.0], [PAGODA, 27.0, 26.0], [PATAH, 25.0, 22.0], [LUKA, 34.0, 25.0],
	[BINTANG, 23.0, 23.0], [TEH, 18.0, 13.0], [TANGGA, 19.0, 14.0], [SELA, 11.0, 9.0], [RINDANG, 11.0, 9.0], [BALKON, 12.0, 10.0], [POS, 8.0, 7.0],
	[RUMAH, 10.0, 8.5], [KEBUN, 9.0, 8.0], [TILIK, 9.0, 8.0], [SUNYI, 10.0, 9.0]]
## Jalan: dari, ke, sumbu lurus yang menyeberangi awan ("x" = tegak di x itu, "y" = mendatar di y itu), lalu setengah lebarnya
const JALAN := [[KOTA, PILAR, "x", 126, 2], [PILAR, SELA, "x", 126, 2], [SELA, LUKA, "x", 126, 2], [PILAR, PAGODA, "y", 148, 1], [PILAR, TAMAN, "y", 146, 1], [PAGODA, RINDANG, "x", 46, 1],
	[RINDANG, PATAH, "x", 48, 1], [LUKA, BINTANG, "y", 62, 1], [TAMAN, BINTANG, "x", 212, 1], [KOTA, TEH, "y", 214, 1], [KOTA, TANGGA, "y", 216, 1],
	[SELA, RUMAH, "y", 97, 0], [TEH, KEBUN, "y", 238, 0], [Vector2(146, 48), TILIK, "x", 176, 0], [Vector2(34, 172), SUNYI, "x", 24, 0]]
## Teras tinggi bertebing: pusat, setengah lebar, setengah tinggi. Tangganya di TANGGA_TERAS.
const TERAS := [[Vector2(126, 192.5), 19.0, 6.0], [Vector2(112, 128), 10.0, 6.0], [Vector2(222, 147), 8.5, 6.5], [Vector2(46, 150), 13.0, 7.0], [Vector2(37, 63), 9.0, 7.0], [Vector2(126, 31), 24.0, 6.8], [Vector2(210, 73), 12.0, 5.5], [TEH, 8.0, 5.0]]
const TANGGA_TERAS := [[Vector2(126, 36), Vector2(126, 42), 2], [Vector2(112, 132), Vector2(112, 142), 1], [Vector2(212, 147), Vector2(220, 147), 1], [Vector2(46, 156), Vector2(46, 161), 1], [Vector2(48, 64), Vector2(38, 64), 1], [Vector2(210, 76), Vector2(210, 81), 1]]
const RATA := [[KOTA, 27.0], [PILAR, 17.0], [LUKA, 19.0], [TAMAN, 9.0], [PAGODA, 13.0], [PATAH, 9.0], [BINTANG, 10.0], [TEH, 9.0], [TANGGA, 7.0], [SELA, 6.0], [RINDANG, 5.0], [BALKON, 11.0], [POS, 6.0], [RUMAH, 8.0], [KEBUN, 6.0], [TILIK, 6.0], [SUNYI, 7.0]]
const TEPI := 1.7        # lebar jalur rendah di luar tebing, supaya muka batu tidak tertutup awan
var tepi := PackedFloat32Array()     # kira-kira jarak ke bibir pulau, petak; negatif = awan
var _milik := PackedByteArray()      # nomor pulau di PULAU; di atasnya = serpihan
var _jalan := PackedInt32Array()

func _shape() -> void:
	volcano = Vector2(-99, -99)      # tidak ada gunung api di sini
	W.bos.clear(); W.tempat.clear()
	tepi.resize(NN); tepi.fill(-99.0)
	_milik.resize(NN)
	var gerigi := _noise(1, 0.05, 3)
	var ombak := _noise(2, 0.034, 2)
	var bukit := _noise(3, 0.045, 2)
	var benua := _noise(16, 0.06, 2)
	var pulau := PULAU.duplicate()
	for k in 60:      # serpihan kecil yang hanyut
		var p := Vector2(rng.randf_range(20, N - 20), rng.randf_range(20, N - 20))
		var r := rng.randf_range(3.6, 5.6)
		if pulau.size() < PULAU.size() + 10 and pulau.all(func(q: Array) -> bool: return ((p - q[0]) / Vector2(q[1] + r + 6.0, q[2] + r + 6.0)).length() > 1.0): pulau.append([p, r, r * 0.8])
	for n in pulau.size():
		var q: Array = pulau[n]
		var c: Vector2 = q[0]
		var a: float = q[1]
		var b: float = q[2]
		for y in range(maxi(8, int(c.y - b - 7)), mini(N - 8, int(c.y + b + 8))):
			for x in range(maxi(8, int(c.x - a - 7)), mini(N - 8, int(c.x + a + 8))):
				var v := Vector2((x - c.x) / a, (y - c.y) / b)
				var m := (1.0 - v.length()) * minf(a, b) + gerigi.get_noise_2d(x, y) * minf(7.0, b * 0.45)
				if m <= tepi[y * N + x]: continue
				tepi[y * N + x] = m
				_milik[y * N + x] = n
	for y in N:
		for x in N:
			var i := y * N + x
			var m := tepi[i]
			if m < 0.0:
				# gumpal: puncak membulat (dangkal, putih) dipisah lipatan tajam (dalam, lembayung)
				var riak := ombak.get_noise_2d(x, y * 1.6)
				var g := absf(riak) * 2.2 + absf(ombak.get_noise_2d(x * 2.3 + 500.0, y * 3.4)) * 0.8
				var d := clampf(2.3 - 1.5 * pow(g, 0.6), 0.75, 2.3)
				# retakan awan menjalar dari Luka ke seluruh peta: dari mana pun, garis gelapnya menunjuk ke sana
				var v := Vector2(x, y) - LUKA
				var jauh := v.length()
				if m < -3.0 and absf(fposmod(v.angle() / TAU * 9.0 + riak * 0.16, 1.0) - 0.5) * jauh * 0.7 < 1.8 - jauh * 0.005: d = 3.6
				# benua Nine Provinces: bayangan gelap di bawah awan, terlihat dari balkon begitu Storm Wall (render/badai.gd) habis
				if x > 226 and Vector2((x - 251) / 17.0, (y - 118) / 27.0).length() + benua.get_noise_2d(x, y) * 0.55 < 1.0: d = 5.0
				h[i] = -minf(d, 0.4 - m * 0.45)
				s[i] = -1.0
				fill[i] = -1.0
				water[i] = -h[i]
				continue
			var e := 0.0
			if m >= TEPI: e = 1.0 + float(m > 7.0 and bukit.get_noise_2d(x, y) > 0.26)
			s[i] = 1.5 + e      # undakan 0, 1, 2; _dry_near menuntut s >= 1
			h[i] = [0.25, 2.7, 4.8][int(e)] + (bukit.get_noise_2d(x * 2, y * 2) * 0.3 if e > 0.0 else 0.0)
	for q: Array in TERAS:
		for y in range(int(q[0].y - q[2]) - 1, int(q[0].y + q[2]) + 2):
			for x in range(int(q[0].x - q[1]) - 1, int(q[0].x + q[1]) + 2):
				var i := y * N + x
				if tepi[i] < TEPI + 1.5 or Vector2((x - q[0].x) / q[1], (y - q[0].y) / q[2]).length() + benua.get_noise_2d(x, y) * 0.15 > 1.0: continue
				s[i] = 4.2      # di atas bukit alami (3,5): tebingnya utuh tanpa celah dan tidak ikut diratakan
				h[i] = 4.8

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
			if lo < s[i] - 0.5 and (s[i] != 3.5 or celah.get_noise_2d(x, y) < 0.25): cliff[i] = 1
	_prune(5)

func _biomes() -> void:
	var warp := _noise(7, 0.05, 3)
	var petak := _noise(9, 0.06, 2)
	var pusat := PackedVector2Array(); pusat.resize(PULAU.size() + 60)      # serpihan: nol, jadi rumput
	for n in PULAU.size(): pusat[n] = PULAU[n][0]
	for y in N:
		for x in N:
			var i := y * N + x
			if water[i] > 0.0:
				ground[i] = W.G.SEABED
				continue
			var pt := petak.get_noise_2d(x, y)
			var g: int = W.G.GRASS
			var c := pusat[_milik[i]]
			if c == LUKA: g = W.G.ASH if Vector2(x, y).distance_to(LUKA + Vector2(0, -4)) < 19.0 + warp.get_noise_2d(x, y) * 12.0 else (W.G.STONE if pt > -0.12 else W.G.SAND)
			elif c == TAMAN: g = W.G.FOREST if pt > -0.22 else W.G.GRASS
			elif c == BINTANG: g = W.G.BAMBOO if pt > -0.2 else W.G.STONE
			elif c == PATAH: g = W.G.STONE if pt > -0.05 else W.G.GRASS
			elif c == PILAR: g = W.G.STONE if pt > 0.12 else W.G.GRASS
			elif c == PAGODA: g = W.G.FOREST if pt > 0.22 else (W.G.STONE if pt < -0.25 else W.G.GRASS)
			elif c == BALKON or c == TILIK or c == POS: g = W.G.STONE if pt > -0.15 else W.G.GRASS
			elif c == TEH or c == RUMAH or c == KEBUN: g = W.G.FOREST
			elif c == SUNYI: g = W.G.BAMBOO if absf(pt) > 0.1 else W.G.GRASS
			elif c == TANGGA: g = W.G.BAMBOO if pt > 0.0 else W.G.GRASS
			if tepi[i] < TEPI + 1.3 + pt: g = W.G.ASH if g == W.G.ASH else (W.G.STONE if tepi[i] >= TEPI else W.G.SAND)
			ground[i] = g

## Ratakan cakram: tanpa tebing, tinggi seragam. Teras tinggi dibiarkan.
func _rata(c: Vector2, r: float) -> void:
	for y in range(int(c.y - r), int(c.y + r) + 1):
		for x in range(int(c.x - r), int(c.x + r) + 1):
			var i := y * N + x
			if water[i] > 0.0 or tepi[i] < TEPI + 1.0 or s[i] > 4.0 or Vector2(x, y).distance_to(c) > r: continue
			cliff[i] = 0
			h[i] = 2.7

func _pelataran(c: Vector2, rx: float, ry: float) -> void:
	var kasar := _noise(10, 0.2, 1)
	for y in range(int(c.y - ry) - 1, int(c.y + ry) + 2):
		for x in range(int(c.x - rx) - 1, int(c.x + rx) + 2):
			if Vector2((x - c.x) / rx, (y - c.y) / ry).length() < 1.0 + kasar.get_noise_2d(x, y) * 0.25: _road_cell(y * N + x, _jalan)

func _sect() -> void:
	for q: Array in RATA: _rata(q[0], q[1])
	_pelataran(KOTA, 9.5, 7.0)
	_pelataran(PILAR, 9.0, 7.0)
	_pelataran(LUKA + Vector2(0, -3), 7.0, 4.0)
	_pelataran(TAMAN, 5.0, 3.6)
	_pelataran(PAGODA + Vector2(0, 2), 6.0, 3.4)
	_pelataran(PATAH, 5.0, 3.6)
	_pelataran(BINTANG + Vector2(0, 2), 5.5, 3.6)
	_pave(103, 204, 150, 205)
	_pave(98, 214, 150, 215)
	# kota
	_gerbang(126, 196)
	for q: Vector2 in [Vector2(105.5, 203), Vector2(112.5, 203), Vector2(140.5, 203), Vector2(147.5, 203), Vector2(100.5, 213), Vector2(107.5, 213), Vector2(116.5, 212), Vector2(146.5, 213)]: _building("b_house", q.x, int(q.y), 5, 3)
	_building("b_perahu", 138.0, 212, 6, 2)
	W.gerbang = W.center(Vector2i(137, 214))
	W.spawn = W.center(Vector2i(KOTA))
	for l: Vector2i in [Vector2i(119, 201), Vector2i(133, 201), Vector2i(119, 209), Vector2i(133, 209), Vector2i(123, 191), Vector2i(130, 191), Vector2i(144, 216), Vector2i(111, 216)]: _lantern(l.y * N + l.x)
	# alun-alun pilar: lingkaran pilar yang tinggal separuh, lonceng di utara
	_building("b_langit_lonceng", 112.0, 130, 4, 2)
	W.tempat["lonceng"] = W.center(Vector2i(112, 132))
	for k in 12:
		var a := k * TAU / 12.0 + 0.26
		_taruh(["b_langit_pilar", "b_langit_pilar2", "b_langit_pilar", "b_langit_pilar2"][(k * 7 + 1) % 4], PILAR + Vector2.from_angle(a) * Vector2(14.0, 10.5), 1, 1, 2)
	# Luka Langit: altar, dan arena lapang di depannya
	_building("b_langit_luka", LUKA.x + 0.5, int(LUKA.y) - 11, 9, 4)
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
	# jalan raya ke Luka: pilar berpasangan, makin ke utara makin banyak yang patah
	for y: int in [164, 156, 126, 119, 99, 90, 67, 60, 54]:
		for t: int in [-1, 1]: _taruh("b_langit_pilar" if (y > 95) != (y % 4 == 3 and t > 0) else "b_langit_pilar2", Vector2(LUKA.x + t * 5, y), 1, 1, 1)
	_balkon()
	# sudut rahasia
	_building("b_house", RUMAH.x + 0.5, int(RUMAH.y) - 3, 5, 3)
	_pelataran(RUMAH, 3.2, 2.0)
	W.tempat["rumah_lama"] = W.center(Vector2i(RUMAH))
	for y in 2: for x in 3:
		_building("b_langit_pilar2", SUNYI.x - 3.5 + x * 4, int(SUNYI.y) - 3 + y * 4, 1, 1)
		_lantern((int(SUNYI.y) - 2 + y * 4) * N + int(SUNYI.x) - 5 + x * 4)
	_taruh("b_langit_pilar3", KEBUN + Vector2(0, -4), 4, 1, 3)

## Balkon Timur: pelataran yang ujungnya runtuh ke awan. Dari bibirnya terlihat benua.
func _balkon() -> void:
	var y0 := int(BALKON.y)
	for y in range(y0 - 4, y0 + 5):
		var ujung := 228 - absi(y - y0) / 2 - (y * 7) % 3
		for x in range(int(BALKON.x) - 2, ujung + 1):
			var i := y * N + x
			if water[i] > 0.0:
				ground[i] = W.G.BRIDGE
				keep[i] = 1
			else: _road_cell(i, _jalan)
	for x: int in [217, 222]: for t: int in [-1, 1]: _taruh("b_langit_pilar" if x + t < 220 else "b_langit_pilar2", Vector2(x, y0 + t * 6), 1, 1, 2)
	W.tempat["tepi_timur"] = W.center(Vector2i(226, y0))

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
		for n in 3: _ruas(siku[n], siku[n + 1], q[4])
	for q: Array in TANGGA_TERAS: _ruas(Vector2i(q[0]), Vector2i(q[1]), q[2])
	_jembatan_patah()
	# Tangga kota yang satu anaknya longgar: deretan lempeng di ujung jalan barat daya
	for y in range(-1, 2): for x in range(-4, 5): if water[(int(TANGGA.y) + y) * N + int(TANGGA.x) + x] <= 0.0: ground[(int(TANGGA.y) + y) * N + int(TANGGA.x) + x] = W.G.BRIDGE
	for t: Vector2 in [Vector2(108, 220), PILAR + Vector2(9, -8), Vector2(222, 147), PAGODA + Vector2(-9, 8), Vector2(37, 64), BINTANG + Vector2(9, 6), LUKA + Vector2(-19, 12)]:
		var c := _dry_near(t, 2)
		if keep[c.y * N + c.x]: c = _dry_near(t + Vector2(0, 6), 2)
		_shrine(c, _jalan)
	for x: int in [-7, 7]: _crystal(Vector2i(LUKA) + Vector2i(x, -11))      # serpih Luka yang berdenyut di sisi altar
	for t: Vector2 in [RUMAH + Vector2(5, 1), KEBUN + Vector2(3, 1), TILIK + Vector2(2, -2), SUNYI + Vector2(6, 0)]: _crystal(_dry_near(t, 1))
	for n in 5:      # jalan menembus bibir pulau dengan landai
		for i in _jalan:
			if water[i] <= 0.0 and water[i - 1] + water[i + 1] + water[i - N] + water[i + N] <= 0.0: h[i] = (h[i] * 2.0 + h[i - 1] + h[i + 1] + h[i - N] + h[i + N]) / 6.0
	for i in _jalan: for st: int in [1, -1, -N, N, 2 * N]: keep[i + st] = 1

## Satu ruas lurus, l petak di kiri dan kanan garis tengahnya: jembatan di atas awan, ubin di darat.
func _ruas(a: Vector2i, b: Vector2i, l := 1) -> void:
	var arah := (b - a).sign()
	if arah == Vector2i.ZERO: return
	var sisi := Vector2i(arah.y, arah.x)
	var p := a
	var n := 0
	while p != b + arah:
		for k in range(-l, l + 1):
			var q := p + sisi * k
			var i := q.y * N + q.x
			if water[i] > 0.0 and lake[i] <= 0.0:
				ground[i] = W.G.BRIDGE
				keep[i] = 1
			elif absi(k) < maxi(l, 1) or rng.randf() < 0.86: _road_cell(i, _jalan)      # tepi ubin yang tanggal
			else:
				cliff[i] = 0
				_jalan.append(i)
		n += 1
		if n % 10 == 5:
			var q := p + sisi * (l + 1 if n % 20 == 5 else -l - 1)
			var i := q.y * N + q.x
			if tepi[i] > TEPI + 1.0 and not ground[i] in [W.G.PATH, W.G.ASH]: _lantern(i)
		p += arah

## Jembatan besar ke Luka yang putus di tengah: dua ujung bergerigi dan beberapa lempeng yang masih mengambang.
func _jembatan_patah() -> void:
	var y0 := int(PATAH.y) - 8
	var putus := 0
	for x in range(int(PATAH.x), int(LUKA.x) - 20):
		var awan := tepi[y0 * N + x] < 0.0
		if awan and putus == 0: putus = x + 10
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
	for k in 40:      # reruntuhan tersebar, sebelum pohon tumbuh
		var q: Array = PULAU[k % 9]
		_taruh(["b_langit_pilar2", "b_langit_pilar3", "b_langit_pilar"][k % 3], q[0] + Vector2.from_angle(rng.randf() * TAU) * Vector2(q[1], q[2]) * rng.randf_range(0.5, 0.8), 4 if k % 3 == 1 else 1, 1, 3)
	super()
	for y in range(4, N - 4):      # pepohonan taman putih semua; pohon gundul berbenang di dekat Luka
		for x in range(4, N - 4):
			var i := y * N + x
			if ground[i] == W.G.FOREST and obj[i] in W.TREES: obj[i] = W.O.PEACH if (x * 7 + y * 13) % 9 else W.O.OAK

func _plants() -> void:
	super()      # jatahnya untuk satu pulau penuh; kolam dan tanah koyak di sini kecil, jadi dijarangkan
	for i in NN: if obj[i] in [W.O.LOTUS, W.O.FLAMEFLOWER] and not keep[i] and rng.randf() < 0.62: obj[i] = W.O.NONE

## Isi sudut rahasia: n petak bebas terdekat di sekitar c.
func _tabur(c: Vector2, o: int, n: int) -> void:
	for r in range(1, 8):
		for y in range(-r, r + 1):
			for x in range(-r, r + 1):
				var i := (int(c.y) + y) * N + int(c.x) + x
				if maxi(absi(x), absi(y)) != r or (x + y) % 2 or n <= 0 or not _free(i): continue
				obj[i] = o
				keep[i] = 1
				if o == W.O.ORE: reach[i] = 0
				n -= 1

## Keterjangkauan jalan kaki diperiksa tests/uji_langit.gd.
func _places() -> void:
	_tabur(KEBUN, W.O.FLAMEFLOWER, 9)
	_tabur(TILIK, W.O.ORE, 9)
	_tabur(RUMAH, W.O.HERB, 8)
	_tabur(SUNYI, W.O.FLAMEFLOWER, 5)
	for want: Array in [[W.G.GRASS, 14.0, 34.0], [W.G.FOREST, 50.0, 130.0], [W.G.STONE, 50.0, 180.0], [W.G.BAMBOO, 60.0, 180.0], [W.G.ASH, 90.0, 190.0]]:
		for coba in 20000:
			var i := rng.randi_range(0, NN - 1)
			if ground[i] != want[0] or not reach[i]: continue
			var p := Vector2(i & 255, i >> 8)
			var d := p.distance_to(KOTA)
			if d < want[1] or d > want[2] or not _free(i): continue
			if crystals.any(func(t: Vector2i) -> bool: return Vector2(t).distance_to(p) < 20.0): continue
			_crystal(Vector2i(p))
			reach[i] = 0
			break
