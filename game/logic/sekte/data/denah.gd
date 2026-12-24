extends RefCounted
## Denah sekte: letak tetap semua bangunan, jalan, lentera, dan pohon persik. Petak nisbi terhadap World.spawn (selalu 128,129).
## Poros utara-selatan: alun-alun di (0,0), Main Hall dan istana di utara, gerbang dan pasar di selatan. Barat laut tempat berlatih, timur laut bengkel,
## tepi jalan barat gedung umum, barat daya asrama, tenggara ladang. Dijaga tests/test_denah.gd: tiap petak di dalam lahan, tidak bertumpuk, pintunya terjangkau.
const Bgn := preload("res://logic/sekte/data/bangunan.gd")
const PUSAT := Vector2i(128, 129)
## Urut menurut luas lahan yang dibutuhkan; petak pertama selalu muat pada tingkat Main Hall minimum jenis itu.
const SLOT := {
	"aula": [[-4, -14]],
	"formasi": [[-2, -24]], "patung": [[-1, -31]], "kuil_dewa": [[-4, -42]], "istana": [[-6, -59]],
	# jalan barat: gedung umum
	"klinik": [[-13, -7], [-49, -7]], "aula_misi": [[-20, -7]], "sekolah": [[-27, -8], [-42, -8]], "paviliun_tamu": [[-35, -8]],
	# barat laut: rumah ketua, leluhur, kitab, dan tempat berlatih
	"rumah_ketua": [[-15, -16]], "leluhur": [[-23, -16]], "pustaka": [[-30, -16], [-33, -24]],
	"meditasi": [[-13, -24], [-19, -24], [-25, -24], [-13, -32], [-19, -32], [-25, -32]], "urat_roh": [[-13, -40]], "altar_petir": [[-21, -41]],
	# jalan timur: gudang dan dermaga; timur laut: gang bengkel
	"gudang": [[9, -7], [16, -7], [23, -7], [44, -7], [51, -7], [58, -7]], "dermaga": [[30, -8]], "perbendaharaan": [[38, -7]],
	"penggergajian": [[9, -15], [33, -31], [33, -39]], "tenun": [[9, -23], [33, -15], [33, -23]], "tambang": [[9, -32], [9, -48], [17, -48]],
	"alkimia": [[17, -16], [17, -24], [17, -32], [17, -40]], "tempa": [[25, -16], [25, -24], [25, -32], [25, -40]], "menara_lonceng": [[10, -40]],
	# barat daya: dua jalan asrama mengapit lapangan latih dan dapur
	"asrama": [[-15, 5], [-23, 5], [-31, 5], [-39, 5], [-33, 25], [-47, 5], [-41, 25], [-55, 5], [-49, 25], [-63, 5], [-57, 25], [-65, 25]],
	"arena": [[-18, 12], [-36, 12], [-46, 12]], "dapur": [[-25, 12], [-53, 12]],
	# tenggara: kebun di sepanjang jalan, sawah di belakangnya
	"taman": [[9, 4], [-33, -33], [-28, 31], [-15, -49]], "kolam": [[17, 5], [-30, -40], [-23, -48], [29, 41]],
	"kebun": [[11, 14], [32, 5], [40, 5], [22, 33], [48, 5], [22, 41], [56, 5], [64, 5]], "kebun_teh": [[24, 5], [36, 33], [44, 33], [52, 33]],
	"sawah": [[18, 13], [26, 13], [34, 13], [28, 23], [42, 13], [36, 23], [28, 32], [44, 23], [50, 13], [52, 23], [58, 13], [60, 23]],
	# gerbang, penjaganya, dan kota kecil di luarnya
	"tembok": [[-4, 26]], "menara": [[-8, 25], [5, 25], [-44, -42], [43, -42], [-44, 43], [43, 43], [-72, -6], [71, -6]], "barak": [[-17, 24], [10, 24], [-26, 24], [19, 24]],
	"kedai_teh": [[5, 12], [-9, 12], [4, 48]], "pasar": [[4, 31], [-12, 31], [11, 39]], "penginapan": [[4, 39], [-9, 39], [-16, 39]], "kandang": [[14, 31], [-20, 31]],
}
## Jalan berubin [x0, y0, x1, y1].
const JALAN := [
	[-2, 7, 1, 94], [8, -2, 94, 1], [-95, -2, -9, 1], [-2, -94, 1, -10],                                                      # empat arah mata angin
	[-8, -61, -7, -3], [6, -61, 7, -3], [-8, -63, 7, -62],                                                                     # mengapit balai dan kuil
	[-36, -11, -9, -10], [8, -11, 41, -10], [-37, -19, 41, -18], [-37, -27, 41, -26], [-37, -35, 41, -34], [-23, -43, 29, -42], [-37, -34, -36, -3], [42, -34, 43, -3],
	[-63, 9, -3, 10], [2, 10, 68, 11], [-54, 19, -3, 20], [2, 19, 63, 20], [-65, 29, 65, 30], [-28, 37, 57, 38], [-16, 45, 33, 46],
]
## Jalan tanah lama dari empat sisi peta ke alun-alun, sudah ada sebelum sekte berdiri; JALAN melebarkannya sedikit demi sedikit.
const LAMA := [[-1, 6, 0, 94], [6, -1, 94, 0], [-95, -1, -7, 0], [-1, -94, 0, -64], [-8, -63, 7, -62], [-8, -61, -7, -2], [6, -61, 7, -2]]
static var _susun := {}

static func tapak(id: String, p: Vector2i) -> Rect2i: return Rect2i(p, Vector2i(Bgn.B[id][2][0], Bgn.B[id][2][1]))
## Semua petak denah satu jenis, sebagai petak dunia.
static func slot(id: String) -> Array: return SLOT[id].map(func(p: Array) -> Vector2i: return PUSAT + Vector2i(p[0], p[1]))
static func _kotak(k: Array) -> Rect2i: return Rect2i(PUSAT + Vector2i(k[0], k[1]), Vector2i(k[2] - k[0] + 1, k[3] - k[1] + 1))
static func isi(r: Rect2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in range(r.position.y, r.end.y): for x in range(r.position.x, r.end.x): out.append(Vector2i(x, y))
	return out
static func jauh(p: Vector2i) -> float: return Vector2(p).distance_to(PUSAT)

## {jalan: petak -> jarak, langkah: [[jenis, petak bangunan, [petak]]], hias: petak -> true lentera / false persik, petak: semua tapak, halaman: tapak dan satu petak di sekelilingnya}; tetap, jadi sekali hitung.
static func susun() -> Dictionary:
	if not _susun.is_empty(): return _susun
	var jalan := {}
	var tap := {}
	var halaman := {}
	for id: String in SLOT: for p: Vector2i in slot(id):
		for t in isi(tapak(id, p)): tap[t] = true
		for t in isi(tapak(id, p).grow(1)): halaman[t] = true
	for k: Array in JALAN: for t in isi(_kotak(k)): jalan[t] = jauh(t)
	for t in isi(Rect2i(PUSAT, Vector2i.ONE).grow(9)): if jauh(t) < 8.6: jalan[t] = jauh(t)
	var langkah := []
	for id: String in SLOT: for p: Vector2i in slot(id):      # dari pintu ke jalan di depannya
		var r := tapak(id, p)
		var l: Array[Vector2i] = []
		for x: int in [r.position.x + (r.size.x - 1) / 2, r.position.x + r.size.x / 2] if r.size.x % 2 == 0 else [r.position.x + r.size.x / 2]:
			var kolom: Array[Vector2i] = []
			for y in range(r.end.y, r.end.y + 7):
				var t := Vector2i(x, y)
				if jalan.has(t): l.append_array(kolom); break
				if tap.has(t): break
				kolom.append(t)
		langkah.append([id, p, l])
	var hias := {}
	var taruh := func(x: int, y: int, lentera: bool, di_halaman := false) -> void:
		var t := PUSAT + Vector2i(x, y)
		if tap.has(t) or halaman.has(t) and not di_halaman: return
		for yy in range(-1, 2): for xx in range(-1, 2): if hias.has(t + Vector2i(xx, yy)): return
		for d: Vector2i in [Vector2i.ZERO, Vector2i.LEFT, Vector2i.UP] if di_halaman else [Vector2i.ZERO]: if jalan.has(t + d): return
		for l: Array in langkah: if t in l[2]: return
		hias[t] = lentera
	for n in range(8, 93, 7):      # barisan di kiri kanan empat jalan utama
		for k in 2:
			var j: int = n + k * 4
			for q: Array in [[-4, j], [3, j], [j + 3, -3], [j + 3, 2], [-j - 4, -3], [-j - 4, 2]]: taruh.call(q[0], q[1], k == 0)
			if j > 64: for x: int in [-4, 3]: taruh.call(x, -j, k == 0)
	for y in range(-60, -16, 3): for x: int in [-5, 4]: taruh.call(x, y, posmod(y, 6) == 0)      # taman di poros belakang balai
	for id: String in SLOT: for p: Vector2i in slot(id):
		var r := tapak(id, p)
		var q := r.end - PUSAT
		if not Bgn.B[id][1] in ["pangan", "pertahanan"]: taruh.call(q.x, q.y, true, true)
		if Bgn.B[id][1] in ["latihan", "kehidupan", "agung", "inti"]: taruh.call(q.x - r.size.x - 1, q.y, false, true)
	_susun = {"jalan": jalan, "langkah": langkah, "hias": hias, "petak": tap, "halaman": halaman}
	return _susun
