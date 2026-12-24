extends SceneTree
## ./run.sh headless -s res://tests/test_perang.gd [-- --catat]   faksi dan perang: diplomasi, undian, hasil nyata, efek cerita, 300 hari simulasi.
const Wil := preload("res://logic/sekte/data/wilayah.gd")
var gs: Node
var bus: Node
var world: Node
var sk: Node
var fk: RefCounted
var pr: RefCounted
var fails := 0
var catat := false
var minta := []

func ok(c: bool, what: String) -> void:
	if c: return
	fails += 1
	printerr("GAGAL: ", what)

func _initialize() -> void: run.call_deferred()

func run() -> void:
	await process_frame
	gs = root.get_node("/root/GS")
	bus = root.get_node("/root/Bus")
	world = root.get_node("/root/World")
	sk = root.get_node("/root/Sekte")
	fk = sk.faksi
	pr = sk.perang
	catat = "--catat" in OS.get_cmdline_user_args()
	gs.save_path = "user://save_test_perang_%d.json" % OS.get_process_id()
	bus.pertempuran.connect(func(i: Dictionary) -> void: minta.append(i))
	test_rumus()
	test_diplomasi()
	test_serang()
	test_tempat()
	test_nyata()
	test_cerita()
	test_bertahap()
	test_simpan()
	for sd in [3, 11, 42, 77, 2024]: simulasi(sd, false)
	for sd in [5, 99]: simulasi(sd, true)
	gs.playing = false
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(gs.save_path + x)
	print("test_perang: ", "LULUS" if fails == 0 else "%d GAGAL" % fails)
	quit(1 if fails else 0)

func mulai(sd: int, stage := 40, aula := 4) -> void:
	gs.new_game("api", sd)
	gs.playing = false
	gs.bendera["benua"] = true
	gs.stage = stage
	gs.peta = "embun"
	world.day = 1
	sk.baru()
	sk.berdiri = true
	sk.hari = 1
	for b: Array in [["aula", aula], ["asrama", 4], ["barak", 2], ["klinik", 1]]:
		sk.bangunan.s.b.append({"no": sk.bangunan.s.b.size() + 900, "id": b[0], "x": 0, "y": 0, "lv": b[1], "sisa": 0, "rusak": 0.0, "pindah": false})
	sk.kas.masuk(200000, "cerita")
	bus.sekte_berubah.emit()

func murid(tahap: int, opsi := {}) -> int:
	return sk.murid.masukkan(sk.murid.buat({"tahap": tahap, "lahir": sk.hari - 24 * 25, "asal": "petani"}.merged(opsi, true)))
func hari(n := 1) -> void:
	for i in n:
		world.day += 1
		sk.hari = world.day
		sk._satu_hari()
func sehat(di: String) -> void:
	for x: String in fk.periksa() + pr.periksa() + sk.wilayah.periksa() + sk.kas.periksa(): ok(false, "%s: %s" % [di, x])

func test_rumus() -> void:
	ok(is_equal_approx(pr.peluang(100.0, 100.0), 0.5), "daya sama = 50%")
	ok(pr.peluang(200.0, 100.0) > 0.75 and pr.peluang(0.0, 10.0) == 0.0 and pr.peluang(10.0, 0.0) <= 0.98, "peluang wajar")
	for n in [1, 2, 10, 500]:
		for p in [0.02, 0.5, 0.98]:
			ok(pr.korban(n, true, p) >= 1 and pr.korban(n, false, p) <= n, "korban dalam batas")
			ok(pr.korban(n, false, 1.0 - p) >= pr.korban(n, true, p) or p < 0.1, "yang kalah kehilangan lebih banyak")
	mulai(1)
	for w: String in Wil.W:      # susunan yang ditampilkan harus sebanding dengan angka daya tahan di peta
		if w == Wil.RUMAH: continue
		var d: float = pr.daya_pasukan(fk.jaga(w)) / sk.wilayah.daya_tahan(w)
		ok(d > 0.85 and d < 1.18, "penjaga %s bernilai %.2f daya tahannya" % [w, d])
	ok(str(fk.jaga("w53")) == str(fk.jaga("w53")), "penjaga tidak berubah tiap dilihat")

func test_diplomasi() -> void:
	mulai(7, 45)
	var jenis: Array = fk.tawaran("willow").map(func(t: Dictionary) -> String: return t.jenis)
	ok(jenis == ["hadiah", "dagang", "gencatan", "damai", "sekutu", "bawahan", "lebur", "perang"], "delapan tawaran")
	for id: String in fk.F: for t: Dictionary in fk.tawaran(id): ok((t.why == "") == t.ok and t.peluang >= 0.0 and t.peluang <= 1.0 and t.biaya >= 0, "tawaran %s %s" % [id, t.jenis])
	var kas: int = sk.kas.isi()
	var h: int = fk.hubungan("willow")
	ok(fk.ajukan("willow", "hadiah").ok and fk.hubungan("willow") > h and sk.kas.isi() < kas, "hadiah dibayar dan berpengaruh")
	ok(not fk.ajukan("willow", "hadiah").ok, "hadiah tidak bisa diulang di hari yang sama")
	ok(not fk.ajukan("willow", "lebur").ok, "melebur harus sekutu dulu")
	fk.ubah_hubungan("willow", 200, "uji")
	ok(fk.hubungan("willow") == 100, "hubungan dijepit")
	coba("willow", "dagang")
	ok(fk.status("willow") == "dagang", "dagang")
	coba("willow", "sekutu")
	ok(fk.status("willow") == "sekutu" and fk.bersatu() == 1 and sk.hitung("sekutu") == 1 and "willow" in fk.kawan_kita(), "sekutu")
	hari(12)
	fk.ubah_hubungan("willow", 200, "uji")
	for i in 6: murid(45)
	fk.s.f.willow.kas = 5_000_000
	sk.kas.masuk(10_000_000, "cerita")
	fk.s.f.willow.jeda = {}
	var uang: int = sk.kas.isi()
	coba("willow", "lebur")
	ok(sk.kas.isi() < uang + 50000 * 60 and sk.kas.s.catat[-1].masuk.get("upeti", 0) < sk.kas.s.catat[-1].keluar.hadiah, "melebur sekte kaya tetap rugi uang")
	ok(fk.status("willow") == "lebur" and sk.wilayah.pemilik("w53") == "kita" and not "willow" in fk.daftar(), "lebur memindahkan daerah")
	ok(sk.hitung("sekutu") == 1 and sk.hitung("bersatu") == 1, "melebur tidak mengurangi hitungan cerita")
	ok(not fk.ajukan("willow", "perang").ok, "yang lebur tidak bisa diperangi")
	fk.ubah_hubungan("redkite", 60, "uji")
	coba("redkite", "sekutu")
	sk.samar.ubah_nama(50, "uji")
	var nama: int = sk.samar.nama_baik()
	ok(fk.ajukan("redkite", "perang").ok and fk.status("redkite") == "perang" and sk.hitung("perang_aktif") >= 1, "menyatakan perang")
	ok(sk.samar.nama_baik() < nama, "ingkar janji merusak nama")
	ok(not fk.ajukan("redkite", "hadiah").ok, "tidak bisa memberi hadiah saat perang")
	coba("redkite", "gencatan")
	ok(fk.status("redkite") == "gencatan" and not fk.ajukan("redkite", "perang").ok, "gencatan mengikat")
	coba("redkite", "damai")
	ok(fk.status("redkite") == "netral", "damai")
	fk.ubah_hubungan("redkite", 100, "uji")
	coba("redkite", "bawahan")
	ok(fk.status("redkite") == "bawahan", "bawahan")
	fk.terap("status", {"azure": "sekutu"})
	fk.ubah_hubungan("crow", 200, "uji")
	ok(not fk.ajukan("crow", "sekutu").ok, "tidak bisa bersekutu dengan musuh sekutu")
	hari()
	ok(sk.kas.laporan()[-1].masuk.get("upeti", 0) > 0, "upeti masuk")
	sehat("diplomasi")

## Murid tidak boleh ada di dua tempat, dan yang pulang tanpa bertempur mendapat tugas lamanya kembali.
func test_tempat() -> void:
	mulai(9, 45)
	var a := murid(30)
	var b := murid(30)
	sk.murid.beri_tugas(a, "ikut")
	ok(sk.murid.satu(a).tugas == "ikut", "ikut")
	gs.peta = "w73"
	ok(not a in pr._pembela(Wil.RUMAH) and b in pr._pembela(Wil.RUMAH), "yang ikut ketua di luar tidak menjaga rumah")
	gs.peta = Wil.RUMAH
	gs.playing = true
	ok(a in pr._pembela(Wil.RUMAH), "yang ikut ketua di rumah ikut menjaga")
	gs.playing = false
	gs.peta = "embun"
	fk.terap("status", {"willow": "perang"})
	ok(pr.serang("w53", 0, [a]).ok, "berangkat")
	ok(sk.murid.satu(a).tugas == "perang" and not a in pr._pembela(Wil.RUMAH), "yang berangkat tidak lagi di rumah: '%s'" % sk.murid.satu(a).tugas)
	ok(not pr.boleh_serang("w53", 0, [a]).ok, "tidak bisa berangkat dua kali")
	fk.terap("status", {"willow": "netral"})
	ok(pr._batal(pr.s.p[0]) and pr.jalan().is_empty(), "pasukan putar balik")
	ok(sk.murid.satu(a).tugas == "ikut", "tugas lama kembali: '%s'" % sk.murid.satu(a).tugas)
	sk.wilayah.ganti_pemilik("w73", "kita", "cerita")
	ok(sk.wilayah.tempatkan("w73", 0, [b]).ok, "berjaga")
	var q: Dictionary = pr._baru("w73", "", false, sk.hari)
	pr._susun(q)
	q.tempur = sk.hari
	ok(b in q.kita.murid and not sk.wilayah.tempatkan("w73", 0, []).ok and not sk.murid.beri_tugas(b, "karavan").ok and not sk.murid.usir(b), "penjaga yang sedang bertempur tidak bisa ditarik")
	pr.s.p.erase(q)
	ok(sk.wilayah.tempatkan("w73", 0, []).ok, "sesudahnya bisa lagi")

func coba(id: String, jenis: String) -> void:
	for i in 60:
		if fk.ajukan(id, jenis).ok: return
		sk.hari += 2
		sk.kas.masuk(50000, "cerita")
		if fk.status(id) == "gencatan": fk.s.f[id].sampai = sk.hari + 10
	ok(false, "%s %s tidak pernah diterima: %s" % [id, jenis, fk._tawar(id, jenis).why])

func test_serang() -> void:
	mulai(21, 40)
	var a := murid(30)
	var b := murid(28)
	var kecil := murid(5, {"lahir": sk.hari - 24 * 12})
	for i in 2: sk.murid.beri_tugas(murid(1), "b:902")      # penjaga barak
	bus.sekte_berubah.emit()
	ok(pr.kapasitas() == 60 and pr.rekrut(40).ok and pr.prajurit() == 40 and not pr.rekrut(9999).ok, "rekrut dibatasi barak (%d)" % pr.kapasitas())
	ok(not pr.serang("w53", 5, []).ok, "harus menyatakan perang dulu")
	ok(not pr.serang("w00", 5, []).ok, "terlalu jauh")
	ok(not pr.serang("w73", 41, []).ok and not pr.serang("w73", 0, []).ok, "jumlah prajurit masuk akal")
	ok(not pr.serang("w73", 5, [kecil]).ok, "anak-anak tidak berperang")
	var kas: int = sk.kas.isi()
	var r: Dictionary = pr.serang("w73", 30, [a, b, a])
	ok(r.ok and sk.kas.isi() == kas - 30 * 4 - 40 and pr.prajurit() == 10, "berangkat dengan bekal: " + r.why)
	ok(not pr.serang("w73", 5, []).ok, "satu pasukan per sasaran")
	ok(not pr.serang("w83", 1, [a]).ok, "murid tidak bisa di dua tempat")
	var no: int = pr.jalan()[0].no
	ok(pr.selesaikan(no).is_empty() and pr.selesaikan(no, {"menang": true}).is_empty(), "belum sampai, belum bisa diselesaikan")
	var p: float = pr.ramalan(no)
	ok(p > 0.5 and is_equal_approx(p, pr.ramalan(no)), "ramalan tetap (%.2f)" % p)
	hari()
	ok(pr.jalan().is_empty() and pr.laporan().size() == 1, "tiba esok hari")
	var l: Dictionary = pr.laporan()[-1]
	ok(l.sisa_kita < 30, "penyerang selalu kehilangan sesuatu")
	ok((sk.wilayah.pemilik("w73") == "kita") == l.menang, "pemilik sesuai hasil")
	ok(sk.murid.satu(a).is_empty() or sk.murid.satu(a).tugas == "", "murid pulang dari medan")
	# Undian mengikuti ramalan: 300 kali dengan daya yang sama.
	var menang := 0
	var harap := 0.0
	for i in 300:
		mulai(1000 + i, 40)
		pr.tambah(20)
		pr.serang("w73", 9, [])
		harap += pr.ramalan(pr.jalan()[0].no)
		sk.hari += 1
		menang += int(pr.selesaikan(pr.jalan()[0].no).menang)
	ok(absf(menang - harap) < 30.0, "menang %d kali, ramalannya %.0f" % [menang, harap])
	# Merebut markas meruntuhkan sekte.
	mulai(33, 70)
	fk.terap("status", {"willow": "perang"})
	pr.tambah(400)
	pr.serang("w53", 400, [])
	sk.hari += 1
	pr.selesaikan(pr.jalan()[0].no)
	ok(fk.status("willow") == "runtuh" and fk.bersatu() == 1 and sk.wilayah.info("w53").garnisun.prajurit > 0, "markas direbut, sekte runtuh, garnisun tinggal")
	ok(not pr.jalan().size() and pr.hitung("menang") == 1, "tercatat menang")
	# Damai di tengah jalan memulangkan pasukan utuh.
	mulai(34, 60)
	fk.terap("status", {"redkite": "perang"})
	sk.wilayah.ganti_pemilik("w73", "kita", "cerita")
	pr.tambah(50)
	ok(pr.serang("w72", 50, []).ok, "menyerang redkite")
	fk.terap("status", {"redkite": "netral"})
	hari()
	ok(pr.jalan().is_empty() and pr.prajurit() >= 45 and fk.status("redkite") == "netral", "pasukan pulang karena damai")
	# Faksi yang sudah lemah masih bisa direbut: ia tidak menarik diri selama pasukan kita di jalan.
	mulai(35, 60)
	sk.wilayah.ganti_pemilik("w64", "kita", "cerita")
	pr.tambah(500)
	fk.s.f.lotus.prajurit = 5
	fk.s.f.lotus.lelah = 4
	ok(fk.ajukan("lotus", "perang").ok and pr.serang("w65", 500, []).ok, "menyerang faksi yang lemah")
	hari()
	ok(pr.laporan().size() == 1, "pasukan sampai dan bertempur, tidak putar balik")
	# Garnisun dan benteng menaikkan peluang, bukan cuma memanggil lawan yang sama besarnya.
	mulai(36, 50)
	pr.tambah(300)
	sk.wilayah.ganti_pemilik("w73", "kita", "cerita")
	var peluang := []
	for x: Array in [[5, 0], [20, 0], [20, 3]]:
		sk.wilayah.tempatkan("w73", x[0], [])
		sk.wilayah.s.w.w73.benteng = x[1]
		peluang.append(pr.peluang(pr.daya_jaga("w73"), pr._daya_serbu("w73")))
	ok(peluang[1] > peluang[0] + 0.1 and peluang[2] > peluang[1] + 0.03, "penjagaan menaikkan peluang bertahan %s" % [peluang])
	sehat("serang")

func test_nyata() -> void:
	mulai(50, 45)
	var orang := Node2D.new()
	orang.add_to_group("player")
	root.add_child(orang)
	var a := murid(20)
	var t := murid(20, {"tokoh": "xiaoman"})
	pr.tambah(20)
	gs.playing = true
	gs.peta = Wil.RUMAH
	gs.hp = gs.max_hp()
	minta.clear()
	sk.terap({"ancam": {"faksi": "willow", "wilayah": "w63", "hari": 1, "daya": 0.8}})
	ok(pr.ancaman().size() == 1 and pr.ancaman()[0].tiba == sk.hari + 1, "ancaman terlihat")
	hari()
	ok(minta.size() == 1, "pertempuran nyata diminta")
	if minta.is_empty(): return
	var i: Dictionary = minta[0]
	for k: String in ["no", "wilayah", "menyerang", "faksi", "kita", "lawan", "tujuan"]: ok(i.has(k), "info punya " + k)
	ok(a in i.kita.murid and i.lawan.jago.size() > 0 and i.lawan.prajurit > 0, "susunan dua pihak")
	pr.selesaikan(i.no, {"menang": "ya"})
	ok(pr.jalan().size() == 1, "hasil tak berbentuk ditolak")
	var ada: int = i.kita.prajurit
	bus.pertempuran_usai.emit({"no": i.no, "menang": true, "sisa_kita": 9999, "sisa_lawan": -5, "gugur": [t, 12345], "luka": [a, a], "pemain_ikut": true})
	ok(pr.hitung("bertahan") == 1 and pr.prajurit() < ada and pr.prajurit() >= ada - 1, "sisa dijepit ke jumlah awal")
	ok(not sk.murid.satu(t).is_empty() and sk.murid.satu(t).luka > 0, "tokoh cerita hanya terluka")
	ok(sk.murid.satu(a).luka > 0, "murid terluka")
	bus.pertempuran_usai.emit({"no": i.no, "menang": true})
	ok(pr.hitung("bertahan") == 1 and pr.hitung("menang") == 1, "tidak bisa menang dua kali")
	# Ditinggal pergi: hari berikutnya diundi dan medannya dibubarkan.
	sk.terap({"ancam": {"faksi": "langit", "wilayah": "w63", "hari": 1, "daya": 0.5}})
	hari()
	ok(pr.jalan().size() == 1 and pr.jalan()[0].tempur > 0, "bertempur")
	var usai := []
	var cb := func(h: Dictionary) -> void: usai.append(h)
	bus.pertempuran_usai.connect(cb)
	hari()
	bus.pertempuran_usai.disconnect(cb)
	ok(pr.jalan().is_empty() and usai.size() == 1, "pertempuran yang ditinggalkan selesai sendiri")
	gs.playing = false
	orang.free()
	sehat("nyata")

func test_cerita() -> void:
	mulai(60, 63)
	for st: String in ["perang", "gencatan", "dagang", "sekutu", "bawahan", "netral", "runtuh", "sekutu", "lebur", "netral"]:
		sk.terap({"status": {"crow": st}})
		ok(fk.status("crow") == st, "cerita memaksa crow " + st)
		sehat("paksa " + st)
	hari(3)
	ok(fk.status("crow") == "netral", "crow yang dihidupkan lagi tetap berdiri")
	sk.terap({"status": {"zhao": "sekutu"}})
	ok(fk.info("zhao").ketua == "Emperor Zhao Heng" and fk.info("crow").ketua == "Yan Zhuo", "ketua sebelum cerita mengubahnya")
	gs.bendera["takhta_kun"] = true
	gs.quest = gs.D.misi("matahari_terbenam") + 1
	ok(fk.info("zhao").ketua == "Emperor Zhao Kun" and fk.info("crow").ketua == "Yan Shuo", "ketua sekte berganti sesuai cerita")
	gs.quest = 0
	gs.bendera.erase("takhta_kun")
	hari(20)
	ok(fk.status("zhao") == "sekutu", "sekutu dari cerita tidak batal sendiri")
	sk.terap({"wilayah": {"w64": "kita", "w53": "crow"}})
	for w: String in sk.wilayah.milik("willow"): sk.wilayah.ganti_pemilik(w, "crow", "uji")      # dalam 20 hari mereka bisa sudah meluas
	hari()
	ok(sk.wilayah.pemilik("w53") == "crow" and not "willow" in fk.daftar(), "sekte yang kehilangan semua daerah runtuh")
	sk.terap({"hubungan": {"azure": -30}, "prajurit": 40})
	ok(pr.prajurit() >= 40, "prajurit cerita masuk")
	# Tiga panji: beberapa ancaman sekaligus, termasuk ke daerah yang bukan milik kita dan pihak yang bukan faksi.
	sk.terap({"ancam": [{"faksi": "crow", "wilayah": "w63", "hari": 1, "daya": 0.8}, {"faksi": "sand", "wilayah": "w00", "hari": 2, "daya": 0.6}, {"faksi": "langit", "wilayah": "w63", "hari": 3, "daya": 1.0}]})
	ok(pr.ancaman().size() >= 3, "tiga ancaman")
	hari(5)
	ok(pr.laporan().size() >= 3, "semua ancaman selesai")
	sehat("cerita")
	# Kalah dari serangan cerita saat misinya menunggu kemenangan: mereka datang lagi, lebih lemah.
	var g := GDScript.new()
	g.source_code = "extends \"res://logic/sekte/perang.gd\"\nfunc _misi_bertahan() -> bool: return s.bertahan < 1\n"
	g.reload()
	var asli := pr
	pr = g.new()
	sk.perang = pr
	mulai(61, 33, 2)
	sk.terap({"ancam": {"faksi": "willow", "wilayah": "w63", "hari": 1, "daya": 30.0}})
	hari()
	ok(pr.hitung("kalah") == 1 and pr.ancaman().size() == 1 and pr.ancaman()[0].faksi == "willow", "serangan cerita diulang sesudah kalah")
	gs.playing = true      # ketua berjaga di rumah tanpa satu prajurit pun
	gs.peta = Wil.RUMAH
	gs.hp = gs.max_hp()
	var lama := 0
	while pr.hitung("bertahan") == 0 and lama < 60:
		hari()
		lama += 1
	gs.playing = false
	ok(pr.hitung("bertahan") > 0, "misi bertahan bisa selesai tanpa persiapan asal ketua di rumah (%d hari)" % lama)
	pr = asli
	sk.perang = asli
	# Misi bertahan: hanya serangan cerita selama misinya berjalan yang dihitung, dan tidak pernah buntu.
	mulai(62, 40, 6)
	pr.tambah(400)
	pr.s.menang = 5
	pr.s.bertahan = 5
	gs.quest = gs.D.misi("bertahan_dulu")
	ok(pr.hitung("bertahan_misi") == 0, "kemenangan lama tidak melompati misi")
	pr._kirim(Wil.RUMAH, "", 1.0, 1)
	hari()
	ok(pr.hitung("bertahan") == 6 and pr.hitung("bertahan_misi") == 0 and pr.ancaman().size() == 1 and pr.ancaman()[0].faksi == "crow", "perampok tidak dihitung, penyerang cerita dikirim ulang")
	lama = 0
	while not gs.quest_progress() >= 3 and lama < 60:
		hari()
		if pr.prajurit() < 300: pr.tambah(200)
		lama += 1
	ok(pr.hitung("bertahan_misi") == 3, "tiga serangan cerita tertahan (%d hari)" % lama)
	gs.quest = gs.D.misi("hujan_hukuman")
	ok(pr.hitung("bertahan_misi") == 0, "misi berikutnya mulai dari nol")
	gs.quest = 0
	ok(sk.hitung("faksi_hidup:crow") == 1 and sk.hitung("faksi_hidup:kita") == 0, "faksi_hidup")

func test_bertahap() -> void:
	# Bab awal: tidak ada yang menyerang sekte yang baru berdiri selain cerita.
	mulai(70, 24, 1)
	fk.terap("status", {"crow": "perang", "willow": "perang"})
	hari(30)
	ok(pr.hitung("menang") + pr.hitung("kalah") == 0 and pr.ancaman().is_empty(), "sekte kecil dibiarkan")
	ok(not fk.boleh_musuhi("zhao", 1) and not fk.boleh_musuhi("crow", 1), "raksasa belum melirik")
	# Serangan mengikuti ukuran kita, bukan seluruh tentara mereka.
	mulai(71, 45)
	for i in 8: murid(25)
	pr.tambah(30)
	fk.terap("status", {"crow": "perang"})
	var banding := []
	for i in 80:
		hari()
		fk.s.f.crow.status = "perang"
		fk.s.f.crow.lelah = 0
		for a: Dictionary in pr.ancaman(): banding.append(a.daya / pr._daya_acuan(a.id))
	ok(not banding.is_empty(), "yang berperang memang menyerang")
	if not banding.is_empty(): ok(banding.max() < 2.5, "serangan sebanding dengan kita (paling besar %.2f)" % banding.max())
	# Semua orang berteman: perampok tetap membuat hitungan bertahan bisa naik.
	mulai(72, 45)
	for i in 8: murid(25)
	pr.tambah(35)
	for id: String in fk.daftar(): fk.terap("status", {id: "sekutu"})
	for i in 160:
		hari()
		if pr.prajurit() < 30: pr.tambah(5)
	ok(pr.hitung("bertahan") >= 3, "bertahan %d kali walau semua sekutu" % pr.hitung("bertahan"))

func test_simpan() -> void:
	mulai(80, 50)
	pr.tambah(60)
	var a := murid(25)
	hari(40)
	pr.serang("w83", 20, [a])
	sk.terap({"ancam": {"faksi": "crow", "wilayah": "w63", "hari": 3, "daya": 0.7}})
	var d: Dictionary = JSON.parse_string(JSON.stringify(sk.simpan()))
	hari(12)
	var satu := JSON.stringify([fk.s, pr.s])
	sk.muat(d)
	world.day = sk.hari
	bus.sekte_berubah.emit()
	hari(12)
	ok(JSON.stringify([fk.s, pr.s]) == satu, "dimuat ulang, nasibnya sama")
	sk.muat({})
	ok(fk.daftar().size() == 19, "simpanan lama tanpa babak dua")

## 300 hari. aktif = pemain ikut bermain: rekrut, berdiplomasi, menyerang; bila tidak, ia hanya berlatih.
func simulasi(sd: int, aktif: bool) -> void:
	mulai(sd, 24 if not aktif else 33, 3)
	for i in 5: murid(18)
	var ganti := [0]
	var cb := func(_w: String) -> void: ganti[0] += 1
	bus.wilayah_berubah.connect(cb)
	var perang := 0
	var puncak := 0
	var mulur := 0
	var lama := 0
	for h in 300:
		if h % 6 == 0: gs.stage = mini(84, gs.stage + 1)
		var t := Time.get_ticks_usec()
		hari()
		lama += Time.get_ticks_usec() - t
		if aktif: _main(h)
		perang = maxi(perang, fk.s.perang.size())
		for id: String in fk.daftar():
			var n: int = sk.wilayah.milik(id).size()
			if h < 150: puncak = maxi(puncak, n)
			mulur = maxi(mulur, n)
		if fails > 20: break
		sehat("seed %d hari %d" % [sd, h])
		if catat and h % 50 == 49: _tulis(sd, h, ganti[0])
	bus.wilayah_berubah.disconnect(cb)
	print("seed %d%s: %d daerah berpindah, faksi terbesar %d daerah (sebelum hari 150: %d), %d faksi berdiri, kosong %d, perang %d/%d/%d, %.1f ms per hari" % [sd, " aktif" if aktif else "",
		ganti[0], mulur, puncak, fk.daftar().size(), sk.wilayah.milik("").size(), pr.s.menang, pr.s.bertahan, pr.s.kalah, lama / 300000.0])
	ok(puncak <= 21, "seed %d: satu faksi memegang %d daerah sebelum hari 150" % [sd, puncak])
	ok(ganti[0] >= 10 and perang > 0, "seed %d: benua membeku (%d pergantian)" % [sd, ganti[0]])
	ok(fk.daftar().size() + fk.bersatu() >= 12, "seed %d: cukup faksi untuk dipersatukan" % sd)
	for id: String in fk.daftar(): ok(fk.s.f[id].prajurit > 0, "seed %d: %s tanpa prajurit" % [sd, id])

func _main(h: int) -> void:
	sk.kas.masuk(300 + gs.stage * gs.stage, "cerita")
	if pr.prajurit() < pr.kapasitas(): pr.rekrut(pr.kapasitas() - pr.prajurit())
	if h % 4 != 0: return
	for id: String in fk.daftar():
		for j: String in ["lebur", "sekutu", "dagang", "damai", "hadiah"]:
			if id != "sand" and id != "crow" and fk._tawar(id, j).ok:
				fk.ajukan(id, j)
				break
	for w: String in Wil.W:
		if sk.wilayah.pemilik(w) != "kita" and sk.wilayah.bertetangga_kita(w):
			var ikut: Array = sk.murid.semua().filter(func(m: Dictionary) -> bool: return m.tugas == "" and sk.murid.boleh_tempur(m)).map(func(m: Dictionary) -> int: return m.no)
			if pr.taksir(w, pr.prajurit(), ikut) > 0.6 and pr.serang(w, pr.prajurit(), ikut).ok: return

func _tulis(sd: int, h: int, n: int) -> void:
	print("  [%d] hari %d, berpindah %d, kita %d, tahap %d" % [sd, h + 1, n, sk.wilayah.milik("kita").size(), gs.stage])
	for id: String in fk.F:
		var f: Dictionary = fk.s.f[id]
		print("    %-9s %-8s hub %4d tanah %2d prajurit %4d murid %3d tahap %2d kas %8d daya %8d" % [id, f.status, f.hub, sk.wilayah.milik(id).size(), f.prajurit, f.murid, f.tahap, f.kas, fk.daya(id)])
