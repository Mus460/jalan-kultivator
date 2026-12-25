extends "res://logic/sekte/modul.gd"
## Murid: datang di gerbang, diterima, berlatih, bertugas, menua, pergi, gugur, dan tercatat. Bentuk satu murid: RANCANGAN.md bagian 3.
## Tambahan kunci murid: balik (tugas sebelum misi), sahabat (no), pil (terobosan siap), gagal (berturut), pendam (bakat tersembunyi),
## cuci (Root Washing Pill terpakai), tambah (umur dari persik), hadiah (hari terakhir diberi), waris (peringatan yang sudah keluar).
## s.murid berupa Array: JSON.stringify mengurutkan kunci kamus, dan urutan yang berubah sesudah dimuat akan mengubah undian.
const Data := preload("res://logic/sekte/data/nama_murid.gd")
const Ranah := preload("res://logic/sekte/data/ranah.gd")
const Barang := preload("res://logic/sekte/data/barang.gd")
const Bgn := preload("res://logic/sekte/data/bangunan.gd")
const Wil := preload("res://logic/sekte/data/wilayah.gd")

const MAKS := 300                 # paling banyak murid, berapa pun ranjangnya
const HARI_TAHUN := 24.0
const UMUR_TEMPUR := 18
const PANGKAT := ["luar", "dalam", "inti", "tetua", "wakil"]
const PANGKAT_NAMA := {"luar": "Murid Luar", "dalam": "Murid Dalam", "inti": "Murid Inti", "tetua": "Tetua", "wakil": "Wakil Ketua"}
const PANGKAT_GAJI := {"luar": 1.0, "dalam": 1.4, "inti": 2.2, "tetua": 3.5, "wakil": 5.0}
const PANGKAT_BETAH := {"luar": 0.0, "dalam": 3.0, "inti": 6.0, "tetua": 10.0, "wakil": 14.0}
const SYARAT_PANGKAT := {"dalam": [4, 10], "inti": [12, 60], "tetua": [24, 200], "wakil": [36, 500]}      # [tahap, jasa]
const HARGA_PORSI := 5            # beli makan mendadak bila gudang kosong, sedikit lebih mahal dari beras kota
const PORSI := {"beras": 1, "ikan": 2, "daging": 2}
const JAUH := ["misi", "perang", "karavan"]      # sedang di luar, tidak bisa ditugaskan ulang
const LATIH_TUGAS := {"": 1.0, "b": 0.5, "garnisun": 0.6, "ikut": 1.2, "misi": 0.0, "perang": 0.3, "karavan": 0.3}
const ALAT := {"senjata": [0.0, 0.10, 0.20, 0.35, 0.50, 0.75], "jubah": [0.0, 0.05, 0.10, 0.17, 0.25, 0.38], "jimat": [0.0, 0.04, 0.08, 0.14, 0.20]}
const TAHAP_MISI := [0, 2, 8, 15, 23, 31, 40, 49, 58, 68]      # tahap seorang murid yang pantas untuk misi tingkat 1..9
const URUT_TUGAS := ["pangan", "produksi", "kehidupan", "pertahanan", "latihan", "dagang", "agung", "inti"]
const REGU_IKUT := 3
const GERBANG_MAKS := 12
const RIWAYAT_MAKS := 24

var _idx := {}                    # no -> murid hidup
var _k := {}                      # efek bangunan dan suasana; dibuang tiap ada yang berubah
var _wk := {}                     # no -> angka watak gabungan
static var DAYA := range(Ranah.PUNCAK + 1).map(Ranah.daya)
static var BUTUH := range(Ranah.PUNCAK + 1).map(func(t: int) -> float: return 0.6 * pow(1.035, t))      # hari latihan dasar per tahap
static var UMUR := range(Ranah.PUNCAK + 1).map(func(t: int) -> int: return Ranah.R[Ranah.ranah(t)][5])
static var GAJI := range(Ranah.PUNCAK + 1).map(func(t: int) -> float: return 2.0 * pow(1.05, t))
static var _daerah := {}          # tingkat -> daerah tujuan misi

func _init() -> void:
	Bus.sekte_berubah.connect(_lupa)
	Bus.stage_up.connect(func(_t: int, _b: bool) -> void: _lupa())
func _lupa() -> void: _k = {}

func baru() -> void:
	s = {"urut": 1, "murid": [], "calon": [], "mati": [], "papan": [], "jalan": [], "selesai": 0}
	_idx = {}
	_wk = {}
	_lupa()

func muat(d: Dictionary) -> void:
	super(d)
	for m: Dictionary in s.murid: _idx[m.no] = m

# ---------- Daftar ----------
func semua() -> Array: return s.murid
func satu(no: int) -> Dictionary: return _idx.get(no, {})
func jumlah() -> int: return s.murid.size()
func tempat() -> int: return mini(MAKS, roundi(Sekte.bangunan.efek("tempat")))      # dibulatkan: goresan kecil jangan menghilangkan ranjang atau regu
func calon() -> Array: return s.calon
func almarhum() -> Array: return s.mati
func teman_regu() -> Array: return s.murid.filter(func(m: Dictionary) -> bool: return m.tugas == "ikut")
func umur(m: Dictionary) -> int: return floori((Sekte.hari - m.lahir) / HARI_TAHUN)
func umur_maks(m: Dictionary) -> int: return UMUR[m.tahap] + int(m.tambah)
func nama_asal(m: Dictionary) -> String: return Data.ASAL[m.asal][0] if Data.ASAL.has(m.asal) else "Anakmu" if m.asal == "anak" else "Tokoh" if m.tokoh != "" else m.asal
## Bakat yang terlihat pemain. Bakat terpendam baru tampak saat menyamar atau sesudah terobosan besar pertamanya.
func bakat_tampak(m: Dictionary) -> int: return mini(100, m.bakat + (int(m.pendam) if Sekte.samar.efek("bakat") > 0 else 0))
static func jenis_tugas(t: String) -> String: return "" if t == "" else t.get_slice(":", 0)
const PENJAGA := 3
const STOK_JAGA := 15
## Yang menjaga pinggiran Cloudrest: petugas bangunan pertahanan dulu, lalu yang menganggur.
func penjaga() -> Array:
	var kuat: Array = s.murid.filter(func(m: Dictionary) -> bool: return m.tokoh == "" and boleh_tempur(m))
	var out: Array = kuat.filter(func(m: Dictionary) -> bool: return m.tugas.begins_with("b:") and Bgn.B.get(Sekte.bangunan.satu(int(m.tugas.trim_prefix("b:"))).get("id", ""), ["", ""])[1] == "pertahanan")
	return (out + kuat.filter(func(m: Dictionary) -> bool: return m.tugas == "")).slice(0, PENJAGA)
## Hasil buruan semalam masuk gudang sekte: sedikit dan tetap, berapa pun monster yang terlihat diusir.
func _hasil_jaga() -> void:
	if Sekte.kas.gudang("kulit") >= STOK_JAGA: return      # jangan sampai gudang penuh oleh kulit
	var n := penjaga().size()
	if n == 0 or Sekte.kas.ruang() < 3 * n: return
	Sekte.kas.simpan_barang("daging", 2 * n)
	Sekte.kas.simpan_barang("kulit", n)
	Sekte.kabar("%d murid mengusir siluman di pinggiran sekte. %d Beast Meat dan %d Beast Hide masuk gudang." % [n, 2 * n, n], "baik")

func boleh_tempur(m: Dictionary) -> bool: return umur(m) >= UMUR_TEMPUR and m.luka <= 0 and not jenis_tugas(m.tugas) in JAUH

# ---------- Membuat orang ----------
## opsi menimpa isi apa pun; watak yang tidak dikenal diganti. Belum masuk sekte: lihat masukkan().
func buat(opsi := {}) -> Dictionary:
	var g: RandomNumberGenerator = Sekte.rng
	var asal: String = opsi.get("asal", _undi_asal())
	var a: Array = Data.ASAL.get(asal, ["", "", 0, 18, 24, 0, 0])
	var jk: String = opsi.get("jk", "l" if g.randf() < 0.5 else "p")
	var bakat := clampi(roundi(g.randfn(34.0 + minf(14.0, sqrt(maxf(0.0, Sekte.samar.nama_baik())) * 0.6), 14.0)) + int(a[5]), 5, 88)
	if g.randf() < 0.02: bakat = mini(99, bakat + 35)
	var m := {"no": 0, "nama": "", "jk": jk, "lahir": Sekte.hari - roundi(g.randf_range(a[3], a[4] + 0.9) * HARI_TAHUN), "akar": Data.ELEMEN[g.randi_range(0, 4)], "bakat": bakat,
		"watak": [], "tahap": g.randi_range(0, int(a[6])), "xp": 0.0, "setia": -1.0, "sehat": 1.0, "luka": 0, "pangkat": "luar", "tugas": "",
		"alat": {"senjata": "", "jubah": "", "jimat": ""}, "asal": asal, "jasa": 0, "tokoh": "", "riwayat": [],
		"balik": "", "sahabat": 0, "pil": 0, "gagal": 0, "pendam": g.randi_range(12, 30) if g.randf() < 0.08 else 0, "cuci": 0, "tambah": 0, "hadiah": -1, "waris": 0}
	if not Data.ASAL.has(asal) and not asal in ["anak", "cerita"]: m.riwayat.append("Dulu murid %s." % asal)
	if a[1] != "": m.riwayat.append(a[1].format({"w": Wil.nama(_daerah_acak())}))
	for k: String in opsi: if m.has(k): m[k] = opsi[k].duplicate(true) if opsi[k] is Array or opsi[k] is Dictionary else opsi[k]
	if m.nama == "": m.nama = _nama_baru(m.jk)
	m.watak = _lengkapi_watak(m.watak)
	m.bakat = clampi(int(m.bakat), 1, 100)
	m.tahap = clampi(int(m.tahap), 0, Ranah.PUNCAK)
	if m.setia < 0: m.setia = clampf(52.0 + _watak(m).setia, 20.0, 80.0)
	m.no = s.urut
	s.urut += 1
	return m

func _undi_asal() -> String:
	var total := 0
	for a: String in Data.ASAL: total += Data.ASAL[a][2]
	var n: int = Sekte.rng.randi_range(1, total)
	for a: String in Data.ASAL:
		n -= Data.ASAL[a][2]
		if n <= 0: return a
	return "petani"

func _daerah_acak() -> String: return Wil.W.keys()[Sekte.rng.randi_range(0, Wil.W.size() - 1)]

func _nama_baru(jk: String) -> String:
	var ada := {}
	for daftar: Array in [s.murid, s.calon, s.mati]: for m: Dictionary in daftar: ada[m.nama] = true
	var g: RandomNumberGenerator = Sekte.rng
	var depan: Array = Data.DEPAN["p" if jk == "p" else "l"]
	var n := ""
	for i in 30:
		n = "%s %s" % [Data.MARGA[g.randi_range(0, Data.MARGA.size() - 1)], depan[g.randi_range(0, depan.size() - 1)]]
		if not ada.has(n): break
	return n

func _lengkapi_watak(awal: Array) -> Array:
	var out := []
	for w in awal: if Data.WATAK.has(w) and not w in out and out.size() < 2: out.append(w)
	var semua_watak := Data.WATAK.keys()
	while out.size() < 2:
		var w: String = semua_watak[Sekte.rng.randi_range(0, semua_watak.size() - 1)]
		if not w in out and (out.is_empty() or not w in Data.WATAK[out[0]].get("lawan", []) and not out[0] in Data.WATAK[w].get("lawan", [])): out.append(w)
	return out

func _watak(m: Dictionary) -> Dictionary:
	var g: Dictionary = _wk.get(m.no, {})
	if not g.is_empty(): return g
	g = {"latih": 0.0, "tempur": 0.0, "pulih": 0.0, "makan": 0.0, "gaji": 0.0, "terobos": 0.0, "misi": 0.0, "selamat": 0.0, "setia": 0.0, "suasana": 0.0}
	for w: String in m.watak: for x: String in g: g[x] += Data.WATAK[w].get(x, 0.0)
	if m.no > 0: _wk[m.no] = g
	return g

func _tulis(m: Dictionary, t: String) -> void:
	m.riwayat.append("Hari %d: %s" % [Sekte.hari, t])
	if m.riwayat.size() > RIWAYAT_MAKS: m.riwayat.remove_at(2)      # asal-usul dan hari diterima tidak pernah hilang
func tulis(no: int, t: String) -> void: if _idx.has(no): _tulis(_idx[no], t)
func tambah_jasa(no: int, n: int) -> void: if _idx.has(no): _idx[no].jasa = maxi(0, _idx[no].jasa + n)

# ---------- Gerbang ----------
func boleh_terima() -> Dictionary:
	if tempat() == 0: return _tidak("Belum ada asrama. Bangun Disciple Dormitory dulu")
	if jumlah() >= MAKS: return _tidak("Gunungmu sudah penuh. Paling banyak %d murid" % MAKS)
	if jumlah() >= tempat(): return _tidak("Ranjang asrama penuh. Bangun atau naikkan Disciple Dormitory")
	return {"ok": true, "why": ""}

func terima(calon_no: int) -> bool:
	var c := boleh_terima()
	if not c.ok:
		Bus.toast.emit(c.why)
		return false
	for i in s.calon.size():
		if s.calon[i].no != calon_no: continue
		var m: Dictionary = s.calon[i]
		s.calon.remove_at(i)
		m.erase("sampai"); m.erase("lutut")
		_masuk(m, "Diterima jadi murid.")
		Bus.sekte_berubah.emit()
		return true
	return false

## Sesekali yang ditolak malah berlutut di gerbang dan minta dipertimbangkan sekali lagi.
func tolak(calon_no: int) -> void:
	for i in s.calon.size():
		var m: Dictionary = s.calon[i]
		if m.no != calon_no: continue
		if not m.has("lutut") and Sekte.rng.randf() < 0.15:
			m.lutut = true
			m.sampai = Sekte.hari + 3
			m.setia = minf(90.0, m.setia + 25.0)
			_tulis(m, "Ditolak, lalu berlutut di depan gerbang dan tidak mau pergi.")
			Sekte.kabar("%s tidak mau pulang. Sekarang ia berlutut di depan gerbang, padahal hujan." % m.nama, "dunia", true)
		else: s.calon.remove_at(i)
		Bus.sekte_berubah.emit()
		return

## Langsung masuk tanpa lewat gerbang (anak pemain, tokoh, hadiah cerita), juga bila ranjang penuh. Nomornya selalu baru.
func masukkan(m: Dictionary) -> int:
	var x := buat(m.merged({"no": 0}, true))
	_masuk(x, "Resmi jadi murid." if x.asal == "anak" else "Bergabung dengan sekte.")
	Bus.sekte_berubah.emit()
	return x.no

func _masuk(m: Dictionary, t: String) -> void:
	_tulis(m, t)
	s.murid.append(m)
	_idx[m.no] = m
	_lupa()
	Sekte.kabar("%s bergabung dengan %s." % [m.nama, Sekte.nama], "baik", m.tokoh != "")

func usir(no: int) -> bool:
	var m := satu(no)
	if m.is_empty(): return false
	if m.tokoh != "" or m.asal == "anak":
		Bus.toast.emit("%s cuma tertawa. Ia tidak percaya kamu serius" % m.nama)
		return false
	if jenis_tugas(m.tugas) in JAUH or _di_medan(no):
		Bus.toast.emit("%s sedang di luar. Tunggu sampai ia pulang" % m.nama)
		return false
	_keluar(m)
	for x: Dictionary in s.murid: x.setia = maxf(0.0, x.setia - 1.0)
	Sekte.kabar("%s diminta meninggalkan sekte. Ia membereskan barangnya tanpa bicara." % m.nama, "buruk")
	Bus.sekte_berubah.emit()
	return true

## Pergi atas kemauan sendiri; tidak ada yang tersinggung.
func pergi(no: int) -> bool:
	var m := satu(no)
	if m.is_empty() or m.tokoh != "" or m.asal == "anak" or jenis_tugas(m.tugas) in JAUH or _di_medan(no): return false
	_keluar(m)
	Sekte.kabar("%s pamit dan turun gunung. Di tikungan terakhir ia masih sempat melambai." % m.nama, "dunia")
	Bus.sekte_berubah.emit()
	return true

## Lepas dari semua daftar. Perlengkapan sekte ditinggal di gudang.
func _keluar(m: Dictionary) -> void:
	for i in s.murid.size(): if s.murid[i].no == m.no: s.murid.remove_at(i); break
	_idx.erase(m.no)
	_lupa()
	for j: Dictionary in s.jalan: j.anggota.erase(m.no)
	for a: String in m.alat:
		if m.alat[a] != "": Sekte.kas.terap("gudang", {m.alat[a]: 1})
		m.alat[a] = ""
	if _idx.has(m.sahabat): _idx[m.sahabat].sahabat = 0

# ---------- Tugas ----------
func boleh_tugas(no: int, tugas: String) -> Dictionary:
	var m := satu(no)
	if m.is_empty(): return _tidak("Murid itu sudah tidak ada")
	if m.tugas == tugas: return {"ok": true, "why": ""}
	var lama := jenis_tugas(m.tugas)
	if lama == "misi" or lama in JAUH and tugas != "": return _tidak("%s sedang di luar" % m.nama)
	var jenis := jenis_tugas(tugas)
	if jenis in ["ikut", "garnisun", "perang", "karavan"]:
		if umur(m) < UMUR_TEMPUR: return _tidak("%s belum %d tahun, jadi belum boleh ikut bertarung" % [m.nama, UMUR_TEMPUR])
		if m.luka > 0: return _tidak("%s masih terluka" % m.nama)
		if _di_medan(no): return _tidak("%s sedang di medan perang" % m.nama)
	match jenis:
		"", "perang", "karavan": pass
		"ikut": if teman_regu().size() >= REGU_IKUT: return _tidak("Paling banyak %d murid yang bisa ikut denganmu" % REGU_IKUT)
		"garnisun": if not Wil.ada(tugas.get_slice(":", 1)) or Sekte.wilayah.pemilik(tugas.get_slice(":", 1)) != "kita": return _tidak("Daerah itu bukan milik kita")
		"b":
			var b := int(tugas.get_slice(":", 1))
			var butuh: int = Sekte.bangunan.butuh_petugas(b)
			if butuh == 0: return _tidak("Bangunan itu tidak butuh petugas")
			if petugas(b).size() >= butuh: return _tidak("Petugas di sana sudah cukup")
		_: return _tidak("Tugas itu tidak dikenal")
	return {"ok": true, "why": ""}

## diam = pemanggil mengurus banyak murid sekaligus dan mengirim sekte_berubah sendiri sesudahnya.
func beri_tugas(no: int, tugas: String, diam := false) -> Dictionary:
	var c := boleh_tugas(no, tugas)
	if not c.ok or satu(no).tugas == tugas: return c
	satu(no).tugas = tugas
	if not diam: Bus.sekte_berubah.emit()
	return {"ok": true, "why": ""}

## Sedang tercatat di pasukan yang menyerang, atau membela daerah yang pertempurannya sudah mulai.
func _di_medan(no: int) -> bool: return Sekte.perang.jalan().any(func(p: Dictionary) -> bool: return (p.menyerang or p.get("tempur", 0) > 0) and no in p.kita.murid)

func _tidak(why: String) -> Dictionary: return {"ok": false, "why": why}

## Petugas yang dibutuhkan satu bangunan (nomor bangunan) dan yang sekarang ada di sana.
func kebutuhan(no_bangunan: int) -> int: return _slot().get(no_bangunan, 0)
func petugas(no_bangunan: int) -> Array: return s.murid.filter(func(m: Dictionary) -> bool: return m.tugas == "b:%d" % no_bangunan)
func _slot() -> Dictionary:
	var out := {}
	for b: Dictionary in Sekte.bangunan.daftar(): out[b.no] = int(Bgn.B[b.id][8]) * int(b.lv)
	return out

## Mengisi semua bangunan yang kurang petugas: satu orang untuk tiap bangunan dulu, supaya dermaga atau klinik tidak kosong karena sawah menghabiskan semuanya. Yang bakatnya paling kecil bekerja dulu, supaya yang berbakat tetap berlatih.
func isi_otomatis() -> int:
	var nganggur: Array = s.murid.filter(func(m: Dictionary) -> bool: return m.tugas == "" and m.luka <= 0)
	nganggur.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.no < b.no if a.bakat == b.bakat else a.bakat < b.bakat)
	var isi := {}
	for m: Dictionary in s.murid: isi[m.tugas] = isi.get(m.tugas, 0) + 1
	var slot := _slot()
	var n := 0
	for paling: int in [1, 999]:
		for kel: String in URUT_TUGAS:
			for b: Dictionary in Sekte.bangunan.daftar():
				if Bgn.B[b.id][1] != kel: continue
				var t := "b:%d" % b.no
				for i in mini(paling, slot[b.no]) - isi.get(t, 0):
					if n >= nganggur.size(): break
					nganggur[n].tugas = t
					isi[t] = isi.get(t, 0) + 1
					n += 1
	if n > 0: Bus.sekte_berubah.emit()
	return n

## Bangunan dibongkar, turun tingkat, atau daerah lepas: petugasnya pulang.
func _rapikan_tugas() -> void:
	var slot := _slot()
	for m: Dictionary in s.murid:
		var t: String = m.tugas
		if t.begins_with("b:"):
			var b := int(t.substr(2))
			slot[b] = slot.get(b, 0) - 1
			if slot[b] < 0: m.tugas = ""
		elif t.begins_with("garnisun:") and Sekte.wilayah.pemilik(t.substr(9)) != "kita": m.tugas = ""

# ---------- Angka ----------
## Efek bangunan dan suasana asrama. Diingat karena perang dan UI menanyakan ratusan murid sekaligus.
func _konteks() -> Dictionary:
	if not _k.is_empty(): return _k
	var e: RefCounted = Sekte.bangunan
	var guru := 0
	var suasana := 0.0
	var upah := 0.0
	var makan := 0.0
	for m: Dictionary in s.murid:
		var w: Dictionary = _wk[m.no] if _wk.has(m.no) else _watak(m)
		var tahap: int = m.tahap
		var pangkat: String = m.pangkat
		if pangkat == "tetua" or pangkat == "wakil": guru += 1
		suasana += w.suasana
		upah += GAJI[tahap] * PANGKAT_GAJI[pangkat] * (1.0 + w.gaji)
		makan += (1.0 + 0.02 * tahap) * (1.0 + w.makan)
	_k = {"latih": e.efek("latih"), "tempur": e.efek("tempur"), "sembuh": e.efek("sembuh"), "selamat": e.efek("selamat"), "petir": e.efek("tahan_petir"),
		"gaji": ceili(upah), "porsi": ceili(makan * (1.0 - clampf(e.efek("hemat_pangan"), 0.0, 0.6))), "batas": batas_tahap(),
		"guru": 1.0 + minf(0.3, 0.03 * guru), "betah": 45.0 + minf(30.0, e.efek("betah") * 0.6) + minf(20.0, e.efek("setia") * 1.5) + clampf(suasana, -6.0, 8.0)}
	return _k

static func butuh_xp(tahap: int) -> float: return BUTUH[tahap]
## Murid tidak bisa melampaui gurunya.
func batas_tahap() -> int: return clampi(GS.stage - 1, 3, Ranah.PUNCAK)
static func _bakat_laju(m: Dictionary, w: Dictionary) -> float: return (0.5 + 0.015 * m.bakat) * (1.0 + w.latih)
func _laju(m: Dictionary, w: Dictionary, k: Dictionary, t: String) -> float:
	if m.luka > 0 or m.tahap >= k.batas: return 0.0
	var tua := 0.8 if Sekte.hari - m.lahir > 0.6 * HARI_TAHUN * (UMUR[m.tahap] + m.tambah) else 1.0
	return _bakat_laju(m, w) * (1.0 + k.latih) * k.guru * LATIH_TUGAS[t] * (0.6 + 0.008 * m.setia) * m.sehat * tua
func latih_hari(no: int) -> float: return _laju(satu(no), _watak(satu(no)), _konteks(), jenis_tugas(satu(no).tugas)) if _idx.has(no) else 0.0
func _tambah_xp(m: Dictionary, n: float) -> void: if m.tahap < batas_tahap(): m.xp = minf(butuh_xp(m.tahap), m.xp + n)

static func _tk_alat(id: String) -> int: return int(id.right(1)) if id != "" else 0
func daya(no: int) -> float:
	var m := satu(no)
	return 0.0 if m.is_empty() else _daya(m, _watak(m), _konteks())
func daya_semua() -> float:
	var k := _konteks()      # ikut mengisi _wk semua murid
	var n := 0.0
	for m: Dictionary in s.murid: n += _daya(m, _wk[m.no] if _wk.has(m.no) else _watak(m), k)
	return n
func _daya(m: Dictionary, w: Dictionary, k: Dictionary) -> float:
	var alat := 1.0
	var punya: Dictionary = m.alat
	for a: String in ALAT: if punya[a] != "": alat += ALAT[a][_tk_alat(punya[a])]
	return DAYA[m.tahap] * (1.0 + w.tempur) * (0.9 + 0.002 * m.bakat) * alat * (1.0 + k.tempur) * (0.8 + 0.004 * m.setia) * maxf(0.2, m.sehat) * (0.5 if m.luka > 0 else 1.0)

func gaji(m: Dictionary) -> float: return GAJI[m.tahap] * PANGKAT_GAJI[m.pangkat] * (1.0 + _watak(m).gaji)
func porsi(m: Dictionary) -> float: return (1.0 + 0.02 * m.tahap) * (1.0 + _watak(m).makan)
## Untuk laporan UI: perkiraan pengeluaran sehari {gaji (spirit stone), porsi (beras)}.
func biaya_harian() -> Dictionary: return {"gaji": _konteks().gaji, "porsi": _konteks().porsi}

# ---------- Terobosan ----------
static func terobosan_besar(tahap: int) -> bool: return tahap >= 8 and (tahap + 1) % 3 == 0
func peluang_terobos(no: int) -> float:
	var m := satu(no)
	if m.is_empty(): return 0.0
	if not terobosan_besar(m.tahap): return 1.0
	return clampf(0.9 - 0.022 * Ranah.ranah(m.tahap + 1) + 0.002 * (m.bakat - 50) + _watak(m).terobos + 0.5 * _konteks().petir + 0.35 * m.pil + 0.02 * _tk_alat(m.alat.jimat) + 0.06 * m.gagal, 0.1, 0.97)

## -> true bila naik ranah (bukan sekadar naik tahap).
func _terobos(m: Dictionary) -> bool:
	if m.xp < butuh_xp(m.tahap) - 0.0001: return false
	var besar := terobosan_besar(m.tahap)
	var berhasil: bool = not besar or Sekte.rng.randf() < peluang_terobos(m.no)
	if besar: m.pil = 0
	if not berhasil:
		var r := Ranah.ranah(m.tahap + 1)
		m.gagal += 1
		m.xp *= 0.5
		m.luka = 2 + r / 4
		m.sehat = maxf(0.3, m.sehat - 0.5)
		if m.tugas == "ikut": m.tugas = ""
		_tulis(m, "Gagal menerobos ke %s dan terluka parah. Katanya mau coba lagi." % Ranah.R[r][0])
		_kabar_penting(m, "%s gagal menerobos ke %s dan sekarang terbaring di kamarnya." % [m.nama, Ranah.R[r][0]], "buruk")
		return false
	m.xp = 0.0
	m.tahap += 1
	if not besar: return false
	m.gagal = 0
	m.waris = 0      # umurnya bertambah panjang; peringatan tua boleh keluar lagi nanti
	_tulis(m, "Berhasil menerobos ke %s." % Ranah.R[Ranah.ranah(m.tahap)][0])
	if m.pendam > 0:
		m.bakat = mini(100, m.bakat + m.pendam)
		m.pendam = 0
		_tulis(m, "Bakat yang selama ini terpendam akhirnya terbuka. Ia sendiri yang paling kaget.")
		Sekte.kabar("Ternyata %s menyimpan bakat besar. Selama ini tidak ada yang sadar!" % m.nama, "baik", true)
	else: _kabar_penting(m, "%s menerobos ke %s!" % [m.nama, Ranah.R[Ranah.ranah(m.tahap)][0]], "baik")
	return true

## Kabar perorangan hanya untuk yang dikenal pemain; sisanya diringkas supaya 300 murid tidak membanjiri catatan.
func _kabar_penting(m: Dictionary, t: String, j: String) -> void:
	if m.tokoh != "" or m.asal == "anak" or PANGKAT.find(m.pangkat) >= 2 or jumlah() <= 20: Sekte.kabar(t, j, m.tokoh != "" or m.asal == "anak")

# ---------- Pangkat dan pemberian ----------
func boleh_promosi(no: int) -> Dictionary:
	var m := satu(no)
	if m.is_empty(): return _tidak("Murid itu sudah tidak ada")
	var i := PANGKAT.find(m.pangkat) + 1
	if i >= PANGKAT.size(): return _tidak("%s sudah di pangkat tertinggi" % m.nama)
	var p: String = PANGKAT[i]
	var butuh: Array = SYARAT_PANGKAT[p]
	var kurang := []
	if m.tahap < butuh[0]: kurang.append("capai %s" % Ranah.nama_tahap(butuh[0]))
	if m.jasa < butuh[1]: kurang.append("kumpulkan jasa %d lagi" % (butuh[1] - int(m.jasa)))
	if kurang: return _tidak("Untuk jadi %s: %s" % [PANGKAT_NAMA[p], ", ".join(kurang)])
	var ada := 0
	for x: Dictionary in s.murid: ada += int(x.pangkat == p)
	if p == "wakil" and ada >= 1: return _tidak("Wakil ketua cukup satu orang")
	if p == "tetua" and ada >= 1 + jumlah() / 10: return _tidak("Tetua sudah cukup untuk jumlah murid sekarang")
	return {"ok": true, "why": ""}

func promosikan(no: int) -> Dictionary:
	var c := boleh_promosi(no)
	if not c.ok: return c
	var m := satu(no)
	var p: String = PANGKAT[PANGKAT.find(m.pangkat) + 1]
	m.pangkat = p
	m.setia = minf(100.0, m.setia + 8.0)
	_lupa()
	_tulis(m, "Diangkat jadi %s." % PANGKAT_NAMA[p])
	Sekte.kabar("%s diangkat jadi %s." % [m.nama, PANGKAT_NAMA[p]], "baik", true)
	Bus.sekte_berubah.emit()
	return {"ok": true, "why": ""}

## Barang diambil dari gudang dulu, lalu tas pemain. Alat lama kembali ke tempat alat baru diambil.
func beri_barang(no: int, id: String) -> bool:
	var m := satu(no)
	if m.is_empty() or not GS.D.ITEMS.has(id): return false
	var jenis: String = GS.D.ITEMS[id].get("kind", "")
	var why := _tolak_barang(m, id, jenis)
	if why == "":
		var dari_gudang: bool = Sekte.kas.gudang(id) > 0
		if not (Sekte.kas.ambil_barang(id, 1) if dari_gudang else GS.take_item(id, 1)): why = "Barangnya tidak ada"
		elif ALAT.has(jenis):
			var lama: String = m.alat[jenis]
			m.alat[jenis] = id
			if lama != "":
				if dari_gudang: Sekte.kas.simpan_barang(lama, 1)
				else: GS.add_item(lama, 1)
	if why != "":
		Bus.toast.emit(why)
		return false
	match id:
		"p_latih": _tambah_xp(m, _bakat_laju(m, _watak(m)))
		"p_latih2": _tambah_xp(m, _bakat_laju(m, _watak(m)) * 4.0)
		"p_akar":
			m.cuci += 1
			m.bakat = mini(100, m.bakat + 8)
			_tulis(m, "Minum Root Washing Pill. Semalaman muntah hitam, paginya bakatnya naik.")
		"p_umur":
			m.tambah += 20
			m.waris = 0
			_tulis(m, "Diberi Longevity Peach dan bijinya ia tanam di belakang asrama.")
		"p_luka": m.luka = maxi(0, m.luka - 3)
		"p_heal": m.luka = maxi(0, m.luka - 1); m.sehat = minf(1.0, m.sehat + 0.3)
		"p_heal2": m.luka = maxi(0, m.luka - 5); m.sehat = 1.0
	if jenis == "terobosan": m.pil = 1
	elif jenis in ["pangan", "mewah"]:
		m.hadiah = Sekte.hari
		m.setia = minf(100.0, m.setia + minf(8.0, 1.0 + sqrt(Barang.harga(id)) * 0.4))
	elif jenis == "senjata": _tulis(m, "Menerima %s langsung dari tanganmu." % GS.D.ITEMS[id].name)
	Bus.sekte_berubah.emit()
	return true

func boleh_barang(no: int, id: String) -> Dictionary:
	var m := satu(no)
	if m.is_empty() or not GS.D.ITEMS.has(id): return _tidak("Barangnya tidak ada")
	var why := _tolak_barang(m, id, GS.D.ITEMS[id].get("kind", ""))
	return {"ok": why == "", "why": why}

func _tolak_barang(m: Dictionary, id: String, jenis: String) -> String:
	if ALAT.has(jenis): return "%s sudah memakainya" % m.nama if m.alat[jenis] == id else ""
	match id:
		"p_latih", "p_latih2":
			return "%s belum bisa menyerap lebih banyak Qi" % m.nama if m.tahap >= batas_tahap() or m.xp >= butuh_xp(m.tahap) else ""
		"p_akar": return "Pil itu sudah tidak mempan untuk %s" % m.nama if m.cuci >= 3 or m.bakat >= 100 else ""
		"p_umur": return ""
		"p_luka": return "%s tidak sedang terluka" % m.nama if m.luka <= 0 else ""
		"p_heal", "p_heal2": return "%s sehat-sehat saja" % m.nama if m.luka <= 0 and m.sehat >= 1.0 else ""
	if jenis == "terobosan":
		var r := Ranah.ranah(m.tahap) + 1
		if r > 26 or Ranah.R[r][3] != id: return "Pil itu bukan untuk ranah %s sekarang" % m.nama
		return "%s sudah menyimpan pil itu" % m.nama if m.pil > 0 else ""
	if jenis in ["pangan", "mewah"] and Barang.harga(id) > 0: return "%s sudah menerima hadiah hari ini" % m.nama if m.hadiah == Sekte.hari else ""
	return "%s tidak bisa memakai itu" % m.nama

# ---------- Luka, maut, dan papan leluhur ----------
func selamat(m: Dictionary) -> float:
	return clampf(_konteks().selamat + _watak(m).selamat + 0.05 * _tk_alat(m.alat.jimat) + 0.03 * _tk_alat(m.alat.jubah), 0.0, 0.85)
## Undian nasib di tempat berbahaya (bahaya 0..2): "" | "luka" | "gugur". Hanya mengundi; pemanggil yang memanggil lukai() atau gugur().
func undi_maut(no: int, bahaya: float) -> String:
	var m := satu(no)
	if m.is_empty(): return ""
	var x: float = Sekte.rng.randf()
	var sel := selamat(m)
	var mati := 0.10 * bahaya * (1.0 - sel)
	if x < mati: return "luka" if m.tokoh != "" else "gugur"
	return "luka" if x < mati + 0.35 * bahaya * (1.0 - 0.5 * sel) else ""

func lukai(no: int, hari_luka: int, sebab := "") -> void:
	var m := satu(no)
	if m.is_empty(): return
	m.luka = maxi(m.luka, hari_luka)
	m.sehat = maxf(0.2, m.sehat - 0.3)
	if m.tugas == "ikut": m.tugas = ""
	if sebab != "": _tulis(m, "Terluka: %s." % sebab)

## Tokoh cerita tidak bisa mati di sini; mereka terluka parah. Kematian mereka hanya lewat efek gugur_tokoh.
func gugur(no: int, sebab: String) -> void:
	var m := satu(no)
	if m.is_empty(): return
	if m.tokoh != "": lukai(no, 8, sebab)
	else: _wafat(m, sebab)
	Bus.sekte_berubah.emit()

func _wafat(m: Dictionary, sebab: String) -> void:
	sebab = sebab.left(1).to_lower() + sebab.substr(1)
	_tulis(m, "Meninggal, %s." % sebab)
	var teman: Dictionary = _idx.get(m.sahabat, {})
	_keluar(m)
	s.mati.append({"no": m.no, "nama": m.nama, "jk": m.jk, "umur": umur(m), "akar": m.akar, "tahap": m.tahap, "pangkat": m.pangkat, "tokoh": m.tokoh, "asal": m.asal,
		"hari": Sekte.hari, "sebab": sebab, "riwayat": m.riwayat})
	# Papan nama di Ancestral Hall membuat yang ditinggal merasa teman mereka tidak dilupakan.
	var duka := 1.0 if Sekte.bangunan.lv("leluhur") > 0 else 2.5
	for x: Dictionary in s.murid: x.setia = maxf(0.0, x.setia - duka)
	if not teman.is_empty():
		teman.setia = maxf(0.0, teman.setia - 6.0)
		_tulis(teman, "Kehilangan %s. Piring untuk %s masih ia siapkan sampai beberapa hari." % [m.nama, m.nama])
	Sekte.kabar("%s meninggal pada umur %d, %s." % [m.nama, umur(m), sebab], "buruk", true)
	Bus.murid_gugur.emit(m.no)

# ---------- Misi luar ----------
func regu() -> int: return 1 + roundi(Sekte.bangunan.efek("regu"))
func papan_misi() -> Array:
	if Sekte.berdiri and s.papan.is_empty(): _isi_papan()
	return s.papan
func misi_jalan() -> Array: return s.jalan
static func daya_misi(tingkat: int, orang: int) -> float: return Ranah.daya(TAHAP_MISI[tingkat]) * orang

func _isi_papan() -> void:
	var lv: int = Sekte.bangunan.lv("aula_misi")
	var maks := clampi(2 + lv, 1, 9)
	var pantas := 1
	var kuat: float = Ranah.daya(hitung("murid_terkuat")) * (1.0 + _konteks().tempur)
	while pantas < maks and kuat >= Ranah.daya(TAHAP_MISI[pantas + 1]) * 0.8: pantas += 1
	if maks >= 3 and s.papan.size() < 4 + lv and not s.papan.any(func(p: Dictionary) -> bool: return p.id == "raja_siluman"): s.papan.append(_misi_baru(maxi(3, pantas), false, "raja_siluman"))      # selalu ada satu bos untuk murid terkuat
	while s.papan.size() < 4 + lv:
		# Selalu ada satu yang ringan dan bisa dikerjakan sendirian, supaya papan tidak pernah buntu.
		var ringan: bool = not s.papan.any(func(p: Dictionary) -> bool: return p.tingkat <= maxi(1, pantas - 1) and p.min == 1)
		s.papan.append(_misi_baru(maxi(1, pantas - 1) if ringan else clampi(Sekte.rng.randi_range(pantas - 2, pantas + 1), 1, maks), ringan))

func _misi_baru(t: int, ringan: bool, tentu := "") -> Dictionary:
	var g: RandomNumberGenerator = Sekte.rng
	var pilih := []
	for id: String in Data.MISI if tentu == "" else [tentu]:
		if id == "raja_siluman" and tentu == "": continue
		var c: Array = Data.MISI[id]
		if t >= c[2] and t <= c[3] and (not ringan or c[6] == 1): pilih.append(id)
	if pilih.is_empty(): return _misi_baru(t - 1, true)      # tingkat 8 ke atas tidak punya misi sendirian
	var id: String = pilih[g.randi_range(0, pilih.size() - 1)]
	var c: Array = Data.MISI[id]
	if _daerah.is_empty():
		for w: String in Wil.W: if w != Wil.RUMAH: _daerah.get_or_add(Wil.tingkat(w), []).append(w)
	var tk := clampi(t + g.randi_range(-1, 1), 1, 9)
	var w: String = _daerah[tk][g.randi_range(0, _daerah[tk].size() - 1)]
	var lama := clampi(1 + Wil.jarak(Wil.RUMAH, w) / 4 + int(c[8]), 1, 6)
	# Nilai hadiah sehari naik 1,65 kali per tingkat: seluruh regu bersama-sama paling banyak kira-kira sepertiga pendapatan sekte sehat.
	var nilai: float = 35.0 * pow(1.65, t - 1) * lama * (0.8 + 0.4 * c[5]) * g.randf_range(0.9, 1.1)
	var hadiah := {}
	var barang := _barang_misi(c[4], w, t)
	var n := mini(200, int(nilai * 0.55 / Barang.harga(barang)))
	if n == 0:
		barang = _barang_misi("hasil", w, t)
		n = int(nilai * 0.4 / Barang.harga(barang))
	if n > 0: hadiah[barang] = n
	var no: int = s.urut
	s.urut += 1
	return {"no": no, "id": id, "nama": c[0], "ket": c[1].format({"w": Wil.nama(w)}), "tingkat": t, "wilayah": w, "lama": lama, "min": c[6], "maks": c[7], "bahaya": c[5],
		"daya": roundi(daya_misi(t, c[6])), "stone": maxi(5, int(nilai) - n * Barang.harga(barang)), "barang": hadiah, "jasa": t * 3 + lama, "sampai": Sekte.hari + g.randi_range(3, 6)}

func _barang_misi(jenis: String, w: String, t: int) -> String:
	var g: RandomNumberGenerator = Sekte.rng
	match jenis:
		"khas": return Wil.PROVINSI[Wil.provinsi(w)].khas
		"inti": return ["core", "core", "core", "core2", "core2", "core3", "core3", "core4", "core4", "core5"][t]
		"mewah": return ["keramik", "sutra", "mutiara", "lukisan", "arak"][g.randi_range(0, 4)]
		"obat": return ["herb", "lotus", "p_heal", "p_qi"][g.randi_range(0, 3)]
	var hasil: Array = Wil.hasil(w).keys().filter(func(b: String) -> bool: return Barang.harga(b) > 0)
	return hasil[g.randi_range(0, hasil.size() - 1)]

func _di_papan(misi_no: int) -> Dictionary:
	for p: Dictionary in s.papan: if p.no == misi_no: return p
	return {}
func peluang_misi(misi_no: int, nos: Array) -> float:
	var p := _di_papan(misi_no)
	if p.is_empty() or nos.is_empty(): return 0.0
	var total := 0.0
	var bonus := 0.0
	for no: int in nos:
		total += daya(no)
		if _idx.has(no): bonus += _watak(_idx[no]).misi / nos.size()
	var r := pow(total / daya_misi(p.tingkat, p.min), 1.5)
	return clampf(r / (r + 0.35) + bonus, 0.05, 0.97)

func boleh_kirim(misi_no: int, nos: Array) -> Dictionary:
	var p := _di_papan(misi_no)
	if p.is_empty(): return _tidak("Misi itu sudah diambil orang lain")
	if s.jalan.size() >= regu(): return _tidak("Semua regu sedang keluar. %s Mission Hall untuk menambah regu" % ("Naikkan" if Sekte.bangunan.lv("aula_misi") > 0 else "Bangun"))
	if nos.size() < p.min: return _tidak("Misi ini butuh paling sedikit %d orang" % p.min)
	if nos.size() > p.maks: return _tidak("Terlalu ramai. Paling banyak %d orang" % p.maks)
	for i in nos.size():
		var m := satu(nos[i])
		if m.is_empty() or nos.find(nos[i]) != i: return _tidak("Pilihan muridnya tidak benar")
		if umur(m) < UMUR_TEMPUR: return _tidak("%s belum %d tahun" % [m.nama, UMUR_TEMPUR])
		if m.luka > 0: return _tidak("%s masih terluka" % m.nama)
		if jenis_tugas(m.tugas) in JAUH or _di_medan(m.no): return _tidak("%s sedang di luar" % m.nama)
	return {"ok": true, "why": ""}

func kirim(misi_no: int, nos: Array) -> Dictionary:
	var c := boleh_kirim(misi_no, nos)
	if not c.ok: return c
	var p := _di_papan(misi_no)
	p.peluang = peluang_misi(misi_no, nos)
	p.anggota = nos.duplicate()
	p.pulang = Sekte.hari + p.lama
	for i in s.papan.size(): if s.papan[i].no == misi_no: s.papan.remove_at(i); break
	s.jalan.append(p)
	for no: int in nos:
		_idx[no].balik = _idx[no].tugas
		_idx[no].tugas = "misi:%d" % misi_no
	Bus.sekte_berubah.emit()
	return {"ok": true, "why": ""}

func _pulang_misi(j: Dictionary) -> void:
	var g: RandomNumberGenerator = Sekte.rng
	var isi := {"w": Wil.nama(j.wilayah), "m": j.nama}
	var menang: bool = not j.anggota.is_empty() and g.randf() < j.peluang
	var k := _konteks()
	var mati := []
	for no: int in j.anggota.duplicate():
		var m := satu(no)
		var nasib := undi_maut(no, j.bahaya * (0.2 if menang else 1.0))
		if nasib == "gugur" and j.tingkat > 1:
			mati.append(m.nama)
			_wafat(m, "dalam misi \"%s\" di %s" % [j.nama, isi.w])
			continue
		m.tugas = ""
		if nasib != "": lukai(no, 1 + j.tingkat / 2, "misi \"%s\"" % j.nama)
		_tulis(m, (Data.BERHASIL if menang else Data.GAGAL)[g.randi_range(0, (Data.BERHASIL if menang else Data.GAGAL).size() - 1)].format(isi))
		_tambah_xp(m, j.lama * _bakat_laju(m, _watak(m)) * (1.0 + 0.5 * k.latih) * (1.3 if menang else 0.7))
		if menang:
			m.jasa += j.jasa
			m.setia = minf(100.0, m.setia + 1.0)
		if m.balik != "": beri_tugas(no, m.balik)
		m.balik = ""
	if j.anggota.is_empty():
		Sekte.kabar("Tidak ada yang pulang dari misi \"%s\" di %s." % [j.nama, isi.w], "buruk", true)
	elif menang:
		s.selesai += 1
		Sekte.kas.masuk(j.stone, "misi")
		for b: String in j.barang: Sekte.kas.simpan_barang(b, j.barang[b])
		Sekte.samar.ubah_nama(1, "misi", Wil.provinsi(j.wilayah))
		if j.anggota.size() >= 2: _bersahabat(j.anggota[0], j.anggota[1])
		Sekte.kabar("Misi \"%s\" di %s berhasil. Kas bertambah %d spirit stone%s." % [j.nama, isi.w, j.stone, ", tapi %s tidak ikut pulang" % ", ".join(mati) if mati else ""], "baik", true)
	else: Sekte.kabar("Misi \"%s\" di %s gagal, dan regunya pulang dengan tangan kosong." % [j.nama, isi.w], "buruk", true)

func _bersahabat(a: int, b: int) -> void:
	if not _idx.has(a) or not _idx.has(b) or _idx[a].sahabat != 0 or _idx[b].sahabat != 0: return
	_idx[a].sahabat = b
	_idx[b].sahabat = a
	_tulis(_idx[a], "Sejak hari ini bersahabat dengan %s." % _idx[b].nama)
	_tulis(_idx[b], "Sejak hari ini bersahabat dengan %s." % _idx[a].nama)

# ---------- Satu hari ----------
func harian(hari: int) -> void:
	if not Sekte.berdiri and s.murid.is_empty(): return
	_lupa()
	_rapikan_tugas()
	var bagian := _makan_dan_gaji()
	var k := _konteks()
	var lapar := 1.0 - bagian.x
	var tunggak := 1.0 - bagian.y
	var kurang := lapar > 0.0 or tunggak > 0.0
	var betah: float = k.betah
	var batas: int = k.batas
	var kali: float = (1.0 + k.latih) * k.guru
	var pergi := []
	var tua := []
	var naik := 0
	for m: Dictionary in s.murid:
		var w: Dictionary = _wk[m.no]      # sudah diisi _konteks()
		var t: String = m.tugas
		if t != "": t = jenis_tugas(t)
		if m.luka > 0:
			var pulih: float = (1.0 + k.sembuh) * maxf(0.3, 1.0 + w.pulih)
			m.luka = maxi(0, m.luka - int(pulih) - int(Sekte.rng.randf() < fposmod(pulih, 1.0)))
		elif t != "misi":
			if m.sehat < 1.0 and lapar <= 0.0: m.sehat = minf(1.0, m.sehat + 0.12 * (1.0 + k.sembuh) * maxf(0.3, 1.0 + w.pulih))
			var tahap: int = m.tahap
			if tahap < batas:
				var butuh: float = BUTUH[tahap]
				# rumus _laju() ditulis di tempat: panggilan fungsi untuk 300 murid memakan setengah milidetik
				var xp: float = m.xp + _bakat_laju(m, w) * kali * LATIH_TUGAS[t] * (0.6 + 0.008 * m.setia) * m.sehat * (0.8 if hari - m.lahir > 0.6 * HARI_TAHUN * (UMUR[tahap] + m.tambah) else 1.0)
				m.xp = minf(butuh, xp)
				if xp >= butuh - 0.0001:
					if not terobosan_besar(tahap):      # naik tahap biasa selalu berhasil, dan terjadi puluhan kali sehari
						m.xp = 0.0
						m.tahap = tahap + 1
					elif _terobos(m): naik += 1
		if t != "" and (t == "b" and (hari + m.no) % 2 == 0 or t == "garnisun" or t == "ikut"): m.jasa += 1
		var setia: float = m.setia
		if kurang:
			if lapar > 0.0: m.sehat = maxf(0.3, m.sehat - 0.08 * lapar)
			setia = maxf(0.0, setia - 6.0 * tunggak - 6.0 * lapar)
		else: setia = clampf(setia + clampf((betah + w.setia + PANGKAT_BETAH[m.pangkat] - setia) * 0.05, -1.5, 1.5), 0.0, 100.0)
		m.setia = setia
		if m.tokoh != "": continue
		var sisa: float = (UMUR[m.tahap] + m.tambah) * HARI_TAHUN - (hari - m.lahir)
		if sisa <= 0.0: tua.append(m)
		elif sisa < 48.0 and m.waris == 0:
			m.waris = 1
			_tulis(m, "Rambutnya sudah putih semua, dan ia mulai membagikan barang-barangnya.")
			Sekte.kabar("%s sudah sangat tua. Kalau tidak menerobos atau makan Longevity Peach, waktunya tidak lama lagi." % m.nama, "buruk", true)
		elif setia < 20.0 and m.asal != "anak" and not t in JAUH and Sekte.rng.randf() < (20.0 - m.setia) / 60.0: pergi.append(m)
	if naik > 0 and jumlah() > 20: Sekte.kabar("%d murid naik ranah hari ini." % naik, "baik")
	for m: Dictionary in tua: _wafat(m, "karena usia tua, dalam tidurnya")
	for m: Dictionary in pergi:
		_keluar(m)
		Sekte.kabar("%s pergi diam-diam sebelum subuh. Seragamnya ia lipat rapi di atas kasur." % m.nama, "buruk", true)
	if kurang and jumlah() > 0:
		Sekte.kabar("Dapur kosong, sebagian murid tidur dengan perut lapar." if lapar > 0.0 else "Kas tidak cukup untuk gaji hari ini. Murid mulai berbisik-bisik.", "buruk", true)
	var pulang: Array = s.jalan.filter(func(j: Dictionary) -> bool: return j.pulang <= hari)
	for j: Dictionary in pulang: _pulang_misi(j)
	if not pulang.is_empty(): s.jalan = s.jalan.filter(func(j: Dictionary) -> bool: return j.pulang > hari)
	_kejadian_kecil()
	if Sekte.berdiri:
		_hasil_jaga()
		_gerbang(hari)
		s.papan = s.papan.filter(func(p: Dictionary) -> bool: return p.sampai > hari)
		_isi_papan()
	Bus.sekte_berubah.emit()

## Makan dari gudang dulu, sisanya dibeli dari kas. -> bagian yang terpenuhi (pangan, gaji), masing-masing 0..1.
func _makan_dan_gaji() -> Vector2:
	var perlu := biaya_harian()
	var kurang: int = perlu.porsi
	for id: String in PORSI:
		var n := mini(Sekte.kas.gudang(id), ceili(float(kurang) / PORSI[id]))
		if n > 0 and Sekte.kas.ambil_barang(id, n): kurang = maxi(0, kurang - n * PORSI[id])
	var beli := mini(kurang, Sekte.kas.isi() / HARGA_PORSI)
	if beli > 0 and Sekte.kas.bayar(beli * HARGA_PORSI, "pangan"): kurang -= beli
	var upah := mini(perlu.gaji, Sekte.kas.isi())
	if upah > 0 and not Sekte.kas.bayar(upah, "gaji"): upah = 0
	return Vector2(1.0 - float(kurang) / maxi(1, perlu.porsi), 1.0 if perlu.gaji == 0 else float(upah) / perlu.gaji)

## Satu kejadian kecil sehari untuk satu murid yang ada di rumah.
func _kejadian_kecil() -> void:
	var g: RandomNumberGenerator = Sekte.rng
	if jumlah() < 2: return
	var m: Dictionary = s.murid[g.randi_range(0, jumlah() - 1)]
	var teman: Dictionary = _idx.get(m.sahabat, {}) if g.randf() < 0.5 else {}
	while teman.is_empty() or teman.no == m.no: teman = s.murid[g.randi_range(0, jumlah() - 1)]
	for x: Dictionary in [m, teman]: if x.luka > 0 or not jenis_tugas(x.tugas) in ["", "b"]: return      # salah satunya tidak di rumah, hari ini tenang
	var c: Array = Data.KEJADIAN[g.randi_range(0, Data.KEJADIAN.size() - 1)]
	_tulis(m, c[0].format({"t": teman.nama}))
	var e: Dictionary = c[1]
	if e.has("xp"): _tambah_xp(m, e.xp)
	m.setia = clampf(m.setia + e.get("setia", 0), 0.0, 100.0)
	m.sehat = clampf(m.sehat + e.get("sehat", 0.0), 0.3, 1.0)
	m.jasa += e.get("jasa", 0)
	for b: String in e.get("barang", {}): Sekte.kas.simpan_barang(b, e.barang[b])
	if e.has("sahabat"): _bersahabat(m.no, teman.no)

func _gerbang(hari: int) -> void:
	s.calon = s.calon.filter(func(m: Dictionary) -> bool: return m.sampai > hari)
	if tempat() == 0: return
	var e: RefCounted = Sekte.bangunan
	var laju: float = 0.35 + e.efek("calon") + 0.004 * e.efek("pendatang") + clampf(Sekte.samar.nama_baik() / 200.0, 0.0, 1.5)
	if hari % 6 == 0: laju += 1.0 + 0.5 * e.lv("aula")      # hari pertama tiap musim: penerimaan murid baru
	if jumlah() >= tempat(): laju *= 0.3
	var n := int(laju) + int(Sekte.rng.randf() < fposmod(laju, 1.0))
	if jumlah() < 8 and s.calon.is_empty(): n = maxi(n, 1)
	n = mini(n, GERBANG_MAKS - s.calon.size())
	for i in n: _calon_baru({}, 3)
	if n > 0: Sekte.kabar("%s menunggu di gerbang." % (s.calon[-1].nama if n == 1 else "%d calon murid" % n), "baik", hari % 6 == 0)

func _calon_baru(opsi: Dictionary, lama: int) -> void:
	var m := buat(opsi)
	m.sampai = Sekte.hari + lama
	s.calon.append(m)

# ---------- Cerita dan hitungan ----------
func tokoh(id: String) -> Dictionary:
	for m: Dictionary in s.murid: if m.tokoh == id: return m
	return {}

func terap(kunci: String, nilai: Variant) -> bool:
	match kunci:
		"murid_tokoh":
			if Data.TOKOH.has(nilai) and tokoh(nilai).is_empty() and not s.mati.any(func(m: Dictionary) -> bool: return m.tokoh == nilai):
				var t: Dictionary = Data.TOKOH[nilai].duplicate(true)
				t.merge({"tokoh": nilai, "asal": "cerita", "lahir": Sekte.hari - int(t.umur * HARI_TAHUN), "riwayat": [t.riwayat], "pendam": 0}, true)
				masukkan(t)
		"setia": for m: Dictionary in s.murid: m.setia = clampf(m.setia + nilai, 0.0, 100.0)
		"calon": _calon_baru(nilai, 6)
		"gugur_tokoh":
			var m := tokoh(nilai)
			if not m.is_empty(): _wafat(m, "melindungi yang lain")
		_: return false
	return true

func hitung(apa: String) -> int:
	match apa:
		"murid": return s.murid.size()
		"murid_inti": return s.murid.filter(func(m: Dictionary) -> bool: return PANGKAT.find(m.pangkat) >= 2).size()
		"murid_terkuat":
			var t := 0
			for m: Dictionary in s.murid: t = maxi(t, m.tahap)
			return t
		"gugur": return s.mati.size()
		"misi_selesai": return s.selesai
		"calon": return s.calon.size()
	return -1

func periksa() -> Array[String]:
	var out: Array[String] = []
	var no := {}
	var ikut := 0
	var wakil := 0
	for m: Dictionary in s.murid + s.calon:
		if no.has(m.no) or m.no >= s.urut: out.append("nomor %d ganda atau di luar urutan" % m.no)
		no[m.no] = true
		for x: String in ["xp", "setia", "sehat", "luka", "jasa"]: if not is_finite(m[x]) or m[x] < 0: out.append("%s: %s = %s" % [m.nama, x, m[x]])
		if m.setia > 100 or m.sehat > 1 or m.bakat < 1 or m.bakat > 100 or m.tahap < 0 or m.tahap > Ranah.PUNCAK or m.watak.size() != 2: out.append("%s: angka di luar batas" % m.nama)
		if not PANGKAT.has(m.pangkat) or not LATIH_TUGAS.has(jenis_tugas(m.tugas)): out.append("%s: pangkat atau tugas aneh" % m.nama)
		ikut += int(m.tugas == "ikut")
		wakil += int(m.pangkat == "wakil")
		if m.sahabat != 0 and _idx.get(m.sahabat, {}).get("sahabat", 0) != m.no: out.append("%s: sahabat sepihak" % m.nama)
		if m.tugas.begins_with("misi:") and not s.jalan.any(func(j: Dictionary) -> bool: return m.no in j.anggota and m.tugas == "misi:%d" % j.no): out.append("%s: hilang di misi" % m.nama)
	for j: Dictionary in s.jalan: for n: int in j.anggota: if not _idx.has(n) or _idx[n].tugas != "misi:%d" % j.no: out.append("regu misi %d memuat orang yang tidak ada" % j.no)
	if _idx.size() != s.murid.size(): out.append("indeks murid tidak cocok")
	if ikut > REGU_IKUT: out.append("pengikut terlalu banyak")
	if wakil > 1: out.append("wakil ketua lebih dari satu")
	if Sekte.berdiri and Sekte.hari > 0 and papan_misi().is_empty(): out.append("papan misi kosong")
	return out
