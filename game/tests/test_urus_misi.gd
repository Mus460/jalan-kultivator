extends SceneTree
## Bidang misi: tiap pengaturan berpengaruh, yang dilarang pergi, mode usul, 30 hari, simpan-muat, waktu. ./run.sh headless -s res://tests/test_urus_misi.gd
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
## Watak kosong dari pengaruh misi dan tempur, supaya peluang hanya mengikuti tahap.
func murid(n: int, opsi := {}) -> int:
	var no := 0
	for i in n: no = Mu.masukkan(Mu.buat({"asal": "petani", "bakat": 50, "tahap": i, "lahir": S.hari - 24 * 20, "setia": 60.0, "watak": watak}.merged(opsi, true)))
	return no
var watak := []
## Sekte baru: n murid bertahap 0, 1, ...; `aula` = tingkat Mission Hall (regu = 1 + aula); hanya bidang misi yang bekerja.
func baru(n := 10, aula := 0) -> void:
	GS.new_game("api", 5)
	GS.bendera["benua"] = true
	GS.stage = 60
	S.berdiri = true
	S.hari = 100
	bangunan("aula", 6); bangunan("asrama", 6)
	S.kas.masuk(5000000, "cerita")
	murid(n)
	if aula > 0: murid(aula, {"tahap": 50, "tugas": "b:%d" % bangunan("aula_misi", aula)})
	P.nyalakan(true)
	for b: String in P.BIDANG: if b != "misi": P.atur(b, "_tingkat", 0)
	at("rumah", 0)
	Mu.s.papan = []
## Misi buatan; nomor = urutan di papan mulai 9001.
func misi(o := {}) -> int:
	var no: int = 9001 + Mu.s.papan.size() + Mu.s.jalan.size()
	Mu.s.papan.append({"no": no, "id": "bandit", "nama": "Uji %d" % no, "ket": "", "tingkat": 2, "wilayah": "w73", "lama": 2, "min": 1, "maks": 3, "bahaya": 0.2, "daya": 1, "stone": 100, "barang": {}, "jasa": 8, "sampai": S.hari + 5}.merged(o, true))
	return no
func sehari(n := 1) -> void:
	for i in n:
		S.hari += 1
		P.harian(S.hari)
func at(k: String, v: Variant) -> void: ok("atur " + k, P.atur("misi", k, v))
func jalan() -> Array: return Mu.misi_jalan().map(func(j: Dictionary) -> int: return j.no)
func tahap() -> Array:
	var out := []
	for j: Dictionary in Mu.misi_jalan(): for no: int in j.anggota: out.append(Mu.satu(no).tahap)
	out.sort()
	return out
func macet() -> String: return P.s.macet.get("misi", "")

func _jalan() -> void:
	await process_frame
	GS = root.get_node("GS"); S = root.get_node("Sekte")
	S.set_process(false)
	GS.save_path = "user://save_test_urus_misi.json"
	P = S.pengurus
	Mu = S.murid
	for w: String in Mu.Data.WATAK:
		var d: Dictionary = Mu.Data.WATAK[w]
		if watak.size() < 2 and not d.has("misi") and not d.has("tempur") and (watak.is_empty() or not w in Mu.Data.WATAK[watak[0]].get("lawan", []) and not watak[0] in d.get("lawan", [])): watak.append(w)
	_pilih_misi()
	_pilih_orang()
	_tahan()
	_usul()
	_lama()
	_waktu()
	print("LULUS" if bad == 0 else "GAGAL: %d" % bad)
	quit(mini(bad, 1))

func _pilih_misi() -> void:
	baru(4)
	misi({"tingkat": 3}); at("peluang", 95); sehari()
	ok("peluang kurang", jalan().is_empty() and "Peluang" in macet(), macet())
	at("peluang", 40); sehari()
	ok("peluang diturunkan", jalan() == [9001] and Mu.misi_jalan()[0].peluang >= 0.4 and macet() == "", macet())
	baru()
	misi({"bahaya": 0.5}); at("bahaya", 0); sehari()
	ok("terlalu berbahaya", jalan().is_empty() and "berbahaya" in macet(), macet())
	at("bahaya", 1); sehari()
	ok("bahaya diizinkan", jalan().size() == 1)
	baru()
	misi({"bahaya": 1.2}); at("bahaya", 2); sehari()
	ok("batas berbahaya", jalan().is_empty())
	at("bahaya", 3); sehari()
	ok("sangat berbahaya minta izin", jalan().is_empty() and P.usulan().size() == 1)
	P.s.besar = true; P.s.usul = []; sehari()
	ok("keputusan besar diserahkan", jalan().size() == 1)
	# yang dicari: 9001 mahal, 9002 kayu yang diminta, 9003 jasa, 9004 sebentar
	for x: Array in [["bahan", 9002], ["uang", 9001], ["jasa", 9003], ["nama", 9004]]:
		baru()
		misi({"stone": 900}); misi({"barang": {"kayu": 5}}); misi({"jasa": 90}); misi({"lama": 1, "stone": 1, "jasa": 1})
		P.s.minta = {"pembangun": {"kayu": 5}}
		at("cari", x[0])
		P._bagi(); P.bidang("misi").kerja()      # bukan harian(): permintaan bidang yang mati dihapus di sana
		ok("cari " + x[0], jalan() == [x[1]], jalan())
	baru()
	misi({"stone": 900}); misi({"barang": {"kayu": 5}})
	S.kas.simpan_barang("kayu", 5)
	P.s.minta = {"pembangun": {"kayu": 5}}
	P._bagi(); P.bidang("misi").kerja()
	ok("yang sudah ada di gudang tidak dicari", jalan() == [9001], jalan())
	baru(10, 2)
	for i in 5: misi()
	at("sisa", 3); sehari()
	ok("semua disisakan", jalan().is_empty() and "disisakan" in macet(), macet())
	at("sisa", 2); sehari()
	ok("satu regu", jalan().size() == 1)
	at("sisa", 0); sehari()
	ok("semua regu", jalan().size() == 3)
	sehari()
	ok("regu habis tidak dianggap macet", jalan().size() == 3 and macet() == "", macet())
	baru(12, 5)
	for i in 6: misi()
	sehari()
	ok("batas tindakan sehari", jalan().size() == P.langkah("misi"), jalan())

func _pilih_orang() -> void:
	baru()
	misi(); sehari()
	ok("satu yang terkuat", tahap() == [9], tahap())
	for x: Array in [[1, [8, 9]], [2, [7, 8, 9]]]:
		baru()
		misi(); at("besar", x[0]); sehari()
		ok("besar regu %d" % x[0], tahap() == x[1], tahap())
	baru()
	misi(); at("dulu", "pas"); sehari()
	var t: int = tahap()[0]
	ok("yang pas-pasan", t < 9 and Mu.misi_jalan()[0].peluang >= 0.75, t)
	baru()
	misi()
	ok("yang lebih lemah tidak cukup", Mu.peluang_misi(9001, [Mu.semua()[t - 1].no]) < 0.75)
	baru()
	misi(); at("rumah", 9); at("besar", 2); sehari()
	ok("sembilan tinggal di rumah", tahap() == [9], tahap())
	baru()
	misi(); at("rumah", 10); sehari()
	ok("semua tinggal di rumah", jalan().is_empty() and "murid" in macet(), macet())
	# yang boleh pergi: tahap 9 bekerja, 8 selalu berlatih, 7 tetap, 6 terluka, 5 ikut, 4 kepala, 3 tokoh, 2 anak, 1 di bawah umur, 0 selalu bekerja
	for x: Array in [[0, []], [1, [8]], [2, [9]]]:
		baru()
		var a: Array = Mu.semua()
		var sawah := bangunan("sawah", 2)
		a[9].tugas = "b:%d" % sawah
		P.atur_khusus("pelatih", str(a[8].no), "latih"); P.atur_khusus("pelatih", str(a[7].no), "tetap"); P.atur_khusus("pelatih", str(a[0].no), "kerja")
		a[6].luka = 9; a[5].tugas = "ikut"; a[3].tokoh = "heshi"; a[2].asal = "anak"; a[1].lahir = S.hari - 24 * 10
		P.angkat("kuil", a[4].no)
		misi({"tingkat": 1}); at("siapa", x[0])
		if x[0] == 2: a[8].luka = 9
		sehari()
		ok("yang boleh pergi %d" % x[0], tahap() == x[1], tahap())
	baru()
	Mu.semua()[9].tugas = "b:%d" % bangunan("sawah", 2)
	misi(); at("siapa", 2); sehari()
	ok("yang menganggur didahulukan", tahap() == [8], tahap())
	baru(0, 2)
	misi(); at("siapa", 2); sehari()
	ok("petugas Mission Hall tinggal", jalan().is_empty(), tahap())

func _tahan() -> void:
	baru()
	misi()
	S.perang._kirim(S.Wil.RUMAH, "", 50.0, 3)
	sehari()
	ok("rumah terancam, semua tinggal", jalan().is_empty() and "diserang" in macet(), macet())
	S.perang.s.p = []
	for i in GS.D.QUESTS.size(): if GS.D.QUESTS[i].id == "malam_obor": GS.quest = i
	sehari()
	ok("misi cerita bertahan", jalan().is_empty() and "diserang" in macet(), macet())
	GS.quest = 0
	sehari()
	ok("sesudah aman berangkat lagi", jalan().size() == 1)

func _usul() -> void:
	baru(10, 2)
	for i in 4: misi({"sampai": S.hari + 50})
	P.atur("misi", "_tingkat", 1)
	var dulu := JSON.stringify([Mu.s, S.kas.s])
	sehari(4)
	ok("usul tidak mengubah apa pun", JSON.stringify([Mu.s, S.kas.s]) == dulu)
	var u: Array = P.usulan()
	var orang := []
	for x: Dictionary in u: orang.append_array(x.aksi.murid)
	ok("satu usulan tiap regu, orangnya tidak rangkap", u.size() == 3 and orang.all(func(no: int) -> bool: return orang.count(no) == 1), u)
	S.muat(JSON.parse_string(JSON.stringify(S.simpan())))
	u = P.usulan()
	var tolak: int = u[0].aksi.no
	P.tolak(u[0].no)
	var setuju: Dictionary = P.usulan()[0]
	ok("disetujui sesudah dimuat", P.setujui(setuju.no).ok and jalan() == [setuju.aksi.no], jalan())
	sehari()
	ok("yang ditolak diganti misi lain", P.usulan().size() == 2 and P.usulan().all(func(x: Dictionary) -> bool: return x.aksi.no != tolak), P.usulan())
	P.atur_khusus("pelatih", str(P.usulan()[0].aksi.murid[0]), "tetap")
	ok("ditandai tetap sesudah diusulkan", not P.setujui(P.usulan()[0].no).ok)

func _lama() -> void:
	baru(40, 4)
	bangunan("gudang", 3); bangunan("sawah", 3)
	P.pulihkan("misi")
	at("siapa", 2); at("bahaya", 2)
	S.kas.simpan_barang("beras", 100); S.kas.simpan_barang("kayu", 7)
	P.s.minta = {"pembangun": {"kayu": 7}}
	GS.inv["kayu"] = 9; GS.stones = 777
	var tas: Dictionary = GS.inv.duplicate(true)
	var W := root.get_node("World")
	W.day = S.hari
	for i in 30:
		W.day += 1
		S.hari += 1
		S._satu_hari()
		var p: Array = S.periksa()
		ok("sehat hari %d" % i, p.is_empty(), p)
		ok("batas regu", Mu.misi_jalan().size() <= Mu.regu() or P.s.catat[-1].hari < S.hari)      # petugas Mission Hall yang terluka mengurangi regu
		if i == 15:
			ok("ada yang di jalan saat disimpan", not Mu.misi_jalan().is_empty())
			var a: Dictionary = JSON.parse_string(JSON.stringify(S.simpan()))
			S.muat(a)
			ok("simpan muat sama", JSON.stringify(S.simpan()) == JSON.stringify(S.bulat(a)))
	ok("banyak misi selesai", Mu.hitung("misi_selesai") > 10, Mu.hitung("misi_selesai"))
	ok("tidak pernah mengeluarkan uang", P.s.catat.all(func(x: Dictionary) -> bool: return x.biaya == 0))
	ok("gudang tidak diambil, tas dan uang pribadi utuh", S.kas.gudang("kayu") >= 7 and GS.inv == tas and GS.stones == 777)
	print("  30 hari: %d misi dikirim, %d berhasil, %d gugur" % [P.s.catat.size(), Mu.hitung("misi_selesai"), S.log_kabar.filter(func(k: Dictionary) -> bool: return "meninggal" in k.t and "dalam misi" in k.t).size()])
	for x: Dictionary in P.s.catat.slice(0, 4): print("  ", x.hari, " ", x.t)

func _waktu() -> void:
	for cara: String in ["kuat", "pas"]:
		baru(1, 6)
		S.kas.s.gudang["beras"] = 100000
		bangunan("asrama", 6); bangunan("gudang", 6)
		for i in 299: murid(1, {"tahap": i % 30, "bakat": 1 + i % 90})
		var sawah := bangunan("sawah", 6)
		for m: Dictionary in Mu.semua().slice(20, 32): m.tugas = "b:%d" % sawah
		P.pulihkan("misi")
		at("dulu", cara); at("siapa", 2); at("bahaya", 2)
		var W := root.get_node("World")
		W.day = S.hari
		var t: Array[int] = []
		var kirim := 0
		var banding: Array[int] = []
		for i in 40:
			P.s.setel["misi:_tingkat"] = 0      # dunia tetap berjalan, kerja() dipanggil dan diukur sendiri
			W.day += 1
			S.hari += 1
			S._satu_hari()
			P.s.setel["misi:_tingkat"] = 2
			P._bagi()
			var n: int = Mu.misi_jalan().size()
			var a := Time.get_ticks_usec()
			P.bidang("misi").kerja()
			t.append(Time.get_ticks_usec() - a)
			kirim += Mu.misi_jalan().size() - n
			a = Time.get_ticks_usec()
			Mu.daya_semua()
			banding.append(Time.get_ticks_usec() - a)
		t.sort(); banding.sort()
		print("  kerja() %d murid, %s: tengah %d us, terburuk %d us, %d misi; daya_semua() %d us" % [Mu.jumlah(), cara, t[20], t[-1], kirim, banding[20]])
		ok("cukup murah", t[20] < 3 * banding[20], [t[20], banding[20]])      # dibanding hitungan lain, karena laptop dipakai banyak proses
