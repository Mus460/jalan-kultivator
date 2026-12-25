extends "res://logic/sekte/urus/bidang.gd"
const Bgn := preload("res://logic/sekte/data/bangunan.gd")
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const NAMA := "Bendahara"
const IKON := "b_s_gudang"
const KET := "Menjaga simpanan kas, mengisi persediaan makan, dan memberi tahu sebelum uang sekte habis."
const KHUSUS := {}
const SETEL := [
	{"id": "cadangan", "n": "Simpanan aman", "t": "Uang untuk sekian hari gaji, makan, dan perawatan tidak boleh disentuh pengurus mana pun.", "j": "angka", "b": 5, "min": 1, "maks": 30, "l": 1},
	{"id": "sehari", "n": "Belanja sehari", "t": "Paling banyak sekian persen dari uang di atas simpanan aman.", "j": "angka", "b": 50, "min": 10, "maks": 100, "l": 10},
	{"id": "makan_min", "n": "Mulai beli beras", "t": "Beras dibeli kalau makanan di gudang cukup kurang dari sekian hari.", "j": "angka", "b": 4, "min": 1, "maks": 15, "l": 1},
	{"id": "makan_isi", "n": "Isi makanan sampai", "t": "Persediaan yang dikejar, dalam hari. Makanan sebanyak ini juga tidak dijual bidang lain. Paling banyak setengah gudang.", "j": "angka", "b": 10, "min": 2, "maks": 30, "l": 1},
	{"id": "harga", "n": "Harga beras tertinggi", "t": "Dalam persen dari harga beli mendadak saat dapur kosong. Makin kecil makin hemat, tapi beras makin sering tidak dapat.", "j": "angka", "b": 100, "min": 60, "maks": 100, "l": 10},
	{"id": "waspada", "n": "Ingatkan kas habis", "t": "Kas dianggap seret kalau diperkirakan habis dalam sekian hari. 0 = tidak pernah.", "j": "angka", "b": 10, "min": 0, "maks": 24, "l": 1},
	{"id": "rem", "n": "Anggaran saat seret", "t": "Selama kas seret, bidang lain cuma boleh memakai sekian persen dari anggarannya.", "j": "angka", "b": 50, "min": 0, "maks": 100, "l": 25},
	{"id": "petani", "n": "Murid menganggur ke dapur", "t": "Mengisi petugas Spirit Rice Field, Carp Pond, dan Great Kitchen yang kosong supaya sekte tidak banyak membeli makan. Hanya selama Pelatih dimatikan, karena biasanya itu tugasnya.", "j": "pilih", "b": 2, "p": [[0, "Jangan"], [1, "Saat kas seret"], [2, "Kas seret atau makanan kurang"]]},
]
const RATA := 6                # hari terakhir yang dihitung
const DATA_MIN := 3            # belum sebanyak ini, perkiraannya menyesatkan
const LAMA := 9999
const ULANG := 6               # hari sebelum peringatan yang sama dikabarkan lagi
const SEKALI := ["setor", "tarik", "cerita", "bangun", "perang", "hadiah", "curi"]      # bukan pengeluaran rutin
const PANGAN := ["sawah", "kolam", "dapur"]
const AWAL := "Kas sekte kira-kira habis"
const SARAN := {
	"gaji": "Yang terbesar gaji. Kurangi murid atau prajurit, atau setor uang ke kas.",
	"pangan": "Yang terbesar makanan. Tambah Spirit Rice Field dan petugasnya.",
	"rawat": "Yang terbesar perawatan bangunan. Tunda membangun dan setor uang ke kas.",
}

static var _dekat := []        # kota yang bisa dicapai Old Gu; petanya tidak pernah berubah

func kerja() -> void:
	var kira := perkiraan()
	var seret: bool = kira.hari <= atur("waspada") and atur("waspada") > 0
	if seret:
		for b: String in P()._dana: if b != id: P()._dana[b] = P()._dana[b] * int(atur("rem")) / 100
	var porsi := int(Sekte.murid.biaya_harian().porsi)
	var batas := int(porsi * atur("makan_min"))
	var penuh := mini(porsi * maxi(atur("makan_min"), atur("makan_isi")), Sekte.kas.muat_gudang() / 2)
	_titip(penuh)
	var kurang: bool = Sekte.kas.bekal() < mini(batas, penuh)
	if atur("petani") > 0 and (seret or kurang and atur("petani") == 2): _isi_dapur(porsi)
	var sebab := _belanja(mini(batas, penuh) if seret else penuh) if kurang else ""
	if seret:
		var teks: String = "%s %d hari lagi. %s" % [AWAL, kira.hari, SARAN.get(kira.sebab, "Setor uang ke kas atau tambah pemasukan dari kios dan karavan.")]
		P().macet(id, teks)
		if not Sekte.log_kabar.any(func(k: Dictionary) -> bool: return k.hari > Sekte.hari - ULANG and k.t.begins_with(AWAL)): Sekte.kabar(teks, "buruk", true)
	elif sebab != "": P().macet(id, sebab)
	elif Sekte.kas.isi() < P().aman(): P().macet(id, "Kas masih di bawah simpanan aman, jadi semua bidang belum boleh belanja. Setor uang atau kecilkan Simpanan aman.")

## {hari: sampai kas habis menurut rata-rata harian, sebab: pengeluaran rutin terbesar}
func perkiraan() -> Dictionary:
	var hari: Array = Sekte.kas.laporan().filter(func(c: Dictionary) -> bool: return c.hari > Sekte.hari - RATA)
	if hari.is_empty() or Sekte.hari - int(hari[0].hari) + 1 < DATA_MIN: return {"hari": LAMA, "sebab": ""}
	var bersih := 0
	var keluar := {}
	for c: Dictionary in hari:
		for k: String in c.masuk: if not k in SEKALI: bersih += c.masuk[k]
		for k: String in c.keluar:
			if k in SEKALI: continue
			bersih -= c.keluar[k]
			keluar[k] = keluar.get(k, 0) + c.keluar[k]
	if bersih >= 0: return {"hari": LAMA, "sebab": ""}
	return {"hari": mini(LAMA, Sekte.kas.isi() * (Sekte.hari - int(hari[0].hari) + 1) / -bersih), "sebab": keluar.find_key(keluar.values().max())}

## Makanan yang ada dijaga dari bidang lain, kekurangannya diminta sebagai beras.
func _titip(porsi: int) -> void:
	var minta := {}
	for m: String in Sekte.murid.PORSI:
		minta[m] = mini(Sekte.kas.gudang(m), ceili(float(porsi) / Sekte.murid.PORSI[m]))
		porsi = maxi(0, porsi - minta[m] * Sekte.murid.PORSI[m])
	minta.beras += porsi
	for m: String in minta: P().minta(id, m, minta[m])

## Usulan sejenis yang menunggu atau baru ditolak; angkanya berubah tiap hari, jadi pengurus tidak mengenalinya sebagai usulan yang sama.
func _sudah(j: String, no := -1) -> bool:
	return (P().usulan() + P().s.tolak).any(func(u: Dictionary) -> bool: return u.b == id and u.aksi.j == j and u.aksi.get("no", -1) == no)

# ---------- beras ----------
func _harga(kota: String, n: int) -> int: return Sekte.kas._ongkos_beras(kota, n)
func _pas(kota: String, n: int) -> bool: return _harga(kota, n) <= mini(P().dana(id), n * Sekte.murid.HARGA_PORSI * int(atur("harga")) / 100)
## Membeli sampai persediaannya sekian porsi. -> kenapa tidak dapat, "" = beres atau menunggu persetujuan
func _belanja(sampai: int) -> String:
	if _sudah("beli"): return ""
	if _dekat.is_empty(): _dekat = Sekte.lapak.KOTA.filter(func(k: String) -> bool: return Wil.jarak(k, Wil.RUMAH) <= Sekte.kas.BERAS_JAUH)
	var kota := []
	for k: String in _dekat: if Sekte.pasar.stok(k, "beras") > 0 and not Sekte.pasar.tertutup_karavan(k): kota.append([Sekte.pasar.harga_beli(k, "beras"), k])
	if kota.is_empty(): return "Tidak ada kota dekat yang menjual beras. Tambah Spirit Rice Field atau bawa makanan sendiri."
	if Sekte.kas.ruang() < 1: return "Gudang penuh, jadi beras tidak bisa dibeli. Naikkan Storehouse atau jual isinya."
	kota.sort()
	var dapat := false
	for x: Array in kota:
		if P().sisa(id) < 1: break
		var mau: int = mini(mini(sampai - Sekte.kas.bekal(), Sekte.kas.ruang()), Sekte.pasar.stok(x[1], "beras"))
		if not _pas(x[1], clampi(P().dana(id) / Sekte.murid.HARGA_PORSI, 1, mini(mau, 32))): break      # harga cuma naik, dan kota berikutnya lebih mahal lagi
		var n := mau
		if not _pas(x[1], mau):      # per 1/32 bagian: menghitung harga ribuan beras itu lama
			var bawah := 0
			for i: int in [16, 8, 4, 2, 1]: if _pas(x[1], mau * (bawah + i) / 32): bawah += i
			n = mau * bawah / 32
		if n < 1: break
		var h := _harga(x[1], n)
		P().laksana(id, {"j": "beli", "kota": x[1], "n": n, "maks": h, "sampai": sampai}, "Membeli %d beras dari %s" % [n, Wil.nama(x[1])], h)
		dapat = true
		if _sudah("beli"): break
	if dapat: return ""
	if P().sisa(id) < 1: return ""
	return "Makanan menipis, tapi anggaran Bendahara tidak cukup untuk beras. Setor uang atau besarkan bagian anggarannya." if P().dana(id) < _harga(kota[0][1], 1) else "Makanan menipis, tapi beras sedang mahal. Naikkan Harga beras tertinggi atau tambah Spirit Rice Field."

# ---------- petugas pangan ----------
func _isi_dapur(porsi: int) -> void:
	if P().nilai("pelatih", "_tingkat") > 0: return      # dua pengurus memindahkan murid yang sama akan saling membatalkan
	var isi := {}      # "b:<no>" yang belum penuh -> petugasnya, termasuk yang sedang luka
	var tempat := []
	for b: Dictionary in Sekte.bangunan.daftar():
		if b.id in PANGAN and b.lv > 0 and Sekte.bangunan.petugas(b.no) < Sekte.bangunan.butuh_petugas(b.no):
			isi["b:%d" % b.no] = 0
			tempat.append([PANGAN.find(b.id), b.no])
	if tempat.is_empty(): return
	var hasil := 0.0
	for m: String in Sekte.murid.PORSI: hasil += Sekte.bangunan.efek("hasil:" + m) * Sekte.murid.PORSI[m]
	if hasil >= porsi: return
	var nganggur := []
	for m: Dictionary in Sekte.murid.semua():
		var t: String = m.tugas
		if t == "":
			if m.luka <= 0 and not P().khusus("pelatih", str(m.no)) in ["tetap", "latih"]: nganggur.append([m.bakat, m.no])
		elif isi.has(t): isi[t] += 1
	if nganggur.is_empty(): return
	tempat.sort()
	nganggur.sort()      # yang bakatnya kecil dulu, supaya yang berbakat tetap berlatih
	for x: Array in tempat:
		var n: int = mini(Sekte.bangunan.butuh_petugas(x[1]) - isi["b:%d" % x[1]], nganggur.size())
		if n < 1 or _sudah("petani", x[1]): continue
		if P().sisa(id) < 1: return
		var orang := nganggur.slice(0, n).map(func(y: Array) -> int: return y[1])
		nganggur = nganggur.slice(n)
		P().laksana(id, {"j": "petani", "no": x[1], "murid": orang}, "Menugaskan %d murid ke %s" % [n, Bgn.B[PANGAN[x[0]]][0]])

func boleh(aksi: Dictionary) -> Dictionary:
	var why := ""
	match aksi.j:
		"beli":
			if Sekte.kas.bekal() + aksi.n > aksi.sampai: why = "Makanan di gudang sudah cukup"
			elif Sekte.pasar.tertutup_karavan(aksi.kota): why = "%s menutup gerbang untuk sektemu" % Wil.nama(aksi.kota)
			elif Sekte.pasar.stok(aksi.kota, "beras") < aksi.n: why = "Beras di sana tinggal sedikit"
			elif Sekte.kas.ruang() < aksi.n: why = "Gudang sekte penuh"
			elif _harga(aksi.kota, aksi.n) > aksi.maks: why = "Harga berasnya sudah naik"
			elif Sekte.kas.isi() < aksi.maks: why = "Kas sekte tidak cukup"
		"petani":
			if Sekte.murid.kebutuhan(aksi.no) - Sekte.murid.petugas(aksi.no).size() < aksi.murid.size(): why = "Petugas di sana sudah cukup"
			for no: int in aksi.murid:
				var m: Dictionary = Sekte.murid.satu(no)
				if m.is_empty() or m.tugas != "" or m.luka > 0: why = "Ada murid yang sudah tidak menganggur"
		_: why = "Tidak dikenal"
	return {"ok": why == "", "why": why}

func lakukan(aksi: Dictionary) -> Dictionary:
	if aksi.j == "petani":
		for no: int in aksi.murid:
			var c: Dictionary = Sekte.murid.beri_tugas(no, "b:%d" % aksi.no, true)
			if not c.ok: return c
		Bus.sekte_berubah.emit()
		return {"ok": true, "why": ""}
	var angkut: int = _harga(aksi.kota, aksi.n) - Sekte.pasar.harga_beli(aksi.kota, "beras", aksi.n)
	if not Sekte.pasar.beli(aksi.kota, "beras", aksi.n, true): return {"ok": false, "why": "Berasnya tidak jadi dibeli"}
	Sekte.kas.bayar(angkut, "pangan")
	Sekte.pasar.tambah_modal("beras", 0, angkut)
	return {"ok": true, "why": ""}
