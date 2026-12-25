extends "res://actors/enemy_base.gd"
## Cacing Purba: berenang di bawah pasir sebagai gundukan, hampir kebal. Rentan hanya waktu menyembul.
## sembul (terkaman dari bawah), sedot (pusaran, batu keras aman), lempar (batu untuk yang bersembunyi di atas batu keras),
## lompat (melompati arena; mendarat di batu keras membuatnya terkulai lama).
const RAIH := 32.0
const PUSAR := 118.0
const TERBANG := 0.95
var phase := 1
var atas := false           # tubuhnya di atas pasir
var lunglai := false
var _naik := 0.0            # 0 terbenam, 1 menjulang penuh
var _ulang := 0
var _titik := Vector2.ZERO
var _dari := Vector2.ZERO
var _batu: Array[Vector2] = []
var _batu_t := 0.0
var _gigit := 0.0
var _jejak: Array[Vector2] = []
var _lalu := ""             # serangan terakhir, supaya tidak berulang
var _pesan := false

func setup(m: Node2D, k: String, p: Vector2, lv: int) -> void:
	super(m, k, p, lv)
	is_boss = true
	swims = true            # tanpa pencari jalur: ia tidak kenal pohon maupun tikungan
	leash = 420.0

func speed() -> float: return super() * [1.0, 1.0, 1.18, 1.36][phase]
func _voice(what: String) -> void: Sfx.play("naga" + what, global_position, -1.0, 0.72)
func _cue_name() -> String: return {"sembul": "golem_raise", "sedot": "naga_inhale", "lempar": "naga_inhale", "lompat": "king_crouch"}.get(atk, "")
func _cue_speed() -> float: return 0.8 if atk == "sembul" else 1.0

## Pasir, debu, dan tanah bisa direnangi. Paving, garam padat, tebing, dan bangunan tidak.
func lunak(p: Vector2) -> bool:
	if not World.inside(World.tile(p)): return false
	var i := World.idx(p)
	return not World.cliff[i] and not World.solid[i] and World.water[i] <= 0.0 and World.ground[i] in [World.G.SAND, World.G.ASH, World.G.FOREST, World.G.GRASS, World.G.BURNT]

func _lunak_dekat(p: Vector2) -> Vector2:
	for r in range(0, 150, 10):
		for k in (1 if r == 0 else 16):
			var q := p + Vector2.from_angle(k * TAU / 16.0) * r
			if lunak(q): return q
	return position

func _move(delta: Vector2) -> Vector2:
	if atas: return position
	if _dalam(): return position + delta
	for v: Vector2 in [delta, Vector2(delta.x, 0), Vector2(0, delta.y)]:
		if lunak(position + v): return position + v
	return position
func _bad(p: Vector2) -> bool: return not _dalam() and not lunak(p)
## Pulang lewat bawah batu: tanpa ini ia tertahan di tepi padang pasir dan tidak pernah sampai ke sarangnya.
func _dalam() -> bool: return state == S.RETURN or not lunak(position)
func los(_p: Vector2) -> bool: return true

func hurt(amount: float, element: String, knock: Vector2) -> void:
	var m := 1.7 if lunglai else (1.25 if atas else 0.15)
	if not atas and not _pesan:
		_pesan = true
		Bus.toast.emit("Pasir menelan pukulanmu. Tunggu sampai dia muncul ke atas.")
	super(amount * m, element, knock * 0.0)
	if dead: return
	phase = maxi(phase, 3 if hp < max_hp * 0.33 else (2 if hp < max_hp * 0.66 else 1))

func apply_status(s: String, sec: float) -> void:
	if atas or s == "wet" or s == "basah": super(s, sec)

func _status(dt: float) -> void:
	super(dt)
	if state == S.RETURN and hp >= max_hp: phase = 1
	if state < S.WINDUP or state > S.ATTACK: _benam()
	_naik = move_toward(_naik, 1.0 if atas else 0.0, dt * (6.0 if atas else 3.5))

func _benam() -> void:
	if atas: Bus.explosion.emit(global_position, 16.0, "tanah")
	atas = false
	lunglai = false

## Arah keluar bila mangsanya sudah jauh dari lempeng batu keras. Ia lalu menyerang dari sisi luar: pukulan, isapan, dan elakan menggiring pertarungan kembali ke tengah.
func _luar() -> Vector2:
	var pp: Vector2 = mgr.player_pos()
	return home.direction_to(pp) if pp.distance_to(home) > leash * 0.4 else Vector2.ZERO

func _chase(_dt: float, to: Vector2, dist: float) -> void:
	face = to.normalized()
	if cd > 0.0:
		if _luar() != Vector2.ZERO:
			want = _steer((to + _luar() * 90.0).normalized()) * speed() * 0.9
			return
		_go(to if dist > 130.0 else to.rotated(1.35 * _side), 0.9)
		return
	var keras: bool = not lunak(mgr.player_pos()) and mgr.player_pos().distance_to(_lunak_dekat(mgr.player_pos())) > 14.0
	var pilih := "sembul"
	if dist > 260.0:
		_go(to)
		return
	if keras: pilih = "lompat" if randf() < 0.4 and _lalu != "lompat" else "lempar"
	elif _lalu != "sedot" and randf() < 0.3: pilih = "sedot"
	elif _lalu != "lompat" and dist > 70.0 and randf() < 0.25 + 0.1 * phase: pilih = "lompat"
	_ulang = phase - 1
	_windup(pilih, {"sembul": 1.15, "sedot": 1.2, "lempar": 0.9, "lompat": 0.95}[pilih], to)

func _windup(name_: String, dur: float, dir: Vector2) -> void:
	super(name_, dur, dir)
	_lalu = name_
	var pp: Vector2 = mgr.player_pos()
	match name_:
		"sembul":
			_benam()
			_titik = _lunak_dekat(pp + _luar() * 14.0)
			_tele = {"type": "circle", "at": [_titik], "r": RAIH}
		"sedot":
			_titik = _lunak_dekat(pp - (_luar() if _luar() != Vector2.ZERO else dir.normalized()) * 62.0)
			_tele = {"type": "circle", "at": [_titik], "r": PUSAR}
		"lempar":
			_naikkan()
			_bidik()
		"lompat":
			_dari = position
			_titik = pp + dir.normalized() * 14.0
			_tele = {"type": "circle", "at": [_titik], "r": 42.0}

func _naikkan() -> void:
	atas = true
	Bus.explosion.emit(global_position, 24.0, "tanah")
	Sfx.play("naga_spray", global_position, -4.0, 0.8)

func _bidik() -> void:
	var pp: Vector2 = mgr.player_pos()
	_batu = [pp]
	for k in phase + 1: _batu.append(pp + Vector2.from_angle(randf() * TAU) * randf_range(44.0, 84.0))
	_tele = {"type": "circle", "at": _batu, "r": 26.0}
	_batu_t = 0.0

func _windup_step(dt: float, to: Vector2) -> void:
	if atk == "sembul" and t > 0.42:       # lingkaran mengejar, lalu terkunci: saatnya menghindar
		_titik = _titik.move_toward(_lunak_dekat(mgr.player_pos() + _luar() * 14.0), 170.0 * dt)
		_tele.at = [_titik]
	elif atk == "lompat" and t > 0.5:
		_titik = mgr.player_pos() + _luar() * 14.0
		_tele.at = [_titik]
	if atk == "sembul" or atk == "sedot": position = position.move_toward(_titik, 330.0 * dt)
	if atk == "lempar": _batu_t = (t0 - t) / t0 * 0.4
	face = to.normalized()
	aim = face

func _attack_start(_to_: Vector2) -> void:
	match atk:
		"sembul":
			position = _titik
			atas = true
			_naik = 0.35
			var lagi := _ulang > 0
			t = 0.45 if lagi else 2.5       # rantai pendek, sesudah yang terakhir ia kehabisan napas
			Bus.explosion.emit(_titik, RAIH + 6.0, "tanah")
			Bus.shake.emit(7.0)
			Sfx.play("king_slam", global_position)
			_voice("_hurt")
			if _strike(RAIH, 1.25, "phys", _titik): _dorong(_titik, 26.0)
		"sedot":
			position = _titik
			atas = true
			t = 3.4
			_gigit = 0.0
			_tele = {}              # pusarannya sendiri yang menandai wilayah tarikan
			Bus.shake.emit(5.0)
			Sfx.play("naga_rush", global_position, -2.0, 0.7)
		"lempar": t = 0.6 + 0.85 * phase
		"lompat":
			t = TERBANG
			atas = true
			_tele = {"type": "circle", "at": [_titik], "r": 42.0}
			Bus.explosion.emit(_dari, 34.0, "tanah")
			Bus.shake.emit(5.0)
			Sfx.play("king_leap", global_position, 0.0, 0.7)

func _dorong(dari: Vector2, jauh: float) -> void:
	var pl: Node2D = mgr.player
	pl.position = World.move(pl.position, dari.direction_to(pl.global_position) * jauh, 4.0)

func _attack_step(dt: float, _to_: Vector2) -> void:
	var pl: Node2D = mgr.player
	match atk:
		"sedot":
			if not mgr.player_ok(): return
			var pp: Vector2 = mgr.player_pos()
			var jauh := pp.distance_to(position)
			if jauh < PUSAR and lunak(pp):      # di atas batu keras tidak terseret
				pl.position = World.move(pl.position, pp.direction_to(position).rotated(0.45) * minf(lerpf(74.0, 40.0, jauh / PUSAR) * dt * (1.0 + 0.12 * phase), jauh), 4.0)
			_gigit -= dt
			if _gigit <= 0.0 and _strike(25.0, 0.55):
				_gigit = 0.55
				Bus.shake.emit(3.0)
		"lempar":
			_batu_t += dt
			if _batu_t < 0.85: return
			Bus.shake.emit(4.0)
			var kena := false
			for p in _batu:
				Bus.explosion.emit(p, 26.0, "tanah")
				if not kena: kena = _strike(24.0, 0.8, "tanah", p)
			if t > 0.8: _bidik()
			else:
				_batu.clear()
				_tele = {}
				_batu_t = -9.0
		"lompat":
			if lunglai: return
			position = _dari.lerp(_titik, clampf(1.0 - t / TERBANG, 0.0, 1.0))
			if t > 0.0: return
			_tele = {}
			Bus.explosion.emit(_titik, 42.0, "tanah")
			Bus.shake.emit(9.0)
			Sfx.play("king_slam", global_position, 1.0, 0.8)
			if _strike(42.0, 1.4, "phys", _titik): _dorong(_titik, 30.0)
			if not lunak(_titik):               # batu keras: kepalanya yang kalah
				lunglai = true
				_naik = 1.0
				t = 3.2
				_voice("_hurt")

func _attack_end() -> void:
	if atk == "sembul" and _ulang > 0:
		var sisa := _ulang - 1
		_windup("sembul", 0.85, mgr.player_pos() - position)
		_ulang = sisa
		return
	_batu.clear()
	if not lunak(position): position = _lunak_dekat(position)
	cd = [0.0, 1.5, 1.2, 0.9][phase] * randf_range(0.85, 1.2)
	_side = -_side
	_to(S.RETREAT, 0.6)

func _on_death() -> void:
	atas = true
	lunglai = true
	_naik = 1.0
	_dying = 2.4
	Bus.shake.emit(10.0)
	Bus.explosion.emit(global_position, 46.0, "tanah")
	mgr.scatter(self)

# ---------------------------------------------------------------- gambar
func _top() -> float: return -84.0 if atas else -26.0
func _draw_shadow() -> void: pass

func _petak(nama: String, uk: Vector2i, n: int, f: int, at: Vector2, tint := Color.WHITE, flip := false, sudut := 0.0) -> void:
	draw_set_transform(at.round(), sudut, Vector2(-1.0 if flip else 1.0, 1.0))
	draw_texture_rect_region(Art.tex(nama, Vector2i(uk.x * n, uk.y)), Rect2(-uk.x * 0.5, -uk.y, uk.x, uk.y), Rect2(f * uk.x, 0, uk.x, uk.y), tint)
	draw_set_transform(Vector2.ZERO)

func _draw_body() -> void:
	var now := Time.get_ticks_msec() * 0.001
	var tint := _tint()
	if phase == 3 and tint == Color.WHITE: tint = Color(1.12, 0.92, 0.9)
	if dead: tint.a = clampf(_dying / 0.8, 0.0, 1.0)
	if state == S.ATTACK and atk == "lompat" and not lunglai:
		_draw_lompat(tint)
		return
	if state == S.ATTACK and atk == "sedot":
		var k := PUSAR / 34.0 * 0.5
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(1.0, 0.62))
		for a in 7:                             # lengan pusaran berputar ke dalam
			var pts := PackedVector2Array()
			for z_ in 14: pts.append((Vector2.from_angle(a * TAU / 7.0 + z_ * 0.17 + now * 3.2) * (PUSAR - z_ * 6.4)).round())
			draw_polyline(pts, Color(0.56, 0.31, 0.19, 0.8), 4.0)
			draw_polyline(pts, Color(1.0, 0.89, 0.66, 0.8), 1.0)
		draw_set_transform(Vector2.ZERO)
		_petak("cacing_pusar", Vector2i(72, 48), 4, int(now * 12.0) % 4, Vector2(0, 24 * minf(k, 1.0)), tint)
		return
	# jejak gundukan yang mengempis
	if not atas and vel.length() > 20.0 and (_jejak.is_empty() or _jejak[0].distance_to(position) > 9.0): _jejak.push_front(position)
	elif _jejak.size() > (9 if vel.length() > 20.0 and not atas else 0) : _jejak.pop_back()
	for k in range(_jejak.size() - 1, 0, -1):
		var q := (_jejak[k] - position).round()
		var w := 13.0 - k
		draw_rect(Rect2(q.x - w, q.y - 3, w * 2.0, 3), Color(0.66, 0.40, 0.24, 0.45 - k * 0.04))
		draw_rect(Rect2(q.x - w + 2.0, q.y - 5, w * 1.5, 2), Color(1.0, 0.89, 0.66, 0.6 - k * 0.05))
	if _naik < 0.05:
		if freeze_t <= 0.0: _petak("cacing_gunduk", Vector2i(48, 28), 4, int(now * 9.0) % 4, Vector2(0, 5), tint, muka().x < 0.0)
		return
	var f := int(now * 2.2) % 2
	if dead or lunglai: f = 5
	elif state == S.WINDUP or atk == "lempar" and state == S.ATTACK: f = 4 if atk == "lempar" and _batu_t < 0.25 and state == S.ATTACK else 2
	elif state == S.ATTACK and t0 - t < 0.7: f = 3
	elif int(now * 1.3) % 3 == 0: f = 2          # terengah
	var tg := roundf(80.0 * _naik)
	draw_set_transform(Vector2(0, 4), 0.0, Vector2(-1.0 if muka().x < 0.0 else 1.0, 1.0))
	draw_texture_rect_region(_tex, Rect2(-32, -tg, 64, tg), Rect2(f * 64, 0, 64, tg), tint)
	draw_set_transform(Vector2.ZERO)
	# bibir pasir di sekeliling lubang
	draw_texture_rect_region(Art.tex("cacing_gunduk", Vector2i(192, 28)), Rect2(-29, -6, 58, 14), Rect2((int(now * 5.0) % 4 if not dead else 0) * 48, 13, 48, 15), Color(1, 1, 1, tint.a))
	if atk == "lempar" and state == S.ATTACK and _batu_t > 0.2:
		for p in _batu:
			var u := clampf((_batu_t - 0.2) / 0.65, 0.0, 1.0)
			var q := (Vector2(muka().x * 8.0, -62).lerp(World.layar(p - position), u) + Vector2(0, -70.0 * 4.0 * u * (1.0 - u))).round()
			draw_rect(Rect2(q + Vector2(-6, -5), Vector2(12, 10)), Color("5a2f24"))
			draw_rect(Rect2(q + Vector2(-5, -6), Vector2(10, 12)), Color("5a2f24"))
			draw_rect(Rect2(q + Vector2(-5, -5), Vector2(10, 10)), Color("a96a3c"))
			draw_rect(Rect2(q + Vector2(-4, -5), Vector2(6, 5)), Color("e0ad66"))
			draw_rect(Rect2(q + Vector2(-3, -4), Vector2(2, 2)), Color("ffe3a8"))

func _draw_lompat(tint: Color) -> void:
	var u := 1.0 - t / TERBANG
	var tinggi := 62.0 + _dari.distance_to(_titik) * 0.18
	var at := func(v: float) -> Vector2: return World.layar(_dari.lerp(_titik, v) - position) + Vector2(0, -tinggi * 4.0 * v * (1.0 - v))
	draw_texture_rect(Art.tex("shadow", Vector2i(24, 10)), Rect2(-24, -9, 48, 18), false, Color(1, 1, 1, 0.7))
	for k in range(9, 0, -1):
		var v := u - k * 0.075
		if v <= 0.0 or v >= 1.0: continue
		_petak("cacing_ruas", Vector2i(32, 32), 3, 0 if k < 6 else (1 if k < 8 else 2), at.call(v) + Vector2(0, 8), tint, _titik.x < _dari.x)
	var a: Vector2 = at.call(u)
	var arah: Vector2 = at.call(minf(u + 0.03, 1.0)) - at.call(maxf(u - 0.03, 0.0))
	var kiri := arah.x < 0.0
	draw_set_transform(a.round() + Vector2(0, -8), snappedf(arah.angle() - (PI if kiri else 0.0), PI / 8.0), Vector2(-1.0 if kiri else 1.0, 1.0))
	draw_texture_rect_region(Art.tex("cacing_kepala", Vector2i(96, 42)), Rect2(-24, -21, 48, 42), Rect2(48 if u > 0.3 else 0, 0, 48, 42), tint)
	draw_set_transform(Vector2.ZERO)
