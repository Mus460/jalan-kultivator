extends SceneTree
## ./run.sh headless -s res://tests/uji_pembeli.gd
## Isi dunia dagang: id sah, panjang kalimat, isian {b} {n} {h} yang tepat, arti isyarat, jumlah dan sebaran langganan, dan saingan yang selalu punya dagangan di kotanya.
## Sesudah data, tiap langganan dijalani dari kunjungan pertama sampai terakhir lewat lapak sungguhan.
const Barang := preload("res://logic/sekte/data/barang.gd")
const Data := preload("res://logic/sekte/data/pembeli.gd")
const ISIAN := {"mahal": [], "miskin": ["h"], "lihat": ["b"], "relakan": ["b"], "pergi": [], "ketahuan": ["b"], "bual": ["b"], "puji": ["b"], "puji_gagal": [], "bonus": [], "bonus_gagal": []}      # yang tidak disebut boleh ketiganya
const RAUT_MUKA := "(?i)\\b(senyum\\w*|tersenyum|muka\\w*|wajah\\w*|cemberut)\\b"      # gerak tubuh tidak boleh bertentangan dengan raut
const SEGMEN := ["w73", "w83", "w33", "w43", "w75", "w71", "w13", "w11", "w31", "w45", "w26"]
var gagal := 0
var semua := {}
var gs: Node
var sek: Node
var l: RefCounted

func cek(c: bool, t: String) -> void:
	if c: return
	gagal += 1
	if gagal <= 40: print("GAGAL ", t)

func _initialize() -> void: run.call_deferred()
func run() -> void:
	await process_frame
	gs = root.get_node("GS")
	sek = root.get_node("Sekte")
	gs.save_path = "user://save_uji_pembeli_%d.json" % OS.get_process_id()
	l = sek.lapak
	_ucapan()
	_langganan()
	_lain()
	_jalani()
	for f in ["", ".bak", ".tmp"]: if FileAccess.file_exists(gs.save_path + f): DirAccess.remove_absolute(ProjectSettings.globalize_path(gs.save_path + f))
	print("LULUS" if gagal == 0 else "GAGAL %d" % gagal)
	quit(mini(gagal, 1))

func _teks(di: String, t: String, maks: int) -> void:
	cek(t.length() in range(1, maks + 1), "%s: %d huruf: %s" % [di, t.length(), t.left(60)])
	cek(not "—" in t and not "–" in t and t == t.strip_edges() and not "  " in t, "%s: tanda baca: %s" % [di, t.left(60)])
	var m := RegEx.create_from_string("(?i)\\b(kau(?!s\\b)\\w*|gue|lo|anjir|wkwk|saya|anda)\\b").search(t)
	cek(m == null, "%s: kata '%s'" % [di, m.get_string() if m else ""])
	cek(not semua.has(t), "%s: kalimat kembar dengan %s: %s" % [di, semua.get(t, ""), t.left(60)])
	semua[t] = di

func _isian(di: String, t: String, boleh: Array) -> void:
	for m: RegExMatch in RegEx.create_from_string("\\{([^}]*)\\}").search_all(t): cek(m.get_string(1) in boleh, "%s: isian %s: %s" % [di, m.get_string(), t.left(60)])

## Kunci yang bisa benar-benar terdengar dari satu watak menurut aturan lapak.gd.
func _terdengar(w: String, k: String) -> bool:
	var x: Dictionary = Data.WATAK[w]
	if k.is_valid_int(): return int(k) >= maxi(0, x.kata) and int(k) <= mini(4, 4 + x.kata)
	if k == "puji": return x.puji[0] > 0
	if k == "puji_gagal": return x.puji[0] <= 0 or w == "ahli"
	if k in ["bonus", "bonus_gagal"]: return (x.bonus[0] > 0) == (k == "bonus")
	return true

## Batas gerak, badan, dan kiat = dua baris di kolom layar tawar-menawar.
func _ucapan() -> void:
	var u: Dictionary = Data.UCAP
	var dengar := {}
	for w: String in Data.WATAK:
		for k: String in u.umum:
			if u[w].has(k): cek(_terdengar(w, k), "%s.%s tidak pernah terdengar" % [w, k])
			if _terdengar(w, k): for t: String in u[w].get(k, u.umum[k]): dengar[t] = true
		cek(u[w].buka.size() >= 5 and u[w].laku.size() >= 3 and u[w].pergi.size() >= 3, w + ": terlalu sedikit")
	for w: String in u:
		for k: String in u[w]:
			for t: String in u[w][k]:
				var di := "%s.%s" % [w, k]
				if w == "pendiam" and k.is_valid_int():      # si pendiam mengulang kalimat yang sama di semua pita, supaya ucapannya tidak membocorkan apa pun
					cek(u[w][k] == u[w]["0"], di + " membocorkan perasaannya")
					semua.erase(t)
				_teks(di, t, 110)
				_isian(di, t, ISIAN.get(k, ["b", "n", "h"]))
				if k == "buka" and w != "umum": cek("{h}" in t, di + ": tawaran tanpa harga: " + t)
	cek(dengar.size() >= 300, "ucapan yang bisa terdengar cuma %d" % dengar.size())
	cek(Data.UCAP_KERJA.keys() == Data.KERJA.keys(), "UCAP_KERJA harus lengkap")
	for k: String in Data.UCAP_KERJA: for c: String in Data.UCAP_KERJA[k]:
		cek(c in ["buka", "laku", "lihat"], "%s.%s bergantung watak" % [k, c])
		for t: String in Data.UCAP_KERJA[k][c]:
			_teks("%s.%s" % [k, c], t, 110)
			_isian("%s.%s" % [k, c], t, ISIAN.get(c, ["b", "n", "h"]) if c != "laku" else [])
			if c == "buka": cek("{h}" in t and "{n}" in t, "%s: tawaran tanpa harga atau jumlah: %s" % [k, t])
	for p in Data.GERAK.size():
		cek(Data.GERAK[p].size() >= 6, "gerak %d" % p)
		for t: String in Data.GERAK[p]:
			_teks("gerak %d" % p, t, 60)
			cek(RegEx.create_from_string(RAUT_MUKA).search(t) == null, "gerak menyebut raut: " + t)
	for p in Data.BADAN.size(): for t: String in Data.BADAN[p]: _teks("badan %d" % p, t, 60)
	for w: String in Data.WATAK:
		for t: String in Data.WATAK[w].ciri: _teks("ciri " + w, t, 90)
		_teks("kiat " + w, Data.WATAK[w].kiat, 90)
	print("%d ucapan watak terdengar, %d ucapan pekerjaan" % [dengar.size(), Data.UCAP_KERJA.values().reduce(func(n: int, x: Dictionary) -> int: return n + x.values().reduce(func(m: int, a: Array) -> int: return m + a.size(), 0), 0)])

func _langganan() -> void:
	var kota := {}
	var nama := {}
	var Art_: Node = root.get_node("Art")
	cek(Data.LANGGANAN.size() >= 40, "baru %d langganan" % Data.LANGGANAN.size())
	for id: String in Data.LANGGANAN:
		var x: Dictionary = Data.LANGGANAN[id]
		cek(not nama.has(x.nama), id + ": nama kembar")
		nama[x.nama] = true
		cek(x.kabar.size() >= 5 and x.tutup.size() >= 2 and Art_.has(x.rupa), id + ": cerita kurang atau gambar tidak ada")
		cek(x.nama.length() <= 26, id + ": nama terlalu panjang")
		for s: String in x.suka: cek(Barang.dagang(s) or Barang.B.values().any(func(b: Array) -> bool: return b[1] == s and b[2] > 0), "%s: suka %s" % [id, s])
		_teks(id + ".ciri", x.ciri, 120)
		for i in x.kabar.size():
			var b: Dictionary = x.kabar[i]
			for k: String in b: if k != "butuh": _teks("%s.%d.%s" % [id, i, k], b[k], 240)
			if b.get("butuh", false): cek(i >= 2 and i < x.kabar.size() - 1, id + ": susah di babak yang salah")
			if b.has("t_bantu"): cek(i > 0 and x.kabar.slice(0, i).any(func(c: Dictionary) -> bool: return c.get("butuh", false)), id + ": t_bantu sebelum pernah susah")
			if b.has("t_tipu"): cek(i > 0, id + ": belum sempat ditipu")
		for t: String in x.tutup: _teks(id + ".tutup", t, 200)
		for k: String in x.kota: kota[k] = kota.get(k, 0) + 1
		var d: String = x.dari      # rantai kenalan harus berawal dari orang yang datang sendiri, dan kotanya terjangkau
		for i in 5: if d != "": d = Data.LANGGANAN[d].dari
		cek(d == "", id + ": kenalan berputar")
	for k: String in SEGMEN: cek(kota.get(k, 0) >= 4 and Data.LANGGANAN.values().any(func(x: Dictionary) -> bool: return x.dari == "" and k in x.kota), "%s cuma punya %d langganan" % [k, kota.get(k, 0)])
	cek(SEGMEN.size() == l.KOTA.size() and l.KOTA.all(func(k: String) -> bool: return k in SEGMEN), "daftar kota berubah")
	print("%d langganan: %s" % [Data.LANGGANAN.size(), kota])

func _lain() -> void:
	for p: Dictionary in Data.PEMESAN:
		_teks(p.nama, p.teks, 170)
		_isian(p.nama, p.teks, ["b", "n"])
		cek("{b}" in p.teks and "{n}" in p.teks and p.nama.length() <= 28, p.nama + ": pesanan tidak menyebut barang atau jumlah")
	cek(Data.PEMESAN.size() >= 30, "pemesan kurang")
	for id: String in Data.SAINGAN:
		var g: Dictionary = Data.SAINGAN[id]
		cek(g.sindir.size() >= 4 and g.langkah in range(1, 20), id + ": sindiran kurang")
		for t: String in g.sindir + [g.menang, g.kalah]: _teks(id, t, 170)
		for k: String in l.KOTA if g.kota.is_empty() else g.kota:
			cek(k in l.KOTA and (g.barang.is_empty() or sek.pasar.barang(k).any(func(b: String) -> bool: return b in g.barang)), "%s tidak punya dagangan di %s" % [id, k])

## Lapak sungguhan: tiap langganan datang, dilayani, dan bercerita berurutan sampai babak penutup.
func _jalani() -> void:
	gs.new_game("api", 11)
	gs.playing = false
	gs.bendera.benua = true
	gs.stage = 39
	sek.berdiri = true
	sek.hari = 1
	for id: String in Data.LANGGANAN:
		var x: Dictionary = Data.LANGGANAN[id]
		if x.dari != "": l._kenali(x.dari).akrab = maxi(30, l.kenal(x.dari).akrab)
		gs.peta = x.kota[0]
		var dapat := []
		for i in x.kabar.size() + 1:
			sek.hari += 3
			l.harian(sek.hari)
			cek(l._mau_datang(id, gs.peta), "%s tidak mau datang ke %s" % [id, gs.peta])
			l.s.sesi = {"kota": gs.peta, "hari": sek.hari, "ms": 0, "pas": false, "barang": [{"id": "teh", "harga": l.pantas(gs.peta, "teh"), "gudang": false, "awal": 200, "sisa": 200, "laku": 0, "bonus": 0}], "dana": 4000,
				"aktif": -1, "target": 0, "uang": 0, "laba": 0, "nama": 0, "laku": 0, "puas": 0, "lewat": 0, "orang": []}
			for o: Dictionary in l._undi_orang(gs.peta, 4000): if l.s.sesi.orang.is_empty():
				o.merge({"langganan": id, "kerja": x.kerja, "watak": x.watak, "nama": x.nama, "rupa": x.rupa, "dana": 600, "tiba": 0}, true)
				l.s.sesi.orang.append(o)
			l.maju(1.0)
			if l.antrean().is_empty():
				cek(false, id + ": tidak antre")
				break
			l.layani(0)
			var t: Dictionary = l.tampak(0)
			dapat.append(t.cerita)
			cek(not "{" in t.teks + t.cerita + t.gerak + t.badan, "%s: isian tertinggal: %s" % [id, t.teks])
			cek(l.setuju().hasil == "laku", id + ": tidak membeli")
			l.tutup()
		cek(dapat.size() == x.kabar.size() + 1 and dapat[0] == x.kabar[0].t and dapat[-1] in x.tutup and dapat.all(func(t: String) -> bool: return dapat.count(t) == 1), id + ": urutan cerita")
		gs.inv.erase("teh")
	for t: String in l.periksa(): cek(false, t)
