extends SceneTree
## ./run.sh headless -s res://tests/test_lapak.gd      satu uji saja: tambahkan -- --uji=<nama>
## Menyerang sesi lapak, langganan, pesanan, saingan, lelang, dan penjaga kios; lalu bot pedagang 60 hari di beberapa tahap.
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const Barang := preload("res://logic/sekte/data/barang.gd")
const Data := preload("res://logic/sekte/data/pembeli.gd")
const Pasar_ := "res://logic/sekte/pasar.gd"
const BATAS := {27: 300, 39: 2000, 57: 12000, 81: 60000}      # RANCANGAN.md bagian 4; lapak sendiri paling banyak 1,5 kalinya

class TBangunan extends "res://logic/sekte/modul.gd":
	var e := {"gudang": 5000.0}
	var ada := []
	func efek(n: String) -> float: return e.get(n, 0.0)
	func daftar() -> Array: return ada

var D: GDScript      # memuat peta yang memakai autoload, jadi baru bisa sesudah satu bingkai
var gs: Node
var sek: Node
var l: RefCounted
var p: RefCounted
var kas: RefCounted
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
	gs.save_path = "user://save_test_lapak_%d.json" % OS.get_process_id()
	sek.bangunan = TBangunan.new()
	var pilih := ""
	for a in OS.get_cmdline_user_args(): if a.begins_with("--uji="): pilih = a.trim_prefix("--uji=")
	for t: Callable in [uji_data, uji_sesi, uji_isyarat, uji_watak, uji_masukan_buruk, uji_simpan, uji_akibat, uji_besok, uji_langganan, uji_pesanan, uji_buku, uji_saingan, uji_lelang, uji_jaga, uji_acak, uji_laju, uji_bot]:
		if pilih != "" and t.get_method() != "uji_" + pilih: continue
		var t0 := Time.get_ticks_msec()
		awal()
		t.call()
		sehat(t.get_method())
		print("%s %d ms" % [t.get_method(), Time.get_ticks_msec() - t0])
	print("LULUS" if fails == 0 else "%d GAGAL" % fails)
	quit(1 if fails else 0)

func awal(tahap := 27, kota := "w73") -> void:
	sek.bangunan.e = {"gudang": 5000.0}
	sek.bangunan.ada = []
	gs.new_game("api", 11)
	gs.playing = false
	gs.stage = tahap
	gs.stones = 0
	gs.inv = {}
	gs.bendera.benua = true
	gs.peta = kota
	sek.berdiri = true
	sek.hari = 1
	l = sek.lapak
	p = sek.pasar
	kas = sek.kas
	acak.seed = 7

func esok() -> void:
	sek.hari += 1
	for m: RefCounted in [kas, p, l]: m.harian(sek.hari)

func barang(isi: Dictionary, kali := 1.2, gudang := false) -> Array:
	var out := []
	for id: String in isi:
		if gudang: kas.simpan_barang(id, isi[id])
		else: gs.add_item(id, isi[id])
		out.append({"id": id, "n": isi[id], "harga": mini(l.harga_atas(gs.peta, id), maxi(1, roundi(p.eceran(gs.peta, id) * kali))), "gudang": gudang})
	return out
func buka(isi: Dictionary, kali := 1.2, pas := false) -> void: ok(l.buka(gs.peta, barang(isi, kali), pas).ok, "buka lapak %s" % isi)

## Menunggu orang pertama, lalu melayaninya; -1 bila tidak ada.
func layani_satu() -> int:
	while l.antrean().is_empty():
		if l.habis(): return -1
		l.maju(1.0)
	var no: int = l.antrean()[0]
	ok(l.layani(no).ok, "layani")
	return no
func habiskan() -> void:
	for i in 400:
		if l.habis(): return
		l.maju(5.0)
	ok(false, "sesi tidak pernah selesai")

func uji_data() -> void:
	var Art_: Node = root.get_node("/root/Art")
	for k: String in Data.KERJA:
		for w: String in Data.KERJA[k].watak: ok(Data.WATAK.has(w), "watak kerja " + k)
		for r: String in Data.KERJA[k].rupa: ok(Art_.has(r), "gambar %s" % r)
	ok(Data.KERJA.values().filter(func(k: Dictionary) -> bool: return k.min == 0).size() >= 5, "cukup pembeli untuk pedagang baru")
	for w: String in Data.WATAK:
		ok(Data.UCAP.has(w), "ucapan " + w)
		for k: String in Data.UCAP[w]: ok(Data.UCAP.umum.has(k) and Data.UCAP[w][k].size() > 0, "kunci ucapan %s.%s" % [w, k])
	ok(Data.LANGGANAN.size() >= 6, "langganan contoh")
	for id: String in Data.LANGGANAN:
		var x: Dictionary = Data.LANGGANAN[id]
		ok(x.kota.size() > 0 and x.kota.all(func(k: String) -> bool: return k in l.KOTA) and Data.KERJA.has(x.kerja) and Data.WATAK.has(x.watak) and Art_.has(x.rupa) and x.kabar.size() >= 3 and x.tutup.size() > 0, "langganan " + id)
		ok(x.dari == "" or Data.LANGGANAN.has(x.dari), "kenalan " + id)
		for s: String in x.suka: ok(D.ITEMS.has(s) or cocok(s), "suka %s: %s" % [id, s])
		for b: Dictionary in x.kabar: ok(b.t != "" and b.keys().all(func(k: String) -> bool: return k in ["t", "t_bantu", "t_tipu", "butuh"]), "kabar " + id)
	for x: Dictionary in Data.PEMESAN + Data.KERJA.values() + Data.PELELANG.values(): for s: String in x.suka: ok(D.ITEMS.has(s) or cocok(s), "suka " + s)
	for g: Dictionary in Data.SAINGAN.values() + Data.PELELANG.values(): ok(Art_.has(g.rupa) and (g.wajah == "" or Art_.has("wajah_" + g.wajah)), "gambar " + g.nama)
	for w: String in Data.JAGA: ok(load("res://logic/sekte/data/nama_murid.gd").WATAK.has(w), "watak penjaga " + w)
	# topeng termurah pun masih membeli di atas harga eceran tertinggi
	for t: Dictionary in sek.samar.TOPENG.values(): ok(p.BELI + t.efek.get("beli", 0.0) > p.ECERAN + 0.01, "topeng %s membuat pompa" % t.nama)
	ok(not "—" in JSON.stringify(Data.UCAP) + JSON.stringify(Data.LANGGANAN), "tanda pisah panjang")
func cocok(jenis: String) -> bool: return Barang.B.keys().any(func(id: String) -> bool: return D.ITEMS[id].kind == jenis and Barang.dagang(id))

func uji_sesi() -> void:
	ok(l.boleh_buka("w73").ok and not l.boleh_buka("w83").ok and not l.boleh_buka("w63").ok, "tempat berjualan")
	var modal_: Array = barang({"teh": 60, "kayu": 60, "garam": 60})
	ok(l.buka("w73", modal_).ok and gs.inv.is_empty() and not l.boleh_buka("w73").ok, "barang pindah ke lapak")
	var dana := 0
	for o: Dictionary in l.s.sesi.orang: dana += o.dana
	ok(dana <= l.jatah("w73") * 0.6 and l.s.sesi.orang.size() >= 6, "jatah %d, dana %d" % [l.jatah("w73"), dana])
	var no := layani_satu()
	ok(no >= 0 and not l.layani(no).ok, "melayani")
	var t: Dictionary = l.tampak(no)
	ok(t.teks != "" and "{" not in t.teks and t.gerak != "" and t.badan != "" and t.barang != "" and not t.has("maks"), "tampak %s" % t)
	var r: Dictionary = l.setuju()
	ok(r.ok and r.hasil == "laku" and r.uang == t.tawar and gs.stones == t.tawar and l.s.belanja.w73 == t.tawar, "setuju %s" % r)
	var ada: int = layani_satu()
	if ada >= 0:
		r = l.relakan()
		ok(r.ok and r.hasil == "pergi" and r.uang == 0 and l.s.sesi.aktif == -1, "relakan")
	habiskan()
	var ringkas: Dictionary = l.tutup()
	var terjual := 0
	for b: Dictionary in ringkas.barang: terjual += b.laku
	var tas := 0
	for id: String in gs.inv: tas += gs.inv[id]
	ok(tas + terjual == 180 and l.s.sesi.is_empty() and ringkas.uang == gs.stones, "sisa barang kembali: %s" % ringkas)
	# harga pas: jalan sendiri tanpa tawar-menawar
	awal()
	buka({"teh": 60, "kayu": 60, "garam": 60}, 0.65, true)
	habiskan()
	ok(l.s.sesi.laku >= 4 and gs.stones > 0, "harga pas laku %d" % l.s.sesi.laku)
	l.tutup()
	buka({"teh": 10}, 0.8)
	l.tutup()
	ok(not l.boleh_buka("w73").ok, "dua sesi sehari")
	esok()
	ok(l.boleh_buka("w73").ok, "besok boleh lagi")
	# hari berganti saat pemain sudah pergi atau bersemedi: lapak ditutup dan barangnya pulang
	buka({"batu": 9})
	gs.peta = "w83"
	esok()
	ok(l.s.sesi.is_empty() and gs.inv.batu == 9, "ditinggal pergi")
	# gudang yang mendadak penuh tidak menghilangkan barang
	gs.peta = "w73"
	ok(l.buka("w73", barang({"ore": 30}, 1.2, true)).ok and kas.gudang("ore") == 0, "dari gudang")
	kas.simpan_barang("batu", kas.ruang())
	l.tutup()
	ok(gs.item_count("ore") == 30, "sisa masuk tas saat gudang penuh")

## Isyarat harus benar-benar mengikuti harga rahasia, dan yang rahasia tidak bocor.
func uji_isyarat() -> void:
	buka({"teh": 200})
	var no := layani_satu()
	var o: Dictionary = l.s.sesi.orang[no]
	o.maks = 1000; o.tawar = 500; o.sabar = 9; o.watak = "polos"
	for x: Array in [[700, 0, "senyum"], [950, 1, "biasa"], [1090, 2, "sedih"], [1300, 3, "kaget"], [1500, 4, "marah"]]:
		o.minta = x[0]
		var t: Dictionary = l.tampak(no)
		ok(t.gerak in Data.GERAK[x[1]] and t.raut == x[2], "minta %d: %s %s" % [x[0], t.raut, t.gerak])
	o.watak = "pendiam"
	ok(l.tampak(no).raut == "biasa" and l.tampak(no).gerak in Data.GERAK[4], "pendiam hanya terbaca dari gerak")
	for x: Array in [[3, 0], [2, 1], [1, 2]]:
		o.sabar = x[0]
		ok(l.tampak(no).badan in Data.BADAN[x[1]], "sabar %d" % x[0])
	ok(l.tampak(no).watak == "", "watak orang asing tidak disebut")
	l.s.nama.w73 = 600
	ok(l.tampak(no).watak != "" and l.tampak(no).kiat != "", "pedagang berpengalaman membaca watak")
	for k: String in ["maks", "sabar", "hidung", "v", "dana"]: ok(not l.tampak(no).has(k), "rahasia bocor: " + k)

## Pembeli buatan dengan harga rahasia 1000 dan papan 1200.
func orang(watak: String) -> Dictionary:
	awal()
	buka({"teh": 200, "herb": 50})
	var no := layani_satu()
	var o: Dictionary = l.s.sesi.orang[no]
	var w: Dictionary = Data.WATAK[watak]
	o.merge({"watak": watak, "maks": 1000, "minta": 1200, "tawar": w.buka[0] * 10, "sabar": w.sabar[1], "langganan": "", "hidung": 50, "mood": 0, "ronde": 0, "salah": 0}, true)
	return o
## Tiap watak menuntut cara lain, dan tidak ada satu cara yang selalu paling baik.
func uji_watak() -> void:
	var hasil := {}
	var CARA := {"terima": [], "puji": ["puji"], "bonus": ["bonus"], "tahan": ["tahan", "tahan"], "turun": ["turun", "turun"], "puji_turun": ["puji", "turun"], "bonus_turun": ["bonus", "turun", "turun"]}
	for w: String in Data.WATAK:
		hasil[w] = {}
		for c: String in CARA:
			var o := orang(w)
			o.tawar = Data.WATAK[w].buka[0] * 10
			if w == "ahli": o.minta = 1000
			for a: String in CARA[c]:
				if o.st != "bicara": break
				match a:
					"puji": l.puji()
					"bonus":
						gs.add_item("teh", 9)
						ok(l.bonus("teh").ok, "bonus")
					"tahan": l.tawar(o.minta)
					"turun": l.tawar(maxi(o.tawar + 1, int(o.minta * 0.95)))
			hasil[w][c] = o.tawar if o.st == "bicara" else 0
	var juara := {}
	for w: String in hasil:
		var b := ""
		for c: String in hasil[w]: if b == "" or hasil[w][c] > hasil[w][b]: b = c
		juara[b] = true
		print("  %s: %s, terbaik %s" % [w, hasil[w], b])
		ok(hasil[w].terima < hasil[w][b], "%s: menawar harus ada gunanya" % w)
	ok(juara.size() >= 3, "cara terbaik terlalu seragam: %s" % [juara.keys()])
	ok(hasil.curiga.tahan > hasil.curiga.puji and hasil.gengsi.bonus < hasil.gengsi.terima and hasil.pelit.bonus > hasil.pelit.puji and hasil.buruburu.tahan == 0, "watak tidak terasa berbeda")
	# tidak ada harga di atas isi hati yang diterima, dan menolak terus berujung pergi
	for w: String in Data.WATAK:
		var o := orang(w)
		for i in 12:
			if o.st != "bicara": break
			ok(l.tawar(1001 if o.minta > 1001 else o.minta).hasil != "laku", "%s membayar di atas isi hatinya" % w)
		ok(o.st == "selesai", w + " tidak pernah pergi")
	# bual: ketahuan atau tidak ditentukan sebelum kamu menekannya
	var o := orang("polos")
	ok(l.bual().hasil == "lanjut" and o.tawar > 900, "bual manjur")
	o = orang("ahli")
	ok(l.bual().hasil == "pergi" and gs.stones == 0, "ahli tidak bisa dibuali")

func uji_masukan_buruk() -> void:
	gs.add_item("teh", 50)
	gs.add_item("token", 1)
	kas.simpan_barang("teh", 5)
	var sebelum := JSON.stringify([gs.inv, gs.stones, kas.s, l.s, str(sek.rng.state)])
	var b := {"id": "teh", "n": 5, "harga": 10}
	for x: Array in [[], [{}], [b, b], [1], ["teh"], [b.merged({"n": 0}, true)], [b.merged({"n": -4}, true)], [b.merged({"n": 51}, true)], [b.merged({"n": 2.5}, true)], [b.merged({"n": 1 << 60}, true)], [b.merged({"harga": 0}, true)],
			[b.merged({"harga": -9}, true)], [b.merged({"harga": 1 << 60}, true)], [b.merged({"id": "token", "n": 1}, true)], [b.merged({"id": "xx"}, true)], [b.merged({"id": "stone"}, true)], [b.merged({"id": null}, true)],
			[b.merged({"gudang": true, "n": 6}, true)], [b.merged({"gudang": 1}, true)], [b, {"id": "kayu", "n": 1, "harga": 1}, {"id": "batu", "n": 1, "harga": 1}, {"id": "ore", "n": 1, "harga": 1}]]:
		var r: Dictionary = l.buka("w73", x)
		ok(not r.ok and r.why != "", "ditolak: %s" % [x])
	for k: String in ["", "w99", "w63", "w83", "embun", "w11"]: ok(not l.buka(k, [b]).ok, "kota ditolak " + k)
	for r: Dictionary in [l.setuju(), l.tawar(5), l.bonus("teh"), l.puji(), l.bual(), l.relakan(), l.layani(0), l.layani(-1), l.layani(99), l.sanggupi(5), l.antar(5), l.tawar_lelang(5), l.diam_lelang(), l.lewat_lelang(),
			l.titip_lelang("w73", "teh", 1, 1), l.titip_lelang("w33", "sutra", 1, 1), l.atur_jaga(1, 1), l.atur_jaga(-1, 0)]: ok(not r.ok and r.why != "", "tanpa sesi ditolak")
	ok(l.maju(1.0).is_empty() and l.tutup().is_empty() and l.tampak(0).is_empty() and l.antrean().is_empty(), "tanpa sesi kosong")
	ok(JSON.stringify([gs.inv, gs.stones, kas.s, l.s, str(sek.rng.state)]) == sebelum, "penolakan tidak mengubah apa pun")
	ok(l.buka("w73", [b]).ok, "buka")
	for t: float in [0.0, -5.0, NAN, INF, 1e9]: ok(l.maju(t).is_empty() and l.s.sesi.ms == 0, "waktu buruk %s" % t)
	var no := layani_satu()
	if no >= 0:
		var o: Dictionary = l.s.sesi.orang[no]
		for h: int in [0, -1, o.tawar, o.minta + 1, 1 << 60]: ok(not l.tawar(h).ok, "tawar buruk %d" % h)
		for id: String in ["", "xx", "token", "stone", "ped5"]: ok(not l.bonus(id).ok, "bonus buruk " + id)
		ok(not l.boleh("tawar", 2.5).ok and not l.boleh("tawar").ok and not l.boleh("menari").ok, "aksi buruk")
	gs.tribulation = true
	l.tutup()
	ok(not l.boleh_buka("w73").ok, "tidak saat petir")
	gs.tribulation = false

func gerak_acak() -> void:
	if l.s.sesi.is_empty(): return
	if l.s.sesi.aktif < 0:
		if l.antrean().is_empty(): l.maju(acak.randf_range(0.1, 9.0))
		else: l.layani(l.antrean()[acak.randi() % l.antrean().size()])
		return
	var o: Dictionary = l.s.sesi.orang[l.s.sesi.aktif]
	match acak.randi() % 8:
		0: l.setuju()
		1: l.relakan()
		2: l.puji()
		3: l.bual()
		4: l.bonus(["herb", "teh", "garam"][acak.randi() % 3])
		_: l.tawar(acak.randi_range(o.tawar, o.minta))
	if l.habis(): l.tutup()

func uji_simpan() -> void:
	var jalur := []
	awal()
	buka({"teh": 80, "garam": 80, "kayu": 80})
	for i in 6: gerak_acak()
	var d := JSON.stringify({"sekte": sek.simpan(), "inv": gs.inv, "stones": gs.stones})
	for ulang in 3:
		var m: Dictionary = JSON.parse_string(d)
		sek.muat(m.sekte)
		gs.inv = sek.bulat(m.inv); gs.stones = int(m.stones)
		acak.seed = 3
		for h in 12:
			for i in 60:
				gerak_acak()
				if l.s.sesi.is_empty() and l.boleh_buka(gs.peta).ok and acak.randf() < 0.3: buka({"teh": 30, "garam": 30})
				if ulang == 1 and i % 7 == 0 or ulang == 2 and i == 30:      # muat ulang di tengah tawar-menawar
					sek.muat(JSON.parse_string(JSON.stringify(sek.simpan())))
			esok()
			sehat("simpan")
		jalur.append(JSON.stringify([gs.stones, gs.inv, kas.s, p.s, l.s, str(sek.rng.state)], "", true))
	ok(jalur[0] == jalur[1] and jalur[0] == jalur[2], "simpan-muat mengundi ulang")
	sek.muat({})
	ok(l.s.sesi.is_empty() and l.nama_dagang() == 0, "simpanan lama tanpa lapak")
	# seluruh permainan lewat berkas simpanan
	awal()
	buka({"teh": 80})
	layani_satu()
	var s0 := JSON.stringify(l.s, "", true)
	ok(gs.save_game() and gs.load_game() and JSON.stringify(sek.lapak.s, "", true) == s0, "berkas simpanan membawa sesi lapak")
	for x: String in ["", ".bak"]: if FileAccess.file_exists(gs.save_path + x): DirAccess.remove_absolute(gs.save_path + x)

func uji_akibat() -> void:
	l.s.nama.w73 = 50
	var jatah0: int = l.jatah("w73")
	buka({"teh": 100})
	var no := layani_satu()
	var o: Dictionary = l.s.sesi.orang[no]
	o.watak = "polos"; o.hidung = 99; o.langganan = "nenek_bao"
	l._kenali("nenek_bao").akrab = 60
	l.bual()
	l.setuju()
	l.tutup()
	var n0: int = l.nama_dagang("w73")
	esok()
	ok(l.nama_dagang("w73") <= n0 - 6 and l.suasana("w73") == "curiga" and l.jatah("w73") < jatah0, "yang ditipu bercerita besoknya")
	ok(l.kenal("nenek_bao").tipu == 1 and l.kenal("nenek_bao").akrab < 30 and not l._mau_datang("nenek_bao", "w73"), "langganan marah")
	for i in 9: esok()
	ok(l._mau_datang("nenek_bao", "w73") and l.suasana("w73") == "", "marahnya reda")
	# hari yang memuaskan membuat besok ramai
	awal(45)
	buka({"teh": 100, "ikan": 100, "kayu": 100}, 0.6)
	while layani_satu() >= 0: l.setuju()
	var r: Dictionary = l.tutup()
	ok(r.puas >= 65 and l.suasana("w73") == "ramai", "ramai: %s" % r)
	esok()
	ok(l.suasana("w73") == "ramai", "ramainya terasa besok")
	esok()
	ok(l.suasana("w73") == "", "lalu biasa lagi")

func uji_besok() -> void:
	ok(l.besok("w73").is_empty(), "hari biasa tanpa alasan palsu")
	buka({"beras": 1}, 0.6)
	while not l.habis(): l.maju(5.0)      # sebutir beras: sesudah itu tikar kosong dan orang bertanya
	var cari: Array = l.tutup().cari
	ok(not cari.is_empty() and D.ITEMS[cari[0]].name in str(l.besok("w73")), "yang dicari disebut: %s" % [l.besok("w73")])
	ok(l.besok("w43").is_empty(), "hanya di kota itu")
	buka({"beras": 5})
	for kerja: String in Data.KERJA: for i in 40:      # tidak menyuruh pemula mencari pedang legenda
		var id: String = l._dicari({"langganan": "", "kerja": kerja, "pilih": i * 251, "dana": 60})
		ok(Barang.dagang(id) and Barang.harga(id) <= 180 and Barang.tk(id) <= 5, "%s mencari %s" % [kerja, id])
	l.tutup()
	l.s.suasana["w73"] = ["ramai", sek.hari + 1]
	ok("lebih ramai" in l.besok("w73")[0], "besok ramai")

func uji_langganan() -> void:
	# melayani dengan baik: cerita maju, akrab, membawa kenalan
	var bertemu := {}
	for h in 60:
		if l.boleh_buka("w73").ok:
			buka({"beras": 60, "teh": 60, "herb": 60})
			while not l.habis():
				if l.antrean().is_empty():
					l.maju(3.0)
					continue
				var no: int = l.antrean()[0]
				l.layani(no)
				var t: Dictionary = l.tampak(no)
				if t.langganan != "":
					ok(t.cerita != "", "cerita langganan")
					bertemu[t.langganan] = bertemu.get(t.langganan, []) + [t.cerita]
				l.setuju()
			l.tutup()
		gs.inv = {}
		esok()
		sehat("langganan")
	ok(bertemu.has("nenek_bao") and bertemu.has("tabib_ren"), "datang sendiri dan lewat kenalan: %s" % [bertemu.keys()])
	var bao: Dictionary = l.kenal("nenek_bao")
	ok(bao.akrab >= 50 and bao.bantu == 1 and bao.bab == Data.LANGGANAN.nenek_bao.kabar.size(), "cerita selesai: %s" % bao)
	ok(Data.LANGGANAN.nenek_bao.kabar[3].t_bantu in bertemu.nenek_bao, "ingat pernah ditolong")
	ok(l.langganan().size() == l.s.kenal.size() and l.hitung("langganan") >= 2, "daftar langganan")
	print("  60 hari: %d langganan, nama dagang %d (%s)" % [l.s.kenal.size(), l.nama_dagang(), l.gelar()])

func uji_pesanan() -> void:
	esok()
	ok(l.KOTA.all(func(k: String) -> bool: return l.papan(k).size() >= 1), "papan awal terisi")
	for h in 200:
		esok()
		for k: String in l.KOTA:
			ok(l.papan(k).size() <= l.PAPAN, "papan terlalu penuh")
			for x: Dictionary in l.papan(k):
				var borong := 0      # memborong di kota yang sama dengan stok penuh selalu lebih mahal dari bayarannya
				if x.barang in p.barang(k):
					p.s.stok = {}; p.s.berita = []
					borong = p.harga_beli(k, x.barang, x.n)
					ok(borong > x.bayar, "pompa pesanan %s: beli %d, dibayar %d" % [x, borong, x.bayar])
				ok(x.sampai >= sek.hari and x.bayar >= x.n * p.umum(k, x.barang, false) * 0.5 and "{" not in x.teks and x.bayar <= p.kas_penuh(k) * 1.6, "pesanan wajar %s" % x)
	while l.papan("w73").is_empty(): esok()
	var x: Dictionary = l.papan("w73")[0]
	ok(not l.sanggupi(x.no).ok, "jaminan kurang")
	gs.stones = 10000
	ok(l.sanggupi(x.no).ok and gs.stones == 10000 - x.jaminan and not l.sanggupi(x.no).ok, "sanggupi")
	ok(not l.antar(x.no).ok, "barang belum ada")
	gs.add_item(x.barang, x.n)
	gs.peta = "w83"
	ok(not l.antar(x.no).ok, "harus di kotanya")
	gs.peta = "w73"
	ok(l.antar(x.no).ok and gs.stones == 10000 + x.bayar and gs.item_count(x.barang) == 0 and not l.antar(x.no).ok, "bayaran dan jaminan kembali")
	# lewat tenggat
	while l.papan("w73").size() < 2: esok()
	x = l.papan("w73")[0]
	l.s.nama.w73 = 30
	gs.stones = x.jaminan
	ok(l.sanggupi(x.no).ok, "sanggupi lagi")
	ok(not l.boleh_sanggupi(l.papan("w73")[-1].no).ok, "satu pesanan untuk penjaja")
	for i in 20: esok()
	ok(gs.stones == 0 and l.nama_dagang("w73") == 22 and l.sanggupan().is_empty(), "jaminan hangus")
	ok(sek.log_kabar.filter(func(k: Dictionary) -> bool: return "paling lambat besok" in k.t).size() == 1, "diingatkan sehari sebelumnya")
	# lewat karavan, juga barang yang tidak dijual di kota itu
	kas.masuk(5000, "hasil")
	sek.bangunan.e.karavan = 1.0
	l.s.pesanan = {"w73": [{"no": 900, "barang": "inti_besi", "n": 3, "bayar": 700, "jaminan": 70, "sampai": sek.hari + 9, "pemesan": "Uji", "teks": "", "ambil": false, "kas": false}]}
	kas.simpan_barang("inti_besi", 3)
	ok(not p.kirim_karavan("w73", {"inti_besi": 3}, []).ok, "belum disanggupi")
	ok(l.sanggupi(900, true).ok, "jaminan dari kas")
	var kira: Dictionary = p.perkiraan("w73", {"inti_besi": 3})
	ok(kira.hasil == 700 and kira.laku == 3 and l.papan("w73").size() == 1, "perkiraan menghitung pesanan: %s" % kira)
	var k0: int = kas.isi()
	ok(p.kirim_karavan("w73", {"inti_besi": 3}, []).ok, "karavan pesanan")
	p.s.karavan[0].murid = []
	seed(1)
	for i in kira.hari: esok()
	ok(p.karavan().is_empty() and (kas.isi() == k0 - kira.biaya + 770 or l.papan("w73").any(func(o: Dictionary) -> bool: return o.no == 900)), "karavan mengantar pesanan, atau dirampok")

func uji_buku() -> void:
	ok(l.ingat_harga("teh").is_empty(), "belum pernah melihat harga")
	gs.stones = 5000
	p.beli("w73", "teh", 5)
	var h: Array = l.ingat_harga("teh")
	ok(h.size() == 1 and h[0].kota == "w73" and h[0].kapan == "hari ini" and h[0].jual > 0, "harga dicatat: %s" % [h])
	esok(); gs.peta = "w83"; esok()
	ok(l.ingat_harga("teh").any(func(x: Dictionary) -> bool: return x.kota == "w83") and l.kapan(sek.hari - 1) == "kemarin" and l.kapan(sek.hari - 2) == "kemarin lusa", "harga kota lain")
	ok(not l.ingat_harga("teh").any(func(x: Dictionary) -> bool: return x.kota == "w45"), "kota jauh tidak bocor")
	sek.bangunan.e.kabar = 2.0
	for i in 40: esok()
	ok(l.s.buku.size() > 3 and not l.s.buku.has("w26"), "kabar Tea House hanya dari kota terjangkau: %s" % [l.s.buku.keys()])
	p.jual("w83", "teh", 5)
	ok(l.s.rugi.id == "teh" and l.s.rugi.laba < 0 and l.grafik().size() == 24 and l.grafik()[-1].uang > 0 and l.terlaris()[0].id == "teh", "rugi terbesar dan grafik: %s" % l.s.rugi)
	gs.peta = "w83"
	buka({"kayu": 50}, 0.7, true)
	habiskan()
	var r: Dictionary = l.tutup()
	ok(r.laba == r.uang and l.grafik()[-1].jalur.lapak == r.laba and p.hitung("untung") >= r.laba, "laba lapak masuk untung dagang")

func uji_saingan() -> void:
	l._saing_baru("w73", "ledger", "beras", 1)
	var g: Dictionary = l.saingan("w73")
	ok(g.nama != "" and g.harga > 0 and g.sindir != "" and g.target > 0, "saingan %s" % g)
	buka({"beras": 200}, 1.0)
	for i in 60: l.maju(1.0)
	for o: Dictionary in l.s.sesi.orang: if o.barang >= 0: ok(o.maks <= g.harga * o.n, "tidak ada yang membayar lebih dari harga saingan")
	l.s.sesi.uang = 0
	ok(l.tutup().saing == "kalah" and l.saingan("w73").dia == 1, "kalah satu hari")
	ok("0 lawan 1" in str(l.besok("w73")), "ringkasan menyebut lapak sebelah: %s" % [l.besok("w73")])
	l.s.saing.w73.sampai = sek.hari
	ok(not "masih buka" in str(l.besok("w73")), "yang pulang hari ini tidak disebut masih buka besok")
	l.s.saing.w73.sampai = sek.hari + 12
	for i in 3:
		esok()
		buka({"beras": 80, "teh": 80})
		l.s.sesi.merge({"uang": 99999, "laku": 1, "puas": 80}, true)
		l.tutup()
	ok(l.saingan("w73").is_empty() and l.hitung("saingan") == 1 and l.nama_dagang("w73") >= 15 and l.suasana("w73") == "ramai", "saingan pergi")
	# bab 15: Ledger memborong beras
	gs.quest = D.misi("perang_harga")
	esok()
	ok(l.saingan("w43").get("barang", "") == "beras" and l.saingan("w43").id == "ledger", "perang harga")
	gs.quest = 0

func uji_lelang() -> void:
	gs.peta = "w33"
	gs.stage = 45
	ok(not l.titip_lelang("w33", "sutra", 1, 1).ok, "penjaja belum diundang")
	l.s.nama.w33 = 100
	gs.add_item("lukisan", 2)
	gs.add_item("beras", 9)
	ok(not l.titip_lelang("w33", "beras", 9, 5).ok and not l.titip_lelang("w33", "lukisan", 2, 1 << 40).ok and not l.titip_lelang("w33", "lukisan", 3, 9).ok, "titipan buruk")
	ok(l.titip_lelang("w33", "lukisan", 2, 100).ok and gs.item_count("lukisan") == 0, "titip")
	gs.add_item("mutiara", 1)
	ok(l.titip_lelang("w33", "mutiara", 1, int(p.umum("w33", "mutiara"))).ok, "titip kedua")
	ok(not l.titip_lelang("w33", "mutiara", 1, 1).ok, "paling banyak dua")
	while l.lelang().is_empty() or l.lelang().kota != "w33": esok()
	ok(sek.hari % 7 == 0 and l.lelang().lot.size() == 5 and l.lelang().peserta.size() == 4 and l.s.titip.is_empty(), "lelang hari ketujuh")
	gs.stones = 1 << 30
	var uang: int = gs.stones
	var beli := 0
	while l.lelang().i >= 0:
		var v: Dictionary = l.lelang()
		var lot: Dictionary = v.lot[v.i]
		if lot.titipan:
			ok(not l.tawar_lelang(v.berikut).ok, "titipan sendiri tidak bisa ditawar")
			var r: Dictionary = l.lewat_lelang()
			if r.juara != "": uang += int(r.harga * l.POTONGAN)
			ok(r.usai and gs.stones == uang, "titipan %s" % r)
			continue
		ok(not l.tawar_lelang(v.berikut - 1).ok, "tawaran terlalu rendah")
		var r: Dictionary = l.tawar_lelang(v.berikut)
		for i in 60:
			if r.usai: break
			r = l.tawar_lelang(l.lelang().berikut)
		ok(r.usai and r.juara == "kita" and gs.item_count(lot.barang) >= lot.n, "menang lelang %s" % r)
		uang -= r.harga
		beli += 1
		ok(gs.stones == uang, "membayar tawaran sendiri")
	ok(beli == 3 and l.hitung("lelang") == 3 and not l.diam_lelang().ok, "tiga barang balai")
	# watak terbaca: yang panas naik saat disusul, yang menggertak cepat mundur
	var naik := 0
	for ulang in 60:
		l._lelang_baru("w33", sek.hari)
		for lot: Dictionary in l.s.lelang.lot:
			var nilai: float = p.umum("w33", lot.barang) * lot.n
			ok(lot.dasar >= 1 and lot.batas.values().all(func(b: int) -> bool: return b <= ceili(1.1 * nilai)), "batas penawar")
		while l.lelang().i >= 0:
			var lot: Dictionary = l._lot()
			var a: Dictionary = lot.batas.duplicate()
			while not lot.usai: l.tawar_lelang(l.lelang().berikut)
			for id: String in a: if lot.batas[id] > a[id]:
				naik += 1
				ok(Data.PELELANG[id].gaya == "panas", id + " terpancing")
	ok(naik > 0, "yang panas terpancing")
	# tidak ditonton: tetap selesai, dan penitip tetap dibayar atau barangnya kembali
	awal(45, "w33")
	l.s.nama.w33 = 100
	kas.simpan_barang("lukisan", 1)
	ok(l.titip_lelang("w33", "lukisan", 1, 50, true).ok, "titip dari gudang")
	for i in 8: esok()
	ok(kas.isi() > 50 or kas.gudang("lukisan") == 1, "titipan tidak hilang")

func uji_jaga() -> void:
	var m: RefCounted = sek.murid
	sek.bangunan.ada = [{"no": 7, "id": "pasar", "lv": 1, "rusak": 0.0, "sisa": 0}]
	sek.bangunan.e = {"gudang": 5000.0, "tempat": 10.0, "kios": 2.0, "pendatang": 24.0}
	var a: int = m.masukkan(m.buat({"watak": ["licik", "periang"], "umur": 20}))
	var b: int = m.masukkan(m.buat({"watak": ["malas", "pendiam"], "umur": 20}))
	ok(l.penjaga().is_empty() and l.atur_jaga(1, b).ok and l.atur_jaga(2, a).ok, "menugaskan penjaga")
	var j: Array = l.penjaga()
	ok(j.size() == 2 and j[0].no == b and j[1].no == a and j[0].laku < 1.0 and j[1].laku > 1.0, "penjaga %s" % [j])
	ok(l.atur_jaga(1, a).ok and l.penjaga()[0].no == a and l.penjaga()[1].no == b, "bertukar tempat")
	ok(not l.atur_jaga(3, a).ok and not l.atur_jaga(1, 999).ok, "kios atau murid salah")
	kas.simpan_barang("teh", 4000)
	p.atur_kios(1, "teh", 1500, 13)
	p.atur_kios(2, "teh", 1500, 13)
	var laku := [0, 0]
	for h in 120:
		esok()
		for i in 2: laku[i] += p.kios()[i].laku
		sehat("jaga")
	ok(laku[0] > laku[1] * 1.3, "watak penjaga terasa di laku: %s" % [laku])
	ok(l.s.jaga_kabar.size() > 0 and l.penjaga().any(func(x: Dictionary) -> bool: return x.kabar != ""), "kejadian di kios")
	# menggantikan murid di kios rumah: uang pendatang tidak dibelanjakan dua kali
	gs.peta = "w63"
	esok()
	var k0: int = kas.isi()
	var maks: int = l.jatah("w63")
	ok(maks > 0 and l.buka("w63", [{"id": "teh", "n": 300, "harga": 7, "gudang": true}], true).ok, "duduk di kios rumah")
	habiskan()
	var r: Dictionary = l.tutup()
	ok(r.uang > 0 and kas.isi() == k0 + r.uang and l.sisa_rumah() < 1.0, "uang kios rumah ke kas %s" % r)
	esok()
	ok(kas.isi() - k0 <= maks + 2 * 13 and l.sisa_rumah() == 1.0, "belanja pendatang %d melebihi %d" % [kas.isi() - k0, maks])
	sek.murid.usir(a)
	esok()
	ok(l.penjaga().size() == 1, "penjaga yang pergi dilepas")

## Kekekalan barang dan uang selama aksi acak di semua kota, bersama pasar.
func uji_acak() -> void:
	gs.stones = 5000
	kas.masuk(5000, "cerita")
	l.s.nama = {"w73": 100, "w33": 100}
	for h in 60:
		gs.peta = l.KOTA[acak.randi() % l.KOTA.size()]
		var isi: Array = p.barang(gs.peta)
		for i in 5: p.beli(gs.peta, isi[acak.randi() % isi.size()], acak.randi_range(1, 20), acak.randf() < 0.5)
		for x: Dictionary in l.papan(gs.peta):
			if acak.randf() < 0.5: l.sanggupi(x.no, acak.randf() < 0.5)
			else: l.antar(x.no, acak.randf() < 0.5)
		for ulang in 2:
			var dagangan := []
			for id: String in gs.inv.keys(): if Barang.dagang(id) and dagangan.size() < l.meja(): dagangan.append({"id": id, "n": gs.inv[id], "harga": acak.randi_range(1, l.harga_atas(gs.peta, id))})
			l.buka(gs.peta, dagangan, acak.randf() < 0.3)
			for i in 90:
				gerak_acak()
				ok(gs.stones >= 0 and kas.isi() >= 0 and gs.inv.values().all(func(n: int) -> bool: return n > 0), "uang atau tas negatif")
				sehat("acak")
			ok(l.s.belanja.get(gs.peta, 0) <= l.jatah(gs.peta) * 1.4, "belanja melebihi jatah")
			if acak.randf() < 0.9: l.tutup()
		if not l.lelang().is_empty() and l.lelang().kota == gs.peta:
			for i in 20:
				if acak.randf() < 0.5: l.tawar_lelang(l.lelang().berikut + acak.randi_range(0, 50))
				else: l.diam_lelang()
		esok()
	# membeli lalu mengecer di kota yang sama selalu rugi, berapa pun stoknya
	for k: String in l.KOTA:
		for id: String in p.barang(k):
			for st: int in [1, p.target(k, id), p.target(k, id) * 4]:
				p.s.stok = {k: {id: st}}
				ok(p.harga_beli(k, id) > p.eceran(k, id), "pompa eceran %s di %s stok %d" % [id, k, st])
				if D.ITEMS[id].buy > 0: ok(p.eceran(k, id) <= 0.9 * D.ITEMS[id].buy, "%s dari toko lama" % id)

func uji_laju() -> void:
	sek.bangunan.e.kabar = 5.0
	l.s.nama = {"w73": 700, "w33": 700, "w43": 700}
	var berat := 0
	var jumlah := 0
	for h in 60:
		sek.hari += 1
		var t0 := Time.get_ticks_usec()
		l.harian(sek.hari)
		var lama := Time.get_ticks_usec() - t0
		berat = maxi(berat, lama)
		jumlah += lama
	print("  hari lapak: rata-rata %.2f ms, terberat %.2f ms" % [jumlah / 60000.0, berat / 1000.0])
	ok(jumlah < 60 * 5000, "rata-rata hari lapak %.2f ms" % (jumlah / 60000.0))

# ---------- Bot ----------
## Pedagang tanpa batas modal yang berpindah kota sesuka hati. cara: tahu (melihat semua rahasia) | wajar (membaca isyarat seperti orang) | pertama (selalu menerima tawaran pertama) | penipu (tahu, dan selalu membual bila aman) | pas (harga pas)
var pokok := {}
func modal_termurah(id: String, kota: Array) -> Array:      # [harga satuan, sumber]
	var out := [float(D.ITEMS[id].buy) if D.ITEMS[id].buy > 0 else INF, "toko"]
	for k: String in kota:
		var n := maxi(1, p.target(k, id) / 6)
		var h: int = p.harga_beli(k, id, n)
		if h > 0 and float(h) / n < out[0]: out = [float(h) / n, k]
	return out
func bot(cara: String, tahap: int, hari: int) -> Dictionary:
	awal(tahap)
	pokok = {}
	gs.stones = 1 << 40
	if cara == "tahu": for k: String in l.KOTA: l.s.nama[k] = 600      # batas atas: nama dagang sudah di puncak sejak hari pertama
	var kota: Array = l.KOTA.filter(func(k: String) -> bool: return Wil.TK_LV[Wil.tingkat(k)] <= tahap + 6)
	var omzet := 0
	for h in hari:
		var murah := {}
		for id: String in Barang.LAMA.keys() + Barang.B.keys(): if Barang.dagang(id): murah[id] = modal_termurah(id, kota)
		var tujuan := kota.duplicate()
		tujuan.sort_custom(func(a: String, b: String) -> bool: return l.jatah(a) > l.jatah(b))
		for k: String in tujuan.slice(0, 2):
			gs.peta = k
			var dana: float = l.jatah(k) * 0.6
			var pilihan := []
			for id: String in murah:
				var u: float = p.eceran(k, id)
				var m: Array = murah[id]
				if m[0] < 0.75 * u: pilihan.append([(1.0 - m[0] / u) * minf(1.0, l._paling_banyak(id) * u / (dana / 7.0)) * minf(1.0, 2.0 * dana / 7.0 / u), id, m[1], u])
			pilihan.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
			var isi := []
			for x: Array in pilihan.slice(0, l.meja()):
				var butuh: int = clampi(int(dana / 3.0 / x[3]), 1, 80) - gs.item_count(x[1])
				if butuh > 0:
					if x[2] != "toko": butuh = mini(butuh, maxi(1, p.target(x[2], x[1]) / 6))
					if butuh > 0:
						var b0: int = gs.stones
						ok(gs.buy(x[1], butuh) if x[2] == "toko" else p.beli(x[2], x[1], butuh), "bot membeli")
						var punya: int = gs.item_count(x[1])
						pokok[x[1]] = (pokok.get(x[1], 0.0) * (punya - butuh) + b0 - gs.stones) / punya
				if gs.item_count(x[1]) > 0: isi.append({"id": x[1], "n": gs.item_count(x[1]), "harga": maxi(1, roundi(x[3] * (0.76 if cara == "pas" else 1.2)))})
			var u0: int = gs.stones
			if not l.buka(k, isi, cara == "pas").ok: continue
			while not l.habis():
				var a: Array = l.antrean()
				if a.is_empty():
					l.maju(2.0)
					continue
				if cara in ["tahu", "penipu"]: a.sort_custom(func(x: int, y: int) -> bool: return l.s.sesi.orang[x].maks > l.s.sesi.orang[y].maks)
				l.layani(a[0])
				if cara == "pertama": l.setuju()
				elif cara == "wajar": layani_wajar(a[0])
				else: layani_tahu(l, l.s.sesi.orang[a[0]], cara == "penipu")
			l.tutup()
			omzet += gs.stones - u0
			ok(omzet >= 0, "omzet")
		esok()
	sehat("bot " + cara)
	var sisa := 0.0
	for id: String in gs.inv: sisa += pokok.get(id, 0.0) * gs.inv[id]
	return {"laba": (gs.stones + sisa - (1 << 40)) / hari, "omzet": float(omzet) / hari, "nama": l.nama_dagang()}

static func layani_tahu(l: RefCounted, o: Dictionary, bohong: bool) -> void:
	var w: Dictionary = Data.WATAK[o.watak]
	if bohong and o.hidung >= w.bual + 20: l.bual()
	elif w.puji[0] > 0 and o.watak != "ahli": l.puji()
	while o.st == "bicara":
		if o.tawar >= o.minta:
			l.setuju()
			return
		var rela: int = mini(o.maks, o.tawar + ceili((o.maks - o.tawar) * w.langkah / 100.0))
		var h: int = clampi(int(o.minta * 0.97), o.tawar + 1, o.minta)
		if o.sabar <= 1 or o.tawar >= 0.97 * o.maks or h <= rela: h = clampi(mini(rela, int(o.minta * 0.975)), o.tawar + 1, o.minta)
		l.tawar(h)

## Hanya memakai yang terlihat di layar: gerak, badan, tawaran, dan harga papan.
func layani_wajar(no: int) -> void:
	for giliran in 12:
		var t: Dictionary = l.tampak(no)
		if t.st != "bicara": return
		var pita := range(5).filter(func(i: int) -> bool: return t.gerak in Data.GERAK[i])[0] as int
		var gelisah := range(3).filter(func(i: int) -> bool: return t.badan in Data.BADAN[i])[0] as int
		if t.tawar >= 0.94 * t.minta: l.setuju()
		elif gelisah == 2: l.setuju() if pita >= 2 or t.tawar >= 0.85 * t.minta else l.tawar(int(lerpf(t.tawar, t.minta, 0.25)) + 1)
		elif giliran == 0 and gelisah == 0: l.puji()
		elif pita >= 2: l.tawar(maxi(t.tawar + 1, int(t.minta * 0.92)))
		else: l.tawar(int(lerpf(t.tawar, t.minta, 0.6)) + 1)
	l.setuju()

func uji_bot() -> void:
	var hari := 60
	for tahap: int in BATAS:
		var r := {}
		var t0 := Time.get_ticks_msec()
		for cara: String in ["tahu", "wajar", "pertama", "pas"] + (["penipu"] if tahap in [27, 57] else []): r[cara] = bot(cara, tahap, hari if cara == "tahu" else 30)
		print("  tahap %d (%d ms):" % [tahap, Time.get_ticks_msec() - t0])
		for c: String in r: print("    %-8s laba %6.0f sehari, omzet %6.0f, nama %d" % [c, r[c].laba, r[c].omzet, r[c].nama])
		ok(r.tahu.laba <= 1.5 * BATAS[tahap], "tahap %d: bot yang tahu semuanya %.0f sehari" % [tahap, r.tahu.laba])
		ok(r.wajar.laba >= 0.25 * BATAS[tahap] or tahap > 57, "tahap %d: untung orang biasa cuma %.0f" % [tahap, r.wajar.laba])
		ok(r.pertama.laba >= 0.0, "tahap %d: menerima tawaran pertama rugi %.0f" % [tahap, r.pertama.laba])
		ok(r.wajar.laba > 1.2 * r.pertama.laba, "tahap %d: menawar harus terasa untungnya" % tahap)
		if r.has("penipu"): ok(r.penipu.laba < r.tahu.laba, "tahap %d: menipu terus tidak boleh lebih untung (%.0f)" % [tahap, r.penipu.laba])
