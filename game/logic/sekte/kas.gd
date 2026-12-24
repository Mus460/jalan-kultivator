extends "res://logic/sekte/modul.gd"
## Uang dan gudang sekte. Semua uang sekte lewat masuk() dan bayar() supaya laporan dan periksa() selalu cocok.
const D := preload("res://logic/data.gd")
const Bgn := preload("res://logic/sekte/data/bangunan.gd")
const Wil := D.Wil
const SEBAB := ["hasil", "dagang", "pajak", "upeti", "misi", "karavan", "gaji", "pangan", "bangun", "rawat", "perang", "hadiah", "cerita", "setor", "tarik", "curi"]
const MAKS := 1_000_000_000_000      # jauh di bawah batas angka bulat JSON
const GUDANG_DASAR := 200            # tumpukan di teras sebelum ada Storehouse
const HARI_LAPORAN := 24
const BERAS_KURANG := 5              # hari; di bawah ini Old Gu belanja sampai cukup BERAS_SAMPAI hari
const BERAS_SAMPAI := 8
const BERAS_JAUH := 3                # daerah dari rumah
const ONGKOS := 1.1                  # upah angkut di atas harga pasar
var _antre := false
var _asal := ""                      # daerah sebelum yang sekarang, untuk mengenali saat pulang
var _bahan := []

func _init() -> void:
	Bus.game_started.connect(_datang, CONNECT_DEFERRED)      # sesudah HUD membuang pesan lamanya
	Bus.bangunan_berubah.connect(_cek_kejar)

## auto = urusan yang dikerjakan Old Gu; kejar = {id, no, lv}: bangunan yang bahannya sedang dikumpulkan.
func baru() -> void:
	s = {"isi": 0, "gudang": {}, "catat": [], "total_masuk": 0, "total_keluar": 0, "auto": {"setor": false, "petugas": false, "beras": false, "batas": 200, "ket": ""}, "kejar": {}}
	_asal = ""

func siap() -> void: if s.kejar and not Bgn.B.has(s.kejar.id): s.kejar = {}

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

# ---------- Setor bahan ----------
## Semua bahan bangunan, bahan kerajinan, dan makanan murid; bahan bangunan di depan supaya dapat ruang lebih dulu.
func _semua_bahan() -> Array:
	if _bahan.is_empty():
		var out := {}
		for b: Array in Bgn.B.values(): out.merge(b[6])
		out.merge(Sekte.murid.PORSI)
		for r: Array in Sekte.bangunan.RESEP.values(): out.merge(r[1])
		for r: Dictionary in D.RECIPES.values(): out.merge(r.need)
		_bahan = out.keys().filter(func(id: String) -> bool: return _sah(id) and not D.ITEMS[id].kind in ["pil", "terobosan", "senjata", "jubah", "jimat"])
	return _bahan

## Yang tetap di tas: barang terkunci, yang diminta misi berjalan, dan bahan pil terobosan berikutnya (diracik dari tas).
func disisakan() -> Dictionary:
	var out := {}
	var misi: Array = [GS._q()]
	for id: String in GS.sampingan: if GS.sampingan[id] >= 0: misi.append(D.SIDE[id])
	for q: Dictionary in misi: if q.get("type") == "collect": out[q.what] = out.get(q.what, 0) + int(q.goal)
	for t: int in GS.MAJOR:
		if t <= GS.stage: continue
		var pil: String = GS.MAJOR[t][0]
		if GS.item_count(pil) < 1 and D.RECIPES.has(pil): for id: String in D.RECIPES[pil].need: out[id] = out.get(id, 0) + int(D.RECIPES[pil].need[id])
		break
	for id: String in GS.kunci: out[id] = GS.item_count(id)
	return out

func bahan_di_tas() -> Dictionary:
	var sisa := disisakan()
	var out := {}
	for id: String in _semua_bahan():
		var n: int = GS.item_count(id) - sisa.get(id, 0)
		if n > 0: out[id] = n
	return out

## Kenapa tidak ada yang bisa disetor; "" = ada.
func tolak_setor() -> String:
	if not Sekte.berdiri: return "Sektemu belum berdiri"
	if bahan_di_tas().is_empty(): return "Bahan di tas terkunci atau untuk misi" if _semua_bahan().any(func(id: String) -> bool: return GS.item_count(id) > 0) else "Tidak ada bahan di tas"
	return "Gudang sekte penuh" if ruang() < 1 else ""

## -> {id: jumlah yang pindah}. Yang tidak muat tetap di tas.
func setor_bahan() -> Dictionary:
	var out := {}
	if tolak_setor() != "": return out
	var tas := bahan_di_tas()
	for id: String in tas:
		var n := mini(tas[id], ruang())
		if n > 0 and GS.take_item(id, n): out[id] = simpan_barang(id, n)
	Sekte.kabar("Disetor ke gudang: %s." % daftar_teks(out), "baik", true)
	return out

func daftar_teks(isi: Dictionary) -> String:
	var k := isi.keys().slice(0, 4).map(func(id: String) -> String: return "%d %s" % [isi[id], D.ITEMS[id].name])
	return ", ".join(k) + (", dan %d macam lagi" % (isi.size() - 4) if isi.size() > 4 else "")

func _datang() -> void:
	var dari := _asal
	_asal = World.peta
	if s.auto.setor and dari != "" and dari != Wil.RUMAH and World.peta == Wil.RUMAH and tolak_setor() == "": setor_bahan()

# ---------- Kejar bangunan ----------
## no = bangunan yang mau dinaikkan; -1 = bangun baru, dan yang bernomor mulai dari sekarang dianggap hasilnya.
func kejar(id: String, no := -1) -> void:
	var b: Dictionary = Sekte.bangunan.satu(no)
	s.kejar = {"id": id, "no": Sekte.bangunan.s.no if b.is_empty() else no, "lv": 1 if b.is_empty() else b.lv + 1}
	berubah()
func berhenti_kejar() -> void:
	s.kejar = {}
	berubah()
func mengejar(id: String, no := -1) -> bool: return not s.kejar.is_empty() and s.kejar.id == id and (s.kejar.lv == 1 if no < 0 else s.kejar.lv > 1 and s.kejar.no == no)

func _cek_kejar() -> void:
	if s.kejar.is_empty(): return
	var k: Dictionary = s.kejar
	var b: Dictionary = Sekte.bangunan.satu(k.no)
	var jadi: bool = Sekte.bangunan.daftar().any(func(x: Dictionary) -> bool: return x.id == k.id and x.no >= k.no) if k.lv == 1 else not b.is_empty() and (b.lv >= k.lv or b.sisa > 0 and not b.pindah)
	if not jadi and (k.lv == 1 or not b.is_empty()): return
	s.kejar = {}
	if jadi: Bus.toast.emit("%s sudah dikerjakan tukang. Daftar belanjanya selesai" % Bgn.B[k.id][0])

## {} = tidak mengejar apa pun. kurang = [{id, punya, perlu}]; why = penghalang selain bahan, "" = tinggal dibangun.
func sasaran() -> Dictionary:
	if s.kejar.is_empty(): return {}
	var k: Dictionary = s.kejar
	var baru_: bool = k.lv == 1
	var biaya := Bgn.biaya(k.id, k.lv)
	var kurang := []
	for id: String in biaya:
		var punya: int = s.isi if id == "stone" else gudang(id) + GS.item_count(id)
		if punya < biaya[id]: kurang.append({"id": id, "punya": punya, "perlu": biaya[id]})
	var why := ""
	if kurang.is_empty():
		var c: Dictionary = Sekte.bangunan.boleh(k.id) if baru_ else Sekte.bangunan.boleh_naik(k.no)
		why = c.why
	return {"id": k.id, "no": k.no, "arg": k.id if baru_ else k.no, "nama": Bgn.B[k.id][0] + ("" if baru_ else " tingkat %d" % k.lv), "kurang": kurang, "why": why}

func dijual_di_sini(id: String) -> bool:
	return Wil.ada(World.peta) and Wil.kota(World.peta) and id in Sekte.pasar.barang(World.peta) and Sekte.pasar.stok(World.peta, id) > 0 and not Sekte.pasar.tertutup(World.peta)

## Di mana mendapatkan barang ini, yang paling mudah di depan. Dipakai juga oleh keterangan barang di tas dan toko: jangan menyebut yang belum dibuka pemain.
func sumber(id: String) -> Array[String]:
	var out: Array[String] = []
	if id == "stone":
		if GS.stones > 0: out.append("Setor dari uangmu, ada %d" % GS.stones)
		return out + (["Jual barang di pasar kota"] as Array[String])
	var B: RefCounted = Sekte.bangunan
	if dijual_di_sini(id): out.append("Dijual di sini, %d sebuah" % Sekte.pasar.harga_beli(World.peta, id))
	var hasil: float = B.efek("hasil:" + id)
	if hasil > 0.0: out.append("%d sehari dari bangunanmu" % maxi(1, roundi(hasil)))
	var ingat: Array = Sekte.lapak.ingat_harga(id).filter(func(x: Dictionary) -> bool: return x.beli > 0 and x.kota != World.peta)
	ingat.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.beli < b.beli)
	if ingat: out.append("Beli di %s, %d sebuah" % [Wil.nama(ingat[0].kota), ingat[0].beli])
	if id in World.HARVEST.values(): out.append("Petik di alam" if id != "ore" else "Tambang bijih di alam")
	var musuh: Array = D.TEMPUR.keys().filter(func(m: String) -> bool: return D.TEMPUR[m].get("jatuh", {}).has(id) and D.ENEMIES.has(m))
	var kenal: Array = musuh.filter(func(m: String) -> bool: return GS.counts.has(m) or m in GS.buruan())
	var prov: Array = Wil.PROVINSI.values().filter(func(p: Dictionary) -> bool: return p.khas == id)
	if kenal: out.append("Kalahkan " + D.ENEMIES[kenal[0]].name)
	elif prov and Sekte.aktif(): out.append("Kalahkan siluman di " + prov[0].nama)
	elif musuh: out.append("Kalahkan siluman yang belum kamu kenal")
	elif id == "core": out.append("Kalahkan siluman")
	elif id == "scale": out.append("Kalahkan ular air")
	elif D.ITEMS[id].kind == "inti": out.append("Kalahkan siluman kuat di benua")
	if GS.recipe_open(id): out.append("Racik sendiri")
	if D.ITEMS[id].buy > 0: out.append("Toko Boss Qian, %d sebuah" % D.ITEMS[id].buy)
	if Sekte.aktif() and not ingat and not dijual_di_sini(id):
		var kota: Array = Sekte.lapak.KOTA.filter(func(k: String) -> bool: return k != World.peta and id in Sekte.pasar.barang(k))
		kota.sort_custom(func(a: String, b: String) -> bool: return a < b if Wil.jarak(a, Wil.RUMAH) == Wil.jarak(b, Wil.RUMAH) else Wil.jarak(a, Wil.RUMAH) < Wil.jarak(b, Wil.RUMAH))
		if kota: out.append("Coba pasar " + Wil.nama(kota[0]))
	if hasil <= 0.0 and Sekte.berdiri:
		for b: String in Bgn.B:
			if Bgn.B[b][10].has("hasil:" + id): out.append(("Tambah petugas di " if B.lv(b) > 0 else "Bangun ") + Bgn.B[b][0])
	if B.RESEP.has(id) and Sekte.berdiri: out.append("Pesan di " + Bgn.B[B.JALUR[B.RESEP[id][0]]][0])
	return out

# ---------- Urusan harian ----------
## Persediaan makan di gudang, dalam porsi.
func bekal() -> int:
	var n := 0
	for id: String in Sekte.murid.PORSI: n += gudang(id) * Sekte.murid.PORSI[id]
	return n

func atur(apa: String, nilai: Variant) -> void:
	s.auto[apa] = maxi(0, nilai) if apa == "batas" else nilai
	s.auto.ket = "" if apa in ["beras", "batas"] else s.auto.ket
	berubah()

## Harga pasar sungguhan ditambah upah angkut, stok kotanya ikut berkurang, dan tidak pernah di atas harga beli mendadak.
func _beli_beras() -> void:
	var butuh: Dictionary = Sekte.murid.biaya_harian()
	var porsi := int(butuh.porsi)
	if porsi < 1 or bekal() >= porsi * BERAS_KURANG: return
	var P: RefCounted = Sekte.pasar
	var kota := ""
	for k: String in Sekte.lapak.KOTA:
		if Wil.jarak(k, Wil.RUMAH) > BERAS_JAUH or P.tertutup_karavan(k) or P.stok(k, "beras") < 1: continue
		if kota == "" or P.harga_beli(k, "beras") < P.harga_beli(kota, "beras"): kota = k
	if kota == "": return _ket("Tidak ada kota dekat yang menjual beras.")
	var dana: int = mini(s.auto.batas, s.isi - int(butuh.gaji) - Sekte.bangunan.perawatan() - Sekte.perang.upah_harian())
	var n := 0
	var atas: int = mini(mini(porsi * BERAS_SAMPAI - bekal(), ruang()), P.stok(kota, "beras"))
	while n < atas:
		var c := (n + atas + 1) / 2
		if _ongkos_beras(kota, c) <= mini(dana, c * Sekte.murid.HARGA_PORSI): n = c
		else: atas = c - 1
	if n < 1:
		return _ket("Gudang penuh, beras tidak jadi dibeli." if ruang() < 1 else "Uang belanja beras tidak cukup sesudah gaji disisihkan." if dana < _ongkos_beras(kota, 1) else "Beras sedang mahal, jadi belum dibeli.")
	var h := _ongkos_beras(kota, n)
	if not bayar(h, "pangan"): return
	P._ubah_stok(kota, "beras", -n)
	P.tambah_modal("beras", n, h)
	simpan_barang("beras", n)
	s.auto.ket = ""
	_ket("Old Gu membeli %d %s dari %s seharga %d." % [n, D.ITEMS.beras.name, Wil.nama(kota), h])

func _ongkos_beras(kota: String, n: int) -> int: return ceili(Sekte.pasar.harga_beli(kota, "beras", n) * ONGKOS)
## Kabar yang sama tidak diulang tiap pagi.
func _ket(t: String) -> void:
	if s.auto.ket != t: Sekte.kabar(t, "dagang")
	s.auto.ket = t

# ---------- Modul ----------
func harian(_hari: int) -> void:
	_pangkas()
	if s.auto.petugas:
		var n: int = Sekte.murid.isi_otomatis()
		if n > 0: Sekte.kabar("Old Gu menugaskan %d murid ke bangunan yang kurang petugas." % n, "baik")
	if s.auto.beras: _beli_beras()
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
	if not s.auto.batas is int or s.auto.batas < 0: out.append("batas belanja %s" % s.auto.batas)
	for c: Dictionary in s.catat:
		for n: Variant in c.masuk.values() + c.keluar.values(): if not n is int or n < 1: out.append("laporan hari %s: %s" % [c.hari, n])
	return out
