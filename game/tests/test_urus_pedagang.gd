extends SceneTree
## Pengurus pedagang: tiap pengaturan, pesanan, titipan, usulan, simpan-muat, 30 hari, waktu. ./run.sh headless -s res://tests/test_urus_pedagang.gd
var bad := 0
var GS: Node
var S: Node
var P: RefCounted
func _init() -> void: _jalan.call_deferred()
func ok(n: String, c: bool, info: Variant = "") -> void:
	if not c: bad += 1; print("GAGAL ", n, " ", info)

## Sekte segar dengan Market Street dan Cloud Dock berpetugas; hanya bidang pedagang yang jalan. Hari 12 = hari menyusun karavan.
func siapkan(isi: Dictionary, atur := {}, bangun := ["pasar", "dermaga"], nganggur := 8) -> void:
	S.baru()
	S.berdiri = true
	S.hari = 12
	P = S.pengurus
	var B: Dictionary = S.bangunan.s
	for id: String in ["aula", "gudang"] + bangun:
		B.b.append({"no": B.no, "id": id, "x": B.no * 20, "y": 0, "lv": 6 if id in ["aula", "gudang"] else 2, "sisa": 0, "rusak": 0.0, "pindah": false})
		B.no += 1
	S.bangunan._lupa()
	for b: Dictionary in B.b:
		for i in S.bangunan.butuh_petugas(b.no): S.murid.satu(murid(5)).tugas = "b:%d" % b.no
	for i in nganggur: murid(20 + i)
	S.bangunan._lupa()
	S.kas.masuk(100000, "cerita")
	S.kas.s.gudang = isi.duplicate()
	P.nyalakan(true)
	for b: String in P.BIDANG: if b != "pedagang": P.atur(b, "_tingkat", 0)
	for k: String in atur: at(k, atur[k])
func murid(tahap: int, watak := ["tenang", "gigih"]) -> int: return S.murid.masukkan(S.murid.buat({"tahap": tahap, "lahir": S.hari - 24 * 20, "asal": "petani", "watak": watak}))
func at(k: String, v: Variant) -> void: ok("atur " + k, P.atur("pedagang", k, v))
func pagi(titip := {}) -> void:
	P._timbang(); P._bagi()
	P.s.minta = {}
	P.s.macet = {}
	for b: String in titip: for id: String in titip[b]: P.minta(b, id, titip[b][id])
	P.bidang("pedagang").kerja()
func pagi_kosong() -> void:
	P._timbang(); P._bagi()
func kios() -> Dictionary:
	var out := {}
	for k: Dictionary in S.pasar.kios(): if k.sisa > 0: out[k.barang] = out.get(k.barang, 0) + k.sisa
	return out
func karavan() -> Array: return S.pasar.s.karavan
func dijual(id: String) -> int: return kios().get(id, 0) + karavan().reduce(func(n: int, k: Dictionary) -> int: return n + k.muatan.get(id, 0), 0)
func macet() -> String: return P.s.macet.get("pedagang", "")
func aksi(j: String) -> Array: return P.usulan().filter(func(u: Dictionary) -> bool: return u.aksi.j == j)

func _jalan() -> void:
	await process_frame
	GS = root.get_node("GS")
	S = root.get_node("Sekte")
	S.set_process(false)
	GS.save_path = "user://save_test_urus_pedagang.json"
	GS.new_game("api", 5)
	GS.bendera["benua"] = true
	GS.stage = 40
	_gudang()
	_kios()
	_penjaga()
	_karavan()
	_pesanan()
	_belanja()
	_usul()
	_bulan()
	_waktu()
	print("LULUS" if bad == 0 else "GAGAL: %d" % bad)
	quit(mini(bad, 1))

func _gudang() -> void:
	for n: int in [0, 60]:
		siapkan({"kulit": 100}, {"sisa": n, "gaya": "cepat"}, ["pasar"])
		for i in 3: pagi()
		ok("sisa %d" % n, S.kas.gudang("kulit") == n and dijual("kulit") == 100 - n, S.kas.s.gudang)
	siapkan({"kulit": 100}, {"sisa": 0}, ["pasar"])
	pagi({"pembangun": {"kulit": 100}})
	ok("titipan bidang lain utuh", S.kas.gudang("kulit") == 100)
	for x: Array in [[0, ["sutra"]], [1, ["kulit", "sutra"]], [2, ["inti_besi", "kulit", "sutra"]]]:
		siapkan({"kulit": 9, "sutra": 9, "inti_besi": 9}, {"sisa": 0, "jual": x[0]}, ["pasar"])
		for i in 3: pagi()
		var ada: Array = kios().keys()
		ada.sort()
		ok("jual %d" % x[0], ada == x[1], ada)
	siapkan({"kulit": 50, "kayu": 50, "sutra": 50}, {"jual": 0}, ["pasar"])
	P.atur_khusus("pedagang", "kulit", "habiskan"); P.atur_khusus("pedagang", "sutra", "simpan")
	for i in 4: pagi()
	ok("khusus", dijual("kulit") > 0 and dijual("kayu") == 0 and S.kas.gudang("sutra") == 50, S.kas.s.gudang)
	ok("sasaran", P.bidang("pedagang").sasaran().map(func(x: Dictionary) -> String: return x.id).has("sutra"))
	siapkan({"kulit": 100}, {"sisa": 0}, ["pasar"])
	GS.kunci["kulit"] = true
	pagi()
	ok("yang terkunci", dijual("kulit") == 0)
	GS.kunci.erase("kulit")
	siapkan({"beras": 40}, {"sisa": 0}, ["pasar"])
	P.atur_khusus("pedagang", "beras", "habiskan")
	pagi()
	ok("makan murid tidak terjual", S.kas.gudang("beras") == 40, S.kas.s.gudang)
	siapkan({"kayu": 300}, {"sisa": 0}, ["pasar"])
	S.kas.kejar("gudang", 2)
	var butuh: int = load("res://logic/sekte/data/bangunan.gd").biaya("gudang", 7).kayu
	for i in 4: pagi()
	ok("bahan bangunan yang dikejar", S.kas.gudang("kayu") >= mini(300, butuh), [S.kas.gudang("kayu"), butuh])
	siapkan({"p_luka": 10}, {"sisa": 0}, ["pasar"])
	P.atur("bengkel", "stok_pil", 7)
	pagi()
	ok("persediaan pil", S.kas.gudang("p_luka") == 7, S.kas.s.gudang)
	siapkan({"kulit": 100}, {}, [])
	pagi()
	ok("tanpa kios dan dermaga macet", "Market Street" in macet(), macet())

func _kios() -> void:
	var harga := {}
	var taksir := {}
	for g: String in ["cepat", "wajar", "mahal"]:
		siapkan({"kulit": 500}, {"gaya": g}, ["pasar"])
		pagi()
		harga[g] = S.pasar.kios()[0].harga
		taksir[g] = S.pasar.taksir_kios(1, "kulit", harga[g])
	ok("gaya harga", harga.cepat < harga.wajar and harga.wajar < harga.mahal, harga)
	ok("cepat paling banyak uang, mahal paling untung", taksir.cepat * harga.cepat > taksir.wajar * harga.wajar and taksir.mahal * (harga.mahal - S.pasar.wajar("kulit")) > taksir.wajar * (harga.wajar - S.pasar.wajar("kulit")), [harga, taksir])
	siapkan({"kulit": 500, "sutra": 90}, {}, ["pasar"])
	S.pasar.atur_kios(1, "sutra", 10, 77)
	for i in 6: pagi()
	var k: Dictionary = S.pasar.kios()[0]
	ok("kios yang diatur pemain tidak diganti", k.barang == "sutra" and k.harga == 77 and k.sisa >= 10, k)
	ok("tindakan sehari dibatasi", P.s.catat.size() <= P.LANGKAH * 6)
	siapkan({"kulit": 500}, {}, ["pasar"])
	pagi()
	var isi: int = S.pasar.kios()[0].sisa
	S.pasar.s.kios["1"].sisa = 1
	S.hari = 14
	pagi()
	ok("yang menipis ditambah", S.pasar.kios()[0].sisa == isi, S.pasar.kios()[0])
	S.kas.s.gudang = {}
	pagi({"pembangun": {"kulit": 5}})
	ok("isi kios diambil lagi kalau dibutuhkan", S.kas.gudang("kulit") == 5, S.kas.s.gudang)

func _belanja() -> void:
	var tas := JSON.stringify([GS.inv, GS.stones])
	for v: int in [0, 1]:
		siapkan({}, {"beli": v}, ["pasar"])
		pagi({"pembangun": {"kayu": 20}})
		ok("beli %d" % v, S.kas.gudang("kayu") == 20 * v, [S.kas.s.gudang, P.s.catat])
		ok("harga belanja %d" % v, 100000 - S.kas.isi() <= 20 * v * S.pasar.wajar("kayu") * 2.0, S.kas.isi())
		ok("tidak membeli dua kali %d" % v, not P.dicari().has("kayu") or v == 0)
	siapkan({}, {}, ["pasar"])
	pagi({"pelatih": {"p_latih": 3}, "pedagang": {"batu": 9}})
	ok("pil dan pesanan sendiri tidak dibeli", S.kas.s.gudang.is_empty(), S.kas.s.gudang)
	ok("tas pemain utuh saat belanja", JSON.stringify([GS.inv, GS.stones]) == tas)

func _penjaga() -> void:
	for v: int in [0, 1]:
		siapkan({"kulit": 200}, {"jaga": v}, ["pasar"])
		var jaga: Array = S.lapak.penjaga()
		S.murid.satu(jaga[-1].no).watak = ["periang", "licik"]
		S.murid._lupa()
		S.pasar.atur_kios(1, "kulit", 100, 12)
		S.kas.s.gudang = {}
		S.hari = 19
		pagi()
		ok("penjaga kios %d" % v, (S.lapak.penjaga()[0].no == jaga[-1].no) == (v == 1), S.lapak.penjaga())
	for v: int in [1, 2]:
		siapkan({}, {"jaga": v}, ["pasar"])
		for x: Dictionary in S.lapak.penjaga(): S.murid.satu(x.no).tugas = "ikut"
		var pandai := murid(30, ["periang", "licik"])
		S.bangunan._lupa()
		S.hari = 19
		pagi()
		ok("murid menganggur dipanggil %d" % v, S.murid.satu(pandai).tugas.begins_with("b:") == (v == 2))

func _karavan() -> void:
	var isi := {"embun_awan": 200, "herb": 400, "kayu": 400}
	siapkan(isi, {"jual": 2, "risiko": 60, "kawal": 3}, ["dermaga"])
	pagi()
	ok("karavan berangkat", karavan().size() > 0, macet())
	if karavan().is_empty(): return
	print("  ", P.s.catat.map(func(x: Dictionary) -> String: return x.t))
	ok("kota berbeda", karavan().size() < 2 or karavan()[0].tujuan != karavan()[1].tujuan)
	ok("pengawal", karavan()[0].murid.size() == 3, karavan())
	siapkan(isi, {"jual": 2, "risiko": 60, "kawal": 0}, ["dermaga"])
	pagi()
	ok("tanpa pengawal", karavan().size() > 0 and karavan()[0].murid.is_empty())
	siapkan(isi, {"jual": 2, "risiko": 60, "muat": 120, "untung": 0}, ["dermaga"])
	pagi()
	ok("muatan", karavan().size() > 0 and karavan().all(func(k: Dictionary) -> bool: return k.muatan.values().reduce(func(a: int, b: int) -> int: return a + b, 0) <= 120), karavan())
	siapkan(isi, {"risiko": 5, "kawal": 0}, ["dermaga"])
	pagi()
	ok("jalan yang lebih berbahaya dilewati", karavan().all(func(k: Dictionary) -> bool: return S.pasar.perkiraan(k.tujuan, k.muatan).risiko <= 0.05), karavan())
	siapkan(isi, {"jual": 2, "risiko": 5, "kawal": 0}, ["dermaga"])
	pagi()
	for w: String in ["w75", "w43", "w73", "w83"]: S.pasar.s.belanja[w] = S.pasar.kas_penuh(w)      # kota dekat kehabisan uang
	karavan().clear()
	P.s.macet = {}
	pagi()
	ok("risiko", karavan().is_empty() and "dirampok" in macet(), [macet(), karavan()])
	S.hari += 1
	pagi()
	ok("kendala tetap terbaca besoknya", "dirampok" in macet(), macet())
	siapkan({"herb": 400, "kayu": 400}, {"risiko": 60, "untung": 0}, ["dermaga"])
	pagi()
	var murah: int = karavan().size()
	siapkan({"herb": 400, "kayu": 400}, {"risiko": 60, "untung": 100}, ["dermaga"])
	pagi()
	ok("untung", murah > 0 and karavan().is_empty(), [murah, karavan()])
	for v: bool in [false, true]:
		siapkan(isi, {"risiko": 60}, ["dermaga"])
		P.s.besar = v
		pagi_kosong()
		P.bidang("pedagang")._slot = 1
		P.bidang("pedagang")._berangkat("w75", {"herb": 200}, [], {"hasil": 900, "biaya": 65, "risiko": 0.4})
		ok("jalan sangat berbahaya minta izin %s" % v, karavan().size() == int(v) and P.usulan().size() == int(not v), P.usulan())
	siapkan(isi, {"jual": 2, "risiko": 60, "_bobot": 0}, ["dermaga"])
	pagi()
	ok("anggaran", karavan().is_empty() and "anggaran" in macet(), macet())
	siapkan(isi, {"jual": 2, "risiko": 60}, ["dermaga"])
	S.perang._kirim(S.Wil.RUMAH, "", 50.0, 3)
	pagi()
	ok("rumah terancam, karavan ditahan", karavan().is_empty())

	for n: int in [60, 1200]:      # gudang tingkat 6 longgar, lalu hampir penuh
		siapkan({"kulit": 100, "batu": n}, {"risiko": 60}, ["dermaga"])
		if n == 1200: S.kas.s.gudang.batu = S.kas.muat_gudang() - 150
		pagi()
		ok("gudang penuh dijual lebih murah %d" % n, (dijual("batu") + dijual("kulit") > 0) == (n == 1200), karavan())

func _pesanan() -> void:
	siapkan({"giok": 3}, {"risiko": 60}, ["dermaga"])
	S.lapak.s.pesanan = {"w73": [{"no": 1, "barang": "giok", "n": 5, "bayar": 600, "jaminan": 60, "sampai": S.hari + 9, "pemesan": "Uji", "teks": "", "ambil": true, "kas": true}]}
	pagi()
	ok("kekurangan pesanan dimintakan", karavan().is_empty() and P.dicari().get("giok", 0) == 2, P.dicari())
	S.kas.simpan_barang("giok", 2)
	S.hari = 13
	at("_bobot", 0)
	pagi()
	ok("pesanan tertahan anggaran", karavan().is_empty() and "tertahan" in macet(), macet())
	at("_bobot", 2)
	pagi()
	ok("pesanan diantar", karavan().size() == 1 and karavan()[0].tujuan == "w73" and karavan()[0].muatan == {"giok": 5}, karavan())
	pagi()
	ok("tidak diminta dua kali", P.dicari().is_empty() and karavan().size() == 1)

func _usul() -> void:
	siapkan({"kulit": 300, "kayu": 400, "sutra": 100, "herb": 400}, {"_tingkat": 1, "jual": 2, "risiko": 60})
	var dulu := JSON.stringify([S.kas.s, S.pasar.s, S.murid.s])
	for i in 6:
		S.hari += 1
		pagi()
	ok("usul tidak mengubah apa pun", JSON.stringify([S.kas.s, S.pasar.s, S.murid.s]) == dulu)
	var kunci: Array = P.usulan().map(func(u: Dictionary) -> String: return P.bidang("pedagang")._kunci(u.aksi))
	ok("usulan tidak berulang", kunci.size() > 3 and kunci.all(func(k: String) -> bool: return kunci.count(k) == 1), kunci)
	ok("ada usulan karavan", aksi("karavan").size() > 0)
	S.muat(JSON.parse_string(JSON.stringify(S.simpan())))
	P = S.pengurus
	for u: Dictionary in P.usulan().duplicate():
		var c: Dictionary = P.setujui(u.no)
		ok("setuju sesudah dimuat", c.ok, [u, c])
	ok("sudah berjalan", karavan().size() > 0 and not kios().is_empty() and S.periksa().is_empty(), S.periksa())
	siapkan({"kulit": 300}, {"_tingkat": 1}, ["pasar"])
	pagi()
	var no: int = P.usulan()[0].aksi.no
	for u: Dictionary in P.usulan().duplicate(): P.tolak(u.no)
	pagi()
	ok("yang ditolak tidak diusulkan lagi", P.usulan().all(func(u: Dictionary) -> bool: return u.aksi.no != no), P.usulan())
	siapkan({"kulit": 100}, {"_tingkat": 1}, ["pasar"])
	pagi()
	S.kas.ambil_barang("kulit", 100)
	ok("barang hilang, ditolak halus", not P.setujui(P.usulan()[0].no).ok)

func _bulan() -> void:
	siapkan({"kulit": 100, "herb": 200, "sutra": 60, "kayu": 100, "beras": 900}, {"jual": 2, "risiko": 40})
	S.kas.simpan_barang("giok", 50)
	P.atur_khusus("pedagang", "giok", "simpan")
	P.pulihkan("pembangun"); P.pulihkan("bengkel"); P.pulihkan("bendahara")
	var tas: Dictionary = GS.inv.duplicate(true)
	var uang: int = GS.stones
	var toast := []
	root.get_node("Bus").toast.connect(func(t: String) -> void: toast.append(t))
	var W := root.get_node("World")
	W.day = S.hari
	for i in 30:
		for x: Array in [["kulit", 8], ["herb", 40], ["kayu", 30], ["sutra", 4], ["embun_awan", 2]]: S.kas.simpan_barang(x[0], mini(x[1], S.kas.ruang()))
		W.day += 1
		S.hari += 1
		var titip: int = S.kas.gudang("giok")
		S._satu_hari()
		ok("yang disimpan utuh", S.kas.gudang("giok") >= titip or P.laporan(S.hari).any(func(x: Dictionary) -> bool: return x.b == "pembangun"), P.laporan(S.hari))      # bangunan boleh memakainya, menjualnya tidak
		var x: Array = S.periksa()
		ok("periksa hari %d" % i, x.is_empty(), x)
		if i % 7 == 3:
			var a: Dictionary = JSON.parse_string(JSON.stringify(S.simpan()))
			S.muat(a)
			P = S.pengurus
			ok("simpan muat sama", JSON.stringify(S.simpan()) == JSON.stringify(S.bulat(a)))
	ok("tas dan uang pemain utuh", GS.inv == tas and GS.stones == uang)
	var gagal: Array = toast.filter(func(t: String) -> bool: return "tidak cukup" in t or "Gudang sekte penuh" in t or "belum ada" in t)
	ok("tidak ada pesan gagal", gagal.is_empty(), gagal)
	var catat: Array = P.s.catat.filter(func(x: Dictionary) -> bool: return x.b == "pedagang")
	ok("berdagang sebulan", catat.size() > 8 and S.pasar.hitung("untung") > 0, catat.size())
	print("  30 hari: %d tindakan, laba %d, %d karavan sampai" % [catat.size(), S.pasar.hitung("untung"), S.pasar.hitung("karavan")])

func _waktu() -> void:
	siapkan({}, {"jual": 2, "risiko": 40}, ["pasar", "pasar", "dermaga", "kandang"], 270)
	S.kas.masuk(1000000000, "cerita")
	var ids: Array = S.pasar.Barang.B.keys().filter(func(b: String) -> bool: return S.pasar.Barang.dagang(b)).slice(0, 30)
	var W := root.get_node("World")
	W.day = S.hari
	var t := []
	var kirim := []
	for i in 60:
		for b: String in ids: S.kas.s.gudang[b] = mini(300, S.kas.gudang(b) + (100 if i == 0 else 4))
		S.kas.s.gudang.beras = 20000
		P.s.setel["pedagang:_tingkat"] = 0
		W.day += 1
		S.hari += 1
		S._satu_hari()
		P.s.setel["pedagang:_tingkat"] = 2
		P._bagi()
		P.minta("pembangun", "kayu", 30); P.minta("bengkel", "herb", 20)
		S.bangunan.efek("kios")      # hitungan bersama semua modul; di permainan sudah dipakai bidang sebelumnya hari itu
		var a := Time.get_ticks_usec()
		P.bidang("pedagang").kerja()
		(kirim if S.hari % 3 == 0 else t).append(Time.get_ticks_usec() - a)
	t.sort(); kirim.sort()
	print("  hari biasa: tengah %d us, terburuk %d us; hari menyusun karavan: tengah %d us, terburuk %d us" % [t[20], t[-1], kirim[10], kirim[-1]])
	t.append_array(kirim)
	t.sort()
	print("  kerja() %d murid, %d macam barang: tengah %d us, terburuk %d us" % [S.murid.jumlah(), ids.size(), t[30], t[-1]])
	ok("cukup murah", t[30] < 1200, t[30])      # sasaran 300 us; prosesor laptop yang hemat daya mengukur dua kali lebih lama
