extends SceneTree
## Semua jurus (wujud 4 dan 5) dan jurus agung dilepas, lalu dunianya dibuang, pemainnya tumbang, terbang, atau berganti gaya di tengahnya, di dua gaya gambar.
## Sesudah itu jumlah simpul, sambungan sinyal, dan bunyi harus kembali. ./run.sh headless --fixed-fps 60 -s res://tests/uji_bocor.gd [-- --miring=0]
const Wil := preload("res://logic/sekte/data/wilayah.gd")
var gagal := 0
var GS: Node
var W: Node
var B: Node
var S: Node
var main: Node
func _initialize() -> void: _jalan.call_deferred()
func cek(ok: bool, s: String) -> void:
	if not ok: gagal += 1
	print("  ok   " if ok else "GAGAL: ", s)
func pl() -> Node2D: return get_first_node_in_group("player")
func bingkai(n: int) -> void:
	for k in n:
		paused = false
		await process_frame
func sinyal() -> int:
	var n := 0
	for s: Dictionary in B.get_signal_list(): n += B.get_signal_connection_list(s.name).size()
	return n
func segar() -> void:
	GS.hp = GS.max_hp(); GS.qi = GS.max_qi()
	pl().cooldowns.clear(); pl()._stun = 0.0
func musuh() -> void:
	var en: Node = main.root.get_node("Entities/Enemies")
	for k in 4:
		var e: Node2D = en.spawn(["boar", "wolf", "golem", "rogue"][k], W.lapang(pl().position + Vector2.from_angle(k * 1.5) * 60.0), 40)
		e.max_hp = 1e7; e.hp = 1e7
		e.provoke()
func semua() -> void:
	for id: String in ["api", "es", "petir", "angin", "tanah"]:
		segar()
		pl().aim_override = pl().position + Vector2(60, 10)
		pl().cast(id)
	for id: String in ["aura", "pedang", "dharma", "domain"]:
		segar()
		pl().agung(id)
		cek(pl().cooldowns.has(id), "jurus agung %s terlepas (tumbang %s, kurang %s, qi %.0f)" % [id, pl().dead, GS.agung_kurang(id), GS.qi])

func _jalan() -> void:
	await process_frame
	GS = root.get_node("GS"); W = root.get_node("World"); B = root.get_node("Bus"); S = root.get_node("Sekte")
	GS.save_path = "user://save_uji_bocor_%d.json" % OS.get_process_id()
	W.miring = not "--miring=0" in OS.get_cmdline_user_args()
	main = load("res://core/main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.start("api", false)
	S.berdiri = true
	S.hari = W.day
	S.perang.s.tenang = 9999
	for b: Array in [[91, "aula", 118, 108, 5], [92, "pustaka", 134, 134, 5]]: S.bangunan.s.b.append({"no": b[0], "id": b[1], "x": b[2], "y": b[3], "lv": b[4], "sisa": 0, "rusak": 0.0, "pindah": false})
	GS.stage = 80
	GS.teman = "shuo"
	var no: int = S.murid.masukkan(S.murid.buat({"tahap": 40, "lahir": S.hari - 24 * 25}))
	S.murid.beri_tugas(no, "ikut")
	main.pergi("w62")
	await bingkai(60)
	var simpul0 := Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	var yatim0 := Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
	var sinyal0 := sinyal()
	for tingkat: int in [10, 15]:
		for id: String in GS.D.SKILLS: GS.skills[id] = tingkat
		cek(GS.evo("api") == (4 if tingkat == 10 else 5), "wujud %d" % GS.evo("api"))
		for akhir: String in ["biasa", "terbang", "tumbang", "seberang", "gaya", "berlayar"]:
			pl().position = W.lapang(W.spawn + Vector2(0, 600))
			musuh()
			await bingkai(3)
			if akhir == "terbang": pl().flying = true
			semua()
			await bingkai({"biasa": 200, "terbang": 120}.get(akhir, 45))
			match akhir:
				"terbang": pl().flying = false
				"tumbang":
					pl()._inv = 0.0
					GS.hp = 1.0
					pl()._lose(9999.0, "phys")
					cek(pl().dead, "tumbang")
					semua_mati()
					await bingkai(230)
					var lama := 0
					while pl().dead and lama < 600:
						lama += 1
						await bingkai(1)
					print("       bangkit sesudah %d bingkai lagi" % lama)
					cek(not pl().dead and GS.hp > 0.0, "bangkit lagi (skala waktu %.2f, darah %.0f)" % [Engine.time_scale, GS.hp])
				"seberang": main._seberang("w63" if W.peta == "w62" else "w62", "barat" if W.peta == "w62" else "timur", pl())
				"gaya":
					W.miring = not W.miring
					main.ganti_gaya()
				"berlayar": main.pergi("embun"); await bingkai(30); main.pergi("w62")
			await bingkai(40)
			print("       %s selesai" % akhir)
	await sekaligus()
	W.miring = not "--miring=0" in OS.get_cmdline_user_args()
	main.pergi("w62")
	pl().position = W.spawn
	await bingkai(240)
	var simpul := Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	var yatim := Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
	cek(simpul < simpul0 + 60, "simpul %d -> %d" % [simpul0, simpul])
	cek(yatim <= yatim0, "simpul yatim %d -> %d" % [yatim0, yatim])
	cek(sinyal() <= sinyal0 + 2, "sambungan Bus %d -> %d" % [sinyal0, sinyal()])
	main.queue_free()
	await process_frame
	for x in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(GS.save_path + x)
	print("GAGAL %d" % gagal if gagal else "LULUS")
	quit(mini(gagal, 1))

## Menyamar, lalu diserang, lalu petir kesengsaraan, lalu ganti gaya, lalu tumbang, lalu pergi dari daerah itu.
func sekaligus() -> void:
	main.pergi("w63")
	await bingkai(20)
	var t: String = S.samar.TOPENG.keys()[0]
	var pakai: Dictionary = S.samar.pakai(t)
	cek(pakai.ok, "topeng %s dipakai (%s)" % [t, pakai.why])
	S.perang.s.prajurit = 60
	for k in 6: S.murid.masukkan(S.murid.buat({"tahap": 40, "lahir": S.hari - 24 * 25}))
	S.faksi.s.f["willow"].prajurit = 5000
	S.perang._mulai(S.perang._kirim("w63", "willow", S.perang.daya_jaga("w63") + 1e6, 0))
	var medan: Node = get_first_node_in_group("medan_perang")
	cek(medan.fase == "siap" and S.samar.topeng().is_empty(), "pertempuran mulai dan topeng terbuka")
	pl().position = medan._titik(medan.tengah - medan.arah * 40.0)
	await bingkai(500)
	cek(medan.fase == "tempur", "barisan beradu")
	semua()
	await bingkai(120)
	GS.stage = GS.MAJOR.keys()[GS.MAJOR.size() - 1] - 1
	GS.xp = GS.xp_need()
	GS.add_item(GS.MAJOR[GS.stage + 1][0], 1)
	cek(GS.try_breakthrough(), "kesengsaraan turun di tengah pertempuran")
	await bingkai(60)
	W.miring = not W.miring
	main.ganti_gaya()
	await bingkai(30)
	medan = get_first_node_in_group("medan_perang")
	cek(GS.tribulation and not pl()._trib.is_empty() and medan.fase in ["siap", "tempur"], "keduanya berlanjut sesudah ganti gaya")
	cek(root.get_node("Sfx")._perang == "w63", "musik dan riuh perang ikut berlanjut")
	S.samar._tempur = false      # seperti sesudah memuat simpanan
	cek(not S.samar.pakai(t).ok, "tidak bisa menyamar di tengah pertempuran yang dimuat dari simpanan")
	semua()
	await bingkai(30)
	pl()._inv = 0.0
	pl()._lose(1e12, "phys")
	cek(not GS.tribulation, "tumbang menggagalkan kesengsaraan")
	await bingkai(420)
	cek(not pl().dead and pl()._trib.is_empty(), "bangkit tanpa sisa petir")
	main.pergi("w62")
	await bingkai(60)
	cek(not S.perang.jalan().any(func(p: Dictionary) -> bool: return p.tempur > 0), "pertempuran yang ditinggal diputuskan")
	cek(main.root.get_node("Entities/Enemies").auto and not get_first_node_in_group("ramai")._perang, "daerah baru berjalan biasa")
	cek(S.samar.pakai(t).ok, "topeng boleh dipakai lagi")
	S.samar.lepas(true)

func semua_mati() -> void:
	segar_qi()
	pl().agung("domain")
	cek(not pl().cooldowns.has("domain"), "yang tumbang tidak bisa melepas jurus")
func segar_qi() -> void: GS.qi = GS.max_qi(); pl().cooldowns.clear()
