extends Node2D
## Partikel berfisika, daun, kunang-kunang, busur listrik di air, api di tile terbakar, angka damage, guncangan kamera.
## Ledakan, petir, dan efek jurus digambar render/vfx.
## Posisi partikel: p = titik di tanah, z = tinggi (px). Pantul, arus, dan angin dihitung di bidang tanah.
## Grup "fx": burst() dan bolt() boleh dipakai modul lain.
const MAXP := 480
const GRAV := 330.0
const FLIES := 22
enum K { SPARK, EMBER, MOTE, SMOKE, DEBRIS, DROP, LEAF }
const COL := {
	"phys": [Color(1, 0.98, 0.9), Color(1, 0.85, 0.55)], "api": [Color(1, 0.9, 0.45), Color(1, 0.42, 0.1)],
	"es": [Color(0.9, 1, 1), Color(0.35, 0.75, 1)], "petir": [Color(1, 1, 1), Color(0.65, 0.6, 1)],
	"angin": [Color(0.9, 1, 0.95), Color(0.45, 0.9, 0.7)], "tanah": [Color(0.8, 0.62, 0.4), Color(0.48, 0.34, 0.24)],
	"water": [Color(0.9, 0.97, 1), Color(0.35, 0.65, 0.95)], "air": [Color(0.9, 0.97, 1), Color(0.35, 0.65, 0.95)],
}
const POPUP := {
	"phys": Color(1, 1, 1), "api": Color(1, 0.68, 0.25), "es": Color(0.55, 0.9, 1), "petir": Color(0.85, 0.78, 1),
	"angin": Color(0.6, 1, 0.75), "tanah": Color(0.95, 0.78, 0.5), "water": Color(0.5, 0.8, 1), "air": Color(0.5, 0.8, 1),
}
const GLYPHS := "0123456789+-,rbjtMT"
const FONT := [ # 3x5, tiap baris 3 bit
	[7,5,5,5,7], [2,6,2,2,7], [7,1,7,4,7], [7,1,3,1,7], [5,5,7,1,1], [7,4,7,1,7], [7,4,7,5,7], [7,1,1,2,2], [7,5,7,5,7], [7,5,7,1,7],
	[0,2,7,2,0], [0,0,7,0,0], [0,0,0,2,4], [0,5,6,4,4], [4,4,7,5,7], [1,0,1,5,7], [2,7,2,2,3], [5,7,7,5,5], [7,2,2,2,2]]

class P:
	var k: int
	var p: Vector2
	var z: float
	var v: Vector2
	var vz: float
	var t := 0.0
	var life: float
	var col: Color
	var s := 1.0        # ukuran px / skala
	var f := 0          # varian
	var rest := false   # tergeletak / mengapung
class Fly:
	var p: Vector2
	var v := Vector2.ZERO
	var ph := randf() * 40.0
	var a := 0.0
	var ok := false

var fire_cells := {}          # Vector2i(2x2 tile) -> Vector3(jumlah x, jumlah y, n) untuk Lighting
var flies: Array[Fly] = []
var _ps: Array[P] = []
var _bolts: Array[Dictionary] = []
var _zaps: Array[Dictionary] = []
var _pops: Array[Dictionary] = []
var _fires: Array[Vector3] = [] # x, y kaki, sisa detik
var _rows: Array[Node2D] = []
var _row_fires: Array[Array] = []
var _view := Rect2()
var _glow := Node2D.new()
var _top := Node2D.new()
var _font: Texture2D
var _leaf_tex: Texture2D
var _t := 0.0
var _scan := 0.0
var _zap_tick := 0.0
var _leaf_acc := 0.0
var _shake := 0.0
var _cam_set := Vector2.ZERO
var _cam_off := Vector2.ZERO

func _ready() -> void:
	add_to_group("fx")
	z_index = 20
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	add.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_glow.material = add
	for n: Node2D in [_glow, _top]:
		n.z_as_relative = false
		n.z_index = 110 if n == _glow else 120 # di atas Lighting: menyala sendiri
		add_child(n)
	_glow.draw.connect(_paint_glow)
	_top.draw.connect(_paint_top)
	transform = World.tegak(Vector2.ZERO)      # menggambar di ruang layar: titik dunia lewat World.layar()
	_font = _make_font()
	_leaf_tex = _gray(Art.tex("leaf", Vector2i(24, 6)))
	for i in FLIES: flies.append(Fly.new())
	Bus.splash.connect(_on_splash)
	Bus.shake.connect(func(a: float): _shake = minf(maxf(_shake, a), 9.0))
	Bus.damage_popup.connect(_on_popup)
	# Baris api ikut y-sort supaya pemain bisa berdiri di depan maupun di belakangnya.
	var ents := get_node_or_null("../Entities")
	for i in 24 if not World.miring else 48:
		var r := Node2D.new()
		r.draw.connect(_paint_fire_row.bind(i))
		_rows.append(r)
		_row_fires.append([])
		(ents if ents else self).add_child(r)

# ---------- API ----------
func spawn(k: int, p: Vector2, z: float, v: Vector2, vz: float, life: float, col: Color, s := 1.0, f := 0) -> void:
	if _ps.size() >= MAXP or not _view.grow(140).has_point(p): return
	var q := P.new()
	q.k = k; q.p = p; q.z = z; q.v = v; q.vz = vz; q.life = life; q.col = col; q.s = s; q.f = f
	_ps.append(q)

func burst(p: Vector2, element: String, n := 10, speed := 70.0) -> void:
	var c: Array = COL.get(element, COL.phys)
	for i in n:
		var d := Vector2.from_angle(randf() * TAU) * randf_range(0.3, 1.0) * speed
		d.y *= 0.7
		var col: Color = c[0].lerp(c[1], randf())
		match element:
			"tanah": spawn(K.DEBRIS, p, 3, d * 0.8, randf_range(60, 150), randf_range(0.8, 1.6), col, float(randi_range(1, 3)))
			"es": spawn(K.DEBRIS, p, 5, d, randf_range(50, 130), randf_range(0.6, 1.2), col, float(randi_range(1, 2)))
			"water", "air": spawn(K.DROP, p, 2, d * 0.6, randf_range(60, 140), 1.5, col, float(randi_range(1, 2)))
			"angin": spawn(K.MOTE, p, randf_range(2, 14), d.rotated(0.9) * 1.6, randf_range(0, 15), randf_range(0.3, 0.6), col)
			_: spawn(K.SPARK, p, 6, d, randf_range(20, 120), randf_range(0.3, 0.8), col)

func bolt(from: Vector2, to: Vector2, sec := 0.3, col := Color(0.62, 0.6, 1.0)) -> void:
	if _bolts.size() < 24: _bolts.append({a = from, b = to, t = sec, m = sec, c = col, tick = 0.0, main = PackedVector2Array()})

# ---------- Peristiwa ----------
func _light(p: Vector2, r: float, c: Color, e: float, sec: float) -> void:
	var l := get_tree().get_first_node_in_group("lighting")
	if l: l.add_light(p, r, c, e, sec)

func _on_splash(p: Vector2, strength: float) -> void:
	if strength < 0.1 or not _view.grow(20).has_point(p): return
	for i in mini(int(2 + strength * 14.0), 16):
		var d := _disc(14.0 + 34.0 * strength)
		spawn(K.DROP, p + d * 0.1, 1, d, randf_range(35, 60 + 110 * strength), 1.6, COL.water[0].lerp(COL.water[1], randf() * 0.8), 2.0 if randf() < strength * 0.4 else 1.0)

func _on_popup(p: Vector2, amount: int, el: String, on_player: bool) -> void:
	var n := absi(amount)
	var tanda := "+" if amount < 0 else "-" if on_player else ""
	var col: Color = Color(0.5, 1, 0.55) if amount < 0 else Color(1, 0.36, 0.33) if on_player else POPUP.get(el, Color.WHITE)
	var teks := func(x: int) -> String: return tanda + preload("res://ui/kit.gd").num(x).replace(" ", "")      # huruf yang dipakainya ada di GLYPHS
	var o := World.layar(p)
	for q in _pops:      # jurus yang mengenai banyak sasaran berdekatan: satu angka jumlahnya, bukan tumpukan yang tidak terbaca
		if q.t < 0.2 and q.c == col and q.o.distance_squared_to(o) < 900.0:
			q.n += n
			q.s = teks.call(q.n)
			return
	if _pops.size() >= 40: _pops.pop_front()
	var at := o + Vector2(randf_range(-4, 4), -20)
	var y := at.y
	for i in range(_pops.size() - 1, -1, -1):      # angka lama di tempat yang sama naik sebaris
		var q := _pops[i]
		if absf(q.p.x - at.x) < 22.0 and absf(q.p.y - y) < 8.0: q.p.y = y - 8.0; y = q.p.y
	_pops.append({p = at, v = Vector2(randf_range(-22, 22), -72), t = 0.0, s = teks.call(n), c = col, n = n, o = o})

func _disc(r: float) -> Vector2:
	var d := Vector2.from_angle(randf() * TAU) * sqrt(randf()) * r
	return Vector2(d.x, d.y * 0.75)

func _leaf(p: Vector2, z: float, v: Vector2, vz: float, col := Color(0.55, 0.78, 0.32)) -> void:
	spawn(K.LEAF, p, z, v, vz, randf_range(6, 11), col, 1.0, randi() % 4)

# ---------- Pembaruan ----------
func _process(dt: float) -> void:
	if not World.ready_data(): return
	_t += dt
	_view = get_canvas_transform().affine_inverse() * get_viewport_rect()
	_scan -= dt
	if _scan <= 0.0:
		_scan = 0.09
		_scan_fire()
	_ambient_leaves(dt)
	_update_particles(dt)
	_update_flies(dt)
	_update_lists(dt)
	_apply_shake(dt)
	queue_redraw()
	_glow.queue_redraw()
	_top.queue_redraw()

func _scan_fire() -> void:
	var burn := World.burn
	var a := World.tile(_view.position - Vector2(16, 0))
	var b := World.tile(_view.end + Vector2(16, 40))
	_fires.clear()
	fire_cells.clear()
	for y in range(a.y, b.y + 1):
		var row: Array = _row_fires[y - a.y] if y - a.y < _rows.size() else []
		var had := not row.is_empty()
		row.clear()
		for x in range(a.x, b.x + 1):
			var left := burn[y * World.N + x]
			if left <= 0.0: continue
			var foot := Vector2(x * 16 + 8, y * 16 + 14)
			_fires.append(Vector3(foot.x, foot.y, left))
			row.append(Vector4(foot.x, foot.y, left, 1.0 if World.obj[y * World.N + x] in World.TREES else 0.0))
			var key := Vector2i(x >> 1, y >> 1)
			fire_cells[key] = fire_cells.get(key, Vector3.ZERO) + Vector3(foot.x, foot.y - 6.0, 1)
		if y - a.y < _rows.size() and (had or row.size()):
			_rows[y - a.y].transform = World.tegak(Vector2(0, y * 16 + 14))
			_rows[y - a.y].queue_redraw()
	for i in mini(_fires.size(), 7): # bara & asap dari tile acak yang menyala
		var f: Vector3 = _fires[randi() % _fires.size()]
		var p := Vector2(f.x, f.y) + _disc(7)
		if randf() < 0.45: spawn(K.EMBER, p, randf_range(4, 16), _disc(12), randf_range(22, 55), randf_range(0.8, 2.2), COL.api[randi() % 2])
		elif randf() < 0.55: spawn(K.SMOKE, p, randf_range(12, 22), _disc(6), randf_range(16, 30), randf_range(1.2, 2.4), Color(0.26, 0.24, 0.27, 0.55))

func _paint_fire_row(i: int) -> void:
	var row: Node2D = _rows[i]
	var tex := Art.tex("flame_loop", Vector2i(96, 24))
	var kaki := World.layar(row.position)
	for f: Vector4 in _row_fires[i]:
		var at := World.layar(Vector2(f.x, f.y)) - kaki
		var h := absi(hash(Vector2i(int(f.x), int(f.y)))) >> 3
		var fr := (int(_t * 11.0) + h) % 6
		var weak := clampf(f.z / 1.5, 0.35, 1.0)
		var lean := clampf(World.wind.x * 0.06, -5.0, 5.0)
		var size := Vector2(16, roundf(24.0 * weak))
		if f.w > 0.0: # pohon terbakar: api naik ke tajuk
			for j in 2: row.draw_texture_rect_region(tex, Rect2(Vector2(at.x - 8 + [-7, 6][j], at.y - 24 - [14, 24][j]), Vector2(16, 24)), Rect2(((fr + j * 2) % 6) * 16, 0, 16, 24))
		row.draw_set_transform_matrix(Transform2D(Vector2(1, 0), Vector2(-lean / 24.0, 1), Vector2(at.x + h % 9 - 4, at.y + (h >> 4) % 7 - 4)))
		row.draw_texture_rect_region(tex, Rect2(Vector2(-8, -size.y), size), Rect2(fr * 16, 0, 16, 24))
		row.draw_texture_rect_region(tex, Rect2(Vector2(1 - (h >> 7) % 13, -size.y * 0.5 + 2), (size * 0.6).round()), Rect2(((fr + 3) % 6) * 16, 0, 16, 24))
		row.draw_set_transform_matrix(Transform2D.IDENTITY)

func _ambient_leaves(dt: float) -> void:
	_leaf_acc += dt * (4.0 + World.wind.length() * 0.16)
	while _leaf_acc >= 1.0:
		_leaf_acc -= 1.0
		var area := _view.grow(40)
		var t := World.tile(area.position + Vector2(randf(), randf()) * area.size)
		var o := World.obj[t.y * World.N + t.x]
		var col: Color
		match o:
			World.O.OAK: col = [Color(0.48, 0.70, 0.28), Color(0.70, 0.74, 0.30), Color(0.86, 0.60, 0.25)][randi() % 3]
			World.O.PEACH: col = Color(1.0, 0.72, 0.80) if randf() < 0.7 else Color(1, 0.88, 0.92)
			World.O.BAMBOO: col = Color(0.62, 0.80, 0.36)
			_: continue
		for i in 3 if o == World.O.PEACH else 1: _leaf(World.center(t) + _disc(16), randf_range(18, 42), World.wind * 0.5, 0, col)

func _update_particles(dt: float) -> void:
	var wind := World.wind_at(_view.get_center())
	for i in range(_ps.size() - 1, -1, -1):
		var q := _ps[i]
		q.t += dt
		if q.t >= q.life:
			_ps[i] = _ps[_ps.size() - 1]
			_ps.pop_back()
			continue
		match q.k:
			K.SPARK, K.DEBRIS, K.DROP:
				if q.rest: continue
				q.vz -= GRAV * dt
				q.v += (wind * 0.4 - q.v * 0.6) * dt
				q.p += q.v * dt
				q.z += q.vz * dt
				if q.z <= 0.0 and q.vz < 0.0: _land(q)
			K.EMBER:
				q.v = q.v.lerp(wind * 1.1 + Vector2(sin(_t * 6.0 + i) * 16.0, 0), 1.8 * dt)
				q.p += q.v * dt
				q.z += q.vz * dt
				if World.rain > 0.3: q.t += dt * 1.5
			K.SMOKE:
				q.v = q.v.lerp(wind * minf(0.3 + q.z * 0.02, 1.0), 2.2 * dt)
				q.p += q.v * dt
				q.z += q.vz * dt
			K.MOTE:
				q.v = q.v.rotated(3.5 * dt) * (1.0 - 1.5 * dt)
				q.p += q.v * dt
				q.z += q.vz * dt
			K.LEAF: _fly_leaf(q, dt)

func _land(q: P) -> void:
	q.z = 0.0
	if World.depth_at(q.p) > World.SHALLOW:
		if q.k == K.DEBRIS and q.s >= 2.0: Bus.splash.emit(q.p, 0.12)
		q.t = q.life
		return
	if q.k == K.DROP:
		q.rest = true # bercak basah sebentar
		q.life = minf(q.life, q.t + 0.12)
		return
	q.vz *= -0.42
	q.v *= 0.55
	if World.blocked(q.p, true): q.v = -q.v
	if q.vz < 22.0: q.rest = true

func _fly_leaf(q: P, dt: float) -> void:
	if q.rest:
		if World.depth_at(q.p) > World.SHALLOW: # mengapung, hanyut oleh arus + sedikit angin
			q.v = q.v.lerp(World.flow_at(q.p) + World.wind * 0.12, 2.5 * dt)
			var np := q.p + q.v * dt
			if World.cliff[World.idx(np)] == 0: q.p = np
		elif World.wind.length() > 45.0 and randf() < dt * 0.8: # embusan mengangkat lagi
			q.rest = false
			q.vz = randf_range(25, 60)
		return
	var w := World.wind_at(q.p)
	q.v = q.v.lerp(w * 1.15 + Vector2(cos(_t * 3.1 + q.life * 9.0) * 15.0, 0), 2.0 * dt)
	q.vz = maxf(q.vz - 60.0 * dt, -13.0 - 6.0 * sin(_t * 4.0 + q.life * 7.0))
	q.p += q.v * dt
	q.z += q.vz * dt
	if q.z <= 0.0:
		q.z = 0.0
		q.rest = true
		if World.depth_at(q.p) > World.SHALLOW:
			q.life = q.t + 9.0
			Bus.splash.emit(q.p, 0.05)
		else: q.life = minf(q.life, q.t + 3.0)

func _update_flies(dt: float) -> void:
	var on := World.is_night() and World.rain < 0.15 and World.storm < 0.2
	var area := _view.grow(30)
	for f in flies:
		if not area.has_point(f.p) or (not f.ok and randf() < dt * 0.7):
			if not on:
				f.a = 0.0
				f.ok = false
				continue
			f.p = area.position + Vector2(randf(), randf()) * area.size
			var g := World.ground[World.idx(f.p)]
			f.ok = (g == World.G.GRASS or g == World.G.FOREST or g == World.G.BAMBOO)
			f.a = 0.0
		if not f.ok: continue
		f.ph += dt
		f.v = f.v.lerp(Vector2(cos(f.ph * 1.3 + f.ph * f.ph * 0.02), sin(f.ph * 1.9)) * 13.0 + World.wind * 0.1, 1.5 * dt)
		f.p += f.v * dt
		f.a = move_toward(f.a, clampf(sin(f.ph * 1.6) * 1.6, 0.0, 1.0) if on else 0.0, dt * 1.8)
		if not on and f.a <= 0.0: f.ok = false

func _update_lists(dt: float) -> void:
	for q in _pops:
		q.t += dt
		q.v.y += 190.0 * dt
		if q.v.y > 0.0: q.v = q.v * (1.0 - 9.0 * dt) # melayang di puncak
		q.p += q.v * dt
	_pops = _pops.filter(func(q): return q.t < 0.9)
	for b in _bolts:
		b.t -= dt
		b.tick -= dt
		if b.tick <= 0.0:
			b.tick = 0.07
			b.main = _jag(World.layar(b.a), World.layar(b.b))
	_bolts = _bolts.filter(func(b): return b.t > 0.0)
	_zap_tick -= dt
	for z in _zaps:
		z.t -= dt
		if _zap_tick > 0.0: continue
		for i in clampi(z.s.size() / 6, 2, 9): # busur merayap di permukaan air
			var p := World.center(z.s[randi() % z.s.size()])
			if _view.has_point(p):
				bolt(p + _disc(8), p + _disc(26), 0.1, COL.petir[1])
				if i == 0: _light(p, 50, COL.petir[1], 0.7, 0.15)
	if _zap_tick <= 0.0: _zap_tick = 0.06
	_zaps = _zaps.filter(func(z): return z.t > 0.0)

## Perpindahan titik tengah.
func _jag(a: Vector2, b: Vector2) -> PackedVector2Array:
	var pts := PackedVector2Array([a, b])
	var off := a.distance_to(b) * 0.16
	while off > 1.2 and pts.size() < 65:
		var out := PackedVector2Array()
		for i in pts.size() - 1:
			var d := pts[i + 1] - pts[i]
			out.append(pts[i])
			out.append(pts[i] + d * randf_range(0.4, 0.6) + d.orthogonal().normalized() * randf_range(-off, off))
		out.append(b)
		pts = out
		off *= 0.52
	return pts

func _apply_shake(dt: float) -> void:
	var cam: Camera2D = get_tree().get_first_node_in_group("player").cam if World.miring and get_tree().get_first_node_in_group("player") else get_viewport().get_camera_2d()
	if cam == null: return
	var base := cam.offset - _cam_off if cam.offset == _cam_set else cam.offset # hormati offset milik pemain
	_shake = maxf(0.0, _shake - dt * (3.0 + _shake * 5.0))
	_cam_off = Vector2(sin(_t * 71.0) + sin(_t * 43.0), sin(_t * 59.0 + 1.0) + sin(_t * 37.0)) * 0.5 * _shake
	_cam_off = _cam_off.round()
	_cam_set = base + _cam_off
	cam.offset = _cam_set

# ---------- Gambar ----------
func _draw() -> void: # terkena cahaya dunia
	var smoke := Art.tex("smoke", Vector2i(64, 16))
	for q in _ps:
		var at := (World.layar(q.p) - Vector2(0, q.z)).floor()
		match q.k:
			K.DEBRIS:
				var c := q.col
				c.a = minf(1.0, (q.life - q.t) * 3.0)
				if q.z > 2.0: draw_rect(Rect2(World.layar(q.p).floor(), Vector2(q.s, 1)), Color(0, 0, 0, 0.22))
				draw_rect(Rect2(at, Vector2(q.s, q.s)), c)
				if q.s > 1.0: draw_rect(Rect2(at + Vector2(0, q.s - 1), Vector2(q.s, 1)), c.darkened(0.4))
			K.DROP: draw_rect(Rect2(at, Vector2(q.s, 1.0 if q.rest else q.s + (1.0 if absf(q.vz) > 70.0 else 0.0))), q.col)
			K.SMOKE:
				var u := q.t / q.life
				var c := q.col
				c.a *= minf(u * 8.0, 1.0) * (1.0 - u * u)
				draw_texture_rect_region(smoke, Rect2(at - Vector2(8, 8), Vector2(16, 16)), Rect2(mini(int(u * 4.0), 3) * 16, 0, 16, 16), c)
			K.LEAF:
				var c := q.col
				c.a = minf(1.0, (q.life - q.t) * 1.5)
				if q.z > 1.0: draw_rect(Rect2(World.layar(q.p).floor(), Vector2(2, 1)), Color(0, 0, 0, 0.18 * c.a))
				var fr := q.f if q.rest else (int(_t * 7.0 + q.life * 10.0) + q.f) % 4
				if q.rest and World.depth_at(q.p) > World.SHALLOW: at.y += roundf(sin(_t * 2.5 + q.life * 5.0) * 0.6)
				draw_texture_rect_region(_leaf_tex, Rect2(at - Vector2(3, 3), Vector2(6, 6)), Rect2(fr * 6, 0, 6, 6), c)

func _paint_glow() -> void: # aditif, menyala sendiri
	var g := _glow
	for q in _ps:
		var at := (World.layar(q.p) - Vector2(0, q.z)).floor()
		var left := 1.0 - q.t / q.life
		match q.k:
			K.SPARK:
				var c := q.col.lerp(Color(q.col.r * 0.8, q.col.g * 0.35, q.col.b * 0.4), 1.0 - left)
				var tail := ((World.layar(q.v) - Vector2(0, q.vz)) * 0.022).limit_length(5.0)
				if tail.length_squared() > 2.0: g.draw_line(at - tail, at, Color(c, 0.5 * left), 1.0)
				g.draw_rect(Rect2(at, Vector2.ONE), Color(c, minf(1.0, left * 2.0)))
			K.EMBER:
				var c := Color(q.col, minf(1.0, left * 1.6) * (0.65 + 0.35 * sin(_t * 17.0 + q.life * 40.0)))
				g.draw_rect(Rect2(at, Vector2(q.s, q.s)), c)
				g.draw_rect(Rect2(at - Vector2.ONE, Vector2(q.s + 2, q.s + 2)), Color(c, c.a * 0.18))
			K.MOTE:
				var c := Color(q.col, minf(1.0, left * 2.0))
				var tail := (World.layar(q.v) * 0.045).limit_length(9.0)
				if tail.length_squared() > 2.0: g.draw_line(at - tail, at, Color(c, c.a * 0.4), 1.0)
				g.draw_rect(Rect2(at, Vector2.ONE), c)
	for b in _bolts:
		var u: float = b.t / b.m
		var a := minf(1.0, u * 1.8)
		var c: Color = b.c
		if b.main.size() < 2: continue
		g.draw_polyline(b.main, Color(c, 0.9 * a), 2.0)
		g.draw_polyline(b.main, Color(1, 1, 1, a), 1.0)
	for f in flies:
		if f.a <= 0.02: continue
		var at := World.layar(f.p).floor() - Vector2(0, 8)
		g.draw_rect(Rect2(at, Vector2.ONE), Color(0.95, 1, 0.55, f.a))
		g.draw_rect(Rect2(at - Vector2.ONE, Vector2(3, 3)), Color(0.55, 0.9, 0.2, f.a * 0.35))

func _paint_top() -> void:
	for q in _pops:
		var k := 2 if q.t < 0.09 else 1
		var c: Color = q.c
		c.a = clampf((0.9 - q.t) * 4.0, 0.0, 1.0)
		if q.t < 0.05: c = Color.WHITE
		var at: Vector2 = (q.p - Vector2(q.s.length() * 2.0 * k, 0)).floor()
		for ch: String in q.s:
			_top.draw_texture_rect_region(_font, Rect2(at, Vector2(5, 7) * k), Rect2(GLYPHS.find(ch) * 5, 0, 5, 7), c)
			at.x += 4 * k

## leaf.png berwarna merah muda; dijadikan abu-abu terang supaya bisa diwarnai per jenis pohon.
func _gray(t: Texture2D) -> Texture2D:
	var im := t.get_image()
	if im.is_compressed(): im.decompress()
	im.convert(Image.FORMAT_RGBA8)
	for y in im.get_height():
		for x in im.get_width():
			var c := im.get_pixel(x, y)
			var v := 0.3 + 0.7 * maxf(c.r, maxf(c.g, c.b))
			im.set_pixel(x, y, Color(v, v, v, c.a))
	return ImageTexture.create_from_image(im)

func _make_font() -> Texture2D:
	var im := Image.create(5 * FONT.size(), 7, false, Image.FORMAT_RGBA8)
	for pass_i in 2: # garis tepi dulu, lalu isi
		for g in FONT.size():
			for y in 5:
				for x in 3:
					if not (FONT[g][y] >> (2 - x)) & 1: continue
					if pass_i: im.set_pixel(g * 5 + 1 + x, 1 + y, Color.WHITE)
					else: im.fill_rect(Rect2i(g * 5 + x, y, 3, 3), Color(0.06, 0.04, 0.1, 0.9))
	return ImageTexture.create_from_image(im)
