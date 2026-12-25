extends SceneTree
## Bidang pelatih: tiap pengaturan berpengaruh, mode usul, gudang dan titipan, 30 hari, simpan-muat, waktu. ./run.sh headless -s res://tests/test_urus_pelatih.gd
var bad := 0
var GS: Node
var S: Node
var P: RefCounted
var Mu: RefCounted
func _init() -> void: _jalan.call_deferred()
func ok(n: String, c: bool, info: Variant = "") -> void:
	if not c: bad += 1; print("GAGAL ", n, " ", info)

func bangunan(id: String, lv: int) -> int:
	var b: Dictionary = S.bangunan.s
	b.b.append({"no": b.no, "id": id, "x": 2 + b.no % 18 * 13, "y": 2 + b.no / 18 * 9, "lv": lv, "sisa": 0, "rusak": 0.0, "pindah": false})
	b.no += 1
	return b.no - 1
func murid(n: int, opsi := {}) -> int:
	var no := 0
	for i in n: no = Mu.masukkan(Mu.buat({"asal": "petani", "bakat": 10 + i % 80, "tahap": 0, "lahir": S.hari - 24 * 20, "setia": 60.0}.merged(opsi, true)))
	return no
## Sekte baru: 1 sawah tingkat 2 (4 petugas), n murid berbakat 10, 11, ...; hanya pelatih yang bekerja.
func baru(n := 10) -> void:
	GS.new_game("api", 5)
	GS.bendera["benua"] = true
	GS.stage = 40
	S.berdiri = true
	S.hari = 100
	bangunan("aula", 6); bangunan("asrama", 6); bangunan("sawah", 2)
	S.kas.masuk(1000000, "cerita")
	murid(n)
	P.nyalakan(true)
	for b: String in P.BIDANG: if b != "pelatih": P.atur(b, "_tingkat", 0)
	for k: String in ["alat", "pil"]: P.atur("pelatih", k, "tidak")
	P.atur("pelatih", "gilir", 0)
	P.atur("pelatih", "jaga", 0)
	P.atur("pelatih", "promosi", "luar")
func sehari(n := 1) -> void:
	for i in n:
		S.hari += 1
		P.harian(S.hari)
func at(k: String, v: Variant) -> void: ok("atur " + k, P.atur("pelatih", k, v))
func kerja() -> Array: return Mu.semua().filter(func(m: Dictionary) -> bool: return m.tugas.begins_with("b:"))
func bakat(a: Array) -> Array:
	var out := a.map(func(m: Dictionary) -> int: return m.bakat)
	out.sort()
	return out
func ada_minta(id: String) -> int: return P.s.minta.get("pelatih", {}).get(id, 0)

func _jalan() -> void:
	await process_frame
	GS = root.get_node("GS"); S = root.get_node("Sekte")
	S.set_process(false)
	GS.save_path = "user://save_test_urus_pelatih.json"
	P = S.pengurus
	Mu = S.murid
	_tugas()
	_pangkat()
	_barang()
	_usul()
	_lama()
	_waktu()
	print("LULUS" if bad == 0 else "GAGAL: %d" % bad)
	quit(mini(bad, 1))

func _tugas() -> void:
	baru(); sehari()
	ok("yang bakatnya kecil mengisi sawah", bakat(kerja()) == [10, 11, 12, 13], bakat(kerja()))
	at("latih", 80); sehari()
	ok("bagian latihan", kerja().size() == 2, kerja().size())
	ok("sebab macet", P.s.macet.has("pelatih"))
	at("latih", 100); sehari()
	ok("semua berlatih", kerja().is_empty())
	baru()
	for m: Dictionary in Mu.semua(): m.tahap = 30 - m.bakat      # makin berbakat makin rendah tahapnya
	at("siapa", "kuat"); sehari()
	ok("yang kuat berlatih", bakat(kerja()) == [16, 17, 18, 19], bakat(kerja()))
	at("siapa", "tertinggal"); sehari(3)
	ok("tanpa giliran tidak ditukar", bakat(kerja()) == [16, 17, 18, 19])
	at("gilir", 2); sehari(2)
	ok("giliran menukar", bakat(kerja()) == [10, 11, 12, 13], bakat(kerja()))
	baru(4)
	at("latih", 0); sehari()
	ok("semua bekerja", kerja().size() == 4)
	at("jaga", 2); sehari()
	ok("penjaga disisakan", kerja().size() == 2 and Mu.penjaga().size() == 2)
	sehari(3)
	ok("penjaga tidak bolak-balik", kerja().size() == 2 and P.s.catat.size() == 2, P.s.catat)
	# pilihan per murid
	baru()
	var no: Array = Mu.semua().map(func(m: Dictionary) -> int: return m.no)
	P.atur_khusus("pelatih", str(no[0]), "tetap")
	P.atur_khusus("pelatih", str(no[1]), "latih")
	P.atur_khusus("pelatih", str(no[9]), "kerja")
	Mu.satu(no[2]).luka = 5
	Mu.satu(no[3]).tugas = "ikut"
	sehari()
	ok("pilihan per murid", bakat(kerja()) == [14, 15, 16, 19] and Mu.satu(no[3]).tugas == "ikut", bakat(kerja()))
	P.atur_khusus("pelatih", str(no[4]), "tetap")
	P.atur_khusus("pelatih", str(no[5]), "latih")
	at("latih", 100); sehari()
	ok("tetap tidak ditarik", bakat(kerja()) == [14, 19], bakat(kerja()))
	ok("sasaran", P.bidang("pelatih").sasaran().size() == 10 and P.bidang("pelatih").sasaran()[0].id == str(no[0]))

func _pangkat() -> void:
	baru(12)
	for m: Dictionary in Mu.semua(): m.tahap = 25; m.jasa = 300
	sehari(4)
	ok("tidak dinaikkan", Mu.semua().all(func(m: Dictionary) -> bool: return m.pangkat == "luar"))
	at("promosi", "dalam"); sehari(9)
	ok("sampai murid dalam", Mu.semua().all(func(m: Dictionary) -> bool: return m.pangkat == "dalam"))
	at("promosi", "tetua"); sehari(12)
	ok("tetua lewat usulan", Mu.hitung("murid_inti") == 12 and Mu.semua().all(func(m: Dictionary) -> bool: return m.pangkat == "inti") and P.usulan().size() == 1, P.usulan())
	ok("tetua disetujui", P.setujui(P.usulan()[0].no).ok and Mu.semua().any(func(m: Dictionary) -> bool: return m.pangkat == "tetua"))
	baru(3)
	for m: Dictionary in Mu.semua(): m.tahap = 5; m.jasa = 50
	at("promosi", "inti"); P.atur("pelatih", "_bobot", 0); sehari(3)
	ok("tanpa anggaran tidak naik gaji", Mu.semua().all(func(m: Dictionary) -> bool: return m.pangkat == "luar") and P.s.macet.has("pelatih"))

func _barang() -> void:
	baru(6)
	S.kas.simpan_barang("p_latih", 5)
	S.kas.simpan_barang("ped1", 1); S.kas.simpan_barang("ped2", 1)
	GS.inv["p_latih"] = 9; GS.inv["ped5"] = 1; GS.inv["p_luka"] = 3; GS.stones = 777
	var tas: Dictionary = GS.inv.duplicate(true)
	sehari(2)
	ok("tidak dibagi", S.kas.gudang("p_latih") == 5 and S.kas.gudang("ped2") == 1)
	at("pil", "bakat"); at("sisa", 3); sehari()
	ok("pil untuk yang berbakat, sisanya tinggal", S.kas.gudang("p_latih") == 3 and Mu.semua().filter(func(m: Dictionary) -> bool: return m.xp > 0).map(func(m: Dictionary) -> int: return m.bakat) == [14, 15])
	ok("memesan pil", ada_minta("p_latih") == 6 and ada_minta("p_luka") == 0)
	for m: Dictionary in Mu.semua(): m.xp = 0.0
	Mu.semua()[0].tahap = 2
	at("pil", "kuat"); at("sisa", 2); sehari()
	ok("pil untuk yang kuat", Mu.semua()[0].xp > 0.0)
	Mu.semua()[5].tahap = 3
	for m: Dictionary in Mu.semua().slice(1, 5): m.tahap = 3
	Mu.semua()[0].xp = 0.0
	at("pil", "tertinggal"); at("sisa", 1); sehari()
	ok("pil untuk yang tertinggal", Mu.semua()[0].xp > 0.0)
	Mu.semua()[1].luka = 4
	at("sisa", 0)
	P.minta("bengkel", "p_latih", 1); sehari()
	ok("titipan bidang lain utuh", S.kas.gudang("p_latih") == 1)
	ok("obat dipesan, tas pemain utuh", ada_minta("p_luka") == 1 and Mu.semua()[1].luka == 4 and GS.inv == tas)
	S.kas.simpan_barang("p_luka", 1); GS.kunci["p_luka"] = true; sehari()
	ok("barang terkunci utuh", S.kas.gudang("p_luka") == 1)
	GS.kunci.clear(); sehari()
	ok("yang luka diobati", Mu.semua()[1].luka == 1)
	Mu.semua()[1].luka = 0
	at("alat", "kuat"); sehari()
	var urut: Array = Mu.semua().filter(func(m: Dictionary) -> bool: return m.alat.senjata != "")
	ok("alat untuk yang kuat", urut.size() == 2 and urut.all(func(m: Dictionary) -> bool: return m.tahap == 3) and ada_minta("jub1") == 3, urut.size())
	S.kas.simpan_barang("ped3", 1)
	Mu.semua()[0].tugas = "ikut"
	at("alat", "tempur"); sehari()
	ok("alat untuk yang bertempur", Mu.semua()[0].alat.senjata == "ped3")
	S.kas.simpan_barang("ped4", 1)
	Mu.semua()[2].bakat = 99
	at("alat", "bakat"); sehari()
	ok("alat untuk yang berbakat", Mu.semua()[2].alat.senjata == "ped4")
	ok("tas dan uang pribadi utuh", GS.inv == tas and GS.stones == 777)

func _usul() -> void:
	baru()
	S.kas.simpan_barang("p_latih", 5); S.kas.simpan_barang("ped1", 2)
	at("pil", "bakat"); at("alat", "kuat"); at("gilir", 1); at("promosi", "inti")
	for m: Dictionary in Mu.semua(): m.tahap = 5; m.jasa = 50
	P.atur("pelatih", "_tingkat", 1)
	var dulu := JSON.stringify([Mu.s, S.kas.s])
	sehari(5)
	ok("usul tidak mengubah apa pun", JSON.stringify([Mu.s, S.kas.s]) == dulu)
	ok("empat usulan, tidak berulang", P.usulan().size() == 4, P.usulan())
	S.muat(JSON.parse_string(JSON.stringify(S.simpan())))
	sehari()
	ok("usulan utuh sesudah dimuat", P.usulan().size() <= 4 and P.usulan().size() >= 1 and S.periksa().is_empty(), S.periksa())
	for u: Dictionary in P.usulan().duplicate(): if u.aksi.j == "tugas": P.setujui(u.no)
	ok("disetujui jalan", kerja().size() == 4)
	baru()
	P.atur("pelatih", "_tingkat", 1); sehari()
	P.tolak(P.usulan()[0].no); sehari()
	ok("yang ditolak diganti orang lain", P.usulan().size() == 1 and P.usulan()[0].aksi.isi[0][0] == Mu.semua()[4].no, P.usulan())

func _lama() -> void:
	baru(40)
	for b: String in ["kebun", "kolam", "arena", "klinik", "tambang"]: if S.bangunan.D.B.has(b): bangunan(b, 2)
	P.pulihkan("pelatih")
	S.kas.simpan_barang("p_latih", 40); S.kas.simpan_barang("ped1", 20); S.kas.simpan_barang("beras", 60)
	var tas: Dictionary = GS.inv.duplicate(true)
	var uang: int = GS.stones
	var W := root.get_node("World")
	W.day = S.hari
	for i in 30:
		W.day += 1
		S.hari += 1
		S._satu_hari()
		var p: Array = S.periksa()
		ok("sehat hari %d" % i, p.is_empty(), p)
		ok("batas tindakan", P.s.catat.filter(func(x: Dictionary) -> bool: return x.hari == S.hari).size() <= P.langkah("pelatih"))
		if i == 15:
			var a: Dictionary = JSON.parse_string(JSON.stringify(S.simpan()))
			S.muat(a)
			ok("simpan muat sama", JSON.stringify(S.simpan()) == JSON.stringify(S.bulat(a)))
	ok("ada kerja, latihan, dan catatan", kerja().size() > 10 and Mu.semua().any(func(m: Dictionary) -> bool: return m.tugas == "") and P.s.catat.size() > 5, [kerja().size(), P.s.catat.size()])
	ok("tas utuh", GS.inv == tas and GS.stones == uang)
	for x: Dictionary in P.s.catat.slice(0, 8): print("  ", x.hari, " ", x.t)

func _waktu() -> void:
	baru(300)
	for i in 4: for b: String in ["sawah", "kebun", "tambang", "arena"]: bangunan(b, 6)
	P.pulihkan("pelatih")
	S.kas.simpan_barang("p_latih", 30); S.kas.simpan_barang("ped1", 60)
	for m: Dictionary in Mu.semua(): m.tahap = m.no % 30; m.jasa = m.no % 90; m.pangkat = "inti" if m.tahap >= 12 else "dalam" if m.tahap >= 4 else "luar"
	P.atur("pelatih", "_tingkat", 0)      # dunia tetap berjalan, kerja() dipanggil dan diukur sendiri
	var W := root.get_node("World")
	W.day = S.hari
	var t: Array[int] = []
	var diam: Array[int] = []      # hari tanpa tindakan
	var banding: Array[int] = []
	for i in 40:
		W.day += 1
		S.hari += 1
		S._satu_hari()
		P.s.setel["pelatih:_tingkat"] = 2
		P._bagi()
		P.s.minta.clear()
		var n: int = P.s.catat.size()
		var a := Time.get_ticks_usec()
		P.bidang("pelatih").kerja()
		var b := Time.get_ticks_usec()
		t.append(b - a)
		if P.s.catat.size() == n: diam.append(b - a)
		P.s.setel["pelatih:_tingkat"] = 0
		a = Time.get_ticks_usec()
		Mu.daya_semua()
		banding.append(Time.get_ticks_usec() - a)
	t.sort(); diam.sort(); banding.sort()
	print("  kerja() 300 murid: tengah %d us, terburuk %d us; %d hari tanpa tindakan tengah %d us, tercepat %d us; daya_semua() %d us" % [t[20], t[-1], diam.size(), diam[diam.size() / 2], diam[0], banding[20]])
	ok("cukup murah", t[20] < 4 * banding[20], [t[20], banding[20]])      # dibanding hitungan lain, karena laptop dipakai banyak proses
