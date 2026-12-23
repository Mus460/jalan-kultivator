extends "res://world/world_gen.gd"
## Penata situs benua: kota, desa, benteng, markas, tambang, kuil, reruntuhan, pelabuhan, rumah sekte pemain.
## Dipanggil gen_benua.gd saat tanah sudah diratakan. Semua ukuran dalam petak; tapak bangunan dari iso.gd, atau TAPAK bila belum digambar.
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const ISO := preload("res://logic/iso.gd")
const TAPAK := {
	"b_k_gerbang": Vector2i(6, 1), "b_k_tembok": Vector2i(4, 1), "b_k_rumah": Vector2i(5, 3), "b_k_rumah2": Vector2i(4, 3), "b_k_toko": Vector2i(5, 3), "b_k_kedai": Vector2i(5, 3),
	"b_k_lapak": Vector2i(3, 1), "b_k_lapak2": Vector2i(3, 1), "b_k_menara": Vector2i(3, 2), "b_k_kuil": Vector2i(7, 4), "b_k_istana": Vector2i(14, 6), "b_k_paviliun": Vector2i(4, 3),
	"b_k_balai": Vector2i(7, 4), "b_k_gudang": Vector2i(5, 3), "b_k_sumur": Vector2i(2, 1), "b_k_patung": Vector2i(2, 1), "b_k_dermaga": Vector2i(6, 3), "b_k_barak": Vector2i(7, 3),
	"b_k_panji": Vector2i(1, 1), "b_k_puing": Vector2i(5, 2), "b_k_tambang": Vector2i(5, 3), "b_k_gubuk": Vector2i(4, 2), "b_k_tenda": Vector2i(5, 2), "b_m_kecil": Vector2i(8, 4),
	"b_perahu": Vector2i(6, 2), "b_unta": Vector2i(3, 1), "b_tengkorak": Vector2i(9, 3), "b_langit_bola": Vector2i(5, 2), "b_langit_lonceng": Vector2i(3, 2), "b_karst_kecil": Vector2i(2, 1),
	"b_karst": Vector2i(3, 2), "b_kapal": Vector2i(9, 3), "b_puing": Vector2i(6, 2), "b_pilar": Vector2i(4, 1), "b_patung_es": Vector2i(2, 1), "b_rak_pedang": Vector2i(2, 1), "b_bambu": Vector2i(2, 1),
}
## Tata markas. tata: aksial | lingkar | air | lava | kemah. rumah = bangunan murid, hias = berpasangan di sepanjang jalan utama, keliling = mengitari halaman, isi = gedung tambahan.
const TATA := {
	"zhao": {"tata": "aksial", "rumah": ["b_k_barak"], "hias": ["b_k_panji", "b_k_patung"], "keliling": [], "isi": ["b_k_balai", "b_k_gudang"]},
	"azure": {"tata": "lingkar", "rumah": ["b_k_rumah"], "hias": ["b_pedang_0", "b_pedang_2"], "keliling": ["b_pedang_0", "b_pedang_1", "b_pedang_2", "b_pedang_3"], "isi": ["b_k_paviliun", "b_k_balai"]},
	"crimson": {"tata": "lava", "rumah": ["b_forge", "b_k_rumah"], "hias": ["b_cauldron"], "keliling": ["b_cauldron"], "isi": ["b_forge", "b_forge", "b_k_gudang"]},
	"iron": {"tata": "aksial", "rumah": ["b_forge", "b_k_barak"], "hias": ["b_rak_pedang", "b_k_patung"], "keliling": [], "isi": ["b_k_tambang", "b_k_tambang", "b_k_gudang"]},
	"ledger": {"tata": "aksial", "rumah": ["b_k_toko", "b_k_gudang"], "hias": ["b_k_panji", "b_k_lapak"], "keliling": [], "isi": ["b_k_balai", "b_k_gudang", "b_k_gudang"]},
	"beast": {"tata": "kemah", "rumah": ["b_k_gubuk", "b_k_tenda"], "hias": ["b_unggun"], "keliling": ["b_k_gubuk", "b_k_tenda", "b_unggun"], "isi": ["b_k_menara", "b_k_balai"]},
	"lotus": {"tata": "air", "rumah": ["b_k_rumah2"], "hias": ["b_k_patung"], "keliling": [], "isi": ["b_k_kuil", "b_k_paviliun", "b_k_paviliun"]},
	"nether": {"tata": "air", "rumah": ["b_k_rumah2", "b_k_gubuk"], "hias": ["b_langit_pilar", "b_langit_pilar2"], "keliling": ["b_langit_pilar", "b_langit_pilar2"], "isi": ["b_k_kuil", "b_k_menara"]},
	"thunder": {"tata": "lingkar", "rumah": ["b_k_rumah2"], "hias": ["b_langit_lonceng"], "keliling": ["b_langit_lonceng", "b_k_panji"], "isi": ["b_k_kuil", "b_pagoda", "b_pagoda"]},
	"star": {"tata": "lingkar", "rumah": ["b_k_rumah2"], "hias": ["b_k_panji"], "keliling": ["b_langit_pilar", "b_k_patung"], "isi": ["b_langit_bola", "b_k_menara", "b_k_menara"]},
	"frost": {"tata": "aksial", "rumah": ["b_k_rumah"], "hias": ["b_patung_es", "b_pilar_es"], "keliling": [], "isi": ["b_k_paviliun", "b_k_balai", "b_k_menara"]},
	"sand": {"tata": "kemah", "rumah": ["b_k_tenda"], "hias": ["b_k_panji"], "keliling": ["b_k_tenda", "b_unta", "b_k_tenda"], "isi": ["b_tengkorak", "b_k_menara", "b_k_gudang"]},
	"crow": {"tata": "lava", "rumah": ["b_k_barak", "b_k_rumah"], "hias": ["b_k_patung", "b_k_panji"], "keliling": ["b_k_panji"], "isi": ["b_k_menara", "b_k_menara", "b_k_balai"]},
	"willow": {"tata": "aksial", "rumah": ["b_k_rumah2"], "hias": ["b_k_panji"], "keliling": [], "isi": ["b_k_gerbang", "b_k_kedai"]},
	"redkite": {"tata": "lingkar", "rumah": ["b_k_rumah2"], "hias": ["b_k_panji", "b_k_panji"], "keliling": ["b_k_panji"], "isi": ["b_k_paviliun"]},
	"ninecrane": {"tata": "air", "rumah": ["b_k_gubuk"], "hias": ["b_k_panji"], "keliling": [], "isi": ["b_k_paviliun", "b_k_paviliun"]},
	"mudlotus": {"tata": "air", "rumah": ["b_k_gubuk"], "hias": ["b_bambu"], "keliling": [], "isi": ["b_k_kedai"]},
	"blackreed": {"tata": "kemah", "rumah": ["b_k_gubuk"], "hias": ["b_k_panji"], "keliling": ["b_k_gubuk", "b_k_gudang"], "isi": ["b_k_gudang", "b_k_gudang", "b_k_menara"]},
	"stonefrog": {"tata": "lingkar", "rumah": ["b_k_gubuk", "b_k_rumah2"], "hias": ["b_karst_kecil"], "keliling": ["b_karst_kecil", "b_k_patung"], "isi": ["b_k_paviliun"]},
}
## Tempat berdiri yang pantas; yang lain menurut perannya, lalu alun-alun.
const LETAK := {"zhaoheng": "istana", "lian": "istana", "kun": "istana", "fugui": "markas", "bibisun": "kedai", "gutao": "alun", "wuming": "markas", "qian7": "markas"}

var jl := PackedByteArray()       # 1 = jalan atau halaman: tidak boleh dibangun
var letak := {}                   # "alun" "pasar" "kedai" "istana" "markas" "gerbang" "dermaga" "kuil" -> Array[Vector2i]
var tujuan: Array[Vector2i] = []  # ujung jalan yang harus tersambung
var halaman: int = 1              # tanah di sela rumah
var aula := 0

func _tap(art: String) -> Vector2i:
	if ISO.B.has(art): return Vector2i((ISO.B[art][2] / 16.0).ceil()).max(Vector2i.ONE)
	return TAPAK.get(art, Vector2i(10, 5) if art.begins_with("b_m_") else {"b_forge": Vector2i(4, 3), "b_cauldron": Vector2i(2, 1), "b_pagoda": Vector2i(4, 3)}.get(art, Vector2i.ONE))

func _titik(apa: String, t: Vector2i) -> void:
	if not letak.has(apa): letak[apa] = []
	letak[apa].append(t)

func _ramai(titik: Array, siapa: Array, faksi := "", ramai := 0.6) -> void:
	var p := PackedVector2Array()
	for t: Vector2i in titik: p.append(W.center(t))
	W.keramaian.append({"jalur": p, "siapa": siapa, "ramai": ramai, "faksi": faksi})
func _diam(t: Vector2i, siapa: Array, hadap := Vector2.DOWN, faksi := "") -> void:
	W.keramaian.append({"titik": W.center(t), "siapa": siapa, "hadap": hadap, "faksi": faksi})

## Petak x0..x1, y0..y1 jadi jalan; di atas air jadi titian.
func _jalur(x0: int, y0: int, x1: int, y1: int) -> void:
	for y in range(maxi(y0, 2), mini(y1, N - 3) + 1):
		for x in range(maxi(x0, 2), mini(x1, N - 3) + 1): _ubin(y * N + x)

func _ubin(i: int) -> void:
	if solid[i]: return
	jl[i] = 1
	keep[i] = 1
	cliff[i] = 0
	obj[i] = W.O.NONE
	if water[i] > 0.0:
		ground[i] = W.G.BRIDGE
		river[i] = 1      # jalan boleh lewat titian ini
	else: ground[i] = W.G.PATH

func _bundar(c: Vector2i, r: float) -> void:
	for y in range(-ceili(r), ceili(r) + 1):
		for x in range(-ceili(r), ceili(r) + 1):
			if x * x + y * y <= r * r + 1.0: _ubin((c.y + y) * N + c.x + x)

## Bangunan dengan pojok kiri bawah tapak di (x, y). false bila tempatnya terpakai.
func _pasang(art: String, x: int, y: int, di_jalan := false) -> bool:
	var t := _tap(art)
	if x < 7 or y - t.y < 7 or x + t.x > N - 8 or y > N - 9: return false
	for yy in range(y - t.y + 1, y + 1):
		for xx in range(x, x + t.x):
			var i := yy * N + xx
			if solid[i] or water[i] > 0.0 or ground[i] == W.G.LAVA or (jl[i] and not di_jalan) or obj[i] == W.O.LANTERN: return false
	for yy in range(y - t.y, y + 2): for xx in range(x - 1, x + t.x + 1): obj[yy * N + xx] = W.O.NONE
	_building(art, x + t.x * 0.5, y, t.x, t.y)
	return true

func _tengah(art: String, cx: int, y: int, di_jalan := false) -> bool: return _pasang(art, cx - _tap(art).x / 2, y, di_jalan)

## Isi kotak dengan deretan bangunan: tiap deret menghadap gangnya di selatan. isi = pilihan gambar, isi_depan = khusus deret yang menghadap jalan besar.
func _deret(k: Rect2i, y: int, isi: Array, longgar: float) -> int:
	var n := 0
	var x := k.position.x
	while x < k.end.x:
		var art: String = isi[rng.randi() % isi.size()]
		var t := _tap(art)
		if x + t.x <= k.end.x and rng.randf() > longgar and _pasang(art, x, y):
			n += 1
			if rng.randf() < 0.3 and x + t.x < k.end.x: _lantern((y + 1) * N + x + t.x)
			x += t.x + 1 + int(rng.randf() < 0.3)
		else: x += 1 + int(rng.randf() < longgar) * 4
	return n

## Tanah permukiman: rata, tanpa tebing, tidak ditumbuhi pohon liar.
func _alas(k: Rect2i) -> void:
	for y in range(k.position.y, k.end.y):
		for x in range(k.position.x, k.end.x):
			var i := y * N + x
			keep[i] = 1
			cliff[i] = 0
			if water[i] <= 0.0 and ground[i] != W.G.LAVA: ground[i] = halaman

func _tanam(k: Rect2i, n: int, o: int) -> void:
	for z in n:
		var i := rng.randi_range(k.position.y, k.end.y - 1) * N + rng.randi_range(k.position.x, k.end.x - 1)
		if solid[i] or jl[i] or water[i] > 0.0 or cliff[i] or obj[i] or ground[i] == W.G.LAVA: continue
		var sempit := 0
		for st: int in STEP: sempit += int(solid[i + st] or obj[i + st] != 0)
		if sempit == 0: obj[i] = o

## Tembok keliling dengan celah gerbang. pintu: sisi -> petak tengahnya.
func _tembok(k: Rect2i, pintu: Dictionary) -> Array:
	var gerbang := []
	var x1 := k.end.x - 1
	var y1 := k.end.y - 1
	for y in range(k.position.y - 4, k.end.y + 4):      # kaki tembok bersih dari pohon
		for x in range(k.position.x - 4, k.end.x + 4): keep[y * N + x] = 1
	var lebar := _tap("b_k_tembok").x
	for sisi: String in ["utara", "selatan"]:
		var y := k.position.y if sisi == "utara" else y1
		var gx: int = pintu.get(sisi, -99)
		var g := _tap("b_k_gerbang")
		if gx > 0:
			_building("b_k_gerbang", gx, y, g.x, g.y, true)
			for x in range(gx - g.x / 2 + 1, gx - g.x / 2 + g.x - 1): for yy in range(y - 1, y + 2): _ubin(yy * N + x)
			gerbang.append(Vector2i(gx, y + (-2 if sisi == "utara" else 2)))
		var x := k.position.x
		while x <= x1:
			if gx > 0 and x + lebar > gx - g.x / 2 and x < gx + (g.x + 1) / 2:
				for z in range(x, gx - g.x / 2): solid[y * N + z] = 1
				x = gx + (g.x + 1) / 2
				continue
			var w := mini(lebar, x1 + 1 - x)
			if w == lebar: _building("b_k_tembok", x + w * 0.5, y, w, 1)
			else: for z in w: solid[y * N + x + z] = 1
			x += w
	# sisi barat dan timur: tanggul batu setebal dua petak yang digambar shader tebing
	for sisi: String in ["barat", "timur"]:
		var x := k.position.x if sisi == "barat" else x1
		var gy: int = pintu.get(sisi, -99)
		if gy > 0: gerbang.append(Vector2i(x + (-2 if sisi == "barat" else 2), gy))
		for y in range(k.position.y + 1, y1):
			if gy > 0 and y >= gy - 2 and y <= gy + 3: continue
			for xx: int in [x, x + (1 if sisi == "barat" else -1)]:
				var i := y * N + xx
				if solid[i]: continue
				solid[i] = 1
				cliff[i] = 1
				ground[i] = W.G.STONE
				h[i] += 3.0
		if gy > 0: for yy: int in [gy - 3, gy + 5]: _menara(x, yy)
	for q: Vector2i in [Vector2i(k.position.x, k.position.y + 1), Vector2i(x1, k.position.y + 1), Vector2i(k.position.x, y1), Vector2i(x1, y1)]: _menara(q.x, q.y)
	return gerbang

## Menara di garis tembok: boleh menindih petak tembok.
func _menara(x: int, y: int) -> void:
	var t := _tap("b_k_menara")
	_building("b_k_menara", x + 0.5 + 0.5 * (t.x % 2 - 1), y, t.x, t.y)

func _catat(jenis: String, faksi: String, k: Rect2i, pusat: Vector2i, gerbang: Array) -> void:
	var g: Array[Vector2] = []
	for t: Vector2i in gerbang: g.append(W.center(t))
	W.situs.append({"jenis": jenis, "faksi": faksi, "kotak": Rect2(k.position * 16, k.size * 16), "pusat": W.center(pusat), "gerbang": g})
	tujuan.append(pusat)

# ---------- kota ----------
func _kota(t: Dictionary) -> void:
	var c: Vector2i = t.c
	var besar: bool = t.jenis == "ibukota"
	var tenda: bool = t.get("tenda", false)
	var k := Rect2i(c - Vector2i(t.hw, t.hh), Vector2i(t.hw * 2, t.hh * 2))
	var x1 := k.end.x - 1
	var y1 := k.end.y - 1
	_alas(k)
	var atas := k.position.y + (31 if besar else 1)      # istana memakai bagian utara
	_jalur(k.position.x - 3, c.y - 1, x1 + 3, c.y + 2)
	_jalur(c.x - 2, atas, c.x + 1, y1 + 3)
	if not besar: _jalur(c.x - 2, k.position.y - 3, c.x + 1, atas)
	_bundar(c, 7.5 if besar else 6.5)
	for x: int in range(18, t.hw - 4, 18): for sx: int in [-1, 1]: _jalur(c.x + sx * x, k.position.y + 2 if absi(x) > 26 or not besar else atas, c.x + sx * x + 1, y1 - 2)
	# pasar: halaman batu berlapak, di timur alun-alun; ibu kota punya satu lagi di barat
	for sx: int in ([1, -1] if besar else [1]):
		var px := c.x + 9 if sx > 0 else c.x - 27
		_jalur(px, c.y - 8, px + 17, c.y + 8)
		for y: int in [c.y - 6, c.y - 3, c.y + 5, c.y + 8]:
			for x in range(px + 1, px + 16, _tap("b_k_lapak").x + 2):
				if rng.randf() < 0.9 and _pasang("b_k_lapak" if rng.randf() < 0.55 else "b_k_lapak2", x, y, true):
					_titik("pasar", Vector2i(x + 1, y + 1))
					if rng.randf() < 0.5: _diam(Vector2i(x + 1, y + 1), ["warga", "pedagang", "bangsawan"], Vector2.UP)
		_ramai([Vector2i(px, c.y - 1), Vector2i(px + 9, c.y - 5), Vector2i(px + 17, c.y + 1), Vector2i(px + 9, c.y + 6)], ["warga", "warga", "pedagang", "anak"], "", 1.0)
	if besar: _istana(c.x, k.position.y + 2, t)
	elif t.get("markas", "") != "":
		var m: String = "b_m_" + t.markas
		var d := _tap(m)
		_jalur(c.x - 8, c.y - 12, c.x + 7, c.y - 7)
		if _tengah(m, c.x, c.y - 12, true): _titik("markas", Vector2i(c.x + 1, c.y - 11)); aula = c.y - 12
		for y in range(k.position.y, c.y - 12 - d.y): for x in range(c.x - 2, c.x + 2): if ground[y * N + x] == W.G.PATH: jl[y * N + x] = 1
		for sx: int in [-1, 1]: _pasang("b_k_panji", c.x + sx * 7, c.y - 9, true)
		# jalan utara memutari gedung
		_jalur(c.x + d.x / 2 + 1, c.y - 14 - d.y, c.x + d.x / 2 + 2, c.y - 8)
		_jalur(c.x - 2, c.y - 14 - d.y, c.x + d.x / 2 + 2, c.y - 13 - d.y)
		W.tempat["markas_" + t.markas] = W.center(Vector2i(c.x, c.y - 10))
	else:
		_tengah("b_k_patung", c.x, c.y - 5, true)
		if _pasang("b_k_balai", c.x - 4 - _tap("b_k_balai").x, c.y - 3): _titik("balai", Vector2i(c.x - 6, c.y - 2))
	_titik("kedai", Vector2i(c.x - 9, c.y))
	for q: Vector2i in [Vector2i(-3, 3), Vector2i(3, 3), Vector2i(-4, -2), Vector2i(4, -3), Vector2i(0, 5), Vector2i(-5, 1), Vector2i(5, 1)]: _titik("alun", c + q)
	# rumah: deret rapat, yang menghadap jalan besar jadi toko
	var rumah: Array = ["b_k_tenda", "b_k_tenda", "b_k_gubuk"] if tenda else ["b_k_rumah", "b_k_rumah", "b_k_rumah2", "b_k_rumah2"] + (["b_k_paviliun"] if besar else ["b_k_gubuk"])
	var depan: Array = ["b_k_toko", "b_k_kedai", "b_k_toko", rumah[0]]
	var baris: Array[int] = []
	var y := c.y - 2
	while y - 4 > k.position.y: baris.append(y); y -= 7
	y = c.y + 7
	while y < y1 - 1: baris.append(y); y += 7
	for b in baris:
		var dalam := k.grow_individual(-3, 0, -3, 0)
		if besar and b < atas + 4:      # kiri dan kanan istana
			for r: Rect2i in [Rect2i(dalam.position.x, 0, c.x - 21 - dalam.position.x, 1), Rect2i(c.x + 21, 0, dalam.end.x - c.x - 21, 1)]: _gang(r, b); _deret(r, b, ["b_k_rumah", "b_k_paviliun", "b_k_rumah2"], 0.12)
			continue
		if b != c.y - 2 and b + 2 < y1: _gang(dalam, b)
		_deret(dalam, b, depan if b in [c.y - 2, c.y + 7] else rumah + (["b_k_gudang", "b_k_barak"] if absi(b - c.y) > t.hh - 12 else []), 0.06 if not tenda else 0.2)
	_pasang("b_k_sumur", c.x - 6, c.y + 6, true)
	_tanam(k.grow(-3), t.hw * 2, W.O.PEACH if halaman in [W.G.GRASS, W.G.FOREST] else (W.O.PINE if halaman != W.G.SNOW else W.O.SNOWPINE))
	for x in range(k.position.x + 5, x1 - 3, 9): for yy: int in [c.y - 2, c.y + 3]: if not jl[yy * N + x]: _lantern(yy * N + x)
	for z in range(k.position.y + 6, y1 - 3, 9): for xx: int in [c.x - 3, c.x + 2]: if not jl[z * N + xx]: _lantern(z * N + xx)
	var gerbang: Array = [Vector2i(k.position.x - 2, c.y), Vector2i(x1 + 2, c.y), Vector2i(c.x, k.position.y - 2), Vector2i(c.x, y1 + 2)]
	if not tenda:
		var pintu := {"barat": c.y, "timur": c.y, "selatan": c.x}
		if not besar: pintu["utara"] = c.x
		gerbang = _tembok(k, pintu)
	for g: Vector2i in gerbang:
		_titik("gerbang", g)
		_diam(g + (Vector2i(0, 2) if absi(g.x - c.x) > absi(g.y - c.y) else Vector2i(2, 0)), ["prajurit"], Vector2(g - c).normalized(), t.get("faksi", ""))
		_ramai([g, c + Vector2i(clampi(g.x - c.x, -6, 6), clampi(g.y - c.y, -6, 6))], ["warga", "pedagang", "warga", "murid"], "", 0.9)
	for sx: int in [-1, 1]: _ramai([Vector2i(c.x + sx * 18, atas + 3), Vector2i(c.x + sx * 18, y1 - 4)], ["warga", "anak", "bangsawan"])
	_ramai([Vector2i(k.position.x + 3, c.y), Vector2i(x1 - 3, c.y)], ["warga", "bangsawan", "pedagang"], "", 1.0)
	_catat(t.jenis, t.get("faksi", ""), k, c, gerbang)

## Gang dua petak di selatan deret berdasar y.
func _gang(k: Rect2i, y: int) -> void:
	for yy: int in [y + 1, y + 2]: for x in range(k.position.x, k.end.x): _ubin(yy * N + x)

## Istana Zhaojing: tiga halaman berurutan ke utara, dikelilingi tembok dalam.
func _istana(cx: int, y0: int, t: Dictionary) -> void:
	var k := Rect2i(cx - 19, y0, 38, 28)
	_jalur(k.position.x + 1, y0 + 1, k.end.x - 2, k.end.y - 2)
	_jalur(cx - 2, k.end.y - 2, cx + 1, k.end.y + 2)
	_tengah("b_k_istana", cx, y0 + 8, true)
	_tengah("b_m_zhao", cx, y0 + 18, true)
	for sx: int in [-1, 1]:
		_tengah("b_k_balai", cx + sx * 13, y0 + 12, true)
		_tengah("b_k_paviliun", cx + sx * 14, y0 + 21, true)
		_tengah("b_k_patung", cx + sx * 5, y0 + 22, true)
		for y: int in [y0 + 20, y0 + 24]: _pasang("b_k_panji", cx + sx * 8, y, true)
		_diam(Vector2i(cx + sx * 4, y0 + 25), ["prajurit"], Vector2.DOWN, "zhao")
		_ramai([Vector2i(cx + sx * 10, y0 + 15), Vector2i(cx + sx * 10, y0 + 25)], ["bangsawan", "prajurit"], "zhao")
	for q: Vector2i in [Vector2i(-2, 10), Vector2i(2, 10), Vector2i(5, 11), Vector2i(-5, 11)]: _titik("istana", Vector2i(cx, y0) + q)
	_titik("markas", Vector2i(cx + 2, y0 + 20))
	_tembok(k, {"selatan": cx})
	W.tempat["istana"] = W.center(Vector2i(cx, y0 + 20))
	W.tempat["markas_zhao"] = W.tempat.istana

# ---------- pelabuhan ----------
func _pelabuhan(t: Dictionary) -> void:
	var c: Vector2i = t.c
	var k := Rect2i(c - Vector2i(t.hw, t.hh), Vector2i(t.hw * 2, t.hh * 2))
	_alas(k)
	var tepi := c.x      # garis air di timur
	while tepi < N - 20 and water[c.y * N + tepi] <= 0.0: tepi += 1
	_jalur(k.position.x - 2, c.y - 1, tepi - 1, c.y + 2)
	_bundar(c, 6.0)
	_jalur(tepi - 5, k.position.y + 2, tepi - 2, k.end.y - 3)      # dermaga panjang menyusur pantai
	for y: int in [c.y - 14, c.y, c.y + 14]:
		_jalur(tepi - 2, y, tepi + 9, y + 1)
	_jalur(c.x - 1, k.position.y - 2, c.x + 1, k.end.y + 1)
	if not _pasang("b_perahu", tepi - 5, c.y - 3, true): _building("b_perahu", tepi - 2.0, c.y - 4, 6, 2)
	_jalur(tepi - 6, c.y - 2, tepi - 1, c.y - 1)
	W.gerbang = W.center(Vector2i(tepi - 4, c.y - 1))
	_titik("dermaga", Vector2i(tepi - 6, c.y + 2))
	for y: int in [c.y - 15, c.y + 13]:
		var d := _tap("b_k_dermaga")
		_building("b_k_dermaga", tepi + 4.0 + d.x * 0.5, y, d.x, d.y)
		W.buildings.append({"art": "b_kapal", "pos": Vector2((tepi + 9) * 16.0, (y + 8) * 16.0)})
	for x: int in [c.x + 8, c.x + 13]: for y: int in [c.y - 4, c.y + 5]: if _pasang("b_k_lapak" if y < c.y else "b_k_lapak2", x, y, true): _titik("pasar", Vector2i(x + 1, y + 1))
	if _pasang("b_k_kedai", c.x - 9, c.y - 2): _titik("kedai", Vector2i(c.x - 6, c.y - 1))
	_pasang("b_k_menara", tepi - 9, k.position.y + 5)
	for b: int in [c.y - 2, c.y - 9, c.y - 16, c.y + 7, c.y + 14, c.y + 21]:
		if b - 4 < k.position.y or b > k.end.y - 2: continue
		var r := Rect2i(k.position.x + 2, 0, tepi - 7 - k.position.x, 1)
		if b != c.y - 2: _gang(r, b)
		_deret(r, b, ["b_k_gudang", "b_k_rumah", "b_k_rumah2", "b_k_toko"] if b in [c.y - 2, c.y + 7] else ["b_k_rumah", "b_k_rumah2", "b_k_gubuk", "b_k_gudang"], 0.12)
	for q: Vector2i in [Vector2i(-3, 3), Vector2i(3, 3), Vector2i(-4, 0), Vector2i(4, -2)]: _titik("alun", c + q)
	for y in range(k.position.y + 4, k.end.y - 4, 7): _lantern(y * N + tepi - 6) if not jl[y * N + tepi - 6] else _lantern(y * N + tepi - 1)
	_ramai([Vector2i(tepi - 4, k.position.y + 4), Vector2i(tepi - 4, k.end.y - 5)], ["pedagang", "warga", "warga"], "", 1.0)
	_ramai([Vector2i(k.position.x, c.y), Vector2i(tepi - 6, c.y)], ["warga", "pedagang", "anak"], "", 0.9)
	_ramai([Vector2i(c.x, k.position.y), Vector2i(c.x, k.end.y - 2)], ["warga", "murid"])
	W.tempat["dermaga"] = W.center(Vector2i(tepi - 4, c.y + 1))
	_catat("pelabuhan", "", k, c, [Vector2i(k.position.x - 2, c.y), Vector2i(c.x, k.position.y - 2), Vector2i(c.x, k.end.y + 1)])

# ---------- desa ----------
func _desa(t: Dictionary) -> void:
	var c: Vector2i = t.c
	var k := Rect2i(c - Vector2i(t.hw, t.hh), Vector2i(t.hw * 2, t.hh * 2))
	var b: String = t.bioma
	_alas(k)
	_jalur(k.position.x, c.y, k.end.x - 1, c.y + 1)
	_jalur(c.x - 1, k.position.y, c.x, k.end.y - 1)
	_bundar(c, 3.6)
	_pasang("b_k_sumur", c.x + 2, c.y - 1, true)
	for x: int in [c.x - 7, c.x + 6]: if _pasang("b_k_lapak" if x < c.x else "b_k_lapak2", x, c.y + 3): _titik("pasar", Vector2i(x + 1, c.y + 4)); _ubin((c.y + 4) * N + x + 1)
	var rumah: Array = {"pasir": ["b_k_tenda", "b_k_gubuk"], "rimba": ["b_k_gubuk", "b_k_gubuk", "b_k_rumah2"], "api": ["b_k_rumah2", "b_k_gubuk"]}.get(b, ["b_k_rumah2", "b_k_gubuk", "b_k_rumah"])
	_pasang("b_k_gudang", c.x - 3 - _tap("b_k_gudang").x, c.y - 2)
	for y: int in [c.y - 2, c.y - 9, c.y + 8, c.y + 15]:
		if y - 4 < k.position.y or y >= k.end.y - 1: continue
		_deret(k.grow_individual(-1, 0, -1, 0), y, rumah, 0.3)
	for q: Vector2i in [Vector2i(-2, 2), Vector2i(2, 3), Vector2i(-3, -1), Vector2i(3, 1)]: _titik("alun", c + q)
	_titik("kedai", c + Vector2i(-2, -2))
	if b in ["padang", "awan", "bambu", "bintang", "rimba"]:      # sawah berpetak di luar desa
		for sx: int in [-1, 1]:
			for z in 4: _sawah(Rect2i(c.x + sx * (t.hw + 6) - 4, c.y - 13 + z * 7, 9, 5))
	_tanam(k, 16, {"salju": W.O.SNOWPINE, "api": W.O.DEADTREE, "pasir": W.O.PINE}.get(b, W.O.PEACH))
	for q: Vector2i in [Vector2i(-5, -1), Vector2i(6, 2), Vector2i(-11, 2), Vector2i(11, -1), Vector2i(1, 9), Vector2i(-2, -9)]: if not jl[(c.y + q.y) * N + c.x + q.x]: _lantern((c.y + q.y) * N + c.x + q.x)
	_ramai([Vector2i(k.position.x + 1, c.y), Vector2i(k.end.x - 2, c.y)], ["warga", "anak", "warga"], "", 0.7)
	_ramai([Vector2i(c.x, k.position.y + 1), Vector2i(c.x, k.end.y - 2)], ["warga", "pedagang"], "", 0.4)
	_catat("desa", "", k, c, [Vector2i(k.position.x, c.y), Vector2i(k.end.x - 1, c.y), Vector2i(c.x, k.position.y), Vector2i(c.x, k.end.y - 1)])

func _sawah(k: Rect2i) -> void:
	for y in range(k.position.y - 1, k.end.y + 1):
		for x in range(k.position.x - 1, k.end.x + 1):
			var i := y * N + x
			if water[i] > 0.0 or solid[i] or jl[i] or cliff[i] or obj[i] or absf(h[i] - h[k.get_center().y * N + k.get_center().x]) > 0.5: return
	var muka := 99.0
	for y in range(k.position.y - 1, k.end.y + 1): for x in range(k.position.x - 1, k.end.x + 1): muka = minf(muka, h[y * N + x])
	for y in range(k.position.y - 1, k.end.y + 1):
		for x in range(k.position.x - 1, k.end.x + 1):
			var i := y * N + x
			keep[i] = 1
			if not k.has_point(Vector2i(x, y)): continue
			water[i] = 0.14
			h[i] = muka - 0.3
			ground[i] = W.G.SEABED
			lake[i] = 0.05

## Kolam atau parit di dalam situs, di tanah yang sudah rata.
func _kolam(c: Vector2i, rx: float, ry: float, lava := false) -> void:
	var muka := h[c.y * N + c.x] - 0.16
	for y in range(c.y - ceili(ry), c.y + ceili(ry) + 1):
		for x in range(c.x - ceili(rx), c.x + ceili(rx) + 1):
			var q := Vector2((x - c.x) / rx, (y - c.y) / ry).length()
			var i := y * N + x
			if q > 1.0 or jl[i] or solid[i] or river[i]: continue
			obj[i] = W.O.NONE
			keep[i] = 1
			if lava: ground[i] = W.G.LAVA; continue
			if water[i] > 0.0: continue
			water[i] = 0.15 + 1.1 * (1.0 - q)
			h[i] = muka - water[i]
			lake[i] = clampf(1.0 - q, 0.02, 1.0)
			ground[i] = W.G.SEABED

# ---------- benteng ----------
func _benteng(t: Dictionary) -> void:
	var c: Vector2i = t.c
	var k := Rect2i(c - Vector2i(t.hw, t.hh), Vector2i(t.hw * 2, t.hh * 2))
	_alas(k)
	_jalur(k.position.x - 2, c.y - 1, k.end.x + 1, c.y + 2)
	_jalur(c.x - 2, c.y - 6, c.x + 1, k.end.y + 1)
	_jalur(c.x - 9, c.y - 5, c.x + 8, c.y + 6)
	if _tengah("b_k_balai", c.x, c.y - 7, true): _titik("balai", Vector2i(c.x + 2, c.y - 6))
	for sx: int in [-1, 1]:
		_pasang("b_k_panji", c.x + sx * 6, c.y - 6, true)
		_ramai([Vector2i(c.x + sx * 11, c.y - 9), Vector2i(c.x + sx * 11, c.y + 9)], ["prajurit"], t.get("faksi", ""), 0.8)
	for y: int in [c.y - 3, c.y - 10, c.y + 7, c.y + 14]:
		if y - 3 <= k.position.y or y >= k.end.y - 2: continue
		_deret(k.grow_individual(-3, 0, -3, 0), y, ["b_k_barak", "b_k_barak", "b_k_gudang"], 0.12)
	for y in 3: for x in 5: _diam(Vector2i(c.x - 6 + x * 3, c.y + 3 + y) if y != 1 else Vector2i(c.x - 5 + x * 3, c.y + 4), ["prajurit"], Vector2.UP, t.get("faksi", ""))
	for q: Vector2i in [Vector2i(-3, -3), Vector2i(3, -3), Vector2i(0, 5)]: _titik("alun", c + q)
	var g := _tembok(k, {"barat": c.y, "timur": c.y, "selatan": c.x})
	for v: Vector2i in g: _titik("gerbang", v)
	_catat("benteng", t.get("faksi", ""), k, c, g)

# ---------- markas ----------
func _markas(t: Dictionary) -> void:
	var c: Vector2i = t.c
	var f: String = t.faksi_situs
	var kecil: bool = t.kecil
	var T: Dictionary = TATA[f]
	var art := "b_m_kecil" if kecil else "b_m_" + f
	var k := Rect2i(c - Vector2i(t.hw, t.hh), Vector2i(t.hw * 2, t.hh * 2))
	var y1 := k.end.y - 1
	var d := _tap(art)
	_alas(k)
	aula = c.y - 9
	_jalur(c.x - 2, c.y - 6, c.x + 1, y1 + 2)
	_jalur(k.position.x - 2, c.y - 1, k.end.x + 1, c.y + 1)
	var r := 11 if not kecil else 8
	if T.tata in ["lingkar", "kemah"]: _bundar(c, r)
	else: _jalur(c.x - r + 1, c.y - 8, c.x + r - 2, c.y + 5)
	_jalur(c.x - d.x / 2 - 2, aula + 1, c.x + d.x / 2 + 1, c.y - 5)
	_tengah(art, c.x, aula, true)
	_titik("markas", Vector2i(c.x + 2, aula + 2))
	_titik("markas", Vector2i(c.x - 3, aula + 2))
	W.tempat["markas_" + f] = W.center(Vector2i(c.x, aula + 3))
	# hiasan jalan utama, berpasangan
	var hias: Array = T.hias
	var n := 0
	for y in range(c.y + r + 1, y1 - 2, 4):
		for sx: int in [-1, 1]: _tengah(hias[n % hias.size()], c.x + (3 if sx > 0 else -4), y)
		n += 1
	var keliling: Array = T.keliling
	if not keliling.is_empty():
		var m := 12 if not kecil else 9
		for z in m:
			var a := z * TAU / m + PI / m
			var q := Vector2i((Vector2(c) + Vector2.from_angle(a) * (r + (3.5 if T.tata == "kemah" else -1.5))).round())
			if absi(q.x - c.x) > 3 and absi(q.y - c.y) > 2 and q.y > aula + 1: _tengah(keliling[z % keliling.size()], q.x, q.y, T.tata != "kemah")
	match T.tata:
		"air":
			for sx: int in [-1, 1]:
				_kolam(Vector2i(c.x + sx * (r + 5), c.y - 6), 4.5, 6.5)
				_kolam(Vector2i(c.x + sx * (8 if not kecil else 6), c.y + r + 3), 4.2, 5.0)
		"lava":
			for sx: int in [-1, 1]:
				_kolam(Vector2i(c.x + sx * (r + 3), c.y - 7), 2.4, 4.0, true)
				_kolam(Vector2i(c.x + sx * 9, c.y + r + 3), 3.0, 4.0, true)
	var isi: Array = T.isi
	for z in isi.size():      # gedung tambahan: kiri dan kanan aula, lalu ke bawah
		var sx := -1 if z % 2 else 1
		var w := _tap(isi[z]).x
		for geser: int in [0, 3, 6, -3]:
			if _pasang(isi[z], c.x + (d.x / 2 + 3 + geser if sx > 0 else -d.x / 2 - 3 - w - geser), aula + (z / 2) * 6): break
	for y: int in [aula - 6, aula, c.y - 3, c.y + 7, c.y + 14, c.y + 21]:
		if y - 4 <= k.position.y or y >= y1 - 1: continue
		_deret(k.grow_individual(-2, 0, -2, 0), y, T.rumah, 0.2 if T.tata != "kemah" else 0.45)
	_tanam(k.grow(-2), 22, {"salju": W.O.SNOWPINE, "api": W.O.DEADTREE, "pasir": W.O.PINE, "rimba": W.O.OAK, "bambu": W.O.BAMBOO, "gunung": W.O.PINE}.get(t.bioma, W.O.PEACH))
	for y in range(c.y - 5, y1, 6): for sx: int in [-7, 6]: if not solid[y * N + c.x + sx] and water[y * N + c.x + sx] <= 0.0 and ground[y * N + c.x + sx] != W.G.LAVA: _lantern(y * N + c.x + sx)
	for q: Vector2i in [Vector2i(-4, 2), Vector2i(4, 2), Vector2i(-5, -3), Vector2i(5, -3)]: _titik("alun", c + q)
	var g := []
	if T.tata == "kemah" or kecil:
		_building("b_k_gerbang", c.x, y1, _tap("b_k_gerbang").x, 1, true)
		g = [Vector2i(c.x, y1 + 2), Vector2i(k.position.x - 1, c.y), Vector2i(k.end.x, c.y)]
	else: g = _tembok(k, {"barat": c.y, "timur": c.y, "selatan": c.x})
	for v: Vector2i in g: _titik("gerbang", v)
	_ramai([Vector2i(c.x, c.y - 4), Vector2i(c.x, y1)], ["murid"], f, 0.9)
	_ramai([Vector2i(k.position.x + 2, c.y), Vector2i(k.end.x - 3, c.y)], ["murid", "murid", "prajurit"], f, 0.8)
	for z in 6: _diam(c + Vector2i(-5 + (z % 3) * 5, 1 + z / 3 * 3), ["murid"], Vector2.UP, f)
	for sx: int in [-3, 2]: _diam(Vector2i(c.x + sx, y1 - 2), ["prajurit"], Vector2.DOWN, f)
	_catat("markas", f, k, c, g)

# ---------- tambang, kuil, reruntuhan ----------
func _tambang(t: Dictionary) -> void:
	var c: Vector2i = t.c
	var k := Rect2i(c - Vector2i(t.hw, t.hh), Vector2i(t.hw * 2, t.hh * 2))
	for y in range(k.position.y, k.end.y):
		for x in range(k.position.x, k.end.x):
			var i := y * N + x
			if Vector2((x - c.x) / float(t.hw), (y - c.y) / float(t.hh)).length() > 1.0: continue
			keep[i] = 1
			cliff[i] = 0
			if water[i] <= 0.0: ground[i] = W.G.STONE
	_bundar(c, 3.0)
	for x: int in [-9, 0, 9]: _tengah("b_k_tambang", c.x + x, c.y - 6 - int(x == 0) * 2)
	_jalur(c.x - 9, c.y - 4, c.x + 9, c.y - 3)
	_jalur(c.x - 1, c.y - 4, c.x, c.y + 3)
	_pasang("b_k_gudang", c.x + 6, c.y + 2)
	_pasang("b_k_gubuk", c.x - 11, c.y + 2)
	_pasang("b_k_tenda", c.x - 7, c.y + 7)
	_pasang("b_k_tenda", c.x + 3, c.y + 8)
	for z in 16:
		var q := c + Vector2i((Vector2.from_angle(z * 2.4) * Vector2(t.hw - 3, t.hh - 2) * rng.randf_range(0.7, 0.98)).round())
		var i := q.y * N + q.x
		if not (solid[i] or jl[i] or obj[i] or water[i] > 0.0): obj[i] = W.O.ORE
	for q: Vector2i in [Vector2i(-4, -5), Vector2i(4, -5)]: _lantern((c.y + q.y) * N + c.x + q.x)
	_titik("alun", c + Vector2i(2, 1)); _titik("alun", c + Vector2i(-2, 1))
	_ramai([c + Vector2i(-8, -3), c + Vector2i(8, -3)], ["warga"], "", 0.6)
	W.tempat["tambang"] = W.center(Vector2i(c.x, c.y - 4))
	_catat("tambang", "", k, c, [])

func _kuil(t: Dictionary) -> void:
	var c: Vector2i = t.c
	var k := Rect2i(c - Vector2i(t.hw, t.hh), Vector2i(t.hw * 2, t.hh * 2))
	_alas(k)
	_bundar(c, 5.6)
	_jalur(c.x - 1, c.y, c.x, k.end.y - 1)
	_tengah("b_k_kuil", c.x, c.y - 5, true)
	for sx: int in [-1, 1]:
		_tengah("b_k_patung", c.x + sx * 4, c.y - 2, true)
		_tengah("b_k_paviliun", c.x + sx * 10, c.y + 1)
		for y in range(c.y + 6, k.end.y - 1, 3): _lantern(y * N + c.x + (2 if sx > 0 else -3))
	_building("b_k_gerbang", c.x, k.end.y - 1, _tap("b_k_gerbang").x, 1, true)
	_tanam(k, 18, {"salju": W.O.SNOWPINE, "api": W.O.DEADTREE, "pasir": W.O.PINE, "bambu": W.O.BAMBOO}.get(t.bioma, W.O.PEACH))
	for q: Vector2i in [Vector2i(2, 2), Vector2i(-2, 2)]: _titik("kuil", c + q); _titik("alun", c + q)
	_diam(c + Vector2i(0, -3), ["warga"], Vector2.UP)
	W.tempat["kuil"] = W.center(c)
	_catat("kuil", "", k, c, [])

func _reruntuhan(t: Dictionary) -> void:
	var c: Vector2i = t.c
	var aus := _noise(33, 0.13, 1)
	for y in range(-t.hh, t.hh + 1):
		for x in range(-t.hw, t.hw + 1):
			var i: int = (c.y + y) * N + c.x + x
			if Vector2(x / float(t.hw), y / float(t.hh)).length() > 0.95: continue
			cliff[i] = 0
			if water[i] <= 0.0 and aus.get_noise_2d(x, y) > -0.05 and (absi(x) < 3 or absi(y) < 3 or aus.get_noise_2d(x + 90, y) > 0.1): ground[i] = W.G.PATH; keep[i] = 1
	_bundar(c, 3.4)
	var pilar := rng.randi() % 2 == 0
	for z in 11:
		var q := c + Vector2i((Vector2.from_angle(z * TAU / 11.0 + 0.3) * Vector2(t.hw - 4, t.hh - 3) * rng.randf_range(0.62, 1.0)).round())
		if absi(q.x - c.x) < 4 or absi(q.y - c.y) < 2: continue
		_tengah(["b_k_puing", "b_puing", "b_k_puing", "b_pilar", "b_k_puing", "b_k_tembok", "b_k_patung"][z % 7] if pilar else ["b_k_puing", "b_k_tembok", "b_pilar", "b_k_puing"][z % 4], q.x, q.y, true)
	_tengah("b_k_patung", c.x, c.y - 5, true)
	_titik("kuil", c + Vector2i(1, 1))
	W.tempat["reruntuhan"] = W.center(c)
	_catat("reruntuhan", "", Rect2i(c - Vector2i(t.hw, t.hh), Vector2i(t.hw * 2, t.hh * 2)), c, [])

# ---------- rumah sekte pemain ----------
## Cloudrest: halaman bundar yang disapu Old Gu, sisanya reruntuhan. Lahan bangunan pemain (22 + 7 x aula petak dari spawn) selalu bersih dari puing.
func _rumah(t: Dictionary) -> void:
	var c: Vector2i = t.c
	var lahan: int = 22 + 7 * t.aula
	_bundar(c, 5.6)
	for y in range(c.y + 5, c.y + 21): for x in range(c.x - 1, c.x + 1): if rng.randf() < 0.86: _ubin(y * N + x)
	for z in 26:      # kompleks lama yang tersebar, makin jauh makin utuh
		var q := c + Vector2i((Vector2.from_angle(z * 2.4) * (24.0 + z * 1.9)).round())
		var art: String = ["b_k_puing", "b_puing", "b_k_puing", "b_k_tembok", "b_pilar", "b_k_patung"][z % 6]
		if Vector2(q - c).length() - _tap(art).x < lahan or absi(q.x - c.x) < 7 or absi(q.y - c.y) < 4: continue
		_tengah(art, q.x, q.y)
	for q: Vector2i in [Vector2i(-6, -4), Vector2i(6, -4), Vector2i(-4, 9), Vector2i(3, 9), Vector2i(-4, 16), Vector2i(3, 16)]: _lantern((c.y + q.y) * N + c.x + q.x)
	for q: Vector2i in [Vector2i(3, -2), Vector2i(-3, -2), Vector2i(4, 1), Vector2i(-4, 1), Vector2i(2, 3), Vector2i(-2, 3), Vector2i(0, -4), Vector2i(5, 3), Vector2i(-5, 3), Vector2i(0, 7), Vector2i(3, 6), Vector2i(-3, 6)]: _titik("alun", c + q)
	_titik("gerbang", c + Vector2i(0, 19))
	W.tempat["gerbang_sekte"] = W.center(c + Vector2i(0, 20))
	_ramai([c + Vector2i(0, 5), c + Vector2i(0, 20)], ["murid"], "kita", 0.6)
	_ramai([c + Vector2i(-5, 0), c + Vector2i(5, 0)], ["murid", "anak"], "kita", 0.6)
	_catat("rumah", "kita", Rect2i(c - Vector2i(lahan, lahan), Vector2i(lahan * 2, lahan * 2)), c, [c + Vector2i(0, 20)])
