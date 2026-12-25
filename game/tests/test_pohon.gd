extends SceneTree
## Pohon jurus: seluruh data (kosakata, sambungan, teks cocok angka) dan mesinnya (poin, grup, batas, pemicu, simpan).
## ./run.sh headless -s res://tests/test_pohon.gd [-- --cabang=api,golok]
var P: GDScript      # bukan preload: skripnya memakai autoload
const STATUS := ["terbakar", "beku", "pusing", "basah", "racun", "luka", "rapuh", "lamban", "takut", "tanda", "bungkam"]
const ANGKA := ["serang", "darah", "qi", "tahan", "laju", "krit", "krit_daya", "pulih_darah", "pulih_qi", "serap", "jeda", "ongkos", "hindar_jeda", "hindar_jauh", "lari", "terbang_ongkos", "xp", "untung_jatuhan",
	"murid_daya", "pendamping_daya", "semedi", "ke_bos", "ke_banyak", "ke_sendiri", "ke_penuh", "ke_sekarat", "dari_belakang"]
const BENTUK := ["jumlah", "tembus", "pantul", "pecah", "kejar", "luas", "lama", "ulang", "jejak", "tarik", "dorong", "isi", "status", "ubah"]
const SAAT := ["kena", "krit", "bunuh", "tebas3", "rapal", "hindar", "hindar_tepat", "luka", "sekarat", "pecah_beku", "tangkis", "detik", "mulai", "bos_mulai", "semedi_usai", "murid_tumbang", "naik_tahap", "pil"]
const JIKA := ["target:bos", "target:sekarat", "aku:sekarat", "aku:penuh", "aku:terbang", "aku:diam", "aku:basah", "hujan", "malam", "siang", "badai", "di_air", "sendiri"]
const AKSI := {"ledak": ["daya", "r", "unsur"], "peluru": ["jenis", "jumlah", "daya", "kejar"], "petir": ["daya", "r", "loncat"], "medan": ["unsur", "r", "lama", "daya"], "status": ["nama", "lama"], "sebar": ["status", "r"],
	"pulih": ["darah", "qi"], "perisai": ["bagian", "lama"], "tumpuk": ["nama", "maks", "lama"], "habiskan": ["nama", "maka"], "kuat": ["kunci", "nilai", "lama"], "kebal": ["lama"], "kurangi_jeda": ["jurus", "detik"],
	"rapal": ["jurus", "daya"], "tarik": ["r", "daya"], "dorong": ["r", "daya"], "bayangan": ["jumlah", "lama", "daya"], "panggil": ["jenis", "lama", "daya"], "teleport": ["ke"], "lompat_waktu": ["r", "lama"], "eksekusi": ["batas"],
	"kutuk": ["nama", "lama"], "tukar": ["darah", "qi"], "pantulkan": ["bagian", "lama"], "jatuhkan": ["uang"], "ulang_tebas": ["daya"]}
const BOLEH_KOSONG := ["kejar", "maks", "lama", "darah", "qi", "loncat", "jumlah", "unsur", "maka"]      # sisanya wajib ada

class Pelaksana:
	var log := []
	var dao: Object
	func lakukan(aksi: String, _p: Dictionary, k: Dictionary) -> void:
		log.append([aksi, k.tingkat])
		if aksi == "ledak": dao.picu("kena", k)      # ledakan mengenai musuh lagi: rantai

var gagal := 0
var GS: Node
var data: Dictionary
var jurus := []
var tumpukan := {}
var bebas := {"panggil": {}, "peluru": {}, "kutuk": {}}

func _initialize() -> void: _jalan.call_deferred()

func cek(ok: bool, teks: String) -> void:
	if ok: return
	gagal += 1
	print("GAGAL ", teks)

func _jalan() -> void:
	await process_frame
	GS = root.get_node("GS")
	GS.save_path = "user://uji_mesin.json"
	GS.new_game("api", 1)
	GS.playing = false
	P = load("res://logic/jurus/pohon.gd")
	var dao: Object = P.new()
	data = dao.simpul()
	jurus = ["api", "es", "petir", "angin", "tanah"]
	for c: String in P.LINGKAR: for x: String in (["a", "b", "c"] if c in P.UNSUR else ["a", "b"] if c in P.SENJATA else ["a"]): jurus.append(c + "_" + x)
	var hanya: Array = P.LINGKAR + ["gabungan"]
	for a in OS.get_cmdline_user_args(): if a.begins_with("--cabang="): hanya = Array(a.substr(9).split(","))
	for id: String in data: for t: String in _nama_tumpuk(data[id].e): tumpukan[t] = true
	for c: String in hanya: _cabang(c, dao)
	if hanya.size() == 19: _seluruh(dao)
	await _mesin(dao)
	for j: String in bebas: print("%s: %s" % [j, bebas[j].keys()])
	print("LULUS" if gagal == 0 else "%d GAGAL" % gagal)
	quit(1 if gagal else 0)

# ---------- Data ----------
func _nama_tumpuk(x: Variant) -> Array:
	if x is Dictionary: return _nama_tumpuk(x.values())
	if not x is Array: return []
	if x.size() > 1 and x[0] is String and x[0] == "tumpuk" and x[1] is Dictionary: return [x[1].get("nama", "")]
	return x.reduce(func(o: Array, y: Variant) -> Array: return o + _nama_tumpuk(y), [])

func _cabang(c: String, dao: Object) -> void:
	var ids := data.keys().filter(func(id: String) -> bool: return data[id].cabang == c)
	if not dao.cabang().has(c): return cek(false, "%s: berkas data belum ada atau rusak" % c)
	var perlu := 56 if c in P.UNSUR else 36 if c == "gabungan" else 28
	cek(ids.size() >= perlu, "%s: %d simpul, perlu %d" % [c, ids.size(), perlu])
	var banyak := {"kecil": 0, "besar": 0, "jurus": 0, "dao": 0}
	var letak := {}
	var ragam := {}
	var grup_dao := {}
	for id: String in ids:
		var s: Dictionary = data[id]
		cek(s.j in banyak, "%s: jenis %s" % [id, s.j])
		banyak[s.j] = banyak.get(s.j, 0) + 1
		cek(c == "gabungan" or s.at is Vector2i and absi(s.at.x) <= 4 and s.at.y >= 1 and s.at.y <= 14, "%s: at %s di luar" % [id, s.at])
		cek(not letak.has(s.at), "%s: at sama dengan %s" % [id, letak.get(s.at)])
		letak[s.at] = id
		cek(s.maks >= 1 and s.maks <= (3 if s.j == "kecil" else 1), "%s: maks %s" % [id, s.maks])
		cek(not s.dari.is_empty(), id + ": tanpa asal")
		for d: String in s.dari: cek(data.has(d), "%s: asal %s tidak ada" % [id, d])
		cek(s.n != "" and s.t != "" and not s.e.is_empty() or s.j == "jurus", id + ": nama, teks, atau efek kosong")
		for e: Variant in s.e: _efek(id, e)
		_teks(id)
		if s.j == "besar": ragam[_sidik(s.e)] = true
		if s.j == "jurus": cek(s.get("jurus", "") in jurus, "%s: jurus %s tidak dikenal" % [id, s.get("jurus", "")])
		if s.j == "dao":
			grup_dao[s.grup] = true
			cek(s.e.any(func(e: Variant) -> bool: return e is Array and (e[0] == "larang" or e[1] is float and e[1] < 0.0)), id + ": dao tanpa bayaran")
	if c != "gabungan":
		var n := 3 if c in P.UNSUR else 2
		cek(banyak.dao == n, "%s: %d dao, perlu %d" % [c, banyak.dao, n])
		cek(grup_dao.size() == 1 and not grup_dao.has(""), "%s: dao harus satu grup" % c)
		cek(banyak.jurus == (n if not c in P.LAKU else 1), "%s: %d jurus" % [c, banyak.jurus])
		cek(ids.any(func(id: String) -> bool: return data[id].grup != "" and data[id].j != "dao"), c + ": tidak ada persimpangan pilih")
	cek(ragam.size() >= banyak.besar * 0.7, "%s: hanya %d ragam dari %d simpul besar" % [c, ragam.size(), banyak.besar])
	print("%s: %d simpul %s, ragam besar %d" % [c, ids.size(), banyak, ragam.size()])

## Pemicu dan aksi (atau kunci angka), tanpa besarnya.
func _sidik(e: Array) -> String:
	return "|".join(e.map(func(x: Variant) -> String:
		if x is Dictionary: return str(x.saat, x.get("jika", []), (x.maka if x.maka[0] is Array else [x.maka]).map(func(m: Array) -> String: return m[0]))
		return "%s:%s" % [x[1], x[2].keys()] if x[0] == "bentuk" else str(x[0])))

func _kunci_sah(k: String) -> bool:
	var i := k.rfind("_")
	var a := k.left(i)
	var b := k.substr(i + 1)
	return k in ANGKA or a in P.UNSUR and b in ["daya", "jeda", "ongkos", "luas", "tahan"] or a in P.SENJATA and b in ["daya", "laju", "jangkau"] or a in STATUS and b in ["lama", "daya"]

func _efek(id: String, e: Variant) -> void:
	if e is Dictionary:
		for k: String in e: cek(k in ["saat", "jika", "maka", "peluang", "jeda"], "%s: kunci pemicu %s" % [id, k])
		var saat: String = e.get("saat", "")
		cek(saat in SAAT or saat.begins_with("rapal:") and saat.substr(6) in jurus or saat.begins_with("status:") and saat.substr(7) in STATUS, "%s: saat %s" % [id, saat])
		cek(saat != "detik" or e.get("jeda", 0.0) > 0.0, id + ": detik tanpa jeda")
		cek(e.get("peluang", 1.0) > 0.0 and e.get("peluang", 1.0) <= 1.0, id + ": peluang")
		for j: String in e.get("jika", []): cek(_jika_sah(j), "%s: jika %s" % [id, j])
		if not e.get("maka") is Array or e.maka.is_empty(): return cek(false, id + ": maka kosong")
		for m: Array in (e.maka if e.maka[0] is Array else [e.maka]): _aksi(id, m, saat)
		return
	if not e is Array or e.size() < 2: return cek(false, "%s: efek %s" % [id, e])
	match e[0]:
		"jurus": cek(data[id].j == "jurus" and e[1] == data[id].jurus, "%s: membuka %s" % [id, e[1]])
		"larang": cek(e[1] in ["jurus", "senjata", "terbang", "pil"] or e[1] in jurus, "%s: larang %s" % [id, e[1]])
		"bentuk":
			cek(e[1] in jurus, "%s: bentuk jurus %s" % [id, e[1]])
			for k: String in e[2]:
				cek(k in BENTUK, "%s: bentuk %s" % [id, k])
				if k == "status": for x: Variant in (e[2][k] if e[2][k] is Array else [e[2][k]]): cek(x is String and x in STATUS, "%s: status %s" % [id, x])
				elif k in ["ubah", "jejak"]: cek(e[2][k] in P.UNSUR, "%s: %s %s" % [id, k, e[2][k]])
				else: cek(e[2][k] is float or e[2][k] is int, "%s: bentuk %s bukan angka" % [id, k])
		_: cek(_kunci_sah(e[0]) and (e[1] is float or e[1] is int) and absf(e[1]) <= 2.0, "%s: angka %s" % [id, e])

func _jika_sah(j: String) -> bool:
	var b := j.split(":")
	match b[0]:
		"target": return j in JIKA or b[1] in STATUS
		"unsur": return b[1] in P.UNSUR
		"senjata": return b[1] in P.SENJATA
		"jurus": return b[1] in jurus
		"dekat", "beruntun": return b[1].is_valid_int()
		"qi_atas": return b[1].is_valid_float() and float(b[1]) <= 1.0
		"tumpuk": return b.size() == 3 and b[2].is_valid_int() and tumpukan.has(b[1])
	return j in JIKA

func _aksi(id: String, m: Array, saat: String) -> void:
	if not AKSI.has(m[0]): return cek(false, "%s: aksi %s" % [id, m[0]])
	var p: Dictionary = m[1] if m.size() > 1 else {}
	for k: String in p: cek(k in AKSI[m[0]], "%s: %s tidak mengenal %s" % [id, m[0], k])
	for k: String in AKSI[m[0]]: cek(p.has(k) or k in BOLEH_KOSONG, "%s: %s tanpa %s" % [id, m[0], k])
	for k: String in p: cek(p[k] is String or p[k] is Array or p[k] is Dictionary or p[k] is bool or p[k] >= 0.0 or m[0] == "kuat" and k == "nilai" or m[0] == "tukar", "%s: %s.%s negatif" % [id, m[0], k])
	if p.has("unsur"): cek(p.unsur in P.UNSUR + ["phys"], "%s: unsur %s" % [id, p.unsur])
	match m[0]:
		"status": cek(p.get("nama") in STATUS, "%s: status %s" % [id, p.get("nama")])
		"sebar": cek(p.get("status") in STATUS, "%s: sebar %s" % [id, p.get("status")])
		"kuat": cek(_kunci_sah(p.get("kunci", "")), "%s: kuat %s" % [id, p.get("kunci")])
		"kurangi_jeda": cek(p.get("jurus") in jurus + ["semua"], "%s: kurangi_jeda %s" % [id, p.get("jurus")])
		"rapal": cek(p.get("jurus") in jurus, "%s: rapal %s" % [id, p.get("jurus")])
		"teleport": cek(p.get("ke") in ["target", "belakang"], id + ": teleport")
		"jatuhkan": cek(saat == "bunuh", id + ": jatuhkan hanya boleh saat bunuh, supaya sekali per musuh")
		"habiskan":
			cek(tumpukan.has(p.get("nama")), "%s: tidak ada yang menumpuk %s" % [id, p.get("nama")])
			if p.get("maka") is Array: for x: Array in (p.maka if p.maka[0] is Array else [p.maka]): _aksi(id, x, saat)
		"panggil", "peluru": bebas[m[0]][p.get("jenis")] = true
		"kutuk": bebas.kutuk[p.get("nama")] = true

## Tiap angka di teks harus berasal dari efeknya, dan tiap nilai angka tetap harus disebut.
func _teks(id: String) -> void:
	var s: Dictionary = data[id]
	cek(s.t.to_lower().contains("tingkat") == (s.maks > 1) or s.t.contains("naik tahap"), id + ": sebut bahwa angkanya per tingkat")
	for x: String in ["radius", "px", "krit ", "telak", "Saber", "Jian", "Spear"]: cek(not s.t.replace("Forest of Spears", "").contains(x), "%s: istilah %s" % [id, x])
	var sah := {1.0: true}      # "1 matahari": satu tumpukan
	_angka(s.e, sah)
	for r: RegExMatch in RegEx.create_from_string("\\d+(?:[.,]\\d+)?").search_all(s.t):
		var v := float(r.get_string().replace(",", "."))
		cek(sah.keys().any(func(a: float) -> bool: return absf(a - v) < 0.006), "%s: teks menyebut %s, efeknya tidak: %s" % [id, r.get_string(), s.t])
	for e: Variant in s.e:
		if not e is Array or not (e[1] is float or e[1] is int): continue
		var pr := ("%.2f" % (absf(e[1]) * 100.0)).rstrip("0").rstrip(".")
		cek(s.t.contains(pr.replace(".", ",") + "%") or s.t.contains(pr + "%"), "%s: %s %s%% tidak disebut: %s" % [id, e[0], pr, s.t])

func _angka(x: Variant, out: Dictionary) -> void:
	if x is float or x is int:
		for v: float in [absf(x), absf(x) * 100.0, 100.0 + absf(x) * 100.0, 1.0 + absf(x)]: out[v] = true      # "jumlah 2" boleh ditulis "3 peluru"
	elif x is Array: for y: Variant in x: _angka(y, out)
	elif x is Dictionary: for k: Variant in x:
		_angka(k, out)
		_angka(x[k], out)
		if k is String and k == "r": out[roundf(x[k] / 16.0)] = true      # "5 petak"
	elif x is String:
		for b: String in x.split(":"): if b.is_valid_float(): _angka(float(b), out)
		for k: Array in [["aku:sekarat", 30], ["sekarat", 30], ["sekarat", 25], ["ke_penuh", 80], ["ke_banyak", 4], ["tebas3", 3]]: if (x as String).contains(k[0]): out[float(k[1])] = true

func _seluruh(dao: Object) -> void:
	print("simpul: ", data.size() - 1)
	cek(data.size() - 1 >= 680, "hanya %d simpul, perlu 680" % (data.size() - 1))
	var milik := {}
	var ulang := true
	while ulang:
		ulang = false
		for id: String in data: if id != "inti" and not milik.has(id) and dao._tersambung(id, milik): milik[id] = 1; ulang = true
	var isi := {}
	var nama := {}
	for id: String in data:
		if id == "inti": continue
		cek(milik.has(id), id + ": tidak terjangkau")
		if data[id].j != "kecil":
			var k := str(data[id].e)
			cek(data[id].e.is_empty() or not isi.has(k), "%s kembar dengan %s" % [id, isi.get(k)])
			isi[k] = id
		cek(not nama.has(data[id].n), "nama %s dipakai %s dan %s" % [data[id].n, nama.get(data[id].n), id])
		nama[data[id].n] = id
	var bersama := {}      # penghitung yang dipakai dua cabang saling mengganggu
	for id: String in data: for t: String in _nama_tumpuk(data[id].e): cek(bersama.get_or_add(t, data[id].cabang) == data[id].cabang, "tumpukan %s dipakai %s dan cabang %s" % [t, id, bersama[t]])
	var titik := data.values().map(func(s: Dictionary) -> Vector2: return s.pos)
	var rapat := INF
	for i in titik.size(): for j in i: rapat = minf(rapat, titik[i].distance_to(titik[j]))
	print("jarak simpul terdekat %.0f px" % rapat)
	cek(rapat >= 40.0, "simpul bertumpuk")
	for st: Dictionary in dao.susunan():
		for tahap: int in [1, 9, 30, 84]:
			GS.stage = tahap
			dao.baru()
			dao.terapkan(st.id)
			cek(dao.poin() >= 0 and dao.poin() <= 2, "%s tahap %d: sisa %d poin" % [st.id, tahap, dao.poin()])
		var n_dao: int = dao.semua_punya().keys().filter(func(id: String) -> bool: return data[id].j == "dao").size()
		cek(n_dao >= 1, st.id + ": tidak sampai dao")
		for c: String in st.bobot:
			var tuju: String = _menuju(dao, c, st)[-1]
			cek(data.keys().all(func(id: String) -> bool: return data[id].cabang != c or data[id].j != "dao" or dao.punya(id) == 0 or id == tuju), "%s: dao %s bukan yang dituju" % [st.id, c])
		for id: String in dao.semua_punya(): cek(data[id].j == "dao" or not dao._sia(id, st.bobot) or st.bobot.keys().any(func(c: String) -> bool: return id in _menuju(dao, c, st)), "%s: %s merugikan" % [st.id, id])
		var angka := {}
		for k: String in dao._angka: if absf(dao._angka[k]) >= 0.1: angka[k] = snappedf(dao._angka[k], 0.01)
		print("%s: %d simpul, %d dao, %d jurus, %s" % [st.id, dao.semua_punya().size(), n_dao, dao.jurus_terbuka().size(), angka])
	dao.baru()
	GS.stage = 0

func _menuju(dao: Object, c: String, st: Dictionary) -> Array:
	var d := data.keys().filter(func(id: String) -> bool: return data[id].cabang == c and data[id].j == "dao")
	d.sort_custom(func(a: String, b: String) -> bool: return data[a].at.x < data[b].at.x)
	return dao._jalan(d[st.jalan[c]])

# ---------- Mesin ----------
func _s(j: String, dari: Array, e: Array, lebih := {}) -> Dictionary:
	var s := {"n": "u", "j": j, "at": Vector2i(0, 1), "dari": dari, "e": e, "t": "", "cabang": "uji", "maks": 1, "grup": "", "pos": Vector2.ZERO}
	s.merge(lebih, true)
	return s

func _mesin(dao: Object) -> void:
	var asli := data.duplicate()
	data.merge({
		"u1": _s("kecil", ["inti"], [["krit", 0.25], ["api_jeda", 0.3], ["bentuk", "api", {"jumlah": 1, "status": "racun"}]], {"maks": 3}),
		"u2": _s("besar", ["u1"], [{"saat": "kena", "maka": ["ledak", {"daya": 1.0, "r": 30, "unsur": "api"}], "jeda": 1.0}, ["jeda", 0.3]], {"grup": "g"}),
		"u3": _s("besar", ["u1"], [["serang", 0.1]], {"grup": "g"}),
		"u4": _s("besar", ["u2"], [{"saat": "kena", "jika": ["unsur:api"], "maka": ["dorong", {"r": 1, "daya": 1}]}, {"saat": "rapal:es", "maka": ["tumpuk", {"nama": "bara", "maks": 2, "lama": 5.0}]},
			{"saat": "bunuh", "jika": ["tumpuk:bara:2"], "maka": ["habiskan", {"nama": "bara", "maka": ["kuat", {"kunci": "serang", "nilai": 0.5, "lama": 3.0}]}]}]),
		"u5": _s("dao", ["u4"], [["darah", -0.2], ["larang", "pil"]]),
		"u6": _s("besar", ["u1", "u3"], [{"saat": "hindar", "maka": ["petir", {}]}]),
	})
	GS.stage = 0; GS.quest = 0; GS.counts = {"base": 0}; GS.bendera = {}; GS.stones = 0; GS.play_time = 0.0
	dao.baru()
	cek(dao.jatah() == 0 and not dao.buka("u1"), "tahap 0 belum punya poin")
	GS.stage = 1
	cek(dao.poin() == 1 and dao.buka("u1") and dao.poin() == 0 and not dao.buka("u1"), "satu tahap satu poin")
	GS.stage = 20; GS.counts["wolfking"] = 3; GS.bendera["buah_dao_4"] = true; GS.bendera["buah_dao_99"] = true
	cek(dao.jatah() == 22, "jatah %d, harusnya 20 tahap + 1 bos + 1 buah" % dao.jatah())
	cek(not dao.boleh("u4").ok and not dao.boleh("tidak_ada").ok, "simpul jauh dan simpul asing tertolak")
	cek(dao.buka("u1") and dao.buka("u1") and not dao.buka("u1"), "maks 3 tingkat")
	cek(is_equal_approx(dao.n("krit"), 0.6), "krit dibatasi 60%%, dapat %s" % dao.n("krit"))
	cek(dao.buka("u2") and not dao.buka("u3"), "grup saling meniadakan")
	cek(is_equal_approx(dao.n("jeda") + dao.n("api_jeda"), 0.45), "jeda total dibatasi 45%")
	cek(dao.bentuk("api").jumlah == 3 and dao.bentuk("api").status == ["racun"] and dao.bentuk("es").is_empty(), "bentuk jurus terjumlah")
	cek(dao.buka("u4") and dao.buka("u5") and dao.terpakai() == 8 and dao.dilarang("pil") and dao.n("darah") < 0.0, "dao 3 poin, bayaran, larangan")
	# pemicu
	var pel := Pelaksana.new()
	pel.dao = dao
	dao.pelaksana = pel
	dao.picu("kena", {"unsur": "api"})
	cek(pel.log == [["ledak", 1], ["dorong", 2], ["dorong", 1]], "rantai tidak memicu dirinya: %s" % [pel.log])
	pel.log.clear()
	dao.picu("kena", {"unsur": "es"})
	cek(pel.log.is_empty(), "jeda dan syarat unsur: %s" % [pel.log])
	GS.play_time = 1.1
	dao.picu("kena", {"unsur": "es", "tingkat": 3})
	cek(pel.log.is_empty(), "tingkat 3 berhenti")
	for i in 40: dao.picu("kena", {"unsur": "api"})
	cek(pel.log.size() <= 12, "paling banyak 12 aksi per bingkai, dapat %d" % pel.log.size())
	await process_frame
	dao.picu("bunuh")
	cek(dao.n("serang") == 0.0, "habiskan menunggu tumpukan")
	for i in 3: dao.picu("rapal", {"jurus": "es"})
	cek(dao.tumpukan("bara") == 2, "tumpukan berhenti di maks")
	dao.picu("bunuh")
	cek(is_equal_approx(dao.n("serang"), 0.5) and dao.tumpukan("bara") == 0, "habiskan memberi kuat")
	GS.play_time = 4.2
	cek(dao.n("serang") == 0.0, "kuat habis waktunya")
	# simpan dan muat
	var d: Dictionary = JSON.parse_string(JSON.stringify(dao.simpan()))
	dao.baru()
	dao.muat(d)
	cek(dao.terpakai() == 8 and dao.punya("u1") == 3 and dao.punya("u5") == 1, "simpan lalu muat utuh")
	for rusak: Variant in [null, [], {"punya": 3}, {"punya": {"u5": 1.0, "x": 1.0, "inti": 1.0}}, {"punya": {"u1": "3", "u2": -1.0}}]:
		dao.muat(rusak)
		cek(dao.terpakai() == 0, "simpanan rusak %s" % [rusak])
	dao.muat({"punya": {"u3": 1.0, "u2": 1.0, "u1": 99.0}})
	cek(dao.punya("u1") == 3 and dao.punya("u2") + dao.punya("u3") == 1, "grup dan maks disaring")
	GS.stage = 0; GS.counts = {}; GS.bendera = {}
	dao.muat(d)
	cek(dao.terpakai() == 0, "poin di atas jatah dibuang")
	# lepas dan atur ulang
	GS.stage = 20
	dao.muat(d)
	cek(not dao.lepas("u2") and dao.lepas("u5") and dao.lepas("u4") and dao.lepas("u2") and dao.punya("u1") == 3, "hanya ujung yang lepas, gratis sampai bab 3")
	for q in GS.D.QUESTS.size(): if GS.D.QUESTS[q].bab == 4: GS.quest = q; break
	cek(dao.ongkos_ulang() == 2000 and not dao.atur_ulang() and not dao.lepas("u1"), "sesudah bab 3 berbayar")
	GS.stones = 2000
	cek(dao.atur_ulang() and GS.stones == 0 and dao.terpakai() == 0 and dao.poin() == dao.jatah(), "atur ulang membayar dan mengembalikan poin")
	# kecepatan: susunan terberat dari data, ditambah pemicu uji
	GS.stage = 84; GS.quest = 0
	dao.terapkan("phoenix")
	dao.pelaksana = Pelaksana.new()
	dao.pelaksana.dao = dao
	var kon := {"unsur": "api", "daya": 10.0, "senjata": "golok"}
	for saat: String in ["kena", "krit", "rapal"]:
		var us := INF
		for ulang in 20:      # yang tercepat: mesin uji sering dipakai banyak proses
			var t := Time.get_ticks_usec()
			for i in 500:
				dao._bingkai = -1      # jatah 12 aksi selalu baru
				dao.picu(saat, kon)
			us = minf(us, (Time.get_ticks_usec() - t) / 500.0)
		print("picu(%s): %.2f us, %d pemicu" % [saat, us, dao._pemicu.get(saat, []).size()])
		cek(us < 60.0, "picu terlalu lambat")
	data.clear()
	data.merge(asli)
