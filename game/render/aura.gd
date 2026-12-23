extends Node2D
## Aura tubuh: Aura.pasang(node, undak 0..9, warna). Undak dari Ranah.undak_aura(tahap); 0 = tanpa aura. Aman dipanggil berulang.
## Dipakai pemain, bos, dan murid inti. Lembar belakang di balik tubuh, lembar depan (pita, cincin, kelopak, bintang) di mukanya.
const EMAS := Color("ffd05a")
const DIAM := 0.82                   # kepekatan saat tenang; dorong() dan meditasi menaikkannya

var undak := 0
var _tubuh: Node2D
var _lembar: Array[Polygon2D] = []
var _mat: Array[ShaderMaterial] = []
var _dorong := 0.0
var _mekar := 0.0
var _kuat := 0.0
var _sk := 1.0
var _warna := Color.WHITE
var _cahaya := {"t": 0.0}
var _lampu: Node

static func pasang(node: Node2D, tingkat: int, warna: Color) -> Node2D:
	var a: Node2D = node.get_node_or_null("AuraTubuh")
	if a == null:
		if tingkat <= 0: return null
		a = new()
		a.name = "AuraTubuh"
		a._tubuh = node
		a._lembar[0].name = "AuraBelakang"
		a._lembar[0].show_behind_parent = true      # hanya berlaku terhadap induk langsung
		node.add_child(a._lembar[0])
		node.add_child(a)
	a._atur(clampi(tingkat, 0, 9), warna)
	return a

## Tangga enam warna dari satu warna; terang makin mendekati putih, gelapnya tetap berwarna.
static func tangga(c: Color) -> PackedVector3Array:
	var h := Color.from_hsv(c.h, minf(c.s, 0.8), 1.0)
	var out := PackedVector3Array()
	for x: Color in [Color.from_hsv(fposmod(c.h + 0.04, 1.0), minf(c.s * 1.2, 0.9), 0.30), Color.from_hsv(fposmod(c.h + 0.02, 1.0), minf(c.s * 1.1, 0.85), 0.58), h.darkened(0.14), h.lerp(Color.WHITE, 0.32), h.lerp(Color.WHITE, 0.62), h.lerp(Color.WHITE, 0.9)]:
		out.append(Vector3(x.r, x.g, x.b))
	return out

func _init() -> void:
	for i in 2:
		var m := ShaderMaterial.new()
		m.shader = preload("res://render/aura.gdshader")
		m.set_shader_parameter("depan", float(i))
		m.set_shader_parameter("benih", randf())
		m.set_shader_parameter("aksen", tangga(EMAS))
		var p := Polygon2D.new()
		p.material = m
		_mat.append(m)
		_lembar.append(p)

func _ready() -> void: add_child(_lembar[1])

func _atur(u: int, warna: Color) -> void:
	if u != undak: _mekar = 0.0
	undak = u
	_warna = warna
	var d: Variant = _tubuh.get("d")
	_sk = clampf((d.tex.y if d is Dictionary and d.has("tex") else 32) / 32.0, 0.75, 2.2)
	var k := 74.0 * _sk
	for p in _lembar: p.polygon = PackedVector2Array([Vector2(-k, -92.0 * _sk), Vector2(k, -92.0 * _sk), Vector2(k, 34.0 * _sk), Vector2(-k, 34.0 * _sk)])
	for m in _mat:
		m.set_shader_parameter("undak", u)
		m.set_shader_parameter("sk", _sk)
		m.set_shader_parameter("tangga", tangga(warna))

## Menyala sesaat: saat jurus agung atau terobosan.
func dorong(sec: float) -> void: _dorong = maxf(_dorong, sec)

func _process(dt: float) -> void:
	visible = undak > 0 and _tubuh.get("dead") != true and _tubuh.get("_hilang") != true
	_lembar[0].visible = visible
	if not visible: return
	position.y = -float(_tubuh.get("z")) if _tubuh.get("z") != null else 0.0
	_lembar[0].position = position
	_dorong = maxf(0.0, _dorong - dt)
	_mekar = minf(1.0, _mekar + dt * 1.8)
	var mau := 1.0 if _dorong > 0.0 or _tubuh.get("meditating") == true else DIAM
	_kuat = move_toward(_kuat, mau, dt * 2.0)
	for m in _mat:
		m.set_shader_parameter("kuat", _kuat)
		m.set_shader_parameter("tumbuh", 1.0 - pow(1.0 - _mekar, 3.0))
	_terangi()

## Satu lampu yang diperbarui di tempat: aura tetap menyala di malam hari tanpa menambah cahaya tiap bingkai.
func _terangi() -> void:
	if _lampu == null: _lampu = get_tree().get_first_node_in_group("lighting")
	if _lampu == null: return
	if _cahaya.t <= 0.0:
		if _lampu._temp.size() >= 24: return      # sisakan tempat untuk ledakan
		_cahaya = {"m": 0.3}
		_lampu._temp.append(_cahaya)
	_cahaya.merge({"p": _tubuh.global_position + World.naik(Vector2(0, -18.0 * _sk)), "r": (58.0 + 7.0 * undak) * _sk, "c": _warna.lerp(EMAS, 0.4 if undak >= 7 else 0.0), "e": (0.35 + 0.06 * undak) * _kuat, "t": 0.3}, true)
