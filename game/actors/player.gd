extends Node2D
## Pemain: fisika berinersia, renang, Langkah Awan, terbang pedang, combo, jurus, meditasi, kesengsaraan, kamera.
const D := preload("res://logic/data.gd")
const Gerak := preload("res://actors/gerak.gd")
const Aura := preload("res://render/aura.gd")
const Aktif := preload("res://logic/jurus/aktif.gd")
const AGUNG_KEYS := {"aura": KEY_Z, "pedang": KEY_X, "dharma": KEY_C, "domain": KEY_V}      # aksi "agung1".."agung4"
const SPEED := 98.0
const FLY_SPEED := 172.0
const FLY_Z := 14.0
const FLY_QI := 3.5             # per detik
const LARI := 0.5               # tambahan laju bila berjalan lurus terus di luar pertarungan
const DASH_SPEED := 400.0
const DASH_SEC := 0.16
const DASH_CD := 0.75
const RESPAWN_SEC := 3.2
const SASH := {"api": Color("e2503c"), "es": Color("7cc8f0"), "petir": Color("a07cf0"), "angin": Color("58c890"), "tanah": Color("d8a04c")}
const SASH_N := 8
const SASH_LEN := 2.1

var vel := Vector2.ZERO
var z := 0.0
var flying := false
var meditating := false
var _langkah := Vector2.ZERO      # arah jalan yang diminta langkah lalu
var facing := Vector2.DOWN
var cooldowns := {}                 # id jurus / "dash" -> sisa detik
var dead := false
var swimming := false
var aim_override := Vector2.INF     # uji otomatis: gantikan kursor
var move_override := Vector2.INF
var cam: Camera2D

var _lari := 0.0                    # 0 jalan biasa .. 1 lari penuh
var _lurus_t := 0.0                 # detik berjalan lurus
var _awas_t := 0.0
var _awas := false                  # ada yang memburu pemain
var _jalan: Node                    # logic/perjalanan.gd
var _dash_t := 0.0
var _dash_dir := Vector2.DOWN
var _inv := 0.0                     # sisa detik kebal
var _atk_t := 0.0
var _atk_i := -1
var _atk_dir := Vector2.DOWN
var _atk_hit := false
var _atk_queue := false
var _combo_t := 0.0
var _hold_attack := false
var _jenis := "pedang"               # jenis senjata di tangan
var _baris: Array = []               # baris combo yang sedang berjalan, lihat logic/jurus/senjata.gd
var _tarik := -1.0                   # detik tali busur ditarik; -1 = tidak menarik
var _cast_t := 0.0
var _hurt_t := 0.0
var _flash := 0.0
var _calm := 99.0                   # detik sejak terakhir terluka
var _burn := 0.0
var _chill := 0.0
var _stun := 0.0
var _wet := 0.0
var _tick := 0.0
var _med_t := 0.0
var _med_held := false
var _walk := 0.0
var _step := 0.0
var _in_water := false
var _stroke := 0.0
var _cue: AudioStreamPlayer          # hitungan sambaran kesengsaraan
var _cue_id := 0
var _sit: AudioStreamPlayer
var _sit_id := 0
var _lead := Vector2.ZERO
var _aura := 0.0
var _deny_t := 0.0
var _buf := ""                       # jurus atau "dash" yang ditekan sesaat terlalu dini
var _buf_t := 0.0
var _muatan := {}                    # jurus bermuatan (bentuk "isi"): id -> [sisa, detik terisi penuh lagi]
var _no_slip := 0.0                 # jeda setelah celah tidak ditemukan (pencariannya 0,4 md)
var _puffs: Array[Dictionary] = []
var _sash: Array[PackedVector2Array] = []
var _sash_old: Array[PackedVector2Array] = []
var _trib := {}                     # {total, n, t, lock, marks}
var _tex: Texture2D
var _undak := -1                     # undak aura yang sedang terpasang

func _ready() -> void:
	add_to_group("player")
	_jalan = get_tree().get_first_node_in_group("jalan")
	for i in 4:      # bus.gd boleh mendaftarkannya lebih dulu dengan tombol lain
		var aksi := "agung%d" % (i + 1)
		if InputMap.has_action(aksi): continue
		InputMap.add_action(aksi)
		var ev := InputEventKey.new()
		ev.physical_keycode = AGUNG_KEYS.values()[i]
		InputMap.action_add_event(aksi, ev)
	_tex = Art.tex("player", Vector2i(192, 96))
	position = World.spawn
	if GS.pos != Vector2.ZERO:      # disimpan waktu terbang di atas pohon atau tebing: turun di pijakan terdekat, bukan kembali ke gerbang
		var p := GS.pos if not World.blocked(GS.pos) else World.lapang(GS.pos, false)
		if not World.blocked(p): position = p
	cam = Camera2D.new()
	cam.top_level = true
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = World.N * World.T
	cam.limit_bottom = World.N * World.T
	add_child(cam)
	if World.miring:
		cam.enabled = false
		transform = World.tegak(position)
	else: cam.make_current()
	_reset_view()
	Bus.tribulation_started.connect(_on_tribulation)

func _reset_view() -> void:
	_lead = Vector2(0, -10)
	cam.global_position = position.round() + _lead
	cam.reset_smoothing()
	_sash.clear()
	_sash_old.clear()
	for k in 2:
		var a := PackedVector2Array()
		for i in SASH_N: a.append(_anchor(k) + Vector2(0, i * SASH_LEN))
		_sash.append(a)
		_sash_old.append(a.duplicate())

# ---------------------------------------------------------------- API
func aim_pos() -> Vector2: return aim_override if aim_override != Vector2.INF else _incar() if Bus.sentuh else get_global_mouse_position()

## Layar sentuh tidak punya kursor: musuh terdekat, atau lurus ke depan.
func _incar() -> Vector2:
	var at := position + facing * 60.0
	var dekat := 190.0
	for e in get_tree().get_nodes_in_group("enemies"):
		var d := position.distance_to(e.position)
		if d < dekat and float(e.get("hp")) > 0.0: dekat = d; at = e.position
	return at

func _dao() -> Node2D: return get_tree().get_first_node_in_group("dao_aksi")
func hurt(dmg: float, element: String, from: Vector2) -> void:
	var ak := _dao()
	if ak and _dash_t > 0.0 and not dead and dmg > 0.0: ak.nyaris(from)
	if dead or _inv > 0.0 or dmg <= 0.0: return
	if element == "petir" and is_wet(): dmg *= 1.5
	var cb := _combat()
	if cb: dmg = cb.jurus.serap(dmg, element, from)
	if dmg <= 0.0:      # tertahan perisai jurus
		_inv = 0.2
		return
	_stop_meditation()
	_inv = 0.45
	_hurt_t = 0.22
	_calm = 0.0
	if from != Vector2.INF and from.distance_to(position) > 0.5:
		vel += from.direction_to(position) * (150.0 if element != "petir" else 40.0) * (0.6 if flying else 1.0)
	Sfx.play("hurt", position)
	Bus.shake.emit(clampf(dmg / GS.max_hp() * 22.0, 1.5, 6.0))
	var lalu := GS.hp / GS.max_hp()
	if ak: dmg = ak.terluka(dmg, element, from)
	if dmg > 0.0:
		_lose(dmg, element)
		if dead: return
		if ak: ak.usai_luka(lalu, element, from)
	match element:
		"api": apply_status("burn", 2.5)
		"es": apply_status("freeze", 1.8)
		"petir": apply_status("stun", 0.25)

## Status pada pemain: freeze = lamban, bukan beku total.
func apply_status(s: String, sec: float) -> void:
	match s:
		"burn":
			if not is_wet(): _burn = maxf(_burn, sec)
		"freeze": _chill = maxf(_chill, sec)
		"stun": _stun = maxf(_stun, minf(sec, 0.4))
		"wet":
			_wet = maxf(_wet, sec)
			_burn = 0.0

func is_wet() -> bool: return _wet > 0.0
## Tidak sedang melangkah: terdorong pukulan atau hentakan senjata sendiri tetap dihitung diam. Dibaca pohon jurus ("aku:diam").
func diam() -> bool: return _langkah.length() < 0.15 and _dash_t <= 0.0

func _lose(n: float, element: String) -> void:
	n *= GS.LUKA[GS.kesulitan]
	GS.hp = maxf(0.0, GS.hp - n)
	_flash = 0.1
	Bus.damage_popup.emit(global_position + World.naik(Vector2(0, -28 - z)), maxi(1, roundi(n)), element, true)
	if GS.hp <= 0.0: _die()

func _die() -> void:
	dead = true
	_hold_attack = false
	flying = false
	_atk_t = 0.0
	_tarik = -1.0
	_dash_t = 0.0
	_burn = 0.0
	_trib = {}
	Sfx.fade(_cue, _cue_id)
	_clear_marks()
	# Panel kekalahan menjeda pohon adegan; pewaktu SceneTree tetap berjalan saat dijeda.
	get_tree().create_timer(RESPAWN_SEC).timeout.connect(_respawn)
	Bus.player_died.emit()

func _respawn() -> void:
	dead = false
	var en := get_node_or_null("../Enemies")
	position = World.luar_arena() if en and en.tamu else World.spawn      # bos cerita berdiri di alun-alun: jangan bangun di kakinya
	vel = Vector2.ZERO
	z = 0.0
	GS.hp = GS.max_hp()
	GS.qi = GS.max_qi()
	_inv = 2.0
	_chill = 0.0
	_stun = 0.0
	_calm = 99.0
	cooldowns.clear()
	_reset_view()
	Bus.player_respawned.emit()

# ---------------------------------------------------------------- masukan
func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_released("attack"): _hold_attack = false      # juga saat tumbang, supaya tidak menyerang sendiri setelah bangkit
	if e.is_echo() or dead: return
	if _jalan and _jalan.sedang() and ["attack", "dash", "interact", "meditate"].any(func(a: String) -> bool: return e.is_action_pressed(a)): _jalan.henti()
	if e.is_action_pressed("attack"):
		_hold_attack = true
		attack()
	elif e.is_action_pressed("dash"): _press("dash")
	elif e.is_action_pressed("interact"): interact()
	elif e.is_action_pressed("fly"): toggle_fly()
	elif e.is_action_pressed("jalan"):
		if _jalan: _jalan.saklar()
	elif e.is_action_pressed("heal"): GS.use_pill("p_heal")
	elif e.is_action_pressed("ganti"): GS.tukar_senjata()
	elif e.is_action_pressed("breakthrough"): GS.try_breakthrough()
	elif e.is_action_pressed("meditate"):
		if meditating: _stop_meditation()
		else: meditate()
	elif e.is_action_released("meditate"):
		if meditating and _med_t > 0.6: _stop_meditation()    # ditahan = lepas berhenti; ketuk = tetap duduk
	else:
		for i in GS.petak.size():
			if GS.petak[i] != "" and e.is_action_pressed("skill%d" % (i + 1)): _press(GS.petak[i])
		for i in 4:
			if e.is_action_pressed("agung%d" % (i + 1)): _press(AGUNG_KEYS.keys()[i])

## Tombol yang ditekan saat pusing atau sesaat sebelum jeda habis tetap jadi, bukan hilang.
func _press(what: String) -> void:
	_buf = ""
	if _stun > 0.0 or cooldowns.get(what, 0.0) > 0.0:
		_buf = what
		_buf_t = 0.25
	elif what == "dash": dash()
	elif AGUNG_KEYS.has(what): agung(what)
	else: cast(what)

func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT: _hold_attack = false

func _move_input() -> Vector2:
	if move_override != Vector2.INF: return move_override
	var v := Input.get_vector("left", "right", "up", "down")
	if _jalan and _jalan.sedang():
		if v == Vector2.ZERO: return _jalan.arah()
		_jalan.henti()
	return (World.MIRING.affine_inverse() * v).normalized() * v.length() if World.miring else v

# ---------------------------------------------------------------- tindakan
func _combat() -> Node: return get_tree().get_first_node_in_group("combat")

func _deny(text: String) -> void:
	if _deny_t > 0.0: return
	_deny_t = 0.8
	Bus.toast.emit(text)
	Sfx.play("denied")

func attack() -> void:
	if dead or _stun > 0.0: return
	_stop_meditation()
	if _atk_t > 0.0:
		_atk_queue = true
		return
	if _combat() == null: return
	if _jenis != "busur": _pukul((_atk_i + 1) % D.Senjata.SENJATA[_jenis].combo.size() if _combo_t > 0.0 else 0)
	elif not _hold_attack: _pukul(0)
	elif _tarik < 0.0: _tarik = 0.0

func _pukul(i: int) -> void:
	_tarik = -1.0
	_atk_i = i
	_baris = _combat().senjata.baris(_jenis, i)
	_atk_t = _baris[0]
	_atk_hit = false
	_atk_queue = false
	_atk_dir = position.direction_to(aim_pos())
	if _atk_dir == Vector2.ZERO: _atk_dir = facing
	facing = _atk_dir
	_combat().senjata.bunyi(_jenis, i, position)
	if not swimming: vel += _atk_dir * float(_baris[4])

## Senjata bisa berganti dari banyak jalan (Tas, tombol, simpanan dimuat), jadi dicek tiap langkah seperti aura.
func _pasang_senjata() -> void:
	var j := GS.jenis_senjata()
	if j == _jenis: return
	_jenis = j
	_tex = Art.tex("player" if j == "pedang" else "player_" + j, Vector2i(192, 96))
	var v := get_tree().get_first_node_in_group("vfx")
	if v: for m: ShaderMaterial in [v._mat, v._tmat]: m.set_shader_parameter("pl_tex", _tex)      # bayangan lesatan ikut memegang senjata yang sama
	_atk_hit = true      # sisa ayunan tetap ditunggu, supaya menukar senjata bukan cara melewati jeda palu
	_atk_i = -1
	_combo_t = 0.0
	_tarik = -1.0

func cast(id: String) -> void:
	if dead or _stun > 0.0 or _combat() == null: return
	var baru: bool = Aktif.AKTIF.has(id)
	if baru:
		var alat := Aktif.senjata(id)
		if not id in GS.dao.jurus_terbuka(): return _deny("%s belum terbuka di Dao Tree" % Aktif.AKTIF[id].n)
		if alat != "" and alat != GS.dao.senjata(): return _deny("%s butuh %s di tangan" % [Aktif.AKTIF[id].n, preload("res://logic/jurus/senjata.gd").SENJATA[alat].n])
	elif not GS.skills.has(id): return _deny("%s belum kamu pelajari. Temui Wen Yu" % D.SKILLS[id].name)
	var a: Dictionary = Aktif.AKTIF[id] if baru else D.SKILLS[id]
	var cabang := Aktif.cabang(id)
	if cooldowns.get(id, 0.0) > 0.0: return
	if GS.dao.dilarang(id): return _deny("Dao yang kamu pilih menutup jurus ini")
	var qi: float = GS.qi
	if not GS.spend_qi(a.qi * (1.0 - GS.dao.n("ongkos") - GS.dao.n(cabang + "_ongkos"))): return _deny("Qi tidak cukup")
	_stop_meditation()
	var jeda: float = float(a.cd) * (1.0 - GS.dao.n("jeda") - GS.dao.n(cabang + "_jeda"))
	cooldowns[id] = jeda
	var isi := int(GS.dao.bentuk(id).get("isi", 0))
	if isi > 0:      # isi + 1 rapalan tiap satu jeda
		var m: Array = _muatan.get(id, [0, 0.0])
		if GS.play_time >= m[1]: m = [isi + 1, GS.play_time + jeda]
		m[0] -= 1
		cooldowns[id] = 0.3 if m[0] > 0 else maxf(0.3, m[1] - GS.play_time)
		_muatan[id] = m
	var at := aim_pos()
	if at.distance_to(position) < 2.0: at = position + facing * 20.0
	facing = position.direction_to(at)
	_cast_t = 0.24
	_atk_t = 0.0
	var cb := _combat()
	cb.sumber = {"jurus": id}
	if baru: cb.jurus.rapal(id, position, at, GS.atk(), "player")
	else:
		var dmg: float = GS.atk() * GS.skill_mult(id)
		cb.cast(id, position, at, dmg, "player")
		var ulang := float(GS.dao.bentuk(id).get("ulang", 0.0))
		if ulang > 0.0: cb.later(ulang, func() -> void: cb.cast(id, position, at, dmg, "player"))
	cb.sumber = {}
	if cb.dao: cb.dao.rapal_usai(id, id if not baru else GS.root_element if cabang == "qi" else Aktif.unsur(id), at, qi)

## Jurus agung: kebal selama ancang-ancang, dan topeng apa pun pasti terbuka sesudahnya.
func agung(id: String) -> void:
	var cb := _combat()
	if dead or _stun > 0.0 or cb == null or cooldowns.get(id, 0.0) > 0.0: return
	var kurang := GS.agung_kurang(id)
	if kurang != "": return _deny("%s terkunci. %s" % [D.AGUNG[id].name, kurang])
	var qi: float = GS.qi
	if not GS.spend_qi(GS.agung_qi(id) * (1.0 - GS.dao.n("ongkos"))): return _deny("Qi tidak cukup")
	_stop_meditation()
	if not Sekte.samar.topeng().is_empty(): Sekte.samar.lepas(true)
	cooldowns[id] = float(D.AGUNG[id].cd) * (1.0 - GS.dao.n("jeda"))
	var at := aim_pos()
	if at.distance_to(position) > 2.0: facing = position.direction_to(at)
	var siap: float = cb.AGUNG[id].kena
	_cast_t = siap
	_atk_t = 0.0
	_inv = maxf(_inv, siap + 0.15)
	cb.sumber = {"jurus": id}
	cb.agung(id, position, at, GS.atk())
	cb.sumber = {}
	if cb.dao: cb.dao.rapal_usai(id, "phys", at, qi)

## Dicek tiap langkah karena tahap bisa berubah dari banyak jalan: terobosan, topeng, atau simpanan yang dimuat.
func _pasang_aura() -> void:
	var u: int = GS.Ranah.undak_aura(Sekte.samar.tahap_tampak())
	if u == _undak: return
	_undak = u
	Aura.pasang(self, u, (SASH.get(GS.root_element, SASH.api) as Color).lightened(0.12))

## Langkah Awan: melesat kebal sesaat. Bayangannya digambar render/vfx.
func dash() -> void:
	if dead or _stun > 0.0 or cooldowns.get("dash", 0.0) > 0.0: return
	_stop_meditation()
	var i := _move_input()
	_dash_dir = i.normalized() if i != Vector2.ZERO else facing.normalized()
	facing = _dash_dir
	_dash_t = DASH_SEC * maxf(0.4, 1.0 + GS.dao.n("hindar_jauh"))
	_inv = maxf(_inv, _dash_t + 0.08)
	_atk_t = 0.0
	cooldowns["dash"] = DASH_CD * maxf(0.4, 1.0 - GS.dao.n("hindar_jeda"))
	Sfx.play("dash", position)
	for k in 5: _puffs.append({"p": position + Vector2(randf_range(-7, 7), randf_range(-3, 3) - z), "v": -_dash_dir * randf_range(10, 40), "t": randf_range(-0.06, 0.0)})
	if _in_water: Bus.splash.emit(position, 0.8)

func meditate() -> void:
	if dead or meditating or flying: return
	if World.depth_at(position) > World.SHALLOW: return _deny("Duduk di air? Cari tanah kering dulu")
	if World.burn[World.idx(position)] > 0.0: return _deny("Tanah di bawahmu terbakar")
	if not _trib.is_empty(): return
	meditating = true
	_sit = Sfx.play("meditate_start")
	if _sit: _sit_id = _sit.get_meta("id")
	_med_t = 0.0
	_atk_t = 0.0
	facing = Vector2.DOWN

func _stop_meditation() -> void:
	if meditating:
		Sfx.fade(_sit, _sit_id, 0.3)
		Sfx.play("meditate_end")
	meditating = false

func toggle_fly() -> void:
	if dead: return
	if flying:
		if World.blocked(position): return _deny("Tidak bisa mendarat di sini")
		flying = false
		Sfx.play("fly_end", position)
		return
	if GS.dao.dilarang("terbang"): return _deny("Dao yang kamu pilih mengikat kakimu ke tanah")
	if GS.realm() < 1: return _deny("Terbang di atas pedang butuh ranah Foundation Establishment")
	if GS.qi < 8.0: return _deny("Qi tidak cukup")
	_stop_meditation()
	flying = true
	Sfx.play("fly_start", position)
	if _in_water: Bus.splash.emit(position, 0.7)

## Bicara, petik, tambang: yang terdekat lebih dulu. Jangkauan sama dengan petunjuk di HUD.
func interact() -> void:
	if dead: return
	var who: String = GS.npc_dekat(position).get("id", "")
	if who == "" and World.gerbang != Vector2.ZERO and position.distance_to(World.gerbang) < 44.0:
		_stop_meditation()
		vel = Vector2.ZERO
		Bus.ui_open.emit("layar")
		return
	if who != "":
		_stop_meditation()
		vel = Vector2.ZERO
		Bus.talk.emit(who)
		return
	var c := World.tile(position)
	var pick := Vector2i(-1, -1)
	var best := 26.0
	for y in range(c.y - 1, c.y + 2):
		for x in range(c.x - 1, c.x + 2):
			var t := Vector2i(x, y)
			if not World.inside(t) or not World.HARVEST.has(World.obj[y * World.N + x]): continue
			var d := position.distance_to(World.center(t))
			if d < best:
				best = d
				pick = t
	var sim := get_tree().get_first_node_in_group("sim")
	if pick.x < 0 or sim == null: return
	var id: String = sim.harvest(pick)
	if id == "": return
	_stop_meditation()
	var at := World.center(pick)
	if at.distance_to(position) > 1.0: facing = position.direction_to(at)
	_cast_t = 0.2
	var n := randi_range(1, 2) if id == "ore" else 1
	if id == "ore":
		Bus.explosion.emit(at, 8.0, "tanah")
		Sfx.play("mine", at)
	else: Sfx.play("harvest", at)
	if _combat(): _combat().drop(id, n, at, true)
	else: GS.add_item(id, n)

# ---------------------------------------------------------------- langkah
func _physics_process(dt: float) -> void:
	if not World.ready_data(): return
	for k in cooldowns.keys():
		cooldowns[k] -= dt
		if cooldowns[k] <= 0.0: cooldowns.erase(k)
	_inv = maxf(0.0, _inv - dt)
	_hurt_t = maxf(0.0, _hurt_t - dt)
	_flash = maxf(0.0, _flash - dt)
	_cast_t = maxf(0.0, _cast_t - dt)
	_deny_t = maxf(0.0, _deny_t - dt)
	_combo_t = maxf(0.0, _combo_t - dt)
	_stun = maxf(0.0, _stun - dt)
	_chill = maxf(0.0, _chill - dt)
	_wet = maxf(0.0, _wet - dt)
	_calm += dt
	_buf_t -= dt
	if _buf != "" and _buf_t <= 0.0: _buf = ""
	elif _buf != "" and _stun <= 0.0 and cooldowns.get(_buf, 0.0) <= 0.0: _press(_buf)
	if not dead:
		_environment(dt)
		_step_attack(dt)
		_regen(dt)
	_locomotion(dt)
	if not dead: _tribulation(dt)
	_trails(dt)
	_step_sash(dt)
	_camera(dt)
	_pasang_aura()
	_pasang_senjata()
	queue_redraw()

func _environment(dt: float) -> void:
	if World.rain > 0.25 or _in_water: _wet = maxf(_wet, 2.5 if _in_water else 0.5)
	if _wet > 0.0: _burn = 0.0
	_burn = maxf(0.0, _burn - dt)
	_tick -= dt
	if _tick > 0.0: return
	_tick = 0.5
	if z < 4.0 and _dash_t <= 0.0:
		var i := World.idx(position)
		if World.ground[i] == World.G.LAVA and World.depth_at(position) <= World.SHALLOW:
			_lose(GS.max_hp() * 0.06, "api")
			_burn = 2.0
			_calm = 0.0
			_stop_meditation()
		elif World.burn[i] > 0.0: apply_status("burn", 1.6)
	if _burn > 0.0 and not dead:
		_calm = 0.0
		_stop_meditation()
		_lose(GS.max_hp() * 0.015, "api")

func _regen(dt: float) -> void:
	if dead: return
	var mq := GS.max_qi()
	var mh := GS.max_hp()
	if meditating:
		_med_t += dt
		var q := World.qi_density(position)
		GS.gain_xp(GS.meditation_rate(q) * dt)
		GS.qi = minf(mq, GS.qi + mq * 0.10 * sqrt(q) * Sekte.rintis.pulih() * dt)
		GS.hp = minf(mh, GS.hp + mh * 0.04 * Sekte.rintis.pulih() * dt)
	elif flying:
		GS.qi -= FLY_QI * maxf(0.2, 1.0 - GS.dao.n("terbang_ongkos")) * dt
		if GS.qi <= 0.0:
			GS.qi = 0.0
			_forced_landing()
	else: GS.qi = minf(mq, GS.qi + mq * 0.035 * dt)
	if _calm > 6.0 and not meditating: GS.hp = minf(mh, GS.hp + mh * 0.006 * dt)

## Qi habis di atas tebing atau pohon: meluncur ke titik terdekat yang bisa dipijak.
func _forced_landing() -> void:
	flying = false
	Sfx.play("fly_end", position)
	Bus.toast.emit("Qi habis, pedangmu jatuh")
	_settle()

## Pindah ke pijakan terdekat bila berdiri di dalam pohon, tebing, atau dinding.
func _settle() -> void:
	if not World.blocked(position): return
	for r in range(8, 640, 8):
		for k in 16:
			var p := position + Vector2.from_angle(k * TAU / 16.0) * r
			if not World.blocked(p) and not World.blocked(p + Vector2(4, 2)) and not World.blocked(p - Vector2(4, 2)):
				position = p
				return

func _step_attack(dt: float) -> void:
	if _tarik >= 0.0:
		if _dash_t > 0.0 or _cast_t > 0.0 or _stun > 0.0 or meditating: _tarik = -1.0
		elif _hold_attack:
			_tarik += dt
			if aim_pos().distance_to(position) > 2.0: facing = position.direction_to(aim_pos())
		else: _pukul(_combat().senjata.tarikan(_tarik))
		return
	if _atk_t <= 0.0:
		if _hold_attack and _dash_t <= 0.0 and _cast_t <= 0.0: attack()
		return
	_atk_t -= dt
	if not _atk_hit and float(_baris[0]) - _atk_t >= float(_baris[1]):
		_atk_hit = true
		var cb := _combat()
		if cb: cb.senjata.tebas(_jenis, _atk_i, position + World.naik(Vector2(0, -z)), _atk_dir, GS.atk())
	if _atk_t <= 0.0:
		_combo_t = 0.4 if _atk_i < D.Senjata.SENJATA[_jenis].combo.size() - 1 else 0.0
		if _atk_queue: attack()

## Berjalan lurus sebentar di luar pertarungan = lari. Begitu diburu, terluka, atau menyerang, lajunya kembali biasa supaya pertarungan tidak berubah.
func _pacu(dt: float, inp: Vector2) -> void:
	_awas_t -= dt
	if _awas_t <= 0.0:
		_awas_t = 0.2
		_awas = GS.tribulation or Sekte.perang.bertempur() or get_tree().get_nodes_in_group("enemies").any(func(e: Node2D) -> bool:
			return float(e.get("hp")) > 0.0 and not e.get("state") in [null, 0, 1, 6] and e.position.distance_to(position) < 420.0)      # selain WANDER, SUSPECT, RETURN
	var tenang := not _awas and _calm > 4.0 and _atk_t <= 0.0 and _cast_t <= 0.0 and _dash_t <= 0.0
	_lurus_t = _lurus_t + dt if tenang and inp.length() > 0.9 and inp.dot(vel) > vel.length() * 0.3 else 0.0
	_lari = move_toward(_lari, 1.0 if _lurus_t > 1.2 else 0.0, dt * (0.8 if _lurus_t > 1.2 else 5.0 if not tenang else 2.5))

func _locomotion(dt: float) -> void:
	var inp := _move_input().limit_length() if not dead and _stun <= 0.0 else Vector2.ZERO
	if inp.length() > 0.15 and meditating and _med_t > 0.15: _stop_meditation()
	if meditating: inp = Vector2.ZERO
	_langkah = inp
	_pacu(dt, inp)
	var was_z := z
	z = move_toward(z, FLY_Z if flying else 0.0, dt * (46.0 if flying else 60.0))
	var air := z > 4.0
	var depth := 0.0 if air else World.depth_at(position)
	var was_water := _in_water
	_in_water = depth > World.SHALLOW
	swimming = depth > World.DEEP
	if _in_water and not was_water: _enter_water()
	if _dash_t > 0.0:
		_dash_t -= dt
		vel = _dash_dir * DASH_SPEED * (0.7 if swimming else 1.0)
		if _dash_t <= 0.0: vel = _dash_dir * 150.0
	else:
		var top := FLY_SPEED if air else SPEED
		var grip := 3.2 if air else 13.0            # seberapa cepat laju mengikuti kemauan
		var drift := Vector2.ZERO
		if air: drift = World.wind_at(position) * 0.45
		elif _in_water:
			top *= 0.56 if swimming else lerpf(0.88, 0.62, (depth - World.SHALLOW) / (World.DEEP - World.SHALLOW))
			grip = 3.0 if swimming else 6.0
			drift = World.flow_at(position) * smoothstep(0.08, 0.6, depth)      # makin dalam makin hanyut
			if swimming: drift = drift.limit_length(top * 0.8)                   # melawan arus tetap maju, walau pelan
		elif World.on_ice(position):
			grip = 1.15
			drift = World.wind_at(position) * 0.12
		else:
			match World.ground[World.idx(position)]:
				World.G.SNOW: top *= 0.86; grip = 8.0
				World.G.SAND: top *= 0.93; grip = 9.0
				World.G.GRASS, World.G.FOREST, World.G.BURNT, World.G.ASH, World.G.BAMBOO:
					if is_mud(position): top *= 0.78; grip = 5.0
			top *= 1.0 + LARI * _lari
		top *= clampf(1.0 + GS.dao.n("lari"), 0.5, 1.6)
		if _chill > 0.0: top *= 0.55
		if _atk_t > 0.0: top *= 0.35
		elif _tarik >= 0.0: top *= 0.55
		elif _cast_t > 0.0: top *= 0.6
		if _hurt_t > 0.0: grip *= 0.4
		vel = vel.lerp(inp * top + drift, 1.0 - exp(-grip * dt))
		if inp == Vector2.ZERO and drift == Vector2.ZERO and vel.length() < 3.0: vel = Vector2.ZERO
	_push_from_npcs(dt)
	var want := vel * dt
	var to := World.move(position, want, 4.0, flying)      # saat turun pohon sudah menahan, supaya tidak meluncur masuk ke batangnya
	var got := to - position
	var slip := Vector2.ZERO
	_no_slip -= dt
	if inp != Vector2.ZERO and z < 1.0 and _dash_t <= 0.0 and _no_slip <= 0.0 and got.dot(want.normalized()) < want.length() * 0.35:
		slip = Gerak.slip(position, want, 4.0)
		if slip == Vector2.ZERO: _no_slip = 0.12
	if slip != Vector2.ZERO:
		to = World.move(position, slip, 4.0)
		got = to - position
	else:
		if absf(got.x) < absf(want.x) * 0.3: vel.x *= 0.2
		if absf(got.y) < absf(want.y) * 0.3: vel.y *= 0.2
	position = to
	if z <= 0.0 and was_z > 0.0: _settle()
	if inp.length() > 0.15 and _atk_t <= 0.0 and _cast_t <= 0.0 and _tarik < 0.0: facing = inp.normalized()
	_footsteps(dt, got.length(), inp != Vector2.ZERO)

## Tanah gembur becek saat hujan atau baru tergenang.
static func is_mud(p: Vector2) -> bool:
	var i := World.idx(p)
	return World.ice[i] <= 0.0 and (World.rain > 0.45 or World.water[i] > 0.015)

func _enter_water() -> void:
	var k := clampf(vel.length() / 180.0 + z * 0.03, 0.2, 1.0)
	Bus.splash.emit(position, k)
	_stop_meditation()

func _push_from_npcs(dt: float) -> void:
	if z > 4.0: return
	for n in World.npcs:
		if n.get("ikut", false): continue
		var to: Vector2 = position - n.pos
		if to.length_squared() < 100.0: vel += (to.normalized() if to != Vector2.ZERO else Vector2.DOWN) * 900.0 * dt

func _footsteps(dt: float, moved: float, pushing: bool) -> void:
	if z > 1.0: return
	if swimming:
		var was := _stroke
		_stroke += dt * (1.0 if pushing else 0.45)
		_walk += dt * (6.0 if pushing else 2.0)
		if _stroke > 0.55:
			_stroke = 0.0
			Sfx.play("swim", position, 0.0 if pushing else -8.0)
		elif was < 0.12 and _stroke >= 0.12: Bus.splash.emit(position + facing * 6.0, 0.19 if pushing else 0.1)   # telapak masuk air di puncak bunyi kayuh
		return
	if not pushing or moved < 0.05: return
	_walk += dt * clampf(vel.length() / 9.0, 4.0, 12.0)
	_step += moved
	if _step < 21.0: return
	_step = 0.0
	if _in_water:
		Bus.splash.emit(position, 0.19)
		Sfx.play("step", position, -3.0)
	else:
		Sfx.play("step", position, -3.0)
		if World.ground[World.idx(position)] in [World.G.SAND, World.G.ASH, World.G.SNOW] or is_mud(position):
			_puffs.append({"p": position, "v": -vel * 0.12, "t": 0.12})

# ---------------------------------------------------------------- kesengsaraan
func _on_tribulation(strikes: int) -> void:
	_stop_meditation()
	_trib = {"total": strikes, "n": 0, "t": 2.4, "lock": 0.0, "marks": []}
	var w := get_tree().get_first_node_in_group("weather")
	if w: w.force("badai", 6.0 + strikes * 2.4)

func _clear_marks() -> void:
	var cb := _combat()
	if cb: cb.marks.clear()

func _tribulation(dt: float) -> void:
	if _trib.is_empty(): return
	if not GS.tribulation:
		_trib = {}
		return
	var cb := _combat()
	if cb == null: return
	_trib.t -= dt
	if _trib.n > 0 and _trib.t <= 1.05:
		if not _trib.cued:
			_trib.cued = true
			_cue = Sfx.play("trib_charge")
			if _cue: _cue_id = _cue.get_meta("id")
		else: Sfx.follow(_cue, _cue_id, 1.05 - float(_trib.t))
	var lead: Dictionary = _trib.marks[0] if not _trib.marks.is_empty() else {}
	if not lead.is_empty() and _trib.t > float(_trib.lock):      # mengejar, lalu terkunci sesaat sebelum menyambar
		lead.p = (lead.p as Vector2).move_toward(position, (72.0 + 34.0 * _trib.n / _trib.total) * dt)
	if _trib.t > 0.0: return
	for m in _trib.marks: cb.strike(m.p, float(m.r), GS.petir_hp(), "sky", 1.0)
	if dead or _trib.is_empty(): return
	if _trib.n >= _trib.total:
		_trib = {}
		var w := get_tree().get_first_node_in_group("weather")
		if w: w.force("cerah", 45.0)
		GS.finish_tribulation(true)
		return
	_trib.n += 1
	var f: float = float(_trib.n) / _trib.total
	var sec := lerpf(1.7, 1.05, f)
	_trib.t = sec
	_trib.lock = 0.38
	_trib.cued = false
	_trib.marks = [cb.mark(position + Vector2.from_angle(randf() * TAU) * 58.0, 27.0, sec + 0.03, Color(0.78, 0.62, 1.0))]
	for k in int(f * 3.5):      # petir pengiring menutup jalan lari
		_trib.marks.append(cb.mark(position + vel * 0.7 + Vector2.from_angle(randf() * TAU) * randf_range(38.0, 95.0), 21.0, sec + 0.03, Color(0.6, 0.72, 1.0)))

# ---------------------------------------------------------------- kamera, kain, jejak
func _camera(dt: float) -> void:
	var look := World.layar(aim_pos() - position).limit_length(150.0) * 0.17 if not meditating and not dead else Vector2.ZERO
	var want := World.layar(vel).limit_length(190.0) * 0.26 + look + Vector2(0, -10.0 - z * 0.5)
	_lead = _lead.lerp(want, 1.0 - exp(-3.2 * dt))
	# dibulatkan terpisah supaya pemain tidak bergetar satu piksel; guncangan (Bus.shake) ditambahkan fx.gd lewat cam.offset
	cam.global_position = position.round() + _lead.round()
	if World.miring:
		var v := get_viewport()
		var t := World.MIRING
		t.origin = World.bulat(v.get_visible_rect().size * 0.5 - World.MIRING * position - _lead - cam.offset)
		v.canvas_transform = t

func _anchor(k: int) -> Vector2:
	if meditating: return World.layar(position) + Vector2(8.0 - 16.0 * k, -9.0)
	var y := -12.0
	var side := 3.0 if k == 0 else -2.0
	match _row():
		0: return World.layar(position) + Vector2(3.0 - 6.0 * k, y + 1.0 - z + _sink())      # di balik tubuh; hanya tampak saat berkibar
		1: return World.layar(position) + Vector2(side - 1.0, y - 1.0 - z + _sink())
	return World.layar(position) + Vector2((-4.0 - k) * signf(_muka().x), y - z + _sink())

func _step_sash(dt: float) -> void:
	var w := World.wind_at(position) * (5.0 + (3.0 if z > 4.0 else 0.0))
	var pull := Vector2(0, 150.0) + w - World.layar(vel) * 0.8
	if _in_water: pull = World.flow_at(position) * 4.0 + Vector2(0, 20)
	if meditating: pull = Vector2(0, -50.0) + w * 0.5       # terangkat aliran Qi
	var t := Time.get_ticks_msec() * 0.001
	var wave := (pull - Vector2(0, 150)).limit_length(700.0).orthogonal() * 0.75
	var floor_y := World.layar(position).y + 1.0 - z + (0.0 if z < 1.0 else 30.0)
	if _row() == 0 and z < 1.0: floor_y -= 5.0       # berhenti di tepi jubah, supaya ujungnya tidak terbaca sebagai sepatu merah
	for k in 2:
		var p := _sash[k]
		var o := _sash_old[k]
		p[0] = _anchor(k)
		if p[0].distance_to(p[1]) > 40.0:       # teleport
			for i in range(1, SASH_N): p[i] = p[0] + Vector2(0, i * SASH_LEN); o[i] = p[i]
		for i in range(1, SASH_N):
			var flutter := wave * sin(t * 13.0 - i * 0.95 + k * 2.4)      # gelombang merambat dari pangkal ke ujung
			var now := p[i]
			p[i] = now + (now - o[i]) * 0.90 + (pull + flutter + (Vector2(110.0 - 220.0 * k, 0) if meditating else Vector2.ZERO)) * (1.0 + 0.12 * k) * dt * dt
			o[i] = now
		for pass_ in 4:
			for i in range(1, SASH_N):
				var d := p[i] - p[i - 1]
				var l := d.length()
				if l < 0.001: continue
				var fix := d * ((l - SASH_LEN) / l)
				if i == 1: p[i] -= fix
				else:
					p[i - 1] += fix * 0.5
					p[i] -= fix * 0.5
		for i in range(1, SASH_N): p[i].y = minf(p[i].y, floor_y)
		_sash[k] = p
		_sash_old[k] = o

func _trails(dt: float) -> void:
	for q in _puffs:
		q.t += dt
		q.p += q.v * dt
		q.v *= 0.92
	_puffs = _puffs.filter(func(q: Dictionary) -> bool: return q.t < 0.4)
	_aura = move_toward(_aura, 1.0 if meditating else 0.0, dt * 1.6)

# ---------------------------------------------------------------- gambar
func _muka() -> Vector2: return World.layar(facing)      # arah hadap di layar

func _row() -> int:
	var m := _muka()
	if absf(m.x) >= absf(m.y) * 0.9: return 2
	return 0 if m.y > 0.0 else 1

func _frame() -> int:
	if meditating: return 6
	if dead or _hurt_t > 0.0 or _dash_t > 0.0: return 7
	if _tarik >= 0.0: return 4
	if _atk_t > 0.0: return 5 if _atk_hit else 4
	if _cast_t > 0.0: return 5
	if z > 4.0: return 7
	return int(_walk) % 4

## Seberapa dalam tubuh terbenam, piksel.
func _sink() -> float:
	if not _in_water: return 0.0
	var d := World.depth_at(position)
	return roundf(minf(d * 17.0, 14.0) + (sin(_walk * 0.9) * 1.2 if swimming else 0.0))

var bayang := []       # [tekstur, sumber, balik, tinggi]: bingkai terakhir, dibaca render/objects.gd
func _sprite(at: Vector2, col: int, row: int, flip: bool, tint: Color, sink := 0.0) -> void:
	bayang = [_tex, Rect2(col * 24, row * 32, 24, 32), flip and row == 2, z] if sink <= 0.0 else []
	draw_set_transform(at.round(), 0.0, Vector2(-1.0 if flip and row == 2 else 1.0, 1.0))
	draw_texture_rect_region(_tex, Rect2(-12, -32 + sink, 24, 32 - sink), Rect2(col * 24, row * 32, 24, 32 - sink), tint)
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	var now := Time.get_ticks_msec() * 0.001
	var sink := _sink()
	var lift := Vector2(0, -z)
	if not _in_water and not World.miring:
		var w := 22.0 - z * 0.5
		draw_texture_rect(Art.tex("shadow", Vector2i(24, 10)), Rect2(roundf(-w * 0.5), roundf(-w * 0.2), w, roundf(w * 0.4)), false, Color(1, 1, 1, 0.85 - z * 0.025))
	var smoke := Art.tex("smoke", Vector2i(64, 16))
	for q in _puffs:
		if q.t >= 0.0: draw_texture_rect_region(smoke, Rect2((World.layar((q.p as Vector2) - position) - Vector2(8, 10)).round(), Vector2(16, 16)), Rect2(clampi(int(q.t * 10.0), 0, 3) * 16, 0, 16, 16), Color(0.92, 0.97, 1.0, 0.8 - q.t * 1.6))
	if dead:
		draw_set_transform(Vector2(0, -4), -PI / 2.0)
		draw_texture_rect_region(_tex, Rect2(-12, -20, 24, 32), Rect2(7 * 24, 0, 24, 32), Color(0.75, 0.75, 0.85))
		draw_set_transform(Vector2.ZERO)
		return
	if z > 0.5: _draw_sword(now)
	var hover := Vector2(0, roundf(-3.0 - 1.5 * sin(_med_t * 1.8)) * _aura) if meditating else Vector2.ZERO
	var tint := Color.WHITE
	if _flash > 0.0: tint = Color(4, 4, 4)
	elif _chill > 0.0: tint = Color(0.65, 0.9, 1.3)
	elif _burn > 0.0: tint = Color(1.3, 0.85, 0.65)
	elif meditating: tint = Color(1.0, 1.08, 1.06)
	if _inv > 0.0 and _dash_t <= 0.0 and _cast_t <= 0.0 and int(now * 24.0) % 2 == 0: tint.a = 0.45
	var over := _row() == 1 and not meditating          # simpulnya di punggung: hanya di depan tubuh saat membelakangi
	if not over: _draw_sash()
	var bob := Vector2(0, roundf(sin(now * 3.0))) if z > 4.0 else Vector2.ZERO
	_sprite(lift + hover + bob, _frame(), _row(), _muka().x < 0.0, tint, sink)
	if over: _draw_sash()
	if sink > 0.0:       # garis air memotong tubuh
		var w := 9.0 + sin(_walk) * 1.0
		draw_line(Vector2(-w, 0), Vector2(w, 0), Color(0.88, 0.97, 1.0, 0.75), 1.0)
		draw_line(Vector2(-w * 0.6, 2), Vector2(w * 0.7, 2), Color(0.88, 0.97, 1.0, 0.3), 1.0)
	if _burn > 0.0:
		draw_texture_rect_region(Art.tex("flame_loop", Vector2i(96, 24)), Rect2(-8, -22 - z, 16, 24), Rect2((int(now * 11.0) % 6) * 16, 0, 16, 24), Color(1, 1, 1, 0.85))
	if _stun > 0.0:
		for k in 3:
			var a := now * 6.0 + k * TAU / 3.0
			draw_rect(Rect2((Vector2(cos(a) * 8.0, sin(a) * 2.5 - 33.0 - z)).round(), Vector2(2, 2)), Color("ffe27a"))

func _draw_sash() -> void:
	var c: Color = SASH.get(GS.root_element, SASH.api)
	var origin := World.layar(position).round()
	for k in [1, 0]:
		var p := _sash[k]
		var col := c.darkened(0.22) if k == 1 else c
		var last := SASH_N - 1
		if _in_water:                              # bagian di bawah permukaan tidak tampak
			while last > 0 and p[last].y > World.layar(position).y + 2.0: last -= 1
		for i in last: draw_line((p[i] - origin).round(), (p[i + 1] - origin).round(), c.darkened(0.62), 4.0 if i < SASH_N - 4 else 3.0)
		for i in last: draw_line((p[i] - origin).round(), (p[i + 1] - origin).round(), col.lightened(0.12) if i % 3 == 0 else col, 2.0 if i < SASH_N - 4 else 1.0)

func _draw_sword(now: float) -> void:
	var a := _muka().angle()
	var flip := absf(a) > PI / 2.0
	draw_set_transform(Vector2(0, roundf(-z + 1.0 + sin(now * 3.0))), a, Vector2(1.15, -1.0 if flip else 1.0))
	draw_texture_rect(Art.tex("sword_fly", Vector2i(32, 12)), Rect2(-16, -6, 32, 12), false, Color(1.15, 1.2, 1.3))
	draw_set_transform(Vector2.ZERO)
	var back := -_muka() * 16.0 + Vector2(0, -z)
	for k in 4:       # ekor cahaya
		draw_line(back + _muka().orthogonal() * (k - 1.5) * 2.0, back - World.layar(vel) * (0.05 + 0.03 * ((k * 7) % 3)) + _muka().orthogonal() * (k - 1.5) * 2.0, Color(0.7, 0.92, 1.0, 0.45), 1.0)
