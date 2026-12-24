extends "res://logic/sekte/modul.gd"
## Daerah benua: pemilik, kemajuan, pajak, resah, benteng, garnisun, hasil harian, pemberontakan. Aturannya sama untuk semua faksi.
## s.w = {id: {pemilik, kemajuan, maju (0..1 menuju tingkat berikut), resah, pajak, benteng, prajurit (hanya milik kita), kerja: {} | {jenis, sisa}}}
## Garnisun murid tidak disimpan di sini: sumbernya tugas murid ("garnisun:<id>").
const D := preload("res://logic/sekte/data/wilayah.gd")
const F := preload("res://logic/sekte/data/faksi.gd")
const Ranah := preload("res://logic/sekte/data/ranah.gd")
const KITA := "kita"
const KEMAJUAN_MAKS := 10
const BENTENG_MAKS := 5
const GARNISUN_MAKS := 500
const PAJAK := ["Bebas pajak", "Ringan", "Berat", "Memeras"]
const PAJAK_KALI: Array[float] = [0.0, 1.0, 1.65, 2.3]
const PAJAK_RESAH: Array[float] = [0.0, 10.0, 40.0, 85.0]      # titik tuju resah tanpa garnisun
const RESAH_BERONTAK := 80.0
const SITUS_KALI := {"ibukota": 3.0, "kota": 1.8, "pelabuhan": 1.6, "markas": 1.4, "desa": 1.0, "benteng": 0.8, "tambang": 0.8, "kuil": 0.7, "reruntuhan": 0.5}
const SITUS_MAJU := {"ibukota": 8, "kota": 5, "markas": 5, "pelabuhan": 4, "desa": 2, "benteng": 2}
var _milik := {}              # pemilik -> [id]; dibuang tiap pemilik berganti
var _jaga := {}               # daerah -> [no murid]; satu sapuan untuk semua daerah, dibuang tiap sekte berubah

var _pusat := {KITA: D.RUMAH} # faksi -> markas
var _situs := {}              # daerah -> pajak ringan tanpa kemajuan, dari tingkat dan situsnya
var _jauh := {}               # daerah -> jarak ke markas pemiliknya; dibuang bersama _milik
var _bobot := {}              # daerah -> tebal penjagaan; lihat _bagian

func _init() -> void:
	Bus.sekte_berubah.connect(func() -> void: _jaga.clear())
	for f: String in F.F: _pusat[f] = D.markas(f)
	for id: String in D.W:
		_situs[id] = 60.0 * pow(1.5, D.tingkat(id) - 1) * SITUS_KALI.keys().filter(func(j: String) -> bool: return D.punya(id, j)).reduce(func(n: float, j: String) -> float: return maxf(n, SITUS_KALI[j]), 0.5)
		_bobot[id] = 4.0 if D.punya(id, "markas") else 2.0 if D.punya(id, "benteng") or D.kota(id) else 1.0

func baru() -> void:
	s = {"w": {}, "sisa": {}}
	for id: String in D.W: s.w[id] = _awal(id)
	_milik.clear()
	_jauh.clear()
	_jaga.clear()

func _awal(id: String) -> Dictionary:
	var maju := 1
	for j: String in SITUS_MAJU: if D.punya(id, j): maju = maxi(maju, SITUS_MAJU[j])
	var p: String = D.W[id][3]
	var pajak := 2 if F.F.has(p) and F.F[p].watak in ["rakus", "perang"] else 1
	return {"pemilik": p, "kemajuan": maju, "maju": 0.0, "resah": PAJAK_RESAH[pajak] if p != "" else 20.0, "pajak": pajak, "benteng": 3 if D.punya(id, "benteng") else 2 if D.punya(id, "markas") else 0, "prajurit": 0, "kerja": {}}

func muat(d: Dictionary) -> void:
	super(d)
	for id: String in s.w.keys(): if not D.ada(id): s.w.erase(id)
	for id: String in D.W:
		var w := _awal(id)
		w.merge(s.w.get(id, {}), true)
		s.w[id] = w
	_milik.clear()
	_jauh.clear()
	_jaga.clear()

# ---------- membaca ----------
func pemilik(id: String) -> String:
	if id == D.RUMAH: return KITA if Sekte.berdiri else ""
	return s.w[id].pemilik if s.w.has(id) else ""
func milik(faksi: String) -> Array:
	if _milik.is_empty():
		for id: String in s.w:
			if id == D.RUMAH: continue
			var p: String = s.w[id].pemilik
			if not _milik.has(p): _milik[p] = []
			_milik[p].append(id)
	var out: Array = _milik.get(faksi, []).duplicate()
	if faksi == pemilik(D.RUMAH): out.push_front(D.RUMAH)
	return out

func info(id: String) -> Dictionary:
	if not s.w.has(id): return {}
	var w: Dictionary = s.w[id].duplicate(true)
	w.erase("prajurit")
	w.pemilik = pemilik(id)
	w.garnisun = {"prajurit": _prajurit(id), "murid": murid_di(id)}
	w.kepala = kepala(id)
	if id == D.RUMAH:      # rumah diurus lewat bangunan
		w.merge({"kemajuan": mini(KEMAJUAN_MAKS, Sekte.bangunan.lv("aula")), "benteng": mini(BENTENG_MAKS, Sekte.bangunan.lv("tembok")), "resah": 0.0, "pajak": 0}, true)
	return w

func murid_di(id: String) -> Array:
	if pemilik(id) != KITA or id == D.RUMAH: return []
	if _jaga.is_empty():
		_jaga[""] = []
		for m: Dictionary in Sekte.murid.semua():
			if not m.tugas.begins_with("garnisun:"): continue
			var di: String = m.tugas.substr(9)
			if not _jaga.has(di): _jaga[di] = []
			_jaga[di].append(m.no)
	return _jaga.get(id, []).duplicate()
## Murid terkuat di garnisun; 0 = tidak ada.
func kepala(id: String) -> int:
	var out := 0
	var kuat := -1.0
	for no: int in murid_di(id):
		var d: float = Sekte.murid.daya(no)
		if d > kuat: kuat = d; out = no
	return out

## Faksi lain menyebar kekuatannya ke semua daerahnya; markas dijaga paling tebal.
func _bagian(id: String) -> float:
	var n := 0.0
	for a: String in milik(s.w[id].pemilik): n += _bobot[a]
	return _bobot[id] / n
func _prajurit(id: String) -> int:
	match pemilik(id):
		"": return 0
		KITA: return Sekte.perang.prajurit() if id == D.RUMAH else s.w[id].prajurit
	return int(Sekte.faksi.info(s.w[id].pemilik).prajurit * _bagian(id))

func bertetangga_kita(id: String) -> bool: return D.tetangga(id).any(func(t: String) -> bool: return pemilik(t) == KITA)
## Daerah luar (selain rumah) yang masih sanggup diurus dari Main Hall.
func batas() -> int: return 2 + 3 * Sekte.bangunan.lv("aula")
func luar() -> int:
	if _milik.is_empty(): milik(KITA)
	return _milik.get(KITA, []).size()
func penuh() -> bool: return luar() >= batas()

func jarak_pusat(id: String) -> int:
	if not _jauh.has(id):
		var pusat: String = _pusat.get(pemilik(id), "")
		_jauh[id] = D.jarak(id, pusat) if pusat != "" else 0
	return _jauh[id]

func daya_prajurit() -> float: return 25.0 + 5.0 * Sekte.bangunan.lv("barak")
## Kekuatan yang harus dikalahkan penyerang, satuan sama dengan Ranah.daya(). faksi.jaga() menyusun orangnya dari angka ini, jadi jangan memanggilnya di sini.
func daya_tahan(id: String) -> float:
	if not s.w.has(id): return 0.0
	var w: Dictionary = s.w[id]
	var p := pemilik(id)
	if p == "": return Ranah.daya(D.TK_LV[D.tingkat(id)] - 6) * 3.0      # penduduk, bandit, dan siluman setempat
	if id == D.RUMAH: return Sekte.perang.daya_jaga(id)
	var d: float = (25.0 + 25.0 * D.tingkat(id)) * (0.5 + 0.1 * w.kemajuan)      # penduduk ikut menjaga, lebih banyak bila makmur
	if p == KITA:
		d += w.prajurit * daya_prajurit()
		for no: int in murid_di(id): d += Sekte.murid.daya(no)
	else: d += Sekte.faksi.daya(p) * _bagian(id)
	return d * (1.0 + (0.2 if p == KITA else 0.1) * w.benteng) * (1.0 - w.resah / 200.0)

# ---------- ekonomi ----------
## 0..1: bagian hasil yang benar-benar sampai. Daerah resah bermalas-malasan, daerah jauh bocor di jalan.
func _lancar(id: String) -> float:
	return (1.0 - 0.9 * s.w[id].resah / 100.0) * clampf(1.0 - 0.04 * (jarak_pusat(id) - 2), 0.5, 1.0)
## Spirit stone per hari pada pajak ringan tanpa resah.
func dasar_pajak(id: String, maju: int) -> float: return _situs[id] * (1.0 + 0.35 * maju)

## Bagian spirit stone dari hasil_harian; faksi lain hanya butuh ini, untuk puluhan daerah tiap hari.
func hasil_batu(id: String) -> int:
	if not s.w.has(id) or pemilik(id) == "": return 0
	if id == D.RUMAH: return 60
	var w: Dictionary = s.w[id]
	var untung := 1.1 if w.pemilik == KITA and not murid_di(id).is_empty() else 1.0
	return int(dasar_pajak(id, w.kemajuan) * PAJAK_KALI[w.pajak] * _lancar(id) * untung)

func hasil_harian(id: String) -> Dictionary:
	if not s.w.has(id) or pemilik(id) == "": return {"stone": 0, "barang": {}}
	if id == D.RUMAH: return {"stone": hasil_batu(id), "barang": {"beras": 8.0, "herb": 3.0, "kayu": 4.0, "batu": 4.0, "embun_awan": 0.2}}      # selalu cukup untuk sekte kecil, jadi tidak ada jalan buntu
	var w: Dictionary = s.w[id]
	var lancar := _lancar(id)
	var barang := {D.PROVINSI[D.provinsi(id)].khas: snappedf((0.2 + 0.03 * w.kemajuan) * lancar, 0.01)}
	var hasil := D.hasil(id)
	for b: String in hasil: barang[b] = snappedf(hasil[b] * (0.6 + 0.2 * w.kemajuan) * lancar, 0.01)
	return {"stone": hasil_batu(id), "barang": barang}

## Biaya mengurus daerah luar per hari; makin jauh makin mahal.
func ongkos(id: String) -> int:
	if id == D.RUMAH or pemilik(id) == "": return 0
	return ceili((5 + 3 * jarak_pusat(id)) * pow(1.35, D.tingkat(id) - 1) + 6 * s.w[id].benteng * D.tingkat(id))

## Penjaga menahan amarah, paling banyak 30. Faksi lain dianggap menjaga secukupnya.
func ketertiban(id: String) -> float:
	if pemilik(id) != KITA: return 12.0
	return minf(25.0, 25.0 * _prajurit(id) / (6.0 * D.tingkat(id) + 6.0)) + (5.0 if not murid_di(id).is_empty() else 0.0)
## Resah bergerak ke angka ini. Daerah makmur makin tidak rela diperas; terlalu banyak daerah membuat semuanya terbengkalai.
## lebih = kelebihan daerah kita; harian menghitungnya sekali untuk semua daerah.
func tuju_resah(id: String, lebih := maxi(0, luar() - batas())) -> float:
	var w: Dictionary = s.w[id]
	var n: float = PAJAK_RESAH[w.pajak] + maxi(0, w.pajak - 1) * w.kemajuan * 2.0 + maxi(0, jarak_pusat(id) - 3) * 1.5 - ketertiban(id)
	if pemilik(id) == KITA: n += lebih * 25.0
	return clampf(n, 0.0, 100.0)

# ---------- mengurus daerah ----------
func _tolak(why: String) -> Dictionary: return {"ok": false, "why": why}
func _urus(id: String) -> String:
	if not s.w.has(id): return "Daerah itu tidak ada"
	if id == D.RUMAH: return "Rumah sekte diurus lewat bangunannya"
	return "" if pemilik(id) == KITA else "Daerah itu bukan milikmu"

## jenis: "kemajuan" | "benteng" -> {ok, why, biaya, hari}
func boleh_bangun(id: String, jenis: String) -> Dictionary:
	var out := {"ok": false, "why": _urus(id), "biaya": {}, "hari": 0}
	if out.why != "": return out
	var w: Dictionary = s.w[id]
	var n: int = w[jenis]
	var tk := D.tingkat(id)
	if jenis == "kemajuan":
		out.biaya = {"stone": int(480 * pow(1.5, tk - 1) * pow(n + 1, 1.3)), "kayu": 10 * (n + 1), "batu": 8 * (n + 1)}
		out.hari = 1 + n / 3
	else:
		out.biaya = {"stone": int(400 * pow(1.45, tk - 1) * pow(1.8, n)), "batu": 40 * (n + 1), "kayu": 15 * (n + 1)}
		if n >= 2: out.biaya.formasi = n - 1
		out.hari = 1 + n
	if n >= (KEMAJUAN_MAKS if jenis == "kemajuan" else BENTENG_MAKS): out.why = "Sudah setinggi yang bisa"
	elif not w.kerja.is_empty(): out.why = "Masih ada pekerjaan di sana"
	elif jenis == "kemajuan" and w.resah >= 60.0: out.why = "Penduduknya sedang marah. Tenangkan dulu"
	else:
		var c: Dictionary = Sekte.kas.cukup(out.biaya)
		out.ok = c.ok
		if not c.ok: out.why = "Bahannya belum cukup"
	return out
func _bangun(id: String, jenis: String) -> Dictionary:
	var c := boleh_bangun(id, jenis)
	if not c.ok: return c
	Sekte.kas.bayar_bahan(c.biaya, "bangun")
	s.w[id].kerja = {"jenis": jenis, "sisa": c.hari}
	Bus.sekte_berubah.emit()
	return c
func bangun_kemajuan(id: String) -> Dictionary: return _bangun(id, "kemajuan")
func bangun_benteng(id: String) -> Dictionary: return _bangun(id, "benteng")

func atur_pajak(id: String, n: int) -> Dictionary:
	var why := _urus(id)
	if why != "": return _tolak(why)
	s.w[id].pajak = clampi(n, 0, 3)
	Bus.sekte_berubah.emit()
	return {"ok": true, "why": ""}

## Menetapkan seluruh isi garnisun. Prajurit diambil dari dan dikembalikan ke cadangan di rumah.
func tempatkan(id: String, prajurit: int, murid: Array) -> Dictionary:
	var why := _urus(id)
	if why != "": return _tolak(why)
	if Sekte.perang.ancaman().any(func(p: Dictionary) -> bool: return p.id == id and p.tempur): return _tolak("Penjaga di sana sedang bertempur")
	var w: Dictionary = s.w[id]
	var tambah: int = clampi(prajurit, 0, GARNISUN_MAKS) - w.prajurit
	if Sekte.perang.bertempur(): return _tolak("Tunggu pertempurannya selesai dulu")
	if tambah > Sekte.perang.prajurit(): return _tolak("Prajurit di rumah tinggal %d" % Sekte.perang.prajurit())
	var lama := murid_di(id)
	var asal := {}      # tugas sebelum dipindah, dikembalikan bila salah satunya ditolak
	for no: int in murid:
		if no in lama: continue
		asal[no] = Sekte.murid.satu(no).get("tugas", "")
		var c: Dictionary = Sekte.murid.beri_tugas(no, "garnisun:" + id)
		_jaga.clear()
		if not c.ok:
			for a: int in murid_di(id): if a not in lama: Sekte.murid.beri_tugas(a, asal[a])
			return c
	for no: int in lama: if no not in murid: Sekte.murid.beri_tugas(no, "")
	_jaga.clear()
	if tambah != 0: Sekte.perang.terap("prajurit", -tambah)
	w.prajurit += tambah
	Bus.sekte_berubah.emit()
	return {"ok": true, "why": ""}
## Prajurit garnisun yang gugur dalam pertempuran.
func gugurkan(id: String, n: int) -> void: s.w[id].prajurit = maxi(0, s.w[id].prajurit - maxi(0, n))

## Satu-satunya jalan pemilik berganti. sebab: perang | berontak | bersatu | runtuh | cerita. Rumah tidak bisa berpindah.
func ganti_pemilik(id: String, faksi: String, sebab: String) -> bool:
	if not s.w.has(id) or id == D.RUMAH or not (faksi in ["", KITA] or F.F.has(faksi)): return false
	var w: Dictionary = s.w[id]
	var lama: String = w.pemilik
	if lama == faksi: return true
	if lama == KITA:      # yang tersisa pulang
		for no: int in murid_di(id): Sekte.murid.beri_tugas(no, "")
		if w.prajurit > 0: Sekte.perang.terap("prajurit", w.prajurit)
	var paksa := sebab in ["perang", "berontak"]
	w.merge({"pemilik": faksi, "prajurit": 0, "kerja": {}, "pajak": 1, "maju": 0.0}, true)
	w.resah = 60.0 if paksa and lama != "" else 30.0
	if paksa:
		w.kemajuan = maxi(0, w.kemajuan - 1)
		w.benteng = maxi(0, w.benteng - 1)
	_milik.clear()
	_jauh.clear()
	_jaga.clear()
	var n := D.nama(id)
	if faksi == KITA: Sekte.kabar("%s sekarang berada di bawah panji %s." % [n, Sekte.nama], "perang", true)
	elif lama == KITA: Sekte.kabar("%s lepas dari tangan kita." % n if faksi == "" else "%s jatuh ke tangan %s." % [n, F.F[faksi].nama], "perang", true)
	elif sebab in ["berontak", "cerita"]:      # perang antar faksi sudah dikabarkan modul faksi
		Sekte.kabar("%s tidak lagi dikuasai siapa pun." % n if faksi == "" else "%s sekarang milik %s." % [n, F.F[faksi].nama], "dunia")
	Bus.wilayah_berubah.emit(id)
	Bus.sekte_berubah.emit()
	return true

func terap(kunci: String, nilai: Variant) -> bool:
	match kunci:
		"wilayah": for id: String in nilai: ganti_pemilik(id, nilai[id], "cerita")
		"resah": for id: String in milik(KITA): s.w[id].resah = clampf(s.w[id].resah + nilai, 0.0, 100.0)
		_: return false
	return true

# ---------- hari ----------
func harian(_hari: int) -> void:
	_jaga.clear()
	if Sekte.berdiri: _terima_hasil()
	var lebih := maxi(0, luar() - batas())
	for id: String in s.w:
		if id == D.RUMAH or s.w[id].pemilik == "": continue
		_kerja(id)
		_suasana(id, lebih)

func _terima_hasil() -> void:
	var stone := 0
	var biaya := 0
	var barang := {}
	var kita := milik(KITA)
	for id: String in kita:
		var h := hasil_harian(id)
		stone += h.stone
		biaya += ongkos(id)
		for b: String in h.barang: barang[b] = barang.get(b, 0.0) + h.barang[b]
	Sekte.kas.masuk(stone, "pajak")
	Sekte.bangunan.simpan_hasil(barang, s.sisa, "daerah")
	if biaya > 0 and not Sekte.kas.bayar(biaya, "rawat"):
		Sekte.kabar("Kas tidak cukup untuk mengurus daerah. Penduduk mulai mengeluh.", "buruk")
		for id: String in kita: if id != D.RUMAH: s.w[id].resah = minf(100.0, s.w[id].resah + 5.0)

func _kerja(id: String) -> void:
	var w: Dictionary = s.w[id]
	if w.kerja.is_empty(): return
	w.kerja.sisa -= 1
	if w.kerja.sisa > 0: return
	var jenis: String = w.kerja.jenis
	w[jenis] = mini(w[jenis] + 1, KEMAJUAN_MAKS if jenis == "kemajuan" else BENTENG_MAKS)
	w.kerja = {}
	if w.pemilik == KITA: Sekte.kabar("%s di %s naik ke tingkat %d." % ["Kemajuan" if jenis == "kemajuan" else "Benteng", D.nama(id), w[jenis]], "baik")

## Marah datang cepat, reda pelan: memeras sebentar lalu berhenti tetap merugi.
func _suasana(id: String, lebih := maxi(0, luar() - batas())) -> void:
	var w: Dictionary = s.w[id]
	var tuju := tuju_resah(id, lebih)
	var dulu: float = w.resah
	w.resah = clampf(lerpf(dulu, tuju, 0.2 if tuju > dulu else 0.08), 0.0, 100.0)
	w.maju += [0.05, 0.015, 0.0, -0.05][w.pajak] if w.resah < 30.0 or w.pajak == 3 else -0.05 if w.resah > 60.0 else 0.0
	if w.maju >= 1.0 and w.kemajuan < KEMAJUAN_MAKS:
		w.kemajuan += 1
		w.maju = 0.0
	elif w.maju < 0.0 and w.kemajuan > 0:
		w.kemajuan -= 1
		w.maju = 0.95
	w.maju = clampf(w.maju, 0.0, 1.0)
	if w.pemilik == KITA and dulu < 65.0 and w.resah >= 65.0:
		Sekte.kabar("Penduduk %s marah besar. Turunkan pajak atau tambah garnisun sebelum mereka memberontak." % D.nama(id), "buruk", true)
		Sekte.bangunkan("Penduduk %s hampir memberontak" % D.nama(id))
	if w.resah >= RESAH_BERONTAK and not (w.pemilik != KITA and D.punya(id, "markas")) and Sekte.rng.randf() < 0.1 + (w.resah - RESAH_BERONTAK) * 0.01: _berontak(id)

func _berontak(id: String) -> void:
	var w: Dictionary = s.w[id]
	var tahan := Sekte.rng.randf() < ketertiban(id) / 40.0
	w.prajurit -= int(w.prajurit * 0.3)
	if not tahan:
		if w.pemilik == KITA: Sekte.bangunkan("%s memberontak" % D.nama(id))
		ganti_pemilik(id, "", "berontak")
		return
	w.resah = 55.0
	w.kemajuan = maxi(0, w.kemajuan - 1)
	if w.pemilik == KITA: Sekte.kabar("Pemberontakan di %s berhasil dipadamkan, tapi kotanya rusak dan sebagian prajurit gugur." % D.nama(id), "perang", true)

# ---------- syarat dan pemeriksaan ----------
func hitung(apa: String) -> int:
	match apa:
		"wilayah": return milik(KITA).size()
		"kemajuan": return milik(KITA).reduce(func(n: int, id: String) -> int: return n + (0 if id == D.RUMAH else s.w[id].kemajuan), 0)
	return -1

func periksa() -> Array[String]:
	var out: Array[String] = []
	if s.w.size() != D.W.size(): out.append("jumlah daerah %d" % s.w.size())
	for id: String in s.w:
		var w: Dictionary = s.w[id]
		if not (w.pemilik in ["", KITA] or F.F.has(w.pemilik)): out.append("%s pemiliknya %s" % [id, w.pemilik])
		if w.kemajuan < 0 or w.kemajuan > KEMAJUAN_MAKS or w.benteng < 0 or w.benteng > BENTENG_MAKS or w.pajak < 0 or w.pajak > 3: out.append(id + " angkanya di luar batas")
		if not is_finite(w.resah) or w.resah < 0.0 or w.resah > 100.0 or w.maju < 0.0 or w.maju > 1.0: out.append("%s resah %s maju %s" % [id, w.resah, w.maju])
		if w.prajurit < 0 or (w.prajurit > 0 and w.pemilik != KITA): out.append("%s garnisun %d" % [id, w.prajurit])
	if s.w[D.RUMAH].pemilik != "": out.append("rumah berpindah tangan")
	return out
