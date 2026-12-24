extends SceneTree
## Goyangan pohon tidak boleh makin cepat setelah lama bermain: titik yang berubah per bingkai pada menit 0 dan menit 100 harus setara.
## ./run.sh win --fixed-fps 60 --audio-driver Dummy -s res://tests/uji_goyang.gd
func _initialize() -> void: _run()

func ukur(main: Node, ter: Node, waktu: float) -> float:
	ter.time = waktu
	for i in 30: await process_frame
	var lama: PackedByteArray
	var beda := 0
	for i in 90:
		await RenderingServer.frame_post_draw
		var b := root.get_texture().get_image()
		b.resize(480, 270, Image.INTERPOLATE_NEAREST)
		b.convert(Image.FORMAT_L8)
		var d := b.get_data()
		if i > 0: for k in range(0, d.size(), 3): if absi(d[k] - lama[k]) > 12: beda += 1
		lama = d
	return beda / 89.0

func _run() -> void:
	await process_frame
	root.get_node("/root/GS").save_path = "user://save_uji_goyang.json"
	var main: Node = load("res://core/main.tscn").instantiate()
	root.add_child(main)
	current_scene = main
	await create_timer(0.4).timeout
	seed(7)      # dunia dan cuaca acak mengubah hitungan titik puluhan kali lipat
	main.start("api", false)
	var pl: Node2D = get_first_node_in_group("player")
	pl.aim_override = pl.position + Vector2(40, 0)      # kamera ikut kursor; tetikus pemilik laptop menggeser seluruh gambar
	await create_timer(3.0).timeout
	var ter: Node = null
	for n in root.find_children("*", "", true, false): if n.get_script() and str(n.get_script().resource_path).ends_with("render/terrain.gd"): ter = n
	var wx: Node = get_first_node_in_group("weather")
	wx.force("cerah", 900.0)
	wx._speed_to = 24.0
	var awal := await ukur(main, ter, 5.0)
	var akhir := await ukur(main, ter, 6000.0)
	var baik := akhir < awal * 1.6 + 5.0
	print("%s titik berubah per bingkai: menit 0 = %.1f, menit 100 = %.1f" % ["ok  " if baik else "GAGAL", awal, akhir])
	quit(0 if baik else 1)
