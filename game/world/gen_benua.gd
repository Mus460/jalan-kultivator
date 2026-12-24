extends "res://world/situs.gd"
## Satu daerah benua Nine Provinces. Medan dasar adalah fungsi koordinat benua (noise digeser menurut letak daerah), jadi dua daerah
## bertetangga selalu cocok di garis batasnya; ciri tiap daerah (RUPA) dan situsnya hanya mengubah bagian dalam.
## Pintu jalan dan penyeberangan sungai tiap batas dihitung dari batas itu sendiri, sehingga kedua sisi mendapat titik yang sama.
const D := preload("res://logic/data.gd")
const BAUR := 26.0       # petak dari batas tempat dua bioma bercampur
const DALAM := 24.0      # ciri daerah mulai muncul sejauh ini dari batas
## dasar m, bukit, punggung gunung, dataran batu, bukit pasir
const BENTUK := {
	"gunung": [4.0, 3.0, 9.5, 0.0, 0.0], "salju": [3.3, 3.0, 5.0, 0.0, 0.0], "bintang": [3.6, 2.4, 1.5, 4.4, 0.0], "pasir": [2.3, 1.0, 0.0, 2.6, 2.8], "padang": [2.7, 1.7, 0.0, 0.0, 0.0],
	"awan": [3.1, 2.6, 2.6, 0.0, 0.0], "rimba": [2.9, 3.2, 1.5, 1.6, 0.0], "api": [3.2, 2.4, 5.0, 1.8, 0.0], "bambu": [2.6, 2.3, 1.0, 0.0, 0.0],
}
## Ciri tiap daerah. medan: puncak kawah jurang ngarai teras pilar bukit rata rawa mesa punggung akar gumuk keping hutan | danau: jari-jari | beku | pulau (situs di tengah danau) | lava | kebun: pohon berbaris | hias
const RUPA := {
	"w00": {"medan": ["pilar", "punggung"], "hias": ["b_karst_kecil"]}, "w10": {"medan": ["puncak"]}, "w20": {"medan": ["ngarai"]}, "w30": {"medan": ["punggung", "bukit"], "danau": 16, "beku": true, "hias": ["b_pilar_es", "b_patung_es"]},
	"w40": {"medan": ["puncak"], "danau": 12, "beku": true, "hias": ["b_pilar_es"]}, "w50": {"medan": ["rata"], "danau": 11, "beku": true}, "w60": {"medan": ["bukit"], "danau": 10}, "w70": {"medan": ["kawah"], "hias": ["b_langit_pilar2"]},
	"w80": {"medan": ["teras", "mesa"]},
	"w01": {"medan": ["ngarai", "bukit"]}, "w11": {"medan": ["punggung"]}, "w21": {"medan": ["jurang", "pilar"], "danau": 11, "hias": ["b_karst_kecil", "b_karst"]}, "w31": {"medan": ["hutan", "bukit"]},
	"w41": {"medan": ["rata"], "danau": 27, "beku": true}, "w51": {"medan": ["rata", "keping"], "danau": 9, "beku": true}, "w61": {"medan": ["teras"]}, "w71": {"medan": ["mesa"]}, "w81": {"medan": ["bukit"], "danau": 9},
	"w02": {"medan": ["gumuk"], "hias": ["b_kapal", "b_unta"]}, "w12": {"medan": ["ngarai", "mesa"]}, "w22": {"medan": ["rata"], "kebun": "oak"}, "w32": {"medan": ["puncak", "hutan"]}, "w42": {"medan": ["ngarai"]},
	"w52": {"medan": ["mesa", "bukit"], "danau": 10}, "w62": {"medan": ["rawa"]}, "w72": {"medan": ["bukit", "teras"]}, "w82": {"medan": ["bukit", "rawa"]},
	"w03": {"medan": ["mesa", "gumuk"], "hias": ["b_rusuk4", "b_unta"]}, "w13": {"medan": ["gumuk"], "danau": 13}, "w23": {"medan": ["rata"], "kebun": "peach"}, "w33": {"medan": ["rata"], "kebun": "peach"}, "w43": {"medan": ["bukit"], "danau": 9},
	"w53": {"medan": ["bukit"], "danau": 8}, "w63": {"medan": ["rumah"]}, "w73": {"medan": ["bukit"], "danau": 10}, "w83": {"medan": ["bukit"]},
	"w04": {"medan": ["keping", "rata"], "hias": ["b_langit_pilar3"]}, "w14": {"medan": ["ngarai"], "hias": ["b_pilar", "b_rusuk1"]}, "w24": {"medan": ["hutan", "punggung"]}, "w34": {"medan": ["hutan"], "danau": 12}, "w44": {"medan": ["ngarai"], "lava": 0.5},
	"w54": {"medan": ["jurang"], "lava": 1.0}, "w64": {"medan": ["punggung", "teras"], "hias": ["b_pedang_1", "b_pedang_3"]}, "w74": {"medan": ["rata", "rawa"], "kebun": "bamboo"}, "w84": {"medan": ["rawa"]},
	"w05": {"medan": ["rata"], "hias": ["b_rusuk1", "b_rusuk2", "b_rusuk3", "b_ruas"]}, "w15": {"medan": ["gumuk", "mesa"], "hias": ["b_unta"]}, "w25": {"medan": ["punggung", "hutan"]}, "w35": {"medan": ["hutan", "akar"]}, "w45": {"medan": ["bukit"], "lava": 0.6},
	"w55": {"medan": ["mesa", "kawah"], "lava": 0.8}, "w65": {"medan": ["rata"], "danau": 46, "pulau": true}, "w75": {"medan": ["bukit"], "danau": 11}, "w85": {"medan": ["bukit"], "danau": 9},
	"w06": {"medan": ["jurang"], "danau": 46, "pulau": true, "hias": ["b_langit_pilar", "b_langit_pilar2"]}, "w16": {"medan": ["bukit"], "kebun": "dead", "hias": ["b_langit_pilar2"]}, "w26": {"medan": ["akar"]}, "w36": {"medan": ["hutan"], "danau": 40, "pulau": true, "hias": ["b_pilar"]},
	"w46": {"medan": ["puncak"], "lava": 1.0}, "w56": {"medan": ["keping"], "lava": 0.5}, "w66": {"medan": ["teras"], "lava": 0.5}, "w76": {"medan": ["teras"], "kebun": "bamboo"}, "w86": {"medan": ["rawa", "rata"]},
}
## Sungai: tiap daerah mengalir ke satu tetangga, atau ke laut di satu sisi.
const ALIR := {
	"w31": "w32", "w32": "w33", "w22": "w23", "w23": "w33", "w51": "w52", "w52": "w53", "w53": "w43", "w43": "w33", "w33": "w34", "w34": "w35", "w35": "w36", "w36": "selatan",
	"w61": "w62", "w62": "w72", "w72": "w82", "w82": "timur", "w71": "w81", "w81": "timur", "w73": "w83", "w83": "timur", "w64": "w74", "w74": "w84", "w84": "timur", "w65": "w75", "w75": "w85", "w85": "timur", "w76": "w86", "w86": "selatan",
	"w21": "w11", "w12": "w11", "w11": "w01", "w01": "barat", "w24": "w25", "w25": "w26", "w26": "selatan", "w16": "w06", "w06": "barat", "w41": "w40", "w40": "utara", "w50": "utara", "w60": "utara",
}
const ARAH := {"barat": Vector2i(-1, 0), "timur": Vector2i(1, 0), "utara": Vector2i(0, -1), "selatan": Vector2i(0, 1)}
const LAWAN := {"barat": "timur", "timur": "barat", "utara": "selatan", "selatan": "utara"}
const POHON := {"oak": 1, "peach": 13, "bamboo": 3, "dead": 5}
## Pohon per bioma: tanah -> [peluang dasar, tambahan di rumpun, batas, [[jenis pohon, peluang kumulatif]]]
const TUMBUH := {
	"gunung": {1: [0.03, 0.5, 0.2, [[2, 0.8], [1, 1.0]]], 2: [0.22, 0.45, 0.38, [[2, 0.85], [5, 1.0]]], 3: [0.05, 0.2, 0.2, [[4, 1.0]]], 4: [0.01, 0.1, 0.06, [[5, 1.0]]]},
	"salju": {3: [0.06, 0.4, 0.28, [[4, 0.92], [5, 1.0]]], 2: [0.26, 0.45, 0.42, [[4, 0.75], [2, 1.0]]], 4: [0.0, 0.08, 0.05, [[5, 1.0]]]},
	"bintang": {1: [0.02, 0.45, 0.2, [[13, 0.5], [2, 1.0]]], 2: [0.2, 0.45, 0.36, [[2, 0.7], [13, 1.0]]]},
	"pasir": {0: [0.004, 0.12, 0.05, [[2, 0.6], [5, 1.0]]], 1: [0.12, 0.4, 0.3, [[1, 0.6], [2, 0.85], [13, 1.0]]], 2: [0.05, 0.2, 0.14, [[5, 0.6], [2, 1.0]]]},
	"padang": {1: [0.018, 0.4, 0.16, [[1, 0.8], [13, 1.0]]], 2: [0.24, 0.45, 0.4, [[1, 0.85], [2, 1.0]]]},
	"awan": {1: [0.022, 0.45, 0.18, [[1, 0.5], [13, 0.8], [2, 1.0]]], 2: [0.22, 0.45, 0.38, [[2, 0.55], [1, 1.0]]], 11: [0.3, 0.8, 0.46, [[3, 1.0]]]},
	"rimba": {1: [0.06, 0.5, 0.26, [[1, 0.9], [2, 1.0]]], 2: [0.3, 0.45, 0.46, [[1, 0.8], [2, 0.95], [5, 1.0]]], 11: [0.34, 0.8, 0.5, [[3, 1.0]]]},
	"api": {5: [0.03, 0.14, 0.12, [[5, 1.0]]], 1: [0.05, 0.3, 0.2, [[5, 0.6], [2, 1.0]]], 2: [0.14, 0.3, 0.26, [[5, 0.7], [2, 1.0]]]},
	"bambu": {11: [0.34, 0.9, 0.5, [[3, 1.0]]], 1: [0.03, 0.4, 0.18, [[13, 0.5], [3, 1.0]]], 2: [0.2, 0.4, 0.36, [[1, 0.6], [3, 1.0]]]},
}
## Tempat kisah yang tidak punya situs sendiri: [bangunan penandanya, letak]. letak: jauh | air | pantai | jembatan | markas | pasar | gang. Yang tidak tercantum = tanah lapang yang jauh.
const TANDA := {
	"menara_lonceng": ["b_langit_lonceng", "pantai"], "sumur_pantai": ["b_k_sumur", "pantai"], "tebing_sup": ["b_k_gubuk", "pantai"], "pondok_alang": ["b_k_gubuk", "air"], "tepi_lumpur": ["", "air"], "tiang_kedua": ["b_k_panji", "air"],
	"tengah_jembatan": ["", "jembatan"], "genderang_besar": ["b_k_paviliun", "jauh"], "balkon_es": ["b_pilar_es", "markas"], "atap_jiu": ["", "pasar"], "dapur_gang": ["", "gang"], "bangku_bambu": ["b_bambu", "jauh"], "tenda_asing": ["b_k_tenda", "jauh"],
}
const TERBANGUN := ["ibukota", "kota", "pelabuhan", "rumah", "markas", "benteng", "desa", "tambang", "kuil", "reruntuhan"]      # yang utama lebih dulu
const UKURAN := {"ibukota": Vector2i(52, 46), "kota": Vector2i(37, 29), "pelabuhan": Vector2i(32, 24), "desa": Vector2i(17, 14), "benteng": Vector2i(24, 18), "tambang": Vector2i(16, 12), "kuil": Vector2i(15, 13), "reruntuhan": Vector2i(17, 14), "rumah": Vector2i(30, 30)}
const SUDUT: Array[Vector2] = [Vector2(62, 62), Vector2(194, 62), Vector2(62, 194), Vector2(194, 194), Vector2(128, 48), Vector2(128, 208), Vector2(48, 128), Vector2(208, 128)]

## Rupa tampilan per bioma yang dibaca modul gambar lewat INFO peta: warna air dan pengganti cuaca.
const TAMPIL := {
	"gunung": {"air": [Vector3(0.62, 0.80, 0.78), Vector3(0.40, 0.64, 0.68), Vector3(0.26, 0.50, 0.60), Vector3(0.19, 0.38, 0.52), Vector3(0.15, 0.28, 0.43), Vector3(0.12, 0.20, 0.35)], "cuaca": {"kabut": "berawan"}},
	"salju": {"air": [Vector3(0.62, 0.86, 0.92), Vector3(0.38, 0.68, 0.82), Vector3(0.22, 0.48, 0.70), Vector3(0.13, 0.32, 0.55), Vector3(0.09, 0.21, 0.42), Vector3(0.06, 0.13, 0.30)], "cuaca": {"hujan": "salju", "badai": "salju"}},
	"bintang": {"air": [Vector3(0.58, 0.76, 0.90), Vector3(0.38, 0.56, 0.80), Vector3(0.27, 0.41, 0.70), Vector3(0.21, 0.30, 0.58), Vector3(0.17, 0.22, 0.48), Vector3(0.13, 0.15, 0.38)], "cuaca": {"berawan": "cerah"}},
	"pasir": {"air": [Vector3(0.62, 0.90, 0.78), Vector3(0.36, 0.80, 0.74), Vector3(0.20, 0.66, 0.68), Vector3(0.13, 0.51, 0.60), Vector3(0.11, 0.38, 0.51), Vector3(0.10, 0.27, 0.41)], "cuaca": {"berawan": "cerah", "hujan": "debu", "badai": "debu", "kabut": "cerah"}},
	"awan": {"cuaca": {"berawan": "kabut"}},
	"rimba": {"air": [Vector3(0.52, 0.72, 0.56), Vector3(0.32, 0.58, 0.48), Vector3(0.20, 0.45, 0.42), Vector3(0.14, 0.34, 0.37), Vector3(0.11, 0.24, 0.31), Vector3(0.09, 0.17, 0.25)], "cuaca": {"berawan": "hujan"}},
	"api": {"air": [Vector3(0.78, 0.76, 0.56), Vector3(0.60, 0.62, 0.50), Vector3(0.44, 0.48, 0.45), Vector3(0.32, 0.35, 0.40), Vector3(0.24, 0.25, 0.34), Vector3(0.17, 0.17, 0.28)], "cuaca": {"hujan": "berawan", "badai": "debu", "kabut": "debu"}},
	"bambu": {"air": [Vector3(0.60, 0.88, 0.72), Vector3(0.36, 0.74, 0.62), Vector3(0.22, 0.58, 0.56), Vector3(0.16, 0.44, 0.50), Vector3(0.13, 0.32, 0.43), Vector3(0.10, 0.22, 0.34)], "cuaca": {"badai": "hujan"}},
}

var id := ""
var petak := Vector2i.ZERO          # letak daerah di benua
var tema := ""
var rupa := {}
var terbuka := {}                   # sisi yang punya tetangga -> id
var utama := {}                     # situs utama
var lain: Array[Dictionary] = []    # situs kedua, tempat cerita, altar
var danau: Array[Dictionary] = []   # {c, rx, ry, muka, dalam, beku}
var alur := PackedVector3Array()    # garis tengah sungai: x, y, muka air
var lebar := PackedFloat32Array()
var simpul := Vector2.ZERO          # tempat anak sungai bertemu
var rata: Array[Array] = []         # [pusat, setengah lebar, setengah tinggi, tinggi m, tepi]
var tumpu: Array[Vector2] = []      # titik yang sudah terpakai
var laut_paksa := false             # pelabuhan: garis pantai lurus di timur
var _n := {}
var _iri: Array[String] = []
var _bw := {}                       # indeks kolom/baris tetangga -> angka BENTUK

var _aula := 0      # dibaca di thread utama; generate() boleh berjalan di thread lain
func _init() -> void:
	var sekte := GS.get_node_or_null("/root/Sekte")
	if sekte and sekte.berdiri: _aula = sekte.bangunan.lv("aula")
	Denah.susun()      # hitungannya bersama; disiapkan sebelum pindah thread

func generate(seed_value: int) -> void:
	id = W.peta
	petak = Wil.sel(id)
	tema = Wil.bioma(id)
	rupa = RUPA[id]
	volcano = Vector2(-999, -999)
	W.bos.clear(); W.tempat.clear(); W.situs.clear(); W.masuk.clear(); W.medan.clear(); W.keramaian.clear()
	W.gerbang = Vector2.ZERO
	jl.resize(NN)
	halaman = {"salju": W.G.SNOW, "pasir": W.G.SAND, "api": W.G.ASH, "rimba": W.G.FOREST}.get(tema, W.G.GRASS)
	_seed = seed_value
	super(seed_value)
	if W == World: selesai()

## Bagian yang menyentuh modul lain: hanya di thread utama, sesudah dunia terpasang.
static func selesai() -> void:
	if World.peta != Wil.RUMAH: return
	GS.get_node("/root/Sekte").bangunan.pasang()
	World.rapikan_rumah()

func _noise(salt: int, freq: float, oct := 3) -> FastNoiseLite:
	var n := super(salt, freq, oct)
	n.offset = Vector3(petak.x * 256.0, petak.y * 256.0, 0.0)
	return n

# ---------- rencana daerah ----------
## Bilangan tetap milik satu batas: sama dilihat dari kedua sisi.
func _batas(a: Vector2i, sisi: String, apa: String) -> int:
	if sisi == "barat" or sisi == "utara": a += ARAH[sisi]; sisi = LAWAN[sisi]
	return absi(hash("%d|%d,%d|%s|%s" % [_seed, a.x, a.y, sisi, apa]))

## Petak pintu jalan dan penyeberangan sungai pada satu sisi, diukur sepanjang sisi itu.
func _pintu(sisi: String) -> int:
	return 66 + _batas(petak, sisi, "pintu") % 40 + (76 if _batas(petak, sisi, "belah") % 2 else 0)
func _arung(sisi: String) -> int:
	return 60 + _batas(petak, sisi, "arung") % 34 + (0 if _batas(petak, sisi, "belah") % 2 else 98)

func _di_sisi(sisi: String, sepanjang: float, ke_dalam: float) -> Vector2:
	match sisi:
		"barat": return Vector2(ke_dalam - 0.5, sepanjang)
		"timur": return Vector2(N - 0.5 - ke_dalam, sepanjang)
		"utara": return Vector2(sepanjang, ke_dalam - 0.5)
	return Vector2(sepanjang, N - 0.5 - ke_dalam)

static func _hilir(a: String) -> int:      # jumlah batas sampai ke laut
	var n := 1
	while not ARAH.has(ALIR[a]): a = ALIR[a]; n += 1
	return n
static func _hulu(a: String) -> int:       # banyaknya daerah yang menyumbang air
	var n := 1
	for b: String in ALIR: if ALIR[b] == a: n += _hulu(b)
	return n

func _rencana() -> void:
	for sisi: String in ARAH:
		var t := Wil.di(petak + ARAH[sisi])
		if t != "": terbuka[sisi] = t
	for q: Array in [["bukit", 2, 0.021, 3], ["ombak", 1, 0.014, 4], ["gunung", 3, 0.016, 2], ["batu", 17, 0.024, 2], ["celah", 4, 0.035, 1], ["goyang", 18, 0.022, 3], ["halus", 19, 0.075, 2]]: _n[q[0]] = _noise(q[1], q[2], q[3])
	_n.gunung.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	# situs utama di tengah, yang lain di sudut yang paling lapang
	var daftar: Array = []
	for j: String in TERBANGUN: for z: String in Wil.situs(id): if z.get_slice(":", 0) == j: daftar.append(z)
	var pemilik: String = Wil.W[id][3]
	for z: String in daftar:
		var jenis := z.get_slice(":", 0)
		var f := z.get_slice(":", 1) if ":" in z else ""
		if jenis == "markas" and not utama.is_empty() and utama.jenis in ["kota", "ibukota"]:      # kantor pusat di dalam kota
			utama["markas"] = f
			continue
		var kecil: bool = f != "" and preload("res://logic/sekte/data/faksi.gd").F[f].besar == "kecil"
		var u: Vector2i = UKURAN.get(jenis, Vector2i(20, 19) if kecil else Vector2i(29, 27))
		if jenis == "kota": u = KOTA[id].ukuran
		var t := {"jenis": jenis, "faksi_situs": f, "faksi": f if f != "" else pemilik, "kecil": kecil, "hw": u.x, "hh": u.y, "bioma": tema, "aula": 0}
		if utama.is_empty():
			t["c"] = Vector2i(128, 128) if jenis in ["rumah", "ibukota"] else Vector2i(128 + rng.randi_range(-9, 9), 130 + rng.randi_range(-8, 8))
			if jenis == "pelabuhan": t.c.x = 172; laut_paksa = true
			if jenis == "rumah": t.aula = _aula
			utama = t
		else: lain.append(t)
	tumpu.append(Vector2(utama.c))
	_rencana_air()
	var bekas: Array[Vector2] = SUDUT.duplicate()
	for t in lain: t["c"] = _sudut(bekas, Vector2(t.hw, t.hh).length())
	# tempat cerita dan altar urat roh di sudut yang tersisa
	for what: String in {"w82": ["gua_kabut"], "w16": ["sumur_bulan"]}.get(id, []): lain.append({"jenis": what, "hw": 8, "hh": 7, "c": _sudut(bekas, 9.0), "bioma": tema})
	for k in 3 + rng.randi() % 2:
		if bekas.is_empty(): break
		lain.append({"jenis": ["altar", "pos", "altar", "gubuk", "altar"][k], "hw": 6, "hh": 5, "c": _sudut(bekas, 8.0), "bioma": tema})
	if rupa.has("kebun"): lain.append({"jenis": "kebun", "hw": 17, "hh": 12, "c": _sudut(bekas, 18.0), "bioma": tema})
	for t in lain:      # tempat yang tidak kebagian lahan dilewati, kecuali situs dan cerita
		if t.jenis in ["altar", "pos", "gubuk", "kebun"] and t.c == Vector2i.ZERO: t["buang"] = true
	lain = lain.filter(func(t: Dictionary) -> bool: return not t.has("buang"))
	var hh := _tinggi_situs(Vector2(utama.c))
	if rupa.get("pulau", false): hh = maxf(1.6, danau[0].muka + 0.7)
	rata.append([Vector2(utama.c), utama.hw + 2.0, utama.hh + 2.0, hh, 9.0])
	for t in lain: rata.append([Vector2(t.c), t.hw + 1.0, t.hh + 1.0, _tinggi_situs(Vector2(t.c)), 7.0])

func _tinggi_situs(p: Vector2) -> float:
	var e := _dasar(p.x, p.y)
	e = _ciri(e, p.x, p.y)
	return clampf(e, 2.5, 8.2 if p == Vector2(utama.c) else 11.5)

## Ambil sudut yang paling jauh dari sungai, laut, pintu, dan situs lain; ZERO bila tak ada yang cukup lapang.
func _sudut(bekas: Array[Vector2], r: float) -> Vector2i:
	var best := -99.0
	var at := Vector2.ZERO
	for q in bekas:
		for z in 9:
			var p := q + Vector2(z % 3 - 1, z / 3 - 1) * 11.0
			var luang := _pantai(p.x, p.y) - r - 8.0
			luang = minf(luang, minf(minf(p.x, 255.0 - p.x), minf(p.y, 255.0 - p.y)) - r - 15.0)
			for t in tumpu: luang = minf(luang, p.distance_to(t) - r - (Vector2(utama.hw, utama.hh).length() * 0.88 if t == Vector2(utama.c) else 16.0))
			for k in range(0, alur.size(), 4): luang = minf(luang, p.distance_to(Vector2(alur[k].x, alur[k].y)) - r - 9.0)
			for w in danau: luang = minf(luang, p.distance_to(w.c) - r - w.rx - 7.0)
			for sisi: String in terbuka: luang = minf(luang, p.distance_to(_di_sisi(sisi, _pintu(sisi), 0.0)) - r - 14.0)
			if luang > best:
				best = luang
				at = p
	if r < 12.0 and best < 0.0: return Vector2i.ZERO
	tumpu.append(at)
	bekas.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_to(at) > b.distance_to(at))
	if not bekas.is_empty(): bekas.pop_back()
	return Vector2i(at)

# ---------- sungai ----------
func _rencana_air() -> void:
	var r_situs := Vector2(utama.hw, utama.hh).length() * 0.92
	var pulau: bool = rupa.get("pulau", false)
	var muka := 1.9
	if ALIR.has(id): muka = 0.35 * (_hilir(id) - 1) + 0.18
	if rupa.has("danau"):
		var r: float = rupa.danau
		var w := {"c": Vector2(utama.c), "rx": r, "ry": r * 0.92, "muka": muka, "dalam": 2.0, "beku": rupa.get("beku", false)}
		if not pulau:
			w.ry = r * rng.randf_range(0.7, 0.85)
			var best := -99.0
			for q: Vector2 in SUDUT + [Vector2(80, 60), Vector2(176, 196)]:
				var p := q.lerp(Vector2(128, 128), clampf((r - 14.0) / 60.0, 0.0, 0.25))
				var l := minf(p.distance_to(Vector2(utama.c)) - r_situs - r, 12.0) + minf(_pantai(p.x, p.y) - r - 10.0, 6.0) + rng.randf() * 4.0
				if l > best: best = l; w.c = p
			if id == "w53": w.c = Vector2(utama.c) + Vector2(0, 40)
			tumpu.append(w.c)
		danau.append(w)
	if not ALIR.has(id): return
	var keluar: String = ALIR[id]
	var sisi_keluar := keluar
	if not ARAH.has(keluar): for z: String in terbuka: if terbuka[z] == keluar: sisi_keluar = z
	var laut := ARAH.has(keluar)
	var muka_keluar := 0.35 * (_hilir(id) - 1)
	var hulu: Array = []
	for z: String in terbuka: if ALIR.get(terbuka[z], "") == id: hulu.append(z)
	var c := Vector2(utama.c)
	var kaki := _di_sisi(sisi_keluar, _arung(sisi_keluar), 18.0)
	# simpul: titik di luar situs yang paling searah
	var calon: Array[Vector2] = []
	for k in 16: calon.append(c + Vector2.from_angle(k * TAU / 16.0) * (r_situs + 13.0))
	calon = calon.filter(func(p: Vector2) -> bool: return p.x > 34 and p.y > 34 and p.x < 222 and p.y < 222 and _pantai(p.x, p.y) > 14.0)
	var asal := _di_sisi(hulu[0], _arung(hulu[0]), 18.0) if not hulu.is_empty() else Vector2.ZERO
	if pulau: simpul = c
	elif not danau.is_empty() and rupa.danau >= 11: simpul = danau[0].c
	else:
		var best := 1e9
		for p in calon:
			var l := _panjang(p, kaki, c, r_situs + 7.0) + (_panjang(asal, p, c, r_situs + 7.0) if asal != Vector2.ZERO else -p.distance_to(kaki) * 1.6)
			if l < best: best = l; simpul = p
	var l0 := _lebar(id)
	for z: String in hulu:
		var mulai := _di_sisi(z, _arung(z), -8.0)
		var masuk := _di_sisi(z, _arung(z), 18.0)
		_garis([mulai, _di_sisi(z, _arung(z), 6.0), masuk] + _belok(masuk, simpul, c, r_situs + 9.0, calon) + [simpul], 0.35 * _hilir(id), muka, _lebar(terbuka[z]), l0)
	if hulu.is_empty() and not danau.is_empty() and rupa.danau >= 11: pass      # danau itu sendiri mata airnya
	elif hulu.is_empty(): _garis([simpul + (simpul - kaki).normalized().rotated(0.7) * 22.0, simpul], muka + 0.1, muka, 1.7, l0)
	var ekor := _di_sisi(sisi_keluar, _arung(sisi_keluar), -8.0)
	_garis([simpul] + _belok(simpul, kaki, c, r_situs + 9.0, calon) + [kaki, _di_sisi(sisi_keluar, _arung(sisi_keluar), 6.0), ekor], muka, 0.0 if laut else muka_keluar, l0, l0)

static func _lebar(a: String) -> float: return minf(1.7 + 0.28 * _hulu(a), 3.6)

func _panjang(a: Vector2, b: Vector2, c: Vector2, r: float) -> float:
	var q := Geometry2D.get_closest_point_to_segment(c, a, b)
	return a.distance_to(b) + maxf(0.0, r - q.distance_to(c)) * 30.0

## Titik antara supaya garis a-b memutari situs.
func _belok(a: Vector2, b: Vector2, c: Vector2, r: float, calon: Array[Vector2]) -> Array:
	if b == c or a == c or _panjang(a, b, c, r) < a.distance_to(b) + 1.0: return []
	var best := _panjang(a, b, c, r)
	var out := []
	for p in calon:
		var satu := _panjang(a, p, c, r - 6.0) + _panjang(p, b, c, r - 6.0)
		if satu < best: best = satu; out = [p]
		for q in calon:
			var dua := _panjang(a, p, c, r - 6.0) + _panjang(p, q, c, r - 6.0) + _panjang(q, b, c, r - 6.0)
			if dua < best: best = dua; out = [p, q]
	return out

## Lengkung halus lewat titik-titik itu; muka air turun rata di bagian tengah dan datar di kedua ujung.
func _garis(t: Array, m0: float, m1: float, l0: float, l1: float) -> void:
	var titik := PackedVector2Array()
	for k in t.size() - 1:
		var a: Vector2 = t[maxi(k - 1, 0)]; var b: Vector2 = t[k]; var c: Vector2 = t[k + 1]; var d: Vector2 = t[mini(k + 2, t.size() - 1)]
		if a == b: a = b * 2.0 - c
		if d == c: d = c * 2.0 - b
		var l := b.distance_to(c)
		var n := maxi(1, int(l * 1.3))
		for z in n: titik.append(b.cubic_interpolate_in_time(c, a, d, float(z) / n, l, -a.distance_to(b), l + c.distance_to(d)))      # menurut jarak: ruas pendek di tepi tidak melilit
	titik.append(t[-1])
	for k in titik.size():
		var p := titik[k]
		var tepi := minf(minf(p.x, p.y), minf(255.0 - p.x, 255.0 - p.y))
		var kuat := 8.0 * smoothstep(18.0, 40.0, tepi) * smoothstep(0.0, 26.0, p.distance_to(simpul)) * smoothstep(0.0, 24.0, p.distance_to(Vector2(utama.c)) - Vector2(utama.hw, utama.hh).length())
		p += Vector2(_n.goyang.get_noise_2d(p.x + 700.0, p.y), _n.goyang.get_noise_2d(p.x, p.y + 700.0)) * kuat
		var f := float(k) / (titik.size() - 1)
		alur.append(Vector3(p.x, p.y, lerpf(m0, m1, smoothstep(0.2, 0.75, f))))
		lebar.append(lerpf(l0, l1, f))

# ---------- medan ----------
## Jarak ke garis pantai benua, petak; besar sekali di pedalaman.
func _pantai(x: float, y: float) -> float:
	var g := Vector2(petak.x * 256.0 + x, petak.y * 256.0 + y)
	var d := minf(minf(g.x, g.y), minf(Wil.LEBAR * 256.0 - 1.0 - g.x, Wil.TINGGI * 256.0 - 1.0 - g.y))
	if d > 90.0: return 90.0
	var m := minf(d - 24.0 + _n.ombak.get_noise_2d(x, y) * 30.0, d - 7.0)
	if laut_paksa and x > 140.0: m = lerpf(m, 212.0 - x, smoothstep(44.0, 34.0, absf(y - 130.0)))
	return m

func _angka(x: float, y: float) -> Array:
	var kx := 0
	var ky := 0
	var fx_ := 0.0
	var fy_ := 0.0
	if x < BAUR and petak.x > 0: kx = -1; fx_ = 0.5 * smoothstep(BAUR, 0.0, x + 0.5)
	elif x > 255.0 - BAUR and petak.x < Wil.LEBAR - 1: kx = 1; fx_ = 0.5 * smoothstep(BAUR, 0.0, 255.5 - x)
	if y < BAUR and petak.y > 0: ky = -1; fy_ = 0.5 * smoothstep(BAUR, 0.0, y + 0.5)
	elif y > 255.0 - BAUR and petak.y < Wil.TINGGI - 1: ky = 1; fy_ = 0.5 * smoothstep(BAUR, 0.0, 255.5 - y)
	var a: Array = _bw[Vector2i.ZERO]
	if kx == 0 and ky == 0: return a
	var b: Array = _bw[Vector2i(kx, 0)]
	var c: Array = _bw[Vector2i(0, ky)]
	var d: Array = _bw[Vector2i(kx, ky)]
	var out := [0.0, 0.0, 0.0, 0.0, 0.0]
	for k in 5: out[k] = lerpf(lerpf(a[k], b[k], fx_), lerpf(c[k], d[k], fx_), fy_)
	return out

## Medan yang sama dilihat dari daerah mana pun, sebelum ciri daerah dan situs.
func _dasar(x: float, y: float) -> float:
	var a := _angka(x, y)
	var hl: float = _n.bukit.get_noise_2d(x, y)
	var e: float = a[0] + hl * a[1] + maxf(0.0, hl - 0.2) * a[1] * 2.4
	if a[2] > 0.0: e += a[2] * maxf(0.0, _n.gunung.get_noise_2d(x, y)) * smoothstep(-0.35, 0.3, hl)
	if a[3] > 0.0: e += a[3] * smoothstep(0.20, 0.32, _n.batu.get_noise_2d(x, y))
	if a[4] > 0.0:
		var f := fposmod((petak.y * 256.0 + y + (petak.x * 256.0 + x) * 0.42 + _n.goyang.get_noise_2d(x, y) * 30.0) / 21.0, 1.0)
		e += a[4] * (smoothstep(0.0, 0.74, f) if f < 0.74 else smoothstep(1.0, 0.74, f))
	return maxf(e, 1.3)

func _ciri(e: float, x: float, y: float) -> float:
	var tepi := minf(minf(x if petak.x > 0 else 99.0, y if petak.y > 0 else 99.0), minf(255.0 - x if petak.x < Wil.LEBAR - 1 else 99.0, 255.0 - y if petak.y < Wil.TINGGI - 1 else 99.0))
	if tepi > 98.0: tepi = 60.0
	var k := smoothstep(DALAM - 12.0, DALAM + 12.0, tepi + _n.goyang.get_noise_2d(x + 90.0, y) * 44.0) * smoothstep(0.0, 14.0, tepi)
	if utama.jenis == "rumah": k = maxf(k, smoothstep(113.0, 101.0, Vector2(x, y).distance_to(utama.c)))
	if k <= 0.0: return e
	var a := e
	var c := Vector2(utama.c)
	var p := Vector2(x, y)
	var hl: float = _n.bukit.get_noise_2d(x, y)
	var w: float = _n.goyang.get_noise_2d(x, y)
	for f: String in rupa.medan:
		match f:
			"puncak": e = maxf(e, 3.0 + 18.0 * (1.0 - p.distance_to(c + Vector2(0, -62)) / 62.0) + hl * 5.0)
			"kawah":
				var r := p.distance_to(Vector2(196, 74) if c.x < 170 else Vector2(66, 74)) + w * 6.0
				if r < 46.0: e = lerpf(e, 1.8 if r < 17.0 else lerpf(1.8, 11.5, smoothstep(17.0, 27.0, r)), smoothstep(46.0, 30.0, r))
			"jurang": e = maxf(2.2, 2.4 + 15.0 * smoothstep(0.95, 1.9, ((p - c) / Vector2(utama.hw + 12.0, utama.hh + 12.0)).length() + w * 0.35))
			"ngarai":
				var tegak := hash(id) % 2 == 0
				var d := absf((x - c.x if tegak else y - c.y) + 20.0 * sin((y if tegak else x) * 0.035 + hash(id) % 6) + w * 14.0)
				e = maxf(minf(e, 3.0), 10.5 * smoothstep(maxf(utama.hh, 16.0) + 2.0, maxf(utama.hh, 16.0) + 20.0, d))
			"teras": e = lerpf(e, 2.4 + 12.5 * clampf((186.0 - y + w * 34.0) / 150.0, 0.0, 1.0), 0.85)
			"pilar": e += 9.0 * smoothstep(0.26, 0.36, _n.halus.get_noise_2d(x, y))
			"bukit": e += hl * 4.5
			"rata": e = lerpf(e, 2.7 + hl * 0.8, 0.8)
			"rawa": e = lerpf(e, 2.0 + hl * 0.7, 0.85)
			"mesa": e += 4.6 * smoothstep(0.14, 0.24, _n.batu.get_noise_2d(x + 400.0, y))
			"punggung": e += 9.0 * smoothstep(0.35, 0.75, _n.gunung.get_noise_2d(x + 300.0, y + 300.0))
			"akar": e += 6.0 * smoothstep(0.80, 0.93, cos((p - c).angle() * 7.0 + p.distance_to(c) * 0.035 + w * 1.4)) * smoothstep(100.0, 70.0, p.distance_to(c))
			"gumuk":
				var g := fposmod((y * 0.9 + x * 0.5 + w * 44.0) / 30.0, 1.0)
				e += 3.6 * (smoothstep(0.0, 0.7, g) if g < 0.7 else smoothstep(1.0, 0.7, g))
			"keping": e += 4.8 * smoothstep(0.22, 0.27, _n.halus.get_noise_2d(x * 1.4, y * 1.4))
			"rumah":
				var d := p.distance_to(c) + w * 5.0
				e = lerpf(minf(e, 6.6), 6.6, smoothstep(112.0, 101.0, d))
	return lerpf(a, e, k)

func _shape() -> void:
	for y in range(-1, 2): for x in range(-1, 2): _bw[Vector2i(x, y)] = BENTUK[Wil.bioma(Wil.di((petak + Vector2i(x, y)).clamp(Vector2i.ZERO, Vector2i(Wil.LEBAR - 1, Wil.TINGGI - 1))))]
	_rencana()
	var celah: FastNoiseLite = _n.celah
	var pintu: Array = []
	for sisi: String in terbuka:
		var p := _di_sisi(sisi, _pintu(sisi), 0.0)
		pintu.append([p, clampf(_dasar(p.x, p.y), 2.0, 4.4)])
	# jarak ke garis tengah sungai
	var ds := PackedFloat32Array(); ds.resize(NN); ds.fill(99.0)
	var ms := PackedFloat32Array(); ms.resize(NN)
	var ls := PackedFloat32Array(); ls.resize(NN)
	var ax := PackedFloat32Array(); ax.resize(NN)
	var ay := PackedFloat32Array(); ay.resize(NN)
	for k in alur.size():
		var a := alur[k]
		var b := alur[mini(k + 1, alur.size() - 1)]
		var arah := Vector2(b.x - a.x, b.y - a.y).limit_length(1.0) if k + 1 < alur.size() and Vector2(b.x - a.x, b.y - a.y).length() < 4.0 else Vector2(a.x - alur[maxi(k - 1, 0)].x, a.y - alur[maxi(k - 1, 0)].y).limit_length(1.0)
		for y in range(maxi(0, int(a.y) - 11), mini(N, int(a.y) + 12)):
			for x in range(maxi(0, int(a.x) - 11), mini(N, int(a.x) + 12)):
				if rupa.get("pulau", false) and absf(x - utama.c.x) < utama.hw + 3.0 and absf(y - utama.c.y) < utama.hh + 3.0: continue      # sungai berhenti di danau, tidak menembus pulaunya
				var d := sqrt((x - a.x) * (x - a.x) + (y - a.y) * (y - a.y))
				var i := y * N + x
				if d < ds[i]: ds[i] = d; ms[i] = a.z; ls[i] = lebar[k]; ax[i] = arah.x; ay[i] = arah.y
	for y in N:
		for x in N:
			var i := y * N + x
			var m := _pantai(x, y)
			if m < 0.0:
				s[i] = maxf(-7.0, m * 0.17)
				h[i] = s[i]
				continue
			var e := _ciri(_dasar(x, y), x, y)
			var goyang := maxf(0.0, _n.halus.get_noise_2d(x, y))
			if m < 90.0: e = maxf(0.1 * minf(m, 8.0) + (e - 0.8) * smoothstep(3.0, 24.0, m), 0.08 * minf(m, 8.0) + 0.06)
			for q: Array in pintu:
				var d: float = q[0].distance_to(Vector2(x, y))
				if d < 17.0: e = lerpf(e, q[1], smoothstep(17.0, 8.0, d))
			for q: Array in rata:
				var g: float = Vector2(maxf(0.0, absf(x - q[0].x) - q[1]), maxf(0.0, absf(y - q[0].y) - q[2])).length() + goyang * q[4] * 0.5
				if g < q[4] and m > 2.0: e = lerpf(e, minf(q[3], 0.3 + m * 0.35), smoothstep(q[4], 0.0, g))
			for w in danau:
				var q: float = ((Vector2(x, y) - w.c) / Vector2(w.rx + 9.0, w.ry + 9.0)).length()
				if q < 1.25 and not (rupa.get("pulau", false) and q < 0.8): e = lerpf(e, minf(e, w.muka + 0.8), smoothstep(1.25, 0.95, q))
			if ds[i] < 11.0: e = minf(e, ms[i] + 0.5 + maxf(0.0, ds[i] - ls[i] - 1.0) * 0.6)
			s[i] = e
			var t := e * 0.6
			if e >= TIER0:
				var k := floorf((e - TIER0) / TIER)
				t = TIER0 + k * TIER + (e - TIER0 - k * TIER) * 0.35
			h[i] = maxf(0.1, lerpf(t, e * 0.9, smoothstep(0.2, 0.45, celah.get_noise_2d(x, y))))
	_isi_air(ds, ms, ls, ax, ay)

func _lakes() -> void: pass
func _flood() -> void: pass
func _rivers() -> void: pass

## Laut, danau, sungai, dan tanggul landai di sekitarnya.
func _isi_air(ds: PackedFloat32Array, ms: PackedFloat32Array, ls: PackedFloat32Array, ax: PackedFloat32Array, ay: PackedFloat32Array) -> void:
	var goyang := _noise(5, 0.07, 2)
	var tepi_m := PackedFloat32Array(); tepi_m.resize(NN); tepi_m.fill(-1.0)
	var tepi_d := PackedFloat32Array(); tepi_d.resize(NN); tepi_d.fill(99.0)
	var pulau: bool = rupa.get("pulau", false)
	for i in NN: if s[i] < 0.0: water[i] = -h[i]
	if "rawa" in rupa.medan:      # telaga kecil berserakan
		for k in 60:
			var p := Vector2(rng.randf_range(32, 224), rng.randf_range(32, 224))
			var r := rng.randf_range(3.0, 7.5)
			if tumpu.any(func(q: Vector2) -> bool: return q.distance_to(p) < r + (Vector2(utama.hw, utama.hh).length() + 5.0 if q == Vector2(utama.c) else 21.0)) or _pantai(p.x, p.y) < r + 8.0 or ds[int(p.y) * N + int(p.x)] < 10.9: continue
			if danau.any(func(w: Dictionary) -> bool: return w.c.distance_to(p) < w.rx + r + 5.0): continue
			var bawah := 99.0
			for z in 12:
				var q := p + Vector2.from_angle(z * TAU / 12.0) * (r + 2.0)
				bawah = minf(bawah, h[int(q.y) * N + int(q.x)])
			danau.append({"c": p, "rx": r, "ry": r * rng.randf_range(0.7, 1.0), "muka": maxf(0.3, bawah - 0.15), "dalam": 0.8, "beku": false})
	for w in danau:
		lakes.append(Vector3(w.c.x, w.c.y, w.rx))
		for y in range(maxi(6, int(w.c.y - w.ry * 1.5) - 2), mini(N - 6, int(w.c.y + w.ry * 1.5) + 3)):
			for x in range(maxi(6, int(w.c.x - w.rx * 1.5) - 2), mini(N - 6, int(w.c.x + w.rx * 1.5) + 3)):
				var q: float = ((Vector2(x, y) - w.c) / Vector2(w.rx, w.ry)).length() + goyang.get_noise_2d(x, y) * 0.4
				var i := y * N + x
				if q >= 1.0 or water[i] > 0.0: continue
				if pulau and w == danau[0]:
					var g := Vector2(maxf(0.0, absf(x - utama.c.x) - utama.hw - 2.0), maxf(0.0, absf(y - utama.c.y) - utama.hh - 2.0)).length() + goyang.get_noise_2d(x + 80, y) * 2.0
					if g < 1.5: continue
					lake[i] = clampf(minf(1.0 - q, g * 0.12), 0.01, 1.0)
				else: lake[i] = clampf(1.0 - q, 0.01, 1.0)
				water[i] = 0.2 + w.dalam * lake[i]
				h[i] = w.muka - water[i]
				if w.beku: W.ice[i] = 1e9
				tepi_m[i] = w.muka
	for i in NN:
		if ds[i] > ls[i] or s[i] < 0.0 or lake[i] > 0.0: continue
		var dep := 0.22 + (0.25 + 0.27 * ls[i]) * (1.0 - ds[i] / (ls[i] + 0.4))
		water[i] = dep
		h[i] = ms[i] - dep
		river[i] = 1
		var laju := 38.0 * (1.0 - 0.45 * ds[i] / ls[i])
		fx[i] = ax[i] * laju
		fy[i] = ay[i] * laju
		tepi_m[i] = ms[i]
	# tanggul: darat di dekat air tidak pernah lebih rendah dari mukanya
	for y in range(1, N - 1):
		for x in range(1, N - 1):
			var i := y * N + x
			if water[i] <= 0.0 or tepi_m[i] < 0.0 or (water[i - 1] > 0.0 and water[i + 1] > 0.0 and water[i - N] > 0.0 and water[i + N] > 0.0): continue
			for yy in range(maxi(-4, -y), mini(5, N - y)):
				for xx in range(maxi(-4, -x), mini(5, N - x)):
					var j := i + yy * N + xx
					var d := sqrt(xx * xx + yy * yy)
					if water[j] <= 0.0 and d < tepi_d[j]: tepi_d[j] = d; tepi_m[j] = tepi_m[i]
	for i in NN:
		if water[i] > 0.0: continue
		if tepi_d[i] < 5.0: h[i] = clampf(h[i], tepi_m[i] + 0.14, maxf(tepi_m[i] + 0.2 + tepi_d[i] * 0.75, 0.2))
		h[i] = maxf(h[i], 0.12)

# ---------- bioma ----------
func _biomes() -> void:
	var gx := _noise(7, 0.03, 3)
	var hutan := _noise(8, 0.019, 3)
	var bercak := _noise(9, 0.06, 2)
	var tetangga := {}
	for y in range(-1, 2): for x in range(-1, 2): tetangga[Vector2i(x, y)] = Wil.bioma(Wil.di((petak + Vector2i(x, y)).clamp(Vector2i.ZERO, Vector2i(Wil.LEBAR - 1, Wil.TINGGI - 1))))
	var lebat := 0.22 if "hutan" in rupa.medan else 0.0
	var G := W.G
	for y in N:
		for x in N:
			var i := y * N + x
			if water[i] > 0.0:
				ground[i] = G.SEABED
				continue
			var pt := bercak.get_noise_2d(x, y)
			var wd := hutan.get_noise_2d(x, y)
			var b := tema
			if x < 24 or y < 24 or x > 231 or y > 231:      # garis bioma berkelok, sama dari kedua sisi
				var g := gx.get_noise_2d(x, y) * 34.0
				var g2 := gx.get_noise_2d(x + 900.0, y) * 34.0
				b = tetangga[Vector2i(-1 if x + g < -0.5 else (1 if x + g > 255.5 else 0), -1 if y + g2 < -0.5 else (1 if y + g2 > 255.5 else 0))]
			else: wd += lebat
			ground[i] = _tanah(b, s[i], pt, wd)
			if ground[i] in [G.GRASS, G.FOREST, G.ASH] and pt > 0.05 and x > 0 and y > 0 and x < N - 1 and y < N - 1:
				if water[i - 1] > 0.0 or water[i + 1] > 0.0 or water[i - N] > 0.0 or water[i + N] > 0.0: ground[i] = G.SAND
	if tema == "pasir": for w in danau:      # oasis
		for y in range(int(w.c.y - w.ry) - 8, int(w.c.y + w.ry) + 9):
			for x in range(int(w.c.x - w.rx) - 8, int(w.c.x + w.rx) + 9):
				var i := y * N + x
				if water[i] <= 0.0 and Vector2(x, y).distance_to(w.c) + bercak.get_noise_2d(x, y) * 8.0 < w.rx + 6.0: ground[i] = G.GRASS

func _tanah(b: String, e: float, pt: float, wd: float) -> int:
	var G := W.G
	if e < 0.75 and b != "salju": return G.SAND
	match b:
		"gunung":
			if e > 13.0: return G.SNOW
			if pt > 0.10 or e > 9.5: return G.STONE
			return G.FOREST if wd > 0.02 else G.GRASS
		"salju": return G.STONE if pt > 0.34 else (G.FOREST if wd > 0.20 else G.SNOW)
		"bintang": return G.STONE if pt > 0.36 or e > 9.0 and pt > -0.05 else (G.FOREST if wd > 0.13 else G.GRASS)
		"pasir": return G.STONE if pt > 0.36 or e > 6.5 else (G.FOREST if wd > 0.40 else G.SAND)
		"padang": return G.FOREST if wd > 0.14 else G.GRASS
		"awan": return G.STONE if e > 10.0 and pt > -0.1 else (G.FOREST if wd > 0.10 else (G.BAMBOO if wd < -0.30 else G.GRASS))
		"rimba": return G.STONE if pt > 0.5 else (G.FOREST if wd > -0.08 else (G.BAMBOO if wd < -0.30 else G.GRASS))
		"api": return G.STONE if pt > 0.20 or e > 11.0 else (G.FOREST if wd > 0.46 else G.ASH)
	return G.STONE if pt > 0.5 else (G.BAMBOO if wd > 0.0 else (G.FOREST if wd < -0.24 else G.GRASS))

# ---------- situs ----------
func _sect() -> void:
	match utama.jenis:
		"ibukota": _ibukota(utama)
		"kota": _kota(utama)
		"pelabuhan": _pelabuhan(utama)
		"rumah": _rumah(utama)
		_: call("_" + utama.jenis, utama)
	if rupa.get("pulau", false):      # titian ke tiga tepi danau
		var c: Vector2i = utama.c
		for a: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]:
			var p: Vector2i = c + a * ((utama.hw if a.x else utama.hh) - 1)
			var basah := 0
			while p.x > 20 and p.y > 20 and p.x < N - 20 and p.y < N - 20:
				p += a
				if water[p.y * N + p.x] > 0.0: basah += 1
				elif basah > 2: break
				for z in range(-1, 3): _ubin((p.y + z * absi(a.x)) * N + p.x + z * absi(a.y))
	W.spawn = W.center(_kosong(utama.c + Vector2i(0, 1)))
	for t in lain:
		var c: Vector2i = t.c
		match t.jenis:
			"altar":
				tujuan.append(c)
				_bundar(c, 2.6)
				for q: Vector2i in [Vector2i(-3, -2), Vector2i(3, -2), Vector2i(-3, 3), Vector2i(3, 3)]: _lantern((c.y + q.y) * N + c.x + q.x)
				_crystal(c)
			"pos":      # pos istirahat di tepi jalan
				tujuan.append(c)
				_bundar(c, 2.6)
				_pasang("b_k_kedai" if not tema in ["pasir", "rimba"] else "b_k_tenda", c.x - 2, c.y - 3)
				_pasang("b_k_lapak", c.x + 4, c.y + 1)
				_lantern((c.y + 3) * N + c.x - 3)
				_diam(c + Vector2i(1, -2), ["pedagang"])
				W.tempat["pos"] = W.center(c)
			"gubuk":
				tujuan.append(c)
				_bundar(c, 1.6)
				_pasang("b_k_gubuk", c.x - 2, c.y - 2)
				W.tempat["gubuk"] = W.center(c)
			"kebun":
				tujuan.append(c + Vector2i(0, t.hh))
				for y in range(c.y - t.hh, c.y + t.hh):
					for x in range(c.x - t.hw, c.x + t.hw):
						var i := y * N + x
						if water[i] > 0.0 or cliff[i]: continue
						keep[i] = 1
						if (x - c.x) % 3 == 0 and (y - c.y) % 4 == 0 and not solid[i]: obj[i] = POHON[rupa.kebun]
			"gua_kabut":
				tujuan.append(c)
				_bundar(c, 2.0)
				_tengah("b_k_tambang", c.x, c.y - 2, true)
				for z in 6: _tengah("b_karst_kecil", c.x + [-6, 6, -7, 7, -5, 5][z], c.y + [-3, -3, 0, 1, 4, 5][z])
				W.tempat["gua_kabut"] = W.center(c)
			"sumur_bulan":
				tujuan.append(c)
				_bundar(c, 3.4)
				_tengah("b_k_sumur", c.x, c.y - 1, true)
				for z in 8: _lantern((c.y + int(roundf(sin(z * TAU / 8.0) * 4.6))) * N + c.x + int(roundf(cos(z * TAU / 8.0) * 4.6)))
				W.tempat["sumur_bulan"] = W.center(c + Vector2i(0, 1))
			_: call("_" + t.jenis, t)
	if id == "w36":
		W.tempat["altar_air"] = W.tempat.reruntuhan if utama.jenis == "reruntuhan" else W.tempat.kuil
	if Wil.hasil(id).has("ikan") and utama.jenis != "pelabuhan" and _pantai(128, 128) >= 0.0: _dermaga()

## Dermaga nelayan di garis pantai terdekat dari situs utama.
func _dermaga() -> void:
	for sisi: String in ARAH:
		if terbuka.has(sisi) or sisi == "utara": continue
		var p: Vector2i = utama.c
		while water[p.y * N + p.x] <= 0.0 or lake[p.y * N + p.x] > 0.0 or river[p.y * N + p.x]:
			p += ARAH[sisi]
			if p.x < 12 or p.y < 12 or p.x > N - 13 or p.y > N - 13: return
		var t := _tap("b_k_dermaga")
		var b: Vector2i = p - ARAH[sisi] * 3
		for yy in range(p.y - t.y - 3, p.y + t.y + 3): for xx in range(p.x - t.x - 3, p.x + t.x + 3): if solid[yy * N + xx] or river[yy * N + xx]: return
		_bundar(b, 1.6)
		var q: Vector2i = p + ARAH[sisi] * (t.y + 1 if ARAH[sisi].y else t.x / 2 + 2)
		_building("b_k_dermaga", q.x + 0.5, q.y, t.x, t.y)
		tujuan.append(b)
		W.tempat["dermaga"] = W.center(b)
		_titik("dermaga", b)
		return

func _kosong(t: Vector2i) -> Vector2i:
	for r in 14:
		for y in range(-r, r + 1):
			for x in range(-r, r + 1):
				if maxi(absi(x), absi(y)) != r: continue
				var q := t + Vector2i(x, y)
				var i := q.y * N + q.x
				if solid[i] or water[i] > 0.0 or cliff[i] or obj[i] or ground[i] == W.G.LAVA: continue
				return q
	return t

# ---------- lava ----------
func _lava() -> void:
	if not rupa.has("lava"): return
	var urat := _noise(11, 0.028, 2)
	var kerak := _noise(12, 0.09, 1)
	var tebal: float = 0.035 + 0.035 * rupa.lava
	for y in range(18, N - 18):
		for x in range(18, N - 18):
			var i := y * N + x
			if keep[i] or water[i] > 0.0 or solid[i] or jl[i]: continue
			var kolam: bool = urat.get_noise_2d(x + 500.0, y) > 0.52 - 0.12 * rupa.lava
			if not kolam and (absf(urat.get_noise_2d(x, y)) > tebal or kerak.get_noise_2d(x, y) > 0.05): continue
			var dekat := false
			for q in tumpu: dekat = dekat or absf(q.x - x) < 9.0 and absf(q.y - y) < 9.0
			for sisi: String in terbuka: dekat = dekat or _di_sisi(sisi, _pintu(sisi), 0.0).distance_to(Vector2(x, y)) < 24.0
			if dekat: continue
			ground[i] = W.G.LAVA
			cliff[i] = 0

# ---------- jalan ----------
func _roads() -> void:
	var ujung: Array[Vector2i] = []
	for sisi: String in terbuka:
		var p := Vector2i(_di_sisi(sisi, _pintu(sisi), 9.5).round())
		for z in range(0, 11):      # tegak lurus sampai garis batas, di titik yang sama dengan jalan tetangga
			var q := Vector2i(_di_sisi(sisi, _pintu(sisi), z + 0.5).round())
			for k in range(-1, 2): _ubin((q.y + k * absi(ARAH[sisi].x)) * N + q.x + k * absi(ARAH[sisi].y))
			for k in range(-4, 5): cliff[clampi(q.y + k * absi(ARAH[sisi].x), 0, N - 1) * N + clampi(q.x + k * absi(ARAH[sisi].y), 0, N - 1)] = 0
		ujung.append(p)
		W.masuk[sisi] = W.center(Vector2i(_di_sisi(sisi, _pintu(sisi), 5.0).round()))
	var start: int = W.idx(W.spawn)
	var semua: Array[Vector2i] = ujung.duplicate()
	for t in tujuan: if t != Vector2i(utama.c): semua.append(_kosong(t) if not obj[t.y * N + t.x] == W.O.CRYSTAL else t)
	# gerbang lebih dulu supaya jalan antar daerah lurus ke situs utama
	var denah: Dictionary = Denah.susun() if utama.jenis == "rumah" else {"halaman": {}, "jalan": {}}
	for q: Vector2i in denah.halaman: if not obj[q.y * N + q.x] and ground[q.y * N + q.x] != W.G.PATH: obj[q.y * N + q.x] = W.O.ROCK      # jalan memutari petak bangunan
	_buka_jalan(start, semua, false)
	for q: Vector2i in denah.halaman: if obj[q.y * N + q.x] in [W.O.ROCK, W.O.LANTERN]: obj[q.y * N + q.x] = W.O.NONE
	for q: Vector2i in denah.jalan: if obj[q.y * N + q.x] == W.O.LANTERN: obj[q.y * N + q.x] = W.O.NONE
	var spawn: Vector2 = W.spawn
	var serang: Array[Vector2] = []
	for k in ujung.size():
		var j := jejak[k]
		var titik := PackedVector2Array()
		for z in range(0, j.size(), 9): titik.append(W.center(Vector2i(j[z] & 255, j[z] >> 8)))
		if titik.size() > 2:
			W.keramaian.append({"jalur": titik, "siapa": ["pedagang", "warga", "murid"], "ramai": 0.35, "faksi": ""})
			for p in titik:      # lawan muncul di jalan, di luar tembok
				if p.distance_to(spawn) < (Vector2(utama.hw, utama.hh).length() + 13.0) * 16.0: serang.append(p); break
	if serang.is_empty(): serang.append(W.masuk.values()[0])
	var bertahan: Array[Vector2] = []
	for g: Vector2 in W.situs[0].gerbang: bertahan.append(g.lerp(spawn, 0.12))
	if bertahan.is_empty(): for a in 4: bertahan.append(W.center(_kosong(Vector2i(utama.c) + Vector2i(Vector2.from_angle(a * TAU / 4.0) * 8.0))))
	W.medan = {"pusat": spawn, "bertahan": bertahan, "serang": serang}

# ---------- pohon ----------
func _trees() -> void:
	var rumpun := _noise(14, 0.07, 2)
	var T: Dictionary = TUMBUH[tema]
	var lebat := 0.08 if "hutan" in rupa.medan else 0.0
	var rumah: bool = utama.jenis == "rumah"
	var O := W.O
	for y in range(3, N - 3):
		for x in range(3, N - 3):
			var i := y * N + x
			if keep[i] or water[i] > 0.0 or cliff[i] or solid[i] or obj[i]: continue
			var c := rumpun.get_noise_2d(x, y)
			var r := rng.randf()
			var roll := rng.randf()
			var a: Array = T.get(ground[i], [])
			var pas := 0.0 if a.is_empty() else clampf(a[0] + lebat + maxf(-0.2, c) * a[1], 0.0, a[2])
			if rumah:      # lahan sekte: hanya pohon jarang, dan halaman tengah kosong
				var d := Vector2(x - utama.c.x, y - utama.c.y).length()
				if d < 30.0: continue
				if d < 96.0: pas *= 0.45
			if r < pas:
				var o: int = O.NONE
				for q: Array in a[3]: if roll <= q[1]: o = q[0]; break
				if o != O.BAMBOO and (obj[i - 1] or obj[i - N] or obj[i - N - 1] or obj[i - N + 1]) and rng.randf() > 0.12: continue
				obj[i] = o
			elif r > (0.982 if ground[i] in [W.G.STONE, W.G.ASH] else 0.9945): obj[i] = O.ROCK
	# hiasan khas daerah, tersebar jauh dari situs
	var hias: Array = rupa.get("hias", [])
	if hias.is_empty(): return
	var n := 0
	for tries in 160:
		if n >= 13: break
		var q := Vector2i(rng.randi_range(28, 227), rng.randi_range(28, 227))
		if tumpu.any(func(t: Vector2) -> bool: return t.distance_to(Vector2(q)) < (Vector2(utama.hw, utama.hh).length() + 4.0 if t == Vector2(utama.c) else 14.0)): continue
		var art: String = hias[n % hias.size()]
		if art.begins_with("b_rusuk"):
			if solid[q.y * N + q.x] or water[q.y * N + q.x] > 0.0 or jl[q.y * N + q.x]: continue
			_rusuk(art, q.x + 0.5, q.y)
		elif keep[q.y * N + q.x] or cliff[q.y * N + q.x] or not _pasang(art, q.x, q.y): continue
		n += 1

## Sepasang rusuk naga: hanya kakinya yang padat.
func _rusuk(art: String, cx: float, bottom: int) -> void:
	var l: float = {"b_rusuk1": 168.0, "b_rusuk4": 168.0, "b_rusuk2": 128.0}.get(art, 88.0)
	W.buildings.append({"art": art, "pos": Vector2(cx * 16.0, (bottom + 1) * 16.0)})
	for sisi: float in [-1.0, 1.0]:
		var x := int(floorf(cx + sisi * l * 0.385 / 16.0))
		solid[bottom * N + x] = 1
		obj[bottom * N + x] = W.O.NONE
		for z: int in [-1, 0, 1]: keep[(bottom + z) * N + x] = 1

# ---------- sarang, tempat, warga ----------
## Tanah lapang terjangkau antara a dan b petak dari spawn, jauh dari titik lain.
func _arena(sel: PackedInt32Array, a: float, b: float) -> Vector2i:
	var awal := Vector2(W.tile(W.spawn))
	for longgar in 3:
		for i in sel:
			if water[i] > 0.0 or keep[i] or ground[i] == W.G.LAVA: continue
			var p := Vector2(i & 255, i >> 8)
			var d := p.distance_to(awal)
			if d < a - longgar * 12.0 or d > b + longgar * 25.0 or p.x < 22 or p.y < 22 or p.x > N - 23 or p.y > N - 23: continue
			if tumpu.any(func(q: Vector2) -> bool: return q != Vector2(utama.c) and q.distance_to(p) < 20.0 - longgar * 6.0): continue
			var lega := true
			for z in 16:
				var j := i + int(roundf(cos(z * TAU / 8.0) * (3 + z / 8 * 3))) + int(roundf(sin(z * TAU / 8.0) * (3 + z / 8 * 3))) * N
				if cliff[j] or solid[j] or water[j] > 0.3 or ground[j] == W.G.LAVA: lega = false; break
			if not lega and longgar < 2: continue
			tumpu.append(p)
			for y in range(-5, 6):
				for x in range(-5, 6):
					var j := i + y * N + x
					if x * x + y * y < 6: keep[j] = 1      # bijih dan herba tidak tumbuh tepat di titiknya
					if x * x + y * y > 27 or not (obj[j] in W.TREES or obj[j] == W.O.ROCK): continue
					obj[j] = W.O.NONE
					keep[j] = 1
			return Vector2i(p)
	return W.tile(W.spawn)

func _places() -> void:
	var sel := _shuffled()
	var jauh := Vector2(utama.hw, utama.hh).length() + 10.0
	# bos: istana bagi ketua sekte, tanah lapang bagi yang liar
	var bos: Array[String] = []
	for k: String in D.ENEMIES: if D.ENEMIES[k].get("di", "") == id: bos.append(k)
	var kisah: Array = D.QUESTS + D.SIDE.values()
	for q: Dictionary in kisah: if q.peta == id and q.type == "kill" and D.ENEMIES.get(q.what, {}).get("boss", false) and not q.what in bos: bos.append(q.what)
	for k in bos:
		if k in ["wuming", "yanzhuo", "shuo_duel"]: W.bos[k] = W.center(_dekat(Vector2i(utama.c) + Vector2i(0, 2 if k != "shuo_duel" else 5)))
		else: W.bos[k] = W.center(_arena(sel, jauh, 95.0))
	W.tempat["alun"] = W.spawn
	W.tempat["sarang"] = W.center(_arena(sel, jauh, 95.0))
	for q: Dictionary in kisah:      # sasaran kisah yang tidak punya situs sendiri
		if q.peta == id and q.type == "tempat" and not W.tempat.has(q.what): W.tempat[q.what] = W.center(_tanda(q.what, sel, jauh))
	_warga()
	for k: Dictionary in W.keramaian:      # hiasan bisa menindih ujung jalur
		if k.has("titik"): k.titik = W.center(_dekat(W.tile(k.titik)))
		else: for z in k.jalur.size(): k.jalur[z] = W.center(_dekat(W.tile(k.jalur[z])))
	# urat roh liar, tersebar
	var tanah := {}
	for tahap in 2:
		for i in sel:
			if crystals.size() >= 8: break
			if not _free(i) or tahap == 0 and tanah.get(ground[i], 0) >= 2: continue
			var p := Vector2(i & 255, i >> 8)
			var d := p.distance_to(Vector2(utama.c))
			if d < minf(jauh, 34.0) or crystals.any(func(t: Vector2i) -> bool: return Vector2(t).distance_to(p) < 34.0): continue
			if utama.jenis == "rumah" and d < 97.0: continue
			tanah[ground[i]] = tanah.get(ground[i], 0) + 1
			_crystal(Vector2i(p))
			reach[i] = 0
	if utama.jenis == "rumah":      # satu urat roh di tepi halaman, tempat meditasi pertama
		var i := _dekat(Vector2i(utama.c) + Vector2i(-12, -10)); _crystal(i); reach[i.y * N + i.x] = 0

func _tanda(what: String, sel: PackedInt32Array, jauh: float) -> Vector2i:
	var a: Array = TANDA.get(what, ["", "jauh"])
	var t := Vector2i(-1, -1)
	if a[1] in ["markas", "pasar"] and letak.has(a[1]): t = _dekat(letak[a[1]][-1])
	elif a[1] == "gang": t = _dekat(Vector2i(utama.c) + Vector2i(-utama.hw + 6, utama.hh - 5))
	elif a[1] != "jauh":
		var best := 1e9
		for i in sel:
			var p := Vector2(i & 255, i >> 8)
			var d := p.distance_to(Vector2(utama.c)) + rng.randf() * 30.0
			if d > best or p.x < 16 or p.y < 16 or p.x > N - 17 or p.y > N - 17: continue
			if a[1] == "jembatan":
				if ground[i] != W.G.BRIDGE or river[i] == 0: continue
			else:
				if not _free(i) or d < jauh: continue
				var basah := false
				for st: int in [-3, 3, -3 * N, 3 * N]: basah = basah or water[i + st] > 0.0 and (a[1] == "air" or s[i + st] < 0.0)
				if not basah: continue
			best = d
			t = Vector2i(p)
	if t.x < 0: t = _arena(sel, jauh, 100.0)
	keep[t.y * N + t.x] = 1
	if a[0] != "": _tengah(a[0], t.x, t.y - 2, true)
	return t

func _dekat(t: Vector2i) -> Vector2i:
	for r in 40:
		for y in range(-r, r + 1):
			for x in range(-r, r + 1):
				if maxi(absi(x), absi(y)) != r: continue
				var i := (t.y + y) * N + t.x + x
				if i > 0 and i < NN and reach[i] and not solid[i] and not obj[i] and water[i] <= 0.0: return t + Vector2i(x, y)
	return t

func _warga() -> void:
	var pakai := {}
	for npc: String in D.NPCS:
		var ada: Dictionary = D.NPCS[npc].get("ada", {})
		if not ada.has(id): continue
		var peran: String = {"toko": "pasar", "racik": "kedai", "jurus": "markas"}.get(D.NPCS[npc].get("role", ""), "markas" if npc != "gutao" else "alun")
		var pos := Vector2i(-1, -1)
		for apa: String in [LETAK.get(npc, peran), peran, "alun", "markas", "pasar", "kuil", "kedai", "gerbang"]:
			for q: Vector2i in letak.get(apa, []):
				var t := _dekat(q)
				if pakai.keys().any(func(v: Vector2i) -> bool: return Vector2(v - t).length() < 2.2) or Vector2(t - q).length() > 5.0: continue
				pos = t
				break
			if pos.x >= 0: break
		var z := 0
		while pos.x < 0 or pakai.has(pos):
			pos = _dekat(Vector2i(utama.c) + Vector2i((Vector2.from_angle(z * 2.4) * (5.0 + z * 0.4)).round()))
			z += 1
		pakai[pos] = true
		keep[pos.y * N + pos.x] = 1
		W.warga.append({"id": npc, "pos": W.center(pos)})

func _plants() -> void:
	var hasil := Wil.hasil(id)
	kuota = {W.O.HERB: 90 + 25 * hasil.get("herb", 0), W.O.LOTUS: 30 + 16 * hasil.get("lotus", 0), W.O.FLAMEFLOWER: 30 + 18 * hasil.get("flame", 0), W.O.ORE: 45 + 20 * hasil.get("ore", 0)}
	super()
