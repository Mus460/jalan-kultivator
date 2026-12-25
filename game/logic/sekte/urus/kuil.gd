extends "res://logic/sekte/urus/bidang.gd"
const NAMA := "Penjaga Kuil"
const IKON := "b_s_kuil"
const KET := "Memanggil mukjizat saat memang berguna, dan menyimpan iman untuk masa genting."
const KHUSUS := {"n": "Tiap mukjizat", "b": "otomatis", "p": [["otomatis", "Saat perlu"], ["sering", "Sesering mungkin"], ["jangan", "Jangan pernah"]]}
const SETEL := [
	{"id": "sisa", "n": "Simpanan iman", "t": "Sekian persen dari iman penuh disimpan untuk keadaan genting.", "j": "angka", "b": 30, "min": 0, "maks": 70, "l": 10},
	{"id": "darurat", "n": "Simpanan dibuka", "t": "Genting: diserang, makanan habis, atau ada daerah yang hampir memberontak.", "j": "pilih", "b": "semua", "p": [["semua", "Setiap keadaan genting"], ["diserang", "Hanya saat diserang"], ["tidak", "Jangan, itu bagianku"]]},
	{"id": "dahulu", "n": "Yang didahulukan", "t": "Iman dikumpulkan untuk mukjizat ini dulu. Keadaan genting tetap paling depan.", "j": "pilih", "b": "otomatis", "p": [["otomatis", "Yang paling perlu"], ["rakyat", "Warga dan hasil bumi"], ["murid", "Murid"], ["jaga", "Penjagaan"], ["luar", "Sekte lain"]]},
	{"id": "resah", "n": "Redakan warga", "t": "Lonceng dibunyikan kalau keresahan salah satu daerahmu sampai sekian.", "j": "angka", "b": 40, "min": 10, "maks": 90, "l": 10},
	{"id": "luka", "n": "Sembuhkan murid", "t": "Dipakai kalau sekian persen muridmu terluka. Saat diserang, setengahnya sudah cukup.", "j": "angka", "b": 20, "min": 5, "maks": 100, "l": 5},
	{"id": "makan", "n": "Turunkan hujan", "t": "Dipakai kalau makanan di gudang cukup kurang dari sekian hari.", "j": "angka", "b": 5, "min": 1, "maks": 30, "l": 1},
	{"id": "setia", "n": "Datangi mimpi murid", "t": "Dipakai kalau rata-rata kesetiaan murid di bawah sekian.", "j": "angka", "b": 60, "min": 10, "maks": 90, "l": 5},
	{"id": "tujuan", "n": "Tanda untuk siapa", "t": "Sekte yang melihat tanda di langit daerahnya.", "j": "pilih", "b": "terburuk", "p": [["terburuk", "Yang paling membenci kita"], ["tetangga", "Tetangga yang paling membenci kita"], ["terbaik", "Yang paling dekat dengan kita"]]},
]
const GOLONGAN := {"hujan": "rakyat", "panen": "rakyat", "tenang": "rakyat", "sembuh": "murid", "mimpi": "murid", "takdir": "murid", "penjaga": "jaga", "tanda": "luar"}
const TANPA_BATAS := ["panen", "takdir", "penjaga", "tanda"]      # tidak punya ambang sendiri: jalan bila iman berlebih atau golongannya didahulukan
const LUANG := 100
const BUTUH := 200
const GENTING := 900
const DAHULU := 150
const PENUH := 80             # persen; di atas ini iman dipakai juga untuk yang sekadar berguna, supaya tidak terbuang

func sasaran() -> Array:
	if not Sekte.dewa.terbuka(): return []
	var M: Dictionary = Sekte.dewa.MUKJIZAT
	return M.keys().map(func(m: String) -> Dictionary: return {"id": m, "nama": M[m][0], "ket": M[m][1]})

func boleh(aksi: Dictionary) -> Dictionary: return Sekte.dewa.boleh(str(aksi.get("m", "")), str(aksi.get("w", "")))
func lakukan(aksi: Dictionary) -> Dictionary: return Sekte.dewa.lakukan(aksi.m, aksi.w)

func kerja() -> void:
	var dewa: RefCounted = Sekte.dewa
	if not dewa.terbuka():
		P().macet(id, "Belum ada yang bisa dikerjakan. " + ("Naik ke ranah Demigod dulu." if Sekte.bangunan.lv("kuil_dewa") > 0 else "Butuh ranah Demigod dan Temple of the Living God."))
		return
	var iman: int = dewa.iman()
	var maks: int = dewa.iman_maks()
	var lewati := {}
	for u: Dictionary in P().s.usul + P().s.tolak:
		if u.b != id: continue
		lewati[u.aksi.get("m", "")] = true
		if u.has("no"): iman -= dewa.MUKJIZAT[u.aksi.m][2]      # iman untuk usulan yang menunggu jangan dipakai dua kali
	var k := _keadaan()
	var buka: bool = atur("darurat") == "semua" or atur("darurat") == "diserang" and k.serang
	var simpan: int = maks * int(atur("sisa")) / 100
	var urut := []
	for m: String in dewa.MUKJIZAT:
		var mau: String = P().khusus(id, m)
		if mau == "jangan" or lewati.has(m) or dewa.s.siap.get(m, 0) > Sekte.hari: continue
		var n := _perlu(m, k)
		if n == 0: continue
		var dulu: bool = GOLONGAN.get(m) == atur("dahulu")
		urut.append([(n + (DAHULU if dulu else 0)) * 10 - urut.size(), m, n > LUANG or mau == "sering" or dulu and m in TANPA_BATAS, n == GENTING])
	urut.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var tahan := false
	var kurang := ""
	var jalan := not lewati.is_empty()
	for x: Array in urut:
		if P().sisa(id) <= 0: return
		if tahan and not x[3] or not x[2] and iman * 100 < maks * PENUH: continue
		var harga: int = dewa.MUKJIZAT[x[1]][2]
		var ada: int = iman - (0 if x[3] and buka else simpan)
		if harga > ada:
			if x[0] > BUTUH * 10 - 10 and kurang == "": kurang = "Iman untuk %s kurang %d lagi. Tunggu, atau kecilkan simpanan iman." % [dewa.MUKJIZAT[x[1]][0], harga - ada]
			tahan = tahan or x[0] > (LUANG + DAHULU) * 10 - 10      # genting atau yang didahulukan: yang lain mengalah dulu
			continue
		var aksi := {"m": x[1], "w": _daerah(x[1], k)}
		if not boleh(aksi).ok: continue
		P().laksana(id, aksi, "Memanggil %s%s, memakai %d iman" % [dewa.MUKJIZAT[x[1]][0], " di " + Sekte.Wil.nama(aksi.w) if aksi.w != "" else "", harga])
		iman -= harga
		jalan = true
	if kurang != "": P().macet(id, kurang)
	elif not jalan and iman + dewa.iman_harian() >= maks: P().macet(id, "Iman sudah penuh, tapi belum ada mukjizat yang berguna. Izinkan lebih banyak mukjizat atau naikkan Temple of the Living God.")

func _keadaan() -> Dictionary:
	var k := {"serang": false, "rumah": -1, "luka": 0, "orang": Sekte.murid.jumlah(), "setia": 100.0, "resah": 0.0, "cari": P().dicari()}
	for a: Dictionary in Sekte.perang.ancaman():
		k.serang = true
		if a.id == Sekte.Wil.RUMAH: k.rumah = a.no
	var setia := 0.0
	var luka := 0
	for m: Dictionary in Sekte.murid.semua():
		setia += m.setia
		if m.luka > 0: luka += 1
	k.luka = luka
	if k.orang > 0: k.setia = setia / k.orang
	for w: String in Sekte.wilayah.milik("kita"): if w != Sekte.Wil.RUMAH: k.resah = maxf(k.resah, Sekte.wilayah.s.w[w].resah)
	return k

## 0 = tidak ada gunanya sekarang.
func _perlu(m: String, k: Dictionary) -> int:
	match m:
		"hujan":
			var porsi: int = Sekte.murid.biaya_harian().porsi
			var bekal: int = Sekte.kas.bekal()
			if bekal < porsi: return GENTING
			if bekal < porsi * int(atur("makan")) or k.cari.has("beras"): return BUTUH
			return LUANG if Sekte.kas.ruang() * 4 >= Sekte.kas.muat_gudang() else 0
		"panen":
			if Sekte.kas.ruang() < 3: return 0
			return BUTUH if k.cari.has(_khas(_daerah(m, k))) else LUANG
		"tenang":
			if k.resah < 10.0: return 0
			return GENTING if k.resah >= Sekte.wilayah.RESAH_BERONTAK - 10.0 else BUTUH if k.resah >= atur("resah") else LUANG
		"sembuh":
			if k.luka == 0: return 0
			if k.serang and k.luka * 200 >= k.orang * int(atur("luka")): return GENTING
			return BUTUH if k.luka * 100 >= k.orang * int(atur("luka")) else LUANG
		"mimpi": return 0 if k.setia > 95.0 else BUTUH if k.setia < atur("setia") else LUANG
		"penjaga":
			# prajurit baru berkumpul di rumah, jadi hanya menolong kalau rumah yang diserang; selain itu harus ada ranjang dan uang upahnya
			if k.rumah >= 0 and Sekte.perang.ramalan(k.rumah) < 0.9: return GENTING
			return LUANG if Sekte.perang.prajurit() + 40 <= Sekte.perang.kapasitas() and Sekte.kas.isi() >= P().aman() else 0
		"takdir": return LUANG if Sekte.murid.boleh_terima().ok and Sekte.murid.calon().size() < Sekte.murid.GERBANG_MAKS else 0
	return LUANG

func _khas(w: String) -> String: return Sekte.Wil.PROVINSI[Sekte.Wil.provinsi(w)].khas

func _daerah(m: String, k: Dictionary) -> String:
	var out := ""
	var baik := -INF
	match m:
		"hujan": for w: String in Sekte.wilayah.milik("kita"):
			if Sekte.Wil.tingkat(w) > baik:
				baik = Sekte.Wil.tingkat(w)
				out = w
		# bahan yang sedang dicari bidang lain, lalu yang paling sedikit di gudang
		"panen": for w: String in Sekte.wilayah.milik("kita"):
			var n: float = k.cari.get(_khas(w), 0) * 1000.0 - Sekte.kas.gudang(_khas(w))
			if n > baik:
				baik = n
				out = w
		"tanda": return _tanda()
	return out

func _tanda() -> String:
	var mau: String = atur("tujuan")
	var dekat := {}
	if mau == "tetangga": for w: String in Sekte.wilayah.milik("kita"): for t: String in Sekte.Wil.tetangga(w): dekat[Sekte.wilayah.pemilik(t)] = true
	var out := ""
	var baik := -INF
	for f: String in Sekte.faksi.daftar():
		var hub: int = Sekte.faksi.hubungan(f)
		var punya: Array = Sekte.wilayah.milik(f)
		if hub >= 100 or punya.is_empty() or mau == "tetangga" and not dekat.has(f): continue
		var n := hub if mau == "terbaik" else -hub
		if n > baik:
			baik = n
			out = punya[0]
	return out
