extends SceneTree
## Klik mouse sungguhan pada "Layar penuh" / "Jendela", F11, dan tombol besarkan. ./run.sh win --audio-driver Dummy -s res://tests/uji_penuh.gd
var gagal := 0

func _initialize() -> void: _run()

func periksa(nama: String, penuh: bool) -> void:
	await create_timer(0.8, true).timeout
	var m := DisplayServer.window_get_mode()
	var baik := (m == DisplayServer.WINDOW_MODE_FULLSCREEN) == penuh
	if penuh: baik = baik and DisplayServer.window_get_size() >= DisplayServer.screen_get_size()
	if not baik: gagal += 1
	print("%s %s: mode %d, jendela %s, layar %s" % ["ok  " if baik else "GAGAL", nama, m, DisplayServer.window_get_size(), DisplayServer.screen_get_size()])

func klik(ui: Node, teks: String) -> void:
	for b: Button in ui.panel.find_children("*", "Button", true, false):
		if b.text != teks: continue
		var p := root.get_final_transform() * b.get_global_transform_with_canvas() * (b.size * 0.5)
		for tekan in [true, false]:
			var g := InputEventMouseMotion.new()      # kursor sungguhan yang tersenggol di antara tekan dan lepas membatalkan tombol
			g.position = p
			g.global_position = p
			g.button_mask = 0 if tekan else MOUSE_BUTTON_MASK_LEFT
			Input.parse_input_event(g)
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.position = p
			e.global_position = p
			e.pressed = tekan
			Input.parse_input_event(e)
			await process_frame
			await process_frame
		return
	print("GAGAL tombol %s tidak ada" % teks)
	gagal += 1

func _run() -> void:
	await process_frame
	root.get_node("/root/GS").save_path = "user://save_uji_penuh.json"
	var main: Node = load("res://core/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	await create_timer(0.5, true).timeout
	var ui: Node = main.ui
	ui.cfg_path = "user://settings_uji_penuh.cfg"
	ui.set_cfg("full", false)
	ui.open("settings", null, "title")
	await periksa("awal", false)
	await klik(ui, "Layar penuh"); await periksa("klik Layar penuh", true)
	await klik(ui, "Jendela"); await periksa("klik Jendela", false)
	for penuh in [true, false]:
		var e := InputEventKey.new()
		e.physical_keycode = KEY_F11
		e.keycode = KEY_F11
		e.pressed = true
		Input.parse_input_event(e)
		await periksa("F11", penuh)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED); await periksa("tombol besarkan", true)
	await klik(ui, "Jendela"); await periksa("kembali ke jendela", false)
	DirAccess.remove_absolute(ui.cfg_path)
	quit(1 if gagal else 0)
