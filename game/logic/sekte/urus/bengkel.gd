extends "res://logic/sekte/urus/bidang.gd"
## Pesanan bengkel: yang diminta bidang lain dulu, lalu persediaan, lalu dagangan.
## Bahan baru diambil dari gudang saat dikerjakan, jadi bahan semua pesanan ditulis minta() supaya tidak dipakai bidang lain.
const NAMA := "Kepala Bengkel"
const IKON := "b_s_alkimia"
const KET := "Membuat pil, alat, dan panji yang ditunggu bidang lain, lalu mengisi persediaan dan barang dagangan."
const KHUSUS := {}
const SETEL := [
	{"id": "stok_pil", "n": "Persediaan pil", "t": "Obat luka dan pil latihan yang selalu ada di gudang, tiap macam.", "j": "angka", "b": 5, "min": 0, "maks": 50, "l": 1},
	{"id": "stok_alat", "n": "Persediaan alat", "t": "Senjata, jubah, dan jimat terbaik yang bisa dibuat, tiap macam.", "j": "angka", "b": 2, "min": 0, "maks": 20, "l": 1},
	{"id": "langka", "n": "Pakai bahan langka", "t": "Inti siluman dan bahan khas daerah boleh dipakai walau tidak ada yang meminta barangnya.", "j": "ya", "b": false},
	{"id": "sisa", "n": "Sisakan bahan mentah", "t": "Tiap bahan biasa disisakan sekian di gudang, kecuali barangnya sedang ditunggu bidang lain.", "j": "angka", "b": 20, "min": 0, "maks": 300, "l": 10},
	{"id": "dagang", "n": "Buat barang dagangan", "t": "Bengkel yang menganggur membuat barang untuk dijual dari bahan yang berlebih.", "j": "ya", "b": true},
	{"id": "untung", "n": "Untung minimum", "t": "Barang dagangan harus lebih mahal sekian persen daripada bahan mentahnya.", "j": "angka", "b": 20, "min": 5, "maks": 80, "l": 5},
	{"id": "antre", "n": "Antrean terpanjang", "t": "Pengurus berhenti memesan kalau daftar pesanan sudah sebanyak ini, termasuk pesananmu.", "j": "angka", "b": 6, "min": 1, "maks": 12, "l": 1},
]
const Barang := preload("res://logic/sekte/data/barang.gd")
const PIL := ["p_luka", "p_heal", "p_latih", "p_latih2"]
const ALAT := [["ped5", "ped4", "ped3", "ped2", "ped1"], ["jub5", "jub4", "jub3", "jub2", "jub1"], ["jim4", "jim3", "jim2", "jim1"]]
const HARI := 3               # kerja paling banyak sekian hari per bengkel, supaya permintaan baru tidak lama menunggu
const TUMPUK := 30            # dagangan yang belum laku di gudang, semua macam
const SEMACAM := 10

static var _info := {}        # barang -> {jalur, bahan, tenaga, lv, langka: bahan yang langka}; resep dan harga dasar tidak pernah berubah
static var _laba := []        # [-untung per tenaga, bukan pedang, barang, persen], terbaik di depan
# catatan kerja hari ini saja
var _mau := {}                # semua pengaturan, dibaca sekali
var _butuh := {}              # bahan yang sudah ada tujuannya
var _sisih := {}              # bahan biasa yang kurang untuk persediaan, dibeli bersama sisanya
var _beban := {}              # jalur -> tenaga yang masih harus dikerjakan
var _jalan := {}              # barang -> jumlah yang sedang dibuat
var _ada := {}                # isi gudang yang bebas; tidak berubah selama kerja() karena pesanan baru mengambil bahan besok
var _lv := {}
var _daya := {}               # dihitung sekali: tiap pesanan membuang ingatan modul bangunan
var _antre := 0
var _ditolak := []

func kerja() -> void:
	var B: RefCounted = Sekte.bangunan
	if _info.is_empty(): _susun()
	for d: Dictionary in [_butuh, _sisih, _beban, _jalan, _ada]: d.clear()
	_antre = 0
	for x: Dictionary in SETEL: _mau[x.id] = atur(x.id)
	for j: String in B.JALUR:
		_lv[j] = B.lv(B.JALUR[j])
		_daya[j] = B.efek(j)
		_beban[j] = 0.0
	for p: Dictionary in B.pesanan(): _hitung(p.id, p.n, p.maju)
	for u: Dictionary in P().usulan(): if u.b == id: _hitung(u.aksi.id, u.aksi.n)
	_ditolak = P().s.tolak.filter(func(u: Dictionary) -> bool: return u.b == id).map(func(u: Dictionary) -> String: return _kunci(u.aksi.id, u.aksi.untuk))
	_pesan_semua()
	for k: String in _butuh: P().minta(id, k, _butuh[k] + _sisih.get(k, 0))

func _pesan_semua() -> void:
	if _lv.values().max() < 1: return P().macet(id, "Belum ada bengkel. Bangun Alchemy Pavilion, Sword Forge, atau Weaving House dulu.")
	var dicari: Dictionary = P().dicari()
	var urut: Array = dicari.keys().filter(func(b: String) -> bool: return _info.has(b))
	urut.sort_custom(func(a: String, b: String) -> bool: return Barang.harga(a) < Barang.harga(b))
	for b: String in urut: _buat(b, dicari[b] - _jalan.get(b, 0), "minta")
	var langka: bool = _mau.langka
	var jaga := {}
	for b: String in PIL:
		if not _layak(b, langka): continue
		jaga[b] = _mau.stok_pil
		_buat(b, dicari.get(b, 0) + jaga[b] - _punya(b), "stok")
	for a: Array in ALAT:
		# yang terbaik dicarikan bahannya; selama belum ada, sisanya diisi tingkat di bawahnya
		var perlu: int = _mau.stok_alat
		var cari := true
		for b: String in a:
			if perlu < 1: break
			if not _layak(b, langka): continue
			jaga[b] = perlu
			var titip: int = dicari.get(b, 0)
			_buat(b, titip + perlu - _punya(b), "stok", cari)
			perlu -= maxi(0, _punya(b) - titip)
			cari = false
	if _mau.dagang: _dagang(jaga, langka)

func _dagang(jaga: Dictionary, langka: bool) -> void:
	var kosong: Array = _beban.keys().filter(func(j: String) -> bool: return _beban[j] <= 0.0 and _daya[j] > 0.0)
	if kosong.is_empty() or _penuh(): return
	var lebih := {}
	var tumpuk := 0
	for b: String in Sekte.kas.isi_gudang():
		if not _info.has(b): continue
		lebih[b] = maxi(0, _bebas(b) - jaga.get(b, 0))
		tumpuk += lebih[b]
	var untung: int = _mau.untung
	for x: Array in _laba:
		if tumpuk >= TUMPUK or kosong.is_empty(): return
		var j: String = _info[x[2]].jalur
		if not j in kosong or x[3] < untung or not _layak(x[2], langka): continue
		_buat(x[2], mini(TUMPUK - tumpuk, SEMACAM - lebih.get(x[2], 0)), "jual")
		if _beban[j] > 0.0: kosong.erase(j)

func _hitung(b: String, n: int, maju := 0.0) -> void:
	var f: Dictionary = _info[b]
	_antre += 1
	_jalan[b] = _jalan.get(b, 0) + n
	_beban[f.jalur] += f.tenaga * n - maju
	_tambah(f.bahan, n - (1 if maju > 0.0 else 0))
func _tambah(bahan: Dictionary, n: int) -> void: if n > 0: for k: String in bahan: _butuh[k] = _butuh.get(k, 0) + bahan[k] * n
func _bebas(b: String) -> int:
	if not _ada.has(b): _ada[b] = P().bebas(id, b)
	return _ada[b]
func _punya(b: String) -> int: return _bebas(b) + _jalan.get(b, 0)
## Dagangan yang ditolak berlaku untuk seisi bengkelnya, supaya besok tidak ditawari golok sesudah menolak pedang.
func _kunci(b: String, untuk: String) -> String: return untuk + (_info[b].jalur if untuk == "jual" else b)
func _layak(b: String, langka: bool) -> bool: return _lv[_info[b].jalur] >= _info[b].lv and (langka or _info[b].langka.is_empty())
func _penuh() -> bool: return P().sisa(id) <= 0 or _antre >= _mau.antre
func _macet(t: String) -> void: if not P().s.macet.has(id): P().macet(id, t)
static func _nama(b: String) -> String: return GS.D.ITEMS[b].name
func _tempat(jalur: String) -> String: return Sekte.bangunan.D.B[Sekte.bangunan.JALUR[jalur]][0]

## cari = bahan yang kurang ditulis minta().
func _buat(b: String, mau: int, untuk: String, cari := untuk != "jual") -> void:
	if mau < 1 or _ditolak and _kunci(b, untuk) in _ditolak: return
	var f: Dictionary = _info[b]
	if _lv[f.jalur] < f.lv: return _macet("%s ditunggu, tapi butuh %s tingkat %d." % [_nama(b), _tempat(f.jalur), f.lv])
	if _daya[f.jalur] <= 0.0: return _macet("%s belum ada petugasnya. Tugaskan murid ke sana." % _tempat(f.jalur))
	if _penuh():
		for p: Dictionary in Sekte.bangunan.pesanan(): if p.tunggu != "": return _macet("Pesanan %s tertahan. %s." % [_nama(p.id), p.tunggu])
		return
	mau = mini(mau, maxi(1 if _beban[f.jalur] <= 0.0 else 0, int((HARI * _daya[f.jalur] - _beban[f.jalur]) / f.tenaga)))
	var n := mau
	var sisa: int = 0 if untuk == "minta" else _mau.sisa
	var rebutan := false
	for k: String in f.bahan:
		var ada := _bebas(k)
		n = mini(n, maxi(0, ada - _butuh.get(k, 0) - (0 if k in f.langka else sisa)) / int(f.bahan[k]))
		rebutan = rebutan or untuk == "stok" and ada < Sekte.kas.gudang(k)
	if n > 0:
		var no: int = P().s.no
		if P().laksana(id, {"id": b, "n": n, "untuk": untuk}, "Memesan %d %s %s" % [n, _nama(b), {"minta": "yang ditunggu bidang lain", "stok": "untuk persediaan", "jual": "untuk dijual"}[untuk]]) or P().s.no > no: _hitung(b, n)
	# persediaan mengalah dari bahan yang sudah ditunggu bidang lain; kalau tidak, keduanya saling mengunci isi gudang
	if n >= mau or not cari or rebutan: return
	_tambah(f.bahan, mau - n)
	if sisa > 0: for k: String in f.bahan: if not k in f.langka: _sisih[k] = sisa
	if P().s.macet.has(id): return
	var kurang: Array = []
	for k: String in f.bahan:
		if _bebas(k) < _butuh[k] + _sisih.get(k, 0): kurang.append(_nama(k))
	_macet("%s kurang %s. Titipkan ke gudang, atau biarkan Pedagang dan Misi mencarinya." % [_nama(b), " dan ".join(kurang)])

## Untung dihitung dibanding menjual bahannya mentah; barang yang juga ada di toko lama dibatasi harga toko itu.
static func _susun() -> void:
	var B: RefCounted = Sekte.bangunan
	for b: String in B.RESEP:
		var bahan: Dictionary = B.RESEP[b][1]
		_info[b] = {"jalur": B.RESEP[b][0], "bahan": bahan, "tenaga": B.tenaga(b), "lv": B.butuh_lv(b), "langka": bahan.keys().filter(func(k: String) -> bool: return GS.D.ITEMS[k].kind in ["inti", "khas"])}
		var modal := 0
		for k: String in bahan: modal += Barang.harga(k) * bahan[k]
		var laba := minf(Barang.harga(b), Sekte.pasar._batas_jual(b)) - modal
		if laba > 0.0: _laba.append([-laba / B.tenaga(b), int(not b.begins_with("ped")), b, 100.0 * laba / modal])      # pedang laku di semua kota
	_laba.sort()

func boleh(aksi: Dictionary) -> Dictionary:
	var c: Dictionary = Sekte.bangunan.boleh_pesan(aksi.get("id", ""), aksi.get("n", 0))
	if not c.ok: return c
	var bahan: Dictionary = Sekte.bangunan.RESEP[aksi.id][1]
	for k: String in bahan:
		var kurang: int = bahan[k] * aksi.n - P().bebas(id, k)
		for p: Dictionary in Sekte.bangunan.pesanan(): kurang += Sekte.bangunan.RESEP[p.id][1].get(k, 0) * (p.n - (1 if p.maju > 0.0 else 0))
		if kurang > 0: return {"ok": false, "why": "Kurang %d %s di gudang" % [kurang, _nama(k)]}
	return c
func lakukan(aksi: Dictionary) -> Dictionary: return Sekte.bangunan.pesan(aksi.id, aksi.n)
