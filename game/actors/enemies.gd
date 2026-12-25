extends Node2D
## Pengelola musuh: kemunculan per bioma/jarak/waktu, giliran serang, kepungan, saling dorong, sarang bos, jarahan.
const Base := preload("res://actors/enemy_base.gd")
const Minion := preload("res://actors/enemy_minion.gd")
const WolfKing := preload("res://actors/enemy_wolfking.gd")
const Naga := preload("res://actors/enemy_naga.gd")
const CAP := 24
const SAFE := 17 * 16.0          # tak ada musuh lahir sedekat ini ke sekte
const TEPI := 5 * 16.0           # juga tidak sedekat ini ke pagar permukiman
const FAR := 660.0
const BOSS_WAKE := 720.0
const INTI: Array[int] = [0, 2, 2, 2, 2, 3, 3, 4, 4, 5]      # tingkat Beast Core menurut tingkat daerah
const BOSS_RESPAWN := 720.0      # satu hari dunia

var player: Node2D
var list: Array = []             # semua musuh hidup & sekarat
var auto := true                 # tes mematikan kemunculan otomatis
var _spawn_t := 2.0
var _pack_t := 0.0
const D := preload("res://logic/data.gd")
var _boss := {}   # hitung mundur muncul; -1 = sedang ada
var _frame := 0
var _down := false
var tamu := false       # bos cerita yang tempatnya di jantung kota: selama ia hidup, alun-alun itu bukan tempat aman
var _grid := AStarGrid2D.new()  # dipakai pengejar yang terhalang tebing

static var _skrip := {}      # tetap dipegang: skrip yang musuh terakhirnya mati dibuang Godot, lalu menyusunnya lagi menahan layar 130 ms di tengah permainan
static func _siap_skrip(path: String) -> GDScript:
	if not _skrip.has(path): _skrip[path] = load(path)
	return _skrip[path]

func _ready() -> void:
	y_sort_enabled = true
	_grid.region = Rect2i(0, 0, World.N, World.N)
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	_grid.update()
	var pass_ := [World.O.NONE, World.O.HERB, World.O.LOTUS, World.O.FLAMEFLOWER]
	if World.ready_data():
		for i in World.N * World.N:
			var t := Vector2i(i % World.N, i / World.N)
			if World.cliff[i] or World.solid[i] or World.ground[i] == World.G.LAVA or not World.obj[i] in pass_: _grid.set_point_solid(t)
			elif World.water[i] > World.DEEP: _grid.set_point_weight_scale(t, 6.0)
		for k: String in D.ENEMIES:      # bos cerita yang petanya tidak menyediakan sarang
			if D.ENEMIES[k].get("di", "") == World.peta and World.bos.get(k, Vector2.ZERO) == Vector2.ZERO: World.bos[k] = _sarang()
	for k: String in World.bos:      # waktu mati bos ikut tersimpan di GS.counts
		_boss[k] = clampf(BOSS_RESPAWN - (GS.play_time - GS.counts["mati_" + k]), 0.0, BOSS_RESPAWN) if GS.counts.has("mati_" + k) else 0.0
	var penghuni: Array = World.bos.keys()
	for g: Dictionary in D.spawn_di(World.peta).values(): penghuni.append_array(g.keys())
	for k: String in penghuni: if D.TEMPUR.get(k, {}).has("skrip"): _siap_skrip(D.TEMPUR[k].skrip)
	Bus.bos_diburu.connect(_diburu)
	Bus.player_died.connect(func() -> void: _down = true)
	Bus.player_respawned.connect(func() -> void: _down = false)

## Yang sedang bertarung dengan pemain dibiarkan.
func _diburu(kind: String) -> void:
	if list.any(func(e: Base) -> bool: return e.kind == kind and not e.dead and e.state != Base.S.WANDER): return
	for e: Base in list: if e.kind == kind: e.queue_free()
	GS.counts["mati_" + kind] = maxi(1, int(GS.play_time))
	if _boss.has(kind): _boss[kind] = BOSS_RESPAWN

## Tanah lapang terdekat di luar sekte yang bisa dicapai jalan kaki.
func _sarang() -> Vector2:
	for jauh in range(22, 90, 4):
		for k in 16:
			var t := World.tile(World.spawn) + Vector2i((Vector2.from_angle(k * TAU / 16.0) * jauh).round())
			var lapang := true
			for i in 49:
				var q := t + Vector2i(i % 7 - 3, i / 7 - 3)
				lapang = lapang and World.inside(q) and not _grid.is_point_solid(q) and World.water[q.y * World.N + q.x] <= World.SHALLOW
			if not lapang: continue
			var jalur := path(World.spawn, World.center(t))
			if not jalur.is_empty() and jalur[-1] == t: return World.center(t)
	return Vector2.ZERO

func player_pos() -> Vector2: return player.global_position if is_instance_valid(player) else World.spawn
## Petak demi petak dari a ke b, sejauh yang terjangkau.
func path(a: Vector2, b: Vector2) -> Array[Vector2i]:
	var from := World.tile(a)
	if _grid.is_point_solid(from):      # berdiri di sudut petak pohon: mulai dari tetangga terbuka terdekat
		var best := INF
		for k in 9:
			var t := World.tile(a) + Vector2i(k % 3 - 1, k / 3 - 1)
			if not World.inside(t) or _grid.is_point_solid(t): continue
			var far := World.center(t).distance_to(a)
			for q in range(1, 5):      # tetangga di balik batang pohon hanya pilihan terakhir
				if World._box(a.lerp(World.center(t), q / 4.0), 4.0, false):
					far += 100.0
					break
			if far < best:
				best = far
				from = t
	return _grid.get_id_path(from, World.tile(b), true)
func player_vel() -> Vector2:
	var v: Variant = player.get("vel") if is_instance_valid(player) else null
	return v if v is Vector2 else Vector2.ZERO
## Di dalam sekte pemain aman: pemburu berbalik dan penembak dari luar berhenti membidik.
func player_ok() -> bool: return is_instance_valid(player) and not _down and not in_sanctuary(player_pos())
func in_sanctuary(p: Vector2) -> bool: return not tamu and (p.distance_to(World.spawn) < World.TENANG or World.aman(p) and not _serbu())
func _serbu() -> bool: return GS.quest < D.QUESTS.size() and D.QUESTS[GS.quest].get("serbu", false)      # misi serbuan memang terjadi di dalam kota

static func level_at(p: Vector2) -> int:
	return maxi(0, roundi(World.level_di(p)) + randi_range(-1, 1))

# ---------------------------------------------------------------- putaran utama
func _physics_process(dt: float) -> void:
	if not World.ready_data(): return
	if not is_instance_valid(player): player = get_tree().get_first_node_in_group("player")
	if player == null: return
	_frame += 1
	var pp := player_pos()
	for i in range(list.size() - 1, -1, -1):
		if not is_instance_valid(list[i]) or list[i].is_queued_for_deletion(): list.remove_at(i)
	tamu = list.any(func(e: Base) -> bool: return e.is_boss and not e.dead and World.tenang(e.home) and e.home.distance_to(pp) < BOSS_WAKE)
	for e: Base in list:
		var dist := e.position.distance_to(pp)
		if e.is_boss and dist > BOSS_WAKE and (e.state == Base.S.WANDER) and not e.dead:
			e.visible = false
			continue
		e.visible = true
		e.lag += dt
		if dist > 380.0 and not e.dead and not e.is_boss and (_frame + e.get_index()) % 3: continue
		e.step(minf(e.lag, 0.1))
		e.lag = 0.0
		if not e.is_boss and not e.dead and dist > FAR: e.queue_free()
	_separate(dt)
	_pack_t -= dt
	if _pack_t <= 0.0:
		_pack_t = 0.25
		_arrange_packs(pp)
	if auto: _spawner(dt, pp)

func _separate(dt: float) -> void:
	for i in list.size():
		var a: Base = list[i]
		if a.dead or not a.visible or a.z > 8.0: continue
		for j in range(i + 1, list.size()):
			var b: Base = list[j]
			var dv := b.position - a.position
			var r := a.radius + b.radius
			if absf(dv.x) > r or absf(dv.y) > r or b.dead or b.z > 8.0: continue
			var l := dv.length()
			if l >= r: continue
			var n := dv / l if l > 0.1 else Vector2.from_angle(randf() * TAU)
			var f := (r - l) * 60.0 * dt * 1.6
			var ma: float = a.d.mass
			var mb: float = b.d.mass
			a.vel -= n * f * 2.0 * mb / (ma + mb) * 4.0
			b.vel += n * f * 2.0 * ma / (ma + mb) * 4.0
		# dorong pemain: badan besar terasa berat
		var pd := player_pos() - a.position
		var rr := a.radius + 5.0
		if pd.length_squared() < rr * rr and float(player.get("z")) < 10.0 and a.state != Base.S.ATTACK:
			var pn := pd.normalized() if pd != Vector2.ZERO else Vector2.RIGHT
			var ov := rr - pd.length()
			a.vel -= pn * ov * 60.0 * dt * 6.0 / float(a.d.mass)
			player.set("vel", player_vel() + pn * ov * 60.0 * dt * 6.0 * minf(1.0, float(a.d.mass) * 0.5))

## Kawanan membagi sudut di sekeliling pemain secara merata tanpa saling silang.
func _arrange_packs(pp: Vector2) -> void:
	var pack: Array = list.filter(func(e: Base) -> bool: return not e.dead and e.laku in ["wolf", "icewolf"] and e.state >= Base.S.CHASE and e.state != Base.S.RETURN)
	if pack.is_empty(): return
	pack.sort_custom(func(a: Base, b: Base) -> bool: return (a.position - pp).angle() < (b.position - pp).angle())
	var base := (pack[0].position as Vector2 - pp).angle() + 0.12
	for i in pack.size(): pack[i].slot = base + i * TAU / pack.size()

## Giliran serang jarak dekat; dari belakang pemain dapat jatah tambahan.
func may_attack(who: Base) -> bool:
	var lim := 3 if World.is_night() else 2
	var f: Variant = player.get("facing")
	if f is Vector2 and (f as Vector2).dot(who.position - player_pos()) < 0.0: lim += 1
	for e: Base in list:
		if e != who and not e.dead and not e.is_boss and e.laku != "fox" and (e.state == Base.S.WINDUP or e.state == Base.S.ATTACK): lim -= 1
	return lim > 0

## Teman sejenis di sekitar ikut waspada.
func alarm(who: Base, r: float) -> void:
	for e: Base in list:
		if e != who and not e.dead and not e.is_boss and (e.kind == who.kind or who.is_boss) and e.position.distance_to(who.position) < r: e.provoke()

func scatter(who: Base) -> void:
	for e: Base in list:
		if e != who and not e.dead and e.laku in ["wolf", "icewolf"]: e._to(Base.S.RETURN)

# ---------------------------------------------------------------- kemunculan
func alive() -> int:
	var n := 0
	for e: Base in list: n += int(not e.dead and e.visible)
	return n

func spawn(kind: String, p: Vector2, level := -1) -> Node2D:
	var skrip: String = D.TEMPUR.get(kind, {}).get("skrip", "")
	var e: Base = (_siap_skrip(skrip) if skrip != "" else {"wolfking": WolfKing, "naga": Naga}.get(kind, Minion)).new()
	e.setup(self, kind, p, level_at(p) if level < 0 else level)
	add_child(e)
	list.append(e)
	e.tree_exiting.connect(func() -> void: list.erase(e))      # pemain & jurus bisa menyentuh daftar sebelum giliran bersih-bersih kita
	return e

func summon(kind: String, at: Vector2, n: int, level: int) -> void:
	for k in n:
		if alive() >= CAP: return
		for tries in 8:
			var p := at + Vector2.from_angle(randf() * TAU) * randf_range(60, 130)
			if World.blocked(p) or World.depth_at(p) > 0.3: continue
			var e: Base = spawn(kind, p, maxi(0, level))
			e.leash = 700.0
			e.provoke()
			Bus.explosion.emit(p, 14.0, "angin")
			break

## cari = buruan misi yang sedang langka: didahulukan di mana pun ia bisa hidup.
static func pick_kind(p: Vector2, cari: Array = []) -> String:
	var i := World.idx(p)
	var w := {}
	var night := World.is_night()
	var wet := World.depth_at(p) > 0.25
	var q: Dictionary = GS.D.QUESTS[GS.quest] if GS.quest < GS.D.QUESTS.size() else {}
	if q.get("serbu", false) and q.peta == World.peta and not wet and not GS.counts.has("serbuan_pulau"): return q.what      # sisa penyerang baru berkeliaran sesudah barisannya pecah
	var sendiri: Dictionary = D.spawn_di(World.peta)
	if not sendiri.is_empty(): w = sendiri.get("air" if wet else World.ground[i], {}).duplicate()
	elif wet: return "snake"
	else: match World.ground[i]:
		World.G.GRASS: w = {"wolf": 5, "boar": 4, "fox": 2}
		World.G.FOREST: w = {"wolf": 5, "boar": 4, "fox": 3, "rogue": 1}
		World.G.BAMBOO: w = {"fox": 6, "wolf": 2, "rogue": 2}
		World.G.SNOW: w = {"icewolf": 6, "golem": 2, "fox": 1}
		World.G.STONE: w = {"golem": 5, "rogue": 2, "boar": 1}
		World.G.ASH: w = {"firespirit": 6, "golem": 2, "rogue": 1}
		World.G.BURNT: w = {"firespirit": 3, "boar": 1}
		World.G.SAND: w = {"boar": 2, "rogue": 1}
		World.G.PATH: w = {"rogue": 1}
	if World.peta == "embun" and p.distance_to(World.spawn) < 40 * 16.0: w.erase("rogue")       # terlalu berat untuk pemula
	if night:
		for k in ["wolf", "icewolf", "fox", "rogue"]:
			if w.has(k): w[k] *= 2
		w.erase("boar")
	if World.rain > 0.2:
		for k: String in w.keys(): if D.TEMPUR.get(k, {}).get("laku", k) == "firespirit": w.erase(k)
	if q.get("type") == "kill" and q.peta == World.peta and not wet and not w.is_empty() and not D.ENEMIES[q.what].get("boss", false) \
			and not sendiri.is_empty() and not sendiri.values().any(func(g: Dictionary) -> bool: return g.has(q.what)):
		w[q.what] = w.values().max()      # buruan misi yang bukan penghuni daerah ini tetap harus bisa ditemukan
	for b: String in cari: if w.has(b): return b
	for b: String in GS.buruan(): if w.has(b): w[b] *= 4       # buruan misi lebih sering muncul di wilayahnya
	var total := 0
	for k in w: total += w[k]
	if total == 0: return ""
	var r := randi() % total
	for k in w:
		r -= w[k]
		if r < 0: return k
	return ""

func _spawner(dt: float, pp: Vector2) -> void:
	_bosses(dt, pp)
	_spawn_t -= dt
	if _spawn_t > 0.0: return
	var night := World.is_night()
	_spawn_t = randf_range(0.8, 1.6) if night else randf_range(1.6, 3.2)
	var far := clampf(pp.distance_to(World.spawn) / 1500.0, 0.0, 1.0)
	var goal := mini(CAP, int(lerpf(7.0, 14.0, far) * (1.6 if night else 1.0) * float(D.PETA[World.peta].get("padat", 1.0))))
	if World.aman(pp, 24 * 16.0): goal = ceili(goal * 0.5)      # pinggiran sekte dan kota
	var free := goal - alive()
	var cari := GS.buruan().filter(func(b: String) -> bool: return list.filter(func(e: Base) -> bool: return e.kind == b and not e.dead).size() < 3)
	if alive() >= CAP + 4 or free <= 0 and cari.is_empty(): return
	if list.any(func(e: Base) -> bool: return e.is_boss and not e.dead and e.state >= Base.S.CHASE and e.state != Base.S.RETURN): return   # duel bos tidak diganggu
	var serbu := _serbu()
	if player and player.get("meditating") and World.aman(pp, 24 * 16.0) and not serbu: return      # semedi di dekat rumah tidak didatangi yang baru
	for tries in 6 if cari.is_empty() else 30:
		var p := pp + Vector2.from_angle(randf() * TAU) * randf_range(310.0, 430.0)    # di luar layar 480x270
		if not World.inside(World.tile(p)) or p.distance_to(World.spawn) < SAFE or World.blocked(p) or World.aman(p, TEPI) and not serbu: continue
		if World.burn[World.idx(p)] > 0.0: continue
		var k := pick_kind(p, cari)
		if k == "" or not cari.is_empty() and not k in cari and (tries < 24 or free <= 0): continue
		var n := 1
		var laku: String = D.TEMPUR.get(k, {}).get("laku", k)
		if D.TEMPUR.get(k, {}).has("kawan"): n = randi_range(1, D.TEMPUR[k].kawan)
		elif laku == "wolf" or laku == "icewolf": n = randi_range(2, 5 if night else 4)
		elif laku == "firespirit" or laku == "snake": n = randi_range(1, 2)
		if p.distance_to(World.spawn) < 28 * 16.0 or World.aman(p, 12 * 16.0): n = mini(n, 2)
		for j in mini(n, maxi(free, 1)):
			var q := p + Vector2(randf_range(-26, 26), randf_range(-26, 26)) * float(j > 0)
			if World.blocked(q) or World.aman(q, TEPI) and not serbu or (World.depth_at(q) > 0.25) != (World.depth_at(p) > 0.25): continue
			spawn(k, q, level_at(q) + int(night))
		return

func _bosses(dt: float, pp: Vector2) -> void:
	for k: String in _boss:
		if _boss[k] < 0.0: continue
		_boss[k] = maxf(0.0, _boss[k] - dt)
		var lair: Vector2 = World.bos.get(k, Vector2.ZERO)
		var info: Dictionary = D.ENEMIES.get(k, {})
		if _boss[k] > 0.0 or lair == Vector2.ZERO or not GS.syarat(info.get("syarat", "")): continue
		if info.get("sekali", false) and GS.counts.get(k, 0) > 0: continue
		var dist := lair.distance_to(pp)
		if dist < (0.0 if info.has("syarat") or _frame < 10 else 300.0) or dist > BOSS_WAKE: continue      # bos cerita boleh muncul di depan mata: pemain baru saja memanggilnya; begitu juga bila dunia baru dimuat di sarangnya
		spawn(k, lair, info.get("lv", roundi(World.level_di(lair)) + 1))
		_boss[k] = -1.0

# ---------------------------------------------------------------- jarahan
func drop_loot(e: Base) -> void:
	if e.is_boss:
		_boss[e.kind] = BOSS_RESPAWN
		GS.counts["mati_" + e.kind] = maxi(1, int(GS.play_time))
	var st: int = roundi(float(e.d.stones) * (1.0 + e.level * 0.22) * randf_range(0.7, 1.3) * (1.0 + GS.dao.n("untung_jatuhan")))
	_give("stone", maxi(1, st), e.global_position)
	for id: String in e.d.get("jatuh", {}):      # bahan misi: {barang: peluang}
		GS.add_item(id, _acak(e.d.jatuh[id]))      # langsung masuk tas: barang misi tidak boleh hanyut atau tertinggal
	for id: String in ["core", "scale"]:
		var c: float = e.d[id]
		if not e.is_boss and c > 0.0: c = minf(0.8, c + e.level * 0.012)
		_give(id, _acak(c), e.global_position)
	var tk: int = 9 if World.peta == "surga" else (D.Wil.tingkat(World.peta) if D.Wil.ada(World.peta) else 0)
	if tk > 0: _give("core%d" % INTI[tk], _acak(2.0 if e.is_boss else (1.0 if e.d.get("langka", false) else (0.04 if tk < 3 else 0.08))), e.global_position)

## 1,3 = satu pasti, satu lagi berpeluang 30%.
static func _acak(c: float) -> int: return int(c) + int(randf() < c - floorf(c))

func _give(id: String, n: int, p: Vector2) -> void:
	if n <= 0: return
	var c := get_tree().get_first_node_in_group("combat")
	if c and c.has_method("drop"): c.drop(id, n, p)
	elif id == "stone": GS.stones += n
	elif GS.has_method("add_item"): GS.add_item(id, n)

## Luka susulan di satu titik: lingkaran peringatan dulu, baru meledak. Batal bila pemiliknya sudah kalah.
func tanda(e: Base, p: Vector2, r: float, sec: float, mult: float, el: String) -> void:
	var c := get_tree().get_first_node_in_group("combat")
	if c == null or not c.has_method("mark") or World.blocked(p, true): return
	c.mark(p, r, sec, Base.TELE if el == "phys" else Base.ELEM_COL[el])
	var siapa: WeakRef = weakref(e)      # lambda yang memegang musuh yang sudah dibuang mencetak galat
	c.later(sec, func() -> void:
		var m: Base = siapa.get_ref()
		if m == null or m.dead: return
		if el == "petir": m._atas_nama(func(_c: Node2D) -> void: c.strike(p, r, m.dmg * mult, "enemy", 0.35))
		else:
			Bus.explosion.emit(p, r, el)
			m._strike(r, mult, el, p))
