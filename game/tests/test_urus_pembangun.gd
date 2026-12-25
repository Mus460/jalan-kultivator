extends SceneTree
## Kepala Tukang: tiap pengaturan berpengaruh, usulan, bahan yang dijaga, 30 hari simulasi, simpan-muat. ./run.sh headless -s res://tests/test_urus_pembangun.gd
var bad := 0
var GS: Node
var S: Node
var P: RefCounted
var B: RefCounted
func _init() -> void: _jalan.call_deferred()
func ok(n: String, c: bool, info: Variant = "") -> void:
	if not c: bad += 1; print("GAGAL ", n, " ", info)

const BANYAK := {"kayu": 5000, "batu": 5000, "ore": 2000, "herb": 500, "kertas": 500, "giok": 500, "sutra": 500, "daging": 500, "formasi": 20}
## Sekte berisi bangunan {jenis: tingkat}; hanya bidang ini yang menyala dan seluruh anggaran miliknya.
func _baru(isi: Dictionary, bahan: Dictionary, uang := 1000000, murid := 0) -> void:
	GS.new_game("api", 5)
	GS.bendera["benua"] = true
	S.baru()
	S.berdiri = true
	S.hari = 1
	for t: String in isi:
		var p: Dictionary = B.letak(t)
		var petak: Vector2i = p.petak if p.ok else Vector2i(1, 1)
		B.s.b.append({"no": B.s.no, "id": t, "x": petak.x, "y": petak.y, "lv": isi[t], "sisa": 0, "rusak": 0.0, "pindah": false})
		B.s.no += 1
	B._lupa()
	S.kas.masuk(uang, "cerita")
	S.kas.s.gudang = bahan.duplicate()
	for i in murid: S.murid.masukkan({"tahap": 3, "watak": []})
	GS.stones = 777
	for k: String in BANYAK: GS.inv[k] = 9999
	P.nyalakan(true)
	P.s.aturan = []
	for b: String in P.BIDANG: P.atur(b, "_tingkat", 2 if b == "pembangun" else 0)
	P.atur("bendahara", "sehari", 100)
	P.atur("bendahara", "cadangan", 1)
	P.atur("pembangun", "petugas", false)
func _ubah(k: String, v: Variant) -> void: ok("atur " + k, P.atur("pembangun", k, v))
func _teks() -> Array: return P.s.catat.map(func(x: Dictionary) -> String: return x.t)
func _hari() -> Array:
	var dari: int = P.s.catat.size()
	P.harian(S.hari)
	return _teks().slice(dari)
func _tas_utuh(n: String) -> void:
	ok(n + ": tas dan uang pemain utuh", GS.stones == 777 and BANYAK.keys().all(func(k: String) -> bool: return GS.inv[k] == 9999), [GS.stones, GS.inv])

func _jalan() -> void:
	await process_frame
	GS = root.get_node("GS")
	S = root.get_node("Sekte")
	S.set_process(false)
	GS.save_path = "user://save_test_pembangun.json"
	P = S.pengurus
	B = S.bangunan
	_pengaturan()
	_jaga()
	_usul()
	_simulasi()
	_cepat()
	print("LULUS" if bad == 0 else "GAGAL: %d" % bad)
	quit(mini(bad, 1))

func _pengaturan() -> void:
	var dasar := {"aula": 4, "sawah": 2, "meditasi": 2, "menara": 2, "pasar": 2}
	for x: Array in [["produksi", "Spirit Rice Field"], ["murid", "Meditation Pavilion"], ["pertahanan", "Watch Tower"], ["dagang", "Market Street"]]:
		_baru(dasar, BANYAK)
		_ubah("baru", 0); _ubah("dulu", x[0]); _ubah("aula", false)
		var t := _hari()
		ok("dulu " + x[0], t.size() == 3 and t[0] == "Menaikkan %s ke tingkat 3" % x[1], t)
	_baru(dasar, BANYAK)
	_ubah("baru", 0)
	ok("Main Hall dulu", _hari()[0] == "Menaikkan Main Hall ke tingkat 5")
	_tas_utuh("naik")
	_baru(dasar, BANYAK)
	_ubah("baru", 0); _ubah("aula", false)
	ok("Main Hall menunggu", not "Menaikkan Main Hall ke tingkat 5" in _hari())
	_baru(dasar, BANYAK)
	_ubah("baru", 0); _ubah("maks", 2)
	ok("tingkat maksimum", _hari().is_empty() and P.s.macet.has("pembangun"), P.s.catat)
	for n: int in [1, 2]:
		_baru(dasar, BANYAK)
		_ubah("sibuk", n)
		ok("pekerjaan sekaligus %d" % n, _hari().size() == n and B.s.antre.size() == n and _hari().is_empty())
	# sisakan bahan Main Hall: tingkat 5 butuh 188 kayu dan 188 batu
	for simpan: bool in [true, false]:
		_baru({"aula": 4, "asrama": 1, "gudang": 4, "penggergajian": 4, "tambang": 4}, {"kayu": 200, "batu": 30})
		_ubah("baru", 0); _ubah("sisakan", simpan)
		ok("sisakan %s" % simpan, ("Menaikkan Disciple Dormitory ke tingkat 2" in _hari()) != simpan, _teks())
		if simpan: ok("bahan Main Hall diminta", P.s.minta.pembangun.batu >= 188 and P.dicari().batu >= 158, P.s.minta)
	# bangunan baru
	_baru({"aula": 1, "asrama": 1}, BANYAK)
	_ubah("baru", 0); _ubah("maks", 1)
	ok("baru: tidak boleh", _hari().is_empty())
	_ubah("baru", 1); _ubah("dulu", "murid")
	for i in 60: P.harian(S.hari); B.s.antre.clear(); for b: Dictionary in B.s.b: if b.sisa > 0: b.sisa = 0; b.lv = 1
	ok("baru: satu tiap jenis", B.daftar().size() > 8 and B.daftar().all(func(b: Dictionary) -> bool: return P.bidang("pembangun")._jumlah(b.id) == 1), _teks())
	_ubah("baru", 2)
	ok("baru: sebanyak perlu", _hari().any(func(t: String) -> bool: return t.contains(" ke-2")), P.s.macet)
	# petugas
	_baru({"aula": 3, "sawah": 1}, BANYAK)
	P.atur_khusus("pembangun", "aula", "jangan")
	_ubah("baru", 0); _ubah("petugas", true)
	ok("tanpa murid tidak naik", _hari().is_empty() and P.s.macet.pembangun.begins_with("Murid petugasnya"), P.s.macet)
	_baru({"aula": 3, "sawah": 1}, BANYAK, 1000000, 4)
	_ubah("baru", 0); _ubah("aula", false); _ubah("petugas", true)
	ok("ada murid, naik", _hari().has("Menaikkan Spirit Rice Field ke tingkat 2"), _teks())
	# khusus
	_baru(dasar, BANYAK)
	_ubah("baru", 0); _ubah("aula", false); _ubah("sibuk", 1)
	ok("khusus sah", P.atur_khusus("pembangun", "pasar", "dulukan") and not P.atur_khusus("pembangun", "pasar", "x") and P.bidang("pembangun").sasaran().size() == B.D.B.size(), P.bidang("pembangun").sasaran().size())
	ok("dulukan", _hari() == ["Menaikkan Market Street ke tingkat 3"], _teks())
	_baru(dasar, BANYAK)
	P.samakan("pembangun", "jangan")
	ok("jangan", _hari().is_empty(), _teks())

func _jaga() -> void:
	# yang dikejar pemain menang atas "jangan", dan bahannya tidak dipakai yang lain
	var isi := {"aula": 4, "asrama": 1, "pustaka": 1, "gudang": 4, "penggergajian": 4, "tambang": 4}
	_baru(isi, {"kayu": 110, "kertas": 10, "batu": 500})
	_ubah("baru", 0); _ubah("sisakan", false); _ubah("maks", 1)
	P.atur_khusus("pembangun", "pustaka", "jangan")
	S.kas.kejar("pustaka", 3)
	_ubah("maks", 4); _ubah("aula", false)
	ok("bahan yang dikejar utuh", _hari().is_empty() and S.kas.gudang("kayu") == 110, _teks())
	ok("yang dikejar diminta", P.s.minta.pembangun.kertas == 35 and P.dicari().kertas == 25, P.s.minta)
	S.kas.s.gudang.kertas = 35
	ok("yang dikejar dikerjakan", _hari() == ["Menaikkan Scripture Pavilion ke tingkat 2"] and S.kas.s.kejar.is_empty(), _teks())
	_baru({"aula": 1, "asrama": 1}, BANYAK)
	S.kas.kejar("pustaka")
	_ubah("aula", false); _ubah("sibuk", 1)
	ok("Main Hall membuka yang dikejar", _hari() == ["Menaikkan Main Hall ke tingkat 2"], _teks())
	# gudang penuh batu: kayunya tidak akan pernah genap untuk Main Hall, jadi Storehouse boleh memakai simpanannya
	_baru({"aula": 3, "gudang": 1, "pasar": 1, "dermaga": 1}, {"kayu": 90, "batu": 510})
	ok("gudang penuh tidak buntu", _hari().any(func(t: String) -> bool: return t.contains("Storehouse")), P.s.macet)
	# titipan bidang lain, anggaran, dan tas
	_baru({"aula": 4, "sawah": 1}, {"kayu": 20})
	_ubah("baru", 0); _ubah("aula", false); _ubah("sisakan", false)
	P.s.minta.pedagang = {"kayu": 10}      # pedagang bekerja belakangan, jadi titipan kemarin masih berlaku
	ok("titipan bidang lain utuh", _hari().is_empty() and S.kas.gudang("kayu") == 20, _teks())
	_tas_utuh("gudang kurang")
	_baru({"aula": 4, "sawah": 1}, BANYAK, 300)
	_ubah("baru", 0); _ubah("aula", false); _ubah("sisakan", false)
	P.atur("bendahara", "sehari", 10)
	ok("di atas anggaran", _hari().is_empty() and S.kas.isi() == 300 and P.s.macet.pembangun.begins_with("Uang untuk Spirit Rice Field"), P.s.macet)
	# aksi yang basi atau ngawur
	var b: RefCounted = P.bidang("pembangun")
	ok("aksi basi ditolak", not b.boleh({"j": "naik", "id": "sawah", "no": 2, "ke": 5}).ok and not b.boleh({"j": "bangun", "id": "x", "ke": 1}).ok and not b.boleh({"j": "bongkar", "no": 2}).ok)

func _usul() -> void:
	_baru({"aula": 4, "sawah": 2, "meditasi": 2, "pasar": 2}, BANYAK)
	_ubah("_tingkat", 1); _ubah("baru", 0); _ubah("sibuk", 3)
	var kas: int = S.kas.isi()
	P.harian(1)
	var n: int = P.usulan().size()
	P.harian(2); P.harian(3)
	ok("usulan tidak menumpuk", n == 3 and P.usulan().size() == 3 and P.s.no == 3, P.usulan())
	ok("usul tidak mengubah apa pun", S.kas.isi() == kas and S.kas.s.gudang == BANYAK and B.s.antre.is_empty())
	S.muat(JSON.parse_string(JSON.stringify(S.simpan())))
	ok("usulan ikut tersimpan", P.usulan().size() == 3 and S.periksa().is_empty(), S.periksa())
	var c: Dictionary = P.setujui(P.usulan()[0].no)
	ok("disetujui sesudah dimuat", c.ok and B.s.antre.size() == 1 and P.usulan().size() == 2, c)
	S.kas.s.gudang = {}
	c = P.setujui(P.usulan()[0].no)
	ok("gudang kosong, tas tidak dipakai", not c.ok and B.s.antre.size() == 1, c)
	_tas_utuh("usulan")
	# bangunan agung selalu bertanya dulu
	_baru({"aula": 5, "sawah": 5}, BANYAK)
	P.atur_khusus("pembangun", "patung", "dulukan")
	P.harian(1)
	ok("bangunan agung ditanyakan", P.usulan().size() == 1 and P.usulan()[0].aksi.id == "patung", P.usulan())
	P.tolak(P.usulan()[0].no)
	P.harian(2)
	ok("ditolak tidak diulang", P.usulan().is_empty())

func _simulasi() -> void:
	_baru({"aula": 1, "asrama": 1, "sawah": 1, "penggergajian": 1}, {"kayu": 100, "batu": 100, "beras": 60}, 8000, 6)
	P.atur("pembangun", "petugas", true)
	P.atur("bendahara", "cadangan", 5)
	S.kas.s.auto.petugas = true
	S.kas.s.auto.beras = true
	var masuk := 0
	for h in 30:
		S.hari += 1
		var aman: int = P.aman()
		S._satu_hari()
		ok("sehat hari %d" % S.hari, S.periksa().is_empty(), S.periksa())
		S.kas.masuk(400, "cerita")
		S.kas.simpan_barang("batu", 15)
		if h == 14:
			var dulu: Array = [S.kas.isi(), B.daftar().size(), P.s.minta.duplicate(true), P.nilai("pembangun", "petugas")]
			S.muat(JSON.parse_string(JSON.stringify(S.simpan())))
			ok("simpan-muat", dulu == [S.kas.isi(), B.daftar().size(), P.s.minta, P.nilai("pembangun", "petugas")] and S.periksa().is_empty())
	ok("sekte berkembang", B.lv("aula") >= 2 and B.daftar().size() >= 8, B.daftar().map(func(b: Dictionary) -> String: return "%s%d" % [b.id, b.lv]))
	_tas_utuh("30 hari")
	print("30 hari: ", B.daftar().map(func(b: Dictionary) -> String: return "%s%d" % [b.id, b.lv]), " tindakan ", P.s.catat.size(), " kas ", S.kas.isi(), " macet ", P.s.macet)

func _cepat() -> void:
	for x: Array in [["bahan kurang", {}, 1000000], ["bahan cukup", BANYAK, 10000000]]:
		_baru({"aula": 9}, x[1], x[2], 300)
		for t: String in B.D.B: for i in 8 if t == "asrama" else 1: if t != "aula" and t != "istana": B.s.b.append({"no": B.s.no, "id": t, "x": 1, "y": 1, "lv": mini(5, B.D.B[t][3]), "sisa": 0, "rusak": 0.0, "pindah": false}); B.s.no += 1
		B._lupa()
		P.atur("pembangun", "petugas", true)
		S.murid.isi_otomatis()
		var w: Array[int] = []
		for i in 401:
			if x[1]: _ubah("sibuk", 7)
			P._timbang(); P._bagi()
			var t := Time.get_ticks_usec()
			P.bidang("pembangun").kerja()
			w.append(Time.get_ticks_usec() - t)
		w.sort()
		print("kerja() ", x[0], ": tercepat %d us, tengah %d us, terlama %d us, %d bangunan" % [w[0], w[200], w[400], B.daftar().size()])
		ok("cepat " + x[0], w[200] < 1000, w[200])      # sasarannya 300; run.sh berprioritas rendah dan laptop bisa sibuk, jadi batasnya dilonggarkan
