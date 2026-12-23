extends "res://actors/enemy_base.gd"
## Nakhoda Karam: putaran jangkar jarak dekat, lemparan jangkar garis lurus, panggilan arwah, semburan ombak, air pasang.
const PUTAR := 60.0
const RANTAI := 176.0
var phase := 1
var _awak := false          # giliran memanggil arwah
var _ulang := 0
var _jarak := 0.0           # ujung jangkar dari tangan
var _sudut := 0.0
var _titik: Array[Vector2] = []
var _tembak := 0.0

func setup(m: Node2D, k: String, p: Vector2, lv: int) -> void:
	super(m, k, p, lv)
	is_boss = true
	leash = 400.0

func _cols() -> int: return 8
func speed() -> float: return super() * [1.0, 1.0, 1.15, 1.3][phase]
func _voice(what: String) -> void: Sfx.play("naga" + what, global_position, -2.0, 1.25)
func _cue_name() -> String:
	return {"auman": "king_howl", "lempar": "king_crouch", "putar": "golem_raise", "ombak": "naga_inhale", "pasang": "naga_flood_up"}.get(atk, "")
func _cue_speed() -> float: return 0.8 if atk == "auman" else 1.0

func hurt(amount: float, element: String, knock: Vector2) -> void:
	super(amount, element, knock)
	if dead: return
	var ph := 3 if hp < max_hp * 0.33 else (2 if hp < max_hp * 0.66 else 1)
	if ph > phase:
		phase = ph
		_awak = true

func _status(dt: float) -> void:
	super(dt)
	if state == S.RETURN and phase > 1 and hp >= max_hp: phase = 1

func _chase(_dt: float, to: Vector2, dist: float) -> void:
	face = to.normalized()
	if _awak:
		_awak = false
		_windup("auman", 1.2, to)
	elif cd > 0.0: _go(to if dist > 110.0 else to.rotated(1.3 * _side), 0.8)
	elif dist < 58.0: _windup("putar" if randf() < 0.75 else "ombak", 0.75, to)
	elif phase >= 2 and dist < 230.0 and randf() < 0.28: _windup("pasang", 1.0, to)
	elif dist < 125.0 and randf() < 0.45: _windup("ombak", 0.85, to)
	elif dist < RANTAI + 10.0:
		_ulang = phase - 1
		_windup("lempar", 0.75, to)
	else: _go(to)

func _windup(name_: String, dur: float, dir: Vector2) -> void:
	super(name_, dur, dir)
	match name_:
		"putar": _tele = {"type": "circle", "at": [position], "r": PUTAR}
		"lempar": _tele = {"type": "line", "len": RANTAI, "w": 13.0}
		"ombak": _tele = {"type": "cone", "ang": 0.62, "r": 135.0}
		"pasang":
			var pp: Vector2 = mgr.player_pos()
			_titik = [pp]
			for k in phase + 1: _titik.append(pp + Vector2.from_angle(randf() * TAU) * randf_range(46.0, 92.0))
			_tele = {"type": "circle", "at": _titik, "r": 32.0}

func _windup_step(_dt: float, to: Vector2) -> void:
	if atk == "putar": _tele.at = [position]
	elif atk != "pasang" and t > t0 * 0.4: aim = to.normalized()     # arah terkunci di 40 persen terakhir
	face = aim

func _attack_start(_to_: Vector2) -> void:
	match atk:
		"auman":
			t = 0.6
			Bus.shake.emit(5.0)
			mgr.summon("arwah", position, 1 + phase, maxi(1, level - 3))
		"putar":
			t = 0.9
			_sudut = aim.angle()
			_tele = {"type": "circle", "at": [position], "r": PUTAR}      # wilayah sapuan tetap terlihat selama berputar
			Sfx.play("king_claw", global_position, 0.0, 0.7)
		"lempar":
			t = 0.7
			Sfx.play("king_lunge", global_position)
		"ombak":
			t = 0.75
			_tembak = 0.0
			Bus.shake.emit(4.0)
			Sfx.play("naga_rush", global_position, -3.0, 1.2)
		"pasang":
			t = 0.4
			Bus.shake.emit(6.0)
			Sfx.play("naga_flood", _titik[0])
			for p in _titik:
				_sim("add_water", [p, 30.0, 0.35])
				Bus.splash.emit(p, 1.8)
				Bus.explosion.emit(p, 32.0, "air")
				if not hit_done: hit_done = _strike(32.0, 1.0, "phys", p)

func _attack_step(dt: float, to: Vector2) -> void:
	match atk:
		"putar":
			want = to.normalized() * speed() * 0.55
			_sudut += dt * TAU * 1.7
			_tele.at = [position]
			if not hit_done and _strike(PUTAR, 1.15):
				hit_done = true
				Bus.shake.emit(5.0)
		"lempar":
			var f := 1.0 - t / 0.7
			_jarak = RANTAI * (sin(minf(f / 0.45, 1.0) * PI * 0.5) if f < 0.5 else 1.0 - (f - 0.5) * 2.0)
			if not hit_done and f < 0.6 and _strike(13.0, 1.25, "phys", global_position + aim * _jarak):
				hit_done = true
				Bus.shake.emit(5.0)
		"ombak":
			_tembak -= dt
			if _tembak <= 0.0:
				_tembak = 0.09
				_shoot("water", aim.rotated(randf_range(-0.55, 0.55)), 0.45, global_position + aim * 14.0 + World.naik(Vector2(0, -16)), true)
				_sim("add_water", [position + aim.rotated(randf_range(-0.5, 0.5)) * randf_range(40.0, 125.0), 16.0, 0.12])

func _attack_end() -> void:
	_jarak = 0.0
	if atk == "lempar" and _ulang > 0:
		_ulang -= 1
		_windup("lempar", 0.5, mgr.player_pos() - position)
		return
	cd = [0.0, 1.5, 1.2, 0.85][phase] * randf_range(0.85, 1.2)
	_side = -_side
	_to(S.RETREAT, 0.55 if phase == 3 else 0.8)

func _on_death() -> void:
	_dying = 2.0
	Bus.shake.emit(8.0)
	Bus.explosion.emit(global_position, 44.0, "air")
	Bus.splash.emit(position, 2.0)
	mgr.scatter(self)

func _frame() -> int:
	if dead: return 0
	if state == S.WINDUP: return 7 if atk in ["auman", "ombak", "pasang"] else 4
	if state == S.ATTACK: return {"putar": 6, "lempar": 5}.get(atk, 7)
	return super()

func _tint() -> Color:
	var c := super()
	return Color(1.25, 0.85, 0.85) if phase == 3 and c == Color.WHITE else c

func _draw_body() -> void:
	if dead:      # tenggelam pelan ke dalam lumpur sambil memudar
		_draw_sprite(Vector2(sin(_dying * 9.0) * 1.5, -6.0 * (2.0 - _dying)), 0, 0, Color(0.7, 1.0, 1.1, clampf(_dying / 1.6, 0.0, 1.0)))
		return
	var di_belakang := atk == "putar" and state == S.ATTACK and sin(_sudut) < 0.0
	if di_belakang: _jangkar(_sudut, 42.0)
	_draw_sprite(Vector2.ZERO, _frame(), 0, _tint())
	if state == S.ATTACK and atk == "putar" and not di_belakang: _jangkar(_sudut, 42.0)
	elif state == S.ATTACK and atk == "lempar": _jangkar(aim.angle(), maxf(_jarak - 20.0, 4.0))
	if state == S.WINDUP and atk == "auman":
		for k in 3:
			var f := fposmod((t0 - t) * 1.5 + k / 3.0, 1.0)
			draw_arc(Vector2(0, -44), 8.0 + 60.0 * f, 0, TAU, 28, Color(0.6, 1.0, 0.9, 0.6 * (1.0 - f)), 1.0)

## Mata rantai dari tangan lalu jangkarnya; alasnya sedikit pipih karena pandangan miring.
func _jangkar(a: float, jarak: float) -> void:
	var v := Vector2.from_angle(a) * Vector2(1.0, 0.85)
	var o := Vector2(0, -24).lerp(Vector2(0, -8), clampf(jarak / RANTAI, 0.0, 1.0))
	for k in range(8, int(jarak), 5):
		var q := (o + v * k).round()
		draw_rect(Rect2(q - Vector2(1.5, 1.5), Vector2(3, 3)), Color("1c1a38"))
		draw_rect(Rect2(q - Vector2(0.5, 0.5), Vector2(2, 1) if k % 2 else Vector2(1, 2)), Color("8c82a4"))
	draw_set_transform((o + v * jarak).round(), v.angle())
	draw_texture(Art.tex("karam_jangkar", Vector2i(32, 28)), Vector2(-5, -14), _tint())
	draw_set_transform(Vector2.ZERO)
