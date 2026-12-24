extends SceneTree
## ./run.sh headless -s res://tests/test_keluarga.gd      keluarga, samar, dewa
var gs: Node
var bus: Node
var sk: Node
var fails := 0
var tuntas := 0      # uji yang putus karena galat skrip tidak boleh terbaca LULUS

## Tiruan supaya uji ini hanya menguji ketiga modul: tingkat bangunan bisa diatur, murid dan prajurit cukup dicatat.
class Bangunan extends "res://logic/sekte/modul.gd":
	var l := {}
	var e := {}
	func lv(id: String) -> int: return l.get(id, 0)
	func efek(n: String) -> float: return e.get(n, 0.0)
class Murid extends "res://logic/sekte/modul.gd":
	var hidup := {}
	var mati := []
	var catat := {}
	func buat(o: Dictionary) -> Dictionary: return o.merged({"setia": 50, "luka": 0, "sehat": 1.0})
	func masukkan(m: Dictionary) -> int:
		m.no = hidup.size() + mati.size() + 1
		hidup[m.no] = m
		return m.no
	func satu(no: int) -> Dictionary: return hidup.get(no, {})
	func semua() -> Array: return hidup.values()
	func almarhum() -> Array: return mati
	func jumlah() -> int: return hidup.size()
	func tempat() -> int: return 6
	func terap(k: String, v: Variant) -> bool:
		catat[k] = v
		return k in ["setia", "calon"]
class Perang extends "res://logic/sekte/modul.gd":
	var n := 0
	func terap(k: String, v: Variant) -> bool:
		if k != "prajurit": return false
		n += v
		return true
	func prajurit() -> int: return n
	func bertempur() -> bool: return false
	func jalan() -> Array: return []

func ok(c: bool, what: String) -> void:
	if not c:
		fails += 1
		print("GAGAL ", what)

func _initialize() -> void: run.call_deferred()

func mulai() -> void:
	gs.new_game("api", 11)
	sk.hari = 1
	sk.berdiri = true
	gs.bendera["benua"] = true
	gs.peta = "w63"
	sk.bangunan.l = {}
	sk.bangunan.e = {}
	sk.murid.hidup = {}
	sk.murid.mati = []

func sehari() -> void:
	sk.hari += 1
	for m: String in ["keluarga", "samar", "dewa"]:
		sk.get(m).harian(sk.hari)
		for x: String in sk.get(m).periksa(): ok(false, "periksa %s hari %d: %s" % [m, sk.hari, x])

func run() -> void:
	await process_frame
	gs = root.get_node("/root/GS")
	bus = root.get_node("/root/Bus")
	sk = root.get_node("/root/Sekte")
	gs.save_path = "user://save_test_keluarga_%d.json" % OS.get_process_id()
	sk.set_process(false)
	root.get_node("/root/Sfx").set_process(false)      # bunyi membaca modul sungguhan, di sini sebagian tiruan
	var kosong: Array = sk.URUTAN.filter(func(n: String) -> bool: return sk.get(n) == null)
	if not kosong.is_empty():
		print("GAGAL modul tidak termuat: ", kosong)
		quit(1)
		return
	var asli := [sk.bangunan, sk.murid, sk.perang]
	sk.bangunan = Bangunan.new()
	sk.murid = Murid.new()
	sk.perang = Perang.new()
	uji_nikah()
	uji_calon_baru()
	await uji_anak()
	uji_topeng()
	uji_panen_topeng()
	uji_dewa()
	uji_simpan()
	sk.bangunan = asli[0]; sk.murid = asli[1]; sk.perang = asli[2]
	uji_asli()
	ok(tuntas == 8, "uji putus di tengah: %d dari 8 tuntas" % tuntas)
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(gs.save_path + x)
	print("test_keluarga: ", "LULUS" if fails == 0 else "%d GAGAL" % fails)
	quit(1 if fails else 0)

func menikahkan(id := "laras") -> void:
	gs.pasangan = id if id in ["laras", "bayu", "kirana"] else ""
	sk.terap({"menikah": id})
	sk.bangunan.l["rumah_ketua"] = 2

func uji_nikah() -> void:
	mulai()
	var k: RefCounted = sk.keluarga
	ok(k.calon().is_empty() and k.hitung("rumah_tangga") == 0, "tanpa pasangan belum ada calon")
	gs.pasangan = "laras"
	gs.hati.laras = 6
	ok(k.calon() == ["laras"] and not k.boleh_kencan("bayu").ok and not k.lamar("bayu").ok, "hanya pasangan lama")
	ok(k.kencan("laras").ok and gs.hati.laras == 7 and not k.kencan("laras").ok and gs.hati.laras == 7, "kencan sekali sehari")
	ok(not k.lamar("laras").ok, "hati kurang")
	sehari()
	k.kencan("laras")
	ok(not k.lamar("laras").ok, "belum punya rumah")
	sk.bangunan.l["rumah_ketua"] = 1
	ok(not k.lamar("laras").ok, "belum punya cincin")
	gs.add_item("cincin", 2)
	var adegan := []
	var cb := func(_id: String, l: Array) -> void: adegan.append(l)
	bus.adegan.connect(cb)
	ok(k.lamar("laras").ok and gs.item_count("cincin") == 1 and k.pasangan() == "laras" and k.menikah(), "menikah dan cincin terpakai")
	bus.adegan.disconnect(cb)
	ok(adegan.size() == 1, "adegan lamaran diputar sekali")
	ok(not k.lamar("laras").ok and gs.item_count("cincin") == 1, "tidak bisa menikah dua kali")
	sk.terap({"menikah": "lian"})
	ok(k.pasangan() == "laras" and gs.pasangan == "laras" and k.calon().is_empty(), "hanya satu pasangan, juga lewat cerita")
	ok(k.hitung("menikah") == 1 and k.hitung("rumah_tangga") == 1, "hitungan menikah")
	for id: String in k.ORANG: ok(k.ORANG[id].kencan.size() == 5 and not k.ORANG[id].lamaran.is_empty(), "naskah " + id)
	tuntas += 1

func uji_calon_baru() -> void:
	mulai()
	var k: RefCounted = sk.keluarga
	ok(not k.kencan("shuo").ok, "belum kenal shuo")
	gs.bendera["kenal_shuo"] = true
	gs.bendera["kenal_lian"] = true
	ok(k.calon() == ["lian", "shuo"], "dua calon babak dua")
	for i in 8:
		ok(k.kencan("shuo").ok and not k.kencan("lian").ok, "satu kencan sehari untuk semua orang")
		sehari()
	sk.bangunan.l["rumah_ketua"] = 1
	sk.kas.simpan_barang("cincin", 1)
	ok(k.lamar("shuo").ok and gs.pasangan == "shuo", "menikah dengan shuo memakai cincin gudang")
	# Teman babak satu yang tidak dipilih di malam aurora tidak terkunci selamanya.
	mulai()
	gs.hati.bayu = 6
	gs.hati.laras = 6
	ok(k.calon().is_empty(), "sebelum malam aurora belum boleh")
	gs.bendera["malam_aurora"] = true
	ok(k.calon() == ["bayu"], "laras yang belum pulang tidak bisa didekati")
	gs.bendera["laras_pulang"] = true
	gs.hati.bayu = 5
	ok(k.calon() == ["laras"], "teman lama butuh hati 6")
	gs.pasangan = "kirana"
	ok(k.calon() == ["kirana"], "yang sudah punya pasangan hanya dengan pasangannya")
	mulai()
	gs.bendera["sendiri"] = true
	gs.bendera["tanpa_anak"] = true
	ok(k.hitung("rumah_tangga") == 1 and k.hitung("menikah") == 0 and k.hitung("anak") == 1, "hidup sendiri tidak buntu")
	tuntas += 1

func uji_anak() -> void:
	mulai()
	var k: RefCounted = sk.keluarga
	ok(not k.tanam_benih().ok, "benih butuh pasangan")
	menikahkan()
	ok(not k.tanam_benih().ok, "butuh benih")
	gs.add_item("benih_jiwa", 3)
	ok(k.tanam_benih().ok and gs.item_count("benih_jiwa") == 2 and not k.tanam_benih().ok and gs.item_count("benih_jiwa") == 2, "satu benih sekali waktu")
	var a: Dictionary = k.anak()[0]
	ok(a.tahap_umur == "benih" and k.umur(a.no) == 0, "mulai sebagai benih")
	ok(k.asuh(a.no, "siram").ok and not k.asuh(a.no, "siram").ok and not k.asuh(a.no, "baca").ok, "asuh sekali sehari dan menurut umur")
	var h := 0
	var lahir_tampil := []
	var cb := func(_id: String, l: Array) -> void: lahir_tampil.append(l)
	bus.adegan.connect(cb)
	gs.tribulation = true
	while a.tahap_umur == "benih" and h < 20:
		sehari(); h += 1
	ok(a.sambut, "adegan lahir menunggu petir selesai")
	gs.tribulation = false
	gs.playing = true
	k.harian(sk.hari)
	k.harian(sk.hari)
	await process_frame
	ok(lahir_tampil.size() == 1 and not a.has("sambut"), "adegan lahir diputar sekali sesudah aman")
	bus.adegan.disconnect(cb)
	ok(h == k.BENIH_HARI - 1, "disiram sekali mekar sehari lebih cepat: %d" % h)
	ok(k.namai(a.no, "  Xiao Hu ") and a.nama == "Xiao Hu" and not k.namai(a.no, " "), "namai")
	var lahir: int = a.lahir
	var tahap := {}
	var dasar: int = a.bakat
	for i in 24 * 18:
		if a.tahap_umur != "dewasa" and not tahap.has(a.tahap_umur): tahap[a.tahap_umur] = (sk.hari - lahir) / 24
		if sk.hari - lahir < 24 * 18:
			ok(not k.jadi_murid(a.no).ok, "anak di bawah umur tidak boleh jadi murid")
			for c: Dictionary in k.cara_asuh(a.no): if k.asuh(a.no, c.id).ok: break
		sehari()
	ok(tahap == {"bayi": 0, "kecil": 3, "remaja": 11} and a.tahap_umur == "dewasa" and k.umur(a.no) == 18, "tumbuh: %s %s" % [tahap, a.tahap_umur])
	ok(a.kasih == 100 and a.bakat <= mini(100, dasar + 20) and sk.murid.hidup.is_empty(), "asuhan berbatas; tidak pernah masuk barisan sendiri")
	ok(k.hitung("anak") == 1 and k.hitung("anak_dewasa") == 1, "hitungan anak")
	ok(k.jadi_murid(a.no).ok and sk.murid.satu(a.murid).asal == "anak" and sk.murid.satu(a.murid).setia == 100 and not k.jadi_murid(a.no).ok, "dewasa jadi murid sekali")
	sk.murid.hidup.clear()
	sehari()
	ok(a.murid == 0 and k.anak().size() == 1, "berhenti jadi murid berarti pulang")
	k.jadi_murid(a.no)
	sk.murid.mati.append(sk.murid.hidup[a.murid])
	sk.murid.hidup.clear()
	sehari()
	ok(k.anak().is_empty(), "yang gugur tidak muncul lagi")
	# Orang tua angkat tanpa pasangan
	mulai()
	ok(not k.angkat_anak().ok, "butuh sekolah")
	sk.bangunan.l = {"sekolah": 1, "rumah_ketua": 1}
	ok(k.angkat_anak().ok and not k.angkat_anak().ok and k.hitung("anak") == 1, "anak angkat")
	var b: Dictionary = k.anak()[0]
	ok(b.tahap_umur in ["kecil"] and b.watak.size() == 2, "anak angkat berumur 4 sampai 9")
	for i in 60: sehari()
	ok(b.kasih == 30, "kasih turun pelan dan berhenti di 30: %d" % b.kasih)
	sk.terap({"anak_angkat": {"nama": "Ah Bao", "jk": "l"}})
	ok(k.anak().size() == 2 and k.anak()[1].nama == "Ah Bao" and k.anak()[1].jk == "l", "anak angkat dari cerita")
	tuntas += 1

func uji_topeng() -> void:
	mulai()
	var m: RefCounted = sk.samar
	ok(m.TOPENG.size() >= 5, "sekurangnya lima topeng")
	gs.stage = 30
	gs.peta = "w73"
	ok(m.topeng().is_empty() and m.tahap_tampak() == 30 and not m.lepas().ok and m.efek("beli") == 0.0, "tanpa topeng")
	ok(not m.pakai("bangsawan").ok and m.pakai("pedagang").ok == false and m.pakai("pengemis").ok and not m.pakai("kuli").ok, "topeng bertahap, satu saja")
	ok(m.tahap_tampak() == 0 and m.topeng().id == "pengemis" and m.hitung("menyamar") == 1, "terlihat lemah")
	gs.tribulation = true
	bus.tribulation_started.emit(3)
	ok(m.topeng().is_empty() and not m.pakai("kuli").ok, "tidak saat tribulation")
	gs.tribulation = false
	m.pakai("kuli")
	bus.pertempuran.emit({})
	ok(m.topeng().is_empty() and not m.pakai("kuli").ok, "tidak saat pertempuran")
	bus.pertempuran_usai.emit({})
	ok(m.pakai("kuli").ok and m.hitung("menyamar") == 1, "boleh lagi, tapi sehari dihitung sekali")
	m.s.kisah = {}
	ok(m.lepas(true).nama == 0 and m.nama_baik() == 0, "dramatis tanpa kejadian tidak berhadiah")
	m.pakai("pengemis")
	ok(m.diremehkan("lelang") and m.topeng().kisah != "", "diremehkan")
	gs.peta = "w33"
	ok(m.topeng().kisah == "" and m._kisah_sah() == false, "kejadian tertinggal di provinsinya")
	gs.peta = "w73"
	var r: Dictionary = m.lepas(true)
	ok(r.nama > 0 and m.nama_di("awan") == r.nama and m.nama_baik() == r.nama and m.nama_di("pusat") == 0, "nama baik naik di provinsi itu")
	ok(not m.pakai("pengemis").ok, "wajah masih diingat")
	for i in m.INGAT: sehari()
	ok(m.pakai("pengemis").ok and not m.diremehkan("lelang"), "kejadian yang sama tidak berhadiah dua kali")
	sk.terap({"nama": 1, "buka_topeng": true})
	ok(m.topeng().is_empty() and not m.boleh_pakai("kuli").ok, "topeng yang dibuka lewat adegan diingat orang")
	# berangkat menyamar dari rumah: kejadian diundi begitu tiba di kota, sekali sehari
	var kena := 0
	for i in 40:
		sk.hari += 10
		gs.peta = "w63"
		m.s.dikenal = {}
		m.pakai("pengemis")
		var di_rumah: bool = m.s.undi == sk.hari
		gs.peta = "w73"
		bus.game_started.emit()
		ok(not di_rumah and m.s.undi == sk.hari, "diundi waktu tiba")
		var k: Dictionary = m.s.kisah
		bus.game_started.emit()
		ok(m.s.kisah == k, "tiba dua kali tidak mengundi ulang")
		kena += int(m._kisah_sah())
		m.lepas()
	ok(kena in range(20, 39), "peluang diremehkan waktu tiba: %d dari 40" % kena)
	m.ubah_nama(-9999, "uji")
	ok(m.nama_di("awan") == 0 and m.nama_baik() == 0, "nama baik tidak minus")
	sk.bangunan.e["nama"] = 25.0
	ok(m.nama_baik() == 25, "bangunan ikut dihitung")
	# Terbongkar pada akhirnya, dan peluangnya selalu wajar
	mulai()
	gs.stage = 84
	gs.peta = "w73"
	m.pakai("pengemis")
	for i in 200:
		if m.topeng().is_empty(): break
		ok(m.peluang() > 0.0 and m.peluang() <= 0.6, "peluang wajar")
		sehari()
	ok(m.hitung("terbongkar") == 1 and m.topeng().is_empty(), "akhirnya terbongkar")
	tuntas += 1

## Pemain yang memanen: tiap hari memasang topeng, membukanya dramatis kapan pun bisa, di satu kota.
func uji_panen_topeng() -> void:
	mulai()
	var m: RefCounted = sk.samar
	gs.stage = 40
	gs.peta = "w73"
	var dibuka := 0
	for i in 2000:
		for id: String in m.TOPENG:
			m.pakai(id)
			if m.lepas(true).get("nama", 0) > 0: dibuka += 1
		sehari()
	ok(dibuka == m.KISAH.size(), "tiap kejadian berhadiah tepat sekali: %d" % dibuka)
	ok(m.nama_baik() <= m.KISAH.size() * 23, "nama baik berhenti di %d" % m.nama_baik())
	mulai()
	gs.peta = "w73"
	for i in 400:
		m.pakai("tabib")
		if m.topeng().is_empty(): m.pakai("kuli")
		sehari()
	ok(m.nama_di("awan") <= m.TABIB_MAKS + 24 * m.KISAH.size(), "tabib berbatas")
	tuntas += 1

func uji_dewa() -> void:
	mulai()
	var d: RefCounted = sk.dewa
	ok(d.MUKJIZAT.size() >= 6, "sekurangnya enam mukjizat")
	sk.terap({"iman": 100})
	ok(d.iman() == 100 and not d.lakukan("tenang", "").ok and d.gelar_dewa() == "" and d.anugerah().serang == 0.0, "terkunci sebelum Demigod")
	gs.stage = 72
	sehari()
	ok(not d.terbuka() and d.pengikut() == 0, "butuh kuil")
	sk.bangunan.l["kuil_dewa"] = 1
	sk.bangunan.e["iman"] = 20.0
	var h := 0
	while d.hitung("iman") < 500 and h < 60:
		sehari(); h += 1
	ok(h > 3 and h <= 24, "500 iman dalam %d hari" % h)
	for i in 100: sehari()
	ok(d.iman() == d.iman_maks() and d.pengikut() == d.sasaran_pengikut(), "iman dan pengikut berhenti di batas")
	ok(not d.lakukan("hujan", "").ok and not d.lakukan("hujan", "w33").ok and not d.lakukan("tanda", "w63").ok and d.iman() == d.iman_maks(), "sasaran salah tidak dipungut")
	ok(not d.lakukan("sembuh").ok, "tidak ada yang terluka")
	ok(not d.lakukan("tenang").ok and not d.lakukan("mimpi").ok and d.iman() == d.iman_maks(), "mukjizat tanpa guna tidak memakan iman")
	sk.wilayah.s.w.w73.merge({"pemilik": "kita", "resah": 40.0}, true)      # langsung, sebab bangunan dan murid di sini tiruan
	sk.wilayah._milik.clear()
	sk.murid.masukkan({"luka": 3, "sehat": 0.2, "setia": 50, "tugas": ""})
	var beras: int = sk.kas.gudang("beras")
	var hub: int = sk.faksi.hubungan("zhao")
	var n := 0
	for x: Dictionary in d.mukjizat():
		gs.stage = 75
		d.terap("iman", 9999)
		var w: String = {"kita": "w63", "asing": "w33"}.get(x.sasaran, "")
		var dulu: int = d.iman()
		ok(d.lakukan(x.id, w).ok and d.iman() == dulu - x.harga, "mukjizat " + x.id)
		ok(not d.lakukan(x.id, w).ok and d.iman() == dulu - x.harga, "jeda " + x.id)
		n += 1
	ok(d.hitung("mukjizat") == n, "hitungan mukjizat")
	ok(sk.kas.gudang("beras") > beras and sk.kas.gudang("embun_awan") == 3 and sk.faksi.hubungan("zhao") > hub and sk.perang.n == 40 and sk.murid.catat.has("calon") and sk.murid.semua()[0].luka == 0, "akibat mukjizat nyata")
	sk.bangunan.l["kuil_dewa"] = 9
	d.s.pengikut = 10000000
	ok(d.anugerah().serang == d.ANUGERAH_MAKS, "anugerah berbatas")
	var g0: Node = root.get_node("GS")
	ok(is_equal_approx(g0.atk(), 10.0 * pow(1.2, g0.stage) * (1.0 + 0.1 * g0.sword) * (1.0 + g0.bonus_alat("senjata")) * (1.0 + d.ANUGERAH_MAKS)), "anugerah terasa di tempur")
	d.s.pengikut = 100
	sk.bangunan.l["kuil_dewa"] = 0
	for i in 60: sehari()
	ok(d.pengikut() == 0 and d.anugerah().darah == 0.0, "kuil hilang, pengikut pergi")
	tuntas += 1

func uji_simpan() -> void:
	mulai()
	menikahkan("kirana")
	gs.add_item("benih_jiwa", 1)
	sk.keluarga.tanam_benih()
	for i in 30: sehari()
	gs.peta = "w73"
	sk.samar.pakai("kuli")
	sk.samar.ubah_nama(33, "uji")
	sk.dewa.terap("iman", 77)
	var was := {}
	for x: String in ["keluarga", "samar", "dewa"]: was[x] = sk.get(x).s.duplicate(true)
	var d: Variant = JSON.parse_string(JSON.stringify({"k": sk.keluarga.s, "s": sk.samar.s, "d": sk.dewa.s}))
	gs.pasangan = ""
	d = sk.bulat(d)
	sk.keluarga.muat(d.k); sk.samar.muat(d.s); sk.dewa.muat(d.d)
	sk.keluarga.siap(); sk.samar.siap()
	# Pecahan bulat dari JSON jadi int, jadi dibandingkan sesudah dibulatkan dengan cara yang sama.
	for x: String in was: ok(sk.bulat(was[x]) == sk.bulat(sk.get(x).s.duplicate(true)), "simpan dan muat " + x)
	ok(gs.pasangan == "kirana", "pasangan dipulihkan")
	for i in 30: sehari()
	tuntas += 1

## Dengan modul sungguhan, bila sudah jadi.
func uji_asli() -> void:
	if not sk.murid.has_method("masukkan") or not sk.perang.has_method("terap") or not sk.bangunan.has_method("lv"):
		print("lewati uji_asli: murid, perang, atau bangunan belum jadi")
		tuntas += 1
		return
	gs.new_game("api", 5)
	sk.berdiri = true
	gs.bendera["benua"] = true
	gs.peta = "w63"
	gs.stage = 75
	gs.pasangan = "bayu"
	sk.hari = 1
	sk.terap({"menikah": "bayu"})
	sk.terap({"anak_angkat": true})
	sk.kas.masuk(500000, "cerita")
	for id: String in ["asrama", "rumah_ketua", "kuil_dewa", "gudang"]:
		sk.bangunan.s.b.append({"no": sk.bangunan.s.no, "id": id, "x": 0, "y": 0, "lv": 2, "sisa": 0, "rusak": 0.0, "pindah": false})
		sk.bangunan.s.no += 1
	var a: Dictionary = sk.keluarga.anak()[0]
	a.lahir = 1 - 24 * 18 + 5
	for i in 48:
		sk.hari += 1
		gs.peta = "w73" if i % 2 else "w63"
		sk.samar.pakai("pengemis")
		for m: RefCounted in sk.modul(): m.harian(sk.hari)
		if i == 20:
			var r: Dictionary = sk.keluarga.jadi_murid(a.no)
			ok(r.ok and sk.murid.satu(a.murid).nama == a.nama and sk.murid.satu(a.murid).asal == "anak", "anak jadi murid sungguhan: %s" % r)
		for x: String in ["keluarga", "samar", "dewa"]: for y: String in sk.get(x).periksa(): ok(false, "asli %s: %s" % [x, y])
	sk.murid.satu(a.murid).luka = 3
	sk.murid.satu(a.murid).sehat = 0.3
	sk.wilayah.ganti_pemilik("w73", "kita", "uji")
	sk.wilayah.s.w.w73.resah = 40.0
	var calon: int = sk.murid.calon().size()
	var prajurit: int = sk.perang.prajurit()
	for x: Dictionary in sk.dewa.mukjizat():
		sk.dewa.terap("iman", 9999)
		var r: Dictionary = sk.dewa.lakukan(x.id, {"kita": "w63", "asing": "w33"}.get(x.sasaran, ""))
		ok(r.ok, "mukjizat sungguhan %s: %s" % [x.id, r.why])
	ok(sk.murid.calon().size() == calon + 1 and sk.perang.prajurit() == prajurit + 40 and sk.murid.satu(a.murid).luka == 0 and sk.wilayah.s.w.w73.resah < 40.0, "akibat mukjizat di modul sungguhan")
	ok(sk.dewa.periksa().is_empty(), "iman tidak bocor")
	tuntas += 1
