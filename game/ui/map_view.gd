extends Control
## Peta dari data World. round_view = minimap bundar mengikuti pemain, selain itu seluruh pulau.
const K := preload("res://ui/kit.gd")
const SPAN := 0.27   # bagian peta yang terlihat di minimap
const D := preload("res://logic/data.gd")

static var img: Image
static var tex: ImageTexture
static var dirty := false

var round_view := true
var target: Variant = null   # Vector2 atau null
var kisah: Array[Vector2] = []  # tujuan kisah sampingan di peta ini
var pick := Vector2.INF        # tanda yang disorot di peta besar, px dunia
var _base: TextureRect
var _over: Control
var _mat: ShaderMaterial

static var _warna: Array = GROUND
static var _air := [Color("4f9aae"), Color("173f57")]

static func rebuild() -> void:
	var n := World.N
	_warna = GROUND
	_air = [Color("4f9aae"), Color("173f57")]
	if Art.has("ground_" + Art.tema):      # peta lain: warna rata-rata dari gambar tanahnya sendiri
		var im: Image = Art.tex("ground").get_image()
		if im.is_compressed(): im.decompress()
		im.resize(12, 1, Image.INTERPOLATE_LANCZOS)
		_warna = range(12).map(func(k: int) -> Color: return Color(im.get_pixel(k, 0), 1.0))
	var air: Array = GS.D.PETA[World.peta].get("air", [])
	if air: _air = [Color(air[1].x, air[1].y, air[1].z), Color(air[5].x, air[5].y, air[5].z)]
	var data := PackedByteArray()
	data.resize(n * n * 3)
	for y in n:
		for x in n:
			var c := _color(x, y)
			var i := (y * n + x) * 3
			data[i] = c.r8; data[i + 1] = c.g8; data[i + 2] = c.b8
	img = Image.create_from_data(n, n, false, Image.FORMAT_RGB8, data)
	if tex: tex.set_image(img)
	else: tex = ImageTexture.create_from_image(img)

static func patch(t: Vector2i) -> void:
	if img == null or t.x < 0 or t.y < 0 or t.x >= World.N or t.y >= World.N: return
	img.set_pixelv(t, _color(t.x, t.y))
	dirty = true

const GROUND := [Color("cdb98a"), Color("6f9a58"), Color("4b7a4b"), Color("dfe8ea"), Color("858a86"), Color("5a4b4a"),
	Color("c0a878"), Color("2b5d72"), Color("3a322d"), Color("9a7146"), Color("ee6a2c"), Color("82a653")]

static func _color(x: int, y: int) -> Color:
	var i := y * World.N + x
	if World.solid[i]: return Color("8a3b2c")
	var g := World.ground[i]
	var w := World.water[i]
	if World.ice[i] > 0.0: return Color("b9e4ee")
	if w > World.SHALLOW and g != World.G.BRIDGE and g != World.G.LAVA:
		return _air[0].lerp(_air[1], clampf(w / 2.5, 0.0, 1.0))
	var c: Color = _warna[g]
	var o := World.obj[i]
	if o == World.O.PEACH: c = c.lerp(Color("e59ab0"), 0.6)
	elif o in World.TREES: c = c.darkened(0.28)
	elif o == World.O.ROCK: c = c.darkened(0.15)
	elif o == World.O.PUING: c = c.lerp(Color("8c8478"), 0.6)
	if World.cliff[i]: c = c.darkened(0.42)
	elif x > 0 and y > 0:
		var d := World.height[i] - World.height[i - World.N - 1]   # cahaya dari kiri atas
		c = c.lightened(clampf(-d * 0.12, 0.0, 0.18)) if d < 0.0 else c.darkened(clampf(d * 0.12, 0.0, 0.22))
	return c

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_base = TextureRect.new()
	_base.set_anchors_preset(PRESET_FULL_RECT)
	_base.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_base.mouse_filter = MOUSE_FILTER_IGNORE
	_mat = ShaderMaterial.new()
	_mat.shader = load("res://ui/map.gdshader")
	_mat.set_shader_parameter("circle", round_view)
	_mat.set_shader_parameter("span", SPAN if round_view else 1.0)
	if round_view and World.miring:
		var b := World.MIRING.affine_inverse()
		b.origin = Vector2.ZERO
		_mat.set_shader_parameter("putar", b)
	_base.material = _mat
	add_child(_base)
	_over = Control.new()
	_over.set_anchors_preset(PRESET_FULL_RECT)
	_over.mouse_filter = MOUSE_FILTER_IGNORE
	_over.draw.connect(_draw_over)
	add_child(_over)

func _process(_dt: float) -> void:
	if not is_visible_in_tree() or not World.ready_data(): return
	if tex == null: rebuild()
	_base.texture = tex
	if dirty and Engine.get_process_frames() % 30 == 0:
		dirty = false
		tex.update(img)
	if round_view: _mat.set_shader_parameter("center", _center() / (World.N * World.T))
	_over.queue_redraw()

func _center() -> Vector2:
	if not round_view: return Vector2.ONE * World.N * World.T * 0.5
	var p := get_tree().get_first_node_in_group("player") as Node2D
	return p.position if p else World.spawn

## px dunia -> px kendali; di minimap ikon jauh dijepit ke tepi bila clamp.
func _at(p: Vector2, clamp_edge: bool) -> Vector2:
	var d := (p - _center()) / (World.N * World.T) / (SPAN if round_view else 1.0) * size
	if round_view: d = World.layar(d)
	var lim := size.x * 0.5 - 14.0
	if round_view and d.length() > lim:
		if not clamp_edge: return Vector2.INF
		d = d.limit_length(lim)
	return size * 0.5 + d

## Kebalikannya, untuk peta besar.
func titik(q: Vector2) -> Vector2: return (q / size).clamp(Vector2.ZERO, Vector2.ONE) * World.N * World.T

func _draw_over() -> void:
	var o := _over
	var k := 1.0 if round_view else 1.5
	for c in World.crystals:
		var q := _at(c, false)
		if q != Vector2.INF: _diamond(o, q, 6.0 * k, Color("7fe6ff"))
	var live := {}
	for e in get_tree().get_nodes_in_group("enemies"):
		if e.get("is_boss"): live[e.get("kind")] = e.position
		elif round_view:
			var q := _at(e.position, false)
			if q != Vector2.INF: o.draw_circle(q, 3.5, K.INK); o.draw_circle(q, 2.5, K.CIN)
	var named := Rect2()
	if World.gerbang != Vector2.ZERO:
		var q := _at(World.gerbang, false)
		if q != Vector2.INF: _perahu(o, q, k)
	for b in _bos():
		var dead: bool = GS.counts.get(b[0], 0) > 0 and not live.has(b[0])
		var at := _at(live.get(b[0], b[1]), true)
		_boss(o, at, k, dead)
		if not round_view: 
			var half := K.font().get_string_size(D.ENEMIES[b[0]].name, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x * 0.5 + 10.0
			var c := Vector2(clampf(at.x, half, size.x - half), at.y + (32 if at.y < size.y - 50 else -32))
			var r := Rect2(c - Vector2(half, 14), Vector2(half * 2.0, 28))
			if r.intersects(named): c.y = at.y - 32   # dua sarang berdekatan: nama kedua naik ke atas tandanya
			named = r
			K.text_mid(o, "isi", D.ENEMIES[b[0]].name, c, 20, K.PAPER, 8)
	for n in World.npcs:
		var q := _at(n.pos, false)
		if q == Vector2.INF: continue
		if n.get("ikut", false):
			K.draw_hati(o, (q - Vector2(7, 6) * k).round(), 2.0 * k)
			continue
		o.draw_circle(q, 7.0 * k, K.INK)
		o.draw_circle(q, 5.0 * k, K.JADE)
	for t: Vector2 in kisah: _diamond(o, _at(t, true), 6.0 * k, Color("ff9fc4"))
	if target is Vector2:
		var q := _at(target, true)
		_star(o, q, (11.0 + sin(Time.get_ticks_msec() * 0.005) * 2.0) * k, K.GOLD)
	if pick != Vector2.INF: o.draw_arc(_at(pick, true), 24.0, 0, TAU, 40, K.PAPER, 3.0, true)
	var pl := get_tree().get_first_node_in_group("player") as Node2D
	if pl:
		var f: Vector2 = pl.get("facing") if pl.get("facing") is Vector2 else Vector2.DOWN
		if round_view: f = World.layar(f)
		_arrow(o, _at(pl.position, true), f.angle(), 10.0 * k)
	if round_view:
		var c := size * 0.5
		var r := size.x * 0.5
		o.draw_arc(c, r, 0, TAU, 96, K.INK, 12.0, true)
		o.draw_arc(c, r + 1, 0, TAU, 96, K.JADE_DK, 4.0, true)
		for i in 8:   # delapan trigram: tiga garis, utuh atau putus
			var a := TAU * i / 8.0 - PI * 0.5
			if i == 0: continue
			o.draw_line(c + Vector2.from_angle(a) * (r - 5), c + Vector2.from_angle(a) * (r + 6), K.GOLD, 3.0)
		var u := c + World.layar(Vector2.UP).normalized() * r
		o.draw_circle(u, 16, K.INK)
		o.draw_arc(u, 16, 0, TAU, 32, K.GOLD, 2.0, true)
		K.text_mid(o, "isi", "U", u, 20, K.PAPER)

func _diamond(o: CanvasItem, p: Vector2, r: float, col: Color) -> void:
	for s in [[r + 2.5, K.INK], [r, col]]:
		o.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -s[0] * 1.4), p + Vector2(s[0], 0), p + Vector2(0, s[0] * 1.4), p + Vector2(-s[0], 0)]), s[1])

func _star(o: CanvasItem, p: Vector2, r: float, col: Color) -> void:
	for s in [[r + 3.5, K.INK], [r, col]]:
		var pts := PackedVector2Array()
		for i in 8: pts.append(p + Vector2.from_angle(TAU * i / 8.0 - PI * 0.5) * (s[0] if i % 2 == 0 else s[0] * 0.42))
		o.draw_colored_polygon(pts, s[1])

## Sarang bos yang sudah boleh diketahui pemain.
func _bos() -> Array:
	return World.bos.keys().filter(func(b: String) -> bool: return World.bos[b] != Vector2.ZERO and D.ENEMIES.has(b) and GS.syarat(D.ENEMIES[b].get("syarat", ""))).map(func(b: String) -> Array: return [b, World.bos[b]])

func _perahu(o: CanvasItem, p: Vector2, k: float) -> void:
	for s in [[1.35, K.INK], [1.0, K.GOLD]]:
		var pts := PackedVector2Array()
		for q in [Vector2(-9, 1), Vector2(9, 1), Vector2(5, 7), Vector2(-5, 7)]: pts.append(p + q * k * s[0])
		o.draw_colored_polygon(pts, s[1])
	o.draw_line(p + Vector2(0, 1) * k, p + Vector2(0, -9) * k, K.GOLD, 2.0)

## Kepala bertanduk.
func _boss(o: CanvasItem, p: Vector2, k: float, dead: bool) -> void:
	var col := K.MUTED if dead else K.CIN
	for s in [[1.35, K.INK], [1.0, col]]:
		var pts := PackedVector2Array()
		for q in [Vector2(-10, -11), Vector2(-4, -5), Vector2(4, -5), Vector2(10, -11), Vector2(8, 3), Vector2(0, 11), Vector2(-8, 3)]:
			pts.append(p + q * k * s[0])
		o.draw_colored_polygon(pts, s[1])
	if dead: o.draw_line(p + Vector2(-9, 9) * k, p + Vector2(9, -9) * k, K.INK, 3.0)
	else:
		o.draw_circle(p + Vector2(-3.4, -0.5) * k, 1.8 * k, K.PAPER)
		o.draw_circle(p + Vector2(3.4, -0.5) * k, 1.8 * k, K.PAPER)

func _arrow(o: CanvasItem, p: Vector2, a: float, r: float) -> void:
	for s in [[r + 4.0, K.INK], [r, Color.WHITE]]:
		var pts := PackedVector2Array()
		for q in [Vector2(1, 0), Vector2(-0.8, 0.75), Vector2(-0.35, 0), Vector2(-0.8, -0.75)]: pts.append(p + (q * s[0]).rotated(a))
		o.draw_colored_polygon(pts, s[1])

## Semua tanda bernama di peta besar: [nama, px dunia].
func marks() -> Array:
	var cand: Array = _bos().map(func(b: Array) -> Array: return [D.ENEMIES[b[0]].name, b[1]])
	if World.gerbang != Vector2.ZERO: cand.append(["Cloud Boat", World.gerbang])
	for n in World.npcs: cand.append([D.NPCS.get(n.id, {}).get("name", n.id), n.pos])
	for c in World.crystals: cand.append(["Spirit vein: meditasi lebih cepat di sini", c])
	for t in kisah: cand.append(["Tujuan kisah sampingan", t])
	if target is Vector2: cand.push_front(["Tujuan misi", target])
	return cand

## Sorot tanda terdekat dari titik kendali; "" bila tidak ada.
func name_at(q: Vector2) -> String:
	var best := ""
	var bd := 26.0
	for c in marks():
		var d := _at(c[1], true).distance_to(q)
		if d < bd: bd = d; best = c[0]; pick = c[1]
	return best

## Tanda untuk keterangan peta.
func glyph(o: CanvasItem, what: String, p: Vector2) -> void:
	match what:
		"arrow": _arrow(o, p, -PI * 0.5, 14.0)
		"star": _star(o, p, 14.0, K.GOLD)
		"boss": _boss(o, p, 1.3, false)
		"dead": _boss(o, p, 1.3, true)
		"qi": _diamond(o, p, 9.0, Color("7fe6ff"))
		"perahu": _perahu(o, p, 1.4)
		"kisah": _diamond(o, p, 9.0, Color("ff9fc4"))
		"teman": K.draw_hati(o, p - Vector2(10, 9), 3.0)
		"npc": o.draw_circle(p, 10, K.INK); o.draw_circle(p, 7.5, K.JADE)
