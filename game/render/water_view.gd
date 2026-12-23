extends Node2D
## Air: quad selebar layar + simulasi riak GPU (dua SubViewport ping-pong, jendelanya berlabuh ke dunia).
## drop(pos, jari_jari, kekuatan) = riak manual; Bus.splash, pemain, musuh, dan hujan otomatis.
const STEP := 1.0 / 60.0
const POLL := 0.08
const MAX_DROPS := 24
var _mat := ShaderMaterial.new()
var _vp: Array[SubViewport] = []
var _quad: Array[ColorRect] = []
var _org := [Vector2.ZERO, Vector2.ZERO]
var _cur := 0
var _acc := 0.0
var _steps := 0
var _drops: Array[Vector4] = []
var _water: PackedFloat32Array
var _side := 1
var _tex: Array[ImageTexture] = []
var _fx: ImageTexture
var _fy: ImageTexture
var _ice: ImageTexture
var _ice_data: PackedFloat32Array
var _t_water := 0.0
var _poll := 0.0
var _slow := 0
var _walk := 0.0
@onready var _ter: Node2D = get_node("../Terrain")

func _ready() -> void:
	z_index = -19
	process_priority = 1001
	_mat.shader = preload("res://render/water.gdshader")
	_mat.set_shader_parameter("PAL", PackedVector3Array(GS.D.PETA[World.peta].get("air", [Vector3(0.55, 0.83, 0.74), Vector3(0.33, 0.70, 0.70), Vector3(0.20, 0.55, 0.66), Vector3(0.15, 0.41, 0.58), Vector3(0.13, 0.30, 0.49), Vector3(0.11, 0.21, 0.39)])))
	material = _mat
	_water = World.water.duplicate()
	_ice_data = World.ice.duplicate()
	for i in 2: _tex.append(_ter.float_tex(_water))
	_fx = _ter.float_tex(World.flow_x)
	_fy = _ter.float_tex(World.flow_y)
	_ice = _ter.float_tex(_ice_data)
	_ter.put("water_a", _tex[0])
	_ter.put("water_b", _tex[1])
	_ter.put("ice_map", _ice)
	_ter.share(_mat)
	_mat.set_shader_parameter("flow_x", _fx)
	_mat.set_shader_parameter("flow_y", _fy)
	for i in 2:
		var v := SubViewport.new()
		v.use_hdr_2d = true   # RGBA16F: tinggi gelombang bertanda
		v.disable_3d = true
		v.transparent_bg = true
		v.render_target_update_mode = SubViewport.UPDATE_DISABLED
		v.size = _ter.win_size
		var q := ColorRect.new()
		q.size = v.size
		var m := ShaderMaterial.new()
		m.shader = preload("res://render/ripple.gdshader")
		q.material = m
		v.add_child(q)
		add_child(v)
		_vp.append(v)
		_quad.append(q)
	for i in 2:
		var m: ShaderMaterial = _quad[i].material
		m.set_shader_parameter("prev", _vp[1 - i].get_texture())
		m.set_shader_parameter("ice_map", _ice)
		m.set_shader_parameter("flow_x", _fx)
		m.set_shader_parameter("flow_y", _fy)
	Bus.splash.connect(func(p: Vector2, s: float) -> void: drop(p, 4.0 + 3.0 * clampf(s, 0.0, 4.0), 0.9 * clampf(s, 0.2, 3.0)))
	Bus.explosion.connect(func(p: Vector2, r: float, _e: String) -> void: drop(p, clampf(r * 0.6, 6.0, 40.0), 1.6))

func drop(p: Vector2, radius: float, strength: float) -> void:
	if _drops.size() < MAX_DROPS and Rect2(_ter.win_origin, _ter.win_size).has_point(p):
		_drops.append(Vector4(p.x, p.y, radius, strength))

func _process(dt: float) -> void:
	position = _ter.win_origin
	queue_redraw()
	_upload(dt)
	_wake(dt)
	_mat.set_shader_parameter("night", 1.0 - smoothstep(0.20, 0.30, World.tod) * (1.0 - smoothstep(0.72, 0.82, World.tod)))
	_mat.set_shader_parameter("cloud", maxf(World.cloud, World.rain))
	_mat.set_shader_parameter("wind", World.wind)
	_acc = minf(_acc + dt, STEP * 2.0)
	if _acc < STEP - 0.0005: return
	_acc -= STEP
	_ripple_step()
	if _acc >= STEP and _cur == 0:   # fps rendah: viewport 1 dirender setelah 0, dua langkah per frame aman
		_acc -= STEP
		_ripple_step()

func _ripple_step() -> void:
	var i := 1 - _cur
	var s: Vector2i = _ter.win_size
	if _vp[i].size != s:
		_vp[i].size = s
		_quad[i].size = s
	_org[i] = _ter.win_origin
	_steps = (_steps + 1) % 997
	var m: ShaderMaterial = _quad[i].material
	var d := _drops.duplicate()
	d.resize(MAX_DROPS)
	m.set_shader_parameter("water_b", _tex[_side])
	m.set_shader_parameter("origin", _org[i])
	m.set_shader_parameter("prev_origin", _org[_cur])
	m.set_shader_parameter("size", Vector2(s))
	m.set_shader_parameter("seed", float(_steps))
	m.set_shader_parameter("rain", World.rain if _ter.snow < 0.1 else 0.0)
	m.set_shader_parameter("n_drops", _drops.size())
	m.set_shader_parameter("drops", PackedVector4Array(d))
	_drops.clear()
	_vp[i].render_target_update_mode = SubViewport.UPDATE_ONCE
	_cur = i
	_mat.set_shader_parameter("ripple_tex", _vp[i].get_texture())
	_mat.set_shader_parameter("rip_origin", _org[i])

## Peta penuh disalin native (bukan loop GDScript): +-0,1 ms per tekstur, hanya bila berubah.
func _upload(dt: float) -> void:
	_t_water += dt
	_poll -= dt
	if _poll <= 0.0:
		_poll = POLL
		_slow = (_slow + 1) % 4
		if _slow == 1: _fx.update(_ter.float_img(World.flow_x))
		elif _slow == 3: _fy.update(_ter.float_img(World.flow_y))
		elif World.ice != _ice_data:
			_ice_data = World.ice.duplicate()
			_ice.update(_ter.float_img(_ice_data))
		if World.water != _water:
			_water = World.water.duplicate()
			_side = 1 - _side
			_tex[_side].update(_ter.float_img(_water))
			_t_water = 0.0
	var k := clampf(_t_water / POLL, 0.0, 1.0)
	_ter.put("w_mix", k if _side == 1 else 1.0 - k)

func _wake(dt: float) -> void:
	_walk -= dt
	if _walk > 0.0: return
	_walk = 0.09
	_wade(get_tree().get_first_node_in_group("player"))
	for e in get_tree().get_nodes_in_group("enemies"): _wade(e)

func _wade(e: Node2D) -> void:
	if e == null or e.get("flying") == true: return
	var p := e.global_position
	if not Rect2(_ter.win_origin, _ter.win_size).has_point(p) or World.depth_at(p) <= World.SHALLOW: return
	var v: Variant = e.get("vel")
	var sp: float = v.length() if v is Vector2 else 0.0
	if sp < 6.0:
		if randf() < 0.06: drop(p, 6.0, 0.25)
		return
	var r: Variant = e.get("radius")
	drop(p, clampf(float(r) if r != null else 6.0, 4.0, 16.0), clampf(sp / 160.0, 0.18, 0.7))

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, _ter.win_size), Color.WHITE)
