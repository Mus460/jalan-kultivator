extends "res://world/situs.gd"
## Bandar Seribu Lentera: kota pelabuhan di muara, dibelah kanal yang berkelok. Sumbu utamanya dermaga, jembatan besar, pasar malam di kaki Menara Lentera, lalu panggung di laguna.
## Titian kayu berlentera menjalar ke pulau-pulau: makam pelaut, kampung apung, teratai, suar, rawa bambu air, kuburan kapal. Sudut rahasia tidak diberi lentera.
const BANDAR := Rect2i(76, 87, 105, 71)
const SPAWN := Vector2i(128, 146)
const PANGGUNG := Vector2i(128, 111)
const MENARA := Vector2i(128, 120)
const LAGUNA := Vector2(128, 104)
const KAPAL := Vector2i(130, 204)     # tengah dan baris tapak terbawah bangkai
## x, y, jari-jari x, jari-jari y, tinggi puncak
const PULAU := {
	"makam": [60, 50, 27, 21, 6.4], "kampung": [201, 55, 27, 18, 0.9], "teratai": [214, 111, 26, 24, 1.3], "suar": [209, 172, 21, 17, 7.4],
	"rawa": [45, 129, 31, 36, 0.7], "kapal": [126, 212, 38, 19, 0.8], "hulu_b": [103, 29, 25, 21, 6.6], "hulu_t": [153, 27, 25, 19, 6.2],
	"a": [89, 181, 10, 7, 0.9], "b": [170, 194, 10, 8, 1.0], "c": [45, 190, 13, 10, 1.6], "d": [26, 80, 9, 8, 1.0], "e": [234, 218, 11, 9, 1.2], "f": [236, 80, 9, 9, 2.4],
}
## Titian: titik belok siku-siku; di darat jadi jalan papan, di air jadi jembatan
const TITIAN: Array[Array] = [
	[91, 94, 91, 52, 63, 52], [165, 94, 165, 57, 198, 57], [176, 112, 203, 112], [174, 145, 206, 145, 206, 171],
	[82, 112, 52, 112, 52, 128], [128, 158, 128, 182, 106, 182, 106, 209, 126, 209], [114, 95, 114, 34], [142, 95, 142, 34],
]
## Jalan kota: lebar, keramaian, lalu titik-titiknya. Melengkung mengikuti kanal, bertemu di pasar.
const JALAN := [
	[3.6, 1.0, [Vector2i(106, 104), Vector2i(98, 105), Vector2i(90, 110), Vector2i(80, 112)]], [3.6, 1.0, [Vector2i(150, 104), Vector2i(158, 105), Vector2i(167, 110), Vector2i(178, 112)]],
	[3.0, 0.7, [Vector2i(110, 97), Vector2i(99, 96), Vector2i(91, 94)]], [3.0, 0.7, [Vector2i(146, 97), Vector2i(157, 96), Vector2i(165, 94)]],
	[3.6, 0.9, [Vector2i(120, 146), Vector2i(108, 142), Vector2i(98, 142), Vector2i(88, 146)]], [3.6, 0.9, [Vector2i(136, 146), Vector2i(148, 143), Vector2i(159, 143), Vector2i(168, 145), Vector2i(176, 145)]],
	[2.4, 0.6, [Vector2i(91, 94), Vector2i(86, 104), Vector2i(88, 120), Vector2i(85, 133), Vector2i(88, 146)]], [2.4, 0.6, [Vector2i(165, 94), Vector2i(170, 106), Vector2i(167, 120), Vector2i(171, 134), Vector2i(168, 145)]],
	[3.6, 1.0, [Vector2i(103, 122), Vector2i(96, 122), Vector2i(88, 120)]], [3.6, 1.0, [Vector2i(152, 122), Vector2i(160, 122), Vector2i(167, 120)]],
]
const TATA_BANDAR := {"depan": ["b_lentera_toko", "b_lentera_rumah", "b_lentera_toko", "b_k_kedai"], "timur": ["b_k_rumah2_y", "b_k_toko_y"], "rumah": ["b_lentera_rumah", "b_lentera_toko", "b_lentera_rumah", "b_k_rumah2"], "longgar": 0.08}
const ALTAR := {"makam": Vector2i(60, 52), "kampung": Vector2i(201, 58), "teratai": Vector2i(203, 113), "suar": Vector2i(206, 175), "rawa": Vector2i(52, 131), "hulu": Vector2i(114, 32), "pandang": Vector2i(238, 78)}
const TELAGA := Vector3(217, 110, 11)
var jenis := PackedByteArray()     # pulau yang menguasai petak: 0 laut, 1 kota, 2.. urutan PULAU
var jalan := PackedInt32Array()

func generate(seed_value: int) -> void:
	jl.resize(NN)
	halaman = W.G.GRASS
	W.situs.clear(); W.keramaian.clear()
	super(seed_value)

func _shape() -> void:
	volcano = Vector2(-99, -99)
	jenis.resize(NN)
	var tepi := _noise(1, 0.045, 3)
	var bukit := _noise(2, 0.05, 2)
	var rawa := _noise(3, 0.09, 2)
	for i in NN: s[i] = -99.0
	var ke := 2
	for id: String in PULAU:
		var p: Array = PULAU[id]
		var rx: float = p[2]
		var ry: float = p[3]
		for y in range(maxi(6, int(p[1] - ry - 17.0)), mini(N - 6, int(p[1] + ry + 17.0))):
			for x in range(maxi(6, int(p[0] - rx - 17.0)), mini(N - 6, int(p[0] + rx + 17.0))):
				var i := y * N + x
				var d := Vector2((x - p[0]) / rx, (y - p[1]) / ry).length()
				var m := (1.0 - d) * minf(rx, ry) + tepi.get_noise_2d(x, y) * 9.0      # kira-kira petak dari pantai
				m = minf(m, minf(minf(x, y), minf(N - 1 - x, N - 1 - y)) - 9.0)
				if m <= s[i]: continue
				s[i] = m
				jenis[i] = ke if m > 0.0 else 0
				if m > 0.0:
					var t: float = p[4]
					var e := 0.16 + 0.1 * minf(m, 6.0)
					e = maxf(e, t * smoothstep(2.0, 11.0, m) + bukit.get_noise_2d(x, y) * t * 0.35)
					if id == "rawa" and rawa.get_noise_2d(x, y) > -0.06: e = -0.22 - maxf(0.0, rawa.get_noise_2d(x, y)) * 0.7
					h[i] = maxf(e, 0.12) if e > 0.0 else e
		ke += 1
	for y in N:
		for x in N:
			var i := y * N + x
			var m := s[i]
			# kota: kotak papan bertepi agak bergerigi, sudutnya terpotong
			var q := maxf(absf(x - 128.0) - 52.0, absf(y - 122.0) - 35.0)
			if q < 24.0: q = maxf(q, (absf(x - 128.0) - 52.0 + absf(y - 122.0) - 35.0 + 13.0) * 0.7) + roundf(tepi.get_noise_2d(x / 7 * 7, y / 5 * 5) * 5.0)
			if -q > m: m = -q
			if q < 0.0:
				jenis[i] = 1
				h[i] = 0.55
			var laut := m <= 0.0
			if q < 0.0:      # kanal berkelok: dua membujur, satu melintang, dan laguna panggung
				laut = laut or absf(x - 98.0 - 2.5 * sin(y * 0.11)) < 2.3 or absf(x - 158.0 + 2.5 * sin(y * 0.1 + 1.0)) < 2.3 or absf(y - 130.5 - 1.2 * sin(x * 0.08)) < 2.2
				laut = laut or Vector2((x - LAGUNA.x) / 19.0, (y - LAGUNA.y) / 9.0).length() < 1.0
			# sungai besar dari utara, melebar ke kota
			if y < 97 and absf(x - 128.0 - 5.0 * sin(y * 0.09) * smoothstep(78.0, 50.0, y)) < 5.0 + tepi.get_noise_2d(x, y) * 3.0:
				laut = true
				fy[i] = 13.0
			if laut:
				jenis[i] = 0
				h[i] = -clampf(0.45 - m * 0.3, 0.45, 5.0) if m <= 0.0 else -1.05
			s[i] = h[i]

func _lakes() -> void:
	var wob := _noise(5, 0.08, 2)
	lakes.append(TELAGA)
	for y in range(94, 127):
		for x in range(200, 236):
			var q := Vector2((x - TELAGA.x) / TELAGA.z, (y - TELAGA.y) / (TELAGA.z * 0.8)).length() + wob.get_noise_2d(x, y) * 0.5
			var i := y * N + x
			if q >= 1.0 or h[i] < 0.0: continue
			lake[i] = clampf(1.0 - q, 0.01, 1.0)
			h[i] = -0.25 - 1.1 * lake[i]

## Semua air setinggi laut: tidak perlu mencari aliran.
func _flood() -> void:
	fill = h.duplicate()
	parent.fill(-1)

func _rivers() -> void:
	for i in NN: water[i] = maxf(0.0, -h[i])

func _biomes() -> void:
	var patch := _noise(9, 0.07, 2)
	var nama := PULAU.keys()
	for y in N:
		for x in N:
			var i := y * N + x
			if water[i] > 0.0:
				ground[i] = W.G.SEABED
				continue
			var pt := patch.get_noise_2d(x, y)
			var g: int = W.G.SAND
			match nama[jenis[i] - 2] if jenis[i] > 1 else "kota":
				"kota": g = halaman
				"makam": g = (W.G.STONE if pt > 0.22 else W.G.GRASS) if h[i] > 0.7 else W.G.SAND
				"suar": g = (W.G.STONE if pt > 0.0 else W.G.GRASS) if h[i] > 1.0 else W.G.SAND
				"rawa": g = W.G.BAMBOO if pt > -0.3 else W.G.GRASS
				"teratai": g = W.G.GRASS if h[i] > 0.6 or lake[i] > 0.0 else W.G.SAND
				"kapal": g = W.G.ASH if pt > -0.32 else W.G.SAND
				"hulu_b", "hulu_t": g = W.G.FOREST if h[i] > 0.45 else W.G.SAND
				"kampung": g = W.G.GRASS if pt > 0.25 and h[i] > 0.6 else W.G.SAND
			ground[i] = g

func _sect() -> void:
	_alas(BANDAR)
	_bandar()
	for t in TITIAN:
		for k in range(0, t.size() - 2, 2): _titian(Vector2i(t[k], t[k + 1]), Vector2i(t[k + 2], t[k + 3]))
	_dek(121, 109, 135, 114)                 # geladak penonton
	_building("b_lentera_suar", 210.5, 168, 3, 2)
	_building("b_lentera_karam", KAPAL.x + 0.5, KAPAL.y, 11, 3)
	_kampung()
	_rahasia()
	for n: Array in [["sumi", 136, 147], ["lodra", 119, 143], ["laras", 124, 112], ["bayu", 133, 142], ["kirana", 121, 149], ["baoshan", 117, 123], ["fangyu", 121, 156]]:
		W.warga.append({"id": n[0], "pos": W.center(Vector2i(n[1], n[2]))})
		keep[n[2] * N + n[1]] = 1
	for l: Vector2i in [Vector2i(121, 139), Vector2i(135, 139), Vector2i(120, 153), Vector2i(136, 154), Vector2i(125, 157), Vector2i(131, 157), Vector2i(125, 128), Vector2i(131, 128), Vector2i(124, 135), Vector2i(131, 135), Vector2i(106, 118), Vector2i(111, 118), Vector2i(142, 118), Vector2i(147, 118), Vector2i(106, 125), Vector2i(111, 125), Vector2i(116, 126), Vector2i(142, 125), Vector2i(147, 125), Vector2i(138, 126), Vector2i(119, 116), Vector2i(137, 116),
			Vector2i(121, 114), Vector2i(135, 114), Vector2i(121, 109), Vector2i(135, 109), Vector2i(125, 109), Vector2i(131, 109), Vector2i(146, 152), Vector2i(208, 170), Vector2i(213, 170), Vector2i(120, 206), Vector2i(140, 206)]:
		_lampu(l)
	W.spawn = W.center(SPAWN)

func _bandar() -> void:
	for y in range(BANDAR.position.y - 2, BANDAR.end.y + 2):      # tepi air berpapan: orang bisa menyusuri semua kanal
		for x in range(BANDAR.position.x - 2, BANDAR.end.x + 2):
			var i := y * N + x
			if jenis[i] == 1 and (water[i - 1] > 0.0 or water[i + 1] > 0.0 or water[i - N] > 0.0 or water[i + N] > 0.0 or water[i - 2] > 0.0 or water[i + 2] > 0.0 or water[i - 2 * N] > 0.0 or water[i + 2 * N] > 0.0): _ubin(i)
	_building("b_lentera_panggung", 128.5, 108, 9, 3)
	_cincin(Vector2i(LAGUNA), 21.5, 11.0, 3.0)
	for t in JALAN: _ruas(Vector2i.ZERO, t[2], t[0], t[1])
	_jalur(103, 117, 152, 126)               # pasar malam
	_cincin(MENARA, 9.0, 7.0, 3.4)
	_jalur(126, 112, 130, 158)               # jalan raya, dari dermaga ke panggung
	_bundar(SPAWN, 9.5)
	_jalur(104, 155, 152, 157)               # dermaga selatan
	for x: int in [108, 148]:
		_jalur(x - 1, 157, x + 1, 169)
		_building("b_k_dermaga", x + 5.0, 165, 6, 3)
		_diam(Vector2i(x, 160), ["pedagang"], Vector2.DOWN)
	_teras(MENARA, 6.4, 5.4, 3.2)
	_building("b_pagoda", 128.0, 121, 4, 3)
	_building("b_perahu", 142.0, 149, 6, 2)
	W.gerbang = W.center(Vector2i(141, 151))
	_jalur(136, 150, 146, 152)
	_building("b_lentera_mi", 117.0, 141, 4, 2)
	_jalur(113, 142, 121, 143)
	for y: int in [118, 125]: _lapak(103, 118, y); _lapak(139, 153, y)
	_pasang("b_k_gudang", 109, 153, true)
	_pasang("b_k_gudang", 144, 154, true)
	_pasang("b_papan", 137, 121, true)
	_gerbang(128, 134, false)                # gerbang pasar di ujung jembatan
	for q: Vector2i in [Vector2i(108, 112), Vector2i(148, 112), Vector2i(104, 135), Vector2i(152, 136)]: _taman(q, 4.0, 3.0, W.O.PEACH, 2)
	_isi_kota(BANDAR.grow(-1), TATA_BANDAR)
	_tanam(BANDAR.grow(-2), 90, W.O.PEACH)
	_ramai([Vector2i(105, 121), Vector2i(151, 121)], ["warga", "pedagang", "anak", "warga"], "", 1.0)
	_ramai([Vector2i(128, 152), Vector2i(128, 128)], ["warga", "pedagang", "warga"], "", 1.0)
	_ramai([Vector2i(106, 156), Vector2i(150, 156)], ["warga", "pedagang"], "", 0.8)
	for x: int in [123, 126, 130, 133]: _diam(Vector2i(x, 113), ["warga", "bangsawan", "anak"], Vector2.UP)      # menunggu pertunjukan
	_catat("pelabuhan", "", Rect2i(82, 90, 93, 68), MENARA + Vector2i(0, 5), [Vector2i(84, 112), Vector2i(174, 112), Vector2i(128, 155), Vector2i(114, 97), Vector2i(142, 97)])

## Gundukan bertebing dengan tangga di utara dan selatan.
func _teras(c: Vector2i, rx: float, ry: float, tinggi: float) -> void:
	for y in range(-ceili(ry), ceili(ry) + 1):
		for x in range(-ceili(rx), ceili(rx) + 1):
			var i := (c.y + y) * N + c.x + x
			var q := Vector2((x + 0.5) / rx, y / ry).length()
			if q > 1.0: continue
			keep[i] = 1
			h[i] = tinggi
			ground[i] = W.G.STONE
			if x in [-1, 0]:
				ground[i] = W.G.PATH
				h[i] = lerpf(tinggi, 0.55, clampf((q - 0.5) * 2.0, 0.0, 1.0))
			elif Vector2((x + 0.5 + signf(x + 0.5)) / rx, y / ry).length() > 1.0 or Vector2((x + 0.5) / rx, (y + signf(y)) / ry).length() > 1.0: cliff[i] = 1

## Kampung nelayan: rumah di atas air, disambung geladak.
func _kampung() -> void:
	var c := Vector2i(201, 57)
	for q: Array in [["b_lentera_rumah", 188, 53], ["b_k_gubuk", 196, 51], ["b_lentera_rumah", 206, 53], ["b_k_gubuk", 186, 64], ["b_lentera_rumah", 192, 65], ["b_k_gubuk", 206, 65], ["b_k_lapak2", 212, 60]]:
		_pasang(q[0], q[1], q[2])
	_dek(186, 54, 215, 55)
	_dek(186, 66, 214, 67)
	for x: int in [189, 213]: _dek(x, 54, x + 1, 67)
	for l: Vector2i in [Vector2i(187, 56), Vector2i(195, 56), Vector2i(204, 56), Vector2i(212, 56), Vector2i(187, 68), Vector2i(199, 68), Vector2i(211, 68)]: _lampu(l)
	_ramai([Vector2i(187, 55), Vector2i(213, 55), Vector2i(213, 66), Vector2i(190, 66)], ["warga", "anak", "warga"], "", 0.6)
	_catat("desa", "", Rect2i(182, 46, 36, 24), c, [Vector2i(186, 57), Vector2i(213, 60)])

## Sudut rahasia: papan sempit tanpa lentera, isinya bahan dan jejak orang.
func _rahasia() -> void:
	_setapak([Vector2i(206, 170), Vector2i(210, 170)])      # ke pintu mercusuar
	_setapak([Vector2i(214, 58), Vector2i(226, 58), Vector2i(226, 74), Vector2i(236, 74), Vector2i(236, 78)])      # Batu Pandang: gapura asing yang terdampar, menghadap Storm Wall
	_pasang("b_k_gapura_runtuh", 232, 85)
	_isi_rahasia(Vector2i(238, 78), W.O.ORE, 4)
	_setapak([Vector2i(106, 184), Vector2i(98, 184), Vector2i(98, 181), Vector2i(90, 181)])      # gudang penyelundup
	_pasang("b_k_gubuk", 86, 179)
	_isi_rahasia(Vector2i(89, 182), W.O.FLAMEFLOWER, 5)
	for y in range(-6, 7):      # gundukan pertapa di tengah rawa
		for x in range(-7, 8):
			var i := (143 + y) * N + 34 + x
			if Vector2(x / 7.0, y / 6.0).length() > 1.0: continue
			water[i] = 0.0
			h[i] = 0.8
			ground[i] = W.G.GRASS
			jenis[i] = PULAU.keys().find("rawa") + 2
	_setapak([Vector2i(51, 133), Vector2i(51, 143), Vector2i(34, 143)])
	_pasang("b_k_gubuk", 30, 141)
	_isi_rahasia(Vector2i(34, 143), W.O.HERB, 7)
	_pasang("b_k_patung", 153, 30)      # taman arwah di hulu, di balik hutan
	_setapak([Vector2i(142, 34), Vector2i(154, 34), Vector2i(154, 32)])
	_isi_rahasia(Vector2i(154, 32), W.O.HERB, 4)
	for z in 9:
		var t := Vector2i(154, 30) + Vector2i((Vector2.from_angle(z * TAU / 9.0) * Vector2(7.0, 5.0)).round())
		if not keep[t.y * N + t.x] and water[t.y * N + t.x] <= 0.0: obj[t.y * N + t.x] = W.O.PEACH
	_pasang("b_k_tiang_runtuh", 230, 217)      # hanya bisa direnangi
	_isi_rahasia(Vector2i(234, 219), W.O.ORE, 5)

func _setapak(titik: Array) -> void:
	for z in titik.size() - 1:
		var a: Vector2i = titik[z]
		var b: Vector2i = titik[z + 1]
		_dek(mini(a.x, b.x), mini(a.y, b.y), maxi(a.x, b.x) + 1, maxi(a.y, b.y) + 1)

func _isi_rahasia(c: Vector2i, o: int, n: int) -> void:
	for z in 24:
		var i := (c.y + roundi(sin(z * 2.4) * (2.0 + z * 0.12))) * N + c.x + roundi(cos(z * 2.4) * (2.5 + z * 0.14))
		if n == 0 or water[i] > 0.0 or solid[i] or cliff[i] or obj[i] or ground[i] in [W.G.PATH, W.G.BRIDGE]: continue
		if o == W.O.ORE and (solid[i + 1] or solid[i - 1] or solid[i + N] or solid[i - N]): continue
		obj[i] = o
		keep[i] = 1
		n -= 1

func _dek(x0: int, y0: int, x1: int, y1: int) -> void:
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var i := y * N + x
			if x < 4 or y < 4 or x > N - 5 or y > N - 5: continue
			keep[i] = 1
			cliff[i] = 0
			if water[i] > 0.0: ground[i] = W.G.BRIDGE
			elif jenis[i] != 1 or ground[i] != W.G.PATH:      # kota sudah rata, jalannya tak perlu dilandaikan
				ground[i] = W.G.PATH
				jalan.append(i)

## Lentera boleh berdiri di geladak, tidak seperti _lantern().
func _lampu(t: Vector2i) -> void:
	var i := t.y * N + t.x
	if solid[i] or cliff[i] or obj[i] or (water[i] > 0.0 and ground[i] != W.G.BRIDGE): return
	obj[i] = W.O.LANTERN
	keep[i] = 1

## Selebar tiga petak; tiap sebelas petak ada tonjolan bertiang lentera.
func _titian(a: Vector2i, b: Vector2i) -> void:
	_dek(mini(a.x, b.x) - 1, mini(a.y, b.y) - 1, maxi(a.x, b.x) + 1, maxi(a.y, b.y) + 1)
	var n := (b - a).abs()
	var arah := (b - a).sign()
	var sisi := Vector2i(arah.y, -arah.x).abs()
	for k in range(6, maxi(n.x, n.y) - 3, 11):
		var t := a + arah * k + sisi * (2 if (k / 11) % 2 else -2)
		var i := t.y * N + t.x
		if solid[i] or obj[i]: continue
		if water[i] > 0.0: _dek(t.x, t.y, t.x, t.y)
		_lampu(t)

func _lava() -> void: pass

func _roads() -> void:
	for t: Vector2i in ALTAR.values():
		for y in range(-3, 4):
			for x in range(-3, 4):
				if x * x + y * y < 11: _dek(t.x + x, t.y + y, t.x + x, t.y + y)
		for q: Vector2i in [Vector2i(-2, -2), Vector2i(2, -2), Vector2i(-2, 2), Vector2i(2, 2)]: _lampu(t + q)
		_crystal(t)
	for pass_n in 6:      # landaikan jalan yang menanjak ke bukit makam dan suar
		for i in jalan:
			if water[i - 1] > 0.0 or water[i + 1] > 0.0 or water[i - N] > 0.0 or water[i + N] > 0.0: continue
			h[i] = (h[i] * 2.0 + h[i - 1] + h[i + 1] + h[i - N] + h[i + N]) / 6.0
	for i in jalan:
		for st: int in [1, -1, -N, N, 2 * N]: keep[i + st] = 1
	# arena bos lapang
	for y in range(-6, 8):
		for x in range(-9, 10): keep[(KAPAL.y + 9 + y) * N + KAPAL.x - 4 + x] = 1

func _trees() -> void:
	super()
	var nama := PULAU.keys()
	for y in range(8, N - 8):
		for x in range(8, N - 8):
			var i := y * N + x
			if keep[i] or water[i] > 0.0 or cliff[i] or solid[i] or obj[i] or jenis[i] < 2: continue
			var r := rng.randf()
			var id: String = nama[jenis[i] - 2]
			if ground[i] == W.G.SAND and r < 0.035: obj[i] = W.O.PINE                    # nyiur
			elif id == "makam" and r < 0.05: obj[i] = W.O.DEADTREE                        # tiang kapal sebagai nisan
			elif id == "teratai" and lake[i + 2] + lake[i - 2] + lake[i + 2 * N] + lake[i - 2 * N] > 0.0 and r < 0.16: obj[i] = W.O.PEACH

func _places() -> void:
	W.tempat["panggung"] = W.center(PANGGUNG + Vector2i(0, 1))
	W.tempat["suar"] = W.center(Vector2i(210, 170))
	for id: String in ["makam", "teratai", "rawa", "kampung"]: W.tempat[id] = W.center(ALTAR[id] + Vector2i(0, 2))
	W.tempat["pasar"] = W.center(Vector2i(118, 121))
	W.tempat["papan"] = W.center(Vector2i(137, 123))
	W.tempat["pandang"] = W.center(ALTAR.pandang + Vector2i(-2, 0))
	W.bos["karam"] = W.center(KAPAL + Vector2i(-4, 8))

## Tanah berbatu di sini hanya makam dan tanjung suar; bijihnya dijarangkan supaya tidak seperti tambang.
func _plants() -> void:
	super()
	for i in NN:
		if obj[i] == W.O.ORE and not keep[i] and rng.randf() < 0.6: obj[i] = W.O.NONE
