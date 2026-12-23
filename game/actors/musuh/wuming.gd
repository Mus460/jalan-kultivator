extends "res://actors/musuh/bos_benua.gd"
## Ye Wuming, ketua Nether Moon. Bulan sabit, orang-orang terlupa yang ikut bertarung, menghilang, dan gerhana yang hanya menyisakan satu tempat aman.
var _hilang := false:
	set(v):
		if v != _hilang: _jejak(2 if v else 0)
		_hilang = v
var _teduh := Vector2.INF

func _tabel() -> Dictionary:
	return {"tebas": [1, 0, 78, 0.45, "es", 0, 1, 2], "sabit": [1, 45, 210, 0.7, "phys", 0, 1, 1], "lupa": [1, 0, 220, 0.5, "phys", 0, 0, 1],
		"panggil_lupa": [2, 0, 240, 1.0, "phys", 0, 0, 0], "gerhana": [2, 0, 240, 0.8, "es", 0, 0, 0]}
func _kalimat() -> Dictionary:
	return {1: "Ye Wuming: Pelan-pelan. Ada banyak orang tidur di sini.", 2: "Ye Wuming: Namamu siapa tadi? ...Tidak apa-apa. Nanti semua juga lupa.",
		3: "Ye Wuming: Mereka ke sini karena tidak ada yang mencari mereka. Kamu baru datang sekarang.", "kalah": "Ye Wuming: ...Kamu masih ingat namaku. Sudah lama tidak ada yang begitu."}
func _pembuka() -> String: return "panggil_lupa" if phase == 2 else "gerhana"
func _warna() -> Color: return Color("8fa8ff")
func _pal() -> int: return V.Pal.UNGU

func _mulai(j: String, to: Vector2) -> void:
	if j == "panggil_lupa" and mgr.list.filter(func(e: Node2D) -> bool: return e.kind == "terlupa" and not e.dead).size() >= 2: j = "gerhana"
	super(j, to)

func hurt(amount: float, element: String, knock: Vector2) -> void: if not _hilang: super(amount, element, knock)
func hit_dist(p: Vector2) -> float: return INF if _hilang else super(p)
func _to(s: int, dur := 0.0) -> void:
	if _hilang and s != S.ATTACK: _hilang = false
	super(s, dur)

func _tele_khas() -> void: if atk == "sabit": _tele = {"type": "cone", "ang": 0.3 + 0.12 * phase, "r": 150.0}

func _lepas(_to_: Vector2) -> void:
	match atk:
		"sabit":
			t = 0.35
			Sfx.play("slash", global_position)
			var n := 1 + 2 * phase
			for k in n: _shoot("orb", aim.rotated((k - (n - 1) * 0.5) * 0.22), 0.7, Vector2.INF, k > 0)
		"lupa":
			t = 1.5
			_hilang = true
		"panggil_lupa":
			t = 0.4
			mgr.summon("terlupa", position, 1 + int(phase == 3), level - 3)
		"gerhana":      # semua gelap kecuali satu lingkaran cahaya
			t = 1.9
			_teduh = mgr.player_pos()
			for k in 12:
				var q: Vector2 = mgr.player_pos() + Vector2.from_angle(randf() * TAU) * randf_range(50.0, 80.0)
				if not World._box(q, 6.0, false) and World.depth_at(q) <= World.SHALLOW and los(q):
					_teduh = q
					break
			var c := get_tree().get_first_node_in_group("combat")
			if c and c.has_method("mark"): c.mark(_teduh, 34.0, 1.8, Color(0.55, 1.0, 0.75))
			Sfx.play("bolt_charge", global_position)

func _jalan(_dt: float, to: Vector2) -> void:
	match atk:
		"lupa":
			want = to.normalized() * 120.0 if to.length() > 70.0 else Vector2.ZERO
			if _denyut <= 0.0:
				_denyut = 0.36
				_tanda(mgr.player_pos(), 22.0, 0.6, 0.7, "es")
		"gerhana":
			if t <= 0.1 and _teduh != Vector2.INF:
				for k in 10:
					var q: Vector2 = _teduh + Vector2.from_angle(k * TAU / 10.0) * (62.0 + 34.0 * (k % 2))
					Bus.explosion.emit(q, 26.0, "es")
				Bus.shake.emit(6.0)
				if mgr.player_pos().distance_to(_teduh) > 38.0: _strike(260.0, 1.5, "es")
				_teduh = Vector2.INF

func _attack_end() -> void:
	if atk == "lupa":
		_hilang = false
		_muncul(mgr.player_pos(), 44.0)
		_riwayat.append("tebas")
		_rantai = phase - 1
		return _windup("tebas", 0.42, mgr.player_pos() - position)
	super()

func _draw_shadow() -> void: if not _hilang: super()
func _draw_status() -> void: if not _hilang: super()
func _draw_body() -> void:
	if _hilang:
		bayang = []
		return
	super()
	if atk == "gerhana" and state == S.ATTACK:      # bulan gelap menggantung di atasnya
		var p := Vector2(0, -float(d.tex.y) - 16.0)
		draw_circle(p, 13.0, Color("c9d4ff"))
		draw_circle(p + Vector2(lerpf(0.0, 9.0, clampf(t / 1.9, 0.0, 1.0)), 0), 12.0, Color("0e0f24"))
