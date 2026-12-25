extends SceneTree
## Bidang diplomat: tiap pengaturan dan sikap berpengaruh, usulan, penjagaan cerita, uang, 30 hari, simpan-muat. ./run.sh headless -s res://tests/test_urus_diplomat.gd
var bad := 0
var GS: Node
var S: Node
var P: RefCounted
var A: RefCounted
var D: RefCounted
func _init() -> void: _jalan.call_deferred()
func ok(n: String, c: bool, info: Variant = "") -> void:
	if not c: bad += 1; print("GAGAL ", n, " ", info)

## Keadaan awal yang sama untuk tiap uji: sekte sudah berdiri, kaya, dan cuma sekte dalam `pakai` yang diurus.
func segar(pakai: Array, stage := 40) -> void:
	GS.new_game("api", 5)
	GS.bendera["benua"] = true
	GS.quest = GS.D.misi("doa_pertama")
	GS.stage = stage
	S.baru()
	S.berdiri = true
	S.hari = 50
	S.kas.masuk(400000, "cerita")
	P.nyalakan(true)
	for f: String in A.F: P.atur_khusus("diplomat", f, "jauhi")
	for f: String in A.F: A.s.f[f].hub = 0      # yang dijauhi tidak perlu diapa-apakan
	for f: String in pakai: P.atur_khusus("diplomat", f, "otomatis")
	P.atur("diplomat", "hemat", 0)
	P.s.besar = true
	P._timbang(); P._bagi()
## Bidang ini saja, sehari.
func kerja() -> Array:
	var n: int = P.s.catat.size()
	S.hari += 1
	P._timbang(); P._bagi()
	P.s.macet.erase("diplomat")
	D.kerja()
	return P.s.catat.slice(n).map(func(x: Dictionary) -> String: return x.t)
func sampai(f: String, st: String, n := 60) -> bool:
	for i in n:
		kerja()
		if A.status(f) == st: return true
	return false
func sikap(f: String) -> String: return D._sikap()[f][0]

func _jalan() -> void:
	await process_frame
	GS = root.get_node("GS")
	S = root.get_node("Sekte")
	S.set_process(false)
	GS.save_path = "user://save_test_urus_diplomat.json"
	P = S.pengurus; A = S.faksi; D = P.bidang("diplomat")

	# batas hubungan di sini harus sama dengan faksi.gd
	segar([], 90)
	for j: String in D.HUB:
		var a := {}
		for h: int in [D.HUB[j] - 1, D.HUB[j]]:
			A.s.f.mudlotus.hub = h
			A.s.f.mudlotus.status = "sekutu" if j == "lebur" else "netral"
			a[h] = A._tawar("mudlotus", j).why.begins_with("Hubungan minimal")
		ok("HUB " + j, a.values() == [true, false], a)

	# jumlah kawan, bentrok, keseimbangan
	segar(A.F.keys())
	P.atur("diplomat", "sekutu", 0)
	ok("nol kawan", not "rangkul" in D._sikap().values().map(func(x: Array) -> String: return x[0]))
	P.atur("diplomat", "sekutu", 5)
	var s: Dictionary = D._sikap()
	var kawan: Array = s.keys().filter(func(f: String) -> bool: return s[f][0] == "rangkul")
	ok("lima kawan", kawan.size() == 5, kawan)
	ok("tidak saling bermusuhan", kawan.all(func(a: String) -> bool: return kawan.all(func(b: String) -> bool: return A.antar(a, b) > -40)), kawan)
	ok("watak perang dijauhi", s.crow[0] == "jauhi")
	P.atur_khusus("diplomat", "crimson", "rangkul"); P.atur_khusus("diplomat", "frost", "rangkul")
	ok("dua musuh tidak dirangkul bersama", sikap("crimson") == "rangkul" and D._sikap().frost == ["jauhi", "crimson"])
	kerja()
	ok("bentrok dijelaskan", "bermusuhan" in P.s.macet.get("diplomat", ""), P.s.macet)
	segar(A.F.keys())
	P.atur("diplomat", "sekutu", 1)
	A.s.f.thunder.prajurit = 90000      # terkuat dan paling ramah, musuhnya cuma satu
	A.s.f.thunder.hub = 90
	A.s.antar["mudlotus|thunder"] = -60
	ok("yang terkuat tidak dirangkul", sikap("thunder") != "rangkul" and sikap("mudlotus") == "rangkul", D._sikap())
	P.atur("diplomat", "imbang", false)
	ok("tanpa keseimbangan", sikap("thunder") == "rangkul", D._sikap())

	# gaya
	segar(["stonefrog", "mudlotus"], 90)
	P.atur("diplomat", "gaya", "tunduk")
	ok("gaya cari bawahan", "tundukkan" in D._sikap().values().map(func(x: Array) -> String: return x[0]))
	var tepi: String = S.Wil.tetangga(S.Wil.RUMAH)[0]
	S.wilayah.ganti_pemilik(tepi, "stonefrog", "cerita")
	P.atur("diplomat", "gaya", "lawan")
	ok("gaya cari lawan", sikap("stonefrog") == "musuhi", D._sikap())
	A.s.antar["mudlotus|stonefrog"] = 80
	A._ubah_status("mudlotus", "sekutu")
	ok("teman kawan tidak dilawan", sikap("stonefrog") != "musuhi")

	# rangkul sampai sekutu; dagang berhenti di dagang; jauhi cuma jaga damai
	segar([])
	P.atur_khusus("diplomat", "ninecrane", "rangkul"); P.atur_khusus("diplomat", "mudlotus", "dagang")
	ok("rangkul jadi sekutu", sampai("ninecrane", "sekutu"), [A.hubungan("ninecrane"), P.s.macet])
	ok("dagang saja", A.status("mudlotus") == "dagang", A.status("mudlotus"))
	ok("dijauhi tidak disentuh", A.hubungan("lotus") == 0 and A.status("lotus") == "netral")
	A.s.f.sand.hub = -30
	ok("jauhi menjaga damai", kerja().any(func(t: String) -> bool: return "Drifting Sand" in t))

	# hadiah dan peluang
	segar([])
	P.atur_khusus("diplomat", "redkite", "rangkul")
	P.atur("diplomat", "hadiah", 0)
	ok("tanpa hadiah", kerja().is_empty() and "batas hadiah" in P.s.macet.get("diplomat", ""), P.s.macet)
	P.atur("diplomat", "hadiah", 3000)
	ok("dengan hadiah", kerja().size() == 1)
	segar([])
	P.atur_khusus("diplomat", "redkite", "rangkul")
	P.atur("diplomat", "hemat", 3)
	ok("hadiah menurut pemasukan", kerja().is_empty() and "pemasukan" in P.s.macet.get("diplomat", ""), P.s.macet)
	S.kas.masuk(100000, "pajak")
	ok("pemasukan cukup", kerja().size() == 1, P.s.macet)
	A.s.f.redkite.hub = 52
	A.s.f.redkite.status = "dagang"
	A.s.f.redkite.jeda.clear()
	var c: float = A._tawar("redkite", "sekutu").peluang * 100.0
	ok("peluang di tengah", c > 10.0 and c < 95.0, c)
	P.s.besar = false
	P.atur("diplomat", "peluang", 95)
	kerja()
	ok("peluang tinggi menunggu", P.usulan().is_empty())
	P.atur("diplomat", "peluang", 10)
	kerja(); kerja()
	ok("peluang rendah berangkat, usulan tidak kembar", P.usulan().size() == 1 and P.usulan()[0].aksi == {"j": "sekutu", "f": "redkite"}, P.usulan())
	ok("menunggu jawabanmu dulu", A.status("redkite") == "dagang")

	# damai
	for x: Array in [[0, 40, false], [1, 40, true], [1, 100, false], [2, 100, true]]:
		segar([], x[1])
		P.atur("diplomat", "peluang", 10)
		P.atur("diplomat", "damai", x[0])
		if x[1] == 40: A.s.f.sand.prajurit = 5000
		A._ubah_status("sand", "perang")
		ok("damai %s" % [x], (sampai("sand", "netral", 20) or A.status("sand") == "gencatan") == x[2], [A.status("sand"), P.s.macet])
	segar([], 100)
	A._ubah_status("sand", "perang")
	for i in 2: S.perang.s.usai.append({"faksi": "sand", "hari": S.hari, "menang": false})
	P.atur("diplomat", "peluang", 95)
	ok("kalah terus dianggap terdesak", sampai("sand", "gencatan", 8) or A.status("sand") == "netral")

	# perang: batas, keunggulan, perbatasan, perjanjian, cerita
	segar([], 60)
	P.atur_khusus("diplomat", "stonefrog", "musuhi")
	kerja()
	ok("tidak berbatasan", A.status("stonefrog") == "netral" and "berbatasan" in P.s.macet.get("diplomat", ""))
	S.wilayah.ganti_pemilik(tepi, "stonefrog", "cerita")
	P.atur("diplomat", "perang", 0)
	kerja()
	ok("tidak pernah memulai", A.status("stonefrog") == "netral")
	P.atur("diplomat", "perang", 1)
	A.s.f.stonefrog.prajurit = int(A.daya_kita() / 1.75 / A.daya_prajurit("stonefrog"))
	kerja()
	ok("kurang unggul", A.status("stonefrog") == "netral" and "minta 175%" in P.s.macet.diplomat, P.s.macet)
	P.atur("diplomat", "unggul", 100)
	A._ubah_status("stonefrog", "dagang")
	kerja()
	ok("tidak ingkar janji", A.status("stonefrog") == "dagang")
	A._ubah_status("stonefrog", "netral")
	P.s.besar = false
	kerja()
	ok("perang selalu diusulkan dulu", A.status("stonefrog") == "netral" and P.usulan().size() == 1)
	ok("disetujui", P.setujui(P.usulan()[0].no).ok and A.status("stonefrog") == "perang")
	P.atur_khusus("diplomat", "willow", "musuhi")
	S.wilayah.ganti_pemilik(S.Wil.tetangga(S.Wil.RUMAH)[1], "willow", "cerita")
	kerja()
	ok("batas perang sekaligus", A.status("willow") == "netral" and P.usulan().is_empty())
	P.atur("diplomat", "perang", 2)
	GS.quest = GS.D.misi("tagihan")
	kerja()
	ok("tokoh cerita dijaga", P.usulan().is_empty() and "cerita" in P.s.macet.diplomat and not D.boleh({"j": "perang", "f": "willow"}).ok)
	GS.quest = GS.D.misi("bertahan_dulu")
	A._ubah_status("crow", "perang")
	P.atur("diplomat", "damai", 2); P.atur("diplomat", "peluang", 10); P.s.besar = true
	for i in 6: kerja()
	ok("perang buatan cerita dibiarkan", A.status("crow") == "perang")

	# tundukkan sampai lebur
	segar([], 90)
	P.atur_khusus("diplomat", "mudlotus", "tundukkan")
	ok("jadi bawahan", sampai("mudlotus", "bawahan"), [A.hubungan("mudlotus"), P.s.macet])
	ok("lalu lebur", sampai("mudlotus", "lebur", 90), [A.hubungan("mudlotus"), P.s.macet])

	# usul dulu: tidak ada yang berubah
	segar(A.F.keys())
	P.atur("diplomat", "_tingkat", 1)
	var dulu := JSON.stringify([A.s, S.kas.s])
	for i in 3: kerja()
	ok("usul tidak mengubah apa pun", P.usulan().size() > 0 and JSON.stringify([A.s, S.kas.s]) == dulu)
	var hub: int = A.hubungan(P.usulan()[0].aksi.f)
	ok("usulan disetujui jalan", P.usulan()[0].aksi.j != "hadiah" or P.setujui(P.usulan()[0].no).ok and A.hubungan(P.usulan()[0].aksi.f) >= hub)
	ok("sasaran", D.sasaran().size() == A.daftar().size() and D.sasaran().all(func(x: Dictionary) -> bool: return x.id is String and x.nama != "" and x.ket != ""))

	# 30 hari dengan 300 murid, disimpan dan dimuat di tengah
	segar(A.F.keys(), 45)
	for i in 300: S.murid.masukkan({"tahap": i % 30})
	P.minta("bengkel", "teh", 7)
	var tas := JSON.stringify([GS.inv, GS.stones])
	var gudang := JSON.stringify(S.kas.s.gudang)
	var t := []
	for i in 30:
		S.hari += 1
		A.harian(S.hari)
		P._timbang(); P._bagi()
		var isi: int = S.kas.isi()
		var dana: int = P.dana("diplomat")
		var n: int = P.s.catat.size()
		var m := Time.get_ticks_usec()
		D.kerja()
		t.append(Time.get_ticks_usec() - m)
		ok("dalam anggaran", isi - S.kas.isi() <= dana and P.s.catat.size() - n <= P.langkah("diplomat"), [i, isi - S.kas.isi(), dana])
		if i == 15:
			S.muat(JSON.parse_string(JSON.stringify(S.simpan())))
			ok("muat", S.periksa().is_empty() and P.khusus("diplomat", "crow") == "otomatis", S.periksa())
	ok("tas, uang pribadi, gudang utuh", JSON.stringify([GS.inv, GS.stones]) == tas and JSON.stringify(S.kas.s.gudang) == gudang)
	ok("periksa", S.periksa().is_empty(), S.periksa())
	ok("punya kawan", A.kawan_kita().size() >= 1, P.s.macet)
	t.sort()
	var k := Time.get_ticks_usec()
	for i in 20: A.daya_kita()
	print("murid %d, nilai tengah %d us, terlama %d us, daya_kita %d us" % [S.murid.jumlah(), t[15], t[-1], (Time.get_ticks_usec() - k) / 20])
	print("LULUS" if bad == 0 else "GAGAL: %d" % bad)
	quit(mini(bad, 1))
