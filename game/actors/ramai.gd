extends Node2D
## Orang lalu-lalang di kota dan sekte. Di rumah sekte, murid sungguhan dari Sekte.murid menurut tugas dan jamnya; di kota menurut World.keramaian.
## Murah: satu simpul untuk semua orang, satu atlas dan satu bahan, jalurnya petak bebas jadi tidak perlu tabrakan, dan yang di luar layar melangkah 2x sedetik.
## Hanya tampilan: tidak mengubah keadaan sekte dan tidak memakai Sekte.rng.
##
## Pembeli lapak: get_tree().get_first_node_in_group("ramai") lalu
##   undang(titik, {lembar, hadap, dari, laju}) -> id      berjalan ke titik; sinyal pembeli_tiba(id). -1 bila di sini tidak ada permukiman.
##   katakan(id, teks, detik)   posisi(id) -> Vector2      pulangkan(id, ucapan); sinyal pembeli_pergi(id)
## Pembeli tetap berjalan selama permainan dijeda oleh layar lapak.
signal pembeli_tiba(id: int)
signal pembeli_pergi(id: int)

const Kata := preload("res://actors/ramai_kata.gd")
const K := preload("res://ui/kit.gd")
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const F := preload("res://logic/sekte/data/faksi.gd")
const Bgn := preload("res://logic/sekte/data/bangunan.gd")
const N := 256
const KOTA_MAKS := 150           # orang sepeta selain murid
const LAYAR_MAKS := 120          # orang yang digambar sekaligus
const RAPAT := 72.0              # px jalan per orang di jalur yang ramai penuh
const SAPA := 30.0               # jangkauan menyapa
const KITA := Color("4fc3b0")    # sama dengan panji di render/objects.gd
const SERAGAM := Color(0.86, 0.86, 0.9)
const DEWASA := ["o_warga1", "o_warga2", "o_warga3", "o_warga4", "o_warga5", "o_warga6", "o_warga7", "o_warga8"]
const LEMBAR := ["o_anak_l", "o_anak_p", "o_bangsawan1", "o_bangsawan2", "o_inti_l", "o_inti_p", "o_murid_l1", "o_murid_l2", "o_murid_l3", "o_murid_p1", "o_murid_p2", "o_murid_p3",
	"o_pedagang1", "o_pedagang2", "o_pemanah", "o_prajurit", "o_remaja_l", "o_remaja_p", "o_tetua_l", "o_tetua_p", "o_bawaan"]
enum B { PIKULAN, KARUNG, PAYUNG, PAYUNG2, LENTERA }
## Bangunan yang punya pintu untuk dimasuki.
const BERPINTU := ["rumah", "toko", "kedai", "gubuk", "tenda", "paviliun", "barak", "gudang", "balai", "house", "asrama", "inap", "kuil"]
## Tapak datar yang boleh dijalani murid, walau pemain tidak: [baris dari selatan, 0 = semua].
const TERBUKA := {"sawah": 0, "arena": 0, "kebun": 2}
## Tempat kerja petugas: [dalam tapak atau di tepinya, laku, peluang masuk ke dalam bangunan].
const KERJA := {
	"sawah": ["dalam", "kerja", 0.0], "kebun": ["dalam", "kerja", 0.1], "arena": ["dalam", "kerja", 0.0], "kebun_teh": ["tepi", "kerja", 0.0], "kolam": ["tepi", "duduk", 0.0],
	"tambang": ["tepi", "kerja", 0.5], "penggergajian": ["tepi", "kerja", 0.2], "tempa": ["tepi", "kerja", 0.2], "alkimia": ["tepi", "diam", 0.5], "tenun": ["tepi", "duduk", 0.5], "pustaka": ["tepi", "diam", 0.6],
	"menara": ["tepi", "diam", 0.4], "barak": ["tepi", "diam", 0.1], "formasi": ["tepi", "duduk", 0.0], "meditasi": ["tepi", "duduk", 0.0],
}
const JAGA := ["menara", "barak", "formasi"]      # bergantian berjaga malam

class Orang extends RefCounted:
	var jenis := "warga"         # warga bangsawan pedagang prajurit murid anak calon keluarga tamu
	var peran := "rute"          # fungsi _<peran>() yang memutuskan langkah berikutnya
	var id := 0                  # nomor murid, calon, anak pemain, atau pembeli
	var nama := ""
	var lembar := "o_warga1"
	var warna := Color.WHITE
	var bawa := -1
	var pos := Vector2.ZERO
	var arah := Vector2.DOWN
	var jalur := PackedVector2Array()
	var ke := 0
	var laju := 26.0
	var langkah := 0.0
	var laku := "diam"           # diam kerja duduk siaga baris; berlaku saat tidak berjalan
	var nanti := ["diam", 2.0, Vector2.ZERO]      # laku, lama, dan arah hadap sesudah sampai
	var t := 0.0                 # detik sampai memutuskan lagi
	var lag := 0.0
	var fase := randf() * 10.0
	var alfa := 0.0
	var ada := false             # di luar rumah
	var masuk := false           # sedang menuju pintu
	var pintu := Vector2.ZERO
	var ambang := randf() * 1.25 # muncul bila lebih kecil dari keramaian saat ini; di atas 1 hanya saat pesta
	var titik: Array = []
	var i := 0
	var maju := 1
	var petak := Vector2i(-1, -1)
	var tugas := ""
	var kagum := 0.0             # detik sampai boleh bereaksi lagi pada pemain
	var tahan := 0.0             # berhenti dan menghadap pemain
	var takut := 0.0
	var ucap := ""
	var ucap_t := 0.0
	var buang := false
	var tampak := false
	var r: RID
	var b: RID
	var kunci := -1

static var _atlas: ImageTexture
static var _kotak := {}          # lembar -> Vector2 pojoknya di atlas
var _bahan := ShaderMaterial.new()
var _grid := AStarGrid2D.new()
var _baris := 0                  # baris peta yang sudah diperiksa; N = selesai
var _siap := false
var _awal := false               # sedang mengisi peta: semua langsung berada di tempatnya
var _orang: Array[Orang] = []
var _milik := {}                 # no -> Orang
var _petak := {}                 # petak yang dipesan
var _sel := {}                   # "no:cara" -> Array[Vector2i]
var _dalam := {}                 # petak tapak terbuka -> Rect2 tapaknya dalam px
var _pintu: Array[Vector2] = []
var _kamar: Array[Vector2] = []  # pintu asrama
var _halaman: Array = []
var _bahaya: Array[Vector3] = [] # x, y, sisa detik
var _tamu := {}                  # id -> Orang
var _tamu_no := 0
var _jatah := 0                  # jalur yang masih boleh dicari bingkai ini
var _hitung := 0
var _suasana_t := 0.0
var _celoteh_t := 6.0
var _aktif := 1.0
var _hujan := false
var _perang := false
var _kotor := true
var _undak := 0
var _topeng := ""
var _kabar := ""                 # jenis berita kota
var _tuan := ""
var _resah := 0.0
var _bidik: Orang                # yang akan disapa bila tombolnya ditekan
var _gedung := false             # di depan gedung sekte: E membuka gedung (ui.gd), menyapa memakai T
var _sudah := {}                 # ucapan yang sudah terdengar
var _kolam: Array[RID] = []
var _kolam_b: Array[RID] = []
var _semua: Array[RID] = []
var _tulis: Control
var _pl: Node2D

func _ready() -> void:
	add_to_group("ramai")
	y_sort_enabled = true
	process_mode = PROCESS_MODE_ALWAYS
	_bahan.shader = preload("res://actors/ramai.gdshader")
	_grid.region = Rect2i(0, 0, N, N)
	_grid.cell_size = Vector2(16, 16)
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.update()
	Bus.tile_changed.connect(_petak_berubah)
	Bus.bangunan_berubah.connect(func() -> void: _baris = 0)
	Bus.sekte_berubah.connect(func() -> void: _kotor = true)
	Bus.wilayah_berubah.connect(func(w: String) -> void: if w == World.peta: _ganti_tuan())
	Bus.explosion.connect(func(p: Vector2, r: float, _e: String) -> void: if r >= 14.0: _gawat(p))
	Bus.lightning.connect(func(p: Vector2, _k: float) -> void: _gawat(p))
	_perang = Sekte.perang.jalan().any(func(p: Dictionary) -> bool: return p.wilayah == World.peta and p.tempur > 0)
	Bus.pertempuran.connect(func(i: Dictionary) -> void:
		if i.get("wilayah", World.peta) != World.peta: return
		_perang = true
		for o in _orang: if o.jenis == "murid" and i.has("kita") and o.id in i.kita.murid: o.ada = false; o.masuk = false; o.jalur.clear()      # peserta langsung digambar medan perang
		for o in _orang: if o.ada and not o.masuk and o.peran != "tamu": o.jalur.clear(); o.tahan = 0.0; o.t = randf() * 1.5)
	Bus.pertempuran_usai.connect(func(_i: Dictionary) -> void: _perang = false)
	_buat_atlas()
	var wadah := get_viewport().get_parent()
	if wadah is SubViewportContainer:      # huruf tajam digambar di atas dunia, di bawah HUD
		_tulis = Control.new()
		_tulis.name = "RamaiTulis"
		_tulis.set_anchors_preset(Control.PRESET_FULL_RECT)
		_tulis.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tulis.draw.connect(_gambar_tulisan)
		wadah.get_parent().add_child.call_deferred(_tulis)
		wadah.get_parent().move_child.call_deferred(_tulis, wadah.get_index() + 1)

func _exit_tree() -> void:
	for r in _semua: RenderingServer.free_rid(r)
	_semua.clear()
	if is_instance_valid(_tulis): _tulis.queue_free()

func _pemain() -> Node2D:
	if not is_instance_valid(_pl): _pl = get_tree().get_first_node_in_group("player") as Node2D
	return _pl

# ---------------------------------------------------------------- petak dan jalur
func _keras(i: int) -> bool:
	var o: int = World.obj[i]
	return World.cliff[i] == 1 or World.solid[i] == 1 or World.wall[i] > 0.0 or World.ground[i] == World.G.LAVA or World.burn[i] > 0.0 \
		or o != 0 and o != World.O.HERB and o != World.O.LOTUS and o != World.O.FLAMEFLOWER \
		or World.water[i] > World.SHALLOW and World.ground[i] != World.G.BRIDGE

func _petak_berubah(t: Vector2i) -> void:
	if t.x > 2 and t.y > 2 and t.x < N - 3 and t.y < N - 3: _grid.set_point_solid(t, _keras(t.y * N + t.x) and not _dalam.has(t))

## Seluruh peta diperiksa bertahap supaya memuat peta tidak tersendat.
func _pindai() -> void:
	if _baris == 0: _kenali_bangunan()
	for y in range(_baris, mini(_baris + 24, N)):
		for x in N:
			var t := Vector2i(x, y)
			_grid.set_point_solid(t, x < 3 or y < 3 or x > N - 4 or y > N - 4 or _keras(y * N + x) and not _dalam.has(t))
	_baris = mini(_baris + 24, N)
	if _baris < N: return
	_cari_pintu()
	if _siap:
		for o in _orang:      # bangunan baru menindih tempatnya berdiri atau jalannya
			if o.peran != "tamu" and (o.peran == "murid" or not _bebas(o.pos)): o.jalur.clear(); o.t = randf() * 2.0
		return
	_siap = true
	_awal = true
	_suasana()
	_isi_kota()
	_selaras()
	for o in _orang: _putuskan(o)
	_awal = false

func _kenali_bangunan() -> void:
	_dalam.clear()
	_sel.clear()
	for b: Dictionary in World.buildings:
		if not b.has("no"): continue
		var id: String = Sekte.bangunan.satu(b.no).get("id", "")
		if not TERBUKA.has(id) or b.art == "b_s_lahan": continue
		var r: Rect2i = b.tapak
		for y in range(r.position.y if TERBUKA[id] == 0 else r.end.y - int(TERBUKA[id]), r.end.y):
			for x in range(r.position.x, r.end.x): _dalam[Vector2i(x, y)] = Rect2(r.position * 16, r.size * 16)

func _cari_pintu() -> void:
	_pintu.clear()
	_kamar.clear()
	for b: Dictionary in World.buildings:
		if b.art == "b_s_lahan" or not BERPINTU.any(func(s: String) -> bool: return s in b.art): continue
		for d: Vector2i in [Vector2i(0, 0), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-2, 0), Vector2i(2, 0)]:
			var t := World.tile(b.pos + Vector2(0, 4)) + d
			if _grid.is_point_solid(t): continue
			_pintu.append(World.center(t) + Vector2(0, -3))
			if "asrama" in b.art: _kamar.append(_pintu[-1])
			break
	_halaman.clear()
	var c := World.tile(World.spawn)
	for y in range(-16, 17, 2):
		for x in range(-16, 17, 2):
			var t := c + Vector2i(x, y)
			if absi(x) < 3 and absi(y) < 3 or not _grid.is_in_boundsv(t) or _grid.is_point_solid(t): continue      # tengahnya lapang untuk pemain
			if World.warga.any(func(w: Dictionary) -> bool: return w.pos.distance_to(World.center(t)) < 30.0): continue
			_halaman.append(t)

func _bebas(p: Vector2) -> bool:
	var t := World.tile(p)
	return not _grid.is_point_solid(t)

## Petak bebas terdekat; p sendiri bila sekitarnya penuh.
func _dekat(p: Vector2) -> Vector2:
	var c := World.tile(p)
	for r in 9:
		for y in range(-r, r + 1):
			for x in range(-r, r + 1):
				var t := c + Vector2i(x, y)
				if maxi(absi(x), absi(y)) == r and _grid.is_in_boundsv(t) and not _grid.is_point_solid(t): return p if r == 0 else World.center(t)
	return p

func _lurus(a: Vector2, b: Vector2) -> bool:
	var n := ceili(a.distance_to(b) / 6.0)
	var s := a.direction_to(b).orthogonal() * 3.5
	for i in range(1, n + 1):
		var p := a.lerp(b, float(i) / n)
		if not _bebas(p + s) or not _bebas(p - s): return false
	return true

## Berangkat ke p. false bila tidak ada jalannya.
func _pergi(o: Orang, p: Vector2, laju: float, laku := "diam", lama := 2.0, hadap := Vector2.ZERO) -> bool:
	o.laju = laju
	o.nanti = [laku, lama, hadap]
	o.jalur.clear()
	o.ke = 0
	p = _dekat(p)
	if _awal:
		o.pos = p
		_sampai(o)
		return true
	if not _bebas(o.pos): o.pos = _dekat(o.pos)
	if _lurus(o.pos, p): o.jalur = PackedVector2Array([p])
	else:
		_jatah -= 1
		var id := _grid.get_id_path(World.tile(o.pos), World.tile(p))
		if id.is_empty(): return false
		var di := o.pos
		var k := 0
		while k < id.size() - 1:      # lewati belokan petak selama terlihat lurus
			var j := k + 1
			for jauh: int in [14, 9, 5, 2]:
				if k + jauh < id.size() and _lurus(di, World.center(id[k + jauh])): j = k + jauh; break
			k = j
			di = World.center(id[k])
			o.jalur.append(di)
		if o.jalur.is_empty(): o.jalur.append(p)      # satu petak
		o.jalur[-1] = p
	return true

func _sampai(o: Orang) -> void:
	o.jalur.clear()
	o.laku = o.nanti[0]
	o.t = o.nanti[1]
	if o.nanti[2] != Vector2.ZERO: o.arah = o.nanti[2]
	if o.masuk:
		o.masuk = false
		o.ada = false
	if o.peran == "tamu":
		if o.buang: return
		if o.ada: pembeli_tiba.emit(o.id)
		else:
			o.buang = true
			pembeli_pergi.emit(o.id)

## Pesan satu petak kosong dari daftar, supaya dua orang tidak berdiri bertumpuk. INF bila penuh.
func _pesan(o: Orang, petak: Array) -> Vector2:
	_lepas(o)
	if petak.is_empty(): return Vector2.INF
	var k := randi() % petak.size()
	for z in petak.size():
		var t: Vector2i = petak[(k + z) % petak.size()]
		if _petak.has(t) or _grid.is_point_solid(t): continue
		_petak[t] = true
		o.petak = t
		return World.center(t)
	return Vector2.INF
func _lepas(o: Orang) -> void:
	_petak.erase(o.petak)
	o.petak = Vector2i(-1, -1)

## Petak di dalam atau di sekeliling bangunan sekte; sisi selatan (depan) saja bila cukup.
func _sekitar(no: int, cara: String) -> Array:
	var k := "%d:%s" % [no, cara]
	if _sel.has(k): return _sel[k]
	var out: Array = []
	for b: Dictionary in World.buildings:
		if b.get("no", -1) != no: continue
		var r: Rect2i = b.tapak
		if cara == "dalam":
			for t: Vector2i in _dalam: if r.has_point(t) and (t.x + t.y) % 2 == 0 and (r.size.x < 7 or t.x % 2 == 0): out.append(t)
		else:
			var luar := r.grow(2)
			for y in range(r.end.y if cara == "tepi" else luar.position.y, luar.end.y):
				for x in range(luar.position.x, luar.end.x):
					var t := Vector2i(x, y)
					if not r.has_point(t) and not _grid.is_point_solid(t): out.append(t)
	if out.is_empty() and cara != "keliling": out = _sekitar(no, "keliling")
	_sel[k] = out
	return out

func _pintu_dekat(o: Orang, dari: Array[Vector2]) -> Vector2:
	var best := INF
	var out := Vector2.INF
	for p in dari:
		var d := o.pos.distance_to(p) * (0.8 + 0.4 * fposmod(o.fase + p.x * 0.37, 1.0))      # tidak semua memilih pintu yang sama
		if d < best: best = d; out = p
	return out

# ---------------------------------------------------------------- mengisi peta
func _tambah(jenis: String, peran: String, lembar := "") -> Orang:
	var o := Orang.new()
	o.jenis = jenis
	o.peran = peran
	o.lembar = lembar if lembar != "" else _lembar(jenis)
	_orang.append(o)
	return o

func _lembar(jenis: String) -> String:
	match jenis:
		"bangsawan": return "o_bangsawan%d" % randi_range(1, 2)
		"pedagang": return "o_pedagang%d" % randi_range(1, 2)
		"prajurit": return "o_prajurit" if randf() < 0.7 else "o_pemanah"
		"anak": return "o_anak_" + ["l", "p"].pick_random()
		"murid_lain": return "o_murid_%s%d" % [["l", "p"].pick_random(), randi_range(1, 3)]
	return DEWASA.pick_random()

func _warna(f: String) -> Color: return KITA if f == "kita" else Color(F.F[f].warna).lightened(0.12) if F.F.has(f) else SERAGAM
## Prajurit memakai warna pemilik daerah sekarang; murid tetap warna sektenya selama sekte itu masih berdiri.
func _seragam(o: Orang, f: String) -> void:
	if o.jenis == "prajurit" and _tuan != "" or o.jenis == "murid_lain" and f != "" and not f in Sekte.faksi.daftar(): f = _tuan
	elif o.jenis == "murid_lain" and f == "" and Wil.ada(World.peta): f = Sekte.faksi.daftar().pick_random() if not Sekte.faksi.daftar().is_empty() else ""
	o.warna = _warna(f)
	o.kunci = -1

func _ganti_tuan() -> void:
	_tuan = Sekte.wilayah.pemilik(World.peta)
	for o in _orang: if o.jenis == "prajurit": _seragam(o, _tuan)
	_kotor = true

func _isi_kota() -> void:
	if World.peta == Wil.RUMAH or World.situs.is_empty() and World.keramaian.is_empty(): return
	var singgah: Array = []
	for k: Dictionary in World.keramaian:
		if k.has("titik"):
			var j := _jenis(k.siapa)
			var o := _tambah(j, "diam")
			o.titik = [k.titik]
			o.arah = k.hadap if k.hadap != Vector2.ZERO else Vector2.DOWN
			_seragam(o, k.faksi)
			if j != "prajurit": singgah.append(k.titik)
			continue
		var panjang := 0.0
		for z in range(1, k.jalur.size()): panjang += k.jalur[z].distance_to(k.jalur[z - 1])
		for z in clampi(roundi(panjang / RAPAT * k.ramai), 1, 14):
			if _orang.size() >= KOTA_MAKS: break
			var o := _tambah(_jenis(k.siapa), "rute")
			o.titik = Array(k.jalur)
			if o.jenis == "anak": o.peran = "anak"; o.titik = [k.jalur[randi() % k.jalur.size()]]
			_seragam(o, k.faksi)
	var gudang: Array = []
	for b: Dictionary in World.buildings:
		if b.art.begins_with("b_k_lapak"):      # penjual di ujung lapaknya
			var o := _tambah("pedagang", "lapak")
			var t := World.tile(b.pos)
			var tepi := t
			for d: Vector2i in [Vector2i(-2, -1), Vector2i(2, -1), Vector2i(-1, -2), Vector2i(1, -2), Vector2i(-2, 0), Vector2i(2, 0)]: if not _grid.is_point_solid(t + d): tepi = t + d; break
			o.titik = [World.center(tepi)]
			o.ambang *= 0.5
		elif "gudang" in b.art: gudang.append(b.pos + Vector2(0, 12))
	for s: Dictionary in World.situs:
		if not s.jenis in World.AMAN: continue
		if not singgah.is_empty():
			for z in 2:
				var o := _tambah("warga", "sapu", ["o_warga3", "o_warga4"][z])
				o.titik = [s.pusat]
				o.ambang *= 0.7
			for z in mini(6, gudang.size() * 2):
				var o := _tambah("warga", "pikul", ["o_warga1", "o_warga5"][z % 2])
				o.titik = [gudang[z % gudang.size()], singgah[randi() % singgah.size()] if randf() < 0.7 or s.gerbang.is_empty() else s.gerbang.pick_random()]
		if s.gerbang.size() > 1 and s.jenis != "desa":
			for z in 2:      # berdua-dua
				for kawan in 2:
					var o := _tambah("prajurit", "ronda")
					o.titik = s.gerbang.duplicate()
					o.i = z * 2 % s.gerbang.size()
					o.id = kawan
					_seragam(o, s.faksi)

func _jenis(siapa: Array) -> String:
	var j: String = siapa.pick_random()
	return "murid_lain" if j == "murid" else j

## Samakan murid, calon, prajurit, tamu, dan anak dengan keadaan sekte.
func _selaras() -> void:
	_kotor = false
	if not Sekte.berdiri or World.situs.is_empty(): return
	var rumah: bool = World.peta == Wil.RUMAH
	var hidup := {}
	var jaga: Array = Sekte.murid.penjaga().map(func(m: Dictionary) -> int: return m.no) if rumah else []      # digambar actors/penjaga.gd
	for m: Dictionary in Sekte.murid.semua():
		if not _di_sini(m, rumah) or m.no in jaga: continue
		var o: Orang = _milik.get(m.no)
		if o == null:
			o = _tambah("murid", "murid")
			o.id = m.no
			o.warna = KITA
			o.ambang = 0.0
			_milik[m.no] = o
			if not _awal and rumah: o.pintu = World.tempat.get("gerbang_sekte", Vector2.ZERO)      # datang dari luar
		hidup[m.no] = true
		o.nama = m.nama
		var l := _rupa_murid(m)
		if l != o.lembar: o.lembar = l; o.kunci = -1
		var t: String = m.tugas + ("!" if m.luka > 0 else "")
		if t != o.tugas:
			o.tugas = t
			if not o.masuk and o.takut <= 0.0: o.jalur.clear(); o.t = randf() * 2.0
	for no: int in _milik.keys(): if not hidup.has(no): _milik[no].buang = true; _milik.erase(no)
	if not rumah: return
	_samakan("calon", Sekte.murid.calon().map(func(m: Dictionary) -> Dictionary: return {"no": m.no, "nama": m.nama, "lembar": DEWASA[int(m.no) % DEWASA.size()]}))
	_samakan("keluarga", Sekte.keluarga.anak().filter(func(a: Dictionary) -> bool: return a.murid == 0 and a.tahap_umur != "benih").map(func(a: Dictionary) -> Dictionary:
		return {"no": a.no, "nama": a.nama, "lembar": {"bayi": "o_anak_", "kecil": "o_anak_", "remaja": "o_remaja_", "dewasa": "o_inti_"}[a.tahap_umur] + a.jk}))
	_samakan("prajurit", range(mini(10, ceili(Sekte.perang.prajurit() / 12.0))).map(func(z: int) -> Dictionary: return {"no": z, "nama": "", "lembar": "o_prajurit" if z % 3 else "o_pemanah"}))
	_samakan("warga", range(mini(18, int(Sekte.bangunan.efek("pendatang") / 4.0))).map(func(z: int) -> Dictionary: return {"no": z, "nama": "", "lembar": ["o_pedagang1", "o_bangsawan1", "o_pedagang2", "o_bangsawan2"][z / 3 % 4] if z % 3 == 2 else DEWASA[z % 8]}))
	_samakan("anak", range(3 * Sekte.bangunan.lv("sekolah")).map(func(z: int) -> Dictionary: return {"no": z, "nama": "", "lembar": "o_anak_l" if z % 2 else "o_anak_p"}))

func _samakan(jenis: String, daftar: Array) -> void:
	var lama := {}
	for o in _orang: if o.jenis == jenis and not o.buang: lama[o.id] = o
	for d: Dictionary in daftar:
		var o: Orang = lama.get(d.no)
		lama.erase(d.no)
		if o == null:
			o = _tambah(jenis, {"calon": "calon", "keluarga": "keluarga", "prajurit": "ronda", "warga": "pendatang", "anak": "anak"}[jenis], d.lembar)
			o.id = d.no
			if jenis in ["prajurit", "keluarga"]: o.warna = KITA
			if jenis != "warga" and jenis != "anak": o.ambang = 0.0
			if jenis == "warga" or jenis == "calon": o.pintu = World.tempat.get("gerbang_sekte", World.spawn)
			if jenis == "prajurit":
				o.titik = [World.tempat.get("gerbang_sekte", World.spawn)]
				for a in 4: o.titik.append(_dekat(World.spawn + Vector2.from_angle(a * TAU / 4.0 + 0.5) * 260.0))
				o.i = d.no / 2 * 2 % 5
				o.id = d.no
			if jenis == "anak": o.titik = [_depan("sekolah")]
		if d.lembar != o.lembar: o.lembar = d.lembar; o.kunci = -1
		o.nama = d.nama
	for no: int in lama: lama[no].buang = true

func _di_sini(m: Dictionary, rumah: bool) -> bool:
	if World.npcs.any(func(n: Dictionary) -> bool: return n.id == m.tokoh): return false      # tokoh cerita digambar npcs.gd
	var j: String = m.tugas.get_slice(":", 0)
	if j == "garnisun": return m.tugas == "garnisun:" + World.peta
	return rumah and not j in ["misi", "perang", "karavan", "ikut"]

func _rupa_murid(m: Dictionary) -> String:
	if Sekte.murid.umur(m) < 18: return "o_remaja_" + m.jk
	match m.pangkat:
		"inti": return "o_inti_" + m.jk
		"tetua", "wakil": return "o_tetua_" + m.jk
	return "o_murid_%s%d" % [m.jk, 1 + int(m.no) % 3]

func _depan(id: String) -> Vector2:
	for b: Dictionary in World.buildings: if b.has("no") and Sekte.bangunan.satu(b.no).get("id", "") == id: return b.pos + Vector2(0, 14)
	return World.spawn

# ---------------------------------------------------------------- suasana
func _gawat(p: Vector2) -> void:
	for k in _bahaya.size():
		if Vector2(_bahaya[k].x, _bahaya[k].y).distance_to(p) < 60.0: _bahaya[k].z = 4.0; return
	if _bahaya.size() < 8: _bahaya.append(Vector3(p.x, p.y, 4.0))

func _suasana() -> void:
	for k in range(_bahaya.size() - 1, -1, -1):
		_bahaya[k].z -= 0.5
		if _bahaya[k].z <= 0.0: _bahaya.remove_at(k)
	var pl := _pemain()
	if pl:
		for e in get_tree().get_nodes_in_group("enemies"):
			if e.get("dead") != true and e.get("state") in [2, 3, 4, 5] and e.position.distance_to(pl.position) < 320.0: _gawat(e.position)
		if GS.tribulation: _gawat(pl.position)
	var basah: bool = World.rain > (0.2 if _hujan else 0.35)
	if basah != _hujan:
		_hujan = basah
		for o in _orang: if o.ada and not o.masuk and o.peran != "tamu" and o.takut <= 0.0: o.jalur.clear(); o.t = randf() * 2.0
	var tod: float = World.tod
	_aktif = 1.0 if tod > 0.3 and tod < 0.72 else 0.8 if tod > 0.27 and tod < 0.84 else 0.45 if tod > 0.22 and tod < 0.92 else 0.2
	_kabar = ""
	_resah = 0.0
	if Wil.ada(World.peta) and Sekte.aktif():
		_tuan = Sekte.wilayah.pemilik(World.peta)
		if World.peta != Wil.RUMAH:
			var b: Array = Sekte.pasar.berita(World.peta)
			if not b.is_empty(): _kabar = b[0].jenis
			_resah = Sekte.wilayah.info(World.peta).get("resah", 0.0)
	elif Wil.ada(World.peta): _tuan = Sekte.wilayah.pemilik(World.peta)
	_aktif *= {"pesta": 1.3, "wabah": 0.5, "perang": 0.65, "paceklik": 0.8, "panen": 1.1}.get(_kabar, 1.0) * (0.7 if _resah > 60.0 else 1.0) * (0.45 if _hujan else 1.0)
	if _kabar == "pesta": _aktif = maxf(_aktif, 0.6)      # pesta sampai malam
	_topeng = Sekte.samar.topeng().get("id", "")
	_undak = 0 if _topeng != "" else GS.Ranah.undak_aura(Sekte.samar.tahap_tampak())
	if _kotor: _selaras()

func _mau_ada(o: Orang) -> bool:
	if _perang: return false
	match o.jenis:
		"prajurit", "calon": return true
		"murid": return _jam(o) != "tidur" or _kamar.is_empty()
		"keluarga": return World.tod > 0.25 and World.tod < 0.8 and not _hujan
		"anak": return World.tod > 0.28 and World.tod < 0.76 and not _hujan and o.ambang < _aktif + 0.3
	return o.ambang < _aktif

func _jam(o: Orang) -> String:
	var m: Dictionary = Sekte.murid.satu(o.id)
	if m.is_empty(): return "tidur"
	var tod: float = World.tod
	var geser := 0.04 if "rajin" in m.watak or "gigih" in m.watak else -0.05 if "malas" in m.watak else 0.0
	var acak := fposmod(o.fase, 1.0) * 0.03
	if tod < 0.23 - geser + acak or tod > 0.86 + geser + acak:
		var jaga: bool = m.luka <= 0 and m.no % 3 == World.day % 3 and (m.tugas.begins_with("garnisun") or m.tugas.begins_with("b:") and Sekte.bangunan.satu(int(m.tugas.substr(2))).get("id", "") in JAGA)
		return "kerja" if jaga else "tidur"
	if tod < 0.29 or tod > 0.48 and tod < 0.53: return "makan" if m.no % 2 == 0 else "kerja"
	return "kerja" if tod < 0.71 else "santai"

# ---------------------------------------------------------------- keputusan tiap peran
func _putuskan(o: Orang) -> void:
	if _jatah <= 0 and not _awal: o.t = randf_range(0.02, 0.15); return
	o.t = 1.0
	if o.peran == "tamu":
		o.t = 1e9
		return
	var mau := _mau_ada(o)
	if not o.ada:
		if not mau: o.t = randf_range(2.0, 6.0); return
		if _awal: o.pos = _dekat(o.titik[0] if not o.titik.is_empty() else World.spawn)
		else:
			if o.pintu == Vector2.ZERO: o.pintu = _pintu.pick_random() if not _pintu.is_empty() and o.jenis != "prajurit" else o.titik[0] if not o.titik.is_empty() else World.spawn
			o.pos = _dekat(o.pintu)
		o.ada = true
	elif not mau: _pulang(o); return
	o.bawa = -1
	if _hujan and o.jenis in ["warga", "bangsawan", "pedagang"]:
		if int(o.fase * 10.0) % 5 < 3: o.bawa = B.PAYUNG + int(o.fase * 7.0) % 2
		else: _teduh(o); return
	elif World.is_night() and (o.peran == "ronda" and o.id % 2 == 0 or o.peran == "rute" and o.fase < 3.0): o.bawa = B.LENTERA
	call("_" + o.peran, o)

func _pulang(o: Orang) -> void:
	_lepas(o)
	o.takut = 0.0
	var p := _pintu_dekat(o, _kamar if o.jenis == "murid" and not _kamar.is_empty() else _pintu)
	if o.jenis in ["warga", "calon"] and World.peta == Wil.RUMAH: p = World.tempat.get("gerbang_sekte", p)
	o.masuk = true
	if _awal or p == Vector2.INF or _perang and p.distance_to(o.pos) > 100.0 or not _pergi(o, p, 34.0, "diam", randf_range(2.0, 6.0)):
		if p != Vector2.INF and not _awal: _pintu.erase(p)      # pintu yang terkurung tidak dicoba lagi
		o.masuk = false
		o.ada = false
		o.t = randf_range(2.0, 6.0)
	o.pintu = p if p != Vector2.INF else o.pos

func _teduh(o: Orang) -> void:
	var p := _pintu_dekat(o, _pintu)
	if p == Vector2.INF or not _pergi(o, p + Vector2(randf_range(-12, 12), 0), 58.0, "diam", randf_range(8.0, 16.0), Vector2.DOWN): o.t = 5.0

func _laju(o: Orang) -> float: return 20.0 if o.lembar in ["o_warga3", "o_warga4", "o_tetua_l", "o_tetua_p"] else 25.0 + fposmod(o.fase, 1.0) * 9.0

func _rute(o: Orang) -> void:
	var n := o.titik.size()
	if _awal:
		o.i = randi() % n
		o.maju = 1 if randf() < 0.5 else -1
		var b: Vector2 = o.titik[clampi(o.i + 1, 0, n - 1)]
		o.pos = _dekat((o.titik[o.i] as Vector2).lerp(b, randf()) + Vector2(randf_range(-14, 14), randf_range(-14, 14)))
		o.t = randf() * 0.5
		return
	if o.i + o.maju < 0 or o.i + o.maju >= n:
		o.maju = -o.maju
		if randf() < 0.5: _teduh(o); return      # mampir sebentar ke toko atau rumah di dekat situ
	o.i = clampi(o.i + o.maju, 0, n - 1)
	var singgah := randf() < (0.35 if n < 6 else 0.05)
	if not _pergi(o, o.titik[o.i] + Vector2(randf_range(-14, 14), randf_range(-14, 14)), _laju(o), "diam", randf_range(1.5, 6.0) if singgah else 0.0, Vector2.from_angle(randf() * TAU) if singgah else Vector2.ZERO): _pulang(o)

func _anak(o: Orang) -> void:
	var p: Vector2 = o.titik[0] + Vector2.from_angle(randf() * TAU) * randf_range(20.0, 90.0)
	if randf() < 0.5:      # mengejar temannya
		var teman := _orang.filter(func(x: Orang) -> bool: return x != o and x.peran == "anak" and x.ada and x.pos.distance_to(o.pos) < 160.0)
		if not teman.is_empty(): p = teman.pick_random().pos
	if not _bebas(p) or not _pergi(o, p, randf_range(52.0, 66.0), "diam", randf_range(0.2, 1.8)): o.t = 0.3

func _diam(o: Orang) -> void:
	var hadap: Vector2 = Vector2.UP if o.jenis != "prajurit" else Vector2.DOWN
	for k: Dictionary in World.keramaian: if k.has("titik") and k.titik == o.titik[0]: hadap = k.hadap if k.hadap != Vector2.ZERO else hadap; break
	if o.jenis != "prajurit" and o.jenis != "murid_lain" and not _awal and randf() < 0.4:      # pindah ke lapak lain
		var lain := World.keramaian.filter(func(k: Dictionary) -> bool: return k.has("titik") and not "prajurit" in k.siapa and k.titik.distance_to(o.pos) < 400.0)
		if not lain.is_empty(): o.titik = [lain.pick_random().titik]
	_pergi(o, o.titik[0] + (Vector2(randf_range(-7, 7), randf_range(-2, 5)) if o.jenis != "prajurit" else Vector2.ZERO), _laju(o), "kerja" if o.jenis == "murid_lain" and World.tod < 0.7 else "diam", randf_range(8.0, 30.0), hadap)

func _lapak(o: Orang) -> void: _pergi(o, o.titik[0], 26.0, "kerja" if randf() < 0.3 else "diam", randf_range(2.0, 7.0), Vector2.DOWN)

func _sapu(o: Orang) -> void:
	var p: Vector2 = o.titik[0] + Vector2.from_angle(randf() * TAU) * randf_range(20.0, 110.0)
	if not _bebas(p) or not _pergi(o, p, 20.0, "kerja", randf_range(5.0, 12.0)): o.t = 0.3

func _pikul(o: Orang) -> void:
	o.i = 1 - o.i
	if _awal: o.pos = _dekat(o.titik[randi() % 2])
	if o.bawa < 0 and o.i == 1: o.bawa = B.PIKULAN if o.lembar == "o_warga1" else B.KARUNG
	if not _pergi(o, o.titik[o.i], 22.0 if o.i == 1 else 32.0, "diam", randf_range(2.0, 6.0)): _pulang(o)

func _ronda(o: Orang) -> void:
	if _awal: o.pos = _dekat(o.titik[o.i])
	o.i = (o.i + 1) % o.titik.size()
	if _awal or not _pergi(o, o.titik[o.i] + Vector2(14, 0) * (o.id % 2), 27.0, "diam", 2.5): o.t = 0.1 if _awal else 2.0

func _pendatang(o: Orang) -> void:
	var tuju: Array = ["pasar", "penginapan", "kedai_teh", "kuil_dewa"].filter(func(b: String) -> bool: return Sekte.bangunan.lv(b) > 0)
	var p: Vector2 = _depan(tuju.pick_random()) if not tuju.is_empty() and randf() < 0.75 else World.tempat.get("gerbang_sekte", World.spawn)
	if not _pergi(o, p + Vector2(randf_range(-40, 40), randf_range(0, 24)), _laju(o), "diam", randf_range(4.0, 14.0), Vector2.UP): o.t = 3.0

func _calon(o: Orang) -> void:
	var p: Vector2 = World.tempat.get("gerbang_sekte", World.spawn)
	var m: Array = Sekte.murid.calon().filter(func(c: Dictionary) -> bool: return c.no == o.id)
	var lutut: bool = not m.is_empty() and m[0].has("lutut")
	_pergi(o, p + Vector2((o.id * 17) % 72 - 36, (o.id * 11) % 30 - 6), 26.0, "duduk" if lutut else "diam", 20.0, Vector2.UP)

func _murid_kerja(o: Orang, m: Dictionary) -> void:
	var no := int(m.tugas.substr(2))
	var id: String = Sekte.bangunan.satu(no).get("id", "")
	var k: Array = KERJA.get(id, ["tepi", "diam", 0.25])
	if not _awal and randf() < k[2]:
		var p := _pesan(o, _sekitar(no, "tepi"))
		_lepas(o)
		if p != Vector2.INF:
			o.masuk = true
			o.pintu = p
			if not _pergi(o, p, 30.0, "diam", randf_range(5.0, 14.0)): o.masuk = false
			return
	var p := _pesan(o, _sekitar(no, k[0]))
	if p == Vector2.INF:      # tempatnya penuh
		p = _pesan(o, _sekitar(no, "keliling"))
		k = ["tepi", k[1]]
	if p == Vector2.INF: _latihan(o, m); return
	var pusat := _depan_no(no)
	_pergi(o, p, 30.0, k[1], randf_range(9.0, 24.0), p.direction_to(pusat) if k[0] == "tepi" or id == "arena" else Vector2.from_angle(randi() % 4 * PI / 2.0))

func _depan_no(no: int) -> Vector2:
	for b: Dictionary in World.buildings: if b.get("no", -1) == no: return Rect2(b.tapak.position * 16, b.tapak.size * 16).get_center()
	return World.spawn

## Murid tanpa tugas: arena, paviliun meditasi, atau berbaris di halaman. Yang malas mencari tempat duduk.
func _latihan(o: Orang, m: Dictionary) -> void:
	var pilih: Array = []
	for b: Dictionary in Sekte.bangunan.daftar():
		if b.lv <= 0: continue
		match b.id:
			"arena": pilih.append([_sekitar(b.no, "dalam"), "kerja", b.no]); pilih.append(pilih[-1])
			"meditasi", "urat_roh": pilih.append([_sekitar(b.no, "tepi"), "duduk", b.no])
			"taman", "kolam": if "malas" in m.watak or "pemimpi" in m.watak: pilih.append([_sekitar(b.no, "tepi"), "duduk", b.no])
	if "malas" in m.watak: pilih.append([_halaman, "duduk", 0])
	else: for z in 2: pilih.append([_halaman, "baris", 0])
	if m.pangkat in ["tetua", "wakil"]: pilih = pilih.map(func(x: Array) -> Array: return [x[0], "diam", x[2]])
	var p := Vector2.INF
	pilih.shuffle()
	for x: Array in pilih:
		p = _pesan(o, x[0])
		if p == Vector2.INF: continue
		var hadap := Vector2.DOWN if x[2] == 0 else p.direction_to(_depan_no(x[2]))
		if not _pergi(o, p, 30.0, x[1], randf_range(16.0, 40.0), hadap): o.t = 2.0
		return
	_keliling(o)

func _keliling(o: Orang) -> void:
	_lepas(o)
	var p: Vector2 = World.spawn + Vector2.from_angle(randf() * TAU) * randf_range(60.0, 16.0 * Sekte.bangunan.jari() * 0.8 if World.peta == Wil.RUMAH else 200.0)
	if not _bebas(p) or not _pergi(o, p, _laju(o), "diam", randf_range(3.0, 10.0)): o.t = 0.4

func _murid(o: Orang) -> void:
	var m: Dictionary = Sekte.murid.satu(o.id)
	if m.is_empty(): o.buang = true; return
	var bgn: Array = Sekte.bangunan.daftar().filter(func(b: Dictionary) -> bool: return b.lv > 0)
	var di := func(id: String) -> Array:
		var x: Array = bgn.filter(func(b: Dictionary) -> bool: return b.id == id)
		return [] if x.is_empty() else _sekitar(x[int(m.no) % x.size()].no, "tepi")
	if m.luka > 0:
		var p := _pesan(o, di.call("klinik") + di.call("asrama"))
		if p == Vector2.INF: p = _pesan(o, _halaman)
		_pergi(o, p if p != Vector2.INF else o.pos, 17.0, "duduk", 25.0, Vector2.DOWN)
		return
	if m.tugas.begins_with("garnisun"):
		if o.titik.is_empty(): for s: Dictionary in World.situs: if s.jenis in World.AMAN: o.titik.append(s.pusat); o.titik.append_array(s.gerbang)
		if _awal: o.pos = _dekat(o.titik[int(m.no) % o.titik.size()])
		if not _pergi(o, o.titik.pick_random() + Vector2(randf_range(-20, 20), randf_range(-20, 20)), 27.0, "siaga" if randf() < 0.3 else "diam", randf_range(6.0, 16.0)): o.t = 2.0
		return
	match _jam(o):
		"tidur":      # belum ada asrama: tidur duduk di halaman
			var p := _pesan(o, _halaman)
			_pergi(o, p if p != Vector2.INF else o.pos, 24.0, "duduk", 30.0, Vector2.DOWN)
		"makan":
			var p := _pesan(o, di.call("dapur"))
			if p != Vector2.INF and _pergi(o, p, 32.0, "duduk" if m.no % 3 else "diam", randf_range(10.0, 20.0), Vector2.UP): return
			_keliling(o)
		"santai":
			var kawan: Orang = _milik.get(int(m.sahabat))
			if kawan and kawan.ada and randf() < 0.6 and kawan.pos.distance_to(o.pos) < 700.0:
				_lepas(o)
				var p := _dekat(kawan.pos + Vector2(18, 0) * (1.0 if o.id > kawan.id else -1.0))
				if _pergi(o, p, 32.0, "diam", randf_range(10.0, 20.0), p.direction_to(kawan.pos)): return
			var p := _pesan(o, [di.call("kedai_teh"), di.call("taman"), di.call("kolam"), _halaman].filter(func(a: Array) -> bool: return not a.is_empty()).pick_random() if randf() < 0.7 and not _halaman.is_empty() else [])
			if p == Vector2.INF or not _pergi(o, p, _laju(o), "duduk" if randf() < 0.5 else "diam", randf_range(12.0, 26.0), Vector2.from_angle(randf() * TAU)): _keliling(o)
		_:
			if m.tugas.begins_with("b:"): _murid_kerja(o, m)
			elif _hujan and not _kamar.is_empty() and not ("rajin" in m.watak or "gigih" in m.watak or "nekat" in m.watak): _teduh(o)
			else: _latihan(o, m)

## Anak pemain: bayi di beranda, yang kecil berlarian, remaja berlatih, yang dewasa berjalan-jalan.
func _keluarga(o: Orang) -> void:
	var a: Dictionary = Sekte.keluarga.satu(o.id)
	var rumah := _depan("rumah_ketua")
	match a.get("tahap_umur", ""):
		"bayi": _pergi(o, rumah + Vector2(randf_range(-22, 22), randf_range(2, 16)), 7.0, "duduk", randf_range(6.0, 14.0), Vector2.DOWN)
		"kecil":
			var p := rumah + Vector2.from_angle(randf() * TAU) * randf_range(20.0, 120.0)
			var pl := _pemain()
			if pl and pl.position.distance_to(o.pos) < 220.0 and pl.position.distance_to(o.pos) > 40.0 and randf() < 0.4: p = pl.position + pl.position.direction_to(o.pos) * 24.0      # menghampiri orang tuanya
			if not _bebas(p) or not _pergi(o, p, randf_range(46.0, 62.0), "duduk" if randf() < 0.2 else "diam", randf_range(0.4, 3.0)): o.t = 0.3
		"remaja":
			var p := _dekat(rumah + Vector2(randf_range(-60, 60), randf_range(10, 70)))
			if randf() < 0.4 and Sekte.bangunan.lv("arena") > 0: p = _depan("arena") + Vector2(randf_range(-40, 40), 10)
			_pergi(o, p, 34.0, "kerja" if randf() < 0.7 else "duduk", randf_range(8.0, 20.0), Vector2.DOWN)
		_: _keliling(o)

# ---------------------------------------------------------------- langkah
func _process(dt: float) -> void:
	if not World.ready_data() or World.situs.is_empty() and World.keramaian.is_empty(): return
	_jatah = 2
	if get_tree().paused:
		if _tamu.is_empty() or not _siap: return
		for o: Orang in _tamu.values(): _langkah(o, dt); _gambar(o, dt)
		_buang_pergi()
		_perbarui_tulisan(dt)
		return
	if _baris < N: _pindai()
	if not _siap: return
	_suasana_t -= dt
	if _suasana_t <= 0.0: _suasana_t = 0.5; _suasana()
	_hitung += 1
	var ct := get_canvas_transform()
	var layar := get_viewport_rect().grow(44.0)
	var n := 0
	var buang := false
	for k in _orang.size():
		var o := _orang[k]
		o.lag += dt
		var tampak := n < LAYAR_MAKS and layar.has_point(ct * o.pos)
		if tampak:
			n += 1
			_dekat_pemain(o, o.lag)
		elif (_hitung + k) % 30: 
			if o.tampak: _sembunyi(o)
			continue
		_langkah(o, o.lag)
		if tampak: _gambar(o, o.lag)
		elif o.tampak: _sembunyi(o)
		buang = buang or o.buang
		o.lag = 0.0
	if buang: _buang_pergi()
	_celoteh(dt)
	_cari_bidik()
	_perbarui_tulisan(dt)

func _buang_pergi() -> void:
	for k in range(_orang.size() - 1, -1, -1):
		var o := _orang[k]
		if not o.buang or o.tampak and o.alfa > 0.0: continue
		_sembunyi(o)
		_lepas(o)
		if o.peran == "tamu": _tamu.erase(o.id)
		_orang.remove_at(k)

func _langkah(o: Orang, dt: float) -> void:
	o.alfa = move_toward(o.alfa, 1.0 if o.ada and not o.buang else 0.0, dt * 3.0)
	o.ucap_t -= dt
	if o.ucap_t <= 0.0: o.ucap = ""
	if o.tahan > 0.0: o.tahan -= dt; return
	o.t -= dt
	if o.jalur.is_empty():
		if o.t <= 0.0 and not o.buang: _putuskan(o)
		return
	var sisa := o.laju * dt
	while sisa > 0.0 and o.ke < o.jalur.size():
		var d := o.jalur[o.ke] - o.pos
		var l := d.length()
		if l > 0.5: o.arah = d / l
		if l <= sisa:
			o.pos = o.jalur[o.ke]
			o.ke += 1
			o.langkah += l
			sisa -= l
		else:
			o.pos += d / l * sisa
			o.langkah += sisa
			sisa = 0.0
	if o.ke >= o.jalur.size(): _sampai(o)
	elif o.tampak and o.peran != "tamu" and not _bebas(o.pos + o.arah * minf(9.0, o.pos.distance_to(o.jalur[o.ke]))): o.jalur.clear(); o.masuk = false; o.t = 0.1      # dinding atau api yang baru muncul

## Yang hanya berlaku di sekitar pemain: menyingkir, memberi jalan, lari dari pertarungan, dan kagum.
func _dekat_pemain(o: Orang, dt: float) -> void:
	var pl := _pemain()
	if pl == null or not o.ada or o.peran == "tamu": return
	o.kagum -= dt
	o.takut -= dt
	var ke := o.pos - pl.position
	var d := ke.length()
	if not _bahaya.is_empty() and o.takut <= 0.0:
		for q in _bahaya:
			var a := Vector2(q.x, q.y)
			var j := a.distance_to(o.pos)
			var kuat: bool = o.jenis in ["murid", "prajurit", "murid_lain"]
			if j > (75.0 if kuat else 140.0): continue
			if _jatah <= 0: return      # giliran bingkai berikutnya
			_lari(o, a, kuat)
			return
	if d < 13.0 and pl.get("z") < 6.0:      # memberi jalan; pemain tidak pernah tertahan
		var geser := (ke / d if d > 0.1 else Vector2.from_angle(o.fase)) * 55.0 * dt
		if _bebas(o.pos + geser * 2.0 + geser.normalized() * 4.0): o.pos += geser
		if o.ke < o.jalur.size() and not _lurus(o.pos, o.jalur[o.ke]): o.jalur.clear(); o.masuk = false; o.t = 0.1
	if o.kagum > 0.0 or o.takut > 0.0 or o.tahan > 0.0 or o.masuk or d > 56.0: return
	if o.jenis in ["murid", "calon", "keluarga"]:
		o.kagum = randf_range(20.0, 40.0)
		if d < 44.0 and randf() < 0.5: o.tahan = 1.3; _hadap(o, pl)
	elif _topeng != "":
		o.kagum = randf_range(25.0, 60.0)
		if randf() < 0.12 and o.jenis != "anak": _ucapkan(o, _pilih(Kata.SAMAR[_topeng])); o.tahan = 2.0; _hadap(o, pl)
	elif _undak >= 3:      # Nascent Soul ke atas: orang biasa merasakannya
		o.kagum = randf_range(14.0, 30.0)
		o.tahan = randf_range(1.6, 3.0)
		_hadap(o, pl)
		if randf() < 0.25: _ucapkan(o, _pilih(Kata.KAGUM_ANAK if o.jenis == "anak" else Kata.KAGUM))

func _hadap(o: Orang, pl: Node2D) -> void: if o.pos.distance_to(pl.position) > 1.0: o.arah = o.pos.direction_to(pl.position)

func _lari(o: Orang, a: Vector2, kuat: bool) -> void:
	o.takut = 5.0
	o.tahan = 0.0
	_lepas(o)
	if kuat:      # mundur, lalu berjaga
		var p := o.pos + a.direction_to(o.pos) * 60.0
		if _bebas(p): _pergi(o, p, 70.0, "siaga", 5.0, p.direction_to(a))
		else: o.jalur.clear(); o.arah = o.pos.direction_to(a); o.laku = "siaga"; o.t = 4.0
		return
	var best := INF
	var p := Vector2.INF
	for q in _pintu:
		var n := o.pos.distance_to(q) - 0.8 * a.distance_to(q)
		if n < best: best = n; p = q
	if p == Vector2.INF: p = _dekat(o.pos + a.direction_to(o.pos) * 150.0)
	o.masuk = true
	if not _pergi(o, p, 88.0, "diam", randf_range(8.0, 16.0)): o.masuk = false
	o.pintu = p
	if randf() < 0.25: _ucapkan(o, _pilih(Kata.TAKUT))

# ---------------------------------------------------------------- gambar
func _buat_atlas() -> void:
	if _atlas == null:
		var im := Image.create(1024, 896, false, Image.FORMAT_RGBA8)
		var p := Vector2i(1, 1)
		var tinggi := 0
		for n: String in LEMBAR + DEWASA + ["shadow"]:
			var s := Art.tex(n, Vector2i(192, 96)).get_image()
			if s.is_compressed(): s.decompress()
			s.convert(Image.FORMAT_RGBA8)
			if p.x + s.get_width() + 1 > im.get_width(): p = Vector2i(1, p.y + tinggi + 1); tinggi = 0
			im.blit_rect(s, Rect2i(Vector2i.ZERO, s.get_size()), p)
			_kotak[n] = Vector2(p)
			p.x += s.get_width() + 1
			tinggi = maxi(tinggi, s.get_height())
		assert(p.y + tinggi <= im.get_height())
		_atlas = ImageTexture.create_from_image(im)

func _ambil(kolam: Array[RID], induk: RID, bahan: RID) -> RID:
	var r: RID
	if kolam.is_empty():
		r = RenderingServer.canvas_item_create()
		RenderingServer.canvas_item_set_parent(r, induk)
		RenderingServer.canvas_item_set_material(r, bahan)
		RenderingServer.canvas_item_set_default_texture_filter(r, RenderingServer.CANVAS_ITEM_TEXTURE_FILTER_NEAREST)
		_semua.append(r)
	else:
		r = kolam.pop_back()
		RenderingServer.canvas_item_set_visible(r, true)
	return r

func _sembunyi(o: Orang) -> void:
	if not o.tampak: return
	o.tampak = false
	o.kunci = -1
	for q: Array in [[o.r, _kolam], [o.b, _kolam_b]]:
		if not (q[0] as RID).is_valid(): continue
		RenderingServer.canvas_item_clear(q[0])
		RenderingServer.canvas_item_set_visible(q[0], false)
		q[1].append(q[0])
	o.r = RID()
	o.b = RID()

func _gambar(o: Orang, _dt: float) -> void:
	if o.alfa <= 0.0: _sembunyi(o); return
	if not o.tampak:
		o.tampak = true
		o.r = _ambil(_kolam, get_canvas_item(), _bahan.get_rid())
		var ob := get_node_or_null("../Objects")
		if World.miring and ob: o.b = _ambil(_kolam_b, ob._root_s.get_canvas_item(), ob._mat_s.get_rid())
	var m := World.layar(o.arah)
	var baris := 2 if absf(m.x) >= absf(m.y) * 0.9 else 0 if m.y > 0.0 else 1
	var kol := 0
	if o.takut > 0.0 and o.laku == "siaga" and o.jalur.is_empty(): kol = 4
	elif not o.jalur.is_empty() and o.tahan <= 0.0: kol = int(o.langkah * 0.16) % 4
	elif o.tahan <= 0.0:
		var now := Time.get_ticks_msec() * 0.001
		match o.laku:
			"kerja": kol = 4 + int((now + o.fase) * 1.7) % 2 if fposmod(now + o.fase, 9.0) < 7.0 else 0
			"baris": kol = [0, 4, 5, 5][int(now * 1.5) % 4]      # satu barisan bergerak serempak
			"duduk": kol = 6
			"siaga": kol = 4
	var balik := baris == 2 and m.x < 0.0
	var maju := 0.0      # di dalam tapak bangunan datar: diurutkan seolah berdiri di tepi depannya
	var tapak: Variant = _dalam.get(World.tile(o.pos))
	if tapak is Rect2: maju = minf(tapak.end.x - o.pos.x, tapak.end.y - o.pos.y) + 1.0 if World.miring else tapak.end.y - o.pos.y + 1.0
	var at := o.pos + World.naik(Vector2(0, maju))
	RenderingServer.canvas_item_set_transform(o.r, World.tegak(at))
	RenderingServer.canvas_item_set_modulate(o.r, Color(1, 1, 1, o.alfa))
	if o.bawa == B.LENTERA and _hitung % 12 == 0: get_tree().call_group("lighting", "add_light", o.pos, 44.0, Color(1.0, 0.68, 0.34), 0.5, 0.4)
	if o.b.is_valid(): RenderingServer.canvas_item_set_transform(o.b, World.tegak(o.pos.round()))
	var kunci := kol | baris << 3 | int(balik) << 5 | (o.bawa + 1) << 6 | int(maju) << 10
	if kunci == o.kunci: return
	o.kunci = kunci
	var kecil := o.lembar.begins_with("o_anak") or o.lembar.begins_with("o_remaja")
	var u := Vector2(16, 24) if kecil else Vector2(24, 32)
	var sumber := Rect2(_kotak[o.lembar] + Vector2(kol, baris) * u, u)
	var ke := Rect2(-u.x * 0.5, -u.y - maju, u.x * (-1.0 if balik else 1.0), u.y)
	RenderingServer.canvas_item_clear(o.r)
	if not World.miring: RenderingServer.canvas_item_add_texture_rect_region(o.r, Rect2(-10, -4 - maju, 20, 8), _atlas.get_rid(), Rect2(_kotak.shadow, Vector2(24, 10)), Color(1, 1, 1, 0.85))
	var bawa := Rect2(_kotak.o_bawaan + Vector2(32 * o.bawa, 0), Vector2(32, 32))
	var di := Rect2(-16, -32 - maju, 32 * (-1.0 if balik else 1.0), 32)
	if o.bawa >= 0 and baris == 1 and o.bawa != B.PAYUNG and o.bawa != B.PAYUNG2: RenderingServer.canvas_item_add_texture_rect_region(o.r, di, _atlas.get_rid(), bawa)
	RenderingServer.canvas_item_add_texture_rect_region(o.r, ke, _atlas.get_rid(), sumber, o.warna)
	if o.bawa >= 0 and (baris != 1 or o.bawa in [B.PAYUNG, B.PAYUNG2]): RenderingServer.canvas_item_add_texture_rect_region(o.r, di, _atlas.get_rid(), bawa)
	if o.b.is_valid():
		RenderingServer.canvas_item_clear(o.b)
		RenderingServer.canvas_item_add_texture_rect_region(o.b, Rect2(ke.position + Vector2(0, maju), ke.size), _atlas.get_rid(), sumber, Color(0, 0, 0))

# ---------------------------------------------------------------- bicara
## Yang belum terdengar lebih dulu.
func _pilih(daftar: Array) -> String:
	var baru := daftar.filter(func(k: String) -> bool: return not _sudah.has(k))
	if baru.is_empty():
		for k: String in daftar: _sudah.erase(k)
		baru = daftar
	var k: String = baru.pick_random()
	_sudah[k] = true
	return k

## Satu suara pada satu waktu; paksa = jawaban untuk pemain, menggantikan yang lain.
func _ucapkan(o: Orang, teks: String, paksa := false, detik := 0.0) -> void:
	for x in _orang:
		if x.ucap == "" or x == o or x.peran == "tamu": continue
		if not paksa: return
		x.ucap = ""
	o.ucap = teks
	o.ucap_t = detik if detik > 0.0 else 2.2 + teks.length() * 0.05

func _celoteh(dt: float) -> void:
	_celoteh_t -= dt
	if _celoteh_t > 0.0: return
	_celoteh_t = randf_range(7.0, 14.0)
	var pl := _pemain()
	if pl == null or not _bahaya.is_empty(): return
	var dekat := _orang.filter(func(o: Orang) -> bool: return o.tampak and o.ada and not o.masuk and o.peran != "tamu" and o.pos.distance_to(pl.position) < 110.0)
	if not dekat.is_empty():
		var o: Orang = dekat.pick_random()
		_ucapkan(o, _jawab(o))

func sapa(o: Orang) -> void:
	var pl := _pemain()
	_ucapkan(o, _jawab(o), true)
	o.tahan = o.ucap_t
	o.kagum = 20.0
	if pl: _hadap(o, pl)
	Sfx.play("talk", o.pos, -4.0)

func _jawab(o: Orang) -> String:
	if o.jenis != "keluarga" and not Wil.ada(World.peta): return _jawab_pulau(o)
	match o.jenis:
		"murid": return _jawab_murid(Sekte.murid.satu(o.id))
		"keluarga": return _pilih(Kata.ANAKKU.get(Sekte.keluarga.satu(o.id).get("tahap_umur", ""), Kata.ANAKKU.kecil))
		"calon": return _pilih(Kata.LUTUT if o.laku == "duduk" else Kata.CALON)
		"anak": return _pilih(Kata.ANAK)
		"prajurit": return _pilih(Kata.PRAJURIT if _tuan != "kita" or _topeng != "" and World.peta != Wil.RUMAH else Kata.PRAJURIT_KITA if Sekte.perang.ancaman().is_empty() else Kata.PRAJURIT_SIAGA)
	if _topeng != "" and randf() < 0.35: return _pilih(Kata.SAMAR[_topeng])
	if _hujan and randf() < 0.5: return _pilih(Kata.BASAH)
	if _kabar != "" and randf() < 0.55: return _pilih(Kata.KABAR[_kabar])
	if o.peran == "lapak": return _pilih(Kata.PEDAGANG)
	if o.jenis == "murid_lain": return _pilih(Kata.MURID_LAIN_KENAL if _topeng == "" and GS.syarat("sesudah:final") else Kata.MURID_LAIN)
	if _resah > 50.0 and randf() < 0.6: return _pilih(Kata.RESAH)
	if _topeng == "" and World.peta == Wil.RUMAH and randf() < 0.6: return _pilih(Kata.TAMU)
	if _tuan == "kita" and _topeng == "" and World.peta != Wil.RUMAH and randf() < 0.4: return _pilih(Kata.KITA)
	if World.is_night() and randf() < 0.5: return _pilih(Kata.TIDUR)
	if o.jenis == "warga" and randf() < 0.4:
		var cerita := []
		for c: Array in Kata.CERITA: if GS.syarat(c[0]): cerita = c[1]
		if not cerita.is_empty(): return _pilih(cerita)
	return _pilih({"bangsawan": Kata.BANGSAWAN, "pedagang": Kata.PEDAGANG}.get(o.jenis, Kata.WARGA))

## Orang pulau: badai di timur, kejadian terakhir di pulau mereka, lalu keseharian.
func _jawab_pulau(o: Orang) -> String:
	if o.jenis == "murid_lain" and World.tempat.has("kemah_void") and o.pos.distance_to(World.tempat.kemah_void) < 230.0: return _pilih(Kata.KEMAH_VOID)
	if o.jenis == "anak": return _pilih(Kata.ANAK_PULAU)
	if _topeng != "" and randf() < 0.35: return _pilih(Kata.SAMAR[_topeng])
	if _hujan and randf() < 0.4: return _pilih(Kata.BASAH)
	if randf() < 0.3 and not GS.bendera.has("benua"): return _pilih(Kata.BADAI[clampi(ceili(Sekte.rintis.badai() * 3.0), 0, 3)])
	if o.jenis == "prajurit": return _pilih(Kata.PRAJURIT)
	if o.peran == "lapak" and randf() < 0.6: return _pilih(Kata.PEDAGANG_PULAU)
	var isi: Array = Kata.PULAU.get(World.peta, []).filter(func(c: Array) -> bool: return GS.syarat(c[0]))
	if not isi.is_empty() and randf() < 0.75: return _pilih(isi[-1][1] if randf() < 0.7 else isi[0][1])
	return _pilih(Kata.TIDUR if World.is_night() else Kata.WARGA_PULAU)

## Luka dan kejadian yang masih baru didahulukan; selebihnya diundi antara watak, asal, tugas, dan kesetiaan.
func _jawab_murid(m: Dictionary) -> String:
	if m.is_empty(): return "..."
	if m.luka > 0 and randf() < 0.7: return _pilih(Kata.LUKA)
	if randf() < 0.4 and not Sekte.perang.ancaman().is_empty(): return _pilih(Kata.ANCAMAN)
	for z in range(m.riwayat.size() - 1, maxi(-1, m.riwayat.size() - 4), -1):
		var c: String = m.riwayat[z]
		if not c.begins_with("Hari ") or Sekte.hari - int(c.get_slice(" ", 1)) > 8 or _sudah.has(str(m.no) + c): continue
		var isi := c.substr(c.find(": ") + 2)
		for q: Array in Kata.RIWAYAT:
			if not isi.begins_with(q[0]): continue
			_sudah[str(m.no) + c] = true
			return q[1].replace("{x}", isi.substr(q[0].length()).trim_suffix(".").get_slice(".", 0))
	var pilih: Array = [Kata.WATAK.get(m.watak[0], []), Kata.WATAK.get(m.watak[1], []), Kata.WATAK.get(m.watak[0], [])]
	if m.setia < 30.0: pilih = [Kata.SETIA_RENDAH, Kata.SETIA_RENDAH, pilih[0]]
	elif m.setia > 80.0: pilih.append(Kata.SETIA_TINGGI)
	if Kata.ASAL.has(m.asal): pilih.append([Kata.ASAL[m.asal]])
	if m.pangkat in ["tetua", "wakil"]: pilih.append(Kata.TETUA)
	var kerja: String = Sekte.bangunan.satu(int(m.tugas.substr(2))).get("id", "") if m.tugas.begins_with("b:") else m.tugas.get_slice(":", 0)
	if Kata.TUGAS.has(kerja): pilih.append(Kata.TUGAS[kerja]); if kerja != "": pilih.append(Kata.TUGAS[kerja])
	if _hujan: pilih.append(Kata.HUJAN)
	elif World.is_night(): pilih.append(Kata.MALAM)
	elif World.tod < 0.32: pilih.append(Kata.PAGI)
	pilih = pilih.filter(func(a: Array) -> bool: return not a.is_empty())
	return _pilih(pilih.pick_random()) if not pilih.is_empty() else "Salam, Ketua."

## Sasaran sapaan: warga cerita, perahu, dan tanaman didahulukan karena tombolnya sama.
func _cari_bidik() -> void:
	if _hitung % 5: return
	_bidik = null
	var pl := _pemain()
	if pl == null or pl.get("dead") or not _bahaya.is_empty() or pl.get("z") > 4.0: return
	var p := pl.position
	for n in World.npcs: if p.distance_to(n.pos) + (14.0 if n.get("ikut", false) else 0.0) < 34.0: return
	if World.gerbang != Vector2.ZERO and p.distance_to(World.gerbang) < 44.0: return
	var c := World.tile(p)
	for y in range(c.y - 1, c.y + 2):
		for x in range(c.x - 1, c.x + 2):
			if World.inside(Vector2i(x, y)) and World.HARVEST.has(World.obj[y * N + x]) and p.distance_to(World.center(Vector2i(x, y))) < 26.0: return
	_gedung = World.buildings.any(func(b: Dictionary) -> bool: return b.has("no") and p.distance_to(p.clamp(Vector2(b.tapak.position * 16), Vector2(b.tapak.end * 16))) < 20.0) \
		or World.tempat.keys().any(func(k: String) -> bool: return (k.begins_with("rintis_") and Sekte.rintis.terbuka("bangun") or k in ["pasar", "papan"] and Wil.PULAU.has(World.peta) and Sekte.dagang()) and p.distance_to(World.tempat[k]) < 44.0)      # sama dengan _titik_buka di hud.gd
	var best := SAPA
	for o in _orang:
		if not o.tampak or not o.ada or o.masuk or o.peran == "tamu": continue
		var d := o.pos.distance_to(p) - (8.0 if o.nama != "" else 0.0)
		if d < best: best = d; _bidik = o

func _unhandled_input(e: InputEvent) -> void:
	if get_tree().paused or e.is_echo() or _bidik == null: return
	if not e.is_action_pressed("sapa") and (_gedung or not e.is_action_pressed("interact")): return
	sapa(_bidik)
	get_viewport().set_input_as_handled()

func _perbarui_tulisan(dt: float) -> void:
	if is_instance_valid(_tulis) and _tulis.is_inside_tree(): _tulis.queue_redraw()

func _di_layar(p: Vector2, naik: float) -> Vector2:
	return (get_canvas_transform() * p - Vector2(0, naik)) * float((get_viewport().get_parent() as SubViewportContainer).stretch_shrink)

func _gambar_tulisan() -> void:
	if not is_inside_tree() or get_viewport() == null: return
	var pakai: Array[Rect2] = []
	var f := K.font()
	var luas := _tulis.size
	if _bidik and _bidik.tampak and _bidik.ucap == "" and not get_tree().paused:
		var o := _bidik
		var t: String = "Sapa " + (o.nama if o.nama != "" else {"pedagang": "pedagang", "bangsawan": "bangsawan", "prajurit": "prajurit", "anak": "anak itu", "murid_lain": "murid itu"}.get(o.jenis, "warga"))
		var p := _di_layar(o.pos, -14.0 if _gedung else 40.0).round()      # di depan gedung petunjuk HUD sudah ada di atas kepala
		var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
		var kunci := "" if Bus.sentuh else Bus.tombol("sapa" if _gedung else "interact")
		var kw := maxf(30.0, f.get_string_size(kunci, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 14.0)
		w += kw - 30.0
		var x := p.x - (w + 58) * 0.5
		_tulis.draw_rect(Rect2(x, p.y - 22, w + 58, 44), Color(K.INK, 0.88))
		_tulis.draw_rect(Rect2(x, p.y + 19, w + 58, 3), K.GOLD if o.jenis in ["murid", "keluarga"] else K.JADE)
		if kunci != "": _tulis.draw_rect(Rect2(x + 7, p.y - 15, kw, 30), K.PAPER)
		K.text_mid(_tulis, "isi", kunci, Vector2(x + 7 + kw * 0.5, p.y), 22, K.INK)
		K.text_at(_tulis, "isi", t, Vector2(x + 17 + kw, p.y + 9), 24, K.PAPER)
		pakai.append(Rect2(x, p.y - 22, w + 58, 44))
	var hud := get_tree().get_first_node_in_group("hud")
	if hud and hud.prompt and hud.prompt.visible: pakai.append(hud._kotak_prompt())      # petunjuk tombol selalu terbaca
	if hud and hud.ada_spanduk(): return      # nama peta dulu, celetukan belakangan
	if _pemain(): pakai.append(Rect2(_di_layar(_pemain().position, 34.0) - Vector2(36, 0), Vector2(72, 130)))      # wajah pemain jangan tertutup
	for o in _orang:
		if o.ucap == "" or not o.tampak: continue
		var p := _di_layar(o.pos, 24.0 if o.lembar.begins_with("o_anak") else 34.0).round()
		if not Rect2(luas * 0.06, luas * 0.88).has_point(p) or p.x > luas.x * 0.74 and p.y < luas.y * 0.6 or p.x < luas.x * 0.25 and p.y < luas.y * 0.3: continue      # di bawah panel HUD
		var s := f.get_multiline_string_size(o.ucap, HORIZONTAL_ALIGNMENT_CENTER, 380, 21)
		var w := maxf(minf(s.x, 380.0), f.get_string_size(o.nama, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x)
		var kepala := 24.0 if o.nama != "" else 0.0
		var r := Rect2(p.x - w * 0.5 - 16, p.y - s.y - kepala - 28, w + 32, s.y + kepala + 16)
		for q in pakai: if r.grow(6).intersects(q): r.position.y = q.position.y - r.size.y - 10
		var kiri := luas.x * 0.27 if r.position.y < luas.y * 0.17 else 12.0      # panel HUD di kiri atas dan kanan
		r.position = r.position.clamp(Vector2(kiri, 12), Vector2(luas.x * (0.78 if r.position.y < luas.y * 0.55 else 0.99), luas.y - 12) - r.size).round()
		pakai.append(r)
		_tulis.draw_rect(r.grow(3), K.INK)
		_tulis.draw_rect(r, K.PAPER)
		if r.end.y < p.y:
			_tulis.draw_colored_polygon(PackedVector2Array([Vector2(p.x - 12, r.end.y + 1), Vector2(p.x + 12, r.end.y + 1), Vector2(p.x, r.end.y + 15)]), K.INK)
			_tulis.draw_colored_polygon(PackedVector2Array([Vector2(p.x - 8, r.end.y - 1), Vector2(p.x + 8, r.end.y - 1), Vector2(p.x, r.end.y + 9)]), K.PAPER)
		if o.nama != "": _tulis.draw_string(f, r.position + Vector2(16, 24), o.nama, HORIZONTAL_ALIGNMENT_CENTER, w, 19, K.CIN_DK)
		_tulis.draw_multiline_string(f, r.position + Vector2(16, 8 + kepala + f.get_ascent(21)), o.ucap, HORIZONTAL_ALIGNMENT_CENTER, w + 1, 21, -1, K.INK)

# ---------------------------------------------------------------- pembeli lapak
func undang(titik: Vector2, opsi := {}) -> int:
	if not _siap: return -1
	_tamu_no += 1
	var o := _tambah("tamu", "tamu", opsi.get("lembar", ""))
	assert(_kotak.has(o.lembar), "lembar orang tidak dikenal: " + o.lembar)
	o.id = _tamu_no
	o.ada = true
	_tamu[o.id] = o
	var dari: Vector2 = opsi.get("dari", Vector2.INF)
	if dari == Vector2.INF:
		var jauh := _pintu.filter(func(p: Vector2) -> bool: return p.distance_to(titik) > 90.0 and p.distance_to(titik) < 340.0)
		dari = jauh.pick_random() if not jauh.is_empty() else titik + Vector2.from_angle(randf() * TAU) * 90.0
	o.pos = _dekat(dari)
	o.pintu = o.pos
	if not _pergi(o, titik, opsi.get("laju", 34.0), "diam", 1e9, opsi.get("hadap", Vector2.UP)):      # tidak ada jalannya: muncul di tempat
		o.pos = _dekat(titik)
		_sampai.call_deferred(o)
	return o.id

func posisi(id: int) -> Vector2: return _tamu[id].pos if _tamu.has(id) and not _tamu[id].buang else Vector2.INF

func katakan(id: int, teks: String, detik := 0.0) -> void: if _tamu.has(id): _ucapkan(_tamu[id], teks, true, detik)

func pulangkan(id: int, ucapan := "") -> void:
	var o: Orang = _tamu.get(id)
	if o == null or o.masuk or o.buang: return
	if ucapan != "": _ucapkan(o, ucapan, true)
	o.masuk = true
	if not _pergi(o, _pintu_dekat(o, _pintu) if randf() < 0.5 and not _pintu.is_empty() else o.pintu, 36.0): _sampai(o)
