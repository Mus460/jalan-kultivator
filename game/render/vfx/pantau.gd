extends RefCounted
## Pengamat: membaca keadaan pemain, musuh, dan peluru tiap bingkai, lalu memanggil resep pada perubahannya.
## Sengaja membaca saja (tanpa kait di file lama), supaya aturan main tidak bergantung pada gambar.
const V := preload("res://render/vfx/vfx.gd")
const J := V.J
const B := V.B
const Aura := preload("res://render/aura.gd")
const Bos := preload("res://actors/musuh/bos_benua.gd")
const P := V.Pal
const L := V.L
const SERANG := {"orb": P.UNGU, "bola": P.API, "semprot": P.AIR, "semburan": P.AIR, "badai": P.PETIR, "banjir": P.AIR, "terjang": P.BAHAYA, "auman": P.UNGU}
enum { WINDUP = 3, ATTACK = 4 }

class Musuh:
	var st := -1
	var atk := ""
	var t := 0.0
	var flash := 0.0
	var z := 0.0
	var tanda: Array[int] = []
	var ikut := -1          # garis laju / semburan
	var kumpul: Array[int] = []
	var jejak := 0.0
	var redup := false

var v: V
var r: RefCounted
var cb: Node
var sim: Node
var _m := {}                # musuh -> Musuh
var _shot := {}             # peluru -> [slot, slot gema, tetes berikutnya, tingkat, palet]
var _atk := 0.0
var _dash := 0.0
var _hurt := 0.0
var _bayang := Vector2.INF
var _cd := {}
var _duduk := false
var _aura := -1
var _formasi := -1
var _urat := {}
var _terbang := false
var _ekor := -1
var _hp := 1.0
var _qi := 1.0
var _pil := Vector2i.ZERO
var _barang := 0
var _napas := 0.0
var _riak := 0.0
var _lava := 0.5

func _init(mesin: V) -> void:
	v = mesin
	r = v.resep
	cb = v.get_tree().get_first_node_in_group("combat")
	sim = v.get_tree().get_first_node_in_group("sim")
	Bus.enemy_killed.connect(_mati)

func langkah(dt: float) -> void:
	_pemain(dt)
	if cb: _tempur()
	_musuh(dt)
	_alam(dt)

# ---------------------------------------------------------------- pemain
func _pemain(dt: float) -> void:
	var pl := v.pl
	var p: Vector2 = pl.global_position
	if pl._atk_t > _atk + 0.05 and pl._atk_i == 2: r.himpun_pedang(0.14)
	_atk = pl._atk_t
	if r.nyala >= 0 and v.now - float(r.lepas_at.values().max()) < 0.42: v.geser(r.nyala, p + Vector2(0, 1.0 - float(pl.z)))
	else: r.nyala = -1
	if pl._dash_t > _dash + 0.05:
		r.melesat(pl._dash_dir)
		_bayang = Vector2.INF
	if pl._dash_t > 0.0 and (_bayang == Vector2.INF or p.distance_to(_bayang) > 13.0):
		_bayang = p
		r.bayang()
	if _dash > 0.0 and pl._dash_t <= 0.0: r.mendarat(pl._dash_dir)
	_dash = pl._dash_t
	if pl._hurt_t > _hurt + 0.05: r.terluka((pl.vel as Vector2).normalized(), "phys")
	_hurt = pl._hurt_t
	for id: String in pl.cooldowns:
		if GS.D.SKILLS.has(id) and float(pl.cooldowns[id]) > float(_cd.get(id, 0.0)) + 0.05: r.rapal(id)
	_cd = pl.cooldowns.duplicate()
	# pil: jumlah berkurang dan batangnya naik di bingkai yang sama
	var pil := Vector2i(GS.item_count("p_heal"), GS.item_count("p_qi"))
	var h := GS.hp / GS.max_hp()
	var q := GS.qi / GS.max_qi()
	if pil.x < _pil.x and h > _hp + 0.01: r.telan(P.JIWA)
	if pil.y < _pil.y and q > _qi + 0.01: r.telan(P.QI)
	_pil = pil
	r.langkah_ikut()
	_hp = h
	_qi = q
	_terbang_dan_duduk(dt, p)

func _terbang_dan_duduk(dt: float, p: Vector2) -> void:
	var pl := v.pl
	var c: int = r.RANAH[GS.realm()]
	var ranah := mini(GS.realm(), 7)      # hanya untuk ukuran; di atasnya aura tubuh yang berbicara
	var kaki := p + Vector2(0, 1)
	if pl.flying != _terbang:
		_terbang = pl.flying
		r.lepas_landas(_terbang)
		if _terbang: _ekor = v.muat(L.ATAS, J.KOMET, p, 6.0, 9999.0, P.QI if ranah < 2 else c, 0.0, 8.0, 4.0)
		else:
			v.usai(_ekor)
			_ekor = -1
	if _ekor >= 0:
		var laju: float = pl.vel.length()
		var a: float = pl.vel.angle() if laju > 20.0 else pl.facing.angle()
		v.pindah(_ekor, p + Vector2(0, 1.0 - float(pl.z)) - Vector2.from_angle(a) * 12.0, 4.0 + 0.5 * ranah, a, clampf(laju * 0.32, 1.0, 58.0), 4.0)
		_riak -= dt
		if _riak <= 0.0 and laju > 60.0:
			_riak = 0.07
			v.riak(p, 7.0, 0.7)
			if ranah >= 2: v.butir(B.KEDIP, p - Vector2.from_angle(a) * 26.0 + v.fx._disc(4.0), float(pl.z), Vector2.ZERO, 0.0, 0.5, c, 2.0, 0.0)
	if pl.meditating != _duduk:
		_duduk = pl.meditating
		if _duduk:      # makin tinggi ranah, makin tinggi nyala dan lebar formasinya
			_formasi = v.muat(L.TANDA, J.FORMASI, kaki, 38.0 + 5.0 * ranah, 9999.0, r.AKAR[GS.root_element], 0.0, 0.5, 0.95)
			_aura = v.muat(L.ATAS, J.AURA, kaki, 42.0 + 6.0 * ranah, 9999.0, c, 0.0, 12.0 + ranah, 0.55 + 0.1 * ranah)
			for k: Vector2 in World.crystals:
				var ke := k + World.naik(Vector2(0, -14)) - (p + World.naik(Vector2(0, -14)))
				if ke.length() < 96.0: _urat[k] = v.muat(L.ATAS, J.URAT, p + World.naik(Vector2(0, -14)), ke.length(), 9999.0, P.QI, ke.angle())
		else:
			v.usai(_formasi, 0.4)
			v.usai(_aura, 0.4)
			for k in _urat: v.usai(_urat[k], 0.3)
			_urat.clear()
			v.muat(L.ATAS, J.GELOMBANG, kaki, 28.0, 0.3, c, 0.0, 0.5, 2.0)
	_napas -= dt
	if _napas > 0.0 or pl.dead: return
	if _duduk:          # napas 5 detik (meditate_loop): butir ditarik masuk, bukan disembur
		_napas = 0.14
		var a := randf() * TAU
		var jauh := 34.0 + 4.0 * ranah
		v.butir(B.BARA, kaki + Vector2.from_angle(a) * jauh * v.pipih(0.5), randf_range(0, 6), -Vector2.from_angle(a) * jauh * 1.1 * v.pipih(0.5), randf_range(16, 34), 1.1, c if randf() < 0.6 else r.AKAR[GS.root_element], 2.0 if randf() < 0.35 else 1.0, 0.0, 1.0)
		for k: Vector2 in _urat:
			if randf() < 0.3: v.butir(B.KEDIP, k + v.fx._disc(8.0), randf_range(8, 30), Vector2.ZERO, 14.0, 0.7, P.QI, 3.0, 0.0)
	elif ranah > 0:     # wibawa: beberapa butir saja, bentuknya ada di render/aura.gd
		_napas = 0.75 / ranah
		v.butir(B.BARA, kaki + v.fx._disc(11.0), 1.0 + float(pl.z), Vector2.ZERO, randf_range(16, 30), 1.0, c, 1.0, 0.0, 0.5)

# ---------------------------------------------------------------- tebasan, peluru, tanda, barang
func _tempur() -> void:
	for s: Dictionary in cb._slashes:
		if s.t > 0.05: continue
		var dir := Vector2.from_angle(s.a)
		var jangkau: float = s.k * 30.0
		r.tebas(s.p - dir * jangkau * 0.3 + Vector2(0, 9), dir, jangkau, 2 if s.h else (1 if s.f else 0), s.f)
		_kena_pedang = 0.084 if s.h else (0.045 if s.f else 0.035)
	cb._slashes.clear()
	var n: int = cb.drops.size()
	if n > _barang:
		for i in range(_barang, n):
			if cb.drops[i].magnet: r.panen(cb.drops[i].p, cb.drops[i].id)
	_barang = n
	for m: Dictionary in cb.marks:
		var milik: bool = not GS.tribulation and v.now - float(r.lepas_at.get("petir", -9.0)) < 0.3
		if not m.has("vfx"):
			m.vfx = v.muat(L.TANDA, J.TANDA, m.p, m.r, m.t, P.PETIR if milik else P.BAHAYA, 0.0, 0.0, 2.0)
			var g: int = r.tingkat("petir") if milik else 1
			m.kum = v.muat(L.ATAS, J.KUMPUL, m.p, float(m.r) * 1.5, m.t, r.pal("petir", g), 0.0, 5.0, 10.0)
			if not milik and GS.tribulation:     # terkunci 0,38 detik sebelum sambaran
				m.kunci = v.muat(L.ATAS, J.KILAP, m.p, 26.0, 0.34, P.PETIR3, 0.0, 0.0, 0.0, maxf(0.0, m.t - 0.41))
			v.muat(L.ATAS, J.PETIR, m.p, 300.0, 0.1, P.PETIR, r.langit(), 0.5, 0.0, maxf(0.0, m.t - 0.1))      # lidah perintis
		else:
			v.pindah(m.vfx, m.p, m.r, 0.0, 0.0, 2.0)
			v.pindah(m.kum, m.p, float(m.r) * 1.5, 0.0, 5.0, 10.0)
			if m.has("kunci"): v.pindah(m.kunci, m.p, 26.0)
	var ada := {}
	for s: Object in cb.shots:
		if s.dead: continue
		ada[s] = true
		var d: Array = _shot.get(s, [])
		if d.is_empty():
			d = _peluru_baru(s)
			_shot[s] = d
		_peluru(s, d)
	for s in _shot.keys():
		if ada.has(s): continue
		v.usai(_shot[s][0])
		v.usai(_shot[s][1])
		_shot.erase(s)

const GAYA := {"fireball": 0, "ice": 1, "orb": 2, "water": 3, "panah": 4}
func _peluru_baru(s: Object) -> Array:
	var el: String = {"fireball": "api", "ice": "es", "wind": "angin", "orb": "phys", "water": "air", "panah": "phys"}[s.kind]
	var g: int = r.tingkat(el) if s.own == "player" and GS.skills.has(el) else 1
	var c: int = P.UNGU if s.kind == "orb" else r.pal(el, g)
	var at: Vector2 = s.p + World.naik(Vector2(0, -s.z))
	var a: float = s.v.angle()
	var id := v.muat(L.ATAS, J.BILAH, at, 15.0, 9.0, c, a) if s.kind == "wind" else v.muat(L.ATAS, J.KOMET, at, 6.0, 9.0, c, a, 16.0, GAYA[s.kind])
	var gema := v.muat(L.ATAS, J.BILAH, at, 10.0, 9.0, c, a) if s.kind == "wind" and g >= 2 else -1
	if s.own == "enemy": v.muat(L.ATAS, J.BINTANG, at, 12.0, 0.18, c, a, 0.6, 7.0)
	return [id, gema, 0.0, g, c]

func _peluru(s: Object, d: Array) -> void:
	var at: Vector2 = s.p + World.naik(Vector2(0, -s.z))
	var a: float = s.v.angle()
	var g: int = d[3]
	if d[0] < 0: return
	if s.kind == "wind":
		v.pindah(d[0], at, 15.0 + 1.5 * (g - 1), a)
		if d[1] >= 0: v.pindah(d[1], at - Vector2.from_angle(a) * 17.0, 11.0, a)
		if s.t >= d[2]:
			d[2] = s.t + 0.05
			v.riak(s.p, 9.0, 1.1)
			if not r.basah(s.p): v.muat(L.TANAH, J.NODA, s.p, 11.0, 1.4, P.ANGIN, a, 3.0)
		return
	var jari: float = {"fireball": 5.5 + 1.1 * g, "ice": 6.5, "orb": 4.5, "water": 5.0, "panah": 3.0}[s.kind]
	v.pindah(d[0], at, jari, a, {"fireball": 15.0 + 7.0 * g, "ice": 16.0, "orb": 14.0, "water": 15.0, "panah": 18.0}[s.kind], GAYA[s.kind])
	if s.t < d[2]: return
	d[2] = s.t + 0.045
	var balik: Vector2 = -s.v * 0.12
	match s.kind:
		"fireball":
			for i in g: v.butir(B.BARA, s.p + v.fx._disc(4.0), s.z, balik + v.fx._disc(18.0), randf_range(5, 25), 0.55, d[4], 2.0 if i == 0 else 1.0, 0.0)
		"ice": v.butir(B.KEDIP, s.p, s.z, balik, -8.0, 0.4, d[4], 2.0, 0.0)
		"orb": v.butir(B.BARA, s.p, s.z, balik, 0.0, 0.4, d[4], 1.0, 0.0)
		"water": v.butir(B.TETES, s.p, s.z, balik * 2.0 + v.fx._disc(20.0), 20.0, 0.6, P.AIR, 1.0)

# ---------------------------------------------------------------- musuh
var _kena_pedang := 0.0

func _musuh(dt: float) -> void:
	var mgr := v.get_node_or_null("../Entities/Enemies")
	if mgr == null: return
	var paling := 0.0
	for e in mgr.list:                      # tanpa tipe: daftar bisa berisi musuh yang baru dibebaskan
		if not is_instance_valid(e) or not e.visible: continue
		var m: Musuh = _m.get(e)
		if m == null:
			m = Musuh.new()
			_m[e] = m
			if (e is Bos or (e.is_boss and e.laku == "rogue")) and e.level >= 9 and not e.has_node("AuraTubuh"):      # bos berwujud orang memancarkan ranahnya
				Aura.pasang(e, GS.D.Ranah.undak_aura(e.level), e._warna() if e is Bos else e.ELEM_COL.get(e.elemen, Color("b9a2ff")))
		if e.dead:
			_bersih(m)
			continue
		if e._flash > m.flash + 0.05 and v.view.grow(20.0).has_point(e.global_position):
			var dir: Vector2 = (e.vel as Vector2).normalized() if e.vel.length() > 8.0 else v.pl.global_position.direction_to(e.global_position)
			var pedang := _kena_pedang > 0.0
			var el := "phys" if pedang else _unsur(e)
			r.kena(e, dir, el, _kena_pedang > 0.08)
			paling = maxf(paling, _kena_pedang if pedang else {"petir": 0.066, "api": 0.05}.get(el, 0.033))
		m.flash = e._flash
		if e.state != m.st or e.atk != m.atk or e.t > m.t + 0.05: _ganti(e, m)
		m.t = e.t
		if not m.tanda.is_empty(): _geser(e, m)
		if e.state == ATTACK: _serang(e, m, dt)
		if m.z > 0.5 and e.z <= 0.0: r.asap(e.global_position, e.radius * 0.8, P.DEBU, 2, 0.5)
		m.z = e.z
	if paling > 0.0: v.henti(paling)
	_kena_pedang = 0.0
	if Engine.get_process_frames() % 15 == 0:
		for e in _m.keys():
			if not is_instance_valid(e):
				_bersih(_m[e])
				_m.erase(e)

## Unsur serangan terakhir ditebak dari jurus yang baru dilepas.
func _unsur(e: Node2D) -> String:
	if e.freeze_t > 0.0: return "es"
	var baru := "phys"
	var kapan := v.now - 1.2
	for id: String in r.lepas_at:
		if r.lepas_at[id] > kapan:
			kapan = r.lepas_at[id]
			baru = id
	return baru

func _bersih(m: Musuh) -> void:
	for i in m.tanda: v.usai(i)
	for i in m.kumpul: v.usai(i)      # ancang-ancang yang diputus ikut padam
	m.tanda.clear()
	m.kumpul.clear()
	v.usai(m.ikut)
	m.ikut = -1

func _ganti(e: Node2D, m: Musuh) -> void:
	var lama := m.st
	m.st = e.state
	m.atk = e.atk
	if e.state == ATTACK and e.atk == "lompat" and not m.tanda.is_empty():
		_mulai(e, m)                        # satu lingkaran mengisi dari ancang-ancang sampai mendarat
		return
	_bersih(m)
	if not v.view.grow(60.0).has_point(e.global_position): return
	if e.state == WINDUP: _ancang(e, m)
	elif e.state == ATTACK and lama == WINDUP: _mulai(e, m)
	if not e._tele.is_empty():
		var sisa: float = e.t + (0.904 if e.atk == "lompat" else 0.0)
		for i in (e._tele.at.size() if e._tele.type == "circle" else 1):
			m.tanda.append(v.muat(L.TANDA, J.TANDA, e.position, 10.0, sisa, P.BAHAYA, 0.0, 0.0, 0.0))
		_geser(e, m)

func _geser(e: Node2D, m: Musuh) -> void:
	var g: Dictionary = e._tele
	if g.is_empty():
		_bersih(m)
		return
	match g.type:
		"line": v.pindah(m.tanda[0], e.position, g.len, e.aim.angle(), g.w, 0.0)
		"cone": v.pindah(m.tanda[0], e.position, g.r, e.aim.angle(), g.ang, 1.0)
		"circle":
			for i in mini(m.tanda.size(), g.at.size()): v.pindah(m.tanda[i], g.at[i], g.r, 0.0, 0.0, 2.0)

## Ancang-ancang khas tiap serangan; semua berakhir tepat saat serangan mulai.
func _ancang(e: Node2D, m: Musuh) -> void:
	var p := e.global_position
	var t: float = e.t
	var tinggi := float(e.d.tex.y)
	var depan: Vector2 = p + e.face * (float(e.radius) + 3.0) + World.naik(Vector2(0, -11))
	# kilau merah = arah terkunci (sisa 45%), isyarat kedua yang sama untuk semua musuh
	v.muat(L.ATAS, J.KILAP, p + Vector2(e.face.x * tinggi * 0.32, -tinggi * 0.72), 11.0 if not e.is_boss else 20.0, 0.2, P.BAHAYA, 0.0, 0.0, 0.0, t * 0.55)
	match e.atk:
		"orb", "bola", "semprot": m.kumpul.append(v.muat(L.ATAS, J.KUMPUL, depan, 21.0, t, SERANG[e.atk], 0.0, 5.0, 9.0))
		"jurus": m.kumpul.append(v.muat(L.ATAS, J.KUMPUL, p + e.face * 8.0 + World.naik(Vector2(0, -14)), 25.0, t, r.AKAR[e._skill], 0.0, 6.0, 11.0))
		"pil": m.kumpul.append(v.muat(L.ATAS, J.AURA, p, 40.0, t + 0.2, P.JIWA, 0.0, 9.0, 0.8))
		"seruduk":                          # dua garukan kaki di 120 dan 400 md
			for w: float in [0.12, 0.4]: v.muat(L.BAWAH, J.ASAP, p - e.face * 11.0, 9.0, 0.4, P.DEBU, 0.0, 7.0, 0.0, w, 1.0, 0.9)
			v.pancar(4, B.KEPING, p - e.face * 9.0, 1.0, P.DEBU, (-e.face).angle(), 0.5, 80.0, 80.0, 0.7, 2.0, 330.0, 1.2, 0.4)
		"hantam":                           # kerikil terangkat, tenaga terkumpul di kedua tinju
			m.kumpul.append(v.muat(L.ATAS, J.KUMPUL, p + World.naik(Vector2(0, -34)), 34.0, t, P.TANAH, 0.0, 7.0, 13.0))
			v.pancar(9, B.BARA, p, 0.0, P.DEBU, 0.0, PI, 26.0, 34.0, t, 2.0, 0.0, 0.8)
		"terjang":
			if e.laku == "naga": m.kumpul.append(v.muat(L.ATAS, J.KUMPUL, e._mouth(), 44.0, t, P.BAHAYA, 0.0, 9.0, 16.0))
			else: m.kumpul.append(v.muat(L.ATAS, J.AURA, p, 40.0, t, P.API, 0.0, 10.0, 1.0))
		"auman":
			m.kumpul.append(v.muat(L.ATAS, J.KUMPUL, p + Vector2(e.face.x * 22.0, -28), 52.0, t - 0.18, P.UNGU, 0.0, 9.0, 18.0))
			for i in 3: v.muat(L.ATAS, J.GELOMBANG, p + Vector2(e.face.x * 22.0, -28), 90.0 + 30.0 * i, 0.6, P.UNGU, 0.0, 0.8, 4.0, t - 0.2 + 0.13 * i)
			v.kejut(p + World.naik(Vector2(0, -20)), 180.0, 3.4, 0.6, t - 0.15)
		"lompat": v.muat(L.BAWAH, J.GELOMBANG, p, 40.0, 0.3, P.DEBU, 0.0, 0.55, 5.0, t)
		"cakar": m.kumpul.append(v.muat(L.ATAS, J.KUMPUL, depan, 32.0, t, P.UNGU, 0.0, 5.0, 10.0))
		"semburan": m.kumpul.append(v.muat(L.ATAS, J.KUMPUL, e._mouth(), 52.0, t, P.AIR, 0.0, 10.0, 20.0))
		"badai":
			m.kumpul.append(v.muat(L.ATAS, J.KUMPUL, e._mouth(), 90.0, t, P.PETIR, 0.0, 12.0, 26.0))
			for i in 4: v.muat(L.ATAS, J.PETIR, e._mouth() + v.fx._disc(16.0), 54.0, 0.18, P.PETIR, randf() * TAU, 0.7, 2.0, t * (0.35 + 0.17 * i))
		"banjir":
			for s: Vector2 in e._spots:     # air mendidih makin tinggi di titik yang akan meledak
				for i in 3: v.muat(L.ATAS, J.MAHKOTA, s + v.fx._disc(14.0), 7.0 + 3.0 * i, 0.34, P.AIR, 0.0, 0.8, 0.0, t * (0.2 + 0.26 * i))

func _mulai(e: Node2D, m: Musuh) -> void:
	var p := e.global_position
	var a: float = e.aim.angle()
	match e.atk:
		"terkam", "gigit", "seruduk", "terjang":
			var c: int = {"icewolf": P.ES, "firespirit": P.API, "wolfking": P.UNGU, "naga": P.AIR, "snake": P.AIR}.get(e.laku, P.DEBU)
			m.ikut = v.muat(L.ATAS if c != P.DEBU else L.BAWAH, J.KOMET, p, e.radius * 0.9, 3.0, c, a, 30.0, 4.0)
			r.asap(p - e.aim * 6.0, e.radius, P.DEBU, 2, 0.5)
		"tebas": v.muat(L.ATAS, J.BUSUR, p + World.naik(Vector2(0, -10)), 34.0, 0.2, P.DARAH, a, 0.0, 1.0 if e._combo % 2 == 0 else -1.0)
		"tanduk": v.muat(L.ATAS, J.BUSUR, p + World.naik(Vector2(0, -6)), 30.0, 0.2, P.DEBU, a, 0.0, -1.0)
		"cakar":                            # tiga goresan sejajar, luar lebih dulu
			for i in 3: v.muat(L.ATAS, J.BUSUR, p + World.naik(Vector2(0, -12)), 60.0 - 11.0 * i, 0.24, P.UNGU, a, 0.0, 1.0, 0.018 * i)
			v.tendang(e.aim, 2.0)
		"semburan": m.ikut = v.muat(L.ATAS, J.SEMBUR, e._mouth(), 168.0, 1.6, P.AIR, a, 0.16)
		"lompat": r.asap(p, 30.0, P.DEBU, 5, 0.7)
		"badai":
			v.muat(L.ATAS, J.GELOMBANG, p, 170.0, 0.7, P.PETIR, 0.0, 0.6, 8.0)
			v.kejut(p, 240.0, 4.0, 0.7)
			v.kilat(0.6)

func _serang(e: Node2D, m: Musuh, dt: float) -> void:
	var p := e.global_position
	if m.ikut >= 0:
		if e.atk == "semburan": v.pindah(m.ikut, e._mouth(), 168.0, e.face.angle(), 0.16)
		else: v.pindah(m.ikut, p + World.naik(Vector2(0, -float(e.radius) * 0.8 - e.z)) - e.aim * float(e.radius), e.radius, e.aim.angle(), clampf(e.vel.length() * 0.13, 4.0, 52.0), 4.0)
	m.jejak -= dt
	if m.jejak > 0.0: return
	m.jejak = 0.125
	match e.atk:
		"seruduk": v.muat(L.BAWAH, J.ASAP, p - e.aim * 8.0, 10.0, 0.5, P.DEBU, 0.0, 8.0, 0.0, 0.0, 1.0, 0.9)      # derap tiap 125 md
		"terjang":
			if e.laku == "naga":
				v.muat(L.ATAS, J.MAHKOTA, p, 30.0, 0.55, P.AIR, 0.0, 1.0)
				v.riak(p, 20.0, 2.0)
			else: v.pancar(5, B.BARA, p, 8.0, P.API, (-e.aim).angle(), 0.6, 60.0, 40.0, 0.7, 2.0, 0.0)
		"semburan":
			m.jejak = 0.06
			v.pancar(4, B.TETES, e._mouth() + e.face * randf_range(40.0, 150.0), 8.0, P.AIR, e.face.angle(), 0.5, 120.0, 90.0, 0.7, 2.0)

func _mati(jenis: String, _lv: int, p: Vector2) -> void:
	var siapa: Node2D = null
	for e in _m.keys():
		if is_instance_valid(e) and e.dead and e.kind == jenis and e.global_position.distance_squared_to(p) < 1.0 and not _m[e].redup:
			siapa = e
			_m[e].redup = true
			break
	r.mati(siapa, GS.D.TEMPUR.get(jenis, {}).get("laku", jenis), p, GS.D.ENEMIES[jenis].get("boss", false))

# ---------------------------------------------------------------- alam
func _alam(dt: float) -> void:
	_lava -= dt
	if _lava > 0.0: return
	_lava = randf_range(0.12, 0.3)
	for k in 6:                             # contoh acak, bukan sapuan peta
		var q := v.view.position + Vector2(randf(), randf()) * v.view.size
		var i := World.idx(q)
		if World.ground[i] == World.G.LAVA and World.wall[i] <= 0.0 and World.depth_at(q) <= World.SHALLOW:
			r.lava_letup(q)
			break
