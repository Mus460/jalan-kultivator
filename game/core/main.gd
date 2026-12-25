extends Control
## Merakit modul. Modul yang belum ada dilewati supaya tiap bagian bisa diuji sendiri.
const LAYERS := [ # nama node, skrip, induk ("world" | "entities")
	["Terrain", "res://render/terrain.gd", "world"],
	["WaterView", "res://render/water_view.gd", "world"],
	["Tiga", "res://render/tiga/tiga.gd", "world"],
	["Objects", "res://render/objects.gd", "entities"],
	["Player", "res://actors/player.gd", "entities"],
	["Npcs", "res://actors/npcs.gd", "entities"],
	["Pendamping", "res://actors/pendamping.gd", "entities"],
	["Regu", "res://actors/regu.gd", "entities"],
	["Enemies", "res://actors/enemies.gd", "entities"],
	["Penjaga", "res://actors/penjaga.gd", "entities"],
	["Ramai", "res://actors/ramai.gd", "entities"],
	["Medan", "res://actors/medan_perang.gd", "entities"],
	["Combat", "res://actors/combat.gd", "world"],
	["Fx", "res://render/fx.gd", "world"],
	["WeatherView", "res://render/weather_view.gd", "world"],
	["StormWall", "res://render/badai.gd", "world"],
	["Lighting", "res://render/lighting.gd", "world"],
	["Vfx", "res://render/vfx/vfx.gd", "world"],
	["Sim", "res://world/sim.gd", "world"],
	["Weather", "res://world/weather.gd", "world"],
]
const Wil := preload("res://logic/sekte/data/wilayah.gd")
const Benua := preload("res://world/gen_benua.gd")
const Terrain := preload("res://render/terrain.gd")
const Tiga := preload("res://render/tiga/tiga.gd")
const Iso := preload("res://logic/iso.gd")
const SISI := {"barat": Vector2i.LEFT, "timur": Vector2i.RIGHT, "utara": Vector2i.UP, "selatan": Vector2i.DOWN}
const TEPI := 56.0            # px dari tepi peta: di sini pemain menyeberang ke daerah sebelah
const DATANG := 76.0          # dan muncul sejauh ini dari tepi seberangnya
const INTIP := 46 * 16.0      # daerah sebelah mulai dibuat di belakang layar

var _calon := ""              # daerah yang sedang atau sudah dibuat di belakang layar
var _dunia: Node              # isinya: salinan world.gd di luar pohon
var _tugas := -1
var container: SubViewportContainer
var view: SubViewport
var root: Node2D
var ui: Node
var jalan: Node               # logic/perjalanan.gd

func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	container = SubViewportContainer.new()
	container.set_anchors_preset(PRESET_FULL_RECT)
	container.stretch = true
	container.stretch_shrink = World.LAYAR   # dunia dirender 480x270, UI tetap 1920x1080
	container.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	container.mouse_filter = MOUSE_FILTER_PASS
	add_child(container)
	view = SubViewport.new()
	view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	view.snap_2d_transforms_to_pixel = true
	container.add_child(view)
	jalan = _mod("Jalan", "res://logic/perjalanan.gd", self)
	ui = _mod("Ui", "res://ui/ui.gd", self)
	Bus.new_game.connect(func(r): start(r, false))
	Bus.continue_game.connect(func(): start("", true))
	Bus.pergi.connect(_berlayar)
	var args := OS.get_cmdline_user_args()
	if "--miring" in args or "--klasik" in args or "--tiga" in args:
		World.mau_tiga = "--tiga" in args
		World.miring = not "--klasik" in args
	container.resized.connect(_ketajaman)
	if "--auto" in args:
		Bus.game_started.connect(_debug.bind(args), CONNECT_ONE_SHOT)
		start.call_deferred(_arg(args, "root", "api"), false)
	for a in args:
		if a.begins_with("--shot="): _shot(a.substr(7))
		if a.begins_with("--quit="): get_tree().create_timer(float(a.substr(7))).timeout.connect(get_tree().quit)

func start(element: String, resume: bool) -> void:
	if root: root.free()
	root = null
	if resume: GS.load_game()
	else: GS.new_game(element, int(_arg(OS.get_cmdline_user_args(), "seed", str(randi() % 1000000))))
	if not resume and _arg(OS.get_cmdline_user_args(), "peta") != "": GS.peta = _arg(OS.get_cmdline_user_args(), "peta")
	_bangun()

## Perahu Awan bersandar di pulau lama yang sudah terbuka dan Nine Veins Port; sesudah Cloud Dock berdiri juga di rumah, daerah sendiri, dan daerah yang pernah didatangi.
func boleh_berlabuh(id: String) -> bool:
	if not Wil.ada(id) or id == Wil.PELABUHAN: return GS.peta_terbuka(id)
	return Sekte.bangunan.lv("dermaga") > 0 and (id == Wil.RUMAH or Sekte.wilayah.pemilik(id) == "kita" or jalan.pernah(id))
func _berlayar(id: String) -> void:
	if Wil.ada(id) and not boleh_berlabuh(id): id = Wil.PELABUHAN
	jalan.bayar(World.peta, id)
	pergi(id)

## Pulang ke sekte: gratis, sekali sehari.
func pulang() -> void:
	GS.counts["hari_pulang"] = World.day
	pergi(Wil.RUMAH)

func _process(_dt: float) -> void:
	if root == null or get_tree().paused or not Wil.ada(World.peta): return
	var pl := get_tree().get_first_node_in_group("player") as Node2D
	if pl == null: return
	var p := pl.position
	var jauh := World.N * World.T
	var dekat := INTIP
	var sisi := ""
	for s: String in SISI:
		var d: float = {"barat": p.x, "timur": jauh - p.x, "utara": p.y, "selatan": jauh - p.y}[s]
		if d < dekat and Wil.di(Wil.sel(World.peta) + SISI[s]) != "": dekat = d; sisi = s
	if sisi == "": return
	var id := Wil.di(Wil.sel(World.peta) + SISI[sisi])
	_siapkan(id)
	if dekat < TEPI and pl.vel.dot(Vector2(SISI[sisi])) > 5.0 and not pl.dead and not GS.tribulation: _seberang(id, sisi, pl)

## Buat medan daerah sebelah di thread lain; paling banyak satu sekaligus.
func _siapkan(id: String) -> void:
	if id == _calon or _tugas >= 0 and not WorkerThreadPool.is_task_completed(_tugas): return
	_buang_calon()
	_calon = id
	_dunia = World.get_script().new()
	_dunia.reset()
	_dunia.peta = id
	var g := Benua.new()
	var w := _dunia
	var benih: int = GS.world_seed
	g.W = w
	_tugas = WorkerThreadPool.add_task(func() -> void:      # lambda, bukan g.generate.bind: Callable biasa tidak menahan g tetap hidup
		g.generate(benih)
		w.tebing = Terrain.panggang(w), false, "daerah sebelah")

func _buang_calon() -> void:
	if _tugas >= 0: WorkerThreadPool.wait_for_task_completion(_tugas)
	_tugas = -1
	if _dunia: _dunia.free()
	_dunia = null
	_calon = ""

func _exit_tree() -> void:
	_buang_calon()
	load("res://actors/enemies.gd")._skrip.clear()      # rujukan statis yang tersisa saat keluar mencetak galat

## Menyeberang batas: gambar lama ditahan sebentar lalu memudar, sementara dunia diganti di baliknya.
func _seberang(id: String, sisi: String, pl: Node2D) -> void:
	var lama := TextureRect.new()
	lama.texture = ImageTexture.create_from_image(view.get_texture().get_image()) if DisplayServer.get_name() != "headless" else null
	lama.set_anchors_preset(PRESET_FULL_RECT)
	lama.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	lama.stretch_mode = TextureRect.STRETCH_SCALE
	lama.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(lama)
	move_child(lama, container.get_index() + 1)
	var bawa := _bekal(pl)
	var ujung := World.N * World.T
	var p := pl.position
	match sisi:
		"barat": p.x = ujung - DATANG
		"timur": p.x = DATANG
		"utara": p.y = ujung - DATANG
		"selatan": p.y = DATANG
	var kering: bool = World.depth_at(pl.position) <= World.SHALLOW
	World.sambung = true
	root.free()
	root = null
	GS.peta = id
	_bangun(p, kering)
	World.sambung = false
	pl = get_tree().get_first_node_in_group("player")
	for k: String in bawa: pl.set(k, bawa[k])
	GS.save_nanti()
	var t := create_tween()
	t.tween_property(lama, "modulate:a", 0.0, 0.35)
	t.tween_callback(lama.queue_free)

## Keadaan pemain yang diteruskan ke dunia baru; tanpa jeda jurus, melangkahi batas mengisi ulang jurus agung.
func _bekal(pl: Node2D) -> Dictionary:
	var b := {}
	for k: String in ["vel", "facing", "flying", "z", "cooldowns", "_lari"]: b[k] = pl.get(k)
	return b

## Pindah peta: simpan, bongkar dunia lama, bangun yang baru.
func pergi(id: String) -> void:
	if not GS.D.PETA.has(id): return
	if root: root.free()
	root = null
	GS.peta = id
	GS.pos = Vector2.ZERO
	_bangun()
	GS.save_game()

## Dunia digambar ulang dengan sudut pandang lain, di tempat yang sama.
func ganti_gaya() -> void:
	var pl: Node2D = root.get_node("Entities/Player")
	var bawa := _bekal(pl)
	if GS.tribulation:      # tandanya ikut terhapus bersama dunia lama, jadi sambaran yang sedang turun diulang
		bawa["_trib"] = pl._trib.merged({"n": maxi(0, pl._trib.n - 1), "t": 2.4, "lock": 0.0, "cued": false, "marks": []}, true)
	bawa["position"] = pl.position      # juga di atas pohon bila sedang terbang
	GS.pos = pl.position
	GS.save_game()
	World.sambung = true
	root.free()
	root = null
	_bangun()
	World.sambung = false
	pl = get_tree().get_first_node_in_group("player")
	for k: String in bawa: pl.set(k, bawa[k])
	pl._reset_view()

## datang = titik yang dituju di peta baru (INF: spawn atau simpanan).
func _bangun(datang := Vector2.INF, kering := true) -> void:
	get_tree().paused = false
	World.reset()
	World.peta = GS.peta
	World.tiga = World.mau_tiga and GS.peta in Tiga.CONTOH
	_ketajaman()
	Art.tema = GS.D.PETA[GS.peta].get("tema", GS.peta)
	var info: Dictionary = GS.D.PETA[GS.peta]
	var gen: String = info.gen if ResourceLoader.exists(info.gen) else "res://world/world_gen.gd"
	if Wil.ada(GS.peta):      # semua daerah benua memakai benih yang sama supaya batasnya cocok
		if _calon == GS.peta:
			WorkerThreadPool.wait_for_task_completion(_tugas)
			_tugas = -1
			World.terima(_dunia)
			Benua.selesai()
		else: Benua.new().generate(GS.world_seed)
		if datang == Vector2.INF and GS.pos == Vector2.ZERO:      # turun dari perahu; bila bosnya bersarang di alun-alun, turun di luar jangkauannya
			if World.gerbang != Vector2.ZERO: datang = World.gerbang
			elif World.bos.values().any(func(b: Vector2) -> bool: return b.distance_to(World.spawn) < 260.0): datang = World.luar_arena()
		GS.counts["kunjung_" + GS.peta] = 1
		_ukuran(info)
	else: load(gen).new().generate(GS.world_seed + 7919 * GS.D.PETA.keys().find(GS.peta))
	_buang_calon()
	if datang != Vector2.INF: GS.pos = World.lapang(datang, kering)
	World.pasang_rintis()
	GS.segarkan_peta()
	root = Node2D.new()
	root.name = "WorldRoot"
	root.process_mode = Node.PROCESS_MODE_PAUSABLE
	var ents := Node2D.new()
	ents.name = "Entities"
	ents.y_sort_enabled = true
	view.add_child(root)
	for l in LAYERS:
		if l[0] == "Tiga" and not World.tiga: continue
		if l[2] == "entities" and not ents.is_inside_tree(): root.add_child(ents)
		_mod(l[0], l[1], ents if l[2] == "entities" else root)
	# medan tetap digambar ulang saat dijeda: jendela bisa berubah ukuran di layar pengaturan
	for p in ["Terrain", "WaterView", "Lighting", "Entities/Objects"]: root.get_node(p).process_mode = Node.PROCESS_MODE_ALWAYS
	if World.miring: _miringkan(ents)
	_hangatkan()
	Bus.game_started.emit()

## Gaya 3D digambar setajam layar; koordinat dunianya tetap 480x270.
func _ketajaman() -> void:
	container.stretch_shrink = 1 if World.tiga else World.LAYAR
	view.snap_2d_transforms_to_pixel = not World.tiga
	view.size_2d_override = Vector2i(container.size / World.LAYAR) if World.tiga else Vector2i.ZERO
	view.size_2d_override_stretch = World.tiga

## Ukuran gambar dan titik lampu bangunan yang dipakai daerah ini saja, supaya atlasnya muat.
func _ukuran(info: Dictionary) -> void:
	info.merge(Benua.TAMPIL.get(info.tema, {}))
	info["gambar"] = {}
	info["cahaya"] = {}
	for b: Dictionary in World.buildings:
		if info.gambar.has(b.art): continue
		var ada: Array = GS.D.PETA.values().filter(func(p: Dictionary) -> bool: return not p.get("benua", false) and p.get("gambar", {}).has(b.art))
		info.gambar[b.art] = ada[0].gambar[b.art] if ada else Iso.DEPAN[b.art][0] if Iso.DEPAN.has(b.art) else Vector2i(Art.tex(b.art, Vector2i(80, 72)).get_size())
		if ada and ada[0].get("cahaya", {}).has(b.art): info.cahaya[b.art] = ada[0].cahaya[b.art]
		elif Iso.DEPAN.has(b.art): info.cahaya[b.art] = Iso.DEPAN[b.art][1]

## Urutan depan-belakang ikut proyeksi: di server gambar, Entities dititipkan ke induk pengurut yang basisnya saling meniadakan.
func _miringkan(ents: Node2D) -> void:
	var urut := Node2D.new()
	urut.name = "Urut"
	urut.y_sort_enabled = true
	urut.transform = World.MIRING.affine_inverse()
	root.add_child(urut)
	root.move_child(urut, ents.get_index())
	RenderingServer.canvas_item_set_parent(ents.get_canvas_item(), urut.get_canvas_item())
	RenderingServer.canvas_item_set_transform(ents.get_canvas_item(), World.MIRING)

## Gambar tak kasatmata dari tiap jenis bentuk dan bahan yang baru muncul saat bertarung, supaya pipeline GPU
## disusun di balik layar muat. Tanpa ini pukulan pertama tersendat sampai 99 ms di Intel UHD.
func _hangatkan() -> void:
	for path: String in ["", "Fx:_glow:material", "Vfx:_smat", "aura"]:
		var n := Node2D.new()
		RenderingServer.canvas_item_set_custom_rect(n.get_canvas_item(), true, Rect2(0, 0, World.N * World.T, World.N * World.T))   # tidak tersaring di mana pun kamera
		n.process_mode = Node.PROCESS_MODE_ALWAYS
		if path == "aura":      # menyala pertama kali saat pemain naik ke Foundation
			n.material = ShaderMaterial.new()
			n.material.shader = load("res://render/aura.gdshader")
		elif path != "":
			var at := root.get_node_or_null(path.get_slice(":", 0))
			if at: n.material = at.get_indexed(path.substr(path.find(":") + 1))
		root.add_child(n)
		n.draw.connect(func() -> void:
			var c := Color(1, 1, 1, 0)
			var p := PackedVector2Array([Vector2.ZERO, Vector2(2, 0), Vector2(2, 2), Vector2(0, 2)])
			n.draw_rect(Rect2(0, 0, 2, 2), c)
			n.draw_line(p[0], p[2], c, 1.0)
			n.draw_line(p[0], p[2], c)
			n.draw_polyline(p, c, 1.0)
			n.draw_multiline(p, c)
			n.draw_colored_polygon(p, c)
			n.draw_circle(p[2], 2.0, c)
			if not RenderingServer.frame_post_draw.is_connected(n.queue_free): RenderingServer.frame_post_draw.connect(n.queue_free, CONNECT_ONE_SHOT))   # bertahan sampai benar-benar tergambar sekali

func _mod(n: String, path: String, parent: Node) -> Node:
	if not ResourceLoader.exists(path):
		push_warning("modul belum ada: " + path)
		return null
	var s: Node = load(path).new()
	s.name = n
	parent.add_child(s)
	return s

func _arg(args: PackedStringArray, k: String, def := "") -> String:
	for a in args:
		if a.begins_with("--%s=" % k): return a.substr(k.length() + 3)
	return def

## Pilihan uji, hanya bersama --auto: --peta=lentera --misi=karam (mulai dari misi itu) --tp=<id bos atau tempat> ; --root=es --seed=7 --tp=x,y (tile) atau --tp=wolf|naga|kristal --tod=0..1 --weather=badai --stage=12 --panel=bag
func _debug(args: PackedStringArray) -> void:
	var pl := get_tree().get_first_node_in_group("player") as Node2D
	var tp := _arg(args, "tp")
	var at := {"wolf": World.boss_wolf, "naga": World.boss_naga, "kristal": World.crystals[0] if World.crystals else World.spawn, "perahu": World.gerbang}
	at.merge(World.bos)
	at.merge(World.tempat)
	if _arg(args, "misi") != "":
		GS.quest = maxi(0, GS.D.misi(_arg(args, "misi")))
		GS.segarkan_peta()
	if at.has(tp): pl.position = at[tp]
	elif tp != "": pl.position = World.center(Vector2i(int(tp.get_slice(",", 0)), int(tp.get_slice(",", 1))))
	if _arg(args, "tod") != "": World.tod = float(_arg(args, "tod"))
	if _arg(args, "weather") != "": get_tree().call_group("weather", "force", _arg(args, "weather"), 600.0)
	if _arg(args, "stage") != "":
		GS.stage = clampi(int(_arg(args, "stage")), 0, GS.MAX_STAGE)
		GS.hp = GS.max_hp()
		GS.qi = GS.max_qi()
	if _arg(args, "panel") != "": ui.open.call_deferred(_arg(args, "panel"))

## --shot=detik:berkas.png  (boleh berulang)
func _shot(spec: String) -> void:
	var p := spec.split(":", true, 1)
	await get_tree().create_timer(float(p[0])).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(p[1])
	print("shot ", p[1], " fps=", Engine.get_frames_per_second())
