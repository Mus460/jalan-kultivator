extends "res://world/world_gen.gd"
## Lembah Kabut: lembah utara-selatan di antara dinding karst berundak, mulutnya di telaga selatan.
## Sekte berdiri di meja batu tengah, Makam Pedang di ujung utara, telaga rubah di barat, air terjun di timur laut.
const SEKTE := Vector2(128, 147)
const MAKAM := Vector2(128, 38)
const TELAGA := Vector2(57, 112)
const PULAU := Vector2(55, 110)      # arena Nyai Ambar di tengah telaga
const KOLAM := Vector2(200, 84)
const LATIH := Vector2(154, 147)     # pelataran duel, timur aula
## Ujung jalan (altar urat roh), dipakai _dry_near() berurutan menggantikan tujuan milik Pulau Embun.
const UJUNG: Array[Vector2] = [Vector2(128, 53), Vector2(91, 111), Vector2(199, 96), Vector2(205, 158), Vector2(66, 188), Vector2(93, 74)]
var _ke := 0

func _shape() -> void:
	volcano = Vector2(-99, -99)      # tidak ada gunung api di sini
	W.bos.clear(); W.tempat.clear()
	var wob := _noise(1, 0.02, 3)
	var hills := _noise(2, 0.03, 3)
	var gap := _noise(4, 0.035, 1)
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
			# meja batu sekte, pelataran bawah, meja makam
			var q := pow(pow(absf(x - SEKTE.x - 4.0) / 41.0, 4.0) + pow(absf(y - SEKTE.y) / 14.0, 4.0), 0.25)
			e = lerpf(e, 6.6, smoothstep(1.14, 0.98, q + hl * 0.06))
			if q > 1.0: e = lerpf(e, 2.7, smoothstep(24.0, 15.0, p.distance_to(Vector2(128, 173)) + hl * 5.0))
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
			if s[i] > 4.6 and Vector2((x - SEKTE.x - 4.0) / 43.0, (y - SEKTE.y) / 16.0).length() < 1.1: g = W.G.GRASS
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
	for y in range(161, 184):
		for x in range(118, 140):
			if Vector2(x - 128, (y - 170) * 1.15).length() < 8.6 + rough.get_noise_2d(x, y): _pave(x, y, x, y)
	_pave(114, 142, 146, 148)        # halaman aula sampai pelataran latihan
	_pave(125, 149, 132, 154)
	_pave(114, 168, 142, 170)        # pelataran bawah: rumah murid, bengkel Suri
	_pave(130, 175, 144, 177)        # tambatan perahu
	_tangga(126, 131, 155, 162)
	_building("b_aula_bulan", CX, 141, 10, 4)
	_building("b_pagoda", 109.0, 145, 4, 3)
	_building("b_gerbang_bulan", CX, 164, 6, 1, true)
	_building("b_house", 113.5, 167, 5, 3)
	_building("b_house", 117.5, 177, 5, 3)
	_building("b_forge", 143.0, 167, 4, 3)
	_building("b_perahu", 142.0, 174, 6, 2)
	_building("b_rak_pedang", 146.0, 139, 2, 1)
	_building("b_rak_pedang", 160.0, 139, 2, 1)
	for q: Vector2 in [Vector2(149, 140), Vector2(153, 139), Vector2(157, 140)]: _building("b_boneka", q.x + 0.5, int(q.y), 1, 1)
	W.gerbang = W.center(Vector2i(140, 176))
	for n: Array in [["bayu", 133, 166], ["wulung", 128, 143], ["suri", 140, 169]]:
		W.warga.append({"id": n[0], "pos": W.center(Vector2i(n[1], n[2]))})
	for l: Vector2i in [Vector2i(124, 154), Vector2i(133, 154), Vector2i(124, 163), Vector2i(133, 163), Vector2i(120, 143), Vector2i(137, 143),
			Vector2i(120, 148), Vector2i(137, 148), Vector2i(145, 153), Vector2i(163, 153), Vector2i(121, 171), Vector2i(135, 172), Vector2i(139, 178)]:
		_lantern(l.y * N + l.x)
	W.spawn = W.center(Vector2i(128, 170))
	W.bos["bayu_duel"] = W.center(Vector2i(LATIH))
	W.bos["ambar"] = W.center(Vector2i(PULAU))
	for y in range(int(PULAU.y) - 6, int(PULAU.y) + 7): for x in range(int(PULAU.x) - 6, int(PULAU.x) + 7): keep[y * N + x] = 1      # arena lapang
	for x in range(int(PULAU.x) + 8, int(PULAU.x) + 32):      # titian batu ke pulau, tidak ditumbuhi bambu
		for y in range(int(PULAU.y), int(PULAU.y) + 3):
			var i := y * N + x
			keep[i] = 1
			if water[i] <= 0.0 and not cliff[i]: ground[i] = W.G.PATH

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
			ground[i] = W.G.BRIDGE
			h[i] = lerpf(atas, bawah, float(y - y0) / (y1 - y0))

func _lava() -> void: pass

func _dry_near(p: Vector2, r: int) -> Vector2i:
	if _ke < UJUNG.size():
		p = UJUNG[_ke]
		_ke += 1
	return super(p, r)

func _trees() -> void:
	super()
	_makam()
	_bangunan()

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
		if p.distance_to(SEKTE) < 30.0 or p.distance_to(Vector2(128, 173)) < 20.0 or p.distance_to(TELAGA) < 28.0: continue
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
