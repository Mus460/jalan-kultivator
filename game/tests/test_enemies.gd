extends SceneTree
## Uji musuh. Headless: --script res://tests/test_enemies.gd ; dengan jendela + "-- --shots=dir" menyimpan gambar.
var Base: GDScript        # dimuat setelah autoload siap

class FakePlayer extends Node2D:
	var vel := Vector2.ZERO
	var z := 0.0
	var flying := false
	var meditating := false
	var facing := Vector2.RIGHT
	var hits: Array = []
	func _ready() -> void: add_to_group("player")
	func hurt(d: float, el: String, from: Vector2) -> void: hits.append([d, el, from])
	func aim_pos() -> Vector2: return position
	func _draw() -> void: draw_rect(Rect2(-5, -22, 10, 22), Color("5a8fd8"))
class FakeCombat extends Node2D:
	var shots: Array = []
	var casts: Array = []
	var drops := {}
	func _ready() -> void: add_to_group("combat")
	func shoot(kind: String, _f: Vector2, _d: Vector2, _dm: float, _o: String, _mute := false) -> void: shots.append(kind)
	func cast(id: String, _f: Vector2, tg: Vector2, _dm: float, _o: String) -> void: casts.append([id, tg])
	func drop(id: String, n: int, _p: Vector2) -> void: drops[id] = drops.get(id, 0) + n
class FakeSim extends Node:
	var fires := 0
	var floods := 0
	func _ready() -> void: add_to_group("sim")
	func ignite(_p: Vector2, _r: float) -> void: fires += 1
	func add_water(p: Vector2, r: float, m: float) -> void:
		floods += 1
		var w: Node = get_node("/root/World")
		for y in range(-3, 4):
			for x in range(-3, 4):
				if Vector2(x, y).length() * 16.0 <= r: w.water[w.idx(p + Vector2(x, y) * 16.0)] += m
class FakeWeather extends Node:
	var forced := ""
	func _ready() -> void: add_to_group("weather")
	func force(k: String, _s: float) -> void: forced = k
class Floor extends Node2D:
	func _draw() -> void:
		var w: Node = get_node("/root/World")
		var c := {0: "c9b27a", 1: "5f8f4a", 2: "3f6f3f", 3: "dfe8f0", 4: "7f7f88", 5: "4a4048"}
		for y in range(80, 180):
			for x in range(80, 180):
				var i: int = y * 256 + x
				var col := Color(c.get(w.ground[i], "5f8f4a"))
				if (x + y) % 2: col = col.darkened(0.03)
				if w.water[i] > 0.1: col = Color("2f6f9f")
				if w.cliff[i]: col = Color("3a3540")
				if w.burn[i] > 0.0: col = Color("ff8a3c")
				draw_rect(Rect2(x * 16, y * 16, 16, 16), col)

var W: Node
var bus: Node
var fails := 0
var area: Node2D
var mgr: Node2D
var pl: FakePlayer
var cb: FakeCombat
var sm: FakeSim
var wt: FakeWeather
var killed: Array = []
var shots := ""
var C := Vector2(2048, 2048)

func ok(c: bool, what: String) -> void:
	print("  ok   " if c else "  GAGAL ", what)
	if not c: fails += 1

func _initialize() -> void: _run.call_deferred()

func flat() -> void:
	W.reset()
	W.ground.fill(W.G.GRASS)
	W.spawn = Vector2(600, 600)
	W.tod = 0.5; W.rain = 0.0; W.fog = 0.0
	W.boss_wolf = Vector2.ZERO; W.boss_naga = Vector2.ZERO
	if area: area.free()
	area = Node2D.new()
	area.y_sort_enabled = true
	root.add_child(area)
	var fl := Floor.new()
	fl.z_index = -5
	area.add_child(fl)
	pl = FakePlayer.new(); pl.position = C; area.add_child(pl)
	cb = FakeCombat.new(); area.add_child(cb)
	sm = FakeSim.new(); area.add_child(sm)
	wt = FakeWeather.new(); area.add_child(wt)
	mgr = load("res://actors/enemies.gd").new()
	mgr.auto = false
	area.add_child(mgr)
	mgr.set_physics_process(false)
	mgr.player = pl
	killed.clear()
	var cam := Camera2D.new()
	cam.zoom = Vector2(4, 4)
	pl.add_child(cam)

func sim(sec: float, each := Callable()) -> void:
	for i in int(sec * 60.0):
		mgr._physics_process(1.0 / 60.0)
		pl.position = W.move(pl.position, pl.vel / 60.0)
		pl.vel = pl.vel.move_toward(Vector2.ZERO, 12.0)
		if each.is_valid() and each.call(): return

func until(e: Node2D, st: int, atk := "", sec := 12.0) -> bool:
	var hit := [false]
	sim(sec, func() -> bool:
		hit[0] = is_instance_valid(e) and e.state == st and (atk == "" or e.atk == atk)
		return hit[0])
	return hit[0]

func snap(n: String) -> void:
	if shots == "": return
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots + "/" + n + ".png")

func pond(r: int, depth: float, at := C) -> void:
	for y in range(-r, r + 1):
		for x in range(-r, r + 1):
			if x * x + y * y <= r * r: W.water[W.idx(at + Vector2(x, y) * 16.0)] = depth

func _run() -> void:
	await process_frame
	Base = load("res://actors/enemy_base.gd")
	W = root.get_node("World"); bus = root.get_node("Bus")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="): shots = a.substr(8)
	bus.enemy_killed.connect(func(k: String, l: int, _p: Vector2) -> void: killed.append([k, l]))
	seed(7)
	if "--dunia" in OS.get_cmdline_user_args(): await _dunia(); return
	print("serigala mengepung")
	flat()
	var ws: Array = []
	for k in 4: ws.append(mgr.spawn("wolf", C + Vector2(90 + k * 14, k * 12 - 20), 2))
	ws[0].provoke(); mgr.alarm(ws[0], 200.0)
	ok(ws.all(func(e: Node2D) -> bool: return e.state == Base.S.CHASE), "kawanan ikut waspada")
	var most := [0, 0.0]
	sim(8.0, func() -> bool:
		var n := 0
		var s := Vector2.ZERO
		for e: Node2D in ws:
			n += int(e.state == Base.S.WINDUP or e.state == Base.S.ATTACK)
			s += (e.position - pl.position).normalized()
		most[0] = maxi(most[0], n)
		most[1] = maxf(most[1], 1.0 - s.length() / 4.0)
		return false)
	ok(most[0] <= 3, "penyerang serentak dibatasi (%d)" % most[0])
	ok(most[1] > 0.7, "mengelilingi pemain (%.2f)" % most[1])
	ok(pl.hits.size() > 1, "terkaman kena pemain diam (%d)" % pl.hits.size())
	until(ws[0], Base.S.WINDUP)
	await snap("wolf")

	print("babi menabrak tebing")
	flat()
	for y in range(100, 156): W.cliff[y * 256 + 138] = 1
	var b: Node2D = mgr.spawn("boar", C + Vector2(40, 0), 2)
	b.position = C + Vector2(20, 0); pl.position = C + Vector2(110, 0)
	b.provoke()
	ok(until(b, Base.S.WINDUP, "seruduk"), "ancang-ancang seruduk")
	sim(0.5); await snap("boar")
	pl.position = C + Vector2(110, 120)
	sim(2.0, func() -> bool: return b.stun_t > 0.0)
	ok(b.stun_t > 0.0, "pusing setelah menabrak")
	await snap("boar_stun")

	print("rubah menjaga jarak")
	flat()
	var f: Node2D = mgr.spawn("fox", C + Vector2(40, 0), 5)
	f.provoke()
	sim(8.0)
	ok(cb.shots.has("orb"), "menembak orb (%d)" % cb.shots.size())
	ok(f.position.distance_to(C) > 85.0, "jarak %.0f" % f.position.distance_to(C))

	print("ular air")
	flat(); pond(12, 0.5)
	var s: Node2D = mgr.spawn("snake", C + Vector2(120, 0), 3)
	s.provoke()
	var vmax := [0.0]
	sim(4.0, func() -> bool: vmax[0] = maxf(vmax[0], s.vel.length()); return false)
	ok(vmax[0] > 110.0, "cepat di air %.0f" % vmax[0])
	sim(5.0)
	ok(pl.hits.size() + cb.shots.size() > 0, "menyerang")
	await snap("snake")

	print("golem")
	flat()
	var g: Node2D = mgr.spawn("golem", C + Vector2(30, 0), 3)
	var h0: float = g.hp
	g.state = Base.S.CHASE
	g.hurt(20, "phys", Vector2(100, 0)); var dp: float = h0 - g.hp
	h0 = g.hp
	g.hurt(20, "es", Vector2.ZERO)
	ok(dp < (h0 - g.hp) * 0.4, "tahan fisik (%.0f vs %.0f)" % [dp, h0 - g.hp])
	ok(until(g, Base.S.WINDUP, "hantam"), "ancang hantam")
	sim(0.5); await snap("golem")
	sim(1.0)
	ok(pl.hits.size() == 1 and pl.hits[0][1] == "tanah", "hantaman area kena sekali")

	print("roh api")
	flat()
	var r: Node2D = mgr.spawn("firespirit", C + Vector2(150, 0), 3)
	r.provoke(); sim(5.0)
	ok(sm.fires > 0, "menyulut jalur (%d)" % sm.fires)
	ok(cb.shots.has("fireball"), "bola api")
	await snap("firespirit")
	h0 = r.hp; r.hurt(50, "api", Vector2.ZERO)
	ok(r.hp == h0, "kebal api")
	W.rain = 0.8; killed.clear(); sim(12.0)
	ok(killed.size() == 1, "mati oleh hujan")

	print("takut api")
	flat()
	for y in range(-8, 9): W.burn[W.idx(C + Vector2(60, y * 16))] = 99.0
	var w: Node2D = mgr.spawn("wolf", C + Vector2(110, 0), 1)
	w.provoke()
	var crossed := [false]
	sim(1.5, func() -> bool: crossed[0] = crossed[0] or W.burn[W.idx(w.position)] > 0.0; return false)
	ok(not crossed[0], "serigala tidak menembus api")

	print("pulang diserang & celah pohon")
	flat()
	pl.position = C + Vector2(60, 0)
	var rt: Node2D = mgr.spawn("boar", C, 5)
	rt.state = Base.S.RETURN; rt.hp *= 0.5
	rt.hurt(5, "phys", Vector2.ZERO)
	ok(rt.state == Base.S.CHASE, "yang sedang pulang membalas bila dipukul")
	rt.home = C + Vector2(900, 0); rt.state = Base.S.RETURN; rt.hurt(5, "phys", Vector2.ZERO)
	ok(rt.state == Base.S.RETURN, "tetapi tidak bila sudah terlalu jauh dari rumah")
	flat()
	var ct: Vector2 = W.center(W.tile(C))
	W.obj[W.idx(ct)] = W.O.OAK
	var wk: Node2D = mgr.spawn("boar", ct + Vector2(-30, 1), 1)
	pl.position = ct + Vector2(350, 0); W.spawn = pl.position; wk.home = ct + Vector2(300, 0); wk.state = Base.S.RETURN
	sim(2.0)
	ok(wk.position.x > ct.x + 20.0, "melewati batang pohon (%.0f)" % (wk.position.x - ct.x))
	W.obj.fill(0); W.obj[W.idx(ct)] = W.O.OAK; W.obj[W.idx(ct + Vector2(0, -16))] = W.O.OAK
	mgr._grid.set_point_solid(W.tile(ct)); mgr._grid.set_point_solid(W.tile(ct + Vector2(0, -16)))
	var p1: Vector2 = W.center(mgr.path(ct + Vector2(6.5, 6.5), ct + Vector2(-64, 0))[0])
	ok(not W._box((ct + Vector2(6.5, 6.5)).lerp(p1, 0.5), 4.0, false), "jalur mulai dari sisi pohon yang terbuka")

	# titik macet nyata dari bot: melihat mangsa lewat celah setipis titik, atau terjepit di kantong antarpohon
	W.reset(); load("res://world/world_gen.gd").new().generate(5)
	for c: Array in [["wolf", Vector2(2823.658, 1934.169), Vector2(2693.296, 1860.786)], ["rogue", Vector2(2883.153, 1999.224), Vector2(2836.2, 1792.2)]]:
		var m2: Node2D = load("res://actors/enemies.gd").new()
		m2.auto = false; root.add_child(m2); m2.set_physics_process(false); m2.player = pl
		pl.position = c[2]
		var pj: Node2D = m2.spawn(c[0], c[1], 6)
		pj.provoke(); pj.cd = 99.0
		var far := 0.0
		for fr in 480:
			m2._physics_process(1.0 / 60.0)
			if is_instance_valid(pj): far = maxf(far, pj.position.distance_to(c[1]))
		ok(far > 30.0, "%s lepas dari titik macet (%.0f px)" % [c[0], far])
		m2.free()
	flat()

	print("kultivator sesat")
	flat()
	var q: Node2D = mgr.spawn("rogue", C + Vector2(120, 0), 9)
	q.provoke()
	ok(until(q, Base.S.WINDUP, "jurus"), "ancang jurus")
	sim(0.4); await snap("rogue")
	sim(10.0)
	ok(cb.casts.size() >= 2, "memakai jurus %s" % str(cb.casts.map(func(c: Array) -> String: return c[0])))

	print("status & fisika")
	flat()
	W.ice.fill(0.0)
	var e1: Node2D = mgr.spawn("boar", C + Vector2(60, 0), 5)
	e1.apply_status("freeze", 2.0)
	var p0: Vector2 = e1.position
	sim(1.0); ok(e1.position.distance_to(p0) < 1.0, "beku diam")
	h0 = e1.hp; e1.state = Base.S.CHASE; e1.hurt(10, "phys", Vector2.ZERO)
	ok(absf(h0 - e1.hp - 15.0) < 0.1, "es pecah x1,5"); sim(0.3)
	h0 = e1.hp; e1.apply_status("burn", 3.0); sim(1.2)
	ok(e1.hp < h0, "terbakar mengikis"); await snap("burn")
	e1.free(); mgr.list.clear()
	pond(6, 0.4)
	for y in range(-6, 7):
		for x in range(-6, 7): W.flow_x[W.idx(C + Vector2(x, y) * 16.0)] = 50.0
	pl.position = C + Vector2(0, 500)
	var e2: Node2D = mgr.spawn("boar", C + Vector2(-50, 0), 1)
	e2.apply_status("stun", 9.0); p0 = e2.position; sim(1.0)
	ok(e2.position.x - p0.x > 25.0, "hanyut oleh arus %.0f px" % (e2.position.x - p0.x))
	ok(e2.wet, "basah")
	e2.free(); mgr.list.clear()
	var a1: Node2D = mgr.spawn("boar", C + Vector2(200, 300), 1)
	var a2: Node2D = mgr.spawn("boar", C + Vector2(204, 300), 1)
	a1.apply_status("stun", 9.0); a2.apply_status("stun", 9.0); sim(1.5)
	ok(a1.position.distance_to(a2.position) > 14.0, "saling dorong %.0f" % a1.position.distance_to(a2.position))

	print("ketahanan menurut tingkat")      # pukulan pertama kombo dengan pedang yang wajar untuk tingkat itu (test_ranah.gd)
	for p: Array in [[1, 0], [9, 3], [15, 7], [24, 10], [40, 15], [60, 22], [84, 30]]:
		var pukulan: float = Base.HP0 * Base.tumbuh(p[0]) / (10.0 * pow(1.2, p[0]) * (1.0 + 0.1 * p[1]))
		ok(pukulan > 3.0 and pukulan < 7.0, "tingkat %d: %.1f pukulan" % [p[0], pukulan])
	flat()
	var ar: Node2D = mgr.spawn("arga", C + Vector2(60, 0), 24)
	ar.provoke(); ar._windup("petir", 0.1, Vector2.LEFT); ar._chain = 2; ar.state = Base.S.ATTACK
	ar._attack_end()
	ok(ar.state == Base.S.RETREAT, "petir pergantian babak tidak ikut merantai")

	print("Wolf King")
	flat()
	var k: Node2D = mgr.spawn("wolfking", C + Vector2(130, 0), 7)
	k.provoke()
	ok(until(k, Base.S.WINDUP, "terkam"), "terkam"); sim(0.4); await snap("king_leap")
	k.hurt(k.max_hp * 0.4 / 1.0, "phys", Vector2.ZERO)
	k.apply_status("stun", 1.0); sim(0.5); k.apply_status("stun", 1.0)
	ok(k.stun_t == 0.0, "bos tak bisa dikunci pusing")
	ok(k.phase == 2 and until(k, Base.S.WINDUP, "auman"), "fase 2 mengaum"); sim(0.6); await snap("king_howl")
	sim(1.5)
	ok(mgr.alive() >= 4, "kawanan datang (%d)" % mgr.alive())
	k.hurt(k.max_hp * 0.3, "phys", Vector2.ZERO)
	ok(k.phase == 3, "fase 3")
	var lp := [false]
	for tries in 8:
		pl.position = k.position + Vector2(130, 0)
		if until(k, Base.S.WINDUP, "lompat", 5.0): lp[0] = true; break
	ok(lp[0], "lompatan hantam"); sim(1.0); await snap("king_jump")
	sim(20.0)
	k.hurt(1e6, "phys", Vector2.ZERO)
	ok(killed.back()[0] == "wolfking" and cb.drops.get("core", 0) >= 4 and cb.drops.get("stone", 0) > 50, "mati & jarahan %s" % str(cb.drops))
	sim(2.0); ok(k.is_queued_for_deletion(), "bangkai hilang")

	print("Flood Dragon")
	flat(); pond(20, 1.2)
	pl.position = C + Vector2(0, 340)
	var n: Node2D = mgr.spawn("naga", C, 12)
	n.provoke()
	var seen := {}
	var gap := [0.0, 0.0]
	var last := [n.position]
	var watch := func() -> bool:
		if not is_instance_valid(n): return true
		if n.state == Base.S.WINDUP: seen[n.atk] = true
		var prev: Vector2 = n.position
		for i in n.pts.size():
			gap[0] = maxf(gap[0], prev.distance_to(n.pts[i])); prev = n.pts[i]
		gap[1] = maxf(gap[1], n.position.distance_to(last[0])); last[0] = n.position
		return false
	sim(5.0, watch); await snap("naga_swim")
	pl.position = n.position + Vector2(130, 30)
	if until(n, Base.S.WINDUP, "terjang", 20.0): sim(0.5); await snap("naga_windup")
	if until(n, Base.S.ATTACK, "terjang", 2.0): sim(0.4); await snap("naga_charge")
	n.hurt(n.max_hp * 0.5, "phys", Vector2.ZERO)
	ok(n.phase == 2, "fase 2")
	last[0] = n.position
	for j in 12:
		pl.position = C + Vector2.from_angle(j) * 200.0
		sim(4.0, watch)
	ok(wt.forced == "badai", "memanggil badai (%s, fase %d, %s)" % [wt.forced, n.phase, n.storm_cast])
	ok(sm.floods > 5, "membanjiri (%d)" % sm.floods)
	ok(cb.shots.count("water") > 8, "semburan (%d)" % cb.shots.count("water"))
	ok(seen.size() >= 4, "jurus: %s" % str(seen.keys()))
	ok(gap[0] < 16.0, "rantai utuh, renggang maks %.1f px" % gap[0])
	ok(gap[1] < 9.0, "kepala mulus, lompatan maks %.1f px" % gap[1])
	var tn := Time.get_ticks_usec(); sim(5.0); print("  naga ", (Time.get_ticks_usec() - tn) / 300, " us/langkah")
	ok(n.hit_dist(n.pts[12]) < 1.0, "hit_dist mengenai ruas")
	if until(n, Base.S.WINDUP, "banjir", 25.0): sim(0.6); await snap("naga_flood")
	pl.position = n.position + Vector2(60, 60)
	n.hurt(1e7, "phys", Vector2.ZERO); sim(0.8); await snap("naga_die"); sim(3.0)
	ok(n.is_queued_for_deletion() and cb.drops.get("scale", 0) >= 9, "naga mati, sisik jatuh")

	print("kemunculan")
	flat(); mgr.auto = true
	pl.position = C
	var near := [1e9, 0]
	var known := {}
	var chk := func() -> bool:
		near[1] = maxi(near[1], mgr.alive())
		for e: Node2D in mgr.list:
			if not known.has(e.get_instance_id()):
				known[e.get_instance_id()] = true
				near[0] = minf(near[0], e.position.distance_to(pl.position))
		return false
	sim(40.0, chk); var siang: int = near[1]
	W.tod = 0.95; sim(40.0, chk)
	ok(near[0] > 276.0, "lahir di luar layar (%.0f)" % near[0])
	ok(near[1] <= 24 and near[1] > siang, "malam lebih ramai (%d -> %d)" % [siang, near[1]])
	pl.position = W.spawn; sim(3.0); mgr.list.clear()
	for c in mgr.get_children(): if c.is_in_group("enemies"): c.free()
	sim(20.0)
	ok(mgr.list.all(func(e: Node2D) -> bool: return e.home.distance_to(W.spawn) >= 272.0 - 40.0), "sekte aman")

	print("beban 24 musuh")
	flat()
	for j in 24:
		var kk: String = ["wolf", "boar", "fox", "golem", "firespirit", "rogue"][j % 6]
		var e: Node2D = mgr.spawn(kk, C + Vector2.from_angle(j) * (60 + j * 8), 5)
		e.provoke()
	var t0 := Time.get_ticks_usec()
	sim(5.0)
	var ms := (Time.get_ticks_usec() - t0) / 300.0 / 1000.0
	ok(ms < 2.5, "%.2f ms/langkah" % ms)
	await snap("crowd")
	print("SELESAI gagal=", fails)
	quit(fails)

## Dunia sungguhan: --dunia --shots=dir. Datangi tiap bioma & sarang, biarkan berjalan nyata.
func _dunia() -> void:
	var m: Node = load("res://core/main.tscn").instantiate()
	root.add_child(m)
	await process_frame
	m.start("api", false)
	await process_frame
	var real: Node2D = m.root.get_node("Entities/Enemies")
	var hero: Node2D = get_first_node_in_group("player")
	if hero == null:                       # modul pemain belum ada
		hero = FakePlayer.new()
		hero.position = W.spawn
		m.root.get_node("Entities").add_child(hero)
		hero.add_child(Camera2D.new())
	var gs: Node = root.get_node("GS")
	print("wolf ", W.boss_wolf, " naga ", W.boss_naga, " spawn ", W.spawn)
	bus.enemy_killed.connect(func(k: String, l: int, _p: Vector2) -> void: print("  mati ", k, " ", l))
	gs.stage = 18
	W.tod = 0.45
	var go := func(p: Vector2) -> void:
		hero.global_position = p
		gs.hp = gs.max_hp()
	var stops := [["hutan", W.spawn + Vector2(0, -620)], ["raja", W.boss_wolf], ["selatan", W.spawn + Vector2(0, 1150)], ["naga", W.boss_naga]]
	for s in stops:
		var boss: bool = s[0] == "raja" or s[0] == "naga"
		go.call(s[1] + (Vector2(0, 340) if boss else Vector2.ZERO))
		await create_timer(5.0).timeout
		if boss:
			for e in real.list:
				if e.is_boss and e.position.distance_to(s[1]) < 300.0:
					go.call(e.position + Vector2(110, 30))
					e.provoke()
		for k in 6:
			await create_timer(1.3).timeout
			await snap("dunia_%s%d" % [s[0], k])
		print("  hp pemain ", gs.hp, "/", gs.max_hp())
		var kinds := {}
		for e in real.list: if is_instance_valid(e): kinds[e.kind] = kinds.get(e.kind, 0) + 1
		print(s[0], " ", kinds, " fps ", Engine.get_frames_per_second(), " cpu ", "%.1f" % (Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0), " fisika ", "%.1f ms" % (Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0))
	quit()
