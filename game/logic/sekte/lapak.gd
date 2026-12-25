extends "res://logic/sekte/modul.gd"
## Berjualan sendiri: sesi lapak dan tawar-menawar, langganan, nama dagang, buku dagang, pesanan kota, saingan, lelang, penjaga kios. API: RANCANGAN.md bagian 10.
## Semua rahasia pembeli diundi saat lapak dibuka dan disimpan di s.sesi; sesudah itu tawar-menawar tidak memakai undian lagi, jadi simpan-muat tidak mengubah apa pun.
## Harga eceran dibatasi pasar.eceran(), yang selalu di bawah harga beli di kota yang sama.
const D := preload("res://logic/data.gd")
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const Barang := preload("res://logic/sekte/data/barang.gd")
const Data := preload("res://logic/sekte/data/pembeli.gd")
const Nama := preload("res://logic/sekte/data/nama_murid.gd")
const DURASI := 150_000             # milidetik lapak menerima pembeli baru
const AKSI := 5_000                 # waktu yang habis tiap kali kamu bicara; yang antre ikut menunggu
const SESI_HARI := 2
const BAGIAN_SESI := 0.6            # bagian terbesar jatah belanja sehari yang datang dalam satu sesi
const JATAH: Array[float] = [1.6, 1.8, 2.0, 2.2, 2.4, 2.6]      # uang eceran sehari dibanding uang pedagang kota, menurut nama dagang di kota itu
const NABUNG := 3                    # kali uang belanjanya, untuk satu barang yang lebih mahal dari itu
const PAS := 0.88                   # di lapak harga pas orang tidak bisa menawar, jadi harganya harus terasa murah
const MEJA: Array[int] = [3, 4, 5, 6, 6, 6]
const TINGKAT := ["Penjaja", "Pedagang Kecil", "Juragan", "Saudagar", "Tuan Dagang", "Raja Pasar"]
const NAMA_TOTAL: Array[int] = [0, 60, 200, 500, 1100, 2200]
const NAMA_KOTA: Array[int] = [0, 25, 70, 160, 320, 600]
const MATA_DAGANG := 3              # sejak tingkat ini watak orang asing langsung terbaca
const PAPAN := 3                    # pesanan per kota
const LELANG := {"w33": 0, "w43": 3}      # kota: sisa bagi hari dengan 7
const POTONGAN := 0.9               # yang diterima penitip di balai lelang
const HARI_GRAFIK := 24
const SKOR_SAING := 3
const NAMA_PULAU := 60               # nama dagang pulau yang terbawa ke benua: cukup untuk satu tingkat
static var KOTA: Array = Wil.W.keys().filter(func(w: String) -> bool: return Wil.kota(w))

func baru() -> void:
	s = {"sesi": {}, "terakhir": {}, "buka": 0, "belanja": {}, "nama": {}, "kenal": {}, "suasana": {}, "gosip": [], "buku": {}, "catat": [], "laris": {}, "rugi": {},
		"pesanan": {}, "no": 0, "saing": {}, "lelang": {}, "titip": [], "jaga": {}, "jaga_kabar": {}, "jumlah": {"lapak": 0, "laku": 0, "pesanan": 0, "lelang": 0, "saingan": 0}}

static func _tidak(why: String) -> Dictionary: return {"ok": false, "why": why}
static func _ya() -> Dictionary: return {"ok": true, "why": ""}
static func _pilih(a: Array, i: int) -> Variant: return a[posmod(i, a.size())]
static func _nama_barang(id: String) -> String: return D.ITEMS[id].name
func _acak(a: int, b: int) -> int: return Sekte.rng.randi_range(a, b)

## Uang hasil jualan masuk ke pemilik barangnya: kas sekte untuk barang gudang, dompet pemain untuk barang tas.
func _terima_uang(n: int, kas: bool) -> void:
	if n < 1: return
	if kas: Sekte.kas.masuk(n, "dagang")
	else: GS.add_item("stone", n)
## Barang yang kembali tidak boleh hilang karena gudang penuh.
func _kembalikan(id: String, n: int, gudang: bool) -> void:
	var muat_n: int = mini(n, Sekte.kas.ruang()) if gudang else 0
	if muat_n > 0: Sekte.kas.simpan_barang(id, muat_n)
	GS.add_item(id, n - muat_n)
func _ambil(id: String, n: int, gudang: bool) -> bool: return Sekte.kas.ambil_barang(id, n) if gudang else GS.take_item(id, n)
func _punya(id: String, gudang: bool) -> int: return Sekte.kas.gudang(id) if gudang else GS.item_count(id)

# ---------- Nama dagang ----------
static func _undak(n: int, batas: Array[int]) -> int:
	var t := 0
	for i in batas.size(): if n >= batas[i]: t = i
	return t
func nama_dagang(kota := "") -> int:
	if kota != "": return s.nama.get(kota, 0)
	var n := 0
	var pulau := 0
	for k: String in s.nama:
		if Wil.PULAU.has(k): pulau += s.nama[k]
		else: n += s.nama[k]
	return n + (mini(pulau, NAMA_PULAU) if Sekte.aktif() else pulau)
## 0..5; kota kosong = seluruh benua.
func tingkat(kota := "") -> int: return _undak(nama_dagang(kota), NAMA_TOTAL if kota == "" else NAMA_KOTA)
func gelar(kota := "") -> String: return TINGKAT[tingkat(kota)]
## Nilai yang dibutuhkan untuk tingkat berikutnya; 0 bila sudah puncak.
func menuju(kota := "") -> int:
	var t := tingkat(kota) + 1
	return 0 if t >= TINGKAT.size() else NAMA_TOTAL[t] if kota == "" else NAMA_KOTA[t]

func _ubah_nama(kota: String, n: int) -> int:
	var lama := tingkat()
	n = maxi(n, -nama_dagang(kota))
	if n == 0: return 0
	s.nama[kota] = nama_dagang(kota) + n
	if tingkat() > lama: Sekte.kabar("Orang mulai menyebutmu %s." % gelar(), "dagang", true)
	return n

func suasana(kota: String) -> String: return s.suasana[kota][0] if s.suasana.has(kota) else ""

# ---------- Uang belanja eceran ----------
static func _tempat_ada(kota: String) -> bool: return kota == Wil.RUMAH or Wil.kota(kota)
func _jatah_dasar(kota: String) -> float:
	return Sekte.bangunan.efek("pendatang") * Sekte.pasar.BELANJA * Sekte.pasar._skala() if kota == Wil.RUMAH else float(Sekte.pasar.kas_penuh(kota))
func jatah(kota: String) -> int:
	if not _tempat_ada(kota): return 0
	var f := JATAH[tingkat(kota)] * (1.0 + 0.05 * mini(4, _akrab_di(kota).size()))
	match suasana(kota):
		"ramai": f *= 1.1
		"curiga": f *= 0.7
	return int(_jatah_dasar(kota) * f)
func sisa_jatah(kota: String) -> int: return maxi(0, jatah(kota) - s.belanja.get(kota, 0))
## Bagian uang pendatang yang belum kamu ambil sendiri di kios rumah hari ini; sisanya untuk kios otomatis.
func sisa_rumah() -> float:
	var j := jatah(Wil.RUMAH)
	return clampf(1.0 - float(s.belanja.get(Wil.RUMAH, 0)) / j, 0.0, 1.0) if j > 0 else 1.0

# ---------- Buka lapak ----------
func meja() -> int: return MEJA[tingkat()]
func boleh_buka(kota: String) -> Dictionary:
	if not Sekte.dagang() or not _tempat_ada(kota): return _tidak("Di sini bukan tempat berjualan")
	if not s.sesi.is_empty(): return _tidak("Lapakmu masih buka di %s" % Wil.nama(s.sesi.kota))
	if GS.peta != kota: return _tidak("Kamu harus datang sendiri ke %s" % Wil.nama(kota))
	if GS.tribulation or Sekte.sedang_semedi(): return _tidak("Sekarang bukan waktunya berjualan")
	if kota == Wil.RUMAH and Sekte.pasar._kios_buka() < 1: return _tidak("Kios rumah belum ada. Bangun Market Street dulu")
	if Sekte.pasar.tertutup(kota): return _tidak("Kota ini menolak pedagang dari sektemu. Coba datang menyamar")
	if s.buka >= SESI_HARI: return _tidak("Suaramu sudah serak. Buka lagi besok")
	if sisa_jatah(kota) < 1: return _tidak("Orang di sini sudah kehabisan uang belanja hari ini")
	return _ya()

func boleh_barang(kota: String, id: String, n: int, harga: int, gudang := false) -> Dictionary:
	if not D.ITEMS.has(id) or not Barang.dagang(id) or not _tempat_ada(kota): return _tidak("Tidak ada yang mencari barang ini")
	if gudang and not Sekte.berdiri: return _tidak("Kamu belum punya gudang sekte")
	if GS.kunci.has(id): return _tidak(GS.tolak_jual(id))
	if n < 1 or n > _punya(id, gudang): return _tidak("Barangnya tidak cukup")
	if harga < 1: return _tidak("Pasang harganya dulu")
	if harga > harga_atas(kota, id): return _tidak("Harga segitu cuma bikin orang kabur. Paling tinggi %d" % harga_atas(kota, id))
	return _ya()
func harga_atas(kota: String, id: String) -> int: return maxi(2, ceili(2.0 * Sekte.pasar.eceran(kota, id)))
## Harga umum eceran satu buah: titik awal yang masuk akal untuk papan harga.
func pantas(kota: String, id: String) -> int: return maxi(1, roundi(Sekte.pasar.eceran(kota, id)))
## Kira-kira reaksi orang pada harga papan: 0 cepat laku, 1 pas untuk ditawar, 2 banyak yang mengeluh, 3 banyak yang lewat saja.
func minat(kota: String, id: String, harga: int) -> int:
	var r: float = harga / Sekte.pasar.eceran(kota, id)
	return 0 if r <= 0.8 else 1 if r <= 1.15 else 2 if r <= 1.45 else 3

## barang = [{id, n, harga (satuan), gudang}]. pas = harga pas: pembeli langsung ambil atau pergi, tanpa tawar-menawar.
func buka(kota: String, barang: Array, pas := false) -> Dictionary:
	var c := boleh_buka(kota)
	if not c.ok: return c
	if barang.is_empty(): return _tidak("Taruh dulu barang di lapakmu")
	if barang.size() > meja(): return _tidak("Lapakmu cuma muat %d macam barang" % meja())
	var ada := {}
	for b: Variant in barang:
		if not b is Dictionary or not b.get("id") is String or not b.get("n") is int or not b.get("harga") is int or not b.get("gudang", false) is bool: return _tidak("Barangnya tidak jelas")
		if ada.has(b.id): return _tidak("%s sudah ada di lapak" % _nama_barang(b.id))
		c = boleh_barang(kota, b.id, b.n, b.harga, b.get("gudang", false))
		if not c.ok: return c
		ada[b.id] = true
	var isi := []
	for b: Dictionary in barang:
		_ambil(b.id, b.n, b.get("gudang", false))
		isi.append({"id": b.id, "harga": b.harga, "gudang": b.get("gudang", false), "awal": b.n, "sisa": b.n, "laku": 0, "bonus": 0})
	var dana := mini(sisa_jatah(kota), int(jatah(kota) * BAGIAN_SESI))
	var saing: Dictionary = s.saing.get(kota, {})
	s.buka += 1
	Sekte.kocok("lapak:%s:%d" % [kota, s.buka])
	s.sesi = {"kota": kota, "hari": Sekte.hari, "ms": 0, "pas": pas, "barang": isi, "dana": dana, "orang": _undi_orang(kota, dana), "aktif": -1, "target": int(dana * 0.4) if saing else 0,
		"uang": 0, "laba": 0, "nama": 0, "laku": 0, "puas": 0, "lewat": 0}
	catat(kota)
	Sekte.kas.berubah()
	return _ya()

func _undi_orang(kota: String, dana: int) -> Array:
	var out := []
	var n: int = 7 + tingkat() + mini(2, _akrab_di(kota).size()) + (2 if suasana(kota) == "ramai" else 0)
	if s.saing.has(kota): n -= 1
	var dekat: Array = Data.LANGGANAN.keys().filter(func(id: String) -> bool: return _mau_datang(id, kota))
	while out.size() < 3 and not dekat.is_empty():
		var id: String = dekat.pop_at(_acak(0, dekat.size() - 1))
		if Sekte.rng.randf() < 0.65: out.append({"langganan": id, "kerja": Data.LANGGANAN[id].kerja, "watak": Data.LANGGANAN[id].watak, "nama": Data.LANGGANAN[id].nama, "rupa": Data.LANGGANAN[id].rupa})
	var kerja: Array = Data.KERJA.keys().filter(func(k: String) -> bool: return Data.KERJA[k].min <= tingkat(kota))
	while out.size() < n:
		var k: String = kerja[_acak(0, kerja.size() - 1)]
		var w: Array = Data.KERJA[k].watak if Sekte.rng.randf() < 0.75 else Data.WATAK.keys()
		out.append({"langganan": "", "kerja": k, "watak": w[_acak(0, w.size() - 1)], "nama": "%s %s" % [Data.KERJA[k].nama, Nama.MARGA[_acak(0, Nama.MARGA.size() - 1)]],
			"rupa": Data.KERJA[k].rupa[_acak(0, Data.KERJA[k].rupa.size() - 1)]})
	var bobot := []
	var total := 0.0
	for o: Dictionary in out:
		bobot.append(Data.KERJA[o.kerja].kaya * Sekte.rng.randf_range(0.7, 1.3) * (1.3 if o.langganan != "" else 1.0))
		total += bobot[-1]
	var urut := range(n)
	for i in range(n - 1, 0, -1):
		var j := _acak(0, i)
		var t: int = urut[i]; urut[i] = urut[j]; urut[j] = t
	for i in n:
		var o: Dictionary = out[i]
		var w: Dictionary = Data.WATAK[o.watak]
		var akrab: int = kenal(o.langganan).akrab
		o.merge({"no": i, "st": "nanti", "tiba": 1000 + urut[i] * (DURASI - 25_000) / n + _acak(0, 6000), "tunggu": _acak(45_000, 80_000), "dana": int(dana * bobot[i] / total),
			"v": mini(1000, _acak(820, 1000) + akrab / 2), "pilih": _acak(0, 9999), "buka": _acak(w.buka[0], w.buka[1]), "sabar": _acak(w.sabar[0], w.sabar[1]) + int(akrab >= 40),
			"hidung": _acak(0, 99), "barang": -1, "n": 0, "maks": 0, "tawar": 0, "minta": 0, "ronde": 0, "salah": 0, "mood": 0, "puji": false, "bonus": false, "bual": false, "butuh": false, "sapa": false, "teks": ""})
		if suasana(kota) == "curiga": o.sabar = maxi(1, o.sabar - 1)
	return out

# ---------- Jalannya sesi ----------
## Waktu berjalan selama kamu tidak sedang bicara. -> [{jenis: datang | beli | lihat | pergi | habis, no, teks, uang}]
func maju(dt: float) -> Array:
	return _maju(roundi(dt * 1000.0)) if dt > 0.0 and dt <= 60.0 else []
func _maju(ms: int) -> Array:
	var out := []
	var x: Dictionary = s.sesi
	if x.is_empty(): return out
	x.ms += ms
	for o: Dictionary in x.orang:
		if o.st == "nanti" and x.ms >= o.tiba: out.append(_datang(o))
		elif o.st == "antre":
			o.tunggu -= ms
			if o.tunggu <= 0:
				_pulang(o, _ucap(o, "pergi"))
				out.append({"jenis": "pergi", "no": o.no, "teks": o.teks, "uang": 0})
	if habis(): out.append({"jenis": "habis", "no": -1, "teks": "", "uang": 0})
	return out
## Tidak ada lagi yang akan datang atau menunggu: saatnya tutup().
func habis() -> bool: return not s.sesi.is_empty() and s.sesi.orang.all(func(o: Dictionary) -> bool: return o.st == "selesai")

func _suka(o: Dictionary, id: String) -> float:
	var out := 1.0
	var k: Dictionary = Data.KERJA[o.kerja].suka
	out = maxf(k.get(id, 1.0), k.get(D.ITEMS[id].kind, 1.0))
	if o.langganan != "":
		var l: Array = Data.LANGGANAN[o.langganan].suka
		if id in l or D.ITEMS[id].kind in l: out = 10.0
	return out
static func _paling_banyak(id: String) -> int: return 60 if Barang.harga(id) < 30 else 24 if Barang.harga(id) < 300 else 6

func _datang(o: Dictionary) -> Dictionary:
	var x: Dictionary = s.sesi
	o.butuh = o.langganan != "" and _babak(o.langganan).get("butuh", false)
	var calon := []
	var total := 0.0
	var sebab := "lihat"
	for i in x.barang.size():
		var b: Dictionary = x.barang[i]
		if b.sisa < 1: continue
		var atas: float = Sekte.pasar.eceran(x.kota, b.id)
		var unit: float = atas * o.v / 1000.0 * (0.6 if o.butuh else 1.0)
		var saing: Dictionary = s.saing.get(x.kota, {})
		if saing and saing.barang == b.id: unit = minf(unit, saing.harga)
		var n := mini(mini(b.sisa, _paling_banyak(b.id)), int(mini(o.dana, x.dana) / unit))
		if n < 1 and unit <= mini(o.dana * NABUNG, x.dana): n = 1      # demi satu barang bagus orang mau membongkar tabungan
		if n < 1 or int(unit * n) < 1:
			if sebab == "lihat": sebab = "miskin"
			continue
		if b.harga > 2.0 * atas:
			sebab = "mahal"
			continue
		total += _suka(o, b.id) * clampf(1.7 - b.harga / atas, 0.05, 1.0)
		calon.append([total, i, n, int(unit * n)])
	if calon.is_empty():
		o.st = "selesai"
		x.lewat += 1
		if sebab == "lihat": o.cari = _dicari(o)
		o.teks = _ucap(o, sebab, {"b": _nama_barang(_dicari(o)), "h": o.dana})
		return {"jenis": "lihat", "no": o.no, "teks": o.teks, "uang": 0}
	for c: Array in calon:
		if o.pilih / 10000.0 * total > c[0]: continue
		o.barang = c[1]; o.n = c[2]; o.maks = c[3]
		break
	var b: Dictionary = x.barang[o.barang]
	b.sisa -= o.n              # disisihkan untuknya sampai selesai
	x.dana -= o.maks
	o.minta = b.harga * o.n
	o.tawar = clampi(int(o.maks * o.buka / 100.0), 1, o.maks)
	if o.minta <= o.tawar and o.langganan == "" or x.pas and o.minta <= int(o.maks * PAS):
		var uang: int = o.minta
		_laku(o, uang, "pas")
		return {"jenis": "beli", "no": o.no, "teks": o.teks, "uang": uang}
	if x.pas:
		_pulang(o, _ucap(o, "pergi"))
		return {"jenis": "pergi", "no": o.no, "teks": o.teks, "uang": 0}
	o.tawar = mini(o.tawar, o.minta)      # langganan tetap mampir mengobrol walau harganya langsung cocok
	if _pita(o) == 4: o.sabar = maxi(1, o.sabar - 1)
	o.st = "antre"
	o.teks = _ucap(o, "buka")
	return {"jenis": "datang", "no": o.no, "teks": o.teks, "uang": 0}

## Barang yang sebenarnya ia cari tetapi tidak ada di lapakmu.
func _dicari(o: Dictionary) -> String:
	var suka: Array = Data.LANGGANAN[o.langganan].suka if o.langganan != "" else Data.KERJA[o.kerja].suka.keys()
	var cocok := []
	for i in suka.size():      # hanya yang sanggup ia beli dan bisa kamu dapat; kalau jenis ini terlalu mewah, coba kesukaannya yang lain
		var k: String = _pilih(suka, o.pilih + i)
		cocok = ([k] if D.ITEMS.has(k) else Sekte.pasar.pasaran(s.sesi.kota)).filter(func(id: String) -> bool:
			return (id == k or D.ITEMS[id].kind == k) and Barang.dagang(id) and Barang.harga(id) <= o.dana * NABUNG and Barang.tk(id) <= Wil.tingkat(s.sesi.kota) + 3 and (not Wil.PULAU.has(s.sesi.kota) or Barang.LAMA.has(id)))
		if cocok: break
	return _pilih(cocok, o.pilih / 7) if cocok else "herb" if Wil.PULAU.has(s.sesi.kota) else "beras"

static func _pita(o: Dictionary) -> int:
	var r: float = float(o.minta) / o.maks
	var p := 0
	while p < Data.PITA.size() and r > Data.PITA[p]: p += 1
	return p

func _ucap(o: Dictionary, kunci: String, isi := {}) -> String:
	var u: Dictionary = Data.UCAP.get(o.watak, {})
	var a: Array = u.get(kunci, Data.UCAP.umum[kunci])
	if o.langganan == "" and o.watak != "pendiam": a = a + Data.UCAP_KERJA[o.kerja].get(kunci, [])
	var d := {"b": _nama_barang(s.sesi.barang[o.barang].id) if o.barang >= 0 else "barang", "n": o.n, "h": o.tawar}
	return str(_pilih(a, o.pilih + o.ronde)).format(d.merged(isi, true))

## Yang boleh dilihat pemain dari satu orang. Harga rahasia, sabar, dan peluang ketahuan tidak ikut.
func tampak(no: int) -> Dictionary:
	var o := _orang(no)
	if o.is_empty(): return {}
	var w: Dictionary = Data.WATAK[o.watak]
	var k := kenal(o.langganan)
	var tahu: bool = k.datang >= 2 or tingkat() >= MATA_DAGANG
	var out := {"no": no, "st": o.st, "nama": o.nama, "kerja": Data.KERJA[o.kerja].nama, "rupa": o.rupa, "wajah": Data.LANGGANAN[o.langganan].wajah if o.langganan != "" else "",
		"langganan": o.langganan, "akrab": k.akrab, "ciri": _pilih(w.ciri, o.pilih), "watak": w.nama if tahu else "", "kiat": w.kiat if tahu else "", "teks": o.teks,
		"barang": "", "n": o.n, "tawar": o.tawar, "minta": o.minta, "bual": o.bual, "raut": "biasa", "gerak": "", "badan": "", "cerita": "", "butuh": o.butuh}
	if o.barang < 0: return out
	out.barang = s.sesi.barang[o.barang].id
	if o.st in ["antre", "bicara"]:
		var p := _pita(o)
		out.raut = "biasa" if w.raut_datar else Data.RAUT[p]
		out.gerak = _pilih(Data.GERAK[p], o.pilih + o.ronde)
		out.badan = _pilih(Data.BADAN[0 if o.sabar >= 3 else 1 if o.sabar == 2 else 2], o.pilih)
		if o.langganan != "": out.cerita = _cerita(o.langganan)
	return out
func _orang(no: int) -> Dictionary: return s.sesi.orang[no] if not s.sesi.is_empty() and no >= 0 and no < s.sesi.orang.size() else {}
func antrean() -> Array: return s.sesi.orang.filter(func(o: Dictionary) -> bool: return o.st == "antre").map(func(o: Dictionary) -> int: return o.no) if s.sesi else []

func layani(no: int) -> Dictionary:
	var o := _orang(no)
	if o.is_empty() or o.st != "antre": return _tidak("Dia sudah tidak menunggu")
	if s.sesi.aktif >= 0: return _tidak("Selesaikan dulu dengan %s" % _orang(s.sesi.aktif).nama)
	o.st = "bicara"
	s.sesi.aktif = no
	o.sapa = true
	if o.langganan != "": _kenali(o.langganan).datang += 1
	return _ya()

# ---------- Tawar-menawar ----------
## aksi: setuju | tawar (harga total) | puji | bonus (id barang) | bual | relakan. -> {ok, why}
func boleh(aksi: String, arg: Variant = null) -> Dictionary:
	var o := _orang(s.sesi.get("aktif", -1))
	if o.is_empty(): return _tidak("Belum ada yang kamu layani")
	match aksi:
		"setuju", "relakan": return _ya()
		"tawar":
			if not arg is int: return _tidak("Sebut harganya dulu")
			if o.tawar >= o.minta: return _tidak("Dia sudah setuju dengan hargamu")
			if arg <= o.tawar: return _tidak("Dia sudah menawar %d" % o.tawar)
			if arg > o.minta: return _tidak("Harga yang sudah kamu sebut tidak bisa naik lagi")
			return _ya()
		"puji": return _tidak("Barangnya sudah kamu puji") if o.puji else _ya()
		"bual": return _tidak("Satu bualan sudah cukup berbahaya") if o.bual else _ya()
		"bonus":
			if o.bonus: return _tidak("Dia sudah kamu beri bonus")
			if not arg is String or not D.ITEMS.has(arg) or not Barang.dagang(arg): return _tidak("Pilih barang bonusnya")
			if GS.kunci.has(arg): return _tidak(GS.tolak_jual(arg))
			var n := bonus_n(arg)
			if Barang.harga(arg) * n > maxf(2.0, 0.3 * o.tawar): return _tidak("Sayang, itu terlalu mahal untuk bonus")
			if _punya_bonus(arg) < n: return _tidak("Butuh %d %s supaya terasa" % [n, _nama_barang(arg)])
			return _ya()
	return _tidak("Tidak bisa begitu")

## Bonus harus terasa: sekurangnya 3% dari tawarannya.
func bonus_n(id: String) -> int:
	var o := _orang(s.sesi.get("aktif", -1))
	return 1 if o.is_empty() or not Barang.dagang(id) else maxi(1, ceili(0.03 * o.tawar / Barang.harga(id)))
func _di_lapak(id: String) -> Dictionary:
	for b: Dictionary in s.sesi.barang: if b.id == id: return b
	return {}
func _punya_bonus(id: String) -> int: return maxi(_di_lapak(id).get("sisa", 0), GS.item_count(id))

func setuju() -> Dictionary: return _aksi("setuju", null, func(o: Dictionary) -> void: _laku(o, o.tawar, "laku"))
func relakan() -> Dictionary: return _aksi("relakan", null, func(o: Dictionary) -> void: _pulang(o, _ucap(o, "relakan")))

## Menyebut harga total baru. Harga yang sama = bertahan. Ia menerima bila harganya masih dalam jarak yang mau ia tempuh kali ini.
func tawar(harga: int) -> Dictionary: return _aksi("tawar", harga, func(o: Dictionary) -> void:
	var w: Dictionary = Data.WATAK[o.watak]
	var turun: float = float(o.minta - harga) / o.minta
	var f: float = w.tahan if turun < 0.02 else 0.5 if o.watak == "curiga" and turun > 0.15 else 1.0
	var rela: int = mini(o.maks, o.tawar + ceili((o.maks - o.tawar) * w.langkah / 100.0 * f))
	o.ronde += 1
	if harga <= rela: return _laku(o, harga, "laku")
	o.minta = harga
	o.tawar = rela
	var p := _pita(o)
	if p >= 3: o.salah += 1
	o.sabar -= 2 if p == 4 else 1
	if o.sabar <= 0: return _marah(o)
	o.teks = _ucap(o, str(clampi(p + int(w.kata), 0, 4))))

## Memuji dengan jujur: yang disebut benar adanya, jadi tidak pernah berakibat buruk besok.
func puji() -> Dictionary: return _aksi("puji", null, func(o: Dictionary) -> void:
	var x: Array = Data.WATAK[o.watak].puji
	if o.watak == "ahli" and o.minta > 1.1 * Sekte.pasar.umum(s.sesi.kota, s.sesi.barang[o.barang].id) * o.n: x = [0, -1]
	o.puji = true
	o.mood += 5 if x[0] > 0 else -5
	_geser(o, x, "puji"))

func bonus(id: String) -> Dictionary: return _aksi("bonus", id, func(o: Dictionary) -> void:
	var n := bonus_n(id)
	var b := _di_lapak(id)
	if b.get("sisa", 0) >= n:
		b.sisa -= n
		b.bonus += n
	else: GS.take_item(id, n)
	Sekte.pasar.lepas_modal(id, n)
	o.bonus = true
	var x: Array = Data.WATAK[o.watak].bonus
	o.mood += 0 if x[0] <= 0 else 20 if _suka(o, id) > 1.0 else 12
	_geser(o, x, "bonus"))

## Bualan: hampir selalu manjur sekarang. Kalau ketahuan, semua orang dengar; kalau tidak, ia tahu besok.
func bual() -> Dictionary: return _aksi("bual", null, func(o: Dictionary) -> void:
	o.bual = true
	var peluang: int = Data.WATAK[o.watak].bual + (20 if suasana(s.sesi.kota) == "curiga" else 0) + (100 if kenal(o.langganan).tipu > 0 else 0)
	if o.hidung >= peluang: return _geser(o, [70, 0], "bual")
	s.sesi.nama += _ubah_nama(s.sesi.kota, -5)
	if o.langganan != "": _tertipu(o.langganan)
	for t: Dictionary in s.sesi.orang: if t.st == "antre": t.sabar = maxi(1, t.sabar - 1)
	_pulang(o, _ucap(o, "ketahuan")))

func _geser(o: Dictionary, x: Array, kunci: String) -> void:
	o.tawar = clampi(o.tawar + int((o.maks - o.tawar) * x[0] / 100.0), 1, mini(o.maks, o.minta))
	o.sabar += x[1]
	o.ronde += 1
	if o.sabar <= 0: return _marah(o)
	o.teks = _ucap(o, kunci + "_gagal" if x[0] <= 0 and kunci != "bual" else kunci)

func _marah(o: Dictionary) -> void:
	if o.salah >= 2: s.sesi.nama += _ubah_nama(s.sesi.kota, -1)
	_pulang(o, _ucap(o, "pergi"))

## Satu aksi = satu giliran waktu. -> {ok, why, hasil: lanjut | laku | pergi, teks, uang, kabar (dari langganan), kejadian: hasil maju()}
func _aksi(aksi: String, arg: Variant, cb: Callable) -> Dictionary:
	var c := boleh(aksi, arg)
	if not c.ok: return c
	var o := _orang(s.sesi.aktif)
	var uang: int = s.sesi.uang
	cb.call(o)
	var laku: bool = s.sesi.uang > uang
	var out := {"ok": true, "why": "", "hasil": "laku" if laku else "pergi" if o.st == "selesai" else "lanjut", "teks": o.teks, "uang": s.sesi.uang - uang, "kabar": ""}
	if laku and o.langganan != "": out.kabar = _titip_kabar(o)
	out.kejadian = _maju(AKSI)
	return out

func _laku(o: Dictionary, harga: int, kunci: String) -> void:
	var x: Dictionary = s.sesi
	var b: Dictionary = x.barang[o.barang]
	o.st = "selesai"
	if x.aktif == o.no: x.aktif = -1
	b.laku += o.n
	s.jumlah.laku = s.jumlah.get("laku", 0) + o.n
	_terima_uang(harga, b.gudang)
	s.belanja[x.kota] = s.belanja.get(x.kota, 0) + harga
	x.laba += Sekte.pasar.catat_laba(b.id, o.n, harga, x.kota, "lapak")
	x.uang += harga
	x.dana += o.maks - harga
	x.laku += 1
	if o.watak == "penawar": o.mood += 15 if o.ronde >= 2 else -15 if o.ronde == 0 and not x.pas else 0
	var puas := clampi(50 + roundi(150.0 * (1.0 - float(harga) / o.maks)) + int(o.mood) - 8 * int(o.salah) + (20 if o.butuh else 0), 0, 100)
	x.puas += puas
	var receh: bool = o.maks * 4 < o.dana and o.n < _paling_banyak(b.id)      # barang seharga remah-remah tidak diceritakan ke tetangga
	x.nama += _ubah_nama(x.kota, 0 if receh and puas >= 25 else 3 if puas >= 75 else 2 if puas >= 55 else 1 if puas >= 40 else 0 if puas >= 25 else -1)
	o.teks = _ucap(o, kunci, {"h": harga})
	if o.bual: s.gosip.append({"kota": x.kota, "nama": o.nama, "id": o.langganan, "barang": b.id})
	if o.langganan != "": _dilayani(o, b.id, puas)
	Sekte.kas.berubah()

func _pulang(o: Dictionary, teks: String) -> void:
	var x: Dictionary = s.sesi
	o.st = "selesai"
	o.teks = teks
	x.lewat += 1
	if x.aktif == o.no:
		x.aktif = -1
		if o.langganan != "": _kenali(o.langganan).hari = Sekte.hari
	if o.barang >= 0:
		x.barang[o.barang].sisa += o.n
		x.dana += o.maks

## Menggulung tikar kapan saja; barang sisa kembali ke asalnya. -> ringkasan sesi (juga di s.terakhir)
func tutup() -> Dictionary:
	var x: Dictionary = s.sesi
	if x.is_empty(): return {}
	for o: Dictionary in x.orang: if o.st in ["antre", "bicara"]: _pulang(o, "")
	for b: Dictionary in x.barang: if b.sisa > 0: _kembalikan(b.id, b.sisa, b.gudang)
	var puas: int = x.puas / x.laku if x.laku > 0 else 0
	var cari := []
	for o: Dictionary in x.orang: if o.get("cari", "") != "" and not o.cari in cari: cari.append(o.cari)
	var r := {"kota": x.kota, "hari": x.hari, "uang": x.uang, "laba": x.laba, "nama": x.nama, "laku": x.laku, "lewat": x.lewat, "puas": puas, "saing": "", "cari": cari,
		"barang": x.barang.map(func(b: Dictionary) -> Dictionary: return {"id": b.id, "laku": b.laku, "sisa": b.sisa, "bonus": b.bonus})}
	s.sesi = {}
	s.terakhir = r
	if x.laku > 0: s.jumlah.lapak += 1
	if puas >= 65 and x.laku >= 4 and suasana(x.kota) != "curiga": s.suasana[x.kota] = ["ramai", Sekte.hari + 1]
	if x.target > 0 and s.saing.has(x.kota): r.saing = _nilai_saing(x, puas)
	Sekte.kas.berubah()
	return r

## Alasan kembali ke kota ini, untuk ringkasan sesi; yang paling dekat waktunya di depan.
func besok(kota: String) -> Array[String]:
	var out: Array[String] = []
	for p: Dictionary in sanggupan(): if p.sampai <= Sekte.hari + 1: out.append("Pesanan %s di %s ditunggu paling lambat %s." % [_nama_barang(p.barang), Wil.nama(p.kota), "hari ini" if p.sampai <= Sekte.hari else "besok"])
	if s.suasana.has(kota) and s.suasana[kota][0] == "ramai" and s.suasana[kota][1] > Sekte.hari: out.append("Pembelimu pulang dengan puas dan mulai bercerita. Besok pasar ini lebih ramai buatmu.")
	var g := saingan(kota)
	if g and g.sampai > Sekte.hari: out.append("%s masih buka besok. Skor sekarang %d lawan %d, yang sampai %d duluan menang." % [g.nama, g.kita, g.dia, SKOR_SAING])
	var cari: Array = s.terakhir.get("cari", []) if s.terakhir.get("kota", "") == kota else []
	if cari: out.append("Tadi ada yang mencari %s, tapi tikarmu sudah kosong. Lain kali siapkan juga." % " dan ".join(cari.slice(0, 2).map(_nama_barang)))
	if tingkat() >= 1 and Sekte.aktif(): for j: Dictionary in jadwal_lelang(): if j.hari == Sekte.hari + 1: out.append("Besok ada lelang di %s." % Wil.nama(j.kota))
	return out

# ---------- Langganan ----------
const ASING := {"datang": 0, "beli": 0, "bantu": 0, "tipu": 0, "akrab": 0, "bab": 0, "hari": -9, "marah": 0}
func kenal(id: String) -> Dictionary: return s.kenal.get(id, ASING)
func _kenali(id: String) -> Dictionary:
	if not s.kenal.has(id): s.kenal[id] = ASING.duplicate()
	return s.kenal[id]
func _akrab_di(kota: String) -> Array: return s.kenal.keys().filter(func(id: String) -> bool: return s.kenal[id].akrab >= 50 and (kota == Wil.RUMAH or kota in Data.LANGGANAN[id].kota))
func _mau_datang(id: String, kota: String) -> bool:
	var l: Dictionary = Data.LANGGANAN[id]
	var k := kenal(id)
	if k.marah > Sekte.hari or Sekte.hari - k.hari < 2 or l.dari != "" and kenal(l.dari).akrab < 30: return false
	return k.akrab >= 40 if kota == Wil.RUMAH else kota in l.kota
func _babak(id: String) -> Dictionary: return Data.LANGGANAN[id].kabar[kenal(id).bab] if kenal(id).bab < Data.LANGGANAN[id].kabar.size() else {}
func _cerita(id: String) -> String:
	var b := _babak(id)
	var k := kenal(id)
	if b.is_empty(): return _pilih(Data.LANGGANAN[id].tutup, k.datang)
	return b.t_tipu if k.tipu > 0 and b.has("t_tipu") else b.t_bantu if k.bantu > 0 and b.has("t_bantu") else b.t

func _dilayani(o: Dictionary, barang: String, puas: int) -> void:
	var k := _kenali(o.langganan)
	var tolong: bool = o.butuh and puas >= 80      # hanya harga yang meringankan yang dihitung menolong
	k.hari = Sekte.hari
	k.beli += 1
	k.suka = barang
	k.akrab = clampi(k.akrab + clampi((puas - 35) / 5, -8, 10) + (15 if tolong else 0), 0, 100)
	if tolong: k.bantu += 1
	if o.sapa: k.bab = mini(k.bab + 1, Data.LANGGANAN[o.langganan].kabar.size())
func _tertipu(id: String) -> void:
	var k := _kenali(id)
	k.tipu += 1
	k.akrab = maxi(0, k.akrab - 40)
	k.hari = Sekte.hari
	k.marah = Sekte.hari + 8

## Langganan yang akrab membawa kabar harga dari kota lain; angkanya masuk buku dagang.
func _titip_kabar(o: Dictionary) -> String:
	if kenal(o.langganan).akrab < 30 or Sekte.rng.randf() > 0.4: return ""
	var kota: String = KOTA[_acak(0, KOTA.size() - 1)]
	var id: String = _dengar(kota)
	return "" if kota == s.sesi.kota else "Oh ya, di %s sekarang %s dibeli orang %d." % [Wil.nama(kota), _nama_barang(id), s.buku[kota][id][2]]

## Semua langganan yang pernah dilayani, yang paling akrab dulu.
func langganan() -> Array:
	var out: Array = s.kenal.keys().map(func(id: String) -> Dictionary:
		var l: Dictionary = Data.LANGGANAN[id]
		return s.kenal[id].merged({"id": id, "nama": l.nama, "ciri": l.ciri, "kota": l.kota, "rupa": l.rupa, "wajah": l.wajah, "suka_barang": l.suka, "watak": Data.WATAK[l.watak].nama if s.kenal[id].datang >= 2 else ""}))
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.akrab > b.akrab if a.akrab != b.akrab else a.id < b.id)
	return out

# ---------- Buku dagang ----------
## Mencatat semua harga kota ini, sekali sehari. Dipanggil saat pemain sendiri ada di kota itu.
func catat(kota: String) -> void:
	if not Wil.kota(kota) or s.buku.get(kota, {}).get("_", 0) == Sekte.hari: return
	for id: String in Sekte.pasar.barang(kota): _tulis_harga(kota, id)
	s.buku[kota]["_"] = Sekte.hari
func _tulis_harga(kota: String, id: String) -> void:
	if not s.buku.has(kota): s.buku[kota] = {}
	s.buku[kota][id] = [Sekte.hari, Sekte.pasar.harga_beli(kota, id), Sekte.pasar.harga_jual(kota, id)]
func _dengar(kota: String) -> String:
	var isi: Array = Sekte.pasar.barang(kota)
	var id: String = isi[_acak(0, isi.size() - 1)]
	_tulis_harga(kota, id)
	return id
## Harga satu barang yang pernah kamu lihat atau dengar, terbaik untuk dijual dulu. -> [{kota, hari, beli, jual, kapan}]; beli 0 = stoknya kosong waktu itu
func ingat_harga(id: String) -> Array:
	var out := []
	for kota: String in KOTA + Wil.PULAU.keys():
		if not s.buku.get(kota, {}).has(id): continue
		var h: Array = s.buku[kota][id]
		out.append({"kota": kota, "hari": h[0], "beli": h[1], "jual": h[2], "kapan": kapan(h[0])})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.jual > b.jual if a.jual != b.jual else a.kota < b.kota)
	return out
func kapan(hari: int) -> String:
	var n: int = Sekte.hari - hari
	return "hari ini" if n <= 0 else "kemarin" if n == 1 else "kemarin lusa" if n == 2 else "%d hari lalu" % n

## Dipanggil pasar.catat_laba untuk setiap penjualan. laba boleh negatif.
func tulis_jual(kota: String, id: String, n: int, uang: int, laba: int, jalur: String) -> void:
	if s.catat.is_empty() or s.catat[-1].hari != Sekte.hari: s.catat.append({"hari": Sekte.hari, "uang": 0, "laba": 0, "jalur": {}})
	var c: Dictionary = s.catat[-1]
	c.uang += uang
	c.laba += laba
	c.jalur[jalur] = c.jalur.get(jalur, 0) + laba
	var l: Array = s.laris.get(id, [0, 0, 0])
	s.laris[id] = [l[0] + n, l[1] + uang, l[2] + laba]
	if laba < s.rugi.get("laba", 0): s.rugi = {"id": id, "n": n, "laba": laba, "hari": Sekte.hari, "kota": kota}
## 24 hari terakhir, hari tanpa penjualan ikut dengan nilai 0. -> [{hari, uang, laba, jalur}]
func grafik() -> Array:
	var ada := {}
	for c: Dictionary in s.catat: ada[c.hari] = c
	return range(maxi(1, Sekte.hari - HARI_GRAFIK + 1), Sekte.hari + 1).map(func(h: int) -> Dictionary: return ada.get(h, {"hari": h, "uang": 0, "laba": 0, "jalur": {}}))
## -> [{id, n, uang, laba}] menurut laba; rugi terbesar ada di s.rugi {id, n, laba, hari, kota}
func terlaris() -> Array:
	var out: Array = s.laris.keys().map(func(id: String) -> Dictionary: return {"id": id, "n": s.laris[id][0], "uang": s.laris[id][1], "laba": s.laris[id][2]})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.laba > b.laba if a.laba != b.laba else a.id < b.id)
	return out

# ---------- Pesanan kota ----------
## Papan satu kota. -> [{no, barang, n, bayar, jaminan, sampai, pemesan, teks, ambil}]
func papan(kota: String) -> Array:
	if Wil.PULAU.has(kota) and Sekte.dagang() and not s.pesanan.has(kota): _papan_pulau(kota)
	return s.pesanan.get(kota, []).duplicate(true)
## Papan pulau terisi begitu pertama dibaca, dan selalu ada satu yang bisa dipetik sendiri: misi pertamanya tidak boleh menunggu undian.
func _papan_pulau(kota: String) -> void:
	s.pesanan[kota] = []
	Sekte.kocok("papan:" + kota)
	_pesanan_baru(kota, Sekte.hari, ["herb"])
	while s.pesanan[kota].size() < PAPAN: _pesanan_baru(kota, Sekte.hari)
## Pesanan yang sudah kamu sanggupi di semua kota, yang paling mendesak dulu.
func sanggupan() -> Array:
	var out := []
	for kota: String in s.pesanan: for p: Dictionary in s.pesanan[kota]: if p.ambil: out.append(p.merged({"kota": kota}))
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.sampai < b.sampai if a.sampai != b.sampai else a.no < b.no)
	return out
func pesanan_maks() -> int: return 1 + tingkat()
func _pesan(no: int) -> Array:      # [kota, pesanan]
	for kota: String in s.pesanan: for p: Dictionary in s.pesanan[kota]: if p.no == no: return [kota, p]
	return ["", {}]

func boleh_sanggupi(no: int, kas := false) -> Dictionary:
	var x := _pesan(no)
	if x[0] == "": return _tidak("Pesanannya sudah dicopot dari papan")
	if x[1].ambil: return _tidak("Pesanan ini sudah kamu sanggupi")
	if GS.peta != x[0]: return _tidak("Papannya ada di %s" % Wil.nama(x[0]))
	if Sekte.pasar.tertutup(x[0]): return _tidak("Kota ini menolak pedagang dari sektemu")
	if sanggupan().size() >= pesanan_maks(): return _tidak("Dengan nama dagangmu sekarang, orang baru percaya %d pesanan sekaligus" % pesanan_maks())
	if kas and not Sekte.berdiri or (Sekte.kas.isi() if kas else GS.stones) < x[1].jaminan: return _tidak("Uang jaminannya %d" % x[1].jaminan)
	return _ya()
## Uang jaminan kembali saat barang diantar, dan hangus bila lewat tenggat.
func sanggupi(no: int, kas := false) -> Dictionary:
	var c := boleh_sanggupi(no, kas)
	if not c.ok: return c
	var p: Dictionary = _pesan(no)[1]
	if kas: Sekte.kas.bayar(p.jaminan, "dagang")
	else: GS.take_item("stone", p.jaminan)
	p.ambil = true
	p.kas = kas
	Sekte.kas.berubah()
	return c

func boleh_antar(no: int, gudang := false) -> Dictionary:
	var x := _pesan(no)
	if x[0] == "" or not x[1].ambil: return _tidak("Kamu belum menyanggupi pesanan ini")
	if GS.peta != x[0]: return _tidak("Antar ke %s, atau kirim lewat karavan" % Wil.nama(x[0]))
	if Sekte.pasar.tertutup(x[0]): return _tidak("Kota ini menolak pedagang dari sektemu")
	if GS.kunci.has(x[1].barang): return _tidak(GS.tolak_jual(x[1].barang))
	if gudang and not Sekte.berdiri or _punya(x[1].barang, gudang) < x[1].n: return _tidak("Baru ada %d dari %d" % [_punya(x[1].barang, gudang), x[1].n])
	return _ya()
func antar(no: int, gudang := false) -> Dictionary:
	var c := boleh_antar(no, gudang)
	if not c.ok: return c
	var x := _pesan(no)
	_ambil(x[1].barang, x[1].n, gudang)
	_terima_uang(_selesai_pesanan(x[0], x[1]), gudang)
	return c
func _selesai_pesanan(kota: String, p: Dictionary) -> int:
	s.pesanan[kota].erase(p)
	_terima_uang(p.jaminan, p.kas)
	Sekte.pasar.catat_laba(p.barang, p.n, p.bayar, kota, "pesanan")
	_ubah_nama(kota, 6)
	s.jumlah.pesanan += 1
	Sekte.kabar("%s di %s menerima %d %s dan membayar %d." % [p.pemesan, Wil.nama(kota), p.n, _nama_barang(p.barang), p.bayar], "dagang")
	Sekte.kas.berubah()
	return p.bayar
## Muatan karavan yang cocok dengan pesanan diserahkan lebih dulu (mengurangi muatan). -> uang yang diterima. sungguh = false hanya menghitung.
func antar_muatan(kota: String, muatan: Dictionary, sungguh: bool) -> int:
	var uang := 0
	for p: Dictionary in s.pesanan.get(kota, []).duplicate():
		if not p.ambil or muatan.get(p.barang, 0) < p.n: continue
		muatan[p.barang] -= p.n
		if muatan[p.barang] == 0: muatan.erase(p.barang)
		uang += _selesai_pesanan(kota, p) if sungguh else int(p.bayar)
	return uang
func dipesan(kota: String, id: String) -> bool: return s.pesanan.get(kota, []).any(func(p: Dictionary) -> bool: return p.ambil and p.barang == id)

func _pesanan_harian(hari: int, daftar: Array) -> void:
	var kosong: bool = not daftar.any(func(k: String) -> bool: return s.pesanan.has(k))
	for kota: String in daftar:
		if not s.pesanan.has(kota): s.pesanan[kota] = []
		for p: Dictionary in s.pesanan[kota].duplicate():
			if p.ambil and p.sampai == hari + 1: Sekte.kabar("Pesanan %d %s untuk %s di %s ditunggu paling lambat besok." % [p.n, _nama_barang(p.barang), p.pemesan, Wil.nama(kota)], "dagang", true)
			if p.sampai >= hari: continue
			s.pesanan[kota].erase(p)
			if not p.ambil: continue
			_ubah_nama(kota, -8)
			Sekte.kabar("Pesanan %s di %s lewat tenggat. Uang jaminan %d hangus." % [p.pemesan, Wil.nama(kota), p.jaminan], "buruk", true)
		if s.pesanan[kota].size() < PAPAN and (kosong or Sekte.rng.randf() < 0.2): _pesanan_baru(kota, hari)

## Bayarannya di atas harga umum, tetapi tetap di bawah harga beli di kota yang sama; barang yang tidak dijual di kota itu dibayar lebih mahal lagi.
func _pesanan_baru(kota: String, hari: int, hanya: Array = Barang.LAMA.keys() if Wil.PULAU.has(kota) else Barang.LAMA.keys() + Sekte.pasar.pasaran(kota)) -> void:
	var orang: Array = Data.PEMESAN
	if Wil.PULAU.has(kota): orang = orang.filter(func(o: Dictionary) -> bool: return hanya.any(func(id: String) -> bool: return Barang.dagang(id) and (id in o.suka or D.ITEMS[id].kind in o.suka)))
	var dari: Dictionary = orang[_acak(0, orang.size() - 1)]
	var nilai: float = Sekte.pasar.kas_penuh(kota) * Sekte.rng.randf_range(0.4, 0.9) * (1.0 + 0.1 * tingkat())
	var calon := []
	for id: String in hanya:
		if Barang.dagang(id) and (id in dari.suka or D.ITEMS[id].kind in dari.suka) and Barang.harga(id) <= nilai and Barang.tk(id) <= Wil.tingkat(kota) + 3: calon.append(id)
	if calon.is_empty(): return
	var id: String = calon[_acak(0, calon.size() - 1)]
	var ada: int = Sekte.pasar.target(kota, id)
	var unit: float = minf(Sekte.pasar.umum(kota, id, false) * (1.06 if ada > 0 else Sekte.rng.randf_range(1.06, 1.25)), Sekte.pasar._batas_jual(id))
	var n := clampi(int(nilai / unit), 1, mini(200, maxi(1, ada / 2)) if ada > 0 else 60)
	var bayar := int(unit * n)
	if bayar < 1: return
	s.no += 1
	s.pesanan[kota].append({"no": s.no, "barang": id, "n": n, "bayar": bayar, "jaminan": ceili(bayar * 0.1), "sampai": hari + _acak(6, 12) + (0 if ada > 0 else 3),
		"pemesan": dari.nama, "teks": dari.teks.format({"b": _nama_barang(id), "n": n}), "ambil": false, "kas": false})

# ---------- Saingan ----------
## {} atau {id, nama, rupa, wajah, barang, harga, kita, dia, sampai, sindir, target (uang yang harus kamu kumpulkan dalam satu sesi untuk menang)}
func saingan(kota: String) -> Dictionary:
	var g: Dictionary = s.saing.get(kota, {})
	if g.is_empty(): return {}
	var t: Dictionary = Data.SAINGAN[g.id]
	return g.merged({"nama": t.nama, "rupa": t.rupa, "wajah": t.wajah, "sindir": _pilih(t.sindir, Sekte.hari),
		"target": s.sesi.target if s.sesi.get("kota", "") == kota else int(mini(sisa_jatah(kota), int(jatah(kota) * BAGIAN_SESI)) * 0.4)})
func _nilai_saing(x: Dictionary, puas: int) -> String:
	var g: Dictionary = s.saing[x.kota]
	var t: Dictionary = Data.SAINGAN[g.id]
	var hasil := "seri"
	if x.uang >= x.target and puas >= 50:
		g.kita += 1
		hasil = "menang"
	elif x.uang < x.target / 2:
		g.dia += 1
		hasil = "kalah"
	if g.kita >= SKOR_SAING:
		s.saing.erase(x.kota)
		s.jumlah.saingan += 1
		s.suasana[x.kota] = ["ramai", Sekte.hari + 5]
		_ubah_nama(x.kota, 15)
		Sekte.kabar("%s menggulung tikar di %s. \"%s\"" % [t.nama, Wil.nama(x.kota), t.menang], "baik", true)
	elif g.dia >= SKOR_SAING:
		s.saing.erase(x.kota)
		_ubah_nama(x.kota, -8)
		for id: String in s.kenal: if x.kota in Data.LANGGANAN[id].kota: s.kenal[id].akrab = maxi(0, s.kenal[id].akrab - 10)
		Sekte.kabar("%s menguasai pasar %s. \"%s\"" % [t.nama, Wil.nama(x.kota), t.kalah], "buruk", true)
	return hasil

func _perang_harga() -> bool: return GS.syarat("misi:perang_harga & !sesudah:perang_harga")
func _saing_harian(hari: int) -> void:
	for kota: String in s.saing.keys():
		var g: Dictionary = s.saing[kota]
		if g.sampai < hari:
			s.saing.erase(kota)
			continue
		# lapakmu kemarin lebih murah: ia ikut turun, sampai batas ia sendiri rugi
		var umum: float = Sekte.pasar.umum(kota, g.barang)
		if s.terakhir.get("kota", "") == kota and s.terakhir.hari == hari - 1 and g.barang in s.terakhir.barang.map(func(b: Dictionary) -> String: return b.id if b.laku > 0 else ""):
			g.harga = maxi(ceili(0.7 * umum), g.harga - ceili(g.harga * Data.SAINGAN[g.id].langkah / 100.0))
	if not Sekte.aktif(): return
	if _perang_harga():      # bab 15: Ledger memborong beras di kota-kota besar pusat
		for kota: String in ["w33", "w43", "w73"]: if not s.saing.has(kota): _saing_baru(kota, "ledger", "beras", hari)
		return
	if Sekte.rng.randf() > 0.12 or s.saing.size() >= 2: return
	var calon: Array = KOTA.filter(func(k: String) -> bool: return tingkat(k) >= 1 and not s.saing.has(k))
	if calon.is_empty(): return
	var kota: String = calon[_acak(0, calon.size() - 1)]
	var siapa: Array = Data.SAINGAN.keys().filter(func(id: String) -> bool: return Data.SAINGAN[id].kota.is_empty() or kota in Data.SAINGAN[id].kota)
	var id: String = siapa[_acak(0, siapa.size() - 1)]
	var isi: Array = Sekte.pasar.barang(kota).filter(func(b: String) -> bool: return Data.SAINGAN[id].barang.is_empty() or b in Data.SAINGAN[id].barang)
	_saing_baru(kota, id, isi[_acak(0, isi.size() - 1)], hari)
func _saing_baru(kota: String, id: String, barang: String, hari: int) -> void:
	s.saing[kota] = {"id": id, "barang": barang, "harga": maxi(1, roundi(0.92 * Sekte.pasar.umum(kota, barang))), "kita": 0, "dia": 0, "sampai": hari + 12}
	Sekte.kabar("%s membuka lapak di %s dan menjual %s murah." % [Data.SAINGAN[id].nama, Wil.nama(kota), _nama_barang(barang)], "dagang")

# ---------- Lelang ----------
## Lelang berikutnya di tiap kota. -> [{kota, hari}]
func jadwal_lelang() -> Array:
	return LELANG.keys().map(func(k: String) -> Dictionary: return {"kota": k, "hari": Sekte.hari + posmod(LELANG[k] - Sekte.hari, 7)})
func boleh_lelang(kota: String) -> Dictionary:
	if not LELANG.has(kota): return _tidak("Kota ini tidak punya balai lelang")
	if GS.peta != kota: return _tidak("Balai lelangnya ada di %s" % Wil.nama(kota))
	if tingkat() < 1: return _tidak("Undangan lelang hanya untuk %s ke atas" % TINGKAT[1])
	if Sekte.pasar.tertutup(kota): return _tidak("Kota ini menolak pedagang dari sektemu")
	return _ya()

func boleh_titip(kota: String, id: String, n: int, dasar: int, gudang := false) -> Dictionary:
	var c := boleh_lelang(kota)
	if not c.ok: return c
	if not D.ITEMS.has(id) or not Barang.dagang(id) or Barang.tk(id) < 3: return _tidak("Balai lelang hanya menerima barang langka")
	if GS.kunci.has(id): return _tidak(GS.tolak_jual(id))
	if s.titip.filter(func(t: Dictionary) -> bool: return t.kota == kota).size() >= 2: return _tidak("Sudah ada dua titipanmu untuk lelang berikutnya")
	if gudang and not Sekte.berdiri or n < 1 or n > _punya(id, gudang): return _tidak("Barangnya tidak cukup")
	var nilai: float = Sekte.pasar.umum(kota, id) * n
	if n > 1 and nilai > Sekte.pasar.kas_penuh(kota): return _tidak("Terlalu banyak untuk sekali lelang. Tidak ada yang bawa uang sebanyak itu")
	if dasar < 1 or dasar > int(nilai): return _tidak("Harga pembukanya antara 1 dan %d" % int(nilai))
	return _ya()
func titip_lelang(kota: String, id: String, n: int, dasar: int, gudang := false) -> Dictionary:
	var c := boleh_titip(kota, id, n, dasar, gudang)
	if not c.ok: return c
	_ambil(id, n, gudang)
	s.titip.append({"kota": kota, "barang": id, "n": n, "dasar": dasar, "gudang": gudang})
	Sekte.kas.berubah()
	return c

func _lelang_harian(hari: int) -> void:
	if not s.lelang.is_empty():      # yang tidak ditonton pemain tetap berlangsung sampai selesai
		while not _lot().is_empty(): _tunggu()
		s.lelang = {}
	if not Sekte.aktif(): return
	for kota: String in LELANG:
		if posmod(hari, 7) == LELANG[kota]: _lelang_baru(kota, hari)

func _lelang_baru(kota: String, hari: int) -> void:
	var skala: int = Sekte.pasar.kas_penuh(kota)
	var orang: Array = Data.PELELANG.keys()
	while orang.size() > 4: orang.remove_at(_acak(0, orang.size() - 1))
	var uang := {}
	for id: String in orang: uang[id] = int(skala * 1.6 * Data.PELELANG[id].kaya * Sekte.rng.randf_range(0.8, 1.2))
	var lot := []
	for t: Dictionary in s.titip: if t.kota == kota: lot.append({"barang": t.barang, "n": t.n, "dasar": t.dasar, "titipan": true, "gudang": t.gudang})
	s.titip = s.titip.filter(func(t: Dictionary) -> bool: return t.kota != kota)
	var langka: Array = Sekte.pasar.pasaran(kota).filter(func(id: String) -> bool: return Barang.dagang(id) and Barang.tk(id) >= 3 and Sekte.pasar.umum(kota, id) <= skala)
	while lot.size() < 5 and lot.filter(func(l: Dictionary) -> bool: return not l.titipan).size() < 3 and not langka.is_empty():
		var id: String = langka.pop_at(_acak(0, langka.size() - 1))
		var n := clampi(int(skala * Sekte.rng.randf_range(0.4, 0.9) / Sekte.pasar.umum(kota, id)), 1, 20)
		lot.append({"barang": id, "n": n, "dasar": 0, "titipan": false, "gudang": false})
	for l: Dictionary in lot:
		var nilai: float = Sekte.pasar.umum(kota, l.barang) * l.n
		if not l.titipan: l.dasar = maxi(1, int(0.55 * nilai))
		l.merge({"langkah": maxi(1, int(0.05 * nilai)), "harga": 0, "juara": "", "usai": false, "panas": 0, "putar": _acak(0, 3), "batas": {}, "gertak": false})
		for id: String in orang:
			var p: Dictionary = Data.PELELANG[id]
			var b: float = 1.0 if p.gaya == "hitung" else Sekte.rng.randf_range(0.6, 0.8) if p.gaya == "gertak" else Sekte.rng.randf_range(0.65, 1.0)
			if l.barang in p.suka or D.ITEMS[l.barang].kind in p.suka: b += 0.1
			l.batas[id] = int(nilai * b)
	s.lelang = {"kota": kota, "hari": hari, "uang": uang, "lot": lot, "orang": orang}
	if tingkat() >= 1: Sekte.kabar("Balai lelang %s dibuka hari ini." % Wil.nama(kota), "dagang")

func _lot() -> Dictionary:
	for l: Dictionary in s.lelang.get("lot", []): if not l.usai: return l
	return {}
static func _berikut(l: Dictionary) -> int: return l.dasar if l.harga == 0 else l.harga + l.langkah
func _mampu(l: Dictionary, id: String) -> int: return mini(l.batas[id], s.lelang.uang[id])

## {} bila hari ini tidak ada lelang. lot = [{barang, n, dasar, harga, juara, nama_juara, titipan, usai}], i = lot yang sedang ditawar (-1 = selesai), berikut = tawaran terendah berikutnya, palu = tidak ada lagi yang mau naik selain kamu, peserta = [{id, nama, rupa, wajah, ciri, raut, gerak, mundur}]
func lelang() -> Dictionary:
	if s.lelang.is_empty(): return {}
	var kini := _lot()
	return {"kota": s.lelang.kota, "i": s.lelang.lot.find(kini) if kini else -1, "berikut": _berikut(kini) if kini else 0, "palu": not kini.is_empty() and _siap_naik(kini).is_empty(),
		"lot": s.lelang.lot.map(func(l: Dictionary) -> Dictionary: return {"barang": l.barang, "n": l.n, "dasar": l.dasar, "harga": l.harga, "juara": l.juara, "titipan": l.titipan, "usai": l.usai,
			"nama_juara": "Kamu" if l.juara == "kita" else Data.PELELANG[l.juara].nama if l.juara != "" else ""}),
		"peserta": s.lelang.orang.map(func(id: String) -> Dictionary: return _raut_lelang(id, kini))}
func _raut_lelang(id: String, l: Dictionary) -> Dictionary:
	var p: Dictionary = Data.PELELANG[id]
	var r := 0.0 if l.is_empty() else float(_berikut(l)) / maxi(1, _mampu(l, id))
	var mundur: bool = not l.is_empty() and r > 1.0 and l.juara != id
	var k := "habis" if mundur else "panas" if p.gaya == "panas" and l.get("panas", 0) > 0 else "ragu" if r > 0.85 else "santai"
	return {"id": id, "nama": p.nama, "rupa": p.rupa, "wajah": p.wajah, "ciri": p.ciri, "mundur": mundur, "gerak": Data.GERAK_LELANG[k], "raut": {"habis": "sedih", "panas": "marah", "ragu": "kaget", "santai": "biasa"}[k]}

func boleh_tawar_lelang(harga: int) -> Dictionary:
	var l := _lot()
	if l.is_empty(): return _tidak("Tidak ada barang yang sedang dilelang")
	var c := boleh_lelang(s.lelang.kota)
	if not c.ok: return c
	if l.titipan: return _tidak("Ini titipanmu sendiri")
	if harga < _berikut(l): return _tidak("Paling sedikit %d" % _berikut(l))
	if GS.stones < harga: return _tidak("Uangmu tidak cukup")
	return _ya()
## Menawar; paling banyak satu orang membalas. Kalau tidak ada yang membalas, barangnya jadi milikmu. -> {ok, why, usai, juara, harga, titipan}
func tawar_lelang(harga: int) -> Dictionary:
	var c := boleh_tawar_lelang(harga)
	if not c.ok: return c
	var l := _lot()
	if l.juara != "" and Data.PELELANG[l.juara].gaya == "panas" and l.panas < 6:      # yang disusul jadi panas dan lupa hitungannya
		l.panas += 1
		l.batas[l.juara] += l.langkah
	l.harga = harga
	l.juara = "kita"
	return c.merged(_tunggu())
## Menonton satu balasan tanpa ikut menawar. Kalau tidak ada lagi yang mau naik, palu diketuk.
func diam_lelang() -> Dictionary:
	if _lot().is_empty(): return _tidak("Tidak ada barang yang sedang dilelang")
	var c := boleh_lelang(s.lelang.kota)
	return c.merged(_tunggu()) if c.ok else c
## Melepas lot ini sampai palu diketuk.
func lewat_lelang() -> Dictionary:
	var r := diam_lelang()
	while r.ok and not r.usai: r = diam_lelang()
	return r

func _siap_naik(l: Dictionary) -> Array: return s.lelang.orang.filter(func(id: String) -> bool: return id != l.juara and _mampu(l, id) >= _berikut(l))
func _tunggu() -> Dictionary:
	var l := _lot()
	var siap_naik := _siap_naik(l)
	var berani := siap_naik.filter(func(id: String) -> bool: return Data.PELELANG[id].gaya != "sabar")
	if berani: siap_naik = berani      # yang sabar baru bicara saat yang lain berhenti
	if siap_naik:
		var id: String = _pilih(siap_naik, l.putar)
		var h := _berikut(l)
		if Data.PELELANG[id].gaya == "gertak" and not l.gertak:
			l.gertak = true
			h = mini(h + 2 * l.langkah, _mampu(l, id))
		l.harga = h
		l.juara = id
		l.putar += 1
	else: _palu(l)
	return {"usai": l.usai, "juara": l.juara, "harga": l.harga, "titipan": l.titipan}

func _palu(l: Dictionary) -> void:
	l.usai = true
	if l.juara == "kita":
		GS.take_item("stone", l.harga)
		GS.add_item(l.barang, l.n)
		Sekte.pasar.tambah_modal(l.barang, l.n, l.harga)
		s.jumlah.lelang += 1
	elif l.juara != "": s.lelang.uang[l.juara] -= l.harga
	if not l.titipan: return
	if l.juara == "":
		_kembalikan(l.barang, l.n, l.gudang)
		Sekte.kabar("Titipanmu di lelang %s tidak laku dan dikembalikan." % Wil.nama(s.lelang.kota), "dagang")
		return
	var uang := maxi(1, int(l.harga * POTONGAN))
	_terima_uang(uang, l.gudang)
	Sekte.pasar.catat_laba(l.barang, l.n, uang, s.lelang.kota, "lelang")
	Sekte.kabar("%s memenangkan %d %s titipanmu. Sesudah dipotong ongkos balai, kamu terima %d." % [Data.PELELANG[l.juara].nama, l.n, _nama_barang(l.barang), uang], "dagang")

# ---------- Murid penjaga kios ----------
## Petugas Market Street menjaga kios berurutan, kecuali kamu mengaturnya. -> {no kios: murid}
func _penjaga() -> Dictionary:
	var ada := {}
	for b: Dictionary in Sekte.bangunan.daftar(): if b.id == "pasar": for m: Dictionary in Sekte.murid.petugas(b.no): ada[m.no] = m
	var out := {}
	for k: String in s.jaga:
		if ada.has(s.jaga[k]):
			out[int(k)] = ada[s.jaga[k]]
			ada.erase(s.jaga[k])
	var no := 1
	for m: Dictionary in ada.values():
		while out.has(no): no += 1
		out[no] = m
	return out
func _laku_murid(m: Dictionary) -> float:
	var f := 1.0
	for w: String in m.watak: f += Data.JAGA.get(w, {}).get("laku", 0.0)
	return clampf(f, 0.7, 1.3)
## Pengali laku harian tiap kios menurut penjaganya; kios tanpa penjaga tidak disebut.
func laku_jaga() -> Dictionary:
	var p := _penjaga()
	for no: int in p: p[no] = _laku_murid(p[no])
	return p
## -> [{kios, no, nama, watak: [nama], laku (pengali), kabar}]
func penjaga() -> Array:
	var p := _penjaga()
	var kios: Array = p.keys()
	kios.sort()
	return kios.map(func(k: int) -> Dictionary: return {"kios": k, "no": p[k].no, "nama": p[k].nama, "watak": p[k].watak.map(func(w: String) -> String: return Nama.WATAK[w].nama), "laku": _laku_murid(p[k]), "kabar": s.jaga_kabar.get(str(k), "")})
## Menaruh murid di satu kios. Yang belum bertugas di Market Street ditugaskan ke sana dulu.
func atur_jaga(kios: int, no: int) -> Dictionary:
	if kios < 1 or kios > Sekte.pasar._kios_buka(): return _tidak("Kios itu belum buka")
	var m: Dictionary = Sekte.murid.satu(no)
	if m.is_empty(): return _tidak("Murid itu sudah tidak ada")
	var pasar_: Array = Sekte.bangunan.daftar().filter(func(b: Dictionary) -> bool: return b.id == "pasar")
	if not pasar_.any(func(b: Dictionary) -> bool: return m.tugas == "b:%d" % b.no):
		var c := _tidak("Market Street belum ada")
		for b: Dictionary in pasar_:
			c = Sekte.murid.beri_tugas(no, "b:%d" % b.no)
			if c.ok: break
		if not c.ok: return c
	var kini := _penjaga()
	s.jaga = {}
	for k: int in kini: if kini[k].no != no: s.jaga[str(k)] = kini[k].no
	for k: int in kini: if kini[k].no == no and s.jaga.has(str(kios)): s.jaga[str(k)] = s.jaga[str(kios)]      # bertukar tempat
	s.jaga[str(kios)] = no
	Sekte.kas.berubah()
	return _ya()

func _jaga_harian() -> void:
	var isi: Dictionary = Sekte.pasar.s.kios
	if isi.is_empty(): return
	var p := _penjaga()
	for kios: String in s.jaga.keys(): if p.get(int(kios), {}).get("no", 0) != s.jaga[kios]: s.jaga.erase(kios)
	var urut: Array = p.keys()
	urut.sort()
	for no: int in urut:
		var k: Dictionary = isi.get(str(no), {})
		if k.is_empty() or k.sisa < 2 or Sekte.rng.randf() > 0.08: continue
		var bisa := []
		for w: String in p[no].watak: bisa.append_array(Data.JAGA.get(w, {}).get("kejadian", []))
		if bisa.is_empty(): continue
		var e: Dictionary = bisa[_acak(0, bisa.size() - 1)]
		k.sisa += mini(0, e.get("barang", 0))
		_ubah_nama(Wil.RUMAH, e.get("nama", 0))
		var t: String = e.t.format({"m": p[no].nama, "b": _nama_barang(k.barang)})
		s.jaga_kabar[str(no)] = t
		Sekte.kabar(t, "dagang")

# ---------- Modul ----------
func harian(hari: int) -> void:
	if not s.sesi.is_empty() and (Sekte.sedang_semedi() or GS.peta != s.sesi.kota): tutup()
	s.buka = 0
	s.belanja = {}
	for k: String in s.suasana.keys(): if s.suasana[k][1] < hari: s.suasana.erase(k)
	for g: Dictionary in s.gosip:
		_ubah_nama(g.kota, -6)
		s.suasana[g.kota] = ["curiga", hari + 2]
		if g.id != "": _tertipu(g.id)
		Sekte.kabar("%s sadar %s yang kamu jual tidak sehebat ceritamu. Sekarang seisi pasar %s ikut tahu." % [g.nama, _nama_barang(g.barang), Wil.nama(g.kota)], "buruk", true)
	s.gosip = []
	if Sekte.aktif(): _pesanan_harian(hari, KOTA)
	_saing_harian(hari)
	_lelang_harian(hari)
	_jaga_harian()
	catat(GS.peta)
	var telinga := roundi(Sekte.bangunan.efek("kabar"))      # Tea House: kabar harga dari kota yang terjangkau
	var dekat: Array = KOTA.filter(func(k: String) -> bool: return Wil.jarak(k, Wil.RUMAH) <= 2 + 2 * telinga) if telinga > 0 else []
	for i in mini(4, telinga):
		for j in 3: _dengar(dekat[_acak(0, dekat.size() - 1)])
	if Sekte.dagang():      # paling akhir dan dengan undian sendiri, supaya urusan benua tidak bergeser
		for k: String in Wil.PULAU: papan(k)
		Sekte.kocok("pesanan pulau")
		_pesanan_harian(hari, Wil.PULAU.keys())
	while s.catat and s.catat[0].hari <= hari - HARI_GRAFIK: s.catat.remove_at(0)

func terap(kunci: String, nilai: Variant) -> bool:
	if kunci != "nama_dagang": return false
	_ubah_nama(GS.peta if _tempat_ada(GS.peta) else Wil.RUMAH, int(nilai))
	return true

func hitung(apa: String) -> int:
	match apa:
		"lapak", "pesanan", "lelang", "saingan": return s.jumlah[apa]
		"nama_dagang": return nama_dagang()
		"tingkat_dagang": return tingkat()
		"langganan": return s.kenal.values().filter(func(k: Dictionary) -> bool: return k.akrab >= 30).size()
	return -1

func periksa() -> Array[String]:
	var out: Array[String] = []
	if not s.sesi.is_empty():
		var tahan := {}
		if s.sesi.dana < 0: out.append("uang pembeli minus %d" % s.sesi.dana)
		for o: Dictionary in s.sesi.orang:
			if o.st in ["antre", "bicara"]: tahan[o.barang] = tahan.get(o.barang, 0) + o.n
			if o.barang >= 0 and (o.maks < 1 or o.tawar < 1 or o.tawar > o.maks or o.st == "bicara" and o.no != s.sesi.aktif): out.append("pembeli %s" % o)
		for i in s.sesi.barang.size():
			var b: Dictionary = s.sesi.barang[i]
			if b.sisa < 0 or b.sisa + b.laku + b.bonus + tahan.get(i, 0) != b.awal: out.append("barang lapak %s, disisihkan %d" % [b, tahan.get(i, 0)])
	for d: Dictionary in [s.nama, s.belanja]: for k: String in d: if not _tempat_ada(k) or not d[k] is int or d[k] < 0: out.append("nama atau belanja %s: %s" % [k, d[k]])
	for id: String in s.kenal: if not Data.LANGGANAN.has(id) or s.kenal[id].akrab < 0 or s.kenal[id].akrab > 100: out.append("langganan %s: %s" % [id, s.kenal[id]])
	for kota: String in s.pesanan: for p: Dictionary in s.pesanan[kota]: if p.n < 1 or p.bayar < 1 or p.jaminan < 1 or not Barang.dagang(p.barang): out.append("pesanan %s" % p)
	for t: Dictionary in s.titip: if t.n < 1 or t.dasar < 1: out.append("titipan %s" % t)
	for kota: String in s.saing: if s.saing[kota].harga < 1: out.append("saingan %s" % s.saing[kota])
	for id: String in s.lelang.get("uang", {}): if s.lelang.uang[id] < 0: out.append("uang pelelang %s" % id)
	return out
