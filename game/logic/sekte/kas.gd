extends "res://logic/sekte/modul.gd"
## Uang dan gudang sekte. Semua uang sekte lewat masuk() dan bayar() supaya laporan dan periksa() selalu cocok.
const D := preload("res://logic/data.gd")
const SEBAB := ["hasil", "dagang", "pajak", "upeti", "misi", "karavan", "gaji", "pangan", "bangun", "rawat", "perang", "hadiah", "cerita", "setor", "tarik", "curi"]
const MAKS := 1_000_000_000_000      # jauh di bawah batas angka bulat JSON
const GUDANG_DASAR := 200            # tumpukan di teras sebelum ada Storehouse
const HARI_LAPORAN := 24
var _antre := false

func baru() -> void: s = {"isi": 0, "gudang": {}, "catat": [], "total_masuk": 0, "total_keluar": 0}

## Sinyal digabung per bingkai: satu hari sekte menggerakkan kas puluhan kali.
func berubah() -> void:
	if _antre: return
	_antre = true
	_siarkan.call_deferred()
func _siarkan() -> void:
	_antre = false
	Bus.sekte_berubah.emit()

func _tolak(t: String) -> bool:
	Bus.toast.emit(t)
	return false

# ---------- Uang ----------
func isi() -> int: return s.isi

func masuk(n: int, sebab: String) -> void:
	n = mini(n, MAKS - s.isi)
	if n <= 0: return
	s.isi += n
	s.total_masuk += n
	_catat("masuk", n, sebab)

func bayar(n: int, sebab: String) -> bool:
	if n < 0 or n > s.isi: return false
	if n == 0: return true
	s.isi -= n
	s.total_keluar += n
	_catat("keluar", n, sebab)
	return true

func _catat(arah: String, n: int, sebab: String) -> void:
	if sebab not in SEBAB: push_warning("sebab kas tidak dikenal: " + sebab)
	if s.catat.is_empty() or s.catat[-1].hari != Sekte.hari:
		s.catat.append({"hari": Sekte.hari, "masuk": {}, "keluar": {}})
		_pangkas()
	var k: Dictionary = s.catat[-1][arah]
	k[sebab] = k.get(sebab, 0) + n
	berubah()

func _pangkas() -> void: s.catat = s.catat.filter(func(c: Dictionary) -> bool: return c.hari > Sekte.hari - HARI_LAPORAN)
## Bersih yang ditarik ke kantong pemain sejak suatu hari.
func ditarik(sejak: int) -> int:
	var n := 0
	for c: Dictionary in s.catat: if c.hari >= sejak: n += c.keluar.get("tarik", 0) - c.masuk.get("setor", 0)
	return maxi(0, n)
func laporan() -> Array: return s.catat.duplicate(true)

func setor(n: int) -> bool:
	if n < 1 or n > MAKS - s.isi: return false
	if not GS.take_item("stone", n): return _tolak("Spirit stone kamu tidak cukup")
	masuk(n, "setor")
	return true

func tarik(n: int) -> bool:
	if n < 1: return false
	if not bayar(n, "tarik"): return _tolak("Kas sekte tidak cukup")
	GS.add_item("stone", n)
	return true

# ---------- Gudang ----------
func gudang(id: String) -> int: return s.gudang.get(id, 0)
func isi_gudang() -> Dictionary: return s.gudang.duplicate()
func muat_gudang() -> int: return GUDANG_DASAR + int(Sekte.bangunan.efek("gudang"))
func ruang() -> int:
	var n := muat_gudang()
	for id: String in s.gudang: n -= s.gudang[id]
	return maxi(0, n)

func _sah(id: String) -> bool: return id != "stone" and D.ITEMS.has(id)

## Mengembalikan jumlah yang masuk; sisanya terbuang.
func simpan_barang(id: String, n: int) -> int:
	if n < 1 or not _sah(id): return 0
	var muat_n := mini(n, ruang())
	if muat_n > 0:
		s.gudang[id] = gudang(id) + muat_n
		berubah()
	if muat_n < n: Sekte.kabar("Gudang penuh. %d %s terpaksa dibuang." % [n - muat_n, D.ITEMS[id].name], "buruk")
	return muat_n

func ambil_barang(id: String, n: int) -> bool:
	if n < 1 or gudang(id) < n: return false
	s.gudang[id] -= n
	if s.gudang[id] == 0: s.gudang.erase(id)
	berubah()
	return true

func titip(id: String, n: int) -> bool:
	if n < 1 or not _sah(id): return false
	if ruang() < n: return _tolak("Gudang sekte penuh")
	if not GS.take_item(id, n): return _tolak("Barangnya tidak ada di tasmu")
	simpan_barang(id, n)
	return true

func ambil(id: String, n: int) -> bool:
	if not ambil_barang(id, n): return _tolak("Barangnya tidak ada di gudang")
	GS.add_item(id, n)
	return true

## Spirit stone dari kas; barang dari gudang lalu tas pemain. kurang = {id: jumlah yang belum ada}
func cukup(biaya: Dictionary) -> Dictionary:
	var kurang := {}
	for id: String in biaya:
		var ada: int = s.isi if id == "stone" else gudang(id) + GS.item_count(id)
		if ada < biaya[id]: kurang[id] = int(biaya[id]) - ada
	return {"ok": kurang.is_empty(), "kurang": kurang}

func bayar_bahan(biaya: Dictionary, sebab: String) -> bool:
	if biaya.values().any(func(n: int) -> bool: return n < 0) or not cukup(biaya).ok: return false
	for id: String in biaya:
		var n: int = biaya[id]
		if n == 0: continue
		if id == "stone":
			bayar(n, sebab)
			continue
		var dari := mini(n, gudang(id))
		if dari > 0: ambil_barang(id, dari)
		if n > dari: GS.take_item(id, n - dari)
	return true

# ---------- Modul ----------
func harian(_hari: int) -> void: _pangkas()
func hitung(apa: String) -> int: return s.isi if apa == "kas" else -1

func terap(kunci: String, nilai: Variant) -> bool:
	match kunci:
		"kas":
			if nilai >= 0: masuk(int(nilai), "cerita")
			else: bayar(mini(-int(nilai), s.isi), "cerita")
		"gudang":
			for id: String in nilai:
				var n := int(nilai[id])
				if n < 0:
					ambil_barang(id, mini(-n, gudang(id)))
					continue
				# hadiah cerita tidak boleh hilang karena gudang penuh
				var muat_n := mini(n, ruang())
				simpan_barang(id, muat_n)
				GS.add_item(id, n - muat_n)
		_: return false
	return true

func periksa() -> Array[String]:
	var out: Array[String] = []
	if not s.isi is int or s.isi < 0: out.append("kas tidak sah: %s" % s.isi)
	elif s.isi != s.total_masuk - s.total_keluar: out.append("kas %d, padahal masuk %d keluar %d" % [s.isi, s.total_masuk, s.total_keluar])
	for id: String in s.gudang:
		if not _sah(id) or not s.gudang[id] is int or s.gudang[id] < 1: out.append("gudang %s: %s" % [id, s.gudang[id]])
	for c: Dictionary in s.catat:
		for n: Variant in c.masuk.values() + c.keluar.values(): if not n is int or n < 1: out.append("laporan hari %s: %s" % [c.hari, n])
	return out
