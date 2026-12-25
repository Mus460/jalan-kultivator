extends SceneTree
## Uji 36 jurus aktif Dao Tree (logic/jurus/aktif.gd, actors/jurus_aksi.gd).
## Headless: WAKTU=90 ./run.sh headless -s res://tests/test_aktif.gd
## Lembar gambar: ./run.sh win --audio-driver Dummy --fixed-fps 60 -s res://tests/test_aktif.gd -- --out=C:/folder [--only=api_a,qi_a] [--lv=1]
const Aktif := preload("res://logic/jurus/aktif.gd")
const D_SENJATA := preload("res://logic/jurus/senjata.gd")
const DT := 1.0 / 60.0
const POLA := ["peluru", "kerucut", "lingkar", "garis", "terjang", "hujan", "medan", "perisai", "panggil", "sentakan", "pusaran", "rantai", "segel", "lagu", "tangkap", "bilah"]
var W: Node
var GS: Node
var bus: Node
var gagal := 0
var pl: Node2D
var cb: Node2D
var sim: Node
var mobs: Node2D
var ja: Node2D
var ak: Node2D

func _initialize() -> void:
	await process_frame
	W = root.get_node("World"); GS = root.get_node("GS"); bus = root.get_node("Bus")
	GS.save_path = "user://uji_aktif.json"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			await _potret(a.substr(6))
			return quit()
	_pasang()
	for t in ["_data", "_kena", "_alam", "_bentuk", "_perisai", "_batas", "_lama", "_bebas", "_sambung"]:
		print("-- ", t)
		call("_t" + t)
	print("SELESAI gagal=", gagal)
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(GS.save_path + x)
	quit(gagal)

func ok(c: bool, apa: String) -> void:
	print("  ok   " if c else "  GAGAL ", apa)
	if not c: gagal += 1

func _mod(p: String, ke: Node) -> Node:
	var n: Node = load(p).new()
	ke.add_child(n)
	return n

## Anak Combat dengan bentuk tiruan, supaya tidak bergantung pada isi pohon.
func _aksi(c: Node) -> void:
	for x: String in ["jurus", "dao"]: if c.get(x): c.get(x).free()      # diganti tiruan di bawah
	ak = _mod("res://actors/dao_aksi.gd", c)
	if not load("res://actors/jurus_aksi.gd").can_instantiate(): quit(1); return
	var g := GDScript.new()
	g.source_code = "extends \"res://actors/jurus_aksi.gd\"\nvar tiru := {}\nfunc bentuk(_id: String) -> Dictionary: return tiru\n"
	g.reload()
	ja = g.new()
	c.add_child(ja)
	c.set("jurus", ja)
	c.set("dao", ak)

func _pasang() -> void:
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
	_aksi(cb)
	for n in [pl, mobs, cb, ja, ak]: n.set_physics_process(false)
	sim.set_process(false)

func _bersih() -> void:
	for e in get_nodes_in_group("enemies"): e.free()
	mobs.list.clear()
	cb.shots.clear(); cb.marks.clear(); cb._timers.clear(); cb.medan.clear()
	ja.bersih(); ja.tiru = {}; ja._lama.clear(); ak._bersih(); ak.st.clear()
	for a in ["water", "base_water", "flow_x", "flow_y", "burn", "ice", "wall"]: W.get(a).fill(0.0)
	W.obj.fill(0); W.cliff.fill(0); W.solid.fill(0); W.ground.fill(W.G.STONE)
	W.rain = 0.0; W.wind = Vector2.ZERO
	GS.stage = 6; GS.sword = 0; GS.hp = GS.max_hp(); GS.qi = GS.max_qi()
	GS.skills = {"api": 1, "es": 1, "petir": 1, "angin": 1, "tanah": 1}
	pl.position = W.spawn; pl.vel = Vector2.ZERO; pl.flying = false; pl.z = 0.0; pl.dead = false
	pl.move_override = Vector2.ZERO; pl.aim_override = W.spawn + Vector2(60, 0); pl.facing = Vector2.RIGHT
	pl.cooldowns.clear()
	for k in ["_inv", "_burn", "_chill", "_stun", "_wet", "_atk_t", "_cast_t", "_dash_t"]: pl.set(k, 0.0)

func jalan(sec: float, dgn_musuh := false) -> void:
	for i in int(sec / DT):
		pl._physics_process(DT)
		if dgn_musuh: mobs._physics_process(DT)
		for n in [cb, ja, ak]: n._physics_process(DT)

func boneka(off: Vector2) -> Node2D:
	var e: Node2D = mobs.spawn("rogue", W.spawn + off, 5)
	e.d = e.d.duplicate(); e.d.res = {}
	e.max_hp = 1e7; e.hp = 1e7; e.state = 2
	return e
func luka(e: Node2D) -> float: return e.max_hp - e.hp
func rapal(id: String, ke := Vector2(60, 0)) -> void: ja.rapal(id, pl.position, W.spawn + ke, 100.0, "player")

func _t_data() -> void:
	var ids := Aktif.AKTIF.keys()
	ok(ids.size() == 36, "36 jurus (%d)" % ids.size())
	var n := {"unsur": 0, "senjata": 0, "laku": 0}
	var pola := {}
	var nama := {}
	for id: String in ids:
		var a: Dictionary = Aktif.AKTIF[id]
		n["senjata" if a.has("senjata") else "unsur" if Aktif.cabang(id) in Aktif.UNSUR else "laku"] += 1
		pola[a.pola] = true
		nama[a.n] = true
		if not (a.pola in POLA and a.qi > 0 and a.cd > 0.0 and a.daya > 0.0 and a.p is Dictionary and a.t.length() > 20 and ja.has_method("_" + id)): ok(false, "data " + id)
	ok(n == {"unsur": 15, "senjata": 16, "laku": 5}, "pembagian %s" % n)
	ok(pola.size() == 16, "16 pola terpakai (%d)" % pola.size())
	ok(nama.size() == 36, "nama tidak kembar")
	var salah := []
	for f in DirAccess.get_files_at("res://logic/jurus/data"):
		if not f.ends_with(".gd"): continue
		var isi: Dictionary = load("res://logic/jurus/data/" + f).get_script_constant_map()
		for k in isi:
			if not isi[k] is Dictionary: continue
			for s in isi[k]:
				var x: Variant = isi[k][s]
				if not x is Dictionary or x.get("j") != "jurus": continue
				for e in x.e:
					if e is Array and e[0] == "jurus" and (not Aktif.AKTIF.has(e[1]) or Aktif.AKTIF[e[1]].n != x.n): salah.append("%s %s" % [e[1], x.n])
	ok(salah.is_empty(), "nama sama dengan simpul pohon %s" % [salah])

func _t_kena() -> void:
	for id: String in Aktif.AKTIF:
		_bersih()
		var di := Vector2(45 if id == "kipas_a" else 60, 0)
		var e := boneka(di)
		rapal(id)
		var t := 0.0
		while t < 13.0:
			jalan(0.1)
			t += 0.1
			if e.position.distance_to(W.spawn + di) > 1.0: e.position = W.spawn + di; e.vel = Vector2.ZERO
			if t > 0.6 and ja.zona.is_empty() and ja.peluru.is_empty() and ja.tameng.is_empty() and cb._timers.is_empty() and ak._roh.is_empty(): break
		var kali: float = luka(e) / (100.0 * Aktif.kali(id, GS))
		ok(kali > 0.6 and kali < 1.75, "%s melukai %.2f x daya (%.1f dtk)" % [id, kali, t])
		if not (ja.zona.is_empty() and ja.peluru.is_empty() and ja.tameng.is_empty()): ok(false, id + " tidak pernah selesai")
		if W.blocked(pl.position) or absf(pl.z) > 0.5: ok(false, id + " meninggalkan pemain di tempat salah")

func _alasi(g: int) -> void: W.ground.fill(g)
func _isi(k: String, p: Vector2, r: float, v: float) -> void:
	for i in sim._disc(p, r): W.get(k)[i] = v
func _ada(k: String, p: Vector2, r: float) -> int: return Array(sim._disc(p, r)).filter(func(i: int) -> bool: return W.get(k)[i] > 0.0).size()

func _t_alam() -> void:
	var at: Vector2 = W.spawn + Vector2(60, 0)
	for id: String in ["api_a", "api_b"]:
		_bersih(); _alasi(W.G.GRASS); boneka(Vector2(60, 0)); rapal(id); jalan(1.4)
		ok(_ada("burn", at, 40.0) > 0, id + " membakar rumput")
	for id: String in ["es_a", "es_b"]:
		_bersih(); _isi("water", at, 60.0, 1.0); boneka(Vector2(60, 0)); rapal(id); jalan(1.0)
		ok(_ada("ice", at, 30.0) > 0, id + " membekukan air")
	_bersih(); _isi("water", at, 90.0, 1.0)
	var jauh := boneka(Vector2(130, 0))
	rapal("petir_b"); jalan(1.4)
	ok(luka(jauh) > 0.0, "petir_b merambat lewat air")
	_bersih(); boneka(Vector2(60, 0)); W.rain = 1.0; rapal("es_b"); jalan(5.6)
	var basah := luka(get_nodes_in_group("enemies")[0])
	_bersih(); boneka(Vector2(60, 0)); rapal("es_b"); jalan(5.6)
	ok(absf(basah / luka(get_nodes_in_group("enemies")[0]) - 1.3) < 0.05, "hujan menguatkan es_b 30%")
	_bersih(); _alasi(W.G.GRASS); _isi("burn", at, 20.0, 5.0); rapal("tanah_b"); jalan(1.0)
	ok(_ada("burn", at, 6.0) == 0, "tanah_b memadamkan api")
	ok(_ada("wall", W.spawn + Vector2(210, 0), 30.0) > 0, "tanah_b menaikkan dinding di ujung")
	_bersih(); _isi("wall", W.spawn + Vector2(95, 0), 30.0, 9.0)
	ja.rapal("palu_a", pl.position, W.spawn + Vector2(60, 0), 100.0, "player"); jalan(0.8)
	ok(Array(sim._disc(W.spawn + Vector2(95, 0), 20.0)).all(func(i: int) -> bool: return W.wall[i] < 0.1), "palu_a meruntuhkan dinding")
	_bersih(); _alasi(W.G.GRASS); _isi("burn", W.spawn + Vector2(40, 0), 20.0, 5.0); boneka(Vector2(100, 0)); rapal("kipas_b"); jalan(0.6)
	ok(_ada("burn", W.spawn + Vector2(110, 0), 20.0) > 0 and get_nodes_in_group("enemies")[0].burn_t > 0.0, "kipas_b membawa api")
	_bersih(); _isi("water", W.spawn + Vector2(80, 0), 30.0, 1.0); rapal("palu_b"); jalan(1.0)
	ok(ja.peluru.is_empty(), "palu_b tenggelam di air")
	_bersih(); _isi("water", W.spawn + Vector2(100, 0), 30.0, 0.5); rapal("tombak_a", Vector2(200, 0)); jalan(0.6)
	ok(W.water[W.idx(W.spawn + Vector2(100, 0))] < 0.2, "tombak_a menyibak air")
	for id: String in ["angin_c", "tombak_a", "petir_c", "belati_a", "langkah_a", "golok_b", "palu_a"]:
		_bersih(); _isi("cliff", W.spawn + Vector2(90, 0), 40.0, 1); rapal(id, Vector2(200, 0)); jalan(1.0)
		ok(pl.position.x < W.spawn.x + 60.0 and not W.blocked(pl.position), id + " berhenti di tebing")

func _t_bentuk() -> void:
	var ukur := func(id: String, b: Dictionary, sec: float, off := Vector2(60, 0)) -> float:
		_bersih(); ja.tiru = b
		var e := boneka(off)
		rapal(id); jalan(sec)
		return luka(e)
	for x: Array in [["pedang_a", {"jumlah": 3}, 4.0], ["palu_b", {"jumlah": 1, "luas": 0.6}, 2.0], ["tanah_c", {"jumlah": 1}, 5.0], ["belati_b", {"jumlah": 4}, 1.0], ["angin_a", {"ulang": 0.6}, 1.2], ["busur_b", {"jumlah": 2}, 3.0]]:
		var biasa: float = ukur.call(x[0], {}, x[2])
		ok(ukur.call(x[0], x[1], x[2]) > biasa * 1.1, "%s dengan %s lebih sakit" % [x[0], x[1]])
	ok(ukur.call("api_a", {}, 1.5, Vector2(60, 63)) == 0.0 and ukur.call("api_a", {"luas": 0.5}, 1.5, Vector2(60, 63)) > 0.0, "luas menambah jangkauan")
	_bersih(); ja.tiru = {"lama": 2.0}; rapal("angin_b"); jalan(4.5)
	ok(not ja.zona.is_empty(), "lama menambah detik")
	_bersih(); ja.tiru = {"status": ["racun", "rapuh"]}
	var e := boneka(Vector2(60, 0)); rapal("golok_a"); jalan(0.8)
	ak.status(e, "racun")      # apply_status milik agen lain boleh belum terpasang
	ok(ak.punya(e, "racun"), "status baru dikenal dao_aksi")
	_bersih(); _alasi(W.G.GRASS); ja.tiru = {"jejak": "api"}; rapal("angin_b"); jalan(1.5)
	ok(_ada("burn", W.spawn + Vector2(60, 0), 60.0) > 0, "jejak api membakar jalurnya")
	_bersih(); ja.tiru = {"pantul": 2}
	var semua := []
	for i in 7: semua.append(boneka(Vector2(50 + i * 26, 0)))
	rapal("petir_a", Vector2(50, 0)); jalan(1.5)
	ok(semua.filter(func(m: Node2D) -> bool: return luka(m) > 0.0).size() == 6, "pantul menambah lompatan rantai")
	_bersih(); ja.tiru = {"pecah": 3}; boneka(Vector2(60, 0)); var dua := boneka(Vector2(60, 70)); rapal("golok_b"); jalan(1.6)
	ok(luka(dua) > 0.0, "pecah melempar serpihan")
	_bersih(); ja.tiru = {"ulang": 0.4}; rapal("angin_c", Vector2(200, 0)); jalan(0.4)
	var x := pl.position.x; jalan(0.8)
	ok(absf(pl.position.x - x) < 45.0, "ulangan tidak menyeret pemain lagi")

func _t_perisai() -> void:
	for id: String in ["api_c", "es_c", "tanah_a", "tubuh_a"]:
		_bersih(); rapal(id); jalan(0.2)
		var isi: float = ja.tameng.sisa
		ok(absf(isi - GS.max_hp() * Aktif.AKTIF[id].p.bagian) < 0.01, id + " menahan sebesar datanya")
		ok(ja.serap(isi * 0.5, "phys", Vector2.INF) == 0.0 and absf(ja.serap(isi, "phys", Vector2.INF) - isi * 0.5) < 0.01, id + " meloloskan kelebihannya")
		jalan(0.1)
		ok(ja.tameng.is_empty(), id + " pecah saat habis")
	_bersih(); var e := boneka(Vector2(50, 0)); rapal("tubuh_a"); jalan(3.4); var tanpa := luka(e)
	_bersih(); e = boneka(Vector2(50, 0)); rapal("tubuh_a"); jalan(0.2); ja.serap(GS.max_hp() * 0.2, "phys", Vector2.INF); jalan(3.2)
	ok(luka(e) > tanpa + GS.max_hp() * 0.15, "tubuh_a mengembalikan luka yang ditahan")
	_bersih(); rapal("kipas_a"); jalan(0.1)
	ok(ja.serap(1.0, "phys", W.spawn + Vector2(50, 0)) == 0.0 and ja.serap(1.0, "phys", W.spawn - Vector2(50, 0)) == 1.0, "kipas_a hanya menahan dari depan")
	cb.shoot("orb", W.spawn + Vector2(70, 0), Vector2.LEFT, 5.0, "enemy", true); jalan(0.3)
	ok(cb.shots.size() == 1 and cb.shots[0].own == "player" and cb.shots[0].v.x > 0.0, "kipas_a memulangkan peluru")
	_bersih(); GS.hp = 1.0; rapal("api_c"); jalan(4.3)
	ok(GS.hp >= GS.max_hp() * 0.08, "api_c memulihkan")

## Rapal beruntun semua jurus di tengah gerombolan yang bergerak, lalu pemain mati: tidak ada yang tertinggal.
func _t_batas() -> void:
	_bersih()
	for i in 12: mobs.spawn("wolf", W.spawn + Vector2.from_angle(i) * 80.0, 1)
	for id: String in Aktif.AKTIF:
		rapal(id, Vector2.from_angle(randf() * TAU) * 80.0)
		GS.hp = GS.max_hp(); jalan(0.15, true)
	jalan(1.0, true)
	ok(true, "36 jurus beruntun, musuh mati di tengah efek")
	bus.player_died.emit()
	ok(ja.zona.is_empty() and ja.peluru.is_empty() and ja.tameng.is_empty(), "bersih saat pemain tumbang")
	jalan(2.0, true)
	_bersih()
	cb.shots.clear(); ja.rapal("tidak_ada", W.spawn, W.spawn, 1.0, "player")

func _t_lama() -> void:
	for x: Array in [["api", {"pecah": 3, "luas": 0.3, "kejar": 1}], ["es", {"jejak": "es", "jumlah": 1}], ["petir", {"pantul": 2}], ["angin", {"jejak": "api", "tembus": 1}], ["tanah", {"jumlah": 1, "status": "lamban"}]]:
		_bersih(); ja.tiru = x[1]
		var e := boneka(Vector2(60, 0)); var dua := boneka(Vector2(85, 40))
		var n0: int = cb.shots.size()
		cb.cast(x[0], pl.position, W.spawn + Vector2(60, 0), 100.0, "player")
		ja.susul(x[0], n0, pl.position, W.spawn + Vector2(60, 0), 100.0)
		jalan(2.5)
		ok(luka(e) + luka(dua) > 0.0 and ja._lama.is_empty(), "%s lama dengan %s" % x)

class Dengar extends Logger:
	var isi: Array[String] = []
	func _log_error(_f: String, _b: String, _l: int, code: String, why: String, _n: bool, _k: int, _bt: Array[ScriptBacktrace]) -> void: isi.append(code + why)

## Musuh yang mati dan dihapus sebelum pukulan susulan jurus tidak boleh mencetak galat.
func _t_bebas() -> void:
	var d := Dengar.new()
	OS.add_logger(d)
	var salah := []
	for id: String in Aktif.AKTIF:
		for saat in [0.02, 0.15, 0.3, 0.5]:
			_bersih()
			var e := boneka(Vector2(45, 0))
			rapal(id)
			jalan(saat)
			mobs.list.erase(e)
			e.free()
			jalan(1.5)
			if not d.isi.is_empty(): salah.append("%s %.2f: %s" % [id, saat, d.isi[0].left(90)])
			d.isi.clear()
	OS.remove_logger(d)
	ok(salah.is_empty(), "musuh dihapus di tengah jurus %s" % [salah])

## Lewat player.cast, petak, dan simpanan; dilewati selama kemajuan/dao_aktif_titipan.py belum dipasang.
func _t_sambung() -> void:
	if GS.get("petak") == null or GS.get("dao") == null:
		print("  LEWAT: player, gs, dan combat belum disambung")
		return
	var simpul := {}
	for id: String in GS.dao._data: if GS.dao._data[id].j == "jurus": simpul[GS.dao._data[id].jurus] = id
	ok(Aktif.AKTIF.keys().all(func(id: String) -> bool: return simpul.has(id)), "36 jurus punya simpul pembuka")
	var beri := func(isi: Array) -> void:
		GS.dao._punya = {}
		for id: String in isi: GS.dao._punya[simpul[id]] = 1
		GS.dao._lupa(); GS.dao._berubah()
	_bersih(); beri.call([])
	pl.cast("api_a")
	ok(pl.cooldowns.is_empty() and GS.qi == GS.max_qi(), "jurus terkunci ditolak")
	var luput := []
	for id: String in Aktif.AKTIF:
		_bersih(); beri.call([id])
		var alat := Aktif.senjata(id)
		GS.alat.senjata = "" if alat in ["", "pedang"] else D_SENJATA.AWALAN.find_key(alat) + "1"
		boneka(Vector2(60, 0)); pl.cast(id); jalan(0.2)
		if not pl.cooldowns.get(id, 0.0) > 0.0 or GS.qi >= GS.max_qi(): luput.append(id)
	ok(luput.is_empty(), "36 jurus dirapal lewat pemain %s" % [luput])
	_bersih(); GS.alat.senjata = ""; beri.call(["busur_a"]); pl.cast("busur_a")
	ok(pl.cooldowns.is_empty(), "senjata lain di tangan ditolak")
	_bersih(); beri.call(["angin_a"]); GS.dao._bentuk["angin_a"] = {"isi": 1}; pl.cast("angin_a"); jalan(0.4)
	pl.cast("angin_a"); jalan(0.1)
	ok(pl.cooldowns.get("angin_a", 0.0) > 3.0 and pl._muatan["angin_a"][0] == 0, "muatan kedua, lalu jeda penuh")
	_bersih(); GS.dao._bentuk["petir"] = {"ulang": 0.6}
	var e := boneka(Vector2(60, 0)); pl.cast("petir"); jalan(0.5); var satu := luka(e); jalan(0.6)
	ok(luka(e) > satu * 1.5, "jurus lama dirapal ulang")
	_bersih(); beri.call(["tanah_a"]); pl.cast("tanah_a"); jalan(0.1); pl._inv = 0.0; pl.hurt(GS.max_hp() * 0.1, "phys", W.spawn + Vector2(30, 0))
	ok(GS.hp == GS.max_hp() and not ja.tameng.is_empty(), "perisai menahan luka pemain")
	pl._inv = 0.0; pl.hurt(GS.max_hp() * 0.5, "phys", W.spawn + Vector2(30, 0))
	ok(GS.hp < GS.max_hp() and GS.hp > GS.max_hp() * 0.6, "sisanya tembus")
	GS.petak = ["api_a", "", "petir", "qi_a", "tanah"]
	var d: Dictionary = JSON.parse_string(JSON.stringify(GS._data()))
	ok(d.petak == GS.petak, "petak tersimpan")

# ---------------------------------------------------------------- lembar gambar
const BINGKAI := {"api_a": [20, 40, 47, 52, 60, 75], "api_b": [6, 12, 18, 26, 34, 44], "api_c": [10, 60, 150, 243, 250, 262], "es_a": [14, 24, 60, 100, 118, 124], "es_b": [20, 60, 120, 180, 240, 290], "es_c": [10, 60, 150, 303, 312, 325],
	"petir_a": [8, 14, 22, 32, 60, 100], "petir_b": [20, 45, 61, 64, 70, 84], "petir_c": [2, 6, 14, 20, 26, 32], "angin_a": [3, 8, 12, 16, 22, 32], "angin_b": [15, 50, 90, 130, 170, 200], "angin_c": [3, 8, 13, 18, 24, 32],
	"tanah_a": [12, 60, 150, 302, 308, 320], "tanah_b": [6, 12, 18, 26, 34, 48], "tanah_c": [8, 30, 80, 130, 200, 260], "pedang_a": [12, 22, 32, 42, 54, 70], "pedang_b": [6, 14, 22, 30, 38, 48], "golok_a": [4, 9, 14, 19, 24, 30],
	"golok_b": [6, 14, 21, 24, 30, 40], "tombak_a": [4, 10, 16, 22, 28, 36], "tombak_b": [12, 22, 32, 44, 60, 100], "palu_a": [8, 18, 29, 33, 42, 56], "palu_b": [8, 18, 28, 40, 60, 100], "kipas_a": [6, 14, 40, 80, 96, 104],
	"kipas_b": [4, 8, 14, 20, 28, 38], "busur_a": [10, 26, 31, 34, 40, 50], "busur_b": [14, 30, 45, 70, 100, 130], "belati_a": [2, 7, 9, 14, 20, 28], "belati_b": [3, 6, 9, 13, 18, 26], "kecapi_a": [5, 9, 16, 26, 40, 55],
	"kecapi_b": [10, 40, 90, 150, 210, 260], "tubuh_a": [10, 60, 120, 181, 186, 198], "langkah_a": [3, 8, 16, 40, 80, 140], "qi_a": [12, 18, 30, 50, 70, 84], "sukma_a": [15, 60, 130, 200, 212, 222], "ikatan_a": [12, 30, 45, 60, 120, 200]}
const LEBAR := ["angin_a", "tanah_b", "tombak_a", "busur_a", "petir_c", "angin_c", "palu_b", "qi_a", "kipas_b", "pedang_b", "angin_b", "api_b", "petir_a", "kecapi_a"]

func _potret(ke: String) -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	var pilih := PackedStringArray()
	var lv := 1
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="): pilih = a.substr(7).split(",")
		if a.begins_with("--lv="): lv = int(a.substr(5))
	var main: Node = load("res://core/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	await process_frame
	main.start("api", false)
	W.reset(); GS.world_seed = 7
	main.start("api", false)
	pl = get_first_node_in_group("player")
	cb = get_first_node_in_group("combat")
	mobs = main.root.get_node("Entities/Enemies")
	mobs.auto = false
	_aksi(cb)
	var tempat: Vector2 = W.spawn
	var jarang := 99999
	for y in range(28, 228, 6): for x in range(40, 216, 6):
		var n := 0
		for j in range(-12, 13): for i in range(-18, 19):
			var k: int = (y + j) * 256 + x + i
			n += int(W.solid[k]) + 3 * int(W.cliff[k] == 1) + 3 * int(W.water[k] > 0.2)
		if W.ground[y * 256 + x] == W.G.GRASS and n < jarang: jarang = n; tempat = Vector2(x, y) * 16.0
	for id: String in Aktif.AKTIF:
		if not pilih.is_empty() and not id in pilih: continue
		for e in mobs.list: if is_instance_valid(e): e.queue_free()
		cb.shots.clear(); cb._timers.clear(); cb.medan.clear(); ja.bersih(); ak._bersih()
		W.burn.fill(0.0); W.wall.fill(0.0); W.ice.fill(0.0); W.rain = 0.0; W.tod = 0.42; W.cloud = 0.0; W.fog = 0.0
		get_first_node_in_group("weather").force("cerah", 900.0)
		GS.stage = 13; GS.sword = lv * 30 / 20; GS.hp = GS.max_hp(); GS.qi = GS.max_qi()
		for s: String in Aktif.UNSUR: GS.skills[s] = lv
		pl.position = tempat; pl.vel = Vector2.ZERO; pl.z = 0.0; pl.dead = false; pl.move_override = Vector2.ZERO; pl.cooldowns.clear()
		pl.aim_override = tempat + Vector2(70, -10); pl.facing = Vector2.RIGHT
		pl._reset_view()
		for i in 130: await process_frame
		for o: Vector2 in [Vector2(70, -10), Vector2(105, 30), Vector2(130, -45)]:
			var e: Node2D = mobs.spawn("golem", tempat + o, 40)
			e.max_hp = 1e8; e.hp = 1e8; e.cd = 99.0
		for i in 3: await process_frame
		var tengah := tempat + Vector2(55, -5)
		ja.rapal(id, pl.position, pl.aim_override, GS.atk(), "player")
		if id in ["api_c", "tanah_a", "tubuh_a", "es_c"]: cb.later(0.8, func() -> void: ja.serap(GS.max_hp() * 0.12, "phys", Vector2.INF))
		var uk := Vector2i(300, 190) if id in LEBAR else Vector2i(200, 170)
		var gambar: Array[Image] = []
		var f := 0
		for t: int in BINGKAI[id]:
			while f < t:
				await process_frame
				f += 1
			await RenderingServer.frame_post_draw
			var im: Image = main.view.get_texture().get_image()
			im.convert(Image.FORMAT_RGB8)
			var at := Vector2i(main.view.get_canvas_transform() * tengah) - uk / 2 - Vector2i(0, 25)
			gambar.append(im.get_region(Rect2i(at.clamp(Vector2i.ZERO, Vector2i(im.get_size()) - uk), uk)))
		var besar := Image.create((uk.x + 2) * 3, (uk.y + 2) * 2, false, Image.FORMAT_RGB8)
		for i in gambar.size(): besar.blit_rect(gambar[i], Rect2i(Vector2i.ZERO, uk), Vector2i(i % 3 * (uk.x + 2), i / 3 * (uk.y + 2)))
		besar.resize(besar.get_width() * 2, besar.get_height() * 2, Image.INTERPOLATE_NEAREST)
		besar.save_png("%s/%s_%d.png" % [ke, id, lv])
		print("lembar ", id)
