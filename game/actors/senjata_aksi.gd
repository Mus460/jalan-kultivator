extends Node2D
## Serangan delapan jenis senjata: anak Combat, dipanggil player.gd. Data dan artinya: logic/jurus/senjata.gd.
## daya = GS.atk(); pengali langkah, sifat senjata, kebal/rentan, dan angka pohon "<senjata>_daya" dikalikan di sini.
const S := preload("res://logic/jurus/senjata.gd")
const V := preload("res://render/vfx/vfx.gd")
const J := V.J
const L := V.L
const P := V.Pal
const NADA := [1.0, 1.125, 1.26, 1.5, 1.68]      # tangga nada pentatonik
const SEMANGAT_SEC := 4.0
const LUKA_SEC := 4.0

var kini := {}                       # {senjata, langkah} selama pukulannya mendarat; dibaca Combat untuk konteks pohon
var terkena: Array[Node] = []        # musuh yang kena tebasan terakhir
var semangat_t := 0.0                # sisa detik lagu kecapi menguatkan kawan
var terbang: Array[Dictionary] = []  # panah dan nada: {j, p, v, dmg, t, r, tembus, kena, fx, langkah, udara}
var _luka := {}                      # musuh -> sisa detik luka golok
var _petik := 0

func _cb() -> Node2D: return get_parent() as Node2D
func _vfx() -> V: return get_tree().get_first_node_in_group("vfx") as V
func _n(kunci: String) -> float:
	var dao: Variant = GS.get("dao")      # pohon jurus; belum ada di uji lama
	return dao.n(kunci) if dao else 0.0
func _picu(saat: String, k: Dictionary) -> void:
	var dao: Variant = GS.get("dao")
	if dao: dao.picu(saat, k)

static func banyak(j: String) -> int: return S.SENJATA[j].combo.size()

## Satu baris combo sesudah laju dan jangkauan dari pohon.
func baris(j: String, i: int) -> Array:
	var c: Array = S.SENJATA[j].combo[i].duplicate()
	var laju := 1.0 + clampf(_n("laju") + _n(j + "_laju"), -0.5, 0.4)
	c[0] /= laju
	c[1] /= laju
	c[3] *= 1.0 + _n(j + "_jangkau")
	return c

## Tarikan tali dipercepat laju yang sama.
func tarikan(detik: float) -> int: return S.tarikan(detik * (1.0 + clampf(_n("laju") + _n("busur_laju"), -0.5, 0.4)))

## Tambahan daya pendamping dan murid selama lagu masih terdengar.
func semangat() -> float: return S.angka("kecapi", "semangat") if semangat_t > 0.0 else 0.0

func bunyi(j: String, i: int, at: Vector2) -> void:
	match j:
		"pedang": Sfx.play("swing_%d" % (i + 1), at)
		"golok": Sfx.play("swing_%d" % (i + 1), at, 1.0, 0.86)
		"tombak": Sfx.play("swing_%d" % (3 if i == 2 else 1), at, 0.0, 1.12)
		"palu": Sfx.play("swing_3", at, 1.0, 0.68)
		"kipas": Sfx.play("wind", at, -7.0, 1.25 if i < 2 else 1.0)
		"busur": Sfx.play("dash", at, -8.0, [1.7, 1.5, 1.3][i])
		"belati": Sfx.play("swing_%d" % (1 + i % 2), at, -3.0, 1.35)
		"kecapi":
			_petik = (_petik + [1, 2, 3][i]) % NADA.size()
			Sfx.play("orb", at, -6.0, NADA[_petik])

## Satu pukulan. Mengembalikan jumlah musuh yang langsung kena (panah dan nada menghitung sendiri belakangan).
func tebas(j: String, langkah: int, dari: Vector2, arah: Vector2, daya: float) -> int:
	arah = arah.normalized() if arah != Vector2.ZERO else Vector2.RIGHT
	var c := baris(j, langkah)
	var tutup := langkah == banyak(j) - 1
	var dmg: float = daya * float(c[2]) * (1.0 + _n(j + "_daya"))
	var jauh: float = c[3]
	kini = {"senjata": j, "langkah": langkah}
	terkena.clear()
	var n := 0
	match c[5]:
		"tebas":
			if j == "pedang": n = _cb().melee(dari, arah, dmg, jauh, tutup, langkah == 1)
			else:
				var kena := _di_kipas(dari, arah, jauh, 1.25)
				_gambar_tebas(j, dari, arah, jauh, langkah, tutup)
				for e in kena: _pukul(e, j, dmg, arah.lerp(dari.direction_to(e.global_position), 0.4) * (300.0 if j == "golok" and tutup else 140.0 if j == "golok" else 45.0), dari, tutup)
				n = kena.size()
		"tusuk": n = _tusuk(j, dari, arah, jauh, dmg, tutup)
		"hantam": n = _hantam(j, dari, arah, jauh, dmg, tutup)
		"kibas": n = _kibas(j, dari, arah, jauh, dmg, tutup)
		"panah": _panah(dari, arah, jauh, dmg, langkah)
		"nada": _nada(dari, arah, jauh, dmg, langkah, tutup)
	kini = {}
	if n > 0:
		if j != "pedang": Bus.shake.emit(4.0 if j == "palu" and tutup else 2.6 if tutup or j == "palu" else 0.8 if j == "belati" else 1.2)
		if tutup:
			var k := {"at": dari + arah * jauh * 0.6, "unsur": "phys", "daya": dmg, "senjata": j}
			var dekat := INF
			for e in terkena:      # sasarannya yang terdekat dan masih hidup
				if not _cb()._alive(e) or e.hit_dist(dari) >= dekat: continue
				dekat = e.hit_dist(dari)
				k.merge({"target": e, "at": e.global_position}, true)
			_picu("tebas3", k)
	return n

# ---------------------------------------------------------------- mengenai
func _pukul(e: Node2D, j: String, dmg: float, dorong: Vector2, dari: Vector2, tutup: bool) -> void:
	var cb := _cb()
	var m := S.lawan(e.kind, e.laku, j)
	match j:
		"golok":
			if _luka.get(e, 0.0) > 0.0: m *= 1.0 + S.angka(j, "gerak") * clampf((e.vel as Vector2).length() / 70.0, 0.0, 1.0)
		"palu":
			var keras: float = e.d.res.get("phys", 1.0)
			if keras > 0.0: m *= maxf(1.0, S.angka(j, "tembus_keras") / keras)
		"belati":
			if (e.face as Vector2).dot(dari.direction_to(e.global_position)) > 0.35: m *= S.angka(j, "belakang")
	if tutup or j == "palu": Sfx.play("hit_heavy", e.global_position, 0.0 if tutup else -4.0)
	var v := _vfx()
	if v: v.pantau._kena_pedang = maxf(v.pantau._kena_pedang, 0.1 if j == "palu" and tutup else 0.084 if tutup or j == "palu" else 0.035)
	terkena.append(e)
	cb._deal(e, dmg * m, "phys", dorong, dari)
	if not cb._alive(e): return
	match j:
		"golok":
			if tutup:
				_luka[e] = LUKA_SEC
				e.apply_status("luka", LUKA_SEC)
		"belati": if tutup: e.apply_status("racun", 4.0)
		"palu": e.apply_status("stun", 1.1 if tutup else 0.4)

func _di_kipas(dari: Vector2, arah: Vector2, jauh: float, setengah: float) -> Array[Node]:
	return _cb()._targets("player").filter(func(e: Node2D) -> bool:
		var d: float = e.hit_dist(dari)
		return d <= jauh and (d < 5.0 or absf(arah.angle_to(e.global_position - dari)) <= setengah + minf(0.6, float(e.radius) / maxf(8.0, dari.distance_to(e.global_position)))))

func _di_garis(dari: Vector2, ke: Vector2, lebar: float) -> Array[Node]:
	return _cb()._targets("player").filter(func(e: Node2D) -> bool: return e.hit_dist(Geometry2D.get_closest_point_to_segment(e.global_position, dari, ke)) <= lebar)

func _tusuk(j: String, dari: Vector2, arah: Vector2, jauh: float, dmg: float, tutup: bool) -> int:
	var kena := _di_garis(dari, dari + arah * jauh, 4.0)
	if _cb()._in_radius(dari, 22.0, "player").size() >= 3: dmg *= S.angka(j, "kerumun")
	var v := _vfx()
	if v:
		var pusat := dari + World.naik(Vector2(0, -9))
		v.muat(L.ATAS, J.KOMET, pusat + arah * jauh, 4.0 if tutup else 3.0, 0.16, _emas(P.QI), arah.angle(), jauh * 0.8, 4.0)
		v.muat(L.ATAS, J.GARIS, pusat + arah * jauh * 0.55, jauh * 0.6, 0.2, _emas(P.QI), arah.angle(), 9.0 if tutup else 5.0)
		if tutup: v.muat(L.ATAS, J.BINTANG, pusat + arah * jauh, 14.0, 0.2, _emas(P.QI), arah.angle(), 0.9, 8.0)
	for e in kena: _pukul(e, j, dmg, arah * (190.0 if tutup else 70.0), dari, tutup)
	return kena.size()

func _hantam(j: String, dari: Vector2, arah: Vector2, jauh: float, dmg: float, tutup: bool) -> int:
	var r := 30.0 if tutup else 21.0
	var at := dari + arah * (jauh - 14.0)
	var kena: Array = _cb()._in_radius(at, r, "player")
	Sfx.play("golem_slam", at, -5.0 if tutup else -11.0, 1.15)
	var v := _vfx()
	if v:
		v.muat(L.ATAS, J.GELOMBANG, at, r * 1.25, 0.28, _emas(P.TANAH), 0.0, 0.6, 7.0 if tutup else 4.0)
		v.muat(L.BAWAH, J.GELOMBANG, at, r * 1.7, 0.36, P.DEBU, 0.0, 0.6, 5.0)
		if World.depth_at(at) > World.SHALLOW: Bus.splash.emit(at, 0.9)
		else: v.muat(L.TANAH, J.RETAK, at, r * 1.1, 3.4, P.TANAH, 0.0, 9.0 if tutup else 6.0)
		v.pancar(14 if tutup else 7, V.B.KEPING, at, 3.0, P.ASAP, 0.0, PI, 90.0, 150.0, 0.9, 2.0)
		v.kejut(at, r * 2.0, 2.4 if tutup else 1.2, 0.26)
	for e in kena: _pukul(e, j, dmg, dari.direction_to(e.global_position) * (260.0 if tutup else 120.0), dari, tutup)
	_pecah(at, r)
	return kena.size()

## Dinding bumi runtuh dan bongkah bijih pecah; hasilnya sama dengan menambang.
func _pecah(at: Vector2, r: float) -> void:
	var c := World.tile(at)
	for y in range(c.y - 2, c.y + 3):
		for x in range(c.x - 2, c.x + 3):
			var t := Vector2i(x, y)
			if not World.inside(t) or World.center(t).distance_to(at) > r: continue
			var i := y * World.N + x
			if World.wall[i] > 0.0: _cb()._sim("_do", [func() -> void: World.wall[i] = minf(World.wall[i], 0.01)])      # sim yang meruntuhkannya, supaya petak dan gambarnya ikut berubah
			if World.obj[i] != World.O.ORE: continue
			var id: Variant = _cb()._sim("harvest", [t])
			if id is String and id != "":
				Bus.explosion.emit(World.center(t), 8.0, "tanah")
				_cb().drop(id, randi_range(1, 2), World.center(t), true)

func _kibas(j: String, dari: Vector2, arah: Vector2, jauh: float, dmg: float, tutup: bool) -> int:
	var cb := _cb()
	var kena := _di_kipas(dari, arah, jauh, 1.35)
	cb._gust(dari + arah * jauh * 0.5, arah, jauh, 170.0)
	var v := _vfx()
	if v:
		var pusat := dari + World.naik(Vector2(0, -9))
		var naik := -1.0 if arah.x < 0.0 else 1.0
		v.muat(L.ATAS, J.BUSUR, pusat, jauh + 4.0, 0.28, P.ANGIN3 if tutup else P.ANGIN, arah.angle(), 1.0, naik)
		for s: float in ([-0.7, 0.0, 0.7] if tutup else [0.0]): v.muat(L.ATAS, J.BILAH, pusat + arah.rotated(s) * jauh * 0.75, 11.0, 0.2, P.ANGIN, arah.angle() + s)
		v.riak(dari + arah * jauh * 0.6, jauh * 0.4, 1.4)
	for e in kena: _pukul(e, j, dmg, dari.direction_to(e.global_position) * (420.0 if tutup else 210.0), dari, tutup)
	for s in cb.shots:
		if s.own != "enemy" or s.dead or s.p.distance_to(dari) > jauh + 10.0 or absf(arah.angle_to(s.p - dari)) > 1.5: continue
		cb._pop(s)
		Sfx.play("parry", s.p)
		_picu("tangkis", {"at": s.p, "unsur": "phys", "daya": dmg, "senjata": j})
	return kena.size()

# ---------------------------------------------------------------- panah dan nada
func _panah(dari: Vector2, arah: Vector2, jauh: float, dmg: float, langkah: int) -> void:
	var pl := _cb()._player() as Node2D
	if pl and (pl.get("vel") as Vector2).length() > 45.0: dmg *= S.angka("busur", "jalan")
	var laju: float = [330.0, 420.0, 540.0][langkah]
	_lepas({"j": "busur", "p": dari + arah * 8.0, "v": arah * laju, "dmg": dmg, "t": jauh / laju, "r": 4.0, "tembus": 1 if langkah == 2 else 0, "langkah": langkah, "awal": dari})

func _nada(dari: Vector2, arah: Vector2, jauh: float, dmg: float, langkah: int, tutup: bool) -> void:
	semangat_t = SEMANGAT_SEC
	var sudut := [-0.55, 0.0, 0.55] if tutup else [0.3 if langkah == 0 else -0.3]
	for s: float in sudut:
		_lepas({"j": "kecapi", "p": dari + arah * 6.0, "v": arah.rotated(s) * 185.0, "dmg": dmg / sudut.size(), "t": jauh / 185.0, "r": 7.0, "tembus": 0, "langkah": langkah, "awal": dari})
	var v := _vfx()
	if v: v.muat(L.ATAS, J.GELOMBANG, dari, 30.0 if tutup else 18.0, 0.34, P.EMAS if tutup else P.JIWA, 0.0, 0.6, 3.0)

func _lepas(x: Dictionary) -> void:
	var pl := _cb()._player() as Node2D
	x.merge({"kena": {}, "fx": -1, "tutup": x.langkah == 2, "udara": pl != null and pl.get("flying") == true})
	var v := _vfx()
	if v and x.j == "busur": x.fx = v.muat(L.ATAS, J.KOMET, _tinggi(x.p), 2.0 + x.langkah, 9.0, _emas(P.BAJA), x.v.angle(), 8.0 + 10.0 * x.langkah, 4.0)
	elif v: x.fx = v.muat(L.ATAS, J.BILAH, _tinggi(x.p), 9.0, 9.0, P.EMAS if x.tutup else P.JIWA, x.v.angle())
	terbang.append(x)

func _tinggi(p: Vector2) -> Vector2: return p + World.naik(Vector2(0, -10))
func _emas(biasa: int) -> int: return P.EMAS if GS.sword >= 8 else biasa      # sama dengan sabit pedang di resep.gd

func _physics_process(dt: float) -> void:
	if not World.ready_data(): return
	semangat_t = maxf(0.0, semangat_t - dt)
	for e: Variant in _luka.keys():
		_luka[e] -= dt
		if not is_instance_valid(e) or _luka[e] <= 0.0: _luka.erase(e)
	if terbang.is_empty(): return
	var musuh: Array[Node] = _cb()._targets("player")
	for x in terbang: _langkah(x, dt, musuh)
	terbang = terbang.filter(func(x: Dictionary) -> bool: return x.t > 0.0)
	queue_redraw()

func _langkah(x: Dictionary, dt: float, musuh: Array[Node]) -> void:
	var cb := _cb()
	x.t -= dt
	if x.j == "kecapi":
		var dekat := 130.0
		var ke := Vector2.INF
		for e in musuh:
			var d: float = e.hit_dist(x.p)
			if d < dekat and cb._alive(e): dekat = d; ke = e.global_position
		if ke != Vector2.INF: x.v = (x.v as Vector2).rotated(clampf((x.v as Vector2).angle_to(ke - x.p), -9.0 * dt, 9.0 * dt))
	var asal: Vector2 = x.p
	x.p += x.v * dt
	if World.blocked(x.p, x.udara or x.j == "kecapi"):      # nada lolos di sela pohon dan tebing, tetapi tidak menembus tembok
		if World.obj[World.idx(x.p)] in World.TREES: Sfx.play("hit_wood", x.p, -5.0)
		x.t = 0.0
	for e in musuh:
		if x.t <= 0.0: break
		if x.kena.has(e) or not cb._alive(e) or e.hit_dist(Geometry2D.get_closest_point_to_segment(e.global_position, asal, x.p)) > x.r: continue
		x.kena[e] = true
		var dmg: float = x.dmg * (S.angka("busur", "dekat") if x.j == "busur" and (x.awal as Vector2).distance_to(e.global_position) < 48.0 else 1.0)
		kini = {"senjata": x.j, "langkah": x.langkah}
		_pukul(e, x.j, dmg, (x.v as Vector2).normalized() * (40.0 if x.j == "kecapi" else 60.0 + 70.0 * x.langkah), x.awal, x.j == "busur" and x.tutup)
		kini = {}
		if x.tutup:
			x.tutup = false      # sekali per lepasan
			_picu("tebas3", {"target": e, "at": e.global_position, "unsur": "phys", "daya": dmg, "senjata": x.j})
		if x.tembus <= 0: x.t = 0.0
		x.tembus -= 1
	var v := _vfx()
	if v == null: return
	if x.t <= 0.0: v.usai(x.fx, 0.08)
	elif x.j == "busur": v.pindah(x.fx, _tinggi(x.p), 2.0 + x.langkah, x.v.angle(), 8.0 + 10.0 * x.langkah, 4.0)
	else: v.pindah(x.fx, _tinggi(x.p), 9.0, x.v.angle())

func _gambar_tebas(j: String, dari: Vector2, arah: Vector2, jauh: float, langkah: int, tutup: bool) -> void:
	var v := _vfx()
	if v == null: return
	v.resep.tebas(dari, arah, jauh, 2 if tutup else langkah % 2, langkah % 2 == 1)
	var pusat := dari + World.naik(Vector2(0, -9))
	if j == "golok" and tutup: v.pancar(8, V.B.TETES, pusat + arah * jauh * 0.7, 6.0, P.DARAH, arah.angle(), 0.8, 120.0, 90.0, 0.6)
	if j == "belati": v.muat(L.ATAS, J.BUSUR, pusat, jauh, 0.16, P.UNGU, arah.angle() + (0.5 if langkah % 2 else -0.5), 1.0, 1.0 if langkah % 2 else -1.0)

func _draw() -> void:
	for x in terbang:
		if x.j != "busur": continue
		var u: Vector2 = World.layar(x.v).normalized()
		draw_set_transform_matrix(World.tegak(_tinggi(x.p)))
		draw_line(-u * 9.0, u * 3.0, Color("3a2438"), 3.0)
		draw_line(-u * 9.0, u * 2.0, Color("c79a62"), 1.0)
		draw_line(u * 2.0, u * 5.0, Color("e8f2f6"), 2.0)
		draw_line(-u * 9.0, -u * 6.0 + u.orthogonal() * 2.0, Color("d8604f"), 1.0)
		draw_line(-u * 9.0, -u * 6.0 - u.orthogonal() * 2.0, Color("d8604f"), 1.0)
	draw_set_transform_matrix(Transform2D.IDENTITY)
