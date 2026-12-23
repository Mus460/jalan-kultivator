extends "res://actors/musuh/bos_kabut.gd"
## Bayu, Pedang Pertama. Tebasan beruntun, terjangan lurus, sabit bulan, dan tangkisan singkat yang dibalas
## bila dipukul pedang (jurus unsur tetap tembus). Kalah = berlutut, lalu pergi dalam asap.
var _combo := 0          # dibaca pantau.gd untuk arah busur tebasan
var _sisa := 0
var _tangkis_cd := 4.0

func speed() -> float: return super() * [1.0, 1.0, 1.1, 1.2][phase]

func hurt(amount: float, element: String, knock: Vector2) -> void:
	if state == S.ATTACK and atk == "tangkis" and element == "phys" and _kalah < 0.0:
		Sfx.play("parry", global_position)
		var v := _vfx()
		if v: v.muat(v.L.ATAS, v.J.BINTANG, global_position + World.naik(Vector2(0, -14)) + face * 8.0, 20.0, 0.22, v.Pal.BAJA, 0.0, 0.3, 8.0)
		_sisa = 0
		_windup("kilat", 0.42, mgr.player_pos() - position)
		return
	super(amount, element, knock)

func _chase(dt: float, to: Vector2, dist: float) -> void:
	face = to.normalized()
	_tangkis_cd -= dt
	if _ganti:
		_ganti = false
		_windup("sabit", 0.9, to)
	elif cd > 0.0:
		if dist < 46.0: _go(-to.rotated(0.8 * _side), 0.9)
		else: _go(to if dist > 105.0 else to.rotated(1.4 * _side), 1.0 if dist > 105.0 else 0.6)
	elif dist < 42.0:
		if _tangkis_cd <= 0.0:
			_tangkis_cd = randf_range(6.0, 9.0) - phase
			_windup("tangkis", 0.32, to)
		else:
			_combo = 0
			_windup("tebas", 0.42, to)
	elif phase >= 2 and dist < 170.0 and randf() < 0.35 and los(position + to): _windup("sabit", 0.7, to)
	elif dist < 175.0 and los(position + to):
		_sisa = phase - 1
		_windup("kilat", 0.6, to)
	else: _go(to)

func _windup(name_: String, dur: float, dir: Vector2) -> void:
	super(name_, dur, dir)
	match name_:
		"tebas": _tele = {"type": "cone", "ang": 1.0, "r": 42.0}
		"kilat": _tele = {"type": "line", "len": 150.0, "w": 9.0}
		"sabit": _tele = {"type": "cone", "ang": 0.34 if phase == 1 else 0.55, "r": 130.0}

func _cue_name() -> String: return {"tebas": "rogue_draw" if t0 > 0.3 else "rogue_ready", "kilat": "rogue_ready", "sabit": "rogue_focus"}.get(atk, "")
func _voice(what: String) -> void: if what != "_die": super(what)

func _windup_step(_dt: float, to: Vector2) -> void:
	if t > t0 * 0.45: aim = to.normalized()      # paruh kedua terkunci, bisa dihindari
	face = aim

func _attack_start(to: Vector2) -> void:
	match atk:
		"tebas":
			t = 0.18
			vel = aim * 120.0
			Sfx.play("slash", global_position)
			if to.normalized().dot(aim) > 0.4: _strike(42.0, 0.7)
		"kilat":
			t = 0.32
			vel = aim * 430.0
			Sfx.play("dash", global_position)
		"sabit":
			t = 0.35
			Sfx.play("slash", global_position)
			var n := 3 if phase == 1 else 5
			for k in n: _shoot("wind", aim.rotated((k - (n - 1) * 0.5) * 0.24), 0.7)
		"tangkis":
			t = 0.85
			Sfx.play("rogue_ready", global_position)

func _attack_step(_dt: float, to: Vector2) -> void:
	if atk == "kilat":
		want = aim * 430.0
		if not hit_done and _strike(radius + 7.0, 1.0):
			hit_done = true
			Bus.shake.emit(3.0)
	elif atk == "tangkis": face = to.normalized()

func _attack_end() -> void:
	var to: Vector2 = mgr.player_pos() - position
	if atk == "tebas" and _combo < 1 + phase and to.length() < 62.0:
		_combo += 1
		return _windup("tebas", 0.26, to)
	if atk == "kilat" and _sisa > 0:
		_sisa -= 1
		return _windup("kilat", 0.44, to)
	cd = [0.0, 1.5, 1.2, 0.95][phase] * randf_range(0.85, 1.2)
	_side = -_side
	_to(S.RETREAT, 0.45)

func _menyerah() -> void:
	face = position.direction_to(mgr.player_pos())
	Sfx.play("parry", global_position, -4.0, 0.7)

# ---------------------------------------------------------------- gambar
func _draw_body() -> void:
	var row := 2 if absf(muka().x) >= absf(muka().y) else (0 if muka().y > 0.0 else 1)
	var balik := row == 2 and muka().x < 0.0
	var col := int(_anim) % 4 if vel.length_squared() > 60.0 else 0
	if _kalah >= 0.0 or dead: col = 6
	elif state == S.WINDUP or state == S.ATTACK and atk == "tangkis": col = 4
	elif state == S.ATTACK: col = 5
	elif stun_t > 0.0: col = 7
	if vel.length() > 220.0 and col != 6:
		for k in 4: _draw_sprite(-World.layar(vel) * 0.018 * (k + 1), col, row, Color(0.6, 0.78, 1.3, 0.42 - k * 0.09), balik)
	_draw_sprite(Vector2.ZERO, col, row, _tint(), balik)
	if atk == "tangkis" and state in [S.WINDUP, S.ATTACK]:      # busur perak: jangan dipukul pedang sekarang
		var a := muka().angle()
		var kuat := 1.0 if state == S.ATTACK else 0.45
		draw_arc(Vector2(0, -13), 17.0, a - 1.0, a + 1.0, 14, Color(0.92, 0.97, 1.0, 0.95 * kuat), 2.0)
		draw_arc(Vector2(0, -13), 20.0, a - 0.7, a + 0.7, 12, Color(0.55, 0.72, 1.0, 0.7 * kuat), 1.0)
