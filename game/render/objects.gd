extends Node2D
## Semua benda diam: pohon, batu, tanaman, tebing, dinding bumi, bangunan, rumput. Hanya petak yang terlihat
## yang punya canvas item (RenderingServer, dipakai ulang); y-sort menyatu dengan entitas lewat induk.
## Tiap benda punya bayangan (viewport siluet, dibaca shader tanah & air) dan, bila dekat air, pantulan.
const N := 256
const RIGID := 0
const LEAF := 1
const GRASS := 2
const GLINT := 3
const CRYSTAL := 4
const FLOAT := 6
const LAMP := 7
var _hembus := 0.0
var SIZE := { # ukuran frame; kolom = varian
	"tree_oak": Vector2i(48, 56), "tree_pine": Vector2i(40, 60), "tree_bamboo": Vector2i(32, 56), "tree_snowpine": Vector2i(40, 60),
	"tree_dead": Vector2i(40, 48), "tree_peach": Vector2i(48, 56), "rock": Vector2i(24, 20), "herb": Vector2i(16, 16),
	"lotus": Vector2i(16, 16), "flame": Vector2i(16, 16), "ore": Vector2i(20, 20), "lantern": Vector2i(16, 32),
	"crystal": Vector2i(24, 36), "tuft": Vector2i(12, 12), "reed": Vector2i(12, 18), "cliff": Vector2i(16, 32), "wall_earth": Vector2i(16, 28),
	"b_hall": Vector2i(144, 112), "b_house": Vector2i(80, 72), "b_pagoda": Vector2i(64, 128), "b_forge": Vector2i(72, 64),
	"b_cauldron": Vector2i(32, 36), "b_gate": Vector2i(80, 64), "b_perahu": Vector2i(96, 80),
}
# O -> [gambar, goyang px, jenis]
var _spec := {
	World.O.OAK: ["tree_oak", 1.6, LEAF], World.O.PINE: ["tree_pine", 1.4, LEAF], World.O.BAMBOO: ["tree_bamboo", 3.4, LEAF],
	World.O.SNOWPINE: ["tree_snowpine", 1.2, LEAF], World.O.DEADTREE: ["tree_dead", 0.6, RIGID], World.O.PEACH: ["tree_peach", 1.6, LEAF],
	World.O.ROCK: ["rock", 0.0, RIGID], World.O.HERB: ["herb", 1.2, GLINT], World.O.LOTUS: ["lotus", 0.0, FLOAT],
	World.O.FLAMEFLOWER: ["flame", 1.0, GLINT], World.O.ORE: ["ore", 0.0, GLINT], World.O.LANTERN: ["lantern", 0.0, LAMP], World.O.CRYSTAL: ["crystal", 0.0, CRYSTAL],
}
class Cell:
	var key := 0
	var items: Array[RID] = []   # utama
	var shades: Array[RID] = []
	var mirrors: Array[RID] = []
	var wall := false
	var cover := Rect2()         # kotak gambar pohon, untuk memudar
	var tree := RID()
	var base_y := 0.0
	var potong := []             # irisan bangunan gaya miring

var _atlas: ImageTexture
var _im: Image
var _src := {}                   # nama -> Array[Array[Rect2]] [baris][kolom]
var _cells := {}                 # idx -> Cell
var _rect := Rect2i()
var _scan := 0
var _pool: Array[RID] = []
var _pool_s: Array[RID] = []
var _pool_m: Array[RID] = []
var _all: Array[RID] = []
var _mat := ShaderMaterial.new()
var _mat_s := ShaderMaterial.new()
var _mat_m := ShaderMaterial.new()
var _vp_s: SubViewport
var _vp_m: SubViewport
var _root_s: Node2D
var _root_m: Node2D
var _bld: Array[Dictionary] = []
var _irisan := {}                # seni -> [[Rect2 dst, Rect2 sumber, titik layar]]
var _fade := {}                  # RID -> alfa
var _dirty: Array[Vector2i] = []
var _age := {}                   # idx dinding -> umur detik
var _blasts: Array[Vector4] = [] # x, y, jari-jari, sisa 0..1
@onready var _ter: Node2D = get_node("../../Terrain")

func _ready() -> void:
	y_sort_enabled = true
	process_priority = 1002
	SIZE.merge(GS.D.PETA[World.peta].get("gambar", {}))
	if World.miring:      # bangunan bersisi dua menggantikan yang tampak depan
		for n: String in ["rel_x", "rel_y"] + World.buildings.map(func(b: Dictionary) -> String: return b.art):
			var d: Array = _iso(n)
			if not d.is_empty(): SIZE.erase(n); SIZE["iso_" + n] = d[0]
	_build_atlas()
	_mat.shader = preload("res://render/object.gdshader")
	_mat_s.shader = preload("res://render/object_shadow.gdshader")
	_mat_m.shader = preload("res://render/object_reflect.gdshader")
	_vp_s = _viewport()
	_vp_m = _viewport()
	_root_s = _vp_s.get_child(0)
	_root_m = _vp_m.get_child(0)
	_root_m.y_sort_enabled = true
	_ter.put("shadow_tex", _vp_s.get_texture())
	_ter.put("refl_tex", _vp_m.get_texture())
	for b in World.buildings: _add_building(b)
	Bus.tile_changed.connect(func(t: Vector2i) -> void: _dirty.append(t))
	Bus.explosion.connect(func(p: Vector2, r: float, _e: String) -> void:
		if _blasts.size() < 6: _blasts.append(Vector4(p.x, p.y, r * 1.8 + 16.0, 1.0)))

func _viewport() -> SubViewport:
	var v := SubViewport.new()
	v.disable_3d = true
	v.transparent_bg = true
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	v.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	v.size = _ter.win_size
	v.add_child(Node2D.new())
	add_child(v)
	return v

func _exit_tree() -> void:
	for r in _all: RenderingServer.free_rid(r)
	_all.clear()

## Satu atlas untuk semua benda supaya ratusan benda jadi segelintir draw call. Jarak 4 px mencegah bocor.
func _build_atlas() -> void:
	var W := 1024
	var H := 2048 if World.miring else 1024
	var im := Image.create(W, H, false, Image.FORMAT_RGBA8)
	var names := SIZE.keys()
	names.sort_custom(func(a: String, b: String) -> bool: return SIZE[a].y > SIZE[b].y)
	var x := 4
	var y := 4
	var row_h := 0
	for n: String in names:
		var s: Vector2i = SIZE[n]
		var src := Art.tex(n, s).get_image()
		var rows := []
		if src == null: src = Image.create(s.x, s.y, false, Image.FORMAT_RGBA8)   # headless
		if src.is_compressed(): src.decompress()
		src.convert(Image.FORMAT_RGBA8)
		if World.miring and n == "tree_oak": src = _gugur(src)
		for r in maxi(1, src.get_height() / s.y):
			var cols := []
			for c in maxi(1, src.get_width() / s.x):
				if x + s.x + 4 > W:
					x = 4
					y += row_h + 4
					row_h = 0
				im.blit_rect(src, Rect2i(c * s.x, r * s.y, s.x, s.y), Vector2i(x, y))
				cols.append(Rect2(x, y, s.x, s.y))
				x += s.x + 4
				row_h = maxi(row_h, s.y)
			rows.append(cols)
		_src[n] = rows
	assert(y + row_h < H)
	_im = im
	_atlas = ImageTexture.create_from_image(im)

## Pohon ek berdaun jingga: kolom tambahan di kanan gambar aslinya, dipakai berkelompok (lihat _build).
func _gugur(a: Image) -> Image:
	var w := a.get_width()
	var b := Image.create(w * 2, a.get_height(), false, Image.FORMAT_RGBA8)
	b.blit_rect(a, Rect2i(0, 0, w, a.get_height()), Vector2i.ZERO)
	for y in a.get_height():
		for x in w:
			var c := a.get_pixel(x, y)
			if c.g > c.r and c.g > c.b: c = Color.from_hsv(lerpf(0.0, 0.13, clampf(c.v * 1.25, 0.0, 1.0)), minf(c.s * 1.35, 0.86), minf(c.v * 1.3, 1.0), c.a)
			b.set_pixel(w + x, y, c)
	return b

func _take(pool: Array[RID], parent: RID, mat: ShaderMaterial, pos: Vector2) -> RID:
	var r: RID
	if pool.is_empty():
		r = RenderingServer.canvas_item_create()
		RenderingServer.canvas_item_set_parent(r, parent)
		RenderingServer.canvas_item_set_material(r, mat.get_rid())
		RenderingServer.canvas_item_set_default_texture_filter(r, RenderingServer.CANVAS_ITEM_TEXTURE_FILTER_NEAREST)
		_all.append(r)
	else:
		r = pool.pop_back()
		RenderingServer.canvas_item_set_visible(r, true)
	RenderingServer.canvas_item_set_transform(r, World.tegak(pos))
	return r

func _give(pool: Array[RID], r: RID) -> void:
	RenderingServer.canvas_item_clear(r)
	RenderingServer.canvas_item_set_visible(r, false)
	pool.append(r)

func _h(i: int, k: int) -> int: return absi(hash(i * 31 + k * 7919 + World.seed_value))

## Gambar satu benda; kaki di pos. Kembalikan RID utamanya.
func _put(c: Cell, art: String, vari: int, pos: Vector2, amp: float, kind: int, tone := 0, shade := true, mirror := false) -> RID:
	var cols: Array = _src[art][0]
	var s: Rect2 = cols[vari % cols.size()]
	var dst := Rect2(-floorf(s.size.x / 2.0), -s.size.y, s.size.x, s.size.y)
	var col := Color(amp / 8.0, kind / 16.0, tone / 255.0)
	var r := _take(_pool, get_canvas_item(), _mat, pos)
	RenderingServer.canvas_item_add_texture_rect_region(r, dst, _atlas.get_rid(), s, col)
	c.items.append(r)
	if shade:
		var q := _take(_pool_s, _root_s.get_canvas_item(), _mat_s, pos)
		RenderingServer.canvas_item_add_texture_rect_region(q, dst, _atlas.get_rid(), s, col)
		c.shades.append(q)
	if mirror:
		var q := _take(_pool_m, _root_m.get_canvas_item(), _mat_m, pos)
		RenderingServer.canvas_item_add_texture_rect_region(q, dst, _atlas.get_rid(), s, col)
		c.mirrors.append(q)
	return r

func _key(i: int) -> int:
	return World.obj[i] | World.ground[i] << 5 | int(World.wall[i] > 0.0) << 10 | int(World.burn[i] > 0.0) << 11 | int(World.water[i] > 0.1) << 12 | World.solid[i] << 13 | World.cliff[i] << 14

func _near_water(i: int) -> bool:
	for k in 4:
		if World.water[mini(i + N * k, N * N - 1)] > 0.1: return true
	return false

func _build(i: int) -> void:
	var c := Cell.new()
	c.key = _key(i)
	_cells[i] = c
	var tx := i % N
	var ty := i / N
	var pos := Vector2(tx * 16 + 8, ty * 16 + 12)
	var burning: bool = World.burn[i] > 0.0
	if World.cliff[i]:
		_cliff(c, i, tx, ty)
		return
	if World.wall[i] > 0.0:
		c.wall = true
		c.base_y = ty * 16 + 16
		c.items.append(_take(_pool, get_canvas_item(), _mat, Vector2(tx * 16 + 8, ty * 16 + 16)))
		c.shades.append(_take(_pool_s, _root_s.get_canvas_item(), _mat_s, Vector2(tx * 16 + 8, ty * 16 + 16)))
		_draw_wall(i, c, 0.0)
		return
	var o: int = World.obj[i]
	if o != World.O.NONE and _spec.has(o):
		var sp: Array = _spec[o]
		var tree: bool = o in World.TREES
		if tree: pos.x += _h(i, 1) % 5 - 2
		var ragam := _h(i, 2)
		if World.miring and o == World.O.OAK:
			var n: int = _src.tree_oak[0].size() / 2
			ragam = ragam % n + (n if sin(tx * 0.13 + World.seed_value % 97) + sin(ty * 0.17 + tx * 0.05) + (_h(i, 6) % 10) * 0.04 > 0.95 else 0)
		var r := _put(c, sp[0], ragam, pos, sp[1], sp[2], _tone(i), o != World.O.LOTUS, _near_water(i) and o != World.O.LOTUS)
		if tree:
			var s: Vector2i = SIZE[sp[0]]
			c.tree = r
			var q := World.layar(pos)
			c.base_y = q.y
			c.cover = Rect2(q.x - s.x * 0.5 + 5, q.y - s.y + 4, s.x - 10, s.y - 12)
	if World.solid[i] or burning or o == World.O.ROCK: return
	var g: int = World.ground[i]
	if World.miring and g == World.G.BRIDGE and World.water[i] > 0.1: _rel(c, i, tx, ty)
	if World.water[i] > 0.1:
		if World.water[i] < 0.6 and o == World.O.NONE and _h(i, 3) % 100 < 38 and _lush(i):
			for k in 1 + _h(i, 4) % 3:
				_put(c, "reed", _h(i, 10 + k), Vector2(tx * 16 + 2 + _h(i, 20 + k) % 13, ty * 16 + 4 + _h(i, 30 + k) % 12), 2.4, GRASS, _tone(i), false, true)
		return
	var n := 0
	var roll := _h(i, 5) % 100
	if g == World.G.GRASS: n = 3 if roll < 14 else (2 if roll < 34 else (1 if roll < 58 else 0))
	elif g == World.G.FOREST: n = 2 if roll < 22 else (1 if roll < 50 else 0)
	elif g == World.G.BAMBOO: n = 1 if roll < 34 else 0
	for k in n:
		_put(c, "tuft", _h(i, 40 + k), Vector2(tx * 16 + 2 + _h(i, 50 + k) % 13, ty * 16 + 3 + _h(i, 60 + k) % 13), 2.2, GRASS, 0, false)

## Pagar merah di tepi jembatan yang menghadap air.
func _rel(c: Cell, i: int, tx: int, ty: int) -> void:
	for a: Array in [["rel_x", -N, Vector2(8, 1)], ["rel_x", N, Vector2(8, 15)], ["rel_y", -1, Vector2(1, 16)], ["rel_y", 1, Vector2(15, 16)]]:
		var j: int = i + a[1]
		if j < 0 or j >= N * N or World.ground[j] == World.G.BRIDGE or World.water[j] <= 0.1: continue
		var d := _iso(a[0])
		var at: Vector2 = Vector2(tx * 16, ty * 16) + a[2]
		var r := _take(_pool, get_canvas_item(), _mat, at)
		RenderingServer.canvas_item_add_texture_rect_region(r, Rect2(-d[1], d[0]), _atlas.get_rid(), _src["iso_" + a[0]][0][0], Color(0, RIGID, 0))
		c.items.append(r)

func _lush(i: int) -> bool:
	for k in [i - 1, i + 1, i - N, i + N]:
		if k >= 0 and k < N * N and World.water[k] <= 0.1 and World.ground[k] in [World.G.GRASS, World.G.FOREST, World.G.BAMBOO]: return true
	return false

## Tebing digambar shader tanah sebagai kontur menyambung. Di sini hanya pantulannya, dan batu untuk petak yang tak punya kontur.
func _cliff(c: Cell, i: int, tx: int, ty: int) -> void:
	if not _ter.cliff_drawn[i]:
		_put(c, "rock", _h(i, 2), Vector2(tx * 16 + 8, ty * 16 + 15), 0.0, RIGID, _tone(i))
	elif World.height[i + N] < World.height[i] - 0.8 and _near_water(i):
		var g: int = World.ground[i]
		var s: Rect2 = _src["cliff"][1 if g == World.G.SNOW else (2 if g in [World.G.ASH, World.G.LAVA, World.G.BURNT] else 0)][tx % 8]
		var r := _take(_pool_m, _root_m.get_canvas_item(), _mat_m, Vector2(tx * 16 + 8, ty * 16 + 21))
		c.mirrors.append(r)
		RenderingServer.canvas_item_add_texture_rect_region(r, Rect2(-8, -24, 16, 24), _atlas.get_rid(), Rect2(s.position, Vector2(16, 24)), Color(0, 0, 0))

## Parameter tampilan benda: 1 terbakar, 2 selalu bersalju (bioma salju), 3 berjelaga (tanah vulkanik).
func _tone(i: int) -> int:
	if World.burn[i] > 0.0: return 1
	for st: int in [0, 3, -3, 3 * N, -3 * N]:   # batu polos ikut bioma di sekitarnya
		var g: int = World.ground[clampi(i + st, 0, N * N - 1)]
		if g == World.G.SNOW: return 2
		if (g == World.G.ASH or g == World.G.LAVA) and World.peta == "embun": return 3      # jelaga; di peta lain ASH bukan abu
		if g != World.G.STONE: return 0
	return 0

## Dinding bumi muncul dari tanah lalu amblas menjelang habis.
func _draw_wall(i: int, c: Cell, dt: float) -> void:
	_age[i] = float(_age.get(i, 0.0)) + dt
	var k := clampf(minf(_age[i] / 0.18, World.wall[i] / 0.35), 0.0, 1.0)
	var s: Rect2 = _src["wall_earth"][0][0]
	var h := ceilf(s.size.y * k)
	for r: RID in [c.items[0], c.shades[0]]:
		RenderingServer.canvas_item_clear(r)
		RenderingServer.canvas_item_add_texture_rect_region(r, Rect2(-8, -h, 16, h), _atlas.get_rid(), Rect2(s.position, Vector2(16, h)), Color(0, 0, 0))

func _drop(i: int) -> void:
	var c: Cell = _cells[i]
	if c.tree.is_valid() and _fade.has(c.tree):
		RenderingServer.canvas_item_set_modulate(c.tree, Color.WHITE)
		_fade.erase(c.tree)
	for r in c.items: _give(_pool, r)
	for r in c.shades: _give(_pool_s, r)
	for r in c.mirrors: _give(_pool_m, r)
	_cells.erase(i)

func _refresh(i: int) -> void:
	if not _cells.has(i) or _cells[i].key == _key(i): return
	if World.wall[i] <= 0.0: _age.erase(i)
	_drop(i)
	_build(i)

## [ukuran, titik tapak di gambar, tapak px, lampu] gaya miring; kosong bila benda ini cukup memakai gambar tegaknya.
static func _iso(n: String) -> Array:
	var B: Dictionary = preload("res://logic/iso.gd").B
	return B.get(n + "_" + Art.tema, B.get(n, []))

const IRIS := 8
## Bangunan panjang tidak bisa diurutkan dengan satu titik. Ia dipotong per kolom layar, tiap potong berpijak di tepi depannya sendiri.
func _iris(art: String) -> Array:
	if _irisan.has(art): return _irisan[art]
	var d := _iso(art)
	var s: Rect2 = _src["iso_" + art][0][0]
	var im := _im
	var w: float = d[2].x * 0.5
	var t: float = d[2].y
	var out := []
	var x := 0
	while x < int(s.size.x):
		var l := mini(IRIS, int(s.size.x) - x)
		var pakai := im.get_region(Rect2i(int(s.position.x) + x, int(s.position.y), l, int(s.size.y))).get_used_rect()
		if pakai.has_area():
			var q := clampf(x + l * 0.5 - d[1].x, -w, w + t)
			var depan := q * 0.5 if q <= w else w - q * 0.5
			var tebal := maxf(0.0, depan - (-w - q * 0.5 if q < t - w else q * 0.5 - t))
			var kaki := Vector2(x + l * 0.5 - d[1].x, depan - minf(6.0, tebal * 0.5)).floor()
			out.append([Rect2(Vector2(x, pakai.position.y) - d[1] - kaki, Vector2(l, pakai.size.y)), Rect2(s.position + Vector2(x, pakai.position.y), Vector2(l, pakai.size.y)), kaki])
		x += IRIS
	_irisan[art] = out
	return out

func _add_miring(b: Dictionary) -> void:
	var p: Vector2 = b.pos.floor()
	var c := Cell.new()
	c.potong = _iris(b.art)
	for q: Array in c.potong:
		var at := p + World.naik(q[2])
		c.items.append(_take(_pool, get_canvas_item(), _mat, at))
		c.shades.append(_take(_pool_s, _root_s.get_canvas_item(), _mat_s, at))
		c.mirrors.append(_take(_pool_m, _root_m.get_canvas_item(), _mat_m, at))
		for r: RID in [c.items[-1], c.mirrors[-1]]:
			RenderingServer.canvas_item_add_texture_rect_region(r, q[0], _atlas.get_rid(), q[1], Color(0, RIGID, 0))
		# bayangan dilebarkan ke tetangganya: potongan yang direbahkan dari pijakan berbeda meninggalkan celah
		var luas: Rect2 = q[1].grow_individual(8, 0, 8, 0).intersection(_src["iso_" + b.art][0][0])
		RenderingServer.canvas_item_add_texture_rect_region(c.shades[-1], Rect2(q[0].position + luas.position - q[1].position, luas.size), _atlas.get_rid(), luas, Color(0, RIGID, 0))
	_bld.append({"cell": c, "pos": World.layar(p), "box": Rect2(p, Vector2.ZERO).grow(300.0), "on": true})

func _add_building(b: Dictionary) -> void:
	if World.miring and not _iso(b.art).is_empty():
		_add_miring(b)
		return
	if not _src.has(b.art):
		push_warning("bangunan tak dikenal: " + str(b.art))
		return
	var s: Vector2i = SIZE[b.art]
	var p: Vector2 = b.pos.floor()
	var c := Cell.new()
	c.tree = _put(c, b.art, 0, p, 0.0, RIGID, 0, true, true)
	var q := World.layar(p)
	c.base_y = q.y
	c.cover = Rect2(q.x - s.x * 0.5 + 6, q.y - s.y + 6, s.x - 12, s.y - 16)
	_bld.append({"cell": c, "box": Rect2(p.x - s.x, p.y - s.y - 8, s.x * 2, s.y * 2.2), "on": true})

func _process(dt: float) -> void:
	var o: Vector2 = _ter.win_origin
	var ws: Vector2i = _ter.win_size
	for v: SubViewport in [_vp_s, _vp_m]:
		if v.size != ws: v.size = ws
		v.canvas_transform = Transform2D(0.0, -o)
	_stream(o, ws)
	for t in _dirty: _refresh(t.y * N + t.x)
	_dirty.clear()
	# sapuan bergilir: perubahan tanpa sinyal tetap tertangkap dalam +-0,2 dtk
	for k in 2:
		_scan = (_scan + 1) % maxi(1, _rect.size.y)
		var y := _rect.position.y + _scan
		for x in range(_rect.position.x, _rect.end.x): _refresh(y * N + x)
	for i: int in _age.keys():
		if World.wall[i] <= 0.0: _age.erase(i); _refresh(i)
		elif _cells.has(i) and _cells[i].wall and (_age[i] < 0.25 or World.wall[i] < 0.4): _draw_wall(i, _cells[i], dt)
	var view := Rect2(o, ws)
	for b in _bld:
		var on: bool = view.intersects(b.box)
		if on != b.on:
			b.on = on
			var c: Cell = b.cell
			for r: RID in c.items + c.shades + c.mirrors: RenderingServer.canvas_item_set_visible(r, on)
	_fades(dt)
	_uniforms(dt, view)

func _stream(o: Vector2, ws: Vector2i) -> void:
	var a := Vector2i((o / 16.0).floor()) - Vector2i(2, 4)
	var e := Vector2i(((o + Vector2(ws)) / 16.0).ceil()) + Vector2i(2, 5)
	var r := Rect2i(a, e - a).intersection(Rect2i(0, 0, N, N))
	if r == _rect: return
	for i: int in _cells.keys():
		if not r.has_point(Vector2i(i % N, i / N)): _drop(i)
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			var i := y * N + x
			if not _cells.has(i): _build(i)
	_rect = r

## Pohon/bangunan di depan pemain dan bos memudar supaya keduanya tetap terlihat.
func _fades(dt: float) -> void:
	var want := {}
	var pl: Node2D = get_tree().get_first_node_in_group("player")
	if pl: _covering(pl.global_position, Vector2(6, 24), want)
	for e in get_tree().get_nodes_in_group("enemies"):
		if e.get("is_boss") == true and Rect2(_ter.win_origin, _ter.win_size).has_point(e.global_position): _covering(e.global_position, Vector2(20, 38), want)
	for r in want:
		if not _fade.has(r): _fade[r] = 1.0
	for r: RID in _fade.keys():
		var a := move_toward(_fade[r], 0.38 if want.has(r) else 1.0, dt * 4.0)
		_fade[r] = a
		RenderingServer.canvas_item_set_modulate(r, Color(1, 1, 1, a))
		if a >= 1.0 and not want.has(r): _fade.erase(r)

## Kumpulkan pohon/bangunan yang menutupi tubuh (setengah lebar, tinggi) berkaki di p.
func _covering(p: Vector2, half: Vector2, want: Dictionary) -> void:
	var l := World.layar(p)      # tutup-menutupi terjadi di layar
	var body := Rect2(l.x - half.x, l.y - half.y, half.x * 2.0, half.y - 2.0)
	var t := World.tile(p)
	var rx := 2 + int(half.x) / 16
	for y in range(maxi(t.y - rx, 0) if World.miring else t.y, mini(t.y + 5, N)):
		for x in range(maxi(t.x - rx, 0), mini(t.x + (5 if World.miring else rx + 1), N)):
			var c: Cell = _cells.get(y * N + x)
			if c and c.tree.is_valid() and c.base_y > l.y and c.cover.intersects(body): want[c.tree] = true
	for b in _bld:
		if not b.on: continue
		if not b.cell.potong.is_empty():
			for q: Array in b.cell.potong:
				var kaki: Vector2 = b.pos + q[2]
				if kaki.y > l.y and Rect2(kaki + q[0].position, q[0].size).intersects(body):
					for r in b.cell.items: want[r] = true
					break
		elif b.cell.base_y > l.y and b.cell.cover.intersects(body): want[b.cell.tree] = true

## Gaya 2,5D: siluet bingkai yang sedang tampil, direbahkan shader yang sama dengan bayangan pohon.
var _makhluk: Array[RID] = []
func _bayangan(view: Rect2) -> void:
	var n := 0
	for g in ["player", "enemies", "bayang", "pendamping"]:
		for e: Node in get_tree().get_nodes_in_group(g):
			var b: Variant = e.get("bayang")
			if not b is Array or b.is_empty() or not e.visible or not view.grow(40.0).has_point(e.position): continue
			if n >= _makhluk.size(): _makhluk.append(_take(_pool_s, _root_s.get_canvas_item(), _mat_s, e.position))
			var r := _makhluk[n]
			n += 1
			var s: Vector2 = b[1].size
			RenderingServer.canvas_item_clear(r)
			RenderingServer.canvas_item_set_visible(r, true)
			RenderingServer.canvas_item_set_transform(r, World.tegak(e.position.round()))
			RenderingServer.canvas_item_add_texture_rect_region(r, Rect2(-s.x * 0.5, -s.y - b[3], s.x * (-1.0 if b[2] else 1.0), s.y), b[0].get_rid(), b[1], Color(0, 0, 0))
	for i in range(n, _makhluk.size()): RenderingServer.canvas_item_set_visible(_makhluk[i], false)

func _uniforms(dt: float, view: Rect2) -> void:
	if World.miring:
		_bayangan(view)
		var l: Node = get_tree().get_first_node_in_group("lighting")
		if l:
			_mat.set_shader_parameter("lampu_p", l._lp)
			_mat.set_shader_parameter("lampu_c", l._lc)
			_mat.set_shader_parameter("n_lp", mini(l._n, 24))
			_mat.set_shader_parameter("relief", l.daylight() * (1.0 - 0.7 * maxf(World.cloud, World.rain)))
			_mat.set_shader_parameter("senja", clampf(1.0 - absf(World.tod - 0.27) / 0.08, 0.0, 1.0) + clampf(1.0 - absf(World.tod - 0.74) / 0.08, 0.0, 1.0))
	var push: Array[Vector4] = []
	for n: Node2D in get_tree().get_nodes_in_group("player") + get_tree().get_nodes_in_group("enemies"):
		if push.size() >= 14: break
		if n.get("flying") == true or not view.has_point(n.global_position): continue
		var r: Variant = n.get("radius")
		push.append(Vector4(n.global_position.x, n.global_position.y, (float(r) if r != null else 6.0) + 9.0, 7.0))
	for k in range(_blasts.size() - 1, -1, -1):
		var b := _blasts[k]
		b.w -= dt * 1.8
		if b.w <= 0.0: _blasts.remove_at(k)
		else:
			_blasts[k] = b
			push.append(Vector4(b.x, b.y, b.z, 12.0 * b.w * cos((1.0 - b.w) * 14.0)))
	var n_push := push.size()
	push.resize(20)
	var arr := PackedVector4Array(push)
	_hembus = fmod(_hembus + World.wind.length() * dt, TAU * 100.0)      # kelipatan yang pas untuk 0,03 dan 0,05
	for m: ShaderMaterial in [_mat, _mat_s, _mat_m]:
		m.set_shader_parameter("t", _ter.time)
		m.set_shader_parameter("wind", World.wind)
		m.set_shader_parameter("hembus", _hembus)
		m.set_shader_parameter("push", arr)
		m.set_shader_parameter("n_push", n_push)
	_mat_s.set_shader_parameter("sun", _ter.sun_dir())
	_mat.set_shader_parameter("snow", _ter.snow)
	_mat.set_shader_parameter("wet", _ter.wet)
	_mat.set_shader_parameter("night", 1.0 if World.is_night() else 0.0)
