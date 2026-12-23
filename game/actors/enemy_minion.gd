extends "res://actors/enemy_base.gd"
## Perilaku delapan jenis musuh biasa.
var _strafe := 1.0
var _aux := 0.0         # pewaktu jejak api / hindaran
var _skill := "api"
var _pill := true
var _combo := 0
var _spot := Vector2.ZERO

func setup(m: Node2D, k: String, p: Vector2, lv: int) -> void:
	super(m, k, p, lv)
	swims = laku == "snake"
	_strafe = _side

func _status(dt: float) -> void:
	super(dt)
	# Roh api padam oleh air & hujan.
	if laku == "firespirit" and not dead and (in_water or World.rain > 0.25):
		var rate := 0.45 if in_water else 0.09 * (0.5 + World.rain)
		hp -= max_hp * rate * dt
		_bar = 1.0
		if hp <= 0.0:
			atk = "padam"
			Sfx.play("steam", global_position)
			die()

func _bad_water(w: float) -> bool:
	match laku:
		"firespirit": return w > World.SHALLOW
		"snake": return w <= World.SHALLOW and state == S.WANDER
	return super(w)

# ---------------------------------------------------------------- kejar
func _chase(dt: float, to: Vector2, dist: float) -> void:
	if state == S.CHASE and dist > 1.0: face = to / dist
	match laku:
		"wolf", "icewolf": _chase_pack(to, dist)
		"boar":
			if dist < 150.0 and dist > 30.0 and cd <= 0.0 and los(position + to): _windup("seruduk", 0.75, to)
			elif dist <= 30.0 and cd <= 0.0: _windup("tanduk", 0.4, to)
			elif dist < 70.0: _go(-to.rotated(0.9 * _side), 0.7)
			else: _go(to)
		"fox": _chase_fox(dt, to, dist)
		"snake":
			if dist < 46.0 and cd <= 0.0 and mgr.may_attack(self): _windup("gigit", 0.34, to)
			elif in_water and dist > 60.0 and dist < 150.0 and cd <= 0.0 and los(position + to): _windup("semprot", 0.5, to)
			elif not in_water and dist > 100.0: _to(S.RETURN)      # di darat jauh: pulang ke air
			else: _go(to if dist > 30.0 else to.orthogonal() * _side)
		"golem":
			if dist < 40.0 and cd <= 0.0: _windup("hantam", 0.95, to)
			elif dist > 24.0: _go(to)
		"firespirit":
			_trail(dt)
			if cd <= 0.0 and dist < 55.0: _windup("terjang", 0.45, to)
			elif cd <= 0.0 and dist < 170.0 and los(position + to): _windup("bola", 0.55, to)
			elif dist > 95.0: _go(to)
			else: _go(to.rotated(1.35 * _strafe), 0.8)
		"rogue": _chase_rogue(dt, to, dist)

func _chase_pack(to: Vector2, dist: float) -> void:
	# Kepung: isi sudut masing-masing, serang bila dapat giliran.
	if dist < 78.0 and cd <= 0.0 and mgr.may_attack(self) and los(position + to):
		_windup("terkam", 0.42, to)
		return
	if dist > 150.0:
		_go(to)
		return
	var spot: Vector2 = mgr.player_pos() + Vector2.from_angle(slot) * 58.0
	var v := spot - position
	if dist < 40.0: v -= to * 1.2
	if v.length() > 6.0: _go(v, clampf(v.length() / 30.0, 0.35, 1.0))

func _chase_fox(dt: float, to: Vector2, dist: float) -> void:
	_aux -= dt
	if _aux <= 0.0:
		_aux = randf_range(1.0, 2.2)
		_strafe = -_strafe
	if dist < 62.0 and vel.length() < 150.0 and wet_t <= 0.0 and _combo <= 0:
		_combo = 1                              # lompat mundur sekali per tembakan
		vel = -to.normalized().rotated(0.5 * _strafe) * 230.0
		vz = 90.0; z = 0.1
		Sfx.play("fox_hop", global_position)
	elif cd <= 0.0 and dist < 185.0 and los(position + to): _windup("orb", 0.55, to)
	elif dist < 105.0: _go(-to.rotated(0.6 * _strafe))
	elif dist > 160.0: _go(to)
	else: _go(to.rotated(PI * 0.5 * _strafe), 0.6)

func _chase_rogue(dt: float, to: Vector2, dist: float) -> void:
	_aux -= dt
	if _pill and hp < max_hp * 0.35 and dist > 60.0:
		_pill = false
		_windup("pil", 1.1, to)
	elif _aux <= 0.0 and dist < 80.0 and randf() < 0.05:
		_aux = 2.4
		_dash(to.orthogonal() * _side)
	elif dist < 34.0 and cd <= 0.0:
		_combo = 0
		_windup("tebas", 0.34, to)
	elif cd <= 0.0 and dist < 180.0 and los(position + to):
		var pool := ["api", "angin"]
		if level >= 5: pool.append("es")
		if level >= 8: pool.append("petir")
		if World.depth_at(mgr.player_pos()) > World.SHALLOW and level >= 5: pool = ["petir"]    # pemain di air: sambar
		elif World.rain > 0.25: pool.erase("api")
		_skill = pool.pick_random()
		_windup("jurus", 0.65, to)
		_spot = mgr.player_pos()
		if _skill == "petir": _tele = {"type": "circle", "at": [mgr.player_pos()], "r": 22.0}
	elif dist > 110.0: _go(to)
	elif dist < 60.0 and cd > 0.6: _go(-to.rotated(0.5 * _side))
	else: _go(to.rotated(PI * 0.5 * _side), 0.6)

func _dash(dir: Vector2) -> void:
	if _bad(position + dir.normalized() * 40.0): dir = -dir
	vel = dir.normalized() * 300.0
	Sfx.play("dash", global_position)

func _trail(dt: float) -> void:
	_aux -= dt
	if _aux <= 0.0 and World.rain < 0.25:
		_aux = 0.55
		_sim("ignite", [position - vel.normalized() * 10.0, 7.0])

# ---------------------------------------------------------------- serang
func _windup(name_: String, dur: float, dir: Vector2) -> void:
	super(name_, dur, dir)
	match name_:
		"terkam", "gigit": _tele = {"type": "line", "len": 66.0 if name_ == "terkam" else 46.0, "w": 6.0}
		"seruduk": _tele = {"type": "line", "len": 190.0, "w": 9.0}
		"tanduk", "tebas": _tele = {"type": "cone", "ang": 0.9, "r": 32.0}
		"hantam": _tele = {"type": "circle", "at": [position], "r": 46.0}
		"terjang": _tele = {"type": "line", "len": 90.0, "w": 7.0}

func _cue_name() -> String:
	match atk:
		"terkam": return laku + "_growl"
		"terjang": return "spirit_flare"
		"tebas": return "rogue_draw" if t0 > 0.3 else "rogue_ready"
	return super()

func _windup_step(_dt: float, to: Vector2) -> void:
	# Arah terkunci di paruh kedua supaya bisa dihindari.
	if t > t0 * 0.45 and atk != "hantam" and atk != "tebas": aim = to.normalized()
	if atk in ["orb", "bola", "semprot", "jurus"]: aim = to.normalized()
	face = aim
	if atk == "jurus" and (_skill != "petir" or t > t0 * 0.45): _spot = mgr.player_pos()
	if _tele.has("at") and atk == "jurus": _tele.at = [_spot]
	if atk == "seruduk" and randf() < 0.12: vel = -aim * 14.0

func _attack_start(to: Vector2) -> void:
	match atk:
		"terkam": t = 0.27; vel = aim * 270.0; vz = 55.0; z = 0.1; Sfx.play(laku + "_attack", global_position)
		"gigit": t = 0.2; vel = aim * 250.0; Sfx.play("snake_bite", global_position)
		"seruduk": t = 1.0; _hold("boar_run")
		"tanduk", "tebas":
			t = 0.18
			vel = aim * 90.0
			Sfx.play("boar_attack" if atk == "tanduk" else "slash", global_position)
			if to.normalized().dot(aim) > 0.45: _strike(32.0, 0.8)
		"orb":
			var n := 1 + int(level >= 4) + int(level >= 9)
			for k in n: _shoot("orb", aim.rotated((k - (n - 1) * 0.5) * 0.26), 0.8)
			_combo = 0
		"semprot": _shoot("water", aim, 0.7)
		"bola": _shoot("fireball", aim, 0.9)
		"terjang": t = 0.36; vel = aim * 260.0; Sfx.play("spirit_dash", global_position)
		"hantam":
			t = 0.45
			Sfx.play("golem_slam", global_position)
			Bus.explosion.emit(global_position, 46.0, "tanah")
			Bus.shake.emit(4.0)
			_strike(46.0, 1.0, "tanah")
		"jurus": _cast(_skill, _spot, 1.0)
		"pil":
			hp = minf(max_hp, hp + max_hp * 0.3)
			Sfx.play("heal", global_position)

func _attack_step(dt: float, _to_: Vector2) -> void:
	match atk:
		"terkam", "gigit", "terjang":
			want = aim * 200.0
			if not hit_done and _strike(radius + 4.0, 1.0, {"icewolf": "es", "firespirit": "api"}.get(laku, "phys") if elemen == "" else elemen): hit_done = true
			if atk == "terjang": _trail(dt * 5.0)
		"seruduk":
			want = aim * 285.0
			if not hit_done and _strike(radius + 5.0, 1.2):
				hit_done = true
				t = minf(t, 0.12)
				Bus.shake.emit(3.0)
			if bumped and t < 0.9:
				vel = -aim * 60.0
				Sfx.play("boar_crash", global_position)
				Bus.shake.emit(2.0)
				_to(S.RETREAT, 0.1)
				cd = 1.0
				_damage(max_hp * 0.08, "phys")
				apply_status("stun", 2.2)

func _attack_end() -> void:
	if atk == "tebas" and _combo < 2 and mgr.player_pos().distance_to(position) < 44.0:
		_combo += 1
		_windup("tebas", 0.2, mgr.player_pos() - position)
		return
	cd = {"terkam": 1.4, "gigit": 1.0, "semprot": 1.6, "seruduk": 1.8, "tanduk": 1.0, "orb": 1.7, "hantam": 1.3, "bola": 1.7,
		"terjang": 1.4, "tebas": 1.3, "jurus": 1.6}.get(atk, 1.0) * randf_range(0.85, 1.25) * (0.8 if World.is_night() else 1.0)
	_side = -_side
	_to(S.RETREAT, {"golem": 0.5, "fox": 0.15, "rogue": 0.3, "boar": 0.7, "firespirit": 0.4}.get(laku, 0.75))

func _retreat(dt: float, to: Vector2, dist: float) -> void:
	if laku == "golem": return
	super(dt, to, dist)

func _on_death() -> void:
	if laku == "firespirit" and atk != "padam":
		Bus.explosion.emit(global_position, 20.0, "api")
		if World.rain < 0.25: _sim("ignite", [global_position, 14.0])
	elif laku == "golem": Bus.explosion.emit(global_position, 24.0, "tanah")
	elif freeze_t > 0.0: Bus.explosion.emit(global_position, 18.0, "es")

# ---------------------------------------------------------------- gambar
func _draw_body() -> void:
	if laku == "rogue":
		var row := 2
		if absf(muka().y) > absf(muka().x): row = 0 if muka().y > 0.0 else 1
		var col := int(_anim) % 4 if vel.length_squared() > 60.0 else 0
		if state == S.WINDUP: col = 6 if atk == "pil" else 4
		elif state == S.ATTACK: col = 5
		elif stun_t > 0.0: col = 7
		if vel.length() > 200.0:       # bayangan dash
			for k in 3: _draw_sprite(-World.layar(vel) * 0.025 * (k + 1), col, row, Color(0.8, 0.4, 0.6, 0.35 - k * 0.1), row == 2 and muka().x < 0.0)
		_draw_sprite(Vector2.ZERO, col, row, _tint(), row == 2 and muka().x < 0.0)
		if state == S.WINDUP and atk == "jurus": _glow(ELEM_COL[_skill], World.layar(aim) * 8.0 + Vector2(0, -14))
		return
	var off := Vector2.ZERO
	if laku == "firespirit": off.y = -4.0 + sin(Time.get_ticks_msec() * 0.005 + home.x) * 2.0
	_draw_sprite(off, _frame(), 0, _tint())
	if state == S.WINDUP and atk in ["orb", "bola", "semprot"]:
		_glow({"orb": Color("c79bff"), "bola": ELEM_COL.api, "semprot": Color("7fc8ff")}[atk], World.layar(aim) * 12.0 + Vector2(0, -11))

func _glow(c: Color, at: Vector2) -> void:
	var k := 1.0 - t / t0
	draw_circle(at, 2.0 + 6.0 * k, Color(c, 0.25))
	draw_circle(at, 1.0 + 3.0 * k, Color(c, 0.8))
	draw_rect(Rect2(at.round(), Vector2.ONE), Color.WHITE)
