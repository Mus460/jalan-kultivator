extends Node2D
## Tanah: satu quad selebar layar. Juga pemilik uniform bersama (jendela dunia, peta data, basah, salju)
## untuk semua material medan: share(mat) mendaftar, put(nama, nilai) mengirim ke semuanya.
const MARGIN := 16
var win_origin := Vector2.ZERO       # px dunia, bulat
var win_size := Vector2i(512, 302)   # ukuran jendela = layar + 2*MARGIN
var time := 0.0
var wet := 0.0                       # 0..1, dibaca bebas modul lain
var snow := 0.0
var _mats: Array[ShaderMaterial] = []
var _vals := {}
var _ground: PackedByteArray
var _ground_tex: ImageTexture
var _poll := 0.0
var cliff_drawn := PackedByteArray() # 1 = petak tebing sudah tergambar oleh shader; sisanya diberi batu oleh objects.gd

func _ready() -> void:
	z_index = -20
	process_priority = 1000   # setelah kamera
	var m := ShaderMaterial.new()
	m.shader = preload("res://render/terrain.gdshader")
	material = m
	share(m)
	var fn := FastNoiseLite.new()
	fn.seed = 7
	fn.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	fn.fractal_octaves = 2
	fn.frequency = 1.0 / 26.0
	put("noise_tex", ImageTexture.create_from_image(fn.get_seamless_image(256, 256)))
	put("atlas", Art.tex("ground", Vector2i(768, 64)))
	put("paving", Art.tex("paving", Vector2i(256, 256)))
	put("emblem", Art.tex("emblem", Vector2i(176, 132)))
	var polos: bool = World.situs.size() > 0 and World.situs[0].jenis in ["desa", "benteng", "tambang", "reruntuhan"]      # tanpa pelataran, tanpa lambang
	put("emblem_at", Vector2(-9999, -9999) if polos else World.spawn.floor())
	put("miring", World.miring)
	m.set_shader_parameter("cliff_tex", Art.tex("cliff", Vector2i(128, 96)))
	m.set_shader_parameter("cliff_map", _bake_cliff())
	put("height_map", float_tex(World.height))
	_ground = World.ground.duplicate()
	_ground_tex = ImageTexture.create_from_image(_byte_img(_ground))
	put("ground_map", _ground_tex)
	Bus.tile_changed.connect(func(_t: Vector2i) -> void: _poll = 0.0)

## Peta kontur tebing 1024x1024. Petak bermuka selatan dihitung rendah supaya muka batunya jatuh tepat di petak yang menghalangi.
func _bake_cliff() -> ImageTexture:
	var b: Array = World.tebing if World.tebing else panggang(World)
	cliff_drawn = b[1]
	return ImageTexture.create_from_image(b[0])

## [gambar kontur, petak yang muka batunya digambar]; tidak menyentuh pohon adegan, jadi boleh di thread lain.
static func panggang(w: Node) -> Array:
	const N := World.N
	var h: PackedFloat32Array = w.height
	var cl: PackedByteArray = w.cliff
	var gambar := PackedByteArray()
	var near := [-N, N, -1, 1, -N - 1, -N + 1, N - 1, N + 1]
	var v := PackedByteArray()   # 0 belum tahu, 1 rendah, 2 tinggi
	v.resize(N * N)
	gambar.resize(N * N)
	var front := PackedInt32Array()
	for i in range(N * 2, N * (N - 2)):
		if not cl[i]: continue
		var lim := h[i] - 0.8
		v[i] = 1 if h[i + N] < lim and h[i - N] >= lim else 2
		front.append(i)
		for st: int in near:
			var j := i + st
			if cl[j]: continue
			if h[j] < lim: v[j] = 1
			elif v[j] == 0: v[j] = 2
			front.append(j)
	for ring in 3:               # sisi tinggi/rendah merambat tiga petak; kontur di luar itu tidak digambar
		var next := PackedInt32Array()
		for i in front:
			for k in 4:
				var j: int = i + near[k]
				if j >= 0 and j < N * N and v[j] == 0:
					v[j] = v[i]
					next.append(j)
		front = next
	var px := PackedByteArray()
	px.resize(N * N * 3)
	for i in N * N:
		if v[i] == 0: continue
		px[i * 3] = 255 if v[i] == 2 else 0
		px[i * 3 + 1] = 255 if cl[i] else 0
		px[i * 3 + 2] = 255
		if cl[i]: gambar[i] = int(v[i - N] == 2 if v[i] == 1 else [1, -1, N, -N].any(func(st: int) -> bool: return v[i + st] == 1))
	var im := Image.create_from_data(N, N, false, Image.FORMAT_RGB8, px)
	im.resize(N * 4, N * 4, Image.INTERPOLATE_CUBIC)
	return [im, gambar]

func share(m: ShaderMaterial) -> void:
	_mats.append(m)
	for k in _vals: m.set_shader_parameter(k, _vals[k])

func put(k: String, v: Variant) -> void:
	_vals[k] = v
	for m in _mats: m.set_shader_parameter(k, v)

static func float_img(a: PackedFloat32Array) -> Image:
	return Image.create_from_data(World.N, World.N, false, Image.FORMAT_RF, a.to_byte_array())
static func float_tex(a: PackedFloat32Array) -> ImageTexture:
	return ImageTexture.create_from_image(float_img(a))
func _byte_img(a: PackedByteArray) -> Image:
	return Image.create_from_data(World.N, World.N, false, Image.FORMAT_R8, a)

func _process(dt: float) -> void:
	time = fmod(time + dt, 7200.0)
	var o := (-get_viewport().get_canvas_transform().origin).floor() - Vector2(MARGIN, MARGIN)
	var s := Vector2i(get_viewport().get_visible_rect().size) + Vector2i(MARGIN, MARGIN) * 2
	if World.miring:      # kotak dunia yang melingkupi layar miring
		var r := get_viewport().get_canvas_transform().affine_inverse() * get_viewport_rect()
		o = r.position.floor() - Vector2(MARGIN, MARGIN)
		s = Vector2i(r.size.ceil()) + Vector2i(MARGIN, MARGIN) * 2
	if o != win_origin or s != win_size:
		win_origin = o
		win_size = s
		position = o
		queue_redraw()
		put("win_origin", o)
		put("win_size", Vector2(s))
	_poll -= dt
	if _poll <= 0.0:
		_poll = 0.25
		if World.ground != _ground:
			_ground = World.ground.duplicate()
			_ground_tex.update(_byte_img(_ground))
	var w := get_tree().get_first_node_in_group("weather")
	var snowing: bool = w != null and str(w.get("kind")) == "salju"
	wet = move_toward(wet, 0.0 if snowing else clampf(World.rain * 1.3, 0.0, 1.0), dt * (0.07 if World.rain > 0.05 and not snowing else 0.012))
	snow = move_toward(snow, 0.85 if snowing else 0.0, dt * (0.03 if snowing else 0.012))
	put("t", time)
	put("wet", wet)
	put("snow", snow)
	put("rain", 0.0 if snowing else World.rain)
	put("sky", sky_color())
	put("sun", sun_dir())
	put("shadow_col", Color(0.12, 0.13, 0.30, shadow_strength()))

## Warna langit yang dipantulkan air.
func sky_color() -> Vector3:
	var h := World.tod
	var day := smoothstep(0.20, 0.30, h) * (1.0 - smoothstep(0.72, 0.82, h))
	var dusk := exp(-pow((h - 0.25) / 0.035, 2.0)) + exp(-pow((h - 0.76) / 0.04, 2.0))
	var c := Color(0.16, 0.22, 0.44).lerp(Color(0.60, 0.84, 0.95), day).lerp(Color(0.98, 0.62, 0.42), clampf(dusk, 0.0, 1.0) * 0.8)
	c = c.lerp(Color(0.56, 0.62, 0.70) * (0.4 + 0.6 * day), maxf(World.cloud, World.rain) * 0.7)
	return Vector3(c.r, c.g, c.b)

## Arah jatuh bayangan per px tinggi. Selalu ke kanan bawah karena semua sprite dicahayai dari kiri atas; memanjang saat pagi dan senja.
func sun_dir() -> Vector2:
	var noon := sin(clampf((World.tod - 0.22) / 0.56, 0.0, 1.0) * PI)
	return Vector2(lerpf(0.95, 0.42, noon), lerpf(0.44, 0.34, noon))

func shadow_strength() -> float:
	var day := smoothstep(0.22, 0.30, World.tod) * (1.0 - smoothstep(0.72, 0.80, World.tod))
	return lerpf(0.22, 0.50, day) * (1.0 - 0.65 * maxf(World.cloud, World.fog))

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, win_size), Color.WHITE)
