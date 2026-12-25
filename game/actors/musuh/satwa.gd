extends "res://actors/enemy_minion.gd"
## Musuh benua: bertarung seperti perilaku dasarnya, ditambah jurus berunsur dari K.jurus. K lain: apung, air, belah, ledak.
const JURUS := {      # jarak terdekat, terjauh, lama ancang-ancang, jeda
	"jalur": [30.0, 190.0, 0.8, 5.0], "hujan": [0.0, 210.0, 0.8, 6.5], "cincin": [0.0, 120.0, 0.75, 6.0], "kipas": [40.0, 180.0, 0.6, 4.5],
	"timpa": [0.0, 175.0, 0.6, 5.5], "panggil": [0.0, 200.0, 1.0, 14.0], "selam": [50.0, 220.0, 0.5, 6.5], "kelip": [50.0, 200.0, 0.4, 5.5],
	"tarik": [40.0, 140.0, 0.7, 7.0], "tameng": [0.0, 110.0, 0.35, 8.0], "genang": [0.0, 190.0, 0.6, 7.0], "napas": [0.0, 80.0, 0.7, 5.5],
	"putar": [0.0, 105.0, 0.6, 6.0], "zigzag": [40.0, 170.0, 0.5, 5.5], "pulih": [0.0, 240.0, 0.9, 9.0],
}
const LURUS := ["kipas", "napas", "jalur", "zigzag", "tarik", "timpa"]      # butuh garis pandang
const ISYARAT := {"jalur": "golem_raise", "hujan": "spirit_charge", "cincin": "spirit_charge", "kipas": "fox_charge", "timpa": "boar_charge", "panggil": "spirit_flare", "selam": "snake_hiss",
	"kelip": "rogue_ready", "tarik": "spirit_charge", "tameng": "golem_raise", "genang": "snake_gurgle", "napas": "snake_hiss", "putar": "boar_snort", "zigzag": "boar_snort", "pulih": "spirit_flare", "sabet": "rogue_ready"}
const PELURU := {"api": "fireball", "es": "ice", "angin": "wind"}
var _jr := randf_range(1.0, 3.0)      # jeda jurus khas
var _el := "phys"
var _akhir := ""
var _kerabat := 0        # berapa kali sudah memanggil
var _sisa := 0
var _denyut := 0.0
var _asal := Vector2.ZERO
var _anak := false       # pecahan dari tubuh yang terbelah
var _selam := false:     # di dalam tanah: tak terlihat, tak bisa dipukul
	set(v):
		if v != _selam: Bus.explosion.emit(global_position, 18.0, "tanah")
		_selam = v

func setup(m: Node2D, k: String, p: Vector2, lv: int) -> void:
	super(m, k, p, lv)
	swims = d.get("air", false)
	if elemen != "": _el = elemen

func _fireproof() -> bool: return _el == "api"
func _bad_water(w: float) -> bool:
	if laku != "snake" or swims: return super(w)
	return w > World.DEEP and World.depth_at(position) <= World.DEEP
func _cue_name() -> String: return ISYARAT.get(atk, "") if ISYARAT.has(atk) else super()

func hurt(amount: float, element: String, knock: Vector2) -> void:
	if _selam: return
	if atk == "tameng" and state == S.ATTACK:
		amount *= 0.25
		Sfx.play("parry", global_position, -6.0)
	super(amount, element, knock)

func hit_dist(p: Vector2) -> float: return INF if _selam else super(p)

func _to(s: int, dur := 0.0) -> void:
	if _selam and s != S.ATTACK: _selam = false
	super(s, dur)

# ---------------------------------------------------------------- memilih
func _chase(dt: float, to: Vector2, dist: float) -> void:
	_jr -= dt
	if _jr <= 0.0 and cd <= 0.0 and mgr.may_attack(self):
		var bisa: Array = d.get("jurus", []).filter(func(j: String) -> bool: return _bisa(j, to, dist))
		if bisa.size() > 1: bisa.erase(_akhir)
		if not bisa.is_empty():
			_akhir = bisa.pick_random()
			_sisa = 2
			return _windup(_akhir, JURUS[_akhir][2], to)
	if laku != "snake" or swims: return super(dt, to, dist)
	if dist > 1.0: face = to / dist
	if dist < 46.0 and cd <= 0.0 and mgr.may_attack(self): _windup("gigit", 0.34, to)
	else: _go(to if dist > 34.0 else to.orthogonal() * _side)

func _bisa(j: String, to: Vector2, dist: float) -> bool:
	if dist < JURUS[j][0] or dist > JURUS[j][1] or j in LURUS and not los(position + to): return false
	match j:
		"panggil": return _kerabat < 2
		"pulih": return _luka().size() > 0
	return true

func _luka() -> Array:
	return mgr.list.filter(func(e: Node2D) -> bool: return not e.dead and not e.is_boss and e.hp < e.max_hp * 0.7 and e.position.distance_to(position) < 160.0)

func _windup(name_: String, dur: float, dir: Vector2) -> void:
	super(name_, dur, dir)
	match name_:
		"jalur": _tele = {"type": "line", "len": 172.0, "w": 11.0}
		"kipas": _tele = {"type": "cone", "ang": 0.5, "r": 120.0}
		"napas": _tele = {"type": "cone", "ang": 0.55, "r": 84.0}
		"cincin": _tele = {"type": "circle", "at": [position], "r": 30.0}
		"putar": _tele = {"type": "circle", "at": [position], "r": radius + 22.0}
		"tarik": _tele = {"type": "circle", "at": [position], "r": 140.0}
		"zigzag": _tele = {"type": "line", "len": 95.0, "w": 9.0}
		"sabet": _tele = {"type": "cone", "ang": 1.0, "r": 38.0}
		"timpa":
			_spot = mgr.player_pos()
			_tele = {"type": "circle", "at": [_spot], "r": 40.0}

func _windup_step(dt: float, to: Vector2) -> void:
	super(dt, to)
	if atk == "timpa" and t > t0 * 0.45:
		_spot = position + to.limit_length(180.0)
		_tele.at = [_spot]

# ---------------------------------------------------------------- melepas
func _attack_start(to: Vector2) -> void:
	super(to)
	_denyut = 0.0
	var pp: Vector2 = mgr.player_pos()
	match atk:
		"jalur":
			t = 0.5
			for k in 6:
				var p := position + aim * (28.0 + k * 27.0)
				if World.blocked(p): break
				mgr.tanda(self, p, 17.0, 0.25 + k * 0.11, 0.9, _el)
		"hujan":
			for k in 4: mgr.tanda(self, pp + (Vector2.from_angle(randf() * TAU) * randf_range(28.0, 70.0) if k > 0 else mgr.player_vel() * 0.3), 22.0, 0.8 + k * 0.17, 0.85, _el)
		"cincin":
			for k in 9: _shoot(PELURU.get(_el, "orb"), Vector2.from_angle(aim.angle() + k * TAU / 9.0), 0.6, Vector2.INF, k > 0)
		"kipas":
			var n := 3 if level < 40 else 5
			for k in n: _shoot(PELURU.get(_el, "orb"), aim.rotated((k - (n - 1) * 0.5) * 0.25), 0.65, Vector2.INF, k > 0)
		"timpa":
			t = 0.5
			_asal = position
			vel = (_spot - position) / 0.5
			vz = 130.0; z = 0.1
			Sfx.play("dash", global_position)
		"panggil":
			_kerabat += 1
			_voice("_growl" if laku in ["wolf", "icewolf"] else "_hurt")
			mgr.summon(kind, position, 1 + int(level >= 40), level - 2)
		"selam":
			t = 1.25
			_selam = true
			_spot = Vector2.ZERO
		"kelip":
			var q: Vector2 = pp - mgr.player_vel().normalized().rotated(randf_range(-0.6, 0.6)) * 36.0 if mgr.player_vel() != Vector2.ZERO else pp + to.normalized() * 36.0
			if not World._box(q, 6.0, false) and World.depth_at(q) <= World.DEEP and los(q):
				Bus.explosion.emit(global_position, 14.0, _el)
				position = q
				vel = Vector2.ZERO
				_path.clear()
			t = 0.02
		"sabet":
			t = 0.2
			vel = aim * 110.0
			Sfx.play("slash", global_position)
			if to.normalized().dot(aim) > 0.4: _strike(38.0, 0.9, _el)
		"tarik": t = 0.9; Sfx.play("wind", global_position)
		"tameng": t = 1.6
		"genang": for k in 3: mgr.tanda(self, pp, 28.0, 0.7 + k * 0.75, 0.55, _el)
		"napas": t = 0.8; Sfx.play("fire" if _el == "api" else "spirit_dash", global_position)
		"putar": t = 1.4; _hold("boar_run")
		"zigzag": t = 0.22; vel = aim * 390.0; Sfx.play("dash", global_position)
		"pulih":
			for e: Node2D in _luka() + [self]:
				e.hp = minf(e.max_hp, e.hp + e.max_hp * 0.18)
				e._bar = 2.0
				Bus.explosion.emit(e.global_position, 12.0, "angin")
			Sfx.play("heal", global_position)

func _attack_step(dt: float, to: Vector2) -> void:
	super(dt, to)
	_denyut -= dt
	match atk:
		"selam":
			if _spot == Vector2.ZERO:
				want = _steer(to.normalized()) * 170.0
				if t <= 0.6:
					_spot = position if World._box(mgr.player_pos(), 5.0, false) or to.length() > 190.0 else mgr.player_pos()
					mgr.tanda(self, _spot, 32.0, 0.6, 1.15, _el)
			else: position = position.move_toward(_spot, 420.0 * dt)
		"tarik":
			var pl: Node2D = mgr.player
			if mgr.player_ok() and to.length() < 150.0 and to.length() > 22.0 and float(pl.get("z")) < 10.0: pl.set("vel", mgr.player_vel() - to.normalized() * 560.0 * dt)
		"napas":
			if _denyut <= 0.0:
				_denyut = 0.2
				Bus.explosion.emit(global_position + aim.rotated(randf_range(-0.4, 0.4)) * randf_range(26.0, 78.0), 13.0, _el)
				if to.length() < 84.0 and to.normalized().dot(aim) > 0.8 and los(position + to): _strike(90.0, 0.5, _el)
		"putar":
			want = to.normalized() * 130.0
			if _denyut <= 0.0:
				_denyut = 0.3
				if _strike(radius + 20.0, 0.6, _el): Bus.shake.emit(2.0)
		"zigzag":
			want = aim * 390.0
			if not hit_done and _strike(radius + 6.0, 0.85, _el): hit_done = true

func _landed() -> void:
	if atk != "timpa" or state != S.ATTACK: return
	if World._box(position, 5.0, false): position = _asal      # mendarat di atas pohon atau tebing
	vel = Vector2.ZERO
	Bus.explosion.emit(global_position, 40.0, _el if _el != "phys" else "tanah")
	Bus.shake.emit(4.0)
	Sfx.play("golem_slam", global_position)
	_strike(40.0, 1.15, _el)

func _attack_end() -> void:
	if not ISYARAT.has(atk): return super()
	var to: Vector2 = mgr.player_pos() - position
	match atk:
		"kelip": return _windup("sabet", 0.34, to)
		"tarik": if to.length() < 60.0: return _windup("sabet", 0.4, to)
		"zigzag":
			if _sisa > 0:
				_sisa -= 1
				return _windup("zigzag", 0.26, to.rotated(0.55 * _side * (1 if _sisa else 0)))
		"tameng": mgr.tanda(self, global_position, 48.0, 0.45, 1.1, _el)
	_jr = JURUS.get(_akhir, JURUS.kelip)[3] * randf_range(0.8, 1.25)
	cd = 1.1
	_side = -_side
	_to(S.RETREAT, 0.5)

# ---------------------------------------------------------------- mati
func die(loot := true, hitung := true) -> void: super(loot and not _anak, hitung)

func _on_death() -> void:
	super()
	if d.get("belah", false) and not _anak:
		for s: float in [-1.0, 1.0]:
			var q := position + Vector2(14.0 * s, 4.0)
			if World.blocked(q): q = position
			var e: Node2D = mgr.spawn(kind, q, maxi(0, level - 7))
			e._anak = true
			e.transform = e.transform * Transform2D(0.0, Vector2(0.7, 0.7), 0.0, Vector2.ZERO)
			e.provoke()
	if d.get("ledak", false):      # yang mati menggembung dulu: jauhi
		_dying = 0.9
		var c := get_tree().get_first_node_in_group("combat")
		if c and c.has_method("mark"): c.mark(global_position, 42.0, 0.8, ELEM_COL.get(_el, TELE))

func _death_step(dt: float) -> void:
	if not d.get("ledak", false) or _dying > 0.1 or _dying + dt <= 0.1: return
	Bus.explosion.emit(global_position, 42.0, _el)
	_strike(42.0, 1.0, _el)

# ---------------------------------------------------------------- gambar
func _draw_shadow() -> void: if not _selam: super()
func _draw_status() -> void: if not _selam: super()
func _draw_body() -> void:
	if _selam:      # hanya gundukan yang bergerak
		bayang = []
		for k in 5: draw_circle(Vector2((k - 2) * 5.0, -1.0 - absf(sin(Time.get_ticks_msec() * 0.02 + k)) * 3.0), 3.5 - absf(k - 2.0) * 0.6, Color("6b5642") if k % 2 else Color("8a7257"))
		return
	if laku == "rogue" or not (d.get("apung", false) or atk == "putar" and state == S.ATTACK): super()
	else:
		var off := Vector2(0, -5.0 + sin(Time.get_ticks_msec() * 0.005 + home.x) * 2.0) if d.get("apung", false) else Vector2.ZERO
		var balik := muka().x < 0.0
		if atk == "putar" and state == S.ATTACK: balik = int(t * 14.0) % 2 == 0
		_draw_sprite(off, _frame(), 0, _tint(), balik)
	var warna: Color = ELEM_COL.get(_el, Color.WHITE) if _el != "phys" else Color("ffd9a0")
	if state == S.WINDUP and atk in ["kipas", "cincin", "hujan", "genang", "panggil", "tarik", "napas", "pulih"]: _glow(warna, World.layar(aim) * float(d.r) + Vector2(0, -float(d.tex.y) * 0.45))
	elif state == S.ATTACK and atk == "tameng":
		draw_arc(Vector2(0, -float(d.tex.y) * 0.4), float(d.tex.x) * 0.55, 0.0, TAU, 26, Color(warna, 0.75), 2.0)
		draw_arc(Vector2(0, -float(d.tex.y) * 0.4), float(d.tex.x) * 0.55 + 3.0, t * 6.0, t * 6.0 + 2.2, 12, Color(1, 1, 1, 0.8), 1.0)
	elif state == S.ATTACK and atk == "putar":
		for k in 2: draw_arc(Vector2(0, -7), float(d.r) + 16.0, t * 16.0 + k * PI, t * 16.0 + k * PI + 1.7, 10, Color(warna, 0.85 - k * 0.3), 2.0)
