extends Node2D
## Lapak pemain di dunia: tikar, tumpukan barang yang menyusut saat laku, peneduh, pembeli yang mendekat, dan kamera selama berjualan.
## Hanya tampilan; dibuat dan dikendalikan ui/sekte/lapak.gd. Orangnya dipinjam dari actors/ramai.gd; tanpa itu lapak tetap jalan, pembelinya saja yang tidak tampak.
signal dibayar(no: int, uang: int)      # pembeli harga pas sudah sampai dan membayar
const K := preload("res://ui/kit.gd")
const Ramai := preload("res://actors/ramai.gd")
const TIKAR := Vector2(60, 38)
const TEMPAT: Array[Vector2] = [Vector2(48, 6), Vector2(16, 40), Vector2(-14, 42), Vector2(58, 32), Vector2(-46, 34), Vector2(38, 54), Vector2(4, 62), Vector2(-34, 58)]
const TUMPUK: Array[Vector2] = [Vector2(-4, -2), Vector2(4, -2), Vector2(0, 1), Vector2(0, -7), Vector2(-5, -8)]
const TINGGI := 0.34                    # letak lapak di layar: sepertiga atas, sisanya untuk panel

class Tegak extends Node2D:             # benda berdiri di atas tikar
	var gambar: Texture2D
	var kotak := Rect2()
	var titik: Array[Vector2] = [Vector2.ZERO]
	var loncat := 0.0
	func _process(dt: float) -> void:
		if loncat <= 0.0: return
		loncat = maxf(0.0, loncat - dt * 3.0)
		queue_redraw()
	func _draw() -> void:
		var naik := Vector2(0, -6.0 * sin(loncat * PI)).round()
		for p in titik: draw_texture_rect_region(gambar, Rect2(p - Vector2(kotak.size.x * 0.5, kotak.size.y) + naik, kotak.size), kotak)

static var _kecil := {}                 # id barang -> gambar 12x12
var bicara := -1                        # nomor pembeli yang sedang dilayani: diberi panah
var _tumpuk: Array[Tegak] = []
var _isi: Array[int] = []
var _orang := {}                        # no pembeli -> {id (ramai), tempat, teks, uang, sisa (detik sampai pulang; INF = menunggu)}
var _ramai: Node
var _cam: Camera2D
var _pandang: Vector2
var _panah: Node2D
var _petak: Array[Vector2i] = []        # petak di bawah tikar yang ditutup supaya orang lewat berjalan memutar
var _pl: Node2D

func _ready() -> void:
	y_sort_enabled = true
	process_mode = PROCESS_MODE_ALWAYS
	process_priority = 1                # sesudah ramai: menyapa warga dimatikan selama berjualan
	_ramai = get_tree().get_first_node_in_group("ramai")
	if _ramai: _ramai.pembeli_tiba.connect(_tiba)
	_pl = get_tree().get_first_node_in_group("player")
	position = _cari(_pl.position)
	_pl.position = position + Vector2(-4, -27)
	_pl.transform = World.tegak(_pl.position)
	_pl.vel = Vector2.ZERO
	_pl.facing = Vector2(0, 1)
	_pl.process_mode = PROCESS_MODE_DISABLED
	_pl.queue_redraw()
	var kelas: int = Sekte.lapak.tingkat() / 2
	var tikar := Node2D.new()
	tikar.position = -TIKAR * 0.5       # pojok belakang: selalu digambar sebelum yang berdiri di dekatnya
	tikar.draw.connect(func() -> void:
		tikar.draw_rect(Rect2(Vector2(1, 2), TIKAR), Color(0, 0, 0, 0.25))
		tikar.draw_texture_rect_region(Art.tex("lapak_tikar"), Rect2(Vector2.ZERO, TIKAR), Rect2(Vector2(TIKAR.x * kelas, 0), TIKAR)))
	add_child(tikar)
	_tegak(Vector2(-27, -17) if kelas > 0 else Vector2(-42, -12), Art.tex("lapak_payung"), Rect2(48 * kelas, 0, 48, 64))
	var jenis: int = Sekte.lapak.s.sesi.barang.size()
	for i in jenis:
		var g := _kecilkan(Sekte.lapak.s.sesi.barang[i].id)
		_tumpuk.append(_tegak(Vector2(-19 + i % 3 * 19, (-6 if jenis > 3 else 3) + i / 3 * 17), g, Rect2(Vector2.ZERO, g.get_size())))
		_isi.append(0)
	segar()
	_panah = Node2D.new()
	_panah.z_index = 120                # di atas Lighting, supaya malam pun terbaca
	_panah.draw.connect(func() -> void:
		var y := roundf(sin(Time.get_ticks_msec() * 0.006) * 2.0) - 38.0
		_panah.draw_colored_polygon(PackedVector2Array([Vector2(-7, y - 7), Vector2(7, y - 7), Vector2(0, y + 3)]), K.INK)
		_panah.draw_colored_polygon(PackedVector2Array([Vector2(-5, y - 6), Vector2(5, y - 6), Vector2(0, y + 1)]), K.GOLD))
	add_child(_panah)
	var v := get_viewport()
	_pandang = v.canvas_transform.affine_inverse() * (v.get_visible_rect().size * 0.5)
	if not World.miring:
		_cam = Camera2D.new()
		_cam.limit_left = 0; _cam.limit_top = 0; _cam.limit_right = World.N * World.T; _cam.limit_bottom = World.N * World.T
		add_child(_cam)
		_cam.make_current()
	_kamera(0.0)
	if _ramai == null: return
	for y in range(-2, 2): for x in range(-2, 3):
		var t := World.tile(position + Vector2(x, y) * 16.0)
		var beda := (World.center(t) - position).abs()
		if beda.x > 30.0 or beda.y > 36.0 or _ramai._grid.is_point_solid(t) or TEMPAT.any(func(p: Vector2) -> bool: return World.tile(position + p) == t): continue
		_petak.append(t)
		_ramai._grid.set_point_solid(t, true)

func _exit_tree() -> void:
	for no: int in _orang: if is_instance_valid(_ramai): _ramai.pulangkan(_orang[no].id)
	if is_instance_valid(_ramai): for t in _petak: _ramai._petak_berubah(t)
	if not is_instance_valid(_pl): return
	_pl.process_mode = PROCESS_MODE_INHERIT
	if not World.miring and _pl.is_inside_tree(): _pl.cam.make_current()

func _tegak(p: Vector2, gambar: Texture2D, kotak: Rect2) -> Tegak:
	var n := Tegak.new()
	n.transform = World.tegak(p)
	n.gambar = gambar
	n.kotak = kotak
	add_child(n)
	return n

static func _kecilkan(id: String) -> Texture2D:
	if not _kecil.has(id):
		var im := K.icon(id).get_image()
		if im.is_compressed(): im.decompress()
		im.convert(Image.FORMAT_RGBA8)
		im.resize(12, 12, Image.INTERPOLATE_TRILINEAR)
		for y in 12: for x in 12:
			var c := im.get_pixel(x, y)
			im.set_pixel(x, y, Color(c, 1.0 if c.a > 0.45 else 0.0))
		_kecil[id] = ImageTexture.create_from_image(im)
	return _kecil[id]

## Tempat lapang terdekat: tikarnya muat, pembeli bisa berdiri, dan tidak tertutup bangunan di depannya.
func _cari(p: Vector2) -> Vector2:
	for longgar: bool in [false, true]:
		for r in range(0, 400, 16):
			for k in maxi(1, r / 8):
				var c := (p + Vector2.from_angle(k * TAU / maxi(1, r / 8)) * r).round()
				if _muat(c, longgar): return c
	return p
func _muat(c: Vector2, longgar: bool) -> bool:
	for y in range(-32, 49, 16): for x in range(-48, 65, 16):
		var q := c + Vector2(x, y)
		if World.blocked(q) or World.depth_at(q) > World.SHALLOW: return false
	for n in World.npcs: if n.pos.distance_to(c) < 60.0: return false
	if longgar: return true
	for y in range(48, 145, 16): for x in [-32, 0, 32]:
		if World.solid[World.idx(c + World.naik(Vector2(x, y)))]: return false
	return true

## Tumpukan mengikuti isi lapak; yang baru berkurang melonjak kecil.
func segar() -> void:
	var b: Array = Sekte.lapak.s.sesi.get("barang", [])
	for i in b.size():
		var n: int = 0 if b[i].sisa < 1 else clampi(ceili(float(b[i].sisa) / b[i].awal * TUMPUK.size()), 1, mini(b[i].sisa, TUMPUK.size()))
		if b[i].laku + b[i].bonus > _isi[i]: _tumpuk[i].loncat = 1.0
		_isi[i] = b[i].laku + b[i].bonus
		var isi: Array[Vector2] = []
		for k in TUMPUK.size(): if k < n: isi.append(TUMPUK[k])
		_tumpuk[i].titik = isi
		_tumpuk[i].queue_redraw()

# ---------- pembeli
## uang > 0 atau sebentar = mampir lalu pulang sendiri; selain itu menunggu sampai pulang(no).
func datang(no: int, rupa: String, teks: String, uang := 0, sebentar := false) -> void:
	if _ramai == null:
		if uang > 0: dibayar.emit(no, uang)
		return
	var pakai := _orang.values().map(func(o: Dictionary) -> int: return o.tempat)
	var t := 0
	while t < TEMPAT.size() - 1 and (t in pakai or World.blocked(position + TEMPAT[t])): t += 1
	var id: int = _ramai.undang(position + TEMPAT[t], {"lembar": rupa if rupa in Ramai.LEMBAR or rupa in Ramai.DEWASA else Ramai.DEWASA[no % Ramai.DEWASA.size()], "hadap": -TEMPAT[t], "laju": 46.0,
		"dari": position + TEMPAT[t].rotated(randf_range(-0.6, 0.6)).normalized() * 130.0})
	if id < 0:
		if uang > 0: dibayar.emit(no, uang)
		return
	_orang[no] = {"id": id, "tempat": t, "teks": teks, "uang": uang, "sisa": INF, "sebentar": sebentar or uang > 0, "tiba": false}

func _tiba(id: int) -> void:
	for no: int in _orang:
		var o: Dictionary = _orang[no]
		if o.id != id or o.tiba: continue
		o.tiba = true
		if no != bicara: _ramai.katakan(id, o.teks, 3.0 if o.sebentar else 2.2)      # yang sedang dilayani bicara di panel
		if o.sebentar: o.sisa = 2.6
		if o.uang > 0: dibayar.emit(no, o.uang)

func diam(no: int) -> void: if _orang.has(no): _ramai.katakan(_orang[no].id, "", 0.01)
func pulang(no: int, teks := "") -> void:
	if not _orang.has(no): return
	_ramai.pulangkan(_orang[no].id, teks)
	_orang.erase(no)
func sampai(no: int) -> bool: return not _orang.has(no) or _orang[no].tiba
## Titik di atas kepala seorang pembeli, dalam px layar antarmuka; tanpa orangnya, di tengah tikar.
func di_layar(no := -1) -> Vector2:
	var p := position
	if _orang.has(no) and _ramai.posisi(_orang[no].id) != Vector2.INF: p = _ramai.posisi(_orang[no].id)
	return (get_viewport().canvas_transform * p - Vector2(0, 30)) * float((get_viewport().get_parent() as SubViewportContainer).stretch_shrink)

func _process(dt: float) -> void:
	_kamera(dt)
	if _ramai: _ramai._bidik = null
	for no: int in _orang.keys():
		_orang[no].sisa -= dt
		if _orang[no].sisa <= 0.0: pulang(no)
	var p: Vector2 = _ramai.posisi(_orang[bicara].id) if _orang.has(bicara) else Vector2.INF
	_panah.visible = p != Vector2.INF
	if _panah.visible:
		_panah.transform = World.tegak(p - position)
		_panah.queue_redraw()
	if World.is_night(): get_tree().call_group("lighting", "add_light", position, 90.0, Color(1.0, 0.72, 0.4), 0.8, 0.1)

func _kamera(dt: float) -> void:
	var v := get_viewport()
	var besar := v.get_visible_rect().size
	_pandang = _pandang.lerp(position + World.naik(Vector2(0, besar.y * (0.5 - TINGGI))), 1.0 - exp(-5.0 * dt))
	if World.miring:
		var t := World.MIRING
		t.origin = (besar * 0.5 - World.MIRING * _pandang).round()
		v.canvas_transform = t
	else: _cam.global_position = _pandang.round()
