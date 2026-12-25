extends SceneTree
## Uji delapan jenis senjata: daya per detik satu sasaran dalam 15% dari pedang, dan tiap jenis menang di keadaan khasnya.
## Headless: -s res://tests/test_senjata.gd
const DT := 1.0 / 60.0
const S := preload("res://logic/jurus/senjata.gd")
const DAYA := 100.0
var W: Node
var GS: Node
var fails := 0
var pl: Node2D
var cb: Node2D
var sim: Node
var mobs: Node2D
var ak: Node2D

func _initialize() -> void:
	await process_frame
	W = root.get_node("World"); GS = root.get_node("GS")
	_setup()
	for t in ["_data", "_seimbang", "_khas", "_sifat", "_pemain"]:
		print("-- ", t)
		_reset()
		call("_t" + t)
	print("LULUS" if fails == 0 else "GAGAL %d" % fails)
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(GS.save_path + x)
	quit(mini(fails, 1))

func ok(c: bool, what: String) -> void:
	print("  ok   " if c else "  GAGAL ", what)
	if not c: fails += 1

func _mod(p: String, to: Node) -> Node:
	var n: Node = load(p).new()
	to.add_child(n)
	return n

func _setup() -> void:
	GS.save_path = "user://uji_senjata_%d.json" % OS.get_process_id()
	GS.new_game("api", 7)
	W.reset()
	var r := Node2D.new()
	root.add_child(r)
	var ents := Node2D.new()
	ents.name = "Entities"
	r.add_child(ents)
	pl = _mod("res://actors/player.gd", ents)
	mobs = _mod("res://actors/enemies.gd", ents)
	mobs.auto = false
	cb = _mod("res://actors/combat.gd", r)
	sim = _mod("res://world/sim.gd", r)
	ak = cb.get("senjata")
	if ak == null:      # combat.gd belum disambung
		ak = load("res://actors/senjata_aksi.gd").new()
		cb.add_child(ak)
	for n in [pl, mobs, cb, ak]: n.set_physics_process(false)
	sim.set_process(false)

func _reset() -> void:
	for e in get_nodes_in_group("enemies"): e.free()
	mobs.list.clear()
	cb.shots.clear(); cb.marks.clear(); cb._timers.clear()
	while not cb.drops.is_empty(): cb._remove_drop(0)
	for a in ["water", "base_water", "flow_x", "flow_y", "burn", "ice", "wall"]: W.get(a).fill(0.0)
	W.obj.fill(0); W.cliff.fill(0); W.ground.fill(W.G.STONE); W.ground0.fill(W.G.STONE)
	W.rain = 0.0; W.wind = Vector2.ZERO
	sim._active.clear()
	ak.terbang.clear(); ak._luka.clear(); ak.semangat_t = 0.0
	GS.hp = GS.max_hp(); GS.qi = GS.max_qi()
	pl.position = W.spawn; pl.vel = Vector2.ZERO; pl.dead = false; pl.facing = Vector2.RIGHT
	pl.move_override = Vector2.ZERO; pl.aim_override = W.spawn + Vector2(100, 0)

## Sasaran dengan nyawa tak habis. Tidak dijalankan mobs, jadi diam di tempat dan menghadap pemain kecuali diatur.
func sasaran(off: Vector2, kind := "boar") -> Node2D:
	var e: Node2D = mobs.spawn(kind, W.spawn + off, 5)
	e.max_hp = 1e9; e.hp = 1e9; e.face = -off.normalized()
	return e

func banyak(titik: Array) -> void:
	for p: Vector2 in titik: sasaran(p)

## Tekan serang terus selama sec detik, dengan pembulatan bingkai yang sama seperti player.gd. Mengembalikan luka per detik per satuan atk.
func serang(j: String, sec: float, arah := Vector2.RIGHT, tiap := Callable(), tahap := 2, murni := false) -> float:
	var foes: Array = get_nodes_in_group("enemies")
	var tempat := foes.map(func(e: Node2D) -> Vector2: return e.position)
	var i := 0
	var t := 0.0
	var tarik := 0.0
	var kena := true
	var c: Array = []
	for f in roundi(sec / DT):
		if tiap.is_valid(): tiap.call(f)
		if t <= 0.0:
			if j != "busur" or ak.tarikan(tarik) >= tahap:
				if j == "busur": i = tahap
				c = ak.baris(j, i); t = c[0]; kena = false; tarik = 0.0
			else: tarik += DT
		else:
			t -= DT
			if not kena and c[0] - t >= c[1]: kena = true; ak.tebas(j, i, W.spawn, arah, DAYA)
			if t <= 0.0: i = (i + 1) % ak.banyak(j)
		cb._physics_process(DT)
		ak._physics_process(DT)
		for k in foes.size():
			if not tiap.is_valid(): foes[k].vel = Vector2.ZERO
			foes[k].position = tempat[k]
	var total := 0.0
	for e in foes: total += (1e9 - e.hp) / (S.lawan(e.kind, e.laku, j) if murni else 1.0)
	return total / DAYA / sec

## Semua jenis pada keadaan yang sama; siap() menata sasaran. Mengembalikan jenis -> daya.
func semua(nama: String, siap: Callable, arah := Vector2.RIGHT, tiap := Callable(), murni := true) -> Dictionary:
	var out := {}
	for j: String in S.SENJATA:
		_reset()
		siap.call()
		out[j] = serang(j, 12.0, arah, tiap, 2, murni)
	print("  ", nama, ": ", ", ".join(out.keys().map(func(j: String) -> String: return "%s %.2f" % [j, out[j]])))
	return out

func juara(d: Dictionary) -> String: return d.keys().reduce(func(a: String, b: String) -> String: return a if d[a] >= d[b] else b)

func _t_data() -> void:
	ok(S.SENJATA.size() == 8 and S.AWALAN.values().all(func(j: String) -> bool: return S.SENJATA.has(j)), "delapan jenis, semua awalan dikenal")
	ok(S.jenis("") == "pedang" and S.jenis("gol3") == "golok" and S.jenis("kec5") == "kecapi", "jenis dari id barang")
	for m: String in S.LAWAN:
		var nilai: Array = S.LAWAN[m].values()
		ok(nilai.min() >= 0.6 and nilai.max() <= 1.4 and S.LAWAN[m].keys().all(func(j: String) -> bool: return S.SENJATA.has(j)), "kebal/rentan wajar: " + m)
	for a: String in S.AWALAN:
		if a == "ped": continue
		for i in range(1, 6): if not FileAccess.file_exists("res://art/ikon_%s%d.png" % [a, i]): ok(false, "ikon %s%d tidak ada" % [a, i])
		ok(FileAccess.file_exists("res://art/player_%s.png" % S.AWALAN[a]), "lembar pemain " + S.AWALAN[a])

func _t_seimbang() -> void:
	var d := semua("satu sasaran diam", func() -> void: sasaran(Vector2(22, 0)))
	# busur dinilai dari jaraknya sendiri; dari dekat memang lebih lemah
	_reset(); sasaran(Vector2(120, 0)); d.busur = serang("busur", 12.0, Vector2.RIGHT, Callable(), 2, true)
	for j: String in d: ok(absf(d[j] / d.pedang - 1.0) <= 0.15, "%s %.0f%% dari pedang" % [j, d[j] / d.pedang * 100.0])

func _t_khas() -> void:
	var baris := semua("empat berbaris", func() -> void: banyak([20, 36, 52, 68].map(func(x: int) -> Vector2: return Vector2(x, 0))))
	ok(juara(baris) == "tombak", "berbaris: tombak")
	var kipas := semua("lima mengipas", func() -> void: banyak([-1.3, -0.65, 0.0, 0.65, 1.3].map(func(a: float) -> Vector2: return Vector2.from_angle(a) * 44.0)))
	ok(juara(kipas) == "kipas", "gerombolan melebar: kipas")
	var batu := semua("golem", func() -> void: sasaran(Vector2(24, 0), "golem"), Vector2.RIGHT, Callable(), false)
	ok(juara(batu) == "palu", "kulit batu: palu")
	var jauh := semua("sasaran 250 px", func() -> void: sasaran(Vector2(250, 0)))
	ok(juara(jauh) == "busur" and jauh.busur > 0.0, "jauh: busur")
	var balik := semua("dari belakang", func() -> void: sasaran(Vector2(20, 0)).face = Vector2.RIGHT)
	ok(juara(balik) == "belati", "dari belakang: belati")
	var lari := func(_f: int) -> void:
		for e in get_nodes_in_group("enemies"): e.vel = Vector2(0, 80)
	var gerak := semua("sasaran terus bergerak", func() -> void: sasaran(Vector2(22, 0)), Vector2.RIGHT, lari)
	ok(juara(gerak) == "golok", "sasaran bergerak: golok")
	var meleset := semua("bidikan meleset 50 derajat, 90 px", func() -> void: sasaran(Vector2(90, 0)), Vector2.from_angle(0.87))
	ok(juara(meleset) == "kecapi" and meleset.kecapi > 0.0, "bidikan meleset: kecapi")
	# penembak 120 px: hanya pukulan penutup pedang yang mengembalikan pelurunya
	var balas := {}
	for j: String in S.SENJATA:
		if j in ["busur", "kecapi"]: continue      # keduanya memang sampai ke penembaknya
		_reset()
		var e := sasaran(Vector2(120, 0))
		cb.shoot("orb", W.spawn + Vector2(30, 0), Vector2.LEFT, DAYA, "enemy", true)
		ak.tebas(j, ak.banyak(j) - 1, W.spawn, Vector2.RIGHT, DAYA)
		for f in 90: cb._physics_process(DT)
		balas[j] = 1e9 - e.hp
	ok(juara(balas) == "pedang" and balas.pedang > DAYA, "peluru dipulangkan: pedang %s" % [balas])
	for d: Dictionary in [baris, kipas, batu, balik, gerak]:
		ok(d.values().min() < d.pedang, "pedang tidak pernah paling lemah (%.2f)" % d.pedang)

func _t_sifat() -> void:
	sasaran(Vector2(120, 0))
	var penuh := serang("busur", 6.0)
	_reset(); sasaran(Vector2(120, 0)); pl.vel = Vector2(90, 0)
	var jalan := serang("busur", 6.0)
	_reset(); sasaran(Vector2(24, 0))
	var dekat := serang("busur", 6.0)
	ok(jalan < penuh * 0.75 and dekat < penuh * 0.65, "busur lemah sambil jalan dan dari dekat (%.2f, %.2f, %.2f)" % [penuh, jalan, dekat])
	_reset(); sasaran(Vector2(120, 0))
	var cepat := serang("busur", 6.0, Vector2.RIGHT, Callable(), 0)
	ok(cepat < penuh * 0.85, "tarikan penuh lebih kuat daripada tembakan cepat (%.2f, %.2f)" % [penuh, cepat])
	_reset(); for x in [60, 90, 120]: sasaran(Vector2(x, 0))
	ak.tebas("busur", 2, W.spawn, Vector2.RIGHT, DAYA)
	for i in 60: ak._physics_process(DT)
	ok(get_nodes_in_group("enemies").filter(func(e: Node2D) -> bool: return e.hp < 1e9).size() == 2, "panah penuh menembus tepat dua musuh")
	_reset(); for a in [0.0, 2.0, 4.0]: sasaran(Vector2.from_angle(a) * 20.0)
	var ramai := serang("tombak", 6.0)
	_reset(); sasaran(Vector2(20, 0))
	ok(ramai < serang("tombak", 6.0) * 0.8, "tombak lemah saat dikerubungi")
	_reset(); sasaran(Vector2(60, 0))
	ak.tebas("kecapi", 0, W.spawn, Vector2.RIGHT, DAYA)
	ok(is_equal_approx(ak.semangat(), 0.25), "lagu kecapi menguatkan kawan")
	for i in 300: ak._physics_process(DT)
	ok(ak.semangat() == 0.0 and ak.terbang.is_empty(), "semangat habis, nada tidak tertinggal")
	_reset(); cb.shoot("orb", W.spawn + Vector2(30, 0), Vector2.LEFT, 5, "enemy")
	ak.tebas("kipas", 0, W.spawn, Vector2.RIGHT, DAYA)
	ok(cb.shots.all(func(s: Object) -> bool: return s.dead), "kipas menghapus peluru")
	_reset()
	var t: Vector2i = W.tile(W.spawn + Vector2(24, 0))
	W.obj[t.y * W.N + t.x] = W.O.ORE
	ak.tebas("palu", 0, W.spawn, Vector2.RIGHT, DAYA)
	ok(W.obj[t.y * W.N + t.x] != W.O.ORE and not cb.drops.is_empty(), "palu memecahkan bongkah bijih dan hasilnya jatuh")
	_reset(); sim.raise_wall(W.tile(W.spawn + Vector2(24, 0)), 8.0)
	var ada: float = W.wall[W.idx(W.spawn + Vector2(24, 0))]
	ak.tebas("palu", 0, W.spawn, Vector2.RIGHT, DAYA)
	ok(ada > 0.0 and W.wall[W.idx(W.spawn + Vector2(24, 0))] <= 0.01, "palu meruntuhkan dinding bumi (%.1f)" % ada)
	_reset()
	var e := sasaran(Vector2(22, 0))
	e.free()
	ak.tebas("golok", 2, W.spawn, Vector2.RIGHT, DAYA)
	ok(true, "menebas angin tidak error")

## Lewat player.gd: jalan yang sama dengan tetikus dan tombol sentuh. Dilewati selama titipannya belum terpasang.
func _t_pemain() -> void:
	if not pl.has_method("_pukul"): return print("  LEWAT: player.gd belum disambung")
	var id := {"pedang": "", "golok": "gol1", "tombak": "tom1", "palu": "pal1", "kipas": "kip1", "busur": "bus1", "belati": "bel1", "kecapi": "kec1"}
	for j: String in id:
		_reset()
		GS.alat.senjata = id[j]
		var e := sasaran(Vector2(120 if j == "busur" else 22, 0))
		var tekan := InputEventAction.new()
		tekan.action = "attack"; tekan.pressed = true
		pl._unhandled_input(tekan)
		var tempat := e.position
		for f in 360:
			if j == "busur" and f % 80 == 60: _lepas_serang()
			elif j == "busur" and f % 80 == 79: pl._unhandled_input(tekan)
			pl._physics_process(DT); cb._physics_process(DT); ak._physics_process(DT)
			e.position = tempat; e.vel = Vector2.ZERO; pl.position = W.spawn; pl.vel = Vector2.ZERO
		_lepas_serang()
		ok(pl._jenis == j and (1e9 - e.hp) / GS.atk() > 12.0, "%s lewat pemain: %.1f x atk dalam 6 detik" % [j, (1e9 - e.hp) / GS.atk()])
		for f in 60: pl._physics_process(DT)
		ok(pl._atk_t <= 0.0 and pl._tarik < 0.0, "%s berhenti setelah dilepas" % j)
	var jauh := func(tukar: bool) -> float:      # tukar tepat sesudah kena: jeda palu tidak boleh terlewati
		_reset()
		GS.quest = GS.D.misi("bara"); GS.alat.senjata = "pal1"; GS.alat.siaga = "tom1"
		var e := sasaran(Vector2(22, 0))
		var tempat := e.position
		pl._atk_t = 0.0; pl._hold_attack = true
		for f in 360:
			pl._physics_process(DT); cb._physics_process(DT); ak._physics_process(DT)
			if tukar and pl._atk_hit and pl._atk_t > 0.0 and pl._atk_i >= 0: GS.tukar_senjata()
			e.position = tempat; e.vel = Vector2.ZERO; pl.position = W.spawn; pl.vel = Vector2.ZERO
		pl._hold_attack = false
		return (1e9 - e.hp) / GS.atk()
	var biasa: float = jauh.call(false)
	var licik: float = jauh.call(true)
	ok(licik < biasa * 1.2, "menukar senjata tiap pukulan: %.1f, palu saja %.1f" % [licik, biasa])
	_reset(); GS.alat.senjata = ""; GS.alat.siaga = ""; GS.inv["gol1"] = 1
	GS.quest = 0
	ok(not GS.tukar_senjata(), "dua senjata siaga belum boleh di bab 1")
	ok(GS.pakai_alat("gol1") and GS.jenis_senjata() == "golok", "ganti senjata lewat Tas sejak awal")
	GS.quest = GS.D.misi("bara"); GS.inv["bus1"] = 1
	ok(GS.pakai_alat("bus1") and GS.alat.siaga == "gol1", "senjata lama pindah ke siaga")
	ok(GS.tukar_senjata() and GS.jenis_senjata() == "golok" and GS.alat.siaga == "bus1", "tukar senjata siaga")
	GS.save_game()
	GS.alat.siaga = ""
	ok(GS.load_game() and GS.alat.siaga == "bus1" and GS.alat.senjata == "gol1", "siaga ikut tersimpan")

func _lepas_serang() -> void:
	var e := InputEventAction.new()
	e.action = "attack"; e.pressed = false
	pl._unhandled_input(e)
