extends Node2D
## Pelaksana efek pohon jurus (JURUS.md bagian 2): aksi "maka", status baru musuh, perisai pemain, panggilan.
## Anak Combat, grup "dao_aksi". Pemicu dan angka diputuskan GS.dao; di sini hanya akibatnya.
const V := preload("res://render/vfx/vfx.gd")
const P := V.Pal
const LAMA := {"terbakar": ["burn", "burn_t"], "beku": ["freeze", "freeze_t"], "pusing": ["stun", "stun_t"], "basah": ["wet", "wet_t"]}      # nama status lama di enemy_base.gd
## lama = bawaan detik; lumpuh = memakai jeda kebal bos (_guard); maks = tumpukan; tanda = gambar 7x7 di atas kepala
const STATUS := {
	"racun": {"lama": 6.0, "maks": 10, "pal": P.DAUN, "w": Color("8be04a"), "tanda": ["...#...", "..##...", "..###..", ".#####.", ".#.###.", ".#####.", "..###.."]},
	"luka": {"lama": 5.0, "pal": P.DARAH, "w": Color("ff5566"), "tanda": [".#...#.", ".#...#.", "##..##.", "#..##..", "..##..#", ".##..##", ".#...#."]},
	"rapuh": {"lama": 4.0, "pal": P.EMAS, "w": Color("ffd36a"), "tanda": ["###.###", "##.####", "###.###", "##.####", ".##.##.", ".#.###.", "...#..."]},
	"lamban": {"lama": 3.0, "pal": P.ES, "w": Color("8fd8ff"), "tanda": ["#######", ".#...#.", "..###..", "...#...", "..#.#..", ".#.#.#.", "#######"]},
	"takut": {"lama": 2.5, "lumpuh": true, "pal": P.UNGU, "w": Color("c79bff"), "tanda": [".#####.", "#######", "#..#..#", "#######", ".##.##.", ".#####.", ".#.#.#."]},
	"tanda": {"lama": 6.0, "pal": P.PETIR3, "w": Color("fff0a0"), "tanda": ["##...##", "#.....#", "...#...", "..###..", "...#...", "#.....#", "##...##"]},
	"bungkam": {"lama": 2.0, "lumpuh": true, "pal": P.QI, "w": Color("9fe8e0"), "tanda": ["#.....#", ".#####.", ".##..#.", ".#.#.#.", ".#..##.", ".#####.", "#.....#"]},
}
const TIK := 0.5
const RACUN := 0.08              # bagian GS.atk() per tumpukan per tik
const LUKA := 0.12               # per tik saat diam; bergerak 2,5 kali
const RAPUH := 0.25
const TANDA := 0.6
const BADAN := ["terkam", "gigit", "seruduk", "tanduk", "hantam", "tebas", "cakar", "terjang", "sembul"]      # serangan yang tetap boleh saat bungkam
const PELURU := {"api": "fireball", "es": "ice", "angin": "wind", "petir": "orb", "air": "water"}
const TEMPUR := 420.0
const SERAP_DETIK := 0.06        # serap darah paling banyak sebagian ini dari darah penuh tiap detik
const ROH_MAKS := 5
const DI_BIDIK := ["api_28", "api_47"]      # "rapal" berpusat di kaki pemain, kecuali simpul ini: di titik bidik
## tex, bingkai, terbang, laju, jangkau, jeda serang, unsur
const ROH := {
	"serigala": ["dao_roh_serigala", Vector2i(32, 24), 0.0, 165.0, 20.0, 0.75, "phys"],
	"naga": ["dao_roh_naga", Vector2i(40, 24), 20.0, 120.0, 105.0, 1.3, "es"],
	"pedang": ["dao_roh_pedang", Vector2i(40, 16), 14.0, 330.0, 10.0, 0.6, "phys"],
	"boneka": ["dao_roh_boneka", Vector2i(24, 32), 0.0, 62.0, 26.0, 1.6, "tanah"],
	"burung": ["dao_roh_burung", Vector2i(32, 28), 18.0, 190.0, 14.0, 1.1, "api"],
	"bayangan": ["player", Vector2i(24, 32), 0.0, 150.0, 24.0, 0.6, "phys"],
}

var cb: Node2D
var pl: Node2D
var st := {}                    # musuh -> {status: {t, n}}
var perisai := 0.0
var perisai_t := 0.0
var _dulu := {}                 # musuh -> bit status lama pada bingkai lalu
var _catat := {}                # musuh -> [konteks pukulan pemain terakhir, detik]
var _medan: Array[Dictionary] = []
var _kejar: Array = []
var _roh: Array[Node2D] = []
var _pantul := 0.0
var _pantul_t := 0.0
var _krit := false
var _tik := TIK
var _hitung := 0.0
var _tempur_t := 0.0            # sisa detik masih dianggap bertarung
var _bos := {}
var _dekat := 0
var _serap := 0.0
var _duduk := 0.0
var _melesat := 0.0
var _nyaris := false
var _jam := 0.0
var _gambar := {}

func _ready() -> void:
	name = "DaoAksi"
	add_to_group("dao_aksi")
	z_as_relative = false
	z_index = 104               # di atas pencahayaan: tetap terbaca malam hari
	for s: String in STATUS: _gambar[s] = _ikon(STATUS[s].tanda, STATUS[s].w)
	var d: Object = GS.get("dao")
	if d: d.set("pelaksana", self)
	Bus.player_died.connect(_bersih)

func _bersih() -> void:
	perisai = 0.0; perisai_t = 0.0; _pantul_t = 0.0
	_medan.clear()
	for r in _roh: if is_instance_valid(r): r.queue_free()
	_roh.clear()

static func _ikon(baris: Array, w: Color) -> Texture2D:
	var im := Image.create(9, 9, false, Image.FORMAT_RGBA8)
	for lapis in 2:              # garis tepi gelap dulu, isinya menimpa
		for y in 7: for x in 7:
			if baris[y][x] != "#": continue
			if lapis == 1: im.set_pixel(x + 1, y + 1, w if y < 4 else w.darkened(0.18))
			else: for k in 9: im.set_pixel(x + k % 3, y + k / 3, Color("1a1420"))
	return ImageTexture.create_from_image(im)

# ---------------------------------------------------------------- pembantu
func n(k: String) -> float:
	var d: Object = GS.get("dao")
	return d.n(k) if d else 0.0
func picu(saat: String, k := {}) -> void:
	var d: Object = GS.get("dao")
	if d: d.picu(saat, k)
func _sumber() -> Dictionary:
	var s: Variant = cb.get("sumber") if cb else null
	return s if s is Dictionary else {}
func _kini() -> Dictionary:      # senjata yang sedang mendarat, dari senjata_aksi.gd
	for a in cb.get_children(): if a.get("kini") is Dictionary: return a.kini
	return {}
func _vfx() -> V: return get_tree().get_first_node_in_group("vfx") as V
func _siap() -> bool:
	if not is_instance_valid(cb): cb = get_tree().get_first_node_in_group("combat")
	if not is_instance_valid(pl): pl = get_tree().get_first_node_in_group("player")
	return cb != null and pl != null
static func _hidup(e: Variant) -> bool: return is_instance_valid(e) and not e.is_queued_for_deletion() and e.is_in_group("enemies") and e.hp > 0.0 and not e.dead
func _musuh(p: Vector2, r: float) -> Array:
	return get_tree().get_nodes_in_group("enemies").filter(func(e: Node) -> bool: return _hidup(e) and e.hit_dist(p) <= r)
func _terdekat(p: Vector2, r: float, kecuali := {}) -> Node2D:
	var out: Node2D
	for e in _musuh(p, r):
		var d: float = e.hit_dist(p)
		if d <= r and not kecuali.has(e):
			r = d
			out = e
	return out
func _badan(e: Node2D) -> Vector2: return e.global_position + World.naik(Vector2(0, -float(e.radius)))

# ---------------------------------------------------------------- aksi
## p = isi aksi, k = konteks pemicu (target, at, unsur, daya, jurus, senjata, krit, tingkat, asal).
func lakukan(aksi: String, p: Dictionary, k: Dictionary) -> void:
	if not _siap() or pl.dead or GS.hp <= 0.0: return
	var dulu: Variant = cb.get("sumber")
	var s := {"tingkat": k.get("tingkat", 1), "asal": k.get("asal", [])}
	for x: String in ["jurus", "senjata"]: if k.has(x): s[x] = k[x]
	cb.set("sumber", s)          # pukulan dan peluru dari aksi ini membawa tingkat rantainya
	_aksi(aksi, p, k)
	if dulu != null: cb.set("sumber", dulu)

func _aksi(aksi: String, p: Dictionary, k: Dictionary) -> void:
	var e: Variant = k.get("target")
	var kena: bool = _hidup(e)
	var aku := pl.global_position
	var at: Vector2 = k.get("at", e.global_position if is_instance_valid(e) else aku)
	if k.has("bidik") and not k.asal.is_empty() and k.asal[-1] in DI_BIDIK: at = k.bidik
	var r: float = p.get("r", 40.0)
	var lama: float = p.get("lama", 3.0)
	var dmg: float = GS.atk() * float(p.get("daya", 1.0))
	match aksi:
		"ledak":
			var el: String = p.get("unsur", "phys")
			r *= 1.0 + n(el + "_luas")
			Bus.explosion.emit(at, r, el)
			_pukul_di(at, r, dmg, el, 90.0)
		"peluru": _tembak(p, dmg, e if kena else null, at, aku)
		"petir":
			r *= 1.0 + n("petir_luas")
			var ke: Node2D = e if kena else _terdekat(at, maxf(r, 60.0))
			if ke: at = ke.global_position
			cb._own_bolt = true      # bukan strike(): sambaran susulan tidak merambat lewat air ke pemain
			Bus.lightning.emit(at, 0.35)
			cb._own_bolt = false
			var sudah := {}
			for x in _musuh(at, r): sudah[x] = true
			_pukul_di(at, r, dmg, "petir", 50.0)
			if int(p.get("loncat", 0)) > 0: cb._loncat(at, dmg * 0.6, int(p.loncat), sudah)
		"medan":
			var el: String = p.get("unsur", "api")
			for m in _medan:      # medan sejenis di tempat yang sama disegarkan, bukan ditumpuk
				if m.el == el and m.p.distance_to(at) < r * 0.5:
					m.t = maxf(m.t, lama); m.dmg = maxf(m.dmg, dmg)
					return
			if _medan.size() >= 8: _medan.pop_front()
			_medan.append({"p": at, "r": r * (1.0 + n(el + "_luas")), "t": lama, "el": el, "dmg": dmg, "tik": 0.0, "s": _sumber().duplicate()})
		"status": if kena: status(e, p.nama, p.get("lama", 0.0), k)
		"kutuk": if kena: status(e, p.nama, p.get("lama", 0.0), k, true)
		"sebar":
			if not is_instance_valid(e): return
			var isi: Dictionary = st.get(e, {}).get(p.status, {})
			var sisa: float = isi.get("t", 0.0) if STATUS.has(p.status) else float(e.get(LAMA[p.status][1]))
			for x in _musuh(e.global_position, r): if x != e and not punya(x, p.status): status(x, p.status, maxf(sisa, 1.0), k)
			_cincin(e.global_position, r, STATUS[p.status].pal if STATUS.has(p.status) else P.QI)
		"pulih":
			if p.has("darah"): _pulih(p.darah)
			if p.has("qi"): GS.qi = minf(GS.max_qi(), GS.qi + GS.max_qi() * float(p.qi))
		"perisai":
			perisai = maxf(perisai, GS.max_hp() * float(p.bagian))
			perisai_t = maxf(perisai_t, lama)
			_cincin(aku, 26.0, P.QI)
		"kebal": pl._inv = maxf(pl._inv, float(p.lama))
		"kurangi_jeda":
			for j: String in pl.cooldowns.keys():
				if p.jurus == j or p.jurus == "semua" and j != "dash": pl.cooldowns[j] = maxf(0.01, float(pl.cooldowns[j]) - float(p.detik))
		"rapal": _rapal(p, e if kena else null, aku)
		"tarik", "dorong":
			var arah := -1.0 if aksi == "tarik" else 1.0
			_cincin(at, r, P.ANGIN)
			for x in _musuh(at, r):
				if x.global_position.distance_to(at) < 8.0 and arah < 0.0: continue
				x.vel += at.direction_to(x.global_position) * arah * 210.0 * float(p.get("daya", 1.0)) / maxf(1.0, float(x.d.mass) * 0.6)
		"bayangan": for i in int(p.get("jumlah", 1)): _panggil("bayangan", lama, dmg)
		"panggil": _panggil(ROH.keys().filter(func(j: String) -> bool: return j in str(p.jenis)).front(), lama, dmg)      # "roh serigala", "burung api"
		"teleport": if kena: _pindah(e, p.get("ke", "target"))
		"lompat_waktu":
			_cincin(aku, r, P.UNGU)
			for x in _musuh(aku, r): status(x, "lamban", lama, k)
			for s in cb.shots: if s.own == "enemy" and s.p.distance_to(aku) < r: s.v *= 0.35
		"eksekusi":
			if kena and not e.is_boss and e.kind != "prajurit" and e.hp < e.max_hp * float(p.batas):
				_catat[e] = [_sumber(), _jam]
				var v := _vfx()
				if v: v.muat(V.L.ATAS, V.J.SAYAT, _badan(e), 30.0, 0.25, P.DARAH, aku.angle_to_point(e.global_position))
				e._damage(e.hp, "phys")
		"tukar":                 # membayar darah, mendapat Qi; angka negatif membaliknya. Tidak pernah membunuh
			var bayar: float = GS.max_hp() * float(p.get("darah", 0.0))
			var dapat: float = GS.max_qi() * float(p.get("qi", 0.0))
			if GS.hp - bayar < 1.0 or GS.qi + dapat < 0.0: return
			GS.hp = minf(GS.max_hp(), GS.hp - bayar)
			GS.qi = minf(GS.max_qi(), GS.qi + dapat)
		"pantulkan":
			_pantul = maxf(float(p.bagian), _pantul if _pantul_t > 0.0 else 0.0)
			_pantul_t = maxf(_pantul_t, lama)
		"jatuhkan":              # sekali per musuh dan tidak lebih dari jatuhan biasanya
			if not is_instance_valid(e) or not e.is_in_group("enemies") and not e.dead or e.kind == "prajurit" or e.has_meta("dao_uang"): return
			e.set_meta("dao_uang", true)
			cb.drop("stone", maxi(1, roundi(float(e.d.stones) * (1.0 + e.level * 0.22) * clampf(p.get("uang", 1.0), 0.0, 1.0))), e.global_position)
		"ulang_tebas":
			var dir: Vector2 = aku.direction_to(at) if at.distance_to(aku) > 4.0 else pl._atk_dir
			var jauh: bool = kena and e.hit_dist(aku) > 30.0      # panah dan nada: gemanya menebas di tempat sasarannya
			cb.later(0.12, func() -> void: if is_instance_valid(pl) and not pl.dead: cb.melee(at - dir * 20.0 if jauh else pl.position + World.naik(Vector2(0, -pl.z)), dir, dmg, 36.0, false, true))
		_: push_warning("aksi dao tidak dikenal: " + aksi)

func _pukul_di(at: Vector2, r: float, dmg: float, el: String, dorong: float) -> void:
	for x in _musuh(at, r): cb._deal(x, dmg, el, at.direction_to(x.global_position) * dorong, at)

func _tembak(p: Dictionary, dmg: float, e: Node2D, at: Vector2, aku: Vector2) -> void:
	var jenis: String = PELURU.get(p.get("jenis", ""), p.get("jenis", "orb"))
	if not cb.SHOT.has(jenis): jenis = "orb"
	var jumlah: int = p.get("jumlah", 1)
	var sasaran := e if e else _terdekat(at, 230.0)
	var arah: Vector2 = aku.direction_to(sasaran.global_position) if sasaran else aku.direction_to(pl.aim_pos())
	var sebar := minf(0.28, TAU / jumlah)
	for i in jumlah:
		var a := arah.rotated((i - (jumlah - 1) * 0.5) * sebar)
		cb.shoot(jenis, aku + a * 9.0, a, dmg, "player", i > 0)
		if int(p.get("kejar", 0)) > 0 and not cb.shots.is_empty(): _kejar.append(cb.shots[-1])

func _rapal(p: Dictionary, e: Node2D, aku: Vector2) -> void:
	var ke: Vector2 = e.global_position if e else pl.aim_pos()
	var daya: float = GS.atk() * float(p.get("daya", 1.0))
	_sumber()["jurus"] = p.jurus
	if GS.D.SKILLS.has(p.jurus):
		cb.cast(p.jurus, aku, ke, daya * maxf(GS.skill_mult(p.jurus), GS.D.SKILLS[p.jurus].power), "player")
		return
	for a in cb.get_children():      # jurus_aksi.gd mengalikan daya dasar jurusnya sendiri
		if a != self and a.has_method("rapal"): return a.rapal(p.jurus, aku, ke, daya, "player")

func _pindah(e: Node2D, ke: String) -> void:
	var arah: Vector2 = -e.face.normalized() if ke == "belakang" else e.global_position.direction_to(pl.global_position)
	if arah == Vector2.ZERO: arah = Vector2.DOWN
	for a: float in [0.0, 0.6, -0.6, 1.2, -1.2]:
		var q := e.global_position + arah.rotated(a) * (float(e.radius) + 14.0)
		if World.blocked(q) or not pl.flying and World.depth_at(q) > World.DEEP: continue
		_asap(pl.global_position)
		pl.position = q
		pl.vel = Vector2.ZERO
		pl.facing = q.direction_to(e.global_position)
		pl._inv = maxf(pl._inv, 0.25)
		_asap(q)
		Sfx.play("dash", q)
		return

func _pulih(bagian: float) -> void:
	if GS.hp > 0.0: GS.hp = clampf(GS.hp + GS.max_hp() * bagian, 1.0, GS.max_hp())

func _asap(p: Vector2) -> void:
	var v := _vfx()
	if v: v.resep.asap(p, 12.0, P.ASAP, 3, 0.4)
func _cincin(p: Vector2, r: float, pal: int) -> void:
	var v := _vfx()
	if v: v.muat(V.L.ATAS, V.J.GELOMBANG, p, r, 0.35, pal, 0.0, 0.6, 3.0)

# ---------------------------------------------------------------- status musuh
func punya(e: Variant, nama: String) -> bool:
	if LAMA.has(nama): return float(e.get(LAMA[nama][1])) > 0.0
	return st.has(e) and st[e].has(nama)

func status(e: Node2D, nama: String, lama := 0.0, k := {}, kutuk := false) -> void:
	if not _hidup(e): return
	if LAMA.has(nama): return e.apply_status(LAMA[nama][0], lama if lama > 0.0 else 2.0)
	if not STATUS.has(nama):
		push_warning("status tidak dikenal: " + nama)
		return
	if e.get("atas") == false: return      # Cacing Purba di dalam pasir
	var s: Dictionary = STATUS[nama]
	lama = (lama if lama > 0.0 else float(s.lama)) * (1.0 + n(nama + "_lama"))
	if e.is_boss:
		if s.has("lumpuh"):
			if e._guard > 0.0: return
			e._guard = 7.0
		lama *= 0.4
	if not st.has(e): st[e] = {}
	if st[e].has(nama) and st[e][nama].has("pakai"): st[e].erase(nama)
	var baru: bool = not st[e].has(nama)
	var x: Dictionary = st[e].get_or_add(nama, {"t": 0.0, "n": 0})
	x.t = maxf(x.t, lama)
	x.n = mini(x.n + 1, s.get("maks", 1))
	if kutuk: x.kutuk = true
	if not _catat.has(e): _catat[e] = [_sumber(), _jam]
	if not baru: return
	var v := _vfx()
	if v:
		v.muat(V.L.ATAS, V.J.GELOMBANG, _badan(e), float(e.radius) + 8.0, 0.3, s.pal, 0.0, 0.7, 3.0)
		v.pancar(5, V.B.KEDIP, _badan(e), 4.0, s.pal, 0.0, PI, 40.0, 30.0, 0.6, 2.0, 0.0)
	_picu_status(e, nama, k)

func _picu_status(e: Node2D, nama: String, k := {}) -> void:
	var c: Dictionary = (_catat[e][0] as Dictionary).duplicate() if _catat.has(e) and _jam - _catat[e][1] < 0.3 else {}
	c.merge({"tingkat": k.get("tingkat", 0), "asal": k.get("asal", [])}, k.has("tingkat"))
	c.merge({"target": e, "at": e.global_position}, true)
	picu("status:" + nama, c)

## Dipanggil enemy_base.apply_status: pengali lama untuk status lama.
func lama(s: String) -> float:
	for nama: String in LAMA: if LAMA[nama][0] == s: return 1.0 + n(nama + "_lama")
	return 1.0

## Dipanggil enemy_base.hurt untuk semua luka, termasuk dari teman.
func pengali(e: Node2D, el: String) -> float:
	var m := 1.0
	if e.freeze_t > 0.15 and el in ["phys", "tanah"]:
		m += n("beku_daya")
		var c := _sumber().duplicate()
		c.merge({"target": e, "at": e.global_position, "unsur": el}, true)
		picu.call_deferred("pecah_beku", c)
	if e.stun_t > 0.0: m += n("pusing_daya")
	if el == "petir" and e.get("wet") == true: m += n("basah_daya")
	if not st.has(e): return m
	if st[e].has("rapuh"): m += RAPUH * (1.0 + n("rapuh_daya"))
	if st[e].has("tanda") and not st[e].tanda.has("pakai"):
		st[e].tanda.pakai = true      # dihapus sesudah pemicunya, supaya "target:tanda" masih terbaca
		m += TANDA * (1.0 + n("tanda_daya"))
		var v := _vfx()
		if v: v.muat(V.L.ATAS, V.J.BINTANG, _badan(e), 24.0, 0.25, P.PETIR3, 0.0, 0.3, 8.0)
	return m

func _langkah_status(dt: float) -> void:
	_tik -= dt
	var tik := _tik <= 0.0
	if tik: _tik += TIK
	var pelan := clampf(1.0 + n("lamban_daya"), 0.5, 1.6)
	for e: Variant in st.keys():
		if not _hidup(e):
			st.erase(e)
			continue
		var s: Dictionary = st[e]
		for nama: String in s.keys():
			s[nama].t -= dt
			if s[nama].t <= 0.0 or s[nama].has("pakai"): s.erase(nama)
		if s.is_empty():
			st.erase(e)
			continue
		if s.has("lamban"): cb._hambat(e, lerpf(1.0, 0.75 if e.is_boss else 0.5, pelan))
		if s.has("takut"):
			e.fear_t = maxf(e.fear_t, 0.15)
			e._fear_v = pl.global_position.direction_to(e.global_position)
		if s.has("bungkam") and e.state == 3 and not e.atk in BADAN: e._to(5, 0.4)      # 3 = WINDUP, 5 = RETREAT
		if tik: _sakit(e, s)
	for e: Variant in _dulu.keys(): if not is_instance_valid(e): _dulu.erase(e)
	for e: Variant in _catat.keys(): if not is_instance_valid(e) or _jam - _catat[e][1] > 12.0 and not st.has(e): _catat.erase(e)

func _sakit(e: Node2D, s: Dictionary) -> void:
	var x := 0.0
	if s.has("racun"): x += RACUN * s.racun.n * (1.0 + n("racun_daya"))
	if s.has("luka"): x += LUKA * (2.5 if e.vel.length() > 25.0 else 1.0) * (1.0 + n("luka_daya"))
	if x <= 0.0: return
	x *= GS.atk() * (1.0 + 0.1 * (GS.skills.get(GS.root_element, 1) - 1))      # ikut tingkat jurus: tanpa ini racun dan luka tidak terasa sesudah tahap 24
	var v := _vfx()
	if v: v.pancar(2, V.B.TETES, _badan(e), 4.0, STATUS.racun.pal if s.has("racun") else P.DARAH, 0.0, PI, 25.0, 30.0, 0.5)
	if e.kind == "prajurit": e._kurangi(minf(x, e.max_hp * 0.03))      # satu petarung mewakili puluhan orang
	else: e._damage(maxf(1.0, x), "tanah" if s.has("racun") else "phys")

## Status lama dinyalakan dari banyak tempat (api di tanah, hujan, jurus): cukup dilihat dari perubahannya.
func _lihat_lama() -> void:
	for e in get_tree().get_nodes_in_group("enemies"):
		var bit := 0
		var i := 0
		for nama: String in LAMA:
			if float(e.get(LAMA[nama][1])) > 0.0: bit |= 1 << i
			i += 1
		var naik: int = bit & ~int(_dulu.get(e, 0))
		_dulu[e] = bit
		if naik == 0 or not _hidup(e) or e.position.distance_to(pl.position) > TEMPUR: continue
		i = 0
		for nama: String in LAMA:
			if naik & (1 << i): _picu_status(e, nama)
			i += 1

# ---------------------------------------------------------------- luka dari pemain (combat._deal)
## Sebelum e.hurt: semua angka pohon untuk serangan, di satu tempat supaya tidak terhitung ganda.
func sebelum(e: Node2D, dmg: float, el: String, src: Vector2) -> float:
	_krit = false
	var s := _sumber()
	if s.get("kawan", false) or not _siap(): return dmg
	_catat[e] = [s.merged(_kini()).merged({"unsur": el}), _jam]
	var m := 1.0 + n(el + "_daya")
	if e.is_boss: m += n("ke_bos")
	if _dekat >= 4: m += n("ke_banyak")
	elif _dekat <= 1: m += n("ke_sendiri")
	if e.hp > e.max_hp * 0.8: m += n("ke_penuh")
	elif e.hp < e.max_hp * 0.25: m += n("ke_sekarat")
	if (e.face as Vector2).dot(src.direction_to(e.global_position)) > 0.35: m += n("dari_belakang")
	_krit = randf() < n("krit")
	if _krit: m *= 1.5 + n("krit_daya")
	return dmg * maxf(0.1, m)

## Sesudah e.hurt. Musuhnya boleh sudah tumbang.
func sesudah(e: Node2D, dmg: float, el: String) -> void:
	var s := _sumber()
	if s.get("kawan", false) or not _siap(): return _lepas_tanda(e)
	var serap := n("serap")
	if serap > 0.0 and _serap > 0.0 and GS.hp > 0.0:
		var isi := minf(dmg * serap, _serap)
		_serap -= isi
		GS.hp = minf(GS.max_hp(), GS.hp + isi)
	var k := s.merged(_kini())
	var krit := _krit            # pemicu di bawah bisa memukul lagi dan mengubahnya
	k.merge({"target": e, "at": e.global_position, "unsur": el, "daya": dmg, "krit": krit}, true)
	if krit:
		var v := _vfx()
		if v: v.muat(V.L.ATAS, V.J.BINTANG, _badan(e), 20.0, 0.2, P.EMAS, 0.0, 0.25, 8.0)
	picu("kena", k)
	if krit: picu("krit", k)
	_lepas_tanda(e)

func _lepas_tanda(e: Node2D) -> void:
	if st.has(e) and st[e].has("tanda") and st[e].tanda.has("pakai"): st[e].erase("tanda")

## Luka susulan (medan, panggilan): kena angka pohon tetapi tidak memicu "kena".
func _kena(e: Node2D, dmg: float, el: String, dorong: Vector2, src: Vector2) -> void:
	var api: float = e.burn_t
	e.hurt(sebelum(e, dmg, el, src), el, dorong)
	if el == "es" and _hidup(e): e.burn_t = api      # hanya jurus es yang memadamkan; tanah beku yang tipis tidak boleh menghapus bakaran pemain sendiri
	_lepas_tanda(e)
	if el == "api" and _hidup(e) and not e.is_boss: e.apply_status("burn", 1.0)

## Dipanggil enemy_base.die.
func mati(e: Node2D) -> void:
	var c: Array = _catat.get(e, [])
	var s: Dictionary = st.get(e, {})
	_catat.erase(e)
	_dulu.erase(e)
	if not _siap(): return
	for nama: String in s:
		if not s[nama].has("kutuk") or s[nama].t < 0.5: continue
		var ke := _terdekat(e.global_position, 90.0, {e: true})      # kutukan pindah ke yang terdekat
		if ke: status(ke, nama, s[nama].t, {"tingkat": 3}, true)
	if not c.is_empty() and _jam - c[1] <= 8.0: picu("bunuh", c[0].merged({"target": e, "at": e.global_position}, true))
	st.erase(e)                 # sesudah pemicunya, supaya "target:racun" masih terbaca

# ---------------------------------------------------------------- luka pada pemain (player.gd)
## Sesudah jurus apa pun dirapal pemain. at pemicunya di kaki pemain; sasarannya musuh terdekat dari bidikan.
func rapal_usai(id: String, el: String, bidik: Vector2, qi := GS.qi) -> void:
	if not _siap(): return
	var k := {"jurus": id, "unsur": el, "at": pl.global_position, "bidik": pl.global_position + (bidik - pl.global_position).limit_length(cb.RANGE), "qi": qi}      # Qi sebelum ongkosnya dibayar, untuk "qi_atas"
	var e := _terdekat(bidik, 70.0)
	if e: k.target = e
	picu("rapal", k)

## Pemilik peluru atau jurusnya; tanpa itu yang terdekat dari titik datangnya luka.
func _penyerang(from: Vector2) -> Node2D:
	var e: Variant = _sumber().get("dari")
	return e if _hidup(e) else _terdekat(from if from != Vector2.INF else pl.global_position, 60.0)

## Serangan yang meleset karena pemain sedang melesat; sekali tiap hindaran.
func nyaris(from: Vector2) -> void:
	if _nyaris or not _siap(): return
	_nyaris = true
	var e := _penyerang(from)
	picu("hindar_tepat", {"target": e, "at": e.global_position} if e else {})

## Mengembalikan luka yang tersisa sesudah ketahanan, pantulan, dan perisai.
func terluka(dmg: float, el: String, from: Vector2) -> float:
	if not _siap(): return dmg
	dmg *= 1.0 - clampf(n("tahan") + n(el + "_tahan"), -0.9, 0.6)
	if _pantul_t > 0.0:
		var e := _penyerang(from)
		if e: _kena(e, dmg * _pantul, "phys", Vector2.ZERO, pl.global_position)
	if perisai > 0.0:
		var tahan := minf(perisai, dmg)
		perisai -= tahan
		dmg -= tahan
		_cincin(pl.global_position, 24.0, P.QI)
	return dmg

## Sesudah darah pemain berkurang; lalu = bagian darah sebelumnya.
func usai_luka(lalu: float, el: String, from: Vector2) -> void:
	if not _siap() or GS.hp <= 0.0: return
	var e := _penyerang(from)
	var k := {"at": pl.global_position, "unsur": el}
	if e: k.target = e
	picu("luka", k)
	if lalu >= 0.3 and GS.hp < GS.max_hp() * 0.3: picu("sekarat", k)

# ---------------------------------------------------------------- panggilan
class Roh extends Node2D:
	var ak: Node2D
	var jenis := ""
	var a: Array
	var t := 0.0
	var dmg := 1.0
	var no := 0
	var z := 0.0
	var s := {}
	var bayang := []
	var _cd := 0.4
	var _hadap := Vector2.RIGHT
	var _pukul := 0.0
	var _jalan := 0.0
	var _e: Node2D
	var _pikir := 0.0

	func langkah(dt: float) -> void:
		var pl: Node2D = ak.pl
		t -= dt; _cd -= dt; _pukul -= dt; _pikir -= dt
		z = a[2] + (sin(t * 4.0 + no) * 2.0 if a[2] > 0.0 else 0.0)
		if position.distance_to(pl.position) > 260.0: position = pl.position
		if _pikir <= 0.0 or not ak._hidup(_e):
			_pikir = 0.25
			_e = ak._terdekat(pl.position, 170.0)
		var tuju: Vector2 = pl.position + Vector2.from_angle(no * 2.4 + (t * 2.2 if jenis == "pedang" else 0.0)) * 30.0
		var sela := 4.0
		if _e:
			tuju = _e.position
			sela = a[4] * 0.8 + _e.radius
			if _cd <= 0.0 and _e.hit_dist(position) <= a[4]: _serang()
		var arah := position.direction_to(tuju)
		if position.distance_to(tuju) > sela and _pukul <= 0.0:
			_hadap = arah
			_jalan += dt * 9.0
			var geser: Vector2 = arah * minf(a[3] * dt, position.distance_to(tuju))
			var ke: Vector2 = position + geser if a[2] > 0.0 else World.move(position, geser, 4.0)
			if a[2] <= 0.0 and ke.distance_to(position) < geser.length() * 0.2 and position.distance_to(pl.position) > 90.0: ke = pl.position      # tersangkut
			position = ke
		elif _e: _hadap = arah
		queue_redraw()

	func _serang() -> void:
		_cd = a[5]
		_pukul = 0.22
		var cb: Node2D = ak.cb
		var dulu: Variant = cb.get("sumber")
		cb.set("sumber", s)
		var arah := position.direction_to(_e.position)
		var at := _e.global_position
		match jenis:
			"naga":
				cb.shoot("ice", position + arah * 12.0, arah, dmg, "player")
				var o: RefCounted = cb.shots[-1]
				o.z = 10.0 + z; o.v = arah * float(o.d.speed)      # bukan dari tangan pemain
			"boneka":
				Bus.explosion.emit(at, 30.0, "tanah")
				for e in ak._musuh(at, 30.0):
					ak._kena(e, dmg, "tanah", at.direction_to(e.global_position) * 60.0, position)
					if ak._hidup(e): e.apply_status("stun", 0.4)
			"burung":
				Bus.explosion.emit(at, 24.0, "api")
				for e in ak._musuh(at, 24.0): ak._kena(e, dmg, "api", arah * 60.0, position)
			_:
				ak._kena(_e, dmg, a[6], arah * 45.0, position)
				if jenis == "pedang": position = at + arah * 22.0      # menembus, lalu berbalik
				elif jenis == "bayangan": cb._slashes.append({"p": position + World.naik(Vector2(0, -9)) + arah * 9.0, "a": arah.angle(), "t": 0.0, "k": 0.9, "f": no % 2 == 0, "h": false})
		if dulu != null: cb.set("sumber", dulu)

	func _draw() -> void:
		var sz := Vector2(a[1])
		var m := World.layar(_hadap)
		var alfa := clampf(t * 2.0, 0.0, 1.0)
		if not World.miring: draw_texture_rect(Art.tex("shadow", Vector2i(24, 10)), Rect2(-9, -4, 18, 8), false, Color(1, 1, 1, 0.5 * alfa))
		if jenis == "pedang":
			draw_set_transform(Vector2(0, -z), m.angle())
			draw_texture_rect_region(Art.tex(a[0], a[1]), Rect2(-sz * 0.5, sz), Rect2(Vector2(int(_jalan) % 4, 0) * sz, sz), Color(1.2, 1.25, 1.4, alfa))
			draw_set_transform(Vector2.ZERO)
			return
		var kol := (5 if _pukul < 0.14 else 4) if _pukul > 0.0 else int(_jalan) % 4
		var brs := 0 if jenis != "bayangan" else 2 if absf(m.x) >= absf(m.y) * 0.9 else 0 if m.y > 0.0 else 1
		var balik := m.x < 0.0 and (jenis != "bayangan" or brs == 2)
		var sumber := Rect2(Vector2(kol, brs) * sz, sz)
		bayang = [Art.tex(a[0], a[1]), sumber, balik, z]
		draw_set_transform(Vector2(0, roundf(-z)), 0.0, Vector2(-1.0 if balik else 1.0, 1.0))
		draw_texture_rect_region(bayang[0], Rect2(-sz.x * 0.5, -sz.y, sz.x, sz.y), sumber, Color(0.45, 0.5, 0.95, 0.65 * alfa) if jenis == "bayangan" else Color(1.08, 1.12, 1.2, 0.9 * alfa))
		draw_set_transform(Vector2.ZERO)

func _panggil(jenis: Variant, lama: float, dmg: float) -> void:
	if jenis == null: return push_warning("panggilan tidak dikenal")
	if _roh.size() >= ROH_MAKS: _lepas_roh(_roh[0])
	var r := Roh.new()
	r.ak = self
	r.jenis = jenis
	r.a = ROH[jenis]
	r.t = lama
	r.dmg = dmg * (1.0 + maxf(0.0, n("pendamping_daya")) * float(jenis != "bayangan"))      # teks simpul yang melemahkan hanya menyebut pendamping
	r.no = _roh.size()
	r.s = {"tingkat": 3, "asal": [], "panggilan": jenis}      # pukulan panggilan tidak memicu rantai baru
	var q := pl.position + Vector2.from_angle(randf() * TAU) * 22.0
	r.transform = World.tegak(q if not World.blocked(q) else pl.position)
	r.add_to_group("bayang")
	pl.get_parent().add_child(r)      # Entities: ikut urutan depan-belakang
	_roh.append(r)
	_asap(r.position)

func _lepas_roh(r: Node2D) -> void:
	_roh.erase(r)
	_asap(r.position)
	r.queue_free()

func _exit_tree() -> void:
	for r in _roh: if is_instance_valid(r): r.queue_free()

# ---------------------------------------------------------------- langkah
func _physics_process(dt: float) -> void:
	if not World.ready_data() or not _siap(): return
	_jam += dt
	perisai_t -= dt
	_pantul_t -= dt
	if perisai_t <= 0.0: perisai = 0.0
	_serap = minf(_serap + GS.max_hp() * SERAP_DETIK * dt, GS.max_hp() * SERAP_DETIK)
	if not pl.dead and GS.hp > 0.0:
		GS.hp = clampf(GS.hp + GS.max_hp() * n("pulih_darah") * dt, 1.0, GS.max_hp())
		if not pl.flying: GS.qi = clampf(GS.qi + GS.max_qi() * 0.035 * n("pulih_qi") * dt, 0.0, GS.max_qi())      # 0.035 = pemulihan dasar di player.gd
	_langkah_status(dt)
	_lihat_lama()
	_langkah_medan(dt)
	_langkah_kejar(dt)
	for r: Node2D in _roh.duplicate():
		if r.t <= 0.0: _lepas_roh(r)
		else: r.langkah(dt)
	_amati(dt)
	queue_redraw()

func _langkah_medan(dt: float) -> void:
	var v := _vfx()
	for m in _medan:
		m.t -= dt
		m.tik -= dt
		if m.tik > 0.0: continue
		m.tik = TIK
		var pal: int = v.resep.AKAR.get(m.el, P.BAJA) if v else 0
		if v:
			v.muat(V.L.TANAH, V.J.NODA, m.p, m.r, 0.9, pal, 0.0, {"es": 1.0, "angin": 3.0, "petir": 2.0}.get(m.el, 0.0))
			v.pancar(4, V.B.BARA if m.el == "api" else V.B.KEDIP, m.p + Vector2.from_angle(randf() * TAU) * m.r * 0.6, 2.0, pal, 0.0, PI, 20.0, 35.0, 0.8, 2.0, 0.0)
		var dulu: Variant = cb.get("sumber")
		cb.set("sumber", m.s)
		for e in _musuh(m.p, m.r):
			_kena(e, m.dmg, m.el, Vector2.ZERO, m.p)
			if _hidup(e) and m.el == "es": status(e, "lamban", 0.8, m.s)
		if dulu != null: cb.set("sumber", dulu)
	_medan = _medan.filter(func(m: Dictionary) -> bool: return m.t > 0.0)

func _langkah_kejar(dt: float) -> void:
	_kejar = _kejar.filter(func(s: Object) -> bool: return not s.dead)
	for s in _kejar:
		var e := _terdekat(s.p, 150.0, s.hit)
		if e and s.t > 0.08: s.v = s.v.rotated(clampf(s.v.angle_to(e.global_position - s.p), -6.0 * dt, 6.0 * dt))

## Kejadian yang cukup dibaca dari keadaan: mulai bertarung, bos, menghindar, usai semedi.
func _amati(dt: float) -> void:
	if pl._dash_t > _melesat + 0.02:
		_nyaris = false
		picu("hindar", {"at": pl.global_position})
	_melesat = pl._dash_t
	if pl.meditating: _duduk += dt
	elif _duduk > 0.0:
		if _duduk > 5.0: picu("semedi_usai", {"at": pl.global_position})
		_duduk = 0.0
	_tempur_t -= dt
	_hitung -= dt
	if _hitung > 0.0: return
	_hitung = 0.2
	var tadi := _tempur_t > 0.0
	_dekat = 0
	var dekat := TEMPUR
	var siapa: Node2D
	var bos: Node2D
	for e in get_tree().get_nodes_in_group("enemies"):
		var d: float = e.position.distance_to(pl.position)
		if d < 120.0: _dekat += 1
		if d > TEMPUR or not _hidup(e) or e.state in [0, 1, 6]: continue      # WANDER, SUSPECT, RETURN
		_tempur_t = 4.0
		if d < dekat:
			dekat = d
			siapa = e
		if e.is_boss and not _bos.has(e.get_instance_id()): bos = e
	if _tempur_t <= 0.0:
		_bos.clear()
		return
	var k := {"at": pl.global_position}
	if siapa: k.target = siapa
	if not tadi: picu("mulai", k)
	if bos:
		_bos[bos.get_instance_id()] = true
		picu("bos_mulai", {"target": bos, "at": bos.global_position})
	picu("detik", k)

# ---------------------------------------------------------------- gambar
func _draw() -> void:
	for e: Variant in st.keys():      # bukan st langsung: musuh baru di alamat memori musuh yang sudah dibebaskan membuat iterasinya tanpa akhir
		if not _hidup(e) or not e.visible: continue
		var s: Dictionary = st[e]
		var x := -5.0 * s.size()
		draw_set_transform_matrix(World.tegak(e.position))
		var y: float = roundf(e._top() - 16.0)
		for nama: String in s:
			var pudar := 1.0 if s[nama].t > 0.8 or fmod(s[nama].t, 0.25) > 0.1 else 0.35      # berkedip sebelum habis
			draw_texture(_gambar[nama], Vector2(x, y), Color(1, 1, 1, pudar))
			for i in mini(s[nama].n - 1, 9): draw_rect(Rect2(x + i % 5 * 2, y + 10 + i / 5 * 2, 1, 1), STATUS[nama].w)
			x += 10.0
	if perisai > 0.0 and is_instance_valid(pl) and not pl.dead:
		draw_set_transform_matrix(World.tegak(pl.position))
		var c := Color(0.55, 0.95, 1.0, 0.75 if perisai_t > 1.0 or fmod(perisai_t, 0.25) > 0.1 else 0.3)
		var penuh := clampf(perisai / GS.max_hp() * 4.0, 0.15, 1.0)
		draw_arc(Vector2(0, -14.0 - pl.z), 17.0, -PI / 2.0 - PI * penuh, -PI / 2.0 + PI * penuh, 28, c, 1.0)
