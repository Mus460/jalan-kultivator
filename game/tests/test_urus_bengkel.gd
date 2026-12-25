extends SceneTree
## Pengurus bengkel: permintaan, persediaan, dagangan, tiap pengaturan, titipan, usulan, simpan-muat, 30 hari, waktu. ./run.sh headless -s res://tests/test_urus_bengkel.gd
var bad := 0
var GS: Node
var S: Node
var P: RefCounted
func _init() -> void: _jalan.call_deferred()
func ok(n: String, c: bool, info: Variant = "") -> void:
	if not c: bad += 1; print("GAGAL ", n, " ", info)

## Sekte segar: tiga bengkel berpetugas penuh, hanya bidang bengkel yang jalan. isi = gudang.
func siapkan(isi: Dictionary, atur := {}, lv := 3) -> void:
	S.baru()
	S.berdiri = true
	S.hari = 10
	P = S.pengurus
	var no := 1
	for id: String in ["aula", "gudang", "alkimia", "tempa", "tenun"]:
		S.bangunan.s.b.append({"no": no, "id": id, "x": no * 20, "y": 0, "lv": lv if id != "aula" else 9, "sisa": 0, "rusak": 0.0, "pindah": false})
		no += 1
	S.bangunan.s.no = no
	S.bangunan._lupa()
	for b: int in [3, 4, 5]:
		for i in S.bangunan.butuh_petugas(b):
			var m: int = S.murid.masukkan(S.murid.buat({"tahap": 5, "lahir": S.hari - 24 * 20, "asal": "petani"}))
			S.murid.satu(m).tugas = "b:%d" % b
	S.bangunan._lupa()
	S.kas.masuk(1000000, "cerita")
	S.kas.s.gudang = isi.duplicate()
	P.nyalakan(true)
	for b: String in P.BIDANG: if not b in ["bengkel", "bendahara"]: P.atur(b, "_tingkat", 0)
	for k: String in atur: ok("atur " + k, P.atur("bengkel", k, atur[k]))
## Satu pagi pengurus bengkel. titip = permintaan bidang lain hari itu.
func pagi(titip := {}) -> void:
	P._timbang(); P._bagi()
	P.s.minta = {}
	P.s.macet = {}
	for b: String in titip: for id: String in titip[b]: P.minta(b, id, titip[b][id])
	P.bidang("bengkel").kerja()
func dipesan(id: String) -> int: return S.bangunan.pesanan().reduce(func(n: int, p: Dictionary) -> int: return n + (p.n if p.id == id else 0), 0)
func isi_antrean() -> Array: return S.bangunan.pesanan().map(func(p: Dictionary) -> String: return "%s x%d" % [p.id, p.n])
const DIAM := {"stok_pil": 0, "stok_alat": 0, "dagang": false}

func _jalan() -> void:
	await process_frame
	GS = root.get_node("GS")
	S = root.get_node("Sekte")
	S.set_process(false)
	GS.save_path = "user://save_test_urus_bengkel.json"
	GS.new_game("api", 5)
	GS.bendera["benua"] = true
	_rantai()
	_setelan()
	_usul()
	_bulan()
	_waktu()
	print("LULUS" if bad == 0 else "GAGAL: %d" % bad)
	quit(mini(bad, 1))

func _rantai() -> void:
	var R: Dictionary = load("res://logic/sekte/bangunan.gd").RESEP
	ok("bahan tidak pernah barang jadi, jadi minta() tidak berputar", R.values().all(func(r: Array) -> bool: return r[1].keys().all(func(k: String) -> bool: return not R.has(k))))
	siapkan({"herb": 100, "lotus": 40}, DIAM)
	pagi({"pelatih": {"p_luka": 4}})
	ok("permintaan pelatih dipesan", dipesan("p_luka") == 4, isi_antrean())
	ok("bahan pesanan ditulis minta", P.s.minta.bengkel == {"herb": 40, "lotus": 12}, P.s.minta)
	pagi({"pelatih": {"p_luka": 4}})
	ok("tidak dipesan dua kali", dipesan("p_luka") == 4, isi_antrean())
	siapkan({"herb": 100, "lotus": 40}, DIAM)
	pagi({"pelatih": {"p_luka": 2}, "pembangun": {"herb": 90}})
	ok("titipan bidang lain tidak dipakai", dipesan("p_luka") == 1, isi_antrean())
	ok("kekurangannya diminta", P.s.minta.bengkel.herb == 20 and P.s.macet.has("bengkel"), P.s)
	GS.add_item("herb", 500)
	siapkan({"lotus": 40}, DIAM)
	pagi({"pelatih": {"p_luka": 2}})
	ok("tas pemain tidak disentuh", dipesan("p_luka") == 0 and GS.item_count("herb") >= 500)
	siapkan({"sutra": 50, "kayu": 50}, DIAM, 1)
	pagi({"panglima": {"panji": 1}})
	ok("bengkel kurang tinggi jadi macet", dipesan("panji") == 0 and "Weaving House" in P.s.macet.get("bengkel", ""), P.s.macet)
	siapkan({"herb": 100, "lotus": 40}, DIAM)
	for m: Dictionary in S.murid.semua(): m.tugas = ""
	S.bangunan._lupa()
	pagi({"pelatih": {"p_luka": 2}})
	ok("tanpa petugas jadi macet", dipesan("p_luka") == 0 and "petugas" in P.s.macet.get("bengkel", ""), P.s.macet)

func _setelan() -> void:
	var kaya := {"herb": 100, "lotus": 100, "ore": 60, "kayu": 60, "kulit": 60, "kertas": 60, "tinta": 60}
	for n: int in [0, 3]:
		siapkan(kaya, {"stok_pil": n, "stok_alat": 0, "dagang": false})
		pagi()
		ok("stok_pil %d" % n, dipesan("p_luka") == n and dipesan("p_heal") == n, isi_antrean())
	for n: int in [0, 2]:
		siapkan(kaya, {"stok_pil": 0, "stok_alat": n, "dagang": false})
		pagi()
		ok("stok_alat %d" % n, dipesan("ped1") == n and dipesan("jub2" if S.bangunan.butuh_lv("jub2") <= 3 else "jub1") == n and dipesan("jim1") == n, isi_antrean())
	siapkan(kaya, {"stok_pil": 0, "stok_alat": 2, "dagang": false})
	pagi()
	ok("alat terbaik dicarikan bahannya", P.s.minta.bengkel.get("core", 0) == 4 + 20, P.s.minta)
	for v: bool in [false, true]:
		siapkan({"herb": 60, "core2": 3}, {"stok_pil": 1, "stok_alat": 0, "dagang": false, "langka": v})
		pagi()
		ok("langka %s" % v, dipesan("p_latih") == int(v), isi_antrean())
	for n: int in [0, 90]:
		siapkan({"herb": 100, "lotus": 100}, {"stok_pil": 1, "stok_alat": 0, "dagang": false, "sisa": n})
		pagi()
		ok("sisa %d" % n, dipesan("p_luka") == 1 and dipesan("p_heal") == (1 if n == 0 else 0), isi_antrean())
	for v: bool in [false, true]:
		siapkan(kaya, {"stok_pil": 0, "stok_alat": 0, "dagang": v, "untung": 5})
		pagi()
		ok("dagang %s" % v, S.bangunan.pesanan().is_empty() != v, isi_antrean())
	var laba: Array = P.bidang("bengkel")._laba.map(func(x: Array) -> float: return x[3])
	var macam := func(u: int) -> int: return laba.filter(func(x: float) -> bool: return x >= u).size()
	ok("untung menyaring", macam.call(5) > macam.call(50) and macam.call(50) > 0, laba)
	for u: int in [5, 80]:
		siapkan(kaya, {"stok_pil": 0, "stok_alat": 0, "untung": u})
		pagi()
		ok("untung %d" % u, S.bangunan.pesanan().is_empty() == (u == 80), isi_antrean())
	for n: int in [1, 3]:
		siapkan(kaya, {"antre": n})
		pagi()
		ok("antre %d" % n, S.bangunan.pesanan().size() == n, isi_antrean())
	siapkan(kaya, {"antre": 12})
	pagi()
	ok("tindakan sehari dibatasi", S.bangunan.pesanan().size() <= P.LANGKAH, isi_antrean())

func _usul() -> void:
	siapkan({"herb": 100, "lotus": 100}, {"_tingkat": 1, "stok_alat": 0, "dagang": false})
	var dulu: Dictionary = S.kas.isi_gudang()
	for i in 4:
		S.hari += 1
		pagi()
	ok("usul tidak mengubah apa pun", S.bangunan.pesanan().is_empty() and S.kas.isi_gudang() == dulu)
	ok("usulan tidak berulang", P.usulan().size() == 2, P.usulan())
	S.muat(JSON.parse_string(JSON.stringify(S.simpan())))
	P = S.pengurus
	var u: Dictionary = P.usulan()[0]
	ok("setuju sesudah dimuat", P.setujui(u.no).ok and dipesan(u.aksi.id) == u.aksi.n, P.usulan())
	var lain: String = P.usulan()[0].aksi.id
	P.tolak(P.usulan()[0].no)
	pagi()
	ok("yang ditolak tidak diusulkan lagi", not P.usulan().any(func(x: Dictionary) -> bool: return x.aksi.id == lain), P.usulan())
	siapkan({"herb": 30, "lotus": 30}, {"_tingkat": 1, "stok_pil": 1, "stok_alat": 0, "dagang": false})
	pagi()
	S.kas.ambil_barang("herb", 30)
	ok("bahan hilang, usulan ditolak halus", not P.setujui(P.usulan()[0].no).ok and S.bangunan.pesanan().is_empty())

func _bulan() -> void:
	siapkan({"herb": 60, "lotus": 40, "ore": 40, "kayu": 40, "kulit": 40}, {"_tingkat": 2})
	var tas: Dictionary = GS.inv.duplicate(true)
	var uang: int = GS.stones
	for i in 30:
		for id: String in ["herb", "lotus", "ore", "kayu", "kulit"]: S.kas.simpan_barang(id, 12)
		var dulu: int = S.kas.s.total_keluar
		pagi({"pembangun": {"kayu": 30}})
		ok("pengurus bengkel tidak memakai uang", S.kas.s.total_keluar == dulu)
		S.hari += 1
		var kayu: int = S.kas.gudang("kayu")
		S.bangunan.harian(S.hari)
		ok("kayu titipan utuh", S.kas.gudang("kayu") >= mini(30, kayu), "%d hari %d" % [S.kas.gudang("kayu"), i])
		if i % 7 == 3:
			S.muat(JSON.parse_string(JSON.stringify(S.simpan())))
			P = S.pengurus
		var x: Array = S.periksa()
		ok("periksa hari %d" % i, x.is_empty(), x)
	ok("tas dan uang pemain utuh", GS.inv == tas and GS.stones == uang)
	ok("persediaan terisi", S.kas.gudang("p_luka") >= 5 and S.kas.gudang("p_heal") >= 5 and S.kas.gudang("ped1") >= 2, S.kas.isi_gudang())
	for i in 30: S._satu_hari()
	ok("30 hari sekte penuh", S.periksa().is_empty(), S.periksa())
	print("gudang akhir ", S.kas.isi_gudang())

func _waktu() -> void:
	siapkan({"herb": 400, "lotus": 400, "ore": 400, "kayu": 400, "kulit": 400, "kertas": 90, "tinta": 90, "sutra": 90}, {"antre": 12}, 7)
	for i in 300 - S.murid.jumlah(): S.murid.masukkan(S.murid.buat({"tahap": 5 + i % 45, "lahir": S.hari - 24 * 20, "asal": "petani"}))
	var sibuk := []
	var tenang := []
	for i in 90:
		for id: String in ["herb", "lotus", "ore", "kayu", "kulit"]: S.kas.simpan_barang(id, 15)
		S.hari += 1
		S.bangunan.harian(S.hari)
		P._timbang(); P._bagi()
		P.s.minta = {"pelatih": {"p_luka": 5 + i / 5, "p_latih": 2}, "panglima": {"panji": 3}}
		var n: int = P.sisa("bengkel")
		S.bangunan.efek("racik")      # di permainan sudah dihitung murid.harian() hari itu
		var lama := INF
		for ulang in 3:      # hari tanpa pesanan bisa diulang; diambil yang tercepat karena proses lain di laptop hanya bisa memperlambat
			P.s.minta.erase("bengkel")
			P.s.macet = {}
			var a := Time.get_ticks_usec()
			P.bidang("bengkel").kerja()
			lama = minf(lama, (Time.get_ticks_usec() - a) / 1000.0)
			if P.sisa("bengkel") < n: break
		(tenang if P.sisa("bengkel") == n else sibuk).append(lama)
	var semua := sibuk + tenang
	for t: Array in [sibuk, tenang, semua]: t.sort()
	print("%d murid, %d hari memesan (nilai tengah %.3f ms), %d hari tidak (%.3f ms), semua %.3f ms, terberat %.3f ms" % [S.murid.jumlah(), sibuk.size(), sibuk[sibuk.size() / 2], tenang.size(), tenang[tenang.size() / 2], semua[45], semua[-1]])
	ok("cukup cepat", semua[45] < 0.3, semua[45])
