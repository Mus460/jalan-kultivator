extends SceneTree
## Bidang kuil: tiap pengaturan berpengaruh, usulan, simpanan iman, 30 hari, kecepatan. ./run.sh headless -s res://tests/test_urus_kuil.gd
var bad := 0
var GS: Node
var S: Node
var P: RefCounted
var awal := ""
func _init() -> void: _jalan.call_deferred()
func ok(n: String, c: bool, info: Variant = "") -> void:
	if not c: bad += 1; print("GAGAL ", n, " ", info)

## Keadaan tenang: tidak ada yang perlu, iman 1500 dari 3000.
func mulai(setel := {}, iman := 1500) -> void:
	S.muat(JSON.parse_string(awal))
	P = S.pengurus
	S.dewa.terap("iman", iman - S.dewa.iman())
	for k: String in setel: ok("atur " + k, P.atur("kuil", k, setel[k]), setel[k])
func hari(n := 1) -> Array:
	var dulu: int = P.laporan().size()
	for i in n:
		S.hari += 1
		P.harian(S.hari)
	return P.laporan().slice(dulu).map(func(x: Dictionary) -> String: return x.t)
func pakai(m: String) -> bool: return S.dewa.s.siap.get(m, 0) > S.hari
func luka(n: int) -> void: for i in n: S.murid.semua()[i].luka = 3
func resah(n: float) -> void: S.wilayah.s.w.w73.resah = n
func lapar(hari_: int) -> void:
	S.kas.s.gudang = {"beras": int(S.murid.biaya_harian().porsi) * hari_} if hari_ > 0 else {}
func serang() -> void: S.perang._kirim("w63", "zhao", 1e9, 3)

func _jalan() -> void:
	await process_frame
	GS = root.get_node("GS")
	S = root.get_node("Sekte")
	S.set_process(false)
	GS.save_path = "user://save_test_urus_kuil.json"
	GS.new_game("api", 5)
	GS.bendera["benua"] = true
	S.berdiri = true
	S.hari = 10
	P = S.pengurus
	P.nyalakan(true)
	for b: String in P.BIDANG: P.atur(b, "_tingkat", 2 if b == "kuil" else 0)
	hari()
	ok("tertutup menjelaskan syarat", "Demigod" in P.s.macet.kuil and "Temple" in P.s.macet.kuil and P._b.kuil.sasaran().is_empty(), P.s.macet)
	GS.stage = 80
	for b: Array in [["kuil_dewa", 2], ["gudang", 6], ["asrama", 8], ["asrama", 8], ["aula", 8]]:
		S.bangunan.s.b.append({"no": S.bangunan.s.no, "id": b[0], "x": 20 * S.bangunan.s.no, "y": 40, "lv": b[1], "sisa": 0, "rusak": 0.0, "pindah": false})
		S.bangunan.s.no += 1
	S.wilayah.terap("wilayah", {"w73": "kita", "w74": "kita"})
	for i in 20: S.murid.masukkan({"nama": "Murid %d" % i, "setia": 80.0})
	S.kas.masuk(500000, "cerita")
	S.kas.simpan_barang("beras", int(S.murid.biaya_harian().porsi) * 12)
	awal = JSON.stringify(S.simpan())

	mulai()
	ok("terbuka", S.dewa.terbuka() and S.dewa.iman_maks() == 3000 and P._b.kuil.sasaran().size() == S.dewa.MUKJIZAT.size())
	ok("tenang berarti diam", hari(3).is_empty() and S.dewa.iman() == 1500, P.laporan())
	mulai({}, 3000)
	resah(0.0); S.wilayah.s.w.w74.resah = 0.0
	hari(3)
	ok("iman penuh dipakai, simpanan tetap", S.dewa.iman() < 2400 and S.dewa.iman() >= 900, S.dewa.iman())
	ok("yang tak berguna tidak dipanggil", not pakai("sembuh") and not pakai("tenang"))

	# ambang
	for x: Array in [["resah", 20, 50, func() -> void: resah(30.0), "tenang"], ["luka", 10, 50, func() -> void: luka(4), "sembuh"],
			["makan", 10, 3, func() -> void: lapar(5), "hujan"], ["setia", 90, 40, func() -> void: pass, "mimpi"]]:
		mulai({x[0]: x[1]}); x[3].call(); hari()
		ok("%s = %d memanggil %s" % [x[0], x[1], x[4]], pakai(x[4]), S.dewa.s.siap)
		mulai({x[0]: x[2]}); x[3].call(); hari()
		ok("%s = %d menunggu" % [x[0], x[2]], not pakai(x[4]))
	# simpanan dan pembukanya
	mulai({"sisa": 50}); resah(50.0); hari()
	ok("simpanan 50 menahan", not pakai("tenang") and "kurang" in P.s.macet.get("kuil", ""), P.s.macet)
	mulai({"sisa": 0}, 200); resah(50.0); hari()
	ok("simpanan 0 melepas", pakai("tenang"))
	for x: Array in [["semua", true, true], ["diserang", false, true], ["tidak", false, false]]:
		mulai({"darurat": x[0]}, 500); resah(75.0); hari()
		ok("darurat %s, hampir berontak" % x[0], pakai("tenang") == x[1])
		mulai({"darurat": x[0]}, 500); serang(); hari()
		ok("darurat %s, diserang" % x[0], pakai("penjaga") == x[2], S.dewa.s.siap)
	# yang didahulukan
	for x: Array in [["rakyat", "tenang", "sembuh"], ["murid", "sembuh", "tenang"]]:
		mulai({"dahulu": x[0]}, 1100); resah(50.0); luka(10); hari()
		ok("dahulukan " + x[0], pakai(x[1]) and not pakai(x[2]), S.dewa.s.siap)
	mulai({"dahulu": "jaga"}); S.perang.s.prajurit = 0; hari()
	ok("dahulukan jaga tanpa ranjang prajurit", not pakai("penjaga"))
	mulai({"dahulu": "luar"}); hari()
	ok("dahulukan luar", pakai("tanda"))
	mulai({"dahulu": "murid"}, 1300); resah(50.0); hari()
	ok("mengumpulkan untuk yang didahulukan", not pakai("tenang") and "Fated Meeting" in P.s.macet.get("kuil", ""), P.s.macet)
	# tujuan tanda
	for x: Array in [["terburuk", "willow"], ["terbaik", "ledger"]]:
		mulai({"dahulu": "luar", "tujuan": x[0]})
		S.faksi.s.f.willow.hub = -90
		S.faksi.s.f.ledger.hub = 80
		hari()
		ok("tanda " + x[0], S.faksi.hubungan(x[1]) == (-82 if x[1] == "willow" else 88), S.faksi.hubungan(x[1]))
	mulai({"dahulu": "luar", "tujuan": "tetangga"})
	var jauh: Array = S.faksi.daftar().filter(func(f: String) -> bool: return not S.wilayah.milik(f).any(func(w: String) -> bool: return S.wilayah.bertetangga_kita(w)))
	for f: String in jauh: S.faksi.s.f[f].hub = -95
	S.wilayah.terap("wilayah", {S.Wil.tetangga("w74").filter(func(w: String) -> bool: return S.wilayah.pemilik(w) != "kita")[0]: "ledger"})
	jauh.erase("ledger")
	hari()
	ok("tanda tetangga", pakai("tanda") and jauh.all(func(f: String) -> bool: return S.faksi.hubungan(f) == -95))
	# per mukjizat
	mulai(); P.atur_khusus("kuil", "tanda", "sering"); hari()
	ok("sering", pakai("tanda"))
	mulai(); P.atur_khusus("kuil", "tenang", "jangan"); resah(90.0); hari()
	ok("jangan", not pakai("tenang"))
	# permintaan bidang lain
	mulai(); P.minta("bengkel", "embun_awan", 3); hari()
	ok("bahan yang dicari", pakai("panen") and S.kas.gudang("embun_awan") == 3)
	# tindakan sehari
	mulai({"sisa": 0}, 3000)
	for m: String in S.dewa.MUKJIZAT: P.atur_khusus("kuil", m, "sering")
	resah(50.0); luka(10)
	ok("paling banyak tiga sehari", hari().size() == P.LANGKAH)
	# mode usul
	mulai({"_tingkat": 1}, 1100); resah(50.0); luka(10)
	var sebelum := JSON.stringify([S.dewa.s, S.kas.s, S.murid.s, S.wilayah.s])
	hari()
	ok("usul tidak mengubah apa pun", JSON.stringify([S.dewa.s, S.kas.s, S.murid.s, S.wilayah.s]) == sebelum)
	hari(3)
	ok("satu usulan, iman tidak dijanjikan dua kali", P.usulan().size() == 1, P.usulan())
	S.muat(JSON.parse_string(JSON.stringify(S.simpan())))
	ok("usulan selamat dari simpan-muat", P.usulan().size() == 1 and P.setujui(P.usulan()[0].no).ok and S.dewa.s.jumlah == 1, P.usulan())
	mulai({"_tingkat": 1}); resah(50.0); hari(); P.tolak(P.usulan()[0].no); hari(3)
	ok("yang ditolak tidak diulang", P.usulan().is_empty())

	# 30 hari dengan semua modul, dimuat ulang tiap 10 hari
	mulai({"dahulu": "murid"}, 2900)
	P.minta("bengkel", "kayu", 5)
	var tas := JSON.stringify([GS.stones, GS.inv])
	for i in 30:
		resah(50.0)
		root.get_node("World").day += 1
		S.hari += 1
		S._satu_hari()
		ok("periksa hari %d" % i, S.periksa().is_empty(), S.periksa())
		if i % 10 == 9: S.muat(JSON.parse_string(JSON.stringify(S.simpan())))
	ok("30 hari bekerja", S.dewa.s.jumlah > 3, P.laporan())
	ok("tidak mentok penuh", S.dewa.iman() < S.dewa.iman_maks())
	ok("uang dan tas pemain utuh", JSON.stringify([GS.stones, GS.inv]) == tas)
	ok("titipan bidang lain utuh, tanpa biaya", P.laporan().all(func(x: Dictionary) -> bool: return x.b == "kuil" and x.biaya == 0))

	# kecepatan
	mulai()
	while S.murid.jumlah() < 300: S.murid.masukkan({"nama": "M%d" % S.murid.jumlah(), "setia": 80.0})
	S.kas.s.gudang.beras = 5000
	var t := []
	for i in 201:
		S.hari += 1
		P._bagi()
		var a := Time.get_ticks_usec()
		P._b.kuil.kerja()
		t.append(Time.get_ticks_usec() - a)
	t.sort()
	print("kerja() tengah %d us, terlama %d us" % [t[100], t[200]])
	ok("cepat", t[100] < 300, t[100])
	print("LULUS" if bad == 0 else "GAGAL: %d" % bad)
	quit(mini(bad, 1))
