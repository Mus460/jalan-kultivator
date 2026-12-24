extends Node2D
## Menaruh bangunan langsung di dunia yang dijeda: bayangan bangunan di petak, batas lahan, tapak yang sudah ada, dan kamera sendiri.
## Dibuat dan dikendalikan ui/sekte/bangun.gd: isi `id` (dan `no` bila memindah) sebelum add_child ke WorldRoot. Hasilnya di `petak` dan `cek`.
signal berubah                # petak atau boleh-tidaknya berganti
const Iso := preload("res://logic/iso.gd")
const Bgn := preload("res://logic/sekte/data/bangunan.gd")
const T := World.T
const HIJAU := Color("6fd3a8")
const MERAH := Color("ff6a4a")
var id := ""
var no := -1                  # nomor bangunan yang dipindah; -1 = bangunan baru
var petak := Vector2i(-1, -1)
var cek := {"ok": false, "why": ""}
var _uk: Vector2i
var _titik: Vector2           # tengah tapak, px dunia, belum dibulatkan ke petak
var _pandang: Vector2         # yang ada di tengah layar, px dunia
var _tuju: Vector2
var _semula: Transform2D
var _cam: Camera2D            # hanya gaya klasik; gaya miring menulis canvas_transform sendiri seperti player.gd
var _gambar: Texture2D
var _geser: Vector2           # titik (0,0) tapak di gambar

func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	z_index = 115             # di atas Lighting, supaya malam pun terbaca
	_uk = Vector2i(Bgn.B[id][2][0], Bgn.B[id][2][1])
	var lama: Dictionary = Sekte.bangunan.satu(no)
	var art: String = Bgn.B[id][9]
	if lama and lama.lv >= 4: art += "_3" if lama.lv >= 7 else "_2"
	if World.miring and Iso.B.has(art):
		_gambar = Art.tex("iso_" + art)
		_geser = Iso.B[art][1]
	else:
		_gambar = Art.tex(art)
		_geser = Vector2(_gambar.get_width() * 0.5, _gambar.get_height())
	var v := get_viewport()
	_semula = v.canvas_transform
	_pandang = v.canvas_transform.affine_inverse() * (v.get_visible_rect().size * 0.5)
	if not World.miring:
		_cam = Camera2D.new()
		_cam.limit_left = 0; _cam.limit_top = 0; _cam.limit_right = World.N * T; _cam.limit_bottom = World.N * T
		add_child(_cam)
		_cam.make_current()
	_titik = _awal() if no < 0 else (Vector2(lama.x, lama.y) + _uk * 0.5) * T
	_tuju = _titik
	_atur()

func _exit_tree() -> void:
	if World.miring: get_viewport().canvas_transform = _semula
	else:
		var p: Node = get_tree().get_first_node_in_group("player")
		if p: p.cam.make_current()

## Tempat kosong terdekat dari pemain atau pintu datang, supaya bayangannya langsung hijau bila bisa.
func _awal() -> Vector2:
	var sp := World.tile(World.spawn)
	for r in range(4, Sekte.bangunan.jari() + 1, 2):
		for k in r * 2:
			var p := sp + Vector2i(Vector2.from_angle(TAU * k / (r * 2) - PI * 0.5) * r) - _uk / 2
			if Sekte.bangunan.boleh_tempat(id, p, no).ok: return (Vector2(p) + _uk * 0.5) * T
	return World.spawn + Vector2(0, 8 * T)

func _atur() -> void:
	var p := Vector2i((_titik / T - _uk * 0.5).round())
	if p == petak: return
	petak = p
	periksa()

func periksa() -> void:
	cek = Sekte.bangunan.boleh(id, petak) if no < 0 else Sekte.bangunan.boleh_tempat(id, petak, no)
	queue_redraw()
	berubah.emit()

func _batas(p: Vector2) -> Vector2: return (World.spawn + (p - World.spawn).limit_length((Sekte.bangunan.jari() + 8) * T)).clamp(Vector2(T, T), Vector2.ONE * (World.N - 1) * T)

## Kursor di kotak dunia (px viewport dunia).
func arahkan(p: Vector2) -> void:
	_titik = _batas(get_viewport().canvas_transform.affine_inverse() * p)
	_atur()

## Satu langkah panah menurut arah di layar; kamera mengikuti.
func langkah(arah: Vector2) -> void:
	_titik = _batas(_titik + World.naik(arah * T))
	_tuju = _titik
	_atur()

## Geser pandangan sejauh px layar dunia.
func gulir(px: Vector2, langsung := false) -> void:
	_tuju = _batas(_tuju + World.naik(px))
	if langsung: _pandang = _tuju

func _process(dt: float) -> void:
	_pandang = _pandang.lerp(_tuju, 1.0 - exp(-10.0 * dt))
	if _pandang.distance_to(_tuju) < 0.5: _pandang = _tuju
	if World.miring:
		var t := World.MIRING
		t.origin = (get_viewport().get_visible_rect().size * 0.5 - World.MIRING * _pandang).round()
		get_viewport().canvas_transform = t
	else: _cam.global_position = _pandang.round()

func _draw() -> void:
	var B: RefCounted = Sekte.bangunan
	draw_arc(World.center(World.tile(World.spawn)), B.jari() * T + T * 0.5, 0.0, TAU, 160, Color(HIJAU, 0.75), 2.0)
	var r := Rect2(petak * T, _uk * T)
	var luas := r.grow(5 * T)
	for x in range(int(luas.position.x), int(luas.end.x) + 1, T): draw_line(Vector2(x, luas.position.y), Vector2(x, luas.end.y), Color(1, 1, 1, 0.10))
	for y in range(int(luas.position.y), int(luas.end.y) + 1, T): draw_line(Vector2(luas.position.x, y), Vector2(luas.end.x, y), Color(1, 1, 1, 0.10))
	for b: Dictionary in B.daftar():
		var t := Rect2(b.x * T, b.y * T, Bgn.B[b.id][2][0] * T, Bgn.B[b.id][2][1] * T)
		draw_rect(t, Color(Color("e6bd62"), 0.22 if b.no == no else 0.10))
		draw_rect(t, Color(Color("e6bd62"), 0.9 if b.no == no else 0.5), false, 1.0)
	var c := HIJAU if cek.ok else MERAH
	draw_rect(r.grow(T), Color(c, 0.14))      # jalan satu petak di sekelilingnya
	draw_rect(r, Color(c, 0.45))
	draw_rect(r, c, false, 2.0)
	draw_set_transform_matrix(World.tegak(Vector2(r.get_center().x, r.end.y)))
	draw_texture(_gambar, -_geser, Color(0.8, 1.15, 0.95, 0.8) if cek.ok else Color(1.25, 0.6, 0.55, 0.7))
