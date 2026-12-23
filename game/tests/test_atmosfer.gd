extends SceneTree
## Uji atmosfer. Headless: periksa perilaku. Jendela (-- --out=C:/dir): adegan + screenshot + waktu CPU.
## Dunia tiruan: rumput kiri, hutan persik atas, sungai mengalir ke kanan di tengah, salju kanan atas, vulkanik kanan bawah.
var W: Node
var B: Node
var bad := 0

class Ground extends Node2D:
	var w: Node
	func _draw() -> void:
		var cols := [Color("d8c48a"), Color("5f9a48"), Color("3f7a42"), Color("dfe8f2"), Color("7d7f8a"), Color("4b434c"), Color("b59a70"), Color("2f5f9a"), Color("2a2422"), Color("8a6238"), Color("f0641e"), Color("6fa050")]
		for y in range(100, 156):
			for x in range(90, 166):
				var i: int = y * 256 + x
				var c: Color = cols[w.ground[i]]
				if w.water[i] > 0.1: c = Color("2f78b8")
				draw_rect(Rect2(x * 16, y * 16, 16, 16), c.darkened(0.05 * ((x + y) % 2)))
				if w.obj[i] in w.TREES: draw_circle(Vector2(x * 16 + 8, y * 16 - 14), 15, c.darkened(0.4))
				elif w.obj[i]: draw_rect(Rect2(x * 16 + 5, y * 16 - 12, 6, 24), Color("c8c0b0"))
class Hero extends Node2D:
	var z := 0.0
	var meditating := false
	func _draw() -> void: draw_rect(Rect2(-6, -28, 12, 28), Color("e8e0ff"))
class FakeWeather extends Node:
	var kind := "cerah"
class FakeSim extends Node:
	func conduct(p: Vector2) -> Array[Vector2i]:
		var o: Array[Vector2i] = []
		for i in 80: o.append(Vector2i(int(p.x) / 16 - 10 + i % 20, 126 + i / 20))
		return o

func check(ok: bool, what: String) -> void:
	print("ok   " if ok else "GAGAL ", what)
	if not ok: bad += 1

func _initialize() -> void: _run.call_deferred()

func _run() -> void:
	await process_frame
	W = root.get_node("/root/World")
	B = root.get_node("/root/Bus")
	W.reset()
	for y in 256:
		for x in 256:
			var i := y * 256 + x
			W.ground[i] = 1
			if x > 134: W.ground[i] = 3 if y < 126 else 5
			if y >= 126 and y < 130: W.water[i] = 0.9; W.flow_x[i] = 40.0
			elif x > 138 and y > 131 and x < 143: W.ground[i] = 10
			elif x < 126 and (x * 7 + y * 13) % 11 == 0: W.obj[i] = W.O.PEACH if x < 118 else W.O.OAK
	W.obj[124 * 256 + 128] = W.O.LANTERN
	W.obj[124 * 256 + 133] = W.O.CRYSTAL
	W.buildings.append({art = "b_house", pos = Vector2(120 * 16, 124 * 16)})
	var vp := SubViewport.new()
	vp.size = Vector2i(480, 270)
	vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	vp.snap_2d_transforms_to_pixel = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var show := TextureRect.new()
	show.texture = vp.get_texture()
	show.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(show)
	var wr := Node2D.new()
	vp.add_child(wr)
	var g := Ground.new(); g.w = W; wr.add_child(g)
	var ents := Node2D.new(); ents.name = "Entities"; ents.y_sort_enabled = true; wr.add_child(ents)
	var hero := Hero.new(); hero.add_to_group("player"); hero.position = Vector2(2050, 2010); ents.add_child(hero)
	var cam := Camera2D.new(); hero.add_child(cam)
	var sim := FakeSim.new(); sim.add_to_group("sim"); wr.add_child(sim)
	var we := FakeWeather.new(); we.add_to_group("weather"); wr.add_child(we)
	var fx: Node2D = load("res://render/fx.gd").new(); fx.name = "Fx"; wr.add_child(fx)
	var wx: Node2D = load("res://render/weather_view.gd").new(); wr.add_child(wx)
	var li: Node2D = load("res://render/lighting.gd").new(); wr.add_child(li)
	var out := ""
	for a in OS.get_cmdline_user_args(): if a.begins_with("--out="): out = a.substr(6)
	await create_timer(0.3).timeout

	# --- perilaku ---
	var river := Vector2(2050, 2050)
	fx._ps.clear()
	fx._leaf(river, 1.0, Vector2.ZERO, 0.0)
	var leaf = fx._ps[-1]
	fx.spawn(fx.K.DEBRIS, Vector2(2050, 1990), 30.0, Vector2.ZERO, 0.0, 9.0, Color.WHITE, 2.0)
	var rock = fx._ps[-1]
	var bounced := false
	for i in 90:
		fx._update_particles(1.0 / 60.0)
		if rock.vz > 0.0: bounced = true
	check(leaf.rest and leaf.p.x > river.x + 30.0, "daun mengapung dan hanyut arus (+%.0f px)" % (leaf.p.x - river.x))
	check(bounced and rock.rest and rock.z == 0.0, "kerikil memantul lalu diam")
	var splashes := [0]
	var cnt := func(_p, _s): splashes[0] += 1
	B.splash.connect(cnt)
	W.rain = 1.0
	for i in 120: wx._process(1.0 / 60.0)
	B.splash.disconnect(cnt)
	check(splashes[0] > 5 and splashes[0] <= 32, "percikan hujan di air dibatasi: %d dalam 2 dtk" % splashes[0])
	W.rain = 0.0
	for i in 60: wx._process(1.0 / 60.0)
	check(Array(wx._g).all(func(v): return v.x <= 0.0), "hujan berhenti tuntas")
	for i in 900: fx.burst(Vector2(2050, 2000), "api", 1)
	check(fx._ps.size() <= fx.MAXP, "partikel dibatasi %d" % fx._ps.size())
	fx._ps.clear()
	cam.offset = Vector2(5, 0)
	B.shake.emit(8.0)
	for i in 200: fx._apply_shake(1.0 / 60.0)
	check(cam.offset == Vector2(5, 0), "guncangan mengembalikan offset kamera")
	cam.offset = Vector2.ZERO
	check(li._statics.size() >= 5, "sumber cahaya diam: %d" % li._statics.size())

	if out != "" and DisplayServer.get_name() != "headless":
		var shots := {
			"1_siang": func(): W.tod = 0.5; W.cloud = 0.5,
			"2_senja_api": func():
				W.tod = 0.76; W.cloud = 0.2
				for y in range(118, 123): for x in range(121, 126): W.burn[y * 256 + x] = 9.0,
			"3_malam": func(): W.tod = 0.95; W.cloud = 0.0; W.burn.fill(0.0); hero.meditating = true,
			"4_badai_petir": func(): W.tod = 0.6; W.rain = 1.0; W.storm = 1.0; W.cloud = 1.0; W.wind = Vector2(70, 5); hero.meditating = false,
			"5_kabut": func(): W.tod = 0.3; W.rain = 0.0; W.storm = 0.0; W.cloud = 0.6; W.fog = 1.0; W.wind = Vector2(12, 0),
			"6_salju": func(): W.fog = 0.0; W.tod = 0.4; W.rain = 0.7; we.kind = "salju",
			"7_elemen": func(): W.rain = 0.0; we.kind = "cerah"; W.tod = 0.88,
			"8_vulkanik": func(): hero.position = Vector2(2200, 2090); W.tod = 0.8,
		}
		for n: String in shots:
			shots[n].call()
			await create_timer(1.6 if n != "6_salju" else 4.0).timeout
			if n.begins_with("4"): B.lightning.emit(Vector2(2010, 2060), 1.0)
			if n.begins_with("7"):
				var x := 1870
				for e in ["api", "es", "petir", "angin", "tanah", "phys"]:
					B.explosion.emit(Vector2(x, 1940), 30.0, e)
					B.damage_popup.emit(Vector2(x, 1940), x - 1700, e, false)
					x += 70
				B.damage_popup.emit(hero.position, 37, "phys", true)
				B.enemy_killed.emit("wolf", 3, hero.position + Vector2(60, 0))
			if n.begins_with("4") or n.begins_with("7"): await create_timer(0.14).timeout
			await RenderingServer.frame_post_draw
			var im := vp.get_texture().get_image()
			im.resize(960, 540, Image.INTERPOLATE_NEAREST)
			im.save_png(out + "/" + n + ".png")
			print("shot ", n, " partikel=", fx._ps.size(), " lampu=", li._n, " fps=", Engine.get_frames_per_second())
	# --- biaya CPU keadaan terburuk ---
	hero.position = Vector2(2050, 2010)
	W.rain = 1.0; W.storm = 1.0; W.tod = 0.95; W.wind = Vector2(70, 5)
	for y in range(118, 126): for x in range(114, 132): W.burn[y * 256 + x] = 60.0
	await process_frame
	await process_frame
	for i in 30: B.explosion.emit(hero.position + Vector2(i * 4 - 60, -40), 40.0, "api")
	var us := {}
	for m: Node2D in [fx, wx, li]:
		var t0 := Time.get_ticks_usec()
		for i in 60: m._process(1.0 / 60.0)
		us[m.get_script().resource_path.get_file()] = (Time.get_ticks_usec() - t0) / 60
	print("CPU us/frame (tanpa _draw): ", us, " partikel=", fx._ps.size())
	print("LULUS" if bad == 0 else "ADA %d GAGAL" % bad)
	quit(bad)
