extends Control
## Merakit modul. Modul yang belum ada dilewati supaya tiap bagian bisa diuji sendiri.
const LAYERS := [ # nama node, skrip, induk ("world" | "entities")
	["Terrain", "res://render/terrain.gd", "world"],
	["WaterView", "res://render/water_view.gd", "world"],
	["Objects", "res://render/objects.gd", "entities"],
	["Player", "res://actors/player.gd", "entities"],
	["Npcs", "res://actors/npcs.gd", "entities"],
	["Pendamping", "res://actors/pendamping.gd", "entities"],
	["Enemies", "res://actors/enemies.gd", "entities"],
	["Combat", "res://actors/combat.gd", "world"],
	["Fx", "res://render/fx.gd", "world"],
	["WeatherView", "res://render/weather_view.gd", "world"],
	["Lighting", "res://render/lighting.gd", "world"],
	["Vfx", "res://render/vfx/vfx.gd", "world"],
	["Sim", "res://world/sim.gd", "world"],
	["Weather", "res://world/weather.gd", "world"],
]
var container: SubViewportContainer
var view: SubViewport
var root: Node2D
var ui: Node

func _ready() -> void:
	set_anchors_preset(PRESET_FULL_RECT)
	container = SubViewportContainer.new()
	container.set_anchors_preset(PRESET_FULL_RECT)
	container.stretch = true
	container.stretch_shrink = 4   # dunia dirender 480x270, UI tetap 1920x1080
	container.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	container.mouse_filter = MOUSE_FILTER_PASS
	add_child(container)
	view = SubViewport.new()
	view.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	view.snap_2d_transforms_to_pixel = true
	container.add_child(view)
	ui = _mod("Ui", "res://ui/ui.gd", self)
	Bus.new_game.connect(func(r): start(r, false))
	Bus.continue_game.connect(func(): start("", true))
	Bus.pergi.connect(pergi)
	var args := OS.get_cmdline_user_args()
	if "--miring" in args or "--klasik" in args: World.miring = "--miring" in args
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
	GS.pos = root.get_node("Entities/Player").position
	GS.save_game()
	root.free()
	root = null
	_bangun()

func _bangun() -> void:
	get_tree().paused = false
	World.reset()
	World.peta = GS.peta
	Art.tema = GS.D.PETA[GS.peta].get("tema", GS.peta)
	var info: Dictionary = GS.D.PETA[GS.peta]
	var gen: String = info.gen if ResourceLoader.exists(info.gen) else "res://world/world_gen.gd"
	load(gen).new().generate(GS.world_seed + 7919 * GS.D.PETA.keys().find(GS.peta))
	GS.segarkan_peta()
	root = Node2D.new()
	root.name = "WorldRoot"
	root.process_mode = Node.PROCESS_MODE_PAUSABLE
	var ents := Node2D.new()
	ents.name = "Entities"
	ents.y_sort_enabled = true
	view.add_child(root)
	for l in LAYERS:
		if l[2] == "entities" and not ents.is_inside_tree(): root.add_child(ents)
		_mod(l[0], l[1], ents if l[2] == "entities" else root)
	# medan tetap digambar ulang saat dijeda: jendela bisa berubah ukuran di layar pengaturan
	for p in ["Terrain", "WaterView", "Lighting", "Entities/Objects"]: root.get_node(p).process_mode = Node.PROCESS_MODE_ALWAYS
	if World.miring: _miringkan(ents)
	_hangatkan()
	Bus.game_started.emit()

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
	for path: String in ["", "Fx:_glow:material", "Vfx:_smat"]:
		var n := Node2D.new()
		RenderingServer.canvas_item_set_custom_rect(n.get_canvas_item(), true, Rect2(0, 0, World.N * World.T, World.N * World.T))   # tidak tersaring di mana pun kamera
		n.process_mode = Node.PROCESS_MODE_ALWAYS
		if path != "":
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
			RenderingServer.frame_post_draw.connect(n.queue_free, CONNECT_ONE_SHOT))   # bertahan sampai benar-benar tergambar sekali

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
	var at := {"wolf": World.boss_wolf, "naga": World.boss_naga, "kristal": World.crystals[0], "perahu": World.gerbang}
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
