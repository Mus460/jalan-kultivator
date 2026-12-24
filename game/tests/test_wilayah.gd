extends SceneTree
## Bangunan rumah dan daerah benua: letak, antrean, perawatan, bengkel, pajak, resah, pemberontakan. ./run.sh headless -s res://tests/test_wilayah.gd
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const DB := preload("res://logic/sekte/data/bangunan.gd")
const Barang := preload("res://logic/sekte/data/barang.gd")

## Pengganti murid dan perang supaya angka yang diuji di sini tidak ikut berubah bersama modul itu.
class MuridTiruan extends "res://logic/sekte/modul.gd":
	var m: Array = []
	func semua() -> Array: return m
	func satu(no: int) -> Dictionary:
		for x: Dictionary in m: if x.no == no: return x
		return {}
	func jumlah() -> int: return m.size()
	func tempat() -> int: return 99
	func daya(_no: int) -> float: return 100.0
	func calon() -> Array: return []
	func beri_tugas(no: int, tugas: String) -> Dictionary:
		if satu(no).is_empty(): return {"ok": false, "why": "tidak ada"}
		satu(no).tugas = tugas
		return {"ok": true, "why": ""}
class PerangTiruan extends "res://logic/sekte/modul.gd":
	var n := 0
	func baru() -> void: s = {"p": [], "menang": 0, "kalah": 0, "bertahan": 0}
	func tokoh_tempur(_id: String) -> bool: return false
	func prajurit() -> int: return n
	func bertempur() -> bool: return false
	func ancaman() -> Array: return []
	func daya_jaga(_w: String) -> float: return 25.0 * (n + 1)
	func terap(k: String, v: Variant) -> bool:
		if k == "prajurit": n += v
		return k == "prajurit"
class FaksiTiruan extends "res://logic/sekte/modul.gd":
	func info(_id: String) -> Dictionary: return {"prajurit": 100}
	func daya(_id: String) -> float: return 3000.0

var gagal := 0
var GS: Node
var Sekte: Node
var World: Node
var b: RefCounted
var w: RefCounted
var kas: RefCounted

func _init() -> void: _jalan.call_deferred()
func cek(ok: bool, t: String) -> void:
	if ok: return
	gagal += 1
	print("GAGAL ", t)

func _jalan() -> void:
	await process_frame
	GS = root.get_node("GS"); Sekte = root.get_node("Sekte"); World = root.get_node("World")
	GS.save_path = "user://save_uji_wilayah.json"
	for n: String in Sekte.URUTAN: Sekte.set(n, load("res://logic/sekte/%s.gd" % (n if n in ["kas", "bangunan", "wilayah", "dewa", "keluarga", "samar"] else "modul")).new())      # modul lain diuji di berkasnya sendiri
	_letak()
	_medan_sungguhan()
	_antrean()
	_petugas_dan_rusak()
	_bengkel()
	_pemilik()
	_pajak()
	_berontak()
	_panjang()
	for x in ["user://save_uji_wilayah.json", "user://save_uji_wilayah.json.bak"]: if FileAccess.file_exists(x): DirAccess.remove_absolute(x)
	print("GAGAL %d" % gagal if gagal else "LULUS")
	quit(mini(gagal, 1))

func _baru(uang := 1_000_000) -> void:
	Sekte.murid = MuridTiruan.new(); Sekte.perang = PerangTiruan.new(); Sekte.faksi = FaksiTiruan.new()
	GS.new_game("api", 7)
	b = Sekte.bangunan; w = Sekte.wilayah; kas = Sekte.kas
	Sekte.berdiri = true
	Sekte.hari = 1
	World.reset()
	World.peta = Wil.RUMAH
	World.spawn = Vector2(128.5, 128.5) * 16.0
	b.pasang()
	kas.masuk(uang, "cerita")
	_isi_gudang()
func _isi_gudang() -> void: for id in ["kayu", "batu", "ore", "giok", "kertas", "herb", "sutra", "formasi", "daging"]: GS.add_item(id, 100000)
func _hari(n: int) -> void:
	for i in n:
		Sekte.hari += 1
		b.harian(Sekte.hari)
		w.harian(Sekte.hari)
		_sehat()
func _sehat() -> void: for m in [b, w, kas]: for x: String in m.periksa(): cek(false, "hari %d: %s" % [Sekte.hari, x])
func _paksa_lv(id: String, lv: int) -> void:
	for x: Dictionary in b.s.b:
		if x.id == id: x.lv = lv; x.sisa = 0; b.s.antre.erase(x.no)
	b._lupa()
func _isi_petugas(no: int, n: int) -> void:
	for i in n: Sekte.murid.m.append({"no": Sekte.murid.m.size() + 1, "tugas": "b:%d" % no, "luka": 0})
	b._lupa()

func _letak() -> void:
	_baru()
	cek(not b.boleh("asrama", Vector2i(110, 120)).ok, "asrama tanpa aula")
	cek(not b.boleh("aula", Vector2i(125, 126)).ok, "menutup spawn")
	cek(not b.boleh("aula", Vector2i(90, 90)).ok, "di luar lahan")
	World.cliff[120 * 256 + 126] = 1
	cek(not b.boleh("aula", Vector2i(124, 118)).ok, "di atas tebing")
	World.cliff[120 * 256 + 126] = 0
	World.base_water[120 * 256 + 126] = 0.5
	cek(not b.boleh("aula", Vector2i(124, 118)).ok, "di atas air")
	World.base_water[120 * 256 + 126] = 0.0
	World.height[120 * 256 + 126] = 6.0
	cek(not b.boleh("aula", Vector2i(124, 118)).ok, "tanah miring")
	World.height[120 * 256 + 126] = 0.0
	World.obj[120 * 256 + 126] = World.O.OAK
	World.peta = "embun"
	cek("Pulang" in b.boleh("aula", Vector2i(124, 118)).why, "di peta lain harus disuruh pulang: " + b.boleh("aula", Vector2i(124, 118)).why)
	World.peta = Wil.RUMAH
	# lorong satu petak di antara dua tebing panjang: bangunan di tengahnya menutup jalan
	for x in range(100, 158): if x != 128: World.cliff[111 * 256 + x] = 1
	for y in range(100, 112): World.cliff[y * 256 + 100] = 1; World.cliff[y * 256 + 157] = 1
	for x in range(100, 158): World.cliff[100 * 256 + x] = 1
	Sekte.berdiri = true
	cek("menutup jalan" in b.boleh_tempat("menara", Vector2i(127, 112)).why, "menutup lorong: " + b.boleh_tempat("menara", Vector2i(127, 112)).why)
	cek(b.boleh_tempat("menara", Vector2i(127, 115)).ok, "agak jauh dari lorong boleh: " + b.boleh_tempat("menara", Vector2i(127, 115)).why)
	for i in 65536: World.cliff[i] = 0
	var uang: int = kas.isi()
	cek(b.bangun("aula", Vector2i(124, 118)), "membangun aula: " + b.boleh("aula", Vector2i(124, 118)).why)
	cek(kas.isi() == uang - 500, "biaya aula")
	cek(World.solid[120 * 256 + 126] == 1 and World.obj[120 * 256 + 126] == World.O.NONE, "tapak padat, pohon ditebang")
	cek(World.buildings.size() == 1 and World.buildings[0].art == "b_s_lahan", "gambar perancah")
	cek(not b.bangun("aula", Vector2i(110, 130)), "aula kedua")
	cek(b.lv("aula") == 0, "belum jadi")
	_hari(1)
	cek(b.lv("aula") == 1 and World.buildings[0].art == "b_s_aula" and World.buildings.size() == 1, "aula jadi")
	cek(b.jari() == 29, "lahan meluas")
	cek(not b.boleh("asrama", Vector2i(133, 121)).ok, "rapat atau menimpa aula")
	cek(b.bangun("asrama", Vector2i(135, 118)), "asrama di sebelah: " + b.boleh("asrama", Vector2i(135, 118)).why)
	_hari(1)
	var no: int = b.daftar()[1].no
	cek(b.pindah(no, Vector2i(136, 118)), "pindah menimpa tapak lama sendiri")
	cek(World.solid[118 * 256 + 135] == 0 and World.solid[118 * 256 + 141] == 1 and b.efek("tempat") == 0.0, "tapak ikut pindah, sehari tidak dipakai")
	_hari(1)
	cek(b.efek("tempat") == 6.0 and b.lv("asrama") == 1, "pindah tidak menaikkan tingkat")
	World.reset(); World.peta = Wil.RUMAH; b.pasang(); b.pasang()
	cek(World.buildings.size() == 2 and World.solid[119 * 256 + 137] == 1, "pasang() berulang")
	var simpan: Dictionary = JSON.parse_string(JSON.stringify(Sekte.bulat(b.s.duplicate(true))))
	b.muat(Sekte.bulat(simpan))
	cek(b.daftar().size() == 2 and b.daftar()[0].lv is int and b.periksa().is_empty(), "simpan dan muat")

## Petak yang terjangkau jalan kaki dari spawn.
func _capai() -> PackedByteArray:
	var out := PackedByteArray(); out.resize(65536)
	var q := PackedInt32Array([World.idx(World.spawn)])
	out[q[0]] = 1
	var k := 0
	while k < q.size():
		for d: int in [1, -1, 256, -256]:
			var j := q[k] + d
			if j < 0 or j > 65535 or out[j] or World.cliff[j] or World.solid[j] or World.ground[j] == World.G.LAVA or not World.obj[j] in [World.O.NONE, World.O.HERB, World.O.LOTUS, World.O.FLAMEFLOWER]: continue
			out[j] = 1
			q.append(j)
		k += 1
	return out

## Medan berbukit penuh pohon: bangun di mana saja yang diizinkan, lalu pastikan tidak ada petak yang jadi terkurung.
func _medan_sungguhan() -> void:
	_baru()
	World.peta = "embun"
	load("res://world/world_gen.gd").new().generate(7)
	World.peta = Wil.RUMAH
	b.pasang()
	var dulu := _capai()
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	b.s.b.append({"no": 1, "id": "aula", "x": 4, "y": 4, "lv": 10, "sisa": 0, "rusak": 0.0, "pindah": false})      # hanya supaya lahannya luas
	b.s.no = 2
	var lama := 0
	var salah := {}
	for i in 1200:
		var id: String = DB.B.keys()[rng.randi_range(1, DB.B.size() - 1)]
		var p := Vector2i(rng.randi_range(40, 215), rng.randi_range(40, 215))
		var t := Time.get_ticks_usec()
		var c: Dictionary = b.boleh_tempat(id, p)
		lama = maxi(lama, Time.get_ticks_usec() - t)
		salah[c.why.get_slice(" dengan ", 0)] = true
		if not c.ok: continue
		b.s.b.append({"no": b.s.no, "id": id, "x": p.x, "y": p.y, "lv": 1, "sisa": 0, "rusak": 0.0, "pindah": false})
		b.s.no += 1
		b.pasang()
	var kini := _capai()
	var putus := 0
	for i in 65536: if dulu[i] and not kini[i] and not World.solid[i] and not World.obj[i] in [World.O.LANTERN, World.O.PEACH]: putus += 1      # hiasan denah sendiri bukan petak terkurung
	var buntu := 0
	for x: Dictionary in b.s.b: if x.id != "aula" and not kini[(x.y + DB.B[x.id][2][1]) * 256 + x.x + DB.B[x.id][2][0] / 2]: buntu += 1
	print("medan sungguhan: %d bangunan, boleh_tempat paling lama %.1f ms, %d petak terputus, %d pintu buntu, %d macam penolakan" % [b.s.b.size(), lama / 1000.0, putus, buntu, salah.size()])
	cek(b.s.b.size() > 30, "terlalu sedikit tempat membangun")
	cek(putus == 0 and buntu == 0, "%d petak terputus, %d pintu buntu" % [putus, buntu])
	cek(b.periksa().is_empty(), "bangunan di medan sungguhan: %s" % [b.periksa()])

func _antrean() -> void:
	_baru()
	b.bangun("aula", Vector2i(124, 118))
	_hari(1)
	for i in 4: cek(b.bangun("gudang", Vector2i(104 + i * 7, 134)), "gudang %d: %s" % [i, b.boleh("gudang", Vector2i(104 + i * 7, 134)).why])
	_hari(1)
	cek(b.jumlah("gudang") == 2, "dua tukang sehari, jadi %d" % b.jumlah("gudang"))
	_hari(1)
	cek(b.jumlah("gudang") == 4 and Sekte.hitung("jumlah:gudang") == 4 and Sekte.hitung("bangunan_total") == 5, "sisanya besok")
	cek(not b.boleh_naik(2).ok and "Main Hall" in b.boleh_naik(2).why, "tingkat dibatasi aula")
	cek(b.naik(1) and not b.boleh_naik(1).ok, "aula naik sekali saja")
	cek(b.lv("aula") == 1, "tingkat lama tetap dipakai selama dikerjakan")
	_hari(2)
	cek(b.lv("aula") == 2, "aula tingkat 2")
	cek(not b.bongkar(1), "aula tidak bisa dibongkar")
	# bangun lalu bongkar tidak pernah untung
	var uang: int = kas.isi()
	b.bangun("sawah", Vector2i(104, 142))
	b.bongkar(b.daftar()[-1].no)
	cek(kas.isi() == uang - 150 + 60, "kembali 40 persen")
	cek(World.buildings.size() == 5 and b.periksa().is_empty(), "sesudah bongkar")

func _petugas_dan_rusak() -> void:
	_baru()
	b.bangun("aula", Vector2i(124, 118)); _hari(1)
	b.bangun("sawah", Vector2i(110, 134)); _hari(1)
	cek(b.efek("hasil:beras") == 0.0, "sawah tanpa petugas")
	_isi_petugas(2, 1)
	cek(is_equal_approx(b.efek("hasil:beras"), 7.0), "separuh petugas")
	_isi_petugas(2, 3)
	cek(is_equal_approx(b.efek("hasil:beras"), 14.0), "petugas lebih tidak menambah")
	var ada: int = kas.gudang("beras")
	b.harian(9)
	cek(kas.gudang("beras") == ada + 14, "panen masuk gudang")
	b.rusakkan(1.0)
	cek(b.daftar()[1].rusak > 0.4 and b.efek("hasil:beras") < 9.0, "rusak mengurangi hasil")
	_hari(10)
	cek(b.daftar()[1].rusak == 0.0, "diperbaiki pelan-pelan")
	kas.bayar(kas.isi(), "cerita")
	for i in 60:      # tanpa uang sama sekali, bangunan aus tapi tidak mati
		Sekte.hari += 1
		b.harian(Sekte.hari)
	cek(is_equal_approx(b.daftar()[1].rusak, 0.5) and b.efek("hasil:beras") >= 6.9, "tidak dirawat: %f" % b.daftar()[1].rusak)

func _bengkel() -> void:
	for id: String in b.RESEP:
		var bahan := 0
		for k: String in b.RESEP[id][1]:
			cek(Barang.harga(k) > 0, "bahan tanpa harga " + k)
			bahan += Barang.harga(k) * b.RESEP[id][1][k]
		cek(Barang.harga(id) <= bahan * 1.8 and Barang.harga(id) > bahan, "resep %s: %d dari bahan %d" % [id, Barang.harga(id), bahan])
		cek(b.butuh_lv(id) >= 1 and b.butuh_lv(id) <= DB.B[b.JALUR[b.RESEP[id][0]]][3], "tingkat bengkel " + id)
	_baru()
	b.bangun("aula", Vector2i(124, 118)); _hari(1)
	_paksa_lv("aula", 9)
	cek(not b.pesan("p_luka", 3).ok, "pesan tanpa bengkel")
	b.bangun("alkimia", Vector2i(110, 134)); _hari(2)
	cek(b.pesan("p_heal", 3).ok and not b.pesan("p_umur", 1).ok, "pil sesuai tingkat bengkel")
	_hari(1)
	cek(b.pesanan()[0].tunggu == "" and kas.gudang("p_heal") == 0, "belum ada petugas")
	_isi_petugas(2, 2)
	var herba: int = kas.gudang("herb")
	kas.ambil_barang("herb", herba)
	b.harian(20)
	cek("Menunggu" in b.pesanan()[0].tunggu, "menunggu bahan")
	kas.simpan_barang("herb", 20)
	for i in 3: b.harian(21 + i)
	cek(kas.gudang("p_heal") == 3 and kas.gudang("herb") == 11 and b.pesanan().is_empty(), "tiga pil jadi, bahan %d" % kas.gudang("herb"))

func _pemilik() -> void:
	_baru()
	cek(w.milik("kita") == [Wil.RUMAH] and w.pemilik("w33") == "zhao" and w.pemilik("w73") == "", "pemilik awal")
	cek(not w.ganti_pemilik(Wil.RUMAH, "crow", "perang") and w.pemilik(Wil.RUMAH) == "kita", "rumah tidak bisa direbut")
	cek(w.batas() == 2 and not w.penuh(), "batas tanpa aula")
	cek(w.ganti_pemilik("w73", "kita", "perang") and w.bertetangga_kita("w72") and not w.bertetangga_kita("w00"), "tetangga")
	cek(Sekte.hitung("wilayah") == 2, "hitung wilayah")
	Sekte.perang.n = 50
	_isi_petugas(0, 3)
	cek(not w.tempatkan("w73", 60, []).ok and w.tempatkan("w73", 30, [1, 2]).ok, "garnisun")
	cek(Sekte.perang.n == 20 and w.info("w73").garnisun.prajurit == 30 and w.info("w73").garnisun.murid == [1, 2], "isi garnisun")
	var dijaga: float = w.daya_tahan("w73")
	cek(w.tempatkan("w73", 10, [2]).ok and Sekte.perang.n == 40 and Sekte.murid.satu(1).tugas == "" and w.daya_tahan("w73") < dijaga, "garnisun dikurangi")
	cek(not w.tempatkan("w73", 10, [2, 77]).ok and w.info("w73").garnisun.murid == [2], "murid yang tidak ada ditolak utuh")
	Sekte.murid.beri_tugas(3, "b:1")
	cek(not w.tempatkan("w73", 10, [2, 3, 77]).ok and Sekte.murid.satu(3).tugas == "b:1", "yang batal dipindah kembali ke tugas asalnya")
	w.ganti_pemilik("w73", "redkite", "perang")
	cek(Sekte.perang.n == 50 and Sekte.murid.satu(2).tugas == "" and not w.atur_pajak("w73", 2).ok, "yang selamat pulang")
	for id: String in Wil.W:
		cek(w.daya_tahan(id) > 0.0 and is_finite(w.daya_tahan(id)), "daya tahan " + id)
		cek(w.info(id).has_all(["pemilik", "kemajuan", "resah", "pajak", "benteng", "garnisun", "kepala"]), "info " + id)
	cek(Sekte.terap({"wilayah": {"w73": "kita"}}) == null and w.pemilik("w73") == "kita", "efek adegan")
	w.s.w.w73.resah = 10.0
	var maju: int = w.info("w73").kemajuan
	cek(w.bangun_kemajuan("w73").ok and not w.bangun_benteng("w73").ok, "satu pekerjaan per daerah")
	_hari(4)
	cek(w.info("w73").kemajuan == maju + 1, "kemajuan naik")
	for i in 5: cek(w.bangun_benteng("w73").ok, "benteng %d: %s" % [i, w.boleh_bangun("w73", "benteng").why]); _hari(6)
	cek(w.info("w73").benteng == 5 and not w.bangun_benteng("w73").ok, "benteng penuh")
	var simpan: Dictionary = JSON.parse_string(JSON.stringify(w.s))
	simpan.w.erase("w00"); simpan.w["w99"] = {}
	w.muat(Sekte.bulat(simpan))
	cek(w.periksa().is_empty() and w.info("w73").benteng == 5 and w.pemilik("w73") == "kita", "simpan dan muat")

## Nilai hasil satu daerah selama n hari menurut pola pajak; {uang, akhir}. Kemajuan akhir dihargai sebesar biaya membangunnya.
func _nilai(id: String, maju: int, prajurit: int, resah: float, n: int, pola: Callable) -> Dictionary:
	w.ganti_pemilik(id, "kita", "cerita")
	w.s.w[id].merge({"kemajuan": maju, "maju": 0.0, "resah": resah, "prajurit": prajurit}, true)
	var uang := 0.0
	for i in n:
		w.s.w[id].pajak = pola.call(i)
		var h: Dictionary = w.hasil_harian(id)
		uang += h.stone
		for k: String in h.barang: uang += h.barang[k] * Barang.harga(k) * 0.8
		w._suasana(id)
	var akhir: float = w.s.w[id].kemajuan + w.s.w[id].maju
	w.ganti_pemilik(id, "", "cerita")
	return {"uang": uang, "nilai": uang + (akhir - maju) * 480.0 * pow(1.5, Wil.tingkat(id) - 1) * pow(maju + 1, 1.3) * 1.3}

func _pajak() -> void:
	_baru()
	var menang := {}
	for id: String in ["w82", "w53", "w74", "w64", "w43", "w55"]:
		for maju: int in [0, 4, 9]:
			for jaga: int in [0, 60]:
				var terbaik := 0
				var n: Array = range(4).map(func(p: int) -> float: return _nilai(id, maju, jaga, 20.0, 48, func(_i: int) -> int: return p).nilai)
				for p in 4: if n[p] > n[terbaik]: terbaik = p
				menang[terbaik] = menang.get(terbaik, 0) + 1
				cek(terbaik != 3, "%s kemajuan %d jaga %d: memeras terus paling untung %s" % [id, maju, jaga, n])
				var ayun: float = _nilai(id, maju, jaga, 20.0, 48, func(i: int) -> int: return 3 if i % 12 < 4 else 0).nilai
				cek(ayun < n[terbaik] * 1.02, "%s kemajuan %d jaga %d: memeras sebentar lalu berhenti jadi pompa, %d lawan %d" % [id, maju, jaga, ayun, n[terbaik]])
	print("setelan pajak terbaik menurut keadaan: ", menang)
	cek(menang.size() >= 3, "satu setelan pajak terlalu sering terbaik: %s" % menang)
	# memeras langsung terasa, lalu dibayar kemudian
	var a := _nilai("w82", 3, 0, 5.0, 3, func(_i: int) -> int: return 3)
	var c := _nilai("w82", 3, 0, 5.0, 3, func(_i: int) -> int: return 1)
	cek(a.uang > c.uang, "memeras beberapa hari memang memberi uang cepat")

func _berontak() -> void:
	_baru()
	w.ganti_pemilik("w82", "kita", "perang")
	w.atur_pajak("w82", 3)
	var hari := 0
	while w.pemilik("w82") == "kita" and hari < 80:
		_hari(1)
		hari += 1
	cek(hari > 5 and hari < 80, "diperas tanpa penjaga akhirnya lepas, hari ke-%d" % hari)
	for id in ["w82", "w73", "w72", "w53", "w83"]: w.ganti_pemilik(id, "kita", "cerita")
	_hari(60)
	cek(w.luar() < 5, "terlalu banyak daerah tanpa Main Hall tidak bertahan, tersisa %d" % w.luar())

## Sekte tanpa uang dan tanpa daerah tetap punya jalan, dan satu hari tidak berat.
func _panjang() -> void:
	_baru(0)
	_hari(30)
	cek(kas.isi() >= 1500 and kas.gudang("batu") >= 20 and kas.gudang("kayu") >= 20, "rumah saja cukup untuk aula pertama: %d" % kas.isi())
	kas.masuk(100_000_000, "cerita")
	b.bangun("aula", Vector2i(124, 118)); _hari(1); _paksa_lv("aula", 10); b.pasang()
	var x := 40
	for id: String in DB.B:
		if id == "aula": continue
		b.s.b.append({"no": b.s.no, "id": id, "x": x, "y": 20, "lv": DB.B[id][3], "sisa": 0, "rusak": 0.0, "pindah": false})
		b.s.no += 1
		x += 13
		if x > 230: x = 40; for q: Dictionary in b.s.b: if q.id != "aula": q.y += 10
	for i in 300: Sekte.murid.m.append({"no": 100 + i, "tugas": "b:%d" % (2 + i % 36), "luka": 0})
	for id: String in Wil.W: if Wil.jarak(id, Wil.RUMAH) <= 4: w.ganti_pemilik(id, "kita", "cerita")
	var t := Time.get_ticks_usec()
	for i in 20: b.harian(100 + i)
	var tb := (Time.get_ticks_usec() - t) / 20000.0
	for i in 20: w.harian(100 + i)
	var ms := (Time.get_ticks_usec() - t) / 20000.0
	print("satu hari: bangunan %.2f ms, bersama wilayah %.2f ms" % [tb, ms])
	cek(ms < 4.0, "satu hari terlalu berat: %.2f ms" % ms)
	_sehat()
