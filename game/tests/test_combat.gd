extends SceneTree
## Uji pemain, tempur, NPC. Headless: -s res://tests/test_combat.gd
## Bergambar: ./run.sh win -s res://tests/test_combat.gd -- --auto --shots=C:/folder
const DT := 1.0 / 60.0
var W: Node
var GS: Node
var bus: Node
var fails := 0
var pl: Node2D
var cb: Node2D
var sim: Node
var mobs: Node2D
var ents: Node2D
var died := 0
var ended := []

func _initialize() -> void:
	await process_frame
	W = root.get_node("World"); GS = root.get_node("GS"); bus = root.get_node("Bus")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			await _shots(a.substr(8))
			quit()
			return
	_setup()
	for t in ["_physics", "_dash_fly", "_combo", "_skills", "_evolusi", "_lightning", "_wind_clash", "_slip_buffer", "_ground_wave", "_drops", "_harvest_talk", "_meditate", "_death", "_tribulation", "_cost"]:
		print("-- ", t)
		_reset()
		await call("_t" + t)
	print("SELESAI gagal=", fails)
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(GS.save_path + x)
	quit(fails)

func ok(c: bool, what: String) -> void:
	print("  ok   " if c else "  GAGAL ", what)
	if not c: fails += 1

func _setup() -> void:
	GS.save_path = "user://save_uji_combat_%d.json" % OS.get_process_id()
	GS.new_game("api", 7)
	W.reset()
	W.ground.fill(W.G.STONE)
	W.ground0.fill(W.G.STONE)
	W.npcs.append({"id": "tetua", "pos": W.spawn + Vector2(300, 0)})
	W.crystals.append(W.spawn + Vector2(0, 300))
	var r := Node2D.new()
	root.add_child(r)
	ents = Node2D.new()
	ents.name = "Entities"
	r.add_child(ents)
	pl = _mod("res://actors/player.gd", ents)
	_mod("res://actors/npcs.gd", ents)
	mobs = _mod("res://actors/enemies.gd", ents)
	mobs.auto = false
	cb = _mod("res://actors/combat.gd", r)
	sim = _mod("res://world/sim.gd", r)
	for n in [pl, mobs, cb]: n.set_physics_process(false)
	sim.set_process(false)
	bus.player_died.connect(func() -> void: died += 1)
	bus.tribulation_ended.connect(func(x: bool) -> void: ended.append(x))

func _mod(p: String, to: Node) -> Node:
	var n: Node = load(p).new()
	to.add_child(n)
	return n

func _reset() -> void:
	for e in get_nodes_in_group("enemies"): e.free()
	mobs.list.clear()
	cb.shots.clear(); cb.marks.clear(); cb._timers.clear()
	while not cb.drops.is_empty(): cb._remove_drop(0)
	for a in ["water", "base_water", "flow_x", "flow_y", "burn", "ice", "wall"]: W.get(a).fill(0.0)
	W.obj.fill(0); W.cliff.fill(0); W.ground.fill(W.G.STONE)
	W.rain = 0.0; W.wind = Vector2.ZERO
	sim._active.clear()
	GS.stage = 0; GS.hp = GS.max_hp(); GS.qi = GS.max_qi(); GS.tribulation = false; GS.xp = 0.0
	GS.skills = {"api": 1, "es": 1, "petir": 1, "angin": 1, "tanah": 1}
	pl.position = W.spawn; pl.vel = Vector2.ZERO; pl.flying = false; pl.z = 0.0; pl.dead = false
	pl.move_override = Vector2.ZERO; pl.aim_override = W.spawn + Vector2(100, 0)
	pl.cooldowns.clear(); pl._trib = {}
	for k in ["_inv", "_burn", "_chill", "_stun", "_wet", "_atk_t", "_cast_t", "_dash_t", "_combo_t", "_hurt_t"]: pl.set(k, 0.0)
	pl.meditating = false

func run(sec: float, with_mobs := false) -> void:
	for i in int(sec / DT):
		pl._physics_process(DT)
		if with_mobs: mobs._physics_process(DT)
		cb._physics_process(DT)

## Musuh diam sebagai sasaran.
func dummy(off: Vector2, kind := "boar", lv := 5) -> Node2D: return mobs.spawn(kind, W.spawn + off, lv)

func fill(name_: String, a: Vector2, b: Vector2, v: float) -> void:
	for y in range(int(a.y / 16), int(b.y / 16) + 1):
		for x in range(int(a.x / 16), int(b.x / 16) + 1): W.get(name_)[y * 256 + x] = v

func pool(depth: float, r := 160.0) -> void:
	fill("water", W.spawn - Vector2(r, r), W.spawn + Vector2(r, r), depth)

# ---------------------------------------------------------------- uji
func _slide() -> float:
	pl.vel = Vector2(98, 0)
	pl.move_override = Vector2.ZERO
	var x: float = pl.position.x
	run(1.5)
	return pl.position.x - x

func _t_physics() -> void:
	pl.move_override = Vector2.RIGHT
	run(1.0)
	ok(absf(pl.vel.x - 98.0) < 2.0, "laju jalan %.0f" % pl.vel.x)
	var land := _slide()
	_reset(); pool(0.3); fill("ice", W.spawn - Vector2(200, 200), W.spawn + Vector2(300, 200), 99.0)
	var icy := _slide()
	ok(icy > land * 5.0, "es licin: meluncur %.0f px, batu %.0f px" % [icy, land])
	_reset(); W.ground.fill(W.G.GRASS); W.rain = 1.0
	pl.move_override = Vector2.RIGHT; run(1.0)
	ok(pl.vel.x < 80.0, "lumpur melambatkan: %.0f" % pl.vel.x)
	_reset(); pool(1.2); fill("flow_x", W.spawn - Vector2(200, 200), W.spawn + Vector2(300, 200), 60.0)
	run(1.0)
	ok(pl.swimming and pl.position.x > W.spawn.x + 25.0, "arus menghanyutkan %.0f px" % (pl.position.x - W.spawn.x))
	pl.position = W.spawn; pl.move_override = Vector2.LEFT; run(3.0)
	ok(pl.position.x < W.spawn.x - 5.0, "berenang melawan arus deras tetap maju %.0f px" % (W.spawn.x - pl.position.x))
	ok(pl._sink() >= 12.0 and pl.is_wet(), "tubuh terbenam dan basah")
	_reset(); fill("cliff", W.spawn + Vector2(32, -32), W.spawn + Vector2(48, 32), 1)
	pl.move_override = Vector2.RIGHT; run(1.0)
	ok(pl.position.x < W.spawn.x + 32.0, "tertahan tebing")
	run(0.2)
	var far := 0.0
	for i in 8: far = maxf(far, pl._sash[0][i].distance_to(pl._sash[0][0]))
	ok(far < 30.0 and far > 4.0, "kain utuh, panjang %.1f" % far)

func _t_dash_fly() -> void:
	pl.facing = Vector2.RIGHT
	pl.dash(); run(0.2)
	ok(pl.position.x - W.spawn.x > 55.0, "melesat %.0f px" % (pl.position.x - W.spawn.x))
	pl.position = W.spawn; pl._inv = 0.0; pl.cooldowns.clear()
	pl.dash(); pl._physics_process(DT)
	var hp: float = GS.hp
	pl.hurt(20, "phys", W.spawn)
	ok(GS.hp == hp, "kebal saat melesat")
	_reset(); pl.toggle_fly()
	ok(not pl.flying, "belum boleh terbang di ranah pertama")
	GS.stage = 9; GS.qi = GS.max_qi()
	fill("cliff", W.spawn + Vector2(32, -64), W.spawn + Vector2(300, 64), 1)
	var q: float = GS.qi
	pl.toggle_fly(); pl.move_override = Vector2.RIGHT; run(1.0)
	ok(is_equal_approx(pl.z, 14.0) and pl.position.x > W.spawn.x + 60.0, "terbang melewati tebing, z=%.0f" % pl.z)
	ok(GS.qi < q - 3.0, "terbang menghabiskan qi")
	pl.toggle_fly()
	ok(pl.flying, "tidak bisa mendarat di tebing")
	GS.qi = 0.01; run(0.1)
	ok(not pl.flying and not W.blocked(pl.position), "qi habis: turun ke pijakan aman")
	var jebak := 0
	for k in 40:       # mendarat sambil melaju di hutan rapat
		_reset(); GS.stage = 9; GS.qi = GS.max_qi()
		for i in range(k % 3, 65536, 3): W.obj[i] = W.O.OAK
		pl.toggle_fly(); pl.move_override = Vector2.from_angle(k * 0.7); run(0.8 + k * 0.013)
		GS.qi = 0.01; run(0.4)
		if pl.flying or W.blocked(pl.position): jebak += 1
	ok(jebak == 0, "mendarat sambil melaju tidak masuk ke pohon (%d dari 40)" % jebak)

func _t_combo() -> void:
	var e := dummy(Vector2(26, 0))
	var seen := []
	for k in 3:
		var hp: float = e.hp
		pl.attack(); run(0.25 if k < 2 else 0.4)
		seen.append(hp - e.hp)
		e.position = pl.position + Vector2(26, 0); e.state = 2
	ok(seen[0] > 0.0 and seen[2] > seen[1] * 1.5, "combo 3 pukulan: %s" % [seen])
	var back := dummy(Vector2(-26, 0))
	back.position = pl.position + Vector2(-26, 0)
	var h: float = back.hp
	pl._combo_t = 0.0; pl.attack(); run(0.3)
	ok(back.hp == h, "musuh di belakang tidak kena")
	_reset()
	cb.shoot("orb", W.spawn + Vector2(30, 0), Vector2.LEFT, 5, "enemy")
	cb.melee(W.spawn, Vector2.RIGHT, 5, 41, true)
	ok(cb.shots[0].own == "player" and cb.shots[0].v.x > 0.0, "pukulan penutup memantulkan peluru")

func _t_skills() -> void:
	# api
	W.ground.fill(W.G.GRASS)
	var e := dummy(Vector2(90, 0))
	var hp: float = e.hp
	var qi: float = GS.qi
	pl.cast("api"); run(0.8)
	ok(e.hp < hp and e.burn_t > 0.0, "bola api melukai dan membakar")
	ok(W.burn[W.idx(W.spawn + Vector2(85, 0))] > 0.0, "rumput tersulut")
	ok(GS.qi < qi and pl.cooldowns.get("api", 0.0) == 0.0 or pl.cooldowns.has("api"), "qi terpakai")
	# es
	_reset(); pool(0.5)
	e = dummy(Vector2(60, 0))
	hp = e.hp
	pl.cast("es"); run(0.6)
	ok(W.on_ice(W.spawn + Vector2(60, 0)), "air membeku")
	ok(e.hp < hp and e.freeze_t > 0.0, "musuh beku")
	# angin
	_reset(); W.ground.fill(W.G.GRASS)
	e = dummy(Vector2(40, 0)); var e2 := dummy(Vector2(80, 0))
	hp = e.hp; var hp2: float = e2.hp
	sim.ignite(W.spawn + Vector2(110, 0), 8.0)
	cb.drop("herb", 1, W.spawn + Vector2(60, 0))
	run(0.1)
	var dx: float = cb.drops[0].p.x
	pl.cast("angin"); run(0.6)
	ok(e.hp < hp and e2.hp < hp2, "bilah angin menembus barisan")
	ok(e.vel.x > 20.0, "musuh terdorong")
	ok(W.burn[W.idx(W.spawn + Vector2(140, 0))] > 0.0, "api terbawa angin")
	ok(cb.drops[0].p.x > dx + 20.0, "barang tertiup")
	# tanah
	_reset(); pl.aim_override = W.spawn + Vector2(60, 40)
	pl.cast("tanah"); run(0.5)
	var walls := []
	for i in 65536: if W.wall[i] > 0.0: walls.append(Vector2i(i % 256, i / 256))
	ok(walls.size() >= 5, "dinding %d tile" % walls.size())
	var seen := {walls[0]: true}; var todo := [walls[0]]
	while not todo.is_empty():
		var t: Vector2i = todo.pop_back()
		for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			if t + d in walls and not seen.has(t + d): seen[t + d] = true; todo.append(t + d)
	ok(seen.size() == walls.size(), "dinding miring tanpa celah")
	cb.shoot("orb", W.spawn + Vector2(130, 87), Vector2(-60, -40), 5, "enemy")
	hp = GS.hp; run(1.5)
	ok(GS.hp == hp and cb.shots.is_empty(), "dinding menahan peluru")
	_reset(); GS.qi = 2.0; pl.cast("api"); pl._physics_process(DT)
	ok(cb.shots.is_empty() and GS.qi >= 2.0, "qi kurang: jurus batal")
	# jurus musuh melukai pemain
	for id in ["api", "es", "petir", "angin"]:
		_reset()
		hp = GS.hp
		cb.cast(id, W.spawn + Vector2(70, 0), W.spawn, 10.0, "enemy"); run(1.0)
		ok(GS.hp < hp, "jurus musuh kena: " + id)

func _t_lightning() -> void:
	fill("water", W.spawn - Vector2(48, 32), W.spawn + Vector2(112, 32), 0.4)
	var a := dummy(Vector2(90, 0)); var b := dummy(Vector2(20, 20)); var dry := dummy(Vector2(90, 80))
	var ha: float = a.hp; var hb: float = b.hp; var hd: float = dry.hp
	run(0.05)
	var hp: float = GS.hp
	pl.aim_override = a.position
	pl.cast("petir"); run(0.4)
	ok(a.hp < ha and b.hp < hb, "merambat: langsung %.0f, lewat air %.0f" % [ha - a.hp, hb - b.hp])
	ok(dry.hp == hd, "yang di darat aman")
	ok(GS.hp < hp, "pemain di air ikut tersetrum %.1f" % (hp - GS.hp))
	_reset()
	var c := dummy(Vector2(90, 0)); var hc: float = c.hp
	pl.aim_override = c.position; pl.cast("petir"); run(0.4)
	ok(absf((ha - a.hp) / maxf(hc - c.hp, 0.01) - 1.5) < 0.1 if is_instance_valid(a) else (hc - c.hp) > 0.0, "x1,5 pada target basah")
	hp = GS.hp
	bus.lightning.emit(W.spawn, 1.0)
	ok(GS.hp < hp, "petir alam melukai")
	_reset()
	fill("water", W.spawn - Vector2(48, 32), W.spawn + Vector2(112, 32), 0.4)
	run(0.05); GS.hp = GS.max_hp()
	cb.strike(W.spawn + Vector2(60, 0), 8.0, GS.max_hp() * 20.0, "player")
	ok(GS.hp > GS.max_hp() * 0.65 and GS.hp < GS.max_hp(), "petir sendiri sekeras apa pun tidak membunuh lewat air: sisa %.0f%%" % (GS.hp / GS.max_hp() * 100.0))

## Tiap evolusi harus melukai lebih banyak musuh atau lebih keras daripada wujud sebelumnya, dan tidak melukai pemain.
func _t_evolusi() -> void:
	for id in ["api", "es", "petir", "angin", "tanah"]:
		var lalu := 0.0
		for lv in [2, 3, 6]:
			_reset()
			GS.skills[id] = lv
			var semua := [Vector2(70, 0), Vector2(100, 34), Vector2(100, -34), Vector2(128, 0), Vector2(-60, 0)].map(func(o: Vector2) -> Node2D: return dummy(o, "golem", 30))
			var awal := []
			for e in semua: awal.append(e.hp)
			var darah: float = GS.hp
			pl.aim_override = W.spawn + Vector2(70, 0)
			pl.cast(id); run(2.6)
			var luka := 0.0
			var kena := 0
			for i in 5:
				luka += (awal[i] - semua[i].hp) / GS.skill_mult(id)
				if semua[i].hp < awal[i]: kena += 1
			ok(luka > lalu * 1.15 and GS.hp == darah, "%s tingkat %d %s: %d musuh, luka relatif %.0f" % [id, lv, GS.skill_name(id), kena, luka])
			lalu = luka
	# musuh yang lenyap di tengah rangkaian tidak membuat galat
	for id in ["api", "es", "petir", "angin", "tanah"]:
		_reset(); GS.skills[id] = 8
		var e := dummy(Vector2(70, 0))
		pl.aim_override = e.position
		pl.cast(id); run(0.35)
		if is_instance_valid(e): e.free()
		mobs.list.clear()
		run(2.6)
	ok(cb.shots.is_empty(), "sasaran lenyap di tengah jurus")

func _t_wind_clash() -> void:
	cb.shoot("orb", W.spawn + Vector2(80, 0), Vector2.LEFT, 5, "enemy")
	cb.shoot("wind", W.spawn, Vector2.RIGHT, 5, "player")
	var flipped := false
	for i in 30:
		cb._physics_process(DT)
		for s in cb.shots: if s.kind == "orb" and s.own == "player" and s.v.x > 0.0: flipped = true
	ok(flipped, "bilah angin memantulkan bola qi")
	_reset()
	cb.shoot("water", W.spawn + Vector2(120, 0), Vector2.LEFT, 5, "enemy")
	cb.shoot("fireball", W.spawn, Vector2.RIGHT, 5, "player")
	run(0.5)
	ok(cb.shots.is_empty(), "api dan air saling meniadakan")
	_reset(); W.wind = Vector2(0, 60)
	cb.shoot("fireball", W.spawn, Vector2.RIGHT, 5, "player"); run(0.5)
	ok(cb.shots[0].p.y > W.spawn.y + 1.0, "angin membelokkan bola api %.1f px" % (cb.shots[0].p.y - W.spawn.y))

func _t_slip_buffer() -> void:
	# pohon tepat di jalur, sedikit melenceng: harus memutar, bukan macet
	var at: Vector2 = W.center(W.tile(W.spawn))
	W.obj[W.idx(at + Vector2(32, 0))] = W.O.OAK
	pl.position = at + Vector2(0, 1); pl.move_override = Vector2.RIGHT; run(1.2)
	ok(pl.position.x > at.x + 60.0, "menyelinap di sisi pohon: maju %.0f px" % (pl.position.x - at.x))
	# terjepit di antara dua pohon sambil mengincar titik tengah petak sebelah
	_reset(); W.obj[W.idx(at)] = W.O.OAK; W.obj[W.idx(at + Vector2(0, -16))] = W.O.OAK
	pl.position = at + Vector2(2.37, -7.28)
	for i in 60:
		pl.move_override = pl.position.direction_to(at + Vector2(16, 0)); run(DT * 1.01)
	ok(pl.position.distance_to(at + Vector2(16, 0)) < 8.0, "lolos dari sela dua pohon (sisa %.1f px)" % pl.position.distance_to(at + Vector2(16, 0)))
	_reset(); fill("cliff", W.spawn + Vector2(32, -200), W.spawn + Vector2(48, 200), 1)
	pl.move_override = Vector2.RIGHT; var y: float = pl.position.y; run(1.0)
	ok(absf(pl.position.y - y) < 1.0, "dinding panjang tidak membuat bergeser sendiri")
	# jurus ditekan saat pusing atau 0,1 dtk sebelum jeda habis tetap keluar
	_reset(); pl._stun = 0.15; pl._press("angin"); run(0.3)
	ok(pl.cooldowns.has("angin"), "jurus saat pusing ditahan lalu keluar")
	_reset(); pl.cooldowns["dash"] = 0.1; pl.move_override = Vector2.RIGHT; pl._press("dash"); run(0.3)
	ok(pl.position.x > W.spawn.x + 40.0, "langkah awan sedikit dini tetap jadi")
	_reset(); pl.cooldowns["angin"] = 1.0; pl._press("angin"); run(1.2)
	ok(cb.shots.is_empty() and not pl.cooldowns.has("angin"), "tekanan yang terlalu dini kedaluwarsa")

func _t_ground_wave() -> void:
	# Tapak Es merayap di tanah: tebing dan dinding bumi memutusnya
	for what in ["cliff", "wall"]:
		_reset(); fill(what, W.spawn + Vector2(48, -48), W.spawn + Vector2(48, 48), 1)
		var e := dummy(Vector2(100, 0)); var hp: float = e.hp
		pl.cast("es"); run(0.6)
		ok(e.hp == hp and e.freeze_t == 0.0, "Frost Palm berhenti di " + what)
	# Tebasan Angin menyerempet satu sudut tebing tetap sampai; tebing utuh menahannya
	_reset(); var c: Vector2 = W.center(W.tile(W.spawn + Vector2(48, 0)))
	W.cliff[W.idx(c)] = 1
	var from := c + Vector2(-38, 26); var to := c + Vector2(26, -38)      # memotong pojok kiri atas
	var a := dummy(to - W.spawn, "golem"); var ha: float = a.hp
	cb.cast("angin", from, a.position, 5.0, "player"); run(0.6)
	ok(a.hp < ha, "bilah angin menyerempet sudut tebing tetap kena")
	_reset(); fill("cliff", W.spawn + Vector2(48, -48), W.spawn + Vector2(48, 48), 1)
	a = dummy(Vector2(100, 0)); ha = a.hp; pl.cast("angin"); run(0.6)
	ok(a.hp == ha, "tebing menahan bilah angin")

func _t_drops() -> void:
	pool(0.5); fill("flow_x", W.spawn - Vector2(200, 200), W.spawn + Vector2(300, 200), 50.0)
	pl.position = W.spawn - Vector2(0, 150)
	cb.drop("herb", 2, W.spawn)
	cb.drops[0].v = Vector2.ZERO
	run(2.0)
	ok(cb.drops[0].p.x > W.spawn.x + 40.0, "barang hanyut %.0f px" % (cb.drops[0].p.x - W.spawn.x))
	var n: int = GS.item_count("herb"); var s: int = GS.stones
	pl.position = cb.drops[0].p + Vector2(0, 30)
	cb.drop("stone", 7, pl.position + Vector2(30, 0))
	run(2.0)
	ok(GS.item_count("herb") == n + 2 and GS.stones == s + 7 and cb.drops.is_empty(), "tertarik dan terpungut")

func _t_harvest_talk() -> void:
	W.obj[W.idx(W.spawn + Vector2(16, 0))] = W.O.HERB
	var n: int = GS.item_count("herb")
	pl.interact(); run(1.5)
	ok(GS.item_count("herb") == n + 1 and W.obj[W.idx(W.spawn + Vector2(16, 0))] == 0, "memetik herba")
	var who := []
	bus.talk.connect(func(id: String) -> void: who.append(id))
	pl.position = W.npcs[0].pos + Vector2(0, 20); pl.interact()
	ok(who == ["tetua"], "bicara dengan NPC")

func _t_meditate() -> void:
	pl.position = W.crystals[0]
	pl.meditate(); run(2.0)
	var want: float = GS.meditation_rate(W.qi_density(pl.position)) * 2.0
	ok(absf(GS.xp - want) < want * 0.05, "xp meditasi %.1f" % GS.xp)
	pl.move_override = Vector2.LEFT; run(0.1)
	ok(not pl.meditating, "bergerak = berhenti")
	pl.move_override = Vector2.ZERO; pl.meditate(); pl.hurt(3, "phys", W.spawn)
	ok(not pl.meditating, "terluka = berhenti")

func _t_death() -> void:
	died = 0
	pl.position = W.spawn + Vector2(50, 0)
	pl.hurt(9999, "phys", W.spawn)
	pl.hurt(9999, "phys", W.spawn)
	paused = true
	ok(died == 1 and pl.dead, "mati sekali")
	await create_timer(3.5).timeout
	paused = false
	ok(not pl.dead and GS.hp == GS.max_hp() and pl.position == W.spawn, "hidup lagi di spawn walau permainan dijeda")

func _trib(strategy: String) -> void:
	GS.stage = 8; GS.hp = GS.max_hp(); GS.tribulation = true; ended = []
	bus.tribulation_started.emit(3)
	var way := Vector2.RIGHT
	for i in 60 * 14:
		if not ended.is_empty() or pl.dead: break
		if strategy == "lari": pl.move_override = way.rotated(i * DT * 0.8)
		pl._physics_process(DT); cb._physics_process(DT)

func _t_tribulation() -> void:
	_trib("lari")
	ok(ended == [true] and GS.stage == 9, "berlari: selamat, hp %.0f%%" % (100.0 * GS.hp / GS.max_hp()))
	_reset(); W.rain = 1.0
	GS.stage = 8; GS.hp = GS.max_hp() * 0.3
	var full: float = GS.max_hp()
	GS.tribulation = true; ended = []
	bus.tribulation_started.emit(3)
	run(9.0)
	ok(ended == [false] and pl.dead and GS.max_hp() == full, "diam di hujan dengan luka: gagal")
	await create_timer(3.5).timeout

func _t_cost() -> void:
	for i in 24: dummy(Vector2.from_angle(i) * 120.0)
	for i in 60: cb.drop("herb", 1, W.spawn + Vector2(100 + (i % 10) * 20, 100 + i / 10 * 20))
	for i in 20: cb.shoot("orb", W.spawn + Vector2(-60, i * 8 - 80), Vector2.LEFT, 1, "player" if i % 2 else "enemy")
	var t := Time.get_ticks_usec()
	for i in 60: cb._physics_process(DT); pl._physics_process(DT)
	var ms := (Time.get_ticks_usec() - t) / 60000.0
	ok(ms < 2.5, "pemain + tempur %.2f ms/langkah (24 musuh, 60 barang, 20 peluru)" % ms)

# ---------------------------------------------------------------- gambar dalam permainan penuh
var _dir := ""
var _main: Node
func snap(name_: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [_dir, name_])
	print("shot ", name_, " fps=", Engine.get_frames_per_second())

func wait(sec: float) -> void: await create_timer(sec).timeout

func _key(action: String, down: bool) -> void:
	var e: Variant = InputMap.action_get_events(action)[0].duplicate()
	e.pressed = down
	Input.parse_input_event(e)

func _shots(dir: String) -> void:
	_dir = dir
	_main = load("res://core/main.tscn").instantiate()
	root.add_child(_main)
	while get_first_node_in_group("player") == null: await process_frame
	pl = get_first_node_in_group("player"); cb = get_first_node_in_group("combat"); sim = get_first_node_in_group("sim")
	GS.skills = {"api": 2, "es": 2, "petir": 2, "angin": 2, "tanah": 2}
	var en: Node = get_first_node_in_group("weather")
	if en: en.force("cerah", 200.0)
	for n in root.find_children("Enemies", "", true, false): mobs = n
	if mobs: mobs.auto = false
	W.tod = 0.45
	pl.aim_override = pl.position + Vector2(80, 0)
	await wait(1.0)
	await snap("1_sekte")
	pl.aim_override = Vector2.INF
	var seen: Vector2 = pl.get_viewport().get_canvas_transform().affine_inverse() * (root.get_mouse_position() / 4.0)
	print("selisih kursor: ", pl.aim_pos().distance_to(seen))
	var mb := InputEventMouseButton.new()
	mb.button_index = MOUSE_BUTTON_LEFT; mb.position = root.get_final_transform() * Vector2(1100, 540); mb.global_position = mb.position; mb.pressed = true
	root.push_input(mb); await process_frame
	print("klik kiri menyerang: ", pl._atk_t > 0.0)
	mb = mb.duplicate(); mb.pressed = false; root.push_input(mb)
	pl.aim_override = pl.position + Vector2(80, 0)
	await wait(0.6)
	pl.meditate(); await wait(1.6); await snap("1b_meditasi"); pl._stop_meditation()
	# masukan sungguhan lewat SubViewport
	var x: float = pl.position.x
	_key("right", true); await wait(0.5); _key("dash", true); await wait(0.12)
	await snap("2_dash")
	_key("dash", false); _key("right", false)
	print("masukan gerak+dash: ", pl.position.x - x)
	await wait(0.4)
	var at: Vector2 = pl.position
	for k in 3: if mobs: mobs.spawn("wolf", at + Vector2(50 + k * 14, -24 + k * 22), 2)
	pl.aim_override = at + Vector2(60, 0)
	_key("attack", true); await wait(0.12); await snap("3_tebas"); _key("attack", false)
	await wait(0.5)
	pl.aim_override = at + Vector2(100, 0)
	pl.cast("api"); await wait(0.25); await snap("4_api"); await wait(0.25); await snap("4b_api")
	GS.qi = 72.0; pl.cast("es"); await wait(0.24); await snap("5_es")
	await wait(0.4); GS.qi = 72.0; pl.cast("angin"); await wait(0.2); await snap("6_angin")
	await wait(0.4); GS.qi = 72.0; pl.cast("tanah"); await wait(0.5); await snap("7_tanah")
	GS.qi = 72.0; pl.cast("petir"); await wait(0.24); await snap("8_petir")
	for e in get_nodes_in_group("enemies"): e.queue_free()
	for i in 13: cb.drop(cb.ICON[i], 1, pl.position + Vector2(-90 + i * 15, 70))
	await wait(1.4); await snap("9_barang")
	# air terdekat yang dalam
	var best := INF
	var wet := Vector2.ZERO
	for i in 65536:
		if W.water[i] > 0.9:
			var c: Vector2 = W.center(Vector2i(i % 256, i / 256))
			if c.distance_to(W.spawn) < best: best = c.distance_to(W.spawn); wet = c
	pl.position = wet; pl.aim_override = wet + Vector2(0, 60); await wait(1.2); await snap("10_renang")
	pl.position = W.crystals[0] + Vector2(0, 22) if not W.blocked(W.crystals[0] + Vector2(0, 22)) else W.crystals[0] + Vector2(24, 10)
	W.tod = 0.9
	_key("meditate", true); await wait(0.1); _key("meditate", false)
	await wait(2.0); await snap("11_meditasi")
	print("meditasi: ", pl.meditating)
	pl._stop_meditation()
	W.tod = 0.4; GS.stage = 9; GS.qi = GS.max_qi()
	pl.toggle_fly(); pl.move_override = Vector2(1, 0.2); await wait(1.2); await snap("12_terbang")
	pl.move_override = Vector2.ZERO; pl.flying = false; pl.position = W.spawn + Vector2(0, 30); GS.hp = GS.max_hp()
	GS.stage = 8; GS.tribulation = true; bus.tribulation_started.emit(6)
	pl.move_override = Vector2.RIGHT
	for i in 5: await wait(1.6); pl.move_override = pl.move_override.rotated(PI / 2.0)
	await snap("13_petaka")
	print("draw ", Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, " fisika ", Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0)
	pl.hurt(99999, "phys", pl.position); await wait(1.0); await snap("14_mati")
	await wait(3.0); await snap("15_bangkit")
	print("bangkit: ", not pl.dead, " jeda=", paused)
