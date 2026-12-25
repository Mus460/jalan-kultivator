extends SceneTree
## ./run.sh headless -s res://tests/test_ekonomi.gd
## Semuanya lebih dari satu menit; satu uji saja: -- --uji=<nama>, satu bot saja: -- --bot=<tahap>:<hari>[:semua]
## Menyerang kas, gudang, pasar kota, kios, dan karavan. Modul lain diganti tiruan supaya angkanya tetap.
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const Barang := preload("res://logic/sekte/data/barang.gd")
const Ranah := preload("res://logic/sekte/data/ranah.gd")
## tahap: batas pendapatan bersih sehari (RANCANGAN.md bagian 4), diukur pada tahap awal babnya
const BATAS := {27: 300, 39: 2000, 57: 12000, 81: 60000}

class TBangunan extends "res://logic/sekte/modul.gd":
	var e := {}
	func efek(n: String) -> float: return e.get(n, 0.0)
	func daftar() -> Array: return []
class TWilayah extends "res://logic/sekte/modul.gd":
	var milik := {}
	var pajak := 0
	func pemilik(id: String) -> String: return milik.get(id, load("res://logic/sekte/data/wilayah.gd").W[id][3])
	func info(id: String) -> Dictionary: return {"pemilik": pemilik(id), "kemajuan": 0, "pajak": pajak}
class TFaksi extends "res://logic/sekte/modul.gd":
	var st := {}
	var hub := 0
	func status(id: String) -> String: return st.get(id, "netral")
	func hubungan(_id: String) -> int: return hub
class TSamar extends "res://logic/sekte/modul.gd":
	var t := {}
	var e := {}
	func topeng() -> Dictionary: return t
	func efek(n: String) -> float: return e.get(n, 0.0)
class TMurid extends "res://logic/sekte/modul.gd":
	var m := {}
	func satu(no: int) -> Dictionary: return m.get(no, {})
	func daya(no: int) -> float: return load("res://logic/sekte/data/ranah.gd").daya(m[no].tahap)
	func beri_tugas(no: int, t: String) -> Dictionary:
		if not m.has(no) or t != "" and m[no].tugas != "": return {"ok": false, "why": "sibuk"}
		m[no].tugas = t
		return {"ok": true, "why": ""}
	func lukai(no: int, hari: int, _sebab := "") -> void: m[no].luka = maxi(m[no].luka, hari)
	func gugur(no: int, _sebab: String) -> void: m.erase(no)

var Pasar: GDScript      # memakai autoload, jadi baru bisa dimuat sesudah satu bingkai
var Lapak_: GDScript      # bot tawar-menawarnya dipakai bersama
var D: GDScript      # memuat peta yang memakai autoload, jadi baru bisa sesudah satu bingkai
var gs: Node
var sek: Node
var p: RefCounted
var kas: RefCounted
var kota: Array = Wil.W.keys().filter(func(w: String) -> bool: return Wil.kota(w))
var acak := RandomNumberGenerator.new()
var fails := 0

func ok(c: bool, what: String) -> void:
	if c: return
	fails += 1
	if fails <= 40: printerr("GAGAL: ", what)

func sehat(apa: String) -> void:
	for m: String in ["kas", "pasar", "lapak"]: for x: String in sek.get(m).periksa(): ok(false, "%s: %s" % [apa, x])

func _initialize() -> void: run.call_deferred()

func run() -> void:
	await process_frame
	gs = root.get_node("/root/GS")
	sek = root.get_node("/root/Sekte")
	D = load("res://logic/data.gd")
	gs.save_path = "user://save_test_ekonomi_%d.json" % OS.get_process_id()
	Pasar = load("res://logic/sekte/pasar.gd")
	Lapak_ = load("res://tests/test_lapak.gd")
	for n: String in sek.URUTAN: sek.set(n, load("res://logic/sekte/%s.gd" % (n if n in ["kas", "pasar", "lapak", "dewa"] else "modul")).new())
	for x: Array in [["bangunan", TBangunan], ["wilayah", TWilayah], ["faksi", TFaksi], ["samar", TSamar], ["murid", TMurid]]: sek.set(x[0], x[1].new())
	var pilih := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--uji="): pilih = a.trim_prefix("--uji=")
		if a.begins_with("--bot="):
			lapor_bot("bot_semua" if a.ends_with(":semua") else "bot", int(a.trim_prefix("--bot=").get_slice(":", 0)), int(a.get_slice(":", 1)))
			quit(1 if fails else 0)
			return
	for t: Callable in [uji_kas, uji_gudang, uji_harga, uji_masukan_buruk, uji_bolak_balik, uji_musuh, uji_berita, uji_kios, uji_karavan, uji_kekal, uji_simpan, uji_bot, uji_gabungan, uji_nyata]:
		if pilih != "" and t.get_method() != "uji_" + pilih: continue
		var t0 := Time.get_ticks_msec()
		awal()
		t.call()
		sehat(t.get_method())
		print("%s %d ms" % [t.get_method(), Time.get_ticks_msec() - t0])
	print("LULUS" if fails == 0 else "%d GAGAL" % fails)
	quit(1 if fails else 0)

func awal(tahap := 27) -> void:
	gs.new_game("api", 11)
	gs.playing = false
	gs.bendera.benua = true
	gs.stage = tahap
	gs.stones = 0
	gs.inv = {}
	sek.berdiri = true
	sek.hari = 1
	p = sek.pasar
	kas = sek.kas
	acak.seed = 99
	sek.bangunan.e = {"gudang": 5000.0}
	sek.wilayah.milik = {}; sek.wilayah.pajak = 0
	sek.faksi.st = {}; sek.faksi.hub = 0
	sek.samar.t = {}; sek.samar.e = {}
	sek.murid.m = {}

func esok() -> void:
	sek.hari += 1
	kas.harian(sek.hari)
	p.harian(sek.hari)
	sek.lapak.harian(sek.hari)

# ---------- Kas dan gudang ----------
func uji_kas() -> void:
	gs.stones = 1000
	ok(kas.setor(600) and kas.isi() == 600 and gs.stones == 400, "setor")
	ok(kas.tarik(100) and kas.isi() == 500 and gs.stones == 500, "tarik")
	for n: int in [0, -1, -999999, 1 << 60]: ok(not kas.setor(n) and not kas.tarik(n), "setor/tarik %d ditolak" % n)
	ok(not kas.setor(501) and not kas.tarik(501) and kas.isi() + gs.stones == 1000, "lebih dari yang ada ditolak")
	kas.masuk(-50, "hasil"); kas.masuk(0, "hasil")
	ok(not kas.bayar(-50, "gaji") and not kas.bayar(501, "gaji") and kas.isi() == 500, "nilai negatif tidak mengubah kas")
	ok(kas.bayar(0, "gaji") and kas.bayar(500, "gaji") and kas.isi() == 0, "bayar sampai habis")
	var l: Dictionary = kas.laporan()[-1]
	ok(l.masuk == {"setor": 600} and l.keluar == {"tarik": 100, "gaji": 500}, "laporan %s" % l)
	for i in 40:
		esok()
		kas.masuk(3, "hasil")
	ok(kas.laporan().size() == 24 and kas.laporan()[0].hari == sek.hari - 23, "laporan 24 hari")
	kas.masuk(1 << 62, "hasil")
	kas.masuk(1 << 62, "hasil")
	ok(kas.isi() == kas.MAKS, "kas berhenti di batas")
	ok(kas.terap("kas", -5) and kas.isi() == kas.MAKS - 5 and not kas.terap("nama", 1), "efek adegan kas")

func uji_gudang() -> void:
	sek.bangunan.e = {}
	ok(kas.muat_gudang() == kas.GUDANG_DASAR, "kapasitas dasar")
	ok(kas.simpan_barang("kayu", 150) == 150 and kas.simpan_barang("batu", 100) == 50 and kas.ruang() == 0, "sisa terbuang")
	for x: Array in [["kayu", 0], ["kayu", -3], ["naga_plastik", 5], ["stone", 5], ["", 1]]: ok(kas.simpan_barang(x[0], x[1]) == 0, "simpan %s ditolak" % [x])
	ok(not kas.ambil_barang("kayu", 151) and not kas.ambil_barang("kayu", 0) and not kas.ambil_barang("kayu", -1), "ambil ditolak")
	gs.add_item("herb", 5)
	ok(not kas.titip("herb", 5) and gs.item_count("herb") == 5, "titip saat penuh tidak menghilangkan barang")
	ok(kas.ambil("kayu", 20) and gs.item_count("kayu") == 20 and kas.titip("herb", 5) and kas.gudang("herb") == 5, "titip dan ambil")
	ok(not kas.titip("herb", -5) and not kas.ambil("herb", -5) and not kas.titip("stone", 1), "titip buruk")
	kas.masuk(100, "hasil")
	var c: Dictionary = kas.cukup({"stone": 150, "kayu": 145, "batu": 50, "ore": 2})
	ok(not c.ok and c.kurang == {"stone": 50, "ore": 2}, "cukup menghitung gudang dan tas: %s" % c)
	ok(not kas.bayar_bahan({"stone": 50, "kayu": 151}, "bangun") and kas.isi() == 100 and kas.gudang("kayu") == 130, "gagal bayar tidak mengambil apa pun")
	ok(kas.bayar_bahan({"stone": 50, "kayu": 145}, "bangun") and kas.isi() == 50 and kas.gudang("kayu") == 0 and gs.item_count("kayu") == 5, "gudang dulu, lalu tas")
	ok(not kas.bayar_bahan({"stone": -5}, "bangun") and kas.isi() == 50, "biaya negatif ditolak")
	kas.simpan_barang("batu", kas.ruang())
	kas.terap("gudang", {"giok": 7})
	ok(kas.gudang("giok") == 0 and gs.item_count("giok") == 7, "hadiah cerita masuk tas saat gudang penuh")

# ---------- Harga ----------
func uji_harga() -> void:
	sek.faksi.hub = 100
	sek.samar.e = {"beli": -0.05, "jual": 0.05}
	ok(kota.size() == 11, "sebelas kota")
	for k: String in kota:
		ok(p.kas_kota(k) > 0, "kas " + k)
		for id: String in p.barang(k):
			var h: float = Barang.harga(id)
			for st: int in [0, 1, p.target(k, id), p.target(k, id) * 9]:
				p.s.stok = {k: {id: st}}
				for jenis: String in [""] + Pasar.BERITA.keys():
					p.s.berita = [] if jenis == "" else [{"kota": k, "jenis": jenis, "sampai": 9}]
					var b: int = p.harga_beli(k, id)
					var j: int = p.harga_jual(k, id)
					ok(b > j or st == 0 and b == 0, "%s di %s stok %d: beli %d jual %d" % [id, k, st, b, j])
					ok(j <= h * 1.5 * 2.5 * 1.8 * 0.9 and j >= 0, "%s di %s jual %d di luar batas" % [id, k, j])
					if D.ITEMS[id].buy > 0:
						ok(j <= 0.9 * D.ITEMS[id].buy and p.harga_jual(k, id, 50) <= 45.0 * D.ITEMS[id].buy, "%s dijual melebihi toko lama" % id)
						ok(b == 0 or b >= 1.1 * D.ITEMS[id].sell, "%s dibeli di bawah harga terima toko lama" % id)
			p.s.stok = {}; p.s.berita = []
			ok(not p.barang(k).has("token"), "token tidak dijual")
	for prov: String in Wil.PROVINSI:
		var khas: String = Wil.PROVINSI[prov].khas
		ok(kota.all(func(k: String) -> bool: return p.barang(k).has(khas) == (Wil.provinsi(k) == prov)), khas + " hanya di provinsinya")
	ok(is_equal_approx(Pasar.faktor("w73", "beras"), 0.6) and Pasar.faktor("w11", "sutra") > 1.0 and Pasar.faktor("w83", "ore") <= 1.5, "pengali provinsi")
	for x: Array in [["w83", "w75"], ["w83", "w43"]]:      # contoh di misi "lapak" dan ucapan Auntie Sun harus sungguh untung
		ok(p.harga_jual(x[1], "garam", 40) > p.harga_beli(x[0], "garam", 40), "garam %s ke %s untung" % x)

func uji_masukan_buruk() -> void:
	gs.stones = 1_000_000
	gs.inv = {"kayu": 100000, "token": 3}
	kas.masuk(1_000_000, "hasil")
	kas.simpan_barang("kayu", 500)
	sek.bangunan.e.merge({"karavan": 1.0, "kios": 2.0})
	var sebelum := JSON.stringify([gs.stones, gs.inv, kas.s, p.s])
	for x: Array in [["w73", "kayu", 0], ["w73", "kayu", -7], ["w73", "kayu", 1 << 40], ["w73", "naga_plastik", 1], ["w73", "", 1], ["w73", "token", 1],
			["w73", "stone", 1], ["w73", "inti_besi", 1], ["w63", "kayu", 1], ["w99", "kayu", 1], ["embun", "kayu", 1], ["", "kayu", 1]]:
		for g: bool in [false, true]: ok(not p.beli(x[0], x[1], x[2], g) and not p.jual(x[0], x[1], x[2], g), "ditolak: %s" % [x])
		ok(p.harga_beli(x[0], x[1], x[2]) == 0 and p.harga_jual(x[0], x[1], x[2]) == 0, "harga 0: %s" % [x])
	for x: Array in [[0, "kayu", 5, 9], [3, "kayu", 5, 9], [-1, "kayu", 5, 9], [1, "kayu", 0, 9], [1, "kayu", -5, 9], [1, "kayu", 501, 9], [1, "kayu", 5, 0], [1, "kayu", 5, -9],
			[1, "kayu", 5, 1 << 60], [1, "token", 1, 9], [1, "xx", 1, 9], [1, "", 0, 0]]: ok(not p.atur_kios(x[0], x[1], x[2], x[3]), "kios ditolak: %s" % [x])
	for x: Array in [["w73", {}, []], ["w63", {"kayu": 5}, []], ["zz", {"kayu": 5}, []], ["w73", {"kayu": 0}, []], ["w73", {"kayu": -5}, []], ["w73", {"kayu": 1 << 50}, []],
			["w73", {"kayu": 241}, []], ["w73", {"xx": 1}, []], ["w73", {"teh": 1}, []], ["w73", {"kayu": 5}, [77]], ["w73", {"kayu": 2.5}, []]]: ok(not p.kirim_karavan(x[0], x[1], x[2]).ok, "karavan ditolak: %s" % [x])
	ok(JSON.stringify([gs.stones, gs.inv, kas.s, p.s]) == sebelum, "penolakan tidak mengubah apa pun")

# ---------- Beli-jual di kota yang sama ----------
func uji_bolak_balik() -> void:
	for putaran in 1000:
		var k: String = kota[acak.randi() % kota.size()]
		p.s = {}; p.baru()
		sek.faksi.hub = acak.randi_range(-100, 100)
		sek.wilayah.pajak = acak.randi_range(0, 3)
		sek.wilayah.milik = {k: ["kita", "", Wil.W[k][3]][acak.randi() % 3]}
		sek.samar.e = {"beli": acak.randf_range(-0.05, 0.1), "jual": acak.randf_range(-0.05, 0.05)}
		if acak.randf() < 0.5: p.s.berita = [{"kota": k, "jenis": Pasar.BERITA.keys()[acak.randi() % 5], "sampai": 99}]
		var daftar: Array = p.barang(k)
		var id: String = daftar[acak.randi() % daftar.size()]
		var modal := 100_000_000
		var punya := acak.randi_range(0, 60)
		gs.stones = modal
		gs.inv = {id: punya} if punya > 0 else {}
		if acak.randf() < 0.5: p.s.stok = {k: {id: acak.randi_range(0, p.target(k, id) * 3)}}
		var awal_stok: int = p.stok(k, id)
		var gerak := false
		for i in 25:
			p.s.belanja = {}
			if acak.randf() < 0.5: gerak = p.beli(k, id, acak.randi_range(1, maxi(1, p.stok(k, id)))) or gerak
			elif gs.item_count(id) > 0: gerak = p.jual(k, id, acak.randi_range(1, gs.item_count(id))) or gerak
			ok(gs.item_count(id) + p.stok(k, id) == punya + awal_stok, "barang hilang %s di %s" % [id, k])
		# kembali ke jumlah barang semula
		p.s.belanja = {}
		var beda: int = gs.item_count(id) - punya
		if beda < 0: ok(p.beli(k, id, -beda), "beli kembali")
		while gs.item_count(id) > punya:
			p.s.belanja = {}
			var laku: Vector2i = p.serap(k, id, gs.item_count(id) - punya, p.kas_kota(k))
			if laku.x < 1 or not p.jual(k, id, laku.x): break
		if gs.item_count(id) != punya: continue      # sisanya sudah tak berharga: pasti rugi
		ok(gs.stones < modal if gerak else gs.stones == modal, "%s di %s untung %d" % [id, k, gs.stones - modal])

func uji_musuh() -> void:
	gs.stones = 100000
	gs.add_item("teh", 50)
	ok(p.beli("w75", "teh", 5), "beli di kota netral")
	var netral: int = p.harga_jual("w75", "teh", 20)
	sek.faksi.hub = 100
	ok(p.harga_jual("w75", "teh", 20) > netral, "hubungan baik menaikkan harga jual")
	sek.faksi.hub = -80
	ok(p.harga_jual("w75", "teh", 20) < netral, "hubungan buruk menurunkannya")
	sek.faksi.st = {"azure": "perang"}
	ok(p.tertutup("w75") and not p.beli("w75", "teh", 1) and not p.jual("w75", "teh", 1), "kota musuh tertutup")
	sek.samar.t = {"id": "petani"}
	ok(p.beli("w75", "teh", 1) and p.jual("w75", "teh", 5), "topeng membuka kota musuh")
	sek.bangunan.e.karavan = 1.0
	kas.masuk(5000, "hasil")
	kas.simpan_barang("teh", 50)
	ok(not p.kirim_karavan("w75", {"teh": 10}, []).ok, "karavan tidak bisa ke kota musuh")

func uji_berita() -> void:
	var biasa: int = p.harga_beli("w73", "beras", 10)
	p.s.berita = [{"kota": "w73", "jenis": "paceklik", "sampai": 3}]
	ok(p.harga_beli("w73", "beras", 10) > biasa * 1.7 and p.berita("w73").size() == 1 and p.berita("w83").is_empty(), "paceklik")
	p.s.berita = []
	var ada := {}
	for i in 400:
		esok()
		for k: String in kota:
			var b: Array = p.berita(k)
			ok(b.size() <= 1, "satu berita per kota")
			for x: Dictionary in b:
				ada[x.jenis] = true
				ok(x.sampai >= sek.hari and x.sampai <= sek.hari + 5 and "%s" not in x.teks, "berita %s" % x)
	ok(ada.size() == Pasar.BERITA.size(), "semua jenis berita muncul: %s" % [ada.keys()])

# ---------- Kios ----------
func uji_kios() -> void:
	sek.bangunan.e.merge({"kios": 2.0, "pendatang": 24.0})
	kas.simpan_barang("teh", 300)
	kas.simpan_barang("kayu", 100)
	ok(p.kios().size() == 2 and p.atur_kios(1, "teh", 200, 14) and kas.gudang("teh") == 100, "isi kios")
	ok(p.atur_kios(1, "teh", 50, 15) and kas.gudang("teh") == 250, "kurangi isi")
	ok(p.atur_kios(1, "kayu", 60, 9) and kas.gudang("teh") == 300 and kas.gudang("kayu") == 40, "ganti barang")
	ok(p.atur_kios(1, "", 0, 0) and kas.gudang("kayu") == 100 and p.kios()[0].sisa == 0, "kosongkan")
	kas.simpan_barang("herb", 5)
	ok(not p.atur_kios(2, "herb", 5, 6), "herb di atas harga toko lama ditolak")
	p.atur_kios(1, "teh", 300, roundi(Pasar.wajar("teh")))
	var laku := 0
	for i in 5:
		esok()
		laku += p.kios()[0].laku
	ok(laku > 0 and kas.isi() == laku * p.kios()[0].harga and p.kios()[0].sisa == 300 - laku, "kios laku %d, kas %d" % [laku, kas.isi()])
	ok(kas.isi() <= 5 * 24 * Pasar.BELANJA * p._skala() + 5 * 14, "kios dibatasi dompet pendatang")
	p.atur_kios(1, "teh", 100, 200)
	var k0: int = kas.isi()
	for i in 20: esok()
	ok(kas.isi() == k0 and p.kios()[0].sisa == 100, "terlalu mahal tidak laku")
	sek.bangunan.e.kios = 0.0
	esok()
	ok(p.kios().size() == 1 and not p.kios()[0].buka and p.atur_kios(1, "", 0, 0) and p.kios().is_empty(), "barang bisa diambil dari kios yang tutup")

# ---------- Karavan ----------
func uji_karavan() -> void:
	sek.bangunan.e.karavan = 2.0
	kas.masuk(5000, "hasil")
	kas.simpan_barang("teh", 100)
	sek.murid.m = {1: {"tahap": 40, "tugas": "", "luka": 0, "sehat": 1.0, "tokoh": ""}, 2: {"tahap": 40, "tugas": "b:1", "luka": 0, "sehat": 1.0, "tokoh": "heshi"}}
	var dekat: Dictionary = p.perkiraan("w83", {"teh": 20})
	var jauh: Dictionary = p.perkiraan("w13", {"teh": 20})
	ok(dekat.risiko < jauh.risiko and dekat.hari < jauh.hari and dekat.biaya < jauh.biaya, "jauh lebih berisiko: %s / %s" % [dekat, jauh])
	ok(p.perkiraan("w13", {"teh": 20}, [1]).risiko < jauh.risiko, "pengawal menurunkan risiko")
	sek.faksi.st = {"zhao": "perang", "azure": "perang", "crow": "perang", "thunder": "perang", "ledger": "perang", "star": "perang"}
	ok(p.perkiraan("w13", {"teh": 20}).risiko > jauh.risiko, "melewati daerah musuh lebih berisiko")
	sek.faksi.st = {}
	ok(not p.kirim_karavan("w83", {"teh": 20}, [1, 2]).ok and sek.murid.m[1].tugas == "" and kas.gudang("teh") == 100, "pengawal sibuk: semuanya batal")
	ok(not p.kirim_karavan("w83", {"teh": 20}, [1, 1]).ok and sek.murid.m[1].tugas == "", "pengawal ganda ditolak")
	ok(p.kirim_karavan("w83", {"teh": 20}, [1]).ok and p.karavan().size() == 1 and kas.gudang("teh") == 80 and kas.isi() == 5000 - dekat.biaya, "berangkat")
	for i in dekat.hari: esok()
	ok(p.karavan().is_empty() and (not sek.murid.m.has(1) or sek.murid.m[1].tugas == ""), "pulang")
	# banyak perjalanan: ada yang dirampok, rata-rata tetap mendekati perkiraan
	awal()
	sek.bangunan.e.karavan = 1.0
	kas.masuk(100000, "hasil")
	var kira := 0
	var hasil := 0
	var dirampok := 0
	var risiko: float = p.perkiraan("w11", {"teh": 60}).risiko
	for i in 150:
		p.s.berita = []; p.s.stok = {}
		kas.simpan_barang("teh", 60)
		var e: Dictionary = p.perkiraan("w11", {"teh": 60})
		var k0: int = kas.isi()
		ok(p.kirim_karavan("w11", {"teh": 60}, []).ok, "berangkat ke-%d" % i)
		kira += int(e.hasil * (1.0 - e.risiko * 0.7)) - e.biaya
		for h in e.hari: esok()
		dirampok += sek.log_kabar.filter(func(x: Dictionary) -> bool: return "dirampok" in x.t).size()
		sek.log_kabar = []
		hasil += kas.isi() - k0
		kas.ambil_barang("teh", kas.gudang("teh")) if kas.gudang("teh") > 0 else false
	print("  risiko %.2f, dirampok %d dari 150, hasil %d, perkiraan %d" % [risiko, dirampok, hasil, kira])
	ok(absf(dirampok / 150.0 - risiko) < 0.12 and p.hitung("karavan") > 100, "dirampok %d dari 150, risiko %.2f" % [dirampok, risiko])
	ok(absf(hasil - kira) < absf(kira) * 0.35, "karavan menghasilkan %d, perkiraan %d" % [hasil, kira])

# ---------- Kekekalan: barang dan uang selama 120 hari aksi acak ----------
func aksi_acak() -> void:
	var k: String = kota[acak.randi() % kota.size()]
	var daftar: Array = p.barang(k)
	var id: String = daftar[acak.randi() % daftar.size()]
	var g := acak.randf() < 0.5
	match acak.randi() % 6:
		0, 1: p.beli(k, id, acak.randi_range(-2, 40), g)
		2:
			var isi: Array = (kas.isi_gudang() if g else gs.inv).keys()
			isi.sort()
			if not isi.is_empty(): p.jual(k, isi[acak.randi() % isi.size()], acak.randi_range(-2, 40), g)
		3: p.atur_kios(acak.randi_range(0, 4), id if g else "", acak.randi_range(0, 30), acak.randi_range(0, 60))
		4: p.kirim_karavan(k, {id: acak.randi_range(0, 30)}, [1] if g else [])
		5:
			kas.titip(id, acak.randi_range(-1, 20)) if g else kas.ambil(id, acak.randi_range(-1, 20))
			kas.setor(acak.randi_range(-10, 300)) if g else kas.tarik(acak.randi_range(-10, 300))

func jumlah_barang() -> int:
	var n := 0
	for d: Dictionary in [gs.inv, kas.s.gudang] + p.s.karavan.map(func(c: Dictionary) -> Dictionary: return c.muatan): for id: String in d: n += d[id]
	for c: Dictionary in p.s.kios.values(): n += c.sisa
	for k: String in kota: for id: String in p.barang(k): n += p.stok(k, id)
	return n

func siapkan_ramai() -> void:
	sek.bangunan.e = {"gudang": 3000.0, "kios": 3.0, "pendatang": 40.0, "karavan": 3.0}
	sek.murid.m = {1: {"tahap": 30, "tugas": "", "luka": 0, "sehat": 1.0, "tokoh": "heshi"}}
	gs.stones = 20000
	kas.masuk(20000, "setor")

func uji_kekal() -> void:
	siapkan_ramai()
	var lama := 0
	for h in 120:
		var b := jumlah_barang()
		for i in 25:
			aksi_acak()
			ok(gs.stones >= 0 and kas.isi() >= 0 and gs.inv.values().all(func(n: int) -> bool: return n > 0), "uang atau tas negatif")
		ok(jumlah_barang() == b, "barang berubah %d saat aksi hari %d" % [jumlah_barang() - b, h])
		var t0 := Time.get_ticks_usec()
		esok()
		lama = maxi(lama, Time.get_ticks_usec() - t0)
		sehat("kekal hari %d" % h)
	for k: String in kota:
		ok(p.kas_kota(k) >= 0, "kas kota negatif")
		for id: String in p.barang(k): ok(p.harga_beli(k, id) > 0 or p.stok(k, id) == 0, "harga beli %s" % id)
	ok(p.hitung("untung") > 0, "laba tercatat")
	print("  hari terberat kas+pasar %.2f ms" % (lama / 1000.0))
	# tanpa aksi, stok kembali ke target dan simpanannya mengecil
	for i in 120: esok()
	ok(p.s.stok.values().all(func(d: Dictionary) -> bool: return d.is_empty()), "stok pulih penuh")

func uji_simpan() -> void:
	siapkan_ramai()
	for h in 12:
		for i in 25: aksi_acak()
		esok()
	var d: String = JSON.stringify({"sekte": sek.simpan(), "inv": gs.inv, "stones": gs.stones, "murid": sek.murid.m[1]})
	var jalur := []
	for ulang in 2:
		var m: Dictionary = JSON.parse_string(d)
		sek.muat(m.sekte)
		gs.inv = sek.bulat(m.inv); gs.stones = int(m.stones)
		sek.murid.m = {1: sek.bulat(m.murid)}
		acak.seed = 5
		for h in 30:
			for i in 15: aksi_acak()
			esok()
			if ulang == 1 and h % 3 == 0:      # muat ulang di tengah jalan tidak boleh mengubah nasib
				sek.muat(JSON.parse_string(JSON.stringify(sek.simpan())))
		sehat("simpan")
		jalur.append(JSON.stringify([gs.stones, gs.inv, kas.s, p.s, str(sek.rng.state)], "", true))
	ok(jalur[0] == jalur[1], "simpan-muat mengubah hasil")
	sek.muat({})
	ok(kas.isi() == 0 and p.karavan().is_empty(), "simpanan lama tanpa babak dua")
	sehat("simpanan kosong")

# ---------- Bot serakah ----------
## Tahu semua harga, berpindah kota tanpa waktu, modal tak terbatas: batas atas untuk pemain mana pun.
## Tiap hari mengambil dagangan dengan bagian untung terbesar (kota, toko lama, atau racikan ke kota atau toko lama) sampai tak ada yang untung.
var _kota_bot: Array
func modal_beli(id: String, n: int) -> Array:      # [biaya, sumber]
	var out := [1 << 60, ""]
	if D.ITEMS[id].buy > 0: out = [D.ITEMS[id].buy * n, "toko"]
	for k: String in _kota_bot:
		var h: int = p.harga_beli(k, id, n)
		if h > 0 and h < out[0]: out = [h, k]
	return out
func ambil(id: String, n: int, dari: String) -> bool: return gs.buy(id, n) if dari == "toko" else p.beli(dari, id, n)

func peluang(id: String) -> Array:      # [bagian untung, sumber, tujuan, n, racik]
	var terbaik := [0.0]
	for n: int in [1, 4, 15]:
		var cara := [modal_beli(id, n) + [false]]
		if gs.recipe_open(id):
			var biaya := 0
			for b: String in D.RECIPES[id].need: biaya += modal_beli(b, D.RECIPES[id].need[b] * n)[0]
			cara.append([biaya, "", true])
		for c: Array in cara:
			if c[0] >= 1 << 50: continue
			for k: String in _kota_bot + ["toko"]:
				var h: int = D.ITEMS[id].sell * n if k == "toko" else p.harga_jual(k, id, n)
				if h > c[0] and (k == "toko" or h <= p.kas_kota(k)) and 1.0 - float(c[0]) / h > terbaik[0]: terbaik = [1.0 - float(c[0]) / h, c[1], k, n, c[2]]
	return terbaik

func bot(tahap: int, daftar_kota: Array, hari: int, semua := false) -> float:
	awal(tahap)
	gs.quest = D.QUESTS.size()
	gs.stones = 1 << 40
	_kota_bot = daftar_kota
	if semua:
		gs.bendera.benua = true
		sek.bangunan.e = {"gudang": 9000.0, "kios": 3.0, "pendatang": 40.0}
		for k: String in kota: sek.lapak.s.nama[k] = 600
	for h in hari:
		var tawaran := {}
		for id: String in Barang.LAMA.keys() + Barang.B.keys(): if Barang.dagang(id): tawaran[id] = peluang(id)
		for langkah in 3000:
			var id := ""
			for x: String in tawaran: if tawaran[x][0] > 0.0 and (id == "" or tawaran[x][0] > tawaran[id][0]): id = x
			if id == "": break
			ok(langkah < 2999, "pompa tanpa batas: %s %s" % [id, tawaran[id]])
			var kini := peluang(id)              # kas kota mungkin sudah terpakai barang lain
			if kini[0] < tawaran[id][0] - 1e-9:
				tawaran[id] = kini
				continue
			var n: int = kini[3]
			if kini[4]:
				for b: String in D.RECIPES[id].need: ambil(b, D.RECIPES[id].need[b] * n, modal_beli(b, D.RECIPES[id].need[b] * n)[1])
				for i in n: ok(gs.craft(id), "racik " + id)
			else: ok(ambil(id, n, kini[1]), "bot membeli " + id)
			ok(gs.sell(id, n) if kini[2] == "toko" else p.jual(kini[2], id, n), "bot menjual " + id)
			tawaran[id] = peluang(id)
		if semua: sampingan()
		ok(semua or gs.inv.is_empty(), "bot tidak menyimpan barang: %s" % gs.inv)
		esok()
	sehat("bot")
	var sisa := 0.0      # yang belum laku dihitung seharga umum, jadi angkanya tetap batas atas
	for id: String in gs.inv: sisa += Barang.harga(id) * gs.inv[id]
	for id: String in kas.s.gudang: sisa += Barang.harga(id) * kas.s.gudang[id]
	for x: Dictionary in p.kios(): if x.sisa > 0: sisa += Barang.harga(x.barang) * x.sisa
	for x: Dictionary in sek.lapak.s.titip: sisa += Barang.harga(x.barang) * x.n
	return (gs.stones + kas.isi() + sisa - (1 << 40)) / hari

## Semua jalur dagang di luar pasar grosir, dimainkan sesempurna mungkin sesudah pasar grosir tidak menguntungkan lagi: pesanan, lelang, titipan, kios rumah, dan dua sesi lapak.
func bot_semua(tahap: int, daftar_kota: Array, hari: int) -> float: return bot(tahap, daftar_kota, hari, true)
func sampingan() -> void:
	var l: RefCounted = sek.lapak
	for k: String in _kota_bot:
		gs.peta = k
		for x: Dictionary in l.papan(k):
			var m := modal_beli(x.barang, x.n)
			if m[0] < x.bayar and l.sanggupi(x.no).ok:
				ambil(x.barang, x.n, m[1])
				ok(l.antar(x.no).ok, "antar pesanan")
	var dagangan := []      # [bagian untung eceran, id]
	for id: String in Barang.LAMA.keys() + Barang.B.keys(): if Barang.dagang(id):
		var m: int = modal_beli(id, 5)[0]
		if m < 1 << 50: dagangan.append([1.0 - m / 5.0 / Barang.harga(id), id])
	dagangan.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var lel: Dictionary = l.lelang()
	if lel and lel.kota in _kota_bot:
		gs.peta = lel.kota
		while l.lelang().i >= 0:
			var v: Dictionary = l.lelang()
			var x: Dictionary = v.lot[v.i]
			var laku: int = _kota_bot.map(func(k: String) -> int: return p.harga_jual(k, x.barang, x.n)).max()
			if x.titipan or v.berikut >= laku or not l.tawar_lelang(v.berikut).ok: l.diam_lelang()
	for k: String in l.LELANG: if k in _kota_bot:
		gs.peta = k
		for x: Array in dagangan: if Barang.tk(x[1]) >= 3 and l.boleh_lelang(k).ok:
			var m := modal_beli(x[1], 1)
			if m[0] < 0.9 * p.umum(k, x[1]) and l.s.titip.size() < 2 and ambil(x[1], 1, m[1]): l.titip_lelang(k, x[1], 1, m[0])
	for x: Dictionary in p.kios():
		if x.sisa > 0: continue
		for d: Array in dagangan:
			var harga: int = mini(roundi(Pasar.wajar(d[1]) * 1.4), int(p._batas_jual(d[1])))
			var m := modal_beli(d[1], 20)
			if harga * 20 <= m[0] or not ambil(d[1], 20, m[1]): continue
			gs.take_item(d[1], 20)
			kas.simpan_barang(d[1], 20)
			p.atur_kios(x.no, d[1], 20, harga)
			break
	var tujuan := _kota_bot.duplicate()
	tujuan.sort_custom(func(a: String, b: String) -> bool: return l.jatah(a) > l.jatah(b))
	for k: String in tujuan.slice(0, 2):
		gs.peta = k
		var isi := []
		var dana: float = l.jatah(k) * 0.6
		for d: Array in dagangan:
			if isi.size() >= l.meja(): break
			var u: float = p.eceran(k, d[1])
			var n := clampi(int(dana / 3.0 / u), 1, 80)
			var kurang: int = n - gs.item_count(d[1])
			var m := modal_beli(d[1], maxi(1, kurang))
			if kurang > 0 and m[0] < 0.7 * u * kurang: ambil(d[1], kurang, m[1])
			if gs.item_count(d[1]) > 0: isi.append({"id": d[1], "n": gs.item_count(d[1]), "harga": maxi(1, roundi(1.2 * u))})
		if not l.buka(k, isi).ok: continue
		while not l.habis():
			if l.antrean().is_empty(): l.maju(2.0)
			else:
				var no: int = l.antrean()[0]
				l.layani(no)
				Lapak_.layani_tahu(l, l.s.sesi.orang[no], false)
		l.tutup()

## Penimbun: membeli saat murah, menyimpan berhari-hari, menjual saat mahal. Sisa dagangan dihitung seharga belinya.
func bot_sabar(tahap: int, daftar_kota: Array, hari: int) -> float:
	awal(tahap)
	gs.stones = 1 << 40
	var pokok := {}
	var barang := Barang.LAMA.keys() + Barang.B.keys()
	for h in hari:
		for k: String in daftar_kota:
			var laris: Array = gs.inv.keys()
			var nisbah := func(id: String) -> float: return p.harga_jual(k, id, mini(5, gs.inv[id])) / (float(pokok[id]) * mini(5, gs.inv[id]))
			laris.sort_custom(func(a: String, b: String) -> bool: return nisbah.call(a) > nisbah.call(b))
			for id: String in laris:
				while gs.item_count(id) > 0:
					var n := mini(5, gs.item_count(id))
					var j: int = p.harga_jual(k, id, n)
					if j < 1.1 * pokok[id] * n or j > p.kas_kota(k) or not p.jual(k, id, n): break
			for id: String in p.barang(k):
				var n := mini(5, p.target(k, id))
				while gs.item_count(id) < 3 * p.target(k, id):
					var b: int = p.harga_beli(k, id, n)
					if b == 0 or b > 0.95 * Barang.harga(id) * n: break
					var punya: int = gs.item_count(id)
					ok(p.beli(k, id, n), "penimbun membeli " + id)
					pokok[id] = (pokok.get(id, 0.0) * punya + b) / (punya + n)
		esok()
	sehat("penimbun")
	var sisa := 0.0
	for id: String in gs.inv: sisa += pokok[id] * gs.inv[id]
	return (gs.stones + sisa - (1 << 40)) / hari

## Kota yang musuhnya sanggup dihadapi pada tahap itu.
func jangkauan(tahap: int) -> Array: return kota.filter(func(k: String) -> bool: return Wil.TK_LV[Wil.tingkat(k)] <= tahap + 6)
func lapor_bot(nama: String, tahap: int, hari: int) -> void:
	var t0 := Time.get_ticks_msec()
	var r: float = call(nama, tahap, jangkauan(tahap), hari)
	print("  %s tahap %d, %d kota, %d hari: %.0f sehari (batas %d), %d ms" % [nama, tahap, jangkauan(tahap).size(), hari, r, BATAS[tahap], Time.get_ticks_msec() - t0])
	var batas: int = BATAS[tahap] * (3 if nama == "bot_semua" else 1)
	ok(r <= batas, "%s tahap %d: %.0f sehari melebihi %d" % [nama, tahap, r, batas])

func uji_bot() -> void:
	lapor_bot("bot", 27, 60)
	lapor_bot("bot", 39, 15)
	# hari-hari pertama paling menguntungkan (stok masih utuh), jadi sebentar pun sudah batas atas
	lapor_bot("bot", 57, 4)
	lapor_bot("bot", 81, 2)
	for tahap: int in BATAS: lapor_bot("bot_sabar", tahap, 60 if tahap < 50 else 20)

## Semua jalur dagang dipakai bersamaan tidak boleh saling memompa.
func uji_gabungan() -> void:
	lapor_bot("bot_semua", 27, 20)
	lapor_bot("bot_semua", 39, 7)
	lapor_bot("bot_semua", 57, 2)
	lapor_bot("bot_semua", 81, 1)

## Bersama modul sungguhan: 60 hari aksi acak di atas sekte lengkap.
func uji_nyata() -> void:
	for n: String in sek.URUTAN:
		var g: GDScript = load("res://logic/sekte/%s.gd" % n)
		if g == null or not g.can_instantiate() or g.source_code.count("\n") < 5:
			print("  DILEWATI: modul %s belum jadi" % n)
			return
	for n: String in sek.URUTAN: sek.set(n, load("res://logic/sekte/%s.gd" % n).new())
	gs.new_game("api", 12)
	gs.playing = false
	gs.stage = 27
	gs.bendera.benua = true
	p = sek.pasar
	kas = sek.kas
	sek.berdiri = true
	gs.stones = 20000
	gs.add_item("teh", 200)
	kas.masuk(20000, "cerita")
	for h in 60:
		sek.hari += 1
		for m: RefCounted in sek.modul(): m.harian(sek.hari)
		for i in 10: aksi_acak()
		ok(gs.stones >= 0 and kas.isi() >= 0, "uang negatif")
		sehat("modul sungguhan hari %d" % h)
	print("  60 hari dengan modul sungguhan: kas %d, tas %d" % [kas.isi(), gs.stones])
