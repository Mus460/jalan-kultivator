extends Node2D
## Simulasi air, api, es, dinding bumi, dan tumbuh ulang.
## Alur 10 Hz: _begin (potret data World) -> _work (thread) -> _finish (tukar larik).
## Air: fluks difusif F(w) - F(base), sehingga keadaan normal selalu setimbang dan sungai mengalir selamanya.
const N := World.N
const G := World.G
const O := World.O
const DT := 0.1
const RW := 128             # wilayah hitung sekitar pemain, tile
const RH := 96
const RAIN := 0.0045        # meter/detik saat hujan penuh
const SOAK := 0.0008        # resapan tetap, meter/detik
const COND := 0.24          # < 0.25 agar difusi eksplisit stabil
const DRIFT := 0.0018       # px/detik -> bagian kolom air per langkah; membuat bendungan benar-benar menahan debit
const MAX_FIRE := 260
const SPREAD := 0.0042      # peluang dasar per langkah per tetangga
const HARVEST_SEC := 120.0
const DIRS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
	Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]
enum Ev { BURNT, DOUSED, CHANGED }

var step_ms := 0.0          # lama kerja thread terakhir
var apply_ms := 0.0         # lama tulis di main thread terakhir
var steps := 0
var fires: Array[Vector2i] = []   # tile yang sedang terbakar, disegarkan tiap langkah

# main thread
var _task := -1
var _acc := 0.0
var _active := {}           # idx yang punya burn/ice/wall
var _ops: Array[Callable] = []    # perubahan saat thread berjalan, diulang setelah tukar larik
var _clock := 0.0
var _grow_clock := 0.0      # lebih cepat saat hujan
var _ground_at := {}        # idx -> _grow_clock saat tanah hangus pulih
var _obj_at := {}           # idx -> [waktu _clock, obj]
var _slow := 0.0

# serah-terima ke/dari thread
var _w: PackedFloat32Array
var _fx: PackedFloat32Array
var _fy: PackedFloat32Array
var _burn: PackedFloat32Array
var _ice: PackedFloat32Array
var _wall: PackedFloat32Array
var _ground: PackedByteArray
var _obj: PackedByteArray
var _list: PackedInt32Array
var _ev: PackedInt32Array   # pasangan idx, Ev
var _region := Rect2i(1, 1, RW, RH)
var _rain := 0.0
var _snow := 0.0
var _wind := Vector2.ZERO

# milik thread
var _ready_base := false
var _qx: PackedFloat32Array # fluks sisi kanan / bawah sel, meter per langkah
var _qy: PackedFloat32Array
var _src: PackedFloat32Array   # -div F(base): mata air/pembuangan yang menjaga keadaan normal
var _in0: PackedFloat32Array   # 1 / fluks masuk normal, hanya di sel pembuangan
var _q0x: PackedFloat32Array   # jumlah fluks dua sisi pada keadaan normal
var _q0y: PackedFloat32Array
var _v0x: PackedFloat32Array   # arus normal, px/detik (dari generator bila ada)
var _v0y: PackedFloat32Array
var _ax: PackedFloat32Array    # bagian air yang dihanyutkan arus normal lewat sisi kanan / bawah per langkah
var _ay: PackedFloat32Array
var _gain: PackedFloat32Array  # pengali hujan per sel
var _loss: PackedFloat32Array  # laju kembali ke normal per langkah
var _row := 1
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	add_to_group("sim")
	_rng.seed = World.seed_value
	Bus.lightning.connect(func(p: Vector2, _pow: float) -> void: ignite(p, 12.0))
	for i in N * N:
		if World.burn[i] > 0.0 or World.ice[i] > 0.0 or World.wall[i] > 0.0: _active[i] = true

func _exit_tree() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1

func _process(dt: float) -> void:
	if not World.ready_data(): return
	_acc = minf(_acc + dt, DT * 2.0)
	if _task >= 0:
		if not WorkerThreadPool.is_task_completed(_task): return
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		_finish()
	elif _acc >= DT:   # tukar larik dan mulai langkah tidak pernah di frame yang sama
		_acc -= DT
		_begin()
		_task = WorkerThreadPool.add_task(_work, false, "sim")

## Langkah sinkron, untuk uji.
func step_now(n := 1) -> void:
	for k in n:
		_begin(); _work(); _finish()

func _begin() -> void:
	var c := World.spawn
	var pl := get_tree().get_first_node_in_group("player") as Node2D
	if pl: c = pl.position
	var t := World.tile(c)
	_region = Rect2i(clampi(t.x - RW / 2, 1, N - 1 - RW), clampi(t.y - RH / 2, 1, N - 1 - RH), RW, RH)
	# Packed*Array dioper sebagai rujukan; tanpa duplicate() thread menulis langsung ke World
	_w = World.water.duplicate(); _fx = World.flow_x.duplicate(); _fy = World.flow_y.duplicate()
	_burn = World.burn.duplicate(); _ice = World.ice.duplicate(); _wall = World.wall.duplicate()
	_ground = World.ground.duplicate(); _obj = World.obj.duplicate()
	_list = PackedInt32Array(_active.keys())
	_rain = World.rain; _wind = World.wind
	var wx := get_tree().get_first_node_in_group("weather")
	_snow = float(wx.get("snow")) if wx and wx.get("snow") != null else 0.0
	_ops.clear()

func _finish() -> void:
	var t0 := Time.get_ticks_usec()
	World.water = _w; World.flow_x = _fx; World.flow_y = _fy
	World.burn = _burn; World.ice = _ice; World.wall = _wall
	_active.clear()
	for i in _list: _active[i] = true
	var redo := _ops
	_ops = []
	for op in redo: op.call()
	fires.clear()
	for i: int in _active:
		if World.burn[i] > 0.0: fires.append(Vector2i(i % N, i / N))
	for k in range(0, _ev.size(), 2):
		var i := _ev[k]
		match _ev[k + 1]:
			Ev.BURNT: _scorch(i, true)
			Ev.DOUSED: _scorch(i, false)
			_: Bus.tile_changed.emit(Vector2i(i % N, i / N))
	_clock += DT
	_grow_clock += DT * (1.0 + 2.0 * _rain)
	_slow += DT
	if _slow >= 1.0:
		_slow = 0.0
		_regrow()
	steps += 1
	apply_ms = (Time.get_ticks_usec() - t0) * 0.001

# ---------------------------------------------------------------- API

func ignite(p: Vector2, r: float) -> void:
	_do(func() -> void:
		for i in _disc(p, r):
			if World.wall[i] > 0.0: continue
			if World.ice[i] > 0.0:
				World.ice[i] = 0.0
				_emit(i)
				continue
			if World.base_water[i] <= 0.0: World.water[i] *= 0.4   # genangan menguap
			if World.water[i] > 0.05 or World.solid[i] or World.cliff[i]: continue
			var sec := _fuel_sec(World.obj[i], World.ground[i])
			if sec > 0.0 and World.burn[i] <= 0.0:
				World.burn[i] = sec
				_active[i] = true)

func extinguish(p: Vector2, r: float) -> void:
	_do(func() -> void:
		for i in _disc(p, r):
			if World.burn[i] <= 0.0: continue
			World.burn[i] = 0.0
			_scorch(i, false))

func freeze(p: Vector2, r: float, sec: float) -> void:
	_do(func() -> void:
		for i in _disc(p, r):
			if World.burn[i] > 0.0:
				World.burn[i] = 0.0
				_scorch(i, false)
			if World.water[i] <= World.SHALLOW or World.wall[i] > 0.0: continue
			var was := World.ice[i] > 0.0
			World.ice[i] = maxf(World.ice[i], sec)
			_active[i] = true
			if not was: _emit(i))

## false bila tile tidak bisa ditumbuhi dinding (bangunan, pohon, batu, jembatan, lava).
func raise_wall(t: Vector2i, sec: float) -> bool:
	if not World.inside(t): return false
	var i := t.y * N + t.x
	var o := World.obj[i]
	if World.solid[i] or World.ground[i] == G.BRIDGE or World.ground[i] == G.LAVA: return false
	if o != O.NONE and not _is_plant(o): return false
	_do(func() -> void:
		var was := World.wall[i] > 0.0
		World.wall[i] = maxf(World.wall[i], sec)
		World.burn[i] = 0.0
		World.ice[i] = 0.0
		_active[i] = true
		if was: return
		var open: Array[int] = []
		for k in 4:
			var j := i + DIRS[k].x + DIRS[k].y * N
			if World.wall[j] <= 0.0 and World.solid[j] == 0: open.append(j)
		for j in open: World.water[j] += World.water[i] / open.size()   # air terdesak ke samping
		World.water[i] = 0.0
		_emit(i))
	return true

func add_water(p: Vector2, r: float, meter: float) -> void:
	_do(func() -> void:
		for i in _disc(p, r):
			if World.solid[i] or World.wall[i] > 0.0: continue
			var d := World.center(Vector2i(i % N, i / N)).distance_to(p)
			World.water[i] = maxf(0.0, World.water[i] + meter * clampf(1.2 - d / maxf(r, 8.0), 0.2, 1.0)))

func conduct(p: Vector2) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var t := World.tile(p)
	if not _wet(t): return out
	var seen := { t: true }
	out.append(t)
	var k := 0
	while k < out.size() and out.size() < 80:
		for q in 4:
			var u := out[k] + DIRS[q]
			if not seen.has(u) and _wet(u) and out.size() < 80:
				seen[u] = true
				out.append(u)
		k += 1
	return out

func harvest(t: Vector2i) -> String:
	if not World.inside(t): return ""
	var i := t.y * N + t.x
	var o := World.obj[i]
	if not World.HARVEST.has(o) or World.burn[i] > 0.0: return ""
	World.obj[i] = O.NONE
	_obj_at[i] = [_clock + HARVEST_SEC, o]
	Bus.tile_changed.emit(t)
	return World.HARVEST[o]

# ---------------------------------------------------------------- bantu main thread

## Terapkan sekarang; bila thread sedang berjalan, ulangi atas hasilnya nanti.
func _do(op: Callable) -> void:
	op.call()
	if _task >= 0: _ops.append(op)

func _emit(i: int) -> void: Bus.tile_changed.emit(Vector2i(i % N, i / N))

func _wet(t: Vector2i) -> bool:
	if not World.inside(t): return false
	var i := t.y * N + t.x
	return World.water[i] > World.SHALLOW and World.ice[i] <= 0.0 and World.wall[i] <= 0.0

## Tile yang pusatnya dalam radius, selalu termasuk tile di p.
func _disc(p: Vector2, r: float) -> PackedInt32Array:
	var out := PackedInt32Array()
	var a := World.tile(p - Vector2(r, r))
	var b := World.tile(p + Vector2(r, r))
	var own := World.tile(p)
	for y in range(maxi(a.y, 2), mini(b.y, N - 3) + 1):
		for x in range(maxi(a.x, 2), mini(b.x, N - 3) + 1):
			var t := Vector2i(x, y)
			if t == own or World.center(t).distance_squared_to(p) <= r * r: out.append(y * N + x)
	return out

static func _is_plant(o: int) -> bool: return o == O.HERB or o == O.LOTUS or o == O.FLAMEFLOWER
static func _is_tree(o: int) -> bool: return o == O.OAK or o == O.PINE or o == O.BAMBOO or o == O.SNOWPINE or o == O.DEADTREE or o == O.PEACH

## Mudahnya terbakar 0..1,2.
static func _flam(o: int, g: int) -> float:
	match o:
		O.BAMBOO: return 1.2
		O.OAK, O.PINE: return 1.0
		O.DEADTREE: return 0.0 if g == G.BURNT else 0.9
		O.PEACH: return 0.6
		O.SNOWPINE: return 0.25
	match g:
		G.GRASS: return 0.55
		G.FOREST: return 0.8
		G.BAMBOO: return 0.9
	return 0.0

static func _fuel_sec(o: int, g: int) -> float:
	if _flam(o, g) <= 0.0: return 0.0
	return randf_range(9.0, 15.0) if _is_tree(o) else randf_range(3.5, 6.5)

func _scorch(i: int, consumed: bool) -> void:
	var g := World.ground[i]
	var changed := false
	if g == G.GRASS or g == G.FOREST or g == G.BAMBOO:
		World.ground[i] = G.BURNT
		changed = true
	if World.ground[i] == G.BURNT: _ground_at[i] = _grow_clock + randf_range(60.0, 110.0)
	var o := World.obj[i]
	if consumed and (_is_tree(o) or o == O.HERB):
		if o != O.DEADTREE:
			_obj_at[i] = [_clock + (HARVEST_SEC if o == O.HERB else randf_range(150.0, 260.0)), o]
		elif not _obj_at.has(i):
			_obj_at[i] = [_clock + randf_range(150.0, 260.0), o]
		World.obj[i] = O.NONE if o == O.HERB or o == O.DEADTREE else O.DEADTREE
		changed = true
	if changed: _emit(i)

func _regrow() -> void:
	for i: int in _ground_at.keys():
		if _grow_clock < _ground_at[i] or World.burn[i] > 0.0: continue
		_ground_at.erase(i)
		World.ground[i] = World.ground0[i]
		_emit(i)
	var pl := get_tree().get_first_node_in_group("player") as Node2D
	for i: int in _obj_at.keys():
		if World.solid[i]:      # sudah jadi bangunan sekte
			_obj_at.erase(i)
			continue
		if _clock < _obj_at[i][0] or World.burn[i] > 0.0 or World.wall[i] > 0.0 or _ground_at.has(i): continue
		if pl and World.center(Vector2i(i % N, i / N)).distance_to(pl.position) < 24.0: continue
		World.obj[i] = _obj_at[i][1]
		_obj_at.erase(i)
		_emit(i)

# ---------------------------------------------------------------- thread

func _work() -> void:
	var t0 := Time.get_ticks_usec()
	_ev = PackedInt32Array()
	if not _ready_base: _init_base()
	var closed := World.solid.duplicate()
	for i in _list:
		if _wall[i] > 0.0: closed[i] = 1
	_flux(_w, closed, _region)
	_flow_water(closed)
	_relax_outside()
	_effects()
	step_ms = (Time.get_ticks_usec() - t0) * 0.001

## Sekali di awal: sifat tiap sel, fluks keadaan normal, dan arus normal seluruh peta.
func _init_base() -> void:
	_qx.resize(N * N); _qy.resize(N * N); _src.resize(N * N); _gain.resize(N * N); _loss.resize(N * N)
	_in0.resize(N * N); _q0x.resize(N * N); _q0y.resize(N * N); _ax.resize(N * N); _ay.resize(N * N)
	var base := World.base_water
	var height := World.height
	var solid := World.solid
	var sea := height[2 * N + 2] + base[2 * N + 2]
	var noise := FastNoiseLite.new()
	noise.seed = World.seed_value
	noise.frequency = 0.09
	for i in N * N:
		if base[i] > 0.0:
			var river := height[i] + base[i] > sea + 0.05
			_gain[i] = 3.5 if river else 0.0      # limpasan hulu terkumpul di sungai
			_loss[i] = (0.03 if river else 0.4) * DT
			continue
		var k := 0.02 + 0.16 * smoothstep(-0.45, 0.45, noise.get_noise_2d(i % N, i / N))
		var g := World.ground0[i]
		_gain[i] = 1.0
		match g:
			G.SAND: k *= 2.5
			G.ASH: k *= 1.5
			G.SNOW: _gain[i] = 0.35
			G.LAVA:
				k = 1.0 / DT
				_gain[i] = 0.0
			G.BRIDGE: k = 0.5
		_loss[i] = minf(1.0, k * DT)
	var all := Rect2i(1, 1, N - 2, N - 2)
	_flux(base, solid, all)
	for y in range(1, N - 1):
		for i in range(y * N + 1, y * N + N - 1):
			if base[i] < 0.02 or _fx[i] != 0.0 or _fy[i] != 0.0: continue
			# generator tidak memberi arus: turunkan dari fluks, jenuh mulus di 110 px/detik
			var v := Vector2(_qx[i - 1] + _qx[i], _qy[i - N] + _qy[i]) * (80.0 / maxf(base[i], 0.15))
			v *= 110.0 / (v.length() + 15.0)
			_fx[i] = v.x; _fy[i] = v.y
	_v0x = _fx.duplicate(); _v0y = _fy.duplicate()
	for y in range(1, N - 1):
		for i in range(y * N + 1, y * N + N - 1):
			if base[i] <= 0.0: continue
			if base[i + 1] > 0.0: _ax[i] = (_fx[i] + _fx[i + 1]) * 0.5 * DRIFT
			if base[i + N] > 0.0: _ay[i] = (_fy[i] + _fy[i + N]) * 0.5 * DRIFT
	_flux(base, solid, all)   # sekali lagi, kini dengan hanyutan arus
	for y in range(1, N - 1):
		for i in range(y * N + 1, y * N + N - 1):
			_q0x[i] = _qx[i - 1] + _qx[i]
			_q0y[i] = _qy[i - N] + _qy[i]
			_src[i] = _qx[i] - _qx[i - 1] + _qy[i] - _qy[i - N]
			if _src[i] < 0.0: _in0[i] = 1.0 / (maxf(_qx[i - 1], 0.0) + maxf(-_qx[i], 0.0) + maxf(_qy[i - N], 0.0) + maxf(-_qy[i], 0.0))
	_ready_base = true

func _flux(w: PackedFloat32Array, closed: PackedByteArray, r: Rect2i) -> void:
	var h := World.height
	var qx := _qx
	var qy := _qy
	var ax := _ax
	var ay := _ay
	for y in range(r.position.y - 1, r.end.y):
		var a := y * N + r.position.x - 1
		for i in range(a, a + r.size.x + 1):
			var wi := w[i]
			var hi := h[i]
			var si := hi + wi
			var shut := closed[i] != 0
			for side in 2:
				var j := i + 1 if side == 0 else i + N
				var wj := w[j]
				var q := 0.0
				if (wi > 0.0005 or wj > 0.0005) and not shut and closed[j] == 0:
					var hj := h[j]
					var d := si - hj - wj
					if d > 0.0:
						var dep := si - (hi if hi > hj else hj)
						if dep > 0.0: q = minf(COND * minf(1.0, dep * 2.5) * minf(d, 0.8), wi * 0.22)
					elif d < 0.0:
						var dep := hj + wj - (hi if hi > hj else hj)
						if dep > 0.0: q = -minf(COND * minf(1.0, dep * 2.5) * minf(-d, 0.8), wj * 0.22)
					var c := ax[i] if side == 0 else ay[i]
					if c != 0.0: q += c * (wi if c > 0.0 else wj)
				if side == 0: qx[i] = q
				else: qy[i] = q

func _flow_water(closed: PackedByteArray) -> void:
	var w := _w
	var fx := _fx
	var fy := _fy
	var qx := _qx
	var qy := _qy
	var src := _src
	var in0 := _in0
	var q0x := _q0x
	var q0y := _q0y
	var v0x := _v0x
	var v0y := _v0y
	var gain := _gain
	var loss := _loss
	var base := World.base_water
	var rain := _rain * RAIN * DT
	var soak := SOAK * DT
	var r := _region
	for y in range(r.position.y, r.end.y):
		var a := y * N + r.position.x
		for i in range(a, a + r.size.x):
			var wi := w[i]
			var b := base[i]
			var ql := qx[i - 1]
			var qr := qx[i]
			var qu := qy[i - N]
			var qd := qy[i]
			if rain == 0.0 and wi == 0.0 and b == 0.0 and ql == 0.0 and qr == 0.0 and qu == 0.0 and qd == 0.0: continue
			if closed[i]:
				w[i] = 0.0
				fx[i] = 0.0; fy[i] = 0.0
				continue
			var s := src[i]
			if s < 0.0:   # pembuangan ikut mengecil bila aliran masuknya terbendung
				var k := in0[i] * ((ql if ql > 0.0 else 0.0) - (qr if qr < 0.0 else 0.0) + (qu if qu > 0.0 else 0.0) - (qd if qd < 0.0 else 0.0))
				if k < 1.0: s *= k
			var e := wi + ql - qr + qu - qd + s + rain * gain[i] - b
			e -= e * loss[i]
			if e > 0.0: e = maxf(0.0, e - soak)
			var n := maxf(0.0, b + e)
			w[i] = n
			if n < 0.02:
				fx[i] = 0.0; fy[i] = 0.0
				continue
			# arus normal diskalakan menurut debit sekarang, sisanya (banjir, belokan) ditambahkan
			var sx := ql + qr
			var sy := qu + qd
			var ox := v0x[i]
			var oy := v0y[i]
			var river := ox != 0.0 or oy != 0.0
			if river:
				var ax := q0x[i]
				var ay := q0y[i]
				var qq := ax * ax + ay * ay
				var k := clampf((sx * ax + sy * ay) / qq, 0.0, 1.6) if qq > 1e-7 else clampf(n / b, 0.0, 1.6)
				sx -= ax * k; sy -= ay * k
				ox *= k; oy *= k
			var m := 80.0 / (n if n > 0.15 else 0.15)
			var vx := sx * m
			var vy := sy * m
			m = 110.0 / (sqrt(vx * vx + vy * vy) + 15.0)
			vx = vx * m + ox
			vy = vy * m + oy
			if river:
				fx[i] += (vx - fx[i]) * 0.2
				fy[i] += (vy - fy[i]) * 0.2
			else:
				fx[i] = fx[i] * 0.6 + (fx[i - 1] + fx[i + 1] + fx[i - N] + fx[i + N]) * 0.05 + vx * 0.2
				fy[i] = fy[i] * 0.6 + (fy[i - 1] + fy[i + 1] + fy[i - N] + fy[i + N]) * 0.05 + vy * 0.2

## Di luar wilayah: 8 baris per langkah, banjir lama surut perlahan ke normal.
func _relax_outside() -> void:
	var w := _w
	var base := World.base_water
	for k in 8:
		var inside_y := _row >= _region.position.y and _row < _region.end.y
		var x := 1
		while x < N - 1:
			if inside_y and x == _region.position.x: x = _region.end.x
			if x >= N - 1: break
			var i := _row * N + x
			if w[i] != base[i]:
				w[i] = lerpf(w[i], base[i], 0.12)
				if absf(w[i] - base[i]) < 0.002: w[i] = base[i]
			x += 1
		_row = _row + 1 if _row < N - 2 else 1

## Api, es, dinding: hanya sel aktif, seluruh peta.
func _effects() -> void:
	var burn := _burn
	var ice := _ice
	var wall := _wall
	var solid := World.solid
	var cliff := World.cliff
	var keep := PackedInt32Array()
	var fire := PackedInt32Array()
	for i in _list:
		if wall[i] > 0.0:
			wall[i] = maxf(0.0, wall[i] - DT)
			if wall[i] == 0.0: _event(i, Ev.CHANGED)
		if ice[i] > 0.0:
			ice[i] = maxf(0.0, ice[i] - DT * (0.4 if _snow > 0.3 else 1.0))
			if _w[i] < World.SHALLOW * 0.5: ice[i] = 0.0
			if ice[i] == 0.0: _event(i, Ev.CHANGED)
		if burn[i] > 0.0:
			if _w[i] > 0.09:
				burn[i] = 0.0
				_event(i, Ev.DOUSED)
			else:
				var wet := maxf(_rain, _snow * 0.6)
				burn[i] = maxf(0.0, burn[i] - DT * (1.0 + 3.0 * wet))
				if burn[i] == 0.0: _event(i, Ev.DOUSED if wet > 0.35 else Ev.BURNT)
				else: fire.append(i)
		if wall[i] > 0.0 or ice[i] > 0.0 or burn[i] > 0.0: keep.append(i)
	var dry := clampf(1.0 - 1.6 * _rain - _snow, 0.0, 1.0)
	var alive := fire.size()
	for i in fire:
		var hot := 1.6 if _is_tree(_obj[i]) else 1.0
		for d in DIRS:
			var j := i + d.x + d.y * N
			if j < 0 or j >= N * N: continue      # api di baris tepi peta
			if ice[j] > 0.0:
				ice[j] = maxf(0.01, ice[j] - DT * 1.5)
				continue
			if dry <= 0.0 or alive >= MAX_FIRE or burn[j] > 0.0: continue
			var push := clampf(1.0 + (_wind.x * d.x + _wind.y * d.y) / 22.0, 0.08, 4.0)
			if _rng.randf() > SPREAD * 1.44 * hot * push * dry: continue
			var f := _flam(_obj[j], _ground[j])
			if f <= 0.0 or _rng.randf() * 1.2 > f or _w[j] > 0.03 or wall[j] > 0.0 or solid[j] or cliff[j]: continue
			burn[j] = _rng.randf_range(9.0, 15.0) if _is_tree(_obj[j]) else _rng.randf_range(3.5, 6.5)
			keep.append(j)
			alive += 1
	if _snow > 0.4:   # air tenang di tanah bersalju membeku sendiri
		for k in 40:
			var i := _rng.randi_range(maxi(3, _region.position.y), mini(N - 4, _region.end.y - 1)) * N + _rng.randi_range(maxi(3, _region.position.x), mini(N - 4, _region.end.x - 1))
			if _w[i] <= World.SHALLOW or absf(_fx[i]) + absf(_fy[i]) > 25.0 or wall[i] > 0.0: continue
			if _ground[i] != G.SNOW and _ground[i - 3] != G.SNOW and _ground[i + 3] != G.SNOW and _ground[i - 3 * N] != G.SNOW and _ground[i + 3 * N] != G.SNOW: continue
			if ice[i] <= 0.0:
				keep.append(i)
				_event(i, Ev.CHANGED)
			ice[i] = maxf(ice[i], _rng.randf_range(20.0, 40.0))
	_list = keep

func _event(i: int, kind: int) -> void:
	_ev.append(i); _ev.append(kind)
