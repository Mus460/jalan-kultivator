extends Control
## Panel dalam permainan: bag, map, craft, shop, learn, talk. Pola daftar di kiri, rincian di kanan.
const K := preload("res://ui/kit.gd")
const D := preload("res://logic/data.gd")
const MapView := preload("res://ui/map_view.gd")
const SKILL_ORDER := ["api", "es", "petir", "angin", "tanah"]
const EL_NAME := {"api": "Api", "es": "Es", "petir": "Petir", "angin": "Angin", "tanah": "Tanah", "phys": "Fisik"}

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
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.04, 0.05, 0.35 if kind == "talk" else 0.6))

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
		var ic := K.pic(K.icon(r.icon), Vector2(56, 56))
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
	_fill(r, "Tasmu masih kosong. Petik Rumput Embun di padang dengan E, atau kalahkan siluman untuk mendapat bahan.", to_action)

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
	_frame(Vector2(1480, 860), "Kuali Nyai Sekar", "丹")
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
		_title_block(id, "Resep belum terbuka", "Terkunci", "Nyai Sekar belum mau membagi resep ini. Lanjutkan misi utama dulu.")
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
	_frame(Vector2(1480, 860), "Lapak Bang Jala", "市")
	var tabs := K.hbox(10)
	var grp := ButtonGroup.new()
	for i in 3:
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
	_fill(r, "Tidak ada yang bisa dijual. Bang Jala menerima bahan dan pil biasa.", to_action)

func _detail_shop(id: String) -> void:
	if tab == 2:
		var mx: bool = GS.sword >= D.SWORD_MAX
		_title_block("sword", "Pedang +%d" % GS.sword, "Serangan %s" % K.num(GS.atk()), "Bang Jala menempa sambil bernyanyi. Nyanyiannya tidak bisa ditolak.")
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
		_act("Beli satu", GS.stones >= it.buy, "Batu rohmu belum cukup. Jual bahan atau selesaikan misi.", func():
			GS.buy(id)
			_fill_shop(true))
	else:
		_stat("Harga jual", "%d batu roh" % it.sell)
		_act("Jual satu", true, "", func():
			GS.sell(id)
			_fill_shop(true))

# ---------- jurus ----------
func _learn() -> void:
	_frame(Vector2(1480, 860), "Rak Kitab Wira", "書")
	_split()
	_fill_learn()

func _fill_learn(to_action := false) -> void:
	var r := []
	for id in SKILL_ORDER:
		var lv: int = GS.skills.get(id, 0)
		r.append({"id": id, "icon": id, "name": D.SKILLS[id].name, "sub": "Tingkat %d dari %d" % [lv, D.SKILL_MAX] if lv > 0 else "Belum dipelajari", "right": "Searah akar" if id == GS.root_element else "", "right_col": K.EL_COLOR[id]})
	_fill(r, "", to_action)

func _detail_learn(id: String) -> void:
	var s: Dictionary = D.SKILLS[id]
	var lv: int = GS.skills.get(id, 0)
	_title_block(id, s.name, "Tombol %d, unsur %s" % [SKILL_ORDER.find(id) + 1, EL_NAME[s.element].to_lower()], s.desc)
	_stat("Biaya Qi", str(s.qi))
	_stat("Jeda", "%s detik" % str(s.cd).replace(".", ","))
	if lv > 0: _stat("Kekuatan", "×%s serangan" % ("%.1f" % GS.skill_mult(id)).replace(".", ","))
	if lv >= D.SKILL_MAX:
		detail.add_child(K.para("Jurus ini sudah sempurna.", 24, K.GOLD))
		return
	var price: Dictionary = GS.skill_price(id)
	var cost: int = price.stone
	_need_line("stone", "Batu roh", GS.stones, cost)
	var need_stage: int = price.stage
	var ok_stage: bool = GS.stage >= need_stage
	_act("Naikkan ke tingkat %d" % (lv + 1) if lv > 0 else "Pelajari", GS.stones >= cost and ok_stage,
		"Batu rohmu belum cukup." if ok_stage else "Butuh %s." % _stage_name(need_stage), func():
			GS.learn(id)
			_fill_learn(true))

func _stage_name(s: int) -> String:
	return "Pemurnian Qi Lapis %d" % (s + 1) if s < 9 else "%s %s" % [GS.REALMS[(s - 9) / 3 + 1], GS.PHASES[s % 3]]

# ---------- peta ----------
func _map() -> void:
	_frame(Vector2(1340, 970), "Peta Pulau", "圖")
	_purse.text = K.num(GS.stones)
	var h := K.hbox(32)
	body.add_child(h)
	var m := MapView.new()
	m.round_view = false
	m.custom_minimum_size = Vector2(800, 800)
	m.target = GS.quest_info().get("target")
	h.add_child(m)
	m.mouse_filter = MOUSE_FILTER_STOP
	var v := K.vbox(16)
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(v)
	v.add_child(K.label("Keterangan", 30, K.GOLD, "judul"))
	for p in [["arrow", "Kamu"], ["star", "Tujuan misi"], ["npc", "Warga sekte"], ["boss", "Penguasa wilayah"], ["dead", "Sudah dikalahkan"], ["qi", "Urat roh"]]:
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

# ---------- dialog ----------
var _lines: Array = []
var _line := 0
var _shown := 0.0
var _text: Label
var _choices: HBoxContainer
var _npc := {}
var _more: Label

func _talk() -> void:
	var id := str(arg.id)
	_npc = D.NPCS.get(id, {"name": id, "title": "", "role": "", "art": "npc_" + id})
	_lines = arg.lines if arg.lines else ["..."]
	frame = Control.new()
	add_child(frame)
	frame.set_anchors_preset(PRESET_CENTER_BOTTOM)
	frame.offset_left = -780; frame.offset_right = 780; frame.offset_top = -390; frame.offset_bottom = -50
	frame.mouse_filter = MOUSE_FILTER_PASS
	frame.draw.connect(func():
		K.draw_frame(frame, Rect2(Vector2.ZERO, frame.size))
		var r := Rect2(36, 36, 268, 268)
		frame.draw_rect(r, Color("2f5148"))
		frame.draw_circle(r.get_center() + Vector2(0, -10), 104, Color("55806f"))
		# setengah badan atas dari sprite 24x32
		var t := Art.tex(_npc.art, Vector2i(48, 32))
		frame.draw_texture_rect_region(t, Rect2(r.position + Vector2(2, 2), Vector2(264, 264)), Rect2(0, 0, 24, 24))
		frame.draw_rect(r, K.JADE, false, 3.0))
	var v := K.vbox(8)
	v.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	v.offset_left = 336; v.offset_right = -44; v.offset_top = 34; v.offset_bottom = -34
	frame.add_child(v)
	var h := K.hbox(16)
	h.add_child(K.label(_npc.name, 36, K.GOLD, "judul"))
	var ti := K.label(_npc.title, 22, K.MUTED)
	ti.size_flags_vertical = SIZE_SHRINK_CENTER
	h.add_child(ti)
	v.add_child(h)
	_text = K.para("", 28)
	_text.size_flags_vertical = SIZE_EXPAND_FILL
	_text.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	v.add_child(_text)
	_more = K.label("", 22, K.JADE)
	_more.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(_more)
	_choices = K.hbox(14)
	_choices.alignment = BoxContainer.ALIGNMENT_END
	v.add_child(_choices)
	_say(0)

func _say(i: int) -> void:
	_line = i
	_shown = 0.0
	_text.text = _lines[i]
	_text.visible_characters = 0
	_more.text = ""

func _process(dt: float) -> void:
	if kind != "talk" or _text.visible_characters < 0: return
	_shown += dt * 55.0
	_text.visible_characters = int(_shown)
	if _shown >= _text.text.length(): _line_done()

func _line_done() -> void:
	_text.visible_characters = -1
	if _line < _lines.size() - 1:
		_more.text = "%d/%d    Lanjut (E)" % [_line + 1, _lines.size()]
	elif _choices.get_child_count() == 0:
		_more.hide()
		var svc: Dictionary = {"racik": ["Racik pil", "craft"], "toko": ["Lihat dagangan", "shop"], "jurus": ["Buka rak kitab", "learn"]}
		var first: Button
		if svc.has(_npc.role):
			var s: Array = svc[_npc.role]
			first = K.button(s[0], func(): ui.open(s[1]), true)
			_choices.add_child(first)
		var bye := K.button("Pamit", ui.close)
		_choices.add_child(bye)
		for b in _choices.get_children(): b.custom_minimum_size.x = 220
		(first if first else bye).grab_focus()

## Dipanggil ui.gd untuk E/Enter/Spasi/klik selama dialog belum sampai pilihan. true = dipakai.
func advance() -> bool:
	if kind != "talk" or _choices.get_child_count() > 0: return false
	Sfx.play("click")
	if _text.visible_characters >= 0: _line_done()
	else: _say(_line + 1)
	return true
