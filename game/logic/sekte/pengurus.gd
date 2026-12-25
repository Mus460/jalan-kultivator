extends "res://logic/sekte/modul.gd"
## Pengurus sekte: sebelas bidang di logic/sekte/urus/ yang mengerjakan urusan harian memakai fungsi, biaya, dan batas yang sama dengan pemain.
## Rantainya: yang butuh bahan menulis minta(), yang belakangan (bengkel, misi, pedagang) memenuhinya; uangnya dibagi dana() menurut bobot.
const Arah := preload("res://logic/sekte/urus/arah.gd")
const BIDANG := ["bendahara", "gerbang", "pelatih", "pembangun", "wilayah", "panglima", "diplomat", "kuil", "bengkel", "misi", "pedagang"]
const UMUM := [
	{"id": "_tingkat", "n": "Cara kerja", "t": "Usul dulu: menunggu persetujuanmu. Jalan sendiri: langsung dikerjakan.", "j": "pilih", "b": 2, "p": [[0, "Mati"], [1, "Usul dulu"], [2, "Jalan sendiri"]]},
	{"id": "_bobot", "n": "Bagian anggaran", "t": "Makin besar, makin banyak uang yang boleh dipakai bidang ini.", "j": "angka", "b": 2, "min": 0, "maks": 5, "l": 1},
]
## Tidak pernah membayar apa pun, jadi tidak mendapat bagian anggaran.
const GRATIS := ["gerbang", "kuil", "bengkel", "misi"]
const RUGI := 24               # kalau sekte rugi, kerugian sekian hari ke depan cuma boleh dipakai Bendahara, Pedagang, dan Kepala Tukang
const DATA_RUGI := 12          # belum sebanyak ini hari tercatat, untung ruginya belum bisa dinilai
const RUTIN := ["hasil", "dagang", "pajak", "upeti", "misi", "karavan"]
## Syarat aturan: [kalimat, nilai awal, langkah, terbesar]; langkah 0 = tanpa angka.
const JIKA := {
	"diserang": ["Ada pasukan musuh datang", 0, 0, 0], "perang": ["Sedang berperang dengan sekte lain", 0, 0, 0],
	"kas_kurang": ["Uang kas habis dalam %d hari", 3, 1, 60], "kas_lebih": ["Uang kas cukup lebih dari %d hari", 30, 5, 300],
	"makan_kurang": ["Makanan habis dalam %d hari", 3, 1, 30], "gudang_penuh": ["Gudang terisi lebih dari %d%%", 90, 5, 100],
	"nganggur": ["Murid menganggur lebih dari %d orang", 5, 1, 100], "prajurit_kurang": ["Prajurit di rumah kurang dari %d", 30, 10, 2000],
}
## Akibat aturan; dua yang pertama diikuti nama bidang, yang terakhir nama arah.
const MAKA := {"dahulukan": "Dahulukan", "henti": "Hentikan", "arah": "Pindah ke arah"}
const ATURAN_MAKS := 8
const RACIKAN_MAKS := 3
const USULAN_MAKS := 12
const USULAN_HARI := 6
const CATAT_MAKS := 150
const LANGKAH := 3             # tindakan sehari tiap bidang tanpa kepala
const PANGKAT := ["luar", "dalam", "inti", "tetua", "wakil"]

const BELANJA := ["pelatih", "panglima", "diplomat"]      # tidak menghasilkan uang: selama sekte rugi, modal sekian hari didahulukan untuk bangunan
const RUGI_BELANJA := 96
const MODAL := 40000            # di bawah ini belanja menunggu pasar pertama; sekte kaya tidak perlu menunggu
var _b := {}
var _dana := {}
var _rugi := 0                  # kerugian rutin sehari, dihitung sekali tiap pagi
var _no_awal := 0
var _tahan := false              # modal ditahan untuk pasar pertama
var _sisa := {}                # bidang -> tindakan yang tersisa hari ini
var _paksa := {}               # {arah, dahulukan: [], henti: []} dari aturan yang sedang berlaku
var _peta := {}                # "<bidang>:<id>" -> baris SETEL
var _sasaran := {}             # bidang -> uang yang sedang ditabung hari ini
var _aman := -1                # simpanan aman hari ini; -1 = hitung lagi
var _masuk := -1               # pemasukan rutin hari ini; -1 = hitung lagi

func _init() -> void:
	for b: String in BIDANG:
		_b[b] = load("res://logic/sekte/urus/%s.gd" % b).new()
		_b[b].id = b
		for x: Dictionary in setelan(b): _peta[b + ":" + x.id] = x
	baru()

func baru() -> void:
	s = {"nyala": false, "arah": "seimbang", "besar": false, "setel": {}, "khusus": {}, "kepala": {}, "racikan": {}, "minta": {}, "tabung": {}, "macet": {}, "usul": [], "tolak": [], "no": 0, "catat": [],
		"aturan": [{"jika": "diserang", "nilai": 0, "maka": "dahulukan:panglima"}, {"jika": "kas_kurang", "nilai": 3, "maka": "henti:pembangun"}]}
	_paksa = {}
	_dana = {}
	_sisa = {}
	_sasaran = {}
	_aman = -1
	_masuk = -1
func siap() -> void: _bersihkan()

## Simpanan dari versi lain: pengaturan yang sudah tidak ada dibuang, yang di luar batas dijepit.
func _bersihkan() -> void:
	if not Arah.ARAH.has(s.arah): s.arah = "seimbang"
	for k: String in s.setel.keys(): if not _peta.has(k) or not _sah(_peta[k], s.setel[k]): s.setel.erase(k)
	for k: String in s.kepala.keys(): if not k in BIDANG: s.kepala.erase(k)
	for k: String in s.khusus.keys(): if not _b.has(k.get_slice(":", 0)): s.khusus.erase(k)
	s.aturan = s.aturan.filter(_aturan_sah)
	s.usul = s.usul.filter(func(u: Dictionary) -> bool: return _b.has(u.b))

static func _sah(x: Dictionary, v: Variant) -> bool:
	match x.j:
		"angka": return v is int and v >= x.min and v <= x.maks
		"ya": return v is bool
	return x.p.any(func(p: Array) -> bool: return typeof(p[0]) == typeof(v) and p[0] == v)

# ---------- pengaturan ----------
func bidang(b: String) -> RefCounted: return _b[b]
func setelan(b: String) -> Array: return (UMUM.slice(0, 1) if b in GRATIS else UMUM) + _b[b].SETEL
func aktif() -> bool: return s.nyala and Sekte.berdiri
func arah() -> String: return _paksa.get("arah", s.arah)
## Yang dipakai hari ini: arah darurat dari aturan, lalu pilihan pemain, lalu arah sekte, lalu bawaan.
func nilai(b: String, k: String) -> Variant:
	var kunci := b + ":" + k
	if k == "_tingkat" and b in _paksa.get("henti", []): return 0
	if _paksa.has("arah") and Arah.ARAH[_paksa.arah].setel.has(kunci): return Arah.ARAH[_paksa.arah].setel[kunci]
	return s.setel[kunci] if s.setel.has(kunci) else Arah.ARAH[s.arah].setel.get(kunci, _peta[kunci].b)
func diubah(b: String, k: String) -> bool: return s.setel.has(b + ":" + k)
func atur(b: String, k: String, v: Variant) -> bool:
	var kunci := b + ":" + k
	if not _peta.has(kunci) or not _sah(_peta[kunci], v): return false
	s.setel[kunci] = v
	return _ubah()
func pulihkan(b: String) -> void:
	for k: String in s.setel.keys(): if k.begins_with(b + ":"): s.setel.erase(k)
	_ubah()
func nyalakan(v: bool) -> void:
	s.nyala = v
	_ubah()
## Memilih arah membuang pengaturan sendiri; simpan dulu sebagai racikan kalau masih mau dipakai.
func pilih_arah(a: String) -> bool:
	if not Arah.ARAH.has(a): return false
	s.arah = a
	s.setel = {}
	return _ubah()
func _ubah() -> bool:
	_aman = -1
	_masuk = -1
	Bus.sekte_berubah.emit()
	return true

func khusus(b: String, sasaran: String) -> Variant: return s.khusus.get(b + ":" + sasaran, _b[b].KHUSUS.get("b"))
func atur_khusus(b: String, sasaran: String, v: Variant) -> bool:
	if not _b[b].KHUSUS.get("p", []).any(func(p: Array) -> bool: return typeof(p[0]) == typeof(v) and p[0] == v): return false
	_tulis_khusus(b, sasaran, v)
	return _ubah()
func _tulis_khusus(b: String, sasaran: String, v: Variant) -> void:
	if v == _b[b].KHUSUS.b: s.khusus.erase(b + ":" + sasaran)
	else: s.khusus[b + ":" + sasaran] = v
## Menyalin satu pilihan ke semua sasaran bidang itu.
func samakan(b: String, v: Variant) -> void:
	for x: Dictionary in _b[b].sasaran(): _tulis_khusus(b, x.id, v)
	_ubah()

func kepala(b: String) -> Dictionary: return Sekte.murid.satu(int(s.kepala.get(b, -1)))
func angkat(b: String, no: int) -> bool:
	if no < 0: s.kepala.erase(b)
	elif Sekte.murid.satu(no).is_empty() or not b in BIDANG: return false
	else:
		for k: String in s.kepala.keys(): if s.kepala[k] == no: s.kepala.erase(k)      # satu orang satu bidang
		s.kepala[b] = no
	return _ubah()
func langkah(b: String) -> int:
	var m := kepala(b)
	return LANGKAH + (0 if m.is_empty() else 1 + PANGKAT.find(m.pangkat))

# ---------- racikan ----------
func simpan_racikan(slot: int) -> bool:
	if slot < 1 or slot > RACIKAN_MAKS: return false
	s.racikan[str(slot)] = {"arah": s.arah, "besar": s.besar, "setel": s.setel.duplicate(true), "aturan": s.aturan.duplicate(true)}
	return _ubah()
func pakai_racikan(slot: int) -> bool:
	if not s.racikan.has(str(slot)): return false
	s.merge(s.racikan[str(slot)].duplicate(true), true)
	_bersihkan()
	return _ubah()

# ---------- aturan ----------
func _aturan_sah(a: Dictionary) -> bool:
	var m: PackedStringArray = str(a.get("maka", "")).split(":")
	return JIKA.has(a.get("jika")) and a.get("nilai") is int and a.nilai >= 0 and a.nilai <= JIKA[a.jika][3] and m.size() == 2 and MAKA.has(m[0]) and (Arah.ARAH.has(m[1]) if m[0] == "arah" else m[1] in BIDANG)
## ke = -1 menambah.
func tulis_aturan(ke: int, a: Dictionary) -> bool:
	if not _aturan_sah(a) or ke >= s.aturan.size() or ke < 0 and s.aturan.size() >= ATURAN_MAKS: return false
	if ke < 0: s.aturan.append(a)
	else: s.aturan[ke] = a
	return _ubah()
func hapus_aturan(ke: int) -> void:
	if ke >= 0 and ke < s.aturan.size(): s.aturan.remove_at(ke)
	_ubah()
func berlaku(a: Dictionary) -> bool:
	match a.jika:
		"diserang": return not Sekte.perang.ancaman().is_empty()
		"perang": return Sekte.faksi.daftar().any(func(f: String) -> bool: return Sekte.faksi.status(f) == "perang")
		"kas_kurang": return Sekte.kas.isi() < pengeluaran() * a.nilai
		"kas_lebih": return Sekte.kas.isi() > pengeluaran() * a.nilai
		"makan_kurang": return Sekte.kas.bekal() < int(Sekte.murid.biaya_harian().porsi) * a.nilai
		"gudang_penuh": return (Sekte.kas.muat_gudang() - Sekte.kas.ruang()) * 100 > Sekte.kas.muat_gudang() * a.nilai
		"nganggur": return Sekte.murid.semua().filter(func(m: Dictionary) -> bool: return m.tugas == "" and m.luka <= 0).size() > a.nilai
		"prajurit_kurang": return Sekte.perang.prajurit() < a.nilai
	return false
func _timbang() -> void:
	_paksa = {"dahulukan": [], "henti": []}
	for a: Dictionary in s.aturan:
		if not berlaku(a): continue
		var m: PackedStringArray = a.maka.split(":")
		if m[0] == "arah": _paksa.arah = _paksa.get("arah", m[1])      # aturan teratas menang
		else: _paksa[m[0]].append(m[1])

# ---------- uang dan bahan ----------
## Gaji, upah, makan, dan perawatan sehari seolah makanannya dibeli semua.
func pengeluaran() -> int:
	var b: Dictionary = Sekte.murid.biaya_harian()
	return int(b.gaji) + int(b.porsi) * Sekte.murid.HARGA_PORSI + Sekte.perang.upah_harian() + Sekte.bangunan.perawatan()
## Pemasukan rutin sehari, rata-rata selama hari-hari yang masih tercatat di laporan kas.
func pemasukan() -> int:
	if _masuk < 0:
		_masuk = 0
		for c: Dictionary in Sekte.kas.s.catat: for k: String in RUTIN: _masuk += c.masuk.get(k, 0)
		_masuk /= maxi(1, Sekte.kas.s.catat.size())
	return _masuk
func aman() -> int:
	if _aman < 0: _aman = pengeluaran() * int(nilai("bendahara", "cadangan"))      # diingat: dipakai tiap tindakan, padahal menghitungnya menyapu semua murid
	return _aman
func _bagi() -> void:
	_aman = -1
	_masuk = -1
	var bebas_ := maxi(0, Sekte.kas.isi() - aman())
	var bobot := {}
	var total := 0
	var tabung_ := 0
	for b: String in BIDANG:
		var dulu: bool = b in _paksa.get("dahulukan", [])
		bobot[b] = 0 if b in GRATIS or nilai(b, "_tingkat") == 0 else int(nilai(b, "_bobot")) * (3 if dulu else 1)
		if bobot[b] == 0: s.tabung.erase(b)
		total += bobot[b]
		tabung_ += s.tabung.get(b, 0)
		_sisa[b] = langkah(b) * (2 if dulu else 1)
	var susut := minf(1.0, float(bebas_) / maxi(1, tabung_))
	var baru_: float = maxi(0, bebas_ - tabung_) * int(nilai("bendahara", "sehari")) / 100.0
	for b: String in BIDANG: _dana[b] = int(s.tabung.get(b, 0) * susut) + int(baru_ * bobot[b] / maxi(1, total))
	_rugi = maxi(0, pengeluaran() - pemasukan())
	var bangun: bool = nilai("pembangun", "_tingkat") > 0
	_tahan = bangun and bebas_ < MODAL and nilai("pembangun", "baru") > 0 and khusus("pembangun", "pasar") != "jangan" and not Sekte.bangunan.daftar().any(func(b: Dictionary) -> bool: return b.id == "pasar")
	if bangun: for b: String in BELANJA: if not b in _paksa.get("dahulukan", []): _dana[b] = 0 if _tahan else mini(_dana[b], maxi(0, bebas_ - _rugi * RUGI_BELANJA))
	if Sekte.kas.s.catat.size() < DATA_RUGI: return
	var boleh_ := maxi(0, bebas_ - _rugi * RUGI)
	for b: String in BIDANG: if not b in ["bendahara", "pedagang", "pembangun"]: _dana[b] = mini(_dana[b], boleh_)      # modal dagang dan bangunan penghasil yang membuat sekte rugi pulih
## Uang yang masih boleh dipakai bidang ini hari ini.
func dana(b: String) -> int: return mini(_dana.get(b, 0), maxi(0, Sekte.kas.isi() - aman()))
## Jatah yang tidak terpakai hangus tiap hari, kecuali ditabung untuk satu pembelian seharga n. Ditulis lagi tiap kali bidang itu bekerja.
## Yang lebih mahal dari separuh uang bebas belum ditabung, supaya bidang lain tidak ikut berhenti.
func tabung(b: String, n: int) -> void: if n * 2 <= Sekte.kas.isi() - aman(): _sasaran[b] = maxi(n, _sasaran.get(b, 0))
## Ongkos karavan yang sudah dihitung untung boleh diambil dari simpanan, paling banyak seperempat kas. Tanpa ini kas yang tipis menghentikan karavan, lalu makin tipis.
func jalan() -> int: return dana("pedagang") if int(nilai("pedagang", "_bobot")) == 0 else maxi(dana("pedagang"), Sekte.kas.isi() / 4)
func sisa(b: String) -> int: return _sisa.get(b, 0)

## Bahan yang ditunggu bidang b; diganti tiap kali bidang itu bekerja.
func minta(b: String, id: String, n: int) -> void:
	if n > 0: s.minta.get_or_add(b, {})[id] = maxi(n, s.minta[b].get(id, 0))
## Yang belum ada di gudang dari semua permintaan: {id: n}
func dicari() -> Dictionary:
	var out := {}
	for b: String in s.minta: for id: String in s.minta[b]: out[id] = out.get(id, 0) + s.minta[b][id]
	for id: String in out.keys():
		out[id] -= Sekte.kas.gudang(id)
		if out[id] <= 0: out.erase(id)
	return out
## Isi gudang yang boleh dipakai bidang b tanpa mengambil titipan bidang lain.
func bebas(b: String, id: String) -> int:
	var n: int = Sekte.kas.gudang(id)
	for x: String in s.minta: if x != b: n -= s.minta[x].get(id, 0)
	return maxi(0, n)
## Biaya {stone, barang: n} terbayar dari dana bidang dan gudang saja; tas pemain tidak pernah disentuh.
func sanggup(b: String, biaya: Dictionary) -> bool:
	for k: String in biaya: if biaya[k] > (dana(b) if k == "stone" else bebas(b, k)): return false
	return true

# ---------- tindakan ----------
## Satu-satunya jalan bidang bertindak. aksi hanya berisi JSON karena usulan ikut tersimpan. besar = keputusan yang sulit ditarik kembali.
## true = sudah dikerjakan.
func laksana(b: String, aksi: Dictionary, teks: String, biaya := 0, besar := false) -> bool:
	if _sisa.get(b, 0) <= 0 or biaya > 0 and biaya > (jalan() if aksi.get("j") == "karavan" else dana(b)): return false
	if nilai(b, "_tingkat") == 1 or besar and not s.besar:
		_usulkan(b, aksi, teks, biaya)
		return false
	return _kerjakan(b, aksi, teks).ok

func _kerjakan(b: String, aksi: Dictionary, teks: String) -> Dictionary:
	var c: Dictionary = _b[b].boleh(aksi)
	if not c.ok: return c
	var dulu: int = Sekte.kas.s.total_keluar
	c = _b[b].lakukan(aksi)
	var pakai: int = Sekte.kas.s.total_keluar - dulu
	_dana[b] = maxi(0, _dana.get(b, 0) - pakai)
	_sisa[b] = _sisa.get(b, 0) - 1
	if s.tabung.has(b): s.tabung[b] = mini(s.tabung[b], _dana[b])      # usulan disetujui sesudah jatahnya ditabung
	if c.ok:
		s.catat.append({"hari": Sekte.hari, "b": b, "t": teks, "biaya": pakai})
		s.catat = s.catat.slice(-CATAT_MAKS)
	return c

func _usulkan(b: String, aksi: Dictionary, teks: String, biaya: int) -> void:
	var sama := func(u: Dictionary) -> bool: return u.b == b and u.aksi == aksi
	if s.usul.size() >= USULAN_MAKS or s.usul.any(sama) or s.tolak.any(sama): return
	s.no += 1
	_sisa[b] -= 1
	s.usul.append({"no": s.no, "b": b, "aksi": aksi, "t": teks, "biaya": biaya, "hari": Sekte.hari})
func usulan() -> Array: return s.usul
func setujui(no: int) -> Dictionary:
	for u: Dictionary in s.usul:
		if u.no != no: continue
		var c := _kerjakan(u.b, u.aksi, u.t)
		if c.ok: s.usul.erase(u)
		_ubah()
		return c
	return {"ok": false, "why": "Usulan ini sudah tidak ada"}
func tolak(no: int) -> void:
	for u: Dictionary in s.usul.duplicate():
		if u.no != no: continue
		s.usul.erase(u)
		s.tolak.append({"b": u.b, "aksi": u.aksi, "hari": Sekte.hari})
	_ubah()

## Kenapa bidang ini tidak bisa maju, satu kalimat untuk pemain.
func macet(b: String, teks: String) -> void: s.macet[b] = teks
func laporan(sejak := 0) -> Array: return s.catat.filter(func(x: Dictionary) -> bool: return x.hari >= sejak)

## Sehari dipecah per bidang: Sekte menjalankan mulai() lalu satu giliran() tiap bingkai supaya pergantian hari tidak tersendat.
func harian(hari: int) -> void:
	mulai(hari)
	if aktif(): for b: String in BIDANG: giliran(b)
func mulai(hari: int) -> void:
	for k: String in s.kepala.keys(): if kepala(k).is_empty(): s.kepala.erase(k)
	for k: String in s.khusus.keys(): if k.begins_with("pelatih:") and Sekte.murid.satu(int(k.get_slice(":", 1))).is_empty(): s.khusus.erase(k)
	if not aktif(): return
	_timbang()
	_bagi()
	s.tolak = s.tolak.filter(func(x: Dictionary) -> bool: return hari - x.hari < USULAN_HARI)
	s.usul = s.usul.filter(func(u: Dictionary) -> bool: return hari - u.hari < USULAN_HARI and _b[u.b].boleh(u.aksi).ok)
	_no_awal = s.no
	_sasaran = {}
func giliran(b: String) -> void:
	s.minta.erase(b)
	s.macet.erase(b)
	if nilai(b, "_tingkat") > 0: _b[b].kerja()
	if _tahan and b in BELANJA and s.macet.has(b) and _dana[b] == 0: s.macet[b] = "Belanjanya menunggu Market Street berdiri, supaya sekte punya pemasukan dulu."
	if b != BIDANG[-1]: return
	s.tabung = {}
	for x: String in _sasaran: if _dana[x] > 0: s.tabung[x] = mini(_dana[x], _sasaran[x])
	if s.no > _no_awal: Sekte.kabar("Pengurus punya %d usulan baru untukmu." % (s.no - _no_awal), "dunia", true)

func hitung(apa: String) -> int: return -1 if apa != "pengurus" else BIDANG.filter(func(b: String) -> bool: return nilai(b, "_tingkat") > 0).size() if aktif() else 0

func periksa() -> Array[String]:
	var out: Array[String] = []
	for k: String in s.setel: if not _peta.has(k) or not _sah(_peta[k], s.setel[k]): out.append("setelan %s = %s" % [k, s.setel[k]])
	for a: String in Arah.ARAH: for k: String in Arah.ARAH[a].setel: if not _peta.has(k) or not _sah(_peta[k], Arah.ARAH[a].setel[k]): out.append("arah %s: %s" % [a, k])
	if s.usul.size() > USULAN_MAKS or s.catat.size() > CATAT_MAKS or s.aturan.size() > ATURAN_MAKS: out.append("daftar kepanjangan")
	for b: String in s.tabung: if not b in BIDANG or not s.tabung[b] is int or s.tabung[b] < 1: out.append("tabungan %s %s" % [b, s.tabung[b]])
	for b: String in s.minta: for id: String in s.minta[b]: if s.minta[b][id] <= 0 or not GS.D.ITEMS.has(id): out.append("minta %s %s" % [b, id])
	return out
