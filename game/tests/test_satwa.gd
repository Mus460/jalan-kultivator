extends SceneTree
## Uji musuh dan bos benua: tiap jenis muncul, menyerang, dan bisa mati; angka tingkat tinggi seimbang; tabel kemunculan utuh; surga bisa dijalani.
## WAKTU=60 ./run.sh headless --fixed-fps 60 -s res://tests/test_satwa.gd [-- --only=satwa|bos|surga --benih=11]
class Orang extends Node2D:
	var vel := Vector2.ZERO
	var z := 0.0
	var flying := false
	var facing := Vector2.RIGHT
	var kena: Array = []
	func _ready() -> void: add_to_group("player")
	func hurt(d: float, el: String, _dari: Vector2) -> void: kena.append([d, el])
	func apply_status(_s: String, _d: float) -> void: pass

var gagal := 0
var W: Node
var GS: Node
var D: GDScript
var Base: GDScript
var area: Node2D
var mgr: Node2D
var cb: Node2D
var pl: Orang
var mati: Array = []
const C := Vector2(2048, 2048)

func _initialize() -> void: _jalan.call_deferred()
func cek(ok: bool, s: String) -> void:
	if not ok:
		gagal += 1
		print("GAGAL ", s)

func _datar(peta: String) -> void:
	W.reset()
	W.ground.fill(W.G.GRASS)
	W.spawn = Vector2(700, 700)
	W.peta = peta
	W.tod = 0.5; W.rain = 0.0; W.fog = 0.0
	W.bos = {}
	GS.inv.clear()
	if area: area.free()
	area = Node2D.new()
	root.add_child(area)
	pl = Orang.new(); pl.position = C; area.add_child(pl)
	cb = load("res://actors/combat.gd").new(); area.add_child(cb)
	cb.set_physics_process(false)
	mgr = load("res://actors/enemies.gd").new()
	mgr.auto = false
	area.add_child(mgr)
	mgr.set_physics_process(false)
	mgr.player = pl
	mati.clear()

func _maju(dtk: float, tiap := Callable()) -> void:
	for i in int(dtk * 60.0):
		mgr._physics_process(1.0 / 60.0)
		cb._physics_process(1.0 / 60.0)
		pl.position = W.move(pl.position, pl.vel / 60.0)
		pl.vel = pl.vel.move_toward(Vector2.ZERO, 12.0)
		if pl.position.distance_to(C) > 120.0: pl.position = C
		if tiap.is_valid() and tiap.call(): return

func _jalan() -> void:
	await process_frame
	W = root.get_node("World"); GS = root.get_node("GS")
	GS.save_path = "user://save_uji_satwa.json"
	D = load("res://logic/data.gd")
	Base = load("res://actors/enemy_base.gd")
	root.get_node("Bus").enemy_killed.connect(func(k: String, _l: int, _p: Vector2) -> void: mati.append(k))
	var hanya := ""
	var benih := 11
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--only="): hanya = a.substr(7)
		if a.begins_with("--benih="): benih = int(a.substr(8))
	seed(benih)
	if hanya in ["", "satwa"]:
		for f: Callable in [_tabel, _angka, _satwa, _jarahan]: _uji(f)
	if hanya in ["", "bos"]: _uji(_bos)
	if hanya in ["", "surga"]: _uji(_surga)
	if area: area.free()
	print("LULUS" if gagal == 0 else "%d GAGAL" % gagal)
	quit(1 if gagal else 0)

## Galat skrip menghentikan fungsi tanpa menghentikan uji, jadi tiap bagian harus sampai ke baris terakhirnya.
func _uji(f: Callable) -> void: cek(f.call() == true, "%s berhenti di tengah" % f.get_method())

func _tabel() -> bool:
	var Sat: Dictionary = load("res://logic/peta/benua_satwa.gd").get_script_constant_map()
	for prov: String in D.Wil.PROVINSI:
		var bio: String = D.Wil.PROVINSI[prov].bioma
		var khas: String = D.Wil.PROVINSI[prov].khas
		var t: Dictionary = Sat.SPAWN.get(bio, {})
		var jenis := {}
		for g in [0, 1, 2, 3, 4, 5, 6, 8, 11]: cek(not t.get(g, {}).is_empty(), "%s: tanah %d kosong" % [bio, g])
		for g in t: for k: String in t[g]:
			cek(D.ENEMIES.has(k) and (D.TEMPUR.has(k) or Base.K.has(k)), "%s: musuh %s tidak dikenal" % [bio, k])
			if D.TEMPUR.get(k, {}).get("jatuh", {}).has(khas): jenis[k] = D.TEMPUR[k].get("langka", false)
		cek(jenis.values().count(false) >= 4 and jenis.values().count(true) == 1, "%s: jenis khas %s" % [bio, jenis])
	for k: String in Sat.ENEMIES:
		var d: Dictionary = Base.stat(k)
		cek(Sat.K.has(k), k + ": tanpa angka tempur")
		cek(root.get_node("Art").has(str(d.get("gambar", k))), k + ": belum punya gambar")
		for id: String in d.get("jatuh", {}): cek(D.ITEMS.has(id), "%s menjatuhkan %s" % [k, id])
	W.peta = "w82"
	cek(D.spawn_di("w82")[0].bajak >= 6, "bajak di pantai w82")
	cek(D.spawn_di("w33")[6].jagoan >= 6, "jagoan di jalan w33")
	return true

## Berapa pukulan sampai mati dan berapa gigitan sampai kalah tidak boleh bergeser dari tingkat 24 ke 85.
func _angka() -> bool:
	for lv: int in [24, 40, 60, 84]:
		var pukulan: float = Base.HP0 * Base.tumbuh(lv) / (10.0 * pow(1.2, lv) * (1.0 + 0.1 * (10 + (lv - 24) / 3)))      # pedang wajar, sama dengan test_ranah.gd
		var gigitan: float = 100.0 * pow(1.2, lv) / (Base.DMG0 * pow(1.2, lv))
		cek(pukulan > 3.0 and pukulan < 6.5 and gigitan > 10.0, "tingkat %d: %.1f pukulan, %.1f gigitan" % [lv, pukulan, gigitan])
	cek(is_equal_approx(Base.tumbuh(6), pow(1.22, 6)), "angka tingkat awal tidak berubah")
	return true

func _satwa() -> bool:
	var ids: Array = load("res://logic/peta/benua_satwa.gd").ENEMIES.keys()
	if D.PETA.has("surga"): ids += load("res://logic/peta/surga.gd").ENEMIES.keys()
	for k: String in ids:
		if D.ENEMIES[k].get("boss", false): continue
		_datar("w06" if k != "terlupa" else "w33")
		var e: Node2D = mgr.spawn(k, C + Vector2(110, 20), 85)
		cek(e.max_hp > 1e6 and e.max_hp < 1e13 and str(roundi(e.max_hp)).length() < 14, "%s: darah %s" % [k, e.max_hp])
		e.provoke()
		if D.TEMPUR[k].get("air", false):
			for i in 9: W.water[W.idx(C + Vector2(110 + (i % 3 - 1) * 16, 20 + (i / 3 - 1) * 16))] = 0.5
		var jurus := {}
		_maju(26.0, func() -> bool:
			if not is_instance_valid(e): return true
			if e.state == Base.S.ATTACK: jurus[e.atk] = true
			e.hp = e.max_hp * 0.6      # terluka supaya jurus pulih ikut teruji
			return jurus.size() >= 3 and pl.kena.size() > 1)
		var khas: Array = D.TEMPUR[k].jurus
		cek(khas.any(func(j: String) -> bool: return jurus.has(j)), "%s: tidak pernah memakai jurus khas (%s)" % [k, jurus.keys()])
		cek(not pl.kena.is_empty(), "%s: tidak pernah melukai pemain (%s)" % [k, jurus.keys()])
		if not is_instance_valid(e): continue
		_maju(4.0, func() -> bool: return not e._selam)
		e.hurt(1e15, "tanah", Vector2.ZERO)
		cek(e.dead and k in mati, k + ": tidak mati")
		_maju(1.6)
		cek(not mgr.list.any(func(x: Node2D) -> bool: return is_instance_valid(x) and x == e and not x.is_queued_for_deletion()), k + ": jasadnya tertinggal")
	# semua jurus di tabel benar-benar dipakai seseorang dan dikenal
	var S: Dictionary = load("res://actors/musuh/satwa.gd").JURUS
	for k: String in ids: for j: String in D.TEMPUR[k].get("jurus", []): cek(S.has(j), "%s: jurus %s tidak dikenal" % [k, j])
	return true

func _jarahan() -> bool:
	for r: Array in [["w82", 2], ["w33", 3], ["w56", 4], ["w06", 5]]:
		_datar(r[0])
		var bio: String = D.Wil.bioma(r[0])
		var langka: String = D.spawn_di(r[0])[1].keys()[-1]
		mgr.spawn(langka, C + Vector2(60, 0), 30).die()
		cek(cb.drops.any(func(o: Variant) -> bool: return o.id == "core%d" % r[1]), "%s: inti langka bukan core%d" % [r[0], r[1]])
		cek(GS.item_count(D.Wil.PROVINSI[D.Wil.provinsi(r[0])].khas) == 2, "%s: bahan khas dari %s (%s)" % [r[0], langka, bio])
	_datar("embun")
	for i in 30: mgr.spawn("wolf", C + Vector2(60, 0), 3).die()
	cek(not cb.drops.any(func(o: Variant) -> bool: return o.id.begins_with("core") and o.id != "core"), "inti benua bocor ke peta lama")
	return true

func _bos() -> bool:
	for k: String in ["shuo_duel", "wuming", "yanzhuo", "lingxiao", "yuncang"]:
		if not D.ENEMIES.has(k):
			cek(false, k + " belum ada")
			continue
		var info: Dictionary = D.ENEMIES[k]
		_datar(info.get("di", "surga"))
		var e: Node2D = mgr.spawn(k, C + Vector2(120, 0), info.lv)
		cek(root.get_node("Art").has(k), k + ": belum punya gambar")
		cek(e.is_boss and info.get("sekali", false) and info.has("syarat"), k + ": data bos")
		cek(e.max_hp > 60.0 * Base.HP0 * Base.tumbuh(info.lv), k + ": terlalu rapuh")
		e.provoke()
		var tb: Dictionary = e._tabel()
		for ph in [1, 2, 3]:
			cek(e.phase == ph, "%s: babak %d, seharusnya %d" % [k, e.phase, ph])
			var pakai := {}
			pl.kena.clear()
			var n := [0]
			_maju(30.0, func() -> bool:
				n[0] += 1
				if n[0] % 170 == 0: pl.position = C + Vector2.from_angle(randf() * TAU) * [20.0, 60.0, 110.0].pick_random()      # pemain tidak diam di satu jarak
				if e.state == Base.S.ATTACK: pakai[e.atk] = true
				return pakai.size() >= 4 and pl.kena.size() > 3)
			cek(pakai.size() >= 3, "%s babak %d: hanya memakai %s" % [k, ph, pakai.keys()])
			cek(ph == 1 or pakai.has(e._pembuka()), "%s babak %d: tanpa jurus pembuka %s (%s)" % [k, ph, e._pembuka(), pakai.keys()])
			cek(not pl.kena.is_empty(), "%s babak %d: tidak melukai" % [k, ph])
			for j: String in pakai: cek(tb.has(j), "%s: jurus %s di luar tabel" % [k, j])
			for h: Array in pl.kena: cek(h[0] < 100.0 * pow(1.2, info.lv) * 0.55, "%s babak %d: satu pukulan %.0f%% darah" % [k, ph, h[0] / pow(1.2, info.lv)])
			if ph < 3:
				if e.get("_hilang"): e._hilang = false
				_maju(3.0, func() -> bool: return e.hit_dist(pl.position) < 1e6)
				e.hp = e.max_hp * [0.0, 0.67, 0.34][ph]
				e.hurt(e.max_hp * 0.02, "tanah", Vector2.ZERO)
		_maju(3.0, func() -> bool: return not e.get("_hilang"))
		e.hurt(1e15, "tanah", Vector2.ZERO)
		cek(e._kalah > 0.0 and not e.dead, k + ": menyerah dulu, bukan langsung mati")
		_maju(3.0)
		cek(k in mati, k + ": kekalahannya tidak tercatat")
	# sarang cadangan: bos benua muncul walau peta tidak menyediakan tempatnya
	_datar("w33")
	cek(W.bos.get("shuo_duel", Vector2.ZERO) != Vector2.ZERO, "shuo_duel tanpa sarang")
	return true

## Tiga benih: semua tempat, warga, dan bos tercapai dengan berjalan kaki; ada nadi roh; musuhnya punya tempat; tidak ada satu pun tempat duduk.
func _surga() -> bool:
	if area: area.free()
	area = null
	var Art: Node = root.get_node("Art")
	var info: Dictionary = D.PETA.surga
	for n: String in info.gambar:
		cek(Art.has(n), "gambar " + n)
		if Art.has(n): cek(Vector2i(Image.load_from_file("res://art/%s.png" % n).get_size()) == info.gambar[n], "ukuran gambar " + n)
	for benih in [7, 21, 88]:
		W.reset()
		W.peta = "surga"
		load(info.gen).new().generate(benih)
		var lihat := {W.idx(W.spawn): true}
		var q := [W.idx(W.spawn)]
		while not q.is_empty():
			var i: int = q.pop_back()
			for st: int in [1, -1, 256, -256]:
				var j := i + st
				if lihat.has(j) or W.cliff[j] or W.solid[j] or (W.water[j] > 0.1 and W.ground[j] != W.G.BRIDGE) or W.obj[j] in W.TREES or W.obj[j] in [W.O.ROCK, W.O.CRYSTAL, W.O.LANTERN, W.O.ORE]: continue
				lihat[j] = true
				q.append(j)
		cek(lihat.size() > 9000, "surga terlalu sempit: %d petak" % lihat.size())
		var semua: Dictionary = W.tempat.merged(W.bos).merged({"gerbang": W.gerbang})
		for w: Dictionary in W.warga: semua[w.id] = w.pos
		for id: String in ["taman_pilar", "lingxiao", "yuncang", "gerbang"]: cek(semua.get(id, Vector2.ZERO) != Vector2.ZERO, "surga tanpa " + id)
		for id: String in semua: cek(lihat.has(W.idx(semua[id])), "surga %d: %s tidak terjangkau" % [benih, id])
		for id: String in D.NPCS: if D.NPCS[id].get("ada", {}).has("surga"): cek(semua.has(id), "surga tanpa warga " + id)
		cek(W.crystals.size() >= 4, "surga: nadi roh %d" % W.crystals.size())
		for b: Dictionary in W.buildings: cek(not ["bangku", "kursi", "takhta", "teh"].any(func(t: String) -> bool: return t in b.art), "ada tempat duduk di surga: " + b.art)
		cek(not W.tempat.has("bangku"), "ada bangku di surga")
		var tanah := {}
		for i in W.ground.size(): if W.water[i] <= 0.0: tanah[int(W.ground[i])] = true
		for k: String in load("res://logic/peta/surga.gd").ENEMIES:
			if not D.ENEMIES[k].get("boss", false): cek(tanah.keys().any(func(g: int) -> bool: return D.spawn_di("surga").get(g, {}).has(k)), "surga: %s tidak punya tempat" % k)
	return true
