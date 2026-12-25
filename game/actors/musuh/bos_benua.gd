extends "res://actors/musuh/bos_kabut.gd"
## Dasar lima bos babak dua: jurus dipilih dari tabel, tiap babak baru dibuka satu ucapan dan satu jurus pembuka,
## dan kalah berarti berhenti melawan. Lembar gambar: 0-3 jalan, 4 ancang, 5 tebas, 6 kalah, 7 merapal.
const V := preload("res://render/vfx/vfx.gd")
const ARENA := 210.0
var _combo := 0          # dibaca render/vfx/pantau.gd untuk arah sabit "tebas"
var _rantai := 0
var _riwayat: Array[String] = []      # jurus terpakai, terbaru di belakang
var _denyut := 0.0
var _sudah := false      # sudah mengucapkan kalimat pembuka
var _kukuh := false      # luka tinggal seperempat sampai jurus pembuka babak baru lepas, supaya rentetan jurus tidak melompati babak ceritanya

## nama: [babak mulai, jarak terdekat, terjauh, ancang-ancang, unsur, ulangan di babak 1, 2, 3]
func _tabel() -> Dictionary: return {}
## 1..3 = ucapan awal babak, "kalah" = ucapan terakhir
func _kalimat() -> Dictionary: return {}
func _pembuka() -> String: return ""
func _warna() -> Color: return Color("ffb070")
func _pal() -> int: return V.Pal.API
func _tele_khas() -> void: pass
func _lepas(_to_: Vector2) -> void: pass
func _jalan(_dt: float, _to_: Vector2) -> void: pass
func _jeda() -> float: return [0.0, 1.5, 1.15, 0.95][phase]

func _ucap(k: Variant) -> void:
	if _kalimat().has(k): Bus.toast.emit(_kalimat()[k])

func _tanda(p: Vector2, r: float, sec: float, mult := 1.0, el := "") -> void: mgr.tanda(self, p, r, sec, mult, el if el != "" else elemen)

func hurt(amount: float, element: String, knock: Vector2) -> void:
	super(amount * (0.25 if _kukuh else 1.0), element, knock)
	if _ganti: _kukuh = true

# ---------------------------------------------------------------- memilih jurus
func _chase(_dt: float, to: Vector2, dist: float) -> void:
	face = to.normalized()
	if not _sudah:
		_sudah = true
		_ucap(1)
	if _ganti:
		_ganti = false
		_ucap(phase)
		return _mulai(_pembuka(), to)
	if cd > 0.0: return _go(to if dist > 76.0 else (-to if dist < 42.0 else to).rotated(1.3 * _side), 1.0 if dist > 76.0 else 0.65)
	var tb := _tabel()
	var bisa := tb.keys().filter(func(j: String) -> bool: return tb[j][0] <= phase and dist >= tb[j][1] and dist <= tb[j][2])
	for k in mini(2, _riwayat.size()): if bisa.size() > 1: bisa.erase(_riwayat[-1 - k])      # dua jurus terakhir tidak diulang bila ada pilihan lain
	if bisa.is_empty(): _go(to)
	else: _mulai(bisa.pick_random(), to)

func _mulai(j: String, to: Vector2) -> void:
	_riwayat.append(j)
	_combo = 0
	_rantai = _tabel()[j][4 + phase]
	_windup(j, _tabel()[j][3], to)

func _windup(name_: String, dur: float, dir: Vector2) -> void:
	super(name_, dur, dir)
	match name_:
		"tebas": _tele = {"type": "cone", "ang": 1.05, "r": 54.0}
		"kilat": _tele = {"type": "line", "len": 160.0, "w": 11.0}
	_tele_khas()

func _windup_step(_dt: float, to: Vector2) -> void:
	if t > t0 * 0.45: aim = to.normalized()      # paruh kedua terkunci, bisa dihindari
	face = aim

func _cue_name() -> String: return {"tebas": "rogue_draw" if t0 > 0.35 else "rogue_ready", "kilat": "rogue_ready"}.get(atk, "rogue_focus")
func _voice(what: String) -> void: if what != "_die": super(what)

func _attack_start(to: Vector2) -> void:
	_denyut = 0.0
	match atk:
		"tebas":
			t = 0.2
			vel = aim * 140.0
			Sfx.play("slash", global_position)
			if to.normalized().dot(aim) > 0.35: _strike(54.0, 0.85, elemen)
		"kilat":
			t = 0.36
			vel = aim * 450.0
			_jejak(1)
			Sfx.play("dash", global_position)
	_lepas(to)

func _attack_step(dt: float, to: Vector2) -> void:
	_denyut -= dt
	if atk == "kilat":
		want = aim * 450.0
		if not hit_done and _strike(radius + 8.0, 1.0, elemen):
			hit_done = true
			Bus.shake.emit(3.0)
	_jalan(dt, to)

func _attack_end() -> void:
	if not _ganti: _kukuh = false
	if _rantai > 0 and mgr.player_ok():
		_rantai -= 1
		_combo += 1
		return _windup(atk, maxf(0.26, float(_tabel()[atk][3]) * 0.55), mgr.player_pos() - position)
	cd = _jeda() * randf_range(0.85, 1.15)
	_side = -_side
	_to(S.RETREAT, 0.45)

func _menyerah() -> void:
	face = position.direction_to(mgr.player_pos())
	Sfx.play("parry", global_position, -4.0, 0.7)
	_ucap("kalah")

# ---------------------------------------------------------------- berpindah tempat
func _aman(p: Vector2) -> bool: return p.distance_to(home) < ARENA and not World._box(p, 6.0, false) and World.depth_at(p) <= World.SHALLOW

## Muncul sejauh r dari sasaran, di tempat terbuka yang sebaris pandang; salah bila tidak ada.
func _muncul(p: Vector2, r: float) -> bool:
	var a0 := randf() * TAU
	for k in 12:
		var q := p + Vector2.from_angle(a0 + k * TAU / 12.0) * r
		if not _aman(q): continue
		var asal := position
		position = q
		if los(p):
			position = asal
			_jejak(2)
			position = q
			vel = Vector2.ZERO
			_path.clear()
			_jejak(0)
			Sfx.play("spirit_dash", global_position)
			return true
		position = asal
	return false

func _jejak(mode: int) -> void:
	var v := _vfx()
	var sz := Vector2(d.tex)
	if v: v.siluet(_tex, Rect2(Vector2(_kolom(), _baris()) * sz, sz), global_position, z, _baris() == 2 and face.x < 0.0, _pal(), mode, 0.45)

# ---------------------------------------------------------------- gambar
func _baris() -> int: return 2 if absf(muka().x) >= absf(muka().y) else (0 if muka().y > 0.0 else 1)
func _kolom() -> int:
	if _kalah >= 0.0 or dead: return 6
	if state in [S.WINDUP, S.ATTACK]:
		if not atk in ["tebas", "kilat"]: return 7
		return 4 if state == S.WINDUP else 5
	return int(_anim) % 4 if vel.length_squared() > 60.0 else 0

func _draw_body() -> void:
	var row := _baris()
	var balik := row == 2 and muka().x < 0.0
	if vel.length() > 220.0 and _kalah < 0.0:
		for k in 4: _draw_sprite(-World.layar(vel) * 0.018 * (k + 1), _kolom(), row, Color(_warna(), 0.42 - k * 0.09), balik)
	_draw_sprite(Vector2.ZERO, _kolom(), row, _tint(), balik)
	if state == S.WINDUP and _kolom() == 7:
		var k := 1.0 - t / t0
		draw_circle(Vector2(0, -float(d.tex.y) - 2.0), 3.0 + 6.0 * k, Color(_warna(), 0.3))
		draw_circle(Vector2(0, -float(d.tex.y) - 2.0), 1.0 + 3.0 * k, Color(_warna(), 0.9))
