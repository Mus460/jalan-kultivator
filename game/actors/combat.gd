extends Node2D
## Tempur: jurus lima elemen, tebasan, proyektil berfisika, petir yang merambat di air, tanda bahaya, barang jatuh.
## Bunyi petir, ledakan, percikan, dan pungut datang dari sfx.gd lewat sinyal Bus.
## owner = "player" | "enemy" | "sky" (petir langit: mengenai siapa saja).
const SHOT := {
	"fireball": {"el": "api", "speed": 235.0, "r": 6.0, "life": 1.15, "boom": 34.0, "wind": 0.9, "glow": Color(1.0, 0.55, 0.2), "light": 72.0},
	"ice": {"el": "es", "speed": 265.0, "r": 5.0, "life": 1.0, "boom": 0.0, "wind": 0.3, "glow": Color(0.5, 0.85, 1.0), "light": 34.0},
	"wind": {"el": "angin", "speed": 330.0, "r": 15.0, "life": 0.68, "boom": 0.0, "wind": 0.6, "glow": Color(0.6, 1.0, 0.75), "light": 40.0},
	"orb": {"el": "phys", "speed": 150.0, "r": 5.0, "life": 2.6, "boom": 0.0, "wind": 0.1, "glow": Color(0.6, 0.5, 1.0), "light": 42.0},
	"water": {"el": "phys", "speed": 205.0, "r": 6.0, "life": 1.3, "boom": 0.0, "wind": 0.2, "glow": Color(0.4, 0.75, 1.0), "light": 0.0},
}
const ICON := ["herb", "lotus", "flame", "ore", "core", "scale", "p_heal", "p_qi", "p_fondasi", "p_inti", "p_jiwa", "p_dewa", "stone"]
const RANGE := 230.0
const WALL_SEC := 10.0
const DROP_SEC := 180.0
const MAX_DROPS := 120

class Shot:
	var kind := ""
	var d: Dictionary
	var p := Vector2.ZERO
	var v := Vector2.ZERO
	var z := 10.0
	var dmg := 1.0
	var own := "player"
	var t := 0.0
	var graze := 0         # langkah berturut-turut di dalam tebing
	var fly := false       # ditembakkan dari udara: lewat di atas pohon & tebing
	var hit := {}          # id yang sudah kena (tembus)
	var tile := Vector2i(-1, -1)
	var dead := false
	var evo := 1           # wujud jurus saat dilepas

class Drop:
	var id := ""
	var n := 1
	var p := Vector2.ZERO
	var v := Vector2.ZERO
	var z := 4.0
	var vz := 0.0
	var t := 0.0
	var sink := 0.0
	var magnet := false    # langsung menuju pemain dari jarak berapa pun
	var node: Sprite2D

var shots: Array[Shot] = []
var drops: Array[Drop] = []
var marks: Array[Dictionary] = []    # {p, r, t, m, c} lingkaran peringatan, digambar render/vfx; p boleh digeser pemiliknya
var _slashes: Array[Dictionary] = []  # dibaca dan dikosongkan render/vfx/pantau.gd
var _timers: Array[Array] = []       # [sisa detik, Callable]
var _own_bolt := false
var _icons := {}
var _ground := Node2D.new()          # di bawah pemain & musuh
var _items := Node2D.new()           # ikut y-sort
var _foes: Array[Node] = []

func _ready() -> void:
	add_to_group("combat")
	z_index = 15
	_items.y_sort_enabled = true
	_ground.draw.connect(_paint_ground)
	var ents := get_node_or_null("../Entities")
	if ents:
		ents.add_child(_items)
		_place_ground.call_deferred(ents)
	else:
		add_child(_items)
		add_child(_ground)
	Bus.lightning.connect(_on_lightning)

func _place_ground(ents: Node) -> void:
	ents.get_parent().add_child(_ground)
	ents.get_parent().move_child(_ground, ents.get_index())

func _exit_tree() -> void:
	if not _ground.is_inside_tree(): _ground.queue_free()

func _player() -> Node2D: return get_tree().get_first_node_in_group("player") as Node2D

func _sim(fn: String, args: Array) -> Variant:
	var s := get_tree().get_first_node_in_group("sim")
	return s.callv(fn, args) if s else null

func later(sec: float, f: Callable) -> void: _timers.append([sec, f])

# ---------------------------------------------------------------- API
func cast(id: String, from: Vector2, target: Vector2, dmg: float, own: String) -> void:
	var dir := from.direction_to(target)
	if dir == Vector2.ZERO: dir = Vector2.RIGHT
	var g: int = GS.evo(id) if own == "player" else 1
	match id:
		"api":
			shoot("fireball", from + dir * 8.0, dir, dmg, own)
			shots[-1].evo = g
		"es": _palm(from, dir, dmg, own, g)
		"petir":
			var at := from + (target - from).limit_length(RANGE)
			if own == "player": at = _snap(at, 26.0)
			var r: float = [24.0, 28.0, 38.0][g - 1]
			mark(at, r, 0.2, Color(0.72, 0.66, 1.0))
			Sfx.play("bolt_charge", at)
			later(0.2, func() -> void:
				var kena := {}
				for e in _in_radius(at, r, own): kena[e] = true
				strike(at, r, dmg, own)
				if g >= 2: _loncat(at, dmg * 0.6, 3 if g == 2 else 6, kena)
				if g == 3: _naga(at, dmg * 0.4))
		"angin":
			shoot("wind", from + dir * 10.0, dir, dmg, own)
			_gust(from, dir, 34.0, 190.0)
			if g >= 2:
				for s: float in [-0.3, 0.3]: shoot("wind", from + dir * 10.0, dir.rotated(s), dmg * 0.5, own, true)
			if g == 3: _topan(from, dir, dmg * 0.09)
		"tanah":
			_wall(from, dir, from.distance_to(target), dmg, own)
			var mid := from + dir * clampf(from.distance_to(target), 26.0, 120.0)
			if g >= 2: _tombak(mid, dir, dmg * 0.7)
			if g == 3: _segel(mid + dir * 46.0, dmg * 1.2)
		_: push_warning("jurus tidak dikenal: " + id)

## mute = pemanggil sudah punya bunyi sendiri (semburan naga).
func shoot(kind: String, from: Vector2, dir: Vector2, dmg: float, own: String, mute := false) -> void:
	if not SHOT.has(kind):
		push_warning("peluru tidak dikenal: " + kind)
		return
	if dir == Vector2.ZERO: dir = Vector2.RIGHT
	var s := Shot.new()
	s.kind = kind
	s.d = SHOT[kind]
	s.p = from
	s.v = dir.normalized() * float(s.d.speed)
	s.dmg = dmg
	s.own = own
	var pl := _player()
	if own == "player" and pl:
		s.z = 10.0 + float(pl.get("z"))
		s.fly = pl.get("flying") == true
		s.v += (pl.get("vel") as Vector2) * 0.25     # mewarisi sebagian laju perapal
	shots.append(s)
	if not mute: Sfx.play({"fireball": "fire", "ice": "ice", "wind": "wind", "orb": "orb", "water": "water_shot"}[kind], from)

## Tebasan busur di depan. Mengembalikan jumlah musuh yang kena. heavy = pukulan penutup: memantulkan peluru.
func melee(from: Vector2, dir: Vector2, dmg: float, reach: float, heavy := false, flip := false) -> int:
	dir = dir.normalized() if dir != Vector2.ZERO else Vector2.RIGHT
	_slashes.append({"p": from + World.naik(Vector2(0, -9)) + dir * (reach * 0.3), "a": dir.angle(), "t": 0.0, "k": reach / 30.0, "f": flip, "h": heavy})
	var n := 0
	for e in _targets("player"):
		var near: float = e.hit_dist(from)
		if near > reach or e.hit_dist(from + dir * reach * 0.6) > reach * 0.62: continue
		var k := dir.lerp(from.direction_to(e.global_position), 0.4) * (230.0 if heavy else 110.0)
		if heavy and n == 0: Sfx.play("hit_heavy", e.global_position)
		_deal(e, dmg, "phys", k, from)
		if heavy: e.apply_status("stun", 0.3)
		n += 1
	for s in shots:
		if s.own != "enemy": continue
		var to := s.p - from
		if to.length() > reach + 8.0 or to.normalized().dot(dir) < 0.2: continue
		if heavy:
			s.own = "player"
			s.v = dir * s.v.length() * 1.4
			s.dmg *= 1.5
			s.t = 0.0
		else: _pop(s)
		Sfx.play("parry", s.p)
	if n > 0: Bus.shake.emit(2.6 if heavy else 1.2)
	return n

## Petir di satu titik, merambat lewat air ke semua yang ada di dalamnya.
func strike(at: Vector2, r: float, dmg: float, own: String, power := 0.6) -> void:
	_own_bolt = true
	Bus.lightning.emit(at, power)
	_own_bolt = false
	_zap(at, r, dmg, own)

## Lingkaran peringatan di tanah. Kamus yang dikembalikan boleh diubah pemanggil (p, r).
func mark(at: Vector2, r: float, sec: float, col := Color(1.0, 0.3, 0.2)) -> Dictionary:
	var m := {"p": at, "r": r, "t": sec, "m": sec, "c": col}
	marks.append(m)
	return m

func drop(id: String, n: int, at: Vector2, magnet := false) -> void:
	if n <= 0: return
	for o in drops:
		if not magnet and o.id == id and o.t > 0.5 and o.p.distance_squared_to(at) < 300.0:
			o.n += n
			return
	if drops.size() >= MAX_DROPS: _remove_drop(0)
	var o := Drop.new()
	o.id = id
	o.n = n
	o.p = at
	o.magnet = magnet
	o.v = Vector2.from_angle(randf() * TAU) * randf_range(20.0, 55.0)
	o.vz = randf_range(95.0, 135.0)
	o.node = Sprite2D.new()
	var k := ICON.find(id)
	if k < 0 and Art.has("ikon_" + id):
		o.node.texture = Art.tex("ikon_" + id)
		o.node.scale = Vector2(0.67, 0.67)
	elif k < 0: o.node.texture = Art.tex("drop_item", Vector2i(12, 12))
	else: o.node.texture = _icon(k)
	o.node.transform = World.tegak(at) * Transform2D(0.0, o.node.scale, 0.0, Vector2.ZERO)
	_items.add_child(o.node)
	drops.append(o)

## Ikon 24 px dikecilkan ke 16 px supaya sebanding dengan tokoh.
func _icon(k: int) -> Texture2D:
	if not _icons.has(k):
		var im := Art.tex("icons", Vector2i(456, 24)).get_image().get_region(Rect2i(k * 24, 0, 24, 24))
		if im.is_compressed(): im.decompress()
		im.resize(16, 16, Image.INTERPOLATE_NEAREST)
		_icons[k] = ImageTexture.create_from_image(im)
	return _icons[k]

## Untuk lighting.gd: [pos, radius, Color, energi]
func lights() -> Array:
	var out := []
	for s in shots:
		if s.d.light > 0.0: out.append([s.p + World.naik(Vector2(0, -s.z)), s.d.light, s.d.glow, 0.9])
	for m in marks: out.append([m.p, float(m.r) * 1.7, m.c, 0.9 * (1.0 - float(m.t) / float(m.m)) + 0.25])
	return out

# ---------------------------------------------------------------- kerusakan
func _alive(e: Variant) -> bool:
	if not is_instance_valid(e) or e.is_queued_for_deletion(): return false
	return GS.hp > 0.0 if e.is_in_group("player") else e.hp > 0.0

## Sasaran yang bisa dilukai pemilik serangan.
func _targets(own: String) -> Array[Node]:
	var out: Array[Node] = []
	if own != "enemy":
		for e in get_tree().get_nodes_in_group("enemies"):
			if _alive(e): out.append(e)
	if own != "player" and GS.hp > 0.0 and _player(): out.append(_player())
	return out

func _dist(e: Node2D, p: Vector2) -> float:
	return e.hit_dist(p) if e.is_in_group("enemies") else maxf(0.0, p.distance_to(e.global_position) - 5.0)

func _in_radius(p: Vector2, r: float, own: String) -> Array[Node]:
	return _targets(own).filter(func(e: Node) -> bool: return _dist(e, p) <= r)

static func airborne(e: Node) -> bool:
	return e.get("z") != null and float(e.get("z")) > 4.0

static func is_wet(e: Node2D) -> bool:
	return World.rain > 0.25 or e.get("wet") == true or World.depth_at(e.global_position) > World.SHALLOW and not airborne(e)

func _deal(e: Node, dmg: float, el: String, knock: Vector2, src: Vector2) -> void:
	if e.is_in_group("player"):
		e.hurt(dmg, el, src)          # pengali basah dihitung pemain sendiri
		return
	if el == "petir" and is_wet(e): dmg *= 1.5
	e.hurt(dmg, el, knock)
	if not _alive(e): return
	match el:
		"api": e.apply_status("burn", 3.0)
		"petir": e.apply_status("stun", 0.7)

func _zap(at: Vector2, r: float, dmg: float, own: String) -> void:
	var done := {}
	for e in _in_radius(at, r, own):
		done[e] = true
		_deal(e, dmg, "petir", at.direction_to(e.global_position) * 60.0, at)
	var tiles: Variant = _sim("conduct", [at])
	if not tiles is Array or tiles.is_empty(): return
	var wet := {}
	for t in tiles: wet[t] = true
	if tiles.size() > 1: Sfx.play("bolt_water", at)
	for e in _targets("sky"):
		if done.has(e) or airborne(e) or not wet.has(World.tile(e.global_position)): continue
		var friend := own == "player" and e.is_in_group("player") or own == "enemy" and e.is_in_group("enemies")
		_deal(e, dmg * (0.3 if friend else 0.65), "petir", Vector2.ZERO, at)

## Petir alam dari cuaca juga melukai.
func _on_lightning(at: Vector2, _power: float) -> void:
	if _own_bolt: return
	_zap(at, 20.0, GS.max_hp() * 0.2, "sky")

func _snap(at: Vector2, r: float) -> Vector2:
	var best := r
	var out := at
	for e in _targets("player"):
		var d: float = e.hit_dist(at)
		if d < best:
			best = d
			out = e.global_position
	return out

# ---------------------------------------------------------------- jurus
## Tapak Es: gelombang bongkah es merambat ke depan, melebar.
## Evolusi: 2 = tiga jalur, 3 = delapan jalur keliling lalu semua yang beku pecah.
func _palm(from: Vector2, dir: Vector2, dmg: float, own: String, g := 1) -> void:
	Sfx.play("ice_cast", from)
	var hit := {}
	var pl := _player()
	var up := own == "player" and pl != null and airborne(pl)
	if g >= 2: Bus.jurus.emit("teratai_es", from if g == 3 else from + dir * 70.0, Vector2(g, 0))
	for a: float in [[0.0], [-0.42, 0.0, 0.42], range(8).map(func(i: int) -> float: return i * TAU / 8.0)][g - 1]: _jalur_es(from, dir.rotated(a), dmg, own, up, hit, 1.4 + 0.4 * g, 1.6 if g == 3 else 1.0)
	if g < 3: return
	later(0.95, func() -> void:
		for e in hit:
			if not _alive(e): continue
			Bus.explosion.emit(e.global_position, 20.0, "es")
			_deal(e, dmg * 0.5, "es", Vector2.ZERO, from))

func _jalur_es(from: Vector2, dir: Vector2, dmg: float, own: String, up: bool, hit: Dictionary, beku: float, lebar: float) -> void:      # lebar: sela antar delapan jalur ikut kena
	var stop := [false]      # gelombang merayap di tanah: tebing dan dinding bumi memutusnya
	for k in 6:
		var at := from + dir * (20.0 + k * 17.0)
		later(0.03 + k * 0.055, func() -> void:
			var i := World.idx(at)
			stop[0] = stop[0] or World.blocked(at, true) or not up and (World.cliff[i] == 1 or World.wall[i] > 0.0)
			if stop[0]: return
			var r := 15.0 + k * 2.4
			Bus.explosion.emit(at, r, "es")
			_sim("freeze", [at, r, 14.0])
			for e in _in_radius(at, r * lebar, own):
				if hit.has(e): continue
				hit[e] = true
				_deal(e, dmg, "es", dir * 50.0, from)
				if _alive(e) and e.has_method("apply_status"): e.apply_status("freeze", beku))

# ---------------------------------------------------------------- evolusi jurus (hanya pemain)
func _luka(at: Vector2, r: float, dmg: float, el: String, dorong: float, pusing := 0.0) -> void:
	for e in _in_radius(at, r, "player"):
		_deal(e, dmg, el, at.direction_to(e.global_position) * dorong, at)
		if pusing > 0.0 and _alive(e): e.apply_status("stun", pusing)

## Teratai api, lalu (wujud 3) sembilan matahari yang mencari musuh terdekat.
func _mekar(p: Vector2, dmg: float, g: int) -> void:
	Bus.jurus.emit("teratai_api", p, Vector2(g, 0))
	later(0.16, func() -> void:
		for i in 6: Bus.explosion.emit(p + Vector2.from_angle(i * TAU / 6.0) * 38.0, 20.0, "api")
		_luka(p, 58.0, dmg * 0.45, "api", 90.0))
	if g < 3: return
	for i in 9:
		later(0.3 + i * 0.12, func() -> void:
			var at := _snap(p + Vector2.from_angle(i * 2.4) * (18.0 + i * 7.0), 45.0)
			Bus.jurus.emit("matahari", at, Vector2.ZERO)
			later(0.36, func() -> void:
				Bus.explosion.emit(at, 26.0, "api")
				_luka(at, 26.0, dmg * 0.12, "api", 40.0)))

## Petir meloncat ke musuh terdekat yang belum kena; tanpa musuh ia menyambar tanah di sekitarnya.
func _loncat(dari: Vector2, dmg: float, n: int, kena: Dictionary) -> void:
	var best := 110.0
	var e: Node2D
	for x in _targets("player"):
		var d: float = x.hit_dist(dari)
		if d < best and not kena.has(x):
			best = d
			e = x
	var ke := e.global_position if e else dari + Vector2.from_angle(randf() * TAU) * randf_range(38.0, 64.0)
	Bus.jurus.emit("loncat", dari, ke)
	if e:
		kena[e] = true
		Sfx.play("bolt", ke, -9.0)
		_deal(e, dmg, "petir", dari.direction_to(ke) * 50.0, dari)
	if n > 1: later(0.08, _loncat.bind(ke if e else dari, dmg * 0.88, n - 1, kena))

func _naga(at: Vector2, dmg: float) -> void:
	Bus.jurus.emit("naga", at, Vector2.ZERO)
	Sfx.play("roar", at, -4.0)
	later(0.3, _luka.bind(at, 58.0, dmg, "petir", 120.0))

## Topan berjalan maju sampai tebing atau dinding, menyeret musuh ke tengahnya.
func _topan(from: Vector2, dir: Vector2, dmg: float) -> void:
	var titik: Array[Vector2] = []
	for k in 13:
		var at := from + dir * (34.0 + k * 13.0)
		var i := World.idx(at)
		if World.solid[i] or World.cliff[i] == 1 or World.wall[i] > 0.0: break
		titik.append(at)
	if titik.is_empty(): return
	while titik.size() < 13: titik.append(titik[-1])      # tertahan: berputar di tempat
	Bus.jurus.emit("topan", titik[0], titik[-1])
	for k in 13:
		later(0.1 + k * 0.13, func() -> void:
			_gust(titik[k], dir, 30.0, 120.0)
			_luka(titik[k], 36.0, dmg, "angin", -110.0))

func _tombak(mid: Vector2, dir: Vector2, dmg: float) -> void:
	var kena := {}
	for k in 3:
		for s: int in [-1, 0, 1]:
			var at := mid + dir * (20.0 + k * 17.0) + dir.orthogonal() * s * (17.0 + k * 5.0)
			var i := World.idx(at)
			if World.solid[i] or World.cliff[i] == 1: continue
			later(0.12 + k * 0.08, func() -> void:
				Bus.jurus.emit("tombak", at, dir)
				for e in _in_radius(at, 15.0, "player"):
					if kena.has(e): continue
					kena[e] = true
					_deal(e, dmg, "tanah", dir * 90.0, mid)
					if _alive(e): e.apply_status("stun", 0.6))

func _segel(at: Vector2, dmg: float) -> void:
	later(0.25, func() -> void:
		Bus.jurus.emit("segel", at, Vector2.ZERO)
		later(0.42, func() -> void:
			Sfx.play("quake", at)
			Bus.explosion.emit(at, 54.0, "tanah")
			_luka(at, 56.0, dmg, "tanah", 160.0, 1.2)))

func _wall(from: Vector2, dir: Vector2, dist: float, dmg: float, own: String) -> void:
	var mid := from + dir * clampf(dist, 26.0, 120.0)
	var side := dir.orthogonal()
	var tiles: Array[Vector2i] = []
	for k in range(-40, 41, 5):
		var t := World.tile(mid + side * k)
		if not tiles.is_empty() and t == tiles[-1]: continue
		# sambungan menyudut ditutup supaya air tidak bocor
		if not tiles.is_empty() and t.x != tiles[-1].x and t.y != tiles[-1].y: tiles.append(Vector2i(t.x, tiles[-1].y))
		tiles.append(t)
	var keep := {}
	if _player(): keep[World.tile(_player().position)] = true
	for n in World.npcs: keep[World.tile(n.pos)] = true
	Sfx.play("quake", mid)
	later(WALL_SEC, func() -> void: Sfx.play("wall_crumble", mid, -3.0))
	Bus.shake.emit(3.5)
	var hit := {}
	for t in tiles:
		if keep.has(t): continue
		var c := World.center(t)
		later(c.distance_to(mid) * 0.0035, func() -> void:
			if _sim("raise_wall", [t, WALL_SEC]) != true: return
			Bus.explosion.emit(c, 12.0, "tanah")
			for e in _in_radius(c, 11.0, own):
				if hit.has(e): continue
				hit[e] = true
				_deal(e, dmg, "tanah", dir * 260.0, from))

## Hembusan: mendorong barang jatuh dan membelokkan peluru lawan.
func _gust(at: Vector2, dir: Vector2, r: float, force: float) -> void:
	for o in drops:
		if o.p.distance_to(at) < r + 8.0:
			o.v = dir * force * 0.8
			o.vz = maxf(o.vz, 60.0)
			o.t = minf(o.t, 0.1)           # tidak langsung tertarik balik

# ---------------------------------------------------------------- langkah
func _physics_process(dt: float) -> void:
	if not World.ready_data(): return
	for i in range(_timers.size() - 1, -1, -1): _timers[i][0] -= dt
	var due := _timers.filter(func(x: Array) -> bool: return x[0] <= 0.0)
	_timers = _timers.filter(func(x: Array) -> bool: return x[0] > 0.0)
	for x in due: (x[1] as Callable).call()
	for m in marks: m.t -= dt
	marks = marks.filter(func(m: Dictionary) -> bool: return m.t > 0.0)
	for s in _slashes: s.t += dt
	_slashes = _slashes.filter(func(s: Dictionary) -> bool: return s.t < 0.22)
	if not shots.is_empty(): _step_shots(dt)
	_step_drops(dt)
	_ground.queue_redraw()

func _step_shots(dt: float) -> void:
	_foes = _targets("player")
	var pl := _player()
	for s in shots:
		if s.dead: continue
		s.t += dt
		s.v += World.wind_at(s.p) * float(s.d.wind) * dt
		if s.kind == "orb" and s.own == "enemy" and pl and s.t < 1.4:    # bola qi menoleh mengikuti korban
			var a := s.v.angle_to(pl.global_position - s.p)
			s.v = s.v.rotated(clampf(a, -0.9 * dt, 0.9 * dt))
		s.p += s.v * dt
		if s.t >= float(s.d.life):
			_land(s)
			continue
		if _stopped(s):
			if World.obj[World.idx(s.p)] in World.TREES: Sfx.play("hit_wood", s.p, -3.0)
			_land(s)
			continue
		_over(s)
		if s.own == "player":
			for e in _foes:
				if s.dead: break
				if not s.hit.has(e) and _alive(e) and e.hit_dist(s.p) <= float(s.d.r): _touch(s, e)
		elif pl and GS.hp > 0.0 and not s.hit.has(pl) and pl.global_position.distance_to(s.p) <= float(s.d.r) + 6.0: _touch(s, pl)
	_clash()
	shots = shots.filter(func(s: Shot) -> bool: return not s.dead)

func _stopped(s: Shot) -> bool:
	if s.t < 0.04: return false
	var i := World.idx(s.p)
	if World.solid[i] or World.wall[i] > 0.0: return true
	if s.fly: return World.blocked(s.p, true)
	if s.kind == "wind":          # bilah angin lolos di sela pohon dan boleh menyerempet sudut tebing
		s.graze = s.graze + 1 if World.cliff[i] == 1 else 0
		return s.graze > 2
	return World.blocked(s.p)

## Pengaruh peluru pada tile yang baru dilewatinya.
func _over(s: Shot) -> void:
	var t := World.tile(s.p)
	if t == s.tile: return
	s.tile = t
	match s.kind:
		"ice":
			if World.depth_at(s.p) > World.SHALLOW: _sim("freeze", [s.p, 9.0, 9.0])
		"wind":
			_gust(s.p, s.v.normalized(), 18.0, 230.0)
			if World.burn[World.idx(s.p)] > 0.0:      # api terbawa ke depan
				_sim("ignite", [s.p + s.v.normalized() * 22.0, 15.0])
				_sim("ignite", [s.p + s.v.normalized() * 40.0, 12.0])
		"water":
			if World.burn[World.idx(s.p)] > 0.0: _sim("extinguish", [s.p, 14.0])

func _touch(s: Shot, e: Node2D) -> void:
	s.hit[e] = true
	var dir := s.v.normalized()
	if s.d.boom > 0.0:
		_land(s)
		return
	_deal(e, s.dmg, s.d.el, dir * (300.0 if s.kind == "wind" else 80.0), s.p - dir * 10.0)
	if s.kind == "ice" and e.has_method("apply_status"): e.apply_status("freeze", 0.7)
	if s.kind == "water" and e.has_method("apply_status"): e.apply_status("wet", 5.0)
	if s.kind == "wind":
		s.dmg *= 0.85
		Bus.explosion.emit(e.global_position, 12.0, "angin")
	else: _land(s)

## Akhir perjalanan peluru.
func _land(s: Shot) -> void:
	if s.dead: return
	s.dead = true
	match s.kind:
		"fireball":
			var r: float = s.d.boom
			Bus.explosion.emit(s.p, r, "api")
			if World.depth_at(s.p) <= World.SHALLOW: _sim("ignite", [s.p, r * 0.6])
			else: _sim("ignite", [s.p, 4.0])           # es mencair, air tetap air
			for e in _in_radius(s.p, r, s.own):
				var fall := 1.0 if s.hit.has(e) else lerpf(1.0, 0.55, _dist(e, s.p) / r)
				_deal(e, s.dmg * fall, "api", s.p.direction_to(e.global_position) * 130.0, s.p)
			for o in drops:
				if o.p.distance_to(s.p) < r: o.v += s.p.direction_to(o.p) * 120.0; o.vz = 90.0
			if s.evo >= 2 and s.own == "player": _mekar(s.p, s.dmg, s.evo)
		"ice": Bus.explosion.emit(s.p, 9.0, "es")
		"wind": if s.graze > 0: Bus.explosion.emit(s.p, 12.0, "angin")      # tampak pecah di tebing
		"water":
			Bus.splash.emit(s.p, 0.6)
			_sim("extinguish", [s.p, 20.0])
			_sim("add_water", [s.p, 14.0, 0.05])
		"orb": Bus.explosion.emit(s.p, 9.0, "petir")

func _pop(s: Shot) -> void:
	s.dead = true
	Bus.explosion.emit(s.p, 10.0, s.d.el)

## Peluru saling bertemu: api lawan es/air = uap, bilah angin memantulkan segalanya.
func _clash() -> void:
	for a in shots:
		if a.own != "player" or a.dead: continue
		for b in shots:
			if b.own != "enemy" or b.dead or a.p.distance_squared_to(b.p) > pow(float(a.d.r) + float(b.d.r) + 2.0, 2.0): continue
			if a.kind == "wind" and b.kind != "wind" or b.kind == "wind" and a.kind != "wind":
				var w := a if a.kind == "wind" else b
				var o := b if a.kind == "wind" else a
				o.own = w.own
				o.v = w.v.normalized() * o.v.length() * 1.2
				o.t = 0.0
				o.hit.clear()
			else:
				_pop(a)
				_pop(b)
				Sfx.play("steam" if (a.kind == "fireball" and b.kind in ["ice", "water"]) or (b.kind == "fireball" and a.kind in ["ice", "water"]) else "orb_hit", a.p)
				break

func _step_drops(dt: float) -> void:
	var pl := _player()
	for i in range(drops.size() - 1, -1, -1):
		var o := drops[i]
		o.t += dt
		if o.t > DROP_SEC:
			_remove_drop(i)
			continue
		var d := pl.global_position.distance_to(o.p) if pl and GS.hp > 0.0 else INF
		if o.t > 0.45 and d < 11.0:
			GS.add_item(o.id, o.n)
			_remove_drop(i)
			continue
		if d > 700.0: continue                       # jauh dari layar: diam
		var depth := World.depth_at(o.p)
		var pull := o.t > 0.6 and (d < 52.0 or o.magnet)
		if o.z > 0.0 or o.vz > 0.0:
			o.vz -= 420.0 * dt
			o.z += o.vz * dt
			if o.z <= 0.0:
				o.z = 0.0
				if depth > World.SHALLOW:
					o.vz = 0.0
					Bus.splash.emit(o.p, 0.2)
				else: o.vz = -o.vz * 0.4 if o.vz < -40.0 else 0.0
		elif not pull:
			var want := World.flow_at(o.p) + (World.wind * 0.12 if depth > World.SHALLOW else Vector2.ZERO)   # hanyut di arus
			o.v = o.v.lerp(want, 1.0 - exp(-dt * (3.0 if depth > World.SHALLOW else 0.8 if World.on_ice(o.p) else 9.0)))
		if pull: o.v = o.v.move_toward(o.p.direction_to(pl.global_position) * lerpf(230.0, 110.0, minf(1.0, d / 52.0)), 900.0 * dt)
		if o.v.length_squared() > 1.0: o.p = o.p + o.v * dt if pull else World.move(o.p, o.v * dt, 2.0)
		o.sink = move_toward(o.sink, 1.0 if depth > World.SHALLOW and o.z <= 0.0 else 0.0, dt * 5.0)
		o.node.position = o.p.round()
		var bob := sin(o.t * 3.2 + o.p.x * 0.1) * (1.6 if o.sink > 0.0 else 1.0)
		o.node.offset = Vector2(0, roundf(-7.0 - o.z - bob + o.sink * 3.0))
		o.node.modulate = Color(0.75, 0.9, 1.0, 0.92) if o.sink > 0.5 else Color.WHITE
		if o.t > DROP_SEC - 6.0: o.node.modulate.a = 0.35 if int(o.t * 6.0) % 2 else 1.0

func _remove_drop(i: int) -> void:
	drops[i].node.queue_free()
	drops.remove_at(i)

# ---------------------------------------------------------------- gambar
func _paint_ground() -> void:
	var sh := Art.tex("shadow", Vector2i(24, 10))
	for o in drops:
		if o.sink < 0.5: _ground.draw_texture_rect(sh, Rect2((o.p - Vector2(6, 2)).round(), Vector2(12, 5)), false, Color(1, 1, 1, 0.7))
		else:
			var w := 5.0 + sin(o.t * 4.0)
			_ground.draw_line(o.p + Vector2(-w, 1), o.p + Vector2(w, 1), Color(0.85, 0.95, 1.0, 0.4), 1.0)
	for s in shots:
		if s.kind != "wind": _ground.draw_texture_rect(sh, Rect2((s.p - Vector2(6, 2)).round(), Vector2(12, 5)), false, Color(1, 1, 1, 0.7))
