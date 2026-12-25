extends SceneTree
## ./run.sh headless -s res://tests/test_murid.gd
## Kas, bangunan, dan tetangga lain dipalsukan supaya angkanya pasti; bagian akhir memakai modul asli.
const Data := preload("res://logic/sekte/data/nama_murid.gd")
const Ranah := preload("res://logic/sekte/data/ranah.gd")
const Barang := preload("res://logic/sekte/data/barang.gd")
const DB := preload("res://logic/sekte/data/bangunan.gd")
class Bgn extends "res://logic/sekte/modul.gd":
	var ef := {}
	var b := []
	func efek(n: String) -> float: return ef.get(n, 0.0)
	func daftar() -> Array: return b
	func satu(no: int) -> Dictionary: return b.filter(func(x: Dictionary) -> bool: return x.get("no") == no).pop_back() if b.any(func(x: Dictionary) -> bool: return x.get("no") == no) else {}
	func butuh_petugas(no: int) -> int:
		var x := satu(no)
		return 0 if x.is_empty() else DB.B[x.id][8] * x.lv
	func lv(id: String) -> int:
		for x: Dictionary in b: if x.id == id: return x.lv
		return 0
class Kas extends "res://logic/sekte/modul.gd":
	var uang := 0
	var g := {}
	var sebab := {}
	func isi() -> int: return uang
	func masuk(n: int, k: String) -> void: uang += n; sebab[k] = sebab.get(k, 0) + n
	func bayar(n: int, k: String) -> bool:
		if n < 0 or n > uang: return false
		uang -= n
		sebab[k] = sebab.get(k, 0) - n
		return true
	func gudang(id: String) -> int: return g.get(id, 0)
	func ruang() -> int: return 999
	func simpan_barang(id: String, n: int) -> int: g[id] = gudang(id) + n; return n
	func terap(k: String, v: Variant) -> bool:
		if k == "gudang": for id: String in v: simpan_barang(id, v[id])
		return k == "gudang"
	func ambil_barang(id: String, n: int) -> bool:
		if gudang(id) < n: return false
		g[id] -= n
		return true
class Lain extends "res://logic/sekte/modul.gd":
	var kita := ["w63", "w73"]
	var perang := []
	func pemilik(w: String) -> String: return "kita" if w in kita else ""
	func jalan() -> Array: return perang
	func nama_baik() -> int: return 40
	func ubah_nama(_n: int, _s: String, _p := "") -> void: pass
	func efek(_n: String) -> float: return 0.0

var gs: Node
var sek: Node
var bus: Node
var mu: RefCounted
var kas: Kas
var bgn: Bgn
var lain: Lain
var asli := {}
var fails := 0

func ok(c: bool, what: String) -> void:
	if not c:
		fails += 1
		printerr("GAGAL: ", what)

func _initialize() -> void: run.call_deferred()

func run() -> void:
	await process_frame
	gs = root.get_node("/root/GS")
	sek = root.get_node("/root/Sekte")
	bus = root.get_node("/root/Bus")
	gs.save_path = "user://save_test_murid_%d.json" % OS.get_process_id()
	for n: String in sek.URUTAN:      # modul tetangga yang sedang rusak diganti modul kosong
		if sek.get(n) == null:
			var g: GDScript = load("res://logic/sekte/%s.gd" % n)
			sek.set(n, g.new() if g != null and g.can_instantiate() else load("res://logic/sekte/modul.gd").new())
	for n: String in ["kas", "bangunan", "wilayah", "samar", "perang"]: asli[n] = sek.get(n)
	for t: Callable in [uji_data, uji_gerbang, uji_tugas, uji_latihan, uji_terobosan, uji_hidup, uji_barang, uji_pangkat, uji_maut, uji_misi, uji_cerita, uji_muat, uji_cepat, uji_asli]:
		siapkan()
		t.call()
		for x: String in mu.periksa(): ok(false, "%s: periksa: %s" % [t.get_method(), x])
	print("LULUS" if fails == 0 else "%d GAGAL" % fails)
	quit(mini(fails, 1))

func siapkan(benih := 5) -> void:
	for n: String in asli: sek.set(n, asli[n])
	gs.new_game("api", benih)
	gs.playing = false
	gs.stage = 40
	sek.berdiri = true
	sek.hari = 100
	kas = Kas.new(); bgn = Bgn.new(); lain = Lain.new()
	kas.uang = 100000
	kas.g = {"beras": 100000}
	sek.kas = kas; sek.bangunan = bgn; sek.wilayah = lain; sek.samar = lain; sek.perang = lain
	bgn.ef = {"tempat": 12.0}
	bgn.b = [{"no": 1, "id": "aula", "lv": 2, "sisa": 0}, {"no": 2, "id": "sawah", "lv": 1, "sisa": 0}, {"no": 3, "id": "arena", "lv": 1, "sisa": 0}]
	mu = sek.murid
	bus.sekte_berubah.emit()

func hari(n := 1) -> void:
	for i in n:
		sek.hari += 1
		mu.harian(sek.hari)

## Murid dewasa tanpa keistimewaan, supaya angkanya bisa dibandingkan.
func orang(o := {}) -> Dictionary:
	var d := {"lahir": sek.hari - 24 * 20, "bakat": 50, "tahap": 5, "watak": ["pendiam", "gigih"], "asal": "petani", "pendam": 0, "setia": 60.0}
	d.merge(o, true)
	return mu.satu(mu.masukkan(d))

func uji_data() -> void:
	ok(Data.MARGA.size() + Data.DEPAN.l.size() + Data.DEPAN.p.size() >= 80 and Data.WATAK.size() >= 24, "jumlah nama dan watak")
	for daftar: Array in [Data.MARGA, Data.DEPAN.l, Data.DEPAN.p]: for n: String in daftar: ok(daftar.count(n) == 1, "nama ganda " + n)
	var angka := ["latih", "tempur", "pulih", "makan", "gaji", "terobos", "misi", "selamat", "setia", "suasana"]
	for w: String in Data.WATAK:
		var c: Dictionary = Data.WATAK[w]
		ok(angka.any(func(a: String) -> bool: return c.has(a)), "watak tanpa akibat " + w)
		for k: String in c: ok(k in angka + ["nama", "ket", "lawan"], "kunci watak asing %s.%s" % [w, k])
		for l: String in c.get("lawan", []): ok(w in Data.WATAK[l].lawan, "lawan sepihak %s-%s" % [w, l])
	for id: String in Data.TOKOH: for w: String in Data.TOKOH[id].watak: ok(Data.WATAK.has(w), "watak tokoh " + id)
	for t in range(1, 10): ok(Data.MISI.values().any(func(c: Array) -> bool: return t >= c[2] and t <= c[3]), "tidak ada misi tingkat %d" % t)
	for c: Array in Data.KEJADIAN: for b: String in c[1].get("barang", {}): ok(Barang.harga(b) > 0, "barang kejadian " + b)
	var nama := {}
	for i in 200:
		var m: Dictionary = mu.buat()
		mu.s.calon.append(m)
		ok(not nama.has(m.nama), "nama kembar " + m.nama)
		nama[m.nama] = true
		ok(not m.watak[1] in Data.WATAK[m.watak[0]].get("lawan", []) and m.watak[0] != m.watak[1], "watak bertentangan")
		ok(mu.umur(m) >= 16 and mu.umur(m) < mu.umur_maks(m) and m.riwayat.size() == 1 and not "{" in m.riwayat[0], "calon tidak wajar: %s" % m)

func uji_gerbang() -> void:
	bgn.ef.tempat = 0.0
	hari(5)
	ok(mu.calon().is_empty(), "tanpa asrama tidak ada calon")
	bgn.ef.tempat = 3.0
	hari()
	ok(mu.calon().size() >= 1, "sekte kecil selalu kedatangan calon")
	while mu.jumlah() < 3:
		if mu.calon().is_empty(): hari()
		ok(mu.terima(mu.calon()[0].no), "terima")
	mu.terap("calon", {"bakat": 90, "akar": "es"})
	var c: Dictionary = mu.calon()[-1]
	ok(c.bakat == 90 and c.akar == "es" and not mu.terima(c.no) and mu.jumlah() == 3, "asrama penuh menolak")
	mu.tolak(c.no)
	if mu.calon().any(func(m: Dictionary) -> bool: return m.no == c.no): mu.tolak(c.no)
	ok(not mu.calon().any(func(m: Dictionary) -> bool: return m.no == c.no), "ditolak dua kali pasti pergi")
	mu.terap("calon", {})
	var no: int = mu.calon()[-1].no
	hari(7)
	ok(not mu.calon().any(func(m: Dictionary) -> bool: return m.no == no), "calon tidak menunggu selamanya")
	bgn.ef.merge({"calon": 5.0, "pendatang": 900.0})
	hari(20)
	ok(mu.calon().size() <= mu.GERBANG_MAKS, "gerbang tidak meluap")

func uji_tugas() -> void:
	var a := orang()
	var b := orang()
	var kecil := orang({"lahir": sek.hari - 24 * 16})
	ok(mu.beri_tugas(a.no, "b:2").ok and mu.beri_tugas(b.no, "b:2").ok and not mu.beri_tugas(kecil.no, "b:2").ok, "petugas sawah tingkat 1 cukup dua")
	ok(not mu.beri_tugas(a.no, "b:99").ok and not mu.beri_tugas(a.no, "b:1").ok and not mu.beri_tugas(a.no, "terbang").ok, "tugas ngawur ditolak")
	ok(not mu.beri_tugas(kecil.no, "ikut").ok and not mu.beri_tugas(kecil.no, "garnisun:w73").ok and mu.beri_tugas(kecil.no, "b:3").ok, "di bawah 18 tahun tidak bertarung")
	ok(mu.beri_tugas(a.no, "garnisun:w73").ok and not mu.beri_tugas(b.no, "garnisun:w33").ok, "garnisun hanya di daerah sendiri")
	lain.kita = ["w63"]
	bgn.b.remove_at(1)
	hari()
	ok(a.tugas == "" and b.tugas == "" and kecil.tugas == "b:3", "tugas yang hilang tempatnya dibatalkan")
	for i in 3: ok(mu.beri_tugas(orang().no, "ikut").ok, "ikut")
	ok(not mu.beri_tugas(a.no, "ikut").ok and mu.teman_regu().size() == 3, "pengikut paling banyak tiga")
	lain.perang = [{"menyerang": true, "kita": {"murid": [b.no]}}]
	ok(not mu.usir(b.no) and not mu.beri_tugas(b.no, "karavan:1").ok, "yang di medan perang tidak ditarik")
	lain.perang = []
	bgn.b.append({"no": 7, "id": "tambang", "lv": 1, "sisa": 0})
	var pintar := orang({"bakat": 99})
	mu.beri_tugas(kecil.no, "")
	orang()
	var n: int = mu.isi_otomatis()
	ok(n == 4 and pintar.tugas == "" and mu.petugas(7).size() + mu.petugas(3).size() == 4, "isi otomatis memakai yang bakatnya kecil: %d" % n)
	ok(mu.isi_otomatis() == 0, "isi otomatis tidak menumpuk")

func uji_latihan() -> void:
	var a := orang()
	var dasar: float = mu.latih_hari(a.no)
	ok(mu.latih_hari(orang({"bakat": 90}).no) > dasar and mu.latih_hari(orang({"watak": ["malas", "pemimpi"]}).no) < dasar, "bakat dan watak mengubah latihan")
	bgn.ef.latih = 1.0
	bus.sekte_berubah.emit()
	ok(is_equal_approx(mu.latih_hari(a.no), dasar * 2.0), "bangunan latihan")
	mu.beri_tugas(a.no, "b:3")
	ok(is_equal_approx(mu.latih_hari(a.no), dasar), "bekerja memotong latihan separuh")
	a.luka = 3
	ok(mu.latih_hari(a.no) == 0.0, "yang terluka tidak berlatih")
	var d := orang()
	var daya: float = mu.daya(d.no)
	ok(mu.daya(orang({"tahap": 15}).no) > daya * 2.0 and mu.daya(orang({"watak": ["nekat", "rakus"]}).no) > daya and mu.daya(orang({"watak": ["penakut", "rajin"]}).no) < daya, "daya")
	gs.stage = 11
	var g := orang({"tahap": 9, "bakat": 100})
	hari(60)
	ok(mu.semua().all(func(m: Dictionary) -> bool: return m.tahap <= 15) and g.tahap == 10, "murid tidak melampaui guru: %d" % g.tahap)
	# laju: murid biasa tanpa bangunan mencapai Foundation dalam 10 sampai 40 hari
	siapkan()
	var x := orang({"tahap": 0, "tokoh": "uji"})
	var n := 0
	while x.tahap < 9 and n < 200:
		hari()
		n += 1
	print("hari sampai Foundation, bakat 50 tanpa bangunan: ", n)
	ok(n >= 8 and n <= 40, "laju awal %d hari" % n)

func uji_terobosan() -> void:
	ok(not mu.terobosan_besar(7) and mu.terobosan_besar(8) and not mu.terobosan_besar(9) and mu.terobosan_besar(11) and mu.terobosan_besar(83), "batas ranah")
	for t in 84: ok(mu.terobosan_besar(t) == (Ranah.ranah(t) != Ranah.ranah(t + 1)), "ranah %d" % t)
	var naik := 0
	var luka := 0
	for i in 200:
		var m := orang({"tahap": 11, "asal": "anak", "pendam": 20 if i == 0 else 0})
		m.xp = mu.butuh_xp(11)
		m.tugas = "ikut"
		m.waris = 1
		mu._terobos(m)
		if m.tahap == 12 and m.waris == 0: naik += 1
		elif m.luka > 0 and m.tugas == "" and m.gagal == 1 and m.xp > 0.0: luka += 1
		m.tugas = ""
		if i == 0 and m.tahap == 12: ok(m.bakat == 70 and m.pendam == 0, "bakat terpendam terbuka")
	ok(naik + luka == 200 and naik > 140 and luka > 10, "terobosan bisa gagal: %d naik %d luka" % [naik, luka])
	var a := orang({"tahap": 11})
	var p: float = mu.peluang_terobos(a.no)
	gs.inv = {"p_jiwa": 1, "p_fondasi": 1}
	ok(not mu.beri_barang(a.no, "p_fondasi") and gs.inv.has("p_fondasi"), "pil salah ranah ditolak tanpa hilang")
	gs.inv.p_inti = 2
	ok(mu.beri_barang(a.no, "p_inti") and mu.peluang_terobos(a.no) > p and not mu.beri_barang(a.no, "p_inti") and gs.inv.p_inti == 1, "pil terobosan sekali")
	var puncak := orang({"tahap": 84})
	gs.stage = 84
	hari(3)
	ok(puncak.tahap == 84, "puncak")

func uji_hidup() -> void:
	bgn.ef.tempat = 0.0
	kas.g = {}
	kas.uang = 1000
	var a := orang()
	var b := orang({"watak": ["rakus", "matre"]})
	ok(mu.gaji(b) > mu.gaji(a) and mu.porsi(b) > mu.porsi(a), "watak mengubah gaji dan makan")
	var perlu: Dictionary = mu.biaya_harian()
	hari()
	ok(kas.sebab.gaji == -perlu.gaji and kas.sebab.pangan == -perlu.porsi * mu.HARGA_PORSI and kas.uang == 1000 - perlu.gaji - perlu.porsi * mu.HARGA_PORSI, "gaji dan pangan: %s" % kas.sebab)
	kas.g = {"beras": 1, "ikan": 5}
	kas.sebab = {}
	hari()
	ok(kas.g.beras == 0 and kas.g.ikan < 5 and not kas.sebab.has("pangan"), "gudang dimakan dulu")
	# 6 murid baru semurah apa: angka yang harus ditutup hasil minimum rumah
	for i in 4: orang({"tahap": 1})
	a.tahap = 1; b.tahap = 1
	print("biaya sehari 6 murid baru: ", mu.biaya_harian())
	kas.uang = 0
	kas.g = {}
	var t := orang({"tokoh": "xiaoman"})
	hari(40)
	ok(mu.jumlah() == 1 and mu.satu(t.no).setia == 0 and mu.almarhum().is_empty(), "tanpa gaji dan makan semua pergi kecuali tokoh: %d" % mu.jumlah())
	ok(kas.uang == 0, "kas tidak pernah minus")
	siapkan()
	bgn.ef.tempat = 0.0
	bgn.ef.betah = 40.0
	var s1 := orang({"setia": 30.0})
	hari(30)
	ok(mu.jumlah() == 1 and s1.setia > 55, "digaji dan betah, setia pulih: %s" % s1.setia)
	var tua := orang({"lahir": sek.hari - 24 * 120 + 3, "tahap": 1})
	hari(4)
	ok(mu.satu(tua.no).is_empty() and mu.almarhum().size() == 1 and mu.almarhum()[0].umur >= 119, "usia tua")

func uji_barang() -> void:
	var a := orang()
	kas.g.merge({"ped1": 1, "ped2": 1, "p_akar": 5, "p_latih": 1, "teh": 2, "p_luka": 1})
	var d: float = mu.daya(a.no)
	ok(mu.beri_barang(a.no, "ped1") and mu.daya(a.no) > d and kas.g.ped1 == 0, "pedang")
	ok(mu.beri_barang(a.no, "ped2") and kas.g.ped1 == 1 and not mu.beri_barang(a.no, "ped2"), "pedang lama kembali ke gudang")
	gs.inv = {"ped3": 1}
	ok(mu.beri_barang(a.no, "ped3") and gs.inv.get("ped2", 0) == 1 and not gs.inv.has("ped3"), "dari tas, kembali ke tas")
	ok(not mu.beri_barang(a.no, "ped5") and a.alat.senjata == "ped3", "barang yang tidak dimiliki")
	for i in 4: mu.beri_barang(a.no, "p_akar")
	ok(a.bakat == 74 and kas.g.p_akar == 2, "Root Washing Pill tiga kali saja: %d" % a.bakat)
	ok(mu.beri_barang(a.no, "p_latih") and a.xp > 0.0, "Meridian Pill")
	var st: float = a.setia
	ok(mu.beri_barang(a.no, "teh") and a.setia > st and not mu.beri_barang(a.no, "teh") and kas.g.teh == 1, "hadiah sekali sehari")
	ok(not mu.beri_barang(a.no, "p_luka") and not mu.beri_barang(a.no, "kayu") and kas.g.p_luka == 1, "yang tidak berguna tidak terpakai")
	mu.usir(a.no)
	ok(kas.g.get("ped3", 0) == 1 and mu.jumlah() == 0, "alat sekte ditinggal saat pergi")
	var tinggal := orang({"setia": 60})
	var pamit := orang({})
	st = tinggal.setia
	ok(mu.pergi(pamit.no) and mu.jumlah() == 1 and tinggal.setia == st, "pergi sendiri tidak menyinggung yang tinggal")
	mu.usir(tinggal.no)

func uji_pangkat() -> void:
	var a := orang({"tahap": 40})
	ok(not mu.promosikan(a.no).ok, "tanpa jasa")
	mu.tambah_jasa(a.no, 1000)
	for p: String in ["dalam", "inti", "tetua", "wakil"]: ok(mu.promosikan(a.no).ok and a.pangkat == p, "naik ke " + p)
	ok(not mu.promosikan(a.no).ok and mu.hitung("murid_inti") == 1, "puncak pangkat")
	var b := orang({"tahap": 40, "pangkat": "tetua", "jasa": 9999})
	ok(not mu.promosikan(b.no).ok, "wakil cuma satu")

func uji_maut() -> void:
	var a := orang({"alat": {"senjata": "ped4", "jubah": "", "jimat": ""}})
	var b := orang()
	mu._bersahabat(a.no, b.no)
	var setia: float = b.setia
	mu.gugur(a.no, "Gugur di Willow Bridge")
	ok(mu.satu(a.no).is_empty() and mu.almarhum()[0].nama == a.nama and "gugur di Willow Bridge" in mu.almarhum()[0].riwayat[-1] and mu.hitung("gugur") == 1, "papan leluhur")
	ok(b.setia < setia - 6.0 and a.nama in b.riwayat[-1] and b.sahabat == 0 and kas.g.ped4 == 1, "sahabat berduka, pedangnya pulang")
	mu.terap("murid_tokoh", "heshi")
	var h: Dictionary = mu.tokoh("heshi")
	mu.gugur(h.no, "perang")
	ok(h.luka > 0 and not mu.tokoh("heshi").is_empty() and not mu.usir(h.no), "tokoh tidak mati karena undian")
	var nasib := {}
	for i in 400:
		var x: String = mu.undi_maut(b.no, 1.0)
		nasib[x] = nasib.get(x, 0) + 1
		ok(mu.undi_maut(h.no, 2.0) != "gugur", "undian tokoh")
	ok(nasib.get("gugur", 0) > 10 and nasib.get("gugur", 0) < 80, "undian maut %s" % nasib)
	mu.terap("gugur_tokoh", "heshi")
	mu.terap("murid_tokoh", "heshi")
	ok(mu.tokoh("heshi").is_empty() and mu.almarhum().size() == 2, "gugur karena cerita, dan tidak hidup lagi")

func uji_misi() -> void:
	hari()
	ok(mu.papan_misi().size() >= 4 and mu.papan_misi().any(func(p: Dictionary) -> bool: return p.min == 1 and p.tingkat == 1), "papan terisi dan ada yang ringan")
	bgn.ef.tempat = 0.0
	var a := orang({"tahap": 12})
	var b := orang({"tahap": 12})
	mu.beri_tugas(a.no, "b:2")
	var p: Dictionary = mu.papan_misi().filter(func(x: Dictionary) -> bool: return x.min == 1)[0]
	ok(mu.peluang_misi(p.no, [a.no]) > 0.6, "murid kuat pantas untuk misi ringan")
	ok(not mu.kirim(p.no, []).ok and not mu.kirim(p.no, [a.no, a.no]).ok and not mu.kirim(-5, [a.no]).ok and not mu.kirim(p.no, [999]).ok, "pilihan ngawur ditolak")
	ok(mu.kirim(p.no, [a.no]).ok and a.tugas == "misi:%d" % p.no and not mu.usir(a.no) and not mu.beri_tugas(a.no, "").ok, "berangkat")
	ok(not mu.kirim(mu.papan_misi()[0].no, [b.no]).ok, "regu terbatas")
	mu.misi_jalan()[0].peluang = 1.0
	var uang := kas.uang
	hari(p.lama)
	ok(mu.misi_jalan().is_empty() and mu.hitung("misi_selesai") == 1 and kas.sebab.misi == p.stone and a.tugas in ["b:2", ""] and a.jasa >= p.jasa, "pulang membawa hasil dan kembali bekerja")
	ok(uang > 0 and mu.satu(a.no) == a, "misi tingkat 1 tidak pernah mematikan")
	# hadiah: nilai per hari menurut tingkat tidak melewati anggaran ekonomi
	bgn.b.append({"no": 9, "id": "aula_misi", "lv": 7, "sisa": 0})
	for t in range(1, 10):
		var tot := 0.0
		for i in 60:
			var q: Dictionary = mu._misi_baru(t, false)
			var nilai: int = q.stone
			for x: String in q.barang:
				nilai += q.barang[x] * Barang.harga(x)
				ok(Barang.harga(x) > 0 and q.barang[x] > 0, "barang misi " + x)
			ok(nilai <= 35.0 * pow(1.65, t - 1) * q.lama * 1.45 + 6 and q.stone > 0, "hadiah misi tingkat %d terlalu besar: %d" % [t, nilai])
			ok(q.min <= q.maks and not "{" in q.ket and q.tingkat <= t, "misi %s" % q)
			tot += float(nilai) / q.lama
		if t % 2 == 1: print("misi tingkat %d: nilai per regu per hari %d" % [t, tot / 60.0])
	# banyak misi berat: ada yang gugur, tercatat, dan regunya tidak menggantung
	bgn.ef.regu = 7.0
	bus.sekte_berubah.emit()
	for putar in 60:
		while mu.jumlah() < 30: orang({"tahap": 25, "asal": "anak"})
		for q: Dictionary in mu.papan_misi().duplicate():
			var siap: Array = mu.semua().filter(func(m: Dictionary) -> bool: return m.tugas == "" and m.luka <= 0).map(func(m: Dictionary) -> int: return m.no)
			if siap.size() >= q.min: mu.kirim(q.no, siap.slice(0, q.min))
		hari()
		for x: String in mu.periksa(): ok(false, "misi hari %d: %s" % [putar, x])
	print("60 hari misi berat: %d selesai, %d gugur" % [mu.hitung("misi_selesai"), mu.hitung("gugur")])
	ok(mu.hitung("misi_selesai") > 60 and mu.almarhum().any(func(m: Dictionary) -> bool: return "misi" in m.sebab), "misi berat memakan korban")
	mu.usir(a.no)

func uji_cerita() -> void:
	bgn.ef.tempat = 0.0
	for id: String in Data.TOKOH:
		ok(mu.terap("murid_tokoh", id) and mu.terap("murid_tokoh", id), "terap tokoh")
		ok(mu.tokoh(id).nama == Data.TOKOH[id].nama and mu.umur(mu.tokoh(id)) == Data.TOKOH[id].umur and mu.tokoh(id).riwayat.size() == 2, "tokoh " + id)
	ok(mu.jumlah() == 4 and mu.hitung("murid") == 4 and mu.hitung("murid_terkuat") == 14, "tokoh masuk walau asrama penuh, tidak ganda")
	var st: float = mu.semua()[0].setia
	ok(mu.terap("setia", -10) and mu.semua()[0].setia == st - 10 and not mu.terap("kas", 5) and mu.hitung("kas") == -1, "efek")
	var f: Dictionary = mu.satu(mu.masukkan(mu.buat({"tahap": 9, "bakat": 60, "asal": "Willow Bridge Sect"})))
	ok(mu.nama_asal(f) == "Willow Bridge Sect" and "Willow Bridge" in f.riwayat[0], "asal dari sekte lain")

## Simpan lalu muat di tengah jalan tidak mengubah nasib siapa pun.
func uji_muat() -> void:
	bgn.ef.tempat = 40.0
	bgn.ef.calon = 1.0
	for i in 15: orang({"tahap": i, "asal": "petani"})
	hari(8)
	var p: Dictionary = mu.papan_misi().filter(func(x: Dictionary) -> bool: return x.min == 1)[0]
	mu.kirim(p.no, [mu.semua()[12].no])
	var simpan := JSON.stringify({"m": mu.s, "r": str(sek.rng.state), "h": sek.hari, "k": kas.uang})
	hari(12)
	var satu := JSON.stringify(halus(sek.bulat(JSON.parse_string(JSON.stringify(mu.s)))))
	var d: Dictionary = sek.bulat(JSON.parse_string(simpan))
	mu.muat(d.m)
	sek.hari = d.h
	kas.uang = d.k
	sek.rng.state = str(d.r).to_int()
	hari(12)
	var dua := JSON.stringify(halus(sek.bulat(JSON.parse_string(JSON.stringify(mu.s)))))
	ok(dua == satu, "muat ulang mengubah undian")
	mu.muat({})
	ok(mu.jumlah() == 0 and mu.satu(3).is_empty(), "simpanan lama tanpa murid")

## Digit terakhir pecahan memang bisa bergeser di JSON; yang penting nasibnya sama.
func halus(v: Variant) -> Variant:
	if v is float: return snappedf(v, 0.0001)
	if v is Array: return v.map(halus)
	if v is Dictionary: for k: String in v: v[k] = halus(v[k])
	return v

func uji_cepat() -> void:
	bgn.ef.merge({"tempat": 300.0, "latih": 2.0, "regu": 5.0, "betah": 40.0}, true)
	kas.uang = 100000000
	gs.stage = 84
	for i in 300: mu.masukkan({"tahap": i % 60, "watak": []})
	for i in 6: bgn.b.append({"no": 20 + i, "id": "tambang", "lv": 5, "sisa": 0})
	mu.isi_otomatis()
	hari(3)
	# yang diukur hari tercepat: proses lain di laptop hanya bisa memperlambat
	var ms := 1e9
	for i in 25:
		var t := Time.get_ticks_usec()
		hari()
		ms = minf(ms, (Time.get_ticks_usec() - t) / 1000.0)
	for f: Callable in [mu._rapikan_tugas, mu.biaya_harian, mu._konteks, mu._kejadian_kecil, mu._isi_papan]:
		var c := 1e9
		for i in 9:
			mu._lupa()
			var u := Time.get_ticks_usec()
			f.call()
			c = minf(c, Time.get_ticks_usec() - u)
		print("  ", f.get_method(), " ", c)
	var acuan := Time.get_ticks_usec()
	var jml := 0.0
	for i in 100000: jml += i * 0.5
	print("  acuan 100 ribu putaran ", Time.get_ticks_usec() - acuan)
	print("300 murid: %.2f ms per hari" % ms)
	ok(mu.jumlah() > 280 and ms < 4.0, "terlalu lambat: %.2f ms, %d murid" % [ms, mu.jumlah()])

## Bersama modul asli tetangga: hanya keluhan modul murid yang dihitung di sini.
func uji_asli() -> void:
	for n: String in asli: sek.set(n, asli[n])
	sek.murid.baru()
	sek.kas.masuk(50000, "cerita")
	if not sek.perang.has_method("jalan"): sek.perang = lain
	for id: String in Data.TOKOH: mu.terap("murid_tokoh", id)
	for i in 120:
		sek.hari += 1
		for q: Dictionary in mu.papan_misi().duplicate():
			var siap: Array = mu.semua().filter(func(m: Dictionary) -> bool: return mu.boleh_tempur(m)).map(func(m: Dictionary) -> int: return m.no)
			if siap.size() >= q.min: mu.kirim(q.no, siap.slice(0, q.min))
		mu.harian(sek.hari)
		for x: String in mu.periksa(): ok(false, "modul asli hari %d: %s" % [i, x])
	print("120 hari dengan modul asli: murid %d, tahap terkuat %d, misi %d, kas %d" % [mu.jumlah(), mu.hitung("murid_terkuat"), mu.hitung("misi_selesai"), sek.kas.isi()])
	ok(mu.jumlah() == 4 and mu.hitung("misi_selesai") > 5, "empat tokoh bertahan")
