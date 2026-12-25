extends Node2D
## Dasar semua musuh: fisika, indra, status, mesin status AI, gambar. Digerakkan enemies.gd lewat step(dt).
const Gerak := preload("res://actors/gerak.gd")
enum S { WANDER, SUSPECT, CHASE, WINDUP, ATTACK, RETREAT, RETURN }
const HP0 := 35.0
const DMG0 := 8.0
## hp/dmg = pengali; spd px/dtk; sight px; res = pengali elemen (0 = kebal); poise = ambang batal ancang-ancang (bagian max_hp)
const K := {
	"wolf": {"tex": Vector2i(32, 24), "hp": 1.2, "dmg": 0.9, "spd": 84.0, "sight": 165.0, "r": 9.0, "mass": 1.0, "wade": 0.6, "poise": 0.18,
		"res": {"api": 1.25}, "stones": 3, "core": 0.10, "scale": 0.0},
	"icewolf": {"tex": Vector2i(32, 24), "hp": 1.7, "dmg": 1.0, "spd": 88.0, "sight": 170.0, "r": 9.0, "mass": 1.0, "wade": 0.6, "poise": 0.2,
		"res": {"api": 1.6, "es": 0.25}, "stones": 5, "core": 0.16, "scale": 0.0},
	"boar": {"tex": Vector2i(32, 24), "hp": 2.1, "dmg": 1.5, "spd": 58.0, "sight": 135.0, "r": 10.0, "mass": 1.8, "wade": 0.5, "poise": 0.35,
		"res": {"api": 1.15, "angin": 0.8}, "stones": 4, "core": 0.12, "scale": 0.0},
	"fox": {"tex": Vector2i(32, 24), "hp": 1.1, "dmg": 0.8, "spd": 92.0, "sight": 190.0, "r": 8.0, "mass": 0.8, "wade": 0.6, "poise": 0.1,
		"res": {"petir": 0.8}, "stones": 5, "core": 0.18, "scale": 0.0},
	"snake": {"tex": Vector2i(32, 24), "hp": 1.3, "dmg": 1.0, "spd": 50.0, "sight": 150.0, "r": 8.0, "mass": 0.8, "wade": 2.6, "poise": 0.15,
		"res": {"api": 0.8, "es": 1.3}, "stones": 4, "core": 0.10, "scale": 0.45},
	"golem": {"tex": Vector2i(40, 40), "hp": 3.0, "dmg": 1.9, "spd": 28.0, "sight": 130.0, "r": 13.0, "mass": 6.0, "wade": 0.7, "poise": 9.0,
		"res": {"phys": 0.35, "tanah": 0.4, "petir": 0.8, "angin": 0.7, "es": 1.2, "api": 0.8}, "stones": 9, "core": 0.35, "scale": 0.0},
	"firespirit": {"tex": Vector2i(24, 32), "hp": 1.3, "dmg": 1.1, "spd": 66.0, "sight": 170.0, "r": 8.0, "mass": 0.5, "wade": 0.6, "poise": 0.25,
		"res": {"api": 0.0, "es": 2.0, "phys": 0.7, "tanah": 1.2}, "stones": 6, "core": 0.25, "scale": 0.0},
	"rogue": {"tex": Vector2i(24, 32), "hp": 2.4, "dmg": 1.1, "spd": 80.0, "sight": 190.0, "r": 7.0, "mass": 1.0, "wade": 0.6, "poise": 0.2,
		"res": {}, "stones": 14, "core": 0.35, "scale": 0.0},
	"wolfking": {"tex": Vector2i(64, 48), "hp": 110.0, "dmg": 2.2, "spd": 96.0, "sight": 175.0, "r": 18.0, "mass": 8.0, "wade": 0.7, "poise": 9.0,
		"res": {"api": 1.15, "es": 0.8}, "stones": 70, "core": 4.0, "scale": 0.0},
	"naga": {"tex": Vector2i(48, 40), "hp": 90.0, "dmg": 2.4, "spd": 62.0, "sight": 210.0, "r": 15.0, "mass": 20.0, "wade": 2.0, "poise": 9.0,
		"res": {"api": 0.6, "es": 0.7, "petir": 1.15, "angin": 0.8}, "stones": 180, "core": 6.0, "scale": 9.0},
}
## hp keduanya di surga.gd sudah memuat pengerasan yang ada di tumbuh().
const TEBAL := {"lingxiao": 0.85, "yuncang": 0.58}
## Bunyi ancang-ancang per serangan; diputar bersama _windup() dan memuncak tepat saat serangan lepas (audio_v2/TIMING.md).
const CUE := {"seruduk": "boar_charge", "tanduk": "boar_snort", "orb": "fox_charge", "gigit": "snake_hiss", "semprot": "snake_gurgle", "hantam": "golem_raise", "bola": "spirit_charge", "jurus": "rogue_focus", "pil": "rogue_pill"}
const VOICE := {"icewolf": "wolf", "firespirit": "spirit", "wolfking": "king"}   # selain ini nama jenisnya
const TELE := Color(1.0, 0.32, 0.18)
const ELEM_COL := {"api": Color("ff8a3c"), "es": Color("9be8ff"), "petir": Color("d9c2ff"), "angin": Color("b8ffd2"), "tanah": Color("d9a865"), "phys": Color.WHITE}

var mgr: Node2D
const D := preload("res://logic/data.gd")
var kind := "wolf"
var laku := "wolf"      # perilaku dasar, bunyi, dan bentuk lembar gambar; sama dengan kind untuk musuh Pulau Embun
var elemen := ""        # elemen serangan badan bila berbeda dari perilakunya
var level := 0
var hp := 1.0
var max_hp := 1.0
var dmg := 1.0
var vel := Vector2.ZERO
var radius := 9.0
var is_boss := false
var dead := false
var d: Dictionary

var state: int = S.WANDER
var t := 0.0            # sisa waktu keadaan sekarang
var t0 := 1.0
var atk := ""           # serangan terpilih saat WINDUP/ATTACK
var aim := Vector2.RIGHT
var home := Vector2.ZERO
var face := Vector2.RIGHT
var want := Vector2.ZERO
var alert := 0.0
var last_seen := Vector2.ZERO
var slot := 0.0         # sudut kepungan, diatur kawanan
var cd := 0.0
var hit_done := false
var bumped := false
var _tried := false      # frame lalu ingin bergerak
var _still := 0.0        # lama ingin bergerak tetapi diam di tempat
var _still_at := Vector2.INF
var _away := Vector2.ZERO
var _away_t := 0.0       # sedang melepaskan diri dari jepitan
var _detour := 0.0       # sesudah macet: ikuti jalur walau mangsa terlihat
var _no_slip := 0.0     # jeda setelah celah tidak ditemukan; pencariannya mahal bila 24 musuh mentok bersamaan
var leash := 460.0

var z := 0.0            # tinggi lompatan
var vz := 0.0
var burn_t := 0.0
var freeze_t := 0.0
var stun_t := 0.0
var wet_t := 0.0
var wet: bool:
	get: return wet_t > 0.0
var _guard := 0.0
var fear_t := 0.0
var in_water := false
var swims := false
var lag := 0.0          # dt tertunda untuk musuh jauh

var _fear_v := Vector2.ZERO
var _think := 0.0
var _tick := 0.0
var _side := 1.0
var _blind := 0.0       # lama mengejar tanpa garis pandang
var _path: Array[Vector2i] = []
var _rot := 0.0
var _anim := 0.0
var _flash := 0.0
var _bar := 0.0
var _mark := 0.0        # lama tanda ! / ?
var _dying := 0.0
var _splash := 0.0
var _tele := {}         # {type: line|circle|cone, ...} posisi lokal terhadap kaki
var _tex: Texture2D
var _cue: AudioStreamPlayer
var _cue_id := 0
var _cue_pitch := 1.0

## Angka tempur: musuh dasar dari K, musuh peta dari D.TEMPUR yang mewarisi angka perilaku dasarnya.
static func stat(k: String) -> Dictionary:
	if K.has(k): return K[k]
	var v: Dictionary = D.TEMPUR.get(k, {}).duplicate()
	v.merge(K[v.get("laku", "wolf")] if K.has(v.get("laku", "wolf")) else K.wolf)
	return v

## Darah tumbuh sedikit lebih cepat dari serangan pemain (1,2 per tahap) sampai tingkat 24, lalu sejajar supaya tingkat 85 tidak jadi karung pasir.
## Lalu mengeras sampai 3x antara tingkat 6 dan 40, mengimbangi pedang dan jurus yang naik di luar tahap; tanpa ini gerombolan dan bos akhir tumbang sebelum sempat menyerang.
static func tumbuh(lv: int) -> float: return pow(1.22, mini(lv, 24)) * pow(1.2, maxi(0, lv - 24)) * (1.0 + 2.0 * clampf((lv - 6) / 34.0, 0.0, 1.0))

## Separuh tenaga Dao Tree dibalas darah dan serangan musuh sesudah tingkat 6 (JURUS.md bagian 5): tanpa pohon tetap bisa menang, tetapi berat.
static func imbang(lv: int) -> float: return 1.0 + 0.45 * clampf((lv - 6) / 78.0, 0.0, 1.0)

func setup(m: Node2D, k: String, p: Vector2, lv: int) -> void:
	mgr = m; kind = k; level = lv; transform = World.tegak(p); home = p
	d = stat(k)
	laku = d.get("laku", k)
	elemen = d.get("elemen", "")
	max_hp = HP0 * tumbuh(lv) * imbang(lv) * d.hp * TEBAL.get(k, 1.0)
	hp = max_hp
	dmg = DMG0 * pow(1.2, lv) * imbang(lv) * d.dmg
	radius = d.r
	t = randf_range(0.2, 2.0)
	_think = randf() * 0.12
	_anim = randf() * 4.0
	_side = 1.0 if randf() < 0.5 else -1.0
	var sz: Vector2i = d.tex
	_tex = Art.tex("naga_head" if k == "naga" else str(d.get("gambar", k)), Vector2i(sz.x * _cols(), sz.y * (3 if laku == "rogue" else 1)))
	add_to_group("enemies")

func _cols() -> int: return 8 if laku == "rogue" else (2 if laku == "naga" else 6)

# ---------------------------------------------------------------- langkah
func step(dt: float) -> void:
	_flash = maxf(0.0, _flash - dt)
	_bar = maxf(0.0, _bar - dt)
	_mark = maxf(0.0, _mark - dt)
	if dead:
		_dying -= dt
		_death_step(dt)
		if _dying <= 0.0: queue_free()
		queue_redraw()
		return
	cd = maxf(0.0, cd - dt)
	_status(dt)
	if dead: return
	_tried = want.length_squared() > 64.0
	_away_t -= dt
	want = Vector2.ZERO
	if freeze_t <= 0.0 and stun_t <= 0.0:
		_think -= dt
		if _think <= 0.0:
			_think = 0.12
			_sense(0.12)
		t -= dt
		if state == S.WINDUP and _cue: Sfx.follow(_cue, _cue_id, t0 - t, _cue_pitch)
		if fear_t > 0.0 and state != S.ATTACK and z <= 0.0:
			fear_t -= dt
			if state == S.WINDUP: _to(S.CHASE)
			want = _steer(_fear_v) * speed() * 1.2
		else: _ai(dt)
	elif state == S.WINDUP or state == S.ATTACK:
		_to(S.RETREAT, 0.4)
	_phys(dt)
	if vel.length_squared() > 60.0 and freeze_t <= 0.0: _anim += dt * clampf(vel.length() / 9.0, 3.0, 14.0)
	queue_redraw()

func speed() -> float:
	return float(d.spd) * (1.12 if World.is_night() else 1.0) * (0.65 if burn_t > 0.0 and is_boss else 1.0)

func _to(s: int, dur := 0.0) -> void:
	if _cue:      # ancang-ancang batal atau serangan panjang berhenti: bunyinya ikut putus
		if s != S.ATTACK: Sfx.fade(_cue, _cue_id)
		_cue = null
	state = s
	t = dur
	t0 = maxf(dur, 0.01)
	if s != S.WINDUP: _tele = {}

func _windup(name_: String, dur: float, dir: Vector2) -> void:
	atk = name_
	aim = dir.normalized() if dir != Vector2.ZERO else face
	face = aim
	hit_done = false
	_tele = {}
	_to(S.WINDUP, dur)
	_hold(_cue_name(), _cue_speed())

func _cue_name() -> String: return CUE.get(atk, "")
func _cue_speed() -> float: return 1.0
## Bunyi yang terikat pada keadaan sekarang; _to() memudarkannya.
func _hold(n: String, pitch := 1.0) -> void:
	if n == "": return
	_cue = Sfx.play(n, global_position, 0.0, pitch)
	_cue_pitch = pitch
	if _cue: _cue_id = _cue.get_meta("id")
func _voice(what: String) -> void: Sfx.play(VOICE.get(laku, laku) + what, global_position, 0.0, 1.08 if laku == "icewolf" else 1.0)

func _phys(dt: float) -> void:
	var depth := World.depth_at(position)
	var was := in_water
	in_water = depth > World.SHALLOW and z <= 1.0
	var slip := World.on_ice(position) or freeze_t > 0.0
	var w := want
	if in_water:
		var wd := float(d.wade) if swims or depth > 0.25 else 0.85
		w *= minf(wd, 1.0) if state == S.ATTACK else wd     # laju terjangan sudah angka akhir
	if z <= 0.0: vel = vel.move_toward(w, (110.0 if slip else (420.0 if in_water else 760.0)) * dt)
	var delta := vel * dt
	if in_water: delta += World.flow_at(position) * dt * (0.25 if swims else 0.9)
	bumped = false
	if delta.length_squared() > 0.0001:
		var p := _move(delta)
		bumped = vel.length() > 60.0 and p.distance_to(position) < delta.length() * 0.35
		_no_slip -= dt
		if state != S.ATTACK and z <= 0.0 and _no_slip <= 0.0 and (p - position).dot(delta.normalized()) < delta.length() * 0.35:
			var aside := Gerak.slip(position, delta, clampf(radius * 0.45, 3.0, 7.0))
			if aside != Vector2.ZERO:
				bumped = false
				p = _move(aside)
			else: _no_slip = 0.4
		if bumped: vel *= 0.5
		position = p
	if z > 0.0 or vz > 0.0:
		vz -= 520.0 * dt
		z += vz * dt
		if z <= 0.0:
			z = 0.0; vz = 0.0
			_landed()
	if in_water:
		_splash -= dt * (0.4 + vel.length() * 0.02)
		if not was or _splash <= 0.0:
			_splash = 1.0
			if vel.length() > 25.0: Bus.splash.emit(position, 0.3 + radius * 0.03)

func _move(delta: Vector2) -> Vector2: return World.move(position, delta, clampf(radius * 0.45, 3.0, 7.0), z > 6.0)
func _landed() -> void: pass

# ---------------------------------------------------------------- status & kerusakan
func _dao() -> Node2D: return get_tree().get_first_node_in_group("dao_aksi") if is_inside_tree() else null      # status baru hidup di actors/dao_aksi.gd
func punya_status(s: String) -> bool:
	var ak := _dao()
	return ak != null and ak.punya(self, s)

func apply_status(s: String, sec: float) -> void:
	if dead: return
	var ak := _dao()
	if ak:
		if ak.STATUS.has(s): return ak.status(self, s, sec)
		sec *= ak.lama(s)
	if is_boss and (s == "freeze" or s == "stun"):
		if _guard > 0.0: return      # bos kebal sejenak setelah dilumpuhkan, supaya tak bisa dikunci
		_guard = 7.0
		sec *= 0.4
	match s:
		"burn":
			if d.res.get("api", 1.0) > 0.0 and not wet: burn_t = maxf(burn_t, sec)
		"freeze":
			if d.res.get("es", 1.0) < 0.5: return
			freeze_t = maxf(freeze_t, sec * (1.4 if wet else 1.0))
			burn_t = 0.0
		"stun": stun_t = maxf(stun_t, sec * (0.5 if laku == "golem" else 1.0))
		"basah", "wet":
			wet_t = maxf(wet_t, sec); burn_t = 0.0

func _status(dt: float) -> void:
	freeze_t = maxf(0.0, freeze_t - dt)
	stun_t = maxf(0.0, stun_t - dt)
	_guard = maxf(0.0, _guard - dt)
	wet_t = maxf(0.0, wet_t - dt)
	if in_water or World.rain > 0.25:
		wet_t = maxf(wet_t, 3.0)
		burn_t = 0.0
	_tick -= dt
	if _tick > 0.0: return
	_tick = 0.5
	var i := World.idx(position)
	if z <= 2.0 and d.res.get("api", 1.0) > 0.0 and (World.burn[i] > 0.0 or World.ground[i] == World.G.LAVA):
		apply_status("burn", 2.5)
	if burn_t > 0.0:
		burn_t -= 0.5
		_damage(maxf(1.0, max_hp * (0.002 if is_boss else 0.025)) * float(d.res.get("api", 1.0)) * (1.0 + GS.dao.n("terbakar_daya")), "api")

func hurt(amount: float, element: String, knock: Vector2) -> void:
	if dead: return
	var m: float = d.res.get(element, 1.0)
	var ak := _dao()
	if ak: m *= ak.pengali(self, element)
	if freeze_t > 0.0 and (element == "phys" or element == "tanah"):
		m *= 1.5                       # es pecah
		freeze_t = minf(freeze_t, 0.15)
		Sfx.play("ice", global_position, -4.0)
	if element == "api": wet_t = maxf(0.0, wet_t - 1.5)
	elif element == "es" and burn_t > 0.0: burn_t = 0.0
	if state == S.WANDER or state == S.SUSPECT: m *= 1.3   # serangan mendadak
	vel += knock / float(d.mass)
	var real := amount * m
	provoke()
	mgr.alarm(self, 130.0)
	if state == S.WINDUP and real > max_hp * float(d.poise): _to(S.RETREAT, 0.35)
	_flash = 0.12
	if element == "phys": Sfx.play("hit_stone" if laku == "golem" else ("hit_water" if in_water else "hit"), global_position)
	_damage(real, element)
	if not dead and laku != "golem": _voice("_hurt")

func _damage(real: float, element: String) -> void:
	hp -= real
	_bar = 4.0
	Bus.damage_popup.emit(global_position + World.naik(Vector2(0, -float(d.tex.y) * 0.8 - z)), roundi(real), element, false)
	if hp <= 0.0: die()

## Dipukul penjaga sekte. Yang sudah dilukai pemain tetap memberi pemain hasilnya; selain itu tidak ada jarahan, Cultivation, atau hitungan misi.
func diusir(luka: float, dorong: Vector2) -> void:
	if dead: return
	var milik_pemain := hp < max_hp - _dijaga - 0.5
	_dijaga += luka
	vel += dorong / float(d.mass)
	hp -= luka
	_bar = 4.0
	_flash = 0.12
	Sfx.play("hit", global_position, -6.0)
	if hp <= 0.0: die(milik_pemain, milik_pemain)

func provoke() -> void:
	if state == S.WANDER or state == S.SUSPECT or (state == S.RETURN and (is_boss or _may_return_fight())):
		if is_boss and state == S.WANDER and laku == "naga": Sfx.play("roar", global_position)
		elif laku == "wolf" and randf() < 0.3: Sfx.play("howl", global_position, -4.0)
		_mark = 0.7
		alert = 1.0
		_to(S.CHASE)
	last_seen = mgr.player_pos()

## Yang sedang pulang membalas bila dipukul di wilayahnya sendiri; tanpa ini ia pulih sambil dibantai.
func _may_return_fight() -> bool:
	return mgr.player_ok() and position.distance_to(home) < leash * 0.8 and not mgr.in_sanctuary(position)

var _dijaga := 0.0      # luka dari penjaga sekte
func die(loot := true, hitung := true) -> void:
	if dead: return
	dead = true
	hp = 0.0
	_tele = {}
	if _cue: Sfx.fade(_cue, _cue_id)
	_cue = null
	if atk != "padam": _voice("_die")
	_dying = 0.45
	_flash = 0.1
	remove_from_group("enemies")
	if hitung: Bus.enemy_killed.emit(kind, level, global_position)
	if loot: mgr.drop_loot(self)
	_on_death()
	var ak := _dao()
	if ak and loot: ak.mati(self)

func _on_death() -> void: pass
func _death_step(_dt: float) -> void: pass

func hit_dist(p: Vector2) -> float: return maxf(0.0, p.distance_to(global_position + Vector2(0, -radius * 0.5)) - radius)

## Serangan jarak dekat ke pemain; benar bila kena.
func _strike(reach: float, mult := 1.0, element := "phys", from := Vector2.INF) -> bool:
	var pl: Node2D = mgr.player
	if pl == null or not mgr.player_ok(): return false
	if from == Vector2.INF: from = global_position
	if (float(pl.get("z")) >= 14.0 + z and laku != "naga") or pl.global_position.distance_to(from) > reach + 5.0: return false
	_atas_nama(func(_c: Node2D) -> void: pl.hurt(dmg * mult * (1.2 if World.is_night() else 1.0), element, from))
	return true

## Selama f berjalan, luka dan peluru membawa pemiliknya: pohon jurus membalas penyerang yang benar walau ia jauh.
func _atas_nama(f: Callable) -> void:
	var c := get_tree().get_first_node_in_group("combat")
	var dulu: Variant = c.get("sumber") if c else null
	if dulu is Dictionary: c.sumber = {"dari": self}
	f.call(c)
	if dulu is Dictionary: c.sumber = dulu

func _shoot(what: String, dir: Vector2, mult: float, from := Vector2.INF, mute := false) -> void:
	_atas_nama(func(c: Node2D) -> void: if c: c.shoot(what, (global_position + World.naik(Vector2(0, -8)) if from == Vector2.INF else from), dir.normalized(), dmg * mult, "enemy", mute))

func _cast(skill: String, target: Vector2, mult: float) -> void:
	_atas_nama(func(c: Node2D) -> void: if c: c.cast(skill, global_position, target, dmg * mult, "enemy"))

func _sim(fn: String, args: Array) -> void:
	var s := get_tree().get_first_node_in_group("sim")
	if s and s.has_method(fn): s.callv(fn, args)

# ---------------------------------------------------------------- indra & kemudi
func _fireproof() -> bool: return laku == "firespirit" or is_boss

func _sense(dt: float) -> void:
	_detour -= dt
	_unstick(dt)
	if state == S.CHASE and _detour > 0.0 and not swims:
		if _path.is_empty() and _away_t <= 0.0: _path = mgr.path(position, mgr.player_pos())
	elif state != S.CHASE or swims or not mgr.player_ok() or los(mgr.player_pos()):
		_blind = 0.0
		_path.clear()
	else:
		_blind += dt
		if _blind > 1.2:      # kemudi lokal gagal memutari rintangan: minta jalur
			_blind = 0.0
			_path = mgr.path(position, mgr.player_pos())
	_rot = _pick_rot(want_dir)
	if not _fireproof():
		var f := Vector2.ZERO
		for k in 8:
			var o := Vector2.from_angle(k * TAU / 8.0)
			if World.burn[World.idx(position + o * 24.0)] > 0.0: f -= o
		if World.burn[World.idx(position)] > 0.0 and f == Vector2.ZERO: f = -face
		if f != Vector2.ZERO:
			fear_t = 0.6
			_fear_v = f.normalized()
	# Bos yang sedang pulang menyergap lagi bila mangsa masih di wilayahnya.
	if is_boss and state == S.RETURN and mgr.player_ok() and mgr.player_pos().distance_to(home) < leash * 0.8 \
			and position.distance_to(home) < leash and mgr.player_pos().distance_to(position) < float(d.sight) * 1.5:
		provoke()
	if state != S.WANDER and state != S.SUSPECT and state != S.RETURN: return
	var gain := -0.35
	if mgr.player_ok() and state != S.RETURN:
		var to: Vector2 = mgr.player_pos() - position
		var r := float(d.sight) * (1.35 if World.is_night() else 1.0) * (1.0 - 0.45 * World.fog)
		if to.normalized().dot(face) < -0.1: r *= 0.55     # dari belakang lebih sulit terlihat
		if to.length() < r:
			gain = lerpf(3.5, 0.7, to.length() / r)
			last_seen = position + to
	alert = clampf(alert + gain * dt, 0.0, 1.0)
	if alert >= 1.0:
		provoke()
		mgr.alarm(self, 90.0)
	elif alert > 0.35 and state == S.WANDER:
		_mark = 0.9
		_to(S.SUSPECT, 2.4)
	elif alert <= 0.05 and state == S.SUSPECT: _to(S.WANDER)

## Garis pandang setipis titik, badan tidak: di sudut tebing pengejar bisa melihat mangsa tetapi tidak muat lewat.
func _unstick(dt: float) -> void:
	if not _tried or position.distance_to(_still_at) > 1.5:
		_still = 0.0
		_still_at = position
		return
	_still += dt
	if _still < 0.9: return
	_still = 0.0
	var open: Array[Vector2] = []
	for k in 12:
		var v := Vector2.from_angle(k * TAU / 12.0)
		if _move(v * 5.0).distance_to(position) > 3.0: open.append(v)
	if open.is_empty():
		# kantong selebar 1 px di antara batang: geser ke tempat lapang terdekat (di bawah setengah petak, tak bisa menembus tebing)
		var half := clampf(radius * 0.45, 3.0, 7.0)
		for r: float in [3.0, 5.0, 7.0]:
			for k in 12:
				var q := position + Vector2.from_angle(k * TAU / 12.0) * r
				if not World._box(q, half, false) and World.move(q, (q - position).normalized() * 6.0, half).distance_to(q) > 4.0:
					position = q
					return
		return
	_away = open.pick_random()
	_away_t = 0.35
	_detour = 3.0
	_path.clear()

var want_dir := Vector2.RIGHT
func _steer(dir: Vector2) -> Vector2:
	if _away_t > 0.0: return _away
	while state == S.CHASE and not _path.is_empty():
		var at := World.center(_path[0])
		if position.distance_to(at) > 7.0: return position.direction_to(at)
		_path.pop_front()
	want_dir = dir
	return dir.rotated(_rot)

func _bad(p: Vector2) -> bool:
	if World.blocked(p): return true
	var i := World.idx(p)
	if not _fireproof() and (World.burn[i] > 0.0 or World.ground[i] == World.G.LAVA): return true
	return _bad_water(World.depth_at(p))
func _bad_water(w: float) -> bool: return w > World.DEEP and World.depth_at(position) <= World.DEEP

func _pick_rot(dir: Vector2) -> float:
	if dir == Vector2.ZERO: return 0.0
	for a in [0.0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6, 2.3, -2.3]:
		var v := dir.rotated(a * _side)
		if not _bad(position + v * 13.0) and not _bad(position + v * 25.0):
			var r: float = a * _side
			if a < 0.0: _side = -_side     # teruskan menyusuri sisi yang sama
			return r
	return PI

func los(p: Vector2) -> bool:
	if position.distance_to(p) < 36.0: return true
	var n := ceili(position.distance_to(p) / 12.0)
	for k in range(1, n):
		var q := position.lerp(p, float(k) / n)
		if World.blocked(q): return false
	return true

# ---------------------------------------------------------------- mesin status
## Bos menilai dari letak pemain. Selama masih berhadapan talinya lebih panjang: elakan dan pukulannya sendiri menggeser arena pelan-pelan.
func _terlalu_jauh(dist: float) -> bool:
	return mgr.player_pos().distance_to(home) > leash * (1.6 if dist < float(d.sight) else 1.0) if is_boss else position.distance_to(home) > leash

func _ai(dt: float) -> void:
	var pp: Vector2 = mgr.player_pos()
	var to := pp - position
	var dist := to.length()
	if state >= S.CHASE and state != S.RETURN:
		if not mgr.player_ok(): _to(S.RETURN)
		elif state != S.ATTACK and state != S.WINDUP and (_terlalu_jauh(dist) or dist > float(d.sight) * 2.6 or mgr.in_sanctuary(position)): _to(S.RETURN)
	match state:
		S.WANDER: _wander(dt)
		S.SUSPECT:
			if last_seen != Vector2.ZERO and last_seen.distance_to(position) > 4.0: face = position.direction_to(last_seen)
			if t < 1.5: want = _steer(face) * speed() * 0.35
			if t <= 0.0: _to(S.WANDER, 1.0)
		S.CHASE: _chase(dt, to, dist)
		S.WINDUP:
			_windup_step(dt, to)
			if t <= 0.0:
				_to(S.ATTACK, 0.3)
				_attack_start(to)
		S.ATTACK:
			_attack_step(dt, to)
			if t <= 0.0 and z <= 0.0: _attack_end()
		S.RETREAT:
			_retreat(dt, to, dist)
			if t <= 0.0: _to(S.CHASE)
		S.RETURN:
			alert = 0.0
			# bos yang pengejarnya masih menempel pulih pelan: selangkah melewati tali tidak menghapus pertarungan, tetapi memanahnya dari luar tetap percuma
			hp = minf(max_hp, hp + max_hp * (0.03 if is_boss and mgr.player_ok() and dist < float(d.sight) * 1.5 else 0.12) * dt)
			face = position.direction_to(home)
			want = _steer(face) * speed()
			if position.distance_to(home) < 24.0 or t < -14.0:
				home = position if not is_boss else home
				_to(S.WANDER, 1.0)

func _wander(_dt: float) -> void:
	if t <= 0.0:
		t = randf_range(1.2, 3.5)
		# Wilayah jelajah bergeser perlahan ke arah pemain supaya padang tidak terasa kosong.
		var pp: Vector2 = mgr.player_pos()
		if not is_boss and pp.distance_to(home) > 170.0 and randf() < (0.6 if World.is_night() else 0.35):
			var h := home.move_toward(pp, 55.0)
			if not _bad(h) and h.distance_to(World.spawn) > 272.0: home = h
		if randf() < 0.45: want_dir = Vector2.ZERO
		else:
			want_dir = Vector2.from_angle(randf() * TAU)
			if position.distance_to(home) > 80.0: want_dir = position.direction_to(home)
			face = want_dir
	if want_dir != Vector2.ZERO:
		want = _steer(want_dir) * speed() * 0.35
		if want != Vector2.ZERO: face = want.normalized()

func _go(dir: Vector2, k := 1.0) -> void:
	# bos yang menjauh berputar ke rumahnya: tanpa ini ia menyeret pengejarnya melewati tali, lalu pulang dan pulih di tengah pertarungan
	if is_boss and state != S.RETURN and position.distance_to(home) > leash * 0.5 and dir.normalized().dot(position.direction_to(mgr.player_pos())) < 0.5: dir = position.direction_to(home)
	want = _steer(dir.normalized()) * speed() * k

func _chase(_dt: float, _to_: Vector2, _dist: float) -> void: pass
func _windup_step(_dt: float, _to_: Vector2) -> void: pass
func _attack_start(_to_: Vector2) -> void: pass
func _attack_step(_dt: float, _to_: Vector2) -> void: pass
func _attack_end() -> void: _to(S.RETREAT, 0.7)
func _retreat(_dt: float, to: Vector2, dist: float) -> void:
	if dist < 80.0: _go(-to.rotated(0.7 * _side), 0.8)
	face = to.normalized()

# ---------------------------------------------------------------- gambar
func _draw() -> void:
	_draw_shadow()
	_draw_body()
	if dead: return
	_draw_status()
	if not is_boss and _bar > 0.0 or (not is_boss and state >= S.CHASE and state != S.RETURN): _draw_bar()
	_draw_mark()

func _draw_shadow() -> void:
	if in_water or World.miring: return
	var w := radius * 2.6 * (1.0 - clampf(z / 90.0, 0.0, 0.6))
	draw_texture_rect(Art.tex("shadow", Vector2i(24, 10)), Rect2(-w * 0.5, -w * 0.2, w, w * 0.4), false, Color(1, 1, 1, 0.8 if not dead else 0.3))

func _frame() -> int:
	if state == S.WINDUP: return 4
	if state == S.ATTACK: return 5
	return int(_anim) % 4 if vel.length_squared() > 60.0 else 0

func _tint() -> Color:
	if _flash > 0.0: return Color(4, 4, 4)
	if freeze_t > 0.0: return Color(0.55, 0.85, 1.35)
	if burn_t > 0.0: return Color(1.35, 0.85, 0.6)
	if wet: return Color(0.8, 0.88, 1.0)
	return Color.WHITE

func muka() -> Vector2: return World.layar(face)      # arah hadap di layar
func _draw_body() -> void: _draw_sprite(Vector2.ZERO, _frame(), 0, _tint())

var bayang := []       # lihat player.gd
func _draw_sprite(off: Vector2, col: int, row: int, tint: Color, flip := muka().x < 0.0) -> void:
	var sz := Vector2(d.tex)
	if dead: tint.a = clampf(_dying / 0.45, 0.0, 1.0)
	var sink := 0.0
	if in_water and z <= 0.0:
		sink = clampf(World.depth_at(position) * 11.0, 2.0, sz.y * 0.42) + sin(_anim * 0.8 + position.x * 0.05) * 0.8
		sink = roundf(sink)
	bayang = [_tex, Rect2(col * sz.x, row * sz.y, sz.x, sz.y), flip, z] if sink <= 0.0 and not dead else []
	off += Vector2(0, -z)
	if state == S.WINDUP: off += Vector2(-World.layar(aim).x * 2.0 + (1.0 if t < 0.2 and int(t * 60.0) % 4 < 2 else 0.0), 0)
	if state == S.WINDUP and tint == Color.WHITE and t < 0.16: tint = Color(1.7, 1.25, 1.1)
	off = off.round()
	draw_set_transform(off, 0.0, Vector2(-1.0 if flip else 1.0, 1.0))
	draw_texture_rect_region(_tex, Rect2(-sz.x * 0.5, -sz.y + sink, sz.x, sz.y - sink), Rect2(col * sz.x, row * sz.y, sz.x, sz.y - sink), tint)
	draw_set_transform(Vector2.ZERO)
	if sink > 0.0:
		var w := radius * (1.0 + 0.12 * sin(_anim))
		draw_line(Vector2(-w, 0), Vector2(w, 0), Color(0.85, 0.95, 1.0, 0.55), 1.0)
		draw_line(Vector2(-w * 0.6, 2), Vector2(w * 0.7, 2), Color(0.85, 0.95, 1.0, 0.25), 1.0)

func _top() -> float: return -float(d.tex.y) - z + (4.0 if laku != "golem" else 0.0)

func _draw_status() -> void:
	var now := Time.get_ticks_msec() * 0.001
	if burn_t > 0.0:
		var ft := Art.tex("flame_loop", Vector2i(96, 24))
		for k in (3 if is_boss else 1):
			draw_texture_rect_region(ft, Rect2(-8 + (k - (1 if is_boss else 0)) * 14, -20 - z, 16, 24), Rect2(((int(now * 10.0) + k * 2) % 6) * 16, 0, 16, 24), Color(1, 1, 1, 0.85))
	if freeze_t > 0.0:
		var r := radius * 1.1
		draw_colored_polygon(PackedVector2Array([Vector2(-r, 1), Vector2(-r * 0.7, _top() * 0.7), Vector2(0, _top() * 0.95), Vector2(r * 0.8, _top() * 0.65), Vector2(r, 1)]), Color(0.65, 0.92, 1.0, 0.38))
		draw_line(Vector2(-r * 0.5, _top() * 0.6), Vector2(-r * 0.2, _top() * 0.25), Color(1, 1, 1, 0.8))
	if stun_t > 0.0:
		for k in 3:
			var a := now * 5.0 + k * TAU / 3.0
			draw_rect(Rect2((Vector2(cos(a) * radius * 0.9, sin(a) * 2.5 + _top())).round(), Vector2(2, 2)), Color("ffe27a"))
	if wet and not in_water:
		for k in 2:
			var f := fposmod(now * 1.3 + k * 0.5, 1.0)
			draw_rect(Rect2(roundf((k - 0.5) * radius), roundf(lerpf(_top() * 0.6, 0.0, f)), 1, 2), Color(0.6, 0.85, 1.0, 0.8))

func _draw_bar() -> void:
	var w := 18.0
	var y := roundf(_top() - 5.0)
	draw_rect(Rect2(-w * 0.5 - 1, y - 1, w + 2, 4), Color("1a1420"))
	draw_rect(Rect2(-w * 0.5, y, maxf(1.0, roundf(w * hp / max_hp)), 2), Color("e2574c").lerp(Color("ffb35c"), 0.0 if burn_t <= 0.0 else 0.7))

func _draw_mark() -> void:
	if _mark <= 0.0: return
	var p := Vector2(-1, roundf(_top() - 16.0 - 3.0 * sin(minf(_mark, 0.5) * TAU)))
	if state == S.SUSPECT:
		var c := Color("ffe27a")
		for o in [Rect2(-2, 0, 5, 1), Rect2(2, 1, 1, 2), Rect2(0, 3, 2, 1), Rect2(0, 4, 1, 1), Rect2(0, 6, 1, 1)]:
			draw_rect(Rect2(p + o.position, o.size), c)
	elif state >= S.CHASE:
		draw_rect(Rect2(p, Vector2(2, 5)), Color("ff5a4a"))
		draw_rect(Rect2(p + Vector2(0, 6), Vector2(2, 2)), Color("ff5a4a"))
