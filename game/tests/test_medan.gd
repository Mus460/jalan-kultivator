extends SceneTree
## Uji modul medan di dunia kecil buatan. Jendela: ./run.sh win -s res://tests/test_medan.gd -- --out=C:/folder
## Tanpa jendela: ./run.sh headless -s res://tests/test_medan.gd  (hanya logika)
var W: Node
var bus: Node
var view: SubViewport
var cam: Camera2D
var pl: Node2D
var objs: Node2D
var out := ""

class Dummy extends Node2D:
	var vel := Vector2.ZERO
	var flying := false
	var radius := 6.0

func _init() -> void: _run.call_deferred()

func _run() -> void:
	await process_frame
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.substr(6)
	W = root.get_node("World")
	bus = root.get_node("Bus")
	var sd := 0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--seed="): sd = int(a.substr(7))
	if sd: W.reset(); load("res://world/world_gen.gd").new().generate(sd)
	else: _world()
	var box := SubViewportContainer.new()
	box.stretch = true
	box.stretch_shrink = 4
	box.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(box)
	box.size = Vector2(1920, 1080)
	view = SubViewport.new()
	view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	view.snap_2d_transforms_to_pixel = true
	box.add_child(view)
	var r := Node2D.new()
	view.add_child(r)
	var ter: Node = load("res://render/terrain.gd").new()
	ter.name = "Terrain"
	r.add_child(ter)
	var wat: Node = load("res://render/water_view.gd").new()
	r.add_child(wat)
	var ents := Node2D.new()
	ents.y_sort_enabled = true
	r.add_child(ents)
	objs = load("res://render/objects.gd").new()
	ents.add_child(objs)
	pl = Dummy.new()
	pl.add_to_group("player")
	var sp := Sprite2D.new()
	sp.texture = root.get_node("Art").tex("player", Vector2i(24, 32))
	sp.region_enabled = true
	sp.region_rect = Rect2(0, 0, 24, 32)
	sp.offset = Vector2(0, -16)
	pl.add_child(sp)
	ents.add_child(pl)
	cam = Camera2D.new()
	pl.add_child(cam)
	cam.make_current()

	if sd:
		var li: Node = load("res://render/lighting.gd").new()
		r.add_child(li)
		await _tour()
		quit()
		return
	# logika: isi petak mengikuti dunia, juga tanpa sinyal, dan tidak bocor
	pl.position = Vector2(128, 120) * 16.0
	await _frames(3)
	var t := Vector2i(128, 118)
	var i := t.y * 256 + t.x
	W.obj[i] = W.O.OAK
	bus.tile_changed.emit(t)
	await _frames(2)
	assert(objs._cells[i].tree.is_valid(), "pohon baru muncul lewat sinyal")
	W.obj[i] = W.O.NONE
	await _frames(24)
	assert(not objs._cells[i].tree.is_valid(), "pohon hilang tanpa sinyal")
	W.wall[i] = 5.0
	bus.tile_changed.emit(t)
	await _frames(30)
	assert(objs._cells[i].wall, "dinding")
	W.wall[i] = 0.0
	await _frames(24)
	assert(not objs._cells[i].wall, "dinding hilang")
	for k in 60:
		pl.position = Vector2(100 + k % 7 * 9, 100 + k % 5 * 12) * 16.0
		await process_frame
	var n0: int = objs._all.size()
	for k in 120:
		pl.position = Vector2(100 + k % 7 * 9, 100 + k % 5 * 12) * 16.0
		await process_frame
	assert(objs._all.size() <= n0 + 60, "pool dipakai ulang %d -> %d" % [n0, objs._all.size()])
	print("logika medan OK, item pool=", objs._all.size())
	if out == "":
		quit()
		return

	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	await _shot("1_hutan", Vector2(123, 121))
	W.tod = 0.35
	await _shot("2_pantai", Vector2(101, 128))
	W.rain = 1.0; W.cloud = 0.8; W.wind = Vector2(45, 0)
	ter.wet = 1.0
	await _shot("3_danau_hujan", Vector2(128, 138))
	W.rain = 0.0; W.cloud = 0.0; W.wind = Vector2(12, 0); ter.wet = 0.0
	for y in range(130, 146): for x in range(118, 129): W.ice[y * 256 + x] = 20.0 if Vector2(x - 121, y - 136).length() < 5.5 else 0.0
	await _shot("4_es_sungai", Vector2(130, 135))
	await _shot("5_tebing", Vector2(148, 121))
	await _shot("6_lava", Vector2(128, 160))
	await _shot("7_bangunan", Vector2(112, 118))
	ter.snow = 0.8; ter.wet = 0.0
	await _shot("8_salju", Vector2(128, 97))
	ter.snow = 0.0
	# dinding bumi, pohon terbakar, rumput tersibak
	for x in 5:
		var j := 124 * 256 + 119 + x
		W.obj[j] = 0; W.wall[j] = 30.0
	for x in 4:
		var j := 119 * 256 + 119 + x * 2
		W.obj[j] = W.O.OAK; W.burn[j] = 30.0
	await _shot("9_dinding", Vector2(123, 122))
	bus.explosion.emit(pl.position + Vector2(40, 20), 40.0, "api")
	await _frames(12)
	# biaya skrip saja
	var us := 0
	for k in 300:
		pl.position.x -= 3.0
		cam.force_update_scroll()
		var a := Time.get_ticks_usec()
		for n: Node in [ter, wat, objs]: n._process(0.016)
		us += Time.get_ticks_usec() - a
		await process_frame
	print("skrip medan: %.3f ms/frame sambil berjalan" % (us / 300000.0))
	# ongkos: jalan terus supaya petak mengalir
	pl.position = Vector2(110, 120) * 16.0
	var t0 := Time.get_ticks_usec()
	for k in 300:
		pl.position.x += 3.0
		await process_frame
	print("300 frame tanpa vsync: %.2f ms/frame" % ((Time.get_ticks_usec() - t0) / 300000.0))
	print("draw call 2D: ", RenderingServer.viewport_get_render_info(view.get_viewport_rid(), RenderingServer.VIEWPORT_RENDER_INFO_TYPE_CANVAS, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME))
	quit()

## Keliling dunia asli dari world_gen: tiap jenis pemandangan dipotret.
func _tour() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	W.tod = 0.42
	await _shot("w_sekte", W.spawn / 16.0)
	var want := {
		"tebing": func(i: int) -> bool: return [0, 1, 2, 3].all(func(k: int) -> bool: return W.cliff[i + k] == 1 and W.height[i + k] > W.height[i + k + 256] + 1.0) and W.ground[i + 512] in [W.G.GRASS, W.G.FOREST, W.G.BAMBOO],
		"tebing_salju": func(i: int) -> bool: return [0, 1, 2].all(func(k: int) -> bool: return W.cliff[i + k] == 1 and W.height[i + k] > W.height[i + k + 256] + 1.0) and W.ground[i] == W.G.SNOW,
		"sungai": func(i: int) -> bool: return W.water[i] > 0.2 and Vector2(W.flow_x[i], W.flow_y[i]).length() > 15.0 and W.ground[i + 1280] == W.G.GRASS,
		"lava": func(i: int) -> bool: return W.ground[i] == W.G.LAVA and W.ground[i + 3] == W.G.LAVA,
		"jembatan": func(i: int) -> bool: return W.ground[i] == W.G.BRIDGE and W.ground[i + 1] == W.G.BRIDGE,
		"pantai": func(i: int) -> bool: return W.ground[i] == W.G.SAND and W.water[i] <= 0.0 and W.water[i + 4] > 0.1,
		"bambu": func(i: int) -> bool: return W.ground[i] == W.G.BAMBOO and W.ground[i + 4] == W.G.BAMBOO and W.ground[i - 1024] == W.G.BAMBOO,
	}
	for n: String in want:
		var hit := []
		for i in range(256 * 12, 256 * 244):
			if i % 256 > 20 and i % 256 < 236 and want[n].call(i): hit.append(i)
		if hit.is_empty():
			print("tidak ada: ", n)
			continue
		var i: int = hit[hit.size() / 2]
		await _shot("w_" + n, Vector2(i % 256, i / 256 + 2))
	W.tod = 0.95
	await _shot("w_malam", W.spawn / 16.0 + Vector2(6, 14))

func _frames(n: int) -> void:
	for k in n: await process_frame

func _shot(n: String, tile: Vector2) -> void:
	pl.position = tile * 16.0 - Vector2(40, 0)
	pl.vel = Vector2(70, 0)
	var start := Time.get_ticks_msec()
	while Time.get_ticks_msec() - start < 900:
		pl.position = tile * 16.0 - Vector2(40, 0) + Vector2(70, 0) * (Time.get_ticks_msec() - start) * 0.001
		if Engine.get_process_frames() % 40 == 0: bus.splash.emit(pl.position + Vector2(randf_range(-90, 90), randf_range(-60, 60)), 1.0)
		await process_frame
	await RenderingServer.frame_post_draw
	var im := view.get_texture().get_image()
	im.resize(im.get_width() * 3, im.get_height() * 3, Image.INTERPOLATE_NEAREST)
	im.save_png(out + "/" + n + ".png")

func _world() -> void:
	W.reset()
	var no := FastNoiseLite.new()
	no.frequency = 0.05
	for y in 256: for x in 256:
		var i := y * 256 + x
		var c := Vector2(x - 128, y - 128)
		var land := 30.0 - c.length() + no.get_noise_2d(x, y) * 9.0
		W.height[i] = 1.0 + no.get_noise_2d(x * 0.8, y * 0.8) * 4.0
		if land < 0.0:
			W.ground[i] = W.G.SAND if land > -3 else W.G.SEABED
			W.water[i] = clampf(-land * 0.35, 0.05, 6.0)
			W.height[i] = -W.water[i]
		elif land < 3.0: W.ground[i] = W.G.SAND
		elif y < 108: W.ground[i] = W.G.SNOW
		elif y > 151: W.ground[i] = W.G.ASH
		else: W.ground[i] = W.G.FOREST if no.get_noise_2d(x + 500, y) > 0.02 else W.G.GRASS
		if land > 3.0 and randf() < 0.07:
			W.obj[i] = [W.O.OAK, W.O.PINE, W.O.BAMBOO, W.O.PEACH, W.O.ROCK, W.O.HERB, W.O.CRYSTAL, W.O.LANTERN, W.O.ORE][randi() % 9]
			if y < 108: W.obj[i] = W.O.SNOWPINE
			if y > 151: W.obj[i] = [W.O.DEADTREE, W.O.FLAMEFLOWER, W.O.ROCK][randi() % 3]
		var lake := 6.0 - Vector2(x - 121, y - 136).length() + no.get_noise_2d(x * 2, y * 2) * 2.0
		if lake > 0.0:
			W.water[i] = lake * 0.4
			W.obj[i] = W.O.LOTUS if randf() < 0.05 else 0
			W.ground[i] = W.G.SAND
		var ry := 134.0 + sin(x * 0.3) * 1.5
		if x > 125 and absf(y - ry) < 1.7 and land > -2:
			W.water[i] = 0.8; W.flow_x[i] = 50.0; W.flow_y[i] = cos(x * 0.3) * 20.0; W.ground[i] = W.G.SAND; W.obj[i] = 0
		if x in [134, 135] and y > 112 and y < 150:
			W.obj[i] = 0
			W.ground[i] = W.G.BRIDGE if W.water[i] > 0.1 else W.G.PATH
		if x > 143 and x < 153 and y > 111 and y < 122 and not (x < 146 and y > 118): W.cliff[i] = 1; W.obj[i] = 0; W.height[i] = 9.0
		if y < 97 and x < 128 and y > 93 and land > 3: W.cliff[i] = 1; W.obj[i] = 0; W.height[i] = 9.0
		if Vector2(x - 128, (y - 161) * 1.6).length() < 6.0: W.ground[i] = W.G.LAVA; W.obj[i] = 0
		if x < 122 and x > 107 and y > 109 and y < 121: W.ground[i] = W.G.PATH; W.obj[i] = 0
	W.ground0 = W.ground.duplicate()
	for b in [["b_hall", 114, 116], ["b_house", 121, 119], ["b_pagoda", 107, 119], ["b_gate", 113, 124]]:
		W.buildings.append({"art": b[0], "pos": Vector2(b[1], b[2]) * 16.0})
