extends "res://actors/enemy_base.gd"
## Raja Serigala: 3 fase. Auman memanggil kawanan, cakar menyapu, terkaman beruntun, lompatan hantam.
var phase := 1
var _howl_due := false
var _chain := 0
var _land := Vector2.ZERO
var _trail_pts: Array[Vector2] = []

func setup(m: Node2D, k: String, p: Vector2, lv: int) -> void:
	super(m, k, p, lv)
	is_boss = true
	leash = 420.0

func speed() -> float: return super() * [1.0, 1.0, 1.15, 1.35][phase]

## Menerjang menembus pepohonan; tebing, bangunan, dan dinding bumi tetap menahan.
func _move(delta: Vector2) -> Vector2:
	if state != S.ATTACK or z > 6.0: return super(delta)
	var p := World.move(position, delta, 6.0, true)
	var i := World.idx(p)
	return super(delta) if World.cliff[i] or World.wall[i] > 0.0 else p

func los(p: Vector2) -> bool:
	for k in range(1, 9):
		var i := World.idx(position.lerp(p, k / 8.0))
		if World.cliff[i] or World.solid[i] or World.wall[i] > 0.0: return false
	return true

func hurt(amount: float, element: String, knock: Vector2) -> void:
	super(amount, element, knock)
	if dead: return
	var ph := 3 if hp < max_hp * 0.33 else (2 if hp < max_hp * 0.66 else 1)
	if ph > phase:
		phase = ph
		_howl_due = true

func _status(dt: float) -> void:
	super(dt)
	if state == S.RETURN and phase > 1 and hp >= max_hp: phase = 1

func _chase(_dt: float, to: Vector2, dist: float) -> void:
	face = to.normalized()
	if _howl_due:
		_howl_due = false
		_windup("auman", 1.3, to)
	elif cd <= 0.0 and phase == 3 and dist > 60.0 and dist < 230.0 and randf() < 0.5: _windup("lompat", 0.7, to)
	elif cd <= 0.0 and dist < 52.0: _windup("cakar", 0.5, to)
	elif cd <= 0.0 and dist < 150.0 and los(position + to):
		_chain = phase - 1
		_windup("terkam", 0.6, to)
	elif cd <= 0.0 and phase >= 2 and dist < 260.0 and randf() < 0.02: _windup("lompat", 0.7, to)
	elif dist > 120.0: _go(to)
	else: _go(to.rotated(1.25 * _side), 0.7)

func _windup(name_: String, dur: float, dir: Vector2) -> void:
	super(name_, dur, dir)
	match name_:
		"terkam": _tele = {"type": "line", "len": 135.0, "w": 14.0}
		"cakar": _tele = {"type": "cone", "ang": 1.15, "r": 58.0}
		"lompat":
			_land = mgr.player_pos()
			_tele = {"type": "circle", "at": [_land], "r": 52.0}

func _cue_name() -> String:
	return {"auman": "king_howl", "lompat": "king_crouch"}.get(atk, "king_snarl" if t0 < 0.4 else "king_growl")
func _cue_speed() -> float: return 1.2 if atk == "cakar" else 1.0      # geraman 600 md untuk ancang-ancang 500 md

func _windup_step(_dt: float, to: Vector2) -> void:
	if atk != "cakar" and t > t0 * 0.4:
		aim = to.normalized()
		if atk == "lompat":
			_land = mgr.player_pos()
			_tele.at = [_land]
	face = aim

func _attack_start(to: Vector2) -> void:
	match atk:
		"auman":
			t = 0.5
			Bus.shake.emit(5.0)
			mgr.summon("icewolf" if World.ground[World.idx(position)] == World.G.SNOW else "wolf", position, 2 + phase, level - 3)
		"terkam":
			t = 0.42
			vel = aim * 340.0
			vz = 70.0; z = 0.1
			Sfx.play("king_lunge", global_position)
		"cakar":
			t = 0.25
			vel = aim * 110.0
			Sfx.play("king_claw", global_position)
			if to.normalized().dot(aim) > 0.35: _strike(60.0, 1.0)
		"lompat":
			t = 0.8
			vz = 235.0; z = 0.1      # 0,9 dtk di udara
			vel = (_land - position) / 0.9
			_tele = {"type": "circle", "at": [_land], "r": 52.0}     # titik jatuh tetap terlihat selama di udara
			Sfx.play("king_leap", global_position)

func _attack_step(_dt: float, _to_: Vector2) -> void:
	if atk == "terkam":
		want = aim * 250.0
		if not hit_done and _strike(radius + 5.0, 1.15):
			hit_done = true
			Bus.shake.emit(4.0)

func _landed() -> void:
	if atk != "lompat" or state != S.ATTACK: return
	vel = Vector2.ZERO
	Bus.explosion.emit(global_position, 52.0, "tanah")
	Bus.shake.emit(8.0)
	Sfx.play("king_slam", global_position)
	_strike(54.0, 1.4, "tanah")

func _attack_end() -> void:
	if atk == "terkam" and _chain > 0:
		_chain -= 1
		_windup("terkam", 0.34, mgr.player_pos() - position)
		return
	cd = [0.0, 1.5, 1.15, 0.8][phase] * randf_range(0.85, 1.2)
	_side = -_side
	_to(S.RETREAT, 0.5 if phase == 3 else 0.8)

func _on_death() -> void:
	_dying = 1.6
	Bus.shake.emit(8.0)
	Bus.explosion.emit(global_position, 40.0, "angin")
	mgr.scatter(self)

func _frame() -> int: return 4 if dead else super()

func _tint() -> Color:
	var c := super()
	return c * Color(1.35, 0.75, 0.75) if phase == 3 and c == Color.WHITE else c

func _draw_body() -> void:
	if phase >= 2 and not dead:
		if vel.length() > 150.0: _trail_pts.push_front(position + World.naik(Vector2(0, -z)))
		elif not _trail_pts.is_empty(): _trail_pts.pop_back()
		if _trail_pts.size() > 9: _trail_pts.resize(9)
		for k in range(2, _trail_pts.size(), 3):
			_draw_sprite(World.layar(_trail_pts[k] - position) + Vector2(0, z), _frame(), 0, Color(0.7, 0.35, 0.9, 0.32 - k * 0.03))
	_draw_sprite(Vector2.ZERO, _frame(), 0, _tint())
	if state == S.WINDUP and atk == "auman":
		for k in 3:
			var f := fposmod((t0 - t) * 1.5 + k / 3.0, 1.0)
			draw_arc(Vector2(muka().x * 18.0, -28), 8.0 + 60.0 * f, 0, TAU, 28, Color(0.8, 0.85, 1.0, 0.6 * (1.0 - f)), 1.0)
