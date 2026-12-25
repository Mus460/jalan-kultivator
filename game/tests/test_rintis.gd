extends SceneTree
## ./run.sh headless -s res://tests/test_rintis.gd
## Lapisan pulau: pintu fitur, bangunan, murid, karavan, pasar dan papan sebelum benua, sahabat, penanda misi, simpanan lama, dan warisan sekali saja.
const Wil := preload("res://logic/sekte/data/wilayah.gd")
var D: GDScript
var gs: Node
var sek: Node
var world: Node
var r: RefCounted
var fails := 0

func ok(c: bool, what: String) -> void:
	if c: return
	fails += 1
	printerr("GAGAL: ", what)

class Galat extends Logger:
	var n := 0
	func _log_error(_f: String, _b: String, _l: int, _k: String, _r: String, _e: bool, jenis: int, _s: Array) -> void: if jenis == ERROR_TYPE_SCRIPT: n += 1
var galat := Galat.new()

func _initialize() -> void:
	OS.add_logger(galat)
	run.call_deferred()
func run() -> void:
	await process_frame
	gs = root.get_node("/root/GS")
	sek = root.get_node("/root/Sekte")
	world = root.get_node("/root/World")
	D = load("res://logic/data.gd")
	sek.set_process(false)
	gs.save_path = "user://uji_fondasi.json"
	r = sek.rintis
	for t: Callable in [uji_pintu, uji_bangunan, uji_murid, uji_latih, uji_buru, uji_pasar, uji_karavan, uji_sahabat, uji_menyamar, uji_penanda, uji_lama, uji_warisan, uji_sambung]:
		awal()
		t.call()
		for x: String in sek.periksa(): ok(false, "%s: %s" % [t.get_method(), x])
		print(t.get_method())
	for f in ["", ".bak", ".tmp", "_v3.3.json"]: if FileAccess.file_exists("user://uji_fondasi.json".trim_suffix(".json" if f.ends_with(".json") else "") + f): DirAccess.remove_absolute("user://uji_fondasi.json".trim_suffix(".json" if f.ends_with(".json") else "") + f)
	ok(galat.n == 0, "%d galat skrip" % galat.n)
	OS.remove_logger(galat)
	print("LULUS" if fails == 0 else "%d GAGAL" % fails)
	quit(mini(fails, 1))

func awal(misi := "surat_tiga_ketua") -> void:
	gs.new_game("api", 5)
	gs.playing = false
	gs.quest = D.misi(misi)
	gs.stones = 9000
	gs.inv = {"herb": 200, "lotus": 60, "ore": 200, "flame": 40, "core": 60, "scale": 20, "p_heal": 5}
	sek.hari = 1
	world.day = 1; world.tod = 0.3
func esok(n := 1) -> void:
	for i in n:
		world.day += 1
		sek.hari = world.day
		sek._satu_hari()

func uji_pintu() -> void:
	for f: String in r.BUKA:
		ok(D.misi(r.BUKA[f]) > 0, "misi %s belum ada" % r.BUKA[f])
		gs.quest = D.misi(r.BUKA[f]) - 1
		ok(not r.terbuka(f), f + " terbuka terlalu cepat")
		gs.quest += 1
		ok(r.terbuka(f), f + " belum terbuka")
	gs.quest = 0
	ok(r.nadi() == 0 and r.badai() == 1.0 and not sek.dagang(), "awal permainan")
	ok(not r.boleh_bangun("dapur").ok and not r.boleh_suruh("fangyu", "ronda").ok and not r.boleh_kirim("lentera", "herb").ok and not r.boleh_hadiah("lentera", "herb").ok and not r.boleh_samar().ok, "semua terkunci di awal")
	gs.quest = D.misi("papan_nama")
	ok(r.nadi() == 6 and is_zero_approx(r.badai()), "badai habis di bab 9")

func uji_bangunan() -> void:
	gs.peta = "lentera"
	ok(not r.bangun("dapur").ok and r.lv("dapur") == 0, "membangun dari pulau lain")
	gs.peta = "embun"
	for id: String in r.BANGUNAN: for t in 3:
		var biaya: Dictionary = r.ongkos(id)
		var ada: int = gs.stones
		ok(r.bangun(id).ok and gs.stones == ada - biaya.stone and sek.hitung("rintis:" + id) == t + 1, "%s tingkat %d" % [id, t + 1])
	ok(not r.bangun("dapur").ok and r.ongkos("dapur").is_empty(), "lewat tingkat tertinggi")
	ok(gs.syarat("sekte:rintis:dapur:3") and not gs.syarat("sekte:rintis:dapur:4"), "syarat bertitik dua")
	ok(r.pulih() > 1.0 and gs.meditation_rate(1.0) > 1.5 * pow(1.18, gs.stage), "dapur mempercepat meditasi")
	var herb: int = gs.item_count("herb")
	esok()
	ok(gs.item_count("herb") == herb + 6, "panen kebun")
	r.catat_bertahan(false)
	esok()
	ok(gs.item_count("herb") == herb + 6 and r.hitung("rintis:bertahan") == 0, "kalah: panen besok hilang")
	esok()
	r.catat_bertahan(true)
	ok(gs.item_count("herb") == herb + 12 and r.hitung("rintis:bertahan") == 1 and r.kekuatan() > 55, "panen pulih, menang tercatat")

func uji_murid() -> void:
	ok(r.murid().size() == 2 and r.murid()[0].tugas == "", "dua murid menganggur")
	ok(r.suruh("fangyu", "ronda").ok and r.suruh("qiaoqiao", "kebun").ok and not r.suruh("fangyu", "antar").ok, "menyuruh")
	r.tiba()
	ok(r.hitung("rintis:tugas") == 0 and r.murid()[0].sisa == 1 and not r.ambil("fangyu").ok, "belum pulang")
	world.tod += 0.26
	r.tiba(); r.tiba()
	ok(r.hitung("rintis:tugas") == 2 and r.murid()[0].sisa == 0, "tugas pertama pendek dan dihitung sekali")
	var ore: int = gs.item_count("ore")
	ok(r.ambil("fangyu").hasil.ore == 4 and gs.item_count("ore") == ore + 4 and not r.ambil("fangyu").ok, "hasil diambil sekali")
	r.suruh("fangyu", "antar")
	world.tod += 0.26
	r.tiba()
	ok(r.murid()[0].sisa == 2, "tugas berikutnya sepanjang aslinya: %d" % r.murid()[0].sisa)
	esok(2)
	ok(r.hitung("rintis:tugas") == 3 and r.murid()[0].sisa == 0, "pulang sesudah dua hari")

func uji_latih() -> void:
	awal("makam")
	gs.stage = 12
	s_murid_lama()
	ok(r.murid()[0].tahap == r.TAHAP_AWAL, "simpanan lama: murid mulai di tahap awal")
	r.suruh("fangyu", "latih"); r.suruh("qiaoqiao", "kebun")
	esok()
	var m: Array = r.murid()
	ok(m[0].tugas == "" and m[0].tahap > r.TAHAP_AWAL, "berlatih langsung selesai dan naik tahap: %d" % m[0].tahap)
	ok(m[1].tahap * 10 + m[1].maju < m[0].tahap * 10 + m[0].maju, "tugas lain melatih lebih pelan")
	for i in 40:
		r.suruh("fangyu", "latih"); esok()
	ok(r.murid()[0].tahap == sek.murid.batas_tahap(), "tidak melampaui gurunya: %d" % r.murid()[0].tahap)
	ok(r.periksa().is_empty(), "periksa %s" % [r.periksa()])

func s_murid_lama() -> void: r.s.murid = {"fangyu": {"tugas": "", "sampai": 0, "jadi": false, "akrab": 20}}; r.s.erase("bos"); r.muat(r.s.duplicate(true))

func uji_buru() -> void:
	awal("makam")
	gs.stage = 12
	ok(r.buruan().size() == 2 and not r.boleh_buru("laba").ok, "bos dibuka mengikuti cerita")
	r._murid("fangyu").tahap = 8
	ok(r.peluang("qiaoqiao", "wolfking") < 0.3 and absf(r.peluang("fangyu", "wolfking") - 0.74) < 0.02, "peluang mengikuti tahap")
	var menang := 0
	var core: int = gs.item_count("core")
	for i in 40:
		ok(r.suruh("fangyu", "bos:wolfking").ok and not r.suruh("qiaoqiao", "bos:wolfking").ok, "satu murid untuk satu bos")
		esok(2)
		if r.murid()[0].tugas == "pulih":
			ok(not r.ambil("fangyu").ok and not r.suruh("fangyu", "kebun").ok, "yang terluka tidak membawa apa-apa dan tidak bisa disuruh")
			esok(2)
			ok(r.murid()[0].tugas == "", "sembuh")
		else:
			menang += 1
			ok(r.ambil("fangyu").ok, "hadiah diambil")
			ok(not r.boleh_buru("wolfking").ok, "belum muncul lagi")
		ok(r.periksa().is_empty(), "periksa %s" % [r.periksa()])
		r._murid("fangyu").tahap = 8
		esok(3)
	ok(menang > 20 and menang < 38 and gs.item_count("core") == core + 4 * menang, "menang %d dari 40, hadiahnya pas" % menang)
	r.suruh("fangyu", "bos:kepiting"); r._murid("fangyu").menang = false
	core = gs.item_count("core")
	r._murid("qiaoqiao").tahap = 11
	r.terap("warisan", true)
	ok(gs.item_count("core") == core and sek.murid.tokoh("fangyu").tahap >= 8 and sek.murid.tokoh("qiaoqiao").tahap == 11, "tahapnya terbawa ke benua, yang kalah tidak dibayar")
	ok(r.murid().is_empty() and r.buruan().is_empty(), "halaman pulau tertutup sesudah menyeberang")

func uji_pasar() -> void:
	gs.quest = D.misi("juru_hitung")
	gs.peta = "lentera"
	ok(sek.dagang() and not sek.aktif(), "berdagang sebelum benua")
	var papan: Array = sek.lapak.papan("lentera")
	ok(papan.size() == 3 and papan[0].barang == "herb", "papan pulau langsung terisi: %s" % [papan])
	ok(sek.lapak.sanggupi(papan[0].no).ok, "menyanggupi")
	gs.add_item("herb", 100)
	ok(sek.lapak.antar(papan[0].no).ok and sek.hitung("rintis:pesanan") == 1, "pesanan terhitung")
	ok(sek.pasar.jual("lentera", "herb", 10) and sek.pasar.beli("kabut", "lotus", 2), "pasar pulau")
	for sesi in 2:
		ok(sek.lapak.buka("lentera", [{"id": "herb", "n": 60, "harga": sek.lapak.pantas("lentera", "herb")}]).ok, "lapak pulau")
		for i in 90:
			if sek.lapak.habis(): break
			sek.lapak.maju(5.0)
			for no: int in sek.lapak.antrean():
				sek.lapak.layani(no)
				sek.lapak.setuju()
		sek.lapak.tutup()
	ok(sek.hitung("rintis:laku") >= 5, "satu hari lapak menjual %d" % sek.hitung("rintis:laku"))
	esok(40)
	ok(sek.log_kabar.all(func(k: Dictionary) -> bool: return not Wil.W.values().any(func(w: Array) -> bool: return k.t.contains(w[0]))), "kabar benua bocor sebelum badai terbuka")
	ok(sek.lapak.s.pesanan.keys().all(func(k: String) -> bool: return Wil.PULAU.has(k)) and sek.pasar.s.berita.is_empty() and sek.lapak.s.lelang.is_empty() and sek.lapak.s.saing.is_empty(), "urusan benua berjalan sebelum waktunya")
	sek.lapak.s.nama = {"lentera": 900}
	ok(sek.lapak.tingkat() >= 3, "terkenal di pulau")
	gs.bendera.benua = true
	ok(sek.lapak.nama_dagang() == 60 and sek.lapak.tingkat() == 1, "di benua tinggal satu tingkat")
	esok()
	ok(sek.lapak.papan("w73").size() >= 1 and not sek.pasar.perkiraan("lentera", {"herb": 5}).why.is_empty(), "benua menyusul sesudah terbuka")

func uji_karavan() -> void:
	ok(r.rute().size() == 3, "tiga jalur")
	var uang: int = gs.stones
	ok(r.kirim("lentera", "herb", 20).ok and r.kirim("kabut", "lotus", 10).ok and not r.kirim("pasir", "herb", 10).ok, "dua karavan sekaligus")
	ok(not r.kirim("lentera", "herb", 31).ok and not r.kirim("lentera", "herb", -5).ok and not r.kirim("w73", "herb", 5).ok, "muatan ngawur")
	world.tod += 0.26
	r.tiba()
	ok(r.hitung("rintis:karavan") == 2 and r.karavan().is_empty() and gs.stones > uang, "pulang membawa untung")
	ok(gs.stones - uang < sek.pasar.eceran("lentera", "herb") * 20 + sek.pasar.eceran("kabut", "lotus") * 10, "di bawah lapak sendiri")
	gs.stones = 1000
	r.kirim("pasir", "scale", 5)
	esok()
	ok(r.karavan().size() == 1, "Dragonbone Desert dua hari")
	sek.pasar.s.belanja = {"pasir": 120}
	var sisik: int = gs.item_count("scale")
	world.day += 1
	r.tiba()
	ok(r.karavan().is_empty() and gs.item_count("scale") == sisik + 5, "yang tidak laku kembali")

func uji_sahabat() -> void:
	var h: int = r.hubungan("lentera")
	print("  hubungan: ", r.SUKA.keys().map(func(k: String) -> int: return r.hubungan(k)))
	ok(r.hadiah("lentera", "lotus").naik == 12 and r.hubungan("lentera") == h + 12 and not r.hadiah("lentera", "lotus").ok, "hadiah sekali sehari")
	r.hadiah("kabut", "herb")
	ok(r.sekutu("lentera") and r.sekutu("kabut") and sek.hitung("rintis:sekutu") >= 2, "dua hadiah kesukaan cukup untuk misinya: %d %d" % [r.hubungan("lentera"), r.hubungan("kabut")])
	r.s.hub = {}
	ok(sek.hitung("rintis:sekutu") >= 2, "hitungan tidak turun")

func uji_menyamar() -> void:
	gs.peta = "pasir"; world.peta = "pasir"
	world.tempat = {"kemah_void": Vector2(500, 500)}
	var p := Node2D.new()
	p.add_to_group("player")
	root.add_child(p)
	p.position = Vector2(500, 500)
	r.tiba()
	ok(r.hitung("rintis:menyamar") == 0, "tanpa topeng tidak dihitung")
	p.position = Vector2.ZERO
	ok(r.samar_pulau(true).ok and r.menyamar(), "bertopeng")
	r.tiba()
	ok(r.hitung("rintis:menyamar") == 0, "belum sampai ke perkemahan")
	p.position = Vector2(520, 500)
	r.tiba(); r.tiba()
	ok(r.hitung("rintis:menyamar") == 1, "menyusup dihitung sekali")
	r.samar_pulau(false)
	ok(not r.menyamar(), "topeng dilepas")
	p.free()

## Penanda tiap misi rintis menunjuk peta dan tempat yang benar.
func uji_penanda() -> void:
	for x: Array in [["atap_bocor", "embun", "rintis_dapur"], ["pagar", "embun", "rintis_gerbang"], ["tikar_pertama", "lentera", "pasar"], ["papan_pesanan", "lentera", "papan"], ["tugas_pertama", "embun", "rintis_bale"],
			["topeng_pasir", "pasir", "kemah_void"], ["peti_timur", "embun", "pantai_timur"], ["titik_api", "langit", "tepi_timur"]]:
		if D.misi(x[0]) < 0: ok(false, "misi %s belum ada" % x[0]); continue
		awal(x[0])
		gs.peta = x[1]; world.peta = x[1]
		world.tempat = {x[2]: Vector2(77, 88)}
		ok(gs.tujuan_peta() == x[1] and gs.quest_info().target == Vector2(77, 88), "%s menunjuk %s %s" % [x[0], gs.tujuan_peta(), gs.quest_info().target])
		world.peta = "puncak"
		world.gerbang = Vector2(9, 9)
		ok(gs.quest_info().target == Vector2(9, 9), x[0] + ": dari pulau lain menunjuk Cloud Boat")
	world.reset()

## Simpanan tanpa rintis: misi yang sudah lewat dianggap selesai, dan warisan tidak datang dua kali.
func uji_lama() -> void:
	for misi: String in ["raja", "naga", "papan_nama", "ranjang", "beranda"]:
		awal(misi)
		var benua: bool = misi in ["ranjang", "beranda"]
		if benua: gs.bendera.benua = true
		var d: Dictionary = JSON.parse_string(JSON.stringify(gs._data()))
		d.babak2.erase("rintis")
		d.versi = "3.3"
		FileAccess.open(gs.save_path, FileAccess.WRITE).store_string(JSON.stringify(d))
		ok(gs.load_game() and gs.quest == D.misi(misi), "memuat " + misi)
		gs.playing = false
		for q: Dictionary in D.QUESTS.slice(0, gs.quest): if q.type == "sekte" and q.what.begins_with("rintis:"): ok(sek.hitung(q.what) >= q.goal, "%s: %s baru %d" % [misi, q.what, sek.hitung(q.what)])
		ok(r.s.warisan == benua and gs.syarat("sekte:tokoh:fangyu:1 & sekte:tokoh:qiaoqiao:1") == benua, misi + ": warisan")
		gs.save_game(); gs.load_game()
		gs.playing = false
		ok(sek.murid.jumlah() == (2 if benua else 0), misi + ": murid pulau setelah dimuat lagi %d" % sek.murid.jumlah())
	gs.tunda = "penyapu"
	r.s.warisan = false
	r.siap()
	ok(not r.s.warisan, "adegan penyapu yang diputar ulang tetap memberi warisan")

func uji_warisan() -> void:
	awal("atap_pertama")
	gs.peta = "embun"
	gs.bendera.benua = true
	sek.berdiri = true
	for id: String in r.BANGUNAN: r.bangun(id)
	r.s.hub = {"lentera": 60}
	r.suruh("fangyu", "ronda")
	var n: int = sek.murid.jumlah()
	sek.terap({"warisan": true})
	var foto := JSON.stringify([sek.kas.s, sek.murid.jumlah(), sek.samar.s.nama])
	ok(sek.murid.jumlah() == n + 2 and gs.syarat("sekte:tokoh:fangyu:1") and gs.syarat("sekte:tokoh:qiaoqiao:1"), "murid pulau jadi murid sungguhan")
	ok(sek.murid.semua().all(func(m: Dictionary) -> bool: return m.tokoh == "" or sek.murid.umur(m) >= 18), "umur murid")
	ok(sek.kas.gudang("beras") == 10 and sek.kas.isi() <= 400 and r.murid().is_empty(), "modal kecil: kas %d" % sek.kas.isi())
	sek.terap({"warisan": true})
	ok(JSON.stringify([sek.kas.s, sek.murid.jumlah(), sek.samar.s.nama]) == foto, "warisan dua kali")
	esok(3)

## Yang dikerjakan di pulau masih terasa di benua: hasil tugas, kesetiaan, latihan topeng, dan Sword Forge menempa jenis senjata baru.
func uji_sambung() -> void:
	awal("atap_pertama")
	gs.peta = "embun"
	gs.bendera.benua = true
	sek.berdiri = true
	r.s.murid = {"qiaoqiao": {"tugas": "", "sampai": 0, "jadi": false, "akrab": 100}}
	r.suruh("fangyu", "ronda")
	var hasil: Dictionary = r.hasil("ronda")
	var punya: Dictionary = gs.inv.duplicate()
	sek.terap({"warisan": true})
	ok(not hasil.is_empty() and hasil.keys().all(func(id: String) -> bool: return gs.item_count(id) == punya.get(id, 0) + hasil[id]), "tugas yang belum selesai tetap dibayar")
	var setia := {}
	for m: Dictionary in sek.murid.semua(): setia[m.tokoh] = m.setia
	ok(setia.qiaoqiao > setia.fangyu, "yang akrab di pulau lebih setia: %s" % setia)
	sek.samar.s.menyamar = 0
	r.s.jumlah.menyamar = 0
	ok("Berlatih" in sek.samar.boleh_pakai("pedagang").why, "tanpa latihan topeng pedagang belum boleh")
	r.s.jumlah.menyamar = 1
	ok(not "Berlatih" in sek.samar.boleh_pakai("pedagang").why, "menyusup di pulau dihitung latihan")
	var b: RefCounted = sek.bangunan
	for id: String in ["aula", "tempa"]:
		b.s.b.append({"id": id, "no": b.s.no, "x": 40 * b.s.no, "y": 0, "lv": 1, "rusak": 0.0, "pindah": false, "sisa": 0})
		b.s.no += 1
	for i in 2: sek.murid.beri_tugas(sek.murid.semua()[i].no, "b:%d" % (b.s.no - 1))
	b._ingat = {}
	for id: String in ["ore", "kayu"]: sek.kas.simpan_barang(id, 40)
	for a: String in preload("res://logic/jurus/senjata.gd").AWALAN:
		ok(b.pesan(a + "1").ok, "Sword Forge menolak " + a)
		for i in 6: b._bengkel("tempa")
		ok(sek.kas.gudang(a + "1") == 1, "Sword Forge tidak menyelesaikan " + a)
