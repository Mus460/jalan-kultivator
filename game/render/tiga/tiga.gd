extends Node2D
## Gaya 3D: tanah, bangunan, pohon, dan rumput sungguhan di bawah tokoh 2D. Kameranya ortografis dan persis searah
## World.MIRING, jadi aturan main, kendali, dan urutan depan-belakang tetap milik lapisan 2D.
## Bangunan dipasang objects.gd lewat pasang(); tokoh tertutup benda 3D lewat penutup.gdshader; gabungannya di light_screen.
const Iso := preload("res://logic/iso.gd")
const CONTOH := ["w63"]            # daerah yang sudah punya semua modelnya
const N := 256
const GESER := 1.224745            # sama dengan umum.gdshaderinc
const PX := 16.0 * sqrt(2.0)       # px layar (480x270) per petak
const TG := 0.62                   # tinggi dunia (m) -> tinggi yang tampak
const ARAH := Vector3(0.612372, 0.5, 0.612372)      # dari tanah ke kamera
const JAUH := 27                   # petak dari tengah layar yang diisi pohon
const POHON := {World.O.OAK: "ek", World.O.PEACH: "persik", World.O.PINE: "pinus", World.O.BAMBOO: "bambu", World.O.SNOWPINE: "pinus_salju", World.O.DEADTREE: "mati", World.O.ROCK: "batu", World.O.LANTERN: "lentera", World.O.CRYSTAL: "kristal", World.O.ORE: "bijih"}
const RAGAM := {"batu": 3, "lentera": 1, "kristal": 1, "bijih": 1}
const LAMPU := 14

var gambar: SubViewport
var _letak: SubViewport
var _kam: Camera3D
var _kam_l: Camera3D
var _surya := DirectionalLight3D.new()
var _env := Environment.new()
var _lampu: Array[OmniLight3D] = []
var _tanah := MeshInstance3D.new()
var _bahan := {}                   # nama -> ShaderMaterial
var _rumput: MultiMeshInstance3D
var _mm := {}                      # nama model -> MultiMesh
var _bangunan: Array[Node3D] = []
var _tubuh := MultiMesh.new()
var _t := PackedFloat32Array()     # tinggi yang tampak, sudah rata di bawah bangunan
var _jenis: ImageTexture
var _halang: ImageTexture
var _obj := PackedByteArray()
var _tnh := PackedByteArray()
var _solid := PackedByteArray()
var _sel := Vector2i(-999, -999)
var _cek := 0.0
var _hembus := 0.0
var _mutu := -1
var _siluet := Node2D.new()
var penutup := ShaderMaterial.new()
@onready var _ter: Node2D = get_node("../Terrain")

func _ready() -> void:
	process_priority = 1003
	process_mode = PROCESS_MODE_ALWAYS
	gambar = _pandang(true)
	_letak = _pandang(false)
	_kam = gambar.get_child(0)
	_kam_l = _letak.get_child(0)
	var acak := RandomNumberGenerator.new()
	acak.seed = 5
	var titik := PackedByteArray()
	titik.resize(N * N)
	for i in titik.size(): titik[i] = acak.randi() & 255
	var L := {"derau": ImageTexture.create_from_image(Image.create_from_data(N, N, false, Image.FORMAT_R8, titik))}
	for k: String in ["tanah_a", "tanah_n", "bahan_a", "bahan_n", "daun_a"]: L[k] = load("res://art3d/%s.webp" % k)
	for a: Array in [["tanah", "tanah", 0.0], ["bangun", "bahan", 0.0], ["batang", "bahan", 1.0], ["daun_b", "daun", 0.12], ["daun", "daun", 1.0], ["rumput", "rumput", 0.0], ["letak_b", "letak", 0.0], ["letak_p", "letak", 1.0]]:
		var m := ShaderMaterial.new()
		m.shader = load("res://render/tiga/%s.gdshader" % a[1])
		for k: Array in [["warna_t", "tanah_a"], ["normal_t", "tanah_n"], ["warna_b", "bahan_a"], ["normal_b", "bahan_n"], ["warna_d", "daun_a"], ["derau", "derau"]]: m.set_shader_parameter(k[0], L[k[1]])
		m.set_shader_parameter("lentur", a[2])
		_bahan[a[0]] = m
	_bahan.letak_p.set_shader_parameter("titik", true)
	penutup.shader = load("res://render/tiga/penutup.gdshader")
	penutup.set_shader_parameter("letak", _letak.get_texture())
	material = ShaderMaterial.new()
	material.shader = load("res://render/tiga/latar.gdshader")
	for m: ShaderMaterial in [penutup, material]: m.set_shader_parameter("dunia", gambar.get_texture())
	_siluet.z_index = 30      # di atas semua penutup, di bawah cuaca dan cahaya
	_siluet.draw.connect(_gambar_siluet)
	add_child(_siluet)
	_bahan.tanah.set_shader_parameter("alun", World.spawn / 16.0)
	_cahaya()
	siapkan_tanah()
	_tanah.mesh = _jala(46, 3)
	_tanah.material_override = _bahan.tanah
	_tanah.custom_aabb = AABB(Vector3(-60, -5, -60), Vector3(120, 30, 120))
	gambar.add_child(_tanah)
	_buat_rumput()
	for o: int in POHON:
		for i: int in RAGAM.get(POHON[o], 2):
			var n: String = "p_%s%s" % [POHON[o], "" if RAGAM.get(POHON[o], 2) == 1 else str(i)]
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = load("res://art3d/%s.res" % n)
			mm.instance_count = 700
			mm.visible_instance_count = 0
			_mm[n] = mm
			_pasang_mm(mm, POHON[o] in ["batu", "lentera", "kristal", "bijih"])
	# tokoh 2D tetap menjatuhkan bayangan di dunia 3D
	var k := CapsuleMesh.new()
	k.radius = 0.24; k.height = 1.45; k.radial_segments = 10; k.rings = 3
	_tubuh.transform_format = MultiMesh.TRANSFORM_3D
	_tubuh.mesh = k
	_tubuh.instance_count = 96
	_tubuh.visible_instance_count = 0
	var tb := MultiMeshInstance3D.new()
	tb.multimesh = _tubuh
	tb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	tb.custom_aabb = _rumput.custom_aabb
	gambar.add_child(tb)

func _pandang(utama: bool) -> SubViewport:
	var v := SubViewport.new()
	v.own_world_3d = true
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	v.positional_shadow_atlas_size = 0
	if not utama:
		v.use_hdr_2d = true
		v.transparent_bg = true
	var c := Camera3D.new()
	c.projection = Camera3D.PROJECTION_ORTHOGONAL
	c.near = 0.5
	c.far = 62.0
	c.basis = Basis.looking_at(-ARAH)
	v.add_child(c)
	add_child(v)
	return v

func _cahaya() -> void:
	_env.background_mode = Environment.BG_COLOR
	_env.background_color = Color(0.2, 0.25, 0.3)
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.tonemap_mode = Environment.TONE_MAPPER_ACES
	_env.tonemap_white = 6.0
	_env.glow_enabled = true
	_env.glow_intensity = 0.55
	_env.glow_bloom = 0.04
	_env.glow_hdr_threshold = 1.1
	_env.adjustment_enabled = true
	_env.adjustment_contrast = 1.06
	_env.adjustment_saturation = 1.08
	_env.ssao_radius = 0.9
	_env.ssao_intensity = 2.2
	_env.ssao_power = 1.4
	_kam.environment = _env
	_surya.shadow_enabled = true
	_surya.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_surya.directional_shadow_max_distance = 56.0
	_surya.shadow_blur = 1.3
	_surya.shadow_normal_bias = 1.4
	_surya.shadow_bias = 0.05
	gambar.add_child(_surya)
	for i in LAMPU:
		var l := OmniLight3D.new()
		l.visible = false
		l.omni_attenuation = 1.3
		l.light_specular = 0.4
		gambar.add_child(l)
		_lampu.append(l)

## 0 hemat .. 2 tinggi, sama dengan pilihan kualitas di Pengaturan. Tablet dan ponsel selalu satu tingkat lebih ringan.
func _atur_mutu() -> void:
	var q := int(Engine.get_meta("quality", 1)) - int(OS.has_feature("mobile"))
	if q == _mutu: return
	_mutu = q
	gambar.scaling_3d_scale = [0.5, 0.62, 0.77, 1.0][q + 1]
	gambar.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR if q < 1 else Viewport.SCALING_3D_MODE_FSR
	gambar.msaa_3d = Viewport.MSAA_2X if q >= 1 else Viewport.MSAA_DISABLED
	_env.ssao_enabled = q == 2
	_env.glow_enabled = q >= 1
	RenderingServer.directional_shadow_atlas_set_size([1024, 2048, 3072, 4096][q + 1], true)
	RenderingServer.directional_soft_shadow_filter_set_quality([RenderingServer.SHADOW_QUALITY_HARD, RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM][q + 1])
	_rumput.multimesh.visible_instance_count = int(_rumput.multimesh.instance_count * [0.2, 0.4, 0.65, 1.0][q + 1])

static func _jala(sisi: int, per: int) -> ArrayMesh:
	var n := sisi * per
	var v := PackedVector3Array()
	var ix := PackedInt32Array()
	for y in n + 1: for x in n + 1: v.append(Vector3(x / float(per) - sisi * 0.5, 0, y / float(per) - sisi * 0.5))
	for y in n:
		for x in n:
			var i := y * (n + 1) + x
			ix.append_array([i, i + 1, i + n + 2, i, i + n + 2, i + n + 1])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m

func _buat_rumput() -> void:
	var v := PackedVector3Array()
	var ix := PackedInt32Array()
	var r := RandomNumberGenerator.new()
	r.seed = 9
	for b in 8:      # serumpun helai yang meruncing dan merunduk
		var a := r.randf() * TAU
		var o := Vector3(r.randf_range(-0.15, 0.15), 0, r.randf_range(-0.15, 0.15))
		var d := Vector3(cos(a), 0, sin(a))
		var s := Vector3(-d.z, 0, d.x) * r.randf_range(0.013, 0.022)
		var h := r.randf_range(0.17, 0.34)
		var l := r.randf_range(0.04, 0.16)
		var i := v.size()
		v.append_array([o - s, o + s, o - s * 0.8 + d * l * 0.35 + Vector3(0, h * 0.6, 0), o + s * 0.8 + d * l * 0.35 + Vector3(0, h * 0.6, 0), o + d * l + Vector3(0, h, 0)])
		ix.append_array([i, i + 1, i + 2, i + 1, i + 3, i + 2, i + 2, i + 3, i + 4])
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_INDEX] = ix
	var nrm := PackedVector3Array(); nrm.resize(v.size()); nrm.fill(Vector3.UP)
	a[Mesh.ARRAY_NORMAL] = nrm
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = m
	mm.instance_count = 22000
	for i in mm.instance_count: mm.set_instance_transform(i, Transform3D(Basis(), Vector3(r.randf() * 32.0, 0, r.randf() * 32.0)))
	_rumput = MultiMeshInstance3D.new()
	_rumput.multimesh = mm
	_rumput.material_override = _bahan.rumput
	_rumput.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rumput.custom_aabb = AABB(Vector3(-600, -20, -600), Vector3(1200, 60, 1200))
	gambar.add_child(_rumput)

## Satu benda di dua dunia: yang dilihat, dan yang mencatat letak depan-belakangnya.
func _pasang_mm(mm: MultiMesh, kaku: bool) -> void:
	var a := MultiMeshInstance3D.new()
	a.multimesh = mm
	a.custom_aabb = AABB(Vector3(-100, -20, -100), Vector3(600, 80, 600))
	if kaku and mm.mesh.get_surface_count() == 1: a.material_override = _bahan.bangun
	else:      # mesh milik sumber daya bersama; bahannya dipasang sekali
		mm.mesh = mm.mesh.duplicate()
		for i in mm.mesh.get_surface_count(): mm.mesh.surface_set_material(i, _bahan.daun if mm.mesh.surface_get_name(i) == "daun" else _bahan.batang)
	gambar.add_child(a)
	var b := MultiMeshInstance3D.new()
	b.multimesh = mm
	b.custom_aabb = a.custom_aabb
	b.material_override = _bahan.letak_p
	_letak.add_child(b)

func bersihkan() -> void:
	for b in _bangunan: b.queue_free()
	_bangunan.clear()
	siapkan_tanah()

func pasang(art: String, p: Vector2) -> void:
	var mesh: Mesh = load("res://art3d/%s.res" % art)
	for v: SubViewport in [gambar, _letak]:
		var m := MeshInstance3D.new()
		m.mesh = mesh
		m.position = tempat(p)
		if v == gambar:
			for i in mesh.get_surface_count(): m.set_surface_override_material(i, _bahan.daun_b if mesh.surface_get_name(i) == "daun" else _bahan.bangun)
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		else: m.material_override = _bahan.letak_b
		v.add_child(m)
		_bangunan.append(m)

## Titik px dunia -> titik di dunia 3D, menempel di tanah.
func tempat(p: Vector2, naik := 0.0) -> Vector3:
	var g := p / 16.0
	var h := tinggi(g) + naik
	return Vector3(g.x + GESER * h, h, g.y + GESER * h)

func tinggi(g: Vector2) -> float:
	var q := (g - Vector2(0.5, 0.5)).clamp(Vector2.ZERO, Vector2(N - 1.01, N - 1.01))
	var i := int(q.y) * N + int(q.x)
	var f := q - q.floor()
	return lerpf(lerpf(_t[i], _t[i + 1], f.x), lerpf(_t[i + N], _t[i + N + 1], f.x), f.y)

## Peta tinggi untuk shader. Tanah di bawah tapak bangunan diratakan; titik layarnya tidak ikut berubah.
func siapkan_tanah() -> void:
	_t = World.height.duplicate()
	for i in _t.size(): _t[i] *= TG
	for b in World.buildings:
		var d: Array = Iso.B.get(b.art, [])
		var u: Vector2 = Vector2(b.tapak.size) if b.get("tapak") else d[2] / 16.0 if d else Vector2(4, 2)
		var g: Vector2 = b.pos / 16.0
		var r := Rect2(g.x - u.x * 0.5, g.y - u.y, u.x, u.y).grow(0.8)
		var h := tinggi(r.get_center())
		for y in range(maxi(0, int(r.position.y) - 3), mini(N, int(r.end.y) + 4)):
			for x in range(maxi(0, int(r.position.x) - 3), mini(N, int(r.end.x) + 4)):
				var q := Vector2(x + 0.5, y + 0.5)
				var j := (q - q.clamp(r.position, r.end)).length()
				_t[y * N + x] = lerpf(h, _t[y * N + x], smoothstep(0.0, 2.6, j))
	var px := PackedFloat32Array()
	px.resize(N * N * 4)
	for i in N * N:
		var x := i % N
		px[i * 4] = _t[i]
		px[i * 4 + 1] = (_t[i + int(x < N - 1)] - _t[i - int(x > 0)]) * 0.5
		px[i * 4 + 2] = (_t[mini(i + N, N * N - 1)] - _t[maxi(i - N, 0)]) * 0.5
		px[i * 4 + 3] = World.water[i]
	var im := Image.create_from_data(N, N, false, Image.FORMAT_RGBAF, px.to_byte_array())
	im.convert(Image.FORMAT_RGBAH)
	var t := ImageTexture.create_from_image(im)
	for k: String in ["tanah", "rumput"]: _bahan[k].set_shader_parameter("medan", t)
	_sel = Vector2i(-999, -999)

func _petak() -> void:
	if World.ground != _tnh or _jenis == null:
		_tnh = World.ground.duplicate()
		_jenis = ImageTexture.create_from_image(Image.create_from_data(N, N, false, Image.FORMAT_R8, _tnh))
		for k: String in ["tanah", "rumput"]: _bahan[k].set_shader_parameter("jenis", _jenis)
	if World.obj != _obj or World.solid != _solid:
		_obj = World.obj.duplicate()
		_solid = World.solid.duplicate()
		var h := _solid.duplicate()
		for i in N * N: if h[i] or _obj[i] == World.O.PUING: h[i] = 255
		_halang = ImageTexture.create_from_image(Image.create_from_data(N, N, false, Image.FORMAT_R8, h))
		_bahan.rumput.set_shader_parameter("halang", _halang)
		_sel = Vector2i(-999, -999)

## Pohon dan batu di sekitar layar; disusun ulang tiap kamera bergeser enam petak.
func _isi(c: Vector2) -> void:
	var s := Vector2i((c / 6.0).floor())
	if s == _sel: return
	_sel = s
	var ob: Node2D = get_node("../Entities/Objects")
	var jml := {}
	for k: String in _mm: jml[k] = 0
	var a := Vector2i(c) - Vector2i(JAUH, JAUH)
	for ty in range(maxi(a.y, 0), mini(a.y + JAUH * 2 + 8, N)):
		for tx in range(maxi(a.x, 0), mini(a.x + JAUH * 2 + 8, N)):
			var i := ty * N + tx
			var tebing: bool = World.cliff[i] == 1      # tebing: bongkahan batu berderet
			var n: String = "batu" if tebing else POHON.get(_obj[i], "")
			if n == "" or absf((tx - ty) - (c.x - c.y)) > 40.0: continue
			var ragam: int = RAGAM.get(n, 2)
			var k := "p_" + n + ("" if ragam == 1 else str(ob._h(i, 2) % ragam))
			if jml[k] >= _mm[k].instance_count: continue
			var x: float = tx * 16.0 + 8.0 + (ob._h(i, 1) % 5 - 2 if _obj[i] in World.TREES else 0)
			var u: float = 0.82 + (ob._h(i, 7) % 100) * 0.0042 if ragam > 1 else 1.0
			if tebing: u *= 1.35
			_mm[k].set_instance_transform(jml[k], Transform3D(Basis(Vector3.UP, (ob._h(i, 8) % 628) * 0.01 if ragam > 1 else 0.0).scaled(Vector3(u, u, u)), tempat(Vector2(x, ty * 16.0 + 12.0))))
			jml[k] += 1
	for k: String in _mm: _mm[k].visible_instance_count = jml[k]

func _process(dt: float) -> void:
	_atur_mutu()
	var v := get_viewport()
	var luas := v.get_visible_rect().size
	var layar := Vector2i(v.get_texture().get_size())
	if gambar.size != layar:
		gambar.size = layar
		_letak.size = layar / 2
	var t := v.canvas_transform
	var c := (t.affine_inverse() * (luas * 0.5)) / 16.0
	for k: Camera3D in [_kam, _kam_l]:
		k.size = luas.y / PX
		k.position = Vector3(c.x, 0, c.y) + ARAH * 34.0
	_tanah.position = Vector3(floorf(c.x), 0, floorf(c.y))
	_bahan.tanah.set_shader_parameter("asal", c.floor())
	_bahan.rumput.set_shader_parameter("pusat", c)
	for m: ShaderMaterial in [penutup, _bahan.letak_b, _bahan.letak_p]: m.set_shader_parameter("s0", floorf(c.x + c.y))
	_cek -= dt
	if _cek <= 0.0:
		_cek = 0.25
		_petak()
	_isi(c)
	_tokoh(c)
	_langit(dt)
	transform = t.affine_inverse()
	queue_redraw()
	_siluet.global_transform = Transform2D.IDENTITY
	_siluet.queue_redraw()

func _draw() -> void: draw_rect(get_viewport_rect().grow(8.0), Color.WHITE)

## Pemain dan musuh digambar tipis sekali lagi di atas segalanya: tak terlihat bedanya di tempat terbuka, jadi siluet di balik bangunan.
func _gambar_siluet() -> void:
	for g: String in ["player", "enemies"]:
		for e: Node in get_tree().get_nodes_in_group(g):
			var b: Variant = e.get("bayang")
			if not b is Array or b.is_empty() or not e.is_visible_in_tree(): continue
			var s: Vector2 = b[1].size
			_siluet.draw_set_transform_matrix(World.tegak(e.global_position))
			_siluet.draw_texture_rect_region(b[0], Rect2(-s.x * 0.5, -s.y - b[3], s.x * (-1.0 if b[2] else 1.0), s.y), b[1], Color(1, 1, 1, 0.5 * e.modulate.a))

func _tokoh(c: Vector2) -> void:
	var n := 0
	var d := PackedVector4Array()
	var titik: Array[Vector3] = []      # px dunia x, y, tinggi terbang
	for g in ["player", "enemies", "bayang", "pendamping"]:
		for e: Node in get_tree().get_nodes_in_group(g):
			if e is Node2D and e.visible: titik.append(Vector3(e.position.x, e.position.y, float(e.get("z")) if e.get("z") != null else 0.0))
	var rm := get_tree().get_first_node_in_group("ramai")
	if rm: for o in rm._orang: if o.tampak: titik.append(Vector3(o.pos.x, o.pos.y, 0))
	for q in titik:
		if n >= _tubuh.instance_count: break
		var p := Vector2(q.x, q.y)
		if (p / 16.0).distance_to(c) > 24.0: continue
		var at := tempat(p)
		at.y += 0.72 + q.z / 19.6
		_tubuh.set_instance_transform(n, Transform3D(Basis(), at))
		n += 1
		if d.size() < 14 and q.z < 4.0: d.append(Vector4(p.x / 16.0, p.y / 16.0, 0.75, 0))
	_tubuh.visible_instance_count = n
	_bahan.rumput.set_shader_parameter("n_dorong", d.size())
	d.resize(14)
	_bahan.rumput.set_shader_parameter("dorong", d)

func _langit(dt: float) -> void:
	var l: Node2D = get_node("../Lighting")
	var hari: float = l.daylight()
	var senja := clampf(l.senja(), 0.0, 1.0)
	var mendung := clampf(maxf(World.cloud, World.rain) * 0.8 + World.storm * 0.2, 0.0, 1.0)
	var f := clampf((World.tod - 0.22) / 0.58, 0.0, 1.0)
	var siang := World.tod > 0.22 and World.tod < 0.80
	var naik := deg_to_rad(lerpf(17.0, 52.0, sin(f * PI))) if siang else deg_to_rad(48.0)
	var az := deg_to_rad(lerpf(-34.0, 34.0, f)) if siang else 0.35
	var s := Vector2(-0.72, 0.42).rotated(-az).normalized() * cos(naik)      # matahari di kiri layar: muka selatan bangunan terang, bayangan jatuh ke kanan
	_surya.basis = Basis.looking_at(-Vector3(s.x, sin(naik), s.y))
	var pudar := smoothstep(0.0, 0.05, absf(World.tod - 0.22)) * smoothstep(0.0, 0.05, absf(World.tod - 0.80))      # berganti dengan bulan saat keduanya redup
	_surya.light_color = Color(0.56, 0.68, 1.0) if not siang else Color(1.0, 0.95, 0.86).lerp(Color(1.0, 0.68, 0.42), senja)
	_surya.light_energy = (0.75 if not siang else lerpf(1.5, 2.6, hari)) * pudar * (1.0 - 0.72 * mendung) + World.storm * 0.0
	_surya.light_angular_distance = lerpf(0.6, 3.0, mendung)
	var amb := Color(0.17, 0.23, 0.46).lerp(Color(0.60, 0.72, 0.92), hari).lerp(Color(0.82, 0.60, 0.62), senja * 0.5)
	_env.ambient_light_color = amb.lerp(Color(0.62, 0.68, 0.74) * (0.35 + 0.65 * hari), mendung * 0.7)
	_env.ambient_light_energy = lerpf(0.85, 1.0, hari) + mendung * 0.22
	_env.background_color = _env.ambient_light_color * 0.4
	_hembus = fmod(_hembus + dt * (0.8 + World.wind.length() * 0.03), TAU * 1000.0)
	RenderingServer.global_shader_parameter_set("tiga_cuaca", Vector4(_ter.wet, _ter.snow, 1.0 - hari, fmod(_ter.time, 600.0)))
	var a := World.wind.normalized()
	RenderingServer.global_shader_parameter_set("tiga_angin", Vector4(a.x, a.y, _hembus, clampf(World.wind.length() / 60.0, 0.05, 1.6)))
	var kuat := lerpf(3.4, 0.8, hari * (1.0 - mendung))
	var urut := range(l._n)
	urut.sort_custom(func(i: int, j: int) -> bool: return l._lp[i].w * l._lp[i].z > l._lp[j].w * l._lp[j].z)
	for i in LAMPU:
		var o := _lampu[i]
		o.visible = i < urut.size()
		if not o.visible: continue
		var q: Vector4 = l._lp[urut[i]]
		var w: Vector4 = l._lc[urut[i]]
		o.position = tempat(Vector2(q.x, q.y), 0.9)
		o.omni_range = maxf(q.z / 16.0 * 1.25, 1.0)
		o.light_color = Color(w.x, w.y, w.z)
		o.light_energy = q.w * kuat * 0.5
