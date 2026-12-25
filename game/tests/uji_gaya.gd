extends SceneTree
## Dua gaya gambar: dunia, letak pemain, dan arah kontrol tetap sama saat berganti bolak-balik.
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
	var pl: Node2D = get_first_node_in_group("player")
	pl.position = W.spawn + Vector2(37, 21)
	var at := pl.position
	for g in [0, 1, 0, 1]:
		main.ui.set_cfg("gaya", g)
		for i in 10: await process_frame
		pl = get_first_node_in_group("player")
		ok(W.miring == (g == 1), "gaya %d tidak berlaku" % g)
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
