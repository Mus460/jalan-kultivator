extends "res://actors/musuh/bos_benua.gd"
## Yun Cang, pendiri Cloudrest yang jadi suara langit. Tiga ketukan yang dulu membuka pintu sekte kini mengguncang; lalu ia ingat bangkunya, dan ragu.
const LAJU := 150.0
var _cincin: Array[Array] = []      # [pusat, jari-jari, sudah kena]
var _ragu := 7.0

func _tabel() -> Dictionary:
	return {"tebas": [1, 0, 78, 0.45, "angin", 1, 2, 1], "kilat": [1, 60, 190, 0.6, "angin", 0, 1, 0], "ketuk": [1, 0, 260, 0.9, "tanah", 0, 0, 0],
		"awan": [1, 40, 260, 0.8, "angin", 0, 1, 0], "pilar": [2, 0, 240, 0.9, "tanah", 0, 0, 0], "guntur": [2, 0, 260, 1.0, "petir", 0, 0, 0]}
func _kalimat() -> Dictionary:
	return {1: "Yun Cang: Pulanglah, Nak. Di atas sini tidak ada apa-apa.", 2: "Yun Cang: Empat ratus tahun aku berdiri. Kamu pikir aku tidak capek?",
		3: "Yun Cang: Bangku itu... masih ada? Yang kakinya pendek sebelah?", "kalah": "Yun Cang: Sudah. Sudah cukup. Tolong, aku mau duduk."}
func _pembuka() -> String: return "guntur" if phase == 2 else "ketuk"
func _warna() -> Color: return Color("dff3ff")
func _pal() -> int: return V.Pal.ANGIN
func speed() -> float: return super() * (0.75 if phase == 3 else 1.0)

func _chase(dt: float, to: Vector2, dist: float) -> void:
	if phase == 3 and not _ganti:
		_ragu -= dt
		if _ragu <= 0.0:      # pedangnya turun: kesempatan yang ia berikan sendiri
			_ragu = randf_range(8.0, 11.0)
			cd = 2.6
			vel = Vector2.ZERO
			Bus.toast.emit(["Yun Cang: ...", "Yun Cang: Angin di puncak masih dingin?", "Yun Cang: Aku yang mengampelas bangku itu. Tiga hari."].pick_random())
			return _to(S.RETREAT, 2.2)
	super(dt, to, dist)

func _retreat(dt: float, to: Vector2, dist: float) -> void:
	if t0 > 2.0: face = to.normalized()
	else: super(dt, to, dist)

func _lepas(_to_: Vector2) -> void:
	var pp: Vector2 = mgr.player_pos()
	match atk:
		"ketuk": t = 1.6
		"awan":
			t = 0.4
			for k in 4 + phase: _tanda(pp + (Vector2.from_angle(randf() * TAU) * randf_range(30.0, 90.0) if k else mgr.player_vel() * 0.3), 28.0, 0.8 + k * 0.14, 0.85, "angin")
		"pilar":      # tiga baris pilar tumbuh dari kakinya
			t = 0.6
			for s: float in [-0.42, 0.0, 0.42]: for k in 6: _tanda(position + aim.rotated(s) * (36.0 + k * 32.0), 20.0, 0.35 + k * 0.13, 0.95, "tanah")
		"guntur":
			t = 0.8
			for k in 9: _tanda(pp + (Vector2.from_angle(k * TAU / 8.0) * 64.0 if k < 8 else Vector2.ZERO), 25.0, 0.8 + k * 0.1, 0.9, "petir")

func _jalan(_dt: float, _to_: Vector2) -> void:
	if atk == "ketuk" and _denyut <= 0.0:
		_denyut = 0.62
		_cincin.append([position, 12.0, false])
		Bus.explosion.emit(global_position, 24.0, "tanah")
		Bus.shake.emit(5.0)
		Sfx.play("golem_slam", global_position)

## Gelombang ketukan: luka hanya di garisnya. Lompat, terbang, atau berkelit menembusnya.
func step(dt: float) -> void:
	super(dt)
	if dead or _kalah >= 0.0: _cincin.clear()
	for c in _cincin:
		c[1] += LAJU * dt
		if not c[2] and absf(mgr.player_pos().distance_to(c[0]) - c[1]) < 8.0:
			c[2] = true
			_strike(230.0, 0.9, "tanah", c[0])
	_cincin = _cincin.filter(func(c: Array) -> bool: return c[1] < 215.0)

func _kolom() -> int:
	if state == S.RETREAT and t0 > 2.0: return 6
	return super()

func _draw_body() -> void:
	for c in _cincin:      # lingkaran dunia digambar lewat titik supaya ikut miring
		var titik := PackedVector2Array()
		for k in 41: titik.append(World.layar(c[0] + Vector2.from_angle(k * TAU / 40.0) * float(c[1]) - position))
		draw_polyline(titik, Color(1.0, 0.93, 0.75, 0.9 - c[1] / 260.0), 3.0)
		draw_polyline(titik, Color(1, 1, 1, 0.9 - c[1] / 260.0), 1.0)
	super()
