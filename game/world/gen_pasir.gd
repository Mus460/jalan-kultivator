extends "res://world/situs.gd"
## Gurun Tulang Naga: dasar laut yang kering. Koordinat ditulis dalam satu kanvas; benih ganjil mencerminkannya kiri-kanan.
## Arti tanah di sini: SAND bukit pasir, STONE dataran garam, FOREST tanah merah ngarai, ASH debu kota terkubur, GRASS oasis, PATH paving kota lama, BURNT tanah hangus kemah Void Robes (tidak ada siluman yang lahir di sana).
const KEMAH := Vector2(100, 204)
const OASIS := Vector2(112, 184)
const TENDA := Rect2i(72, 168, 72, 54)      # kota tenda kafilah
const GARAM := Vector2(56, 120)
const KUBUR := Rect2(90, 14, 78, 46)
const TENGKORAK := Vector2(128, 80)
const ARENA := Vector2(163, 189)
const KARANG := Vector2(42, 184)
## Jalan (Catmull-Rom). Yang pertama menembus rusuk naga dari ekor sampai ke tengkorak.
const VOID := Vector2(153, 82)
const POS_GARAM := Vector2(82, 128)
const TELAGA := Vector2(37, 174)
const BATU := Vector2(28, 98)
const RUANG := Vector2(129, 23)
const SARANG := Vector2(197, 112)
const OASE := Vector2(208, 214)
## Jalan (Catmull-Rom). Yang pertama menembus rusuk naga dari kota tenda sampai ke tengkorak; yang keempat jalur garam lama.
const JALAN := [
	[Vector2(106, 203), Vector2(120, 199), Vector2(131, 191), Vector2(131, 176), Vector2(133, 158), Vector2(134, 138), Vector2(124, 122), Vector2(119, 106), Vector2(127, 92), Vector2(128, 82)],
	[Vector2(127, 90), Vector2(114, 86), Vector2(113, 72), Vector2(127, 66), Vector2(128, 48)],
	[Vector2(131, 180), Vector2(139, 186), Vector2(147, 189)],
	[Vector2(96, 200), Vector2(82, 188), Vector2(74, 166), Vector2(66, 144), Vector2(59, 125), Vector2(74, 108), Vector2(66, 86), Vector2(50, 70), Vector2(48, 55)],
	[Vector2(48, 58), Vector2(68, 50), Vector2(88, 48), Vector2(112, 46), Vector2(128, 48), Vector2(146, 46), Vector2(174, 48), Vector2(196, 58), Vector2(208, 78), Vector2(216, 96), Vector2(210, 112), Vector2(201, 132), Vector2(202, 152), Vector2(192, 170), Vector2(180, 182)],
	[Vector2(82, 188), Vector2(66, 190), Vector2(48, 185)],
	[Vector2(66, 144), Vector2(79, 134), Vector2(94, 129), Vector2(110, 126), Vector2(124, 122)],
	[Vector2(130, 84), Vector2(138, 86), Vector2(145, 84)],
]
## Lorong tanpa paving menuju sudut rahasia dan belakang kemah: tanahnya landai, tetapi tidak ada penunjuknya.
const LORONG := [[Vector2(46, 185), Vector2(43, 178), TELAGA], [Vector2(57, 118), Vector2(44, 106), BATU], [Vector2(128, 44), Vector2(131, 34), RUANG], [Vector2(172, 104), Vector2(166, 99), Vector2(158, 89)], [Vector2(160, 203), Vector2(182, 212), OASE]]
const ALTAR: Array[Vector2] = [Vector2(88, 194), Vector2(65, 133), Vector2(53, 62), Vector2(128, 47), Vector2(212, 108), Vector2(134, 142), Vector2(145, 189), Vector2(46, 185)]
const RATA := [[KEMAH, 21.0], [OASIS, 23.0], [Vector2(125, 202), 17.0], [Vector2(84, 200), 13.0], [ARENA, 21.0], [Vector2(48, 50), 11.0], [TENGKORAK, 13.0], [VOID, 11.5], [POS_GARAM, 9.0], [TELAGA, 7.0], [BATU, 9.0], [OASE, 9.0]]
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
	for t: Array in JALAN + LORONG:
		var out := PackedVector2Array()
		for k in t.size() - 1:
			var a: Vector2 = t[maxi(k - 1, 0)]; var b: Vector2 = t[k]; var c: Vector2 = t[k + 1]; var d: Vector2 = t[mini(k + 2, t.size() - 1)]
			var n := int(b.distance_to(c))
			for z in n: out.append(_m(b.cubic_interpolate(c, a, d, float(z) / n)))
		out.append(_m(t[-1]))
		if jalan.size() < JALAN.size(): jalan.append(out)
		for p in out:
			for y in range(int(p.y) - 10, int(p.y) + 11):
				for x in range(int(p.x) - 10, int(p.x) + 11):
					var i := y * N + x
					dj[i] = minf(dj[i], Vector2(x, y).distance_to(p))

func _shape() -> void:
	balik = _seed % 2 == 1
	volcano = Vector2(-999, -999)      # tidak ada gunung api di sini
	W.bos.clear(); W.tempat.clear(); W.situs.clear(); W.keramaian.clear()
	jl.resize(NN)
	halaman = W.G.SAND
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
			var rg := ((p - GARAM) / Vector2(40, 47)).length() + w * 0.35
			e = lerpf(e, 2.1, smoothstep(1.12, 0.92, rg))
			e = maxf(e, 6.0 * smoothstep(1.12, 1.2, rg) * smoothstep(1.46, 1.36, rg))      # undakan pantai lama di sekeliling dataran garam
			# ngarai: dataran tinggi terbelah lorong berkelok
			var ny := smoothstep(58.0, 72.0, p.y + w * 10.0) * smoothstep(166.0, 150.0, p.y + w * 10.0)
			var dx := absf(p.x - xc) + w * 7.0
			var tinggi := 10.6 * smoothstep(33.0, 23.0, dx) * ny
			if tinggi > e: e = tinggi
			if ny > 0.0: e = lerpf(e, 2.5, smoothstep(9.0, 6.6, dx) * minf(ny * 2.0, 1.0))
			# bekas garis pantai mengurung laut mati
			var tepi := minf(minf(x, y), minf(N - 1 - x, N - 1 - y)) + w * 9.0
			e = maxf(e, 10.4 * smoothstep(13.0, 5.0, tepi))
			var dv := p.distance_to(VOID) + w * 4.0
			e = maxf(e, 6.4 * smoothstep(12.5, 14.5, dv) * smoothstep(21.0, 18.0, dv))      # bibir lubang galian, menyembunyikan kemah dari jalan
			for q: Array in RATA:
				var dq := p.distance_to(q[0]) + w * 4.0
				if dq < q[1] + 6.0: e = lerpf(e, 2.3, smoothstep(q[1] + 6.0, q[1], dq))
			if dj[i] < 9.0: e = lerpf(e, minf(e, 2.7), smoothstep(8.5, 4.0, dj[i]))
			if KUBUR.grow(3.0).has_point(p): e = _blok(p, i, e, w)
			s[i] = e
			var t := e * 0.9
			if e >= TIER0:
				var k := floorf((e - TIER0) / TIER)
				t = 4.8 + k * TIER + (e - TIER0 - k * TIER) * 0.35
			h[i] = lerpf(t, e * 0.9, smoothstep(0.2, 0.45, gap.get_noise_2d(x, y)))

## Atap rumah kota yang tertimbun rata: balok 13x9 tile dipisah lorong, sebagian sudah runtuh jadi landai.
func _blok(p: Vector2, i: int, e: float, w: float) -> float:
	var inn := smoothstep(0.0, 3.0, minf(minf(p.x - KUBUR.position.x, KUBUR.end.x - p.x), minf(p.y - KUBUR.position.y, KUBUR.end.y - p.y)) + 3.0)
	e = lerpf(e, 2.3, inn)
	var g := Vector2(p.x - KUBUR.position.x, p.y - KUBUR.position.y)
	var c := Vector2i(int(floorf(g.x / 13.0)), int(floorf(g.y / 11.0)))
	if c.x < 0 or c.y < 0 or c.x > 5 or c.y > 3: return e
	var q := Vector2(g.x - c.x * 13.0, g.y - c.y * 11.0)
	if (c.x * 7 + c.y * 5 + _seed) % 5 == 0 or p.distance_to(Vector2(128, 46)) < 13.0 or dj[i] < 3.4: return e
	var tebal := minf(minf(q.x, 12.0 - q.x), minf(q.y, 10.0 - q.y))
	return 6.3 + w if tebal > 1.4 + maxf(0.0, w) * 2.0 else e

func _lakes() -> void:
	var wob := _noise(5, 0.08, 2)
	var c := _m(OASIS)
	lakes.append(Vector3(c.x, c.y, 13.0))
	for y in range(int(c.y) - 11, int(c.y) + 12):
		for x in range(int(c.x) - 18, int(c.x) + 19):
			var q := Vector2((x - c.x) / 13.0, (y - c.y) / 7.6).length() + wob.get_noise_2d(x, y) * 0.4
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
		if (_m(OASIS) - Vector2(i & 255, i >> 8)).length() > 21.0: continue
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
			var kota := KUBUR.has_point(_m(Vector2(x, y)))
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
			if KUBUR.grow(4.0 + w * 9.0).has_point(p): g = G.ASH if pt < 0.24 else G.SAND
			if ((p - OASIS) / Vector2(21, 15)).length() + w * 0.5 < 1.0 or p.distance_to(KEMAH + Vector2(2, -2)) + w * 10.0 < 11.0 or p.distance_to(OASE) + w * 6.0 < 8.0 or p.distance_to(TELAGA) + w * 5.0 < 6.5: g = G.GRASS
			if p.distance_to(VOID) + w * 9.0 < 12.5: g = G.BURNT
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

## Bangunan dan jalan di bawah ini ditulis dalam kanvas tak tercermin; pembungkus ini yang mencerminkannya.
func _aspal(x0: int, y0: int, x1: int, y1: int) -> void: _jalur(255 - x1 if balik else x0, y0, 255 - x0 if balik else x1, y1)
func _pasar(x0: int, x1: int, y: int) -> void: _lapak(255 - x1 if balik else x0, 255 - x0 if balik else x1, y)
func _jalan_kaki(titik: Array, l: float, ramai := 0.9, siapa := ["warga", "pedagang", "warga", "anak"]) -> void: _ruas(Vector2i.ZERO, titik.map(func(p: Vector2) -> Vector2i: return Vector2i(_m(p))), l, ramai, siapa)
func _cermin(k: Rect2i) -> Rect2i: return Rect2i(256 - k.end.x, k.position.y, k.size.x, k.size.y) if balik else k
func _tandai(apa: String, p: Vector2) -> void:
	W.tempat[apa] = W.center(Vector2i(_m(p)))
	_bersih(p, 2)
func _bersih(p: Vector2, r: int) -> void:
	for y in range(-r, r + 1): for x in range(-r, r + 1): keep[W.idx(W.center(Vector2i(_m(p)))) + y * N + x] = 1; cliff[W.idx(W.center(Vector2i(_m(p)))) + y * N + x] = 0
func _isi(o: int, titik: Array) -> void:
	for p: Vector2 in titik:
		var c := Vector2i(_m(p))
		var i := c.y * N + c.x
		if o == W.O.CRYSTAL: _crystal(c)
		elif not solid[i] and (water[i] > 0.0) == (o == W.O.LOTUS): obj[i] = o; keep[i] = 1; cliff[i] = 0

## Kota tenda kafilah: jalan melingkari oasis, alun-alun tempat perahu turun, pasar di timurnya, papan pesanan di baratnya. Tanpa tembok.
func _kota_tenda() -> void:
	var k := _cermin(TENDA)
	var pusat := Vector2(k.get_center())
	for y in range(k.position.y, k.end.y):
		for x in range(k.position.x, k.end.x):
			var i := y * N + x
			keep[i] = 1
			cliff[i] = 0
			if ((Vector2(x, y) - pusat) / Vector2(37, 27)).length() > 1.0: jl[i] = 2      # pojoknya tetap gurun
	_bundar(Vector2i(_m(KEMAH)), 6.5)
	var c := Vector2i(_m(OASIS))
	_cincin(c, 17.5, 11.6, 2.6, 1.0)
	_jalan_kaki([KEMAH, Vector2(100, 194)], 3.0, 0.6)
	_jalan_kaki([KEMAH, Vector2(104, 212), Vector2(104, 218)], 3.0, 0.5)
	_jalan_kaki([Vector2(94, 209), Vector2(84, 210), Vector2(78, 204), Vector2(82, 190)], 3.0, 0.8)
	_jalan_kaki([Vector2(131, 192), Vector2(136, 200), Vector2(135, 212), Vector2(120, 214), Vector2(106, 210)], 3.0, 0.8)
	_aspal(107, 200, 135, 211)
	_aspal(111, 190, 112, 195)      # titian kecil tempat orang mengambil air
	_aspal(86, 208, 94, 209)
	for y: int in [202, 210]: _pasar(108, 134, y)
	_pasar(108, 117, 206); _pasar(125, 134, 206)
	_jalan_kaki([Vector2(108, 204), Vector2(133, 204), Vector2(133, 208), Vector2(108, 208)], 1.0, 1.0, ["warga", "pedagang", "warga", "pedagang", "anak"])
	_tandai("pasar", Vector2(121, 205))
	_bangun("b_tenda", 91.5, 199, 6, 3)
	_bangun("b_s_misi", 88.5, 207, 5, 3)
	_tandai("papan", Vector2(88, 208))
	_bangun("b_k_kedai", 92.5, 215, 5, 3)
	_bangun("b_k_gudang", 140.5, 207, 5, 3)
	_bangun("b_k_menara", 137.5, 190, 3, 2)
	_bangun("b_k_sumur", 121.0, 206, 2, 1)
	_bundar(Vector2i(_m(Vector2(104, 217))), 3.6)
	_bangun("b_perahu", 104.0, 215, 6, 2)
	for q: Vector2 in [Vector2(119.5, 218), Vector2(124.5, 217), Vector2(129.5, 218), Vector2(97.5, 219)]: _bangun("b_unta", q.x, int(q.y), 3, 1)
	for z in 18:      # kurma di bibir air
		var q := Vector2i((Vector2(c) + Vector2.from_angle(z * TAU / 18.0 + 0.1) * Vector2(15.4, 9.6)).round())
		var i := q.y * N + q.x
		if not jl[i] and water[i] <= 0.0 and z % 5 != 4: obj[i] = W.O.PINE; jl[i] = 2
	for y in range(c.y - 10, c.y + 11): for x in range(c.x - 16, c.x + 17): if not jl[y * N + x]: jl[y * N + x] = 2
	_isi_kota(k.grow(-1), {"depan": ["b_k_tenda", "b_k_tenda", "b_k_gubuk"], "timur": [], "rumah": ["b_k_tenda", "b_k_tenda", "b_k_gubuk", "b_unta", "b_k_tenda"], "longgar": 0.42})
	_tanam(k.grow(-2), 60, W.O.PINE)
	W.spawn = W.center(_c(100, 204))
	W.gerbang = W.center(_c(104, 218))
	for n: Array in [["nadira", 96, 201], ["genta", 107, 197], ["laras", 104, 205], ["bayu", 96, 207], ["kirana", 101, 209]]:
		var t := _c(n[1], n[2])
		W.warga.append({"id": n[0], "pos": W.center(t)})
		keep[t.y * N + t.x] = 1
		obj[t.y * N + t.x] = W.O.NONE
	for q: Vector2 in [Vector2(95, 204), Vector2(105, 200), Vector2(99, 198), Vector2(101, 218), Vector2(107, 218), Vector2(107, 212)]: _lentera(q)
	_catat("kota", "", k, Vector2i(_m(KEMAH)), [])

## Jalur garam: petak penguapan, desa pengumpul garam, umbul-umbul penunjuk, dan kafilah yang hilir mudik di sepanjang jalannya.
func _jalur_garam(tepi: FastNoiseLite) -> void:
	var c := Vector2i(_m(POS_GARAM))
	_lapik(POS_GARAM + Vector2(0, 1), 4.6, tepi)
	_bangun("b_k_gubuk", 77.0, 126, 4, 2)
	_bangun("b_k_gudang", 87.5, 126, 5, 3)
	_bangun("b_k_lapak2", 78.5, 131, 3, 1)
	_bangun("b_unta", 87.5, 131, 3, 1)
	_tandai("garam", POS_GARAM)
	_tandai("jalur_garam", POS_GARAM)
	for y: int in [98, 105, 112, 119]: for x: int in [81, 92]: _sawah(_cermin(Rect2i(x - 4, y - 2, 9, 5)))
	_catat("desa", "", Rect2i(c - Vector2i(11, 8), Vector2i(22, 14)), c, [])
	var t := jalan[3]
	for z in range(22, t.size() - 8, 15):
		var arah := (t[z + 2] - t[z]).normalized().orthogonal() * (4.0 if z % 2 else -4.0)
		var q := Vector2i(t[z] + arah)
		if not solid[q.y * N + q.x] and water[q.y * N + q.x] <= 0.0 and not keep[q.y * N + q.x]: _building("b_k_panji", q.x + 0.5, q.y, 1, 1)
	for r: Array in [[3, 0.22], [6, 0.35], [0, 0.2]]:
		var titik := []
		for z in range(4, jalan[r[0]].size(), 9): titik.append(Vector2i(jalan[r[0]][z]))
		_ramai(titik, ["pedagang", "warga", "pedagang"], "", r[1])
	for q: Vector2 in [Vector2(84, 116), Vector2(84, 109), Vector2(87, 102)]: _diam(Vector2i(_m(q)), ["warga"], Vector2.UP)

## Perkemahan Void Robes di dasar lubang galian, di sebelah gerbang kota terkubur: satu pintu yang dijaga di sisi tengkorak, satu celah di tenggara yang tidak dijaga siapa pun.
func _kemah_void() -> void:
	_bangun("b_k_tambang", 153.5, 74, 5, 3)
	for q: Vector2 in [Vector2(145, 77), Vector2(162, 76), Vector2(162, 89), Vector2(146, 92), Vector2(152, 93)]: _bangun("b_k_tenda_gunung", q.x, int(q.y), 5, 2)
	for q: Vector2 in [Vector2(142.5, 81), Vector2(142.5, 88), Vector2(149.5, 73), Vector2(157.5, 73)]: _bangun("b_k_panji", q.x, int(q.y), 1, 1)
	_bangun("b_unggun", 150.5, 82, 1, 1)
	_bangun("b_cauldron", 155.0, 82, 2, 1)
	_bangun("b_langit_teh", 161.5, 83, 3, 1)      # dua cangkir; yang satu selalu dituang ke tanah
	_tandai("kemah_void", VOID + Vector2(-1, 4))
	for q: Array in [[155, 83, Vector2.UP], [155, 84, Vector2.UP], [155, 85, Vector2.UP], [156, 86, Vector2.UP], [148, 82, Vector2.RIGHT], [152, 82, Vector2.LEFT], [150, 80, Vector2.DOWN], [153, 76, Vector2.UP], [142, 82, Vector2.LEFT], [142, 87, Vector2.LEFT]]:      # antre sup, melingkari api, menggali, dan menjaga pintu
		_diam(_c(q[0], q[1]), ["murid"], q[2] * Vector2(-1 if balik else 1, 1), "nether")
	_ramai([_c(148, 78), _c(148, 88), _c(159, 87), _c(158, 78)], ["murid"], "nether", 0.9)
	var c := Vector2i(_m(VOID))
	for y in range(-11, 12): for x in range(-11, 12): if x * x + y * y < 118: keep[(c.y + y) * N + c.x + x] = 1; cliff[(c.y + y) * N + c.x + x] = 0
	for q: Vector2 in [Vector2(146, 81), Vector2(146, 88), Vector2(149, 76), Vector2(158, 75), Vector2(159, 90)]: _lentera(q)
	W.situs.append({"jenis": "tambang", "faksi": "", "kotak": Rect2((c - Vector2i(12, 12)) * 16, Vector2(384, 384)), "pusat": W.center(c), "gerbang": []})

## Lima tempat yang tidak ditunjuk jalan mana pun.
func _rahasia() -> void:
	_kolam(Vector2i(_m(TELAGA)), 4.6, 3.2)      # sisa laut di balik terumbu karang
	_isi(W.O.LOTUS, [TELAGA + Vector2(-2, 0), TELAGA + Vector2(1, 1), TELAGA + Vector2(2, -1), TELAGA + Vector2(-1, -2)])
	_isi(W.O.CRYSTAL, [TELAGA + Vector2(-6, 0)])
	_tandai("telaga_karang", TELAGA + Vector2(5, 3))
	_bersih(BATU, 9)
	var z := 0      # empat puluh satu batu, disusun anak-anak kapal mirip lambung kapal
	for lebar: int in [3, 5, 7, 7, 7, 6, 6]:
		for x in lebar: _isi(W.O.ROCK, [BATU + Vector2(x * 2 - lebar + 1, z * 2 - 6)])
		z += 1
	_isi(W.O.FLAMEFLOWER, [BATU + Vector2(-5, -5), BATU + Vector2(5, -5), BATU + Vector2(0, -8)])
	_tandai("batu_anak", BATU + Vector2(7, 7))
	_bangun("b_k_patung", RUANG.x, int(RUANG.y) - 4, 2, 1)      # ruang jaga regu malam, di belakang kota terkubur
	_isi(W.O.ORE, [RUANG + Vector2(-4, -2), RUANG + Vector2(4, -2), RUANG + Vector2(-4, 1), RUANG + Vector2(4, 1)])
	_isi(W.O.LANTERN, [RUANG + Vector2(-2, -3), RUANG + Vector2(2, -3)])
	_tandai("ruang_jaga", RUANG)
	_tanjakan([Vector2(170, 103), Vector2(180, 108), SARANG])      # sarang elang di atas dinding ngarai
	_bangun("b_ruas", SARANG.x + 0.5, int(SARANG.y) - 3, 2, 1)
	_isi(W.O.CRYSTAL, [SARANG + Vector2(3, 0)])
	_isi(W.O.FLAMEFLOWER, [SARANG + Vector2(-2, -2), SARANG + Vector2(2, 2), SARANG + Vector2(-1, 3)])
	_tandai("sarang_elang", SARANG)
	_kolam(Vector2i(_m(OASE)), 3.8, 2.6)      # oasis kecil di tenggara, hanya satu tenda
	_isi(W.O.PINE, [OASE + Vector2(-5, -1), OASE + Vector2(4, -3), OASE + Vector2(-3, -4), OASE + Vector2(5, 2)])
	_bangun("b_k_tenda", OASE.x + 0.5, int(OASE.y) - 5, 5, 2)
	_bangun("b_unta", OASE.x + 6.5, int(OASE.y) - 1, 3, 1)
	_isi(W.O.HERB, [OASE + Vector2(-5, 2), OASE + Vector2(-4, 4), OASE + Vector2(3, 4)])
	_tandai("oase_kecil", OASE + Vector2(0, 4))
	_diam(_c(int(OASE.x) - 2, int(OASE.y) - 4), ["pedagang"])

## Tanjakan tanpa paving menembus tebing sampai ke puncaknya.
func _tanjakan(titik: Array) -> void:
	var sel := {}
	for z in titik.size() - 1:
		for q in 40:
			var p := _m(titik[z].lerp(titik[z + 1], q / 39.0))
			for y in range(int(p.y) - 2, int(p.y) + 3): for x in range(int(p.x) - 2, int(p.x) + 3): sel[y * N + x] = true
	for i: int in sel: cliff[i] = 0; keep[i] = 1
	for ulang in 5: for i: int in sel: h[i] = (h[i] * 2.0 + h[i - 1] + h[i + 1] + h[i - N] + h[i + N]) / 6.0

func _sect() -> void:
	var tepi := _noise(10, 0.12, 1)
	_kota_tenda()
	_jalur_garam(tepi)
	_kemah_void()
	_rahasia()
	# rangka naga: rusuk kecil di ekor, membesar di dada, mengecil lagi di leher
	var t := jalan[0]
	var a := 0
	while t[a].y > 172.0: a += 1      # ekornya menjadi gerbang utara kota tenda
	for k in 3:
		var v := t[a - 12 + k * 3]
		_building("b_ruas", v.x + (3.5 if k % 2 else -2.5), int(v.y), 2, 1)
	for art: String in TULANG:
		if a >= t.size() - 6: break
		var v := t[a]
		_rusuk(art, roundf(v.x) + 0.5, int(v.y))
		a += {"b_rusuk3": 5, "b_rusuk2": 6}.get(art, 7)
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
				if dj[l.y * N + l.x] > 2.4 and not keep[l.y * N + l.x]: _lantern(l.y * N + l.x)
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
