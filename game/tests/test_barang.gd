extends SceneTree
## Racik/beli/jual banyak, kunci barang di semua jalur penjualan, dan keterangan barang tanpa bocoran. ./run.sh headless -s res://tests/test_barang.gd
var gs: Node
var sek: Node
var world: Node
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
	gs.save_path = "user://save_test_barang.json"
	sek.set_process(false)
	for u: Callable in [uji_banyak, uji_toko_terkunci, uji_dagang_terkunci, uji_setor, uji_tetap_boleh, uji_simpan, uji_info]:
		gs.new_game("api", 11)
		gs.playing = false
		world.peta = "embun"
		u.call()
		for x: String in sek.periksa(): ok(false, "%s: %s" % [u.get_method(), x])
	ok(galat.n == 0, "%d galat skrip" % galat.n)
	for f in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(gs.save_path + f))
	print("LULUS" if fails == 0 else "GAGAL %d" % fails)
	quit(mini(fails, 1))

## Benua terbuka, sekte berdiri, pemain di kota Dewmarket.
func benua() -> void:
	gs.stage = 40
	gs.stones = 50000
	gs.bendera.benua = true
	gs.quest = gs.D.QUESTS.size()
	gs.peta = "w73"; world.peta = "w73"
	sek.berdiri = true
	sek.hari = 3; world.day = 3
	var no := 1
	for b in [["aula", 5], ["pasar", 2], ["dermaga", 2], ["gudang", 5]]:
		sek.bangunan.s.b.append({"no": no, "id": b[0], "x": no * 12, "y": 10, "lv": b[1], "sisa": 0, "rusak": 0.0, "pindah": false}); no += 1
	sek.bangunan.s.no = no
	sek.bangunan._lupa()

func uji_banyak() -> void:
	gs.inv = {"herb": 25, "lotus": 3}
	ok(gs.craft_maks("p_heal") == 12 and gs.craft_maks("p_qi") == 3 and gs.craft_maks("p_inti") == 0, "paling banyak: %d" % gs.craft_maks("p_heal"))
	ok(gs.craft("p_heal", 10) and gs.item_count("p_heal") == 10 and gs.item_count("herb") == 5 and gs.counts.craft_p_heal == 10, "racik 10 sekaligus, hitungan ikut")
	ok(not gs.craft("p_heal", 3) and gs.item_count("herb") == 5 and gs.item_count("p_heal") == 10, "bahan kurang: tidak ada yang terpakai")
	for n: int in [0, -1, -5, gs.BELI_MAKS + 1, 1 << 62]:
		ok(not gs.craft("p_heal", n) and not gs.buy("herb", n) and not gs.sell("herb", n), "jumlah %d ditolak" % n)
	ok(gs.item_count("herb") == 5 and gs.item_count("p_heal") == 10 and gs.stones == 0, "tas tidak berubah")
	gs.stones = 100
	ok(gs.buy("herb", 10) and gs.stones == 40 and gs.item_count("herb") == 15 and not gs.buy("herb", 7), "beli 10")
	ok(gs.sell("herb", 15) and gs.stones == 70 and gs.item_count("herb") == 0, "jual semua")

func uji_toko_terkunci() -> void:
	gs.inv = {"herb": 5, "ore": 5}
	gs.ubah_kunci("herb"); gs.ubah_kunci("stone"); gs.ubah_kunci("tidak_ada")
	ok(gs.kunci.keys() == ["herb"], "hanya barang sungguhan yang bisa dikunci")
	ok(not gs.sell("herb") and gs.item_count("herb") == 5 and gs.stones == 0, "toko menolak")
	ok(gs.tolak_jual("herb").contains("Tas") and gs.tolak_jual("ore") == "" and gs.sell("ore"), "yang lain tetap laku")
	gs.ubah_kunci("herb")
	ok(gs.sell("herb") and gs.kunci.is_empty(), "sesudah dibuka bisa dijual")

func uji_dagang_terkunci() -> void:
	benua()
	var L: RefCounted = sek.lapak
	L.s.nama = {"w33": 400}
	gs.inv = {"teh": 40, "sutra": 20}
	sek.kas.masuk(5000, "cerita")
	sek.kas.simpan_barang("teh", 30); sek.kas.simpan_barang("sutra", 10)
	for x: String in ["teh", "sutra"]: gs.ubah_kunci(x)
	var sebelum := JSON.stringify([gs.inv, gs.stones, sek.kas.s, sek.pasar.s])
	for gudang: bool in [false, true]:
		ok(not sek.pasar.jual("w73", "teh", 3, gudang), "pasar menolak, gudang=%s" % gudang)
		var h: Dictionary = L.buka("w73", [{"id": "teh", "n": 3, "harga": 10, "gudang": gudang}])
		ok(not h.ok and h.why.contains("terkunci"), "lapak: %s" % h.why)
	ok(not sek.pasar.atur_kios(1, "teh", 5, 10), "kios menolak")
	var k: Dictionary = sek.pasar.kirim_karavan("w73", {"teh": 5}, [])
	ok(not k.ok and k.why.contains("terkunci"), "karavan: %s" % k.why)
	gs.peta = "w33"; world.peta = "w33"
	for gudang: bool in [false, true]:
		var t: Dictionary = L.titip_lelang("w33", "sutra", 1, 5, gudang)
		ok(not t.ok and t.why.contains("terkunci"), "lelang: %s" % t.why)
	L.s.pesanan = {"w33": [{"no": 1, "barang": "teh", "n": 2, "bayar": 50, "jaminan": 5, "sampai": 9, "pemesan": "x", "teks": "", "ambil": true, "kas": false}]}
	ok(not L.antar(1).ok and L.boleh_antar(1).why.contains("terkunci"), "pesanan: %s" % L.boleh_antar(1).why)
	ok(JSON.stringify([gs.inv, gs.stones, sek.kas.s, sek.pasar.s]) == sebelum, "tidak ada barang atau uang yang bergerak")
	gs.kunci = {}
	ok(L.antar(1).ok and L.titip_lelang("w33", "sutra", 1, 5).ok, "sesudah dibuka: pesanan dan lelang jalan")
	gs.peta = "w73"; world.peta = "w73"
	ok(sek.pasar.jual("w73", "teh", 3) and L.buka("w73", [{"id": "sutra", "n": 3, "harga": 60, "gudang": false}]).ok, "pasar dan lapak jalan")
	# barang yang dikunci tidak ikut dijadikan bonus
	gs.add_item("beras", 50)
	L.s.sesi.aktif = 0
	L.s.sesi.orang[0].merge({"bonus": false, "tawar": 200, "barang": 0, "n": 1}, true)
	ok(L.boleh("bonus", "beras").ok, "beras boleh jadi bonus: %s" % L.boleh("bonus", "beras").why)
	gs.ubah_kunci("beras")
	ok(L.boleh("bonus", "beras").why.contains("terkunci"), "yang terkunci tidak")
	L.s.sesi = {}

func uji_setor() -> void:
	benua()
	gs.peta = "w63"; world.peta = "w63"
	gs.inv = {"kayu": 30, "batu": 10}
	gs.ubah_kunci("kayu")
	ok(sek.kas.setor_bahan() == {"batu": 10} and gs.item_count("kayu") == 30, "setor semua melewati yang terkunci")
	ok(sek.kas.tolak_setor().contains("terkunci"), "alasannya: %s" % sek.kas.tolak_setor())
	sek.kas.atur("setor", true)
	sek.kas._asal = "w73"; sek.kas._datang()
	ok(gs.item_count("kayu") == 30, "setor otomatis juga")
	ok(sek.kas.titip("kayu", 5) and gs.item_count("kayu") == 25, "titip satu per satu tetap boleh")
	gs.ubah_kunci("kayu")
	ok(sek.kas.setor_bahan() == {"kayu": 25}, "dibuka: ikut disetor")

func uji_tetap_boleh() -> void:
	gs.inv = {"herb": 10, "p_heal": 1, "ped1": 1, "ore": 3}
	for x: String in ["herb", "p_heal", "ped1", "ore"]: gs.ubah_kunci(x)
	gs.hp = 5.0
	ok(gs.use_pill("p_heal"), "pil ditelan")
	ok(gs.craft("p_heal", 2) and gs.item_count("herb") == 6, "diracik")
	ok(gs.pakai_alat("ped1") and gs.lepas_alat("senjata") and gs.kunci.has("ped1"), "alat dipakai dan dilepas, kuncinya tetap")
	gs.stones = 100
	ok(gs.upgrade_sword() and gs.item_count("ore") == 0, "ditempa")
	var npc: String = gs.hati.keys().filter(func(n: String) -> bool: return gs.D.NPCS[n].get("suka", {}).size() > 0)[0]
	var suka: String = gs.D.NPCS[npc].suka.keys()[0]
	gs.add_item(suka)
	if not gs.kunci.has(suka): gs.ubah_kunci(suka)
	ok(gs.beri_hadiah(npc, suka) > 0, "dihadiahkan")
	var id: String = gs.D.SIDE.keys().filter(func(k: String) -> bool: return gs.D.SIDE[k].type == "collect")[0]
	var q: Dictionary = gs.D.SIDE[id]
	gs.sampingan[id] = 0
	gs.inv[q.what] = q.goal
	gs.kunci[q.what] = true
	gs._selesai_sampingan(id)
	ok(gs.item_count(q.what) == 0, "diserahkan ke misi")

func uji_simpan() -> void:
	gs.inv = {"herb": 5}
	gs.ubah_kunci("herb"); gs.ubah_kunci("core")
	ok(gs.save_game(), "tersimpan")
	gs.kunci = {}
	ok(gs.load_game() and gs.kunci == {"herb": true, "core": true}, "kunci termuat: %s" % gs.kunci)
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(gs.save_path))
	for isi: Variant in [null, [], "x", {"tidak_ada": true, "stone": true, "ore": true}]:
		d["kunci"] = isi
		if isi == null: d.erase("kunci")
		var f := FileAccess.open(gs.save_path, FileAccess.WRITE)
		f.store_string(JSON.stringify(d)); f.close()
		ok(gs.load_game() and gs.item_count("herb") == 5 and gs.kunci == ({"ore": true} if isi is Dictionary else {}), "kunci %s: %s" % [isi, gs.kunci])
	gs.playing = false
	gs.new_game("api", 3)
	ok(gs.kunci.is_empty(), "permainan baru tanpa kunci")

func uji_info() -> void:
	var D: GDScript = gs.D
	# awal permainan: tidak ada kata tentang benua, bangunan sekte, atau siluman yang belum dikenal
	var kota: Array = sek.lapak.KOTA.map(func(k: String) -> String: return sek.kas.Wil.nama(k))
	var asing: Array = kota + sek.bangunan.D.B.values().map(func(b: Array) -> String: return b[0]) + D.ENEMIES.values().map(func(e: Dictionary) -> String: return e.name) + D.NPCS.values().map(func(x: Dictionary) -> String: return x.name)
	asing = asing.filter(func(n: String) -> bool: return n != "Boss Qian")
	for id: String in D.ITEMS:
		if id == "stone": continue
		var t := ". ".join(sek.kas.sumber(id) + gs.guna(id))
		for n: String in asing: ok(not t.contains(n), "bocor di awal: %s menyebut %s (%s)" % [id, n, t])
		for r: String in D.RECIPES: if not gs.resep_dikenal(r): ok(not t.contains(D.ITEMS[r].name), "bocor resep: %s menyebut %s" % [id, r])
	ok(sek.kas.sumber("herb")[0] == "Petik di alam" and gs.guna("herb")[0].contains("Healing Pill"), "herb: %s, %s" % [sek.kas.sumber("herb"), gs.guna("herb")])
	# hadiah kesukaan baru disebut sesudah pernah memberi
	var suka: String = D.NPCS.bayu.suka.keys()[0]
	gs.hadiah["bayu"] = 1
	ok("Hadiah untuk " + D.NPCS.bayu.name in gs.guna(suka), "kesukaan yang sudah diketahui: %s" % [gs.guna(suka)])
	ok(sek.kas.sumber("suluh")[0].contains("belum kamu kenal"), "siluman asing tidak disebut: %s" % [sek.kas.sumber("suluh")])
	var m: String = D.TEMPUR.keys().filter(func(k: String) -> bool: return D.TEMPUR[k].get("jatuh", {}).has("suluh"))[0]
	gs.counts[m] = 1
	ok(sek.kas.sumber("suluh")[0] == "Kalahkan " + D.ENEMIES[m].name, "sesudah dikalahkan disebut")
	benua()
	for id: String in D.ITEMS:
		if id == "stone" or D.ITEMS[id].kind in ["khusus", "terobosan"]: continue
		ok(not sek.kas.sumber(id).is_empty(), "tidak ada petunjuk untuk %s" % id)
	ok(" ".join(gs.guna("kayu")).contains("Bangun Main Hall"), "kayu: %s" % [gs.guna("kayu")])
	ok(" ".join(sek.kas.sumber("inti_besi")).contains("Iron Spine"), "inti_besi: %s" % [sek.kas.sumber("inti_besi")])
