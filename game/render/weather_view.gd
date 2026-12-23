extends Node2D
## Hujan yang benar-benar mendarat, salju, abu, kabut, bayangan awan. Hanya di sekitar kamera.
const RAIN_MAX := 340
const FLAKE_MAX := 260
const SPLAT_MAX := 130
const FALL := 520.0
enum { HIDDEN, SNOW, ASH }

var _sky := Node2D.new()
var _mat := ShaderMaterial.new()
var _drops := Node2D.new()
var _g := PackedVector2Array()   # titik jatuh di tanah
var _tau := PackedFloat32Array() # detik sebelum mendarat
var _fp := PackedVector2Array()
var _fz := PackedFloat32Array()
var _fs := PackedFloat32Array()  # fase; juga sisa waktu tergeletak
var _fk := PackedByteArray()
var _sp := PackedVector2Array()  # percikan: posisi, umur, 1 = di air
var _st := PackedFloat32Array()
var _sw := PackedByteArray()
var _view := Rect2()
var _cloud := Vector2.ZERO
var _fog := Vector2.ZERO
var _budget := 0.0
var _t := 0.0
var _slant := Vector2(0, FALL)

func _ready() -> void:
	z_index = 40
	var fn := FastNoiseLite.new()
	fn.frequency = 0.018
	fn.fractal_octaves = 4
	_mat.shader = preload("res://render/wx_sky.gdshader")
	if Art.tema == "pasir": _mat.set_shader_parameter("kabut", Vector3(0.90, 0.74, 0.50))      # kabut gurun = debu
	_mat.set_shader_parameter("noise", ImageTexture.create_from_image(fn.get_seamless_image(256, 256)))
	_sky.material = _mat
	_sky.draw.connect(func(): _sky.draw_rect(Rect2(Vector2.ZERO, World.luas(get_viewport_rect()) + Vector2(16, 16)), Color.WHITE))
	add_child(_sky)
	_drops.draw.connect(_paint)
	_drops.transform = World.tegak(Vector2.ZERO)
	add_child(_drops)
	get_viewport().size_changed.connect(_sky.queue_redraw)
	_g.resize(RAIN_MAX); _tau.resize(RAIN_MAX)
	_fp.resize(FLAKE_MAX); _fz.resize(FLAKE_MAX); _fs.resize(FLAKE_MAX); _fk.resize(FLAKE_MAX)
	for i in FLAKE_MAX: _fs[i] = -randf() * 3.0
	for i in RAIN_MAX: _tau[i] = randf() * 0.5

func _process(dt: float) -> void:
	if not World.ready_data(): return
	_t += dt
	_view = get_canvas_transform().affine_inverse() * get_viewport_rect()
	_cloud += (World.wind * 0.9 + Vector2(4, 1.5)) * dt
	_fog += (World.wind * 0.45 + Vector2(3, 0)) * dt
	_sky.global_position = _view.position.floor() - Vector2(8, 8)
	_mat.set_shader_parameter("cloud_off", _cloud)
	_mat.set_shader_parameter("fog_off", _fog)
	_mat.set_shader_parameter("cloud", World.cloud)
	_mat.set_shader_parameter("fog", World.fog)
	_mat.set_shader_parameter("rain", World.rain * (1.0 - _snowfall()))
	_mat.set_shader_parameter("slant", _slant)
	_mat.set_shader_parameter("t", fmod(_t, 3600.0))
	_mat.set_shader_parameter("sun", (1.0 - 0.6 * World.rain) * (0.45 if World.is_night() else 1.0))
	var pl := get_tree().get_first_node_in_group("player") as Node2D
	_mat.set_shader_parameter("clear_at", pl.global_position if pl else _view.get_center())
	_budget = minf(_budget + dt * 14.0, 3.0)
	_rain(dt)
	_flakes(dt)
	for i in range(_st.size() - 1, -1, -1):
		_st[i] += dt
		if _st[i] > (0.12 if _sw[i] else 0.16):
			var e := _st.size() - 1
			_sp[i] = _sp[e]; _st[i] = _st[e]; _sw[i] = _sw[e]
			_sp.resize(e); _st.resize(e); _sw.resize(e)
	_drops.queue_redraw()

## 0..1 salju turun di mana saja (cuaca "salju"); di luar itu salju hanya di bioma salju.
func _snowfall() -> float:
	var w := get_tree().get_first_node_in_group("weather")
	if w == null: return 0.0
	return float(w.get("snow")) if w.get("snow") != null else float(w.get("kind") == "salju")

func _rain(dt: float) -> void:
	var n := int(World.rain * (1.0 - _snowfall()) * RAIN_MAX)
	_slant = Vector2(clampf((World.wind.x * 0.7 + World.wind_at(_view.get_center()).x * 0.3) * 3.6, -380.0, 380.0), FALL)
	var area := _view.grow_individual(30, 10, 30, 60)
	var ground := World.ground
	for i in RAIN_MAX:
		var left := _tau[i] - dt
		if left <= 0.0:
			var g := _g[i]
			if g.x > 0.0: _splat(g)
			if i >= n:
				_tau[i] = 0.0
				_g[i] = Vector2(-1, 0)
				continue
			g = area.position + Vector2(randf(), randf()) * area.size
			if World.miring: g = get_canvas_transform().affine_inverse() * (Vector2(randf(), randf() * 1.2) * get_viewport_rect().size)
			if g.x < 0.0 or g.y < 0.0 or ground[World.idx(g)] == World.G.SNOW: g.x = -1.0 # jadi salju di sana
			_g[i] = g
			left = randf_range(0.25, 0.62)
		_tau[i] = left

func _splat(g: Vector2) -> void:
	if _st.size() >= SPLAT_MAX or not _view.has_point(g): return
	var wet := World.depth_at(g) > World.SHALLOW
	_sp.append(g.floor()); _st.append(0.0); _sw.append(1 if wet else 0)
	if wet and _budget >= 1.0:
		_budget -= 1.0
		Bus.splash.emit(g, 0.06)

func _flakes(dt: float) -> void:
	var snow := _snowfall()
	var area := _view.grow(24)
	var wind := World.wind_at(_view.get_center())
	for i in FLAKE_MAX:
		if _fk[i] == HIDDEN:
			_fs[i] += dt
			if _fs[i] < 0.0: continue
			_fz[i] = randf_range(4.0, 150.0)
			var g := area.position + Vector2(randf(), randf()) * area.size + Vector2(0, _fz[i]) # sebaran merata di layar
			var k := HIDDEN
			var gr := World.ground[World.idx(g)]
			if (World.peta == "embun" or Art.tema == "api") and (gr == World.G.ASH or gr == World.G.LAVA): k = ASH if randf() < 0.75 * (1.0 - World.rain) else HIDDEN
			elif randf() < (maxf(snow, 0.45 + 0.55 * World.rain) if gr == World.G.SNOW else snow): k = SNOW
			_fk[i] = k
			_fs[i] = randf() * TAU if k else -randf_range(0.2, 0.7)
			_fp[i] = g
			continue
		var z := _fz[i]
		var ash := _fk[i] == ASH
		if z > 0.0:
			z -= dt * ((11.0 if ash else 24.0) + float(i % 7) * 2.5)
			var p := _fp[i] + Vector2(wind.x * 1.1 + sin(_t * 1.7 + _fs[i]) * 11.0, wind.y * 0.6) * dt
			# bungkus ke sisi lain layar (berdasarkan titik terlihat) saat kamera bergerak
			if p.x < area.position.x: p.x += area.size.x
			elif p.x > area.end.x: p.x -= area.size.x
			if p.y - z < area.position.y: p.y += area.size.y
			elif p.y - z > area.end.y: p.y -= area.size.y
			_fp[i] = p
			if z <= 0.0:
				z = 0.0
				_fs[i] = 0.0 if World.depth_at(p) > World.SHALLOW else 1.1 # meleleh di air
		else:
			_fs[i] -= dt
			if _fs[i] <= 0.0:
				_fk[i] = HIDDEN
				_fs[i] = -randf() * 0.4
		_fz[i] = z

func _paint() -> void:
	var near := PackedVector2Array()
	var far := PackedVector2Array()
	for i in RAIN_MAX:
		if _g[i].x <= 0.0 or _tau[i] <= 0.0: continue
		var tip := World.layar(_g[i]) - _slant * _tau[i]
		if i % 3 == 0:
			near.append(tip - _slant * 0.034); near.append(tip)
		else:
			far.append(tip - _slant * 0.021); far.append(tip)
	if far.size(): _drops.draw_multiline(far, Color(0.62, 0.74, 0.92, 0.36))
	if near.size(): _drops.draw_multiline(near, Color(0.80, 0.89, 1.0, 0.62))
	var land := PackedVector2Array()
	for i in _st.size():
		var p := World.layar(_sp[i]) + Vector2(0, 0.5)
		if _sw[i]: # riaknya sudah digambar ripple.gdshader; di sini cukup percik kecil
			land.append_array([p + Vector2(0, -1.0 - floorf(_st[i] * 20.0)), p + Vector2(1, -1.0 - floorf(_st[i] * 20.0))])
		else:
			var r := 1.0 + floorf(_st[i] * 16.0)
			land.append_array([p + Vector2(-r, -r), p + Vector2(-r + 1, -r), p + Vector2(r, -r), p + Vector2(r + 1, -r)])
			if r < 2.0: land.append_array([p, p + Vector2(1, 0)])
	if land.size(): _drops.draw_multiline(land, Color(0.82, 0.90, 1.0, 0.7))
	for i in FLAKE_MAX:
		var k := _fk[i]
		if k == HIDDEN: continue
		var z := _fz[i]
		var at := (World.layar(_fp[i]) - Vector2(0, z)).floor()
		var a := 0.9 if z > 0.0 else clampf(_fs[i], 0.0, 0.9)
		var big := i % 4 == 0
		if k == SNOW: _drops.draw_rect(Rect2(at, Vector2(2, 2) if big else Vector2.ONE), Color(0.95, 0.98, 1.0, a))
		else: _drops.draw_rect(Rect2(at, Vector2(2, 1) if big else Vector2.ONE), Color(1.0, 0.45, 0.15, a) if i % 9 == 0 else Color(0.36, 0.33, 0.36, a))
