extends RefCounted
## Pohon jurus "Dao Tree" (GS.dao). Kontrak dan kosakata: JURUS.md. Data tiap cabang di jurus/data/<cabang>.gd.
## Jam mesin ini GS.play_time: berhenti saat jeda, ikut melambat saat waktu dilambatkan.
const UNSUR := ["api", "es", "petir", "angin", "tanah"]
const SENJATA := ["pedang", "golok", "tombak", "palu", "kipas", "busur", "belati", "kecapi"]
const LAKU := ["tubuh", "langkah", "qi", "sukma", "ikatan"]
const LINGKAR := ["api", "golok", "sukma", "belati", "petir", "tombak", "langkah", "angin", "kipas", "busur", "es", "pedang", "qi", "kecapi", "ikatan", "tanah", "palu", "tubuh"]      # urutan sektor searah jarum jam dari atas
const BATAS := {"krit": 0.6, "tahan": 0.6, "jeda": 0.45, "ongkos": 0.5, "serap": 0.12, "pulih_darah": 0.02, "laju": 0.4, "untung_jatuhan": 0.15}
const BENTUK_MAKS := {"jumlah": 8, "tembus": 8, "pantul": 5, "pecah": 6, "kejar": 1, "luas": 1.5, "lama": 2.0, "isi": 3}
const HARGA := {"dao": 3}      # jenis lain 1 poin
const BUAH := 12               # Dao Fruit: bendera buah_dao_1 .. buah_dao_12
const TINGKAT_MAKS := 3        # rantai pemicu
const AKSI_MAKS := 12          # aksi per bingkai
const BAB_GRATIS := 3
const DEKAT := 90.0            # px, untuk "dekat:<n>"
const AWALAN := {"gol": "golok", "tom": "tombak", "pal": "palu", "kip": "kipas", "bus": "busur", "bel": "belati", "kec": "kecapi"}      # id barang -> senjata
const LAMA_STATUS := {"terbakar": "burn_t", "beku": "freeze_t", "pusing": "stun_t", "basah": "wet_t"}      # kolom di enemy_base.gd
enum Q {STATUS, BOS, SEKARAT, AKU, JURUS, ALAM, DEKAT, SENDIRI, TUMPUK, QI, BERUNTUN}

## Enam susunan siap pakai: cabang -> bobot poin; jalan = dao ke berapa (dari kiri) yang dituju di cabang itu.
const SUSUNAN := [
	{"id": "phoenix", "n": "Phoenix Saber", "t": "Golok dan api yang meledak. Maju terus, habisi cepat. Di ujungnya kamu tidak bisa minum pil lagi.", "bobot": {"api": 5, "golok": 3, "tubuh": 2}, "jalan": {"api": 0, "golok": 0, "tubuh": 1}},
	{"id": "winter", "n": "Winter Sword Saint", "t": "Bekukan dulu, baru pecahkan dengan pedang. Aman dan rapi.", "bobot": {"es": 5, "pedang": 3, "qi": 2}, "jalan": {"es": 0, "pedang": 0, "qi": 0}},
	{"id": "thunder", "n": "Thunder Dragon Spear", "t": "Tombak menembus barisan, petir meloncat ke sisanya.", "bobot": {"petir": 5, "tombak": 3, "langkah": 2}, "jalan": {"petir": 0, "tombak": 0, "langkah": 1}},
	{"id": "gale", "n": "Gale Hunter", "t": "Menembak dari jauh dan tidak pernah diam di satu tempat.", "bobot": {"angin": 5, "busur": 3, "langkah": 2}, "jalan": {"angin": 2, "busur": 1, "langkah": 1}},
	{"id": "mountain", "n": "Unmoving Mountain", "t": "Palu dan tanah. Lambat, tapi susah sekali dijatuhkan. Di ujungnya kamu tidak bisa terbang, dan hindaranmu jadi pendek.", "bobot": {"tanah": 5, "palu": 3, "tubuh": 2}, "jalan": {"tanah": 0, "palu": 0, "tubuh": 0}},
	{"id": "nether", "n": "Nether Shadow", "t": "Belati, racun, dan kutukan. Musuh habis pelan-pelan.", "bobot": {"sukma": 5, "belati": 4, "api": 2}, "jalan": {"sukma": 1, "belati": 1, "api": 1}},
]

class Pemicu:
	var id: String
	var unsur := ""      # dua syarat tersering dibandingkan langsung, tanpa panggilan
	var senjata := ""
	var jika: Array
	var maka: Array      # [[aksi, {..}], ...]
	var peluang: float
	var jeda: float
	var siap := 0.0

static var _data := {}
static var _cabang := {}
static var _bos: Array = []

var pelaksana: Object      # dao_aksi.gd memasang dirinya di _ready: GS.dao.pelaksana = self
var _punya := {}           # id -> tingkat
var _terpakai := 0
var _angka := {}
var _batasi := {}          # hasil n() yang sudah dibatasi
var _bentuk := {}
var _larang := {}
var _pemicu := {}          # saat -> Array[Pemicu]
var _rapal := {}           # jurus -> Array[Pemicu], dari "rapal:<jurus>"
var _sementara := {}       # asal + kunci -> [kunci, nilai, habis]
var _habis := INF
var _tumpuk := {}          # nama -> [jumlah, habis]
var _bingkai := -1
var _aksi := 0
var _beruntun := 0
var _beruntun_t := 0.0
var _dekat := 0
var _dekat_bingkai := -1

func _init() -> void:
	_muat_data()
	Bus.stage_up.connect(func(_s: int, _m: bool) -> void: picu("naik_tahap"))
	Bus.murid_gugur.connect(func(_i: int) -> void: picu("murid_tumbang"))

# ---------- Data ----------
static func _muat_data() -> void:
	if _data: return
	_data["inti"] = {"n": "Dao Seed", "j": "inti", "at": Vector2i.ZERO, "dari": [], "e": [], "t": "Awal semua jalan.", "cabang": "inti", "maks": 1, "pos": Vector2.ZERO}
	for c: String in LINGKAR + ["gabungan"]:
		var jalur := "res://logic/jurus/data/%s.gd" % c
		var skrip: GDScript = load(jalur) if ResourceLoader.exists(jalur) else null
		if skrip == null: continue
		var isi := skrip.get_script_constant_map()
		var sudut := TAU * LINGKAR.find(c) / LINGKAR.size() - PI / 2.0
		_cabang[c] = {"n": isi.get("NAMA", c), "warna": isi.get("WARNA", Color.WHITE), "sudut": sudut}
		for id: String in isi.get("SIMPUL", {}):
			var s: Dictionary = isi.SIMPUL[id].duplicate()
			s.merge({"cabang": c, "maks": 1, "grup": "", "dari": [], "e": [], "t": ""})
			for e: Variant in s.e: if e is Array and e[0] == "jurus": s.jurus = e[1]
			s.pos = Vector2.from_angle(sudut + s.at.x * TAU / LINGKAR.size() / 9.6) * (600.0 + 120.0 * s.at.y + 60.0 * (absi(s.at.x) % 2))      # lajur ganjil digeser setengah gelang supaya tidak berdesakan di dalam
			_data[id] = s
	_tata_gabungan()

## Simpul gabungan duduk di dua gelang terluar, di antara kedua cabang asalnya.
static func _tata_gabungan() -> void:
	var g := []
	for id: String in _data:
		if _data[id].cabang != "gabungan": continue
		var arah := Vector2.ZERO
		var asal := {}
		for d: String in _data[id].dari: if _data.has(d): asal[_data[d].cabang] = true
		for c: String in asal: if c != "gabungan": arah += Vector2.from_angle(_cabang[c].sudut)
		if arah.length() < 0.01: arah = Vector2.from_angle(TAU * _data[id].at.x / 9.0)
		g.append([arah.angle(), id])
	g.sort()
	for i in g.size(): _data[g[i][1]].pos = Vector2.from_angle(-PI + TAU * i / g.size()) * (2480.0 + 120.0 * (i % 2))

func simpul() -> Dictionary: return _data      # tiap simpul ditambah: cabang, maks, grup, pos (px), jurus (id jurus aktif untuk j = "jurus")
func cabang() -> Dictionary: return _cabang    # id -> {n, warna, sudut}
func harga(id: String) -> int: return HARGA.get(_data[id].j, 1)

# ---------- Poin ----------
## Dihitung dari kemajuan setiap kali: simpanan lama langsung menerima semuanya dan tidak bisa digandakan.
func jatah() -> int:
	if _bos.is_empty(): _bos = GS.D.ENEMIES.keys().filter(func(k: String) -> bool: return GS.D.ENEMIES[k].get("boss", false))
	var j: int = GS.stage + bab() - 1
	for k: String in _bos: if GS.counts.get(k, 0) > 0: j += 1
	return j + buah()

func bab() -> int: return GS.D.QUESTS[GS.quest].bab if GS.quest < GS.D.QUESTS.size() else GS.D.BAB.size() + 1
func buah() -> int: return range(1, BUAH + 1).filter(func(i: int) -> bool: return GS.bendera.has("buah_dao_%d" % i)).size()
func terpakai() -> int: return _terpakai
func poin() -> int: return jatah() - _terpakai

# ---------- Membuka dan melepas ----------
func punya(id: String) -> int: return 1 if id == "inti" else _punya.get(id, 0)
func semua_punya() -> Dictionary: return _punya

## "dari": cukup satu yang terbuka. Simpul gabungan meminta satu dari TIAP cabang asalnya.
static func _tersambung(id: String, milik: Dictionary) -> bool:
	var s: Dictionary = _data[id]
	if s.cabang != "gabungan": return s.dari.any(func(d: String) -> bool: return d == "inti" or milik.has(d))
	var asal := {}
	for d: String in s.dari: if _data.has(d): asal[_data[d].cabang] = asal.get(_data[d].cabang, false) or milik.has(d)
	return not asal.is_empty() and not false in asal.values()

static func _lawan(id: String, milik: Dictionary) -> String:
	if _data[id].grup != "": for k: String in milik: if k != id and _data[k].grup == _data[id].grup: return k
	return ""

func boleh(id: String) -> Dictionary:
	var why := _halangan(id, poin())
	return {"ok": why == "", "why": why}

func _halangan(id: String, sisa: int) -> String:
	if not _data.has(id): return "Simpul tidak dikenal"
	if punya(id) >= _data[id].maks: return "Sudah penuh"
	if not _tersambung(id, _punya): return "Buka satu simpul dari tiap cabang asalnya dulu" if _data[id].cabang == "gabungan" else "Buka salah satu simpul sebelumnya dulu"
	var l := _lawan(id, _punya)
	if l != "": return "Kamu sudah memilih %s" % _data[l].n
	if sisa < harga(id): return "Butuh %d Dao Point" % harga(id)
	return ""

func buka(id: String) -> bool:
	if not boleh(id).ok: return false
	_ambil(id)
	_berubah()
	return true

func _ambil(id: String) -> void:
	_punya[id] = _punya.get(id, 0) + 1
	_terpakai += harga(id)

## Hanya simpul ujung: melepasnya tidak boleh memutus simpul lain. Membayar bagiannya dari ongkos atur ulang.
func boleh_lepas(id: String) -> Dictionary:
	if not _punya.has(id): return {"ok": false, "why": "Belum dibuka"}
	if _punya[id] == 1:
		var sisa := _punya.duplicate()
		sisa.erase(id)
		if _saring(sisa, _terpakai).size() < sisa.size(): return {"ok": false, "why": "Masih ada simpul yang bergantung padanya"}
	if GS.stones < ongkos_lepas(id): return {"ok": false, "why": "Butuh %d spirit stone" % ongkos_lepas(id)}
	return {"ok": true, "why": ""}

func ongkos_lepas(id: String) -> int: return ceili(float(ongkos_ulang() * harga(id)) / _terpakai) if _punya.has(id) else 0
func lepas(id: String) -> bool:
	if not boleh_lepas(id).ok or not GS.take_item("stone", ongkos_lepas(id)): return false
	_punya[id] -= 1
	if _punya[id] == 0: _punya.erase(id)
	_terpakai -= harga(id)
	_berubah()
	return true

func ongkos_ulang() -> int: return 0 if _punya.is_empty() or bab() <= BAB_GRATIS else 5 * GS.stage * GS.stage
func atur_ulang() -> bool:
	if not GS.take_item("stone", ongkos_ulang()): return false
	baru()
	return true

func baru() -> void:
	_punya = {}
	_terpakai = 0
	_lupa()
	_berubah()

func _lupa() -> void:
	_sementara = {}
	_tumpuk = {}
	_beruntun = 0
	_beruntun_t = 0.0

## Bagian terbesar dari minta yang sah: dikenal, tersambung ke inti, tidak bentrok grup, dan terbayar.
static func _saring(minta: Dictionary, sisa: int) -> Dictionary:
	var out := {}
	var ulang := true
	while ulang:
		ulang = false
		for id: String in minta:
			if out.has(id) or not _tersambung(id, out) or _lawan(id, out) != "": continue
			var h: int = HARGA.get(_data[id].j, 1)
			var n := mini(minta[id], sisa / h)
			if n < 1: continue
			out[id] = n
			sisa -= n * h
			ulang = true
	return out

# ---------- Simpan ----------
func simpan() -> Dictionary: return {"punya": _punya.duplicate()}

## Dipanggil GS.load_game SESUDAH stage, quest, counts, dan bendera terisi: jatah dihitung dari situ.
func muat(d: Variant) -> void:
	var p: Variant = d.get("punya") if d is Dictionary else null
	var minta := {}
	if p is Dictionary: for id: Variant in p:
		if id is String and id != "inti" and _data.has(id) and (p[id] is float or p[id] is int) and p[id] >= 1: minta[id] = clampi(int(p[id]), 1, _data[id].maks)
	_punya = _saring(minta, jatah())
	_terpakai = 0
	for id: String in _punya: _terpakai += harga(id) * _punya[id]
	_lupa()
	_berubah()

# ---------- Angka ----------
func _berubah() -> void:
	_angka = {}; _bentuk = {}; _larang = {}; _pemicu = {}; _rapal = {}
	for id: String in _punya:
		for e: Variant in _data[id].e:
			if e is Dictionary: _daftar(id, e)
			elif e[0] == "jurus": continue
			elif e[0] == "larang": _larang[e[1]] = true
			elif e[0] == "bentuk": _bentukkan(e[1], e[2], _punya[id])
			else: _angka[e[0]] = _angka.get(e[0], 0.0) + float(e[1]) * _punya[id]
	_segar()
	if Bus.has_signal("dao_berubah"): Bus.emit_signal("dao_berubah")

func _segar() -> void:
	_batasi = {}
	_habis = INF
	for k: String in _sementara: _habis = minf(_habis, _sementara[k][2])

func _mentah(k: String) -> float:
	var v: float = _angka.get(k, 0.0)
	for s: Array in _sementara.values(): if s[0] == k: v += s[1]
	return v

## Angka terjumlah, sementara termasuk, sudah dibatasi. n("api_jeda") hanya mengembalikan sisa ruang sesudah n("jeda"),
## jadi pemakai cukup menjumlahkan keduanya; begitu juga _ongkos, _tahan, dan _laju.
func n(k: String) -> float:
	if GS.play_time >= _habis:
		for a: String in _sementara.keys(): if _sementara[a][2] <= GS.play_time: _sementara.erase(a)
		_segar()
	var v: Variant = _batasi.get(k)
	if v != null: return v
	var h := _mentah(k)
	var ekor := k.get_slice("_", 1)
	if BATAS.has(k): h = minf(h, BATAS[k])
	elif ekor in ["jeda", "ongkos", "tahan", "laju"] and k.get_slice("_", 0) in UNSUR + SENJATA: h = minf(h, BATAS[ekor] - n(ekor))
	h = maxf(h, -0.9)
	_batasi[k] = h
	return h

func _bentukkan(jurus: String, isi: Dictionary, kali: int) -> void:
	var b: Dictionary = _bentuk.get_or_add(jurus, {})
	for k: String in isi:
		if k == "status":
			var st: Array = b.get_or_add(k, [])
			for x: Variant in (isi[k] if isi[k] is Array else [isi[k]]): if not x in st: st.append(x)
		elif isi[k] is String: b[k] = isi[k]
		else: b[k] = minf(b.get(k, 0.0) + isi[k] * kali, BENTUK_MAKS.get(k, INF))

## Tambahan bentuk satu jurus: angka terjumlah; "status" = Array nama; "jejak" dan "ubah" = unsur. Jangan diubah pemanggil.
func bentuk(jurus: String) -> Dictionary: return _bentuk.get(jurus, {})
func dilarang(x: String) -> bool: return _larang.has(x)
## Jurus aktif baru yang sudah dibuka.
func jurus_terbuka() -> Array: return _punya.keys().filter(func(id: String) -> bool: return _data[id].j == "jurus").map(func(id: String) -> String: return _data[id].jurus)

# ---------- Pemicu ----------
func _daftar(id: String, e: Dictionary) -> void:
	var p := Pemicu.new()
	p.id = id
	p.peluang = e.get("peluang", 1.0)
	p.jeda = e.get("jeda", 0.0)
	p.maka = e.maka if e.maka[0] is Array else [e.maka]
	for s: String in e.get("jika", []):
		if s.begins_with("unsur:"): p.unsur = s.substr(6)
		elif s.begins_with("senjata:"): p.senjata = s.substr(8)
		else: p.jika.append(_syarat(s))
	var saat: String = e.saat
	if saat.begins_with("rapal:"): _rapal.get_or_add(saat.substr(6), []).append(p)
	else: _pemicu.get_or_add(saat, []).append(p)

static func _syarat(s: String) -> Array:
	var b := s.split(":")
	match b[0]:
		"target": return [Q.BOS] if b[1] == "bos" else [Q.SEKARAT] if b[1] == "sekarat" else [Q.STATUS, b[1]]
		"aku": return [Q.AKU, b[1]]
		"jurus": return [Q.JURUS, b[1]]
		"dekat": return [Q.DEKAT, int(b[1])]
		"sendiri": return [Q.SENDIRI]
		"tumpuk": return [Q.TUMPUK, b[1], int(b[2])]
		"qi_atas": return [Q.QI, float(b[1])]
		"beruntun": return [Q.BERUNTUN, int(b[1])]
	return [Q.ALAM, b[0]]

## Dipanggil tempur, ratusan kali per detik. Konteks: {target, at, unsur, daya, jurus, senjata, krit, tingkat}.
## "rapal" sekaligus menjalankan "rapal:<jurus>" dari konteks.jurus. "detik" boleh dipanggil tiap bingkai selama bertarung: jedanya diatur di sini.
## "naik_tahap" dan "murid_tumbang" dipicu sendiri dari Bus. Aksi yang memicu lagi harus meneruskan "tingkat" dan "asal" dari konteksnya.
func picu(saat: String, konteks := {}) -> void:
	if saat == "kena":
		_beruntun = _beruntun + 1 if GS.play_time < _beruntun_t else 1
		_beruntun_t = GS.play_time + 2.0
	elif saat == "luka": _beruntun = 0
	var daftar: Variant = _pemicu.get(saat)
	if daftar != null: _jalankan(daftar, konteks)
	if saat == "rapal" and not _rapal.is_empty():
		daftar = _rapal.get(konteks.get("jurus", ""))
		if daftar != null: _jalankan(daftar, konteks)

func _jalankan(daftar: Array, konteks: Dictionary) -> void:
	var tingkat: int = konteks.get("tingkat", 0)
	if tingkat >= TINGKAT_MAKS: return
	if _aksi >= AKSI_MAKS and _bingkai == Engine.get_process_frames(): return
	var jam: float = GS.play_time
	var asal: Array = konteks.get("asal", [])
	var unsur: String = konteks.get("unsur", "")
	var senjata_: String = konteks.senjata if konteks.has("senjata") else senjata()
	for p: Pemicu in daftar:
		if jam < p.siap or p.unsur != "" and p.unsur != unsur or p.senjata != "" and p.senjata != senjata_: continue
		if p.id in asal or not p.jika.is_empty() and not _cocok(p.jika, konteks) or p.peluang < 1.0 and randf() >= p.peluang: continue
		p.siap = jam + p.jeda
		var k := konteks.duplicate()
		k.tingkat = tingkat + 1
		k.asal = asal + [p.id]
		for m: Array in p.maka: _lakukan(m[0], m[1] if m.size() > 1 else {}, k)

func _lakukan(aksi: String, p: Dictionary, k: Dictionary) -> void:
	var b := Engine.get_process_frames()
	if b != _bingkai:
		_bingkai = b
		_aksi = 0
	if _aksi >= AKSI_MAKS: return
	_aksi += 1
	match aksi:
		"kuat": kuat(p.kunci, p.nilai, p.lama, k.asal[-1])
		"tumpuk": tumpuk(p.nama, p.get("maks", 99), p.get("lama", INF))
		"habiskan":
			k.tumpuk = tumpukan(p.nama)
			_tumpuk.erase(p.nama)
			if k.tumpuk > 0 and p.has("maka"): for m: Array in (p.maka if p.maka[0] is Array else [p.maka]): _lakukan(m[0], m[1] if m.size() > 1 else {}, k)
		_:
			if not is_instance_valid(pelaksana): pelaksana = Bus.get_tree().get_first_node_in_group("dao_aksi")
			if pelaksana: pelaksana.lakukan(aksi, p, k)

## Angka sementara; asal yang sama menyegarkan, bukan menumpuk.
func kuat(kunci: String, nilai: float, lama: float, asal := "") -> void:
	_sementara[asal + "/" + kunci] = [kunci, nilai, GS.play_time + lama]
	_segar()

func tumpuk(nama: String, maks := 99, lama := INF) -> void: _tumpuk[nama] = [mini(tumpukan(nama) + 1, maks), GS.play_time + lama]
func tumpukan(nama: String) -> int:
	var t: Variant = _tumpuk.get(nama)
	return t[0] if t != null and t[1] > GS.play_time else 0

func _cocok(jika: Array, k: Dictionary) -> bool:
	for q: Array in jika: if not _benar(q, k): return false
	return true

func _benar(q: Array, k: Dictionary) -> bool:
	match q[0]:
		Q.JURUS: return k.get("jurus", "") == q[1]
		Q.TUMPUK: return tumpukan(q[1]) >= q[2]
		Q.QI: return k.get("qi", GS.qi) >= GS.max_qi() * q[1]
		Q.BERUNTUN: return _beruntun >= q[1]
		Q.SENDIRI: return GS.teman == ""
		Q.DEKAT: return _musuh_dekat() >= q[1]
		Q.ALAM: match q[1]:
			"hujan": return World.rain > 0.25
			"badai": return World.storm > 0.5
			"malam": return World.is_night()
			"siang": return not World.is_night()
			"di_air":
				var a := _pemain()
				return a != null and World.depth_at(a.position) > 0.15
		Q.AKU: match q[1]:
			"sekarat": return GS.hp < GS.max_hp() * 0.3
			"penuh": return GS.hp >= GS.max_hp() * 0.999
			"terbang": return _pemain() != null and _pemain().flying
			"diam": return _pemain() != null and _pemain().diam()
			"basah": return _pemain() != null and _pemain().is_wet()
		_:
			var t: Variant = k.get("target")      # tanpa tipe: musuhnya bisa sudah dihapus
			if not is_instance_valid(t): return false
			match q[0]:
				Q.BOS: return t.is_boss
				Q.SEKARAT: return t.hp < t.max_hp * 0.25
				Q.STATUS: return t.punya_status(q[1]) if t.has_method("punya_status") else LAMA_STATUS.has(q[1]) and t.get(LAMA_STATUS[q[1]]) > 0.0
	return false

func _pemain() -> Node2D: return Bus.get_tree().get_first_node_in_group("player")

## Jenis senjata di tangan, dari awalan id barangnya; tangan kosong memakai Jian latihan.
func senjata() -> String:
	return AWALAN.get(GS.alat.senjata.left(3), "pedang")

func _musuh_dekat() -> int:
	var b := Engine.get_process_frames()
	if b == _dekat_bingkai: return _dekat
	_dekat_bingkai = b
	_dekat = 0
	var a := _pemain()
	if a: for m: Node2D in Bus.get_tree().get_nodes_in_group("enemies"): if m.position.distance_squared_to(a.position) < DEKAT * DEKAT: _dekat += 1
	return _dekat

# ---------- Saran dan susunan ----------
const NILAI := {"dao": 6.0, "jurus": 5.0, "besar": 3.0, "kecil": 1.0}

## Tiga simpul berikut yang bisa dibuka, dari cabang berbeda; mendahulukan cabang yang sudah ditekuni, akar roh, lalu senjata di tangan.
func saran() -> Array:
	var isi := {}
	for id: String in _punya: isi[_data[id].cabang] = isi.get(_data[id].cabang, 0) + _punya[id]
	var terbaik := {}
	var senjata_ := senjata()
	# Belum punya jurus: jalan ke jurus terdekat di cabang akar didahulukan, supaya Dao Point pertama cepat terasa.
	var rintis: Array = []
	if jurus_terbuka().is_empty():
		for id: String in _data:
			if _data[id].cabang == GS.root_element and _data[id].j == "jurus":
				var j := _jalan(id)
				if rintis.is_empty() or j.size() < rintis.size(): rintis = j
	for id: String in _data:
		if _halangan(id, 1 << 20) != "": continue
		var c: String = _data[id].cabang
		var nilai: float = NILAI[_data[id].j] + minf(isi.get(c, 0), 8) + (4.0 if c == GS.root_element else 3.0 if c == senjata_ else 0.0) + (9.0 if id in rintis else 0.0)
		if not terbaik.has(c) or nilai > terbaik[c][0]: terbaik[c] = [nilai, id]
	var urut := terbaik.values()
	urut.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	return urut.slice(0, 3).map(func(a: Array) -> String: return a[1])

func susunan() -> Array: return SUSUNAN      # [{id, n, t, bobot, jalan}]

## Menghabiskan poin yang tersisa menurut satu susunan, di atas simpul yang sudah ada. Hasil: jumlah tingkat yang dibuka.
func terapkan(nama: String) -> int:
	var i := SUSUNAN.find_custom(func(x: Dictionary) -> bool: return nama in [x.id, x.n])
	if i < 0: return 0
	var s: Dictionary = SUSUNAN[i]
	var sisa := poin()
	var banyak := 0
	var isi := {}
	var tujuan := {}
	for c: String in s.bobot:
		isi[c] = 0
		var dao := _data.keys().filter(func(id: String) -> bool: return _data[id].cabang == c and _data[id].j == "dao")
		dao.sort_custom(func(a: String, b: String) -> bool: return _data[a].at.x < _data[b].at.x)
		if dao: tujuan[c] = _jalan(dao[s.jalan[c]])
	for id: String in _punya: if isi.has(_data[id].cabang): isi[_data[id].cabang] += _punya[id] * harga(id)
	while sisa > 0 and isi:
		var c: String = isi.keys().reduce(func(a: String, b: String) -> String: return b if float(isi[b]) / s.bobot[b] < float(isi[a]) / s.bobot[a] else a)
		var id := _berikut(c, tujuan.get(c, []), sisa, s.bobot)
		if id == "":
			isi.erase(c)
			continue
		_ambil(id)
		isi[c] += harga(id)
		sisa -= harga(id)
		banyak += 1
	if banyak: _berubah()
	return banyak

## Jalan terpendek dari inti ke sebuah simpul di cabangnya.
static func _jalan(tuju: String) -> Array:
	var antre := [[tuju]]
	var lihat := {}
	while antre:
		var j: Array = antre.pop_front()
		for d: String in _data[j[0]].dari:
			if d == "inti": return j
			if _data.has(d) and not lihat.has(d):
				lihat[d] = true
				antre.append([d] + j)
	return []

## Bergantian antara melangkah ke dao dan mengambil simpul terbaik di sekitarnya, supaya poin sedikit pun langsung terasa.
func _berikut(c: String, tujuan: Array, sisa: int, bobot: Dictionary) -> String:
	var maju := ""
	for id: String in tujuan:
		if punya(id) == 0:
			var why := _halangan(id, sisa)
			if why == "": maju = id
			elif why.begins_with("Butuh"): return ""      # tabung untuk dao
			break
	var baik := ""
	for id: String in _data:
		if _data[id].cabang != c or _data[id].j == "dao" or _sia(id, bobot) or _halangan(id, sisa) != "": continue
		if _data[id].grup != "" and tujuan.any(func(t: String) -> bool: return t != id and _data[t].grup == _data[id].grup): continue      # saingannya menutup jalan ke dao
		if baik == "" or NILAI[_data[id].j] > NILAI[_data[baik].j]: baik = id
	return maju if maju != "" and (baik == "" or _terpakai % 2 == 0 or NILAI[_data[maju].j] >= NILAI[_data[baik].j]) else baik

## Simpul yang berbayar, atau yang menunggu unsur dan senjata di luar susunannya, tidak diambilkan untuk pemain.
static func _sia(id: String, bobot: Dictionary) -> bool:
	return _data[id].e.any(func(e: Variant) -> bool:
		if e is Dictionary: return e.get("jika", []).any(func(j: String) -> bool: return j.get_slice(":", 0) in ["unsur", "senjata"] and not bobot.has(j.get_slice(":", 1)))
		return e[1] is float and e[1] < 0.0)
