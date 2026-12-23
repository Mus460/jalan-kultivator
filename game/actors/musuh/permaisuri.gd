extends "res://actors/enemy_base.gd"
## Permaisuri Beku: hujan tombak es, cincin beku bercelah, badai yang mendorong, serpih, sabetan tongkat.
## Setengah darah: topengnya pecah, ia bangkit, semuanya lebih rapat, dan ia memecah diri jadi tiruan es.
## Jenis "tiruan_es" memakai skrip yang sama: hanya serpih dan sabetan, hancur sendiri.
const CELAH := 0.34         # setengah lebar celah cincin, radian
const CINCIN_R := 215.0
var phase := 1
var _bangkit := false
var _sisa := 0              # gelombang tombak yang masih menyusul
var _titik: Array[Vector2] = []
var _celah: Array[float] = []
var _r := 0.0
var _peluru := 0.0
var _tiruan_cd := 4.0
var _umur := 14.0
var _lalu := ""

func setup(m: Node2D, k: String, p: Vector2, lv: int) -> void:
	super(m, k, p, lv)
	is_boss = k == "permaisuri"
	leash = 330.0 if is_boss else 700.0
	if not is_boss: phase = 2

func speed() -> float: return super() * (1.2 if phase == 2 else 1.0)
func _voice(what: String) -> void: Sfx.play("spirit_die" if what == "_die" else "ice", global_position, -3.0, 0.8 if what == "_die" else 1.25)

func hurt(amount: float, element: String, knock: Vector2) -> void:
	super(amount, element, knock)
	if is_boss and not dead and phase == 1 and hp < max_hp * 0.5:
		phase = 2
		_bangkit = true

func _status(dt: float) -> void:
	super(dt)
	_tiruan_cd -= dt
	if is_boss:
		if state == S.RETURN and hp >= max_hp: phase = 1
		return
	_umur -= dt
	if _umur <= 0.0 and not dead: die(false)

func _chase(_dt: float, to: Vector2, dist: float) -> void:
	face = to.normalized()
	if _bangkit:
		_bangkit = false
		_windup("bangkit", 1.7, to)
	elif cd > 0.0:
		if dist < 75.0: _go(-to.rotated(0.8 * _side), 0.9)
		elif dist > 150.0: _go(to)
		else: _go(to.rotated(PI * 0.5 * _side), 0.7)
	elif dist < 50.0 and (_lalu != "sabet" or not is_boss): _windup("sabet", 0.55, to)
	elif not is_boss:
		if dist < 190.0: _windup("serpih", 0.8, to)
		else: _go(to)
	elif dist > 240.0: _go(to)
	elif phase == 2 and _tiruan_cd <= 0.0: _windup("tiruan", 1.0, to)
	else:
		var pilihan := ["tombak", "tombak", "cincin", "badai_salju", "serpih"].filter(func(a: String) -> bool: return a != _lalu)
		var a: String = pilihan.pick_random()
		_sisa = phase if a == "tombak" else 0
		_windup(a, {"tombak": 1.05, "cincin": 1.2, "badai_salju": 1.0, "serpih": 0.65}[a], to)

func _windup(name_: String, dur: float, dir: Vector2) -> void:
	super(name_, dur, dir)
	_lalu = name_
	match name_:
		"sabet": _tele = {"type": "cone", "ang": 1.2, "r": 58.0}
		"serpih": _tele = {"type": "cone", "ang": 0.55 if phase == 1 else 0.8, "r": 150.0}
		"badai_salju": _tele = {"type": "cone", "ang": 0.9, "r": 230.0}
		"tombak":
			var pp: Vector2 = mgr.player_pos()
			_titik = [pp, pp + (mgr.player_vel() as Vector2) * 0.55]
			for k in 4 + phase * 2: _titik.append(pp + Vector2.from_angle(k * TAU / (4 + phase * 2) + randf() * 0.7) * randf_range(44.0, 104.0))
			_tele = {"type": "circle", "at": _titik.duplicate(), "r": 21.0}
		"cincin", "bangkit":
			_celah.clear()
			var a := randf() * TAU
			for k in 3: _celah.append(a + k * TAU / 3.0 + randf_range(-0.25, 0.25))
			_tele = {"type": "circle", "at": [position], "r": 46.0}

func _cue_name() -> String:
	return {"sabet": "king_snarl", "badai_salju": "wind", "bangkit": "roar"}.get(atk, "ice_cast")
func _cue_speed() -> float: return {"cincin": 0.8, "bangkit": 1.2}.get(atk, 1.0)

func _windup_step(_dt: float, to: Vector2) -> void:
	if atk in ["serpih", "badai_salju"] or atk == "sabet" and t > t0 * 0.5: aim = to.normalized()
	face = aim

func _attack_start(to: Vector2) -> void:
	match atk:
		"sabet":
			t = 0.25
			vel = aim * 120.0
			Sfx.play("slash", global_position, 0.0, 0.8)
			if to.normalized().dot(aim) > 0.3: _strike(60.0, 0.95, "es")
		"serpih":
			t = 0.3
			var n := 3 if not is_boss else 3 + phase * 2
			for k in n: _shoot("ice", aim.rotated((k - (n - 1) * 0.5) * 0.24), 0.6, Vector2.INF, k > 0)
		"tombak":
			t = 0.35
			for p in _titik:
				Bus.explosion.emit(p, 21.0, "es")
				if not hit_done and _strike(19.0, 0.95, "es", p): hit_done = true
			Bus.shake.emit(3.0)
		"badai_salju":
			t = 2.6
			_peluru = 0.35
			_hold("wind", 0.8)
			get_tree().call_group("weather", "force", "salju", 25.0)
		"cincin", "bangkit":
			t = 1.9
			_r = 14.0
			Bus.explosion.emit(global_position, 44.0, "es")
			Bus.shake.emit(9.0 if atk == "bangkit" else 5.0)
			_strike(46.0, 0.8, "es")
			hit_done = false
		"tiruan":
			t = 0.4
			_tiruan_cd = 19.0
			var tempat_: Array[Vector2] = [position]
			for k in 12:
				var p := home + Vector2.from_angle(randf() * TAU) * randf_range(45.0, 105.0)
				if tempat_.size() < 3 and not World.blocked(p) and tempat_.all(func(q: Vector2) -> bool: return q.distance_to(p) > 50.0): tempat_.append(p)
			tempat_.shuffle()
			Bus.explosion.emit(global_position, 26.0, "es")
			position = tempat_[0]
			for p in tempat_.slice(1):
				var e: Node2D = mgr.spawn("tiruan_es", p, level)
				e.provoke()
				e.cd = randf_range(0.6, 1.4)
			for p in tempat_: Bus.explosion.emit(p, 26.0, "es")

func _attack_step(dt: float, to: Vector2) -> void:
	var pl: Node2D = mgr.player
	match atk:
		"badai_salju":
			if to.length() < 270.0 and mgr.player_ok(): pl.set("vel", mgr.player_vel() + to.normalized() * 620.0 * dt)
			_peluru -= dt
			if _peluru <= 0.0:
				_peluru = 0.34 if phase == 1 else 0.24
				_shoot("ice", to.rotated(randf_range(-0.5, 0.5)), 0.5)
		"cincin", "bangkit":
			_r += (CINCIN_R - 14.0) / 1.9 * dt
			if hit_done or absf(to.length() - _r) > 7.0: return
			for a in _celah:
				if absf(angle_difference(to.angle(), a)) < CELAH: return
			hit_done = _strike(_r + 4.0, 1.1, "es")

func _attack_end() -> void:
	if atk == "tombak" and _sisa > 1:
		_sisa -= 1
		_windup("tombak", 0.75, mgr.player_pos() - position)
		return
	cd = {"sabet": 0.9, "serpih": 1.1, "badai_salju": 1.5}.get(atk, 1.3) * randf_range(0.85, 1.2) * (1.0 if phase == 1 else 0.7) * (1.0 if is_boss else 1.8)
	_side = -_side
	_to(S.RETREAT, 0.5)

func _on_death() -> void:
	Bus.explosion.emit(global_position, 20.0 if not is_boss else 46.0, "es")
	if not is_boss: return
	_dying = 1.8
	Bus.shake.emit(8.0)
	for e in mgr.list.duplicate():
		if is_instance_valid(e) and e.kind == "tiruan_es": e.die(false)

func _frame() -> int:
	if dead or stun_t > 0.0: return 7
	if state == S.WINDUP: return 4 if atk in ["tombak", "serpih", "sabet"] else 6
	if state == S.ATTACK: return 5 if atk in ["tombak", "serpih", "sabet"] else 6
	return int(Time.get_ticks_msec() * 0.005 + home.x) % 4

func _draw_body() -> void:
	if atk in ["cincin", "bangkit"] and (state == S.WINDUP or state == S.ATTACK) and not dead: _draw_cincin()
	var c := _tint()
	if not is_boss and c == Color.WHITE: c = Color(0.62, 0.9, 1.25, 0.72)
	_draw_sprite(Vector2.ZERO, _frame(), 0 if phase == 1 or not is_boss else 1, c)
	if dead: return
	if state == S.WINDUP:      # hawa dingin berkumpul di ujung tongkat
		var k := 1.0 - t / t0
		var u := Vector2((14.0 if _frame() == 4 else 15.0) * (-1.0 if face.x < 0.0 else 1.0), -55.0)
		for q in 6:
			var a := q * TAU / 6.0 + k * 3.0
			draw_line((u + Vector2.from_angle(a) * (2.0 + 5.0 * k)).round(), (u + Vector2.from_angle(a) * (4.0 + 12.0 * k)).round(), Color(0.72, 0.95, 1.0, 0.85), 1.0)
		draw_circle(u, 1.0 + 3.5 * k, Color(0.72, 0.95, 1.0, 0.5))
		draw_circle(u, 1.0 + 1.5 * k, Color.WHITE)
	elif state == S.ATTACK and atk == "sabet":
		var k := 1.0 - t / t0
		var luar := PackedVector2Array()
		var dalam := PackedVector2Array()
		for q in 13:
			var v := Vector2.from_angle(aim.angle() - 1.2 + 2.4 * q / 12.0)
			luar.append(Vector2(0, -10) + v * 58.0)
			dalam.append(Vector2(0, -10) + v * (56.0 - 15.0 * sin(PI * q / 12.0) * (1.0 - k)))
		dalam.reverse()
		for q in 12: draw_colored_polygon(PackedVector2Array([luar[q], luar[q + 1], dalam[11 - q], dalam[12 - q]]), Color(0.78, 0.96, 1.0, 0.85 * (1.0 - k)))

## Cincin jarum es; tiga celahnya sudah terlihat sebagai jalur aman sejak ancang-ancang.
func _draw_cincin() -> void:
	if state == S.WINDUP:
		var k := 1.0 - t / t0
		for a in _celah:
			var r := 30.0 + (CINCIN_R - 30.0) * minf(1.0, k * 2.0)
			var baji := PackedVector2Array([Vector2.from_angle(a - CELAH) * 26.0])
			for q in 7: baji.append(Vector2.from_angle(a + CELAH * (q / 3.0 - 1.0)) * r)
			baji.append(Vector2.from_angle(a + CELAH) * 26.0)
			draw_colored_polygon(baji, Color(0.6, 1.0, 0.8, 0.22))
			for s: float in [-CELAH, CELAH]: draw_line(Vector2.from_angle(a + s) * 26.0, Vector2.from_angle(a + s) * r, Color(0.8, 1.0, 0.88, 0.95), 1.0)
		return
	var n := maxi(12, int(_r * 0.62))
	for k in n:
		var a := k * TAU / n
		if _celah.any(func(c: float) -> bool: return absf(angle_difference(a, c)) < CELAH): continue
		var p := (Vector2.from_angle(a) * _r).round()
		var tinggi := 16.0 + (k * 5) % 8
		draw_colored_polygon(PackedVector2Array([p + Vector2(-6, 2), p + Vector2(0, -tinggi - 2), p + Vector2(6, 2)]), Color("142650"))
		draw_colored_polygon(PackedVector2Array([p + Vector2(-4.5, 1), p + Vector2(0, -tinggi), p + Vector2(0.5, 1)]), Color("f2ffff"))
		draw_colored_polygon(PackedVector2Array([p + Vector2(0.5, 1), p + Vector2(0, -tinggi), p + Vector2(4.5, 1)]), Color("57a3d6"))
