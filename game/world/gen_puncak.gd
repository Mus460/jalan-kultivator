extends "res://world/situs.gd"
## Puncak Sembilan Salju: gunung bertingkat yang menyempit ke utara di tengah laut es. Perkemahan dan dusun pemotong es di kaki selatan,
## jurang membelah lerengnya, lalu jalan raya berpilar yang lurus menanjak ke istana; aula es di belakangnya, takhta di puncak.
## Sudut rahasia: arsip es, menara jaga di bibir danau, pantai puing di bawahnya, kebun hangat di balik istana, kapal beku di gletser.
const KEMAH := Vector2(128, 208)
const PANAS := Vector2(194, 200)
const TAMAN := Vector2(66, 202)
const DANAU := Vector2(196, 128)
const GLETSER := Vector2(58, 122)
const ISTANA := Vector2(128, 90)
const AULA := Vector2(128, 58)
const TAKHTA := Vector2(128, 29)
const DUSUN := Vector2(151, 187)
const ARSIP := Vector2(168, 61)
const MENARA := Vector2(222, 100)
const PANTAI := Vector2(230, 151)
const KEBUN := Vector2(87, 78)
## Teras datar: pusat, jari-jari, tinggi.
const TERAS: Array[Array] = [[KEMAH, 19.0, 7.0], [PANAS, 15.0, 7.0], [TAMAN, 16.0, 7.0], [DANAU, 30.0, 14.9], [ISTANA, 25.0, 18.9], [AULA, 13.0, 22.9], [TAKHTA, 13.0, 26.9],
	[DUSUN, 21.0, 7.0], [ARSIP, 11.0, 18.9], [MENARA, 8.0, 14.9], [KEBUN, 8.0, 10.9], [PANTAI, 6.0, 0.9]]
## Jurang berair laut: garis tengah dan setengah lebar.
const JURANG: Array[Array] = [
	[[Vector2(6, 176), Vector2(40, 170), Vector2(66, 172), Vector2(98, 166), Vector2(128, 169), Vector2(152, 163), Vector2(170, 154)], 2.6],
	[[Vector2(222, 62), Vector2(196, 74), Vector2(176, 82), Vector2(168, 96), Vector2(167, 114)], 2.1]]
## Jalan; ruas yang menyeberangi jurang tegak lurus supaya jembatannya lurus.
const JALAN: Array[Array] = [
	[KEMAH, Vector2(129, 194), Vector2(129, 178), Vector2(129, 160), Vector2(118, 152), Vector2(118, 146), Vector2(129, 143), Vector2(129, 100)],
	[Vector2(128, 100), Vector2(144, 97), Vector2(148, 82), Vector2(142, 71), Vector2(128, 62)],
	[Vector2(128, 62), Vector2(114, 58), Vector2(110, 46), Vector2(118, 38), Vector2(128, 34)],
	[Vector2(144, 100), Vector2(180, 100), Vector2(186, 101), Vector2(192, 103)],
	[KEMAH, Vector2(150, 204), Vector2(170, 206), Vector2(186, 204)],
	[KEMAH, Vector2(104, 210), Vector2(84, 206), Vector2(70, 206)],
	[Vector2(84, 206), Vector2(84, 180), Vector2(84, 158), Vector2(74, 140), Vector2(70, 130)],
	[Vector2(118, 146), Vector2(98, 146), Vector2(84, 154)],
	[Vector2(192, 192), Vector2(196, 178), Vector2(194, 153)],
	[Vector2(142, 71), Vector2(154, 68), Vector2(167, 66)],
	[Vector2(192, 103), Vector2(206, 96), Vector2(220, 102)]]
## Jalan setapak tanpa ubin dan lentera ke sudut yang disembunyikan.
const SETAPAK: Array[Array] = [
	[Vector2(117, 98), Vector2(106, 94), Vector2(97, 84), Vector2(89, 79)],
	[Vector2(222, 103), Vector2(224, 118), Vector2(224, 136), PANTAI]]
const URAT: Array[Vector2] = [Vector2(70, 206), Vector2(70, 130), Vector2(192, 103), Vector2(186, 204), Vector2(110, 46)]
var _road := PackedInt32Array()

func generate(seed_value: int) -> void:
	W.bos.clear(); W.tempat.clear()
	jl.resize(NN)
	halaman = W.G.SNOW
	volcano = Vector2(-99, -99)
	super(seed_value)
	for b: Dictionary in W.buildings:      # bangunan benua memakai atap bersalju; ukurannya sama
		if b.art.begins_with("b_k_"): for n: String in [b.art, "iso_" + b.art]: if Art.has(n + "_salju"): Art._cache[n] = Art.tex(n + "_salju")
	var aurora: GDScript = load("res://render/aurora.gd")
	if not Bus.game_started.is_connected(aurora.pasang): Bus.game_started.connect(aurora.pasang, CONNECT_ONE_SHOT)

func _shape() -> void:
	var coast := _noise(1, 0.022, 4)
	var hills := _noise(2, 0.026, 3)
	var gap := _noise(4, 0.035, 1)
	for y in N:
		var teras := TERAS.filter(func(t: Array) -> bool: return absf(t[0].y - y) < t[1] + 36.0)
		var datar := teras.filter(func(t: Array) -> bool: return absf(t[0].y - y) < t[1] + 10.0)
		# segitiga: sempit di puncak, melebar di pinggang, menutup di kaki
		var hw := lerpf(30.0, 100.0, smoothstep(14.0, 140.0, y)) - 46.0 * smoothstep(196.0, 246.0, y)
		for x in N:
			var i := y * N + x
			var m := minf(minf(hw - absf(x - CX), y - 11.0), 243.0 - y)
			if m < -50.0:      # laut lepas: pantai dan teras tidak mungkin sampai ke sini
				s[i] = -7.0
				h[i] = -7.0
				continue
			var p := Vector2(x, y)
			var hl := hills.get_noise_2d(x, y)
			m += coast.get_noise_2d(x, y) * 26.0
			for t in teras: m = maxf(m, t[1] + 7.0 - p.distance_to(t[0]) + hl * 5.0)
			m = minf(m, minf(minf(x, y), minf(N - 1 - x, N - 1 - y)) - 7.0)
			if m < 0.0:
				s[i] = maxf(-7.0, m * 0.3)
				h[i] = s[i]
				continue
			var e := 0.1 * minf(m, 8.0) + 2.8 * smoothstep(3.0, 16.0, m) + 14.5 * smoothstep(196.0, 58.0, y + hl * 16.0) * smoothstep(4.0, 26.0, m) + (hl * 3.0 + maxf(0.0, hl - 0.2) * 11.0) * smoothstep(6.0, 20.0, m)
			for t in datar:
				var d := p.distance_to(t[0])
				if d < t[1] + 10.0: e = lerpf(e, t[2], smoothstep(t[1] + 8.0, t[1] - 1.0, d + hl * 6.0))
			s[i] = maxf(e, 0.08 * minf(m, 8.0) + 0.06)
			var t := s[i] * 0.6
			if s[i] >= TIER0:
				var k := floorf((s[i] - TIER0) / TIER)
				t = TIER0 + k * TIER + (s[i] - TIER0 - k * TIER) * 0.35
			h[i] = lerpf(t, s[i] * 0.9, smoothstep(0.25, 0.5, gap.get_noise_2d(x, y)))
	_jurang()

func _jurang() -> void:
	var wob := _noise(21, 0.09, 2)
	for j in JURANG:
		var t: Array = j[0]
		for k in t.size() - 1:
			var a: Vector2 = t[k]
			var b: Vector2 = t[k + 1]
			var kotak := Rect2(a, Vector2.ZERO).expand(b).grow(8)
			for y in range(maxi(2, int(kotak.position.y)), mini(N - 2, int(kotak.end.y))):
				for x in range(maxi(2, int(kotak.position.x)), mini(N - 2, int(kotak.end.x))):
					var p := Vector2(x, y) + Vector2(wob.get_noise_2d(x, y), wob.get_noise_2d(x + 90, y)) * 3.5
					var d := p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b))
					if d > j[1] + wob.get_noise_2d(x * 1.5, y * 1.5 + 200) * 1.4: continue
					var i := y * N + x
					if s[i] > 0.0: river[i] = 1
					s[i] = -2.4
					h[i] = -2.4

## Danau aurora membeku sampai pinggir; kolam kaki gunung tetap hangat.
func _lakes() -> void:
	var wob := _noise(5, 0.07, 2)
	for spec: Array in [[DANAU, 23.0, 0.8], [PANAS + Vector2(2, -3), 7.5, 0.75]]:
		var c: Vector2 = spec[0]
		var r: float = spec[1]
		lakes.append(Vector3(c.x, c.y, r))
		for y in range(int(c.y - r * 1.5), int(c.y + r * 1.5)):
			for x in range(int(c.x - r * 1.5), int(c.x + r * 1.5)):
				var q := Vector2((x - c.x) / r, (y - c.y) / (r * spec[2])).length() + wob.get_noise_2d(x, y) * 0.35
				if q < 1.0: lake[y * N + x] = clampf(1.0 - q, 0.01, 1.0)

func _rivers() -> void:
	for i in NN:
		if river[i] or fill[i] < 0.0: water[i] = -h[i]
		elif lake[i] <= 0.0: h[i] = maxf(h[i], 0.12)
	for l in lakes:      # permukaan satu danau = tanggul terendahnya
		var beku := l.z > 10.0
		var sf := 1e9
		var x0 := int(l.x - l.z * 1.5)
		var y0 := int(l.y - l.z * 1.5)
		var n := int(l.z * 3.0)
		for y in range(y0, y0 + n):
			for x in range(x0, x0 + n):
				if lake[y * N + x] > 0.0: sf = minf(sf, h[y * N + x])
		sf -= 0.15
		for y in range(y0, y0 + n):
			for x in range(x0, x0 + n):
				var i := y * N + x
				if lake[i] <= 0.0: continue
				water[i] = 0.25 + (1.9 if beku else 0.8) * lake[i]
				h[i] = sf - water[i]
				if beku:
					W.ice[i] = 1e9      # tidak pernah habis; api tetap melubanginya
					lake[i] = 0.0       # teratai tidak tumbuh di bawah es

func _cliffs() -> void:
	super()
	for y in range(3, N - 3):
		for x in range(3, N - 3):
			var i := y * N + x
			if not river[i]: continue
			for st: int in STEP:
				if water[i + st] <= 0.0 and s[i + st] > 1.2: cliff[i + st] = 1

func _biomes() -> void:
	var warp := _noise(7, 0.03, 3)
	var wood := _noise(8, 0.022, 3)
	var patch := _noise(9, 0.06, 2)
	for y in N:
		for x in N:
			var i := y * N + x
			if water[i] > 0.0:
				ground[i] = W.G.SEABED
				continue
			var p := Vector2(x, y)
			var w := warp.get_noise_2d(x, y)
			var pt := patch.get_noise_2d(x, y)
			var g: int = W.G.SNOW
			if s[i] < 1.0: g = W.G.SAND
			elif wood.get_noise_2d(x, y) + 0.1 * smoothstep(80.0, 160.0, y) > 0.04: g = W.G.FOREST
			elif pt > 0.36: g = W.G.STONE
			if Vector2((x - GLETSER.x) / 27.0, (y - GLETSER.y) / 44.0).length() + w * 0.5 < 1.0: g = W.G.SAND if pt < 0.3 else W.G.SNOW
			if p.distance_to(DANAU) + w * 10.0 < 34.0: g = W.G.SNOW if pt < 0.25 else W.G.SAND
			if p.distance_to(KEMAH) + w * 10.0 < 18.0 or p.distance_to(PANAS) + w * 10.0 < 17.0 or p.distance_to(KEBUN) + w * 6.0 < 8.0: g = W.G.GRASS
			if p.distance_to(TAMAN) + w * 8.0 < 15.0: g = W.G.SNOW if pt < 0.28 else W.G.STONE
			if Vector2((x - ISTANA.x) / 32.0, (y - ISTANA.y - 6.0) / 27.0).length() + w * 0.3 < 1.0: g = W.G.BAMBOO
			if p.distance_to(AULA) < 15.0: g = W.G.SAND if pt > -0.1 else W.G.SNOW
			if p.distance_to(TAKHTA) + w * 5.0 < 16.0: g = W.G.SNOW if pt < 0.12 else W.G.SAND
			if cliff[i] or cliff[i + 1 if x < 255 else i] or cliff[i - 1] or (y > 0 and y < 255 and (cliff[i + N] or cliff[i - N])):
				if g in [W.G.GRASS, W.G.FOREST, W.G.BAMBOO]: g = W.G.SNOW      # bibir tebing hijau hanya milik pulau
			ground[i] = g

func _lingkar(c: Vector2, r: float, tepi := 1.0) -> void:
	var rough := _noise(10, 0.15, 1)
	for y in range(int(c.y - r - 2), int(c.y + r + 3)):
		for x in range(int(c.x - r - 2), int(c.x + r + 3)):
			if Vector2(x + 0.5 - c.x, y + 0.5 - c.y).length() < r + rough.get_noise_2d(x, y) * tepi and water[y * N + x] <= 0.0:
				cliff[y * N + x] = 0
				_pave(x, y, x, y)

func _orang(id: String, x: int, y: int) -> void:
	W.warga.append({"id": id, "pos": W.center(Vector2i(x, y))})
	keep[y * N + x] = 1

func _sect() -> void:
	_catat("kuil", "", Rect2i(108, 84, 42, 32), Vector2i(128, 98), [])      # yang pertama menentukan pelataran: harus istana, bukan desa
	# perkemahan di kaki gunung
	_lingkar(KEMAH, 7.6)
	_pave(128, 207, 143, 210)
	for t: Vector2 in [Vector2(117, 201), Vector2(115, 213), Vector2(138, 200)]: _building("b_tenda_kulit", t.x, int(t.y), 4, 2)
	_building("b_unggun", 123.5, 206, 1, 1)
	_building("b_perahu", 145.0, 208, 6, 2)
	W.gerbang = W.center(Vector2i(143, 210))
	W.spawn = W.center(Vector2i(KEMAH))
	_orang("tuan_salju", 131, 204)
	_orang("kirana", 122, 208)
	_orang("laras", 125, 209)
	_orang("bayu", 134, 210)
	# istana dan halamannya
	_pave(118, 94, 138, 101)
	_pave(126, 101, 130, 116)
	_building("b_istana", ISTANA.x, 92, 11, 5)
	for y: int in [98, 103, 108, 113, 119, 125, 131, 137]:
		for sx: int in [-1, 1]: _building("b_pilar_es", ISTANA.x + 0.5 + sx * 5, y, 1, 1)
	for q: Vector2i in [Vector2i(113, 99), Vector2i(144, 105), Vector2i(116, 106), Vector2i(141, 111), Vector2i(111, 110), Vector2i(147, 90), Vector2i(109, 92)]: _building("b_patung_es", q.x + 0.5, q.y, 1, 1)
	_building("b_k_gerbang", 129.0, 142, 6, 1, true)
	# aula peti es
	_lingkar(AULA + Vector2(0, 3), 6.0, 2.0)
	_building("b_peti_es", AULA.x + 0.5, 56, 3, 2)
	W.tempat["peti_es"] = W.center(Vector2i(128, 58))
	for q: Vector2i in [Vector2i(122, 56), Vector2i(134, 56), Vector2i(120, 62), Vector2i(136, 62)]: _building("b_pilar_es", q.x + 0.5, q.y, 1, 1)
	# takhta dan gelanggangnya
	_lingkar(TAKHTA + Vector2(0, 2), 8.5, 1.5)
	_building("b_takhta", TAKHTA.x + 0.5, 23, 5, 2)
	W.bos["permaisuri"] = W.center(Vector2i(128, 30))
	for sx: int in [-1, 1]: _building("b_pilar_es", TAKHTA.x + 0.5 + sx * 8, 25, 1, 1)
	# taman patung: barisan yang membeku saat menari, menghadap tengah
	for k in 11:
		var q := TAMAN + Vector2.from_angle(k * TAU / 11.0 + 0.4) * (10.0 if k % 2 else 7.0) * Vector2(1.0, 0.75)
		if q.distance_to(Vector2(70, 206)) > 4.5 and absf(q.y - 206) > 2.5: _building("b_patung_es", floorf(q.x) + 0.5, int(q.y), 1, 1)
	W.tempat["taman_patung"] = W.center(Vector2i(TAMAN + Vector2(0, 1)))
	_building("b_kapal_beku", 58.0, 119, 8, 3)
	W.tempat["kapal_beku"] = W.center(Vector2i(59, 122))
	W.tempat["mata_air_panas"] = W.center(Vector2i(PANAS + Vector2(-6, 4)))
	W.tempat["danau_aurora"] = W.center(Vector2i(193, 108))
	_building("b_unggun", 196.5, 107, 1, 1)
	for l: Vector2i in [Vector2i(121, 202), Vector2i(134, 202), Vector2i(119, 208), Vector2i(136, 212), Vector2i(119, 97), Vector2i(137, 97), Vector2i(124, 60), Vector2i(132, 60), Vector2i(121, 27), Vector2i(136, 27), Vector2i(190, 107), Vector2i(218, 98), Vector2i(226, 102), Vector2i(162, 66), Vector2i(173, 66), Vector2i(97, 86), Vector2i(227, 147)]:
		_lantern(l.y * N + l.x)

	_dusun(Vector2i(DUSUN))
	_sudut()
	for p: Vector2 in W.tempat.values() + W.warga.map(func(n: Dictionary) -> Vector2: return n.pos):      # tempat dan tokoh tidak boleh tertutup batu atau pohon
		var t := W.tile(p)
		for y in range(-1, 4): for x in range(-2, 3): keep[(t.y + y) * N + t.x + x] = 1
	for y in range(101, 142): for x in range(121, 137): keep[y * N + x] = 1      # pandangan lurus dari gapura ke istana

## Dusun pemotong es: rumah-rumah melingkari telaga tempat balok es digergaji, jalannya bertemu jalan raya di barat.
func _dusun(c: Vector2i) -> void:
	var k := Rect2i(c - Vector2i(17, 13), Vector2i(36, 27))
	_alas(k)
	var m := c + Vector2i(3, 2)
	_cincin(m, 8.0, 5.6, 2.6, 0.9)
	_ruas(c, [Vector2i(-22, 0), Vector2i(-5, 0)], 3.4, 1.0, ["warga", "pedagang", "anak"])
	_ruas(c, [Vector2i(3, -4), Vector2i(3, -14)], 2.6, 0.6, ["warga", "warga"])
	_ruas(c, [Vector2i(-13, 0), Vector2i(-13, 10)], 2.6, 0.5, ["warga", "anak"])
	_kolam(m, 5.6, 3.4, false, true)
	for q: Vector2i in [Vector2i(-3, -4), Vector2i(6, 4)]: _tengah("b_patung_es", m.x + q.x, m.y + q.y, true)      # balok pertama selalu dipahat untuk istana
	_lapak(c.x - 12, c.x - 5, c.y - 1)
	_lapak(c.x - 11, c.x - 5, c.y + 4)
	_pasang("b_unggun", c.x - 6, c.y + 1, true)
	_isi_kota(k.grow(-1), {"depan": ["b_k_rumah", "b_k_kedai", "b_k_rumah2", "b_k_gudang"], "timur": ["b_k_rumah2_y"], "rumah": ["b_k_gubuk", "b_k_rumah2", "b_k_gubuk"], "longgar": 0.12})
	_tanam(k, 26, W.O.SNOWPINE)
	for q: Vector2i in [Vector2i(-7, 0), Vector2i(7, 2), Vector2i(0, 6)]: _diam(m + q, ["warga"], Vector2(-q).normalized())
	W.tempat["dusun_es"] = W.center(c + Vector2i(-5, 0))
	_orang("bibi_ping", c.x - 8, c.y + 1)
	_catat("desa", "", k, c, [c + Vector2i(-17, 0), c + Vector2i(3, -13)])

func _sudut() -> void:
	# arsip es: catatan benua dari sebelum istana dibekukan
	_lingkar(ARSIP + Vector2(0, 3), 5.0, 1.0)
	_building("b_k_kuil", ARSIP.x, 60, 7, 4)
	for sx: int in [-1, 1]:
		for y: int in [61, 65, 69]: _building("b_pilar_es", ARSIP.x + 0.5 + sx * 7, y, 1, 1)
	W.tempat["arsip_es"] = W.center(Vector2i(ARSIP + Vector2(0, 2)))
	# menara jaga yang menghadap Storm Wall
	_building("b_k_menara", MENARA.x + 0.5, 99, 3, 2)
	_building("b_unggun", MENARA.x + 3.5, 101, 1, 1)
	W.tempat["menara_badai"] = W.center(Vector2i(MENARA + Vector2(0, 3)))
	_orang("paman_lao", int(MENARA.x) + 2, 103)
	# pantai tempat badai membuang barang benua
	_pasang("b_k_tiang_runtuh", int(PANTAI.x) - 5, int(PANTAI.y) - 2)
	_pasang("b_k_puing", int(PANTAI.x) - 4, int(PANTAI.y) + 4)
	W.tempat["pantai_puing"] = W.center(Vector2i(PANTAI))
	# kebun yang tidak ikut dibekukan
	var c := Vector2i(KEBUN)
	_kolam(c + Vector2i(-3, 1), 2.8, 2.0)
	_pasang("b_k_paviliun", c.x - 1, c.y - 3)
	W.tempat["kebun_hangat"] = W.center(c + Vector2i(1, 1))
	for z in 9:
		var q := c + Vector2i((Vector2.from_angle(z * TAU / 9.0 + 0.2) * Vector2(6.5, 5.4)).round())
		if not keep[q.y * N + q.x] and not cliff[q.y * N + q.x]: obj[q.y * N + q.x] = W.O.PEACH
	for z in 7:
		var i := (c.y + 2 + z % 3) * N + c.x + 1 + z % 4
		if not keep[i] and not cliff[i] and not obj[i]: obj[i] = W.O.FLAMEFLOWER

func _lava() -> void: pass

func _roads() -> void:
	var wob := _noise(12, 0.08, 2)
	for ruas in JALAN:
		var n := 0
		for k in ruas.size() - 1:
			var a: Vector2 = ruas[k]
			var b: Vector2 = ruas[k + 1]
			var arah := (b - a).normalized()
			var lurus := absf(arah.x) < 0.2 or absf(arah.y) < 0.15
			for z in ceili(a.distance_to(b)) + 1:
				var p := a.move_toward(b, z)
				if not lurus: p += arah.orthogonal() * wob.get_noise_2d(p.x, p.y) * 5.0 * sin(PI * z / a.distance_to(b))
				var c := Vector2i(p.round())
				for y in range(-1, 2):
					for x in range(-1, 2):
						var i := (c.y + y) * N + c.x + x
						if river[i] or (water[i] > 0.0 and lake[i] <= 0.0 and W.ice[i] <= 0.0):
							ground[i] = W.G.BRIDGE
							keep[i] = 1
						elif water[i] <= 0.0: _road_cell(i, _road)
				n += 1
				if n % 12 == 6:
					var l := Vector2i((p + arah.orthogonal() * (2.6 if n % 24 == 6 else -2.6)).round())
					if ground[l.y * N + l.x] != W.G.PATH: _lantern(l.y * N + l.x)
	for y in range(101, 142): for x in range(127, 131): _road_cell(y * N + x, _road)      # jalan raya istana lebih lebar
	for ruas in SETAPAK:
		for k in ruas.size() - 1:
			for z in ceili(ruas[k].distance_to(ruas[k + 1])) + 1:
				var c := Vector2i(ruas[k].move_toward(ruas[k + 1], z).round())
				for y in 2:
					for x in 2:
						var i := (c.y + y) * N + c.x + x
						if water[i] > 0.0 or solid[i]: continue
						var g := ground[i]
						_road_cell(i, _road)
						ground[i] = g
	for q in URAT: _shrine(Vector2i(q), _road)
	_crystal(Vector2i(KEBUN) + Vector2i(3, -2))
	for z in 5:      # landaikan jalan yang menembus tebing
		for i in _road:
			if water[i] <= 0.0 and not river[i - 1] and not river[i + 1] and not river[i - N] and not river[i + N]:
				h[i] = (h[i] * 2.0 + h[i - 1] + h[i + 1] + h[i - N] + h[i + N]) / 6.0
	for i in _road:
		for st: int in [1, -1, -N, N, 2 * N]: keep[i + st] = 1

func _trees() -> void:
	super()
	var clump := _noise(14, 0.07, 2)
	for y in range(4, N - 4):
		for x in range(4, N - 4):
			var i := y * N + x
			if keep[i] or water[i] > 0.0 or cliff[i] or solid[i]: continue
			var p := Vector2(x, y)
			if ground[i] == W.G.BAMBOO and obj[i] and (p.distance_to(ISTANA) < 17.0 or rng.randf() < 0.72): obj[i] = W.O.NONE      # halaman tempat berkelahi, bukan rumpun
			elif ground[i] == W.G.SAND and not obj[i] and s[i] > 1.5 and rng.randf() < 0.03 + maxf(0.0, clump.get_noise_2d(x, y)) * 0.2: obj[i] = W.O.DEADTREE
			elif ground[i] == W.G.GRASS and obj[i] == W.O.OAK and rng.randf() < 0.5: obj[i] = W.O.PEACH
			if obj[i] and (p.distance_to(TAKHTA) < 11.0 or p.distance_to(TAMAN) < 11.0 and obj[i] != W.O.ROCK): obj[i] = W.O.NONE

func _plants() -> void:
	super()
	for i in NN:      # satu-satunya air tenang di peta ini: jangan sampai seluruh jatah teratai menumpuk di sana
		if obj[i] == W.O.LOTUS and rng.randf() < 0.7: obj[i] = W.O.NONE

func _places() -> void:
	var cells := _shuffled()
	for want: Array in [[W.G.GRASS, 10.0, 26.0], [W.G.FOREST, 40.0, 90.0], [W.G.SNOW, 60.0, 160.0], [W.G.SAND, 60.0, 160.0], [W.G.BAMBOO, 80.0, 130.0]]:
		for i in cells:
			if ground[i] != want[0] or not _free(i): continue
			var p := Vector2(i & 255, i >> 8)
			var d := p.distance_to(KEMAH)
			if d < want[1] or d > want[2] or p.distance_to(TAKHTA) < 14.0: continue
			if crystals.any(func(t: Vector2i) -> bool: return Vector2(t).distance_to(p) < 24.0): continue
			_crystal(Vector2i(p))
			reach[i] = 0
			break
	var sisa := 14      # bunga api hanya tumbuh di sekitar kolam hangat
	for i in cells:
		if sisa > 0 and ground[i] == W.G.GRASS and _free(i) and Vector2(i & 255, i >> 8).distance_to(PANAS) < 17.0:
			obj[i] = W.O.FLAMEFLOWER
			sisa -= 1
