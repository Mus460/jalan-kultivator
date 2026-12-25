extends SceneTree
## Penjaga gerbang: tiap pengaturan, usulan, 30 hari simulasi, simpan-muat, waktu. ./run.sh headless -s res://tests/test_urus_gerbang.gd
var bad := 0
var GS: Node
var S: Node
var P: RefCounted
var M: RefCounted
var G: RefCounted
func _init() -> void: _jalan.call_deferred()
func ok(n: String, c: bool, info: Variant = "") -> void:
	if not c: bad += 1; print("GAGAL ", n, " ", info)

func bangun(id: String, lv: int) -> void:
	S.bangunan.s.b.append({"no": S.bangunan.s.no, "id": id, "x": 2 + S.bangunan.s.no * 10, "y": 2, "lv": lv, "sisa": 0, "rusak": 0.0, "pindah": false})
	S.bangunan.s.no += 1
	S.bangunan._lupa()

## Sekte kecil berisi aula dan asrama, hanya bidang gerbang yang hidup.
func awal(setel := {}) -> void:
	S.baru()
	S.berdiri = true
	S.hari = 100
	bangun("aula", 2)
	bangun("asrama", 2)
	S.kas.masuk(100000, "cerita")
	P.nyalakan(true)
	for b: String in P.BIDANG: P.atur(b, "_tingkat", 2 if b == "gerbang" else 0)
	for k: String in setel: ok("atur " + k, P.atur("gerbang", k, setel[k]))
func calon(bakat: int, o := {}) -> int:
	M._calon_baru({"bakat": bakat, "akar": "api", "watak": ["jujur", "tenang"], "asal": "petani", "lahir": S.hari - 20 * 24, "pendam": 0}.merged(o, true), 3)
	return M.calon()[-1].no
func murid_baru(o := {}) -> int: return M.masukkan({"bakat": 20, "watak": ["jujur", "tenang"], "asal": "petani", "lahir": S.hari - 20 * 24}.merged(o, true))
func hari() -> void:
	P.s.macet.erase("gerbang")
	P._timbang(); P._bagi()
	G.kerja()
func masuk(no: int) -> bool: return not M.satu(no).is_empty()
func menunggu(no: int) -> bool: return M.calon().any(func(m: Dictionary) -> bool: return m.no == no)

func _jalan() -> void:
	await process_frame
	GS = root.get_node("GS")
	S = root.get_node("Sekte")
	S.set_process(false)
	GS.save_path = "user://save_test_urus_gerbang.json"
	GS.new_game("api", 5)
	GS.bendera["benua"] = true
	P = S.pengurus
	M = S.murid
	G = P.bidang("gerbang")

	awal({"longgar": "tidak"})
	var a := calon(25)
	var b := calon(40)
	hari()
	ok("bakat minimum", not masuk(a) and menunggu(a) and masuk(b))
	P.atur("gerbang", "bakat", 20)
	hari()
	ok("bakat minimum turun", masuk(a))

	awal({"longgar": "tidak"})
	a = calon(25, {"akar": "es"})
	b = calon(60, {"watak": ["malas", "jujur"]})
	hari()
	ok("bawaan akar dan watak", not masuk(a) and masuk(b))
	awal({"longgar": "tidak"})
	ok("khusus", P.atur_khusus("gerbang", "es", "suka") and P.atur_khusus("gerbang", "malas", "tolak") and not P.atur_khusus("gerbang", "malas", "x"))
	a = calon(25, {"akar": "es"})
	b = calon(60, {"watak": ["malas", "jujur"]})
	hari()
	ok("akar disukai, watak ditolak", masuk(a) and not masuk(b))
	ok("sasaran", G.sasaran().size() == 33 and G.sasaran().all(func(x: Dictionary) -> bool: return x.nama != "" and x.ket != ""))

	awal({"longgar": "tidak"})
	a = calon(90, {"lahir": S.hari - 60 * 24})
	hari()
	ok("umur", not masuk(a))
	P.atur("gerbang", "longgar", "bakat")
	hari()
	ok("istimewa melewati umur", masuk(a))

	awal({"longgar": "bakat"})
	bangun("sawah", 2)
	a = calon(10)
	hari()
	ok("kurang petugas belum dilonggarkan", G._kurang_petugas() > 0 and not masuk(a))
	P.atur("gerbang", "longgar", "kerja")
	hari()
	ok("kurang petugas", masuk(a))
	while G._kurang_petugas() > 0: murid_baru()
	a = calon(10)
	hari()
	ok("petugas cukup", not masuk(a))

	awal({"ranjang": 3})
	while M.jumlah() < M.tempat() - 3: murid_baru()
	a = calon(60)
	b = calon(85)
	hari()
	ok("ranjang cadangan", not masuk(a) and masuk(b) and "Ranjang" in P.s.macet.get("gerbang", ""), P.s.macet)
	P.atur("gerbang", "ranjang", 1)
	hari()
	ok("ranjang cadangan dikurangi", masuk(a) and M.jumlah() == M.tempat() - 1)

	awal({"maks": 5})
	while M.jumlah() < 5: murid_baru()
	a = calon(90)
	hari()
	ok("batas murid", not masuk(a) and P.s.macet.has("gerbang"))
	P.atur("gerbang", "maks", 10)
	hari()
	ok("batas murid naik", masuk(a))

	awal({"gaji": 10})
	S.kas.bayar(S.kas.isi() - 20, "gaji")
	a = calon(60)
	hari()
	ok("jaga gaji", not masuk(a) and "Kas" in P.s.macet.get("gerbang", ""))
	P.atur("gerbang", "gaji", 0)
	hari()
	ok("gaji tidak dijaga", masuk(a) and S.kas.isi() == 20)

	awal({"longgar": "tidak", "gagal": "biarkan"})
	a = calon(10, {"lutut": true})
	M.calon()[-1].lutut = true      # yang sudah berlutut pasti pergi kalau ditolak
	b = calon(10, {"asal": "cerita"})
	hari()
	ok("dibiarkan", menunggu(a) and menunggu(b) and "lolos" in P.s.macet.get("gerbang", ""))
	P.atur("gerbang", "gagal", "tolak")
	hari()
	ok("ditolak, kecuali calon cerita", not menunggu(a) and menunggu(b))

	# Mengeluarkan murid: besar, bawaan mati, dan ada yang kebal.
	awal()
	var jahat := murid_baru({"setia": 10.0})
	var kebal := [murid_baru({"setia": 1.0, "asal": "anak"}), murid_baru({"setia": 1.0, "asal": "cerita"}), murid_baru({"setia": 1.0, "pangkat": "tetua"}), murid_baru({"setia": 1.0, "pangkat": "wakil"}), murid_baru({"setia": 1.0, "tugas": "ikut"}), murid_baru({"setia": 1.0, "tokoh": "heshi"}), murid_baru({"setia": 1.0})]
	P.angkat("misi", kebal[-1])
	hari()
	ok("usir bawaan mati", masuk(jahat) and P.usulan().is_empty())
	P.atur("gerbang", "usir", 20)
	hari(); hari()
	ok("usir jadi usulan", masuk(jahat) and P.usulan().size() == 1 and P.usulan()[0].aksi == {"j": "usir", "no": jahat}, P.usulan())
	ok("usir disetujui", P.setujui(P.usulan()[0].no).ok and not masuk(jahat))
	P.s.besar = true
	hari()
	ok("yang kebal tetap tinggal", kebal.all(masuk) and P.usulan().is_empty())
	for no: int in kebal: ok("kebal lewat boleh", not G.boleh({"j": "usir", "no": no}).ok)
	jahat = murid_baru({"setia": 10.0})
	hari()
	ok("keputusan besar diizinkan", not masuk(jahat))

	# Batas tindakan sehari, yang terbaik dulu.
	awal()
	for i in 6: calon(40 + i)
	hari()
	ok("tiga sehari, terbaik dulu", M.jumlah() == 3 and M.semua().map(func(m: Dictionary) -> int: return m.bakat) == [45, 44, 43])

	# Usul dulu: tidak ada yang berubah sampai disetujui, juga lewat simpan-muat.
	awal({"_tingkat": 1, "gagal": "tolak", "longgar": "tidak", "usir": 20})
	P.minta("kuil", "kayu", 7)
	S.kas.simpan_barang("kayu", 7)
	a = calon(60)
	calon(5)
	murid_baru({"setia": 5.0})
	var dulu := JSON.stringify([M.s, S.kas.s, GS.inv, GS.stones, P.s.minta])
	hari(); hari()
	ok("usul tidak mengubah apa pun", JSON.stringify([M.s, S.kas.s, GS.inv, GS.stones, P.s.minta]) == dulu)
	ok("usulan tidak kembar", P.usulan().size() == 3, P.usulan())
	S.muat(JSON.parse_string(JSON.stringify(S.simpan())))
	hari()
	ok("sesudah dimuat tetap tidak kembar", P.usulan().size() == 3, P.usulan())
	for u: Dictionary in P.usulan().duplicate(): ok("disetujui " + u.t, P.setujui(u.no).ok)
	ok("usulan dikerjakan", masuk(a) and P.usulan().is_empty() and M.jumlah() == 1)

	# Tiga puluh hari penuh dengan simpan-muat di tengah.
	awal({"gagal": "tolak", "usir": 30})
	P.s.besar = true
	var tas := JSON.stringify([GS.inv, GS.stones])
	for i in 30:
		S.hari += 1
		S._satu_hari()
		if i == 14: S.muat(JSON.parse_string(JSON.stringify(S.simpan())))
		ok("periksa hari %d" % i, S.periksa().is_empty(), S.periksa())
	ok("sekte bertambah", M.jumlah() > 5 and M.jumlah() < M.tempat(), M.jumlah())
	ok("hanya gerbang yang bekerja, tanpa biaya", P.laporan().size() > 5 and P.laporan().all(func(x: Dictionary) -> bool: return x.b == "gerbang" and x.biaya == 0))
	ok("tas pemain", JSON.stringify([GS.inv, GS.stones]) == tas)

	awal()
	for i in 7: bangun("asrama", 8)
	bangun("sawah", 8)
	for i in 297: murid_baru()
	S.kas.masuk(10000000, "cerita")
	# Hari biasa: tiga calon menunggu, tidak ada ranjang untuk mereka. Lalu hari menerima, lalu hari tersibuk.
	P.atur("gerbang", "ranjang", 3)
	var biasa := _ukur(3)
	P.atur("gerbang", "ranjang", 1)
	var terima := _ukur(3)
	P.atur("gerbang", "usir", 10)
	P.atur("gerbang", "gagal", "tolak")
	print("kerja() nilai tengah dengan 300 murid: biasa %d us, menerima dua %d us, gerbang penuh %d us" % [biasa, terima, _ukur(12)])
	ok("cukup cepat", biasa < 1000)      # sasaran 300 us; longgar karena laptop dipakai banyak proses
	print("LULUS" if bad == 0 else "GAGAL: %d" % bad)
	quit(mini(bad, 1))

func _ukur(n: int) -> int:
	var waktu := []
	for i in 41:
		while M.calon().size() < n: calon(5 + M.calon().size() * 25 % 60)
		while M.jumlah() > 297: M._keluar(M.semua()[-1])
		P._bagi()
		var t := Time.get_ticks_usec()
		G.kerja()
		waktu.append(Time.get_ticks_usec() - t)
	waktu.sort()
	return waktu[20]
