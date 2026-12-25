extends Node2D
## Siang-malam, cahaya titik ber-dither, vignette. Kilat layar (uniform flash) diatur render/vfx. Satu shader layar penuh di 480x270.
## Modul lain: grup "lighting" -> add_light(pos, radius, warna, energi, detik).
const Benda := preload("res://render/objects.gd")
const MAXL := 64
const LAVA_CELL := 6
const WARM := Color(1.0, 0.68, 0.34)
const FIRE := Color(1.0, 0.52, 0.2)
const ELEMENT := {
	"phys": Color(1, 0.95, 0.85), "api": Color(1, 0.55, 0.2), "es": Color(0.45, 0.8, 1), "petir": Color(0.7, 0.65, 1),
	"angin": Color(0.55, 1, 0.8), "tanah": Color(0.9, 0.7, 0.4), "water": Color(0.35, 0.65, 1), "air": Color(0.35, 0.65, 1),
}
## Titik terang per bangunan: [dx, dy, radius]
const WINDOWS := {
	"b_hall": [[-33, -30, 64], [0, -26, 76], [33, -30, 64], [0, -74, 50]], "b_house": [[-16, -23, 50], [16, -23, 50]],
	"b_pagoda": [[0, -18, 60], [0, -41, 40], [0, -64, 36], [0, -82, 30]], "b_forge": [[-12, -15, 74]], "b_cauldron": [[0, -5, 52]], "b_gate": [[-19, -21, 46], [19, -21, 46]],
}
enum S { LANTERN, CRYSTAL, LAVA, WINDOW, FORGE, FLOWER }

var _mat := ShaderMaterial.new()
var _akhir: ShaderMaterial      # sentuhan akhir, hanya gaya 2,5D
var _sky := Gradient.new()
var _statics: Array[Array] = []  # [pos, radius, warna, energi, jenis, fase]
var _near: Array[Array] = []
var _temp: Array[Dictionary] = []
var _spirits: Array = []
var _foes: Array = []
var _scan := 0.0
var _t := 0.0
var _lp := PackedVector4Array()
var _lc := PackedVector4Array()
var _n := 0

func _ready() -> void:
	add_to_group("lighting")
	z_index = 100
	var copy := BackBufferCopy.new() # air juga memakai screen texture, jadi salin ulang di sini
	copy.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	copy.show_behind_parent = true
	add_child(copy)
	_mat.shader = preload("res://render/light_screen.gdshader")
	material = _mat
	if World.tiga:
		_mat.set_shader_parameter("tiga", true)
		_mat.set_shader_parameter("dunia", get_node("../Tiga").gambar.get_texture())
	elif World.miring:
		_akhir = ShaderMaterial.new()
		_akhir.shader = preload("res://render/akhir.gdshader")
		var salin: BackBufferCopy = copy.duplicate()
		var kaca := Node2D.new()
		kaca.material = _akhir
		kaca.draw.connect(func() -> void: kaca.draw_rect(Rect2(Vector2.ZERO, World.luas(get_viewport_rect()) + Vector2(16, 16)), Color.WHITE))
		get_viewport().size_changed.connect(kaca.queue_redraw)
		for n: Node2D in [salin, kaca]:
			n.show_behind_parent = false
			n.z_index = 15      # di atas jurus yang menyala, di bawah angka damage
			add_child(n)
	_lp.resize(MAXL)
	_lc.resize(MAXL)
	_sky.offsets = PackedFloat32Array([0.0, 0.19, 0.235, 0.27, 0.33, 0.5, 0.66, 0.725, 0.765, 0.80, 0.85, 1.0])
	_sky.colors = PackedColorArray([
		Color(0.31, 0.37, 0.64), Color(0.32, 0.38, 0.65), Color(0.58, 0.47, 0.66), Color(0.96, 0.74, 0.66), Color(1.0, 0.95, 0.86), Color(1.02, 1.01, 0.99),
		Color(1.02, 0.95, 0.84), Color(1.04, 0.74, 0.50), Color(0.84, 0.50, 0.50), Color(0.48, 0.38, 0.62), Color(0.33, 0.38, 0.65), Color(0.31, 0.37, 0.64)])
	Bus.explosion.connect(func(p: Vector2, r: float, e: String): add_light(p, r * 2.2 + 40.0, ELEMENT.get(e, Color.WHITE), 0.6 if e == "phys" else 1.2, 0.45))
	Bus.bangunan_berubah.connect(_collect)
	if World.ready_data(): _collect()

func add_light(p: Vector2, radius: float, col: Color, energy := 1.0, sec := 0.3) -> void:
	if _temp.size() < 32: _temp.append({p = p, r = radius, c = col, e = energy, t = sec, m = sec})

## Sumber diam dikumpulkan sekali; hanya yang dekat layar disaring ulang 5x/detik.
func _collect() -> void:
	_statics.clear()
	var lava := {}
	var obj := World.obj
	var ground := World.ground
	for i in World.N * World.N:
		var o := obj[i]
		if ground[i] == World.G.LAVA:
			var key := Vector2i((i % World.N) / LAVA_CELL, i / World.N / LAVA_CELL)
			var acc: Vector3 = lava.get(key, Vector3.ZERO)
			lava[key] = acc + Vector3(i % World.N, i / World.N, 1)
		if o == World.O.LANTERN: _static(i, Vector2(0, -14), 84.0, WARM, 1.15, S.LANTERN)
		elif o == World.O.CRYSTAL: _static(i, Vector2(0, -8), 72.0, Color(0.35, 0.85, 1.0), 0.6, S.CRYSTAL)
		elif o == World.O.FLAMEFLOWER: _static(i, Vector2(0, 0), 26.0, FIRE, 0.7, S.FLOWER)
		elif o == World.O.LOTUS: _static(i, Vector2(0, 0), 22.0, Color(1.0, 0.6, 0.9), 0.5, S.FLOWER)
	for k in lava:
		var a: Vector3 = lava[k]
		_statics.append([Vector2(a.x, a.y) / a.z * World.T + Vector2(8, 8), 52.0 + 11.0 * sqrt(a.z), Color(1.0, 0.40, 0.14), 0.55 + 0.35 * minf(a.z / 14.0, 1.0), S.LAVA, randf() * TAU])
	for c in World.crystals: # urat roh: cahaya lebih luas dari kristalnya
		_statics.append([c, 110.0, Color(0.3, 0.8, 1.0), 0.35, S.CRYSTAL, randf() * TAU])
	for b in World.buildings:
		var art: String = b.art
		var iso: Array = Benda._iso(art) if World.miring else []
		var forge: bool = b.art == "b_forge" or b.art == "b_cauldron"
		for w in iso[3] if not iso.is_empty() else WINDOWS.get(art, GS.D.PETA[World.peta].get("cahaya", {}).get(art, Benda.Iso.DEPAN.get(art, [0, []])[1])):
			_statics.append([b.pos + World.naik(Vector2(w[0], w[1])), float(w[2]), FIRE if forge else WARM, 1.1 if forge else 0.95, S.FORGE if forge else S.WINDOW, randf() * TAU])

func _static(i: int, off: Vector2, r: float, c: Color, e: float, kind: int) -> void:
	_statics.append([World.center(Vector2i(i % World.N, i / World.N)) + off, r, c, e, kind, randf() * TAU, i, World.obj[i]])

func _put(p: Vector2, r: float, c: Color, e: float, heat := 0.0) -> void:
	if _n >= MAXL or e < 0.02: return
	_lp[_n] = Vector4(p.x, p.y, r, e)
	_lc[_n] = Vector4(c.r, c.g, c.b, heat)
	_n += 1

func daylight() -> float: return smoothstep(0.22, 0.32, World.tod) * (1.0 - smoothstep(0.70, 0.82, World.tod))

func senja() -> float: return clampf(1.0 - absf(World.tod - 0.27) / 0.08, 0.0, 1.0) + clampf(1.0 - absf(World.tod - 0.74) / 0.08, 0.0, 1.0)

func _process(dt: float) -> void:
	if not World.ready_data(): return
	_t += dt
	var view := get_canvas_transform().affine_inverse() * get_viewport_rect()
	global_position = view.position.floor() - Vector2(8, 8)
	_scan -= dt
	if _scan <= 0.0:
		_scan = 0.2
		_near.clear()
		var mid := view.get_center()
		for s in _statics:
			if view.grow(s[1]).has_point(s[0]) and (s.size() < 7 or World.obj[s[6]] == s[7]): _near.append(s)
		if _near.size() > 44: _near.sort_custom(func(a, b): return mid.distance_squared_to(a[0]) < mid.distance_squared_to(b[0]))
		_spirits = get_tree().get_nodes_in_group("enemies").filter(func(e): return e is Node2D and e.get("laku") == "firespirit")
		_foes = get_tree().get_nodes_in_group("enemies").filter(func(e): return e is Node2D and view.grow(30).has_point(e.global_position)).slice(0, 10)
	_mat.set_shader_parameter("gaya", float(World.miring))
	_n = 0
	var day := daylight()
	var gloom := clampf(World.cloud * 0.18 + World.rain * 0.18 + World.storm * 0.22, 0.0, 0.5)
	_gather(view, clampf(1.0 - day + gloom * 1.2, 0.0, 1.0))
	var amb := _sky.sample(World.tod)
	var dim := gloom * lerpf(0.25, 1.0, day) # malam badai tetap harus terbaca
	amb = amb.lerp(Color(0.62, 0.72, 0.86) * amb.get_luminance(), dim * 1.5) * (1.0 - dim * 0.75)
	_mat.set_shader_parameter("lp", _lp)
	_mat.set_shader_parameter("lc", _lc)
	_mat.set_shader_parameter("count", _n)
	_mat.set_shader_parameter("ambient", Vector3(amb.r, amb.g, amb.b))
	_mat.set_shader_parameter("strength", lerpf(1.0, 0.22, day * (1.0 - gloom)))
	_mat.set_shader_parameter("haze", 0.06 + World.fog * 0.16 + World.rain * 0.05)
	_mat.set_shader_parameter("saturation", lerpf(0.72, 1.0, day) - gloom * 0.3)
	_mat.set_shader_parameter("vignette", lerpf(0.42, 0.24, day))
	if _akhir:
		_akhir.set_shader_parameter("hari", day)
		_akhir.set_shader_parameter("senja", senja())
		_akhir.set_shader_parameter("mendung", maxf(World.cloud, World.rain))
		_akhir.set_shader_parameter("t", fmod(_t, 3600.0))
		_akhir.set_shader_parameter("asal", (-get_canvas_transform().origin).floor())

func _gather(view: Rect2, dark: float) -> void:
	var tick := floorf(_t * 11.0) # kedip bertahap, bukan halus
	var pl := get_tree().get_first_node_in_group("player") as Node2D
	if pl:
		var at := pl.global_position + Vector2(0, -12.0 - float(pl.get("z") if pl.get("z") != null else 0.0))
		if pl.get("meditating"):
			_put(at, 84.0 + 8.0 * sin(_t * 1.8), Color(0.45, 1.0, 0.8), 1.0 + 0.15 * sin(_t * 1.8))
		else: _put(at, 66.0, Color(0.80, 0.84, 1.0), 0.42)
	for i in range(_temp.size() - 1, -1, -1):
		var l := _temp[i]
		l.t -= get_process_delta_time()
		if l.t <= 0.0: _temp.remove_at(i)
		else: _put(l.p, l.r, l.c, l.e * l.t / l.m)
	var cb := get_tree().get_first_node_in_group("combat")
	if cb and cb.has_method("lights"): # opsional: Array [pos, radius, Color, energi]
		for l in cb.lights(): _put(l[0], l[1], l[2], l[3])
	if dark > 0.3: # cahaya bulan tipis pada musuh: bulu gelap tetap terbaca di malam hari
		for e in _foes:
			if not is_instance_valid(e): continue
			var bos: bool = e.get("is_boss") == true
			_put(e.global_position + Vector2(0, -12), 84.0 if bos else 40.0, Color(0.78, 0.84, 1.0), (0.62 if bos else 0.34) * dark)
	for e in _spirits:
		if is_instance_valid(e) and view.grow(60).has_point(e.global_position): _put(e.global_position + Vector2(0, -12), 62.0, FIRE, 1.0 + 0.15 * sin(tick * 2.1), 0.5)
	var fx := get_tree().get_first_node_in_group("fx")
	if fx:
		var cells: Dictionary = fx.fire_cells
		for k in cells:
			if _n >= 40: break
			var a: Vector3 = cells[k]
			_put(Vector2(a.x, a.y) / a.z, 46.0 + 13.0 * sqrt(a.z), FIRE, 1.1 + 0.18 * sin(tick * 1.9 + k.x * 3.0 + k.y), 0.9)
		if dark > 0.5:
			for f in fx.flies:
				if f.a > 0.15 and _n < 52: _put(f.p, 17.0, Color(0.75, 1.0, 0.35), f.a * 0.6)
	for s in _near:
		var ph: float = s[5]
		match s[4]:
			S.LANTERN: _put(s[0], s[1] + sin(tick * 1.3 + ph) * 2.0, s[2], s[3] * dark * (0.95 + 0.08 * sin(tick * 2.3 + ph)))
			S.WINDOW: _put(s[0], s[1], s[2], s[3] * dark)
			S.CRYSTAL: _put(s[0], s[1], s[2], s[3] * (0.85 + 0.2 * sin(_t * 1.3 + ph)))
			S.LAVA: _put(s[0], s[1], s[2], s[3] * (0.92 + 0.12 * sin(_t * 1.1 + ph)), 0.6)
			S.FORGE: _put(s[0], s[1], s[2], s[3] * (0.95 + 0.12 * sin(tick * 1.7 + ph)))
			_: _put(s[0], s[1], s[2], s[3])

func _draw() -> void: draw_rect(Rect2(Vector2.ZERO, World.luas(get_viewport_rect()) + Vector2(16, 16)), Color.WHITE)
func _notification(what: int) -> void:
	if what == NOTIFICATION_ENTER_TREE: get_viewport().size_changed.connect(queue_redraw)
