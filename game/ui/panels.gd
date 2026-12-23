extends Control
## Panel dalam permainan: bag, map, craft, shop, learn, layar (Perahu Awan), jurnal, hadiah. Pola daftar di kiri, rincian di kanan.
const K := preload("res://ui/kit.gd")
const D := preload("res://logic/data.gd")
const MapView := preload("res://ui/map_view.gd")
const SKILL_ORDER := ["api", "es", "petir", "angin", "tanah"]
const EL_NAME := {"api": "Fire", "es": "Ice", "petir": "Thunder", "angin": "Wind", "tanah": "Earth", "phys": "Physical"}

var ui: Node
var kind := ""
var arg: Variant
var frame: Control
var head: HBoxContainer
var body: VBoxContainer
var list: VBoxContainer
var scroll: ScrollContainer
var detail: VBoxContainer
var action: Button
var rows: Array = []
var sel := 0
var tab := 0
var _purse: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	call("_" + kind)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.04, 0.05, 0.6))

func _frame(sz: Vector2, title: String, ch: String) -> void:
	frame = Control.new()
	add_child(frame)
	frame.set_anchors_preset(PRESET_CENTER)
	frame.offset_left = -sz.x / 2; frame.offset_right = sz.x / 2
	frame.offset_top = -sz.y / 2; frame.offset_bottom = sz.y / 2
	frame.draw.connect(func(): K.draw_frame(frame, Rect2(Vector2.ZERO, frame.size)))
	body = K.vbox(18)
	body.set_anchors_and_offsets_preset(PRESET_FULL_RECT, PRESET_MODE_MINSIZE, 44)
	frame.add_child(body)
	head = K.hbox(18)
	head.add_child(K.seal(ch))
	head.add_child(K.label(title, 44, K.PAPER, "judul"))
	head.add_child(K.gap())
	head.add_child(K.pic(K.icon("stone"), Vector2(36, 36)))
	_purse = K.label("", 28, K.GOLD)
	head.add_child(_purse)
	var x := K.button("Esc  Tutup", ui.close)
	head.add_child(x)
	body.add_child(head)

# ---------- daftar + rincian ----------
func _split() -> void:
	var h := K.hbox(32)
	h.size_flags_vertical = SIZE_EXPAND_FILL
	body.add_child(h)
	scroll = ScrollContainer.new()
	scroll.custom_minimum_size.x = 620
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	h.add_child(scroll)
	var m := MarginContainer.new()   # ruang untuk garis fokus
	for s in ["left", "right", "top", "bottom"]: m.add_theme_constant_override("margin_" + s, 6)
	m.size_flags_horizontal = SIZE_EXPAND_FILL
	scroll.add_child(m)
	list = K.vbox(8)
	m.add_child(list)
	var p := PanelContainer.new()
	p.size_flags_horizontal = SIZE_EXPAND_FILL
	p.add_theme_stylebox_override("panel", K.box(K.INK2, K.JADE_DK, 2, Vector2(30, 26)))
	h.add_child(p)
	detail = K.vbox(14)
	p.add_child(detail)

## Isi ulang daftar. Baris: {icon, name, sub, right, dim, id}. Fokus kembali ke tombol aksi atau baris terpilih.
func _fill(new_rows: Array, empty: String, to_action := false) -> void:
	rows = new_rows
	_purse.text = K.num(GS.stones)
	for c in list.get_children(): list.remove_child(c); c.queue_free()
	if rows.is_empty():
		_clear_detail()
		detail.add_child(K.para(empty, 26, K.MUTED))
		if not (get_viewport().gui_get_focus_owner() is Button): K.focus(head.get_child(-1))
		return
	for i in rows.size():
		var r: Dictionary = rows[i]
		var b := K.button("", func(): _go_action())
		b.custom_minimum_size.y = 76
		b.add_theme_stylebox_override("normal", K.box(K.INK3, K.LINE, 2))
		b.add_theme_stylebox_override("hover", K.box(K.INK3, K.JADE, 2))
		b.focus_entered.connect(func(): _select(i))
		var h := K.hbox(16)
		h.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
		h.offset_left = 14; h.offset_right = -18
		var ic := K.pic(K.icon(r.icon) if r.icon is String else r.icon, Vector2(56, 56))
		if r.get("dim", false): ic.modulate = Color(0.55, 0.55, 0.62)
		h.add_child(ic)
		var v := K.vbox(-4)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.size_flags_horizontal = SIZE_EXPAND_FILL
		v.add_child(K.label(r.name, 25, K.MUTED if r.get("dim", false) else K.PAPER))
		if r.get("sub", "") != "": v.add_child(K.label(r.sub, 20, K.MUTED))
		h.add_child(v)
		var rt := K.label(r.get("right", ""), 25, r.get("right_col", K.GOLD))
		rt.size_flags_vertical = SIZE_SHRINK_CENTER
		h.add_child(rt)
		b.add_child(h)
		list.add_child(b)
	sel = clampi(sel, 0, rows.size() - 1)
	_select(sel)
	if to_action and is_instance_valid(action) and not action.disabled: K.focus(action)
	else: K.focus(list.get_child(sel))

func _clear_detail() -> void:
	action = null
	for c in detail.get_children(): detail.remove_child(c); c.queue_free()

func _select(i: int) -> void:
	sel = i
	for j in list.get_child_count():
		var b: Button = list.get_child(j)
		b.add_theme_stylebox_override("hover", K.box(Color("1c4a45") if j == i else K.INK3, K.JADE, 3))
		if j == i: b.add_theme_stylebox_override("normal", K.box(Color("1c4a45"), K.JADE, 3))
		else: b.add_theme_stylebox_override("normal", K.box(K.INK3, K.LINE, 2))
	_clear_detail()
	call("_detail_" + kind, rows[i].id)
	if action:
		action.focus_neighbor_left = action.get_path_to(list.get_child(i))
		action.focus_neighbor_top = action.focus_neighbor_left

func _go_action() -> void:
	if is_instance_valid(action) and not action.disabled: action.grab_focus()

func _title_block(icon: String, name_: String, sub: String, desc: String) -> void:
	var h := K.hbox(22)
	h.add_child(K.pic(K.icon(icon), Vector2(96, 96)))
	var v := K.vbox(0)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(K.label(name_, 36, K.PAPER, "judul"))
	v.add_child(K.label(sub, 22, K.JADE))
	h.add_child(v)
	detail.add_child(h)
	detail.add_child(K.para(desc, 25))

func _need_line(icon: String, name_: String, have: int, need: int) -> void:
	var h := K.hbox(14)
	h.add_child(K.pic(K.icon(icon), Vector2(40, 40)))
	var n := K.label(name_, 24)
	n.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(n)
	var ok := have >= need
	h.add_child(K.label(("%s / %s" if ok else "kurang %s   %s / %s") % ([K.num(have), K.num(need)] if ok else [K.num(need - have), K.num(have), K.num(need)]), 24, K.JADE if ok else Color("ff8a70")))
	detail.add_child(h)

func _stat(name_: String, val: String) -> void:
	var h := K.hbox(14)
	var n := K.label(name_, 24, K.MUTED)
	n.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(n)
	h.add_child(K.label(val, 24))
	detail.add_child(h)

func _act(text: String, ok: bool, why: String, cb: Callable) -> void:
	detail.add_child(K.gap())
	if not ok and why != "": detail.add_child(K.para(why, 22, Color("ff8a70")))
	action = K.button(text, cb, true)
	action.disabled = not ok
	action.focus_mode = FOCUS_ALL if ok else FOCUS_NONE
	action.custom_minimum_size.y = 64
	detail.add_child(action)

# ---------- tas ----------
func _bag() -> void:
	_frame(Vector2(1480, 860), "Tas", "囊")
	var strip := K.hbox(36)
	for p in [["Ranah", GS.stage_name()], ["Darah", K.num(GS.max_hp())], ["Qi", K.num(GS.max_qi())], ["Serangan", K.num(GS.atk())], ["Pedang", "+%d" % GS.sword], ["Akar", EL_NAME.get(GS.root_element, "-")]]:
		var h := K.hbox(10)
		h.add_child(K.label(p[0], 22, K.MUTED)); h.add_child(K.label(p[1], 24, K.JADE))
		strip.add_child(h)
	body.add_child(strip)
	_split()
	_fill_bag()

func _fill_bag(to_action := false) -> void:
	var r := []
	for id in D.ITEMS:
		var n: int = GS.item_count(id)
		if n > 0 and id != "stone":
			r.append({"id": id, "icon": id, "name": D.ITEMS[id].name, "sub": {"bahan": "Bahan racikan", "pil": "Pil, bisa ditelan", "terobosan": "Pil terobosan"}.get(D.ITEMS[id].kind, ""), "right": "×%d" % n})
	_fill(r, "Tasmu masih kosong. Petik Spirit Dew Grass di padang dengan E, atau kalahkan siluman untuk mendapat bahan.", to_action)

func _detail_bag(id: String) -> void:
	var it: Dictionary = D.ITEMS[id]
	_title_block(id, it.name, "Punya %d" % GS.item_count(id), it.desc)
	var used := []
	for k in D.RECIPES: if D.RECIPES[k].need.has(id): used.append(D.ITEMS[k].name)
	if used: detail.add_child(K.para("Dipakai meracik: " + ", ".join(used) + ".", 22, K.MUTED))
	if it.kind == "pil":
		var full: bool = GS.hp >= GS.max_hp() if id == "p_heal" else GS.qi >= GS.max_qi()
		_act("Telan", not full, "Darahmu masih penuh." if id == "p_heal" else "Qi-mu masih penuh.", func():
			GS.use_pill(id)
			_fill_bag(true))
	elif it.kind == "terobosan":
		detail.add_child(K.gap())
		detail.add_child(K.para("Simpan. Pil ini terpakai sendiri saat kamu menerobos dengan B.", 22, K.GOLD))

# ---------- racik ----------
func _craft() -> void:
	_frame(Vector2(1480, 860), "Kuali Madam Su", "丹")
	_split()
	_fill_craft()

func _fill_craft(to_action := false) -> void:
	var r := []
	for id in D.RECIPES:
		var open := GS.recipe_open(id)
		var can := open
		for k in D.RECIPES[id].need: can = can and GS.item_count(k) >= D.RECIPES[id].need[k]
		r.append({"id": id, "icon": id, "name": D.ITEMS[id].name if open else "Resep belum terbuka", "sub": "Bahan lengkap" if can else ("Bahan kurang" if open else "Lanjutkan cerita"),
			"right": "×%d" % GS.item_count(id) if open else "", "dim": not can})
	_fill(r, "", to_action)

func _detail_craft(id: String) -> void:
	if not GS.recipe_open(id):
		_title_block(id, "Resep belum terbuka", "Terkunci", "Madam Su belum mau membagi resep ini. Lanjutkan misi utama dulu.")
		return
	_title_block(id, D.ITEMS[id].name, "Punya %d" % GS.item_count(id), D.ITEMS[id].desc)
	var ok := true
	for k in D.RECIPES[id].need:
		var n: int = D.RECIPES[id].need[k]
		_need_line(k, D.ITEMS[k].name, GS.item_count(k), n)
		ok = ok and GS.item_count(k) >= n
	_act("Racik satu", ok, "Bahannya belum cukup.", func():
		GS.craft(id)
		_fill_craft(true))

# ---------- toko & tempa ----------
func _shop() -> void:
	var di: String = arg if arg is String else "pedagang"
	_frame(Vector2(1480, 860), "Lapak " + D.NPCS[di].name, "市")
	var tabs := K.hbox(10)
	var grp := ButtonGroup.new()
	for i in 3 if di == "pedagang" else 2:      # hanya Bang Jala yang menempa
		var b := K.button(["Beli", "Jual", "Tempa pedang"][i], func(): tab = i; sel = 0; _fill_shop())
		b.toggle_mode = true
		b.button_group = grp
		b.custom_minimum_size.x = 200
		b.button_pressed = i == tab
		b.add_theme_stylebox_override("normal", K.box(K.INK3, K.LINE, 2))
		b.add_theme_stylebox_override("pressed", K.btn_box(Color(1.25, 1.25, 1.25)))
		tabs.add_child(b)
	tabs.add_child(K.gap())
	body.add_child(tabs)
	_split()
	_fill_shop()

func _fill_shop(to_action := false) -> void:
	var r := []
	if tab == 2:
		r.append({"id": "sword", "icon": "sword", "name": "Pedang", "sub": "Tempaan sekarang", "right": "+%d" % GS.sword})
	else:
		for id in D.ITEMS:
			var it: Dictionary = D.ITEMS[id]
			var n: int = GS.item_count(id)
			if tab == 0 and it.buy > 0: r.append({"id": id, "icon": id, "name": it.name, "sub": "Punya %d" % n, "right": "%d" % it.buy, "dim": GS.stones < it.buy})
			if tab == 1 and it.sell > 0 and n > 0: r.append({"id": id, "icon": id, "name": it.name, "sub": "Punya %d" % n, "right": "%d" % it.sell})
	_fill(r, "Tidak ada yang bisa dijual. Yang diterima: bahan dan pil biasa.", to_action)

func _detail_shop(id: String) -> void:
	if tab == 2:
		var mx: bool = GS.sword >= D.SWORD_MAX
		_title_block("sword", "Pedang +%d" % GS.sword, "Serangan %s" % K.num(GS.atk()), "Boss Qian menempa sambil bernyanyi. Nyanyiannya tidak bisa ditolak.")
		if mx:
			detail.add_child(K.para("Tempaan sudah mencapai puncaknya.", 24, K.GOLD))
			return
		var c: Dictionary = GS.sword_price()
		var ok := true
		for k in c:
			var have: int = GS.stones if k == "stone" else GS.item_count(k)
			_need_line(k, D.ITEMS[k].name, have, c[k])
			ok = ok and have >= c[k]
		_act("Tempa ke +%d" % (GS.sword + 1), ok, "Bahannya belum cukup.", func():
			GS.upgrade_sword()
			_fill_shop(true))
		return
	var it: Dictionary = D.ITEMS[id]
	_title_block(id, it.name, "Punya %d" % GS.item_count(id), it.desc)
	if tab == 0:
		_need_line("stone", "Harga", GS.stones, it.buy)
		_act("Beli satu", GS.stones >= it.buy, "Spirit stonemu belum cukup. Jual bahan atau selesaikan misi.", func():
			GS.buy(id)
			_fill_shop(true))
	else:
		_stat("Harga jual", "%d spirit stone" % it.sell)
		_act("Jual satu", true, "", func():
			GS.sell(id)
			_fill_shop(true))

# ---------- jurus ----------
func _learn() -> void:
	_frame(Vector2(1480, 860), "Rak Kitab Wen Yu", "書")
	_split()
	_fill_learn()

func _fill_learn(to_action := false) -> void:
	var r := []
	for id in SKILL_ORDER:
		var lv: int = GS.skills.get(id, 0)
		r.append({"id": id, "icon": id, "name": GS.skill_name(id), "sub": "Tingkat %d dari %d" % [lv, D.SKILL_MAX] if lv > 0 else "Belum dipelajari", "right": "Searah akar" if id == GS.root_element else "", "right_col": K.EL_COLOR[id]})
	_fill(r, "", to_action)

func _detail_learn(id: String) -> void:
	var s: Dictionary = D.SKILLS[id]
	var lv: int = GS.skills.get(id, 0)
	_title_block(id, GS.skill_name(id), "Tombol %d, unsur %s" % [SKILL_ORDER.find(id) + 1, EL_NAME[s.element].to_lower()], GS.skill_desc(id))
	_stat("Biaya Qi", str(s.qi))
	_stat("Jeda", "%s detik" % str(s.cd).replace(".", ","))
	if lv > 0: _stat("Kekuatan", "×%s serangan" % ("%.1f" % GS.skill_mult(id)).replace(".", ","))
	for i in D.EVO_LV.size():
		var sudah: bool = lv >= D.EVO_LV[i]
		detail.add_child(K.para("Tingkat %d: %s%s" % [D.EVO_LV[i], s.evo[i][0], " (sudah)" if sudah else ". " + s.evo[i][1]], 22, K.JADE if sudah else K.MUTED))
	if lv >= D.SKILL_MAX:
		detail.add_child(K.para("Jurus ini sudah sempurna.", 24, K.GOLD))
		return
	var price: Dictionary = GS.skill_price(id)
	var cost: int = price.stone
	_need_line("stone", "Spirit stone", GS.stones, cost)
	var need_stage: int = price.stage
	var ok_stage: bool = GS.stage >= need_stage
	_act("Naikkan ke tingkat %d" % (lv + 1) if lv > 0 else "Pelajari", GS.stones >= cost and ok_stage,
		"Spirit stonemu belum cukup." if ok_stage else "Butuh %s." % _stage_name(need_stage), func():
			GS.learn(id)
			_fill_learn(true))

func _stage_name(s: int) -> String:
	return "Qi Condensation Layer %d" % (s + 1) if s < 9 else "%s %s" % [GS.REALMS[(s - 9) / 3 + 1], GS.PHASES[s % 3]]

# ---------- peta ----------
func _map() -> void:
	_frame(Vector2(1340, 970), D.PETA[World.peta].nama, "圖")
	_purse.text = K.num(GS.stones)
	var h := K.hbox(32)
	body.add_child(h)
	var m := MapView.new()
	m.round_view = false
	m.custom_minimum_size = Vector2(800, 800)
	m.target = GS.quest_info().get("target")
	for k in GS.kisah_berjalan(): if k.target is Vector2: m.kisah.append(k.target)
	h.add_child(m)
	m.mouse_filter = MOUSE_FILTER_STOP
	var v := K.vbox(16)
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(v)
	v.add_child(K.label("Keterangan", 30, K.GOLD, "judul"))
	for p in [["arrow", "Kamu"], ["star", "Tujuan misi"], ["npc", "Warga"], ["teman", "Teman seperjalanan"], ["kisah", "Kisah sampingan"], ["perahu", "Cloud Boat"], ["boss", "Penguasa wilayah"], ["dead", "Sudah dikalahkan"], ["qi", "Spirit vein"]]:
		var l := K.hbox(16)
		var g := Control.new()
		g.custom_minimum_size = Vector2(40, 36)
		g.draw.connect(func(): m.glyph(g, p[0], Vector2(20, 18)))
		l.add_child(g); l.add_child(K.label(p[1], 24))
		v.add_child(l)
	v.add_child(K.gap())
	var info := K.para("Arahkan kursor ke tanda, atau tekan panah, untuk melihat namanya.", 24, K.MUTED)
	info.custom_minimum_size.y = 110
	v.add_child(info)
	var tell := func(n: String): info.text = n; info.add_theme_color_override("font_color", K.PAPER)
	m.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseMotion:
			var n: String = m.name_at(e.position)
			if n != "": tell.call(n))
	var x: Button = head.get_child(-1)
	x.gui_input.connect(func(e: InputEvent):      # satu-satunya tombol di sini, jadi panah bebas dipakai menelusuri tanda
		var step := int(e.is_action_pressed("ui_right", true) or e.is_action_pressed("ui_down", true)) - int(e.is_action_pressed("ui_left", true) or e.is_action_pressed("ui_up", true))
		if step == 0: return
		var all := m.marks()
		sel = posmod(sel + step, all.size()) if m.pick != Vector2.INF else 0
		m.pick = all[sel][1]
		tell.call(all[sel][0])
		Sfx.play("ui_hover")
		x.accept_event())
	K.focus(x)

# ---------- perjalanan ----------
func _layar() -> void:
	_frame(Vector2(1560, 740), "Cloud Boat", "舟")
	_purse.text = K.num(GS.stones)
	var h := K.hbox(28)
	body.add_child(h)
	var m := Control.new()
	m.custom_minimum_size = Vector2(960, 540)      # peta_dunia.png 480x270, tepat dua kali
	m.draw.connect(func() -> void:
		if Art.has("peta_dunia"): m.draw_texture_rect(Art.tex("peta_dunia"), Rect2(Vector2.ZERO, m.size), false)
		else: m.draw_rect(Rect2(Vector2.ZERO, m.size), Color("24505c"))
		m.draw_rect(Rect2(Vector2.ZERO, m.size), K.JADE_DK, false, 4.0))
	h.add_child(m)
	detail = K.vbox(14)
	detail.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(detail)
	var tuju: String = GS.tujuan_peta()
	var awal: Button
	for id: String in D.PETA:
		var buka := GS.peta_terbuka(id)
		var b := K.button(D.PETA[id].nama if buka else "?", func() -> void: _go_action(), id == tuju)
		b.add_theme_font_size_override("font_size", 20)
		b.custom_minimum_size.y = 44
		m.add_child(b)      # sebelum diukur: huruf tema diwariskan dari induk
		b.size = b.get_combined_minimum_size()
		b.position = (D.PETA[id].di_peta * 2.0 - Vector2(b.size.x * 0.5, 0)).clamp(Vector2(8, 8), m.custom_minimum_size - b.size - Vector2(8, 8)).round()
		b.disabled = not buka
		b.focus_mode = FOCUS_ALL if buka else FOCUS_NONE
		b.focus_entered.connect(_tujuan.bind(id))
		b.mouse_entered.connect(func() -> void: if buka: b.grab_focus())
		if awal == null or id == World.peta or id == tuju: awal = b if buka and (awal == null or id == tuju or tuju == "") else awal
	K.focus(awal)

func _tujuan(id: String) -> void:
	_clear_detail()
	var p: Dictionary = D.PETA[id]
	detail.add_child(K.label(p.nama, 34, K.PAPER, "judul"))
	detail.add_child(K.para(p.judul + ".", 24, K.JADE))
	var lv: Array = p.lv[0]
	for r: Array in p.lv: if GS.syarat(r[0]): lv = r
	_stat("Tingkat musuh", "%d sampai %d" % [int(lv[1]), int(lv[1] + lv[2])])
	_stat("Tingkatmu", str(GS.stage))
	var kisah := GS.kisah_berjalan().filter(func(k: Dictionary) -> bool: return (D.SIDE[k.id].lapor if k.ready else D.SIDE[k.id].peta) == id)
	if not kisah.is_empty(): detail.add_child(K.para("Kisah di sini: " + ", ".join(kisah.map(func(k: Dictionary) -> String: return k.title)) + ".", 22, Color("ff9fc4")))
	if id == GS.tujuan_peta(): detail.add_child(K.para("Misimu menunggu di sini.", 24, K.GOLD))
	_act("Kau di sini" if id == World.peta else "Berlayar", id != World.peta and not GS.tribulation, "" if id == World.peta else "Tidak bisa berlayar di tengah petir.", func() -> void: ui.berlayar(id))

# ---------- jurnal ----------
func _jurnal() -> void:
	_frame(Vector2(1480, 860), "Jurnal", "記")
	_split()
	var q := GS.quest_info()
	var r := [{"id": "utama", "icon": "sword", "name": q.title, "sub": "Kisah utama", "right": "%d/%d" % [q.progress, q.goal]}]
	for k in GS.kisah_berjalan(): r.append({"id": "kisah:" + k.id, "icon": K.wajah(D.SIDE[k.id].dari), "name": k.title, "sub": "Kisah sampingan", "right": "Selesai" if k.ready else "%d/%d" % [k.progress, k.goal]})
	for id: String in GS.hati:
		if GS.syarat({"laras": "kenal_laras", "bayu": "kenal_bayu", "kirana": "punya_cermin"}[id]):
			r.append({"id": "hati:" + id, "icon": K.wajah(id), "right_col": Color("ff9fc4"), "name": D.NPCS[id].name, "sub": "Pasangan" if GS.pasangan == id else D.NPCS[id].title, "right": "%d/%d" % [GS.hati[id], GS.HATI_MAX]})
	for id: String in GS.sampingan: if GS.sampingan[id] < 0: r.append({"id": "tamat:" + id, "icon": K.wajah(D.SIDE[id].dari), "name": D.SIDE[id].title, "sub": "Sudah selesai", "dim": true})
	_fill(r, "")

func _detail_jurnal(id: String) -> void:
	var x := id.get_slice(":", 1)
	match id.get_slice(":", 0):
		"utama":
			var q := GS.quest_info()
			detail.add_child(K.para(GS.bab_sekarang(), 24, K.JADE))
			detail.add_child(K.para(q.title, 36, K.GOLD))
			detail.add_child(K.para(q.desc, 26))
		"kisah":
			for k in GS.kisah_berjalan():
				if k.id != x: continue
				detail.add_child(K.para(k.title, 36, K.GOLD))
				detail.add_child(K.para(k.desc, 26))
				_stat("Diminta oleh", D.NPCS[D.SIDE[x].dari].name)
				_stat("Tempat", D.PETA[D.SIDE[x].lapor if k.ready else D.SIDE[x].peta].nama)
				if k.goal > 1: _stat("Kemajuan", "%d / %d" % [k.progress, k.goal])
		"tamat":
			detail.add_child(K.para(D.SIDE[x].title, 36, K.GOLD))
			detail.add_child(K.para(D.SIDE[x].desc, 26, K.MUTED))
		"hati":
			var h := K.hbox(22)
			h.add_child(K.pic(K.wajah(x), Vector2(192, 192)))
			var v := K.vbox(8)
			v.alignment = BoxContainer.ALIGNMENT_CENTER
			v.add_child(K.label(D.NPCS[x].name, 40, K.GOLD, "judul"))
			v.add_child(K.label(D.NPCS[x].title, 22, K.MUTED))
			v.add_child(K.hati(GS.hati[x], GS.HATI_MAX))
			h.add_child(v)
			detail.add_child(h)
			detail.add_child(K.para("Kau dan %s berjalan bersama." % D.NPCS[x].name if GS.pasangan == x else ["Kalian baru saling kenal.", "Ada sesuatu yang mulai tumbuh.", "Ia menunggumu lebih sering daripada yang ia akui."][0 if GS.hati[x] < 3 else 1 if GS.hati[x] < 6 else 2], 26))
			_stat("Hadiah kesukaan", ", ".join(D.NPCS[x].get("suka", {}).keys().map(func(k: String) -> String: return D.ITEMS[k].name)) if GS.hadiah.has(x) else "Belum tahu")
			_stat("Hadiah hari ini", "Sudah" if GS.hadiah.get(x, 0) == World.day else "Belum")
			if GS.boleh_ajak(x): _stat("Perjalanan", "Ikut denganmu" if GS.teman == x else "Bisa diajak ikut")

# ---------- hadiah ----------
func _hadiah() -> void:
	_frame(Vector2(1480, 860), "Hadiah untuk " + D.NPCS[arg].name, "贈")
	var h := K.hbox(20)
	h.add_child(K.pic(K.wajah(arg), Vector2(64, 64)))
	var hati := K.hati(GS.hati[arg], GS.HATI_MAX)
	hati.size_flags_vertical = SIZE_SHRINK_CENTER
	h.add_child(hati)
	var ket := K.para("Satu hadiah sehari. Perhatikan apa yang membuatnya diam sebentar.", 22, K.MUTED)
	ket.size_flags_vertical = SIZE_SHRINK_CENTER
	h.add_child(ket)
	body.add_child(h)
	_split()
	var r := []
	for id in D.ITEMS: if id != "stone" and D.ITEMS[id].kind == "bahan" and GS.item_count(id) > 0: r.append({"id": id, "icon": id, "name": D.ITEMS[id].name, "sub": "", "right": "×%d" % GS.item_count(id)})
	_fill(r, "Tasmu tidak berisi apa pun yang pantas dihadiahkan.")

func _detail_hadiah(id: String) -> void:
	_title_block(id, D.ITEMS[id].name, "Punya %d" % GS.item_count(id), D.ITEMS[id].desc)
	_act("Berikan", true, "", func() -> void:
		var suka := GS.beri_hadiah(arg, id) > 0
		ui.open("talk", {"id": arg, "lines": D.NPCS[arg].get("balas_suka" if suka else "balas", ["Untukku? ...Terima kasih." if suka else "Oh. Terima kasih. Akan kusimpan."])}))
