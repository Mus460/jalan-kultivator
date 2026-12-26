extends "res://logic/sekte/modul.gd"
## Pasar kota benua, kios sekte, dan karavan. Aturan harga: RANCANGAN.md bagian 4.
## Harga satu unit dihitung di tengah langkah stok (S ke S-1), jadi beli dan jual pada langkah yang sama memakai harga tengah
## yang sama: jalur apa pun yang kembali ke stok semula pasti rugi sebesar selisih beli dan jual.
const D := preload("res://logic/data.gd")
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const Barang := preload("res://logic/sekte/data/barang.gd")
const Ranah := preload("res://logic/sekte/data/ranah.gd")
const Senjata := preload("res://logic/jurus/senjata.gd")
const BELI := 1.12
const JUAL := 0.80
const JUAL_MAKS := 0.90
const ECERAN := 1.05               # harga tertinggi pembeli eceran dari harga umum; harus di bawah BELI dengan topeng termurah
const JAUH := 1.3                  # bahan khas di provinsi lain
const PULIH := 0.08
const N_MAKS := 9999
const KAS_TK: Array[int] = [0, 250, 350, 500, 700, 900, 1100, 1300, 1500, 1700]      # belanja kota sehari menurut tingkat daerah
const KAS_PULAU := 120               # belanja sehari satu kota pulau
const FAKTOR_PULAU := 0.8           # x JUAL harus di bawah harga beli termurah di benua (0,6 x beli pedagang bertopeng), supaya pulau dan benua tidak saling memompa
const PERAJIN := {"senjata": "gunung", "jubah": "sungai", "pil": "api", "jimat": "bintang", "inti": "rimba"}   # barang buatan: provinsi yang terkenal membuatnya
const BELANJA := 8.0                # spirit stone yang dibawa satu pendatang ke kios sekte
const KIOS_MAKS := 2.0               # di atas dua kali harga wajar tidak ada yang mau beli
const MUATAN := 240                  # barang per karavan
const LANGKAH := 2                   # daerah yang ditempuh karavan sehari
const PELUANG_BERITA := 0.3
## kena = jenis atau id barang; persen = harga selama kejadian
const BERITA := {
	"paceklik": {"persen": 180, "kena": ["pangan"], "teks": "Panen di sekitar %s gagal. Harga makanan naik terus."},
	"perang": {"persen": 150, "kena": ["senjata", "jubah", "p_luka", "panji"], "teks": "Orang %s takut perang sebentar lagi pecah. Senjata dan jubah diborong."},
	"pesta": {"persen": 160, "kena": ["mewah", "arak", "teh"], "teks": "%s sedang berpesta. Arak, teh, dan barang mewah laris."},
	"wabah": {"persen": 170, "kena": ["pil", "herb", "lotus"], "teks": "Banyak orang sakit di %s. Pil dan tanaman obat dicari di mana-mana."},
	"panen": {"persen": 65, "kena": ["pangan"], "teks": "Panen di sekitar %s melimpah. Makanan jadi murah."},
}
static var _faktor := {}             # "daerah|barang" -> pengali provinsi; tabel tetap, jadi aman disimpan sekali
static var _target := {}             # kota -> {barang: stok wajar}
static var _asal := {}               # barang -> [daerah penghasil]; seluruh benua disisir sekali per barang
static var _pasaran := {}            # kota -> [barang benua]; jangan diubah pemanggil

func baru() -> void:
	s = {"stok": {}, "belanja": {}, "berita": [], "kios": {}, "karavan": [], "no": 0, "modal": {}, "laba": 0, "sampai": 0}

func muat(d: Dictionary) -> void:
	super(d)
	for kota: String in s.stok: for id: String in s.stok[kota].keys(): if not _dijual(kota, id): s.stok[kota].erase(id)      # daftar dagangan bisa berubah antar versi

func _tolak(t: String) -> bool:
	Bus.toast.emit(t)
	return false

# ---------- Harga ----------
static func _kota_ada(kota: String) -> bool: return Wil.kota(kota)

static func _sumber(id: String) -> Array:
	if not _asal.has(id):
		var prov: String = PERAJIN.get(D.ITEMS[id].kind, "")
		_asal[id] = Wil.W.keys().filter(func(w: String) -> bool: return Wil.hasil(w).has(id) or Wil.provinsi(w) == prov)
	return _asal[id]

static func faktor(daerah: String, id: String) -> float:
	if Wil.PULAU.has(daerah): return FAKTOR_PULAU
	var k := daerah + "|" + id
	if not _faktor.has(k):
		var f := 1.0
		var khas: bool = Barang.B.has(id) and Barang.B[id][1] == "khas"
		var dekat := 99
		for w: String in _sumber(id): dekat = 0 if Wil.provinsi(w) == Wil.provinsi(daerah) else mini(dekat, Wil.jarak(daerah, w))
		if khas or dekat == 0: f = 0.6
		elif dekat < 99: f = 1.0 + 0.5 * minf(1.0, (dekat - 1) / 6.0)
		_faktor[k] = f
	return _faktor[k]

## Barang benua yang dikenal pasar kota itu. Pedang ada di mana-mana; dari tujuh jenis senjata lain tiap kota cuma punya satu pandai besi,
## supaya 35 senjata itu tidak melipatgandakan uang yang bisa diambil dari satu putaran dagang.
static func pasaran(kota: String) -> Array:
	if not _pasaran.has(kota): _pasaran[kota] = _hitung_pasaran(kota)
	return _pasaran[kota]
static func _hitung_pasaran(kota: String) -> Array:
	var lain: Array = Senjata.AWALAN.keys().slice(1)
	var khusus: String = lain[posmod(Wil.W.keys().filter(Wil.kota).find(kota), lain.size())]
	return Barang.B.keys().filter(func(id: String) -> bool: return D.ITEMS[id].kind != "senjata" or id.left(3) in ["ped", khusus])

## Barang yang diperdagangkan kota itu -> stok wajarnya. Bahan khas hanya di provinsinya; barang langka hanya di kota besar.
static func _tabel(kota: String) -> Dictionary:
	if _target.has(kota): return _target[kota]
	var out := {}
	if not _kota_ada(kota): return out
	var ibukota := Wil.punya(kota, "ibukota")
	var besar := 1.0 + Wil.tingkat(kota) / 3.0 + (2.0 if ibukota else 0.0)
	for id: String in Barang.LAMA.keys() + ([] if Wil.PULAU.has(kota) else pasaran(kota)):
		if not Barang.dagang(id) or not ibukota and Barang.tk(id) > Wil.tingkat(kota) + 3: continue
		if D.ITEMS[id].kind == "khas" and Wil.PROVINSI[Wil.provinsi(kota)].khas != id: continue
		out[id] = maxi(2, roundi(besar * 400.0 / pow(Barang.harga(id), 0.75) * (1.5 if faktor(kota, id) < 1.0 else 1.0)))
	_target[kota] = out
	return out
func barang(kota: String) -> Array: return _tabel(kota).keys()
static func _dijual(kota: String, id: String) -> bool: return _tabel(kota).has(id)
static func target(kota: String, id: String) -> int: return _tabel(kota).get(id, 0)

func stok(kota: String, id: String) -> int:
	return s.stok.get(kota, {}).get(id, target(kota, id))

func _ubah_stok(kota: String, id: String, n: int) -> void:
	var baru_n := stok(kota, id) + n
	if not s.stok.has(kota): s.stok[kota] = {}
	if baru_n == target(kota, id): s.stok[kota].erase(id)      # hanya yang bergeser yang disimpan
	else: s.stok[kota][id] = baru_n

func _dasar(kota: String, id: String, pakai_berita := true) -> float:
	var h := Barang.harga(id) * faktor(kota, id)
	if not pakai_berita: return h
	for b: Dictionary in s.berita:
		var kena: Array = BERITA[b.jenis].kena
		if b.kota == kota and (id in kena or D.ITEMS[id].kind in kena): h *= BERITA[b.jenis].persen / 100.0
	return h

static func _kurva(st: float, tg: int) -> float: return clampf(pow(st / tg, -0.6), 0.4, 2.5)

## Batas dari toko lama yang stoknya tak terbatas: barangnya sendiri, atau bahan resepnya bila lebih murah.
static func _batas_jual(id: String) -> float:
	var b: float = D.ITEMS[id].buy if D.ITEMS[id].buy > 0 else INF
	if D.RECIPES.has(id):
		var bahan := 0.0
		for k: String in D.RECIPES[id].need: bahan += D.ITEMS[k].buy * D.RECIPES[id].need[k] if D.ITEMS[k].buy > 0 else INF
		b = minf(b, bahan if bahan < INF else float(GS.harga_pesan(D.RECIPES[id].need)))      # kurir juga tak terbatas
	return 0.9 * b

## Harga umum satu buah untuk eceran dan pesanan. Stok yang menipis tidak menaikkannya, supaya memborong lalu mengecer di kota yang sama tetap rugi.
func umum(kota: String, id: String, pakai_berita := true) -> float:
	var h := _dasar(kota, id, pakai_berita)
	if _dijual(kota, id): return h * _kurva(maxi(stok(kota, id), target(kota, id)), target(kota, id))
	return h / faktor(kota, id) * JAUH if D.ITEMS[id].kind == "khas" and Wil.PROVINSI[Wil.provinsi(kota)].khas != id else h
func eceran(kota: String, id: String) -> float: return minf(ECERAN * umum(kota, id), _batas_jual(id))

func _menyamar() -> bool: return not Sekte.samar.topeng().is_empty()

## Bagian harga yang diterima penjual. Dengan topeng, orang tidak tahu harus ramah atau benci.
func _bagian_jual(kota: String) -> float:
	if Wil.PULAU.has(kota): return JUAL      # orang pulau tidak kenal faksi maupun topeng benua
	var p: String = Sekte.wilayah.pemilik(kota)
	var f: float = JUAL
	if p != "": f -= 0.02 * Sekte.wilayah.info(kota).pajak
	if p == "": pass
	elif p == "kita": f += 0.10
	elif not _menyamar(): f += Sekte.faksi.hubungan(p) / 1000.0 + (0.03 if Sekte.faksi.status(p) == "dagang" else 0.0)
	return clampf(f + Sekte.samar.efek("jual"), 0.5, JUAL_MAKS)

func _musuh(kota: String) -> bool:
	var p: String = Sekte.wilayah.pemilik(kota)
	return p != "" and p != "kita" and Sekte.faksi.status(p) == "perang"
func tertutup(kota: String) -> bool: return _musuh(kota) and not _menyamar()

## Harga total n buah; 0 = tidak bisa.
func harga_beli(kota: String, id: String, n := 1) -> int:
	if n < 1 or n > stok(kota, id): return 0
	var st := stok(kota, id)
	var tg := target(kota, id)
	var pulau := Wil.PULAU.has(kota)
	var dasar: float = (BELI + (0.0 if pulau else Sekte.samar.efek("beli"))) * _dasar(kota, id)
	var bawah := _batas_jual(id) if pulau else 1.1 * float(D.ITEMS[id].sell)      # kota mana pun membayar paling banyak batas ini
	var total := 0.0
	for i in n: total += maxf(dasar * _kurva(st - i - 0.5, tg), bawah)
	return ceili(total)

func harga_jual(kota: String, id: String, n := 1) -> int: return serap(kota, id, n).y

## Yang laku dari n buah bila pembeli hanya punya `dana`: (jumlah, harga total).
func serap(kota: String, id: String, n: int, dana := (1 << 60)) -> Vector2i:
	if n < 1 or n > N_MAKS or not _dijual(kota, id): return Vector2i.ZERO
	var st := stok(kota, id)
	var tg := target(kota, id)
	var dasar := _bagian_jual(kota) * _dasar(kota, id)
	var atas := _batas_jual(id)
	var total := 0.0
	for i in n:
		var h := minf(dasar * _kurva(st + i + 0.5, tg), atas)
		if floori(total + h) > dana: return Vector2i(i, floori(total))
		total += h
	return Vector2i(n, floori(total))

## Kota makin ramai pembeli besar seiring nama ketua sekte naik.
func _skala() -> float: return pow(1.05, maxi(0, GS.stage - 24))
func kas_penuh(kota: String) -> int:
	if not _kota_ada(kota): return 0
	if Wil.PULAU.has(kota): return KAS_PULAU
	return int(KAS_TK[Wil.tingkat(kota)] * (2.5 if Wil.punya(kota, "ibukota") else 1.0) * (1.0 + 0.05 * Sekte.wilayah.info(kota).kemajuan) * _skala())
func kas_kota(kota: String) -> int: return maxi(0, kas_penuh(kota) - s.belanja.get(kota, 0))

# ---------- Beli dan jual ----------
## Ke gudang = dibayar kas sekte; selain itu uang dan tas pemain.
func beli(kota: String, id: String, n: int, ke_gudang := false) -> bool:
	if n < 1 or not _dijual(kota, id): return false
	if tertutup(kota): return _tolak("Pedagang di sini dilarang melayani sektemu")
	if n > stok(kota, id): return _tolak("Stoknya tinggal %d" % stok(kota, id))
	var h := harga_beli(kota, id, n)
	if ke_gudang:
		if Sekte.kas.ruang() < n: return _tolak("Gudang sekte penuh")
		if not Sekte.kas.bayar(h, "dagang"): return _tolak("Kas sekte tidak cukup")
		Sekte.kas.simpan_barang(id, n)
	else:
		if not GS.take_item("stone", h): return _tolak("Spirit stone tidak cukup")
		GS.add_item(id, n)
	_ubah_stok(kota, id, -n)
	tambah_modal(id, n, h)
	Sekte.lapak.catat(kota)
	Sekte.kas.berubah()
	return true

func jual(kota: String, id: String, n: int, dari_gudang := false) -> bool:
	if n < 1 or n > N_MAKS or not _dijual(kota, id): return false
	if tertutup(kota): return _tolak("Pedagang di sini dilarang melayani sektemu")
	var h := harga_jual(kota, id, n)
	if h < 1: return _tolak("Terlalu murah kalau dijual sedikit-sedikit")
	if GS.kunci.has(id): return _tolak(GS.tolak_jual(id))
	if h > kas_kota(kota): return _tolak("Uang pedagang di sini tinggal %d hari ini" % kas_kota(kota))
	if dari_gudang:
		if not Sekte.kas.ambil_barang(id, n): return _tolak("Barangnya tidak ada di gudang")
		Sekte.kas.masuk(h, "dagang")
	else:
		if not GS.take_item(id, n): return _tolak("Barangnya tidak ada")
		GS.add_item("stone", h)
	_terjual(kota, id, n, h, "pasar")
	Sekte.lapak.catat(kota)
	return true

func _terjual(kota: String, id: String, n: int, h: int, jalur: String) -> void:
	_ubah_stok(kota, id, n)
	s.belanja[kota] = s.belanja.get(kota, 0) + h
	catat_laba(id, n, h, kota, jalur)
	Sekte.kas.berubah()

## Harga beli rata-rata n buah; barang hasil sendiri tidak punya modal.
func modal(id: String, n: int) -> int:
	var m: Array = s.modal.get(id, [0, 0])
	return ceili(float(m[1]) * mini(n, m[0]) / m[0]) if m[0] > 0 else 0
func tambah_modal(id: String, n: int, h: int) -> void:
	var m: Array = s.modal.get(id, [0, 0])
	s.modal[id] = [m[0] + n, m[1] + h]
func lepas_modal(id: String, n: int) -> int:
	var m: Array = s.modal.get(id, [0, 0])
	var pokok := modal(id, n)
	if n >= m[0]: s.modal.erase(id)
	else: s.modal[id] = [m[0] - n, m[1] - pokok]
	return pokok
## Laba dagang seumur hidup: hasil jual dikurangi harga beli rata-rata. Jual rugi tidak menguranginya supaya misi tidak mundur. -> laba penjualan ini, boleh negatif
func catat_laba(id: String, n: int, h: int, kota: String, jalur: String) -> int:
	var laba := h - lepas_modal(id, n)
	s.laba += maxi(0, laba)
	Sekte.lapak.tulis_jual(kota, id, n, h, laba, jalur)
	return laba

# ---------- Berita ----------
func berita(kota: String) -> Array:
	return s.berita.filter(func(b: Dictionary) -> bool: return b.kota == kota).map(func(b: Dictionary) -> Dictionary:
		var t: Dictionary = BERITA[b.jenis]
		return {"jenis": b.jenis, "teks": t.teks % Wil.nama(kota), "persen": t.persen, "kena": t.kena, "sampai": b.sampai})

func _berita_baru(hari: int) -> void:
	s.berita = s.berita.filter(func(b: Dictionary) -> bool: return b.sampai >= hari)
	if not Sekte.aktif(): return
	if Sekte.rng.randf() >= PELUANG_BERITA: return
	var bebas := Wil.W.keys().filter(func(w: String) -> bool: return Wil.kota(w) and berita(w).is_empty())
	if bebas.is_empty(): return
	var kota: String = bebas[Sekte.rng.randi() % bebas.size()]
	var jenis: String = BERITA.keys()[Sekte.rng.randi() % BERITA.size()]
	s.berita.append({"kota": kota, "jenis": jenis, "sampai": hari + Sekte.rng.randi_range(3, 5)})
	# kabar dari kota jauh baru terdengar kalau ada Tea House
	if Wil.jarak(kota, Wil.RUMAH) <= 2 + 2 * roundi(Sekte.bangunan.efek("kabar")): Sekte.kabar(berita(kota)[0].teks, "dagang")

# ---------- Kios sekte ----------
static func wajar(id: String) -> float: return Barang.harga(id) * faktor(Wil.RUMAH, id)
func _kios_buka() -> int: return roundi(Sekte.bangunan.efek("kios"))

## Kios yang tutup karena Market Street rusak atau kurang petugas tetap tercantum selama masih ada barangnya.
func kios() -> Array:
	var buka := _kios_buka()
	var n := buka
	for no: String in s.kios: n = maxi(n, int(no))
	return range(1, n + 1).map(func(no: int) -> Dictionary:
		var k: Dictionary = s.kios.get(str(no), {"barang": "", "harga": 0, "sisa": 0, "laku": 0})
		return {"no": no, "barang": k.barang, "harga": k.harga, "sisa": k.sisa, "laku": k.laku, "buka": no <= buka})

## Barang diambil dari gudang; isi lama kembali ke gudang. id "" = kosongkan.
func atur_kios(no: int, id: String, n: int, harga: int) -> bool:
	var lama: Dictionary = s.kios.get(str(no), {"barang": "", "harga": 0, "sisa": 0, "laku": 0})
	if id == "":
		if lama.sisa == 0: return s.kios.erase(str(no))
		if Sekte.kas.ruang() < lama.sisa: return _tolak("Gudang sekte penuh")
		Sekte.kas.simpan_barang(lama.barang, lama.sisa)
		s.kios.erase(str(no))
		return true
	if no < 1 or no > _kios_buka(): return _tolak("Kios itu belum ada")
	if n < 1 or n > N_MAKS or harga < 1 or harga > Sekte.kas.MAKS or not Barang.dagang(id): return false
	if harga > _batas_jual(id): return _tolak("Segitu orang lebih pilih beli di toko Boss Qian")
	var ambil: int = n - (lama.sisa if lama.barang == id else 0)
	var kembali: int = maxi(0, -ambil) if lama.barang == id else lama.sisa
	if ambil > 0 and GS.kunci.has(id): return _tolak(GS.tolak_jual(id))
	if ambil > Sekte.kas.gudang(id): return _tolak("Barang di gudang tidak cukup")
	if kembali > Sekte.kas.ruang() + maxi(0, ambil): return _tolak("Gudang sekte penuh")
	if ambil > 0: Sekte.kas.ambil_barang(id, ambil)
	if kembali > 0: Sekte.kas.simpan_barang(lama.barang, kembali)
	s.kios[str(no)] = {"barang": id, "harga": harga, "sisa": n, "laku": 0}
	Sekte.kas.berubah()
	return true

## Rata-rata laku sehari bila pendatang membagi uangnya ke sekian kios yang ada isinya.
func _laku(id: String, harga: int, ramai: int) -> float:
	return Sekte.bangunan.efek("pendatang") * BELANJA * _skala() / ramai * clampf(0.8 * (KIOS_MAKS - harga / wajar(id)), 0.0, 1.0) / harga
func taksir_kios(no: int, id: String, harga: int) -> float:
	return Sekte.lapak.laku_jaga().get(no, 1.0) * _laku(id, harga, 1 + kios().filter(func(k: Dictionary) -> bool: return k.no != no and k.buka and k.sisa > 0).size())

func _kios_harian() -> void:
	var ramai := kios().filter(func(k: Dictionary) -> bool: return k.buka and k.sisa > 0)
	for k: Dictionary in s.kios.values(): k.laku = 0
	if ramai.is_empty(): return
	var jaga: Dictionary = Sekte.lapak.laku_jaga()
	var sisa: float = Sekte.lapak.sisa_rumah()      # yang sudah belanja langsung kepadamu tidak belanja dua kali
	for r: Dictionary in ramai:
		var k: Dictionary = s.kios[str(r.no)]
		var laku := _laku(k.barang, k.harga, ramai.size()) * sisa * float(jaga.get(r.no, 1.0))
		var n := mini(k.sisa, int(laku) + int(Sekte.rng.randf() < laku - floorf(laku)))
		k.laku = n
		if n == 0: continue
		k.sisa -= n
		Sekte.kas.masuk(n * k.harga, "dagang")
		catat_laba(k.barang, n, n * k.harga, Wil.RUMAH, "kios")
		if k.sisa == 0: Sekte.kabar("Kios %d: %s habis terjual." % [r.no, D.ITEMS[k.barang].name], "dagang")

# ---------- Karavan ----------
func karavan() -> Array: return s.karavan.duplicate(true)
func karavan_maks() -> int: return roundi(Sekte.bangunan.efek("karavan"))      # dibulatkan: goresan kecil di dermaga jangan menghentikan semua karavan

func _bahaya(daerah: String) -> float:
	var p: String = Sekte.wilayah.pemilik(daerah)
	if p == "kita": return 0.002
	if p == "": return 0.007 * Wil.tingkat(daerah)
	match Sekte.faksi.status(p):
		"perang": return 0.18
		"sekutu", "bawahan", "lebur", "dagang": return 0.004
	return 0.012 - 0.0001 * Sekte.faksi.hubungan(p)

## Jalan teraman dari rumah: [daerah yang dilewati, sampai tujuan]. Tiap langkah punya biaya tetap supaya tidak memutar terlalu jauh.
func _jalan(tujuan: String) -> Array[String]:
	var bahaya := {}
	for w: String in Wil.W: bahaya[w] = 0.03 + _bahaya(w)
	var jarak := {Wil.RUMAH: 0.0}
	var asal := {}
	var antre: Array = [Wil.RUMAH]
	while not antre.is_empty():
		var w: String = antre.pop_front()
		for t in Wil.tetangga(w):
			var j: float = jarak[w] + bahaya[t]
			if j < jarak.get(t, INF) - 1e-9:
				jarak[t] = j
				asal[t] = w
				antre.append(t)
	var out: Array[String] = []
	while tujuan != Wil.RUMAH:
		out.push_front(tujuan)
		tujuan = asal[tujuan]
	return out

## JSON mengurutkan kunci saat disimpan; urutan yang berpengaruh pada hasil harus sama sebelum dan sesudah dimuat.
static func _urut(d: Dictionary) -> Array:
	var k := d.keys()
	k.sort()
	return k

func _risiko(jalan: Array[String], regu: Array) -> float:
	var selamat := 0.98
	var tk := 1
	for w in jalan:
		selamat *= 1.0 - _bahaya(w)
		tk = maxi(tk, Wil.tingkat(w))
	var jaga := 0.0
	for no: int in regu: jaga += Sekte.murid.daya(no)
	return clampf((1.0 - selamat) * (1.0 - jaga / (jaga + Ranah.daya(Wil.TK_LV[tk]))), 0.01, 0.9)

## {untung, risiko 0..1, hari pulang pergi, hasil, biaya, laku (jumlah barang), why}. untung = hasil - ongkos - nilai di rumah dari barang yang laku; yang tidak laku dibawa pulang.
func perkiraan(tujuan: String, muatan: Dictionary, regu := []) -> Dictionary:
	var out := {"untung": 0, "risiko": 1.0, "hari": 0, "hasil": 0, "biaya": 0, "laku": 0, "why": ""}
	var jumlah := 0
	if Wil.PULAU.has(tujuan): out.why = "Karavan ini jalan darat. Ke pulau lewat halaman Morning Dew"
	elif not _kota_ada(tujuan) or muatan.is_empty(): out.why = "Pilih kota dan muatannya dulu"
	elif tertutup_karavan(tujuan): out.why = "%s menutup gerbang untuk sektemu" % Wil.nama(tujuan)
	else:
		for id: Variant in muatan:
			if not id is String or not muatan[id] is int or muatan[id] < 1 or muatan[id] > MUATAN: out.why = "Muatannya tidak masuk akal"
			elif not _dijual(tujuan, id) and not Sekte.lapak.dipesan(tujuan, id): out.why = "Kota itu tidak membeli barang ini"
			elif GS.kunci.has(id): out.why = GS.tolak_jual(id)
			else: jumlah += muatan[id]
			if out.why != "": break
		if out.why == "" and jumlah > MUATAN: out.why = "Satu karavan paling banyak membawa %d barang" % MUATAN
	if out.why != "": return out
	var jalan := _jalan(tujuan)
	out.risiko = _risiko(jalan, regu)
	out.hari = 2 * ceili(float(jalan.size()) / LANGKAH)
	var nilai := 0.0
	var terjual := 0.0
	var dana := kas_kota(tujuan)
	var sisa := muatan.duplicate()
	out.hasil = Sekte.lapak.antar_muatan(tujuan, sisa, false)
	for id: String in _urut(muatan):
		nilai += wajar(id) * muatan[id]
		var dipesan: int = muatan[id] - sisa.get(id, 0)
		out.laku += dipesan
		terjual += wajar(id) * dipesan
		var laku := serap(tujuan, id, sisa.get(id, 0), dana)
		dana -= laku.y
		out.hasil += laku.y
		out.laku += laku.x
		terjual += wajar(id) * laku.x
	out.biaya = ceili(20.0 + 10.0 * jalan.size() + 0.02 * nilai)
	out.untung = out.hasil - out.biaya - ceili(terjual)
	return out

## Karavan membawa panji sekte, jadi topeng pemain tidak menolong.
func tertutup_karavan(kota: String) -> bool: return _musuh(kota)

func kirim_karavan(tujuan: String, muatan: Dictionary, regu: Array) -> Dictionary:
	var kira := perkiraan(tujuan, muatan)
	var why: String = kira.why
	if why == "" and s.karavan.size() >= karavan_maks(): why = "Cloud Dock belum ada petugasnya, atau rusak. Tugaskan murid di sana dulu" if karavan_maks() == 0 and Sekte.bangunan.lv("dermaga") > 0 else "Belum ada karavan yang bebas. Cloud Dock dan Spirit Beast Stable menambah jumlahnya"
	if why == "":
		for id: String in muatan: if Sekte.kas.gudang(id) < muatan[id]: why = "%s di gudang tidak cukup" % D.ITEMS[id].name
	if why == "" and Sekte.kas.isi() < kira.biaya: why = "Ongkos jalannya %d, kas sekte tidak cukup" % kira.biaya
	var no: int = s.no + 1
	var ikut := []
	if why == "":
		for m: Variant in regu:
			if not m is int or m in ikut: why = "Pengawalnya tidak sah"
			else:
				var t: Dictionary = Sekte.murid.beri_tugas(m, "karavan:%d" % no)
				if t.ok: ikut.append(m)
				else: why = t.why
			if why != "": break
	if why != "":
		_bebaskan({"no": no, "murid": ikut})
		return {"ok": false, "why": why}
	s.no = no
	Sekte.kas.bayar(kira.biaya, "karavan")
	for id: String in muatan: Sekte.kas.ambil_barang(id, muatan[id])
	var jauh: int = kira.hari / 2
	s.karavan.append({"no": no, "tujuan": tujuan, "muatan": muatan.duplicate(), "murid": ikut, "tiba": Sekte.hari + jauh, "pulang": Sekte.hari + 2 * jauh, "uang": 0, "sampai": false, "tunggu": false})
	return {"ok": true, "why": ""}

func _bebaskan(k: Dictionary) -> void:
	for m: int in k.murid:
		if Sekte.murid.satu(m).get("tugas", "") == "karavan:%d" % k.no: Sekte.murid.beri_tugas(m, "")

func _karavan_harian(hari: int) -> void:
	for k: Dictionary in s.karavan:
		if not k.sampai and hari >= k.tiba: _tiba(k)
		if k.sampai and hari >= k.pulang: _pulang(k)
	s.karavan = s.karavan.filter(func(k: Dictionary) -> bool: return not k.has("usai"))

func _tiba(k: Dictionary) -> void:
	k.sampai = true
	var kota := Wil.nama(k.tujuan)
	k.murid = k.murid.filter(func(m: int) -> bool: return not Sekte.murid.satu(m).is_empty())
	# risiko dihitung saat tiba: perang yang pecah di tengah jalan ikut terasa
	if Sekte.rng.randf() < _risiko(_jalan(k.tujuan), k.murid):
		var bagian := Sekte.rng.randf_range(0.4, 1.0)
		for id: String in k.muatan.keys():
			k.muatan[id] -= ceili(k.muatan[id] * bagian)
			if k.muatan[id] <= 0: k.muatan.erase(id)
		Sekte.kabar("Karavan ke %s dirampok di jalan. %s" % [kota, "Semua muatannya hilang." if k.muatan.is_empty() else "Sebagian muatannya hilang."], "buruk", true)
		_celaka(k, kota)
	if k.muatan.is_empty(): return
	s.sampai += 1
	if tertutup_karavan(k.tujuan):
		Sekte.kabar("%s menutup gerbang. Karavan pulang membawa muatannya lagi." % kota, "dagang")
		return
	k.uang += Sekte.lapak.antar_muatan(k.tujuan, k.muatan, true)
	for id: String in _urut(k.muatan):
		var laku := serap(k.tujuan, id, k.muatan[id], kas_kota(k.tujuan))
		if laku.y < 1: continue
		_terjual(k.tujuan, id, laku.x, laku.y, "karavan")
		k.uang += laku.y
		k.muatan[id] -= laku.x
		if k.muatan[id] == 0: k.muatan.erase(id)

func _celaka(k: Dictionary, kota: String) -> void:
	for no: int in k.murid.duplicate():
		var u := Sekte.rng.randf()
		if u < 0.05 * (1.0 - clampf(Sekte.bangunan.efek("selamat"), 0.0, 0.9)) and Sekte.murid.satu(no).tokoh == "":
			k.murid.erase(no)
			Sekte.murid.gugur(no, "Gugur menjaga karavan ke %s" % kota)
		elif u < 0.4:
			Sekte.murid.lukai(no, Sekte.rng.randi_range(2, 5), "menjaga karavan ke %s" % kota)

func _pulang(k: Dictionary) -> void:
	if k.uang > 0:
		Sekte.kas.masuk(k.uang, "karavan")
		Sekte.kabar("Karavan dari %s pulang membawa %d spirit stone." % [Wil.nama(k.tujuan), k.uang], "dagang")
		k.uang = 0
	_bebaskan(k)
	k.murid = []
	for id: String in k.muatan.keys():
		var n := mini(k.muatan[id], Sekte.kas.ruang())
		if n > 0: Sekte.kas.simpan_barang(id, n)
		k.muatan[id] -= n
		if k.muatan[id] == 0: k.muatan.erase(id)
	if k.muatan.is_empty(): k.usai = true
	elif not k.tunggu:
		k.tunggu = true
		Sekte.kabar("Gudang penuh. Karavan dari %s menunggu di gerbang." % Wil.nama(k.tujuan), "buruk")

# ---------- Modul ----------
func harian(hari: int) -> void:
	s.belanja = {}
	for kota: String in s.stok:
		var wajar_n := _tabel(kota)
		var isi: Dictionary = s.stok[kota]
		for id: String in isi.keys():
			var beda: int = wajar_n[id] - isi[id]
			isi[id] += signi(beda) * ceili(absi(beda) * PULIH)
			if isi[id] == wajar_n[id]: isi.erase(id)
	_berita_baru(hari)
	_kios_harian()
	_karavan_harian(hari)

func hitung(apa: String) -> int:
	match apa:
		"untung": return s.laba
		"karavan": return s.sampai
	return -1

func periksa() -> Array[String]:
	var out: Array[String] = []
	for kota: String in s.stok:
		for id: String in s.stok[kota]:
			if not _dijual(kota, id) or not s.stok[kota][id] is int or s.stok[kota][id] < 0: out.append("stok %s di %s: %s" % [id, kota, s.stok[kota][id]])
	for kota: String in s.belanja: if not s.belanja[kota] is int or s.belanja[kota] < 0: out.append("belanja %s: %s" % [kota, s.belanja[kota]])
	for no: String in s.kios:
		var k: Dictionary = s.kios[no]
		if not Barang.dagang(k.barang) or not k.sisa is int or k.sisa < 0 or k.harga < 1: out.append("kios %s: %s" % [no, k])
	for k: Dictionary in s.karavan:
		if not _kota_ada(k.tujuan) or k.uang < 0 or k.muatan.values().any(func(n: Variant) -> bool: return not n is int or n < 1): out.append("karavan %s" % k)
	for id: String in s.modal: if s.modal[id][0] < 1 or s.modal[id][1] < 0: out.append("modal %s: %s" % [id, s.modal[id]])
	if s.laba < 0 or s.sampai < 0: out.append("laba %s, karavan sampai %s" % [s.laba, s.sampai])
	return out
