extends "res://actors/musuh/bos_benua.gd"
## Yan Shuo, final turnamen. Golok besar dan tawa besar: rangkaian tebasan, kincir api yang mengejar, lompatan, lalu tungku yang mengurung.
var _asal := Vector2.ZERO
var _spot := Vector2.ZERO

func _tabel() -> Dictionary:
	return {"tebas": [1, 0, 78, 0.45, "phys", 1, 2, 3], "kilat": [1, 60, 180, 0.6, "api", 0, 1, 1], "lompatan": [1, 70, 200, 0.65, "api", 0, 0, 1],
		"kincir": [1, 0, 120, 0.75, "api", 0, 0, 0], "lintasan": [2, 50, 220, 0.75, "api", 0, 1, 1], "tungku": [3, 0, 220, 0.9, "api", 0, 0, 0]}
func _kalimat() -> Dictionary:
	return {1: "Yan Shuo: Akhirnya lawan yang matanya tidak takut! Ayo!", 2: "Yan Shuo: HAHA! Nah, begini dong! Baru panas!",
		3: "Yan Shuo: Aduh, lenganku pegal. Sekali lagi, ya? Sekali lagi!", "kalah": "Yan Shuo: Cukup, cukup! Aku menyerah. Eh, kamu sudah makan belum?"}
func _pembuka() -> String: return "kincir" if phase == 2 else "tungku"

func _tele_khas() -> void:
	match atk:
		"kincir": _tele = {"type": "circle", "at": [position], "r": 46.0}
		"lintasan": _tele = {"type": "cone", "ang": 0.12 if phase < 3 else 0.5, "r": 190.0}
		"lompatan":
			_spot = mgr.player_pos()
			_tele = {"type": "circle", "at": [_spot], "r": 50.0}

func _windup_step(dt: float, to: Vector2) -> void:
	super(dt, to)
	if atk == "lompatan" and t > t0 * 0.45:
		_spot = position + to.limit_length(200.0)
		_tele.at = [_spot]

func _lepas(_to_: Vector2) -> void:
	match atk:
		"kincir": t = 1.7 + 0.3 * phase; _hold("spirit_dash")
		"lompatan":
			t = 0.5
			_asal = position
			vel = (_spot - position) / 0.5
			vz = 130.0; z = 0.1
			Sfx.play("dash", global_position)
		"lintasan":
			for s: float in ([0.0] if phase < 3 else [-0.45, 0.0, 0.45]):
				for k in 7:
					var p := position + aim.rotated(s) * (30.0 + k * 27.0)
					if World.blocked(p): break
					_tanda(p, 18.0, 0.22 + k * 0.1, 0.85, "api")
		"tungku":      # dinding api menutup dari luar, tengahnya terakhir: keluar lewat celah
			var pp: Vector2 = mgr.player_pos()
			var celah := randi() % 10
			for k in 10: if k != celah: _tanda(pp + Vector2.from_angle(k * TAU / 10.0) * 74.0, 25.0, 0.7 + k * 0.03, 0.9, "api")
			_tanda(pp, 52.0, 1.5, 1.3, "api")

func _jalan(dt: float, to: Vector2) -> void:
	if atk != "kincir": return
	want = to.normalized() * (125.0 + 20.0 * phase)
	if _denyut <= 0.0:
		_denyut = 0.32
		Bus.explosion.emit(global_position + Vector2.from_angle(t * 9.0) * 34.0, 14.0, "api")
		_strike(44.0, 0.6, "api")

func _landed() -> void:
	if atk != "lompatan" or state != S.ATTACK: return
	if World._box(position, 5.0, false): position = _asal
	vel = Vector2.ZERO
	Bus.explosion.emit(global_position, 50.0, "api")
	Bus.shake.emit(5.0)
	_strike(50.0, 1.2, "api")
	if phase >= 2: for k in 6: _tanda(position + Vector2.from_angle(k * TAU / 6.0) * 72.0, 20.0, 0.5, 0.7, "api")

func _draw_body() -> void:
	super()
	if atk == "kincir" and state == S.ATTACK:
		for k in 3: draw_arc(Vector2(0, -8), 40.0 - k * 5.0, t * 15.0 + k * 0.5, t * 15.0 + k * 0.5 + 2.4, 16, Color("ffcf6a") if k == 0 else Color(1.0, 0.45, 0.15, 0.7), 3.0 - k * 0.6)
