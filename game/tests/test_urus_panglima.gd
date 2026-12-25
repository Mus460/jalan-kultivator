extends SceneTree
## Bidang Panglima: tiap pengaturan, usulan, larangan, simpan-muat, 30 hari, waktu. ./run.sh headless -s res://tests/test_urus_panglima.gd
const Wil := preload("res://logic/sekte/data/wilayah.gd")
var bad := 0
var GS: Node
var S: Node
var P: RefCounted
var B: RefCounted

func _init() -> void: _jalan.call_deferred()
func ok(n: String, c: bool, info: Variant = "") -> void:
	if not c: bad += 1; print("GAGAL ", n, " ", info)

## Sekte segar: hanya panglima yang bekerja, barak tingkat 4, kas longgar.
func mulai(prajurit := 110, setel := {}) -> void:
	GS.new_game("api", 5)
	GS.playing = false
	GS.bendera["benua"] = true
	GS.stage = 40
	GS.peta = "embun"
	root.get_node("World").day = 1
	S.baru()
	S.berdiri = true
	S.hari = 1
	for b: Array in [["aula", 4], ["asrama", 4], ["barak", 4], ["klinik", 1]]:
		var v: Vector2i = S.bangunan.letak(b[0]).petak
		S.bangunan.s.b.append({"no": S.bangunan.s.no, "id": b[0], "x": v.x, "y": v.y, "lv": b[1], "sisa": 0, "rusak": 0.0, "pindah": false})
		S.bangunan.s.no += 1
	for b: Dictionary in S.bangunan.s.b: if b.id == "barak": for i in S.murid.kebutuhan(b.no): murid(0, {"tugas": "b:%d" % b.no, "lahir": S.hari - 24 * 12})
	S.kas.masuk(200000, "cerita")
	S.perang.tambah(prajurit)
	for w in ["w73", "w83"]: S.wilayah.ganti_pemilik(w, "kita", "cerita")      # supaya ada dua tanah kosong untuk dipilih
	P.nyalakan(true)
	for b: String in P.BIDANG: if b != "panglima": P.atur(b, "_tingkat", 0)
	for k: String in setel: ok("atur " + k, P.atur("panglima", k, setel[k]))
	root.get_node("Bus").sekte_berubah.emit()
func kerja() -> void: P.harian(S.hari)
func jalan() -> Array: return S.perang.jalan().filter(func(p: Dictionary) -> bool: return p.menyerang)
func hari(n := 1) -> void:
	for i in n:
		root.get_node("World").day += 1
		S.hari = root.get_node("World").day
		S._satu_hari()
func murid(tahap: int, opsi := {}) -> int:
	return S.murid.masukkan(S.murid.buat({"tahap": tahap, "lahir": S.hari - 24 * 25, "asal": "petani", "watak": []}.merged(opsi, true)))
func _jalan() -> void:
	await process_frame
	GS = root.get_node("GS")
	S = root.get_node("Sekte")
	S.set_process(false)
	GS.save_path = "user://save_test_urus_panglima.json"
	P = S.pengurus
	B = P.bidang("panglima")
	setelan()
	murid_ikut()
	larangan()
	usul()
	sebulan()
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(GS.save_path + x)
	print("LULUS" if bad == 0 else "GAGAL: %d" % bad)
	quit(mini(bad, 1))

func setelan() -> void:
	var isi := []
	for x in [20, 100]:
		mulai(0, {"isi": x, "sikap": 0})
		kerja()
		isi.append(S.perang.prajurit())
		ok("isi barak %d" % x, isi[-1] == S.perang.kapasitas() * x / 100, isi)
	mulai()
	kerja()
	ok("tanah kosong diambil", jalan().size() == 1 and jalan()[0].faksi == "", P.s.macet)
	ok("panji diminta", P.s.minta.get("panglima", {}).get("panji", 0) == 1)
	ok("penjaga rumah tinggal", S.perang.prajurit() >= S.perang.kapasitas() * 0.3)
	ok("peluang cukup", S.perang.ramalan(jalan()[0].no) >= 0.75)
	var kirim: int = jalan()[0].kita.prajurit
	mulai(110, {"sikap": 0})
	kerja()
	ok("bertahan saja", jalan().is_empty())
	mulai(110, {"peluang": 95, "rumah": 0})
	kerja()
	ok("peluang tinggi mengirim lebih banyak", jalan().size() == 1 and jalan()[0].kita.prajurit > kirim)
	mulai(110, {"rumah": 100})
	kerja()
	ok("semua jaga rumah", jalan().is_empty() and P.s.macet.has("panglima"))
	for n in [1, 2]:
		mulai(110, {"seminggu": n, "peluang": 50, "rumah": 0})
		for i in 5: kerja()
		ok("seminggu %d" % n, jalan().size() == n, jalan().size())
	var tuju := {}
	for x in ["mudah", "kaya", "dekat"]:
		mulai(110, {"sasaran": x, "rumah": 0})
		var c: Array = B._calon()
		var pajak := func(w: String) -> float: return S.wilayah.dasar_pajak(w, S.wilayah.s.w[w].kemajuan)
		var lebih: Callable = {"mudah": func(w: String) -> bool: return S.wilayah.daya_tahan(w) < S.wilayah.daya_tahan(c[0][2]), "kaya": func(w: String) -> bool: return pajak.call(w) > pajak.call(c[0][2]), "dekat": func(w: String) -> bool: return Wil.jarak(w, Wil.RUMAH) < Wil.jarak(c[0][2], Wil.RUMAH)}[x]
		ok("sasaran " + x, c.size() > 1 and not c.any(func(y: Array) -> bool: return lebih.call(y[2])), c)
		kerja()
		tuju[x] = jalan()[0].wilayah if jalan() else ""
	ok("sasaran mengubah tujuan", tuju.kaya != tuju.mudah, tuju)

func murid_ikut() -> void:
	mulai(0, {"isi": 0, "rumah": 0, "gugur": 10})
	var biasa := murid(35)
	var sibuk := murid(38, {"tugas": "b:%d" % S.bangunan.s.b[0].no})
	var tokoh := murid(40, {"tokoh": "xiaoman"})
	var kepala := murid(39)
	var anak := murid(39, {"lahir": S.hari - 24 * 12})
	P.angkat("panglima", kepala)
	ok("murid tidak diajak", B._murid().is_empty())
	kerja()
	ok("tanpa prajurit tanpa murid", jalan().is_empty())
	P.atur("panglima", "murid", 2)
	ok("yang bekerja juga", B._murid() == [sibuk, biasa], [B._murid(), tokoh, anak])
	P.atur_khusus("pelatih", str(sibuk), "tetap")
	ok("yang ditandai tetap tinggal", B._murid() == [biasa])
	P.atur_khusus("pelatih", str(sibuk), "bebas")
	P.atur("panglima", "murid", 1)
	ok("yang menganggur", B._murid() == [biasa], B._murid())
	P.atur("panglima", "gugur", 1)
	ok("bahaya gugur", B._murid().is_empty())
	P.atur("panglima", "gugur", 10)
	kerja()
	ok("murid berangkat", jalan().size() == 1 and jalan()[0].kita.murid == [biasa], P.s.macet)
	mulai(110, {"murid": 2, "gugur": 10})
	murid(35)
	kerja()
	ok("prajurit cukup, murid tinggal", jalan().size() == 1 and jalan()[0].kita.murid.is_empty())

func larangan() -> void:
	mulai()
	var w: String = B._calon()[0][2]
	GS.peta = w
	kerja()
	ok("daerah tempat pemain", jalan().is_empty() or jalan()[0].wilayah != w)
	ok("daerah pemain ditolak", not B.boleh({"j": "serang", "w": w, "f": ""}).ok)
	mulai()
	S.perang._kirim(Wil.RUMAH, "", 100.0, 3)
	kerja()
	ok("ada ancaman", jalan().is_empty() and P.s.macet.has("panglima"))
	mulai()
	S.kas.bayar(S.kas.isi() - S.perang.upah_harian(), "gaji")
	kerja()
	ok("upah tak terbayar", jalan().is_empty() and S.kas.isi() == S.perang.upah_harian() and "upah" in P.s.macet.panglima, P.s.macet)
	mulai()
	S.kas.simpan_barang("panji", 1)
	P.minta("kuil", "panji", 1)
	P.s.setel["kuil:_tingkat"] = 0
	B._serang()      # tanpa harian(): titipan bidang lain dibuang tiap pagi
	ok("titipan panji", jalan().is_empty() and S.kas.gudang("panji") == 1 and P.s.macet.has("panglima"))
	mulai(0)
	P.atur("bendahara", "sehari", 10)
	S.kas.bayar(S.kas.isi() - 2000, "gaji")
	kerja()
	ok("anggaran", S.perang.prajurit() > 0 and S.perang.prajurit() * 20 <= 200, S.perang.prajurit())

func usul() -> void:
	mulai(20)
	P.atur("panglima", "_tingkat", 1)
	var kas: int = S.kas.isi()
	var batu: int = GS.stones
	var tas := str(GS.inv)
	S.perang.tambah(50)
	for i in 4: kerja()
	var u: Array = P.usulan()
	ok("usul saja", S.kas.isi() == kas and S.perang.prajurit() == 70 and jalan().is_empty())
	ok("usulan tidak berulang", u.filter(func(x: Dictionary) -> bool: return x.aksi.j == "rekrut").size() == 1 and u.size() == 3, u)
	var r: Dictionary = u.filter(func(x: Dictionary) -> bool: return x.aksi.j == "rekrut")[0]
	ok("disetujui", P.setujui(r.no).ok and S.perang.prajurit() == 70 + r.aksi.n)
	r = P.usulan()[0]
	P.tolak(r.no)
	kerja()
	ok("yang ditolak tidak kembali", not P.usulan().any(func(x: Dictionary) -> bool: return x.aksi == r.aksi))
	ok("setujui serangan", P.setujui(P.usulan()[0].no).ok and jalan().size() == 1)
	ok("tas pemain utuh", GS.stones == batu and str(GS.inv) == tas)

	mulai(0, {"sikap": 2, "rumah": 0, "isi": 0})
	S.perang.tambah(3000)
	for id: String in Wil.W: if S.wilayah.pemilik(id) == "": S.wilayah.ganti_pemilik(id, "zhao", "cerita")
	kerja()
	ok("tidak menyatakan perang", jalan().is_empty() and P.usulan().is_empty() and S.hitung("perang_aktif") == 0)
	S.faksi._paksa("redkite", "perang")
	kerja()
	ok("daerah musuh diusulkan dulu", jalan().is_empty() and P.usulan().size() == 1 and P.usulan()[0].aksi.f == "redkite", [P.usulan(), P.s.macet])
	P.atur("panglima", "sikap", 1)
	P.s.usul = []
	kerja()
	ok("sikap 1 tidak ikut perang", P.usulan().is_empty())
	P.atur("panglima", "sikap", 2)
	P.s.besar = true
	kerja()
	ok("keputusan besar diserahkan", jalan().size() == 1 and jalan()[0].faksi == "redkite", P.s.macet)

func sebulan() -> void:
	mulai(0, {"murid": 2, "gugur": 10, "isi": 0})
	for i in 280: murid(0)
	var buntu := []
	for i in 30:
		S.hari += 1
		P._bagi()
		var t0 := Time.get_ticks_usec()
		B.kerja()
		buntu.append(Time.get_ticks_usec() - t0)
	buntu.sort()
	print("buntu tiap hari: nilai tengah %d us, terlama %d us" % [buntu[15], buntu[-1]])
	ok("buntu tetap cepat dan memberi sebab", buntu[15] < 1000 and P.s.macet.has("panglima"), buntu)
	mulai(0, {"murid": 2, "gugur": 10, "sikap": 2, "seminggu": 3})
	for i in 280: murid(i % 35)
	S.kas.masuk(500000, "cerita")
	P.s.besar = true
	var batu: int = GS.stones
	var waktu := []
	for i in 30:
		hari()
		if i == 12:
			var d: Dictionary = JSON.parse_string(JSON.stringify(S.simpan()))
			S.muat(d)
			ok("simpan-muat", JSON.stringify(S.simpan()) == JSON.stringify(S.bulat(d)))
		P._bagi()
		var t := Time.get_ticks_usec()
		B.kerja()
		waktu.append(Time.get_ticks_usec() - t)
		ok("hari %d" % i, S.periksa().is_empty(), S.periksa())
	waktu.sort()
	print("kerja() nilai tengah %d us, terlama %d us; daerah %d, prajurit %d/%d, murid %d, menang %d kalah %d, macet %s" % [waktu[15], waktu[-1], S.wilayah.luar(), S.perang.prajurit(), S.perang.kapasitas(), S.murid.jumlah(), S.perang.s.menang, S.perang.s.kalah, P.s.macet])
	ok("daerah bertambah", S.wilayah.luar() > 3)
	ok("uang pemain utuh", GS.stones == batu)
	# sasaran 300 us; batas uji longgar karena laptop sering dipakai banyak proses
	ok("cukup cepat", waktu[15] < 1000, waktu)
