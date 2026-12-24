extends SceneTree
## Dunia dibongkar dan dibangun lagi (menyeberang batas, ganti gaya gambar): yang sedang berlangsung pada pemain harus ikut.
## ./run.sh headless --fixed-fps 60 -s res://tests/uji_sambung_dunia.gd
const Wil := preload("res://logic/sekte/data/wilayah.gd")
var gagal := 0
var GS: Node
var W: Node
var main: Node
func _init() -> void: _jalan.call_deferred()
func cek(ok: bool, s: String) -> void:
	if not ok: gagal += 1
	print("  ok   " if ok else "GAGAL: ", s)
func pl() -> Node2D: return get_first_node_in_group("player")
func bingkai(n: int) -> void:
	for k in n:
		paused = false
		await process_frame

func _jalan() -> void:
	await process_frame
	GS = root.get_node("GS")
	W = root.get_node("World")
	var Bus: Node = root.get_node("Bus")
	GS.save_path = "user://save_uji_sambung_dunia_%d.json" % OS.get_process_id()
	main = load("res://core/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.start("api", false)
	W.miring = true
	main.pergi("w63")
	await bingkai(20)

	print("ganti gaya saat kesengsaraan")
	GS.stage = GS.MAJOR.keys()[0] - 1
	GS.xp = GS.xp_need()
	GS.add_item(GS.MAJOR[GS.stage + 1][0], 1)
	cek(GS.try_breakthrough(), "kesengsaraan dimulai")
	var tahap: int = GS.stage
	var total: int = pl()._trib.total
	while pl()._trib.n < 2: await bingkai(1)
	pl().cooldowns["agung_uji"] = 50.0
	W.miring = false
	main.ganti_gaya()
	cek(pl()._trib.get("total", 0) == total, "sambaran diteruskan sesudah ganti gaya")
	cek(pl()._trib.get("n", 9) < 2, "sambaran yang sedang jatuh diulang, bukan dilewati")
	cek(pl().cooldowns.get("agung_uji", 0.0) > 49.0, "jeda jurus ikut waktu ganti gaya")
	for k in 60 * 40:
		if not GS.tribulation: break
		pl()._inv = 1.0
		await bingkai(1)
	cek(not GS.tribulation and GS.stage == tahap + 1, "kesengsaraan selesai dan naik tahap")

	print("menyeberang batas")
	GS.teman = "shuo"
	Bus.warga_berubah.emit()
	var teman: Node2D = get_first_node_in_group("pendamping")
	cek(teman.ucap != "", "pendamping menyapa waktu baru ikut")
	pl().cooldowns["agung_uji"] = 50.0
	var id := Wil.di(Wil.sel("w63") + Vector2i.RIGHT)
	main._seberang(id, "timur", pl())
	cek(W.peta == id, "menyeberang")
	cek(pl().cooldowns.get("agung_uji", 0.0) > 49.0, "jeda jurus ikut menyeberang")
	cek(get_first_node_in_group("pendamping").ucap == "", "pendamping tidak menyapa lagi tiap batas")

	print("bos di sarangnya")
	GS.teman = ""
	main.pergi("embun")
	for b: String in ["wolfking", "naga"]:
		pl().position = W.boss_wolf if b == "wolfking" else W.boss_naga
		main.ganti_gaya()
		await bingkai(30)
		cek(get_nodes_in_group("enemies").any(func(e: Node) -> bool: return e.get("kind") == b), "%s muncul walau permainan dimuat di sarangnya" % b)

	print("bos menyerah lalu dunia dibongkar")
	main.pergi("w33")
	await bingkai(5)
	var kalah: int = GS.counts.get("shuo_duel", 0)
	var bos: Node2D = main.root.get_node("Entities/Enemies").spawn("shuo_duel", pl().position + Vector2(80, 0), 36)
	bos.die()
	cek(GS.counts.get("shuo_duel", 0) == kalah, "bos menyerah dulu sebelum dicatat")
	main.ganti_gaya()
	cek(GS.counts.get("shuo_duel", 0) == kalah + 1, "kemenangan tercatat walau dunia dibongkar saat bos menyerah")
	main.pergi("embun")

	print("terbang di atas pohon")
	var pohon := Vector2.ZERO
	for i: int in range(W.N * 60, W.N * 200):
		if W.solid[i] and i % W.N > 40 and i % W.N < 200: pohon = W.center(Vector2i(i % W.N, i / W.N)); break
	pl().position = pohon
	pl().flying = true
	main.ganti_gaya()
	cek(pl().position.distance_to(pohon) < 1.0 and pl().flying, "tetap terbang di tempat yang sama sesudah ganti gaya")
	GS.save_game()
	main.start("", true)
	cek(pl().position.distance_to(pohon) < 200.0 and not W.blocked(pl().position), "simpanan di atas pohon dimuat di dekatnya (%.0f px)" % pl().position.distance_to(pohon))

	print("murid yang ikut")
	var Sekte: Node = root.get_node("Sekte")
	main.start("api", false)
	GS.stage = 20
	Sekte.berdiri = true
	Sekte.hari = W.day
	var no := []
	for k in 3: no.append(Sekte.murid.masukkan(Sekte.murid.buat({"tahap": 15, "lahir": Sekte.hari - 24 * 25, "pangkat": ["luar", "inti", "tetua"][k]})))
	main.pergi("w63")
	await bingkai(5)
	for n: int in no: cek(Sekte.murid.beri_tugas(n, "ikut").ok, "murid %d diajak" % n)
	await bingkai(5)
	var regu: Node = main.root.get_node("Entities/Regu")
	cek(regu.get_child_count() == 3, "tiga murid tampil di samping pemain")
	pl().move_override = Vector2.RIGHT
	await bingkai(240)
	pl().move_override = Vector2.ZERO
	await bingkai(90)
	for a: Node2D in regu.get_children(): cek(a.position.distance_to(pl().position) < 90.0, "murid %d mengikuti (%.0f px, lawan %s, macet %.1f, tuju %s dari %s ke %s)" % [a.no, a.position.distance_to(pl().position), a._musuh, a._macet, a._tuju, a.position, pl().position])
	cek(regu.get_child(0).position.distance_to(regu.get_child(1).position) > 8.0, "tidak bertumpuk")
	var en: Node = main.root.get_node("Entities/Enemies")
	pl().position = W.spawn + Vector2(0, 700)
	pl().position = W.lapang(pl().position)
	await bingkai(20)
	var e: Node2D = en.spawn("boar", W.lapang(pl().position + Vector2(60, 0)), 10)
	e.provoke()
	var darah: float = e.hp
	for k in 300:
		pl()._inv = 1.0
		if not is_instance_valid(e) or e.dead or e.hp < darah: break
		await bingkai(1)
	cek(not is_instance_valid(e) or e.hp < darah, "murid ikut memukul lawan pemain")
	main._seberang(Wil.di(Wil.sel("w63") + Vector2i.RIGHT), "timur", pl())
	await bingkai(5)
	cek(main.root.get_node("Entities/Regu").get_child_count() == 3, "murid ikut menyeberang batas")
	Sekte.murid.beri_tugas(no[0], "")
	await bingkai(5)
	cek(main.root.get_node("Entities/Regu").get_child_count() == 2, "yang disuruh pulang hilang dari rombongan")
	main.queue_free()
	await process_frame
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(GS.save_path + x)
	print("GAGAL %d" % gagal if gagal else "LULUS")
	quit(mini(gagal, 1))
