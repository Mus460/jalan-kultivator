extends SceneTree
## Hadir dari menit pertama sampai tamat (JURUS.md bagian 6): poin, hal baru, sebutan, dan fitur sekte di tiap bab 1 sampai 20.
## ./run.sh headless -s res://tests/uji_hadir.gd
const FITUR := {
	"bangunan": ["bangunan", "jumlah", "bangunan_total", "berdiri", "warisan", "dapur", "ranjang", "tikar", "kebun", "bale", "gerbang"],
	"dagang": ["untung", "kas", "karavan", "pesanan", "lapak", "laku", "lelang", "gudang", "nama_dagang", "saingan", "langganan", "tingkat_dagang"],
	"murid": ["murid", "murid_inti", "murid_terkuat", "misi_selesai", "calon", "tugas", "murid_tokoh", "setia", "gugur_tokoh", "gugur"],
	"perang": ["prajurit", "bertahan_misi", "bertahan", "wilayah", "kemajuan", "ancam", "serbuan_pulau", "resah", "menang", "kalah"],
	"sekutu": ["sekutu", "bersatu", "hubungan", "status", "tetangga", "faksi_hidup", "perang_aktif"],
	"menyamar": ["menyamar", "terbongkar", "bertopeng"],
	"keluarga": ["rumah_tangga", "anak", "anak_dewasa", "menikah", "anak_angkat"],
	"iman": ["iman", "mukjizat"],
}
const JEDA_FITUR := 3      # fitur yang sudah diperkenalkan dipakai lagi paling lambat sekian bab kemudian
var gagal := 0
var D: GDScript

func _initialize() -> void: _jalan.call_deferred()
func cek(ok: bool, s: String) -> void:
	if ok: return
	gagal += 1
	print("GAGAL ", s)

func _jalan() -> void:
	await process_frame
	D = load("res://logic/data.gd")
	var dao: Object = load("res://logic/jurus/pohon.gd").new()
	var istilah := {"Dao Tree": 0, "Dao Point": 0, "Dao Fruit": 0}
	for c: String in dao.cabang(): istilah[dao.cabang()[c].n] = 0
	for id: String in dao.simpul(): if dao.simpul()[id].j in ["jurus", "dao"]: istilah[dao.simpul()[id].n] = 0
	if ResourceLoader.exists("res://logic/jurus/senjata.gd"):
		var s: Dictionary = load("res://logic/jurus/senjata.gd").get_script_constant_map().SENJATA
		for id: String in s: istilah[s[id].n] = 0
	var pola := RegEx.create_from_string("\\b(" + "|".join(istilah.keys()) + ")\\b")
	var naskah := {}      # bab -> [teks]
	var pakai := {}       # bab -> {fitur: true}
	var tambah := {}      # bab -> bos + buah
	var tahap := {0: 0.0}
	for b in range(1, 21): naskah[b] = []; pakai[b] = {}; tambah[b] = 0
	for q: Dictionary in D.QUESTS:
		_kumpul(q, naskah[q.bab], pakai[q.bab])
		if q.type == "sekte": _fitur(q.what, pakai[q.bab])
		if q.type == "stage": tahap[q.bab] = float(maxi(tahap.get(q.bab, 0), q.goal))
		for k in q.reward: if D.ITEMS.get(k, {}).get("kind", "") == "senjata": naskah[q.bab].append(D.ITEMS[k].name)
	for q: Dictionary in D.QUESTS: tambah[q.bab] += int(q.type == "kill" and D.ENEMIES[q.what].get("boss", false))
	for n: String in D.NPCS: for o: Array in D.NPCS[n].obrol: _kumpul(o[1], naskah[_bab(o[0])], {})
	for id: String in D.SIDE: _kumpul(D.SIDE[id], naskah[_bab(D.SIDE[id].buka)], pakai[_bab(D.SIDE[id].buka)])
	tahap[20] = maxf(tahap.get(20, 0.0), 84.0)
	var lihat := {}
	var akhir := {}
	var total := 0
	for b in range(1, 21):
		var buah := 0
		var baru := []
		var sebut := 0
		for t: String in naskah[b]:
			if t.begins_with("buah_dao_"): buah += 1
			for r: RegExMatch in pola.search_all(t):
				sebut += 1
				if not lihat.has(r.get_string()): baru.append(r.get_string())
				lihat[r.get_string()] = true
		var poin: int = int(_tahap(tahap, b)) - int(_tahap(tahap, b - 1)) + tambah[b] + buah + 1
		total += poin
		print("bab %2d: tahap %2d, %2d poin (%d bos, %d Dao Fruit), %d sebutan, baru %s, fitur %s" % [b, _tahap(tahap, b), poin, tambah[b], buah, sebut, baru.slice(0, 4), pakai[b].keys()])
		cek(poin >= 3, "bab %d: hanya %d poin" % [b, poin])
		cek(sebut >= 1, "bab %d: pohon dan senjata tidak disebut" % b)
		cek(not baru.is_empty(), "bab %d: tidak ada hal baru dari pohon atau senjata" % b)
		cek(pakai[b].size() >= 2, "bab %d: hanya %d fitur sekte" % [b, pakai[b].size()])
		for f: String in FITUR:
			if pakai[b].has(f): akhir[f] = b
			elif akhir.has(f) and (b - akhir[f] == JEDA_FITUR): cek(false, "fitur %s terlupakan sesudah bab %d" % [f, akhir[f]])
	for f: String in FITUR: cek(akhir.has(f), "fitur %s tidak pernah dipakai" % f)
	print("jumlah poin sampai tamat: ", total)
	print("LULUS" if gagal == 0 else "%d GAGAL" % gagal)
	quit(1 if gagal else 0)

## Tahap di akhir bab: target misi menerobos; bab tanpa target berada di antara tetangganya.
func _tahap(t: Dictionary, b: int) -> float:
	var a := b
	while not t.has(a): a -= 1
	var c := b
	while not t.has(c): c += 1
	return t[a] if a == c else lerpf(t[a], t[c], float(b - a) / (c - a))

## Bab saat syarat mulai berlaku: misi terakhir yang disebut dengan misi: atau sesudah:.
func _bab(syarat: String) -> int:
	var b := 1
	for r: RegExMatch in RegEx.create_from_string("(?<!!)\\b(?:misi|sesudah):(\\w+)").search_all(syarat):
		var i: int = D.misi(r.get_string(1))
		if i >= 0: b = maxi(b, D.QUESTS[i].bab)
	return b

func _fitur(kunci: String, out: Dictionary) -> void:
	var b := kunci.split(":")
	var k := b[1] if b[0] == "rintis" and b.size() > 1 else b[0]
	for f: String in FITUR: if k in FITUR[f]: out[f] = true

func _kumpul(x: Variant, teks: Array, fitur: Dictionary) -> void:
	if x is String:
		teks.append(x)
		for r: RegExMatch in RegEx.create_from_string("\\bsekte:([a-z_]+(?::[a-z_]+)?)").search_all(x): _fitur(r.get_string(1), fitur)
	elif x is Array: for y: Variant in x: _kumpul(y, teks, fitur)
	elif x is Dictionary:
		if x.get("sekte") is Dictionary: for k: String in x.sekte: _fitur(k, fitur)
		for k: Variant in x: _kumpul(x[k], teks, fitur)
