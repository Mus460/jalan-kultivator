extends SceneTree
## Bendahara: makanan, perkiraan kas, rem anggaran, petugas pangan. ./run.sh headless -s res://tests/test_urus_bendahara.gd
const B := "bendahara"
var GS: Node
var S: Node
var W: Node
var P: RefCounted
var U: RefCounted
var bad := 0
class Galat extends Logger:
	var n := 0
	func _log_error(_f: String, _b: String, _l: int, _k: String, _r: String, _e: bool, jenis: int, _s: Array) -> void: if jenis == ERROR_TYPE_SCRIPT: n += 1
var galat := Galat.new()

func _init() -> void:
	OS.add_logger(galat)
	_jalan.call_deferred()
func ok(n: String, c: bool, info: Variant = "") -> void:
	if not c: bad += 1; print("GAGAL ", n, " ", info)

func _jalan() -> void:
	await process_frame
	GS = root.get_node("GS"); S = root.get_node("Sekte"); W = root.get_node("World")
	S.set_process(false)
	GS.save_path = "user://save_test_urus_bendahara.json"
	P = S.pengurus
	U = P.bidang(B)
	for u: Callable in [_beras, _batas_makan, _harga, _uang, _usul, _seret, _petani, _titipan, _sebulan, _waktu]:
		_awal()
		u.call()
		ok("periksa " + u.get_method(), S.periksa().is_empty(), S.periksa())
	ok("galat skrip", galat.n == 0, galat.n)
	for f: String in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(GS.save_path + f))
	print("LULUS" if bad == 0 else "GAGAL: %d" % bad)
	quit(mini(bad, 1))

## Hanya bendahara yang bekerja, supaya akibatnya pasti miliknya.
func _awal(orang := 20, uang := 100000) -> void:
	GS.new_game("api", 11)
	GS.playing = false
	GS.stage = 40
	GS.stones = 5000
	GS.inv = {"beras": 7, "kayu": 3}
	GS.bendera["benua"] = true
	GS.peta = "w63"
	W.peta = "w63"
	S.berdiri = true
	S.hari = 1
	W.day = 1
	for x: Array in [["aula", 8], ["gudang", 6], ["asrama", 8]]: _gedung(x[0], x[1])
	for i in orang: S.murid.masukkan(S.murid.buat({"tahap": 10, "lahir": -480, "asal": "petani"}))
	S.kas.masuk(uang, "cerita")
	P.nyalakan(true)
	for b: String in P.BIDANG: if b != B: P.atur(b, "_tingkat", 0)
func _gedung(id: String, lv: int) -> int:
	var s: Dictionary = S.bangunan.s
	s.b.append({"no": s.no, "id": id, "x": 2 + s.no % 18 * 13, "y": 2 + s.no / 18 * 9, "lv": lv, "sisa": 0, "rusak": 0.0, "pindah": false})
	s.no += 1
	S.bangunan._lupa()
	return s.no - 1
func _kerja() -> void:
	P.harian(S.hari)
func _hari() -> void:
	S.hari += 1
	W.day = S.hari
	S._satu_hari()
func _porsi() -> int: return S.murid.biaya_harian().porsi
func _beku() -> String: return JSON.stringify([S.kas.s, S.bangunan.s, S.murid.s, S.pasar.s, S.perang.s, GS.inv, GS.stones])
## Sekte yang rugi `n` sehari, sisa kas `sisa`.
func _rugi(n: int, sisa: int) -> void:
	S.kas.bayar(S.kas.isi() - sisa - n * 4, "cerita")
	S.kas.s.catat = []
	for i in 4:
		S.hari += 1
		S.kas.bayar(n, "gaji")

func _beras() -> void:
	_kerja()
	ok("membeli sampai 10 hari", S.kas.bekal() == _porsi() * 10, [S.kas.bekal(), _porsi()])
	ok("tercatat dengan biaya", P.laporan().size() > 0 and P.laporan()[0].biaya > 0, P.laporan())
	var n: int = S.kas.bekal()
	_kerja()
	ok("tidak membeli dobel", S.kas.bekal() == n)
	S.kas.ambil_barang("beras", n)
	S.kas.atur("beras", true); S.kas.atur("batas", 100000)
	S.kas.harian(S.hari)
	n = S.kas.bekal()
	var uang: int = S.kas.isi()
	_kerja()
	ok("Old Gu sudah belanja, bendahara diam", n > 0 and S.kas.bekal() == n and S.kas.isi() == uang)

func _batas_makan() -> void:
	S.kas.simpan_barang("beras", _porsi() * 6)
	_kerja()
	ok("6 hari masih cukup", S.kas.bekal() == _porsi() * 6)
	P.atur(B, "makan_min", 7)
	_kerja()
	ok("makan_min", S.kas.bekal() == _porsi() * 10, S.kas.bekal())
	S.kas.ambil_barang("beras", S.kas.gudang("beras"))
	P.atur(B, "makan_isi", 14)
	_kerja()
	ok("makan_isi", S.kas.bekal() == _porsi() * 14, S.kas.bekal())

func _harga() -> void:
	S.pasar.s.stok = {}
	for k: String in S.lapak.KOTA: S.pasar._ubah_stok(k, "beras", -S.pasar.stok(k, "beras") / 2)
	P.atur(B, "harga", 60)
	_kerja()
	ok("mahal: tidak dibeli, alasannya jelas", S.kas.bekal() == 0 and P.s.macet.get(B, "").contains("mahal"), P.s.macet)
	P.atur(B, "harga", 100)
	_kerja()
	ok("harga", S.kas.bekal() > 0, P.s.macet)

func _uang() -> void:
	S.kas.bayar(S.kas.isi() - P.aman() - 60, "cerita")
	var uang: int = S.kas.isi()
	_kerja()
	ok("sehari 50%", uang - S.kas.isi() > 0 and uang - S.kas.isi() <= 30, uang - S.kas.isi())
	S.kas.ambil_barang("beras", S.kas.gudang("beras"))
	S.kas.bayar(S.kas.isi() - P.aman(), "cerita")
	uang = S.kas.isi()
	_kerja()
	ok("simpanan aman tidak tersentuh", S.kas.isi() == uang and P.s.macet.has(B), P.s.macet)
	P.atur(B, "cadangan", 1)
	P.atur(B, "sehari", 100)
	_kerja()
	ok("cadangan dan sehari", uang - S.kas.isi() > 30 and S.kas.isi() >= P.aman(), uang - S.kas.isi())
	ok("tas dan uang pemain", GS.stones == 5000 and GS.item_count("beras") == 7 and GS.item_count("kayu") == 3)

func _usul() -> void:
	_gedung("sawah", 2)
	P.atur(B, "_tingkat", 1)
	var dulu := _beku()
	for i in 3:
		S.hari += 1
		_kerja()
	ok("usul tidak mengubah apa pun", _beku() == dulu)
	ok("usulan tidak kembar", P.usulan().size() == 2, P.usulan())
	S.muat(JSON.parse_string(JSON.stringify(S.simpan())))
	for u: Dictionary in P.usulan().duplicate(): ok("disetujui: " + u.t, P.setujui(u.no).ok)
	ok("sesudah disetujui", S.kas.bekal() == _porsi() * 10 and S.murid.semua().any(func(m: Dictionary) -> bool: return m.tugas != ""), S.kas.bekal())
	S.kas.ambil_barang("beras", S.kas.gudang("beras"))
	_kerja()
	P.tolak(P.usulan()[0].no)
	S.kas.simpan_barang("beras", 1)
	_kerja()
	ok("yang ditolak tidak muncul lagi dengan angka lain", P.usulan().is_empty(), P.usulan())

func _seret() -> void:
	S.kas.simpan_barang("beras", 500)
	_rugi(3000, 24000)
	for k: String in ["sikap", "isi"]: P.atur("panglima", k, 0)      # mendapat anggaran, tapi tidak melakukan apa pun
	P.atur("pembangun", "_tingkat", 0)      # selama rugi jatah Panglima dialihkan ke bangunan
	P.atur("panglima", "_tingkat", 2)
	P._timbang(); P._bagi()
	var penuh: int = P.dana("panglima")
	_kerja()
	var awal: Callable = func(k: Dictionary) -> bool: return k.t.begins_with(U.AWAL)
	ok("peringatan 8 hari", P.s.macet[B].contains("8 hari") and P.s.macet[B].contains("gaji"), P.s.macet)
	ok("rem 50%", penuh > 1 and P.dana("panglima") == penuh / 2, [penuh, P.dana("panglima")])
	_kerja()
	ok("dikabarkan sekali", S.log_kabar.filter(awal).size() == 1)
	P.atur(B, "rem", 0)
	_kerja()
	ok("rem 0", P.dana("panglima") == 0)
	P.atur(B, "waspada", 5)
	_kerja()
	ok("waspada", P.dana("panglima") == penuh and not P.s.macet.has(B), P.s.macet)
	P.atur(B, "waspada", 0)
	S.kas.bayar(S.kas.isi(), "gaji")
	_kerja()
	ok("waspada 0 diam", not P.s.macet.get(B, "").begins_with(U.AWAL))

func _petani() -> void:
	var no := _gedung("sawah", 3)
	var isi := func() -> int: return S.murid.petugas(no).size()
	P.atur(B, "petani", 0)
	_kerja()
	ok("petani 0", isi.call() == 0)
	S.kas.ambil_barang("beras", S.kas.gudang("beras"))
	P.atur(B, "petani", 1)
	_kerja()
	ok("petani 1 menunggu kas seret", isi.call() == 0)
	S.kas.ambil_barang("beras", S.kas.gudang("beras"))
	var jaga: int = S.murid.semua()[0].no
	S.murid.satu(jaga).bakat = 1      # tanpa tanda ia yang pertama dikirim
	P.atur_khusus("pelatih", str(jaga), "tetap")
	P.atur(B, "petani", 2)
	P.atur("pelatih", "_tingkat", 1)
	P._bagi()
	U._isi_dapur(_porsi())
	ok("pelatih bekerja: petugas urusannya", isi.call() == 0)
	P.atur("pelatih", "_tingkat", 0)
	_kerja()
	ok("petani 2, yang ditandai tetap", isi.call() == 6 and S.murid.satu(jaga).tugas == "", isi.call())
	for m: Dictionary in S.murid.petugas(no): S.murid.beri_tugas(m.no, "")
	S.kas.simpan_barang("beras", 300)
	_rugi(3000, 24000)
	P.atur(B, "petani", 1)
	_kerja()
	ok("petani 1 saat seret", isi.call() == 6, isi.call())

func _titipan() -> void:
	S.kas.simpan_barang("beras", 500); S.kas.simpan_barang("ikan", 10); S.kas.simpan_barang("kayu", 20)
	_kerja()
	ok("makanan dijaga, sisanya boleh dijual", P.bebas("pedagang", "beras") == 500 - _porsi() * 10 and P.bebas("pedagang", "ikan") == 10, P.s.minta)
	S.kas.ambil_barang("beras", 500)
	P.atur(B, "_bobot", 0)
	_kerja()
	ok("kekurangan diminta sebagai beras", P.dicari().get("beras", 0) == _porsi() * 10 - 20 and P.bebas("pedagang", "ikan") == 0, P.dicari())
	ok("tanpa anggaran: sebabnya disebut", P.s.macet.get(B, "").contains("anggaran"), P.s.macet)
	S.kas.simpan_barang("batu", S.kas.ruang())
	P.atur(B, "_bobot", 5)
	_kerja()
	ok("gudang penuh disebut", P.s.macet.get(B, "").contains("Gudang penuh") and S.kas.gudang("kayu") == 20, P.s.macet)

func _sebulan() -> void:
	_gedung("sawah", 3); _gedung("dapur", 2); _gedung("kolam", 2)
	S.kas.atur("beras", true)
	var lapar := 0
	for i in 30:
		_hari()
		if i == 12: S.muat(JSON.parse_string(JSON.stringify(S.simpan())))
		if S.kas.bekal() < _porsi(): lapar += 1
		ok("tindakan hari %d" % i, P.laporan(S.hari).size() <= P.LANGKAH)
		for x: String in S.periksa(): ok("hari %d" % i, false, x)
	ok("tidak pernah kehabisan makanan", lapar == 0, lapar)
	ok("uang dan tas pemain 30 hari", GS.stones == 5000 and GS.item_count("beras") == 7, [GS.stones, GS.inv])

func _waktu() -> void:
	var biasa := _ukur(8)
	var parah := _ukur(0)
	print("kerja() 300 murid: tengah %d us, terlama %d us; tanpa sawah: tengah %d us, terlama %d us" % [biasa[20], biasa[39], parah[20], parah[39]])
	ok("nilai tengah < 0,3 ms", biasa[20] < 300, biasa[20])
## Empat puluh hari dengan sekian Spirit Rice Field tingkat 5.
func _ukur(sawah: int) -> Array:
	_awal(300, 1000000)
	for i in sawah: _gedung("sawah", 5)
	_gedung("kolam", 5); _gedung("gudang", 8)
	S.murid.isi_otomatis()
	var t := []
	for i in 40:
		_hari()
		P._timbang(); P._bagi()
		var m := Time.get_ticks_usec()
		U.kerja()
		t.append(Time.get_ticks_usec() - m)
	t.sort()
	return t
