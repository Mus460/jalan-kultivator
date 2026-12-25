extends SceneTree
## Tiga gaya gambar (3D baru di Cloudrest Peak, di tempat lain jatuh ke 2,5D): dunia, letak pemain, dan arah kontrol tetap sama saat berganti bolak-balik.
## ./run.sh headless -s res://tests/uji_gaya.gd
var gagal := 0
func ok(b: bool, s: String) -> void:
	if not b: gagal += 1; print("GAGAL: ", s)
func _initialize() -> void: _run.call_deferred()
func _run() -> void:
	await process_frame
	var W: Node = root.get_node("World")
	root.get_node("GS").save_path = "user://save_uji_gaya.json"
	var main: Node = load("res://core/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.ui.cfg_path = "user://settings_uji_gaya.cfg"
	main.start("api", false)
	for i in 10: await process_frame
	main.ui.set_cfg("gaya", 2)
	for i in 5: await process_frame
	ok(W.miring and not W.tiga, "3D menyala di peta yang belum punya model")
	root.get_node("GS").peta = "w63"
	root.get_node("GS").pos = Vector2.ZERO
	main.root.free()
	main._bangun()
	for i in 10: await process_frame
	var pl: Node2D = get_first_node_in_group("player")
	pl.position = W.spawn + Vector2(37, 21)
	var at := pl.position
	var tetikus := Vector2.INF
	for g in [2, 0, 1, 2, 1, 0, 2]:
		main.ui.set_cfg("gaya", g)
		for i in 10: await process_frame
		pl = get_first_node_in_group("player")
		ok(W.miring == (g >= 1) and W.tiga == (g == 2) and main.root.has_node("Tiga") == (g == 2), "gaya %d tidak berlaku" % g)
		ok(main.view.get_visible_rect().size.is_equal_approx((main.container.size / 4.0).floor()), "ukuran dunia berubah: %s" % main.view.get_visible_rect())
		if tetikus == Vector2.INF: tetikus = main.view.get_mouse_position()
		ok(main.view.get_mouse_position().distance_to(tetikus) < 1.0, "bidikan bergeser antar gaya: %s -> %s" % [tetikus, main.view.get_mouse_position()])
		if g == 2:      # titik 3D jatuh tepat di titik layar gaya 2,5D, setinggi apa pun tanahnya
			var t: Node = main.root.get_node("Tiga")
			t._process(0.0)      # kamera pemain bergerak di langkah fisika, sesudah bingkai terakhir
			for q: Vector2 in [pl.position, pl.position + Vector2(150, -90), pl.position + Vector2(-200, -60)]:
				var l: Vector2 = t._kam.unproject_position(t.tempat(q)) / Vector2(t.gambar.size) * main.view.get_visible_rect().size
				ok(l.distance_to(main.view.canvas_transform * q) < 0.6, "proyeksi meleset %s %s" % [l, main.view.canvas_transform * q])
			var n: int = t._bangunan.size()
			root.get_node("Bus").bangunan_berubah.emit()
			ok(n > 0 and t._bangunan.size() == n, "bangunan 3D menumpuk: %d -> %d" % [n, t._bangunan.size()])
		ok(pl.position.distance_to(at) < 6.0, "pemain bergeser %s -> %s" % [at, pl.position])
		ok(not paused, "permainan tertinggal dalam jeda")
		Input.action_press("right")
		var v: Vector2 = W.layar(pl._move_input())
		Input.action_release("right")
		ok(absf(v.angle()) < 0.01, "tombol kanan tidak ke kanan layar: %s" % v)
		var tengah: Vector2 = pl.get_viewport().get_canvas_transform() * pl.position
		ok(tengah.distance_to(pl.get_viewport().get_visible_rect().size * 0.5) < 60.0, "pemain di luar tengah layar: %s" % tengah)
	print("LULUS" if gagal == 0 else "GAGAL %d" % gagal)
	main.queue_free()
	await process_frame
	quit(gagal)
