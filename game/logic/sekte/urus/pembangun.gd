extends "res://logic/sekte/urus/bidang.gd"
const NAMA := "Kepala Tukang"
const IKON := "b_s_aula"
const KET := "Membangun dan menaikkan bangunan dengan bahan di gudang. Tidak pernah membongkar."
const KHUSUS := {"n": "Perlakuan", "b": "biasa", "p": [["biasa", "Biasa"], ["dulukan", "Dulukan"], ["jangan", "Jangan disentuh"]]}
const SETEL := [
	{"id": "dulu", "n": "Yang didahulukan", "t": "Bangunan kelompok ini dikerjakan lebih awal, kira-kira empat tingkat di depan yang lain.", "j": "pilih", "b": "seimbang", "p": [["seimbang", "Seimbang"], ["produksi", "Pangan dan produksi"], ["murid", "Murid"], ["pertahanan", "Pertahanan"], ["dagang", "Dagang"]]},
	{"id": "aula", "n": "Main Hall dulu", "t": "Main Hall naik begitu bahannya ada. Asrama yang penuh, pasar, dan dermaga tetap lebih dulu, dan selama sekte rugi ia ditunda. Kalau dimatikan, ia menunggu bangunan lain mentok dulu.", "j": "ya", "b": true},
	{"id": "sisakan", "n": "Sisakan bahan Main Hall", "t": "Bahan dan uang untuk Main Hall berikutnya tidak dipakai bangunan lain, kecuali Storehouse atau penghasil bahan itu saat memang dibutuhkan.", "j": "ya", "b": true},
	{"id": "baru", "n": "Bangunan baru", "t": "Boleh mendirikan bangunan baru, atau cukup menaikkan yang sudah ada.", "j": "pilih", "b": 2, "p": [[0, "Tidak boleh"], [1, "Satu tiap jenis"], [2, "Sebanyak perlu"]]},
	{"id": "maks", "n": "Tingkat maksimum", "t": "Tidak ada bangunan yang dinaikkan melewati tingkat ini, termasuk Main Hall.", "j": "angka", "b": 10, "min": 1, "maks": 10, "l": 1},
	{"id": "sibuk", "n": "Pekerjaan sekaligus", "t": "Paling banyak sekian bangunan dikerjakan bersamaan, termasuk pekerjaan yang kamu mulai sendiri. Tetap dibatasi jumlah tukang.", "j": "angka", "b": 7, "min": 1, "maks": 7, "l": 1},
	{"id": "petugas", "n": "Tunggu petugas", "t": "Bangunan yang butuh petugas baru dikerjakan kalau ada murid menganggur untuk mengisinya.", "j": "ya", "b": true},
]
const D := preload("res://logic/sekte/data/bangunan.gd")
const Denah := preload("res://logic/sekte/data/denah.gd")
const Barang := preload("res://logic/sekte/data/barang.gd")
## Kelompok atau jenis yang dimaksud tiap pilihan "dulu".
const DULU := {"seimbang": [], "produksi": ["pangan", "produksi", "gudang"], "murid": ["latihan", "kehidupan", "asrama"], "pertahanan": ["pertahanan"], "dagang": ["dagang", "perbendaharaan"]}
const DASAR := ["asrama", "pasar", "dermaga"]      # sekte kecil butuh orang dan pemasukan sebelum Main Hall yang lebih tinggi
const HASIL := ["dagang", "pangan", "produksi"]      # selama rugi cuma kelompok ini yang ditambah
const RAMAI := 20
const RUSAK_MAKS := 0.3        # di atas ini boleh_naik menolak

static var HARGA := _harga()   # jenis -> [[harga total, biaya] tiap tingkat]; hanya-baca
static var _asal := {}         # barang -> jenis bangunan penghasilnya
static var _lahan := {}        # tingkat Main Hall -> {jenis: banyaknya petak denah di lahan itu}

static func _harga() -> Dictionary:
	var out := {}
	for t: String in D.B:
		out[t] = [[]]
		for i in range(1, D.B[t][3] + 1):
			var c := D.biaya(t, i)
			var harga := 0
			for b: String in c: harga += c[b] * (1 if b == "stone" else Barang.harga(b))
			out[t].append([harga, c])
	return out
static func _petak(aula: int) -> Dictionary:
	if not _lahan.has(aula):
		_lahan[aula] = {}
		for t: String in D.B: _lahan[aula][t] = Denah.slot(t).filter(func(p: Vector2i) -> bool: return Sekte.bangunan.butuh_aula(t, p) <= aula).size()
	return _lahan[aula]
static func _penghasil(barang: String) -> Array:
	if _asal.is_empty(): for t: String in D.B: for e: String in D.B[t][10]: if e.begins_with("hasil:"): _asal.get_or_add(e.substr(6), []).append(t)
	return _asal.get(barang, [])

func sasaran() -> Array:
	return D.B.keys().map(func(t: String) -> Dictionary:
		var lv: int = Sekte.bangunan.lv(t)
		return {"id": t, "nama": D.B[t][0], "ket": "Tingkat %d" % lv if lv > 0 else "Belum ada"})

func _jumlah(jenis: String) -> int: return Sekte.bangunan.daftar().filter(func(b: Dictionary) -> bool: return b.id == jenis).size()
static func _nama(jenis: String, ke: int) -> String: return D.B[jenis][0] + (" tingkat %d" % ke if ke > 1 else "")
static func _nama_barang(k: String) -> String: return "spirit stone" if k == "stone" else GS.D.ITEMS[k].name

## Kekurangan untuk biaya c kalau semua yang di `tahan` tetap utuh. ada = ingatan isi gudang dan anggaran yang bebas dipakai.
func _kurang(c: Dictionary, tahan: Array, ada: Dictionary) -> Dictionary:
	var out := {}
	for k: String in c:
		if k == "stone": continue
		if not ada.has(k): ada[k] = P().bebas(id, k)
		var n: int = c[k] - ada[k]
		for t: Dictionary in tahan: n += t.get(k, 0)
		if n > 0: out[k] = n
	if out: return out
	var uang: int = c.stone - ada.stone
	if uang <= 0:      # uang simpanan ditahan di kas, bukan di anggaran sehari
		var jaga := 0
		for t: Dictionary in tahan: jaga += t.get("stone", 0)
		if jaga > 0:
			if not ada.has("kas"): ada.kas = Sekte.kas.isi() - P().aman()
			uang = c.stone + jaga - ada.kas
	if uang > 0: out.stone = uang
	return out

static func _ada(c: Dictionary, gudang: Dictionary) -> bool:
	for k: String in c: if k != "stone" and c[k] > gudang.get(k, 0): return false
	return true

func kerja() -> void:
	var B: RefCounted = Sekte.bangunan
	var kas: RefCounted = Sekte.kas
	var aula: int = B.lv("aula")
	var maks: int = atur("maks")
	var baru: int = atur("baru")
	var dulu: Array = DULU[atur("dulu")]
	var tunggu: bool = atur("petugas")
	var kejar: Dictionary = kas.s.kejar
	if kejar and kejar.lv > D.B[kejar.id][3]: kejar = {}
	var pilihan := {}              # hanya yang diubah pemain
	for k: String in P().s.khusus: if k.begins_with(id + ":"): pilihan[k.get_slice(":", 1)] = P().s.khusus[k]

	# tiap jenis: berapa buah, jumlah tingkat yang butuh petugas, dan yang paling rendah di antara yang bisa dinaikkan
	var jumlah := {}
	var tingkat := {}
	var proses := {}
	var rendah := {}
	var calon := []                # [skor, harga, jenis, no (-1 = baru), ke, biaya]; terkecil dikerjakan dulu
	for b: Dictionary in B.daftar():
		var t: String = b.id
		var lv: int = b.lv
		jumlah[t] = jumlah.get(t, 0) + 1
		if b.sisa <= 0:
			if b.rusak <= RUSAK_MAKS and (lv < aula or t == "aula") and lv < D.B[t][3]:
				if kejar and kejar.lv > 1 and kejar.no == b.no: calon.append([-300, 0, t, b.no, lv + 1, HARGA[t][lv + 1][1]])
				elif not rendah.has(t) or rendah[t].lv > lv: rendah[t] = b
		elif not b.pindah:
			proses[t] = true
			lv += 1
		tingkat[t] = tingkat.get(t, 0) + lv
	var orang := 0                 # murid menganggur yang tersisa kalau semua bangunan terisi
	if tunggu:
		for m in Sekte.murid.semua(): if m.tugas == "" and m.luka <= 0: orang += 1
		for n: int in B._petugas().values(): orang += n
		for t: String in tingkat: orang -= D.B[t][8] * tingkat[t]

	# bahan yang tidak boleh diganggu: usulan yang menunggu, yang dikejar pemain, dan Main Hall berikutnya
	var ada := {}
	var menunggu := []
	var tahan := []
	for u: Dictionary in P().usulan():
		if u.b != id: continue
		menunggu.append(u.aksi)
		tahan.append(HARGA[u.aksi.id][u.aksi.ke if u.aksi.j == "naik" else 1][1])
	var incar: Dictionary = {} if kejar.is_empty() else HARGA[kejar.id][kejar.lv][1]
	if menunggu.any(func(a: Dictionary) -> bool: return _dikejar([0, 0, a.id, a.get("no", -1)], kejar)): incar = {}      # sudah dihitung lewat usulannya
	var buka: bool = not kejar.is_empty() and kejar.id != "aula" and (D.B[kejar.id][4] if kejar.lv == 1 else kejar.lv) > aula      # yang dikejar menunggu Main Hall
	# Main Hall mahal, tidak menghasilkan uang, dan mengundang musuh: baru didahulukan kalau sekte sudah untung atau kasnya sangat tebal
	var rugi: int = P()._rugi
	var seret: bool = kas.isi() < rugi * 192
	var kuat: bool = aula < 2 or aula >= D.B.aula[3] or kas.isi() - HARGA["aula"][aula + 1][1].stone > rugi * 192
	var simpan := {}
	if atur("sisakan") and kuat and rendah.has("aula") and aula < maks and pilihan.get("aula") != "jangan" and not menunggu.any(func(a: Dictionary) -> bool: return a.id == "aula"): simpan = HARGA["aula"][aula + 1][1]

	var pasar_: Dictionary = {} if jumlah.has("pasar") or aula < D.B.pasar[4] or baru == 0 or pilihan.get("pasar") == "jangan" else HARGA["pasar"][1][1]      # sekte tanpa pasar rugi tiap hari: modalnya disisihkan
	# saringan murah saja; yang memutuskan tetap boleh() milik modul bangunan
	var perlu := _mendesak(incar, simpan, jumlah, proses)
	var aula_dulu: bool = atur("aula") and kuat or buka or pilihan.get("aula") == "dulukan"
	var ada_dulu: bool = "dulukan" in pilihan.values()      # pilihan pemain menang atas DASAR
	var depan := []                # yang jelas belum terbayar hari ini cukup diwakili satu yang terdepan
	var celengan := 0              # uang yang sedang ditabung; bangunan lain cuma boleh memakai separuh jatah barunya
	if perlu.get("gudang", false) and rendah.has("gudang") and rendah.gudang.lv < aula and kas.ruang() * 10 < kas.muat_gudang():      # gudang penuh menghentikan karavan, jadi jatahnya digenapkan
		P()._dana[id] = maxi(P()._dana.get(id, 0), mini(HARGA["gudang"][rendah.gudang.lv + 1][1].stone, kas.isi() - P().aman()))
	var dana: int = P()._dana.get(id, 0)      # saringan saja; dana() menghitung ulang perawatan semua bangunan, dan laksana() tetap memeriksanya
	ada.stone = dana
	var gudang: Dictionary = kas.s.gudang
	var orang_kurang := false
	var tertahan := false
	var petak := _petak(aula)
	var bisa_naik := false
	var baru_: String = kejar.id if kejar and kejar.lv == 1 else ""
	for t: String in D.B:
		var d: Array = D.B[t]
		if d[4] > aula: continue
		var n: int = jumlah.get(t, 0)
		var lv: int = rendah[t].lv if rendah.has(t) else 99
		var mulai: bool = n < d[5] and (n == 0 or n < petak[t])
		if t == baru_ and mulai:
			calon.append([-300, 0, t, -1, n + 1, HARGA[t][1][1]])
			mulai = false
		# satu calon tiap jenis: menaikkan yang paling rendah, atau yang kembar kalau saudaranya sudah cukup tinggi
		mulai = mulai and (baru == 2 or baru == 1 and n == 0) and (lv >= maks or 2 * n < lv)
		if not mulai and lv >= maks or pilihan.get(t) == "jangan": continue
		if seret and t != "aula" and not (d[1] in HASIL or t in DASAR or perlu.has(t) or pilihan.get(t) == "dulukan"): tertahan = true; continue
		if tunggu and d[8] > 0 and d[8] > orang and not (t == "pasar" and pasar_): orang_kurang = true; continue
		var ke: int = n + 1 if mulai else lv + 1
		var c: Array = HARGA[t][1 if mulai else ke]
		var skor: int = 1 + 2 * n if mulai else ke
		if t == "aula": skor = -250 if buka else -200 if aula_dulu else 100
		else:
			if not mulai: bisa_naik = true
			if perlu.has(t): skor = -202 if t == "gudang" and (n == 0 or perlu[t] and seret) and not ada_dulu else -201 if t in DASAR and perlu[t] and not ada_dulu else skor - 3
			if dulu and (t in dulu or d[1] in dulu): skor -= 4
			if pilihan.get(t) == "dulukan": skor -= 100
			if c[1].stone > dana or not _ada(c[1], gudang):
				if depan.is_empty() or skor < depan[0] or skor == depan[0] and c[0] < depan[1]: depan = [skor, c[0], t, -1 if mulai else rendah[t].no, ke, c[1]]
				continue
		calon.append([skor, c[0], t, -1 if mulai else rendah[t].no, ke, c[1]])
	if not aula_dulu and (bisa_naik or not kuat): calon = calon.filter(func(x: Array) -> bool: return x[0] != 100)      # Main Hall menunggu yang lain
	if depan: calon.append(depan)
	calon.sort()

	var usul: bool = atur("_tingkat") == 1
	var slot: int = mini(B.tukang(), atur("sibuk")) - B.s.antre.size() - (menunggu.size() if usul else 0)
	var penuh := slot <= 0
	var maju := false
	var sebab := "%s menunggu Main Hall tingkat %d. Naikkan Main Hall dulu." % [_nama(kejar.id, kejar.lv), D.B[kejar.id][4] if kejar.lv == 1 else kejar.lv] if buka else ""
	var berikut := {}              # sasaran biasa pertama yang belum terbayar
	for x: Array in calon:
		if (slot <= 0 or P().sisa(id) <= 0) and berikut: break
		var c: Dictionary = x[5]
		var aksi := _aksi(x)
		if aksi in menunggu: continue
		var ini := _dikejar(x, kejar)
		var jaga := tahan.duplicate()
		if not ini:
			if not (x[2] == "aula" and buka): jaga.append(incar)
			if x[2] != "aula" and not perlu.get(x[2], false): jaga.append(simpan)
			if not x[2] in ["pasar", "gudang"]: jaga.append(pasar_)
			if tunggu and D.B[x[2]][8] > 0 and D.B[x[2]][8] > orang and not (x[2] == "pasar" and pasar_): continue
		var kurang := _kurang(c, jaga, ada)
		if kurang or slot <= 0 or P().sisa(id) <= 0:
			if kurang and sebab == "": sebab = _alasan(x, kurang)
			if kurang.keys() == ["stone"] and c.stone > ada.stone and celengan == 0 and slot > 0:
				celengan = (P().dana(id) + int(P().s.tabung.get(id, 0))) / 2
				P().tabung(id, c.stone)
				ada.stone = maxi(0, ada.stone - celengan)
			if berikut.is_empty() and not ini and not (x[2] == "aula" and simpan):
				berikut = c
				if pilihan.get(x[2]) == "dulukan": tahan.append(c)
			continue
		if not boleh(aksi).ok: continue
		var sisa: int = P().sisa(id)
		var teks := "Menaikkan %s ke tingkat %d" % [D.B[x[2]][0], x[4]] if x[3] >= 0 else "Membangun %s%s" % [D.B[x[2]][0], " ke-%d" % x[4] if x[4] > 1 else ""]
		if P().laksana(id, aksi, teks, c.stone, D.B[x[2]][1] == "agung"):
			slot -= 1
			ada = {"stone": maxi(0, P().dana(id) - celengan)}
		elif P().sisa(id) < sisa:
			if usul: slot -= 1
			tahan.append(c)
		else: continue
		maju = true
		orang -= D.B[x[2]][8]
		if ini: incar = {}
		if x[2] == "aula": simpan = {}
		if x[2] == "pasar": pasar_ = {}

	var total := {}
	for c: Dictionary in tahan + [incar, simpan, pasar_] + ([] if berikut in tahan else [berikut]): for k: String in c: if k != "stone": total[k] = total.get(k, 0) + c[k]
	for k: String in total: P().minta(id, k, total[k])
	if maju or penuh: return
	if sebab != "": P().macet(id, sebab)
	elif tertahan: P().macet(id, "Sekte masih rugi, jadi hanya bangunan penghasil yang dikerjakan: yang lain menambah biaya perawatan. Tambah pemasukan, atau pilih Dulukan di bangunannya.")
	elif orang_kurang: P().macet(id, "Murid petugasnya kurang. Terima murid baru, atau matikan Tunggu petugas.")
	elif calon.is_empty(): P().macet(id, "Semua bangunan sudah setinggi yang kamu bolehkan. Longgarkan pengaturan Kepala Tukang kalau mau lanjut.")

static func _dikejar(x: Array, kejar: Dictionary) -> bool:
	return not kejar.is_empty() and kejar.id == x[2] and (x[3] < 0 if kejar.lv == 1 else kejar.no == x[3])
static func _aksi(x: Array) -> Dictionary: return {"j": "naik", "id": x[2], "no": x[3], "ke": x[4]} if x[3] >= 0 else {"j": "bangun", "id": x[2], "ke": x[4]}

## Jenis yang sedang dibutuhkan sekte -> boleh memakai simpanan Main Hall atau tidak. Tanpa izin itu Main Hall bisa menunggu selamanya
## bahan yang tidak dihasilkan siapa pun atau tidak muat di gudang.
func _mendesak(incar: Dictionary, simpan: Dictionary, jumlah: Dictionary, proses: Dictionary) -> Dictionary:
	var kas: RefCounted = Sekte.kas
	var out := {}
	var isi := 0
	for c: Dictionary in [incar, simpan]:
		for k: String in c:
			if k == "stone": continue
			isi += c[k]
			if c[k] > P().bebas(id, k): for t: String in _penghasil(k): if not jumlah.has(t): out[t] = true
	if not jumlah.has("gudang"): out.gudang = true      # teras 200 barang penuh dalam seminggu, lalu bahan berikutnya terbuang
	if not proses.has("gudang") and (isi * 2 > kas.muat_gudang() or kas.ruang() * 10 < kas.muat_gudang()): out.gudang = true
	if not proses.has("asrama") and Sekte.murid.jumlah() >= Sekte.murid.tempat() - int(P().nilai("gerbang", "ranjang")): out.asrama = Sekte.murid.jumlah() < RAMAI
	for t: String in ["pasar", "dermaga"]: if not jumlah.has(t): out[t] = true      # tanpa keduanya sekte tidak punya pemasukan sendiri
	if not proses.has("sawah") and kas.bekal() < int(Sekte.murid.biaya_harian().porsi) * kas.BERAS_KURANG: out.sawah = out.get("sawah", false)
	return out

func _alasan(x: Array, kurang: Dictionary) -> String:
	var n := _nama(x[2], x[4] if x[3] >= 0 else 1)
	if kurang.has("stone"): return "Uang untuk %s masih kurang %d. Isi kas sekte atau besarkan bagian anggaran Kepala Tukang." % [n, kurang.stone]
	var k: String = kurang.keys()[0]
	return "%s masih kurang %d %s. Setor dari tasmu, atau izinkan Pedagang belanja bahan." % [n, kurang[k], _nama_barang(k)]

func boleh(aksi: Dictionary) -> Dictionary:
	var c: Dictionary
	var biaya: Dictionary
	match aksi.get("j"):
		"naik":
			if Sekte.bangunan.satu(aksi.no).get("lv", -1) + 1 != aksi.ke: return {"ok": false, "why": "Bangunannya sudah berubah"}
			c = Sekte.bangunan.boleh_naik(aksi.no)
			biaya = c.biaya
		"bangun":
			if not D.B.has(aksi.id) or _jumlah(aksi.id) + 1 != aksi.ke: return {"ok": false, "why": "Bangunannya sudah berubah"}
			c = Sekte.bangunan.boleh(aksi.id)
			biaya = HARGA[aksi.id][1][1]
		_: return super(aksi)
	if not c.ok: return {"ok": false, "why": c.why}
	for k: String in biaya:      # bayar_bahan melanjutkan ke tas pemain, jadi gudang harus cukup sendiri
		var ada: int = Sekte.kas.isi() - P().aman() if k == "stone" else P().bebas(id, k)
		if ada < biaya[k]: return {"ok": false, "why": "Yang boleh dipakai pengurus kurang %d %s" % [biaya[k] - ada, _nama_barang(k)]}
	return {"ok": true, "why": ""}

func lakukan(aksi: Dictionary) -> Dictionary:
	var jadi: bool = Sekte.bangunan.naik(aksi.no) if aksi.j == "naik" else Sekte.bangunan.bangun(aksi.id)
	return {"ok": jadi, "why": "" if jadi else "Tukangnya batal mulai"}
