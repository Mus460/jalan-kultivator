extends "res://logic/sekte/modul.gd"
## Kejadian harian berpilihan. Isinya di logic/sekte/peristiwa/<tema>.gd, const P := {id: {...}}:
## judul, isi (baris adegan CERITA.md), siapa (penutur bawaan, "" = narasi), jika (syarat), di ("" | rumah | kota | daerah | jalan), bobot (0 = hanya lewat "nanti" atau paksa),
## jeda (hari sebelum boleh terulang), sekali, genting (membangunkan semedi), orang (melibatkan satu murid biasa, {murid}), anak ([tahap_umur], {anak}).
## Efek di baris atau pilihan selain milik GS.terap: kunci SEKTE ditulis langsung (tanpa bungkus "sekte"). uang dan barang dikali besar sekte; di teks tulis {u:120} dan {b:20}.
## uang/barang/prajurit negatif pada pilihan otomatis menjadi syarat dan harga di teks tombol; pada baris biasa diambil semampunya.
## {"acak": [[bobot, [baris]], ...]} diundi sekali saat kejadian masuk antrean, jadi memuat ulang tidak mengubahnya.
const TEMA := [preload("res://logic/sekte/peristiwa/rumah.gd"), preload("res://logic/sekte/peristiwa/murid.gd"), preload("res://logic/sekte/peristiwa/dagang.gd"),
	preload("res://logic/sekte/peristiwa/tetangga.gd"), preload("res://logic/sekte/peristiwa/kota.gd"), preload("res://logic/sekte/peristiwa/keluarga.gd"),
	preload("res://logic/sekte/peristiwa/perang.gd"), preload("res://logic/sekte/peristiwa/dewa.gd"), preload("res://logic/sekte/peristiwa/ganjil.gd")]
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const D := preload("res://logic/data.gd")
const SEKTE := ["uang", "barang", "orang", "kasih", "nanti", "nama", "hubungan", "resah", "setia", "calon", "ancam", "prajurit", "iman", "buka_topeng"]
const ANTRE_MAKS := 3
const PELUANG := 0.55
const JEDA := 48                 # hari, bila kejadian tidak menyebut jeda
const BASI := 8                  # kejadian ringan yang tidak sempat dilihat hilang sesudah sekian hari
const KALI: Array[Vector2] = [Vector2(27, 1.0), Vector2(39, 6.7), Vector2(57, 40.0), Vector2(84, 200.0)]      # tahap -> pengali uang, mengikuti ukuran pendapatan di RANCANGAN bagian 4

static var P := _gabung()
static func _gabung() -> Dictionary:
	var out := {}
	for t in TEMA: out.merge(t.P)
	return out

func baru() -> void: s = {"antre": [], "jalan": {}, "kini": {}, "nanti": {}, "sudah": {}, "tampil": 0}

func siap() -> void:             # simpanan dari versi yang kejadiannya sudah dihapus
	s.antre = s.antre.filter(func(e: Dictionary) -> bool: return P.has(e.get("id", "")))
	for id: String in s.nanti.keys(): if not P.has(id): s.nanti.erase(id)
	if not P.has(s.jalan.get("id", "")): s.jalan = {}

func harian(hari: int) -> void:
	if not Sekte.berdiri: return
	var di := _tempat()
	s.antre = s.antre.filter(func(e: Dictionary) -> bool: return (e.k or hari - e.hari < BASI or _boleh(e.id)) if e.p else hari - e.hari < BASI and (e.di in ["", "rumah"] or e.di in di))
	if s.antre.size() >= ANTRE_MAKS: return
	for id: String in s.nanti:
		if hari < s.nanti[id].hari or not _boleh(id): continue
		var n: Dictionary = s.nanti[id]
		s.nanti.erase(id)
		return _masuk(id, true, n)
	if Sekte.rng.randf() >= PELUANG: return
	var calon := P.keys().filter(func(id: String) -> bool:
		var e: Dictionary = P[id]
		return e.get("bobot", 1) > 0 and e.get("di", "") in di and (not Sekte.sedang_semedi() or e.get("genting", false) or not e.get("sekali", false)) and not s.nanti.has(id) and s.jalan.get("id", "") != id \
			and (not s.sudah.has(id) or not e.get("sekali", false) and hari - s.sudah[id] >= e.get("jeda", JEDA)) \
			and not s.antre.any(func(a: Dictionary) -> bool: return a.id == id))
	while not calon.is_empty():      # syarat baru diperiksa sesudah terundi supaya hari tetap murah
		var jumlah := 0
		for id: String in calon: jumlah += P[id].get("bobot", 1)
		var x := Sekte.rng.randi_range(1, jumlah)
		var i := 0
		while x > P[calon[i]].get("bobot", 1):
			x -= P[calon[i]].get("bobot", 1)
			i += 1
		if _boleh(calon[i]): return _masuk(calon[i], false)
		calon.remove_at(i)

## Kunci "di" yang berlaku di tempat pemain sekarang.
func _tempat() -> Array:
	if GS.peta == Wil.RUMAH: return ["", "rumah"]
	if not Wil.ada(GS.peta): return [""]
	return ["", "jalan", "kota" if Wil.kota(GS.peta) else "daerah"]

func _boleh(id: String) -> bool:
	var e: Dictionary = P[id]
	return GS.syarat(e.get("jika", "")) and (not e.get("orang", false) or not _orang().is_empty()) and (not e.has("anak") or not _anak(e.anak).is_empty())

func _orang() -> Array:          # murid biasa yang dewasa, sehat, dan sedang di rumah
	return Sekte.murid.semua().filter(func(m: Dictionary) -> bool: return m.tokoh == "" and m.asal != "anak" and m.luka <= 0 and Sekte.hari - m.lahir >= 18 * 24 \
		and not m.tugas.get_slice(":", 0) in ["misi", "perang", "karavan", "garnisun"])
func _anak(tahap: Array) -> Array: return Sekte.keluarga.anak().filter(func(a: Dictionary) -> bool: return a.tahap_umur in tahap)

## lama = {no, anak} dari kejadian sebelumnya, supaya rantai tetap tentang orang yang sama.
func _masuk(id: String, penting: bool, lama := {}, paksaan := false) -> void:
	var d: Dictionary = P[id]
	var e := {"id": id, "hari": Sekte.hari, "di": d.get("di", ""), "p": penting, "k": paksaan, "benih": Sekte.rng.randi(), "no": lama.get("no", -1), "anak": lama.get("anak", -1)}
	if d.get("orang", false) and Sekte.murid.satu(e.no).is_empty():
		if lama.get("no", -1) >= 0: return      # orangnya sudah pergi atau gugur: rantainya ikut putus
		var l := _orang()
		e.no = -1 if l.is_empty() else int(l[Sekte.rng.randi() % l.size()].no)
	if d.has("anak") and not _anak(d.anak).any(func(a: Dictionary) -> bool: return a.no == e.anak):
		var l := _anak(d.anak)
		e.anak = -1 if l.is_empty() else int(l[Sekte.rng.randi() % l.size()].no)
	if Sekte.sedang_semedi() and not d.get("genting", false) and not penting: return _sendiri(e)      # akhir rantai menunggu pemain pulang
	s.antre.append(e)
	if d.get("genting", false): Sekte.bangunkan(d.judul)
	Bus.sekte_berubah.emit()

## Ditinggal semedi: yang ringan dan bisa terulang diurus orang rumah dengan pilihan pertama yang aman.
func _sendiri(e: Dictionary) -> void:
	s.kini = {"no": e.no, "anak": e.anak}
	Sekte.kabar("Diurus orang rumah selagi kamu tidak ada: %s." % P[e.id].judul)
	_mainkan(_olah(P[e.id].isi, _rng(e), e))
	terap("usai", e.id)

func _mainkan(l: Array) -> void:
	for b: Dictionary in l:
		if b.has("jika") and b.has("isi"): _mainkan(b.isi if GS.syarat(b.jika) else b.get("lain", []))
		elif b.has("pilih"):
			var bisa: Array = b.pilih.filter(func(o: Dictionary) -> bool: return GS.syarat(o.get("jika", "")))
			var aman := bisa.filter(func(o: Dictionary) -> bool: return not _berbiaya(o.get("sekte", {})))
			if bisa.is_empty(): continue
			var o: Dictionary = (bisa if aman.is_empty() else aman)[0]
			GS.terap(o)
			_mainkan(o.get("isi", []))
		elif GS.syarat(b.get("jika", "")): GS.terap(b)

static func _berbiaya(e: Dictionary) -> bool:
	return e.get("uang", 0) < 0 or e.get("prajurit", 0) < 0 or e.has("ancam") or e.get("barang", {}).values().any(func(n: int) -> bool: return n < 0)

func antre() -> Array: return s.antre

## Kejadian berikut yang cocok dengan tempat pemain, atau {}. -> {id, judul, siapa, di, genting, isi}; putar dengan Bus.adegan.emit("", isi).
## Yang belum dijawab (adegan ditutup, permainan dimatikan) dikembalikan lagi sampai terjawab.
func ambil() -> Dictionary:
	if s.jalan.is_empty():
		var di := _tempat()
		for e: Dictionary in s.antre:
			if not e.k and (s.tampil == Sekte.hari or not e.di in di or not _boleh(e.id)): continue
			s.antre.erase(e)
			s.jalan = e
			s.tampil = Sekte.hari
			s.kini = {"no": e.no, "anak": e.anak}
			break
	if s.jalan.is_empty(): return {}
	var d: Dictionary = P[s.jalan.id]
	return {"id": s.jalan.id, "judul": d.judul, "siapa": d.get("siapa", ""), "di": d.get("di", ""), "genting": d.get("genting", false),
		"isi": _olah(d.isi, _rng(s.jalan), s.jalan) + [{"sekte": {"usai": s.jalan.id}}]}

func paksa(id: String) -> void:
	if not P.has(id): return push_warning("peristiwa tidak dikenal: " + id)
	s.nanti.erase(id)
	if s.jalan.get("id", "") == id or s.antre.any(func(e: Dictionary) -> bool: return e.id == id): return
	while s.antre.size() >= ANTRE_MAKS: s.antre.remove_at(maxi(0, s.antre.find_custom(func(e: Dictionary) -> bool: return not e.p)))
	_masuk(id, true, {}, true)

func _rng(e: Dictionary) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = int(e.benih)
	return r

# ---------- menyiapkan naskah ----------
func _olah(l: Array, r: RandomNumberGenerator, e: Dictionary) -> Array:
	var out := []
	for b: Variant in l:
		if b is String: b = {"t": b}
		if b.has("acak"):
			var x := r.randi_range(1, b.acak.reduce(func(n: int, a: Array) -> int: return n + a[0], 0))
			for a: Array in b.acak:
				x -= a[0]
				if x <= 0:
					out.append_array(_olah(a[1], r, e))
					break
			continue
		var d := _baris(b, e, false)
		if d.has("t") and not d.has("w"): d.w = P[e.id].get("siapa", "")
		if d.get("w", "") == "@pasangan": d.w = GS.pasangan
		for k in ["isi", "lain"]: if d.has(k): d[k] = _olah(d[k], r, e)
		if d.has("pilih"):
			d.pilih = d.pilih.map(func(o: Dictionary) -> Dictionary:
				var p := _baris(o, e, true)
				if p.has("isi"): p.isi = _olah(p.isi, r, e)
				return p)
		out.append(d)
	return out

## Salin satu baris: kunci SEKTE dibungkus, angka dikali besar sekte, teks diisi nama.
func _baris(b: Dictionary, e: Dictionary, pilihan: bool) -> Dictionary:
	var d := b.duplicate()
	if d.has("t"): d.t = _teks(d.t, e)
	var x := {}
	for k: String in SEKTE:
		if not d.has(k): continue
		var v: Variant = d[k]
		d.erase(k)
		match k:
			"uang": v = uang(v)
			"prajurit": v = banyak(v)
			"barang":
				v = v.duplicate()
				for i: String in v: v[i] = banyak(v[i])
			"hubungan":      # sekte yang sudah bubar tidak punya perasaan
				v = v.duplicate()
				for f: String in v.keys(): if not f in Sekte.faksi.daftar(): v.erase(f)
				if v.is_empty(): continue
			"calon":
				v = v.merged({"lahir": Sekte.hari - v.umur * 24})
				v.erase("umur")
			"ancam": if not v.faksi in Sekte.faksi.daftar(): continue
		x[k] = v
	if pilihan:
		var perlu := [d.jika] if d.get("jika", "") != "" else []
		var harga := []
		if x.get("uang", 0) < 0:
			perlu.append("sekte:kas:%d" % -x.uang)
			harga.append(_angka(-x.uang) + " spirit stone")
		for i: String in x.get("barang", {}):
			if x.barang[i] >= 0: continue
			perlu.append("sekte:punya:%s:%d" % [i, -x.barang[i]])
			harga.append("%d %s" % [-x.barang[i], D.ITEMS[i].name])
		if x.get("prajurit", 0) < 0:
			perlu.append("sekte:prajurit:%d" % -x.prajurit)
			harga.append("%d prajurit" % -x.prajurit)
		if not perlu.is_empty(): d.jika = " & ".join(perlu)
		if not harga.is_empty(): d.t += "  (%s)" % ", ".join(harga)
	var hasil := _ringkas(x, e)
	if hasil != "": x.kabar = "%s: %s" % [P[e.id].judul, hasil]
	if pilihan: x.usai = e.id
	if not x.is_empty(): d.sekte = x
	return d

## Akibat dalam satu kalimat, supaya pemain melihat apa yang berubah.
func _ringkas(x: Dictionary, e: Dictionary) -> String:
	var out := []
	if x.has("uang"): out.append("kas %s%s" % ["+" if x.uang > 0 else "-", _angka(absi(x.uang))])
	for i: String in x.get("barang", {}): out.append("%s %+d" % [D.ITEMS[i].name, x.barang[i]])
	for k: Array in [["nama", "nama baik"], ["setia", "setia semua murid"], ["resah", "keresahan"], ["prajurit", "prajurit"], ["iman", "iman"]]: if x.has(k[0]): out.append("%s %+d" % [k[1], x[k[0]]])
	for f: String in x.get("hubungan", {}): out.append("hubungan %s %+d" % [Sekte.faksi.info(f).nama, x.hubungan[f]])
	if x.has("orang"):
		var o: Dictionary = x.orang
		var n := _teks("{murid}", e)
		for k: Array in [["setia", "setia"], ["bakat", "bakat"], ["jasa", "jasa"]]: if o.has(k[0]): out.append("%s %s %+d" % [k[1], n, o[k[0]]])
		if o.has("luka"): out.append("%s terluka %d hari" % [n, o.luka])
		if o.has("pergi"): out.append("%s pergi" % n)
	if x.has("kasih"): out.append("kasih %s %+d" % [_teks("{anak}", e), x.kasih])
	if x.has("calon"): out.append("ada calon murid di gerbang")
	if x.has("buka_topeng"): out.append("penyamaranmu terbuka")
	if x.has("ancam"): out.append("serangan sedang menuju ke sini")
	return ", ".join(out)

func _teks(t: String, e: Dictionary) -> String:
	if not "{" in t: return t
	for p: String in ["{u:", "{b:"]:
		while p in t:
			var i := t.find(p)
			var j := t.find("}", i)
			var n := int(t.substr(i + 3, j - i - 3))
			t = t.substr(0, i) + (_angka(uang(n)) if p == "{u:" else str(banyak(n))) + t.substr(j + 1)
	var murid: Dictionary = Sekte.murid.satu(e.no) if "{murid}" in t else {}
	var anak: Array = Sekte.keluarga.anak().filter(func(a: Dictionary) -> bool: return a.no == e.anak) if "{anak}" in t else []
	return t.replace("{murid}", murid.get("nama", "seorang murid")).replace("{anak}", "anakmu" if anak.is_empty() else anak[0].nama) \
		.replace("{pasangan}", D.NPCS.get(GS.pasangan, {}).get("name", "pasanganmu")).replace("{sekte}", Sekte.nama)

static func kali(tahap: int) -> float:
	for i in range(1, KALI.size()):
		if tahap < KALI[i].x: return exp(remap(maxf(tahap, KALI[0].x), KALI[i - 1].x, KALI[i].x, log(KALI[i - 1].y), log(KALI[i].y)))
	return KALI[-1].y
static func _bulat(x: float) -> int:      # dua angka penting
	var p := pow(10.0, maxf(0.0, floorf(log(maxf(absf(x), 1.0)) / log(10.0)) - 1.0))
	return roundi(roundf(x / p) * p)
static func uang(n: int) -> int: return _bulat(n * kali(GS.stage))
static func banyak(n: int) -> int: return _bulat(n * pow(kali(GS.stage), 0.4))      # gudang dan barak tumbuh jauh lebih pelan daripada kas
static func _angka(n: int) -> String:
	var t := str(n)
	for i in range(t.length() - 3, 0, -3): t = t.insert(i, ".")
	return t

# ---------- akibat ----------
func terap(k: String, v: Variant) -> bool:
	match k:
		"peristiwa": paksa(v)
		"usai":
			s.sudah[v] = Sekte.hari
			if s.jalan.get("id", "") == v: s.jalan = {}
		"nanti": for id: String in v: s.nanti[id] = {"hari": Sekte.hari + v[id], "no": s.kini.get("no", -1), "anak": s.kini.get("anak", -1)}
		"uang":
			if v > 0: Sekte.kas.masuk(v, "cerita")
			else: Sekte.kas.bayar(mini(-v, Sekte.kas.isi()), "cerita")
		"barang":
			for i: String in v:
				if v[i] > 0: Sekte.kas.terap("gudang", {i: v[i]})      # yang tidak muat masuk tas pemain
				else: Sekte.kas.bayar_bahan({i: mini(-v[i], _punya(i))}, "cerita")
		"orang": _ubah_orang(v)
		"kasih": for a: Dictionary in Sekte.keluarga.anak(): if a.no == s.kini.get("anak", -1): a.kasih = clampi(a.kasih + v, 0, 100)
		_: return false
	return true

func _ubah_orang(v: Dictionary) -> void:
	var no: int = s.kini.get("no", -1)
	var m: Dictionary = Sekte.murid.satu(no)
	if m.is_empty(): return
	m.setia = clamp(m.setia + v.get("setia", 0), 0, 100)
	m.bakat = clampi(m.bakat + v.get("bakat", 0), 1, 100)
	if v.has("jasa"): Sekte.murid.tambah_jasa(no, v.jasa)
	if v.has("luka"): Sekte.murid.lukai(no, v.luka)
	if v.has("riwayat"): Sekte.murid.tulis(no, v.riwayat)
	if v.get("pergi", false): Sekte.murid.pergi(no)

func _punya(i: String) -> int: return Sekte.kas.gudang(i) + GS.item_count(i)

## peristiwa:<id> sudah selesai | punya:<barang> gudang dan tas | tokoh:<npc> murid cerita yang masih bersama kita | tetangga:<faksi> masih berdiri dan tidak berperang dengan kita | bertopeng sedang menyamar
func hitung(apa: String) -> int:
	if apa == "bertopeng": return int(not Sekte.samar.topeng().is_empty())
	var b := apa.split(":")
	if b.size() != 2: return -1
	match b[0]:
		"peristiwa": return int(s.sudah.has(b[1]))
		"punya": return _punya(b[1])
		"tokoh": return int(Sekte.murid.semua().any(func(m: Dictionary) -> bool: return m.tokoh == b[1]))
		"tetangga": return int(b[1] in Sekte.faksi.daftar() and not Sekte.faksi.status(b[1]) in ["perang", "lebur", "runtuh"])
	return -1

func periksa() -> Array[String]:
	var out: Array[String] = []
	if s.antre.size() > ANTRE_MAKS: out.append("antre %d" % s.antre.size())
	for e: Dictionary in s.antre: if not P.has(e.id): out.append("asing " + e.id)
	for id: String in s.nanti: if not P.has(id): out.append("nanti asing " + id)
	return out
