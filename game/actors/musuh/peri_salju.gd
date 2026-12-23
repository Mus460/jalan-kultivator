extends "res://actors/enemy_base.gd"
## Peri salju: kebalikan roh api. Menjaga jarak, melempar serpih es, menukik bila didekati, membekukan air di bawahnya.
var _jejak := 0.0

func _fireproof() -> bool: return false

func _chase(dt: float, to: Vector2, dist: float) -> void:
	face = to.normalized()
	_jejak -= dt
	if _jejak <= 0.0:
		_jejak = 0.5
		if World.water[World.idx(position)] > World.SHALLOW: _sim("freeze", [position, 10.0, 6.0])
	if cd <= 0.0 and dist < 58.0: _windup("tukik", 0.5, to)
	elif cd <= 0.0 and dist < 170.0 and los(position + to): _windup("serpih", 0.6, to)
	elif dist > 110.0: _go(to)
	elif dist < 60.0: _go(-to.rotated(0.6 * _side))
	else: _go(to.rotated(1.4 * _side), 0.8)

func _windup(name_: String, dur: float, dir: Vector2) -> void:
	super(name_, dur, dir)
	if name_ == "tukik": _tele = {"type": "line", "len": 96.0, "w": 7.0}

func _cue_name() -> String: return "ice_cast" if atk == "serpih" else "spirit_charge"

func _windup_step(_dt: float, to: Vector2) -> void:
	if atk == "serpih" or t > t0 * 0.45: aim = to.normalized()
	face = aim

func _attack_start(_to_: Vector2) -> void:
	if atk == "tukik":
		t = 0.36
		vel = aim * 265.0
		Sfx.play("spirit_dash", global_position, 0.0, 1.2)
	else:
		for k in 3: _shoot("ice", aim.rotated((k - 1) * 0.22), 0.55, Vector2.INF, k > 0)

func _attack_step(_dt: float, _to_: Vector2) -> void:
	if atk != "tukik": return
	want = aim * 205.0
	if not hit_done and _strike(radius + 4.0, 1.0, "es"): hit_done = true

func _attack_end() -> void:
	cd = (1.4 if atk == "tukik" else 1.8) * randf_range(0.85, 1.25)
	_side = -_side
	_to(S.RETREAT, 0.4)

func _on_death() -> void: Bus.explosion.emit(global_position, 16.0, "es")

func _draw_body() -> void:
	_draw_sprite(Vector2(0, -5.0 + sin(Time.get_ticks_msec() * 0.004 + home.x) * 2.5), _frame() if state >= S.WINDUP or vel.length_squared() > 60.0 else int(Time.get_ticks_msec() * 0.006 + home.x) % 4, 0, _tint())
	if state == S.WINDUP and atk == "serpih":
		draw_circle(Vector2(0, -33), 2.0 + 5.0 * (1.0 - t / t0), Color(ELEM_COL.es, 0.3))
		draw_circle(Vector2(0, -33), 1.0 + 2.5 * (1.0 - t / t0), Color(ELEM_COL.es, 0.9))
