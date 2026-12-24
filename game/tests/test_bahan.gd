extends SceneTree
## Setor semua bahan, daftar belanja, dan urusan harian Old Gu. ./run.sh headless -s res://tests/test_bahan.gd
var gs: Node
var sek: Node
var world: Node
var kas: RefCounted
var fails := 0
class Galat extends Logger:
	var n := 0
	func _log_error(_f: String, _b: String, _l: int, _k: String, _r: String, _e: bool, jenis: int, _s: Array) -> void: if jenis == ERROR_TYPE_SCRIPT: n += 1
var galat := Galat.new()

func ok(c: bool, t: String) -> void:
	if c: return
	fails += 1
	print("GAGAL ", t)

func _initialize() -> void:
	OS.add_logger(galat)
	run.call_deferred()

func run() -> void:
	await process_frame
	gs = root.get_node("GS"); sek = root.get_node("Sekte"); world = root.get_node("World")
	gs.save_path = "user://save_test_bahan.json"
	sek.set_process(false)
	kas = sek.kas
	for u: Callable in [uji_setor, uji_pulang, uji_kejar, uji_sumber, uji_petugas, uji_beras, uji_beras_adil, uji_penuh, uji_simpan]:
		awal()
		await u.call()
		for x: String in sek.periksa(): ok(false, "%s: %s" % [u.get_method(), x])
	ok(galat.n == 0, "%d galat skrip" % galat.n)
	for f in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(gs.save_path + f))
	print("LULUS" if fails == 0 else "GAGAL %d" % fails)
	quit(mini(fails, 1))

func awal() -> void:
	gs.new_game("api", 11)
	gs.playing = false
	gs.stage = 40
	gs.stones = 5000
	gs.inv = {}
	gs.bendera.benua = true
	gs.quest = gs.D.QUESTS.size()
	gs.peta = "w63"
	world.peta = "w63"
	sek.berdiri = true
	sek.hari = 1
	world.day = 1
func gedung(id: String, lv: int) -> int:
	var b: RefCounted = sek.bangunan
	if id != "aula" and b.lv("aula") == 0: gedung("aula", 8)
	b.s.b.append({"no": b.s.no, "id": id, "x": 2 + b.s.no % 18 * 13, "y": 2 + b.s.no / 18 * 9, "lv": lv, "sisa": 0, "rusak": 0.0, "pindah": false})
	b.s.no += 1
	b._lupa()
	return b.s.no - 1
func orang(n: int) -> void: for i in n: sek.murid.masukkan(sek.murid.buat({"tahap": 10, "lahir": sek.hari - 24 * 20, "asal": "petani"}))
func esok() -> void:
	sek.hari += 1
	world.day = sek.hari
	sek._satu_hari()

func uji_setor() -> void:
	sek.berdiri = false
	gs.add_item("kayu", 5)
	ok(kas.tolak_setor() != "" and kas.setor_bahan().is_empty() and gs.item_count("kayu") == 5, "sekte belum berdiri: tidak ada yang pindah")
	sek.berdiri = true
	gs.inv = {"kayu": 30, "ore": 12, "beras": 9, "p_heal": 4, "ped1": 1, "lukisan": 3, "herb": 20}
	var id: String = gs.D.SIDE.keys().filter(func(k: String) -> bool: return gs.D.SIDE[k].type == "collect" and not gs.D.SIDE[k].what in gs.inv)[0]
	var q: Dictionary = gs.D.SIDE[id]
	gs.sampingan[id] = 0
	gs.add_item(q.what, q.goal + 3)
	var pil: String = gs.MAJOR[gs.MAJOR.keys().filter(func(t: int) -> bool: return t > gs.stage).min()][0]
	var bahan: String = gs.D.RECIPES[pil].need.keys()[0]
	var perlu: int = kas.disisakan()[bahan]
	gs.add_item(bahan, perlu + 1)
	var dulu: Dictionary = gs.inv.duplicate()
	var pindah: Dictionary = kas.setor_bahan()
	ok(pindah.kayu == 30 and pindah.beras == 9 and gs.item_count("kayu") == 0, "kayu dan beras pindah: %s" % pindah)
	ok(gs.item_count("p_heal") == 4 and gs.item_count("ped1") == 1 and gs.item_count("lukisan") == 3, "pil, pedang, dan barang dagangan tetap: %s" % gs.inv)
	ok(gs.item_count(q.what) >= q.goal, "barang misi %s tersisa %d dari %d" % [q.what, gs.item_count(q.what), q.goal])
	ok(gs.item_count(bahan) >= mini(perlu, dulu[bahan]), "bahan pil terobosan %s tersisa" % bahan)
	for x: String in dulu: ok(gs.item_count(x) + kas.gudang(x) == dulu[x], "jumlah %s tetap" % x)
	ok(kas.setor_bahan().is_empty(), "sekali lagi: tidak ada yang tersisa")
	gs.add_item("batu", 5000)
	pindah = kas.setor_bahan()
	ok(kas.ruang() == 0 and pindah.batu + gs.item_count("batu") == 5000, "gudang penuh: sisanya tetap di tas, tidak dibuang")
	ok(kas.tolak_setor() == "Gudang sekte penuh", "alasannya tertulis")

func uji_pulang() -> void:
	gs.add_item("kayu", 10)
	var datang := func(p: String) -> void:
		world.peta = p
		kas._datang()
	datang.call("w73"); datang.call("w63")
	ok(gs.item_count("kayu") == 10, "bawaannya mati")
	kas.atur("setor", true)
	datang.call("w63")
	ok(gs.item_count("kayu") == 10, "bukan pulang, cuma dimuat di rumah")
	datang.call("w73")
	ok(gs.item_count("kayu") == 10, "di kota belum disetor")
	datang.call("w63")
	ok(gs.item_count("kayu") == 0 and kas.gudang("kayu") == 10, "pulang: masuk gudang")

func uji_kejar() -> void:
	ok(kas.sasaran().is_empty(), "belum mengejar apa pun")
	var no := gedung("aula", 1)
	kas.kejar("tambang")
	gs.add_item("kayu", 15)
	kas.simpan_barang("kayu", 5)
	var x: Dictionary = kas.sasaran()
	var kayu: Dictionary = x.kurang.filter(func(b: Dictionary) -> bool: return b.id == "kayu")[0]
	ok(kayu.punya == 20 and kayu.perlu == 40 and kas.mengejar("tambang") and not kas.mengejar("aula", no), "tas dan gudang dijumlah: %s" % kayu)
	kas.masuk(800, "cerita"); kas.simpan_barang("kayu", 20); kas.simpan_barang("batu", 10)
	x = kas.sasaran()
	ok(x.kurang.is_empty() and x.why.contains("Main Hall"), "bahan lengkap tapi terhalang: '%s'" % x.why)
	sek.bangunan.s.b[0].lv = 2
	sek.bangunan._lupa()
	ok(kas.sasaran().why == "", "tinggal dibangun: '%s'" % kas.sasaran().why)
	gedung("tambang", 0)
	sek.bangunan._ubah()
	ok(kas.sasaran().is_empty(), "selesai sendiri begitu ditaruh")
	sek.bangunan.s.b[-1].sisa = 0; sek.bangunan.s.b[-1].lv = 1
	# kenaikan tingkat
	kas.masuk(100000, "cerita"); kas.simpan_barang("kayu", 60); kas.simpan_barang("batu", 60)
	kas.kejar("aula", no)
	ok(kas.sasaran().nama == "Main Hall tingkat 3", kas.sasaran().nama)
	sek.bangunan._ubah()
	ok(not kas.sasaran().is_empty(), "perubahan lain tidak menghapusnya")
	gs.add_item("kayu", 60); gs.add_item("batu", 60)
	ok(sek.bangunan.naik(no) and kas.sasaran().is_empty(), "selesai begitu dinaikkan")
	kas.kejar("sawah")
	var s2 := gedung("sawah", 1)
	sek.bangunan._ubah()
	kas.kejar("sawah", s2)
	sek.bangunan.bongkar(s2)
	ok(kas.sasaran().is_empty(), "bangunannya dibongkar: sasaran hilang")

func uji_sumber() -> void:
	var DB: Dictionary = sek.bangunan.D.B
	for b: String in DB: for id: String in DB[b][6]:
		ok(not kas.sumber(id).is_empty(), "tidak ada petunjuk untuk " + id)
	ok(" ".join(kas.sumber("kayu")).contains("Bangun Ironwood Mill"), "kayu: %s" % [kas.sumber("kayu")])
	ok(" ".join(kas.sumber("ore")).contains("Tambang bijih"), "ore: %s" % [kas.sumber("ore")])
	ok(" ".join(kas.sumber("inti_besi")).contains("Kalahkan"), "inti_besi: %s" % [kas.sumber("inti_besi")])
	ok(not kas.dijual_di_sini("kayu"), "rumah bukan kota")
	world.peta = "w73"
	ok(kas.dijual_di_sini("kayu") and kas.sumber("kayu")[0].begins_with("Dijual di sini"), "di kota: %s" % [kas.sumber("kayu")])
	sek.lapak.catat("w73")
	world.peta = "w63"
	ok(kas.sumber("kayu")[0].begins_with("Beli di Dewmarket"), "kota yang pernah dilihat: %s" % [kas.sumber("kayu")])

func uji_petugas() -> void:
	gedung("asrama", 3); gedung("sawah", 2)
	kas.masuk(5000, "cerita"); kas.simpan_barang("beras", 100)
	orang(6)
	esok()
	ok(sek.murid.semua().all(func(m: Dictionary) -> bool: return m.tugas == ""), "bawaannya mati: tidak ada yang ditugaskan")
	kas.atur("petugas", true)
	esok()
	ok(sek.murid.semua().filter(func(m: Dictionary) -> bool: return m.tugas.begins_with("b:")).size() == 4, "sawah tingkat 2 terisi 4")
	ok(sek.log_kabar.any(func(k: Dictionary) -> bool: return k.t.begins_with("Old Gu menugaskan 4")), "dilaporkan")

func uji_beras() -> void:
	gedung("asrama", 8); gedung("asrama", 8); gedung("gudang", 4)
	orang(20)
	kas.masuk(5000, "cerita")
	var makan: int = sek.murid.biaya_harian().porsi
	kas.harian(1)
	ok(kas.gudang("beras") == 0, "bawaannya mati")
	kas.atur("beras", true)
	var uang: int = kas.isi()
	kas.harian(1)
	var n: int = kas.gudang("beras")
	ok(n > 0 and uang - kas.isi() <= 200 and uang - kas.isi() <= n * sek.murid.HARGA_PORSI, "beli %d beras seharga %d, batas 200" % [n, uang - kas.isi()])
	kas.atur("batas", 100000)
	kas.harian(1)
	ok(kas.gudang("beras") == makan * kas.BERAS_SAMPAI, "sampai cukup %d hari: %d" % [kas.BERAS_SAMPAI, kas.gudang("beras")])
	uang = kas.isi()
	kas.harian(1)
	ok(kas.isi() == uang, "masih cukup: tidak belanja lagi")
	kas.ambil_barang("beras", kas.gudang("beras"))
	kas.atur("batas", -5)
	ok(kas.s.auto.batas == 0, "batas tidak bisa negatif")
	var kabar: int = sek.log_kabar.size()
	for i in 3: kas.harian(1)
	ok(kas.isi() == uang and sek.log_kabar.size() == kabar + 1, "batas nol: tidak belanja, alasannya sekali saja")
	kas.atur("batas", 100000)
	kas.bayar(kas.isi() - int(sek.murid.biaya_harian().gaji) - sek.bangunan.perawatan(), "cerita")
	uang = kas.isi()
	kas.harian(1)
	ok(kas.isi() == uang, "uang gaji tidak dipakai belanja")

## Beras belanjaan tidak bisa jadi pompa uang: menjual semuanya kembali di kota mana pun yang dekat, tiap hari, tetap rugi.
func uji_beras_adil() -> void:
	gedung("asrama", 8); gedung("gudang", 8)
	orang(30)
	kas.atur("beras", true); kas.atur("batas", 100000)
	for kota: String in sek.lapak.KOTA.filter(func(k: String) -> bool: return kas.Wil.jarak(k, "w63") <= 3):
		kas.masuk(20000, "cerita")
		var uang: int = kas.isi()
		for i in 5:
			kas.harian(1)
			var n: int = kas.gudang("beras")
			sek.pasar.jual(kota, "beras", n, true)
			kas.ambil_barang("beras", kas.gudang("beras"))
			sek.pasar.harian(1)
		ok(kas.isi() < uang, "beras otomatis dijual di %s untung %d" % [kota, kas.isi() - uang])
	# ditekan acak berpuluh hari bersama urusan lain
	var acak := RandomNumberGenerator.new()
	acak.seed = 4
	for id in ["sawah", "penggergajian", "tambang"]: gedung(id, 3)
	for h in 40:
		for i in 6:
			kas.atur(["setor", "petugas", "beras"][acak.randi() % 3], acak.randf() < 0.7)
			kas.atur("batas", acak.randi_range(-100, 900))
			kas.kejar(sek.bangunan.D.B.keys()[acak.randi() % 30], acak.randi_range(-2, 6))
			gs.add_item("kayu", 3)
			kas.setor_bahan()
			kas.sasaran()
		esok()
		ok(kas.isi() >= 0 and gs.stones >= 0, "uang negatif hari %d" % h)

## Gudang penuh dan goresan kecil tidak boleh menghilangkan barang mahal, ranjang, atau regu.
func uji_penuh() -> void:
	gedung("asrama", 3); gedung("tenun", 7); gedung("aula_misi", 1)
	orang(16)
	sek.murid.isi_otomatis()
	kas.masuk(1_000_000, "cerita")
	for x: String in ["sutra", "core4", "core5"]: kas.simpan_barang(x, sek.bangunan.RESEP.jub5[1][x])
	sek.bangunan.pesan("jub5")
	for i in 8:
		kas.simpan_barang("batu", kas.ruang())
		sek.bangunan.harian(sek.hari)
	ok(kas.gudang("jub5") == 0 and sek.bangunan.pesanan().size() == 1 and sek.bangunan.pesanan()[0].tunggu.contains("gudang penuh"), "jubah jadi menunggu ruang: %s" % [sek.bangunan.pesanan()])
	kas.ambil_barang("batu", 50)
	sek.bangunan.harian(sek.hari)
	ok(kas.gudang("jub5") == 1 and sek.bangunan.pesanan().is_empty(), "ada ruang: jubah masuk gudang")
	var m: Dictionary = sek.murid.semua()[0]
	ok(sek.murid.beri_barang(m.no, "jub5"), "jubah dipakai murid")
	kas.simpan_barang("batu", kas.ruang())
	sek.murid.usir(m.no)
	ok(kas.gudang("jub5") + gs.item_count("jub5") == 1, "murid pergi saat gudang penuh: jubahnya tidak hilang")
	var regu: int = sek.murid.regu()
	var ranjang: int = sek.murid.tempat()
	for b: Dictionary in sek.bangunan.daftar(): b.rusak = 0.02
	sek.bangunan._lupa()
	ok(sek.murid.regu() == regu and sek.murid.tempat() == ranjang, "goresan 2%%: regu %d ranjang %d" % [sek.murid.regu(), sek.murid.tempat()])

func uji_simpan() -> void:
	gedung("aula", 2)
	kas.atur("petugas", true); kas.atur("batas", 350)
	kas.kejar("sawah")
	var d: Dictionary = JSON.parse_string(JSON.stringify(sek.simpan()))
	sek.muat(d.duplicate(true))
	ok(kas.s.auto.petugas and not kas.s.auto.beras and kas.s.auto.batas == 350 and kas.sasaran().nama == "Spirit Rice Field", "setelan dan sasaran tersimpan")
	d.kas.erase("auto"); d.kas.erase("kejar")
	sek.muat(d.duplicate(true))
	ok(not kas.s.auto.setor and not kas.s.auto.petugas and kas.sasaran().is_empty(), "simpanan v3.0 termuat dengan bawaan mati")
	d.kas["kejar"] = {"id": "tidak_ada", "no": 1, "lv": 1}
	sek.muat(d)
	ok(kas.sasaran().is_empty(), "sasaran yang tidak dikenal dibuang")
