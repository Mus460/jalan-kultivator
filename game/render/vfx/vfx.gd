extends Node2D
## Mesin VFX: lapisan MultiMesh + shader, waktu henti, guncangan trauma, kilat aman, gelombang kejut.
## muat() dan butir() cukup dipanggil sekali; GPU memainkan seluruh hidup efek, termasuk mulai tertunda.
## Grup "vfx". Isi tiap efek ada di resep.gd, pengamat keadaan pemain/musuh/peluru di pantau.gd.
enum J { KOSONG, BUSUR, BINTANG, GELOMBANG, LEDAK, KRISTAL, PETIR, PUSAR, BILAH, KOMET, RETAK, NODA, KUMPUL, AURA, PILAR, ASAP, MAHKOTA, SEMBUR, TANDA, KILAP, FORMASI, GARIS, URAT, TERATAI, SURYA, NAGA, TOPAN, SEGEL, BURUNG, LILIT, MEDAN, GUNUNG, PEDANG, DHARMA, TELAPAK, PAGODA, SAYAT }
enum B { PIJAR, KEPING, BARA, SERPIH, JIWA, KELOPAK, TETES, KEDIP }
enum Pal { API, ES, PETIR, ANGIN, TANAH, QI, EMAS, AIR, ASAP, HANGUS, BAHAYA, JIWA, BAJA, API3, UNGU, DEBU, ES3, PETIR3, ANGIN3, TANAH3, DAUN, DARAH, BUNGA }
enum L { TANAH, BAWAH, TANDA, ATAS, LATAR }  # noda tanah | asap terkena cahaya | peringatan & formasi | menyala sendiri | sosok raksasa: menyala, tetapi di bawah peringatan
const TEGAK := [L.BAWAH, L.ATAS, L.LATAR]   # berdiri di ruang layar; sisanya rebah di tanah
const CAP := [48, 48, 40, 128, 72]
const Z := [0, 21, 103, 112, 102]                # Lighting ada di 100
const BUTIR := [420, 200]                   # menyala, terkena cahaya
const SILUET := 28
const GEL := 8
const DIAM := 0.03                          # Engine.time_scale saat waktu henti
const HENTI_PER_DETIK := 0.16               # jatah waktu henti supaya pertarungan ramai tidak tersendat
const JEDA_KILAT := 0.5                     # detik antar kilat layar penuh: <= 2 per detik, batas WCAG 3
const GUNCANG_PX := 7.0
const TRAUMA_TURUN := 1.7

var now := 0.0
var view := Rect2()
var kurangi := false                        # setelan "Kurangi kilat & guncangan"
var pl: Node2D
var fx: Node
var lampu: Node
var air: Node
var resep: RefCounted
var pantau: RefCounted
var trauma := 0.0

var _mm: Array[MultiMesh] = []
var _data: Array[PackedVector4Array] = []   # per slot: mulai, lama, jenis, palet
var _next := [0, 0, 0, 0, 0]
var _gen := PackedInt32Array()
var _seq := 0
var _bm: Array[MultiMesh] = []
var _bn := [0, 0]
var _mat := ShaderMaterial.new()
var _tmat := ShaderMaterial.new()           # sama dengan _mat, untuk lapisan yang berdiri tegak
var _bmat := ShaderMaterial.new()
var _smat := ShaderMaterial.new()
var _sil: Array[Sprite2D] = []
var _sil_t: Array[Vector2] = []             # sisa, lama
var _tanah: Node2D
var _henti := 0.0
var _jatah := HENTI_PER_DETIK
var _lambat := 0.0
var _skala := 1.0
var _nyata := 0.0
var _kilat := 0.0
var _kilat_at := -9.0
var _gelap := 0.0
var _gelap_mau := 0.0
var _gelap_t := 0.0
var _tendang := Vector2.ZERO
var _gel: Array[Dictionary] = []
var _gv := PackedVector4Array()
var _nanti: Array[Array] = []
var _noise := FastNoiseLite.new()

func _ready() -> void:
	add_to_group("vfx")
	process_priority = 50                   # setelah fx & lighting, supaya kilat dan kamera ditentukan di sini
	var ramp := Art.tex("vfx_ramp", Vector2i(6, 23))
	_mat.shader = preload("res://render/vfx/bentuk.gdshader")
	_tmat.shader = _mat.shader
	_bmat.shader = preload("res://render/vfx/butir.gdshader")
	_smat.shader = preload("res://render/vfx/siluet.gdshader")
	for m: ShaderMaterial in [_mat, _tmat, _bmat, _smat]: m.set_shader_parameter("ramp", ramp)
	for m: ShaderMaterial in [_mat, _tmat]: m.set_shader_parameter("pl_tex", Art.tex("player", Vector2i(192, 96)))
	if World.miring:
		for m: ShaderMaterial in [_tmat, _bmat]: m.set_shader_parameter("proyeksi", World.MIRING)
		_mat.set_shader_parameter("lubang", World.MIRING)
	_gv.resize(GEL)
	_gen.resize(1024)
	_noise.frequency = 1.0
	for i in CAP.size():
		_mm.append(_lapis(CAP[i], Z[i], _tmat if i in TEGAK else _mat, i == L.TANAH))
		var d := PackedVector4Array()
		d.resize(CAP[i])
		_data.append(d)
	for i in 2: _bm.append(_lapis(BUTIR[i], 113 if i == 0 else 22, _bmat, false))
	var ents := get_node_or_null("../Entities")
	for i in SILUET:
		var s := Sprite2D.new()
		s.centered = false
		s.region_enabled = true
		s.visible = false
		s.material = _smat
		(ents if ents else self).add_child(s)
		_sil.append(s)
		_sil_t.append(Vector2.ZERO)
	fx = get_tree().get_first_node_in_group("fx")
	lampu = get_tree().get_first_node_in_group("lighting")
	air = get_node_or_null("../WaterView")
	resep = load("res://render/vfx/resep.gd").new(self)
	pantau = load("res://render/vfx/pantau.gd").new(self)

func _lapis(n: int, z: int, m: Material, tanah: bool) -> MultiMesh:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_2D
	mm.use_colors = true
	mm.use_custom_data = true
	var q := QuadMesh.new()
	q.size = Vector2(2, 2)
	mm.mesh = q
	mm.custom_aabb = AABB(Vector3.ZERO, Vector3(5000, 5000, 1))
	mm.instance_count = n
	for i in n: mm.set_instance_custom_data(i, Color(-9, 0, 0, 0))
	var node := MultiMeshInstance2D.new()
	node.multimesh = mm
	node.material = m
	node.z_as_relative = false
	node.z_index = z
	RenderingServer.canvas_item_set_custom_rect(node.get_canvas_item(), true, Rect2(-500, -500, 5200, 5200))
	if tanah and get_node_or_null("../Entities"):      # noda tanah di bawah semua tokoh
		_tanah = node
		_pasang_tanah.call_deferred(node)
	else: add_child(node)
	return mm

func _pasang_tanah(node: Node2D) -> void:
	var ents := get_node("../Entities")
	ents.get_parent().add_child(node)
	var urut := ents.get_parent().get_node_or_null("Urut")      # gaya miring: Entities digambar oleh simpul ini (main._miringkan)
	ents.get_parent().move_child(node, (urut if urut else ents).get_index())

func _exit_tree() -> void:
	Engine.time_scale = 1.0
	if is_instance_valid(_tanah) and not _tanah.get_parent(): _tanah.free()

func _notification(what: int) -> void:
	if what == NOTIFICATION_PAUSED:         # panel tidak boleh ikut melambat
		_henti = 0.0
		_lambat = 0.0
		Engine.time_scale = 1.0

# ---------------------------------------------------------------- API
## Satu bentuk. ang dalam radian, p1/p2/a/b menurut jenis (lihat bentuk.gdshader). tembus = boleh menutupi pemain.
func muat(lap: int, j: int, p: Vector2, r: float, sec: float, pal: int, ang := 0.0, p1 := 0.0, p2 := 0.0, tunda := 0.0, a := 0.0, b := 0.0, tembus := false) -> int:
	if not view.grow(180.0).has_point(p): return -1
	var n: int = CAP[lap]
	var d := _data[lap]
	var i: int = _next[lap]
	for k in 12:                            # lewati slot yang masih hidup
		if d[i].x + d[i].y <= now: break
		i = (i + 1) % n
	_next[lap] = (i + 1) % n
	var c := Vector4(now + tunda, sec, j, pal)
	_data[lap][i] = c
	var m := _mm[lap]
	if World.miring and lap in TEGAK: ang = World.layar(Vector2.from_angle(ang)).angle()
	m.set_instance_transform_2d(i, Transform2D(Vector2(r, ang), Vector2(p1, p2), p.round()))
	m.set_instance_color(i, Color(randf(), a, b, 1.0 if tembus else 0.0))
	m.set_instance_custom_data(i, Color(c.x, c.y, c.z, c.w))
	_seq += 1
	_gen[lap * 128 + i] = _seq
	return _seq * 1024 + lap * 128 + i

## Slot milik id, atau -1 bila sudah dipakai efek lain.
func _slot(id: int) -> int: return id % 1024 if id >= 0 and _gen[id % 1024] == id / 1024 else -1

func hidup(id: int) -> bool:
	var s := _slot(id)
	return s >= 0 and _data[s / 128][s % 128].x + _data[s / 128][s % 128].y > now

## Ganti besar dan p1 di tempat.
func bentuk(id: int, r: float, p1: float) -> void:
	var s := _slot(id)
	if s < 0: return
	var t := _mm[s / 128].get_instance_transform_2d(s % 128)
	_mm[s / 128].set_instance_transform_2d(s % 128, Transform2D(Vector2(r, t.x.y), Vector2(p1, t.y.y), t.origin))

## Untuk bentuk yang mengikuti sesuatu.
func pindah(id: int, p: Vector2, r: float, ang := 0.0, p1 := 0.0, p2 := 0.0) -> void:
	var s := _slot(id)
	if World.miring and s / 128 in TEGAK: ang = World.layar(Vector2.from_angle(ang)).angle()
	if s >= 0: _mm[s / 128].set_instance_transform_2d(s % 128, Transform2D(Vector2(r, ang), Vector2(p1, p2), p.round()))

## Geser letaknya saja.
func geser(id: int, p: Vector2) -> void:
	var s := _slot(id)
	if s < 0: return
	var t := _mm[s / 128].get_instance_transform_2d(s % 128)
	t.origin = p.round()
	_mm[s / 128].set_instance_transform_2d(s % 128, t)

## Akhiri; pudar > 0 melompat ke 20% terakhir hidupnya.
func usai(id: int, pudar := 0.0) -> void:
	var s := _slot(id)
	if s < 0: return
	var d := _data[s / 128][s % 128]
	if d.x + d.y <= now: return
	d.y = pudar * 5.0
	d.x = now - d.y * 0.8 if pudar > 0.0 else -9.0
	_data[s / 128][s % 128] = d
	_mm[s / 128].set_instance_custom_data(s % 128, Color(d.x, d.y, d.z, d.w))

## Satu butir; v = laju di bidang tanah, vz = laju naik, g = gravitasi (0 = melayang).
func butir(k: int, p: Vector2, z: float, v: Vector2, vz: float, sec: float, pal: int, s := 1.0, g := 330.0, hambat := 1.2, tunda := 0.0) -> void:
	var l := 1 if k == B.KEPING or k == B.KELOPAK else 0
	var i: int = _bn[l]
	_bn[l] = (i + 1) % int(BUTIR[l])
	var m := _bm[l]
	m.set_instance_transform_2d(i, Transform2D(v, Vector2(vz, s), p))
	m.set_instance_color(i, Color(z, hambat, g, randf()))
	m.set_instance_custom_data(i, Color(now + tunda, sec, k, pal))

## Semburan butir ke arah dir dalam kipas +-lebar (PI = segala arah).
func pancar(n: int, k: int, p: Vector2, z: float, pal: int, dir: float, lebar: float, laju: float, naik: float, sec: float, s := 1.0, g := 330.0, hambat := 1.2, tunda := 0.0) -> void:
	if not view.grow(60.0).has_point(p): return
	for i in n:
		var v := Vector2.from_angle(dir + randf_range(-lebar, lebar)) * laju * randf_range(0.35, 1.0)
		v *= pipih(0.75)
		butir(k, p, z, v, naik * randf_range(0.4, 1.0), sec * randf_range(0.6, 1.0), pal, s if randf() < 0.6 else maxf(1.0, s - 1.0), g, hambat, tunda)

## Sosok sesaat dari bingkai sprite. mode 0 kilat, 1 jejak, 2 terkikis. atas = menyala di atas segalanya.
func siluet(tex: Texture2D, reg: Rect2, kaki: Vector2, naik: float, flip: bool, pal: int, mode: int, sec: float, atas := false) -> void:
	var pick := 0
	for i in SILUET:
		if _sil_t[i].x <= 0.0:
			pick = i
			break
		if _sil_t[i].x < _sil_t[pick].x: pick = i
	var s := _sil[pick]
	s.texture = tex
	s.region_rect = reg
	s.transform = World.tegak(kaki.round())
	s.offset = Vector2(-reg.size.x * 0.5, -reg.size.y - roundf(naik))
	s.flip_h = flip
	s.z_as_relative = not atas
	s.z_index = 111 if atas else 0
	s.self_modulate = Color(0.0, pal / 32.0, mode / 4.0, randf())
	s.visible = true
	_sil_t[pick] = Vector2(sec, sec)

## Waktu henti saat kena. Diambil yang terbesar, tidak dijumlah, dan dibatasi jatah per detik.
func henti(sec: float) -> void:
	sec = minf(sec * (0.6 if kurangi else 1.0), _jatah)
	if sec > _henti:
		_jatah -= sec - _henti
		_henti = sec

func lambat(skala: float, sec: float) -> void:
	_skala = skala
	_lambat = sec

func guncang(px: float) -> void: trauma = minf(1.0, maxf(trauma, sqrt(clampf(px, 0.0, 10.0) / 10.0)) + px * 0.008)
## Sentakan kamera searah pukulan.
func tendang(dir: Vector2, px: float) -> void:
	if not kurangi: _tendang = (_tendang + dir * px).limit_length(5.0)

func kilat(k: float) -> void:
	if kurangi or _nyata - _kilat_at < JEDA_KILAT: return
	_kilat_at = _nyata
	_kilat = clampf(k, 0.0, 0.75)

## Dunia meredup supaya jurus agung menonjol; tanda bahaya dan efek ada di atas pencahayaan jadi tetap terang.
func redup(k: float, sec: float) -> void:
	_gelap_mau = k
	_gelap_t = sec

## Gelombang kejut (px kuat); negatif = gelembung udara panas menetap.
func kejut(p: Vector2, r: float, kuat: float, sec := 0.35, tunda := 0.0) -> void:
	if kurangi or not view.grow(80.0).has_point(p): return
	if _gel.size() >= GEL: _gel.pop_front()
	_gel.append({"p": p, "r": r, "k": kuat, "t": -tunda, "m": sec})

func cahaya(p: Vector2, r: float, c: Color, e: float, sec: float) -> void:
	if lampu: lampu.add_light(p, r, c, e, sec)
## Lingkaran di bidang tanah: pipih di gaya klasik, bulat di 2,5D karena kanvasnya sudah memipihkan.
func pipih(k: float) -> Vector2: return Vector2(1.0, 1.0 if World.miring else k)
func riak(p: Vector2, r: float, k: float) -> void:
	if air and World.depth_at(p) > World.SHALLOW: air.drop(p, r, k)
func nanti(sec: float, f: Callable) -> void: _nanti.append([now + sec, f])

# ---------------------------------------------------------------- langkah
func _process(dt: float) -> void:
	if not World.ready_data(): return
	var rdt := dt / maxf(Engine.time_scale, 0.001)
	now += dt
	_nyata += rdt
	kurangi = Engine.get_meta("kurangi_efek", false)
	view = get_canvas_transform().affine_inverse() * get_viewport_rect()
	if not is_instance_valid(pl): pl = get_tree().get_first_node_in_group("player") as Node2D
	if pl == null: return
	for i in range(_nanti.size() - 1, -1, -1):
		if _nanti[i][0] <= now: (_nanti.pop_at(i)[1] as Callable).call()
	pantau.langkah(dt)
	for i in SILUET:
		if _sil_t[i].x <= 0.0: continue
		_sil_t[i].x -= dt
		_sil[i].visible = _sil_t[i].x > 0.0
		_sil[i].self_modulate.r = 1.0 - _sil_t[i].x / _sil_t[i].y
	for m: ShaderMaterial in [_mat, _tmat, _bmat]: m.set_shader_parameter("now", now)
	_bmat.set_shader_parameter("pemain", World.layar(pl.global_position) - Vector2(0, float(pl.z)))
	_bmat.set_shader_parameter("angin", World.layar(World.wind))
	_lubang()
	_waktu(rdt)
	_kamera(rdt)
	_layar(rdt)

## Letak sprite pemain untuk lubang siluet; sama dengan player.gd _draw.
func _lubang() -> void:
	var row: int = pl._row()
	var sink: float = pl._sink()
	var naik := float(pl.z)
	if pl.meditating: naik += roundf(3.0 + 1.5 * sin(pl._med_t * 1.8)) * pl._aura
	var kaki := World.layar(pl.global_position)
	for m: ShaderMaterial in [_mat, _tmat]: m.set_shader_parameter("pl_at", Vector4(roundf(kaki.x) - 12.0, roundf(kaki.y) + roundf(-naik) - 32.0 + sink, pl._frame() * 24, row * 32))
	for m: ShaderMaterial in [_mat, _tmat]: m.set_shader_parameter("pl_cut", Vector2(0.0 if pl.dead else 32.0 - sink, 1.0 if row == 2 and pl._muka().x < 0.0 else 0.0))

func _waktu(rdt: float) -> void:
	_jatah = minf(HENTI_PER_DETIK, _jatah + HENTI_PER_DETIK * rdt)
	var s := 1.0
	if _henti > 0.0:
		_henti -= rdt
		s = DIAM
	elif _lambat > 0.0:
		_lambat -= rdt
		s = _skala
	if Engine.time_scale != s: Engine.time_scale = s

func _kamera(rdt: float) -> void:
	if fx:                                  # Bus.shake dan fx tetap jalan; besarnya diolah di sini
		if fx._shake > 0.0: guncang(fx._shake)
		fx._shake = 0.0
	var cam := get_viewport().get_camera_2d()
	if World.miring and pl: cam = pl.cam
	if cam == null or fx == null: return
	trauma = maxf(0.0, trauma - TRAUMA_TURUN * rdt)
	_tendang = _tendang.move_toward(Vector2.ZERO, rdt * (18.0 + _tendang.length() * 14.0))
	var a := trauma * trauma * GUNCANG_PX * (0.2 if kurangi else 1.0)
	var off := (Vector2(_noise.get_noise_2d(_nyata * 11.0, 3.0), _noise.get_noise_2d(7.0, _nyata * 11.0)) * 2.0).limit_length(1.0) * a + _tendang
	off = off.round()
	var dasar: Vector2 = cam.offset - fx._cam_off if cam.offset == fx._cam_set else cam.offset
	cam.offset = dasar + off
	fx._cam_off = off                       # fx mengurangkannya lagi di bingkai berikut
	fx._cam_set = cam.offset

func _layar(rdt: float) -> void:
	if lampu == null: return
	_kilat = maxf(0.0, _kilat - rdt * 2.6)  # satu puncak lalu turun mulus, tanpa kedip
	_gelap_t -= rdt
	_gelap = move_toward(_gelap, _gelap_mau if _gelap_t > 0.0 else 0.0, rdt * 2.4)
	lampu._mat.set_shader_parameter("flash", _kilat if _kilat > 0.02 else -_gelap * lerpf(0.25, 1.0, lampu.daylight()))
	var n := 0
	for i in range(_gel.size() - 1, -1, -1):
		var g := _gel[i]
		g.t += rdt
		if g.t >= g.m: _gel.remove_at(i)
	for g in _gel:
		if g.t < 0.0: continue
		var u: float = g.t / g.m
		_gv[n] = Vector4(g.p.x, g.p.y, g.r * (1.0 - (1.0 - u) * (1.0 - u)) if g.k > 0.0 else g.r, g.k * (1.0 - u))
		n += 1
	if n > 0: lampu._mat.set_shader_parameter("vfx_gel", _gv)
	lampu._mat.set_shader_parameter("vfx_n", n)
