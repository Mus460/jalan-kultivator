extends "res://actors/musuh/bos_kabut.gd"
## Nyai Ambar, Rubah Ekor Sembilan. Api rubah, terkaman, dan bayangan kembar: hanya bayangan yang menginjak daun.
## Tiap babak baru ia menarik kabut, menyamar di dalamnya, dan memanggil anak-anaknya.
const UNGU := Color("c79bff")
var _sisa := 0
var _samar := 0.0                 # sisa detik menyatu dengan kabut
var _titik: Array[Vector2] = []   # tempat api rubah akan menyala
var _kembar: Array = []           # [posisi, arah]; hanya gambar dan pukulan, tanpa badan
var _kena := {}
var _daun := 0.0

func speed() -> float: return super() * [1.0, 1.0, 1.12, 1.25][phase]

func _status(dt: float) -> void:
	super(dt)
	_samar = maxf(0.0, _samar - dt)
	if state != S.WINDUP and state != S.ATTACK: _kembar.clear()

func _chase(_dt: float, to: Vector2, dist: float) -> void:
	face = to.normalized()
	if _ganti:
		_ganti = false
		return _windup("kabut", 1.2, to)
	if cd > 0.0:
		if dist < 85.0: _go(-to.rotated(0.7 * _side), 0.9)
		else: _go(to if dist > 170.0 else to.rotated(1.5 * _side), 1.0 if dist > 170.0 else 0.65)
		return
	var r := randf()
	if dist > 200.0 or not los(position + to): _go(to)
	elif phase >= 2 and r < 0.34: _windup("kembar", 0.95, to)
	elif r < 0.58 and dist < 165.0:
		_sisa = phase - 1
		_windup("terkam", 0.62, to)
	elif r < 0.8: _windup("apirubah", 0.95, to)
	else: _windup("orb", 0.75, to)

func _windup(name_: String, dur: float, dir: Vector2) -> void:
	super(name_, dur, dir)
	match name_:
		"terkam": _tele = {"type": "line", "len": 150.0, "w": 13.0}
		"apirubah":
			_titik = [mgr.player_pos()]
			var a := randf() * TAU
			for k in 3 + phase: _titik.append(mgr.player_pos() + Vector2.from_angle(a + k * TAU / (3 + phase)) * 52.0)
			_tele = {"type": "circle", "at": _titik, "r": 21.0}
		"kembar": _sebar()

func _cue_name() -> String: return {"kabut": "fox_charge", "orb": "fox_charge", "apirubah": "spirit_charge", "terkam": "fox_charge", "kembar": "spirit_flare"}.get(atk, "")

## Tiga rubah mengepung dari tiga sudut; tubuh asli menempati salah satunya.
func _sebar() -> void:
	var pp: Vector2 = mgr.player_pos()
	var a := randf() * TAU
	var tempat: Array[Vector2] = []
	for k in 12:
		var q := pp + Vector2.from_angle(a + k * TAU / 12.0) * 100.0
		if not _bad(q) and q.distance_to(home) < leash and tempat.all(func(o: Vector2) -> bool: return o.distance_to(q) > 95.0): tempat.append(q)
	_asap()
	if not tempat.is_empty(): position = tempat.pop_at(randi() % tempat.size())
	vel = Vector2.ZERO
	_path.clear()
	aim = position.direction_to(pp)
	face = aim
	_kembar.clear()
	_kena.clear()
	_tele = {"type": "line", "len": 150.0, "w": 13.0}
	var v := _vfx()
	for q: Vector2 in tempat.slice(0, 1 + phase):
		var arah := q.direction_to(pp)
		_kembar.append([q, arah])
		if v: v.muat(v.L.TANDA, v.J.TANDA, q, 150.0, t, v.Pal.BAHAYA, arah.angle(), 13.0, 0.0)

func _windup_step(_dt: float, to: Vector2) -> void:
	if atk in ["terkam", "orb"] and t > t0 * 0.45: aim = to.normalized()
	face = aim

func _attack_start(_to_: Vector2) -> void:
	_samar = minf(_samar, 0.2)
	match atk:
		"terkam", "kembar":
			t = 0.42
			vel = aim * 350.0
			vz = 75.0; z = 0.1
			Sfx.play("fox_hop", global_position, 0.0, 0.8)
		"orb":
			t = 0.35
			var n := 3 + phase * 2
			for k in n: _shoot("orb", aim.rotated((k - (n - 1) * 0.5) * 0.23), 0.6, Vector2.INF, k > 0)
		"apirubah":
			t = 0.3
			for p in _titik:
				Bus.explosion.emit(p, 21.0, "api")
				if mgr.player_ok() and mgr.player_pos().distance_to(p) < 24.0 and not hit_done: hit_done = _strike(24.0, 0.95, "api", p)
		"kabut":
			t = 0.4
			_samar = 5.0
			_asap()
			var v := _vfx()
			if v: for k in 16: v.muat(v.L.ATAS, v.J.ASAP, position + Vector2.from_angle(k * 2.4) * (20.0 + k * 6.0), 26.0, 3.2, v.Pal.ASAP, 0.0, 14.0, 0.0, k * 0.04, 0.7, 0.9)
			Sfx.play("wind", global_position)
			mgr.summon("rubah_kabut", position, 1, level - 3)

func _attack_step(dt: float, _to_: Vector2) -> void:
	if atk != "terkam" and atk != "kembar": return
	want = aim * 260.0
	if not hit_done and _strike(radius + 5.0, 1.1):
		hit_done = true
		Bus.shake.emit(4.0)
	for k in _kembar.size():
		_kembar[k][0] += _kembar[k][1] * 330.0 * dt
		if not _kena.has(k) and _strike(16.0, 0.4, "phys", _kembar[k][0]): _kena[k] = true

func _attack_end() -> void:
	if atk == "kembar":
		var v := _vfx()
		if v: for q in _kembar: v.muat(v.L.ATAS, v.J.ASAP, q[0] + World.naik(Vector2(0, -12)), 18.0, 0.6, v.Pal.UNGU, 0.0, 9.0, 0.0, 0.0, 1.0, 0.9)
		_kembar.clear()
	if atk == "terkam" and _sisa > 0:
		_sisa -= 1
		return _windup("terkam", 0.42, mgr.player_pos() - position)
	cd = [0.0, 1.6, 1.3, 1.0][phase] * randf_range(0.85, 1.2)
	_side = -_side
	_to(S.RETREAT, 0.6)

func _menyerah() -> void:
	_kembar.clear()
	_samar = 0.0
	face = position.direction_to(mgr.player_pos())
	Sfx.play("fox_hurt", global_position, 0.0, 0.8)

# ---------------------------------------------------------------- gambar
func _frame() -> int: return 4 if _kalah >= 0.0 or dead else super()      # merunduk: cukup, cukup

func _tint() -> Color:
	var c := super()
	if _samar > 0.0: c.a = lerpf(1.0, 0.22, clampf(_samar * 2.0, 0.0, 1.0))
	return c

func _draw_shadow() -> void: if _samar <= 0.0: super()

func _draw_body() -> void:
	if vel.length() > 200.0:
		for k in 3: _draw_sprite(-World.layar(vel) * 0.03 * (k + 1), _frame(), 0, Color(1.2, 0.75, 0.45, 0.35 - k * 0.1))
	for q in _kembar:      # bayangan: rupa sama, tetapi daun beterbangan di kakinya
		var di: Vector2 = World.layar(q[0] - position) + Vector2(0, z)
		_draw_sprite(di, _frame(), 0, Color(0.95, 0.88, 1.05, 0.92), World.layar(q[1]).x < 0.0)
		for k in 3: draw_rect(Rect2((di + Vector2(sin(_anim * 3.0 + k * 2.1 + Time.get_ticks_msec() * 0.006) * 15.0, -2.0 - k * 3.0 - z)).round(), Vector2(2, 1)), Color("95c176"))
	_draw_sprite(Vector2.ZERO, _frame(), 0, _tint())
	if state == S.WINDUP and atk in ["orb", "apirubah", "kabut"]:      # api rubah menyala di ujung-ujung ekor
		var k := 1.0 - t / t0
		var hadap := -1.0 if muka().x < 0.0 else 1.0
		for n in 9:
			if n > k * 10.0: break
			var p := (Vector2(-12.0 * hadap, -26) + Vector2.from_angle(PI + 0.27 + n * 0.21).rotated(0.0) * Vector2(hadap, 1) * 30.0).round()
			draw_circle(p, 3.0, Color(UNGU, 0.3))
			draw_rect(Rect2(p - Vector2.ONE, Vector2(2, 2)), Color.WHITE)
