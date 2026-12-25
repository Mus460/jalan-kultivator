extends "res://world/situs.gd"
## Morning Dew Isle. Bentuk pulau, gunung salju, dan gunung apinya dari world_gen.gd; di sini halaman sekte yang bobrok, jalan timur lewat rumpun bambu
## ke desa nelayan, suar tua di tanjung yang kelihatan dari jauh, dermaga yang menghadap Storm Wall, dan lima sudut tersembunyi.
const DESA := Vector2i(204, 133)
const SUAR := Vector2i(214, 107)
## Petak tengah-bawah tapak bangunan rintis.
const RINTIS := {"dapur": Vector2i(107, 126), "kebun": Vector2i(150, 126), "bale": Vector2i(109, 139), "gerbang": Vector2i(121, 143)}
## Tembok sekte: petak kirinya. Roboh sampai pagar selesai diperbaiki; tapaknya sama, jadi jalannya tidak berubah.
const TEMBOK := [[115, 143], [109, 145], [131, 143], [141, 143], [146, 141], [151, 139], [109, 116], [104, 119], [145, 116], [150, 118], [118, 113], [136, 113]]
const TEMBOK_Y := [[102, 125], [102, 141], [155, 130], [155, 143]]
var tepi := 0      # petak air pertama di ujung timur jalan desa
var rahasia: Array[Vector2i] = []

func generate(seed_value: int) -> void:
	jl.resize(NN)
	telaga = [[72, 134, 12.0], [172, 78, 8.5], [184, 108, 6.5], [84, 186, 8.0]]
	bukan_naga = Rect2i(200, 84, 56, 100)
	super(seed_value)

func _tap(art: String) -> Vector2i: return Vector2i(4, 2) if art == "b_tenda_kulit" else super(art)

## Pesisir timur dibentuk khusus: tanah desa yang rata, lembah kecil mengelilinginya supaya sungai lewat di luar desa, dan tanjung bertebing di utaranya.
func _shape() -> void:
	super()
	var riak := _noise(21, 0.09, 2)
	for y in range(80, 180):
		for x in range(172, N - 2):
			var w := smoothstep(172.0, 184.0, x) * smoothstep(82.0, 98.0, y) * smoothstep(178.0, 160.0, y)
			if w <= 0.0: continue
			var i := y * N + x
			var r := riak.get_noise_2d(x, y)
			var m := 222.0 + r * 4.0 + 8.0 * exp(-pow((y - SUAR.y) / 9.0, 2.0)) - 5.0 * exp(-pow((y - DESA.y) / 11.0, 2.0)) - x      # petak dari pantai
			var e := maxf(-7.0, m * 0.34)
			if m >= 0.0:
				e = 0.08 * minf(m, 8.0) + 1.5 * smoothstep(4.0, 12.0, m) + 0.06
				var q := Vector2((x - DESA.x) / 20.0, (y - DESA.y) / 16.0).length()
				e = lerpf(e, minf(e, 0.7), smoothstep(1.0, 1.12, q) * smoothstep(1.6, 1.4, q))
				e = maxf(e, 7.4 * smoothstep(13.0, 5.0, Vector2(x, y).distance_to(SUAR) + r * 4.0))
			s[i] = lerpf(s[i], e, w)
			h[i] = s[i] if s[i] < 0.0 else s[i] * 0.6 if s[i] < TIER0 else TIER0 + (s[i] - TIER0) * 0.35
	for y in N:      # tempat Storm Wall berdiri selalu laut: di sebagian benih ada tanjung yang menjorok sampai ke dalam badai
		for x in range(222, N):
			var i := y * N + x
			var e := maxf(-7.0, (231.0 + riak.get_noise_2d(x, y) * 4.0 - x) * 0.34)
			if s[i] > e:
				s[i] = e
				h[i] = minf(h[i], e)

func _biomes() -> void:
	super()
	for y in range(DESA.y - 17, DESA.y + 18):
		for x in range(DESA.x - 19, N - 20):
			var i := y * N + x
			if water[i] <= 0.0: ground[i] = W.G.SAND if s[i] < 1.3 else W.G.GRASS
	for y in range(SUAR.y - 9, SUAR.y + 10):
		for x in range(SUAR.x - 10, SUAR.x + 14):
			if water[y * N + x] <= 0.0 and s[y * N + x] > 1.5: ground[y * N + x] = W.G.GRASS

func _sect() -> void:
	super()
	W.situs.append({"jenis": "sekte", "faksi": "", "kotak": Rect2(102 * 16, 110 * 16, 56 * 16, 38 * 16), "pusat": W.spawn, "gerbang": []})
	_pave(105, 127, 121, 128); _pave(136, 127, 152, 128)      # ke dapur dan kebun
	_pave(107, 140, 117, 141); _pave(119, 144, 129, 145)      # ke bale dan gerbang
	for id: String in RINTIS:
		var t: Vector2i = RINTIS[id]
		W.tempat["rintis_" + id] = W.center(t)
		for y in range(t.y - 3, t.y + 1):
			for x in range(t.x - 2, t.x + 3):
				var i := y * N + x
				keep[i] = 1
				cliff[i] = 0
				solid[i] = 1      # sampai _publish: jalan, lentera, dan tanaman tidak masuk ke tapak
	var utuh := "" if GS.syarat("sesudah:pagar") else "_runtuh"
	for t: Array in TEMBOK: if _kering(Rect2i(t[0], t[1], 4, 1)): _building("b_k_tembok" + utuh, t[0] + 2.0, t[1], 4, 1)
	for t: Array in TEMBOK_Y: if _kering(Rect2i(t[0], t[1] - 3, 1, 4)): _building("b_k_tembok%s_y" % utuh if utuh else "b_k_tembok_y", t[0] + 0.5, t[1], 1, 4)
	if utuh: for t: Array in [["b_k_tiang_runtuh", 135, 126], ["b_k_puing", 147, 136], ["b_k_tiang_runtuh", 111, 144], ["b_k_puing", 121, 113]]: _pasang(t[0], t[1], t[2])
	for n: Array in [["fangyu", 134, 141], ["qiaoqiao", 123, 137]]: _warga(n[0], Vector2i(n[1], n[2]))
	_desa_nelayan()

func _warga(id: String, t: Vector2i) -> void:
	W.warga.append({"id": id, "pos": W.center(t)})
	keep[t.y * N + t.x] = 1

func _kering(k: Rect2i) -> bool:
	for y in range(k.position.y, k.end.y): for x in range(k.position.x, k.end.x): if water[y * N + x] > 0.0 or ground[y * N + x] == W.G.PATH: return false
	return true

## Satu jalan dari jembatan ke ujung dermaga, urat roh di tengahnya, gubuk di kanan kiri, pantai panjang di selatan.
func _desa_nelayan() -> void:
	var c := DESA
	var k := Rect2i(c.x - 17, c.y - 13, 34, 27)
	tepi = c.x
	while water[c.y * N + tepi] <= 0.0 and tepi < N - 30: tepi += 1
	for y in range(k.position.y, k.end.y): for x in range(k.position.x, tepi): keep[y * N + x] = 1; cliff[y * N + x] = 0
	_jalur(c.x - 18, c.y, tepi + 17, c.y + 1)
	_bundar(c, 4.4)
	_jalur(tepi - 6, c.y - 9, tepi - 5, c.y + 11)
	_jalur(c.x - 8, c.y + 7, tepi - 5, c.y + 8)
	_jalur(c.x - 1, c.y - 9, c.x, c.y)
	_jalur(tepi + 14, c.y - 2, tepi + 17, c.y + 3)      # ujungnya melebar dan cukup jauh ke laut supaya Storm Wall masuk layar
	for t: Array in [["b_k_rumah2", c.x - 7, c.y - 5], ["b_k_gubuk", c.x + 2, c.y - 6], ["b_k_gudang", tepi - 13, c.y - 2], ["b_k_gubuk", c.x - 14, c.y - 2], ["b_k_gubuk", c.x - 15, c.y - 8],
			["b_k_gubuk", c.x - 7, c.y + 6], ["b_k_gubuk", c.x - 1, c.y + 11], ["b_k_gubuk", c.x - 15, c.y + 6], ["b_k_gubuk", c.x - 8, c.y + 12], ["b_k_sumur", c.x + 5, c.y - 2]]: _pasang(t[0], t[1], t[2])
	for x: int in [c.x + 1, c.x + 5]: _pasang("b_k_lapak2", x, c.y + 6)      # ikan pagi
	for y: int in [c.y - 3, c.y + 5]: _building("b_k_dermaga", tepi + 4.0, y, 6, 3)
	_tengah("b_unggun", tepi - 3, c.y + 10)
	if GS.syarat("misi:asap & !sesudah:seberang"):      # tiga puluh pengungsi menunggu di pasir
		for t: Array in [[tepi - 11, c.y - 9], [tepi - 12, c.y - 13], [tepi - 4, c.y - 9]]: _pasang("b_tenda_kulit", t[0], t[1])
		W.buildings.append({"art": "b_kapal", "pos": Vector2((tepi + 6) * 16.0, (c.y - 8) * 16.0)})      # kandas di buih
		_ramai([Vector2i(tepi - 6, c.y - 11), Vector2i(tepi - 6, c.y + 2)], ["warga", "anak", "warga"], "", 1.0)
	_tanam(Rect2i(k.position + Vector2i(1, 1), Vector2i(tepi - 9 - k.position.x, k.size.y - 2)), 24, W.O.OAK)
	for q: Vector2i in [Vector2i(-17, -1), Vector2i(-10, 2), Vector2i(-5, -3), Vector2i(5, 3), Vector2i(-2, 9)]: _lantern((c.y + q.y) * N + c.x + q.x)
	for t: Vector2i in [Vector2i(tepi - 7, c.y - 1), Vector2i(tepi - 7, c.y + 2)]: _lantern(t.y * N + t.x)
	W.tempat["pantai_timur"] = W.center(Vector2i(tepi - 3, c.y + 7))
	for y in range(c.y + 5, c.y + 10): for x in range(tepi - 5, tepi): if ground[y * N + x] == W.G.GRASS: ground[y * N + x] = W.G.SAND      # petinya selalu terdampar di pasir
	W.tempat["dermaga_timur"] = W.center(Vector2i(tepi + 15, c.y))
	_warga("wei", Vector2i(tepi - 4, c.y - 2))
	_ramai([Vector2i(c.x - 16, c.y), Vector2i(tepi + 14, c.y)], ["warga", "warga", "anak"], "", 0.9)
	_ramai([Vector2i(tepi - 5, c.y - 8), Vector2i(tepi - 5, c.y + 10)], ["warga"], "", 0.8)
	for t: Vector2i in [Vector2i(tepi + 16, c.y - 2), Vector2i(tepi + 16, c.y + 3)]: _diam(t, ["warga"], Vector2.RIGHT)
	for t: Vector2i in [Vector2i(c.x + 2, c.y + 7), Vector2i(c.x + 6, c.y + 7)]: _diam(t, ["warga"], Vector2.UP)
	W.situs.append({"jenis": "desa", "faksi": "", "kotak": Rect2(k.position * 16, Vector2(tepi - k.position.x, k.size.y) * 16.0), "pusat": W.center(c + Vector2i(0, 3)), "gerbang": []})

func _roads() -> void:
	# puncak utara, telaga gunung, kaki gunung api, hutan barat, danau barat; jalan timur berujung di tengah desa, cabangnya naik ke suar
	var sites: Array[Vector2i] = []
	for q: Vector2 in [Vector2(122, 60), Vector2(182, 62), Vector2(volcano.x + 2, volcano.y - 27), Vector2(74, 172), Vector2(60, 118)]:
		sites.append(_dry_near(q + Vector2(rng.randf_range(-9, 9), rng.randf_range(-5, 5)), 3))
	sites.append(_dry_near(Vector2(SUAR) + Vector2(-1, 2), 3))
	sites.append(DESA)
	_buka_jalan(146 * N + 128, sites, true)
	var t := sites[-2]
	for y in range(t.y - 6, t.y - 2): for x in range(t.x - 2, t.x + 3): obj[y * N + x] = W.O.NONE      # lentera jalan bisa berdiri di tapaknya
	_building("b_lentera_suar", t.x + 0.5, t.y - 4, 3, 2)
	W.tempat["suar"] = W.center(t + Vector2i(0, 2))
	_sudut_rahasia()

func _micro_relief() -> void:
	super()
	for t: Vector2i in RINTIS.values():      # tapak bangunan benar-benar datar
		for y in range(t.y - 3, t.y + 1): for x in range(t.x - 2, t.x + 3): h[y * N + x] = h[t.y * N + t.x]

func _publish() -> void:
	for t: Vector2i in RINTIS.values(): for y in range(t.y - 3, t.y + 1): for x in range(t.x - 2, t.x + 3): solid[y * N + x] = 0
	super()

## Lima tempat yang tidak dilewati jalan: masing-masing ada yang berdiri di sana, dan ada yang bisa diambil.
func _sudut_rahasia() -> void:
	for r: Array in [      # nama, letak, bangunan, isi, banyaknya, tanah
			["gapura_tua", Vector2(92, 92), ["b_k_gapura_runtuh", "b_k_tiang_runtuh"], W.O.ORE, 6, W.G.PATH],
			["pondok_abu", Vector2(152, 226), ["b_k_gubuk", "b_unggun"], W.O.FLAMEFLOWER, 7, W.G.SAND],
			["paviliun_salju", Vector2(150, 34), ["b_k_paviliun", "b_k_patung"], W.O.ORE, 5, W.G.SNOW],
			["lingkar_bambu", Vector2(186, 158), ["b_bambu", "b_k_sumur"], W.O.HERB, 8, W.G.BAMBOO],
			["kemah_lama", Vector2(56, 196), ["b_tenda_kulit", "b_unggun"], W.O.HERB, 7, W.G.GRASS]]:
		var t := _dry_near(r[1], 4)
		rahasia.append(t)
		W.tempat[r[0]] = W.center(t + Vector2i(0, 1))
		for y in range(-5, 6):
			for x in range(-6, 7):
				var i := (t.y + y) * N + t.x + x
				if Vector2(x / 6.0, y / 5.0).length() > 1.0 or water[i] > 0.0 or solid[i]: continue
				keep[i] = 1
				if not cliff[i] and ground[i] != W.G.PATH: ground[i] = r[5]
		_tengah(r[2][0], t.x, t.y - 2, true)
		_tengah(r[2][1], t.x + 4, t.y + 1, true)
		for z: int in r[4]:
			var q := t + Vector2i((Vector2.from_angle(z * PI / (r[4] - 1.0)) * Vector2(4.6, 3.6)).round())
			var i := q.y * N + q.x
			if not (solid[i] or obj[i] or water[i] > 0.0 or cliff[i]): obj[i] = r[3]
		if r[0] == "lingkar_bambu": for z in 26:      # pagar bambu melingkar, satu celah di selatan
			var q := t + Vector2i((Vector2.from_angle(PI * (0.6 + 1.8 * z / 25.0)) * Vector2(7.4, 6.2)).round())
			var i := q.y * N + q.x
			if not (solid[i] or obj[i] or water[i] > 0.0 or cliff[i] or ground[i] == W.G.PATH): obj[i] = W.O.BAMBOO
