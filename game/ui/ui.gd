extends CanvasLayer
## Pusat antarmuka: HUD, panel, layar penuh, tombol, pengaturan. Satu panel terbuka pada satu waktu; panel terbuka = permainan dijeda.
const K := preload("res://ui/kit.gd")
const D := preload("res://logic/data.gd")
const Hud := preload("res://ui/hud.gd")
const Panels := preload("res://ui/panels.gd")
const Screens := preload("res://ui/screens.gd")
const MapView := preload("res://ui/map_view.gd")
const Adegan := preload("res://ui/adegan.gd")
const PANEL_KINDS := ["bag", "map", "craft", "shop", "learn", "talk", "layar", "jurnal", "hadiah"]
const SCREEN_KINDS := ["title", "roots", "settings", "menu", "loading", "dead", "ascend", "ending", "bab"]
var cfg_path := "user://settings.cfg"
const UI_KEYS := {"ui_up": KEY_W, "ui_down": KEY_S, "ui_left": KEY_A, "ui_right": KEY_D, "ui_accept": KEY_E}

var root: Control
var hud: Control
var panel: Control
var kind := ""          # panel yang sedang terbuka, "" = tidak ada
var back := ""          # panel tujuan saat Esc, "" = tutup
var playing := false
var cfg := {"master": 0.8, "music": 0.7, "sfx": 0.9, "full": false, "quality": 1, "gaya": 1, "kurangi": false, "petunjuk": true}
var pembuka := true     # layar judul bab; uji otomatis lain tidak boleh terjeda olehnya
var _spanduk := false   # nama peta belum disebut sejak tiba
var _resume := 0        # nomor permintaan lanjut, supaya jeda ulang membatalkannya

func _ready() -> void:
	layer = 50
	pembuka = not ("--auto" in OS.get_cmdline_user_args() or get_tree().get_script() != null)
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a in UI_KEYS:
		var ev := InputEventKey.new()
		ev.physical_keycode = UI_KEYS[a]
		if not InputMap.action_has_event(a, ev): InputMap.action_add_event(a, ev)
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = K.theme()
	add_child(root)
	hud = Hud.new()
	hud.ui = self
	root.add_child(hud)
	_load_cfg()
	get_window().size_changed.connect(_dibesarkan)
	Bus.game_started.connect(_on_started)
	Bus.talk.connect(_on_talk)
	Bus.ui_open.connect(func(p: String):
		if not playing: return
		if p == "layar" and not GS.peta_terbuka("lentera"):
			Sfx.play("denied")
			Bus.toast.emit("Perahu Boss Qian masih rusak")
		else: open(p))
	Bus.adegan.connect(func(id: String, lines: Array): if playing: open("talk", {"id": id, "lines": lines}))
	Bus.player_died.connect(_on_died)
	Bus.player_respawned.connect(func(): if kind == "dead": close())
	Bus.stage_up.connect(_on_stage)
	Bus.tile_changed.connect(MapView.patch)
	open("title")

func _exit_tree() -> void:
	Bus.tile_changed.disconnect(MapView.patch)   # fungsi statis: tidak lepas sendiri

# ---------- buka & tutup ----------
## Layar babak dua: ui/sekte/<nama>.gd, turunan panels.gd dengan fungsi _<nama>().
func _sekte(k: String) -> bool: return ResourceLoader.exists("res://ui/sekte/%s.gd" % k)

func open(k: String, arg: Variant = null, back_to := "") -> void:
	if not (k in PANEL_KINDS or k in SCREEN_KINDS or _sekte(k)):
		push_warning("panel tidak dikenal: " + k)
		return
	_drop()
	kind = k
	back = back_to
	_resume += 1
	get_tree().paused = playing and k != "dead"   # pemain perlu waktu berjalan untuk bangkit
	panel = (Adegan if k == "talk" else load("res://ui/sekte/%s.gd" % k) if _sekte(k) else Panels if k in PANEL_KINDS else Screens).new()
	panel.ui = self
	panel.kind = k
	panel.arg = arg
	root.add_child(panel)
	hud.for_panel(k)
	if _sekte(k): Sfx.play("panel_sekte")
	elif k in PANEL_KINDS and k != "talk": Sfx.play("page")

func close() -> void:
	if back != "": open(back); return
	if kind == "roots": open("title"); return
	if kind in ["title", "loading", "dead"] and not (kind == "dead" and GS.hp > 0.0): return
	var was := kind
	if was != "dead": Sfx.play("ui_close")
	_drop()
	if was == "talk" and GS.bendera.has("tamat") and not GS.bendera.has("tamat_dilihat"):
		GS.bendera["tamat_dilihat"] = true
		GS.save_game()
		open("ending")
		Sfx.stinger("ending")
		return
	if _sambut(): return
	# Lanjut sesaat kemudian: tombol yang menutup panel tidak boleh terbaca juga sebagai aksi di dunia.
	_resume += 1
	var id := _resume
	await get_tree().create_timer(0.06, true).timeout
	if id == _resume: get_tree().paused = false

## Judul bab sekali saat bab baru dimulai, lalu nama peta sesudah tiba. true = layar judul terbuka.
func _sambut() -> bool:
	if kind != "" or not playing or GS.tunda != "": return false
	var q: Dictionary = D.QUESTS[GS.quest] if GS.quest < D.QUESTS.size() else {}
	if pembuka and not q.is_empty() and not GS.bendera.has("bab_%d" % q.bab):
		GS.bendera["bab_%d" % q.bab] = true
		if q.id == D.BAB[q.bab - 1].QUESTS[0].id:      # simpanan lama di tengah bab: cukup ditandai
			open("bab", q.bab)
			return true
	if _spanduk and not (q.get("type", "") == "go" and GS.quest_ready()):      # adegan kedatangan sebentar lagi: tunggu
		_spanduk = false
		hud.banner(D.PETA[World.peta].nama, D.PETA[World.peta].judul)
	return false

func _drop() -> void:
	if panel: panel.queue_free(); root.remove_child(panel)
	panel = null
	kind = ""
	back = ""
	hud.for_panel("")

func _input(e: InputEvent) -> void:
	if e.is_echo() or not e.is_pressed(): return
	if e is InputEventKey and (e.keycode == KEY_F11 or e.alt_pressed and e.keycode == KEY_ENTER):
		get_viewport().set_input_as_handled()
		_penuh(not cfg.full)
		return
	if kind == "talk" and (e.is_action("ui_accept") or e.is_action("interact") or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT):
		if panel.advance(): get_viewport().set_input_as_handled()
		return
	var done := true
	if e.is_action("menu"):
		if kind == "talk" and panel.lewati(): pass
		elif kind != "": close()
		elif playing: open("menu")
	elif not playing: done = false
	elif e.is_action("bag") or e.is_action("map"):
		var k := "bag" if e.is_action("bag") else "map"
		if kind == k: close()
		elif kind == "": open(k)
	elif kind in ["", "jurnal"] and e is InputEventKey and e.physical_keycode == KEY_L:
		if kind == "": open("jurnal")
		else: close()
	elif kind == "" and e is InputEventKey and e.physical_keycode == KEY_R: quick_pill("p_qi")
	else: done = false
	if done: get_viewport().set_input_as_handled()

# ---------- alur permainan ----------
func begin(element: String) -> void:
	open("loading", "Menggambar pulau baru")
	await _frames()
	Bus.new_game.emit(element)

func continue_game() -> void:
	open("loading", "Kembali ke pulau")
	await _frames()
	Bus.continue_game.emit()

func berlayar(id: String) -> void:
	open("loading", "Berlayar ke " + D.PETA[id].nama)
	Sfx.play("perahu_naik")
	GS.save_game()
	await _frames()
	Bus.pergi.emit(id)

func _frames() -> void: for i in 3: await get_tree().process_frame

func _on_started() -> void:
	_drop()
	_resume += 1
	playing = true
	MapView.rebuild()
	hud.for_panel("")
	get_tree().paused = false
	if GS.tunda != "":      # permainan ditutup di tengah adegan: putar lagi
		var q: Dictionary = D.QUESTS[D.misi(GS.tunda)]
		open("talk", {"id": q.npc, "lines": q.done})
	_spanduk = true
	_sambut()

func _on_talk(id: String) -> void:
	if not playing or kind != "": return
	open("talk", {"id": id, "lines": GS.dialog(id)})

func _on_died() -> void:
	open("dead", "Belum waktunya kamu mati. %s, tapi kultivasimu berkurang sedikit." % D.PETA[World.peta].bangun)

func _on_stage(stage: int, major: bool) -> void:
	if major: get_tree().create_timer(1.8, false, false, true).timeout.connect(_layar_naik)
	else: hud.banner(GS.stage_name(), "Darah %s, serangan %s" % [K.num(GS.max_hp()), K.num(GS.atk())])

func _layar_naik() -> void:
	if kind == "" and playing: open("ascend", GS.realm())

func do_breakthrough() -> void: GS.try_breakthrough()
func quick_pill(id: String) -> void: GS.use_pill(id)

func to_title() -> void:
	GS.save_game()
	GS.playing = false
	get_tree().paused = false
	get_tree().reload_current_scene()

func save_quit() -> void:
	GS.save_game()
	get_tree().quit()

# ---------- pengaturan ----------
func _penuh(ya: bool) -> void:
	set_cfg("full", ya)
	if kind == "settings": open("settings", null, back)      # tombol pilihannya ikut berubah

## Tombol kotak di bilah judul berarti layar penuh juga; tanpa ini taskbar dan judul tetap terlihat.
func _dibesarkan() -> void:
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_MAXIMIZED: _penuh.call_deferred(true)

func set_cfg(k: String, v: Variant) -> void:
	cfg[k] = v
	var f := ConfigFile.new()
	for x in cfg: f.set_value("ui", x, cfg[x])
	f.save(cfg_path)
	_apply(k)
	if k == "gaya" and playing: get_parent().ganti_gaya()

func _load_cfg() -> void:
	var f := ConfigFile.new()
	if f.load(cfg_path) == OK:
		for k in cfg:
			var v: Variant = f.get_value("ui", k, cfg[k])
			if typeof(v) == typeof(cfg[k]): cfg[k] = v
	for k in cfg: _apply(k)

func _apply(k: String) -> void:
	match k:
		"master", "music", "sfx":
			var bus := AudioServer.get_bus_index({"master": "Master", "music": "Music", "sfx": "Sfx"}[k])
			if bus >= 0:
				AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(cfg[k], 0.0001)))
				AudioServer.set_bus_mute(bus, cfg[k] <= 0.0)
		"full":
			if DisplayServer.get_name() == "headless": return
			var now := DisplayServer.window_get_mode()
			if cfg.full:
				if now == DisplayServer.WINDOW_MODE_MAXIMIZED: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)      # supaya kembalinya ke jendela biasa
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			elif now == DisplayServer.WINDOW_MODE_FULLSCREEN: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		"gaya": World.miring = cfg.gaya == 1      # dibaca saat dunia dibangun
		"kurangi": Engine.set_meta("kurangi_efek", cfg.kurangi)   # dibaca render/vfx/vfx.gd
		"quality":
			Engine.max_fps = [30, 60, maxi(60, ceili(DisplayServer.screen_get_refresh_rate()))][clampi(cfg.quality, 0, 2)]
			Engine.set_meta("quality", cfg.quality)   # 0 hemat .. 2 tinggi, boleh dibaca modul render
