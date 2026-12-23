extends "res://actors/enemy_base.gd"
## Naga Banjir: kepala digerakkan AI, 18 ruas mengikuti sebagai rantai Verlet (kelembaman + arus).
const SEGS := 18
const GAP := 12.0
var phase := 1
var storm_cast := false
var pts := PackedVector2Array()
var old := PackedVector2Array()
var _spr: Array[Sprite2D] = []
var _touch := 0.0
var _spray := 0.0
var _sweep := 0.0
var _wave := 0.0
var _spots: Array = []
var _bolt := 6.0
var _boom := 0.0
var _flip := 0.0

func setup(m: Node2D, k: String, p: Vector2, lv: int) -> void:
	super(m, k, p, lv)
	is_boss = true
	swims = true
	leash = 560.0
	y_sort_enabled = true       # tiap ruas ikut urutan kedalaman sendiri
	for i in SEGS:
		pts.append(p - Vector2(GAP * (i + 1), 0))
		var s := Sprite2D.new()
		s.texture = Art.tex("naga_tail" if i == SEGS - 1 else "naga_body", Vector2i(24, 24))
		s.scale = Vector2.ONE * _girth(i)
		_spr.append(s)
		add_child(s)
	old = pts.duplicate()

func _girth(i: int) -> float: return 1.0 if i < 9 else lerpf(1.0, 0.55, (i - 9) / float(SEGS - 9))

func speed() -> float: return super() * [1.0, 1.0, 1.12, 1.25][phase]

func _bad_water(w: float) -> bool: return w < 0.2 and in_water and state != S.CHASE
func _bad(p: Vector2) -> bool: return World.blocked(p, true) or World.wall[World.idx(p)] > 0.0 or _bad_water(World.depth_at(p))

func _move(delta: Vector2) -> Vector2:
	# Terlalu besar untuk pohon & tebing kecil; hanya bangunan, tepi peta, dan dinding bumi menahannya.
	var p := World.move(position, delta, 7.0, true)
	if World.wall[World.idx(p)] > 0.0 and World.wall[World.idx(position)] <= 0.0: return position
	return p

func step(dt: float) -> void:
	super(dt)
	if not dead or _dying > 0.0: _chain_step(dt)

func hurt(amount: float, element: String, knock: Vector2) -> void:
	super(amount, element, knock)
	if dead: return
	phase = maxi(phase, 3 if hp < max_hp * 0.3 else (2 if hp < max_hp * 0.65 else 1))

func hit_dist(p: Vector2) -> float:
	var best := p.distance_to(global_position + Vector2(0, -12)) - radius
	for i in SEGS: best = minf(best, p.distance_to(pts[i] + Vector2(0, -6)) - 10.0 * _girth(i))
	return maxf(0.0, best)

# ---------------------------------------------------------------- rantai
func _chain_step(dt: float) -> void:
	_wave += dt * (2.0 + vel.length() * 0.03)
	var frozen := freeze_t > 0.0
	for i in SEGS:
		var p := pts[i]
		var v := (p - old[i]) * (0.6 if frozen else 0.86)
		old[i] = p
		if not frozen:
			v += World.flow_at(p) * dt * 0.25
			var ahead := position if i == 0 else pts[i - 1]
			v += (ahead - p).orthogonal().normalized() * sin(_wave * 2.0 - i * 0.75) * 0.22   # liukan
		pts[i] = p + v.limit_length(9.0)
	for it in 4:
		var prev := position
		for i in SEGS:
			var g := GAP * (0.35 + 0.65 * _girth(i))
			var dv := pts[i] - prev
			var l := maxf(dv.length(), 0.01)
			if i == 0: pts[i] = prev + dv / l * g
			else:
				var c := dv / l * (l - g)
				pts[i] -= c * 0.75
				pts[i - 1] += c * 0.25
			prev = pts[i]
	# Pastikan rantai tak pernah putus walau kepala menerjang.
	var prv := position
	for i in SEGS:
		var g2 := GAP * (0.35 + 0.65 * _girth(i))
		var dv2 := pts[i] - prv
		if dv2.length() > g2 * 1.08: pts[i] = prv + dv2.normalized() * g2 * 1.08
		prv = pts[i]
	var tint := _tint()
	prv = position
	for i in SEGS:
		var s := _spr[i]
		var p2 := pts[i]
		var hump := sin(_wave - i * 0.7)
		var wetseg := World.depth_at(p2) > World.SHALLOW
		s.position = World.layar(p2 - position)
		s.offset = Vector2(0, roundf(-10.0 - (4.0 * hump if wetseg else 1.5 * hump))) / s.scale
		s.rotation = 0.0
		if i == SEGS - 1:
			s.rotation = World.layar(prv - p2).angle()
			s.offset = Vector2(0, -6).rotated(-s.rotation) / s.scale
		else: s.flip_h = World.layar(prv - p2).x < 0.0
		# ruas di bawah permukaan tampak biru samar
		var c := tint
		if wetseg and hump < -0.1: c = c * Color(0.45, 0.7, 0.95, lerpf(0.75, 0.42, clampf(-hump, 0.0, 1.0)))
		if dead: c.a *= clampf((_dying - (SEGS - i) * 0.05) * 3.0, 0.0, 1.0)
		s.modulate = c
		prv = p2

# ---------------------------------------------------------------- AI
func _status(dt: float) -> void:
	super(dt)
	_touch -= dt
	wet_t = maxf(wet_t, 0.1)
	if state == S.RETURN and hp >= max_hp:
		phase = 1
		storm_cast = false
	if state < S.CHASE or state == S.RETURN or freeze_t > 0.0: return
	if _touch <= 0.0 and mgr.player_ok():
		var pp: Vector2 = mgr.player_pos()
		for i in range(0, SEGS, 2):
			if pp.distance_squared_to(pts[i]) < 170.0 and _strike(12.0, 0.45, "phys", pts[i]):
				_touch = 0.9
				break
	if phase >= 3 and storm_cast:            # badai ikut menyambar
		_bolt -= dt
		if _bolt <= 0.0:
			_bolt = randf_range(3.5, 6.0)
			_cast("petir", mgr.player_pos() + mgr.player_vel() * 0.4 + Vector2.from_angle(randf() * TAU) * randf_range(10, 45), 0.8)

func _chase(_dt: float, to: Vector2, dist: float) -> void:
	if phase >= 2 and not storm_cast: _windup("badai", 1.6, to)
	elif cd <= 0.0 and dist < 185.0:
		var r := randf()
		if r < 0.38: _windup("terjang", 0.85, to)
		elif r < 0.72: _windup("semburan", 0.8, to)
		else: _windup("banjir", 1.1, to)
	else:
		# Berenang melingkari mangsa; tetap di air bila bisa.
		var orbit := to.normalized().rotated(PI * 0.5 * _side) * 1.0 + to.normalized() * clampf((dist - 105.0) / 45.0, -1.0, 1.0)
		if not in_water: orbit += position.direction_to(home) * 1.6      # terdampar setelah menerjang: kembali ke air
		_flip -= _dt
		if _flip <= 0.0 and in_water and World.depth_at(position + orbit.normalized() * 34.0) < 0.15 and dist < 150.0:
			_side = -_side      # tepi pantai: balik arah kitaran
			_flip = 1.5
		_go(orbit)
		if want != Vector2.ZERO: face = face.slerp(want.normalized(), 0.12) if face.dot(want) > -0.9 * want.length() else want.normalized()

func _windup(name_: String, dur: float, dir: Vector2) -> void:
	super(name_, dur / (1.2 if phase == 3 else 1.0), dir)
	match name_:
		"terjang": _tele = {"type": "line", "len": 240.0, "w": 15.0}
		"semburan": _tele = {"type": "cone", "ang": 0.5, "r": 170.0}
		"banjir":
			var pp: Vector2 = mgr.player_pos()
			_spots = [pp]
			for k in phase + 1: _spots.append(pp + Vector2.from_angle(randf() * TAU) * randf_range(45, 95))
			_tele = {"type": "circle", "at": _spots, "r": 34.0}

func _cue_name() -> String:
	return {"terjang": "naga_rush_up", "semburan": "naga_inhale", "banjir": "naga_flood_up", "badai": "naga_storm"}[atk]
func _cue_speed() -> float: return 1.2 if phase == 3 else 1.0

func _windup_step(_dt: float, to: Vector2) -> void:
	if atk != "banjir" and t > t0 * 0.35: aim = to.normalized()
	face = aim
	want = -aim * 18.0 if atk == "terjang" else Vector2.ZERO

func _attack_start(_to_: Vector2) -> void:
	match atk:
		"terjang":
			t = 0.7
			vel = aim * 340.0
			Sfx.play("naga_rush", global_position)
		"semburan":
			t = 1.5
			_hold("naga_spray")
			_spray = 0.0
			_sweep = -0.5 * _side
		"banjir":
			t = 0.5
			Sfx.play("naga_flood", _spots[0])
			Bus.shake.emit(6.0)
			for p: Vector2 in _spots:
				_sim("add_water", [p, 40.0, 0.55])
				Bus.splash.emit(p, 2.0)
				Bus.explosion.emit(p, 34.0, "air")
				if mgr.player_pos().distance_to(p) < 36.0 and not hit_done: hit_done = _strike(36.0, 0.9, "phys", p)
		"badai":
			t = 0.6
			storm_cast = true
			Bus.shake.emit(8.0)
			Sfx.play("thunder", global_position)
			var w := get_tree().get_first_node_in_group("weather")
			if w: w.force("badai", 90.0)

func _attack_step(dt: float, _to_: Vector2) -> void:
	match atk:
		"terjang":
			want = aim * 330.0
			face = aim
			if not hit_done and _strike(radius + 7.0, 1.3):
				hit_done = true
				Bus.shake.emit(6.0)
			if bumped:                        # menabrak bangunan / dinding bumi: pusing
				Bus.shake.emit(6.0)
				Sfx.play("quake", global_position)
				_to(S.RETREAT, 0.1)
				stun_t = 2.5
		"semburan":
			_sweep += dt * 0.67 * _side
			face = aim.rotated(_sweep)
			_spray -= dt
			if _spray <= 0.0:
				_spray = 0.13
				_shoot("water", face, 0.4, _mouth(), true)
				if randf() < 0.45: _sim("add_water", [position + face * randf_range(50.0, 160.0), 18.0, 0.18])

func _attack_end() -> void:
	cd = [0.0, 1.9, 1.5, 1.0][phase] * randf_range(0.85, 1.2)
	if randf() < 0.4: _side = -_side
	_to(S.CHASE)

func _mouth() -> Vector2: return global_position + face * 22.0 + World.naik(Vector2(0, -16))

func _on_death() -> void:
	_dying = 2.4
	Bus.shake.emit(10.0)
	var w := get_tree().get_first_node_in_group("weather")
	if w and storm_cast: w.force("cerah", 60.0)

func _death_step(dt: float) -> void:
	_boom -= dt
	if _boom <= 0.0:
		_boom = 0.13
		var i := clampi(int((_dying / 2.4) * SEGS), 0, SEGS - 1)
		Bus.explosion.emit(pts[i], 20.0, "air")
		Bus.splash.emit(pts[i], 1.2)

func _draw_shadow() -> void: pass
func _top() -> float: return -44.0

func _draw_body() -> void:
	var open := state == S.WINDUP or state == S.ATTACK
	var flip := muka().x < 0.0
	var ang := clampf((Vector2(absf(muka().x), muka().y)).angle(), -0.75, 0.75)
	var tint := _tint()
	if dead: tint.a = clampf(_dying, 0.0, 1.0)
	if phase == 3 and tint == Color.WHITE: tint = Color(1.25, 0.9, 1.0)
	var sway := roundf(sin(_wave) * 1.5)
	if in_water: draw_arc(Vector2(0, -1), 15.0 + sway, 0.1, PI - 0.1, 14, Color(0.85, 0.95, 1.0, 0.6), 1.0)
	draw_set_transform(Vector2(0, -16 + sway), -ang if flip else ang, Vector2(-1.0 if flip else 1.0, 1.0))
	draw_texture_rect_region(_tex, Rect2(-20, -22, 48, 40), Rect2(48 if open else 0, 0, 48, 40), tint)
	draw_set_transform(Vector2.ZERO)
	if state == S.WINDUP:
		var c: Color = {"badai": ELEM_COL.petir, "terjang": TELE}.get(atk, Color("7fc8ff"))
		var k := 1.0 - t / t0
		var m := World.layar(_mouth() - position)
		draw_circle(m, 3.0 + 9.0 * k, Color(c, 0.25))
		draw_circle(m, 1.0 + 4.0 * k, Color(c, 0.8))
