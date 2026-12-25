extends "res://actors/enemy_base.gd"
## Satu petarung di medan perang: mewakili `jumlah` prajurit, atau murid-murid bernomor `orang`. Dijalankan medan_perang.gd lewat step(dt), kawan maupun lawan.
## Mewarisi musuh biasa supaya semua jurus pemain mengenainya tanpa aturan tambahan; otak dan gambarnya sendiri, jauh lebih ringan.
enum { KITA, LAWAN }
const JANGKAU := {"tombak": 21.0, "warga": 18.0, "panah": 135.0, "murid": 25.0, "jago": 28.0}
const JEDA := {"tombak": 1.1, "warga": 1.2, "panah": 2.0, "murid": 0.95, "jago": 1.05}      # detik antar pukulan; pukulan lambat lebih berat
const LAJU := {"tombak": 52.0, "warga": 47.0, "panah": 50.0, "murid": 68.0, "jago": 66.0}
const SAKTI := 105.0             # jangkauan jurus unsur

var sisi := KITA
var kelas := "tombak"
var jumlah := 0                  # prajurit yang diwakili
var orang: Array = []            # nomor murid yang diwakili
var nama := ""                   # tampil di atas kepala
var daya := 1.0
var petak := Vector2.ZERO        # tempatnya di barisan
var lari := false
var panji := false
var sorak := false
var dikeroyok := 0
var sasaran: Node2D
var _jatah := 0.2               # bagian darah yang masih bisa dihabiskan jurus pemain saat ini
var oleh_pemain := false         # pukulan terakhir datang dari pemain
var _ayun := 0.0
var _sakti := 4.0
var _jurus := false              # ayunan ini melepas jurus unsur
var _titik := Vector2.ZERO
var _mau := Vector2.ZERO
var _buru := 0.0                 # hitung mundur mencari sasaran baru
var _diam_t := 0.0
var _kunci := -1                 # bingkai yang sedang tergambar

## o: {sisi, kelas, tex, daya, hp, level, elemen, nama, jumlah, orang, petak, bahan (material)}
func siapkan(m: Node2D, o: Dictionary, p: Vector2) -> void:
	mgr = m
	for k: String in ["sisi", "kelas", "daya", "level", "elemen", "nama", "jumlah", "orang", "petak", "panji"]: if o.has(k): set(k, o[k])
	kind = "prajurit"
	laku = "rogue"               # dibaca render/vfx: susunan lembar 8 x 3
	d = {"tex": Vector2i(24, 32), "spd": LAJU[kelas], "mass": 1.0 if kelas != "jago" else 3.0, "r": 7.0, "res": {}, "poise": 9.0}
	radius = 7.0
	state = S.RETREAT            # musik bos dan indra musuh biasa mengabaikan keadaan ini
	max_hp = o.hp
	hp = max_hp
	transform = World.tegak(p)
	home = p
	_tex = Art.tex(o.tex, Vector2i(192, 96))
	material = o.get("bahan")
	_think = randf() * 0.2
	_buru = randf() * 0.4
	_anim = randf() * 4.0
	_sakti = randf_range(2.0, 6.0)
	face = Vector2.RIGHT
	add_to_group("enemies" if sisi == LAWAN else "bayang")

func sisa() -> int: return 0 if dead else ceili(jumlah * hp / max_hp)

func step(dt: float) -> void:
	if dead:
		_dying -= dt
		modulate.a = clampf(_dying, 0.0, 1.0)
		if _dying <= 0.0: queue_free()
		return
	_flash -= dt
	_bar -= dt
	stun_t -= dt
	freeze_t -= dt
	cd -= dt
	_sakti -= dt
	_jatah = minf(0.2, _jatah + 0.1 * dt)
	if burn_t > 0.0:
		burn_t -= dt
		_kurangi(max_hp * 0.03 * dt)
		if dead: return
	want = Vector2.ZERO
	if stun_t <= 0.0 and freeze_t <= 0.0:
		_think -= dt
		if _think <= 0.0:
			_think = randf_range(0.16, 0.24)
			_pikir()
		if _ayun > 0.0:
			_ayun -= dt
			if _ayun <= 0.0: _pukul()
		else: want = _mau
	else: _ayun = 0.0
	vel = vel.move_toward(want, 520.0 * dt)
	if vel.length_squared() > 4.0: _langkah(dt)
	_gambar_ulang()

func _langkah(dt: float) -> void:
	var delta := vel * dt
	var p := World.move(position, delta, 3.5)
	var maju := (p - position).length()
	if maju < delta.length() * 0.35 and want != Vector2.ZERO:
		_no_slip -= dt
		_diam_t += dt
		if _no_slip <= 0.0:
			var geser := Gerak.slip(position, delta, 3.5)
			if geser != Vector2.ZERO: p = World.move(position, geser, 3.5)
			else: _no_slip = 0.4
		if _diam_t > 0.7 and _path.is_empty():      # terhalang tebing atau tembok: minta jalur
			_diam_t = 0.0
			_path = mgr.jalur(position, _tuju())
	else: _diam_t = 0.0
	position = p
	_anim += maju * 0.16

func _tuju() -> Vector2: return mgr.pulang(sisi) if lari else sasaran.position if is_instance_valid(sasaran) and mgr.maju(sisi) else petak

## Arah jalan dan pilihan serangan; dipanggil lima kali sedetik.
func _pikir() -> void:
	_mau = Vector2.ZERO
	if sorak: return
	if lari:
		_ke(mgr.pulang(sisi), 1.3)
		return
	_buru -= 0.2
	if _buru <= 0.0 or not _sah(sasaran):
		_buru = randf_range(0.5, 0.9)
		sasaran = mgr.cari(self)
	var ada: bool = _sah(sasaran) and mgr.bertempur()
	var jarak := position.distance_to(sasaran.position) if ada else INF
	if ada and (mgr.maju(sisi) or jarak < (66.0 if kelas != "panah" else JANGKAU.panah)):
		face = position.direction_to(sasaran.position)
		if cd <= 0.0 and _sakti <= 0.0 and elemen != "" and jarak < SAKTI: return _mulai(true)
		if jarak <= JANGKAU[kelas]:
			if cd <= 0.0: _mulai(false)
			elif kelas == "panah" and jarak < 40.0: _ke(position - face * 40.0, 0.7)
			else: _mau = mgr.renggang(self)
			return
		_ke(sasaran.position, mgr.gesa(sisi))
	elif position.distance_to(petak) > 5.0: _ke(petak, 1.0)
	else:
		face = mgr.hadap(sisi)
		position = position.move_toward(petak, 1.0)

func _sah(e: Variant) -> bool: return is_instance_valid(e) and not e.dead and (e == mgr.pemain() or not e.lari)

func _ke(p: Vector2, k: float) -> void:
	while not _path.is_empty() and position.distance_to(World.center(_path[0])) < 9.0: _path.pop_front()
	var arah := position.direction_to(World.center(_path[0]) if not _path.is_empty() else p)
	face = arah
	_mau = (arah * float(d.spd) * k + mgr.renggang(self)).limit_length(float(d.spd) * maxf(k, 0.5) * 1.1)

## Ancang-ancang. Lawan yang mengincar pemain memberi tanda bahaya di tanah.
func _mulai(sakti: bool) -> void:
	_jurus = sakti
	_titik = sasaran.position
	_ayun = 0.55 if sakti else 0.42 if kelas == "jago" else 0.28
	cd = JEDA[kelas] * randf_range(0.9, 1.1)
	if sakti: _sakti = randf_range(5.0, 8.0)
	mgr.ancang(self, _titik, _ayun)

func _pukul() -> void:
	if _jurus: return mgr.jurus(self, _titik)
	if not _sah(sasaran): return
	if kelas == "panah": mgr.memanah(self, sasaran)
	elif position.distance_to(sasaran.position) < JANGKAU[kelas] + 9.0: mgr.pukul(self, sasaran, JEDA[kelas])

# ---------------------------------------------------------------- luka
## Dipanggil jurus dan tebasan pemain (actors/combat.gd).
func hurt(amount: float, element: String, knock: Vector2) -> void:
	if dead or amount <= 0.0 or sisi == KITA: return
	if freeze_t > 0.0 and element in ["phys", "tanah"]: amount *= 1.5
	# satu jurus menyapu belasan orang sekaligus: tanpa jatah ini barisan ratusan orang habis dalam sedetik dan pasukan sendiri tidak sempat maju
	amount *= mgr.tumpul
	var ak := _dao()
	if ak: amount *= ak.pengali(self, element)
	var liat := 0.3 if kelas == "jago" else 1.0      # robohnya jago mematahkan barisan, jadi ia harus dilawan dulu
	var cb := get_tree().get_first_node_in_group("combat")
	if element == "phys" and (cb == null or cb.sumber.is_empty()): amount = minf(amount, max_hp * 0.5 * liat)      # tebasan biasa; jurus dan pemicu Dao Tree memakai jatah bersama
	else:
		amount = minf(amount, max_hp * _jatah * liat)
		_jatah -= amount / max_hp / liat
	vel += knock * 0.7 / float(d.mass)
	oleh_pemain = true
	if element == "phys": Sfx.play("hit", global_position)
	Bus.damage_popup.emit(global_position + World.naik(Vector2(0, -26)), roundi(amount), element, false)
	mgr.terpukul(self, element)
	_kurangi(amount)

func apply_status(s: String, sec: float) -> void:
	if dead or sisi == KITA: return
	if kelas == "jago": sec *= 0.35
	match s:
		"burn": burn_t = maxf(burn_t, sec)
		"freeze": freeze_t = maxf(freeze_t, sec)
		"stun": stun_t = maxf(stun_t, sec)
		_: super(s, sec)

func kena(n: float) -> void:
	oleh_pemain = false
	_kurangi(n)

func _kurangi(n: float) -> void:
	hp -= n
	_flash = 0.09
	_bar = 3.0
	if hp <= 0.0: die()

func die(_loot := true, _hitung := true) -> void:
	if dead: return
	dead = true
	hp = 0.0
	_dying = 7.0
	bayang = []
	remove_from_group("enemies")
	remove_from_group("bayang")
	queue_redraw()
	mgr.roboh(self)
	var ak := _dao()
	if ak and oleh_pemain: ak.mati(self)

# ---------------------------------------------------------------- gambar
func _baris() -> int:
	var m := World.layar(face)
	return 2 if absf(m.x) >= absf(m.y) * 0.9 else 0 if m.y > 0.0 else 1
func _frame() -> int:
	if stun_t > 0.0: return 7
	if sorak: return 4 if fmod(_anim + Time.get_ticks_msec() * 0.002, 1.0) < 0.6 else 0
	if _ayun > 0.0: return 4
	if cd > JEDA[kelas] - 0.62 and cd > 0.0 and _ayun <= 0.0 and vel.length_squared() < 900.0: return 5
	return int(_anim) % 4 if vel.length_squared() > 60.0 else 0

## Digambar ulang hanya bila bingkainya berganti: 120 petarung tidak boleh menggambar tiap bingkai.
func _gambar_ulang() -> void:
	var k := _frame() + 8 * _baris() + 32 * int(World.layar(face).x < 0.0) + 64 * int(_flash > 0.0) + 128 * int(freeze_t > 0.0) + 256 * int(_bar > 0.0) + 512 * ceili(hp / max_hp * 16.0)
	if panji: k += 32768 * (Time.get_ticks_msec() / 110 % 64)
	if k == _kunci: return
	_kunci = k
	queue_redraw()

func _draw() -> void:
	var kol := _frame()
	var brs := _baris()
	var balik := brs == 2 and World.layar(face).x < 0.0
	if dead:
		draw_set_transform(Vector2(0, -4), -PI / 2.0)
		draw_texture_rect_region(_tex, Rect2(-12, -20, 24, 32), Rect2(168, 0, 24, 32), Color(0.62, 0.6, 0.68))
		draw_set_transform(Vector2.ZERO)
		return
	bayang = [_tex, Rect2(kol * 24, brs * 32, 24, 32), balik, 0.0]
	if not World.miring: draw_texture_rect(Art.tex("shadow", Vector2i(24, 10)), Rect2(-9, -4, 18, 8), false, Color(1, 1, 1, 0.75))
	if panji: _panji()
	var warna := Color(3, 3, 3) if _flash > 0.0 else Color(0.55, 0.85, 1.35) if freeze_t > 0.0 else Color.WHITE
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(-1.0 if balik else 1.0, 1.0))
	draw_texture_rect_region(_tex, Rect2(-12, -32, 24, 32), Rect2(kol * 24, brs * 32, 24, 32), warna)
	draw_set_transform(Vector2.ZERO)
	if _bar > 0.0 and kelas in ["murid", "jago"]:
		draw_rect(Rect2(-10, -37, 20, 4), Color("1a1420"))
		draw_rect(Rect2(-9, -36, maxf(1.0, roundf(18.0 * hp / max_hp)), 2), Color("6fd3a8") if sisi == KITA else Color("e2574c"))

## Tiang dan kain warna sekte, berkibar mengikuti angin.
func _panji() -> void:
	var c: Color = mgr.warna[sisi]
	var t := Time.get_ticks_msec() * 0.001
	var ke := -1.0 if World.wind.x < 0.0 else 1.0
	draw_rect(Rect2(6, -56, 2, 52), Color("3a2a22"))
	draw_rect(Rect2(5, -58, 4, 3), Color("e6bd62"))
	for i in 9:
		var y := roundf(sin(t * 6.0 - i * 0.75) * i * 0.22)
		var x := 7.0 + ke * i * 2.0
		draw_rect(Rect2(x, -55 + y, 2, 20 - i / 3), c.darkened(0.45))
		draw_rect(Rect2(x, -54 + y, 2, 18 - i / 3), c.darkened(0.16) if i % 4 == 3 else c)
	draw_rect(Rect2(7.0 + ke * 7.0, -48 + roundf(sin(t * 6.0 - 2.2) * 0.7), 4, 6), c.lightened(0.6))
