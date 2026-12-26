extends "res://logic/sekte/modul.gd"
## Bangunan sekte di peta rumah: letak, antrean tukang, perawatan, kerusakan, hasil harian, dan pesanan bengkel.
## s.b = [{no, id, x, y, lv, sisa, rusak, pindah}]; lv 0 = belum pernah jadi. sisa > 0 = sedang dikerjakan (baru, naik, atau pindah).
## s.rapi = nomor yang baru dipindah "Rapikan sekte": tinggal perancahnya, besok dibuka; kerjanya jalan terus.
const Denah := preload("res://logic/sekte/data/denah.gd")
const OTOMATIS := Vector2i(-1, -1)      # letak dipilihkan denah
const D := preload("res://logic/sekte/data/bangunan.gd")
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const Barang := preload("res://logic/sekte/data/barang.gd")
const KEMBALI := 0.4          # bagian biaya yang kembali saat dibongkar
const LUPA_MAKS := 0.5        # kerusakan paling parah karena tidak dirawat; produksi tidak pernah mati total
const PESANAN_MAKS := 12
const JALUR := {"racik": "alkimia", "tempa": "tempa", "tenun": "tenun"}
## barang -> [jalur, bahan]. Harga jual paling banyak 1,8 x harga bahan (RANCANGAN bagian 4), dijaga test_wilayah.gd.
const RESEP_DASAR := {
	"p_heal": ["racik", {"herb": 3}], "p_qi": ["racik", {"herb": 1, "lotus": 1}], "p_luka": ["racik", {"herb": 10, "lotus": 3}],
	"p_heal2": ["racik", {"core": 1, "lotus": 4, "herb": 6}], "p_qi2": ["racik", {"core": 2, "lotus": 5}], "p_latih": ["racik", {"core2": 1, "herb": 8}],
	"p_latih2": ["racik", {"core3": 2, "lotus": 10}], "p_akar": ["racik", {"core4": 1, "akar_giok": 2, "lotus": 10}], "p_umur": ["racik", {"core4": 1, "core3": 2, "embun_awan": 1}],
	"ped1": ["tempa", {"ore": 4, "kayu": 1}], "ped2": ["tempa", {"ore": 10, "core": 2}], "ped3": ["tempa", {"ore": 20, "core2": 3}],
	"ped4": ["tempa", {"ore": 10, "core4": 2, "inti_besi": 2}], "ped5": ["tempa", {"core5": 3, "inti_besi": 3}],
	"jim1": ["tempa", {"kertas": 3, "tinta": 1}], "jim2": ["tempa", {"giok": 3, "tinta": 2}], "jim3": ["tempa", {"giok": 4, "core3": 2}], "jim4": ["tempa", {"giok": 5, "debu_bintang": 3, "core4": 2}],
	"formasi": ["tempa", {"kertas": 8, "tinta": 4, "giok": 1}],
	"jub1": ["tenun", {"kulit": 4}], "jub2": ["tenun", {"kulit": 13}], "jub3": ["tenun", {"sutra": 10}], "jub4": ["tenun", {"sutra": 20, "core4": 1}],
	"jub5": ["tenun", {"sutra": 30, "core4": 1, "core5": 2}], "panji": ["tenun", {"sutra": 5, "kayu": 4}],
}
static var RESEP := _resep()
static func _resep() -> Dictionary:
	var out := RESEP_DASAR.duplicate(true)
	for a: String in preload("res://logic/jurus/senjata.gd").AWALAN: for i in range(1, 6): out[a + str(i)] = RESEP_DASAR["ped%d" % i].duplicate(true)
	return out

var _ingat := {}              # hitungan efek; dibuang tiap ada yang berubah karena murid menanyakannya ratusan kali sehari

func _init() -> void: Bus.sekte_berubah.connect(_lupa)
func _lupa() -> void: _ingat.clear()

func baru() -> void:
	s = {"no": 1, "b": [], "antre": [], "spawn": [], "sisa": {}, "pesan": [], "rapi": []}
	_lupa()

func muat(d: Dictionary) -> void:
	super(d)
	s.b = s.b.filter(func(b: Dictionary) -> bool: return D.B.has(b.id))
	var hidup: Array = s.b.map(func(b: Dictionary) -> int: return b.no)
	s.antre = s.antre.filter(func(n: int) -> bool: return n in hidup)
	s.pesan = s.pesan.filter(func(p: Dictionary) -> bool: return RESEP.has(p.id))
	s.rapi = s.rapi.filter(func(n: int) -> bool: return n in hidup)
	_lupa()

# ---------- membaca ----------
func daftar() -> Array: return s.b
func satu(no: int) -> Dictionary:
	for b: Dictionary in s.b: if b.no == no: return b
	return {}
func lv(id: String) -> int:
	var n := 0
	for b: Dictionary in s.b: if b.id == id: n = maxi(n, b.lv)
	return n
func jumlah(id: String) -> int: return s.b.filter(func(b: Dictionary) -> bool: return b.id == id and b.lv > 0).size()
func jari() -> int: return 22 + 7 * lv("aula")
## Berapa bangunan yang bisa dikerjakan sekaligus; sisanya menunggu di antrean.
func tukang() -> int: return 2 + lv("aula") / 2
func di_rumah() -> bool: return World.peta == Wil.RUMAH and World.ready_data()
func nama(b: Dictionary) -> String: return D.B[b.id][0]

func butuh_petugas(no: int) -> int:
	var b := satu(no)
	return 0 if b.is_empty() else D.B[b.id][8] * b.lv
func petugas(no: int) -> int: return _petugas().get(str(no), 0)
func _petugas() -> Dictionary:
	if not _ingat.has("petugas"):
		var out := {}
		for m: Dictionary in Sekte.murid.semua():
			var t: String = m.tugas
			if m.luka > 0 or not t.begins_with("b:"): continue
			t = t.substr(2)
			out[t] = out.get(t, 0) + 1
		_ingat.petugas = out
	return _ingat.petugas

## Bagian kemampuan yang jalan: 0 saat belum jadi atau dipindah, berkurang oleh kerusakan dan petugas yang kurang.
func daya_kerja(b: Dictionary) -> float:
	if b.lv < 1 or b.pindah: return 0.0
	var perlu: int = D.B[b.id][8] * b.lv
	return (1.0 - b.rusak) * (1.0 if perlu == 0 else minf(1.0, float(_petugas().get(str(b.no), 0)) / perlu))

func efek(apa: String) -> float: return _efek().get(apa, 0.0)
func _efek() -> Dictionary:
	if not _ingat.has("efek"):
		var out := {}
		for b: Dictionary in s.b:
			var k := daya_kerja(b)
			for e: String in D.B[b.id][10]: out[e] = out.get(e, 0.0) + D.nilai_efek(b.id, e, b.lv) * k
		_ingat.efek = out
	return _ingat.efek

# ---------- letak ----------
func _tolak(why: String) -> Dictionary: return {"ok": false, "why": why}
func _tapak(id: String, p: Vector2i) -> Rect2i: return Rect2i(p, Vector2i(D.B[id][2][0], D.B[id][2][1]))

## petak OTOMATIS = letak menurut denah, boleh dari mana saja; petaknya ikut di jawaban.
func boleh(id: String, petak := OTOMATIS) -> Dictionary:
	if not D.B.has(id): return _tolak("Bangunan itu tidak ada")
	if not Sekte.berdiri: return _tolak("Sektemu belum berdiri")
	if lv("aula") < D.B[id][4]: return _tolak("Butuh Main Hall tingkat %d dulu" % D.B[id][4])
	if s.b.filter(func(b: Dictionary) -> bool: return b.id == id).size() >= D.B[id][5]: return _tolak("%s sudah sebanyak yang boleh" % D.B[id][0])
	var c := _cukup(D.biaya(id, 1))
	if petak != OTOMATIS: return boleh_tempat(id, petak) if c.ok else c
	var t := letak(id)
	if t.ok: t.merge(c, true)
	return t

## Tingkat Main Hall yang lahannya memuat tapak itu.
func butuh_aula(id: String, petak: Vector2i) -> int:
	var r := _tapak(id, petak)
	var d := 0.0
	for v: Vector2i in [r.position, r.end - Vector2i.ONE, Vector2i(r.position.x, r.end.y - 1), Vector2i(r.end.x - 1, r.position.y)]: d = maxf(d, Denah.jauh(v))
	return maxi(0, ceili((d - 22.0) / 7.0))

## Petak denah kosong berikutnya untuk jenis itu. Petak denah selalu sah tanpa melihat peta (dijaga test_denah.gd).
## Bila ada yang tertimpa bangunan buatan tangan dan tidak ada petak lain, dicarikan tempat rapi terdekat; itu perlu petanya terbuka.
func letak(id: String) -> Dictionary:
	var isi: Array[Rect2i] = []
	for b: Dictionary in s.b: isi.append(_tapak(b.id, Vector2i(b.x, b.y)))
	var perlu := 99
	var tertimpa := false
	for p: Vector2i in Denah.slot(id):
		var r := _tapak(id, p)
		if r in isi: continue
		if isi.any(func(t: Rect2i) -> bool: return r.grow(1).intersects(t)): tertimpa = true
		elif butuh_aula(id, p) > lv("aula"): perlu = mini(perlu, butuh_aula(id, p))
		else: return {"ok": true, "why": "", "petak": p}
	if tertimpa and di_rumah():
		var p := _dekat_rapi(id, isi)
		if p != OTOMATIS: return {"ok": true, "why": "", "petak": p}
	if perlu < 99: return _tolak("Petak berikutnya butuh Main Hall tingkat %d" % perlu)
	return _tolak("Petaknya tertimpa bangunan lain. Rapikan sekte dulu" if tertimpa else "%s sudah sebanyak yang boleh" % D.B[id][0])

## Tempat kosong terdekat dari alun-alun di luar jalan dan, bila bisa, di luar petak denah lain. OTOMATIS = tidak ada.
func _dekat_rapi(id: String, isi: Array[Rect2i]) -> Vector2i:
	var susun := Denah.susun()
	for hindari: Dictionary in [susun.petak, {}]:
		for r in range(10, jari()):
			for k in r * 4:
				var p := Denah.PUSAT + Vector2i((Vector2.from_angle(TAU * k / (r * 4) + PI * 0.5) * r).round()) - Vector2i(D.B[id][2][0], D.B[id][2][1]) / 2
				var t := _tapak(id, p)
				if butuh_aula(id, p) > lv("aula") or isi.any(func(q: Rect2i) -> bool: return t.grow(1).intersects(q)): continue
				if Denah.isi(t).all(func(v: Vector2i) -> bool: return not susun.jalan.has(v) and not hindari.has(v)) and _lapang(t): return p
	return OTOMATIS

## Tanah di luar denah: tidak ada orang, urat roh, air, tebing, atau bangunan selain bangunan sekte sendiri (itu sudah diperiksa pemanggilnya).
func _lapang(r: Rect2i) -> bool:
	if not World.inside(r.position - Vector2i.ONE) or not World.inside(r.end): return false
	if _titik().any(func(p: Vector2) -> bool: return p != Vector2.ZERO and r.grow(1).has_point(World.tile(p))): return false
	return Denah.isi(r).all(func(t: Vector2i) -> bool:
		var i := t.y * World.N + t.x
		return not World.cliff[i] and World.base_water[i] <= 0.05 and (not World.solid[i] or s.b.any(func(b: Dictionary) -> bool: return _tapak(b.id, Vector2i(b.x, b.y)).has_point(t))))

## Hanya soal tempat. kecuali = nomor bangunan yang sedang dipindah.
func boleh_tempat(id: String, petak: Vector2i, kecuali := -1) -> Dictionary:
	if s.spawn.is_empty(): return _tolak("Lahannya belum pernah kamu lihat. Datang dulu ke Cloudrest Peak")
	var r := _tapak(id, petak)
	var halaman := r.grow(1)
	var sp := Vector2i(s.spawn[0], s.spawn[1])
	for v: Vector2i in [r.position, r.end - Vector2i.ONE, Vector2i(r.position.x, r.end.y - 1), Vector2i(r.end.x - 1, r.position.y)]:
		if v.distance_to(sp) > jari(): return _tolak("Di luar lahan sekte. Naikkan Main Hall supaya lahannya meluas")
	var lama := Rect2i()
	for b: Dictionary in s.b:
		var t := _tapak(b.id, Vector2i(b.x, b.y))
		if b.no == kecuali: lama = t
		elif halaman.intersects(t): return _tolak("Terlalu rapat dengan %s. Sisakan satu petak buat jalan" % nama(b))
	if r.grow(3).has_point(sp): return _tolak("Ini tempat orang datang dan pergi, jangan ditutup")
	if not di_rumah(): return _tolak("Pulang dulu ke Cloudrest Peak, lahannya harus dilihat langsung")
	if not World.inside(halaman.position) or not World.inside(halaman.end - Vector2i.ONE): return _tolak("Terlalu dekat ke tepi gunung")
	return _periksa_tanah(r, lama)

func _titik() -> Array: return [World.gerbang] + World.tempat.values() + World.bos.values() + World.crystals + (World.warga + World.npcs).map(func(w: Dictionary) -> Vector2: return w.pos)
func _periksa_tanah(r: Rect2i, lama: Rect2i) -> Dictionary:
	var halaman := r.grow(1)
	for p: Vector2 in _titik(): if p != Vector2.ZERO and halaman.has_point(World.tile(p)): return _tolak("Tempat itu sudah dipakai orang")
	for p: Node2D in Sekte.get_tree().get_nodes_in_group("player"): if r.has_point(World.tile(p.position)): return _tolak("Kamu sendiri berdiri di situ. Geser dulu")
	var rendah := INF
	var tinggi := -INF
	for y in range(halaman.position.y, halaman.end.y):
		for x in range(halaman.position.x, halaman.end.x):
			var i := y * World.N + x
			if World.obj[i] == World.O.CRYSTAL: return _tolak("Ada urat roh di situ, sayang kalau ditimbun")
			if not r.has_point(Vector2i(x, y)): continue
			if World.solid[i] and not lama.has_point(Vector2i(x, y)): return _tolak("Sudah ada bangunan lain di situ")
			if World.base_water[i] > 0.05 or World.ground[i] == World.G.BRIDGE: return _tolak("Tidak bisa membangun di atas air")
			if World.cliff[i] or World.ground[i] == World.G.LAVA: return _tolak("Tanahnya tidak rata")
			rendah = minf(rendah, World.height[i])
			tinggi = maxf(tinggi, World.height[i])
	if tinggi - rendah > 2.5: return _tolak("Tanahnya terlalu miring")
	return _tolak("Itu akan menutup jalan") if _memutus(r, lama) else {"ok": true, "why": ""}

func _terbuka(t: Vector2i, lama: Rect2i, halaman: Rect2i) -> bool:
	var i := t.y * World.N + t.x
	if World.cliff[i] or World.ground[i] == World.G.LAVA or (World.solid[i] and not lama.has_point(t)): return false
	return halaman.has_point(t) or World.obj[i] in [World.O.NONE, World.O.HERB, World.O.LOTUS, World.O.FLAMEFLOWER]

## Halaman satu petak di sekeliling tapak dibersihkan, jadi jalan hanya bisa terputus bila halaman itu sendiri terpotong tebing
## dan potongan-potongannya tidak bertemu lewat jalan lain.
func _memutus(r: Rect2i, lama: Rect2i) -> bool:
	var h := r.grow(1)
	var pintu := Vector2i(r.position.x + r.size.x / 2, r.end.y)
	if not _terbuka(pintu, lama, h): return true
	var cari := {}
	for y in range(h.position.y, h.end.y):
		for x in range(h.position.x, h.end.x):
			var t := Vector2i(x, y)
			if not r.has_point(t) and _terbuka(t, lama, h): cari[t] = true
	var lihat := {pintu: true}
	var q: Array[Vector2i] = [pintu]
	cari.erase(pintu)
	var k := 0
	while k < q.size() and not cari.is_empty():
		if k > 1500: return true      # shortcut: jalan memutar lebih dari 1500 petak dianggap tertutup, ganti A* bila lahannya jadi labirin
		for d: Vector2i in [Vector2i.DOWN, Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT]:
			var t := q[k] + d
			if lihat.has(t) or r.has_point(t) or not World.inside(t) or not _terbuka(t, lama, h): continue
			lihat[t] = true
			cari.erase(t)
			q.append(t)
		k += 1
	return not cari.is_empty()

## Dipanggil gen_benua sesudah World.solid, obj, dan spawn terisi, dan di sini tiap susunan berubah. Aman dipanggil berulang.
func pasang() -> void:
	if not di_rumah(): return
	var sp := World.tile(World.spawn)
	s.spawn = [sp.x, sp.y]
	var solid := World.solid
	var obj := World.obj
	var ground := World.ground
	var dulu := [obj.duplicate(), ground.duplicate()]
	var tangan := {}      # halaman bangunan di luar denah: tidak dihias
	for i in range(World.buildings.size() - 1, -1, -1):
		if not World.buildings[i].has("no"): continue
		_isi(solid, World.buildings[i].tapak, 0, false)
		World.buildings.remove_at(i)
	for b: Dictionary in s.b:
		var r := _tapak(b.id, Vector2i(b.x, b.y))
		var jadi: bool = b.lv > 0 and not b.pindah and not (b.no in s.rapi and b.id != "dermaga")      # Perahu Awan tetap bisa bersandar
		World.buildings.append({"art": D.B[b.id][9] + ("_3" if b.lv >= 7 else "_2" if b.lv >= 4 else "") if jadi else "b_s_lahan", "pos": Vector2((r.position.x + r.size.x / 2.0) * World.T, r.end.y * World.T), "no": b.no, "tapak": r})
		_isi(solid, r, 1, b.id == "tembok")
		var sesuai: bool = r.position in Denah.slot(b.id)
		for t in Denah.isi(r.grow(1)):
			var i := t.y * World.N + t.x
			if not sesuai: tangan[t] = true
			if obj[i] != World.O.CRYSTAL: obj[i] = World.O.NONE
	_tata_halaman(solid, obj, ground, tangan)
	World.solid = solid
	World.obj = obj
	World.ground = ground
	if dulu[0] != obj or dulu[1] != ground:
		for i in obj.size(): if obj[i] != dulu[0][i] or ground[i] != dulu[1][i]: Bus.tile_changed.emit(Vector2i(i % World.N, i / World.N))
	for p: Node2D in Sekte.get_tree().get_nodes_in_group("player"): if solid[World.idx(p.position)]: p.position = World.lapang(p.position)      # dibangun tepat di tempatnya berdiri

## Penghalang di delapan petak sekelilingnya paling banyak satu gugus menyambung, jadi menutup petak ini tidak memutus jalan siapa pun.
func _tidak_menyumbat(i: int, solid: PackedByteArray, obj: PackedByteArray) -> bool:
	var gugus := 0
	var dulu := true
	for k in 9:
		var j: int = i + [-World.N - 1, -World.N, -World.N + 1, 1, World.N + 1, World.N, World.N - 1, -1, -World.N - 1][k]
		var tutup: bool = solid[j] == 1 or World.cliff[j] == 1 or World.ground[j] == World.G.LAVA or not obj[j] in [World.O.NONE, World.O.HERB, World.O.LOTUS, World.O.FLAMEFLOWER]
		if k > 0 and tutup and not dulu: gugus += 1
		dulu = tutup
	return gugus < 2

## Jalan, lentera, dan pohon persik denah muncul sejauh lahannya; jalan ke pintu menunggu bangunannya. Yang tidak berlaku lagi kembali jadi tanah asli.
func _tata_halaman(solid: PackedByteArray, obj: PackedByteArray, ground: PackedByteArray, tangan: Dictionary) -> void:
	var susun := Denah.susun()
	var luas := float(jari()) if lv("aula") > 0 else 0.0
	var ubin := func(t: Vector2i, ada: bool) -> void:
		var i := t.y * World.N + t.x
		if ada and not solid[i] and (obj[i] != World.O.PUING or Denah.jauh(t) > 8.6):      # puing di jalan diangkut (World.rapikan_rumah); sapu Old Gu di alun-alun dibiarkan
			ground[i] = World.G.PATH
			if obj[i] != World.O.CRYSTAL: obj[i] = World.O.NONE
		elif ground[i] == World.G.PATH: ground[i] = World.ground0[i]
	for t: Vector2i in susun.jalan: ubin.call(t, susun.jalan[t] <= luas)
	var ada := {}
	for b: Dictionary in s.b: ada[[b.id, Vector2i(b.x, b.y)]] = true
	for l: Array in susun.langkah: for t: Vector2i in l[2]: ubin.call(t, ada.has([l[0], l[1]]))
	for t: Vector2i in susun.hias:
		var i := t.y * World.N + t.x
		if Denah.jauh(t) <= luas and not solid[i] and not tangan.has(t) and obj[i] != World.O.PUING and _tidak_menyumbat(i, solid, obj): obj[i] = World.O.LANTERN if susun.hias[t] else World.O.PEACH

func _isi(solid: PackedByteArray, r: Rect2i, n: int, gerbang: bool) -> void:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if gerbang and x >= r.position.x + 2 and x < r.end.x - 2: continue      # orang lewat di tengah gerbang
			solid[y * World.N + x] = n

# ---------- membangun ----------
func _cukup(biaya: Dictionary) -> Dictionary:
	var c: Dictionary = Sekte.kas.cukup(biaya)
	return {"ok": true, "why": ""} if c.ok else _tolak("Bahannya belum cukup. Kurang " + ", ".join(c.kurang.keys().map(func(k: String) -> String: return "%d %s" % [c.kurang[k], _barang(k)])))
func _barang(id: String) -> String: return "spirit stone" if id == "stone" else GS.D.ITEMS[id].name
func _gagal(why: String) -> bool:
	Bus.toast.emit(why)
	return false
func _ubah() -> bool:
	_lupa()
	pasang()
	Bus.bangunan_berubah.emit()
	Bus.sekte_berubah.emit()
	return true
func _kerjakan(b: Dictionary, hari: int) -> void:
	b.sisa = hari
	s.antre.append(b.no)

func bangun(id: String, petak := OTOMATIS) -> bool:
	var c := boleh(id, petak)
	if not c.ok: return _gagal(c.why)
	if petak == OTOMATIS: petak = c.petak
	if not Sekte.kas.bayar_bahan(D.biaya(id, 1), "bangun"): return _gagal("Bahannya belum cukup")
	var b := {"no": s.no, "id": id, "x": petak.x, "y": petak.y, "lv": 0, "sisa": 0, "rusak": 0.0, "pindah": false}
	s.no += 1
	s.b.append(b)
	_kerjakan(b, D.hari(id, 1))
	return _ubah()

func boleh_naik(no: int) -> Dictionary:
	var b := satu(no)
	if b.is_empty(): return {"ok": false, "why": "Bangunannya tidak ada", "biaya": {}, "hari": 0}
	var ke: int = b.lv + 1
	var out := {"ok": false, "why": "", "biaya": D.biaya(b.id, ke), "hari": D.hari(b.id, ke)}
	if b.sisa > 0: out.why = "Masih dikerjakan tukang"
	elif b.lv >= D.B[b.id][3]: out.why = "Sudah tingkat tertinggi"
	elif b.id != "aula" and ke > lv("aula"): out.why = "Naikkan Main Hall ke tingkat %d dulu" % ke
	elif b.rusak > 0.3: out.why = "Perbaiki dulu kerusakannya"
	else: out.merge(_cukup(out.biaya), true)
	return out

func naik(no: int) -> bool:
	var c := boleh_naik(no)
	if not c.ok: return _gagal(c.why)
	if not Sekte.kas.bayar_bahan(c.biaya, "bangun"): return _gagal("Bahannya belum cukup")
	_kerjakan(satu(no), c.hari)
	return _ubah()

## Semua yang bisa dinaikkan sekaligus dengan bahan yang ada, dari yang termurah: {no: [..], biaya}. sisihkan = bahan Main Hall berikutnya tidak dipakai.
## Main Hall sendiri tidak ikut; ia dinaikkan dengan tombolnya sendiri.
func rencana_naik(sisihkan := true) -> Dictionary:
	var total := {}
	for b: Dictionary in s.b: if sisihkan and b.id == "aula" and b.lv < D.B.aula[3] and b.sisa == 0: total = D.biaya("aula", b.lv + 1)
	var cadangan := total.duplicate()
	var calon: Array = s.b.filter(func(b: Dictionary) -> bool: return b.id != "aula" and boleh_naik(b.no).ok).map(func(b: Dictionary) -> Array:
		var c := D.biaya(b.id, b.lv + 1)
		var harga := 0
		for k: String in c: harga += c[k] * (1 if k == "stone" else Barang.harga(k))
		return [harga, b.no, c])
	calon.sort()
	var out := {"no": [], "biaya": {}, "cadangan": cadangan}
	for x: Array in calon:
		var coba := total.duplicate()
		for k: String in x[2]: coba[k] = coba.get(k, 0) + x[2][k]
		if not Sekte.kas.cukup(x[2].keys().reduce(func(d: Dictionary, k: String) -> Dictionary: d[k] = coba[k]; return d, {})).ok: continue
		total = coba
		out.no.append(x[1])
		for k: String in x[2]: out.biaya[k] = out.biaya.get(k, 0) + x[2][k]
	return out

func naik_semua(sisihkan := true) -> int:
	var r := rencana_naik(sisihkan)
	if r.no.is_empty() or not Sekte.kas.bayar_bahan(r.biaya, "bangun"): return 0
	for no: int in r.no: _kerjakan(satu(no), boleh_naik(no).hari)
	_ubah()
	return r.no.size()

func bongkar(no: int) -> bool:
	var b := satu(no)
	if b.is_empty(): return false
	if b.id == "aula" and b.lv > 0: return _gagal("Main Hall itu jantung sekte, tidak bisa dibongkar")
	var kembali := {}
	for t in range(1, b.lv + (2 if b.sisa > 0 and not b.pindah else 1)):
		var c := D.biaya(b.id, t)
		for k: String in c: kembali[k] = kembali.get(k, 0) + c[k]
	s.b.erase(b)
	s.antre.erase(no)
	s.rapi.erase(no)
	for m: Dictionary in Sekte.murid.semua().filter(func(m: Dictionary) -> bool: return m.tugas == "b:%d" % no): Sekte.murid.beri_tugas(m.no, "")
	for k: String in kembali:
		var n := int(kembali[k] * KEMBALI * (1.0 - b.rusak))
		if n < 1: continue
		if k == "stone": Sekte.kas.masuk(n, "bangun")
		else: Sekte.kas.terap("gudang", {k: n})      # yang tidak muat ke tas, tidak dibuang
	return _ubah()

func pindah(no: int, petak: Vector2i) -> bool:
	var b := satu(no)
	if b.is_empty(): return false
	if b.sisa > 0: return _gagal("Masih dikerjakan tukang")
	var c := boleh_tempat(b.id, petak, no)
	if not c.ok: return _gagal(c.why)
	b.x = petak.x
	b.y = petak.y
	b.pindah = true
	_kerjakan(b, 1)
	return _ubah()

## Letak baru tiap bangunan yang belum di petak denahnya: {ok, why, petak: {no: Vector2i}}. Yang tingkatnya tinggi dapat petak paling dekat.
## Yang tidak kebagian petak karena lahannya belum luas tetap di tempatnya bila tidak mengganggu, atau ke tempat rapi terdekat.
func rencana_rapi() -> Dictionary:
	var isi: Array[Rect2i] = []
	var bebas := {}
	var pindah_ := {}
	var urut: Array = s.b.filter(func(b: Dictionary) -> bool:
		var p := Vector2i(b.x, b.y)
		if not p in Denah.slot(b.id): return true
		isi.append(_tapak(b.id, p))
		return false)
	urut.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.no < b.no if a.lv == b.lv else a.lv > b.lv)
	var sisa: Array = []
	for b: Dictionary in urut:
		if not bebas.has(b.id): bebas[b.id] = Denah.slot(b.id).filter(func(p: Vector2i) -> bool: return butuh_aula(b.id, p) <= lv("aula") and not _tapak(b.id, p) in isi)
		if bebas[b.id].is_empty(): sisa.append(b); continue
		pindah_[b.no] = bebas[b.id].pop_front()
		isi.append(_tapak(b.id, pindah_[b.no]))
	var jalan: Dictionary = Denah.susun().jalan
	for b: Dictionary in sisa:
		var t := _tapak(b.id, Vector2i(b.x, b.y))
		if isi.any(func(q: Rect2i) -> bool: return t.grow(1).intersects(q)) or Denah.isi(t).any(func(v: Vector2i) -> bool: return jalan.has(v)):
			if not di_rumah(): return {"ok": false, "why": "Pulang dulu. Ada bangunan yang harus dicarikan tempat sambil melihat lahannya", "petak": {}}
			var p := _dekat_rapi(b.id, isi)
			if p == OTOMATIS: return {"ok": false, "why": "Lahannya terlalu penuh. Naikkan Main Hall dulu", "petak": {}}
			pindah_[b.no] = p
			t = _tapak(b.id, p)
		isi.append(t)
	return {"ok": not pindah_.is_empty(), "why": "" if pindah_ else "Semua bangunan sudah di tempatnya", "petak": pindah_}

## Gratis dan tidak menyentuh antrean tukang, petugas, kerusakan, atau hasil: hanya letaknya yang berganti.
func rapikan() -> bool:
	var r := rencana_rapi()
	if not r.ok: return _gagal(r.why)
	for no: int in r.petak:
		var b := satu(no)
		b.x = r.petak[no].x
		b.y = r.petak[no].y
		if not no in s.rapi: s.rapi.append(no)
	return _ubah()

## Serangan atau bencana: tiap bangunan rusak setengah sampai penuh dari bagian itu.
func rusakkan(bagian: float) -> void:
	for b: Dictionary in s.b: if b.lv > 0: b.rusak = clampf(b.rusak + bagian * Sekte.rng.randf_range(0.5, 1.0), 0.0, 0.9)
	_lupa()
	Bus.sekte_berubah.emit()

# ---------- hari ----------
func harian(_hari: int) -> void:
	_lupa()
	if s.b.is_empty(): return
	if s.rapi:
		s.rapi.clear()
		_ubah()
	_tukang_bekerja()
	_rawat()
	_ingat.erase("efek")      # kerusakan berubah, petugasnya tidak
	_panen()
	for j: String in JALUR: _bengkel(j)

func _tukang_bekerja() -> void:
	var selesai := false
	for no: int in s.antre.slice(0, tukang()):
		var b := satu(no)
		b.sisa -= 1
		if b.sisa > 0: continue
		selesai = true
		s.antre.erase(no)
		if b.pindah: b.pindah = false
		else:
			b.lv += 1
			Sekte.kabar("%s tingkat %d selesai dibangun." % [nama(b), b.lv] if b.lv > 1 else "%s selesai dibangun." % nama(b), "baik", true)
	if selesai: _ubah()

func perawatan() -> int:
	var n := 0.0
	for b: Dictionary in s.b: if b.lv > 0: n += _batu(b) * 0.01 * (1.0 - b.rusak)      # puing murah dirawat, jadi sekte yang habis dijarah masih sanggup memperbaiki diri
	return ceili(n)
static var _ingat_batu := {}
static func _batu(b: Dictionary) -> int:
	var k := [b.id, b.lv]
	if not _ingat_batu.has(k): _ingat_batu[k] = D.biaya(b.id, b.lv).stone
	return _ingat_batu[k]

func _rawat() -> void:
	var perlu := perawatan()
	if perlu < 1: return
	var bayar := mini(perlu, Sekte.kas.isi())
	if bayar > 0 and not Sekte.kas.bayar(bayar, "rawat"): bayar = 0
	if bayar < perlu:
		var aus := 0.03 * (1.0 - float(bayar) / perlu)
		for b: Dictionary in s.b: if b.lv > 0: b.rusak = maxf(b.rusak, minf(LUPA_MAKS, b.rusak + aus))
		return
	# perbaikan pelan-pelan, paling banyak sepertiga kas supaya gaji murid tetap terbayar
	var sisa: int = Sekte.kas.isi() / 3
	var ongkos := 0
	for b: Dictionary in s.b:
		if b.rusak <= 0.0 or b.lv < 1: continue
		var bagian := minf(0.1, b.rusak)
		var c := ceili(_batu(b) * 0.25 * bagian)
		if ongkos + c > sisa: continue
		ongkos += c
		b.rusak = maxf(0.0, b.rusak - bagian)
	if ongkos > 0: Sekte.kas.bayar(ongkos, "rawat")

func _panen() -> void:
	var hasil := {}
	for e: String in _efek(): if e.begins_with("hasil:"): hasil[e.substr(6)] = _efek()[e]
	simpan_hasil(hasil, s.sisa, "sawah dan bengkel")

## Hasil harian (boleh pecahan) ke gudang; juga dipakai modul wilayah. Pecahan ditabung di sisa supaya hasil kecil tidak hilang.
func simpan_hasil(hasil: Dictionary, sisa: Dictionary, dari: String) -> void:
	var ruang: int = Sekte.kas.ruang()
	var buang := 0
	for id: String in hasil:
		var total: float = snappedf(sisa.get(id, 0.0) + hasil[id], 0.000001)      # galat pecahan tidak selamat lewat JSON
		sisa[id] = snappedf(total - floorf(total), 0.000001)
		var n := mini(int(total), ruang)
		buang += int(total) - n
		ruang -= n
		if n > 0: Sekte.kas.simpan_barang(id, n)
	if buang > 0: Sekte.kabar("Gudang penuh. %d barang dari %s terpaksa dibuang." % [buang, dari], "buruk")

# ---------- pesanan bengkel ----------
## Tingkat bangunan yang dibutuhkan mengikuti kelangkaan barang.
func butuh_lv(id: String) -> int:
	return ceili(Barang.tk(id) * D.B[JALUR[RESEP[id][0]]][3] / 9.0)
## Tenaga untuk satu buah; satu tenaga = satu tingkat bengkel berpetugas penuh selama sehari.
func tenaga(id: String) -> int: return ceili(Barang.harga(id) / (60.0 * (Barang.tk(id) + 1)))

func pesanan() -> Array: return s.pesan
func boleh_pesan(id: String, n := 1) -> Dictionary:
	if not RESEP.has(id) or n < 1 or n > 999: return _tolak("Pesanan itu tidak bisa dibuat")
	var tempat: String = JALUR[RESEP[id][0]]
	if lv(tempat) < butuh_lv(id): return _tolak("Butuh %s tingkat %d" % [D.B[tempat][0], butuh_lv(id)])
	if s.pesan.size() >= PESANAN_MAKS: return _tolak("Daftar pesanan sudah penuh")
	return {"ok": true, "why": ""}
func pesan(id: String, n := 1) -> Dictionary:
	var c := boleh_pesan(id, n)
	if c.ok:
		s.pesan.append({"id": id, "n": n, "maju": 0.0, "tunggu": ""})
		Bus.sekte_berubah.emit()
	return c
## Bahan yang kurang untuk n buah dicarikan ke gudang, dibayar kas sekte dengan harga GS.harga_pesan().
func kurang(id: String, n: int) -> Dictionary:
	var out := {}
	for k: String in RESEP[id][1]: if Sekte.kas.gudang(k) < RESEP[id][1][k] * n: out[k] = int(RESEP[id][1][k]) * n - Sekte.kas.gudang(k)
	return out
func pesan_bahan(id: String, n: int) -> Dictionary:
	if not RESEP.has(id) or n < 1 or n > 999: return _tolak("Bahan itu tidak bisa dipesan")
	if lv(JALUR[RESEP[id][0]]) < butuh_lv(id): return _tolak("Bengkelnya belum cukup tinggi")
	var b := kurang(id, n)
	if b.is_empty(): return _tolak("Bahannya sudah cukup")
	if b.values().reduce(func(a: int, x: int) -> int: return a + x, 0) > Sekte.kas.ruang(): return _tolak("Gudang sekte tidak muat")
	if not Sekte.kas.bayar(GS.harga_pesan(b), "dagang"): return _tolak("Kas sekte tidak cukup")
	for k: String in b:
		Sekte.kas.simpan_barang(k, b[k])
		Sekte.pasar.tambah_modal(k, b[k], GS.harga_pesan({k: b[k]}))
	Bus.sekte_berubah.emit()
	return {"ok": true, "why": ""}
func batal(ke: int) -> bool:
	if ke < 0 or ke >= s.pesan.size(): return false
	var p: Dictionary = s.pesan.pop_at(ke)
	if p.maju > 0.0: Sekte.kas.terap("gudang", RESEP[p.id][1])
	Bus.sekte_berubah.emit()
	return true

func _bengkel(jalur: String) -> void:
	var ada := efek(jalur)
	for p: Dictionary in s.pesan.filter(func(p: Dictionary) -> bool: return RESEP[p.id][0] == jalur):
		if lv(JALUR[jalur]) < butuh_lv(p.id):
			p.tunggu = "Bengkelnya belum cukup tinggi"
			continue
		while ada > 0.0001 and p.n > 0:
			if p.maju <= 0.0:
				p.tunggu = _ambil_bahan(RESEP[p.id][1])
				if p.tunggu != "": break
			var kerja := minf(ada, tenaga(p.id) - p.maju)
			ada -= kerja
			p.maju += kerja
			if p.maju < tenaga(p.id) - 0.0001: break
			if Sekte.kas.ruang() < 1:      # barang jadinya menunggu di bengkel, tidak dibuang
				p.tunggu = "Sudah jadi, tapi gudang penuh"
				break
			p.tunggu = ""
			p.maju = 0.0
			p.n -= 1
			Sekte.kas.simpan_barang(p.id, 1)
			if p.n == 0: Sekte.kabar("Pesanan %s sudah selesai semua." % _barang(p.id), "baik")
	s.pesan = s.pesan.filter(func(p: Dictionary) -> bool: return p.n > 0)

func _ambil_bahan(bahan: Dictionary) -> String:
	for k: String in bahan: if Sekte.kas.gudang(k) < bahan[k]: return "Menunggu %s di gudang" % _barang(k)
	for k: String in bahan: Sekte.kas.ambil_barang(k, bahan[k])
	return ""

# ---------- syarat dan pemeriksaan ----------
func hitung(apa: String) -> int:
	if apa == "bangunan_total": return s.b.filter(func(b: Dictionary) -> bool: return b.lv > 0).size()
	if apa.begins_with("bangunan:"): return lv(apa.get_slice(":", 1))
	if apa.begins_with("jumlah:"): return jumlah(apa.get_slice(":", 1))
	return -1

func periksa() -> Array[String]:
	var out: Array[String] = []
	var nomor := {}
	for b: Dictionary in s.b:
		var siapa := "%s no %d" % [b.id, b.no]
		if nomor.has(b.no) or b.no >= s.no: out.append(siapa + " nomornya ganda atau liar")
		nomor[b.no] = true
		if b.lv < 0 or b.lv > D.B[b.id][3] or (b.id != "aula" and b.lv > lv("aula")): out.append(siapa + " tingkatnya %d" % b.lv)
		if not is_finite(b.rusak) or b.rusak < 0.0 or b.rusak > 0.9: out.append(siapa + " rusaknya " + str(b.rusak))
		if b.sisa < 0 or (b.sisa > 0) != (b.no in s.antre) or (b.lv == 0 and b.sisa == 0): out.append(siapa + " antreannya kacau")
		for c: Dictionary in s.b: if c.no > b.no and _tapak(b.id, Vector2i(b.x, b.y)).intersects(_tapak(c.id, Vector2i(c.x, c.y))): out.append(siapa + " menimpa " + nama(c))
	for no: int in s.rapi: if not nomor.has(no): out.append("rapi menunjuk bangunan yang tidak ada %d" % no)
	for k: String in s.sisa: if s.sisa[k] < 0.0 or s.sisa[k] >= 1.0: out.append("pecahan %s %f" % [k, s.sisa[k]])
	for p: Dictionary in s.pesan: if p.n < 1 or p.maju < 0.0 or p.maju > tenaga(p.id): out.append("pesanan kacau " + p.id)
	return out
