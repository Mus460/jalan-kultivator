extends Control
## Panel dalam permainan: bag, map, craft, shop, learn, layar (Perahu Awan), jurnal, hadiah, bangunan (pilihan di pintu gedung sekte), semedi. Pola daftar di kiri, rincian di kanan.
const K := preload("res://ui/kit.gd")
const D := preload("res://logic/data.gd")
const MapView := preload("res://ui/map_view.gd")
const PetaBenua := D.Wil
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
		v.add_child(K.label(r.name, 25 if r.name.length() < 30 else 21, K.MUTED if r.get("dim", false) else K.PAPER))
		if r.get("sub", "") != "": v.add_child(K.label(r.sub, 20, K.MUTED))
		for l: Label in v.get_children(): l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS      # judul utuhnya ada di rincian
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

const JENIS_TAS := {"bahan": "Bahan racikan", "khas": "Bahan khas daerah", "inti": "Inti siluman", "pil": "Pil, bisa ditelan", "terobosan": "Pil terobosan", "pangan": "Bahan makan",
	"mewah": "Barang mewah, enak dijual", "khusus": "Barang khusus", "senjata": "Senjata, bisa dipakai", "jubah": "Jubah, bisa dipakai", "jimat": "Jimat, bisa dipakai"}
const PIL_MURID := ["p_akar", "p_umur", "p_luka"]

func _fill_bag(to_action := false) -> void:
	var r := []
	for slot: String in GS.alat:
		if GS.alat[slot] != "": r.append({"id": "pakai:" + slot, "icon": GS.alat[slot], "name": D.ITEMS[GS.alat[slot]].name, "sub": "Sedang dipakai", "right": _bonus_alat(GS.alat[slot]), "right_col": K.JADE})
	for id in D.ITEMS:
		var n: int = GS.item_count(id)
		if n > 0 and id != "stone":
			r.append({"id": id, "icon": id, "name": D.ITEMS[id].name, "sub": "Pil untuk murid" if id in PIL_MURID else JENIS_TAS.get(D.ITEMS[id].kind, ""), "right": "×%d" % n})
	_fill(r, "Tasmu masih kosong. Petik Spirit Dew Grass di padang dengan E, atau kalahkan siluman untuk mendapat bahan.", to_action)

## Tambahan dari satu alat, misalnya "Serangan +8%".
func _bonus_alat(id: String) -> String:
	var a: Dictionary = D.ALAT[D.ITEMS[id].kind]
	return "%s +%d%%" % [a.arti, roundi(a.bonus * int(id.right(1)) * 100.0)]

func _detail_bag(id: String) -> void:
	var slot := id.trim_prefix("pakai:")
	if slot != id:
		var kini: Dictionary = D.ITEMS[GS.alat[slot]]
		_title_block(GS.alat[slot], kini.name, "Sedang dipakai", kini.desc)
		_stat("Tambahan", _bonus_alat(GS.alat[slot]))
		_act("Lepas", true, "", func() -> void:
			GS.lepas_alat(slot)
			_fill_bag(true))
		return
	var it: Dictionary = D.ITEMS[id]
	_title_block(id, it.name, "Punya %d" % GS.item_count(id), it.desc)
	var used := []
	for k in D.RECIPES: if D.RECIPES[k].need.has(id) and _resep_tampak(k): used.append(D.ITEMS[k].name)
	if used: detail.add_child(K.para("Dipakai membuat: " + ", ".join(used.slice(0, 6)) + (" dan %d lagi." % (used.size() - 6) if used.size() > 6 else "."), 22, K.MUTED))
	if GS.alat.has(it.kind):
		_stat("Tambahan", _bonus_alat(id))
		if GS.alat[it.kind] != "": _stat("Yang dipakai sekarang", _bonus_alat(GS.alat[it.kind]))
		_act("Pakai", true, "", func() -> void:
			GS.pakai_alat(id)
			_fill_bag(true))
	elif id in PIL_MURID:
		detail.add_child(K.gap())
		detail.add_child(K.para("Pil ini untuk muridmu. Berikan lewat halaman Murid.", 22, K.GOLD))
	elif it.kind == "pil":
		var why := _tolak_pil(id)
		_act("Telan", why == "", why, func():
			GS.use_pill(id)
			_fill_bag(true))
	elif it.kind == "terobosan":
		detail.add_child(K.gap())
		detail.add_child(K.para("Simpan. Pil ini terpakai sendiri saat kamu menerobos dengan B.", 22, K.GOLD))

## Alasan yang sama dengan GS.use_pill, supaya terbaca sebelum tombolnya ditekan.
func _tolak_pil(id: String) -> String:
	match id:
		"p_heal", "p_heal2": return "Darahmu masih penuh." if GS.hp >= GS.max_hp() else ""
		"p_qi", "p_qi2": return "Qi-mu masih penuh." if GS.qi >= GS.max_qi() else ""
	if GS.stage >= GS.MAX_STAGE: return "Kamu sudah di puncak."
	if GS.xp >= GS.xp_need(): return "Qi-mu sudah penuh. Menerobos dulu."
	return "Meridianmu masih panas. Besok lagi." if GS.counts.get("hari_latih", 0) == World.day else ""

# ---------- racik ----------
func _craft() -> void:
	_frame(Vector2(1480, 860), "Kuali " + D.NPCS[arg].name if D.NPCS.has(arg) else "Alchemy Pavilion" if PetaBenua.ada(World.peta) else "Kuali Madam Su", "丹")
	_split()
	_fill_craft()

## Resep dari benua seberang baru diperlihatkan sesudah pemain sampai di sana.
func _resep_tampak(id: String) -> bool: return not D.RECIPES[id].has("tahap") or GS.bendera.has("benua")

func _fill_craft(to_action := false) -> void:
	var r := []
	for id in D.RECIPES:
		if not _resep_tampak(id): continue
		var open := GS.recipe_open(id)
		var can := open
		for k in D.RECIPES[id].need: can = can and GS.item_count(k) >= D.RECIPES[id].need[k]
		r.append({"id": id, "icon": id, "name": D.ITEMS[id].name if open or D.RECIPES[id].has("tahap") else "Resep belum terbuka", "sub": "Bahan lengkap" if can else ("Bahan kurang" if open else "Terkunci" if D.RECIPES[id].has("tahap") else "Lanjutkan cerita"),
			"right": "×%d" % GS.item_count(id) if open else "", "dim": not can})
	_fill(r, "", to_action)

func _detail_craft(id: String) -> void:
	var kurang := GS.resep_kurang(id)
	if kurang != "" and not D.RECIPES[id].has("tahap"):
		_title_block(id, "Resep belum terbuka", "Terkunci", kurang + ". Lanjutkan misi utama dulu.")
		return
	_title_block(id, D.ITEMS[id].name, "Punya %d" % GS.item_count(id), D.ITEMS[id].desc)
	var ok := true
	for k in D.RECIPES[id].need:
		var n: int = D.RECIPES[id].need[k]
		_need_line(k, D.ITEMS[k].name, GS.item_count(k), n)
		ok = ok and GS.item_count(k) >= n
	_act("Buat satu" if GS.alat.has(D.ITEMS[id].kind) else "Racik satu", ok and kurang == "", kurang + "." if kurang != "" else "Bahannya belum cukup.", func():
		GS.craft(id)
		_fill_craft(true))

# ---------- toko & tempa ----------
func _shop() -> void:
	var di: String = arg if arg is String else "pedagang"
	var warung: bool = D.NPCS.get(di, {}).get("role", "") == "toko"
	_frame(Vector2(1480, 860), ("Lapak " if warung else "Tempaan ") + D.NPCS[di].name if D.NPCS.has(di) else "Sword Forge", "市" if warung else "鍛")
	if not warung: tab = 2
	var tabs := K.hbox(10)
	var grp := ButtonGroup.new()
	for i: int in [2] if not warung else [0, 1, 2] if di == "pedagang" else [0, 1]:      # perajin kota dan Sword Forge hanya menempa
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
		_title_block("sword", "Pedang +%d" % GS.sword, "Serangan %s" % K.num(GS.atk()), "Boss Qian menempa sambil bernyanyi. Nyanyiannya tidak bisa ditolak." if not arg is String or arg == "pedagang" else "Baja dipukul tipis, dilipat, lalu dipukul lagi. Makin sering dilipat, makin jarang patah.")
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
	_frame(Vector2(1480, 860), "Rak Kitab " + D.NPCS[arg].name if D.NPCS.has(arg) else "Scripture Pavilion" if PetaBenua.ada(World.peta) else "Rak Kitab Wen Yu", "書")
	_split()
	_fill_learn()

func _fill_learn(to_action := false) -> void:
	var r := []
	for id in SKILL_ORDER:
		var lv: int = GS.skills.get(id, 0)
		r.append({"id": id, "icon": id, "name": GS.skill_name(id), "sub": "Tingkat %d dari %d" % [lv, D.SKILL_MAX] if lv > 0 else "Belum dipelajari", "right": "Searah akar" if id == GS.root_element else "", "right_col": K.EL_COLOR[id]})
	if GS.bendera.has("benua"):
		for id: String in D.AGUNG:
			var buka: bool = GS.agung_terbuka(id)
			r.append({"id": "agung:" + id, "icon": K.AGUNG_IKON[id], "name": D.AGUNG[id].name, "sub": "Jurus agung, siap dipakai" if buka else "Jurus agung, terkunci", "right": _tombol_agung(id), "dim": not buka})
	_fill(r, "", to_action)

func _tombol_agung(id: String) -> String: return OS.get_keycode_string(ui.cfg.agung[D.AGUNG.keys().find(id)])

func _detail_learn(id: String) -> void:
	if id.begins_with("agung:"):
		id = id.trim_prefix("agung:")
		var a: Dictionary = D.AGUNG[id]
		_title_block(K.AGUNG_IKON[id], a.name, "Tombol %s, bisa diganti di Pengaturan" % _tombol_agung(id), a.desc)
		_stat("Biaya Qi", str(a.qi))
		_stat("Jeda", "%d detik" % int(a.cd))
		for x: Array in [["Ranah", D.Ranah.R[a.ranah][0], GS.realm() >= a.ranah], ["Scripture Pavilion", "tingkat %d" % a.pustaka, Sekte.berdiri and Sekte.bangunan.lv("pustaka") >= a.pustaka]]: _stat(x[0], "%s (%s)" % [x[1], "sudah" if x[2] else "belum"])
		detail.add_child(K.gap())
		detail.add_child(K.para("Tidak perlu dibeli. Jurus ini terbuka sendiri begitu dua syaratnya terpenuhi." if not GS.agung_terbuka(id) else "Sudah bisa dipakai. Memakainya selalu membongkar penyamaranmu.", 22, K.GOLD))
		return
	var s: Dictionary = D.SKILLS[id]
	var lv: int = GS.skills.get(id, 0)
	_title_block(id, GS.skill_name(id), "Tombol %d, unsur %s" % [SKILL_ORDER.find(id) + 1, EL_NAME[s.element].to_lower()], GS.skill_desc(id))
	_stat("Biaya Qi", str(s.qi))
	_stat("Jeda", "%s detik" % str(s.cd).replace(".", ","))
	if lv > 0: _stat("Kekuatan", "×%s serangan" % ("%.1f" % GS.skill_mult(id)).replace(".", ","))
	var i := GS.evo(id) - 1      # bentuk berikutnya saja; empat sekaligus tidak muat
	if i > 0: detail.add_child(K.para("Bentuk yang sudah terbuka: %s." % ", ".join(s.evo.slice(0, i).map(func(e: Array) -> String: return e[0])), 22, K.JADE))
	if i < D.EVO_LV.size(): detail.add_child(K.para("Di tingkat %d jadi %s. %s" % [D.EVO_LV[i], s.evo[i][0], s.evo[i][1]], 22, K.MUTED))
	if lv >= D.SKILL_MAX:
		detail.add_child(K.para("Jurus ini sudah sempurna.", 24, K.GOLD))
		return
	var price: Dictionary = GS.skill_price(id)
	var cost: int = price.stone
	_need_line("stone", "Spirit stone", GS.stones, cost)
	var need_stage: int = price.stage
	var ok_stage: bool = GS.stage >= need_stage
	_act("Naikkan ke tingkat %d" % (lv + 1) if lv > 0 else "Pelajari", GS.stones >= cost and ok_stage,
		"Spirit stonemu belum cukup." if ok_stage else "Butuh %s." % D.Ranah.nama_tahap(need_stage), func():
			GS.learn(id)
			_fill_learn(true))

# ---------- peta ----------
static var _lihat_benua := true      # pilihan terakhir selama di benua

func _map() -> void:
	if arg is String: _lihat_benua = arg == "benua"
	if _lihat_benua and (PetaBenua.ada(World.peta) or arg is String): return _map_benua()
	_frame(Vector2(1340, 970), D.PETA[World.peta].nama, "圖")
	_purse.text = K.num(GS.stones)
	if Sekte.aktif(): _tukar_peta("Tab  Peta benua")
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

func _tukar_peta(t: String) -> void:
	var b := K.button(t, _tukar_ke)
	head.add_child(b)
	head.move_child(b, head.get_child_count() - 2)

func _tukar_ke() -> void: ui.open("map", "daerah" if arg == "benua" or arg == null and _lihat_benua and PetaBenua.ada(World.peta) else "benua")

func _input(e: InputEvent) -> void:
	if (kind == "map" and Sekte.aktif() or kind == "layar" and Sekte.bangunan.lv("dermaga") > 0) and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_TAB:
		get_viewport().set_input_as_handled()
		_tukar_ke()

const WARNA_KITA := Color("ffffff")
const SEL_PETA := 108.0      # benua_dunia.png 96 px per daerah, diperbesar 9/8
## PetaBenua Nine Provinces: warna pemilik, posisi, tujuan misi, dan serangan yang datang. Mengurus daerah ada di layar "benua".
func _map_benua() -> void:
	GS.bendera["kenalan_peta_benua"] = true
	_frame(Vector2(1580, 970), "Nine Provinces", "圖")
	_purse.text = K.num(GS.stones)
	_tukar_peta("Tab  Peta daerah")
	var h := K.hbox(28)
	body.add_child(h)
	var kiri := K.vbox(10)
	h.add_child(kiri)
	var m := Control.new()
	m.custom_minimum_size = Vector2(9, 7) * SEL_PETA
	m.focus_mode = FOCUS_ALL
	kiri.add_child(m)
	var tanda := MapView.new()      # hanya dipakai menggambar tanda
	tanda.hide()
	m.add_child(tanda)
	var ket := K.hbox(12)
	kiri.add_child(ket)
	for p: Array in [["arrow", "Kamu"], ["star", "Tujuan misi"], ["boss", "Akan diserang"], ["perahu", "Cloud Boat"]]:
		var g := Control.new()
		g.custom_minimum_size = Vector2(36, 32)
		g.draw.connect(func() -> void: tanda.glyph(g, p[0], Vector2(18, 16)))
		ket.add_child(g); ket.add_child(K.label(p[1], 20, K.MUTED))
	ket.add_child(K.gap())
	ket.add_child(K.label("Bingkai putih: daerahmu", 20, K.PAPER))
	detail = K.vbox(12)
	detail.size_flags_horizontal = SIZE_EXPAND_FILL
	h.add_child(detail)
	var di: String = World.peta if PetaBenua.ada(World.peta) else PetaBenua.PELABUHAN
	var pilih := [di]
	m.draw.connect(func() -> void: _gambar_dunia(m, tanda, pilih[0]))
	m.focus_entered.connect(m.queue_redraw)
	m.focus_exited.connect(m.queue_redraw)
	var ke := func(id: String) -> void:
		if id == "" or id == pilih[0]: return
		pilih[0] = id
		Sfx.play("ui_hover")
		m.queue_redraw()
		_info_daerah(id)
	m.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: ke.call(PetaBenua.di(Vector2i(e.position / SEL_PETA)))
		elif e.is_action_pressed("ui_accept"): _go_action()
		else:
			var arah := Vector2i(int(e.is_action_pressed("ui_right", true)) - int(e.is_action_pressed("ui_left", true)), int(e.is_action_pressed("ui_down", true)) - int(e.is_action_pressed("ui_up", true)))
			if arah == Vector2i.ZERO: return
			ke.call(PetaBenua.di(PetaBenua.sel(pilih[0]) + arah))
		m.accept_event())
	_info_daerah(di)
	K.focus(m)

func _warna_pemilik(id: String) -> Color:
	var p: String = Sekte.wilayah.pemilik(id)
	return WARNA_KITA if p == "kita" else Color(Sekte.faksi.F[p].warna) if p != "" else Color.TRANSPARENT

func _gambar_dunia(m: Control, tanda: Control, pilih: String) -> void:
	m.draw_texture_rect(Art.tex("benua_dunia"), Rect2(Vector2.ZERO, m.size), false)
	for id: String in PetaBenua.W:
		var r := Rect2(Vector2(PetaBenua.sel(id)) * SEL_PETA, Vector2.ONE * SEL_PETA)
		var c := _warna_pemilik(id)
		if c.a > 0.0: m.draw_rect(r, Color(c, 0.16 if c == WARNA_KITA else 0.30))
		for s: Array in [[Vector2i.RIGHT, r.position + Vector2(SEL_PETA, 0), r.end], [Vector2i.DOWN, r.position + Vector2(0, SEL_PETA), r.end], [Vector2i.LEFT, r.position, r.position + Vector2(0, SEL_PETA)], [Vector2i.UP, r.position, r.position + Vector2(SEL_PETA, 0)]]:
			var t := PetaBenua.di(PetaBenua.sel(id) + s[0])
			var beda: bool = c.a > 0.0 and (t == "" or Sekte.wilayah.pemilik(t) != Sekte.wilayah.pemilik(id))
			var dalam := -Vector2(s[0]) * 2.0
			if beda: m.draw_line(s[1] + dalam, s[2] + dalam, c, 4.0)
			else: m.draw_line(s[1], s[2], Color(K.INK, 0.28), 1.0)
	var misi: String = GS.tujuan_peta()
	var serang := {}
	for a: Dictionary in Sekte.perang.ancaman(): serang[a.id] = mini(serang.get(a.id, 1 << 30), maxi(0, a.tiba - Sekte.hari))
	for id: String in PetaBenua.W:
		var at := (Vector2(PetaBenua.sel(id)) + Vector2(0.5, 0.5)) * SEL_PETA
		if id == PetaBenua.PELABUHAN or id == PetaBenua.RUMAH and Sekte.bangunan.lv("dermaga") > 0: tanda.glyph(m, "perahu", at + Vector2(32, -34))
		if id == misi: tanda.glyph(m, "star", at + Vector2(-32, -32))
		if serang.has(id):
			tanda.glyph(m, "boss", at + Vector2(0, -34))
			K.text_mid(m, "isi", "%d hari" % serang[id] if serang[id] > 0 else "hari ini", at + Vector2(0, -12), 19, Color("ff8a70"), 8)
		if id == World.peta: tanda.glyph(m, "arrow", at + Vector2(0, 12))
	for id: String in PetaBenua.W:
		if id != pilih and id != PetaBenua.RUMAH and id != World.peta and not PetaBenua.kota(id): continue
		var baris := [""]      # dipenggal per kata supaya nama kota yang bersebelahan tidak bertumpuk
		for kata: String in PetaBenua.nama(id).split(" "):
			if baris[-1] == "" or K.font().get_string_size(baris[-1] + " " + kata, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x < SEL_PETA - 14.0: baris[-1] = (baris[-1] + " " + kata).strip_edges()
			else: baris.append(kata)
		for i in baris.size():
			var at := (Vector2(PetaBenua.sel(id)) + Vector2(0.5, 1.0)) * SEL_PETA + Vector2(0, -14 - 19 * (baris.size() - 1 - i))
			K.text_mid(m, "isi", baris[i], at, 18, K.GOLD if id == pilih else K.PAPER, 8)
	m.draw_rect(Rect2(Vector2(PetaBenua.sel(pilih)) * SEL_PETA, Vector2.ONE * SEL_PETA).grow(-3), K.GOLD, false, 5.0 if m.has_focus() else 3.0)
	m.draw_rect(Rect2(Vector2.ZERO, m.size), K.JADE_DK, false, 4.0)

func _info_daerah(id: String) -> void:
	_clear_detail()
	detail.add_child(K.para(PetaBenua.nama(id), 34))
	detail.get_child(0).add_theme_font_override("font", K.font("judul"))
	detail.add_child(K.para(PetaBenua.W[id][6] + ".", 22, K.JADE))
	var p: String = Sekte.wilayah.pemilik(id)
	_stat("Provinsi", PetaBenua.PROVINSI[PetaBenua.provinsi(id)].nama)
	_stat("Dikuasai", "Sektemu" if p == "kita" else Sekte.faksi.F[p].nama if p != "" else "Tidak ada")
	var lv: Array = D.PETA[id].lv[0]
	_stat("Tingkat musuh", "%d sampai %d" % [int(lv[1]), int(lv[1] + lv[2])])
	_stat("Tingkatmu", str(GS.stage))
	if PetaBenua.ada(World.peta): _stat("Jarak dari sini", "%d daerah" % PetaBenua.jarak(World.peta, id) if id != World.peta else "Kamu di sini")
	detail.add_child(K.para("Hasil bumi: " + ", ".join(PetaBenua.hasil(id).keys().map(func(k: String) -> String: return D.ITEMS[k].name)) + ".", 21, K.MUTED))
	if PetaBenua.kota(id): detail.add_child(K.para("Ada pasar kota di sini." if not Sekte.pasar.tertutup(id) else "Ada pasar kota, tapi pedagangnya dilarang melayani sektemu.", 21, K.JADE if not Sekte.pasar.tertutup(id) else Color("ff8a70")))
	for a: Dictionary in Sekte.perang.ancaman():
		if a.id == id: detail.add_child(K.para("%s datang menyerang, %s." % [Sekte.perang.nama_faksi(a.faksi), K.hari(a.tiba - Sekte.hari)], 22, Color("ff8a70")))
	if id == GS.tujuan_peta(): detail.add_child(K.para("Misimu menunggu di sini.", 22, K.GOLD))
	var why := _tolak_layar(id)
	_act("Berlayar ke sini", why == "", why, func() -> void: ui.berlayar(id))
	if Sekte.berdiri:
		var b := K.button("Urus daerahmu" if p == "kita" else "Lihat di peta sekte", func() -> void: ui.open("benua", id, "map"))
		detail.add_child(b)
		if why != "": action = b

func _tolak_layar(id: String) -> String:
	if id == World.peta: return "Kamu sudah di sini."
	if GS.tribulation: return "Tidak bisa berlayar di tengah petir."
	if not ui.get_parent().boleh_berlabuh(id):
		return "Cloud Boat cuma berlabuh di Nine Veins Port%s." % (" dan daerah milikmu" if Sekte.bangunan.lv("dermaga") > 0 else ". Bangun Cloud Dock supaya bisa berlabuh di daerah milikmu juga")
	var pl: Node2D = ui.hud.player()
	return "" if pl and World.gerbang != Vector2.ZERO and pl.position.distance_to(World.gerbang) < 60.0 else "Berdirilah dekat Cloud Boat dulu, baru pilih tujuan di sini."

# ---------- gedung sekte ----------
## Gedung dengan lebih dari satu kegunaan. arg = nomor bangunan; isinya ui.GEDUNG.
func _bangunan() -> void:
	var b: Dictionary = Sekte.bangunan.satu(arg)
	var d: Array = Sekte.bangunan.D.B[b.id]
	_frame(Vector2(900, 620), d[0], "築")
	_purse.text = K.num(GS.stones)
	var h := K.hbox(24)
	h.add_child(K.pic(Art.tex(d[9]), Vector2(200, 160)))
	var v := K.vbox(8)
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	v.add_child(K.label("Tingkat %d" % b.lv, 26, K.JADE))
	v.add_child(K.para(d[11], 24))
	h.add_child(v)
	body.add_child(h)
	body.add_child(K.gap())
	for x: Array in ui.GEDUNG[b.id] + [["Atur bangunan ini", "bangun"]]:
		var t := K.button(x[0], func() -> void: ui.open(x[1], arg if x[1] == "bangun" else World.peta if x[1] in ["pasar", "lapak"] else b.id), body.get_child_count() == 3)
		body.add_child(t)
	K.focus(body.get_child(3))

# ---------- semedi panjang ----------
func _semedi() -> void:
	_frame(Vector2(1480, 860), "Semedi Panjang", "坐")
	_split()
	_fill([1, 3, 7, 14, 30].map(func(n: int) -> Dictionary: return {"id": n, "icon": "p_latih", "name": "%d hari" % n, "sub": "Sampai hari %d" % (World.day + n)}), "")

func _detail_semedi(n: int) -> void:
	_title_block("p_latih", "Duduk %d hari" % n, "Kultivasimu %d%% penuh" % int(clampf(GS.xp / GS.xp_need(), 0.0, 1.0) * 100.0), "Kamu menutup pintu dan bermeditasi. Dunia tetap berjalan: murid bekerja, barang di kios terjual, gaji dibayar.")
	detail.add_child(K.para("Kalau ada serangan, tamu penting, atau kabar besar, kamu akan dibangunkan lebih awal.", 23, K.MUTED))
	var dekat: Array = Sekte.perang.ancaman().map(func(a: Dictionary) -> int: return maxi(0, a.tiba - Sekte.hari))
	if not dekat.is_empty() and dekat.min() <= n: detail.add_child(K.para("Awas, ada pasukan yang tiba %s." % K.hari(dekat.min()), 23, Color("ff8a70")))
	_act("Mulai semedi", not GS.tribulation, "Tidak bisa bersemedi di tengah petir.", func() -> void:
		var h: Dictionary = Sekte.semedi(n)
		ui.close()
		ui.hud.banner("%d hari berlalu" % h.hari, h.sebab if h.sebab != "" else "Kamu membuka mata. Tehmu sudah dingin."))

# ---------- perjalanan ----------
const DERMAGA_DI := {PetaBenua.PELABUHAN: Vector2(268, 212), PetaBenua.RUMAH: Vector2(372, 196)}      # daerah benua yang punya dermaga, di peta_dunia.png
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
	if Sekte.bangunan.lv("dermaga") > 0: _tukar_peta("Tab  Daerah milikmu")
	for id: String in D.PETA:
		var buka := GS.peta_terbuka(id)
		if not buka and id == "surga" or PetaBenua.ada(id) and not (buka and DERMAGA_DI.has(id) and ui.get_parent().boleh_berlabuh(id)): continue
		var b := K.button(D.PETA[id].nama if buka else "?", func() -> void: _go_action(), id == tuju)
		b.add_theme_font_size_override("font_size", 20)
		b.custom_minimum_size.y = 44
		m.add_child(b)      # sebelum diukur: huruf tema diwariskan dari induk
		b.size = b.get_combined_minimum_size()
		b.position = (DERMAGA_DI.get(id, D.PETA[id].di_peta) * 2.0 - Vector2(b.size.x * 0.5, 0)).clamp(Vector2(8, 8), m.custom_minimum_size - b.size - Vector2(8, 8)).round()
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
	_act("Kamu di sini" if id == World.peta else "Berlayar", id != World.peta and not GS.tribulation, "" if id == World.peta else "Tidak bisa berlayar di tengah petir.", func() -> void: ui.berlayar(id))

# ---------- jurnal ----------
func _jurnal() -> void:
	_frame(Vector2(1480, 860), "Jurnal", "記")
	_split()
	var q := GS.quest_info()
	var r := [{"id": "utama", "icon": "sword", "name": q.title, "sub": "Kisah utama", "right": "%d/%d" % [q.progress, q.goal]}]
	for k in GS.kisah_berjalan(): r.append({"id": "kisah:" + k.id, "icon": K.wajah(D.SIDE[k.id].dari), "name": k.title, "sub": "Kisah sampingan", "right": "Selesai" if k.ready else "%d/%d" % [k.progress, k.goal]})
	for id: String in GS.hati:
		if GS.syarat("punya_cermin" if id == "kirana" else "kenal_" + id) or id in ["lian", "shuo"] and GS.syarat("sesudah:" + Sekte.keluarga.ORANG[id].kenal):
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
			detail.add_child(K.para("Kamu dan %s sudah jadi pasangan." % D.NPCS[x].name if GS.pasangan == x else ["Kalian baru saling kenal.", "Kalian makin akrab.", "Sepertinya dia menyukaimu, tapi belum berani bilang."][0 if GS.hati[x] < 3 else 1 if GS.hati[x] < 6 else 2], 26))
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
	for id in D.ITEMS: if id != "stone" and D.ITEMS[id].kind in ["bahan", "khas", "pangan", "mewah"] and GS.item_count(id) > 0: r.append({"id": id, "icon": id, "name": D.ITEMS[id].name, "sub": "", "right": "×%d" % GS.item_count(id)})
	_fill(r, "Tasmu tidak berisi apa pun yang pantas dihadiahkan.")

func _detail_hadiah(id: String) -> void:
	_title_block(id, D.ITEMS[id].name, "Punya %d" % GS.item_count(id), D.ITEMS[id].desc)
	_act("Berikan", true, "", func() -> void:
		var suka := GS.beri_hadiah(arg, id) > 0
		ui.open("talk", {"id": arg, "lines": D.NPCS[arg].get("balas_suka" if suka else "balas", ["Untukku? ...Terima kasih." if suka else "Oh. Terima kasih. Akan kusimpan."])}))
