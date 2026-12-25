extends CanvasLayer
## Pusat antarmuka: HUD, panel, layar penuh, tombol, pengaturan. Satu panel terbuka pada satu waktu; panel terbuka = permainan dijeda.
const K := preload("res://ui/kit.gd")
const D := preload("res://logic/data.gd")
const Hud := preload("res://ui/hud.gd")
const Panels := preload("res://ui/panels.gd")
const Screens := preload("res://ui/screens.gd")
const MapView := preload("res://ui/map_view.gd")
const Adegan := preload("res://ui/adegan.gd")
const PANEL_KINDS := ["bag", "map", "craft", "shop", "learn", "talk", "layar", "jurnal", "hadiah", "bangunan", "semedi", "pohon"]
const SCREEN_KINDS := ["title", "roots", "settings", "menu", "loading", "dead", "ascend", "ending", "bab", "tombol", "bantuan", "sejauh"]
var cfg_path := "user://settings.cfg"
## Gedung sekte -> layar. Lebih dari satu kegunaan: [[tulisan, layar], ...] ditawarkan lewat panel "bangunan". Yang tidak disebut membuka "bangun".
const GEDUNG := {
	"aula": "sekte", "gudang": "gudang", "perbendaharaan": "gudang", "tenun": "bengkel", "dermaga": "layar", "leluhur": "leluhur", "sekolah": "keluarga", "aula_misi": "misi", "paviliun_tamu": "faksi",
	"kuil_dewa": "dewa", "barak": "perang", "tembok": "perang", "menara": "perang", "formasi": "perang", "asrama": "murid", "arena": "murid", "klinik": "murid", "pustaka": "learn", "kedai_teh": "kabar",
	"pasar": [["Pasar, kios, dan karavan", "pasar"], ["Gelar lapak sendiri", "lapak"]], "alkimia": [["Pesanan untuk murid", "bengkel"], ["Racik sendiri", "craft"]],
	"tempa": [["Pesanan untuk murid", "bengkel"], ["Tempa senjatamu", "shop"]], "meditasi": [["Semedi panjang", "semedi"]], "urat_roh": [["Semedi panjang", "semedi"]],
	"rumah_ketua": [["Keluarga", "keluarga"], ["Semedi panjang", "semedi"]],
}
## Pengenalan bertahap: satu kalimat saat layar ini pertama kali dibuka.
const KENALAN := {
	"sekte": "Ini halaman sektemu. Ikuti \"Langkah berikutnya\" di kiri kalau bingung mulai dari mana.", "bangun": "Setor bahan, pilih bangunan, tekan Bangun. Letaknya sudah diatur supaya rapi. Main Hall dulu, yang lain menyusul.",
	"bengkel": "Murid membuat barang di sini. Bahannya diambil dari gudang sekte.", "gudang": "Uang dan barang sekte terpisah dari tasmu. Setor ke sini supaya bisa dipakai membangun.",
	"murid": "Terima calon murid, lalu beri tugas. Murid tanpa tugas tetap makan.", "misi": "Kirim beberapa murid sekaligus. Makin kuat regunya, makin besar peluang pulang selamat.",
	"pasar": "Beli barang yang sedang murah di sini, jual di kota yang kekurangan.", "lapak": "Gelar tikar, pasang harga, lalu hadapi pembelimu sendiri. Perhatikan gerak tangannya, wajahnya bisa menipu.",
	"buku": "Harga yang pernah kamu lihat tercatat di sini, lengkap dengan harinya.", "lelang": "Jangan terbawa panas. Tentukan batas tawaranmu sebelum mulai.", "pesanan": "Pesanan dibayar di atas harga umum, asal barangnya datang tepat waktu.",
	"benua": "Daerah milikmu diurus dari sini: pajak, benteng, dan penjaganya.", "faksi": "Sekte lain bisa jadi kawan, lawan, atau pembeli. Lihat wataknya sebelum menawar.",
	"perang": "Lihat dulu perkiraan menangnya sebelum berangkat. Yang gugur tidak kembali.", "leluhur": "Nama mereka yang sudah pergi ada di sini.", "keluarga": "Luangkan waktu untuk orang rumah. Sebentar saja cukup.",
	"samar": "Topeng membuatmu diremehkan. Kadang itu justru untung.", "dewa": "Iman datang dari orang yang kamu lindungi, dan habis dipakai untuk mukjizat.", "kabar": "Semua kejadian di sekte dan benua tercatat di sini.",
	"rintis": "Ini urusan Morning Dew. Bahannya dari tasmu, dan hasilnya terasa di seluruh pulau.",
	"semedi": "Satu kali duduk bisa melompati banyak hari. Pastikan gudang dan kas cukup.",
}

var root: Control
var hud: Control
var panel: Control
var kind := ""          # panel yang sedang terbuka, "" = tidak ada
var back := ""          # panel tujuan saat Esc, "" = tutup
var _jejak := []      # layar yang ditinggalkan lewat back_to: [kind, arg, back], supaya Esc berkali-kali kembali satu per satu
var playing := false
var cfg := {"master": 0.8, "music": 0.7, "sfx": 0.9, "full": false, "quality": 1, "gaya": 1, "kurangi": false, "petunjuk": true, "ringkas": true, "jeda": true, "tombol": {}}      # tombol: tindakan -> pilihan pemain, lihat Bus.pasang
var pembuka := true     # layar judul bab; uji otomatis lain tidak boleh terjeda olehnya
var jaga_fokus := false # jeda sendiri saat jendela ditinggal; hanya untuk pemain sungguhan
var riwayat := []       # percakapan terakhir, [nama, teks, pilihan pemain atau bukan], diisi adegan.gd
var _lanjut := false    # baru melanjutkan simpanan: tampilkan ringkasannya
var _bebas := 0.0       # detik berturut-turut pemain tidak sedang apa-apa
var _tip: Control
var _spanduk := false   # nama peta belum disebut sejak tiba
var _resume := 0        # nomor permintaan lanjut, supaya jeda ulang membatalkannya

func _ready() -> void:
	layer = 50
	pembuka = not ("--auto" in OS.get_cmdline_user_args() or get_tree().get_script() != null)
	jaga_fokus = pembuka
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = K.theme()
	add_child(root)
	hud = Hud.new()
	hud.ui = self
	root.add_child(hud)
	if Bus.sentuh:
		var s := preload("res://ui/sentuh.gd").new()
		s.ui = self
		s.hud = hud
		root.add_child(s)
		get_window().size_changed.connect(_perbesar)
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

## Jendela ditinggal: musik mengecil dan permainan dijeda. Layar yang sedang terbuka hanya dibekukan, tidak ditumpuk.
func _notification(apa: int) -> void:
	if not jaga_fokus or hud == null: return
	if apa == NOTIFICATION_APPLICATION_FOCUS_OUT and cfg.jeda:
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(maxf(cfg.music * 0.2, 0.0001)))
		if panel: panel.process_mode = Node.PROCESS_MODE_DISABLED
		elif playing: open("menu")
	elif apa == NOTIFICATION_APPLICATION_FOCUS_IN:
		_apply("music")
		if panel: panel.process_mode = Node.PROCESS_MODE_INHERIT

# ---------- buka & tutup ----------
## Layar babak dua: ui/sekte/<nama>.gd, turunan panels.gd dengan fungsi _<nama>().
func _sekte(k: String) -> bool: return ResourceLoader.exists("res://ui/sekte/%s.gd" % k)

func open(k: String, arg: Variant = null, back_to := "") -> void:
	if not (k in PANEL_KINDS or k in SCREEN_KINDS or _sekte(k)):
		push_warning("panel tidak dikenal: " + k)
		return
	if back_to == "": _jejak.clear()
	elif panel and kind == back_to and k != kind:
		var i := _jejak.find_custom(func(j: Array) -> bool: return j[0] == k)
		if i < 0: _jejak.append([kind, panel._tempat_kini() if panel.has_method("_tempat_kini") else panel.arg, back])
		else:      # benua dan faksi saling merujuk: kembali ke layar yang sudah dilewati, bukan menumpuk
			back_to = _jejak[i][2]
			_jejak.resize(i)
	_drop()
	kind = k
	back = back_to
	_resume += 1
	get_tree().paused = playing and k != "dead"   # pemain perlu waktu berjalan untuk bangkit
	panel = (Adegan if k == "talk" else load("res://ui/sekte/%s.gd" % k) if _sekte(k) else load("res://ui/pohon.gd") if k == "pohon" else Panels if k in PANEL_KINDS else Screens).new()
	panel.ui = self
	panel.kind = k
	panel.arg = arg
	root.add_child(panel)
	if Bus.sentuh:
		_perbesar()
		_perbesar.call_deferred()      # bingkai yang mengikuti panjang isinya baru tertata sesudah ini
	hud.for_panel(k)
	if _sekte(k): Sfx.play("panel_sekte")
	elif k in PANEL_KINDS and k != "talk": Sfx.play("page")
	if cfg.petunjuk and KENALAN.get(k, "") != "" and not GS.bendera.has("kenalan_" + k):
		GS.bendera["kenalan_" + k] = true
		_kenalkan(KENALAN[k])

## Layar kecil: panel dibesarkan sampai bingkainya hampir memenuhi layar.
func _perbesar() -> void:
	if panel == null: return
	var luas := get_viewport().get_visible_rect().size
	var perlu: Vector2 = panel.get("muat") if panel.get("muat") else Vector2.ONE
	for c in panel.get_children():
		if not c is Control or c.anchor_left != 0.5 or c.anchor_right != 0.5: continue
		perlu.x = maxf(perlu.x, 2.0 * maxf(-c.offset_left, c.offset_right))
		perlu.y = maxf(perlu.y, 2.0 * maxf(-c.offset_top, c.offset_bottom) if c.anchor_top == 0.5 else 860.0)
	var s := clampf(minf(luas.x / (perlu.x + 24.0), luas.y / (perlu.y + 24.0)), 1.0, 1.35)
	panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	panel.scale = Vector2.ONE * s
	panel.position = Vector2.ZERO
	panel.size = luas / s

func _kenalkan(t: String) -> void:
	_tip = PanelContainer.new()
	_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tip.add_theme_stylebox_override("panel", K.box(Color(K.INK, 0.96), K.GOLD, 2, Vector2(18, 4)))
	_tip.add_child(K.label(t, 22, K.GOLD))
	root.add_child(_tip)
	_tip.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_tip.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_tip.offset_top = 6
	var bingkai: Control = panel.get("frame")
	if bingkai == null or bingkai.get_global_rect().position.y >= 50.0: return
	# bingkai setinggi layar: tidak ada ruang di atasnya, jadi masuk ke bagian kosong bilah judul
	var tip := _tip
	tip.hide()
	await get_tree().process_frame      # bilah judulnya baru tertata
	if not is_instance_valid(tip) or tip != _tip: return
	tip.show()
	var kosong: Array = panel.head.get_children().filter(func(c: Control) -> bool: return not c is Label and c.size_flags_horizontal & Control.SIZE_EXPAND)
	if kosong.is_empty() or kosong[0].size.x < 420.0: return
	var l: Label = tip.get_child(0)
	l.add_theme_font_size_override("font_size", 20)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var r: Rect2 = kosong[0].get_global_rect()
	tip.set_anchors_preset(Control.PRESET_TOP_LEFT)
	tip.grow_horizontal = Control.GROW_DIRECTION_END
	for i in 2:      # lebar sebelum dilipat baru dilupakan satu bingkai kemudian, lalu tingginya ikut jumlah baris
		tip.size = Vector2(r.size.x, 0)
		await get_tree().process_frame
		if not is_instance_valid(tip): return
	tip.position = Vector2(r.position.x, r.get_center().y - tip.size.y * 0.5)

## Halaman sekte yang berlaku: Cloudrest sesudah berdiri, sebelumnya Morning Dew di pulau; "" = belum ada.
func layar_sekte() -> String: return "sekte" if Sekte.berdiri else "rintis" if Sekte.rintis.terbuka("bangun") else ""

## Layar menggelap, hari berganti, lalu terang lagi.
func tidur() -> void:
	var why: String = hud.tolak_tidur()
	if why != "": Bus.toast.emit(why); return
	_resume += 1
	var id := _resume
	get_tree().paused = true
	hud.player()._stop_meditation()
	var tirai := ColorRect.new()
	tirai.color = Color(K.INK, 0.0)
	tirai.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(tirai)
	var t := create_tween()
	t.tween_property(tirai, "color:a", 1.0, 0.6)
	await t.finished
	var h: Dictionary = Sekte.tidur(hud.player().position)
	Bus.toast.emit("Kamu terbangun: %s" % h.sebab if h.sebab != "" else "Hari %d. Badanmu segar lagi" % World.day)
	t = create_tween()
	t.tween_interval(0.3)
	t.tween_property(tirai, "color:a", 0.0, 0.7)
	await t.finished
	tirai.queue_free()
	if id == _resume: get_tree().paused = false

func buka_gedung(b: Dictionary) -> void:
	var g: Variant = GEDUNG.get(b.id, "bangun") if b.lv > 0 else "bangun"
	if g is Array: open("bangunan", b.no)
	else: open(g, b.no if g == "bangun" else b.id if g == "bengkel" else null)

## Kejadian harian sekte diputar saat pemain benar-benar senggang; Sekte.peristiwa sendiri yang membatasi satu sehari.
func _process(dt: float) -> void:
	_bebas = _bebas + dt if _senggang() else 0.0
	if _bebas < 4.0 or not pembuka: return
	_bebas = 0.0
	if Sekte.perang.jalan().any(func(p: Dictionary) -> bool: return p.tempur > 0): return
	var e: Dictionary = Sekte.peristiwa.ambil()
	if not e.is_empty(): Bus.adegan.emit("", e.isi)

func _senggang() -> bool:
	if not playing or kind != "" or get_tree().paused or not Sekte.berdiri or GS.tribulation or GS.tunda != "" or GS.hp <= 0.0: return false
	return not hud.bertarung() and not hud.ada_spanduk()
func close() -> void:
	if back != "":
		var j: Array = _jejak.pop_back() if not _jejak.is_empty() and _jejak[-1][0] == back else [back, null, ""]
		open(j[0], j[1], j[2])
		return
	if kind == "roots": open("title"); return
	if kind in ["title", "loading", "dead"] and not (kind == "dead" and GS.hp > 0.0): return
	var was := kind
	if was != "dead": Sfx.play("ui_close")
	_drop()
	for t: String in ["tamat", "tamat2"]:
		if was != "talk" or not GS.bendera.has(t) or GS.bendera.has(t + "_dilihat"): continue
		GS.bendera[t + "_dilihat"] = true
		GS.save_game()
		open("ending", t)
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
	if _tip: _tip.queue_free(); _tip = null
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
	var f := get_viewport().gui_get_focus_owner() as LineEdit
	if f and f.is_editing() and e is InputEventKey: return      # sedang mengetik: huruf bukan tombol pintas; Esc berhenti mengetik dulu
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
	elif kind in ["", "jurnal"] and e.is_action("jurnal"):
		if kind == "": open("jurnal")
		else: close()
	elif kind in ["", "pohon"] and e.is_action("pohon"):
		if kind == "": open("pohon")
		else: close()
	elif e.is_action("sekte") and kind in ["", "sekte", "rintis"] and layar_sekte() != "":
		if kind == "": open(layar_sekte())
		else: close()
	elif e.is_action("kabar") and kind in ["", "kabar"] and (Sekte.aktif() or layar_sekte() != ""):
		if kind == "": open("kabar")
		else: close()
	elif kind == "" and e.is_action("interact") and not hud.gedung.is_empty(): buka_gedung(hud.gedung)
	elif kind == "" and e.is_action("interact") and hud.titik == ["tidur"]: tidur()
	elif kind == "" and e.is_action("interact") and not hud.titik.is_empty(): open(hud.titik[0], hud.titik[1])
	elif kind == "" and e.is_action("qi"): quick_pill("p_qi")
	else: done = false
	if done: get_viewport().set_input_as_handled()

# ---------- alur permainan ----------
func begin(element: String, slot: int = GS.slot) -> void:
	GS.slot = slot
	open("loading", "Menggambar pulau baru")
	await _frames()
	Bus.new_game.emit(element)

func continue_game(slot: int = GS.slot) -> void:
	GS.slot = slot
	_lanjut = true
	open("loading", "Kembali ke pulau")
	await _frames()
	Bus.continue_game.emit()

func pulang() -> void: berlayar(D.Wil.RUMAH, true)
func berlayar(id: String, gratis := false) -> void:
	open("loading", ("Pulang ke " if gratis else "Berlayar ke ") + D.PETA[id].nama)
	Sfx.play("perahu_naik")
	GS.save_game()
	await _frames()
	if gratis: get_parent().pulang()
	else: Bus.pergi.emit(id)

func _frames() -> void: for i in 3: await get_tree().process_frame

func _on_started() -> void:
	_drop()
	_resume += 1
	playing = true
	MapView.rebuild()
	hud.for_panel("")
	get_tree().paused = false
	if GS.tunda != "":      # permainan ditutup di tengah adegan: putar lagi
		var i := D.misi(GS.tunda)
		var q: Dictionary = D.QUESTS[i] if i >= 0 and (i == GS.quest - 1 or not D.SIDE.has(GS.tunda)) else D.SIDE[GS.tunda]      # "papan_nama" dipakai misi bab 9 dan kisah Captain Meng
		open("talk", {"id": q.npc, "lines": q.done})
	elif Sekte.lapak.s.sesi.get("kota", "") == World.peta: open("lapak")      # ditutup saat berjualan: tikarnya masih tergelar, barangnya jangan hilang diam-diam
	elif _lanjut and pembuka and cfg.ringkas: open("sejauh")
	_lanjut = false
	_spanduk = true
	_sambut()
	if kind == "sejauh": await panel.tree_exited      # HUD tersembunyi: pesan di bawah jangan habis sebelum terbaca
	if GS.dari_cadangan: Bus.toast.emit("Simpanan slot %d rusak, jadi cadangannya yang dimuat. Mungkin mundur sedikit" % GS.slot)
	GS.dari_cadangan = false
	if D.Wil.ada(World.peta) and World.lv_dasar > GS.stage + 6: Bus.toast.emit("Siluman di sini mulai tingkat %d, jauh di atasmu. Sebaiknya putar balik" % World.lv_dasar)

func _on_talk(id: String) -> void:
	if not playing or kind != "": return
	open("talk", {"id": id, "lines": GS.dialog(id)})

func _on_died() -> void:
	open("dead", "Belum waktunya kamu mati. %s, %s." % [D.PETA[World.peta].bangun, "dan kultivasimu utuh" if GS.kesulitan == "santai" else "tapi kultivasimu berkurang sedikit"])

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
		if cfg.gaya == 2: cfg.gaya = 1      # v4.3 pernah punya gaya 3D
		var agung: Variant = f.get_value("ui", "agung", [])      # sampai v3.0 hanya jurus agung yang bisa diganti
		if agung is Array and agung.size() == 4 and not f.has_section_key("ui", "tombol"): for i in 4: cfg.tombol["agung%d" % (i + 1)] = agung[i]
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
		"tombol":
			cfg.tombol = Bus.pasang(cfg.tombol)
			hud.segar_tombol()
		"gaya": World.miring = cfg.gaya == 1      # dibaca saat dunia dibangun
		"kurangi": Engine.set_meta("kurangi_efek", cfg.kurangi)   # dibaca render/vfx/vfx.gd
		"quality":
			Engine.max_fps = [30, 60, maxi(60, ceili(DisplayServer.screen_get_refresh_rate()))][clampi(cfg.quality, 0, 2)]
			Engine.set_meta("quality", cfg.quality)   # 0 hemat .. 2 tinggi, boleh dibaca modul render
