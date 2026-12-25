extends SceneTree
## Pengurus Daerah: tiap pengaturan, peran, usulan, titipan, tas pemain, 30 hari, simpan-muat, waktu. ./run.sh headless -s res://tests/test_urus_wilayah.gd
const A := "w82"
const B := "w72"
const C := "w52"
var bad := 0
var GS: Node
var S: Node
var P: RefCounted
var W: RefCounted

func _init() -> void: _jalan.call_deferred()
func ok(n: String, c: bool, info: Variant = "") -> void:
	if not c: bad += 1; print("GAGAL ", n, " ", info)

## Tiga daerah, kas dan gudang penuh; hanya bidang wilayah yang hidup.
func _baru(prajurit := 200, bahan := 5000, aula := 1) -> void:
	GS.new_game("api", 5)
	GS.bendera["benua"] = true
	S.berdiri = true
	S.hari = 1
	P = S.pengurus
	W = S.wilayah
	for f: String in S.faksi.s.f: S.faksi.s.f[f].hub = 0
	for w: String in [A, B, C]: W.ganti_pemilik(w, "kita", "cerita"); W.s.w[w].merge({"resah": 5.0, "kemajuan": 2, "benteng": 0}, true)
	S.bangunan.s.b.append({"no": S.bangunan.s.no, "id": "aula", "x": 100, "y": 100, "lv": aula, "sisa": 0, "rusak": 0.0, "pindah": false})
	S.bangunan.s.no += 1
	S.kas.masuk(1_000_000, "cerita")
	for b: String in ["kayu", "batu", "formasi"]: S.kas.s.gudang[b] = bahan      # langsung, melewati daya tampung
	S.perang.tambah(prajurit)
	for b: String in P.BIDANG: if b != "wilayah": P.atur(b, "_tingkat", 0)
	P.nyalakan(true)
## Bidangnya saja bekerja n kali tanpa hari berganti; pekerjaan bangunan dianggap selesai.
func _kerja(n := 30, selesai := true) -> void:
	for i in n:
		S.hari += 1
		P.harian(S.hari)
		if selesai: for w: String in [A, B, C]: while not W.s.w[w].kerja.is_empty(): W._kerja(w)
func _murid(n: int) -> Array:
	var out := []
	for i in n: out.append(S.murid.masukkan({"lahir": S.hari - 25 * 400, "luka": 0, "bakat": 20 + i, "tahap": i, "tugas": ""}))
	return out
func _isi(w: String) -> Dictionary: return W.s.w[w]

func _jalan() -> void:
	await process_frame
	GS = root.get_node("GS"); S = root.get_node("Sekte")
	S.set_process(false)
	GS.save_path = "user://save_test_urus_wilayah.json"
	_setelan()
	_peran()
	_kepala()
	_usul()
	_bahan()
	_macet()
	_sebulan()
	_waktu()
	for x: String in [GS.save_path, GS.save_path + ".bak"]: if FileAccess.file_exists(x): DirAccess.remove_absolute(x)
	print("LULUS" if bad == 0 else "GAGAL: %d" % bad)
	quit(mini(bad, 1))

func _setelan() -> void:
	_baru()
	ok("sasaran", P.bidang("wilayah").sasaran().size() == 3, P.bidang("wilayah").sasaran())
	_kerja(1)
	ok("tindakan sehari", P.laporan().size() == P.langkah("wilayah"), P.laporan())
	_kerja()
	ok("kemajuan bawaan", [A, B, C].all(func(w: String) -> bool: return _isi(w).kemajuan == 6), W.s.w[A])
	ok("garnisun aman", [A, B, C].all(func(w: String) -> bool: return _isi(w).prajurit == 10))
	var n: int = P.laporan().size()
	_kerja(10)
	ok("tidak bolak-balik", P.laporan().size() == n, P.laporan().slice(n))
	P.atur("wilayah", "kemajuan", 8)
	P.atur("wilayah", "dalam", 25)
	_kerja()
	ok("sasaran kemajuan dan garnisun aman", _isi(A).kemajuan == 8 and _isi(A).prajurit == 25, _isi(A))
	P.atur("wilayah", "dalam", 0)
	_kerja()
	ok("garnisun pulang", _isi(A).prajurit == 0 and S.perang.prajurit() == 200)
	P.atur("wilayah", "dalam", 60)
	P.atur("wilayah", "rumah", 120)
	_kerja()
	ok("prajurit tinggal di rumah", S.perang.prajurit() == 120, S.perang.prajurit())
	# pajak menurut resah: angka tuju selalu di bawah batas, dan batas longgar menghasilkan pajak lebih tinggi
	var jumlah := {}
	for batas: int in [10, 60]:
		_baru()
		P.atur("wilayah", "resah", batas)
		_kerja()
		jumlah[batas] = [A, B, C].reduce(func(t: int, w: String) -> int: return t + _isi(w).pajak, 0)
		for w: String in [A, B, C]: ok("tuju resah %d" % batas, W.tuju_resah(w) <= batas, [w, W.tuju_resah(w)])
	ok("batas resah", jumlah[10] < jumlah[60], jumlah)
	P.atur("wilayah", "pajak", 1)
	_kerja()
	ok("pajak tertinggi", [A, B, C].all(func(w: String) -> bool: return _isi(w).pajak == 1))
	_baru()
	P.atur("wilayah", "pajak", 3); P.atur("wilayah", "resah", 60); P.atur("wilayah", "dalam", 40); P.atur("wilayah", "kemajuan", 0)
	for w: String in [A, B, C]: _isi(w).kemajuan = 0
	_murid(3)
	_kerja()
	ok("memeras bila diminta", _isi(A).pajak == 3, _isi(A))

func _peran() -> void:
	_baru()
	P.atur_khusus("wilayah", A, "benteng")
	P.atur_khusus("wilayah", B, "tenang")
	_kerja()
	ok("peran benteng", _isi(A).benteng == 3 and _isi(A).prajurit == 30 and _isi(C).benteng == 0, _isi(A))
	ok("peran tenang", _isi(B).pajak <= 1 and W.tuju_resah(B) <= 10, _isi(B))
	P.atur("wilayah", "benteng", 5)
	P.atur("wilayah", "perbatasan", 50)
	_kerja()
	ok("sasaran benteng dan perbatasan", _isi(A).benteng == 5 and _isi(A).prajurit == 50, _isi(A))
	_baru()
	S.faksi.s.f.ninecrane.hub = -80      # w62, tetangga w72 dan w52
	_kerja()
	ok("otomatis di perbatasan", _isi(B).benteng == 3 and _isi(C).benteng == 3 and _isi(A).benteng == 0 and _isi(B).prajurit == 30, [_isi(A), _isi(B)])
	_baru()
	S.perang._kirim(A, "", 100.0, 60)
	_kerja(5)
	ok("yang akan diserang dijaga", _isi(A).prajurit == 30 and _isi(A).benteng == 0, _isi(A))

func _kepala() -> void:
	for mau: String in ["tidak", "benteng", "semua"]:
		_baru()
		P.atur_khusus("wilayah", A, "benteng")
		P.atur("wilayah", "kepala", mau)
		var no := _murid(6)
		S.murid.satu(no[5]).luka = 9
		S.murid.satu(no[4]).tugas = "ikut"
		P.s.khusus["pelatih:%d" % no[3]] = "tetap"
		_kerja()
		var terisi: Array = [A, B, C].map(func(w: String) -> int: return W.murid_di(w).size())
		ok("kepala " + mau, terisi == {"tidak": [0, 0, 0], "benteng": [1, 0, 0], "semua": [1, 1, 1]}[mau], terisi)
		if mau != "tidak": ok("perbatasan dapat yang terkuat", W.murid_di(A) == [no[2]], [W.murid_di(A), no])
		ok("yang tetap, terluka, dan ikut tidak dipindah", S.murid.satu(no[3]).tugas == "" and S.murid.satu(no[5]).tugas == "" and S.murid.satu(no[4]).tugas == "ikut")

func _usul() -> void:
	_baru()
	_murid(4)
	P.atur("wilayah", "_tingkat", 1)
	var dulu := JSON.stringify([W.s, S.kas.s, S.perang.s, S.murid.s])
	_kerja(5, false)
	ok("usul tidak mengubah apa pun", JSON.stringify([W.s, S.kas.s, S.perang.s, S.murid.s]) == dulu)
	ok("usulan secukupnya dan tidak kembar", P.usulan().size() == P.langkah("wilayah"), P.usulan())
	var u: Dictionary = P.usulan()[0]
	ok("disetujui", P.setujui(u.no).ok and JSON.stringify([W.s, S.perang.s]) != JSON.stringify([JSON.parse_string(dulu)[0], JSON.parse_string(dulu)[2]]) and P.laporan().size() == 1, u)
	var t: Dictionary = P.usulan()[0]
	P.tolak(t.no)
	_kerja(3, false)
	ok("yang ditolak tidak muncul lagi", P.usulan().all(func(x: Dictionary) -> bool: return x.aksi != t.aksi), t)
	for i in 40:
		for x: Dictionary in P.usulan().duplicate(): P.setujui(x.no)
		_kerja(1)
	ok("semua jenis usulan jalan", _isi(A).kemajuan == 6 and _isi(A).prajurit == 10 and not W.murid_di(A).is_empty(), _isi(A))

func _bahan() -> void:
	_baru(0, 30)               # cukup untuk satu kemajuan tingkat 3 (30 kayu, 24 batu)
	P.atur("bendahara", "sehari", 100)
	P.minta("pembangun", "kayu", 10)
	for b: String in ["kayu", "batu"]: GS.add_item(b, 500)
	var batu: int = GS.stones
	var tas: int = GS.item_count("kayu")
	P._timbang(); P._bagi()
	P.bidang("wilayah").kerja()
	ok("titipan bidang lain utuh", S.kas.gudang("kayu") == 30 and W.s.w.values().all(func(d: Dictionary) -> bool: return d.kerja.is_empty()))
	ok("bahan diminta", P.s.minta.wilayah.get("kayu", 0) == 30, P.s.minta)
	ok("sebab macet", "Wood" in P.s.macet.get("wilayah", "") or "kurang" in P.s.macet.get("wilayah", ""), P.s.macet)
	var c: Dictionary = P.bidang("wilayah").boleh({"j": "kemajuan", "id": A})
	ok("setuju pun tidak mengambil tas", not c.ok, c)
	P.s.minta.erase("pembangun")
	P.bidang("wilayah").kerja()
	ok("satu pekerjaan dibayar gudang", S.kas.gudang("kayu") == 0, S.kas.gudang("kayu"))
	ok("tas dan uang pemain utuh", GS.stones == batu and GS.item_count("kayu") == tas)
	# anggaran
	_baru(0)
	S.kas.bayar(S.kas.isi() - 3000, "cerita")
	P.atur("bendahara", "sehari", 40)
	P._timbang(); P._bagi()
	var jatah: int = P.dana("wilayah")
	P.bidang("wilayah").kerja()
	ok("di dalam anggaran", 3000 - S.kas.isi() <= jatah and S.kas.isi() >= P.aman(), [jatah, S.kas.isi()])

func _macet() -> void:
	_baru(0)
	_kerja(1)
	ok("kurang prajurit", "Barracks" in P.s.macet.get("wilayah", ""), P.s.macet)
	_baru()
	S.kas.bayar(S.kas.isi() - 10, "cerita")
	P.atur("wilayah", "dalam", 0)
	_kerja(4)
	ok("kurang uang", "spirit stone" in P.s.macet.get("wilayah", ""), P.s.macet)
	_baru()
	for w: String in Wil_lain(8): W.ganti_pemilik(w, "kita", "cerita")
	for w: String in W.milik("kita"): W.s.w[w].pajak = 0
	_kerja(1)
	ok("daerah kebanyakan", "Main Hall" in P.s.macet.get("wilayah", ""), P.s.macet)
func Wil_lain(n: int) -> Array: return W.s.w.keys().filter(func(w: String) -> bool: return w != "w63" and W.pemilik(w) == "").slice(0, n)

func _sebulan() -> void:
	_baru(120, 400)
	_murid(12)
	P.atur("bendahara", "cadangan", 2)
	for i in 30:
		S.hari += 1
		S._satu_hari()
		var x: Array = S.periksa()
		ok("hari %d" % S.hari, x.is_empty(), x)
		if i == 14:
			var a := JSON.stringify(P.s)
			S.muat(JSON.parse_string(JSON.stringify(S.simpan())))
			P = S.pengurus; W = S.wilayah
			ok("muat sama", JSON.stringify(P.s) == a and S.periksa().is_empty(), [a, P.s, S.periksa()])
	ok("ada yang dikerjakan", P.laporan().size() > 10, P.laporan().size())
	ok("tidak ada daerah lepas", [A, B, C].all(func(w: String) -> bool: return W.pemilik(w) == "kita"))
	var per := {}
	for x: Dictionary in P.laporan(): if "pajak" in x.t: per[x.t] = per.get(x.t, 0) + 1
	ok("pajak tidak bolak-balik", per.values().all(func(n: int) -> bool: return n <= 2), per)

## Sesudah semua tertata: hari biasa. Laptop sering dipakai banyak proses, jadi yang ditagih putaran tercepat; nilai tengahnya dicetak.
func _waktu() -> void:
	for x: Array in [[8, false], [8, true], [24, false]]:      # [daerah, daftar garnisun harus disapu ulang dari 300 murid]
		var n: int = x[0]
		_baru(2000, 100000, 8)
		for w: String in Wil_lain(n - 3): W.ganti_pemilik(w, "kita", "cerita")
		_murid(300)
		_kerja(60)
		var catat := []
		for i in 100:
			S.hari += 1
			P._timbang(); P._bagi()
			P.s.minta.clear()
			if x[1]: W._jaga.clear()
			var t := Time.get_ticks_usec()
			P.bidang("wilayah").kerja()
			catat.append(Time.get_ticks_usec() - t)
		catat.sort()
		print("waktu %d daerah, %d murid%s: tengah %d us, tercepat %d us, terlama %d us" % [W.luar(), S.murid.jumlah(), ", sapu ulang" if x[1] else "", catat[50], catat[0], catat[-1]])
		if n == 8 and not x[1]: ok("waktu di bawah 0,3 ms", catat[0] < 300, catat[0])
