extends Node2D
## Mesin cuaca: memilih keadaan berikutnya, menggeser nilai World dengan halus, petir, angin, dan waktu.
const DAY_SEC := 720.0
const KINDS := {   # nilai tujuan, lama (detik), angin (px/detik), peluang lanjutan
	"cerah": { cloud = 0.1, rain = 0.0, storm = 0.0, fog = 0.0, snow = 0.0, sec = [80, 150], wind = [6, 18], next = { berawan = 0.65, kabut = 0.35 } },
	"berawan": { cloud = 0.6, rain = 0.0, storm = 0.0, fog = 0.05, snow = 0.0, sec = [40, 80], wind = [12, 28], next = { cerah = 0.45, hujan = 0.55 } },
	"hujan": { cloud = 0.85, rain = 0.55, storm = 0.15, fog = 0.12, snow = 0.0, sec = [50, 90], wind = [16, 34], next = { badai = 0.4, berawan = 0.6 } },
	"badai": { cloud = 1.0, rain = 1.0, storm = 1.0, fog = 0.15, snow = 0.0, sec = [45, 75], wind = [42, 70], next = { hujan = 0.7, berawan = 0.3 } },
	"kabut": { cloud = 0.4, rain = 0.0, storm = 0.0, fog = 0.85, snow = 0.0, sec = [40, 70], wind = [2, 7], next = { cerah = 0.7, berawan = 0.3 } },
	"debu": { cloud = 0.25, rain = 0.0, storm = 0.0, fog = 0.6, snow = 0.0, sec = [40, 70], wind = [48, 78], next = { cerah = 0.7, berawan = 0.3 } },   # badai pasir
	"salju": { cloud = 0.75, rain = 0.0, storm = 0.1, fog = 0.2, snow = 1.0, sec = [50, 90], wind = [10, 30], next = { berawan = 0.7, cerah = 0.3 } },
}
const FADE := 14.0   # detik untuk pergeseran penuh

var kind := "cerah"
var snow := 0.0      # 0..1, intensitas salju turun
var left := 90.0     # sisa detik keadaan ini
var _forced := false
var _paksa := false
var _speed := 12.0
var _speed_to := 12.0
var _angle := 0.0
var _t := 0.0
var _bolt := 4.0
var _biome := 0.0
var _noise := FastNoiseLite.new()
static var _lalu := {}      # cuaca terakhir, dipakai lagi saat menyeberang batas daerah

func _ready() -> void:
	add_to_group("weather")
	_noise.seed = randi()
	_noise.frequency = 1.0
	_angle = randf() * TAU
	if World.sambung and not _lalu.is_empty():
		for k: String in _lalu: set(k, _lalu[k])
		var k: String = GS.D.PETA[World.peta].get("cuaca", {}).get(kind, kind)
		if k != kind: _enter(k)
		return
	World.rain = 0.0; World.storm = 0.0; World.fog = 0.0; World.cloud = 0.1
	_enter("cerah")

## Paksa cuaca selama sec detik, bergeser 4x lebih cepat, lalu kembali ke siklus biasa.
func force(k: String, sec: float) -> void:
	if not KINDS.has(k):
		push_warning("cuaca tidak dikenal: " + k)
		return
	_paksa = true
	_enter(k)
	_paksa = false
	left = sec
	_forced = true

func _enter(k: String) -> void:
	if not _paksa: k = GS.D.PETA[World.peta].get("cuaca", {}).get(k, k)      # tiap peta boleh mengganti cuaca bawaan
	var changed := k != kind
	kind = k
	_forced = false
	var d: Dictionary = KINDS[k]
	left = randf_range(d.sec[0], d.sec[1])
	_speed_to = randf_range(d.wind[0], d.wind[1])
	if k == "badai": _bolt = randf_range(3.0, 6.0)
	if changed: Bus.weather_changed.emit(k)

func _process(dt: float) -> void:
	_t += dt
	for k: String in ["kind", "snow", "left", "_forced", "_speed", "_speed_to", "_angle", "_t", "_bolt"]: _lalu[k] = get(k)
	if World.peta == "langit": World.tod = clampf(World.tod + dt / DAY_SEC * 0.1, 0.26, 0.42)      # pagi yang tidak pernah selesai
	else: World.tod += dt / DAY_SEC
	if World.tod >= 1.0:
		World.tod -= 1.0
		World.day += 1
	left -= dt
	if left <= 0.0: _enter(_pick())
	_check_biome(dt)
	var d: Dictionary = KINDS[kind]
	var s := dt / FADE * (4.0 if _forced else 1.0)
	World.cloud = move_toward(World.cloud, d.cloud, s * 1.5)   # awan datang lebih dulu dari hujan
	World.rain = move_toward(World.rain, d.rain if World.cloud > 0.5 else 0.0, s)
	World.storm = move_toward(World.storm, d.storm, s)
	World.fog = move_toward(World.fog, d.fog, s * 0.8)
	snow = move_toward(snow, d.snow, s)
	_blow(dt)
	if World.storm > 0.6:
		_bolt -= dt
		if _bolt <= 0.0:
			_bolt = randf_range(3.5, 10.0)
			_strike()

func _pick() -> String:
	var r := randf()
	for k: String in KINDS[kind].next:
		r -= KINDS[kind].next[k]
		if r <= 0.0:
			if k == "kabut" and World.tod > 0.45 and World.tod < 0.8: return "berawan"   # kabut hanya malam-pagi
			return "salju" if k == "hujan" and _in_snow() else k
	return "cerah"

func _in_snow() -> bool:
	var pl := get_tree().get_first_node_in_group("player") as Node2D
	if not pl or not World.ready_data(): return false
	var n := 0
	for o: Vector2 in [Vector2.ZERO, Vector2(80, 0), Vector2(-80, 0), Vector2(0, 80), Vector2(0, -80)]:
		if World.ground0[World.idx(pl.position + o)] == World.G.SNOW: n += 1
	return n >= 3

## Hujan jadi salju (dan sebaliknya) setelah 5 detik berada di wilayah lain.
func _check_biome(dt: float) -> void:
	if _forced or kind not in ["hujan", "badai", "salju"] or _in_snow() == (kind == "salju"):
		_biome = 0.0
		return
	_biome += dt
	if _biome < 5.0: return
	_biome = 0.0
	var keep := left
	_enter("hujan" if kind == "salju" else "salju")
	left = maxf(keep, 15.0)

func _blow(dt: float) -> void:
	_speed = lerpf(_speed, _speed_to, 1.0 - exp(-dt * 0.35))
	_angle += _noise.get_noise_1d(_t * 0.05) * dt * 0.25
	var gust := maxf(0.0, _noise.get_noise_1d(_t * 0.22 + 500.0)) * 1.3 + _noise.get_noise_1d(_t * 0.9 + 900.0) * 0.2
	# arah utama mendatar supaya hujan dan daun terbaca miring
	World.wind = Vector2(cos(_angle), sin(_angle) * 0.5) * _speed * (0.8 + gust)

func _strike() -> void:
	var pl := get_tree().get_first_node_in_group("player") as Node2D
	if not pl or not World.ready_data(): return
	var best := Vector2.INF
	for k in 14:
		var p := pl.position + Vector2(randf_range(-260, 260), randf_range(-160, 160))
		var t := World.tile(p)
		var i := t.y * World.N + t.x
		p = World.center(t)
		if not World.inside(t) or World.solid[i] or p.distance_to(pl.position) < 56.0: continue
		best = p
		if World.obj[i] in World.TREES: break   # petir memilih yang tinggi
	if best != Vector2.INF: Bus.lightning.emit(best, randf_range(0.6, 1.0))
