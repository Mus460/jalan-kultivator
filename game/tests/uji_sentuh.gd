extends SceneTree
## Kendali sentuh: tongkat, serang, jurus digeser, ketuk dan gulung panel, tombol kembali Android.
## ./run.sh headless -s res://tests/uji_sentuh.gd -- --sentuh
var gagal := 0
var ui: Node
func ok(c: bool, t: String) -> void:
	print("ok   " if c else "GAGAL ", t)
	if not c: gagal += 1
func tunggu(s: float) -> void: await create_timer(s, true).timeout
func jari(i: int, p: Vector2, turun: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = i; e.pressed = turun; e.position = root.get_final_transform() * p
	Input.parse_input_event(e)
	await process_frame; await process_frame
func geser(i: int, p: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = i; e.position = root.get_final_transform() * p
	Input.parse_input_event(e)
	await process_frame; await process_frame
func ketuk(p: Vector2) -> void: await jari(0, p, true); await jari(0, p, false)
func tombol(t: String) -> Vector2:
	for b: Button in ui.root.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and b.text == t: return b.get_global_rect().get_center()
	ok(false, "tombol %s ada" % t)
	return Vector2.ZERO

func _initialize() -> void:
	var GS: Node = root.get_node("GS")
	GS.save_path = "user://uji_sentuh.json"
	root.size = Vector2i(2400, 1080)
	change_scene_to_file("res://core/main.tscn")
	await tunggu(0.3)
	ui = current_scene.ui
	ui.cfg_path = "user://uji_sentuh.cfg"
	ui.cfg.jeda = false
	current_scene.start("api", false)
	await tunggu(1.0)
	var s: Control = ui.root.get_children().filter(func(c: Node) -> bool: return c.get("tombol") is Array)[0]
	var pl: Node2D = get_first_node_in_group("player")
	var pusat := func(a: String) -> Vector2: return s._pusat(s.tombol.filter(func(t: Dictionary) -> bool: return t.aksi == a)[0])
	ok(s.visible, "tombol sentuh tampil")
	# musuh tiruan jadi sasaran bidikan otomatis
	pl.get_node("../Enemies").auto = false
	for e in get_nodes_in_group("enemies"): e.free()
	# tongkat dan serangan bersamaan
	var dari := pl.position
	await jari(0, Vector2(300, 800), true)
	await geser(0, Vector2(300, 950))
	await tunggu(0.5)
	ok(root.get_node("World").layar(pl.position - dari).normalized().dot(Vector2.DOWN) > 0.8, "tongkat ke bawah = turun di layar (%s)" % (pl.position - dari))
	await jari(1, pusat.call("attack"), true)
	ok(pl._atk_t > 0.0 and pl._hold_attack, "jari kedua menebas sambil berjalan")
	await jari(1, pusat.call("attack"), false)
	ok(not pl._hold_attack, "tebasan berhenti")
	await jari(0, Vector2(300, 950), false)
	ok(Input.get_vector("left", "right", "up", "down") == Vector2.ZERO, "tongkat dilepas = diam")
	# jurus: digeser ke kanan
	GS.qi = GS.max_qi()
	await tunggu(0.4)
	await jari(0, pusat.call("skill1"), true)
	ok(not pl.cooldowns.has("api"), "jurus belum keluar sebelum jari diangkat")
	await geser(0, pusat.call("skill1") + Vector2(100, 0))
	await jari(0, pusat.call("skill1") + Vector2(100, 0), false)
	ok(pl.cooldowns.has("api") and root.get_node("World").layar(pl.facing).normalized().dot(Vector2.RIGHT) > 0.95, "jurus keluar ke arah geseran (%s)" % pl.facing)
	ok(pl.aim_override == Vector2.INF, "bidikan dilepas lagi")
	await ketuk(pusat.call("meditate"))
	ok(pl.meditating, "ketuk Semedi = duduk")
	await ketuk(pusat.call("dash"))
	ok(pl.cooldowns.has("dash") and not pl.meditating, "Hindar")
	# senjata siaga dan Dao Tree
	for i in s.tombol.size(): for j in i:
		var jarak: float = s._pusat(s.tombol[i]).distance_to(s._pusat(s.tombol[j]))
		if jarak < (s.tombol[i].r + s.tombol[j].r) * s.k: ok(false, "tombol %s menimpa %s" % [s.tombol[i].aksi, s.tombol[j].aksi])
	var misi: int = GS.quest
	GS.quest = GS.D.misi("salju"); GS.stage = 20
	GS.alat.senjata = "gol1"; GS.alat.siaga = "bus1"
	await ketuk(pusat.call("ganti"))
	ok(GS.jenis_senjata() == "busur" and GS.alat.siaga == "gol1", "ketuk Ganti menukar senjata")
	GS.petak[4] = ""
	await tunggu(0.3)
	ok(not s._ada(s.tombol.filter(func(t: Dictionary) -> bool: return t.aksi == "skill5")[0]), "petak kosong tidak punya tombol")
	GS.petak[4] = "tanah"
	pl._calm = 9.0
	await tunggu(0.3)
	await ketuk(ui.hud.dao_btn.get_global_rect().get_center())
	ok(ui.kind == "pohon", "ketuk penanda Dao Point membuka Dao Tree")
	ui.close()
	await tunggu(0.3)
	GS.quest = misi; GS.stage = 0; GS.alat.senjata = ""; GS.alat.siaga = ""
	# panel
	for i in 30: GS.inv[GS.D.ITEMS.keys()[i]] = 1
	await ketuk(tombol("Tas"))
	ok(ui.kind == "bag" and not s.visible, "Tas terbuka, tombol sentuh hilang")
	ok(ui.panel.scale.x > 1.05, "panel dibesarkan (%.2f)" % ui.panel.scale.x)
	await tunggu(0.2)
	var g: ScrollContainer = ui.panel.scroll
	var c := g.get_global_rect().get_center()
	var pilih: int = ui.panel.sel
	await jari(0, c, true)
	for i in 8: await geser(0, c - Vector2(0, 30.0 * (i + 1)))
	await jari(0, c - Vector2(0, 240), false)
	ok(g.scroll_vertical > 120, "daftar bergulung mengikuti jari (%d)" % g.scroll_vertical)
	await tunggu(0.1)
	await ketuk(g.get_global_rect().get_center())
	ok(ui.kind == "bag" and ui.panel.sel != pilih, "ketuk memilih baris")
	root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await tunggu(0.2)
	ok(ui.kind == "" and s.visible, "tombol kembali menutup panel")
	root.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await tunggu(0.1)
	ok(ui.kind == "menu", "tombol kembali membuka jeda")
	await ketuk(tombol("Lanjutkan"))
	await tunggu(0.2)
	ok(ui.kind == "", "Lanjutkan")
	DirAccess.remove_absolute("user://uji_sentuh.json")
	root.propagate_notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	ok(FileAccess.file_exists(GS.jalur()), "pindah aplikasi = tersimpan")
	for t: String in ["Tekan [interact]", "[up] [left] [down] [right]", "Klik kiri / [attack]"]:
		var h: String = root.get_node("Bus").isi_tombol(t)
		ok(not "[" in h and not "lik" in h, "naskah sentuh: " + h)
	# menaruh bangunan: ketuk memindahkan bayangan, geser menggulir, dan tidak ada yang tertaruh tanpa tombolnya
	var S: Node = root.get_node("Sekte")
	GS.stage = 32
	current_scene.pergi("w63")
	await tunggu(1.0)
	S.berdiri = true
	S.bangunan.pasang()
	ui.open("bangun")
	await tunggu(0.2)
	ui.panel._mulai("asrama", -1)
	await tunggu(0.3)
	var ada: int = S.bangunan.daftar().size()
	var tata: Node = ui.panel.tata
	var petak: Vector2i = tata.petak
	var satu := Vector2(900, 700)
	await ketuk(satu)
	await tunggu(0.2)
	var baru: Vector2i = tata.petak
	ok(baru != petak, "ketuk memindahkan bayangan %s -> %s" % [petak, baru])
	var W: Node = root.get_node("World")
	var layar: Vector2 = ui.hud.world_to_ui(W.center(baru)) + ui.hud.global_position
	ok(layar.distance_to(satu) < 330.0, "bayangan jatuh di bawah jari (%s)" % layar)
	var kam: Vector2 = ui.hud.world_to_ui(W.center(baru))
	await jari(0, Vector2(1200, 700), true)
	for i in 5: await geser(0, Vector2(1200 - 40 * (i + 1), 700))
	await jari(0, Vector2(1000, 700), false)
	await tunggu(0.4)
	ok(ui.hud.world_to_ui(W.center(baru)).x < kam.x - 60.0, "geser menggulir pandangan (%.0f)" % (ui.hud.world_to_ui(W.center(baru)).x - kam.x))
	ok(S.bangunan.daftar().size() == ada and ui.panel.tata != null, "tidak ada yang tertaruh sendiri")
	await ketuk(tombol("Kembali"))
	ok(ui.panel.tata == null, "Kembali")
	print("GAGAL: %d" % gagal if gagal else "LULUS")
	quit(1 if gagal else 0)
