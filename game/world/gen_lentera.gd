extends "res://world/world_gen.gd"
## Bandar Seribu Lentera: muara dengan kepulauan rendah. Kota papan di tengah dibelah kanal, panggung berdiri di atas laguna,
## titian kayu berlentera menjalar ke pulau-pulau: makam pelaut, kampung apung, teratai, suar, rawa bambu air, kuburan kapal.
const KOTA := Rect2i(76, 87, 105, 71)
const SPAWN := Vector2i(128, 146)
const PANGGUNG := Vector2i(128, 111)
const KAPAL := Vector2i(130, 204)     # tengah dan baris tapak terbawah bangkai
## x, y, jari-jari x, jari-jari y, tinggi puncak
const PULAU := {
	"makam": [60, 50, 27, 21, 6.4], "kampung": [201, 55, 27, 18, 0.9], "teratai": [214, 111, 26, 24, 1.3], "suar": [209, 172, 21, 17, 7.4],
	"rawa": [45, 129, 31, 36, 0.7], "kapal": [126, 212, 38, 19, 0.8], "hulu_b": [103, 29, 25, 21, 3.4], "hulu_t": [153, 27, 25, 19, 3.2],
	"a": [89, 181, 10, 7, 0.9], "b": [170, 194, 10, 8, 1.0], "c": [45, 190, 13, 10, 1.6], "d": [26, 80, 9, 8, 1.0], "e": [234, 218, 11, 9, 1.2], "f": [236, 78, 8, 7, 0.9],
}
## Kanal di dalam kota: x0, y0, x1, y1 (petak, termasuk ujung)
const KANAL: Array[Array] = [[123, 60, 133, 104], [104, 80, 108, 164], [150, 80, 154, 164], [70, 126, 186, 130], [124, 112, 132, 128]]
## Titian: titik belok siku-siku; di darat jadi jalan papan, di air jadi jembatan
const TITIAN: Array[Array] = [
	[128, 112, 128, 158], [84, 112, 176, 112], [84, 145, 176, 145], [91, 92, 91, 153], [165, 92, 165, 153],
	[91, 92, 91, 52, 63, 52], [165, 92, 165, 57, 198, 57], [176, 112, 203, 112], [176, 145, 206, 145, 206, 171],
	[84, 112, 52, 112, 52, 128], [128, 158, 128, 182, 106, 182, 106, 209, 126, 209], [114, 112, 114, 34], [142, 112, 142, 34],
]
const ALTAR := {"makam": Vector2i(60, 52), "kampung": Vector2i(201, 58), "teratai": Vector2i(203, 113), "suar": Vector2i(206, 175), "rawa": Vector2i(52, 131), "hulu": Vector2i(114, 32)}
const TELAGA := Vector3(217, 110, 11)
var jenis := PackedByteArray()     # pulau yang menguasai petak: 0 laut, 1 kota, 2.. urutan PULAU
var jalan := PackedInt32Array()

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
			q = maxf(q, (absf(x - 128.0) - 52.0 + absf(y - 122.0) - 35.0 + 13.0) * 0.7) + roundf(tepi.get_noise_2d(x / 7 * 7, y / 5 * 5) * 5.0)
			if -q > m: m = -q
			if q < 0.0:
				jenis[i] = 1
				h[i] = 0.55
			var laut := m <= 0.0
			for k in KANAL:
				if x >= k[0] and x <= k[2] and y >= k[1] and y <= k[3] and (jenis[i] == 1 or k[1] == 60): laut = true
			if Vector2((x - 128.0) / 16.5, (y - 110.0) / 9.5).length() < 1.0: laut = true
			# sungai besar dari utara, melebar ke kota
			var tengah := 128.0 + 5.0 * sin(y * 0.09) * smoothstep(78.0, 50.0, y)
			if y < 90 and absf(x - tengah) < 5.0 + tepi.get_noise_2d(x, y) * 3.0:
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
				"kota": g = W.G.PATH
				"makam": g = (W.G.STONE if pt > 0.22 else W.G.GRASS) if h[i] > 0.7 else W.G.SAND
				"suar": g = (W.G.STONE if pt > 0.0 else W.G.GRASS) if h[i] > 1.0 else W.G.SAND
				"rawa": g = W.G.BAMBOO if pt > -0.3 else W.G.GRASS
				"teratai": g = W.G.GRASS if h[i] > 0.6 or lake[i] > 0.0 else W.G.SAND
				"kapal": g = W.G.ASH if pt > -0.32 else W.G.SAND
				"hulu_b", "hulu_t": g = W.G.FOREST if h[i] > 0.45 else W.G.SAND
				"kampung": g = W.G.GRASS if pt > 0.25 and h[i] > 0.6 else W.G.SAND
			ground[i] = g

func _sect() -> void:
	for t in TITIAN:
		for k in range(0, t.size() - 2, 2): _titian(Vector2i(t[k], t[k + 1]), Vector2i(t[k + 2], t[k + 3]))
	_dek(121, 109, 135, 114)                 # geladak penonton
	for y in range(-10, 11):
		for x in range(-10, 11):
			var i := (SPAWN.y + y) * N + SPAWN.x + x
			if x * x + y * y < 98 and water[i] <= 0.0: _pave(SPAWN.x + x, SPAWN.y + y, SPAWN.x + x, SPAWN.y + y)
	_building("b_lentera_panggung", 128.5, 108, 9, 3)
	_building("b_perahu", 142.0, 149, 6, 2)
	W.gerbang = W.center(Vector2i(141, 151))
	_pave(136, 150, 146, 152)
	_building("b_lentera_mi", 117.0, 141, 4, 2)
	_pave(113, 142, 121, 143)
	_building("b_lentera_suar", 210.5, 168, 3, 2)
	_building("b_lentera_karam", KAPAL.x + 0.5, KAPAL.y, 11, 3)
	for q: Array in [[193.5, 53], [208.5, 54], [193.5, 65], [212.5, 64]]: _rumah("b_lentera_rumah", q[0], q[1], 5, 3)
	for l: Vector2i in [Vector2i(190, 55), Vector2i(197, 55), Vector2i(205, 56), Vector2i(212, 56), Vector2i(190, 67), Vector2i(197, 67), Vector2i(209, 66), Vector2i(216, 66), Vector2i(125, 109), Vector2i(131, 109)]: _lampu(l)
	# deret rumah kota: tapak yang kosong dari jalan dan kanal diisi, sisanya jadi taman dedalu
	for by: int in [93, 100, 107, 118, 124, 136, 142, 151, 156]:
		var x := KOTA.position.x + 3
		while x < KOTA.end.x - 5:
			var toko := rng.randf() < 0.42
			var w := 4 if toko else 5
			if rng.randf() < 0.86 and _rumah("b_lentera_toko" if toko else "b_lentera_rumah", x + w / 2.0, by, w, 3):
				_lampu(Vector2i(x + w, by + 1))
				x += w + (2 if rng.randf() < 0.7 else 3)
			else:
				if rng.randf() < 0.5: _taman(x, by)
				x += 1
	for n: Array in [["sumi", 136, 147], ["lodra", 119, 143], ["laras", 124, 112], ["bayu", 133, 142], ["kirana", 121, 149]]:
		W.warga.append({"id": n[0], "pos": W.center(Vector2i(n[1], n[2]))})
		keep[n[2] * N + n[1]] = 1
	for l: Vector2i in [Vector2i(121, 139), Vector2i(135, 139), Vector2i(120, 153), Vector2i(136, 154), Vector2i(125, 157), Vector2i(131, 157),
			Vector2i(121, 114), Vector2i(135, 114), Vector2i(121, 109), Vector2i(135, 109), Vector2i(146, 152), Vector2i(208, 170), Vector2i(213, 170), Vector2i(120, 206), Vector2i(140, 206)]:
		_lampu(l)
	W.spawn = W.center(SPAWN)

## Taruh rumah hanya di tanah yang rata, kering, dan belum dipakai.
func _rumah(art: String, cx: float, bottom: int, w: int, d: int) -> bool:
	var x0 := roundi(cx - w / 2.0)
	for y in range(bottom - d, bottom + 2):
		for x in range(x0, x0 + w):
			var i := y * N + x
			if water[i] > 0.0 or keep[i] or solid[i] or obj[i]: return false
	_building(art, cx, bottom, w, d)
	return true

func _taman(x0: int, by: int) -> void:
	for y in range(by - 2, by + 1):
		for x in range(x0, x0 + 3):
			var i := y * N + x
			if water[i] > 0.0 or keep[i] or solid[i]: return
	for y in range(by - 2, by + 1):
		for x in range(x0, x0 + 3): ground[y * N + x] = W.G.GRASS
	obj[by * N + x0 + 1] = W.O.PEACH

func _dek(x0: int, y0: int, x1: int, y1: int) -> void:
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var i := y * N + x
			if x < 4 or y < 4 or x > N - 5 or y > N - 5: continue
			keep[i] = 1
			cliff[i] = 0
			if water[i] > 0.0: ground[i] = W.G.BRIDGE
			else:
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
	W.bos["karam"] = W.center(KAPAL + Vector2i(-4, 8))

## Tanah berbatu di sini hanya makam dan tanjung suar; bijihnya dijarangkan supaya tidak seperti tambang.
func _plants() -> void:
	super()
	for i in NN:
		if obj[i] == W.O.ORE and rng.randf() < 0.6: obj[i] = W.O.NONE
