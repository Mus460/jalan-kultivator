extends "res://logic/sekte/urus/bidang.gd"
## aksi.j: kios (menambah isi) | tarik (isi kios kembali ke gudang) | karavan | jaga | tugas | beli.
## Belanja hanya untuk bahan yang sedang ditunggu bidang lain, dengan upah angkut yang sama seperti beras Old Gu. Harga belinya selalu di atas harga jual kota mana pun, jadi tidak ada putaran beli lalu jual.
const NAMA := "Pedagang"
const IKON := "b_s_pasar"
const KET := "Menjual isi gudang yang berlebih lewat kios dan karavan, mengantar pesanan yang kamu sanggupi, dan membeli bahan yang kurang."
const KHUSUS := {"n": "Barang di gudang", "b": "otomatis", "p": [["otomatis", "Jual kelebihannya"], ["simpan", "Jangan dijual"], ["habiskan", "Jual semuanya"]]}
const SETEL := [
	{"id": "untung", "n": "Untung minimum", "t": "Karavan berangkat kalau untungnya paling sedikit sekian persen dari nilai barang di rumah, sesudah ongkos dan kemungkinan dirampok dihitung. Kalau gudang hampir penuh, barangnya dinilai setengah harga.", "j": "angka", "b": 5, "min": 0, "maks": 100, "l": 5},
	{"id": "risiko", "n": "Risiko tertinggi", "t": "Karavan tidak berangkat kalau peluang dirampoknya lebih dari sekian persen. Di atas 30 persen tetap minta izinmu, kecuali keputusan besar sudah kamu serahkan.", "j": "angka", "b": 15, "min": 5, "maks": 60, "l": 5},
	{"id": "sisa", "n": "Sisakan tiap barang", "t": "Tiap macam barang disisakan sekian di gudang. Pil dan alat mengikuti persediaan Kepala Bengkel dan Pelatih.", "j": "angka", "b": 20, "min": 0, "maks": 500, "l": 10},
	{"id": "muat", "n": "Muatan sekali jalan", "t": "Paling banyak sekian barang per karavan. Muatan kecil untungnya kecil, tapi ruginya juga kecil kalau dirampok.", "j": "angka", "b": 240, "min": 40, "maks": 240, "l": 40},
	{"id": "kawal", "n": "Murid pengawal", "t": "Murid menganggur terkuat yang ikut tiap karavan. Jumlah yang tinggal di rumah mengikuti Pengatur Misi.", "j": "angka", "b": 2, "min": 0, "maks": 10, "l": 1},
	{"id": "jual", "n": "Yang boleh dijual", "t": "Barang langka berarti inti siluman, bahan khas daerah, dan barang khusus seperti panji.", "j": "pilih", "b": 1, "p": [[0, "Buatan bengkel dan barang mewah"], [1, "Juga hasil bumi mentah"], [2, "Juga barang langka"]]},
	{"id": "gaya", "n": "Harga kios", "t": "Cepat laku paling banyak memasukkan uang sehari. Mahal lakunya pelan, tapi untung tiap barangnya paling besar.", "j": "pilih", "b": "wajar", "p": [["cepat", "Cepat laku"], ["wajar", "Harga umum"], ["mahal", "Mahal"]]},
	{"id": "jaga", "n": "Penjaga kios", "t": "Murid yang pandai berjualan ditaruh di kios yang ada isinya. Murid menganggur dipanggil hanya selama Pelatih dimatikan.", "j": "pilih", "b": 1, "p": [[0, "Biar aku yang atur"], [1, "Pilih dari petugas Market Street"], [2, "Juga murid menganggur"]]},
	{"id": "beli", "n": "Belanja yang kurang", "t": "Barang yang ditunggu bidang lain dan belum bisa dibuat atau dicari sendiri dibeli di kota terdekat, ditambah upah angkut. Yang harganya lebih dari dua kali harga umum dilewati.", "j": "pilih", "b": 1, "p": [[0, "Jangan belanja"], [1, "Bahan saja"], [2, "Juga pil dan alat"]]},
]
const Barang := preload("res://logic/sekte/data/barang.gd")
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const Bgn := preload("res://logic/sekte/data/bangunan.gd")
## Kali harga umum. Uang yang masuk paling besar di 0,75; untung per barang paling besar di 1,4 menurut taksir_kios.
const GAYA := {"cepat": 0.75, "wajar": 1.0, "mahal": 1.4}
const LANGKA := ["inti", "khas", "khusus", "terobosan"]
const HARI_ISI := 14           # kios diisi untuk sekian hari
const HARI_TIPIS := 4          # dan ditambah kalau tinggal sekian hari; harus lebih panjang dari JEDA
const JEDA := 3                # menyusun muatan dan menambah isi kios tidak perlu tiap hari
const JEDA_JAGA := 9
const CALON := 3               # kota terbaik yang dihitung sampai rinci
const KIRIM := 2               # karavan sekali menyusun
const MACAM := 20              # yang nilainya terbesar diurus dulu; sisanya menunggu giliran
const RUGI := 0.7              # bagian muatan yang rata-rata hilang kalau dirampok
const BESAR := 0.3
const BEDA_JAGA := 0.05
const MAHAL := 2.0
const JADI := ["pil", "senjata", "jubah", "jimat"]
const PENTING := ["pembangun", "wilayah"]      # bahan bangunan dibeli lebih dulu

static var _tetap := {}        # harga kios tiap gaya; harga dasar tidak pernah berubah
# catatan kerja hari ini saja
var _lebih := {}               # barang -> jumlah yang boleh dijual
var _harga_kota := {}          # barang -> [nilai di rumah, harga jual tertinggi]; dipakai lagi untuk tiap kota
var _penuh := false
var _tunda := {}               # kunci aksi yang usulannya menunggu atau baru ditolak
var _pesan := {}               # murid yang sudah masuk usulan
var _slot := 0                 # karavan yang masih bebas
var _sebab := [0, ""]          # [hari, kendala karavan]; diulang sampai muatan disusun lagi

func sasaran() -> Array:
	var ada := {}
	for b: String in Sekte.kas.isi_gudang(): if Barang.dagang(b): ada[b] = true
	for k: String in P().s.khusus: if k.begins_with(id + ":") and Barang.dagang(k.get_slice(":", 1)): ada[k.get_slice(":", 1)] = true
	return ada.keys().map(func(b: String) -> Dictionary: return {"id": b, "nama": GS.D.ITEMS[b].name, "ket": "Ada %d, harga umum %d" % [Sekte.kas.gudang(b), roundi(Sekte.pasar.wajar(b))]})

func kerja() -> void:
	_lebih = {}
	_harga_kota = {}
	_tunda = {}
	_pesan = {}
	_slot = Sekte.pasar.karavan_maks() - Sekte.pasar.s.karavan.size()
	for u: Dictionary in P().s.usul + P().s.tolak: if u.b == id: _tunda[_kunci(u.aksi)] = true
	for u: Dictionary in P().s.usul:
		if u.b != id or u.aksi.j != "karavan": continue
		_slot -= 1
		for no: int in u.aksi.murid: _pesan[no] = true
	if not Sekte.lapak.s.pesanan.is_empty(): _antar_pesanan()
	var buka: int = Sekte.pasar._kios_buka()
	if buka < 1 and Sekte.pasar.karavan_maks() < 1: P().macet(id, "Belum ada kios atau karavan yang bisa jalan. Bangun Market Street atau Cloud Dock, lalu isi petugasnya.")
	elif _slot > 0 and Sekte.hari % JEDA == 0: _karavan()
	if buka > 0: _kios()
	if atur("beli") > 0: _belanja()
	if atur("jaga") > 0 and Sekte.hari % JEDA_JAGA == 1: _jaga()
	if _sebab[1] != "" and Sekte.hari - _sebab[0] in range(JEDA) and not P().s.macet.has(id): P().macet(id, _sebab[1])

static func _kunci(aksi: Dictionary) -> String:
	if aksi.j == "beli": return "beli:%s:%s" % [aksi.kota, aksi.barang]
	return "%s:%s" % ["kios" if aksi.j == "tarik" else aksi.j, aksi.get("no", aksi.get("kota", ""))]

# ---------- kelebihan gudang ----------
func _hitung_lebih() -> void:
	if not _lebih.is_empty(): return
	var tahan := {}      # titipan semua bidang, termasuk pesanan kota
	for b: String in P().s.minta: _tambah(tahan, P().s.minta[b])
	_tambah(tahan, Sekte.kas.disisakan())
	var kejar: Dictionary = Sekte.kas.s.kejar
	if kejar: _tambah(tahan, Bgn.biaya(kejar.id, kejar.lv))
	if P().nilai("bengkel", "_tingkat") == 0:      # bahan pesanan bengkelmu sendiri; kalau bidangnya hidup, sudah dititipkan
		for p: Dictionary in Sekte.bangunan.pesanan(): _tambah(tahan, Sekte.bangunan.RESEP[p.id][1], p.n)
	for u: Dictionary in P().s.usul:
		if u.b == id and u.aksi.has("muatan"): _tambah(tahan, u.aksi.muatan)
		elif u.b == id and u.aksi.j == "kios": _tambah(tahan, {u.aksi.barang: u.aksi.n})
	var sisa: int = atur("sisa")
	var jual: int = atur("jual")
	var pil: int = maxi(P().nilai("bengkel", "stok_pil"), P().nilai("pelatih", "sisa"))
	var alat: int = P().nilai("bengkel", "stok_alat")
	_penuh = Sekte.kas.ruang() * 5 < Sekte.kas.muat_gudang()
	var bekal: int = Sekte.kas.bekal() - int(Sekte.murid.biaya_harian().porsi) * int(P().nilai("bendahara", "makan_isi"))
	var pilihan: Dictionary = P().s.khusus
	for b: String in Sekte.kas.s.gudang:
		var mau: String = pilihan.get(id + ":" + b, KHUSUS.b)
		if mau == "simpan" or GS.kunci.has(b) or not Barang.dagang(b): continue
		var n: int = Sekte.kas.s.gudang[b] - tahan.get(b, 0)
		if mau != "habiskan":
			var jenis: String = GS.D.ITEMS[b].kind
			match jenis:
				"pil": n -= pil
				"senjata", "jubah", "jimat": n -= alat
				_: n -= sisa
			if jual < 2 and jenis in LANGKA or jual < 1 and jenis in ["pangan", "bahan"]: continue
		if Sekte.murid.PORSI.has(b):      # makan murid tidak ikut terjual walau Bendahara dimatikan
			n = mini(n, bekal / int(Sekte.murid.PORSI[b]))
			bekal -= maxi(0, n) * Sekte.murid.PORSI[b]
		if n > 0: _lebih[b] = n
	if _lebih.size() <= MACAM: return
	var urut := []
	for b: String in _lebih: urut.append([pilihan.get(id + ":" + b, "") != "habiskan", -_lebih[b] * Barang.harga(b), b])
	urut.sort()
	for x: Array in urut.slice(MACAM): _lebih.erase(x[2])
static func _tambah(ke: Dictionary, isi: Dictionary, kali := 1) -> void: for k: String in isi: ke[k] = ke.get(k, 0) + isi[k] * kali
func _pakai(b: String, n: int) -> void:
	_lebih[b] = _lebih.get(b, 0) - n
	if _lebih[b] < 1: _lebih.erase(b)
## Nilai satu barang kalau tetap di rumah. Di gudang yang hampir penuh nilainya setengah, karena panen berikutnya terbuang.
func _nilai(b: String) -> float: return 0.0 if P().khusus(id, b) == "habiskan" else Sekte.pasar.wajar(b) * (0.5 if _penuh else 1.0)

# ---------- kios ----------
static func _harga(b: String, gaya: String) -> int:
	var k := gaya + b
	if not _tetap.has(k): _tetap[k] = mini(maxi(1, roundi(Sekte.pasar.wajar(b) * GAYA[gaya])), int(minf(Sekte.pasar._batas_jual(b), Sekte.kas.MAKS)))
	return _tetap[k]
func _kios() -> void:
	var gaya: String = atur("gaya")
	var ramai: int = Sekte.pasar._kios_buka()
	var dicari: Dictionary = P().dicari()
	var kosong := []
	var tipis := []
	for no: int in range(1, ramai + 1):
		if _tunda.has("kios:%d" % no): continue
		var k: Dictionary = Sekte.pasar.s.kios.get(str(no), {})
		if k.get("sisa", 0) < 1:
			kosong.append(no)
			continue
		var butuh: bool = dicari.has(k.barang) and Sekte.kas.ruang() > 0
		var tinggal: bool = Sekte.hari % JEDA == 2 and k.sisa < Sekte.pasar._laku(k.barang, k.harga, ramai) * HARI_TIPIS
		if not butuh and not tinggal: continue
		var kita: bool = GAYA.keys().any(func(g: String) -> bool: return _harga(k.barang, g) == k.harga)      # harga lain = pasangan pemain, tidak diganti
		if kita and butuh:
			var n: int = mini(mini(k.sisa, dicari[k.barang]), Sekte.kas.ruang())
			dicari.erase(k.barang)
			P().laksana(id, {"j": "tarik", "no": no, "barang": k.barang, "n": n}, "Mengambil %d %s dari kios %d karena sedang dibutuhkan sekte" % [n, _nama(k.barang), no])
		elif tinggal: tipis.append([no, k, _harga(k.barang, gaya) if kita else k.harga])
	if P().sisa(id) < 1 or kosong.is_empty() and tipis.is_empty(): return
	_hitung_lebih()
	for x: Array in tipis:
		var k: Dictionary = x[1]
		var mau := mini(Sekte.pasar.N_MAKS, ceili(Sekte.pasar._laku(k.barang, x[2], ramai) * HARI_ISI)) - int(k.sisa)
		if _lebih.has(k.barang) and mau > 0: _isi(x[0], k.barang, mini(mau, _lebih[k.barang]), x[2], "Menambah")
	if kosong.is_empty() or _lebih.is_empty() or P().sisa(id) < 1: return
	var laku := {}      # barang -> [harga, laku selama HARI_ISI]
	for b: String in _lebih:
		var h := _harga(b, gaya)
		if h > 0: laku[b] = [h, minf(Sekte.pasar.N_MAKS, Sekte.pasar._laku(b, h, ramai) * HARI_ISI)]
	for no: int in kosong:
		if P().sisa(id) < 1: return
		var pilih := ""
		var terbaik := 0
		for b: String in _lebih:      # uang terbanyak; kalau sama, yang murah dulu karena paling makan tempat di gudang dan karavan
			var uang := roundi(minf(_lebih[b], laku[b][1]) * laku[b][0]) if laku.has(b) else 0
			if uang > terbaik or uang == terbaik and uang > 0 and laku[b][0] < laku[pilih][0]:
				pilih = b
				terbaik = uang
		if pilih == "": return
		_isi(no, pilih, mini(_lebih[pilih], ceili(laku[pilih][1])), laku[pilih][0], "Mengisi")
func _isi(no: int, b: String, n: int, h: int, kata: String) -> void:
	P().laksana(id, {"j": "kios", "no": no, "barang": b, "n": n, "harga": h}, "%s kios %d dengan %d %s seharga %d" % [kata, no, n, _nama(b), h])
	_pakai(b, n)
static func _nama(b: String) -> String: return GS.D.ITEMS[b].name

# ---------- penjaga ----------
func _jaga() -> void:
	if atur("jaga") == 2 and P().nilai("pelatih", "_tingkat") == 0: _panggil()
	var isi := {}
	for k: Dictionary in Sekte.pasar.kios(): if k.buka and k.sisa > 0: isi[k.no] = true
	if isi.is_empty(): return
	var lemah := {}
	var laris := {}
	for x: Dictionary in Sekte.lapak.penjaga():
		if isi.has(x.kios):
			if lemah.is_empty() or x.laku < lemah.laku: lemah = x
		elif laris.is_empty() or x.laku > laris.laku: laris = x
	if lemah and laris and laris.laku > lemah.laku + BEDA_JAGA and not _tunda.has("jaga:%d" % lemah.kios):
		P().laksana(id, {"j": "jaga", "no": lemah.kios, "murid": laris.no}, "Menyuruh %s menjaga kios %d menggantikan %s" % [laris.nama, lemah.kios, lemah.nama])
## Tempat kosong di Market Street diisi murid menganggur yang paling pandai berjualan.
func _panggil() -> void:
	var tempat := []
	for b: Dictionary in Sekte.bangunan.daftar():
		if b.id != "pasar" or b.lv < 1 or _tunda.has("tugas:%d" % b.no): continue
		var n: int = Sekte.murid.kebutuhan(b.no) - Sekte.murid.petugas(b.no).size()
		if n > 0: tempat.append([b.no, n])
	if tempat.is_empty(): return
	var orang: Array = _menganggur().map(func(no: int) -> Array: return [-Sekte.lapak._laku_murid(Sekte.murid.satu(no)), no])
	orang.sort()
	for x: Array in tempat:
		var ikut := orang.slice(0, x[1]).map(func(y: Array) -> int: return y[1])
		if ikut.is_empty(): return
		orang = orang.slice(ikut.size())
		P().laksana(id, {"j": "tugas", "no": x[0], "murid": ikut}, "Menugaskan %d murid menjaga Market Street" % ikut.size())
## Murid menganggur yang boleh dipakai, terlemah di depan. Tokoh, anakmu, kepala bidang, dan yang kamu tandai tidak pernah ikut.
func _menganggur() -> Array:
	var kepala: Array = P().s.kepala.values()
	var pilihan: Dictionary = P().s.khusus
	var orang := []
	for m: Dictionary in Sekte.murid.semua():
		if m.tugas != "" or m.luka > 0 or m.tokoh != "" or m.asal == "anak" or pilihan.has("pelatih:%d" % m.no) or m.no in kepala or _pesan.has(m.no) or not Sekte.murid.boleh_tempur(m): continue
		orang.append([m.tahap, m.no])
	orang.sort()
	return orang.slice(P().nilai("misi", "rumah")).map(func(x: Array) -> int: return x[1])

# ---------- karavan ----------
func _terancam() -> bool: return Sekte.perang.ancaman().any(func(a: Dictionary) -> bool: return a.id == Wil.RUMAH)
func _regu() -> Array:
	var n: int = atur("kawal")
	return _menganggur().slice(-n) if n > 0 else []
func _dituju(kota: String) -> bool: return _tunda.has("karavan:" + kota) or Sekte.pasar.s.karavan.any(func(k: Dictionary) -> bool: return k.tujuan == kota and not k.sampai)

## Pesanan yang disanggupi pemain berangkat begitu barangnya ada; yang kurang dimintakan ke bidang lain.
func _antar_pesanan() -> void:
	var sudah := {}
	for p: Dictionary in Sekte.lapak.sanggupan():
		var kota: String = p.kota
		if Wil.PULAU.has(kota) or GS.kunci.has(p.barang) or P().khusus(id, p.barang) == "simpan" or GS.item_count(p.barang) >= p.n: continue      # yang barangnya ada di tas diantar pemain sendiri
		if _dituju(kota):
			if Sekte.pasar.s.karavan.any(func(k: Dictionary) -> bool: return k.tujuan == kota and k.muatan.get(p.barang, 0) >= p.n): continue
		elif _slot > 0 and P().sisa(id) > 0 and not sudah.has(kota) and P().bebas(id, p.barang) - P().s.minta.get(id, {}).get(p.barang, 0) >= p.n and not _terancam():
			sudah[kota] = true
			var regu := _regu()
			var muatan := {p.barang: p.n}
			var k: Dictionary = Sekte.pasar.perkiraan(kota, muatan, regu)
			if k.why == "" and Sekte.hari + k.hari / 2 <= p.sampai and k.hasil > k.biaya and k.risiko * 100.0 <= atur("risiko") and k.biaya <= P().dana(id):
				if _berangkat(kota, muatan, regu, k): continue
			else: P().macet(id, "Pesanan %d %s untuk %s tertahan. Jalannya berbahaya, ongkosnya di atas anggaran, atau tenggatnya tidak terkejar. Longgarkan pengaturannya atau antar sendiri." % [p.n, _nama(p.barang), Wil.nama(kota)])
		if p.sampai <= Sekte.hari: continue
		P().minta(id, p.barang, P().s.minta.get(id, {}).get(p.barang, 0) + int(p.n))

func _karavan() -> void:
	_sebab = [Sekte.hari, ""]
	if _terancam() or P().sisa(id) < 1: return
	_hitung_lebih()
	if _lebih.is_empty(): return
	var urut := []
	for kota: String in Sekte.lapak.KOTA:
		if _dituju(kota) or Sekte.pasar.tertutup_karavan(kota): continue
		var x := _muat(kota)
		if x[1] > 0.0: urut.append([-x[1] / Wil.jarak(kota, Wil.RUMAH), kota, x[0]])
	urut.sort()
	var regu := _regu()
	var kirim := 0
	var sebab := ""
	for x: Array in urut.slice(0, CALON):
		if P().sisa(id) < 1: return
		var muatan: Dictionary = x[2] if kirim == 0 else _muat(x[1])[0]      # karavan sebelumnya sudah mengambil sebagian
		if muatan.is_empty(): continue
		var k: Dictionary = Sekte.pasar.perkiraan(x[1], muatan, regu)
		if not _untung(k, muatan): continue
		if k.risiko * 100.0 > atur("risiko"): sebab = "Jalan ke %s menguntungkan, tapi peluang dirampoknya %d persen. Tambah Murid pengawal atau naikkan Risiko tertinggi." % [Wil.nama(x[1]), ceili(k.risiko * 100.0)]
		elif k.biaya > P().dana(id):
			P().tabung(id, k.biaya)
			sebab = "Ongkos karavan ke %s %d, lebih besar dari anggaran Pedagang. Setor uang atau besarkan bagian anggarannya." % [Wil.nama(x[1]), k.biaya]
		else:
			_berangkat(x[1], muatan, regu, k)
			for b: String in muatan: _pakai(b, muatan[b])
			kirim += 1
			if _slot < 1 or kirim >= KIRIM: return
			for no: int in regu: _pesan[no] = true
			regu = _regu()
	if kirim == 0: _sebab[1] = sebab

func _berangkat(kota: String, muatan: Dictionary, regu: Array, k: Dictionary) -> bool:
	_slot -= 1
	var isi := 0
	for b: String in muatan: isi += muatan[b]
	return P().laksana(id, {"j": "karavan", "kota": kota, "muatan": muatan, "murid": regu}, "Mengirim karavan ke %s membawa %d barang, kira-kira laku %d" % [Wil.nama(kota), isi, k.hasil], k.biaya, k.risiko > BESAR)

## Untung di atas nilai barang di rumah, dikurangi rata-rata rugi dirampok.
func _untung(k: Dictionary, muatan: Dictionary) -> bool:
	if k.why != "": return false
	var nilai := 0.0
	var bersih: float = k.untung - RUGI * k.risiko * k.hasil
	for b: String in muatan:
		nilai += _nilai(b) * muatan[b]
		bersih += (Sekte.pasar.wajar(b) - _nilai(b)) * muatan[b]
	return bersih > 0.0 and bersih * 100.0 >= nilai * atur("untung")

## [muatan, laba kasar]: yang paling untung per uang pedagang dulu, sampai harganya turun ke batas untung.
func _muat(kota: String) -> Array:
	var J: RefCounted = Sekte.pasar
	var bagian: float = J._bagian_jual(kota)
	var untung: float = 1.0 + atur("untung") / 100.0
	var calon := []
	for b: String in _lebih:
		var tg: int = J.target(kota, b)
		if tg < 1: continue
		var dasar: float = bagian * J._dasar(kota, b)
		if not _harga_kota.has(b): _harga_kota[b] = [_nilai(b), J._batas_jual(b)]
		var nilai: float = _harga_kota[b][0]
		var h: float = minf(dasar * J._kurva(J.stok(kota, b) + 0.5, tg), _harga_kota[b][1])
		if h > nilai * untung: calon.append([nilai / h, b, nilai, dasar, tg])
	calon.sort()
	var dana: int = J.kas_kota(kota)
	var ruang: int = atur("muat")
	var laba := 0.0
	var muatan := {}
	for x: Array in calon:
		var n: int = mini(_lebih[x[1]], ruang)
		var batas: float = x[2] * untung
		if batas > x[3] * 0.4: n = mini(n, int(x[4] * pow(x[3] / batas, 1.0 / 0.6)) - J.stok(kota, x[1]))      # kebalikan pasar._kurva
		var laku: Vector2i = J.serap(kota, x[1], n, dana)
		if laku.y < 1: continue
		muatan[x[1]] = laku.x
		laba += laku.y - x[2] * laku.x
		dana -= laku.y
		ruang -= laku.x
		if ruang < 1: break
	return [muatan, laba]

# ---------- belanja ----------
static var _penjual := {}      # barang -> kota dekat yang menjualnya; petanya tidak pernah berubah
static func _toko(b: String) -> Array:
	if not _penjual.has(b): _penjual[b] = Sekte.lapak.KOTA.filter(func(k: String) -> bool: return Wil.jarak(k, Wil.RUMAH) <= Sekte.kas.BERAS_JAUH and Sekte.pasar._dijual(k, b))
	return _penjual[b]
func _belanja() -> void:
	var cari: Dictionary = P().dicari()
	cari.erase("beras")      # urusan Bendahara
	for j: Dictionary in Sekte.murid.misi_jalan(): for b: String in j.barang: if cari.has(b): cari[b] -= j.barang[b]
	var dana: int = P().dana(id)
	var ruang: int = Sekte.kas.ruang()
	if cari.is_empty() or dana < 1 or ruang < 1: return
	var B: RefCounted = Sekte.bangunan
	var bengkel: bool = P().nilai("bengkel", "_tingkat") > 0
	var pesan: Dictionary = P().s.minta
	var urut := []
	for b: String in cari:
		if cari[b] < 1 or _toko(b).is_empty() or atur("beli") < 2 and GS.D.ITEMS[b].kind in JADI: continue
		if not pesan.keys().any(func(x: String) -> bool: return x != id and pesan[x].has(b)): continue      # pesanan kota tidak dipenuhi dengan memborong
		if bengkel and B.RESEP.has(b) and B.efek(B.RESEP[b][0]) > 0.0 and B.lv(B.JALUR[B.RESEP[b][0]]) >= B.butuh_lv(b): continue
		urut.append([not PENTING.any(func(x: String) -> bool: return pesan.get(x, {}).has(b)), Barang.harga(b), b])
	urut.sort()
	for x: Array in urut:
		if P().sisa(id) < 1 or ruang < 1: return
		var b: String = x[2]
		var kota := ""
		var murah := 0
		for k: String in _toko(b):
			if Sekte.pasar.stok(k, b) < 1 or _tunda.has("beli:%s:%s" % [k, b]) or Sekte.pasar.tertutup_karavan(k): continue
			var satu: int = Sekte.pasar.harga_beli(k, b)
			if kota == "" or satu < murah:
				kota = k
				murah = satu
		var batas: float = mini(dana, P().pemasukan()) if GS.D.ITEMS[b].kind in JADI else dana      # alat tidak dibeli dari tabungan
		if kota == "" or murah > batas: continue
		var satuan: float = Sekte.pasar.wajar(b) * MAHAL
		var n: int = mini(mini(mini(cari[b], ruang), Sekte.pasar.stok(kota, b)), int(batas / maxi(1, murah)) + 1)      # makin banyak makin mahal, jadi lebih dari ini pasti tidak terbayar
		while n > 0 and _ongkos(kota, b, n) > minf(batas, n * satuan): n = n * 3 / 4
		if n < 1: continue
		var h := _ongkos(kota, b, n)
		if P().laksana(id, {"j": "beli", "kota": kota, "barang": b, "n": n, "maks": h}, "Membeli %d %s di %s untuk yang membutuhkan" % [n, _nama(b), Wil.nama(kota)], h): ruang -= n
		dana = P().dana(id)
static func _ongkos(kota: String, b: String, n: int) -> int: return ceili(Sekte.pasar.harga_beli(kota, b, n) * Sekte.kas.ONGKOS)

# ---------- tindakan ----------
func boleh(aksi: Dictionary) -> Dictionary:
	var why := ""
	match aksi.j:
		"kios":
			var k: Dictionary = Sekte.pasar.s.kios.get(str(aksi.no), {})
			if aksi.no > Sekte.pasar._kios_buka(): why = "Kios itu sedang tutup"
			elif k.get("sisa", 0) > 0 and k.barang != aksi.barang: why = "Kios itu sudah berisi barang lain"
			elif aksi.harga > Sekte.pasar._batas_jual(aksi.barang): why = "Harganya terlalu mahal"
			else: why = _tolak_ambil(aksi.barang, aksi.n)
		"tarik":
			var k: Dictionary = Sekte.pasar.s.kios.get(str(aksi.no), {})
			if k.get("barang", "") != aksi.barang or k.sisa < aksi.n: why = "Barangnya sudah tidak ada di kios"
			elif not P().dicari().has(aksi.barang): why = "%s sudah tidak dicari" % _nama(aksi.barang)
			elif Sekte.kas.ruang() < aksi.n: why = "Gudang sekte penuh"
		"karavan":
			var k: Dictionary = Sekte.pasar.perkiraan(aksi.kota, aksi.muatan, aksi.murid)
			why = k.why
			for b: String in aksi.muatan: if why == "": why = _tolak_ambil(b, aksi.muatan[b])
			if why == "" and Sekte.pasar.s.karavan.size() >= Sekte.pasar.karavan_maks(): why = "Semua karavan sedang di jalan"
			if why == "" and Sekte.kas.isi() < k.biaya: why = "Ongkos jalannya %d, kas sekte tidak cukup" % k.biaya
			if why == "" and k.hasil <= k.biaya: why = "Harga di sana sudah jatuh, jadi tidak untung lagi"
			for no: int in aksi.murid: if why == "": why = _tolak_murid(no, "karavan:0")
		"beli":
			if P().dicari().get(aksi.barang, 0) < aksi.n: why = "%s sudah tidak dicari sebanyak itu" % _nama(aksi.barang)
			elif Sekte.pasar.tertutup_karavan(aksi.kota): why = "%s menutup gerbang untuk sektemu" % Wil.nama(aksi.kota)
			elif Sekte.pasar.stok(aksi.kota, aksi.barang) < aksi.n: why = "Barangnya di sana tinggal sedikit"
			elif Sekte.kas.ruang() < aksi.n: why = "Gudang sekte penuh"
			elif _ongkos(aksi.kota, aksi.barang, aksi.n) > aksi.maks: why = "Harganya sudah naik"
			elif Sekte.kas.isi() < aksi.maks: why = "Kas sekte tidak cukup"
		"jaga":
			if not Sekte.lapak.penjaga().any(func(x: Dictionary) -> bool: return x.no == aksi.murid): why = "Murid itu sudah tidak bertugas di Market Street"
			elif aksi.no > Sekte.pasar._kios_buka(): why = "Kios itu sedang tutup"
		"tugas":
			if Sekte.murid.kebutuhan(aksi.no) - Sekte.murid.petugas(aksi.no).size() < aksi.murid.size(): why = "Petugas di sana sudah cukup"
			for no: int in aksi.murid: if why == "": why = _tolak_murid(no, "b:%d" % aksi.no)
		_: return super(aksi)
	return {"ok": why == "", "why": why}
func _tolak_ambil(b: String, n: int) -> String:
	if GS.kunci.has(b): return GS.tolak_jual(b)
	if P().khusus(id, b) == "simpan": return "%s kamu minta disimpan" % _nama(b)
	return "" if P().bebas(id, b) >= n else "%s di gudang tidak cukup atau sudah dititipkan bidang lain" % _nama(b)
func _tolak_murid(no: int, tugas: String) -> String:
	var m: Dictionary = Sekte.murid.satu(no)
	if m.is_empty() or m.tugas != "" or m.luka > 0: return "Ada murid yang sudah tidak menganggur"
	if P().khusus("pelatih", str(no)) in ["tetap", "latih", "kerja"]: return "%s sudah kamu minta tetap di tugasnya" % m.nama
	return Sekte.murid.boleh_tugas(no, tugas).why

func lakukan(aksi: Dictionary) -> Dictionary:
	var J: RefCounted = Sekte.pasar
	match aksi.j:
		"kios", "tarik":
			var k: Dictionary = J.s.kios.get(str(aksi.no), {"sisa": 0, "harga": 0})
			var n: int = k.sisa + (aksi.n if aksi.j == "kios" else -aksi.n)
			var c: bool = J.atur_kios(aksi.no, aksi.barang, n, aksi.get("harga", k.harga)) if n > 0 else J.atur_kios(aksi.no, "", 0, 0)
			return {"ok": c, "why": "" if c else "Kiosnya tidak jadi diatur"}
		"karavan": return J.kirim_karavan(aksi.kota, aksi.muatan, aksi.murid)
		"beli":
			var angkut: int = _ongkos(aksi.kota, aksi.barang, aksi.n) - J.harga_beli(aksi.kota, aksi.barang, aksi.n)
			if not J.beli(aksi.kota, aksi.barang, aksi.n, true): return {"ok": false, "why": "Barangnya tidak jadi dibeli"}
			Sekte.kas.bayar(angkut, "karavan")
			J.tambah_modal(aksi.barang, 0, angkut)
			return {"ok": true, "why": ""}
		"jaga": return Sekte.lapak.atur_jaga(aksi.no, aksi.murid)
	for no: int in aksi.murid:
		var c: Dictionary = Sekte.murid.beri_tugas(no, "b:%d" % aksi.no, true)
		if not c.ok: return c
	Bus.sekte_berubah.emit()
	return {"ok": true, "why": ""}
