extends SceneTree
## Peristiwa: naskah sah (syarat, tokoh, barang, efek, panjang), tidak ada pilihan yang kalah mutlak atau menang mutlak, mesin antrean, rantai, simpan-muat, dan semedi.
## Memakai modul tiruan supaya hasilnya tidak bergantung pada modul lain; bila semua modul asli sudah lengkap, simulasi diulang dengan yang asli.
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const Faksi := preload("res://logic/sekte/data/faksi.gd")
const Bangunan := preload("res://logic/sekte/data/bangunan.gd")
const MISI := ["papan_nama", "seberang", "bibi_sun", "puncak_awan", "penyapu", "atap_pertama", "ranjang", "tiga_orang", "dapur_kosong", "dewmarket", "topeng", "lapak", "lelang", "kios_sendiri", "jual_pil",
	"tujuh", "nama_yang_lupa", "misi_pertama", "hilang_di_kabut", "bajak_lonceng", "papan_absen", "tagihan", "tangan_kosong", "malam_obor", "jembatan_willow", "papan_leluhur", "tetangga_baru", "undangan", "ke_zhaojing",
	"babak_awal", "final", "putri_gandum", "sekutu_pertama", "naik_kelas", "beranda", "bertanya_pada_hati", "rumah_tangga", "benih", "malam_demam", "lonceng_pagi", "lebih_kuat", "surat_istana", "rapat_tidur",
	"kafilah", "perang_harga", "lumbung_timur", "wasiat", "emas_dan_beras", "absen_kurang", "jejak_teratai", "kuil_tenggelam", "pengkhianat", "wuming", "bangku_ketujuh", "gelap_terang", "tiga_panji",
	"bertahan_dulu", "heshi_di_gerbang", "balik_menyerang", "matahari_terbenam", "papan_baru", "sesudah_perang", "utusan_bersih", "lingxiao"]
const TOKOH := ["gutao", "xiaoman", "heshi", "yuze", "qian7", "bibisun", "lian", "shuo", "fugui", "lingxiao", "jianwuchen", "huomei", "tieshan", "miaoyin", "leiyin", "liusan", "fengbaobao", "hebairong", "ou", "luheizi", "fangyu", "qiaoqiao", "baoshan", "wei"]
const BENDERA := ["sendiri", "ranu_gugur", "akhir_damai"]
const HITUNG := ["murid", "gugur", "kas", "prajurit", "menang", "bertahan", "wilayah", "menikah", "iman", "bertopeng"]
const EFEK := {"uang": TYPE_INT, "barang": TYPE_DICTIONARY, "orang": TYPE_DICTIONARY, "kasih": TYPE_INT, "nanti": TYPE_DICTIONARY, "nama": TYPE_INT, "hubungan": TYPE_DICTIONARY, "resah": TYPE_INT,
	"setia": TYPE_INT, "calon": TYPE_DICTIONARY, "ancam": TYPE_DICTIONARY, "prajurit": TYPE_INT, "iman": TYPE_INT, "buka_topeng": TYPE_BOOL, "beri": TYPE_DICTIONARY}
const Asal: Dictionary = preload("res://logic/sekte/data/nama_murid.gd").ASAL
const HARGA := preload("res://logic/sekte/data/barang.gd")
## Modul tiruan: hanya yang dipakai peristiwa.
const TIRUAN := {
	"kas": "var n := 100000000\nvar g := {}\nfunc isi() -> int: return n\nfunc masuk(x, _s) -> void: n += x\nfunc bayar(x, _s) -> bool:\n\tif x > n: return false\n\tn -= x\n\treturn true\nfunc gudang(i) -> int: return g.get(i, 0)\nfunc terap(k, v) -> bool:\n\tif k != \"gudang\": return false\n\tfor i in v: g[i] = gudang(i) + v[i]\n\treturn true\nfunc bayar_bahan(b, _s) -> bool:\n\tfor i in b:\n\t\tif gudang(i) < b[i]: return false\n\tfor i in b: g[i] = gudang(i) - b[i]\n\treturn true\nfunc hitung(a: String) -> int: return mini(n, 1 << 60) if a == \"kas\" else -1",
	"murid": "var l := []\nvar efek := {}\nfunc semua() -> Array: return l\nfunc satu(no) -> Dictionary:\n\tfor m in l: if m.no == no: return m\n\treturn {}\nfunc pergi(no) -> void: l = l.filter(func(m): return m.no != no)\nfunc hitung(a: String) -> int: return 99 if a in [\"murid\", \"gugur\"] else -1\nfunc tambah_jasa(no, n) -> void: satu(no).jasa += n\nfunc tulis(no, t) -> void: satu(no).riwayat.append(t)\nfunc lukai(no, n) -> void: satu(no).luka = maxi(satu(no).luka, n)\nfunc terap(k, v) -> bool:\n\tif not k in [\"setia\", \"calon\"]: return false\n\tefek[k] = v\n\treturn true",
	"keluarga": "var l := []\nvar nikah := 1\nfunc anak() -> Array: return l\nfunc hitung(a: String) -> int: return nikah if a == \"menikah\" else -1",
	"faksi": "const F := preload(\"res://logic/sekte/data/faksi.gd\")\nfunc daftar() -> Array: return F.F.keys()\nfunc info(i) -> Dictionary: return F.F[i]\nfunc status(_i) -> String: return \"netral\"\nfunc terap(k, _v) -> bool: return k == \"hubungan\"",
	"perang": "func hitung(a: String) -> int: return 999 if a in [\"prajurit\", \"menang\", \"bertahan\"] else -1\nfunc terap(k, _v) -> bool: return k in [\"prajurit\", \"ancam\"]",
	"samar": "var pakai := true\nfunc topeng() -> Dictionary: return {\"id\": \"petani\"} if pakai else {}\nfunc terap(k, _v) -> bool:\n\tif k == \"buka_topeng\": pakai = false\n\treturn k in [\"nama\", \"buka_topeng\"]",
	"dewa": "func anugerah() -> Dictionary: return {\"serang\": 0.0, \"darah\": 0.0, \"qi\": 0.0}\nfunc hitung(a: String) -> int: return 999 if a == \"iman\" else -1\nfunc terap(k, _v) -> bool: return k == \"iman\"",
	"wilayah": "func hitung(a: String) -> int: return 9 if a == \"wilayah\" else -1\nfunc terap(k, _v) -> bool: return k == \"resah\"",
	"bangunan": "func hitung(a: String) -> int: return 9 if a.begins_with(\"bangunan:\") else -1",
}

var gagal := 0
var GS: Node
var Sekte: Node
var D: Variant
var P: Dictionary
var E: RefCounted
func _init() -> void: _jalan.call_deferred()
func cek(ok: bool, t: String) -> void:
	if not ok:
		gagal += 1
		print("GAGAL ", t)

func _jalan() -> void:
	await process_frame
	GS = root.get_node("GS")
	Sekte = root.get_node("Sekte")
	D = load("res://logic/data.gd")
	Sekte.set_process(false)
	GS.save_path = "user://save_uji_peristiwa.json"
	for n: String in Sekte.URUTAN:      # modul lain yang sedang rusak tidak boleh menghalangi uji naskah
		if Sekte.get(n) == null:
			var c: GDScript = load("res://logic/sekte/%s.gd" % n)
			if c == null or not c.can_instantiate():
				print("modul %s gagal dimuat, memakai yang kosong" % n)
				c = load("res://logic/sekte/modul.gd")
			Sekte.set(n, c.new())
	GS.new_game("api", 11)
	E = Sekte.peristiwa
	P = E.P
	_naskah()
	var asli := {}
	for n: String in TIRUAN: asli[n] = Sekte.get(n)
	_tiruan()
	for m: String in MISI: if D.misi(m) < 0: D.QUESTS.append({"id": m, "type": "talk", "npc": "", "goal": 1, "what": "", "peta": "embun", "lapor": "embun", "say": {}, "done": [], "reward": {}, "title": "", "desc": "", "bab": 1})      # bab yang belum ditulis
	_terjangkau()
	_olahan()
	_mesin()
	_simulasi("tiruan", 600)
	var perlu := {"kas": ["isi", "masuk", "bayar", "gudang", "terap", "bayar_bahan"], "murid": ["semua", "satu", "pergi", "terap", "lukai", "tulis", "tambah_jasa", "buat", "masukkan"], "keluarga": ["anak"],
		"faksi": ["daftar", "info", "status", "terap"], "samar": ["topeng", "terap"], "wilayah": ["terap"], "perang": ["terap"], "dewa": ["terap"], "bangunan": ["efek"]}
	for n: String in perlu:
		var kurang: Array = perlu[n].filter(func(f: String) -> bool: return not asli[n].has_method(f))
		if kurang.is_empty(): Sekte.set(n, asli[n])
		else: print("modul %s belum punya %s, tetap memakai tiruan" % [n, ", ".join(kurang)])
	GS.pasangan = ""
	Sekte.kas.masuk(2000000, "cerita")
	for id: String in ["beras", "kayu", "teh", "ore", "garam"]: Sekte.kas.terap("gudang", {id: 200})
	for i in 12: Sekte.murid.masukkan(Sekte.murid.buat({"lahir": -600}))
	_simulasi("modul asli", 200)
	for n: String in perlu: for x: String in Sekte.get(n).periksa(): cek(false, "%s sesudah simulasi: %s" % [n, x])
	for f in ["", ".bak", ".tmp"]: if FileAccess.file_exists(GS.save_path + f): DirAccess.remove_absolute(ProjectSettings.globalize_path(GS.save_path + f))
	print("%d kejadian, %d rantai" % [P.size(), P.values().filter(func(e: Dictionary) -> bool: return e.get("bobot", 1) == 0).size()])
	print("GAGAL %d" % gagal if gagal else "LULUS")
	quit(mini(gagal, 1))

# ---------- naskah ----------
func _naskah() -> void:
	var jumlah := 0
	for t in E.TEMA: jumlah += t.P.size()
	cek(jumlah == P.size(), "id kembar antar berkas")
	cek(P.size() >= 70, "kurang dari 70 kejadian")
	var dituju := {}
	for id: String in P:
		var e: Dictionary = P[id]
		for k: String in e: cek(k in ["judul", "jika", "bobot", "jeda", "sekali", "di", "siapa", "genting", "orang", "anak", "isi"], "%s: kunci %s" % [id, k])
		cek(e.get("di", "") in ["", "rumah", "kota", "daerah", "jalan"], id + ": di")
		cek(e.get("judul", "").length() in range(4, 45), id + ": judul")
		cek(e.get("sekali", false) or e.get("jeda", 48) >= 30, id + ": jeda terlalu pendek")
		for a: String in e.get("anak", []): cek(a in ["bayi", "kecil", "remaja", "dewasa"], id + ": umur anak")
		if e.get("bobot", 1) > 0: cek(e.has("jika") or e.has("anak"), id + ": tanpa syarat")
		_syarat(id, e.get("jika", ""))
		_tokoh(id, e.get("siapa", ""))
		var teks := str(e)
		cek(not "{murid}" in teks or e.get("orang", false), id + ": {murid} tanpa orang")
		cek(not "\"orang\": {" in teks or e.get("orang", false), id + ": efek orang tanpa orang")
		cek(not "{anak}" in teks and not "\"kasih\"" in teks or e.has("anak"), id + ": {anak} tanpa anak")
		cek(not "@pasangan" in teks and not "{pasangan}" in teks or "sekte:menikah:1" in e.get("jika", "") or e.get("bobot", 1) == 0, id + ": pasangan tanpa syarat menikah")
		cek(_pilihan(e.isi).size() >= 1, id + ": tidak ada pilihan")
		_baris(id, e.isi)
		for n: String in _nanti(e.isi): dituju[n] = id
	for id: String in dituju: cek(P.has(id) and P[id].get("bobot", 1) == 0, "rantai ke %s dari %s" % [id, dituju[id]])
	for id: String in P: if P[id].get("bobot", 1) == 0: cek(dituju.has(id), id + ": tidak pernah dituju")

func _syarat(di: String, s: String) -> void:
	if s == "": return
	for b: String in s.replace("|", "&").split("&"):
		var p := b.strip_edges().trim_prefix("!").split(":")
		match p[0]:
			"misi", "sesudah", "sebelum": cek(p.size() == 2 and (D.misi(p[1]) >= 0 or p[1] in MISI and D.misi("tangga") < 0), "%s: misi %s" % [di, p[-1]])
			"stage": cek(p[1].is_valid_int(), di + ": stage")
			"sekte":
				cek(p[-1].is_valid_int(), "%s: syarat %s" % [di, b])
				if p.size() == 3: cek(p[1] in HITUNG, "%s: hitungan %s" % [di, p[1]])
				else:
					match p[1]:
						"bangunan": cek(Bangunan.B.has(p[2]) and int(p[3]) <= Bangunan.B[p[2]][3], "%s: bangunan %s" % [di, p[2]])
						"tokoh": cek(p[2] in TOKOH, "%s: tokoh %s" % [di, p[2]])
						"tetangga": cek(Faksi.F.has(p[2]), "%s: faksi %s" % [di, p[2]])
						"punya": cek(D.ITEMS.has(p[2]), "%s: barang %s" % [di, p[2]])
						"peristiwa": cek(P.has(p[2]), "%s: peristiwa %s" % [di, p[2]])
						_: cek(false, "%s: hitungan %s" % [di, b])
			_: cek(p.size() == 1 and p[0] in BENDERA, "%s: syarat %s" % [di, b])

func _tokoh(di: String, w: String) -> void: cek(w in ["", "kau", "@pasangan"] or D.NPCS.has(w) or w in TOKOH, "%s: tokoh %s" % [di, w])

func _teks(di: String, t: String, maks: int) -> void:
	cek(t.length() <= maks, "%s: %d huruf: %s" % [di, t.length(), t.left(60)])
	cek(not "\u2014" in t and not "\u2013" in t, di + ": tanda pisah panjang")
	var r := RegEx.create_from_string("(?i)\\b(kau(?!s\\b)\\w*|gue|lo|anjir|wkwk)\\b")
	var m := r.search(t)
	cek(m == null, "%s: kata '%s'" % [di, m.get_string() if m else ""])

func _baris(di: String, l: Array) -> void:
	for b: Variant in l:
		if b is String:
			_teks(di, b, 300)
			continue
		for k: String in b:
			if EFEK.has(k):
				cek(typeof(b[k]) == EFEK[k], "%s: jenis %s" % [di, k])
				if b[k] is int: cek(b[k] != 0, "%s: %s nol" % [di, k])
			else: cek(k in ["w", "t", "r", "jika", "isi", "lain", "pilih", "acak", "gambar"], "%s: kunci baris %s" % [di, k])
		if b.has("gambar"): cek(ResourceLoader.exists("res://art/%s.png" % b.gambar), "%s: gambar %s" % [di, b.gambar])
		_tokoh(di, b.get("w", ""))
		cek(b.get("r", "biasa") in ["biasa", "senyum", "sedih", "marah", "kaget"], di + ": raut")
		_syarat(di, b.get("jika", ""))
		for k in ["barang", "beri"]: for i: String in b.get(k, {}): cek(D.ITEMS.has(i) and b[k][i] is int and b[k][i] != 0 and (k == "barang" or b[k][i] > 0), "%s: %s %s" % [di, k, i])
		for i: String in b.get("barang", {}): cek(HARGA.dagang(i), "%s: barang %s tidak masuk gudang" % [di, i])
		for f: String in b.get("hubungan", {}): cek(Faksi.F.has(f), "%s: faksi %s" % [di, f])
		for k: String in b.get("orang", {}): cek(k in ["setia", "luka", "bakat", "jasa", "riwayat", "pergi"], "%s: orang.%s" % [di, k])
		if b.has("calon"): cek(b.calon.akar in ["api", "es", "petir", "angin", "tanah"] and b.calon.bakat in range(1, 101) and b.calon.jk in ["l", "p"] and b.calon.nama != "" and b.calon.umur in range(18, 70) and Asal.has(b.calon.asal) and b.calon.riwayat is Array, di + ": calon")
		if b.has("t"): _teks(di, b.t, 300)
		for k in ["isi", "lain"]: _baris(di, b.get(k, []))
		if b.has("acak"): for a: Array in b.acak: cek(a[0] is int and a[0] > 0, di + ": bobot acak"); _baris(di, a[1])
		if not b.has("pilih"): continue
		cek(b.pilih.size() in range(2, 5), di + ": jumlah pilihan")
		cek(b.pilih.any(func(o: Dictionary) -> bool: return not o.has("jika") and not _bayar(o)), di + ": semua pilihan berbiaya, bisa buntu")
		for o: Dictionary in b.pilih:
			_teks(di, o.t, 90)
			cek(not o.get("isi", []).is_empty(), di + ": pilihan tanpa balasan")
			_baris(di, [o])
			for x: Dictionary in b.pilih: if x != o: cek(not _kalah(o, x), "%s: '%s' kalah mutlak dari '%s'" % [di, o.t, x.t])

func _bayar(o: Dictionary) -> bool: return o.get("uang", 0) < 0 or o.get("prajurit", 0) < 0 or o.get("barang", {}).values().any(func(n: int) -> bool: return n < 0)

## a kalah mutlak: di semua ukuran b sama atau lebih baik, dan ada yang lebih. Rantai dan undian tidak dibandingkan.
func _kalah(a: Dictionary, b: Dictionary) -> bool:
	if "\"nanti\"" in str(a) or "\"acak\"" in str(a) or "\"nanti\"" in str(b) or "\"acak\"" in str(b): return false
	var x := _nilai(a)
	var y := _nilai(b)
	var lebih := false
	for k: String in x.merged(y):
		if x.get(k, 0.0) > y.get(k, 0.0): return false
		if y.get(k, 0.0) > x.get(k, 0.0): lebih = true
	return lebih

func _nilai(o: Dictionary) -> Dictionary:
	var v := {}
	for b: Variant in [o] + o.get("isi", []):
		if b is String: continue
		v.uang = v.get("uang", 0.0) + b.get("uang", 0)
		for i: String in b.get("barang", {}): v.uang += HARGA.harga(i) * b.barang[i]
		for i: String in b.get("beri", {}): v.uang += HARGA.harga(i) * b.beri[i]
		for k in ["nama", "setia", "prajurit", "iman", "kasih"]: v[k] = v.get(k, 0.0) + b.get(k, 0)
		v.resah = v.get("resah", 0.0) - b.get("resah", 0)
		for f: String in b.get("hubungan", {}): v["h_" + f] = v.get("h_" + f, 0.0) + b.hubungan[f]
		var m: Dictionary = b.get("orang", {})
		for k in ["setia", "bakat", "jasa"]: v["o_" + k] = v.get("o_" + k, 0.0) + m.get(k, 0)
		v.luka = v.get("luka", 0.0) - m.get("luka", 0) - (99 if m.has("pergi") else 0)
		v.calon = v.get("calon", 0.0) + b.get("calon", {}).get("bakat", 0)
	return v

func _pilihan(l: Array) -> Array:
	var out := []
	for b: Variant in l:
		if b is String: continue
		out.append_array(b.get("pilih", []))
		for k in ["isi", "lain"]: out.append_array(_pilihan(b.get(k, [])))
		for a: Array in b.get("acak", []): out.append_array(_pilihan(a[1]))
	return out
func _nanti(l: Array) -> Array:
	var out := []
	for b: Variant in l:
		if b is String: continue
		out.append_array(b.get("nanti", {}).keys())
		for k in ["isi", "lain", "pilih"]: out.append_array(_nanti(b.get(k, [])))
		for a: Array in b.get("acak", []): out.append_array(_nanti(a[1]))
	return out

# ---------- mesin ----------
func _tiruan() -> void:
	for n: String in TIRUAN:
		var g := GDScript.new()
		g.source_code = "extends \"res://logic/sekte/modul.gd\"\n" + TIRUAN[n]
		cek(g.reload() == OK, "tiruan " + n)
		Sekte.set(n, g.new())
	for i in 12: Sekte.murid.l.append(_orang(i))
	Sekte.keluarga.l = [{"no": 1, "nama": "Xiao Mi", "tahap_umur": "kecil", "kasih": 50}, {"no": 2, "nama": "Da Lang", "tahap_umur": "remaja", "kasih": 50}]
	for id: String in D.ITEMS: Sekte.kas.g[id] = 100000
	GS.pasangan = "kirana"
	Sekte.berdiri = true
	GS.bendera.benua = true

func _sembuh() -> void: for m: Dictionary in Sekte.murid.semua(): m.luka = maxi(0, m.luka - 1)

func _orang(i: int) -> Dictionary:
	return {"no": i, "nama": "Murid %d" % i, "tokoh": ["xiaoman", "heshi", "yuze", "qian7", "fangyu", "qiaoqiao"][i] if i < 6 else "", "asal": "", "luka": 0, "tugas": "", "lahir": -9999, "setia": 50, "bakat": 40, "jasa": 0, "riwayat": []}

## Dengan sekte yang serba cukup, tiap kejadian harus bisa muncul di suatu titik cerita.
func _terjangkau() -> void:
	GS.bendera.merge({"ranu_gugur": true, "akhir_damai": true, "sendiri": true}, true)
	var sisa := {}
	for id: String in P: if P[id].get("bobot", 1) > 0: sisa[id] = true
	for q in range(D.QUESTS.size(), -1, -1):
		GS.quest = q
		for n in 4:
			Sekte.keluarga.nikah = n % 2
			Sekte.samar.pakai = n < 2
			for id: String in sisa.keys(): if E._boleh(id): sisa.erase(id)
	cek(sisa.is_empty(), "syarat tidak pernah terpenuhi: " + ", ".join(sisa.keys()))
	GS.quest = D.QUESTS.size()

## Setiap kejadian, setiap pilihan, tiga ukuran sekte: naskah jadi bersih dan efeknya diterima.
func _olahan() -> void:
	for tahap: int in [24, 45, 84]:
		GS.stage = tahap
		for id: String in P:
			E.baru()
			E.paksa(id)
			var a: Dictionary = E.ambil()
			cek(a.get("id", "") == id and a.judul != "" and str(E.ambil()) == str(a), id + ": ambil ulang harus sama")
			_bersih(id, a.isi)
			for i in 4:
				E.s.jalan = E.s.jalan if not E.s.jalan.is_empty() else {}
				if i > 0:
					E.baru()
					E.paksa(id)
					a = E.ambil()
				_mainkan(a.isi, i)
				cek(E.s.jalan.is_empty() and E.hitung("peristiwa:" + id) == 1, id + ": tidak tercatat selesai")
			for x in 3: _sembuh()
			while Sekte.murid.l.size() < 12: Sekte.murid.l.append(_orang(100 + Sekte.murid.l.size() + randi() % 100000))
	cek(E.uang(100) == 20000, "uang tahap 84: %d" % E.uang(100))
	GS.stage = 24
	cek(E.uang(100) == 100 and E.banyak(25) == 25, "ukuran awal harus apa adanya")
	cek(Sekte.kas.g.values().min() >= 0, "gudang minus")

func _bersih(id: String, l: Array) -> void:
	for b: Dictionary in l:
		if b.has("t"):
			cek(not "{" in b.t and not "seorang murid" in b.t.left(13), "%s: isian tertinggal: %s" % [id, b.t.left(70)])
			cek(b.has("w") and not b.w.begins_with("@"), id + ": tanpa penutur")
		for k: String in E.SEKTE: cek(not b.has(k), "%s: %s belum dibungkus" % [id, k])
		for k in ["isi", "lain"]: _bersih(id, b.get(k, []))
		for o: Dictionary in b.get("pilih", []):
			cek(o.sekte.usai == id, id + ": pilihan tanpa usai")
			_syarat_olah(id, o)
			_bersih(id, o.isi)

func _syarat_olah(id: String, o: Dictionary) -> void:
	if o.sekte.get("uang", 0) < 0: cek("sekte:kas:%d" % -o.sekte.uang in o.jika and "spirit stone)" in o.t.replace(",", ")"), id + ": harga tidak jadi syarat")

func _mainkan(l: Array, n: int) -> void:
	for b: Dictionary in l:
		if b.has("jika") and b.has("isi"): _mainkan(b.isi if GS.syarat(b.jika) else b.get("lain", []), n)
		elif b.has("pilih"):
			var bisa: Array = b.pilih.filter(func(o: Dictionary) -> bool: return GS.syarat(o.get("jika", "")))
			cek(not bisa.is_empty(), "adegan buntu")
			if bisa.is_empty(): continue
			var o: Dictionary = bisa[n % bisa.size()]
			var kas: int = Sekte.kas.isi()
			GS.terap(o)
			if o.sekte.has("uang"): cek(Sekte.kas.isi() == kas + o.sekte.uang, "%s: kas tidak bergeser %d" % [o.t, o.sekte.uang])
			_mainkan(o.isi, n)
		else: GS.terap(b)

func _mesin() -> void:
	E.baru()
	Sekte.hari = 100
	GS.peta = "w63"
	# rantai: orang yang sama kembali, dan putus bila orangnya sudah tiada
	E.paksa("murid_mencuri")
	var a: Dictionary = E.ambil()
	var no: int = E.s.kini.no
	GS.terap(a.isi[-2].pilih[0])
	cek(E.s.nanti.murid_pulang.no == no and E.s.nanti.murid_pulang.hari == 111, "rantai mengingat orangnya")
	var muatan: Dictionary = Sekte.bulat(JSON.parse_string(JSON.stringify(E.s)))
	E.muat(muatan)
	Sekte.hari = 110; E.harian(110)
	cek(E.s.nanti.has("murid_pulang"), "rantai datang terlalu cepat")
	E.s.antre.clear()
	Sekte.hari = 111; E.harian(111)
	cek(E.antre().size() == 1 and E.antre()[0].id == "murid_pulang" and E.antre()[0].no == no, "rantai datang pada harinya")
	cek(Sekte.murid.satu(no).nama in str(E.ambil().isi), "nama murid yang sama")
	E.baru()
	E.s.nanti["murid_pulang"] = {"hari": 111, "no": 987654, "anak": -1}
	E.harian(111)
	cek(E.antre().is_empty() and E.s.nanti.is_empty(), "rantai putus bila orangnya tiada")
	# belum dijawab = muncul lagi, juga sesudah dimuat; sesudah dijawab tidak ada yang kedua di hari yang sama
	E.paksa("lomba_mi")
	a = E.ambil()
	E.muat(Sekte.bulat(JSON.parse_string(JSON.stringify(E.s))))
	cek(str(E.ambil().isi) == str(a.isi), "muat ulang tidak mengubah undian")
	E.terap("usai", "lomba_mi")
	E._masuk("sapu_gutao", false)
	cek(E.ambil().is_empty(), "satu kejadian sehari")
	Sekte.hari += 1
	GS.quest = D.QUESTS.size()
	GS.peta = "w73"
	cek(E.ambil().is_empty(), "kejadian rumah tidak muncul di kota")
	GS.peta = "w63"
	cek(E.ambil().get("id", "") == "sapu_gutao", "kejadian rumah muncul di rumah")
	# melepas topeng di dalam kejadian sungguh melepasnya
	E.baru()
	Sekte.samar.pakai = true
	E.paksa("warung_sombong")
	GS.terap(E.ambil().isi[-2].pilih[2])
	cek(Sekte.samar.topeng().is_empty() and not E._boleh("warung_sombong") and E._boleh("gerbang_kota"), "topeng terlepas lewat pilihan")
	# barang di luar kemampuan: pilihannya terkunci
	E.baru()
	var simpan: int = Sekte.kas.n
	Sekte.kas.n = 0
	E.paksa("surat_wenyu")
	var pilih: Array = E.ambil().isi[-2].pilih
	cek(not GS.syarat(pilih[0].jika) and GS.syarat(pilih[2].get("jika", "")), "kas kosong mengunci pilihan mahal")
	E.terap("uang", -500)
	cek(Sekte.kas.isi() == 0, "kas tidak pernah minus")
	Sekte.kas.n = simpan
	# semedi: yang ringan beres sendiri tanpa biaya, yang genting membangunkan
	E.baru()
	Sekte._semedi = true
	E._masuk("surat_wenyu", false)
	cek(E.antre().is_empty() and E.hitung("peristiwa:surat_wenyu") == 1 and Sekte.kas.isi() == simpan and Sekte._henti == "", "semedi: yang ringan memilih yang aman")
	# yang cuma sekali dan akhir rantai tidak boleh habis tanpa dilihat pemain
	E.baru()
	E.s.nanti["tambang_kabar"] = {"hari": Sekte.hari, "no": -1, "anak": -1}
	E.harian(Sekte.hari)
	cek(E.antre().size() == 1 and E.antre()[0].id == "tambang_kabar", "semedi: akhir rantai menunggu pemain")
	E.baru()
	var awal: int = Sekte.hari
	for i in 60:
		Sekte.hari = awal + i
		E.s.antre.clear()
		E.harian(Sekte.hari)
	cek(not E.s.sudah.is_empty() and E.s.sudah.keys().all(func(id: String) -> bool: return not P[id].get("sekali", false)), "semedi: kejadian sekali disimpan")
	Sekte.hari = awal
	E.baru()
	Sekte._henti = ""
	E._masuk("desertir", false)
	cek(E.antre().size() == 1 and Sekte._henti != "", "semedi: yang genting membangunkan")
	Sekte._semedi = false
	Sekte._henti = ""

func _simulasi(nama: String, lama: int) -> void:
	E.baru()
	Sekte.berdiri = true
	GS.bendera.merge({"benua": true, "tamat": true, "ranu_gugur": true, "akhir_damai": true}, true)
	GS.stage = 45
	var r := RandomNumberGenerator.new()
	r.seed = 5
	var terakhir := {}
	var tampil := 0
	var berat := 0
	var kas: int = Sekte.kas.isi()
	for i in lama:
		GS.quest = mini(D.QUESTS.size(), D.misi("naik_kelas") + i / 6)
		if i % 7 == 0: GS.peta = ["w63", "w63", "w73", "w82", "w63"][r.randi() % 5]
		Sekte.hari = 1000 + i
		_sembuh()
		var t := Time.get_ticks_usec()
		E.harian(Sekte.hari)
		berat = maxi(berat, Time.get_ticks_usec() - t)
		for x: String in E.periksa(): cek(false, "%s hari %d: %s" % [nama, i, x])
		var a: Dictionary = E.ambil()
		if a.is_empty(): continue
		tampil += 1
		var e: Dictionary = P[a.id]
		if terakhir.has(a.id) and e.get("bobot", 1) > 0: cek(not e.get("sekali", false) and Sekte.hari - terakhir[a.id] >= e.get("jeda", 48), "%s: %s terulang terlalu cepat" % [nama, a.id])
		terakhir[a.id] = Sekte.hari
		_mainkan(a.isi, r.randi() % 4)
		cek(E.ambil().is_empty(), nama + ": dua kejadian sehari")
	cek(tampil > lama * 0.15 and tampil < lama * 0.7, "%s: %d kejadian dalam %d hari" % [nama, tampil, lama])
	print("%s: %d hari, %d kejadian (%d jenis), hari terberat %.2f ms, kas %+d per hari (satuan 100 = %d)" % [nama, lama, tampil, terakhir.size(), berat / 1000.0, (Sekte.kas.isi() - kas) / lama, E.uang(100)])
