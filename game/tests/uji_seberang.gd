extends SceneTree
## Berjalan sungguhan melintasi batas daerah lewat main.gd, bolak-balik, lalu berlayar dari pulau lama.
## ./run.sh headless --fixed-fps 60 -s res://tests/uji_seberang.gd [-- --dari=w63]
const Wil := preload("res://logic/sekte/data/wilayah.gd")
var gagal := 0
func _init() -> void: _jalan.call_deferred()
func cek(ok: bool, s: String) -> void:
	if not ok: gagal += 1
	print("  ok   " if ok else "GAGAL: ", s)

func _jalan() -> void:
	await process_frame
	var GS: Node = root.get_node("GS")
	var W: Node = root.get_node("World")
	GS.save_path = "user://save_uji_seberang_%d.json" % OS.get_process_id()
	var dari := "w63"
	for a in OS.get_cmdline_user_args(): if a.begins_with("--dari="): dari = a.substr(7)
	var main: Node = load("res://core/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.start("api", false)
	for s: Array in [["timur", Vector2.RIGHT, "barat"], ["barat", Vector2.LEFT, "timur"], ["selatan", Vector2.DOWN, "utara"], ["utara", Vector2.UP, "selatan"]]:
		var id := Wil.di(Wil.sel(dari) + Vector2i(s[1]))
		if id == "": continue
		main.pergi(dari)
		var pl: Node2D = get_first_node_in_group("player")
		pl.position = W.lapang(W.masuk[s[0]] - s[1] * 200.0)
		GS.stage = 60      # badai benua menumbangkan pemain baru, dan yang tumbang bangkit di tengah peta
		GS.hp = GS.max_hp()
		paused = false
		for k in 60: await process_frame
		get_first_node_in_group("weather").force("badai", 300.0)
		var awal: Vector2 = pl.position
		cek(main._calon == id, "%s mulai dibuat di belakang layar" % id)
		while main._tugas >= 0 and not WorkerThreadPool.is_task_completed(main._tugas): await process_frame      # berjalan biasa memberi waktu 7 detik
		pl.position = W.masuk[s[0]]
		pl.move_override = s[1]
		var t := 0
		for k in 400:
			paused = false
			var a := Time.get_ticks_msec()
			await process_frame
			if W.peta == id: t = Time.get_ticks_msec() - a; break
		cek(W.peta == id and GS.peta == id, "%s ke %s lewat jalan %s" % [dari, id, s[0]])
		if W.peta != id: continue
		pl = get_first_node_in_group("player")
		cek(pl.position.distance_to(W.masuk[s[2]]) < 64.0, "muncul di jalan yang sama (%.0f px)" % pl.position.distance_to(W.masuk[s[2]]))
		cek(pl.vel.dot(s[1]) > 20.0 and pl.facing.dot(s[1]) > 0.5, "laju dan arah hadap terbawa")
		cek(get_first_node_in_group("weather").kind in ["badai", "debu", "salju", "hujan", "berawan"], "cuaca diteruskan")
		print("       ganti daerah %d ms" % t)
		for k in 30: await process_frame
		cek(W.peta == id, "tidak terpental balik")
	main.pergi("embun")
	cek(W.peta == "embun" and W.gerbang != Vector2.ZERO, "pulau lama")
	root.get_node("Bus").pergi.emit("w33")
	cek(W.peta == Wil.PELABUHAN, "dari pulau lama berlabuh di pelabuhan, bukan langsung ke w33")
	cek(get_first_node_in_group("player").position.distance_to(W.gerbang) < 60.0, "turun di sebelah perahu")
	root.get_node("Bus").pergi.emit("embun")
	cek(W.peta == "embun", "pulang ke pulau")
	var Sekte: Node = root.get_node("Sekte")      # sekte berdiri dan punya dermaga: boleh langsung pulang
	Sekte.berdiri = true
	for b: Array in [[91, "aula", 118, 108, 3], [92, "dermaga", 134, 134, 1]]: Sekte.bangunan.s.b.append({"no": b[0], "id": b[1], "x": b[2], "y": b[3], "lv": b[4], "sisa": 0, "rusak": 0.0, "pindah": false})
	root.get_node("Bus").pergi.emit("w63")
	cek(W.peta == Wil.RUMAH and W.gerbang != Vector2.ZERO and not W.blocked(W.gerbang), "dermaga sekte jadi tempat bersandar")
	cek(W.buildings.any(func(b: Dictionary) -> bool: return b.get("no", 0) == 91), "bangunan pemain terpasang di rumah sekte")
	cek(W.situs[0].kotak.size.x >= 43.0 * 32.0, "lahan ikut melebar bersama aula")
	main.queue_free()
	await process_frame
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(GS.save_path + x)
	print("GAGAL %d" % gagal if gagal else "LULUS")
	quit(mini(gagal, 1))
