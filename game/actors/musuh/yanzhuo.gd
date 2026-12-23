extends "res://actors/musuh/bos_benua.gd"
## Yan Zhuo, matahari yang takut terbenam. Matahari kecil yang mengitarinya, hujan meteor, sinar yang menyapu; di babak akhir ia melambat dan membesar.
var _surya := 0          # matahari kecil yang masih mengorbit
var _putar := 0.0
var _sinar := 0.0
var _arah := 1.0

func _tabel() -> Dictionary:
	return {"tebas": [1, 0, 78, 0.5, "api", 0, 1, 1], "surya": [1, 0, 240, 0.9, "api", 0, 0, 0], "meteor": [1, 60, 260, 0.85, "api", 0, 0, 1],
		"sinar": [2, 0, 230, 1.0, "api", 0, 0, 0], "terbenam": [3, 0, 260, 1.2, "api", 0, 0, 0]}
func _kalimat() -> Dictionary:
	return {1: "Yan Zhuo: Berlutut, atau silau.", 2: "Yan Zhuo: Matahari tidak minta izin untuk terbit!", 3: "Yan Zhuo: Jangan... jangan gelap dulu. Aku belum selesai.",
		"kalah": "Yan Zhuo: Jadi begini rasanya sore hari. ...Hangat, ternyata."}
func _pembuka() -> String: return "sinar" if phase == 2 else "terbenam"
func _pal() -> int: return V.Pal.EMAS
func speed() -> float: return super() * (0.7 if phase == 3 else 1.0)

func _lepas(to: Vector2) -> void:
	match atk:
		"surya":
			t = 0.3
			_surya = 2 + phase
			Sfx.play("fire", global_position)
		"meteor":
			t = 0.5
			for k in 3 + 2 * phase: _tanda(mgr.player_pos() + (Vector2.from_angle(randf() * TAU) * randf_range(24.0, 95.0) if k % 3 else mgr.player_vel() * 0.25), 26.0, 0.75 + k * 0.15, 0.9)
		"sinar":
			t = 2.0
			_arah = 1.0 if randf() < 0.5 else -1.0
			_sinar = to.angle() - _arah * 1.1
			_hold("spirit_dash", 0.6)
		"terbenam":      # tiga gelombang dari dekat ke jauh; masuk begitu gelombangnya lewat
			t = 2.0
			for k in 3: for j in 6 + k * 5: _tanda(position + Vector2.from_angle(j * TAU / (6 + k * 5) + k * 0.2) * (38.0 + k * 46.0), 27.0, 0.6 + k * 0.62, 0.95)

func _jalan(dt: float, _to_: Vector2) -> void:
	if atk != "sinar": return
	_sinar += _arah * (1.15 + 0.15 * phase) * dt
	face = Vector2.from_angle(_sinar)
	aim = face
	var pp: Vector2 = mgr.player_pos()
	var ke := pp - position
	var sejajar := ke.dot(face)
	if _denyut <= 0.0 and sejajar > 0.0 and sejajar < 200.0 and absf(ke.cross(face)) < 11.0 and los(pp):
		_denyut = 0.5
		_strike(210.0, 0.9, "api")

func step(dt: float) -> void:
	super(dt)
	if dead or _kalah >= 0.0 or not state in [S.CHASE, S.RETREAT, S.WINDUP, S.ATTACK]: _surya = 0
	if _surya == 0: return
	_putar += dt * 2.6
	for k in _surya:
		var p := position + _tempat(k)
		if mgr.player_pos().distance_to(p) < 13.0 and _strike(12.0, 0.6, "api", p):
			Bus.explosion.emit(p, 22.0, "api")
			_surya -= 1
			return
	if _putar > 16.0:      # sisanya dilempar serentak
		_putar = 0.0
		for k in _surya: _shoot("fireball", _tempat(k), 0.6, global_position + _tempat(k), k > 0)
		_surya = 0

func _tempat(k: int) -> Vector2: return Vector2.from_angle(_putar + k * TAU / maxi(_surya, 1)) * (46.0 + 12.0 * sin(_putar * 0.7))

## Padam seperti bara, bukan asap.
func _asap() -> void:
	for k in 5: Bus.explosion.emit(global_position + Vector2.from_angle(k * TAU / 5.0) * 10.0, 12.0, "api")
	Sfx.play("steam", global_position)

func _draw_body() -> void:
	super()
	for k in _surya:
		var p := World.layar(_tempat(k)) + Vector2(0, -8)
		draw_circle(p, 8.0, Color(1.0, 0.5, 0.15, 0.35))
		draw_circle(p, 5.0, Color("ffb52e"))
		draw_circle(p, 2.5, Color("fff4c0"))
	if atk == "sinar" and (state == S.ATTACK or state == S.WINDUP):
		var a := _sinar if state == S.ATTACK else aim.angle()
		var ujung := World.layar(Vector2.from_angle(a) * 200.0) + Vector2(0, -12)
		if state == S.WINDUP: draw_line(Vector2(0, -12), ujung, Color(1.0, 0.7, 0.3, 0.3), 1.0)
		else:
			draw_line(Vector2(0, -12), ujung, Color(1.0, 0.45, 0.1, 0.45), 16.0)
			draw_line(Vector2(0, -12), ujung, Color("ffc94a"), 8.0)
			draw_line(Vector2(0, -12), ujung, Color("fffbe0"), 3.0)
