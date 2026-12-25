extends Node2D
## Pelaksana 36 jurus aktif Dao Tree (angka: logic/jurus/aktif.gd). Anak Combat; tiap jurus satu fungsi _<id>.
## Irama semua jurus: ancang -> kena -> sisa. Jangkauan gambar = jangkauan kena. Perubahan dari pohon (GS.dao.bentuk) dipasang di _konteks dan pembantunya.
const Aktif := preload("res://logic/jurus/aktif.gd")
const V := preload("res://render/vfx/vfx.gd")
const J := V.J
const B := V.B
const L := V.L
const P := V.Pal
const JANGKAU := 230.0
const LAMA := {"terbakar": "burn", "beku": "freeze", "pusing": "stun", "basah": "wet"}      # nama status lama enemy_base.gd
const DETIK := {"terbakar": 3.0, "beku": 1.0, "pusing": 0.7, "basah": 5.0, "racun": 6.0, "luka": 5.0, "rapuh": 4.0, "lamban": 3.0, "takut": 2.0, "tanda": 6.0, "bungkam": 2.0}
## warna utama dan pendamping jurus senjata dan laku; jurus unsur memakai palet wujudnya di resep.gd
const RUPA := {"pedang": [P.QI, P.BAJA], "golok": [P.DARAH, P.EMAS], "tombak": [P.EMAS, P.AIR], "palu": [P.TANAH, P.EMAS], "kipas": [P.JIWA, P.BUNGA], "busur": [P.EMAS, P.BAJA],
	"belati": [P.UNGU, P.DAUN], "kecapi": [P.BUNGA, P.EMAS], "tubuh": [P.EMAS, P.TANAH3], "langkah": [P.BAJA, P.UNGU], "sukma": [P.ES3, P.QI], "ikatan": [P.EMAS, P.BUNGA]}
const CAHAYA := {"api": Color(1, 0.6, 0.25), "es": Color(0.6, 0.85, 1), "petir": Color(0.75, 0.65, 1), "angin": Color(0.6, 1, 0.8), "tanah": Color(1, 0.8, 0.45), "phys": Color(1, 0.9, 0.7)}

class Rapal:
	var id := ""
	var p := {}               # angka polanya, sudah termasuk luas
	var b := {}               # GS.dao.bentuk
	var el := "phys"
	var dmg := 1.0
	var g := 1                # wujud 1..5
	var own := "player"
	var dari := Vector2.ZERO
	var ke := Vector2.ZERO
	var dir := Vector2.RIGHT
	var pal := 0
	var pal2 := 0
	var luas := 1.0
	var tambah := 0.0         # detik tambahan
	var jumlah := 0
	var diam := false         # dari pemicu atau ulangan: pemain tidak ikut dipindah
	var s := {}               # asal pukulan untuk pohon

var cb: Node2D
var peluru: Array[Dictionary] = []    # {j, c, p, v, z, r, k, t, tembus, pantul, kena, fx, ..}
var zona: Array[Dictionary] = []      # {c, p, r, t, f} f(zona, dt) tiap langkah
var benda: Array[Dictionary] = []     # gambar yang tidak ada di VFX: {j, p, t, m, ..}
var tameng := {}                      # {c, sisa, serap, t, balik}
var _lari := {}                       # terjangan yang sedang membawa pemain
var _lama: Array[Dictionary] = []     # peluru jurus lama yang diubah pohon: {s, b, id}
var _ramp: Image
var _jam := 0.0

func _ready() -> void:
	name = "JurusAksi"
	add_to_group("jurus_aksi")
	cb = get_parent()
	z_as_relative = false
	z_index = 104      # di atas pencahayaan, sama dengan dao_aksi
	_ramp = Art.tex("vfx_ramp").get_image()
	if _ramp.is_compressed(): _ramp.decompress()
	Bus.player_died.connect(bersih)

func bersih() -> void:
	for x in peluru + zona + benda: _v_usai(x.get("fx", -1))
	peluru.clear(); zona.clear(); benda.clear(); tameng = {}; _lari = {}

# ---------------------------------------------------------------- pintu masuk
## daya = serangan pemakai (GS.atk()); pengali jurusnya dihitung di sini.
func rapal(id: String, dari: Vector2, ke: Vector2, daya: float, own: String) -> void:
	if not Aktif.AKTIF.has(id):
		push_warning("jurus aktif tidak dikenal: " + id)
		return
	var c := _konteks(id, dari, ke, daya, own)
	var v := _vfx()
	if v and not c.diam: _aura(v, c)
	call("_" + id, c)
	if float(c.b.get("ulang", 0.0)) > 0.0:
		cb.later(float(c.b.ulang), func() -> void:
			var d := _konteks(id, _aku(dari), ke, daya, own)
			if d.dir.dot(c.dir) < 0.3 and c.dir != Vector2.ZERO: d.ke = d.dari + c.dir * dari.distance_to(ke)      # pemain sudah melewati titiknya: arah tetap
			d.dir = c.dir
			d.diam = true
			call("_" + id, d))

func _dao() -> Object: return GS.get("dao")
func _n(k: String) -> float:
	var d := _dao()
	return d.n(k) if d else 0.0
func bentuk(id: String) -> Dictionary:
	var d := _dao()
	return d.bentuk(id) if d else {}

func _konteks(id: String, dari: Vector2, ke: Vector2, daya: float, own: String) -> Rapal:
	var a: Dictionary = Aktif.AKTIF[id]
	var c := Rapal.new()
	c.id = id
	c.b = bentuk(id)
	c.own = own
	c.dari = dari
	c.dir = dari.direction_to(ke) if dari.distance_to(ke) > 1.0 else Vector2.RIGHT
	c.ke = dari + (ke - dari).limit_length(JANGKAU)
	c.g = Aktif.wujud(id, GS)
	c.dmg = daya * Aktif.kali(id, GS)
	var cabang := Aktif.cabang(id)
	c.el = a.get("unsur", GS.root_element if cabang == "qi" else "phys")
	var ubah := str(c.b.get("ubah", ""))
	if ubah != "": c.el = ubah
	var v := _vfx()
	var warna: Array = RUPA.get(cabang, [])
	if v and (warna.is_empty() or ubah != ""): warna = [v.resep.pal(c.el, c.g), v.resep.pal(c.el, mini(c.g + 1, 5))]
	if not warna.is_empty():
		c.pal = warna[0]
		c.pal2 = warna[1]
	c.luas = 1.0 + float(c.b.get("luas", 0.0)) + _n(cabang + "_luas")
	c.tambah = float(c.b.get("lama", 0.0))
	c.jumlah = int(c.b.get("jumlah", 0))
	c.p = a.p.duplicate()
	for k: String in ["r", "lebar"]: if c.p.has(k): c.p[k] *= c.luas
	c.s = _sumber().duplicate()
	c.diam = c.s.has("tingkat")
	c.s.jurus = id
	return c

func _sumber() -> Dictionary: return cb.get("sumber") if cb.get("sumber") is Dictionary else {}
func _pl() -> Node2D: return get_tree().get_first_node_in_group("player") as Node2D
func _aku(ganti := Vector2.ZERO) -> Vector2: return _pl().global_position if _pl() else ganti
func _vfx() -> V: return get_tree().get_first_node_in_group("vfx") as V

# ---------------------------------------------------------------- pukulan
func _alive(e: Variant) -> bool: return cb._alive(e)
func _musuh(c: Rapal, p: Vector2, r: float) -> Array: return cb._targets(c.own).filter(func(e: Node) -> bool: return cb._dist(e, p) <= r)
func _di_garis(c: Rapal, a: Vector2, b: Vector2, lebar: float) -> Array:
	return cb._targets(c.own).filter(func(e: Node2D) -> bool: return cb._dist(e, Geometry2D.get_closest_point_to_segment(e.global_position, a, b)) <= lebar)
func _di_kipas(c: Rapal, p: Vector2, r: float, setengah: float) -> Array:
	return _musuh(c, p, r).filter(func(e: Node2D) -> bool: return e.global_position.distance_to(p) < 16.0 or absf(c.dir.angle_to(e.global_position - p)) <= setengah)
func _terdekat(c: Rapal, p: Vector2, r: float, kecuali := {}) -> Node2D:
	var out: Node2D
	for e in _musuh(c, p, r):
		if not kecuali.has(e) and (out == null or cb._dist(e, p) < cb._dist(out, p)): out = e
	return out

## Pukulan utama: memicu pohon, membawa status dari bentuk.
func _kena(c: Rapal, e: Node2D, kali: float, dorong := 0.0, dari := Vector2.INF) -> void:
	if dari == Vector2.INF: dari = c.dari
	var arah := dari.direction_to(e.global_position)
	cb._deal(e, c.dmg * kali, c.el, arah * dorong * (1.0 + float(c.b.get("dorong", 0.0)) - float(c.b.get("tarik", 0.0))), dari)
	if not _alive(e): return
	var st: Variant = c.b.get("status", [])
	for s: String in (st if st is Array else [st]): _status(e, s)

## Luka susulan (tik medan): kena angka pohon tanpa memicunya, dan tidak memusingkan terus-menerus.
func _sakit(c: Rapal, e: Node2D, kali: float) -> void:
	var d := c.dmg * kali * (1.5 if c.el == "petir" and cb.is_wet(e) else 1.0)
	var ak := _ak()
	if ak and e.is_in_group("enemies"): ak._kena(e, d, c.el, Vector2.ZERO, c.dari)
	else: cb._deal(e, d, "phys" if c.el == "petir" else c.el, Vector2.ZERO, c.dari)

func _ak() -> Node2D: return get_tree().get_first_node_in_group("dao_aksi")
func _status(e: Node2D, nama: String, detik := 0.0) -> void:
	if nama != "" and _alive(e): e.apply_status(LAMA.get(nama, nama), detik if detik > 0.0 else DETIK.get(nama, 2.0))

func _pukul_di(c: Rapal, p: Vector2, r: float, kali: float, dorong := 0.0, status := "", detik := 0.0) -> Array:
	var kena := _musuh(c, p, r)
	for e in kena:
		_kena(c, e, kali, dorong, p)
		if status != "": _status(e, status, detik)
	_serpih(c, p, kali)
	return kena

## bentuk "pecah": titik hantaman melempar serpihan yang mencari musuh lain.
func _serpih(c: Rapal, p: Vector2, kali: float) -> void:
	var n := int(c.b.get("pecah", 0))
	var kena := {}
	if n > 0: for e in _musuh(c, p, 18.0): kena[e] = true
	for i in n: _luncur(c, "serpih", p, Vector2.from_angle(c.dir.angle() + (i + 0.5) * TAU / n) * 190.0, kali * 0.2, {"t": 0.7, "r": 5.0, "kejar": 5.0, "kena": kena.duplicate()})

## Peluru lawan di sekitar titik: dipecahkan, atau dipulangkan ke arah pengirim.
func _tepis(c: Rapal, p: Vector2, r: float, balik := false) -> int:
	var n := 0
	for s in cb.shots:
		if s.own != "enemy" or s.dead or s.p.distance_to(p) > r: continue
		n += 1
		if not balik:
			cb._pop(s)
			continue
		var e := _terdekat(c, s.p, 320.0)
		s.own = "player"
		s.v = (s.p.direction_to(e.global_position) if e else -s.v.normalized()) * s.v.length() * 1.4
		s.dmg *= 1.5
		s.t = 0.0
		s.hit.clear()
		Sfx.play("parry", s.p)
	return n

# ---------------------------------------------------------------- alam
func _sim(fn: String, a: Array) -> Variant: return cb._sim(fn, a)
func _basah(p: Vector2) -> bool: return World.depth_at(p) > World.SHALLOW
func _alam(el: String, p: Vector2, r: float, dir := Vector2.RIGHT) -> void:
	match el:
		"api":
			_sim("ignite", [p, r if not _basah(p) else 4.0])
			if _basah(p): _uap(p)
		"es": _sim("freeze", [p, r, 10.0])
		"tanah": _sim("extinguish", [p, r])
		"angin":
			cb._gust(p, dir, r, 210.0)
			if World.burn[World.idx(p)] > 0.0: for k in 2: _sim("ignite", [p + dir * (r * 0.6 + 18.0 * (k + 1)), 13.0])
func _uap(p: Vector2) -> void:
	Sfx.play("steam", p, -6.0)
	var v := _vfx()
	if v: v.resep.asap(p, 16.0, P.ES, 3, 0.9)
## Petir merambat lewat genangan ke yang belum kena, termasuk pemain, seperti jurus petir lama.
func _hantar(c: Rapal, p: Vector2, kali: float, sudah: Array) -> void:
	var petak: Variant = _sim("conduct", [p])
	if not petak is Array or petak.is_empty(): return
	Sfx.play("bolt_water", p)
	for e in cb._targets("sky"):
		if e in sudah or cb.airborne(e) or not World.tile(e.global_position) in petak: continue
		cb._deal(e, cb.balik(c.dmg * kali) if e.is_in_group("player") else c.dmg * kali * 0.65, "petir", Vector2.ZERO, p)
		sudah.append(e)

## Titik terjauh yang bisa dicapai lurus. terbang = lolos di atas pohon dan tebing.
func _ujung(dari: Vector2, dir: Vector2, jauh: float, terbang := false) -> Vector2:
	var q := dari
	for k in int(jauh / 6.0):
		var n := q + dir * 6.0
		if World.blocked(n, terbang) or terbang and World.wall[World.idx(n)] > 0.0: break
		q = n
	return q

## bentuk "jejak": bekas unsur di jalur jurus.
func _jejak(c: Rapal, p: Vector2, r := 18.0) -> void:
	var el := str(c.b.get("jejak", ""))
	if el != "": jejak(el, p, r)
func jejak(el: String, p: Vector2, r := 18.0) -> void:
	_alam(el, p, r)
	var ak := _ak()
	if ak: ak.lakukan("medan", {"unsur": el, "r": r + 4.0, "lama": 2.5, "daya": 0.12}, {"at": p, "tingkat": 3})

# ---------------------------------------------------------------- gambar bantu
func _fx(lap: int, j: int, p: Vector2, r: float, sec: float, pal: int, ang := 0.0, p1 := 0.0, p2 := 0.0, tunda := 0.0) -> int:
	var v := _vfx()
	return v.muat(lap, j, p, r, sec, pal, ang, p1, p2, tunda) if v else -1
func _butir(n: int, k: int, p: Vector2, z: float, pal: int, dir := 0.0, lebar := PI, laju := 120.0, naik := 90.0, sec := 0.6, s := 1.0, g := 330.0) -> void:
	var v := _vfx()
	if v: v.pancar(n, k, p, z, pal, dir, lebar, laju, naik, sec, s, g)
func _v_usai(id: int, pudar := 0.12) -> void:
	var v := _vfx()
	if v and id >= 0: v.usai(id, pudar)
func _guncang(k: float, p := Vector2.INF, r := 0.0) -> void:
	var v := _vfx()
	if v == null: return
	v.guncang(k)
	if r > 0.0: v.kejut(p, r, 1.5 + k * 0.4)
func _redup(k: float, sec: float) -> void:
	var v := _vfx()
	if v: v.redup(k, sec)
func _sinar(c: Rapal, p: Vector2, r: float, sec := 0.4) -> void:
	var v := _vfx()
	if v: v.cahaya(p, r, CAHAYA.get(c.el, Color.WHITE), 1.1, sec)
func _atas(p: Vector2, z := 10.0) -> Vector2: return p + World.naik(Vector2(0, -z))
func _w(pal: int, i: int, a := 1.0) -> Color:
	var w := _ramp.get_pixel(clampi(i, 0, _ramp.get_width() - 1), clampi(pal, 0, _ramp.get_height() - 1))
	return Color(w, a)
func _taruh(j: String, p: Vector2, t: float, isi := {}) -> Dictionary:
	var x := {"j": j, "p": p, "t": t, "m": t, "fx": -1}
	x.merge(isi)
	benda.append(x)
	return x
func _asap(p: Vector2, r: float, pal: int, n := 4) -> void:
	var v := _vfx()
	if v: v.resep.asap(p, r, pal, n, 0.9)

## Qi terhisap ke telapak lalu menyala, sewarna jurusnya. Sekali per rapalan supaya warna ledakan ikut wujud.
func _aura(v: V, c: Rapal) -> void:
	if v.pl == null: return
	v.resep.lepas_at[c.el] = v.now
	var at: Vector2 = v.pl.global_position
	v.muat(L.ATAS, J.KUMPUL, v.resep.badan() + c.dir * 9.0, 18.0 + 2.0 * c.g, 0.14, c.pal, 0.0, 3.0 + c.g, 8.0 + 2.0 * c.g)
	v.muat(L.ATAS, J.AURA, at, 34.0 + 3.0 * c.g, 0.42, c.pal, 0.0, 9.0, 0.45 + 0.12 * c.g)
	if c.g >= 2: v.muat(L.TANDA, J.FORMASI, at, 14.0 + 6.0 * c.g, 0.3 + 0.1 * c.g, c.pal2, 0.0, 0.55, 1.0)

func _bekas(p: Vector2, r: float, el: String) -> void:
	if _basah(p): Bus.splash.emit(p, clampf(r / 45.0, 0.3, 1.2))
	else: _fx(L.TANAH, J.NODA, p, r, 5.0, P.HANGUS if el in ["api", "petir"] else P.ES if el == "es" else P.DEBU, 0.0, 1.0 if el == "es" else 3.0 if el == "angin" else 0.0)

# ================================================================ API
func _api_a(c: Rapal) -> void:
	var r: float = c.p.r
	var titik: Array[Vector2] = [cb._snap(c.ke, 26.0)]
	for i in c.jumlah: titik.append(titik[0] + Vector2.from_angle(i * 2.4 + c.dir.angle()) * r * 1.3)
	Sfx.play("spirit_charge", titik[0])
	_redup(0.25, c.p.tunda)
	for i in titik.size():
		var at := titik[i]
		var k := 1.0 if i == 0 else 0.45
		var rr := r if i == 0 else r * 0.65
		cb.later(i * 0.16, func() -> void:
			_fx(L.TANDA, J.FORMASI, at, rr, c.p.tunda + 0.2, c.pal, 0.0, 0.55, 1.0)
			_fx(L.TANDA, J.FORMASI, at, rr * 0.35, c.p.tunda + 0.2, P.EMAS, 0.0, 0.55, 1.0)
			_fx(L.ATAS, J.KUMPUL, at, rr * 1.2, c.p.tunda * 0.9, c.pal, 0.0, 4.0, 16.0)
			_fx(L.ATAS, J.SURYA, at, 17.0 if i == 0 else 11.0, c.p.tunda, P.EMAS, 0.0, 210.0)
			_sinar(c, at, 120.0, c.p.tunda)
			cb.later(c.p.tunda, func() -> void:
				Bus.explosion.emit(at, rr, "api")
				_fx(L.ATAS, J.TERATAI, at, rr * 0.95, 0.8, c.pal)
				_fx(L.LATAR, J.PILAR, at, 9.0, 0.45, P.EMAS)
				for x in mini(c.g, 3): _fx(L.ATAS, J.GELOMBANG, at, rr * (1.0 + 0.3 * x), 0.45, P.EMAS if x % 2 else c.pal, 0.0, 0.6, 6.0, 0.08 * x)
				_alam("api", at, rr * 0.7)
				_jejak(c, at, rr * 0.6)
				for e in _musuh(c, at, rr): _kena(c, e, k * (1.35 if cb._dist(e, at) < rr * 0.35 else 1.0), 170.0, at)
				_serpih(c, at, k)))

func _api_b(c: Rapal) -> void:
	_lidah(c, _atas(c.dari, 8.0), c.dari, int(c.p.n) + int(c.b.get("pantul", 0)) + c.jumlah, {})
## Satu lompatan api; tanpa musuh ia merayap lurus dan membakar rumput.
func _lidah(c: Rapal, _dari: Vector2, kaki: Vector2, n: int, kena: Dictionary) -> void:
	var e: Node2D = _terdekat(c, c.ke, 70.0) if kena.is_empty() else null
	if e == null or kaki.distance_to(e.global_position) > JANGKAU: e = _terdekat(c, kaki, c.p.jarak * c.luas, kena)
	var ke := e.global_position if e else kaki + c.dir.rotated(sin(n * 2.1) * 0.5) * 46.0
	if e == null and World.solid[World.idx(ke)]: return
	Sfx.play("fire", kaki, -4.0, 0.9 + 0.06 * kena.size())
	var a := kaki.direction_to(ke)
	var id := _fx(L.ATAS, J.KOMET, _atas(kaki, 9.0), 8.0, 0.3, c.pal, a.angle(), 30.0, 0.0)
	var langkah := 7
	for i in langkah + 1:
		cb.later(i * 0.016, func() -> void:
			var t := float(i) / langkah
			var q := kaki.lerp(ke, t)
			var tinggi := 9.0 + sin(t * PI) * 26.0
			var v := _vfx()
			if v: v.geser(id, _atas(q, tinggi))
			_butir(2, B.BARA, q, tinggi, c.pal, a.angle() + PI, 0.8, 40.0, 20.0, 0.9, 2.0, 0.0)
			if i % 3 == 1: _fx(L.ATAS, J.LEDAK, _atas(q, tinggi), 7.0, 0.35, c.pal))
	var isi := [e]
	cb.later(0.13, func() -> void:
		_v_usai(id, 0.05)
		Bus.explosion.emit(ke, 19.0 * c.luas, "api")
		_alam("api", ke, 13.0)
		_jejak(c, ke, 20.0)
		var x: Variant = isi[0]
		if is_instance_valid(x):
			kena[x] = true
			if _alive(x): _kena(c, x, 1.0, 60.0, kaki)
			_serpih(c, ke, 1.0)
		if n > 1: _lidah(c, ke, ke, n - 1, kena))

func _api_c(c: Rapal) -> void:
	Sfx.play("fire", c.dari, 0.0, 0.8)
	var at := _aku(c.dari)
	var t := float(c.p.lama) + c.tambah
	var fx := _fx(L.ATAS, J.AURA, at, 62.0, t, c.pal, 0.0, 16.0, 0.85)
	var fx2 := _fx(L.TANDA, J.FORMASI, at, 30.0, t, c.pal, 0.0, 0.55, 1.0)
	_fx(L.ATAS, J.TERATAI, at, 40.0, 0.7, c.pal)
	_pasang(c, t, func(x: Dictionary, dt: float) -> void:
		var q := _aku(c.dari)
		_geser([fx, fx2], q)
		if _basah(q):
			x.t -= dt
			if fmod(x.t, 0.4) < dt: _uap(q)
		elif fmod(x.t, 0.12) < dt: _butir(2, B.BARA, q, 14.0, c.pal, 0.0, PI, 26.0, 46.0, 1.1, 2.0, -20.0),
	func(x: Dictionary) -> void:
		var q := _aku(c.dari)
		_v_usai(fx); _v_usai(fx2)
		Bus.explosion.emit(q, float(c.p.r) * 0.75, "api")
		_fx(L.ATAS, J.TERATAI, q, c.p.r, 1.0, c.pal)
		_fx(L.ATAS, J.BURUNG, _atas(q, 34.0), 40.0, 0.8, c.pal, World.naik(Vector2.UP).angle())
		_fx(L.ATAS, J.GELOMBANG, q, c.p.r * 1.2, 0.45, P.EMAS, 0.0, 0.6, 7.0)
		if not _basah(q): _alam("api", q + c.dir * 30.0, 20.0)
		_pukul_di(c, q, c.p.r, 1.0, 150.0)
		_jejak(c, q, 30.0)
		_pulih(c.p.pulih)
		Sfx.play("heal", q, -6.0))

func _pulih(bagian: float) -> void:
	if GS.hp > 0.0: GS.hp = minf(GS.max_hp(), GS.hp + GS.max_hp() * bagian)
func _geser(id: Array, p: Vector2) -> void:
	var v := _vfx()
	if v: for x: int in id: if x >= 0: v.geser(x, p)

# ================================================================ ES
func _es_a(c: Rapal) -> void:
	Sfx.play("ice_cast", c.dari)
	var kena := {}
	for i in 1 + c.jumlah:
		var e := _terdekat(c, c.ke, 95.0 + 40.0 * i, kena)
		if e: kena[e] = true
		elif i > 0: break
		var at := e.global_position if e else c.ke
		var tinggi := 30.0 + (float(e.radius) * 1.6 if e else 0.0)
		var lama := float(c.p.lama) + c.tambah
		_fx(L.ATAS, J.KUMPUL, _atas(at, 14.0), 46.0, 0.22, c.pal, 0.0, 4.0, 14.0)
		var isi := [e]      # lewat larik: menangkap musuh yang sudah dihapus mencetak galat
		cb.later(0.2, func() -> void:
			var x: Variant = isi[0]
			var ada: bool = is_instance_valid(x) and _alive(x)
			if ada: at = x.global_position
			_alam("es", at, 26.0)
			Sfx.play("ice", at)
			var peti := _taruh("peti", at, lama, {"h": tinggi, "w": tinggi * 0.42, "pal": c.pal})
			_fx(L.TANAH, J.NODA, at, 34.0, lama + 2.0, P.ES, 0.0, 1.0)
			_fx(L.TANDA, J.FORMASI, at, 30.0, lama, c.pal, 0.0, 0.55, 1.0)
			_fx(L.ATAS, J.KRISTAL, at + Vector2(0, 3), 20.0, 0.5, c.pal, 0.0, 1.0)
			if ada:
				_kena(c, x, 0.3)
				_status(x, "beku", lama)
			cb.later(lama, func() -> void:
				peti.t = 0.0
				Sfx.play("ice", at, 2.0, 0.8)
				Bus.explosion.emit(at, 27.0, "es")
				_fx(L.ATAS, J.BINTANG, _atas(at, 14.0), 40.0, 0.28, c.pal, 0.0, 0.2, 14.0)
				_butir(18, B.SERPIH, at, 16.0, c.pal, 0.0, PI, 190.0, 150.0, 0.9, 3.0)
				_guncang(3.0, at, 80.0)
				for m in _musuh(c, at, c.p.r):
					if m == isi[0]: _kena(c, m, 0.7, 0.0, at)
					else:
						_kena(c, m, 0.4, 90.0, at)
						_status(m, "lamban")
				_serpih(c, at, 1.0)
				_jejak(c, at, 24.0)))

func _es_b(c: Rapal) -> void:
	Sfx.play("wind", c.ke, 0.0, 0.7)
	var r: float = c.p.r
	var t := float(c.p.lama) + c.tambah
	var tik := t / 0.5
	var at := c.ke
	_fx(L.TANAH, J.MEDAN, at, r, t, c.pal)
	_fx(L.TANDA, J.FORMASI, at, r, t, c.pal, 0.0, 0.62, 0.5)
	_fx(L.ATAS, J.TERATAI, at, 40.0, 1.0, c.pal)
	_fx(L.ATAS, J.GELOMBANG, at, r * 1.1, 0.6, c.pal, 0.0, 0.6, 7.0)
	var lama_di := {}
	_zona(c, at, r, t, func(z: Dictionary, dt: float) -> void:
		var ada := _musuh(c, at, r)
		for e in ada: cb._hambat(e, 0.7 if e.is_boss else 0.45)
		if fmod(z.t, 0.07) < dt:
			var q := at + Vector2.from_angle(randf() * TAU) * sqrt(randf()) * r
			_butir(2, B.KEDIP if randf() < 0.6 else B.SERPIH, q, randf_range(60, 95), c.pal, 0.0, PI, 20.0, -40.0, 1.6, 2.0, 0.0)
		z.tik -= dt
		if z.tik > 0.0: return
		z.tik = 0.5
		_alam("es", at, r * 0.92)
		if randf() < 0.6: _fx(L.BAWAH, J.KRISTAL, at + Vector2.from_angle(randf() * TAU) * r * randf() * 0.9, randf_range(11, 18), 0.9, c.pal)
		if int(z.t) % 2 == 0: _fx(L.ATAS, J.PUSAR, at, r * 0.9, 0.9, P.ES, 0.0, 0.5, 1.0)
		for e in ada:
			_sakit(c, e, (1.3 if World.rain > 0.25 else 1.0) / tik)
			lama_di[e] = lama_di.get(e, 0.0) + 0.5
			if lama_di[e] >= 2.0 and _alive(e):
				lama_di[e] = 0.0
				_status(e, "beku", 1.0)
				_fx(L.ATAS, J.KRISTAL, e.global_position + Vector2(0, 3), 20.0, 0.6, c.pal, 0.0, 1.0)
				for s: String in _statusnya(c): _status(e, s))

func _statusnya(c: Rapal) -> Array:
	var st: Variant = c.b.get("status", [])
	return st if st is Array else [st]

func _es_c(c: Rapal) -> void:
	Sfx.play("ice_cast", c.dari, 0.0, 1.2)
	var n := int(c.p.n) + c.jumlah
	var t := float(c.p.lama) + c.tambah
	var fx := _fx(L.TANDA, J.FORMASI, c.dari, 34.0, t, c.pal, 0.0, 0.55, 0.8)
	_fx(L.ATAS, J.GELOMBANG, c.dari, 44.0, 0.4, c.pal, 0.0, 0.6, 5.0)
	var cermin := _taruh("cermin", c.dari, t, {"n": n, "pal": c.pal})
	_pasang(c, t, func(_x: Dictionary, dt: float) -> void:
		var q := _aku(c.dari)
		cermin.p = q
		_geser([fx], q)
		if _tepis(c, q, 34.0, true) > 0: _fx(L.ATAS, J.BINTANG, _atas(q, 14.0), 26.0, 0.2, c.pal, 0.0, 0.2, 8.0)
		if fmod(_jam, 0.2) < dt: _butir(1, B.KEDIP, q, 20.0, c.pal, 0.0, PI, 40.0, 10.0, 0.7, 2.0, 0.0),
	func(_x: Dictionary) -> void:
		var q := _aku(c.dari)
		cermin.t = 0.0
		_v_usai(fx)
		Sfx.play("ice", q, 2.0)
		_fx(L.ATAS, J.BINTANG, _atas(q, 12.0), 38.0, 0.25, c.pal, 0.0, 0.2, 14.0)
		_butir(14, B.SERPIH, q, 14.0, c.pal, 0.0, PI, 150.0, 120.0, 0.8, 3.0)
		for i in n: _luncur(c, "serpih", q + Vector2.from_angle(_jam * 2.4 + i * TAU / n) * 26.0, Vector2.from_angle(_jam * 2.4 + i * TAU / n) * 210.0, 1.0 / n, {"t": 1.3, "r": 6.0, "kejar": 7.0, "tembus": 1}))

# ================================================================ PETIR
func _petir_a(c: Rapal) -> void:
	Sfx.play("bolt_charge", c.dari)
	var rantai: Array = []
	_ular(c, c.dari, int(c.p.n) + int(c.b.get("pantul", 0)) + c.jumlah, rantai)
	var t := float(c.p.ikat) + c.tambah
	var tik := t / 0.4
	cb.later(0.1 * (c.p.n + 1), func() -> void:
		if rantai.is_empty(): return
		_zona(c, c.ke, 0.0, t, func(z: Dictionary, dt: float) -> void:
			var ada := rantai.filter(func(e: Variant) -> bool: return is_instance_valid(e) and _alive(e))
			for e in ada: cb._hambat(e, 0.6 if e.is_boss else 0.25)
			z.tik -= dt
			if z.tik > 0.0 or ada.is_empty(): return
			z.tik = 0.4
			for i in ada.size():
				_sakit(c, ada[i], 0.6 / tik)
				_fx(L.ATAS, J.LILIT, ada[i].global_position, float(ada[i].radius) + 6.0, 0.42, c.pal)
				if i > 0: _busur_petir(c, ada[i - 1].global_position, ada[i].global_position, 1.1, 0.3)
			Sfx.play("bolt", ada[0].global_position, -14.0, 1.3)))
func _ular(c: Rapal, dari: Vector2, n: int, rantai: Array) -> void:
	var sudah := {}
	for e in rantai: sudah[e] = true
	var e := _terdekat(c, c.ke if rantai.is_empty() else dari, c.p.jarak * c.luas, sudah)
	if e and rantai.is_empty() and dari.distance_to(e.global_position) > JANGKAU: e = null
	if e == null:
		if rantai.is_empty(): _busur_petir(c, dari, c.ke, 2.0, 0.35)
		return
	var ke := e.global_position
	rantai.append(e)
	_busur_petir(c, dari, ke, 2.6, 0.45)
	Sfx.play("bolt", ke, -5.0)
	_sinar(c, ke, 90.0)
	_jejak(c, ke)
	_kena(c, e, 0.4, 0.0, dari)
	_hantar(c, ke, 0.4, [e])
	if n > 1: cb.later(0.1, _ular.bind(c, ke, n - 1, rantai))
func _busur_petir(c: Rapal, a: Vector2, b: Vector2, tebal: float, sec: float) -> void:
	var g := World.layar(a - b)
	_fx(L.ATAS, J.PETIR, _atas(b, 9.0), g.length(), sec, c.pal, World.naik(g).angle(), tebal, 2.0)
	_fx(L.ATAS, J.BINTANG, _atas(b, 9.0), 8.0 + 4.0 * tebal, 0.22, c.pal, 0.0, 0.3, 9.0)
	_butir(4, B.PIJAR, b, 8.0, c.pal, 0.0, PI, 120.0, 80.0, 0.4)

func _petir_b(c: Rapal) -> void:
	var at: Vector2 = cb._snap(c.ke, 26.0)
	var r: float = c.p.r
	Sfx.play("trib_charge" if c.g >= 4 else "bolt_charge", at, 0.0, 0.8)
	_redup(0.45, c.p.tunda + 0.1)
	_fx(L.TANDA, J.FORMASI, at, r, c.p.tunda + 0.4, c.pal, 0.0, 0.55, 1.0)
	_fx(L.TANDA, J.FORMASI, at, r * 0.5, c.p.tunda + 0.4, P.EMAS, 0.0, 0.55, 1.0, 0.25)
	_fx(L.LATAR, J.PUSAR, _atas(at, 118.0), 70.0, c.p.tunda + 0.35, c.pal, 0.0, 0.42, 1.0)
	_fx(L.ATAS, J.KUMPUL, _atas(at, 118.0), 80.0, c.p.tunda, P.EMAS, 0.0, 8.0, 20.0)
	for i in 3: cb.later(0.2 + 0.22 * i, func() -> void: _busur_petir(c, at + Vector2.from_angle(i * 2.1) * r, at + Vector2.from_angle(i * 2.1 + 2.0) * r, 0.7, 0.2))
	cb.later(c.p.tunda, func() -> void:
		var ada := _musuh(c, at, r)
		cb._own_bolt = true
		Bus.lightning.emit(at, 1.0)
		cb._own_bolt = false
		_fx(L.ATAS, J.PETIR, at, 300.0, 0.6, c.pal, World.naik(Vector2.UP).angle(), 8.0, 11.0)
		_fx(L.LATAR, J.PILAR, at, 20.0, 0.7, c.pal)
		_fx(L.ATAS, J.BINTANG, at, 58.0, 0.35, P.EMAS, 0.0, 0.5, 18.0)
		for i in 3: _fx(L.ATAS, J.GELOMBANG, at, r * (1.0 + 0.35 * i), 0.5, P.EMAS if i == 1 else c.pal, 0.0, 0.6, 8.0 - i, 0.07 * i)
		_fx(L.TANAH, J.RETAK, at, r * 1.2, 6.0, c.pal, 0.0, 14.0, 1.0)
		_guncang(8.0, at, r * 2.4)
		var v := _vfx()
		if v: v.henti(0.07)
		for e in ada:
			_kena(c, e, 1.0, 130.0, at)
			_status(e, "pusing", 1.2)
		_hantar(c, at, 1.0, ada.duplicate())
		_serpih(c, at, 1.0)
		_jejak(c, at, r * 0.5)
		for i in c.jumlah + (1 if c.g >= 3 else 0):
			cb.later(0.18 * (i + 1), func() -> void:
				var e := _terdekat(c, at + Vector2.from_angle(i * 2.4) * r, 110.0)
				cb.strike(e.global_position if e else at + Vector2.from_angle(i * 2.4) * r, 26.0, c.dmg * 0.2, c.own, 0.5)))

func _petir_c(c: Rapal) -> void:
	Sfx.play("dash", c.dari, 0.0, 1.3)
	Sfx.play("bolt", c.dari, -4.0)
	var ke := _ujung(c.dari, c.dir, c.p.jauh, _terbang())
	_loncat_ke(c, ke)
	_busur_petir(c, c.dari, ke, 4.0, 0.4)
	for i in 3: _busur_petir(c, c.dari.lerp(ke, i / 3.0), c.dari.lerp(ke, (i + 1) / 3.0) + c.dir.orthogonal() * (8.0 if i % 2 else -8.0), 1.2, 0.3)
	_fx(L.TANAH, J.RETAK, ke, 24.0, 3.0, c.pal, 0.0, 9.0, 1.0)
	var lewat := _di_garis(c, c.dari, ke, c.p.lebar)
	for e in lewat: _kena(c, e, 0.3, 0.0, c.dari)
	for k in 4: _jejak(c, c.dari.lerp(ke, (k + 0.5) / 4.0), 20.0)
	cb.later(0.3, func() -> void:      # gunturnya baru menyusul
		var sudah: Array = []
		for k in 4:
			var q := c.dari.lerp(ke, (k + 0.5) / 4.0)
			cb.later(k * 0.05, func() -> void:
				cb._own_bolt = true
				Bus.lightning.emit(q, 0.4)
				cb._own_bolt = false
				for e in _musuh(c, q, maxf(c.p.lebar, c.dari.distance_to(ke) / 8.0 + 6.0)):
					if e in sudah: continue
					sudah.append(e)
					_kena(c, e, 0.7, 90.0, q)
				_hantar(c, q, 0.7, sudah)))

func _terbang() -> bool: return _pl() != null and _pl().get("flying") == true
## Berpindah sekejap; ulangan dan pemicu pohon hanya menjalankan pukulannya.
func _loncat_ke(c: Rapal, ke: Vector2) -> void:
	var pl := _pl()
	if c.diam or pl == null or c.own != "player": return
	_bayang()
	pl.position = ke
	pl.vel = c.dir * 60.0
	pl._inv = maxf(pl._inv, 0.35)
	pl.facing = c.dir
	_asap(c.dari, 12.0, P.ASAP, 3)
func _bayang() -> void:
	var v := _vfx()
	if v and v.pl: v.resep.bayang()

# ================================================================ ANGIN
func _angin_a(c: Rapal) -> void:
	Sfx.play("swing_3", c.dari, 0.0, 0.8)
	Sfx.play("wind", c.dari)
	var ujung := _ujung(c.dari, c.dir, c.p.jauh, true)
	var jauh := c.dari.distance_to(ujung)
	var w: float = c.p.lebar
	_fx(L.ATAS, J.BUSUR, _atas(c.dari, 10.0), 34.0, 0.24, c.pal, c.dir.angle(), 2.0, 1.0)
	_fx(L.ATAS, J.SAYAT, _atas((c.dari + ujung) * 0.5, 10.0), World.layar(ujung - c.dari).length() * 0.5, 0.6, c.pal, c.dir.angle(), w * 0.55)
	for i in 1 + c.jumlah + (2 if c.g >= 3 else 0):
		var geser := c.dir.orthogonal() * (0.0 if i == 0 else (12.0 if i % 2 else -12.0) * ceilf(i / 2.0))
		_luncur(c, "sabit", c.dari + geser, c.dir * (760.0 - 40.0 * i), 0.0, {"t": jauh / 760.0, "r": 0.0, "besar": w * (1.15 if i == 0 else 0.7)})
	cb.later(0.1, func() -> void:
		_guncang(2.4)
		for e in _di_garis(c, c.dari, ujung, w):
			_kena(c, e, 1.0, 150.0, c.dari)
			_fx(L.ATAS, J.SAYAT, _atas(e.global_position, 10.0), 26.0, 0.3, c.pal, c.dir.angle() + 0.5, 6.0)
			Bus.explosion.emit(e.global_position, 12.0, "angin")
		for s in cb.shots: if s.own == "enemy" and not s.dead and s.p.distance_to(Geometry2D.get_closest_point_to_segment(s.p, c.dari, ujung)) < w + 5.0: cb._pop(s)
		for k in int(jauh / 40.0):
			var q := c.dari + c.dir * (20.0 + k * 40.0)
			_alam("angin", q, 24.0, c.dir)
			_jejak(c, q, 18.0)
			_butir(3, B.KELOPAK, q, 5.0, P.DAUN, c.dir.angle() + (1.2 if k % 2 else -1.2), 0.5, 120.0, 80.0, 0.9, 2.0, 140.0)
			if k % 2 == 0 and not _basah(q): _fx(L.TANAH, J.NODA, q, 24.0, 2.5, P.BAJA, c.dir.angle(), 3.0))

func _angin_b(c: Rapal) -> void:
	Sfx.play("wind", c.dari, 2.0, 0.7)
	var r: float = c.p.r
	var t := float(c.p.lama) + c.tambah
	var jauh := clampf(c.dari.distance_to(c.ke), 60.0, 170.0)
	for i in 1 + c.jumlah:
		var dir := c.dir.rotated((i + 1) / 2 * 0.6 * (1.0 if i % 2 else -1.0))
		var at := c.dari + dir * 34.0
		var fx := _fx(L.ATAS, J.TOPAN, at, 74.0 + r * 0.6, t, c.pal, 0.0, r * 0.75)
		var fx2 := _fx(L.TANDA, J.FORMASI, at, r, t, c.pal, 0.0, 0.62, 0.6)
		_zona(c, at, r, t, func(z: Dictionary, dt: float) -> void:
			var q: Vector2 = z.p + dir * float(c.p.laju) * dt
			var k := World.idx(q)
			if q.distance_to(c.dari) < jauh and not World.solid[k] and World.cliff[k] == 0 and World.wall[k] <= 0.0: z.p = q      # sampai atau tertahan: berputar di tempat
			_geser([fx, fx2], z.p)
			for e in _musuh(c, z.p, r * 1.5):
				if e.global_position.distance_to(z.p) > 7.0: e.vel = e.vel.move_toward(e.global_position.direction_to(z.p) * 115.0 / maxf(1.0, float(e.d.mass) * 0.5), 900.0 * dt)
			_tepis(c, z.p, r * 0.8)
			if fmod(z.t, 0.09) < dt: _butir(2, B.TETES if _basah(z.p) else B.KELOPAK, z.p, 6.0, P.AIR if _basah(z.p) else P.DAUN, 0.0, PI, 130.0, 110.0, 0.9, 2.0, 60.0)
			z.tik -= dt
			if z.tik > 0.0: return
			z.tik = 0.3
			_fx(L.BAWAH, J.PUSAR, z.p, r, 0.5, P.DEBU, 0.0, 0.55, 1.0)
			if _basah(z.p): Bus.splash.emit(z.p, 0.6)
			_alam("angin", z.p, r * 0.7, dir)
			if z.p.distance_to(z.get("jejak", Vector2.INF)) > 20.0:
				z.jejak = z.p
				_jejak(c, z.p, 20.0)
			for e in _musuh(c, z.p, r):
				_kena(c, e, 0.3 / t, 0.0, z.p)
				if _basah(z.p): _status(e, "basah"))

func _angin_c(c: Rapal) -> void:
	Sfx.play("dash", c.dari, 0.0, 1.2)
	Sfx.play("wind", c.dari, -4.0, 1.3)
	_terjang(c, c.p.jauh, c.p.laju, func(e: Node2D) -> void:
		_kena(c, e, 0.5, 40.0, c.dari)
		Sfx.play("slash", e.global_position)
		_fx(L.ATAS, J.BUSUR, _atas(e.global_position, 9.0), 30.0, 0.22, c.pal, c.dir.angle() + 0.6, 1.0, 1.0)
		var isi := [e]
		cb.later(0.24, func() -> void:
			var x: Variant = isi[0]
			if not is_instance_valid(x) or not _alive(x): return
			_kena(c, x, 0.5, 90.0, c.dari)
			Bus.explosion.emit(x.global_position, 14.0, "angin")
			_fx(L.ATAS, J.SAYAT, _atas(x.global_position, 9.0), 30.0, 0.3, c.pal, c.dir.angle() - 0.7, 7.0)
			_fx(L.ATAS, J.SAYAT, _atas(x.global_position, 9.0), 30.0, 0.3, c.pal2, c.dir.angle() + 0.7, 7.0)),
	func(q: Vector2) -> void:
		_alam("angin", q, 20.0, c.dir)
		_butir(3, B.KELOPAK, q, 8.0, P.DAUN, c.dir.angle() + PI, 0.9, 80.0, 50.0, 0.8, 2.0, 60.0),
	func(q: Vector2) -> void:
		_fx(L.ATAS, J.PUSAR, _atas(q, 8.0), 34.0, 0.4, c.pal, 0.0, 0.6, 1.0))
	var fx := _fx(L.ATAS, J.BURUNG, _atas(c.dari, 14.0), 30.0, 0.45, c.pal, c.dir.angle())
	if not c.diam and not _lari.is_empty(): _lari["fx"] = fx

## Terjangan: membawa pemain lurus sampai ujung, kebal, tiap musuh kena sekali. c.diam = hanya bayangannya yang lewat.
func _terjang(c: Rapal, jauh: float, laju: float, kena: Callable, lewat: Callable, usai := Callable()) -> void:
	var ujung := _ujung(c.dari, c.dir, jauh, _terbang())
	var x := {"c": c, "p": c.dari, "ke": ujung, "laju": laju, "kena": {}, "f": kena, "lewat": lewat, "usai": usai, "fx": -1, "titik": Vector2.INF}
	if not c.diam and c.own == "player" and _pl(): _lari = x
	else: _zona(c, c.dari, 0.0, maxf(0.05, c.dari.distance_to(ujung) / laju), func(_z: Dictionary, dt: float) -> void: _maju(x, dt))
## true = sampai.
func _maju(x: Dictionary, dt: float) -> bool:
	var c: Rapal = x.c
	var asal: Vector2 = x.p
	x.p = asal.move_toward(x.ke, float(x.laju) * dt)
	for e in _di_garis(c, asal, x.p, c.p.r):
		if x.kena.has(e): continue
		x.kena[e] = true
		x.f.call(e)
	if x.titik.distance_to(x.p) > 14.0:
		x.titik = x.p
		x.lewat.call(x.p)
		_jejak(c, x.p, 16.0)
	var v := _vfx()
	if v and x.fx >= 0: v.geser(x.fx, _atas(x.p, 14.0))
	if x.p.distance_to(x.ke) > 0.5: return false
	if x.usai.is_valid():
		x.usai.call(x.p)
		x.usai = Callable()
	return true

# ================================================================ TANAH
func _tanah_a(c: Rapal) -> void:
	Sfx.play("quake", c.dari)
	var t := float(c.p.lama) + c.tambah
	var fx := _fx(L.TANDA, J.FORMASI, c.dari, 32.0, t, c.pal, 0.0, 0.55, 1.0)
	_fx(L.TANAH, J.RETAK, c.dari, 30.0, 3.0, c.pal, 0.0, 8.0)
	_butir(14, B.KEPING, c.dari, 2.0, P.DEBU, 0.0, PI, 70.0, 150.0, 1.1, 3.0)
	var kulit := _taruh("tempurung", c.dari, t, {"pal": c.pal})
	_pasang(c, t, func(_x: Dictionary, _dt: float) -> void:
		var pl := _pl()
		if pl == null: return
		kulit.p = pl.global_position
		kulit.sisa = tameng.sisa / tameng.maks
		_geser([fx], kulit.p)
		if pl._dash_t <= 0.0 and _lari.is_empty(): pl.vel = (pl.vel as Vector2).limit_length(72.0),      # berat
	func(x: Dictionary) -> void:
		var q := _aku(c.dari)
		kulit.t = 0.0
		_v_usai(fx)
		Bus.explosion.emit(q, c.p.r, "tanah")
		_fx(L.ATAS, J.GELOMBANG, q, c.p.r * 1.25, 0.5, P.EMAS, 0.0, 0.6, 7.0, 0.05)
		_butir(20, B.KEPING, q, 14.0, P.DEBU, 0.0, PI, 190.0, 160.0, 1.3, 4.0)
		_alam("tanah", q, c.p.r)
		_jejak(c, q, 30.0)
		_pukul_di(c, q, c.p.r, 1.0, 240.0, "pusing", 0.8))

func _tanah_b(c: Rapal) -> void:
	Sfx.play("quake", c.dari)
	var w: float = c.p.lebar
	for jalur in 1 + c.jumlah:
		var dir := c.dir.rotated((jalur + 1) / 2 * 0.35 * (1.0 if jalur % 2 else -1.0))
		var ujung := _ujung(c.dari, dir, c.p.jauh)
		var n := maxi(1, int(c.dari.distance_to(ujung) / 17.0))
		var kena := {}
		for k in n:
			cb.later(0.05 + k * 0.035, func() -> void:
				var q := c.dari + dir * (16.0 + k * 17.0) + dir.orthogonal() * (4.0 if k % 2 else -4.0)
				var besar := 13.0 + 8.0 * k / n
				_fx(L.TANAH, J.RETAK, q, besar + 12.0, 3.5, c.pal, 0.0, 6.0)
				_fx(L.ATAS, J.GUNUNG, q, besar, 0.75, c.pal2 if k % 3 == 0 else P.TANAH, 0.0, -besar * 1.7, 0.12)
				_butir(3, B.KEPING, q, 3.0, P.DEBU, dir.angle(), 0.9, 70.0, 170.0, 1.0, 3.0)
				if k % 3 == 0:
					_fx(L.ATAS, J.AURA, q, 30.0, 0.35, c.pal, 0.0, 8.0, 0.9)
					_guncang(1.6 + k * 0.15)
				if _basah(q): Bus.splash.emit(q, 0.7)
				_alam("tanah", q, 15.0)
				_jejak(c, q, 16.0)
				for e in _musuh(c, q, w):
					if kena.has(e): continue
					kena[e] = true
					_kena(c, e, 1.0, 90.0, c.dari)
					_status(e, "pusing", 0.8))
		cb.later(0.08 + n * 0.035, func() -> void:
			_dinding(ujung, dir.orthogonal(), 20.0 * c.luas, 4.0 + c.tambah)
			_serpih(c, ujung, 1.0))
func _dinding(p: Vector2, sisi: Vector2, setengah: float, sec: float) -> void:
	var sudah := {World.tile(_aku()): true}
	for n in World.npcs: sudah[World.tile(n.pos)] = true
	for k in range(-int(setengah), int(setengah) + 1, 8):
		var t := World.tile(p + sisi * k)
		if sudah.has(t): continue
		sudah[t] = true
		if _sim("raise_wall", [t, sec]) == true: Bus.explosion.emit(World.center(t), 9.0, "tanah")
	cb.later(sec, func() -> void: Sfx.play("wall_crumble", p, -3.0))

func _tanah_c(c: Rapal) -> void:
	Sfx.play("golem_raise", c.dari)
	for i in int(c.p.n) + c.jumlah:
		var at := c.dari + c.dir.rotated((i + 1) / 2 * 0.9 * (1.0 if i % 2 else -1.0)) * 36.0
		if World.blocked(at): at = c.dari
		cb.later(0.12 * i, func() -> void:
			_fx(L.TANDA, J.FORMASI, at, 26.0, 0.9, c.pal, 0.0, 0.55, 1.0)
			_fx(L.TANAH, J.RETAK, at, 28.0, 4.0, c.pal, 0.0, 8.0)
			_fx(L.ATAS, J.PILAR, at, 7.0, 0.5, c.pal)
			_butir(12, B.KEPING, at, 2.0, P.DEBU, 0.0, PI, 60.0, 180.0, 1.1, 3.0)
			_asap(at, 18.0, P.DEBU)
			var t := float(c.p.lama) + c.tambah
			var pukul := int(t / 1.6)
			var r := _roh("boneka", at, t, c.dmg * 0.35 / pukul)      # pukulannya sendiri, ditambah hantaman bumi di bawah
			if r == null: return
			var isi := [r]      # lewat larik: menangkap roh yang sudah pulang mencetak galat
			_zona(c, at, c.p.r, t, func(z: Dictionary, dt: float) -> void:
				if not is_instance_valid(isi[0]):
					z.t = 0.0
					return
				z.p = isi[0].position
				for e in _musuh(c, z.p, 85.0):      # memancing: yang bukan bos berbelok kepadanya
					if not e.is_boss and e.state != 4 and e.global_position.distance_to(z.p) > 20.0: e.vel = e.vel.move_toward(e.global_position.direction_to(z.p) * float(e.d.spd) * 0.8, 700.0 * dt)
				z.tik -= dt
				if z.tik > 0.0 or _musuh(c, z.p, c.p.r).is_empty(): return
				z.tik = 1.6
				isi[0]._pukul = 0.22
				Sfx.play("golem_slam", z.p, -6.0)
				_fx(L.ATAS, J.GELOMBANG, z.p, c.p.r, 0.35, c.pal, 0.0, 0.6, 6.0)
				_fx(L.TANAH, J.RETAK, z.p, c.p.r * 0.9, 2.0, P.TANAH, 0.0, 8.0)
				_butir(8, B.KEPING, z.p, 3.0, P.DEBU, 0.0, PI, 100.0, 130.0, 0.9, 2.0)
				_guncang(1.6)
				_alam("tanah", z.p, c.p.r * 0.6)
				_pukul_di(c, z.p, c.p.r, 0.7 / pukul, 60.0)))

## Panggilan memakai roh milik dao_aksi supaya batas jumlah dan perilakunya satu. kali = daya tiap pukulan.
func _roh(jenis: String, at: Vector2, lama: float, dmg: float) -> Node2D:
	var ak := _ak()
	if ak == null or not ak._siap(): return null
	ak._panggil(jenis, lama, dmg)
	var r: Node2D = ak._roh[-1]
	if not World.blocked(at): r.position = at
	return r

# ================================================================ PEDANG
func _pedang_a(c: Rapal) -> void:
	Sfx.play("agung_pedang" if c.g >= 5 else "bolt_charge", c.dari, -6.0, 1.4)
	var n := int(c.p.n) + c.jumlah
	_fx(L.TANDA, J.FORMASI, c.dari, 34.0, 0.9, c.pal, 0.0, 0.55, 1.0)
	for i in n:
		var a := lerpf(-1.25, 1.25, (i + 0.5) / n)
		_luncur(c, "pedang", c.dari, Vector2.ZERO, 0.5 / int(c.p.n), {"t": 3.2, "r": 8.0, "z": 16.0, "tunggu": 0.3 + 0.07 * i, "geser": -c.dir.rotated(a) * 22.0, "naik": 26.0 * cos(a), "kejar": 11.0, "tembus": 1 + int(c.b.get("tembus", 0)), "balik": true, "laju": 330.0})

func _pedang_b(c: Rapal) -> void:
	for i in int(c.p.n) + c.jumlah:
		cb.later(i * 0.17, func() -> void:
			var q := c.dari if c.diam else _aku(c.dari)
			Sfx.play("swing_%d" % (i % 3 + 1), q)
			var k := minf(0.7 + 0.45 * i, 1.8)
			_fx(L.ATAS, J.BUSUR, _atas(q, 9.0), 26.0 + 7.0 * i, 0.22, c.pal, c.dir.angle(), 2.0 if i == 2 else float(i % 2), 1.0 if i % 2 else -1.0)
			_luncur(c, "sabit", q + c.dir * 8.0, c.dir * (270.0 - 15.0 * i), [0.23, 0.32, 0.45][mini(i, 2)], {"t": 0.95, "r": 15.0 * k * c.luas, "besar": 15.0 * k * c.luas, "tumbuh": 0.5, "tembus": 99, "tepis": true}))

# ================================================================ GOLOK
func _golok_a(c: Rapal) -> void:
	for i in 3 + c.jumlah:
		cb.later(0.02 + i * 0.17, func() -> void:
			var q := c.dari if c.diam else _aku(c.dari)
			var pl := _pl()
			if pl and not c.diam and pl._dash_t <= 0.0: pl.vel += c.dir * 95.0
			var j := mini(i, 2)
			var r: float = c.p.r * [0.62, 0.8, 1.0][j]
			var akhir := i == 2 + c.jumlah
			Sfx.play("swing_3", q, 1.0, 0.95 - 0.1 * j)
			for x in 2: _fx(L.ATAS, J.BUSUR, _atas(q, 9.0), r + 4.0 - 13.0 * x, 0.26 + 0.03 * j, c.pal if x == 0 else c.pal2, c.dir.angle(), 2.0 if akhir else 1.0, 1.0 if i % 2 else -1.0, 0.02 * x)
			_butir(8 + 5 * j, B.TETES, q + c.dir * r * 0.6, 8.0, P.DARAH, c.dir.angle(), c.p.sudut * 0.7, 150.0, 90.0, 0.7, 2.0)
			var ada := _di_kipas(c, q, r, c.p.sudut * [0.7, 0.85, 1.0][j])
			for e in ada:
				_kena(c, e, [0.24, 0.31, 0.45][j], 70.0 if not akhir else 190.0, q)
				if akhir: _status(e, "luka", 5.0)
				_fx(L.ATAS, J.BINTANG, _atas(e.global_position, 9.0), 16.0 + 4.0 * j, 0.2, c.pal, c.dir.angle(), 0.8, 9.0)
			if not ada.is_empty(): Sfx.play("hit_heavy", q)
			_tepis(c, q + c.dir * r * 0.5, r * 0.55)
			_jejak(c, q + c.dir * r * 0.6, 18.0)
			if akhir:
				_fx(L.ATAS, J.SAYAT, _atas(q + c.dir * r * 0.7, 6.0), r * 0.8, 0.45, c.pal, c.dir.orthogonal().angle(), 8.0)
				_fx(L.TANAH, J.RETAK, q + c.dir * r * 0.7, 30.0, 3.0, c.pal, 0.0, 7.0)
				_guncang(3.5, q + c.dir * r * 0.6, 70.0)
				_serpih(c, q + c.dir * r * 0.6, 0.45))

func _golok_b(c: Rapal) -> void:
	_lompat(c, 0.36, func(at: Vector2) -> void:
		Sfx.play("hit_heavy", at)
		Sfx.play("roar", at, -6.0, 1.25)
		_fx(L.ATAS, J.SAYAT, _atas(at, 20.0), 52.0, 0.5, c.pal, World.naik(Vector2(0.18, 1)).angle(), 13.0)
		_fx(L.ATAS, J.BUSUR, _atas(at, 10.0), c.p.r + 4.0, 0.3, c.pal, c.dir.angle(), 0.0, 1.0)
		for i in 3: _fx(L.TANAH, J.RETAK, at + c.dir.rotated((i - 1) * 0.5) * 16.0, c.p.r * 0.7, 3.5, c.pal, 0.0, 5.0)      # bekas cakar
		_fx(L.ATAS, J.GELOMBANG, at, c.p.r * 1.1, 0.35, c.pal2, 0.0, 0.6, 6.0)
		_butir(14, B.TETES, at, 5.0, P.DARAH, 0.0, PI, 160.0, 130.0, 0.7, 2.0)
		_asap(at, 26.0, P.DEBU)
		_guncang(5.0, at, 90.0)
		_jejak(c, at, 24.0)
		var tumbang := false
		for e in _musuh(c, at, c.p.r):
			_kena(c, e, 1.6 if e.hp < e.max_hp * 0.3 else 1.0, 120.0, at)
			tumbang = tumbang or not _alive(e)
		_serpih(c, at, 1.0)
		var pl := _pl()
		if tumbang and pl and pl.cooldowns.has(c.id):
			pl.cooldowns[c.id] = maxf(0.01, float(pl.cooldowns[c.id]) - float(Aktif.AKTIF[c.id].cd) * 0.5)
			_fx(L.ATAS, J.KUMPUL, _atas(at, 12.0), 34.0, 0.35, c.pal, 0.0, 4.0, 12.0))

## Melompat melengkung ke titik bidik lalu f(titik) saat mendarat.
func _lompat(c: Rapal, sec: float, f: Callable) -> void:
	Sfx.play("dash", c.dari, 0.0, 0.8)
	var at := _ujung(c.dari, c.dir, minf(c.p.jauh, c.dari.distance_to(c.ke)), _terbang())
	var naik: float = c.p.lompat
	_fx(L.TANDA, J.TANDA, at, c.p.r, sec, c.pal, 0.0, 0.0, 2.0)
	_asap(c.dari, 14.0, P.DEBU)
	var pl := _pl()
	if not c.diam and pl and c.own == "player": pl._inv = maxf(pl._inv, sec + 0.12)
	_zona(c, c.dari, 0.0, sec, func(z: Dictionary, dt: float) -> void:
		var orang := _pl()
		var t := clampf(1.0 - z.t / sec, 0.0, 1.0)
		if not c.diam and orang and not orang.dead:
			orang.position = c.dari.lerp(at, t)
			orang.vel = Vector2.ZERO
			if not orang.flying: orang.z = sin(t * PI) * naik
			if fmod(z.t, 0.05) < dt: _bayang()
		if z.t > dt or z.has("usai"): return
		z.usai = true
		if orang and not c.diam and not orang.flying: orang.z = 0.0
		f.call(at))

# ================================================================ TOMBAK
func _tombak_a(c: Rapal) -> void:
	Sfx.play("dash", c.dari, 0.0, 0.8)
	Sfx.play("wind", c.dari, 0.0, 0.8)
	var seret: Array = []
	var ujung_tombak := _taruh("tombak", c.dari, 1.0, {"dir": c.dir, "pal": c.pal, "pal2": c.pal2})
	_fx(L.ATAS, J.GARIS, _atas(c.dari + c.dir * float(c.p.jauh) * 0.5, 9.0), c.p.jauh * 0.6, 0.5, c.pal, c.dir.angle(), 15.0)
	_terjang(c, c.p.jauh, c.p.laju, func(e: Node2D) -> void:
		_kena(c, e, 0.55, 30.0, c.dari)
		Sfx.play("hit_heavy", e.global_position)
		_fx(L.ATAS, J.BINTANG, _atas(e.global_position, 9.0), 24.0, 0.22, c.pal, c.dir.angle(), 0.9, 10.0)
		seret.append(e),
	func(q: Vector2) -> void:
		ujung_tombak.p = q
		for e: Variant in seret:
			if is_instance_valid(e) and _alive(e) and not e.is_boss and float(e.d.mass) < 5.0: e.vel = c.dir * float(c.p.laju) * 0.95
		if _basah(q):      # laut tersibak
			_sim("add_water", [q, 20.0, -0.7])
			for s: int in [-1, 1]: _fx(L.ATAS, J.MAHKOTA, q + c.dir.orthogonal() * s * 20.0, 22.0, 0.55, P.AIR, 0.0, 1.6)
		else:
			_asap(q, 10.0, P.DEBU, 2)
			_fx(L.TANAH, J.RETAK, q, 13.0, 1.6, c.pal, 0.0, 5.0)
		_butir(3, B.PIJAR, q, 10.0, c.pal, c.dir.angle() + PI, 0.6, 130.0, 40.0, 0.4),
	func(q: Vector2) -> void:
		ujung_tombak.t = 0.14
		_fx(L.ATAS, J.NAGA, q + c.dir * 14.0, 120.0, 0.8, c.pal)
		_fx(L.ATAS, J.GELOMBANG, q + c.dir * 12.0, 46.0, 0.35, c.pal, 0.0, 0.6, 6.0)
		_guncang(3.5, q, 80.0)
		for e: Variant in seret:
			if not is_instance_valid(e) or not _alive(e): continue
			_kena(c, e, 0.45, 260.0, q - c.dir * 20.0)
		_serpih(c, q, 0.45))

func _tombak_b(c: Rapal) -> void:
	Sfx.play("agung_pedang", c.ke, -8.0, 1.2)
	var n := int(c.p.n) + c.jumlah
	var r: float = c.p.r
	_fx(L.TANDA, J.FORMASI, c.ke, r * 1.1, c.p.lama + 0.4, c.pal, 0.0, 0.55, 1.0)
	var kena := {}
	for i in n:
		var baris := i / 3
		var q := c.ke + c.dir * (baris - (ceili(n / 3.0) - 1) * 0.5) * r * 0.62 + c.dir.orthogonal() * (i % 3 - 1) * r * 0.62
		cb.later(0.12 + float(c.p.lama) * i / n, func() -> void:
			if World.solid[World.idx(q)]: return
			var x := _taruh("jatuh", q, 2.75 + c.tambah, {"pal": c.pal, "pal2": c.pal2, "jatuh": 0.18, "h": 46.0})
			_fx(L.TANDA, J.TANDA, q, 17.0 * c.luas, 0.2, c.pal, 0.0, 0.0, 2.0)
			cb.later(0.18, func() -> void:
				Sfx.play("pedang_jatuh", q, -2.0, 0.85)
				_fx(L.ATAS, J.BINTANG, _atas(q, 3.0), 18.0, 0.2, c.pal, 0.0, 0.3, 8.0)
				_fx(L.TANAH, J.RETAK, q, 20.0, 3.0, c.pal, 0.0, 6.0)
				_butir(5, B.KEPING, q, 2.0, P.DEBU, 0.0, PI, 80.0, 130.0, 0.9, 2.0)
				_guncang(1.4)
				_jejak(c, q, 14.0)
				for e in _musuh(c, q, 24.0 * c.luas):      # berdiri di antara tombak = kena beberapa kali, makin lama makin kecil
					kena[e] = kena.get(e, 0) + 1
					_kena(c, e, 0.8 / kena[e], 20.0, q)))
	_zona(c, c.ke, r, float(c.p.lama) + 2.5 + c.tambah, func(_z: Dictionary, _dt: float) -> void:
		for e in _musuh(c, c.ke, r): cb._hambat(e, 0.65 if e.is_boss else 0.35))

# ================================================================ PALU
func _palu_a(c: Rapal) -> void:
	_lompat(c, 0.5, func(at: Vector2) -> void:
		var r: float = c.p.r
		Sfx.play("golem_slam", at, 3.0)
		Bus.explosion.emit(at, r, "tanah")
		_fx(L.TANAH, J.RETAK, at, r * 1.5, 6.0, c.pal2, 0.0, 13.0)
		_fx(L.LATAR, J.PILAR, at, 12.0, 0.4, c.pal2)
		_guncang(8.0, at, r * 2.2)
		var v := _vfx()
		if v: v.henti(0.08)
		_runtuhkan(at, r * 1.6)
		_jejak(c, at, 30.0)
		var ada := _pukul_di(c, at, r, 0.8, 200.0, "pusing", 1.0)
		for i in 2 + c.jumlah:      # getaran merambat keluar
			cb.later(0.2 * (i + 1), func() -> void:
				var rr := r * (1.0 + 0.4 * (i + 1))
				_fx(L.ATAS, J.GELOMBANG, at, rr, 0.35, c.pal if i % 2 else c.pal2, 0.0, 0.6, 7.0)
				for k in 7:
					var q := at + Vector2.from_angle(k * TAU / 7.0 + i) * rr * 0.85
					_butir(3, B.KEPING, q, 2.0, P.DEBU, 0.0, PI, 40.0, 150.0, 0.9, 3.0)
					if k % 2 == 0: _asap(q, 9.0, P.DEBU, 1)
				Sfx.play("quake", at, -8.0)
				for e in _musuh(c, at, rr): _kena(c, e, 0.1 if e in ada else 0.25, 60.0, at)))

## Dinding bumi di sekitar titik ikut pecah.
func _runtuhkan(p: Vector2, r: float) -> void:
	var s := get_tree().get_first_node_in_group("sim")
	if s == null: return
	var petak: Array = Array(s._disc(p, r)).filter(func(i: int) -> bool: return World.wall[i] > 0.05)
	if petak.is_empty(): return
	s._do(func() -> void: for i: int in petak: World.wall[i] = minf(World.wall[i], 0.05))
	Sfx.play("wall_crumble", p)
	for i: int in petak: _butir(6, B.KEPING, World.center(Vector2i(i % World.N, i / World.N)), 8.0, P.DEBU, 0.0, PI, 90.0, 130.0, 1.1, 3.0)

func _palu_b(c: Rapal) -> void:
	Sfx.play("hit_heavy", c.dari)
	Sfx.play("quake", c.dari)
	_fx(L.ATAS, J.BINTANG, _atas(c.dari + c.dir * 14.0, 10.0), 30.0, 0.24, c.pal2, c.dir.angle(), 0.9, 11.0)
	var n := int(c.p.n) + c.jumlah
	for i in n:
		_luncur(c, "batu", c.dari + c.dir * 14.0 + c.dir.orthogonal() * (i - (n - 1) * 0.5) * 34.0, c.dir * (185.0 - 14.0 * i), 1.0, {"t": 1.9, "r": 15.0 * c.luas, "z": 0.0, "tembus": 99, "putar": 0.0, "titik": Vector2.INF})
	_guncang(3.0)

# ================================================================ KIPAS
func _kipas_a(c: Rapal) -> void:
	Sfx.play("wind", c.dari, 0.0, 1.25)
	Sfx.play("page", c.dari)
	var t := float(c.p.lama) + c.tambah
	var kipas := _taruh("kipas", c.dari, t, {"dir": c.dir, "r": c.p.r, "pal": c.pal, "pal2": c.pal2})
	_fx(L.ATAS, J.PUSAR, _atas(c.dari + c.dir * 20.0, 8.0), c.p.r, 0.4, c.pal, 0.0, 0.6, 1.0)
	for e in _di_kipas(c, c.dari, c.p.r, 1.1): _kena(c, e, 0.4, 230.0, c.dari)
	_pasang(c, t, func(_x: Dictionary, dt: float) -> void:
		var q := _aku(c.dari)
		kipas.p = q
		var pl := _pl()
		if pl and pl.has_method("aim_pos") and q.distance_to(pl.aim_pos()) > 4.0: kipas.dir = c.dir.slerp(q.direction_to(pl.aim_pos()), minf(1.0, dt * 7.0)).normalized()
		c.dir = kipas.dir
		_tepis(c, q + c.dir * float(c.p.r) * 0.55, c.p.r * 0.7, true)
		if fmod(_jam, 0.1) < dt: _butir(1, B.KELOPAK, q + c.dir.rotated(randf_range(-1.0, 1.0)) * c.p.r, 10.0, c.pal2, c.dir.angle(), 0.8, 50.0, 30.0, 0.8, 2.0, 60.0),
	func(_x: Dictionary) -> void:
		var q := _aku(c.dari)
		kipas.t = minf(kipas.t, 0.1)
		Sfx.play("wind", q)
		_fx(L.ATAS, J.SEMBUR, _atas(q, 8.0), c.p.r * 1.3, 0.4, c.pal, c.dir.angle(), 0.9)
		_alam("angin", q + c.dir * 30.0, 34.0, c.dir)
		for e in _di_kipas(c, q, c.p.r * 1.3, 1.1): _kena(c, e, 0.6, 260.0, q)
		_serpih(c, q + c.dir * 30.0, 0.6))
	tameng.depan = true

func _kipas_b(c: Rapal) -> void:
	Sfx.play("wind", c.dari, 3.0, 0.85)
	var r: float = c.p.r
	var sudut: float = c.p.sudut
	var q := c.dari
	var api := false
	for x in 16: api = api or World.burn[World.idx(q + c.dir.rotated((x % 4 - 1.5) * sudut * 0.55) * r * (0.2 + 0.22 * (x / 4)))] > 0.0
	var ada := _di_kipas(c, q, r, sudut)
	for e in ada: api = api or float(e.get("burn_t")) > 0.0
	_fx(L.ATAS, J.BUSUR, _atas(q, 10.0), 46.0, 0.28, c.pal, c.dir.angle(), 2.0, 1.0)
	_fx(L.ATAS, J.SEMBUR, _atas(q, 8.0), r, 0.55, P.API if api else c.pal, c.dir.angle(), sudut)
	if api: _fx(L.ATAS, J.SEMBUR, _atas(q, 8.0), r * 0.85, 0.5, P.EMAS, c.dir.angle(), sudut * 0.6, 0.0, 0.05)
	_guncang(2.4)
	for k in 5:
		cb.later(k * 0.05, func() -> void:
			var d := r * (0.2 + 0.18 * k)
			for s in 3:
				var at := q + c.dir.rotated((s - 1) * sudut * 0.65) * d
				_butir(3, B.BARA if api else B.KELOPAK, at, 8.0, P.API if api else (c.pal2 if s == 1 else P.DAUN), c.dir.angle(), 0.6, 150.0, 60.0, 1.0, 2.0, 0.0 if api else 80.0)
				if api: _alam("api", at, 12.0)
				_alam("angin", at, 22.0, c.dir)
				_jejak(c, at, 15.0)
				if s == 1: _fx(L.ATAS, J.PUSAR, _atas(at, 6.0), 18.0 + 7.0 * k, 0.4, P.API if api else c.pal, 0.0, 0.6, 1.0)
			_tepis(c, q + c.dir * d, 24.0 + d * 0.4, true))
	cb.later(0.08, func() -> void:
		for e in ada:
			if not is_instance_valid(e) or not _alive(e): continue
			var nyala: bool = e.burn_t > 0.0
			_kena(c, e, 1.5 if nyala else 1.0, 340.0, q)
			if nyala or api: _status(e, "terbakar", 5.0)
			if nyala: Bus.explosion.emit(e.global_position, 20.0, "api")
		_serpih(c, q + c.dir * r * 0.6, 1.0))

# ================================================================ BUSUR
func _busur_a(c: Rapal) -> void:
	Sfx.play("bolt_charge", c.dari, -3.0, 1.2)
	var busur := _taruh("busur", c.dari, c.p.tunda + 0.18, {"dir": c.dir, "pal": c.pal, "tarik": c.p.tunda})
	_fx(L.ATAS, J.KUMPUL, _atas(c.dari + c.dir * 12.0, 12.0), 46.0, c.p.tunda, c.pal, 0.0, 4.0, 14.0)
	_redup(0.25, c.p.tunda)
	var pl := _pl()
	if pl and not c.diam: pl._cast_t = maxf(pl._cast_t, c.p.tunda)
	cb.later(c.p.tunda, func() -> void:
		var q := c.dari if c.diam else _aku(c.dari)
		busur.p = q
		var ujung := _ujung(q, c.dir, c.p.jauh, true)
		var tembus := 5 + int(c.b.get("tembus", 0))
		Sfx.play("sayat_hampa" if c.g >= 4 else "pedang_jatuh", q, 2.0)
		for i in 1 + c.jumlah: _luncur(c, "cahaya", q + c.dir.orthogonal() * ((i + 1) / 2) * 9.0 * (1 if i % 2 else -1), c.dir * 1300.0, 0.0, {"t": q.distance_to(ujung) / 1300.0, "r": 0.0, "z": 11.0})
		_fx(L.ATAS, J.SAYAT, _atas((q + ujung) * 0.5, 11.0), World.layar(ujung - q).length() * 0.5, 0.55, c.pal, c.dir.angle(), 7.0 * c.luas)
		_fx(L.ATAS, J.BINTANG, _atas(q + c.dir * 14.0, 11.0), 34.0, 0.25, c.pal, c.dir.angle(), 0.8, 12.0)
		_guncang(4.5, q, 70.0)
		if pl and is_instance_valid(pl) and not c.diam: pl.vel -= c.dir * 150.0
		var ada := _di_garis(c, q, ujung, c.p.lebar)
		ada.sort_custom(func(a: Node2D, b: Node2D) -> bool: return a.global_position.distance_squared_to(q) < b.global_position.distance_squared_to(q))
		for e in ada.slice(0, tembus):
			var d := q.distance_to(e.global_position)
			_kena(c, e, (1.0 + 0.5 * clampf(d / float(c.p.jauh), 0.0, 1.0)) * (1.0 + 0.25 * c.jumlah), 170.0, q)
			_fx(L.ATAS, J.BINTANG, _atas(e.global_position, 10.0), 28.0 + d * 0.05, 0.26, c.pal, c.dir.angle(), 0.8, 12.0)
			_butir(8, B.PIJAR, e.global_position, 10.0, c.pal, c.dir.angle(), 0.5, 220.0, 80.0, 0.4)
		_serpih(c, ujung, 1.0)
		for k in int(q.distance_to(ujung) / 45.0): _jejak(c, q + c.dir * (22.0 + k * 45.0), 16.0)
		_sinar(c, ujung, 100.0))

func _busur_b(c: Rapal) -> void:
	Sfx.play("swing_1", c.dari, 0.0, 1.4)
	var r: float = c.p.r
	var n := int(c.p.n) + 3 * c.jumlah
	var t := float(c.p.lama) + c.tambah
	_fx(L.ATAS, J.GARIS, _atas(c.dari, 60.0), 90.0, 0.3, c.pal, World.naik(Vector2.UP).angle(), 8.0)
	_fx(L.ATAS, J.KILAP, _atas(c.dari, 110.0), 16.0, 0.3, c.pal, 0.0, 0.0, 0.0, 0.15)
	_fx(L.TANDA, J.FORMASI, c.ke, r, t + 0.5, c.pal, 0.0, 0.55, 0.8)
	var kena := {}
	for i in n:
		cb.later(0.3 + t * i / n, func() -> void:
			var q := c.ke + Vector2.from_angle(i * 2.4) * sqrt((i + 0.5) / n) * r
			var ada := _musuh(c, c.ke, r)
			if i % 3 != 0 and not ada.is_empty():      # dua dari tiga mencari yang paling jarang kena
				ada.sort_custom(func(a: Node, b: Node) -> bool: return kena.get(a, 0) < kena.get(b, 0))
				q = ada[0].global_position
			_taruh("panah", q, 0.9, {"pal": c.pal, "jatuh": 0.16, "h": 24.0, "miring": randf_range(-0.12, 0.12)})
			cb.later(0.16, func() -> void:
				Sfx.play("pedang_jatuh", q, -8.0, 1.5)
				_fx(L.ATAS, J.BINTANG, _atas(q, 4.0), 11.0, 0.16, c.pal, 0.0, 0.3, 6.0)
				_butir(3, B.PIJAR, q, 2.0, c.pal, 0.0, PI, 90.0, 80.0, 0.3)
				if _basah(q): Bus.splash.emit(q, 0.25)
				if i % 4 == 0: _jejak(c, q, 14.0)
				for e in _musuh(c, q, 16.0 * c.luas):
					kena[e] = kena.get(e, 0) + 1
					_kena(c, e, 1.0 / 12.0, 15.0, q)))

# ================================================================ BELATI
func _belati_a(c: Rapal) -> void:
	Sfx.play("dash", c.dari, 0.0, 1.4)
	var e := _terdekat(c, c.ke, 50.0)
	if e == null or c.dari.distance_to(e.global_position) > c.p.jauh + 20.0: e = _terdekat(c, c.dari + c.dir * float(c.p.jauh) * 0.5, c.p.jauh * 0.6)
	if e and absf(c.dir.angle_to(e.global_position - c.dari)) < 1.2: c.dir = c.dari.direction_to(e.global_position)
	else: e = null
	var ke := _ujung(c.dari, c.dir, c.dari.distance_to(e.global_position) + float(e.radius) + 16.0 if e else c.p.jauh, _terbang())
	_loncat_ke(c, ke)
	_fx(L.ATAS, J.SAYAT, _atas((c.dari + ke) * 0.5, 9.0), World.layar(ke - c.dari).length() * 0.5, 0.35, c.pal, c.dir.angle(), 5.0)
	_asap(ke, 13.0, P.UNGU, 3)
	for x in _di_garis(c, c.dari, ke, c.p.lebar):
		if x != e: _kena(c, x, 0.35, 20.0, c.dari)
		else: _kena(c, x, 0.2, 0.0, c.dari)
	for k in 3: _jejak(c, c.dari.lerp(ke, (k + 0.5) / 3.0), 15.0)
	if e == null: return
	var pl := _pl()
	if pl and not c.diam: pl.facing = -c.dir
	var isi := [e]
	for i in 2 + c.jumlah:
		cb.later(0.12 + 0.09 * i, func() -> void:
			var x: Variant = isi[0]
			if not is_instance_valid(x) or not _alive(x): return
			var at := _atas(x.global_position, 10.0)
			Sfx.play("slash", x.global_position, 0.0, 1.2)
			_fx(L.ATAS, J.SAYAT, at, 38.0 * c.luas, 0.38, c.pal if i % 2 == 0 else P.BUNGA, World.naik(Vector2.from_angle(0.75 if i % 2 == 0 else PI - 0.75)).angle(), 9.0)
			_butir(7, B.PIJAR, x.global_position, 10.0, c.pal, 0.0, PI, 170.0, 90.0, 0.4)
			_guncang(2.0)
			_kena(c, x, 0.4, 30.0, ke)
			if i == 1: _serpih(c, x.global_position, 0.8))

func _belati_b(c: Rapal) -> void:
	Sfx.play("swing_1", c.dari, 0.0, 1.5)
	var n := int(c.p.n) + c.jumlah
	_fx(L.ATAS, J.BUSUR, _atas(c.dari, 9.0), 36.0, 0.24, c.pal2, c.dir.angle(), 1.0, 1.0)
	_fx(L.ATAS, J.BINTANG, _atas(c.dari + c.dir * 14.0, 10.0), 16.0, 0.16, c.pal2, c.dir.angle(), 0.6, 9.0)
	for i in n:
		var a := (float(i) / maxi(1, n - 1) - 0.5) * 0.85      # jarum tambahan merapatkan kipasnya, bukan melebarkannya
		_luncur(c, "jarum", c.dari + c.dir.rotated(a) * 10.0, c.dir.rotated(a) * randf_range(350.0, 390.0), 1.0 / 6.0, {"t": 0.52 * c.luas, "r": 4.0, "status": "racun", "tembus": int(c.b.get("tembus", 0)), "pantul": int(c.b.get("pantul", 0)), "kejar": 4.0 * float(c.b.get("kejar", 0))})

# ================================================================ KECAPI
func _kecapi_a(c: Rapal) -> void:
	_nada(c, c.dari, int(c.p.n) + int(c.b.get("pantul", 0)) + c.jumlah, 0, null)
func _nada(c: Rapal, dari: Vector2, sisa: int, ke_i: int, tadi: Variant) -> void:
	var e := _terdekat(c, c.ke if ke_i == 0 else dari, c.p.jarak * c.luas, {tadi: true})
	if ke_i == 0 and e and dari.distance_to(e.global_position) > JANGKAU + 40.0: e = null
	var balik := false
	if e == null and ke_i > 0 and is_instance_valid(tadi) and _alive(tadi):      # sendirian: memantul lewat kecapi
		balik = true
	elif e == null and ke_i > 0: return
	var tuju := _aku(c.dari) if balik else e.global_position if e else c.ke
	var x := _taruh("nada", dari, 0.2, {"dari": dari, "ke": tuju, "pal": c.pal if ke_i % 2 == 0 else c.pal2, "i": ke_i})
	Sfx.play("pickup", dari, -2.0, [1.0, 1.125, 1.26, 1.5, 1.68, 2.0][ke_i % 6])
	_fx(L.ATAS, J.GELOMBANG, _atas(dari, 9.0), 16.0 + 2.0 * ke_i, 0.3, c.pal, 0.0, 0.7, 3.0)
	var isi := [e]
	cb.later(0.16, func() -> void:
		x.t = 0.0
		if balik:
			_nada(c, tuju, sisa, ke_i, null)
			return
		_fx(L.ATAS, J.GELOMBANG, tuju, (22.0 + 4.0 * ke_i) * c.luas, 0.4, c.pal2, 0.0, 0.6, 4.0)
		_fx(L.ATAS, J.BINTANG, _atas(tuju, 9.0), 15.0 + 2.5 * ke_i, 0.24, c.pal, 0.0, 0.2, 8.0)
		_butir(4, B.KELOPAK, tuju, 10.0, c.pal, 0.0, PI, 90.0, 80.0, 0.8, 2.0, 80.0)
		_jejak(c, tuju, 15.0)
		var kini: Variant = isi[0] if is_instance_valid(isi[0]) else null
		if kini and _alive(kini): _kena(c, kini, (1.0 + 0.15 * ke_i) / 5.5, 35.0, dari)
		if sisa > 1: _nada(c, tuju, sisa - 1, ke_i + 1, kini))

func _kecapi_b(c: Rapal) -> void:
	Sfx.play("lonceng_subuh", c.dari, -10.0, 1.3)
	var t := float(c.p.lama) + c.tambah
	var r: float = c.p.r
	var fx := _fx(L.TANDA, J.FORMASI, c.dari, r, t, c.pal, 0.0, 0.6, 0.8)
	_taruh("melodi", c.dari, t, {"pal": c.pal, "pal2": c.pal2, "r": r, "ikut": true})
	_fx(L.ATAS, J.TERATAI, c.dari, 44.0, 1.0, c.pal)
	var d := _dao()
	if d and d.has_method("kuat"): d.kuat("serang", 0.12, t, "kecapi_b")
	var dengar := {}
	var ketuk := t / 0.9
	_zona(c, c.dari, r, t, func(z: Dictionary, dt: float) -> void:
		z.p = _aku(c.dari)
		_geser([fx], z.p)
		if GS.hp > 0.0: GS.hp = minf(GS.max_hp(), GS.hp + GS.max_hp() * 0.02 * dt)
		for k in get_tree().get_nodes_in_group("pendamping"):
			if k.get("_jeda") is float and k.global_position.distance_to(z.p) < r: k._jeda -= dt * 0.5
		var ada := _musuh(c, z.p, r)
		for e in ada: cb._hambat(e, 0.75 if e.is_boss else 0.5)
		z.tik -= dt
		if z.tik > 0.0: return
		z.tik = 0.9
		z.i = z.get("i", -1) + 1
		Sfx.play("pickup", z.p, -4.0, [1.0, 1.26, 1.5, 1.26, 1.125][z.i % 5])
		_fx(L.ATAS, J.GELOMBANG, z.p, r, 0.8, c.pal if z.i % 2 == 0 else c.pal2, 0.0, 0.6, 5.0)
		_butir(5, B.JIWA, z.p, 6.0, P.JIWA, 0.0, PI, 30.0, 30.0, 1.0, 1.0, 0.0)
		for e in ada:
			_sakit(c, e, 1.0 / ketuk)
			dengar[e] = dengar.get(e, 0) + 1
			if dengar[e] == 3 and _alive(e):      # tertidur sekejap
				_status(e, "pusing", 1.2)
				_butir(4, B.KEDIP, e.global_position, 18.0, c.pal, 0.0, PI, 14.0, 16.0, 1.0, 3.0, 0.0)
			for s: String in _statusnya(c): _status(e, s))

# ================================================================ LAKU
func _tubuh_a(c: Rapal) -> void:
	Sfx.play("gong", c.dari, -8.0, 1.5)
	var t := float(c.p.lama) + c.tambah
	var fx := _fx(L.TANDA, J.FORMASI, c.dari, 34.0, t, c.pal, 0.0, 0.55, 1.0)
	_fx(L.LATAR, J.PILAR, c.dari, 14.0, 0.5, c.pal)
	var lonceng := _taruh("lonceng", c.dari, t, {"pal": c.pal})
	_pasang(c, t, func(x: Dictionary, dt: float) -> void:
		lonceng.p = _aku(c.dari)
		lonceng.isi = clampf(x.serap / x.maks, 0.0, 1.0)
		lonceng.kena = maxf(0.0, lonceng.get("kena", 0.0) - dt)
		_geser([fx], lonceng.p),
	func(x: Dictionary) -> void:
		var q := _aku(c.dari)
		lonceng.t = minf(lonceng.t, 0.12)
		_v_usai(fx)
		Sfx.play("gong", q)
		_fx(L.LATAR, J.PILAR, q, 22.0, 0.6, c.pal)
		for i in 4: _fx(L.ATAS, J.GELOMBANG, q, c.p.r * (0.55 + 0.25 * i), 0.5, c.pal if i % 2 == 0 else c.pal2, 0.0, 0.6, 9.0 - i, 0.07 * i)
		_fx(L.ATAS, J.BINTANG, _atas(q, 14.0), 50.0, 0.3, c.pal, 0.0, 0.2, 16.0)
		_guncang(5.5, q, c.p.r * 1.8)
		_tepis(c, q, c.p.r)
		_jejak(c, q, 30.0)
		var tambah: float = x.serap * float(c.p.balik) / maxf(1.0, c.dmg)
		_pukul_di(c, q, c.p.r, 1.0 + tambah, 210.0, "pusing", 0.9))
	tameng.bunyi = func() -> void:
		lonceng.kena = 0.25
		Sfx.play("parry", _aku(c.dari), 0.0, 0.7)
		_fx(L.ATAS, J.GELOMBANG, _aku(c.dari), 38.0, 0.25, c.pal, 0.0, 0.6, 4.0)

func _langkah_a(c: Rapal) -> void:
	Sfx.play("dash", c.dari, 0.0, 1.1)
	var e := _terdekat(c, c.ke, 60.0)
	var jauh := minf(float(c.p.jauh), c.dari.distance_to(e.global_position) + float(e.radius) + 18.0) if e else float(c.p.jauh)
	if e: c.dir = c.dari.direction_to(e.global_position) if c.dari.distance_to(e.global_position) > 4.0 else c.dir
	var ke := _ujung(c.dari, c.dir, jauh, _terbang())
	_loncat_ke(c, ke)
	var pl := _pl()
	if pl and e and not c.diam: pl.facing = -c.dir
	_fx(L.ATAS, J.GARIS, _atas((c.dari + ke) * 0.5, 10.0), World.layar(ke - c.dari).length() * 0.6, 0.35, c.pal, c.dir.angle(), 12.0)
	_fx(L.ATAS, J.BUSUR, _atas(ke, 9.0), 36.0, 0.26, c.pal, c.dir.angle() + PI, 1.0, 1.0)
	for q: Vector2 in [c.dari, ke]:
		_asap(q, 15.0, P.UNGU, 4)
		_fx(L.TANDA, J.FORMASI, q, 24.0, 0.8, c.pal2, 0.0, 0.55, 1.0)
	for x in _di_garis(c, c.dari, ke, c.p.lebar): _kena(c, x, 0.45, 60.0, ke)
	_jejak(c, ke, 20.0)
	var lama := float(c.p.lama) + c.tambah
	var n := int(c.p.n) + c.jumlah
	for i in n: _roh("bayangan", c.dari + Vector2.from_angle(i * 2.4) * 12.0 * i, lama, c.dmg * 0.55 / (lama / 0.6))

func _qi_a(c: Rapal) -> void:
	Sfx.play("spirit_charge", c.dari)
	var t := float(c.p.lama) + c.tambah
	var lebar: float = c.p.lebar
	var fx := _fx(L.ATAS, J.KUMPUL, _atas(c.dari + c.dir * 12.0, 11.0), 50.0, 0.28, c.pal, 0.0, 6.0, 18.0)
	_redup(0.3, t + 0.3)
	cb.later(0.28, func() -> void:
		_v_usai(fx)
		var sinar := _taruh("sinar", c.dari, t, {"ke": c.dari, "pal": c.pal, "pal2": c.pal2, "w": lebar})
		Sfx.play("naga_storm" if c.g >= 5 else "wind", c.dari, 2.0, 0.6)
		_guncang(4.0, c.dari, 80.0)
		var tik := ceilf(t / 0.1)
		_zona(c, c.dari, 0.0, t, func(z: Dictionary, dt: float) -> void:
			var q := c.dari if c.diam else _aku(c.dari)
			var pl := _pl()
			if pl and not c.diam:
				c.dir = c.dir.rotated(clampf(c.dir.angle_to(pl.aim_pos() - q), -1.1 * dt, 1.1 * dt))
				pl.facing = c.dir
				pl._cast_t = maxf(pl._cast_t, 0.1)
				if pl._dash_t <= 0.0: pl.vel = (pl.vel as Vector2).limit_length(38.0)
			var ujung := _ujung(q, c.dir, c.p.jauh * c.luas, true)
			sinar.p = q
			sinar.ke = ujung
			z.tik -= dt
			if z.tik > 0.0: return
			z.tik = 0.1
			z.i = z.get("i", -1) + 1
			for e in _di_garis(c, q, ujung, lebar):
				if z.i % 4 == 0: _kena(c, e, 1.0 / tik, 60.0, q)      # tiap 0,4 detik satu pukulan penuh supaya petir tidak mengunci
				else: _sakit(c, e, 1.0 / tik)
				_butir(2, B.PIJAR, e.global_position, 10.0, c.pal, c.dir.angle(), 0.7, 170.0, 70.0, 0.4)
			for s in cb.shots: if s.own == "enemy" and not s.dead and s.p.distance_to(Geometry2D.get_closest_point_to_segment(s.p, q, ujung)) < lebar + 5.0: cb._pop(s)
			var k := q.lerp(ujung, 0.25 + 0.75 * fmod(z.i * 0.37, 1.0))      # bukan di kaki sendiri: akar api akan membakar pemakainya
			_alam(c.el, k, 14.0, c.dir)
			if _basah(k):
				_sim("add_water", [k, 18.0, -0.5])
				_fx(L.ATAS, J.MAHKOTA, k, 20.0, 0.5, P.AIR, 0.0, 1.5)
			if z.i % 3 == 0: _jejak(c, k, 16.0)
			_fx(L.ATAS, J.GELOMBANG, _atas(q + c.dir * 16.0, 11.0), 17.0, 0.22, c.pal, 0.0, 0.9, 3.0)
			_fx(L.ATAS, J.BINTANG, _atas(ujung, 9.0), lebar * 1.9, 0.18, c.pal2, c.dir.angle(), 0.3, 10.0)
			_butir(4, B.PIJAR, ujung, 8.0, c.pal, c.dir.angle() + PI, 1.2, 170.0, 100.0, 0.5)
			_guncang(1.8)))

func _sukma_a(c: Rapal) -> void:
	Sfx.play("doa", c.ke, -4.0)
	var r: float = c.p.r
	var t := float(c.p.lama) + c.tambah
	var at := c.ke
	var lentera := _taruh("lentera", at, t, {"n": int(c.p.n) + c.jumlah, "r": r * 0.92, "pal": c.pal, "pal2": c.pal2})
	_fx(L.TANDA, J.FORMASI, at, r, t, c.pal, 0.0, 0.6, 1.0)
	_fx(L.TANAH, J.MEDAN, at, r, t, P.UNGU, 0.0, 1.0)
	_redup(0.18, t)
	_zona(c, at, r, t, func(z: Dictionary, dt: float) -> void:
		if fmod(z.t, 0.12) < dt: _butir(1, B.JIWA, at + Vector2.from_angle(randf() * TAU) * r * 0.9, 6.0, P.QI, 0.0, PI, 12.0, 34.0, 1.2, 1.0, 0.0)
		z.tik -= dt
		if z.tik <= 0.0:
			z.tik = 0.4
			for e in _musuh(c, at, r):
				_status(e, "rapuh", 1.2)
				cb._hambat(e, 0.8)
		if z.t > dt or z.has("usai"): return
		z.usai = true
		lentera.t = 0.0
		Sfx.play("ice", at, 3.0, 0.7)
		Sfx.play("orb_hit", at, 0.0, 0.7)
		for i in lentera.n:
			var q: Vector2 = at + Vector2.from_angle(i * TAU / lentera.n + _jam * 0.5) * r * 0.92
			_fx(L.ATAS, J.LEDAK, _atas(q, 8.0), 17.0, 0.4, c.pal)
			_fx(L.ATAS, J.KRISTAL, q, 15.0, 0.6, c.pal, 0.0, 1.0)
		Bus.explosion.emit(at, r * 0.55, "es")
		_fx(L.ATAS, J.GELOMBANG, at, r * 1.15, 0.45, c.pal, 0.0, 0.6, 8.0)
		_fx(L.ATAS, J.TERATAI, at, r * 0.8, 0.8, c.pal)
		_guncang(4.0, at, r * 1.8)
		_alam("es", at, r)
		_jejak(c, at, r * 0.5)
		_pukul_di(c, at, r, 1.0, 60.0, "lamban", 2.0))

func _ikatan_a(c: Rapal) -> void:
	Sfx.play("lonceng_subuh", c.dari, -6.0)
	var n := int(c.p.n) + c.jumlah
	_fx(L.TANDA, J.FORMASI, c.dari, 58.0, 1.3, c.pal, 0.0, 0.55, 1.0)
	_redup(0.25, 0.9)
	for i in 9: _taruh("terbang", c.dari + Vector2.from_angle(i * 2.4) * (12.0 + i * 5.0), 1.5, {"pal": c.pal, "naik": 95.0 + 9.0 * (i % 4), "tunda": 0.05 * i})
	var lama := float(c.p.lama) + c.tambah
	var jenis := ["serigala", "burung", "bayangan", "naga"]
	for i in n:
		cb.later(0.65 + 0.16 * i, func() -> void:
			var q := _aku(c.dari) + Vector2.from_angle(i * TAU / n + 0.6) * 30.0
			_fx(L.LATAR, J.PILAR, q, 9.0, 0.6, c.pal)
			_fx(L.ATAS, J.GELOMBANG, q, 28.0, 0.4, c.pal2, 0.0, 0.6, 5.0)
			_butir(8, B.JIWA, q, 8.0, P.EMAS, 0.0, PI, 50.0, 40.0, 1.0, 1.0, 0.0)
			var k: String = jenis[i % 4]
			var jeda: float = {"serigala": 0.75, "burung": 1.1, "bayangan": 0.6, "naga": 1.3}[k]
			_roh(k, q, lama, c.dmg * 0.5 / (lama / jeda)))

# ================================================================ perisai
## Satu perisai jurus pada satu waktu; yang baru menggantikan yang lama. langkah(x, dt) tiap langkah, usai(x) saat habis atau pecah.
func _pasang(c: Rapal, t: float, langkah: Callable, usai: Callable) -> void:
	if not tameng.is_empty(): tameng.usai.call(tameng)
	var isi: float = GS.max_hp() * float(c.p.bagian)
	tameng = {"c": c, "sisa": isi, "maks": isi, "serap": 0.0, "t": t, "langkah": langkah, "usai": usai}

## Dipanggil player.hurt sebelum darah berkurang; mengembalikan luka yang lolos.
func serap(dmg: float, _el: String, dari: Vector2) -> float:
	if tameng.is_empty() or dmg <= 0.0: return dmg
	if tameng.has("depan") and (dari == Vector2.INF or absf(tameng.c.dir.angle_to(dari - _aku())) > 1.3): return dmg
	var tahan := minf(dmg, tameng.sisa)
	tameng.sisa -= tahan
	tameng.serap += tahan
	if tameng.has("bunyi"): tameng.bunyi.call()
	else:
		Sfx.play("parry", _aku(), -4.0)
		_fx(L.ATAS, J.GELOMBANG, _atas(_aku(), 10.0), 28.0, 0.22, tameng.c.pal, 0.0, 0.8, 4.0)
	if tameng.c.id == "tubuh_a": GS.dao.picu("tangkis", {"at": _aku(), "unsur": "phys", "daya": tahan, "jurus": "tubuh_a"})
	return dmg - tahan

# ================================================================ peluru sendiri
func _luncur(c: Rapal, j: String, p: Vector2, arah: Vector2, k: float, isi := {}) -> Dictionary:
	var x := {"j": j, "c": c, "p": p, "v": arah, "k": k, "z": 10.0, "r": 5.0, "t": 1.0, "umur": 0.0, "tembus": 0, "pantul": 0, "kejar": 0.0, "kena": {}, "fx": -1}
	x.merge(isi, true)
	match j:
		"serpih": x.fx = _fx(L.ATAS, J.KOMET, _atas(p, x.z), 4.0, 9.0, c.pal, arah.angle(), 14.0, {"api": 0.0, "es": 1.0}.get(c.el, 2.0))
		"sabit": x.fx = _fx(L.ATAS, J.BILAH, _atas(p, x.z), x.besar, 9.0, c.pal, arah.angle())
		"cahaya": x.fx = _fx(L.ATAS, J.KOMET, _atas(p, x.z), 7.0, 9.0, c.pal, arah.angle(), 70.0, 4.0)
		"jarum": x.fx = _fx(L.ATAS, J.KOMET, _atas(p, x.z), 4.5, 9.0, c.pal if randf() < 0.35 else c.pal2, arah.angle(), 34.0, 4.0)
	peluru.append(x)
	return x

func _langkah_peluru(dt: float) -> void:
	var v := _vfx()
	for x in peluru:
		var c: Rapal = x.c
		cb.set("sumber", c.s)
		x.t -= dt
		x.umur += dt
		if x.has("tunggu") and x.umur < x.tunggu:      # pedang berbaris di punggung
			var pl := _pl()
			x.p = (_aku(c.dari) if not c.diam else c.dari) + x.geser * minf(x.umur / 0.18, 1.0)
			x.z = 12.0 + float(x.naik) * minf(x.umur / 0.18, 1.0) + (float(pl.z) if pl else 0.0)
			continue
		if x.has("tunggu"):
			x.erase("tunggu")
			var e0 := _terdekat(c, c.ke, 120.0)
			x.v = (x.p as Vector2).direction_to(e0.global_position if e0 else c.ke) * float(x.laju)
			Sfx.play("swing_1", x.p, -7.0, 1.4)
			x.fx = _fx(L.ATAS, J.KOMET, _atas(x.p, x.z), 5.0, 9.0, c.pal, x.v.angle(), 30.0, 4.0)
		if x.j == "pedang": x.z = move_toward(x.z, 10.0, dt * 60.0)
		if x.kejar > 0.0 and x.umur > 0.06:
			var e1 := _terdekat(c, x.p, 170.0, x.kena)
			if e1: x.v = x.v.rotated(clampf(x.v.angle_to(e1.global_position - x.p), -x.kejar * dt, x.kejar * dt))
		var asal: Vector2 = x.p
		x.p += x.v * dt
		if x.j == "batu": _gulir(x, dt)
		if x.has("tumbuh"):
			x.besar *= 1.0 + float(x.tumbuh) * dt
			x.r = x.besar
		if x.get("tepis", false): _tepis(c, x.p, x.r, true)
		if x.j != "batu" and World.blocked(x.p, true) or x.j in ["serpih", "jarum"] and World.wall[World.idx(x.p)] > 0.0:
			if int(x.pantul) > 0:
				x.pantul -= 1
				x.v = -x.v
				x.p = asal
			else: x.t = 0.0
		if x.r > 0.0: _sentuh(x, asal)
		if v:
			if x.t <= 0.0: v.usai(x.fx, 0.06)
			else:
				var besar: float = {"serpih": 4.0, "sabit": x.get("besar", 0.0), "cahaya": 7.0, "jarum": 4.5, "pedang": 5.0}.get(x.j, 0.0)
				var ekor: float = {"serpih": 14.0, "cahaya": 70.0, "jarum": 34.0, "pedang": 30.0}.get(x.j, 0.0)
				v.pindah(x.fx, _atas(x.p, x.z), besar, x.v.angle(), ekor, 0.0 if x.j == "sabit" else 4.0 if x.j != "serpih" else float({"api": 0.0, "es": 1.0}.get(c.el, 2.0)))
	peluru = peluru.filter(func(x: Dictionary) -> bool: return x.t > 0.0)
	cb.set("sumber", {})

func _sentuh(x: Dictionary, asal: Vector2) -> void:
	var c: Rapal = x.c
	for e in _di_garis(c, asal, x.p, x.r):
		if x.kena.has(e): continue
		x.kena[e] = true
		var arah: Vector2 = x.v.normalized()
		_kena(c, e, x.k, {"batu": 210.0, "sabit": 110.0, "pedang": 35.0}.get(x.j, 25.0), x.p - arah * 12.0)
		if x.has("status"): _status(e, x.status)
		match x.j:
			"pedang":
				Sfx.play("slash", e.global_position, -4.0, 1.1)
				_fx(L.ATAS, J.SAYAT, _atas(e.global_position, 10.0), 20.0, 0.25, c.pal, x.v.angle(), 5.0)
				var isi := [e]
				cb.later(0.32, func() -> void: if is_instance_valid(isi[0]): x.kena.erase(isi[0]))      # berbalik untuk tebasan kedua
			"jarum": _fx(L.ATAS, J.BINTANG, _atas(e.global_position, 9.0), 10.0, 0.18, c.pal2, x.v.angle(), 0.6, 6.0)
			"batu":
				_guncang(2.6)
				_fx(L.ATAS, J.BINTANG, _atas(e.global_position, 8.0), 26.0, 0.22, c.pal2, x.v.angle(), 0.8, 10.0)
				_status(e, "pusing", 0.4)
			"sabit": _fx(L.ATAS, J.BINTANG, _atas(e.global_position, 9.0), 18.0, 0.2, c.pal, x.v.angle(), 0.8, 8.0)
			"serpih": Bus.explosion.emit(e.global_position, 9.0, c.el)
		if x.tembus <= 0:
			var e1: Node2D = _terdekat(c, x.p, 130.0, x.kena) if int(x.pantul) > 0 else null
			if e1:
				x.pantul -= 1
				x.v = x.p.direction_to(e1.global_position) * x.v.length()
			else:
				x.t = 0.0
				return
		x.tembus -= 1

func _gulir(x: Dictionary, dt: float) -> void:
	var c: Rapal = x.c
	x.putar += x.v.length() * dt / float(x.r)
	var i := World.idx(x.p)
	var tenggelam := _basah(x.p)
	if x.p.distance_to(x.titik) > 15.0:
		x.titik = x.p
		_asap(x.p - x.v.normalized() * 10.0, 9.0, P.DEBU, 2)
		_butir(3, B.KEPING, x.p, 2.0, P.DEBU, x.v.angle() + PI, 0.8, 60.0, 100.0, 0.8, 2.0)
		_fx(L.TANAH, J.RETAK, x.p, 15.0, 2.0, P.TANAH, 0.0, 5.0)
		_alam("tanah", x.p, x.r)
		_jejak(c, x.p, 18.0)
		Sfx.play("step", x.p, 2.0, 0.6)
	if not tenggelam and World.wall[i] > 0.0: _runtuhkan(x.p, 14.0)      # dinding bumi ikut tergilas
	elif not tenggelam and not World.blocked(x.p) and x.t > 0.0: return
	x.t = 0.0
	if tenggelam:
		Bus.splash.emit(x.p, 1.4)
		Bus.explosion.emit(x.p, 24.0, "air")
	else: Bus.explosion.emit(x.p, 30.0, "tanah")
	_butir(14, B.KEPING, x.p, 10.0, P.DEBU, 0.0, PI, 130.0, 170.0, 1.3, 4.0)
	_pukul_di(c, x.p, 32.0 * c.luas, 0.35, 120.0)

func _zona(c: Rapal, p: Vector2, r: float, t: float, f: Callable) -> void: zona.append({"c": c, "p": p, "r": r, "t": t, "tik": 0.0, "f": f})

# ================================================================ langkah
func _physics_process(dt: float) -> void:
	if not World.ready_data(): return
	_jam += dt
	for z in zona.duplicate():
		cb.set("sumber", z.c.s)
		z.f.call(z, dt)
		z.t -= dt
	zona = zona.filter(func(z: Dictionary) -> bool: return z.t > 0.0)
	if not _lari.is_empty(): _langkah_lari(dt)
	if not tameng.is_empty():
		cb.set("sumber", tameng.c.s)
		tameng.t -= dt
		var x := tameng
		x.langkah.call(x, dt)
		if x.t <= 0.0 or x.sisa <= 0.0:
			tameng = {}
			x.usai.call(x)
	cb.set("sumber", {})
	if not peluru.is_empty(): _langkah_peluru(dt)
	if not _lama.is_empty(): _langkah_lama()
	for x in benda: x.t -= dt
	benda = benda.filter(func(x: Dictionary) -> bool: return x.t > 0.0)
	queue_redraw()

func _langkah_lari(dt: float) -> void:
	var pl := _pl()
	if pl == null or pl.dead:
		_lari = {}
		return
	cb.set("sumber", _lari.c.s)
	var usai := _maju(_lari, dt)
	pl.position = _lari.p
	pl.vel = Vector2.ZERO
	pl.facing = _lari.c.dir
	pl._inv = maxf(pl._inv, 0.12)
	if _lari.get("bayang", Vector2.INF).distance_to(_lari.p) > 13.0:
		_lari.bayang = _lari.p
		_bayang()
	if usai:
		_v_usai(_lari.fx)
		pl.vel = _lari.c.dir * 140.0
		_lari = {}

# ================================================================ jurus lama
## Dipanggil combat.cast sesudah lima jurus lama dirapal pemain: memasang bentuk dari pohon. n0 = jumlah peluru sebelum rapal.
func susul(id: String, n0: int, dari: Vector2, ke: Vector2, dmg: float) -> void:
	var b := bentuk(id)
	if b.is_empty(): return
	var dir := dari.direction_to(ke) if dari.distance_to(ke) > 1.0 else Vector2.RIGHT
	if id in ["api", "angin"]:
		for i in int(b.get("jumlah", 0)):
			cb.shoot("fireball" if id == "api" else "wind", dari + dir * 9.0, dir.rotated((i / 2 + 1) * 0.2 * (1.0 if i % 2 else -1.0)), dmg * 0.5, "player", true)
		for s in cb.shots.slice(n0): _ubah_peluru(s, b, id)
		return
	var at := dari + dir * minf(dari.distance_to(ke), 90.0)
	if id == "petir": at = cb._snap(dari + (ke - dari).limit_length(JANGKAU), 26.0)
	for i in int(b.get("jumlah", 0)):
		cb.later(0.3 + 0.12 * i, func() -> void:
			var q: Vector2 = at + Vector2.from_angle(i * 2.4) * 40.0
			if id == "petir": cb.strike(cb._snap(q, 50.0), 22.0, dmg * 0.4, "player", 0.4)
			elif id == "es": cb._jalur_es(dari, dir.rotated((i / 2 + 1) * 0.35 * (1.0 if i % 2 else -1.0)), dmg * 0.5, "player", false, {}, 1.2, 1.0)
			elif id == "tanah": cb._tombak(dari + dir * (30.0 + 30.0 * i), dir, dmg * 0.4))
	if id == "petir" and int(b.get("pantul", 0)) > 0:
		cb.later(0.24, func() -> void:
			var kena := {}
			for e in cb._in_radius(at, 26.0, "player"): kena[e] = true
			cb._loncat(at, dmg * 0.5, int(b.pantul), kena))
	var kaki := dari + dir * (clampf(dari.distance_to(ke), 26.0, 120.0) + 18.0)      # sisi luar dinding bumi
	var st: Variant = b.get("status", [])
	cb.later(0.32, func() -> void:
		for e in cb._in_radius(at, 60.0, "player"): for s: String in (st if st is Array else [st]): _status(e, s)
		if b.has("jejak"): for k in (1 if id == "petir" else 3): jejak(b.jejak, at if id == "petir" else kaki + dir.orthogonal() * (k - 1) * 28.0 if id == "tanah" else dari + dir * (30.0 + 32.0 * k), 22.0)
		if b.has("pecah"): _pecahan(id, at, dmg, int(b.pecah)))

func _ubah_peluru(s: Object, b: Dictionary, id: String) -> void:
	var k := 1.0 + float(b.get("luas", 0.0))
	s.d = s.d.duplicate()
	s.d.r *= k
	s.d.boom *= k
	s.d.life += float(b.get("lama", 0.0)) * 0.3
	s.d.dorong = 1.0 + float(b.get("dorong", 0.0))
	_lama.append({"s": s, "b": b, "id": id, "titik": s.p, "tembus": int(b.get("tembus", 0)), "pantul": int(b.get("pantul", 0))})

func _langkah_lama() -> void:
	for x in _lama.duplicate():
		var s: Object = x.s
		if not s.dead and s.t < s.d.life:
			if x.b.has("kejar") and s.t > 0.08:
				var e: Node2D = null
				for m in cb._targets("player"): if not s.hit.has(m) and m.hit_dist(s.p) < 150.0 and (e == null or m.hit_dist(s.p) < e.hit_dist(s.p)): e = m
				if e: s.v = s.v.rotated(clampf(s.v.angle_to(e.global_position - s.p), -0.1, 0.1))
			if x.b.has("jejak") and s.p.distance_to(x.titik) > 34.0:
				x.titik = s.p
				jejak(x.b.jejak, s.p, 16.0)
			continue
		_lama.erase(x)
		cb.set("sumber", {"jurus": x.id})
		var st: Variant = x.b.get("status", [])
		for m in s.hit.keys(): if is_instance_valid(m): for n: String in (st if st is Array else [st]): _status(m, n)
		if x.b.has("pecah") and not s.has_meta("anak"): _pecahan(x.id, s.p, s.dmg, int(x.b.pecah), s.hit)
		var lagi := 0
		if not s.hit.is_empty() and x.tembus > 0:      # menembus: peluru baru meneruskan jalannya
			x.tembus -= 1
			lagi = 1
		elif x.pantul > 0:
			x.pantul -= 1
			lagi = 2
		if lagi > 0:
			var arah: Vector2 = s.v.normalized()
			if lagi == 2:
				var ke = cb._targets("player").filter(func(m: Node2D) -> bool: return not s.hit.has(m) and m.hit_dist(s.p) < 140.0)
				if ke.is_empty(): continue
				arah = s.p.direction_to(ke[0].global_position)
			cb.shoot(s.kind, s.p + arah * 6.0, arah, s.dmg * 0.7, "player", true)
			var baru: Object = cb.shots[-1]
			baru.hit = s.hit.duplicate()
			baru.d = s.d
			_lama.append({"s": baru, "b": x.b, "id": x.id, "titik": baru.p, "tembus": x.tembus, "pantul": x.pantul})
			baru.set_meta("anak", true)
	cb.set("sumber", {})

func _pecahan(id: String, p: Vector2, dmg: float, n: int, kena := {}) -> void:
	for i in n:
		var a := Vector2.from_angle((i + randf() * 0.5) * TAU / n)
		cb.shoot({"api": "fireball", "es": "ice", "angin": "wind"}.get(id, "orb"), p + a * 6.0, a, dmg * 0.25, "player", true)
		var s: Object = cb.shots[-1]
		s.d = s.d.duplicate()
		s.d.boom *= 0.6
		s.d.life = 0.45
		s.hit = kena.duplicate()
		s.set_meta("anak", true)

# ================================================================ gambar
func _draw() -> void:
	for x in peluru:
		var dir := World.layar(x.v).angle()
		match x.j:
			"pedang":
				if x.has("tunggu"): dir = -PI / 2.0 + clampf(World.layar(x.geser).x * 0.02, -0.5, 0.5)
				draw_set_transform_matrix(World.tegak(_atas(x.p, x.z)) * Transform2D(dir, Vector2.ZERO))
				draw_texture(Art.tex("sword_fly", Vector2i(32, 12)), Vector2(-16, -6), Color(1.25, 1.3, 1.45))
			"batu": _batu(x)
	for x in benda:
		draw_set_transform_matrix(World.tegak(x.p))
		call("_g_" + x.j, x)
	draw_set_transform_matrix(Transform2D.IDENTITY)

static func _pudar(x: Dictionary, masuk := 0.12, keluar := 0.2) -> float: return minf(clampf((x.m - x.t) / masuk, 0.0, 1.0), clampf(x.t / keluar, 0.0, 1.0))
func _ruas(a: Array, w: Color, tutup := true) -> void:
	var q := PackedVector2Array(a)
	if tutup: q.append(q[0])
	draw_polyline(q, w, 1.0)

func _batu(x: Dictionary) -> void:
	draw_set_transform_matrix(World.tegak(x.p))
	var r: float = x.r
	var o := Vector2(0, -r * 0.85)
	draw_set_transform_matrix(World.tegak(x.p) * Transform2D(0.0, Vector2(1.0, 0.45), 0.0, Vector2.ZERO))
	draw_circle(Vector2.ZERO, r * 0.95, Color(0, 0, 0, 0.35))
	draw_set_transform_matrix(World.tegak(x.p))
	var tepi := PackedVector2Array()
	var isi := PackedVector2Array()
	for i in 12:
		var a := i * TAU / 12.0 + float(x.putar) * 0.5
		var k := r * (0.92 + 0.1 * sin(i * 2.7))
		tepi.append(o + Vector2.from_angle(a) * (k + 1.5))
		isi.append(o + Vector2.from_angle(a) * k)
	draw_colored_polygon(tepi, _w(P.TANAH, 0))
	draw_colored_polygon(isi, _w(P.DEBU, 1))
	draw_circle(o + Vector2(-r * 0.18, -r * 0.2), r * 0.66, _w(P.DEBU, 2))
	draw_circle(o + Vector2(-r * 0.3, -r * 0.34), r * 0.36, _w(P.DEBU, 3))
	var arah := World.layar(x.v).normalized()
	for i in 4:      # urat batu bergulir searah gerak
		var f := fposmod(float(x.putar) / TAU * 2.0 + i / 4.0, 1.0) * 2.0 - 1.0
		var q := o + arah * f * r * 0.85
		var w := arah.orthogonal() * sqrt(maxf(0.0, 1.0 - f * f)) * r * 0.55
		draw_line(q - w, q + w * 0.4, _w(P.TANAH, 1), 1.0)
		draw_line(q + w * 0.4, q + w * 0.7 + arah * 3.0, _w(P.EMAS, 3), 1.0)

func _g_peti(x: Dictionary) -> void:
	var a := _pudar(x, 0.1, 0.01)
	var h := maxf(6.0, x.h * a)      # lebih pendek dari ini bidangnya menyilang diri sendiri dan gagal digambar
	var w: float = x.w
	var goyang := sin(x.t * 60.0) * (1.0 if x.t < 0.35 else 0.0)
	draw_set_transform_matrix(World.tegak(x.p) * Transform2D(0.0, Vector2(goyang, 3)))
	var depan := [Vector2(-w, -3), Vector2(-w * 0.55, 3), Vector2(w * 0.55, 3), Vector2(w, -3), Vector2(w * 0.8, -h * 0.82), Vector2(0, -h - 5), Vector2(-w * 0.8, -h * 0.82)]
	draw_colored_polygon(PackedVector2Array(depan), _w(x.pal, 2, 0.5))
	draw_colored_polygon(PackedVector2Array([Vector2(-w, -3), Vector2(-w * 0.55, 3), Vector2(-w * 0.4, -h * 0.75), Vector2(-w * 0.8, -h * 0.82)]), _w(x.pal, 4, 0.55))
	draw_colored_polygon(PackedVector2Array([Vector2(w, -3), Vector2(w * 0.55, 3), Vector2(w * 0.4, -h * 0.75), Vector2(w * 0.8, -h * 0.82)]), _w(x.pal, 1, 0.55))
	_ruas(depan, _w(x.pal, 4))
	for s: int in [-1, 1]: draw_line(Vector2(w * 0.55 * s, 3), Vector2(w * 0.4 * s, -h * 0.75), _w(x.pal, 3, 0.9), 1.0)
	draw_polyline(PackedVector2Array([Vector2(-w * 0.8, -h * 0.82), Vector2(-w * 0.4, -h * 0.75), Vector2(w * 0.4, -h * 0.75), Vector2(w * 0.8, -h * 0.82)]), _w(x.pal, 5), 1.0)
	draw_line(Vector2(-w * 0.2, -h * 0.65), Vector2(-w * 0.32, -h * 0.25), _w(x.pal, 5, 0.9), 1.0)
	if x.t < 0.5: draw_polyline(PackedVector2Array([Vector2(w * 0.1, -h), Vector2(-w * 0.1, -h * 0.7), Vector2(w * 0.25, -h * 0.45), Vector2(0, -h * 0.15)]), _w(x.pal, 5), 1.0)

func _g_cermin(x: Dictionary) -> void:
	var a := _pudar(x)
	for i in x.n:
		var s: float = _jam * 2.4 + i * TAU / x.n
		var q := Vector2(cos(s) * 27.0, sin(s) * 13.0 - 15.0 + sin(_jam * 3.0 + i) * 2.0)
		var w := 6.0 * (0.35 + 0.65 * absf(sin(s)))      # menyamping saat di tepi
		var k := [q + Vector2(0, -12), q + Vector2(w, -6), q + Vector2(w, 6), q + Vector2(0, 12), q + Vector2(-w, 6), q + Vector2(-w, -6)]
		var terang := 1.0 if sin(s) > 0.0 else 0.55      # yang di belakang lebih redup
		draw_colored_polygon(PackedVector2Array(k), _w(P.HANGUS if i % 2 else P.ES3, 0 if i % 2 else 1, 0.75 * a * terang))
		_ruas(k, _w(x.pal, 4, a * terang))
		draw_line(q + Vector2(-w * 0.5, 4), q + Vector2(w * 0.5, -6), _w(x.pal, 5, a * terang), 1.0)

func _g_tempurung(x: Dictionary) -> void:
	var a := _pudar(x, 0.2, 0.1)
	if a < 0.05: return
	var sisa: float = x.get("sisa", 1.0)
	var o := Vector2(0, -15)
	for b in 3:
		for i in 6:      # lempeng segi enam menyusun kubah
			var s := _jam * 0.35 + (i + b * 0.5) * TAU / 6.0
			if sin(s) < -0.25: continue
			var naik := b * 0.5
			var q := o + Vector2(cos(s) * 25.0 * cos(naik), 12.0 + sin(s) * 6.0 - sin(naik) * 34.0)
			var w := 8.5 * (0.4 + 0.6 * absf(sin(s))) * (1.0 - b * 0.15) * a
			var k := []
			for j in 6: k.append(q + Vector2(cos(j * TAU / 6.0) * w, sin(j * TAU / 6.0) * 7.5 * a))
			var retak := sisa < 0.66 and (i + b) % 3 == 0 or sisa < 0.33 and (i + b) % 2 == 0
			draw_colored_polygon(PackedVector2Array(k), _w(P.TANAH, 1 if retak else 2, 0.55))
			_ruas(k, _w(x.pal, 3 if retak else 4, 0.95))
			if retak: draw_line(k[1], k[4], _w(P.EMAS, 5), 1.0)

func _g_lonceng(x: Dictionary) -> void:
	var a := _pudar(x, 0.15, 0.12)
	var isi: float = x.get("isi", 0.0)
	var kena: float = x.get("kena", 0.0)
	draw_set_transform_matrix(World.tegak(x.p) * Transform2D(sin(kena * 70.0) * kena * 0.35, Vector2(0, 4)))
	var badan := PackedVector2Array()
	for i in 9:      # garis luar lonceng dari bahu ke bibir
		var t := i / 8.0
		badan.append(Vector2(-(9.0 + 12.0 * pow(t, 0.55) + 4.0 * smoothstep(0.8, 1.0, t)), -44.0 + 44.0 * t))
	for i in range(8, -1, -1): badan.append(badan[i] * Vector2(-1, 1))
	draw_colored_polygon(badan, _w(x.pal, 2, (0.22 + 0.25 * isi + kena) * a))
	draw_polyline(badan, _w(x.pal, 4, a), 1.0)
	for s in 3:
		var y: float = [-34.0, -20.0, -7.0][s]
		var w: float = [16.0, 19.5, 22.0][s]
		draw_arc(Vector2(0, y - 5.0), w, 0.35, PI - 0.35, 14, _w(x.pal, 3, 0.8 * a), 1.0)
	for i in 5:      # aksara yang menyala menurut luka tersimpan
		var q := Vector2(sin(_jam * 0.9 + i * TAU / 5.0) * 18.0, -16.0)
		if cos(_jam * 0.9 + i * TAU / 5.0) > -0.2: draw_rect(Rect2(q - Vector2(2, 3), Vector2(4, 6)), _w(x.pal, 5 if i / 5.0 < isi else 3, a), i / 5.0 < isi)
	draw_arc(Vector2(0, -46), 4.0, PI, TAU, 8, _w(x.pal, 5, a), 2.0)
	draw_line(Vector2(-25, 0), Vector2(25, 0), _w(x.pal, 5, a), 1.0)

func _g_kipas(x: Dictionary) -> void:
	var buka := clampf((x.m - x.t) / 0.16, 0.0, 1.0) * clampf(x.t / 0.1, 0.0, 1.0)
	var arah := World.layar(x.dir).angle()
	var o := Vector2(0, -11)
	var r: float = x.r * 0.85
	var n := 9
	var lebar := 1.15 * buka
	for i in n:
		var a0 := arah + lerpf(-lebar, lebar, float(i) / n)
		var a1 := arah + lerpf(-lebar, lebar, float(i + 1) / n)
		var p0 := Vector2.from_angle(a0) * Vector2(1, 0.8)
		var p1 := Vector2.from_angle(a1) * Vector2(1, 0.8)
		if buka > 0.05: draw_colored_polygon(PackedVector2Array([o + p0 * r * 0.35, o + p0 * r, o + p1 * r * 1.03, o + p1 * r * 0.35]), _w(x.pal, 2 if i % 2 else 3, 0.5))
		draw_line(o + p0 * 6.0, o + p0 * r, _w(x.pal, 4), 1.0)
		if buka > 0.9: draw_line(o + p0 * r, o + p1 * r * 1.03, _w(x.pal2, 4), 2.0)
	draw_line(o + Vector2.from_angle(arah + lebar) * Vector2(1, 0.8) * 6.0, o + Vector2.from_angle(arah + lebar) * Vector2(1, 0.8) * r, _w(x.pal, 4), 1.0)
	if buka > 0.9:      # bulan di tengah kain
		var b := o + Vector2.from_angle(arah) * Vector2(1, 0.8) * r * 0.68
		draw_circle(b, 7.0, _w(P.EMAS, 5, 0.9))
		draw_circle(b + Vector2(2.5, -1.5), 5.5, _w(x.pal, 2, 0.9))
	draw_circle(o, 2.5, _w(P.EMAS, 4))

func _g_busur(x: Dictionary) -> void:
	var t := clampf((x.m - x.t) / float(x.tarik), 0.0, 1.0)
	var a := clampf(x.t / 0.15, 0.0, 1.0)
	draw_set_transform_matrix(World.tegak(x.p + World.naik(Vector2(0, -12)) + x.dir * 9.0) * Transform2D(World.layar(x.dir).angle(), Vector2.ZERO))
	var tarik := 12.0 * t if x.t > 0.18 else 0.0
	draw_arc(Vector2(-12, 0), 22.0, -1.0, 1.0, 16, _w(x.pal, 2, a), 4.0)
	draw_arc(Vector2(-12, 0), 22.0, -1.0, 1.0, 16, _w(x.pal, 4, a), 2.0)
	for s: int in [-1, 1]: draw_line(Vector2(0, 18.5 * s), Vector2(-tarik, 0), _w(x.pal, 5, a), 1.0)
	if x.t > 0.18:
		draw_line(Vector2(-tarik, 0), Vector2(22 - tarik * 0.4, 0), _w(x.pal, 5), 2.0)
		draw_circle(Vector2(22 - tarik * 0.4, 0), 2.0 + 3.0 * t, _w(x.pal, 5, 0.9))

func _tombaknya(pal: int, pal2: int, p: float, a := 1.0) -> void:      # ujung di (0,0), batang ke arah -x
	draw_line(Vector2(-p, 0), Vector2(-9, 0), _w(P.HANGUS, 0, a), 3.0)
	draw_line(Vector2(-p, 0), Vector2(-9, 0), _w(P.TANAH, 2, a), 1.0)
	draw_colored_polygon(PackedVector2Array([Vector2(1, 0), Vector2(-7, -3.5), Vector2(-12, 0), Vector2(-7, 3.5)]), _w(P.BAJA, 3, a))
	draw_line(Vector2(0, 0), Vector2(-11, 0), _w(pal, 5, a), 1.0)
	draw_line(Vector2(-13, -3), Vector2(-17, 3), _w(pal2 if pal2 != P.AIR else P.DARAH, 2, a), 3.0)

func _g_tombak(x: Dictionary) -> void:
	draw_set_transform_matrix(World.tegak(x.p + World.naik(Vector2(0, -10)) + x.dir * 34.0) * Transform2D(World.layar(x.dir).angle(), Vector2.ZERO))
	_tombaknya(x.pal, x.pal2, 52.0, clampf(x.t / 0.12, 0.0, 1.0))
	for s: int in [-1, 1]: for k in 3: draw_arc(Vector2(-14 - k * 9, 0), 10.0 + k * 5.0, s * 0.15 if s > 0 else -1.1, 1.1 if s > 0 else -0.15, 8, _w(x.pal, 4 - k, 0.8 - k * 0.2), 2.0 - k * 0.5)

func _g_jatuh(x: Dictionary) -> void:
	var u: float = x.m - x.t
	var tinggi := 170.0 * (1.0 - clampf(u / x.jatuh, 0.0, 1.0))
	draw_set_transform_matrix(World.tegak(x.p) * Transform2D(PI / 2.0 + 0.1 * sin(x.p.x), Vector2(0, 3.0 - tinggi)))
	if tinggi > 0.0: draw_line(Vector2(-60, 0), Vector2(-150, 0), _w(x.pal, 4, 0.6), 2.0)
	_tombaknya(x.pal, x.pal2, x.h, clampf(x.t / 0.3, 0.0, 1.0))

func _g_panah(x: Dictionary) -> void:
	var u: float = x.m - x.t
	var tinggi := 190.0 * (1.0 - clampf(u / x.jatuh, 0.0, 1.0))
	var a := clampf(x.t / 0.3, 0.0, 1.0)
	draw_set_transform_matrix(World.tegak(x.p) * Transform2D(PI / 2.0 + 0.25 + x.miring, Vector2(tinggi * 0.25, -tinggi)))
	if tinggi > 0.0: draw_line(Vector2(-22, 0), Vector2(-95, 0), _w(x.pal, 4, 0.6), 2.0)
	draw_line(Vector2(-24, 0), Vector2.ZERO, _w(x.pal, 5, a), 2.0)
	for s: int in [-1, 1]: draw_line(Vector2(-26, 4 * s), Vector2(-18, 0), _w(P.BAJA, 4, a), 2.0)

func _g_nada(x: Dictionary) -> void:
	var t := clampf(1.0 - (x.t - 0.04) / 0.16, 0.0, 1.0)
	for k in 5:      # lengkung dari satu musuh ke berikutnya, dengan bayangan nada di belakangnya
		var u := t - k * 0.07
		if u < 0.0: break
		draw_set_transform_matrix(World.tegak((x.dari as Vector2).lerp(x.ke, u)))
		var o := Vector2(0, -10.0 - sin(u * PI) * 24.0)
		var a := 1.0 - k * 0.2
		draw_circle(o, 6.0 - k * 0.8, _w(x.pal, 3 if k else 5, a))
		if k == 0:
			draw_line(o + Vector2(5, 0), o + Vector2(5, -16), _w(x.pal, 5), 2.0)
			draw_line(o + Vector2(5, -15), o + Vector2(12, -10), _w(x.pal, 5), 3.0)

func _g_melodi(x: Dictionary) -> void:
	var a := _pudar(x, 0.3, 0.4)
	draw_set_transform_matrix(World.tegak(_aku(x.p)))
	for g in 5:      # lima senar melingkar
		var q := PackedVector2Array()
		for i in 25:
			var s := i * TAU / 24.0
			q.append(Vector2(cos(s), sin(s) * 0.5) * (30.0 + g * 3.0) + Vector2(0, sin(s * 3.0 + _jam * 4.0) * 4.0 - 6.0))
		draw_polyline(q, _w(x.pal, 2 + g % 3, 0.55 * a), 1.0)
	for i in 6:
		var s := _jam * 1.3 + i * TAU / 6.0
		var o := Vector2(cos(s), sin(s) * 0.5) * 36.0 + Vector2(0, sin(s * 3.0 + _jam * 4.0) * 4.0 - 8.0)
		var w := _w(x.pal2 if i % 2 else x.pal, 5, a)
		draw_circle(o, 2.5, w)
		draw_line(o + Vector2(2, 0), o + Vector2(2, -9), w, 1.0)
		if i % 2: draw_line(o + Vector2(2, -9), o + Vector2(6, -6), w, 1.0)

func _g_lentera(x: Dictionary) -> void:
	var a := _pudar(x, 0.4, 0.05)
	for i in x.n:
		var q: Vector2 = x.p + Vector2.from_angle(i * TAU / x.n + _jam * 0.5) * float(x.r) * a
		draw_set_transform_matrix(World.tegak(q))
		_satu_lentera(Vector2(0, -12.0 - sin(_jam * 2.5 + i) * 2.0), x.pal, a, 1.0 + (0.4 * sin(_jam * 30.0) if x.t < 0.5 else 0.0))

func _satu_lentera(o: Vector2, pal: int, a: float, terang := 1.0) -> void:
	draw_circle(o, 9.0, _w(pal, 3, 0.2 * a * terang))
	draw_rect(Rect2(o + Vector2(-4, -6), Vector2(8, 11)), _w(pal, 1, a))
	draw_rect(Rect2(o + Vector2(-3, -5), Vector2(6, 9)), _w(pal, 3, a))
	draw_rect(Rect2(o + Vector2(-1, -3), Vector2(2, 5)), _w(pal, 5, a * minf(terang, 1.0)))
	draw_line(o + Vector2(-5, -6), o + Vector2(5, -6), _w(pal, 0, a), 1.0)
	draw_line(o + Vector2(0, 5), o + Vector2(0, 9), _w(pal, 4, a), 1.0)

func _g_terbang(x: Dictionary) -> void:
	var u: float = x.m - x.t - x.tunda
	if u < 0.0: return
	_satu_lentera(Vector2(sin(u * 3.0 + x.p.x) * 4.0, -10.0 - u * float(x.naik)), x.pal, minf(clampf(u / 0.15, 0.0, 1.0), clampf(x.t / 0.4, 0.0, 1.0)))

func _g_sinar(x: Dictionary) -> void:
	var a := _pudar(x, 0.1, 0.18)
	if a < 0.05: return
	var o := Vector2(0, -11)
	var e: Vector2 = World.layar(x.ke - x.p) + Vector2(0, -9)
	var arah := (e - o).normalized()
	o += arah * 12.0
	var sisi := arah.orthogonal()
	var n := maxi(3, int(o.distance_to(e) / 9.0))
	for lapis in 4:
		var w: float = float(x.w) * [1.0, 0.74, 0.46, 0.2][lapis] * a
		var atas := PackedVector2Array()
		var bawah := PackedVector2Array()
		for i in n + 1:
			var t := float(i) / n
			var g := w * minf(1.0, 0.35 + t * 5.0) * (1.0 + 0.16 * sin(i * 1.3 - _jam * 38.0 + lapis))
			atas.append(o.lerp(e, t) + sisi * g)
			bawah.append(o.lerp(e, t) - sisi * g)
		bawah.reverse()
		draw_colored_polygon(atas + bawah, _w(x.pal, [1, 2, 4, 5][lapis], [0.45, 0.8, 0.95, 1.0][lapis] * a))
	for s: int in [-1, 1]:      # dua pita Qi melilit sinar
		var pita := PackedVector2Array()
		for i in n + 1: pita.append(o.lerp(e, float(i) / n) + sisi * s * sin(i * 0.55 - _jam * 22.0) * float(x.w) * 1.15 * a)
		draw_polyline(pita, _w(x.pal2, 4, 0.9 * a), 1.0)
