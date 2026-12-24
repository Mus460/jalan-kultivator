extends "res://actors/enemy_base.gd"
## Arga, Penahan Langit. Tiga fase: tebasan beruntun dan bayangan; benang yang menarik dan ruang yang terlipat; lalu ia melambat dan ragu.
const V := preload("res://render/vfx/vfx.gd")
const ARENA := 200.0
const KALIMAT := {2: "Mo Chen: Aku tidak akan melepas dia. Tidak lagi.", 3: "Mo Chen: ...Kamu juga capek, ya?"}
const UNGU := Color("b48cff")
var phase := 1
var _chain := 0
var _combo: int:                 # vfx/pantau.gd memakainya untuk arah sabit
	get: return _chain
var _tuju := Vector2.ZERO        # tempat ia akan muncul
var _tarik := 0.0
var _petir_due := false
var _ragu := 6.0                 # hitung mundur sampai ia berhenti sebentar (fase 3)
var _terakhir := ""

func setup(m: Node2D, k: String, p: Vector2, lv: int) -> void:
	super(m, k, p, lv)
	is_boss = true
	leash = 460.0

func speed() -> float: return super() * [1.0, 1.0, 1.15, 0.7][phase]

func hurt(amount: float, element: String, knock: Vector2) -> void:
	super(amount, element, knock)
	if dead: return
	var ph := 3 if hp < max_hp * 0.33 else (2 if hp < max_hp * 0.66 else 1)
	if ph > phase:
		phase = ph
		_petir_due = true
		Bus.toast.emit(KALIMAT[ph])

func _status(dt: float) -> void:
	super(dt)
	if phase == 3: _ragu -= dt
	if state == S.RETURN and phase > 1 and hp >= max_hp: phase = 1

# ---------------------------------------------------------------- memilih jurus
func _chase(_dt: float, to: Vector2, dist: float) -> void:
	face = to.normalized()
	if phase == 3 and _ragu <= 0.0:
		_ragu = randf_range(8.0, 11.0)
		_windup("ragu", 1.5, to)
	elif _petir_due:
		_petir_due = false
		_windup("petir", 1.1, to)
	elif cd > 0.0: _go(to if dist > 110.0 else to.rotated(1.3 * _side), 1.0 if dist > 110.0 else 0.6)
	elif dist < 50.0 and _terakhir != "tebas": _mulai("tebas", to)
	else:
		var pilihan := ["bayang", "bayang", "benang"]
		if phase >= 2: pilihan += ["ruang", "ruang", "petir"]
		if dist < 50.0: pilihan.append("tebas")
		if dist > 170.0: pilihan.erase("benang")
		pilihan = pilihan.filter(func(a: String) -> bool: return a != _terakhir)
		_mulai("bayang" if pilihan.is_empty() else pilihan.pick_random(), to)

func _mulai(a: String, to: Vector2) -> void:
	_terakhir = a
	_chain = {"tebas": 1 + int(phase == 2), "bayang": mini(phase, 2), "ruang": int(phase == 2)}.get(a, 0)
	if a == "bayang":
		if not _muncul(mgr.player_pos(), 105.0): return
		to = mgr.player_pos() - position
	_windup(a, {"tebas": 0.5, "bayang": 0.62, "benang": 0.85, "petir": 1.0, "ruang": 0.8}[a], to)

func _windup(name_: String, dur: float, dir: Vector2) -> void:
	super(name_, dur * (1.3 if phase == 3 and name_ != "ragu" else 1.0), dir)
	match name_:
		"tebas": _tele = {"type": "cone", "ang": 1.1, "r": 60.0}
		"bayang": _tele = {"type": "line", "len": 165.0, "w": 13.0}
		"benang": _tele = {"type": "circle", "at": [position], "r": 150.0}
		"ruang":
			_tuju = _dekat(mgr.player_pos())
			_tele = {"type": "circle", "at": [_tuju], "r": 54.0}

func _cue_name() -> String:
	return {"tebas": "rogue_draw", "bayang": "rogue_ready", "benang": "spirit_charge", "petir": "rogue_focus", "ruang": "spirit_charge"}.get(atk, "")

func _windup_step(_dt: float, to: Vector2) -> void:
	if atk in ["tebas", "bayang"] and t > t0 * 0.45: aim = to.normalized()
	face = aim if atk != "benang" else to.normalized()

# ---------------------------------------------------------------- jurus
func _attack_start(to: Vector2) -> void:
	match atk:
		"tebas":
			t = 0.24
			vel = aim * 130.0
			Sfx.play("slash", global_position)
			if to.normalized().dot(aim) > 0.3: _strike(60.0, 1.0)
		"bayang":
			t = 0.36
			vel = aim * 460.0
			_jejak(1)
			Sfx.play("dash", global_position)
		"benang":
			t = 1.1
			_tarik = 1.0
			Sfx.play("wind", global_position)
		"petir":
			t = 1.0
			_sembilan_petir()
		"ruang":
			t = 0.3
			_pindah(_tuju)
			Bus.explosion.emit(global_position, 54.0, "angin")
			Bus.shake.emit(4.0)
			_strike(54.0, 1.2, "angin")
		"ragu": t = 0.05

func _attack_step(dt: float, to: Vector2) -> void:
	match atk:
		"bayang":
			want = aim * 460.0
			if not hit_done and _strike(radius + 8.0, 1.1):
				hit_done = true
				Bus.shake.emit(3.0)
		"benang":      # benang menarik; berlari menjauh atau berkelit memutusnya
			_tarik -= dt
			face = to.normalized()
			var pl: Node2D = mgr.player
			if _tarik > 0.0 and mgr.player_ok() and to.length() < 160.0 and to.length() > 24.0 and float(pl.get("z")) < 10.0:
				pl.set("vel", mgr.player_vel() - to.normalized() * (620.0 if phase < 3 else 430.0) * dt)

func _attack_end() -> void:
	if atk == "benang":
		_windup("tebas", 0.45, mgr.player_pos() - position)
		_chain = 0
		return
	if _chain > 0 and atk in ["tebas", "bayang", "ruang"] and mgr.player_ok():      # petir pergantian babak bisa menyela rantai
		_chain -= 1
		if atk == "bayang": _muncul(mgr.player_pos(), 105.0)
		_windup(atk, {"tebas": 0.36, "bayang": 0.5, "ruang": 0.65}[atk], mgr.player_pos() - position)
		return
	cd = [0.0, 1.5, 1.1, 1.9][phase] * randf_range(0.85, 1.15)
	_side = -_side
	_to(S.RETREAT, 0.6)

## Sembilan petir seperti Petir Kesengsaraan yang gagal dilalui Melati. Tiap fase berpola lain, selalu bertanda dulu.
func _sembilan_petir() -> void:
	var c := get_tree().get_first_node_in_group("combat")
	if c == null: return
	var pp: Vector2 = mgr.player_pos()
	var arah := position.direction_to(pp)
	for k in 9:
		var p := pp + Vector2.from_angle(k * TAU / 8.0) * 62.0      # fase 1: kurungan, tengahnya jatuh terakhir
		var tunda := k * 0.09
		if k == 8: p = pp
		if phase == 2:
			p = position + arah.rotated((k % 3 - 1) * 0.5) * (50.0 + 48.0 * (k / 3))      # tiga cakar yang merambat
			tunda = (k / 3) * 0.32
		elif phase == 3:
			p = position + Vector2.from_angle(k * TAU / 9.0) * 78.0      # ia memagari dirinya sendiri
			tunda = k * 0.14
		if World.blocked(p, true): continue
		var jeda := 0.75 + tunda
		c.mark(p, 24.0, jeda, UNGU)
		c.later(jeda, func() -> void: if is_instance_valid(self) and not dead: c.strike(p, 24.0, dmg * 0.85, "enemy", 0.5))
	Sfx.play("bolt_charge", global_position)

# ---------------------------------------------------------------- lipatan ruang
func _aman(p: Vector2) -> bool:
	return p.distance_to(home) < ARENA and not World._box(p, 6.0, false) and World.depth_at(p) <= World.DEEP

func _dekat(p: Vector2) -> Vector2:
	for r: float in [0.0, 16.0, 32.0, 48.0, 64.0]:
		for k in 8:
			var q := p + Vector2.from_angle(k * TAU / 8.0) * r
			if _aman(q): return q
	return position

## Pindah ke titik sejauh r dari sasaran; salah bila tidak ada tempat berpijak.
func _muncul(p: Vector2, r: float) -> bool:
	var a0 := randf() * TAU
	for k in 12:
		var q := p + Vector2.from_angle(a0 + k * TAU / 12.0) * r
		if _aman(q) and _lurus(q, p):
			_pindah(q)
			return true
	return false

func _lurus(a: Vector2, b: Vector2) -> bool:
	for k in range(1, 8): if World.blocked(a.lerp(b, k / 8.0)): return false
	return true

func _pindah(p: Vector2) -> void:
	_jejak(2)
	position = p
	vel = Vector2.ZERO
	_path.clear()
	_jejak(0)
	Sfx.play("spirit_dash", global_position)

func _vfx() -> Node: return get_tree().get_first_node_in_group("vfx")
func _jejak(mode: int) -> void:
	var v := _vfx()
	if v: v.siluet(_tex, Rect2(_kolom() * 40, _baris() * 48, 40, 48), global_position, z, _baris() == 2 and face.x < 0.0, V.Pal.UNGU, mode, 0.45)

# ---------------------------------------------------------------- gambar
func _on_death() -> void:
	_dying = 1.8
	Bus.shake.emit(4.0)

func _baris() -> int: return 2 if absf(muka().x) >= absf(muka().y) else (0 if muka().y > 0.0 else 1)
func _kolom() -> int:
	if dead or stun_t > 0.0 or atk == "ragu" and state in [S.WINDUP, S.ATTACK]: return 7
	if state in [S.WINDUP, S.ATTACK]:
		if atk in ["benang", "petir", "ruang"]: return 6
		return 4 if state == S.WINDUP else 5
	return int(_anim) % 4 if vel.length_squared() > 60.0 else 0

func _draw_body() -> void:
	var row := _baris()
	var balik := row == 2 and muka().x < 0.0
	if not dead and vel.length() > 220.0:
		for k in 4: _draw_sprite(-World.layar(vel) * 0.02 * (k + 1), 5, row, Color(0.62, 0.42, 1.0, 0.4 - k * 0.08), balik)
	if state == S.ATTACK and atk == "benang" and _tarik > 0.0 and is_instance_valid(mgr.player):
		var ke: Vector2 = World.layar(mgr.player_pos() - position) + Vector2(0, -10)
		if ke.length() < 175.0:
			for n in 3:
				var titik := PackedVector2Array()
				for k in 13:
					var f := k / 12.0
					titik.append((Vector2(0, -26).lerp(ke, f) + ke.orthogonal().normalized() * sin(f * PI) * sin(_tarik * 14.0 + n * 2.1 + f * 7.0) * (5.0 + n * 3.0)).round())
				draw_polyline(titik, [Color("fff3d2"), Color("c6a6fc"), Color("8d6ee0")][n], 2.0 if n == 0 else 1.0)
	_draw_sprite(Vector2.ZERO, _kolom(), row, _tint(), balik)
