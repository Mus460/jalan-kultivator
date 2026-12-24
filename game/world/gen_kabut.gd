extends "res://world/situs.gd"
## Lembah Kabut: lembah utara-selatan di antara dinding karst berundak, mulutnya di telaga selatan.
## Satu sumbu dari selatan ke utara: perahu, kota lereng dua undak, tangga sekte, aula di teras tertinggi, tangga belakang, Makam Pedang.
## Telaga rubah di barat, air terjun di timur laut; lima sudut rahasia di luar jalan (_rahasia).
const SEKTE := Vector2(128, 147)
const KOTA_ATAS := Vector2(128, 171)
const KOTA_BAWAH := Vector2(128, 196)
## Kota bawah, kota atas, teras aula: [pusat, setengah lebar, setengah tinggi, tinggi tanah].
const UNDAK := [[KOTA_BAWAH, 29.0, 15.0, 3.0], [KOTA_ATAS, 26.0, 10.5, 6.6], [SEKTE + Vector2(4, 0), 41.0, 14.0, 10.6]]
## Tangga belakang ke makam, tangga sekte, tangga pasar: x0, x1, y0, y1.
const TANGGA := [[127, 130, 127, 133], [126, 131, 156, 165], [126, 131, 178, 187]]
const PERMUKIMAN := Rect2(90, 130, 84, 84)      # tidak ditumbuhi karst dan rumpun liar
const MAKAM := Vector2(128, 38)
const TELAGA := Vector2(57, 112)
const PULAU := Vector2(55, 110)      # arena Nyai Ambar di tengah telaga
const PULAU_TEH := Vector2(42, 121)  # gosong kecil di barat daya telaga
const KOLAM := Vector2(200, 84)
const LATIH := Vector2(154, 147)     # pelataran duel, timur aula
## Ujung jalan (altar urat roh).
const UJUNG: Array[Vector2] = [Vector2(128, 53), Vector2(91, 111), Vector2(199, 96), Vector2(205, 158), Vector2(66, 188), Vector2(93, 74)]

## Jarak ke teras berpojok tumpul: 1 = bibirnya.
func _teras(p: Vector2, c: Vector2, hw: float, hh: float) -> float: return pow(pow(absf(p.x - c.x) / hw, 4.0) + pow(absf(p.y - c.y) / hh, 4.0), 0.25)

func _shape() -> void:
	volcano = Vector2(-99, -99)      # tidak ada gunung api di sini
	W.bos.clear(); W.tempat.clear(); W.situs.clear(); W.keramaian.clear()
	jl.resize(NN)
	var wob := _noise(1, 0.02, 3)
	var hills := _noise(2, 0.03, 3)
	var gap := _noise(4, 0.035, 1)
	var dekat := PERMUKIMAN.grow(20.0)
	for y in N:
		var axis := 128.0 + 13.0 * sin((y - 38.0) * PI / 56.0)
		var hw := 27.0 + 62.0 * smoothstep(54.0, 94.0, y) - 50.0 * smoothstep(204.0, 240.0, y)
		for x in N:
			var i := y * N + x
			var p := Vector2(x, y)
			var hl := hills.get_noise_2d(x, y)
			var luar := maxf(absf(x - axis) - hw, 24.0 - y) + wob.get_noise_2d(x, y) * 20.0
			var e := lerpf(4.1, 1.4, y / 240.0) + hl * 1.8 + maxf(0.0, hl - 0.2) * 13.0
			e = maxf(e, 0.9)
			if luar > 0.0: e += minf(luar * 0.42, 17.0)
			var q := 9.0
			if dekat.has_point(p):
				# tanah rendah melingkari kota: kedua sungai lewat di sana, bukan di tengah pasar
				e = lerpf(e, minf(e, 1.3), smoothstep(1.25, 1.0, _teras(p, Vector2(128, 190), 46.0, 34.0)))
				for u: Array in UNDAK:
					var d := _teras(p, u[0], u[1], u[2])
					q = minf(q, d)
					if d < 1.3: e = lerpf(e, u[3], smoothstep(1.14, 0.98, d + hl * 0.06))
			e = lerpf(e, 8.2, smoothstep(23.0, 17.0, p.distance_to(MAKAM) + hl * 6.0))
			e = lerpf(e, 2.1, smoothstep(40.0, 27.0, p.distance_to(TELAGA) + hl * 6.0))
			# kolam di kaki dinding: selatannya rendah, utaranya tegak
			var dk := p.distance_to(KOLAM)
			if y > 76: e = lerpf(e, 2.8, smoothstep(20.0, 12.0, dk))
			elif dk < 22.0: e = lerpf(e, maxf(e, 10.5), smoothstep(22.0, 14.0, dk))
			for u: Vector2 in UJUNG.slice(3): e = lerpf(e, 3.2, smoothstep(17.0, 10.0, p.distance_to(u) + hl * 5.0))
			e -= maxf(0.0, y - 236.0) * 0.85
			s[i] = maxf(e, -6.0)
			var t := e * 0.6
			if e >= TIER0:
				var k := floorf((e - TIER0) / TIER)
				t = TIER0 + k * TIER + (e - TIER0 - k * TIER) * 0.35
			h[i] = s[i] if e < 0.0 else lerpf(t, e * 0.9, smoothstep(0.2, 0.45, gap.get_noise_2d(x, y)) * smoothstep(1.0, 1.3, q))

func _lakes() -> void:
	var wob := _noise(5, 0.07, 2)
	for spec: Array in [[TELAGA, 23.0, 0.82], [KOLAM, 8.0, 0.75]]:
		var c: Vector2 = spec[0]
		var r: float = spec[1]
		lakes.append(Vector3(c.x, c.y, r))
		for y in range(int(c.y - r * 1.5), int(c.y + r * 1.5)):
			for x in range(int(c.x - r * 1.5), int(c.x + r * 1.5)):
				var q := Vector2((x - c.x) / r, (y - c.y) / (r * spec[2])).length() + wob.get_noise_2d(x, y) * 0.4
				if q >= 1.0: continue
				if Vector2(x, y).distance_to(PULAU) < 8.8 + wob.get_noise_2d(x * 2, y * 2) * 2.0: continue
				if Vector2(x, y).distance_to(PULAU_TEH) < 3.4: continue
				if x > PULAU.x and absf(y - PULAU.y - 1.0) < 1.6: continue      # titian batu ke pulau
				lake[y * N + x] = clampf(1.0 - q, 0.01, 1.0) * (0.75 if r > 10.0 else 1.0)
				h[y * N + x] = 0.0

## Mata air tidak boleh lahir di dekat makam: alirannya membelah ladang pedang.
func _rivers() -> void:
	var asli := s.duplicate()
	for y in range(30, 96): for x in range(84, 172): s[y * N + x] = minf(s[y * N + x], 9.9)
	super()
	s = asli
	for y in range(int(PULAU.y) - 11, int(PULAU.y) + 12):      # sungai tidak boleh membelah pulau dan titiannya
		for x in range(int(PULAU.x) - 11, int(PULAU.x) + 26):
			var i := y * N + x
			var p := Vector2(x, y)
			if (p.distance_to(PULAU) < 8.0 or x > PULAU.x and absf(y - PULAU.y - 1.0) < 1.6) and lake[i] <= 0.0:
				river[i] = 0
				water[i] = 0.0

## Bibir teras aula di atas kota atas: lereng securam ini dilewati aturan umum, padahal di sinilah tangga sekte berdiri.
func _cliffs() -> void:
	super()
	for y in range(130, 166):
		for x in range(88, 176):
			var i := y * N + x
			if water[i] > 0.0 or _tier(s[i]) != 2 or _tier(minf(minf(s[i - 1], s[i + 1]), minf(s[i - N], s[i + N]))) == 2: continue
			if minf(minf(s[i - 3], s[i + 3]), minf(s[i - 3 * N], s[i + 3 * N])) >= TIER0: cliff[i] = 1

func _biomes() -> void:
	var warp := _noise(7, 0.03, 3)
	var wood := _noise(8, 0.02, 3)
	var patch := _noise(9, 0.06, 2)
	for y in N:
		for x in N:
			var i := y * N + x
			if water[i] > 0.0:
				ground[i] = W.G.SEABED
				continue
			var p := Vector2(x, y)
			var pt := patch.get_noise_2d(x, y)
			var b := wood.get_noise_2d(x, y) + 0.12 + warp.get_noise_2d(x, y) * 0.2
			var g: int = W.G.GRASS
			if s[i] < 0.75: g = W.G.SAND
			elif s[i] > 9.0: g = W.G.STONE if pt > 0.02 else W.G.FOREST
			elif b > 0.02: g = W.G.BAMBOO
			elif b > -0.08: g = W.G.FOREST
			if p.distance_to(MAKAM) < 16.0 + pt * 5.0: g = W.G.STONE if pt > 0.18 else W.G.GRASS
			if p.distance_to(UJUNG[4]) < 24.0 + pt * 8.0: g = W.G.STONE if pt > 0.0 else W.G.GRASS
			if p.distance_to(PULAU) < 12.0: g = W.G.GRASS
			if p.distance_to(UJUNG[5]) < 22.0 + pt * 8.0: g = W.G.BAMBOO
			if s[i] > 4.6 and _teras(p, SEKTE + Vector2(4, 0), 43.0, 16.0) < 1.1: g = W.G.GRASS
			if g != W.G.STONE and x > 2 and y > 2 and x < N - 2 and y < N - 2 and pt > -0.1:
				if water[i - 1] > 0.0 or water[i + 1] > 0.0 or water[i - N] > 0.0 or water[i + N] > 0.0: g = W.G.SAND
			ground[i] = g

func _sect() -> void:
	var rough := _noise(10, 0.15, 1)
	for y in range(132, 160):
		for x in range(96, 168):
			var i := y * N + x
			if s[i] > 5.6: cliff[i] = 0
			var d := Vector2((x - LATIH.x) / 9.5, (y - LATIH.y) / 7.0).length()
			if d < 1.0 + rough.get_noise_2d(x, y) * 0.12: _pave(x, y, x, y)
	_alas(Rect2i(105, 165, 47, 13))
	_alas(Rect2i(101, 184, 55, 26))
	_pave(114, 142, 146, 148)        # halaman aula sampai pelataran latihan
	_pave(125, 149, 132, 155)
	for x: int in [120, 135]: _pave(x, 134, x + 2, 141)      # memutari aula ke tangga belakang
	_pave(120, 134, 137, 135)
	_kota_lereng()
	for a: Array in TANGGA: _tangga(a[0], a[1], a[2], a[3])
	_building("b_aula_bulan", CX, 141, 10, 4)
	for x: float in [116.0, 141.0]: _building("b_pagoda", x, 140, 4, 3)
	_building("b_rak_pedang", 146.0, 139, 2, 1)
	_building("b_rak_pedang", 160.0, 139, 2, 1)
	for q: Vector2 in [Vector2(149, 140), Vector2(153, 139), Vector2(157, 140)]: _building("b_boneka", q.x + 0.5, int(q.y), 1, 1)
	for n: Array in [["bayu", 133, 189], ["wulung", 128, 143], ["suri", 136, 171], ["qiaoqiao", 113, 189]]:
		W.warga.append({"id": n[0], "pos": W.center(Vector2i(n[1], n[2]))})
	for l: Vector2i in [Vector2i(124, 155), Vector2i(133, 155), Vector2i(124, 166), Vector2i(133, 166), Vector2i(124, 177), Vector2i(133, 177), Vector2i(124, 188), Vector2i(133, 187),
			Vector2i(119, 143), Vector2i(138, 143), Vector2i(119, 148), Vector2i(137, 148), Vector2i(145, 153), Vector2i(163, 153), Vector2i(125, 126), Vector2i(132, 126), Vector2i(121, 194), Vector2i(121, 201), Vector2i(135, 201), Vector2i(124, 208), Vector2i(133, 207)]:
		_lantern(l.y * N + l.x)
	W.spawn = W.center(Vector2i(KOTA_BAWAH))
	W.bos["bayu_duel"] = W.center(Vector2i(LATIH))
	W.bos["ambar"] = W.center(Vector2i(PULAU))
	for y in range(int(PULAU.y) - 6, int(PULAU.y) + 7): for x in range(int(PULAU.x) - 6, int(PULAU.x) + 7): keep[y * N + x] = 1      # arena lapang
	for x in range(int(PULAU.x) + 8, int(PULAU.x) + 32):      # titian batu ke pulau, tidak ditumbuhi bambu
		for y in range(int(PULAU.y), int(PULAU.y) + 3):
			var i := y * N + x
			keep[i] = 1
			if water[i] <= 0.0 and not cliff[i]: ground[i] = W.G.PATH

## Kota di dua undak lereng: di atas orang sekte berdagang, di bawah pasar, bengkel bambu, dan rumah warga.
func _kota_lereng() -> void:
	var c := Vector2i(KOTA_BAWAH)
	_jalur(105, 170, 151, 173)
	_jalur(125, 166, 132, 177)
	for b: Array in [["b_k_rumah2", 107], ["b_house", 113], ["b_house", 119], ["b_forge", 134], ["b_k_toko", 140], ["b_k_rumah2", 147]]: _pasang(b[0], b[1], 169)
	for x: int in [106, 146]: _pasang("b_k_paviliun", x, 177)      # beranda pandang di bibir undak
	_building("b_gerbang_bulan", CX, 168, 6, 1, true)

	_jalur(125, 184, 132, 211)
	_jalur(101, 189, 155, 191)
	_bundar(c, 6.8)
	_jalur(134, 185, 153, 198)
	for y: int in [187, 193, 197]: _lapak(135, 154, y)
	for b: Array in [["b_k_rumah", 102], ["b_k_gubuk", 108], ["b_k_kedai", 117]]: _pasang(b[0], b[1], 187)
	for x: int in [109, 111, 115]: _pasang("b_boneka", x, 189, true)      # dagangan Qiao Qiao dijemur di depan bengkelnya
	_jalur(103, 197, 121, 198)
	for b: Array in [["b_k_rumah2", 103], ["b_k_rumah", 108], ["b_k_rumah2", 114]]: _pasang(b[0], b[1], 196)
	_jalur(103, 205, 153, 206)
	for b: Array in [["b_k_gudang", 104], ["b_k_rumah2", 110], ["b_k_gubuk", 116], ["b_k_gudang", 137], ["b_k_rumah2", 143], ["b_k_rumah", 148]]: _pasang(b[0], b[1], 204)
	_pasang("b_k_sumur", 122, 192, true)
	_pasang("b_papan", 133, 193, true)
	_pasang("b_k_menara", 121, 209)
	_building("b_k_gerbang", CX, 207, 6, 1, true)
	_jalur(125, 208, 141, 211)
	_building("b_perahu", 138.0, 210, 6, 2)
	W.gerbang = W.center(Vector2i(133, 210))
	W.tempat["pasar"] = W.center(Vector2i(143, 190))
	W.tempat["papan"] = W.center(Vector2i(134, 194))
	_tanam(Rect2i(103, 174, 48, 4), 14, W.O.PEACH)
	_tanam(Rect2i(101, 184, 55, 26), 26, W.O.BAMBOO)
	_ramai([Vector2i(103, 190), Vector2i(128, 190), Vector2i(152, 190)], ["warga", "pedagang", "warga", "anak"], "", 0.9)
	_ramai([Vector2i(135, 190), Vector2i(135, 195), Vector2i(152, 195)], ["warga", "pedagang", "warga"], "", 1.0)
	_ramai([Vector2i(104, 198), Vector2i(120, 198)], ["warga", "anak"], "", 0.6)
	_ramai([Vector2i(104, 206), Vector2i(128, 203), Vector2i(152, 206)], ["warga", "warga", "pedagang"], "", 0.6)
	_ramai([Vector2i(107, 172), Vector2i(150, 172)], ["warga", "murid", "bangsawan"], "", 0.5)
	_ramai([Vector2i(128, 176), Vector2i(128, 190)], ["warga", "murid"], "", 1.0)
	_ramai([Vector2i(117, 146), Vector2i(140, 146)], ["murid"], "", 0.2)      # aula memang sepi, itu yang dikeluhkan Master Yun
	for q: Vector2i in [Vector2i(120, 189), Vector2i(122, 196)]: _diam(q, ["warga"], Vector2.UP)
	# satu gerbang saja: tidak ada patroli prajurit di sini
	_catat("kota", "", Rect2i(101, 164, 55, 48), c, [Vector2i(128, 209)])
	_catat("markas", "", Rect2i(92, 134, 80, 28), Vector2i(128, 146), [])

## Anak tangga batu: tanah BRIDGE digambar sebagai undakan (ground_kabut.png), tingginya turun rata.
func _tangga(x0: int, x1: int, y0: int, y1: int) -> void:
	var atas := h[(y0 - 1) * N + x0 + 2]
	var bawah := h[(y1 + 1) * N + x0 + 2]
	for y in range(y0, y1 + 1):
		for x in range(x0 - 1, x1 + 2):
			var i := y * N + x
			cliff[i] = 0
			keep[i] = 1
			if x < x0 or x > x1: continue
			obj[i] = W.O.NONE
			ground[i] = W.G.BRIDGE
			h[i] = lerpf(atas, bawah, float(y - y0) / (y1 - y0))

func _lava() -> void: pass

func _roads() -> void:
	var sites: Array[Vector2i] = []
	for q in UJUNG: sites.append(_dry_near(q, 3))
	var bibir := PackedInt32Array()      # naik dan turun undak hanya lewat tangga, bukan memotong tebingnya
	for y in range(130, 186): for x in range(86, 178): if cliff[y * N + x]: bibir.append(y * N + x)
	for a: Array in TANGGA: for y in range(a[2] - 1, a[3] + 2): bibir.append_array([y * N + a[0] - 1, y * N + a[1] + 1])
	for i in bibir: solid[i] = 1
	_buka_jalan(int(KOTA_BAWAH.y) * N + int(KOTA_BAWAH.x), sites, true)
	for i in bibir: solid[i] = 0
	for a: Array in TANGGA: _tangga(a[0], a[1], a[2], a[3])      # jalan yang lewat di atasnya menimpa undakannya

func _trees() -> void:
	super()
	_makam()
	_bangunan()
	_rahasia()

## Lima sudut di luar jalan. Masing-masing berisi sesuatu yang susah didapat di lembah ini, dan obrolan warga menyebut arahnya.
func _rahasia() -> void:
	_sudut("meja_teh", PULAU_TEH, "b_langit_teh", Vector2i(3, 1), W.O.HERB, 4, 0)      # tempat Mo Chen dan Su Moli dulu minum teh
	_sudut("kebun_bara", Vector2(168, 58), "", Vector2i.ZERO, W.O.FLAMEFLOWER, 7)
	_sudut("atas_air_terjun", KOLAM + Vector2(8, -18), "b_rak_pedang", Vector2i(2, 1), W.O.ORE, 5)
	_sudut("pondok_pertapa", Vector2(46, 208), "b_k_gubuk", Vector2i(4, 2), W.O.HERB, 7)
	_sudut("batu_pandang", Vector2(216, 124), "b_paviliun", Vector2i(4, 3), W.O.ORE, 4)

func _sudut(kunci: String, p: Vector2, art: String, ukuran: Vector2i, isi: int, n: int, r := 3) -> void:
	var t := _dry_near(p, r)
	for y in range(-5, 6):
		for x in range(-5, 6):
			var i := (t.y + y) * N + t.x + x
			if x * x + y * y > 26 or water[i] > 0.0 or solid[i] or ground[i] in [W.G.PATH, W.G.BRIDGE]: continue
			if obj[i] != W.O.CRYSTAL: obj[i] = W.O.NONE
			keep[i] = 1
			if x * x + y * y < 15: cliff[i] = 0
	if art != "": _building(art, t.x + 0.5 * (ukuran.x % 2), t.y - 1, ukuran.x, ukuran.y)
	for k in n:
		var q := t + Vector2i((Vector2.from_angle(k * TAU / n + 0.4) * (3.6 if r else 2.4)).round())
		var i := q.y * N + q.x
		if water[i] <= 0.0 and not solid[i] and not obj[i] and not cliff[i] and ground[i] != W.G.PATH: obj[i] = isi
	W.tempat[kunci] = W.center(t)

## Benda bertapak w x d di dekat t; dilewati bila tidak ada tempat kering dan datar.
func _taruh(art: String, t: Vector2, w: int, d: int, cari := 5) -> Vector2i:
	for r in range(0, cari + 1):
		for k in maxi(1, r * 6):
			var c := Vector2i((t + Vector2.from_angle(k * TAU / maxi(1, r * 6)) * r).round())
			var x0 := roundi(c.x + 0.5 * (w % 2) - w / 2.0)
			var ok := c.x > 8 and c.y > 12 and c.x < N - 9 and c.y < N - 9
			for y in range(c.y - d, c.y + 2):
				for x in range(x0 - 1, x0 + w + 1):
					var i := y * N + x
					ok = ok and water[i] <= 0.0 and not cliff[i] and not solid[i] and not ground[i] in [W.G.PATH, W.G.BRIDGE] and not obj[i] in [W.O.LANTERN, W.O.CRYSTAL]
			if not ok: continue
			for y in range(c.y - d, c.y + 2): for x in range(x0 - 1, x0 + w + 1): obj[y * N + x] = W.O.NONE
			_building(art, c.x + 0.5 * (w % 2), c.y, w, d)
			return c
	return Vector2i(t)      # tidak ada tempat: titiknya tetap sah, bangunannya saja yang absen

func _makam() -> void:
	var j := _taruh("b_jangkar", MAKAM + Vector2(0, -3), 3, 2, 9)
	W.tempat["makam_pedang"] = W.center(j + Vector2i(0, 2))
	for y in range(j.y - 13, j.y + 13):
		for x in range(j.x - 17, j.x + 18):
			var i := y * N + x
			var d := Vector2(x - j.x, (y - j.y) * 1.2).length()
			if d > 16.0 or solid[i]: continue
			if obj[i] in W.TREES and d < 14.0: obj[i] = W.O.NONE
			# baris pedang bergeser selang-seling, lorong tengah kosong
			if d < 3.6 or absi(x - j.x) < 2 or (x + y / 2) % 3 or y % 2 or rng.randf() > 0.8: continue
			if water[i] > 0.0 or cliff[i] or ground[i] in [W.G.PATH, W.G.BRIDGE] or obj[i]: continue
			keep[i] = 1
			W.buildings.append({"art": "b_pedang_" + str(rng.randi() % 4), "pos": Vector2(x * 16.0 + rng.randf_range(5, 11), y * 16.0 + rng.randf_range(9, 14))})
	_taruh("b_pedang_tara", Vector2(j + Vector2i(4, 2)), 1, 1, 9)

func _bangunan() -> void:
	# air terjun menempel di dinding utara kolam
	W.buildings.append({"art": "b_air_terjun", "pos": Vector2(KOLAM.x * 16.0 + 8.0, (KOLAM.y - 4.0) * 16.0)})
	W.tempat["telaga"] = W.center(Vector2i(PULAU + Vector2(10, 1)))
	W.tempat["paviliun"] = W.center(_taruh("b_paviliun", UJUNG[1] + Vector2(2, -7), 4, 3, 12) + Vector2i(0, 2))
	W.tempat["bengkel"] = W.center(_taruh("b_bengkel", UJUNG[3] + Vector2(1, -7), 6, 3, 12) + Vector2i(0, 2))
	for q: Vector2 in [Vector2(-7, -3), Vector2(-8, 2), Vector2(8, 0), Vector2(6, 5), Vector2(-4, 6)]: _taruh("b_boneka", UJUNG[3] + q, 1, 1, 3)
	W.tempat["pilar"] = W.center(Vector2i(UJUNG[4] + Vector2(0, 4)))
	W.tempat["rumpun"] = W.center(Vector2i(UJUNG[5] + Vector2(0, 4)))
	for k in 15:      # hutan pilar karst, memusar keluar dari altarnya
		_taruh("b_karst" if k % 3 else "b_karst_kecil", UJUNG[4] + Vector2.from_angle(k * 2.4) * (8.0 + k * 1.15), 3 if k % 3 else 2, 2, 4)
	for k in 14: _taruh("b_bambu", UJUNG[5] + Vector2.from_angle(k * 2.4) * (6.5 + k * 1.0), 2, 1, 3)
	for k in 26:      # sisanya tersebar di lembah
		var p := Vector2(rng.randf_range(34, 222), rng.randf_range(64, 226))
		if PERMUKIMAN.has_point(p) or p.distance_to(TELAGA) < 28.0: continue
		if k % 3: _taruh("b_bambu", p, 2, 1, 3)
		else: _taruh("b_karst", p, 3, 2, 3)

func _places() -> void:
	var kaki := Vector2i(KOLAM + Vector2(-1, 10))      # tepi terjangkau yang paling dekat dengan tirai airnya
	var dekat := 13.0
	for y in range(int(KOLAM.y) - 3, int(KOLAM.y) + 11):
		for x in range(int(KOLAM.x) - 14, int(KOLAM.x) + 15):
			var d := Vector2(x, y).distance_to(KOLAM + Vector2(0, -4))
			if d < dekat and reach[y * N + x] and water[y * N + x] <= 0.0 and not solid[y * N + x]:
				dekat = d
				kaki = Vector2i(x, y)
	W.tempat["air_terjun"] = W.center(kaki)
	var cells := _shuffled()
	for want: Array in [[W.G.GRASS, 14.0, 34.0], [W.G.BAMBOO, 40.0, 80.0], [W.G.BAMBOO, 60.0, 120.0], [W.G.FOREST, 45.0, 130.0], [W.G.STONE, 50.0, 140.0]]:
		for i in cells:
			if ground[i] != want[0] or not _free(i): continue
			var p := Vector2(i & 255, i >> 8)
			var d := p.distance_to(W.spawn / 16.0)
			if d < want[1] or d > want[2] or p.distance_to(PULAU) < 14.0 or p.distance_to(LATIH) < 14.0: continue
			if crystals.any(func(t: Vector2i) -> bool: return Vector2(t).distance_to(p) < 24.0): continue
			_crystal(Vector2i(p))
			reach[i] = 0
			break
