extends "res://world/world_gen.gd"
## Penata situs benua: kota, desa, benteng, markas, tambang, kuil, reruntuhan, pelabuhan, rumah sekte pemain.
## Dipanggil gen_benua.gd saat tanah sudah diratakan. Semua ukuran dalam petak; tapak bangunan dari iso.gd, atau TAPAK bila belum digambar.
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const ISO := preload("res://logic/iso.gd")
const Denah := preload("res://logic/sekte/data/denah.gd")
const TAPAK := {
	"b_k_gerbang": Vector2i(6, 1), "b_k_tembok": Vector2i(4, 1), "b_k_rumah": Vector2i(5, 3), "b_k_rumah2": Vector2i(4, 3), "b_k_toko": Vector2i(5, 3), "b_k_kedai": Vector2i(5, 3),
	"b_k_lapak": Vector2i(3, 1), "b_k_lapak2": Vector2i(3, 1), "b_k_menara": Vector2i(3, 2), "b_k_kuil": Vector2i(7, 4), "b_k_istana": Vector2i(14, 6), "b_k_paviliun": Vector2i(4, 3),
	"b_k_balai": Vector2i(7, 4), "b_k_gudang": Vector2i(5, 3), "b_k_sumur": Vector2i(2, 1), "b_k_patung": Vector2i(2, 1), "b_k_dermaga": Vector2i(6, 3), "b_k_barak": Vector2i(7, 3),
	"b_k_gerbang_y": Vector2i(1, 6), "b_k_tembok_y": Vector2i(1, 4), "b_k_rumah_y": Vector2i(3, 5), "b_k_rumah2_y": Vector2i(3, 4), "b_k_toko_y": Vector2i(3, 5), "b_k_panji": Vector2i(1, 1), "b_k_puing": Vector2i(5, 2), "b_k_tambang": Vector2i(5, 3), "b_k_gubuk": Vector2i(4, 2), "b_k_tenda": Vector2i(5, 2), "b_m_kecil": Vector2i(8, 4),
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
## Tata tiap kota: tidak ada dua yang sama. rencana = fungsi _tata_<rencana>; ukuran = setengah lebar dan tinggi; depan = bangunan di tepi jalan, timur = yang menghadap jalan membujur,
## rumah = di sela-selanya; longgar = bagian yang dibiarkan kosong; pohon = jenis dan banyaknya; tembok = bertembok atau terbuka.
const KOTA := {
	"w11": {"rencana": "palu", "ukuran": Vector2i(37, 26), "tembok": true, "depan": ["b_forge", "b_k_toko", "b_k_gudang", "b_forge"], "timur": ["b_k_rumah_y", "b_k_toko_y"], "rumah": ["b_k_rumah", "b_k_rumah2", "b_k_gudang", "b_k_gubuk"], "longgar": 0.12, "pohon": [2, 14]},
	"w31": {"rencana": "telaga", "ukuran": Vector2i(35, 28), "tembok": true, "depan": ["b_k_toko", "b_k_kedai", "b_k_rumah2"], "timur": ["b_k_rumah2_y", "b_k_rumah_y"], "rumah": ["b_k_rumah", "b_k_rumah2", "b_k_rumah"], "longgar": 0.3, "pohon": [4, 46]},
	"w71": {"rencana": "rasi", "ukuran": Vector2i(36, 28), "tembok": true, "depan": ["b_k_rumah2", "b_k_toko", "b_k_paviliun"], "timur": ["b_k_rumah2_y"], "rumah": ["b_k_rumah2", "b_k_rumah2", "b_k_rumah", "b_k_paviliun", "b_k_rumah", "b_k_rumah2", "b_k_menara"], "longgar": 0.25, "pohon": [13, 40]},
	"w13": {"rencana": "oase", "ukuran": Vector2i(36, 28), "tembok": false, "depan": ["b_k_tenda", "b_k_tenda", "b_k_lapak", "b_k_lapak2"], "timur": [], "rumah": ["b_k_tenda", "b_k_tenda", "b_k_gubuk", "b_unta"], "longgar": 0.35, "pohon": [2, 34]},
	"w43": {"rencana": "koin", "ukuran": Vector2i(37, 29), "tembok": true, "depan": ["b_k_toko", "b_k_toko", "b_k_gudang", "b_k_balai"], "timur": ["b_k_toko_y"], "rumah": ["b_k_gudang", "b_k_rumah2", "b_k_gudang", "b_k_paviliun"], "longgar": 0.04, "pohon": [13, 16]},
	"w73": {"rencana": "pasar", "ukuran": Vector2i(31, 22), "tembok": false, "depan": ["b_k_toko", "b_k_kedai", "b_k_rumah"], "timur": ["b_k_rumah_y", "b_k_toko_y"], "rumah": ["b_k_gubuk", "b_k_rumah2", "b_k_rumah"], "longgar": 0.4, "pohon": [13, 34]},
	"w45": {"rencana": "abu", "ukuran": Vector2i(34, 29), "tembok": true, "depan": ["b_k_barak", "b_k_toko", "b_k_rumah"], "timur": ["b_k_rumah_y"], "rumah": ["b_k_rumah", "b_k_rumah2", "b_k_gubuk", "b_k_gudang", "b_k_rumah2", "b_forge", "b_k_barak"], "longgar": 0.22, "pohon": [5, 22]},
	"w75": {"rencana": "kanal", "ukuran": Vector2i(37, 29), "tembok": true, "depan": ["b_k_toko", "b_k_rumah2", "b_k_kedai"], "timur": ["b_k_toko_y", "b_k_rumah2_y"], "rumah": ["b_k_rumah2", "b_k_paviliun", "b_k_rumah"], "longgar": 0.3, "pohon": [3, 70]},
	"w26": {"rencana": "akar", "ukuran": Vector2i(34, 28), "tembok": false, "depan": ["b_k_gubuk", "b_k_rumah2", "b_k_kedai"], "timur": ["b_k_rumah2_y"], "rumah": ["b_k_gubuk", "b_k_gubuk", "b_k_rumah2", "b_k_gubuk", "b_k_tenda"], "longgar": 0.5, "pohon": [1, 70]},
}
## Tempat berdiri yang pantas; yang lain menurut perannya, lalu alun-alun.
const LETAK := {"zhaoheng": "istana", "lian": "istana", "kun": "istana", "fugui": "markas", "bibisun": "kedai", "gutao": "alun", "wuming": "markas", "qian7": "markas"}

var jl := PackedByteArray()       # 1 = jalan atau halaman, 2 = taman: tidak boleh dibangun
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
	for sisi: String in ["utara", "selatan", "barat", "timur"]:
		var tegak := sisi in ["barat", "timur"]
		var garis: int = {"utara": k.position.y, "selatan": y1, "barat": k.position.x, "timur": x1}[sisi]
		var dari := k.position.y + 1 if tegak else k.position.x
		var sampai := y1 - 1 if tegak else x1
		var g: int = pintu.get(sisi, -99)
		if g < 0: _ruas_tembok(dari, sampai, garis, tegak); continue
		_ruas_tembok(dari, g - (3 if tegak else 4), garis, tegak)
		_ruas_tembok(g + (4 if tegak else 3), sampai, garis, tegak)
		gerbang.append(_gerbang(garis if tegak else g, g if tegak else garis, tegak) + {"utara": Vector2i(0, -2), "selatan": Vector2i(0, 2), "barat": Vector2i(-2, 0), "timur": Vector2i(2, 0)}[sisi])
	for q: Vector2i in [Vector2i(k.position.x, k.position.y + 1), Vector2i(x1, k.position.y + 1), Vector2i(k.position.x, y1), Vector2i(x1, y1)]: _menara(q.x, q.y)
	return gerbang

## Potongan empat petak; yang terakhir menindih yang sebelumnya supaya tidak ada celah.
func _ruas_tembok(dari: int, sampai: int, garis: int, tegak: bool) -> void:
	for p in range(dari, sampai + 1, 4):
		var q := maxi(mini(p, sampai - 3), dari)
		if tegak: _building("b_k_tembok_y", garis + 0.5, q + 3, 1, 4)
		else: _building("b_k_tembok", q + 2.0, garis, 4, 1)

## Gerbang berlorong empat petak dengan jalan di bawahnya. tegak: berdiri membujur, dilewati dari barat ke timur.
func _gerbang(x: int, y: int, tegak: bool) -> Vector2i:
	if tegak:
		_building("b_k_gerbang_y", x + 0.5, y + 3, 1, 6, true)
		_jalur(x - 1, y - 1, x + 1, y + 2)
	else:
		_building("b_k_gerbang", x, y, 6, 1, true)
		_jalur(x - 2, y - 1, x + 1, y + 1)
	return Vector2i(x, y)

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
	var K: Dictionary = KOTA[W.peta]
	var k := Rect2i(c - Vector2i(t.hw, t.hh), Vector2i(t.hw * 2, t.hh * 2))
	_alas(k)
	var pintu: Dictionary = call("_tata_" + K.rencana, c, k, t)
	for q: Vector2i in [Vector2i(-3, 3), Vector2i(3, 3), Vector2i(-4, -2), Vector2i(4, -2), Vector2i(0, 5), Vector2i(-5, 1), Vector2i(5, 1)]: _titik("alun", c + q)
	_isi_kota(k.grow(-2), K)
	_tanam(k.grow(-3), K.pohon[1], K.pohon[0])
	var gerbang := []
	if K.tembok: gerbang = _tembok(k, pintu)
	else: for sisi: String in pintu:
		var tegak := sisi in ["barat", "timur"]
		gerbang.append(_gerbang({"barat": k.position.x, "timur": k.end.x - 1}.get(sisi, pintu[sisi]), {"utara": k.position.y + 1, "selatan": k.end.y - 1}.get(sisi, pintu[sisi]), tegak) + {"utara": Vector2i(0, -2), "selatan": Vector2i(0, 2), "barat": Vector2i(-2, 0), "timur": Vector2i(2, 0)}[sisi])
	for g: Vector2i in gerbang:
		_titik("gerbang", g)
		_diam(g + (Vector2i(0, 2) if absi(g.x - c.x) > absi(g.y - c.y) else Vector2i(2, 0)), ["prajurit"], Vector2(g - c).normalized(), t.get("faksi", ""))
	_catat(t.jenis, t.get("faksi", ""), k, c, gerbang)

## Jalan sepanjang titik-titik itu (nisbi terhadap c), sekaligus jalur orang lalu-lalang.
func _ruas(c: Vector2i, titik: Array, l: float, ramai := 0.9, siapa := ["warga", "pedagang", "warga", "murid", "anak"]) -> void:
	for z in titik.size() - 1:
		var a := Vector2(titik[z])
		var b := Vector2(titik[z + 1])
		var n := ceili(a.distance_to(b) * 1.5)
		for q in n + 1: _bundar(c + Vector2i(a.lerp(b, float(q) / n).round()), l * 0.5)
	_ramai(titik.map(func(p: Variant) -> Vector2i: return c + Vector2i(p)), siapa, "", ramai)

## Jalan melingkar.
func _cincin(c: Vector2i, rx: float, ry: float, l: float, ramai := 0.9) -> void:
	var titik := []
	for z in 25: titik.append(Vector2i((Vector2.from_angle(z * TAU / 24.0) * Vector2(rx, ry)).round()))
	_ruas(c, titik, l, ramai)

## Taman berbentuk lonjong: tidak dibangun, pohonnya berjarak.
func _taman(c: Vector2i, rx: float, ry: float, o: int, jarang := 3) -> void:
	for y in range(-ceili(ry), ceili(ry) + 1):
		for x in range(-ceili(rx), ceili(rx) + 1):
			var i := (c.y + y) * N + c.x + x
			if Vector2(x / rx, y / ry).length() > 1.0 or jl[i] or solid[i] or water[i] > 0.0: continue
			jl[i] = 2
			keep[i] = 1
			if posmod(x + y * 2, jarang) == 0 and y % 2 == 0 and rng.randf() < 0.85: obj[i] = o

## Deret lapak dagang dengan orang di depannya.
func _lapak(x0: int, x1: int, y: int, art := "") -> void:
	for x in range(x0, x1 - 2, 5):
		if not _pasang(art if art != "" else ["b_k_lapak", "b_k_lapak2"][rng.randi() % 2], x, y, true): continue
		_titik("pasar", Vector2i(x + 1, y + 1))
		if rng.randf() < 0.5: _diam(Vector2i(x + 1, y + 1), ["warga", "pedagang", "bangsawan"], Vector2.UP)

## Penuhi sisa kota: yang menempel jalan di selatannya, yang menghadap jalan membujur di timurnya, lalu sela-selanya.
func _isi_kota(k: Rect2i, K: Dictionary) -> void:
	for lapis: String in ["depan", "timur", "rumah"]:
		var isi: Array = K[lapis]
		if isi.is_empty(): continue
		for y in range(k.end.y - 1, k.position.y + 3, -1):
			var x := k.position.x
			while x < k.end.x:
				var art: String = isi[rng.randi() % isi.size()]
				var t := _tap(art)
				var ya := x + t.x <= k.end.x and y - t.y >= k.position.y
				if ya and lapis == "depan": ya = range(x, x + t.x).all(func(q: int) -> bool: return jl[(y + 1) * N + q] == 1)
				if ya and lapis == "timur": ya = range(y - t.y + 1, y + 1).all(func(q: int) -> bool: return jl[q * N + x + t.x] == 1)
				if ya and rng.randf() > K.longgar * (1.0 if lapis == "rumah" else 0.6) and _lega(x, y, t) and _pasang(art, x, y): x += t.x + 1
				else: x += 1 if lapis != "rumah" else 1 + rng.randi() % 3
	# lentera di bahu jalan, jarak tujuh petak atau lebih
	var ada: Array[Vector2i] = []
	for y in range(k.position.y, k.end.y):
		for x in range(k.position.x, k.end.x):
			var i := y * N + x
			if jl[i] or solid[i] or obj[i] or water[i] > 0.0 or ground[i] == W.G.LAVA or not (jl[i + 1] == 1 or jl[i - 1] == 1 or jl[i - N] == 1 or jl[i + N] == 1): continue
			var p := Vector2i(x, y)
			if ada.any(func(q: Vector2i) -> bool: return (q - p).length_squared() < 58): continue
			ada.append(p)
			_lantern(i)

## Ada sela satu petak di kiri kanan depan dan dua di belakang, jadi selalu ada gang.
func _lega(x: int, y: int, t: Vector2i) -> bool:
	for yy in range(y - t.y - 1, y + 2):
		for xx in range(x - 1, x + t.x + 1): if solid[yy * N + xx]: return false
	return true

## Hammerfall: halaman tempa melintang seperti kepala palu, jalan raya ke selatan jadi gagangnya.
func _tata_palu(c: Vector2i, k: Rect2i, _t: Dictionary) -> Dictionary:
	_jalur(c.x - 25, c.y - 14, c.x + 25, c.y - 4)
	_jalur(c.x - 3, c.y - 4, c.x + 3, k.end.y + 1)
	_bundar(c, 6.0)
	_jalur(k.position.x - 2, c.y + 9, k.end.x + 1, c.y + 12)
	_jalur(c.x - 26, k.position.y - 2, c.x - 23, c.y - 5)
	_tengah("b_k_landasan", c.x, c.y - 7, true)
	_deret(Rect2i(c.x - 21, 0, 47, 1), c.y - 15, ["b_forge"], 0.0)
	for x: int in [-23, -17, -11, 9, 15, 21]: _pasang("b_cauldron", c.x + x, c.y - 12, true)
	for x: int in [-22, -14, 13, 21]: _pasang("b_rak_pedang", c.x + x, c.y - 5, true)
	_kolam(Vector2i(c.x + 15, c.y + 3), 6.0, 3.4)      # air pencelup baja
	if _pasang("b_k_balai", c.x - 12, c.y + 6): _titik("balai", Vector2i(c.x - 8, c.y + 8))
	_jalur(c.x + 7, c.y + 13, c.x + 25, c.y + 18)
	_lapak(c.x + 8, c.x + 25, c.y + 15); _lapak(c.x + 8, c.x + 25, c.y + 18)
	for x: int in [k.end.x - 9, k.end.x - 16]: _pasang("b_k_tambang", x, k.position.y + 7)
	_titik("kedai", Vector2i(c.x - 6, c.y + 10))
	_ramai([c + Vector2i(-22, -9), c + Vector2i(22, -9)], ["murid", "warga", "pedagang"], "iron", 1.0)
	_ramai([c + Vector2i(0, 6), Vector2i(c.x, k.end.y - 3)], ["warga", "pedagang", "anak"], "", 1.0)
	_ramai([Vector2i(k.position.x + 3, c.y + 10), Vector2i(k.end.x - 4, c.y + 10)], ["warga", "pedagang", "murid"])
	return {"utara": c.x - 24, "barat": c.y + 10, "timur": c.y + 10, "selatan": c.x}

## Pinefrost: jalan melingkari telaga beku, hutan pinus dibiarkan tumbuh di empat penjuru.
func _tata_telaga(c: Vector2i, k: Rect2i, t: Dictionary) -> Dictionary:
	var m := c + Vector2i(0, 5)
	_cincin(m, 21.0, 15.0, 4.0)
	_ruas(c, [Vector2i(0, 0), Vector2i(0, -11), Vector2i(0, -t.hh - 2)], 4.0)
	_ruas(c, [Vector2i(-20, 0), Vector2i(-t.hw - 2, 0)], 4.0)
	_ruas(c, [Vector2i(20, 0), Vector2i(t.hw + 2, 0)], 4.0)
	_ruas(c, [Vector2i(0, 20), Vector2i(0, t.hh + 2)], 4.0)
	_bundar(c, 6.0)
	_kolam(c + Vector2i(0, 12), 14.0, 5.4, false, true)
	for x: int in [-17, 16]: _tengah("b_patung_es", c.x + x, c.y + 13)
	for x: int in [-6, 6]: _tengah("b_patung_es", c.x + x, c.y - 3)
	if _pasang("b_k_balai", c.x - 12, c.y - 4): _titik("balai", c + Vector2i(-8, -2))
	_pasang("b_k_paviliun", c.x + 6, c.y + 5)
	_lapak(c.x + 5, c.x + 18, c.y - 5); _lapak(c.x - 19, c.x - 8, c.y + 4, "b_k_lapak2")
	_titik("kedai", c + Vector2i(7, -3))
	for q: Vector2i in [Vector2i(-26, -20), Vector2i(26, -20), Vector2i(-27, 21), Vector2i(27, 21)]: _taman(c + q, 7.0, 6.0, W.O.SNOWPINE)
	return {"utara": c.x, "barat": c.y, "timur": c.y, "selatan": c.x}

## Constellation: tujuh pelataran bintang disambung jalan serong, persis Biduk; kolam langit di dalam mangkuknya.
func _tata_rasi(c: Vector2i, _k: Rect2i, t: Dictionary) -> Dictionary:
	var b := [Vector2i(-29, -17), Vector2i(-18, -12), Vector2i(-9, -11), Vector2i(0, 0), Vector2i(4, 17), Vector2i(25, 18), Vector2i(26, -4)]
	_ruas(c, b, 3.4, 1.0, ["warga", "bangsawan", "murid", "pedagang"])
	_ruas(c, [b[6], b[3]], 3.4)
	_ruas(c, [b[0], Vector2i(-t.hw - 2, -17)], 3.4, 0.6)
	_ruas(c, [b[2], Vector2i(-9, -t.hh - 2)], 3.4, 0.6)
	_ruas(c, [b[6], Vector2i(t.hw + 2, -4)], 3.4, 0.6)
	_ruas(c, [b[4], Vector2i(4, t.hh + 2)], 3.4, 0.6)
	_ruas(c, [b[3], Vector2i(-13, 10), Vector2i(-26, 14)], 2.6, 0.5)
	for q: Vector2i in b: _bundar(c + q, 4.4 if q != Vector2i.ZERO else 6.4)
	_kolam(c + Vector2i(14, 8), 7.0, 5.0)
	_tengah("b_langit_bola", c.x + 25, c.y + 17, true)
	_tengah("b_pagoda", c.x - 29, c.y - 17, true)
	for z: int in [1, 2, 4, 6]: _tengah(["b_langit_pilar", "b_langit_pilar2"][z / 2 % 2], c.x + b[z].x, c.y + b[z].y - 2, true)
	if _pasang("b_k_balai", c.x - 13, c.y - 3): _titik("balai", c + Vector2i(-9, -1))
	_bundar(c + Vector2i(-26, 14), 6.0)
	for y: int in [10, 14, 18]: _lapak(c.x - 31, c.x - 19, c.y + y)
	_titik("kedai", c + Vector2i(-7, 3))
	return {"barat": c.y - 17, "utara": c.x - 9, "timur": c.y - 4, "selatan": c.x + 4}

## Oasis: seribu tenda melingkari danau, tanpa tembok; yang tiba belakangan dapat tempat paling luar.
func _tata_oase(c: Vector2i, _k: Rect2i, t: Dictionary) -> Dictionary:
	var m := c + Vector2i(2, -12)
	_kolam(m, 13.0, 6.6)
	_cincin(m, 18.0, 11.0, 3.0, 1.0)
	_ruas(c, [Vector2i(0, 0), Vector2i(-14, 6), Vector2i(-t.hw - 2, 6)], 3.4)
	_ruas(c, [Vector2i(0, 0), Vector2i(16, 4), Vector2i(t.hw + 2, 2)], 3.4)
	_ruas(c, [Vector2i(0, 0), Vector2i(3, 14), Vector2i(-6, t.hh + 2)], 3.4)
	_ruas(c, [Vector2i(-16, -12), Vector2i(-24, -20), Vector2i(-24, -t.hh - 2)], 3.0, 0.6)
	_bundar(c, 6.6)
	for z in 14:      # pasar melengkung di tepi selatan danau
		if z in [5, 6]: continue      # mulut jalan ke selatan
		var q := c + Vector2i((Vector2.from_angle(PI * (0.06 + 0.88 * z / 13.0)) * Vector2(17.0, 12.0)).round())
		if _pasang(["b_k_lapak", "b_k_lapak2"][z % 2], q.x - 1, q.y, true): _titik("pasar", q + Vector2i(0, 1))
	for z in 16:      # pohon kurma di bibir air
		var q := m + Vector2i((Vector2.from_angle(z * TAU / 16.0 + 0.2) * Vector2(14.6, 8.0)).round())
		if not jl[q.y * N + q.x] and water[q.y * N + q.x] <= 0.0: obj[q.y * N + q.x] = W.O.PINE; jl[q.y * N + q.x] = 2
	for q: Vector2i in [Vector2i(-9, 5), Vector2i(8, 7), Vector2i(-20, 9)]: _tengah("b_unta", c.x + q.x, c.y + q.y, true)
	_titik("kedai", c + Vector2i(-6, 2)); _titik("balai", c + Vector2i(6, -1))
	return {"barat": c.y + 6, "timur": c.y + 2, "selatan": c.x - 6}

## Ledger City: mata uang raksasa. Lingkaran jalan di luar, lubang persegi di tengah tempat kantor pusat berdiri.
func _tata_koin(c: Vector2i, _k: Rect2i, t: Dictionary) -> Dictionary:
	_cincin(c, 30.0, 23.0, 4.4, 1.0)
	_jalur(c.x - 14, c.y - 12, c.x + 13, c.y + 11)
	for a: Vector2i in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]: _ruas(c, [a * 12, a * Vector2i(t.hw + 2, t.hh + 2)], 4.0, 1.0, ["pedagang", "bangsawan", "warga", "pedagang"])
	var m: String = "b_m_" + t.get("markas", "kecil")
	if _tengah(m, c.x, c.y - 5, true): _titik("markas", c + Vector2i(1, -4)); aula = c.y - 5
	W.tempat["markas_" + t.get("markas", "")] = W.center(c + Vector2i(0, -3))
	for sx: int in [-1, 1]:
		for y: int in [-8, -2, 4, 10]: _tengah("b_k_panji", c.x + sx * 13, c.y + y, true)
		_tengah("b_k_patung", c.x + sx * 5, c.y - 3, true)
	_lapak(c.x - 12, c.x - 2, c.y + 7); _lapak(c.x + 3, c.x + 13, c.y + 7); _lapak(c.x - 12, c.x - 2, c.y + 10); _lapak(c.x + 3, c.x + 13, c.y + 10)
	_titik("kedai", c + Vector2i(-9, 2)); _titik("balai", c + Vector2i(9, 2))
	_ramai([c + Vector2i(-11, 3), c + Vector2i(11, 3)], ["bangsawan", "pedagang", "warga"], "", 1.0)
	return {"utara": c.x, "barat": c.y, "timur": c.y, "selatan": c.x}

## Dewmarket: satu jalan pasar berkelok dari ujung ke ujung, lapak di kedua bahunya, kolam teratai di belakang rumah.
func _tata_pasar(c: Vector2i, _k: Rect2i, t: Dictionary) -> Dictionary:
	var jalan := [Vector2i(-t.hw - 2, -5), Vector2i(-19, -5), Vector2i(-9, 0), Vector2i(9, 0), Vector2i(18, 5), Vector2i(t.hw + 2, 5)]
	_ruas(c, jalan, 7.0, 1.0, ["warga", "pedagang", "warga", "anak", "murid"])
	_ruas(c, [Vector2i(5, 0), Vector2i(6, 11), Vector2i(3, t.hh + 2)], 3.4)
	_ruas(c, [Vector2i(-7, 0), Vector2i(-7, -12), Vector2i(-4, -t.hh - 1)], 3.0, 0.5)
	_bundar(c, 6.2)
	_lapak(c.x - 30, c.x - 17, c.y - 7); _lapak(c.x - 28, c.x - 18, c.y - 2)
	_lapak(c.x + 18, c.x + 30, c.y + 3); _lapak(c.x + 17, c.x + 30, c.y + 8)
	_lapak(c.x + 6, c.x + 13, c.y - 2); _lapak(c.x - 14, c.x - 6, c.y + 4)
	_kolam(c + Vector2i(-15, 12), 6.0, 4.4); _kolam(c + Vector2i(19, -11), 5.0, 4.0)
	if _pasang("b_k_balai", c.x + 1, c.y - 8): _titik("balai", c + Vector2i(4, -6))
	_pasang("b_k_paviliun", c.x - 8, c.y + 14)
	_pasang("b_k_sumur", c.x - 5, c.y + 5, true)
	_titik("kedai", c + Vector2i(-6, -2))
	for q: Vector2i in [Vector2i(-24, 13), Vector2i(24, 15)]: _taman(c + q, 5.0, 4.0, W.O.PEACH)
	return {"barat": c.y - 5, "timur": c.y + 5, "selatan": c.x + 3, "utara": c.x - 4}

## Ashfall: menara api di tengah, parit lava mengelilinginya, empat jalan serong seperti kipas.
func _tata_abu(c: Vector2i, _k: Rect2i, t: Dictionary) -> Dictionary:
	_ruas(c, [Vector2i(0, 0), Vector2i(-13, 7), Vector2i(-24, 14), Vector2i(-t.hw - 2, 14)], 4.0)
	_ruas(c, [Vector2i(0, 0), Vector2i(13, -7), Vector2i(24, -13), Vector2i(t.hw + 2, -13)], 4.0)
	_ruas(c, [Vector2i(0, 0), Vector2i(9, 11), Vector2i(14, 19), Vector2i(14, t.hh + 2)], 4.0)
	_ruas(c, [Vector2i(0, 0), Vector2i(-9, -11), Vector2i(-14, -19), Vector2i(-14, -t.hh - 2)], 4.0)
	_bundar(c, 9.0)
	for y in range(-19, 20):
		for x in range(-22, 23):
			var q := Vector2(x / 20.0, y / 16.0).length()
			var i := (c.y + y) * N + c.x + x
			if q > 0.86 and q < 1.02 and not jl[i] and not solid[i] and water[i] <= 0.0: ground[i] = W.G.LAVA; keep[i] = 1; obj[i] = W.O.NONE
	_tengah("b_k_obor_raya", c.x, c.y - 4, true)
	for sx: int in [-1, 1]: _tengah("b_k_panji", c.x + sx * 6, c.y - 4, true)
	if _pasang("b_k_balai", c.x + 6, c.y + 7): _titik("balai", c + Vector2i(8, 9))
	_jalur(c.x - 30, c.y - 9, c.x - 23, c.y + 7)
	for y: int in [-6, -2, 2, 6]: _lapak(c.x - 30, c.x - 22, c.y + y)
	_titik("kedai", c + Vector2i(-6, 3))
	_ramai([c + Vector2i(-26, -8), c + Vector2i(-26, 7)], ["pedagang", "warga"])
	return {"barat": c.y + 14, "timur": c.y - 13, "selatan": c.x + 14, "utara": c.x - 14}

## Bamboo Rain: kota air. Tiga kanal, jalan setapak di kedua tepinya, titian di tiap persimpangan, rumpun bambu di halaman belakang.
func _tata_kanal(c: Vector2i, k: Rect2i, _t: Dictionary) -> Dictionary:
	for x: int in [-17, 15]: _parit(Rect2i(c.x + x, k.position.y + 4, 3, k.size.y - 8))
	_parit(Rect2i(k.position.x + 4, c.y + 12, k.size.x - 8, 3))
	_jalur(k.position.x - 2, c.y - 1, k.end.x + 1, c.y + 2)
	_jalur(c.x - 2, k.position.y - 2, c.x + 1, k.end.y + 1)
	for x: int in [-20, -14, 12, 18]: _jalur(c.x + x, k.position.y + 4, c.x + x + 1, k.end.y - 5)
	for y: int in [10, 15]: _jalur(k.position.x + 4, c.y + y, k.end.x - 5, c.y + y + 1)
	for y: int in [-15]: _jalur(k.position.x + 4, c.y + y, k.end.x - 5, c.y + y + 1)
	_bundar(c, 6.0)
	_lapak(c.x - 11, c.x - 4, c.y - 3); _lapak(c.x + 4, c.x + 12, c.y - 3); _lapak(c.x + 3, c.x + 12, c.y + 6); _lapak(c.x - 11, c.x - 3, c.y + 6)
	if _pasang("b_k_balai", c.x + 4, c.y - 6): _titik("balai", c + Vector2i(7, -4))
	for q: Vector2i in [Vector2i(-31, -21), Vector2i(29, -21), Vector2i(-31, 23), Vector2i(30, 23), Vector2i(-8, -22), Vector2i(8, 23)]: _taman(c + q, 4.6, 4.0, W.O.BAMBOO, 2)
	_titik("kedai", c + Vector2i(-7, 3))
	_ramai([Vector2i(k.position.x + 3, c.y), Vector2i(k.end.x - 4, c.y)], ["warga", "bangsawan", "pedagang", "murid"], "", 1.0)
	_ramai([Vector2i(c.x, k.position.y + 3), Vector2i(c.x, k.end.y - 4)], ["warga", "pedagang"], "", 0.9)
	for x: int in [-14, 12]: _ramai([Vector2i(c.x + x, k.position.y + 6), Vector2i(c.x + x, k.end.y - 7)], ["warga", "anak", "pedagang"], "", 0.8)
	return {"utara": c.x, "barat": c.y, "timur": c.y, "selatan": c.x}

## Mistroot: jalannya mengikuti akar pohon raya, melengkung ke luar; gubuk menempel di mana ada tanah kering.
func _tata_akar(c: Vector2i, _k: Rect2i, t: Dictionary) -> Dictionary:
	var ujung := [Vector2i(t.hw + 2, 9), Vector2i(-9, t.hh + 2), Vector2i(-t.hw - 2, -9), Vector2i(9, -t.hh - 2)]
	for z in 4:
		var u := Vector2(ujung[z])
		var titik := []
		for q in 6: titik.append(Vector2i((u * (q / 5.0)).rotated(-0.75 * sin(q / 5.0 * PI)).round()))
		_ruas(c, titik, 4.0, 0.8, ["warga", "murid", "warga", "anak"])
	for z in 3:      # akar kecil yang buntu di beranda orang
		var u := Vector2.from_angle(0.75 + z * 2.1) * 23.0
		_ruas(c, [Vector2i.ZERO, Vector2i((u * 0.5).rotated(0.3).round()), Vector2i(u.round())], 2.4, 0.4, ["warga", "anak"])
		_bundar(c + Vector2i(u.round()), 3.0)
	_bundar(c, 7.4)
	_tengah("b_k_pohon_raya", c.x, c.y - 3, true)
	for z in 6:
		var q := c + Vector2i((Vector2.from_angle(PI * (0.02 + 0.96 * z / 5.0)) * Vector2(9.0, 7.0)).round())
		if _pasang(["b_k_lapak2", "b_k_lapak"][z % 2], q.x - 1, q.y, true): _titik("pasar", q + Vector2i(0, 1))
	_kolam(c + Vector2i(20, -14), 5.0, 4.0); _kolam(c + Vector2i(-20, 14), 5.4, 4.0)
	for q: Vector2i in [Vector2i(-24, -19), Vector2i(24, 20), Vector2i(-6, -20), Vector2i(8, 21)]: _taman(c + q, 6.0, 4.6, W.O.OAK)
	_titik("kedai", c + Vector2i(-7, 2)); _titik("balai", c + Vector2i(7, 2))
	return {"timur": c.y + 9, "selatan": c.x - 9, "barat": c.y - 9, "utara": c.x + 9}

## Kanal lurus berdinding, airnya hampir setinggi jalan.
func _parit(k: Rect2i) -> void:
	for y in range(k.position.y, k.end.y):
		for x in range(k.position.x, k.end.x):
			var i := y * N + x
			if water[i] > 0.0: continue
			obj[i] = W.O.NONE
			keep[i] = 1
			water[i] = 0.55
			h[i] -= 0.7
			lake[i] = 0.4
			ground[i] = W.G.SEABED

## Ibu kota: istana memakai bagian utara, dua pasar mengapit alun-alun, sisanya blok rapat.
func _ibukota(t: Dictionary) -> void:
	var c: Vector2i = t.c
	var k := Rect2i(c - Vector2i(t.hw, t.hh), Vector2i(t.hw * 2, t.hh * 2))
	var x1 := k.end.x - 1
	var y1 := k.end.y - 1
	_alas(k)
	var atas := k.position.y + 31
	_jalur(k.position.x - 3, c.y - 1, x1 + 3, c.y + 2)
	_jalur(c.x - 2, atas, c.x + 1, y1 + 3)
	_bundar(c, 7.5)
	for x: int in range(18, t.hw - 4, 18): for sx: int in [-1, 1]: _jalur(c.x + sx * x, k.position.y + 2 if x > 26 else atas, c.x + sx * x + 1, y1 - 2)
	for sx: int in [1, -1]:
		var px := c.x + 9 if sx > 0 else c.x - 27
		_jalur(px, c.y - 8, px + 17, c.y + 8)
		for y: int in [c.y - 6, c.y - 3, c.y + 5, c.y + 8]: _lapak(px + 1, px + 17, y)
		_ramai([Vector2i(px, c.y - 1), Vector2i(px + 9, c.y - 5), Vector2i(px + 17, c.y + 1), Vector2i(px + 9, c.y + 6)], ["warga", "warga", "pedagang", "anak"], "", 1.0)
	_istana(c.x, k.position.y + 2, t)
	_titik("kedai", Vector2i(c.x - 9, c.y))
	for q: Vector2i in [Vector2i(-3, 3), Vector2i(3, 3), Vector2i(-4, -2), Vector2i(4, -3), Vector2i(0, 5), Vector2i(-5, 1), Vector2i(5, 1)]: _titik("alun", c + q)
	# rumah: deret rapat, yang menghadap jalan besar jadi toko
	var rumah: Array = ["b_k_rumah", "b_k_rumah", "b_k_rumah2", "b_k_rumah2", "b_k_paviliun"]
	var baris: Array[int] = []
	var y := c.y - 2
	while y - 4 > k.position.y: baris.append(y); y -= 7
	y = c.y + 7
	while y < y1 - 1: baris.append(y); y += 7
	for b in baris:
		var dalam := k.grow_individual(-3, 0, -3, 0)
		if b < atas + 4:      # kiri dan kanan istana
			for r: Rect2i in [Rect2i(dalam.position.x, 0, c.x - 21 - dalam.position.x, 1), Rect2i(c.x + 21, 0, dalam.end.x - c.x - 21, 1)]: _gang(r, b); _deret(r, b, ["b_k_rumah", "b_k_paviliun", "b_k_rumah2"], 0.12)
			continue
		if b != c.y - 2 and b + 2 < y1: _gang(dalam, b)
		_deret(dalam, b, ["b_k_toko", "b_k_kedai", "b_k_toko", "b_k_rumah"] if b in [c.y - 2, c.y + 7] else rumah + (["b_k_gudang", "b_k_barak"] if absi(b - c.y) > t.hh - 12 else []), 0.06)
	_pasang("b_k_sumur", c.x - 6, c.y + 6, true)
	_tanam(k.grow(-3), t.hw * 2, W.O.PEACH)
	for x in range(k.position.x + 5, x1 - 3, 9): for yy: int in [c.y - 2, c.y + 3]: if not jl[yy * N + x]: _lantern(yy * N + x)
	for z in range(k.position.y + 6, y1 - 3, 9): for xx: int in [c.x - 3, c.x + 2]: if not jl[z * N + xx]: _lantern(z * N + xx)
	var gerbang := _tembok(k, {"barat": c.y, "timur": c.y, "selatan": c.x})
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
func _kolam(c: Vector2i, rx: float, ry: float, lava := false, beku := false) -> void:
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
			if beku: W.ice[i] = 1e9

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
## Reruntuhan Cloudrest di lahan pemain: [gambar, letak pojok kiri bawah nisbi terhadap pusat]. Boleh ditimpa bangunan; tiap Main Hall naik tingkat, seperempatnya sudah dibereskan murid.
const PUING := [
	["b_k_aula_runtuh", -5, -9], ["b_k_sapu", 5, 4], ["b_k_tiang_runtuh", -11, -4], ["b_k_tiang_runtuh", 9, -5], ["b_k_tembok_runtuh", -13, 9], ["b_k_tembok_runtuh_y", 12, 9], ["b_k_puing", -17, 0], ["b_k_tiang_runtuh", 7, 11],
	["b_k_gapura_runtuh", -11, 23], ["b_k_tembok_runtuh", -9, 19], ["b_k_tembok_runtuh", 5, 19], ["b_k_puing", 14, 1], ["b_k_tembok_runtuh_y", -18, 13], ["b_k_tembok_runtuh_y", -18, -7], ["b_k_puing", 11, -14], ["b_k_tiang_runtuh", -16, -14],
	["b_k_tembok_runtuh_y", 19, 12], ["b_k_puing", -14, 15], ["b_k_tiang_runtuh", 12, 16], ["b_k_tembok_runtuh", 13, -18], ["b_k_patung", -8, 6], ["b_k_tembok_runtuh", -20, -17],
]
## Cloudrest: halaman bundar yang disapu Old Gu selama empat puluh tahun, dikelilingi sekte yang sudah roboh. Jalan dan petak denah dibiarkan kosong; ubinnya dipasang bangunan.gd.
func _rumah(t: Dictionary) -> void:
	var c: Vector2i = t.c
	var lahan: int = 22 + 7 * t.aula
	_bundar(c, 5.6)
	var susun := Denah.susun()
	for k: Array in Denah.LAMA: for q in Denah.isi(Denah._kotak(k)): if rng.randf() < 0.8: _ubin(q.y * N + q.x)      # ubinnya sudah banyak yang hilang
	for apa: String in ["halaman", "jalan", "hias"]: for q: Vector2i in susun[apa]: keep[q.y * N + q.x] = 1
	for l: Array in susun.langkah: for q: Vector2i in l[2]: keep[q.y * N + q.x] = 1      # tidak ada bahan yang tumbuh di sini, jadi tidak ada yang hilang waktu dibangun
	for y in range(c.y - 8, c.y - 4): for x in range(c.x - 1, c.x + 1): _ubin(y * N + x)      # ke tangga balairung lama
	var z := 0
	for p: Array in PUING:
		z += 1
		if z * 7 % 4 >= t.aula: _puing(p[0], c.x + p[1], c.y + p[2])
	for q in 26:      # kompleks lama yang tersebar di luar lahan
		var p := c + Vector2i((Vector2.from_angle(q * 2.4) * (28.0 + q * 1.8)).round())
		var art: String = ["b_k_puing", "b_k_tembok_runtuh", "b_k_tiang_runtuh", "b_k_tembok_runtuh_y", "b_k_puing", "b_k_gapura_runtuh"][q % 6]
		if Vector2(p - c).length() - _tap(art).x < lahan or absi(p.x - c.x) < 7 or absi(p.y - c.y) < 4: continue
		var r := Rect2i(p - Vector2i(_tap(art).x / 2, _tap(art).y - 1), _tap(art))
		if Denah.isi(r.grow(1)).all(func(v: Vector2i) -> bool: return not solid[v.y * N + v.x] and not obj[v.y * N + v.x] and not susun.jalan.has(v)): _puing(art, r.position.x, p.y)      # ikut terangkut begitu lahannya dipakai
	for q: Vector2i in [Vector2i(-6, -4), Vector2i(6, -4), Vector2i(-4, 9), Vector2i(3, 9), Vector2i(-4, 16), Vector2i(3, 16)]: if not obj[(c.y + q.y) * N + c.x + q.x]: _lantern((c.y + q.y) * N + c.x + q.x)
	for q: Vector2i in [Vector2i(3, -2), Vector2i(-3, -2), Vector2i(4, 1), Vector2i(-4, 1), Vector2i(2, 3), Vector2i(-2, 3), Vector2i(0, -4), Vector2i(5, 3), Vector2i(-5, 3), Vector2i(0, 7), Vector2i(3, 6), Vector2i(-3, 6)]: _titik("alun", c + q)
	_titik("gerbang", c + Vector2i(0, 20))
	W.tempat["gerbang_sekte"] = W.center(c + Vector2i(0, 21))
	_ramai([c + Vector2i(0, 5), c + Vector2i(0, 21)], ["murid"], "kita", 0.6)
	_ramai([c + Vector2i(-5, 0), c + Vector2i(5, 0)], ["murid", "anak"], "kita", 0.6)
	_catat("rumah", "kita", Rect2i(c - Vector2i(lahan, lahan), Vector2i(lahan * 2, lahan * 2)), c, [c + Vector2i(0, 21)])

## Puing yang bisa digusur: petaknya bukan bangunan padat melainkan benda O.PUING (lihat World.rapikan_rumah).
func _puing(art: String, x: int, y: int) -> void:
	var r := Rect2i(Vector2i(x, y + 1 - _tap(art).y), _tap(art))
	W.buildings.append({"art": art, "pos": Vector2((r.position.x + r.size.x * 0.5) * 16.0, r.end.y * 16.0), "puing": r})
	for yy in range(r.position.y - 1, r.end.y + 1):
		for xx in range(r.position.x - 1, r.end.x + 1):
			keep[yy * N + xx] = 1
			if r.has_point(Vector2i(xx, yy)): obj[yy * N + xx] = W.O.PUING
